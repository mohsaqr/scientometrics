# Preserve the population, calendar and reporting window of the source verb.
.fp_input <- function(data, measure, span, drop, burn_in) {
  if (!inherits(data, "scientometrics_result")) {
    if (!is.null(measure) && !identical(measure, "papers")) {
      .bad_input("for a bibliography use `measure = \"papers\"` or supply a trend result")
    }
    calendar <- .bb_growth_calendar(data, "PY", FALSE, span, drop, burn_in)
    burn <- calendar$burn
    annual <- calendar$annual
    return(list(years = data.frame(name = "Papers", year = annual$year, value = annual$papers),
                unit = "Papers", burn = burn))
  }
  if (!is.null(span) || !is.null(drop) || .burn_count(burn_in, 1) != 0) {
    .bad_input("set `span`, `drop` and `burn_in` in the original trend call")
  }
  about <- attr(data, "describe")
  if (about$kind %in% c("field_status", "keyword_status", "author_status")) {
    x <- data$years
    if (!is.null(measure)) x <- .bb_measured_rows(x, .bb_further(data), measure)
    years <- data.frame(name = x$indicator, year = x$year, value = x$value)
    unit <- "Indicator value"
  } else if (about$kind == "trend") {
    x <- .bb_main(data)
    production <- identical(about$what, "documents")
    measure <- measure %||% "papers"
    .bb_one_string(measure, "measure")
    units <- c(papers = "Papers", citations = "Citations per paper",
               percent = if (production) "Share of all papers (%)" else "Share of annual papers (%)")
    if (!production) units <- c(units, rank = "Place among the entries shown")
    if (!measure %in% names(units)) .bad_input(sprintf("`measure` must be one of %s", paste(names(units), collapse = ", ")))
    if (measure == "rank") x <- x[x$papers > 0, ]
    if (measure == "percent" && !production) {
      # A zero numerator is observable. A year with no denominator is a gap.
      if (!"empty_years" %in% names(about)) .bad_input("rerun the trend to identify years without papers")
      x <- x[!x$year %in% about$empty_years, ]
    }
    value <- if (measure == "citations") x$citations_per_paper else x[[measure]]
    years <- data.frame(name = x$name, year = x$year, value = value)
    unit <- units[[measure]]
  } else {
    .bad_input("supply a bibliography, a trend result or a field_production() result")
  }
  list(years = years, unit = unit, burn = data$burn_in)
}

# Each sequence consists of changes, so a motif of width k spans k+1 years.
# Count overlapping windows, but each name contributes to support only once.
.fp_motifs <- function(x, width, min_freq, min_support, motif) {
  end <- which(x$position > width)
  matches <- data.frame(name = x$name[end], from = x$year[end - width], to = x$year[end])
  matches$motif <- vapply(end, function(i) {
    paste(x$state[seq.int(i - width + 1, i)], collapse = " -> ")
  }, character(1))
  motifs <- unique(matches$motif)
  ids <- match(matches$motif, motifs)
  count <- tabulate(ids, nbins = length(motifs))
  present <- !duplicated(matches[c("name", "motif")])
  series <- tabulate(ids[present], nbins = length(motifs))
  eligible <- length(unique(matches$name))
  result <- data.frame(motif = motifs, count, series, eligible = rep(eligible, length(motifs)),
                       support = series / eligible)
  result <- result[count >= min_freq & result$support >= min_support, ]
  if (!is.null(motif)) result <- result[result$motif == motif, ]
  result <- result[order(-result$count, -result$series, result$motif, method = "radix"), ]
  matches <- matches[matches$motif %in% result$motif, ]
  rownames(result) <- rownames(matches) <- NULL
  list(motifs = result, matches = matches)
}

# Classify each year from a full local window of observations in this run.
# A reversal can conceal large opposing movements in a nearly flat slope.
.fp_phases <- function(y, window, tolerance) {
  n <- length(y)
  if (n < window) return(rep("unclassified", n))
  half <- (window - 1) / 2
  time <- seq_len(window) - half - 1
  weights <- time / sum(time^2)
  phase <- vapply(seq_len(n - window + 1L), function(start) {
    values <- y[start + seq_len(window) - 1L]
    moves <- diff(values)
    if (max(moves) > tolerance && min(moves) < -tolerance &&
        abs(values[window] - values[1L]) <= sum(abs(moves)) / 2) return("fluctuating")
    slope <- sum((values - values[1L]) * weights)
    if (abs(slope) <= tolerance) "flat" else if (slope > 0) "ascending" else "descending"
  }, character(1))
  phase[pmin(length(phase), pmax(1L, seq_len(n) - half))]
}

# Compete against both a constant and a linear trend. A change costs an
# extra parameter for the searched date in addition to the coefficients.
.fp_fit <- function(x, min_years, min_gain, window, tolerance) {
  y <- x$value
  n <- length(y)
  t <- seq_len(n) - 1
  flat <- all(y == y[1L])
  scale <- max(abs(y - y[1L]))
  z <- if (flat) numeric(n) else (y - y[1L]) / scale
  fit <- function(model, design, at = 0L) {
    m <- stats::lm.fit(design, z)
    rss <- sum(m$residuals^2)
    # Equal scores for numerically exact fits with the same complexity.
    score <- n * log(max(rss / n, .Machine$double.eps^2 * 100)) +
      (ncol(design) + (at > 0L)) * log(n)
    list(model = model, at = at, score = score, fitted = y[1L] + m$fitted.values * scale,
         b = unname(m$coefficients) * scale)
  }
  base <- fit("constant", matrix(1, n, 1))
  if (n >= 4L && !flat) {
    line <- fit("linear", cbind(1, t))
    if (line$score < base$score) base <- line
  }
  possible <- n >= 2 * min_years
  best <- base
  if (possible && !flat) {
    for (i in seq.int(min_years + 1, n - min_years + 1)) {
      step <- as.numeric(t >= t[i])
      for (candidate in list(fit("level", cbind(1, step), i),
                             fit("jump", cbind(1, t, step), i),
                             fit("slope", cbind(1, t, pmax(0, t - t[i])), i))) {
        if (candidate$score < best$score) best <- candidate
      }
    }
  }
  gain <- base$score - best$score
  if (gain < min_gain) best <- base
  i <- best$at
  slope <- if (best$model %in% c("linear", "jump", "slope")) best$b[2L] else 0
  after <- if (best$model == "slope") slope + best$b[3L] else slope
  jump <- switch(best$model, level = best$b[2L], jump = best$b[3L], 0)
  pattern <- if (n < 4L) "short" else if (flat) "flat" else switch(best$model,
    constant = "unclear",
    linear = if (slope > 0) "rising" else "falling",
    level = , jump = if (jump > 0) "step up" else "step down",
    slope = .fp_bend(slope, after))
  regime <- if (!possible) "short" else if (!i) "none" else if (best$model == "slope") "slope" else "level"
  summary <- data.frame(name = x$name[1L], from = x$year[1L], to = x$year[n], pattern,
                        regime, gain, model = best$model)
  changes <- if (i) {
    data.frame(name = x$name[1L], year = x$year[i], regime, before = slope, after, jump, gain, run = x$run[1L])
  }
  x$phase <- .fp_phases(y, window, tolerance)
  x$fitted <- if (n < 4L) NA_real_ else best$fitted
  x$period <- if (i) 1L + (seq_len(n) >= i) else 1L
  list(summary = summary, changes = changes, years = x)
}

.fp_bend <- function(before, after) {
  zero <- max(abs(before), abs(after)) * sqrt(.Machine$double.eps)
  if (abs(after) <= zero) return("levelling off")
  if (abs(before) <= zero) return(if (after > 0) "rise begins" else "fall begins")
  if (before > 0 && after < 0) return("peak")
  if (before < 0 && after > 0) return("trough")
  paste(if (abs(after) > abs(before)) "faster" else "slower", if (after > 0) "rise" else "fall")
}

#' Mine recurring annual movements and screen for a change of regime
#'
#' Follow annual output, the share of each entry in a trend, or a set of
#' indicators. Count consecutive changes and compare a constant or straight
#' line with a single change of level or slope in each uninterrupted run.
#' @param data A bibliography (annual paper counts), [field_production()],
#'   an entry trend such as [type_trends()] or [keyword_trends()], or a
#'   [field_trends()], [authorship_trends()] or [vocabulary_trends()] result.
#'   For a result, set `span`, `drop` and `burn_in` in the original call.
#' @param measure For entry trends, `"papers"` (default), `"percent"`, `"rank"` or
#'   `"citations"` (per paper). For field production the default is `"papers"`.
#'   For indicators, select one or more names or sections, as in [get_results()].
#' @param n Number of series to retain before mining, in the order of the input.
#'   Default `"all"`. Support is calculated among eligible retained series.
#' @param plot Draw the default figure with `TRUE`, or select `"phases"`,
#'   `"states"`, `"motifs"` or `"regimes"`.
#' @param width Number of successive annual movements in a motif, at least two.
#' @param tolerance Changes of at most this absolute magnitude are coded as flat.
#'   Measured in the original units, e.g. percentage points per year.
#'   Affects movement and phase labels. Regime estimates use the original values.
#' @param window Odd number of consecutive years for a local phase, at least
#'   three. This only affects the `phase` column of `years` and its plot.
#' @param motif Optional sequence to locate, e.g. `"up down"` or `"up -> down"`.
#'   Use two or more movements from `up`, `down` and `flat`. This sets `width`.
#' @param min_freq Minimum occurrences of a motif, including overlaps.
#'   Defaults to two for discovery and one for a specified `motif`.
#' @param min_support Minimum fraction of eligible series containing a motif.
#' @param min_years Minimum consecutive years per regime, at least three.
#'   As in [field_periods()], the change year starts the second period.
#' @param min_gain Minimum reduction in the Bayesian information criterion
#'   (BIC) to retain a change. The default of six is a screening choice.
#' @inheritParams field_periods
#' @details
#' A motif of width two uses three observations. Support counts each name
#' once across all runs. Its denominator includes only names with a run long
#' enough for one motif. Missing values and excluded years split runs.
#' A bibliography counts interior years without papers as zero between observed bounds.
#' A trend result uses its supplied years. Shares in years without any
#' papers are undefined. An entry absent in a year with papers has zero share.
#'
#' For each run of at least four years, compare an intercept with a straight
#' line by ordinary least squares. For every eligible first year of the new
#' regime also fit a step, a step with common slope and a continuous broken
#' line hinged at that year. Minimise `n log(RSS/n) + k log(n)`, counting
#' each coefficient and the searched date in `k`. The common variance term
#' cancels. Exact fits use a common numerical floor. Gain is the improvement
#' over the better unchanged model, bounded below by zero, before applying
#' `min_gain`. The earliest equally good date wins. Each year has equal
#' weight. This descriptive screen assumes independent errors with common
#' variance. Sparse counts, multiple searches, serial correlation or changing
#' coverage can produce misleading patterns. No significance test is implied.
#' For exponential growth in output, see [field_periods()].
#' @return A `scientometrics_result`. [get_results()] provides `patterns`
#'   (one row per run), `changes` (first year of each retained regime change,
#'   annual slopes on either side, fitted jump and BIC gain), `motifs`,
#'   `matches` (occurrences of retained motifs), `years` (observations,
#'   movements, fitted values and periods) and any `burn_in`. A short run
#'   has no direction below four observations and no regime search below
#'   twice `min_years`. Use `plot(x, combined = FALSE)` for separate panels.
#' @section Shading:
#' Use `plot(x, type = "phases")` for a black trace over local trend phases.
#' Each year uses a centred least-squares slope over `window` years. The
#' nearest complete window covers the ends of a run. Shorter runs are
#' unclassified. Slopes within `tolerance` of zero are flat. Other slopes
#' are ascending or descending. A window is labelled fluctuating instead if
#' both a rise and a fall exceed `tolerance` and its absolute net movement
#' is at most half the sum of absolute movements. This descriptive rule
#' highlights reversals. It does not test for a change in variance.
#' Bands meet halfway between adjacent years with different phases.
#'
#' Use `plot(x, type = "states")` to shade each annual movement by direction.
#' With `type = "motifs"` the bands cover retained matches, with a darker
#' shade where matches overlap. This is the default for a specified `motif`.
#' Otherwise `type = "regimes"` is the default. It shades the periods before
#' and after a selected change and adds the fitted line. The boundary is
#' the hinge year for a slope change and midway between observations for
#' a level change. Gaps remain unshaded in all three views.
#' @references
#' The distinction between sequence patterns and changes in a numeric
#' series follows the \CRANpkg{codyna} package. For structural breaks see
#' Bai and Perron (2003), \doi{10.1002/jae.659}.
#' @examples
#' types <- type_trends(learning_analytics, burn_in = "10%")
#' paths <- field_patterns(types, measure = "percent", tolerance = 1)
#' movements <- get_results(paths, table = "motifs")
#' movements
#' @export
field_patterns <- function(data, n = "all", measure = NULL, width = 2, tolerance = 0, window = 3,
                           motif = NULL, min_freq = NULL, min_support = 0, min_years = 4, min_gain = 6,
                           span = NULL, drop = NULL, burn_in = 0) {
  if (!is.null(motif)) {
    .bb_one_string(motif, "motif")
    states <- strsplit(trimws(gsub("->", " ", motif, fixed = TRUE)), "[[:space:]]+")[[1L]]
    if (length(states) < 2L || !all(states %in% c("up", "flat", "down"))) {
      .bad_input("`motif` needs at least two movements, such as 'up down'")
    }
    if (!missing(width)) .bb_whole(width, "width", 2)
    if (!missing(width) && width != length(states))
      .bad_input("`width` must agree with the number of movements in `motif`")
    width <- length(states)
    motif <- paste(states, collapse = " -> ")
  }
  if (is.null(min_freq)) min_freq <- if (is.null(motif)) 2 else 1
  limit <- .bb_n(n)
  .bb_whole(width, "width", 2)
  .bb_whole(min_freq, "min_freq")
  .bb_whole(min_years, "min_years", 3)
  if (!.bb_is_whole(window, 3, .Machine$integer.max) || window %% 2 != 1) {
    .bad_input("`window` must be an odd whole number of years, at least three")
  }
  check <- function(value, name, limit = Inf) {
    if (!is.numeric(value) || length(value) != 1L || !is.finite(value) || value < 0 || value > limit) {
      .bad_input(sprintf("`%s` must be a non-negative number%s", name, if (limit == 1) " at most one" else ""))
    }
  }
  check(tolerance, "tolerance")
  check(min_gain, "min_gain")
  check(min_support, "min_support", 1)
  input <- .fp_input(data, measure, span, drop, burn_in)
  x <- input$years
  x <- x[is.finite(x$value), ]
  x <- x[x$name %in% .bb_head(unique(x$name), limit), ]
  if (!nrow(x)) .bad_input("no finite annual values for this measure")
  x$run <- .ft_runs(x$name, x$year)
  x <- x[order(x$run, x$year), ]
  x$position <- sequence(tabulate(x$run))
  delta <- c(0, diff(x$value))
  x$state <- ifelse(x$position == 1L, "start",
                    ifelse(abs(delta) <= tolerance, "flat", ifelse(delta > 0, "up", "down")))
  found <- .fp_motifs(x, width, min_freq, min_support, motif)
  x$position <- NULL
  runs <- lapply(split(x, x$run), .fp_fit, min_years = min_years, min_gain = min_gain,
                 window = window, tolerance = tolerance)
  bind <- function(key) {
    joined <- do.call(rbind, unname(lapply(runs, `[[`, key)))
    if (!is.null(joined)) rownames(joined) <- NULL
    joined
  }
  changes <- bind("changes")
  if (is.null(changes)) {
    changes <- data.frame(name = character(), year = numeric(), regime = character(), before = numeric(),
                          after = numeric(), jump = numeric(), gain = numeric(), run = integer())
  }
  tables <- c(found, list(changes = changes, years = bind("years"), burn_in = input$burn))
  .bb_result(bind("summary"), "patterns", "documents", "Annual patterns and possible regime changes",
             list(unit = input$unit, motif = motif, tables = tables))
}

# Movement bands join adjacent observations. Each match covers [from, to)
# on this time axis, so touching windows share a point but no movement.
.fp_bands <- function(x, type, changes, matches) {
  ends <- which(duplicated(x$path))
  bands <- data.frame(name = x$name[ends], xmin = x$year[ends] - 1, xmax = x$year[ends])
  if (type == "phases") {
    bands <- data.frame(name = x$name, xmin = x$year, xmax = x$year, band = x$phase)
    bands$xmin[ends] <- x$year[ends] - 0.5
    bands$xmax[ends - 1L] <- x$year[ends] - 0.5
    bands <- bands[bands$xmax > bands$xmin, ]
  } else if (type == "states") {
    bands$band <- x$state[ends]
  } else if (type == "motifs") {
    hits <- integer(nrow(bands))
    by_name <- split(matches, matches$name)
    for (at in split(seq_len(nrow(bands)), bands$name, drop = TRUE)) {
      windows <- by_name[[as.character(bands$name[at[1L]])]]
      hits[at] <- findInterval(bands$xmin[at], sort(windows$from)) -
        findInterval(bands$xmin[at], sort(windows$to))
    }
    bands$band <- ifelse(hits > 1L, "overlap", "single")
    bands <- bands[hits > 0L, ]
  } else {
    # Only shade runs for which a change was retained. A level jump
    # falls between two measurements, a hinge on the shared point.
    id <- match(x$run, changes$run)
    bands <- data.frame(name = x$name, xmin = x$year, xmax = x$year,
                        band = ifelse(x$period == 1L, "before", "after"))
    bands$xmin[ends] <- x$year[ends] - 0.5
    bands$xmax[ends - 1L] <- x$year[ends] - 0.5
    hinge <- ends[x$year[ends] == changes$year[id[ends]] & x$run[ends] %in%
                    changes$run[changes$regime == "slope"]]
    bands$xmin[hinge] <- x$year[hinge]
    bands$xmax[hinge - 1L] <- x$year[hinge]
    bands <- bands[!is.na(id) & bands$xmax > bands$xmin, ]
  }
  # Draw each contiguous band once to avoid hairline seams in vector output.
  if (!nrow(bands)) return(bands)
  adjacent <- bands$name[-1L] == bands$name[-nrow(bands)] &
    bands$band[-1L] == bands$band[-nrow(bands)] & bands$xmin[-1L] == bands$xmax[-nrow(bands)]
  merged <- bands[c(TRUE, !adjacent), ]
  merged$xmax <- bands$xmax[c(!adjacent, TRUE)]
  merged
}

.bb_plot_patterns <- function(table, about, type = NULL) {
  type <- type %||% if (is.null(about$motif)) "regimes" else "motifs"
  .bb_one_string(type, "type")
  if (!type %in% c("phases", "states", "motifs", "regimes")) {
    .bad_input("`type` must be 'phases', 'states', 'motifs' or 'regimes' for field_patterns()")
  }
  x <- about$tables$years
  x <- x[x$name %in% table$name, ]
  if (!nrow(x)) .no_figure("no observations for these series and years")
  changes <- about$tables$changes
  changes <- changes[changes$name %in% x$name, ]
  keys <- unique(table$name)
  labels <- keys
  if (about$case == "title") {
    if (about$unit == "Indicator value") labels <- gsub("_", " ", keys, fixed = TRUE)
    labels <- .bb_title_case(labels)
    if (anyDuplicated(labels)) labels <- keys
  }
  x$name <- factor(x$name, levels = keys, labels = labels)
  changes$name <- factor(changes$name, levels = keys, labels = labels)
  matches <- about$tables$matches
  matches$name <- factor(matches$name, levels = keys, labels = labels)
  x$path <- .ft_runs(x$run, x$year)
  bands <- .fp_bands(x, type, changes, matches)
  jumps <- changes[changes$regime == "level", ]
  step <- x$period == 2L & x$run %in% jumps$run
  x$group <- .ft_runs(interaction(x$run, step, drop = TRUE), x$year)
  g <- ggplot2::ggplot(x, ggplot2::aes(x = .data$year, y = .data$value))
  if (nrow(bands)) {
    colours <- c(ascending = "#81CFB5", descending = "#FF9D78", flat = "#A4B5D9",
                 fluctuating = "#E69CCA", unclassified = "#E5E7EB",
                 up = "#BCE6CE", down = "#FFCCB7",
                 single = "#FFE1A8", overlap = "#F5A661", before = "#C2E8CF", after = "#DBD5F1")
    labels <- c(ascending = "Ascending", descending = "Descending", flat = "Flat",
                fluctuating = "Fluctuating", unclassified = "Unclassified", up = "Rise", down = "Fall", single = "One match",
                overlap = "Overlapping matches", before = "Before change", after = "After change")
    g <- g + ggplot2::geom_rect(data = bands, inherit.aes = FALSE,
                               ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, fill = .data$band),
                               ymin = -Inf, ymax = Inf, alpha = 0.8) +
      ggplot2::scale_fill_manual(values = colours, limits = function(present) intersect(names(labels), present),
                                 labels = labels, name = if (type == "phases") "Phase" else NULL)
  }
  # A point isolated by a gap has no line segment.
  connected <- function(id) duplicated(id) | duplicated(id, fromLast = TRUE)
  observed <- x[connected(x$path), ]
  if (type == "phases") {
    if (nrow(observed)) {
      g <- g + ggplot2::geom_line(data = observed, ggplot2::aes(group = .data$path),
                                  colour = "black", linewidth = 0.75, linejoin = "round")
    }
    isolated <- x[!connected(x$path), ]
    if (nrow(isolated)) g <- g + ggplot2::geom_point(data = isolated, colour = "black")
    return(g + .bb_panels(scales = "free_y", width = 32L) +
             .bb_year_axis(n = 6, expand = ggplot2::expansion(mult = 0.025)) +
             .bb_theme() + ggplot2::theme(legend.position = "right",
                strip.text = ggplot2::element_text(hjust = 0, face = "bold"),
                panel.grid.major = ggplot2::element_line(colour = "#E9E9E9", linewidth = 0.35)) +
             ggplot2::labs(x = "Year", y = about$unit))
  }
  if (nrow(observed)) {
    g <- g + ggplot2::geom_line(data = observed, ggplot2::aes(group = .data$path),
                                colour = if (type == "regimes") "#718096" else "#20364A",
                                linewidth = if (type == "regimes") 0.55 else 0.9)
  }
  if (type == "regimes") {
    lines <- x[is.finite(x$fitted) & connected(x$group), ]
    if (nrow(lines)) {
      g <- g + ggplot2::geom_line(data = lines, ggplot2::aes(y = .data$fitted, group = .data$group),
                                  linewidth = 1, colour = .bb_palette[1L])
    }
  }
  g + ggplot2::geom_point(size = 2.4, shape = 21, fill = "#172E42", colour = "white", stroke = 0.5) +
    .bb_panels(scales = "free_y", width = 24L) + .bb_year_axis(n = 4) + .bb_theme() +
    ggplot2::theme(legend.position = "bottom", panel.grid.major.x = ggplot2::element_blank()) +
    ggplot2::labs(title = about$title, x = NULL, y = about$unit,
                  caption = if (type == "motifs") about$motif)
}
