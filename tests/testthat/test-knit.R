# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

skip_if_not_installed("knitr")

knit_papers <- function() {
  data.frame(AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P"),
             SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C"),
             PY = c(2020, 2020, 2021, 2022, 2022), TC = c(10, 0, 5, 2, 1),
             DE = c("CHATBOT; LEARNING", "CHATBOT", NA, "LEARNING; TUTORING", "CHATBOT"))
}

test_that("in a document a result is HTML tables, one per data frame, with no console text", {
  shown <- knitr::knit_print(suppressMessages(.describe(knit_papers(), current_year = 2026)))
  expect_s3_class(shown, "knit_asis")
  expect_match(shown, "<table", fixed = TRUE)
  expect_false(grepl("##", shown, fixed = TRUE))
  # The corpus summary keeps its sections and writes years plainly and counts with separators.
  expect_match(shown, ">\\s*Corpus\\s*<")
  expect_match(shown, ">\\s*2020\\s*<")
  # A ranking: one table, its title above it.
  ranked <- knitr::knit_print(suppressMessages(.describe(knit_papers(), "authors", n = 3)))
  expect_equal(lengths(regmatches(ranked, gregexpr("<table", ranked, fixed = TRUE))), 1L)
  expect_match(ranked, "<strong>Authors: 3 of", fixed = TRUE)
})

test_that("a long table shows its first rows and says how many there are", {
  long <- data.frame(PY = 2000:2049)
  fitted <- knitr::knit_print(field_growth(long), n = 5)
  expect_match(fitted, "Papers per year, observed and fitted", fixed = TRUE)
  table <- .kn_table(data.frame(x = 1:30), "Thirty", n = 5)
  expect_match(paste(table, collapse = ""), "5 of 30 rows shown", fixed = TRUE)
})

test_that("growth reads in words in a document, with the fitted counts as a second table", {
  grown <- knitr::knit_print(field_growth(data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))))
  expect_equal(lengths(regmatches(grown, gregexpr("<table", grown, fixed = TRUE))), 2L)
  expect_match(grown, "Growth per year", fixed = TRUE)
  expect_match(grown, "Papers per year, observed and fitted", fixed = TRUE)
  expect_false(grepl("growth_percent_per_year", grown, fixed = TRUE))
})

test_that("an analysis is a table for each part, and a cell is never read as Markdown", {
  all <- suppressMessages(data_descriptives(knit_papers(), current_year = 2026, seed = 1))
  shown <- knitr::knit_print(all)
  expect_match(shown, "Analysis of 5 papers", fixed = TRUE)
  expect_gte(lengths(regmatches(shown, gregexpr("<table", shown, fixed = TRUE))), length(unclass(all)))
  # Raw HTML: "(2019)" or "1." in a cell stays as written.
  expect_match(shown, "```{=html}", fixed = TRUE)
  odd <- knitr::knit_print(suppressMessages(.describe(data.frame(AU = "(2019)", PY = 2020, SO = "1. A"), "authors")))
  expect_match(odd, ">\\s*\\(2019\\)\\s*<")
})

test_that("numbers are written for reading, by hand", {
  written <- .kn_written(data.frame(year = 2020, n = 12345, share = 0.12345, big = 1234.567, flag = c(TRUE), missing = NA_real_,
                                    text = strrep("a", 90)), chars = 80L)
  expect_identical(written$year, "2020")
  expect_identical(written$n, "12,345")
  expect_identical(written$share, "0.123")
  expect_identical(written$big, "1,234.57")
  expect_identical(written$flag, "yes")
  expect_identical(written$missing, "")
  expect_lte(nchar(written$text), 80L)
})

test_that("a result is one HTML table per stored table, whatever `n`", {
  three <- three_fields(data.frame(AU = c("KIM J;LEE A", "KIM J", "LEE A"), DE = c("A;B", "A", "B"),
                                   SO = c("J1", "J1", "J2"), PY = c(2020, 2021, 2022)))
  counted <- \(shown) lengths(regmatches(shown, gregexpr("<table", shown, fixed = TRUE)))
  expect_equal(counted(knitr::knit_print(three)), length(get_results(three, type = "all")))
  expect_equal(counted(knitr::knit_print(three, n = 1)), length(get_results(three, type = "all")))
  # The first table under the title of the result, the second under its name.
  shown <- knitr::knit_print(three)
  expect_match(shown, "<strong>Three fields: authors, keywords and sources</strong>", fixed = TRUE)
  expect_match(shown, "<strong>entries</strong>", fixed = TRUE)
})

test_that("a table of get_results() is shown as a table in a document, and is a data frame everywhere else", {
  papers <- data.frame(AU = c("A;B", "A", "C"), PY = 2020:2022)
  table <- get_results(.frequencies(papers, what = "authors"), "frequencies")
  expect_s3_class(table, c("scientometrics_table", "data.frame"), exact = TRUE)
  # Taking rows keeps it a table.
  expect_s3_class(head(table, 2), "scientometrics_table")
  shown <- knitr::knit_print(table)
  expect_match(shown, "<table", fixed = TRUE)
  expect_false(grepl("#>", shown, fixed = TRUE))
  # The console print is that of a data frame.
  expect_output(print(table), "papers_fractional", fixed = TRUE)
  # A very small number is not written as 0, and a count is written whole.
  written <- .kn_written(data.frame(p = c(5.97e-10, 3, 0.25, 12206)))
  expect_identical(written$p, c("5.97e-10", "3", "0.25", "12,206"))
})

test_that("the chunk options rows and chars are read, and a year or a seed is never written with a separator", {
  # The help said `options` was not used; `rows` and `chars` are.
  long <- .bb_as_table(data.frame(year = 1901:2000, text = strrep("a", 100), stringsAsFactors = FALSE))
  cells <- \(shown) lengths(regmatches(shown, gregexpr("<tr>\\s*<td", shown)))
  expect_identical(cells(knitr::knit_print(long)), 20L)
  expect_identical(cells(knitr::knit_print(long, options = list(rows = 3))), 3L)
  expect_identical(cells(knitr::knit_print(long, options = list(rows = "all"))), 100L)
  # `n` of the call comes before the option of the chunk.
  expect_identical(cells(knitr::knit_print(long, options = list(rows = 3), n = 5)), 5L)
  expect_match(knitr::knit_print(long, options = list(chars = 10)), "> aaaaaaa... <", fixed = TRUE)
  expect_false(grepl("> aaaaaaa... <", knitr::knit_print(long), fixed = TRUE))
  # A result reads `rows` as its table does.
  series <- field_production(data.frame(PY = rep(1901:2000, each = 2)))
  expect_identical(cells(knitr::knit_print(series)), 20L)
  expect_identical(cells(knitr::knit_print(series, options = list(rows = "all"))), 100L)
  expect_error(knitr::knit_print(series, options = list(rows = -1)), class = "scientometrics_bad_input")
  # A seed and a year are numbers that name something; a count beside them keeps its separator.
  by_column <- .kn_written(data.frame(seed = 2026, start_year = 2026, papers = 2026, papers_per_year = 2026))
  expect_identical(unlist(by_column, use.names = FALSE), c("2026", "2026", "2,026", "2,026"))
  by_measure <- .kn_written(data.frame(measure = c("seed", "First year", "papers"), value = c(2026, 2026, 2026)))
  expect_identical(by_measure$value[match(c("seed", "First year", "papers"), by_measure$measure)], c("2026", "2026", "2,026"))
})
