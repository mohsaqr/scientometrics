# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# The figures of gender, subsets and the development of a field.

test_that("annual production breaks its line at a year without papers, and its axis starts at 0", {
  papers <- data.frame(PY = c(2010, 2012, 2012, 2013), TC = c(4, 2, 6, 1))
  produced <- suppressMessages(field_production(papers))
  # The table holds the years with papers; the line joins 2012 and 2013, not 2010 and 2012.
  expect_equal(as.data.frame(produced)$year, c(2010, 2012, 2013))
  drawn <- ggplot2::ggplot_build(plot(produced))
  line <- drawn$data[[1L]]
  expect_identical(as.integer(table(line$group)), c(1L, 2L))
  expect_identical(drawn$layout$panel_params[[1L]]$y.range[1L], 0)
})

test_that("plot() of a trends result keeps the years of `span` and `drop`, from the table by year", {
  papers <- data.frame(PY = rep(2012:2021, each = 6), AU = "A; B",
                       DE = rep(c("a; b", "b; c", "c; d"), 20))
  status <- suppressMessages(field_trends(papers, references = FALSE))
  figure <- plot(status, span = c(2015, 2019), drop = 2017)
  expect_identical(sort(unique(figure$data$year)), c(2015, 2016, 2018, 2019))
  expect_error(plot(status, span = c(1990, 1995)), class = "scientometrics_bad_input")
})

test_that("the fitted line of a trend stays within the bounds of its indicator", {
  # Open access falls from 60% to 0%: Sen's line reaches below 0 by the last year, and is drawn at 0.
  papers <- data.frame(PY = rep(2012:2021, each = 10), AU = "A; B", DE = "a; b",
                       open_access = unlist(lapply(c(6, 5, 4, 3, 2, 1, 0, 0, 0, 0), \(k) rep(c(TRUE, FALSE), c(k, 10 - k)))))
  status <- suppressMessages(field_trends(papers, references = FALSE))
  figure <- plot(status, measure = "openness")
  fitted <- ggplot2::layer_data(figure, 3L)$y
  expect_true(all(fitted >= 0))
  expect_true(all(fitted <= 100))
})

test_that("a survival curve ends with the last year someone is followed, counted by hand", {
  # Times 1, 2, 2, 3; the second 2 is still running. At risk 4, 3, 1; one exit each year: 3/4, then 2/3 of
  # that, then 0. Nobody is followed to years 4 to 6.
  curve <- .ay_survival(c(1, 2, 2, 3), c(TRUE, TRUE, FALSE, TRUE), 6, 0.95)
  expect_identical(curve$years, c(1L, 2L, 3L))
  expect_identical(curve$at_risk, c(4, 3, 1))
  expect_equal(curve$survival, c(0.75, 0.5, 0))
})

test_that("a panel title keeps a long name whole, a legend shortens it", {
  long <- "ACM Technical Symposium on Computer Science Education"
  table <- data.frame(name = long)
  expect_identical(as.character(.bb_trend_names(table, width = 72L)), long)
  expect_match(as.character(.bb_trend_names(table)), "\\.\\.\\.$")
})

test_that("the bars by gender of four measures are laid on two rows", {
  by <- data.frame(gender = c("female", "male"), a = 1:2, b = 3:4, c = 5:6, d = 7:8)
  figure <- .gd_bars(by, c(A = "a", B = "b", C = "c", D = "d"), NULL)
  expect_identical(figure$facet$params$ncol, 2L)
})

test_that("descriptives say once which values were left out", {
  papers <- data.frame(DE = c("a; b", "b; c", "c"), PY = 2020:2022)
  said <- character()
  withCallingHandlers(keyword_descriptives(papers, remove = "b"),
                      message = \(m) {
                        said <<- c(said, conditionMessage(m))
                        invokeRestart("muffleMessage")
                      })
  expect_length(grep("remove:", said), 1L)
})

test_that("a table cut in a document says the call that prints every row", {
  skip_if_not_installed("knitr")
  html <- .kn_table(data.frame(value = seq_len(80)), name = "terms")
  expect_true(any(grepl("print(x, n = &quot;all&quot;)", html, fixed = TRUE) |
                    grepl("print(x, n = \"all\")", html, fixed = TRUE)))
  expect_false(any(grepl("knit_print", html, fixed = TRUE)))
})

test_that("as.data.frame() of the tables of a result gives the first table, or the one named", {
  papers <- data.frame(PY = rep(2012:2021, each = 6), AU = "A; B", DE = rep(c("a; b", "b; c", "c; d"), 20))
  status <- suppressMessages(field_trends(papers, references = FALSE))
  tables <- get_results(status, type = "all")
  expect_identical(as.data.frame(tables), as.data.frame(status))
  expect_identical(as.data.frame(tables, table = "years"), as.data.frame(status, table = "years"))
  expect_error(as.data.frame(tables, table = "nothing"), class = "scientometrics_bad_input")
})

test_that("ticks label the years on their multiples, every figure by year", {
  papers <- data.frame(PY = rep(2007:2026, each = 3), AU = "A; B", DE = rep(c("a; b", "b; c", "c; d"), 20))
  produced <- suppressMessages(field_production(papers))
  breaks_of <- \(figure) ggplot2::ggplot_build(figure)$layout$panel_params[[1L]]$x$breaks
  expect_equal(breaks_of(plot(produced, ticks = 5)), c(2010, 2015, 2020, 2025))
  expect_equal(breaks_of(plot(produced, ticks = 10)), c(2010, 2020))
  status <- suppressMessages(field_trends(papers, references = FALSE))
  expect_equal(breaks_of(plot(status, measure = "papers", ticks = 3)), seq(2007, 2025, by = 3))
  expect_error(plot(produced, ticks = 2.5), class = "scientometrics_bad_input")
  expect_error(plot(produced, ticks = 0), class = "scientometrics_bad_input")
})

test_that("rolling draws the centred mean of the years, counted by hand", {
  papers <- data.frame(PY = rep(2010:2015, times = c(1, 4, 1, 7, 1, 10)))
  produced <- suppressMessages(field_production(papers))
  drawn <- ggplot2::layer_data(plot(produced, rolling = 3), 2L)
  # By hand: (1 + 4 + 1) / 3 = 2 for 2011, (4 + 1 + 7) / 3 = 4, (1 + 7 + 1) / 3 = 3, (7 + 1 + 10) / 3 = 6; the
  # first and the last year have no year on one side.
  expect_equal(drawn$y, c(NA, 2, 4, 3, 6, NA))
  expect_equal(drawn$x, 2010:2015)
  # Invariant: the order of the rows changes nothing.
  expect_equal(.bb_rolled(c(10, 1, 7), c(1, 1, 1), 3, c(2012, 2010, 2011))[3L], 6)
  expect_error(plot(produced, rolling = 4), class = "scientometrics_bad_input")
  ranking <- suppressMessages(keyword_descriptives(data.frame(DE = c("a; b", "b"), PY = 2020:2021)))
  expect_error(plot(ranking, rolling = 3), class = "scientometrics_bad_input")
})

test_that("the trends of a field draw their rolling mean beside the years", {
  papers <- data.frame(PY = rep(2012:2021, times = 3:12), AU = "A; B", DE = "a; b")
  status <- suppressMessages(field_trends(papers, references = FALSE))
  figure <- plot(status, measure = "papers", rolling = 3)
  rolled <- Filter(\(layer) identical(layer$aes_params$colour, "#000000"), figure$layers)
  expect_length(rolled, 1L)
  # Papers 3, 4, ..., 12: the mean of three years centred on a year is that year's count.
  drawn <- ggplot2::layer_data(figure, which(vapply(figure$layers, \(layer) identical(layer$aes_params$colour, "#000000"), logical(1))))
  expect_equal(drawn$y, 4:11)
})
