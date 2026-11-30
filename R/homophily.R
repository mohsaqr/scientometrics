# ---- gender homophily: do men and women co-author with their own gender? ------------

# Alpha for all authors, the first and the last, from per-paper counts: `size` authors, `men` of them men,
# `first` and `last` TRUE for a man. p - q, each the mean over papers of the share of men among the co-authors.
.hm_alpha <- function(size, men, first, last) {
  others <- size - 1
  own_men <- (men - 1) / others
  own_women <- men / others
  all <- mean(own_men[men >= 1]) - mean(own_women[men < size])
  c(all = all, first = mean(own_men[first]) - mean(own_women[!first]),
    last = mean(own_men[last]) - mean(own_women[!last]))
}

#' Gender homophily of co-authorship
#'
#' @description
#' Do men co-author with men, and women with women, more than chance
#' would have them? The coefficient of Holman and Morandin (2019): `alpha`
#' is how much more often a co-author of a man is a man than a co-author of
#' a woman is, against the same coefficient when the authors are shuffled
#' across the papers.
#'
#' @details
#' Read from the `gender` column [infer_gender()] adds. As Holman and
#' Morandin, a paper counts only when it has two authors or more and every
#' author has a gender (`"female"` or `"male"`); the papers left out are
#' counted in a message.
#'
#' * `all`: `p` is the share of men among the co-authors of a man,
#'   averaged over the papers with a man; `q` the share of men among the
#'   co-authors of a woman, averaged over the papers with a woman.
#' * `first`, `last`: `p` the share of men among the co-authors of the
#'   first (last) author, averaged over the papers whose first (last)
#'   author is a man; `q` the same over those whose first (last) author is
#'   a woman.
#'
#' `alpha = p - q`. For all authors it is not 0 by chance when papers
#' are small: with three authors and as many men as women, shuffled papers
#' give `p = 2.5/7` and `q = 4.5/7`, so `alpha = -2/7`. The measure is
#' therefore `alpha_prime`, the distance from the shuffles; 0 is no
#' homophily. `conf_low` and `conf_high` are the
#' 2.5th and 97.5th percentiles of `alpha` over `bootstrap` resamples of
#' the papers. The null: the genders of all author places are shuffled
#' across the papers `permutations` times, each paper keeping its number
#' of authors, and `alpha` is computed again; `null_median` is the median,
#' `alpha_prime = alpha - null_median`, and `p_value` the share of shuffles
#' at least as far from `null_median` as the observed `alpha`, counted as
#' `(1 + shuffles that far) / (1 + shuffles)` (Phipson & Smyth 2010), then
#' adjusted for the three rows by Benjamini and Hochberg (`p_adjusted`).
#' Holman and Morandin write the share of shuffles with `|alpha|` above
#' the observed `|alpha|`; that assumes the shuffles centre on 0, which
#' they do not for all authors (above), and there it can give 1 for a
#' clear homophily. `conf_low` and `conf_high` are for `alpha`, as in their
#' paper; subtract `null_median` for `alpha_prime`. Shuffling within each
#' journal and year (`within`) keeps a journal or year with more women
#' from making homophily appear (the Wahlund effect); Holman and Morandin
#' do not state their strata, so this is a choice.
#'
#' @inheritParams author_gender
#' @param within The columns within which the genders are shuffled:
#'   `c("journal", "year")` (default), either one, or `NULL` for the whole
#'   corpus. A column the data does not have is left out, and said.
#' @param permutations How many shuffles. Default 1000.
#' @param bootstrap How many resamples of the papers. Default 1000.
#' @param seed The seed of the shuffles and resamples; the caller's random
#'   state is put back. Default 1.
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$homophily`: one row per set of authors (`all`, `first`, `last`):
#'   `authors`, `papers`, `p`, `q`, `alpha`, `conf_low`, `conf_high`,
#'   `null_median`, `alpha_prime`, `p_value` and `p_adjusted`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument, when the data has
#' no `gender`, or when no paper has two authors with a gender each, or no
#' paper with a man or none with a woman.
#'
#' @references
#' Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
#' zero: Calculating exact p-values when permutations are randomly drawn.
#' *Statistical Applications in Genetics and Molecular Biology*, 9(1),
#' Article 39. \doi{10.2202/1544-6115.1585}
#'
#' Holman, L., & Morandin, C. (2019). Researchers collaborate with
#' same-gendered colleagues more often than expected across the life
#' sciences. *PLoS ONE*, 14(4), e0216128.
#' \doi{10.1371/journal.pone.0216128}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("A;B", "C;D", "E;F", "G;H", "I;J;K", "L;M"),
#'   gender = c("male;male", "female;female", "male;male", "female;female", "male;male;female", "female;male"),
#'   PY = 2020
#' )
#' gender_homophily(papers, within = NULL, permutations = 200, bootstrap = 200)
#' @seealso [infer_gender()], [author_gender()]
#' @export
gender_homophily <- function(data, within = c("journal", "year"), permutations = 1000, bootstrap = 1000, seed = 1,
                             sep = ";", span = NULL) {
  .bb_whole(permutations, "permutations")
  .bb_whole(bootstrap, "bootstrap")
  if (!(is.numeric(seed) && length(seed) == 1L && !is.na(seed))) .bad_input("`seed` must be one number")
  if (!is.null(within) && !(is.character(within) && all(within %in% c("journal", "year")) && !anyDuplicated(within))) {
    .bad_input("`within` must be NULL, \"journal\", \"year\" or both")
  }
  data <- .bb_span(.bb_check(data), span)
  map <- .gd_map(data, sep)
  long <- .ay_long(data, sep, "gender_homophily", years = FALSE)
  long$male <- .gd_groups(map, long$author)
  # Papers with two authors or more, every one of them with a gender.
  unknown <- tabulate(long$paper[long$male == "unassigned"], nbins = nrow(data))
  kept <- long$size >= 2L & unknown[long$paper] == 0L
  papers_with_authors <- length(unique(long$paper))
  single <- sum(long$size == 1L)
  long <- long[kept, , drop = FALSE]
  code <- match(long$paper, unique(long$paper))
  n_papers <- max(code, 0L)
  message(sprintf(paste0("gender_homophily: %s of %s papers with authors have two authors or more, each with a gender; ",
                         "%s have one author and %s an author without one"),
                  format(n_papers, big.mark = ","), format(papers_with_authors, big.mark = ","),
                  format(single, big.mark = ","), format(papers_with_authors - n_papers - single, big.mark = ",")))
  if (n_papers == 0L) .bad_input("no paper has two authors or more, each with a gender")
  is_man <- long$male == "male"
  size <- tabulate(code, nbins = n_papers)
  first_row <- which(long$position == 1L)
  last_row <- which(long$position == long$size)
  per_paper <- \(man) list(men = tabulate(code[man], nbins = n_papers), first = man[first_row][order(code[first_row])],
                           last = man[last_row][order(code[last_row])])
  observed <- per_paper(is_man)
  if (all(observed$men == 0L) || all(observed$men == size)) .bad_input("the papers kept need some men and some women")
  alpha <- .hm_alpha(size, observed$men, observed$first, observed$last)
  # The strata of the shuffle: rows sorted by stratum, so that ordering by stratum and a random key shuffles inside each.
  present <- within[c(journal = "SO", year = "PY")[within] %in% names(data)]
  if (length(present) < length(within)) {
    message(sprintf("gender_homophily: the data has no %s; the shuffle is not within it", paste(setdiff(within, present), collapse = " or ")))
  }
  stratum <- if (length(present)) {
    do.call(paste, c(lapply(present, \(name) as.character(data[[c(journal = "SO", year = "PY")[[name]]]])[long$paper]), sep = "\r"))
  } else {
    rep("", nrow(long))
  }
  sorted <- order(stratum, method = "radix")
  strata_sorted <- stratum[sorted]
  draws <- .kr_with_seed(seed, {
    null <- vapply(seq_len(permutations), \(i) {
      shuffled <- is_man
      shuffled[sorted] <- is_man[sorted][order(strata_sorted, stats::runif(length(sorted)), method = "radix")]
      again <- per_paper(shuffled)
      .hm_alpha(size, again$men, again$first, again$last)
    }, numeric(3))
    resampled <- vapply(seq_len(bootstrap), \(i) {
      pick <- sample.int(n_papers, n_papers, replace = TRUE)
      .hm_alpha(size[pick], observed$men[pick], observed$first[pick], observed$last[pick])
    }, numeric(3))
    list(null = matrix(null, nrow = 3L), resampled = matrix(resampled, nrow = 3L))
  })
  others <- size - 1
  table <- data.frame(
    authors = c("all", "first", "last"),
    papers = c(n_papers, n_papers, n_papers),
    p = c(mean(((observed$men - 1) / others)[observed$men >= 1]), mean(((observed$men - 1) / others)[observed$first]),
          mean(((observed$men - 1) / others)[observed$last])),
    q = c(mean((observed$men / others)[observed$men < size]), mean((observed$men / others)[!observed$first]),
          mean((observed$men / others)[!observed$last])),
    alpha = unname(alpha),
    conf_low = apply(draws$resampled, 1L, stats::quantile, probs = 0.025, na.rm = TRUE, names = FALSE),
    conf_high = apply(draws$resampled, 1L, stats::quantile, probs = 0.975, na.rm = TRUE, names = FALSE),
    null_median = apply(draws$null, 1L, stats::median, na.rm = TRUE),
    stringsAsFactors = FALSE)
  table$alpha_prime <- table$alpha - table$null_median
  # Two-sided, as the distance from the centre of the shuffles; never exactly 0 (Phipson & Smyth 2010).
  table$p_value <- vapply(seq_len(3L), \(i) {
    null <- draws$null[i, !is.na(draws$null[i, ])]
    (1 + sum(abs(null - table$null_median[i]) >= abs(table$alpha_prime[i]))) / (1 + length(null))
  }, numeric(1))
  table$p_adjusted <- stats::p.adjust(table$p_value, method = "BH")
  .bb_result(table, "gender_homophily", "papers",
             sprintf("Gender homophily of co-authorship, %s papers, %s shuffles%s", format(n_papers, big.mark = ","),
                     format(permutations), if (length(present)) paste(" within", paste(present, collapse = " and ")) else ""))
}

# Observed alpha with its interval, and the null median, for each set of authors.
.bb_plot_gender_homophily <- function(table, about) {
  table$authors <- factor(table$authors, levels = rev(c("all", "first", "last")))
  ggplot2::ggplot(table, ggplot2::aes(y = .data$authors)) +
    ggplot2::geom_vline(xintercept = 0, colour = "grey70") +
    ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$conf_low, xmax = .data$conf_high), width = 0.15,
                           orientation = "y", colour = .bb_palette[5L]) +
    ggplot2::geom_point(ggplot2::aes(x = .data$alpha, shape = "Observed"), colour = .bb_palette[5L], size = 2.6) +
    ggplot2::geom_point(ggplot2::aes(x = .data$null_median, shape = "Shuffled (median)"), colour = .bb_palette[1L], size = 2.6) +
    ggplot2::scale_shape_manual(values = c(Observed = 16, `Shuffled (median)` = 4), name = NULL) +
    ggplot2::labs(x = "Homophily (alpha)", y = NULL) +
    .bb_theme() +
    .bb_legend_top()
}
