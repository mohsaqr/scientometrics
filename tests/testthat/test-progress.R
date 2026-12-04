# The steps of deduplication, said as they start.

progress_papers <- function() {
  data_tidy(data.frame(title = c("A study of networks", "A study of networks", "A study of network", "Other work", "Other work!"),
                       year = c(2020, 2020, 2020, 2021, 2021), doi = c("10.1/a", "10.1/A", NA, NA, NA)))
}
said_by <- function(code) {
  said <- character()
  withCallingHandlers(code, message = \(m) {
    said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  said
}

test_that("data_deduplicate() says its steps in order when asked, and the result is the same", {
  papers <- progress_papers()
  said <- said_by(data_deduplicate(papers, tolerance = 0.9, progress = TRUE))
  steps <- grep("step [0-9] of 5", said, value = TRUE)
  expect_identical(as.integer(sub("^.*step ([0-9]) of 5.*$", "\\1", steps)), 1:5)
  # The two years with more than one title are said, each once, under the step of the similar titles.
  expect_identical(sum(grepl("titles of 20(20|21), [12] of 2", said)), 2L)
  expect_match(said[1L], "the 5 records are put in tidy form", fixed = TRUE)
  # Without a tolerance there are four steps.
  expect_identical(sum(grepl("step [0-9] of 4", said_by(data_deduplicate(papers, progress = TRUE)))), 4L)
  # Invariant: what is said changes nothing of what is found.
  expect_identical(suppressMessages(data_deduplicate(papers, tolerance = 0.9, progress = TRUE)),
                   suppressMessages(data_deduplicate(papers, tolerance = 0.9, progress = FALSE)))
})

test_that("the steps are not said for a small bibliography unless asked, and are for 50,000 records", {
  papers <- progress_papers()
  expect_false(any(grepl("step", said_by(data_deduplicate(papers)))))
  expect_false(any(grepl("step", said_by(data_duplicates(papers)))))
  expect_identical(sum(grepl("step [0-9] of 3", said_by(data_duplicates(papers, progress = TRUE)))), 3L)
  expect_false(.bb_progress_on(NULL, 49999L))
  expect_true(.bb_progress_on(NULL, 50000L))
  expect_false(.bb_progress_on(FALSE, 1e6))
  expect_true(.bb_progress_on(TRUE, 1L))
})

test_that("a `progress` that is not TRUE, FALSE or NULL is refused by class", {
  papers <- progress_papers()
  expect_error(data_deduplicate(papers, progress = "yes"), class = "scientometrics_bad_input")
  expect_error(data_duplicates(papers, progress = NA), class = "scientometrics_bad_input")
  expect_error(data_duplicates(papers, progress = c(TRUE, FALSE)), class = "scientometrics_bad_input")
})

test_that("a part of a step is said without being counted", {
  say <- .bb_steps("verb", 2L, TRUE)
  said <- said_by({
    say("first")
    say("a part", part = TRUE)
    say("second")
  })
  expect_match(said[1L], "^verb: step 1 of 2, first \\(")
  expect_match(said[2L], "^verb:   a part \\(")
  expect_match(said[3L], "^verb: step 2 of 2, second \\(")
  expect_no_message(.bb_steps("verb", 2L, FALSE)("first"))
})
