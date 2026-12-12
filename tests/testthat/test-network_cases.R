# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# The networks, the concept map, the figures, `compare` and `drop`: the smallest data for each case.
quiet <- suppressMessages
bad <- "scientometrics_bad_input"

test_that("compare counts the groups in the year column of the analysis", {
  papers <- data.frame(year = c(2020, 2020, 2021, 2021, 2021), custom = c(2021, 2021, 2020, 2020, 2020),
                       journal = c("A", "B", "A", "A", "B"))
  x <- quiet(field(papers, analysis = "production", compare = "journal", drop = 2021, year = "custom"))
  expect_equal(summary(x)$papers, c(2, 1))
  expect_equal(sum(as.data.frame(x)$papers), 3)
})

test_that("a table one group lacks is given for the others, and refused when no group has it", {
  papers <- data.frame(year = c(2020:2021, 2020:2022), journal = rep(c("A", "B"), c(2, 3)))
  x <- quiet(field(papers, analysis = c("production", "growth"), compare = "journal"))
  expect_message(found <- get_results(x, analysis = "growth"), "\"A\"")
  expect_setequal(found$group, "B")
  expect_error(get_results(x, analysis = "lifecycle"), class = bad)
})

test_that("drop reads a year within rounding of a whole year as that year", {
  papers <- data.frame(year = c(2019, 2020 + 1e-9, 2020, 2021, NA), id = 1:5)
  expect_identical(.bb_drop(papers, 2020)$id, c(1L, 4L, 5L))
  expect_identical(.bb_drop(papers, c(2019, 2020))$id, c(4L, 5L))
})

test_that("a multiple correspondence analysis leaves out terms until none is in every paper", {
  # Without `a` the fourth paper has no term, and `b` is in the three papers left; c, d and e are one paper each.
  papers <- data.frame(keywords = c("a; b; c", "a; b; d", "a; b; e", "a"))
  x <- quiet(theme_structure(papers, method = "MCA", min_degree = 1, clusters = 1))
  expect_setequal(tolower(as.data.frame(x)$term), c("c", "d", "e"))
  expect_true(all(is.finite(as.data.frame(x)$dim1)))
})

test_that("papers with one set of terms have no map", {
  same <- data.frame(keywords = rep("a; b; c", 3))
  expect_error(quiet(theme_structure(same, method = "CA")), class = bad)
  expect_error(quiet(theme_structure(same, method = "MCA")), class = bad)
})

test_that("spinglass refuses a network of several pieces", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  expect_error(quiet(theme_map(data.frame(keywords = c("a; b", "c; d")), cluster = "spinglass", min_freq = 1, per_thousand = FALSE, seed = 1234)),
               class = bad)
})

test_that("groups with one beginning are drawn apart", {
  papers <- data.frame(keywords = c("alpha; beta", "alpha; gamma"), year = 2020:2021,
                       journal = paste0(strrep("Common journal of computing ", 2), c("A", "B")))
  x <- quiet(keyword_cooccurrence(papers, by = "sources"))
  expect_identical(nlevels(plot_stacked(x)$data$group), 2L)
  expect_identical(nlevels(plot_rose(x)$data$group), 2L)
})

test_that("a network of several kinds reads strong ties as short ways, keeps a threshold and refuses what it lacks", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  # Ways of 1/4 (A-X), 1 (A-Y), 1/4 (B-X) and 1/4 (B-Y): A to Y is shortest over X and B (3/4).
  papers <- data.frame(authors = rep(c("A", "A", "B", "B"), c(4, 1, 4, 4)), keywords = rep(c("X", "Y", "X", "Y"), c(4, 1, 4, 4)))
  build <- \(...) quiet(networks(papers, network = c("authors", "keywords"), ...))
  measured <- as.data.frame(get_results(build(measures = "betweenness"), "measures"))
  expect_equal(measured$betweenness[match(c("A", "B", "X", "Y"), measured$node)], c(0, 2, 2, 0))
  kept <- build(threshold = 2)
  expect_equal(sort(as.data.frame(get_results(kept, "edges"))$weight), c(4, 4, 4))
  expect_true("threshold" %in% get_results(kept, "construction")$step)
  expect_error(build(threshold = 5), class = bad)
  expect_error(build(threshold = NA), class = bad)
  expect_error(build(window = 2), "`window`", class = bad)
  expect_error(build(counting = "fractional"), "`counting`", class = bad)
})

test_that("the periods of a network are the same for years as numbers, text and a factor", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  papers <- data.frame(authors = c("A; B", "A; C", "B; C"), year = 2020:2022)
  periods <- \(years) {
    papers$year <- years
    x <- quiet(networks(papers, window = 2, measures = NULL))
    c(names(x), as.data.frame(get_results(x[[1L]], "construction"))$setting[1L])
  }
  expected <- periods(2020:2022)
  expect_match(expected[1L], "2020-2021")
  expect_identical(periods(as.character(2020:2022)), expected)
  expect_identical(periods(factor(2020:2022)), expected)
  expect_error(quiet(networks(papers, window = 1, measures = NULL)), class = bad)
})

test_that("north_south knows the names the databases give a country", {
  papers <- data.frame(authors = "A B", year = 2020,
                       country = c("U.S.A.", "Fed Rep Ger", "Korea, Republic of", "People's Republic of China", "Hong Kong SAR", "Brazil"))
  found <- .cp_north_south(data_tidy(papers), ";")
  expect_identical(grepl("North", found$label[match(1:6, found$row)]), rep(c(TRUE, FALSE), each = 3))
})
