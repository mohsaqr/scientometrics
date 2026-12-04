# Review of 0.2.5: what the fixes of findings 16 and 21 needed outside their own files.

test_that("the seeds of several runs are counted in doubles and refused past the integer range", {
  expect_identical(.tm_seeds(.Machine$integer.max, 1L), .Machine$integer.max)
  expect_identical(.tm_seeds(5, 3L), 5:7)
  expect_error(.tm_seeds(.Machine$integer.max, 2L), class = "scientometrics_bad_input")
  # An integer seed must not overflow to NA before the check.
  expect_no_warning(expect_error(.tm_seeds(.Machine$integer.max, 3L), class = "scientometrics_bad_input"))
})

test_that("the partition of a network from several starts refuses a last seed past the integer range", {
  skip_if_not_installed("igraph")
  ring <- igraph::make_ring(6)
  expect_error(.nm_partition(ring, "louvain", NULL, 2L, .Machine$integer.max), class = "scientometrics_bad_input")
  one <- .nm_partition(ring, "louvain", NULL, 1L, .Machine$integer.max)
  expect_length(one$membership, 6L)
})

test_that("an unbounded window of reference ages is still no limit", {
  papers <- data.frame(id = c("a", "b"), year = c(2020, 2021),
                       references = c("X, 2000, J; Y, 2015, J", "Y, 2015, J; Z, 1900, J"))
  expect_no_error(suppressMessages(reference_age(papers, window = Inf)))
  expect_error(suppressMessages(reference_age(papers, window = 2.5)), class = "scientometrics_bad_input")
})

test_that("an unreadable cache of gender answers is passed over with a classed warning", {
  folder <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = tempfile("cache"))
  restore <- function() {
    unlink(Sys.getenv("R_USER_CACHE_DIR"), recursive = TRUE)
    if (is.na(folder)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = folder)
  }
  file <- .gd_cache_file()
  dir.create(dirname(file), recursive = TRUE)
  expect_identical(nrow(.gd_cache_read()), 0L)
  writeLines("not an rds file", file)
  expect_warning(empty <- .gd_cache_read(), class = "scientometrics_cache_unreadable")
  expect_identical(names(empty), .gd_cache_columns)
  expect_identical(nrow(empty), 0L)
  saveRDS(list(1), file)
  expect_warning(.gd_cache_read(), class = "scientometrics_cache_unreadable")
  answers <- data.frame(model = "m", author = "A B", gender = "female", probability = 0.9)
  .rds_publish(answers, file)
  expect_identical(.gd_cache_read(), answers)
  expect_identical(list.files(dirname(file), all.files = TRUE, no.. = TRUE), basename(file))
  restore()
})

test_that("keyword_extract() keeps every n-gram by default and refuses an `n` that is not whole", {
  papers <- data.frame(id = c("a", "b"), abstract = c("Online learning supports feedback. Online learning matters.",
                                                      "Online learning supports teachers."))
  every <- suppressMessages(keyword_extract(papers, method = "ngrams", ngrams = 2, min_papers = 1, scores = TRUE))
  two <- suppressMessages(keyword_extract(papers, method = "ngrams", ngrams = 2, min_papers = 1, n = 2, scores = TRUE))
  expect_gt(nrow(every), nrow(two))
  expect_true(all(table(two$id) <= 2L))
  expect_error(keyword_extract(papers, n = 2.5), class = "scientometrics_bad_input")
})
