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

# Commonness of every pair of sources in one year's papers, and each paper's percentile of it.
# `paper` and `code` are the papers and their distinct sources, sorted by paper then code.
.nv_commonness <- function(paper, code, percentile) {
  pairs <- .nv_pairs(paper)
  if (length(pairs$first) == 0L) return(data.frame(paper = integer(), pairs = integer(), commonness = numeric()))
  a <- code[pairs$first]
  b <- code[pairs$second]
  owner <- paper[pairs$first]
  n_pairs <- length(a)
  # How often each pair, and each source in any pair, occurs in the year.
  key <- a * (max(code) + 1) + b
  n_ab <- tabulate(match(key, unique(key)))[match(key, unique(key))]
  n_source <- tabulate(c(a, b), nbins = max(code))
  commonness <- n_ab * n_pairs / (n_source[a] * n_source[b])
  rows <- split(commonness, owner)
  data.frame(paper = as.integer(names(rows)), pairs = lengths(rows),
             commonness = vapply(rows, \(value) unname(stats::quantile(value, percentile, type = 7)), numeric(1)))
}

#' Novelty of the papers of a corpus
#'
#' @description
#' For each paper, how unusual the combinations of sources (journals,
#' mostly) in its reference list are, against all the combinations made by
#' the papers of the same year: commonness novelty (Lee, Walsh & Wang 2015).
#'
#' @details
#' The source of each reference is read from its text, as in
#' [cited_references()] with `field = "source"`; a reference whose source
#' cannot be read (a book, a report) is left out and counted. For the
#' papers of year `t`, every pair of distinct sources a paper cites is one
#' pair of the year (a paper counts a pair once however many works of the
#' two sources it cites). With `N_ij` the pairs of sources `i` and `j`,
#' `N_i` the pairs that hold `i` and `N` all pairs of the year, the
#' commonness of a pair is `N_ij N / (N_i N_j)`: observed over the number
#' expected if sources were combined at random. A paper's `novelty` is
#' `-log` of the `percentile` (default the 10th, as Lee et al.) of the
#' commonness of its pairs (`stats::quantile()`, type 7). A paper citing
#' fewer than two sources has none. A pair of two sources that only one
#' paper of the year cites, and nothing else, has commonness `N`, so a
#' paper citing a few rare sources can have a strongly negative novelty;
#' the median of a year is the safer summary.
#'
#' The pairs are those of the corpus: a field export sees the
#' combinations its own papers make, and a combination common elsewhere can
#' look rare inside it (Bradley et al. 2020 report many signs changing for
#' Uzzi's measure when the background changes).
#'
#' @inheritParams disruption_index
#' @param method `"commonness"`: Lee, Walsh and Wang (2015), the one method
#'   so far.
#' @param percentile Which percentile of a paper's commonness values is its
#'   score, between 0 and 1. Default 0.1.
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$novelty`: one row per paper with a year, in the order of the data:
#'   `paper` (its identifier), `year`, `sources` (distinct sources it
#'   cites), `pairs`, `commonness` (the percentile) and `novelty`.
#'   `x$years`: one row per year: `year`, `papers`, `scored`,
#'   `mean_novelty`, `median_novelty`. `plot(x)` draws the mean and the
#'   median by year.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument, when the data has
#' no `CR` or `PY`, or when no reference names a source that can be read.
#'
#' @references
#' Lee, Y.-N., Walsh, J. P., & Wang, J. (2015). Creativity in scientific
#' teams: Unpacking novelty and impact. *Research Policy*, 44(3), 684-697.
#' \doi{10.1016/j.respol.2014.10.007}
#'
#' Bornmann, L., Tekles, A., Zhang, H. H., & Ye, F. Y. (2019). Do we measure
#' novelty when we analyze unusual combinations of cited references? A
#' validation study of bibliometric novelty indicators based on F1000Prime
#' data. *Journal of Informetrics*, 13(4), 100979.
#' \doi{10.1016/j.joi.2019.100979}
#'
#' @examples
#' papers <- data.frame(
#'   PY = c(2020, 2020, 2020),
#'   CR = c("Lee A., T1, J A, 1, pp. 1-9, (2001); Kim J., T2, J B, 2, pp. 3-4, (2005); Park S., T3, J C, 3, pp. 5-6, (2008)",
#'          "Lee A., T1, J A, 1, pp. 1-9, (2001); Kim J., T2, J B, 2, pp. 3-4, (2005)",
#'          "Lee A., T1, J A, 1, pp. 1-9, (2001); Cho M., T4, J D, 4, pp. 7-8, (2010)")
#' )
#' novelty_index(papers)
#' @seealso [disruption_index()], [cited_references()]
#' @export
novelty_index <- function(data, method = c("commonness"), percentile = 0.1, id = NULL, sep = ";", span = NULL) {
  method <- match.arg(method)
  if (!(is.numeric(percentile) && length(percentile) == 1L && !is.na(percentile) && percentile >= 0 && percentile <= 1)) {
    .bad_input("`percentile` must be one number from 0 to 1")
  }
  data <- .bb_span(.bb_check(data), span)
  .bb_needs(data, c("CR", "PY"))
  .bb_one_string(sep, "sep")
  ids <- .ct_ids(data, id, "novelty_index")
  year <- .bb_number(data$PY)
  pieces <- .ct_split(data$CR, sep)
  if (nrow(pieces) == 0L) .bad_input("no paper has a reference")
  texts <- unique(pieces$reference)
  source_of <- .rf_source(texts)[match(pieces$reference, texts)]
  unread <- is.na(source_of)
  if (all(unread)) .bad_input("no reference names a source that can be read")
  message(sprintf("novelty_index: %s of %s references name a source that can be read; the others are left out",
                  format(sum(!unread), big.mark = ","), format(length(unread), big.mark = ",")))
  # Each paper with a year, its distinct sources, sorted by paper and source.
  kept <- data.frame(paper = pieces$paper, source = source_of)[!unread & !is.na(year[pieces$paper]), , drop = FALSE]
  kept <- unique(kept)
  kept$code <- match(kept$source, sort(unique(kept$source)))
  kept <- kept[order(kept$paper, kept$code, method = "radix"), , drop = FALSE]
  by_year <- split(seq_len(nrow(kept)), year[kept$paper])
  scored <- do.call(rbind, lapply(by_year, \(rows) .nv_commonness(kept$paper[rows], kept$code[rows], percentile)))
  dated <- which(!is.na(year))
  at <- match(dated, scored$paper)
  sources <- tabulate(kept$paper, nbins = nrow(data))[dated]
  table <- data.frame(paper = ids[dated], year = year[dated], sources = sources,
                      pairs = ifelse(is.na(at), 0L, scored$pairs[at]), commonness = scored$commonness[at],
                      novelty = -log(scored$commonness[at]), stringsAsFactors = FALSE)
  rownames(table) <- NULL
  message(sprintf("novelty_index: %s of %s papers with a year cite two sources or more and have a novelty",
                  format(sum(!is.na(table$novelty)), big.mark = ","), format(nrow(table), big.mark = ",")))
  rows <- split(seq_len(nrow(table)), table$year)
  years <- do.call(rbind, lapply(names(rows), \(one) {
    score <- table$novelty[rows[[one]]]
    score <- score[!is.na(score)]
    data.frame(year = as.numeric(one), papers = length(rows[[one]]), scored = length(score),
               mean_novelty = if (length(score)) mean(score) else NA_real_,
               median_novelty = if (length(score)) stats::median(score) else NA_real_)
  }))
  rownames(years) <- NULL
  .bb_result(table, "novelty", "papers", sprintf("Novelty (commonness, percentile %s)", format(percentile)),
             list(tables = list(years = years)))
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
