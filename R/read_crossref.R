# ---- Crossref: the works of the REST API ------------------------------------------------

# A date of Crossref ({"date-parts": [[2021, 12, 1]]}) as its year.
.cr_year <- function(work) {
  dated <- Filter(Negate(is.null), list(work[["published-print"]], work[["published-online"]], work[["issued"]],
                                        work[["created"]]))
  years <- vapply(dated, \(d) .oa_get(d, "date-parts", 1L, 1L), character(1))
  years <- years[!is.na(years)]
  if (length(years)) years[1L] else NA_character_
}

# A reference Crossref gives as fields, in the Web of Science form ("SMITH J, 2001, J NAME, V12, P1, DOI
# 10.1/X"); one it gives as text alone ("unstructured") is that text, with its DOI after it when Crossref
# states one the text lacks.
.cr_reference <- function(reference) {
  get <- \(name) {
    value <- reference[[name]]
    if (is.null(value) || length(value) == 0L) "" else gsub("[;,]", "", trimws(as.character(value[[1L]])))
  }
  author <- get("author")
  year <- get("year")
  doi <- trimws(as.character(reference[["DOI"]] %||% ""))
  unstructured <- trimws(as.character(reference[["unstructured"]] %||% ""))
  structured <- nzchar(year) && (nzchar(get("journal-title")) || nzchar(get("volume-title")) || nzchar(doi) || !nzchar(unstructured))
  if (structured) {
    source <- if (nzchar(get("journal-title"))) get("journal-title") else get("volume-title")
    parts <- c(if (nzchar(author)) author, year, if (nzchar(source)) source,
               if (nzchar(get("volume"))) paste0("V", get("volume")), if (nzchar(get("first-page"))) paste0("P", get("first-page")),
               if (nzchar(doi)) paste("DOI", .rr_doi(doi)))
    return(paste(parts, collapse = ", "))
  }
  if (!nzchar(unstructured)) return(if (nzchar(doi)) paste("DOI", .rr_doi(doi)) else NA_character_)
  if (nzchar(doi) && !grepl(doi, unstructured, fixed = TRUE)) unstructured <- paste0(unstructured, " DOI ", .rr_doi(doi))
  unstructured
}

# The references of a work as Crossref gives them, every field of every reference (its key, its DOI, how the
# DOI was asserted, the unstructured text, ...), written as JSON in one cell: what `references` is worked out
# from, so that a reference written in the Web of Science form can be held against its source in the result
# itself. jsonlite::fromJSON() reads a cell back. NA for a work without references.
.cr_references_raw <- function(references) {
  if (is.null(references) || length(references) == 0L) return(NA_character_)
  as.character(jsonlite::toJSON(references, auto_unbox = TRUE, null = "null"))
}

.cr_json_tidy <- function(file) {
  works <- .oa_json_works(file, "Crossref")
  one <- \(work) {
    authors <- work$author %||% list()
    # One name per author object, in their order; NA for an object that states no name. A group is in `name`.
    name <- vapply(authors, \(a) {
      family <- .oa_get(a, "family")
      given <- .oa_get(a, "given")
      if (is.na(family)) .oa_get(a, "name") else if (is.na(given)) family else paste0(family, ", ", given)
    }, character(1))
    name[!is.na(name) & !nzchar(trimws(name))] <- NA_character_
    # Each name is written in full on its own and then joined by place, as the ORCIDs are: an author with no
    # name keeps the place, empty ("Ana One; ; Ben Two"), so the n-th name and the n-th ORCID are one author's.
    # A ";" inside a name would cut it in two, so it is written ",".
    full <- .bb_plain_names(.bb_full_names(gsub(";", ",", name, fixed = TRUE)))
    affiliation_of <- lapply(authors, \(a) vapply(a$affiliation %||% list(), \(x) .oa_get(x, "name"), character(1)))
    count <- lengths(affiliation_of)
    affiliation <- unlist(affiliation_of, use.names = FALSE)
    # An address is paired with the name of its author; the address of an author with no name has no name to
    # be paired with (pasted, it would be the name "NA") and is in `addresses` alone.
    paired <- !is.na(rep.int(name, count)) & !is.na(affiliation)
    with_addresses <- paste0(.rd_short_name(rep.int(name, count)), ", ", affiliation)[paired]
    pages <- .oa_get(work, "page")
    list(source_id = .oa_get(work, "DOI"), doi = .oa_get(work, "DOI"), title = .oa_get(work, "title"),
         journal = .oa_get(work, "container-title"), journal_short = .oa_get(work, "short-container-title"),
         year = .cr_year(work), type = .oa_get(work, "type"), volume = .oa_get(work, "volume"),
         issue = .oa_get(work, "issue"), pages = pages, article_number = .oa_get(work, "article-number"),
         publisher = .oa_get(work, "publisher"), issn = .rd_join(unlist(work$ISSN %||% list())),
         language = .oa_get(work, "language"), url = .oa_get(work, "URL"),
         cited_by_count = .oa_get(work, "is-referenced-by-count"), reference_count = .oa_get(work, "references-count"),
         authors = .rd_positional(full), authors_raw = .rd_positional(name),
         orcids = .rd_positional(vapply(authors, \(a) .oa_get(a, "ORCID"), character(1))),
         authors_with_addresses = .rd_join(with_addresses),
         addresses = .rd_join(unique(affiliation)),
         categories = .rd_join(unlist(work$subject %||% list())),
         funding_details = .rd_join(vapply(work$funder %||% list(), \(f) .oa_get(f, "name"), character(1))),
         references = .rd_join(.rf_whole(vapply(work$reference %||% list(), .cr_reference, character(1)))),
         references_raw = .cr_references_raw(work$reference),
         abstract = trimws(gsub("[[:space:]]+", " ", gsub("<[^>]+>", " ", .oa_get(work, "abstract")))))
  }
  papers <- as.data.frame(do.call(rbind, lapply(works, \(w) unlist(one(w)))), stringsAsFactors = FALSE)
  papers$page_start <- ifelse(is.na(papers$pages), NA_character_, sub("[-\u2013].*$", "", papers$pages))
  papers$page_end <- ifelse(grepl("[-\u2013]", papers$pages), sub("^.*[-\u2013]", "", papers$pages), NA_character_)
  .rd_finish(papers, file, "Crossref", length(unique(unlist(lapply(works, names)))),
             c("references Crossref gives as fields written in the Web of Science form, as Crossref gives them in `references_raw` (JSON)",
               "`abstract` without its JATS tags"))
}
