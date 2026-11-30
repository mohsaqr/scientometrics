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
#' Reads a file, several files or a folder of exports of Scopus, Web of
#' Science, Dimensions, Lens, OpenAlex, PubMed, the Cochrane Library or
#' Crossref, and returns the tidy shape of [as_tidy()]: one row per paper,
#' plain columns, an `id` for every paper. Nothing the export holds is
#' thrown away. [read_formats()] lists every format read.
#'
#' @details
#' Every export is read by a reader of this package, which copies: every
#' record and every field is kept, under a tidy name and as it is written.
#' What a reader works out is said in a message, and the field as exported
#' is kept beside it:
#'
#' * `authors` are the full names, given names first, without special
#'   characters; the names as exported are in `authors_raw`, the names with
#'   initials (where the export gives them) in `authors_short`.
#' * `year` and `cited_by_count` are numbers; a year that is not a number,
#'   or a date, is kept as written in `year_raw`.
#' * Where the export states which author is at which address (Scopus CSV,
#'   Web of Science C1, PubMed, Dimensions raw affiliations), the pairs are
#'   in `authors_with_addresses`, in the form [extract_countries()] reads;
#'   `addresses` lists each address once.
#' * `file` names the file a record came from, `database` the database and
#'   `source_id` the database's key for the record.
#'
#' The fields of the Web of Science tags are named as follows: `authors_short`
#' (AU), `authors_raw` (AF), `addresses_raw` (C1 as written), `affiliations`
#' (C3), `correspondence` (RP), `emails` (EM), `researcher_ids` (RI),
#' `orcids` (OI), `funding_details` (FU), `funding_texts` (FX),
#' `categories` (WC), `research_areas` (SC), `cited_by_count` (TC),
#' `cited_by_count_all` (Z9), `journal_short` (JI), `journal_j9` (J9),
#' `keywords` (DE), `keywords_plus` (ID), `source_id` (UT); every other tag
#' has its own name (see the reference of [read_formats()]).
#'
#' References are kept as the export writes them, one reference between
#' two `"; "`. Dimensions and Crossref give the parts of a reference as
#' fields; they are written as text in the Web of Science form (`FAMILY I,
#' YEAR, SOURCE, Vvolume, Ppage, DOI doi`), which every reference verb
#' reads, and the export's own is kept in `references_raw`. OpenAlex and
#' Lens give the identifiers of the cited works, which [match_references()]
#' matches to the papers of the data but which hold no year.
#'
#' The Scopus readers repair the references whose authors Scopus separated
#' with `";"`. A Scopus BibTeX export gives `cited_by_count` and
#' `open_access` in `note`, which is kept.
#'
#' `format = "auto"` tells each file's format by its first lines. A file
#' named in `path` that is no export read here is an error; in a folder,
#' such a file (a zip archive, a note) is passed over and named in a
#' message. A folder may hold the exports of several databases.
#'
#' @param path A file, several files, or a folder.
#' @param format The format; `"auto"` (default) detects it for each file.
#'   One of `read_formats()$format`, such as `"wos_plaintext"`,
#'   `"scopus_csv"` or `"pubmed_medline"`; the names bibnets uses
#'   (`"scopus"`, `"wos"`, `"wos_tab"`, `"bibtex"`, `"ris"`,
#'   `"dimensions"`, `"lens"`, `"openalex_csv"`) are read as the formats of
#'   those names; `"generic"` reads a table of named columns through
#'   `bibnets::read_biblio()`.
#' @param cores How many files are read at the same time. Default 1. Reading
#'   is the same whatever the number; on Windows it is always 1, with a
#'   warning.
#' @param drop Columns left out, by their names in the result, such as
#'   `"references"`: in a Scopus export the references are about two thirds
#'   of the data, and a corpus that does not fit in memory with them may
#'   fit without. Default `NULL`: every column is kept.
#' @param ... Further arguments of `bibnets::read_biblio()`, for
#'   `format = "generic"`.
#'
#' @return A base data frame, one row per record, as [as_tidy()] returns
#'   it: `id` first, then `title`, `year`, `journal`, `type`, `authors` and
#'   the other fields the exports hold; a field one file lacks is `NA` for
#'   its records.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a path that holds no file, a file
#' without a record, a file whose format cannot be told, or a `format` not
#' read here; `scientometrics_missing_package` when a format needs a package
#' that is not installed (readxl for Excel, jsonlite for JSON, xml2 for
#' PubMed XML, bibnets for `"generic"`).
#'
#' @examples
#' records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
#' papers <- read_data(records)
#' papers
#' read_formats()
#' @seealso [read_formats()], [as_tidy()], [extract_countries()]
#' @export
read_data <- function(path, format = "auto", cores = 1, drop = NULL, ...) {
  if (!(is.character(path) && length(path) >= 1L && !anyNA(path))) .bad_input("`path` must name files or a folder")
  .bb_one_string(format, "format")
  .bb_whole(cores, "cores")
  if (!(is.null(drop) || (is.character(drop) && !anyNA(drop)))) .bad_input("`drop` must name columns, such as \"references\"")
  if (format %in% names(.rd_aliases)) format <- .rd_aliases[[format]]
  if (!format %in% c("auto", .rd_formats$format)) {
    .bad_input(sprintf("`format` \"%s\" is not one read_data() reads; read_formats() lists them", format))
  }
  # A folder gives its files; a folder inside it is not a file to read.
  found <- lapply(path, \(one) {
    if (!dir.exists(one)) return(data.frame(file = one, named = TRUE))
    inside <- list.files(one, full.names = TRUE)
    inside <- inside[!dir.exists(inside)]
    data.frame(file = inside, named = rep(FALSE, length(inside)))
  })
  found <- do.call(rbind, found)
  files <- found$file
  if (length(files) == 0L || !all(file.exists(files))) {
    .bad_input(sprintf("no file at %s", paste(path, collapse = ", ")))
  }
  formats <- if (format == "auto") vapply(files, .rd_detect, character(1), USE.NAMES = FALSE) else rep(format, length(files))
  unknown <- is.na(formats)
  if (any(unknown & found$named)) {
    .bad_input(sprintf("the format of %s cannot be told; give `format` (read_formats() lists them)",
                       paste(basename(files[unknown & found$named]), collapse = ", ")))
  }
  if (any(unknown)) {
    message(sprintf("read_data: %d files in the folder are no export read here and are passed over: %s", sum(unknown),
                    paste(basename(files[unknown]), collapse = ", ")))
    files <- files[!unknown]
    formats <- formats[!unknown]
    if (length(files) == 0L) .bad_input(sprintf("no export read here in %s", paste(path, collapse = ", ")))
  }
  one_file <- \(i) {
    # One file at a time has the cores to itself; files read side by side have one each.
    papers <- if (formats[i] == "scopus_csv") .sc_csv_tidy(files[i], drop, threads = if (cores > 1) 1L else 0L) else {
      .rd_read(files[i], formats[i], ...)
    }
    # The ids are given again once every file is read.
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
  message(sprintf("filter_years: %s of %s papers kept (%s), %s%s", format(sum(kept), big.mark = ","),
                  format(length(kept), big.mark = ","), sprintf("%.1f%%", 100 * sum(kept) / length(kept)),
                  paste(range(year[kept], na.rm = TRUE), collapse = "-"),
                  if (sum(!kept) > 0L) sprintf("; left out: %s", paste(sprintf("%s (%s)", names(left),
                                                format(as.integer(left), big.mark = ",", trim = TRUE)), collapse = ", ")) else ""))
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
  by_hand <- c("\u00f8" = "o", "\u00d8" = "O", "\u0142" = "l", "\u0141" = "L", "\u0111" = "d", "\u0110" = "D",
               "\u0131" = "i", "\u00df" = "ss", "\u00e6" = "ae", "\u00c6" = "AE", "\u0153" = "oe", "\u0152" = "OE",
               "\u00fe" = "th", "\u00de" = "Th", "\u00f0" = "d", "\u00d0" = "D", "\u2019" = "'", "\u2018" = "'",
               "\u2010" = "-", "\u2011" = "-", "\u2013" = "-", "\u00a0" = " ", "\u00ad" = "",
               "\u01ce" = "a", "\u01cd" = "A", "\u01d0" = "i", "\u01cf" = "I", "\u01d2" = "o", "\u01d1" = "O",
               "\u01d4" = "u", "\u01d3" = "U", "\u1ebd" = "e", "\u1ebc" = "E", "\u1e3f" = "m", "\u1e3e" = "M")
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
