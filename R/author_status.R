# authorship_trends(): established indicators of the authors of a field, by year, each tested for a trend.
#
# The indicators are those of the literature on authors (research_notes/Author indicators/): the size of the
# author population, productivity and its concentration, the flows of authors in and out, how teams are put
# together, the byline, the co-authorship network and, where the data has it, gender. The yearly tables and the
# tests are those of field_trends() (R/field_status.R).

# One row per indicator: where it is shown, what it is in words, how a year's value is made (`kind`), what it
# rests on (`basis`) and who defined it. PERIOD, WINDOW and TOP are replaced by the arguments.
.as_indicators <- data.frame(
  indicator = c("authors", "authorships", "first_time_authors",
                "papers_per_author", "authorships_per_author",
                "one_paper_authors", "lotka_exponent", "gini", "top_share", "price_elite",
                "transients", "recruits", "terminators", "continuants",
                "incumbents", "node_freshness", "link_freshness",
                "authors_per_paper", "multi_authored", "collaborative_coefficient",
                "alphabetical", "intentional_alphabetical",
                "collaborators_per_author", "largest_component", "mean_distance", "clustering",
                "international_collaboration", "multilateral", "countries_per_paper", "countries",
                "women", "women_first", "women_last"),
  section = c(rep("Size", 3L), rep("Productivity", 2L), rep("Concentration", 5L), rep("Flows", 4L),
              rep("Freshness", 3L), rep("Teams", 3L), rep("Byline", 2L), rep("Network", 4L), rep("Geography", 4L), rep("Gender", 3L)),
  # The core indicators are always given; the detailed ones with `detailed = TRUE`. Each detailed indicator
  # repeats a core one in another form or is the matter of a verb of its own.
  set = c("core", "detailed", "core",
          "core", "detailed",
          "core", "core", "detailed", "detailed", "detailed",
          rep("detailed", 3L), "core",
          rep("detailed", 3L), rep("core", 3L), rep("detailed", 2L), rep("detailed", 4L),
          "core", "detailed", "core", "core", rep("detailed", 3L)),
  label = c("Authors", "Authorships (names on the bylines)", "First-time authors, percent of the year's authors",
            "Papers per author", "Authorships per author",
            "Authors with one paper in PERIOD years, percent",
            "Lotka exponent of the papers per author in PERIOD years",
            "Gini coefficient of the papers per author in PERIOD years",
            "Authorships of the TOP percent most productive authors in PERIOD years, percent",
            "Authorships of the elite (as many authors as the square root of all) in PERIOD years, percent",
            "Transients (no paper WINDOW), percent of the year's authors",
            "Recruits (first paper, and again later), percent of the year's authors",
            "Terminators (last paper, after earlier ones), percent of the year's authors",
            "Continuants (papers before and later), percent of the year's authors",
            "Incumbents among the team members, percent of the authorships",
            "Team freshness: members with no earlier paper with another member",
            "Link freshness: pairs of members with no earlier paper together",
            "Authors per paper", "Multi-authored papers, percent", "Collaborative coefficient",
            "Bylines in alphabetical order, percent of the multi-authored papers",
            "Bylines in alphabetical order on purpose, percent (estimate)",
            "Collaborators per author in PERIOD years", "Authors in the largest component in PERIOD years, percent",
            "Mean distance between authors of the largest component in PERIOD years",
            "Clustering coefficient of the co-authorship network of PERIOD years",
            "Papers with authors in several countries, percent",
            "Papers with authors in three countries or more, percent",
            "Countries per paper", "Countries with an author",
            "Women, percent of the authorships with a gender",
            "Women, percent of the first authors with a gender",
            "Women, percent of the last authors with a gender"),
  kind = c("count", "count", "share", "index", "index",
           "share", "index", "index", "index", "index",
           "share", "share", "share", "share",
           "share", "mean", "mean",
           "mean", "share", "mean",
           "share", "mean",
           "index", "index", "index", "index",
           "share", "share", "mean", "count",
           "share", "share", "share"),
  basis = c("authors", "authorships", "authors", "authors", "authors",
            "authors", "authors", "authors", "authors", "authors",
            "authors", "authors", "authors", "authors",
            "authorships", "papers", "papers",
            "papers", "papers", "papers",
            "papers", "papers",
            "authors", "authors", "authors", "authors",
            "papers", "papers", "papers", "countries",
            "authorships", "authorships", "authorships"),
  source = c("Price (1963); Bettencourt et al. (2008)", "Price & Gursey (1975); Plume & van Weijen (2014)",
             "Price & Gursey (1975); Bettencourt et al. (2008)",
             "Persson, Glanzel & Danell (2004); Plume & van Weijen (2014)", "Newman (2001); Plume & van Weijen (2014)",
             "Lotka (1926); Valderrama-Zurian et al. (2017)", "Lotka (1926); Clauset, Shalizi & Newman (2009)",
             "Allison (1978); Nielsen & Andersen (2021)", "Kwiek (2016, 2018); Nielsen & Andersen (2021)",
             "Price (1963); Nicholls (1988)",
             "Price & Gursey (1975)", "Price & Gursey (1975)", "Price & Gursey (1975)", "Price & Gursey (1975)",
             "Guimera et al. (2005)", "Zeng et al. (2021)", "Zeng et al. (2021)",
             "Lawani (1986); Wuchty, Jones & Uzzi (2007)", "Subramanyam (1983); Wuchty, Jones & Uzzi (2007)",
             "Ajiferuke, Burrell & Tague (1988)",
             "Waltman (2012)", "Waltman (2012)",
             "Newman (2001)", "Newman (2001); Guimera et al. (2005)", "Newman (2001)", "Watts & Strogatz (1998); Newman (2001)",
             "Luukkonen, Persson & Sivertsen (1992); Lariviere et al. (2015)", "Lariviere et al. (2015)",
             "Lariviere et al. (2015)", "Leydesdorff & Wagner (2008)",
             "Lariviere et al. (2013); West et al. (2013)", "Lariviere et al. (2013); West et al. (2013)",
             "Lariviere et al. (2013); West et al. (2013)"),
  stringsAsFactors = FALSE
)

# What the counts behind an indicator are, in words.
.as_counted <- c(
  first_time_authors = "authors with no earlier paper in the data, of the authors of the year",
  one_paper_authors = "authors with one paper in the period, of the authors of the period",
  transients = "authors with a paper in no other year of the window, of the authors of the year",
  recruits = "authors with no paper before and a paper later in the window, of the authors of the year",
  terminators = "authors with a paper before and none later in the window, of the authors of the year",
  continuants = "authors with a paper before and a paper later in the window, of the authors of the year",
  incumbents = "authorships by people with an earlier paper in the data, of the authorships of the year",
  multi_authored = "papers with two authors or more, of the papers with authors",
  alphabetical = "papers with the authors in alphabetical order, of the papers with two authors or more",
  international_collaboration = "papers with authors in several countries, of the papers with a country",
  multilateral = "papers with authors in three countries or more, of the papers with a country",
  women = "authorships by women, of the authorships with a gender",
  women_first = "first authors who are women, of the first authors with a gender",
  women_last = "last authors who are women, of the last authors with a gender"
)

# The Gini coefficient of positive counts: the mean absolute difference over twice the mean.
.as_gini <- function(counts) {
  n <- length(counts)
  if (n < 2L || sum(counts) == 0) return(NA_real_)
  ranked <- sort(counts)
  sum((2 * seq_len(n) - n - 1) * ranked) / (n * sum(ranked))
}

# The share, in percent, of all the counts held by the `how_many` largest.
.as_top <- function(counts, how_many) {
  if (length(counts) == 0L || how_many < 1) return(NA_real_)
  100 * sum(utils::head(sort(counts, decreasing = TRUE), how_many)) / sum(counts)
}

# Productivity and the co-authorship network of the `period` years up to each year: the papers of each author
# in those years, and the pairs of authors who share a paper in them. A year with fewer than `period` years of
# data behind it has no value.
.as_period <- function(long, code, years, period, top, conf_level, detailed) {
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

# The four classes of Price and Gursey (1975) for each author of each year: by whether the author has a paper
# in the `window` years before and in the `window` years after (any earlier and any later year when `window`
# is NULL). A year too close to an end of the data to see that far has no classes.
.as_flows <- function(seen, years, window, conf_level) {
  ordered <- order(seen$author, seen$year, method = "radix")
  author <- seen$author[ordered]
  year <- seen$year[ordered]
  rows <- length(year)
  same_before <- c(FALSE, author[-1L] == author[-rows])
  same_after <- c(same_before[-1L], FALSE)
  # An author with no earlier (or later) year has none within any reach, an unbounded one too.
  reach <- window %||% Inf
  before <- same_before & (year - c(year[1L], year[-rows])) <= reach
  after <- same_after & (c(year[-1L], year[rows]) - year) <= reach
  seeable <- if (is.null(window)) year > min(year) & year < max(year) else year - window >= min(year) & year + window <= max(year)
  everyone <- rep(TRUE, rows)
  class_share <- \(inside) {
    share <- .ft_share(year, years, inside, everyone, conf_level)
    unseen <- !(share$year %in% unique(year[seeable]))
    share[unseen, c("value", "conf_low", "conf_high", "part")] <- NA_real_
    share
  }
  list(transients = class_share(!before & !after), recruits = class_share(!before & after),
       terminators = class_share(before & !after), continuants = class_share(before & after))
}

# For each multi-authored paper: the share of its members with no earlier paper with another member, and the
# share of its pairs with no earlier paper together (Zeng et al., 2021). One row per paper, in the order of
# their first appearance.
.as_freshness <- function(long, code) {
  paper <- match(long$paper, unique(long$paper))
  first <- !duplicated(paper)
  paper_year <- long$year[first]
  paper_size <- long$size[first]
  touched <- prior_links <- numeric(length(paper_year))
  pairs <- .ay_pairs(paper, code, long$size)
  if (!is.null(pairs)) {
    key <- pairs$low * (max(code) + 1) + pairs$high
    pair_year <- paper_year[pairs$paper]
    by_year <- order(key, pair_year, method = "radix")
    earliest <- pair_year[by_year][!duplicated(key[by_year])]
    prior <- earliest[match(key, key[by_year][!duplicated(key[by_year])])] < pair_year
    prior_links <- tabulate(pairs$paper[prior], nbins = length(paper_year))
    ends <- unique(data.frame(paper = rep(pairs$paper[prior], 2L), author = c(pairs$low[prior], pairs$high[prior])))
    touched <- tabulate(ends$paper, nbins = length(paper_year))
  }
  multi <- paper_size > 1L
  data.frame(year = paper_year, size = paper_size,
             node = ifelse(multi, 1 - touched / paper_size, NA_real_),
             link = ifelse(multi, 1 - prior_links / choose(paper_size, 2L), NA_real_))
}

# Is the byline of each multi-authored paper in alphabetical order, and Waltman's (2012, Eq. 3) estimate for
# the paper of the chance that it was put so on purpose: (a - 1/n!) / (1 - 1/n!).
.as_alphabetical <- function(long) {
  multi <- long[long$size > 1L, , drop = FALSE]
  if (nrow(multi) == 0L) return(NULL)
  key <- paste(.au_family(multi$author), .au_given(multi$author), sep = "\r")
  place <- match(key, sort(unique(key), method = "radix"))
  rows <- nrow(multi)
  breaks <- c(FALSE, multi$paper[-1L] == multi$paper[-rows] & place[-1L] < place[-rows])
  first <- !duplicated(multi$paper)
  ordered <- as.vector(rowsum(as.integer(breaks), multi$paper, reorder = FALSE)) == 0L
  chance <- exp(-lgamma(multi$size[first] + 1))
  data.frame(year = multi$year[first], ordered = ordered, intentional = (as.numeric(ordered) - chance) / (1 - chance))
}

# Every indicator of the authors for every year of `years`, stacked. `long` holds the authorships of all the
# dated papers: the history of an author is read before the span, and the flows look past it.
.as_yearly <- function(long, data, years, conf_level, period, window, top, sep, detailed) {
  code <- match(long$author, unique(long$author))
  seen <- unique(data.frame(author = code, year = long$year))
  first_year <- as.vector(tapply(long$year, code, min))
  first_data <- min(long$year)
  first_paper <- !duplicated(long$paper)
  paper_year <- long$year[first_paper]
  paper_size <- long$size[first_paper]
  per_year <- \(values) .ft_count(values, years, rep(TRUE, length(values)))
  authors <- per_year(seen$year)
  authorships <- per_year(long$year)
  papers <- per_year(paper_year)
  ratio <- \(top_of, bottom) ifelse(bottom > 0, top_of / bottom, NA_real_)
  series <- list(authors = .ft_rows(years, authors, n = authors),
                 authorships = .ft_rows(years, authorships, n = authorships))

  # An author is new in the year of the first paper the data holds; the first year of the data has no earlier one.
  opening <- years == first_data
  new <- .ft_share(seen$year, years, first_year[seen$author] == seen$year, rep(TRUE, nrow(seen)), conf_level)
  new[opening, c("value", "conf_low", "conf_high", "part")] <- NA_real_
  series$first_time_authors <- new
  series$papers_per_author <- .ft_rows(years, ratio(papers, authors), n = authors)
  series$authorships_per_author <- .ft_rows(years, ratio(authorships, authors), n = authors)

  spread <- .as_period(long, code, years, period, top, conf_level, detailed)
  held <- !is.na(spread$authors)
  one <- .ft_wilson(ifelse(held, spread$one, 0), ifelse(held, spread$authors, 1), conf_level)
  series$one_paper_authors <- .ft_rows(years, ifelse(held, 100 * spread$one / spread$authors, NA_real_),
                                       ifelse(held, 100 * one$low, NA_real_), ifelse(held, 100 * one$high, NA_real_),
                                       spread$authors, spread$one, spread$authors)
  series$lotka_exponent <- .ft_rows(years, spread$lotka, spread$lotka_low, spread$lotka_high, n = spread$authors)
  series$gini <- .ft_rows(years, spread$gini, n = spread$authors)
  series$top_share <- .ft_rows(years, spread$top, n = spread$authors)
  series$price_elite <- .ft_rows(years, spread$elite, n = spread$authors)

  # The continuants are core, so the four classes are always made; the other three are kept when detailed.
  flows <- .as_flows(seen, years, window, conf_level)
  series[names(flows)] <- flows

  if (detailed) {
    incumbents <- .ft_share(long$year, years, first_year[code] < long$year, rep(TRUE, nrow(long)), conf_level)
    incumbents[opening, c("value", "conf_low", "conf_high", "part")] <- NA_real_
    series$incumbents <- incumbents
    fresh <- .as_freshness(long, code)
    # A paper of the first year of the data has nothing before it: its team cannot be told fresh from known.
    later <- ifelse(fresh$year > first_data, 1, NA_real_)
    series$node_freshness <- .ft_mean(fresh$year, years, fresh$node * later, conf_level)
    series$link_freshness <- .ft_mean(fresh$year, years, fresh$link * later, conf_level)
  }

  series$authors_per_paper <- .ft_mean(paper_year, years, as.numeric(paper_size), conf_level)
  series$multi_authored <- .ft_share(paper_year, years, paper_size > 1L, rep(TRUE, length(paper_year)), conf_level)
  series$collaborative_coefficient <- .ft_mean(paper_year, years, 1 - 1 / paper_size, conf_level)

  bylines <- if (detailed) .as_alphabetical(long)
  if (!is.null(bylines)) {
    series$alphabetical <- .ft_share(bylines$year, years, bylines$ordered, rep(TRUE, nrow(bylines)), conf_level)
    series$intentional_alphabetical <- .ft_mean(bylines$year, years, 100 * bylines$intentional, conf_level)
  }

  series$collaborators_per_author <- .ft_rows(years, spread$degree, n = spread$authors)
  series$largest_component <- .ft_rows(years, spread$component, n = spread$authors)
  series$mean_distance <- .ft_rows(years, spread$distance, n = spread$authors)
  series$clustering <- .ft_rows(years, spread$clustering, n = spread$authors)

  if ("AU_CO" %in% names(data)) {
    # The countries of every dated paper, with or without authors read.
    year <- .bb_number(data$PY)
    of_paper <- .bb_paper_countries(data, sep)
    spread_over <- lengths(of_paper)
    located <- spread_over > 0L
    series$international_collaboration <- .ft_share(year, years, spread_over > 1L, located, conf_level)
    series$multilateral <- .ft_share(year, years, spread_over > 2L, located, conf_level)
    series$countries_per_paper <- .ft_mean(year, years, ifelse(located, spread_over, NA_real_), conf_level)
    present <- unique(data.frame(year = rep(year, spread_over), country = unlist(of_paper, use.names = FALSE)))
    active <- .ft_count(present$year, years, rep(TRUE, nrow(present)))
    series$countries <- .ft_rows(years, active, n = active)
  }

  if (detailed && "gender" %in% names(data)) {
    gender <- .gd_groups(.gd_map(data, sep), long$author)
    assigned <- gender != "unassigned"
    multi <- long$size > 1L
    series$women <- .ft_share(long$year, years, gender == "female", assigned, conf_level)
    series$women_first <- .ft_share(long$year, years, gender == "female", assigned & multi & long$position == 1L, conf_level)
    series$women_last <- .ft_share(long$year, years, gender == "female", assigned & multi & long$position == long$size,
                                   conf_level)
  }
  asked <- .as_indicators$indicator[detailed | .as_indicators$set == "core"]
  series <- series[intersect(asked, names(series))]
  stacked <- do.call(rbind, unname(Map(\(rows, name) data.frame(indicator = name, rows, stringsAsFactors = FALSE),
                                       series, names(series))))
  rownames(stacked) <- NULL
  stacked
}

# The `n` authors with most papers in the years tested, one by one: their papers whole and by fractions, the
# years of the first and last paper, the place on the byline, and the test of keyword_trends() on the share of each
# year's papers that carry the author.
.as_authors <- function(long, years, n, conf_level, adjust) {
  inside <- long[long$year %in% years, , drop = FALSE]
  names_of <- unique(inside$author)
  code <- match(inside$author, names_of)
  papers <- tabulate(code, nbins = length(names_of))
  followed <- utils::head(order(-papers, names_of, method = "radix"), n)
  history <- long[long$author %in% names_of[followed], , drop = FALSE]
  at <- match(history$author, names_of[followed])
  mine <- code %in% followed
  place <- match(code[mine], followed)
  multi <- inside$size[mine] > 1L
  count <- \(which) as.numeric(tabulate(place[which], nbins = length(followed)))
  table <- data.frame(author = names_of[followed], papers = papers[followed],
                      papers_fractional = as.vector(rowsum(1 / inside$size[mine], factor(place, levels = seq_along(followed)))),
                      first_year = as.vector(tapply(history$year, factor(at, levels = seq_along(followed)), min)),
                      last_year = as.vector(tapply(history$year, factor(at, levels = seq_along(followed)), max)),
                      active_years = as.vector(tapply(history$year, factor(at, levels = seq_along(followed)),
                                                      \(years) length(unique(years)))),
                      sole = count(!multi), first = count(multi & inside$position[mine] == 1L),
                      last = count(multi & inside$position[mine] == inside$size[mine]),
                      stringsAsFactors = FALSE)
  table$middle <- table$papers - table$sole - table$first - table$last
  # The papers of each year that carry each author, for the tests of keyword_trends().
  yearly <- expand.grid(year = years, name = names_of[followed], stringsAsFactors = FALSE)
  yearly$papers <- as.vector(table(factor(inside$year[mine], levels = years), factor(place, levels = seq_along(followed))))
  per_year <- as.numeric(tabulate(match(inside$year[!duplicated(inside$paper)], years), nbins = length(years)))
  tests <- .ft_entry_tests(yearly, years, per_year, conf_level, adjust)
  if (is.null(tests)) return(table)
  tested <- tests[match(table$author, tests$name), intersect(c("slope", "slope_low", "slope_high",
                                                               "tau", "p_value", "p_adjusted", "trend", "serial_p", "holds"),
                                                             names(tests)), drop = FALSE]
  rownames(tested) <- NULL
  # The slope is of the author's share of each year's papers: the name says so, beside the byline columns.
  names(tested) <- sub("^slope", "share_change", sub("^slope$", "share_change_per_year", names(tested)))
  cbind(table, tested)
}

# The cohorts of authorship_survival() in plain words, one row per year of first paper: counts beside their
# shares. A cohort that entered after `judged_to` is too recent to say who has stopped.
.as_cohorts <- function(followed, judged_to) {
  judged <- followed$cohort <= judged_to
  whole <- \(share) round(followed$authors * share / 100)
  data.frame(entered = followed$cohort, authors = followed$authors,
             one_paper_only = whole(followed$percent_transients), percent_one_paper_only = followed$percent_transients,
             led_a_paper = whole(followed$percent_lead), percent_led_a_paper = followed$percent_lead,
             still_publishing = ifelse(judged, followed$active, NA_real_),
             percent_still_publishing = ifelse(judged, 100 * followed$active / followed$followed, NA_real_),
             stringsAsFactors = FALSE)
}

#' Measure the authors of a field year by year and test each indicator for a trend
#'
#' @description
#' **Experimental.** Under review: its arguments, columns and results may
#' change.
#'
#' `authorship_trends()` computes the established indicators of the authors of
#' a field for every year: how many there are and how many are new, how
#' productive they are and how concentrated their output is, who stays,
#' and how their papers are written together. Each value comes with its
#' uncertainty and the counts behind it, and each series is tested for a
#' trend. It answers whether a field draws new authors and keeps them,
#' whether a few authors write most of it, and whether its teams grow. The
#' most productive authors are then described one by one, and the authors
#' are followed by the year of their first paper. The indicators are those
#' of the literature on authors, under the names their authors gave them;
#' none is made here.
#'
#' @details
#' **The indicators** are of two sets. The twelve core indicators are
#' always given: the authors and the first-time authors; the papers per
#' author; the authors with one paper and Lotka's exponent; the continuants;
#' the authors per paper, the multi-authored papers and the collaborative
#' coefficient; and, when the data has countries, the papers of several
#' countries, the countries per paper and the countries with an author. The
#' other 21 are given with `detailed = TRUE`: each says a core indicator in
#' another form, or is the matter of a verb of its own ([authorship_turnover()],
#' [authorship_joiners()], [authorship_order()], [networks()],
#' [gender_authorship()]). The column `set` of the status table says which is
#' which. All of them:
#'
#' *Size*: the authors of the year, each counted once (Price, 1963;
#' Bettencourt et al., 2008); the authorships, the names on the bylines
#' (Price & Gursey, 1975; Plume & van Weijen, 2014); and the share of the
#' authors who have no earlier paper in the data (Price & Gursey, 1975;
#' Bettencourt et al., 2008), which the first year of the data does not
#' have.
#'
#' *Productivity*: the papers of the year over its authors, and the
#' authorships over its authors (Persson, Glanzel & Danell, 2004; Newman,
#' 2001; Plume & van Weijen, 2014). The first falls when teams grow and the
#' second does not: they are read together.
#'
#' *Concentration*, of the papers each author has in the `period` years up
#' to the year, because the distribution of productivity is defined on a
#' period and within one year nearly every author has one paper: the share
#' of authors with one paper (Lotka, 1926; the transience index of
#' Valderrama-Zurian et al., 2017); the exponent of Lotka's law by maximum
#' likelihood, with its Wald interval (Clauset, Shalizi & Newman, 2009); the
#' Gini coefficient of the papers per author (Allison, 1978; Nielsen &
#' Andersen, 2021); the share of the authorships held by the `share`
#' most productive authors (Kwiek, 2016, 2018); and the share held by as
#' many of the most productive authors as the square root of all, which
#' Price's law puts at one half (Price, 1963; Nicholls, 1988). Authorships
#' are counted whole: a paper counts once for each of its authors. A year
#' with fewer than `period` years of data behind it has no value. When
#' nearly every author of a period has one paper, the likelihood of Lotka's
#' exponent has no maximum inside its range, the estimate stops at the
#' bound of 200 without an interval, and a warning says so.
#'
#' *Flows*, the four classes of Price and Gursey (1975) among the authors of
#' a year, by whether an author has a paper in the `window` years before and
#' in the `window` years after: transients (neither), recruits (after only),
#' terminators (before only) and continuants (both). A year closer than
#' `window` years to an end of the data has no classes. Without a window
#' (`window = NULL`) the classes look at all earlier and later years, only
#' the first and the last year of the data have none, and the last years
#' hold too many transients and terminators, since their authors have had no
#' time to publish again.
#'
#' *Freshness* of teams: the share of the authorships of the year by incumbents,
#' people with an earlier paper in the data (Guimera et al., 2005); and, over
#' the multi-authored papers, the mean share of team members with no earlier
#' paper with another member and the mean share of pairs of members with no
#' earlier paper together (team and link freshness; Zeng et al., 2021).
#' "Earlier" is a strictly earlier year.
#'
#' *Teams*: the authors of a paper (Lawani, 1986; Wuchty, Jones & Uzzi,
#' 2007), the share of multi-authored papers (Subramanyam, 1983) and the
#' collaborative coefficient, one minus the mean of 1/authors (Ajiferuke,
#' Burrell & Tague, 1988).
#'
#' *Byline*: the share of multi-authored papers whose authors are in
#' alphabetical order of family name, and Waltman's (2012) estimate of the
#' share put so on purpose, the mean over the papers of the chance-corrected
#' order
#' \deqn{\frac{a - 1/n!}{1 - 1/n!},}{(a - 1/n!) / (1 - 1/n!),}
#' where `a` is 1 for an alphabetical byline and 0 otherwise and `n` is the
#' number of authors. It falls below zero where fewer bylines are in order
#' than chance gives.
#'
#' *Network*, of the co-authorships of the `period` years up to the year
#' (Newman, 2001, who takes five years): the collaborators of an author, the
#' share of the authors in the largest connected component (Newman, 2001;
#' Guimera et al., 2005), the global clustering coefficient (Watts &
#' Strogatz, 1998), and the mean distance between the authors of that
#' component (Newman, 2001). All but the first need the igraph package.
#'
#' *Geography*, when the data has the countries of the authors
#' ([country_extract()] adds them): the share of papers with authors in
#' several countries (Luukkonen, Persson & Sivertsen, 1992) and in three or
#' more, the countries of a paper (Lariviere et al., 2015) and the countries
#' with an author in the year (Leydesdorff & Wagner, 2008).
#'
#' *Gender*, with `detailed = TRUE` and when the data has a `gender`
#' ([gender_infer()] adds it): the share of women among the authorships with
#' a gender, among the first authors and among the last authors of
#' multi-authored papers (Lariviere et al., 2013; West et al., 2013).
#'
#' **The test** is that of [field_trends()]: the Mann-Kendall test with
#' Sen's slope, the correction of Hamed and Rao for the dependence between
#' years, and, for the shares, the Cochran-Armitage test and the odds ratio
#' a year on the counts themselves. The indicators of a period overlap from
#' one year to the next (with five years, four are shared), so their yearly
#' values are far from independent: read their tests with that in mind. No
#' p-value is adjusted for the number of tests unless `adjust` asks for it.
#'
#' **The authors one by one.** The `n` authors with most papers in the years
#' tested (ties by name) are described by their papers, whole and
#' fractional, the years of their first and last paper, their place on the
#' byline, and the trend of the share of each year's papers that carry
#' them, tested as [keyword_trends()] tests an entry.
#'
#' **What the data cannot tell.** An author is a name as it is written: two
#' spellings of a person are two authors, which raises the newcomers, the
#' transients and the authors with one paper ([author_clean()] merges
#' them). An author new to the data is not new to science. The literature
#' gives no value of any of these indicators at which a field is mature.
#'
#' @inheritParams field_trends
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) and a year (`PY`).
#'   Countries (`AU_CO`) add the geography, and a `gender` column the shares
#'   of women.
#' @param n How many authors are described one by one in the table `authors`,
#'   the most productive first: a whole number of 1 or more, or `Inf` or `"all"`
#'   for every one. Default 20.
#' @param span The papers read, by their year: the first and the last, such
#'   as `c(2011, 2025)`, both included; `NA` leaves an end open. Default
#'   `NULL`: every year with a paper. The papers of other years are taken
#'   out first, as in every verb: what is new or first-time is new among
#'   the papers of the span.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#' @param period The number of years, up to and with each year, whose papers
#'   make the productivity distribution and the co-authorship network of
#'   that year, a whole number. Default 5, the period most used in the
#'   literature.
#' @param window The number of years before and after a year in which a
#'   paper makes an author known before or active later, for the four
#'   classes of flows, a whole number. Default 3. `NULL`: all earlier and all
#'   later years.
#' @param share The proportion of the most productive authors whose share of
#'   the authorships is followed, above 0 and below 1. Default 0.1, the most
#'   productive tenth. It matters to a detailed indicator only.
#' @param buffer The number of last years of the data in which a paper
#'   makes an author still publishing, in the cohorts, a whole number, 0 or
#'   more. Default 3.
#' @param detailed `FALSE` (default) gives the twelve core indicators;
#'   `TRUE` gives the detailed ones as well.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top`, a percentage (10), for
#'   `share`, a proportion (0.1). Any other argument is refused.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` of kind `"author_status"`, a list of
#'   five data frames.
#'
#'   `get_results(x, "status")`, one row per indicator: `section`, `set`
#'   (`"core"` or `"detailed"`), then the columns of the status table of
#'   [field_trends()]: `indicator`, `label`, `kind`, `years`, `first_year`,
#'   `last_year`, `first`, `last`, `slope`, `slope_low`, `slope_high`,
#'   `intercept`, `tau`, `p_value`, `exact`, `p_adjusted` (only with
#'   `adjust`), `serial_ratio`, `serial_p`, `trend`, `holds` and `source`.
#'
#'   `get_results(x, "years")`, one row per indicator and year: `section`,
#'   `indicator`, `label`, `year`, `value`, `conf_low`, `conf_high`, `n`,
#'   `basis`, and for an indicator made of counts `count`, `out_of` and
#'   `counted`, which says in words what they count.
#'
#'   `get_results(x, "shares")`, one row per indicator that is a share: the
#'   odds ratio a year with its interval, the dispersion and the
#'   Cochran-Armitage test, as in [field_trends()].
#'
#'   `get_results(x, "authors")`, one row per author followed, most papers
#'   first: `author`, `papers` (in the years tested), `papers_fractional` (a
#'   paper of four authors gives each a quarter), `first_year`, `last_year`
#'   and `active_years` (the distinct years with a paper, in the whole
#'   data), the papers as `sole`, `first`, `last` and `middle` author, and
#'   the test of the share of each year's papers that carry the author:
#'   `share_change_per_year` (Sen's slope, in percentage points a year) with
#'   `share_change_low` and `share_change_high`, `tau`, `p_value`,
#'   `p_adjusted` (only with `adjust`), `trend`, `serial_p` and `holds`.
#'
#'   `get_results(x, "cohorts")`, one row per year tested in which an author
#'   published a first paper: `entered` (the year), `authors`,
#'   `one_paper_only` and `percent_one_paper_only`, `led_a_paper` (first or
#'   only author at least once) and `percent_led_a_paper`, and
#'   `still_publishing` (a paper in the last `buffer` years of the data) with
#'   `percent_still_publishing`. The cohorts of the last `buffer` years are
#'   too recent to say who has stopped: those two columns are `NA` for them.
#'   [authorship_survival()] gives the survival curve of each cohort.
#'
#'   `plot(x)` draws every indicator over the years; `plot(x, measure = )`
#'   the indicators or sections named, and `plot(x, combined = FALSE)` one
#'   figure per section.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame of
#'   papers, has no authors or no years, or no paper has both; when an
#'   argument is not as described; and when fewer than four years have
#'   `min_papers` papers. Warns with `scientometrics_no_converge` when
#'   Lotka's exponent of a period does not settle inside its range, or the
#'   logistic regression of a share does not converge.
#'
#' @references
#' Ajiferuke, I., Burrell, Q., & Tague, J. (1988). Collaborative coefficient:
#' A single measure of the degree of collaboration in research.
#' *Scientometrics, 14*(5-6), 421-433. \doi{10.1007/BF02017100}
#'
#' Allison, P. D. (1978). Measures of inequality. *American Sociological
#' Review, 43*(6), 865-880. \doi{10.2307/2094626}
#'
#' Bettencourt, L. M. A., Kaiser, D. I., Kaur, J., Castillo-Chavez, C., &
#' Wojick, D. E. (2008). Population modeling of the emergence and development
#' of scientific fields. *Scientometrics, 75*(3), 495-518.
#' \doi{10.1007/s11192-007-1888-4}
#'
#' Clauset, A., Shalizi, C. R., & Newman, M. E. J. (2009). Power-law
#' distributions in empirical data. *SIAM Review, 51*(4), 661-703.
#' \doi{10.1137/070710111}
#'
#' Guimera, R., Uzzi, B., Spiro, J., & Amaral, L. A. N. (2005). Team assembly
#' mechanisms determine collaboration network structure and team performance.
#' *Science, 308*(5722), 697-702. \doi{10.1126/science.1106340}
#'
#' Kwiek, M. (2016). The European research elite: A cross-national study of
#' highly productive academics in 11 countries. *Higher Education, 71*(3),
#' 379-397. \doi{10.1007/s10734-015-9910-x}
#'
#' Kwiek, M. (2018). High research productivity in vertically
#' undifferentiated higher education systems: Who are the top performers?
#' *Scientometrics, 115*(1), 415-462. \doi{10.1007/s11192-018-2644-7}
#'
#' Lariviere, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R. (2013).
#' Bibliometrics: Global gender disparities in science. *Nature, 504*(7479),
#' 211-213. \doi{10.1038/504211a}
#'
#' Lariviere, V., Gingras, Y., Sugimoto, C. R., & Tsou, A. (2015). Team size
#' matters: Collaboration and scientific impact since 1900. *Journal of the
#' Association for Information Science and Technology, 66*(7), 1323-1332.
#' \doi{10.1002/asi.23266}
#'
#' Lawani, S. M. (1986). Some bibliometric correlates of quality in
#' scientific research. *Scientometrics, 9*(1-2), 13-25.
#' \doi{10.1007/BF02016604}
#'
#' Leydesdorff, L., & Wagner, C. S. (2008). International collaboration in
#' science and the formation of a core group. *Journal of Informetrics,
#' 2*(4), 317-325. \doi{10.1016/j.joi.2008.07.003}
#'
#' Lotka, A. J. (1926). The frequency distribution of scientific
#' productivity. *Journal of the Washington Academy of Sciences, 16*(12),
#' 317-323.
#'
#' Luukkonen, T., Persson, O., & Sivertsen, G. (1992). Understanding patterns
#' of international scientific collaboration. *Science, Technology, & Human
#' Values, 17*(1), 101-126. \doi{10.1177/016224399201700106}
#'
#' Newman, M. E. J. (2001). The structure of scientific collaboration
#' networks. *Proceedings of the National Academy of Sciences, 98*(2),
#' 404-409. \doi{10.1073/pnas.98.2.404}
#'
#' Nicholls, P. T. (1988). Price's square root law: Empirical validity and
#' relation to Lotka's law. *Information Processing & Management, 24*(4),
#' 469-477. \doi{10.1016/0306-4573(88)90049-0}
#'
#' Nielsen, M. W., & Andersen, J. P. (2021). Global citation inequality is
#' on the rise. *Proceedings of the National Academy of Sciences, 118*(7),
#' e2012208118. \doi{10.1073/pnas.2012208118}
#'
#' Persson, O., Glanzel, W., & Danell, R. (2004). Inflationary bibliometric
#' values: The role of scientific collaboration and the need for relative
#' indicators in evaluative studies. *Scientometrics, 60*(3), 421-432.
#' \doi{10.1023/B:SCIE.0000034384.35498.7d}
#'
#' Plume, A., & van Weijen, D. (2014). Publish or perish? The rise of the
#' fractional author. *Research Trends, 38*.
#'
#' Price, D. J. de S. (1963). *Little science, big science*. Columbia
#' University Press.
#'
#' Price, D. J. de S., & Gursey, S. (1975). Studies in scientometrics I:
#' Transience and continuance in scientific authorship. *Ciencia da
#' Informacao, 4*(1), 27-40.
#'
#' Subramanyam, K. (1983). Bibliometric studies of research collaboration: A
#' review. *Journal of Information Science, 6*(1), 33-38.
#' \doi{10.1177/016555158300600105}
#'
#' Valderrama-Zurian, J. C., Aguilar-Moya, R., Cepeda-Benito, A.,
#' Melero-Fuentes, D., Navarro-Moreno, M. A., Gandia-Balaguer, A., &
#' Aleixandre-Benavent, R. (2017). Productivity trends and collaboration
#' patterns: A diachronic study in the eating disorders field. *PLoS ONE,
#' 12*(8), e0182760. \doi{10.1371/journal.pone.0182760}
#'
#' Waltman, L. (2012). An empirical analysis of the use of alphabetical
#' authorship in scientific publishing. *Journal of Informetrics, 6*(4),
#' 700-711. \doi{10.1016/j.joi.2012.07.008}
#'
#' Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
#' "small-world" networks. *Nature, 393*(6684), 440-442. \doi{10.1038/30918}
#'
#' West, J. D., Jacquet, J., King, M. M., Correll, S. J., & Bergstrom, C. T.
#' (2013). The role of gender in scholarly authorship. *PLoS ONE, 8*(7),
#' e66212. \doi{10.1371/journal.pone.0066212}
#'
#' Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
#' teams in production of knowledge. *Science, 316*(5827), 1036-1039.
#' \doi{10.1126/science.1136099}
#'
#' Zeng, A., Fan, Y., Di, Z., Wang, Y., & Havlin, S. (2021). Fresh teams are
#' associated with original and multidisciplinary research. *Nature Human
#' Behaviour, 5*(10), 1314-1322. \doi{10.1038/s41562-021-01084-x}
#'
#' The sources of the trend tests are given in [field_trends()].
#'
#' @seealso [field_trends()] and [vocabulary_trends()] for the field and its
#'   keywords; [authorship_turnover()], [authorship_joiners()], [authorship_survival()]
#'   and [authorship_order()] for one indicator in depth; [authorship_lotka()],
#'   [authorship_collaboration()], [author_clean()].
#'
#' @examples
#' # Ten papers a year for twelve years by 40 people, one to four authors each.
#' set.seed(4)
#' people <- sprintf("Author %02d, A.", 1:40)
#' papers <- data.frame(
#'   year = rep(2010:2021, each = 10),
#'   authors = vapply(seq_len(120), \(i) paste(sample(people, sample(1:4, 1)), collapse = "; "),
#'                    character(1))
#' )
#' status <- authorship_trends(papers, n = 5, period = 3, window = 2)
#' status
#' get_results(status, "authors")
#' get_results(status, "cohorts")
#' detailed <- authorship_trends(papers, n = 5, period = 3, window = 2, detailed = TRUE)
#' # Two sections the detailed indicators fill.
#' added <- get_results(detailed, "status", measure = c("freshness", "network"))
#' added
#' @export
authorship_trends <- function(data, n = 20, span = NULL, conf_level = 0.95, adjust = "none", period = 5, window = 3,
                          share = 0.1, buffer = 3, min_papers = 1, detailed = FALSE, sep = ";", ...) {
  # The earlier `top` was a percentage (10); `share` is a proportion (0.1), as everywhere in the package.
  earlier <- .earlier_arguments(list(...), c(top = "share"), if (!missing(share)) "share")$now
  if (!is.null(earlier$share)) {
    if (!(is.numeric(earlier$share) && length(earlier$share) == 1L && !is.na(earlier$share))) {
      .bad_input("`share` must be one proportion above 0 and below 1, such as 0.1")
    }
    share <- earlier$share / 100
  }
  .rf_check_span(span)
  # The papers of `span` are the corpus: nothing of another year is read.
  data <- .bb_span(.bb_check(data), span)
  .bb_needs(data, c("AU", "PY"))
  .bb_one_string(sep, "sep")
  n <- .bb_n(n)
  .bb_whole(period, "period")
  if (!is.null(window)) .bb_whole(window, "window")
  .bb_whole(buffer, "buffer", least = 0)
  .bb_whole(min_papers, "min_papers")
  if (!is.numeric(share) || length(share) != 1L || is.na(share) || share <= 0 || share >= 1) {
    .bad_input("`share` must be one proportion above 0 and below 1, such as 0.1")
  }
  # The indicator is defined on a percentage of the authors.
  top <- 100 * share
  if (!(isTRUE(detailed) || isFALSE(detailed))) .bad_input("`detailed` must be TRUE or FALSE")
  .ft_check_test(conf_level, adjust)
  year <- .bb_years(data$PY)
  from <- if (is.null(span) || is.na(span[1L])) -Inf else span[1L]
  to <- if (is.null(span) || is.na(span[2L])) Inf else span[2L]
  inside <- !is.na(year) & year >= from & year <= to
  per_year <- table(year[inside])
  years <- as.numeric(names(per_year))[per_year >= min_papers]
  small <- as.numeric(names(per_year))[per_year < min_papers]
  if (length(small) > 0L) {
    message(sprintf("author_status: %s with fewer than %s papers %s left out", paste(small, collapse = ", "),
                    format(min_papers), if (length(small) == 1L) "is" else "are"))
  }
  if (length(years) < 4L) {
    .bad_input(sprintf("a trend needs four years or more with papers; the data has %d%s", length(years),
                       if (is.null(span)) "" else " in the span"))
  }
  # Every dated paper is read: the history of an author lies before the span, and the flows look past it.
  dated <- data[!is.na(year), , drop = FALSE]
  long <- .ay_long(dated, sep, "author_status")
  yearly <- .as_yearly(long, dated, years, conf_level, period, window, top, sep, detailed)
  about <- .as_indicators[match(unique(yearly$indicator), .as_indicators$indicator), , drop = FALSE]
  about$label <- sub("PERIOD", format(period), about$label, fixed = TRUE)
  about$label <- sub("TOP", format(top), about$label, fixed = TRUE)
  about$label <- sub("WINDOW", if (is.null(window)) "in any other year" else sprintf("within %s years", format(window)),
                     about$label, fixed = TRUE)
  assembled <- .ft_assemble(yearly, about, conf_level, adjust, counted = .as_counted)
  status <- assembled$trends
  # Whether an indicator is core or detailed, beside its section.
  status <- data.frame(status["section"], set = about$set, status[setdiff(names(status), "section")],
                       stringsAsFactors = FALSE)
  authors <- .as_authors(long, years, n, conf_level, adjust)
  # authorship_survival() reads the same bylines and would say again what .ay_long() has said above.
  followed <- suppressMessages(authorship_survival(dated, buffer = buffer, conf_level = conf_level, sep = sep))$cohorts
  cohorts <- .as_cohorts(followed[followed$cohort %in% years, , drop = FALSE], max(long$year) - buffer)
  called <- table(factor(status$trend, levels = c("rising", "falling", "no trend shown")))
  .bb_result(status, "author_status", "authors",
             sprintf("Author status, %s to %s: %d indicators over %d years; %d rising, %d falling, %d with no trend shown",
                     format(min(years)), format(max(years)), nrow(status), length(years), called[["rising"]],
                     called[["falling"]], called[["no trend shown"]]),
             list(tables = list(years = assembled$years, shares = assembled$shares, authors = authors, cohorts = cohorts),
                  conf_level = conf_level, adjust = adjust, period = period, window = window, detailed = detailed))
}

.bb_plot_author_status <- function(table, about, measure = NULL) .bb_plot_field_status(table, about, measure)
