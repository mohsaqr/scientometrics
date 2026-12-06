# Corrections found while writing the chapters on gender, subsetting and the development of a field (0.4.4).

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
  tables <- get_results(status)
  expect_identical(as.data.frame(tables), as.data.frame(status))
  expect_identical(as.data.frame(tables, table = "years"), as.data.frame(status, table = "years"))
  expect_error(as.data.frame(tables, table = "nothing"), class = "scientometrics_bad_input")
})
