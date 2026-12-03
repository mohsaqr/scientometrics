# author_mobility(): the authors whose affiliation moves from one place to another.
#
# The taxonomy is that of Robinson-Garcia et al. (2019). The places of an author are read year by year from the
# papers; the places of the first year are the origin. An author who is later affiliated without any place of the
# origin has broken with it: a migrant. An author who adds a place while every year keeps a place of the origin is
# a traveller: directional when the origin is one place, non-directional when the first year already holds several
# (then no place can be called the origin). An author always in one place is not mobile.

# One row per author, paper and place: `key` tells the authors apart (an identifier when the data lines one up
# with each author, the written name otherwise).
.mo_authorships <- function(data, place_column, sep) {
  cut <- \(cells) lapply(strsplit(as.character(cells), sep, fixed = TRUE), trimws)
  names_of <- cut(data$AU)
  places_of <- cut(data[[place_column]])
  years <- .bb_number(data$PY)
  stated <- !is.na(data$AU) & !is.na(data[[place_column]]) & !is.na(years)
  lined <- stated & lengths(names_of) == lengths(places_of)
  identified <- "author_ids" %in% names(data) && any(!is.na(data$author_ids))
  ids_of <- if (identified) cut(data$author_ids)
  if (identified) lined <- lined & !is.na(data$author_ids) & lengths(ids_of) == lengths(names_of)
  rows <- which(lined)
  size <- lengths(names_of[rows])
  long <- data.frame(paper = rep.int(rows, size), year = rep.int(years[rows], size), name = unlist(names_of[rows]),
                     place = unlist(places_of[rows]), stringsAsFactors = FALSE)
  # An identifier is one author within its database.
  long$key <- if (identified) {
    source <- if ("DB" %in% names(data)) as.character(data$DB)[long$paper] else ""
    paste(ifelse(is.na(source), "", source), unlist(ids_of[rows]), sep = ":")
  } else {
    toupper(.au_variant_key(long$name, "accents"))
  }
  if (nrow(long) == 0L) return(long)
  # An author at two places on one paper has them written "A | B".
  several <- strsplit(long$place, "|", fixed = TRUE)
  long <- long[rep.int(seq_len(nrow(long)), lengths(several)), ]
  long$place <- trimws(unlist(several, use.names = FALSE))
  long <- long[!is.na(long$place) & nzchar(long$place) & toupper(long$place) != "NA" & nzchar(long$name), ]
  attr(long, "identified") <- identified
  attr(long, "left_out") <- sum(stated & !lined)
  long
}

# The mobility of one author from the years and places of the papers.
.mo_one <- function(year, place, paper, name) {
  first_seen <- tapply(year, place, min)
  first_year <- min(year)
  origin <- sort(unique(place[year == first_year]))
  every <- unique(place)
  written <- names(sort(table(name), decreasing = TRUE))[1L]
  core <- list(name = written, origin = paste(origin, collapse = "; "), first_year = first_year, last_year = max(year),
               papers = length(unique(paper)), places = length(every))
  none <- list(type = "not mobile", direction = NA_character_, destination = NA_character_,
               destinations = NA_character_, move_year = NA_real_, returned = NA, from = NA_character_)
  if (length(every) == 1L) return(c(core, none))
  at_origin <- tapply(place %in% origin, year, any)
  away <- as.numeric(names(at_origin)[!at_origin])
  new_places <- setdiff(names(sort(first_seen)), origin)
  # The place of the origin with most papers in the first year stands for it in the flows.
  from <- names(sort(table(place[year == first_year]), decreasing = TRUE))[1L]
  moved <- if (length(new_places) > 0L) min(first_seen[new_places]) else NA_real_
  if (length(away) > 0L) {
    left <- min(away)
    back <- any(place %in% origin & year > left)
    return(c(core, list(type = "migrant", direction = NA_character_, destination = new_places[1L],
                        destinations = paste(new_places, collapse = "; "), move_year = moved, returned = back, from = from)))
  }
  directional <- length(origin) == 1L
  c(core, list(type = "traveller", direction = if (directional) "directional" else "nondirectional",
               destination = if (directional) new_places[1L] else NA_character_,
               destinations = if (length(new_places) > 0L) paste(new_places, collapse = "; ") else NA_character_,
               move_year = moved, returned = NA, from = if (directional) from else NA_character_))
}

#' Find the authors who move: migrants and travellers between countries or institutions
#'
#' @description
#' `author_mobility()` reads the affiliation of every author on every paper
#' and finds the authors who are in one place and later in another. It
#' answers "who moved, from where to where and when?", and "which countries
#' send and receive researchers?".
#'
#' The places of an author are read year by year, and the places of the
#' first year are the **origin**. Following Robinson-Garcia et al. (2019):
#'
#' * a **migrant** is later affiliated, in at least one year, without any
#'   place of the origin: the tie with the origin is broken. `returned` says
#'   whether a place of the origin comes back in a later year;
#' * a **traveller** adds a place while every year keeps a place of the
#'   origin. A traveller is `"directional"` when the origin is one place, and
#'   `"nondirectional"` when the first year already holds several places, so
#'   that no one place is the origin;
#' * an author always in one place is **not mobile**.
#'
#' Only what the papers show is seen: a move that leaves no paper before or
#' after it is not found, and the year of a move is the year of the first
#' paper from the new place. Authors are told apart by their identifiers
#' when the data lines one up with each author (a Scopus or OpenAlex export),
#' and by their written names otherwise; names split one author written two
#' ways and join two authors written alike, so clean them first with
#' [author_clean()] and read the result with that in mind.
#'
#' @param data A bibliography, one row per paper, with the place of each
#'   author in the order of the authors: for countries the column `country`
#'   that [country_extract()] adds (or `AU_CO`).
#' @param level The places compared: `"country"` (the default) or
#'   `"institution"`, which needs a column `institutions` with one entry per
#'   author.
#' @param n The number of mobile authors in the main table, those with most
#'   papers first: a whole number, `Inf` or `"all"`. Default 20.
#' @param min_papers The fewest papers with a place and a year an author
#'   needs to be read: a whole number of 2 or more, since one paper shows no
#'   move. Default 2.
#' @param span The years read, as `c(first, last)`. Default `NULL`: all.
#' @param sep The separator between the authors of a paper. Default `";"`.
#' @param plot Whether to draw as well: `FALSE` (the default) or `TRUE`, the
#'   flows with most authors, migrants and travellers apart. `plot(x, type =
#'   "map")` and [figure_map()] draw the flows as arrows on a map of the
#'   world, each country shaded by its migrants in less its migrants out.
#'
#' @return A `scientometrics_result`. Its main table `authors` has one row
#'   per mobile author, most papers first: `rank`, `name`, `type`
#'   (`"migrant"` or `"traveller"`), `direction` (of a traveller),
#'   `origin` (the places of the first year), `destination` (the first new
#'   place), `destinations` (every new place, in the order of the first
#'   paper from each), `first_year`, `move_year` (the year of the first
#'   paper from a new place), `last_year`, `papers`, `places` and `returned`
#'   (of a migrant). Further tables, taken with [get_results()]:
#'   * `types`: the authors of each type and their percent of the authors read;
#'   * `flows`: one row per pair `from` and `to`, with `migrants`,
#'     `travellers` and `authors`, the largest first. A non-directional
#'     traveller has no origin and is in no flow;
#'   * `places`: one row per place, with `authors` (ever there),
#'     `not_mobile`, `emigrants` and `immigrants` (migrants out and in),
#'     `travellers_out`, `travellers_in`, and `net` (immigrants less
#'     emigrants).
#'
#'   Messages say how the authors were told apart and count the papers left
#'   out. Raises `scientometrics_bad_input` when `data` has no place of each
#'   author for the `level`, no author has `min_papers` papers, or an
#'   argument is outside the values above.
#'
#' @references
#' Robinson-Garcia, N., Sugimoto, C. R., Murray, D., Yegros-Yegros, A.,
#' Larivi\enc{è}{e}re, V., & Costas, R. (2019). The many faces of mobility: Using
#' bibliometric data to measure the movement of scientists. *Journal of
#' Informetrics, 13*(1), 50-63. \doi{10.1016/j.joi.2018.11.002}
#'
#' Moed, H. F., & Halevi, G. (2014). A bibliometric approach to tracking
#' international scientific migration. *Scientometrics, 101*(3), 1987-2001.
#' \doi{10.1007/s11192-014-1307-6}
#'
#' @examples
#' papers <- data.frame(
#'   authors = c("Aster A; Birch B", "Aster A; Birch B", "Aster A", "Birch B; Cedar C",
#'               "Cedar C", "Cedar C", "Dahl D", "Dahl D"),
#'   country = c("Finland; Norway", "Finland; Norway", "Sweden", "Norway | Spain; Chile",
#'               "Chile", "Chile", "Japan | Korea", "Japan"),
#'   year = c(2018, 2019, 2021, 2021, 2022, 2023, 2019, 2020)
#' )
#' moved <- author_mobility(papers)
#' moved
#' get_results(moved, analysis = "flows")
#' get_results(moved, analysis = "places")
#' @seealso [country_extract()] for the country of each author;
#'   [country_collaboration()] for papers written across countries;
#'   [authorship_survival()] for how long authors stay in a field.
#' @export
author_mobility <- function(data, level = c("country", "institution"), n = 20, min_papers = 2, span = NULL, sep = ";") {
  level <- match.arg(level)
  n <- .bb_n(n)
  .bb_whole(min_papers, "min_papers", least = 2)
  .bb_one_string(sep, "sep")
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  place_column <- if (level == "country") "AU_CO" else "AU_UN"
  .bb_needs(data, c("AU", "PY", place_column))
  long <- .mo_authorships(data, place_column, sep)
  if (nrow(long) == 0L) {
    .bad_input(sprintf("no paper states the %s of each of its authors, one entry per author%s", level,
                       if (level == "country") "; country_extract() adds it" else ""))
  }
  papers_of <- tapply(long$paper, long$key, \(papers) length(unique(papers)))
  read <- long[long$key %in% names(papers_of)[papers_of >= min_papers], ]
  if (nrow(read) == 0L) .bad_input(sprintf("no author has %s papers with a %s and a year", format(min_papers), level))
  each <- lapply(split(read, read$key), \(one) .mo_one(one$year, one$place, one$paper, one$name))
  people <- data.frame(lapply(stats::setNames(nm = names(each[[1L]])), \(field) {
    unlist(lapply(each, `[[`, field), use.names = FALSE)
  }), stringsAsFactors = FALSE)
  mobile <- people[people$type != "not mobile", ]
  mobile <- mobile[order(-mobile$papers, mobile$name, method = "radix"), ]
  shown <- utils::head(mobile, n)
  authors <- data.frame(rank = rank(-shown$papers, ties.method = "min"),
                        shown[c("name", "type", "direction", "origin", "destination", "destinations", "first_year",
                                "move_year", "last_year", "papers", "places", "returned")], stringsAsFactors = FALSE)
  kinds <- data.frame(type = c("not mobile", "migrant", "traveller", "traveller"),
                      direction = c(NA, NA, "directional", "nondirectional"), stringsAsFactors = FALSE)
  kinds$authors <- vapply(seq_len(nrow(kinds)), \(i) {
    sum(people$type == kinds$type[i] & (is.na(kinds$direction[i]) | people$direction %in% kinds$direction[i]))
  }, numeric(1))
  kinds$percent <- 100 * kinds$authors / nrow(people)
  directed <- mobile[!is.na(mobile$from) & !is.na(mobile$destination), ]
  flows <- if (nrow(directed) == 0L) {
    data.frame(from = character(), to = character(), migrants = numeric(), travellers = numeric(), authors = numeric())
  } else {
    counted <- stats::aggregate(list(migrants = directed$type == "migrant", travellers = directed$type == "traveller"),
                                list(from = directed$from, to = directed$destination), sum)
    counted$authors <- counted$migrants + counted$travellers
    counted[order(-counted$authors, counted$from, counted$to, method = "radix"), ]
  }
  count <- \(values, among) as.numeric(table(factor(values, levels = among)))
  among <- sort(unique(read$place))
  ever <- tapply(read$key, read$place, \(keys) length(unique(keys)))
  places <- data.frame(place = among, authors = as.numeric(ever[among]),
                       not_mobile = count(people$origin[people$type == "not mobile"], among),
                       emigrants = count(directed$from[directed$type == "migrant"], among),
                       immigrants = count(directed$destination[directed$type == "migrant"], among),
                       travellers_out = count(directed$from[directed$type == "traveller"], among),
                       travellers_in = count(directed$destination[directed$type == "traveller"], among),
                       stringsAsFactors = FALSE)
  places$net <- places$immigrants - places$emigrants
  places <- places[order(-places$authors, places$place, method = "radix"), ]
  rownames(flows) <- NULL
  rownames(places) <- NULL
  message(sprintf("author_mobility: %s authors with %s or more papers read, told apart by %s%s",
                  format(nrow(people), big.mark = ","), format(min_papers),
                  if (attr(long, "identified")) "their identifiers" else "their written names (clean them first with author_clean())",
                  if (attr(long, "left_out") > 0L) sprintf("; %s papers left out (authors and %s do not line up)",
                                                           format(attr(long, "left_out"), big.mark = ","),
                                                           if (level == "country") "countries" else "institutions") else ""))
  title <- sprintf("Mobility of authors between %s: %s migrants and %s travellers among %s authors with %s or more papers",
                   if (level == "country") "countries" else "institutions",
                   format(sum(people$type == "migrant"), big.mark = ","), format(sum(people$type == "traveller"), big.mark = ","),
                   format(nrow(people), big.mark = ","), format(min_papers))
  .bb_result(authors, "mobility", "authors", title,
             list(tables = list(types = kinds, flows = flows, places = places), level = level), ranking = TRUE)
}

# The flows with most authors, migrants and travellers apart; or, with `type = "map"`, the flows on a map of the
# world.
.bb_plot_mobility <- function(table, about, type = "flows") {
  if (!(is.character(type) && length(type) == 1L && type %in% c("flows", "map"))) {
    .bad_input("`type` must be \"flows\" or \"map\" for a result of author_mobility()")
  }
  if (type == "map") return(.mo_map(about))
  flows <- utils::head(about$tables$flows, 20L)
  if (is.null(flows) || nrow(flows) == 0L) .bad_input("no author moves from one place to another: there is no flow to draw")
  label <- make.unique(sprintf("%s to %s", .bb_short(flows$from, 22L), .bb_short(flows$to, 22L)))
  order_of <- rev(label)
  long <- data.frame(flow = factor(rep(label, times = 2L), levels = order_of),
                     kind = factor(rep(c("Migrants", "Travellers"), each = nrow(flows)), levels = c("Travellers", "Migrants")),
                     authors = c(flows$migrants, flows$travellers))
  totals <- data.frame(flow = factor(label, levels = order_of), authors = flows$authors,
                       label = format(flows$authors, big.mark = ",", trim = TRUE))
  ggplot2::ggplot(long, ggplot2::aes(x = .data$authors, y = .data$flow)) +
    ggplot2::geom_col(ggplot2::aes(fill = .data$kind, linetype = .data$kind), colour = "#000000", linewidth = .bb_lw(0.3),
                      width = 0.7) +
    ggplot2::geom_text(data = totals, ggplot2::aes(label = .data$label), hjust = -0.3, size = 3.4) +
    ggplot2::scale_fill_manual(values = c(Migrants = .bb_palette[1L], Travellers = .bb_palette[2L])) +
    ggplot2::scale_linetype_manual(values = c(Migrants = "solid", Travellers = "dashed")) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, 0.12)), labels = \(v) format(v, big.mark = ",")) +
    ggplot2::labs(title = about$title, x = "Authors", y = NULL, fill = NULL, linetype = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top", panel.grid.major.y = ggplot2::element_blank())
}

# The world with each country shaded by its net migrants (those who came less those who left) and an arrow for
# each of the 30 flows with most authors, as wide as its authors. A place the map does not hold (a city, a region
# written as a country) is left out.
.mo_map <- function(about) {
  if (!identical(about$level, "country")) .bad_input("a map shows the mobility between countries")
  .bb_needs_package("maps", "a world map")
  flows <- about$tables$flows
  places <- about$tables$places
  if (is.null(flows) || nrow(flows) == 0L) .bad_input("no author moves from one place to another: there is no flow to draw")
  world <- ggplot2::map_data("world")
  world <- world[world$region != "Antarctica", ]
  regions <- unique(world$region)
  on_map <- \(name) {
    written <- toupper(name)
    ifelse(written %in% names(.bb_map_names), .bb_map_names[written], regions[match(written, toupper(regions))])
  }
  region <- on_map(places$place)
  placed <- !is.na(region)
  net <- .bb_sum_by(places$net[placed], match(region[placed], regions), length(regions))
  seen <- regions %in% region[placed]
  world$net <- ifelse(seen, net, NA_real_)[match(world$region, regions)]
  # The middle of each country: of its largest piece, so that Alaska does not pull the United States west.
  piece <- stats::aggregate(cbind(long, lat) ~ region + group, data = world,
                            FUN = \(v) c(middle = mean(range(v)), spread = diff(range(v))))
  size <- piece$long[, "spread"] * piece$lat[, "spread"]
  largest <- piece[order(piece$region, -size), ]
  largest <- largest[!duplicated(largest$region), ]
  at <- \(name, column) largest[[column]][match(on_map(name), largest$region), "middle"]
  arrows <- data.frame(x = at(flows$from, "long"), y = at(flows$from, "lat"), xend = at(flows$to, "long"),
                       yend = at(flows$to, "lat"), authors = flows$authors)
  arrows <- utils::head(arrows[stats::complete.cases(arrows) & !(arrows$x == arrows$xend & arrows$y == arrows$yend), ], 30L)
  if (nrow(arrows) == 0L) .bad_input("none of the flows is between two countries of the map")
  # The smallest first, so that the largest flows lie on top.
  arrows <- arrows[order(arrows$authors), ]
  limit <- max(abs(world$net), 1, na.rm = TRUE)
  ggplot2::ggplot(world, ggplot2::aes(x = .data$long, y = .data$lat)) +
    ggplot2::geom_polygon(ggplot2::aes(fill = .data$net, group = .data$group), colour = "#FFFFFF", linewidth = .bb_lw(0.2)) +
    ggplot2::scale_fill_gradient2(low = "#D33F6A", mid = "#FFFFFF", high = "#4A6FE3", midpoint = 0, limits = c(-limit, limit),
                                  na.value = "#E6E6E6", name = "Migrants in less migrants out") +
    ggplot2::geom_curve(data = arrows, ggplot2::aes(x = .data$x, y = .data$y, xend = .data$xend, yend = .data$yend,
                                                    linewidth = .data$authors), colour = "#000000", curvature = 0.25,
                        lineend = "round", arrow = grid::arrow(length = grid::unit(2.2, "mm"), type = "closed")) +
    ggplot2::scale_linewidth_continuous(range = c(.bb_lw(0.3), .bb_lw(1.8)), name = "Authors who moved",
                                        breaks = \(limits) unique(round(pretty(limits, n = 3)))) +
    ggplot2::coord_quickmap() +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), axis.text = ggplot2::element_blank(),
                   legend.position = "bottom", legend.box = "vertical", legend.margin = ggplot2::margin(0, 0, 0, 0),
                   legend.key.width = ggplot2::unit(10, "mm"), legend.key.height = ggplot2::unit(2.5, "mm"))
}
