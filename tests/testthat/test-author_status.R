# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# authorship_trends(): established indicators of the authors of a field by year, each tested for a trend.
# The helpers are checked by hand; the verb is checked against the verbs that already measure the same thing.

quiet <- function(expr) suppressMessages(expr)

status_papers <- function() {
  set.seed(11)
  people <- sprintf("Author %03d, A.", 1:90)
  years <- rep(2008:2021, each = 14)
  authors <- vapply(seq_along(years), \(i) {
    pool <- people[seq_len(30 + 4 * (years[i] - 2008))]
    paste(sample(pool, sample(1:5, 1)), collapse = "; ")
  }, character(1))
  data.frame(id = sprintf("P%03d", seq_along(years)), year = years, authors = authors, stringsAsFactors = FALSE)
}

test_that("the Gini coefficient and the share of the top are those computed by hand", {
  # 1, 1, 2, 4: mean absolute difference over twice the mean.
  counts <- c(1, 1, 2, 4)
  by_hand <- sum(abs(outer(counts, counts, "-"))) / (2 * length(counts)^2 * mean(counts))
  expect_equal(.as_gini(counts), by_hand)
  expect_equal(.as_gini(c(3, 3, 3)), 0)
  expect_equal(.as_gini(rev(counts)), .as_gini(counts))
  expect_true(is.na(.as_gini(5)))
  # The two largest of 1, 1, 2, 4 hold 6 of 8.
  expect_equal(.as_top(counts, 2), 75)
  expect_equal(.as_top(counts, 4), 100)
  expect_true(is.na(.as_top(counts, 0)))
})

test_that("the four classes of flows are those of Price and Gursey, by hand", {
  # a: 2010, 2011, 2012; b: 2011 only; c: 2011, 2012; d: 2010, 2011; years 2010 to 2012.
  seen <- data.frame(author = c(1, 1, 1, 2, 3, 3, 4, 4), year = c(2010, 2011, 2012, 2011, 2011, 2012, 2010, 2011))
  flows <- .as_flows(seen, 2010:2012, NULL, 0.95)
  of <- \(class) flows[[class]]$part
  # 2011: a continues, b passes through, c is recruited, d ends. The end years have no classes.
  expect_identical(of("continuants"), c(NA, 1, NA))
  expect_identical(of("transients"), c(NA, 1, NA))
  expect_identical(of("recruits"), c(NA, 1, NA))
  expect_identical(of("terminators"), c(NA, 1, NA))
  expect_identical(flows$transients$whole, c(2, 4, 2))
  expect_equal(flows$recruits$value[2L], 25)
  # A window of one year: an author seen two years apart is not known before.
  apart <- data.frame(author = c(1, 1, 2, 2, 2), year = c(2010, 2012, 2010, 2011, 2012))
  near <- .as_flows(apart, 2010:2012, 1, 0.95)
  expect_identical(near$continuants$part, c(NA, 1, NA))
  far <- .as_flows(data.frame(author = c(1, 1, 2, 2, 2, 2, 2), year = c(2010, 2012, 2009, 2010, 2011, 2012, 2013)),
                   2009:2013, 1, 0.95)
  # 2012: author 1 has no paper in 2011 or 2013, so a transient within one year; author 2 continues.
  expect_identical(far$transients$part, c(NA, 1, 0, 1, NA))
  expect_identical(far$continuants$part, c(NA, 1, 1, 1, NA))
})

test_that("an alphabetical byline is told, and Waltman's estimate is (a - 1/n!) / (1 - 1/n!)", {
  long <- data.frame(paper = c(1, 1, 2, 2, 2, 3), author = c("Abel, A.", "Baker, B.", "Zed, Z.", "Abel, A.", "Mann, M.", "Solo, S."),
                     position = c(1, 2, 1, 2, 3, 1), size = c(2, 2, 3, 3, 3, 1), year = c(2020, 2020, 2020, 2020, 2020, 2020))
  found <- .as_alphabetical(long)
  expect_identical(found$ordered, c(TRUE, FALSE))
  expect_equal(found$intentional, c((1 - 1 / 2) / (1 - 1 / 2), (0 - 1 / 6) / (1 - 1 / 6)))
  expect_null(.as_alphabetical(long[long$size == 1, ]))
})

test_that("authorship_trends() gives one row per indicator, per indicator and year, and the further tables", {
  found <- quiet(authorship_trends(status_papers(), detailed = TRUE, n = 6))
  expect_s3_class(found, "scientometrics_result")
  expect_named(found, c("status", "years", "shares", "authors", "cohorts"))
  status <- found$status
  expect_identical(status$indicator, subset(.as_indicators, !section %in% c("Gender", "Geography"))$indicator)
  expect_identical(nrow(found$years), nrow(status) * 14L)
  expect_false("p_adjusted" %in% names(status))
  expect_identical(status$trend[!is.na(status$trend)] != "no trend shown", status$p_value[!is.na(status$trend)] < 0.05)
  expect_false(any(grepl("%", found$years$label, fixed = TRUE)))
  expect_true(all(is.na(found$years$counted) == is.na(found$years$count)))
  expect_identical(nrow(found$authors), 6L)
  expect_false(is.unsorted(rev(found$authors$papers)))
  expect_equal(found$authors$papers, with(found$authors, sole + first + last + middle))
  expect_true(all(c("share_change_per_year", "share_change_low", "share_change_high", "p_value", "trend") %in% names(found$authors)))
  # The cohorts in plain words: one row per year tested, counts beside shares, the recent ones not judged.
  cohorts <- found$cohorts
  expect_named(cohorts, c("entered", "authors", "one_paper_only", "percent_one_paper_only", "led_a_paper",
                          "percent_led_a_paper", "still_publishing", "percent_still_publishing"))
  expect_identical(cohorts$entered, as.numeric(2008:2021))
  expect_equal(cohorts$percent_one_paper_only, 100 * cohorts$one_paper_only / cohorts$authors)
  expect_equal(cohorts$percent_led_a_paper, 100 * cohorts$led_a_paper / cohorts$authors)
  expect_identical(is.na(cohorts$still_publishing), cohorts$entered > 2018)
  survival <- get_results(quiet(authorship_survival(status_papers())), "cohorts")
  expect_equal(cohorts$authors, survival$authors)
  expect_equal(cohorts$still_publishing[1:11], survival$active[1:11])
  first_years <- tapply(rep(status_papers()$year, lengths(strsplit(status_papers()$authors, "; "))),
                        unlist(strsplit(status_papers()$authors, "; ")), min)
  expect_equal(cohorts$authors, as.numeric(table(factor(first_years, levels = 2008:2021))))
  shown <- utils::capture.output(print(found))
  expect_match(shown[1L], "^Author status, 2008 to 2021: 26 indicators over 14 years")
  # The further tables are named as calls of get_results(), never as `x$name`.
  expect_true(any(grepl("get_results(x, \"authors\"), get_results(x, \"cohorts\")", shown, fixed = TRUE)))
  expect_false(any(grepl("x$", shown, fixed = TRUE)))
  expect_s3_class(plot(found, measure = "Flows"), "ggplot")
  expect_identical(names(plot(found, combined = FALSE)), unique(status$section))
  asked <- quiet(authorship_trends(status_papers(), detailed = TRUE, n = 6, adjust = "BH"))
  expect_equal(asked$status$p_adjusted, stats::p.adjust(asked$status$p_value, "BH"))
})

test_that("authorship_trends() agrees with the verbs that measure the same thing", {
  skip_on_cran()
  papers <- status_papers()
  years <- get_results(quiet(authorship_trends(papers, detailed = TRUE, window = 2, period = 3)), "years")
  of <- \(name, column = "value") years[[column]][years$indicator == name]
  turnover <- get_results(quiet(authorship_turnover(papers, window = 2)), "turnover")
  expect_equal(of("authors"), turnover$authors)
  expect_equal(of("transients", "count"), turnover$transients)
  expect_equal(of("recruits", "count"), turnover$newcomers)
  expect_equal(of("terminators", "count"), turnover$terminators)
  expect_equal(of("continuants", "count"), turnover$continuants)
  joiners <- get_results(quiet(authorship_joiners(papers)), "joiners")
  expect_equal(of("authorships"), joiners$authorships)
  expect_equal(of("incumbents", "count"), joiners$authorships - joiners$newcomers)
  expect_equal(of("node_freshness"), joiners$node_freshness)
  expect_equal(of("link_freshness"), joiners$link_freshness)
  together <- subset(get_results(quiet(authorship_collaboration(papers)), "collaboration"), period != "all")
  expect_equal(of("authors_per_paper"), together$authors_per_paper)
  expect_equal(of("multi_authored"), 100 * together$degree_of_collaboration)
  expect_equal(of("collaborative_coefficient"), together$collaboration_coefficient)
  field <- get_results(quiet(field_trends(papers)), "years")
  expect_equal(of("first_time_authors"), field$value[field$indicator == "first_time_authors"])
  # The whole data as one period: the byline and Lotka's exponent of the verbs made for them.
  all_years <- get_results(quiet(authorship_trends(papers, detailed = TRUE, period = 14)), "years")
  last <- \(name) utils::tail(all_years$value[all_years$indicator == name], 1L)
  lotka <- get_results(quiet(authorship_lotka(papers, seed = 1)), "fit")
  expect_equal(last("lotka_exponent"), lotka$value[lotka$measure == "beta_mle"])
  order <- get_results(quiet(authorship_order(papers, intentional = TRUE)), "order")
  alphabetical <- subset(all_years, indicator == "alphabetical")
  expect_equal(sum(alphabetical$count), order$alphabetical[1L])
  expect_equal(sum(alphabetical$out_of), order$papers[1L])
})

test_that("the indicators of a period need that many years behind them, and follow `period` and `top`", {
  papers <- status_papers()
  years <- get_results(quiet(authorship_trends(papers, detailed = TRUE, period = 4)), "years")
  gini <- subset(years, indicator == "gini")
  expect_identical(is.na(gini$value), gini$year < 2011)
  # The Gini of the last four years, by hand.
  counts <- as.numeric(table(trimws(unlist(strsplit(papers$authors[papers$year >= 2018], ";")))))
  expect_equal(utils::tail(gini$value, 1L), .as_gini(counts))
  top <- subset(years, indicator == "top_share")
  expect_equal(utils::tail(top$value, 1L), .as_top(counts, ceiling(length(counts) / 10)))
  elite <- subset(years, indicator == "price_elite")
  expect_equal(utils::tail(elite$value, 1L), .as_top(counts, round(sqrt(length(counts)))))
  wider <- get_results(quiet(authorship_trends(papers, detailed = TRUE, period = 4, share = 0.5)), "years")
  expect_true(all(subset(wider, indicator == "top_share")$value >= top$value, na.rm = TRUE))
})

test_that("authorship_trends() does not depend on the order of the papers, and a span is the papers of its years", {
  papers <- status_papers()
  set.seed(5)
  shuffled <- papers[sample(nrow(papers)), ]
  expect_equal(get_results(quiet(authorship_trends(shuffled, detailed = TRUE)), "years"), get_results(quiet(authorship_trends(papers, detailed = TRUE)), "years"))
  whole <- get_results(quiet(authorship_trends(papers, detailed = TRUE)), "years")
  later <- get_results(quiet(authorship_trends(papers, detailed = TRUE, span = c(2012, 2021))), "years")
  years_of <- .bb_number(.bb_internal(papers)$PY)
  cut <- get_results(quiet(authorship_trends(papers[years_of >= 2012 & years_of <= 2021, ], detailed = TRUE)), "years")
  expect_equal(later, cut)
  same <- \(name) expect_equal(later$value[later$indicator == name], cut$value[cut$indicator == name])
  same("first_time_authors")
  same("transients")
  same("gini")
  same("link_freshness")
})

test_that("gender adds the three shares of women when the data has it", {
  papers <- status_papers()
  papers$gender <- vapply(strsplit(papers$authors, "; "), \(a) {
    number <- as.integer(sub("Author (\\d+), A\\.", "\\1", a))
    paste(ifelse(number %% 3 == 0, "unassigned", ifelse(number %% 2 == 0, "female", "male")), collapse = ";")
  }, character(1))
  found <- quiet(authorship_trends(papers, detailed = TRUE))
  expect_true(all(c("women", "women_first", "women_last") %in% found$status$indicator))
  women <- subset(found$years, indicator == "women" & year == 2021)
  names_2021 <- trimws(unlist(strsplit(papers$authors[papers$year == 2021], ";")))
  number <- as.integer(sub("Author (\\d+), A\\.", "\\1", names_2021))
  expect_identical(women$out_of, as.numeric(sum(number %% 3 != 0)))
  expect_identical(women$count, as.numeric(sum(number %% 3 != 0 & number %% 2 == 0)))
})

test_that("authorship_trends() refuses what it cannot test", {
  papers <- status_papers()
  expect_error(authorship_trends(subset(papers, select = -authors)), class = "scientometrics_bad_input")
  expect_error(authorship_trends(subset(papers, select = -year)), class = "scientometrics_bad_input")
  expect_error(authorship_trends(subset(papers, year <= 2010)), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, detailed = TRUE, period = 0), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, detailed = TRUE, window = 0), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, detailed = TRUE, share = 1), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, detailed = TRUE, adjust = "mine"), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, detailed = TRUE, conf_level = 1), class = "scientometrics_bad_input")
  expect_error(authorship_trends("papers"), class = "scientometrics_bad_input")
})

test_that("the network of a period is that of igraph on the same pairs", {
  skip_if_not_installed("igraph")
  papers <- status_papers()
  years <- get_results(quiet(authorship_trends(papers, detailed = TRUE, period = 3)), "years")
  last <- \(name) utils::tail(years$value[years$indicator == name], 1L)
  bylines <- lapply(strsplit(papers$authors[papers$year >= 2019], "; "), unique)
  pairs <- do.call(rbind, lapply(bylines[lengths(bylines) > 1L], \(a) t(utils::combn(sort(a), 2L))))
  everyone <- unique(unlist(bylines))
  graph <- igraph::simplify(igraph::graph_from_data_frame(as.data.frame(pairs), directed = FALSE,
                                                         vertices = data.frame(name = everyone)))
  expect_equal(last("collaborators_per_author"), mean(igraph::degree(graph)))
  parts <- igraph::components(graph)
  expect_equal(last("largest_component"), 100 * max(parts$csize) / length(everyone))
  expect_equal(last("clustering"), igraph::transitivity(graph, type = "global"))
  largest <- igraph::induced_subgraph(graph, which(parts$membership == which.max(parts$csize)))
  expect_equal(last("mean_distance"), igraph::mean_distance(largest, directed = FALSE))
})

test_that("the countries of the authors add the geography of the year", {
  papers <- status_papers()
  set.seed(3)
  places <- c("Finland", "Spain", "Japan", "Chile")
  papers$country <- vapply(strsplit(papers$authors, "; "), \(a) paste(sample(places, length(a), replace = TRUE), collapse = "; "),
                           character(1))
  found <- quiet(authorship_trends(papers, detailed = TRUE))
  expect_true(all(c("international_collaboration", "multilateral", "countries_per_paper", "countries") %in% found$status$indicator))
  of <- \(name, column = "value") found$years[[column]][found$years$indicator == name & found$years$year == 2021]
  mine <- lapply(strsplit(papers$country[papers$year == 2021], "; "), unique)
  expect_identical(of("international_collaboration", "count"), as.numeric(sum(lengths(mine) > 1L)))
  expect_identical(of("multilateral", "count"), as.numeric(sum(lengths(mine) > 2L)))
  expect_equal(of("countries_per_paper"), mean(lengths(mine)))
  expect_identical(of("countries"), as.numeric(length(unique(unlist(mine)))))
  field <- get_results(quiet(field_trends(papers)), "years")
  expect_equal(found$years$value[found$years$indicator == "international_collaboration"],
               field$value[field$indicator == "international_collaboration"])
})

test_that("authorship_trends() gives the core indicators unless the detailed ones are asked for", {
  papers <- status_papers()
  core <- get_results(quiet(authorship_trends(papers)), "status")
  all <- get_results(quiet(authorship_trends(papers, detailed = TRUE)), "status")
  expect_true(all(core$set == "core"))
  expect_identical(core$indicator, all$indicator[all$set == "core"])
  expect_true(all(c("gini", "transients", "clustering") %in% all$indicator))
  expect_false(any(c("gini", "transients", "clustering") %in% core$indicator))
  # A core indicator has the same values in both.
  shared <- setdiff(names(core), "p_adjusted")
  expect_equal(core[shared], all[all$set == "core", shared], ignore_attr = TRUE)
  expect_identical(nrow(.as_indicators), 33L)
  expect_identical(sum(.as_indicators$set == "core"), 12L)
  # The active years of an author are the distinct years with a paper, between the first and the last.
  followed <- get_results(quiet(authorship_trends(papers, n = 3)), "authors")
  by_hand <- vapply(followed$author, \(name) {
    length(unique(papers$year[vapply(strsplit(papers$authors, ";"), \(byline) name %in% trimws(byline), logical(1))]))
  }, integer(1))
  expect_equal(followed$active_years, unname(by_hand))
  expect_true(all(followed$active_years <= followed$last_year - followed$first_year + 1))
  expect_error(authorship_trends(papers, detailed = NA), class = "scientometrics_bad_input")
})

# ---- added: the verb on nine papers by hand, an error path and an invariant -----------

# Nine papers of six people, 2016 to 2021.
nine_papers <- function() {
  data.frame(
    year = c(2016, 2017, 2017, 2018, 2018, 2019, 2019, 2020, 2021),
    authors = c("Ahn, J.", "Ahn, J.; Berg, K.", "Cruz, L.", "Berg, K.; Diaz, M.", "Ahn, J.",
                "Berg, K.; Ahn, J.; Eko, P.", "Fox, R.", "Ahn, J.; Fox, R.", "Berg, K."),
    stringsAsFactors = FALSE
  )
}

test_that("authorship_trends() on nine papers: the core and the detailed indicators counted by hand", {
  found <- quiet(authorship_trends(nine_papers(), n = 3, period = 3, window = 1, buffer = 1, detailed = TRUE))
  years <- get_results(found, "years")
  of <- \(name) subset(years, indicator == name)$value
  expect_equal(of("authors"), c(1, 3, 3, 4, 2, 1))
  # New: Berg and Cruz of three in 2017, Diaz of three in 2018, Eko and Fox of four in 2019.
  expect_equal(of("first_time_authors"), c(NA, 200 / 3, 100 / 3, 50, 0, 0))
  expect_equal(of("papers_per_author"), c(1, 2 / 3, 2 / 3, 1 / 2, 1 / 2, 1))
  # Three years up to 2019: Ahn 3, Berg 3, Cruz, Diaz, Eko and Fox 1 paper each.
  expect_equal(of("one_paper_authors"), c(NA, NA, 50, 400 / 6, 40, 25))
  # A window of one year: in 2019 Ahn continues, Berg terminates, Eko passes through, Fox is recruited.
  expect_equal(of("continuants"), c(NA, 100 / 3, 200 / 3, 25, 0, NA))
  expect_equal(of("transients"), c(NA, 100 / 3, 100 / 3, 25, 0, NA))
  expect_equal(of("recruits"), c(NA, 100 / 3, 0, 25, 0, NA))
  expect_equal(of("terminators"), c(NA, 0, 0, 25, 100, NA))
  expect_equal(of("authors_per_paper"), c(1, 3 / 2, 3 / 2, 2, 2, 1))
  expect_equal(of("multi_authored"), c(0, 50, 50, 50, 100, 0))
  expect_equal(of("collaborative_coefficient"), c(0, 1 / 4, 1 / 4, 1 / 3, 1 / 2, 0))
  expect_equal(of("incumbents"), c(NA, 100 / 3, 200 / 3, 50, 100, 100))
  # 2019: Berg, Ahn, Eko; Ahn and Berg wrote together in 2017: one of three fresh, two of three pairs new.
  expect_equal(of("node_freshness")[4], 1 / 3)
  expect_equal(of("link_freshness")[4], 2 / 3)
  # Berg, Ahn, Eko is not in order: (0 - 1/6) / (1 - 1/6).
  expect_equal(of("alphabetical"), c(NA, 100, 100, 0, 100, NA))
  expect_equal(of("intentional_alphabetical")[4], -20)
  # 2017 to 2019: Ahn-Berg, Berg-Diaz, Berg-Eko, Ahn-Eko among six authors.
  expect_equal(of("collaborators_per_author")[4], 2 * 4 / 6)
  authors <- get_results(found, "authors")
  expect_identical(authors$author, c("Ahn, J.", "Berg, K.", "Fox, R."))
  expect_equal(authors$papers, c(5, 4, 2))
  expect_equal(authors$papers_fractional, c(1 + 1 / 2 + 1 + 1 / 3 + 1 / 2, 1 / 2 + 1 / 2 + 1 / 3 + 1, 1 + 1 / 2))
  expect_equal(authors$active_years, c(5, 4, 2))
  expect_equal(c(authors$sole[1], authors$first[1], authors$last[1], authors$middle[1]), c(2, 2, 0, 1))
  cohorts <- get_results(found, "cohorts")
  expect_equal(cohorts$entered, c(2016, 2017, 2018, 2019))
  expect_equal(cohorts$authors, c(1, 2, 1, 2))
  expect_equal(cohorts$one_paper_only, c(0, 1, 1, 1))
  expect_equal(cohorts$led_a_paper, c(1, 2, 0, 1))
  # A paper in 2021, the last year: Berg alone.
  expect_equal(cohorts$still_publishing, c(0, 1, 0, 0))
  skip_if_not_installed("igraph")
  # The largest component of 2017 to 2019 holds Ahn, Berg, Diaz and Eko; one triangle among five triples.
  expect_equal(of("largest_component")[4], 100 * 4 / 6)
  expect_equal(of("clustering")[4], 3 / 5)
})

test_that("authorship_trends() refuses a bad `n`, `buffer`, `min_papers`, `window` or `sep` by class", {
  papers <- status_papers()
  expect_error(authorship_trends(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, buffer = -1), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, min_papers = 0), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, window = 1.5), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, sep = ""), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, span = c(2020, 2021)), class = "scientometrics_bad_input")
})

test_that("renaming the authors one for one changes no core indicator", {
  papers <- status_papers()
  renamed <- transform(papers, authors = gsub("Author ", "Writer ", authors, fixed = TRUE))
  straight <- get_results(quiet(authorship_trends(papers)), "status")
  moved <- get_results(quiet(authorship_trends(renamed)), "status")
  expect_equal(moved, straight)
  expect_equal(get_results(quiet(authorship_trends(renamed)), "years"), get_results(quiet(authorship_trends(papers)), "years"))
})
