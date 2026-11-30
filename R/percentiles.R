# ---- percentile and class indicators of citation impact ------------------------------

# The classes of characteristic scores and scales, lowest first.
.pc_classes <- c("poorly", "fairly", "remarkably", "outstandingly")

# The tags of the columns `by` and `unit` may name.
.pc_tags <- c(year = "PY", type = "DT", journal = "SO")

# The share of each paper in the top `top` percent of its set, ties shared (Waltman & Schreiber 2013): a paper
# with `below` papers under it and `equal` papers level with it (itself included) spans [below, below + equal] / n
# of the scale; its share is the part of that span inside the top.
.pc_top_share <- function(below, equal, n, top) {
  lower <- below / n
  upper <- (below + equal) / n
  cut <- 1 - top / 100
  pmax(0, upper - pmax(lower, cut)) / (upper - lower)
}

# The characteristic scores of a set (Glanzel & Schubert 1988): b1 the mean, b2 the mean of the papers at or
# above b1, b3 the mean of those at or above b2.
.pc_scores <- function(citations) {
  b1 <- mean(citations)
  b2 <- mean(citations[citations >= b1])
  b3 <- mean(citations[citations >= b2])
  c(b1 = b1, b2 = b2, b3 = b3)
}

#' Percentiles and classes of citation impact
#'
#' @description
#' Places each paper among the papers of its reference set (the same year,
#' and the same document type) by its citations: its percentile rank, its
#' share in the top 10% and the top 1%, and its class of characteristic
#' scores and scales. Then sums these up for a unit, such as a journal: the
#' share of its papers in the top 10% (PP(top 10%)) and in each class.
#'
#' @details
#' Within a set of `n` papers, a paper with `below` papers cited less and
#' `equal` papers cited as much (itself included):
#'
#' * `percentile` = `100 (below + equal / 2) / n`, the middle of the span
#'   its ties share. Uncited papers share the bottom span rather than
#'   sitting at 0 as in Leydesdorff et al. (2011).
#' * `top_10`, `top_1`: the share of the paper in the top 10% or 1%, ties
#'   shared fractionally (Waltman & Schreiber 2013), so that the top 10% of
#'   a set holds exactly 10% of its papers. With 90 papers uncited, 10 cited
#'   10 times and 5 cited 20 times, each paper cited 10 times counts 0.55.
#' * `class`: `"poorly"` below `b1`, `"fairly"` from `b1`, `"remarkably"`
#'   from `b2` and `"outstandingly"` from `b3`, where `b1` is the mean of
#'   the set, `b2` the mean of the papers at or above `b1` and `b3` the mean
#'   of those at or above `b2` (Glänzel & Schubert 1988; Glänzel, Thijs &
#'   Debackere 2014). The scores are not for comparing fields. A set in
#'   which no paper is cited has no classes (`NA`).
#'
#' The citations are those of the data (`cited_by_count`, counted to the
#' date of the export), so papers of one year have had the same time to be
#' cited; a set of one export is its own reference: a paper is placed
#' among the papers of the corpus, not of all science. A paper without
#' a count or a year is left out and counted. Journals whose names differ
#' only by capitals are one journal, shown in their most used spelling, as
#' [frequencies()] counts them.
#'
#' @inheritParams frequencies
#' @param by The columns that make a reference set: `"year"` and `"type"`
#'   (default, when the data has `type`), or with `"journal"`.
#' @param unit The column whose values are summed up in `x$units`:
#'   `"journal"` (default), `"year"` or `"type"`.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$papers`: one
#'   row per paper with a count and a year, in the order of the data:
#'   `paper` (row), `year`, `type` (when used), `journal`, `citations`,
#'   `set_size`, `percentile`, `top_10`, `top_1` and `class`. `x$sets`: one
#'   row per reference set: the `by` columns, `papers`, `mean_citations`,
#'   `b1`, `b2`, `b3` and the percent of papers in each class
#'   (`percent_poorly`, `percent_fairly`, `percent_remarkably`,
#'   `percent_outstandingly`). `x$units`: one row per value of `unit`, most
#'   papers first: the unit, `papers`, `mean_percentile`, `pp_top_10`,
#'   `pp_top_1` (percent of its papers, ties shared) and `percent_outstandingly`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `by` or `unit`, or when the
#' data has no citation counts or years.
#'
#' @references
#' Waltman, L., & Schreiber, M. (2013). On the calculation of
#' percentile-based bibliometric indicators. *Journal of the American
#' Society for Information Science and Technology*, 64(2), 372-379.
#' \doi{10.1002/asi.22775}
#'
#' Leydesdorff, L., Bornmann, L., Mutz, R., & Opthof, T. (2011). Turning the
#' tables on citation analysis one more time: Principles for comparing sets
#' of documents. *Journal of the American Society for Information Science
#' and Technology*, 62(7), 1370-1381. \doi{10.1002/asi.21534}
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
#' @examples
#' papers <- data.frame(
#'   year = 2020,
#'   journal = rep(c("J A", "J B", "J C"), each = 35),
#'   cited_by_count = c(rep(0, 90), rep(10, 10), rep(20, 5))
#' )
#' shares <- citation_percentiles(papers)
#' shares$units
#' shares$sets
#' @seealso [normalized_citations()]
#' @export
citation_percentiles <- function(data, by = c("year", "type"), unit = c("journal", "year", "type"), span = NULL) {
  unit <- match.arg(unit)
  if (!(is.character(by) && length(by) >= 1L && all(by %in% names(.pc_tags)) && !anyDuplicated(by) && "year" %in% by)) {
    .bad_input("`by` must hold \"year\" and may add \"type\" and \"journal\"")
  }
  data <- .bb_span(.bb_check(data), span)
  .bb_needs(data, c("TC", "PY"))
  # The default `by` holds "type"; a data frame without types makes its sets by year alone, and says so.
  if ("type" %in% by && !"DT" %in% names(data)) {
    if (!identical(by, c("year", "type"))) .bad_input("`data` has no `type` for `by`")
    message("citation_percentiles: the data has no document type; the reference sets are the years")
    by <- "year"
  }
  if ("journal" %in% by) .bb_needs(data, "SO")
  if (!.pc_tags[[unit]] %in% names(data)) {
    if (unit != "journal") .bad_input(sprintf("`data` has no `%s` for `unit`", unit))
    message("citation_percentiles: the data has no journal; the units are the years")
    unit <- "year"
  }
  citations <- .bb_number(data$TC)
  year <- .bb_number(data$PY)
  usable <- which(!is.na(citations) & !is.na(year))
  if (length(usable) == 0L) .bad_input("no paper has both a citation count and a year")
  if (length(usable) < nrow(data)) {
    message(sprintf("citation_percentiles: %s papers without a citation count or a year are left out",
                    format(nrow(data) - length(usable), big.mark = ",")))
  }
  value_of <- \(name) {
    tag <- .pc_tags[[name]]
    if (!tag %in% names(data)) return(rep(NA_character_, length(usable)))
    value <- as.character(data[[tag]])[usable]
    # Journals that differ only by capitals are one, in their most used spelling, as the package counts them.
    if (name == "journal") .bb_one_spelling(value) else value
  }
  keys <- lapply(stats::setNames(by, by), value_of)
  set <- do.call(paste, c(keys, sep = "\r"))
  cites <- citations[usable]
  # Within each set: how many papers below a paper and how many level with it.
  rows <- split(seq_along(cites), set)
  placed <- lapply(rows, \(r) {
    value <- cites[r]
    sorted <- sort(value)
    below <- findInterval(value, sorted, left.open = TRUE)
    equal <- findInterval(value, sorted) - below
    scores <- .pc_scores(value)
    # A set nobody cites has no classes: every paper would sit at or above a mean of 0.
    class <- if (scores[["b1"]] > 0) .pc_classes[findInterval(value, scores) + 1L] else rep(NA_character_, length(value))
    list(rows = r, below = below, equal = equal, n = length(value), class = class, scores = scores)
  })
  at <- unlist(lapply(placed, `[[`, "rows"), use.names = FALSE)
  spread <- \(field) unlist(lapply(placed, `[[`, field), use.names = FALSE)[order(at)]
  below <- spread("below")
  equal <- spread("equal")
  size <- unlist(lapply(placed, \(p) rep(p$n, p$n)), use.names = FALSE)[order(at)]
  papers <- data.frame(paper = usable, year = year[usable], stringsAsFactors = FALSE)
  if ("type" %in% by) papers$type <- keys$type
  papers$journal <- value_of("journal")
  papers$citations <- cites
  papers$set_size <- size
  papers$percentile <- 100 * (below + equal / 2) / size
  papers$top_10 <- .pc_top_share(below, equal, size, 10)
  papers$top_1 <- .pc_top_share(below, equal, size, 1)
  papers$class <- factor(spread("class"), levels = .pc_classes)
  # The reference sets.
  sets <- do.call(rbind, lapply(names(placed), \(name) {
    p <- placed[[name]]
    shares <- 100 * as.numeric(table(factor(p$class, levels = levels(papers$class)))) / p$n
    first <- p$rows[1L]
    data.frame(lapply(keys, \(k) k[first]), papers = p$n, mean_citations = mean(cites[p$rows]),
               b1 = p$scores[["b1"]], b2 = p$scores[["b2"]], b3 = p$scores[["b3"]],
               percent_poorly = shares[1L], percent_fairly = shares[2L], percent_remarkably = shares[3L],
               percent_outstandingly = shares[4L], stringsAsFactors = FALSE)
  }))
  if ("year" %in% names(sets)) sets$year <- as.numeric(sets$year)
  sets <- sets[do.call(order, c(unname(as.list(sets[by])), list(method = "radix"))), , drop = FALSE]
  rownames(sets) <- NULL
  # The units.
  unit_value <- if (unit == "year") as.character(papers$year) else value_of(unit)
  groups <- split(seq_len(nrow(papers)), unit_value)
  units <- data.frame(unit = names(groups), papers = lengths(groups),
                      mean_percentile = vapply(groups, \(g) mean(papers$percentile[g]), numeric(1)),
                      pp_top_10 = vapply(groups, \(g) 100 * mean(papers$top_10[g]), numeric(1)),
                      pp_top_1 = vapply(groups, \(g) 100 * mean(papers$top_1[g]), numeric(1)),
                      percent_outstandingly = vapply(groups, \(g) 100 * mean(papers$class[g] %in% "outstandingly"), numeric(1)),
                      stringsAsFactors = FALSE)
  names(units)[1L] <- unit
  if (unit == "year") units$year <- as.numeric(units$year)
  units <- units[order(-units$papers, units[[unit]], method = "radix"), , drop = FALSE]
  rownames(units) <- NULL
  message(sprintf("citation_percentiles: %s papers in %s reference sets (by %s)", format(nrow(papers), big.mark = ","),
                  format(nrow(sets), big.mark = ","), paste(by, collapse = " and ")))
  .bb_result(papers, "citation_percentiles", "papers", sprintf("Percentiles of citation impact, by %s", paste(by, collapse = " and ")),
             list(tables = list(sets = sets, units = units)))
}

# The share of each unit's papers in the top 10%, against the 10% expected, for the units with most papers.
.bb_plot_citation_percentiles <- function(table, about) {
  units <- utils::head(about$tables$units, 25L)
  label <- names(units)[1L]
  units$name <- factor(.bb_short(as.character(units[[label]]), 45L), levels = rev(unique(.bb_short(as.character(units[[label]]), 45L))))
  ggplot2::ggplot(units, ggplot2::aes(.data$pp_top_10, .data$name)) +
    ggplot2::geom_vline(xintercept = 10, colour = "grey60", linetype = "dashed") +
    ggplot2::geom_segment(ggplot2::aes(x = 10, xend = .data$pp_top_10, yend = .data$name), colour = "grey75") +
    ggplot2::geom_point(colour = .bb_palette[5L], size = 2.2) +
    ggplot2::labs(x = "% of papers in the top 10% (ties shared)", y = NULL) +
    .bb_theme()
}
