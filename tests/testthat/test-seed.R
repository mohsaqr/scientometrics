# seed = NULL, the default of every verb that draws random numbers: the seed is drawn from the random numbers of
# the session, so set.seed() before the call gives the same result, and the session moves on by the draw.

# The result of `call()` twice from the same session seed, and whether the session moved.
from_session <- function(call) {
  set.seed(2024)
  before <- .Random.seed
  first <- suppressMessages(call())
  moved <- !identical(.Random.seed, before)
  set.seed(2024)
  again <- suppressMessages(call())
  list(first = first, again = again, moved = moved)
}

test_that("a drawn seed leaves room for the runs from it, and a given seed is kept", {
  expect_identical(.seed_or_drawn(7), 7)
  near_top <- .Machine$integer.max - 2L
  drawn <- vapply(seq_len(50), \(i) .seed_or_drawn(NULL, room = near_top), integer(1))
  expect_true(all(drawn >= 1L & drawn + near_top <= .Machine$integer.max))
  # The draw is the one sample.int() makes from the session.
  set.seed(5)
  expected <- sample.int(.Machine$integer.max - 10L, 1L)
  set.seed(5)
  expect_identical(.seed_or_drawn(NULL, room = 10), expected)
})

test_that("every verb that draws random numbers defaults to seed = NULL", {
  verbs <- list(theme_map, theme_evolution, network_coupling, network_measures, gender_homophily,
                gender_descriptives, authorship_lotka, plot_bands, data_descriptives)
  expect_true(all(vapply(verbs, \(verb) is.null(formals(verb)$seed), logical(1))))
})

test_that("theme_map() and theme_evolution() without a seed follow set.seed() and record the seeds drawn", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  papers <- data.frame(DE = c("MOOC;DROPOUT;PREDICTION", "MOOC;DROPOUT", "FEEDBACK;ASSESSMENT", "FEEDBACK;ASSESSMENT;MOOC",
                              "MOOC;DROPOUT;FEEDBACK", "MOOC;PREDICTION", "ASSESSMENT;FEEDBACK;WRITING", "WRITING;FEEDBACK"),
                       PY = c(2018, 2018, 2019, 2019, 2022, 2022, 2023, 2023))
  map <- from_session(\() theme_map(papers, min_freq = 1, per_thousand = FALSE, cluster = "louvain", runs = 3))
  expect_identical(map$first, map$again)
  expect_true(map$moved)
  # The seeds of the runs are the one drawn and the next two.
  set.seed(2024)
  first_seed <- sample.int(.Machine$integer.max - 3L, 1L)
  expect_equal(map$first$stability$seed, first_seed + 0:2)
  evolution <- from_session(\() theme_evolution(papers, years = 2020, min_freq = 1, per_thousand = FALSE,
                                                cluster = "louvain", runs = 3))
  expect_identical(evolution$first, evolution$again)
  expect_true(evolution$moved)
})

test_that("network_coupling() and network_measures() without a seed follow set.seed()", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  coupling <- from_session(\() network_coupling(M, cluster = "louvain", runs = 2))
  expect_identical(coupling$first, coupling$again)
  expect_true(coupling$moved)
  measures <- from_session(\() network_measures(M, communities = "louvain", starts = 2))
  expect_identical(measures$first, measures$again)
  expect_true(measures$moved)
})

test_that("gender_homophily() and gender_descriptives() without a seed follow set.seed()", {
  # The eight papers four times over, so that no resample is left without one gender.
  papers <- data.frame(
    AU = rep(c("A;B", "C;D", "E;F", "G;H", "I;J;K", "L;M", "N", "O;P"), 4),
    gender = rep(c("male;male", "female;female", "male;male", "female;female", "male;male;female", "female;male",
                   "male", "male;unassigned"), 4),
    PY = 2020
  )
  homophily <- from_session(\() gender_homophily(papers, within = NULL, permutations = 30, bootstrap = 30))
  expect_identical(homophily$first, homophily$again)
  expect_true(homophily$moved)
  descriptives <- from_session(\() gender_descriptives(papers, bootstrap = 30))
  expect_identical(descriptives$first, descriptives$again)
  expect_true(descriptives$moved)
})

test_that("authorship_lotka() and plot_bands() without a seed follow set.seed()", {
  papers <- data.frame(AU = c("A;B", "A", "A;C", "D;B", "E", "A;E", "B"))
  lotka <- from_session(\() authorship_lotka(papers, boot = 50))
  expect_identical(lotka$first, lotka$again)
  expect_true(lotka$moved)
  yearly <- data.frame(PY = rep(2018:2022, each = 2),
                       DE = c("MOOC", "AI", "AI; MOOC", "MOOC", "AI", "LMS", "AI; LMS", "MOOC", "AI", "AI"))
  topics <- suppressMessages(.trends(yearly, what = "keywords", n = 3))
  marks <- from_session(\() ggplot2::layer_data(plot_bands(topics), 2L))
  expect_identical(marks$first, marks$again)
  expect_true(marks$moved)
})

test_that("data_descriptives() gives its seed to the simulation of Lotka's law, on one process or two", {
  papers <- data.frame(AU = c("A;B", "A", "A;C", "D;B", "E", "A;E", "B"), PY = c(2019, 2019, 2020, 2020, 2021, 2021, 2022),
                       SO = "JOURNAL", TC = c(1, 0, 2, 5, 0, 3, 1))
  alone <- get_results(authorship_lotka(papers, seed = 3), "fit")
  described <- suppressMessages(data_descriptives(papers, references = FALSE, seed = 3))
  expect_equal(get_results(described, "lotka_fit"), alone, ignore_attr = TRUE)
  skip_on_os("windows")
  two <- suppressMessages(data_descriptives(papers, references = FALSE, seed = 3, cores = 2))
  expect_equal(get_results(two, "lotka_fit"), alone, ignore_attr = TRUE)
})
