skip_if_not_installed("knitr")

knit_papers <- function() {
  data.frame(AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P"),
             SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C"),
             PY = c(2020, 2020, 2021, 2022, 2022), TC = c(10, 0, 5, 2, 1),
             DE = c("CHATBOT; LEARNING", "CHATBOT", NA, "LEARNING; TUTORING", "CHATBOT"))
}

test_that("in a document a result is HTML tables, one per data frame, with no console text", {
  shown <- knitr::knit_print(suppressMessages(describe(knit_papers(), current_year = 2026)))
  expect_s3_class(shown, "knit_asis")
  expect_match(shown, "<table", fixed = TRUE)
  expect_false(grepl("##", shown, fixed = TRUE))
  # The corpus summary keeps its sections and writes years plainly and counts with separators.
  expect_match(shown, ">\\s*Corpus\\s*<")
  expect_match(shown, ">\\s*2020\\s*<")
  # A ranking: one table, its title above it.
  ranked <- knitr::knit_print(suppressMessages(describe(knit_papers(), "authors", n = 3)))
  expect_equal(lengths(regmatches(ranked, gregexpr("<table", ranked, fixed = TRUE))), 1L)
  expect_match(ranked, "<strong>Authors: 3 of", fixed = TRUE)
})

test_that("a long table shows its first rows and says how many there are", {
  long <- data.frame(PY = 2000:2049)
  fitted <- knitr::knit_print(growth(long), n = 5)
  expect_match(fitted, "Papers per year, observed and fitted", fixed = TRUE)
  table <- .kn_table(data.frame(x = 1:30), "Thirty", n = 5)
  expect_match(paste(table, collapse = ""), "5 of 30 rows shown", fixed = TRUE)
})

test_that("growth reads in words in a document, with the fitted counts as a second table", {
  grown <- knitr::knit_print(growth(data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))))
  expect_equal(lengths(regmatches(grown, gregexpr("<table", grown, fixed = TRUE))), 2L)
  expect_match(grown, "Growth per year", fixed = TRUE)
  expect_match(grown, "Papers per year, observed and fitted", fixed = TRUE)
  expect_false(grepl("growth_percent_per_year", grown, fixed = TRUE))
})

test_that("an analysis is a table for each part, and a cell is never read as Markdown", {
  all <- suppressMessages(analysis(knit_papers(), current_year = 2026))
  shown <- knitr::knit_print(all)
  expect_match(shown, "Analysis of 5 papers", fixed = TRUE)
  expect_gte(lengths(regmatches(shown, gregexpr("<table", shown, fixed = TRUE))), length(unclass(all)))
  # Raw HTML: "(2019)" or "1." in a cell stays as written.
  expect_match(shown, "```{=html}", fixed = TRUE)
  odd <- knitr::knit_print(suppressMessages(describe(data.frame(AU = "(2019)", PY = 2020, SO = "1. A"), "authors")))
  expect_match(odd, ">\\s*\\(2019\\)\\s*<")
})
