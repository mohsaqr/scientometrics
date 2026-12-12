# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# The functions do what their help pages state.

test_that("authorship_order() and authorship_trends() sort a letter with an accent beside the plain one", {
  papers <- data.frame(AU = c("Émond, B; Zeta, A", "Zeta, A; Émond, B", "Šimko, A; Tamm, B",
                              "Tamm, B; Šimko, A"), PY = 2018:2021)
  found <- suppressMessages(authorship_order(papers))
  table <- as.data.frame(found)
  expect_identical(table$alphabetical[table$papers == 4][1], 2L)
  # The same names without accents give the same answer.
  plain <- transform(papers, AU = c("Emond, B; Zeta, A", "Zeta, A; Emond, B", "Simko, A; Tamm, B", "Tamm, B; Simko, A"))
  expect_equal(table, as.data.frame(suppressMessages(authorship_order(plain))))
  expect_identical(.as_alphabetical(.ay_long(.bb_check(papers), ";", "test"))$ordered, c(TRUE, FALSE, TRUE, FALSE))
})

test_that("the shares of a gender without authors are NA, not NaN", {
  papers <- data.frame(AU = c("Kim, A; Lee, B", "Cho, C", "Cho, C", "Kim, A; Lee, B"), PY = 2018:2021,
                       gender = c("male;male", "female", "female", "male;male"))
  positions <- suppressMessages(author_positions(papers, gender = "compared"))
  women <- get_results(positions, "gender")
  expect_false(any(vapply(women, \(column) any(is.nan(column)), logical(1))))
  expect_true(is.na(women$percent_first[women$gender == "female"]))
  turnover <- as.data.frame(suppressMessages(authorship_turnover(papers, gender = "male")))
  expect_false(any(vapply(turnover, \(column) any(is.nan(column)), logical(1))))
})

test_that("gender_descriptives(seed = NULL) draws new samples at each call, and a seed leaves the session alone", {
  set.seed(1)
  papers <- data.frame(AU = sprintf("A%d; B%d; C%d", 1:40, 1:40, 1:40), PY = 2020, TC = rpois(40, 20),
                       gender = rep(c("male;female;male", "female;male;female"), 20))
  again <- \() get_results(suppressMessages(gender_descriptives(papers, bootstrap = 50, seed = NULL)), "led")
  expect_false(isTRUE(all.equal(again(), again())))
  before <- .Random.seed
  suppressMessages(gender_descriptives(papers, bootstrap = 50, seed = 3))
  expect_identical(.Random.seed, before)
})

test_that("field_growth() leaves a dropped year out of the fit and out of the year-to-year changes", {
  papers <- data.frame(PY = rep(2010:2019, each = 20))
  grown <- suppressMessages(field_growth(papers, drop = 2014))
  expect_false(2014 %in% get_results(grown, "fitted")$year)
  value <- \(x, of) { table <- as.data.frame(x); table$value[table$measure == of] }
  # The same papers every year: no growth, whichever year is dropped.
  expect_equal(value(grown, "growth_percent_per_year"), 0, tolerance = 1e-8)
  expect_equal(value(grown, "average_growth_percent"), 0)
  expect_equal(value(grown, "years"), 9)
  # 2013 to 2015 is not a change from one year to the next.
  expect_match(as.data.frame(grown)$note[6], "mean of 7 year-to-year changes")
  # A year without papers is still a year of 0.
  expect_true(2014 %in% get_results(field_growth(subset(papers, PY != 2014)), "fitted")$year)
})

test_that("a stored analysis is cut to `n`, and refuses another counting", {
  papers <- data.frame(AU = sprintf("KIM %s; LEE %s", LETTERS[1:8], LETTERS[1:8]), PY = rep(2018:2021, 2), TC = 8:1,
                       SO = rep(c("A", "B"), 4), SR = sprintf("P%d", 1:8), AU_CO = rep(c("KOREA;CHINA", "NORWAY;NORWAY"), 4),
                       AU1_CO = rep(c("KOREA", "NORWAY"), 4))
  stored <- suppressMessages(suppressWarnings(data_descriptives(papers, seed = 1)))
  expect_identical(nrow(as.data.frame(citation_ranking(stored, n = 3))), 3L)
  expect_identical(nrow(as.data.frame(citation_ranking(stored))), 8L)
  expect_identical(nrow(as.data.frame(country_collaboration(stored, n = 1))), 1L)
  expect_identical(nrow(as.data.frame(author_hindex(stored, n = 2))), 2L)
  expect_error(country_descriptives(stored, counting = "fractional"), class = "scientometrics_bad_input")
})

test_that("an empty name is no source, and a year without citations has no normalised citations", {
  papers <- data.frame(SO = c("A", "A", "B", "", NA), PY = 2020, TC = 0, SR = sprintf("P%d", 1:5))
  expect_identical(sort(get_results(source_bradford(papers), "sources")$source), c("A", "B"))
  normalised <- as.data.frame(citation_ranking(papers, current_year = 2024))$normalized_citations
  expect_true(all(is.na(normalised)) && !any(is.nan(normalised)))
})
