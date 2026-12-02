#' Give a bibliography plain column names and an id for every paper
#'
#' @description
#' `data_tidy()` turns a bibliometrix data frame (`AU`, `DE`, `PY`, ...) or a
#' data frame with list-columns into the one shape every verb of this
#' package works on: one row per paper, plain columns under plain names, and
#' an `id` for every paper. `data_bibliometrix()` is the way back, for
#' bibliometrix and biblioshiny. The verbs also take a bibliometrix data
#' frame as it is; the cleaners return tidy data whatever they were given.
#'
#' @details
#' Each bibliometrix tag is renamed by one fixed table: `AU` is `authors`,
#' `AF` `authors_full`, `DE` `keywords`, `ID` `keywords_plus`, `AU_UN`
#' `institutions`, `AU1_UN` `institution`, `AU_CO` `country`, `AU1_CO`
#' `corresponding_country`, `PY` `year`, `SO` `journal`, `JI`
#' `journal_short`, `DT` `type`, `TC` `cited_by_count`, `CR` `references`,
#' `TI` `title`, `AB` `abstract`, `DI` `doi`, `SR` `label`, `C1`
#' `addresses`, `RP` `correspondence`, `LA` `language`, `DB` `database` and
#' `UT` `source_id`. A tag followed by `_ORIGINAL` or `_ID` is renamed the
#' same way (`AU_ORIGINAL` is `authors_original`). A column the table does
#' not know keeps its name; when two columns end up with one name, the
#' second is given `.1` by [make.unique()].
#'
#' A list-column is written as text, its values joined by `"; "` and its
#' missing values dropped; a cell with no value is `NA`. Every other column
#' is kept as it is. The `id` is made here, `P00001`, `P00002`, ... in the
#' order of the rows, unless the data has one, which is then kept.
#' [data_long()] gives one row per value of a field of several values.
#'
#' `data_bibliometrix()` renames the tidy columns back to their tags, writes
#' the fields `AU`, `AF`, `DE`, `ID`, `AU_UN`, `AU1_UN`, `AU_CO`, `AU1_CO`,
#' `SO`, `JI`, `DT`, `TI` and `SR` in capitals with `";"` between values
#' (bibliometrix compares in capitals), takes `SR` from `id` when the data
#' has no label, and sets the row names to `SR` when every `SR` is present
#' and different.
#'
#' @param data A data frame with one row per paper: a bibliometrix data
#'   frame, a tidy bibliography, or the result of `bibnets::read_biblio()`.
#'
#' @return `data_tidy()`: a base `data.frame`, one row per paper, `id` first
#'   and then the other columns in their order, with no list-column and no
#'   row names. `data_bibliometrix()`: a data frame of class
#'   `c("bibliometrixDB", "data.frame")`, one row per paper, under
#'   bibliometrix's tags, with `id` kept beside them. Raises
#'   `scientometrics_bad_input` when `data` is not a data frame with at least
#'   one row, and (in `data_tidy()`) when an `id` it holds is missing or
#'   repeated.
#'
#' @references
#' Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
#' comprehensive science mapping analysis. *Journal of Informetrics*, 11(4),
#' 959-975. \doi{10.1016/j.joi.2017.08.007}
#'
#' @examples
#' M <- data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "TEDRE M"),
#'   DE = c("LEARNING ANALYTICS;MOOCS", "COMPUTING EDUCATION"),
#'   PY = c(2023, 2024),
#'   SO = c("COMPUTERS AND EDUCATION", "ACM TRANSACTIONS ON COMPUTING EDUCATION"),
#'   TC = c(41, 3)
#' )
#' papers <- data_tidy(M)
#' papers
#' author_descriptives(papers)
#' data_bibliometrix(papers)
#' @seealso [data_read()] to read exports into this shape; [data_long()] and
#'   [data_wide()] for one row per value; [data_descriptives()].
#' @export
data_tidy <- function(data) {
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

#' @rdname data_tidy
#' @export
data_bibliometrix <- function(data) {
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

#' Read bibliographic exports into one tidy bibliography
#'
#' @description
#' `data_read()` reads a file, several files or a folder of exports of
#' Scopus, Web of Science, Dimensions, Lens, OpenAlex, PubMed, ERIC, the
#' Cochrane Library or Crossref, and returns them as one bibliography in the
#' shape of [data_tidy()]: one row per record, plain columns, an `id` for
#' every record. Nothing the export holds is thrown away. [data_formats()]
#' lists every format read.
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
#'   or a date, is kept as written in `year_raw`. The year of a date is a
#'   word of four digits ("Article em1881 2020", as ERIC writes it, is
#'   2020). A record without a year whose `publication_date` states one
#'   takes the year of the date, and the message counts them.
#' * Letters written twice in UTF-8 (`"LÃ³pez"` for `"López"`,
#'   `"studentsâ€™"` for `"students’"`), which every database exports in a
#'   few cells, are written once, in every field, and the message counts
#'   the cells; a run of signs whose bytes are no Latin letter or common
#'   sign stays as written. A letter written as an HTML numeric code
#'   (`"Ga&#x0161;evi&#x0107;"`, whose `";"` would cut a list of names) is
#'   written as the letter. The sign U+FFFE, which makes [toupper()] fail,
#'   is dropped.
#' * A role after a name (ERIC's `"Prinsloo, Paul, Ed."`, `"Anu Gokhale,
#'   Editor"`) is left out of `authors` and the editors are listed in
#'   `editors`; a generational suffix stays last (`"Willis, James E., III"`
#'   is `"James E. Willis III"`).
#' * Where the export gives full names only (Lens, Scopus BibTeX), the names
#'   with initials are worked out into `authors_short`.
#' * OpenAlex writes the countries as two-letter codes: `country` names them
#'   (`"GB"` is `"United Kingdom"`) and `country_codes` keeps the codes;
#'   `corresponding_authors` and `corresponding_institutions` are read from
#'   OpenAlex's flags and identifiers.
#' * RIS: authors written in both `AU` and `A1` are all kept (Web of Science
#'   writes a group author in `A1`), and a record without a document type
#'   (`M3`) takes the reference type of `TY` in words (`"JOUR"` is
#'   `"Journal Article"`).
#' * Where the export states which author is at which address (Scopus CSV,
#'   Web of Science C1, PubMed, Dimensions raw affiliations), the pairs are
#'   in `authors_with_addresses`, in the form [country_extract()] reads;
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
#' has its own name (see the reference of [data_formats()]).
#'
#' References are kept as the export writes them, one reference between
#' two `"; "`. Dimensions and Crossref give the parts of a reference as
#' fields; they are written as text in the Web of Science form (`FAMILY I,
#' YEAR, SOURCE, Vvolume, Ppage, DOI doi`), which every reference verb
#' reads, and the export's own is kept in `references_raw`. OpenAlex and
#' Lens give the identifiers of the cited works, which [reference_match()]
#' matches to the papers of the data but which hold no year.
#'
#' The Scopus readers repair the references whose authors Scopus separated
#' with `";"`. A Scopus BibTeX export gives `cited_by_count` and
#' `open_access` in `note`, which is kept.
#'
#' `format = "auto"` tells each file's format by its first lines (the first
#' rows of an Excel file). A file named in `path` that is no export read
#' here is an error; in a folder, such a file (a zip archive, a note) is
#' passed over and named in a message, and a folder inside the folder is
#' not read. A folder may hold the exports of several databases. The files
#' are stacked in the order they are found; the `id` is given once all are
#' read, `P00001` onwards over the whole result.
#'
#' Duplicates are not removed here: [data_duplicates()] lists them and
#' [data_deduplicate()] or [data_clean()] removes them. When several files
#' are read, a message counts the records whose record ID (`source_id`) is
#' that of a record of another file of the same database (two searches
#' that overlap, or one export saved twice).
#'
#' @param path A character vector: a file, several files, or a folder.
#' @param format The format, one string. `"auto"` (default) detects it for
#'   each file. Otherwise a value of the `format` column of
#'   [data_formats()], such as `"wos_plaintext"`, `"scopus_csv"` or
#'   `"pubmed_medline"`, read for every file. The names bibnets uses
#'   (`"scopus"`, `"wos"`, `"dimensions"`, `"lens"`, `"openalex"`,
#'   `"pubmed"`, `"crossref"`, ...) are read as the formats of those names;
#'   `"generic"` reads a table of named columns through
#'   `bibnets::read_biblio()`.
#' @param cores How many files are read at the same time, a whole number of
#'   1 or more. Default 1. The result is the same whatever the number; on
#'   Windows it is always 1, with a warning of class
#'   `scientometrics_serial`.
#' @param drop A character vector of columns left out, by their names in the
#'   result, such as `"references"`: in a Scopus export the references are
#'   about two thirds of the data, and a corpus that does not fit in memory
#'   with them may fit without. A name the data does not have is passed
#'   over. Default `NULL`: every column is kept.
#' @param ... Further arguments of `bibnets::read_biblio()`, for
#'   `format = "generic"`.
#'
#' @return A base `data.frame`, one row per record, as [data_tidy()] returns
#'   it: `id` first, then `title`, `year`, `journal`, `type`, `authors` and
#'   the other fields the exports hold; a field one file lacks is `NA` for
#'   its records. A message for each file counts its records, the years
#'   they span, its fields and how many records hold references. Raises
#'   `scientometrics_bad_input` for a `path` that holds no file, a file
#'   whose format cannot be told, a `format` not read here, a bad `cores` or
#'   `drop`, and a file without a record (a file with no content at all
#'   read under a given CSV, JSON or XML `format` is refused by the parser
#'   instead, with an error of another class);
#'   `scientometrics_missing_package` when a format needs a package that is
#'   not installed (readxl for Excel, jsonlite for JSON, xml2 for PubMed XML,
#'   bibnets for `"generic"`); `scientometrics_parallel_failed` when a file
#'   read on another core fails.
#'
#' @examples
#' records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
#' papers <- data_read(records)
#' papers
#' data_read(records, drop = "references")
#' @seealso [data_formats()] for the formats read; [data_tidy()] for the
#'   shape of the result; [country_extract()], [data_duplicates()] and
#'   [data_clean()] for the steps that follow.
#' @export
data_read <- function(path, format = "auto", cores = 1, drop = NULL, ...) {
  if (!(is.character(path) && length(path) >= 1L && !anyNA(path))) .bad_input("`path` must name files or a folder")
  .bb_one_string(format, "format")
  .bb_whole(cores, "cores")
  if (!(is.null(drop) || (is.character(drop) && !anyNA(drop)))) .bad_input("`drop` must name columns, such as \"references\"")
  if (format %in% names(.rd_aliases)) format <- .rd_aliases[[format]]
  if (!format %in% c("auto", .rd_formats$format)) {
    .bad_input(sprintf("`format` \"%s\" is not one data_read() reads; data_formats() lists them", format))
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
    .bad_input(sprintf("the format of %s cannot be told; give `format` (data_formats() lists them)",
                       paste(basename(files[unknown & found$named]), collapse = ", ")))
  }
  if (any(unknown)) {
    message(sprintf("data_read: %d files in the folder are no export read here and are passed over: %s", sum(unknown),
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
  stacked <- .bb_stack_frames(read)
  .rd_repeats_said(stacked)
  data_tidy(stacked)
}

# Files of one database read together often overlap (two searches, one export saved twice): the records whose
# database key (`source_id`) is that of a record of another file are counted and said. Nothing is removed.
.rd_repeats_said <- function(papers) {
  if (!all(c("source_id", "file") %in% names(papers)) || length(unique(papers$file)) < 2L) return(invisible())
  database <- if ("database" %in% names(papers)) as.character(papers$database) else rep("", nrow(papers))
  key <- ifelse(is.na(papers$source_id), NA_character_, paste(database, toupper(trimws(papers$source_id)), sep = "\r"))
  first_file <- papers$file[match(key, key)]
  repeated <- !is.na(key) & duplicated(key) & first_file != papers$file
  if (any(repeated)) {
    message(sprintf(paste0("data_read: %s records repeat the record ID of a record of another file read here (%s); ",
                           "kept: data_duplicates() lists them, data_deduplicate() removes them"),
                    format(sum(repeated), big.mark = ","),
                    paste(sprintf("%s in %s", tabulate(factor(papers$file[repeated])),
                                  levels(factor(papers$file[repeated]))), collapse = ", ")))
  }
  invisible()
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

#' Split a field of several values into one row per value, and join it back
#'
#' @description
#' `data_long()` splits a field that holds several values in a cell (the
#' authors, the keywords, the cited references of a paper) into one row per
#' paper and value. `data_wide()` joins a long table back into the
#' bibliography, so that a field can be counted, filtered or edited in the
#' long form and returned to the papers.
#'
#' @details
#' Each cell is cut at `sep` and each piece trimmed of white space; empty
#' pieces and missing cells give no row, and `position` numbers the values
#' that remain, from 1 in each paper. The cited references are cut where a
#' reference begins, as the reference verbs cut them, so that a `sep`
#' inside the title of a reference does not cut it in two.
#'
#' `data_wide()` orders the rows of `long` by the papers of `data` and then
#' by `position` (by their order in `long` when it has no `position`), and
#' joins the values of each paper with `sep` and a space. The field is
#' replaced in every paper: a paper with no row in `long` gets `NA`.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame.
#' @param field The field: `"authors"` (default), `"keywords"`,
#'   `"keywords_plus"`, `"institutions"`, `"countries"` (the column
#'   `country`) or `"references"`.
#' @param sep The separator of the values, one string. Default `";"`.
#' @param long A data frame with `id` and the value column `data_long()` names
#'   for `field` (`author`, `keyword`, ...), and optionally `position`; most
#'   often the result of `data_long()`, edited.
#'
#' @return `data_long()`: a base `data.frame`, one row per paper and value,
#'   with `id`, the value (`author`, `keyword`, `keyword_plus`,
#'   `institution`, `country` or `reference`, as text) and `position` (an
#'   integer, its place in the paper's list). A paper without a value has no
#'   row. `data_wide()`: `data`, tidy, one row per paper, with the field
#'   replaced by the values of `long`. Raises `scientometrics_bad_input` for
#'   a bad `data` or `sep`, a field `data` does not have, a `long` that is
#'   not a data frame with `id` and the value column, or an `id` of `long`
#'   that `data` does not have. A `field` outside the list is refused by
#'   [match.arg()], with an error of base R's class.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "TEDRE M"),
#'   PY = c(2023, 2024)
#' ))
#' long <- data_long(papers, field = "authors")
#' long
#' data_wide(papers, long, field = "authors")
#' # Edit in the long form, then return it: the second author of the first paper goes.
#' first_authors <- subset(long, position == 1)
#' data_wide(papers, first_authors, field = "authors")
#' @seealso [data_tidy()]; [data_replace()] to replace values by a table.
#' @export
data_long <- function(data, field = c("authors", "keywords", "keywords_plus", "institutions", "countries",
                                       "references"), sep = ";") {
  field <- match.arg(field)
  .bb_one_string(sep, "sep")
  papers <- data_tidy(data)
  column <- .bb_long_columns[[field]]
  .bb_needs(papers, column)
  long <- if (field == "references") {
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
  names(long)[2L] <- .bb_long_fields[[field]]
  rownames(long) <- NULL
  long
}

#' @rdname data_long
#' @export
data_wide <- function(data, long, field = c("authors", "keywords", "keywords_plus", "institutions", "countries",
                                             "references"), sep = ";") {
  field <- match.arg(field)
  .bb_one_string(sep, "sep")
  papers <- data_tidy(data)
  value <- .bb_long_fields[[field]]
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
  papers[[.bb_long_columns[[field]]]] <- unname(as.vector(joined))
  papers
}


#' Keep or leave out the papers of some years
#'
#' @description
#' `data_filter()` takes years in or out of a bibliography before it is
#' analysed: the current year, which is not over; the early-access records
#' dated ahead; the first sparse years of a field. Every verb then works on
#' the years that remain.
#'
#' @details
#' A paper is kept when its year is in `include` (any year when `include`
#' is `NULL`) and not in `exclude`. A year written as text (`"2024"`) is
#' read as a number. With `include`, a paper without a year is left out,
#' since it is in none of the years asked for; with `exclude` alone it is
#' kept. The message counts the papers kept, their share and the years they
#' span, and the papers left out, year by year: nothing is dropped without
#' being counted there.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, with a `year` (`PY`) column.
#' @param include The years to keep, whole numbers such as `2011:2025`.
#'   Default `NULL`: every year.
#' @param exclude The years to leave out, whole numbers such as `2026` or
#'   `2026:2027`. Default `NULL`: none. Given with `include`, a year in both
#'   is left out.
#'
#' @return The bibliography, tidy (a base `data.frame` as [data_tidy()]
#'   returns it), with the papers of the years that remain, in their order
#'   and with their `id`. Raises `scientometrics_bad_input` for a bad `data`,
#'   an `include` or `exclude` that is not whole numbers without `NA`, when
#'   neither is given, when the data has no `year`, and when no paper would
#'   remain.
#'
#' @examples
#' papers <- data_tidy(data.frame(journal = c("A", "B", "A", "A"), year = c(2024, 2025, 2026, NA)))
#' data_filter(papers, exclude = 2026)
#' data_filter(papers, include = 2024:2025)
#' @seealso [data_read()], [data_descriptives()]; [subset()] for any other rule.
#' @export
data_filter <- function(data, include = NULL, exclude = NULL) {
  papers <- data_tidy(data)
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
  message(sprintf("data_filter: %s of %s papers kept (%s), %s%s", format(sum(kept), big.mark = ","),
                  format(length(kept), big.mark = ","), sprintf("%.1f%%", 100 * sum(kept) / length(kept)),
                  paste(range(year[kept], na.rm = TRUE), collapse = "-"),
                  if (sum(!kept) > 0L) sprintf("; left out: %s", paste(sprintf("%s (%s)", names(left),
                                                format(as.integer(left), big.mark = ",", trim = TRUE)), collapse = ", ")) else ""))
  remaining <- papers[kept, , drop = FALSE]
  rownames(remaining) <- NULL
  remaining
}


# Every person under the full name, given names first: "Saqr, Mohammed" becomes
# "Mohammed Saqr", and a generational suffix after the given names stays last
# ("Willis, James E., III" becomes "James E. Willis III"). A name written without a
# comma (a group, a single name) or with more than one otherwise (a suffix after
# the family name, "Smith, Jr., John") is left as it is written.
.bb_full_names <- function(cells, sep = ";") {
  cells <- as.character(cells)
  pieces <- strsplit(cells, sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  name <- trimws(unlist(pieces, use.names = FALSE))
  commas <- lengths(regmatches(name, gregexpr(",", name, fixed = TRUE)))
  suffixed <- !is.na(name) & commas == 2L & grepl(",[[:space:]]*(?:Jr|Sr|II|III|IV|V)\\.?$", name, perl = TRUE)
  suffix <- sub("^.*,[[:space:]]*", "", name[suffixed])
  name[suffixed] <- sub(",[^,]*$", "", name[suffixed])
  one_comma <- !is.na(name) & (commas == 1L | suffixed)
  name[one_comma] <- trimws(paste(sub("^[^,]*,[[:space:]]*", "", name[one_comma]), sub("[[:space:]]*,.*$", "", name[one_comma])))
  name[suffixed] <- paste(name[suffixed], suffix)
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
