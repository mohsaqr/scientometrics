# ---- the cited references as a population: age, turnover, survival, trajectories -----
#
# The references of a corpus read as one row per citing paper and cited work. A
# cited work is known by a key read from the reference text (see .rf_work()). The
# demography of the cited works (newcomers, transients, leavers, continuants and
# their survival) transfers to references the method Price and Gursey (1975)
# defined for authors: no published work applies it to references.

# The key of a cited work. "work": the family name of the first author, the year
# and the first page; without a page, the first 40 letters of the text after the
# authors. "text": the whole reference, in capitals, its letters and digits only.
# `parsed` is .rf_parse() of every distinct reference at once: the volumes of a
# key are compared across all of them, so the keys must not be made in parts.
.rf_work <- function(parsed, identity) {
  parts <- .rf_work_parts(parsed, identity)
  if (identity == "text") return(parts$key)
  ambiguous <- .rf_several(parts$key, parts$volume)
  with_volume <- .rf_work_volumes(parts$key, parts$volume, ambiguous)
  conflicting <- .rf_several(with_volume, parts$doi)
  .rf_work_keys(parts, ambiguous, conflicting)
}

# What the key of each reference is made of, each reference by itself: `key` (family, year and page or start of
# the title; under "text" the key itself), `volume` (where the reference has a page and states a volume), `doi`
# (where the reference names a dated work of a known author and states a DOI), `open` (no family or no year: the
# key is then the letters of the text, `letters`) and `no_work` (see .rf_names_no_work()). What must be compared
# across all the references of a corpus (the volumes and the DOIs of a key) is left to .rf_work_keys(), so that a
# corpus read file by file gets the keys of a corpus read at once.
.rf_work_parts <- function(parsed, identity) {
  letters_of <- .rf_letters(parsed$reference)
  no_work <- .rf_names_no_work(parsed$reference)
  if (identity == "text") return(list(key = replace(letters_of, no_work, NA_character_)))
  # A family name holds no digits: where the parser took the year with the name ("AI (2001)" gives "AI2001"),
  # the digits are dropped, so that the key does not hold the year twice.
  family <- gsub("\\p{N}", "", parsed$family, perl = TRUE)
  family[!nzchar(family)] <- NA_character_
  paged <- !is.na(parsed$page)
  tail_key <- ifelse(paged, paste0("P", parsed$page), paste0("T", parsed$title_start))
  key <- paste(family, parsed$year, tail_key, sep = "|")
  volume <- parsed$volume %||% rep(NA_character_, length(key))
  volume[!paged] <- NA_character_
  open <- is.na(family) | is.na(parsed$year)
  doi <- parsed$doi %||% rep(NA_character_, length(key))
  doi[open | no_work] <- NA_character_
  # The letters of the text are the key of an open reference alone: the others do not carry them.
  list(key = key, volume = volume, doi = doi, open = open, no_work = no_work, letters = replace(letters_of, !open, NA_character_))
}

# The keys under which more than one distinct `value` is stated (a missing value is none).
.rf_several <- function(key, value) {
  stated <- !is.na(value)
  # A pair is told by two numbers (which key, which value), not by a text pasted of both.
  keys <- unique(key[stated])
  pairs <- !duplicated(data.frame(key = match(key[stated], keys), value = match(value[stated], unique(value[stated]))))
  once <- key[stated][pairs]
  unique(once[duplicated(once)])
}

# One first author, year and first page in two volumes are two works ("V33, P74" and "V34, P74"; the volume
# is read where the reference states it as such, as Web of Science does). A reference without a volume joins
# its key's only volume; under a key with several volumes (`ambiguous`) it cannot be placed and keeps the key
# without one.
.rf_work_volumes <- function(key, volume, ambiguous) {
  split <- !is.na(volume) & key %in% ambiguous
  key[split] <- paste0(key[split], "|V", toupper(volume[split]))
  key
}

# The keys, once the keys with several volumes (`ambiguous`) and with several DOIs (`conflicting`) are known for
# the whole corpus. References under one key that state different DOIs are different works (two papers of one
# first author, year and first page in two journals): each DOI is then a work of its own, and a reference without
# a DOI under that key cannot be placed and keeps the key without one, as for volumes. A key whose references
# state one DOI, or none, is not split. The DOIs are those .rf_parse() reads.
.rf_work_keys <- function(parts, ambiguous, conflicting) {
  key <- .rf_work_volumes(parts$key, parts$volume, ambiguous)
  split_doi <- !is.na(parts$doi) & key %in% conflicting
  key[split_doi] <- paste0(key[split_doi], "|D", toupper(parts$doi[split_doi]))
  key[parts$open] <- parts$letters[parts$open]
  key[parts$no_work] <- NA_character_
  attr(key, "split_by_doi") <- length(conflicting)
  key
}

# Whether a reference names no work: besides its numbers and punctuation it holds no letter, in any script, other
# than the markers of pages, volumes and issues ("(2019)", "(2019), pp. 3-9", "n.d."). Scopus writes such
# references; they count in the ages but not as works. A short or non-Latin name ("AI (2001)", "Иванов И.") is a
# work: the rule asks for one letter, not for three capitals.
.rf_names_no_work <- function(reference) {
  bare <- gsub("(?i)\\b(?:pp?|vols?|v|nos?|iss|n\\.? ?d)\\b\\.?|[^\\p{L}]", "", as.character(reference), perl = TRUE)
  is.na(bare) | !nzchar(bare)
}

# The rows that name a work; none is a broken contract for every verb that counts works.
.rf_named <- function(long) {
  named <- long[!is.na(long$work), , drop = FALSE]
  if (nrow(named) == 0L) .bad_input("no reference names a cited work (each is a year alone or has no year)")
  named
}

# One row for each cited work in each citing paper: `paper` (the row of the data), `citing_year`,
# `reference` (as written), `cited_year`, `work` (the key). A work cited twice in one paper counts once.
.rf_long <- function(data, identity, sep, caller, cores = 1) {
  # A table made by reference_extract() is taken as it is.
  if (inherits(data, "scientometrics_result") && identical(attr(data, "describe")$kind, "reference_table")) {
    return(unclass(data)$references)
  }
  # The columns are named as the user's data names them: `references` and `year` in a tidy bibliography,
  # `CR` and `PY` in a bibliometrix data frame.
  bibliometrix <- ("CR" %in% names(data) && !"references" %in% names(data)) ||
    ("PY" %in% names(data) && !"year" %in% names(data))
  cited_column <- if (bibliometrix) "CR" else "references"
  year_column <- if (bibliometrix) "PY" else "year"
  absent <- c(cited_column, year_column)[!c("CR", "PY") %in% names(data)]
  if (length(absent) > 0L) {
    .bad_input(sprintf("`data` has no column %s: the cited references and the year of each paper are needed",
                       paste0("`", absent, "`", collapse = " or ")))
  }
  .bb_one_string(sep, "sep")
  pieces <- .ct_split(data$CR, sep)
  if (nrow(pieces) == 0L) .bad_input(sprintf("`%s` holds no reference: no paper has a reference", cited_column))
  # Whole calendar years: an infinite or fractional year is refused (every verb counts on a grid of whole years).
  pieces$citing_year <- .bb_years(data$PY, year_column)[pieces$paper]
  undated <- is.na(pieces$citing_year)
  if (any(undated)) {
    message(sprintf("%s: %s references of papers without a year are left out", caller,
                    format(sum(undated), big.mark = ",")))
    pieces <- pieces[!undated, , drop = FALSE]
    if (nrow(pieces) == 0L) .bad_input(sprintf("no paper with a `%s` has a reference", year_column))
  }
  .rf_keyed(pieces, identity, caller, cores)
}

# The references of the papers (`paper`, `reference`, `citing_year`, and `id` when the table carries it), each
# with the year and the key of the work it cites, one row per citing paper and cited work. It is the second half
# of .rf_long(), apart so that a table whose texts were rewritten (reference_clean(), reference_resolve()) gets
# its keys as the papers with those texts would.
.rf_keyed <- function(pieces, identity, caller, cores = 1) {
  # Each distinct reference text is read once; with several cores, in as many parts at once. The keys are
  # made from all of them together (.rf_work() compares the volumes of a key across references).
  texts <- unique(pieces$reference)
  chunks <- split(seq_along(texts), ceiling(seq_along(texts) / ceiling(length(texts) / max(1, cores))))
  # A process reads its part of the texts into seven columns of about the size of the texts.
  read <- .bb_parallel(chunks, \(rows) {
    .rf_parse(texts[rows])[c("reference", "family", "year", "page", "volume", "doi", "title_start")]
  }, min(cores, length(chunks)), each = 8 * as.numeric(utils::object.size(texts)) / length(chunks), caller = caller)
  parsed <- do.call(rbind, read)
  at <- match(pieces$reference, texts)
  pieces$cited_year <- parsed$year[at]
  keys <- .rf_work(parsed, identity)
  split_by_doi <- attr(keys, "split_by_doi") %||% 0L
  pieces$work <- keys[at]
  repeated <- duplicated(pieces[c("paper", "work")]) & !is.na(pieces$work)
  pieces <- pieces[!repeated, , drop = FALSE]
  rownames(pieces) <- NULL
  message(sprintf("%s: %s references in %s papers; %s distinct cited works (identity \"%s\"); %s references without a year; %s that name no work (no letter but a year or a page)%s%s",
                  caller, format(nrow(pieces), big.mark = ","), format(length(unique(pieces$paper)), big.mark = ","),
                  format(length(unique(stats::na.omit(pieces$work))), big.mark = ","), identity,
                  format(sum(is.na(pieces$cited_year)), big.mark = ","), format(sum(is.na(pieces$work)), big.mark = ","),
                  if (any(repeated)) sprintf("; %s repeats of a work in one paper counted once", format(sum(repeated), big.mark = ",")) else "",
                  if (split_by_doi > 0L) sprintf("; %s keys held references with different DOIs (as parsed) and were split by DOI",
                                                 format(split_by_doi, big.mark = ",")) else ""))
  pieces
}

# A table of references with its texts rewritten to `reference` (one for each row), keyed again.
.rf_rewritten <- function(table, reference, caller) {
  identity <- attr(table, "describe")$identity
  pieces <- unclass(table)$references
  pieces$reference <- reference
  long <- .rf_keyed(pieces[setdiff(names(pieces), c("cited_year", "work"))], identity, caller)
  .bb_result(long, "reference_table", "references",
             sprintf("%s references to %s cited works, identity \"%s\"", format(nrow(long), big.mark = ","),
                     format(length(unique(stats::na.omit(long$work))), big.mark = ","), identity),
             list(identity = identity))
}

#' Read the cited references of a corpus into one table, once
#'
#' @description
#' `reference_extract()` reads the references of every paper into one table, one
#' row per citing paper and cited work, with the year of each and the key that
#' tells cited works apart. It answers which works each paper cites, and when.
#' Every `reference_` verb takes this table in place of the papers, so that a
#' large corpus is read once for all of them.
#'
#' @details
#' The references of a paper are split at `sep`, and each is read for its year
#' and its first author, page and volume. What is read depends on the form of
#' the reference:
#'
#' * the year: in brackets (Scopus, APA), after the first author (Web of
#'   Science) or before the volume (Vancouver);
#' * the first page: "pp. 1-9" or "p. 5" (Scopus), "P55" (Web of Science),
#'   ", 1(2), 1-9" after the volume (APA) and ":179-211" after the date
#'   (Vancouver: "2001;12(3):179-211", also with a month, "2001 Jan;1(2):1-9",
#'   or without a volume, "2001:1-9");
#' * the volume: only where Web of Science states it ("V33"); the volume of a
#'   Scopus, APA or Vancouver reference is not read.
#'
#' A cited work is then known by `identity`:
#'
#' * `"work"` (default): its first author's family name (letters only, in
#'   capitals), its year and its first page, as in `LEE|2001|P1`; without a
#'   page, the first 40 letters and digits of the text after the authors
#'   (which can hold the year, a volume or an issue, so that two spellings of
#'   a page-less work, a book mostly, can be two works). When one key holds
#'   references to two or more volumes (Web of Science writes "V33, P74"), each
#'   volume is a work of its own; a reference without a volume joins its key's
#'   only volume. A reference whose family name or year cannot be read is
#'   known by its whole text, as under `"text"`. Two spellings of one work
#'   ("Lee A., T1, J, 1, pp. 1-9" and "LEE A., Title one, J X, 1, pp. 1-9",
#'   both 2001) are one work. When the references of one key state two or more
#'   different DOIs, each DOI is a work of its own (two papers of one first
#'   author and year that start on the same page of two journals); a reference
#'   without a DOI under such a key cannot be placed and keeps the key without
#'   one, and a key whose references state one DOI, or none, is not split. A
#'   message counts the keys split. The DOIs are those the parser reads (whole,
#'   also one that holds ";"), and the source is not read: two such works
#'   without DOIs are still one work. This key is a choice of this package:
#'   the CRExplorer of Thor, Marx, Leydesdorff and Bornmann (2016) matches
#'   references by the similarity of the authors and the source, refined by
#'   volume, page and DOI.
#'
#'   Known limit: the DOI only splits a work inside a key that author, year
#'   and page already made; it never joins or separates references on its
#'   own. "Lee A., T, J X, 1, pp. 1-9, (2001)" and "Lee A., T, J Y, 1, pp. 1-9,
#'   (2001)", two journals with no DOI, stay one work (`LEE|2001|P1`); with
#'   DOIs 10.1234/X and 10.1234/Y they are two. The volume is applied first:
#'   references of one DOI in volumes V1 and V2 are split by volume before
#'   their DOIs are compared, so one DOI can be two works. A reference that is
#'   a DOI alone (no author or year read) is keyed by its text, so two
#'   spellings of one DOI are two works, and two DOIs written alike can be one.
#' * `"text"`: the whole reference in capitals, its letters and digits only:
#'   case, spaces and punctuation are dropped, and any other difference in
#'   writing (a letter, a digit, a word) makes another work.
#'
#' With `span`, the papers of those years are taken first and the keys are
#' made among their references alone, as in the same call on those papers. A
#' table read once keeps the keys it was read with: cut with `span` later it
#' keeps its rows of those citing years, and a work that the references of
#' other years split in two stays split. Read the table with the `span`
#' studied when the two must agree. A work written
#' twice in one paper counts once there. A reference whose year cannot be read
#' keeps its place with `cited_year` `NA`. A reference that holds no letter,
#' in any script, besides its numbers and the markers of pages, volumes and
#' issues ("(2019)", which Scopus writes for some references, or "(2019),
#' pp. 3-9") names no work: its `work` is `NA`; it counts in the ages and not
#' as a work. A short name ("AI (2001)") or one in another script is a work.
#' Papers without a year are left out (a message counts their references). A
#' citing year must be a whole year: one within rounding of a whole year (at
#' most \eqn{1.5 \times 10^{-8}} from it, such as `2020 - 1e-9`) is taken as
#' that year, before `span` is applied, from the papers and from a table
#' alike; an infinite year or one further from a whole year is refused.
#'
#' The references are split at `sep`. With `sep = ";"`, a piece that is the
#' rest of the reference before it is joined back: the volume and pages of a
#' Vancouver reference ("Lee A. Title. J. 2001;1(2):1-9." stays one
#' reference), the end of a title that holds ";", and a Scopus author list
#' written with ";" ("Kim J.; Lee A., Title, ..." is one reference by Kim and
#' Lee). Another `sep` is split as written. A piece that cannot be told to be
#' the rest of a reference is a reference of its own; for references written
#' by hand, a separator they never hold (such as `" | "`) is safest.
#'
#' @param data A bibliography with one row per paper: a tidy one (columns
#'   `references` and `year`, as [data_read()] gives) or a bibliometrix data
#'   frame (`CR` and `PY`).
#' @param identity How a cited work is known: `"work"` (default; first author,
#'   year and first page) or `"text"` (the whole reference). See *Details*.
#' @param cores How many parts of the references are read at the same time:
#'   one whole number, 1 or more. Default 1. The keys are the same for any
#'   number of cores.
#' @param sep The separator between the references of a paper: one non-empty
#'   string. Default `";"`.
#' @param span The citing years to keep: the first and the last, such as
#'   `c(1990, 2025)`, both included; `NA` leaves an end open. Default `NULL`:
#'   every paper with a year.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#' @param id The column of `data` that names each paper, such as `"id"`; its
#'   values must be present, not blank, and differ from paper to paper, over
#'   every row of `data` (also the rows outside `span`). Given, the table has a
#'   column `id` beside `paper`. Default `NULL`: no `id` column.
#'
#' @return A `scientometrics_result` with one table, `get_results(x,
#'   "references")`, one row per citing paper and cited work:
#'   * `paper`: the row of the paper in `data` (as given, before `span`);
#'   * `id`: the paper's identifier, only when `id` is given;
#'   * `reference`: the reference as written (the first spelling, when the
#'     paper cites the work twice);
#'   * `citing_year`: the year of the citing paper;
#'   * `cited_year`: the year of the cited work, `NA` when it cannot be read;
#'   * `work`: the key of the cited work under `identity`, `NA` for a
#'     reference that names no work.
#'
#'   Raises `scientometrics_bad_input` for a bad argument, when `data` is not
#'   a data frame with rows or is already a table of references, when it has
#'   no column of references or of years, when a year is infinite or not a
#'   whole number, when no paper (in `span`) has a reference, or when `id`
#'   names a missing column or one with missing, blank or repeated values.
#'
#' @references
#' Thor, A., Marx, W., Leydesdorff, L., & Bornmann, L. (2016). Introducing
#' CitedReferencesExplorer (CRExplorer): A program for reference publication
#' year spectroscopy with cited references standardization. *Journal of
#' Informetrics*, 10(2), 503-515. \doi{10.1016/j.joi.2016.02.005}
#'
#' @seealso [reference_read()] for the same table read from the files of a
#'   corpus too large to hold with its references; [reference_age()], [reference_turnover()], [reference_survival()],
#'   [reference_trajectories()], [reference_concentration()],
#'   [reference_bursts()], [reference_periods()] take the table;
#'   [reference_clean()] merges spellings of one work first.
#'
#' @examples
#' papers <- data.frame(
#'   id = c("P1", "P2"),
#'   references = c(
#'     "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'     "LEE A., Title one, J X, 1, pp. 1-9, (2001)"
#'   ),
#'   year = c(2010, 2011)
#' )
#' # The two spellings of Lee (2001) are one work, LEE|2001|P1.
#' cited <- reference_extract(papers, id = "id")
#' get_results(cited, "references")
#' # Under "text" they are two works.
#' as_written <- reference_extract(papers, identity = "text")
#' get_results(as_written, "references")
#' # The table is read once and given to the other reference_ verbs.
#' aged <- reference_age(cited)
#' get_results(aged, "ages")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_extract <- function(data, identity = c("work", "text"), cores = 1, sep = ";", span = NULL, id = NULL) {
  identity <- .rf_identity(identity)
  .bb_whole(cores, "cores")
  if (!is.finite(cores)) .bad_input("`cores` must be one whole number, 1 or more")
  if (.rf_is_table(data)) .bad_input("`data` is already a table of references; give the papers")
  long <- .rf_input(data, identity, sep, span, "reference_table", FALSE, id, cores)
  .bb_result(long, "reference_table", "references",
             sprintf("%s references to %s cited works, identity \"%s\"", format(nrow(long), big.mark = ","),
                     format(length(unique(stats::na.omit(long$work))), big.mark = ","), identity),
             list(identity = identity))
}

# `identity` as the verbs take it: its default vector stands for its first value.
.rf_identity <- function(identity) {
  if (identical(identity, c("work", "text"))) identity <- "work"
  if (!(is.character(identity) && length(identity) == 1L && !is.na(identity) && identity %in% c("work", "text"))) {
    .bad_input("`identity` must be \"work\" or \"text\"")
  }
  identity
}

.rf_is_table <- function(data) {
  inherits(data, "scientometrics_result") && identical(attr(data, "describe")$kind, "reference_table")
}

# The references a verb counts, one row per citing paper and cited work (see .rf_long()): read from the papers,
# or taken from a table of reference_extract(). `paper` is the row of the paper in the data as given. From the
# papers, `span` keeps the papers of its years first and the keys are made among their references. From a table
# the keys are the table's own and `span` keeps its rows of those citing years: the keys cannot be made again
# without the papers, so an `identity` given (`given_identity`) must be the table's own.
.rf_input <- function(data, identity, sep, span, caller, given_identity, id = NULL, cores = 1) {
  if (.rf_is_table(data)) {
    built <- attr(data, "describe")$identity
    if (given_identity && !identical(identity, built)) {
      .bad_input(sprintf("the table was read with identity \"%s\"; read the papers again with reference_extract(identity = \"%s\")",
                         built, identity))
    }
    if (!is.null(id)) .bad_input("`id` is set when the table is read: reference_extract(id = )")
    .rf_check_span(span)
    stored <- unclass(data)$references
    # A table saved by an earlier version, or edited, can hold years the papers would not give: they are checked
    # as the papers' years are (whole years; within rounding of one, that year).
    stored$citing_year <- .bb_years(stored$citing_year, "citing_year")
    return(.rf_span(stored, span, caller))
  }
  data <- .bb_check(data)
  # The span is checked before the references are read, so that a bad span fails at once. Which papers it keeps
  # is decided on the citing years as .bb_years() gives them (a year within rounding of a whole year is that
  # year), for the papers as for a table.
  .rf_check_span(span)
  ids <- if (!is.null(id)) .ct_ids(data, id, caller)
  if (!is.null(ids) && any(!nzchar(trimws(ids)))) {
    .bad_input(sprintf("the identifiers of the papers (`%s`) must be present and differ from paper to paper; %d %s blank",
                       id, sum(!nzchar(trimws(ids))), if (sum(!nzchar(trimws(ids))) == 1L) "is" else "are"))
  }
  # The papers of `span` are taken before the references are read: the works are told apart among the references
  # of those papers alone, as in the same call on the papers of those years. `paper` stays the row of the data
  # as given.
  rows <- if (is.null(span)) seq_len(nrow(data)) else .rf_span_rows(data, span)
  long <- .rf_long(data[rows, , drop = FALSE], identity, sep, caller, cores)
  long$paper <- rows[long$paper]
  if (!is.null(ids)) long <- data.frame(long["paper"], id = ids[long$paper], long[setdiff(names(long), "paper")],
                                        stringsAsFactors = FALSE)
  long
}

# The rows of the papers whose year is inside `span`, the years read as .bb_years() gives them (a year within
# rounding of a whole year is that year).
.rf_span_rows <- function(data, span) {
  .bb_needs(data, "PY")
  inside <- which(.bb_span_inside(.bb_years(data$PY, "year"), span))
  if (length(inside) == 0L) {
    .bad_input(sprintf("no paper has a year from %s to %s", .bb_span_said(span)[1L], .bb_span_said(span)[2L]))
  }
  # The papers of the span may be the ones that have no reference, while others have: the span is named.
  if ("CR" %in% names(data) && !any(.bb_cell_filled(data$CR[inside]))) {
    .bad_input(sprintf("no paper of the `span` (%s to %s) has a reference", .bb_span_said(span)[1L], .bb_span_said(span)[2L]))
  }
  inside
}

# The references of the papers `data` in the table `cited` (reference_read(), reference_extract()), for the verbs
# that count from such a table: the rows of the papers of `data`, matched by `id`, as the table itself. Papers
# left out of `data` since the table was read (a filter, a year dropped) take their references with them.
.rf_cited <- function(data, cited) {
  if (is.null(cited)) return(data)
  if (!.rf_is_table(cited)) .bad_input("`cited` must be the table of reference_read() or reference_extract()")
  if (.rf_is_table(data)) .bad_input("`data` is already a table of references: give it alone, or the papers with `cited`")
  papers <- .bb_check(data)
  table <- .bb_main(cited)
  if (!"id" %in% names(table)) {
    .bad_input("`cited` has no `id` to match the papers by: read it with reference_read(id = \"id\") or reference_extract(id = \"id\")")
  }
  if (!"id" %in% names(data)) .bad_input("`data` has no `id` to match `cited` by")
  if ("CR" %in% names(papers) && !all(is.na(papers$CR))) {
    .bad_input("`data` holds references and `cited` is given: give the papers read without them (data_read(drop = \"references\")), or no `cited`")
  }
  inside <- as.character(table$id) %in% as.character(data$id)
  if (!any(inside)) .bad_input("no paper of `data` is in `cited`: the `id` of the two do not meet")
  if (all(inside)) return(cited)
  .bb_with_main(cited, \(rows) {
    kept <- rows[inside, , drop = FALSE]
    rownames(kept) <- NULL
    kept
  })
}

# `span` as the verbs take it: two years, the first not after the last, NA for an open end (as .bb_span() checks
# it), without asking yet which papers it keeps.
.rf_check_span <- function(span) {
  if (is.null(span)) return(invisible(NULL))
  ok <- (is.numeric(span) || all(is.na(span))) && length(span) == 2L && !any(is.nan(span)) &&
    (anyNA(span) || span[1L] <= span[2L])
  if (!ok) .bad_input("`span` must be two years, the first and the last, such as c(1980, 2025); NA leaves an end open")
  invisible(span)
}

# The rows of the references whose citing year is inside `span`, numbered again, with a message of what is kept
# (the message of .rf_long() counts every paper read).
.rf_span <- function(long, span, caller) {
  if (is.null(span)) return(long)
  kept <- .bb_span(long, span, year = "citing_year")
  rownames(kept) <- NULL
  message(sprintf("%s: the citing years %s to %s keep %s references in %s papers", caller,
                  format(min(kept$citing_year)), format(max(kept$citing_year)), format(nrow(kept), big.mark = ","),
                  format(length(unique(kept$paper)), big.mark = ",")))
  kept
}

# How often each pair of values occurs: the distinct pairs of `a` and `b`, sorted, with their count `n`.
# One sort of the pairs and the lengths of their runs, where aggregate() makes a group for every pair.
.rf_pairs_count <- function(a, b) {
  ordered <- order(a, b, method = "radix")
  a <- a[ordered]
  b <- b[ordered]
  starts <- c(TRUE, a[-1L] != a[-length(a)] | b[-1L] != b[-length(b)])
  starts[is.na(starts)] <- TRUE
  first <- which(starts)
  data.frame(a = a[first], b = b[first], n = diff(c(first, length(a) + 1L)), stringsAsFactors = FALSE)
}

# How often each work is cited in each citing year: `work`, `citing_year`, `papers`.
.rf_by_year <- function(long) {
  counted <- .rf_pairs_count(long$work, long$citing_year)
  data.frame(work = counted$a, citing_year = counted$b, papers = counted$n, stringsAsFactors = FALSE)
}

# The most frequent value of `b` for each `a` (the first in sort order among equals), for the `a` in `only`.
.rf_mode_of <- function(a, b, only) {
  inside <- a %in% only
  counted <- .rf_pairs_count(a[inside], b[inside])
  counted <- counted[order(counted$a, -counted$n, counted$b, method = "radix"), , drop = FALSE]
  counted <- counted[!duplicated(counted$a), , drop = FALSE]
  stats::setNames(counted$b, counted$a)
}

#' Measure how old the references of a corpus are, year by year
#'
#' @description
#' `reference_age()` measures how old the works a corpus cites are, citing
#' year by citing year: the mean and median age of the references, the share
#' that is recent (Price's index) and the share that is old. For each citing
#' paper it also gives the mean age of its references and how much they
#' spread. It answers whether a field builds on recent or on old work, and
#' how that changes over time.
#'
#' @details
#' The age of a reference is the year of the citing paper minus the year of
#' the cited work: \eqn{a = y_{citing} - y_{cited}}. A reference whose year
#' cannot be read has no age and is left out of the ages (it still counts in
#' `references`). Ages below 0 (a work cited before its year: in-press work,
#' or a misread year) and above `window` are left out and counted in a
#' message (Lariviere, Archambault and Gingras, 2008, read 100 years). A work
#' cited twice in one paper counts once.
#'
#' For the \eqn{n} ages \eqn{a_1, \dots, a_n} of the references made in a
#' citing year:
#'
#' * `mean_age` \eqn{= \frac{1}{n}\sum_i a_i}.
#' * `median_age`: the median age, the citing half-life (R's `median()`: the
#'   mean of the two middle ages when \eqn{n} is even).
#' * `price_index` \eqn{= 100 \cdot n_{r} / n}, where \eqn{n_{r}} is the
#'   number of ages at most \eqn{r} = `recent`. Price (1970) took the share of
#'   references to "the last five years"; Egghe (1997) defines it as the share
#'   not older than a given age. With `recent = 5` a reference of the citing
#'   year and of the five years before it is recent (six publication years);
#'   `recent = 4` reads "the last five years" as five publication years.
#' * `percent_old` \eqn{= 100 \cdot n_{o} / n}, where \eqn{n_{o}} is the
#'   number of ages at least \eqn{o} = `old` (Verstak and colleagues, 2014,
#'   used 10 years).
#'
#' Every measure of a year is over its dated references: the references of
#' its papers (each work once per paper, also a reference that names no work
#' but has a year) with an age from 0 to `window`. A paper with many
#' references weighs more than one with few; and comparing the Price index
#' with another study needs the same `window` and the same reading of
#' "recent".
#'
#' For each citing paper, `cov_age` is the coefficient of variation of the
#' ages of its references, `sd_age / mean_age`, the spread of the ages that
#' Mukherjee, Romero, Jones and Uzzi (2017) relate to the impact of a paper.
#'
#' Egghe (1997) shows that the Price index is a function of the mean and of
#' the median reference age under a model of exponential ageing (the number
#' of references decreasing exponentially with age). The Price index here is
#' counted directly, with no model: two years with the same mean and median
#' age can have different Price indexes.
#'
#' These are synchronous measures (the references made in a year, looking
#' back), not corrected for the growth of the literature: in a growing
#' literature references are younger only because there is more recent work
#' to cite (Egghe, 1997).
#'
#' @param data A bibliography with one row per paper (tidy columns
#'   `references` and `year`, or bibliometrix's `CR` and `PY`), or the table
#'   of [reference_extract()], which is read once for every `reference_` verb.
#' @param recent The age up to which a reference counts as recent, for
#'   `price_index`: one whole number, 0 or more. Default 5.
#' @param old The age from which a reference counts as old, for
#'   `percent_old`: one whole number, 1 or more. Default 10.
#' @param window The largest age counted: one whole number, 1 or more (`Inf`
#'   for no limit). Default 100.
#' @param identity How a cited work is known: `"work"` (default) or `"text"`;
#'   see [reference_extract()]. The age of a reference does not depend on it,
#'   but the measures do: two spellings of one work in a paper are one
#'   reference under an identity that merges them and two under one that does
#'   not, so they weigh once or twice in that paper's year. A table of
#'   [reference_extract()] keeps the identity it was read with; another
#'   `identity` given with it is refused.
#' @param sep The separator between the references of a paper. Default
#'   `";"`.
#' @param span The citing years to keep, such as `c(1990, 2025)`; `NA` leaves
#'   an end open. Default `NULL`: every year.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#' @param cited The references of the papers, for papers read without them:
#'   the table of [reference_read()] (or [reference_extract()]) read with
#'   `id`, matched to `data` by `id`. The references of the papers of
#'   `data` are counted from it, as from the table given alone. Default
#'   `NULL`: the references are in `data`, or `data` is the table.
#' @param id The column of `data` that names each paper, such as `"id"`; its
#'   values must be present, not blank, and differ from paper to paper.
#'   Given, the `papers` table has a column `id` beside `paper`. For a table
#'   of [reference_extract()], give `id` there. Default `NULL`.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with two tables.
#'
#'   `get_results(x, "ages")`: one row per citing year:
#'   * `year`: the citing year;
#'   * `papers`: papers of the year with at least one reference;
#'   * `references`: their references (distinct works per paper, with or
#'     without a year);
#'   * `dated`: the references with an age from 0 to `window`, on which every
#'     age measure is computed;
#'   * `mean_age`, `median_age`: in years, `NA` for a year with no dated
#'     reference;
#'   * `price_index`: percent of the dated references at most `recent` years
#'     old;
#'   * `percent_old`: percent at least `old` years old.
#'
#'   `get_results(x, "papers")`: one row per citing paper with a dated
#'   reference: `paper` (its row in `data`), `id` (when `id` is given),
#'   `year`, `references` (its dated references), `mean_age`, `sd_age` (the
#'   sample standard deviation, `NA` for one reference) and `cov_age`
#'   (`sd_age / mean_age`, `NA` when the mean is 0 or the deviation is `NA`).
#'   With no dated reference it has no rows and the same columns.
#'
#'   Raises `scientometrics_bad_input` for a bad argument, when `data` has no
#'   column of references or of years, when a year is infinite or not a whole
#'   number, when no paper with a year has a reference, or when a table of
#'   [reference_extract()] is given with another `identity` or with `id`.
#'
#' @references
#' Egghe, L. (1997). Price index and its relation to the mean and median
#' reference age. *Journal of the American Society for Information Science*,
#' 48(6), 564-573. \doi{10.1002/(SICI)1097-4571(199706)48:6<564::AID-ASI8>3.0.CO;2-S}
#'
#' Lariviere, V., Archambault, E., & Gingras, Y. (2008). Long-term variations
#' in the aging of scientific literature: From exponential growth to
#' steady-state science (1900-2004). *Journal of the American Society for
#' Information Science and Technology*, 59(2), 288-296.
#' \doi{10.1002/asi.20744}
#'
#' Mukherjee, S., Romero, D. M., Jones, B., & Uzzi, B. (2017). The nearly
#' universal link between the age of past knowledge and tomorrow's
#' breakthroughs in science and technology: The hotspot. *Science Advances*,
#' 3(4), e1601315. \doi{10.1126/sciadv.1601315}
#'
#' Price, D. J. de S. (1970). Citation measures of hard science, soft science,
#' technology, and nonscience. In C. E. Nelson & D. K. Pollock (Eds.),
#' *Communication among scientists and engineers* (pp. 3-22). Heath.
#'
#' Verstak, A., Acharya, A., Suzuki, H., Henderson, S., Iakhiaev, M., Lin, C.
#' C. Y., & Shetty, N. (2014). On the shoulders of giants: The growing impact
#' of older articles. arXiv:1411.0275. \doi{10.48550/arXiv.1411.0275}
#'
#' @seealso [reference_extract()] to read the references once,
#'   [reference_years()] for the spectrogram of the cited years,
#'   [reference_turnover()], [reference_survival()].
#'
#' @examples
#' papers <- data.frame(
#'   id = c("P1", "P2"),
#'   references = c(
#'     "Lee A., T1, J X, 1, pp. 1-9, (2001); Kim J., T2, J Y, 2, pp. 3-4, (2010)",
#'     "Lee A., T1, J X, 1, pp. 1-9, (2001)"
#'   ),
#'   year = c(2015, 2020)
#' )
#' # 2015: ages 14 and 5 (mean 9.5, half of them recent); 2020: age 19.
#' aged <- reference_age(papers, id = "id")
#' get_results(aged, "ages")
#' get_results(aged, "papers")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_age <- function(data, recent = 5, old = 10, window = 100, identity = c("work", "text"), sep = ";",
                          span = NULL, id = NULL, cited = NULL) {
  given_identity <- !missing(identity)
  identity <- .rf_identity(identity)
  .bb_whole(recent, "recent", least = 0)
  .bb_whole(old, "old", least = 1)
  .bb_whole(window, "window", most = Inf)
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_age", given_identity, id)
  long$age <- long$citing_year - long$cited_year
  outside <- !is.na(long$age) & (long$age < 0 | long$age > window)
  if (any(outside)) {
    message(sprintf("reference_age: %s references with an age below 0 or above %s are left out of the ages",
                    format(sum(outside), big.mark = ","), format(window)))
  }
  aged <- long[!is.na(long$age) & !outside, , drop = FALSE]
  years <- sort(unique(long$citing_year))
  # A measure of each citing year, NA for a year with nothing to measure.
  each_year <- \(values, year, measure) {
    vapply(split(values, factor(year, levels = years)), \(v) if (length(v)) measure(v) else NA_real_, numeric(1),
           USE.NAMES = FALSE)
  }
  ages <- data.frame(year = years,
                     papers = each_year(long$paper, long$citing_year, \(v) length(unique(v))),
                     references = each_year(long$paper, long$citing_year, length),
                     dated = as.numeric(tabulate(match(aged$citing_year, years), nbins = length(years))),
                     mean_age = each_year(aged$age, aged$citing_year, mean),
                     median_age = each_year(aged$age, aged$citing_year, stats::median),
                     price_index = each_year(aged$age, aged$citing_year, \(v) 100 * mean(v <= recent)),
                     percent_old = each_year(aged$age, aged$citing_year, \(v) 100 * mean(v >= old)))
  per_paper <- split(aged$age, factor(aged$paper, levels = unique(aged$paper)))
  first_row <- match(names(per_paper), as.character(aged$paper))
  papers <- data.frame(paper = aged$paper[first_row], year = aged$citing_year[first_row],
                       references = lengths(per_paper, use.names = FALSE),
                       mean_age = vapply(per_paper, mean, numeric(1), USE.NAMES = FALSE),
                       sd_age = vapply(per_paper, \(v) if (length(v) > 1L) stats::sd(v) else NA_real_, numeric(1),
                                       USE.NAMES = FALSE))
  # A double in every case, also with no paper (ifelse() of nothing is logical).
  positive <- papers$mean_age > 0
  papers$cov_age <- rep(NA_real_, nrow(papers))
  papers$cov_age[positive] <- papers$sd_age[positive] / papers$mean_age[positive]
  if ("id" %in% names(aged)) {
    papers <- data.frame(papers["paper"], id = aged$id[first_row], papers[setdiff(names(papers), "paper")],
                         stringsAsFactors = FALSE)
  }
  papers <- papers[order(papers$paper), , drop = FALSE]
  rownames(papers) <- NULL
  .bb_result(ages, "reference_ages", "references",
             sprintf("Age of the references, %s to %s; recent: %s years or less", format(min(years)), format(max(years)),
                     format(recent)),
             list(tables = list(papers = papers)))
}

# The class of each unit in each year it appears (as authorship_turnover() reads authors): `newcomer` (first
# year, seen later), `transient` (one year only), `terminator` (seen before, not after), `continuant`.
.rf_demography <- function(unit, year, window) {
  seen <- unique(data.frame(unit = unit, year = year, stringsAsFactors = FALSE))
  seen <- seen[order(seen$unit, seen$year, method = "radix"), , drop = FALSE]
  rows <- nrow(seen)
  same <- seen$unit[-1L] == seen$unit[-rows]
  gap <- diff(seen$year)
  reach <- window %||% Inf
  before <- c(FALSE, same & gap <= reach)
  after <- c(same & gap <= reach, FALSE)
  seen$class <- ifelse(before, ifelse(after, "continuants", "terminators"), ifelse(after, "newcomers", "transients"))
  seen
}

#' Follow how the set of cited works changes from one year to the next
#'
#' @description
#' `reference_turnover()` follows how the set of works a corpus cites changes
#' from one citing year to the next: which works are cited for the first time,
#' in one year only, for the last time, or before and after; how much of a
#' year's cited works the next year cites again; and how stable the ranking of
#' the most cited works is. It answers whether a field keeps building on the
#' same works or keeps replacing them.
#'
#' @details
#' Each cited work falls, in each citing year in which it is cited, in one of
#' four classes, as authors do in [authorship_turnover()]:
#'
#' * `newcomers`: cited that year for the first time, and again later;
#' * `transients`: cited that year and in no other;
#' * `terminators`: cited before, and that year for the last time;
#' * `continuants`: cited before and again later.
#'
#' "First", "last", "before" and "later" are within the years the data covers
#' (and within `window`). The four classes are this package's own, inspired
#' by the author demography of Price and Gursey (1975) and not a copy of it.
#' Price and Gursey tell strong from weak continuants and count as
#' continuants authors who did not publish in a year; in their refined model
#' transients are counted apart, recruits are those who join the continuing
#' population and terminators those who leave it, while their broader flows
#' of births and deaths overlap through the transients (a transient is born
#' and dies in one year). The four classes here are exclusive and rest only on
#' the years in which a work is seen cited. And they are transferred from
#' authors to cited works, which no published work does.
#'
#' The years covered run from the first to the last citing year with a
#' reference (named or not): the classes are counted on what was seen in
#' them, and a year inside them with no named work is read as a year in which
#' no work was cited, not as a year unseen. The first and the last year cannot
#' tell the classes apart (nothing is seen before or after them), so their
#' counts are `NA`. With `window` \eqn{w}, "before" and "later" reach \eqn{w}
#' years only, and the first and last \eqn{w} years of the data are `NA`
#' (whatever years hold named works).
#'
#' With \eqn{R_t} the set of works cited in year \eqn{t}:
#'
#' * `retention` \eqn{= 100 \cdot |R_{t-1} \cap R_t| / |R_{t-1}|}: the share of
#'   the previous year's works cited again (successive knowledge inheritance,
#'   Zhou, Dong and Xia, 2023, whose denominator is the prior year).
#' * `jaccard` \eqn{= |R_{t-1} \cap R_t| / |R_{t-1} \cup R_t|}: the overlap of
#'   the two years (the stability of Small, 1977, here over all cited works,
#'   not a cluster).
#' * `top_rank_correlation`: the Spearman correlation between the citation
#'   counts in year \eqn{t} and in year \eqn{t+1} of the `n` works most
#'   cited in \eqn{t} (a work not cited in \eqn{t+1} counts 0), ranked among
#'   those `n` works only, ties sharing the average rank. Chu and Evans
#'   (2021) compare the top 50 of a year with the next year by Spearman's rho;
#'   how they treat ties at the cut-off and works not cited in the next year
#'   is not stated, so these are choices of this package: works tied at the
#'   cut-off enter in the order of their keys (another choice among them can
#'   change rho, or whether it is defined at all; a message names every year
#'   with a next year whose cut-off splits a tie), and a work not cited in the
#'   next year counts 0. `NA` with fewer than three works, or when either
#'   count is constant.
#'
#' The three year-to-year measures compare adjacent calendar years only,
#' never a year further away. `retention` and `jaccard` of a year whose
#' previous calendar year names no work are `NA`; `top_rank_correlation` of a
#' year whose next calendar year names no work is `NA`. A message names the
#' years of each kind.
#'
#' All of these depend on the size of the citing literature: a larger year
#' cites more works and retains more of them (Zhou and colleagues show it). A
#' work written two ways counts as two works, which inflates the transients:
#' clean the references first ([reference_clean()]).
#'
#' @inheritParams reference_age
#' @param window How many years before and after count as "before" and
#'   "later": one whole number, 1 or more. Default `NULL` (or `Inf`): all of
#'   them.
#' @param n How many of the most cited works of a year enter
#'   `top_rank_correlation`: a whole number of 3 or more (with two works rho is
#'   1, -1 or undefined), or `Inf` or `"all"` for every work. Default 50. It is
#'   part of the definition of the indicator, not a number of rows returned: the
#'   table has one row per year.
#' @param identity How a cited work is known: `"work"` (default) or `"text"`;
#'   see [reference_extract()]. A table of [reference_extract()] keeps the
#'   identity it was read with.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top` for `n`. Any other argument
#'   is refused.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with one table, `get_results(x,
#'   "turnover")`, one row per citing year with a named work:
#'   * `year`: the citing year;
#'   * `works`: the distinct works cited that year;
#'   * `newcomers`, `transients`, `terminators`, `continuants`: how many of
#'     those works fall in each class (`NA` where the classes cannot be told
#'     apart; the four sum to `works` otherwise);
#'   * `percent_newcomers`, `percent_transients`, `percent_terminators`,
#'     `percent_continuants`: the same as percents of `works`;
#'   * `retention`: percent of the previous year's works cited again;
#'   * `jaccard`: the overlap with the previous year, 0 to 1;
#'   * `top_rank_correlation`: Spearman's rho with the next year, -1 to 1.
#'
#'   Raises `scientometrics_bad_input` for a bad argument (`n` below 3 or
#'   infinite, `window` below 1), when `data` has no column of references or
#'   of years, when a year is infinite or not a whole number, when no paper
#'   has a reference, or when no reference names a work.
#'
#' @references
#' Chu, J. S. G., & Evans, J. A. (2021). Slowed canonical progress in large
#' fields of science. *Proceedings of the National Academy of Sciences*,
#' 118(41), e2021636118. \doi{10.1073/pnas.2021636118}
#'
#' Price, D. de S., & Gursey, S. (1975). Studies in scientometrics I:
#' Transience and continuance in scientific authorship. *Ciencia da
#' Informacao*, 4(1), 27-40.
#'
#' Small, H. (1977). A co-citation model of a scientific specialty: A
#' longitudinal study of collagen research. *Social Studies of Science*,
#' 7(2), 139-166. \doi{10.1177/030631277700700202}
#'
#' Zhou, H., Dong, K., & Xia, Y. (2023). Knowledge inheritance in
#' disciplines: Quantifying the successive and distant reuse of references.
#' *Journal of the Association for Information Science and Technology*,
#' 74(13), 1515-1531. \doi{10.1002/asi.24833}
#'
#' @seealso [reference_extract()], [reference_survival()] for how long works go
#'   on being cited, [reference_concentration()], [authorship_turnover()] for the
#'   same classes of authors.
#'
#' @examples
#' papers <- data.frame(
#'   references = c(
#'     "Lee A., T1, J, 1, pp. 1-9, (2001)",
#'     "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'     "Kim J., T2, J, 2, pp. 3-4, (2005)",
#'     "Park S., T3, J, 3, pp. 5-6, (2008)"
#'   ),
#'   year = 2010:2013
#' )
#' # 2011: Kim is a newcomer (cited again in 2012), Lee a terminator (cited in
#' # 2010, not after 2011). 2012 cites one of the two works of 2011 again.
#' turnover <- reference_turnover(papers)
#' get_results(turnover, "turnover")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_turnover <- function(data, window = NULL, n = 50, identity = c("work", "text"), sep = ";", span = NULL,
                               cited = NULL, ...) {
  n <- .earlier_arguments(list(...), c(top = "n"), if (!missing(n)) "n")$now$n %||% n
  given_identity <- !missing(identity)
  identity <- .rf_identity(identity)
  if (!is.null(window)) .bb_whole(window, "window", most = Inf)
  # Spearman's rho of two works is always 1 or -1, or undefined: three works at least. Every work (Inf, "all")
  # is no cut-off.
  top <- .bb_n(n, least = 3)
  # An unbounded window is no window.
  if (!is.null(window) && is.infinite(window)) window <- NULL
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_turnover", given_identity)
  # The years observed: the first and the last year in which a paper of the data has a reference, named or not.
  # The classes cannot be told apart near these ends.
  observed <- range(long$citing_year)
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  seen <- .rf_demography(long$work, long$citing_year, window)
  years <- sort(unique(seen$year))
  classes <- c("newcomers", "transients", "terminators", "continuants")
  counts <- unclass(table(factor(seen$year, levels = years), factor(seen$class, levels = classes)))
  edge <- window %||% 1
  unknown <- years < observed[1L] + edge | years > observed[2L] - edge
  counts[unknown, ] <- NA
  works <- as.vector(table(factor(seen$year, levels = years)))
  table <- data.frame(year = years, works = works, counts, stringsAsFactors = FALSE, row.names = NULL)
  table[paste0("percent_", classes)] <- lapply(classes, \(name) 100 * table[[name]] / table$works)
  sets <- split(seen$unit, factor(seen$year, levels = years))
  # Each year against the calendar year before it, when the data holds that year.
  previous <- match(years - 1, years)
  table$retention <- vapply(seq_along(sets), \(i) {
    if (is.na(previous[i])) NA_real_ else 100 * mean(sets[[previous[i]]] %in% sets[[i]])
  }, numeric(1))
  table$jaccard <- vapply(seq_along(sets), \(i) {
    if (is.na(previous[i])) return(NA_real_)
    before <- sets[[previous[i]]]
    shared <- sum(before %in% sets[[i]])
    shared / (length(before) + length(sets[[i]]) - shared)
  }, numeric(1))
  counted <- .rf_by_year(long)
  by_year <- split(counted, factor(counted$citing_year, levels = years))
  following <- match(years + 1, years)
  # The top works of each year, ranked by their counts this year and next; and whether works tied at the cut-off
  # were chosen by their keys (the correlation can depend on which of them enter).
  ranked <- vapply(seq_along(by_year), \(i) {
    this <- by_year[[i]]
    this <- this[order(-this$papers, this$work, method = "radix"), , drop = FALSE]
    tied <- nrow(this) > top && this$papers[top] == this$papers[top + 1L]
    if (is.na(following[i])) return(c(NA_real_, tied))
    leaders <- .bb_head(this, top)
    if (nrow(leaders) < 3L) return(c(NA_real_, tied))
    nxt <- by_year[[following[i]]]
    later <- nxt$papers[match(leaders$work, nxt$work)]
    later[is.na(later)] <- 0
    if (length(unique(leaders$papers)) < 2L || length(unique(later)) < 2L) return(c(NA_real_, tied))
    c(stats::cor(leaders$papers, later, method = "spearman"), tied)
  }, numeric(2))
  table$top_rank_correlation <- ranked[1L, ]
  # Every year with a next year whose cut-off splits a tie: the choice can change rho, and also whether it is
  # defined at all (NA with one choice, a number with another).
  cut_ties <- years[ranked[2L, ] == 1 & !is.na(following)]
  if (length(cut_ties) > 0L) {
    message(sprintf("reference_turnover: %s: works tied at the cut-off of the top %s enter in the order of their keys; top_rank_correlation, and whether it is defined, can depend on which of them enter",
                    paste(cut_ties, collapse = ", "), format(top)))
  }
  if (any(unknown)) {
    message(sprintf("reference_turnover: %s: too close to the ends of the data to tell the classes apart; they are NA",
                    paste(years[unknown], collapse = ", ")))
  }
  # The years whose previous (next) calendar year has no named work: their retention and jaccard (their
  # top_rank_correlation) are NA. The first and the last year are left out of these messages: nothing is before
  # or after them.
  no_before <- years[-1L][diff(years) > 1]
  no_after <- years[-length(years)][diff(years) > 1]
  if (length(no_before) > 0L) {
    message(sprintf("reference_turnover: %s: the year before names no work; retention and jaccard are NA",
                    paste(no_before, collapse = ", ")))
  }
  if (length(no_after) > 0L) {
    message(sprintf("reference_turnover: %s: the year after names no work; top_rank_correlation is NA",
                    paste(no_after, collapse = ", ")))
  }
  .bb_result(table, "reference_turnover", "references",
             sprintf("Turnover of the cited works, %s to %s", format(min(years)), format(max(years))))
}

#' Estimate how long cited works go on being cited
#'
#' @description
#' `reference_survival()` groups the cited works by the year the corpus first
#' cites them (their cohort) and follows each cohort: how many are cited in
#' one year only, how many have stopped being cited, and the share still
#' cited after each number of years. It answers how long a work stays in use
#' in a field once the field has taken it up.
#'
#' @details
#' A work enters in the first year a paper of the corpus cites it and leaves
#' the year after the last: the event is its first silent year after its last
#' citation, and its time in the corpus is `last - first + 1` years. The end
#' is dated back to that year once it is confirmed: a work last cited in the
#' final `buffer` years of the data has not left, since a pause cannot yet be
#' told from an end. It is followed to the end of the data (`end - first`
#' years) and counted as `still_cited`. The end of the data is the last year
#' in which a paper of the data has a reference, also one whose references
#' name no work; a year in which no paper has a reference is not observed.
#' With `buffer = 0` a citation in the last year is an end, in the year after
#' the data.
#'
#' The share of a cohort still cited after `t` years is the product-limit
#' estimate of Kaplan and Meier (1958),
#' \deqn{S(t) = \prod_{u \le t} (1 - e_u / n_u),}
#' where `n_u` works are still followed `u` years after their first citation
#' (`at_risk`) and `e_u` of them leave then (`exits`). Its limits use
#' Greenwood's (1926) variance on the log scale,
#' \deqn{S(t) \exp(\pm z \sqrt{\textstyle\sum_{u \le t} e_u / (n_u (n_u - e_u))}),}
#' the default of `survival::survfit()`, the upper limit capped at 1 (both
#' `NA` once \eqn{S(t) = 0}, as in `survfit()`). A curve runs for the years
#' in which an exit can be seen, `end - buffer - cohort + 1`, which for a
#' recent cohort is none. `median_years` is the first year with
#' `S(t) <= 0.5`, and `median_lower` and `median_upper` the first years at
#' which the lower and the upper limit reach 0.5 (to within rounding); each is
#' `NA` when that is not reached, never extrapolated. This first crossing is
#' the rule of this package: `survival`'s `quantile.survfit()` takes the
#' middle of a flat stretch of the curve at exactly 0.5 instead (a curve at
#' 0.5 from year 1 until the next exit in year 3 gives 1 here and 2 there).
#'
#' Milojevic, Radicchi and Walsh (2018) follow the careers of authors and take
#' an author as still active when the author published in the last years of
#' the database; that is the precedent for `buffer`. Survival analysis of the
#' last citation of a cited work is this package's transfer, which no
#' published work makes, and the event, no citation in the corpus after a
#' year, is a choice. The citations are those of the corpus alone: a work no
#' longer cited here may be cited elsewhere, and a growing corpus cites more
#' works each year, so survival rises with growth.
#'
#' The time of a work runs from its first citation in the corpus, not from its
#' first citation ever: the curves are conditional on the first citation the
#' corpus shows, and the observations given (the data and `span`) decide a
#' work's cohort. Any cohort can hold a work that was cited before: one cited
#' in 1998 and 2002 is in cohort 1998 with the whole data and in cohort 2002
#' when `span` starts in 2000. The first cohort holds most of them, every work
#' cited both before the data and in its first year. Milojevic and colleagues
#' used earlier years to find the true first appearances: read the early
#' cohorts with care, or start the data earlier than the years studied.
#'
#' @inheritParams reference_turnover
#' @param buffer The last years of the data in which a last citation is not
#'   taken as an end: one whole number, 0 or more. Default 3.
#' @param min_citations The fewest citing papers a work needs to be followed:
#'   one whole number, 1 or more. Default 1: every cited work. Works below it
#'   still count in `works` and `percent_once`.
#' @param conf_level The confidence level of the limits, above 0 and below 1.
#'   Default 0.95.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with two tables. `plot(x)` draws the
#'   share still cited of each cohort.
#'
#'   `get_results(x, "cohorts")`, one row per cohort (first citing year):
#'   `cohort`; `works`, the works first cited that year; `percent_once`, the
#'   percentage of them cited in one year only; `followed`, those with
#'   `min_citations` citing papers or more; `ended` and `still_cited`, the
#'   followed works that have left and that have not; `percent_ended`, `ended`
#'   as a percentage of `followed` (`NA` when the cohort has no curve: no exit
#'   can be seen yet, or no work of it is followed); `median_years`,
#'   `median_lower` and `median_upper`, in years.
#'
#'   `get_results(x, "survival")`, one row per cohort and year since the first
#'   citation, for the years in which an exit can be seen (no rows when there
#'   are none): `cohort`, `years`, `at_risk`, `exits`, `survival` (`S(t)`, a
#'   share from 0 to 1), `lower` and `upper` (its limits).
#'
#'   Raises `scientometrics_bad_input` for a bad argument, when `data` has no
#'   column of references or of years, when a year is infinite or not a whole
#'   number, when no paper has a reference, or when no reference names a
#'   cited work. `plot(x)` raises it when no cohort has a curve.
#'
#' @references
#' Greenwood, M. (1926). *The natural duration of cancer* (Reports on Public
#' Health and Medical Subjects No. 33). His Majesty's Stationery Office.
#'
#' Kaplan, E. L., & Meier, P. (1958). Nonparametric estimation from
#' incomplete observations. *Journal of the American Statistical
#' Association*, 53(282), 457-481. \doi{10.1080/01621459.1958.10501452}
#'
#' Milojevic, S., Radicchi, F., & Walsh, J. P. (2018). Changing demographics
#' of scientific careers: The rise of the temporary workforce. *Proceedings of
#' the National Academy of Sciences*, 115(50), 12616-12623.
#' \doi{10.1073/pnas.1800478115}
#'
#' @seealso [reference_turnover()] for the year-to-year classes,
#'   [reference_trajectories()], [authorship_survival()] for the same estimate of
#'   authors.
#'
#' @examples
#' papers <- data.frame(
#'   references = c(
#'     "Lee A., T1, J, 1, pp. 1-9, (2001)",
#'     "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'     "Kim J., T2, J, 2, pp. 3-4, (2005)",
#'     "Park S., T3, J, 3, pp. 5-6, (2008)"
#'   ),
#'   year = c(2010, 2011, 2012, 2020)
#' )
#' # Lee (cohort 2010) leaves after 2 years; Kim (cohort 2011) after 2 years.
#' lasting <- reference_survival(papers)
#' get_results(lasting, "cohorts")
#' get_results(lasting, "survival")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_survival <- function(data, buffer = 3, min_citations = 1, conf_level = 0.95, identity = c("work", "text"),
                               sep = ";", span = NULL, cited = NULL) {
  given_identity <- !missing(identity)
  identity <- .rf_identity(identity)
  .bb_whole(buffer, "buffer", least = 0)
  .bb_whole(min_citations, "min_citations")
  # Any level strictly between 0 and 1: .ay_survival() takes the normal quantile from the upper tail, which stays
  # finite for a level as close to 1 as a double can be.
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_survival", given_identity)
  # The end of observation: the last year in which a paper of the data has a reference, named or not. A last year
  # whose papers cite only references that name no work is still a year observed.
  end <- max(long$citing_year)
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  life <- .rf_lives(long)
  few <- life$citations < min_citations
  if (any(few)) {
    message(sprintf("reference_survival: %s of %s works cited by fewer than %s papers are not followed",
                    format(sum(few), big.mark = ","), format(nrow(life), big.mark = ","), format(min_citations)))
  }
  life$followed <- !few
  life$ended <- life$last <= end - buffer
  life$time <- ifelse(life$ended, life$last - life$first + 1, end - life$first)
  by_cohort <- split(life, life$first)
  parts <- lapply(by_cohort, \(members) .rf_cohort(members, end - buffer - members$first[1L] + 1, conf_level))
  cohorts <- do.call(rbind, lapply(parts, `[[`, "row"))
  survival <- do.call(rbind, lapply(parts, `[[`, "curve"))
  rownames(survival) <- NULL
  message(if (buffer == 0) {
    "reference_survival: every last citation is an end (buffer = 0)"
  } else {
    sprintf("reference_survival: a last citation in %s or later is not an end (buffer = %s)", format(end - buffer + 1),
            format(buffer))
  })
  .bb_result(cohorts, "reference_cohorts", "references",
             sprintf("Cohorts of cited works by first citing year, %s to %s", format(min(cohorts$cohort)),
                     format(max(cohorts$cohort))),
             list(tables = list(survival = survival)))
}

# The life of each cited work in the corpus: `first` and `last` citing year, `citations` (citing papers) and
# `years_cited` (distinct citing years). One row per work, in the order of first appearance.
.rf_lives <- function(long) {
  code <- match(long$work, unique(long$work))
  data.frame(first = as.vector(tapply(long$citing_year, code, min)),
             last = as.vector(tapply(long$citing_year, code, max)),
             citations = tabulate(code),
             years_cited = as.vector(tapply(long$citing_year, code, \(y) length(unique(y)))))
}

# One cohort of works (rows of .rf_lives() with `followed`, `ended`, `time`): its row of x$cohorts and its
# curve over the `seen` years in which an exit can be seen. A cohort with no such year, or nothing followed,
# has no curve: a table with no rows, so that every result has the same columns.
.rf_cohort <- function(members, seen, conf_level) {
  cohort <- members$first[1L]
  kept <- members[members$followed, , drop = FALSE]
  curve <- if (seen >= 1 && nrow(kept) > 0L) {
    .ay_survival(kept$time, kept$ended, seen, conf_level)
  } else {
    data.frame(years = numeric(), at_risk = numeric(), exits = numeric(), survival = numeric(), lower = numeric(),
               upper = numeric())
  }
  row <- data.frame(cohort = cohort, works = nrow(members), percent_once = 100 * mean(members$years_cited == 1L),
                    followed = nrow(kept), ended = sum(kept$ended), still_cited = sum(!kept$ended),
                    percent_ended = if (nrow(curve) > 0L) 100 * mean(kept$ended) else NA_real_,
                    median_years = .rf_first_half(curve$years, curve$survival),
                    median_lower = .rf_first_half(curve$years, curve$lower),
                    median_upper = .rf_first_half(curve$years, curve$upper))
  list(row = row, curve = data.frame(cohort = rep(cohort, nrow(curve)), curve))
}

# The first year at which a curve reaches one half, NA when it does not: the first crossing, with a tolerance of
# rounding (a product such as 9/10 x 5/9 is one half, though in floating point it can come out just above).
# survival's quantile.survfit() takes the middle of a flat stretch at exactly one half instead.
.rf_first_half <- function(years, values) {
  reached <- !is.na(values) & values <= 0.5 + sqrt(.Machine$double.eps)
  if (any(reached)) years[which(reached)[1L]] else NA_real_
}

# The beauty coefficient and the awakening time of Ke, Ferrara, Radicchi and Flammini (2015), from the
# citations c of a work in the years t = 0, 1, ..., T after its year.
.rf_beauty <- function(c) {
  t_m <- which.max(c) - 1L
  if (t_m == 0L) return(c(beauty = 0, awakening = 0))
  t <- 0:t_m
  c0 <- c[1L]
  cm <- c[t_m + 1L]
  line <- (cm - c0) / t_m * t + c0
  beauty <- sum((line - c[t + 1L]) / pmax(1, c[t + 1L]))
  distance <- abs((cm - c0) * t - t_m * c[t + 1L] + t_m * c0) / sqrt((cm - c0)^2 + t_m^2)
  c(beauty = beauty, awakening = t[which.max(distance)])
}

# The codes of one work in the citing years from its year on (Thor and colleagues, 2018): `observed` its
# citing papers in each of those years, `column` the citations of all works of its cited year in each year,
# `total` all citations of the works of its cited year. Expected = row total x column total / total, as in a
# contingency table; z = (observed - expected) / sqrt(expected) is "+" above 1, "-" below -1, "0" otherwise.
# A year in which no work of its cited year is cited has no expected count and no code (as bibliometrix).
# Returns the codes and, for each coded year, whether the work was cited in it.
.rf_codes <- function(observed, column, total) {
  expected <- sum(observed) * column / total
  coded <- expected > 0
  z <- (observed[coded] - expected[coded]) / sqrt(expected[coded])
  list(codes = ifelse(z > 1, "+", ifelse(z < -1, "-", "0")), cited = observed[coded] > 0)
}

# The four sequence types of CRExplorer (Thor and colleagues, 2018, Table 5) from a work's codes and whether it
# was cited in each coded year. Thor and colleagues give no least length; "more than two years" for a constant
# performer and "more than six" for a life cycle are those of bibliometrix.
.rf_types <- function(codes, cited) {
  n <- length(codes)
  first3 <- utils::head(codes, 3L)
  after3 <- utils::tail(codes, max(0L, n - 3L))
  after4 <- utils::tail(codes, max(0L, n - 4L))
  types <- c(
    sleeping_beauty = sum(first3 == "-") >= 2L && any(after3 == "+"),
    constant_performer = n > 2L && mean(cited) > 0.8 && mean(codes != "-") > 0.8,
    hot_paper = sum(first3 == "+") >= 2L,
    life_cycle = n > 6L && sum(utils::head(codes, 4L) != "+") >= 2L && sum(after4 == "+") >= 2L &&
      all(utils::tail(codes, 3L) != "+"))
  if (any(types)) paste(names(types)[types], collapse = " + ") else "none"
}

#' Follow the yearly citations of the most cited works and type their paths
#'
#' @description
#' `reference_trajectories()` follows the works the corpus cites most, year by
#' year: how often each is cited, when it peaks, whether it was recognised
#' late (the beauty coefficient of sleeping beauties) and the type of its
#' trajectory. It answers which works rose early, which slept before they
#' were taken up, and which keep being cited.
#'
#' @details
#' A work's citations in a year, \eqn{c_t}, are the papers of the corpus citing
#' it that year, `t` years after the work's year (`t = 0` is the year it was
#' published). A citation by a paper published before the work (an "in press"
#' reference or an error) is left out, with a message.
#'
#' * `peak_year`, `peak_citations` and `years_to_peak`: the year of most
#'   citations (the first such year on a tie), how many, and `t` then.
#' * `beauty` is the beauty coefficient of Ke, Ferrara, Radicchi and Flammini
#'   (2015),
#'   \deqn{B = \sum_{t=0}^{t_m} \frac{(c_{t_m} - c_0) t / t_m + c_0 - c_t}{\max(1, c_t)},}
#'   where \eqn{t_m} is the year of the peak: the distance of the citations
#'   below the straight line from the work's year to its peak, each year
#'   weighted by \eqn{1 / \max(1, c_t)}. B is 0 for a work that peaks in its
#'   first year or grows along the line, negative for one that rises early and
#'   levels off, and larger the longer a work slept. `awakening_year` is the
#'   year farthest from the line by perpendicular distance, above or below it
#'   (Ke and colleagues' awakening time \eqn{t_a}, as a year; the first such
#'   year on a tie, and the work's own year when it peaks then). B needs the
#'   citations from the work's year: for a work published before the first
#'   year of the corpus they are not seen, and `beauty` and `awakening_year`
#'   are `NA`. A peak in the last years may be cut off by the end of the data.
#' * `sequence` and `type` follow the sequence analysis of CRExplorer (Thor,
#'   Bornmann, Marx and Mutz, 2018). The works of one cited year and the
#'   citing years form a contingency table; the expected count of a work in a
#'   year is its row total times the year's column total over the table's
#'   total, and \eqn{z = (o - e) / \sqrt{e}} is coded `+` when above 1, `-`
#'   when below -1, `0` otherwise, over the citing years of the corpus from
#'   the work's year on. A year in which no work of that cited year is cited
#'   has no code. The types (Thor and colleagues, Table 5): a *sleeping
#'   beauty* is `-` in two of the first three coded years and `+` at least
#'   once after; a *constant performer* is cited in more than 80% of the coded
#'   years and is not `-` in more than 80% of them (and has more than two); a
#'   *hot paper* is `+` in two of the first three; a *life cycle* is not `+`
#'   in two of the first four, `+` in at least two of the later years and not
#'   `+` in the last three (and has more than six). A work can have several
#'   types, or `"none"`. Only works with `min_citations` citing papers or more
#'   are typed; the table of their cited year counts every work of that year.
#'   A work alone in its cited year has nothing to be compared with and is
#'   not typed.
#'
#'   The sequence is that of the coded years only, one after the other: a year
#'   in which no work of the cited year is cited is dropped, not kept as a
#'   gap, so "the first three years" are the first three coded years and the
#'   80% of a constant performer is of the coded years. For a work published
#'   before the first year of the corpus the sequence starts with the corpus,
#'   not with the work's year, so its "first years" are not the first years of
#'   its life. A hot paper needs two `+` among its first three codes, so two
#'   codes can make one. The least lengths (more than two codes for a constant
#'   performer, more than six for a life cycle) are those of bibliometrix, not
#'   of Thor and colleagues. These are choices of this package: read the type
#'   of an old or rarely coded work with care.
#'
#' @inheritParams reference_turnover
#' @param n How many works to return, the most cited first: a whole number of 1
#'   or more, or `Inf` or `"all"` for every one. Default 20.
#' @param min_citations The fewest citing papers a work needs to be typed: one
#'   whole number, 1 or more. Default 10. Works below it are still listed when
#'   they are among the `n` most cited, with `sequence` and `type` `NA`.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with two tables. `plot(x)` draws the
#'   citations of each work by year, one panel each.
#'
#'   `get_results(x, "trajectories")`, one row per work, most cited first
#'   (ties by key): `reference` (the most frequent text of the work),
#'   `cited_year` (its year), `citations` (citing papers, from its year on),
#'   `first_cited`, `last_cited`, `peak_year`, `peak_citations`,
#'   `years_to_peak`, `beauty` (B), `awakening_year`, `sequence` (the codes,
#'   one per coded year, `NA` when not typed), `type` (`NA` when not typed)
#'   and `work` (the key of the work, see [reference_extract()]).
#'
#'   `get_results(x, "counts")`, one row per work and citing year in which it
#'   is cited: `work`, `citing_year`, `citations`.
#'
#'   Raises `scientometrics_bad_input` for a bad argument, when `data` has no
#'   column of references or of years, when a year is infinite or not a whole
#'   number, when no paper has a reference, or when no reference names a work
#'   with a year at or before its citing paper's.
#'
#' @references
#' Ke, Q., Ferrara, E., Radicchi, F., & Flammini, A. (2015). Defining and
#' identifying Sleeping Beauties in science. *Proceedings of the National
#' Academy of Sciences*, 112(24), 7426-7431. \doi{10.1073/pnas.1424329112}
#'
#' Thor, A., Bornmann, L., Marx, W., & Mutz, R. (2018). Identifying single
#' influential publications in a research field: New analysis opportunities
#' of the CRExplorer. *Scientometrics*, 116(1), 591-608.
#' \doi{10.1007/s11192-018-2733-7}
#'
#' @seealso [reference_bursts()] for the years of sudden attention,
#'   [reference_years()], [reference_ranking()], [reference_extract()].
#'
#' @examples
#' cites <- c(rep("Lee A., T1, J, 1, pp. 1-9, (2002)", 6),
#'            rep("Kim J., T2, J, 2, pp. 3-4, (2002)", 6))
#' papers <- data.frame(references = cites,
#'                      year = c(2002, 2010, 2011, 2011, 2012, 2012,
#'                               2006, 2006, 2007, 2007, 2008, 2009))
#' # Lee is cited once in 2002, then sleeps until 2010: beauty 11, awakening
#' # in 2009. Kim rises from 2006 and fades: beauty 3.
#' paths <- reference_trajectories(papers, min_citations = 2)
#' get_results(paths, "trajectories")
#' get_results(paths, "counts")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_trajectories <- function(data, n = 20, min_citations = 10, identity = c("work", "text"), sep = ";", span = NULL,
                                   cited = NULL) {
  given_identity <- !missing(identity)
  identity <- .rf_identity(identity)
  n <- .bb_n(n)
  .bb_whole(min_citations, "min_citations")
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_trajectories", given_identity)
  # The years of the corpus whose papers have references: the years in which a work can be seen cited.
  corpus_years <- sort(unique(long$citing_year))
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  dated <- !is.na(long$cited_year)
  early <- dated & long$citing_year < long$cited_year
  if (any(early)) {
    message(sprintf("reference_trajectories: %s citations by papers older than the work they cite are left out",
                    format(sum(early), big.mark = ",")))
  }
  long <- long[dated & !early, , drop = FALSE]
  if (nrow(long) == 0L) .bad_input("no reference has a year at or before the year of the paper that cites it")
  counted <- .rf_by_year(long)
  totals <- tapply(counted$papers, counted$work, sum)
  leaders <- .bb_head(names(totals)[order(-totals, names(totals), method = "radix")], n)
  # The year of a work is the year its references give most often.
  work_year <- .rf_mode_of(long$work, long$cited_year, leaders)
  # The margins of each cited year's table: the citations of all its works in each citing year. A work alone in
  # its cited year has nothing to be compared with (its expected counts are its own): it is not typed.
  columns <- .rf_pairs_count(long$cited_year, long$citing_year)
  peers <- table(unique(long[c("work", "cited_year")])$cited_year)
  texts <- .rf_mode_of(long$work, long$reference, leaders)
  rows <- lapply(leaders, \(work) {
    own <- counted[counted$work == work, , drop = FALSE]
    start <- work_year[[work]]
    years <- seq(start, max(corpus_years))
    c_t <- rep(0, length(years))
    c_t[match(own$citing_year, years)] <- own$papers
    measured <- if (start >= min(corpus_years)) .rf_beauty(c_t) else c(beauty = NA_real_, awakening = NA_real_)
    typed <- totals[[work]] >= min_citations && peers[[as.character(start)]] > 1L
    coded <- if (typed) {
      seen <- corpus_years[corpus_years >= start]
      cohort <- columns[columns$a == start, , drop = FALSE]
      column <- cohort$n[match(seen, cohort$b)]
      column[is.na(column)] <- 0
      .rf_codes(c_t[match(seen, years)], column, sum(cohort$n))
    }
    data.frame(reference = texts[[work]], cited_year = start, citations = sum(own$papers),
               first_cited = min(own$citing_year), last_cited = max(own$citing_year),
               peak_year = years[which.max(c_t)], peak_citations = max(c_t), years_to_peak = which.max(c_t) - 1L,
               beauty = measured[["beauty"]], awakening_year = start + measured[["awakening"]],
               sequence = if (typed) paste(coded$codes, collapse = "") else NA_character_,
               type = if (typed) .rf_types(coded$codes, coded$cited) else NA_character_, work = work,
               stringsAsFactors = FALSE)
  })
  table <- do.call(rbind, rows)
  unseen <- sum(table$cited_year < min(corpus_years))
  if (unseen > 0L) {
    message(sprintf("reference_trajectories: %d of the %d works are older than the corpus (first year %s): their beauty is NA",
                    unseen, nrow(table), format(min(corpus_years))))
  }
  counts <- counted[counted$work %in% leaders, , drop = FALSE]
  names(counts)[names(counts) == "papers"] <- "citations"
  counts <- counts[order(match(counts$work, leaders), counts$citing_year), , drop = FALSE]
  rownames(counts) <- NULL
  .bb_result(table, "reference_trajectories", "references",
             sprintf("Trajectories of the %d most cited works", nrow(table)), list(tables = list(counts = counts)),
             ranking = TRUE)
}

#' Measure how concentrated the citations to cited works are, year by year
#'
#' @description
#' `reference_concentration()` measures, for each citing year, how unequally
#' the citations made that year are spread over the works they cite: the Gini
#' coefficient, the Herfindahl index and its effective number of works, the
#' share held by the most cited works, and how few works hold half of the
#' citations. It answers whether a field cites a narrow canon or a broad
#' literature, and whether that canon narrows over time.
#'
#' @details
#' A citation is a paper of the year citing a work (a work cited twice in one
#' paper counts once). For the \eqn{n} works cited in year \eqn{t}, with
#' \eqn{c_i} citations each, \eqn{C = \sum_i c_i} and shares
#' \eqn{s_i = c_i / C}:
#'
#' * `gini` \eqn{= \sum_i \sum_j |c_i - c_j| / (2 n^2 \bar{c})} (Gini, 1912),
#'   computed from the counts in increasing order as
#'   \eqn{\sum_i (2i - n - 1) c_{(i)} / (n C)}. 0 when every work has the same
#'   count; at most \eqn{(n - 1)/n}. No small-sample correction.
#' * `hhi` \eqn{= \sum_i s_i^2} (Herfindahl, 1950; Hirschman, 1964), from
#'   \eqn{1/n} (even) to 1 (one work): the chance that two citations drawn
#'   independently, with replacement, go to the same work.
#' * `effective_entries` \eqn{= 1 / \mathrm{hhi}}: the number of equally cited
#'   works with the same HHI (Laakso and Taagepera, 1979).
#' * `top_<x>_percent_share`: percent of the citations held by the
#'   \eqn{\lceil x n / 100 \rceil} most cited works (at least one), one column
#'   for each value of `share` (Chu and Evans, 2021, report the top 0.1% and
#'   1%). A product \eqn{x n / 100} that is a whole number up to rounding is
#'   that number (the top 7% of 100 works is 7 works, though 0.07 x 100 is
#'   7.000000000000001 in floating point). Ties at the cut-off do not change
#'   the share.
#' * `entries_for_half`: the fewest works holding half of the citations;
#'   `percent_entries_for_half` as a percent of \eqn{n}.
#'
#' These are the measures of [keyword_concentration()], year by year. Works never
#' cited in the year are not seen, so the shares are among cited works only
#' (Chu and Evans measure all papers of a field, cited or not); as most works
#' are cited once a year, the Gini of cited works is small. A work written two
#' ways is two works and distorts the distribution, in no one direction:
#' splitting counts (2, 2) into (2, 1, 1) raises the Gini from 0 to 1/6 and
#' lowers the HHI from 1/2 to 3/8. Clean the references first
#' ([reference_clean()]).
#'
#' A year whose references name no work (each is a year alone) has no row.
#'
#' @inheritParams reference_turnover
#' @param share The shares of the most cited works to report, as proportions
#'   above 0 and up to 1. Default `c(0.001, 0.01, 0.1)`: the top 0.1%, 1% and
#'   10%. They are sorted and each is one column; values whose percents are equal
#'   to 15 significant digits are one column.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top` for `share`. Any other
#'   argument is refused.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with one table, `get_results(x,
#'   "concentration")`, one row per citing year with a named work:
#'   * `year`: the citing year;
#'   * `works`: the distinct works cited that year (\eqn{n});
#'   * `citations`: the citations made to them (\eqn{C});
#'   * `gini`, `hhi`, `effective_entries`: as in *Details*;
#'   * `top_<x>_percent_share`: one column per value of `share`, in increasing
#'     order, named by its percent to 15 significant digits whatever
#'     `options(digits)` is (`top_0.1_percent_share`, `top_1_percent_share`,
#'     ...);
#'   * `entries_for_half`, `percent_entries_for_half`.
#'
#'   Raises `scientometrics_bad_input` for a bad argument (`share` must be
#'   proportions above 0 and up to 1), when `data` has no column of
#'   references or of years, when a year is infinite or not a whole number,
#'   when no paper has a reference, or when no reference names a work.
#'
#' @references
#' Chu, J. S. G., & Evans, J. A. (2021). Slowed canonical progress in large
#' fields of science. *Proceedings of the National Academy of Sciences*,
#' 118(41), e2021636118. \doi{10.1073/pnas.2021636118}
#'
#' Gini, C. (1912). *Variabilita e mutabilita*. Tipografia di Paolo Cuppini.
#'
#' Herfindahl, O. C. (1950). *Concentration in the steel industry* (Doctoral
#' dissertation). Columbia University.
#'
#' Hirschman, A. O. (1964). The paternity of an index. *American Economic
#' Review*, 54(5), 761.
#'
#' Laakso, M., & Taagepera, R. (1979). "Effective" number of parties: A
#' measure with application to West Europe. *Comparative Political Studies*,
#' 12(1), 3-27. \doi{10.1177/001041407901200101}
#'
#' @seealso [keyword_concentration()] for the same measures of any count,
#'   [reference_turnover()], [reference_extract()].
#'
#' @examples
#' papers <- data.frame(
#'   references = c(
#'     "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'     "Lee A., T1, J, 1, pp. 1-9, (2001)",
#'     "Lee A., T1, J, 1, pp. 1-9, (2001)"
#'   ),
#'   year = c(2010, 2010, 2011)
#' )
#' # 2010: Lee cited twice, Kim once: Gini 1/6, HHI 5/9, top work 2/3 of the
#' # citations.
#' concentrated <- reference_concentration(papers, share = 0.5)
#' get_results(concentrated, "concentration")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_concentration <- function(data, share = c(0.001, 0.01, 0.1), identity = c("work", "text"), sep = ";",
                                    span = NULL, cited = NULL, ...) {
  share <- .earlier_arguments(list(...), c(top = "share"), if (!missing(share)) "share")$now$share %||% share
  given_identity <- !missing(identity)
  identity <- .rf_identity(identity)
  .bb_check_share(share)
  # One column per share, in increasing order: a share asked twice is one column, and so are two shares whose
  # percents are the same to 15 significant digits (they would have the same column name).
  top <- sort(unique(share))
  top <- top[!duplicated(names(.bb_concentration(1, top)))[seq_along(top) + 5L]]
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_concentration", given_identity)
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  counted <- .rf_by_year(long)
  years <- sort(unique(counted$citing_year))
  measures <- vapply(split(counted$papers, factor(counted$citing_year, levels = years)), .bb_concentration,
                     numeric(length(top) + 7L), top = top)
  table <- data.frame(year = years, t(measures), check.names = FALSE, row.names = NULL)
  names(table)[names(table) == "entries"] <- "works"
  names(table)[names(table) == "papers"] <- "citations"
  .bb_result(table, "reference_concentration", "references",
             sprintf("Concentration of citations to cited works, %s to %s", format(min(years)), format(max(years))))
}

# The bursts of Kleinberg's two-state model for every work at once. `r` and `d` are matrices of works x
# years: the papers citing the work and all citing papers in each year. Returns a matrix of states (0, 1),
# the gain of the burst state over the base state in each year, and for each work whether it has a burst state.
# Kleinberg (2003, section 4) defines the burst state only when its rate p1 = s p0 is at most 1: a work cited
# so often that s p0 > 1 has no burst state (it is never in a burst; its gain is -Inf). p1 = 1 is allowed: a
# year in which some paper does not cite the work then cannot be in the burst state (its cost is Inf).
.rf_burst_states <- function(r, d, s, gamma) {
  p0 <- rowSums(r) / rowSums(d)
  allowed <- p0 * s <= 1
  # A work without a burst state gets p0 in its place, so that no log of a number above 1 is taken; its costs
  # in the burst state are then set to Inf.
  p1 <- ifelse(allowed, p0 * s, p0)
  # 0 log 0 is 0: a work cited by every paper of every year has p0 = 1, and a year without papers has d = 0.
  times_log <- \(n, value) ifelse(n == 0, 0, n * value)
  cost <- \(p) -(lchoose(d, r) + times_log(r, log(p)) + times_log(d - r, log1p(-p)))
  cost0 <- cost(p0)
  cost1 <- cost(p1)
  cost1[!allowed, ] <- Inf
  years <- ncol(r)
  up <- gamma * log(years)
  # The minimum cost of ending each year in each state, year after year, for all works at once (a dynamic
  # programme: each year needs the year before), and the state each came from: `from0` TRUE when the base
  # state of year t is best reached from the burst state, `from1` TRUE when the burst state stays one.
  # On a tie the state stays as it was. Before the first year every work is in the base state at no cost, so
  # `forward[[t + 1]]` is year t.
  start <- list(best0 = 0, best1 = Inf)
  forward <- Reduce(\(before, t) list(
    best0 = cost0[, t] + pmin(before$best0, before$best1),
    best1 = cost1[, t] + pmin(before$best1, before$best0 + up),
    from0 = before$best1 < before$best0,
    from1 = before$best1 <= before$best0 + up),
    seq_len(years), start, accumulate = TRUE)
  # Back from the last year: each year's state is where the next year's came from.
  end <- forward[[years + 1L]]$best1 < forward[[years + 1L]]$best0
  back <- Reduce(\(t, after) ifelse(after, forward[[t + 2L]]$from1, forward[[t + 2L]]$from0),
                 seq_len(years - 1L), end, right = TRUE, accumulate = TRUE)
  states <- matrix(as.numeric(unlist(back, use.names = FALSE)), nrow(r), years)
  list(states = states, gain = cost0 - cost1, allowed = allowed)
}

# The runs of 1 in each row of a matrix of states: one row per run, `row`, its `first` and `last` column,
# sorted by row and then by column.
.rf_runs <- function(states) {
  padded <- cbind(0, states, 0)
  after <- padded[, -1L, drop = FALSE]
  before <- padded[, -ncol(padded), drop = FALSE]
  # Column k of `after` is year k: a run starts where year k is 1 and year k - 1 is 0, and ends at k - 1 where
  # year k - 1 is 1 and year k is 0.
  starts <- which(after == 1 & before == 0, arr.ind = TRUE)
  ends <- which(before == 1 & after == 0, arr.ind = TRUE)
  starts <- starts[order(starts[, 1L], starts[, 2L]), , drop = FALSE]
  ends <- ends[order(ends[, 1L], ends[, 2L]), , drop = FALSE]
  data.frame(row = unname(starts[, 1L]), first = unname(starts[, 2L]), last = unname(ends[, 2L]) - 1L)
}

#' Find the bursts of citation to cited works
#'
#' @description
#' `reference_bursts()` finds the years in which a cited work is cited much
#' more than its usual rate: its bursts, by the two-state model of Kleinberg
#' (2003). It answers which works drew sudden attention, when, for how long
#' and how strongly. CiteSpace (Chen, 2006) applies Kleinberg's burst
#' detection to bibliometric data; this is an implementation of Kleinberg's
#' model, not of CiteSpace.
#'
#' @details
#' For each work cited by at least `min_citations` papers, \eqn{r_t} is the
#' number of papers of year `t` citing it and \eqn{d_t} the number of papers of
#' year `t` with references, over every year from the first to the last
#' citing year of the corpus (\eqn{n} years). This is Kleinberg's batched
#' model with two states. In the base state a paper cites the work at its
#' overall rate \eqn{p_0 = \sum r_t / \sum d_t}; in the burst state at
#' \eqn{p_1 = s p_0}. As Kleinberg defines it, the burst state exists only
#' when \eqn{s p_0 \le 1}: a work cited by so many papers that
#' \eqn{s p_0 > 1} has no burst state and no burst (a message counts such
#' works). At \eqn{p_1 = 1}, a year in which some paper does not cite the work
#' cannot be in the burst state. The cost of year `t` in state `i` is
#' \deqn{\sigma_i(t) = -\ln\left[\binom{d_t}{r_t} p_i^{r_t} (1 - p_i)^{d_t - r_t}\right],}
#' entering the burst state costs \eqn{\gamma \ln n}, leaving it is free, and
#' every work starts in the base state. The sequence of states of least total
#' cost is found exactly by dynamic programming (the Viterbi algorithm). A
#' burst is a run of years in the burst state; its `weight` is
#' \eqn{\sum (\sigma_0(t) - \sigma_1(t))} over those years, which is never
#' below \eqn{\gamma \ln n}.
#'
#' `s` and `gamma` are choices: 2 and 1 are Kleinberg's usual values. The
#' choices of this implementation are its own: the trials of a year are its
#' papers with references (named or not), every calendar year from the first
#' to the last citing year is a batch (a year without papers is an empty
#' one), and `s` and `gamma` are as given. CiteSpace's own choices, defaults
#' and output were not compared, and parity with it is not claimed. The base
#' rate is the work's rate over all the years, including those before it was
#' published, so a work that is cited only after some year is in a burst for
#' much of the time after it. A corpus in which no work bursts gives a table
#' with no rows, and a message.
#'
#' @inheritParams reference_turnover
#' @param n How many bursts to return, the strongest first: a whole number of 1
#'   or more, or `Inf` or `"all"` for every one. Default 20.
#' @param s How many times the base rate the burst state is: one finite
#'   number above 1. Default 2.
#' @param gamma The cost of entering a burst, in units of \eqn{\ln n}: one
#'   finite positive number. Default 1. A larger `gamma` makes entering a
#'   burst costlier, so that no more bursts are found.
#' @param min_citations The fewest citing papers a work needs to be searched
#'   for bursts: one whole number, 1 or more. Default 10.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with one table, `get_results(x,
#'   "bursts")`, one row per burst, by decreasing weight (ties by work and
#'   start): `reference` (the most frequent text of the work), `cited_year`
#'   (the year the references give most often), `start` and `end` (the first
#'   and last citing year of the burst), `years` (its length), `citations`
#'   (its citing papers in those years), `weight` (in natural-log units) and
#'   `work` (the key of the work, see [reference_extract()]). `plot(x)` draws
#'   each burst as a bar over the years of the corpus.
#'
#'   Raises `scientometrics_bad_input` for a bad argument, when `data` has no
#'   column of references or of years, when a year is infinite or not a whole
#'   number, when no paper has a reference, when no reference names a cited
#'   work, or when no work has `min_citations` citing papers.
#'
#' @references
#' Chen, C. (2006). CiteSpace II: Detecting and visualizing emerging trends
#' and transient patterns in scientific literature. *Journal of the American
#' Society for Information Science and Technology*, 57(3), 359-377.
#' \doi{10.1002/asi.20317}
#'
#' Kleinberg, J. (2003). Bursty and hierarchical structure in streams. *Data
#' Mining and Knowledge Discovery*, 7(4), 373-397.
#' \doi{10.1023/A:1024940629314}
#'
#' @seealso [reference_trajectories()] for the yearly citations of the most
#'   cited works, [reference_extract()].
#'
#' @examples
#' # Ten papers a year; one of them cites Lee (2001), except in 2010 and 2011,
#' # when eight do. Every paper cites Own (2000), which has no burst state.
#' lee <- rep(c(1, 1, 1, 1, 8, 8, 1, 1, 1), each = 10) >= rep(1:10, times = 9)
#' cites <- ifelse(
#'   lee,
#'   "Own A., T0, J, 1, pp. 1-2, (2000); Lee A., T1, J, 1, pp. 1-9, (2001)",
#'   "Own A., T0, J, 1, pp. 1-2, (2000)"
#' )
#' papers <- data.frame(references = cites, year = rep(2006:2014, each = 10))
#' bursts <- reference_bursts(papers, min_citations = 5)
#' get_results(bursts, "bursts")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_bursts <- function(data, n = 20, s = 2, gamma = 1, min_citations = 10, identity = c("work", "text"),
                             sep = ";", span = NULL, cited = NULL) {
  given_identity <- !missing(identity)
  identity <- .rf_identity(identity)
  n <- .bb_n(n)
  .bb_whole(min_citations, "min_citations")
  if (!(is.numeric(s) && length(s) == 1L && is.finite(s) && s > 1)) .bad_input("`s` must be one number above 1")
  if (!(is.numeric(gamma) && length(gamma) == 1L && is.finite(gamma) && gamma > 0)) {
    .bad_input("`gamma` must be one positive number")
  }
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_bursts", given_identity)
  years <- seq(min(long$citing_year), max(long$citing_year))
  # The papers with references in each year: every paper counts, also one whose references name no work.
  d_year <- tabulate(match(long$citing_year[!duplicated(long$paper)], years), nbins = length(years))
  long <- .rf_named(long)
  counted <- .rf_by_year(long)
  totals <- tapply(counted$papers, counted$work, sum)
  works <- names(totals)[totals >= min_citations]
  if (length(works) == 0L) .bad_input(sprintf("no work is cited by %s papers or more", format(min_citations)))
  counted <- counted[counted$work %in% works, , drop = FALSE]
  r <- matrix(0, length(works), length(years))
  r[cbind(match(counted$work, works), match(counted$citing_year, years))] <- counted$papers
  d <- matrix(d_year, length(works), length(years), byrow = TRUE)
  found <- .rf_burst_states(r, d, s, gamma)
  runs <- .rf_runs(found$states)
  span_of <- \(i) seq(runs$first[i], runs$last[i])
  weight <- vapply(seq_len(nrow(runs)), \(i) sum(found$gain[runs$row[i], span_of(i)]), numeric(1))
  in_burst <- vapply(seq_len(nrow(runs)), \(i) sum(r[runs$row[i], span_of(i)]), numeric(1))
  work_of <- works[runs$row]
  # A corpus in which no work bursts gives the same columns with no rows.
  texts <- if (length(work_of) > 0L) unname(.rf_mode_of(long$work, long$reference, work_of)[work_of]) else character()
  cited <- if (length(work_of) > 0L) unname(.rf_mode_of(long$work, long$cited_year, work_of)[work_of]) else numeric()
  table <- data.frame(reference = texts, cited_year = as.numeric(cited),
                      start = years[runs$first], end = years[runs$last], years = runs$last - runs$first + 1,
                      citations = in_burst, weight = weight, work = work_of, stringsAsFactors = FALSE)
  table <- table[order(-table$weight, table$work, table$start, method = "radix"), , drop = FALSE]
  rownames(table) <- NULL
  message(sprintf("reference_bursts: %s bursts in %s of %s works cited %s times or more (s = %s, gamma = %s)%s",
                  format(nrow(table), big.mark = ","), format(length(unique(table$work)), big.mark = ","),
                  format(length(works), big.mark = ","), format(min_citations), format(s), format(gamma),
                  if (any(!found$allowed)) {
                    sprintf("; %s works are cited so often that s times their rate is above 1: they have no burst state",
                            format(sum(!found$allowed), big.mark = ","))
                  } else ""))
  .bb_result(.bb_head(table, n), "reference_bursts", "references",
             sprintf("Bursts of citation, %s to %s", format(min(years)), format(max(years))),
             list(first_year = min(years), last_year = max(years)), ranking = TRUE)
}

#' Find the cited years a field keeps citing, period by period (multi-RPYS)
#'
#' @description
#' `reference_periods()` draws the spectrogram of [reference_years()]
#' for each period of citing years and ranks the cited years within each
#' period. It answers which historical roots a field keeps citing ("sticky")
#' and which it cites only for a while ("transient"): the multi-RPYS of
#' Comins and Leydesdorff (2017).
#'
#' @details
#' The citing years of the papers with a reference are cut into periods of
#' `width` years from the first of them; the last period ends with the data
#' and may be shorter. The periods are cut before any reference is left out,
#' so `cited_span` and references without a year never move a period: a
#' period none of whose references is kept has counts of 0 over its cited
#' years (and no row when it has none, below). A period in which no paper has
#' a reference is not a row.
#'
#' A reference without a year, one outside `cited_span`, and one to a year
#' after the end of its period (in press) are left out, the last with a
#' message. In each period the kept references are counted by cited year
#' \eqn{y} (\eqn{n_y}), every year from the first cited year kept in the
#' corpus to the period's last citing year or the last cited year kept in the
#' corpus, whichever is earlier (a period that ends before the first cited
#' year kept has no cited year, so no row, and a message names it), and each
#' count is compared with the median of the five years around it, as in the
#' reference publication year spectroscopy (RPYS) of Marx, Bornmann, Barth
#' and Leydesdorff (2014):
#' \deqn{\mathrm{deviation}_y = n_y - \mathrm{median}(n_{y-2}, n_{y-1}, n_y, n_{y+1}, n_{y+2}).}
#' At the two ends of a period of five cited years or more the median follows
#' Tukey's end rule, as `stats::runmed(endrule = "median")` and
#' `bibliometrix::rpys()` do; a period of fewer than five cited years takes
#' the median of the years of its window that exist (at an end, the year and
#' the two after or before it, when the series has three years). The ends are
#' a choice: Marx and colleagues give no rule for them. Every reference counts
#' once in its citing paper (a work written twice in one paper counts once).
#'
#' Within each period the deviations are rank-transformed, the largest taking
#' the highest rank (`rank`, from 1 to the number of cited years of the
#' period, ties averaged). The rank is of the signed deviation, so a year far
#' below its median ranks lowest: Marx and colleagues use signed count
#' deviations, while Comins and Leydesdorff speak of "absolute deviation",
#' which may mean the deviation in counts (not in percent) rather than its
#' size. A cited year is a `peak` of a period when its deviation is above 0
#' and among the `n` largest of the period (ties at the cut-off included);
#' `n`, the positive sign and the handling of ties are choices of this
#' package, since Comins and Leydesdorff's "highly referenced" has no number.
#'
#' A cited year is `sticky` when it is a peak in at least three periods whose
#' span, from the start of the first to the end of the last, is at least ten
#' citing years: the numbers by which Comins and Leydesdorff label "sticky
#' knowledge claims". The flag is a screen of cited years that recur as
#' peaks, not a finding: the span counts the periods between the peaks
#' whether or not they are peaks too, a short last period counts as a whole
#' period, and the flag does not say which works make a year peak (they can
#' differ from period to period). Read the works of a sticky year
#' ([reference_years()]) before calling it a lasting root; `FALSE` means only
#' that the record of peaks is too short, not that the year was transient (the
#' trajectories of single papers of Baumgartner and Leydesdorff, 2014, answer
#' that).
#'
#' @inheritParams reference_turnover
#' @param width The citing years in each period: one whole number, 1 or more.
#'   Default 5.
#' @param n How many of the largest deviations of a period are its peaks: a
#'   whole number of 1 or more, or `Inf` or `"all"` for every positive deviation.
#'   Default 10. It defines the peaks, not the rows returned: the table has one
#'   row per cited year and period.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top` for `n`. Any other argument
#'   is refused.
#' @param cited_span The first and last cited years kept, such as
#'   `c(1850, 2000)`, both included; `NULL` (default) keeps all.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with two tables. `plot(x)` draws the
#'   ranks as a heatmap of period by cited year, with a point on each peak.
#'
#'   `get_results(x, "periods")`, one row per period and cited year: `period`
#'   (its first and last citing year, such as "1990-1994"; one year alone for
#'   a period of one year), `cited_year`, `references` (\eqn{n_y}), `median`
#'   (of the five years around), `deviation`, `rank` and `peak` (`TRUE` or
#'   `FALSE`).
#'
#'   `get_results(x, "peaks")`, one row per cited year that is a peak of at
#'   least one period: `cited_year`, `periods` (in how many), `first_period`
#'   and `last_period`, `years_spanned` (citing years from the start of the
#'   first to the end of the last) and `sticky`.
#'
#'   Raises `scientometrics_bad_input` for a bad argument, when `data` has no
#'   column of references or of years, when a year is infinite or not a whole
#'   number, when no paper has a reference, when no reference has a year in
#'   `cited_span`, or when every such reference is to a year after the end of
#'   its period.
#'
#' @references
#' Baumgartner, S. E., & Leydesdorff, L. (2014). Group-based trajectory
#' modeling (GBTM) of citations in scholarly literature: Dynamic qualities of
#' "transient" and "sticky knowledge claims". *Journal of the Association for
#' Information Science and Technology*, 65(4), 797-811.
#' \doi{10.1002/asi.23009}
#'
#' Comins, J. A., & Leydesdorff, L. (2017). Identification of long-term
#' concept-symbols among citations: Do common intellectual histories structure
#' citation behavior? *Journal of the Association for Information Science and
#' Technology*, 68(5), 1224-1233. \doi{10.1002/asi.23769}
#'
#' Marx, W., Bornmann, L., Barth, A., & Leydesdorff, L. (2014). Detecting the
#' historical roots of research fields by reference publication year
#' spectroscopy (RPYS). *Journal of the Association for Information Science
#' and Technology*, 65(4), 751-764. \doi{10.1002/asi.23089}
#'
#' @seealso [reference_years()] for the spectrogram of the whole corpus,
#'   [reference_trajectories()], [reference_extract()].
#'
#' @examples
#' old <- "Pavlov I., Conditioned reflexes, (1927)"
#' papers <- data.frame(
#'   year = rep(c(1990, 1995, 2000, 2005), each = 2),
#'   references = paste(old, sprintf("Lee A., T%d, J, 1, pp. 1-9, (%d)", 1:8,
#'                                   rep(c(1985, 1990, 1995, 2000), each = 2)),
#'                      sep = "; ")
#' )
#' # Pavlov (1927) peaks in all four periods, 1990 to 2005: a sticky year.
#' roots <- reference_periods(papers, width = 5, n = 1)
#' get_results(roots, "peaks")
#' periods <- get_results(roots, "periods")
#' subset(periods, peak)
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_periods <- function(data, width = 5, n = 10, cited_span = NULL, identity = c("work", "text"),
                                      sep = ";", span = NULL, cited = NULL, ...) {
  n <- .earlier_arguments(list(...), c(top = "n"), if (!missing(n)) "n")$now$n %||% n
  given_identity <- !missing(identity)
  identity <- .rf_identity(identity)
  .bb_whole(width, "width")
  if (!is.finite(width)) .bad_input("`width` must be a number of years, such as 5")
  top <- .bb_n(n)
  if (!is.null(cited_span) && !(is.numeric(cited_span) && length(cited_span) == 2L && !anyNA(cited_span) &&
                                cited_span[1L] <= cited_span[2L])) {
    .bad_input("`cited_span` must be two years, the first and the last, such as c(1850, 2000)")
  }
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_years_by_period", given_identity)
  # The periods are cut from the citing years of every paper with a reference, before any reference is left out:
  # leaving out references (without a year, outside `cited_span`, after their period) never moves or drops a
  # period. A period with no paper that has a reference has nothing to show and is not a row.
  first <- min(long$citing_year)
  last <- max(long$citing_year)
  long$start <- first + width * ((long$citing_year - first) %/% width)
  starts <- sort(unique(long$start))
  long <- long[!is.na(long$cited_year), , drop = FALSE]
  if (!is.null(cited_span)) long <- long[long$cited_year >= cited_span[1L] & long$cited_year <= cited_span[2L], , drop = FALSE]
  if (nrow(long) == 0L) .bad_input("no reference has a year that can be read in the cited span")
  # A reference to a year after its period's last year (in press) has no place in that period's spectrogram: it
  # is left out of the counts and of the cited years.
  ends_of <- pmin(long$start + width - 1, last)
  ahead <- long$cited_year > ends_of
  if (any(ahead)) {
    message(sprintf("reference_years_by_period: %s references to a year after the end of their period are left out",
                    format(sum(ahead), big.mark = ",")))
    long <- long[!ahead, , drop = FALSE]
    if (nrow(long) == 0L) .bad_input("no reference has a year at or before the end of its citing period")
  }
  lowest <- min(long$cited_year)
  highest <- max(long$cited_year)
  # A period that ends before the first cited year kept has no cited year on its axis: it gets no row (and is
  # named in a message), not an invented cell of 0.
  ends <- pmin(starts + width - 1, last)
  no_axis <- starts[ends < lowest]
  if (length(no_axis) > 0L) {
    message(sprintf("reference_years_by_period: %s: the period ends before the first cited year kept (%s): it has no row",
                    paste(.rf_period_label(no_axis, pmin(no_axis + width - 1, last)), collapse = ", "), format(lowest)))
  }
  periods <- do.call(rbind, lapply(setdiff(starts, no_axis), \(start) {
    end <- min(start + width - 1, last)
    years <- seq(lowest, min(end, highest))
    counts <- tabulate(match(long$cited_year[long$start == start], years), nbins = length(years))
    medians <- .ct_medians(counts, "centered")
    deviation <- counts - medians
    largest <- rank(-deviation, ties.method = "min")
    data.frame(period = .rf_period_label(start, end), start = start, end = end,
               cited_year = years, references = counts, median = medians, deviation = deviation,
               rank = rank(deviation, ties.method = "average"), peak = deviation > 0 & largest <= top,
               stringsAsFactors = FALSE)
  }))
  peaks <- .rf_sticky(periods[periods$peak, , drop = FALSE])
  periods$start <- NULL
  periods$end <- NULL
  rownames(periods) <- NULL
  message(sprintf("reference_years_by_period: %d periods of %d years; %d cited years are peaks of a period, %d sticky",
                  length(starts) - length(no_axis), width, nrow(peaks), sum(peaks$sticky)))
  .bb_result(periods, "reference_years_by_period", "references",
             sprintf("Multi-RPYS: %d periods of %d citing years", length(starts) - length(no_axis), width),
             list(tables = list(peaks = peaks)))
}

# The label of a period of citing years: "1990-1994", or "2025" for a period of one year.
.rf_period_label <- function(start, end) ifelse(end > start, sprintf("%d-%d", start, end), sprintf("%d", start))

# The cited years that peak in some period (rows of the periods table with `start` and `end`), one row each:
# in how many periods, the first and the last, the citing years they span, and whether that is sticky
# (three periods or more over ten years or more, Comins and Leydesdorff, 2017).
.rf_sticky <- function(peaked) {
  if (nrow(peaked) == 0L) {
    return(data.frame(cited_year = numeric(), periods = integer(), first_period = character(),
                      last_period = character(), years_spanned = numeric(), sticky = logical()))
  }
  peaks <- do.call(rbind, lapply(split(peaked, peaked$cited_year), \(one) {
    spanned <- max(one$end) - min(one$start) + 1
    data.frame(cited_year = one$cited_year[1L], periods = nrow(one), first_period = one$period[which.min(one$start)],
               last_period = one$period[which.max(one$start)], years_spanned = spanned,
               sticky = nrow(one) >= 3L && spanned >= 10, stringsAsFactors = FALSE)
  }))
  rownames(peaks) <- NULL
  peaks
}

# ---- figures ----------------------------------------------------------------------

.bb_plot_reference_ages <- function(table, about) {
  long <- rbind(data.frame(x = table$year, series = "Median age", value = table$median_age, panel = "Age (years)"),
                data.frame(x = table$year, series = "Mean age", value = table$mean_age, panel = "Age (years)"),
                data.frame(x = table$year, series = "Price index", value = table$price_index, panel = "% of references"),
                data.frame(x = table$year, series = "Old references", value = table$percent_old, panel = "% of references"))
  .ay_lines(long, NULL) + ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_y")
}

.bb_plot_reference_turnover <- function(table, about) {
  classes <- c(Newcomers = "percent_newcomers", Transients = "percent_transients", Terminators = "percent_terminators",
               Continuants = "percent_continuants")
  .ay_lines(.ay_series(table, "year", classes), "% of the works cited in the year")
}

.bb_plot_reference_cohorts <- function(table, about) {
  if (nrow(about$tables$survival) == 0L) {
    .bad_input("no cohort is old enough for an end to be seen (see `buffer`): there is no curve to plot")
  }
  .bb_plot_cohorts(table, about) + ggplot2::labs(x = "Years since the first citation", y = "% of the cohort still cited")
}

.bb_plot_reference_trajectories <- function(table, about) {
  counts <- about$tables$counts
  # The counts are in the order of the works of the table; the keys are matched by that order, since the
  # names of the table may have been rewritten for display.
  order_of <- match(counts$work, unique(counts$work))
  # A figure of fewer works than the result holds (`plot(x, n = )`) keeps the first rows of the table: the
  # counts of the works beyond them are left out, so that as many panels are drawn as works were asked for.
  counts <- counts[order_of <= nrow(table), , drop = FALSE]
  order_of <- order_of[order_of <= nrow(table)]
  label <- make.unique(.bb_short(table$reference, 40L), sep = " #")
  counts$name <- factor(label[order_of], levels = label)
  ggplot2::ggplot(counts, ggplot2::aes(x = .data$citing_year, y = .data$citations)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.8) +
    ggplot2::facet_wrap(ggplot2::vars(.data$name), scales = "free_y", labeller = ggplot2::label_wrap_gen(width = 30)) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(3L)) +
    ggplot2::labs(x = "Citing year", y = "Citing papers") +
    .bb_theme()
}

.bb_plot_reference_concentration <- function(table, about) {
  shares <- grep("^top_.*_percent_share$", names(table), value = TRUE)
  long <- do.call(rbind, lapply(shares, \(column) {
    data.frame(x = table$year, series = sprintf("Top %s%%", sub("^top_(.*)_percent_share$", "\\1", column)),
               value = table[[column]])
  }))
  .ay_lines(long, "% of the citations of the year")
}

# Each burst a bar over its years, the works in the order of the table, the span of the corpus in light grey.
.bb_plot_reference_bursts <- function(table, about) {
  label <- make.unique(.bb_short(table$reference, 50L), sep = " #")
  table$name <- factor(label, levels = rev(label))
  ggplot2::ggplot(table) +
    ggplot2::geom_segment(ggplot2::aes(x = about$first_year, xend = about$last_year, y = .data$name, yend = .data$name),
                          colour = "grey88", linewidth = .bb_lw(3)) +
    ggplot2::geom_segment(ggplot2::aes(x = .data$start - 0.4, xend = .data$end + 0.4, y = .data$name, yend = .data$name),
                          colour = .bb_palette[4L], linewidth = .bb_lw(3)) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::labs(x = "Citing year", y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
}

# The rank of each cited year within each period, as tiles; no numbers inside.
.bb_plot_reference_years_by_period <- function(table, about) {
  table$period <- factor(table$period, levels = rev(unique(table$period)))
  ggplot2::ggplot(table, ggplot2::aes(.data$cited_year, .data$period, fill = .data$rank / stats::ave(.data$rank, .data$period, FUN = max))) +
    ggplot2::geom_tile() +
    # The peaks of each period, marked so they do not rest on colour alone.
    ggplot2::geom_point(data = table[table$peak, , drop = FALSE], ggplot2::aes(.data$cited_year, .data$period),
                        inherit.aes = FALSE, shape = 16, size = 1.6, colour = "black") +
    ggplot2::scale_fill_gradient(low = "white", high = "#4A6FE3", name = "Rank in period", breaks = c(0, 1),
                                 labels = c("low", "high"), limits = c(0, 1)) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(8L)) +
    ggplot2::labs(x = "Cited year", y = "Citing period") +
    .bb_theme()
}

