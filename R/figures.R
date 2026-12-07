# Figures beyond the default of each result: the kinds of the litReview package
# (Lopez-Pernas) for a ranking and for two fields, and the figures of the venues
# chapter of the computing education research book (Apiola, Lopez-Pernas & Saqr,
# 2023): lines with the citations as white bubbles, and the contrast of two groups
# by the residuals of their table.

.bb_diverging <- c(low = "#D33F6A", high = "#4A6FE3")

# ---- a ranking as a marimekko or a waffle --------------------------------------

# The tiles of a marimekko: the first value takes its share of the longer side of
# the space, and the rest are laid out in what is left (the layout of Nestimate's
# plot of state frequencies). One row per value: xmin, xmax, ymin, ymax.
.bb_tiles <- function(values, x = 0, y = 0, width = 1, height = 1) {
  if (length(values) == 1L) return(data.frame(xmin = x, xmax = x + width, ymin = y, ymax = y + height))
  share <- values[1L] / sum(values)
  if (width >= height) {
    first <- data.frame(xmin = x, xmax = x + width * share, ymin = y, ymax = y + height)
    rest <- .bb_tiles(values[-1L], x + width * share, y, width * (1 - share), height)
  } else {
    first <- data.frame(xmin = x, xmax = x + width, ymin = y, ymax = y + height * share)
    rest <- .bb_tiles(values[-1L], x, y + height * share, width, height * (1 - share))
  }
  rbind(first, rest)
}

# Black or white, whichever reads on a fill.
.bb_on_fill <- function(fill) {
  rgb <- grDevices::col2rgb(fill) / 255
  ifelse(0.299 * rgb[1L, ] + 0.587 * rgb[2L, ] + 0.114 * rgb[3L, ] > 0.6, "#000000", "#FFFFFF")
}

# A marimekko: a tile per entry, its area the entry's share of the appearances
# shown, with the share (or the count) written in it.
# The parts of a figure of shares, one ranking or one per period. A table by period keeps the `most` entries
# most frequent over all its periods and gathers the rest as "Other", so that a part has the same number and
# the same Okabe-Ito colour in every panel. Each part is numbered; the number is written on the figure and in
# the legend, so that no part is told apart by colour alone. Shares are of the entries the table holds.
.bb_share_parts <- function(table, most) {
  periodic <- "period" %in% names(table)
  if (!periodic) {
    # Every entry of the result is in the figure: the `most` most frequent each as a part of its own, the
    # others together as one part, "Other", named with how many they are.
    own <- seq_len(nrow(table)) <= most
    rest <- sum(!own)
    other <- sprintf("Other: %d entries", rest)
    parts <- data.frame(period = factor(""), name = c(as.character(table$name[own]), if (rest > 0L) other),
                        papers = c(table$papers[own], if (rest > 0L) sum(table$papers[!own])), stringsAsFactors = FALSE)
    levels <- parts$name
    colours <- c(.bb_palette[c(1, 4, 3, 6, 5, 2, 7, 9)][seq_len(sum(own))], if (rest > 0L) .bb_palette[8L])
  } else {
    totals <- vapply(split(table$papers, table$name), sum, numeric(1))
    first_seen <- match(names(totals), table$name)
    kept <- names(totals)[order(-totals, first_seen)][seq_len(min(most, length(totals)))]
    named <- ifelse(table$name %in% kept, as.character(table$name), "Other")
    period <- factor(table$period, levels = unique(table$period))
    parts <- stats::aggregate(list(papers = table$papers), list(period = period, name = named), sum)
    levels <- c(kept, if ("Other" %in% named) "Other")
    colours <- c(.bb_palette[c(1, 4, 3, 6, 5, 2, 7, 9)][seq_along(kept)], if ("Other" %in% named) .bb_palette[8L])
  }
  parts$number <- match(parts$name, levels)
  parts <- parts[order(parts$period, parts$number), , drop = FALSE]
  parts$share <- parts$papers / stats::ave(parts$papers, parts$period, FUN = sum)
  # One ranking: the legend gives each part's papers too; across periods they differ, and the figure shows them.
  counts <- if (!periodic) sprintf(" (%s)", trimws(format(parts$papers, big.mark = ","))) else ""
  legend <- sprintf("%d %s%s", seq_along(levels), .bb_short(levels, 34L), counts)
  parts$part <- factor(legend[parts$number], levels = legend)
  rownames(parts) <- NULL
  list(parts = parts, colours = stats::setNames(colours, legend), periodic = periodic)
}

.bb_plot_marimekko <- function(table, about, label = "percent") {
  wide <- 2.2
  shared <- .bb_share_parts(table, 8L)
  tiles <- do.call(rbind, lapply(split(shared$parts, shared$parts$period, drop = TRUE),
                                 \(one) cbind(one, .bb_tiles(one$papers, width = wide))))
  across <- tiles$xmax - tiles$xmin
  up <- tiles$ymax - tiles$ymin
  value <- switch(label, percent = sprintf("%.1f%%", 100 * tiles$share),
                  count = trimws(format(tiles$papers, big.mark = ",")), none = "")
  tiles$written <- if (label == "none") as.character(tiles$number) else sprintf("%d\n%s", tiles$number, value)
  # A tile too small for its label carries its number alone, or nothing.
  small <- pmax(across, up) < 0.2 | pmin(across, up) < 0.07
  tiles$written[small] <- ifelse(pmin(across, up)[small] >= 0.04, as.character(tiles$number[small]), "")
  fill <- shared$colours[as.character(tiles$part)]
  ggplot2::ggplot(tiles) +
    ggplot2::geom_rect(ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = .data$ymin, ymax = .data$ymax,
                                    fill = .data$part), colour = "white", linewidth = .bb_lw(0.9)) +
    ggplot2::geom_text(ggplot2::aes(x = (.data$xmin + .data$xmax) / 2, y = (.data$ymin + .data$ymax) / 2,
                                    label = .data$written), angle = ifelse(up > across & !small, 90, 0),
                       colour = .bb_on_fill(fill), size = 3.1, lineheight = 0.9) +
    (if (shared$periodic) ggplot2::facet_wrap(ggplot2::vars(.data$period))) +
    ggplot2::scale_fill_manual(values = shared$colours, name = NULL, drop = FALSE) +
    ggplot2::guides(fill = ggplot2::guide_legend(ncol = 3L, byrow = TRUE)) +
    ggplot2::coord_fixed(expand = FALSE) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    ggplot2::theme_void(base_size = 12) +
    ggplot2::theme(legend.position = "bottom", plot.title.position = "plot",
                   plot.title = ggplot2::element_text(margin = ggplot2::margin(0, 0, 6, 0)),
                   plot.margin = ggplot2::margin(6, 6, 6, 6), legend.key.size = ggplot2::unit(4.5, "mm"))
}

# A hundred squares, each one in a hundred of the appearances of the entries shown.
# A hundred squares shared among the parts (largest remainders, so that they add to a hundred), one waffle per
# period for a table by period. The first square of each part carries its number, which the legend repeats.
.bb_plot_waffle <- function(table, about) {
  shared <- .bb_share_parts(table, 8L)
  grid <- do.call(rbind, lapply(split(shared$parts, shared$parts$period, drop = TRUE), \(one) {
    exact <- 100 * one$share
    squares <- floor(exact)
    extra <- order(-(exact - squares), seq_along(exact))[seq_len(100L - sum(squares))]
    squares[extra] <- squares[extra] + 1L
    cells <- data.frame(period = rep(one$period, squares), part = rep(one$part, squares),
                        number = rep(one$number, squares),
                        column = (seq_len(100L) - 1L) %/% 10L + 1L, row = (seq_len(100L) - 1L) %% 10L + 1L)
    cells$written <- ifelse(!duplicated(cells$part), as.character(cells$number), "")
    cells
  }))
  ggplot2::ggplot(grid, ggplot2::aes(x = .data$column, y = .data$row, fill = .data$part)) +
    ggplot2::geom_tile(colour = "white", linewidth = .bb_lw(0.8)) +
    ggplot2::geom_text(ggplot2::aes(label = .data$written), colour = .bb_on_fill(shared$colours[as.character(grid$part)]),
                       size = 2.8) +
    (if (shared$periodic) ggplot2::facet_wrap(ggplot2::vars(.data$period))) +
    ggplot2::scale_y_reverse() +
    ggplot2::coord_equal() +
    ggplot2::scale_fill_manual(values = shared$colours, name = NULL, drop = FALSE) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    ggplot2::theme_void(base_size = 12) +
    ggplot2::theme(legend.position = if (shared$periodic) "bottom" else "right", plot.title.position = "plot")
}

# ---- a trend with its citations ---------------------------------------------------

# A line per entry and, on every year with papers, a white bubble sized by the
# citations of that year's papers (venues chapter, Figs. 1, 7 and 8).
.bb_plot_trend_citations <- function(table, about, measure) {
  if (!any(!is.na(table$citations_per_paper))) .bad_input("type = \"citations\" needs citation counts in the data")
  axis <- .bb_trend_axis(table, measure)
  table$name <- .bb_trend_names(table)
  table$value <- axis$value
  table$citations <- table$citations_per_paper * table$papers
  entries <- levels(table$name)
  if (length(entries) > 8L) .bad_input("type = \"citations\" draws at most 8 entries; run the trends with `n` of 8 or fewer")
  marked <- table[table$papers > 0L & !is.na(table$citations), ]
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$value)) +
    ggplot2::geom_line(ggplot2::aes(colour = .data$name, linetype = .data$name), linewidth = .bb_lw(0.8), na.rm = TRUE) +
    ggplot2::geom_point(data = marked, ggplot2::aes(size = .data$citations, colour = .data$name), shape = 21, fill = "white",
                        stroke = .bb_lw(0.7), na.rm = TRUE) +
    ggplot2::scale_size_area(max_size = .bb_lw(7), name = "Citations", labels = \(v) format(v, big.mark = ",")) +
    ggplot2::scale_colour_manual(values = .bb_palette[seq_along(entries)], name = NULL) +
    ggplot2::scale_linetype_discrete(name = NULL) +
    ggplot2::guides(colour = ggplot2::guide_legend(ncol = 2L), linetype = ggplot2::guide_legend(ncol = 2L)) +
    axis$scale + .bb_year_axis(n = 5L) +
    ggplot2::labs(title = about$title, x = NULL, y = axis$title) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top", legend.box = "vertical", legend.margin = ggplot2::margin(0, 0, 0, 0),
                   legend.key.width = ggplot2::unit(9, "mm"))
}

# ---- two fields ---------------------------------------------------------------------

# Two fields drawn as `type`: the bubble matrix, a heatmap, stacked bars, or the
# contrast of the groups by the residuals of the table.
.bb_plot_cooccurrence_as <- function(table, about, type, label = "percent") {
  types <- c("matrix", "heatmap", "stacked", "contrast", "rose", "marimekko")
  if (!(is.character(type) && length(type) == 1L && type %in% types)) {
    .bad_input(sprintf("`type` must be one of %s for this result", paste(dQuote(types, FALSE), collapse = ", ")))
  }
  switch(type, matrix = .bb_plot_cooccurrence(table, about), heatmap = .bb_plot_heatmap(table, about),
         stacked = .bb_plot_stacked(table, about), contrast = .bb_plot_contrast(table, about),
         rose = .bb_plot_rose(table, about), marimekko = .bb_plot_marimekko_by(table, about, label))
}

# Two things as a marimekko: a column per group, as wide as the group's papers,
# cut by the entries in the same order in every column. The share of an entry
# within its column (or its papers) is written in the tiles large enough for it.
.bb_plot_marimekko_by <- function(table, about, label = "percent") {
  # Six entries at most, the most frequent: more than that and the columns are a
  # pile of slivers. The shares are then among the entries drawn.
  table <- .bb_ordered(.bb_room(table, entries = 6L))
  entries <- rev(levels(table$name))
  groups <- levels(table$by)
  table$name <- factor(table$name, levels = entries)
  table <- table[order(table$by, table$name), ]
  held <- tapply(table$papers, table$by, sum)[groups]
  right <- cumsum(held) / sum(held)
  left <- right - held / sum(held)
  group <- match(table$by, groups)
  table$share <- table$papers / held[group]
  # Stacked from the top: the most frequent entry first.
  table$top <- 1 - (stats::ave(table$share, table$by, FUN = cumsum) - table$share)
  table$xmin <- left[group]
  table$xmax <- right[group]
  table$ymin <- table$top - table$share
  table$written <- switch(label, percent = sprintf("%.0f%%", 100 * table$share),
                          count = trimws(format(table$papers, big.mark = ",")), none = "")
  # A label is written only in a tile with room to spare around it: an eighth of
  # the height and a twentieth of the width.
  table$written[(table$xmax - table$xmin) < 0.05 | table$share < 0.125] <- ""
  colours <- .bb_many_colours(length(entries))
  ggplot2::ggplot(table) +
    ggplot2::geom_rect(ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = .data$ymin, ymax = .data$top,
                                    fill = .data$name), colour = "white", linewidth = .bb_lw(0.9)) +
    ggplot2::geom_text(ggplot2::aes(x = (.data$xmin + .data$xmax) / 2, y = (.data$ymin + .data$top) / 2,
                                    label = .data$written), colour = .bb_on_fill(colours[as.integer(table$name)]),
                       size = 2.6) +
    ggplot2::scale_fill_manual(values = colours, name = NULL, labels = \(name) .bb_short(name, 52L), drop = FALSE) +
    ggplot2::guides(fill = ggplot2::guide_legend(ncol = 2L, byrow = TRUE)) +
    ggplot2::scale_x_continuous(breaks = (left + right) / 2, labels = .bb_short(groups, 16L), expand = c(0, 0),
                                guide = ggplot2::guide_axis(check.overlap = TRUE)) +
    ggplot2::scale_y_continuous(expand = c(0, 0), labels = NULL, breaks = NULL) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "bottom", panel.grid = ggplot2::element_blank(),
                   legend.margin = ggplot2::margin(8, 0, 0, 0))
}

# The colours of `n` entries: the palette for nine or fewer; beyond nine, where the
# palette runs out, as many hues of equal lightness.
.bb_many_colours <- function(n) {
  if (n <= 9L) return(.bb_palette[c(1, 4, 3, 6, 5, 2, 7, 8, 9)][seq_len(n)])
  # Taken in strides around the circle of hues, alternately dark and light, so that
  # two entries side by side are far apart in colour.
  hues <- grDevices::hcl(h = seq(15, 375, length.out = n + 1L)[seq_len(n)], c = 75, l = rep(c(45, 70), length.out = n))
  # A stride that shares no divisor with `n` visits every hue once.
  shares_none <- \(k) !any(n %% seq.int(2L, k) == 0L & k %% seq.int(2L, k) == 0L)
  stride <- utils::head(Filter(shares_none, seq.int(max(2L, n %/% 3L), n - 1L)), 1L)
  hues[((seq_len(n) - 1L) * stride) %% n + 1L]
}

# A rose for each group: a wedge per entry whose area is the entry's share of the
# group's papers (the radius is its square root, as in Nightingale's rose), the
# same entry at the same angle and in the same colour in every rose, on one scale.
.bb_plot_rose <- function(table, about) {
  # Nine roses of nine wedges at most: three rows of three, each large enough to read.
  table <- .bb_ordered(.bb_room(table, entries = 9L, groups = 9L))
  entries <- rev(levels(table$name))
  table$name <- factor(table$name, levels = entries)
  table$group <- .bb_short_factor(table$by, 34L)
  # The share of each entry among the entries drawn for its group.
  table$percent_by <- 100 * table$papers / stats::ave(table$papers, table$by, FUN = sum)
  ggplot2::ggplot(table, ggplot2::aes(x = .data$name, y = .data$percent_by, fill = .data$name)) +
    ggplot2::geom_col(width = 0.9) +
    ggplot2::coord_polar(theta = "x") +
    ggplot2::scale_x_discrete(drop = FALSE) +
    ggplot2::scale_y_sqrt() +
    ggplot2::scale_fill_manual(values = .bb_many_colours(length(entries)), name = NULL, drop = FALSE,
                               labels = \(name) .bb_short(name, 40L)) +
    ggplot2::facet_wrap(ggplot2::vars(.data$group), ncol = 3L, strip.position = "bottom",
                        labeller = ggplot2::label_wrap_gen(width = 18L)) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    ggplot2::theme_void(base_size = 12) +
    ggplot2::theme(legend.position = "right", plot.title.position = "plot",
                   strip.text = ggplot2::element_text(face = "bold", margin = ggplot2::margin(1, 0, 6, 0)),
                   strip.clip = "off", legend.key.size = ggplot2::unit(4, "mm"),
                   panel.spacing = ggplot2::unit(2, "mm"))
}

# A factor with its levels shortened to `width`. Two levels with one beginning are told apart by a number.
.bb_short_factor <- function(values, width) {
  levels(values) <- make.unique(.bb_short(levels(values), width), sep = " ")
  values
}

# The table cut to what a figure has room for: its `entries` most frequent entries
# and its `groups` most frequent groups (all of them when NULL).
.bb_room <- function(table, entries = NULL, groups = NULL) {
  most <- \(key, n) names(utils::head(sort(tapply(table$papers, key, sum), decreasing = TRUE), n))
  if (!is.null(entries)) table <- table[table$name %in% most(table$name, entries), ]
  if (!is.null(groups)) table <- table[table$by %in% most(table$by, groups), ]
  table
}

# The rows and columns in the order of their papers, most first.
.bb_ordered <- function(table) {
  by_papers <- \(key) names(sort(tapply(table$papers, key, sum), decreasing = TRUE))
  table$name <- factor(table$name, levels = rev(by_papers(table$name)))
  # Groups that are numbers (years) keep their own order; any other, most papers first.
  values <- unique(as.character(table$by))
  # as.numeric() warns on a group that is not a number: here that warning is the answer, not a fault.
  numbered <- suppressWarnings(as.numeric(values))
  table$by <- factor(table$by, levels = if (!anyNA(numbered)) values[order(numbered)] else by_papers(table$by))
  table
}

.bb_plot_heatmap <- function(table, about) {
  table <- .bb_ordered(table)
  ggplot2::ggplot(table, ggplot2::aes(x = .data$by, y = .data$name, fill = .data$papers)) +
    ggplot2::geom_tile(colour = "white", linewidth = .bb_lw(0.6)) +
    ggplot2::scale_fill_gradient(low = "#F2F7FB", high = .bb_palette[1L], name = "Papers") +
    ggplot2::scale_x_discrete(position = "top", labels = \(name) .bb_short(name, 28L)) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 42L)) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   legend.position = "right",
                   axis.text.x.top = ggplot2::element_text(angle = 45, hjust = 0, vjust = 0))
}

# A bar per entry, cut by the second field.
.bb_plot_stacked <- function(table, about) {
  # Eight groups at most, the most frequent: as many as the bars tell apart.
  table <- .bb_ordered(.bb_room(table, groups = 8L))
  groups <- levels(table$by)
  table$percent_name <- 100 * table$papers / stats::ave(table$papers, table$name, FUN = sum)
  table$group <- .bb_short_factor(table$by, 30L)
  table$share <- table$percent_name
  ggplot2::ggplot(table, ggplot2::aes(x = .data$share, y = .data$name, fill = .data$group)) +
    ggplot2::geom_col(width = 0.75, colour = "white", linewidth = .bb_lw(0.4)) +
    ggplot2::scale_fill_manual(values = .bb_palette[c(1, 4, 3, 6, 5, 2, 8, 9)][seq_along(groups)], name = NULL) +
    ggplot2::scale_x_continuous(expand = c(0, 0), labels = \(v) paste0(v, "%")) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 42L)) +
    ggplot2::labs(title = about$title, x = "Share of the entry's papers among the groups shown", y = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top", panel.grid.major.y = ggplot2::element_blank())
}

# The contrast of the groups: what each entry has more of, or less of, than the
# table as a whole leads one to expect (venues chapter, Fig. 2). With two groups,
# a bar to each side for the share of the group's papers; with more, a tile each.
# The colour is the residual; the numbers are in the table, not in the figure.
.bb_plot_contrast <- function(table, about) {
  table <- .bb_ordered(table)
  groups <- levels(table$by)
  limit <- max(abs(table$residual), na.rm = TRUE)
  colours <- ggplot2::scale_fill_gradient2(low = .bb_diverging[["low"]], mid = "white", high = .bb_diverging[["high"]],
                                           midpoint = 0, limits = c(-limit, limit), name = "Residual")
  if (length(groups) != 2L) {
    return(ggplot2::ggplot(table, ggplot2::aes(x = .data$by, y = .data$name, fill = .data$residual)) +
             ggplot2::geom_tile(colour = "white", linewidth = .bb_lw(0.6)) +
             colours +
             ggplot2::scale_x_discrete(position = "top", labels = \(name) .bb_short(name, 28L)) +
             ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 42L)) +
             ggplot2::labs(title = about$title, x = NULL, y = NULL) +
             .bb_theme() +
             ggplot2::theme(panel.grid = ggplot2::element_blank(), legend.position = "right",
                            axis.text.x.top = ggplot2::element_text(angle = 45, hjust = 0, vjust = 0)))
  }
  left <- table$by == groups[1L]
  table$side <- ifelse(left, -table$percent_by, table$percent_by)
  widest <- max(abs(table$side))
  ggplot2::ggplot(table, ggplot2::aes(x = .data$side, y = .data$name, fill = .data$residual)) +
    ggplot2::geom_col(width = 0.75, colour = "#000000", linewidth = .bb_lw(0.2)) +
    ggplot2::geom_vline(xintercept = 0, linewidth = .bb_lw(0.4)) +
    colours +
    ggplot2::scale_x_continuous(limits = c(-1.05, 1.05) * widest, labels = \(v) paste0(abs(v), "%")) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 42L)) +
    ggplot2::labs(title = about$title,
                  x = sprintf("%s  |  %s", .bb_short(groups[1L], 30L), .bb_short(groups[2L], 30L)), y = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "right", panel.grid.major.y = ggplot2::element_blank())
}

# ---- combinations -------------------------------------------------------------------

#' Count the papers that carry each combination of the most frequent entries
#'
#' @description
#' `keyword_combinations()` counts the papers that carry each combination of the most
#' frequent entries of a field: the keywords used together, the countries
#' that publish together. Where [keyword_cooccurrence()] crosses two fields and a
#' network counts pairs, this counts whole sets, so that three keywords used
#' together on a paper are one combination, not three pairs. `plot()` draws
#' the result as bars over a matrix of dots (an UpSet plot; Lex et al.,
#' 2014).
#'
#' @details
#' The `entries` entries on most papers are followed. A paper's combination is the
#' set of followed entries it carries, whatever else it carries; a paper
#' with none of them is not counted. A combination of one entry is a paper
#' with that entry and none of the other followed ones. Each counted paper
#' is in exactly one combination, so `papers` adds to the papers with a
#' followed entry (before `n` cuts the table). Combinations are ranked by
#' their papers; among equals the smaller combination comes first, then the
#' one of the more frequent entries.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame.
#' @param n How many combinations to return, most papers first: a whole number
#'   of 1 or more, or `Inf` or `"all"` for every one. Default 20. Until 0.2.2
#'   this was `top`, and `n` was what `entries` is now.
#' @param entries How many of the most frequent entries are followed: a whole
#'   number of 2 or more, or `Inf` or `"all"`. Default 8, the rows a figure of
#'   dots under the bars still reads well with.
#' @param column A column to count in place of the field's own. Default
#'   `NULL`.
#' @param sep The separator of the entries of a paper. Default `";"`.
#' @param span The years to count, the first and the last. Default `NULL`:
#'   all.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#' @param remove Values left out of the count, as in [keyword_descriptives()]. Default
#'   `NULL`.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top` for `n`. A call that gives
#'   `top` is read as it was written: its `n`, if any, is the present `entries`.
#'   Any other argument is refused.
#'
#' @return A `scientometrics_result`. Its table,
#'   `get_results(x, "combinations")` (or `as.data.frame(x)`), has one row per
#'   combination, most papers first: `rank` (ties share the lowest rank),
#'   `combination` (the entries, joined by `" + "`, most frequent first),
#'   `entries` (how many), `papers` and `percent_papers` (of all the papers of
#'   `data`, with or without a followed entry). `plot(x)` draws it.
#'
#'   Raises `scientometrics_bad_input` for a bad `data`, `entries` below 2, a bad
#'   `n` or `sep`, no paper in `span`, and a field or column that is not in
#'   the data.
#'
#' @references
#' Lex, A., Gehlenborg, N., Strobelt, H., Vuillemot, R., & Pfister, H.
#' (2014). UpSet: Visualization of intersecting sets. *IEEE Transactions on
#' Visualization and Computer Graphics*, 20(12), 1983-1992.
#' \doi{10.1109/TVCG.2014.2346248}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   keywords = c("MOOC; Chatbot", "MOOC", "Chatbot; MOOC; Feedback", "Feedback", "MOOC; Chatbot"),
#'   year = 2019:2023
#' ))
#' pairs <- keyword_combinations(papers)
#' pairs
#' # Following the two most frequent keywords only: paper 3 counts as MOOC + Chatbot.
#' keyword_combinations(papers, entries = 2)
#' plot(pairs)
#' @seealso [keyword_cooccurrence()] for two fields crossed, [network_of()] and
#'   [networks()] for pairs, [keyword_descriptives()] for single entries.
#' @name keyword_combinations
#' @usage NULL
.combinations <- function(data, what = c("keywords", "keywords_plus", "authors", "institutions", "countries"), n = 20,
                         entries = 8, column = NULL, sep = ";", span = NULL, remove = NULL, ...) {
  # Until 0.2.2 `n` was the entries followed and `top` the combinations returned. A call that gives `top` is
  # a call written then: its `top` is the present `n`, and an `n` beside it is the present `entries`.
  earlier <- .earlier_arguments(list(...), c(top = "n"))$now
  if ("n" %in% names(earlier)) {
    if (!missing(n)) {
      if (!missing(entries)) .bad_input("`top` is the earlier name of `n`: give `n` and `entries` alone")
      entries <- n
    }
    n <- earlier$n
  }
  what <- .bb_arg(what)
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  n <- .bb_n(n)
  entries <- .bb_n(entries, "entries", least = 2)
  .bb_one_string(sep, "sep")
  counted <- .bb_table(data, what, column, sep, remove, "combinations")
  kept <- min(entries, length(counted$name))
  held <- unique(data.frame(row = counted$row, code = counted$code)[counted$code <= kept, ])
  held <- held[order(held$row, held$code), ]
  set <- vapply(split(held$code, held$row), paste, character(1), collapse = " ")
  tally <- sort(table(set), decreasing = TRUE)
  # Among equals, the smaller combination first, then the more frequent entries.
  # A table of nothing has no names.
  combined <- names(tally) %||% character()
  members <- lapply(strsplit(combined, " ", fixed = TRUE), as.integer)
  order_of <- order(-as.integer(tally), lengths(members), combined, method = "radix")
  members <- members[order_of]
  papers <- as.integer(tally)[order_of]
  table <- data.frame(rank = rank(-papers, ties.method = "min"),
                      combination = vapply(members, \(codes) paste(counted$name[codes], collapse = " + "), character(1)),
                      entries = lengths(members), papers = papers, percent_papers = 100 * papers / nrow(data),
                      stringsAsFactors = FALSE)
  shown <- .bb_head(table, n)
  .bb_result(shown, "combinations", what,
             sprintf("Combinations of the %d most frequent %s: %s of %s, in %s papers", kept, .bb_label(what, column),
                     format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ","),
                     format(sum(papers), big.mark = ",")),
             list(members = .bb_head(members, n), followed = counted$name[seq_len(kept)]), ranking = TRUE)
}

# Bars for the papers of each combination, over a matrix of dots: a filled dot for
# every entry of the combination, joined by a line.
.bb_plot_combinations <- function(table, about) {
  followed <- about$followed
  step <- max(table$papers) * 0.09
  dots <- data.frame(position = rep(seq_len(nrow(table)), lengths(about$members)), entry = unlist(about$members))
  grid <- expand.grid(position = seq_len(nrow(table)), entry = seq_along(followed))
  level <- \(entry) -step * (entry + 0.5)
  spans <- stats::aggregate(entry ~ position, data = dots, FUN = range)
  joined <- data.frame(position = spans$position, from = spans$entry[, 1L], to = spans$entry[, 2L])
  named <- data.frame(entry = seq_along(followed), label = .bb_short(followed, 34L))
  ggplot2::ggplot(table, ggplot2::aes(x = seq_len(nrow(table)), y = .data$papers)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.7) +
    ggplot2::geom_point(data = grid, ggplot2::aes(x = .data$position, y = level(.data$entry)), colour = "#DDDDDD",
                        size = .bb_lw(2.2)) +
    ggplot2::geom_segment(data = joined, ggplot2::aes(x = .data$position, xend = .data$position, y = level(.data$from),
                                                      yend = level(.data$to)), linewidth = .bb_lw(0.7)) +
    ggplot2::geom_point(data = dots, ggplot2::aes(x = .data$position, y = level(.data$entry)), colour = "#000000",
                        size = .bb_lw(2.2)) +
    ggplot2::geom_text(data = named, ggplot2::aes(x = 0.3, y = level(.data$entry), label = .data$label), hjust = 1,
                       size = 3) +
    ggplot2::scale_y_continuous(breaks = \(limits) pretty(c(0, limits[2L]), 4L), labels = \(v) format(v, big.mark = ","),
                                expand = ggplot2::expansion(mult = c(0.02, 0.08))) +
    ggplot2::scale_x_continuous(breaks = NULL, expand = ggplot2::expansion(add = c(0.6, 0.6))) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(title = about$title, x = NULL, y = "Papers") +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(),
                   plot.margin = ggplot2::margin(5, 5, 5, 4 + 1.9 * max(nchar(named$label)), "mm"))
}


# ---- networks drawn: the edges are those of bibnets ---------------------------------

# What the weight of a link is, in the words of the bibnets arguments that made it.
.bb_weight_name <- function(counting, similarity) {
  if (!identical(similarity, "none")) return(sprintf("%s (%s counting)", .bb_sentence(similarity), counting))
  sprintf("Weight (%s counting)", counting)
}

# A network on a circle: each entry of the edges a point of its own colour, the
# entry with most weight at the top; a link bends towards the middle and takes
# the colour of each of its two ends for half its way, wider for more weight.
# `table` is what bibnets returns: `from`, `to`, `weight`.
.bb_circle <- function(table, weight_name) {
  strength <- tapply(c(table$weight, table$weight), c(table$from, table$to), sum)
  entries <- data.frame(name = names(strength), strength = as.numeric(strength), stringsAsFactors = FALSE)
  entries <- entries[order(-entries$strength, entries$name, method = "radix"), ]
  count <- nrow(entries)
  angle <- pi / 2 - 2 * pi * (seq_len(count) - 1) / count
  entries$x <- cos(angle)
  entries$y <- sin(angle)
  entries$colour <- .bb_many_colours(count)
  from <- match(table$from, entries$name)
  to <- match(table$to, entries$name)
  # A link as a curve from one entry to the other, pulled towards the middle of
  # the circle (a quadratic Bezier with its handle there), in 30 steps.
  step <- seq(0, 1, length.out = 30L)
  link <- rep(seq_len(nrow(table)), each = length(step))
  along <- rep(step, times = nrow(table))
  curve <- data.frame(link = link, along = along, half = ifelse(along <= 0.5, "from", "to"),
                      x = (1 - along)^2 * entries$x[from[link]] + along^2 * entries$x[to[link]],
                      y = (1 - along)^2 * entries$y[from[link]] + along^2 * entries$y[to[link]],
                      value = table$weight[link], stringsAsFactors = FALSE)
  curve$colour <- ifelse(curve$half == "from", entries$colour[from[link]], entries$colour[to[link]])
  # The two halves meet: the first step of the second half is drawn in both.
  seam <- curve[along == step[which(step > 0.5)[1L]], ]
  seam$half <- "from"
  seam$colour <- entries$colour[from[seam$link]]
  curve <- rbind(curve, seam)
  curve$piece <- paste(curve$link, curve$half)
  # The weakest links first, so that the strongest lie on top; each piece in the order it is drawn.
  curve <- curve[order(curve$value, curve$link, curve$half, curve$along), ]
  # A name is written outside the circle, turned to read outwards from it.
  entries$turn <- (angle * 180 / pi) %% 360
  flipped <- entries$turn > 90 & entries$turn < 270
  entries$turn[flipped] <- entries$turn[flipped] - 180
  entries$hjust <- ifelse(flipped, 1, 0)
  ggplot2::ggplot() +
    ggplot2::geom_path(data = curve, ggplot2::aes(x = .data$x, y = .data$y, group = .data$piece, linewidth = .data$value,
                                                  colour = .data$colour), alpha = 0.5, lineend = "round") +
    ggplot2::geom_point(data = entries, ggplot2::aes(x = .data$x, y = .data$y, colour = .data$colour), size = .bb_lw(4)) +
    ggplot2::geom_text(data = entries, ggplot2::aes(x = 1.08 * .data$x, y = 1.08 * .data$y,
                                                    label = .bb_short(.bb_title_case(.data$name), 24L),
                                                    angle = .data$turn, hjust = .data$hjust), size = 3) +
    ggplot2::scale_colour_identity() +
    ggplot2::scale_linewidth_continuous(range = c(.bb_lw(0.4), .bb_lw(2.6)), name = weight_name,
                                        labels = \(v) format(v, big.mark = ",")) +
    ggplot2::coord_fixed(xlim = c(-1.8, 1.8), ylim = c(-1.8, 1.8), clip = "off") +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme_void(base_size = 12) +
    ggplot2::theme(legend.position = "bottom", legend.margin = ggplot2::margin(0, 0, 0, 0))
}

#' Draw the countries of a corpus on a world map, with their collaboration links
#'
#' @description
#' `plot_map()` shades each country of the papers on a world map by its
#' papers and, with `links = TRUE`, draws the collaboration network of the
#' countries over it. It answers where a field is published and which
#' countries publish together. It is a figure of geography; for a network
#' without a map, see [plot_network()].
#'
#' @details
#' A country is shaded by the papers of its corresponding authors, as
#' [country_collaboration()] counts them (`measure = "papers"`), or by its share of
#' those papers, in percent (`measure = "percent"`). Names that are one
#' region of the map (England and Scotland) add up. The links are the
#' country network of bibnets, `network_of(data, "countries", ...)`, built
#' with the `counting`, `similarity`, `threshold`, `min_occur` and `n`
#' given here, and drawn as they come back: each link is a line between the
#' middles of the two countries, as wide as its `weight`. A message states the
#' arguments used and the links drawn.
#'
#' @inheritParams network_of
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, with the countries in it ([country_extract()]). Or the
#'   result of [author_mobility()]: its flows are drawn as arrows, as wide as
#'   the authors who moved, and each country is shaded by its migrants in
#'   less its migrants out; the other arguments are then not used.
#' @param measure What a country is shaded by: `"papers"` (default), the
#'   count, or `"percent"`, the share of the papers.
#' @param links `TRUE` draws the links between the countries. Default
#'   `FALSE`: the countries alone.
#' @param n With `links = TRUE`, keep the `n` countries with most papers and
#'   the links among them (the `top_n` of bibnets): a whole number of 1 or more;
#'   `NULL`, `Inf` or `"all"` keeps every entry. Default 20, so that the lines
#'   can be told apart.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top_n` for `n`. Any other
#'   argument is refused.
#'
#' @return A `ggplot`: one polygon layer of the countries (the shading in the
#'   column `papers` of its data, `NA` for a country without papers) and,
#'   with `links = TRUE`, a second layer of segments, one per link drawn.
#'
#'   Raises `scientometrics_bad_input` for a bad `data` or `links`, when the
#'   data has no countries, and when the network has no link;
#'   `scientometrics_missing_package` when maps, or bibnets for the links, is
#'   not installed. Warns `scientometrics_map_unmatched` for a country that
#'   is not on the map (Hong Kong, Macao), which is then not drawn. A
#'   `measure` other than the two is refused with `scientometrics_bad_input`.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   country = c("Finland; Spain", "Finland", "Spain; Australia"),
#'   corresponding_country = c("Finland", "Finland", "Spain"), year = 2021:2023
#' ))
#' if (requireNamespace("maps", quietly = TRUE)) {
#'   plot_map(papers)
#'   plot_map(papers, measure = "percent")
#'   if (requireNamespace("bibnets", quietly = TRUE)) plot_map(papers, links = TRUE)
#' }
#' @seealso [country_collaboration()] for the counts, [network_of()] for the links,
#'   [plot_network()] for a network without a map.
#' @export
plot_map <- function(data, measure = c("papers", "percent"), links = FALSE, counting = "full", similarity = "none",
                     threshold = 0, min_occur = 1L, n = 20, span = NULL, ...) {
  earlier <- .earlier_arguments(list(...), c(top_n = "n"), if (!missing(n)) "n")$now
  if ("n" %in% names(earlier)) n <- earlier$n
  top_n <- .bb_n_network(n)
  # A result of author_mobility(): its flows on the map.
  if (inherits(data, "scientometrics_result") && identical(attr(data, "describe")$kind, "mobility")) {
    return(graphics::plot(data, type = "map"))
  }
  measure <- .bb_arg(measure)
  if (!(isTRUE(links) || isFALSE(links))) .bad_input("`links` must be TRUE or FALSE")
  data <- .bb_span(.bb_check(data), span)
  shaded <- as.data.frame(country_collaboration(data, n = Inf))
  names(shaded)[names(shaded) == "country"] <- "name"
  edges <- if (links) {
    as.data.frame(network_of(data, "countries", counting = counting, similarity = similarity, threshold = threshold,
                          min_occur = min_occur, n = top_n))
  }
  if (links) .bb_say_network("plot_map", "countries", counting, similarity, threshold, min_occur, top_n, edges)
  .bb_uniform(.bb_plot_map(shaded, list(kind = "countries", what = "countries", title = NULL), links = edges,
                           share = if (measure == "percent") shaded$percent,
                           weight_name = .bb_weight_name(counting, similarity)))
}

# What was asked of bibnets and what came back, in one line: nothing is drawn that is not said here.
.bb_say_network <- function(caller, what, counting, similarity, threshold, min_occur, top_n, edges) {
  message(sprintf("%s: %s network of bibnets: counting = \"%s\", similarity = \"%s\", threshold = %s, min_occur = %s, n = %s: %s entries, %s links",
                  caller, what, counting, similarity, format(threshold), format(min_occur),
                  if (is.null(top_n)) "all" else format(top_n), format(length(unique(c(edges$from, edges$to))), big.mark = ","),
                  format(nrow(edges), big.mark = ",")))
}

#' Draw a network of authors, keywords, countries, institutions or sources
#'
#' @description
#' `plot_network()` draws a bibliometric network. Given the papers, it draws
#' the network bibnets builds for a field (the authors who write together,
#' the keywords used together, the countries or institutions that
#' collaborate) on a circle, as a `ggplot`. Given a network, as
#' [networks()] returns it, or links, it draws them with
#' [cograph::splot()], with the communities of the nodes when asked.
#'
#' @details
#' **From the papers.** The network is `network_of(data, network, ...)`, built
#' by bibnets with the `counting`, `similarity`, `threshold`, `min_occur` and
#' `n` (the `top_n` of bibnets) given here, with the same meaning, and
#' drawn as it comes back: every link is a line as wide as its `weight`, and
#' every entry that has a link is a point. A message states the arguments
#' used and what was drawn. The entry with most weight (the sum of the
#' weights of its links) is at the top and the others follow clockwise round
#' the circle; a line bends towards the middle and takes the colour of each
#' of its two ends for half its way. It is a figure of who is tied to whom
#' and how strongly, not a layout that puts close collaborators near each
#' other. `communities` and `...` are not used here.
#'
#' **A network of networks().** `plot_network(x)` draws `x` with
#' [cograph::splot()]. The network carries the style of a bibliometric
#' figure (cograph's Gephi layout, small nodes sized by the weight of their
#' links, or by the times they are cited in a citation network, names below
#' the nodes, links as wide as their weight), and cograph reads it; an
#' argument given in `...` replaces the part of the style it names. The other
#' arguments (`network`, `counting` and the rest) are not used: the network is
#' already built. With `communities`, cograph finds the communities
#' ([cograph::communities()], Louvain by default; Blondel et al., 2008) with
#' the seed 1, and each is drawn in its own colour, with a legend.
#'
#' **Any network.** `data` can also be links: a network of bibnets, or any
#' data frame with the columns `from` and `to` (and `weight`, 1 when absent);
#' they are made a cograph network and drawn in the same style. A matrix of
#' weights or an igraph graph is handed to [cograph::splot()] as it is, and
#' drawn as cograph draws it.
#'
#' @inheritParams network_of
#' @param data The papers: a bibliography ([data_tidy()], [data_read()]) or a
#'   bibliometrix data frame. Or a network to draw: one built by
#'   [networks()], links (a data frame with `from` and `to`), a
#'   matrix of weights or an igraph graph.
#'   Or a result of [author_mobility()] (its moves) or [network_coupling()]
#'   (its coupled entries).
#' @param network For papers, the nodes: `"authors"` (default), `"keywords"`,
#'   `"keywords_plus"`, `"countries"`, `"institutions"` or `"sources"`, each
#'   built by its bibnets function as in [network_of()].
#' @param n Keep the `n` entries with most papers and the links among them (the
#'   `top_n` of bibnets): a whole number of 1 or more; `NULL`, `Inf` or `"all"`
#'   keeps every entry. Default 20, so that the figure can be read. For papers
#'   only.
#' @param communities For a network: colour the nodes by their community?
#'   `FALSE` (default): one colour. `TRUE`: the communities
#'   [cograph::communities()] finds with `"louvain"`. Or the name of another
#'   of its methods, such as `"walktrap"`, `"fast_greedy"`, `"leiden"` or
#'   `"infomap"`. Not used for papers.
#' @param ... For a network or links: any argument of [cograph::splot()], such
#'   as `layout`, `groups`, `node_size_range` or `edge_alpha`; it comes before
#'   the style the network carries. Not used for papers. `top_n`, the earlier
#'   name of `n`, is taken for this version with a warning of class
#'   `scientometrics_renamed`.
#'
#' @return From the papers, a `ggplot` of three layers: the links as paths
#'   (two halves per link, their data holding `value`, the weight of the
#'   link), the entries as points, one per entry with a link, and their
#'   names. For a network, links, a matrix or an igraph graph, the
#'   `cograph_network` that was drawn, invisibly.
#'
#'   Raises `scientometrics_bad_input` for a bad `data`, a field that is not
#'   in the data, a network with no link, and a `communities` that is not
#'   `TRUE`, `FALSE` or one method name; `scientometrics_missing_package`
#'   without bibnets (for papers or links) or cograph (for a network). An
#'   argument bibnets refuses is refused by bibnets, and one cograph refuses
#'   by cograph.
#'
#' @references
#' Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
#' Fast unfolding of communities in large networks. *Journal of Statistical
#' Mechanics: Theory and Experiment*, 2008(10), P10008.
#' \doi{10.1088/1742-5468/2008/10/P10008}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   keywords = c("MOOC; Chatbot", "MOOC; Feedback", "Chatbot; MOOC; Feedback", "Dashboard"),
#'   year = 2020:2023
#' ))
#' if (requireNamespace("bibnets", quietly = TRUE)) {
#'   plot_network(papers, "keywords")
#'   plot_network(papers, "keywords", similarity = "jaccard")
#' }
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
#'   keywords <- networks(papers, network = "keywords")
#'   plot_network(keywords, communities = TRUE)
#'   plot_network(keywords, layout = "circle")
#'   plot_network(data.frame(from = c("MOOC", "MOOC"), to = c("CHATBOT", "FEEDBACK")))
#' }
#' @seealso [networks()] to build and measure a network,
#'   [network_of()] for the links alone, [plot_map()] for countries on a map.
#' @export
plot_network <- function(data, network = c("authors", "keywords", "keywords_plus", "countries", "institutions", "sources"),
                         counting = "full", similarity = "none", threshold = 0, min_occur = 1L, n = 20, column = NULL,
                         sep = ";", span = NULL, remove = NULL, communities = FALSE, ...) {
  earlier <- .earlier_arguments(list(...), c(top_n = "n"), if (!missing(n)) "n", others = TRUE)
  if ("n" %in% names(earlier$now)) n <- earlier$now$n
  top_n <- .bb_n_network(n)
  # What cograph::splot() is given: everything in `...` but an earlier name.
  splot <- \(network, more = list()) do.call(cograph::splot, c(list(network), utils::modifyList(more, earlier$rest, keep.null = TRUE)))
  # A result that holds a network: the coupled entries, or the moves of authors.
  if (inherits(data, "scientometrics_result")) {
    kind <- attr(data, "describe")$kind
    if (kind %in% c("mobility", "coupling_clusters")) {
      .bb_needs_package("cograph", "plot_network()")
      .bb_needs_package("bibnets", "plot_network()")
      data <- if (kind == "mobility") .mo_network(as.data.frame(data), attr(data, "describe"))
              else .ff_network(as.data.frame(data), attr(data, "describe"))
    }
  }
  # A network is drawn by cograph::splot(), in the style it carries; any argument of splot() given here comes
  # before that style. Links (a network of bibnets, or any table with the columns from and to) are a network too,
  # drawn in the same style; a matrix or an igraph graph is drawn as cograph draws it.
  is_links <- is.data.frame(data) && all(c("from", "to") %in% names(data))
  if (inherits(data, c("cograph_network", "igraph")) || is.matrix(data) || is_links) {
    .bb_needs_package("cograph", "plot_network()")
    if (is_links) {
      .bb_needs_package("bibnets", "plot_network()")
      if (!"weight" %in% names(data)) data$weight <- 1
      links <- data
      data <- bibnets::to_cograph(links)
      data$meta$splot <- list(renderer = "network", defaults = .an_style(data, links, FALSE))
    }
    if (isFALSE(communities)) return(invisible(splot(data)))
    # The communities cograph finds, each in a colour of its own, with a legend.
    method <- if (isTRUE(communities)) "louvain" else communities
    .bb_one_string(method, "communities")
    found <- cograph::communities(data, method = method, seed = 1)
    return(invisible(splot(data, list(groups = paste("Community", found$community), legend = TRUE,
                                      legend_position = "bottomleft", legend_size = 0.7, legend_edge_colors = FALSE))))
  }
  network <- .bb_arg(network)
  edges <- as.data.frame(network_of(data, network, counting = counting, similarity = similarity, threshold = threshold,
                                 min_occur = min_occur, n = top_n, column = column, sep = sep, span = span,
                                 remove = remove))
  if (nrow(edges) == 0L) .bad_input("the network has no link to draw")
  .bb_say_network("plot_network", network, counting, similarity, threshold, min_occur, top_n, edges)
  .bb_uniform(.bb_circle(edges, .bb_weight_name(counting, similarity)))
}

# ---- one verb per figure of a ranking ------------------------------------------------

#' Draw a ranking of entries as bars, a treemap, a marimekko, a waffle or alluvials
#'
#' @description
#' `plot_bar()`, `plot_treemap()`, `plot_marimekko()`, `plot_waffle()` and
#' `plot_alluvial()` each draw a ranking of entries (sources, authors,
#' countries, keywords, document types and the like) as one kind of figure.
#' Each is `plot(x, type = ...)` under a name of its own, and takes the same
#' further arguments.
#'
#' Every kind draws the entries the result holds, the same set in each: the
#' `n` entries asked for when the result was made. `n` here draws only the
#' first `n` of them.
#'
#' * `plot_bar()`: a bar per entry, as long as its papers, the count written
#'   at its end; a table by period has a panel per period. Up to 40 entries
#'   are one column of bars; more are set in columns side by side (two up to
#'   80 entries, three up to 120, four up to 160), each continuing the ranking
#'   of the one before on the same axis, with smaller text. Past 160 entries
#'   the first 160 are drawn, the most whose names can be read, and a message
#'   says so.
#' * `plot_treemap()`: a tile per entry, its area the papers; a panel per
#'   period. Needs treemapify.
#' * `plot_marimekko()`: tiles whose areas are shares of the papers of the
#'   entries of the result. The eight most frequent entries are a tile each;
#'   the other entries of the result are one tile together, "Other", named
#'   with how many they are. A panel per period, an entry in the same colour
#'   in each.
#' * `plot_waffle()`: a hundred squares shared among the same parts (the
#'   eight most frequent entries and "Other" for the others of the result) in
#'   proportion to their papers; a panel per period.
#' * `plot_alluvial()`: the entries' shares flowing from period to period.
#'   It needs a table by period (`every =`). Needs ggalluvial. Past nine
#'   entries, the eight that rank highest in any period flow each on its own
#'   and the others together as "Other".
#'
#' @details
#' The squares of a waffle are shared by largest remainders: each entry
#' takes the whole part of `100 * share`, and the squares left go to the
#' largest fractional parts, so that they add to a hundred. The tiles of a
#' marimekko fill the space once: the first entry takes its share of the
#' longer side, and the others are laid out in what is left. Shares are of
#' the papers of the entries the table holds. In the figures of parts each
#' part is numbered, and the number is written on the figure and in the
#' legend, so that no part is read by colour alone.
#'
#' @param x A ranking: the result of [keyword_descriptives()] or [country_collaboration()], with or without `every`.
#' @param n Draw only the first `n` entries of the result (of each period, for
#'   a table by period): a whole number of 1 or more. Default `NULL`: every
#'   entry the result holds.
#' @param ... Further arguments of [plot()], such as `case`, `label` (for a
#'   marimekko: `"percent"`, `"count"` or `"none"`) or `measure` (for bars:
#'   `"papers"` or `"percent"`).
#'
#' @return A `ggplot`. A bar figure has a layer of bars and one of counts; a
#'   waffle a layer of a hundred tiles per panel; a marimekko a layer of one
#'   rectangle per part drawn.
#'
#'   Raises `scientometrics_bad_input` when `x` is not a result of the
#'   package, when the figure does not apply to it (a ranking of another
#'   result, an alluvial plot of a table that is not by period) or an
#'   argument does not apply to the figure, and
#'   `scientometrics_missing_package` when treemapify or ggalluvial is
#'   needed and not installed.
#'
#' @examples
#' papers <- data.frame(
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
#'   PY = c(2020, 2020, 2021, 2022, 2022, 2023)
#' )
#' sources <- source_descriptives(papers)
#' plot_bar(sources)
#' plot_marimekko(sources)
#' # 50, 33 and 17 squares: the 17th square of 1/6 goes to the largest remainder.
#' plot_waffle(sources)
#' if (requireNamespace("treemapify", quietly = TRUE)) plot_treemap(sources)
#' by_period <- source_descriptives(papers, every = 2)
#' plot_bar(by_period)
#' if (requireNamespace("ggalluvial", quietly = TRUE)) plot_alluvial(by_period)
#' @seealso [plot.scientometrics_result()], the method these call;
#'   [plot_map()] for countries on a world map; [keyword_descriptives()],
#'   [keyword_descriptives()].
#' @export
plot_bar <- function(x, n = NULL, ...) .bb_plot_kind(x, "bars", n = n, ...)

#' @rdname plot_bar
#' @export
plot_treemap <- function(x, n = NULL, ...) .bb_plot_kind(x, "treemap", n = n, ...)

#' @rdname plot_bar
#' @export
plot_marimekko <- function(x, n = NULL, ...) .bb_plot_kind(x, "marimekko", n = n, ...)

#' @rdname plot_bar
#' @export
plot_waffle <- function(x, n = NULL, ...) .bb_plot_kind(x, "waffle", n = n, ...)

#' Draw the flows between the layers of a network as an alluvial diagram
#'
#' `plot_alluvial()` draws a network of several kinds of node, built by
#' [networks()] with two or more kinds in `network`, as an alluvial
#' diagram: one column per kind of node, each entry a block as tall as its
#' papers in the figure, and a band between two entries of neighbouring
#' columns as wide as the number of papers that hold both. It shows which
#' entries of one kind go with which entries of the next: which countries
#' write on which topics, and where those topics are published.
#'
#' The diagram is drawn by cograph (`cograph::plot_transitions()`, the engine
#' of its `plot_alluvial()`). The columns are in the
#' order of the layers of the network, titled by the kind of node; the bands
#' are grey and translucent, so that bands that cross can be read; a long
#' name is cut at 28 characters. Every argument of `cograph::plot_transitions()`
#' can be given and comes before these defaults.
#'
#' @param x A network of several kinds of node from [networks()].
#'   Or a ranking by period (`every =`) of [keyword_descriptives()] or
#'   [country_collaboration()]: the shares of the entries flow from period to
#'   period (needs ggalluvial).
#' @param n For a ranking by period only, as in [plot_bar()]. A network
#'   is drawn with the entries it was built with.
#' @param ... Arguments of `cograph::plot_transitions()`, such as `label_size`,
#'   `flow_fill`, `flow_color_by`, `show_values`, `min_flow` or `title`.
#'
#' @return A `ggplot`. Raises `scientometrics_bad_input` when `x` is a
#'   network of one kind of node, and `scientometrics_missing_package` when
#'   cograph is not installed.
#'
#' @seealso [networks()] to build the network; [plot_network()] to
#'   draw it as a network.
#'
#' @examples
#' papers <- data.frame(
#'   AU_CO = c("FINLAND;SPAIN", "FINLAND", "SPAIN", "FINLAND;SPAIN", "JAPAN"),
#'   DE = c("MOOC;FEEDBACK", "MOOC", "DASHBOARD;FEEDBACK", "MOOC;DASHBOARD", "FEEDBACK"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL B", "JOURNAL A")
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
#'   flows <- networks(papers, network = c("countries", "keywords", "sources"))
#'   flows
#'   plot_alluvial(flows)
#' }
#' @export
plot_alluvial <- function(x, n = NULL, ...) {
  if (inherits(x, "scientometrics_result")) return(.bb_plot_kind(x, "alluvial", n = n, ...))
  if (!is.null(n)) .bad_input("`n` is for a ranking by period; a network is drawn with the entries it was built with")
  layers <- if (inherits(x, "scientometrics_network")) x$meta$layers
  if (is.null(layers)) {
    .bad_input(paste("`x` must be a network of several kinds of node, as",
                     "networks(papers, network = c(\"countries\", \"keywords\")) builds it"))
  }
  .bb_needs_package("cograph", "plot_alluvial()")
  # A long name is cut, as in the network figure; two names cut alike are told apart by a number.
  entries <- unique(unlist(lapply(x$meta$flows, \(flow) c(rownames(flow), colnames(flow))), use.names = FALSE))
  shown <- make.unique(.bb_short(.bb_title_case(entries), 28L), sep = " ")
  flows <- lapply(x$meta$flows, \(flow) {
    dimnames(flow) <- list(shown[match(rownames(flow), entries)], shown[match(colnames(flow), entries)])
    flow
  })
  entries <- shown
  titles <- .bb_sentence(gsub("_", " ", layers, fixed = TRUE))
  # Okabe-Ito, repeated over the entries; a block is told from its neighbours by its name beside it.
  colours <- rep_len(setdiff(.bb_palette, "#000000"), length(entries))
  # The names of the outer columns stand outside them and those of a middle column on its blocks; the bands
  # are translucent, as cograph draws them, because bands that cross are read through one another.
  style <- list(from_title = titles, flow_fill = "grey55", label_position = "outside", label_size = 3, title_size = 4,
                from_colors = stats::setNames(colours, entries))
  asked <- utils::modifyList(style, list(...))
  asked$track_individuals <- FALSE
  # Always as a list of tables, one per pair of neighbouring layers: given one bare matrix, cograph 2.7.25 sizes
  # the blocks in the alphabetical order of the names and labels them in the order of the matrix.
  do.call(cograph::plot_transitions, c(list(flows), asked))
}

.bb_plot_kind <- function(x, type, n = NULL, ...) {
  # The figure of each group of a comparison.
  if (inherits(x, "scientometrics_comparison")) return(.cp_figures(x, \(part) .bb_plot_kind(part, type, n = n, ...)))
  if (!inherits(x, "scientometrics_result")) {
    .bad_input(sprintf("`x` must be a result of the package, not %s", class(x)[1L]))
  }
  plot(x, type = type, n = n, ...)
}

# ---- bands: one band per entry, one mark per paper ----------------------------------------

# One of the words an argument takes; the first when the argument is left as written.
.bb_choice <- function(value, choices, argument) {
  if (identical(value, choices)) return(choices[1L])
  if (!(is.character(value) && length(value) == 1L && !is.na(value) && value %in% choices)) {
    .bad_input(sprintf("`%s` must be one of %s", argument, paste(dQuote(choices, FALSE), collapse = ", ")))
  }
  value
}

# One number between `least` and `most`.
.bb_amount <- function(value, argument, least, most) {
  if (!(is.numeric(value) && length(value) == 1L && is.finite(value) && value >= least && value <= most)) {
    .bad_input(sprintf("`%s` must be one number from %s to %s", argument, format(least), format(most)))
  }
  invisible(value)
}

# `draw()` under a seed of its own; the random stream of the session is left as it was.
.bb_seeded <- function(seed, draw) {
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  old_seed <- if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE)
  on.exit(if (had_seed) assign(".Random.seed", old_seed, envir = globalenv())
          else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv()),
          add = TRUE)
  set.seed(seed)
  draw()
}

# The colours of the marks: by the verdict on the trend, by year, or one colour.
.bb_band_colours <- function(colour, background, colours, years) {
  dark <- background == "dark"
  if (colour == "trend") {
    chosen <- colours %||% if (dark) c("#56B4E9", "#FFFFFF", "#E69F00") else c("#0072B2", "#1B1B1F", "#D55E00")
    if (length(chosen) != 3L) .bad_input("`colours` must be three colours with colour = \"trend\": rising, no trend, falling")
    return(stats::setNames(chosen, c("rising", "no trend", "falling")))
  }
  if (colour == "year") {
    chosen <- colours %||% if (dark) c("#E69F00", "#FFFFFF", "#56B4E9") else c("#D55E00", "#3A2A3A", "#0072B2")
    if (length(chosen) < 2L) .bad_input("`colours` must be two colours or more with colour = \"year\": first year to last")
    return(stats::setNames(grDevices::colorRampPalette(chosen)(length(years)), years))
  }
  chosen <- colours %||% if (dark) "#56B4E9" else "#0072B2"
  if (length(chosen) != 1L) .bad_input("`colours` must be one colour with colour = \"none\"")
  chosen
}

# One solid line per entry: its colour follows the share of each year's papers, a ring marks the peak.
.bb_band_lines <- function(shown, bands, thickness, diamond, labels, colours, judged) {
  first <- min(shown$year)
  last <- max(shown$year)
  shades <- colours %||% c("#D6E6F2", "#56B4E9", "#0072B2", "#00263D")
  if (length(shades) < 2L) .bad_input("`colours` must be two colours or more with marks = \"lines\": lowest share to highest")
  # The share between two years, in small steps, so that the colour changes smoothly along the line.
  fine <- do.call(rbind, lapply(split(shown, shown$name), \(one) {
    if (nrow(one) < 2L) return(data.frame(row = one$row, year = one$year, share = one$percent))
    smooth <- stats::approx(one$year, one$percent, xout = seq(min(one$year), max(one$year), by = 0.02))
    data.frame(row = one$row[1L], year = smooth$x, share = smooth$y)
  }))
  figure <- ggplot2::ggplot(fine, ggplot2::aes(x = .data$year, y = .data$row, group = .data$row, colour = .data$share)) +
    ggplot2::geom_path(linewidth = .bb_lw(thickness), lineend = "round") +
    ggplot2::scale_colour_gradientn(colours = shades, limits = c(0, NA), name = "% of the year's papers")
  if (diamond) {
    figure <- figure + ggplot2::geom_point(data = bands, ggplot2::aes(x = .data$peak_year, y = .data$row),
                                           inherit.aes = FALSE, shape = 21, size = 2.6, stroke = 0.9, fill = "white",
                                           colour = "#1B1B1F")
  }
  step <- (last - first + 1) / 13
  if (labels) {
    bands$peak <- sprintf("%.1f%% in %d", bands$peak_share, bands$peak_year)
    if (judged) bands$peak <- paste(bands$peak, bands$trend, sep = ", ")
    figure <- figure + ggplot2::geom_text(data = bands, ggplot2::aes(x = last + 0.3 + 0.2 * step, y = .data$row,
                                                                     label = .data$peak),
                                          inherit.aes = FALSE, hjust = 0, colour = "#000000")
  }
  years <- pretty(c(first, last), n = min(last - first + 1, 13))
  figure +
    ggplot2::scale_y_continuous(breaks = bands$row, labels = bands$label, expand = ggplot2::expansion(add = 0.6)) +
    ggplot2::scale_x_continuous(breaks = years[years >= first & years <= last & years == round(years)]) +
    ggplot2::coord_cartesian(xlim = c(first, last + if (labels) 2.2 * step else 0), clip = "off") +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::guides(colour = ggplot2::guide_colourbar(barwidth = 14, barheight = 0.55, title.position = "top")) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), legend.position = "bottom",
                   plot.background = ggplot2::element_rect(fill = "white", colour = NA))
}

#' Draw entries over time as bands of marks, one mark per paper
#'
#' @description
#' `plot_bands()` draws the entries followed by [keyword_trends()] (keywords,
#' sources, authors and the like) as horizontal bands on one time axis. In a
#' band, each tick or dot is one paper that names the entry, placed at random
#' within its year, so a dense stretch is a time of much use. It answers
#' "when was each topic written about, and how much?".
#'
#' A diamond marks the mean year of the marks of the band, and the bands are
#' ordered by it, the earliest at the top. The colour of a band is the
#' verdict of the trend test of [keyword_trends()] on the share of the entry
#' (`"rising"`, `"falling"` or `"no trend"`). With `labels = TRUE` the
#' verdict is written at the right of the band, after the highest share of a
#' year's papers the entry reached and the year it reached it.
#'
#' With `unit = "papers"` a mark is one paper, and the number of marks in a
#' band is the number written after the name. A field that grows then fills
#' every band towards the right. With `unit = "rate"` a mark is one paper in
#' every 1,000 papers of the year, which takes the growth of the field out:
#' a band then thins where the share of the entry falls.
#'
#' The entries drawn are the `n` with the highest mean share in the first,
#' the middle or the last third of the years, so that an entry that led
#' early and then faded is kept beside those that lead now.
#'
#' @param x The result of [keyword_trends()] for entries by year, such as
#'   `keyword_trends(data)`.
#' @param marks What a paper is drawn as: `"ticks"` (a vertical line across
#'   the band), `"dots"` (a small dot at a random height in the band) or
#'   `"points"` (no single papers: one point per year, its area the share of
#'   the year's papers) or `"lines"` (no single papers: one solid line per
#'   entry, darker where its share of the year's papers is higher, with a
#'   ring at the year of its highest share in place of the diamond).
#' @param unit What one mark stands for: `"papers"` (one paper) or `"rate"`
#'   (one paper in every 1,000 of the year). Not used by `"points"` or
#'   `"lines"`, which show the share.
#' @param colour What the colour of a mark shows (lines are always coloured
#'   by the share, and `background` is not used by them): `"trend"` (the verdict of
#'   the trend test, also written at the right), `"year"` (the year, from the
#'   first to the last) or `"none"` (one colour).
#' @param background The band behind the marks: `"light"` or `"dark"`.
#' @param n How many entries to draw: a whole number of 1 or more. Default
#'   `NULL`: every entry the result holds. With a number, the entries drawn are
#'   those with the highest mean share of the papers in the first, the middle or
#'   the last third of the years.
#' @param thickness The width of a tick or of a line, in the line widths of
#'   ggplot2: a number from 0.05 to 10. Default: 0.3 for ticks, 4.2 for
#'   lines.
#' @param size The size of a dot, or of the largest point: a number from
#'   0.05 to 30. Default: 0.7 for dots, 9 for points.
#' @param jitter How far the marks of a year spread over it: a number from 0
#'   (all on the year) to 1 (over the whole year, the default).
#' @param height The height of a band, as a share of the room of a row: a
#'   number from 0.1 to 1. Default 0.72.
#' @param diamond Whether to mark the mean year of each band: `TRUE` or
#'   `FALSE`.
#' @param labels Whether to write the peak share and the trend at the right
#'   of each band: `TRUE` or `FALSE` (the default).
#' @param counts Whether to write the number of papers after the name of
#'   each entry: `TRUE` or `FALSE`.
#' @param colours Colours in place of those of the package: three for
#'   `colour = "trend"` (rising, no trend, falling), two or more for `"year"`
#'   (first year to last), one for `"none"`; for `marks = "lines"`, two or
#'   more, from the lowest share to the highest.
#' @param case `"title"` writes the names in title case; `"asis"` leaves
#'   them as they are in the data.
#' @param seed The seed of the random places of the marks: one whole number.
#'   The same seed gives the same figure; the random numbers of the session
#'   are left untouched.
#'
#' @return A `ggplot`: a layer of bands, a layer of marks, a layer of
#'   diamonds unless `diamond = FALSE` and, with `labels = TRUE`, two of text.
#'
#'   Raises `scientometrics_bad_input` when `x` is not a [keyword_trends()] result of
#'   entries by year, when an argument is not one of its values, or when no
#'   entry has a paper. A result without trend tests (fewer than four years)
#'   is drawn in one colour, with no verdict.
#'
#' @examples
#' papers <- data.frame(
#'   PY = rep(2018:2022, each = 4),
#'   DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
#'          "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
#'          "AI", "AI", "AI", "AI; LMS")
#' )
#' topics <- keyword_trends(papers, n = 3)
#' plot_bands(topics)
#' plot_bands(topics, marks = "dots", colour = "year", size = 2)
#' plot_bands(topics, background = "dark", thickness = 1, jitter = 0.5)
#' plot_bands(topics, marks = "points")
#' @seealso [keyword_trends()] for the counts and the tests drawn;
#'   [plot.scientometrics_result()] for its other figures.
#' @export
plot_bands <- function(x, marks = c("ticks", "dots", "points", "lines"), unit = c("papers", "rate"),
                       colour = c("trend", "year", "none"), background = c("light", "dark"), n = NULL,
                       thickness = NULL, size = NULL, jitter = 1, height = 0.72, diamond = TRUE, labels = FALSE,
                       counts = TRUE, colours = NULL, case = c("title", "asis"), seed = 1) {
  if (inherits(x, "scientometrics_comparison")) {
    call <- match.call()
    frame <- parent.frame()
    return(.cp_figures(x, \(part) .forward(call, plot_bands, frame, x = part)))
  }
  about <- attr(x, "describe")
  if (!(inherits(x, "scientometrics_result") && identical(about$kind, "trend") && !identical(about$what, "documents"))) {
    .bad_input("`x` must be a keyword_trends() result of entries by year, such as .trends(data, what = \"keywords\")")
  }
  marks <- .bb_choice(marks, c("ticks", "dots", "points", "lines"), "marks")
  unit <- .bb_choice(unit, c("papers", "rate"), "unit")
  colour <- .bb_choice(colour, c("trend", "year", "none"), "colour")
  background <- .bb_choice(background, c("light", "dark"), "background")
  case <- .bb_choice(case, c("title", "asis"), "case")
  n <- .bb_n(n %||% Inf)
  .bb_whole(seed, "seed", least = 0)
  thickness <- thickness %||% if (marks == "lines") 4.2 else 0.3
  .bb_amount(thickness, "thickness", 0.05, 10)
  size <- size %||% if (marks == "points") 9 else 0.7
  .bb_amount(size, "size", 0.05, 30)
  .bb_amount(jitter, "jitter", 0, 1)
  .bb_amount(height, "height", 0.1, 1)
  if (!(isTRUE(diamond) || isFALSE(diamond))) .bad_input("`diamond` must be TRUE or FALSE")
  if (!(isTRUE(labels) || isFALSE(labels))) .bad_input("`labels` must be TRUE or FALSE")
  if (!(isTRUE(counts) || isFALSE(counts))) .bad_input("`counts` must be TRUE or FALSE")
  if (!(is.null(colours) || (is.character(colours) && !anyNA(colours)))) .bad_input("`colours` must be colours, as strings")
  table <- as.data.frame(x)
  if ("period" %in% names(table)) .bad_input("`x` must be a keyword_trends() result without `every`")
  if (nrow(table) == 0L) .no_figure("this result has no rows to plot")
  tests <- .bb_further(x)$tests

  # The entries: the n with the highest mean share in the first, middle or last third of the years.
  first <- min(table$year)
  last <- max(table$year)
  third <- pmin(3L, 1L + (3L * (table$year - first)) %/% (last - first + 1L))
  best <- apply(tapply(table$percent, list(table$name, third), mean), 1L, max, na.rm = TRUE)
  best <- best[order(-best, names(best))]
  shown <- table[table$name %in% names(.bb_head(best, n)), ]
  # What is counted along a band: papers, or papers in every 1,000 of the year.
  shown$count <- if (unit == "papers" && !(marks %in% c("points", "lines"))) shown$papers else round(10 * shown$percent)
  totals <- tapply(shown$count, shown$name, sum)
  shown <- shown[shown$name %in% names(totals)[totals > 0], ]
  if (nrow(shown) == 0L) .bad_input("no entry has a paper to draw")
  bands <- do.call(rbind, lapply(split(shown, shown$name), \(one) {
    data.frame(name = one$name[1L], papers = sum(one$papers), peak_share = max(one$percent),
               peak_year = one$year[which.max(one$percent)], centre = sum(one$year * one$count) / sum(one$count),
               stringsAsFactors = FALSE)
  }))
  bands <- bands[order(bands$centre, bands$name), ]
  bands$row <- rev(seq_len(nrow(bands)))
  written <- if (case == "title") .bb_title_case(bands$name) else bands$name
  bands$label <- .bb_short(written, 40L)
  if (counts) bands$label <- sprintf("%s (%s)", bands$label, format(bands$papers, big.mark = ",", trim = TRUE))
  judged <- !is.null(tests)
  bands$trend <- if (judged) sub("no trend shown", "no trend", tests$trend[match(bands$name, tests$name)]) else NA_character_
  shown$row <- bands$row[match(shown$name, bands$name)]

  if (marks == "lines") return(.bb_uniform(.bb_band_lines(shown, bands, thickness, diamond, labels, colours, judged)))
  # One row per mark; a year's marks spread over the year, a dot also over the height of the band.
  half <- height / 2
  placed <- if (marks == "points") shown[shown$percent > 0, ] else shown[rep(seq_len(nrow(shown)), times = shown$count), ]
  spread <- .bb_seeded(seed, \() list(along = stats::runif(nrow(placed)), across = stats::runif(nrow(placed))))
  placed$x <- if (marks == "points") placed$year else placed$year + (spread$along - 0.5) * jitter
  placed$y <- placed$row + if (marks == "dots") (2 * spread$across - 1) * half * 0.83 else 0
  if (colour == "trend" && !judged) colour <- "none"
  palette <- .bb_band_colours(colour, background, colours, seq(first, last))
  placed$ink <- switch(colour,
                       trend = unname(palette[bands$trend[match(placed$name, bands$name)]]),
                       year = unname(palette[as.character(placed$year)]),
                       none = palette)

  # The texts at the right are placed in years: the room they take grows with the span drawn.
  step <- (last - first + 1) / 13
  figure <- ggplot2::ggplot() +
    ggplot2::geom_rect(data = bands, ggplot2::aes(xmin = first - 0.5, xmax = last + 0.5, ymin = .data$row - half,
                                                  ymax = .data$row + half),
                       fill = if (background == "dark") "#2A2430" else "#ECEAE6")
  figure <- figure + switch(marks,
    ticks = ggplot2::geom_segment(data = placed, ggplot2::aes(x = .data$x, xend = .data$x, y = .data$y - half,
                                                              yend = .data$y + half),
                                  colour = placed$ink, linewidth = .bb_lw(thickness)),
    dots = ggplot2::geom_point(data = placed, ggplot2::aes(x = .data$x, y = .data$y), colour = placed$ink,
                               size = .bb_lw(size), shape = 16),
    points = ggplot2::geom_point(data = placed, ggplot2::aes(x = .data$x, y = .data$y, size = .data$percent),
                                 colour = placed$ink, shape = 16))
  if (diamond) {
    figure <- figure + ggplot2::geom_point(data = bands, ggplot2::aes(x = .data$centre, y = .data$row), shape = 23,
                                           size = 4.4, fill = "white", colour = "#1B1B1F", stroke = 1.2)
  }
  if (labels) {
    bands$peak <- sprintf("%.1f%% in %d", bands$peak_share, bands$peak_year)
    figure <- figure + ggplot2::geom_text(data = bands, ggplot2::aes(x = last + 0.5 + 0.2 * step, y = .data$row,
                                                                     label = .data$peak),
                                          hjust = 0, colour = "#000000")
    if (judged) {
      figure <- figure +
        ggplot2::geom_text(data = bands, ggplot2::aes(x = last + 0.5 + 1.5 * step, y = .data$row, label = .data$trend,
                                                      colour = .data$trend), hjust = 0) +
        ggplot2::scale_colour_manual(values = c(rising = "#0072B2", `no trend` = "#1B1B1F", falling = "#D55E00"),
                                     guide = "none")
    }
  }
  room <- if (!labels) 0 else if (judged) 2.2 * step else 1.3 * step
  years <- pretty(c(first, last), n = min(last - first + 1, 13))
  figure <- figure +
    ggplot2::scale_y_continuous(breaks = bands$row, labels = bands$label, expand = ggplot2::expansion(add = 0.6)) +
    ggplot2::scale_x_continuous(breaks = years[years >= first & years <= last & years == round(years)],
                                expand = ggplot2::expansion(add = c(0.05, 0.2))) +
    ggplot2::coord_cartesian(xlim = c(first - 0.5, last + 0.5 + room), clip = "off") +
    ggplot2::labs(x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   plot.background = ggplot2::element_rect(fill = "white", colour = NA))
  if (marks == "points") {
    figure <- figure + ggplot2::scale_size_area(max_size = .bb_lw(size), name = "% of the year's papers") +
      ggplot2::theme(legend.position = "bottom")
  }
  .bb_uniform(figure)
}
