# Five papers and three cited works, counted by hand in the comments.
# W1: Lee 2001 p.1, cited 2010, 2011, 2012 (written two ways in 2011: one work, counted once there).
# W2: Kim 2005 p.3, cited 2011, 2012. W3: Park 2008 p.5, cited 2013 only.
cited_papers <- function() {
  data.frame(
    CR = c("Lee A., T1, J, 1, pp. 1-9, (2001)",
           "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005); LEE A., Title one, J X, 1, pp. 1-9, (2001)",
           "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
           "Park S., T3, J, 3, pp. 5-6, (2008)",
           NA),
    PY = c(2010, 2011, 2012, 2013, 2013), stringsAsFactors = FALSE)
}
quiet_refs <- function(expr) suppressMessages(expr)

test_that("reference_age() measures the age of the references by citing year", {
  aged <- quiet_refs(reference_age(cited_papers()))
  expect_named(aged, c("ages", "papers"))
  ages <- aged$ages
  expect_equal(ages$year, 2010:2013)
  # 2010: W1, age 9. 2011: W1 (9+1=10), W2 (6). 2012: W1 11, W2 7. 2013: W3 5.
  expect_equal(ages$references, c(1, 2, 2, 1))
  expect_equal(ages$mean_age, c(9, 8, 9, 5))
  expect_equal(ages$median_age, c(9, 8, 9, 5))
  # Price index, five years or less: only 2013. Old, ten years or more: 2011 (W1 at 10) and 2012 (W1 at 11).
  expect_equal(ages$price_index, c(0, 0, 0, 100))
  expect_equal(ages$percent_old, c(0, 50, 50, 0))
  expect_equal(quiet_refs(reference_age(cited_papers(), recent = 6))$ages$price_index, c(0, 50, 0, 100))
  # Per paper: paper 2 has ages 10 and 6, sample SD of the two = sqrt(8).
  two <- subset(aged$papers, paper == 2)
  expect_equal(c(two$references, two$mean_age, two$sd_age, two$cov_age), c(2, 8, sqrt(8), sqrt(8) / 8))
  # A work cited before its year is left out of the ages and said.
  odd <- data.frame(CR = "Lee A., T1, J, 1, pp. 1-9, (2030)", PY = 2010)
  expect_message(reference_age(odd), "below 0 or above 100")
  expect_error(reference_age(data.frame(CR = NA_character_, PY = 2010)), class = "scientometrics_bad_input")
  expect_error(reference_age(cited_papers(), identity = "doi"), class = "scientometrics_bad_input")
})

test_that("one work written two ways in one paper is one work, and the identity can be the text", {
  said <- testthat::capture_messages(reference_age(cited_papers()))
  # Six references in the four papers with references, one of them a repeat of W1 in paper 2; three works.
  expect_match(said, "6 references in 4 papers; 3 distinct cited works", all = FALSE)
  expect_match(said, "1 repeats of a work in one paper counted once", all = FALSE)
  # By the whole text, the two spellings of W1 are two works.
  said_text <- testthat::capture_messages(reference_age(cited_papers(), identity = "text"))
  expect_match(said_text, "7 references in 4 papers; 4 distinct cited works", all = FALSE)
})

test_that("reference_turnover() classes the cited works of each year", {
  moving <- quiet_refs(reference_turnover(cited_papers()))$turnover
  expect_equal(moving$year, 2010:2013)
  expect_equal(moving$works, c(1, 2, 2, 1))
  # The first and last years cannot be classed. 2011: W1 seen before and after (continuant), W2 new and seen
  # again (newcomer). 2012: W1 and W2 both last seen (terminators).
  expect_true(all(is.na(unlist(moving[c(1, 4), c("newcomers", "transients", "terminators", "continuants")]))))
  expect_equal(unlist(moving[2, c("newcomers", "transients", "terminators", "continuants")], use.names = FALSE), c(1, 0, 0, 1))
  expect_equal(unlist(moving[3, c("newcomers", "transients", "terminators", "continuants")], use.names = FALSE), c(0, 0, 2, 0))
  # Retention: 2011 cites again the one work of 2010 (100%); 2012 both of 2011; 2013 none of 2012.
  expect_equal(moving$retention, c(NA, 100, 100, 0))
  # Jaccard: {W1} vs {W1, W2} = 1/2; {W1, W2} vs {W1, W2} = 1; {W1, W2} vs {W3} = 0.
  expect_equal(moving$jaccard, c(NA, 0.5, 1, 0))
  known <- subset(moving, !is.na(newcomers))
  expect_equal(known$newcomers + known$transients + known$terminators + known$continuants, known$works)
  expect_error(reference_turnover(cited_papers(), top = 1), class = "scientometrics_bad_input")
})

test_that("reference_survival() follows each cohort of cited works", {
  lasting <- quiet_refs(reference_survival(cited_papers(), buffer = 0))
  expect_named(lasting, c("cohorts", "survival"))
  cohorts <- lasting$cohorts
  # W1 first cited 2010, W2 2011, W3 2013. With no buffer, W1 and W2 end (last cited 2012), W3 is last cited in
  # the final year and so ends too with buffer 0.
  expect_equal(cohorts$cohort, c(2010, 2011, 2013))
  expect_equal(cohorts$works, c(1, 1, 1))
  # W1 cited 2010-2012: three years; it is cited in three years, so it is not "once". W3 is cited once.
  expect_equal(cohorts$percent_once, c(0, 0, 100))
  one <- subset(lasting$survival, cohort == 2010)
  # W1: in from 2010, last cited 2012, leaves after 3 years.
  expect_equal(one$survival[one$years %in% c(1, 2, 3)], c(1, 1, 0))
  # With the default buffer of three years nothing has ended: the data ends in 2013.
  expect_equal(sum(quiet_refs(reference_survival(cited_papers()))$cohorts$ended), 0)
  # A work needs `min_citations` papers to be followed: W3 has one.
  expect_equal(quiet_refs(reference_survival(cited_papers(), min_citations = 2, buffer = 0))$cohorts$followed, c(1, 1, 0))
})

test_that("the beauty coefficient and the awakening time follow Ke and colleagues", {
  # Peak in the first year: B = 0.
  expect_equal(.rf_beauty(c(5, 3, 1))[["beauty"]], 0)
  # A straight line from 0 to the peak: B = 0.
  expect_equal(.rf_beauty(c(0, 1, 2, 3))[["beauty"]], 0)
  # Asleep then awake: c = 0, 0, 0, 6. Line 0, 2, 4, 6; B = (2 - 0)/1 + (4 - 0)/1 = 6; farthest below at t = 2.
  measured <- .rf_beauty(c(0, 0, 0, 6))
  expect_equal(measured[["beauty"]], 6)
  expect_equal(measured[["awakening"]], 2)
  # Each year's gap is divided by max(1, c_t): c = 2, 2, 8. Line 2, 5, 8; B = (5 - 2) / 2 = 1.5.
  expect_equal(.rf_beauty(c(2, 2, 8))[["beauty"]], 1.5)
})

test_that("the sequence types follow the rules of CRExplorer", {
  expect_identical(.rf_types(c("-", "-", "0", "+")), "sleeping_beauty")
  expect_identical(.rf_types(c("+", "+", "0")), "constant_performer + hot_paper")
  expect_identical(.rf_types(c("-", "-", "-")), "none")
  expect_identical(.rf_types(c("0", "-", "0", "0", "+", "+", "0", "0", "-")), "life_cycle")
})

test_that("reference_trajectories() counts each top work by year and types the works with enough citations", {
  cites <- c(rep("Lee A., T1, J, 1, pp. 1-9, (2001)", 6), rep("Kim J., T2, J, 2, pp. 3-4, (2005)", 6))
  papers <- data.frame(CR = cites, PY = c(2002, 2010, 2011, 2011, 2012, 2012, 2006, 2006, 2007, 2007, 2008, 2009))
  paths <- quiet_refs(reference_trajectories(papers, min_citations = 2))
  expect_named(paths, c("trajectories", "counts"))
  lee <- subset(paths$trajectories, cited_year == 2001)
  # Lee: one citation in 2002, then 1, 2, 2 in 2010-2012: peak 2011 (the first of the two years with 2).
  expect_equal(c(lee$citations, lee$first_cited, lee$last_cited, lee$peak_year, lee$peak_citations, lee$years_to_peak),
               c(6, 2002, 2012, 2011, 2, 10))
  expect_true(lee$beauty > 0)
  expect_equal(sum(paths$counts$citations), 12)
  # Below `min_citations` a work is not typed.
  expect_true(all(is.na(quiet_refs(reference_trajectories(papers, min_citations = 20))$trajectories$type)))
})

test_that("reference_concentration() gives the inequality of citations to works by year", {
  spread <- quiet_refs(reference_concentration(cited_papers(), top = 0.5))$concentration
  expect_equal(spread$year, 2010:2013)
  expect_equal(spread$works, c(1, 2, 2, 1))
  # Every work of a year is cited by one paper: no inequality.
  expect_equal(spread$gini, c(0, 0, 0, 0))
  expect_equal(spread$hhi[2], 0.5)
})

test_that("each result is drawn", {
  skip_if_not_installed("ggplot2")
  results <- quiet_refs(list(reference_age(cited_papers()), reference_turnover(cited_papers()),
                             reference_survival(cited_papers(), buffer = 0), reference_concentration(cited_papers()),
                             reference_trajectories(cited_papers(), min_citations = 1)))
  figures <- lapply(results, plot)
  # Each work of the trajectories has its own panel, under its own text.
  panels <- unique(as.character(ggplot2::ggplot_build(figures[[5]])$layout$layout$name))
  expect_false(anyNA(panels))
  expect_equal(length(panels), nrow(results[[5]]$trajectories))
  expect_true(all(vapply(figures, \(f) inherits(f, "ggplot") && is.null(f$labels$title), logical(1))))
  expect_true(all(vapply(figures, \(f) inherits(ggplot2::ggplot_build(f), "ggplot_built"), logical(1))))
})

test_that("the table of references is read once and gives every verb what the papers give", {
  cited <- quiet_refs(reference_table(cited_papers()))
  expect_named(cited, "references")
  expect_named(cited$references, c("paper", "reference", "citing_year", "cited_year", "work"))
  expect_equal(nrow(cited$references), 6L)
  expect_identical(quiet_refs(reference_age(cited)), quiet_refs(reference_age(cited_papers())))
  expect_identical(quiet_refs(reference_turnover(cited)), quiet_refs(reference_turnover(cited_papers())))
  expect_identical(quiet_refs(reference_concentration(cited)), quiet_refs(reference_concentration(cited_papers())))
  # Read in parts on two cores, the table is the same.
  skip_on_os("windows")
  expect_identical(quiet_refs(reference_table(cited_papers(), cores = 2)), cited)
})

test_that("the burst states are the sequence of least cost, as a search of every sequence finds", {
  # Every sequence of states of six years, its cost by Kleinberg's rules, against the dynamic programme.
  brute <- function(r, d, s, gamma) {
    p0 <- sum(r) / sum(d)
    p <- c(p0, min(p0 * s, 0.9999))
    cost <- \(state, t) -(lchoose(d[t], r[t]) + r[t] * log(p[state + 1]) + (d[t] - r[t]) * log1p(-p[state + 1]))
    up <- gamma * log(length(r))
    grid <- as.matrix(expand.grid(rep(list(0:1), length(r))))
    totals <- apply(grid, 1, \(q) sum(vapply(seq_along(q), \(t) cost(q[t], t), numeric(1))) +
                    up * sum(diff(c(0, q)) == 1))
    grid[which.min(totals), ]
  }
  set.seed(8)
  cases <- replicate(30, {
    d <- sample(20:40, 6, replace = TRUE)
    r <- vapply(d, \(x) sample(0:(x %/% 2), 1), integer(1))
    found <- .rf_burst_states(matrix(r, 1), matrix(d, 1), 2, 1)$states[1, ]
    identical(as.numeric(found), as.numeric(brute(r, d, 2, 1)))
  })
  expect_true(all(cases))
  # A plain case: ten papers a year, the work cited by eight of them in years 3 and 4 only: the burst is years 3-4.
  states <- .rf_burst_states(matrix(c(0, 0, 8, 8, 0, 0), 1), matrix(10, 1, 6), 2, 1)$states
  expect_equal(as.numeric(states), c(0, 0, 1, 1, 0, 0))
  # One year gives one state; several works at once give, row by row, what the search over every sequence gives.
  expect_equal(dim(.rf_burst_states(matrix(3, 1), matrix(10, 1), 2, 1)$states), c(1L, 1L))
  set.seed(9)
  d <- sample(20:40, 6, replace = TRUE)
  r <- t(replicate(5, vapply(d, \(x) sample(1:(x %/% 2), 1), integer(1))))
  many <- .rf_burst_states(r, matrix(d, 5, 6, byrow = TRUE), 2, 1)$states
  expect_equal(many, t(apply(r, 1L, \(row) as.numeric(brute(row, d, 2, 1)))), ignore_attr = TRUE)
})

test_that(".bb_until() stops the pass it settles, and says when it did not", {
  # 64, 32, 16, 8, 4, 2, 1, 0: halving reaches 0 on the seventh pass.
  halved <- .bb_until(64, \(x) x %/% 2, \(before, after) after == 0, 100L)
  expect_identical(halved, list(value = 0, before = 1, passes = 7L, settled = TRUE))
  capped <- .bb_until(64, \(x) x %/% 2, \(before, after) after == 0, 3L)
  expect_identical(capped, list(value = 8, before = 16, passes = 3L, settled = FALSE))
})

test_that("reference_bursts() lists each burst with its years and weight", {
  # Ten papers a year from 2006 to 2014, each citing Park; Lee is cited by eight of the papers of 2010 and of
  # 2011 and by one paper in each other year: a burst in 2010-2011 with 16 citations.
  years <- rep(2006:2014, each = 10)
  lee <- unlist(lapply(2006:2014, \(y) if (y %in% 2010:2011) c(rep(TRUE, 8), rep(FALSE, 2)) else c(TRUE, rep(FALSE, 9))))
  refs <- ifelse(lee, "Park S., T3, J, 3, pp. 5-6, (2008); Lee A., T1, J, 1, pp. 1-9, (2001)", "Park S., T3, J, 3, pp. 5-6, (2008)")
  bursts <- quiet_refs(reference_bursts(data.frame(CR = refs, PY = years), min_citations = 5))$bursts
  expect_named(bursts, c("reference", "cited_year", "start", "end", "years", "citations", "weight", "work"))
  expect_equal(nrow(bursts), 1L)
  expect_equal(c(bursts$cited_year, bursts$start, bursts$end, bursts$years, bursts$citations), c(2001, 2010, 2011, 2, 16))
  expect_true(bursts$weight > 0)
  # Park is cited by every paper every year: no burst.
  expect_false(2008 %in% bursts$cited_year)
  expect_error(reference_bursts(data.frame(CR = refs, PY = years), s = 1), class = "scientometrics_bad_input")
  expect_error(reference_bursts(data.frame(CR = refs, PY = years), min_citations = 500), class = "scientometrics_bad_input")
})

test_that("a reference that is only a year names no work", {
  papers <- data.frame(CR = c("Lee A., T1, J, 1, pp. 1-9, (2001); (2019)", "(2019); Kim J., T2, J, 2, pp. 3-4, (2005)"),
                       PY = c(2020, 2021))
  cited <- quiet_refs(reference_table(papers))$references
  expect_equal(sum(is.na(cited$work)), 2L)
  # Two works, not three: the two "(2019)" are not one work cited twice.
  expect_equal(nrow(quiet_refs(reference_turnover(papers))$turnover), 2L)
  expect_equal(quiet_refs(reference_turnover(papers))$turnover$works, c(1, 1))
  # In the ages they count: 2020 has ages 19 and 1.
  expect_equal(quiet_refs(reference_age(papers))$ages$mean_age[1], 10)
  expect_message(reference_table(papers), "2 that name no work")
})

test_that("multi-RPYS ranks the deviations of each period and finds the sticky years", {
  old <- "Pavlov I., Conditioned reflexes, (1927)"
  # Every paper of 1990-2009 cites Pavlov (1927) and one work of five years before it.
  years <- rep(1990:2009, each = 2)
  papers <- data.frame(PY = years, CR = paste(old, sprintf("Lee A., T%d, J, 1, pp. 1-9, (%d)", seq_along(years), years - 5),
                                              sep = "; "))
  result <- quiet_refs(reference_years_by_period(papers, width = 5, top = 1))
  periods <- result$periods
  expect_named(periods, c("period", "cited_year", "references", "median", "deviation", "rank", "peak"))
  expect_equal(unique(periods$period), c("1990-1994", "1995-1999", "2000-2004", "2005-2009"))
  first <- subset(periods, period == "1990-1994")
  # 1927 is cited 10 times in the period, its neighbours 0: deviation 10, the largest, so the top rank.
  expect_equal(subset(first, cited_year == 1927)$deviation, 10)
  expect_equal(subset(first, cited_year == 1927)$rank, nrow(first))
  expect_equal(subset(first, cited_year == 1927)$peak, TRUE)
  # In each period the years run from the first cited year to the period's last year.
  expect_equal(range(first$cited_year), c(1927, 1994))
  peaks <- result$peaks
  # 1927 is the peak of all four periods, spanning 20 years: sticky; nothing else is a peak with top = 1.
  expect_equal(peaks$cited_year, 1927)
  expect_equal(c(peaks$periods, peaks$years_spanned), c(4, 20))
  expect_true(peaks$sticky)
  expect_error(reference_years_by_period(papers, width = 0), class = "scientometrics_bad_input")
  expect_error(reference_years_by_period(papers, cited_span = c(2000, 1990)), class = "scientometrics_bad_input")
  expect_s3_class(plot(result), "ggplot")
})

