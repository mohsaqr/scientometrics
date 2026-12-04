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

# The export as a table of text, every cell as it is written (letters written twice in UTF-8 repaired, see
# .rd_repair()). With the data.table
# package the file is parsed several times faster; the table is the same either
# way (a test holds the two to be identical). fread() leaves a quotation mark
# written inside a quoted cell doubled, as it is in the file: it is made single.
# `keep` marks the columns of the file to read, one value per column in the order of the header (NULL: all). A
# column that is not kept is passed over by the parser itself: it is never held in memory, nor repaired.
# `fast` is whether data.table does the parsing.
.sc_csv_raw <- function(file, threads = 1L, keep = NULL, fast = requireNamespace("data.table", quietly = TRUE)) {
  if (!fast) {
    classes <- if (is.null(keep)) "character" else ifelse(keep, "character", "NULL")
    return(.rd_repair_table(utils::read.csv(file, stringsAsFactors = FALSE, check.names = FALSE, colClasses = classes,
                                            encoding = "UTF-8", fileEncoding = "UTF-8-BOM", na.strings = character()), file))
  }
  # fread() is given `select` only when a column is left out: its header is otherwise read as before.
  chosen <- if (is.null(keep) || all(keep)) list() else list(select = which(keep))
  raw <- do.call(data.table::fread, c(list(file, colClasses = "character", encoding = "UTF-8", na.strings = NULL,
                                           showProgress = FALSE, data.table = FALSE,
                                           nThread = if (threads < 1L) data.table::getDTthreads() else threads,
                                           header = TRUE, sep = ",", quote = "\""), chosen))
  if (ncol(raw) > 0L && (is.null(keep) || isTRUE(keep[1L]))) names(raw)[1L] <- sub("^\ufeff", "", names(raw)[1L])
  doubled <- vapply(raw, \(column) any(grepl("\"\"", column, fixed = TRUE)), logical(1))
  raw[doubled] <- lapply(raw[doubled], \(column) gsub("\"\"", "\"", column, fixed = TRUE))
  .rd_repair_table(raw, file)
}

# The header of the export: the names of its columns as the file writes them, in their order, read without the
# records. It is what tells, before anything is parsed, which columns of the file are to be read.
.sc_csv_header <- function(file, fast = requireNamespace("data.table", quietly = TRUE)) {
  if (!fast) {
    # One record is asked for: read.csv() takes `nrows = 0` as no limit and would read the whole file.
    return(names(utils::read.csv(file, nrows = 1L, stringsAsFactors = FALSE, check.names = FALSE, colClasses = "character",
                                 encoding = "UTF-8", fileEncoding = "UTF-8-BOM", na.strings = character())))
  }
  header <- names(data.table::fread(file, nrows = 0L, colClasses = "character", encoding = "UTF-8", na.strings = NULL,
                                    showProgress = FALSE, data.table = FALSE, header = TRUE, sep = ",", quote = "\""))
  if (length(header) > 0L) header[1L] <- sub("^\ufeff", "", header[1L])
  header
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

# `drop` names the columns of the result to leave out. The header is read first and each of its columns given
# its tidy name, so that a column left out is not parsed at all: the references alone are two thirds of a Scopus
# export. The columns a derivation needs (.sc_csv_needed) are read all the same and left out once it is done.
# `only` names the columns to keep instead, and every other one is left out in the same way.
.sc_csv_tidy <- function(file, drop = NULL, threads = 1L, fast = requireNamespace("data.table", quietly = TRUE), only = NULL) {
  header <- .sc_csv_header(file, fast)
  fields <- length(header)
  # Two columns never share a name ("X-Y" and "X Y" are x_y and x_y_1): the second is not lost when the columns
  # are taken by name.
  tidy <- .rd_names(header, .sc_csv_fields)
  numbered <- tidy[tidy != .rd_plain_names(header, .sc_csv_fields)]
  # `only` names the columns wanted: every other column of the file is left out.
  if (!is.null(only)) drop <- setdiff(tidy, only)
  keep <- !tidy %in% setdiff(drop, .sc_csv_needed)
  raw <- .sc_csv_raw(file, threads, keep, fast)
  if (ncol(raw) != sum(keep)) {
    # The records do not have the columns of the header (a file cut or put together by hand): every column is read.
    raw <- .sc_csv_raw(file, threads, NULL, fast)
    tidy <- .rd_names(names(raw), .sc_csv_fields)
    numbered <- tidy[tidy != .rd_plain_names(names(raw), .sc_csv_fields)]
    if (!is.null(only)) drop <- setdiff(tidy, only)
    keep <- !tidy %in% setdiff(drop, .sc_csv_needed)
    fields <- ncol(raw)
    raw <- raw[keep]
  }
  if (nrow(raw) == 0L) .bad_input(sprintf("no record found in %s", file))
  names(raw) <- tidy[keep]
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
  # The year and the citation count are read by the rules every reader follows (.rd_years(), .rd_count()). A year
  # written with more beside it ("2022 Jun") is read from the text; a year that is not a number is NA and counted.
  # As soon as one year is more than four digits the column is kept as written in `year_raw`. A count that is not
  # a whole number of 0 or more ("1.9", "-2") is NA, never a number made to fit, and the column is kept as
  # written in `cited_by_count_raw`.
  written_year <- have("year")
  years <- .rd_years(written_year)
  papers$year <- years$year
  if (years$keep_raw) papers$year_raw <- written_year
  written_count <- have("cited_by_count")
  counts <- .rd_count(written_count)
  papers$cited_by_count <- counts$count
  if (any(counts$unread)) papers$cited_by_count_raw <- written_count
  # The names as written in full; Scopus puts each author's identifier after the
  # name, which is kept in `author_ids` and in `authors_raw`.
  papers$authors <- .bb_plain_names(.bb_full_names(gsub("[[:space:]]*\\([0-9]+\\)", "", have("authors_raw"))))
  papers$file <- basename(file)
  # One reference between two "; ", the authors inside a reference joined by ",": see .rf_scopus_repair().
  if ("references" %in% names(papers)) papers$references <- .rf_scopus_repair(papers$references)$references
  repeated <- sum(duplicated(papers$source_id) & !is.na(papers$source_id))
  order <- c("title", "year", "journal", "type", "authors", "authors_short", "author_ids", "keywords",
             "keywords_plus", "addresses", "authors_with_addresses", "correspondence", "references",
             "cited_by_count", "open_access", "doi", "abstract")
  papers <- papers[c(intersect(order, names(papers)), setdiff(names(papers), order))]
  papers <- papers[setdiff(names(papers), drop)]
  # The columns the reading adds (the names in full, the file) are kept only when they are wanted too.
  if (!is.null(only)) papers <- papers[intersect(names(papers), only)]
  message(sprintf("data_read: %s: %s%s%s%s%s", basename(file), .rd_summary(papers, fields, "columns"),
                  if (years$unread > 0L) sprintf("; %d years not a number, kept in year_raw", years$unread) else "",
                  if (any(counts$unread)) paste0("; ", sprintf(.rd_count_said, sum(counts$unread))) else "",
                  if (length(numbered) > 0L) sprintf("; %d columns have the name of another column and are numbered (%s)",
                                                     length(numbered), paste(numbered, collapse = ", ")) else "",
                  if (repeated > 0L) sprintf("; %s records repeat the record ID of another (kept; data_duplicates() lists them)",
                                            format(repeated, big.mark = ",")) else ""))
  papers
}

# The country of each author, in the order of the authors, read from the field
# that states each author's address. An author at addresses in two countries has
# both ("Finland | Sweden"); an author whose address states no country has none.
.sc_author_countries <- function(papers, is_country, sep = ";") {
  stated <- strsplit(as.character(papers$authors_with_addresses), sep, fixed = TRUE)
  paper <- rep.int(seq_along(stated), lengths(stated))
  # A generational suffix stands after the name's first comma ("Boothe M., Jr., New York University, ...");
  # it is dropped on both sides, or the name before the comma never meets the author list's "Boothe M., Jr.".
  suffix <- ",\\s*(Jr|Sr|II|III|IV)\\.?(?=\\s*(,|$))"
  piece <- trimws(sub(suffix, "", unlist(stated, use.names = FALSE), perl = TRUE))
  name <- trimws(sub(",.*$", "", piece, perl = TRUE))
  ending <- .sc_last_part(piece)
  country <- ifelse(is_country(ending), ending, NA_character_)
  listed <- strsplit(as.character(papers$authors_short), sep, fixed = TRUE)
  author_paper <- rep.int(seq_along(listed), lengths(listed))
  author <- trimws(sub(suffix, "", unlist(listed, use.names = FALSE), perl = TRUE))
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
