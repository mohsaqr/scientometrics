# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# The progress of deduplication, said when asked with `verbose = TRUE`.

progress_papers <- function() {
  data_tidy(data.frame(title = c("A study of networks", "A study of networks", "A study of network", "Other work", "Other work!"),
                       year = c(2020, 2020, 2020, 2021, 2021), doi = c("10.1/a", "10.1/A", NA, NA, NA)))
}
# What is said as progress (class scientometrics_progress); every other message is let through to be muffled.
progress_said <- function(code) {
  said <- character()
  withCallingHandlers(code, scientometrics_progress = \(m) {
    said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  }, message = \(m) invokeRestart("muffleMessage"))
  said
}

test_that("data_deduplicate() says its stages in order when asked, and the result is the same", {
  papers <- progress_papers()
  # A job this small ends within its first two seconds, before a stage is said: with no wait, every stage is.
  waiting <- .bb_progress
  local_mocked_bindings(.bb_progress = \(caller, verbose, quiet_for = 0) waiting(caller, verbose, quiet_for = 0))
  said <- progress_said(data_deduplicate(papers, tolerance = 0.9, verbose = TRUE))
  stages <- sub("^data_deduplicate: (.*) \\([0-9.]+ (s|min|h) so far\\)\n$", "\\1", grep("so far\\)\n$", said, value = TRUE))
  expect_identical(stages, c("the records put in tidy form", "the DOIs, titles and years compared",
                             "the pairs put in groups and the record kept of each chosen", "the report written"))
  expect_match(said[length(said)], "^data_deduplicate: done in [0-9.]+ s\n$")
  # Without a tolerance no similar titles are looked for, and none are said.
  expect_false(any(grepl("similar titles", progress_said(data_deduplicate(papers, verbose = TRUE)))))
  # Invariant: what is said changes nothing of what is found.
  expect_identical(suppressMessages(data_deduplicate(papers, tolerance = 0.9, verbose = TRUE)),
                   suppressMessages(data_deduplicate(papers, tolerance = 0.9, verbose = FALSE)))
})

test_that("the similar titles are counted as they are compared, at most once a tenth", {
  progress <- .bb_progress("data_deduplicate", TRUE, quiet_for = 0)
  titles <- .so_title(sprintf("A study of network %d", seq_len(1000)))
  said <- progress_said(found <- .so_similar(titles, rep(2020, 1000), 0.95, TRUE, progress))
  expect_identical(found, .so_similar(titles, rep(2020, 1000), 0.95, TRUE))
  # One year of 1,000 titles, five slices of 200: a line at each of the four tenths reached before the end.
  expect_identical(length(said), 4L)
  expect_match(said[[1L]], "similar titles, 20% (200 of 1,000 titles)", fixed = TRUE)
})

test_that("nothing is said without `verbose`, at any size", {
  papers <- progress_papers()
  expect_length(progress_said(data_deduplicate(papers)), 0L)
  expect_length(progress_said(data_duplicates(papers)), 0L)
  expect_match(progress_said(data_duplicates(papers, verbose = TRUE)), "^data_duplicates: done in")
  expect_identical(suppressMessages(data_duplicates(papers, verbose = TRUE)), data_duplicates(papers))
})

test_that("a `verbose` that is not TRUE or FALSE is refused by class", {
  papers <- progress_papers()
  expect_error(data_deduplicate(papers, verbose = "yes"), class = "scientometrics_bad_input")
  expect_error(data_duplicates(papers, verbose = NA), class = "scientometrics_bad_input")
  expect_error(data_duplicates(papers, verbose = c(TRUE, FALSE)), class = "scientometrics_bad_input")
  expect_error(data_duplicates(papers, verbose = NULL), class = "scientometrics_bad_input")
})
