# Networks (through bibnets), co-occurrence of two fields, formatted tables, and
# the figures of a ranking that are not bars: treemap, world map, alluvial.

.bb_needs_package <- function(package, why) {
  if (!requireNamespace(package, quietly = TRUE)) {
    stop(errorCondition(sprintf("%s needs the %s package; install it first", why, package),
                        class = "scientometrics_missing_package", call = NULL))
  }
}

# ---- networks ------------------------------------------------------------------

# The countries of an author with several (OpenAlex writes them "Finland | Sweden") are countries each: a
# network of countries is built from the cells, so the bar is written as the separator.
.bb_country_cells <- function(data, column, sep) {
  if (column %in% c("AU_CO", "AU1_CO")) data[[column]] <- gsub("[[:space:]]*[|][[:space:]]*", paste0(sep, " "), data[[column]])
  data
}

.bb_network_columns <- c(authors = "AU", keywords = "DE", keywords_plus = "ID", countries = "AU_CO",
                         institutions = "AU_UN", sources = "SO", references = "CR")

#' Build a co-authorship, co-word or other bibliometric network
#'
#' @description
#' `network_of()` builds the network of one field of the papers with the
#' bibnets package: who writes with whom, which keywords appear together,
#' which countries or institutions collaborate, which sources or references
#' share papers. It answers which entries of a field are linked through the
#' papers, and how strongly, and returns the links as a data frame that the
#' functions of bibnets take as it is.
#'
#' Two entries are linked when they appear in the same paper. The arguments
#' `counting`, `similarity`, `threshold`, `min_occur` and `n` (the `top_n` of
#' bibnets) are those of bibnets, with the same defaults and the same
#' meaning; nothing is added to them and nothing is chosen for them. The
#' data is first cut to `span` and, with `remove`, the values to leave out
#' are taken from the column the network is built from. [plot_network()]
#' and [plot_map()] take the same arguments.
#'
#' @inheritParams keyword_descriptives
#' @param network The nodes: `"authors"` (default), `"keywords"`,
#'   `"keywords_plus"`, `"countries"`, `"institutions"`, `"sources"` or
#'   `"references"`. Each goes to its bibnets function:
#'   [bibnets::author_network()], [bibnets::keyword_network()],
#'   [bibnets::country_network()], [bibnets::institution_network()],
#'   [bibnets::source_network()], [bibnets::reference_network()].
#' @param counting How a paper counts for a link, as in bibnets: `"full"`
#'   (default), `"fractional"`, `"paper"`, `"strength"`, and for authors the
#'   methods by position (`"harmonic"`, `"arithmetic"`, `"geometric"`,
#'   `"first_last"` and the others).
#' @param similarity How a link is put in proportion to its two ends, as in
#'   bibnets: `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
#'   `"inclusion"` or `"equivalence"`.
#' @param threshold The smallest weight a link is kept at. Default 0: all.
#' @param min_occur The fewest papers an entry is kept with. Default 1.
#' @param n Keep the `n` entries with most papers and the links among them (the
#'   `top_n` of bibnets): a whole number of 1 or more; `NULL`, `Inf` or `"all"`
#'   keeps every entry. Default `NULL`: every entry.
#' @param column The column that holds the nodes. Default `NULL`: `AU`, `DE`,
#'   `ID`, `AU_CO`, `AU_UN`, `SO` or `CR`.
#' @param ... Further arguments of the bibnets function, such as `type`,
#'   `attention` or `self_loops`. `top_n`, the earlier name of `n`, is taken for
#'   this version with a warning of class `scientometrics_renamed`.
#'
#' @param cited The references of the papers, for papers read without them:
#'   the table of [reference_read()] (or [reference_extract()]) read with
#'   `id`, matched to `data` by `id` (see [reference_read()]). The
#'   references of a paper without a year are not in the table. Default
#'   `NULL`: the references are in `data`.
#' @return A `bibnets_network`, a data frame as bibnets returns it, one row
#'   per link: `from`, `to`, `weight` (after `counting` and `similarity`) and
#'   `count` (the papers the two share). bibnets writes the entries in
#'   capitals. `as.data.frame()` gives the plain data frame, and
#'   `bibnets::prune()`, `bibnets::backbone()`, `bibnets::to_igraph()` and
#'   the other bibnets functions take it as it is.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, the
#'   column is missing or `sep` is not one string, and
#'   `scientometrics_missing_package` when bibnets is not installed. An
#'   argument bibnets refuses is refused by bibnets, with its own error.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M"),
#'   PY = c(2021, 2022, 2023)
#' )
#' if (requireNamespace("bibnets", quietly = TRUE)) {
#'   # SAQR M shares two papers with each of the others: a weight of 2.
#'   links <- network_of(papers, network = "authors")
#'   print(links)
#'   jaccard <- network_of(papers, network = "authors", counting = "fractional",
#'                         similarity = "jaccard")
#'   print(jaccard)
#' }
#' @seealso [plot_network()] and [plot_map()] to draw the network,
#'   [keyword_cooccurrence()] for the links between two different fields,
#'   [bibnets::author_network()].
#' @export
network_of <- function(data,
                    network = c("authors", "keywords", "keywords_plus", "countries", "institutions", "sources", "references"),
                    counting = "full", similarity = "none", threshold = 0, min_occur = 1L, n = NULL,
                    column = NULL, sep = ";", span = NULL, remove = NULL, cited = NULL, ...) {
  earlier <- .earlier_arguments(list(...), c(top_n = "n"), if (!missing(n)) "n", others = TRUE)
  if ("n" %in% names(earlier$now)) n <- earlier$now$n
  top_n <- .bb_n_network(n)
  network <- .bb_arg(network)
  remove <- .bb_remove_list(remove)
  data <- .bb_cited(.bb_check(data), cited, "network_of")
  .bb_needs_package("bibnets", "network_of()")
  data <- .bb_span(data, span)
  .bb_one_string(sep, "sep")
  column <- column %||% .bb_network_columns[[network]]
  .bb_needs(data, column)
  data <- .bb_country_cells(data, column, sep)
  # A network is built from the cells, so the values go from the copy it is built from.
  if (!is.null(remove) && is.list(data[[column]])) {
    .bad_input("`remove` is not for the references of `cited`: leave them out of the table")
  }
  if (!is.null(remove)) data <- .rp_remove(data, column, remove, sep, "network_of", keep_original = FALSE)
  # The grammar of bibnets, handed to bibnets as it is given.
  grammar <- c(list(counting = counting, similarity = similarity, threshold = threshold, min_occur = min_occur,
                    top_n = top_n, sep = sep), earlier$rest)
  build <- switch(network,
                  authors = \(...) bibnets::author_network(data, authors = column, ...),
                  keywords = ,
                  keywords_plus = \(...) bibnets::keyword_network(data, keywords = column, ...),
                  countries = \(...) bibnets::country_network(data, countries = column, ...),
                  institutions = \(...) bibnets::institution_network(data, affiliations = column, ...),
                  sources = \(...) bibnets::source_network(data, journal = column, ...),
                  references = \(...) bibnets::reference_network(data, references = column, ...))
  do.call(build, grammar)
}

# ---- co-occurrence of two fields -----------------------------------------------

#' Count the papers that share an entry of one field and an entry of another
#'
#' @description
#' `keyword_cooccurrence()` counts, for each pair of an entry of one field and an
#' entry of another, the papers that carry both: which keywords each country
#' writes about, which sources each keyword is published in. It answers how
#' two fields are tied together, and which pairs occur more often than the
#' totals of the two entries lead one to expect.
#'
#' The `n` most frequent entries of the field and the `by_n` most frequent of
#' `by` are followed, ranked as [keyword_descriptives()] ranks them; a paper counts
#' once for a pair. Over the table of the pairs followed, with \eqn{n_{ij}}
#' the papers of a pair, \eqn{n_{i+}} and \eqn{n_{+j}} the sums of its row
#' and its column and \eqn{n_{++}} the sum of the table, `expected` is
#' \eqn{n_{i+} n_{+j} / n_{++}} and `residual` the Pearson residual
#' \eqn{(n_{ij} - expected) / \sqrt{expected}}. The residual describes the
#' table and is not a test: a paper with several entries is in several
#' cells.
#'
#' @inheritParams keyword_descriptives
#' @param by The field to cross the entries with: `"countries"`,
#'   `"keywords"`, `"authors"`, `"sources"`, `"institutions"`,
#'   `"keywords_plus"` or `"document_types"`; not the field of the function
#'   itself.
#' @param n How many of the most frequent entries of the field to follow: a
#'   whole number of 1 or more, or `Inf` or `"all"` for every one. Default 20,
#'   as everywhere in the package. `n` counts entries, and an entry takes one
#'   row for each entry of `by` it shares a paper with, so the table can be
#'   up to `n` times `by_n` rows long.
#' @param column,by_column A column to read in place of the field's own, for
#'   the field and for `by`. Default `NULL`: the field's own column.
#'
#' @param remove Values left out of the count: the search terms of the study
#'   (`learning analytics` in a study of learning analytics) or words too
#'   general to say anything. A character vector, or a data frame or file
#'   whose first column holds them. Only a whole value is left out, never
#'   part of one; capitals and spacing are overlooked. The data is not
#'   changed, and a message counts what was left out. Default `NULL`:
#'   nothing.
#' @param by_n How many of the most frequent entries of `by` to follow: one
#'   whole number. Default: `n`.
#' @return A `scientometrics_result`. `get_results(x, "cooccurrence")` has
#'   one row per pair of followed entries that share at least one paper,
#'   most papers first (then `name`, then `by`): `name` (the entry of
#'   the subject), `by` (the entry of `by`), `papers` (papers with both),
#'   `percent_name` (the pair's percent of the papers of `name` over the
#'   pairs followed), `percent_by` (the same for `by`), `expected` (the
#'   papers the totals give the pair, were the two unrelated) and `residual`
#'   (the Pearson residual: above 0, more papers than expected).
#'   `plot(x, type = )` draws it as a matrix of bubbles (the default), a
#'   heatmap and other figures listed in [plot.scientometrics_result()].
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame,
#'   `by` is not a field, the two are the same field read from the
#'   same column, `n` or `by_n` is not a whole number of 1 or more, `sep` is
#'   not one string, or a column is missing.
#'
#' @examples
#' papers <- data.frame(
#'   DE = c("LEARNING ANALYTICS;MOOCS", "LEARNING ANALYTICS", "MOOCS"),
#'   AU1_CO = c("FINLAND", "SPAIN", "FINLAND"),
#'   SR = c("A, 2020", "B, 2021", "C, 2021")
#' )
#' # MOOCS is in two Finnish papers; LEARNING ANALYTICS in one Finnish and one Spanish.
#' keyword_cooccurrence(papers, by = "countries")
#' keyword_cooccurrence(papers, by = "countries", n = 1)
#' @seealso [keyword_descriptives()] for each field alone, [network_of()] for the
#'   links within one field.
#' @name keyword_cooccurrence
#' @usage NULL
.cooccurrence <- function(data, what = "keywords", by = "countries", n = 20, column = NULL, by_column = NULL,
                         sep = ";", span = NULL, remove = NULL, by_n = n) {
  remove <- .bb_remove_list(remove)
  fields <- names(.bb_fields)
  if (!(is.character(what) && length(what) == 1L && what %in% fields)) {
    .bad_input(sprintf("`what` must be one of %s", paste(dQuote(fields, FALSE), collapse = ", ")))
  }
  if (!(is.character(by) && length(by) == 1L && by %in% fields)) {
    .bad_input(sprintf("`by` must be one of %s", paste(dQuote(fields, FALSE), collapse = ", ")))
  }
  if (identical(what, by) && identical(column, by_column)) .bad_input("`what` and `by` must be two different fields")
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  n <- .bb_n(n)
  by_n <- .bb_n(by_n, "by_n")
  .bb_one_string(sep, "sep")
  first <- .bb_table(data, what, column, sep, remove, "cooccurrence")
  second <- .bb_table(data, by, by_column, sep, remove, "cooccurrence", only_found = TRUE)
  kept_first <- min(n, length(first$name))
  kept_second <- min(by_n, length(second$name))
  # One row per paper and entry, the followed entries only; a paper counts once for a pair.
  left <- unique(data.frame(row = first$row, a = first$code)[first$code <= kept_first, ])
  right <- unique(data.frame(row = second$row, b = second$code)[second$code <= kept_second, ])
  pairs <- merge(left, right, by = "row")
  cell <- (pairs$a - 1L) * kept_second + pairs$b
  papers <- tabulate(cell, nbins = kept_first * kept_second)
  table <- data.frame(name = rep(first$name[seq_len(kept_first)], each = kept_second),
                      by = rep(second$name[seq_len(kept_second)], times = kept_first),
                      papers = papers, stringsAsFactors = FALSE)
  of_name <- rep(.bb_sum_by(papers, rep(seq_len(kept_first), each = kept_second), kept_first), each = kept_second)
  of_by <- rep(.bb_sum_by(papers, rep(seq_len(kept_second), times = kept_first), kept_second), times = kept_first)
  table$percent_name <- 100 * papers / of_name
  table$percent_by <- 100 * papers / of_by
  # What the table as a whole gives each cell, and how far the cell is from it
  # (the Pearson residual): a description of the table, not a test, since a paper
  # with several entries is in several cells.
  table$expected <- of_name * of_by / sum(papers)
  table$residual <- (papers - table$expected) / sqrt(table$expected)
  table <- table[table$papers > 0L, ]
  table <- table[order(-table$papers, table$name, table$by), ]
  .bb_result(table, "cooccurrence", what,
             sprintf("%s by %s", tools::toTitleCase(.bb_label(what, column)), .bb_label(by, by_column)),
             list(by = by))
}

# A row per entry of `what`, a column per entry of `by`, a circle per pair sized by its papers.
.bb_plot_cooccurrence <- function(table, about) {
  table$name <- factor(table$name, levels = rev(unique(table$name[order(-table$papers)])))
  table$by <- factor(table$by, levels = unique(table$by[order(-table$papers)]))
  ggplot2::ggplot(table, ggplot2::aes(x = .data$by, y = .data$name)) +
    ggplot2::geom_point(ggplot2::aes(size = .data$papers, fill = .data$papers), shape = 21, colour = "#000000",
                        stroke = .bb_lw(0.3)) +
    ggplot2::scale_size_area(max_size = .bb_lw(11), name = "Papers", breaks = .bb_whole_breaks(4L)) +
    ggplot2::scale_fill_gradient(low = "#DCEBF5", high = .bb_palette[1L], name = "Papers",
                                 breaks = .bb_whole_breaks(4L)) +
    ggplot2::guides(fill = ggplot2::guide_legend(), size = ggplot2::guide_legend()) +
    ggplot2::scale_x_discrete(position = "top", labels = \(name) .bb_short(name, 28L)) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 42L)) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "bottom",
                   axis.text.x.top = ggplot2::element_text(angle = 45, hjust = 0, vjust = 0))
}

# ---- figures of a ranking that are not bars --------------------------------------

# A ranking drawn as `type`: bars, a treemap, a world map (countries) or, for a
# table by period, an alluvial of the entries across the periods.
.bb_plot_top_as <- function(table, about, type, label = "percent", measure = NULL) {
  types <- c("bars", "marimekko", "treemap", "map", "alluvial", "waffle")
  if (!(is.character(type) && length(type) == 1L && type %in% types)) {
    .bad_input(sprintf("`type` must be one of %s for this result", paste(dQuote(types, FALSE), collapse = ", ")))
  }
  measures <- c("papers", "percent")
  if (!(is.null(measure) || (is.character(measure) && length(measure) == 1L && measure %in% measures))) {
    .bad_input(sprintf("`measure` must be one of %s for this result", paste(dQuote(measures, FALSE), collapse = ", ")))
  }
  if (!is.null(measure) && !type %in% c("bars", "map")) {
    .bad_input(sprintf("`measure` is not used by type = \"%s\"", type))
  }
  if (about$kind == "countries") names(table)[names(table) == "country"] <- "name"
  # The share of the papers, whatever the table calls it.
  share <- if ("percent_papers" %in% names(table)) table$percent_papers else table$percent
  percent <- identical(measure, "percent")
  if (percent && is.null(share)) .bad_input("this result has no share of the papers to draw")
  switch(type,
         bars = if (percent) {
           table$value <- share
           .bb_bars(.bb_plotted(table), sprintf("%.1f%%", .bb_plotted(table)$value), about$title, "Percent of papers")
         } else if (about$kind == "countries") {
           names(table)[names(table) == "name"] <- "country"
           .bb_plot_countries(table, about)
         } else if (about$kind == "entries") {
           .bb_plot_entries(table, about)
         } else {
           .bb_plot_top(table, about)
         },
         treemap = .bb_plot_treemap(table, about),
         marimekko = .bb_plot_marimekko(table, about, label),
         waffle = .bb_plot_waffle(table, about),
         map = .bb_plot_map(table, about, share = if (percent) share),
         alluvial = .bb_plot_alluvial(table, about))
}

.bb_plot_treemap <- function(table, about) {
  .bb_needs_package("treemapify", "a treemap")
  table$label <- sprintf("%s\n%s", table$name, format(table$papers, big.mark = ",", trim = TRUE))
  # A table by period: one treemap per period, side by side.
  by_period <- if ("period" %in% names(table)) ggplot2::facet_wrap(ggplot2::vars(.data$period))
  ggplot2::ggplot(table, ggplot2::aes(area = .data$papers, fill = .data$papers, label = .data$label)) +
    by_period +
    treemapify::geom_treemap(colour = "white", size = .bb_lw(1.5)) +
    treemapify::geom_treemap_text(ggplot2::aes(colour = .data$papers > max(.data$papers) / 2), place = "topleft",
                                  reflow = TRUE, size = 9, min.size = 4, padding.x = grid::unit(1, "mm"),
                                  padding.y = grid::unit(1, "mm")) +
    ggplot2::scale_fill_gradient(low = "#DCEBF5", high = .bb_palette[1L]) +
    ggplot2::scale_colour_manual(values = c(`FALSE` = "#000000", `TRUE` = "#FFFFFF")) +
    ggplot2::labs(title = about$title) +
    .bb_theme()
}

# Names the map of the maps package uses where bibliographic data writes another. Given by stats::setNames(): a
# name written before `=` is put in the encoding of the session, which loses the letters of Tuerkiye under LC_ALL=C.
.bb_map_names <- stats::setNames(
  c("UK", "USA", "USA", "South Korea", "South Korea", "South Korea", "Russia", "Vietnam", "Czech Republic",
    "North Macedonia", "Turkey", "Turkey", "Turkey", "United Arab Emirates", "China", "Iran", "Syria", "Brunei",
    "Ivory Coast", "Trinidad", "Saint Kitts", "Bosnia and Herzegovina", "UK", "UK", "UK", "UK", "UK"),
  c("UNITED KINGDOM", "UNITED STATES", "UNITED STATES OF AMERICA", "KOREA", "SOUTH KOREA", "REPUBLIC OF KOREA",
    "RUSSIAN FEDERATION", "VIET NAM", "CZECHIA", "MACEDONIA", "TURKIYE", "T\u00dcRK\u0130YE", "T\u00dcRKIYE",
    "U ARAB EMIRATES", "PEOPLES R CHINA", "IRAN, ISLAMIC REPUBLIC OF", "SYRIAN ARAB REPUBLIC", "BRUNEI DARUSSALAM",
    "COTE D'IVOIRE", "TRINIDAD AND TOBAGO", "SAINT KITTS AND NEVIS", "BOSNIA", "ENGLAND", "SCOTLAND", "WALES",
    "NORTH IRELAND", "NORTHERN IRELAND"))

.bb_plot_map <- function(table, about, links = NULL, share = NULL, weight_name = "Weight") {
  if (!(about$kind == "countries" || about$what == "countries")) .bad_input("a map needs a ranking of countries")
  .bb_needs_package("maps", "a world map")
  if ("period" %in% names(table)) .bad_input("a map shows one ranking; this table is by period")
  world <- ggplot2::map_data("world")
  world <- world[world$region != "Antarctica", ]
  regions <- unique(world$region)
  on_map <- \(name) {
    written <- toupper(name)
    ifelse(written %in% names(.bb_map_names), .bb_map_names[written], regions[match(written, toupper(regions))])
  }
  region <- on_map(table$name)
  if (anyNA(region)) {
    warning(warningCondition(sprintf("not on the map (%d): %s", sum(is.na(region)),
                                     paste(table$name[is.na(region)], collapse = ", ")),
                             class = "scientometrics_map_unmatched", call = NULL))
  }
  # Several names may be one region of the map (England and Scotland): their papers add up.
  placed <- !is.na(region)
  # What a country is shaded by: its papers, or its share of the papers.
  shaded <- if (is.null(share)) table$papers else share
  in_region <- .bb_sum_by(shaded[placed], match(region[placed], regions), length(regions))
  world$papers <- in_region[match(world$region, regions)]
  world$papers[world$papers == 0] <- NA_real_
  drawn <- ggplot2::ggplot(world, ggplot2::aes(x = .data$long, y = .data$lat)) +
    ggplot2::geom_polygon(ggplot2::aes(fill = .data$papers, group = .data$group), colour = "#FFFFFF",
                          linewidth = .bb_lw(0.2)) +
    ggplot2::scale_fill_gradient(low = "#DCEBF5", high = .bb_palette[1L], na.value = "#E6E6E6", trans = "sqrt",
                                 name = if (is.null(share)) "Papers" else "% of papers",
                                 labels = \(v) format(v, big.mark = ","))
  if (!is.null(links)) {
    if (nrow(links) == 0L) .bad_input("the network has no link to draw")
    # The middle of each country: of its largest piece, so that Alaska does not pull the United States west.
    piece <- stats::aggregate(cbind(long, lat) ~ region + group, data = world,
                              FUN = \(v) c(middle = mean(range(v)), spread = diff(range(v))))
    size <- piece$long[, "spread"] * piece$lat[, "spread"]
    largest <- piece[order(piece$region, -size), ]
    largest <- largest[!duplicated(largest$region), ]
    middle <- data.frame(region = largest$region, long = largest$long[, "middle"], lat = largest$lat[, "middle"])
    # The links are those bibnets returns: `from`, `to` and `weight`.
    ends <- data.frame(from = on_map(links$from), to = on_map(links$to), papers = links$weight)
    # Two names of one region (England and Scotland) have no line between them.
    ends <- ends[!is.na(ends$from) & !is.na(ends$to) & ends$from != ends$to, ]
    at <- \(region, column) middle[[column]][match(region, middle$region)]
    lines <- data.frame(x = at(ends$from, "long"), y = at(ends$from, "lat"), xend = at(ends$to, "long"),
                        yend = at(ends$to, "lat"), papers = ends$papers)
    # The weakest first, so that the strongest lines lie on top.
    lines <- lines[order(lines$papers), ]
    drawn <- drawn +
      ggplot2::geom_curve(data = lines, ggplot2::aes(x = .data$x, y = .data$y, xend = .data$xend, yend = .data$yend,
                                                     linewidth = .data$papers), colour = .bb_palette[4L], alpha = 0.6,
                          curvature = 0.2, lineend = "round") +
      ggplot2::scale_linewidth_continuous(range = c(.bb_lw(0.2), .bb_lw(1.6)),
                                          name = weight_name,
                                          labels = \(v) format(v, big.mark = ","))
  }
  drawn +
    ggplot2::coord_quickmap() +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), axis.text = ggplot2::element_blank(),
                   legend.position = "bottom", legend.box = "vertical", legend.margin = ggplot2::margin(0, 0, 0, 0),
                   legend.key.width = ggplot2::unit(10, "mm"), legend.key.height = ggplot2::unit(2.5, "mm"))
}

.bb_plot_alluvial <- function(table, about) {
  .bb_needs_package("ggalluvial", "an alluvial plot")
  if (!"period" %in% names(table)) .bad_input("an alluvial plot needs a table by period; use `every`")
  entries <- unique(table$name[order(-table$papers)])
  colours <- .bb_palette[seq_along(entries)]
  if (length(entries) > length(.bb_palette)) {
    # The eight entries that rank highest in any period keep their own colour; the others of the result flow
    # together as "Other", so that every entry of the result is in the figure.
    best <- vapply(entries, \(entry) min(table$rank[table$name == entry]), numeric(1))
    kept <- entries[order(best)][seq_len(8L)]
    other <- sprintf("Other: %d entries", length(entries) - 8L)
    rest <- !(table$name %in% kept)
    gathered <- stats::aggregate(list(percent_papers = table$percent_papers[rest]), list(period = table$period[rest]), sum)
    periods <- unique(table$period)
    table <- rbind(table[!rest, c("period", "name", "percent_papers")],
                   data.frame(period = gathered$period, name = other, percent_papers = gathered$percent_papers))
    table <- table[order(match(table$period, periods)), , drop = FALSE]
    entries <- c(kept, other)
    colours <- .bb_palette[c(1:7, 9, 8)]
  }
  table$name <- factor(table$name, levels = entries)
  table$period <- factor(table$period, levels = unique(table$period))
  ggplot2::ggplot(table, ggplot2::aes(x = .data$period, y = .data$percent_papers, stratum = .data$name,
                                      alluvium = .data$name, fill = .data$name)) +
    ggalluvial::geom_flow(alpha = 0.35, width = 0.4) +
    ggalluvial::geom_stratum(colour = "white", linewidth = .bb_lw(0.4), width = 0.4) +
    ggplot2::scale_fill_manual(values = colours, name = NULL) +
    ggplot2::scale_y_continuous(labels = \(v) paste0(v, "%")) +
    ggplot2::labs(title = about$title, x = NULL, y = "% of the period's papers") +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(), legend.position = "right",
                   legend.key.size = ggplot2::unit(3.5, "mm"))
}

# ---- formatted tables ------------------------------------------------------------

#' Format the main table of a result for a manuscript
#'
#' @description
#' `result_format()` turns the main table of a result of a describing verb
#' into a formatted table, as a 'gt' table or as LaTeX to paste into a
#' manuscript. It answers how to put a result into a paper without
#' formatting it by hand.
#'
#' Column names become headings (underscores read as spaces, a leading
#' `percent` as `%`, the first letter in capitals), text columns are put in title case
#' unless `case = "asis"`, whole numbers are written with thousands
#' separators and no decimals (years and ranks without separators), other
#' numbers with one decimal, and missing values as empty cells. The result
#' itself is not changed.
#'
#' @param x A `scientometrics_result`, the result of a describing verb.
#' @param n The number of rows to show, from the top: one whole number.
#'   Default `NULL`: all of them.
#' @param format `"gt"` (default) for a 'gt' table, or `"latex"` for its
#'   LaTeX.
#' @param case How names read, as in [plot.scientometrics_result()]:
#'   `"title"` (default) or `"asis"`.
#' @param title `TRUE` puts the result's title above the table. Default
#'   `FALSE`.
#'
#' @return A `gt_tbl` object, or for `format = "latex"` one character string
#'   of LaTeX.
#'
#'   Raises `scientometrics_bad_input` when `x` is not a result of a
#'   describing verb, `n` is not a whole number of 1 or more, or `title` is
#'   not `TRUE` or `FALSE`, and `scientometrics_missing_package` when gt is
#'   not installed.
#'
#' @examples
#' papers <- data.frame(
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B"),
#'   PY = c(2020, 2020, 2021)
#' )
#' top <- source_descriptives(papers)
#' if (requireNamespace("gt", quietly = TRUE)) {
#'   table <- result_format(top)
#' }
#' if (requireNamespace("gt", quietly = TRUE)) {
#'   latex <- result_format(top, format = "latex", title = TRUE)
#'   cat(latex)
#' }
#' @seealso [plot_save()] for the figures, [keyword_descriptives()] and the other
#'   describing verbs for the results.
#' @export
result_format <- function(x, n = NULL, format = c("gt", "latex"), case = c("title", "asis"), title = FALSE) {
  format <- .bb_arg(format)
  case <- .bb_arg(case)
  if (!inherits(x, "scientometrics_result")) .bad_input("`x` must be the result of a describing verb")
  if (!is.null(n)) .bb_whole(n, "n")
  if (!isTRUE(title) && !isFALSE(title)) .bad_input("`title` must be TRUE or FALSE")
  .bb_needs_package("gt", "result_format()")
  table <- as.data.frame(x)
  if (!is.null(n)) table <- utils::head(table, n)
  text <- names(table)[vapply(table, is.character, logical(1))]
  if (case == "title") table[text] <- lapply(table[text], .bb_title_case)
  numbers <- names(table)[vapply(table, is.numeric, logical(1))]
  whole <- numbers[vapply(table[numbers], \(v) all(is.na(v) | v == round(v)), logical(1))]
  headings <- stats::setNames(as.list(.bb_heading(names(table))), names(table))
  formatted <- gt::gt(table) |>
    gt::cols_label(.list = headings) |>
    gt::fmt_number(columns = gt::all_of(setdiff(numbers, whole)), decimals = 1) |>
    gt::fmt_number(columns = gt::all_of(setdiff(whole, c("year", "rank"))), decimals = 0) |>
    gt::sub_missing(missing_text = "")
  if (title) formatted <- gt::tab_header(formatted, title = attr(x, "describe")$title)
  if (format == "latex") as.character(gt::as_latex(formatted)) else formatted
}

# Column names as headings: "percent_papers" reads "% papers".
.bb_heading <- function(columns) {
  heading <- gsub("_", " ", columns, fixed = TRUE)
  heading <- sub("^percent ?", "% ", heading)
  heading <- sub("^% $", "%", heading)
  paste0(toupper(substr(heading, 1L, 1L)), substr(heading, 2L, nchar(heading)))
}
