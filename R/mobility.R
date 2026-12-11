# author_mobility(): the authors whose affiliation moves from one place to another.
#
# The taxonomy is that of Robinson-Garcia et al. (2019). The places of an author are read year by year from the
# papers; the places of the first year are the origin. An author who is later affiliated without any place of the
# origin has broken with it: a migrant. An author with several places whose every year keeps a place of the origin
# is a traveller: directional when the origin is one place and another is added later, non-directional when the
# first year already holds several (then no place can be called the origin), whether or not another is added. An
# author always in one place is not mobile.

# The slots laid end to end, with each cell's end and last written slot. Appending the separator keeps a
# trailing empty slot ("a;" is two slots); a missing cell has none.
.mo_slots <- function(cells, sep) {
  cells <- as.character(cells)
  slots <- strsplit(paste0(cells, sep), sep, fixed = TRUE)
  slots[is.na(cells)] <- list(character())
  size <- lengths(slots)
  term <- as.character(unlist(slots, use.names = FALSE))
  rm(slots)
  term <- .bb_on_unique(term, trimws)
  end <- cumsum(if (sum(size) > .Machine$integer.max) as.numeric(size) else size)
  written <- which(nzchar(term))
  last <- c(0L, written)[findInterval(end, written) + 1L]
  list(term = term, size = size, end = end, needed = pmax.int(0L, last - (end - size)))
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
  ids_of <- if (identified) .mo_slots(data$author_ids, sep)
  no_ids <- if (identified) is.na(data$author_ids)
  # The entries a paper needs (to its last written one) and those it can have (with the empty ones at the end).
  needed <- pmax.int(names_of$needed, places_of$needed, if (identified) ids_of$needed else 0L)
  room <- pmin.int(names_of$size, places_of$size, if (identified) ifelse(no_ids, Inf, ids_of$size) else Inf)
  lined <- stated & needed > 0L & needed <= room
  rows <- which(lined)
  size <- needed[rows]
  read_slots <- \(slots, rows, size) slots$term[rep.int(c(0L, slots$end)[rows], size) + sequence(size)]
  long <- data.frame(paper = rep.int(rows, size), year = rep.int(years[rows], size),
                     name = read_slots(names_of, rows, size), place = read_slots(places_of, rows, size),
                     stringsAsFactors = FALSE)
  rm(names_of, places_of)
  # An identifier is one author within its database. An author without one is known by the written name
  # alone, as every author is in data without identifiers: an empty identifier is not one author.
  id <- rep("", nrow(long))
  if (identified) {
    has_ids <- !no_ids[rows]
    id[rep.int(has_ids, size)] <- read_slots(ids_of, rows[has_ids], size[has_ids])
  }
  rm(ids_of)
  known <- !is.na(id) & nzchar(id) & toupper(id) != "NA"
  long$followed_by <- ifelse(known, "identifier", "name")
  long$key <- long$followed_by
  if (any(known)) {
    source <- if ("DB" %in% names(data)) as.character(data$DB)[long$paper[known]] else ""
    long$key[known] <- paste(ifelse(is.na(source), "", source), id[known], sep = ":")
  }
  if (any(!known)) {
    long$key[!known] <- .bb_on_unique(long$name[!known], \(name) paste0("name:", toupper(.au_variant_key(name, "accents"))))
  }
  rm(id, known)
  # An author at two places on one paper has them written "A | B".
  places <- unique(long$place)
  several <- strsplit(places, "|", fixed = TRUE)
  place <- match(long$place, places)
  times <- lengths(several)[place]
  if (any(times != 1L)) long <- long[rep.int(seq_len(nrow(long)), times), ]
  long$place <- .bb_on_unique(as.character(unlist(several[place], use.names = FALSE)), trimws)
  rm(places, several, place, times)
  # An entry with no name is no author a reader could be shown, and one with no place says nothing of a move.
  long <- long[!is.na(long$place) & nzchar(long$place) & toupper(long$place) != "NA" & nzchar(long$name), ]
  long$place <- .mo_one_place(long$place, if (place_column == "AU_CO") "country" else "institution")
  unnamed <- long$followed_by == "name"
  no_identifier <- sum(.bb_first_of(long$paper[unnamed], long$key[unnamed]))
  if (!by_name) long <- long[!unnamed, ]
  attr(long, "identified") <- identified
  attr(long, "left_out") <- sum(stated & !lined)
  attr(long, "no_identifier") <- no_identifier
  long
}

# The original classification for values that need per-author factor or sort semantics.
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

# Starts of runs in two columns already ordered by the pair.
.mo_pair_starts <- function(author, value) {
  last <- length(author)
  if (!last) return(integer())
  which(c(TRUE, author[-1L] != author[-last] | value[-1L] != value[-last]))
}

# The most frequent ranked value of each author, with ties in rank order.
.mo_mode <- function(author, value, bins) {
  result <- rep(NA_integer_, bins)
  if (!length(author)) return(result)
  ordered <- order(author, value, method = "radix")
  runs <- .mo_pair_starts(author[ordered], value[ordered])
  group <- author[ordered[runs]]
  used <- diff(c(runs, length(ordered) + 1L))
  best <- order(group, -used, method = "radix")
  best <- best[!duplicated(group[best])]
  result[group[best]] <- value[ordered[runs[best]]]
  result
}

# Group the placed papers once. The author's row has the order of split() on the qualifying keys.
.mo_people <- function(long, min_papers, level) {
  keys <- unique(long$key)
  author <- match(long$key, keys)
  once <- .bb_first_pairs(author, long$paper, max(long$paper))
  papers <- tabulate(author[once], nbins = length(keys))
  rm(once)
  held <- which(papers >= min_papers)
  if (!length(held)) .bad_input(sprintf("no author has %s papers with a %s and a year", format(min_papers), level))
  held <- held[order(keys[held])]
  bins <- length(held)
  keep <- papers[author] >= min_papers
  if (!all(keep)) long <- long[keep, , drop = FALSE]
  key <- keys[held]
  author <- match(long$key, key)
  papers <- papers[held]
  rm(keys, held, keep)

  # Rank distinct labels in the current locale before doing the larger integer sorts.
  places <- sort(unique(long$place), na.last = TRUE)
  place <- match(long$place, places)
  spellings <- sort(unique(long$name))
  name <- match(long$name, spellings)
  written <- spellings[.mo_mode(author, name, bins)]
  # Distinct spellings that collate equally can be ordered differently by sort() or factor()
  # on each author's own values. The same applies to years that factor() cannot round-trip.
  collate_ties <- \(label) {
    after <- which(label[-1L] <= label[-length(label)]) + 1L
    c(after - 1L, after)
  }
  tied_names <- collate_ties(spellings)
  tied_places <- collate_ties(places)
  unusual_year <- !is.finite(long$year) | long$year != trunc(long$year) | abs(long$year) >= 1e15 | long$year == 0
  fallback <- unique(c(author[unusual_year], author[is.na(long$place)],
                       if (length(tied_names)) author[name %in% tied_names],
                       if (length(tied_places)) author[place %in% tied_places]))
  rm(name, spellings, unusual_year)

  # The first row of each author-place run gives its first year. Places within an author
  # are already in locale order, so a stable sort by year keeps the old first-seen ties.
  ordered <- order(author, place, long$year, method = "radix")
  starts <- .mo_pair_starts(author[ordered], place[ordered])
  pair_author <- author[ordered[starts]]
  pair_place <- place[ordered[starts]]
  pair_year <- long$year[ordered[starts]]
  spread <- tabulate(pair_author, nbins = bins)
  ever <- tabulate(pair_place, nbins = length(places))
  by_year <- order(pair_author, pair_year, method = "radix")
  first_year <- pair_year[by_year[!duplicated(pair_author[by_year])]]
  origin <- pair_year == first_year[pair_author]
  arrivals <- by_year[!origin[by_year]]
  first_move <- arrivals[!duplicated(pair_author[arrivals])]
  # Only authors with several origins or destinations need a collapsed string.
  joined <- \(rows) {
    group <- pair_author[rows]
    label <- places[pair_place[rows]]
    repeated <- duplicated(group) | duplicated(group, fromLast = TRUE)
    text <- rep(NA_character_, bins)
    text[group[!repeated]] <- label[!repeated]
    if (any(repeated)) {
      text[unique(group[repeated])] <- vapply(split(label[repeated], group[repeated]), paste,
                                              character(1), collapse = "; ", USE.NAMES = FALSE)
    }
    text
  }
  origins <- joined(which(origin))
  destinations <- joined(arrivals)
  directional <- tabulate(pair_author[origin], nbins = bins) == 1L
  destination <- rep(NA_character_, bins)
  destination[pair_author[first_move]] <- places[pair_place[first_move]]
  moved <- rep(NA_real_, bins)
  moved[pair_author[first_move]] <- pair_year[first_move]
  at_origin <- logical(length(author))
  at_origin[ordered] <- rep.int(origin, diff(c(starts, length(ordered) + 1L)))
  rm(ordered, starts, by_year, pair_author, pair_place, pair_year, origin, arrivals, first_move)

  # Sort origin rows first within each author-year. A year is away exactly when its first row is away.
  mobile <- which(spread[author] > 1L)
  presence <- mobile[order(author[mobile], long$year[mobile], !at_origin[mobile], method = "radix")]
  first_presence <- presence[.mo_pair_starts(author[presence], long$year[presence])]
  away <- first_presence[!at_origin[first_presence]]
  away <- away[!duplicated(author[away])]
  rm(mobile, presence, first_presence)
  left <- rep(NA_real_, bins)
  left[author[away]] <- long$year[away]
  migrant <- !is.na(left)
  traveller <- spread > 1L & !migrant
  directed <- migrant | (traveller & directional)
  returned <- rep(NA, bins)
  back <- which(at_origin & long$year > left[author])
  returned[migrant] <- tabulate(author[back], nbins = bins)[migrant] > 0L
  rm(at_origin, away, left, back)
  # A single origin is already known. Multi-origin migrants use the most frequent place in their first year.
  from <- origins
  first_rows <- which(migrant[author] & !directional[author] & long$year == first_year[author])
  if (length(first_rows)) {
    from[migrant & !directional] <- places[.mo_mode(author[first_rows], place[first_rows], bins)[migrant & !directional]]
  }
  people <- data.frame(name = written, origin = origins, first_year = first_year,
                       last_year = .bb_extreme_by(long$year, author, bins, largest = TRUE), papers = papers,
                       places = spread, type = ifelse(migrant, "migrant", ifelse(traveller, "traveller", "not mobile")),
                       direction = ifelse(traveller, ifelse(directional, "directional", "nondirectional"), NA_character_),
                       destination = ifelse(directed, destination, NA_character_), destinations = destinations,
                       move_year = moved, returned = returned, from = ifelse(directed, from, NA_character_),
                       stringsAsFactors = FALSE)
  if (length(fallback)) {
    rows <- which(author %in% fallback)
    original <- lapply(split(rows, author[rows]), \(i) .mo_one(long$year[i], long$place[i], long$paper[i], long$name[i]))
    people[as.integer(names(original)), ] <- lapply(names(people), \(field) {
      unlist(lapply(original, `[[`, field), use.names = FALSE)
    })
  }
  people$key <- key
  people$followed_by <- long$followed_by[match(key, long$key)]
  list(people = people, place = places[!is.na(places)], ever = ever[!is.na(places)])
}

#' Classify the international and institutional mobility of authors
#'
#' @description
#' `author_mobility()` infers the mobility of authors from changes of
#' affiliation between publications, and classifies
#' authors by the countries or institutions of their papers.
#'
#' @section Classification:
#' Let \eqn{O} be the set of countries (or institutions) in the first
#' publication year of an author, the origin, and \eqn{A_t}{A_t} the set in a
#' later year \eqn{t}.
#' * **Not mobile**: one and the same country in all years.
#' * **Migrant**: no country of origin in at least one later year,
#'   \eqn{A_t \cap O = \emptyset}{A_t and O disjoint} for some \eqn{t}. The
#'   column `returned` records a later return to a country of origin.
#' * **Traveller, directional**: several countries in total, with a single
#'   country of origin retained in every year.
#' * **Traveller, non-directional**: several countries of origin, at least one
#'   retained in every year.
#'
#' @section Assumptions:
#' * A stay in a country without a paper in the corpus is not detected.
#' * Homonyms linked by name produce false moves, and name variants conceal true
#'   moves. `by_name = FALSE` restricts the analysis to author identifiers.
#' * Variants of a country name are one country. England, Scotland, Wales and
#'   Northern Ireland are the United Kingdom.
#' @param data A bibliography, one row per paper, with authors, a year, and the
#'   place of each author in byline order. For countries, this is the column
#'   `country` (or `AU_CO`) of [country_extract()].
#' @param level Places compared:
#'   * `"country"` (default);
#'   * `"institution"`: the column `author_institutions`, present in records of
#'     the OpenAlex API and added by [institution_clean()], which applies merged
#'     names. Without this column, institutions are read from the addresses of
#'     Scopus CSV, Web of Science, Dimensions and PubMed exports. Other data
#'     requires a column `institutions` with one entry per author.
#' @param n Number of mobile authors in the table `authors` and in the figures,
#'   ranked by papers; a positive integer, `Inf` or `"all"`. Default 20. The
#'   tables `types`, `flows` and `places` include all authors.
#' @param by_name Whether authors without an identifier are linked by name;
#'   `TRUE` or `FALSE`. Default `TRUE`. `FALSE` excludes these authorships.
#' @param min_papers Minimum number of papers per author with a place and a
#'   year; an integer of at least 2. Default 2.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`,
#'   both included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param sep Separator between the values of one cell. Default `";"`. Several
#'   places of one author are separated by `"|"`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"network"`.
#'
#' @return A `scientometrics_result` with four tables. The figures include the
#'   authors in the table `authors`; a caption states the omission of
#'   mobile authors.
#'   * `plot(x)`: number of migrants and travellers in each flow;
#'   * `plot(x, type = "map")` or [plot_map()]: flows as arrows on a world map,
#'     with countries shaded by immigrants minus emigrants;
#'   * `plot(x, type = "network")` or [plot_network()]: directed network of
#'     places, with arrow width by number of authors and node size by in-degree.
#'
#'   `get_results(x, "authors")`, one row per mobile author:
#'   * `rank`, `name`: rank by papers and name;
#'   * `type`, `direction`: `"migrant"` or `"traveller"`, and
#'     `"directional"` or `"nondirectional"` for travellers;
#'   * `origin`: places of the first year;
#'   * `destination`: first new place, or the first in alphabetical order among
#'     new places of the same year; `NA` for non-directional travellers;
#'   * `destinations`: all new places, by year of the first paper; `NA` without
#'     a new place;
#'   * `first_year`, `move_year`, `last_year`: years of the first paper, the
#'     first paper from a new place and the last paper; `move_year` is `NA`
#'     without a new place;
#'   * `papers`, `places`: numbers of papers and places;
#'   * `returned`: for migrants, whether a later paper has a place of origin;
#'   * `followed_by`: `"identifier"` or `"name"`.
#'
#'   `get_results(x, "types")`, one row per class: `type`, `direction`,
#'   `authors` and `percent` of all authors with `min_papers` papers.
#'
#'   `get_results(x, "flows")`, one row per pair of places, largest first:
#'   * `from`: place of origin; with several, the place with most papers in the
#'     first year;
#'   * `to`: `destination`;
#'   * `migrants`, `travellers`, `authors`: numbers of authors.
#'
#'   Non-directional travellers have no single origin and are absent from the
#'   flows.
#'
#'   `get_results(x, "places")`, one row per place:
#'   * `place`, `authors`: place and number of authors with a paper from it;
#'   * `not_mobile`: number of authors without mobility;
#'   * `emigrants`, `immigrants`: migrants from and to the place;
#'   * `travellers_out`, `travellers_in`: directional travellers from and to
#'     the place;
#'   * `net`: immigrants minus emigrants.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no place of each
#'   author at the requested `level`; no author with `min_papers` papers; no
#'   author identifier with `by_name = FALSE`.
#' * Message: numbers of authors linked by identifier and by name; number of
#'   authorships excluded by `by_name = FALSE`; number of papers excluded
#'   because the numbers of authors and places differ. An empty last entry
#'   (`"A1;"` for two authors) is a missing value, and the paper is included.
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
                            by_name = TRUE, verbose = FALSE) {
  progress <- .bb_progress("author_mobility", verbose)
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
    progress$stage("the institutions read from the addresses")
    data <- suppressMessages(.institutions_clean(data, output = "minimal"))
  }
  place_column <- if (level == "country") "AU_CO" else if ("author_institutions" %in% names(data)) "author_institutions" else "AU_UN"
  .bb_needs(data, c("AU", "PY", place_column))
  progress$stage("the authorships laid out")
  long <- .mo_authorships(data, place_column, sep, by_name)
  if (nrow(long) == 0L && !by_name && attr(long, "no_identifier") > 0L) {
    .bad_input(sprintf("no author has an identifier: with `by_name = FALSE` there is no author to follow (%s authorships have a name alone)",
                       format(attr(long, "no_identifier"), big.mark = ",")))
  }
  if (nrow(long) == 0L) {
    .bad_input(sprintf("no paper states the %s of each of its authors, one entry per author%s", level,
                       if (level == "country") "; country_extract() adds it" else ""))
  }
  no_identifier <- attr(long, "no_identifier")
  left_out <- attr(long, "left_out")
  progress$stage("each author followed from place to place")
  classified <- .mo_people(long, min_papers, level)
  rm(long)
  people <- classified$people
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
  among <- classified$place
  places <- data.frame(place = among, authors = as.numeric(classified$ever),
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
                  if (!by_name && no_identifier > 0L) {
                    sprintf("; %s authorships with no identifier left out (`by_name = FALSE`)",
                            format(no_identifier, big.mark = ","))
                  } else "",
                  if (left_out > 0L) sprintf("; %s papers left out (authors and %s do not line up)",
                                                           format(left_out, big.mark = ","),
                                                           if (level == "country") "countries" else "institutions") else ""))
  title <- sprintf("Mobility of authors between %s: %s migrants and %s travellers among %s authors with %s or more papers",
                   if (level == "country") "countries" else "institutions",
                   format(sum(people$type == "migrant"), big.mark = ","), format(sum(people$type == "traveller"), big.mark = ","),
                   format(nrow(people), big.mark = ","), format(min_papers))
  .bb_result(authors, "mobility", "authors", title,
             list(tables = list(types = kinds, flows = flows, places = places), level = level, moves = moves),
             ranking = TRUE) |>
    .bb_done(progress)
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
