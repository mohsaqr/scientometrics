# ---- the exports read_data() reads, how each is told apart, and what is shared ------
#
# Every reader copies: each record and each field of the export is kept, under a
# tidy name, as the export writes it. What a reader works out (the full names in
# `authors`, a year as a number, the references of Dimensions and Crossref written
# in one form) is said in a message and the field as exported is kept beside it.

# The formats, one row each: the name `format` takes, the database, the export
# as the database names it, and how the file is told apart.
.rd_formats <- data.frame(
  format = c("scopus_csv", "scopus_bibtex", "scopus_ris",
             "wos_plaintext", "wos_tab", "wos_excel", "wos_bibtex", "wos_ris",
             "dimensions_csv", "dimensions_excel",
             "lens_csv", "lens_ris", "lens_bibtex",
             "openalex_csv", "openalex_json",
             "pubmed_medline", "pubmed_xml", "cochrane", "crossref_json",
             "bibtex", "ris", "generic"),
  database = c("Scopus", "Scopus", "Scopus",
               "Web of Science", "Web of Science", "Web of Science", "Web of Science", "Web of Science",
               "Dimensions", "Dimensions",
               "Lens", "Lens", "Lens",
               "OpenAlex", "OpenAlex",
               "PubMed", "PubMed", "Cochrane Library", "Crossref",
               "any", "any", "any"),
  export = c("CSV", "BibTeX", "RIS",
             "Plain text file (field tags)", "Tab delimited file", "Excel", "BibTeX", "RIS (other reference software)",
             "CSV (also the bibliometric mapping CSV)", "Excel",
             "CSV", "RIS", "BibTeX",
             "CSV (the web export)", "JSON (the API's works, a page of results or JSON lines)",
             "PubMed / MEDLINE format (.nbib, .txt); also ERIC .nbib", "XML (efetch, PubmedArticleSet)",
             "Plain text (CENTRAL)", "JSON (the REST API's works)",
             "BibTeX of any other source", "RIS of any other source", "a table of named columns, by bibnets"),
  references = c("text", "text", "text",
                 "text", "text", "none", "text", "none",
                 "text, rewritten", "text, rewritten",
                 "identifiers", "none", "none",
                 "identifiers when exported", "identifiers",
                 "none", "text", "none", "text, rewritten",
                 "as written", "as written", "as written"),
  stringsAsFactors = FALSE)

# The formats bibnets named, and the names this package gave before; each is read as its new name.
.rd_aliases <- c(scopus = "scopus_csv", wos = "wos_plaintext", wos_text = "wos_plaintext", dimensions = "dimensions_csv",
                 lens = "lens_csv", openalex = "openalex_csv", pubmed = "pubmed_medline", medline = "pubmed_medline",
                 crossref = "crossref_json", excel_wos = "wos_excel")

#' List the bibliographic exports that can be read
#'
#' @description
#' `read_formats()` lists every database and export format that
#' [read_data()] reads, the name its `format` argument takes for it, and
#' what the export holds of the cited references. It answers two questions
#' before a search is exported: which export to choose, and whether the
#' reference verbs will have references to work on.
#' `read_data(format = "auto")` tells every one of these apart by itself,
#' except `"generic"`, which is only read when asked for.
#'
#' @return A base `data.frame`, one row per format: `format` (the
#'   value of `read_data(format = )`), `database` (`"any"` for a format any
#'   source writes), `export` (the export as the database names it) and
#'   `references`: `"text"`, references as text, read by every reference
#'   verb; `"text, rewritten"`, references the database gives as fields,
#'   written as text in the Web of Science form, the export's own in
#'   `references_raw`; `"identifiers"`, the identifiers of the cited works,
#'   which [match_references()] matches to the papers of the data but which
#'   hold no year; `"identifiers when exported"`, the same when the export
#'   includes them; `"none"`, the export has none; `"as written"`, whatever
#'   the file holds. Raises no error: it takes no argument.
#'
#' @examples
#' formats <- read_formats()
#' formats
#' subset(formats, database == "Scopus")
#' @seealso [read_data()]
#' @export
read_formats <- function() .rd_formats

# ---- reading text, whatever its encoding ---------------------------------------------

# The lines of a text file in UTF-8: a byte-order mark is dropped, a file in UTF-16 (the "Win" tab-delimited
# export of Web of Science) is read as UTF-16, and the "\r" of Windows line ends goes.
.rd_lines <- function(file, n = -1L) {
  start <- readBin(file, "raw", n = 2L)
  utf16 <- length(start) == 2L && ((start[1L] == as.raw(0xff) && start[2L] == as.raw(0xfe)) ||
                                     (start[1L] == as.raw(0xfe) && start[2L] == as.raw(0xff)))
  lines <- if (utf16) {
    connection <- file(file, encoding = "UTF-16")
    on.exit(close(connection), add = TRUE)
    readLines(connection, n = n, warn = FALSE)
  } else {
    readLines(file, n = n, warn = FALSE, encoding = "UTF-8")
  }
  if (length(lines)) lines[1L] <- sub("^\ufeff", "", lines[1L])
  enc2utf8(sub("\r$", "", lines))
}

# A comma-separated export as a table of text, every cell as written, after `skip` lines. data.table reads it
# several times faster when it is installed; the table is the same (as in .sc_csv_raw()).
.rd_csv <- function(file, skip = 0L) {
  raw <- if (requireNamespace("data.table", quietly = TRUE)) {
    read <- data.table::fread(file, colClasses = "character", encoding = "UTF-8", na.strings = NULL, showProgress = FALSE,
                              data.table = FALSE, header = TRUE, sep = ",", quote = "\"", skip = skip, nThread = 1L)
    doubled <- vapply(read, \(column) any(grepl("\"\"", column, fixed = TRUE)), logical(1))
    read[doubled] <- lapply(read[doubled], \(column) gsub("\"\"", "\"", column, fixed = TRUE))
    read
  } else {
    utils::read.csv(file, stringsAsFactors = FALSE, check.names = FALSE, colClasses = "character", encoding = "UTF-8",
                    fileEncoding = "UTF-8-BOM", na.strings = character(), skip = skip)
  }
  if (ncol(raw) > 0L) names(raw)[1L] <- sub("^\ufeff", "", names(raw)[1L])
  raw
}

# A sheet of an Excel export as a table of text, after `skip` rows.
.rd_excel <- function(file, skip = 0L) {
  .bb_needs_package("readxl", "reading an Excel export")
  sheet <- as.data.frame(readxl::read_excel(file, col_types = "text", skip = skip, .name_repair = "minimal"))
  sheet[] <- lapply(sheet, as.character)
  sheet
}

# ---- names and values ---------------------------------------------------------------

# The tidy names of the columns of an export: those `known` lists by its own name, the others in lower case with
# "_" for what is not a letter or a digit ("Times Cited, All Databases" is times_cited_all_databases).
.rd_names <- function(columns, known) {
  named <- columns %in% names(known)
  tidy <- columns
  tidy[named] <- known[columns[named]]
  tidy[!named] <- gsub("^_+|_+$", "", gsub("[^a-z0-9]+", "_", tolower(columns[!named])))
  tidy[!nzchar(tidy)] <- "column"
  make.unique(tidy, sep = "_")
}

# Several values in one cell, joined by "; ". A ";" inside a value would cut it in two, so it is written ",".
.rd_join <- function(values) {
  values <- trimws(values[!is.na(values)])
  values <- values[nzchar(values)]
  if (length(values) == 0L) NA_character_ else paste(gsub(";", ",", values, fixed = TRUE), collapse = "; ")
}

# Values that belong to the authors in their order, one per author: a missing one is an empty place ("; ; "),
# so the n-th value stays the n-th author's. NA when no author has one.
.rd_positional <- function(values) {
  if (length(values) == 0L || all(is.na(values) | !nzchar(values))) return(NA_character_)
  paste(ifelse(is.na(values), "", gsub(";", ",", values, fixed = TRUE)), collapse = "; ")
}

# The pieces of each cell, split on `sep` and trimmed, empty pieces dropped: one row per piece with its cell.
.rd_pieces <- function(cells, sep = ";", fixed = TRUE, perl = FALSE) {
  pieces <- strsplit(as.character(cells), sep, fixed = fixed, perl = perl)
  cell <- rep.int(seq_along(pieces), lengths(pieces))
  value <- trimws(unlist(pieces, use.names = FALSE))
  keep <- !is.na(value) & nzchar(value)
  data.frame(cell = cell[keep], value = value[keep], stringsAsFactors = FALSE)
}

# Values of a long table (`cell`, `value`) joined back into `n` cells; a cell without a value is NA.
.rd_collect <- function(cell, value, n, sep = "; ") {
  joined <- rep(NA_character_, n)
  if (length(cell) == 0L) return(joined)
  pasted <- vapply(split(value, cell), paste, character(1), collapse = sep)
  joined[as.integer(names(pasted))] <- pasted
  joined
}

# A DOI without the address or the "doi:" in front of it, as the other databases write it.
.rd_bare_doi <- function(doi) {
  doi <- trimws(as.character(doi))
  doi <- sub("^(?:https?://(?:dx\\.)?doi\\.org/|doi: ?)", "", doi, perl = TRUE, ignore.case = TRUE)
  doi[!is.na(doi) & !nzchar(doi)] <- NA_character_
  doi
}

# The name with initials of a full name: "Saqr, Mohammed" and "Mohammed Saqr" are "Saqr M", "Lopez-Pernas,
# Sonsoles" is "Lopez-Pernas S". A name of one word is kept as it is.
.rd_short_name <- function(name) {
  if (length(name) == 0L) return(character())
  name <- trimws(gsub("[[:space:]]+", " ", as.character(name)))
  comma <- grepl(",", name, fixed = TRUE)
  family <- ifelse(comma, sub(",.*$", "", name), sub("^.* ", "", name))
  given <- ifelse(comma, sub("^[^,]*,[[:space:]]*", "", name), ifelse(grepl(" ", name, fixed = TRUE), sub(" [^ ]+$", "", name), ""))
  initials <- vapply(strsplit(as.character(given), "[[:space:].-]+"), \(parts) paste(substr(parts[nzchar(parts)], 1L, 1L), collapse = ""),
                     character(1))
  ifelse(is.na(name), NA_character_, trimws(paste(family, toupper(initials))))
}

# ---- the end of every reader ----------------------------------------------------------

# The columns every reader puts first, in this order, when the export has them.
.rd_order <- c("title", "year", "journal", "type", "authors", "authors_short", "author_ids", "orcids", "keywords",
               "keywords_plus", "addresses", "authors_with_addresses", "correspondence", "references",
               "cited_by_count", "open_access", "doi", "abstract", "volume", "issue", "page_start", "page_end", "pages")

# The line a reader says about what it read: records, the years they span, the columns, and how many
# carry references (the field most analyses need, and the one an export most often leaves out).
.rd_summary <- function(papers, fields, what = "fields") {
  years <- if (is.numeric(papers$year)) papers$year else numeric()
  span <- if (any(!is.na(years))) sprintf(" (%s)", paste(range(years, na.rm = TRUE), collapse = "-")) else ""
  with_references <- if ("references" %in% names(papers)) {
    sprintf(", %s with references", .bb_count_share(sum(!is.na(papers$references) & nzchar(papers$references)), nrow(papers)))
  } else ", no references"
  sprintf("%s records%s, %d %s%s", format(nrow(papers), big.mark = ","), span, fields, what, with_references)
}

# Every reader ends here: a blank cell is NA, the year and the citation count are numbers (a year that is not a
# number is kept as written in `year_raw` and counted), `authors` holds the full names, given names first,
# without special characters, the file and the database are named, and one message says what was read.
.rd_finish <- function(papers, file, database, fields, notes = character()) {
  papers[] <- lapply(papers, \(column) if (is.character(column)) .sc_blank_to_na(column) else column)
  have <- \(column) if (column %in% names(papers)) as.character(papers[[column]]) else rep(NA_character_, nrow(papers))
  written_year <- have("year")
  # The first year of a date ("2019 Nov", "2016/06/01/", "Article 12 2017") is the year.
  dated <- grepl("(?:^|[^0-9])(?:1[5-9]|20)[0-9]{2}(?:[^0-9]|$)", written_year, perl = TRUE)
  papers$year <- rep(NA_integer_, nrow(papers))
  papers$year[dated] <- as.integer(sub("^.*?(?:^|[^0-9])((?:1[5-9]|20)[0-9]{2})(?:[^0-9].*)?$", "\\1", written_year[dated],
                                       perl = TRUE))
  unread <- sum(!is.na(written_year) & is.na(papers$year))
  if (unread > 0L || any(!is.na(written_year) & !grepl("^[0-9]{4}$", written_year))) papers$year_raw <- written_year
  if ("cited_by_count" %in% names(papers)) {
    # A count that is not a whole number is left missing, counted, and kept as written in `cited_by_count_raw`.
    count <- trimws(have("cited_by_count"))
    whole <- !is.na(count) & grepl("^[0-9]+$", count)
    papers$cited_by_count <- rep(NA_integer_, nrow(papers))
    papers$cited_by_count[whole] <- as.integer(count[whole])
    if (any(!whole & !is.na(count))) {
      papers$cited_by_count_raw <- count
      notes <- c(notes, sprintf("%d citation counts not a whole number, kept in cited_by_count_raw", sum(!whole & !is.na(count))))
    }
  }
  if (!"authors" %in% names(papers) && "authors_raw" %in% names(papers)) {
    papers$authors <- .bb_plain_names(.bb_full_names(papers$authors_raw))
  }
  papers$file <- basename(file)
  if (!"database" %in% names(papers)) papers$database <- database
  papers <- papers[c(intersect(.rd_order, names(papers)), setdiff(names(papers), .rd_order))]
  rownames(papers) <- NULL
  message(sprintf("read_data: %s (%s): %s%s%s", basename(file), database, .rd_summary(papers, fields, "fields"),
                  if (unread > 0L) sprintf("; %d years not a number, kept in year_raw", unread) else "",
                  if (length(notes)) paste0("; ", paste(notes, collapse = "; ")) else ""))
  papers
}

# ---- which export a file is -----------------------------------------------------------

# The format of a file, from its first lines (its first rows for an Excel file); NA when it is none this
# package reads.
.rd_detect <- function(file) {
  if (grepl("\\.xlsx?$", file, ignore.case = TRUE)) return(.rd_detect_excel(file))
  top <- .rd_lines(file, n = 400L)
  written <- top[nzchar(trimws(top))]
  if (length(written) == 0L) return(NA_character_)
  first <- trimws(written[1L])
  has <- \(pattern, lines = written) any(grepl(pattern, lines, perl = TRUE))
  # JSON and XML.
  if (grepl("^[[{]", first)) {
    if (has("openalex\\.org/W")) return("openalex_json")
    if (has("\"(?:DOI|container-title|message-type)\"")) return("crossref_json")
    return(NA_character_)
  }
  if (grepl("^<", first)) return(if (has("<PubmedArticle(?:Set)?[ >]")) "pubmed_xml" else NA_character_)
  # BibTeX.
  if (has("^@[A-Za-z]+[[:space:]]*[{(]")) {
    if (.sc_is_scopus_bib(file)) return("scopus_bibtex")
    if (has("(?i)^[[:space:]]*Unique-ID[[:space:]]*=[[:space:]]*\\{+WOS:")) return("wos_bibtex")
    if (has("lens\\.org")) return("lens_bibtex")
    return("bibtex")
  }
  # RIS.
  if (grepl("^TY {1,2}- ", first)) {
    if (has("^DB {1,2}- Scopus") || has("^UR {1,2}- https?://www\\.scopus\\.com")) return("scopus_ris")
    if (has("^AN {1,2}- WOS:")) return("wos_ris")
    if (has("lens\\.org")) return("lens_ris")
    return("ris")
  }
  # Web of Science plain text: "FN Clarivate ..." or a record that opens "PT J".
  if (grepl("^FN ", first) || grepl("^PT [A-Z]$", first)) return("wos_plaintext")
  # Web of Science tab delimited: a header of field tags.
  if (grepl("^PT\tAU\t", first)) return("wos_tab")
  # PubMed and ERIC (MEDLINE format).
  if (grepl("^(?:PMID|OWN) ?- ", first, perl = TRUE)) return("pubmed_medline")
  # Cochrane CENTRAL.
  if (has("^Record #[0-9]+ of [0-9]+") && has("^(?:ID|AU|TI|SO): ")) return("cochrane")
  # The CSV exports, by their header.
  header <- if (grepl("^\"?About the data", first) && length(written) >= 2L) written[2L] else first
  if (grepl("^\"?About the data", first)) return("dimensions_csv")
  if (.sc_is_scopus_csv(file)) return("scopus_csv")
  if (grepl("Lens ID", header, fixed = TRUE)) return("lens_csv")
  if (grepl("Publication ID", header, fixed = TRUE) && grepl("PubYear|Dimensions URL", header)) return("dimensions_csv")
  if (grepl("authorships.author.display_name", header, fixed = TRUE) ||
      (grepl("^\"?id\"?,", header) && has("^\"?https://openalex\\.org/W", written[-1L]))) return("openalex_csv")
  NA_character_
}

.rd_detect_excel <- function(file) {
  if (!requireNamespace("readxl", quietly = TRUE)) return(NA_character_)
  top <- as.data.frame(readxl::read_excel(file, col_names = FALSE, col_types = "text", n_max = 2L,
                                          .name_repair = "minimal"))
  if (nrow(top) == 0L) return(NA_character_)
  first <- as.character(unlist(top[1L, ], use.names = FALSE))
  if (any(first %in% c("UT (Unique WOS ID)", "Article Title")) && "Publication Type" %in% first) return("wos_excel")
  if (isTRUE(grepl("^About the data", first[1L])) || "Publication ID" %in% first) return("dimensions_excel")
  NA_character_
}

# ---- one file -------------------------------------------------------------------------

# The reader of each format: the papers of one file, under tidy names.
.rd_read <- function(file, format, threads = 0L, ...) {
  switch(format,
         scopus_bibtex = .sc_tidy(.sc_parse(file), file),
         scopus_csv = .sc_csv_tidy(file, NULL, threads = threads),
         scopus_ris = .ris_tidy(file, "Scopus"),
         wos_plaintext = .wos_tidy(.wos_parse_plain(file), file),
         wos_tab = .wos_tidy(.wos_parse_tab(file), file),
         wos_excel = .wos_tidy(.wos_parse_excel(file), file),
         wos_bibtex = .bib_tidy(file, "Web of Science"),
         wos_ris = .ris_tidy(file, "Web of Science"),
         dimensions_csv = .dim_tidy(.dim_raw(file, excel = FALSE), file),
         dimensions_excel = .dim_tidy(.dim_raw(file, excel = TRUE), file),
         lens_csv = .lens_tidy(file),
         lens_ris = .ris_tidy(file, "Lens"),
         lens_bibtex = .bib_tidy(file, "Lens"),
         openalex_csv = .oa_csv_tidy(file),
         openalex_json = .oa_json_tidy(file),
         pubmed_medline = .pm_medline_tidy(file),
         pubmed_xml = .pm_xml_tidy(file),
         cochrane = .cochrane_tidy(file),
         crossref_json = .cr_json_tidy(file),
         bibtex = .bib_tidy(file, NA_character_),
         ris = .ris_tidy(file, NA_character_),
         generic = .rd_bibnets(file, ...),
         .bad_input(sprintf("`format` \"%s\" is not one read_data() reads; read_formats() lists them", format)))
}

# A table of named columns, read by bibnets::read_biblio(format = "generic") with the columns `...` names.
.rd_bibnets <- function(file, ...) {
  .bb_needs_package("bibnets", "read_data(format = \"generic\")")
  other <- bibnets::read_biblio(file, format = "generic", ...)
  message(sprintf("read_data: %s: %s records read by bibnets, which keeps its standard fields only",
                  basename(file), format(nrow(other), big.mark = ",")))
  other$file <- basename(file)
  papers <- from_bibnets(other)
  papers$id <- NULL
  papers
}
