# ---- OpenAlex: the CSV of the web site and the JSON of the API -------------------------

# OpenAlex CSV column -> tidy name. A column not listed keeps its name, "." written "_".
.oa_fields <- c(
  "id" = "source_id", "display_name" = "title", "title" = "title_raw", "publication_year" = "year",
  "publication_date" = "publication_date", "doi" = "doi", "type" = "type", "language" = "language",
  "cited_by_count" = "cited_by_count", "abstract" = "abstract",
  "primary_location.source.display_name" = "journal", "primary_location.source.issn_l" = "issn",
  "primary_location.source.id" = "journal_id", "authorships.author.display_name" = "authors_raw",
  "authorships.author.id" = "author_ids", "authorships.author.orcid" = "orcids",
  "authorships.institutions.display_name" = "institutions", "authorships.institutions.id" = "institution_ids",
  "authorships.countries" = "country", "authorships.is_corresponding" = "corresponding",
  "authorships.raw_affiliation_strings" = "addresses", "referenced_works" = "references",
  "keywords.display_name" = "keywords", "concepts.display_name" = "concepts", "topics.display_name" = "topics",
  "funders.display_name" = "funding_details", "ids.pmid" = "pmid", "biblio.volume" = "volume",
  "biblio.issue" = "issue", "biblio.first_page" = "page_start", "biblio.last_page" = "page_end",
  "open_access.oa_status" = "open_access")

# The CSV that openalex.org exports: several values in a cell separated by "|" (written "; " here; a ";" inside
# a value is written ","). The identifiers are kept as the addresses OpenAlex gives them.
.oa_csv_tidy <- function(file) {
  raw <- .rd_csv(file)
  if (nrow(raw) == 0L) .bad_input(sprintf("no OpenAlex record found in %s", file))
  fields <- ncol(raw)
  text_columns <- c("title", "display_name", "abstract")
  listed <- !names(raw) %in% text_columns & vapply(raw, \(column) any(grepl("|", column, fixed = TRUE)), logical(1))
  raw[listed] <- lapply(raw[listed], \(column) gsub("[[:space:]]*\\|[[:space:]]*", "; ", gsub(";", ",", column, fixed = TRUE)))
  raw[] <- lapply(raw, .sc_blank_to_na)
  papers <- raw
  names(papers) <- .rd_names(names(raw), .oa_fields)
  # Lists of nothing but separators ("; ; ") are empty.
  papers[] <- lapply(papers, \(column) {
    if (is.character(column)) column[!is.na(column) & !grepl("[^;[:space:]]", column)] <- NA_character_
    column
  })
  papers$doi <- .rd_bare_doi(papers$doi %||% rep(NA_character_, nrow(papers)))
  if (!is.null(papers$pmid)) papers$pmid <- sub("^.*/", "", papers$pmid)
  notes <- c("`doi` without https://doi.org/",
             if ("country" %in% names(papers)) "`country` holds the two-letter codes OpenAlex writes, one per institution of an author")
  .rd_finish(papers, file, "OpenAlex", fields, notes)
}

# ---- JSON --------------------------------------------------------------------------------

# A value inside nested lists, NA when a step is missing: .oa_get(work, "primary_location", "source", "display_name").
.oa_get <- function(x, ...) {
  value <- Reduce(\(at, step) if (is.list(at) && !is.null(at[[step]])) at[[step]] else NULL, list(...), x)
  if (is.null(value) || length(value) == 0L) return(NA_character_)
  if (is.list(value)) value <- unlist(value, use.names = FALSE)
  if (length(value) == 0L) return(NA_character_)
  as.character(value[1L])
}

# The works of a JSON file: a page of the API ({"results": [...]}), a list of works, one work, or JSON lines
# (one work per line, as the OpenAlex snapshot writes them). Crossref's {"message": {"items": [...]}} too.
.oa_json_works <- function(file, what) {
  .bb_needs_package("jsonlite", sprintf("reading %s JSON", what))
  lines <- .rd_lines(file)
  lines <- lines[nzchar(trimws(lines))]
  json_lines <- length(lines) > 1L && all(grepl("^\\{.*\\}$", trimws(lines)))
  parsed <- if (json_lines) lapply(lines, jsonlite::fromJSON, simplifyVector = FALSE) else {
    jsonlite::fromJSON(paste(lines, collapse = "\n"), simplifyVector = FALSE)
  }
  if (!is.null(parsed$message)) parsed <- parsed$message
  if (!is.null(parsed$items)) parsed <- parsed$items
  if (!is.null(parsed$results)) parsed <- parsed$results
  # One work alone.
  if (!is.null(names(parsed)) && (!is.null(parsed$id) || !is.null(parsed$DOI))) parsed <- list(parsed)
  if (length(parsed) == 0L) .bad_input(sprintf("no %s work found in %s", what, file))
  parsed
}

# The abstract OpenAlex gives as an inverted index (word -> places) written as text again.
.oa_abstract <- function(index) {
  if (is.null(index) || length(index) == 0L) return(NA_character_)
  at <- unlist(index, use.names = FALSE)
  words <- rep(names(index), lengths(index))
  paste(words[order(at)], collapse = " ")
}

.oa_json_tidy <- function(file) {
  works <- .oa_json_works(file, "OpenAlex")
  one <- \(work) {
    authorships <- work$authorships %||% list()
    each <- \(f) vapply(authorships, f, character(1))
    institutions <- unlist(lapply(authorships, \(a) vapply(a$institutions %||% list(), \(i) .oa_get(i, "display_name"), character(1))))
    # The countries of each author, "FI | SE" for an author in two.
    countries <- each(\(a) {
      codes <- unlist(a$countries %||% list())
      if (length(codes)) paste(unique(codes), collapse = " | ") else ""
    })
    raw_affiliations <- unlist(lapply(authorships, \(a) unlist(a$raw_affiliation_strings %||% list())))
    keywords <- vapply(work$keywords %||% list(), \(k) .oa_get(k, "display_name"), character(1))
    concepts <- vapply(work$concepts %||% list(), \(k) .oa_get(k, "display_name"), character(1))
    topics <- vapply(work$topics %||% list(), \(k) .oa_get(k, "display_name"), character(1))
    funders <- vapply(work$grants %||% list(), \(g) .oa_get(g, "funder_display_name"), character(1))
    corresponding <- each(\(a) if (isTRUE(a$is_corresponding)) .oa_get(a, "author", "display_name") else NA_character_)
    list(source_id = .oa_get(work, "id"), title = .oa_first(.oa_get(work, "title"), .oa_get(work, "display_name")),
         year = .oa_get(work, "publication_year"), publication_date = .oa_get(work, "publication_date"),
         journal = .oa_get(work, "primary_location", "source", "display_name"),
         issn = .oa_get(work, "primary_location", "source", "issn_l"), type = .oa_get(work, "type"),
         language = .oa_get(work, "language"), doi = .oa_get(work, "doi"),
         cited_by_count = .oa_get(work, "cited_by_count"),
         volume = .oa_get(work, "biblio", "volume"), issue = .oa_get(work, "biblio", "issue"),
         page_start = .oa_get(work, "biblio", "first_page"), page_end = .oa_get(work, "biblio", "last_page"),
         authors_raw = .rd_join(each(\(a) .oa_get(a, "author", "display_name"))),
         author_ids = .rd_positional(each(\(a) .oa_get(a, "author", "id"))),
         orcids = .rd_positional(each(\(a) .oa_get(a, "author", "orcid"))),
         corresponding_authors = .rd_join(corresponding),
         institutions = .rd_join(unique(institutions)),
         country = if (any(nzchar(countries))) paste(countries, collapse = "; ") else NA_character_,
         addresses = .rd_join(unique(raw_affiliations)),
         keywords = .rd_join(keywords), concepts = .rd_join(concepts), topics = .rd_join(topics),
         funding_details = .rd_join(unique(funders)),
         references = .rd_join(sub("^https?://openalex\\.org/", "", unlist(work$referenced_works %||% list()))),
         reference_count = .oa_get(work, "referenced_works_count"),
         open_access = .oa_get(work, "open_access", "oa_status"),
         pmid = sub("^.*/", "", .oa_get(work, "ids", "pmid")),
         abstract = .oa_abstract(work$abstract_inverted_index))
  }
  papers <- as.data.frame(do.call(rbind, lapply(works, \(w) unlist(one(w)))), stringsAsFactors = FALSE)
  papers$doi <- .rd_bare_doi(papers$doi)
  .rd_finish(papers, file, "OpenAlex", length(unique(unlist(lapply(works, names)))),
             c("`references` are the OpenAlex IDs of the cited works", "`doi` without https://doi.org/",
               "`country` has one entry per author, the two-letter codes OpenAlex writes"))
}

# The first value that is not missing.
.oa_first <- function(a, b) if (length(a) == 0L || is.na(a)) b else a
