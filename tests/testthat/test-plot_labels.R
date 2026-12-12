# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

test_that("acronyms keep their capitals, in the plural too, and ordinary words are title-cased", {
  expect_identical(.bb_title_case(c("MOOCS", "MASSIVE OPEN ONLINE COURSES (MOOCS)", "APIS", "BUS", "DOI",
                                    "IEEE GLOBAL ENGINEERING EDUCATION CONFERENCE EDUCON", "LEARNING ANALYTICS")),
                   c("MOOCs", "Massive Open Online Courses (MOOCs)", "APIs", "Bus", "DOI",
                     "IEEE Global Engineering Education Conference EDUCON", "Learning Analytics"))
})

test_that("a long name goes on two lines, and only a name longer than two lines is cut", {
  expect_identical(.bb_two_lines("Journal of Learning Analytics", 45L), "Journal of Learning Analytics")
  expect_identical(.bb_two_lines("ACM International Conference Proceeding Series", 45L),
                   "ACM International Conference Proceeding\nSeries")
  long <- .bb_two_lines(strrep("word ", 40L), 20L)
  expect_length(strsplit(long, "\n", fixed = TRUE)[[1L]], 2L)
  expect_match(long, "...", fixed = TRUE)
})

test_that("the growth figure names its fitted line, and the country ranking says how papers are counted", {
  skip_if_not_installed("ggplot2")
  grown <- plot(field_growth(data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))))
  labels <- unlist(lapply(grown$layers, \(layer) layer$aes_params$label))
  expect_true("fitted exponential" %in% labels)
  # The name ends at the last year, above the line's end and above the bars of the last fifth of the years.
  named <- Filter(\(layer) identical(layer$aes_params$label, "fitted exponential"), grown$layers)[[1L]]
  expect_identical(c(named$data$x, named$aes_params$hjust), c(2024, 1))
  curve <- grown$data
  expect_identical(nrow(curve), 10L)
  expect_gt(named$data$y, max(curve$papers[curve$year >= 2022], curve$fitted[nrow(curve)]))
  # Invariant: a field that shrinks has its name above the tallest bar of its last fifth (2008 and 2009: 16), not
  # at its low line end (about 14).
  shrinking <- data.frame(year = 2000:2009, papers = c(50, 45, 40, 34, 30, 26, 22, 19, 16, 14),
                          fitted = 50 * exp(-0.14 * (0:9)))
  expect_gt(.bb_growth_label_height(shrinking), 16)
  expect_lt(.bb_growth_label_height(shrinking), 19)
  papers <- data.frame(AU = c("KIM J", "LEE A"), PY = c(2020, 2021), AU1_CO = c("NORWAY", "SPAIN"))
  ranked <- plot(suppressMessages(.describe(papers, "countries")))
  expect_identical(ranked$labels$x, "Papers, by the corresponding author's country")
})

test_that("the five figure verbs are plot(type =), and refuse what they cannot draw", {
  skip_if_not_installed("ggalluvial")
  skip_if_not_installed("ggplot2")
  papers <- data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
                       PY = c(2020, 2020, 2021, 2022, 2022, 2023))
  sources <- .describe(papers, "sources")
  expect_s3_class(plot_bar(sources), "ggplot")
  expect_s3_class(plot_marimekko(sources), "ggplot")
  expect_s3_class(plot_waffle(sources), "ggplot")
  expect_identical(plot_bar(sources)$labels, plot(sources, type = "bars")$labels)
  # An alluvial plot needs a table by period; a data frame is not a result.
  expect_error(plot_alluvial(sources), class = "scientometrics_bad_input")
  expect_error(plot_bar(papers), class = "scientometrics_bad_input")
  by_period <- .describe(papers, "sources", every = 2)
  expect_s3_class(plot_marimekko(by_period), "ggplot")
  expect_s3_class(plot_waffle(by_period), "ggplot")
  skip_if_not_installed("treemapify")
  expect_s3_class(plot_treemap(by_period), "ggplot")
})

test_that("periods are named by the years of the data they hold", {
  papers <- data.frame(SO = "J", PY = c(2010, 2012, 2015, 2025))
  periods <- unique(.describe(papers, "sources", every = 4)$entries$period)
  # Grid 2008-2011, 2012-2015, ..., 2024-2027: named by the years the data has.
  expect_identical(periods, c("2010-2011", "2012-2015", "2024-2025"))
})

test_that("across periods a figure of shares keeps the parts most frequent overall, numbered, and gathers the rest", {
  table <- data.frame(period = rep(c("2020-2021", "2022-2023"), each = 3),
                      name = c("A", "B", "C", "A", "D", "B"), papers = c(10, 5, 1, 8, 6, 2))
  shared <- .bb_share_parts(table, most = 2L)
  # A (18) and B (7) are kept; C and D become Other.
  expect_identical(levels(shared$parts$part), c("1 A", "2 B", "3 Other"))
  expect_equal(subset(shared$parts, period == "2022-2023" & name == "Other")$papers, 6)
  expect_equal(as.vector(tapply(shared$parts$share, shared$parts$period, sum)), c(1, 1))
  expect_identical(unname(shared$colours[["3 Other"]]), "#999999")
})
