# author_mobility(): the authors whose affiliation moves from one place to another.
#
# The taxonomy is that of Robinson-Garcia et al. (2019). The places of an author are read year by year from the
# papers; the places of the first year are the origin. An author who is later affiliated without any place of the
# origin has broken with it: a migrant. An author with several places whose every year keeps a place of the origin
# is a traveller: directional when the origin is one place and another is added later, non-directional when the
# first year already holds several (then no place can be called the origin), whether or not another is added. An
# author always in one place is not mobile.

# The places of each cell, in their order: an empty place is kept, the last one too ("a;" is two places, the
# second empty), which strsplit() alone would drop. A missing cell has no place.
.mo_slots <- function(cells, sep) {
  cells <- as.character(cells)
  slots <- lapply(strsplit(paste0(cells, sep), sep, fixed = TRUE), trimws)
  slots[is.na(cells)] <- list(character())
  slots
}

# The place of the last entry that is written, 0 when none is.
.mo_filled <- function(slots) {
  vapply(slots, \(slot) if (any(nzchar(slot))) max(which(nzchar(slot))) else 0L, integer(1))
}

# One place, one spelling, so that a change of spelling is not a move. A country written two ways is one country, as
# country_collaboration() counts it, and an institution is one whatever its capitals. A place is shown in its most
# used spelling; a country written under several names (England and Scotland, USA and United States) under the one
# name they share on the map.
.mo_one_place <- function(place, level) {
  if (level == "institution") return(.bb_one_spelling(place))
  key <- .bb_on_unique(place, .bb_country_key)
  upper <- toupper(place)
  names_of <- tapply(upper, key, \(written) length(unique(written)))
  shared <- names_of[key] > 1L
  on_map <- .bb_map_names[match(key, toupper(.bb_map_names))]
  if (identical(place, upper)) on_map <- toupper(on_map)
  unname(ifelse(shared, on_map, .ay_one_name(place, key)))
}

# One row per author, paper and place. `key` tells the authors apart and `followed_by` says how: by the
# "identifier" when the data gives the author one, by the written "name" otherwise.
#
# The names, the places and the identifiers of a paper line up when they can be read as the same number of
# entries: an empty entry at the end ("a;" beside "First; Last") is an author whose identifier, or place, is
# not known, and a paper with no identifiers at all beside papers that have them is a paper of authors whose
# identifiers are not known. A paper whose lists differ in what is written (two names, three countries) cannot
# be placed and is left out, and counted.
.mo_authorships <- function(data, place_column, sep, by_name = TRUE) {
  names_of <- .mo_slots(data$AU, sep)
  places_of <- .mo_slots(data[[place_column]], sep)
  years <- .bb_near_years(data$PY)
  stated <- !is.na(data$AU) & !is.na(data[[place_column]]) & !is.na(years)
  identified <- "author_ids" %in% names(data) && any(!is.na(data$author_ids))
  ids_of <- if (identified) .mo_slots(data$author_ids, sep) else rep(list(character()), nrow(data))
  no_ids <- if (identified) is.na(data$author_ids) else rep(TRUE, nrow(data))
  # The entries a paper needs (to its last written one) and those it can have (with the empty ones at the end).
  needed <- pmax(.mo_filled(names_of), .mo_filled(places_of), .mo_filled(ids_of))
  room <- pmin(lengths(names_of), lengths(places_of), ifelse(no_ids, Inf, lengths(ids_of)))
  lined <- stated & needed > 0L & needed <= room
  rows <- which(lined)
  size <- needed[rows]
  padded <- \(slots) unlist(Map(\(slot, entries) c(slot, rep("", entries))[seq_len(entries)], slots[rows], size),
                            use.names = FALSE)
  long <- data.frame(paper = rep.int(rows, size), year = rep.int(years[rows], size),
                     name = as.character(padded(names_of)), place = as.character(padded(places_of)),
                     stringsAsFactors = FALSE)
  # An identifier is one author within its database. An author without one is known by the written name
  # alone, as every author is in data without identifiers: an empty identifier is not one author.
  id <- as.character(padded(ids_of))
  source <- if ("DB" %in% names(data)) as.character(data$DB)[long$paper] else rep("", nrow(long))
  known <- !is.na(id) & nzchar(id) & toupper(id) != "NA"
  long$followed_by <- ifelse(known, "identifier", "name")
  long$key <- ifelse(known, paste(ifelse(is.na(source), "", source), id, sep = ":"),
                     paste0("name:", toupper(.au_variant_key(long$name, "accents"))))
  # An author at two places on one paper has them written "A | B".
  several <- strsplit(long$place, "|", fixed = TRUE)
  long <- long[rep.int(seq_len(nrow(long)), lengths(several)), ]
  long$place <- trimws(unlist(several, use.names = FALSE))
  # An entry with no name is no author a reader could be shown, and one with no place says nothing of a move.
  long <- long[!is.na(long$place) & nzchar(long$place) & toupper(long$place) != "NA" & nzchar(long$name), ]
  long$place <- .mo_one_place(long$place, if (place_column == "AU_CO") "country" else "institution")
  unnamed <- long$followed_by == "name"
  no_identifier <- length(unique(paste(long$paper, long$key)[unnamed]))
  if (!by_name) long <- long[!unnamed, ]
  attr(long, "identified") <- identified
  attr(long, "left_out") <- sum(stated & !lined)
  attr(long, "no_identifier") <- no_identifier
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
#' * a **traveller** has several places, and every year keeps a place of the
#'   origin. A traveller is `"directional"` when the origin is one place and
#'   another is added later, and `"nondirectional"` when the first year
#'   already holds several places, so that no one place is the origin. A
#'   non-directional traveller need not add a place: an author in Japan and
#'   Korea in the first year and in Japan afterwards is one;
#' * an author always in one place is **not mobile**.
#'
#' A change of spelling is not a move. Capitals are overlooked, and a country
#' written two ways (`"USA"`, `"United States"`) is one country, as in
#' [country_collaboration()]; England, Scotland, Wales and Northern Ireland
#' are the United Kingdom. A country written under several names is shown
#' under the one they share on the map (`"UK"`).
#'
#' Only what the papers show is seen: a move that leaves no paper before or
#' after it is not found, and the year of a move is the year of the first
#' paper from the new place.
#'
#' An author is followed from paper to paper by the identifier the data gives
#' (the column `author_ids` of a Scopus or OpenAlex export, one entry per
#' author), and an author with no identifier is followed by the written name.
#' A name is a weaker thread: it splits one author written two ways and joins
#' two people written alike, who then look like one author who moved. The
#' message counts the authors followed each way, the column `followed_by`
#' says which for every author listed, and `by_name = FALSE` leaves out the
#' authors with no identifier. Clean the names first with [author_clean()].
#'
#' @param data A bibliography, one row per paper, with the place of each
#'   author in the order of the authors: for countries the column `country`
#'   that [country_extract()] adds (or `AU_CO`).
#' @param level The places compared: `"country"` (the default) or
#'   `"institution"`. The institution of each author is read from the
#'   addresses of Scopus CSV, Web of Science, Dimensions and PubMed exports.
#'   Records of the OpenAlex API state it in the column
#'   `author_institutions`, which [institution_clean()] adds to the other
#'   exports, so that merges made there count. Other data needs a column
#'   `institutions` with one entry per author.
#' @param n The mobile authors shown, those with most papers first: a whole
#'   number, or `Inf` or `"all"` for every one. Default 20. It is the same
#'   authors everywhere: the table `authors` lists them, and both figures
#'   (the flows, and the map) draw the moves of those authors and of no
#'   other, so `n = 1` is one author and that author's one move. A figure
#'   that does not draw every mobile author says so in its caption: a
#'   traveller with no one origin is in no flow, and a country the map does
#'   not hold has no arrow. The tables `types`, `flows` and `places` always
#'   count every author read.
#' @param by_name Whether an author with no identifier is followed by the
#'   written name: `TRUE` (the default) or `FALSE`, which leaves those
#'   authorships out and counts them in the message. With `FALSE`, data
#'   that has no identifiers at all has no author to follow and is refused.
#' @param min_papers The fewest papers with a place and a year an author
#'   needs to be read: a whole number of 2 or more, since one paper shows no
#'   move. Default 2.
#' @param span The years read, as `c(first, last)`. Default `NULL`: all.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#' @param sep The separator between the authors of a paper. Default `";"`.
#' @param plot Whether to draw as well: `FALSE` (the default) or `TRUE`, the
#'   flows of the authors shown, migrants and travellers apart. `plot(x, type
#'   = "map")` and [plot_map()] draw those flows as arrows on a map of the
#'   world, each country shaded by its migrants in less its migrants out
#'   among the authors shown. `plot(x, type = "network")` draws them as a
#'   directed network, an arrow from each origin to each destination as wide
#'   as its authors, and a node as large as its in-degree, the number of
#'   places its arrivals come from. [plot_network()] draws the same and takes
#'   the arguments of [cograph::splot()].
#'
#' @return A `scientometrics_result`. Its main table `authors` has one row
#'   per mobile author, most papers first: `rank`, `name`, `type`
#'   (`"migrant"` or `"traveller"`), `direction` (of a traveller),
#'   `origin` (the places of the first year), `destination` (the first new
#'   place; `NA` for a non-directional traveller), `destinations` (every new
#'   place, in the order of the first paper from each; `NA` when none is
#'   added), `first_year`, `move_year` (the year of the first
#'   paper from a new place), `last_year`, `papers`, `places`, `returned`
#'   (of a migrant) and `followed_by` (`"identifier"` or `"name"`: how the
#'   author was followed from paper to paper). Further tables, taken with
#'   [get_results()]:
#'   * `types`: the authors of each type and their percent of the authors read;
#'   * `flows`: one row per pair `from` and `to`, with `migrants`,
#'     `travellers` and `authors`, the largest first. A non-directional
#'     traveller has no origin and is in no flow;
#'   * `places`: one row per place, with `authors` (ever there),
#'     `not_mobile`, `emigrants` and `immigrants` (migrants out and in),
#'     `travellers_out`, `travellers_in`, and `net` (immigrants less
#'     emigrants).
#'
#'   A message counts the authors followed by their identifiers and those
#'   followed by name only, the authorships left out by `by_name = FALSE`,
#'   and the papers left out because their authors and places do not line
#'   up. An empty entry at the end of a list (`"A1;"` beside two authors) is
#'   an author whose identifier or place is not known, and such a paper is
#'   read. Raises `scientometrics_bad_input` when `data` has no place of each
#'   author for the `level`, no author has `min_papers` papers, no author
#'   has an identifier and `by_name = FALSE`, or an argument is outside the
#'   values above.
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
author_mobility <- function(data, level = c("country", "institution"), n = 20, min_papers = 2, span = NULL, sep = ";",
                            by_name = TRUE) {
  level <- .bb_arg(level)
  n <- .bb_n(n)
  if (!(isTRUE(by_name) || isFALSE(by_name))) .bad_input("`by_name` must be TRUE or FALSE")
  .bb_whole(min_papers, "min_papers", least = 2)
  .bb_one_string(sep, "sep")
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  # The institution of each author is read here from the addresses, unless the data names it already. What
  # institution_clean() says of the papers is not said: the message below counts the authors.
  if (level == "institution" && !"author_institutions" %in% names(data) &&
      all(c("C1", "authors_with_addresses", "authors_short") %in% names(data)) && any(!is.na(data$authors_with_addresses))) {
    data <- suppressMessages(.institutions_clean(data, output = "minimal"))
  }
  place_column <- if (level == "country") "AU_CO" else if ("author_institutions" %in% names(data)) "author_institutions" else "AU_UN"
  .bb_needs(data, c("AU", "PY", place_column))
  long <- .mo_authorships(data, place_column, sep, by_name)
  if (nrow(long) == 0L && !by_name && attr(long, "no_identifier") > 0L) {
    .bad_input(sprintf("no author has an identifier: with `by_name = FALSE` there is no author to follow (%s authorships have a name alone)",
                       format(attr(long, "no_identifier"), big.mark = ",")))
  }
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
  # How each author was followed: an author is one key, and a key is of one kind.
  people$key <- names(each)
  people$followed_by <- read$followed_by[match(people$key, read$key)]
  mobile <- people[people$type != "not mobile", ]
  # The key last, so that two authors alike in papers and name keep one order whatever the order of the papers.
  mobile <- mobile[order(-mobile$papers, mobile$name, mobile$key, method = "radix"), ]
  shown <- utils::head(mobile, n)
  authors <- data.frame(rank = rank(-shown$papers, ties.method = "min"),
                        shown[c("name", "type", "direction", "origin", "destination", "destinations", "first_year",
                                "move_year", "last_year", "papers", "places", "returned", "followed_by")],
                        stringsAsFactors = FALSE)
  # The move of every mobile author, in the order of the table: the figures draw those of the authors shown.
  moves <- data.frame(from = mobile$from, to = mobile$destination, type = mobile$type, stringsAsFactors = FALSE)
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
  message(sprintf("author_mobility: %s authors with %s or more papers read, %s%s%s",
                  format(nrow(people), big.mark = ","), format(min_papers), .mo_followed(people$followed_by),
                  if (!by_name && attr(long, "no_identifier") > 0L) {
                    sprintf("; %s authorships with no identifier left out (`by_name = FALSE`)",
                            format(attr(long, "no_identifier"), big.mark = ","))
                  } else "",
                  if (attr(long, "left_out") > 0L) sprintf("; %s papers left out (authors and %s do not line up)",
                                                           format(attr(long, "left_out"), big.mark = ","),
                                                           if (level == "country") "countries" else "institutions") else ""))
  title <- sprintf("Mobility of authors between %s: %s migrants and %s travellers among %s authors with %s or more papers",
                   if (level == "country") "countries" else "institutions",
                   format(sum(people$type == "migrant"), big.mark = ","), format(sum(people$type == "traveller"), big.mark = ","),
                   format(nrow(people), big.mark = ","), format(min_papers))
  .bb_result(authors, "mobility", "authors", title,
             list(tables = list(types = kinds, flows = flows, places = places), level = level, moves = moves),
             ranking = TRUE)
}

# How the authors read were followed, for the message: by their identifiers, by their names, or some by each.
# "Told apart by their identifiers" is said only when every author has one.
.mo_followed <- function(followed_by) {
  by_id <- sum(followed_by == "identifier")
  named <- sum(followed_by == "name")
  if (named == 0L) return("told apart by their identifiers")
  caution <- "two people who share a name cannot be told apart"
  if (by_id == 0L) {
    return(sprintf("followed by their written names: %s (clean the names first with author_clean())", caution))
  }
  sprintf("%s followed by their identifiers and %s by name only, having no identifier: %s (`by_name = FALSE` leaves them out)",
          format(by_id, big.mark = ","), format(named, big.mark = ","), caution)
}

# The moves the figures draw: those of the authors of `table`, the authors shown, who are the first of
# `about$moves` (every mobile author, in the order of the table). `flows` counts them by origin and end,
# `listed` and `mobile` say how many authors are shown and how many there are, and `undirected` how many of the
# authors shown have no one origin, and so no flow.
.mo_shown <- function(table, about) {
  moves <- about$moves
  if (is.null(moves) || nrow(table) > nrow(moves)) {
    .bad_input("this result of author_mobility() does not hold the moves of its authors: make it again")
  }
  listed <- utils::head(moves, nrow(table))
  directed <- listed[!is.na(listed$from) & !is.na(listed$to), ]
  flows <- if (nrow(directed) == 0L) {
    data.frame(from = character(), to = character(), migrants = numeric(), travellers = numeric(), authors = numeric())
  } else {
    counted <- stats::aggregate(list(migrants = directed$type == "migrant", travellers = directed$type == "traveller"),
                                list(from = directed$from, to = directed$to), sum)
    counted$authors <- counted$migrants + counted$travellers
    counted[order(-counted$authors, counted$from, counted$to, method = "radix"), ]
  }
  rownames(flows) <- NULL
  list(flows = flows, directed = directed, listed = nrow(listed), mobile = nrow(moves),
       undirected = nrow(listed) - nrow(directed))
}

# What a figure says below it when it does not draw every mobile author: how many are shown, and how many of
# those have no flow or no arrow. NULL when the figure draws all of them. It is the caption of the figure, which
# stays on a figure that is drawn or saved without its title.
.mo_note <- function(shown, off_map = 0L) {
  count <- \(value) format(value, big.mark = ",", trim = TRUE)
  parts <- c(
    if (shown$listed < shown$mobile) {
      sprintf("The %s mobile authors with most papers, of %s", count(shown$listed), count(shown$mobile))
    },
    if (shown$undirected > 0L) {
      sprintf("%s of the authors shown have no one origin and are in no flow", count(shown$undirected))
    },
    if (off_map > 0L) sprintf("%s of the authors shown move to or from a place the map does not hold", count(off_map)))
  if (length(parts) == 0L) NULL else paste(parts, collapse = "; ")
}

# The flows of the authors shown, migrants and travellers apart; with `type = "map"`, those flows on a map of the
# world; with `type = "network"`, as arrows between places.
.bb_plot_mobility <- function(table, about, type = "flows") {
  if (!(is.character(type) && length(type) == 1L && type %in% c("flows", "map", "network"))) {
    .bad_input("`type` must be \"flows\", \"map\" or \"network\" for a result of author_mobility()")
  }
  shown <- .mo_shown(table, about)
  if (type == "map") return(.mo_map(about, shown))
  flows <- shown$flows
  if (nrow(flows) == 0L) {
    .no_figure("none of the authors shown moves from one place to another: there is no flow to draw")
  }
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
    ggplot2::labs(title = about$title, caption = .mo_note(shown), x = "Authors", y = NULL, fill = NULL, linetype = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top", panel.grid.major.y = ggplot2::element_blank())
}

# The moves of the authors shown as a network for plot_network(): an arrow from each origin to each destination, as
# wide as its authors, and a node as large as its in-degree.
.mo_network <- function(table, about) {
  flows <- .mo_shown(table, about)$flows
  if (nrow(flows) == 0L) {
    .no_figure("none of the authors shown moves from one place to another: there is no flow to draw")
  }
  links <- data.frame(from = flows$from, to = flows$to, weight = flows$authors, stringsAsFactors = FALSE)
  made <- bibnets::to_cograph(links, directed = TRUE)
  made$meta$splot <- list(renderer = "network", defaults = utils::modifyList(.an_style(made, links, TRUE), list(
    # few links in several separate groups: a layout that keeps two linked places near each other
    layout = "kk", arrow_size = 0.7, label_size = 0.7)))
  made
}

# The world with each country shaded by its net migrants among the authors shown (those who came less those who
# left) and an arrow for each of their flows, as wide as its authors. A place the map does not hold (a city, a
# region written as a country) has no arrow, and the figure says how many authors that leaves out.
.mo_map <- function(about, shown) {
  if (!identical(about$level, "country")) .bad_input("a map shows the mobility between countries")
  .bb_needs_package("maps", "a world map")
  flows <- shown$flows
  places <- about$tables$places
  if (nrow(flows) == 0L) {
    .no_figure("none of the authors shown moves from one place to another: there is no flow to draw")
  }
  world <- ggplot2::map_data("world")
  world <- world[world$region != "Antarctica", ]
  regions <- unique(world$region)
  on_map <- \(name) {
    written <- toupper(name)
    ifelse(written %in% names(.bb_map_names), .bb_map_names[written], regions[match(written, toupper(regions))])
  }
  # A country is shaded when an author read was ever there; its shade is of the migrants shown.
  seen <- regions %in% on_map(places$place)
  migrants <- shown$directed[shown$directed$type == "migrant", ]
  came <- on_map(migrants$to)
  left <- on_map(migrants$from)
  net <- .bb_sum_by(rep(1, sum(!is.na(came))), match(came[!is.na(came)], regions), length(regions)) -
    .bb_sum_by(rep(1, sum(!is.na(left))), match(left[!is.na(left)], regions), length(regions))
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
  drawable <- stats::complete.cases(arrows) & !(arrows$x == arrows$xend & arrows$y == arrows$yend)
  off_map <- sum(arrows$authors[!drawable])
  arrows <- arrows[drawable, ]
  if (nrow(arrows) == 0L) .no_figure("none of the flows of the authors shown is between two countries of the map")
  # The smallest first, so that the largest flows lie on top; the place breaks a tie, so that the order is one.
  arrows <- arrows[order(arrows$authors, arrows$x, arrows$y, arrows$xend, arrows$yend), ]
  # The head of an arrow is a triangle of its own, longer for a larger flow, so that it stays hollow whatever the
  # width of the line; the heads are moved apart, and made smaller where that is not enough, until no two meet.
  share <- if (max(arrows$authors) > min(arrows$authors)) {
    (arrows$authors - min(arrows$authors)) / (max(arrows$authors) - min(arrows$authors))
  } else rep(0, nrow(arrows))
  arrows$head <- 2.4 + 2.2 * share
  tips <- .mo_apart(arrows)
  arrows$xend <- tips$x
  arrows$yend <- tips$y
  arrows$head <- tips$head
  drawn <- .mo_curves(arrows)
  paths <- drawn$paths
  heads <- drawn$heads
  limit <- max(abs(world$net), 1, na.rm = TRUE)
  ggplot2::ggplot(world, ggplot2::aes(x = .data$long, y = .data$lat)) +
    # Every country has an outline: one whose arrivals equal its departures is white, and would not be seen.
    ggplot2::geom_polygon(ggplot2::aes(fill = .data$net, group = .data$group), colour = "#7A7A7A", linewidth = .bb_lw(0.15)) +
    ggplot2::scale_fill_gradient2(low = "#D33F6A", mid = "#FFFFFF", high = "#4A6FE3", midpoint = 0, limits = c(-limit, limit),
                                  na.value = "#DCDCDC", name = "Migrants in less migrants out",
                                  breaks = \(limits) unique(round(pretty(limits, n = 5)))) +
    # Each arrow is dashed where it leaves and solid where it arrives, so that its origin is told from its end.
    ggplot2::geom_path(data = paths[paths$half == "origin", ],
                       ggplot2::aes(x = .data$x, y = .data$y, group = .data$flow, linewidth = .data$authors),
                       colour = .bb_palette[3L], linetype = "22", lineend = "butt") +
    ggplot2::geom_path(data = paths[paths$half == "end", ],
                       ggplot2::aes(x = .data$x, y = .data$y, group = .data$flow, linewidth = .data$authors),
                       colour = .bb_palette[3L], lineend = "butt", linejoin = "round") +
    ggplot2::geom_polygon(data = heads, ggplot2::aes(x = .data$x, y = .data$y, group = .data$flow), fill = "#FFFFFF",
                          colour = .bb_palette[3L], linewidth = .bb_lw(0.45), linejoin = "mitre") +
    ggplot2::scale_linewidth_continuous(range = c(.bb_lw(0.3), .bb_lw(1.8)), name = "Authors who moved",
                                        breaks = \(limits) unique(round(pretty(limits, n = 3)))) +
    ggplot2::coord_quickmap() +
    ggplot2::labs(title = about$title, caption = .mo_note(shown, off_map), x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), axis.text = ggplot2::element_blank(),
                   legend.position = "bottom", legend.box = "vertical", legend.margin = ggplot2::margin(0, 0, 0, 0),
                   legend.key.width = ggplot2::unit(10, "mm"), legend.key.height = ggplot2::unit(2.5, "mm"))
}

# The three corners of the head of an arrow from `from` to `to`: its point on `to`, and its foot across the
# line, `head` long (and never more than half the arrow). The line is a curve that bends to one side by a
# quarter of its length, so the head points the way the curve runs where it ends.
.mo_head <- function(from, to, head) {
  bend <- (from + to) / 2 + 0.25 * c(to[2L] - from[2L], from[1L] - to[1L])
  run <- to - bend
  run <- run / max(sqrt(sum(run^2)), 1e-9)
  long <- min(head, sqrt(sum((to - from)^2)) / 2)
  foot <- to - long * run
  side <- 0.42 * long * c(-run[2L], run[1L])
  list(corners = rbind(to, foot + side, foot - side, deparse.level = 0L), foot = foot, long = long, bend = bend)
}

# Whether two triangles meet, each a matrix of three corners (x, y): they do not when a line can be put
# between them, and for two triangles such a line, if there is one, runs along a side of one of them (the
# separating axis theorem). Triangles that only touch meet.
.mo_meet <- function(a, b) {
  sides <- rbind(a[c(2L, 3L, 1L), , drop = FALSE] - a, b[c(2L, 3L, 1L), , drop = FALSE] - b)
  across <- cbind(-sides[, 2L], sides[, 1L])
  on_a <- a %*% t(across)
  on_b <- b %*% t(across)
  apart <- apply(on_a, 2L, max) < apply(on_b, 2L, min) | apply(on_b, 2L, max) < apply(on_a, 2L, min)
  !any(apart)
}

# The pairs of heads that meet, one row per pair (the two numbers of the heads). `corners` is a list of
# triangles; `margin` widens each about its middle first, so that heads kept apart with a margin have clear
# space between them once drawn with the width of their outline.
.mo_meeting <- function(corners, margin = 1) {
  none <- matrix(integer(), ncol = 2L)
  if (length(corners) < 2L) return(none)
  middle <- t(vapply(corners, colMeans, numeric(2)))
  wide <- Map(\(triangle, centre) sweep(sweep(triangle, 2L, centre) * margin, 2L, centre, "+"), corners,
              asplit(middle, 1L))
  reach <- vapply(seq_along(wide), \(i) max(sqrt(rowSums(sweep(wide[[i]], 2L, middle[i, ])^2))), numeric(1))
  # Only two heads near enough to meet are looked at corner by corner.
  near <- which(as.matrix(stats::dist(middle)) <= outer(reach, reach, "+") & upper.tri(diag(length(wide))), arr.ind = TRUE)
  if (nrow(near) == 0L) return(none)
  met <- vapply(seq_len(nrow(near)), \(k) .mo_meet(wide[[near[k, 1L]]], wide[[near[k, 2L]]]), logical(1))
  unname(near[met, , drop = FALSE])
}

# Where each arrow ends and how long its head is, so that the heads of no two arrows meet.
#
# Each arrow first ends short of the middle of its country, on the side it comes from. Then, a bounded number
# of times: the triangles of the heads are worked out as they will be drawn, and of every two that meet (with a
# margin) each end is moved a little away from the middle of the other head. An end goes no further from where
# it started than two and a half times its head, so that an arrow still ends at its country. Heads that still
# meet after that are made smaller, a tenth at a time, until they do not: the procedure always ends, and what
# comes back is the same for the same flows.
.mo_apart <- function(arrows, margin = 1.6, moves = 120L, shrinks = 60L) {
  from <- cbind(arrows$x, arrows$y)
  toward <- from - cbind(arrows$xend, arrows$yend)
  length_of <- pmax(sqrt(rowSums(toward^2)), 1e-9)
  start <- cbind(arrows$xend, arrows$yend) + toward / length_of * pmin(arrows$head, length_of / 3)
  heads_at <- \(at, head) lapply(seq_len(nrow(at)), \(i) .mo_head(from[i, ], at[i, ], head[i])$corners)
  moved <- Reduce(\(at, pass) {
    if (isTRUE(attr(at, "apart"))) return(at)
    corners <- heads_at(at, arrows$head)
    pairs <- .mo_meeting(corners, margin)
    if (nrow(pairs) == 0L) return(structure(at, apart = TRUE))
    middle <- t(vapply(corners, colMeans, numeric(2)))
    away <- middle[pairs[, 1L], , drop = FALSE] - middle[pairs[, 2L], , drop = FALSE]
    far <- sqrt(rowSums(away^2))
    # Two heads on the same spot are parted along the direction each arrow comes from, and by their order.
    same <- far < 1e-9
    way <- toward / length_of
    away[same, 1L] <- way[pairs[same, 1L], 1L] - way[pairs[same, 2L], 1L] + 1e-3 * (pairs[same, 1L] - pairs[same, 2L])
    away[same, 2L] <- way[pairs[same, 1L], 2L] - way[pairs[same, 2L], 2L]
    far <- pmax(sqrt(rowSums(away^2)), 1e-9)
    step <- 0.15 * (arrows$head[pairs[, 1L]] + arrows$head[pairs[, 2L]]) / 2
    push <- away / far * step
    shift <- rowsum(rbind(push, -push), c(pairs[, 1L], pairs[, 2L]), reorder = TRUE)
    at[as.integer(rownames(shift)), ] <- at[as.integer(rownames(shift)), , drop = FALSE] + shift
    # No further from the start than two and a half heads.
    gone <- at - start
    reach <- 2.5 * arrows$head
    over <- pmax(sqrt(rowSums(gone^2)) / reach, 1)
    start + gone / over
  }, seq_len(moves), start)
  attr(moved, "apart") <- NULL
  head <- Reduce(\(head, pass) {
    pairs <- .mo_meeting(heads_at(moved, head), margin)
    if (nrow(pairs) == 0L) return(head)
    crowded <- unique(as.vector(pairs))
    head[crowded] <- 0.9 * head[crowded]
    head
  }, seq_len(shrinks), arrows$head)
  data.frame(x = moved[, 1L], y = moved[, 2L], head = head)
}

# The points of a curved line for each arrow, from its origin to the foot of its head: a quadratic curve that
# bends to one side by a quarter of its length. `half` says which half of the way a point is on; the middle
# point is in both. `heads` holds the three corners of the triangle at the end of each, its point on the end of
# the arrow and its foot across the line.
.mo_curves <- function(arrows, points = 41L) {
  along <- seq(0, 1, length.out = points)
  middle <- (points + 1L) %/% 2L
  each <- lapply(seq_len(nrow(arrows)), \(i) {
    from <- c(arrows$x[i], arrows$y[i])
    to <- c(arrows$xend[i], arrows$yend[i])
    shape <- .mo_head(from, to, arrows$head[i])
    bend <- shape$bend
    x <- (1 - along)^2 * from[1L] + 2 * (1 - along) * along * bend[1L] + along^2 * to[1L]
    y <- (1 - along)^2 * from[2L] + 2 * (1 - along) * along * bend[2L] + along^2 * to[2L]
    # The line stops at the foot of the head, that far back from its point.
    before <- sqrt((x - to[1L])^2 + (y - to[2L])^2) > shape$long
    before[seq_len(middle)] <- TRUE
    end_x <- c(x[before & seq_along(x) >= middle], shape$foot[1L])
    end_y <- c(y[before & seq_along(y) >= middle], shape$foot[2L])
    list(paths = rbind(data.frame(x = x[seq_len(middle)], y = y[seq_len(middle)], flow = i, half = "origin", authors = arrows$authors[i]),
                       data.frame(x = end_x, y = end_y, flow = i, half = "end", authors = arrows$authors[i])),
         heads = data.frame(x = shape$corners[, 1L], y = shape$corners[, 2L], flow = i))
  })
  list(paths = do.call(rbind, lapply(each, `[[`, "paths")), heads = do.call(rbind, lapply(each, `[[`, "heads")))
}
