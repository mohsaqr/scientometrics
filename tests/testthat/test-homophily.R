quiet <- function(expr) suppressMessages(expr)

# Six kept papers; one single-author paper and one with an unassigned author are left out.
papers <- data.frame(
  AU = c("A;B", "C;D", "E;F", "G;H", "I;J;K", "L;M", "N", "O;P"),
  gender = c("male;male", "female;female", "male;male", "female;female", "male;male;female", "female;male", "male",
             "male;unassigned"),
  PY = 2020, stringsAsFactors = FALSE
)

test_that("alpha is p - q, as averages of shares over papers, by hand", {
  table <- quiet(gender_homophily(papers, within = NULL, permutations = 50, bootstrap = 50))$homophily
  expect_named(table, c("authors", "papers", "p", "q", "alpha", "conf_low", "conf_high", "null_median", "alpha_prime",
                        "p_value", "p_adjusted"))
  expect_equal(table$papers, c(6, 6, 6))
  # Men's co-authors who are men, per paper with a man: AB 1, EF 1, IJK 1/2, LM 0 -> p = 2.5 / 4.
  # Women's co-authors who are men, per paper with a woman: CD 0, GH 0, IJK 2/2, LM 1 -> q = 2 / 4.
  expect_equal(table$p[1], 2.5 / 4)
  expect_equal(table$q[1], 2 / 4)
  expect_equal(table$alpha[1], 2.5 / 4 - 2 / 4)
  # First authors: men first in AB, EF, IJK (shares 1, 1, 1/2); women first in CD, GH, LM (shares 0, 0, 1).
  expect_equal(table$alpha[2], mean(c(1, 1, 0.5)) - mean(c(0, 0, 1)))
  # Last authors: men last in AB, EF, LM (1, 1, 0); women last in CD, GH, IJK (0, 0, 1).
  expect_equal(table$alpha[3], mean(c(1, 1, 0)) - mean(c(0, 0, 1)))
  expect_equal(table$alpha_prime, table$alpha - table$null_median)
  expect_true(all(table$conf_low <= table$alpha & table$alpha <= table$conf_high))
})

test_that("the papers left out are counted, and the result does not move the caller's seed", {
  expect_message(gender_homophily(papers, within = NULL, permutations = 10, bootstrap = 10),
                 "6 of 8 papers with authors .* 1 have one author and 1 an author without one")
  set.seed(42)
  before <- stats::runif(1)
  set.seed(42)
  quiet(gender_homophily(papers, within = NULL, permutations = 10, bootstrap = 10))
  expect_equal(stats::runif(1), before)
  one <- quiet(gender_homophily(papers, within = NULL, permutations = 30, bootstrap = 30, seed = 3))$homophily
  two <- quiet(gender_homophily(papers, within = NULL, permutations = 30, bootstrap = 30, seed = 3))$homophily
  expect_identical(one, two)
})

test_that("a perfectly sorted corpus is homophilous against its shuffles", {
  set.seed(2)
  sorted <- data.frame(AU = sprintf("A%d;B%d;C%d", 1:60, 1:60, 1:60),
                       gender = rep(c("male;male;male", "female;female;female"), 30), PY = 2020)
  table <- quiet(gender_homophily(sorted, within = NULL, permutations = 200, bootstrap = 100))$homophily
  # Every man's co-authors are men, every woman's women: alpha = 1.
  expect_equal(table$alpha, c(1, 1, 1))
  # Shuffled, three-author papers with as many men as women give, by hand, p = 2.5 / 7 and q = 4.5 / 7 for all
  # authors (alpha -2/7: the bias alpha_prime removes) and 0 for the first and the last.
  expect_equal(table$null_median[1], -2 / 7, tolerance = 0.05)
  expect_true(all(abs(table$null_median[2:3]) < 0.1))
  # No shuffle is as far from its centre as the data: p = 1 / (1 + 200).
  expect_equal(table$p_value, rep(1 / 201, 3))
})

test_that("shuffling within a year keeps each year's men and women", {
  # Two years, all-male papers in 2019 and all-female in 2020: within year, every shuffle is the data.
  split_years <- data.frame(AU = sprintf("A%d;B%d", 1:20, 1:20), gender = rep(c("male;male", "female;female"), each = 10),
                            PY = rep(c(2019, 2020), each = 10))
  table <- quiet(gender_homophily(split_years, within = "year", permutations = 50, bootstrap = 50))$homophily
  expect_equal(table$null_median, table$alpha)
  expect_equal(table$alpha_prime, c(0, 0, 0))
  expect_message(gender_homophily(split_years, within = "journal", permutations = 5, bootstrap = 5), "no journal")
})

test_that("gender_homophily() refuses bad input by class", {
  expect_error(gender_homophily(papers, within = "country"), class = "scientometrics_bad_input")
  expect_error(gender_homophily(papers, permutations = 0), class = "scientometrics_bad_input")
  expect_error(gender_homophily(papers[c("AU", "PY")]), class = "scientometrics_bad_input")
  expect_error(gender_homophily(data.frame(AU = "A;B", gender = "male;male", PY = 2020), within = NULL),
               class = "scientometrics_bad_input")
  expect_s3_class(plot(quiet(gender_homophily(papers, within = NULL, permutations = 20, bootstrap = 20))), "ggplot")
})
