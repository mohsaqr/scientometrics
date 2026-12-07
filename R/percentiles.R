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

#' Estimate citation percentiles and top-cited shares
#'
#' @description
#' A citation percentile is the position of a paper among the papers of its
#' reference set, by default the papers of the same year and document type.
#' `citation_percentiles()` estimates the percentile of each paper, its share in
#' the top 10% and top 1%, and its class of
#' characteristic scores and scales. The values are
#' summarised for units such as journals.
#'
#' @section Estimator:
#' In a reference set of \eqn{n} papers, let \eqn{b} be the number of papers with
#' fewer citations than a given paper, and \eqn{e} the number with equal
#' citations, the paper included.
#' * **Percentile**:
#'   \deqn{P = 100 \, \frac{b + e/2}{n},}{P = 100 (b + e / 2) / n,}
#'   the mean of the Hazen percentiles (type 5 of [stats::quantile()]) over the tied ranks. Every set has a mean percentile of 50.
#' * **Top shares**: the papers with equal citations occupy the ranks
#'   \eqn{b + 1}{b + 1} to \eqn{b + e}{b + e} in ascending order. The share of a
#'   paper in the top \eqn{x} percent is the proportion of this range within
#'   the highest \eqn{n x / 100}{n x / 100} ranks, so that the shares of a set sum to
#'   \eqn{n x / 100}{n x / 100}.
#' * **Classes**: with \eqn{b_1}{b1} the mean citations of the set,
#'   \eqn{b_2}{b2} the mean of the papers with at least \eqn{b_1}{b1} citations
#'   and \eqn{b_3}{b3} the mean of the papers with at least \eqn{b_2}{b2}, papers
#'   are cited `"poorly"` below \eqn{b_1}{b1}, `"fairly"` from \eqn{b_1}{b1},
#'   `"remarkably"` from \eqn{b_2}{b2} and `"outstandingly"` from \eqn{b_3}{b3}. A set with equal citations of all papers has no
#'   classes.
#'
#' For a unit \eqn{U} with top 10% shares \eqn{\tau_i}{tau_i}, the percentage of
#' papers in the top 10% is
#' \deqn{PP_{top\,10\%} = \frac{100}{|U|} \sum_{i \in U} \tau_i.}{PP(top 10\%) =
#' 100 times the mean of tau_i over the papers of U.}
#'
#' @section Interpretation:
#' Higher percentiles indicate more citations relative to the reference set. The
#' reference values of a unit are 10 for `pp_top_10`, 1 for `pp_top_1` and 50 for
#' `mean_percentile`. A unit composed of whole reference sets has these values
#' by construction. This is the case for `unit = "year"` and for every unit also
#' in `by`.
#'
#' `pp_top_10` corresponds in form to the PP(top 10%) of the Leiden Ranking. The Leiden reference sets are fields, years and
#' document types of the Web of Science, without author self-citations. The sets
#' here contain papers of the corpus only.
#'
#' Under the alternative rule that counts only papers with fewer citations,
#' uncited papers have a percentile of 0.
#'
#' @section Assumptions:
#' * Papers without a citation count or year are excluded.
#' * Papers without a type or journal form a separate set in each year, if
#'   `by` includes that column.
#' * Percentiles in small sets are coarse, and the percentages of units with few
#'   papers are unstable; `min_papers` excludes small units.
#' * Journal names that differ only in capitals are one journal.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with citation counts (`TC`) and a year
#'   (`PY`); a document type (`DT`) and a journal (`SO`) for the default sets
#'   and units.
#' @param by Columns that define the reference sets: `"year"`, optionally with
#'   `"type"` and `"journal"`. Default `c("year", "type")`, or the year alone for
#'   data without types.
#' @param unit Units summarised: `"journal"` (default), `"year"` or `"type"`.
#'   The default is the year for data without journals.
#' @param id Column of unique paper identifiers. Default `NULL`: the column `id`,
#'   otherwise `SR`, otherwise the row number in `data`.
#' @param min_papers Minimum number of papers per unit in the table `units`; a
#'   positive integer. Default 1.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with three tables. `plot()` draws
#'   `pp_top_10` for the 25 units with most papers, with the reference value of
#'   10.
#'
#'   `get_results(x, "papers")`, one row per paper with a citation count and a
#'   year:
#'   * `paper`, `year`, `type`, `journal`: identifier, year, document type (if
#'     in `by`) and journal;
#'   * `citations`, `set_size`: number of citations and of papers in the
#'     reference set;
#'   * `percentile`: from 0 to 100;
#'   * `top_10`, `top_1`: shares in the top 10% and 1%, from 0 to 1;
#'   * `class`: factor with the four classes; `NA` in a set without classes.
#'
#'   `get_results(x, "sets")`, one row per reference set:
#'   * the columns in `by`;
#'   * `papers`, `mean_citations`: number of papers and mean citations;
#'   * `b1`, `b2`, `b3`: characteristic scores;
#'   * `percent_poorly`, `percent_fairly`, `percent_remarkably`,
#'     `percent_outstandingly`: percentages of papers in each class; `NA`
#'     without classes.
#'
#'   `get_results(x, "units")`, one row per unit, ordered by papers:
#'   * `journal`, `year` or `type`: the unit;
#'   * `papers`, `mean_percentile`: number of papers and mean percentile;
#'   * `pp_top_10`, `pp_top_1`: percentages of papers in the top 10% and 1%;
#'   * `percent_outstandingly`: percentage of `"outstandingly"` cited papers
#'     among the papers with a class; `NA` without such papers.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no citation counts or
#'   years in the data; no paper with both; a requested column absent from the
#'   data; a negative or infinite citation count; an infinite or fractional
#'   year; missing or repeated identifiers.
#' * Warning `scientometrics_units_are_sets`: `unit` is also in `by`.
#' * Message: numbers of papers and reference sets; number of papers without a
#'   citation count or year, or without a type or journal; number of units below
#'   `min_papers`; sets or units by year because a column is absent.
#'
#' @examples
#' # 90 papers uncited, 10 cited 10 times,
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
