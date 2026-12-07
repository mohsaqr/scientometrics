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

#' Extract the cited references of a bibliography
#'
#' @description
#' `reference_extract()` splits the reference lists of a bibliography into a
#' table with one row per citing paper and cited work, reads the publication
#' year of each cited work, and assigns an identity to each work. The
#' `reference_` functions of age, turnover, survival, trajectories,
#' concentration, bursts and periods accept the table in place of the papers,
#' so that a large corpus is read once.
#'
#' @section Reading of the references:
#' The references of a paper are separated at `sep`. With `sep = ";"`, a
#' fragment recognised as part of a neighbouring reference is joined to that
#' reference: the volume and pages of a Vancouver reference, the end of a title
#' that contains ";", and an author list separated by ";" (Scopus). Other
#' separators are applied as given. The fields depend on the format:
#' * Year: in brackets (Scopus, APA), after the first author (Web of Science) or
#'   before the volume (Vancouver).
#' * First page: "pp. 1-9" or "p. 5" (Scopus), "P55" (Web of Science), after
#'   volume and issue (APA), or after the colon (Vancouver, "2001;12(3):179-211").
#' * Volume: Web of Science only ("V33").
#' * DOI: any format that states one.
#'
#' @section Identification of cited works:
#' With `identity = "work"`, a work is identified by the family name of the
#' first author, the year and the first page, such as `LEE|2001|P1`. The
#' following rules complete the identification:
#' * Without a page, the first 40 letters and digits of the text after the
#'   authors replace the page.
#' * References with the same author, year and page in several volumes are
#'   separate works, one per volume.
#' * References that still share an identity and state different DOIs are
#'   separate works, one per DOI. A message reports the number of identities
#'   divided by DOI.
#' * A reference without a volume (or DOI), where several volumes (or DOIs)
#'   exist, retains the undivided identity.
#' * A reference without a readable family name or year is identified by the
#'   whole text.
#'
#' With `identity = "text"`, a work is identified by the letters and digits of
#' the whole reference, in capitals. Any other difference in spelling gives a
#' separate work.
#'
#' CRExplorer instead matches references by the similarity
#' of author and source, refined by volume, page and DOI.
#'
#' @section Assumptions:
#' * Two works of one first author and year with the same first page, in
#'   different journals, are one work when no DOI or volume separates them.
#' * Variants of a work without a page, such as a book, can be separate works.
#'   [reference_clean()] unifies the variants.
#' * Volumes are compared before DOIs. References with one DOI and two volumes
#'   can be two works.
#' * A DOI alone, without author and year, is identified by its text.
#' * A reference without letters, apart from markers of pages, volumes and
#'   issues, such as "(2019)", identifies no work. The reference has `work`
#'   `NA`, is included in [reference_age()] and [reference_periods()], and is
#'   excluded from counts of works.
#' * A work repeated in one paper counts once.
#' * Papers without a year are excluded, with a message.
#' * Works are identified among the references extracted together. A later
#'   `span` on the table retains the identities of the whole table, which can
#'   differ from those of an extraction with the same `span`.
#' @param data A bibliography, one row per paper, with the cited references and
#'   the publication year: `references` and `year` ([data_read()]), or `CR` and
#'   `PY` (bibliometrix).
#' @param identity Identification of cited works: `"work"` (default), by first
#'   author, year and first page, or `"text"`, by the whole reference.
#' @param cores Number of parallel processes; a positive integer. Default 1. The
#'   result does not depend on `cores`.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers with a year.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param id Column of paper identifiers, such as `"id"`, with a unique, non-empty
#'   value for every row of `data`. Default `NULL`, no identifiers.
#'
#' @return A `scientometrics_result` with one table.
#'
#'   `get_results(x, "references")`, one row per citing paper and cited work:
#'   * `paper`: row of the citing paper in `data`, counted before `span` and
#'     after `drop`;
#'   * `id`: identifier of the citing paper, with `id`;
#'   * `reference`: text of the reference, the first spelling for a work repeated
#'     in one paper;
#'   * `citing_year`: publication year of the citing paper;
#'   * `cited_year`: publication year of the cited work, `NA` when unreadable;
#'   * `work`: identity of the cited work, `NA` for a reference that identifies
#'     no work.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; `data` without rows, or
#'   already a table of references; no column of references or years; an
#'   infinite or fractional year; no paper with a year and references; missing,
#'   blank or repeated values in `id`.
#' * Message: numbers of references, papers, works, references without a year
#'   and repeated references.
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
#' @export
reference_extract <- function(data, identity = c("work", "text"), cores = 1, sep = ";", span = NULL, id = NULL) {
  identity <- .rf_identity(identity)
  .bb_whole(cores, "cores")
  if (!is.finite(cores)) .bad_input("`cores` must be one whole number, 1 or more")
  if (.rf_is_table(data)) .bad_input("`data` is already a table of references; give the papers")
  long <- .rf_input(data, identity, sep, span, "reference_extract", FALSE, id, cores)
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

#' Measure the age of cited references
#'
#' @description
#' The age of a reference is the publication year of the citing paper minus the
#' publication year of the cited work. `reference_age()` estimates, for each
#' citing year, the mean and median age, the Price index and the
#' percentage of old references. For each citing paper,
#' the function gives the mean and the coefficient of variation of the ages.
#'
#' @section Estimator:
#' For the \eqn{n} dated references of a citing year, with ages
#' \eqn{a_1, \dots, a_n}{a_1, ..., a_n},
#' \deqn{\bar{a} = \frac{1}{n} \sum_i a_i, \qquad P = 100 \, \frac{n_r}{n},
#' \qquad O = 100 \, \frac{n_o}{n},}{mean age = sum(a_i) / n,   P = 100 n_r / n,
#'   O = 100 n_o / n,}
#' where \eqn{P} is the Price index (`price_index`), \eqn{O} the percentage of
#' old references (`percent_old`), \eqn{n_r} the number of ages of at most
#' `recent` years and \eqn{n_o} the number of ages of at least `old` years. The
#' median age is the citing half-life.
#'
#' With `recent = 5`, the Price index covers six publication years, the citing
#' year and the five years before. `recent = 4` covers five publication years.
#'
#' For each paper, the coefficient of variation (`cov_age`) is the sample
#' standard deviation of the ages divided by the mean age.
#'
#' @section Interpretation:
#' The Price index ranges from 0 to 100. High values indicate citation of
#' recent literature. The Price index is a function of the mean and of the
#' median age under exponential ageing; the index is counted
#' here without a model, and years with equal mean and median ages can differ
#' in the index. Values of different studies are comparable only for equal
#' `recent` and `window`.
#'
#' @section Assumptions:
#' * The measures are synchronous and uncorrected for the growth of the
#'   literature. Growth alone lowers the age of references.
#' * References are weighted equally. Papers with many references have more
#'   weight in the estimate of a year.
#' * References without a readable year have no age. Ages below 0, from works in
#'   press or misread years, and above `window` are excluded, with a message.
#' * A work repeated in one paper counts once. A reference with a year that
#'   identifies no work is included.
#' @param data A bibliography, one row per paper, with the cited references and
#'   the publication year (`references` and `year`, or `CR` and `PY`), or the
#'   table of [reference_extract()] or [reference_read()].
#' @param recent Maximum age of a recent reference, in years; a non-negative
#'   integer. Default 5.
#' @param old Minimum age of an old reference, in years; a positive integer.
#'   Default 10.
#' @param window Maximum age included, in years; a positive integer, or `Inf` for
#'   no limit. Default 100.
#' @param identity Identification of cited works: `"work"` (default), by first
#'   author, year and first page, or `"text"`, by the whole reference; see
#'   [reference_extract()]. A table of references retains the identification
#'   used to create the table, and a different value is an error.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers with a year.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param cited Cited references stored apart from the papers: a table of
#'   [reference_read()] or [reference_extract()] created with `id` and matched to
#'   the column `id` of `data`, which then contains no references. Default
#'   `NULL`.
#' @param id Column of paper identifiers, such as `"id"`, with a unique, non-empty
#'   value for every row of `data`; an error for a table of references. Default
#'   `NULL`, no identifiers.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or
#'   the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the mean and
#'   median age, the Price index and the percentage of old references by year.
#'
#'   `get_results(x, "ages")`, one row per citing year:
#'   * `year`: citing year;
#'   * `papers`: number of papers with references;
#'   * `references`: number of references, with or without a year;
#'   * `dated`: number of references with an age from 0 to `window`, the
#'     denominator \eqn{n};
#'   * `mean_age`, `median_age`: mean and median age in years;
#'   * `price_index`: percentage of dated references of at most `recent` years;
#'   * `percent_old`: percentage of dated references of at least `old` years.
#'
#'   The age measures are `NA` for a year without dated references.
#'
#'   `get_results(x, "papers")`, one row per citing paper with a dated reference:
#'   * `paper`, `id`: row of the paper in `data`, counted before `span` and after
#'     `drop`, and the identifier, when present;
#'   * `year`: publication year;
#'   * `references`: number of dated references;
#'   * `mean_age`: mean age;
#'   * `sd_age`: sample standard deviation, `NA` for one reference;
#'   * `cov_age`: coefficient of variation, `NA` for a mean age of 0 or one
#'     reference.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; an infinite or fractional year; no paper with a year and
#'   references; a table of references with a different `identity` or with `id`.
#' * Message: numbers of references read, and of ages outside 0 to `window`.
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

#' Measure the turnover of cited works
#'
#' @description
#' Turnover is the change in the set of cited works from one citing year to the
#' next. `reference_turnover()` classifies the works cited in each year as
#' newcomers, transients, terminators or continuants, and estimates retention, the overlap of adjacent years and the
#' stability of the ranking of the most cited works.
#'
#' The classes are adapted from the demography of authors.
#'
#' @section Classification:
#' A work cited in year \eqn{t} belongs to one class:
#' * **Newcomer**: first citation in \eqn{t}, with later citations.
#' * **Transient**: citations in \eqn{t} only.
#' * **Terminator**: earlier citations, and the last citation in \eqn{t}.
#' * **Continuant**: earlier and later citations.
#'
#' Earlier and later citations are those of the corpus, within `window` years
#' of \eqn{t} when `window` is given. The classes are mutually exclusive.
#'
#' @section Estimator:
#' For the set \eqn{R_t} of works cited in year \eqn{t},
#' \deqn{\mathrm{retention}_t = 100 \, \frac{|R_{t-1} \cap R_t|}{|R_{t-1}|},}{
#' retention_t = 100 |R_(t-1) and R_t| / |R_(t-1)|,}
#' \deqn{J_t = \frac{|R_{t-1} \cap R_t|}{|R_{t-1} \cup R_t|}.}{
#' J_t = |R_(t-1) and R_t| / |R_(t-1) or R_t|.}
#' Retention is the percentage of the works of the previous year cited again,
#' and \eqn{J_t} (`jaccard`) the Jaccard index of the two years. All cited works are included.
#'
#' The rank correlation (`top_rank_correlation`) is the Spearman correlation
#' between the numbers of citations in \eqn{t} and in \eqn{t + 1} of the `n`
#' works most cited in \eqn{t}. Works without a citation in \eqn{t + 1} have the
#' value 0, and ties receive the mean rank. Works tied at rank `n` are included
#' in the order of `work`, and a message names the years affected, because the
#' correlation can depend on the choice.
#'
#' @section Interpretation:
#' Retention ranges from 0 to 100 and the Jaccard index from 0 to 1, with 0 for
#' no common work and the maximum for complete retention or identical sets. The
#' rank correlation ranges from -1 to 1, with 1 for an unchanged ranking.
#'
#' @section Assumptions:
#' * The measures depend on the size of the citing literature. Larger years cite
#'   and retain more works.
#' * Citations before and after the corpus are unobserved. The classes are `NA`
#'   in the first and the last year, or in the first and last `window` years.
#'   Works first cited in recent years have had little time for a second
#'   citation.
#' * Only adjacent calendar years are compared.
#' * A work in two spellings counts as two works and inflates the number of
#'   transients. [reference_clean()] unifies the spellings.
#' * References that identify no work are excluded.
#' @inheritParams reference_age
#' @param window Number of years before and after \eqn{t} in which citations
#'   count as earlier and later; a positive integer. Default `NULL` (or `Inf`),
#'   all years.
#' @param n Number of most cited works in the rank correlation; an integer of at
#'   least 3, or `Inf` or `"all"` for all works. Default 50. The table has one
#'   row per year for every `n`.
#' @param ... The earlier name `top` of the argument `n`, accepted with a warning.
#'
#' @return A `scientometrics_result` with one table. `plot()` draws the
#'   percentages of the four classes by year.
#'
#'   `get_results(x, "turnover")`, one row per citing year with an identified work:
#'   * `year`: citing year;
#'   * `works`: number of works cited;
#'   * `newcomers`, `transients`, `terminators`, `continuants`: number of works in
#'     each class, with the sum `works`;
#'   * `percent_newcomers`, `percent_transients`, `percent_terminators`,
#'     `percent_continuants`: percentages of `works`;
#'   * `retention`: percentage of the works of the previous year cited again;
#'   * `jaccard`: Jaccard index with the previous year;
#'   * `top_rank_correlation`: Spearman correlation with the next year.
#'
#'   Classes are `NA` near the ends of the data. `retention` and `jaccard` are
#'   `NA` without identified works in the previous calendar year.
#'   `top_rank_correlation` is `NA` without identified works in the next calendar
#'   year, for fewer than three works, and for constant numbers of citations.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; an infinite or fractional year; no paper with a year and
#'   references; no reference that identifies a work.
#' * Warning `scientometrics_renamed`: an argument under its earlier name.
#' * Message: years with undefined measures, and years with ties at rank `n`.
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

#' Estimate the survival of cited works
#'
#' @description
#' Survival is the proportion of a cohort of works still cited a given number of
#' years after the first citation in the corpus. `reference_survival()` groups
#' the cited works by the year of the first citation and estimates the survival
#' of each cohort with the product-limit estimator.
#'
#' @section Estimator:
#' A work enters in the year of the first citation and exits in the year after
#' the last citation, with a duration of `last - first + 1` years. A work cited
#' in the last `buffer` years of the data is censored at the end of the data,
#' after `end - first` years, and counts as still cited. Survival after \eqn{t}
#' years is
#' \deqn{S(t) = \prod_{u \le t} \left(1 - \frac{e_u}{n_u}\right),}{S(t) =
#' product over u <= t of (1 - e_u / n_u),}
#' where \eqn{n_u} is the number of works at risk at \eqn{u} years (`at_risk`)
#' and \eqn{e_u} the number of exits at \eqn{u} years (`exits`).
#'
#' The median duration (`median_years`) is the first year with
#' \eqn{S(t) \le 0.5}{S(t) <= 0.5}. `quantile()` of the package survival instead
#' uses the midpoint of an interval in which \eqn{S(t)} equals 0.5.
#'
#' @section Inference:
#' The confidence limits use Greenwood's variance on the log scale,
#' the default of `survival::survfit()`:
#' \deqn{S(t) \exp\left(\pm z \sqrt{\sum_{u \le t} \frac{e_u}{n_u (n_u -
#' e_u)}}\right),}{S(t) exp(+/- z sqrt(sum over u <= t of e_u / (n_u (n_u -
#' e_u)))),}
#' where \eqn{z} is the normal quantile of `conf_level`. The upper limit is at
#' most 1. The limits of the median are the first years in which the lower and
#' the upper limit of \eqn{S(t)} reach 0.5.
#'
#' @section Interpretation:
#' \eqn{S(t)} is 1 when all works of a cohort are still cited after \eqn{t} years
#' and 0 when none is. The estimates describe use within the corpus. A work
#' without further citations in the corpus may be cited elsewhere.
#'
#' @section Assumptions:
#' * The event is the absence of later citations in the corpus. Exits are
#'   confirmed after `buffer` years without a citation. With `buffer = 0`, every last
#'   citation is an exit.
#' * The cohort depends on the years of the data. A work first cited before the
#'   data, or before `span`, belongs to the cohort of the first observed
#'   citation. The first cohort contains most of these works.
#' * A growing corpus cites more works each year, which raises survival.
#' * The end of the data is the last year with a paper with references.
#' * References that identify no work are excluded.
#' @inheritParams reference_turnover
#' @param buffer Number of final years in which a last citation is not an exit; a
#'   non-negative integer. Default 3.
#' @param min_citations Minimum number of citing papers of a work in the survival
#'   estimate; a positive integer. Default 1. Works below the minimum contribute
#'   to `works` and `percent_once` only.
#' @param conf_level Confidence level of the intervals, between 0 and 1. Default
#'   0.95.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the survival
#'   curve of each cohort.
#'
#'   `get_results(x, "cohorts")`, one row per cohort:
#'   * `cohort`: year of the first citation;
#'   * `works`: number of works;
#'   * `percent_once`: percentage of works cited in a single year;
#'   * `followed`: number of works with at least `min_citations` citing papers;
#'   * `ended`, `still_cited`: numbers of followed works with an exit and
#'     censored;
#'   * `percent_ended`: percentage of followed works with an exit, `NA` for a
#'     cohort without a curve;
#'   * `median_years`, `median_lower`, `median_upper`: median duration and
#'     confidence limits, `NA` when 0.5 is not reached.
#'
#'   `get_results(x, "survival")`, one row per cohort and year since the first
#'   citation:
#'   * `cohort`, `years`: cohort and number of years;
#'   * `at_risk`, `exits`: numbers of works at risk and of exits;
#'   * `survival`: \eqn{S(t)}, a proportion;
#'   * `lower`, `upper`: confidence limits, `NA` once \eqn{S(t) = 0}.
#'
#'   A curve covers the years in which exits are observable,
#'   `end - buffer - cohort + 1` at most, and ends when no work is at risk.
#'   Recent cohorts have no curve.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; an infinite or fractional year; no paper with a year and
#'   references; no reference that identifies a work; `plot()` of a result
#'   without a curve.
#' * Warning `scientometrics_no_figure`: `plot = TRUE` for a result without a
#'   curve.
#' * Message: first year in which a last citation is not an exit, and number of
#'   works below `min_citations`.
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

#' Classify the citation trajectories of cited works
#'
#' @description
#' The trajectory of a cited work is the number of citing papers per year.
#' `reference_trajectories()` describes the trajectories of the most cited works
#' with the year of the peak, the beauty coefficient of delayed recognition and the sequence
#' types.
#'
#' @section Estimator:
#' For \eqn{c_t} citing papers \eqn{t} years after publication and a peak at
#' \eqn{t_m}, the beauty coefficient is
#' \deqn{B = \sum_{t=0}^{t_m} \frac{\frac{c_{t_m} - c_0}{t_m} \, t + c_0 -
#' c_t}{\max(1, c_t)}.}{B = sum over t <= t_m of (l_t - c_t) / max(1, c_t),
#' l_t = c_0 + (c_tm - c_0) t / t_m.}
#' \eqn{B} is the distance of the yearly citations below the straight line from
#' publication to the peak, and 0 for a peak in the year of publication. The
#' first year with the maximum is the peak. The awakening year is the year with
#' the largest perpendicular distance from the line, above or below.
#'
#' @section Classification:
#' For the works of one publication year, the expected number of citations of a
#' work in a citing year is
#' \deqn{e = \frac{R \, K}{N},}{e = R K / N,}
#' where \eqn{R} is the number of citations of the work, \eqn{K} the number of
#' citations of all works of the publication year in the citing year, and
#' \eqn{N} the number of citations of all works of the publication year. With
#' \eqn{o} the observed number and
#' \eqn{z = (o - e) / \sqrt{e}}{z = (o - e) / sqrt(e)}, a year has the code `+`
#' for \eqn{z > 1}, `-` for \eqn{z < -1} and `0` otherwise. The types are:
#' * **Sleeping beauty**: `-` in at least two of the first three years, and `+` in
#'   at least one later year.
#' * **Constant performer**: cited in more than 80% of the years, and `0` or `+`
#'   in more than 80% of the years; at least three years.
#' * **Hot paper**: `+` in at least two of the first three years.
#' * **Life cycle**: `0` or `-` in at least two of the first four years, `+` in at
#'   least two later years, and no `+` in the last three years; at least seven
#'   years.
#'
#' A work can have several types, or `"none"`. The minimum numbers of years are
#' those of bibliometrix.
#'
#' @section Interpretation:
#' \eqn{B} is 0 for citations that grow along the line, negative for early
#' growth that levels off, and increases with the delay of recognition. The
#' types describe a work relative to other works of the same publication year
#' cited in the corpus.
#'
#' @section Assumptions:
#' * \eqn{B} requires the citations since publication and is `NA` for works
#'   published before the first year of the corpus. The sequence of such a work
#'   starts with the corpus.
#' * A peak in the last years may be truncated by the end of the data.
#' * The sequence contains the citing years of the corpus in which at least one
#'   work of the publication year is cited. Other years are omitted, and the
#'   first three years are the first three coded years.
#' * Works with fewer than `min_citations` citing papers, and works alone in a
#'   publication year, are not classified.
#' * Citations by papers published before the cited work are excluded, with a
#'   message. References without a year and references that identify no work are
#'   excluded.
#' @inheritParams reference_turnover
#' @param n Number of works, the most cited first; a positive integer, or `Inf` or
#'   `"all"` for all works. Default 20.
#' @param min_citations Minimum number of citing papers for a classification; a
#'   positive integer. Default 10.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the citing
#'   papers of each work by year, with one panel per work.
#'
#'   `get_results(x, "trajectories")`, one row per work, the most cited first:
#'   * `reference`: most frequent text of the reference;
#'   * `cited_year`: publication year;
#'   * `citations`: number of citing papers;
#'   * `first_cited`, `last_cited`: first and last citing year;
#'   * `peak_year`, `peak_citations`, `years_to_peak`: year of the peak, number of
#'     citing papers in that year, and years since publication;
#'   * `beauty`, `awakening_year`: beauty coefficient and awakening year, `NA` for
#'     works published before the corpus;
#'   * `sequence`: codes of the years, `NA` without a classification;
#'   * `type`: `"sleeping_beauty"`, `"constant_performer"`, `"hot_paper"` and
#'     `"life_cycle"`, joined by `" + "`, or `"none"`; `NA` without a
#'     classification;
#'   * `work`: identity of the work; see [reference_extract()].
#'
#'   `get_results(x, "counts")`, one row per work and year with a citation:
#'   * `work`, `citing_year`: work and citing year;
#'   * `citations`: number of citing papers.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; an infinite or fractional year; no paper with a year and
#'   references; no reference to an identified work with a year up to that of
#'   the citing paper.
#' * Message: numbers of citations excluded and of works published before the
#'   corpus.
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
#' # Lee is cited once in 2002 and again from 2010: beauty 11, awakening in
#' # 2009. Kim is cited from 2006 to 2009: beauty 3.
#' paths <- reference_trajectories(papers, min_citations = 2)
#' get_results(paths, "trajectories")
#' get_results(paths, "counts")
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

#' Measure the concentration of citations over cited works
#'
#' @description
#' Concentration is the inequality of the distribution of citations over the
#' cited works. `reference_concentration()` estimates, for each citing year, the
#' Gini coefficient, the Herfindahl-Hirschman index, the effective number of works and the share of the most cited works.
#'
#' @section Estimator:
#' For the \eqn{n} works cited in a year, with \eqn{c_i} citing papers in
#' ascending order and \eqn{C = \sum_i c_i}{C = sum(c_i)} citations in total,
#' \deqn{G = \frac{\sum_{i=1}^{n} (2i - n - 1) \, c_i}{n C}, \qquad \mathrm{HHI}
#' = \sum_i \left(\frac{c_i}{C}\right)^2.}{G = sum((2i - n - 1) c_i) / (n C),
#'   HHI = sum((c_i / C)^2).}
#' * `effective_entries` is \eqn{1 / \mathrm{HHI}}{1 / HHI}, the number of equally
#'   cited works with the same HHI.
#' * `top_<x>_percent_share` is the percentage of citations received by the
#'   \eqn{\lceil x n / 100 \rceil}{ceiling(x n / 100)} most cited works.
#' * `entries_for_half` is the smallest number of works with at least half of the
#'   citations.
#'
#' @section Interpretation:
#' \eqn{G} is 0 for equally cited works and at most \eqn{(n - 1) / n}, without
#' correction for small samples. The HHI ranges from \eqn{1 / n} for equally
#' cited works to 1 for a single work, and is the probability that two citations
#' sampled with replacement refer to the same work. Most works are cited once in
#' a year, and the Gini coefficient is therefore small.
#'
#' @section Assumptions:
#' * Only works cited in the year are included.
#' * A work in two spellings counts as two works. The effect has no fixed
#'   direction: the division of the counts (2, 2) into (2, 1, 1) raises the Gini
#'   coefficient from 0 to 1/6 and lowers the HHI from 1/2 to 3/8.
#'   [reference_clean()] unifies the spellings.
#' * A work repeated in one paper counts once. References that identify no work
#'   are excluded.
#' @inheritParams reference_turnover
#' @param share Proportions of most cited works for `top_<x>_percent_share`,
#'   above 0 and up to 1. Default `c(0.001, 0.01, 0.1)`, the top 0.1%, 1% and
#'   10%.
#' @param ... The earlier name `top` of the argument `share`, accepted with a
#'   warning.
#'
#' @return A `scientometrics_result` with one table. `plot()` draws the shares of
#'   the most cited works by year.
#'
#'   `get_results(x, "concentration")`, one row per citing year with an
#'   identified work:
#'   * `year`: citing year;
#'   * `works`: number of works cited, \eqn{n};
#'   * `citations`: number of citations, \eqn{C};
#'   * `gini`, `hhi`, `effective_entries`: Gini coefficient, HHI and effective
#'     number of works;
#'   * `top_<x>_percent_share`: percentage of citations of the most cited
#'     \eqn{x} percent of the works, one column per value of `share` in
#'     ascending order, such as `top_0.1_percent_share`;
#'   * `entries_for_half`, `percent_entries_for_half`: number of works with half
#'     of the citations, and percentage of \eqn{n}.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; an infinite or fractional year; no paper with a year and
#'   references; no reference that identifies a work.
#' * Warning `scientometrics_renamed`: an argument under its earlier name.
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

#' Detect citation bursts of cited works
#'
#' @description
#' A citation burst is a period in which a work is cited at a higher rate than
#' usual. `reference_bursts()` detects bursts with the two-state batched Kleinberg
#' model, applied to the papers of each citing year.
#'
#' CiteSpace also applies Kleinberg burst detection to
#' bibliometric data. The results of the two implementations have not been
#' compared.
#'
#' @section Estimator:
#' For a work cited by \eqn{r_t} of the \eqn{d_t} papers with references in year
#' \eqn{t}, the base rate is \eqn{p_0 = \sum_t r_t / \sum_t d_t}{p_0 = sum(r_t) /
#' sum(d_t)} and the burst rate \eqn{p_1 = s \, p_0}{p_1 = s p_0}. The cost of
#' year \eqn{t} in state \eqn{i} (0 base, 1 burst) is
#' \deqn{\sigma_i(t) = -\ln\left[\binom{d_t}{r_t} p_i^{r_t} (1 - p_i)^{d_t -
#' r_t}\right].}{sigma_i(t) = -ln[choose(d_t, r_t) p_i^r_t (1 - p_i)^(d_t -
#' r_t)].}
#' Entry into the burst state costs \eqn{\gamma \ln T}{gamma ln(T)} for \eqn{T}
#' years, and the return to the base state has no cost. Every work starts in the
#' base state. The sequence of states with the lowest total cost is determined
#' by dynamic programming. A burst is a run of consecutive years in the burst
#' state, with the weight
#' \deqn{\sum_t \left(\sigma_0(t) - \sigma_1(t)\right)}{sum(sigma_0(t) -
#' sigma_1(t))}
#' over the years of the burst.
#'
#' @section Interpretation:
#' The weight is the reduction in cost, in natural logarithms, of the burst
#' state relative to the base state, and is at least
#' \eqn{\gamma \ln T}{gamma ln(T)}. Larger weights indicate stronger bursts. The
#' weight is not a test of significance.
#'
#' @section Assumptions:
#' * The base rate is the rate over all years from the first to the last citing
#'   year, including the years before publication. The base rate of a
#'   work published during the period is therefore low, and the work can be in a
#'   burst for much of the time after publication.
#' * The burst state requires \eqn{s \, p_0 \le 1}{s p_0 <= 1}. More frequently
#'   cited works have no burst, and a message reports the number of these works.
#'   For \eqn{p_1 = 1}, a burst contains only years in which all papers cite the
#'   work.
#' * All papers with references are included in \eqn{d_t}. Calendar years without
#'   papers are included in \eqn{T}.
#' * The values 2 and 1 for `s` and `gamma` are the usual values of Kleinberg
#'   (2003). The bursts depend on both.
#' @inheritParams reference_turnover
#' @param n Number of bursts, the strongest first; a positive integer, or `Inf` or
#'   `"all"` for all bursts. Default 20.
#' @param s Ratio of the burst rate to the base rate; a number above 1. Default 2.
#' @param gamma Cost \eqn{\gamma}{gamma} of entry into the burst state, in units
#'   of \eqn{\ln T}{ln(T)}; a positive number. Default 1. Larger values give fewer
#'   or equally many bursts.
#' @param min_citations Minimum number of citing papers of a work; a positive
#'   integer. Default 10.
#'
#' @return A `scientometrics_result` with one table. `plot()` draws each burst as
#'   a bar over the years of the corpus.
#'
#'   `get_results(x, "bursts")`, one row per burst, in descending order of weight:
#'   * `reference`: most frequent text of the reference;
#'   * `cited_year`: most frequent publication year in the references;
#'   * `start`, `end`: first and last citing year of the burst;
#'   * `years`: number of years;
#'   * `citations`: number of citing papers during the burst;
#'   * `weight`: weight of the burst;
#'   * `work`: identity of the work; see [reference_extract()].
#'
#'   The table has no rows when no work has a burst.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; an infinite or fractional year; no paper with a year and
#'   references; no reference that identifies a work; no work with
#'   `min_citations` citing papers.
#' * Warning `scientometrics_no_figure`: `plot = TRUE` for a result without
#'   bursts.
#' * Message: numbers of bursts, of works analysed and of works without a burst
#'   state.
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

#' Detect persistent historical roots by citing period
#'
#' @description
#' Multi-RPYS applies reference publication year
#' spectroscopy to successive periods of citing years.
#' `reference_periods()` identifies the peaks of each period among the cited
#' years, and the cited years that are peaks in several periods, termed sticky.
#'
#' @section Estimator:
#' For \eqn{n_y} references of a period to works of year \eqn{y}, the deviation
#' from the five-year median is
#' \deqn{d_y = n_y - \mathrm{median}(n_{y-2}, n_{y-1}, n_y, n_{y+1},
#' n_{y+2}).}{d_y = n_y - median(n_(y-2), n_(y-1), n_y, n_(y+1), n_(y+2)).}
#' The first and last cited years of a period follow the end rule of Tukey
#' ([stats::runmed()] with `endrule = "median"`). With fewer than five cited
#' years, the median covers the available years of the window.
#'
#' The deviations of a period are ranked, with the highest rank for the largest
#' deviation and mean ranks for ties. The ranks refer to the signed deviation.
#'
#' @section Classification:
#' * **Peak**: a positive deviation among the `n` largest of the period, ties
#'   included.
#' * **Sticky**: a cited year that is a peak in at least three periods, with at
#'   least ten citing years from the start of the first to the end of the last
#'   of these periods.
#'
#' The number and sign of the deviations that define a peak are definitions of
#' this function.
#'
#' @section Interpretation:
#' A sticky year recurs as a peak of the knowledge base. The works behind the
#' peak can differ between periods; [reference_years()] lists the works of a
#' cited year. A year that is not sticky has too few peaks or too short a span,
#' which is no evidence of transience.
#'
#' @section Assumptions:
#' * Periods start at the first citing year with references. The last period may
#'   be shorter and counts as a full period in the classification.
#' * Periods without references are omitted, as are periods that end before the
#'   first cited year, with a message.
#' * Intermediate periods without a peak are included in `years_spanned`.
#' * References without a year, outside `cited_span`, or to a year after the end
#'   of the period are excluded.
#' * A work repeated in one paper counts once. A reference with a year that
#'   identifies no work is included.
#' @inheritParams reference_turnover
#' @param width Number of citing years per period; a positive integer. Default 5.
#' @param n Number of largest deviations of a period eligible as peaks; a positive
#'   integer, or `Inf` or `"all"` for all positive deviations. Default 10. The
#'   table `periods` contains all cited years for every `n`.
#' @param ... The earlier name `top` of the argument `n`, accepted with a warning.
#' @param cited_span First and last cited year included, such as
#'   `c(1850, 2000)`. Default `NULL`, all cited years.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the ranks as
#'   a heatmap of periods by cited years, with a point for each peak.
#'
#'   `get_results(x, "periods")`, one row per period and cited year:
#'   * `period`: first and last citing year, such as `"1990-1994"`;
#'   * `cited_year`: cited year;
#'   * `references`: number of references, \eqn{n_y};
#'   * `median`, `deviation`: five-year median and deviation \eqn{d_y};
#'   * `rank`: rank of the deviation, from 1 to the number of cited years;
#'   * `peak`: whether the cited year is a peak of the period.
#'
#'   `get_results(x, "peaks")`, one row per cited year with a peak:
#'   * `cited_year`: cited year;
#'   * `periods`: number of periods with a peak;
#'   * `first_period`, `last_period`: first and last of these periods;
#'   * `years_spanned`: citing years from the start of the first to the end of the
#'     last of these periods;
#'   * `sticky`: whether the cited year is sticky.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; an infinite or fractional year; no paper with a year and
#'   references; no reference with a year within `cited_span` and up to the end
#'   of the citing period.
#' * Warning `scientometrics_renamed`: an argument under its earlier name.
#' * Message: numbers of periods, peaks, sticky years and excluded references.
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
  long <- .rf_input(.rf_cited(data, cited), identity, sep, span, "reference_periods", given_identity)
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
    message(sprintf("reference_periods: %s references to a year after the end of their period are left out",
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
    message(sprintf("reference_periods: %s: the period ends before the first cited year kept (%s): it has no row",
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
  message(sprintf("reference_periods: %d periods of %d years; %d cited years are peaks of a period, %d sticky",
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
    ggplot2::facet_wrap(ggplot2::vars(.data$name), scales = "free_y", labeller = ggplot2::label_wrap_gen(width = 24L)) +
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

