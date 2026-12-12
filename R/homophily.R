# ---- gender homophily: do men and women co-author with their own gender? ------------

# The three things alpha needs from each paper, read from its authors in byline order: `men`, and whether the
# first and the last author is a man. The rows of `is_man` are grouped by paper, papers in order, so a paper's first
# author is the row after the previous paper's last.
.hm_counts <- function(is_man, code, size) {
  last_row <- cumsum(size)
  list(men = tabulate(code[is_man], nbins = length(size)), first = is_man[last_row - size + 1L],
       last = is_man[last_row])
}

# p and q for all authors, the first and the last (Holman & Morandin 2019): each is the mean over papers of the share
# of men among the co-authors of the author(s) in question. A set with no paper (no woman first, say) has no value
# (NA), not NaN.
.hm_pq <- function(size, men, first, last) {
  average <- \(x) if (length(x)) mean(x) else NA_real_
  others <- size - 1
  own_men <- (men - 1) / others
  own_women <- men / others
  rbind(p = c(all = average(own_men[men >= 1]), first = average(own_men[first]), last = average(own_men[last])),
        q = c(all = average(own_women[men < size]), first = average(own_women[!first]),
              last = average(own_women[!last])))
}

# Alpha = p - q for all authors, the first and the last.
.hm_alpha <- function(size, counts) {
  pq <- .hm_pq(size, counts$men, counts$first, counts$last)
  pq["p", ] - pq["q", ]
}

# Alpha of each column of per-paper counts: `men`, `first` and `last` are matrices with one row per paper and one
# column per corpus (a shuffle, say); the same sums as .hm_pq(), column by column. A 3 x columns matrix.
.hm_alpha_columns <- function(size, men, first, last) {
  others <- size - 1
  own_men <- (men - 1) / others
  own_women <- men / others
  share <- \(values, over) {
    n <- colSums(over)
    ifelse(n > 0, colSums(values * over) / n, NA_real_)
  }
  rbind(all = share(own_men, men >= 1) - share(own_women, men < size),
        first = share(own_men, first) - share(own_women, !first),
        last = share(own_men, last) - share(own_women, !last))
}

# `times` shuffles: the labels are permuted among the author places of each stratum (an integer per row), every
# paper keeping its size. `alpha`, a 3 x times matrix (all, first, last), and the per-paper counts of the first
# `keep` shuffles as papers x keep matrices (`men`, `first`, `last`), for the interval of alpha_prime.
# Each shuffle sorts the places by stratum and then by a uniform random permutation of 1..n (sample.int(), R's
# rejection sampler): the keys are distinct, so no tie is broken by position, and the order within each stratum is a
# uniform permutation, independent across strata.
.hm_shuffled <- function(is_man, code, size, stratum, times, keep = 0, who = NULL, rank = seq_len(max(stratum)),
                         progress = .bb_progress("gender_homophily", FALSE)) {
  # shuffle = "authors": the unit is the author, who keeps one gender on all their papers; an author's stratum is
  # the one most of their papers are in (the first in `rank` among equals). `who` is the author of each place.
  unit <- who %||% seq_along(is_man)
  one <- !duplicated(unit)
  unit_man <- is_man[one][order(unit[one])]
  unit_stratum <- if (is.null(who)) stratum else .hm_author_stratum(who, stratum, rank)
  sorted <- order(unit_stratum, method = "radix")
  sorted_stratum <- unit_stratum[sorted]
  sorted_man <- unit_man[sorted]
  units <- length(sorted)
  progress$stage("the shuffles", total = times, unit = "shuffles")
  draws <- lapply(seq_len(times), \(i) {
    of_unit <- unit_man
    of_unit[sorted] <- sorted_man[order(sorted_stratum, sample.int(units), method = "radix")]
    counts <- .hm_counts(of_unit[unit], code, size)
    progress$tick(i)
    list(alpha = .hm_alpha(size, counts), counts = if (i <= keep) counts)
  })
  kept <- lapply(draws[seq_len(min(keep, times))], `[[`, "counts")
  column <- \(what, type) matrix(vapply(kept, \(counts) counts[[what]], type(length(size))), nrow = length(size))
  list(alpha = matrix(vapply(draws, `[[`, numeric(3), "alpha"), nrow = 3L),
       men = column("men", integer), first = column("first", logical), last = column("last", logical))
}

# The stratum of each author (1..max(who)): the one that holds most of their places, the lowest in `rank` among
# equals. The strata are numbered as the papers come; their rank is by year and journal, so that the order of the
# papers does not say where an author belongs.
.hm_author_stratum <- function(who, stratum, rank = seq_len(max(stratum))) {
  key <- .bb_pair_key(who, stratum)
  once <- !duplicated(key)
  pairs <- data.frame(who = who[once], stratum = stratum[once])
  pairs$places <- tabulate(match(key, key[once]), nbins = sum(once))
  pairs <- pairs[order(pairs$who, -pairs$places, rank[pairs$stratum], method = "radix"), ]
  pairs$stratum[!duplicated(pairs$who)]
}

# The 2.5th and 97.5th percentiles of each row of draws, over the defined draws.
.hm_interval <- function(draws) {
  limits <- apply(draws, 1L, \(row) {
    defined <- row[!is.na(row)]
    if (length(defined)) stats::quantile(defined, c(0.025, 0.975), names = FALSE) else c(NA_real_, NA_real_)
  })
  list(low = limits[1L, ], high = limits[2L, ])
}

# The two-sided permutation p-value of alpha against its shuffles. The statistic is the distance from a centre, as
# the null of alpha for all authors is far from 0; the centre is the median of all the values, the observed one and
# the shuffled ones together, so it is the same function of each of them. Under the null the observed alpha and the
# shuffled ones are exchangeable, hence so are their distances from that common centre, and the rank of the observed
# distance gives a valid p-value: (1 + shuffles at least as far) / (1 + shuffles), never exactly 0 (Phipson & Smyth
# 2010). (A centre taken from the shuffles alone treats the observed value differently from the shuffled ones and
# loses the exchangeability.) Shuffles without a value are left out, so the p-value conditions on the defined ones.
# The null of a small corpus is discrete: a shuffle as far as the data is often the same number reached by other
# sums, so "as far" allows for rounding.
.hm_p_value <- function(null, observed) {
  if (is.na(observed)) return(NA_real_)
  null <- null[!is.na(null)]
  centre <- stats::median(c(observed, null))
  as_far <- abs(null - centre) >= abs(observed - centre) - sqrt(.Machine$double.eps)
  (1 + sum(as_far)) / (1 + length(null))
}

# The median of each row of draws over its defined values; NA for a row without one.
.hm_row_median <- function(draws) {
  apply(draws, 1L, \(row) if (all(is.na(row))) NA_real_ else stats::median(row, na.rm = TRUE))
}


# The strata of the shuffle, one row each: the columns of `within` the data has, `papers` (kept for alpha),
# `authorships` and `women` (their share of the authorships), largest first.
.hm_strata_table <- function(keys, paper_stratum, size, men, min_stratum) {
  papers <- tabulate(paper_stratum, nbins = nrow(keys))
  authorships <- vapply(split(size, factor(paper_stratum, levels = seq_len(nrow(keys)))), sum, numeric(1))
  men_in <- vapply(split(men, factor(paper_stratum, levels = seq_len(nrow(keys)))), sum, numeric(1))
  table <- cbind(keys, data.frame(papers = papers, authorships = authorships, women = 1 - men_in / authorships,
                                  kept = papers >= min_stratum))
  table <- table[do.call(order, c(list(-table$papers), unname(as.list(keys)), method = "radix")), , drop = FALSE]
  rownames(table) <- NULL
  table
}

.hm_count <- function(n) format(n, big.mark = ",")

# A message of class `class`, which a caller can catch or muffle by that class.
.hm_message <- function(text, class) {
  structure(class = c(class, "message", "condition"), list(message = paste0(text, "\n"), call = NULL))
}

#' Test gender homophily in co-authorship
#'
#' @description
#' Gender homophily is the tendency of researchers to co-author with
#' researchers of the same gender. `gender_homophily()` estimates the homophily
#' coefficient \eqn{\alpha} and tests it against
#' a permutation null model, for all authors, first authors and last authors.
#'
#' @section Estimator:
#' For all authors, on a paper with \eqn{n} authors, of whom \eqn{m} are men,
#' \deqn{p = \mathrm{mean}_{m \ge 1} \frac{m - 1}{n - 1}, \qquad
#' q = \mathrm{mean}_{m < n} \frac{m}{n - 1}, \qquad \alpha = p - q,}{p =
#' mean of (m - 1) / (n - 1) over papers with a man, q = mean of m / (n - 1)
#' over papers with a woman, alpha = p - q,}
#' where \eqn{p} is the proportion of men among the co-authors of men and
#' \eqn{q} the proportion of men among the co-authors of women. For first
#' (last) authors, \eqn{p} is the mean proportion of men among the co-authors
#' over papers with a man as first (last) author, and \eqn{q} the same over
#' papers with a woman in that position.
#'
#' @section Null model:
#' The expected value of \eqn{\alpha} under random mixing is negative for small
#' teams, because authors are excluded from their own set of co-authors. For
#' teams of three with gender assigned independently with probability 1/2, the
#' expected value is -2/7. Genders are therefore permuted among the authorships
#' of each stratum (journal and year by default), with team sizes fixed. The
#' corrected coefficient \eqn{\alpha'} (`alpha_prime`) is the difference
#' between \eqn{\alpha} and the median of the permutations (`null_median`).
#'
#' @section Inference:
#' The p-value is two-sided,
#' \deqn{P = \frac{1 + b}{1 + B},}{P = (1 + b) / (1 + B),}
#' where \eqn{b} of \eqn{B} permutations are at least as far as the observed
#' \eqn{\alpha} from the median of the observed and permuted values together. The common centre preserves exchangeability under
#' the null hypothesis. A comparison of absolute values of
#' \eqn{\alpha} with zero is uninformative for all authors, because the null
#' distribution is centred below zero.
#'
#' Confidence intervals are 95% percentile bootstrap intervals over papers. For
#' \eqn{\alpha'}, each bootstrap sample \eqn{x^*}{x*} is corrected with its own
#' null median, computed from the first \eqn{K} permutations
#' (`interval_shuffles`):
#' \deqn{\alpha'(x^*) = \alpha(x^*) - m_K(x^*) + m_K(x) - m_B(x),}{alpha'(x*)
#' = alpha(x*) - m_K(x*) + m_K(x) - m_B(x),}
#' where \eqn{m_K} and \eqn{m_B} are the medians of \eqn{K} and \eqn{B}
#' permutations. The limits depend on the permutations drawn, materially for
#' small \eqn{K}.
#'
#' P-values are unadjusted by default. The three tests share papers and
#' permutations and are dependent; the
#' Benjamini-Hochberg control of the false discovery rate was proved for
#' independent tests.
#'
#' @section Interpretation:
#' \eqn{\alpha' > 0}{alpha' > 0} indicates homophily, \eqn{\alpha' = 0}{alpha' =
#' 0} random mixing, and \eqn{\alpha' < 0}{alpha' < 0} heterophily. Permutation
#' within journals and years prevents differences in gender composition between
#' venues or periods from appearing as homophily (the Wahlund effect).
#'
#' @section Assumptions:
#' * Only papers with at least two authors, all with an assigned gender, are
#'   included.
#' * P-values are too small when authors recur; `shuffle = "authors"` permutes
#'   genders among authors.
#' * With `shuffle = "places"`, a paper alone in its stratum contributes no
#'   information on all authors.
#' * Papers without a journal are treated as one journal, and papers without a
#'   year as one year.
#' @inheritParams gender_authorship
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) and the `gender`
#'   column that [gender_infer()] adds; a journal (`SO`) and a year (`PY`)
#'   for the strata.
#' @param within Strata of the permutation: `c("journal", "year")` (default),
#'   one of the two, or `NULL` for the whole corpus. A column absent from the
#'   data is omitted with a message.
#' @param permutations Number of permutations \eqn{B}; a positive integer.
#'   Default 1000.
#' @param bootstrap Number of bootstrap samples of papers; a positive integer.
#'   Default 1000.
#' @param seed Seed of the permutations and bootstrap samples; an integer, or
#'   `NULL` for the random state of the session. Default `NULL`. With a seed,
#'   the random state of the session is unchanged.
#' @param interval_shuffles Number of permutations \eqn{K} for the confidence
#'   interval of `alpha_prime`; a non-negative integer, at most `permutations`
#'   are used. Default 50; 0 omits the interval.
#' @param min_stratum Minimum number of papers per stratum. Default 1.
#' @param shuffle Unit of the permutation:
#'   * `"places"` (default): authorships;
#'   * `"authors"`: authors, each with one gender on all papers. An author
#'     belongs to the stratum with most papers of that author; ties are
#'     resolved by the earliest year, then by journal in alphabetical order.
#' @param authors Sets of authors tested: `"all"`, all pairs of authors on a
#'   paper; `"first"` and `"last"`, the first or last author and the
#'   co-authors. Default: all three.
#' @param adjust Adjustment of the p-values for the number of tests; a method
#'   of [stats::p.adjust()] such as `"BH"`. Default `"none"`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws
#'   \eqn{\alpha} with its confidence interval and the null median.
#'
#'   `get_results(x, "homophily")`, one row per set of authors:
#'   * `authors`: `"all"`, `"first"` or `"last"`;
#'   * `papers`: number of papers included;
#'   * `p`, `q`: proportions of men among the co-authors of men and of women;
#'   * `alpha`, `conf_low`, `conf_high`: coefficient and 95% confidence
#'     interval;
#'   * `null_median`: median of the permutations;
#'   * `alpha_prime`, `alpha_prime_low`, `alpha_prime_high`: corrected
#'     coefficient and 95% confidence interval;
#'   * `p_value`: two-sided permutation p-value; `p_adjusted`, with `adjust`;
#'   * `shuffles`, `resamples`, `alpha_prime_resamples`: numbers of
#'     permutations and bootstrap samples with a defined value.
#'
#'   The estimates are `NA` for a set without men or without women.
#'
#'   `get_results(x, "strata")`, one row per stratum, largest first:
#'   * `journal`, `year`: the stratum, for the columns in `within`;
#'   * `papers`, `authorships`: numbers of papers and authorships;
#'   * `women`: proportion of women among the authorships;
#'   * `kept`: whether the stratum has at least `min_stratum` papers.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no `gender` column; no
#'   paper with two authors of assigned gender; no stratum with `min_stratum`
#'   papers; only men or only women among the authors.
#' * Warning `scientometrics_boot_undefined`: bootstrap samples without a
#'   defined estimate.
#' * Warning `scientometrics_bank_undefined`: no defined null median for the
#'   interval of `alpha_prime`.
#' * Message `scientometrics_small_strata`: number of papers alone in a stratum.
#' * Message `scientometrics_recurring_authors`: number of authorships of
#'   recurring authors.
#'
#' @seealso [gender_infer()] to add the genders, [gender_authorship()] for the
#'   share of women.
#'
#' @examples
#' # 30 three-author papers, five mixes of men and women, all in one year.
#' papers <- data.frame(
#'   AU = sprintf("A%d;B%d;C%d", 1:30, 1:30, 1:30),
#'   gender = rep(c("male;male;male", "female;female;female", "male;male;female",
#'                  "female;female;male", "male;female;female"), 6),
#'   PY = 2020
#' )
#' homophily <- gender_homophily(papers, within = NULL, permutations = 200,
#'                               bootstrap = 200, interval_shuffles = 20)
#' homophily
#' get_results(homophily, "strata")
#' @export
gender_homophily <- function(data, within = c("journal", "year"), permutations = 1000, bootstrap = 1000, seed = NULL,
                             sep = ";", span = NULL, interval_shuffles = 50, min_stratum = 1, adjust = "none",
                             shuffle = c("places", "authors"), authors = c("all", "first", "last"), verbose = FALSE) {
  progress <- .bb_progress("gender_homophily", verbose)
  shuffle <- .bb_arg(shuffle)
  if (!(is.character(authors) && length(authors) >= 1L && all(authors %in% c("all", "first", "last")))) {
    .bad_input("`authors` must be among \"all\", \"first\" and \"last\"")
  }
  .pc_count(permutations, "permutations")
  .ft_check_test(0.95, adjust)
  .pc_count(bootstrap, "bootstrap")
  .pc_count(interval_shuffles, "interval_shuffles", least = 0)
  .pc_count(min_stratum, "min_stratum", most = Inf)
  if (!(is.null(seed) || (is.numeric(seed) && length(seed) == 1L && is.finite(seed) &&
                          abs(seed) <= .Machine$integer.max))) {
    .bad_input("`seed` must be one number that set.seed() takes (within R's integer range), or NULL")
  }
  if (!is.null(within) && !(is.character(within) && all(within %in% c("journal", "year")) && !anyDuplicated(within))) {
    .bad_input("`within` must be NULL, \"journal\", \"year\" or both")
  }
  data <- .bb_span(.bb_check(data), span)
  map <- .gd_map(data, sep)
  long <- .ay_long(data, sep, "gender_homophily", years = FALSE)
  long$male <- .gd_groups(map, long$author)

  # Papers with two authors or more, every one of them with a gender.
  unknown <- tabulate(long$paper[long$male == "unassigned"], nbins = nrow(data))
  eligible <- long$size >= 2L & unknown[long$paper] == 0L
  papers_with_authors <- length(unique(long$paper))
  single <- length(unique(long$paper[long$size == 1L]))
  long <- long[eligible, , drop = FALSE]
  n_eligible <- length(unique(long$paper))
  message(sprintf(paste0("gender_homophily: %s of %s papers with authors have two authors or more, each with a ",
                         "gender; %s have one author and %s an author without one"),
                  .hm_count(n_eligible), .hm_count(papers_with_authors), .hm_count(single),
                  .hm_count(papers_with_authors - n_eligible - single)))
  if (n_eligible == 0L) .bad_input("no paper has two authors or more, each with a gender")

  # The strata of the shuffle, by paper.
  columns <- c(journal = "SO", year = "PY")
  present <- within[columns[within] %in% names(data)]
  if (length(present) < length(within)) {
    message(sprintf("gender_homophily: the data has no %s; the shuffle is not within it",
                    paste(setdiff(within, present), collapse = " or ")))
  }
  paper_ids <- unique(long$paper)
  # The journal as the package counts it (case variants are one journal, in their most used spelling; an empty name
  # is no name), the year as a whole year. A missing value is a stratum value of its own, never merged with a name.
  stratum_value <- \(name) {
    if (name == "year") return(.bb_years(data$PY, "year"))
    .bb_one_spelling(.pc_label(data$SO))
  }
  keys <- if (length(present)) {
    stats::setNames(lapply(present, \(name) stratum_value(name)[paper_ids]), present) |>
      as.data.frame(stringsAsFactors = FALSE)
  } else {
    data.frame(row.names = seq_along(paper_ids))
  }
  paper_stratum <- if (length(present)) .pc_group_codes(as.list(keys)) else rep(1L, length(paper_ids))
  stratum_keys <- keys[!duplicated(paper_stratum), , drop = FALSE]
  eligible_size <- tabulate(match(long$paper, paper_ids), nbins = length(paper_ids))
  eligible_men <- tabulate(match(long$paper[long$male == "male"], paper_ids), nbins = length(paper_ids))
  # The rank of each stratum, earliest year first and then by journal (a missing value last).
  ranked_by <- unname(as.list(stratum_keys[intersect(c("year", "journal"), names(stratum_keys))]))
  stratum_rank <- if (length(present)) order(do.call(order, c(ranked_by, method = "radix"))) else 1L
  strata <- .hm_strata_table(stratum_keys, paper_stratum, eligible_size, eligible_men, min_stratum)

  stratum_papers <- tabulate(paper_stratum)
  if (length(present)) {
    alone <- sum(stratum_papers == 1L)
    if (alone > 0L) {
      message(.hm_message(
        sprintf(paste0("gender_homophily: %s of %s papers (%.0f%%) are alone in their %s stratum, %s more in ",
                       "strata of 2-3; %s"),
                .hm_count(alone), .hm_count(n_eligible), 100 * alone / n_eligible, paste(present, collapse = " x "),
                .hm_count(sum(stratum_papers[stratum_papers %in% 2:3])),
                if (shuffle == "places") {
                  paste0("a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can ",
                         "change), so for all authors it is the same in the data and the null")
                } else {
                  paste0("a shuffle changes the mix of men and women of a paper alone only through an author who ",
                         "belongs to another stratum")
                }), "scientometrics_small_strata"))
    }
  }
  measured <- stratum_papers[paper_stratum] >= min_stratum
  if (!all(measured)) {
    message(sprintf("gender_homophily: %s papers in strata of fewer than %s papers are left out (`min_stratum`)",
                    .hm_count(sum(!measured)), format(min_stratum)))
    if (!any(measured)) .bad_input(sprintf("no stratum holds %s papers or more (`min_stratum`)", format(min_stratum)))
    long <- long[measured[match(long$paper, paper_ids)], , drop = FALSE]
  }

  # One code per measured paper, its rows in byline order; the stratum of each author row.
  code <- match(long$paper, unique(long$paper))
  stopifnot("author rows must be grouped by paper, in order" = !is.unsorted(code))
  n_papers <- max(code)
  is_man <- long$male == "male"
  size <- tabulate(code, nbins = n_papers)
  stratum <- paper_stratum[match(long$paper, paper_ids)]
  observed <- .hm_counts(is_man, code, size)
  # An author on several papers: shuffled place by place, one person can be a man on one paper and a woman on the
  # next, and the papers of a team that writes together count as so many independent teams.
  person <- match(.rp_key(long$author), unique(.rp_key(long$author)))
  recurring <- sum(duplicated(person))
  who <- if (shuffle == "authors") person
  if (is.null(who) && recurring > 0L) {
    message(.hm_message(
      sprintf(paste0("gender_homophily: %s of %s author places (%.0f%%) are of an author seen before; the shuffle is ",
                     "place by place, which reads the papers of one team as independent and can make the p-value ",
                     "too small. `shuffle = \"authors\"` keeps the gender of each author"),
              .hm_count(recurring), .hm_count(length(person)), 100 * recurring / length(person)),
      "scientometrics_recurring_authors"))
  }
  if (all(observed$men == 0L) || all(observed$men == size)) .bad_input("the papers kept need some men and some women")
  alpha <- .hm_alpha(size, observed)

  # Each resample takes the same papers from the data and from the first `interval_shuffles` shuffles (the bank): its
  # alpha_prime is its alpha minus the median alpha of those shuffled papers, plus the bank's offset on the whole
  # data (below), so that the resample that draws every paper once gives the point estimate.
  paired <- min(interval_shuffles, permutations)
  run <- function() {
    null <- .hm_shuffled(is_man, code, size, stratum, permutations, keep = paired, who = who,
                         rank = stratum_rank, progress = progress)
    bank_median <- if (paired > 0) .hm_row_median(.hm_alpha_columns(size, null$men, null$first, null$last))
    progress$stage("the resamples", total = bootstrap, unit = "resamples")
    resampled <- vapply(seq_len(bootstrap), \(i) {
      on.exit(progress$tick(i), add = TRUE, after = FALSE)
      pick <- sample.int(n_papers, n_papers, replace = TRUE)
      alpha_b <- .hm_alpha(size[pick], list(men = observed$men[pick], first = observed$first[pick],
                                            last = observed$last[pick]))
      prime_b <- if (paired > 0) {
        shuffled_b <- .hm_alpha_columns(size[pick], null$men[pick, , drop = FALSE], null$first[pick, , drop = FALSE],
                                        null$last[pick, , drop = FALSE])
        alpha_b - apply(shuffled_b, 1L, \(row) if (all(is.na(row))) NA_real_ else stats::median(row, na.rm = TRUE))
      } else {
        rep(NA_real_, 3L)
      }
      c(alpha_b, prime_b)
    }, numeric(6))
    list(null = null$alpha, resampled = matrix(resampled, nrow = 6L), bank_median = bank_median)
  }
  draws <- if (is.null(seed)) run() else .kr_with_seed(seed, run())

  pq <- .hm_pq(size, observed$men, observed$first, observed$last)
  null_median <- .hm_row_median(draws$null)
  alpha_prime <- unname(alpha) - null_median
  alpha_draws <- draws$resampled[1:3, , drop = FALSE]
  # The bank of the first `paired` shuffles has its own median on the whole data, m_K(x); the point estimate uses
  # all the shuffles, m_B(x). Each resample's alpha_prime, alpha(x*) - m_K(x*), gets m_K(x) - m_B(x) added, so the
  # resample that draws every paper once gives alpha(x) - m_B(x), the estimate (when those medians exist).
  bank_offset <- if (paired > 0) null_median - draws$bank_median else rep(0, 3L)
  prime_draws <- draws$resampled[4:6, , drop = FALSE] - bank_offset
  rows <- c("all", "first", "last")
  chosen <- rows %in% authors
  # A row with an estimate whose bank has no value on the whole data (a bank of few shuffles, none with a woman
  # first, say) can have no interval of alpha_prime at all: said, not left silent.
  bank_empty <- chosen & paired > 0 & !is.na(alpha_prime) & is.na(draws$bank_median)
  if (any(bank_empty)) {
    warning(warningCondition(
      sprintf(paste0("gender_homophily: the bank of %s shuffles has no value for the %s authors, so alpha_prime has ",
                     "no interval there; a larger `interval_shuffles` gives it one"),
              format(paired), paste(rows[bank_empty], collapse = ", ")),
      class = "scientometrics_bank_undefined", call = NULL))
  }
  # A row whose observed value is defined but some of whose resamples have none (no woman first author among the
  # papers drawn, say) is warned about, the interval of alpha and that of alpha_prime counted apart: each interval is
  # over its own defined resamples (the columns `resamples` and `alpha_prime_resamples`).
  alpha_used <- as.integer(rowSums(!is.na(alpha_draws)))
  prime_used <- if (paired > 0) as.integer(rowSums(!is.na(prime_draws))) else rep(NA_integer_, 3L)
  short_alpha <- chosen & !is.na(alpha) & alpha_used < bootstrap
  short_prime <- chosen & paired > 0 & !is.na(alpha_prime) & !bank_empty & prime_used < bootstrap
  if (any(short_alpha | short_prime)) {
    said <- \(short, used, what) if (any(short)) {
      sprintf("%s for %s (%s authors)", paste(bootstrap - used[short], collapse = ", "), what,
              paste(rows[short], collapse = ", "))
    }
    warning(warningCondition(
      sprintf("gender_homophily: of %s resamples, %s have no value; the intervals are over the others", bootstrap,
              paste(c(said(short_alpha, alpha_used, "alpha"), said(short_prime, prime_used, "alpha_prime")),
                    collapse = "; ")),
      class = "scientometrics_boot_undefined", call = NULL))
  }
  alpha_interval <- .hm_interval(alpha_draws)
  prime_interval <- if (paired > 0) {
    .hm_interval(prime_draws)
  } else {
    list(low = rep(NA_real_, 3L), high = rep(NA_real_, 3L))
  }
  p_value <- vapply(seq_len(3L), \(i) .hm_p_value(draws$null[i, ], unname(alpha)[i]), numeric(1))
  table <- data.frame(
    authors = c("all", "first", "last"),
    papers = rep(n_papers, 3L),
    p = unname(pq["p", ]),
    q = unname(pq["q", ]),
    alpha = unname(alpha),
    conf_low = alpha_interval$low,
    conf_high = alpha_interval$high,
    null_median = null_median,
    alpha_prime = alpha_prime,
    p_value = p_value,
    p_adjusted = stats::p.adjust(ifelse(chosen, p_value, NA), method = adjust),
    alpha_prime_low = prime_interval$low,
    alpha_prime_high = prime_interval$high,
    shuffles = as.integer(rowSums(!is.na(draws$null))),
    resamples = ifelse(is.na(alpha), NA_integer_, alpha_used),
    alpha_prime_resamples = ifelse(is.na(alpha_prime), NA_integer_, prime_used),
    stringsAsFactors = FALSE)
  table <- table[chosen, , drop = FALSE]
  rownames(table) <- NULL
  # No adjustment unless it is asked for.
  if (identical(adjust, "none")) table$p_adjusted <- NULL
  .bb_result(table, "gender_homophily", "papers",
             sprintf("Gender homophily of co-authorship, %s papers, %s shuffles of %s%s%s", .hm_count(n_papers),
                     format(permutations), shuffle,
                     if (length(present)) paste(" within", paste(present, collapse = " and ")) else "",
                     if (paired > 0) sprintf("; alpha_prime interval on a bank of %s shuffles", format(paired)) else ""),
             extra = list(tables = list(strata = strata))) |>
    .bb_done(progress)
}

# Observed alpha with its interval, and the null median, for each set of authors.
.bb_plot_gender_homophily <- function(table, about) {
  # plot() writes the names with a capital: both spellings are read.
  table$authors <- factor(tolower(table$authors), levels = rev(c("all", "first", "last")), labels = rev(c("All", "First", "Last")))
  table <- table[!is.na(table$alpha), , drop = FALSE]
  if (nrow(table) == 0L) .no_figure("homophily has no value in this data: there is nothing to draw")
  ggplot2::ggplot(table, ggplot2::aes(y = .data$authors)) +
    ggplot2::geom_vline(xintercept = 0, colour = "grey70") +
    ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$conf_low, xmax = .data$conf_high), width = 0.15,
                           orientation = "y", colour = .bb_palette[5L]) +
    ggplot2::geom_point(ggplot2::aes(x = .data$alpha, shape = "Observed"), colour = .bb_palette[5L], size = 2.6) +
    ggplot2::geom_point(ggplot2::aes(x = .data$null_median, shape = "Shuffled (median)"), colour = .bb_palette[1L],
                        size = 2.6) +
    ggplot2::scale_shape_manual(values = c(Observed = 16, `Shuffled (median)` = 4), name = NULL) +
    ggplot2::labs(x = "Homophily (alpha)", y = NULL) +
    .bb_theme() +
    .bb_legend_top()
}
