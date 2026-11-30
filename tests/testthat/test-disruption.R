quiet <- function(expr) suppressMessages(expr)

# The focal paper F (2000) cites A and B. Citers in 2001-2005: P1 and P6 cite F only (type i); P2 cites F and
# A (type j); P3 cites A only and P5 cites A and B (type k). P4 cites F in 2010, after the window.
focal_ref <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
a_ref <- "Smith A., Old work, J X, 1, pp. 1-9, (1990)"
b_ref <- "Jones B., Older work, J Y, 2, pp. 3-4, (1991)"
papers <- data.frame(
  id = c("F", "P1", "P2", "P3", "P4", "P5", "P6"),
  AU = c("Focal A.", "One B.", "Two C.", "Three D.", "Four E.", "Five F.", "Six G."),
  TI = c("A FOCAL STUDY", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX"),
  PY = c(2000, 2002, 2003, 2004, 2010, 2001, 2002),
  CR = c(paste(a_ref, b_ref, sep = "; "), focal_ref, paste(focal_ref, a_ref, sep = "; "), a_ref, focal_ref,
         paste(b_ref, a_ref, sep = "; "), focal_ref),
  stringsAsFactors = FALSE
)

test_that("disruption_index() counts the three kinds of citers by hand", {
  result <- quiet(disruption_index(papers, shared = 2))
  table <- result$disruption
  expect_named(table, c("paper", "year", "references", "citations", "n_i", "n_j", "n_k", "disruption",
                        "disruption_nok", "disruption_shared", "window_complete"))
  focal <- subset(table, paper == "F")
  # i = P1, P6; j = P2; k = P3, P5; P4 is outside the window.
  expect_equal(c(focal$references, focal$citations, focal$n_i, focal$n_j, focal$n_k), c(2, 3, 2, 1, 2))
  expect_equal(focal$disruption, (2 - 1) / 5)
  expect_equal(focal$disruption_nok, (2 - 1) / 3)
  # Sharing at least 2 references: P2 shares only A, so it counts as i; of the k, only P5 shares both.
  expect_equal(focal$disruption_shared, (3 - 0) / 4)
  expect_true(focal$window_complete)
})

test_that("disruption is NA without references or without citers, never 0 or 1", {
  table <- quiet(disruption_index(papers))$disruption
  # P1 cites only F and is cited by nobody: no disruption.
  expect_true(is.na(subset(table, paper == "P1")$disruption))
  # A paper without references is given none either, though nothing else changes.
  no_refs <- papers
  no_refs$CR[no_refs$id == "P3"] <- NA
  table <- quiet(disruption_index(no_refs))$disruption
  expect_equal(subset(table, paper == "P3")$references, 0)
  expect_true(is.na(subset(table, paper == "P3")$disruption))
  # min_citations = 0 gives the formula's 0 for an uncited paper with citers of its references.
  zero <- quiet(disruption_index(papers, min_citations = 0))$disruption
  expect_equal(subset(zero, paper == "P3")$disruption, NA_real_)
})

test_that("the window and the years table follow from the data", {
  short <- quiet(disruption_index(papers, window = 2))$disruption
  # In 2001-2002: P1 and P6 (i) and P5 (k); P2 (2003) is outside.
  expect_equal(unlist(subset(short, paper == "F")[c("n_i", "n_j", "n_k")]), c(n_i = 2, n_j = 0, n_k = 1))
  years <- quiet(disruption_index(papers))$years
  expect_equal(years$year, sort(unique(papers$PY)))
  expect_equal(sum(years$papers), nrow(papers))
  expect_equal(subset(years, year == 2000)$mean_disruption, 0.2)
  expect_false(subset(years, year == 2010)$window_complete)
})

test_that("the counts do not depend on the order of the papers", {
  set.seed(3)
  shuffled <- papers[sample(nrow(papers)), ]
  one <- quiet(disruption_index(papers))$disruption
  two <- quiet(disruption_index(shuffled))$disruption
  two <- two[match(one$paper, two$paper), ]
  rownames(two) <- NULL
  expect_equal(one, two)
})

test_that("disruption_index() refuses bad arguments by class", {
  expect_error(disruption_index(papers, window = 0), class = "scientometrics_bad_input")
  expect_error(disruption_index(papers, min_citations = -1), class = "scientometrics_bad_input")
  expect_error(disruption_index(papers[c("id", "PY")]), class = "scientometrics_bad_input")
  expect_s3_class(plot(quiet(disruption_index(papers))), "ggplot")
})

test_that("years whose papers hold no references are counted and named", {
  gap <- papers
  gap$CR[gap$PY %in% c(2003, 2004)] <- NA
  expect_message(disruption_index(gap), "no paper of 2003-2004 holds references")
  years <- quiet(disruption_index(gap))$years
  expect_equal(subset(years, year %in% c(2003, 2004))$with_references, c(0, 0))
  expect_equal(.dr_runs(c(1967, 1968, 1969, 1984, 1990)), "1967-1969, 1984, 1990")
})

test_that("a window holding a year without references is not complete", {
  gap <- papers
  gap$CR[gap$PY == 2003] <- NA
  table <- quiet(disruption_index(gap))$disruption
  # F (2000) has 2003 in its window; P6 (2002) too; P3 (2004) has 2005-2009, which hold no year without references.
  expect_false(subset(table, paper == "F")$window_complete)
  expect_true(subset(table, paper == "P3")$window_complete)
})

