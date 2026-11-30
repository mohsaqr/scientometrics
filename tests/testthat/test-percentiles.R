quiet <- function(expr) suppressMessages(expr)

# Waltman and Schreiber's example: 105 papers, 90 uncited, 10 cited 10 times, 5 cited 20 times.
example <- data.frame(year = 2020, journal = rep(c("J A", "J B", "J C"), each = 35),
                      cited_by_count = c(rep(0, 90), rep(10, 10), rep(20, 5)))

test_that("the top 10% shares ties so that it holds exactly 10% of the papers", {
  papers <- quiet(citation_percentiles(example))$papers
  expect_named(papers, c("paper", "year", "journal", "citations", "set_size", "percentile", "top_10", "top_1", "class"))
  # Their worked value: each paper cited 10 times counts 0.550.
  expect_equal(unique(subset(papers, citations == 10)$top_10), (100 / 105 - 0.9) / (10 / 105))
  expect_equal(round(unique(subset(papers, citations == 10)$top_10), 3), 0.55)
  expect_equal(unique(subset(papers, citations == 20)$top_10), 1)
  expect_equal(sum(papers$top_10), 0.1 * 105)
  expect_equal(sum(papers$top_1), 0.01 * 105)
  # Percentile: the middle of the span its ties share.
  expect_equal(unique(subset(papers, citations == 0)$percentile), 100 * 45 / 105)
  expect_equal(unique(subset(papers, citations == 20)$percentile), 100 * 102.5 / 105)
})

test_that("characteristic scores are the means of the truncated samples, by hand", {
  # b1 = 200 / 105; b2 = mean of the 15 papers at or above it = 200 / 15; b3 = mean of the 5 at or above it = 20.
  sets <- quiet(citation_percentiles(example))$sets
  expect_equal(c(sets$b1, sets$b2, sets$b3), c(200 / 105, 200 / 15, 20))
  papers <- quiet(citation_percentiles(example))$papers
  expect_equal(as.character(unique(subset(papers, citations == 0)$class)), "poorly")
  expect_equal(as.character(unique(subset(papers, citations == 10)$class)), "fairly")
  expect_equal(as.character(unique(subset(papers, citations == 20)$class)), "outstandingly")
  expect_equal(c(sets$percent_poorly, sets$percent_fairly, sets$percent_remarkably, sets$percent_outstandingly),
               100 * c(90, 10, 0, 5) / 105)
})

test_that("units sum the shares of their papers", {
  units <- quiet(citation_percentiles(example))$units
  # J C holds papers 71-105: 20 uncited, 10 cited 10 times, 5 cited 20 times.
  jc <- subset(units, journal == "J C")
  expect_equal(jc$pp_top_10, 100 * (10 * 0.55 + 5) / 35, tolerance = 1e-3)
  expect_equal(jc$percent_outstandingly, 100 * 5 / 35)
  expect_equal(subset(units, journal == "J A")$pp_top_10, 0)
})

test_that("each year is its own reference set, and a set nobody cites has no classes", {
  two <- data.frame(year = c(2019, 2019, 2020, 2020), journal = "J", cited_by_count = c(5, 1, 0, 0))
  result <- quiet(citation_percentiles(two))
  expect_equal(nrow(result$sets), 2L)
  # 2019: the paper cited 5 times spans [0.5, 1] of its set, a fifth of it in the top 10%; 2020: two ties over [0, 1].
  expect_equal(result$papers$top_10, c(0.2, 0, 0.1, 0.1))
  expect_true(all(is.na(subset(result$papers, year == 2020)$class)))
})

test_that("the percentiles do not depend on the order of the papers", {
  set.seed(9)
  shuffled <- example[sample(nrow(example)), ]
  one <- quiet(citation_percentiles(example))$units
  two <- quiet(citation_percentiles(shuffled))$units
  expect_equal(one, two)
})

test_that("citation_percentiles() refuses bad arguments by class", {
  expect_error(citation_percentiles(example, by = "journal"), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(example, by = c("year", "type", "type")), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(data.frame(year = 2020, journal = "J")), class = "scientometrics_bad_input")
  expect_s3_class(plot(quiet(citation_percentiles(example))), "ggplot")
})

test_that("journals that differ only by capitals are one unit", {
  spelled <- example
  spelled$journal[1:5] <- "j a"
  units <- quiet(citation_percentiles(spelled))$units
  expect_equal(units$journal, c("J A", "J B", "J C"))
  expect_equal(units$papers, c(35, 35, 35))
})

