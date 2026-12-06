gender_test_papers <- function() {
  data.frame(
    title = c("Gender differences in help seeking", "Predicting dropout", "Fairness of dropout models",
              "Engagement and equity", "Sex-based gaps in grades"),
    abstract = c("Women asked for help more often.", "We had 40 male and 32 female students.",
                 "Bias across groups is measured.", "Girls engaged more; a question of fairness.", "Nothing more."),
    keywords = c("help seeking", "dropout", "fairness; bias", "engagement", "grades"),
    year = as.numeric(2020:2024), stringsAsFactors = FALSE)
}

test_that("gender_terms() lists three groups, and plus and remove edit the list", {
  terms <- gender_terms()
  expect_identical(names(terms), c("group", "category", "term"))
  expect_identical(unique(terms$group), c("subject", "variable", "equality"))
  expect_false(anyDuplicated(tolower(terms$term)) > 0L)
  expect_identical(unique(gender_terms(group = "equality")$group), "equality")
  edited <- gender_terms(include = c("womanhood", "gender pay gap"), remove = "queer")
  expect_identical(nrow(edited), nrow(terms) + 1L)
  expect_identical(subset(edited, term == "womanhood")$group, "subject")
  expect_identical(subset(edited, term == "womanhood")$category, "added")
  expect_false("queer" %in% edited$term)
  placed <- gender_terms(include = data.frame(term = "parity", group = "equality", category = "equality"))
  expect_identical(subset(placed, term == "parity")$group, "equality")
  expect_error(gender_terms(group = "bogus"), class = "scientometrics_bad_input")
  expect_error(gender_terms(include = "gender*"), class = "scientometrics_bad_input")
  expect_error(gender_terms(remove = "not in the list"), class = "scientometrics_bad_input")
  expect_error(gender_terms(include = 1), class = "scientometrics_bad_input")
  expect_error(gender_terms(include = data.frame(term = "x", group = "other")), class = "scientometrics_bad_input")
})

test_that("data_subset(gender_terms = ) keeps the papers of the subject, by hand, and says where and beside what", {
  expect_message(found <- data_subset(gender_test_papers(), gender_terms = TRUE), "3 of 5 papers kept")
  # Papers 1 (gender, women), 4 (girls) and 5 (sex-based); paper 2 only describes its sample; paper 3 is fairness alone.
  expect_identical(found$year, c(2020, 2023, 2024))
  expect_identical(found$gender_level, rep("subject", 3L))
  # The terms of the subject and of the variable each paper holds ("Sex-based" holds "sex" too).
  expect_identical(found$gender_terms, c("gender*; woman", "girl", "sex based; sex"))
  expect_identical(found$gender_fields, c("title; abstract", "abstract", "title"))
  expect_identical(found$gender_equality, c(NA, "equity; fairness", NA))
  with_sex <- suppressMessages(data_subset(gender_test_papers(), gender_terms = c("subject", "variable")))
  expect_identical(with_sex$year, c(2020, 2021, 2023, 2024))
  expect_identical(with_sex$gender_level[2L], "variable")
  expect_identical(with_sex$gender_terms[2L], "female; male")
})

test_that("gender_terms(data = ) counts each term, the words of equality beside the subject only", {
  counts <- gender_terms(data = gender_test_papers())
  expect_identical(counts[, c("group", "category", "term")], gender_terms())
  of <- \(term) counts$papers[counts$term == term]
  expect_identical(c(of("gender*"), of("woman"), of("girl"), of("female"), of("sex based")), c(1L, 1L, 1L, 1L, 1L))
  # Fairness is in papers 3 and 4; only paper 4 is about gender.
  expect_identical(of("fairness"), 1L)
  expect_identical(of("bias*"), 0L)
  expect_identical(counts$in_title_or_keywords[counts$term == "gender*"], 1L)
  expect_identical(counts$in_title_or_keywords[counts$term == "woman"], 0L)
})

test_that("the terms of gender can be edited, and years, words and gender hold together", {
  papers <- gender_test_papers()
  # A table keeps a paper by every list it holds: the subject alone here.
  mine <- gender_terms(group = "subject", remove = "girl")
  expect_identical(suppressMessages(data_subset(papers, gender_terms = mine))$year, c(2020, 2024))
  added <- gender_terms(group = "subject", include = "dropout")
  expect_identical(suppressMessages(data_subset(papers, gender_terms = added))$year, c(2020, 2021, 2022, 2023, 2024))
  # The whole list keeps also the papers of the variable and of equality: all five.
  expect_identical(nrow(suppressMessages(data_subset(papers, gender_terms = gender_terms()))), 5L)
  expect_identical(suppressMessages(data_subset(papers, gender_terms = TRUE, drop = 2020))$year, c(2023, 2024))
  expect_identical(suppressMessages(data_subset(papers, gender_terms = TRUE, span = c(2020, 2022)))$year, 2020)
  # Words and gender: the papers that hold "engag*" among those about gender.
  both <- suppressMessages(data_subset(papers, search = "engag*", gender_terms = TRUE))
  expect_identical(both$year, 2023)
  expect_identical(both$gender_terms, "girl")
  # Years alone, with no other condition.
  expect_identical(suppressMessages(data_subset(papers, span = c(2021, 2022)))$year, c(2021, 2022))
  expect_false("gender_level" %in% names(suppressMessages(data_subset(papers, drop = 2020))))
  # The order of the papers does not change which are kept.
  expect_identical(sort(suppressMessages(data_subset(papers[5:1, ], gender_terms = TRUE))$year), c(2020, 2023, 2024))
})

test_that("data_subset() refuses a bad `gender_terms` and a call with no condition, by class", {
  papers <- gender_test_papers()
  expect_error(data_subset(papers), class = "scientometrics_bad_input")
  expect_error(data_subset(papers, gender_terms = "bogus"), class = "scientometrics_bad_input")
  expect_error(data_subset(papers, gender_terms = data.frame(term = "gender")), class = "scientometrics_bad_input")
  expect_error(data_subset(papers[2:3, ], gender_terms = TRUE), class = "scientometrics_bad_input")
  expect_error(data_subset(papers, remove = "dropout"), class = "scientometrics_bad_input")
  # The list of equality alone keeps the papers with its words: papers 3 and 4.
  expect_identical(suppressMessages(data_subset(papers, gender_terms = "equality"))$year, c(2022, 2023))
  expect_identical(suppressMessages(data_subset(papers, gender_terms = "equality"))$gender_level, c("equality", "subject"))
})

test_that("data_search() still runs, with its `terms`, and says its new name", {
  rm(list = ls(.renamed_seen), envir = .renamed_seen)
  papers <- gender_test_papers()
  expect_warning(old <- suppressMessages(data_search(papers, terms = "dropout")), class = "scientometrics_renamed")
  expect_identical(old, suppressMessages(data_subset(papers, search = "dropout")))
})
