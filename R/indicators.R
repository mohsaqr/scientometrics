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

#' Find the years in which each term of a field is used
#'
#' @description
#' `keyword_timing()` gives, for each term of a field (author keywords by
#' default), how often it appears and the quartiles of the years of the
#' papers it appears in. It then shows, for each median year, the most
#' frequent terms whose use is centred on that year. It answers which
#' topics belong to which period of a field. A second table keeps every
#' term with the reason it is shown or not.
#'
#' @details
#' This is the "trend topics" analysis of `bibliometrix::fieldByYear()`, with the selection it makes inside
#' (`min.freq`, `n.items`, `timespan`) as arguments. A term is counted once
#' for each time it is written: a paper that gives a keyword twice counts
#' twice in `frequency` and gives its year twice to the quartiles, as
#' `bibliometrix::fieldByYear()` counts (it reads the field with
#' `cocMatrix(binary = FALSE)`). The quartiles are those of
#' `stats::quantile()` (type 7; Hyndman & Fan, 1996) over those years,
#' rounded to whole years with `round()` as bibliometrix rounds them, so a
#' median of 2019.5 is 2020 and one of 2020.5 is 2020 (R rounds a half to
#' the even number).
#'
#' The selection, in bibliometrix's order: the terms are grouped by their
#' median year; in each year the `n_per_year` terms with most appearances
#' are kept (ties by name); of those, the terms with fewer than `min_freq`
#' appearances are left out, and so are the terms whose median year is
#' outside `median_years`.
#'
#' The terms are read as [keyword_descriptives()] reads the field, which is not quite
#' how `fieldByYear()` reads it: here repeated records (the same `SR`) are
#' counted once and full stops, commas and runs of white space are made one
#' space, so `SELF-REGULATED  LEARNING` and `SELF-REGULATED LEARNING` are
#' one term. bibliometrix keeps them apart, cuts a term at its third comma,
#' and stops with an error on a data frame with repeated `SR`. Papers
#' without a year are left out here, with a message; bibliometrix counts
#' their terms in the frequency but not in the years.
#'
#' The median year says when a term was used most, within the years of the
#' data: in an export that ends in an incomplete year every median is pulled
#' a little earlier, and a term used throughout has a median in the middle.
#' [keyword_trends()] gives the papers of each year for the most frequent terms.
#'
#' @inheritParams keyword_descriptives
#' @param min_freq The fewest appearances a term is shown with: one whole
#'   number, 1 or more. Default 2, as bibliometrix (`min.freq`).
#' @param n How many terms to return: a whole number of 1 or more, or `Inf` or
#'   `"all"` for every one. Default 20. Of the terms that pass `min_freq`,
#'   `n_per_year` and `median_years`, the `n` with most appearances are kept
#'   (ties by the name), in the order of the table, by median year; the table
#'   `terms` marks the others `beyond_n`.
#' @param n_per_year How many terms are shown for each median year, those
#'   with most appearances: one whole number, 1 or more. Default 5, as
#'   bibliometrix (`n.items`).
#' @param median_years Two years, the first and the last: only the terms
#'   whose median year is between them (both included) are shown. Default
#'   `NULL`: the range of the median years of all terms, as bibliometrix
#'   (`timespan`). `span` is different: it chooses the papers that are read.
#'
#' @return A `scientometrics_result` with two tables, each read with
#'   [get_results()]:
#'
#'   * `get_results(x, "trend_topics")` (the main table): one row per term
#'     shown, earliest median year first, then most appearances, then name.
#'     `term`, `frequency` (appearances), `year_q1`, `year_median`, `year_q3`
#'     (the quartiles of the years of its appearances, rounded) and `rank`
#'     (its place by `frequency` among all the terms of its median year).
#'   * `get_results(x, "terms")`: one row per term of the field with a year,
#'     in the same order and with the same columns, and `status`: `"shown"`,
#'     `"beyond_n_per_year"`, `"below_min_freq"` or `"outside_median_years"`
#'     (the first reason that applies, in that order).
#'
#'   `plot(x)` draws each term shown as a line from its first to its third
#'   quartile, with a point at the median as large as its frequency.
#'
#'   Raises `scientometrics_bad_input` for a bad `data`, `min_freq`,
#'   `n_per_year`, `median_years`, `sep` or `column`; when the data has no
#'   year column or no column for the field; when no term has a year; and
#'   when no term is left to show.
#'
#' @references
#' Hyndman, R. J., & Fan, Y. (1996). Sample quantiles in statistical
#' packages. *The American Statistician*, 50(4), 361-365.
#' \doi{10.1080/00031305.1996.10473566}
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

#' Divide each paper's citations by the mean of the papers of its year in the data
#'
#' @description
#' `citation_normalised()` divides the citations of each paper by the mean
#' citations of the papers of the same year in the data, and sums the ratio
#' up for each author, source or country. It answers which papers, authors,
#' sources or countries are cited more than the papers of their years in
#' this corpus. It is `bibliometrix::normalizeCitationScore()` with
#' `impact.measure = "global"` (its `NGCS` and `MNGCS`).
#'
#' This is a normalisation WITHIN THE DATA. The reference set is the papers
#' of the same year in the export at hand, not the papers of the same field,
#' year and document type in a citation database: it is not the field
#' normalised MNCS of Waltman et al. (2011) or of the CWTS Leiden Ranking,
#' and the two must not be compared. The columns say so in their names
#' (`ncs_within_data`, `mean_ncs_within_data`).
#'
#' @details
#' For a paper `i` of year `y`, `ncs_within_data = citations_i / m_y`, where
#' `m_y` is the mean citations of the papers of year `y` in the data
#' (Waltman et al., 2011, define the same ratio against a field). A value of
#' 2 is twice the citations of an average paper of the same year in this
#' data, and the mean ratio of every year with a cited paper is 1. The ratio
#' of an author, source or country is the mean over its papers
#' (`mean_ncs_within_data`); with few papers it says little, which is why
#' `papers` stands beside it and `min_papers` is an argument. Impact also
#' adds up: `total_ncs_within_data` is the sum of the ratios of an entry's
#' papers, each paper counted for the credit the entry has in it
#' (`counting`).
#'
#' Read as bibliometrix reads: every row of
#' `data` is a paper (repeated records are not merged), the citations are
#' `TC` (or `cited_by_count`), and a year whose papers are all uncited has
#' no ratio. Differences from bibliometrix, on purpose: papers without a
#' year or without a citation count are left out, with a message
#' (bibliometrix compares the papers without a year with each other); an
#' author's papers are those that list the author's name exactly
#' (bibliometrix finds them with `regexpr()`, so `LI J` also takes the
#' papers of `LI JX`); a source is read as [keyword_descriptives()] reads it, commas
#' deleted. A paper without an entry (no source, no country) is left out of
#' the entries, with a message, and stays in the mean of its year
#' (bibliometrix makes a group of the papers without a source). Countries
#' are not in bibliometrix: a paper belongs to each country of `AU_CO` once.
#'
#' Local citations (bibliometrix's `MNLCS`) are not computed here: give a
#' column of local citations as `citations` to normalise those instead.
#'
#' @inheritParams keyword_descriptives
#' @param by What the ratios are given for: `"papers"` (default),
#'   `"authors"`, `"sources"` or `"countries"`.
#' @param n How many rows to return, in the order of `order_by` (for papers,
#'   the highest ratio first): a whole number of 1 or more, or `Inf` or `"all"`
#'   for every one. Default 20.
#' @param min_papers The fewest papers an author, source or country is shown
#'   with: one whole number, 1 or more. Default 1: all. Not used for
#'   `"papers"`.
#' @param counting For authors: the credit an author takes for a paper when
#'   the citations are added up. `"flae_normalized"` (default): the
#'   first-last-author-emphasis of Tscharntke et al. (2007), the first
#'   author 1, the last author one half and each author between them `1/n`,
#'   divided by their sum so that a paper is given away once (the division
#'   is an adaptation, not the published scoring). `"full"`: the whole paper
#'   to each author. `"fractional"`: `1/n` each. The others are those of
#'   [author_positions()]: `"harmonic_parabolic"`, `"first"`, `"last"`,
#'   `"harmonic"` and `"position_weighted"`. The means are not touched by
#'   it. For sources and countries a paper is always counted whole, and any
#'   other `counting` is refused.
#' @param order_by `"total"` (default): the entries with the largest
#'   `total_ncs_within_data` first; impact adds up, and a mean puts the
#'   author of a few papers above the author of the same papers and many
#'   more. `"mean"`: by `mean_ncs_within_data`, as bibliometrix orders. Ties
#'   go to the entry with more papers, then by name.
#' @param position_weights For `counting = "position_weighted"`, and needed
#'   by it: weights of your own for the places on the byline, the first
#'   author's first, such as `c(0.5, 0.3, 0.2)`. On each paper they are made
#'   to add to 1; the last weight serves every later place. Default `NULL`.
#' @param citations The column of citations to normalise. Default `"TC"`
#'   (`cited_by_count` in a bibliography).
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`, each table read with [get_results()]:
#'
#'   * `get_results(x, "normalized_citations")` (the main table). For
#'     `"papers"`, one row per paper with a year and citations, highest ratio
#'     first: `paper` (`SR`), `year`, `citations`, `year_mean_citations` (the
#'     mean of the papers of its year in the data) and `ncs_within_data`. For
#'     the other fields, one row per entry: `name`, `papers`, `citations`
#'     (their sum), `mean_citations`, `mean_ncs_within_data`, and the sums
#'     that `counting` shares: `credit` (the papers, each for the part the
#'     entry has in it), `credited_citations` and `total_ncs_within_data`.
#'     With `counting = "full"` the credit is the papers and the credited
#'     citations are the citations. For authors there are also
#'     `first_author` and `last_author` (the papers the author is first on,
#'     and last on among those with two authors or more), and the total
#'     under the counting asked for beside the two every reader knows:
#'     `ncs_<counting>`, `ncs_full` and `ncs_fractional`.
#'   * `get_results(x, "years")`: one row per year, `year`, `papers` and
#'     `mean_citations` (the reference of each paper of that year).
#'   * For authors only, `get_results(x, "credit")` and
#'     `get_results(x, "credited_citations")`: one row per author shown, in
#'     the same order, with `name` and the papers or the citations of the
#'     author under the counting asked for, `full` and `fractional`. No way of
#'     sharing a paper is the right one, which is why they stand beside each
#'     other.
#'
#'   `plot(x)` draws the rows of the result: the totals, or with
#'   `order_by = "mean"` the means against a dashed line at 1, the mean of
#'   the year.
#'
#'   Raises `scientometrics_bad_input` for a bad `data`, `n`, `min_papers`,
#'   `counting`, `position_weights`, `citations` or `sep`; when `SR`, the
#'   year, the citations or the field's column is absent; when no paper has
#'   both a year and citations; and when no entry has `min_papers` papers. A
#'   `by` or `order_by` outside the choices is refused with
#'   `scientometrics_bad_input`.
#'
#' @references
#' Tscharntke, T., Hochberg, M. E., Rand, T. A., Resh, V. H., & Krauss, J.
#' (2007). Author sequence and credit for contributions in multiauthored
#' publications. *PLoS Biology*, 5(1), e18.
#' \doi{10.1371/journal.pbio.0050018}
#'
#' Waltman, L., van Eck, N. J., van Leeuwen, T. N., Visser, M. S., & van
#' Raan, A. F. J. (2011). Towards a new crown indicator: Some theoretical
#' considerations. *Journal of Informetrics*, 5(1), 37-47.
#' \doi{10.1016/j.joi.2010.08.001}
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

#' Measure a network, its nodes and its communities with igraph
#'
#' @description
#' `network_measures()` builds a network of authors, keywords, countries,
#' institutions, sources or references from the papers (or takes one given),
#' and measures it. It gives the summary statistics of the whole network
#' (size, density, transitivity, diameter, mean path length,
#' centralisation), the centralities of each node (degree, closeness,
#' betweenness, eigenvector, PageRank, hub, authority), its communities and
#' its degree distribution. It is `bibliometrix::networkStat(stat = "all",
#' type = "all")` on a network built by bibnets and computed with igraph.
#'
#' @details
#' The network is a `bibnets_network` given as `data`, or the one
#' [network_of()] builds from the papers with the bibnets arguments given
#' here (`counting`, `similarity`, `threshold`, `min_occur`, `n`, and
#' further ones in `...`), under bibnets' names and meanings. It is turned
#' into an undirected igraph graph by `bibnets::to_igraph()`; links of a node
#' to itself are left out, with a message, and repeated links between the
#' same two nodes are merged, their weights added, with a message.
#'
#' `weighted = FALSE` (default) reads every link as one link whatever its
#' weight, as `networkStat()` reads the adjacency matrix of
#' `bibliometrix::biblioNetwork()`.
#' `weighted = TRUE` uses the weights: degree becomes strength in
#' `strength`, eigenvector, PageRank (Brin & Page, 1998), hub, authority
#' (Kleinberg, 1999) and the communities use the weight as strength of the
#' tie, and closeness, betweenness, the diameter and the path lengths use
#' `1 / weight` as the length of a link, so a strong tie is a short one.
#' bibliometrix, given an igraph graph with weights, uses them as lengths in
#' closeness and betweenness (a strong tie is then a long one) and ignores
#' them in the diameter and the hubs; that mix is not reproduced. The
#' `strength` column always holds the sum of the weights.
#'
#' The centralisations are those of igraph's `centr_*()` functions, which
#' read every link as one in both modes (Freeman, 1978). The degree
#' centralisation is divided by Freeman's maximum for a network without
#' links of a node to itself, `(n - 1)(n - 2)`; bibliometrix keeps igraph's
#' default, which allows such links and divides by `n (n - 1)`, so its value
#' is this one times `(n - 2) / n`. Degree centrality is the degree over
#' `nodes - 1`; closeness and betweenness are normalised as igraph
#' normalises them; eigenvector, hub and authority are scaled to a largest
#' value of 1. In an undirected network the hub and authority scores are
#' the same.
#'
#' In a network of several components, closeness is computed over the nodes
#' each node can reach and the mean path length over the pairs that are
#' connected (igraph's rules); the diameter is the longest of the shortest
#' paths. `components` and `largest_component` say how far that matters.
#' The closeness centralisation of a network of several components is `NA`,
#' with a message: igraph computes it within the components and it then
#' exceeds 1 (bibliometrix reports that value). The eigenvector, hub and
#' authority scores of such a network are those of igraph over the whole
#' graph: the nodes outside the leading component get scores of 0, or near
#' 0 in floating point.
#'
#' The communities are found by `communities` (default `"walktrap"`, Pons &
#' Latapy, 2006, the default of `bibliometrix::networkPlot()`); `"none"`
#' finds none. `"louvain"`, `"leiden"` (here optimising modularity),
#' `"infomap"` and `"label_propagation"` depend on a random start: they are
#' run `starts` times from the seeds `seed`, `seed + 1`, ..., the partition
#' with the highest modularity is kept, and the network table says how many
#' distinct partitions the runs gave and how alike they are (mean adjusted
#' Rand index with the one kept; Hubert & Arabie, 1985). The eigenvector,
#' hub and authority scores also start from a random vector and run from
#' `seed`. The random state of the session is restored afterwards.
#'
#' [networks()] builds and measures the networks of the papers with
#' cograph instead of igraph.
#'
#' @inheritParams network_of
#' @param data Papers (a bibliography or a bibliometrix data frame), or a
#'   `bibnets_network` edge list as [network_of()] or bibnets returns it
#'   (`from`, `to`, `weight`, `count`).
#' @param weighted Whether the weights of the links are used: `TRUE` or
#'   `FALSE` (default). With `TRUE` every weight must be positive and
#'   finite. See Details.
#' @param communities The algorithm that finds the communities:
#'   `"walktrap"` (default), `"louvain"`, `"leiden"`, `"fast_greedy"`,
#'   `"infomap"`, `"label_propagation"`, `"leading_eigen"`,
#'   `"edge_betweenness"` or `"none"`.
#' @param starts How many random starts a stochastic algorithm is run from:
#'   one finite whole number, 1 or more. Default 10. Not used by the other
#'   algorithms, which run once.
#' @param seed The first seed of those runs, and the seed of the eigenvector,
#'   hub and authority scores: one whole number, 0 or more. Default 1.
#' @param ... Further arguments of the bibnets function, as in
#'   [network_of()]; not used when `data` is already a network.
#'
#' @return A `scientometrics_result` with four tables, each read with
#'   [get_results()]:
#'
#'   * `get_results(x, "network_measures")` (the main table): one row per
#'     measure, `measure` and `value`. The measures: `nodes`, `links`,
#'     `density`, `transitivity` (global), `diameter`, `mean_path_length`,
#'     `components`, `largest_component` (its nodes),
#'     `degree_centralization`, `closeness_centralization`,
#'     `betweenness_centralization`, `eigenvector_centralization`,
#'     `communities`, `modularity` and, for a stochastic algorithm,
#'     `community_runs`, `community_partitions` (distinct partitions among
#'     the runs) and `community_agreement`.
#'   * `get_results(x, "nodes")`: one row per node, most links first, then
#'     largest strength, then name. `node`, `community`, `degree`, `strength`
#'     (sum of weights), `degree_centrality`, `closeness`, `betweenness`,
#'     `eigenvector`, `pagerank`, `hub`, `authority`.
#'   * `get_results(x, "communities")`: one row per community, largest first
#'     (communities of one size in the algorithm's own order). `community`,
#'     `nodes`, `links_within`, `links_out`, `top_nodes` (its first three
#'     nodes in the order of the `nodes` table). Absent with
#'     `communities = "none"`.
#'   * `get_results(x, "degree_distribution")`: one row per degree. `degree`,
#'     `nodes`, `proportion` and `cumulative` (the share of nodes with that
#'     degree or more).
#'
#'   `plot(x)` draws the cumulative degree distribution on logarithmic axes.
#'
#'   Raises `scientometrics_bad_input` for a bad `data`, `weighted`,
#'   `starts` or `seed`; when the papers lack the column of the field; when
#'   the network has no link; and when `weighted = TRUE` meets a weight that
#'   is not positive and finite. Raises `scientometrics_missing_package`
#'   without igraph or bibnets. A `network` or `communities` outside the choices
#'   is refused with `scientometrics_bad_input`.
#'
#' @references
#' Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual
#' Web search engine. *Computer Networks and ISDN Systems*, 30(1-7),
#' 107-117. \doi{10.1016/S0169-7552(98)00110-X}
#'
#' Freeman, L. C. (1978). Centrality in social networks: Conceptual
#' clarification. *Social Networks*, 1(3), 215-239.
#' \doi{10.1016/0378-8733(78)90021-7}
#'
#' Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of
#' Classification*, 2(1), 193-218. \doi{10.1007/BF01908075}
#'
#' Kleinberg, J. M. (1999). Authoritative sources in a hyperlinked
#' environment. *Journal of the ACM*, 46(5), 604-632.
#' \doi{10.1145/324133.324140}
#'
#' Pons, P., & Latapy, M. (2006). Computing communities in large networks
#' using random walks. *Journal of Graph Algorithms and Applications*,
#' 10(2), 191-218. \doi{10.7155/jgaa.00124}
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

#' Fit a logistic life cycle to the papers per year
#'
#' @description
#' `field_lifecycle()` fits the logistic "life cycle" of a field to its papers
#' per year: growth that speeds up, peaks and slows to a saturation. It
#' answers how many papers the field will reach in all, in which year its
#' production peaks, and how long its growth takes. The parameters come with
#' confidence intervals, and whether the fit converged is part of the
#' result. The model is that of `bibliometrix::lifeCycle()`.
#'
#' @details
#' The papers of year `t` are the yearly increase of a cumulative logistic
#' curve (Meyer, Yung & Ausubel, 1999)
#' \deqn{N(t) = \frac{K}{1 + \exp(-(\ln 81 / \Delta t)(t - t_m))},}{N(t) =
#' K / (1 + exp(-(log(81) / delta_t) (t - peak_year))),}
#' where \eqn{t_m} is `peak_year` and \eqn{\Delta t} is `delta_t`,
#' fitted by least squares to the papers of each year. `K` is the total
#' number of papers the field reaches; `peak_year` the year of most papers,
#' where half of `K` is reached; `delta_t` the years from 10% to 90% of
#' `K`. From them: `peak_papers`, the papers in the peak year,
#' `K log(81) / (4 delta_t)`; `year_10_percent` and `year_90_percent`,
#' `peak_year - delta_t / 2` and `peak_year + delta_t / 2`; and
#' `year_99_percent`, `peak_year + delta_t log(99) / log(81)`.
#'
#' The fit assumes that the field follows one logistic cycle, that every
#' year's count scatters about the curve with the same variance (least
#' squares), and that the years are independent. A field still growing fast
#' has no peak in the data, and its `K` and `peak_year` are then
#' extrapolations: wide intervals, `peak_in_data = 0` with a message, or a
#' fit that does not converge say so. The last year of an export is often
#' incomplete (`drop_last`).
#'
#' The fit: `stats::optim()` (Nelder-Mead, on the logarithms of `K` and
#' `delta_t`) from bibliometrix's starting values, then `stats::nls()` from
#' its result, whose convergence is reported (`converged`) and whose
#' standard errors give Wald intervals with the t distribution on
#' `years - 3` degrees of freedom (for `K` and `delta_t` on the log scale,
#' so that they stay positive). A fit that does not converge warns with
#' class `scientometrics_no_converge`, its estimates are those of `optim()`,
#' and its intervals are `NA`.
#'
#' Differences from bibliometrix, on purpose: every year from the first to
#' the last is fitted, a year without papers as 0 (bibliometrix fits only
#' the years given to it); the parameters are not bounded (bibliometrix
#' keeps `K` between 1.01 and 10 times the papers so far, and returns a
#' bound without a word when the fit runs into it); no forecast is made
#' unless `forecast` asks.
#'
#' @inheritParams keyword_descriptives
#' @param year The publication-year column. Default `"PY"` (`year` in a
#'   bibliography). Papers without a year are left out, with a message.
#' @param drop_last Whether the last year is left out of the fit, as an
#'   incomplete year: `TRUE` or `FALSE` (default).
#' @param forecast How many years after the last the fitted curve is
#'   extended to: one finite whole number, 0 or more. Default 0: none. A
#'   forecast from a logistic fit is as uncertain as `K`.
#' @param conf_level Level of the intervals: one number between 0 and 1.
#'   Default 0.95.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with three tables, each read with
#'   [get_results()]:
#'
#'   * `get_results(x, "life_cycle")` (the main table): one row per
#'     parameter, `parameter`, `estimate`, `std_error`, `conf_low`,
#'     `conf_high`. The parameters: `K`, `peak_year`, `delta_t`, and, derived
#'     from them without an interval, `peak_papers`, `year_10_percent`,
#'     `year_90_percent` and `year_99_percent`.
#'   * `get_results(x, "fit")`: one row per measure, `measure` and `value`.
#'     `converged` (1 or 0), `iterations` (of `nls()`), `years`,
#'     `peak_in_data` (1 when the fitted peak is within the years of the
#'     data, 0 when it is an extrapolation), `r_squared` (`NA` when every
#'     year has the same papers), `rmse`, `aic`, `bic` (as bibliometrix
#'     computes them, with three parameters).
#'   * `get_results(x, "fitted")`: one row per year, forecast years last.
#'     `year`, `papers` and `cumulative` (`NA` for a forecast year),
#'     `fitted` (papers of the year on the curve) and `fitted_cumulative`
#'     (the cumulative curve).
#'
#'   `plot(x)` draws the papers per year as points and the fitted curve as a
#'   line (a forecast dashed).
#'
#'   Raises `scientometrics_bad_input` for a bad `data`, `year`,
#'   `drop_last`, `forecast` or `conf_level`; a missing year column, or one
#'   that holds no year; or fewer than four years (from the first to the
#'   last, after `drop_last`). Warns with `scientometrics_no_converge` when
#'   the fit does not converge.
#'
#' @references
#' Meyer, P. S., Yung, J. W., & Ausubel, J. H. (1999). A primer on logistic
#' growth and substitution: The mathematics of the Loglet Lab software.
#' *Technological Forecasting and Social Change*, 61(3), 247-271.
#' \doi{10.1016/S0040-1625(99)00021-9}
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
