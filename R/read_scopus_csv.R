# Reading a Scopus CSV export: the export that states the author identifiers,
# which author is at which address, the references and the funding. As with the
# BibTeX reader, every column is kept, under a tidy name, and nothing is derived.

# Scopus column -> tidy name. A column not listed keeps its name in lower case
# with "_" for what is not a letter or a digit.
.sc_csv_fields <- c(
  "Authors" = "authors_short", "Author full names" = "authors_raw", "Author(s) ID" = "author_ids",
  "Title" = "title", "Year" = "year", "Source title" = "journal", "Volume" = "volume", "Issue" = "issue",
  "Art. No." = "article_number", "Page start" = "page_start", "Page end" = "page_end",
  "Page count" = "page_count", "Cited by" = "cited_by_count", "DOI" = "doi", "Link" = "url",
  "Affiliations" = "addresses", "Authors with affiliations" = "authors_with_addresses", "Abstract" = "abstract",
  "Author Keywords" = "keywords", "Index Keywords" = "keywords_plus", "Funding Details" = "funding_details",
  "Funding Texts" = "funding_texts", "References" = "references", "Correspondence Address" = "correspondence",
  "Editors" = "editors", "Publisher" = "publisher", "Sponsors" = "sponsors", "ISSN" = "issn", "ISBN" = "isbn",
  "CODEN" = "coden", "PubMed ID" = "pmid", "Language of Original Document" = "language",
  "Abbreviated Source Title" = "journal_short", "Document Type" = "type",
  "Publication Stage" = "publication_stage", "Open Access" = "open_access", "Source" = "database",
  "EID" = "source_id")

.sc_is_scopus_csv <- function(file) {
  if (!grepl("\\.csv$", file, ignore.case = TRUE)) return(FALSE)
  top <- readLines(file, n = 1L, warn = FALSE, encoding = "UTF-8")
  length(top) == 1L && all(vapply(c("EID", "Authors", "Source title"), grepl, logical(1), x = top, fixed = TRUE))
}

# The export as a table of text, every cell as it is written. With the data.table
# package the file is parsed several times faster; the table is the same either
# way (a test holds the two to be identical). fread() leaves a quotation mark
# written inside a quoted cell doubled, as it is in the file: it is made single.
.sc_csv_raw <- function(file, threads = 1L) {
  if (!requireNamespace("data.table", quietly = TRUE)) {
    return(utils::read.csv(file, stringsAsFactors = FALSE, check.names = FALSE, colClasses = "character",
                           encoding = "UTF-8", fileEncoding = "UTF-8-BOM", na.strings = character()))
  }
  raw <- data.table::fread(file, colClasses = "character", encoding = "UTF-8", na.strings = NULL, showProgress = FALSE,
                           data.table = FALSE, nThread = if (threads < 1L) data.table::getDTthreads() else threads, header = TRUE, sep = ",", quote = "\"")
  if (ncol(raw) > 0L) names(raw)[1L] <- sub("^\ufeff", "", names(raw)[1L])
  doubled <- vapply(raw, \(column) any(grepl("\"\"", column, fixed = TRUE)), logical(1))
  raw[doubled] <- lapply(raw[doubled], \(column) gsub("\"\"", "\"", column, fixed = TRUE))
  raw
}

# A cell with nothing in it, or with white space alone, is a missing value. Only a
# cell that starts with white space can be white space alone: the others are not trimmed to find out.
.sc_blank_to_na <- function(column) {
  known <- !is.na(column)
  empty <- known & !nzchar(column)
  first <- substr(column, 1L, 1L)
  spaced <- known & !empty & (first == " " | first == "\t" | first == "\n" | first == "\r")
  if (any(spaced)) empty[spaced] <- !nzchar(trimws(column[spaced]))
  column[empty] <- NA_character_
  column
}

# The columns the reading itself needs: they are read whatever is left out, and left out at the end.
.sc_csv_needed <- c("year", "cited_by_count", "authors_raw", "source_id")

.sc_csv_tidy <- function(file, drop = NULL, threads = 1L) {
  raw <- .sc_csv_raw(file, threads)
  if (nrow(raw) == 0L) .bad_input(sprintf("no record found in %s", file))
  fields <- ncol(raw)
  known <- names(raw) %in% names(.sc_csv_fields)
  names(raw)[known] <- .sc_csv_fields[names(raw)[known]]
  names(raw)[!known] <- gsub("^_+|_+$", "", gsub("[^a-z0-9]+", "_", tolower(names(raw)[!known])))
  # A column left out is not cleaned: the references alone are two thirds of a Scopus export.
  raw <- raw[setdiff(names(raw), setdiff(drop, .sc_csv_needed))]
  papers <- raw
  papers[] <- lapply(raw, .sc_blank_to_na)
  have <- \(column) if (column %in% names(papers)) papers[[column]] else rep(NA_character_, nrow(papers))
  # "& amp;" is looked for only in the cells that hold "amp;" at all.
  held <- lapply(papers, \(column) which(grepl("amp;", column, fixed = TRUE)))
  mangled <- vapply(names(papers), \(name) sum(grepl("& ?amp;", papers[[name]][held[[name]]])), integer(1))
  papers[mangled > 0L] <- lapply(names(papers)[mangled > 0L], \(name) {
    column <- papers[[name]]
    column[held[[name]]] <- gsub("& ?amp;", "&", column[held[[name]]])
    column
  })
  written_year <- have("year")
  # A year that is not a number becomes NA; it is counted below and kept as written in `year_raw`.
  papers$year <- suppressWarnings(as.integer(written_year))
  unread <- sum(!is.na(written_year) & is.na(papers$year))
  if (unread > 0L) papers$year_raw <- written_year
  papers$cited_by_count <- suppressWarnings(as.integer(have("cited_by_count")))
  # The names as written in full; Scopus puts each author's identifier after the
  # name, which is kept in `author_ids` and in `authors_raw`.
  papers$authors <- .bb_plain_names(.bb_full_names(gsub("[[:space:]]*\\([0-9]+\\)", "", have("authors_raw"))))
  message("read_data: every author is written under the full name, given names first, without special characters; the names as exported are in `authors_raw`")
  papers$file <- basename(file)
  # One reference between two "; ", the authors inside a reference joined by ",": see .rf_scopus_repair().
  repaired <- 0L
  if ("references" %in% names(papers)) {
    fixed <- .rf_scopus_repair(papers$references)
    papers$references <- fixed$references
    repaired <- fixed$repaired
  }
  repeated <- sum(duplicated(papers$source_id) & !is.na(papers$source_id))
  order <- c("title", "year", "journal", "type", "authors", "authors_short", "author_ids", "keywords",
             "keywords_plus", "addresses", "authors_with_addresses", "correspondence", "references",
             "cited_by_count", "open_access", "doi", "abstract")
  papers <- papers[c(intersect(order, names(papers)), setdiff(names(papers), order))]
  papers <- papers[setdiff(names(papers), drop)]
  message(sprintf("read_data: %s: %s records, %d columns%s%s%s%s", basename(file), format(nrow(papers), big.mark = ","),
                  fields,
                  if (unread > 0L) sprintf("; %d years not a number, kept in year_raw", unread) else "",
                  if (repeated > 0L) sprintf("; %s records repeat the record ID of another (kept; duplicates() lists them)",
                                            format(repeated, big.mark = ",")) else "",
                  if (sum(mangled) > 0L) sprintf("; %d values with \"& amp;\" written \"&\"", sum(mangled)) else "",
                  if (repaired > 0L) sprintf("; in %s reference lists the authors of a reference were separated by \";\" and are now by \",\"", format(repaired, big.mark = ",")) else ""))
  papers
}

# The country of each author, in the order of the authors, read from the field
# that states each author's address. An author at addresses in two countries has
# both ("Finland | Sweden"); an author whose address states no country has none.
.sc_author_countries <- function(papers, is_country, sep = ";") {
  stated <- strsplit(as.character(papers$authors_with_addresses), sep, fixed = TRUE)
  paper <- rep.int(seq_along(stated), lengths(stated))
  piece <- trimws(unlist(stated, use.names = FALSE))
  name <- trimws(sub(",.*$", "", piece, perl = TRUE))
  ending <- .sc_last_part(piece)
  country <- ifelse(is_country(ending), ending, NA_character_)
  listed <- strsplit(as.character(papers$authors_short), sep, fixed = TRUE)
  author_paper <- rep.int(seq_along(listed), lengths(listed))
  author <- trimws(unlist(listed, use.names = FALSE))
  key <- paste(author_paper, toupper(author))
  # Every stated country of an author, each once, in the order written.
  usable <- !is.na(country) & !duplicated(paste(paper, toupper(name), toupper(country)))
  found <- vapply(split(country[usable], paste(paper[usable], toupper(name[usable]))), paste, character(1),
                  collapse = " | ")
  of_author <- unname(found[key])
  of_author[is.na(of_author)] <- ""
  joined <- rep(NA_character_, nrow(papers))
  pasted <- vapply(split(of_author, author_paper), paste, character(1), collapse = "; ")
  joined[as.integer(names(pasted))] <- pasted
  joined[!grepl("[[:alpha:]]", joined)] <- NA_character_
  list(countries = joined, authors = length(author), placed = sum(nzchar(of_author)))
}
