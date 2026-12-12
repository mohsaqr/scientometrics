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
#' not know keeps its name.
#'
#' A field given under both names (`authors` and `AU`, `year` and `PY`,
#' `authors_original` and `AU_ORIGINAL`) is one field. When the two columns
#' hold the same values (a number and the same number as text are the same)
#' they are one column, at the place of the first and under the tidy name.
#' When they differ, nothing says which is the field, and the data is
#' refused with an error of class `scientometrics_column_conflict`: remove or
#' rename one of them. The verbs and the cleaners follow the same rule, so
#' the result is the same whether the data is tidied first or not, and
#' whatever the order of the two columns. Two columns under one and the
#' same name are kept, the second with `.1` after its name
#' ([make.unique()]).
#'
#' A list-column is written as text, its values joined by `"; "` and its
#' missing values dropped; a cell with no value is `NA`. A `";"` inside one
#' of the references of such a list would part it in two, so it is written
#' `","`, and `"%3B"` inside a DOI. Every other column
#' is kept as it is. The `id` is made here, `P00001`, `P00002`, ... in the
#' order of the rows, unless the data has one, which is then kept.
#' [data_long()] gives one row per value of a field of several values.
#'
#' `data_bibliometrix()` renames the tidy columns back to their tags (and
#' `authors_original` to `AU_ORIGINAL`, `authors_id` to `AU_ID`, by the same
#' table), writes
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
#'   repeated; `scientometrics_column_conflict` (which is also a
#'   `scientometrics_bad_input`) when a field is given under both its names
#'   with different values.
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
  columns <- lapply(columns, .bb_marked)
  # A field under both its names is one column when the two agree, and refused when they differ.
  again <- .bb_twice(data, own = isTRUE(attr(data, "scientometrics_aliased")))
  if (length(again) > 0L) columns <- columns[-again]
  listed <- vapply(columns, is.list, logical(1))
  columns[listed] <- Map(.bb_flat_field, columns[listed], names(columns)[listed])
  papers <- list2DF(columns)
  names(papers) <- make.unique(.bb_tidy_names(names(columns)))
  if ("id" %in% names(papers)) {
    if (anyNA(papers$id) || anyDuplicated(papers$id) > 0L) .bad_input("`id` must be present and different for every paper")
  } else {
    papers$id <- sprintf("P%0*d", max(5L, nchar(nrow(papers))), seq_len(nrow(papers)))
  }
  one_value <- intersect(c("journal", "type"), names(papers))
  papers[one_value] <- lapply(papers[one_value], .bb_trimmed)
  # Scopus writes "[No abstract available]" where a paper has none, and bibliometrix the same in capitals.
  if ("abstract" %in% names(papers)) papers$abstract[papers$abstract %in% .bb_no_abstract] <- NA
  rownames(papers) <- NULL
  papers[c("id", setdiff(names(papers), "id"))]
}

.bb_no_abstract <- c("[No abstract available]", "[NO ABSTRACT AVAILABLE]", "No abstract available", "NO ABSTRACT AVAILABLE",
                     "No abstract available.", "NO ABSTRACT AVAILABLE.")

#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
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
#' every record. An export that is a table or a list of tags is kept whole;
#' of a JSON or XML export the fields named below are kept (see "What is
#' kept of each format"). [data_formats()] lists every format read.
#'
#' @details
#' Every export is read by a reader of this package, which copies: every
#' record is kept, and its fields under tidy names and as they are written.
#' What a reader works out is said in a message, and the field as exported
#' is kept beside it:
#'
#' * `authors` are the full names, given names first, without special
#'   characters; the names as exported are in `authors_raw`, the names with
#'   initials (where the export gives them) in `authors_short`.
#' * `year` and `cited_by_count` are numbers, read by the same rules in
#'   every format. As soon as one year of a file is written as more than
#'   four digits (a date, `"2020 Jun"`, `"in press"`), the years as written
#'   are kept in `year_raw`. The year of a date is a word of four digits
#'   ("Article em1881 2020", as ERIC writes it, is 2020). A record without
#'   a year whose `publication_date` states one takes the year of the date,
#'   and the message counts them. A citation count is a whole number of 0
#'   or more: one that is not (`"1.9"`, `"-2"`, a number too large for an
#'   integer) is `NA`, never a number made to fit; the message counts them
#'   and the counts as written are kept in `cited_by_count_raw`.
#' * Two columns of a table whose names are written the same way under
#'   tidy names (`"X-Y"` and `"X Y"` are both `x_y`) are both kept, the
#'   second numbered (`x_y_1`).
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
#'   OpenAlex's flags and identifiers. The JSON of the API states the
#'   countries author by author, so `country` has one entry per author and
#'   `corresponding_country` is the flagged author's; where no author with
#'   a country is flagged it is the first author's who has one, and
#'   `corresponding_country_inferred` is `TRUE` for that record (`FALSE`
#'   for a flagged author's, `NA` without a country). `country_source` is
#'   `"authors"` for these records, and [country_extract()] and
#'   [data_clean()] keep their countries.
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
#' reads, and the export's own is kept in `references_raw`: the cell as
#' written for Dimensions; for Crossref the list of references with every
#' field Crossref gives (the key, the DOI and who asserted it, the
#' unstructured text), as JSON text that `jsonlite::fromJSON()` reads
#' back. OpenAlex and Lens give the identifiers of the cited works, which
#' [reference_match()] matches to the papers of the data but which hold no
#' year.
#'
#' The Scopus readers repair the references whose authors Scopus separated
#' with `";"`. A Scopus BibTeX export gives `cited_by_count` and
#' `open_access` in `note`, which is kept.
#'
#' @section What is kept of each format:
#' * A table (the CSV of Scopus, Dimensions, Lens and OpenAlex, the Excel
#'   and tab delimited files of Web of Science and Dimensions): every
#'   column, the ones this package does not name under their own name in
#'   lower case.
#' * A list of tags (Web of Science plain text, RIS, BibTeX, MEDLINE of
#'   PubMed and ERIC, Cochrane): every tag.
#' * OpenAlex JSON, a nested record: the fields in the result and no
#'   other. They are the work's identifier, title, year, publication date,
#'   type, language, DOI, PMID, citation count, volume, issue, pages, open
#'   access status and abstract; the name and ISSN-L of its primary source;
#'   of each author the name, identifier, ORCID, countries, institutions'
#'   names, raw affiliation strings and corresponding flag; the names of
#'   its keywords, concepts, topics and funders; and the identifiers and
#'   count of its cited works. The other locations, the institution
#'   identifiers, the scores of topics and concepts, the counts by year and
#'   anything else a work holds are not kept.
#' * Crossref JSON: the DOI, title, container title and its short form,
#'   year, type, volume, issue, pages, article number, publisher, ISSN,
#'   language, URL, citation and reference counts, abstract, subjects and
#'   funders' names; of each author the name, ORCID and affiliations; and
#'   the references, whole (`references_raw`). Licences, links, assertions,
#'   the dates other than the year and any other field are not kept.
#' * PubMed XML: the fields in the result (PMID, DOI, title, abstract,
#'   journal, year, volume, issue, pages, type, language, authors with
#'   their affiliations and ORCIDs, keywords, MeSH terms, funding agencies,
#'   references) and no other.
#' * `format = "generic"`: the standard fields of bibnets.
#'
#' Where a format is not kept whole, keep the file itself with the
#' analysis: a field left out cannot be recovered from the result. The
#' message of each file counts the fields the export holds, not the fields
#' kept.
#'
#' @section Memory:
#' The result is held in memory, and its text takes about as much room
#' there as in the files. Measured on Scopus CSV exports of made-up text
#' with the columns and the cell lengths of a real export (4 files of
#' 123 MB, R 4.5 on macOS; real exports differ with the length of their
#' abstracts and references), per gigabyte of files:
#'
#' | What is read | Result | Peak of the session |
#' |---|---|---|
#' | every column | 1.2 GB | 2.2 GB |
#' | `drop = "references"` | 0.5 GB | 1.3 GB |
#' | `drop = "references"`, from a `cache` already filled | 0.5 GB | 0.8 GB |
#' | `keep = ` eight short columns | 0.1 GB | 0.7 GB |
#'
#' The peak is above the result because the reading of one file needs
#' about three times its size while it lasts, and because memory R has
#' let go of is not at once given back to the system. With many files the
#' share of one file is small and the peak is nearer the result.
#'
#' So that a corpus too large for the machine is refused by `data_read()`
#' and not ended by the system, which loses the session:
#'
#' * the number of files, their size and the free memory are said first;
#' * every column of files larger than the free memory is refused before
#'   anything is read;
#' * before each file the free memory is measured again, and the reading
#'   stops with an error when the reading of that file would not fit. The
#'   files to come are not judged by the memory the first ones took: with
#'   `drop = "references"` an old file, with few references, takes several
#'   times the memory per byte of a recent one. The session and its
#'   variables are kept, and with `cache` no file is read twice;
#' * with `cores` above 1, no more files are read side by side than the
#'   free memory holds at their peak.
#'
#' The free memory is read from the system on Linux and macOS, and from
#' R's own limit where one is set; where it cannot be told (Windows) none
#' of this is checked. `check_memory = FALSE` reads without asking.
#'
#' `drop` and `keep` make the result smaller. For a Scopus CSV the header
#' is read first and a column that is not wanted is passed over by the
#' parser: it is never held in memory, nor repaired. The columns the
#' reading itself needs (year, citation count and record ID) are read
#' for diagnostics. Author names are derived only when requested. For a
#' projected Scopus CSV of at least 32 MiB without a cache, the memory
#' estimate uses a sample of 128 records. A cache hit budgets for loading
#' the complete saved table. Estimates depend on record lengths and can
#' differ from actual memory use. Every other format is parsed whole, as text, and a column is left
#' out once its file is read. Messages that count repaired cells count the
#' columns that were read.
#'
#' @section A corpus of many gigabytes:
#' `cache = "folder"` keeps each file in that folder as soon as it is
#' read, with every column, and a later call takes it from there: a
#' reading that stops (an error, a refusal for lack of memory, a session
#' that ends) loses the file it was at and no other, and another choice of
#' `drop` or `keep` reads no export again. A file is read again when it
#' changed (its size or its time of change), and after an update of the
#' package; the earlier files of the folder are then no longer used and
#' may be deleted. The folder takes less room than the exports (two
#' thirds, on the files above), and holds their data: keep it where the
#' exports may be kept.
#'
#' The lightest reading of a large corpus is `cache` with `keep`, or with
#' `drop = "references"`: the result holds the columns asked for alone,
#' and the peak is the result and one file.
#'
#' The references of such a corpus are read apart, by [reference_read()],
#' from the same files and the same `cache`: it gives the table every
#' `reference_` verb takes, one row per citing paper and cited work, without
#' ever holding the text of the references of the whole corpus.
#'
#' @details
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
#'   result, such as `"references"`: the references are the largest part of
#'   a Scopus export, and a corpus that does not fit in memory with them
#'   may fit without (see "Memory"). A name the data does not have is
#'   passed over. Default `NULL`: every column is kept.
#' @param keep A character vector of the columns kept, by their names in the
#'   result, such as `c("title", "year", "authors", "keywords")`, in place
#'   of `drop`: every other column is left out. `id` is always there. A
#'   name the data does not have is passed over. Default `NULL`.
#' @param drop_empty The share of empty cells (`NA` or blank) from which a
#'   column is left out: one number above 0 and at most 1, such as `0.9` for
#'   the columns 90% empty or more, or `1` for the wholly empty ones only. It
#'   is measured on all the files together, after `drop` or `keep`. `id`,
#'   `title`, `authors`, `abstract`, `year` and `doi` are always kept. The
#'   columns left out are named in a message. Default `NULL`: no column is left
#'   out for being empty.
#' @param cache A folder, one string, in which each file is kept once it is
#'   read and from which it is taken at the next call (see "A corpus of
#'   many gigabytes"); it is made when it is not there. Default `NULL`:
#'   nothing is written.
#' @param check_memory Whether the reading is refused when the files would
#'   not fit in the free memory (see "Memory"). Default `TRUE`.
#' @param verbose `TRUE` or `FALSE`: report the progress of the work, at most
#'   once a tenth, with the time left. Default `FALSE`.
#' @param ... Further arguments of `bibnets::read_biblio()`, for
#'   `format = "generic"`.
#'
#' @return A base `data.frame`, one row per record, as [data_tidy()] returns
#'   it: `id` first, then `title`, `year`, `journal`, `type`, `authors` and
#'   the other fields the exports hold; a field one file lacks is `NA` for
#'   its records. A message for each file counts its records, the years
#'   they span, its fields and how many records hold references. Raises
#'   `scientometrics_bad_input` for a `path` that holds no file, a file
#'   whose format cannot be told, a `format` not read here, a bad `cores`,
#'   `drop`, `keep` (or both of them), `drop_empty`, `cache` or `check_memory`, and a file without a record (a file with no content at all
#'   read under a given CSV, JSON or XML `format` is refused by the parser
#'   instead, with an error of another class);
#'   `scientometrics_missing_package` when a format needs a package that is
#'   not installed (readxl for Excel, jsonlite for JSON, xml2 for PubMed XML,
#'   bibnets for `"generic"`); `scientometrics_parallel_failed` when a file
#'   read on another core fails; `scientometrics_too_large` (also a
#'   `scientometrics_bad_input`, with the fields `needed` and `free` in
#'   bytes) when the files do not fit in the free memory;
#'   `scientometrics_not_written` when a file of `cache` cannot be written.
#'   Warns `scientometrics_cache_unreadable` for a file of `cache` that
#'   cannot be read; its export is read again.
#'
#' @examples
#' records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
#' papers <- data_read(records)
#' papers
#' data_read(records, drop = "references")
#' data_read(records, keep = c("title", "year", "authors"))
#' # The columns three quarters empty or more left out (13 of 55 here); title,
#' # authors, abstract, year and doi stay however empty they are.
#' data_read(records, drop_empty = 0.75)
#' # Each file is kept in the folder once read; the second call reads no export.
#' folder <- tempfile("read")
#' data_read(records, cache = folder)
#' data_read(records, cache = folder, drop = "references")
#' @seealso [data_formats()] for the formats read; [reference_read()] for
#'   the references of a corpus too large to hold with them; [data_tidy()] for the
#'   shape of the result; [country_extract()], [data_duplicates()] and
#'   [data_clean()] for the steps that follow.
#' @export
data_read <- function(path, format = "auto", cores = 1, drop = NULL, keep = NULL, drop_empty = NULL, cache = NULL,
                      check_memory = TRUE, verbose = FALSE, ...) {
  progress <- .bb_progress("data_read", verbose)
  if (!(is.character(path) && length(path) >= 1L && !anyNA(path))) .bad_input("`path` must name files or a folder")
  .bb_one_string(format, "format")
  .bb_whole(cores, "cores")
  if (!(is.null(drop) || (is.character(drop) && !anyNA(drop)))) .bad_input("`drop` must name columns, such as \"references\"")
  if (!(is.null(keep) || (is.character(keep) && length(keep) >= 1L && !anyNA(keep)))) {
    .bad_input("`keep` must name columns, such as c(\"title\", \"year\", \"authors\")")
  }
  if (!is.null(drop) && !is.null(keep)) .bad_input("give `drop` (the columns left out) or `keep` (the columns kept), not both")
  if (!(is.null(drop_empty) || (is.numeric(drop_empty) && length(drop_empty) == 1L && is.finite(drop_empty) &&
                                drop_empty > 0 && drop_empty <= 1))) {
    .bad_input("`drop_empty` must be NULL or one share above 0 and at most 1, such as 0.9 (columns 90% empty or more)")
  }
  if (!is.null(cache)) .bb_one_string(cache, "cache")
  if (!isTRUE(check_memory) && !isFALSE(check_memory)) .bad_input("`check_memory` must be TRUE or FALSE")
  if (format %in% names(.rd_aliases)) format <- .rd_aliases[[format]]
  if (!format %in% c("auto", .rd_formats$format)) {
    .bad_input(sprintf("`format` \"%s\" is not one data_read() reads; data_formats() lists them", format))
  }
  found <- .rd_files(path, format)
  files <- found$file
  formats <- found$format
  further <- list(...)
  # What is said of the whole (the records of one file that repeat those of another) needs these columns.
  also <- c("source_id", "file", "database")
  # A name in `drop` or `keep` that no file has (a slip of the keyboard) is refused, before the reading where the
  # header says the columns (Scopus CSV), and once every file is read otherwise: a column may be in the last one only.
  asked <- c(drop, keep)
  csv <- formats == "scopus_csv"
  in_headers <- if (length(asked) > 0L) unique(unlist(lapply(files[csv], \(file) .rd_names(.sc_csv_header(file), .sc_csv_fields))))
  if (length(asked) > 0L && all(csv)) .rd_columns_known(asked, in_headers, also)
  sizes <- file.size(files)
  total <- sum(sizes)
  of <- length(files)
  free <- if (check_memory) .rd_memory_free() else NA_real_
  # The size is said before a reading that takes time: several files, or a gigabyte and more.
  large <- of > 1L || total >= 2^30
  if (large) {
    message(sprintf("data_read: %s, %s%s", .rd_files_said(of), .rd_bytes_said(total),
                    if (is.na(free)) "" else sprintf("; %s of memory are free", .rd_bytes_said(free))))
    if (check_memory && is.na(free)) {
      message("data_read: the free memory cannot be told on this system, so the reading is not checked against it")
    }
  }
  # With every column the result is at least as large as the files: refused before anything is read.
  if (is.null(drop) && is.null(keep)) .rd_memory_before(total, of, free, cache)
  # Cache hits deserialize one complete table. Only uncached, projected CSV
  # reads can skip raw columns during parsing.
  kept_in <- if (is.null(cache)) character() else {
    vapply(seq_along(files), \(i) .rd_cache_file(cache, files[i], formats[i], further), character(1))
  }
  peak <- sizes * .rd_memory_file
  if (!is.na(free)) {
    if (length(kept_in)) {
      cached <- file.exists(kept_in)
      peak[cached] <- sizes[cached] * 2
    } else if (length(asked)) {
      for (i in which(csv & sizes >= 32 * 2^20)) {
        peak[i] <- .rd_csv_peak(files[i], sizes[i], keep, drop, also)
      }
    }
  }
  largest <- which.max(peak)
  .rd_memory_file_fits(files[largest], sizes[largest], free, cache, by = peak[largest] / max(1, sizes[largest]))
  width <- .rd_cores_fit(min(cores, of), max(peak), free, by = 1)
  if (width < min(cores, of)) {
    message(sprintf("data_read: the files are read %d at a time, not %d: the free memory holds no more at their peak",
                    width, min(cores, of)))
  }
  wanted <- if (is.null(keep)) NULL else c(keep, also)
  # What each file says while it is read is kept and said by this process: a file read on another core cannot
  # say it itself. `whole` reads every column, for the cache; otherwise a column left out is not parsed.
  heard <- \(i, whole) {
    said <- character()
    papers <- withCallingHandlers({
      # One file at a time has the cores to itself; files read side by side have one each.
      read <- if (formats[i] == "scopus_csv") {
        .sc_csv_tidy(files[i], if (whole) NULL else drop, threads = if (width > 1) 1L else 0L, only = if (whole) NULL else wanted)
      } else .rd_read(files[i], formats[i], ...)
      # The ids are given again once every file is read.
      read$id <- NULL
      columns <- names(read)
      if (whole) read else .rd_columns(read, drop, keep, also)
    }, message = \(m) {
      said <<- c(said, sub("\n$", "", conditionMessage(m)))
      invokeRestart("muffleMessage")
    })
    list(papers = papers, said = said, columns = columns)
  }
  if (!is.null(cache)) {
    dir.create(cache, recursive = TRUE, showWarnings = FALSE)
    if (!dir.exists(cache)) .bad_input(sprintf("the folder `cache` (%s) could not be made", cache))
    there <- sum(file.exists(kept_in))
    if (there > 0L) {
      message(sprintf("data_read: %d of %s are in the cache %s and are not read again", there, .rd_files_said(of), cache))
    }
  }
  # A file of the cache holds every column of its export, so that another choice of columns needs no second
  # reading; the process that reads the export writes it there and hands back no papers.
  to_cache <- \(i) {
    .rds_publish(heard(i, TRUE), kept_in[i])
    TRUE
  }
  from_cache <- \(i) {
    held <- if (file.exists(kept_in[i])) .rd_cache_read(kept_in[i])
    if (is.null(held)) {
      # A missing or unreadable cache entry needs the full parsing budget.
      # Keep the parsed object for this call instead of deserializing it again.
      if (peak[i] < sizes[i] * .rd_memory_file) .rd_memory_file_fits(files[i], sizes[i], .rd_memory_free(), cache)
      held <- heard(i, TRUE)
      .rds_publish(held, kept_in[i])
    }
    list(papers = .rd_columns(held$papers, drop, keep, also), said = held$said, columns = names(held$papers))
  }
  groups <- split(seq_along(files), ceiling(seq_along(files) / width))
  read <- vector("list", of)
  told <- character()
  seen <- in_headers
  used_before <- if (is.na(free)) NA_real_ else .rd_memory_used()
  progress$stage("the files read", total = of, unit = "files")
  # A loop, and not lapply(): each round frees what the last one needed, asks how much memory is left and may stop
  # the reading there, so the rounds cannot be run as one independent call each.
  for (group in groups) {
    if (is.null(cache)) {
      read[group] <- .bb_parallel(group, \(i) heard(i, FALSE), min(width, length(group)))
    } else {
      absent <- group[!file.exists(kept_in[group])]
      if (length(absent) > 1L) .bb_parallel(absent, to_cache, min(width, length(absent)))
      read[group] <- lapply(group, from_cache)
    }
    # A sentence that is the same for every file is said once.
    said <- setdiff(unique(unlist(lapply(read[group], `[[`, "said"))), told)
    invisible(lapply(said, message))
    told <- c(told, said)
    seen <- unique(c(seen, unlist(lapply(read[group], `[[`, "columns"))))
    read[group] <- lapply(read[group], `[[`, "papers")
    done <- max(group)
    progress$tick(done)
    if (!is.na(free) && done < of) {
      upcoming <- seq.int(done + 1L, min(done + width, of))
      .rd_memory_between(.rd_memory_used() - used_before, sum(peak[upcoming]), done, of, .rd_memory_free(), cache, by = 1)
    }
  }
  if (length(asked) > 0L && !all(csv)) .rd_columns_known(asked, seen, also)
  # The tables of the files are let go column by column while the result is made: their text is shared with it,
  # their columns are not.
  progress$stage("the files put together")
  holder <- new.env(parent = emptyenv())
  holder$frames <- read
  rm(read)
  stacked <- .bb_stack_released(holder)
  .rd_repeats_said(stacked)
  progress$stage("the papers put in tidy form")
  # The ids are given while the columns read for the messages are still there: `keep` may leave no other column.
  papers <- data_tidy(stacked)
  progress$done()
  papers <- if (is.null(keep)) papers else papers[intersect(names(papers), c("id", keep))]
  # Measured on every file together: a column empty in the files of one year may be full in those of another.
  .rd_drop_empty(papers, drop_empty)
}

# The columns no reading leaves out, however empty they are.
.rd_essential <- c("id", "title", "authors", "abstract", "year", "doi")

# `papers` without the columns of which a share `share` or more is empty (NA, or text of blanks only), but for the
# essential ones; the columns left out are said with how empty they were. `share = NULL` leaves every column.
.rd_drop_empty <- function(papers, share) {
  if (is.null(share) || nrow(papers) == 0L) return(papers)
  # A character cell is blank when it holds no character but spaces: grepl() stops at the first other character, so
  # long references cost no more than short titles.
  empty <- vapply(papers, \(x) {
    blank <- is.na(x)
    if (is.character(x)) blank <- blank | !grepl("[^[:space:]]", x, perl = TRUE)
    mean(blank)
  }, numeric(1))
  # The share of a column is a count over the rows: compared with a margin of rounding, not exactly.
  out <- names(papers)[empty >= share - sqrt(.Machine$double.eps) & !names(papers) %in% .rd_essential]
  if (length(out) == 0L) return(papers)
  said <- sprintf("%s (%s)", out, ifelse(empty[out] >= 1, "empty", sprintf("%.0f%% empty", 100 * empty[out])))
  message(sprintf("data_read: %d %s at least %s empty left out: %s", length(out),
                  if (length(out) == 1L) "column" else "columns", sprintf("%g%%", 100 * share), paste(said, collapse = ", ")))
  papers[setdiff(names(papers), out)]
}

# The files of `path` that are exports read here, and the format of each. A folder gives its files; a folder
# inside it is not a file to read.
.rd_files <- function(path, format) {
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
  data.frame(file = files, format = formats, stringsAsFactors = FALSE)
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

# The data frames of `holder$frames` as one, as .bb_stack_frames() makes it, with each column taken out of the
# frames once it is laid in the result: what is held at the most is the frames and one column more, not the frames
# and the whole result. The frames come in an environment so that no other name keeps their columns alive; they
# are gone from it afterwards.
.bb_stack_released <- function(holder) {
  rows <- vapply(holder$frames, nrow, integer(1))
  columns <- unique(unlist(lapply(holder$frames, names)))
  if (length(rows) == 1L) {
    only <- holder$frames[[1L]]
    holder$frames <- NULL
    return(only)
  }
  stacked <- stats::setNames(vector("list", length(columns)), columns)
  # A loop, and not lapply(): each column leaves the frames before the next one is made.
  for (column in columns) {
    stacked[[column]] <- unlist(lapply(seq_along(rows), \(i) holder$frames[[i]][[column]] %||% rep(NA, rows[[i]])),
                                use.names = FALSE)
    holder$frames <- lapply(holder$frames, \(frame) {
      frame[[column]] <- NULL
      frame
    })
  }
  holder$frames <- NULL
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
#' replaced in every paper: a paper with no row in `long` gets `NA`. A row
#' of `long` whose value is missing (`NA`) or blank is no value, as an
#' empty piece is none in `data_long()`: it is left out before the values
#' are joined, a message counts such rows, and a paper whose rows are all
#' so gets `NA`. The text `"NA"` is a value like any other and is kept.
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
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return `data_long()`: a base `data.frame`, one row per paper and value,
#'   with `id`, the value (`author`, `keyword`, `keyword_plus`,
#'   `institution`, `country` or `reference`, as text) and `position` (an
#'   integer, its place in the paper's list). A paper without a value has no
#'   row. `data_wide()`: `data`, tidy, one row per paper, with the field
#'   replaced by the values of `long` that are neither missing nor blank.
#'   Raises `scientometrics_bad_input` for
#'   a bad `data` or `sep`, a field `data` does not have, a `long` that is
#'   not a data frame with `id` and the value column, or an `id` of `long`
#'   that `data` does not have. A `field` outside the list is refused with
#'   `scientometrics_bad_input`.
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
  field <- .bb_arg(field)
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
  field <- .bb_arg(field)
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
  written <- as.character(long[[value]])
  # A missing or blank value is no value: pasted, it would be the name "NA". The text "NA" is not missing.
  held <- !is.na(written) & nzchar(trimws(written))
  if (!all(held)) {
    message(sprintf("data_wide: %s rows of `long` have no %s (missing or blank) and are left out",
                    format(sum(!held), big.mark = ","), value))
  }
  paper <- match(long$id, papers$id)
  turn <- order(paper, place)
  turn <- turn[held[turn]]
  papers[[.bb_long_columns[[field]]]] <- .rd_collect(paper[turn], written[turn], nrow(papers), paste0(sep, " "))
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
#' being counted there. When none of the papers kept has a year (an
#' `exclude` that takes out every dated paper), the message says "no dated
#' papers" where the years would be.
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
#'   an `include` or `exclude` that is not finite whole numbers without `NA`
#'   (`Inf` is no year), when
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
  # A year is a finite whole number: Inf is a limit of a ranking, not a year.
  years_given <- \(value) is.numeric(value) && length(value) >= 1L && all(is.finite(value)) && all(value == round(value))
  if (is.null(include) && is.null(exclude)) .bad_input("give `include`, `exclude` or both: the years to keep or to leave out")
  if (!is.null(include) && !years_given(include)) .bad_input("`include` must be years, such as 2011:2025")
  if (!is.null(exclude) && !years_given(exclude)) .bad_input("`exclude` must be years, such as 2026")
  year <- .bb_number(papers$year)
  kept <- if (is.null(include)) rep(TRUE, length(year)) else !is.na(year) & year %in% include
  if (!is.null(exclude)) kept <- kept & !(year %in% exclude)
  if (!any(kept)) .bad_input("no paper would remain")
  left <- table(ifelse(is.na(year[!kept]), "no year", format(year[!kept], trim = TRUE)))
  dated <- kept & !is.na(year)
  years <- if (any(dated)) paste(range(year[dated]), collapse = "-") else "no dated papers"
  message(sprintf("data_filter: %s of %s papers kept (%s), %s%s", format(sum(kept), big.mark = ","),
                  format(length(kept), big.mark = ","), sprintf("%.1f%%", 100 * sum(kept) / length(kept)),
                  years,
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
# the family name, "Smith, Jr., John") is left as it is written. A person with no
# name keeps the place, empty ("One, Ana; ; Two, Ben" is "Ana One; ; Ben Two", and
# "One, Ana; " is two places, the second empty), so that the n-th name stays that
# of the n-th identifier, flag or country of the record; a cell with no name at
# all is NA.
.bb_full_names <- function(cells, sep = ";") {
  cells <- as.character(cells)
  # Keep the temporary split lists and name transformations local to a batch.
  if (length(cells) > 50000L) {
    return(unlist(lapply(seq.int(1L, length(cells), by = 50000L), \(i) {
      .bb_full_names(cells[i:min(i + 49999L, length(cells))], sep)
    }), use.names = FALSE))
  }
  # With `sep` after the cell, strsplit() keeps an empty last place, which it would drop.
  pieces <- strsplit(paste0(cells, sep), sep, fixed = TRUE)
  pieces[is.na(cells)] <- list(character())
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  written <- unlist(pieces, use.names = FALSE)
  distinct <- unique(written)
  name <- trimws(distinct)
  commas <- nchar(name, type = "bytes") - nchar(gsub(",", "", name, fixed = TRUE), type = "bytes")
  suffixed <- !is.na(name) & commas == 2L & grepl(",[[:space:]]*(?:Jr|Sr|II|III|IV|V)\\.?$", name, perl = TRUE)
  suffix <- sub("^.*,[[:space:]]*", "", name[suffixed])
  name[suffixed] <- sub(",[^,]*$", "", name[suffixed])
  one_comma <- !is.na(name) & (commas == 1L | suffixed)
  name[one_comma] <- trimws(paste(sub("^[^,]*,[[:space:]]*", "", name[one_comma]), sub("[[:space:]]*,.*$", "", name[one_comma])))
  name[suffixed] <- paste(name[suffixed], suffix)
  full <- .rd_collect(paper, name[match(written, distinct)], length(cells), paste0(sep, " "))
  full[!is.na(full) & !nzchar(gsub(sep, "", gsub("[[:space:]]", "", full), fixed = TRUE))] <- NA_character_
  full
}


# Names without their special characters: "Gasevic" for the name written with a
# caron and an acute. A letter is written as its plain letter; a name in a script
# with no plain letters (Chinese, Cyrillic, Greek) is left as it is, and so is such
# a letter inside a Latin name. An apostrophe that is part of the name (O'Brien)
# is kept. Each name is rebuilt at its own place: one left with no letter at all
# (a name that was only a soft hyphen) is the empty text there, never the letters
# of another name.
.bb_plain_names <- function(x) {
  x <- as.character(x)
  special <- !is.na(x) & grepl("[^ -~]", x)
  if (!any(special)) return(x)
  # Letters the transliteration of some systems does not know, written by hand.
  # The letters are values and not names written in c(): such a name is turned into the letters of the locale when
  # the code is read, and is lost in the C locale.
  by_hand <- stats::setNames(
    c("o", "O", "l", "L", "d", "D", "i", "ss", "ae", "AE", "oe", "OE", "th", "Th", "d", "D", "'", "'", "-",
      "-", "-", " ", "", "a", "A", "i", "I", "o", "O", "u", "U", "e", "E", "m", "M"),
    c("\u00f8", "\u00d8", "\u0142", "\u0141", "\u0111", "\u0110", "\u0131", "\u00df", "\u00e6", "\u00c6",
      "\u0153", "\u0152", "\u00fe", "\u00de", "\u00f0", "\u00d0", "\u2019", "\u2018", "\u2010", "\u2011",
      "\u2013", "\u00a0", "\u00ad", "\u01ce", "\u01cd", "\u01d0", "\u01cf", "\u01d2", "\u01d1", "\u01d4",
      "\u01d3", "\u1ebd", "\u1ebc", "\u1e3f", "\u1e3e"))
  written <- Reduce(\(text, letter) gsub(letter, by_hand[[letter]], text, fixed = TRUE), names(by_hand), x[special])
  # An accent written as a mark of its own after the letter goes, and the letter stays.
  written <- gsub("\\p{M}", "", written, perl = TRUE)
  # Letter by letter, so that one letter with no plain form stays as it is and the
  # rest of the name is still written plainly.
  letters_of <- strsplit(written, "", fixed = TRUE)
  flat <- unlist(letters_of, use.names = FALSE)
  odd <- grepl("[^ -~]", flat)
  turned <- .bb_translit(flat[odd])
  # The signs some systems write beside a letter for its accent ('e for an e with an acute) go.
  turned <- gsub("[\"'^~`]", "", turned)
  known <- !is.na(turned) & nzchar(turned) & !grepl("?", turned, fixed = TRUE)
  flat[odd][known] <- turned[known]
  # One group for every name, in their order, the names with no letter left too: split() by the groups
  # that are there would give fewer names than places, and R would write them round again.
  name <- factor(rep.int(seq_along(letters_of), lengths(letters_of)), levels = seq_along(letters_of))
  rebuilt <- vapply(split(flat, name), paste, character(1), collapse = "", USE.NAMES = FALSE)
  stopifnot("a name was lost or made while its special characters were written plainly" = length(rebuilt) == sum(special))
  x[special] <- rebuilt
  x
}
