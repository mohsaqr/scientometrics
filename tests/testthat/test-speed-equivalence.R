# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# References copied from the original analysis paths for exact-output comparisons.

old.mo_slots <- function(cells, sep) {
  cells <- as.character(cells)
  slots <- lapply(strsplit(paste0(cells, sep), sep, fixed = TRUE), trimws)
  slots[is.na(cells)] <- list(character())
  slots
}

old.mo_filled <- function(slots) {
  vapply(slots, \(slot) if (any(nzchar(slot))) max(which(nzchar(slot))) else 0L, integer(1))
}

old.mo_authorships <- function(data, place_column, sep, by_name = TRUE) {
  names_of <- old.mo_slots(data$AU, sep)
  places_of <- old.mo_slots(data[[place_column]], sep)
  years <- .bb_near_years(data$PY)
  stated <- !is.na(data$AU) & !is.na(data[[place_column]]) & !is.na(years)
  identified <- "author_ids" %in% names(data) && any(!is.na(data$author_ids))
  ids_of <- if (identified) old.mo_slots(data$author_ids, sep) else rep(list(character()), nrow(data))
  no_ids <- if (identified) is.na(data$author_ids) else rep(TRUE, nrow(data))
  # The entries a paper needs (to its last written one) and those it can have (with the empty ones at the end).
  needed <- pmax(old.mo_filled(names_of), old.mo_filled(places_of), old.mo_filled(ids_of))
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

old.mo_one <- function(year, place, paper, name) {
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

old_author_mobility <- function(data, level = c("country", "institution"), n = 20, min_papers = 2, span = NULL, sep = ";",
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
  long <- old.mo_authorships(data, place_column, sep, by_name)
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
  each <- lapply(split(read, read$key), \(one) old.mo_one(one$year, one$place, one$paper, one$name))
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

old_authorship_joiners <- function(data, burn_in = 1, repeat_links = FALSE, gender = NULL, sep = ";", span = NULL) {
  .bb_whole(burn_in, "burn_in", least = 0)
  if (!(isTRUE(repeat_links) || isFALSE(repeat_links))) .bad_input("`repeat_links` must be TRUE or FALSE")
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "authorship_joiners")
  code <- match(long$author, unique(long$author))
  first_year <- as.vector(tapply(long$year, code, min))
  newcomer <- first_year[code] == long$year
  # The papers, numbered in the order of the data.
  paper <- match(long$paper, unique(long$paper))
  first <- !duplicated(paper)
  paper_year <- long$year[first]
  paper_size <- long$size[first]
  # Each pair of authors of a paper, and whether the two share a paper of an earlier year.
  pairs <- .ay_pairs(paper, code, long$size)
  touched <- prior_links <- numeric(length(paper_year))
  if (!is.null(pairs)) {
    key <- pairs$low * (max(code) + 1) + pairs$high
    pair_year <- paper_year[pairs$paper]
    by_year <- order(key, pair_year, method = "radix")
    earliest <- pair_year[by_year][!duplicated(key[by_year])]
    prior <- earliest[match(key, key[by_year][!duplicated(key[by_year])])] < pair_year
    prior_links <- tabulate(pairs$paper[prior], nbins = length(paper_year))
    # The authors of a paper with a prior link to another author of it, each once.
    ends <- rep(pairs$paper[prior], 2L)
    touched <- tabulate(ends[.bb_first_pairs(ends, c(pairs$low[prior], pairs$high[prior]), max(code))],
                        nbins = length(paper_year))
  }
  multi <- paper_size > 1L
  links <- choose(paper_size, 2L)
  node <- ifelse(multi, 1 - touched / paper_size, NA_real_)
  link <- ifelse(multi, 1 - prior_links / links, NA_real_)
  years <- sort(unique(paper_year))
  per_year <- \(values, of = rep(TRUE, length(values)), by = paper_year, what = sum) {
    # A year without a paper of two authors has no team to measure: NA, not NaN.
    vapply(years, \(y) if (any(of & by == y)) what(values[of & by == y]) else NA_real_, numeric(1))
  }
  table <- data.frame(year = years, papers = per_year(rep(1, length(paper_year))),
                      authorships = per_year(rep(1, nrow(long)), by = long$year),
                      newcomers = per_year(as.numeric(newcomer), by = long$year), stringsAsFactors = FALSE)
  table$percent_newcomers <- 100 * table$newcomers / table$authorships
  table$multi_authored <- per_year(as.numeric(multi))
  table$node_freshness <- per_year(node, of = multi, what = mean)
  table$link_freshness <- per_year(link, of = multi, what = mean)
  table$percent_fully_fresh <- 100 * per_year(as.numeric(touched == 0), of = multi, what = mean)
  if (repeat_links) table$percent_repeat_links <- 100 * per_year(prior_links, of = multi) / per_year(links, of = multi)
  # A year with nothing before it has no newcomers and no fresh teams to speak of.
  history <- years < min(years) + burn_in
  table[history, setdiff(names(table), c("year", "papers", "authorships", "multi_authored"))] <- NA
  if (any(history)) {
    message(sprintf("authorship_joiners: %s %s as history only; %s NA", paste(years[history], collapse = ", "),
                    if (sum(history) == 1L) "serves" else "serve", if (sum(history) == 1L) "its measures are" else "their measures are"))
  }
  # By gender: the newcomers among the authorships of each. A team has no gender, so freshness stays one.
  gender <- .gd_arg(gender)
  groups <- if (!is.null(gender)) .gd_groups(.gd_map(data, sep), long$author)
  of_gender <- \(inside) {
    counted <- data.frame(year = years, authorships = per_year(as.numeric(inside), by = long$year),
                          newcomers = per_year(as.numeric(inside & newcomer), by = long$year))
    counted$percent_newcomers <- ifelse(counted$authorships > 0, 100 * counted$newcomers / counted$authorships, NA_real_)
    counted[history, c("newcomers", "percent_newcomers")] <- NA
    counted
  }
  compared <- if (identical(gender, "compared")) .gd_by(groups, of_gender)
  # The women or the men alone: their authorships and the newcomers among them.
  if (.gd_one(gender)) table <- of_gender(groups == gender)
  .bb_result(table, "teams", "authors",
             sprintf("Newcomers and fresh teams, %s to %s", format(min(years)), format(max(years))),
             list(tables = list(gender = compared)))
}

old_as_period <- function(long, code, years, period, top, conf_level, detailed) {
  first_data <- min(long$year)
  network <- detailed && requireNamespace("igraph", quietly = TRUE)
  empty <- c(authors = NA_real_, one = NA_real_, lotka = NA_real_, lotka_low = NA_real_, lotka_high = NA_real_,
             gini = NA_real_, top = NA_real_, elite = NA_real_, degree = NA_real_, component = NA_real_,
             distance = NA_real_, clustering = NA_real_)
  measured <- vapply(years, \(y) {
    if (y - period + 1 < first_data) return(empty)
    inside <- long$year > y - period & long$year <= y
    if (!any(inside)) return(empty)
    author <- match(code[inside], unique(code[inside]))
    counts <- tabulate(author)
    n <- length(counts)
    fitted <- .bb_power_law(counts, conf_level)
    found <- c(authors = n, one = sum(counts == 1L), lotka = fitted[["estimate"]], lotka_low = fitted[["low"]],
               lotka_high = fitted[["high"]], gini = .as_gini(counts), top = .as_top(counts, ceiling(n * top / 100)),
               elite = .as_top(counts, round(sqrt(n))), degree = NA_real_, component = NA_real_,
               distance = NA_real_, clustering = NA_real_)
    if (!detailed) return(found)
    pairs <- .ay_pairs(long$paper[inside], author, long$size[inside])
    if (is.null(pairs)) {
      found[["degree"]] <- 0
      return(found)
    }
    links <- unique(pairs$low * (n + 1) + pairs$high)
    found[["degree"]] <- 2 * length(links) / n
    if (network) {
      graph <- igraph::make_empty_graph(n = n, directed = FALSE)
      graph <- igraph::add_edges(graph, as.vector(rbind(links %/% (n + 1), links %% (n + 1))))
      parts <- igraph::components(graph)
      found[["component"]] <- 100 * max(parts$csize) / n
      # The mean shortest path between the authors of the largest component (Newman, 2001).
      largest <- igraph::induced_subgraph(graph, which(parts$membership == which.max(parts$csize)))
      found[["distance"]] <- igraph::mean_distance(largest, directed = FALSE)
      found[["clustering"]] <- igraph::transitivity(graph, type = "global")
    }
    found
  }, empty)
  as.data.frame(t(measured))
}

# A small corpus with what the speed-ups must keep: ties of names and places, authors of one paper, missing
# places, an author at two places ("A | B"), names written in two cases, papers without a year.
speed_corpus <- function() {
  data.frame(
    AU = c("KIM J;LEE A", "KIM J;PARK S", "kim j;LEE A;CHO M", "LEE A", "PARK S;CHO M", "KIM J", "RAO P;LEE A",
           "CHO M;KIM J", "PARK S", "RAO P", "LEE A;KIM J", "NEW X"),
    AU_CO = c("FINLAND;SPAIN", "SPAIN;SPAIN", "FINLAND;FINLAND;CHINA", "SPAIN", "SPAIN | CHINA;CHINA", "SPAIN",
              "INDIA;CHINA", "CHINA;FINLAND", NA, "INDIA", "CHINA;FINLAND", "BRAZIL"),
    PY = c(2015, 2016, 2016, 2017, 2018, 2019, 2019, 2020, 2021, NA, 2022, 2022),
    stringsAsFactors = FALSE)
}

test_that("author_mobility() gives what the per-author classification gave", {
  papers <- speed_corpus()
  quiet <- \(x) suppressMessages(x)
  expect_identical(quiet(author_mobility(papers, n = Inf)), quiet(old_author_mobility(papers, n = Inf)))
  expect_identical(quiet(author_mobility(papers, n = Inf, min_papers = 3)), quiet(old_author_mobility(papers, n = Inf, min_papers = 3)))
  # The order of the papers does not change the classes.
  turned <- papers[rev(seq_len(nrow(papers))), ]
  expect_identical(as.data.frame(quiet(author_mobility(turned, n = Inf)), table = "types"),
                   as.data.frame(quiet(old_author_mobility(turned, n = Inf)), table = "types"))
})

test_that("authorship_joiners() gives what the per-year scans gave", {
  papers <- speed_corpus()
  # The exported function also records the `n` asked for; the reference is the body alone.
  quiet <- \(x) {
    x <- suppressMessages(x)
    about <- attr(x, "describe")
    about$asked <- NULL
    attr(x, "describe") <- about
    x
  }
  expect_identical(quiet(authorship_joiners(papers)), quiet(old_authorship_joiners(papers)))
  expect_identical(quiet(authorship_joiners(papers, burn_in = 0, repeat_links = TRUE)),
                   quiet(old_authorship_joiners(papers, burn_in = 0, repeat_links = TRUE)))
})

test_that("the zeta function of all exponents at once is .bb_zeta(), with its derivatives", {
  a <- c(1.05, 1.5, 2, 2.7, 6, 40)
  z <- .lk_zeta_derivatives(a)
  expect_equal(z$zeta, vapply(a, .bb_zeta, numeric(1)), tolerance = 1e-12)
  h <- 1e-5
  expect_equal(z$first, (vapply(a + h, .bb_zeta, numeric(1)) - vapply(a - h, .bb_zeta, numeric(1))) / (2 * h),
               tolerance = 1e-6)
  expect_equal(z$second, (.lk_zeta_derivatives(a + h)$first - .lk_zeta_derivatives(a - h)$first) / (2 * h),
               tolerance = 1e-6)
})

test_that("the sets drawn at once are measured as .lk_distance() and .lk_exponent() measure each", {
  set.seed(3)
  # A small `head` and `reach`, so that many authors fall past `head` and the tail is read too.
  draws <- .lk_draws(3000L, 1.6, 40L, reach = 2000L, head = 60L)
  expect_true(length(draws$tail_level) > 1000L)
  counts_of <- \(i) {
    counts <- c(draws$head[, i], integer(2000L - 60L)) + tabulate(draws$tail_level[draws$tail_set == i], nbins = 2000L)
    counts[seq_len(max(which(counts > 0L)))]
  }
  sets <- lapply(seq_len(40L), counts_of)
  expect_true(all(vapply(sets, sum, numeric(1)) == 3000))
  beta <- .lk_exponents(draws, 1.6)
  # .lk_exponent() stops at optimize()'s tolerance; the Newton steps go further.
  expect_equal(beta, vapply(sets, .lk_exponent, numeric(1)), tolerance = 1e-3)
  expect_equal(.lk_distances(draws, beta), mapply(.lk_distance, sets, beta), tolerance = 1e-7)
  expect_equal(.lk_distances(draws, rep(2, 40L)), vapply(sets, .lk_distance, numeric(1), beta = 2), tolerance = 1e-7)
  # Sets with nothing past `head`.
  near <- .lk_draws(50L, 3, 10L, reach = 300L, head = 250L)
  expect_identical(length(near$tail_level), 0L)
  expect_equal(.lk_distances(near, rep(3, 10L)),
               vapply(seq_len(10L), \(i) .lk_distance(near$head[seq_len(max(which(near$head[, i] > 0L))), i], 3), numeric(1)),
               tolerance = 1e-9)
})

test_that("the simulation test gives p-values in (0, 1], the same for the same seed", {
  counts <- tabulate(c(rep(1L, 300L), rep(2L, 70L), rep(3L, 25L), rep(4L, 10L), rep(7L, 3L), 15L))
  tested <- .lk_tests(counts, 2.4, 200L, 1L)
  expect_true(all(tested[c("two_p", "fitted_p")] > 0 & tested[c("two_p", "fitted_p")] <= 1))
  expect_identical(.lk_tests(counts, 2.4, 200L, 1L), tested)
})
