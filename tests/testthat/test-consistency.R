# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# The arguments the functions share are respected by each of them.

audit_papers <- function() {
  data.frame(id = sprintf("p%02d", 1:24), year = rep(2018:2023, each = 4),
             authors = rep(c("Kim J.; Lee A.", "Lee A.", "Cho M.; Kim J.", "Park S."), 6),
             keywords = rep(c("MOOC; AI", "AI", "moocs", "LMS; ai"), 6), source = rep(c("J One", "J Two"), 12),
             citations = rep(c(4, 0, 9, 1, 2, 3), 4), title = sprintf("Paper %d", 1:24),
             references = rep(c("Smith J, 2001, J A, V1, P1; Lee K, 2005, J B, V2, P9",
                                "Lee K, 2005, J B, V2, P9; Diaz M, 2010, J C, V3, P4",
                                "Smith J, 2001, J A, V1, P1; Diaz M, 2010, J C, V3, P4; Roy P, 2015, J D, V4, P7",
                                "Roy P, 2015, J D, V4, P7"), 6), stringsAsFactors = FALSE)
}
calm <- function(code) suppressWarnings(suppressMessages(code))

test_that("`drop` reads the years in the column the verb reads them in", {
  papers <- audit_papers()
  papers$alternate <- rev(papers$year)
  dropped <- calm(field_production(papers, year = "alternate", drop = 2020))
  by_hand <- calm(field_production(subset(papers, alternate != 2020), year = "alternate"))
  expect_equal(as.data.frame(dropped), as.data.frame(by_hand))
  expect_false(2020 %in% as.data.frame(dropped)$year)
  # The column of the verb alone is needed: the data may have no `year`.
  only <- papers[setdiff(names(papers), "year")]
  expect_equal(as.data.frame(calm(field_production(only, year = "alternate", drop = 2020))), as.data.frame(by_hand))
  expect_identical(.bb_drop_column(papers, FALSE, "alternate"), "alternate")
  expect_identical(.bb_drop_column(papers, FALSE, "PY"), "year")
  expect_identical(.bb_drop_column(papers, TRUE, "alternate"), "citing_year")
  expect_error(.bb_drop_column(papers, FALSE, "absent"), class = "scientometrics_bad_input")
})

test_that("a year to drop is a finite whole year", {
  papers <- audit_papers()
  expect_error(.bb_drop(papers, Inf), class = "scientometrics_bad_input")
  expect_error(calm(data_long(papers, field = "keywords", drop = Inf)), class = "scientometrics_bad_input")
})

test_that("plot() of a subject gives each argument to the figures that take it and keeps the others", {
  papers <- audit_papers()
  both <- calm(field(papers, analysis = c("production", "trends"), references = FALSE))
  drawn <- calm(plot(both, span = c(2019, 2021), measure = "papers"))
  # `measure` is of the trends alone; the production keeps the years asked for.
  expect_equal(range(drawn$production$data$year), c(2019, 2021))
  expect_message(calm_warnings <- suppressWarnings(plot(both, span = c(2019, 2021), measure = "papers")), "measure")
  # A wrong value of a shared argument is an error of the call, not a figure drawn without it.
  expect_error(calm(plot(both, combined = "bad")), class = "scientometrics_bad_input")
  expect_error(calm(plot(both, drop = "2020")), class = "scientometrics_bad_input")
  expect_error(calm(plot(both, n = 2.5)), class = "scientometrics_bad_input")
  expect_error(calm(plot(both, nonsense = 1)), class = "scientometrics_bad_input")
  expect_error(calm(plot(both, 2020)), class = "scientometrics_bad_input")
  expect_error(plot(calm(field_production(papers)), nonsense = 1), class = "scientometrics_bad_input")
})

test_that("years of a figure are chosen in the table it is drawn from", {
  papers <- audit_papers()
  ranking <- calm(keyword_descriptives(papers))
  # A table by year beside a ranking does not make the ranking a figure by year.
  beside <- ranking
  beside$yearly <- data.frame(year = 2018:2023, papers = 4)
  expect_error(.bb_years_drawn(beside, c(2019, 2021), NULL), class = "scientometrics_bad_input")
  yearly <- calm(field_production(papers))
  expect_error(.bb_years_drawn(yearly, c(2030, 2040), NULL), class = "scientometrics_bad_input")
  expect_error(.bb_years_drawn(yearly, "2020", NULL), class = "scientometrics_bad_input")
  expect_error(.bb_years_drawn(yearly, NULL, Inf), class = "scientometrics_bad_input")
  expect_equal(as.data.frame(.bb_years_drawn(yearly, c(2019, 2022), 2020))$year, c(2019, 2021, 2022))
})

test_that("a ranking by period of more entries than one column holds is drawn", {
  many <- data.frame(year = rep(c(2018, 2021), each = 60),
                     keywords = vapply(1:120, \(i) paste(sprintf("term %02d", 1 + (i + 0:44) %% 50), collapse = "; "), character(1)))
  by_period <- calm(keyword_descriptives(many, every = 3, n = 45))
  figure <- calm(plot(by_period))
  expect_s3_class(figure, "ggplot")
  built <- ggplot2::ggplot_build(figure)
  expect_identical(length(unique(built$layout$layout$PANEL)), 2L)
  expect_s3_class(calm(plot(by_period, combined = FALSE)), "scientometrics_figures")
})

test_that("a choice outside the choices of an argument is refused with the class of the package", {
  papers <- audit_papers()
  expect_error(calm(data_clean(papers, output = "bogus")), class = "scientometrics_bad_input")
  expect_error(calm(data_long(papers, field = "bogus")), class = "scientometrics_bad_input")
  chooser <- function(kind = c("first", "second")) .bb_arg(kind)
  expect_identical(chooser(), "first")
  expect_identical(chooser("sec"), "second")
  expect_error(chooser("third"), class = "scientometrics_bad_input")
  expect_error(chooser("third"), "kind")
})

test_that("the reference verbs count from `cited` what they count from the table alone", {
  papers <- audit_papers()
  bare <- papers[setdiff(names(papers), "references")]
  cited <- calm(reference_extract(papers, id = "id"))
  expect_equal(as.data.frame(calm(reference_age(bare, cited = cited))), as.data.frame(calm(reference_age(cited))))
  expect_equal(as.data.frame(calm(reference_concentration(bare, cited = cited))),
               as.data.frame(calm(reference_concentration(cited))))
  # The papers of `data` alone: those left out take their references with them.
  some <- subset(bare, year <= 2020)
  expect_equal(as.data.frame(calm(reference_age(some, cited = cited))),
               as.data.frame(calm(reference_age(cited, span = c(NA, 2020)))))
  expect_equal(as.data.frame(calm(reference_age(bare, cited = cited, drop = 2023))),
               as.data.frame(calm(reference_age(cited, span = c(NA, 2022)))))
  verbs <- c("reference_age", "reference_bursts", "reference_concentration", "reference_periods", "reference_survival",
             "reference_trajectories", "reference_turnover", "reference_ranking", "reference_years")
  expect_true(all(vapply(verbs, \(verb) "cited" %in% names(formals(get(verb))), logical(1))))
  expect_error(reference_age(bare, cited = papers), class = "scientometrics_bad_input")
  expect_error(reference_age(papers, cited = cited), class = "scientometrics_bad_input")
  expect_error(reference_age(cited, cited = cited), class = "scientometrics_bad_input")
  expect_error(reference_age(bare[setdiff(names(bare), "id")], cited = cited), class = "scientometrics_bad_input")
  elsewhere <- transform(bare, id = paste0("q", id))
  expect_error(reference_age(elsewhere, cited = cited), class = "scientometrics_bad_input")
  expect_error(reference_age(bare, cited = calm(reference_extract(papers))), class = "scientometrics_bad_input")
})

test_that("references() gives `cited` to every analysis it runs", {
  papers <- audit_papers()
  bare <- papers[setdiff(names(papers), "references")]
  cited <- calm(reference_extract(papers, id = "id"))
  from_papers <- calm(references(papers, analysis = c("ranking", "age", "concentration")))
  from_table <- calm(references(bare, analysis = c("ranking", "age", "concentration"), cited = cited))
  expect_identical(names(from_table), names(from_papers))
  expect_equal(as.data.frame(from_table$age), as.data.frame(from_papers$age))
})

test_that("networks of several periods are drawn when asked and are a set of networks", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  papers <- audit_papers()
  periods <- calm(networks(papers, network = "authors", window = 3, measures = NULL))
  expect_s3_class(periods, "scientometrics_networks")
  expect_true(all(vapply(periods, inherits, logical(1), what = "scientometrics_network")))
  expect_output(print(periods), "Networks of")
  drawn <- 0L
  local_mocked_bindings(plot_network = function(...) drawn <<- drawn + 1L)
  calm(networks(papers, network = "authors", window = 3, measures = NULL, plot = TRUE))
  expect_identical(drawn, length(periods))
})

test_that("networks() refuses a kind of node it has not, and `cited` for several kinds", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  papers <- audit_papers()
  expect_error(calm(networks(papers, network = "bogus")), class = "scientometrics_bad_input")
  expect_error(calm(networks(papers, network = c("authors", "keywords"), cited = 42)), class = "scientometrics_bad_input")
})

test_that("network_measures() refuses what chooses among papers on a network already built", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  links <- structure(data.frame(from = c("A", "A", "B"), to = c("B", "C", "C"), weight = c(2, 1, 1), count = c(2, 1, 1)),
                     class = c("bibnets_network", "data.frame"))
  expect_s3_class(calm(network_measures(links, seed = 1)), "scientometrics_result")
  expect_error(calm(network_measures(links, n = 2, seed = 1)), class = "scientometrics_bad_input")
  expect_error(calm(network_measures(links, span = c(2019, 2020), seed = 1)), class = "scientometrics_bad_input")
  expect_error(calm(network_measures(links, remove = "A", seed = 1)), class = "scientometrics_bad_input")
})

test_that("the overview of a corpus prints one line for each leading paper and entry", {
  skip_on_cran()
  papers <- audit_papers()
  overview <- calm(data_descriptives(papers, references = FALSE, seed = 1))
  printed <- utils::capture.output(print(overview, n = 2))
  expect_true(any(grepl("Authors: 2 of 4", printed, fixed = TRUE)))
  expect_true(any(grepl("^Keywords: 2 of 4", printed)))
  # No line is wider than a page: the rankings are not printed as wide tables.
  expect_lte(max(nchar(printed[-length(printed)])), 100L)
  # Hand count: Lee A. is on 12 papers of 24, with 6 papers of 4 citations, 6 of 0... the first line of Authors.
  lines <- .bb_overview_lines(data.frame(name = c("Lee A.", "Kim J."), papers = c(12, 12), percent_papers = c(50, 50),
                                         citations = c(1200, 30), h_index = c(3, 2)), "authors", 1)
  expect_length(lines, 2L)
  expect_match(lines[[1L]], "Authors: 1 of 2", fixed = TRUE)
  expect_match(lines[[2L]], "Lee A\\. +12 +50\\.0 +1,200 +3$")
  expect_identical(.bb_overview_lines(data.frame(other = 1), "authors", 5), character())
  expect_error(print(overview, n = 2.5), class = "scientometrics_bad_input")
  expect_error(print(overview, detailed = NA), class = "scientometrics_bad_input")
  expect_gt(length(utils::capture.output(print(overview, detailed = TRUE))), length(printed))
})

test_that("the overview draws the leading entries of every field in one figure, or one figure each", {
  skip_on_cran()
  papers <- audit_papers()
  overview <- calm(data_descriptives(papers, references = FALSE, seed = 1))
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  figures <- calm(plot(overview, n = 2))
  expect_s3_class(figures, "scientometrics_figures")
  expect_true(all(c("production", "leaders") %in% names(figures)))
  leaders <- figures$leaders$data
  # At most `n` bars in each panel, and the papers of an entry are those of its ranking.
  expect_true(all(table(leaders$field) <= 2L))
  authors <- as.data.frame(unclass(unclass(overview)$authors)[[1L]])
  expect_equal(leaders$papers[leaders$field == "Authors"], authors$papers[1:2])
  apart <- calm(plot(overview, combined = FALSE, n = 2))
  expect_s3_class(apart$leaders, "scientometrics_figures")
  expect_identical(names(apart$leaders), levels(leaders$field))
  expect_null(.bb_overview_leaders(list(authors = data.frame(other = 1)), 5))
  expect_error(plot(overview, combined = "no"), class = "scientometrics_bad_input")
  expect_error(plot(overview, n = 2.5), class = "scientometrics_bad_input")
})

test_that("one rule says which years are inside a span, for every verb", {
  expect_identical(.bb_span_inside(c(2019, 2020, 2021, NA), c(2020, 2021)), c(FALSE, TRUE, TRUE, FALSE))
  expect_identical(.bb_span_inside(c(2019, 2020, NA), NULL), c(TRUE, TRUE, TRUE))
  expect_identical(.bb_span_inside(c(2019, 2020, 2025), c(NA, 2020)), c(TRUE, TRUE, FALSE))
  expect_identical(.bb_span_inside(c(2019, 2025), c(2020, NA)), c(FALSE, TRUE))
  # A year within rounding of a whole year is that year: at an end of the span it is in.
  expect_identical(.bb_span_inside(c(2021 - 1e-10, 2020.5, 2025 + 1e-10), c(2021, 2025)), c(TRUE, FALSE, TRUE))
  papers <- audit_papers()
  nudged <- transform(papers, year = year - 1e-10)
  expect_equal(nrow(.bb_span(.bb_check(nudged), c(2021, 2023))), nrow(.bb_span(.bb_check(papers), c(2021, 2023))))
  expect_equal(as.data.frame(calm(authorship_trends(nudged, span = c(2019, 2023))))$value,
               as.data.frame(calm(authorship_trends(papers, span = c(2019, 2023))))$value)
  expect_identical(nrow(calm(reference_extract(nudged, span = c(2021, 2023)))$references),
                   nrow(calm(reference_extract(papers, span = c(2021, 2023)))$references))
})

test_that("a span whose papers have no reference is named, where other years have references", {
  papers <- audit_papers()
  papers$references[papers$year >= 2022] <- NA
  expect_error(calm(reference_extract(papers, span = c(2022, 2023))), "span", class = "scientometrics_bad_input")
  expect_error(calm(reference_age(papers, span = c(2022, 2023))), "span", class = "scientometrics_bad_input")
  expect_s3_class(calm(reference_extract(papers, span = c(2020, 2023))), "scientometrics_result")
})

test_that("references of `cited` left out are said for the papers of the span, and not for those outside it", {
  papers <- audit_papers()
  bare <- .bb_check(papers[setdiff(names(papers), "references")])
  cited <- calm(reference_extract(papers, id = "id"))
  # Every paper of the span is in the data: nothing is said of the papers outside it.
  expect_no_message(.bb_cited(bare, cited, "verb", span = c(2020, 2021)))
  # A paper of the span is missing from the data: its references are said.
  fewer <- bare[bare$id != "p09", , drop = FALSE]
  expect_message(.bb_cited(fewer, cited, "verb", span = c(2020, 2021)), "not in `data`")
  expect_message(.bb_cited(fewer, cited, "verb"), "not in `data`")
})
