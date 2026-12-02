# ---- percentile and class indicators of citation impact ------------------------------

# The classes of characteristic scores and scales, lowest first.
.pc_classes <- c("poorly", "fairly", "remarkably", "outstandingly")

# The tags of the columns `by` and `unit` may name.
.pc_tags <- c(year = "PY", type = "DT", journal = "SO")

# The share of each paper in the top `top` percent of its set, ties shared (Waltman & Schreiber 2013). Sorted
# from least to most cited, a set of `n` papers fills `n` places; a paper with `below` papers under it and `equal`
# papers level with it (itself included) shares places below + 1 to below + equal with its ties, and the top `top`
# percent is the last n * top / 100 places. Its share is the part of its places inside the top, over `equal`.
# Counting places, not fractions of the scale, keeps a cut that falls exactly between two places exact.
.pc_top_share <- function(below, equal, n, top) {
  cut <- n - n * top / 100
  pmax(0, below + equal - pmax(below, cut)) / equal
}

# The characteristic scores of a set (Glanzel & Schubert 1988): b1 the mean, b2 the mean of the papers at or
# above b1, b3 the mean of those at or above b2.
.pc_scores <- function(citations) {
  b1 <- mean(citations)
  b2 <- mean(citations[citations >= b1])
  b3 <- mean(citations[citations >= b2])
  c(b1 = b1, b2 = b2, b3 = b3)
}

# The class of each paper of one set, as a number from 1 (poorly) to 4 (outstandingly). A set whose papers all
# have one count (nobody cited, or a single paper) has no classes: each paper would sit at its own mean, which
# is b1 = b2 = b3, and so in the top class.
.pc_class_code <- function(citations) {
  if (length(unique(citations)) < 2L) return(rep(NA_real_, length(citations)))
  as.numeric(findInterval(citations, .pc_scores(citations)) + 1L)
}

# The percent of papers in each class, NA for a set without classes.
.pc_class_percent <- function(class) {
  if (all(is.na(class))) return(rep(NA_real_, length(.pc_classes)))
  100 * tabulate(match(class, .pc_classes), nbins = length(.pc_classes)) / length(class)
}

# One integer per row naming the group of its values across `columns` (a list of equal-length vectors): rows with
# the same value in every column share a code. Each column is coded on its own, a missing value being a level of its
# own (match() tells NA from the text "NA"), and the codes are combined pair by pair; integers joined by a space
# cannot run into each other, so two different combinations never share a code, whatever the labels hold.
.pc_group_codes <- function(columns) {
  n <- length(columns[[1L]])
  Reduce(\(code, column) {
    pair <- paste(code, match(column, unique(column)))
    match(pair, unique(pair))
  }, columns, rep(1L, n))
}

# A count argument: one whole number from `least` to `most`. The check is exact (`value == trunc(value)`, on purpose:
# a tolerance would let 1e8 + 0.5 pass), and `most` bounds the counts that size a loop or a matrix, so a huge value is
# refused by class rather than failing on allocation. Used by citation_percentiles(), team_impact() and
# gender_homophily().
.pc_count <- function(value, argument, least = 1, most = .Machine$integer.max) {
  ok <- is.numeric(value) && length(value) == 1L && !is.na(value) && is.finite(value) && value >= least &&
    value <= most && isTRUE(value == trunc(value))
  if (!ok) {
    .bad_input(sprintf("`%s` must be one whole number, %s or more%s", argument, format(least),
                       if (is.finite(most)) sprintf(" and at most %s", format(most, big.mark = ",")) else ""))
  }
  invisible(value)
}

# A label column as text, an empty or blank label counted as missing (as team_impact() does with a journal).
.pc_label <- function(values) {
  values <- as.character(values)
  values[!is.na(values) & !nzchar(trimws(values))] <- NA_character_
  values
}

# `unit` checked as match.arg() does it, but refused with the package's class.
.pc_unit <- function(unit) {
  choices <- c("journal", "year", "type")
  if (identical(unit, choices)) return(choices[1L])
  hit <- if (is.character(unit) && length(unit) == 1L && !is.na(unit)) pmatch(unit, choices) else NA_integer_
  if (is.na(hit)) .bad_input("`unit` must be one of \"journal\", \"year\" or \"type\"")
  choices[hit]
}

#' Place each paper among the papers of its year and type by its citations
#'
#' @description
#' `citation_percentiles()` places each paper among the papers of its
#' reference set (by default the same year and the same document type) by
#' its citations. For each paper it gives the percentile rank, the share in
#' the top 10% and the top 1%, and the class of characteristic scores and
#' scales. It then sums these up for a unit, such as a journal: the share of
#' its papers in the top 10% (PP(top 10%)) and in the top class. It answers
#' whether the papers of a journal, a year or a type are cited more or less
#' than the papers they are published beside.
#'
#' @details
#' Within a reference set of `n` papers, a paper with `below` papers cited
#' less and `equal` papers cited as much (itself included):
#'
#' * `percentile` = `100 (below + equal / 2) / n`. Sorted from least to most
#'   cited, the paper and its ties fill places `below + 1` to
#'   `below + equal`; its percentile is the mean of the Hazen percentiles
#'   `100 (i - 0.5) / n` of those places (Hazen, 1914; type 5 of Hyndman &
#'   Fan, 1996). Ties get one value, the mean percentile of every set is 50
#'   (exactly in real arithmetic, to rounding in floating point), and a
#'   higher value is a more cited paper. Leydesdorff et al. (2011) count only
#'   the papers cited less (`100 below / n`), so uncited papers sit at 0 and
#'   a set's mean is below 50; Bornmann, Leydesdorff and Mutz (2013) compare
#'   the two rules.
#' * `top_10`, `top_1`: the share of the paper in the top 10% or 1%, ties
#'   shared fractionally (Waltman & Schreiber, 2013): the part of its places
#'   that lies in the last `n x / 100` places of the set. The shares of a set
#'   therefore sum to 10% of its papers (exactly in real arithmetic), however
#'   many ties there are. With 90 papers uncited, 10 cited 10 times and 5
#'   cited 20 times, each paper cited 10 times counts 0.55 (their example).
#' * `class`: `"poorly"` below `b1`, `"fairly"` at or above `b1`,
#'   `"remarkably"` at or above `b2` and `"outstandingly"` at or above `b3`,
#'   where `b1` is the mean of the set, `b2` the mean of the papers at or
#'   above `b1` and `b3` the mean of those at or above `b2` (Glänzel &
#'   Schubert, 1988; Glänzel, Thijs & Debackere, 2014): each truncation keeps
#'   the papers at or above the last mean. The scores are not for comparing
#'   fields. A class can be empty in a set with spread: counts 0, 2 and 4
#'   give `b1 = 2`, `b2 = 3` and `b3 = 4`, so no paper is `"remarkably"`;
#'   counts 0 and 4 give `b2 = b3 = 4`, two thresholds that coincide. A set
#'   in which every paper has the same count (no paper cited, or a set of one
#'   paper) has no classes (`NA`): `b1 = b2 = b3` and every paper would be in
#'   the top class. Leaving such a set unclassed is the package's rule, not
#'   one of the sources.
#'
#' A unit's `pp_top_10` is the mean of its papers' `top_10` in percent: a
#' corpus-relative analogue of the PP(top 10%) of the Leiden Ranking
#' (Waltman et al., 2012). It shares the indicator's structure (the mean of
#' fractional top 10% shares) but not its data: the Leiden reference sets
#' are a field, a year and a document type over the whole Web of Science,
#' with author self-citations left out, letters weighted one quarter, and
#' full or fractional counting of institutions; here the sets are those of
#' `by` within the corpus, the counts are those of the data, and each paper
#' counts whole for its unit. A union of whole reference sets has 10 (and 1,
#' and a mean percentile of 50) in real arithmetic; for any other unit these
#' are a benchmark, not an expectation. A unit that is also in `by` is such
#' a union, so its values are fixed by construction, and a classed warning
#' says so. Since every set has one year, `unit = "year"` always gives these
#' values; only `percent_outstandingly` differs.
#'
#' The citations are those of the data (`cited_by_count`, counted to the
#' date of the export), so papers of one year have had the same time to be
#' cited; a set of one export is its own reference: a paper is placed among
#' the papers of the corpus, not of all science. Conference papers and
#' journal articles are cited at different rates, hence the default sets of
#' year and type. A year must be a whole number (an infinite or fractional
#' year is refused). A paper without a count or a year is left out and
#' counted in a message; counts are checked (zero or more, finite) on the
#' papers with a year. Papers without a type (or a journal, when `by` holds
#' it) form a set of their own in each year, and are counted; an empty or
#' blank type or journal counts as missing, and a missing value never merges
#' with a written one (a type written `"NA"` is a type). Journals whose names
#' differ only by capitals are one journal, shown in their most used
#' spelling, as [keyword_descriptives()] counts them.
#'
#' Which sets and units: the default `by` falls back to the year alone when
#' the data has no type, with a message; a `by` that names `"type"`
#' otherwise needs the column. Likewise the default `unit` falls back to the
#' year when the data has no journal, while `unit = "journal"` written out
#' needs the column. A journal column with no value gives a `units` table
#' without rows. `type` is a column of the `papers` table only when `by`
#' holds it.
#'
#' @inheritParams keyword_descriptives
#' @param by The columns that make a reference set: `"year"` and `"type"`
#'   (default; the year alone when the data has no `type`, with a message),
#'   optionally with `"journal"`. Must hold `"year"`; each name at most
#'   once.
#' @param unit The column whose values are summed up in the `units` table:
#'   `"journal"` (default; the year when the data has no journal, with a
#'   message), `"year"` or `"type"`. A unit that is also in `by` gives the
#'   expected values only (see Details) and warns.
#' @param id The column that identifies the papers, shown as `paper`.
#'   Default `NULL`: the column `id` when the data has one, else `SR` (a
#'   bibliometrix data frame), else the row number in `data` (as text; the
#'   number of the row before `span`, so it points back into `data`). The
#'   identifiers are read as text, and must be present and differ from paper
#'   to paper among the papers within `span` (papers without a count or a
#'   year included).
#' @param min_papers The fewest papers a unit needs to be in the `units`
#'   table, one whole number. Default 1 (every unit). A share of a few
#'   papers says little; the units left out are counted in a message. The
#'   Leiden Ranking 2011/2012 itself kept universities with many
#'   publications (the 500 largest), which is not a rule for venues of a
#'   topic corpus.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with three tables, each read with
#'   [get_results()]:
#'
#'   * `get_results(x, "papers")` (the main table): one row per paper with a
#'     count and a year, in the order of the data. `paper` (its identifier,
#'     see `id`), `year`, `type` (when `by` holds it), `journal` (`NA` when
#'     the data has none), `citations`, `set_size` (papers in its reference
#'     set), `percentile` (0 to 100, see Details), `top_10` and `top_1` (its
#'     share in the top 10% or 1% of its set, 0 to 1) and `class` (a factor
#'     of `"poorly"`, `"fairly"`, `"remarkably"`, `"outstandingly"`; `NA` in
#'     a set without classes).
#'   * `get_results(x, "sets")`: one row per reference set, sorted by the
#'     `by` columns in the order of `by`. The `by` columns, `papers`,
#'     `mean_citations`, the characteristic scores `b1`, `b2`, `b3`, and the
#'     percent of its papers in each class (`percent_poorly`,
#'     `percent_fairly`, `percent_remarkably`, `percent_outstandingly`; `NA`
#'     when the set has no classes).
#'   * `get_results(x, "units")`: one row per value of `unit` with at least
#'     `min_papers` papers, most papers first. The unit (a column named
#'     `journal`, `year` or `type`), `papers`, `mean_percentile`, `pp_top_10`
#'     and `pp_top_1` (percent of its papers in the top 10% or 1%, ties
#'     shared; expected 10 and 1) and `percent_outstandingly` (percent of its
#'     papers with a class that are `"outstandingly"`; `NA` when none has a
#'     class).
#'
#'   `plot(x)` draws `pp_top_10` of the 25 units with most papers against
#'   the expected 10%.
#'
#'   Raises `scientometrics_bad_input` for a bad `by`, `unit`, `id` or
#'   `min_papers`; when the data has no citation counts or years (or no
#'   column asked for by `by` or a written-out `unit`); when no paper has
#'   both; when a year is infinite or fractional; or when a count is negative
#'   or infinite. Warns with `scientometrics_units_are_sets` when `unit` is
#'   in `by`.
#'
#' @references
#' Bornmann, L., Leydesdorff, L., & Mutz, R. (2013). The use of percentiles
#' and percentile rank classes in the analysis of bibliometric data:
#' Opportunities and limits. *Journal of Informetrics*, 7(1), 158-165.
#' \doi{10.1016/j.joi.2012.10.001}
#'
#' Glänzel, W., & Schubert, A. (1988). Characteristic scores and scales in
#' assessing citation impact. *Journal of Information Science*, 14(2),
#' 123-127. \doi{10.1177/016555158801400208}
#'
#' Glänzel, W., Thijs, B., & Debackere, K. (2014). The application of
#' citation-based performance classes to the disciplinary and
#' multidisciplinary assessment in national comparison and institutional
#' research assessment. *Scientometrics*, 101(2), 939-952.
#' \doi{10.1007/s11192-014-1247-1}
#'
#' Hazen, A. (1914). Storage to be provided in impounding municipal water
#' supply. *Transactions of the American Society of Civil Engineers*, 77,
#' 1539-1640. \doi{10.1061/TACEAT.0002563}
#'
#' Hyndman, R. J., & Fan, Y. (1996). Sample quantiles in statistical
#' packages. *The American Statistician*, 50(4), 361-365.
#' \doi{10.1080/00031305.1996.10473566}
#'
#' Leydesdorff, L., Bornmann, L., Mutz, R., & Opthof, T. (2011). Turning the
#' tables on citation analysis one more time: Principles for comparing sets
#' of documents. *Journal of the American Society for Information Science
#' and Technology*, 62(7), 1370-1381. \doi{10.1002/asi.21534}
#'
#' Waltman, L., Calero-Medina, C., Kosten, J., Noyons, E. C. M., Tijssen,
#' R. J. W., van Eck, N. J., van Leeuwen, T. N., van Raan, A. F. J.,
#' Visser, M. S., & Wouters, P. (2012). The Leiden Ranking 2011/2012: Data
#' collection, indicators, and interpretation. *Journal of the American
#' Society for Information Science and Technology*, 63(12), 2419-2432.
#' \doi{10.1002/asi.22708}
#'
#' Waltman, L., & Schreiber, M. (2013). On the calculation of
#' percentile-based bibliometric indicators. *Journal of the American
#' Society for Information Science and Technology*, 64(2), 372-379.
#' \doi{10.1002/asi.22775}
#'
#' @examples
#' # Waltman and Schreiber's example: 90 papers uncited, 10 cited 10 times,
#' # 5 cited 20 times, in three journals of 35 papers.
#' papers <- data.frame(
#'   id = sprintf("P%03d", seq_len(105)),
#'   year = 2020,
#'   journal = rep(c("J A", "J B", "J C"), each = 35),
#'   cited_by_count = c(rep(0, 90), rep(10, 10), rep(20, 5))
#' )
#' shares <- citation_percentiles(papers)
#' get_results(shares, "units")
#' get_results(shares, "sets")
#' # Each paper cited 10 times holds 0.55 of a place in the top 10%.
#' each_paper <- get_results(shares, "papers")
#' subset(each_paper, citations > 0)
#' @seealso [citation_normalised()] for citations over the mean of the
#'   year; [get_results()] for the tables.
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
citation_percentiles <- function(data, by = c("year", "type"), unit = c("journal", "year", "type"), span = NULL,
                                 id = NULL, min_papers = 1) {
  unit_asked <- !missing(unit)
  unit <- .pc_unit(unit)
  if (!(is.character(by) && length(by) >= 1L && !anyNA(by) && all(by %in% names(.pc_tags)) &&
          !anyDuplicated(by) && "year" %in% by)) {
    .bad_input("`by` must hold \"year\" and may add \"type\" and \"journal\"")
  }
  .pc_count(min_papers, "min_papers", most = Inf)
  data <- .bb_check(data)
  # The row of `data` each paper comes from, kept through `span`, so a paper named by its row keeps its number.
  row_number <- seq_len(nrow(data))
  if (!is.null(span)) {
    spanned <- .bb_span(data, span)
    row_number <- match(rownames(spanned), rownames(data))
    data <- spanned
  }
  .bb_needs(data, c("TC", "PY"))
  named_by_column <- !is.null(id) || any(c("id", "SR") %in% names(data))
  ids <- if (named_by_column) .ct_ids(data, id, "citation_percentiles") else as.character(row_number)
  # The default `by` holds "type"; a data frame without types makes its sets by year alone, and says so.
  if ("type" %in% by && !"DT" %in% names(data)) {
    if (!identical(by, c("year", "type"))) .bad_input("`data` has no `type` for `by`")
    message("citation_percentiles: no document type in the data; the reference sets are the years")
    by <- "year"
  }
  if ("journal" %in% by) .bb_needs(data, "SO")
  if (!.pc_tags[[unit]] %in% names(data)) {
    if (unit != "journal" || unit_asked) .bad_input(sprintf("`data` has no `%s` for `unit`", unit))
    message("citation_percentiles: no journal in the data; the units are the years")
    unit <- "year"
  }
  if (unit %in% by) {
    warning(warningCondition(
      sprintf(paste("`unit` \"%s\" is also in `by`: each unit is made of whole reference sets, so its",
                    "pp_top_10 is 10, pp_top_1 1 and mean_percentile 50 by construction"), unit),
      class = "scientometrics_units_are_sets", call = NULL))
  }
  citations <- .bb_number(data$TC)
  year <- .bb_years(data$PY, "year")
  usable <- which(!is.na(citations) & !is.na(year))
  if (length(usable) == 0L) .bad_input("no paper has both a citation count and a year")
  cites <- citations[usable]
  if (any(cites < 0 | !is.finite(cites))) .bad_input("citation counts must be zero or more, and finite")
  if (length(usable) < nrow(data)) {
    message(sprintf("citation_percentiles: %s papers without a citation count or a year left out",
                    format(nrow(data) - length(usable), big.mark = ",")))
  }
  value_of <- \(name) {
    tag <- .pc_tags[[name]]
    if (!tag %in% names(data)) return(rep(NA_character_, length(usable)))
    value <- .pc_label(data[[tag]])[usable]
    # Journals that differ only by capitals are one, in their most used spelling, as the package counts them.
    if (name == "journal") .bb_one_spelling(value) else value
  }
  keys <- lapply(stats::setNames(by, by), value_of)
  keys$year <- year[usable]
  unknown <- Reduce(`|`, lapply(keys, is.na))
  if (any(unknown)) {
    message(sprintf("citation_percentiles: %s papers without a %s form a set of their own in each year",
                    format(sum(unknown), big.mark = ","), paste(setdiff(by, "year"), collapse = " or ")))
  }
  # One reference set per combination of the `by` values; a missing value is a value of its own.
  set <- .pc_group_codes(keys[by])
  # Within each set: how many papers are cited less than a paper, and how many as much (itself included).
  below <- stats::ave(cites, set, FUN = \(v) rank(v, ties.method = "min") - 1)
  equal <- stats::ave(cites, set, FUN = \(v) rank(v, ties.method = "max")) - below
  size <- stats::ave(cites, set, FUN = length)
  class_code <- stats::ave(cites, set, FUN = .pc_class_code)
  papers <- data.frame(paper = ids[usable], year = keys$year, stringsAsFactors = FALSE)
  if ("type" %in% by) papers$type <- keys$type
  papers$journal <- value_of("journal")
  papers$citations <- cites
  papers$set_size <- as.integer(size)
  papers$percentile <- 100 * (below + equal / 2) / size
  papers$top_10 <- .pc_top_share(below, equal, size, 10)
  papers$top_1 <- .pc_top_share(below, equal, size, 1)
  papers$class <- factor(.pc_classes[class_code], levels = .pc_classes)
  # The reference sets, sorted by their `by` values.
  members <- split(seq_along(cites), factor(set, levels = unique(set)))
  first <- vapply(members, \(m) m[1L], integer(1))
  scores <- vapply(members, \(m) .pc_scores(cites[m]), numeric(3))
  shares <- vapply(members, \(m) .pc_class_percent(as.character(papers$class[m])), numeric(length(.pc_classes)))
  sets <- data.frame(lapply(keys[by], \(k) k[first]), papers = lengths(members, use.names = FALSE),
                     mean_citations = vapply(members, \(m) mean(cites[m]), numeric(1)),
                     b1 = scores["b1", ], b2 = scores["b2", ], b3 = scores["b3", ],
                     percent_poorly = shares[1L, ], percent_fairly = shares[2L, ],
                     percent_remarkably = shares[3L, ], percent_outstandingly = shares[4L, ],
                     stringsAsFactors = FALSE)
  sets <- sets[do.call(order, c(unname(as.list(sets[by])), list(method = "radix"))), , drop = FALSE]
  rownames(sets) <- NULL
  # The units.
  unit_value <- if (unit == "year") as.character(papers$year) else value_of(unit)
  if (anyNA(unit_value)) {
    message(sprintf("citation_percentiles: %s papers without a %s are placed but not summed in `units`",
                    format(sum(is.na(unit_value)), big.mark = ","), unit))
  }
  groups <- split(seq_len(nrow(papers)), unit_value)
  outstanding <- \(g) {
    classed <- papers$class[g][!is.na(papers$class[g])]
    if (length(classed) == 0L) NA_real_ else 100 * mean(classed == "outstandingly")
  }
  units <- data.frame(unit = names(groups), papers = lengths(groups, use.names = FALSE),
                      mean_percentile = vapply(groups, \(g) mean(papers$percentile[g]), numeric(1)),
                      pp_top_10 = vapply(groups, \(g) 100 * mean(papers$top_10[g]), numeric(1)),
                      pp_top_1 = vapply(groups, \(g) 100 * mean(papers$top_1[g]), numeric(1)),
                      percent_outstandingly = vapply(groups, outstanding, numeric(1)),
                      stringsAsFactors = FALSE)
  names(units)[1L] <- unit
  if (unit == "year") units$year <- as.numeric(units$year)
  units <- units[order(-units$papers, units[[unit]], method = "radix"), , drop = FALSE]
  small <- units$papers < min_papers
  if (any(small)) {
    message(sprintf("citation_percentiles: %s %s units with fewer than %s papers left out of `units`",
                    format(sum(small), big.mark = ","), unit, format(min_papers)))
    units <- units[!small, , drop = FALSE]
  }
  rownames(units) <- NULL
  message(sprintf("citation_percentiles: %s papers in %s reference sets (by %s)", format(nrow(papers), big.mark = ","),
                  format(nrow(sets), big.mark = ","), paste(by, collapse = " and ")))
  .bb_result(papers, "citation_percentiles", "papers",
             sprintf("Percentiles of citation impact, by %s", paste(by, collapse = " and ")),
             list(tables = list(sets = sets, units = units)))
}

# The share of each unit's papers in the top 10%, against the 10% expected, for the units with most papers.
.bb_plot_citation_percentiles <- function(table, about) {
  units <- utils::head(about$tables$units, 25L)
  label <- names(units)[1L]
  short <- .bb_short(as.character(units[[label]]), 45L)
  units$name <- factor(short, levels = rev(unique(short)))
  ggplot2::ggplot(units, ggplot2::aes(.data$pp_top_10, .data$name)) +
    ggplot2::geom_vline(xintercept = 10, colour = "grey60", linetype = "dashed") +
    ggplot2::geom_segment(ggplot2::aes(x = 10, xend = .data$pp_top_10, yend = .data$name), colour = "grey75") +
    ggplot2::geom_point(colour = .bb_palette[5L], size = 2.2) +
    ggplot2::labs(x = "% of papers in the top 10% (ties shared)", y = NULL) +
    .bb_theme()
}
