# vocabulary_trends(): the indicators of the keyword literature, by year and by keyword.
# Definitions and sources: research_notes/Keyword indicators/.

quiet <- function(expr) suppressMessages(expr)

# Papers of 2010 to 2021. A core of keywords every year, "rise" used by more papers each year,
# and words of the year alone.
status_papers <- function() {
  set.seed(5)
  years <- rep(2010:2021, each = 16)
  step <- years - 2009
  place <- rep(1:16, times = 12)
  keywords <- vapply(seq_along(years), \(i) {
    paste(c(sample(sprintf("core %d", 1:12), 3), if (place[i] <= step[i]) "Rise",
            sprintf("y%d w%d", years[i], sample(8, 1))), collapse = "; ")
  }, character(1))
  authors <- vapply(seq_along(years), \(i) paste(sprintf("A%d", sample(60, 2)), collapse = "; "), character(1))
  data.frame(id = sprintf("P%03d", seq_along(years)), year = years, keywords = keywords, authors = authors,
             stringsAsFactors = FALSE)
}

# ---- the measures, by hand -----------------------------------------------------------

test_that("the spread of the keywords of a year: by hand", {
  # Three keywords used by 3, 2 and 1 papers.
  spread <- .ks_spread(c(a = 3, b = 2, c = 1))
  share <- c(3, 2, 1) / 6
  entropy <- -sum(share * log(share))
  expect_equal(spread[["type_token_ratio"]], 3 / 6)
  expect_equal(spread[["single_use"]], 1)
  # Gini (Leydesdorff & Rafols, 2011, eq. 3), ascending 1, 2, 3: (-2*1 + 0*2 + 2*3) / (3 * 6).
  expect_equal(spread[["gini"]], 4 / 18)
  expect_equal(spread[["repeat_rate"]], 14 / 36)
  expect_equal(spread[["consensus"]], 1 - entropy / log(3))
  expect_equal(spread[["hill_1"]], exp(entropy))
  expect_equal(spread[["hill_2"]], 36 / 14)
  # Zipf: the slope of log use on log rank, by least squares.
  fit <- stats::lm(log(c(3, 2, 1)) ~ log(1:3))
  expect_equal(spread[["zipf_exponent"]], -unname(stats::coef(fit)[2L]))
  # Equal use: no inequality, no consensus, as many effective keywords as keywords, a flat Zipf line.
  even <- .ks_spread(c(a = 2, b = 2, c = 2, d = 2))
  expect_equal(unname(even[c("gini", "consensus", "hill_1", "hill_2", "zipf_exponent")]), c(0, 0, 4, 4, 0))
  # The order of the keywords does not matter; no keyword, no measure.
  expect_equal(.ks_spread(c(c = 1, a = 3, b = 2)), spread)
  expect_true(all(is.na(.ks_spread(numeric(0)))))
})

test_that("a year against the year before: by hand", {
  now <- c(a = 2, b = 1, c = 1)
  before <- c(b = 1, c = 3, d = 1)
  against <- .ks_against(now, before, top = 2)
  # b and c are shared: 2 of the 4 keywords of either year (Cobo et al., 2011).
  expect_equal(against[["shared"]], 2)
  expect_equal(against[["stability"]], 2 / 4)
  # Evans et al. (2016): the cosine of two sets is shared / sqrt(3 * 3).
  expect_equal(against[["rapid_discovery"]], 1 - 2 / 3)
  # Frequencies: (1*1 + 1*3) / sqrt((4 + 1 + 1) * (1 + 9 + 1)).
  expect_equal(against[["core_stability"]], 4 / sqrt(6 * 11))
  # Jensen-Shannon, base 2, over a, b, c, d.
  p <- c(2, 1, 1, 0) / 4
  q <- c(0, 1, 3, 1) / 5
  m <- (p + q) / 2
  kl <- \(d) sum(ifelse(d > 0, d * log2(d / m), 0))
  expect_equal(against[["divergence"]], (kl(p) + kl(q)) / 2)
  # The two most used, ties by the alphabet: a, b now; c, b before: one of two replaced.
  expect_equal(against[["top_turnover"]], 50)
  # The same year twice: all shared, nothing discovered, no divergence. Nothing in common: the opposite.
  same <- .ks_against(now, now, top = 2)
  expect_equal(unname(same[c("stability", "rapid_discovery", "core_stability", "divergence", "top_turnover")]), c(1, 0, 1, 0, 0))
  apart <- .ks_against(c(a = 1, b = 1), c(c = 1, d = 1), top = 2)
  expect_equal(unname(apart[c("stability", "rapid_discovery", "core_stability", "divergence", "top_turnover")]), c(0, 1, 0, 1, 100))
  # Symmetric, except for nothing; a list longer than the keywords has no turnover; no year before, no value.
  expect_equal(.ks_against(before, now, top = 2)[["divergence"]], against[["divergence"]])
  expect_true(is.na(.ks_against(now, before, top = 5)[["top_turnover"]]))
  expect_true(all(is.na(.ks_against(now, numeric(0), top = 2))))
})

test_that("the pairs of keywords and their network: by hand", {
  # Paper 1: a, b, c (three pairs). Paper 2: a, b (one pair, again). Paper 3: d alone.
  used <- data.frame(paper = c(1, 1, 1, 2, 2, 3), year = 2020, key = c("a", "b", "c", "a", "b", "d"),
                     stringsAsFactors = FALSE)
  pairs <- .ks_pairs(used)
  expect_identical(nrow(pairs), 4L)
  expect_identical(length(unique(pairs$code)), 3L)
  skip_if_not_installed("igraph")
  network <- .ks_network(pairs$code, pairs$base[1L], keywords = 4)
  # A triangle and a keyword alone: 3 links, 6/4 links per keyword, 3 of the 6 possible links.
  expect_equal(unname(network), c(3, 6 / 4, 3 / 6, 1, 75))
  expect_true(is.na(.ks_network(numeric(0), 10, keywords = 3)[["clustering"]]))
})

test_that("the emergence score of Porter et al. (2019): by hand", {
  # One keyword in ten years of 100 papers each: none in the three base years, then 1, 1, 2, 2, 3, 4, 5.
  r <- matrix(c(0, 0, 0, 1, 1, 2, 2, 3, 4, 5), nrow = 1)
  scored <- .ks_escore(r, rep(100, 10))
  # Active trend (3 + 4 + 5) / 30 - (1 + 1 + 2) / 30; recent trend 10 * ((4 + 5) / 20 - (2 + 3) / 20);
  # slope 10 * (5 / 10 - 2 / 10) / 3.
  expect_equal(scored$escore, 2 * (8 / 30) + 2 + 1)
  expect_true(scored$candidate)
  # Used as much every year: a candidate by the published rule (seven active years against three base years
  # are more than 2 to 1), with a score of nothing.
  flat <- .ks_escore(matrix(rep(3, 10), nrow = 1), rep(100, 10))
  expect_true(flat$candidate)
  expect_equal(flat$escore, 0)
  # Half as often in the active years as the rule asks: no candidate.
  expect_false(.ks_escore(matrix(c(7, 7, 7, rep(5, 7)), nrow = 1), rep(100, 10))$candidate)
  # In 15% of the base papers: no candidate. Two papers: no candidate.
  expect_false(.ks_escore(matrix(c(20, 20, 20, rep(40, 7)), nrow = 1), rep(100, 10))$candidate)
  expect_false(.ks_escore(matrix(c(rep(0, 8), 1, 1), nrow = 1), rep(100, 10))$candidate)
  # Twice the papers and twice the uses: the score grows by sqrt(2) (the roots of the totals).
  expect_equal(.ks_escore(2 * r, rep(200, 10))$escore, sqrt(2) * scored$escore)
})

test_that("a keyword of one group of authors has no community", {
  authors <- list(c("A", "B"), c("A", "B"), c("A", "C"))
  expect_false(.ks_community(authors, c(1, 2)))
  expect_true(.ks_community(authors, c(1, 3)))
})

test_that("the survival of the keywords: by hand", {
  # Data 2010 to 2014. "old" is there from the first year: not followed. k1 2011 only, k2 2011 to 2012,
  # k3 2012 to 2014 (still in use), k4 2014 only (still in use).
  used <- data.frame(paper = 1:9, year = c(2010, 2014, 2011, 2011, 2012, 2012, 2013, 2014, 2014),
                     key = c("old", "old", "k1", "k2", "k2", "k3", "k3", "k3", "k4"), stringsAsFactors = FALSE)
  survival <- .ks_survival(used, upto = 3, conf_level = 0.95)
  # After 1 year: 4 at risk, k1 leaves. After 2: k2, k3 at risk (k4 no longer followed), k2 leaves. After 3: k3.
  expect_equal(survival$keywords_at_risk, c(4, 2, 1))
  expect_equal(survival$left, c(1, 1, 0))
  expect_equal(survival$percent_in_use, 100 * c(3 / 4, 3 / 8, 3 / 8))
  expect_null(.ks_survival(subset(used, year == 2010), upto = 3, conf_level = 0.95))
})

# ---- the verb -------------------------------------------------------------------------

test_that("vocabulary_trends() gives the field by year, the keywords one by one and their survival", {
  status <- quiet(vocabulary_trends(status_papers(), n = 8, leading = 3))
  expect_s3_class(status, "scientometrics_result")
  expect_named(status, c("status", "years", "shares", "keywords", "survival"))
  field <- get_results(status, "status")
  expected <- c("keywords", "keywords_per_paper", "papers_with_keywords", "type_token_ratio", "rarefied_keywords",
                "single_use_keywords", "zipf_exponent", "top_turnover", "gini", "repeat_rate", "consensus",
                "keyword_diversity", "keyword_diversity_2", "new_keywords", "keywords_not_used_the_year_before",
                "keyword_stability", "rapid_discovery", "core_stability", "divergence", "pairs", "pairs_per_keyword",
                "density")
  expect_identical(utils::head(field$indicator, length(expected)), expected)
  expect_false(any(is.na(field$source) | !nzchar(field$source)))
  expect_true(all(field$trend %in% c("rising", "falling", "no trend shown")))
  years <- get_results(status, "years")
  expect_identical(anyDuplicated(years[c("indicator", "year")]), 0L)
  of <- \(name) years$value[years$indicator == name]
  # Nothing comes before the first year of the data.
  expect_true(is.na(of("new_keywords")[1L]))
  expect_true(is.na(of("keyword_stability")[1L]))
  expect_true(all(of("consensus") >= 0 & of("consensus") <= 1))
  expect_true(all(of("keyword_diversity_2") <= of("keyword_diversity") + 1e-9))
  expect_true(all(of("keyword_diversity") <= of("keywords") + 1e-9))
  expect_true(all(of("rapid_discovery")[-1L] >= 0 & of("rapid_discovery")[-1L] <= 1))
  # Every paper has keywords.
  expect_equal(of("papers_with_keywords"), rep(100, 12))
  keywords <- get_results(status, "keywords")
  expect_identical(nrow(keywords), 8L)
  rise <- subset(keywords, keyword == "Rise")
  # Used by 1, 2, ... 12 of the 16 papers of a year: 6.25 points a year, in every pair of years.
  expect_equal(rise$slope, 100 / 16)
  expect_identical(rise$trend, "rising")
  expect_equal(c(rise$first_used, rise$first_percent, rise$last_percent), c(2010, 100 / 16, 1200 / 16))
  expect_identical(keywords$keyword[1L], "Rise")
  # It scores above the threshold, and is no emergent keyword: the base years 2012 to 2014 already use it in
  # 12 of 48 papers, more than the 15% the rule allows.
  expect_true(rise$emergence_score > 1.77)
  expect_false(rise$emergent)
  survival <- get_results(status, "survival")
  # By hand: 75 keywords enter after the first year; 69 are not used again, and the 6 others enter in the last
  # year, still in use. Nobody is followed past one year, so the curve ends there: 6 of 75 in use, 8%.
  expect_identical(survival$years, 1L)
  expect_identical(c(survival$keywords_at_risk, survival$left), c(75, 69))
  expect_equal(survival$percent_in_use, 8)
})

test_that("vocabulary_trends() agrees with field_trends() and .trends() where they measure the same", {
  papers <- status_papers()
  years <- get_results(quiet(vocabulary_trends(papers, n = 8)), "years")
  theirs <- get_results(quiet(field_trends(papers)), "years")
  same <- \(name) expect_equal(years$value[years$indicator == name], theirs$value[theirs$indicator == name])
  same("keywords")
  same("keywords_per_paper")
  same("rarefied_keywords")
  same("keyword_diversity")
  same("keyword_diversity_2")
  same("keyword_stability")
  expect_equal(years$value[years$indicator == "keywords_not_used_the_year_before"],
               theirs$value[theirs$indicator == "new_keywords"])
  expect_equal(years$value[years$indicator == "consensus"], 1 - theirs$value[theirs$indicator == "keyword_evenness"])
  keywords <- get_results(quiet(vocabulary_trends(papers, n = 8)), "keywords")
  tests <- get_results(.trends(papers, "keywords", n = 8), "tests")
  expect_equal(keywords$slope[match(tolower(tests$name), tolower(keywords$keyword))], tests$slope)
  expect_equal(keywords$p_value[match(tolower(tests$name), tolower(keywords$keyword))], tests$p_value)
})

test_that("vocabulary_trends() does not depend on the order of the papers, capitals or spaces", {
  papers <- status_papers()
  straight <- quiet(vocabulary_trends(papers, n = 8))
  set.seed(3)
  turned <- quiet(vocabulary_trends(papers[sample(nrow(papers)), ], n = 8))
  expect_equal(get_results(turned, "status"), get_results(straight, "status"))
  expect_equal(get_results(turned, "survival"), get_results(straight, "survival"))
  loud <- quiet(vocabulary_trends(transform(papers, keywords = gsub(";", " ;  ", toupper(keywords), fixed = TRUE)), n = 8))
  expect_equal(get_results(loud, "years")$value, get_results(straight, "years")$value)
})

test_that("a span is the papers of its years, for the history of the keywords too", {
  papers <- status_papers()
  whole <- get_results(quiet(vocabulary_trends(papers, n = 8)), "years")
  later <- get_results(quiet(vocabulary_trends(papers, n = 8, span = c(2014, 2021), sample_papers = 16)), "years")
  years_of <- .bb_number(.bb_internal(papers)$PY)
  cut <- get_results(quiet(vocabulary_trends(papers[years_of >= 2014 & years_of <= 2021, ], n = 8, sample_papers = 16)), "years")
  expect_equal(later, cut)
  # Fewer than ten years: no emergence score.
  expect_true(all(is.na(get_results(quiet(vocabulary_trends(papers, n = 8, span = c(2014, 2021))), "keywords")$emergent)))
})

test_that("vocabulary_trends() refuses what it cannot do", {
  papers <- status_papers()
  expect_error(vocabulary_trends(subset(papers, select = -keywords)), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(subset(papers, select = -year)), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(subset(papers, year <= 2012)), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(transform(papers, keywords = NA_character_)), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, s = 1), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, gamma = -1), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, conf_level = 2), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, adjust = "mine"), class = "scientometrics_bad_input")
})

test_that("the result prints in words, in a document and as a figure", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  status <- quiet(vocabulary_trends(status_papers(), n = 8))
  shown <- capture.output(print(status))
  expect_match(shown[1L], "^Keyword status, 2010 to 2021: [0-9]+ indicators over 12 years")
  expect_true(any(grepl("Consensus (1 - entropy over its largest value)", shown, fixed = TRUE)))
  expect_true(any(grepl("get_results(x, \"keywords\"), get_results(x, \"survival\")", shown, fixed = TRUE)))
  expect_false(any(grepl("x$", shown, fixed = TRUE)))
  skip_if_not_installed("knitr")
  expect_true(any(grepl("<table", knitr::knit_print(status), fixed = TRUE)))
  expect_s3_class(plot(status), "ggplot")
  expect_false(any(grepl("%", status$years$label, fixed = TRUE)))
  expect_true(all(is.na(status$years$counted) == is.na(status$years$count)))
  expect_identical(unique(stats::na.omit(subset(status$years, indicator == "new_keywords")$counted)),
                   "keywords never used in an earlier year, of the keywords of the year")
  continuity <- plot(status, measure = "Continuity")
  expect_identical(levels(continuity$data$panel), unique(status$years$label[status$years$section == "Continuity"]))
  expect_false(any(grepl("rising|falling|no trend", levels(plot(status)$data$panel))))
})

# ---- added: the verb on eight papers by hand, an error path and an invariant ----------

test_that("vocabulary_trends() on eight papers: the values counted by hand", {
  # 2018: a b, a c. 2019: a b, b d. 2020: a d, d e. 2021: a d e, and a paper without keywords.
  papers <- data.frame(
    year = c(2018, 2018, 2019, 2019, 2020, 2020, 2021, 2021),
    keywords = c("a; b", "a; c", "a; b", "b; d", "a; d", "d; e", "a; d; e", NA)
  )
  found <- quiet(vocabulary_trends(papers, n = 5, leading = 2))
  years <- get_results(found, "years")
  of <- \(name) subset(years, indicator == name)$value
  expect_equal(of("keywords"), c(3, 3, 3, 3))
  expect_equal(of("papers_with_keywords"), c(100, 100, 100, 50))
  # 2018: a twice, b and c once; four uses of three keywords.
  share <- c(2, 1, 1) / 4
  expect_equal(of("type_token_ratio")[1], 3 / 4)
  expect_equal(of("single_use_keywords")[1], 200 / 3)
  # Gini of 1, 1, 2 in ascending order: (-2 * 1 + 0 * 1 + 2 * 2) / (3 * 4).
  expect_equal(of("gini")[1], 2 / 12)
  expect_equal(of("repeat_rate")[1], sum(share^2))
  expect_equal(of("consensus")[1], 1 + sum(share * log(share)) / log(3))
  expect_equal(of("zipf_exponent")[1], -unname(stats::coef(stats::lm(log(c(2, 1, 1)) ~ log(1:3)))[2]))
  # 2019 against 2018: a and b shared of a, b, c, d.
  expect_equal(of("keyword_stability")[2], 2 / 4)
  expect_equal(of("rapid_discovery")[2], 1 - 2 / 3)
  # Uses a 1, b 2, d 1 against a 2, b 1, c 1: (1 * 2 + 2 * 1) / (sqrt(6) * sqrt(6)).
  expect_equal(of("core_stability")[2], 4 / 6)
  now <- c(a = 0.25, b = 0.5, c = 0, d = 0.25)
  before <- c(a = 0.5, b = 0.25, c = 0.25, d = 0)
  middle <- (now + before) / 2
  part <- \(p) sum(ifelse(p > 0, p * log2(p / middle), 0))
  expect_equal(of("divergence")[2], (part(now) + part(before)) / 2)
  # The two most used: a and b in 2018 (b before c by the alphabet), b and a in 2019, d and a in 2020.
  expect_equal(of("top_turnover"), c(NA, 0, 50, 0))
  # d is new in 2019 and e in 2020; the pairs b-d (2019), a-d and d-e (2020) and a-e (2021) are new.
  expect_equal(of("new_keywords"), c(NA, 100 / 3, 100 / 3, 0))
  expect_equal(of("new_pairs"), c(NA, 50, 100, 100 / 3))
  expect_equal(of("pairs"), c(2, 2, 2, 3))
  expect_equal(of("density"), c(2 / 3, 2 / 3, 2 / 3, 1))
  keywords <- get_results(found, "keywords")
  # e: 0, 0, 1 of 2 and 1 of 1 papers with keywords; the last year against the three before.
  e <- subset(keywords, keyword == "e")
  expect_equal(e$z_score, (100 - mean(c(0, 0, 50))) / stats::sd(c(0, 0, 50)))
  expect_equal(c(e$papers, e$first_used), c(2, 2020))
  # d enters in 2019 and e in 2020; both are still used in 2021, the last year: no exit.
  survival <- get_results(found, "survival")
  expect_equal(survival$keywords_at_risk[1:3], c(2, 2, 1))
  expect_equal(survival$percent_in_use[1:3], c(100, 100, 100))
})

test_that("vocabulary_trends() refuses a bad `top`, `survival_years`, `sample_papers` or `sep` by class", {
  papers <- status_papers()
  expect_error(vocabulary_trends(papers, leading = 0), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, survival_years = 0), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, sample_papers = 0), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, min_papers = 0), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, sep = ""), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, s = Inf), class = "scientometrics_bad_input")
})

test_that("shifting every year by the same number changes no indicator and no test", {
  papers <- status_papers()
  straight <- quiet(vocabulary_trends(papers, n = 8))
  moved <- quiet(vocabulary_trends(transform(papers, year = year + 100), n = 8))
  tested <- c("indicator", "years", "first", "last", "slope", "tau", "p_value", "serial_p", "trend")
  expect_equal(get_results(moved, "status")[tested], get_results(straight, "status")[tested])
  expect_equal(get_results(moved, "years")$value, get_results(straight, "years")$value)
  expect_equal(get_results(moved, "survival"), get_results(straight, "survival"))
  shifted <- c("keyword", "papers", "slope", "p_value", "z_score", "emergence_score", "emergent")
  expect_equal(get_results(moved, "keywords")[shifted], get_results(straight, "keywords")[shifted])
})
