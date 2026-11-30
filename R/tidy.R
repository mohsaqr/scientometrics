#' A tidy bibliography
#'
#' @description
#' Every verb of this package works on one shape of data: a data frame with
#' one row per paper and plain columns under plain names. `as_tidy()` gives
#' that shape to a bibliometrix data frame (`AU`, `DE`, `PY`, ...) or to a
#' frame with list-columns, and gives every paper an `id`.
#' `as_bibliometrix()` is the way back, for bibliometrix and biblioshiny.
#'
#' @details
#' The columns, when the data has them: `id` (made here: `P00001`, ... in the
#' order of the rows), `label` (first author, year, journal), `title`, `year`,
#' `journal`, `type`, `doi`, `abstract`, `cited_by_count`, and, with several
#' values in a cell separated by `;`: `authors`, `keywords`, `keywords_plus`,
#' `institutions`, `country` (the article's countries), `references`.
#' `corresponding_country` and `institution` are the corresponding author's. A column the vocabulary does not know keeps
#' its name. An `id` already there is kept. [to_long()] gives one row per
#' value in place of the `;`.
#'
#' The verbs also take a bibliometrix data frame as it is; the cleaners return
#' tidy data whatever they were given.
#'
#' @param data A data frame with one row per paper: a bibliometrix data
#'   frame, a tidy bibliography, or the result of `bibnets::read_biblio()`.
#'
#' @return `as_tidy()`: a base data frame, one row per paper, `id` first,
#'   no list-columns. `as_bibliometrix()`: a data frame of class
#'   `bibliometrixDB` under bibliometrix's tags, the fields of several values
#'   and the names in capitals, the row names set to `SR`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` when `data` is not a data frame with at
#' least one row, or when an `id` is repeated or missing.
#'
#' @examples
#' M <- data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "TEDRE M"),
#'   DE = c("LEARNING ANALYTICS;MOOCS", "COMPUTING EDUCATION"),
#'   PY = c(2023, 2024),
#'   SO = c("COMPUTERS AND EDUCATION", "ACM TRANSACTIONS ON COMPUTING EDUCATION"),
#'   TC = c(41, 3)
#' )
#' papers <- as_tidy(M)
#' papers
#' frequencies(papers, what = "authors")
#' as_bibliometrix(papers)
#' @seealso [read_data()], [to_long()], [analysis()]
#' @export
as_tidy <- function(data) {
  if (!(is.data.frame(data) && nrow(data) >= 1L)) .bad_input("`data` must be a data frame with one row per paper")
  # Only a column that holds lists is rewritten: the others are taken as they are, not copied.
  columns <- as.list(data)
  listed <- vapply(columns, is.list, logical(1))
  columns[listed] <- lapply(columns[listed], .bb_flat)
  papers <- list2DF(columns)
  names(papers) <- make.unique(.bb_tidy_names(names(data)))
  if ("id" %in% names(papers)) {
    if (anyNA(papers$id) || anyDuplicated(papers$id) > 0L) .bad_input("`id` must be present and different for every paper")
  } else {
    papers$id <- sprintf("P%0*d", max(5L, nchar(nrow(papers))), seq_len(nrow(papers)))
  }
  rownames(papers) <- NULL
  papers[c("id", setdiff(names(papers), "id"))]
}

#' @rdname as_tidy
#' @export
as_bibliometrix <- function(data) {
  if (!(is.data.frame(data) && nrow(data) >= 1L)) .bad_input("`data` must be a data frame with one row per paper")
  tagged <- .bb_internal(data, alias = FALSE)
  if (!"SR" %in% names(tagged) && "id" %in% names(tagged)) tagged$SR <- tagged$id
  capitals <- intersect(c("AU", "AF", "DE", "ID", "AU_UN", "AU1_UN", "AU_CO", "AU1_CO", "SO", "JI", "DT", "TI", "SR"),
                        names(tagged))
  # bibliometrix separates with ";" alone and compares in capitals.
  tagged[capitals] <- lapply(tagged[capitals], \(column) toupper(gsub("\\s*;\\s*", ";", as.character(column))))
  if ("SR" %in% names(tagged) && !anyNA(tagged$SR) && anyDuplicated(tagged$SR) == 0L) rownames(tagged) <- tagged$SR
  class(tagged) <- c("bibliometrixDB", "data.frame")
  tagged
}

#' Read bibliographic files into a tidy bibliography
#'
#' @description
#' Reads a file, several files or a folder of exports and returns the tidy
#' shape of [as_tidy()]: one row per paper, plain columns, an `id` for
#' every paper. Nothing the export holds is thrown away.
#'
#' @details
#' A Scopus BibTeX export is read here and only copied: every record and
#' every field is kept, under a tidy name and as it is written. Nothing is
#' worked out and nothing is assumed.
#'
#' * `authors` are the names as written, the BibTeX `and` between them
#'   written `;`; the field itself is kept as `authors_raw`.
#' * `cited_by_count` and `open_access` are read out of `note`, where Scopus
#'   states them; `note` is kept. A note without a count leaves the count
#'   missing.
#' * `year` is a number; a year that is not one is left missing, counted in
#'   the message and kept in `year_raw`.
#' * A field written twice in a record keeps both values.
#' * `file` names the file a record came from, `export_date` the date in
#'   its header, `source_id` the record's key and `entry_type` its BibTeX
#'   type.
#'
#' The reader gives no country, no institution and no judgement on repeated
#' records: [extract_countries()], [clean_institutions()] and
#' [duplicates()] do that on request and report what they did.
#'
#' A Scopus CSV export is read here too, and is the richer of the two: it
#' states the author identifiers (`author_ids`), which author is at which
#' address (`authors_with_addresses`), the references and the funding. Every
#' column is kept; `authors` are the full names, `authors_short` the names
#' with initials. Records that repeat a record ID are kept and counted.
#'
#' Every other format is read by `bibnets::read_biblio()`, which keeps its
#' standard fields only; a message says so.
#'
#' @param path A file, several files, or a folder.
#' @param format The format; `"auto"` (default) detects it. `"scopus_bibtex"`,
#'   `"scopus_csv"`,
#'   or one of the formats of `bibnets::read_biblio()`: `"scopus"`, `"wos"`,
#'   `"wos_tab"`, `"bibtex"`, `"ris"`, `"dimensions"`, `"lens"`,
#'   `"openalex_csv"`, `"generic"`.
#' @param cores How many files are read at the same time. Default 1. Reading
#'   is the same whatever the number; on Windows it is always 1, with a
#'   warning.
#' @param drop Columns left out, by their names in the result, such as
#'   `"references"`: in a Scopus export the references are about two thirds
#'   of the data, and a corpus that does not fit in memory with them may
#'   fit without. Default `NULL`: every column is kept.
#' @param ... Further arguments of `bibnets::read_biblio()`.
#'
#' @return A base data frame, one row per record, as [as_tidy()] returns
#'   it. The key each source gave its record is kept as `source_id`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a path that holds no file or a file
#' without a record; `scientometrics_missing_package` when a format needs
#' bibnets and it is not installed.
#'
#' @examples
#' \dontrun{
#' papers <- read_data("exports/")
#' analysis(papers)
#' }
#' @seealso [as_tidy()]
#' @export
read_data <- function(path, format = "auto", cores = 1, drop = NULL, ...) {
  if (!(is.character(path) && length(path) >= 1L && !anyNA(path))) .bad_input("`path` must name files or a folder")
  .bb_one_string(format, "format")
  .bb_whole(cores, "cores")
  if (!(is.null(drop) || (is.character(drop) && !anyNA(drop)))) .bad_input("`drop` must name columns, such as \"references\"")
  # A folder gives its files; a folder inside it is not a file to read.
  files <- unlist(lapply(path, \(one) {
    if (!dir.exists(one)) return(one)
    inside <- list.files(one, full.names = TRUE)
    inside[!dir.exists(inside)]
  }))
  if (length(files) == 0L || !all(file.exists(files))) {
    .bad_input(sprintf("no file at %s", paste(path, collapse = ", ")))
  }
  ours <- if (format == "auto") vapply(files, .sc_is_scopus_bib, logical(1)) else {
    rep(format == "scopus_bibtex", length(files))
  }
  ours_csv <- if (format == "auto") vapply(files, .sc_is_scopus_csv, logical(1)) else {
    rep(format == "scopus_csv", length(files))
  }
  one_file <- \(i) {
    if (ours[i]) {
      papers <- .sc_tidy(.sc_parse(files[i]), files[i])
      return(papers[setdiff(names(papers), drop)])
    }
    # One file at a time has the cores to itself; files read side by side have one each.
    if (ours_csv[i]) return(.sc_csv_tidy(files[i], drop, threads = if (cores > 1) 1L else 0L))
    .bb_needs_package("bibnets", "read_data()")
    other <- bibnets::read_biblio(files[i], format = format, ...)
    message(sprintf("read_data: %s: %s records read by bibnets, which keeps its standard fields only",
                    basename(files[i]), format(nrow(other), big.mark = ",")))
    other$file <- basename(files[i])
    # bibnets' records in the vocabulary of this package; the key of the source is kept as `source_id`,
    # and the ids are given again once every file is read.
    papers <- from_bibnets(other)
    papers$id <- NULL
    papers[setdiff(names(papers), drop)]
  }
  # What each file says while it is read is kept and said here: a file read on another core cannot say it itself.
  heard <- \(i) {
    said <- character()
    papers <- withCallingHandlers(one_file(i), message = \(m) {
      said <<- c(said, sub("\n$", "", conditionMessage(m)))
      invokeRestart("muffleMessage")
    })
    list(papers = papers, said = said)
  }
  read <- .bb_parallel(seq_along(files), heard, min(cores, length(files)))
  # A sentence that is the same for every file is said once.
  invisible(lapply(unique(unlist(lapply(read, `[[`, "said"))), message))
  read <- lapply(read, `[[`, "papers")
  as_tidy(.bb_stack_frames(read))
}

# Several data frames as one, a column at a time: the rows of the first, then of the second, and so on.
# A column one frame lacks is empty for its rows. One pass over each column, where rbind() makes many.
.bb_stack_frames <- function(frames) {
  if (length(frames) == 1L) return(frames[[1L]])
  columns <- unique(unlist(lapply(frames, names)))
  rows <- vapply(frames, nrow, integer(1))
  stacked <- lapply(stats::setNames(nm = columns), \(column) {
    unlist(lapply(seq_along(frames), \(i) frames[[i]][[column]] %||% rep(NA, rows[[i]])), use.names = FALSE)
  })
  list2DF(stacked)
}

# The column each field of several values is held in.
.bb_long_columns <- c(authors = "authors", keywords = "keywords", keywords_plus = "keywords_plus",
                      institutions = "institutions", countries = "country", references = "references")
.bb_long_fields <- c(authors = "author", keywords = "keyword", keywords_plus = "keyword_plus",
                     institutions = "institution", countries = "country", references = "reference")

#' One row per value: the long form of a field
#'
#' @description
#' `to_long()` splits a field of several values into one row per paper
#' and value. `to_wide()` puts a long table back into a bibliography, so
#' a field can be edited in the long form and returned.
#'
#' @param data A bibliography ([as_tidy()]) or a bibliometrix data frame.
#' @param what The field: `"authors"` (default), `"keywords"`,
#'   `"keywords_plus"`, `"institutions"`, `"countries"` or `"references"`.
#' @param sep The separator of the values. Default `";"`.
#' @param long A long table as `to_long()` returns it: `id`, the value
#'   and `position`.
#'
#' @return `to_long()`: a data frame, one row per paper and value: `id`,
#'   the value (`author`, `keyword`, `keyword_plus`, `institution`, `country`
#'   or `reference`) and `position` (its place in the paper's list). A paper
#'   without a value has no row. `to_wide()`: `data` with the field
#'   replaced by the values of `long`, in the order of `position`; a paper
#'   without rows in `long` gets `NA`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `what` or `sep`, a
#' missing field, a `long` without its columns, or an `id` of `long` that
#' `data` does not have.
#'
#' @examples
#' papers <- as_tidy(data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "TEDRE M"),
#'   PY = c(2023, 2024)
#' ))
#' long <- to_long(papers, what = "authors")
#' long
#' to_wide(papers, long, what = "authors")
#' @seealso [as_tidy()]
#' @export
to_long <- function(data, what = c("authors", "keywords", "keywords_plus", "institutions", "countries",
                                       "references"), sep = ";") {
  what <- match.arg(what)
  .bb_one_string(sep, "sep")
  papers <- as_tidy(data)
  column <- .bb_long_columns[[what]]
  .bb_needs(papers, column)
  long <- if (what == "references") {
    # A title may hold the separator: references are split where one begins.
    cited <- .rf_split(papers[[column]], sep)
    data.frame(id = papers$id[cited$paper], value = cited$reference, position = sequence(tabulate(cited$paper)),
               stringsAsFactors = FALSE)
  } else {
    pieces <- strsplit(as.character(papers[[column]]), sep, fixed = TRUE)
    data.frame(id = rep(papers$id, lengths(pieces)), value = trimws(unlist(pieces, use.names = FALSE)),
               position = sequence(lengths(pieces)), stringsAsFactors = FALSE)
  }
  long <- long[!is.na(long$value) & nzchar(long$value), ]
  # The place among the values kept, so an empty piece leaves no gap.
  long$position <- as.integer(stats::ave(long$position, long$id, FUN = seq_along))
  names(long)[2L] <- .bb_long_fields[[what]]
  rownames(long) <- NULL
  long
}

#' @rdname to_long
#' @export
to_wide <- function(data, long, what = c("authors", "keywords", "keywords_plus", "institutions", "countries",
                                             "references"), sep = ";") {
  what <- match.arg(what)
  .bb_one_string(sep, "sep")
  papers <- as_tidy(data)
  value <- .bb_long_fields[[what]]
  if (!(is.data.frame(long) && all(c("id", value) %in% names(long)))) {
    .bad_input(sprintf("`long` must be a data frame with the columns `id` and `%s`", value))
  }
  if (!all(long$id %in% papers$id)) {
    .bad_input(sprintf("%d rows of `long` have an `id` that `data` does not", sum(!long$id %in% papers$id)))
  }
  place <- if ("position" %in% names(long)) long$position else seq_len(nrow(long))
  ordered <- long[order(match(long$id, papers$id), place), ]
  joined <- tapply(as.character(ordered[[value]]), factor(ordered$id, levels = papers$id),
                   paste, collapse = paste0(sep, " "))
  papers[[.bb_long_columns[[what]]]] <- unname(as.vector(joined))
  papers
}


#' Keep or leave out the papers of some years
#'
#' @description
#' Takes years in or out of a bibliography before it is analysed: the
#' current year, which is not over; the early-access records dated ahead;
#' the first sparse years of a field. Every function then works on the
#' years that remain.
#'
#' @details
#' With `include`, a paper without a year is left out, since it is in none
#' of the years asked for; with `exclude` alone it is kept. The message
#' counts the papers left out, year by year, and nothing is dropped
#' without being counted there.
#'
#' @param data A bibliography ([as_tidy()], [read_data()]) or a bibliometrix
#'   data frame.
#' @param include The years to keep, such as `2011:2025`. Default `NULL`:
#'   every year.
#' @param exclude The years to leave out, such as `2026` or `2026:2027`.
#'   Default `NULL`: none.
#'
#' @return The bibliography, tidy, with the papers of the years that remain.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `include` or
#' `exclude`, when neither is given, when the data has no `year`, and when
#' no paper would remain.
#'
#' @examples
#' papers <- as_tidy(data.frame(journal = c("A", "B", "A", "A"), year = c(2024, 2025, 2026, NA)))
#' filter_years(papers, exclude = 2026)
#' filter_years(papers, include = 2024:2025)
#' @seealso [read_data()], [analysis()]
#' @export
filter_years <- function(data, include = NULL, exclude = NULL) {
  papers <- as_tidy(data)
  .bb_needs(papers, "year")
  years_given <- \(value) is.numeric(value) && length(value) >= 1L && !anyNA(value) && all(value == round(value))
  if (is.null(include) && is.null(exclude)) .bad_input("give `include`, `exclude` or both: the years to keep or to leave out")
  if (!is.null(include) && !years_given(include)) .bad_input("`include` must be years, such as 2011:2025")
  if (!is.null(exclude) && !years_given(exclude)) .bad_input("`exclude` must be years, such as 2026")
  year <- .bb_number(papers$year)
  kept <- if (is.null(include)) rep(TRUE, length(year)) else !is.na(year) & year %in% include
  if (!is.null(exclude)) kept <- kept & !(year %in% exclude)
  if (!any(kept)) .bad_input("no paper would remain")
  left <- table(ifelse(is.na(year[!kept]), "no year", format(year[!kept], trim = TRUE)))
  message(sprintf("filter_years: %s of %s papers left out%s; %s remain", format(sum(!kept), big.mark = ","),
                  format(length(kept), big.mark = ","),
                  if (sum(!kept) > 0L) sprintf(" (%s)", paste(sprintf("%s: %s", names(left), format(as.integer(left), big.mark = ",", trim = TRUE)),
                                                              collapse = ", ")) else "",
                  format(sum(kept), big.mark = ",")))
  remaining <- papers[kept, , drop = FALSE]
  rownames(remaining) <- NULL
  remaining
}


# Every person under the full name, given names first: "Saqr, Mohammed" becomes
# "Mohammed Saqr". A name written without a comma (a group, a single name) or with
# more than one (a suffix after the family name) is left as it is written.
.bb_full_names <- function(cells, sep = ";") {
  cells <- as.character(cells)
  pieces <- strsplit(cells, sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  name <- trimws(unlist(pieces, use.names = FALSE))
  one_comma <- !is.na(name) & lengths(regmatches(name, gregexpr(",", name, fixed = TRUE))) == 1L
  name[one_comma] <- trimws(paste(sub("^[^,]*,[[:space:]]*", "", name[one_comma]), sub("[[:space:]]*,.*$", "", name[one_comma])))
  keep <- !is.na(name) & nzchar(name)
  joined <- vapply(split(name[keep], paper[keep]), paste, character(1), collapse = paste0(sep, " "))
  full <- rep(NA_character_, length(cells))
  full[as.integer(names(joined))] <- joined
  full
}


# Names without their special characters: "Gasevic" for the name written with a
# caron and an acute. A letter is written as its plain letter; a name in a script
# with no plain letters (Chinese, Cyrillic, Greek) is left as it is, and so is such
# a letter inside a Latin name. An apostrophe that is part of the name (O'Brien)
# is kept.
.bb_plain_names <- function(x) {
  x <- as.character(x)
  special <- !is.na(x) & grepl("[^ -~]", x)
  if (!any(special)) return(x)
  # Letters the transliteration of some systems does not know, written by hand.
  by_hand <- c("ø" = "o", "Ø" = "O", "ł" = "l", "Ł" = "L", "đ" = "d", "Đ" = "D",
               "ı" = "i", "ß" = "ss", "æ" = "ae", "Æ" = "AE", "œ" = "oe", "Œ" = "OE",
               "þ" = "th", "Þ" = "Th", "ð" = "d", "Ð" = "D", "’" = "'", "‘" = "'",
               "‐" = "-", "‑" = "-", "–" = "-", " " = " ", "­" = "",
               "ǎ" = "a", "Ǎ" = "A", "ǐ" = "i", "Ǐ" = "I", "ǒ" = "o", "Ǒ" = "O",
               "ǔ" = "u", "Ǔ" = "U", "ẽ" = "e", "Ẽ" = "E", "ḿ" = "m", "Ḿ" = "M")
  written <- Reduce(\(text, letter) gsub(letter, by_hand[[letter]], text, fixed = TRUE), names(by_hand), x[special])
  # An accent written as a mark of its own after the letter goes, and the letter stays.
  written <- gsub("\\p{M}", "", written, perl = TRUE)
  # Letter by letter, so that one letter with no plain form stays as it is and the
  # rest of the name is still written plainly.
  letters_of <- strsplit(written, "", fixed = TRUE)
  flat <- unlist(letters_of, use.names = FALSE)
  odd <- grepl("[^ -~]", flat)
  turned <- iconv(flat[odd], "UTF-8", "ASCII//TRANSLIT")
  # The signs some systems write beside a letter for its accent ('e for an e with an acute) go.
  turned <- gsub("[\"'^~`]", "", turned)
  known <- !is.na(turned) & nzchar(turned) & !grepl("?", turned, fixed = TRUE)
  flat[odd][known] <- turned[known]
  x[special] <- vapply(split(flat, rep.int(seq_along(letters_of), lengths(letters_of))), paste, character(1),
                       collapse = "")
  x
}
