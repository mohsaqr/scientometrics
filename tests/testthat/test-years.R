# `drop` (years left out) wherever `span` is; `span` and `drop` on the verbs that clean the papers, on the
# subjects and on plot().

years_papers <- function() {
  data.frame(year = rep(2018:2023, each = 4), authors = rep(c("Kim J.; Lee A.", "Lee A.", "Cho M.; Kim J.", "Park S."), 6),
             keywords = rep(c("MOOC; AI", "AI", "moocs", "LMS; ai"), 6), source = rep(c("J One", "J Two"), 12),
             citations = rep(c(4, 0, 9, 1, 2, 3), 4), title = sprintf("Paper %d", 1:24), stringsAsFactors = FALSE)
}
hush <- function(code) suppressWarnings(suppressMessages(code))

test_that("years to drop are checked, and a paper without a year is of none of them", {
  papers <- years_papers()
  expect_identical(.bb_drop(papers, NULL), papers)
  expect_identical(sort(unique(.bb_drop(papers, 2023)$year)), 2018:2022)
  expect_identical(nrow(.bb_drop(papers, c(2018, 2023))), 16L)
  expect_identical(.bb_drop(papers, 1999), papers)
  undated <- transform(papers, year = replace(year, 1:2, NA))
  expect_identical(sum(is.na(.bb_drop(undated, 2019)$year)), 2L)
  expect_error(.bb_drop(papers, "2023"), class = "scientometrics_bad_input")
  expect_error(.bb_drop(papers, NA_real_), class = "scientometrics_bad_input")
  expect_error(.bb_drop(papers, 2020.5), class = "scientometrics_bad_input")
  expect_error(.bb_drop(papers, 2018:2023), class = "scientometrics_bad_input")
  expect_error(.bb_drop(papers["title"], 2020), class = "scientometrics_bad_input")
})

test_that("every verb that has `span` has `drop`, and the cleaning verbs have both", {
  exported <- getNamespaceExports("scientometrics")
  verbs <- Filter(\(name) is.function(get(name, asNamespace("scientometrics"))), exported)
  takes <- \(name, argument) argument %in% names(formals(get(name, asNamespace("scientometrics"))))
  spanned <- Filter(\(name) takes(name, "span") && identical(names(formals(get(name, asNamespace("scientometrics"))))[1L], "data"), verbs)
  expect_gt(length(spanned), 100L)
  expect_identical(Filter(\(name) !takes(name, "drop"), spanned), character())
  expect_true(all(vapply(.cleaners, \(name) takes(name, "span") && takes(name, "drop"), logical(1))))
})

test_that("an analysis with years dropped is the analysis of the papers of the other years", {
  papers <- years_papers()
  without <- papers[papers$year != 2023, ]
  expect_equal(as.data.frame(hush(keyword_descriptives(papers, drop = 2023))), as.data.frame(hush(keyword_descriptives(without))))
  expect_equal(as.data.frame(hush(field_production(papers, drop = c(2018, 2023)))),
               as.data.frame(hush(field_production(papers, span = c(2019, 2022)))))
  expect_equal(sort(unique(as.data.frame(hush(field_production(papers, span = c(2019, NA), drop = 2021)))$year)),
               c(2019, 2020, 2022, 2023))
  # Invariant: the order of the papers changes nothing.
  shuffled <- papers[c(24:13, 1:12), ]
  expect_equal(as.data.frame(hush(author_descriptives(shuffled, drop = 2020))), as.data.frame(hush(author_descriptives(papers, drop = 2020))))
  expect_error(hush(field_production(papers, drop = "x")), class = "scientometrics_bad_input")
  # Left open, nothing changes.
  expect_equal(as.data.frame(hush(field_production(papers, drop = NULL))), as.data.frame(hush(field_production(papers))))
})

test_that("a subject takes `span` and `drop` by name and gives them to its analyses", {
  papers <- years_papers()
  whole <- hush(field(papers, span = c(2019, 2023), drop = 2023))
  expect_equal(sort(unique(get_results(whole, analysis = "production")$year)), 2019:2022)
  expect_true(all(c("span", "drop") %in% names(formals(field))))
  expect_true(all(c("span", "drop") %in% names(formals(keywords))))
  one <- hush(field(papers, analysis = "production", drop = 2018))
  expect_false(2018 %in% as.data.frame(one)$year)
})

test_that("the cleaning verbs work on the papers of the years asked for", {
  papers <- years_papers()
  cleaned <- hush(keyword_clean(papers, find = "none", span = c(2019, 2022), drop = 2020))
  expect_equal(sort(unique(cleaned$year)), c(2019, 2021, 2022))
  expect_equal(cleaned, hush(keyword_clean(papers[papers$year %in% c(2019, 2021, 2022), ], find = "none")), ignore_attr = TRUE)
  expect_identical(nrow(hush(data_clean(papers, drop = 2023))), 20L)
  expect_identical(nrow(hush(data_deduplicate(papers, rules = "title_year", output = "data", span = c(NA, 2019)))), 8L)
  expect_error(hush(keyword_clean(papers, span = c(2030, 2040))), class = "scientometrics_bad_input")
  expect_error(hush(data_clean(papers, drop = "2023")), class = "scientometrics_bad_input")
})

test_that("plot() draws the years asked for from a result by year, and refuses a result that has none", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- years_papers()
  yearly <- hush(field_production(papers))
  expect_equal(sort(unique(as.data.frame(.bb_years_drawn(yearly, c(NA, 2022), 2019))$year)), c(2018, 2020, 2021, 2022))
  expect_identical(.bb_years_drawn(yearly, NULL, NULL), yearly)
  expect_s3_class(plot(yearly, drop = 2023), "ggplot")
  expect_s3_class(plot(yearly, span = c(2019, 2022)), "ggplot")
  ranking <- hush(keyword_descriptives(papers))
  expect_error(plot(ranking, drop = 2023), class = "scientometrics_bad_input")
  whole <- hush(field(papers))
  figures <- suppressMessages(plot(whole, drop = 2023))
  expect_s3_class(figures, "scientometrics_figures")
})

test_that("combined = FALSE gives the panels of any figure of several panels, one figure each", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- years_papers()
  by_period <- hush(keyword_descriptives(papers, every = 3))
  together <- plot(by_period)
  expect_s3_class(together, "ggplot")
  apart <- plot(by_period, combined = FALSE)
  expect_s3_class(apart, "scientometrics_figures")
  # One figure for each period, named by it, holding the rows of that period alone.
  expect_identical(names(apart), unique(as.character(together$data$period)))
  expect_true(all(vapply(names(apart), \(period) all(as.character(apart[[period]]$data$period) == period), logical(1))))
  expect_identical(sum(vapply(apart, \(figure) nrow(figure$data), integer(1))), nrow(together$data))
  # The figure it came from is as it was.
  expect_identical(nrow(plot(by_period)$data), nrow(together$data))
  # A panel per entry is a figure per entry.
  trends <- hush(keyword_trends(papers, n = 3))
  panels <- plot_panels(trends, combined = FALSE)
  expect_s3_class(panels, "scientometrics_figures")
  expect_length(panels, 3L)
  expect_no_error(invisible(lapply(unclass(panels), ggplot2::ggplot_build)))
  # A figure of one panel is the same either way.
  expect_s3_class(plot(hush(keyword_descriptives(papers)), combined = FALSE), "ggplot")
  expect_identical(.bb_figure_apart("no figure"), "no figure")
  expect_error(plot(by_period, combined = NA), class = "scientometrics_bad_input")
})
