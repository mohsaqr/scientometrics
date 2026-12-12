# ---- the exports data_read() reads, how each is told apart, and what is shared ------
#
# Every reader copies: each record is kept, and its fields under tidy names, as the
# export writes them. A table and a list of tags are kept whole; of a nested export
# (OpenAlex JSON, Crossref JSON, PubMed XML) the reader keeps the fields it names,
# which the help of data_read() lists. What a reader works out (the full names in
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
#' `data_formats()` lists every database and export format that
#' [data_read()] reads, the name its `format` argument takes for it, and
#' what the export holds of the cited references. It answers two questions
#' before a search is exported: which export to choose, and whether the
#' reference verbs will have references to work on.
#' `data_read(format = "auto")` tells every one of these apart by itself,
#' except `"generic"`, which is only read when asked for.
#'
#' @return A base `data.frame`, one row per format: `format` (the
#'   value of `data_read(format = )`), `database` (`"any"` for a format any
#'   source writes), `export` (the export as the database names it) and
#'   `references`: `"text"`, references as text, read by every reference
#'   verb; `"text, rewritten"`, references the database gives as fields,
#'   written as text in the Web of Science form, the export's own in
#'   `references_raw`; `"identifiers"`, the identifiers of the cited works,
#'   which [reference_match()] matches to the papers of the data but which
#'   hold no year; `"identifiers when exported"`, the same when the export
#'   includes them; `"none"`, the export has none; `"as written"`, whatever
#'   the file holds. Raises no error: it takes no argument.
#'
#' @examples
#' formats <- data_formats()
#' formats
#' subset(formats, database == "Scopus")
#' @seealso [data_read()]
#' @export
data_formats <- function() .rd_formats

# ---- reading text, whatever its encoding ---------------------------------------------

# The lines of a text file in UTF-8: a byte-order mark is dropped, a file in UTF-16 (the "Win" tab-delimited
# export of Web of Science) is read as UTF-16, and the "\r" of Windows line ends goes. The whole file read
# (`repair`, by default when every line is read) has its letters written twice in UTF-8 repaired (.rd_repair()).
.rd_lines <- function(file, n = -1L, repair = n < 0L) {
  start <- readBin(file, "raw", n = 2L)
  utf16 <- length(start) == 2L && ((start[1L] == as.raw(0xff) && start[2L] == as.raw(0xfe)) ||
                                     (start[1L] == as.raw(0xfe) && start[2L] == as.raw(0xff)))
  lines <- if (utf16) {
    # Turned into UTF-8 as a whole: a connection would turn it into the letters of the locale.
    text <- iconv(list(readBin(file, "raw", n = file.size(file))), "UTF-16", "UTF-8")
    all_lines <- strsplit(text, "\n", fixed = TRUE)[[1L]]
    if (n < 0L) all_lines else utils::head(all_lines, n)
  } else {
    readLines(file, n = n, warn = FALSE, encoding = "UTF-8")
  }
  if (length(lines)) lines[1L] <- sub("^\ufeff", "", lines[1L])
  lines <- enc2utf8(sub("\r$", "", lines))
  if (repair) .rd_repaired(lines, file, "lines") else lines
}

# read.csv() on a file in UTF-8, with or without a byte-order mark: the mark is passed over and the text is read as
# the bytes it is, marked UTF-8. `fileEncoding` would turn it into the letters of the locale, and lose those that
# the locale does not have, and so does type.convert(): without `colClasses`, the columns are read as text and those
# that hold plain signs alone are then converted as read.csv() converts them.
.rd_base_csv <- function(file, colClasses = NULL, na.strings = "NA", ...) {
  connection <- file(file, open = "rt")
  on.exit(close(connection), add = TRUE)
  if (identical(readBin(file, "raw", n = 3L), as.raw(c(0xef, 0xbb, 0xbf)))) {
    first <- readLines(connection, n = 1L, warn = FALSE, encoding = "UTF-8")
    pushBack(sub("^\ufeff", "", first), connection, encoding = "bytes")
  }
  table <- utils::read.csv(connection, encoding = "UTF-8", check.names = FALSE, stringsAsFactors = FALSE,
                           colClasses = colClasses %||% "character", na.strings = na.strings, ...)
  names(table) <- .bb_marked(names(table))
  if (is.null(colClasses)) {
    plain <- vapply(table, \(column) !any(Encoding(column) == "UTF-8"), logical(1))
    table[plain] <- lapply(table[plain], utils::type.convert, na.strings = na.strings, as.is = TRUE)
  }
  table
}

# A comma-separated export as a table of text, every cell as written (but for letters written twice in UTF-8,
# repaired by .rd_repair()), after `skip` lines. data.table reads it several times faster when it is installed;
# the table is the same (as in .sc_csv_raw()).
.rd_csv <- function(file, skip = 0L) {
  raw <- if (requireNamespace("data.table", quietly = TRUE)) {
    read <- data.table::fread(file, colClasses = "character", encoding = "UTF-8", na.strings = NULL, showProgress = FALSE,
                              data.table = FALSE, header = TRUE, sep = ",", quote = "\"", skip = skip, nThread = 1L)
    doubled <- vapply(read, \(column) any(grepl("\"\"", column, fixed = TRUE)), logical(1))
    read[doubled] <- lapply(read[doubled], \(column) gsub("\"\"", "\"", column, fixed = TRUE))
    read
  } else {
    .rd_base_csv(file, colClasses = "character", na.strings = character(), skip = skip)
  }
  if (ncol(raw) > 0L) names(raw)[1L] <- sub("^\ufeff", "", names(raw)[1L])
  .rd_repair_table(raw, file)
}

# A sheet of an Excel export as a table of text, after `skip` rows; `repair` as in .rd_lines().
.rd_excel <- function(file, skip = 0L, repair = TRUE) {
  .bb_needs_package("readxl", "reading an Excel export")
  sheet <- as.data.frame(readxl::read_excel(file, col_types = "text", skip = skip, .name_repair = "minimal"))
  sheet[] <- lapply(sheet, as.character)
  if (repair) .rd_repair_table(sheet, file) else sheet
}

# ---- text written twice in UTF-8 ----------------------------------------------------------

# The byte Windows-1252 gives each of these signs (the others of 0x80-0xFF are their own code point). A text
# written in UTF-8 and read again as Windows-1252 or Latin-1 shows a letter as two or three signs: "LÃ³pez" for
# "López", "studentsâ€™" for "students’". Every database exports some such cells.
# The signs are values and not names written in c(), which the C locale would lose (see .bb_plain_names()).
.rd_cp1252 <- stats::setNames(
  c(0x80, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x8a, 0x8b, 0x8c, 0x8e, 0x91, 0x92, 0x93, 0x94, 0x95,
    0x96, 0x97, 0x98, 0x99, 0x9a, 0x9b, 0x9c, 0x9e, 0x9f),
  c("\u20ac", "\u201a", "\u0192", "\u201e", "\u2026", "\u2020", "\u2021", "\u02c6", "\u2030", "\u0160",
    "\u2039", "\u0152", "\u017d", "\u2018", "\u2019", "\u201c", "\u201d", "\u2022", "\u2013", "\u2014",
    "\u02dc", "\u2122", "\u0161", "\u203a", "\u0153", "\u017e", "\u0178"))
# Letters written twice, one after the other: each the sign of a UTF-8 lead byte followed by the signs of its
# continuation bytes.
.rd_twice <- local({
  continuation <- sprintf("[\u0080-\u00bf%s]", paste(names(.rd_cp1252), collapse = ""))
  sprintf("(?:[\u00c2-\u00df]%1$s|[\u00e0-\u00ef]%1$s{2}|[\u00f0-\u00f4]%1$s{3})+", continuation)
})

# The signs of a run as the bytes they were read from, decoded as UTF-8; a run written three times decodes to
# another run and is decoded again (at most `depth` times). NA when the bytes are no readable text.
.rd_decode_run <- function(run, depth = 3L) {
  points <- utf8ToInt(run)
  bytes <- ifelse(points <= 255L, points, .rd_cp1252[intToUtf8(points, multiple = TRUE)])
  text <- rawToChar(as.raw(bytes))
  Encoding(text) <- "UTF-8"
  if (!validUTF8(text)) return(NA_character_)
  if (depth > 1L && grepl(sprintf("^%s$", .rd_twice), text, perl = TRUE)) return(.rd_decode_run(text, depth - 1L))
  # Only Latin letters and the common signs count as readable: a legitimate pair such as "×" or "Ó"
  # before a no-break space decodes to a Hebrew or Cyrillic letter and is left as written.
  if (grepl("^[\u00a0-\u024f\u2000-\u206f\u20a0-\u20cf\u2100-\u214f]+$", text, perl = TRUE)) {
    text
  } else NA_character_
}

# The text of each cell with every letter written twice in UTF-8 written once, every letter written as an HTML
# numeric code written as the letter, and without the noncharacters U+FFFE and U+FFFF (which make toupper() fail).
# A run of signs is replaced only when its bytes are Latin letters or common signs (.rd_decode_run()); a run that
# is not stays as written. `repaired` (an attribute) counts the cells changed.
.rd_repair <- function(text) {
  text <- as.character(text)
  original <- text
  odd <- !is.na(text) & grepl("[\ufffe\uffff]", text, perl = TRUE)
  if (any(odd)) text[odd] <- gsub("[\ufffe\uffff]", "", text[odd], perl = TRUE)
  # A letter written as an HTML numeric code ("Ga&#x0161;evi&#x0107;", "L&#x00F3;pez"): the letter itself. Its ";"
  # would otherwise cut a list of names in the middle of a name.
  coded <- !is.na(text) & grepl("&#(?:[xX][0-9A-Fa-f]{1,6}|[0-9]{1,7});", text, perl = TRUE)
  if (any(coded)) {
    pattern <- "&#(?:[xX][0-9A-Fa-f]{1,6}|[0-9]{1,7});"
    found <- regmatches(text[coded], gregexpr(pattern, text[coded], perl = TRUE))
    regmatches(text[coded], gregexpr(pattern, text[coded], perl = TRUE)) <- lapply(found, \(codes) {
      digits <- gsub("^&#[xX]?|;$", "", codes)
      point <- ifelse(grepl("^&#[xX]", codes), strtoi(digits, 16L), strtoi(digits, 10L))
      usable <- !is.na(point) & point >= 32L & point <= 0x10FFFFL & !(point >= 0xD800L & point <= 0xDFFFL) &
        !(point >= 0x7FL & point <= 0x9FL)
      letters <- codes
      letters[usable] <- vapply(point[usable], intToUtf8, character(1))
      # A tab or a line end written as a code ("&#13;" in OpenAlex abstracts) is a space. The two signs that part
      # the values of a cell are not written out as themselves, or one name would become two: ";" is ",", "|" is "/".
      letters[!is.na(point) & point %in% c(9L, 10L, 13L)] <- " "
      letters[!is.na(point) & point == 59L] <- ","
      letters[!is.na(point) & point == 124L] <- "/"
      letters
    })
  }
  twice <- !is.na(text) & grepl(.rd_twice, text, perl = TRUE)
  if (any(twice)) {
    cells <- text[twice]
    found <- regmatches(cells, gregexpr(.rd_twice, cells, perl = TRUE))
    runs <- unique(unlist(found, use.names = FALSE))
    decoded <- vapply(runs, .rd_decode_run, character(1), USE.NAMES = FALSE)
    regmatches(cells, gregexpr(.rd_twice, cells, perl = TRUE)) <- lapply(found, \(r) {
      at <- match(r, runs)
      ifelse(is.na(decoded[at]), r, decoded[at])
    })
    text[twice] <- cells
  }
  structure(text, repaired = sum(!is.na(text) & text != original))
}

# A text with .rd_repair() applied, and a message that names the file and counts the `unit`s repaired.
.rd_repaired <- function(text, file, unit = "cells") {
  repaired <- .rd_repair(text)
  .rd_repair_said(attr(repaired, "repaired"), file, unit)
  attr(repaired, "repaired") <- NULL
  repaired
}

# A table of text with .rd_repair() applied to every column; one message for the table.
.rd_repair_table <- function(table, file) {
  if (ncol(table) == 0L) return(table)
  repaired <- lapply(table, \(column) if (is.character(column)) .rd_repair(column) else column)
  .rd_repair_said(sum(vapply(repaired, \(column) attr(column, "repaired") %||% 0L, integer(1))), file, "cells")
  table[] <- lapply(repaired, \(column) {
    attr(column, "repaired") <- NULL
    column
  })
  table
}

# The message of a repair, when there was one.
.rd_repair_said <- function(count, file, unit) {
  if (count > 0L) {
    message(sprintf(paste0("data_read: %s: %d %s held letters written twice in UTF-8 (\"L\u00c3\u00b3pez\" for ",
                           "\"L\u00f3pez\"), as HTML codes (\"L&#x00F3;pez\") or the sign U+FFFE; repaired"),
                    basename(file), count, unit))
  }
}

# ---- names and values ---------------------------------------------------------------

# The tidy names of the columns of an export: those `known` lists by its own name, the others in lower case with
# "_" for what is not a letter or a digit ("Times Cited, All Databases" is times_cited_all_databases).
# Two columns never share a name: "X-Y" and "X Y" are x_y and x_y_1, so that neither is lost when the columns are
# then taken by name. A column `known` lists keeps its name before any other column that would be written the same.
.rd_names <- function(columns, known) {
  tidy <- .rd_plain_names(columns, known)
  listed_first <- order(!columns %in% names(known))
  tidy[listed_first] <- make.unique(tidy[listed_first], sep = "_")
  tidy
}

# The tidy name of each column by itself: two columns can be written the same (see .rd_names()).
.rd_plain_names <- function(columns, known) {
  columns <- as.character(columns)
  named <- columns %in% names(known)
  tidy <- columns
  tidy[named] <- known[columns[named]]
  tidy[!named] <- gsub("^_+|_+$", "", gsub("[^a-z0-9]+", "_", tolower(columns[!named])))
  tidy[is.na(tidy) | !nzchar(tidy)] <- "column"
  unname(tidy)
}

# Several values in one cell, joined by "; ". A ";" inside a value would cut it in two, so it is written ",".
.rd_join <- function(values) {
  values <- trimws(values[!is.na(values)])
  values <- values[nzchar(values)]
  if (length(values) == 0L) NA_character_ else paste(gsub(";", ",", values, fixed = TRUE), collapse = "; ")
}

# Values that belong to the authors in their order, one per author: a missing one is an empty place ("; ; "),
# so the n-th value stays the n-th author's. NA when no author has one. A value of white space alone is
# none; every list written by this helper for one record has as many places as the record has authors.
.rd_positional <- function(values) {
  values <- trimws(as.character(values))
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
  # Equal-length bylines (or reference lists) can be joined in a single vectorised paste.
  # Keep the original order inside each cell, including empty slots and literal NA values.
  if (length(cell) >= 1000L && !anyNA(cell) && !is.unsorted(cell)) {
    size <- tabulate(cell, nbins = n)
    start <- cumsum(size) - size
    for (k in unique(size[size > 0L & size <= 64L])) {
      rows <- which(size == k)
      fields <- lapply(seq_len(k), \(j) value[start[rows] + j])
      joined[rows] <- do.call(paste, c(fields, list(sep = sep)))
    }
    large <- which(size > 64L)
    if (length(large)) {
      joined[large] <- vapply(large, \(i) paste(value[start[i] + seq_len(size[i])], collapse = sep), character(1))
    }
    return(joined)
  }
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

# The names with initials of each cell of names ("; " between them): as written without the comma when the
# export writes initials ("Saqr, M." is "Saqr M."), worked out from a full name otherwise ("Saqr, Mohammed" and
# "Mohammed Saqr" are "Saqr M").
.rd_short_names <- function(cells) {
  written <- .rd_pieces(cells, ";")
  initials_only <- grepl(",[[:space:]]*(?:\\p{Lu}\\.?[ -]?)+$", written$value, perl = TRUE)
  short <- ifelse(initials_only, sub(",[[:space:]]*", " ", written$value), .rd_short_name(written$value))
  .rd_collect(written$cell, short, length(cells))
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

# The year of a date as written: the first number of four digits from 1500 to 2099 that stands as a word of its
# own ("2019 Nov", "2016/06/01/", "Article 12 2017"). A number inside a word is not a year: ERIC writes an article
# number before the year ("Article em1881 2020" is 2020). NA where the text states no year.
.rd_year <- function(text) {
  text <- as.character(text)
  pattern <- "(?:^|[^0-9A-Za-z])((?:1[5-9]|20)[0-9]{2})(?:[^0-9A-Za-z]|$)"
  dated <- !is.na(text) & grepl(pattern, text, perl = TRUE)
  year <- rep(NA_integer_, length(text))
  year[dated] <- as.integer(sub(paste0("^.*?", pattern, ".*$"), "\\1", text[dated], perl = TRUE))
  year
}

# What a reader says of the counts .rd_count() could not read.
.rd_count_said <- "%d citation counts not a whole number of 0 or more, kept in cited_by_count_raw"

# The years of a column as written. `year` is .rd_year() of each cell; `unread` counts the cells that state no
# year; `keep_raw` says that the column must be kept as written beside the numbers, which is so as soon as one
# cell is more than four digits ("2020 Jun", "2021a", "in press"): the number alone would not tell what was there.
.rd_years <- function(text) {
  text <- as.character(text)
  year <- .rd_year(text)
  unread <- sum(!is.na(text) & is.na(year))
  list(year = year, unread = unread, keep_raw = unread > 0L || any(!is.na(text) & !grepl("^[0-9]{4}$", text)))
}

# The counts of a column as written (the citations of a record). A count is a whole number of 0 or more that an
# integer holds: "12", " 12 " and "12.0" are 12. Anything else is no count and is NA, never a number made to fit:
# "1.9" is not 1, "-2" is not a count, "99999999999" is beyond an integer. `unread` marks those cells, so that
# the caller keeps the column as written beside the numbers.
.rd_count <- function(text) {
  text <- trimws(as.character(text))
  whole <- !is.na(text) & grepl("^[0-9]+(?:\\.0+)?$", text, perl = TRUE)
  whole[whole] <- as.numeric(text[whole]) <= .Machine$integer.max
  count <- rep(NA_integer_, length(text))
  count[whole] <- as.integer(as.numeric(text[whole]))
  list(count = count, unread = !is.na(text) & nzchar(text) & !whole)
}

# Every reader ends here: a blank cell is NA, the year and the citation count are numbers (a year that is not a
# number is kept as written in `year_raw` and counted), `authors` holds the full names, given names first,
# without special characters, the file and the database are named, and one message says what was read.
.rd_finish <- function(papers, file, database, fields, notes = character()) {
  papers[] <- lapply(papers, \(column) if (is.character(column)) .sc_blank_to_na(column) else column)
  have <- \(column) if (column %in% names(papers)) as.character(papers[[column]]) else rep(NA_character_, nrow(papers))
  written_year <- have("year")
  years <- .rd_years(written_year)
  papers$year <- years$year
  unread <- years$unread
  if (years$keep_raw) papers$year_raw <- written_year
  # A record without a year whose publication date states one takes the year of the date.
  from_date <- is.na(papers$year) & !is.na(.rd_year(have("publication_date")))
  if (any(from_date)) {
    papers$year[from_date] <- .rd_year(have("publication_date")[from_date])
    notes <- c(notes, sprintf("%d records without a year take the year of `publication_date`", sum(from_date)))
  }
  if ("cited_by_count" %in% names(papers)) {
    # A count that is not a whole number of 0 or more is left missing, counted, and kept as written in
    # `cited_by_count_raw` (see .rd_count()).
    written_count <- trimws(have("cited_by_count"))
    counts <- .rd_count(written_count)
    papers$cited_by_count <- counts$count
    if (any(counts$unread)) {
      papers$cited_by_count_raw <- written_count
      notes <- c(notes, sprintf(.rd_count_said, sum(counts$unread)))
    }
  }
  if (!"authors" %in% names(papers) && "authors_raw" %in% names(papers)) {
    papers$authors <- .bb_plain_names(.bb_full_names(papers$authors_raw))
  }
  papers$file <- basename(file)
  if (!"database" %in% names(papers)) papers$database <- database
  papers <- papers[c(intersect(.rd_order, names(papers)), setdiff(names(papers), .rd_order))]
  rownames(papers) <- NULL
  message(sprintf("data_read: %s (%s): %s%s%s", basename(file), database, .rd_summary(papers, fields, "fields"),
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
  if (has("^[[:space:]]*@[A-Za-z]+[[:space:]]*[{(]")) {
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
  if (grepl("authorships.author.display_name", header, fixed = TRUE) || .oa_is_web_csv(header) ||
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
         .bad_input(sprintf("`format` \"%s\" is not one data_read() reads; data_formats() lists them", format)))
}

# A table of named columns, read by bibnets::read_biblio(format = "generic") with the columns `...` names.
.rd_bibnets <- function(file, ...) {
  .bb_needs_package("bibnets", "data_read(format = \"generic\")")
  other <- bibnets::read_biblio(file, format = "generic", ...)
  message(sprintf("data_read: %s: %s records read by bibnets, which keeps its standard fields only",
                  basename(file), format(nrow(other), big.mark = ",")))
  other$file <- basename(file)
  papers <- data_bibnets(other)
  papers$id <- NULL
  papers
}
