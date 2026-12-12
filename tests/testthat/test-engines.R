# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Fractional years in annual production, integer overflow in the rapid discovery indicator, whole-number checks,
# seeds of theme clustering, and a missing year in the field trend figure.

r26e_quiet <- function(expr) suppressMessages(expr)

# The built data of each layer of a figure, named by its geom.
r26e_layers <- function(figure) {
  built <- lapply(seq_along(figure$layers), \(i) ggplot2::layer_data(figure, i))
  stats::setNames(built, vapply(figure$layers, \(layer) class(layer$geom)[1L], character(1)))
}

# The observed line is the second line layer; the first is the fitted trend.
r26e_observed_line <- function(layers) layers[[which(names(layers) == "GeomLine")[2L]]]

# What .bb_plot_field_status() reads: a table of years of one indicator and the fit of its trend.
r26e_figure <- function(year, value, low = value - 0.5, high = value + 0.5) {
  years <- data.frame(indicator = "papers", label = "Papers", section = "Production", year = year, value = value,
                      conf_low = low, conf_high = high)
  .bb_plot_field_status(data.frame(intercept = -2019, slope = 1), list(tables = list(years = years)))
}

r26e_vocabulary <- function(size, prefix) stats::setNames(rep(1, size), paste0(prefix, seq_len(size)))

# ---- 9: whole years before the grid ------------------------------------------

test_that("9: a fractional year is refused by annual production, with and without citation counts", {
  expect_error(field_production(data.frame(year = c(2020, 2020.5))), class = "scientometrics_bad_input")
  expect_error(field_production(data.frame(year = c(2020, 2020.5), cited_by_count = c(4, 6))),
               class = "scientometrics_bad_input")
  expect_error(field_production(data.frame(year = c(2020, Inf))), class = "scientometrics_bad_input")
  # A year as text or as a factor is read as its number, and checked the same.
  expect_error(field_production(data.frame(year = c("2020", "2020.5"))), class = "scientometrics_bad_input")
})

test_that("9: a custom year column is checked too, and named in the message", {
  papers <- data.frame(when = c(2020, 2020.5), PY = c(2020, 2021))
  expect_error(.trends(papers, year = "when"), class = "scientometrics_bad_input")
  expect_error(.trends(papers, year = "when"), "`when` must hold whole years")
  whole <- as.data.frame(r26e_quiet(.trends(data.frame(when = c(2020, 2020, 2022), PY = 1), year = "when")))
  expect_equal(whole$year, c(2020, 2022))
  expect_identical(whole$papers, c(2L, 1L))
})

test_that("9: a subject trend refuses a fractional year, with and without citation counts", {
  papers <- data.frame(year = c(2020, 2020.5, 2021), keywords = c("a", "a", "a"))
  expect_error(keyword_trends(papers, n = 1), class = "scientometrics_bad_input")
  expect_error(keyword_trends(cbind(papers, cited_by_count = c(1, 2, 3)), n = 1), class = "scientometrics_bad_input")
  # The engine checks for itself, whoever calls it.
  expect_error(.bb_build_trend(NULL, c(2020, 2020.5), "documents", NULL, 20), class = "scientometrics_bad_input")
})

test_that("9: the periods of `every` years refuse a fractional year", {
  papers <- data.frame(year = c(2020, 2020.5, 2021), keywords = c("a", "a", "a"))
  expect_error(keyword_descriptives(papers, every = 1), class = "scientometrics_bad_input")
})

test_that("9: annual production sums to the dated papers, in any order of the rows", {
  papers <- data.frame(year = c(2019, 2021, NA, 2021, 2023, 2019, 2021, NA),
                       cited_by_count = c(1, 2, 3, 4, 5, 6, 7, 8),
                       keywords = c("a", "a;b", "b", "a", "b", "a;b", "a", "b"))
  dated <- sum(!is.na(papers$year))
  production <- as.data.frame(r26e_quiet(field_production(papers)))
  expect_identical(sum(production$papers), dated)
  expect_equal(sum(production$percent), 100)
  expect_equal(production$citations_per_paper, c(3.5, 13 / 3, 5))
  # Without citation counts the counts are the same.
  expect_identical(as.data.frame(r26e_quiet(field_production(papers["year"])))$papers, production$papers)
  orders <- list(rev(seq_len(nrow(papers))), c(3L, 8L, 1L, 6L, 2L, 7L, 4L, 5L), c(5L, 1L, 8L, 2L, 3L, 7L, 6L, 4L))
  invisible(lapply(orders, \(rows) {
    expect_identical(as.data.frame(r26e_quiet(field_production(papers[rows, ]))), production)
  }))
  # A subject trend: the papers of a keyword over the years are its dated papers.
  by_keyword <- as.data.frame(r26e_quiet(keyword_trends(papers, n = 2)))
  expect_identical(sum(by_keyword$papers[by_keyword$name == "a"]), 5L)
  expect_identical(sum(by_keyword$papers[by_keyword$name == "b"]), 3L)
})

# ---- 10: the product of two vocabulary sizes ---------------------------------

test_that("10: rapid discovery is 0 for identical vocabularies on either side of the integer product", {
  below <- r26e_vocabulary(46340L, "k")
  above <- r26e_vocabulary(46341L, "k")
  expect_no_warning(same_below <- .ks_against(below, below, 20))
  expect_no_warning(same_above <- .ks_against(above, above, 20))
  expect_identical(same_below[["rapid_discovery"]], 0)
  expect_identical(same_above[["rapid_discovery"]], 0)
  expect_identical(same_above[["stability"]], 1)
  expect_identical(same_above[["shared"]], 46341)
})

test_that("10: rapid discovery is 1 for disjoint vocabularies of the same size, and symmetric", {
  now <- r26e_vocabulary(46341L, "a")
  before <- r26e_vocabulary(46341L, "b")
  expect_no_warning(apart <- .ks_against(now, before, 20))
  expect_identical(apart[["rapid_discovery"]], 1)
  expect_identical(apart[["stability"]], 0)
  # Half shared, by hand: 1 - (n / 2) / sqrt(n * n) = 0.5, whichever year comes first.
  half <- c(r26e_vocabulary(23171L, "a"), r26e_vocabulary(23171L, "c"))
  first <- c(r26e_vocabulary(23171L, "a"), r26e_vocabulary(23171L, "d"))
  expect_equal(.ks_against(half, first, 20)[["rapid_discovery"]], 0.5)
  expect_equal(.ks_against(first, half, 20)[["rapid_discovery"]], 0.5)
})

# ---- 16: whole numbers --------------------------------------------------------

test_that("16: a count is finite, exactly whole and no more than an integer holds", {
  refused <- list(Inf, -Inf, 1e8 + 0.5, 2.5, 1 + 1e-9, .Machine$integer.max + 1, 2^53, NA_real_, NaN, "3", c(1, 2), 0)
  invisible(lapply(refused, \(value) expect_error(.bb_whole(value, "boot"), class = "scientometrics_bad_input")))
  kept <- list(1, 1L, 20, 1e8, .Machine$integer.max, as.numeric(.Machine$integer.max))
  invisible(lapply(kept, \(value) expect_identical(.bb_whole(value, "boot"), value)))
  expect_identical(.bb_whole(0, "boot", least = 0), 0)
  expect_identical(.bb_whole(-.Machine$integer.max, "seed", least = -.Machine$integer.max), -.Machine$integer.max)
  # Where Inf is "no limit", the caller says so.
  expect_identical(.bb_whole(Inf, "window", most = Inf), Inf)
  expect_error(.bb_whole(1e8 + 0.5, "window", most = Inf), class = "scientometrics_bad_input")
})

test_that("16: `n` keeps Inf and \"all\" and is exactly whole otherwise", {
  expect_identical(.bb_n(Inf), Inf)
  expect_identical(.bb_n("all"), Inf)
  expect_identical(.bb_n(20), 20)
  expect_identical(.bb_n(1e8), 1e8)
  expect_null(.bb_n_network(Inf))
  expect_null(.bb_n_network("all"))
  refused <- list(1e8 + 0.5, 2.5, 0, -Inf, NA_real_, "20", c(1, 2))
  invisible(lapply(refused, \(value) expect_error(.bb_n(value), class = "scientometrics_bad_input")))
})

test_that("16: the checks hold through the functions that take the arguments", {
  papers <- data.frame(year = c(2020, 2021, 2021), keywords = c("a", "a;b", "b"), authors = c("X", "Y", "X;Y"))
  expect_error(keyword_trends(papers, n = 1e8 + 0.5), class = "scientometrics_bad_input")
  expect_error(keyword_descriptives(papers, every = Inf), class = "scientometrics_bad_input")
  expect_error(keyword_descriptives(papers, every = 1e8 + 0.5), class = "scientometrics_bad_input")
  every <- as.data.frame(r26e_quiet(keyword_descriptives(papers, n = Inf)))
  expect_identical(as.data.frame(r26e_quiet(keyword_descriptives(papers, n = "all"))), every)
  expect_identical(nrow(every), 2L)
})

test_that("16: the seeds of theme clustering are counted from zero, as doubles", {
  expect_identical(.tm_seeds(1234, 3), c(1234L, 1235L, 1236L))
  expect_identical(.tm_seeds(1234L, 1), 1234L)
  expect_no_warning(last <- .tm_seeds(.Machine$integer.max, 1))
  expect_identical(last, .Machine$integer.max)
  expect_identical(.tm_seeds(.Machine$integer.max - 2L, 3), .Machine$integer.max - 2:0)
  expect_identical(.tm_seeds(-5, 2), c(-5L, -4L))
  expect_error(.tm_seeds(.Machine$integer.max, 2), class = "scientometrics_bad_input")
  expect_error(.tm_seeds(.Machine$integer.max - 2L, 4), class = "scientometrics_bad_input")
})

test_that("16: the largest integer is a seed like any other, and a seed past it is refused by class", {
  skip_if_not_installed("igraph")
  graph <- igraph::make_full_graph(4)
  expect_no_warning(found <- .tm_cluster(graph, "louvain", NULL, 1, .Machine$integer.max))
  expect_identical(found$stability$seed, .Machine$integer.max)
  expect_identical(found$membership, rep(1L, 4))
  # The random state of the session is as it was, also when the seeds are refused.
  set.seed(99)
  state <- .Random.seed
  expect_error(.tm_cluster(graph, "louvain", NULL, 3, .Machine$integer.max), class = "scientometrics_bad_input")
  expect_identical(.Random.seed, state)
  .tm_cluster(graph, "louvain", NULL, 2, .Machine$integer.max - 1L)
  expect_identical(.Random.seed, state)
  # An algorithm that does not depend on the seed runs once, whatever `runs` is.
  expect_identical(.tm_cluster(graph, "walktrap", NULL, 10, .Machine$integer.max)$stability$seed, .Machine$integer.max)
})

test_that("16: the seed of a theme map is one whole number an integer holds", {
  check <- \(seed, runs = 10) .tm_check_arguments(1, TRUE, "count", NULL, runs, seed, 0.5, 1, 0.5, 1, TRUE)
  refused <- list(1e8 + 0.5, Inf, .Machine$integer.max + 1, NA_real_, "1", c(1, 2))
  invisible(lapply(refused, \(seed) expect_error(check(seed), class = "scientometrics_bad_input")))
  expect_no_error(check(.Machine$integer.max))
  expect_no_error(check(-7))
  expect_error(check(1234, runs = Inf), class = "scientometrics_bad_input")
  expect_error(check(1234, runs = 2.5), class = "scientometrics_bad_input")
})

# ---- 22: a missing year in the field trend figure -----------------------------

test_that("22: runs of consecutive years, in any order of the rows", {
  expect_identical(.ft_runs(rep("a", 5), c(2010, 2011, 2013, 2014, 2016)), c(1L, 1L, 2L, 2L, 3L))
  expect_identical(.ft_runs(c("a", "a", "b", "b"), c(2010, 2011, 2012, 2013)), c(1L, 1L, 2L, 2L))
  expect_identical(.ft_runs(character(0), numeric(0)), integer(0))
  expect_identical(.ft_runs("a", 2010), 1L)
  series <- c("a", "a", "a", "b", "b", "a")
  year <- c(2010, 2011, 2013, 2011, 2012, 2014)
  runs <- .ft_runs(series, year)
  same_run <- \(found) outer(found, found, "==")
  orders <- list(6:1, c(3L, 1L, 5L, 2L, 6L, 4L), c(2L, 4L, 6L, 1L, 3L, 5L))
  invisible(lapply(orders, \(rows) {
    expect_identical(same_run(.ft_runs(series[rows], year[rows])), same_run(runs)[rows, rows])
  }))
})

test_that("22: the observed line and the band stop at a missing year (1, missing, 3)", {
  layers <- r26e_layers(r26e_figure(2020:2022, c(1, NA, 3)))
  # Two years measured alone: nothing to join, each a point with its interval as a vertical line.
  expect_identical(nrow(r26e_observed_line(layers)), 0L)
  expect_identical(nrow(layers$GeomRibbon), 0L)
  expect_equal(layers$GeomPoint$x, c(2020, 2022))
  expect_equal(layers$GeomPoint$y, c(1, 3))
  expect_equal(layers$GeomLinerange$x, c(2020, 2022))
  expect_equal(layers$GeomLinerange$ymin, c(0.5, 2.5))
  expect_equal(layers$GeomLinerange$ymax, c(1.5, 3.5))
  # The fitted trend is the model's line: there, and apart from the observations by its dashes.
  fitted <- layers[[which(names(layers) == "GeomLine")[1L]]]
  expect_equal(fitted$y, c(1, 3))
  expect_identical(unique(fitted$linetype), "dashed")
  expect_false(identical(unique(fitted$colour), unique(layers$GeomPoint$colour)))
})

test_that("22: a gap of three years splits the line and the band into runs; the points are all there", {
  year <- 2010:2020
  value <- c(1, 2, 3, NA, NA, NA, 7, 8, 9, 10, 11)
  figure <- r26e_figure(year, value)
  layers <- r26e_layers(figure)
  line <- r26e_observed_line(layers)
  expect_equal(line$x, c(2010:2012, 2016:2020))
  expect_identical(length(unique(line$group)), 2L)
  # No run holds a year on each side of the gap.
  by_run <- split(line$x, line$group)
  expect_true(all(vapply(by_run, \(x) all(diff(sort(x)) == 1), logical(1))))
  expect_identical(unname(vapply(by_run, length, integer(1))), c(3L, 5L))
  expect_equal(layers$GeomPoint$x, c(2010:2012, 2016:2020))
  expect_equal(layers$GeomRibbon$x, c(2010:2012, 2016:2020))
  expect_identical(length(unique(layers$GeomRibbon$group)), 2L)
  expect_identical(nrow(layers$GeomLinerange), 0L)
  # The three years without a value are not drawn at all: no point, no line, no band.
  expect_false(any(2013:2015 %in% c(layers$GeomPoint$x, line$x, layers$GeomRibbon$x)))
  # The same figure when the years without a value are not rows at all.
  absent <- r26e_layers(r26e_figure(year[!is.na(value)], value[!is.na(value)]))
  expect_equal(r26e_observed_line(absent)[c("x", "y", "group")], line[c("x", "y", "group")])
})

test_that("22: the band has runs of its own: a value without an interval breaks the band, not the line", {
  year <- 2010:2015
  value <- c(1, 2, 3, 4, 5, 6)
  low <- c(0.5, 1.5, NA, 3.5, 4.5, 5.5)
  layers <- r26e_layers(r26e_figure(year, value, low = low, high = value + 0.5))
  line <- r26e_observed_line(layers)
  expect_equal(line$x, 2010:2015)
  expect_identical(length(unique(line$group)), 1L)
  expect_equal(layers$GeomRibbon$x, c(2010, 2011, 2013, 2014, 2015))
  expect_identical(unname(vapply(split(layers$GeomRibbon$x, layers$GeomRibbon$group), length, integer(1))), c(2L, 3L))
})

test_that("22: a series without a gap is one line and one band", {
  layers <- r26e_layers(r26e_figure(2010:2014, c(1, 2, 3, 4, 5)))
  expect_identical(length(unique(r26e_observed_line(layers)$group)), 1L)
  expect_identical(nrow(r26e_observed_line(layers)), 5L)
  expect_identical(length(unique(layers$GeomRibbon$group)), 1L)
  expect_identical(nrow(layers$GeomLinerange), 0L)
})

test_that("22: field_trends() on a field with a year without papers draws no line across it", {
  papers <- data.frame(year = rep(c(2010, 2011, 2012, 2014, 2015, 2016), each = 3),
                       authors = rep(c("A;B", "C", "A;C;D"), times = 6))
  trends <- suppressWarnings(r26e_quiet(field_trends(papers)))
  figure <- suppressWarnings(r26e_quiet(plot(trends, measure = "collaborative_index")))
  line <- r26e_observed_line(r26e_layers(figure))
  expect_equal(line$x, c(2010, 2011, 2012, 2014, 2015, 2016))
  expect_identical(unname(vapply(split(line$x, line$group), length, integer(1))), c(3L, 3L))
})
