# field_trends(): established indicators of a field by year, each tested for a trend.
# Reference values of the statistics are from independent implementations, computed once
# (local_testing_and_equivalence/field_status_equivalence.R): trend 1.1.6 (mk.test, sens.slope),
# modifiedmk (mmkh), stats (cor, prop.test).

quiet <- function(expr) suppressMessages(expr)

# Papers of 2011 to 2022 whose teams, countries and open access grow with the years.
trend_papers <- function() {
  set.seed(31)
  years <- rep(2011:2022, times = 20 + 2 * seq_len(12))
  step <- years - 2010
  team <- pmax(1L, rpois(length(years), 0.5 + step / 4))
  authors <- vapply(seq_along(years), \(i) paste(sprintf("A%d", sample(40 + 12 * step[i], team[i])), collapse = "; "),
                    character(1))
  countries <- vapply(seq_along(years), \(i) {
    paste(sample(c("Finland", "Spain", "Chile"), team[i], replace = TRUE,
                 prob = c(1 - step[i] / 30, step[i] / 60, step[i] / 60)), collapse = "; ")
  }, character(1))
  references <- vapply(seq_along(years), \(i) {
    cited <- years[i] - sample(0:12, 3 + step[i], replace = TRUE)
    paste(sprintf("Author%d X., Title %d of %d, Journal %d, %d, pp. 1-9, (%d)", seq_along(cited), i, seq_along(cited),
                  seq_along(cited), seq_along(cited), cited), collapse = "; ")
  }, character(1))
  data.frame(id = sprintf("P%04d", seq_along(years)), year = years, authors = authors, country = countries,
             references = references,
             # Keywords: a core every paper may use, and words of the year alone, fewer as the years pass.
             keywords = vapply(seq_along(years), \(i) {
               paste(c(sample(sprintf("core %d", 1:30), 3), sprintf("Y%d W%d", years[i], sample(40 - 3 * step[i], 1))),
                     collapse = "; ")
             }, character(1)),
             open_access = ifelse(runif(length(years)) < step / 14, "All Open Access; Gold Open Access", NA),
             # Every year has an even number of papers: exactly half of them acknowledge funding.
             funding_details = ifelse(stats::ave(years, years, FUN = seq_along) %% 2 == 0, "Academy of Somewhere", NA),
             stringsAsFactors = FALSE)
}

# ---- the statistics ----------------------------------------------------------------

test_that("Mann-Kendall: a hand-computed series, exact", {
  # Four rising values: all 6 pairs rise, S = 6; one of 4! orders in each tail, p = 2/24.
  rising <- .ft_mann_kendall(1:4, c(1, 3, 4, 8))
  expect_identical(rising$s, 6)
  expect_equal(rising$tau, 1)
  expect_true(rising$exact)
  expect_equal(rising$p_value, 2 / 24)
  # Variance without ties: n(n-1)(2n+5)/18 = 4*3*13/18.
  expect_equal(rising$variance, 4 * 3 * 13 / 18)
})

test_that("Mann-Kendall with ties is that of trend::mk.test()", {
  value <- c(1, 2, 2, 3, 5, 4, 4, 6, 6, 9)
  tested <- .ft_mann_kendall(seq_along(value), value)
  expect_identical(tested$s, 38)
  expect_equal(tested$variance, 122)
  expect_equal(tested$tau, 0.874083041833649, tolerance = 1e-12)
  expect_equal(tested$z, 3.34982260357319, tolerance = 1e-12)
  expect_false(tested$exact)
  expect_equal(tested$p_value, 8.08633304804143e-04, tolerance = 1e-10)
})

test_that("Mann-Kendall: a constant series has no trend, and the test is symmetric", {
  flat <- .ft_mann_kendall(1:6, rep(3, 6))
  expect_identical(c(flat$s, flat$tau, flat$z, flat$p_value), c(0, 0, 0, 1))
  value <- c(2, 5, 3, 8, 7, 11, 9)
  up <- .ft_mann_kendall(seq_along(value), value)
  down <- .ft_mann_kendall(seq_along(value), -value)
  expect_identical(down$s, -up$s)
  expect_equal(down$p_value, up$p_value)
  # Ranks alone count: any rising transformation of the values gives the same test.
  expect_equal(.ft_mann_kendall(seq_along(value), exp(value))$p_value, up$p_value)
  # The years as they are, or shifted: the same test.
  expect_equal(.ft_mann_kendall(2000 + seq_along(value), value)$p_value, up$p_value)
})

test_that("Sen's slope: by hand, and with the interval of trend::sens.slope()", {
  # Slopes of the six pairs of (1,1) (2,3) (3,2) (4,6): 2, 1/2, 5/3, -1, 3/2, 4; median (3/2 + 5/3) / 2.
  hand <- .ft_sen_slope(1:4, c(1, 3, 2, 6), variance = 4 * 3 * 13 / 18, conf_level = 0.95)
  expect_equal(hand$slope, (3 / 2 + 5 / 3) / 2)
  value <- c(1, 2, 2, 3, 5, 4, 4, 6, 6, 9)
  sen <- .ft_sen_slope(seq_along(value), value, variance = 122, conf_level = 0.95)
  expect_equal(c(sen$slope, sen$low, sen$high), c(2 / 3, 0.5, 1), tolerance = 1e-12)
  # The slope follows the unit of the values and of the years.
  scaled <- .ft_sen_slope(2 * seq_along(value), 10 * value, variance = 122, conf_level = 0.95)
  expect_equal(scaled$slope, 5 * sen$slope)
  # The line passes through the middle of the points.
  expect_equal(stats::median(value - sen$slope * seq_along(value)), sen$intercept)
})

test_that("Hamed and Rao's correction is that of modifiedmk::mmkh()", {
  value <- c(2.1, 2.9, 3.2, 4.8, 4.1, 5.9, 7.2, 6.8, 8.1, 9.7, 9.2, 11.4, 12.9, 12.1, 14.3, 13.2, 12.5, 11.9, 12.8, 14.9)
  tested <- .ft_mann_kendall(seq_along(value), value)
  sen <- .ft_sen_slope(seq_along(value), value, tested$variance, 0.95)
  expect_equal(tested$variance, 950)
  expect_equal(sen$slope, 0.7, tolerance = 1e-12)
  serial <- .ft_hamed_rao(value, tested$s, tested$variance, sen$slope, 0.95)
  expect_equal(serial$ratio, 1.761538461538461719513, tolerance = 1e-10)
  expect_equal(serial$p_value, 0.000124099342329146630, tolerance = 1e-8)
  # Too short a series has no correction.
  expect_true(is.na(.ft_hamed_rao(c(1, 2, 3), 3, 11 / 3, 1, 0.95)$p_value))
})

test_that("Wilson's interval is that of prop.test() without continuity correction", {
  wilson <- .ft_wilson(5, 10, 0.95)
  expect_equal(c(wilson$low, wilson$high), c(0.236593090512564, 0.763406909487436), tolerance = 1e-12)
  # Inside 0 and 1 at the ends, where the Wald interval is not.
  none <- .ft_wilson(0, 20, 0.95)
  expect_identical(none$low, 0)
  expect_gt(none$high, 0)
  # Wider with fewer papers, and with more confidence.
  expect_gt(diff(unlist(.ft_wilson(5, 10, 0.95))), diff(unlist(.ft_wilson(50, 100, 0.95))))
  expect_gt(diff(unlist(.ft_wilson(5, 10, 0.99))), diff(unlist(.ft_wilson(5, 10, 0.95))))
})

test_that("the trend of a proportion: Cochran-Armitage by its formula, the odds ratio by glm", {
  years <- 2011:2018
  whole <- c(40, 56, 62, 80, 96, 120, 134, 150)
  part <- c(6, 9, 13, 20, 27, 39, 45, 60)
  fitted <- .ft_proportion_trend(years, part, whole, 0.95)
  # Armitage (1955): chi-squared = [sum x (k - n p)]^2 / [p (1 - p) (sum n x^2 - (sum n x)^2 / N)].
  share <- sum(part) / sum(whole)
  chi <- sum(years * (part - whole * share))^2 /
    (share * (1 - share) * (sum(whole * years^2) - sum(whole * years)^2 / sum(whole)))
  expect_equal(fitted$chi_squared, chi, tolerance = 1e-10)
  expect_equal(fitted$p_value, stats::pchisq(chi, 1, lower.tail = FALSE), tolerance = 1e-6)
  plain <- stats::glm(cbind(part, whole - part) ~ years, family = stats::quasibinomial())
  expect_equal(fitted$odds_ratio, unname(exp(stats::coef(plain)[2L])), tolerance = 1e-8)
  expect_gt(fitted$odds_ratio, 1)
  expect_lt(fitted$low, fitted$odds_ratio)
  expect_gt(fitted$high, fitted$odds_ratio)
  # The formula is that of stats::prop.trend.test().
  expect_equal(fitted$chi_squared, unname(stats::prop.trend.test(part, whole, score = years)$statistic), tolerance = 1e-8)
  # A share that does not move: no trend, and no warning.
  expect_no_warning(still <- .ft_proportion_trend(years, whole / 2, whole, 0.95))
  expect_equal(c(still$chi_squared, still$p_value, still$odds_ratio), c(0, 1, 1))
  # Nothing to fit when no paper, or every paper, is inside.
  expect_true(is.na(.ft_proportion_trend(years, rep(0, 8), whole, 0.95)$odds_ratio))
  expect_true(is.na(.ft_proportion_trend(years, whole, whole, 0.95)$p_value))
})

test_that("a ratio counted on references takes the paper as the unit", {
  # Year 2020: three papers with 2 of 4, 3 of 6 and 1 of 10 recent references: 6 of 20 = 30%.
  part <- c(2, 3, 1)
  whole <- c(4, 6, 10)
  rows <- .ft_ratio(rep(2020, 3), 2020, part, whole, 0.95)
  expect_equal(rows$value, 30)
  # Cochran (1977): se = sqrt(sum (y - R x)^2 / (n - 1) / n) / mean(x).
  error <- sqrt(sum((part - 0.3 * whole)^2) / 2 / 3) / mean(whole)
  reach <- stats::qt(0.975, 2) * error
  expect_equal(c(rows$conf_low, rows$conf_high), 100 * c(max(0, 0.3 - reach), min(1, 0.3 + reach)))
  expect_identical(c(rows$n, rows$part, rows$whole), c(3, 6, 20))
  # One paper: a value, no interval.
  one <- .ft_ratio(2020, 2020, 2, 4, 0.95)
  expect_equal(one$value, 50)
  expect_true(is.na(one$conf_low))
})

test_that("a share of papers and a mean over papers, a year at a time", {
  year <- c(2020, 2020, 2020, 2020, 2021, 2021)
  share <- .ft_share(year, 2020:2022, c(TRUE, TRUE, FALSE, NA, TRUE, FALSE), rep(TRUE, 6), 0.95)
  # 2020: 2 of the 3 papers that can be read; 2021: 1 of 2; 2022: no paper.
  expect_equal(share$value, c(200 / 3, 50, NA))
  expect_identical(share$whole, c(3, 2, 0))
  expect_true(all(share$conf_low[1:2] < share$value[1:2] & share$conf_high[1:2] > share$value[1:2]))
  average <- .ft_mean(year, 2020:2022, c(1, 2, 3, NA, 4, 6), 0.95)
  expect_equal(average$value, c(2, 5, NA))
  expect_equal(average$conf_high[1L] - average$value[1L], stats::qt(0.975, 2) * stats::sd(1:3) / sqrt(3))
})

# ---- the verb ----------------------------------------------------------------------

test_that("field_trends() gives one row per indicator, one per indicator and year, one per share", {
  found <- quiet(field_trends(trend_papers()))
  expect_s3_class(found, "scientometrics_result")
  expect_named(found, c("status", "years", "shares"))
  trends <- get_results(found, "status")
  years <- get_results(found, "years")
  shares <- get_results(found, "shares")
  expect_identical(trends$indicator,
                   c("papers", "degree_of_collaboration", "collaborative_index", "collaborative_coefficient",
                     "international_collaboration", "first_time_authors", "references_per_paper", "price_index",
                     "mean_reference_age", "median_reference_age", "keywords", "keywords_per_paper",
                     "distinct_keywords_per_paper", "rarefied_keywords", "keyword_diversity", "keyword_diversity_2",
                     "keyword_evenness", "keyword_stability", "new_keywords", "open_access", "funding_acknowledged"))
  expect_identical(nrow(years), 21L * 12L)
  expect_identical(anyDuplicated(years[c("indicator", "year")]), 0L)
  expect_identical(shares$indicator, trends$indicator[trends$kind == "share"])
  expect_true(all(trends$trend %in% c("rising", "falling", "no trend shown")))
  # Every indicator names its source.
  expect_false(any(is.na(trends$source) | !nzchar(trends$source)))
  # An interval holds its value.
  banded <- subset(years, !is.na(conf_low))
  expect_true(all(banded$conf_low <= banded$value + 1e-9 & banded$conf_high >= banded$value - 1e-9))
})

test_that("field_trends() finds the trends built into the papers, and none in what is constant", {
  trends <- get_results(quiet(field_trends(trend_papers())), "status")
  of <- \(name) trends$trend[trends$indicator == name]
  expect_identical(of("papers"), "rising")
  expect_identical(of("collaborative_index"), "rising")
  expect_identical(of("references_per_paper"), "rising")
  expect_identical(of("open_access"), "rising")
  # Funding is acknowledged by exactly half of the papers of every year.
  expect_identical(of("funding_acknowledged"), "no trend shown")
  rising <- subset(trends, trend == "rising")
  expect_true(all(rising$tau > 0 & rising$slope >= 0))
  expect_true(all(is.na(trends$holds) == (trends$trend == "no trend shown")))
})

test_that("no adjustment is made unless asked for, and a stricter level calls fewer trends", {
  papers <- trend_papers()
  trends <- get_results(quiet(field_trends(papers)), "status")
  expect_false("p_adjusted" %in% names(trends))
  # The trend is called on the p-value as it is.
  expect_identical(trends$trend != "no trend shown", trends$p_value < 0.05)
  asked <- quiet(field_trends(papers, adjust = "holm"))
  held <- get_results(asked, "status")
  expect_equal(held$p_adjusted, stats::p.adjust(held$p_value, "holm"))
  expect_equal(held$p_value, trends$p_value)
  expect_identical(held$trend != "no trend shown", held$p_adjusted < 0.05)
  expect_true("adjusted p (holm)" %in% names(.ft_lines(asked)))
  expect_true(any(grepl("p adjusted together (holm)", utils::capture.output(print(asked)), fixed = TRUE)))
  strict <- get_results(quiet(field_trends(papers, conf_level = 0.999)), "status")
  expect_lte(sum(strict$trend != "no trend shown"), sum(trends$trend != "no trend shown"))
  # The test itself does not depend on the level.
  expect_equal(strict$p_value, trends$p_value)
})

test_that("the indicators are those of authorship_collaboration() and reference_age()", {
  papers <- trend_papers()
  years <- get_results(quiet(field_trends(papers)), "years")
  of <- \(name) years$value[years$indicator == name]
  together <- as.data.frame(quiet(authorship_collaboration(papers)))
  together <- subset(together, period != "all")
  expect_equal(of("degree_of_collaboration"), 100 * together$degree_of_collaboration)
  expect_equal(of("collaborative_index"), together$authors_per_paper)
  expect_equal(of("collaborative_coefficient"), together$collaboration_coefficient)
  aged <- as.data.frame(quiet(reference_age(papers)))
  expect_equal(of("price_index"), aged$price_index)
  expect_equal(of("mean_reference_age"), aged$mean_age)
  expect_equal(of("median_reference_age"), aged$median_age)
  expect_equal(of("references_per_paper"), aged$references / aged$papers)
})

test_that("first-time authors are those authorship_turnover() sees for the first time", {
  papers <- trend_papers()
  years <- get_results(quiet(field_trends(papers)), "years")
  first_time <- subset(years, indicator == "first_time_authors")
  # The first year of the data has nothing before it.
  expect_true(is.na(first_time$value[first_time$year == 2011]))
  turnover <- as.data.frame(quiet(authorship_turnover(papers)))
  inner <- subset(turnover, !is.na(newcomers))
  expect_equal(first_time$value[match(inner$year, first_time$year)],
               100 * (inner$newcomers + inner$transients) / inner$authors)
  # A span is the papers of its years: an author is first-time among them, as in the same call on those papers.
  years_of <- .bb_number(.bb_internal(papers)$PY)
  later <- get_results(quiet(field_trends(papers, span = c(2014, 2022))), "years")
  cut <- get_results(quiet(field_trends(papers[years_of >= 2014 & years_of <= 2022, ])), "years")
  expect_equal(later, cut)
  expect_true(is.na(subset(later, indicator == "first_time_authors" & year == 2014)$value))
})

test_that("field_trends() does not depend on the order of the papers", {
  papers <- trend_papers()
  set.seed(4)
  shuffled <- papers[sample(nrow(papers)), ]
  straight <- quiet(field_trends(papers))
  turned <- quiet(field_trends(shuffled))
  expect_equal(get_results(turned, "years"), get_results(straight, "years"))
  expect_equal(get_results(turned, "status"), get_results(straight, "status"))
})

test_that("an indicator whose field the data lacks is left out", {
  bare <- subset(trend_papers(), select = c(id, year, authors))
  trends <- get_results(quiet(field_trends(bare)), "status")
  expect_identical(trends$indicator, c("papers", "degree_of_collaboration", "collaborative_index",
                                       "collaborative_coefficient", "first_time_authors"))
  expect_false("Themes" %in% trends$section)
  unread <- get_results(quiet(field_trends(trend_papers(), references = FALSE)), "status")
  expect_false(any(unread$section == "References"))
  only_years <- get_results(field_trends(data.frame(year = rep(2011:2016, times = 1:6))), "status")
  expect_identical(only_years$indicator, "papers")
  expect_identical(only_years$trend, "rising")
})

test_that("rarefaction is exact: every draw of m papers, counted", {
  # Six papers of one year, and which of five keywords each uses.
  uses <- rbind(c(1, 1, 0, 0, 0), c(1, 0, 1, 0, 0), c(1, 0, 0, 0, 0), c(0, 1, 0, 1, 0), c(1, 0, 0, 0, 1), c(0, 1, 1, 0, 0))
  papers_using <- colSums(uses)
  drawn <- \(m) mean(apply(utils::combn(6, m), 2, \(rows) sum(colSums(uses[rows, , drop = FALSE]) > 0)))
  expect_equal(vapply(1:6, \(m) .ft_rarefied(papers_using, 6, m), numeric(1)), vapply(1:6, drawn, numeric(1)))
  # All the papers: all the keywords. One paper: the keywords of a paper, on average.
  expect_equal(.ft_rarefied(papers_using, 6, 6), 5)
  expect_equal(.ft_rarefied(papers_using, 6, 1), mean(rowSums(uses)))
  # More papers never show fewer keywords; more papers than the year has, no value.
  expect_true(all(diff(vapply(1:6, \(m) .ft_rarefied(papers_using, 6, m), numeric(1))) >= 0))
  expect_true(is.na(.ft_rarefied(papers_using, 6, 7)))
})

test_that("the size and the diversity of the keywords of a year: by hand", {
  # 2020: three papers, keywords a (3 papers), b (2), c (1): 6 uses. 2021: two papers, four keywords once each.
  keywords <- c("a; b; A", "a; b", "a; c", "p; q", "r; s")
  year <- c(2020, 2020, 2020, 2021, 2021)
  found <- .ft_keyword_diversity(keywords, year, 2020:2021, ";", 0.95)
  series <- found$series
  expect_identical(found$sample_papers, 2)
  expect_equal(series$keywords$value, c(3, 4))
  # A keyword counts once in a paper: "a; b; A" has two.
  expect_equal(series$keywords_per_paper$value, c(2, 2))
  expect_equal(series$distinct_keywords_per_paper$value, c(1, 2))
  share <- c(3, 2, 1) / 6
  expect_equal(series$keyword_diversity$value, c(exp(-sum(share * log(share))), 4))
  expect_equal(series$keyword_diversity_2$value, c(1 / sum(share^2), 4))
  # Four keywords used equally: as diverse as four can be.
  expect_equal(series$keyword_evenness$value, c(-sum(share * log(share)) / log(3), 1))
  # In two papers of 2020: pairs (1,2) a b, (1,3) a b c, (2,3) a b c: 8/3. In the two papers of 2021: all four.
  expect_equal(series$rarefied_keywords$value, c(8 / 3, 4))
  # Hill's numbers fall with the order, and never exceed the keywords.
  expect_true(all(series$keyword_diversity_2$value <= series$keyword_diversity$value + 1e-12))
  expect_true(all(series$keyword_diversity$value <= series$keywords$value + 1e-12))
  # The same papers twice over: as diverse, as even; the vocabulary no larger.
  twice <- .ft_keyword_diversity(rep(keywords, 2), rep(year, 2), 2020:2021, ";", 0.95)$series
  expect_equal(twice$keyword_diversity$value, series$keyword_diversity$value)
  expect_equal(twice$keyword_evenness$value, series$keyword_evenness$value)
  expect_identical(twice$keywords$value, series$keywords$value)
})

test_that("the rarefied count is of the papers asked for, and says so", {
  papers <- trend_papers()
  trends <- get_results(quiet(field_trends(papers, references = FALSE)), "status")
  # The smallest year, 2011, has 22 papers.
  expect_true(any(grepl("expected in 22 papers", trends$label, fixed = TRUE)))
  fewer <- quiet(field_trends(papers, references = FALSE, sample_papers = 10))
  expect_true(any(grepl("expected in 10 papers", get_results(fewer, "status")$label, fixed = TRUE)))
  of <- \(x) subset(get_results(x, "years"), indicator == "rarefied_keywords")$value
  expect_true(all(of(fewer) < of(quiet(field_trends(papers, references = FALSE)))))
  expect_error(field_trends(papers, sample_papers = 0), class = "scientometrics_bad_input")
})

test_that("the keywords of a year against the year before: by hand", {
  # 2020: a, b, c. 2021: b, c, d, e (capitals and a repeat aside). 2022: none. 2023: e.
  keywords <- c("a; b", "B; c", "b; c; D", "d; e; E", NA, "e")
  year <- c(2020, 2020, 2021, 2021, 2022, 2023)
  themes <- .ft_keyword_continuity(keywords, year, 2020:2023, ";", 0.95)
  # 2021 shares b and c with 2020: 2 / (4 + 3 - 2); d and e are new: 2 of 4.
  expect_equal(themes$stability$value, c(NA, 2 / 5, NA, NA))
  expect_equal(themes$new$value, c(NA, 50, NA, NA))
  expect_identical(themes$new$whole[2L], 4)
  # The index is that of the two sets, whichever is first (Jaccard).
  # The years turned round (2020 <-> 2023, 2021 <-> 2022): the same two sets meet in 2023.
  back <- .ft_keyword_continuity(keywords, 4043 - year, 2020:2023, ";", 0.95)
  expect_equal(back$stability$value[4L], 2 / 5)
})

test_that("the keywords settle in papers built so, and the two indicators say it", {
  trends <- get_results(quiet(field_trends(trend_papers())), "status")
  expect_identical(trends$trend[trends$indicator == "keyword_stability"], "rising")
  expect_identical(trends$trend[trends$indicator == "new_keywords"], "falling")
  years <- get_results(quiet(field_trends(trend_papers())), "years")
  stability <- subset(years, indicator == "keyword_stability")
  expect_true(is.na(stability$value[1L]))
  expect_true(all(stability$value[-1L] > 0 & stability$value[-1L] < 1))
})

test_that("open access is read as the databases write it", {
  expect_identical(.ft_open(c("All Open Access; Gold Open Access", "gold", "closed", "Closed", "FALSE", "", NA)),
                   c(TRUE, TRUE, FALSE, FALSE, FALSE, NA, NA))
})

test_that("years with few papers can be left out, and the user is told", {
  papers <- rbind(trend_papers(), data.frame(id = "P0", year = 2010, authors = "Z1", country = "Finland", references = NA,
                                             keywords = NA, open_access = NA, funding_details = NA))
  expect_message(found <- field_trends(papers, min_papers = 5, references = FALSE), "2010 with fewer than 5 papers is left out")
  expect_identical(min(get_results(found, "years")$year), 2011)
})

test_that("field_trends() refuses what it cannot test", {
  papers <- trend_papers()
  expect_error(field_trends(subset(papers, select = -year)), class = "scientometrics_bad_input")
  expect_error(field_trends(subset(papers, year <= 2013)), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, span = c(2011, 2013)), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, conf_level = 1), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, adjust = "mine"), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, references = NA), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, min_papers = 0), class = "scientometrics_bad_input")
  expect_error(field_trends("papers"), class = "scientometrics_bad_input")
})

test_that("a series too short to test has no trend, and three values no p-value", {
  short <- .ft_trend(2011:2013, c(1, 2, 3), 0.95)
  expect_identical(short$years, 3L)
  expect_true(is.na(short$p_value))
  # A year without a value is left out, and the correction for autocorrelation with it.
  gapped <- .ft_trend(2011:2016, c(1, 2, NA, 4, 5, 7), 0.95)
  expect_identical(gapped$years, 5L)
  expect_true(is.na(gapped$serial_p))
  # Slopes of the ten pairs of (2011,1) (2012,2) (2014,4) (2015,5) (2016,7): six are 1, then 1.2, 1.25, 1.5, 2.
  expect_equal(gapped$slope, 1)
})

test_that("the result prints in words, in a document and as a figure", {
  skip_on_cran()
  found <- quiet(field_trends(trend_papers()))
  shown <- capture.output(print(found))
  expect_match(shown[1L], "^Field status, 2011 to 2022: 21 indicators over 12 years")
  expect_true(any(grepl("Authors per paper (collaborative index)", shown, fixed = TRUE)))
  expect_true(any(grepl("Every number: get_results(x, \"status\");", shown, fixed = TRUE)))
  expect_false(any(grepl("x$", shown, fixed = TRUE)))
  lines <- .ft_lines(found)
  # A share is written with the counts it is made of; the labels say "percent" in words.
  years <- found$years
  expect_true(all(c("count", "out_of", "counted") %in% names(years)))
  expect_false(any(c("part", "whole") %in% names(years)))
  expect_false(any(grepl("%", years$label, fixed = TRUE)))
  open <- subset(years, indicator == "open_access" & year == 2022)
  expect_identical(open$counted, "open-access papers, of the papers")
  expect_equal(open$value, 100 * open$count / open$out_of)
  written <- lines[["2022"]][lines$indicator == "Open-access papers, percent"]
  expect_identical(written, sprintf("%s of %s (%.1f%%)", format(open$count), format(open$out_of), open$value))
  expect_true(all(is.na(years$counted) == is.na(years$count)))
  expect_identical(nrow(lines), 21L)
  expect_named(lines, c("section", "indicator", "2011", "2022", "change a year (95% interval)", "p", "trend"))
  skip_if_not_installed("knitr")
  expect_true(any(grepl("<table", knitr::knit_print(found), fixed = TRUE)))
  figure <- plot(found)
  expect_s3_class(figure, "ggplot")
  expect_identical(length(unique(ggplot2::ggplot_build(figure)$layout$layout$PANEL)), 21L)
  # A panel is named by its indicator alone: the figure makes no call on the trend.
  expect_identical(levels(figure$data$panel), unique(found$years$label))
  expect_false(any(grepl("rising|falling|no trend", levels(figure$data$panel))))
  # `measure` chooses the panels by indicator or by section, in any case.
  panels <- \(drawn) length(unique(ggplot2::ggplot_build(drawn)$layout$layout$PANEL))
  expect_identical(panels(plot(found, measure = "papers")), 1L)
  expect_identical(panels(plot(found, measure = c("papers", "price_index"))), 2L)
  expect_identical(panels(plot(found, measure = "collaboration")), sum(found$status$section == "Collaboration"))
  expect_identical(levels(plot(found, measure = "Community")$data$panel),
                   unique(found$years$label[found$years$section == "Community"]))
  expect_error(plot(found, measure = "nothing"), class = "scientometrics_bad_input")
  expect_error(plot(found, measure = 3), class = "scientometrics_bad_input")
  expect_error(plot(found, type = "lines", measure = "papers"), class = "scientometrics_bad_input")
  # combined = FALSE: one figure per indicator, including within a selected section.
  apart <- plot(found, combined = FALSE)
  expect_s3_class(apart, "scientometrics_figures")
  expect_identical(names(apart), found$status$indicator)
  expect_true(all(vapply(apart, panels, integer(1)) == 1L))
  selected <- plot(found, measure = c("papers", "Community"), combined = FALSE)
  expect_identical(names(selected), c("papers", found$status$indicator[found$status$section == "Community"]))
  expect_s3_class(plot(found, measure = "papers", combined = FALSE), "ggplot")
  expect_error(plot(found, combined = NA), class = "scientometrics_bad_input")
  expect_error(plot(found, type = "lines", combined = FALSE), class = "scientometrics_bad_input")
  # A figure of one panel is the same with `combined = FALSE`: there is nothing to give apart.
  expect_s3_class(plot(field_growth(data.frame(year = rep(2010:2019, 3))), combined = FALSE), "ggplot")
  shown_file <- tempfile(fileext = ".pdf")
  grDevices::pdf(shown_file)
  expect_identical(withVisible(print(apart))$visible, FALSE)
  grDevices::dev.off()
})

# ---- added: hand counts on a small corpus, an error path and an invariant ------------

test_that("field_trends() on nine papers: every value counted by hand", {
  papers <- data.frame(
    year = c(2018, 2018, 2019, 2019, 2020, 2020, 2021, 2021, 2021),
    authors = c("A", "A;B", "C", "A;C;D", "B;E", "F;G", "A;H", "I", "E;J;K")
  )
  found <- quiet(field_trends(papers))
  years <- get_results(found, "years")
  of <- \(name) subset(years, indicator == name)$value
  expect_equal(of("papers"), c(2, 2, 2, 3))
  # Two authors or more: 1 of 2, 1 of 2, 2 of 2, 2 of 3.
  expect_equal(of("degree_of_collaboration"), c(50, 50, 100, 200 / 3))
  expect_equal(subset(years, indicator == "degree_of_collaboration")$count, c(1, 1, 2, 2))
  expect_equal(of("collaborative_index"), c(3 / 2, 2, 2, 2))
  expect_equal(of("collaborative_coefficient"), c(1 / 4, 1 / 3, 1 / 2, (1 / 2 + 0 + 2 / 3) / 3))
  # New authors: none can be told in 2018; C and D of C, A, D; E, F, G of B, E, F, G; H, I, J, K of six.
  expect_equal(of("first_time_authors"), c(NA, 200 / 3, 75, 200 / 3))
  status <- get_results(found, "status")
  papers_row <- subset(status, indicator == "papers")
  # 2, 2, 2, 3: S = 3, three tied values, variance (4 * 3 * 13 - 3 * 2 * 11) / 18 = 5, z = (3 - 1) / sqrt(5).
  expect_equal(papers_row$p_value, 2 * stats::pnorm(-2 / sqrt(5)))
  expect_equal(papers_row$tau, 3 / sqrt(3 * 6))
  expect_false(papers_row$exact)
  # 0.25, 1/3, 0.5, 0.39: five pairs rise and one falls, S = 4, exact: 8 of the 24 orders are as far.
  coefficient <- subset(status, indicator == "collaborative_coefficient")
  expect_true(coefficient$exact)
  expect_equal(coefficient$p_value, 8 / 24)
  # Three values of first-time authors: no test.
  expect_true(is.na(subset(status, indicator == "first_time_authors")$trend))
})

test_that("Sen's interval by the ranks of the slopes, and Hamed and Rao's ratio, by hand", {
  # The 15 slopes of 1, 3, 2, 5, 4, 6, sorted: -1, -1, 1/3, 1/2, 1/2, 3/4, 3/4, 1, 1, 1, 4/3, 4/3, 2, 2, 3.
  value <- c(1, 3, 2, 5, 4, 6)
  tested <- .ft_mann_kendall(1:6, value)
  expect_identical(tested$s, 11)
  sen <- .ft_sen_slope(1:6, value, tested$variance, 0.95)
  # reach = 1.96 * sqrt(6 * 5 * 17 / 18); ranks round((15 - reach) / 2) = 2 and round((15 + reach) / 2 + 1) = 14.
  expect_equal(c(sen$slope, sen$low, sen$high, sen$intercept), c(1, -1, 2, 0))
  # 4, 5, 6, 4, 5, 6, 10, 11, 12, 10 less the slope 1 leaves 3, 3, 3, 0, 0, 0, 3, 3, 3, 0: ranks 7.5 and 2.5.
  # Only the autocorrelation at lag 3, -42 / 60 = -0.7, passes 1.96 / sqrt(10); n / n* = 1 + 2 / 720 * 210 * -0.7.
  value <- c(4, 5, 6, 4, 5, 6, 10, 11, 12, 10)
  tested <- .ft_mann_kendall(1:10, value)
  expect_equal(tested$variance, 121)
  sen <- .ft_sen_slope(1:10, value, tested$variance, 0.95)
  serial <- .ft_hamed_rao(value, tested$s, tested$variance, sen$slope, 0.95)
  expect_equal(serial$ratio, 1 - 294 / 720)
  expect_equal(serial$p_value, 2 * stats::pnorm(-(tested$s - 1) / sqrt(121 * (1 - 294 / 720))))
})

test_that("field_trends() refuses a bad `recent`, `sep` or `sample_papers` by class", {
  papers <- trend_papers()
  expect_error(field_trends(papers, recent = -1), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, recent = 2.5), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, sep = c(";", ",")), class = "scientometrics_bad_input")
  expect_error(field_trends(papers, sample_papers = 1.5), class = "scientometrics_bad_input")
  expect_error(field_trends(papers[0, ]), class = "scientometrics_bad_input")
})

test_that("shifting every year by the same number changes no test of a trend", {
  # The references are left out: their ages are read from the years written in them.
  papers <- subset(trend_papers(), select = -references)
  later <- transform(papers, year = year + 100)
  straight <- quiet(field_trends(papers))
  moved <- quiet(field_trends(later))
  tested <- c("indicator", "years", "first", "last", "slope", "slope_low", "slope_high", "tau", "p_value",
              "serial_p", "trend")
  expect_equal(get_results(moved, "status")[tested], get_results(straight, "status")[tested])
  expect_equal(get_results(moved, "status")$first_year, get_results(straight, "status")$first_year + 100)
  shares <- c("indicator", "odds_ratio", "chi_squared", "p_value")
  expect_equal(get_results(moved, "shares")[shares], get_results(straight, "shares")[shares])
})

test_that("every section has a one-word name, written in lowercase in `measure`", {
  every <- c(.ft_indicators$section, .ks_indicators$section, .as_indicators$section)
  expect_false(any(grepl("[^A-Za-z]", every)))
  indicators <- c("papers", "price_index", "reference_age")
  sections <- c("Output", "References", "References")
  expect_identical(.ft_measured("references", indicators, sections), c(FALSE, TRUE, TRUE))
  expect_identical(.ft_measured("References", indicators, sections), c(FALSE, TRUE, TRUE))
  expect_identical(.ft_measured(c("papers", "references"), indicators, sections), c(TRUE, TRUE, TRUE))
  expect_error(.ft_measured("reference", indicators, sections), class = "scientometrics_bad_input")
})

test_that("get_results(measure = ) gives the rows of the indicators or sections named", {
  set.seed(4)
  people <- sprintf("Author %02d, A.", 1:40)
  papers <- data.frame(year = rep(2010:2021, each = 10),
                       authors = vapply(seq_len(120), \(i) paste(sample(people, sample(1:4, 1)), collapse = "; "),
                                        character(1)))
  status <- suppressMessages(authorship_trends(papers, period = 3))
  every <- get_results(status, "status")
  teams <- get_results(status, "status", measure = "teams")
  expect_identical(teams$indicator, every$indicator[every$section == "Teams"])
  expect_identical(get_results(status, "status", measure = c("authors", "teams"))$indicator,
                   every$indicator[every$indicator == "authors" | every$section == "Teams"])
  # The yearly table and the table of shares are read by the same names.
  expect_identical(unique(get_results(status, "years", measure = "teams")$indicator), teams$indicator)
  expect_identical(get_results(status, "shares", measure = "teams")$indicator, "multi_authored")
  expect_error(get_results(status, "status", measure = "nothing"), class = "scientometrics_bad_input")
  expect_error(get_results(status, "authors", measure = "teams"), class = "scientometrics_bad_input")
  expect_identical(get_results(status, measure = "teams")$indicator, teams$indicator)
})

test_that("a trend whose correction could not be computed is not said to fail it", {
  # 2014 has no paper: the years are not consecutive, and Hamed and Rao's correction is not computed.
  papers <- data.frame(PY = rep(c(2010:2013, 2015:2020), times = c(2, 3, 5, 6, 9, 11, 14, 17, 21, 26)),
                       AU = "KIM J", stringsAsFactors = FALSE)
  status <- suppressMessages(field_trends(papers, references = FALSE))
  output <- subset(get_results(status, "status"), indicator == "papers")
  expect_identical(output$trend, "rising")
  expect_true(is.na(output$serial_p))
  # Not FALSE: the correction did not refute the trend, it was not made.
  expect_true(is.na(output$holds))
  shown <- utils::capture.output(print(status))
  expect_false(any(grepl("not after the correction", shown, fixed = TRUE)))
  expect_true(any(grepl("was not computed", shown, fixed = TRUE)))
  # With every year present the correction is made and the note is not printed.
  whole <- suppressMessages(field_trends(papers, references = FALSE, span = c(2015, 2020)))
  expect_false(any(grepl("was not computed", utils::capture.output(print(whole)), fixed = TRUE)))
})

test_that("what print() says beside a status table is said in a document too", {
  skip_if_not_installed("knitr")
  # 2014 has no paper: Hamed and Rao's correction is not computed.
  papers <- data.frame(PY = rep(c(2010:2013, 2015:2020), times = c(2, 3, 5, 6, 9, 11, 14, 17, 21, 26)),
                       AU = "KIM J", stringsAsFactors = FALSE)
  status <- suppressMessages(field_trends(papers, references = FALSE))
  expect_true(is.na(subset(get_results(status, "status"), indicator == "papers")$serial_p))
  notes <- .bb_notes(status)
  expect_match(notes$below, "The correction for serial dependence (Hamed and Rao) was not computed", fixed = TRUE)
  expect_match(notes$above[1L], "Mann-Kendall test of each yearly series", fixed = TRUE)
  printed <- paste(utils::capture.output(print(status)), collapse = "\n")
  knitted <- paste(unlist(knitr::knit_print(status)), collapse = "\n")
  plain <- \(html) gsub("</?code>", "`", html)
  # Every line of the notes is in both, whole.
  expect_true(all(vapply(c(notes$above, notes$below), grepl, logical(1), x = printed, fixed = TRUE)))
  expect_true(all(vapply(c(notes$above, notes$below), grepl, logical(1), x = plain(knitted), fixed = TRUE)))
  # In the document the title comes first, then how the trends are tested, the table, and what was not computed.
  places <- vapply(c("<strong>", "Mann-Kendall", "<table", "was not computed"), \(mark) regexpr(mark, knitted, fixed = TRUE)[1L],
                   numeric(1))
  expect_true(all(places > 0))
  expect_false(is.unsorted(places))
  # With every year present the correction is made: neither says it was not.
  whole <- suppressMessages(field_trends(papers, references = FALSE, span = c(2015, 2020)))
  expect_identical(.bb_notes(whole)$below, character())
  expect_false(grepl("was not computed", paste(unlist(knitr::knit_print(whole)), collapse = ""), fixed = TRUE))
  expect_false(any(grepl("was not computed", utils::capture.output(print(whole)), fixed = TRUE)))
  # The same for the status of the authors and of the keywords: one place gives the notes of every kind.
  words <- data.frame(PY = papers$PY, DE = rep(c("a; b", "b; c", "c; d"), length.out = nrow(papers)), AU = "KIM J; LEE A")
  kinds <- list(suppressWarnings(suppressMessages(vocabulary_trends(words))), suppressWarnings(suppressMessages(authorship_trends(words))))
  invisible(lapply(kinds, \(result) {
    said <- .bb_notes(result)
    shown <- plain(paste(unlist(knitr::knit_print(result)), collapse = "\n"))
    on_screen <- paste(utils::capture.output(print(result)), collapse = "\n")
    expect_gt(length(said$above), 0L)
    expect_true(all(vapply(c(said$above, said$below), grepl, logical(1), x = shown, fixed = TRUE)))
    expect_true(all(vapply(c(said$above, said$below), grepl, logical(1), x = on_screen, fixed = TRUE)))
  }))
  # A result with nothing to say says nothing.
  expect_identical(.bb_notes(field_production(papers)), list(above = character(), below = character()))
})

test_that("Wilson's interval is exactly 0 at none of the papers and exactly 1 at all of them", {
  ends <- .ft_wilson(c(0, 7, 20), c(20, 20, 20), 0.95)
  expect_identical(ends$low[1L], 0)
  expect_identical(ends$high[3L], 1)
  # Between the ends the bounds are those of prop.test() without continuity correction.
  expect_equal(c(ends$low[2L], ends$high[2L]),
               as.numeric(stats::prop.test(7, 20, correct = FALSE)$conf.int), tolerance = 1e-12)
})
