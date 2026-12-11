# get_results() given the papers where the result of an analysis was meant says which to give.

test_that("get_results() on a data frame of papers is refused by class and names what to give", {
  papers <- data.frame(title = c("a", "b"), year = c(2020, 2021))
  expect_error(get_results(papers, table = "describe"), class = "scientometrics_bad_input")
  said <- tryCatch(get_results(papers, table = "describe"), scientometrics_bad_input = conditionMessage)
  expect_match(said, "data frame of 2 rows, not a result", fixed = TRUE)
  expect_match(said, "get_results(overview, table = \"describe\")", fixed = TRUE)
  # Anything else is named by its class.
  expect_error(get_results(1:3), "not integer", class = "scientometrics_bad_input")
})
