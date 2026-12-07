# ---- indicators: trend topics, normalised citations, network measures, life cycle
#
# Four analyses of bibliometrix in the grammar of this package:
#   keyword_timing()          bibliometrix::fieldByYear()
#   citation_normalised()  bibliometrix::normalizeCitationScore()
#   network_measures()      bibliometrix::networkStat(), on a network of bibnets
#   field_lifecycle()            bibliometrix::lifeCycle()
# Every selection bibliometrix makes inside is an argument here, and every
# paper or term left out is counted in a message.

# ---- trend topics -------------------------------------------------------------

# The quantiles `probs` of the years of each group, as stats::quantile() type 7
# computes them, for all groups at once: one row per group (`bins`), one column
# per probability. Every group must have at least one year.
.tt_quantiles <- function(code, year, bins, probs) {
  sorted <- order(code, year, method = "radix")
  year <- year[sorted]
  size <- tabulate(code, nbins = bins)
  start <- cumsum(c(0L, size[-bins]))
  vapply(probs, \(p) {
    h <- (size - 1) * p
    low <- floor(h)
    below <- year[start + low + 1]
    above <- year[start + pmin(low + 1, size - 1) + 1]
    below + (h - low) * (above - below)
  }, numeric(bins))
}

#' Summarise the period of use of keywords and other entries
#'
#' @description
#' The period of use of a keyword is summarised by the quartiles of the
#' publication years of its papers. `keyword_timing()` estimates the quartiles
#' for each keyword and selects the most frequent keywords of each median year,
#' the "trend topics" of `bibliometrix::fieldByYear()`. `author_timing()`,
#' `source_timing()`, `country_timing()`, `institution_timing()` and
#' `type_timing()` do the same for authors, sources, countries, institutions and
#' document types.
#'
#' @section Method:
#' The quartiles are sample quantiles of type 7, rounded to
#' whole years with `round()`, which rounds a half to the even number. A keyword
#' written twice on a paper counts twice in `frequency` and in the quartiles.
#'
#' Keywords are selected in four steps:
#' * the `n_per_year` most frequent keywords of each median year, ties by name;
#' * of these, the keywords with at least `min_freq` appearances;
#' * of these, the keywords with a median year within `median_years`;
#' * of these, the `n` most frequent.
#'
#' @section Interpretation:
#' About half of the appearances of a keyword fall between the first and the third
#' quartile. A keyword used throughout the span has a median year near the middle
#' of the publication years. The median depends on the years of the corpus and on
#' an incomplete last year. [keyword_trends()] tests the trend of each keyword.
#'
#' @section Assumptions:
#' * Entries are read as in [keyword_descriptives()]. For keywords, repeated records
#'   (the same `SR`) count once, and full stops and commas are read as spaces.
#'   `bibliometrix::fieldByYear()` keeps such variants apart, and the frequencies
#'   can differ.
#' * Papers without a year are excluded, with a message.
#' @inheritParams keyword_descriptives
#' @param n Number of keywords returned; a positive integer, `Inf` or `"all"`.
#'   Default 20.
#' @param min_freq Minimum number of appearances; a positive integer. Default 2, as
#'   `min.freq` in bibliometrix.
#' @param n_per_year Maximum number of keywords per median year; a positive integer.
#'   Default 5, as `n.items` in bibliometrix.
#' @param median_years First and last median year of the keywords returned, both
#'   included, such as `c(2015, 2025)`. Default `NULL`, all median years. `span`
#'   selects papers instead.
#' @param column Column analysed in place of the column of the field. Default
#'   `NULL`.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers without
#'   a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an incomplete
#'   year. Default `NULL`.
#' @param remove Entries excluded from the analysis, such as the search terms of the
#'   corpus; a character vector, or a data frame or file with the entries in the
#'   first column. Whole entries are matched, without regard to capitals and
#'   spacing. Default `NULL`.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws each keyword as
#'   a line from the first to the third quartile, with a point at the median, sized
#'   by frequency.
#'
#'   `get_results(x, "trend_topics")`, one row per keyword selected, ordered by
#'   median year, then by decreasing frequency:
#'   * `term`: the keyword or other entry;
#'   * `frequency`: number of appearances;
#'   * `year_q1`, `year_median`, `year_q3`: rounded quartiles of the publication
#'     years;
#'   * `rank`: rank by frequency among all keywords of the same median year.
#'
#'   `get_results(x, "terms")`, one row per keyword with a publication year, has the
#'   same columns and `status`: `"shown"`, or the first criterion not met,
#'   `"beyond_n_per_year"`, `"below_min_freq"`, `"outside_median_years"` or
#'   `"beyond_n"`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; `data` without rows, a year
#'   or the column of the field; no entry with a year; no entry selected.
#' * Message: numbers of entries selected and excluded by each criterion;
#'   appearances on papers without a year; entries excluded by `remove`.
#'
#' @examples
#' # MOOC appears in 2015, 2016 and 2017: quartiles 2015.5, 2016 and 2016.5,
#' # rounded to 2016. CHATBOT appears in 2017, 2021, 2022 and 2023.
#' papers <- data.frame(
#'   keywords = c("MOOC; DASHBOARD", "MOOC", "MOOC; CHATBOT", "CHATBOT; DASHBOARD",
#'                "CHATBOT", "CHATBOT"),
#'   year = c(2015, 2016, 2017, 2021, 2022, 2023)
#' )
#' topics <- keyword_timing(papers)
#' get_results(topics, "trend_topics")
#' frequent <- keyword_timing(papers, min_freq = 3)
#' get_results(frequent, "terms")
#' plot(topics)
#' @seealso [keyword_trends()] for the papers of each year by term; [keyword_descriptives()]
#'   for how the terms are read and counted.
#' @name keyword_timing
#' @usage NULL
.trend_topics <- function(data, what = c("keywords", "keywords_plus", "authors", "sources", "institutions", "countries",
                                        "document_types"),
                         n = 20, min_freq = 2, n_per_year = 5, median_years = NULL, column = NULL, sep = ";",
                         span = NULL, remove = NULL) {
  what <- .bb_arg(what)
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  n <- .bb_n(n)
  .bb_whole(min_freq, "min_freq")
  .bb_whole(n_per_year, "n_per_year")
  .bb_one_string(sep, "sep")
  if (!is.null(median_years) &&
      !(is.numeric(median_years) && length(median_years) == 2L && !anyNA(median_years) &&
        median_years[1L] <= median_years[2L])) {
    .bad_input("`median_years` must be two years, the first and the last, such as c(2015, 2025)")
  }
  .bb_needs(data, "PY")
  counted <- .bb_table(data, what, column, sep, remove, "trend_topics")
  years <- .bb_number(data$PY)[counted$row]
  undated <- is.na(years)
  if (any(undated)) {
    message(sprintf("trend_topics: %s appearances on %s papers without a year are left out",
                    format(sum(undated), big.mark = ","),
                    format(length(unique(counted$row[undated])), big.mark = ",")))
  }
  if (all(undated)) .bad_input("no term has a year")
  code <- counted$code[!undated]
  years <- years[!undated]
  # Terms seen only on papers without a year have no years: they are left out with those papers.
  present <- sort(unique(code))
  code <- match(code, present)
  bins <- length(present)
  quartiles <- round(.tt_quantiles(code, years, bins, c(0.25, 0.5, 0.75)))
  if (bins == 1L) quartiles <- matrix(quartiles, nrow = 1L)
  terms <- data.frame(term = counted$name[present], frequency = tabulate(code, nbins = bins),
                      year_q1 = quartiles[, 1L], year_median = quartiles[, 2L], year_q3 = quartiles[, 3L],
                      stringsAsFactors = FALSE)
  # bibliometrix's order: by median year, then most appearances, then the name in small letters (C order).
  terms <- terms[order(terms$year_median, -terms$frequency, tolower(terms$term), method = "radix"), ]
  terms$rank <- as.integer(stats::ave(terms$frequency, terms$year_median, FUN = seq_along))
  limits <- median_years %||% range(terms$year_median)
  terms$status <- ifelse(terms$rank > n_per_year, "beyond_n_per_year",
                         ifelse(terms$frequency < min_freq, "below_min_freq",
                                ifelse(terms$year_median < limits[1L] | terms$year_median > limits[2L],
                                       "outside_median_years", "shown")))
  rownames(terms) <- NULL
  # Of the terms that pass the three rules, the `n` with most appearances (ties by the name) are returned, in
  # the order of the table: by median year. The earliest `n` would show the first years of the field alone.
  passing <- which(terms$status == "shown")
  beyond <- passing[order(-terms$frequency[passing], tolower(terms$term[passing]), method = "radix")]
  if (length(beyond) > n) terms$status[beyond[-seq_len(n)]] <- "beyond_n"
  left <- table(factor(terms$status, levels = c("beyond_n_per_year", "below_min_freq", "outside_median_years", "beyond_n")))
  message(sprintf(paste("trend_topics: %s of %s terms shown; left out: %s beyond n_per_year = %s in their median year,",
                        "%s below min_freq = %s, %s outside median_years %s to %s, %s beyond n = %s"),
                  format(sum(terms$status == "shown"), big.mark = ","), format(nrow(terms), big.mark = ","),
                  format(left[["beyond_n_per_year"]], big.mark = ","), format(n_per_year),
                  format(left[["below_min_freq"]], big.mark = ","), format(min_freq),
                  format(left[["outside_median_years"]], big.mark = ","), format(limits[1L]), format(limits[2L]),
                  format(left[["beyond_n"]], big.mark = ","), format(n)))
  shown <- terms[terms$status == "shown", setdiff(names(terms), "status"), drop = FALSE]
  if (nrow(shown) == 0L) .bad_input("no term is left to show: lower `min_freq` or widen `median_years`")
  .bb_result(shown, "trend_topics", what,
             sprintf("Trend topics of %s: %s terms, median years %s to %s", .bb_label(what, column),
                     format(nrow(shown), big.mark = ","), format(min(shown$year_median)), format(max(shown$year_median))),
             list(tables = list(terms = terms)), ranking = TRUE)
}

# Each term a line from its first to its third quartile, its median a point as large as its frequency.
.bb_plot_trend_topics <- function(table, about) {
  table$term <- factor(table$term, levels = rev(unique(table$term)))
  ggplot2::ggplot(table, ggplot2::aes(y = .data$term)) +
    ggplot2::geom_segment(ggplot2::aes(x = .data$year_q1, xend = .data$year_q3, yend = .data$term),
                          colour = .bb_palette[1L], linewidth = .bb_lw(0.8), alpha = 0.5) +
    ggplot2::geom_point(ggplot2::aes(x = .data$year_median, size = .data$frequency), colour = .bb_palette[1L]) +
    ggplot2::scale_size_area(max_size = 5, name = "Appearances", breaks = .bb_whole_breaks(3L)) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 40L)) +
    ggplot2::labs(x = "Year (first quartile, median, third quartile)", y = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top", panel.grid.major.y = ggplot2::element_blank())
}

# ---- normalised citations -------------------------------------------------------

#' Normalise citations by publication year within the corpus
#'
#' @description
#' The normalised citation score (NCS) of a paper is its number of citations
#' divided by the mean citations of the papers of the same year in the corpus.
#' `citation_normalised()` estimates the score of each paper, and the mean and
#' total score of authors, sources or countries, as
#' `bibliometrix::normalizeCitationScore()` with `impact.measure = "global"`.
#'
#' The reference set is the corpus. The mean normalised citation score (MNCS) uses all papers of the same field and year in a citation
#' database, and the two scores are not comparable.
#'
#' @section Estimator:
#' For paper \eqn{i} of year \eqn{y} with \eqn{c_i} citations,
#' \deqn{\mathrm{NCS}_i = \frac{c_i}{\bar{c}_y},}{NCS_i = c_i / mean_y,}
#' where \eqn{\bar{c}_y}{mean_y} is the mean citations of the papers of year \eqn{y}
#' in the corpus. For the set \eqn{U} of papers of an author, source or country,
#' \deqn{\mathrm{MNCS}_U = \frac{1}{|U|} \sum_{i \in U} \mathrm{NCS}_i, \qquad
#' \mathrm{TNCS}_U = \sum_{i \in U} w_i\, \mathrm{NCS}_i,}{
#' MNCS_U = mean of NCS_i over U, TNCS_U = sum of w_i NCS_i over U,}
#' where \eqn{w_i} is the credit for paper \eqn{i} under `counting`. The mean is
#' unaffected by `counting`.
#'
#' @section Interpretation:
#' A score of 1 equals the mean of the year, and a score of 2 twice the mean. The
#' mean score of the papers of each year is 1. Mean scores of few papers are
#' imprecise; `papers` gives the number, and `min_papers` sets a minimum. The total
#' increases with the number of papers. In an incomplete or recent year the mean
#' is small, and few citations give a high score.
#'
#' @section Assumptions:
#' * Each row of `data` is one paper; repeated records are not merged.
#' * Papers without a year or a citation count are excluded. A year without cited
#'   papers has no scores.
#' * Authors, sources and countries are names as recorded. Authors are matched by
#'   the complete name, whereas bibliometrix also matches longer names that contain the
#'   name. Commas in the names of sources are ignored.
#' * A paper counts once for each author and each country. Papers without an
#'   author, source or country remain in the mean of their year.
#' @inheritParams keyword_descriptives
#' @param by Unit of the scores: `"papers"` (default), `"authors"`, `"sources"` or
#'   `"countries"`.
#' @param n Number of rows returned, the highest scores first; a positive integer,
#'   `Inf` or `"all"`. Default 20.
#' @param min_papers Minimum number of papers of an author, source or country; a
#'   positive integer. Default 1.
#' @param counting Credit of an author for a paper with \eqn{m} authors:
#'   * `"flae_normalized"` (default): first-last-author-emphasis, with 1 for the first author, 1/2 for the last and \eqn{1/m} for each
#'     other author. The credits are divided by their sum, in contrast to the
#'     published method;
#'   * `"full"`: 1 for each author;
#'   * `"fractional"`: \eqn{1/m} for each author;
#'   * `"harmonic_parabolic"`, `"first"`, `"last"`, `"harmonic"`,
#'     `"position_weighted"`: see [author_positions()].
#'
#'   Sources and countries are always counted in full.
#' @param order_by Order of the authors, sources or countries: `"total"` (default),
#'   by `total_ncs_within_data`, or `"mean"`, by `mean_ncs_within_data`, as in
#'   bibliometrix. Ties are resolved by number of papers, then by name.
#' @param position_weights Weights of the author positions for `counting =
#'   "position_weighted"`, the first author first, such as `c(0.5, 0.3, 0.2)`. The
#'   weights are rescaled to a sum of 1 on each paper, and the last weight applies
#'   to all later positions. Default `NULL`.
#' @param citations Column of citation counts. Default `"TC"`, which also finds the
#'   column `cited_by_count`. A column of local citations gives local scores.
#' @param column Column analysed in place of the column of authors, sources or
#'   countries. Default `NULL`.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers without
#'   a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an incomplete
#'   year. Default `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
#'   type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with two tables, or four for authors. `plot()`
#'   draws the scores of the papers or the totals; with `order_by = "mean"`, the
#'   means, with a dashed line at 1.
#'
#'   `get_results(x, "normalized_citations")`, for papers, one row per paper:
#'   * `paper`, `year`, `citations`;
#'   * `year_mean_citations`: mean citations of the papers of the same year;
#'   * `ncs_within_data`: normalised citation score; `NA` in a year without cited
#'     papers.
#'
#'   For authors, sources and countries, one row per name:
#'   * `name`, `papers`, `citations`, `mean_citations`;
#'   * `mean_ncs_within_data`: mean score;
#'   * `credit`, `credited_citations`: sums of the credits, and of the citations
#'     multiplied by the credits;
#'   * `total_ncs_within_data`: total score;
#'   * `first_author`, `last_author`, for authors: numbers of papers as first author,
#'     and as last of two or more authors;
#'   * `ncs_full`, `ncs_fractional` and the column of `counting`, such as
#'     `ncs_flae_normalized`, for authors: total score under each method.
#'
#'   `get_results(x, "years")`, one row per year: `year`, `papers` and
#'   `mean_citations`.
#'
#'   `get_results(x, "credit")` and `get_results(x, "credited_citations")`, for
#'   authors, one row per author: `name`, and the papers or citations under
#'   `counting`, `full` and `fractional`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; `counting` other than
#'   `"full"`, or `position_weights`, for papers, sources or countries; no label
#'   (`SR`, or `id` in a bibliography), year, citations or column of the field in
#'   `data`; no paper with a year and citations; no name with `min_papers` papers.
#' * Message: numbers of papers without a year, citations or a name; years without
#'   cited papers; names excluded by `min_papers`.
#'
#' @examples
#' # The papers of 2020 have 20 citations on average and those of 2021 have
#' # 8, so 30 citations in 2020 and 12 in 2021 are both 1.5 times the mean.
#' papers <- data.frame(
#'   SR = c("KIM J, 2020, J A", "LEE A, 2020, J B", "KIM J, 2021, J A", "CHO M, 2021, J B"),
#'   AU = c("KIM J;LEE A", "LEE A", "KIM J", "CHO M"),
#'   SO = c("J A", "J B", "J A", "J B"),
#'   PY = c(2020, 2020, 2021, 2021),
#'   TC = c(30, 10, 4, 12)
#' )
#' citation_normalised(papers)
#' by_author <- citation_normalised(papers, by = "authors")
#' get_results(by_author, "normalized_citations")
#' get_results(by_author, "credit")
#' @seealso [citation_percentiles()] for percentiles within reference sets;
#'   [citation_ranking()] and [author_hindex()] for citation counts; [author_positions()] for
#'   the ways of sharing a paper.
#' @export
citation_normalised <- function(data, by = c("papers", "authors", "sources", "countries"), n = 20, min_papers = 1,
                                 counting = c("flae_normalized", "full", "fractional", "harmonic_parabolic", "first",
                                              "last", "harmonic", "position_weighted"),
                                 order_by = c("total", "mean"), position_weights = NULL,
                                 citations = "TC", column = NULL,
                                 sep = ";", span = NULL) {
  by <- .bb_arg(by)
  counting_given <- !missing(counting)
  counting <- .ay_counting(counting, eval(formals(citation_normalised)$counting))
  if (!is.null(position_weights)) {
    if (!(is.numeric(position_weights) && length(position_weights) >= 1L && !anyNA(position_weights) &&
          all(position_weights > 0))) .bad_input("`position_weights` must be positive numbers, the first author's first")
    if (by != "authors") .bad_input("`position_weights` share a paper among its authors: they are for the authors")
  }
  order_by <- .bb_arg(order_by)
  # A source or a country has no byline to share by: its papers are counted whole.
  if (by != "authors") {
    if (counting_given && counting != "full") .bad_input("`counting` shares a paper among its authors: it is for the authors")
    counting <- "full"
  }
  if (counting == "position_weighted" && is.null(position_weights)) {
    .bad_input("`counting = \"position_weighted\"` needs `position_weights`, such as c(0.5, 0.3, 0.2)")
  }
  data <- .bb_span(.bb_check(data), span)
  n <- .bb_n(n)
  .bb_whole(min_papers, "min_papers")
  .bb_one_string(citations, "citations")
  # `cited_by_count` names the tag TC in data that has the tags alone.
  if (!citations %in% names(data)) citations <- .bb_tag_names(citations)
  .bb_one_string(sep, "sep")
  .bb_needs(data, c("SR", "PY", citations))
  cited_by <- .bb_number(data[[citations]])
  years <- .bb_number(data$PY)
  usable <- !is.na(years) & !is.na(cited_by)
  if (!any(usable)) .bad_input(sprintf("no paper has both a year and `%s`", citations))
  if (any(is.na(years))) message(sprintf("citation_normalised: %d papers without a year are left out", sum(is.na(years))))
  if (any(!is.na(years) & is.na(cited_by))) {
    message(sprintf("citation_normalised: %d papers without `%s` are left out", sum(!is.na(years) & is.na(cited_by)),
                    citations))
  }
  # The reference of each paper: the mean citations of the papers of its year in the data.
  year_list <- sort(unique(years[usable]))
  slot <- match(years, year_list)
  per_year <- tabulate(slot[usable], nbins = length(year_list))
  year_mean <- .bb_sum_by(cited_by[usable], slot[usable], length(year_list)) / per_year
  uncited <- year_mean <= 0
  if (any(uncited)) {
    message(sprintf("citation_normalised: no paper of %s is cited: their %d papers have no ratio",
                    paste(year_list[uncited], collapse = ", "), sum(per_year[uncited])))
  }
  reference <- ifelse(usable, year_mean[slot], NA_real_)
  ratio <- ifelse(usable & reference > 0, cited_by / reference, NA_real_)
  years_table <- data.frame(year = year_list, papers = per_year, mean_citations = year_mean)
  title_of <- \(entries) sprintf("Citations over the mean of the year in the data, by %s: %s of %s", by,
                                 format(min(n, entries), big.mark = ","), format(entries, big.mark = ","))
  if (by == "papers") {
    table <- data.frame(paper = as.character(data$SR), year = years, citations = cited_by,
                        year_mean_citations = reference, ncs_within_data = ratio, stringsAsFactors = FALSE)
    table <- table[usable, , drop = FALSE]
    table <- table[order(-table$ncs_within_data, table$paper, method = "radix", na.last = TRUE), ]
    return(.bb_result(.bb_head(table, n), "normalized_citations", by, title_of(nrow(table)),
                      list(tables = list(years = years_table)), ranking = TRUE))
  }
  # One row per entry of a paper, the entry once per paper.
  held <- if (by == "countries") {
    field <- column %||% "AU_CO"
    .bb_needs(data, field)
    # An author with institutions in two countries has them written "A | B": each is a country of the paper.
    parts <- lapply(strsplit(as.character(data[[field]]), sep, fixed = TRUE), \(written) {
      trimws(unlist(strsplit(written, "|", fixed = TRUE), use.names = FALSE))
    })
    data.frame(row = rep.int(seq_along(parts), lengths(parts)), term = unlist(parts, use.names = FALSE))
  } else {
    tokens <- .bb_tokens(data, by, column, sep)
    entries <- data.frame(row = tokens$row, term = tokens$term)
    if (by == "authors") {
      # An author written twice on a byline is one author of the paper: the credit is shared among the authors,
      # not among the entries, so that the credits of a paper still add to one.
      entries <- entries[!duplicated(paste(entries$row, entries$term, sep = "\r")), , drop = FALSE]
      # The credit of each author for the paper, by the place on the byline, among all its authors.
      size <- tabulate(entries$row, nbins = nrow(data))[entries$row]
      place <- sequence(tabulate(entries$row, nbins = nrow(data))[unique(entries$row)])
      entries$place <- place
      entries$size <- size
      entries$credit <- .ay_credit(data.frame(paper = entries$row, position = place, size = size), counting,
                                   position_weights %||% 1)
    }
    entries
  }
  if (is.null(held$credit)) held$credit <- 1
  held <- held[!is.na(held$term) & nzchar(held$term) & usable[held$row], , drop = FALSE]
  # An entry once per paper, told by two numbers: quicker than comparing the rows of a table.
  entry <- match(held$term, unique(held$term))
  held <- held[!duplicated(held$row * (length(entry) + 1) + entry), , drop = FALSE]
  without <- sum(usable) - length(unique(held$row))
  if (without > 0L) {
    message(sprintf("citation_normalised: %d papers without an entry of %s are left out of the %s (they stay in the means of their years)",
                    without, by, by))
  }
  if (nrow(held) == 0L) .bad_input(sprintf("no paper with a year and citations has an entry of %s", by))
  names_list <- sort(unique(held$term), method = "radix")
  code <- match(held$term, names_list)
  bins <- length(names_list)
  papers <- tabulate(code, nbins = bins)
  scored <- !is.na(ratio[held$row])
  table <- data.frame(name = names_list, papers = papers,
                      citations = .bb_sum_by(cited_by[held$row], code, bins),
                      mean_citations = .bb_sum_by(cited_by[held$row], code, bins) / papers,
                      mean_ncs_within_data = .bb_sum_by(ratio[held$row][scored], code[scored], bins) /
                        tabulate(code[scored], nbins = bins),
                      # Impact adds up: the sums over the papers, each paper counted for the credit the entry has in it.
                      credit = .bb_sum_by(held$credit, code, bins),
                      credited_citations = .bb_sum_by(held$credit * cited_by[held$row], code, bins),
                      total_ncs_within_data = .bb_sum_by((held$credit * ratio[held$row])[scored], code[scored], bins),
                      stringsAsFactors = FALSE)
  table$mean_ncs_within_data[is.nan(table$mean_ncs_within_data)] <- NA_real_
  by_counting <- NULL
  if (by == "authors") {
    # No way of sharing a paper is the right one: the papers, the citations and the score of each author are
    # given under every one of them, side by side.
    table$first_author <- .bb_sum_by(as.numeric(held$place == 1L), code, bins)
    table$last_author <- .bb_sum_by(as.numeric(held$size > 1L & held$place == held$size), code, bins)
    # Beside the counting asked for, the two every reader knows: the whole paper to each author, and equal shares.
    ways <- unique(c(counting, "full", "fractional"))
    shares <- lapply(stats::setNames(nm = ways), \(way) {
      .ay_credit(data.frame(paper = held$row, position = held$place, size = held$size), way, position_weights %||% 1)
    })
    summed <- \(values) as.data.frame(lapply(shares, \(share) .bb_sum_by((share * values)[!is.na(values)], code[!is.na(values)], bins)))
    scores <- summed(ratio[held$row])
    table[paste0("ncs_", ways)] <- scores
    by_counting <- list(credit = cbind(name = names_list, summed(rep(1, nrow(held))), stringsAsFactors = FALSE),
                        credited_citations = cbind(name = names_list, summed(cited_by[held$row]), stringsAsFactors = FALSE))
  }
  few <- table$papers < min_papers
  if (any(few)) {
    message(sprintf("citation_normalised: %s of %s %s with fewer than %s papers are left out (min_papers)",
                    format(sum(few), big.mark = ","), format(bins, big.mark = ","), by, format(min_papers)))
    table <- table[!few, , drop = FALSE]
  }
  if (nrow(table) == 0L) .bad_input("no entry has `min_papers` papers")
  first_key <- if (order_by == "total") table$total_ncs_within_data else table$mean_ncs_within_data
  table <- table[order(-first_key, -table$papers, table$name, method = "radix", na.last = TRUE), ]
  shown <- .bb_head(table, n)
  # The further tables follow the authors shown, in their order.
  by_counting <- lapply(by_counting, \(one) {
    kept <- one[match(shown$name, one$name), , drop = FALSE]
    rownames(kept) <- NULL
    kept
  })
  .bb_result(shown, "normalized_citations", by, title_of(nrow(table)),
             list(tables = c(list(years = years_table), by_counting), order_by = order_by), ranking = TRUE)
}

# Dots on a line from 1, the mean of the year: above 1, more cited than an average paper of its year in the data.
.bb_plot_normalized_citations <- function(table, about) {
  shown <- table
  shown$label <- if ("paper" %in% names(shown)) shown$paper else shown$name
  total <- identical(about$order_by, "total") && "total_ncs_within_data" %in% names(shown)
  shown$value <- if ("ncs_within_data" %in% names(shown)) shown$ncs_within_data else if (total) {
    shown$total_ncs_within_data
  } else {
    shown$mean_ncs_within_data
  }
  shown <- shown[!is.na(shown$value), , drop = FALSE]
  if (nrow(shown) == 0L) .bad_input("this result has no ratio to plot")
  # Every entry of the result is drawn, in columns as a figure of bars sets them.
  shown <- .bb_bars_cut(shown)
  layout <- .bb_bar_layout(nrow(shown))
  dense <- layout$columns > 1L
  shown$column <- layout$column
  shown$key <- factor(seq_len(nrow(shown)), levels = rev(seq_len(nrow(shown))))
  dots <- ggplot2::ggplot(shown, ggplot2::aes(x = .data$value, y = .data$key)) +
    ggplot2::geom_vline(xintercept = if (total) 0 else 1, linetype = "dashed", colour = .bb_palette[8L],
                        linewidth = .bb_lw(0.5)) +
    ggplot2::geom_segment(ggplot2::aes(x = if (total) 0 else 1, xend = .data$value, yend = .data$key), colour = .bb_palette[1L],
                          linewidth = .bb_lw(0.6)) +
    ggplot2::geom_point(colour = .bb_palette[1L], size = .bb_lw(2)) +
    ggplot2::scale_y_discrete(labels = stats::setNames(.bb_short(shown$label, if (dense) 30L else 45L), shown$key)) +
    ggplot2::labs(x = if (total) "Citations over the mean of the same year in the data, added over the papers" else {
      "Citations over the mean of the same year in the data (dashed: 1)"
    }, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                   axis.text.y = ggplot2::element_text(size = ggplot2::rel((if (dense) 0.8 else 1) * layout$scale)))
  if (dense) dots <- dots + ggplot2::facet_wrap(ggplot2::vars(.data$column), nrow = 1L, scales = "free_y")
  dots
}

# ---- network measures ---------------------------------------------------------------

# A function that puts the random state of the session back as it is now.
.nm_restore_seed <- function() {
  had <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  saved <- if (had) get(".Random.seed", envir = globalenv(), inherits = FALSE)
  \() {
    if (had) {
      assign(".Random.seed", saved, envir = globalenv())
    } else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
      rm(".Random.seed", envir = globalenv())
    }
  }
}

.nm_stochastic <- c("louvain", "leiden", "infomap", "label_propagation")

# The communities of one graph by one algorithm; `weights` NULL uses none (NA in igraph's terms).
.nm_cluster <- function(graph, algorithm, weights) {
  w <- weights %||% NA
  switch(algorithm,
         walktrap = igraph::cluster_walktrap(graph, weights = w),
         louvain = igraph::cluster_louvain(graph, weights = w),
         # Leiden optimises modularity here, as the other algorithms do: its default (CPM at resolution 1) cuts every node apart.
         leiden = igraph::cluster_leiden(graph, objective_function = "modularity", weights = w),
         fast_greedy = igraph::cluster_fast_greedy(graph, weights = w),
         infomap = igraph::cluster_infomap(graph, e.weights = w),
         label_propagation = igraph::cluster_label_prop(graph, weights = w),
         leading_eigen = igraph::cluster_leading_eigen(graph, weights = w),
         edge_betweenness = igraph::cluster_edge_betweenness(graph, weights = w))
}

# The partition of the best of `starts` runs (highest modularity), and how alike the runs are:
# the mean adjusted Rand index of each run with the best. A deterministic algorithm runs once.
.nm_partition <- function(graph, algorithm, weights, starts, seed) {
  if (!algorithm %in% .nm_stochastic) {
    found <- .nm_cluster(graph, algorithm, weights)
    return(list(membership = as.integer(igraph::membership(found)), runs = 1L, distinct = 1L, agreement = NA_real_))
  }
  runs <- lapply(.tm_seeds(seed, starts), \(s) {
    set.seed(s)
    as.integer(igraph::membership(.nm_cluster(graph, algorithm, weights)))
  })
  quality <- vapply(runs, \(m) igraph::modularity(graph, m, weights = weights), numeric(1))
  best <- runs[[which.max(quality)]]
  agreement <- vapply(runs, \(m) igraph::compare(best, m, method = "adjusted.rand"), numeric(1))
  list(membership = best, runs = starts,
       distinct = length(unique(vapply(runs, \(m) paste(match(m, unique(m)), collapse = ","), character(1)))),
       agreement = mean(agreement))
}

#' Measure the structure, centrality and communities of a network
#'
#' @description
#' `network_measures()` estimates the structure of a bibliometric network, the
#' centrality of the nodes, the communities and the degree distribution. The
#' network is built from the papers with [network_of()] or given as `data`. The
#' measures are those of `bibliometrix::networkStat()`, computed with igraph.
#' [networks()] measures the networks of a corpus with cograph.
#'
#' @section Measures:
#' The network is undirected, with \eqn{n} nodes. Links of a node to itself are
#' removed, and repeated links are merged, with the sum of their weights.
#'
#' **Network**
#' * Density: proportion of the possible links present.
#' * Transitivity: proportion of connected triples of nodes that form a triangle.
#' * Diameter and mean path length: longest and mean shortest path between
#'   connected nodes.
#' * Centralisation of degree, closeness, betweenness and
#'   eigenvector centrality: from 0 (equal centrality) to 1 (maximum
#'   concentration on one node). The links are unweighted. The maximum of the
#'   degree centralisation is \eqn{(n - 1)(n - 2)}; bibliometrix uses
#'   \eqn{n(n - 1)}, which gives smaller values by the factor \eqn{(n - 2)/n}.
#'
#' **Nodes**
#' * Degree centrality: degree divided by \eqn{n - 1}.
#' * Closeness: inverse of the mean distance to the nodes that can be reached.
#' * Betweenness: proportion of the shortest paths between other nodes that pass
#'   through the node.
#' * Eigenvector centrality, and hub and authority scores: scaled
#'   to a maximum of 1. Hub and authority scores are equal in an undirected network.
#' * PageRank: damping factor 0.85.
#'
#' **Communities** are estimated with the algorithm `communities`. Algorithms with
#' a random component (`"louvain"`, `"leiden"`, `"infomap"`,
#' `"label_propagation"`) are run `starts` times, and the partition with the
#' highest modularity is retained. Agreement between the runs is the mean adjusted
#' Rand index with the retained partition; 1 indicates
#' identical partitions.
#'
#' @section Weights:
#' With `weighted = FALSE` all links are equal, as in
#' `bibliometrix::networkStat()` for an adjacency matrix. With `weighted = TRUE`,
#' eigenvector centrality, PageRank, hub and authority scores and communities use
#' the weight as the strength of a link. Closeness, betweenness, diameter and path
#' length use 1/weight as the length of a link, so that a strong link is a short
#' distance. Degree, density and transitivity are unweighted in both cases, and
#' `strength` is always the sum of the weights.
#'
#' @section Assumptions:
#' * In a network of several components, closeness refers to the component of the
#'   node, and the mean path length to connected pairs of nodes. The closeness
#'   centralisation is `NA`.
#' * Eigenvector, hub and authority scores are 0, or close to 0, outside the leading
#'   component.
#'
#' @inheritParams network_of
#' @param data A bibliography or a bibliometrix data frame, one row per paper; or a
#'   network from [network_of()] or bibnets, with the columns `from`, `to` and
#'   `weight`.
#' @param weighted Whether the measures use the weights of the links: `TRUE`, for
#'   positive and finite weights, or `FALSE` (default).
#' @param communities Algorithm for the communities: `"walktrap"` (default), `"louvain"`, `"leiden"` (with modularity as the objective),
#'   `"fast_greedy"`, `"infomap"`, `"label_propagation"`, `"leading_eigen"`,
#'   `"edge_betweenness"`, or `"none"`.
#' @param starts Number of runs of an algorithm with a random component; a positive
#'   integer. Default 10.
#' @param seed Seed of the first run and of the eigenvector, hub and authority
#'   scores; a non-negative integer. Later runs use `seed + 1`, `seed + 2`, ...
#'   Default 1. The random state of the session is unchanged.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers without
#'   a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an incomplete
#'   year. Default `NULL`.
#' @param ... Further arguments of the bibnets function, as in [network_of()]; unused
#'   when `data` is a network.
#'
#' @return A `scientometrics_result` with four tables. `plot()` draws the cumulative
#'   degree distribution on logarithmic axes.
#'
#'   `get_results(x, "network_measures")`, one row per measure, with the columns
#'   `measure` and `value`:
#'   * `nodes`, `links`, `density`, `transitivity`, `diameter`, `mean_path_length`;
#'   * `components`, `largest_component`: number of components, and number of nodes
#'     in the largest;
#'   * `degree_centralization`, `closeness_centralization`,
#'     `betweenness_centralization`, `eigenvector_centralization`;
#'   * `communities`, `modularity`: `NA` with `communities = "none"`;
#'   * `community_runs`, `community_partitions`, `community_agreement`: number of
#'     runs, number of distinct partitions and agreement, for algorithms with a
#'     random component.
#'
#'   `get_results(x, "nodes")`, one row per node, in decreasing order of degree, then
#'   of strength:
#'   * `node`, `community`;
#'   * `degree`, `strength`: number of links, and sum of the weights;
#'   * `degree_centrality`, `closeness`, `betweenness`, `eigenvector`, `pagerank`,
#'     `hub`, `authority`.
#'
#'   `get_results(x, "communities")`, one row per community, largest first; absent
#'   with `communities = "none"`:
#'   * `community`, `nodes`;
#'   * `links_within`, `links_out`: numbers of links within the community and to
#'     other communities;
#'   * `top_nodes`: first three nodes in the order of the table `nodes`.
#'
#'   `get_results(x, "degree_distribution")`, one row per degree:
#'   * `degree`, `nodes`, `proportion`;
#'   * `cumulative`: proportion of nodes with this degree or a higher degree.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of the field in
#'   `data`; a network without links; `weighted = TRUE` with a weight that is not
#'   positive and finite; `n`, `column`, `span` or `remove` with a network as `data`.
#' * Error `scientometrics_missing_package`: igraph or bibnets not installed.
#' * Message: links of a node to itself removed; repeated links merged; several
#'   components.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M",
#'          "KIM J;LEE A", "LEE A;PARK S"),
#'   PY = 2019:2023
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
#'   measured <- network_measures(papers, network = "authors")
#'   print(measured)
#'   nodes <- get_results(measured, "nodes")
#'   print(nodes)
#'   get_results(measured, "communities")
#' }
#' @seealso [networks()] for networks built and measured with
#'   cograph; [network_of()] for the network; [plot_network()] to draw it.
#' @export
network_measures <- function(data,
                             network = c("authors", "keywords", "keywords_plus", "countries", "institutions", "sources",
                                      "references"),
                             counting = "full", similarity = "none", threshold = 0, min_occur = 1L, n = NULL,
                             weighted = FALSE, communities = c("walktrap", "louvain", "leiden", "fast_greedy", "infomap",
                                                               "label_propagation", "leading_eigen", "edge_betweenness",
                                                               "none"),
                             starts = 10, seed = 1, column = NULL, sep = ";", span = NULL, remove = NULL, ...) {
  earlier <- .earlier_arguments(list(...), c(top_n = "n"), if (!missing(n)) "n", others = TRUE)
  if ("n" %in% names(earlier$now)) n <- earlier$now$n
  network <- .bb_arg(network)
  communities <- .bb_arg(communities)
  if (!(isTRUE(weighted) || isFALSE(weighted))) .bad_input("`weighted` must be TRUE or FALSE")
  .bb_whole(starts, "starts")
  if (!is.finite(starts)) .bad_input("`starts` must be a finite number of runs")
  .bb_whole(seed, "seed", least = 0)
  .bb_needs_package("igraph", "network_measures()")
  .bb_needs_package("bibnets", "network_measures()")
  edges <- if (inherits(data, "bibnets_network")) {
    # A network already built holds no papers: what chooses among the papers cannot be applied to it.
    unused <- c(n = !is.null(n), column = !is.null(column), span = !is.null(span), remove = !is.null(remove))
    if (any(unused)) {
      .bad_input(sprintf("%s %s for papers; `data` is a network already built: give %s to network_of(), which builds it",
                         paste(sprintf("`%s`", names(unused)[unused]), collapse = ", "),
                         if (sum(unused) == 1L) "is" else "are", if (sum(unused) == 1L) "it" else "them"))
    }
    data
  } else {
    do.call(network_of, c(list(data, network, counting = counting, similarity = similarity, threshold = threshold,
                               min_occur = min_occur, n = n, column = column, sep = sep, span = span, remove = remove),
                          earlier$rest))
  }
  edges <- as.data.frame(edges)
  if (!all(c("from", "to", "weight") %in% names(edges))) {
    .bad_input("`data` must be papers or a network with the columns from, to and weight")
  }
  found <- .nm_measure(edges, weighted, communities, starts, seed, "network_measures")
  .bb_result(found$network, "network_measures", network,
             sprintf("Network of %s: %s nodes, %s links, %s%s", if (inherits(data, "bibnets_network")) "the given edges" else network,
                     format(found$nodes_n, big.mark = ","), format(found$links_n, big.mark = ","),
                     if (weighted) "weighted" else "unweighted",
                     if (is.na(found$communities_n)) "" else sprintf(", %d communities (%s)", found$communities_n, communities)),
             list(tables = list(nodes = found$nodes, communities = found$communities, degree_distribution = found$degree)))
}

# The measures of one network given as links (from, to, weight): of the whole, of each node, of its communities, and
# its degree distribution. `caller` names the verb in the messages. `directed`: the links go from `from` to `to`
# (a citation); the communities are then found on the same links read without a direction.
.nm_measure <- function(edges, weighted, communities, starts, seed, caller, directed = FALSE) {
  loops <- edges$from == edges$to
  if (any(loops)) {
    message(sprintf("%s: %d links of a node to itself are left out", caller, sum(loops)))
    edges <- edges[!loops, , drop = FALSE]
  }
  if (nrow(edges) == 0L) .bad_input("the network has no link")
  if (weighted && !(is.numeric(edges$weight) && all(is.finite(edges$weight)) && all(edges$weight > 0))) {
    .bad_input("`weighted = TRUE` needs a positive, finite weight on every link")
  }
  graph <- bibnets::to_igraph(structure(edges, class = c("bibnets_network", "data.frame")), directed = directed)
  if (igraph::any_multiple(graph)) {
    message(sprintf("%s: %d repeated links between the same two nodes are merged, their weights added", caller,
                    sum(igraph::which_multiple(graph))))
    graph <- igraph::simplify(graph, remove.multiple = TRUE, remove.loops = TRUE,
                              edge.attr.comb = list(weight = "sum", count = "sum", "ignore"))
  }
  # The eigenvector, hub and authority scores start ARPACK from a random vector, and some communities from a
  # random order: all of it runs from `seed`, and the random state of the session is put back afterwards.
  restore_seed <- .nm_restore_seed()
  on.exit(restore_seed(), add = TRUE, after = FALSE)
  set.seed(seed)
  strength_w <- igraph::E(graph)$weight
  # As strengths (eigenvector, PageRank, hubs, communities) the weights; as lengths (paths) their inverse.
  tie <- if (weighted) strength_w
  length_w <- if (weighted) 1 / strength_w
  nodes_n <- igraph::vcount(graph)
  degree <- igraph::degree(graph, mode = "all")
  # Communities are groups of nodes tied to each other, whoever cites whom: found on the links without a direction.
  flat <- if (directed) {
    igraph::simplify(bibnets::to_igraph(structure(edges, class = c("bibnets_network", "data.frame")), directed = FALSE),
                     edge.attr.comb = list(weight = "sum", "ignore"))
  } else graph
  flat_tie <- if (weighted) igraph::E(flat)$weight
  partition <- if (communities == "none") NULL else .nm_partition(flat, communities, flat_tie, starts, seed)
  # The community of each node, in the order of the nodes of `graph`.
  member <- if (!is.null(partition)) partition$membership[match(igraph::V(graph)$name, igraph::V(flat)$name)]
  hits <- igraph::hits_scores(graph, weights = tie %||% NA)
  node_table <- data.frame(
    node = igraph::V(graph)$name,
    community = if (is.null(partition)) NA_integer_ else member,
    degree = as.integer(degree),
    strength = igraph::strength(graph, weights = strength_w),
    degree_centrality = if (nodes_n > 1L) degree / (nodes_n - 1) else NA_real_,
    closeness = igraph::closeness(graph, mode = "all", weights = length_w %||% NA, normalized = TRUE),
    betweenness = igraph::betweenness(graph, directed = directed, weights = length_w %||% NA, normalized = TRUE),
    # With a direction and no cycle (a paper cites only earlier papers) the eigenvector centrality is not defined.
    eigenvector = if (directed) NA_real_ else igraph::eigen_centrality(graph, weights = tie %||% NA)$vector,
    pagerank = igraph::page_rank(graph, algo = "prpack", directed = directed, damping = 0.85, weights = tie %||% NA)$vector,
    hub = hits$hub, authority = hits$authority,
    row.names = NULL, stringsAsFactors = FALSE)
  # With a direction, a node has links that arrive (it is cited) and links that leave (it cites).
  if (directed) {
    node_table$links_in <- as.integer(igraph::degree(graph, mode = "in"))
    node_table$links_out <- as.integer(igraph::degree(graph, mode = "out"))
  }
  if (!is.null(partition)) {
    # Communities numbered by size, largest first; communities of one size keep the algorithm's own order.
    sizes <- tabulate(partition$membership)
    renumber <- order(-sizes, seq_along(sizes))
    node_table$community <- match(member, renumber)
  }
  node_table <- node_table[order(-node_table$degree, -node_table$strength, node_table$node, method = "radix"), ]
  rownames(node_table) <- NULL
  parts <- igraph::components(graph)
  ends <- igraph::ends(graph, igraph::E(graph), names = TRUE)
  community_table <- if (!is.null(partition)) {
    member <- stats::setNames(node_table$community, node_table$node)
    a <- member[ends[, 1L]]
    b <- member[ends[, 2L]]
    k <- max(node_table$community)
    within <- tabulate(a[a == b], nbins = k)
    out <- tabulate(c(a[a != b], b[a != b]), nbins = k)
    data.frame(community = seq_len(k), nodes = tabulate(node_table$community, nbins = k), links_within = within,
               links_out = out,
               top_nodes = vapply(seq_len(k), \(cm) paste(utils::head(node_table$node[node_table$community == cm], 3L),
                                                          collapse = "; "), character(1)),
               stringsAsFactors = FALSE)
  }
  degree_table <- as.data.frame(table(degree = degree), stringsAsFactors = FALSE)
  degree_table$degree <- as.integer(degree_table$degree)
  names(degree_table)[2L] <- "nodes"
  degree_table$proportion <- degree_table$nodes / nodes_n
  degree_table$cumulative <- rev(cumsum(rev(degree_table$proportion)))
  measures <- c(nodes = nodes_n, links = igraph::ecount(graph), density = igraph::edge_density(graph, loops = FALSE),
                transitivity = igraph::transitivity(graph, type = "global"),
                diameter = igraph::diameter(graph, directed = directed, weights = length_w %||% NA),
                mean_path_length = igraph::mean_distance(graph, weights = length_w %||% NA, directed = directed),
                components = parts$no, largest_component = max(parts$csize),
                # Freeman's maximum for a network without links of a node to itself, (n - 1)(n - 2): igraph's default
                # (and bibliometrix's) allows them, and divides by n (n - 1).
                degree_centralization = igraph::centr_degree(graph, mode = "all", loops = FALSE,
                                                             normalized = TRUE)$centralization,
                # Over several components closeness is taken within each, and its centralisation passes 1: none is given.
                closeness_centralization = if (parts$no > 1L) NA_real_ else
                  igraph::centr_clo(graph, mode = "all", normalized = TRUE)$centralization,
                betweenness_centralization = igraph::centr_betw(graph, directed = directed, normalized = TRUE)$centralization,
                eigenvector_centralization = if (directed) NA_real_ else
                  igraph::centr_eigen(graph, directed = FALSE, normalized = TRUE)$centralization,
                communities = if (is.null(partition)) NA_real_ else max(node_table$community),
                modularity = if (is.null(partition)) NA_real_ else igraph::modularity(flat, partition$membership,
                                                                                      weights = flat_tie))
  if (!is.null(partition) && communities %in% .nm_stochastic) {
    measures <- c(measures, community_runs = partition$runs, community_partitions = partition$distinct,
                  community_agreement = partition$agreement)
  }
  if (parts$no > 1L) {
    message(sprintf("%s: the network has %d components; closeness is computed within each, and its centralisation is NA",
                    caller, parts$no))
  }
  list(network = data.frame(measure = names(measures), value = unname(measures), stringsAsFactors = FALSE),
       nodes = node_table, communities = community_table, degree = degree_table, nodes_n = nodes_n,
       links_n = igraph::ecount(graph), communities_n = if (is.null(partition)) NA_integer_ else max(node_table$community),
       graph = graph)
}

# The cumulative degree distribution on logarithmic axes: the share of nodes with at least each degree.
.bb_plot_network_measures <- function(table, about) {
  shown <- about$tables$degree_distribution
  shown <- shown[shown$degree > 0L, , drop = FALSE]
  if (nrow(shown) == 0L) .bad_input("no node has a link: there is no degree distribution to plot")
  ggplot2::ggplot(shown, ggplot2::aes(x = .data$degree, y = .data$cumulative)) +
    ggplot2::geom_line(colour = .bb_palette[1L], linewidth = .bb_lw(0.6)) +
    ggplot2::geom_point(colour = .bb_palette[1L], size = .bb_lw(1.8)) +
    ggplot2::scale_x_log10() +
    ggplot2::scale_y_log10(labels = \(v) paste0(100 * v, "%")) +
    ggplot2::labs(x = "Degree (links of a node)", y = "Nodes with this degree or more") +
    .bb_theme()
}

# ---- life cycle ------------------------------------------------------------------

# The papers of a year under the logistic life cycle: the derivative of the
# cumulative curve K / (1 + exp(-(log(81) / delta) (t - peak))).
.lc_annual <- function(t, saturation, peak, duration) {
  rate <- log(81) / duration
  e <- exp(pmax(pmin(-rate * (t - peak), 700), -700))
  saturation * rate * e / (1 + e)^2
}
.lc_cumulative <- function(t, saturation, peak, duration) {
  saturation / (1 + exp(pmax(pmin(-(log(81) / duration) * (t - peak), 700), -700)))
}

#' Fit a logistic life cycle to the annual number of papers
#'
#' @description
#' The life cycle of a research field is a logistic curve of cumulative output,
#' with accelerating growth, a peak of annual output and saturation. `field_lifecycle()` estimates the total number of papers at
#' saturation, the year of peak output and the duration of growth, with confidence
#' intervals. The model is that of `bibliometrix::lifeCycle()`.
#'
#' @section Estimator:
#' The cumulative number of papers in year \eqn{t} is
#' \deqn{N(t) = \frac{K}{1 + \exp(-(\ln 81 / \Delta t)(t - t_m))},}{N(t) = K / (1 +
#' exp(-(log(81) / delta_t) (t - t_m))),}
#' where \eqn{K} is the number of papers at saturation, \eqn{t_m} the year of peak
#' output, in which half of \eqn{K} is reached, and \eqn{\Delta t}{delta_t} the
#' number of years between 10% and 90% of \eqn{K}. The derivative \eqn{N'(t)} is
#' fitted to the annual number of papers by least squares, with 0 for years without
#' papers. The following quantities are derived:
#' * peak annual output, \eqn{K \ln 81 / (4 \Delta t)}{K log(81) / (4 delta_t)};
#' * years of 10% and 90% of \eqn{K}, \eqn{t_m \mp \Delta t / 2}{t_m - delta_t / 2
#'   and t_m + delta_t / 2};
#' * year of 99% of \eqn{K}, \eqn{t_m + \Delta t \ln 99 / \ln 81}{t_m + delta_t
#'   log(99) / log(81)}.
#'
#' The model is fitted with [stats::nls()], from starting values refined with
#' [stats::optim()]. The parameters are unbounded, whereas bibliometrix restricts
#' \eqn{K} to between 1.01 and 10 times the number of papers observed.
#'
#' @section Inference:
#' Confidence intervals are Wald intervals, with the t distribution on the number of
#' years minus 3 degrees of freedom. The intervals of \eqn{K} and \eqn{\Delta
#' t}{delta_t} are computed on the log scale and are positive. The derived
#' quantities have no interval.
#'
#' @section Interpretation:
#' With a peak outside the observed years (`peak_in_data = 0`), \eqn{K} and
#' \eqn{t_m} are extrapolations. A wide interval or a fit without convergence
#' indicates that the data do not determine the parameters. A forecast has at least
#' the uncertainty of \eqn{K}.
#'
#' @section Assumptions:
#' * The field follows a single logistic cycle.
#' * The annual numbers are independent and have equal variance around the curve.
#' * All years are complete. An incomplete last year affects the estimates, mainly
#'   \eqn{K}; `drop_last`, `span` and `drop` exclude such years.
#' * At least four years are required, from the first to the last.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix data
#'   frame, one row per paper, with a year.
#' @param year Column of publication years. Default `"PY"`, which also finds the
#'   column `year`. Papers without a year are excluded, with a message.
#' @param drop_last Whether to exclude the last year from the fit: `TRUE` or `FALSE`
#'   (default).
#' @param forecast Number of years after the last year for which the fitted curve is
#'   computed; a non-negative integer. Default 0.
#' @param conf_level Confidence level of the intervals, between 0 and 1. Default
#'   0.95.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers without
#'   a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an incomplete
#'   year. Default `NULL`. An excluded year is absent from the fit; a year without
#'   papers enters with 0.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
#'   type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with three tables. `plot()` draws the annual
#'   number of papers as points and the fitted curve as a line, dashed for a
#'   forecast.
#'
#'   `get_results(x, "life_cycle")`, one row per parameter:
#'   * `parameter`: `K`, `peak_year` (\eqn{t_m}), `delta_t`, `peak_papers`,
#'     `year_10_percent`, `year_90_percent` and `year_99_percent`;
#'   * `estimate`, `std_error`, `conf_low`, `conf_high`: estimate, standard error and
#'     confidence interval. The last three are `NA` for the derived quantities, and
#'     for all parameters without convergence.
#'
#'   `get_results(x, "fit")`, one row per measure, with the columns `measure` and
#'   `value`:
#'   * `converged`: 1 or 0; `iterations`: number of iterations of `nls()`;
#'   * `years`: number of years fitted;
#'   * `peak_in_data`: 1 with the peak within the observed years, otherwise 0;
#'   * `r_squared`: proportion of the variance explained; `NA` when all years have the
#'     same number of papers;
#'   * `rmse`, `aic`, `bic`: root mean squared error and information criteria, with
#'     three parameters, as in bibliometrix.
#'
#'   `get_results(x, "fitted")`, one row per year:
#'   * `year`;
#'   * `papers`, `cumulative`: observed annual and cumulative number of papers; `NA`
#'     for forecast years;
#'   * `fitted`, `fitted_cumulative`: values of the curves \eqn{N'(t)} and
#'     \eqn{N(t)}.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; `data` without rows or
#'   without a year; fewer than four years.
#' * Warning `scientometrics_no_converge`: no convergence of `nls()`; the estimates
#'   are those of `optim()`, without intervals.
#' * Message: papers without a year; a fitted peak outside the observed years.
#'
#' @examples
#' # A field that grows, peaks in 2013 and declines: 277 papers in 16 years.
#' per_year <- c(1, 2, 4, 7, 12, 19, 27, 34, 38, 37, 32, 25, 17, 11, 7, 4)
#' papers <- data.frame(year = rep(2005:2020, times = per_year))
#' cycle <- field_lifecycle(papers)
#' cycle
#' get_results(cycle, "fit")
#' plot(cycle)
#' @seealso [field_growth()] for the growth of the papers per year; [keyword_trends()].
#' @export
field_lifecycle <- function(data, year = "PY", drop_last = FALSE, forecast = 0, conf_level = 0.95, span = NULL,
                            drop = NULL) {
  data <- .bb_span(.bb_check(data), span, year)
  .bb_one_string(year, "year")
  .bb_needs(data, year)
  if (!(isTRUE(drop_last) || isFALSE(drop_last))) .bad_input("`drop_last` must be TRUE or FALSE")
  .bb_whole(forecast, "forecast", least = 0)
  if (!is.finite(forecast)) .bad_input("`forecast` must be a finite number of years")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  if (!is.null(drop)) data <- .bb_drop(data, drop, year)
  # The curve is fitted to whole years: a fractional or infinite year is refused.
  years <- .bb_years(data[[year]], .bb_tidy_names(year))
  if (anyNA(years)) message(sprintf("field_lifecycle: %d papers without a year are left out", sum(is.na(years))))
  years <- years[!is.na(years)]
  if (length(years) == 0L) .bad_input(sprintf("`%s` holds no year", year))
  # A year without papers is an observation of 0; a dropped year is no observation.
  period <- setdiff(seq(min(years), max(years) - if (drop_last) 1 else 0), drop)
  if (length(period) < 4L) .bad_input("the life cycle needs at least four years: it has three parameters")
  papers <- tabulate(match(years, period), nbins = length(period))
  t <- period - min(period) + 1
  cumulative <- cumsum(papers)
  # bibliometrix's starting values.
  above <- t[papers > max(papers) * 0.1]
  start <- c(saturation = max(cumulative) * 2.5, peak = t[which.max(papers)],
             duration = max(1, if (length(above) > 1L) (max(above) - min(above)) / 2 else length(t) / 3))
  loss <- \(p) {
    fitted <- .lc_annual(t, exp(p[1L]), p[2L], exp(p[3L]))
    if (any(!is.finite(fitted))) return(1e10)
    sum((papers - fitted)^2)
  }
  searched <- stats::optim(c(log(start[["saturation"]]), start[["peak"]], log(start[["duration"]])), loss,
                           method = "Nelder-Mead", control = list(maxit = 10000L, reltol = 1e-12))
  first <- c(saturation = exp(searched$par[1L]), peak = searched$par[2L], duration = exp(searched$par[3L]))
  frame <- data.frame(t = t, papers = papers)
  # nls() stops with an error when it cannot converge: that failure is the answer "did not converge", and is reported.
  model <- tryCatch(stats::nls(papers ~ .lc_annual(t, saturation, peak, duration), data = frame, start = as.list(first),
                               control = stats::nls.control(maxiter = 200L, scaleOffset = 1)),
                    error = \(e) e)
  converged <- !inherits(model, "error") && isTRUE(model$convInfo$isConv)
  if (!converged) {
    reason <- if (inherits(model, "error")) conditionMessage(model) else model$convInfo$stopMessage
    warning(warningCondition(sprintf("the life-cycle fit did not converge (%s): the estimates are those of optim() and have no interval",
                                     reason), class = "scientometrics_no_converge", call = NULL))
  }
  estimate <- if (converged) stats::coef(model) else first
  se <- if (converged) summary(model)$coefficients[, 2L] else c(saturation = NA, peak = NA, duration = NA)
  df_resid <- length(t) - 3L
  reach <- stats::qt(1 - (1 - conf_level) / 2, df = df_resid) * se
  base <- min(period) - 1
  k <- estimate[["saturation"]]
  peak <- estimate[["peak"]]
  delta <- estimate[["duration"]]
  table <- data.frame(
    parameter = c("K", "peak_year", "delta_t", "peak_papers", "year_10_percent", "year_90_percent", "year_99_percent"),
    estimate = c(k, base + peak, delta, k * log(81) / (4 * delta), base + peak - delta / 2, base + peak + delta / 2,
                 base + peak + log(99) * delta / log(81)),
    std_error = c(unname(se), NA, NA, NA, NA),
    # K and delta_t are positive: their intervals are taken on the log scale (delta method), so they stay positive.
    conf_low = c(k * exp(-reach[[1L]] / k), base + peak - reach[[2L]], delta * exp(-reach[[3L]] / delta), NA, NA, NA, NA),
    conf_high = c(k * exp(reach[[1L]] / k), base + peak + reach[[2L]], delta * exp(reach[[3L]] / delta), NA, NA, NA, NA),
    stringsAsFactors = FALSE)
  after <- base + peak > max(period)
  before <- base + peak < min(period)
  if (after || before) {
    message(sprintf("field_lifecycle: the fitted peak (%.1f) is %s year of the data (%d): K and the peak are extrapolations",
                    base + peak, if (after) "after the last" else "before the first",
                    if (after) max(period) else min(period)))
  }
  fitted <- .lc_annual(t, k, peak, delta)
  residual <- papers - fitted
  sse <- sum(residual^2)
  n_years <- length(t)
  # The same papers every year leave nothing for R squared to explain: it is NA, not -Inf.
  spread <- sum((papers - mean(papers))^2)
  fit <- data.frame(measure = c("converged", "iterations", "years", "peak_in_data", "r_squared", "rmse", "aic", "bic"),
                    value = c(as.numeric(converged), if (converged) model$convInfo$finIter else NA_real_, n_years,
                              as.numeric(!after && !before),
                              if (spread > 0) 1 - sse / spread else NA_real_, sqrt(sse / n_years),
                              n_years * log(sse / n_years) + 2 * 3, n_years * log(sse / n_years) + 3 * log(n_years)),
                    stringsAsFactors = FALSE)
  ahead <- seq_len(forecast)
  t_all <- c(t, max(t) + ahead)
  curve <- data.frame(year = c(period, max(period) + ahead), papers = c(papers, rep(NA_integer_, forecast)),
                      cumulative = c(cumulative, rep(NA_integer_, forecast)),
                      fitted = .lc_annual(t_all, k, peak, delta), fitted_cumulative = .lc_cumulative(t_all, k, peak, delta))
  .bb_result(table, "life_cycle", "documents",
             sprintf("Life cycle %d to %d: K = %.0f papers, peak in %.1f%s", min(period), max(period), k, base + peak,
                     if (converged) "" else " (the fit did not converge)"),
             list(tables = list(fit = fit, fitted = curve)))
}

# Papers per year as points, the fitted curve as a line; a forecast in a dashed line.
.bb_plot_life_cycle <- function(table, about) {
  curve <- about$tables$fitted
  curve$part <- ifelse(is.na(curve$papers), "Forecast", "Fitted")
  ggplot2::ggplot(curve, ggplot2::aes(x = .data$year)) +
    ggplot2::geom_line(ggplot2::aes(y = .data$fitted, linetype = .data$part), colour = .bb_palette[4L],
                       linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(data = curve[!is.na(curve$papers), , drop = FALSE], ggplot2::aes(y = .data$papers),
                        colour = .bb_palette[1L], size = .bb_lw(1.8)) +
    ggplot2::scale_linetype_manual(values = c(Fitted = "solid", Forecast = "dashed")) +
    .bb_year_axis(n = 5L) +
    ggplot2::scale_y_continuous(limits = c(0, NA), labels = \(v) format(v, big.mark = ",")) +
    ggplot2::labs(x = NULL, y = "Papers (points: observed; line: logistic fit)") +
    .bb_theme() +
    (if (any(curve$part == "Forecast")) .bb_legend_top() else ggplot2::theme())
}
