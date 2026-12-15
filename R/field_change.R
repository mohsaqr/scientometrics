# Standalone field analyses. Year filters precede the calculation of every
# denominator. Discontinuities in the time axis must survive filtering.
.fc_data <- function(data, span, drop) {
  d <- .bb_check(data)
  .bb_needs(d, "PY")
  d$PY <- .bb_years(d$PY)
  d <- .bb_drop(.bb_span(d, span), drop)
  d <- d[!is.na(d$PY), , drop = FALSE]
  if (!nrow(d)) .bad_input("no papers with a publication year")
  d
}

.fc_col <- function(d, column) {
  .bb_one_string(column, "column")
  key <- .bb_tag_names(column)
  .bb_needs(d, key)
  d[[key]]
}

.fc_annual <- function(d, drop, span = NULL) {
  bounds <- range(d$PY)
  if (!is.null(span)) bounds[!is.na(span)] <- .bb_years(span[!is.na(span)], "span")
  year <- setdiff(seq(bounds[1L], bounds[2L]), drop)
  data.frame(year, papers = tabulate(match(d$PY, year), nbins = length(year)))
}

.fc_series <- function(year, value, title, y) {
  ok <- is.finite(value)
  if (!any(ok)) .no_figure("no years with an estimate to draw")
  series <- data.frame(year = year[ok], value = value[ok])
  series$run <- cumsum(c(TRUE, diff(series$year) != 1))
  g <- ggplot2::ggplot(series, ggplot2::aes(x = .data$year, y = .data$value, group = .data$run))
  if (anyDuplicated(series$run)) g <- g + ggplot2::geom_line(colour = .bb_palette[1L], linewidth = 0.9)
  g + ggplot2::geom_point(size = 2.5, colour = .bb_palette[1L]) + .bb_year_axis(n = 6) +
    ggplot2::labs(x = NULL, y = y, title = title) + .bb_theme()
}

# Fit continuous slopes on calendar time, including zero counts. Failed
# candidates and dates with no activity on one side cannot win the search.
.fc_fit <- function(x, knot = NULL) {
  t <- x$year - x$year[1L]
  design <- cbind(1, t)
  if (!is.null(knot)) design <- cbind(design, pmax(0, x$year - knot))
  m <- tryCatch(suppressWarnings(stats::glm.fit(design, x$papers, family = stats::quasipoisson())),
                error = function(e) NULL)
  if (is.null(m) || !m$converged || m$boundary || !is.finite(m$deviance) ||
      !all(is.finite(m$coefficients))) return(NULL)
  list(b = unname(m$coefficients), fitted = m$fitted.values, deviance = m$deviance)
}

.fc_search <- function(x, min_years) {
  i <- seq_len(nrow(x))
  knots <- x$year[i > min_years & i <= nrow(x) - min_years + 1L]
  positive <- x$year[x$papers > 0]
  knots <- knots[knots > min(positive) & knots < max(positive)]
  best <- NULL
  dev <- rep(NA_real_, length(knots))
  for (j in seq_along(knots)) {
    m <- .fc_fit(x, knots[j])
    if (is.null(m)) next
    dev[j] <- m$deviance
    if (is.null(best) || dev[j] < best$deviance) best <- c(m, list(knot = knots[j]))
  }
  list(best = best, grid = data.frame(year = knots, deviance = dev))
}

# Each training set chooses its own best date. The last years of a long
# bibliography give a bounded number of genuinely held-out predictions.
.fc_predict <- function(x, min_years, validation) {
  years <- utils::tail(which(seq_len(nrow(x)) > 2 * min_years & c(FALSE, diff(x$year) == 1)), validation)
  out <- data.frame(year = x$year[years], papers = x$papers[years],
                    one_rate = rep(NA_real_, length(years)), two_rates = rep(NA_real_, length(years)))
  for (i in seq_along(years)) {
    training <- x[seq_len(years[i] - 1L), ]
    if (sum(training$papers > 0) < 2) next
    single <- .fc_fit(training)
    bend <- .fc_search(training, min_years)$best
    if (is.null(single) || is.null(bend)) next
    v <- c(1, out$year[i] - x$year[1L])
    out$one_rate[i] <- exp(sum(single$b * v))
    out$two_rates[i] <- exp(sum(bend$b * c(v, out$year[i] - bend$knot)))
  }
  out
}

#' Estimate annual growth before and after a possible change in rate
#'
#' Compare one exponential trend with a continuous two-slope trend in annual
#' publication counts. These analyses are called separately from [field()].
#' @param data A bibliography, one row per paper, with `year` or `PY`.
#' @param year Column of publication years, as in [field_growth()].
#' @param drop_last Exclude the last year before applying `burn_in`.
#' @param change An observed calendar year fixed in advance, or `NULL` to
#'   compare one rate with a searched change of slope.
#' @param min_years Minimum observations per period, counting the change year in the second
#'   (at least three), with some output on each side.
#' @param validation Maximum recent one-year predictions to compare, at least three.
#'   Only used for an automatically selected change.
#' @param span First and last years to keep. `NA` leaves an end open. Default all years.
#' @param drop Years excluded from the analysis, for example an incomplete year.
#' @param burn_in Initial years to omit from estimates, after `span`, `drop`
#'   and any `drop_last`. Use a whole number (`5` or `"5 years"`), a fraction
#'   (`0.1`), a percentage (`"10%"`), or `"mid"` for 50%. Fractions round up
#'   to whole years, counting gaps but skipping explicitly dropped years.
#'   The default `0` uses all eligible years. Earlier papers remain available
#'   for citation matching, ranking and author or keyword history. With a
#'   positive burn-in, `get_results(x, "burn_in")` gives the original limits,
#'   years excluded, first retained year and number of years retained.
#' @param n Number of rows to display. The estimates use all eligible papers.
#' @param plot Draw the default figure and return the result.
#' @param verbose Report progress.
#' @details
#' The quasi-Poisson log mean has a linear time term and optionally a hinge
#' `max(0, year - change)`. Unrepresented interior years count as zero unless
#' explicitly dropped. Rates are `100 * (exp(slope) - 1)`. The change is the
#' shared boundary of the two slopes. Each training series selects its own
#' minimum-deviance year, with ties going to the earliest. Without a fixed
#' date, retain one rate unless the two-rate model improves mean absolute
#' prediction error over at least three common held-out years. This exploratory
#' choice does not test for a structural break or infer its cause. Compare
#' coverage, end years and field definitions before drawing conclusions.
#' @return A `scientometrics_result`. [get_results()] gives `periods`
#'   (boundaries and annual percentage rates), `fitted` (observations, both
#'   baseline and selected fits and unscaled Pearson residuals), `selection`
#'   (decision and prediction errors), `candidates` (residual deviance) and
#'   `predictions` (held-out counts and predictions). A fixed change bypasses
#'   validation. The two fitted curves meet at the change year. This boundary
#'   appears in both rows of `periods` but counts once, in the second period,
#'   for `min_years`. `plot()` draws the selected fit and observations.
#' @references Bornmann, Haunschild and Mutz (2021), \doi{10.1057/s41599-021-00903-w}.
#' @examples
#' field_periods(learning_analytics)
#' @export
field_periods <- function(data, year = "PY", drop_last = FALSE, change = NULL, min_years = 4,
                          validation = 6, span = NULL, drop = NULL, burn_in = 0) {
  .bb_whole(min_years, "min_years", 3)
  if (is.null(change)) {
    .bb_whole(validation, "validation", 3)
  } else if (!missing(validation)) {
    .bad_input("`validation` is only used when `change` is omitted")
  }
  calendar <- .bb_growth_calendar(data, year, drop_last, span, drop, burn_in)
  burn <- calendar$burn
  x <- calendar$annual
  if (nrow(x) < 3 || sum(x$papers > 0) < 2) .bad_input("growth needs three years and papers in at least two")
  one <- .fc_fit(x)
  if (is.null(one)) .bad_input("the single growth rate could not be estimated")
  fixed <- !is.null(change)
  if (fixed) {
    .bb_whole(change, "change")
    if (!change %in% x$year || sum(x$year < change) < min_years || sum(x$year >= change) < min_years)
      .bad_input("choose an included year with at least min_years observations per period")
    fit <- .fc_fit(x, change)
    if (is.null(fit)) .bad_input("the two growth rates could not be estimated")
    grid <- data.frame(year = change, deviance = fit$deviance)
    predictions <- NULL
    decision <- "fixed"
    error1 <- error2 <- NA_real_
    trials <- 0L
  } else {
    search <- .fc_search(x, min_years)
    grid <- search$grid
    predictions <- .fc_predict(x, min_years, validation)
    ok <- is.finite(predictions$one_rate) & is.finite(predictions$two_rates)
    trials <- sum(ok)
    mae <- function(a) if (trials) mean(abs(a[ok] - predictions$papers[ok])) else NA_real_
    error1 <- mae(predictions$one_rate)
    error2 <- mae(predictions$two_rates)
    adopt <- !is.null(search$best) && trials >= 3 && error2 + 1e-8 < error1
    fit <- if (adopt) search$best else one
    change <- fit$knot
    decision <- if (trials < 3) "insufficient validation" else if (adopt) "two rates" else "one rate"
  }
  slopes <- cumsum(fit$b[-1L])
  periods <- data.frame(from = c(min(x$year), change), to = c(change, max(x$year)),
                        growth_percent_per_year = 100 * expm1(slopes))
  x$baseline <- one$fitted
  x$fitted <- fit$fitted
  x$residual <- (x$papers - x$fitted) / sqrt(x$fitted)
  selection <- data.frame(decision, trials, mae_one = error1, mae_two = error2)
  .bb_result(periods, "growth_periods", "documents", "Growth of annual output",
             list(tables = list(fitted = x, selection = selection, candidates = grid, predictions = predictions, burn_in = burn)))
}

.bb_plot_growth_periods <- function(table, about) {
  x <- about$tables$fitted
  p <- ggplot2::ggplot(x, ggplot2::aes(x = .data$year)) +
    ggplot2::labs(title = about$title, x = NULL, y = "Papers") + .bb_theme() + .bb_year_axis(n = 6)
  if (nrow(x) > 1L) {
    if (nrow(table) == 2L) {
      p <- p + ggplot2::geom_line(ggplot2::aes(y = .data$baseline, colour = "One rate"), linewidth = 0.9,
                                  linetype = "dashed") +
        ggplot2::geom_line(ggplot2::aes(y = .data$fitted, colour = "Two rates"), linewidth = 1) +
        ggplot2::scale_colour_manual(values = c("One rate" = .bb_palette[4L], "Two rates" = .bb_palette[1L])) +
        .bb_legend_top()
    } else {
      p <- p + ggplot2::geom_line(ggplot2::aes(y = .data$fitted), linewidth = 1, colour = .bb_palette[1L])
    }
  }
  p + ggplot2::geom_point(ggplot2::aes(y = .data$papers), size = 2)
}

#' Measure the annual share of a parent literature
#'
#' @inheritParams field_periods
#' @param parent A [field_production()] result, annual counts with columns `year` and `papers`, or a wider
#'   bibliography containing the focal papers, one row per paper.
#' @details Use identical indexing, years and document types for both sets.
#'   Counts can check numerical bounds only. Verify membership separately.
#'   By default report the first through last observed focal years. An
#'   explicit span includes leading and trailing zeros. Burn-in counts from
#'   the first observed focal year, as in [field_growth()]. Years missing from
#'   the focal data within the reporting period count as zero. A missing
#'   parent count interrupts the series and any year-to-year comparison.
#' @return A `scientometrics_result` with `share` (annual counts, percentage
#'   and change in percentage points) and `comparison` (endpoints, change
#'   in points and relative percentage change when the first share is positive).
#'   `plot()` draws the annual percentage.
#' @references Singh et al. (2022), \doi{10.1371/journal.pone.0270131}.
#' @examples
#' la <- learning_analytics
#' named <- subset(la, in_title)
#' share <- field_share(named, parent = la)
#' share
#' @export
field_share <- function(data, parent, span = NULL, drop = NULL, burn_in = 0) {
  if (missing(parent)) .bad_input("supply the parent bibliography or its annual counts")
  d <- .fc_data(data, span, drop)
  x <- .fc_annual(d, drop, span)
  burn <- .field_burn(d$PY, burn_in, drop)
  x <- .burn_rows(x, burn)
  if (inherits(parent, "scientometrics_result")) {
    about <- attr(parent, "describe")
    if (!identical(about$kind, "trend") || !identical(about$what, "documents"))
      .bad_input("`parent` needs annual paper counts, a bibliography or a field_production() result")
    parent <- .bb_main(parent)
    parent$papers[parent$papers == 0] <- NA_real_
  }
  p <- .bb_check(parent)
  .bb_needs(p, "PY")
  if ("papers" %in% names(p)) {
    year <- .bb_years(p$PY)
    count <- p$papers
    if (anyNA(year) || anyDuplicated(year) || !is.numeric(count) ||
        any(!is.na(count) & (!is.finite(count) | count <= 0 | count != trunc(count))))
      .bad_input("parent counts need distinct years and positive whole numbers of papers")
  } else {
    dates <- .bb_years(p$PY)
    year <- sort(unique(dates))
    count <- tabulate(match(dates, year), nbins = length(year))
  }
  x$parent <- count[match(x$year, year)]
  if (any(x$papers > x$parent, na.rm = TRUE)) .bad_input("the field cannot exceed its parent literature")
  if (all(is.na(x$parent))) .bad_input("no parent counts for the selected years")
  x$percent <- 100 * x$papers / x$parent
  x$change_points <- c(NA_real_, ifelse(diff(x$year) == 1, diff(x$percent), NA_real_))
  i <- range(which(is.finite(x$percent)))
  first <- x$percent[i[1L]]
  last <- x$percent[i[2L]]
  comparison <- data.frame(from = x$year[i[1L]], to = x$year[i[2L]], change_points = last - first,
                           relative_percent = if (first > 0) 100 * (last / first - 1) else NA_real_)
  .bb_result(x, "share", "documents", "Share of the parent literature", list(tables = list(comparison = comparison, burn_in = burn)))
}

.bb_plot_share <- function(table, about) .fc_series(table$year, table$percent, about$title, "Share (%)")

#' Separate changes within groups from changes in the mix of papers
#'
#' @inheritParams field_periods
#' @param column Name of a numeric or logical paper-level column. For a
#'   logical column the means are proportions. Missing values are excluded.
#' @param by Column giving one mutually exclusive group per paper.
#' @param split Last calendar year of the earlier period.
#' @details For groups present in both periods, multiply the difference in
#'   group means by the average weight, and the difference in weights by the
#'   average mean. A group present on only one side contributes its signed
#'   weighted mean to `entry_exit`. These three terms sum to the change.
#' @return A `scientometrics_result` with `decomposition` (means, difference
#'   and its three components), `groups` (eligible counts, weights, means
#'   and contributions) and `coverage` by period. `plot()` draws contributions.
#' @references Kitagawa (1955), \doi{10.1080/01621459.1955.10501299}.
#' @examples
#' field_decomposition(learning_analytics, "in_title", split = 2017)
#' @export
field_decomposition <- function(data, column, split, by = "type", span = NULL, drop = NULL, burn_in = 0) {
  if (missing(split) || missing(column)) .bad_input("supply a column and a split year")
  .bb_whole(split, "split")
  d <- .fc_data(data, span, drop)
  burn <- .field_burn(d$PY, burn_in, drop)
  d <- .burn_rows(d, burn, d$PY)
  v <- .fc_col(d, column)
  if (!(is.numeric(v) || is.logical(v)) || !is.null(dim(v)) || any(is.infinite(v)))
    .bad_input("column must name a numeric or logical column without infinities")
  g <- trimws(as.character(.fc_col(d, by)))
  eligible <- !is.na(v) & !is.na(g) & nzchar(g)
  later <- d$PY > split
  if (!any(eligible & later) || !any(eligible & !later)) .bad_input("each period needs eligible papers")
  groups <- sort(unique(g[eligible]))
  stats <- function(side) {
    keep <- eligible & later == side
    j <- match(g[keep], groups)
    count <- tabulate(j, nbins = length(groups))
    totals <- rowsum(as.numeric(v[keep]), j)
    avg <- rep(NA_real_, length(groups))
    avg[as.integer(rownames(totals))] <- totals[, 1L] / count[count > 0]
    list(n = count, w = count / sum(count), m = avg, mean = mean(v[keep]))
  }
  a <- stats(FALSE)
  b <- stats(TRUE)
  both <- a$n > 0 & b$n > 0
  z <- data.frame(group = groups, n_before = a$n, n_after = b$n, weight_before = a$w, weight_after = b$w,
                  mean_before = a$m, mean_after = b$m,
                  within = ifelse(both, (a$w + b$w) * (b$m - a$m) / 2, 0),
                  mix = ifelse(both, (b$w - a$w) * (a$m + b$m) / 2, 0),
                  entry_exit = ifelse(both, 0, ifelse(a$n == 0, b$w * b$m, -a$w * a$m)))
  main <- data.frame(before = a$mean, after = b$mean, change = b$mean - a$mean,
                     within = sum(z$within), mix = sum(z$mix), entry_exit = sum(z$entry_exit))
  coverage <- data.frame(from = c(min(d$PY), split + 1), to = c(split, max(d$PY)),
                         papers = c(sum(!later), sum(later)), eligible = c(sum(a$n), sum(b$n)))
  .bb_result(main, "decomposition", "documents", paste("Change in", gsub("_", " ", column)),
             list(tables = list(groups = z, coverage = coverage, burn_in = burn)))
}

.bb_plot_decomposition <- function(table, about) {
  parts <- data.frame(component = c("Within groups", "Group mix", "Entry and exit"),
                      value = c(table$within, table$mix, table$entry_exit))
  ggplot2::ggplot(parts, ggplot2::aes(x = .data$value, y = .data$component)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.6) + ggplot2::geom_vline(xintercept = 0) +
    ggplot2::labs(x = "Contribution to change", y = NULL, title = about$title) + .bb_theme()
}

# Unique, nonblank identifiers within each paper.
.fc_tokens <- function(values, sep) {
  .bb_one_string(sep, "sep")
  pieces <- strsplit(as.character(values), sep, fixed = TRUE)
  paper <- rep(seq_along(values), lengths(pieces))
  key <- trimws(unlist(pieces, use.names = FALSE))
  keep <- !is.na(key) & nzchar(key) & .bb_first_of(paper, key)
  data.frame(paper = paper[keep], key = key[keep])
}

#' Account for field output using participation and team size
#'
#' @inheritParams field_periods
#' @param column Column of author identifiers. Defaults to `"author_ids"`, then `"authors"` for names
#'   if identifiers are unavailable. Spelling variants count separately.
#' @param sep Separator between identifiers.
#' @details P papers with at least one author, A distinct authors and H
#'   paper-author links satisfy P = A * (H/A) / (H/P). The three signed
#'   differences of logs add to the log change in P. Only recorded identities
#'   enter the calculation. Missing IDs and name collisions affect all terms.
#' @return A `scientometrics_result` with `workforce` (annual coverage,
#'   participation, team size and fractional papers per author, P/A)
#'   and `changes` (natural log contributions across consecutive years).
#'   `plot()` draws active authors.
#' @references Fanelli and Lariviere (2016), \doi{10.1371/journal.pone.0149504}.
#' @examples
#' field_workforce(learning_analytics)
#' @export
field_workforce <- function(data, column = NULL, sep = ";", span = NULL, drop = NULL, burn_in = 0) {
  d <- .fc_data(data, span, drop)
  burn <- .field_burn(d$PY, burn_in, drop)
  d <- .burn_rows(d, burn, d$PY)
  if (is.null(column)) column <- if ("author_ids" %in% names(d)) "author_ids" else "authors"
  links <- .fc_tokens(.fc_col(d, column), sep)
  if (!nrow(links)) .bad_input("no identified authors")
  year <- d$PY[links$paper]
  years <- sort(unique(d$PY))
  counts <- function(x) tabulate(match(x, years), nbins = length(years))
  P <- counts(year[!duplicated(links$paper)])
  A <- counts(year[.bb_first_of(year, links$key)])
  H <- counts(year)
  x <- data.frame(year = years, papers = counts(d$PY), eligible = P, authors = A, authorships = H,
                  links_per_author = H / ifelse(A > 0, A, NA), team_size = H / ifelse(P > 0, P, NA),
                  fractional_per_author = P / ifelse(A > 0, A, NA))
  delta <- function(v) ifelse(diff(years) == 1, diff(log(ifelse(v > 0, v, NA_real_))), NA_real_)
  changes <- data.frame(year = years[-1L], output = delta(P), participation = delta(A),
                        activity = delta(x$links_per_author), team_size = -delta(x$team_size))
  .bb_result(x, "workforce", "documents", "Active authors", list(tables = list(changes = changes, burn_in = burn)))
}

.bb_plot_workforce <- function(table, about) .fc_series(table$year, table$authors, about$title, "Authors")


#' Compare growth estimates across starting years
#'
#' Fit [field_growth()] over several reporting windows with the same end
#' year. Each row describes a different observation period. Choose the
#' periods from knowledge of coverage and the field's development.
#'
#' @inheritParams field_growth
#' @inheritParams field_periods
#' @param burn_in One or more initial periods to set aside. Use a numeric
#'   vector of year counts or fractions, a character vector such as
#'   `c("0%", "10%", "5 years", "mid")`, or a list of mixed settings.
#'   Each setting must leave at least three years with papers in at least two.
#'   With the default settings, infeasible windows are omitted with a warning.
#' @return A `scientometrics_result` with `sensitivity`, one row per setting, the first included year,
#'   fitted growth, compound annual growth and mean annual percentage change.
#'   All three rates are percentages. `plot()` shows fitted growth by starting year.
#' @examples
#' rates <- field_sensitivity(learning_analytics)
#' rates
#' @export
field_sensitivity <- function(data, year = "PY", drop_last = FALSE, span = NULL, drop = NULL,
                              burn_in = list(0, "10%", 5, "mid")) {
  if (!length(burn_in) || !is.null(dim(burn_in))) .bad_input("`burn_in` needs one or more settings")
  defaults <- missing(burn_in)
  full <- field_growth(data, year = year, drop_last = drop_last, span = span, drop = drop)
  annual <- full$fitted
  rows <- lapply(burn_in, function(setting) {
    if (defaults && .burn_count(setting, nrow(annual)) > nrow(annual) - 3L) return(NULL)
    burn <- .field_burn(annual$year, setting, drop)
    x <- .burn_rows(annual, burn)
    if (nrow(x) < 3L || sum(x$papers > 0L) < 2L) {
      if (defaults) return(NULL)
      .bad_input(sprintf("`burn_in` of %s must leave three years and papers in at least two", setting))
    }
    fit <- if (is.null(burn)) full else .bb_growth_counts(x$papers, x$year, 0.95)
    values <- stats::setNames(fit$growth$value, fit$growth$measure)
    data.frame(burn_in = as.character(setting), first_year = min(x$year),
               growth_percent_per_year = values[["growth_percent_per_year"]], cagr_percent = values[["cagr_percent"]],
               average_growth_percent = values[["average_growth_percent"]])
  })
  omitted <- vapply(rows, is.null, logical(1))
  if (any(omitted)) warning(sprintf("Insufficient years for burn_in = %s",
                                    paste(burn_in[omitted], collapse = ", ")), call. = FALSE)
  .bb_result(do.call(rbind, unname(rows)), "sensitivity", "documents", "Growth by starting year")
}

.bb_plot_sensitivity <- function(table, about) {
  ggplot2::ggplot(table, ggplot2::aes(x = .data$first_year, y = .data$growth_percent_per_year)) +
    ggplot2::geom_point(colour = .bb_palette[1L], size = 2.5) + .bb_theme() +
    .bb_year_axis(n = 6) + ggplot2::labs(title = about$title, x = "First year", y = "Annual growth (%)")
}
