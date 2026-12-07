# ---- teams against solo authors: share and relative impact --------------------------

#' Estimate the relative citation impact of teams
#'
#' @description
#' Relative team impact (RTI) is the ratio of the mean citations of team papers
#' to the mean citations of solo papers. `team_impact()`
#' estimates the percentage of team papers and the RTI by year, or by journal
#' and year, with bootstrap confidence intervals.
#'
#' @section Estimator:
#' A team paper has at least two authors, a solo paper one. In a cell (a year,
#' or a journal in a year),
#' \deqn{RTI = \bar{c}_{team} / \bar{c}_{solo},}{RTI = mean(c_team) /
#' mean(c_solo),}
#' where \eqn{\bar{c}_{team}}{mean(c_team)} and
#' \eqn{\bar{c}_{solo}}{mean(c_solo)} are the mean citations of team and solo
#' papers. With `by = "year"`, the papers of all journals are pooled;
#' an average of the ratios of subfields gives different values.
#' With `by = "journal"`, the journal is an approximation of the field.
#'
#' @section Inference:
#' Intervals are percentile bootstrap intervals from
#' a two-sample bootstrap: team papers and solo
#' papers are resampled separately with replacement, with the numbers of both
#' fixed. The limits are the \eqn{(1 - L)/2}{(1 - L) / 2} and \eqn{(1 +
#' L)/2}{(1 + L) / 2} quantiles of the resampled ratios (type 7 of
#' [stats::quantile()]), with \eqn{L} the `level`.
#' * A sample with cited team papers and only uncited solo papers has an
#'   infinite ratio and is included. A limit can therefore be `Inf`.
#' * A sample with only uncited papers has no ratio and is excluded.
#' * A cell with a single team paper or a single solo paper has no interval,
#'   because resampling one paper has no variation.
#' * With few solo papers, coverage can be below the nominal `level`.
#'
#' @section Interpretation:
#' An RTI above 1 indicates more citations of team papers, an RTI of 1 equal
#' means, and an RTI below 1 more citations of solo papers. Values based on few
#' solo papers are unstable; `min_solo` excludes such cells.
#'
#' Comparison within a year limits differences in the time available for
#' citation. Papers of one year differ in age by up to one year.
#'
#' @section Assumptions:
#' * Papers are treated as independent.
#' * Papers without authors, a year or a citation count are excluded from all
#'   columns, including the percentage of team papers.
#' * Self-citations are included. Their exclusion can reduce the RTI in some
#'   fields.
#'
#' @inheritParams gender_authorship
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`), a year (`PY`) and a
#'   citation count (`TC`), and a journal (`SO`) for `by = "journal"`.
#' @param by Cells of the analysis: `"year"` (default), or `"journal"` for each
#'   journal and year. Journal names that differ only in capitals are one
#'   journal.
#' @param min_solo Minimum number of solo papers per cell for an RTI; a positive
#'   integer. Default 1.
#' @param bootstrap Number of bootstrap samples; a non-negative integer. Default
#'   1000; 0 omits the intervals.
#' @param level Confidence level of the intervals, between 0 and 1. Default
#'   0.95.
#' @param seed Seed of the bootstrap samples; an integer, or `NULL` for the
#'   random state of the session. Default `NULL`. With a seed, the random state
#'   of the session is unchanged.
#'
#' @return A `scientometrics_result` with one table. `plot()` draws the
#'   percentage of team papers and the RTI with its interval by year, for `by =
#'   "year"`.
#'
#'   `get_results(x, "teams")`, one row per cell, ordered by year and journal:
#'   * `year`, `journal`: the cell; `journal` only with `by = "journal"`;
#'   * `papers`, `team_papers`, `solo_papers`: numbers of papers;
#'   * `percent_teams`: percentage of team papers;
#'   * `mean_team_size`: mean number of authors, solo papers included;
#'   * `mean_citations_team`, `mean_citations_solo`: mean citations; `NA`
#'     without papers of that kind;
#'   * `rti`: relative team impact;
#'   * `rti_low`, `rti_high`: confidence limits; `NA` without an `rti` or an
#'     interval;
#'   * `rti_resamples`, `rti_infinite`: numbers of bootstrap samples with a
#'     ratio and with an infinite ratio; `NA` if no samples are drawn;
#'   * `rti_note`: reason for a missing `rti`: `"no team paper"`, `"no solo
#'     paper"`, `"fewer than <min_solo> solo papers"` or `"solo papers never
#'     cited"`; `NA` otherwise.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors, years or
#'   citation counts in the data, or no journals with `by = "journal"`; no paper
#'   with all of these; a negative or infinite citation count; an infinite or
#'   fractional year.
#' * Message: number of papers without authors, without a year or citation
#'   count, and without a journal; number of names repeated on a paper.
#'
#' @seealso [authorship_collaboration()] for the team sizes without citations,
#'   [author_positions()], [field_trends()].
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("A", "B;C", "D;E;F", "G", "H;I", "J", "K;L", "M"),
#'   PY = c(2020, 2020, 2020, 2020, 2021, 2021, 2021, 2021),
#'   TC = c(2, 4, 8, 3, 9, 0, 5, 4)
#' )
#' team_impact(papers, bootstrap = 200, seed = 1)
#' team_impact(papers, min_solo = 3, bootstrap = 0)
#' @export
team_impact <- function(data, by = c("year", "journal"), sep = ";", span = NULL, min_solo = 1, bootstrap = 1000,
                        level = 0.95, seed = NULL) {
  by <- .ti_choice(by, c("year", "journal"), "by")
  .pc_count(min_solo, "min_solo", most = Inf)
  .pc_count(bootstrap, "bootstrap", least = 0)
  if (!(is.numeric(level) && length(level) == 1L && is.finite(level) && level > 0 && level < 1)) {
    .bad_input("`level` must be one number between 0 and 1, such as 0.95")
  }
  if (!(is.null(seed) || (is.numeric(seed) && length(seed) == 1L && is.finite(seed) &&
                          abs(seed) <= .Machine$integer.max))) {
    .bad_input("`seed` must be NULL or one number that set.seed() takes (a whole number within R's integer range)")
  }
  data <- .bb_span(.bb_check(data), span)
  .bb_needs(data, c("AU", "PY", "TC", if (by == "journal") "SO"))
  long <- .ay_long(data, sep, "team_impact", years = FALSE)
  size <- tabulate(long$paper, nbins = nrow(data))
  citations <- .bb_number(data$TC)
  if (any(!is.na(citations) & !(is.finite(citations) & citations >= 0))) {
    .bad_input("citation counts (`TC`) must be zero or more")
  }
  year <- .bb_years(data$PY, "year")
  usable <- size > 0L & !is.na(citations) & !is.na(year)
  if (!any(usable)) .bad_input("no paper has authors, a year and a citation count")
  if (sum(!usable & size > 0L) > 0L) {
    message(sprintf("team_impact: %s papers with authors but without a year or a citation count are left out",
                    format(sum(!usable & size > 0L), big.mark = ",")))
  }
  journal <- if (by == "journal") .bb_one_spelling(as.character(data$SO)) else rep("", nrow(data))
  if (by == "journal") {
    unnamed <- usable & (is.na(journal) | !nzchar(trimws(journal)))
    if (any(unnamed)) {
      message(sprintf("team_impact: %s papers without a journal are left out", format(sum(unnamed), big.mark = ",")))
    }
    usable <- usable & !unnamed
    if (!any(usable)) .bad_input("no paper has authors, a year, a citation count and a journal")
  }
  # The cells in the order of the result, so the resamples are drawn in an order the rows of `data` do not set.
  kept <- which(usable)
  kept <- kept[order(year[kept], journal[kept], method = "radix")]
  cell <- .pc_group_codes(list(year[kept], journal[kept]))
  rows <- split(kept, factor(cell, levels = unique(cell)))
  one_cell <- \(r) .ti_cell(size[r], citations[r], min_solo, bootstrap, level)
  cells <- if (is.null(seed)) lapply(rows, one_cell) else .kr_with_seed(seed, lapply(rows, one_cell))
  first <- vapply(rows, \(r) r[[1L]], integer(1))
  table <- data.frame(year = year[first], journal = journal[first], do.call(rbind, unname(cells)),
                      stringsAsFactors = FALSE)
  if (by == "year") table$journal <- NULL
  rownames(table) <- NULL
  interval <- if (bootstrap > 0) {
    sprintf("; %s%% intervals from %s resamples", format(100 * level), format(bootstrap))
  } else {
    ""
  }
  .bb_result(table, "team_impact", "papers", sprintf("Team papers and their relative impact, by %s%s", by, interval))
}

# The argument asked for, by its whole name: the default vector means its first entry.
.ti_choice <- function(value, choices, argument) {
  if (identical(value, choices)) return(choices[[1L]])
  if (!(is.character(value) && length(value) == 1L && !is.na(value) && value %in% choices)) {
    .bad_input(sprintf("`%s` must be one of %s", argument, paste(sprintf("\"%s\"", choices), collapse = ", ")))
  }
  value
}

# One row of the table for the papers of one cell: their author counts and citation counts.
.ti_cell <- function(size, citations, min_solo, bootstrap, level) {
  team <- size > 1L
  team_cites <- sort(citations[team])
  solo_cites <- sort(citations[!team])
  # Means and ratios as in the resamples (.ti_means()): each group scaled by its own largest count, so neither a
  # sum of counts near the largest double overflows nor a small or subnormal count is lost.
  observed <- \(values) {
    distinct <- unique(values)
    .ti_means(distinct, matrix(tabulate(match(values, distinct), nbins = length(distinct))), length(values))
  }
  group_mean <- \(values) if (length(values) > 0L) with(observed(values), top * share) else NA_real_
  note <- if (length(team_cites) == 0L) {
    "no team paper"
  } else if (length(solo_cites) == 0L) {
    "no solo paper"
  } else if (length(solo_cites) < min_solo) {
    sprintf("fewer than %s solo papers", format(min_solo))
  } else if (!any(solo_cites > 0)) {
    "solo papers never cited"
  } else {
    NA_character_
  }
  rated <- is.na(note)
  # A group of one paper resamples to itself, so its uncertainty would count as none (the other group still gives
  # the interval some width): the package gives no interval rather than one that rests on one side only.
  resampled <- rated && bootstrap > 0 && length(team_cites) >= 2L && length(solo_cites) >= 2L
  interval <- if (resampled) {
    .ti_interval(team_cites, solo_cites, bootstrap, level)
  } else {
    c(NA_real_, NA_real_, NA_real_, NA_real_)
  }
  data.frame(papers = length(size), team_papers = length(team_cites), solo_papers = length(solo_cites),
             percent_teams = 100 * mean(team), mean_team_size = mean(size),
             mean_citations_team = group_mean(team_cites), mean_citations_solo = group_mean(solo_cites),
             rti = if (rated) .ti_ratio(observed(team_cites), observed(solo_cites)) else NA_real_,
             rti_low = interval[[1L]], rti_high = interval[[2L]], rti_resamples = as.integer(interval[[3L]]),
             rti_infinite = as.integer(interval[[4L]]), rti_note = note, stringsAsFactors = FALSE)
}

# The means of samples of n nonnegative counts, one sample per column of `counts` (the multiplicity of each value of
# `distinct` in it), each written as top * share: `top` the largest count drawn in the sample and `share` the mean of
# the drawn counts divided by it (between 1/n and 1). Scaling each sample by its own largest count keeps every sum at
# most n, so nothing overflows, and a sample of small counts only (even subnormal ones, 1e-320) is divided by a small
# count, so it is not lost; a count far below the sample's largest adds less than rounding to the mean, as it
# should. A sample with no cited paper has top 0 and share 0.
.ti_means <- function(distinct, counts, n) {
  drawn <- counts > 0 & distinct > 0
  top <- apply(drawn, 2L, \(d) if (any(d)) max(distinct[d]) else 0)
  divisor <- rep(ifelse(top > 0, top, 1), each = length(distinct))
  scaled <- ifelse(drawn, distinct / divisor, 0)
  list(top = top, share = colSums(counts * scaled) / n)
}

# The ratio of two such means, team over solo: (top_t / top_s) * (share_t / share_s), which overflows only when the
# ratio itself is beyond the largest double (Inf), is Inf for a zero solo mean and NaN for 0 / 0.
.ti_ratio <- function(team, solo) (team$top / solo$top) * (team$share / solo$share)

# Percentile interval of the RTI from a two-sample bootstrap. Drawing n papers with replacement puts a
# multinomial count on each distinct citation value, so each resample is drawn as counts over the distinct
# values: the same distribution as resampling the papers, in memory of distinct values x resamples. Each resample's
# mean is scaled by its own largest count (.ti_means()), so no sum overflows and no small count is lost. Returns the
# two ends, the number of resamples with a ratio (those not 0 / 0) and how many of these are infinite (a zero solo
# mean, or a ratio beyond the largest double).
.ti_interval <- function(team_cites, solo_cites, bootstrap, level) {
  resampled_means <- \(values) {
    distinct <- unique(values)
    times <- tabulate(match(values, distinct), nbins = length(distinct))
    counts <- stats::rmultinom(bootstrap, size = length(values), prob = times)
    .ti_means(distinct, counts, length(values))
  }
  ratios <- .ti_ratio(resampled_means(team_cites), resampled_means(solo_cites))
  # 0 / 0: team and solo papers all uncited in a resample, which says nothing about the ratio.
  ratios <- ratios[!is.nan(ratios)]
  if (length(ratios) == 0L) return(c(NA_real_, NA_real_, 0, 0))
  tail <- (1 - level) / 2
  c(stats::quantile(ratios, probs = c(tail, 1 - tail), names = FALSE, type = 7), length(ratios),
    sum(is.infinite(ratios)))
}

# Percent of team papers, and the RTI with its interval, by year: two panels sharing the years.
.bb_plot_team_impact <- function(table, about) {
  if ("journal" %in% names(table)) .bad_input("the figure is drawn for `by = \"year\"`")
  panels <- c("% of papers by teams", "Relative team impact (RTI)")
  long <- data.frame(year = rep(table$year, 2L), value = c(table$percent_teams, table$rti),
                     panel = factor(rep(panels, each = nrow(table)), levels = panels))
  long <- long[!is.na(long$value), , drop = FALSE]
  reference <- data.frame(panel = factor(panels[[2L]], levels = panels), value = 1)
  spans <- if (all(c("rti_low", "rti_high") %in% names(table))) {
    table[!is.na(table$rti_low), c("year", "rti_low", "rti_high"), drop = FALSE]
  } else {
    data.frame(year = numeric(0), rti_low = numeric(0), rti_high = numeric(0))
  }
  spans$panel <- factor(rep(panels[[2L]], nrow(spans)), levels = panels)
  ggplot2::ggplot(long, ggplot2::aes(.data$year, .data$value)) +
    ggplot2::geom_hline(data = reference, ggplot2::aes(yintercept = .data$value), colour = "grey60",
                        linetype = "dashed") +
    ggplot2::geom_linerange(data = spans, ggplot2::aes(x = .data$year, ymin = .data$rti_low, ymax = .data$rti_high),
                            inherit.aes = FALSE, colour = .bb_palette[8L], linewidth = .bb_lw(0.6)) +
    ggplot2::geom_line(colour = .bb_palette[5L], linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(colour = .bb_palette[5L], size = 1.6) +
    ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_y") +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::labs(x = "Year", y = NULL) +
    .bb_theme()
}
