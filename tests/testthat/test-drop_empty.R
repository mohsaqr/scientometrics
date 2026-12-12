# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# data_read(drop_empty = ): the columns of which a share or more of the cells is empty are left out, measured on all
# the files together, never the essential ones.

formats_file <- \(name) test_path("fixtures", "formats", name)
read_quietly <- \(...) suppressMessages(data_read(...))
# The share of empty cells of each column, counted here on its own: NA, or text of nothing but spaces.
empty_share <- \(papers) vapply(papers, \(x) mean(is.na(x) | (is.character(x) & trimws(x) == "")), numeric(1))

test_that("drop_empty leaves out exactly the columns that empty, counted by hand", {
  scopus <- formats_file("scopus_csv.csv")
  whole <- read_quietly(scopus)
  # Three records: `issue` is empty in all three, `article_number` in two.
  only_issue <- read_quietly(scopus, drop_empty = 1)
  expect_identical(setdiff(names(whole), names(only_issue)), "issue")
  shares <- empty_share(whole)
  invisible(lapply(c(1, 0.6, 0.3), \(share) {
    expected <- names(whole)[!(shares >= share & !names(whole) %in% c("id", "title", "authors", "abstract", "year", "doi"))]
    expect_identical(names(read_quietly(scopus, drop_empty = share)), expected, info = share)
  }))
  # The columns kept are those of the default read, in their order, with the same values.
  kept <- read_quietly(scopus, drop_empty = 0.6)
  expect_identical(kept, whole[names(kept)])
})

test_that("drop_empty = NULL reads every column, as the default does", {
  wos <- formats_file("wos_plaintext.txt")
  expect_identical(read_quietly(wos, drop_empty = NULL), read_quietly(wos))
})

test_that("drop_empty measures each column on all the files together", {
  both <- c(formats_file("scopus_csv.csv"), formats_file("wos_plaintext.txt"))
  whole <- read_quietly(both)
  # The fields of Web of Science alone are empty for the three Scopus records and full for the Web of Science ones:
  # empty in one file is not empty in all.
  wos_only <- c("usage_180_days", "usage_since_2013", "publisher_city")
  expect_true(all(empty_share(whole)[wos_only] < 1))
  at_one <- read_quietly(both, drop_empty = 1)
  expect_true(all(wos_only %in% names(at_one)))
  expect_false("issue" %in% names(at_one))
  # At a lower share they go, as their share of empty cells says.
  at_share <- read_quietly(both, drop_empty = 0.8)
  expect_false(any(wos_only %in% names(at_share)))
})

test_that("the essential columns stay however empty they are", {
  papers <- data.frame(id = 1:4, title = NA_character_, authors = "", abstract = "   ", year = NA_real_,
                       doi = NA_character_, journal = c("J", NA, NA, NA), extra = NA_character_)
  kept <- suppressMessages(.rd_drop_empty(papers, 0.5))
  expect_identical(names(kept), c("id", "title", "authors", "abstract", "year", "doi"))
  expect_identical(nrow(kept), 4L)
})

test_that("the columns left out are named, with how empty they were", {
  expect_message(data_read(formats_file("scopus_csv.csv"), drop_empty = 0.6),
                 "2 columns at least 60% empty left out: issue (empty), article_number (67% empty)", fixed = TRUE)
})

test_that("drop_empty works on the columns `keep` leaves", {
  kept <- read_quietly(formats_file("scopus_csv.csv"), keep = c("title", "year", "issue", "journal"), drop_empty = 1)
  expect_identical(names(kept), c("id", "title", "year", "journal"))
})

test_that("a higher share keeps every column a lower share keeps", {
  both <- c(formats_file("scopus_csv.csv"), formats_file("wos_plaintext.txt"))
  kept <- lapply(c(0.2, 0.5, 0.8, 1), \(share) names(read_quietly(both, drop_empty = share)))
  expect_true(all(vapply(seq_len(3), \(i) all(kept[[i]] %in% kept[[i + 1L]]), logical(1))))
})

test_that("a bad drop_empty is refused by class", {
  scopus <- formats_file("scopus_csv.csv")
  invisible(lapply(list(0, -0.1, 1.5, NA_real_, "0.9", c(0.5, 0.9), Inf), \(bad) {
    expect_error(data_read(scopus, drop_empty = bad), class = "scientometrics_bad_input")
  }))
})
