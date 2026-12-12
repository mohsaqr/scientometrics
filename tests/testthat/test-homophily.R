# Messages are counted elsewhere; tiny corpora have resamples without a woman first author, which is warned about
# (tested below by class).
quiet <- function(expr) {
  withCallingHandlers(suppressMessages(expr), scientometrics_boot_undefined = \(w) invokeRestart("muffleWarning"))
}

# Six kept papers; one single-author paper and one with an unassigned author are left out.
papers <- data.frame(
  AU = c("A;B", "C;D", "E;F", "G;H", "I;J;K", "L;M", "N", "O;P"),
  gender = c("male;male", "female;female", "male;male", "female;female", "male;male;female", "female;male", "male",
             "male;unassigned"),
  PY = 2020, stringsAsFactors = FALSE
)

test_that("alpha is p - q, as averages of shares over papers, by hand", {
  table <- quiet(gender_homophily(papers, within = NULL, permutations = 50, bootstrap = 50, seed = 1))$homophily
  expect_named(table, c("authors", "papers", "p", "q", "alpha", "conf_low", "conf_high", "null_median", "alpha_prime",
                        "p_value", "alpha_prime_low", "alpha_prime_high", "shuffles", "resamples",
                        "alpha_prime_resamples"))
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
  expect_message(withCallingHandlers(gender_homophily(papers, within = NULL, permutations = 10, bootstrap = 10, seed = 1),
                                     scientometrics_boot_undefined = \(w) invokeRestart("muffleWarning")),
                 "6 of 8 papers with authors .* 1 have one author and 1 an author without one")
  set.seed(42)
  before <- stats::runif(1)
  set.seed(42)
  quiet(gender_homophily(papers, within = NULL, permutations = 10, bootstrap = 10, seed = 1))
  expect_equal(stats::runif(1), before)
  one <- quiet(gender_homophily(papers, within = NULL, permutations = 30, bootstrap = 30, seed = 3))$homophily
  two <- quiet(gender_homophily(papers, within = NULL, permutations = 30, bootstrap = 30, seed = 3))$homophily
  expect_identical(one, two)
})

test_that("a perfectly sorted corpus is homophilous against its shuffles", {
  set.seed(2)
  sorted <- data.frame(AU = sprintf("A%d;B%d;C%d", 1:60, 1:60, 1:60),
                       gender = rep(c("male;male;male", "female;female;female"), 30), PY = 2020)
  table <- quiet(gender_homophily(sorted, within = NULL, permutations = 200, bootstrap = 100, seed = 1))$homophily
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
  split_years <- data.frame(AU = sprintf("A%d;B%d", 1:20, 1:20),
                            gender = rep(c("male;male", "female;female"), each = 10),
                            PY = rep(c(2019, 2020), each = 10))
  table <- quiet(gender_homophily(split_years, within = "year", permutations = 50, bootstrap = 50, seed = 1))$homophily
  expect_equal(table$null_median, table$alpha)
  expect_equal(table$alpha_prime, c(0, 0, 0))
  expect_message(gender_homophily(split_years, within = "journal", permutations = 5, bootstrap = 5, seed = 1), "no journal")
})

test_that("gender_homophily() refuses bad input by class", {
  expect_error(gender_homophily(papers, within = "country", seed = 1), class = "scientometrics_bad_input")
  expect_error(gender_homophily(papers, permutations = 0, seed = 1), class = "scientometrics_bad_input")
  expect_error(gender_homophily(papers[c("AU", "PY")], seed = 1), class = "scientometrics_bad_input")
  expect_error(gender_homophily(data.frame(AU = "A;B", gender = "male;male", PY = 2020), within = NULL, seed = 1),
               class = "scientometrics_bad_input")
  drawn <- plot(quiet(gender_homophily(papers, within = NULL, permutations = 20, bootstrap = 20, seed = 1)))
  expect_s3_class(drawn, "ggplot")
  # A row for each set of authors, named.
  expect_identical(as.character(drawn$data$authors), c("All", "First", "Last"))
})

test_that("a set of authors without one of the sexes has NA, not NaN", {
  # Every first author a man gave q = NaN (the mean of no paper).
  men_first <- data.frame(AU = c("A;B", "C;D", "E;F"), gender = c("male;female", "male;male", "male;female"), PY = 2020)
  result <- quiet(gender_homophily(men_first, within = NULL, permutations = 20, bootstrap = 20, seed = 1))$homophily
  first <- subset(result, authors == "first")
  expect_true(is.na(first$q) && !is.nan(first$q))
  expect_true(is.na(first$alpha) && !is.nan(first$alpha))
  # The other rows are still computed: all authors, p = mean(0, 1, 0) and q = mean(1/1, 1/1) = 1.
  everyone <- subset(result, authors == "all")
  expect_equal(c(everyone$p, everyone$q), c(1 / 3, 1))
})

# ---- regression and invariant tests ------------------------------------------------------------

# A simulated corpus: `n` papers of 2-4 authors over `journals` journals, genders at random (or leaning by paper).
simulated <- function(n, journals = 4, lean = 0, seed = 1) {
  set.seed(seed)
  size <- sample(2:4, n, replace = TRUE)
  side <- sample(c(-1, 1), n, replace = TRUE)
  gender <- vapply(seq_len(n), \(i) {
    paste(ifelse(stats::runif(size[i]) < stats::plogis(lean * side[i]), "male", "female"), collapse = ";")
  }, character(1))
  data.frame(AU = vapply(seq_len(n), \(i) paste(sprintf("P%dA%d", i, seq_len(size[i])), collapse = ";"), character(1)),
             gender = gender, SO = sprintf("J%d", sample.int(journals, n, replace = TRUE)), PY = 2020,
             stringsAsFactors = FALSE)
}

test_that("a tie with the data counts as far as the data, despite rounding", {
  # Observed 0.1 + 0.2 = 0.30000000000000004 and shuffles 0.3, 0.1, -0.3: the centre, the median of all four, is 0.2.
  # The shuffles at 0.3 and 0.1 are as far from it as the data, but only to rounding (0.09999999999999998 and 0.1
  # against 0.10000000000000003): without a tolerance the p-value would be 2 / 4.
  expect_equal(.hm_p_value(c(0.3, 0.1, -0.3, NA), observed = 0.1 + 0.2), 4 / 4)
  expect_true(is.na(.hm_p_value(c(0.3, 0.1), observed = NA_real_)))
})

test_that("the p-value is valid: P(p <= 1/3) <= 1/3 with two shuffles, by exact enumeration", {
  # The centre was the median of the shuffles alone, so the observed and the shuffled
  # distances were not exchangeable. A valid null: five papers alone in their strata, of 2 to 6 authors with one man
  # each, the man first with probability 1 / size, independently. Enumerating the observed state and two shuffles
  # (32^3 cases), the old rule gave P(p <= 1/3 | observed alpha defined) = 0.4065 (0.5873 when all three are defined);
  # the rank over a common centre is at most 1/3.
  size <- 2:6
  states <- as.matrix(expand.grid(rep(list(c(FALSE, TRUE)), 5)))
  weight <- apply(states, 1, \(s) prod(ifelse(s, 1 / size, 1 - 1 / size)))
  alpha <- apply(states, 1, \(s) .hm_alpha(size, list(men = rep(1L, 5), first = s, last = s))[["first"]])
  grid <- expand.grid(observed = seq_len(32), one = seq_len(32), two = seq_len(32))
  w <- weight[grid$observed] * weight[grid$one] * weight[grid$two]
  p <- mapply(\(o, a, b) .hm_p_value(alpha[c(a, b)], alpha[o]), grid$observed, grid$one, grid$two)
  defined <- !is.na(alpha[grid$observed])
  all_three <- defined & !is.na(alpha[grid$one]) & !is.na(alpha[grid$two])
  expect_lte(sum(w[defined & p <= 1 / 3 + 1e-12]) / sum(w[defined]), 1 / 3)
  expect_lte(sum(w[all_three & p <= 1 / 3 + 1e-12]) / sum(w[all_three]), 1 / 3 + 1e-12)
  expect_equal(sum(weight[!is.na(alpha)]), 0.8319444, tolerance = 1e-6)
})

test_that("p_value is calibrated on simulated null corpora, within journal strata (several seeds)", {
  skip_on_cran()
  # No homophily: within each journal the genders are independent, with a share of women that differs by journal, so
  # the shuffle within journal is the exact null. 300 corpora of 60 papers, 99 shuffles each.
  null_p <- vapply(seq_len(300), \(seed) {
    corpus <- simulated(60, journals = 3, seed = seed)
    women_share <- c(J1 = 0.2, J2 = 0.5, J3 = 0.8)[corpus$SO]
    set.seed(seed + 1000)
    corpus$gender <- vapply(seq_len(nrow(corpus)), \(i) {
      g <- strsplit(corpus$gender[i], ";", fixed = TRUE)[[1]]
      paste(ifelse(stats::runif(length(g)) < women_share[[i]], "female", "male"), collapse = ";")
    }, character(1))
    quiet(gender_homophily(corpus, within = "journal", permutations = 99, bootstrap = 1, interval_shuffles = 0,
                           seed = seed))$homophily$p_value
  }, numeric(3))
  # A valid p-value: P(p <= a) <= a; with 900 p-values (300 per row) allow three binomial standard errors.
  rate <- \(a) mean(null_p <= a, na.rm = TRUE)
  expect_lte(rate(0.05), 0.05 + 3 * sqrt(0.05 * 0.95 / 900))
  expect_lte(rate(0.20), 0.20 + 3 * sqrt(0.20 * 0.80 / 900))
  # And not grossly conservative: the p-values spread over (0, 1].
  expect_gt(rate(0.5), 0.35)
})

test_that("p_value agrees with the exact permutation distribution, enumerated", {
  # 5 papers, 12 author places, 5 men: all choose(12, 5) = 792 arrangements, by an independent enumeration in
  # local_testing_and_equivalence/gender_homophily/oracle.R: exact p = 0.8442 (all), 0.6967 (first), 0.8681 (last);
  # exact null median -0.375, 0, 0.
  tiny <- data.frame(AU = c("A;B", "C;D;E", "F;G", "H;I;J", "K;L"),
                     gender = c("male;male", "female;female;male", "female;female", "male;male;female", "female;male"),
                     PY = 2020)
  table <- quiet(gender_homophily(tiny, within = NULL, permutations = 5000, bootstrap = 10,
                                  interval_shuffles = 0, seed = 1))$homophily
  expect_equal(table$null_median, c(-0.375, 0, 0))
  expect_equal(table$p_value, c(0.8442, 0.6967, 0.8681), tolerance = 0.03)
})

test_that("relabelling the papers changes nothing but the draws", {
  corpus <- simulated(150, lean = 1)
  set.seed(9)
  shuffled_rows <- corpus[sample.int(nrow(corpus)), ]
  one <- quiet(gender_homophily(corpus, within = NULL, permutations = 400, bootstrap = 50, seed = 1))$homophily
  two <- quiet(gender_homophily(shuffled_rows, within = NULL, permutations = 400, bootstrap = 50, seed = 1))$homophily
  expect_equal(two[c("papers", "p", "q", "alpha")], one[c("papers", "p", "q", "alpha")])
  # Two independent medians of 400 shuffles differ by chance; 0.015 allows for that.
  expect_lt(max(abs(two$null_median - one$null_median)), 0.015)
})

test_that("swapping the sex labels keeps alpha, and p and q trade places as 1 - q and 1 - p", {
  corpus <- simulated(150, lean = 1)
  swapped <- corpus
  swapped$gender <- vapply(strsplit(corpus$gender, ";", fixed = TRUE),
                           \(g) paste(ifelse(g == "male", "female", "male"), collapse = ";"), character(1))
  one <- quiet(gender_homophily(corpus, within = NULL, permutations = 400, bootstrap = 50, seed = 1))$homophily
  two <- quiet(gender_homophily(swapped, within = NULL, permutations = 400, bootstrap = 50, seed = 1))$homophily
  expect_equal(two$alpha, one$alpha)
  expect_equal(two$p, 1 - one$q)
  expect_equal(two$q, 1 - one$p)
  # Two independent medians of 400 shuffles differ by chance; 0.015 allows for that.
  expect_lt(max(abs(two$null_median - one$null_median)), 0.015)
})

test_that("a paper alone in its stratum keeps its genders: for all authors alpha_prime is 0 and p is 1", {
  corpus <- simulated(40, lean = 2)
  corpus$SO <- sprintf("J%d", seq_len(nrow(corpus)))
  expect_message(gender_homophily(corpus, within = "journal", permutations = 50, bootstrap = 20, seed = 1),
                 class = "scientometrics_small_strata")
  table <- quiet(gender_homophily(corpus, within = "journal", permutations = 50, bootstrap = 20, seed = 1))$homophily
  expect_equal(table$alpha_prime[1], 0)
  expect_equal(table$p_value[1], 1)
})

test_that("x$strata lists the strata, and min_stratum leaves out the papers of the small ones", {
  corpus <- simulated(60, journals = 3)
  corpus$SO[1:3] <- c("Alone 1", "Alone 2", "Alone 3")
  result <- quiet(gender_homophily(corpus, within = "journal", permutations = 50, bootstrap = 20, seed = 1))
  expect_named(result$strata, c("journal", "papers", "authorships", "women", "kept"))
  expect_equal(sum(result$strata$papers), 60)
  expect_equal(sum(result$strata$papers == 1L), 3)
  expect_message(gender_homophily(corpus, within = "journal", permutations = 20, bootstrap = 10, seed = 1),
                 "3 of 60 papers \\(5%\\) are alone")
  expect_message(gender_homophily(corpus, within = "journal", permutations = 20, bootstrap = 10, min_stratum = 2, seed = 1),
                 "3 papers in strata of fewer than 2 papers are left out")
  kept <- quiet(gender_homophily(corpus, within = "journal", permutations = 20, bootstrap = 10, min_stratum = 2, seed = 1))
  expect_equal(kept$homophily$papers, rep(57, 3))
  expect_equal(sum(kept$strata$kept), 3)
  expect_error(quiet(gender_homophily(corpus, within = "journal", min_stratum = 1000, seed = 1)),
               class = "scientometrics_bad_input")
  # Without strata, one row for the whole corpus and no message about small strata.
  whole <- quiet(gender_homophily(corpus, within = NULL, permutations = 20, bootstrap = 10, seed = 1))
  expect_equal(nrow(whole$strata), 1L)
})

test_that("the interval of alpha_prime: each resample with its own null; 0 shuffles skip it", {
  corpus <- simulated(300, lean = 1)
  with_interval <- quiet(gender_homophily(corpus, within = "journal", permutations = 300, bootstrap = 200,
                                          seed = 1))$homophily
  without <- quiet(gender_homophily(corpus, within = "journal", permutations = 300, bootstrap = 200,
                                    interval_shuffles = 0, seed = 1))$homophily
  expect_true(all(with_interval$alpha_prime_low < with_interval$alpha_prime &
                    with_interval$alpha_prime < with_interval$alpha_prime_high))
  expect_true(all(is.na(without$alpha_prime_low) & is.na(without$alpha_prime_high)))
  # The pairing draws no random numbers of its own: everything else is the same draw for draw.
  expect_identical(without[c("conf_low", "conf_high", "null_median", "p_value")],
                   with_interval[c("conf_low", "conf_high", "null_median", "p_value")])
})

test_that("resamples without a value for a row that has one are warned about by class", {
  # 6 papers, 3 with a woman first: a resample of 6 may hold none.
  expect_warning(suppressMessages(gender_homophily(papers, within = NULL, permutations = 20, bootstrap = 400, seed = 1)),
                 class = "scientometrics_boot_undefined")
})

test_that("seed = NULL draws from the caller's random state; a number puts it back", {
  set.seed(5)
  quiet(gender_homophily(papers, within = NULL, permutations = 10, bootstrap = 10, seed = NULL))
  after_null <- stats::runif(1)
  set.seed(5)
  untouched <- stats::runif(1)
  expect_false(isTRUE(all.equal(after_null, untouched)))
  set.seed(5)
  one <- quiet(gender_homophily(papers, within = NULL, permutations = 30, bootstrap = 30, seed = NULL))$homophily
  set.seed(5)
  two <- quiet(gender_homophily(papers, within = NULL, permutations = 30, bootstrap = 30, seed = NULL))$homophily
  expect_identical(one, two)
})

test_that("every bad argument is refused by class", {
  # permutations = Inf raised an unclassed error; a seed outside R's integer range too.
  # 2^53 shuffles reached a bare allocation error; 1e8 + 0.5 passed the tolerant whole check.
  bad <- list(list(seed = "a"), list(seed = NA), list(seed = Inf), list(seed = c(1, 2)), list(seed = 1e10),
              list(permutations = 2^53), list(bootstrap = 1e8 + 0.5), list(interval_shuffles = 2^40),
              list(min_stratum = 1e8 + 0.5), list(sep = "a"),
              list(within = NA), list(within = c("year", "year")), list(within = 1), list(interval_shuffles = -1),
              list(interval_shuffles = 1.5), list(interval_shuffles = Inf), list(min_stratum = 0),
              list(min_stratum = Inf), list(bootstrap = NA), list(bootstrap = Inf), list(permutations = Inf),
              list(permutations = "10"), list(sep = 1), list(span = 2020))
  lapply(bad, \(arguments) {
    expect_error(do.call(gender_homophily, c(list(papers), arguments)), class = "scientometrics_bad_input")
  })
})

test_that("one name written twice is said in the singular", {
  twice <- data.frame(AU = c("A;A;B", "C;D"), gender = c("male;male;female", "female;male"), PY = 2020)
  muffled <- \(expr) withCallingHandlers(expr, scientometrics_boot_undefined = \(w) invokeRestart("muffleWarning"))
  expect_message(muffled(gender_homophily(twice, within = NULL, permutations = 5, bootstrap = 5, seed = 1)),
                 "1 name is written twice")
})

# ---- strata keys, the interval's centre, NA rows -----------------------------------------------

test_that("a missing journal and a journal named \"NA\" are two strata; case variants are one", {
  # The strata were keyed by paste() of the labels, so NA and "NA" merged into one stratum of 2.
  two <- data.frame(AU = c("A;B", "C;D"), gender = c("male;female", "female;male"), SO = c(NA, "NA"), PY = 2020)
  result <- quiet(gender_homophily(two, within = "journal", permutations = 10, bootstrap = 10, seed = 1))
  expect_equal(nrow(result$strata), 2L)
  expect_equal(result$strata$papers, c(1L, 1L))
  expect_error(quiet(gender_homophily(two, within = "journal", min_stratum = 2, seed = 1)), class = "scientometrics_bad_input")
  # Journals that differ only by capitals are one journal, as the package counts them elsewhere; a blank name is none.
  cased <- data.frame(AU = c("A;B", "C;D", "E;F"), gender = c("male;female", "female;male", "male;male"),
                      SO = c("J Ed", "j ed", ""), PY = 2020)
  strata <- quiet(gender_homophily(cased, within = "journal", permutations = 10, bootstrap = 10, seed = 1))$strata
  expect_equal(strata$journal, c("J Ed", NA))
  expect_equal(strata$papers, c(2L, 1L))
})

test_that("a fractional or infinite year is refused when it makes the strata", {
  fractional <- transform(papers, PY = c(2020.5, rep(2020, 7)))
  expect_error(quiet(gender_homophily(fractional, within = "year", seed = 1)), class = "scientometrics_bad_input")
})

test_that("the interval of alpha_prime is centred as the estimate, whatever the bank", {
  skip_on_cran()
  # The point estimate used all the shuffles and the interval the first K. Each resample is now moved
  # by the bank's offset on the whole data, so a bank of one shuffle gives a wider interval around the same centre.
  corpus <- simulated(200, journals = 4, lean = 1, seed = 4)
  one <- quiet(gender_homophily(corpus, within = "journal", permutations = 400, bootstrap = 400,
                                interval_shuffles = 1, seed = 1))$homophily
  all_of_them <- quiet(gender_homophily(corpus, within = "journal", permutations = 400, bootstrap = 400,
                                        interval_shuffles = 400, seed = 1))$homophily
  middle <- \(table) (table$alpha_prime_low + table$alpha_prime_high) / 2
  expect_lt(max(abs(middle(one) - one$alpha_prime)), 0.03)
  expect_lt(max(abs(middle(all_of_them) - all_of_them$alpha_prime)), 0.03)
  expect_true(all(one$alpha_prime_low < one$alpha_prime & one$alpha_prime < one$alpha_prime_high))
  # Only the interval depends on the bank.
  expect_identical(one[c("alpha", "null_median", "alpha_prime", "p_value", "shuffles")],
                   all_of_them[c("alpha", "null_median", "alpha_prime", "p_value", "shuffles")])
})

test_that("a row without a value has NA p-values, adjusted over the rows that have one", {
  men_first <- data.frame(AU = c("A;B", "C;D", "E;F"), gender = c("male;female", "male;male", "male;female"), PY = 2020)
  expect_false("p_adjusted" %in% names(quiet(gender_homophily(men_first, within = NULL, permutations = 50,
                                                              bootstrap = 20, seed = 1))$homophily))
  expect_error(gender_homophily(men_first, adjust = "mine", seed = 1), class = "scientometrics_bad_input")
  result <- quiet(gender_homophily(men_first, within = NULL, permutations = 50, bootstrap = 20, adjust = "BH", seed = 1))$homophily
  first <- subset(result, authors == "first")
  expect_true(is.na(first$p_value) && is.na(first$p_adjusted))
  # Its null median can still have a value: the shuffles put a woman first.
  expect_false(is.na(first$null_median))
  defined <- subset(result, !is.na(p_value))
  expect_equal(defined$p_adjusted, stats::p.adjust(defined$p_value, method = "BH"))
  expect_true(all(result$shuffles <= 50L))
})


# Four two-author papers MM, FF, MF, FM, one stratum: their author rows as the function builds them.
four <- data.frame(AU = c("A;B", "C;D", "E;F", "G;H"),
                   gender = c("male;male", "female;female", "male;female", "female;male"), PY = 2020)
four_rows <- list(is_man = c(TRUE, TRUE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE), code = rep(1:4, each = 2L),
                  size = rep(2L, 4L), stratum = rep(1L, 8L))

test_that("the alpha_prime interval adds the bank's offset m_K(x) - m_B(x): its ends, recomputed by hand", {
  # The documentation subtracted the offset; the code adds it. The ends are recomputed here from the
  # same random stream (shuffles first, then one pick of papers per resample) with the offset added; with the sign of
  # the old documentation they differ, since the offset of this bank is not 0.
  seed <- 4
  result <- quiet(gender_homophily(four, within = NULL, permutations = 50, bootstrap = 50, interval_shuffles = 1,
                                   seed = seed))$homophily
  observed <- .hm_counts(four_rows$is_man, four_rows$code, four_rows$size)
  by_hand <- .kr_with_seed(seed, {
    null <- .hm_shuffled(four_rows$is_man, four_rows$code, four_rows$size, four_rows$stratum, 50, keep = 1)
    bank <- .hm_row_median(.hm_alpha_columns(four_rows$size, null$men, null$first, null$last))
    primes <- vapply(seq_len(50), \(i) {
      pick <- sample.int(4L, 4L, replace = TRUE)
      alpha_b <- .hm_alpha(four_rows$size[pick], list(men = observed$men[pick], first = observed$first[pick],
                                                      last = observed$last[pick]))
      alpha_b - .hm_row_median(.hm_alpha_columns(four_rows$size[pick], null$men[pick, , drop = FALSE],
                                                 null$first[pick, , drop = FALSE], null$last[pick, , drop = FALSE]))
    }, numeric(3))
    list(all_shuffles = .hm_row_median(null$alpha), bank = bank, primes = primes)
  })
  offset <- by_hand$bank - by_hand$all_shuffles
  expect_gt(abs(offset[1]), 0.1)
  shifted <- by_hand$primes + offset
  ends <- \(draws) stats::quantile(draws[!is.na(draws)], c(0.025, 0.975), names = FALSE)
  expect_equal(c(result$alpha_prime_low[1], result$alpha_prime_high[1]), ends(shifted[1, ]))
  wrong_sign <- by_hand$primes - offset
  expect_false(isTRUE(all.equal(c(result$alpha_prime_low[1], result$alpha_prime_high[1]), ends(wrong_sign[1, ]))))
})

test_that("a bank without a value leaves no interval of alpha_prime, and says so by class", {
  # A small bank can have no value for a row with an estimate (no shuffle of the bank puts a woman
  # first); the interval was NA without a word.
  two <- data.frame(AU = c("A;B", "C;D"), gender = c("male;female", "female;male"), PY = 2020)
  run <- \() withCallingHandlers(
    suppressMessages(gender_homophily(two, within = NULL, permutations = 20, bootstrap = 20, interval_shuffles = 1,
                                      seed = 4)),
    scientometrics_boot_undefined = \(w) invokeRestart("muffleWarning"))
  expect_warning(result <- run()$homophily, class = "scientometrics_bank_undefined")
  first <- subset(result, authors == "first")
  expect_false(is.na(first$alpha_prime))
  expect_true(is.na(first$alpha_prime_low) && is.na(first$alpha_prime_high))
  expect_identical(first$alpha_prime_resamples, 0L)
})

test_that("the resamples of each interval are counted apart, in the columns and in the warning", {
  expect_warning(result <- suppressMessages(gender_homophily(papers, within = NULL, permutations = 20,
                                                              bootstrap = 400, seed = 1))$homophily,
                 "for alpha \\(", class = "scientometrics_boot_undefined")
  first <- subset(result, authors == "first")
  expect_lt(first$resamples, 400L)
  expect_lte(first$alpha_prime_resamples, first$resamples)
  # All authors: a resample lacks a man or a woman far more rarely than a woman first author.
  everyone <- subset(result, authors == "all")
  expect_gt(everyone$resamples, first$resamples)
  skipped <- quiet(gender_homophily(papers, within = NULL, permutations = 20, bootstrap = 50,
                                    interval_shuffles = 0, seed = 1))$homophily
  expect_true(all(is.na(skipped$alpha_prime_resamples)))
})

test_that("a shuffle is a uniform permutation within its stratum, with no tie broken by position", {
  # Random doubles as sort keys can tie and the stable sort then favours the input order. The keys
  # are now a permutation of 1..n (distinct). Three places of one stratum, labels A, B, C coded as which place holds
  # the man: over 6,000 shuffles each place gets the man about 1/3 of the time, and so in a second stratum.
  is_man <- c(TRUE, FALSE, FALSE, TRUE, FALSE, FALSE)
  shuffles <- .kr_with_seed(11, .hm_shuffled(is_man, code = c(1L, 1L, 1L, 2L, 2L, 2L), size = c(3L, 3L),
                                             stratum = c(1L, 1L, 1L, 2L, 2L, 2L), times = 6000, keep = 6000))
  first_is_man <- rowMeans(shuffles$first)
  last_is_man <- rowMeans(shuffles$last)
  expect_equal(first_is_man, c(1 / 3, 1 / 3), tolerance = 0.06)
  expect_equal(last_is_man, c(1 / 3, 1 / 3), tolerance = 0.06)
  # Each stratum keeps its one man in every shuffle.
  expect_true(all(shuffles$men == 1L))
})

test_that("a separator that occurs inside a gender label is refused", {
  # sep = "a" wrote "femaleamale", which no reader can split back.
  odd <- data.frame(AU = c("AliceaBob", "DonaCory"), gender = c("femaleamale", "maleafemale"), PY = 2020)
  expect_error(gender_homophily(odd, sep = "a", within = NULL, seed = 1), class = "scientometrics_bad_input")
})

# ---- added: the illustration of the help page, by enumeration ------------------------

test_that("on the eight equally likely three-author papers, alpha for all authors is -2/7", {
  # Every mix of men (M) and women (F) on three places, once: the papers of independent fair coins.
  mixes <- c("M;M;M", "M;M;F", "M;F;M", "F;M;M", "M;F;F", "F;M;F", "F;F;M", "F;F;F")
  papers <- data.frame(
    AU = sprintf("A%d;B%d;C%d", 1:8, 1:8, 1:8),
    gender = gsub("M", "male", gsub("F", "female", mixes, fixed = TRUE), fixed = TRUE),
    PY = 2020
  )
  found <- get_results(quiet(gender_homophily(papers, within = NULL, permutations = 20, bootstrap = 20,
                                              interval_shuffles = 0, seed = 1)), "homophily")
  # p: (m - 1) / 2 over the seven papers with a man, 0 (x3), 1/2 (x3), 1: 2.5 / 7.
  # q: m / 2 over the seven papers with a woman, 0, 1/2 (x3), 1 (x3): 4.5 / 7.
  expect_equal(found$p[1], 2.5 / 7)
  expect_equal(found$q[1], 4.5 / 7)
  expect_equal(found$alpha, c(-2 / 7, 0, 0))
  # First (last) author a man: his co-authors are men 1, 1/2, 1/2, 0 of the time; a woman, the same.
  expect_equal(c(found$p[2], found$q[2]), c(1 / 2, 1 / 2))
})

test_that("shuffle = \"authors\" keeps one gender per author: two teams of eight papers each, by enumeration", {
  teams <- data.frame(AU = rep(c("A;B", "C;D"), each = 8), gender = rep(c("male;male", "female;female"), each = 8), PY = 2020)
  expect_message(by_place <- gender_homophily(teams, within = NULL, permutations = 500, bootstrap = 20, seed = 1),
                 class = "scientometrics_recurring_authors")
  by_author <- suppressMessages(gender_homophily(teams, within = NULL, permutations = 3000, bootstrap = 20, shuffle = "authors", seed = 1))
  # Two of four authors are men: six assignments, alpha 1 in two of them and -1 in four. p = 1/3.
  expect_identical(get_results(by_author, "homophily")$null_median[1L], -1)
  expect_equal(get_results(by_author, "homophily")$p_value[1L], 1 / 3, tolerance = 0.03)
  expect_lt(get_results(by_place, "homophily")$p_value[1L], 0.01)
  # Every shuffle keeps each author's gender on all their papers, and the number of men.
  who <- rep(1:4, each = 8)[c(rbind(1:8, 9:16), rbind(17:24, 25:32))]
  code <- rep(1:16, each = 2)
  drawn <- .kr_with_seed(1, .hm_shuffled(rep(c(TRUE, FALSE), each = 16), code, rep(2L, 16), rep(1L, 32), 30, keep = 30, who = who))
  expect_true(all(drawn$men %in% c(0L, 2L) | drawn$first != drawn$last))
  expect_true(all(colSums(drawn$men) == 16L))
  expect_error(gender_homophily(teams, shuffle = "bogus", seed = 1), class = "scientometrics_bad_input")
})

test_that("an author belongs to the stratum of most of their places, the lowest among equals", {
  expect_identical(.hm_author_stratum(c(1L, 1L, 1L, 2L, 2L, 3L), c(2L, 2L, 1L, 1L, 3L, 3L)), c(2L, 1L, 3L))
})

test_that("authors without recurrence: the two shuffles are the same null", {
  papers <- data.frame(AU = sprintf("A%d;B%d;C%d", 1:30, 1:30, 1:30),
                       gender = rep(c("male;male;male", "female;female;female", "male;male;female", "female;female;male",
                                      "male;female;female"), 6), PY = 2020)
  run <- \(shuffle) get_results(suppressMessages(gender_homophily(papers, within = NULL, permutations = 100, bootstrap = 20,
                                                                  shuffle = shuffle, seed = 1)), "homophily")
  expect_equal(run("places"), run("authors"))
})
