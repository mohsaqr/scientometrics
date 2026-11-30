quiet <- function(expr) suppressMessages(expr)

papers <- data.frame(
  AU = c("A", "B;C", "D;E;F", "G", "H;I", "J"),
  PY = c(2020, 2020, 2020, 2021, 2021, 2021),
  TC = c(2, 4, 8, 3, 9, 0),
  SO = c("J1", "J1", "J2", "J1", "J1", "J2")
)

test_that("team share and RTI by year, by hand", {
  table <- quiet(team_impact(papers, bootstrap = 0))$teams
  expect_named(table, c("year", "papers", "team_papers", "solo_papers", "percent_teams", "mean_team_size",
                        "mean_citations_team", "mean_citations_solo", "rti", "rti_low", "rti_high", "rti_resamples",
                        "rti_infinite", "rti_note"))
  # 2020: solo A (2), teams B;C (4) and D;E;F (8): RTI = 6 / 2. 2021: solo G (3) and J (0), team H;I (9): 9 / 1.5.
  expect_equal(table$team_papers, c(2, 1))
  expect_equal(table$solo_papers, c(1, 2))
  expect_equal(table$percent_teams, 100 * c(2 / 3, 1 / 3))
  expect_equal(table$mean_team_size, c(6 / 3, 4 / 3))
  expect_equal(table$rti, c(3, 6))
  expect_true(all(is.na(table$rti_note)))
})

test_that("by journal compares within each journal and year", {
  table <- quiet(team_impact(papers, by = "journal", bootstrap = 0))$teams
  expect_equal(nrow(table), 4L)
  # J2 in 2020 has only a team paper: no RTI. J1 in 2021: G (3) solo, H;I (9) team: 3.
  expect_true(is.na(subset(table, year == 2020 & journal == "J2")$rti))
  expect_equal(subset(table, year == 2020 & journal == "J2")$rti_note, "no solo paper")
  expect_equal(subset(table, year == 2021 & journal == "J2")$rti_note, "no team paper")
  expect_equal(subset(table, year == 2021 & journal == "J1")$rti, 3)
})

test_that("papers without a journal are left out and said (by journal)", {
  unnamed <- papers
  unnamed$SO[c(1, 2)] <- c(NA, "")
  expect_message(table <- team_impact(unnamed, by = "journal", bootstrap = 0)$teams, "2 papers without a journal")
  expect_equal(sum(table$papers), 4L)
})

test_that("the percentile interval matches the enumerated bootstrap distribution", {
  # Teams {4, 8}, solo {1, 3}: resampled team means 4, 6, 8 (1/4, 1/2, 1/4), solo means 1, 2, 3 (1/4, 1/2, 1/4).
  # The smallest RTI, 4/3, and the largest, 8, each have probability 1/16 > 2.5%: the 95% interval is [4/3, 8].
  small <- data.frame(AU = c("A;B", "C;D", "E", "F"), PY = 2020, TC = c(4, 8, 1, 3))
  table <- team_impact(small, bootstrap = 4000, seed = 3)$teams
  expect_equal(table$rti, 3)
  expect_equal(c(table$rti_low, table$rti_high), c(4 / 3, 8))
  # At level 0.5 the quartiles of the nine-point distribution: 2 and 4.
  half <- team_impact(small, bootstrap = 4000, level = 0.5, seed = 3)$teams
  expect_equal(c(half$rti_low, half$rti_high), c(2, 4))
})

test_that("an uncited solo paper among two leaves the interval unbounded above: Inf, not NA", {
  # Solo {1, 0}: a quarter of the resamples draw the uncited paper twice, so the 97.5% quantile is Inf.
  data <- data.frame(AU = c("A;B", "C;D", "E;F;G;H", "I", "J"), PY = 2021, TC = c(3, 5, 7, 1, 0))
  table <- team_impact(data, bootstrap = 2000, seed = 1)$teams
  expect_equal(table$rti, 10)
  expect_true(is.finite(table$rti_low) && table$rti_low <= 10)
  expect_identical(table$rti_high, Inf)
})

test_that("a group of one paper gets no interval; bootstrap = 0 gives none and draws nothing", {
  table <- quiet(team_impact(papers, seed = 1))$teams
  # 2020 has one solo paper, 2021 one team paper.
  expect_true(all(is.na(table$rti_low) & is.na(table$rti_high)))
  set.seed(42)
  before <- .Random.seed
  quiet(team_impact(papers, bootstrap = 0))
  expect_identical(.Random.seed, before)
})

test_that("a seed gives the same interval and puts the caller's random state back", {
  many <- data.frame(AU = rep(c("A;B", "C"), times = c(30, 12)), PY = 2020,
                     TC = c(seq(0, 58, by = 2), seq(0, 22, by = 2)))
  set.seed(9)
  before <- .Random.seed
  one <- team_impact(many, seed = 5)$teams
  expect_identical(.Random.seed, before)
  expect_identical(team_impact(many, seed = 5)$teams, one)
  expect_true(one$rti_low < one$rti && one$rti < one$rti_high)
})

test_that("invariants: scaling the citations and reordering the papers change nothing", {
  many <- data.frame(AU = rep(c("A;B", "C;D;E", "F"), times = c(20, 15, 10)), PY = rep(c(2019, 2020), length.out = 45),
                     TC = (seq_len(45) * 7) %% 23)
  base <- team_impact(many, seed = 2)$teams
  scaled <- within(many, TC <- TC * 3)
  expect_equal(team_impact(scaled, seed = 2)$teams[c("rti", "rti_low", "rti_high")], base[c("rti", "rti_low", "rti_high")])
  reordered <- many[rev(seq_len(nrow(many))), ]
  expect_identical(team_impact(reordered, seed = 2)$teams, base)
})

test_that("a year without solo papers, or with uncited ones, gives NA and a reason, never Inf", {
  data <- data.frame(AU = c("A;B", "C;D", "E", "F;G", "H"), PY = c(2001, 2001, 2002, 2002, 2003), TC = c(3, 5, 0, 4, 1))
  table <- team_impact(data, bootstrap = 0)$teams
  expect_true(all(is.na(table$rti)))
  expect_false(any(is.infinite(table$rti)))
  expect_equal(table$rti_note, c("no solo paper", "solo papers never cited", "no team paper"))
})

test_that("min_solo leaves an RTI resting on few solo papers NA, with the reason", {
  table <- quiet(team_impact(papers, min_solo = 2, bootstrap = 0))$teams
  expect_equal(table$rti, c(NA, 6))
  expect_equal(table$rti_note, c("fewer than 2 solo papers", NA))
  expect_equal(table$mean_citations_solo, c(2, 1.5))
})

test_that("papers without a count are left out and said; bad input is refused by class", {
  missing <- papers
  missing$TC[1] <- NA
  expect_message(team_impact(missing, bootstrap = 0), "1 papers with authors but without a year or a citation count")
  bad <- list(list(by = "country"), list(by = "type"), list(by = c("journal", "year")), list(by = NA),
              list(min_solo = 0), list(min_solo = Inf), list(bootstrap = -1), list(bootstrap = Inf),
              list(bootstrap = 2.5), list(level = 1), list(level = c(0.9, 0.95)), list(seed = "a"),
              list(seed = c(1, 2)), list(seed = 1e10), list(sep = ""), list(bootstrap = 1e8 + 0.5),
              list(bootstrap = 2^40), list(min_solo = 1e8 + 0.5))
  lapply(bad, \(arguments) expect_error(do.call(team_impact, c(list(papers), arguments)), class = "scientometrics_bad_input"))
  negative <- within(papers, TC[2] <- -1)
  expect_error(team_impact(negative), class = "scientometrics_bad_input")
  expect_error(team_impact(papers[c("AU", "PY")]), class = "scientometrics_bad_input")
  expect_error(team_impact(papers[0, ]), class = "scientometrics_bad_input")
  expect_error(team_impact(within(papers, AU <- "")), class = "scientometrics_bad_input")
  expect_error(team_impact(papers[c("AU", "PY", "TC")], by = "journal"), class = "scientometrics_bad_input")
})

test_that("the figure draws the share and the RTI with its interval", {
  many <- data.frame(AU = rep(c("A;B", "C"), times = c(30, 12)), PY = rep(c(2019, 2020), 21),
                     TC = c(seq(0, 58, by = 2), seq(0, 22, by = 2)))
  figure <- plot(team_impact(many, seed = 1))
  expect_s3_class(figure, "ggplot")
  expect_s3_class(plot(quiet(team_impact(papers, bootstrap = 0))), "ggplot")
  expect_error(plot(quiet(team_impact(papers, by = "journal", bootstrap = 0))), class = "scientometrics_bad_input")
})

# ---- Codex review 2026-11-30 ------------------------------------------------------------------------------------

test_that("counts near the largest double do not overflow the means or the resamples", {
  # Codex review: the bootstrap summed counts before dividing, so two papers at 1e308 gave Inf / Inf resamples, all
  # dropped, and no interval. Every paper at 1e308: each mean is 1e308, the RTI 1, every resample 1.
  extreme <- data.frame(AU = c("A;B", "C;D", "E", "F"), PY = 2020, TC = 1e308)
  table <- team_impact(extreme, bootstrap = 200, seed = 1)$teams
  expect_equal(c(table$mean_citations_team, table$mean_citations_solo), c(1e308, 1e308))
  expect_equal(c(table$rti, table$rti_low, table$rti_high), c(1, 1, 1))
  expect_identical(table$rti_resamples, 200L)
})

test_that("an interval resting on no resample with a ratio is NA, and rti_resamples says so", {
  # Codex review: team (0, 0) and solo (0, 1), one resample drawing 0 / 0: the RTI exists, the interval cannot.
  data <- data.frame(AU = c("A;B", "C;D", "E", "F"), PY = 2020, TC = c(0, 0, 0, 1))
  table <- team_impact(data, bootstrap = 1, seed = 7)$teams
  expect_equal(table$rti, 0)
  expect_true(is.na(table$rti_low) && is.na(table$rti_high))
  expect_identical(table$rti_resamples, 0L)
  # The count is of the resamples with a ratio, infinite ones included; NA when no interval is drawn.
  counted <- team_impact(data, bootstrap = 400, seed = 7)$teams
  expect_lt(counted$rti_resamples, 400L)
  expect_gt(counted$rti_resamples, 0L)
  expect_true(all(is.na(quiet(team_impact(papers, bootstrap = 0))$teams$rti_resamples)))
})

test_that("a fractional or infinite year is refused", {
  expect_error(team_impact(within(papers, PY[1] <- 2020.5), bootstrap = 0), class = "scientometrics_bad_input")
  expect_error(team_impact(within(papers, PY[1] <- Inf), bootstrap = 0), class = "scientometrics_bad_input")
})

test_that("cells are keyed by year and journal values, not by pasted text", {
  # A journal holding the old separator ("\r") stays its own cell.
  odd <- data.frame(AU = c("A;B", "C", "D;E", "F"), PY = 2020, TC = c(4, 2, 6, 3), SO = c("J\r1", "J\r1", "J", "J"))
  table <- quiet(team_impact(odd, by = "journal", bootstrap = 0))$teams
  expect_equal(nrow(table), 2L)
  expect_equal(table$rti, c(2, 2))
})

# ---- Codex re-review 2026-11-30 ---------------------------------------------------------------------------------

test_that("counts of 1e308 beside small ones: no small count is lost, and infinite ratios are counted", {
  # Codex re-review: dividing by the cell's largest count turned 1e-20 into 0, so a resample of small counts only
  # (true ratio 1) became 0 / 0 and was dropped. The power-of-two scale is exact.
  mixed <- data.frame(AU = c("A;B", "C;D", "E", "F"), PY = 2020, TC = c(1e308, 1e-20, 1e-20, 1e-20))
  table <- team_impact(mixed, bootstrap = 200, seed = 1)$teams
  expect_equal(table$mean_citations_solo, 1e-20)
  expect_equal(table$mean_citations_team, 5e307)
  # The true ratio, 5e327, is beyond the largest double: Inf, as R writes it.
  expect_identical(table$rti, Inf)
  # Every resample has a ratio; those that drew only the small team paper have ratio 1, the rest are infinite.
  expect_identical(table$rti_resamples, 200L)
  expect_gt(table$rti_infinite, 100L)
  expect_lt(table$rti_infinite, 200L)
  expect_equal(table$rti_low, 1)
  # Equal large counts still give [1, 1] with no infinite ratio.
  large <- team_impact(data.frame(AU = c("A;B", "C;D", "E", "F"), PY = 2020, TC = 1e308), bootstrap = 50, seed = 1)$teams
  expect_equal(c(large$rti_low, large$rti_high), c(1, 1))
  expect_identical(large$rti_infinite, 0L)
})

test_that("rti_infinite counts the resamples whose solo papers are all uncited", {
  # Solo {0, 1}: a quarter of the resamples draw the uncited paper twice (a zero solo mean, an infinite ratio).
  data <- data.frame(AU = c("A;B", "C;D", "E", "F"), PY = 2020, TC = c(2, 4, 0, 1))
  table <- team_impact(data, bootstrap = 4000, seed = 2)$teams
  expect_equal(table$rti_infinite / table$rti_resamples, 0.25, tolerance = 0.1)
  expect_true(is.na(quiet(team_impact(papers, bootstrap = 0))$teams$rti_infinite[1]))
})

test_that("subnormal counts are not lost: a resample of small counts only has ratio 1 (Codex final check F9)", {
  # Codex final check: the power-of-two scale of the whole cell turned 1e-320 into 0, so the solo mean was 0, the
  # six resamples drawing only the small team paper (true ratio 1) became Inf, and the interval was [Inf, Inf].
  tiny <- data.frame(AU = c("A;B", "C;D", "E", "F"), PY = 2020, TC = c(1e308, 1e-320, 1e-320, 1e-320))
  table <- team_impact(tiny, bootstrap = 20, seed = 1)$teams
  expect_gt(table$mean_citations_solo, 0)
  expect_equal(table$mean_citations_solo, 1e-320)
  expect_equal(table$rti_low, 1)
  expect_identical(table$rti_resamples, 20L)
  expect_lt(table$rti_infinite, 20L)
  # Each sample is scaled by its own largest count: the mean of a sample of 1e-310 is 1e-310, not a rounded trip.
  small <- team_impact(within(tiny, TC[2:4] <- 1e-310), bootstrap = 20, seed = 1)$teams
  expect_identical(small$mean_citations_solo, 1e-310)
})

test_that(".ti_means() gives top * share = the mean, for ordinary, huge and subnormal counts", {
  distinct <- c(0, 2, 5)
  counts <- cbind(c(1, 1, 2), c(4, 0, 0), c(0, 3, 1))
  means <- .ti_means(distinct, counts, 4)
  expect_equal(means$top * means$share, as.vector(crossprod(counts, distinct)) / 4)
  expect_identical(means$top, c(5, 0, 5))
  huge <- .ti_means(c(1e308, 1e-320), cbind(c(2, 0), c(0, 2), c(1, 1)), 2)
  expect_equal(huge$top * huge$share, c(1e308, 1e-320, 5e307))
  # Ratios: overflow only when the ratio itself is beyond the largest double; 0 / 0 is NaN.
  expect_identical(.ti_ratio(list(top = 1e-320, share = 1), list(top = 1e-320, share = 1)), 1)
  expect_identical(.ti_ratio(list(top = 0, share = 0), list(top = 0, share = 0)), NaN)
  expect_identical(.ti_ratio(list(top = 1e308, share = 1), list(top = 1e-20, share = 1)), Inf)
})
