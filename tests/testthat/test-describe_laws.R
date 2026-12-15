# Laws, indices, collaboration and growth against hand-computed values, their
# errors by class, and invariants. Each corpus is small enough to count by hand.

# ---- .distribution() --------------------------------------------------------------

test_that(".distribution() gives each value's count and the quantiles of stats::quantile()", {
  papers <- data.frame(AU = c("A;B", "A", "A;C", "D"), TC = c(5, 0, 2, NA))
  # Authors: A 3 papers, B, C and D 1 each -> value 1 three times, value 3 once.
  spread <- .distribution(papers, what = "authors")
  main <- get_results(spread, "distribution")
  expect_identical(main$value, c(1L, 3L))
  expect_identical(main$count, c(3L, 1L))
  expect_equal(main$percent, c(75, 25))
  statistics <- get_results(spread, "summary")
  value <- stats::setNames(statistics$value, statistics$measure)
  # Values 1, 1, 1, 3: mean 1.5, sd 1, type-7 quantiles q75 = 1.5, p90 = 2.4.
  expect_equal(value[c("n", "mean", "sd", "median", "q25", "q75", "p90", "p99", "max")],
               c(n = 4, mean = 1.5, sd = 1, median = 1, q25 = 1, q75 = 1.5, p90 = 2.4, p99 = 2.94, max = 3))
  # Citations 5, 0, 2 (one missing, left out with a message): mean 7 / 3, q75 3.5.
  expect_message(cited <- .distribution(papers, what = "citations"), "1 papers without a citation count")
  cited_values <- get_results(cited, "summary")
  expect_equal(subset(cited_values, measure %in% c("n", "mean", "q75"))$value, c(3, 7 / 3, 3.5))
})

test_that(".distribution() refuses bad input by class", {
  papers <- data.frame(AU = c("A;B", "A"), TC = c(1, 2))
  expect_error(.distribution(papers, what = "nothing"), class = "scientometrics_bad_input")
  expect_error(.distribution(papers, column = "AU"), class = "scientometrics_bad_input")
  expect_error(.distribution(papers, what = "citations", remove = "A"), class = "scientometrics_bad_input")
  expect_error(.distribution(data.frame(AU = "A"), what = "citations"), class = "scientometrics_bad_input")
  expect_error(.distribution("papers", what = "authors"), class = "scientometrics_bad_input")
})

test_that(".distribution() does not depend on the order of the papers, and its shares add to 100", {
  papers <- data.frame(AU = c("A;B", "A", "A;C", "D;B", "E"), TC = c(5, 0, 2, 7, 1))
  forward <- .distribution(papers, what = "authors")
  backward <- .distribution(papers[rev(seq_len(nrow(papers))), ], what = "authors")
  expect_identical(get_results(forward), get_results(backward))
  main <- get_results(forward, "distribution")
  expect_equal(sum(main$percent), 100)
  expect_equal(main$cumulative_percent[nrow(main)], 100)
  # The counts add to the number of distinct authors.
  expect_identical(sum(main$count), 5L)
})

# ---- authorship_lotka() -------------------------------------------------------------------

test_that("authorship_lotka() fits the log-log line and the maximum-likelihood exponent", {
  skip_on_cran()
  # Authors: A 3 papers, B, C and D 1 each. Proportions 3/4 at x = 1 and 1/4 at x = 3:
  # the line through log10(3/4) and log10(1/4) has slope log10(1/3) / log10(3) = -1.
  law <- authorship_lotka(data.frame(AU = c("A;B", "A", "A;C", "D")), seed = 1)
  main <- get_results(law, "lotka")
  expect_identical(main$papers_written, c(1L, 3L))
  expect_identical(main$authors, c(3L, 1L))
  # Lotka with beta = 2: 0.75 * c(1, 1/9), rescaled to sum to 1 -> 0.9 and 0.1.
  expect_equal(main$theoretical, c(0.9, 0.1))
  expect_equal(main$fitted, c(0.75, 0.25))
  fit <- get_results(law, "fit")
  value <- stats::setNames(fit$value, fit$measure)
  expect_equal(value[["beta"]], 1)
  expect_equal(value[["constant"]], 0.75)
  expect_equal(value[["r_squared"]], 1)
  # The likelihood -4 log zeta(a) - a log 3, maximised with a zeta summed to a million terms.
  zeta <- \(a) sum(seq_len(1e6)^-a) + 1e6^(1 - a) / (a - 1)
  best <- stats::optimize(\(a) -4 * log(zeta(a)) - a * log(3), c(1.01, 20), maximum = TRUE, tol = 1e-10)
  expect_equal(value[["beta_mle"]], best$maximum, tolerance = 1e-6)
  expect_equal(value[["beta_mle"]], 2.541526, tolerance = 1e-6)
})

test_that("authorship_lotka() refuses bad input by class", {
  papers <- data.frame(AU = c("A;B", "A", "A;C", "D"))
  expect_error(authorship_lotka(papers, conf_level = 1, seed = 1), class = "scientometrics_bad_input")
  expect_error(authorship_lotka(papers, conf_level = NA_real_, seed = 1), class = "scientometrics_bad_input")
  expect_error(authorship_lotka(papers, sep = c(";", ","), seed = 1), class = "scientometrics_bad_input")
  expect_error(authorship_lotka(data.frame(SO = "A"), seed = 1), class = "scientometrics_bad_input")
})

test_that("authorship_lotka() does not depend on the order of the papers, and its shares add to 1", {
  skip_on_cran()
  papers <- data.frame(AU = c("A;B", "A", "A;C", "D", "B;E", "A;B"))
  law <- authorship_lotka(papers, seed = 1)
  expect_identical(get_results(law), get_results(authorship_lotka(papers[rev(seq_len(nrow(papers))), , drop = FALSE], seed = 1)))
  main <- get_results(law, "lotka")
  expect_equal(c(sum(main$proportion), sum(main$theoretical), sum(main$fitted)), c(1, 1, 1))
  fit <- get_results(law, "fit")
  mle <- \(table, measure) table$value[table$measure == measure]
  expect_lt(mle(fit, "beta_mle_low"), mle(fit, "beta_mle"))
  expect_gt(mle(fit, "beta_mle_high"), mle(fit, "beta_mle"))
  # A wider interval at a higher level.
  wider <- get_results(authorship_lotka(papers, conf_level = 0.99, seed = 1), "fit")
  expect_gt(mle(wider, "beta_mle_high") - mle(wider, "beta_mle_low"), mle(fit, "beta_mle_high") - mle(fit, "beta_mle_low"))
})

# ---- source_bradford() -------------------------------------------------------------------

test_that("source_bradford() cuts the zones where the running sum passes a third", {
  # 12 papers: 4, 3, 2, 1, 1, 1. The running sum 4 equals a third and does not end
  # zone 1, so it ends at the second source (7); zone 2 ends where 9 passes 8.
  papers <- data.frame(SO = c(rep("A", 4), rep("B", 3), rep("C", 2), "D", "E", "F"))
  core <- source_bradford(papers)
  main <- get_results(core, "sources")
  expect_identical(main$cumulative_papers, c(4, 7, 9, 10, 11, 12))
  expect_identical(main$zone, c("Zone 1", "Zone 1", "Zone 2", "Zone 3", "Zone 3", "Zone 3"))
  zones <- get_results(core, "zones")
  expect_identical(zones$sources, c(2L, 1L, 3L))
  expect_equal(zones$papers, c(7, 2, 3))
  fit <- get_results(core, "fit")
  value <- stats::setNames(fit$value, fit$measure)
  # k: the mean of 1 / 2 and 3 / 1.
  expect_equal(value[["multiplier"]], (1 / 2 + 3 / 1) / 2)
  line <- stats::lm(c(4, 7, 9, 10, 11, 12) ~ log(1:6))
  expect_equal(unname(value[c("intercept", "slope")]), unname(stats::coef(line)))
  expect_equal(value[["r_squared"]], summary(line)$r.squared)
})

test_that("source_bradford() refuses bad input by class", {
  expect_error(source_bradford(data.frame(AU = c("A", "B"))), class = "scientometrics_bad_input")
  expect_error(source_bradford(data.frame(SO = c("A", NA, "A"))), class = "scientometrics_bad_input")
  expect_error(source_bradford(list(SO = c("A", "B"))), class = "scientometrics_bad_input")
})

test_that("source_bradford() does not depend on the order of the papers, and its zones hold everything", {
  papers <- data.frame(SO = c("B", "A", "A", "B", "C", "D", "A", "E", "C", "A"))
  core <- source_bradford(papers)
  expect_identical(get_results(core), get_results(source_bradford(papers[rev(seq_len(nrow(papers))), , drop = FALSE])))
  zones <- get_results(core, "zones")
  expect_identical(sum(zones$sources), 5L)
  expect_equal(sum(zones$papers), 10)
  expect_equal(sum(zones$percent_papers), 100)
  expect_equal(sum(zones$percent_sources), 100)
  # Ties in papers are ranked in alphabetical order.
  expect_identical(get_results(core, "sources")$source, c("A", "B", "C", "D", "E"))
})

# ---- .hindex() ---------------------------------------------------------------------

hindex_papers <- function() {
  data.frame(AU = c("X;Y", "X", "X;Y;Z", "X", "Z"), TC = c(10, 1, 1, 0, 3), PY = c(2018, 2020, 2021, 2022, 2022),
             SO = c("J1", "J1", "J2", "J1", "J2"), stringsAsFactors = FALSE)
}

test_that(".hindex() follows Hirsch, Egghe and Koltun and Hafner on a hand count", {
  indices <- get_results(.hindex(hindex_papers(), current_year = 2025), "hindex")
  x <- subset(indices, name == "X")
  # X: 10, 1, 1, 0 -> h = 1 (the second paper has 1 < 2); g = 3 (10 >= 1, 11 >= 4, 12 >= 9, 12 < 16);
  # m = 1 / (2025 - 2018 + 1); i10 = 1; per author 5, 1, 1/3, 0 -> h_frac = 1.
  expect_identical(c(x$h_index, x$g_index, x$i10_index, x$h_frac), c(1L, 3L, 1L, 1L))
  expect_equal(c(x$m_index, x$citations, x$papers, x$first_year), c(1 / 8, 12, 4, 2018))
  # Y: 10, 1 -> h = 1, g = 2. Z: 3, 1 -> h = 1, g = 2 (4 >= 4); first paper 2021 -> m = 1 / 5.
  y <- subset(indices, name == "Y")
  z <- subset(indices, name == "Z")
  expect_identical(c(y$h_index, y$g_index, z$h_index, z$g_index), c(1L, 2L, 1L, 2L))
  expect_equal(z$m_index, 1 / 5)
  # Sources: J1 10, 1, 0 -> h 1, g 3; J2 3, 1 -> h 1, g 2.
  sources <- get_results(.hindex(hindex_papers(), what = "sources", current_year = 2025), "hindex")
  expect_identical(sources$name, c("J1", "J2"))
  expect_identical(c(sources$h_index, sources$g_index), c(1L, 1L, 3L, 2L))
  # As first author, X has papers 1 and 3 (10 and 1 citations): h 1, g 2.
  first <- get_results(.hindex(hindex_papers(), position = "first", current_year = 2025), "hindex")
  expect_identical(first$name, "X")
  expect_equal(c(first$h_index, first$g_index, first$citations), c(1, 2, 11))
  # Y is the middle author of paper 3, which has 1 of Y's 11 citations.
  places <- get_results(.hindex(hindex_papers(), position = "compared", current_year = 2025), "position")
  middle <- subset(places, name == "Y" & position == "middle")
  expect_equal(c(middle$papers, middle$citations, middle$percent_citations), c(1, 1, 100 / 11))
})

test_that(".hindex() refuses bad input by class", {
  papers <- hindex_papers()
  expect_error(.hindex(subset(papers, select = -TC)), class = "scientometrics_bad_input")
  expect_error(.hindex(subset(papers, select = -PY)), class = "scientometrics_bad_input")
  expect_error(.hindex(papers, n = -1), class = "scientometrics_bad_input")
  expect_error(.hindex(papers, current_year = 2025.5), class = "scientometrics_bad_input")
  expect_error(.hindex(papers, what = "sources", gender = "female"), class = "scientometrics_bad_input")
  expect_error(.hindex(papers, what = "sources", position = "first"), class = "scientometrics_bad_input")
  expect_error(.hindex(papers, position = "front"), class = "scientometrics_bad_input")
  expect_error(.hindex(papers, gender = "compared"), class = "scientometrics_bad_input")
})

test_that(".hindex() does not depend on the order of the papers, and h never exceeds g or the papers", {
  papers <- hindex_papers()
  forward <- get_results(.hindex(papers, current_year = 2025), "hindex")
  backward <- get_results(.hindex(papers[rev(seq_len(nrow(papers))), ], current_year = 2025), "hindex")
  expect_identical(forward, backward)
  expect_true(all(forward$h_index <= forward$g_index))
  expect_true(all(forward$g_index <= forward$papers))
  expect_true(all(forward$h_frac <= forward$h_index))
  expect_true(all(forward$i10_index <= forward$papers))
})

# ---- authorship_collaboration() ----------------------------------------------------------------

collaboration_papers <- function() {
  data.frame(AU = c("A;B", "A", "C;D;E", "F", "B;C"), PY = c(2020, 2020, 2021, 2021, 2021))
}

test_that("authorship_collaboration() follows Subramanyam, Ajiferuke et al. and Savanur and Srikanth", {
  table <- get_results(authorship_collaboration(collaboration_papers()), "collaboration")
  expect_identical(table$period, c("all", "2020", "2021"))
  all_years <- subset(table, period == "all")
  # Authors per paper 2, 1, 3, 1, 2: three of five papers multi-authored.
  expect_identical(c(all_years$papers, all_years$single_authored, all_years$multi_authored, all_years$authors),
                   c(5L, 2L, 3L, 6L))
  expect_equal(all_years$authors_per_paper, 9 / 5)
  expect_equal(all_years$degree_of_collaboration, 3 / 5)
  # CC = 1 - (1/2 + 1 + 1/3 + 1 + 1/2) / 5 = 1/3; MCC = CC * 6 / 5.
  expect_equal(all_years$collaboration_coefficient, 1 / 3)
  expect_equal(all_years$modified_coefficient, (1 / 3) * 6 / 5)
  # Six authors less the two of single-authored papers (A, F), over three multi-authored papers.
  expect_equal(all_years$collaboration_index, (6 - 2) / 3)
  # 2020: papers of 2 and 1 authors, authors A and B: CC 1/4, MCC 1/4 * 2 / 1.
  in_2020 <- subset(table, period == "2020")
  expect_equal(c(in_2020$collaboration_coefficient, in_2020$modified_coefficient), c(1 / 4, 1 / 2))
})

test_that("authorship_collaboration() refuses bad input by class", {
  expect_error(authorship_collaboration(data.frame(PY = 2020)), class = "scientometrics_bad_input")
  expect_error(authorship_collaboration(collaboration_papers(), sep = c(";", ",")), class = "scientometrics_bad_input")
  expect_error(authorship_collaboration("papers"), class = "scientometrics_bad_input")
})

test_that("authorship_collaboration() does not depend on the order of the papers, and its counts agree", {
  papers <- collaboration_papers()
  table <- get_results(authorship_collaboration(papers), "collaboration")
  expect_identical(table, get_results(authorship_collaboration(papers[rev(seq_len(nrow(papers))), ]), "collaboration"))
  expect_identical(table$single_authored + table$multi_authored, table$papers)
  expect_true(all(table$degree_of_collaboration >= 0 & table$degree_of_collaboration <= 1))
  # The papers of the years add to those of the whole corpus.
  expect_identical(sum(subset(table, period != "all")$papers), subset(table, period == "all")$papers)
  # Without a year column, only the row for the whole corpus.
  expect_identical(get_results(authorship_collaboration(papers, year = NULL), "collaboration")$period, "all")
})

# ---- field_growth() -----------------------------------------------------------------------

test_that("field_growth() gives the rate, doubling time, CAGR and mean change of a doubling series", {
  # 1, 2, 4, 8 papers: exactly 100% a year, doubling every year.
  measures <- get_results(field_growth(data.frame(PY = rep(2020:2023, times = c(1, 2, 4, 8)))), "growth")
  value <- stats::setNames(measures$value, measures$measure)
  expect_equal(value[["growth_percent_per_year"]], 100, tolerance = 1e-8)
  expect_equal(value[["doubling_time_years"]], 1, tolerance = 1e-8)
  expect_equal(value[["cagr_percent"]], 100)
  expect_equal(value[["average_growth_percent"]], 100)
  expect_equal(c(value[["years"]], value[["papers"]]), c(4, 15))
})

test_that("field_growth() reproduces a quasi-Poisson fit and the simpler rates by hand", {
  counts <- c(3, 5, 4, 9, 2)
  years <- 2020:2024
  grown <- field_growth(data.frame(PY = rep(years, times = counts)))
  measures <- get_results(grown, "growth")
  value <- stats::setNames(measures$value, measures$measure)
  model <- stats::glm(counts ~ years, family = stats::quasipoisson())
  slope <- stats::coef(model)[[2]]
  reach <- stats::qt(0.975, df = 3) * summary(model)$coefficients[2, 2]
  rate <- subset(measures, measure == "growth_percent_per_year")
  expect_equal(c(rate$value, rate$conf_low, rate$conf_high), 100 * (exp(slope + c(0, -reach, reach)) - 1))
  expect_equal(value[["doubling_time_years"]], log(2) / slope)
  expect_equal(value[["dispersion"]], summary(model)$dispersion)
  # CAGR: (2 / 3)^(1 / 4) - 1 = -9.64%; the mean of 66.67, -20, 125 and -77.78 is 23.47.
  expect_equal(value[["cagr_percent"]], -9.64)
  expect_equal(value[["average_growth_percent"]], mean(100 * (counts[-1] / counts[-5] - 1)))
  # Without the last year: four years, 21 papers.
  trimmed <- get_results(field_growth(data.frame(PY = rep(years, times = counts)), drop_last = TRUE), "growth")
  expect_equal(subset(trimmed, measure %in% c("years", "papers"))$value, c(4, 21))
})

test_that("field_growth() refuses bad input by class", {
  papers <- data.frame(PY = rep(2020:2023, times = c(1, 2, 4, 8)))
  expect_error(field_growth(papers, drop_last = NA), class = "scientometrics_bad_input")
  expect_error(field_growth(papers, conf_level = 2), class = "scientometrics_bad_input")
  expect_error(field_growth(papers, year = "YEAR"), class = "scientometrics_bad_input")
  expect_error(field_growth(data.frame(PY = c(NA, NA))), class = "scientometrics_bad_input")
  # Three years, but two once the last is dropped.
  expect_error(field_growth(data.frame(PY = c(2020, 2021, 2022)), drop_last = TRUE), class = "scientometrics_bad_input")
})

test_that("field_growth() does not depend on the order of the papers, and the fit keeps the total", {
  papers <- data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))
  grown <- field_growth(papers)
  shuffled <- field_growth(papers[rev(seq_len(nrow(papers))), , drop = FALSE])
  expect_identical(get_results(grown), get_results(shuffled))
  # A Poisson-type fit with an intercept gives fitted counts that add to the observed ones.
  curve <- get_results(grown, "fitted")
  expect_equal(sum(curve$fitted), sum(curve$papers))
  expect_identical(sum(curve$papers), 91L)
  # The interval of the rate holds the rate.
  rate <- subset(get_results(grown, "growth"), measure == "growth_percent_per_year")
  expect_true(rate$conf_low < rate$value && rate$value < rate$conf_high)
})

# ---- data_descriptives() and its methods ----------------------------------------------------------

analysis_papers <- function() {
  data.frame(
    AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P"),
    SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C"),
    PY = c(2020, 2020, 2021, 2022, 2022),
    TC = c(10, 0, 5, 2, 1),
    DE = c("CHATBOT; LEARNING", "CHATBOT", NA, "LEARNING; TUTORING", "CHATBOT"),
    stringsAsFactors = FALSE
  )
}

test_that("data_descriptives() holds the tables of its verbs, and its methods reach them", {
  skip_on_cran()
  expect_message(report <- data_descriptives(analysis_papers(), current_year = 2026, seed = 1), "2 table\\(s\\) left out")
  expect_s3_class(report, "scientometrics_analysis")
  expect_identical(names(report), c("corpus", "citations", "sources", "authors", "keywords"))
  expect_identical(as.data.frame(report, table = "lotka"), as.data.frame(authorship_lotka(analysis_papers(), seed = 1)))
  expect_identical(as.data.frame(report, table = "growth"), as.data.frame(field_growth(analysis_papers())))
  expect_identical(get_results(source_bradford(report)), get_results(source_bradford(analysis_papers())))
  # KIM J has four papers: the top of the ranking of authors.
  expect_identical(head(as.data.frame(report, table = "frequencies_authors"), 1)$papers, 4L)
  listed <- summary(report)
  expect_named(listed, c("part", "table", "result", "what", "rows", "title"))
  # One row per table; type = "all" adds the further tables of each.
  expect_identical(nrow(listed), 28L)
  expect_true(all(listed$table %in% names(get_results(report, type = "all"))))
  expect_s3_class(summary(report, "authors"), "scientometrics_tables")
  expect_identical(summary(report, authors), summary(report, "authors"))
  expect_output(printed <- withVisible(print(report)), "Analysis of 5 papers")
  expect_false(printed$visible)
})

test_that("data_descriptives() and its methods refuse bad input by class", {
  papers <- analysis_papers()
  expect_error(data_descriptives(papers, fields = "titles", seed = 1), class = "scientometrics_bad_input")
  expect_error(data_descriptives(papers, references = NA, seed = 1), class = "scientometrics_bad_input")
  expect_error(data_descriptives(papers, current_year = 2026.5, seed = 1), class = "scientometrics_bad_input")
  expect_error(data_descriptives(papers, every = 0, seed = 1), class = "scientometrics_bad_input")
  report <- suppressMessages(data_descriptives(papers, current_year = 2026, seed = 1))
  expect_error(summary(report, "nothing"), class = "scientometrics_bad_input")
  expect_error(as.data.frame(report, table = c("lotka", "bradford")), class = "scientometrics_bad_input")
  expect_error(print(report, detailed = NA), class = "scientometrics_bad_input")
  expect_error(plot(report, detailed = 2), class = "scientometrics_bad_input")
  expect_error(authorship_lotka(report, sep = ",", seed = 1), class = "scientometrics_bad_input")
})

test_that("data_descriptives() does not depend on the order of the papers", {
  skip_on_cran()
  papers <- analysis_papers()
  forward <- suppressMessages(data_descriptives(papers, current_year = 2026, seed = 1))
  backward <- suppressMessages(data_descriptives(papers[rev(seq_len(nrow(papers))), ], current_year = 2026, seed = 1))
  same <- c("lotka", "lotka_fit", "bradford", "bradford_zones", "collaboration", "growth", "growth_fitted",
            "hindex_authors", "distribution_authors")
  expect_identical(get_results(forward, type = "all")[same], get_results(backward, type = "all")[same])
})

# ---- plot_save() and print() of a set of figures ----------------------------------------

test_that("plot_save() sizes a figure as asked and refuses bad sizes by class", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"), PY = c(2020, 2020, 2021, 2022))
  top <- .frequencies(papers, what = "sources")
  file <- tempfile(fileext = ".png")
  on.exit(unlink(file), add = TRUE)
  saved <- plot_save(top, file, width = 100, dpi = 72)
  # Without a height, 0.62 of the width for a figure of one panel.
  expect_equal(c(saved$width_mm, saved$height_mm), c(100, 62))
  expect_true(file.exists(file))
  expect_identical(saved$figure, "top")
  expect_error(plot_save(top, tempfile(fileext = ".pdf"), dpi = 0), class = "scientometrics_bad_input")
  expect_error(plot_save(top, tempfile(fileext = ".pdf"), text_size = -1), class = "scientometrics_bad_input")
  expect_error(plot_save(top, c("a.pdf", "b.pdf")), class = "scientometrics_bad_input")
  report <- suppressMessages(data_descriptives(papers, current_year = 2026, seed = 1))
  expect_error(plot_save(report, tempfile(), type = "lines"), class = "scientometrics_bad_input")
})

test_that("print() of a set of figures draws each and returns the set invisibly", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(year = rep(2012:2021, each = 6), authors = "A; B",
                       keywords = rep(c("a; b", "b; c", "c; d"), 20))
  figures <- plot(field_trends(papers, references = FALSE), combined = FALSE)
  expect_s3_class(figures, "scientometrics_figures")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  printed <- withVisible(print(figures))
  expect_false(printed$visible)
  expect_identical(printed$value, figures)
})
