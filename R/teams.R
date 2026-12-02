# ---- teams against solo authors: share and relative impact --------------------------

#' Compare the citations of team papers with those of solo papers, year by year
#'
#' @description
#' **Experimental.** Under review: its arguments, columns and results may
#' change without notice. Do not rely on it in published work yet.
#'
#' `team_impact()` counts, year by year, the papers written by teams (two
#' authors or more) and gives how many times more a team paper is cited
#' than a solo paper of the same year: the team share and the relative team
#' impact (RTI) of Wuchty, Jones and Uzzi (2007), with a bootstrap interval
#' for the RTI. It answers whether teams write a growing part of a field and
#' whether their papers are cited more.
#'
#' @details
#' A team paper has two authors or more, a solo paper one (Wuchty et al.,
#' 2007). The RTI of a cell (a year, or a journal in a year) is the mean
#' citations of its team papers over the mean citations of its solo papers:
#' \deqn{RTI = \bar{c}_{team} / \bar{c}_{solo}.}{RTI = mean(c_team) /
#' mean(c_solo).}
#' Comparing within a year keeps the time to be cited about the same (the
#' counts run to the date of the export; papers of one year still differ by
#' up to a year in age). Wuchty et al. define the RTI for a field and a
#' period. With `by = "year"` all the journals of a year make one pooled
#' ratio, whereas Wuchty et al. average the ratios of their subfields;
#' pooling and averaging differ. With `by = "journal"` the comparison is
#' within each journal and year, the journal standing in for the field,
#' which it only approximates (a venue, not a discipline). Lariviere et al.
#' (2015) follow the citations of papers by the size of their teams since
#' 1900, and Wu, Wang and Evans (2019) compare large and small teams by how
#' their papers develop or disrupt the work they cite.
#'
#' The papers counted are those with authors, a year and a citation count
#' (and a journal, with `by = "journal"`): `papers`, `percent_teams` and
#' `mean_team_size` are over these complete cases, so a paper with authors
#' but no citation count is not in the team share either. A message counts
#' the papers left out.
#'
#' A cell has no `rti`, and `rti_note` says why, when it has no team paper,
#' no solo paper, fewer than `min_solo` solo papers, or solo papers that are
#' never cited (a ratio over zero). The RTI of a cell with a handful of solo
#' papers swings widely; `solo_papers` and the interval show how much it
#' rests on.
#'
#' **The interval** is a percentile bootstrap (Efron & Tibshirani, 1993). In
#' each of `bootstrap` resamples the team papers and the solo papers of the
#' cell are drawn again with replacement, each group keeping its size (a
#' two-sample bootstrap; Davison & Hinkley, 1997), and the RTI is
#' recomputed; `rti_low` and `rti_high` are the `(1 - level) / 2` and
#' `(1 + level) / 2` quantiles of these RTIs (type 7 of
#' [stats::quantile()]). It treats papers as independent. A resample whose
#' solo papers are all uncited has an infinite RTI and is kept; a resample
#' whose team and solo papers are all uncited has no RTI and is left out, so
#' the quantiles are those of the resamples with a ratio, and
#' `rti_resamples` says how many there are. When that is none, the interval
#' is `NA` even though `rti` exists. `rti_infinite` counts the infinite
#' ratios among them. An end is `Inf` when the quantile reaches an infinite
#' resample, directly or by interpolating between a finite and an infinite
#' one (`quantile(c(1, Inf), 0.01)` is `Inf`).
#'
#' A cell with one team paper or one solo paper gets no interval: that group
#' would be resampled to itself, its uncertainty counted as none, and the
#' interval would rest on the other group alone. `level` is the nominal
#' coverage; the actual coverage depends on the distributions of the counts
#' and the sizes of the groups, and with few solo papers it can be below
#' `level`. The resamples are drawn in the order of the rows of the result,
#' from the citation counts sorted within each group, so the order of the
#' papers in `data` does not change the interval for a given `seed`. Means
#' and ratios are computed with each sample scaled by its own largest
#' count, so that counts near the largest number R holds do not overflow
#' and very small counts are not lost.
#'
#' Self-citations cannot be told apart in a count, so they are not removed.
#' Wuchty et al. report that removing them can reduce the RTI in some
#' fields.
#'
#' @inheritParams gender_authorship
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`), a year (`PY`) and a
#'   citation count (`TC`), and with `by = "journal"` a journal (`SO`).
#' @param by `"year"` (default): one row per year. `"journal"`: one row per
#'   journal and year; papers without a journal are left out, and said.
#'   Journals whose names differ only by capitals are one journal.
#' @param min_solo The fewest solo papers a cell needs for an `rti`, a whole
#'   number. Default 1: every cell with a solo paper. A larger value leaves
#'   the RTI of a cell resting on few solo papers `NA`, with the reason in
#'   `rti_note`.
#' @param bootstrap How many resamples for the interval of `rti`, a whole
#'   number from 0 to `.Machine$integer.max`. Default 1000; 0 gives no
#'   interval.
#' @param level The nominal coverage of the interval, between 0 and 1.
#'   Default 0.95.
#' @param seed `NULL` (default): the resamples come from the caller's random
#'   stream, like any other random draw in R. A number within R's integer
#'   range: the resamples start from `set.seed(seed)` and the caller's
#'   random state is put back after.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` of kind `"team_impact"`, a list of one
#'   data frame, `get_results(x, "teams")`: one row per year (with
#'   `by = "journal"`, per journal and year), sorted by year (and journal),
#'   with the columns
#'   \describe{
#'     \item{`year`}{The publication year.}
#'     \item{`journal`}{The journal (only with `by = "journal"`).}
#'     \item{`papers`}{Papers with authors, a year and a citation count.}
#'     \item{`team_papers`}{Papers with two authors or more.}
#'     \item{`solo_papers`}{Papers with one author.}
#'     \item{`percent_teams`}{`100 * team_papers / papers`.}
#'     \item{`mean_team_size`}{Mean authors per paper, solo papers included
#'       (as Wuchty et al.).}
#'     \item{`mean_citations_team`, `mean_citations_solo`}{Mean citations of
#'       the team and of the solo papers; `NA` for a group with no paper.}
#'     \item{`rti`}{`mean_citations_team / mean_citations_solo`, or `NA` (see
#'       `rti_note`).}
#'     \item{`rti_low`, `rti_high`}{The bootstrap percentile interval of
#'       `rti` at `level`; `NA` when `rti` is `NA`, when `bootstrap = 0`,
#'       when the team or the solo group has a single paper, or when no
#'       resample has a ratio.}
#'     \item{`rti_resamples`}{The resamples the interval rests on: those
#'       with a ratio, an infinite one included. `NA` when no interval is
#'       drawn.}
#'     \item{`rti_infinite`}{How many of those ratios are infinite. `NA`
#'       when no interval is drawn.}
#'     \item{`rti_note`}{Why `rti` is `NA`: `"no team paper"`,
#'       `"no solo paper"`, `"fewer than <min_solo> solo papers"` or
#'       `"solo papers never cited"`; `NA` when there is an `rti`.}
#'   }
#'   `plot(x)` draws the percent of team papers and the RTI with its
#'   interval, by year (for `by = "year"` only).
#'
#'   Raises `scientometrics_bad_input` when `by`, `sep`, `span`, `min_solo`,
#'   `bootstrap`, `level` or `seed` is not as described; when the data has no
#'   authors, years or citation counts (or no journal with
#'   `by = "journal"`); when a citation count is negative or infinite; when
#'   a year is infinite or fractional; and when no paper has authors, a year
#'   and a citation count.
#'
#' @references
#' Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
#' application*. Cambridge University Press.
#' \doi{10.1017/CBO9780511802843}
#'
#' Efron, B., & Tibshirani, R. J. (1993). *An introduction to the
#' bootstrap*. Chapman & Hall. \doi{10.1201/9780429246593}
#'
#' Lariviere, V., Gingras, Y., Sugimoto, C. R., & Tsou, A. (2015). Team size
#' matters: Collaboration and scientific impact since 1900. *Journal of the
#' Association for Information Science and Technology, 66*(7), 1323-1332.
#' \doi{10.1002/asi.23266}
#'
#' Wu, L., Wang, D., & Evans, J. A. (2019). Large teams develop and small
#' teams disrupt science and technology. *Nature, 566*(7744), 378-382.
#' \doi{10.1038/s41586-019-0941-9}
#'
#' Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
#' teams in production of knowledge. *Science, 316*(5827), 1036-1039.
#' \doi{10.1126/science.1136099}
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
