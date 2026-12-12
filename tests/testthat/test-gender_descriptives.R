# gender_descriptives(): counts, teams and the papers each gender leads, against values counted by hand.

.gdd_example <- function() {
  papers <- data.frame(
    AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; Eva Lind", "Anna Berg", "Zed Quorn; Anna Berg"),
    PY = c(2020, 2021, 2022, 2022, 2023), TC = c(4, 10, 2, 0, 6)
  )
  settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg", "Eva Lind"),
                        gender = c("female", "male", "female", "female"))
  suppressMessages(gender_infer(papers, method = NULL, known = settled))
}

test_that("the counts of people, authorships and papers led are those counted by hand", {
  described <- suppressMessages(gender_descriptives(.gdd_example(), bootstrap = 0, seed = 1))
  counts <- as.data.frame(described)
  expect_identical(counts$gender, c("female", "male", "unassigned"))
  # Maria, Anna, Eva; John; Zed.
  expect_equal(counts$authors, c(3, 1, 1))
  # Maria 2 + Anna 3 + Eva 1; John 2; Zed 1.
  expect_equal(counts$authorships, c(6, 2, 1))
  # First authors: Maria, John, Anna, Anna, Zed.
  expect_equal(counts$papers_led, c(3, 1, 1))
  expect_equal(counts$sole_papers, c(1, 1, 0))
  expect_equal(counts$percent_papers_led, c(60, 20, 20))
})

test_that("the teams are told as counted by hand", {
  teams <- get_results(suppressMessages(gender_descriptives(.gdd_example(), bootstrap = 0, seed = 1)), "teams")
  held <- teams$papers[match(c("mixed", "sole man", "all women", "sole woman", "with an author unassigned"), teams$team)]
  expect_equal(held, c(1, 1, 1, 1, 1))
  expect_equal(sum(teams$papers), 5)
})

test_that("the papers led by each gender are measured as by hand, first and last", {
  led <- get_results(suppressMessages(gender_descriptives(.gdd_example(), bootstrap = 0, seed = 1)), "led")
  women <- subset(led, lead_gender == "female")
  # Papers 1, 3, 4: 2, 3 and 1 authors; the other authors John (a man), Maria and Eva (women): 2 of 3.
  expect_equal(women$papers, 3L)
  expect_equal(women$authors_mean, 2)
  expect_equal(women$authors_median, 2)
  expect_equal(women$percent_sole, 100 / 3)
  expect_equal(women$percent_women_others, 200 / 3)
  expect_equal(women$citations_median, 2)
  expect_equal(women$citations_mean, 2)
  expect_true(is.na(women$authors_mean_low))
  last <- get_results(suppressMessages(gender_descriptives(.gdd_example(), lead = "last", bootstrap = 0, seed = 1)), "led")
  men <- subset(last, lead_gender == "male")
  # Last authors: John on papers 1 and 2; Maria is the other author of paper 1.
  expect_equal(men$papers, 2L)
  expect_equal(men$authors_mean, 1.5)
  expect_equal(men$percent_women_others, 100)
  expect_equal(men$citations_mean, 7)
})

test_that("the order of the papers changes nothing, and the counts add up", {
  data <- .gdd_example()
  flipped <- data[rev(seq_len(nrow(data))), ]
  one <- suppressMessages(gender_descriptives(data, bootstrap = 0, seed = 1))
  other <- suppressMessages(gender_descriptives(flipped, bootstrap = 0, seed = 1))
  expect_equal(as.data.frame(one), as.data.frame(other))
  expect_equal(get_results(one, "led"), get_results(other, "led"))
  expect_equal(sum(as.data.frame(one)$papers_led), nrow(data))
  sizes <- get_results(one, "team_size")
  expect_equal(sum(sizes$papers), nrow(data))
  output <- get_results(one, "productivity")
  expect_equal(sum(output$authors), 5)
})

test_that("the intervals hold their mean, repeat with the seed, and leave the caller's random state", {
  data <- .gdd_example()
  set.seed(99)
  before <- .Random.seed
  first <- get_results(suppressMessages(gender_descriptives(data, bootstrap = 200, seed = 3)), "led")
  expect_identical(.Random.seed, before)
  again <- get_results(suppressMessages(gender_descriptives(data, bootstrap = 200, seed = 3)), "led")
  expect_identical(first, again)
  women <- subset(first, lead_gender == "female")
  expect_true(women$authors_mean_low <= women$authors_mean && women$authors_mean <= women$authors_mean_high)
  expect_true(women$authors_mean_low >= 1 && women$authors_mean_high <= 3)
})

test_that("plot() draws four figures, a panel for each gender", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  described <- suppressMessages(gender_descriptives(.gdd_example(), bootstrap = 50, seed = 1))
  figures <- plot(described, combined = TRUE)
  expect_s3_class(figures, "scientometrics_figures")
  expect_identical(names(figures), c("led", "teams", "team_size", "productivity"))
  expect_s3_class(figures$team_size, "ggplot")
})

test_that("gender_descriptives() refuses what it cannot read", {
  data <- .gdd_example()
  expect_error(gender_descriptives(data, lead = "middle", seed = 1), class = "scientometrics_bad_input")
  expect_error(gender_descriptives(data, bootstrap = -1, seed = 1), class = "scientometrics_bad_input")
  expect_error(gender_descriptives(data, conf_level = 1.5, seed = 1), class = "scientometrics_bad_input")
  expect_error(gender_descriptives(data.frame(AU = "Anna Berg"), seed = 1), class = "scientometrics_bad_input")
})

test_that("a group among the authors is no person and gets no gender", {
  expect_identical(.gd_is_group(c("The EUGenMed", "Cardiovascular Clinical Study Group", "PISA Consortium",
                                  "Anna Berg", "Theo Smith", NA)),
                   c(TRUE, TRUE, TRUE, FALSE, FALSE, FALSE))
  papers <- data.frame(AU = "Anna Berg; Cardiovascular Clinical Study Group")
  settled <- data.frame(author = "Anna Berg", gender = "female")
  read <- suppressMessages(gender_infer(papers, method = NULL, known = settled, output = "authors"))
  expect_identical(subset(read, author == "Cardiovascular Clinical Study Group")$reason, "a group, not a person")
})

test_that("a share above 0 that rounds to 0 is labelled <1%, not 0%", {
  expect_identical(.gdd_percent_label(c(0, 0.0612, 0.286, 0.5, 74.24)), c("0%", "<1%", "<1%", "0%", "74%"))
})
