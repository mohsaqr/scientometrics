# ---- novelty: does a paper combine sources that are rarely combined? --------------

# Every pair of distinct values within each group, as two vectors of row positions. `group` must be sorted.
# The pairs are made at once: row r of a group of k rows pairs with the rows after it in the group.
.nv_pairs <- function(group) {
  size <- tabulate(match(group, unique(group)))
  start <- cumsum(c(1L, size[-length(size)]))
  position <- sequence(size)
  k <- rep.int(size, size)
  partners <- k - position
  first <- rep.int(seq_along(group), partners)
  from <- rep.int(rep.int(start, size) + position, partners)
  second <- from + sequence(partners) - 1L
  list(first = first, second = second)
}

# One value of a choice argument, refused by class (match.arg() raises an unclassed error).
# The default (the whole vector of choices) is its first element.
.nv_one_of <- function(value, choices, argument) {
  if (identical(value, choices)) return(choices[[1L]])
  if (!(is.character(value) && length(value) == 1L && !is.na(value) && value %in% choices)) {
    .bad_input(sprintf("`%s` must be one of %s", argument, paste(dQuote(choices, FALSE), collapse = ", ")))
  }
  value
}

# The `percentile` of each paper's commonness values, each value counted `weight` times: stats::quantile()
# type 7 on the values repeated by their weights, without repeating them. `owner`, `value` and `weight` are
# one element per pair; the result has one row per paper: `paper`, `pairs` (the weights summed) and `commonness`.
.nv_percentile <- function(owner, value, weight, percentile) {
  sorted <- order(owner, value, method = "radix")
  owner <- owner[sorted]
  value <- value[sorted]
  weight <- weight[sorted]
  papers <- owner[!duplicated(owner)]
  size <- as.vector(rowsum(weight, owner, reorder = FALSE))
  # Position k of a paper's repeated values is position before + k of all of them, which lies in the block
  # of the first pair whose running total of weights reaches it.
  before <- cumsum(c(0, size[-length(size)]))
  running <- cumsum(weight)
  at <- \(k) value[findInterval(before + k, running, left.open = TRUE) + 1L]
  index <- 1 + (size - 1) * percentile
  low_position <- floor(index)
  low <- at(low_position)
  high <- at(ceiling(index))
  share <- index - low_position
  # As stats::quantile(): interpolate only between two different values, so the result equals it exactly.
  between <- index > low_position & high != low
  commonness <- low
  commonness[between] <- (1 - share[between]) * low[between] + share[between] * high[between]
  data.frame(paper = papers, pairs = size, commonness = commonness)
}

# The pairs of sources of one year are held at once, each with its two ends, its paper, its weight and its
# commonness: about `.nv_pair_bytes` bytes a pair. A paper of k sources gives k (k + 1) / 2 pairs, so long
# reference lists count by their square. The year with most pairs is checked against the free memory before any
# pair is made, and refused with what it needs, where the memory would run out with no word.
.nv_pair_bytes <- 60
.nv_fits <- function(paper, by_year, free = .rd_memory_free()) {
  pairs <- vapply(by_year, \(rows) {
    sources <- as.numeric(tabulate(match(paper[rows], unique(paper[rows]))))
    sum(sources * (sources + 1) / 2)
  }, numeric(1))
  needed <- max(pairs) * .nv_pair_bytes
  if (is.na(free) || needed <= free) return(invisible(needed))
  stop(errorCondition(sprintf(paste0("paper_novelty: the papers of %s give %s pairs of sources, which need about %s of memory, and %s ",
                                     "are free; give fewer papers (`span`), or more memory"),
                              names(by_year)[which.max(pairs)], format(max(pairs), big.mark = ","), .rd_bytes_said(needed),
                              .rd_bytes_said(free)),
                      class = c("scientometrics_too_large", "scientometrics_bad_input"), needed = needed, free = free,
                      call = NULL))
}

# Commonness of every pair of sources in one year's papers, and each paper's percentile of it.
# `paper`, `code` and `references` are one row per paper and distinct source, sorted by paper then code:
# `references` is how many distinct references of the paper cite the source.
# pairs = "sources": each pair of distinct sources of a paper once. pairs = "references": each pair of
# references, as Lee et al. (2015): the pair (i, j) weighs r_i r_j, the pair (i, i) r_i (r_i - 1) / 2.
.nv_commonness <- function(paper, code, references, percentile, pairs) {
  between <- .nv_pairs(paper)
  a <- code[between$first]
  b <- code[between$second]
  owner <- paper[between$first]
  # Doubles: r_i r_j of two integer counts passes the largest integer at 46,341 references each.
  references <- as.numeric(references)
  weight <- if (identical(pairs, "references")) {
    references[between$first] * references[between$second]
  } else {
    rep(1, length(a))
  }
  if (identical(pairs, "references")) {
    repeated <- references >= 2
    a <- c(a, code[repeated])
    b <- c(b, code[repeated])
    owner <- c(owner, paper[repeated])
    weight <- c(weight, references[repeated] * (references[repeated] - 1) / 2)
  }
  if (length(a) == 0L) return(data.frame(paper = integer(), pairs = numeric(), commonness = numeric()))
  # N_ij: the pairs of sources i and j in the year; N: all pairs; N_i: the pairs that hold source i
  # (a pair of i with itself holds it once).
  key <- a * (max(code) + 1) + b
  pair <- match(key, unique(key))
  n_pair <- as.vector(rowsum(weight, pair, reorder = TRUE))[pair]
  n_all <- sum(weight)
  cross <- a != b
  n_source <- as.vector(tapply(c(weight, weight[cross]), factor(c(a, b[cross]), levels = seq_len(max(code))),
                               sum, default = 0))
  commonness <- n_pair * n_all / (n_source[a] * n_source[b])
  .nv_percentile(owner, commonness, weight, percentile)
}

#' Estimate the combinatorial novelty of papers
#'
#' @description
#' Combinatorial novelty is the rarity of the combinations of sources in the
#' reference list of a paper. `paper_novelty()` estimates the commonness-based
#' novelty of each paper, relative to the papers of the
#' same year in the corpus, with a summary by year.
#'
#' @section Estimator:
#' Among the papers of one year, let \eqn{N_{ij}}{N_ij} be the number of pairs
#' of sources \eqn{i} and \eqn{j}, \eqn{N_i}{N_i} the number of pairs with
#' source \eqn{i}, and \eqn{N} the number of all pairs. The commonness of a pair
#' is
#' \deqn{C_{ij} = \frac{N_{ij} N}{N_i N_j}.}{C_ij = N_ij N / (N_i N_j).}
#' The commonness \eqn{C} of a paper is the 10th percentile (`percentile`) of
#' the commonness of its pairs, with interpolation (type 7 of
#' [stats::quantile()]). The novelty is \eqn{-\ln C}{-log(C)}, with the
#' natural logarithm.
#'
#' The argument `pairs` defines the pairs of a paper:
#' * `"sources"`: each pair of distinct cited sources counts once. Papers with
#'   fewer than two sources have no novelty.
#' * `"references"`: each pair of references counts.
#'   Sources with \eqn{r_i}{r_i} and \eqn{r_j}{r_j} references form
#'   \eqn{r_i r_j}{r_i r_j} pairs, and a source with \eqn{r_i}{r_i} references
#'   forms \eqn{r_i (r_i - 1)/2}{r_i (r_i - 1) / 2} pairs with itself, which
#'   count once in \eqn{N_i}{N_i}.
#'
#' @section Interpretation:
#' Higher values indicate rarer combinations. A novelty of 0 corresponds to a
#' commonness of 1, the product of the marginal proportions. This is not the
#' expected value under random pairing. With `pairs = "sources"`, random pairing
#' gives a commonness of \eqn{N / (2N - 1)}{N / (2N - 1)}, close to 1/2, and a
#' novelty close to \eqn{\ln 2}{log(2)} = 0.69. With `pairs = "references"`, the
#' random value differs between pairs. Values are comparable within a year;
#' between years, this reference value has to be considered.
#'
#' Two sources that occur only with each other in a year have a commonness of
#' \eqn{N}, and a paper with only such pairs has a novelty of
#' \eqn{-\ln N}{-log(N)}, about -10 for 20,000 pairs. Misread sources produce
#' such pairs. The median of a year is less affected than the mean.
#'
#' @section Assumptions:
#' * Pairs are those of the corpus, not of a whole database. A combination that
#'   is common elsewhere can be rare in the corpus.
#' * All sources are included, whatever their number of citations.
#' * Sources are read from the text of the references and identified as in
#'   [reference_ranking()] with `field = "source"`: capitals, punctuation and a
#'   leading `The` are ignored. References without a readable source, such as
#'   most books and reports, are excluded.
#' * A reference without volume and pages has a source only if another
#'   reference names the same source with these numbers.
#' * A reference repeated in one paper counts once. Errors in the separation of
#'   reference lists affect the pairs; see [reference_ranking()].
#'
#' @inheritParams citation_disruption
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with cited references (`CR`) and a year
#'   (`PY`).
#' @param method Novelty indicator: `"commonness"`, the only
#'   value.
#' @param percentile Percentile of the commonness of the pairs of a paper,
#'   between 0 (rarest pair) and 1. Default 0.1.
#' @param pairs Pairs of a paper: `"sources"` (default) or `"references"`; see
#'   Estimator.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the mean
#'   and median novelty by year.
#'
#'   `get_results(x, "novelty")`, one row per paper with a year:
#'   * `paper`, `year`: identifier and year;
#'   * `sources`: number of distinct cited sources;
#'   * `pairs`: number of pairs;
#'   * `commonness`, `novelty`: percentile of the commonness and novelty; `NA`
#'     without pairs.
#'
#'   `get_results(x, "years")`, one row per year with papers:
#'   * `year`, `papers`, `scored`: year, number of papers and of papers with a
#'     novelty;
#'   * `mean_novelty`, `median_novelty`: mean and median; `NA` without values.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no references or years
#'   in the data; an infinite or fractional year; no reference with a readable
#'   source in a paper with a year; missing or repeated identifiers.
#' * Error `scientometrics_too_large` (also `scientometrics_bad_input`): pairs
#'   of one year that exceed the free memory.
#' * Message: numbers of references with a readable source and of papers with a
#'   novelty.
#'
#' @examples
#' # P1 cites journals A, B and C; P2 cites A and B; P3 cites A and D.
#' # The year makes N = 5 pairs; A is in 4 of them, B in 3, C in 2, D in 1.
#' papers <- data.frame(
#'   id = c("P1", "P2", "P3"),
#'   year = 2020,
#'   references = c(
#'     paste("Lee A., T1, J A, 1, pp. 1-9, (2001)", "Kim J., T2, J B, 2, pp. 3-4, (2005)",
#'           "Park S., T3, J C, 3, pp. 5-6, (2008)", sep = "; "),
#'     "Lee A., T1, J A, 1, pp. 1-9, (2001); Kim J., T2, J B, 2, pp. 3-4, (2005)",
#'     "Lee A., T1, J A, 1, pp. 1-9, (2001); Cho M., T4, J D, 4, pp. 7-8, (2010)"
#'   )
#' )
#' x <- paper_novelty(papers)
#' # P3's one pair, A and D: commonness 1 x 5 / (4 x 1) = 1.25.
#' get_results(x, "novelty")
#' get_results(x, "years")
#' median_pair <- paper_novelty(papers, percentile = 0.5)
#' get_results(median_pair, "novelty")
#' @seealso [citation_disruption()] for the disruption index;
#'   [reference_ranking()] for the sources cited.
#' @export
paper_novelty <- function(data, method = c("commonness"), percentile = 0.1, id = NULL, sep = ";", span = NULL,
                          pairs = c("sources", "references"), cited = NULL) {
  method <- .nv_one_of(method, "commonness", "method")
  pairs <- .nv_one_of(pairs, c("sources", "references"), "pairs")
  if (!(is.numeric(percentile) && length(percentile) == 1L && !is.na(percentile) && percentile >= 0 && percentile <= 1)) {
    .bad_input("`percentile` must be one number from 0 to 1")
  }
  data <- .bb_cited(.bb_check(data), cited, "paper_novelty")
  absent <- setdiff(c("CR", "PY"), names(data))
  if (length(absent) > 0L) {
    .bad_input(sprintf("`data` has no column %s", paste(sprintf("`%s`", .bb_tidy_names(absent)), collapse = " or ")))
  }
  data <- .bb_span(data, span)
  .bb_one_string(sep, "sep")
  ids <- .ct_ids(data, id, "novelty_index")
  year <- .bb_years(data$PY, .bb_tidy_names("PY"))
  pieces <- .ct_split(data$CR, sep)
  if (nrow(pieces) == 0L) .bad_input("no paper has a reference in `references`")
  texts <- unique(pieces$reference)
  # A source is known by its key, as reference_ranking(field = "source") knows it: letters and digits in
  # capitals, "&" as "and", no leading "The" ("The Journal A" and "Journal A." are one source); a source read
  # with no letter ("123", "(") is a misreading and no source.
  source_key <- .cr_source_key(.ct_sources(texts))
  source_key[!nzchar(source_key)] <- NA_character_
  pieces$source <- source_key[match(pieces$reference, texts)]
  # A reference repeated in one paper is one reference, however its capitals, spaces and typographic signs are
  # written: the work key of reference_ranking().
  pieces$reference <- .cr_key(pieces$reference)
  unread <- is.na(pieces$source)
  if (all(unread)) .bad_input("no reference names a source that can be read")
  message(sprintf("paper_novelty: %s of %s references name a source that can be read; the others are left out",
                  format(sum(!unread), big.mark = ","), format(length(unread), big.mark = ",")))
  # Each paper with a year and each distinct source it cites, with how many of its distinct references cite it.
  kept <- unique(pieces[!unread & !is.na(year[pieces$paper]), c("paper", "reference", "source"), drop = FALSE])
  if (nrow(kept) == 0L) .bad_input("no paper with a year has a reference whose source can be read")
  kept$code <- match(kept$source, sort(unique(kept$source)))
  cell <- (kept$paper - 1) * max(kept$code) + kept$code
  cited <- data.frame(paper = kept$paper, code = kept$code)[!duplicated(cell), , drop = FALSE]
  cited$references <- tabulate(match(cell, unique(cell)))
  cited <- cited[order(cited$paper, cited$code, method = "radix"), , drop = FALSE]
  by_year <- split(seq_len(nrow(cited)), year[cited$paper])
  .nv_fits(cited$paper, by_year)
  scored <- do.call(rbind, lapply(by_year, \(rows) {
    .nv_commonness(cited$paper[rows], cited$code[rows], cited$references[rows], percentile, pairs)
  }))
  dated <- which(!is.na(year))
  at <- match(dated, scored$paper)
  # `+ 0` turns the -0 of a commonness of exactly 1 into 0.
  table <- data.frame(paper = ids[dated], year = year[dated], sources = tabulate(cited$paper, nbins = nrow(data))[dated],
                      pairs = ifelse(is.na(at), 0, scored$pairs[at]), commonness = scored$commonness[at],
                      novelty = -log(scored$commonness[at]) + 0, stringsAsFactors = FALSE)
  message(sprintf("paper_novelty: %s of %s papers with a year have pairs and a novelty",
                  format(sum(!is.na(table$novelty)), big.mark = ","), format(nrow(table), big.mark = ",")))
  rows <- split(seq_len(nrow(table)), table$year)
  years <- do.call(rbind, lapply(names(rows), \(one) {
    score <- table$novelty[rows[[one]]]
    score <- score[!is.na(score)]
    data.frame(year = as.numeric(one), papers = length(rows[[one]]), scored = length(score),
               mean_novelty = if (length(score)) mean(score) else NA_real_,
               median_novelty = if (length(score)) stats::median(score) else NA_real_)
  }))
  title <- sprintf("Novelty (commonness, percentile %s, pairs of %s)", format(percentile), pairs)
  .bb_result(table, "novelty", "papers", title, list(tables = list(years = years)))
}

# The mean and the median novelty by year; a gap in the years breaks the lines.
.bb_plot_novelty <- function(table, about) {
  shown <- about$tables$years
  shown <- shown[shown$scored > 0, , drop = FALSE]
  if (nrow(shown) == 0L) .bad_input("no year has a paper with a novelty to draw")
  run <- cumsum(c(TRUE, diff(shown$year) != 1))
  long <- data.frame(year = rep(shown$year, 2L), value = c(shown$mean_novelty, shown$median_novelty),
                     measure = factor(rep(c("Mean", "Median"), each = nrow(shown)), levels = c("Mean", "Median")),
                     run = rep(run, 2L))
  long$line <- interaction(long$measure, long$run)
  ggplot2::ggplot(long, ggplot2::aes(.data$year, .data$value, colour = .data$measure, shape = .data$measure,
                                     linetype = .data$measure, group = .data$line)) +
    ggplot2::geom_hline(yintercept = 0, colour = "grey70") +
    ggplot2::geom_line(linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(size = 2) +
    ggplot2::scale_colour_manual(values = .bb_palette[c(5L, 1L)], name = NULL) +
    ggplot2::scale_shape_manual(values = c(16, 17), name = NULL) +
    ggplot2::scale_linetype_manual(values = c("solid", "dashed"), name = NULL) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::labs(x = "Year", y = "Novelty") +
    .bb_theme() +
    .bb_legend_top()
}
