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
.hm_shuffled <- function(is_man, code, size, stratum, times, keep = 0, who = NULL, rank = seq_len(max(stratum))) {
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
  draws <- lapply(seq_len(times), \(i) {
    of_unit <- unit_man
    of_unit[sorted] <- sorted_man[order(sorted_stratum, sample.int(units), method = "radix")]
    counts <- .hm_counts(of_unit[unit], code, size)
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
  pairs <- unique(data.frame(who = who, stratum = stratum))
  pairs$places <- tabulate(match(paste(who, stratum), paste(pairs$who, pairs$stratum)))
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

#' Test whether men and women co-author with their own gender more than chance
#'
#' @description
#' **Experimental.** Under review: its arguments, columns and results may
#' change without notice. Do not rely on it in published work yet.
#'
#' `gender_homophily()` asks whether men co-author with men, and women with
#' women, more often than chance would have them. It gives the homophily
#' coefficient of Holman and Morandin (2019) for all authors, for the first
#' authors and for the last authors: `alpha` is how much more often a
#' co-author of a man is a man than a co-author of a woman is, and
#' `alpha_prime` is `alpha` less its value when the genders are shuffled
#' among the authors. `alpha_prime` above 0 is homophily.
#'
#' @details
#' The genders are read from the `gender` column [gender_infer()] adds. As
#' in Holman and Morandin, a paper counts only when it has two authors or
#' more and every author has a gender (`"female"` or `"male"`); a message
#' counts the papers left out.
#'
#' **The coefficient.** For all authors, `p` is the share of men among the
#' co-authors of a man, averaged over the papers with a man, and `q` the
#' share of men among the co-authors of a woman, averaged over the papers
#' with a woman. On a paper of `n` authors, `m` of them men:
#' \deqn{p = \mathrm{mean}_{m \ge 1} \frac{m - 1}{n - 1}, \qquad
#' q = \mathrm{mean}_{m < n} \frac{m}{n - 1}, \qquad \alpha = p - q.}{p =
#' mean over the papers with a man of (m - 1) / (n - 1), q = mean over the
#' papers with a woman of m / (n - 1), alpha = p - q.}
#' For the first (last) authors, `p` is the share of men among the
#' co-authors of the first (last) author, averaged over the papers whose
#' first (last) author is a man, and `q` the same over those whose first
#' (last) author is a woman. For all authors `alpha` is not 0 by chance
#' when papers are small, because nobody is their own co-author: on
#' three-author papers whose authors are men or women independently with
#' probability 1/2, `p = 2.5/7` and `q = 4.5/7`, so `alpha = -2/7`. The
#' measure is therefore `alpha_prime`, the distance from the shuffles.
#'
#' **The null.** The genders are shuffled among the author places of each
#' stratum (`within`; see `shuffle` for the shuffle among authors), every paper keeping its number of authors,
#' `permutations` times, and `alpha` is computed on each shuffle. The
#' shuffle fixes the number of men in each stratum, so the number on a paper
#' is hypergeometric rather than binomial. It treats author places as
#' exchangeable: one author on several papers can get different genders in
#' a shuffle. `null_median` is the median of the shuffles with a value, and
#' `alpha_prime = alpha - null_median` is the effect.
#'
#' **The p-value** is two-sided, on the distance of `alpha` from a centre:
#' the median of all the values, the observed `alpha` and the shuffled ones
#' together. With `B` shuffles, `b` of them at least as far from the centre
#' as the data,
#' \deqn{p = \frac{1 + b}{1 + B}}{p = (1 + b) / (1 + B)}
#' (Phipson & Smyth, 2010), never 0. Under the null the observed and the
#' shuffled values are exchangeable, and a centre that treats them all alike
#' keeps their distances exchangeable, so the p-value is valid (`P(p <= a)
#' <= a` for `a` a multiple of `1 / (1 + shuffles)`). The distance is from
#' the typical value under the null, not from 0. Holman and Morandin publish
#' a different rule: the share of shuffles whose `|alpha|` is strictly above
#' the observed `|alpha|`, which can be 0, and which for all authors, whose
#' null is far from 0, tests a question that is not homophily and can give a
#' p-value near 1 for a clear homophily. Shuffles without a value (no woman
#' first author in the shuffle, say) are left out: `shuffles` counts those
#' used. A tie with the data, to rounding, counts as at least as far.
#'
#' The p-values are not adjusted for the three rows. With `adjust`,
#' `p_adjusted` applies that method of [stats::p.adjust()] to the rows that
#' have a p-value. The three rows rest on the same papers and the same
#' shuffles, so they are dependent, and the false discovery rate control of
#' a method proved for independent tests (Benjamini & Hochberg, 1995) is not
#' guaranteed here: read `p_adjusted` as a guide.
#'
#' **The intervals.** `conf_low` and `conf_high` are the 2.5th and 97.5th
#' percentiles of `alpha` over `bootstrap` resamples of the papers, as in
#' Holman and Morandin; resamples without a value for a row are left out,
#' and a warning says how many. Papers are resampled as independent units,
#' although an author on several papers ties them together.
#'
#' `alpha_prime_low` and `alpha_prime_high` are the same percentiles of
#' `alpha_prime` over the same resamples, each resample carrying its own
#' null, read from a fixed bank: the first
#' `K = min(interval_shuffles, permutations)` shuffled corpora. With
#' `m_K(x*)` the median `alpha` of the bank on the papers of resample `x*`,
#' `m_K(x)` that median on all the papers and `m_B(x)` the `null_median`, a
#' resample's `alpha_prime` is `alpha(x*) - m_K(x*) + (m_K(x) - m_B(x))`, so
#' the resample that draws every paper once gives the point estimate. The
#' interval carries how the null moves with the papers drawn (their sizes
#' and strata), as measured on the bank. It is a nominal 95% interval
#' conditional on that bank: its ends can change with `K` and the seed,
#' materially when `K` is small, and its coverage is not established when
#' authors recur across papers. Shuffling each resample afresh is not used
#' because it changes the null: a paper drawn twice into a small stratum
#' becomes two papers whose genders a new shuffle can mix, which the data
#' never could. When the bank has no value on the whole data for a row,
#' that row has no interval of `alpha_prime`, and a warning says so.
#' `interval_shuffles = 0` skips this interval.
#'
#' **The strata.** Shuffling within each journal and year keeps a journal or
#' a year with more women from posing as homophily (a Wahlund effect, which
#' Holman and Morandin avoided by computing `alpha` journal by journal and
#' period by period). The price: with `shuffle = "places"` a paper alone in
#' its stratum keeps its mix of men and women in every shuffle, so its share
#' of `alpha` for all authors is the same in the data and in the null (only
#' the order of its byline can change, so for first and last authors it can
#' still move), and strata of two or three papers can exchange little. With
#' `shuffle = "authors"` the mix of such a paper changes only through an
#' author who belongs to another stratum. A corpus of many
#' venues with a few papers each (conference series, a topic search) has
#' many such papers, whose part of `alpha` is the same, or nearly, in the
#' data and in the null, which dilutes the difference; a classed message counts them.
#' `within = "year"` keeps them in play at the risk of
#' the journal effect; `min_stratum` leaves out the papers of the smaller
#' strata, which changes the papers measured. A paper without a journal or
#' year shares the stratum of the others without one, which is never merged
#' with a written value (a journal named `"NA"` is a journal). Journals whose
#' names differ only by capitals are one journal, shown in their most used
#' spelling, and an empty name is no name. A year must be a whole number.
#'
#' **Sampler and seed.** Each shuffle orders the places of a stratum by a
#' permutation from [sample.int()], so it is exactly uniform under R's
#' default sampler (`RNGkind(sample.kind = "Rejection")`), and slightly
#' non-uniform under the legacy `"Rounding"`. With a number for `seed`, the
#' shuffles and resamples run from that seed and the caller's random state
#' is put back afterwards. With `NULL`, they draw from the caller's random
#' state, which moves on.
#'
#' @inheritParams gender_authorship
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) and the `gender`
#'   column that [gender_infer()] adds; a journal (`SO`) and a year (`PY`)
#'   for the strata.
#' @param within The columns within which the genders are shuffled:
#'   `c("journal", "year")` (default), either one, or `NULL` for the whole
#'   corpus. A column the data does not have is left out, and a message says
#'   so.
#' @param permutations How many shuffles, a whole number from 1 to
#'   `.Machine$integer.max`. Default 1000.
#' @param bootstrap How many resamples of the papers, a whole number from 1
#'   to `.Machine$integer.max`. Default 1000.
#' @param seed The seed of the shuffles and resamples, a number within R's
#'   integer range, or `NULL` to use the caller's random state. Default 1.
#' @param interval_shuffles How many of the shuffles (the bank) are
#'   resampled with the papers to give each resample its null median, for
#'   the interval of `alpha_prime`. A whole number from 0 to
#'   `.Machine$integer.max`. Default 50 (at most `permutations` are used); 0
#'   skips that interval.
#' @param min_stratum The fewest papers a stratum must hold for its papers to
#'   be measured, a finite whole number. Default 1: every paper.
#' @param shuffle What the genders are shuffled among. `"places"`
#'   (default, as Holman and Morandin): the author places of a stratum, so
#'   one author on several papers can get different genders in a shuffle.
#'   `"authors"`: the authors, each keeping one gender on all their papers;
#'   an author belongs to the stratum that holds most of their papers (among
#'   equals, that of the earliest year, then the first journal in
#'   alphabetical order; the order of the papers does not matter). Use it when authors recur: place by place, the
#'   papers of one team count as independent and the p-value can be far too
#'   small. A classed message (`scientometrics_recurring_authors`) counts
#'   the places of authors seen before.
#' @param authors The rows of the result: `"all"`, two people work together
#'   when they are on the same paper, whatever their places; `"first"` and
#'   `"last"`, the first or the last author and the others. Default: the three.
#' @param adjust An adjustment of the p-values for the rows, if
#'   wanted: a method of [stats::p.adjust()] such as `"BH"`. Default
#'   `"none"`: no adjustment is made and the result has no `p_adjusted`.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` of kind `"gender_homophily"`, a list of
#'   two data frames.
#'
#'   `get_results(x, "homophily")`, one row per set of authors:
#'   * `authors`: `"all"`, `"first"` or `"last"`.
#'   * `papers`: papers measured (two authors or more, each with a gender),
#'     the same on the three rows.
#'   * `p`, `q`: the mean share of men among the co-authors of a man (of a
#'     man first or last author), and of a woman; 0 to 1.
#'   * `alpha`: `p - q`, -1 to 1; `conf_low`, `conf_high`: its 95% bootstrap
#'     percentile interval.
#'   * `null_median`: the median `alpha` of the shuffles with a value.
#'   * `alpha_prime`: `alpha - null_median`; 0 is no homophily, above 0
#'     homophily.
#'   * `p_value`: the two-sided permutation p-value; `p_adjusted`, only
#'     with `adjust`.
#'   * `alpha_prime_low`, `alpha_prime_high`: the 95% bootstrap percentile
#'     interval of `alpha_prime`, each resample with its own null from the
#'     bank.
#'   * `shuffles`: the shuffles with a value, on which `null_median` and
#'     `p_value` rest; `resamples` and `alpha_prime_resamples`: the
#'     resamples with a value, on which each interval rests (`NA` when the
#'     estimate is `NA` or the interval is skipped).
#'
#'   A set without a paper of one sex (no woman first author, say) has `NA`
#'   in `p` or `q` and in `alpha`, `alpha_prime`, `p_value`, `p_adjusted`
#'   and the intervals; its `null_median` can still have a value, since the
#'   shuffles can put a woman first.
#'
#'   `get_results(x, "strata")`, one row per stratum of the shuffle: the
#'   columns of `within` the data has (`journal`, `year`), `papers` (with
#'   two authors or more, each with a gender, counted before `min_stratum`),
#'   `authorships`, `women` (their share of the authorships, not of distinct
#'   people) and `kept` (`papers` at least `min_stratum`), largest first.
#'   `plot(x)` draws `alpha` with its interval beside the null median.
#'
#'   Raises `scientometrics_bad_input` for an argument not as described,
#'   when the data has no `gender`, when no paper has two authors with a
#'   gender each, when no stratum holds `min_stratum` papers, and when the
#'   papers kept have no man or no woman. Messages count the papers left
#'   out; the message of class `scientometrics_small_strata` counts the
#'   papers alone in their stratum. Warns with
#'   `scientometrics_boot_undefined` when some resamples have no value for
#'   a row that has one (counted apart for `alpha` and `alpha_prime`), and
#'   with `scientometrics_bank_undefined` when the bank has no value for a
#'   row with an estimate.
#'
#' @references
#' Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
#' rate: A practical and powerful approach to multiple testing. *Journal of
#' the Royal Statistical Society: Series B (Methodological), 57*(1),
#' 289-300. \doi{10.1111/j.2517-6161.1995.tb02031.x}
#'
#' Holman, L., & Morandin, C. (2019). Researchers collaborate with
#' same-gendered colleagues more often than expected across the life
#' sciences. *PLoS ONE, 14*(4), e0216128.
#' \doi{10.1371/journal.pone.0216128}
#'
#' Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
#' zero: Calculating exact p-values when permutations are randomly drawn.
#' *Statistical Applications in Genetics and Molecular Biology, 9*(1),
#' Article 39. \doi{10.2202/1544-6115.1585}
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
gender_homophily <- function(data, within = c("journal", "year"), permutations = 1000, bootstrap = 1000, seed = 1,
                             sep = ";", span = NULL, interval_shuffles = 50, min_stratum = 1, adjust = "none",
                             shuffle = c("places", "authors"), authors = c("all", "first", "last")) {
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
                         rank = stratum_rank)
    bank_median <- if (paired > 0) .hm_row_median(.hm_alpha_columns(size, null$men, null$first, null$last))
    resampled <- vapply(seq_len(bootstrap), \(i) {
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
             extra = list(tables = list(strata = strata)))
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
