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
  expect_error(reference_turnover(cited_papers(), n = 1), class = "scientometrics_bad_input")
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
  every_year <- \(codes) rep(TRUE, length(codes))
  types_of <- \(codes, cited = every_year(codes)) .rf_types(codes, cited)
  expect_identical(types_of(c("-", "-", "0", "+")), "sleeping_beauty")
  expect_identical(types_of(c("+", "+", "0")), "constant_performer + hot_paper")
  expect_identical(types_of(c("-", "-", "-")), "none")
  expect_identical(types_of(c("0", "-", "0", "0", "+", "+", "0", "0", "-")), "life_cycle")
  # Review 2026-11-30: a constant performer must also be cited in more than 80% of the years (Thor and
  # colleagues, 2018, Table 5). Cited in 4 of 5 years is 80%, not more.
  expect_identical(types_of(rep("0", 5), c(TRUE, TRUE, TRUE, TRUE, FALSE)), "none")
  expect_identical(types_of(rep("0", 6), c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE)), "constant_performer")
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
  # Lee (2001) is older than the corpus (first citing year 2002): its citations of 2001 are not seen, so no B.
  # Kim (2005): 0, 2, 2, 1, 1 from 2005, peak at t = 1 on the line from 0 to 2, so B = 0.
  expect_true(is.na(lee$beauty))
  expect_equal(subset(paths$trajectories, cited_year == 2005)$beauty, 0)
  expect_equal(sum(paths$counts$citations), 12)
  # Below `min_citations` a work is not typed.
  expect_true(all(is.na(quiet_refs(reference_trajectories(papers, min_citations = 20))$trajectories$type)))
})

test_that("reference_concentration() gives the inequality of citations to works by year", {
  spread <- quiet_refs(reference_concentration(cited_papers(), share = 0.5))$concentration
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
  cited <- quiet_refs(reference_extract(cited_papers()))
  expect_named(cited, "references")
  expect_named(cited$references, c("paper", "reference", "citing_year", "cited_year", "work"))
  expect_equal(nrow(cited$references), 6L)
  expect_identical(quiet_refs(reference_age(cited)), quiet_refs(reference_age(cited_papers())))
  expect_identical(quiet_refs(reference_turnover(cited)), quiet_refs(reference_turnover(cited_papers())))
  expect_identical(quiet_refs(reference_concentration(cited)), quiet_refs(reference_concentration(cited_papers())))
  # Read in parts on two cores, the table is the same.
  skip_on_os("windows")
  expect_identical(quiet_refs(reference_extract(cited_papers(), cores = 2)), cited)
})

test_that("the burst states are the sequence of least cost, as a search of every sequence finds", {
  # Every sequence of states of six years, its cost by Kleinberg's rules, against the dynamic programme.
  # Kleinberg's model as written (no cap on p1): the burst state exists only when s p0 <= 1 (Codex review 2026-11-30).
  brute <- function(r, d, s, gamma) {
    p0 <- sum(r) / sum(d)
    if (p0 * s > 1) return(rep(0, length(r)))
    p <- c(p0, p0 * s)
    # dbinom() on the log scale gives the exact endpoint p = 1 (a cost of Inf where some paper does not cite).
    cost <- \(state, t) -stats::dbinom(r[t], d[t], p[state + 1], log = TRUE)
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
  # The exact endpoint p1 = 1 (p0 = 0.5, s = 2): the search and the programme both choose base, then burst.
  edge <- .rf_burst_states(matrix(c(0, 100), 1), matrix(100, 1, 2), 2, 1)$states[1, ]
  expect_equal(as.numeric(brute(c(0, 100), c(100, 100), 2, 1)), c(0, 1))
  expect_equal(as.numeric(edge), c(0, 1))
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
  cited <- quiet_refs(reference_extract(papers))$references
  expect_equal(sum(is.na(cited$work)), 2L)
  # Two works, not three: the two "(2019)" are not one work cited twice.
  expect_equal(nrow(quiet_refs(reference_turnover(papers))$turnover), 2L)
  expect_equal(quiet_refs(reference_turnover(papers))$turnover$works, c(1, 1))
  # In the ages they count: 2020 has ages 19 and 1.
  expect_equal(quiet_refs(reference_age(papers))$ages$mean_age[1], 10)
  expect_message(reference_extract(papers), "2 that name no work")
  # Review 2026-11-30: by the whole text, "(2019)" was a work keyed "2019"; it names no work under either identity.
  expect_equal(sum(is.na(quiet_refs(reference_extract(papers, identity = "text"))$references$work)), 2L)
  expect_equal(quiet_refs(reference_turnover(papers, identity = "text"))$turnover$works, c(1, 1))
})

test_that("multi-RPYS ranks the deviations of each period and finds the sticky years", {
  old <- "Pavlov I., Conditioned reflexes, (1927)"
  # Every paper of 1990-2009 cites Pavlov (1927) and one work of five years before it.
  years <- rep(1990:2009, each = 2)
  papers <- data.frame(PY = years, CR = paste(old, sprintf("Lee A., T%d, J, 1, pp. 1-9, (%d)", seq_along(years), years - 5),
                                              sep = "; "))
  result <- quiet_refs(reference_periods(papers, width = 5, n = 1))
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
  expect_error(reference_periods(papers, width = 0), class = "scientometrics_bad_input")
  expect_error(reference_periods(papers, cited_span = c(2000, 1990)), class = "scientometrics_bad_input")
  expect_s3_class(plot(result), "ggplot")
})


test_that("a work cited by every paper of a single year gives finite costs and no burst", {
  # Review 2026-11-30: p0 = 1 made 0 * log(0) = NaN in the costs, and the verb failed unclassed.
  every <- data.frame(CR = rep("Lee A., T1, J, 1, pp. 1-9, (2001)", 12), PY = 2010)
  states <- .rf_burst_states(matrix(12, 1, 1), matrix(12, 1, 1), 2, 1)
  expect_false(anyNA(states$states))
  # Codex review 2026-11-30: s p0 = 2 > 1, so the work has no burst state (Kleinberg); its gain is -Inf, never NaN.
  expect_false(anyNA(states$gain))
  expect_false(states$allowed)
  expect_equal(states$states[1, 1], 0)
  # No work bursts: an empty table with the same columns (review 2026-11-30), not an error.
  expect_message(none <- reference_bursts(every, min_citations = 2), "0 bursts")
  expect_equal(nrow(none$bursts), 0L)
  # Several years, cited by every paper every year: the costs stay finite and no year is a burst.
  states <- .rf_burst_states(matrix(c(3, 4, 5), 1), matrix(c(3, 4, 5), 1), 2, 1)
  expect_equal(as.vector(states$states), c(0, 0, 0))
})

test_that("reference verbs refuse data whose references name no work, by class", {
  # Review 2026-11-30: with only "(2001)" references, reference_concentration() failed in rbind(NULL).
  bare <- data.frame(CR = c("(2001)", "(2003)"), PY = c(2010, 2011))
  expect_error(quiet_refs(reference_concentration(bare)), class = "scientometrics_bad_input")
  expect_error(quiet_refs(reference_turnover(bare)), class = "scientometrics_bad_input")
  expect_error(quiet_refs(reference_survival(bare)), class = "scientometrics_bad_input")
  expect_error(quiet_refs(reference_bursts(bare, min_citations = 1)), class = "scientometrics_bad_input")
  # Ages need a year only, so they are still measured.
  expect_equal(quiet_refs(reference_age(bare))$ages$mean_age, c(9, 8))
  expect_error(quiet_refs(reference_age(data.frame(CR = "Lee A., T1, J, 1, pp. 1-9, (2001)", PY = NA))),
               class = "scientometrics_bad_input")
})

test_that("a burst is found when only one work has enough citations", {
  # Review 2026-11-30: with one work the state matrix fell to a vector in padded[, -1L], and which(arr.ind = TRUE)
  # gave no positions, so reference_bursts() failed for any corpus in which a single work reached min_citations.
  years <- rep(2006:2014, each = 10)
  lee <- unlist(lapply(2006:2014, \(y) if (y %in% 2010:2011) c(rep(TRUE, 8), rep(FALSE, 2)) else c(TRUE, rep(FALSE, 9))))
  own <- sprintf("Own A., Unique %d, J, %d, pp. 1-2, (2000)", seq_along(years), seq_along(years))
  refs <- ifelse(lee, paste(own, "Lee A., T1, J, 1, pp. 1-9, (2001)", sep = "; "), own)
  bursts <- quiet_refs(reference_bursts(data.frame(CR = refs, PY = years), min_citations = 5))$bursts
  expect_equal(nrow(bursts), 1L)
  expect_equal(c(bursts$start, bursts$end, bursts$years, bursts$citations), c(2010, 2011, 2, 16))
})

# ---- reference_extract(), reference_age(), reference_turnover(), reference_concentration(): review 2026-11-30 ----

# A corpus built from known years: paper i (citing year `citing[i]`) cites the works listed in `cites[[i]]`,
# work k written "Author<k> A., Title <k>, J, 1, pp. <k>-<k+1>, (<cited_year[k]>)". Tidy column names.
built_corpus <- function(citing, cites, cited_year) {
  text <- vapply(cites, \(ks) paste(sprintf("Author%s A., Title %d, J, 1, pp. %d-%d, (%d)", .ref_letters(ks), ks, ks,
                                            ks + 1L, cited_year[ks]), collapse = "; "), character(1))
  data.frame(id = sprintf("P%03d", seq_along(citing)), references = text, year = citing, stringsAsFactors = FALSE)
}
# Letters only, so that each work has its own family name (digits are dropped from a name).
.ref_letters <- function(k) vapply(k, \(i) paste(LETTERS[as.integer(strsplit(as.character(i), "")[[1L]]) + 1L],
                                                collapse = ""), character(1))

test_that("reference_extract() tells works apart by author, year, page and, when it differs, volume", {
  # Web of Science: one author, year and first page in two volumes are two works; a reference without a volume
  # joins its key's only volume, and cannot be placed when the key has two.
  two_volumes <- data.frame(references = c("SMITH J, 2001, J APPL PSYCHOL, V33, P74; SMITH J, 2001, J APPL PSYCHOL, V34, P74",
                                           "SMITH J, 2001, J APPL PSYCHOL, P74"), year = c(2010, 2011))
  works <- quiet_refs(reference_extract(two_volumes))$references$work
  expect_equal(length(unique(works)), 3L)
  expect_false(works[1] == works[2])
  one_volume <- data.frame(references = c("SMITH J, 2001, J APPL PSYCHOL, V33, P74", "SMITH J, 2001, J APPL PSYCHOL, P74"),
                           year = c(2010, 2011))
  expect_equal(length(unique(quiet_refs(reference_extract(one_volume))$references$work)), 1L)
  # Scopus spellings of one work are one work by "work" and two by "text".
  spelled <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (2001)", "LEE A., Title one, J X, 1, pp. 1-9, (2001)",
                                       "Lee A., Another, K, 2, pp. 10-19, (2001)"), year = c(2010, 2011, 2012))
  expect_equal(length(unique(quiet_refs(reference_extract(spelled))$references$work)), 2L)
  expect_equal(length(unique(quiet_refs(reference_extract(spelled, identity = "text"))$references$work)), 3L)
  # The keys are made from every reference at once: read in parts on two cores, the volumes still separate.
  skip_on_os("windows")
  spread <- data.frame(references = c("SMITH J, 2001, J APPL PSYCHOL, V33, P74", "Lee A., T1, J, 1, pp. 1-9, (2001)",
                                      "SMITH J, 2001, J APPL PSYCHOL, V34, P74"), year = 2010:2012)
  expect_identical(quiet_refs(reference_extract(spread, cores = 2)), quiet_refs(reference_extract(spread)))
  expect_equal(length(unique(quiet_refs(reference_extract(spread, cores = 2))$references$work)), 3L)
})

test_that("reference_extract() keeps the rows of the data as given, adds ids on request and counts works without NA", {
  papers <- data.frame(id = c("A", "B", "C"),
                       references = c("Lee A., T1, J, 1, pp. 1-9, (2001)", "Kim J., T2, J, 2, pp. 3-4, (2005); (2019)",
                                      "Park S., T3, J, 3, pp. 5-6, (2008)"), year = c(2010, 2011, 2012))
  # With `span`, `paper` is still the row in the data as given (review 2026-11-30: it was the row after the span).
  later <- quiet_refs(reference_extract(papers, span = c(2011, NA), id = "id"))
  expect_named(later$references, c("paper", "id", "reference", "citing_year", "cited_year", "work"))
  expect_equal(later$references$paper, c(2, 2, 3))
  expect_equal(later$references$id, c("B", "B", "C"))
  # The title counts the works without the NA of "(2019)" (review 2026-11-30: it counted NA as a work).
  expect_match(attr(later, "describe")$title, "3 references to 2 cited works")
  expect_error(quiet_refs(reference_extract(papers, id = "nope")), class = "scientometrics_bad_input")
  twice <- transform(papers, id = c("A", "A", "C"))
  expect_error(quiet_refs(reference_extract(twice, id = "id")), class = "scientometrics_bad_input")
})

test_that("the reference verbs refuse bad input by class and name the user's columns", {
  tidy <- data.frame(title = "x", year = 2010)
  expect_error(reference_extract(tidy), class = "scientometrics_bad_input")
  expect_error(reference_extract(tidy), "`references`")
  expect_error(reference_age(data.frame(references = NA_character_, year = 2010)), "`references` holds no reference")
  expect_error(reference_age(data.frame(CR = NA_character_, PY = 2010)), "`CR` holds no reference")
  papers <- cited_papers()
  bad <- list(list(identity = NULL), list(identity = NA_character_), list(identity = c("text", "work")),
              list(sep = ""), list(span = c(2012, 2010)), list(cores = 0), list(cores = Inf))
  lapply(bad, \(arguments) expect_error(quiet_refs(do.call(reference_extract, c(list(papers), arguments))),
                                        class = "scientometrics_bad_input"))
  lapply(list(list(recent = -1), list(old = 0), list(window = NA), list(window = 0), list(recent = 1.5)),
         \(arguments) expect_error(quiet_refs(do.call(reference_age, c(list(papers), arguments))),
                                   class = "scientometrics_bad_input"))
  lapply(list(list(n = 1), list(n = 2.5), list(window = 0), list(window = -2)),
         \(arguments) expect_error(quiet_refs(do.call(reference_turnover, c(list(papers), arguments))),
                                   class = "scientometrics_bad_input"))
  lapply(list(list(share = 0), list(share = 1.5), list(share = NA_real_), list(share = "a")),
         \(arguments) expect_error(quiet_refs(do.call(reference_concentration, c(list(papers), arguments))),
                                   class = "scientometrics_bad_input"))
  expect_error(reference_age(list(a = 1)), class = "scientometrics_bad_input")
  # A table keeps the identity and the ids it was read with.
  cited <- quiet_refs(reference_extract(papers))
  expect_error(reference_age(cited, identity = "text"), class = "scientometrics_bad_input")
  expect_error(reference_age(cited, id = "id"), class = "scientometrics_bad_input")
  expect_error(reference_extract(cited), class = "scientometrics_bad_input")
  expect_silent(reference_age(cited, identity = "work"))
})

test_that("reference_age() agrees with ages computed from the known years", {
  set.seed(31)
  cited_year <- sample(1950:2015, 60, replace = TRUE)
  citing <- sample(2000:2020, 40, replace = TRUE)
  cites <- lapply(citing, \(y) {
    eligible <- which(cited_year <= y & cited_year >= y - 100)
    eligible[sample.int(length(eligible), min(length(eligible), sample(1:8, 1)))]
  })
  papers <- built_corpus(citing, cites, cited_year)
  aged <- quiet_refs(reference_age(papers, recent = 5, old = 10))$ages
  # The oracle: every (paper, work) pair from the generating lists, ages by aggregate().
  pairs <- data.frame(paper = rep(seq_along(cites), lengths(cites)), year = rep(citing, lengths(cites)),
                      age = rep(citing, lengths(cites)) - cited_year[unlist(cites)])
  expected <- data.frame(year = sort(unique(pairs$year)),
                         mean_age = tapply(pairs$age, pairs$year, mean), median_age = tapply(pairs$age, pairs$year, median),
                         price_index = tapply(pairs$age <= 5, pairs$year, mean) * 100,
                         percent_old = tapply(pairs$age >= 10, pairs$year, mean) * 100,
                         dated = as.numeric(table(pairs$year)), row.names = NULL)
  expect_equal(aged$year, expected$year)
  expect_equal(aged[c("mean_age", "median_age", "price_index", "percent_old", "dated")],
               expected[c("mean_age", "median_age", "price_index", "percent_old", "dated")], ignore_attr = TRUE)
  per_paper <- quiet_refs(reference_age(papers, id = "id"))$papers
  expect_equal(per_paper$id, papers$id[per_paper$paper])
  expect_equal(per_paper$mean_age, as.numeric(tapply(pairs$age, pairs$paper, mean)[as.character(per_paper$paper)]))
  expect_equal(per_paper$sd_age, as.numeric(tapply(pairs$age, pairs$paper, \(a) if (length(a) > 1) sd(a) else NA)[
    as.character(per_paper$paper)]))
  # Invariants: the order of the papers changes nothing; shifting every year by 7 shifts the years only; the Price
  # index rises with `recent` and the old share falls with `old`.
  shuffled <- papers[sample(nrow(papers)), ]
  expect_equal(quiet_refs(reference_age(shuffled))$ages, aged)
  shifted <- built_corpus(citing + 7L, cites, cited_year + 7L)
  moved <- quiet_refs(reference_age(shifted))$ages
  expect_equal(moved$year, aged$year + 7)
  expect_equal(moved[setdiff(names(moved), "year")], aged[setdiff(names(aged), "year")])
  by_recent <- vapply(0:20, \(r) quiet_refs(reference_age(papers, recent = r))$ages$price_index, numeric(nrow(aged)))
  expect_true(all(apply(by_recent, 1L, \(row) all(diff(row) >= 0))))
  by_old <- vapply(1:30, \(o) quiet_refs(reference_age(papers, old = o))$ages$percent_old, numeric(nrow(aged)))
  expect_true(all(apply(by_old, 1L, \(row) all(diff(row) <= 0))))
  expect_true(all(aged$price_index >= 0 & aged$price_index <= 100))
})

test_that("reference_age() handles one year, references without a year and a span on a table", {
  one <- data.frame(references = "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2006)", year = 2010)
  single <- quiet_refs(reference_age(one))$ages
  # Ages 9 and 4: mean 6.5, median 6.5, Price index (age 5 or less) 50%, none 10 or older.
  expect_equal(unlist(single[c("year", "papers", "references", "dated", "mean_age", "median_age", "price_index",
                               "percent_old")], use.names = FALSE), c(2010, 1, 2, 2, 6.5, 6.5, 50, 0))
  undated <- quiet_refs(reference_age(data.frame(references = c("Lee A., Title, J", "Kim B., Other, K"),
                                                 year = c(2010, 2011))))
  expect_equal(undated$ages$dated, c(0, 0))
  expect_true(all(is.na(undated$ages$mean_age)))
  expect_equal(nrow(undated$papers), 0L)
  # A span given with a table keeps the same citing years as a span given with the papers.
  cited <- quiet_refs(reference_extract(cited_papers()))
  expect_equal(quiet_refs(reference_age(cited, span = c(2011, 2012))),
               quiet_refs(reference_age(cited_papers(), span = c(2011, 2012))))
})

# The class of work k in year y from its set of years alone: the oracle for .rf_demography().
brute_classes <- function(years_of, window = Inf) {
  do.call(rbind, lapply(names(years_of), \(work) {
    years <- years_of[[work]]
    do.call(rbind, lapply(years, \(y) {
      before <- any(years < y & years >= y - window)
      after <- any(years > y & years <= y + window)
      data.frame(work = work, year = y, class = if (before) if (after) "continuants" else "terminators" else
        if (after) "newcomers" else "transients", stringsAsFactors = FALSE)
    }))
  }))
}

test_that("reference_turnover() classes agree with a search of each work's years, with and without a window", {
  set.seed(5)
  cited_year <- rep(1990, 25)
  citing <- sample(2000:2012, 70, replace = TRUE)
  cites <- lapply(citing, \(y) sample(25, sample(1:4, 1)))
  papers <- built_corpus(citing, cites, cited_year)
  pairs <- unique(data.frame(work = as.character(unlist(cites)), year = rep(citing, lengths(cites))))
  years_of <- split(pairs$year, pairs$work)
  lapply(list(NULL, 2, 4), \(window) {
    moving <- quiet_refs(reference_turnover(papers, window = window))$turnover
    truth <- brute_classes(years_of, window %||% Inf)
    expected <- as.data.frame.matrix(table(factor(truth$year, levels = moving$year),
                                           factor(truth$class, levels = c("newcomers", "transients", "terminators",
                                                                          "continuants"))))
    edge <- window %||% 1
    known <- moving$year >= min(moving$year) + edge & moving$year <= max(moving$year) - edge
    expect_equal(as.matrix(moving[known, c("newcomers", "transients", "terminators", "continuants")]),
                 as.matrix(expected[known, ]), ignore_attr = TRUE)
    expect_true(all(is.na(moving$newcomers[!known])))
    expect_equal(rowSums(moving[known, c("newcomers", "transients", "terminators", "continuants")]), moving$works[known],
                 ignore_attr = TRUE)
  })
  # Retention and Jaccard from the sets of each year; both bounded.
  moving <- quiet_refs(reference_turnover(papers))$turnover
  sets <- split(pairs$work, pairs$year)
  retention <- vapply(2:length(sets), \(i) 100 * mean(sets[[i - 1]] %in% sets[[i]]), numeric(1))
  jaccard <- vapply(2:length(sets), \(i) length(intersect(sets[[i - 1]], sets[[i]])) / length(union(sets[[i - 1]], sets[[i]])),
                    numeric(1))
  expect_equal(moving$retention[-1], retention)
  expect_equal(moving$jaccard[-1], jaccard)
  expect_true(all(moving$jaccard[-1] >= 0 & moving$jaccard[-1] <= 1))
  # The order of the papers changes nothing; an unbounded window is no window.
  expect_equal(quiet_refs(reference_turnover(papers[sample(nrow(papers)), ]))$turnover, moving)
  expect_equal(quiet_refs(reference_turnover(papers, window = Inf))$turnover, moving)
})

test_that("reference_turnover() compares adjacent years only, and its rank correlation is Spearman's", {
  # Review 2026-11-30: across a year without references, retention compared years far apart.
  papers <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (2001)",
                                      "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
                                      "Kim J., T2, J, 2, pp. 3-4, (2005)", "Park S., T3, J, 3, pp. 5-6, (2008)"),
                       year = c(2010, 2011, 2014, 2015))
  expect_message(moving <- reference_turnover(papers)$turnover, "2014: the year before names no work")
  expect_equal(moving$retention, c(NA, 100, NA, 0))
  expect_equal(moving$jaccard, c(NA, 0.5, NA, 0))
  # Five works cited 5, 4, 3, 2, 1 times in 2010 and 1, 2, 3, 5, 4 times in 2011: rank differences 4, 2, 0, -3, -3,
  # sum of squares 38, rho = 1 - 6 * 38 / (5 * 24) = -0.9.
  first <- c(5, 4, 3, 2, 1)
  second <- c(1, 2, 3, 5, 4)
  cites <- c(lapply(seq_len(5), \(p) which(first >= p)), lapply(seq_len(5), \(p) which(second >= p)))
  ranked <- built_corpus(rep(c(2010, 2011), each = 5), cites, rep(2000, 5))
  rho <- quiet_refs(reference_turnover(ranked, n = 5))$turnover$top_rank_correlation
  expect_equal(rho[1], cor(first, second, method = "spearman"))
  expect_equal(rho[1], -0.9)
  expect_true(is.na(rho[2]))
  # With top = 3 only the three most cited of 2010 enter: counts 5, 4, 3 against 1, 2, 3.
  expect_equal(quiet_refs(reference_turnover(ranked, n = 3))$turnover$top_rank_correlation[1], -1)
})

test_that("reference_concentration() agrees with the textbook Gini, HHI and shares, and is scale-free", {
  set.seed(12)
  counts <- c(sample(1:30, 40, replace = TRUE), 120)
  # Each paper of 2010 cites one work; work k is cited by counts[k] papers.
  cites <- as.list(rep(seq_along(counts), counts))
  papers <- built_corpus(rep(2010, length(cites)), cites, rep(2000, length(counts)))
  measured <- quiet_refs(reference_concentration(papers, share = c(0.05, 0.1, 0.5)))$concentration
  n <- length(counts)
  gini <- sum(abs(outer(counts, counts, "-"))) / (2 * n^2 * mean(counts))
  shares <- counts / sum(counts)
  descending <- sort(counts, decreasing = TRUE)
  expect_equal(measured$works, n)
  expect_equal(measured$citations, sum(counts))
  expect_equal(measured$gini, gini)
  expect_equal(measured$hhi, sum(shares^2))
  expect_equal(measured$effective_entries, 1 / sum(shares^2))
  expect_equal(measured$top_5_percent_share, 100 * sum(descending[seq_len(ceiling(0.05 * n))]) / sum(counts))
  expect_equal(measured$top_50_percent_share, 100 * sum(descending[seq_len(ceiling(0.5 * n))]) / sum(counts))
  expect_equal(measured$entries_for_half, which(cumsum(descending) >= sum(counts) / 2)[1])
  # Every paper twice (each citation doubled) leaves every share unchanged; the order of the papers too.
  doubled <- quiet_refs(reference_concentration(rbind(papers, papers), share = c(0.05, 0.1, 0.5)))$concentration
  expect_equal(doubled[c("gini", "hhi", "top_5_percent_share", "entries_for_half")],
               measured[c("gini", "hhi", "top_5_percent_share", "entries_for_half")])
  expect_equal(quiet_refs(reference_concentration(papers[sample(nrow(papers)), ], share = c(0.05, 0.1, 0.5))),
               quiet_refs(reference_concentration(papers, share = c(0.05, 0.1, 0.5))))
  # Bounds: Gini at most (n - 1) / n; the shares rise with `top` and stay within 0-100.
  expect_lte(measured$gini, (n - 1) / n)
  expect_true(measured$top_5_percent_share <= measured$top_10_percent_share &&
                measured$top_10_percent_share <= measured$top_50_percent_share && measured$top_50_percent_share <= 100)
  # Equal counts: no concentration.
  even <- built_corpus(rep(2010, 12), as.list(rep(1:4, 3)), rep(2000, 4))
  flat <- quiet_refs(reference_concentration(even))$concentration
  expect_equal(c(flat$gini, flat$hhi, flat$effective_entries), c(0, 0.25, 4))
})

test_that("reference_concentration() names one column per share, as its percent", {
  # Review 2026-11-30: format() of the vector gave "top_1.0_percent_share"; a share asked twice gave two columns.
  measured <- quiet_refs(reference_concentration(cited_papers()))$concentration
  expect_named(measured, c("year", "works", "citations", "gini", "hhi", "effective_entries", "top_0.1_percent_share",
                           "top_1_percent_share", "top_10_percent_share", "entries_for_half", "percent_entries_for_half"))
  twice <- quiet_refs(reference_concentration(cited_papers(), share = c(0.5, 0.1, 0.5)))$concentration
  expect_named(twice, c("year", "works", "citations", "gini", "hhi", "effective_entries", "top_10_percent_share",
                        "top_50_percent_share", "entries_for_half", "percent_entries_for_half"))
})

# ---- reference_survival(), reference_trajectories(), reference_bursts(), reference_periods() -------------
# Review 2026-11-30 (oracles, invariants and errors). One paper per citation: `cites` is a data frame with the work
# number `k`, its year `cited` and the citing `year`; work k is "Writer<two letters> A., Work <k>, J, 1, pp. k-(k+1),
# (cited)".
one_per_citation <- function(cites) {
  family <- paste0("Writer", LETTERS[(cites$k - 1) %/% 26 + 1], LETTERS[(cites$k - 1) %% 26 + 1])
  data.frame(references = sprintf("%s A., Work %d, J, 1, pp. %d-%d, (%d)", family, cites$k, cites$k, cites$k + 1L,
                                  cites$cited),
             year = cites$year, stringsAsFactors = FALSE)
}
shuffled <- function(papers, seed) {
  set.seed(seed)
  papers[sample(nrow(papers)), , drop = FALSE]
}

# Five works first cited in 2000, data to 2010, buffer 2 (an end only when last cited in 2008 or before):
# W1 2000 (1 year), W2 2000-2001 (2 years), W3 2000 and 2002 (3 years), W4 last cited 2009 and W5 2010 (followed).
survival_corpus <- function() {
  one_per_citation(data.frame(k = c(1, 2, 2, 3, 3, 4, 4, 5, 5), cited = 1990,
                              year = c(2000, 2000, 2001, 2000, 2002, 2000, 2009, 2000, 2010)))
}

test_that("reference_survival() gives the Kaplan-Meier estimate and Greenwood limits computed by hand", {
  lasting <- quiet_refs(reference_survival(survival_corpus(), buffer = 2))
  cohort <- lasting$cohorts
  # W1 is cited in one year only: 1 of 5 = 20%. Three have ended, two are followed to 2010.
  expect_equal(unlist(cohort[c("cohort", "works", "percent_once", "followed", "ended", "still_cited", "percent_ended")],
                      use.names = FALSE), c(2000, 5, 20, 5, 3, 2, 60))
  curve <- lasting$survival
  # Exits can be seen for 2008 - 2000 + 1 = 9 years. S = 4/5, then 4/5 * 3/4, then 3/5 * 2/3; flat after.
  expect_equal(curve$years, 1:9)
  expect_equal(curve$at_risk, c(5, 4, 3, 2, 2, 2, 2, 2, 2))
  expect_equal(curve$exits, c(1, 1, 1, 0, 0, 0, 0, 0, 0))
  expect_equal(curve$survival, c(0.8, 0.6, 0.4, rep(0.4, 6)))
  # Greenwood on the log scale: sum of e / (n (n - e)) = 1/20, + 1/12, + 1/6.
  spread <- sqrt(cumsum(c(1 / 20, 1 / 12, 1 / 6, rep(0, 6))))
  z <- stats::qnorm(0.975)
  expect_equal(curve$lower, curve$survival * exp(-z * spread))
  expect_equal(curve$upper, pmin(1, curve$survival * exp(z * spread)))
  # S first reaches 0.5 or less at year 3.
  expect_equal(cohort$median_years, 3)
})

test_that("reference_survival() agrees with survival::survfit() on the same durations", {
  skip_if_not_installed("survival")
  set.seed(31)
  cites <- do.call(rbind, lapply(seq_len(40), \(k) {
    first <- sample(2000:2006, 1)
    years <- sort(unique(c(first, sample(first:2015, sample(0:4, 1), replace = TRUE))))
    data.frame(k = k, cited = 1990, year = years)
  }))
  # The data end in 2015.
  cites <- rbind(cites, data.frame(k = 41, cited = 1990, year = 2015))
  papers <- one_per_citation(cites)
  lasting <- quiet_refs(reference_survival(papers, buffer = 3))
  first <- tapply(cites$year, cites$k, min)
  last <- tapply(cites$year, cites$k, max)
  ended <- last <= 2015 - 3
  time <- ifelse(ended, last - first + 1, 2015 - first)
  checked <- vapply(split(lasting$survival, lasting$survival$cohort), \(mine) {
    inside <- first == mine$cohort[1L]
    km <- survival::survfit(survival::Surv(time[inside], ended[inside]) ~ 1, conf.type = "log")
    theirs <- summary(km, times = mine$years, extend = TRUE)
    isTRUE(all.equal(theirs$surv, mine$survival)) && isTRUE(all.equal(theirs$n.risk, mine$at_risk)) &&
      isTRUE(all.equal(theirs$lower, mine$lower)) && isTRUE(all.equal(theirs$upper, mine$upper))
  }, logical(1))
  expect_true(length(checked) >= 5L)
  expect_true(all(checked))
})

test_that("reference_survival() is unchanged by row order, keeps its invariants, and always has a survival table", {
  papers <- survival_corpus()
  expect_identical(quiet_refs(reference_survival(shuffled(papers, 1), buffer = 2)),
                   quiet_refs(reference_survival(papers, buffer = 2)))
  set.seed(5)
  random <- one_per_citation(data.frame(k = sample(1:20, 200, replace = TRUE), cited = 1990,
                                        year = sample(2000:2015, 200, replace = TRUE)))
  lasting <- quiet_refs(reference_survival(random, buffer = 1))
  curves <- lasting$survival
  expect_true(all(curves$lower <= curves$survival + 1e-12 & curves$survival <= curves$upper + 1e-12, na.rm = TRUE))
  expect_true(all(vapply(split(curves$survival, curves$cohort), \(s) all(diff(s) <= 1e-12), logical(1))))
  expect_equal(lasting$cohorts$ended + lasting$cohorts$still_cited, lasting$cohorts$followed)
  # Review 2026-11-30: with a buffer longer than the data no exit can be seen; the survival table used to vanish.
  none <- quiet_refs(reference_survival(papers, buffer = 50))
  expect_named(none, c("cohorts", "survival"))
  expect_named(none$survival, c("cohort", "years", "at_risk", "exits", "survival", "lower", "upper"))
  expect_equal(nrow(none$survival), 0L)
  expect_true(is.na(none$cohorts$percent_ended))
  skip_if_not_installed("ggplot2")
  expect_error(plot(none), class = "scientometrics_bad_input")
})

test_that("reference_trajectories() codes the published contingency table of Thor and colleagues (2018)", {
  # Table 4 of Thor, Bornmann, Marx and Mutz (2018): four works of 1970 cited 1980-1985, observed counts, and the
  # published sequences (CR A "---0++", B "000000", C "++-0--", D "--++0-").
  observed <- rbind(A = c(6, 5, 0, 17, 24, 21), B = c(9, 9, 5, 10, 8, 9), C = c(20, 34, 0, 16, 5, 6),
                    D = c(6, 10, 15, 25, 15, 5))
  published <- c(A = "---0++", B = "000000", C = "++-0--", D = "--++0-")
  codes <- vapply(rownames(observed), \(w) paste(.rf_codes(observed[w, ], colSums(observed), sum(observed))$codes,
                                                 collapse = ""), character(1))
  expect_identical(codes, published)
  # The same table through the verb: one paper per citation.
  cells <- expand.grid(k = 1:4, year = 1980:1985)
  cells$n <- as.vector(observed)
  cites <- data.frame(k = rep(cells$k, cells$n), cited = 1970, year = rep(cells$year, cells$n))
  paths <- quiet_refs(reference_trajectories(one_per_citation(cites), n = Inf, min_citations = 1))$trajectories
  by_work <- stats::setNames(paths$sequence, LETTERS[as.integer(sub("^.*Work ([0-9]+),.*$", "\\1", paths$reference))])
  expect_identical(by_work[c("A", "B", "C", "D")], published)
  # A sequence depends on the whole cohort of its year, not on which works are typed (review 2026-11-30: the
  # expected counts came from the typed works only, so the codes moved with `min_citations`).
  fewer <- quiet_refs(reference_trajectories(one_per_citation(cites), n = Inf, min_citations = 75))$trajectories
  typed <- !is.na(fewer$sequence)
  expect_true(any(typed) && !all(typed))
  expect_identical(fewer$sequence[typed], paths$sequence[match(fewer$work[typed], paths$work)])
})

test_that("reference_trajectories() gives the beauty coefficient and peak computed by hand", {
  # Work 1 (2000) cited 1, 0, 0, 6, 2 times in 2000-2004; work 2 (1990) is older than the corpus.
  cites <- data.frame(k = c(1, rep(1, 6), 1, 1, 2, 2, 2), cited = c(rep(2000, 9), rep(1990, 3)),
                      year = c(2000, rep(2003, 6), 2004, 2004, 2001, 2002, 2004))
  expect_message(paths <- reference_trajectories(one_per_citation(cites), min_citations = 1), "older than the corpus")
  sleeper <- subset(paths$trajectories, cited_year == 2000)
  # Peak 2003 (t_m = 3); line 1, 8/3, 13/3, 6: B = 0 + 8/3 + 13/3 + 0 = 7. Distances |5t - 3c_t + 3|: 0, 8, 13, 0,
  # so the awakening is t = 2, 2002.
  expect_equal(c(sleeper$citations, sleeper$first_cited, sleeper$last_cited, sleeper$peak_year, sleeper$peak_citations,
                 sleeper$years_to_peak, sleeper$awakening_year), c(9, 2000, 2004, 2003, 6, 3, 2002))
  expect_equal(sleeper$beauty, 7)
  old <- subset(paths$trajectories, cited_year == 1990)
  expect_true(is.na(old$beauty) && is.na(old$awakening_year))
  # Each work is alone in its cited year: nothing to compare it with, so no sequence and no type.
  expect_true(all(is.na(paths$trajectories$sequence)) && all(is.na(paths$trajectories$type)))
  # Invariants: the counts add up to the citations, the peak lies between the first and the last citation.
  totals <- tapply(paths$counts$citations, paths$counts$work, sum)
  expect_equal(as.vector(totals[paths$trajectories$work]), paths$trajectories$citations)
  table <- paths$trajectories
  expect_true(all(table$first_cited <= table$peak_year & table$peak_year <= table$last_cited))
  expect_equal(table$years_to_peak, table$peak_year - table$cited_year)
  expect_identical(quiet_refs(reference_trajectories(shuffled(one_per_citation(cites), 2), min_citations = 1)), paths)
  # A citation by a paper older than the work is left out, and said.
  early <- one_per_citation(data.frame(k = c(1, 1), cited = 2005, year = c(2004, 2006)))
  expect_message(reference_trajectories(early, min_citations = 1), "older than the work they cite")
})

test_that("reference_bursts() weighs a burst as Kleinberg's cost difference computed by hand", {
  # Ten papers a year 2006-2014; Lee is cited by 1 paper a year and by 8 in 2010 and 2011 (23 in all).
  years <- rep(2006:2014, each = 10)
  lee <- unlist(lapply(2006:2014, \(y) if (y %in% 2010:2011) c(rep(TRUE, 8), rep(FALSE, 2)) else c(TRUE, rep(FALSE, 9))))
  own <- sprintf("Own A., Unique %d, J, %d, pp. 1-2, (2000)", seq_along(years), seq_along(years))
  papers <- data.frame(references = ifelse(lee, paste(own, "Lee A., T1, J, 1, pp. 1-9, (2001)", sep = "; "), own),
                       year = years)
  burst <- quiet_refs(reference_bursts(papers, min_citations = 5))$bursts
  p0 <- 23 / 90
  p1 <- 2 * p0
  # Per burst year: sigma_0 - sigma_1 = r log(p1 / p0) + (d - r) log((1 - p1) / (1 - p0)), with r = 8, d = 10.
  expect_equal(burst$weight, 2 * (8 * log(p1 / p0) + 2 * log((1 - p1) / (1 - p0))))
  # A burst is worth at least the cost of entering it, gamma log(years).
  expect_true(burst$weight >= log(9))
  expect_identical(quiet_refs(reference_bursts(shuffled(papers, 3), min_citations = 5)), quiet_refs(reference_bursts(papers, min_citations = 5)))
})

test_that("reference_bursts() bursts are worth their entry cost and an empty result keeps its columns", {
  set.seed(12)
  cites <- data.frame(k = sample(1:8, 600, replace = TRUE), cited = 1995, year = sample(2000:2012, 600, replace = TRUE))
  hot <- data.frame(k = 9, cited = 1995, year = rep(2005:2006, 30))
  found <- quiet_refs(reference_bursts(one_per_citation(rbind(cites, hot)), n = Inf, gamma = 0.5, min_citations = 5))$bursts
  expect_true(nrow(found) >= 1L)
  expect_true(all(found$weight >= 0.5 * log(13) - 1e-9))
  expect_true(all(found$end - found$start + 1 == found$years))
  expect_false(is.unsorted(-found$weight))
  # Every work cited at the same rate each year: nothing bursts; the table has no rows and the same columns.
  flat <- one_per_citation(data.frame(k = rep(1:3, 10), cited = 1995, year = rep(2000:2009, each = 3)))
  expect_message(none <- reference_bursts(flat, min_citations = 2), "0 bursts")
  expect_named(none$bursts, c("reference", "cited_year", "start", "end", "years", "citations", "weight", "work"))
  expect_equal(nrow(none$bursts), 0L)
  skip_if_not_installed("ggplot2")
  expect_error(plot(none), class = "scientometrics_bad_input")
})

test_that("multi-RPYS deviations and ranks agree with the five-year median computed by hand", {
  # Papers of 2005-2006 cite the years 2000-2006 1, 5, 1, 1, 9, 1, 1 times. Every five-year median is 1 (also at
  # the ends, by Tukey's rule), so the deviations are 0, 4, 0, 0, 8, 0, 0.
  counts <- c(1, 5, 1, 1, 9, 1, 1)
  cites <- data.frame(k = seq_len(sum(counts)), cited = rep(2000:2006, counts), year = 2006)
  cites$year[1] <- 2005
  roots <- quiet_refs(reference_periods(one_per_citation(cites), width = 5, n = 2))
  periods <- roots$periods
  expect_equal(unique(periods$period), "2005-2006")
  expect_equal(periods$references, counts)
  expect_equal(periods$median, rep(1, 7))
  expect_equal(periods$deviation, c(0, 4, 0, 0, 8, 0, 0))
  # Ranks: the largest deviation is 7, the next 6, the five zeros share 1 to 5 (3 each).
  expect_equal(periods$rank, c(3, 6, 3, 3, 7, 3, 3))
  expect_equal(subset(periods, peak)$cited_year, c(2001, 2004))
  expect_identical(quiet_refs(reference_periods(shuffled(one_per_citation(cites), 4), width = 5, n = 2)), roots)
})

test_that("multi-RPYS names a short last period by its years and counts only the years it spans", {
  # Review 2026-11-30: data of 1990-2010 cut in fives ends with 2010 alone; it was labelled "2010-2014" and
  # counted five years in `years_spanned`.
  years <- rep(1990:2010, each = 2)
  papers <- data.frame(year = years, references = paste("Pavlov I., Conditioned reflexes, (1927)",
                                                        sprintf("Lee A., T%d, J, 1, pp. 1-9, (%d)", seq_along(years), years - 5),
                                                        sep = "; "))
  roots <- quiet_refs(reference_periods(papers, width = 5, n = 1))
  expect_equal(unique(roots$periods$period), c("1990-1994", "1995-1999", "2000-2004", "2005-2009", "2010"))
  pavlov <- subset(roots$peaks, cited_year == 1927)
  expect_equal(c(pavlov$periods, pavlov$years_spanned), c(5, 21))
  expect_identical(pavlov$last_period, "2010")
  # Within each period the ranks run from 1 to the number of cited years and sum to n (n + 1) / 2.
  sums <- tapply(roots$periods$rank, roots$periods$period, sum)
  sizes <- tapply(roots$periods$rank, roots$periods$period, length)
  expect_equal(as.vector(sums), as.vector(sizes * (sizes + 1) / 2))
  # A reference to a year after its period ends (in press) is left out, and said.
  ahead <- data.frame(year = c(2000, 2001), references = c("Lee A., T1, J, 1, pp. 1-9, (2003)", "Kim J., T2, J, 2, pp. 3-4, (1990)"))
  expect_message(reference_periods(ahead, width = 2), "after the end of their period")
})

test_that("the four verbs refuse bad arguments and data by class", {
  papers <- survival_corpus()
  refuse <- \(verb, arguments) expect_error(quiet_refs(do.call(verb, c(list(papers), arguments))),
                                             class = "scientometrics_bad_input")
  lapply(list(list(buffer = -1), list(buffer = 1.5), list(min_citations = 0), list(conf_level = 1),
              list(conf_level = NA_real_), list(identity = "doi"), list(sep = NA)), \(a) refuse(reference_survival, a))
  lapply(list(list(n = 0), list(n = NA), list(min_citations = -1), list(identity = NULL)),
         \(a) refuse(reference_trajectories, a))
  lapply(list(list(s = 1), list(s = Inf), list(s = "2"), list(gamma = 0), list(gamma = Inf), list(n = 0),
              list(min_citations = 1.5)), \(a) refuse(reference_bursts, a))
  lapply(list(list(width = 0), list(width = Inf), list(n = 0), list(cited_span = c(2000, 1990)),
              list(cited_span = c(1800, 1810)), list(cited_span = "1990")), \(a) refuse(reference_periods, a))
  verbs <- list(reference_survival, reference_trajectories, reference_bursts, reference_periods)
  lapply(verbs, \(verb) {
    expect_error(verb(data.frame(title = "x", year = 2010)), "`references`", class = "scientometrics_bad_input")
    expect_error(verb(data.frame(references = c(NA, ""), year = 2010:2011)), class = "scientometrics_bad_input")
    expect_error(verb(papers[0, ]), class = "scientometrics_bad_input")
  })
  # A table read once gives what the papers give, and `span` keeps its citing years.
  cited <- quiet_refs(reference_extract(papers))
  expect_identical(quiet_refs(reference_survival(cited, buffer = 2, span = c(2000, 2009))),
                   quiet_refs(reference_survival(papers, buffer = 2, span = c(2000, 2009))))
})

# ---- Codex review 2026-11-30 (reports/codex-review-reference-dynamics-A.md and -B.md) ------------------------------
# Each test names the finding it closes; each failed on the code before the fix.

test_that("Codex A-7, B-S7, B-Tr3, B-B3, B-M6: every reference verb refuses infinite or fractional citing years", {
  one <- "Lee A., T1, J, 1, pp. 1-9, (1990)"
  bad_years <- list(data.frame(references = one, year = c(2000, Inf)),
                    data.frame(references = one, year = c(2000, 2000.5, 2003)))
  verbs <- list(reference_extract, reference_age, reference_turnover, reference_concentration, reference_survival,
                \(data) reference_trajectories(data, min_citations = 1), \(data) reference_bursts(data, min_citations = 1),
                reference_periods)
  lapply(bad_years, \(papers) lapply(verbs, \(verb) {
    expect_error(quiet_refs(verb(papers)), class = "scientometrics_bad_input")
  }))
  # Before: reference_age() gave mean age Inf for the citing year Inf, and trajectories failed unclassed.
  # A missing year is still left out, with a message, not refused.
  expect_message(reference_age(data.frame(references = one, year = c(2000, NA))), "papers without a year are left out")
})

test_that("Codex A-2: a short or non-Latin name is a work; a year or a page alone is not", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  papers <- data.frame(references = "AI (2001); Иванов И., Т, Ж, 1, pp. 1-2, (2001); (2019); (2019), pp. 3-9; n.d.",
                       year = 2020)
  cited <- quiet_refs(reference_extract(papers))$references
  expect_equal(cited$work, c("AI|2001|TAI", "ИВАНОВ|2001|P1", NA, NA, NA))
  text <- quiet_refs(reference_extract(papers, identity = "text"))$references
  expect_equal(!is.na(text$work), c(TRUE, TRUE, FALSE, FALSE, FALSE))
  expect_equal(.rf_names_no_work(c("AI (2001)", "(2019)", "(2019), pp. 3-9", "Vol. 3, p. 5", "n.d.", "Ng A. (2001)", NA)),
               c(FALSE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE))
  # The ages still count every dated reference, named or not: four of the five have a year.
  expect_equal(quiet_refs(reference_age(papers))$ages$dated, 4)
})

test_that("a span is the papers of its years: the keys are made among their references alone", {
  # Lee 2020 page 1 is cited in volumes V1 and V2 (two works) and once without a volume. In the whole data the
  # volume-less spelling cannot be placed; among the papers of 2021 there is one volume, and it is that work.
  papers <- data.frame(references = c("LEE A, 2020, J, V1, P1; Lee A., T, J, 1, pp. 1-9, (2020)", "LEE A, 2020, J, V2, P1"),
                       year = c(2021, 2022))
  whole <- quiet_refs(reference_extract(papers))$references
  expect_equal(whole$work, c("LEE|2020|P1|V1", "LEE|2020|P1", "LEE|2020|P1|V2"))
  cut <- quiet_refs(reference_extract(papers, span = c(2021, 2021)))$references
  alone <- quiet_refs(reference_extract(papers[papers$year == 2021, ]))$references
  expect_equal(cut, alone)
  expect_equal(cut$work, "LEE|2020|P1")
  expect_equal(quiet_refs(reference_age(papers, span = c(2021, 2021)))$ages, quiet_refs(reference_age(papers[papers$year == 2021, ]))$ages)
  # `paper` stays the row of the data as given.
  expect_equal(quiet_refs(reference_extract(papers, span = c(2022, 2022)))$references$paper, 2L)
  expect_equal(rownames(cut), "1")
})

test_that("Codex A-8: identifiers are checked over every paper, and a blank one is refused", {
  papers <- data.frame(id = c("P1", " "), references = "Lee A., T1, J, 1, pp. 1-9, (2001)", year = c(2010, 2011))
  expect_error(quiet_refs(reference_extract(papers, id = "id")), class = "scientometrics_bad_input")
  # A missing identifier outside the span is refused too: the contract is over the data, not the span.
  papers$id <- c("P1", NA)
  expect_error(quiet_refs(reference_extract(papers, id = "id", span = c(2010, 2010))), class = "scientometrics_bad_input")
})

test_that("Codex A-age-4: cov_age is a number also when no paper has a dated reference", {
  aged <- quiet_refs(reference_age(data.frame(references = "Lee A., A title, J", year = 2010)))
  expect_equal(nrow(aged$papers), 0L)
  expect_type(aged$papers$cov_age, "double")
  # A paper whose references are all of its own year has mean age 0: cov_age NA, still a number.
  same <- quiet_refs(reference_age(data.frame(references = "Lee A., T1, J, 1, pp. 1-9, (2010); Kim J., T2, J, 2, pp. 3-4, (2010)",
                                              year = 2010)))
  expect_type(same$papers$cov_age, "double")
  expect_true(is.na(same$papers$cov_age))
})

test_that("Codex A-turnover: top is 3 or more, cut-off ties and missing neighbours are said, and the ends are the years observed", {
  expect_error(quiet_refs(reference_turnover(cited_papers(), n = 2)), class = "scientometrics_bad_input")
  # 2010 cites works 1-4 three, two, one and one times; with top = 3 works 3 and 4 tie at the cut-off.
  ranked <- built_corpus(c(rep(2010, 3), rep(2011, 3)), list(1:4, 1:2, 1, c(1, 3), c(2, 4), 1), rep(2000, 4))
  expect_message(reference_turnover(ranked, n = 3), "2010: works tied at the cut-off of the top 3")
  # 2010, 2011 and 2013: 2011 has no next year, 2013 no previous one; each is said with the measure it loses.
  gap <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (2001)", "Lee A., T1, J, 1, pp. 1-9, (2001)",
                                   "Lee A., T1, J, 1, pp. 1-9, (2001)"), year = c(2010, 2011, 2013))
  expect_message(reference_turnover(gap), "2013: the year before names no work; retention and jaccard are NA")
  expect_message(reference_turnover(gap), "2011: the year after names no work; top_rank_correlation is NA")
  # 2013 has references that name no work: it is a year observed, so 2012 is not at the end of the data, and Kim
  # (cited 2011 and 2012, not 2013) is a terminator in 2012. Before, 2012 was NA.
  observed <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (2001)",
                                        "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
                                        "Kim J., T2, J, 2, pp. 3-4, (2005)", "(2001)"), year = 2010:2013)
  moving <- quiet_refs(reference_turnover(observed))$turnover
  expect_equal(moving$year, 2010:2012)
  expect_equal(unlist(moving[3, c("newcomers", "transients", "terminators", "continuants")], use.names = FALSE), c(0, 0, 1, 0))
})

test_that("Codex A-concentration: the top 7% of 100 works is 7 works, and close shares get distinct names", {
  expect_equal(.bb_concentration(rep(1, 100), 0.07)[["top_7_percent_share"]], 7)
  expect_equal(.bb_concentration(rep(1, 100), 0.0701)[["top_7.01_percent_share"]], 8)
  # Every boundary k/100 for k = 1..100 gives k works of 100 equal ones.
  shares <- .bb_concentration(rep(1, 100), seq_len(100) / 100)
  expect_equal(unname(shares[grep("^top_", names(shares))]), as.numeric(seq_len(100)))
  even <- built_corpus(rep(2010, 100), as.list(seq_len(100)), rep(2000, 100))
  expect_equal(quiet_refs(reference_concentration(even, share = 0.07))$concentration$top_7_percent_share, 7)
  # Names do not depend on options(digits), and two shares that differ in the 11th digit are two columns.
  old <- options(digits = 3)
  on.exit(options(old), add = TRUE)
  named <- names(quiet_refs(reference_concentration(cited_papers(), share = c(0.1, 0.10000000001)))$concentration)
  expect_equal(grep("^top_", named, value = TRUE), c("top_10_percent_share", "top_10.000000001_percent_share"))
  expect_false(anyDuplicated(named) > 0L)
  # The documented example: splitting (2, 2) into (2, 1, 1) raises the Gini and lowers the HHI.
  before <- .bb_concentration(c(2, 2), 0.5)
  after <- .bb_concentration(c(2, 1, 1), 0.5)
  expect_equal(c(before[["gini"]], after[["gini"]]), c(0, 1 / 6))
  expect_equal(c(before[["hhi"]], after[["hhi"]]), c(1 / 2, 3 / 8))
})

test_that("Codex B-S2, S4, S5: survival ends with the last year with a reference, reaches one half within rounding, and refuses an infinite limit", {
  # A named citation in 2000 and a paper of 2004 citing only "(1999)": the data end in 2004, so 2000 <= 2004 - 3 is
  # an end. Before, the end was the last year with a named work (2000) and nothing had ended.
  papers <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (1990)", "(1999)"), year = c(2000, 2004))
  cohort <- quiet_refs(reference_survival(papers, buffer = 3))$cohorts
  expect_equal(unlist(cohort[c("ended", "still_cited", "percent_ended", "median_years")], use.names = FALSE), c(1, 0, 100, 1))
  # First crossing, with a tolerance of rounding; the first year when the curve is exactly one half.
  expect_equal(.rf_first_half(1:3, c(0.9, 0.5 + 1e-15, 0.4)), 2)
  expect_equal(.rf_first_half(1:3, c(0.9, 0.6, NA)), NA_real_)
  # 13/24 x 12/13 is one half, but comes out as 0.5000000000000001: the first crossing is still year 2.
  expect_gt((1 - 11 / 24) * (1 - 1 / 13), 0.5)
  expect_equal(.rf_first_half(1:3, c(1 - 11 / 24, (1 - 11 / 24) * (1 - 1 / 13), 0.2)), 2)
  # Two exits at ages 1 and 3 of two works: the curve is 0.5 from age 1; the median is 1 (survfit's would be 2).
  two <- one_per_citation(data.frame(k = c(1, 2, 2, 2, 3), cited = 1990, year = c(2000, 2000, 2001, 2002, 2010)))
  # (The second cohort, 2010, has no year in which an end can be seen: NA.)
  expect_equal(quiet_refs(reference_survival(two, buffer = 3))$cohorts$median_years, c(1, NA))
  # (Round 2: the level 1 - eps/2 was refused here; .ay_survival() now takes the quantile from the upper tail, so
  # it is accepted and tested below.)
})

test_that("Codex B-B1: the burst state exists only when s p0 <= 1, with no cap at 0.9999 (Kleinberg, section 4)", {
  # p0 = 0.95, s p0 = 1.9: no burst state. Before, the cap made a burst state with p1 = 0.9999.
  high <- .rf_burst_states(matrix(c(90, 100), 1), matrix(100, 1, 2), 2, 1)
  expect_false(high$allowed)
  expect_equal(as.vector(high$states), c(0, 0))
  # p0 = 0.5, p1 = 1 exactly: the year with every paper citing the work gains 100 log 2 (before: with 0.9999).
  edge <- .rf_burst_states(matrix(c(0, 100), 1), matrix(100, 1, 2), 2, 1)
  expect_true(edge$allowed)
  expect_equal(edge$gain[1, 2], 100 * log(2))
  expect_equal(edge$gain[1, 1], -Inf)
  # Before, the burst rate fell below the base rate and a year with no citation was a burst.
  reversed <- .rf_burst_states(matrix(c(0, 40000), 1), matrix(c(1, 40000), 1), 2, 1)
  expect_equal(as.vector(reversed$states), c(0, 0))
  # The public verb says how many works have no burst state.
  every <- data.frame(references = rep("Lee A., T1, J, 1, pp. 1-9, (2001)", 6), year = rep(2010:2012, each = 2))
  expect_message(reference_bursts(every, min_citations = 2), "1 works are cited so often")
})

test_that("Codex B-M1, M2: multi-RPYS leaves out the references it says it leaves out, and filters never move a period", {
  # A 2000 paper citing only a 2001 work: nothing is left, refused (before: a 2001 row in period 2000).
  ahead <- data.frame(references = "Lee A., T1, J, 1, pp. 1-9, (2001)", year = 2000)
  expect_error(quiet_refs(reference_periods(ahead)), class = "scientometrics_bad_input")
  # With one reference of 1990 beside it, the 2001 reference is not a cited year of the period.
  mixed <- data.frame(references = "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (1990)", year = 2000)
  periods <- quiet_refs(reference_periods(mixed))$periods
  expect_equal(periods$cited_year, 1990)
  expect_equal(periods$references, 1)
  # Papers of 2000, 2005 and 2010; only the 2005 one cites 1990. With cited_span 1990 the three periods stay.
  three <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (1995)", "Kim A., T1, J, 1, pp. 1-9, (1990)",
                                     "Ray A., T1, J, 1, pp. 1-9, (1995)"), year = c(2000, 2005, 2010))
  kept <- quiet_refs(reference_periods(three, cited_span = c(1990, 1990)))$periods
  expect_equal(kept$period, c("2000-2004", "2005-2009", "2010"))
  expect_equal(kept$references, c(0, 1, 0))
  expect_false(any(kept$peak))
})

test_that("Codex B-Tr1: the awakening year is the farthest from the line, above it as below", {
  # c(0, 9, 10): the middle year is above the line from 0 to 10 and is still the awakening (Ke and colleagues).
  expect_equal(.rf_beauty(c(0, 9, 10))[["awakening"]], 1)
  expect_equal(.rf_beauty(c(0, 9, 10))[["beauty"]], (5 - 9) / 9)
})

test_that("Codex A-1: a Vancouver reference and a Scopus author list written with ';' are one reference each", {
  # The splitter (.ct_split(), R/citations.R) joins the rest of a reference back; before, the Vancouver reference
  # became two pieces without a year and "Kim J." became a work of its own.
  papers <- data.frame(references = c("Lee A. Title. J. 2001;1(2):1-9.; Kim J. Other. K. 2005;3:4-5.",
                                      "Kim J.; Lee A., A title, J, 1, pp. 1-9, (2001)"), year = 2010)
  cited <- quiet_refs(reference_extract(papers))$references
  expect_equal(cited$cited_year, c(2001, 2005, 2001))
  expect_equal(cited$work, c("LEE|2001|P1", "KIM|2005|P4", "KIM|2001|P1"))
})

# ---- Codex re-review, round 2 (reports/codex-rereview-reference-dynamics-A.md and -B.md) ---------------------------

test_that("Codex N4: a citing year within rounding of a whole year is that year, for span from papers and from a table", {
  papers <- data.frame(references = "Lee A., T1, J, 1, pp. 1-9, (2001)", year = 2020 - 1e-9)
  # Before: the raw span was tested on the unrounded year and refused "no paper has a year from 2020 to 2020".
  cut <- quiet_refs(reference_extract(papers, span = c(2020, 2020)))$references
  expect_equal(cut$citing_year, 2020)
  expect_identical(quiet_refs(reference_age(papers, span = c(2020, 2020))),
                   quiet_refs(reference_age(quiet_refs(reference_extract(papers)), span = c(2020, 2020))))
  # A bad span still fails before the references are read, by class.
  expect_error(quiet_refs(reference_extract(papers, span = c(2021, 2020))), class = "scientometrics_bad_input")
  expect_error(quiet_refs(reference_extract(papers, span = c(1990, 1991))), class = "scientometrics_bad_input")
})

test_that("Codex B (round 2): a table given again has its citing years checked like the papers'", {
  papers <- one_per_citation(data.frame(k = c(1, 1, 2), cited = 1990, year = c(2000, 2001, 2003)))
  verbs <- list(reference_age, reference_turnover, reference_concentration, reference_survival,
                \(data) reference_trajectories(data, min_citations = 1), \(data) reference_bursts(data, min_citations = 1),
                reference_periods)
  lapply(c(2000.5, Inf), \(bad) {
    table <- quiet_refs(reference_extract(papers))
    table$references$citing_year[2] <- bad
    lapply(verbs, \(verb) expect_error(quiet_refs(verb(table)), class = "scientometrics_bad_input"))
  })
  # A year within rounding of a whole year in a table is that year: the result is the papers'.
  near <- quiet_refs(reference_extract(papers))
  near$references$citing_year[2] <- 2001 + 1e-10
  expect_equal(quiet_refs(reference_survival(near))$cohorts, quiet_refs(reference_survival(papers))$cohorts)
})

test_that("Codex A-table-5 / N8 (round 2): references of one key that state different DOIs are different works", {
  papers <- data.frame(references = c("LEE A, 2001, J X, V1, P1, DOI 10.1234/AAA; LEE A, 2001, J Y, V1, P1, DOI 10.1234/BBB",
                                      "LEE A, 2001, J X, V1, P1"), year = c(2010, 2011))
  expect_message(cited <- reference_extract(papers), "1 keys held references with different DOIs \\(as parsed\\) and were split")
  # Two works by DOI; the spelling without a DOI cannot be placed and keeps the key without one.
  expect_equal(cited$references$work, c("LEE|2001|P1|D10.1234/AAA", "LEE|2001|P1|D10.1234/BBB", "LEE|2001|P1"))
  # One DOI under a key, with a spelling without it: one work, no split, no message of a split.
  one <- data.frame(references = c("LEE A, 2001, J X, V1, P1, DOI 10.1234/AAA", "LEE A, 2001, J X, V1, P1"), year = 2010:2011)
  heard <- character()
  joined <- withCallingHandlers(reference_extract(one), message = \(m) {
    heard <<- c(heard, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  expect_equal(unique(joined$references$work), "LEE|2001|P1")
  expect_false(any(grepl("split by DOI", heard)))
  # Under identity "text" nothing is split by DOI (the texts differ anyway).
  expect_equal(length(unique(quiet_refs(reference_extract(papers, identity = "text"))$references$work)), 3L)
})

test_that("Codex N5: a cut-off tie is said also when rho is NA", {
  # 2010 cites works 1-4 three, two, one and one times; 2011 one, one, one and three times. With top = 3 the
  # leaders by key are works 1-3, whose 2011 counts are all 1: rho is NA, but taking work 4 would define it.
  ranked <- built_corpus(c(rep(2010, 3), rep(2011, 3)), list(1:4, 1:2, 1, 1:4, 4, 4), rep(2000, 4))
  heard <- character()
  rho <- withCallingHandlers(reference_turnover(ranked, n = 3), message = \(m) {
    heard <<- c(heard, conditionMessage(m))
    invokeRestart("muffleMessage")
  })$turnover$top_rank_correlation
  expect_true(is.na(rho[1]))
  expect_true(any(grepl("2010: works tied at the cut-off of the top 3", heard)))
  expect_true(any(grepl("whether it is defined", heard)))
})

test_that("Codex N6, N7: only a few ulps are forgiven at the cut-off, and the names ignore scipen and OutDec", {
  shares <- .bb_concentration(rep(1, 100), c(0.07, 0.07000000001, 0.0701))
  # 7 works for 0.07 (7.000000000000001), 8 for a share 1e-9 above it (before: 7).
  expect_equal(unname(shares[grep("^top_", names(shares))]), c(7, 8, 8))
  old <- options(scipen = -9, OutDec = ",", digits = 3)
  on.exit(options(old), add = TRUE)
  named <- names(.bb_concentration(1, c(0.001, 0.01, 0.1, 0.10000000001)))
  expect_equal(grep("^top_", named, value = TRUE),
               c("top_0.1_percent_share", "top_1_percent_share", "top_10_percent_share", "top_10.000000001_percent_share"))
})

test_that("Codex B (round 2): a multi-RPYS period that ends before the first cited year kept has no row", {
  # Papers of 2000 (citing 1995) and 2010 (citing 2010); only 2010 is kept. Before: a cell 2010 of 0 in 2000-2004.
  papers <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (1995)", "Kim J., T2, J, 2, pp. 3-4, (2010)"),
                       year = c(2000, 2010))
  expect_message(roots <- reference_periods(papers, cited_span = c(2010, 2010)), "2000-2004: the period ends before")
  expect_equal(roots$periods$period, "2010")
  expect_equal(roots$periods$cited_year, 2010)
  # A period whose axis exists keeps its 0 counts (the round-1 case).
  three <- data.frame(references = c("Lee A., T1, J, 1, pp. 1-9, (1995)", "Kim A., T1, J, 1, pp. 1-9, (1990)",
                                     "Ray A., T1, J, 1, pp. 1-9, (1995)"), year = c(2000, 2005, 2010))
  expect_equal(quiet_refs(reference_periods(three, cited_span = c(1990, 1990)))$periods$references, c(0, 1, 0))
})

test_that("Codex B-S5 (round 2): a level as close to 1 as a double can be gives finite limits", {
  # Two works cited in 2000 and again in 2010: both still cited, the curve flat at 1, and so are its limits.
  flat <- one_per_citation(data.frame(k = c(1, 1, 2, 2), cited = 1990, year = c(2000, 2010, 2000, 2010)))
  curve <- quiet_refs(reference_survival(flat, conf_level = 1 - .Machine$double.eps / 2))$survival
  expect_equal(curve$survival, rep(1, nrow(curve)))
  expect_equal(curve$lower, rep(1, nrow(curve)))
  expect_equal(curve$upper, rep(1, nrow(curve)))
  expect_error(quiet_refs(reference_survival(flat, conf_level = 1)), class = "scientometrics_bad_input")
})

test_that("Codex B-S3 (round 2): the observations given decide a work's cohort", {
  # One work cited in 1998 and 2002, another in 2000: with all years the first is in cohort 1998, with the data
  # cut at 2000 it is in cohort 2002 (its 1998 citation is not seen).
  papers <- one_per_citation(data.frame(k = c(1, 1, 2), cited = 1990, year = c(1998, 2002, 2000)))
  expect_equal(quiet_refs(reference_survival(papers, buffer = 0))$cohorts$cohort, c(1998, 2000))
  expect_equal(quiet_refs(reference_survival(papers, buffer = 0, span = c(2000, NA)))$cohorts$cohort, c(2000, 2002))
})

# ---- Documentation review 2026-12-01: each verb against a small corpus counted by hand, one bad argument by
# class, and one invariant (the order of the papers changes nothing). ------------------------------------------

doc_lee <- "Lee A., T1, J, 1, pp. 1-9, (2001)"
doc_kim <- "Kim J., T2, J, 2, pp. 3-4, (2005)"
doc_park <- "Park S., T3, J, 3, pp. 5-6, (2008)"
doc_cho <- "Cho M., T4, J, 4, pp. 7-8, (2009)"

test_that("reference_extract() keys a work by first author, year and first page, whatever the order of the papers", {
  papers <- data.frame(id = c("P1", "P2", "P3"),
                       references = c(paste(doc_lee, doc_kim, sep = "; "), "LEE A., Title one, J X, 1, pp. 1-9, (2001)",
                                      doc_park),
                       year = c(2010, 2011, 2012))
  cited <- get_results(quiet_refs(reference_extract(papers, id = "id")), "references")
  # Two spellings of Lee (2001), first page 1, are one key; Kim starts on page 3, Park on page 5.
  expect_equal(cited$work, c("LEE|2001|P1", "KIM|2005|P3", "LEE|2001|P1", "PARK|2008|P5"))
  expect_equal(cited$cited_year, c(2001, 2005, 2001, 2008))
  # Read in the reverse order, each paper keeps its works and its years.
  reversed <- get_results(quiet_refs(reference_extract(papers[3:1, ], id = "id")), "references")
  by_paper <- \(x) x[order(x$id, x$work), c("id", "work", "citing_year", "cited_year")]
  expect_equal(by_paper(reversed), by_paper(cited), ignore_attr = TRUE)
  expect_error(quiet_refs(reference_extract(papers, cores = 0)), class = "scientometrics_bad_input")
  expect_error(quiet_refs(reference_extract(papers, id = "nope")), class = "scientometrics_bad_input")
})

test_that("reference_age() leaves out undated and future references, counted by hand", {
  # 2015: ages 14 and 5 (paper 1) and 2 (paper 2; its book has no year). 2020: age 19; the work of 2025 is left out.
  papers <- data.frame(id = c("P1", "P2", "P3"),
                       references = c("Lee A., T1, J X, 1, pp. 1-9, (2001); Kim J., T2, J Y, 2, pp. 3-4, (2010)",
                                      "Park S., T3, J, 3, pp. 5-6, (2013); Cho M., Untitled book, Publisher",
                                      "Lee A., T1, J X, 1, pp. 1-9, (2001); Yoo B., T4, J, 4, pp. 7-8, (2025)"),
                       year = c(2015, 2015, 2020))
  expect_message(aged <- reference_age(papers, id = "id"), "1 references with an age below 0 or above 100")
  ages <- get_results(aged, "ages")
  expect_equal(ages$references, c(4, 2))
  expect_equal(ages$dated, c(3, 1))
  # Mean of 14, 5, 2 is 7, median 5; two of three at most 5 years old, one of three at least 10.
  expect_equal(ages$mean_age, c(7, 19))
  expect_equal(ages$median_age, c(5, 19))
  expect_equal(ages$price_index, c(200 / 3, 0))
  expect_equal(ages$percent_old, c(100 / 3, 100))
  # Paper 1: ages 14 and 5, mean 9.5, sample SD sqrt(2 * 4.5^2) = sqrt(40.5).
  each <- get_results(aged, "papers")
  expect_equal(each$mean_age, c(9.5, 2, 19))
  expect_equal(each$sd_age, c(sqrt(40.5), NA, NA))
  expect_equal(each$cov_age, c(sqrt(40.5) / 9.5, NA, NA))
  # The order of the papers changes nothing but their row numbers.
  shuffled_age <- quiet_refs(reference_age(papers[3:1, ], id = "id"))
  expect_identical(get_results(shuffled_age, "ages"), ages)
  by_id <- \(x) {
    x <- x[order(x$id), setdiff(names(x), "paper")]
    rownames(x) <- NULL
    x
  }
  expect_identical(by_id(get_results(shuffled_age, "papers")), by_id(each))
  expect_error(quiet_refs(reference_age(papers, old = 0)), class = "scientometrics_bad_input")
})

test_that("reference_turnover() classes, retention and Jaccard match a count by hand", {
  # 2010 {Lee}; 2011 {Lee, Kim, Park}; 2012 {Kim, Park}; 2013 {Kim, Cho}.
  papers <- data.frame(references = c(doc_lee, paste(doc_lee, doc_kim, doc_park, sep = "; "),
                                      paste(doc_kim, doc_park, sep = "; "), paste(doc_kim, doc_cho, sep = "; ")),
                       year = 2010:2013)
  moving <- get_results(quiet_refs(reference_turnover(papers, n = 3)), "turnover")
  # 2011: Kim and Park new and seen again (newcomers), Lee last seen (terminator). 2012: Kim seen before and after
  # (continuant), Park last seen (terminator).
  classes <- c("newcomers", "transients", "terminators", "continuants")
  expect_equal(unlist(moving[2, classes], use.names = FALSE), c(2, 0, 1, 0))
  expect_equal(unlist(moving[3, classes], use.names = FALSE), c(0, 0, 1, 1))
  # Retention: 1 of 1, 2 of 3, 1 of 2. Jaccard: 1/3, 2/3, 1/3.
  expect_equal(moving$retention, c(NA, 100, 200 / 3, 50))
  expect_equal(moving$jaccard, c(NA, 1 / 3, 2 / 3, 1 / 3))
  # Every work is cited by one paper a year: the counts are constant and rho is not defined.
  expect_true(all(is.na(moving$top_rank_correlation)))
  expect_identical(get_results(quiet_refs(reference_turnover(papers[4:1, ], n = 3)), "turnover"), moving)
  # Here every gap between citations is one year, so a window of one year changes nothing.
  expect_identical(get_results(quiet_refs(reference_turnover(papers, window = 1, n = 3)), "turnover"), moving)
  expect_error(quiet_refs(reference_turnover(papers, n = 2)), class = "scientometrics_bad_input")
})

test_that("reference_survival() gives the Kaplan-Meier curve of a cohort counted by hand", {
  own <- "Own A., T0, J, 9, pp. 9-9, (2000)"
  # Cohort 2010: Lee cited in 2010 (1 year), Kim 2010-2011 (2 years), Park 2010 and 2012-2014 (5 years), Own every
  # year to 2016, the last year, so not ended (buffer 1). Cohort 2015: Cho, cited in 2015 only.
  papers <- data.frame(references = c(paste(doc_lee, doc_kim, doc_park, own, sep = "; "),
                                      paste(doc_kim, own, sep = "; "),
                                      paste(doc_park, own, sep = "; "), paste(doc_park, own, sep = "; "),
                                      paste(doc_park, own, sep = "; "), doc_cho, own),
                       year = 2010:2016)
  lasting <- quiet_refs(reference_survival(papers, buffer = 1))
  cohorts <- get_results(lasting, "cohorts")
  expect_equal(cohorts$cohort, c(2010, 2015))
  expect_equal(cohorts$works, c(4, 1))
  expect_equal(cohorts$percent_once, c(25, 100))
  expect_equal(cohorts$ended, c(3, 1))
  expect_equal(cohorts$still_cited, c(1, 0))
  curve <- subset(get_results(lasting, "survival"), cohort == 2010)
  # Exits seen for 2016 - 1 - 2010 + 1 = 6 years: 1 of 4, 1 of 3, none, none, 1 of 2, none.
  expect_equal(curve$at_risk, c(4, 3, 2, 2, 2, 1))
  expect_equal(curve$exits, c(1, 1, 0, 0, 1, 0))
  expect_equal(curve$survival, c(0.75, 0.5, 0.5, 0.5, 0.25, 0.25))
  z <- stats::qnorm(0.975)
  expect_equal(curve$lower, curve$survival * exp(-z * sqrt(cumsum(c(1 / 12, 1 / 6, 0, 0, 1 / 2, 0)))))
  # S reaches one half at year 2; the lower limit is below one half from year 1; the upper limit is capped at 1.
  expect_equal(c(cohorts$median_years[1], cohorts$median_lower[1], cohorts$median_upper[1]), c(2, 1, NA))
  # A curve that falls to 0 has no limits, as in survival::survfit().
  gone <- subset(get_results(lasting, "survival"), cohort == 2015)
  expect_equal(gone$survival, 0)
  expect_true(is.na(gone$lower) && is.na(gone$upper))
  expect_identical(quiet_refs(reference_survival(papers[7:1, ], buffer = 1)), lasting)
  expect_error(quiet_refs(reference_survival(papers, conf_level = 0)), class = "scientometrics_bad_input")
})

test_that("reference_trajectories() gives the beauty coefficient and awakening year of two works by hand", {
  # Both works of 2002. Lee: 1 citation in 2002, none to 2009, then 1, 2, 2. Kim: 2, 2, 1, 1 in 2006-2009.
  cites <- c(rep("Lee A., T1, J, 1, pp. 1-9, (2002)", 6), rep("Kim J., T2, J, 2, pp. 3-4, (2002)", 6))
  papers <- data.frame(references = cites,
                       year = c(2002, 2010, 2011, 2011, 2012, 2012, 2006, 2006, 2007, 2007, 2008, 2009))
  paths <- quiet_refs(reference_trajectories(papers, min_citations = 2))
  lee <- subset(get_results(paths, "trajectories"), work == "LEE|2002|P1")
  kim <- subset(get_results(paths, "trajectories"), work == "KIM|2002|P3")
  # Lee peaks at t = 9 (2011); line 1 + t/9. B = sum over t = 1..7 of (1 + t/9) + (8/9) = 7 + 28/9 + 8/9 = 11.
  # Distance from the line is |t - 9 c_t + 9|, largest at t = 7 (2009).
  expect_equal(c(lee$peak_year, lee$years_to_peak, lee$beauty, lee$awakening_year), c(2011, 9, 11, 2009))
  # Kim peaks at t = 4 (2006); line t/2. B = 0 + 1/2 + 1 + 3/2 = 3; |2t - 4 c_t| is largest at t = 3 (2005).
  expect_equal(c(kim$peak_year, kim$years_to_peak, kim$beauty, kim$awakening_year), c(2006, 4, 3, 2005))
  # Eight coded years (2002, 2006-2012); no z beyond 1 in absolute value: every code is 0.
  expect_equal(c(lee$sequence, kim$sequence), c("00000000", "00000000"))
  expect_identical(quiet_refs(reference_trajectories(papers[12:1, ], min_citations = 2)), paths)
  expect_error(quiet_refs(reference_trajectories(papers, n = 0)), class = "scientometrics_bad_input")
})

test_that("reference_concentration() gives the Gini, HHI and top share of a small year by hand", {
  papers <- data.frame(references = c(paste(doc_lee, doc_kim, sep = "; "), doc_lee, doc_lee),
                       year = c(2010, 2010, 2011))
  spread <- get_results(quiet_refs(reference_concentration(papers, share = 0.5)), "concentration")
  # 2010: counts 2 and 1. Gini = (1 + 1) / (2 * 2^2 * 1.5) = 1/6; HHI = (4 + 1) / 9; the top work holds 2 of 3.
  expect_equal(spread$works, c(2, 1))
  expect_equal(spread$citations, c(3, 1))
  expect_equal(spread$gini, c(1 / 6, 0))
  expect_equal(spread$hhi, c(5 / 9, 1))
  expect_equal(spread$effective_entries, c(9 / 5, 1))
  expect_equal(spread$top_50_percent_share, c(200 / 3, 100))
  expect_equal(spread$entries_for_half, c(1, 1))
  expect_identical(get_results(quiet_refs(reference_concentration(papers[3:1, ], share = 0.5)), "concentration"), spread)
  expect_error(quiet_refs(reference_concentration(papers, share = 2)), class = "scientometrics_bad_input")
})

test_that("reference_bursts() weighs the burst of the help example as Kleinberg's cost difference by hand", {
  # Ten papers a year, 2006-2014; Lee is cited by one paper a year and by eight in 2010 and 2011: 23 of 90 papers.
  lee <- rep(c(1, 1, 1, 1, 8, 8, 1, 1, 1), each = 10) >= rep(1:10, times = 9)
  papers <- data.frame(references = ifelse(lee, paste("Own A., T0, J, 1, pp. 1-2, (2000)", doc_lee, sep = "; "),
                                           "Own A., T0, J, 1, pp. 1-2, (2000)"),
                       year = rep(2006:2014, each = 10))
  # Own is cited by every paper: p0 = 1, so 2 p0 > 1 and it has no burst state.
  expect_message(found <- reference_bursts(papers, min_citations = 5), "1 works are cited so often")
  bursts <- get_results(found, "bursts")
  expect_equal(c(bursts$start, bursts$end, bursts$years, bursts$citations), c(2010, 2011, 2, 16))
  # p0 = 23/90, p1 = 2 p0; a year with 8 of 10 papers gains 8 log(p1/p0) + 2 log((1 - p1)/(1 - p0)) over the base.
  p0 <- 23 / 90
  p1 <- 2 * p0
  expect_equal(bursts$weight, 2 * (8 * log(p1 / p0) + 2 * log((1 - p1) / (1 - p0))))
  expect_gte(bursts$weight, log(9))
  set.seed(7)
  expect_identical(quiet_refs(reference_bursts(papers[sample(nrow(papers)), ], min_citations = 5)), found)
  expect_error(quiet_refs(reference_bursts(papers, min_citations = 5, s = 1)), class = "scientometrics_bad_input")
  expect_error(quiet_refs(reference_bursts(papers, min_citations = 100)), class = "scientometrics_bad_input")
})

test_that("reference_periods() finds the sticky year of the help example and ranks it by hand", {
  # Every paper cites Pavlov (1927); the two papers of each period cite one recent year.
  old <- "Pavlov I., Conditioned reflexes, (1927)"
  papers <- data.frame(year = rep(c(1990, 1995, 2000, 2005), each = 2),
                       references = paste(old, sprintf("Lee A., T%d, J, 1, pp. 1-9, (%d)", 1:8,
                                                       rep(c(1985, 1990, 1995, 2000), each = 2)), sep = "; "))
  roots <- quiet_refs(reference_periods(papers, width = 5, n = 1))
  peaks <- get_results(roots, "peaks")
  pavlov <- subset(peaks, cited_year == 1927)
  # A peak in all four periods, from 1990 to 2005: 16 citing years, sticky. Each recent year peaks once.
  expect_equal(c(pavlov$periods, pavlov$years_spanned), c(4, 16))
  expect_true(pavlov$sticky)
  expect_equal(peaks$cited_year, c(1927, 1985, 1990, 1995, 2000))
  expect_equal(sum(peaks$sticky), 1)
  # 1990-1994 spans the cited years 1927-1994 (68 years); 1927 and 1985 deviate by 2, all others by 0: the two tie
  # for the top ranks 67 and 68, so each has 67.5.
  first <- subset(get_results(roots, "periods"), period == "1990-1994")
  expect_equal(nrow(first), 68L)
  expect_equal(subset(first, cited_year %in% c(1927, 1985))$rank, c(67.5, 67.5))
  expect_identical(quiet_refs(reference_periods(papers[8:1, ], width = 5, n = 1)), roots)
  expect_error(quiet_refs(reference_periods(papers, width = 0)), class = "scientometrics_bad_input")
})

test_that("the figure of the trajectories draws the `n` works asked for, and no panel without a work (review 17)", {
  papers <- cited_papers()
  paths <- quiet_refs(reference_trajectories(papers, min_citations = 1))
  works <- nrow(get_results(paths, "trajectories"))
  expect_gt(works, 1L)
  panels <- \(figure) as.character(ggplot2::ggplot_build(figure)$layout$layout$name)
  expect_length(panels(plot(paths)), works)
  one <- plot(paths, n = 1)
  # One work asked for: its counts alone, in one panel with its name.
  expect_identical(unique(one$data$work), get_results(paths, "trajectories")$work[1L])
  expect_length(panels(one), 1L)
  expect_false(anyNA(panels(one)))
  expect_length(panels(plot(paths, n = works)), works)
})
