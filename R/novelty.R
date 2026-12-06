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

#' Measure how unusual the combinations of sources a paper cites are
#'
#' @description
#' `paper_novelty()` scores each paper of a corpus by how unusual the
#' combinations of sources (journals, mostly) in its reference list are,
#' against all the combinations made by the papers of the same year. A high
#' novelty means the paper combines sources that the year's papers rarely
#' combine; a low (or negative) one that it combines sources that are
#' combined often. A table by year gives the mean and median novelty of
#' each year.
#'
#' @details
#' The measure is commonness novelty (Lee, Walsh & Wang, 2015). For the
#' papers of year \eqn{t} (the year is the universe: pairs of other years do
#' not count), let \eqn{N_{ij}} be the number of pairs of sources \eqn{i}
#' and \eqn{j}, \eqn{N_i} the number of pairs that hold source \eqn{i} and
#' \eqn{N} the number of all pairs. The commonness of a pair is
#' \deqn{C_{ij} = \frac{N_{ij} N}{N_i N_j},}{C_ij = N_ij N / (N_i N_j),}
#' observed over the number Lee et al. call expected,
#' \eqn{(N_i / N)(N_j / N) N}. A paper's `commonness` is the `percentile`
#' (default the 10th, as Lee et al.) of the commonness of its pairs
#' (`stats::quantile()` type 7, which interpolates between two pairs: the
#' value need not be that of any pair), and its `novelty` is \eqn{-\ln} of
#' it (natural log, sign changed: higher is more novel).
#'
#' What a pair is depends on `pairs`:
#' * `"sources"` (default): each pair of distinct sources a paper cites,
#'   once, however many of its references cite the two sources. A pair of a
#'   source with itself does not count, so a paper citing fewer than two
#'   sources has no novelty.
#' * `"references"`: each pair of the paper's references, as Lee et al.
#'   (2015) do: two sources cited by \eqn{r_i} and \eqn{r_j} references make
#'   \eqn{r_i r_j} pairs, and a source cited by \eqn{r_i \ge 2} references
#'   makes \eqn{r_i (r_i - 1) / 2} pairs with itself (which count once in
#'   \eqn{N_i}). A paper's percentile is taken over all its reference pairs.
#'
#' The source of each reference is read from its text and known by its key,
#' exactly as [reference_ranking()] with `field = "source"` reads and joins
#' sources: letters and digits in capitals, `&` read as `and`, a leading
#' `The` left out (`The Journal A` and `Journal A.` are one source), a
#' source read with no letter (`123`) no source, and a reference with no
#' volume and no pages given the source before its year only when another
#' reference names that source with its numbers. A reference whose source
#' cannot be read (most books, reports) is left out, and the count is given
#' in a message. A reference repeated in one paper counts once, however its
#' capitals, spaces and typographic quotes and dashes are written (the work
#' key of [reference_ranking()]); two spellings that differ otherwise are two
#' references.
#'
#' A commonness of 1 is a pair seen as often as the product of its
#' marginals says, the published formula; it is not the expectation of a
#' random pairing. Pairing the \eqn{2N} ends of the year's pairs at random,
#' two distinct sources with \eqn{d_i} and \eqn{d_j} ends meet
#' \eqn{d_i d_j / (2N - 1)} times. With `pairs = "sources"` (no pair of a
#' source with itself, so \eqn{d_i = N_i}) a random pairing gives
#' commonness \eqn{N / (2N - 1)}, near 1/2, and novelty near \eqn{\ln 2},
#' an offset that depends on \eqn{N} only. With `pairs = "references"` a
#' pair of a source with itself counts once in \eqn{N_i} but holds two
#' ends, so the random-pairing value is
#' \eqn{N/(2N - 1) \cdot (d_i / N_i)(d_j / N_j)}, which differs from pair to
#' pair and can exceed 1: neither the half nor a common offset holds there.
#' Compare values within a year, and across years with that in mind.
#'
#' Two departures from Lee et al. hold for both: the pairs are those of the
#' corpus, not of a whole database (a field export sees the combinations its
#' own papers make, and a combination common elsewhere can look rare inside
#' it; Bradley et al., 2020, show how much the background changes such
#' measures), and every source counts (Lee et al. checked their results
#' without the 25% least cited journals).
#'
#' A pair of two sources that occur only in that one pair in the whole year
#' (\eqn{N_{ij} = N_i = N_j = 1}, with `pairs = "sources"`) has commonness
#' \eqn{N}, so a paper made of such pairs gets a novelty near \eqn{-\ln N}
#' (about -10 for 20,000 pairs). A source cited by one paper only is not
#' enough: a paper citing three sources no other paper cites makes three
#' pairs, each source in two of them (\eqn{N_i = 2}), and their commonness
#' is \eqn{N / 4}. Sources read badly from reference texts (book titles,
#' variant spellings) make such pairs. The median of a year
#' (`median_novelty`) is the safer summary.
#'
#' Uzzi et al. (2013) score the same pairs against a randomised citation
#' network (a z-score per pair), and Wang, Veugelers and Stephan (2017)
#' score the first combinations of journals; `method` is the place for
#' such measures, none built yet. Bornmann et al. (2019) compare these
#' indicators with peer assessments.
#'
#' @inheritParams citation_disruption
#' @param method The novelty measure: `"commonness"` (Lee, Walsh & Wang,
#'   2015), the one method so far and the default.
#' @param percentile Which percentile of a paper's commonness values is its
#'   score: one number from 0 to 1. Default 0.1 (Lee et al.); 0 is the
#'   rarest pair, 0.5 the median pair.
#' @param pairs What a pair is: `"sources"` (default), each pair of distinct
#'   sources of a paper once, or `"references"`, each pair of references, as
#'   Lee et al. (2015). See Details.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @param cited The references of the papers, for papers read without them:
#'   the table of [reference_read()] (or [reference_extract()]) read with
#'   `id`, matched to `data` by `id` (see [reference_read()]). The
#'   references of a paper without a year are not in the table. Default
#'   `NULL`: the references are in `data`.
#' @return A `scientometrics_result` with two tables, each read with
#'   [get_results()]:
#'
#'   * `get_results(x, "novelty")` (the main table): one row per paper with
#'     a year, in the order of the data. `paper` (its identifier, see `id`),
#'     `year`, `sources` (distinct sources its references name that can be
#'     read), `pairs` (the pairs its percentile is taken over, pairs of
#'     sources or of references; 0 when it has none), `commonness` (the
#'     `percentile` of the commonness of its pairs; `NA` without pairs) and
#'     `novelty` (`-log(commonness)`; `NA` without pairs).
#'   * `get_results(x, "years")`: one row per year with papers. `year`,
#'     `papers` (papers of that year in the data), `scored` (of these, papers
#'     with a novelty), `mean_novelty` and `median_novelty` (over the scored
#'     papers; `NA` when none is scored).
#'
#'   `plot(x)` draws the mean and the median novelty by year.
#'
#'   Raises `scientometrics_too_large` (also a `scientometrics_bad_input`)
#'   when the pairs of sources of one year would not fit the free memory.
#'   Raises `scientometrics_bad_input` for a bad argument (`method`,
#'   `pairs`, `percentile`, `id`, `sep`, `span`); when the data has no
#'   `references` or no `year` column; when a year is not a whole number
#'   (infinite or fractional); when no paper has a reference; when no
#'   reference names a source that can be read; or when no paper with a year
#'   has one.
#'
#' @section Known limits:
#' A journal article written without volume or pages is given its source only
#' when another reference of the data names that source with its numbers, and
#' only when written as title, source and year: `Smith J., A title, Journal
#' of Learning Analytics, (2025)` alone, or with a comma in its title, makes
#' no pair. The splitting of reference lists has the limits listed in
#' [reference_ranking()] ("Known limits"): `Committee. Guidance. 2001;2003:12
#' World health report (2003)` is read as one reference, with one source.
#'
#' @references
#' Bornmann, L., Tekles, A., Zhang, H. H., & Ye, F. Y. (2019). Do we measure
#' novelty when we analyze unusual combinations of cited references? A
#' validation study of bibliometric novelty indicators based on F1000Prime
#' data. *Journal of Informetrics*, 13(4), 100979.
#' \doi{10.1016/j.joi.2019.100979}
#'
#' Bradley, J. R., Devarakonda, S., Davey, A., Korobskiy, D., Liu, S.,
#' Lakhdar-Hamina, D., Warnow, T., & Chacko, G. (2020). Co-citations in
#' context: Disciplinary heterogeneity is relevant. *Quantitative Science
#' Studies*, 1(1), 264-276. \doi{10.1162/qss_a_00007}
#'
#' Lee, Y.-N., Walsh, J. P., & Wang, J. (2015). Creativity in scientific
#' teams: Unpacking novelty and impact. *Research Policy*, 44(3), 684-697.
#' \doi{10.1016/j.respol.2014.10.007}
#'
#' Uzzi, B., Mukherjee, S., Stringer, M., & Jones, B. (2013). Atypical
#' combinations and scientific impact. *Science*, 342(6157), 468-472.
#' \doi{10.1126/science.1240474}
#'
#' Wang, J., Veugelers, R., & Stephan, P. (2017). Bias against novelty in
#' science: A cautionary tale for users of bibliometric indicators.
#' *Research Policy*, 46(8), 1416-1436. \doi{10.1016/j.respol.2017.06.006}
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
#' @seealso [citation_disruption()] for whether later papers cite a paper in
#'   place of its references; [reference_ranking()] for the sources cited.
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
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
  message(sprintf("novelty_index: %s of %s references name a source that can be read; the others are left out",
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
  message(sprintf("novelty_index: %s of %s papers with a year have pairs and a novelty",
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
