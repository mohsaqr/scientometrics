quiet <- function(expr) suppressMessages(expr)

ref <- function(journal) sprintf("Lee A., T, %s, 1, pp. 1-9, (2001)", journal)
# Year 2020: P1 cites A, B, C (pairs AB, AC, BC); P2 cites A, B (AB); P3 cites A, D (AD); P4 cites only A.
papers <- data.frame(
  id = c("P1", "P2", "P3", "P4"),
  PY = 2020,
  CR = c(paste(ref("J A"), ref("J B"), ref("J C"), sep = "; "), paste(ref("J A"), ref("J B"), sep = "; "),
         paste(ref("J A"), ref("J D"), sep = "; "), ref("J A")),
  stringsAsFactors = FALSE
)

test_that("commonness is observed over expected pairs, by hand", {
  # N = 5 pairs; N_A = 4, N_B = 3, N_C = 2, N_D = 1; N_AB = 2.
  ab <- 2 * 5 / (4 * 3)
  ac <- 1 * 5 / (4 * 2)
  bc <- 1 * 5 / (3 * 2)
  ad <- 1 * 5 / (4 * 1)
  table <- quiet(novelty_index(papers))$novelty
  expect_named(table, c("paper", "year", "sources", "pairs", "commonness", "novelty"))
  expect_equal(table$sources, c(3, 2, 2, 1))
  expect_equal(table$pairs, c(3, 1, 1, 0))
  # The 10th percentile of P1's three values, type 7: the lowest plus a fifth of the gap to the next.
  p1 <- ac + 0.2 * (min(ab, bc) - ac)
  expect_equal(table$commonness, c(p1, ab, ad, NA))
  expect_equal(table$novelty, -log(c(p1, ab, ad, NA)))
  # The median instead of the 10th percentile.
  expect_equal(quiet(novelty_index(papers, percentile = 0.5))$novelty$commonness[1], bc)
})

test_that("each year is its own universe of pairs", {
  other <- papers
  other$PY <- c(2020, 2020, 2021, 2021)
  table <- quiet(novelty_index(other))$novelty
  # 2021: only P3's pair AD, so its commonness is 1 * 1 / (1 * 1).
  expect_equal(table$commonness[3], 1)
  # 2020: AB twice of 4 pairs (AB, AC, BC, AB): N_A = 3, N_B = 3.
  expect_equal(table$commonness[2], 2 * 4 / (3 * 3))
  years <- quiet(novelty_index(other))$years
  expect_equal(years$scored, c(2, 1))
})

test_that("novelty does not depend on the order of the papers or of the references", {
  set.seed(4)
  shuffled <- papers[sample(nrow(papers)), ]
  shuffled$CR <- vapply(strsplit(shuffled$CR, "; ", fixed = TRUE), \(r) paste(rev(r), collapse = "; "), character(1))
  one <- quiet(novelty_index(papers))$novelty
  two <- quiet(novelty_index(shuffled))$novelty
  two <- two[match(one$paper, two$paper), ]
  rownames(two) <- NULL
  expect_equal(one, two)
})

test_that("the pairs of a group are every pair once", {
  pairs <- .nv_pairs(c(1, 1, 1, 2, 2, 3))
  expect_equal(pairs$first, c(1, 1, 2, 4))
  expect_equal(pairs$second, c(2, 3, 3, 5))
})

test_that("novelty_index() refuses bad arguments by class", {
  expect_error(novelty_index(papers, percentile = 2), class = "scientometrics_bad_input")
  expect_error(novelty_index(papers, method = "uzzi"))
  expect_error(novelty_index(data.frame(PY = 2020, CR = "A manual, (2013)")), class = "scientometrics_bad_input")
  expect_s3_class(plot(quiet(novelty_index(papers))), "ggplot")
})
