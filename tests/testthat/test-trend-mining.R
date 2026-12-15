pattern_papers <- function(counts) data.frame(PY = rep(2000 + seq_along(counts), counts))

test_that("a steady trend and a level shift lead to different models", {
  for (v in list(1:14, 14:1, rep(5, 14))) {
    x <- field_patterns(pattern_papers(v))
    expect_equal(nrow(x$changes), 0)
    expect_equal(x$patterns$regime, "none")
    expect_equal(x$years$fitted, v)
    expect_equal(x$patterns$pattern, if (v[1] == 5) "flat" else if (v[1] == 1) "rising" else "falling")
  }
  shift <- field_patterns(pattern_papers(rep(c(1, 7), each = 7)))
  expect_equal(shift$changes$year, 2008)
  expect_equal(shift$patterns$model, "level")
  expect_equal(shift$changes$jump, 6)
  expect_equal(shift$years$period, rep(1:2, each = 7))
  v <- 31:44 - rep(c(0, 15), each = 7)
  jump <- field_patterns(pattern_papers(v))
  expect_equal(jump$patterns$model, "jump")
  expect_equal(jump$changes$year, 2008)
  expect_equal(jump$changes$before, 1)
  expect_equal(jump$changes$after, 1)
  expect_equal(jump$changes$jump, -15)
  expect_equal(jump$years$fitted, v)
})

test_that("a continuous bend can reverse or change the speed of a trend", {
  for (direction in c(-1, 1)) {
    v <- 20 + direction * abs(-7:6)
    x <- field_patterns(pattern_papers(v))
    expect_equal(x$changes$year, 2008)
    expect_equal(x$patterns$pattern, if (direction > 0) "trough" else "peak")
    expect_equal(x$changes$before, -direction)
    expect_equal(x$changes$after, direction)
    expect_equal(x$changes$jump, 0)
    expect_equal(x$years$fitted, v)
  }
  x <- field_patterns(pattern_papers(1:14 + pmax(0, -7:6)))
  expect_equal(x$patterns$pattern, "faster rise")
  expect_equal(x$changes$year, 2008)
  expect_equal(x$changes$after, 2)
  expect_equal(field_patterns(pattern_papers(pmin(1:14, 8)))$patterns$pattern, "levelling off")
})

test_that("overlapping motifs count occurrences and distinct eligible names separately", {
  d <- data.frame(PY = rep(2001:2005, each = 6), DT = rep(rep(c("A", "B"), 5), as.vector(rbind(1:5, 5:1))))
  t <- type_trends(d)
  x <- field_patterns(t, measure = "percent")
  expect_equal(x$motifs$count, c(3, 3))
  expect_equal(x$motifs$support, c(0.5, 0.5))
  expect_equal(x$motifs$series, c(1, 1))
  expect_equal(nrow(field_patterns(t, measure = "percent", min_support = 0.6)$motifs), 0)
  expect_equal(nrow(field_patterns(t, measure = "percent", min_freq = 4)$matches), 0)
  expect_equal(field_patterns(t, measure = "percent", width = 3)$motifs$count, c(2, 2))
  up <- field_patterns(t, measure = "percent", motif = "up up up up")
  expect_equal(up$matches$name, "A")
  expect_equal(up$matches$from, 2001)
  expect_equal(up$matches$to, 2005)
  expect_equal(up$motifs$support, 0.5)
  expect_equal(field_patterns(t, measure = "percent", motif = "down -> down")$matches$name, rep("B", 3))
  flat <- field_patterns(t, measure = "papers", tolerance = 1)
  expect_equal(flat$motifs$motif, "flat -> flat")
  expect_equal(flat$motifs$count, 6)
  expect_equal(flat$motifs$support, 1)
  expect_equal(flat$patterns$pattern, x$patterns$pattern)
  expect_equal(field_patterns(t, measure = "percent", width = 9)$patterns, x$patterns)
})

test_that("runs and support respect gaps, missing denominators and missing citations", {
  d <- data.frame(PY = c(2001, 2002, 2004:2006), DT = c("A", "A", "B", "B", "B"), TC = 1:5)
  t <- type_trends(d)
  x <- field_patterns(t, measure = "percent", min_freq = 1)
  expect_equal(nrow(x$patterns), 4)
  expect_false(2003 %in% x$years$year)
  expect_equal(x$matches$from, c(2004, 2004))
  expect_equal(x$motifs$eligible, 2)
  expect_equal(x$years$state[x$years$year == 2004], c("start", "start"))
  cited <- field_patterns(t, measure = "citations", min_freq = 1)
  expect_equal(cited$motifs$eligible, 1)
  expect_equal(cited$motifs$support, 1)
  expect_equal(cited$patterns$pattern, c("short", "short"))
  expect_equal(field_patterns(d)$years$value, c(1, 1, 0, 1, 1, 1))
  expect_equal(nrow(field_patterns(t, measure = "papers")$patterns), 2)
  split <- field_patterns(pattern_papers(1:14), drop = 2008)
  expect_equal(split$patterns$regime, c("short", "short"))
  expect_false(any(split$matches$from < 2008 & split$matches$to > 2008))
  expect_equal(nrow(field_patterns(data.frame(PY = 2000))$matches), 0)
})

test_that("the original calendar and the user's evidence thresholds are honoured", {
  t <- type_trends(learning_analytics, burn_in = "10%")
  x <- field_patterns(t, measure = "percent", tolerance = 1)
  expect_equal(x$burn_in, t$burn_in)
  expect_equal(x$changes$year, 2022)
  expect_equal(x$changes$regime, "slope")
  expect_equal(x$changes$gain, 6.68872, tolerance = 1e-5)
  expect_equal(nrow(field_patterns(t, measure = "percent", min_years = 5)$changes), 0)
  expect_equal(nrow(field_patterns(t, measure = "percent", min_gain = 8)$changes), 0)
  expect_equal(field_patterns(learning_analytics, burn_in = "10%")$burn_in, x$burn_in)
  expect_equal(field_patterns(field_production(learning_analytics, burn_in = 5))$patterns$from, 2015)
  expect_equal(get_results(x, table = "motifs")$count[1], 7)
  expect_identical(get_results(x, type = "main"), get_results(x, "patterns"))
  expect_named(get_results(x, type = "detailed"), c("motifs", "matches", "changes", "years", "burn_in"))
  expect_equal(names(plot(x, combined = FALSE)), x$patterns$name)
  expect_equal(nrow(plot(x, n = 1, span = c(2020, 2025))$data), 6)
  expect_equal(length(unique(plot(x, n = 1, drop = 2017)$data$group)), 2)
  expect_equal(length(unique(plot(field_patterns(t, measure = "papers"), n = 1)$data$group)), 2)
})

test_that("indicator results can be mined without reshaping", {
  d <- computational_thinking
  for (source in list(field_trends(d, drop = 2026, burn_in = 5, references = FALSE),
                      authorship_trends(d, drop = 2026, burn_in = 5),
                      vocabulary_trends(d, drop = 2026, burn_in = 5))) {
    key <- source$years$indicator[1]
    result <- field_patterns(source, measure = key)
    expect_equal(unique(result$patterns$name), key)
    expect_equal(result$burn_in, source$burn_in)
    expect_equal(nrow(plot(result)$data), nrow(result$years))
    expect_equal(result$years$value, source$years$value[source$years$indicator == key])
  }
})

test_that("invalid pattern requests fail with actionable messages", {
  d <- pattern_papers(1:9)
  t <- field_production(d)
  expect_error(field_patterns(t, measure = "percent", burn_in = 3), "original trend")
  expect_error(field_patterns(t, measure = "percent", drop = 2004), "original trend")
  expect_error(field_patterns(t, measure = "citations"), "finite annual")
  expect_error(field_patterns(t, measure = "unknown"), "measure")
  expect_error(field_patterns(d, width = 1), "width")
  expect_error(field_patterns(d, min_gain = -1), "min_gain")
  expect_error(field_patterns(d, min_support = 2), "min_support")
  expect_error(field_patterns(d, min_freq = 0), "min_freq")
  expect_error(field_patterns(d, min_years = 2), "min_years")
  expect_error(field_patterns(d, tolerance = NA), "tolerance")
  expect_error(field_patterns(d, motif = "up again"), "motif")
  expect_error(field_patterns(d, motif = "up down", width = 3), "width")
})

test_that("the pattern vignette runs one public verb at a time", {
  path <- testthat::test_path("..", "..", "vignettes", "trend-patterns.Rmd")
  skip_if_not(file.exists(path), "vignette source unavailable in installed tests")
  lines <- readLines(path, warn = FALSE)
  fences <- startsWith(lines, "```")
  chunk <- cumsum(fences)
  code <- lines[chunk > 2L & chunk %% 2L == 1L & !fences]
  verbs <- c("library", "type_trends", "field_patterns", "keyword_trends", "authorship_trends",
             "get_results", "plot")
  simple <- function(expr) {
    if (is.call(expr) && identical(expr[[1L]], as.name("<-"))) expr <- expr[[3L]]
    if (!is.call(expr)) return(TRUE)
    as.character(expr[[1L]]) %in% verbs && !any(vapply(as.list(expr)[-1L], is.call, logical(1)))
  }
  expect_true(all(vapply(parse(text = code), simple, logical(1))))
})

test_that("a motif shades exactly its movements and distinguishes overlapping matches", {
  t <- type_trends(learning_analytics, burn_in = "10%")
  a <- field_patterns(t, measure = "percent", motif = "down down down", tolerance = 1)
  g <- plot(a, n = 1)
  bands <- g$layers[[1]]$data
  expect_equal(bands$xmin, c(2017, 2018, 2020))
  expect_equal(bands$xmax, c(2018, 2020, 2021))
  expect_equal(bands$band, c("single", "overlap", "single"))
  expect_equal(plot(a, type = "motifs", n = 1)$layers[[1]]$data, bands)
  separate <- plot(a, combined = FALSE)
  expect_equal(separate[[1]]$layers[[1]]$data$xmin, bands$xmin)
  expect_equal(nrow(separate[[2]]$layers[[1]]$data), 0)
  expect_silent(ggplot2::ggplot_build(separate[[2]]))
  cropped <- plot(a, span = c(2018, 2020), n = 1)$layers[[1]]$data
  expect_equal(cropped$band, "overlap")
  expect_equal(cropped$xmin, 2018)
  expect_equal(cropped$xmax, 2020)
  expect_error(plot(a, type = "other"), "motifs")
})

test_that("shading separates changes of level, hinges and observed states", {
  step <- field_patterns(pattern_papers(rep(c(1, 7), each = 7)))
  level <- plot(step)$layers[[1]]$data
  expect_equal(level$xmin, c(2001, 2007.5))
  expect_equal(level$xmax, c(2007.5, 2014))
  bend <- field_patterns(pattern_papers(20 + abs(-7:6)))
  hinge <- plot(bend, type = "regimes")$layers[[1]]$data
  expect_equal(hinge$xmin, c(2001, 2008))
  expect_equal(hinge$xmax, c(2008, 2014))
  states <- plot(bend, type = "states", drop = 2005)$layers[[1]]$data
  expect_equal(states$band, c("down", "down", "up"))
  expect_equal(states$xmin, c(2001, 2006, 2008))
  expect_equal(states$xmax, c(2004, 2008, 2014))
  none <- field_patterns(pattern_papers(1:10), motif = "down down")
  expect_false(any(vapply(plot(none)$layers, \(l) inherits(l$geom, "GeomRect"), logical(1))))
})

test_that("local phases use full windows and distinguish a reversal from a plateau", {
  x <- field_patterns(pattern_papers(c(2, 4, 6, 2, 2, 2, 1)), tolerance = 0.5)
  expect_equal(x$years$phase, c("ascending", "ascending", "fluctuating", "descending",
                                "flat", "flat", "flat"))
  five <- field_patterns(pattern_papers(c(2, 4, 6, 2, 2, 2, 1)), tolerance = 0.5, window = 5)
  expect_equal(five$years$phase[1:3], rep("fluctuating", 3))
  expect_equal(x$patterns, five$patterns)
  expect_equal(x$motifs, five$motifs)
  expect_error(field_patterns(pattern_papers(1:10), window = 4), "odd")
  expect_error(field_patterns(pattern_papers(1:10), window = 1), "window")
  expect_equal(field_patterns(pattern_papers(1:2))$years$phase, rep("unclassified", 2))
  expect_equal(field_patterns(pattern_papers(1:5), tolerance = 1)$years$phase, rep("flat", 5))
})

test_that("phase panels follow observed data, split at gaps and only show present phases", {
  x <- field_patterns(pattern_papers(1:9), drop = 2005)
  p <- plot(x, type = "phases")
  expect_equal(p$theme$legend.position, "right")
  expect_equal(p$layers[[1]]$data$xmin, c(2001, 2006))
  expect_equal(p$layers[[1]]$data$xmax, c(2004, 2009))
  expect_equal(p$layers[[2]]$aes_params$colour, "black")
  expect_equal(length(unique(p$layers[[2]]$data$path)), 2)
  expect_equal(p$layers[[2]]$data$value, x$years$value)
  t <- type_trends(learning_analytics, burn_in = "10%")
  a <- field_patterns(t, measure = "percent", tolerance = 1)
  separate <- plot(a, type = "phases", combined = FALSE)
  expect_named(separate, a$patterns$name)
  expect_silent(built <- ggplot2::ggplot_build(separate[[1]]))
  expect_equal(built$plot$scales$get_scales("fill")$get_limits(), c("ascending", "descending", "flat"))
  expect_setequal(separate[[3]]$layers[[1]]$data$band, c("ascending", "descending", "flat", "fluctuating"))
  expect_silent(ggplot2::ggplot_build(plot(field_patterns(data.frame(PY = 2010)), type = "phases")))
})
