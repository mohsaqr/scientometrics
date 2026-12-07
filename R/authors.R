# ---- authors: positions, bylines, turnover, teams, cohorts ---------------------
#
# Five verbs on the same reading of the data: one row per author of a paper,
# with the place on the byline, the number of authors and the year. An author
# is a name as it is written in the data; two spellings are two authors, so
# author_clean() comes first.

# One row per author of a paper, in the order of the byline: `paper` (the row
# of the data), `author`, `position`, `size` (authors of the paper) and, with
# `years`, `year`. Says what is left out, and why.
# The spelling each author is shown under: the most used of the spellings that share a key (the first in sort
# order among equals), so that the verbs that group by name group as the within-paper rule and the genders do.
.ay_one_name <- function(author, key) {
  spellings <- unique(author)
  if (length(spellings) == length(unique(key))) return(author)
  of_key <- key[match(spellings, author)]
  used <- tabulate(match(author, spellings), nbins = length(spellings))
  best <- order(of_key, -used, spellings, method = "radix")
  first <- !duplicated(of_key[best])
  unname(stats::setNames(spellings[best][first], of_key[best][first])[key])
}

.ay_long <- function(data, sep, caller, years = TRUE) {
  .bb_one_string(sep, "sep")
  .bb_needs(data, c("AU", if (years) "PY"))
  parts <- strsplit(as.character(data$AU), sep, fixed = TRUE)
  paper <- rep.int(seq_len(nrow(data)), lengths(parts))
  author <- .bb_on_unique(as.character(unlist(parts, use.names = FALSE)), trimws)
  written <- !is.na(author) & nzchar(author)
  paper <- paper[written]
  author <- author[written]
  # A name written twice on one paper is one author of it, at the first place.
  # Each distinct name is read once, and a name on a paper is told by two numbers, not by a pasted text.
  key <- .bb_on_unique(author, .rp_key)
  name <- match(key, unique(key))
  # One author, one spelling: "Anna Berg" and "ANNA BERG" are one author on a paper, and so across the papers.
  author <- .ay_one_name(author, key)
  again <- duplicated(paper * (max(name, 0L) + 1) + name)
  if (any(again)) {
    message(sprintf("%s: %s written twice on a paper; each counts once", caller,
                    if (sum(again) == 1L) "1 name is" else paste(format(sum(again), big.mark = ","), "names are")))
  }
  paper <- paper[!again]
  author <- author[!again]
  size <- tabulate(paper, nbins = nrow(data))
  if (any(size == 0L)) {
    message(sprintf("%s: %s without authors %s left out", caller,
                    if (sum(size == 0L) == 1L) "1 paper" else paste(format(sum(size == 0L), big.mark = ","), "papers"),
                    if (sum(size == 0L) == 1L) "is" else "are"))
  }
  long <- data.frame(paper = paper, author = author, position = sequence(size[size > 0L]), size = size[paper],
                     stringsAsFactors = FALSE)
  if (years) {
    long$year <- .bb_near_years(data$PY)[paper]
    undated <- is.na(long$year)
    if (any(undated)) {
      message(sprintf("%s: %s papers without a year are left out", caller,
                      format(length(unique(long$paper[undated])), big.mark = ",")))
    }
    long <- long[!undated, , drop = FALSE]
  }
  if (nrow(long) == 0L) .bad_input(sprintf("no paper has an author%s", if (years) " and a year" else ""))
  long
}

# The counting asked for, by its whole name: a part of a name is not taken for the name
# ("flae" is the scoring as published, which is not "flae_normalized").
.ay_counting <- function(counting, choices) {
  if (identical(counting, choices)) return(choices[[1L]])
  if (!(is.character(counting) && length(counting) == 1L && counting %in% choices)) {
    .bad_input(sprintf("`counting` must be one of %s", paste(sprintf("\"%s\"", choices), collapse = ", ")))
  }
  counting
}

# The credit of each author for each paper under a counting method. Every
# method but `full` shares one paper among its authors: the credits of a
# paper add to 1.
.ay_credit <- function(long, counting, position_weights = 1) {
  if (counting == "full") return(rep(1, nrow(long)))
  # First-last-author-emphasis (Tscharntke and colleagues, 2007): the first author all of the paper, the last
  # author half of it, each author between them 1/n; divided by their sum, so that a paper is given away once.
  # The division is an adaptation: as published the credits of a paper add to more than 1.
  if (counting == "flae_normalized") {
    size <- long$size
    place <- long$position
    credit <- ifelse(place == 1L, 1, ifelse(place == size, 0.5, 1 / size))
    return(credit / unname(rowsum(credit, long$paper)[as.character(long$paper), 1L]))
  }
  # Most to the first and the last author, least to the middle of the byline: the weighing of Aziz and
  # Rozing (2013), named harmonic parabolic by Sundling (2023): (1 + |n + 1 - 2i|) / (n^2 / 2 + n (1 - D)),
  # D = 0 for an even number of authors and 1 / (2n) for an odd one.
  if (counting == "harmonic_parabolic") {
    size <- long$size
    odd <- ifelse(size %% 2L == 0L, 0, 1 / (2 * size))
    return((1 + abs(size + 1 - 2 * long$position)) / (size^2 / 2 + size * (1 - odd)))
  }
  raw <- switch(counting,
                first = as.numeric(long$position == 1L),
                last = as.numeric(long$position == long$size),
                .bb_position_weight(counting, long$position, long$size, NULL, position_weights))
  raw / unname(rowsum(raw, long$paper)[as.character(long$paper), 1L])
}

#' Estimate byline positions and authorship credit
#'
#' @description
#' `author_positions()` counts, for each author, the papers as sole, first,
#' middle and last author, and the credit for these papers under a counting
#' method. Full and fractional counting measure participation and
#' contribution; the other methods depend on the position on
#' the byline.
#'
#' @section Estimator:
#' On a paper with \eqn{n} authors, the author in position \eqn{i} receives
#' the credit \eqn{c_i}{c_i}. The credit of an author is the sum over papers.
#' * `"flae_normalized"` (default): first-last-author emphasis, with \eqn{w_1 = 1}{w_1 = 1}, \eqn{w_n = 1/2}{w_n = 1/2} and
#'   \eqn{w_i = 1/n}{w_i = 1/n} for the middle authors, divided by the sum of
#'   the weights: 0.476, 0.095, 0.095, 0.095 and 0.238 for five authors. The
#'   published scores are undivided and sum to more than 1.
#' * `"fractional"`: \eqn{c_i = 1/n}{c_i = 1/n}.
#' * `"full"`: \eqn{c_i = 1}{c_i = 1}.
#' * `"harmonic_parabolic"`: weights highest
#'   for the first and last author,
#'   \deqn{c_i = \frac{1 + |n + 1 - 2i|}{n^2/2 + n(1 - D)},}{c_i = (1 + |n +
#'   1 - 2i|) / (n^2 / 2 + n (1 - D)),}
#'   with \eqn{D = 0} for even \eqn{n} and \eqn{D = 1/(2n)} for odd \eqn{n}:
#'   3/7, 1/7 and 3/7 for three authors.
#' * `"first"`, `"last"`: \eqn{c_i = 1}{c_i = 1} for the first (last) author,
#'   0 for the others.
#' * `"harmonic"`: \eqn{1/i}{1/i}, divided by the sum over the paper.
#' * `"position_weighted"`: the weights in `position_weights`, divided by the
#'   sum over the paper.
#'
#' The credits of a paper sum to 1 under every method except `"full"`. Credit
#' is computed before `remove` excludes authors.
#'
#' @section Interpretation:
#' First, middle and last positions refer to papers with at least two
#' authors; papers with one author are counted as `sole`. A lead author is
#' the first or sole author of at least one paper. Alphabetical bylines receive no separate treatment.
#'
#' In papers of chemical biology, harmonic parabolic counting agreed better
#' with statements of author contributions than arithmetic, fractional,
#' geometric and harmonic counting.
#'
#' @section Assumptions:
#' * Positions are informative where authors are ordered by contribution.
#'   [authorship_order()] estimates the prevalence of alphabetical order.
#' * Authors are identified by name, without regard to capitals and spacing.
#'   Homonyms count as one author and name variants as several;
#'   [author_clean()] unifies variants.
#' * Counts refer to the papers of the corpus.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) in byline order. A
#'   year (`PY`) is required for `span` and `drop`, a `gender` column for
#'   `gender`.
#' @param n Number of authors returned, ranked by papers, then by credit; a
#'   positive integer, `Inf` or `"all"`. Default 20.
#' @param counting Counting method, by its full name: `"flae_normalized"`
#'   (default), `"fractional"`, `"full"`, `"harmonic_parabolic"`, `"first"`,
#'   `"last"`, `"harmonic"` or `"position_weighted"`; see Estimator.
#' @param position_weights Positive weights of the byline positions, first
#'   author first, for `counting = "position_weighted"`. The last weight
#'   applies to all later positions. Default `c(1, 0.8, 0.6, 0.4)`.
#' @param gender Analysis by gender, from the `gender` column of
#'   [gender_infer()]:
#'   * `NULL` (default): all authors, without gender;
#'   * `"female"`, `"male"`: women or men only;
#'   * `"compared"`: all authors, with a second table by gender.
#' @param remove Authors excluded from the table: a character vector, or a
#'   data frame or file with the names in the first column. Whole names are
#'   matched without regard to capitals and spacing. Default `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with one table, or two with `gender =
#'   "compared"`. `plot()` draws the positions of each author; `plot(x, type =
#'   "gender")` draws the comparison by gender.
#'
#'   `get_results(x, "positions")`, one row per author, at most `n`:
#'   * `author`, `papers`: name and number of papers;
#'   * `credit`: sum of the credits under `counting`;
#'   * `sole`, `first`, `last`, `middle`: number of papers in each position;
#'   * `multi_authored`: number of papers with at least two authors;
#'   * `percent_first`, `percent_last`, `percent_middle`: percentages of
#'     `multi_authored`; `NA` without such papers;
#'   * `lead`: whether the author is the first or sole author of a paper;
#'   * `gender`: with `gender = "compared"`.
#'
#'   `get_results(x, "gender")`, one row per gender (`"female"`, `"male"`,
#'   `"unassigned"`), over all authors regardless of `n`:
#'   * `authors`, `papers`: numbers of authors and authorships;
#'   * `papers_per_author`, `median_papers`, `credit_per_author`: mean and
#'     median papers and mean credit per author;
#'   * `percent_sole`: percentage of the authorships;
#'   * `percent_first`, `percent_last`, `percent_middle`: percentages of the
#'     authorships on papers with at least two authors; `NA`
#'     without such authorships;
#'   * `percent_lead`: percentage of lead authors among the authors.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors in the
#'   data; no `gender` column with `gender`; no author of the requested
#'   gender; no author left after `remove`.
#' * Message: number of names repeated on a paper, counted once; number of
#'   papers without authors.
#'
#' @seealso [authorship_order()] to check the bylines for alphabetical order
#'   first; [authorship_trends()], [author_dominance()], [author_hindex()].
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M;KIM J"),
#'   PY = c(2020, 2021, 2021, 2022)
#' )
#' author_positions(papers)
#' author_positions(papers, counting = "fractional")
#' author_positions(papers, counting = "harmonic_parabolic", n = 2)
#' @export
author_positions <- function(data, n = 20,
                      counting = c("flae_normalized", "fractional", "full", "harmonic_parabolic", "first", "last",
                                   "harmonic", "position_weighted"),
                      position_weights = c(1, 0.8, 0.6, 0.4), gender = NULL, sep = ";", span = NULL, remove = NULL) {
  counting <- .ay_counting(counting, eval(formals(author_positions)$counting))
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  n <- .bb_n(n)
  positive <- \(value) is.numeric(value) && length(value) >= 1L && !anyNA(value) && all(value > 0)
  if (!positive(position_weights)) .bad_input("`position_weights` must be positive numbers")
  long <- .ay_long(data, sep, "author_positions", years = FALSE)
  # The credit is shared among all the authors of the paper, before any is left out.
  long$credit <- .ay_credit(long, counting, position_weights)
  if (!is.null(remove)) {
    long <- long[!.bb_removed(long$author, remove, "plain", "authors", "author_positions"), , drop = FALSE]
    if (nrow(long) == 0L) .bad_input("no author is left after `remove`")
  }
  authors <- unique(long$author)
  code <- match(long$author, authors)
  count <- \(which) as.vector(rowsum(as.numeric(which), code, reorder = TRUE))
  multi <- long$size > 1L
  table <- data.frame(author = authors, papers = tabulate(code, nbins = length(authors)), credit = count(long$credit), sole = count(!multi),
                      first = count(multi & long$position == 1L), last = count(multi & long$position == long$size),
                      middle = count(multi & long$position > 1L & long$position < long$size),
                      multi_authored = count(multi), stringsAsFactors = FALSE)
  share <- \(part) ifelse(table$multi_authored > 0, 100 * part / table$multi_authored, NA_real_)
  table$percent_first <- share(table$first)
  table$percent_last <- share(table$last)
  table$percent_middle <- share(table$middle)
  table$lead <- table$sole + table$first > 0
  table <- table[order(-table$papers, -table$credit, table$author, method = "radix"), ]
  compared <- NULL
  gender <- .gd_arg(gender)
  if (!is.null(gender)) table$gender <- .gd_groups(.gd_map(data, sep), table$author)
  if (.gd_one(gender)) {
    table <- table[table$gender == gender, setdiff(names(table), "gender"), drop = FALSE]
    if (nrow(table) == 0L) .bad_input(sprintf("no author is %s in `gender`", gender))
  }
  if (identical(gender, "compared")) {
    # Women and men side by side: over all the authors of each, not the first `n`.
    compared <- .gd_by(table$gender, \(inside) {
      of <- table[inside, , drop = FALSE]
      # A gender without a paper of two authors has no shares of positions: NA, not NaN.
      multi <- if (any(of$multi_authored > 0)) sum(of$multi_authored) else NA_real_
      data.frame(authors = nrow(of), papers = sum(of$papers), papers_per_author = mean(of$papers),
                 median_papers = stats::median(of$papers), credit_per_author = mean(of$credit),
                 percent_sole = 100 * sum(of$sole) / sum(of$papers), percent_first = 100 * sum(of$first) / multi,
                 percent_last = 100 * sum(of$last) / multi, percent_middle = 100 * sum(of$middle) / multi,
                 percent_lead = 100 * mean(of$lead), stringsAsFactors = FALSE)
    })
  }
  shown <- .bb_head(table, n)
  .bb_result(shown, "positions", "authors",
             sprintf("Byline positions, %s counting: %s of %s authors", gsub("_", "-", counting, fixed = TRUE),
                     format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ",")),
             list(tables = list(gender = compared)), ranking = TRUE)
}

#' Estimate the prevalence of alphabetical author order
#'
#' @description
#' Alphabetical authorship is the convention of listing the authors of a
#' paper by family name. `authorship_order()` gives the percentage of papers
#' with an alphabetical byline, by number of authors, with the percentage
#' expected by chance.
#'
#' @section Estimator:
#' Of the papers with \eqn{n} authors in an order unrelated to the alphabet,
#' a proportion \eqn{1/n!}{1/n!} is alphabetical by chance: 1/2 for two
#' authors and 1/6 for three. The expected proportion \eqn{c} of a set of
#' papers is the mean of \eqn{1/n!}{1/n!}. With `intentional = TRUE`, the
#' proportion of papers in intentional alphabetical order is
#' \deqn{p = \frac{o - c}{1 - c},}{p = (o - c) / (1 - c),}
#' where \eqn{o} is the observed proportion of alphabetical bylines. The
#' estimate follows from \eqn{o = p + (1 - p) c}{o = p + (1 - p) c}.
#'
#' @section Interpretation:
#' A percentage far above `percent_by_chance` indicates an alphabetical
#' convention. Byline positions are then uninformative about contributions
#' ([author_positions()]). `percent_intentional` is negative where fewer
#' bylines are alphabetical than expected by chance.
#'
#' @section Assumptions:
#' * Papers with at least two authors are included. A name repeated on a paper
#'   counts once, in its first position.
#' * The family name is the text before the comma in `Family, Given`, the
#'   text before the initials in `Family G.`, and the last word otherwise.
#'   Family names of several words without a comma or initials are therefore
#'   reduced to the last word, and names written as `Family Given` are read by
#'   the given name.
#' * Authors with the same family name are ordered by given name.
#' * Accented letters sort with the plain letters.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) in byline order. A
#'   year (`PY`) is required for `span` and `drop`.
#' @param intentional Whether to estimate the percentage of papers in
#'   intentional alphabetical order; `TRUE` or `FALSE`. Default `FALSE`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with one table. `plot()` draws the
#'   observed and expected percentages by number of authors.
#'
#'   `get_results(x, "order")`, one row for all papers with at least two
#'   authors (`"all"`) and one row per number of authors:
#'   * `authors`: number of authors;
#'   * `papers`, `alphabetical`: number of papers and of alphabetical bylines;
#'   * `percent_alphabetical`, `percent_by_chance`: observed and expected
#'     percentages;
#'   * `percent_intentional`: estimate of intentional order, with
#'     `intentional = TRUE`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors in the
#'   data; no paper with at least two authors.
#' * Message: number of names repeated on a paper; number of papers without
#'   authors.
#'
#' @seealso [author_positions()] for the places on the byline;
#'   [authorship_trends()], whose detailed indicators follow the alphabetical
#'   bylines year by year.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("Ada Abel; Bo Chen", "Carl Young; Dan Adams", "Eve Baker; Finn Cole; Gia Dunn"),
#'   PY = 2020:2022
#' )
#' authorship_order(papers)
#' authorship_order(papers, intentional = TRUE)
#' @export
authorship_order <- function(data, intentional = FALSE, sep = ";", span = NULL) {
  if (!(isTRUE(intentional) || isFALSE(intentional))) .bad_input("`intentional` must be TRUE or FALSE")
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "authorship_order", years = FALSE)
  long <- long[long$size > 1L, , drop = FALSE]
  if (nrow(long) == 0L) .bad_input("no paper has two authors or more")
  # The order of the names, the same on every system: family name, then given name.
  place <- .au_alphabet(long$author)
  rows <- nrow(long)
  breaks <- c(FALSE, long$paper[-1L] == long$paper[-rows] & place[-1L] < place[-rows])
  first <- !duplicated(long$paper)
  ordered <- as.vector(rowsum(as.integer(breaks), long$paper, reorder = TRUE)) == 0L
  size <- long$size[first]
  # One order in n! is alphabetical; by its logarithm, so that a very long byline is 0 and not an error.
  chance <- exp(-lgamma(size + 1))
  one <- \(label, inside) {
    row <- data.frame(authors = label, papers = sum(inside), alphabetical = sum(ordered[inside]),
                      percent_alphabetical = 100 * mean(ordered[inside]), percent_by_chance = 100 * mean(chance[inside]),
                      stringsAsFactors = FALSE)
    if (intentional) {
      by_chance <- mean(chance[inside])
      row$percent_intentional <- 100 * (mean(ordered[inside]) - by_chance) / (1 - by_chance)
    }
    row
  }
  sizes <- sort(unique(size))
  table <- do.call(rbind, c(list(one("all", rep(TRUE, length(size)))), lapply(sizes, \(s) one(format(s), size == s))))
  .bb_result(table, "alphabetical", "authors",
             sprintf("Alphabetical bylines: %.1f%% of %s papers with two authors or more, %.1f%% expected by chance",
                     table$percent_alphabetical[1L], format(table$papers[1L], big.mark = ","),
                     table$percent_by_chance[1L]))
}

#' Classify the annual turnover of authors
#'
#' @description
#' Turnover is the entry and exit of authors in a field. `authorship_turnover()`
#' classifies the authors of each year as newcomers, transients, terminators or continuants.
#'
#' @section Classification:
#' An author counts once in each year with a paper. The class depends on
#' papers in earlier and later years of the corpus.
#' * **Newcomer**: no earlier paper, at least one later paper.
#' * **Transient**: no earlier and no later paper.
#' * **Terminator**: at least one earlier paper, no later paper.
#' * **Continuant**: at least one earlier and one later paper.
#'
#' The four classes sum to the authors of the year. With `window`, earlier and
#' later papers are those within `window` years before and after. An author
#' who returns after a longer gap is classified as without earlier papers.
#'
#' @section Assumptions:
#' * The first and last year of the corpus have no earlier or later papers.
#'   The classes of these years are `NA`; with `window`, those of the first and
#'   last `window` years.
#' * Papers before and after the observation period are unobserved. Without
#'   `window`, authors with such papers can count as newcomers or transients in
#'   early years and as terminators or transients in late years.
#' * Results depend on the treatment of gaps, and
#'   published studies use windows of different length.
#' * Entry and exit refer to the corpus. In a corpus on one topic, a newcomer
#'   is new to the topic and a terminator has left the topic.
#' * Authors are identified by name, without regard to capitals and spacing.
#'   Name variants increase the number of transients; [author_clean()] unifies
#'   variants.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) and a year (`PY`).
#' @param window Number of years before and after each year in which earlier
#'   and later papers are considered; a positive integer. Default `NULL`, all
#'   years.
#' @param gender Analysis by gender, from the `gender` column of
#'   [gender_infer()]. The classes are unchanged by the selection.
#'   * `NULL` (default): all authors, without gender;
#'   * `"female"`, `"male"`: women or men only;
#'   * `"compared"`: all authors, with a second table by gender.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with one table, or two with `gender =
#'   "compared"`. `plot()` draws the four percentages by year; `plot(x, type =
#'   "gender")` draws the comparison by gender.
#'
#'   `get_results(x, "turnover")`, one row per year with papers:
#'   * `year`, `authors`: year and number of authors;
#'   * `newcomers`, `transients`, `terminators`, `continuants`: number of
#'     authors in each class;
#'   * `percent_newcomers`, `percent_transients`, `percent_terminators`,
#'     `percent_continuants`: percentages of the authors of the year.
#'
#'   The classes are `NA` in the years at the ends of the corpus. The
#'   percentages are `NA` in a year without authors of the
#'   selected gender.
#'
#'   `get_results(x, "gender")`, one row per gender and year: `gender` and the
#'   same columns.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors or years in
#'   the data; no paper with both; no `gender` column with `gender`.
#' * Message: years without classes; number of names repeated on a paper;
#'   number of papers without authors or without a year.
#'
#' @seealso [authorship_joiners()] for the newcomers among the authorships and
#'   the freshness of teams; [authorship_survival()] for how long cohorts stay;
#'   [authorship_trends()], which tests the classes for a trend.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A", "PARK S;CHO M"),
#'   PY = c(2020, 2021, 2022, 2023, 2024)
#' )
#' authorship_turnover(papers)
#' authorship_turnover(papers, window = 1)
#' @export
authorship_turnover <- function(data, window = NULL, gender = NULL, sep = ";", span = NULL) {
  if (!is.null(window)) .bb_whole(window, "window")
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "authorship_turnover")
  seen <- unique(long[c("author", "year")])
  seen <- seen[order(seen$author, seen$year, method = "radix"), ]
  rows <- nrow(seen)
  same <- seen$author[-1L] == seen$author[-rows]
  gap <- diff(seen$year)
  reach <- window %||% Inf
  before <- c(FALSE, same & gap <= reach)
  after <- c(same & gap <= reach, FALSE)
  classes <- c("newcomers", "transients", "terminators", "continuants")
  class <- ifelse(before, ifelse(after, "continuants", "terminators"), ifelse(after, "newcomers", "transients"))
  years <- sort(unique(seen$year))
  # The years with nothing before them, or nothing after, to tell the classes apart.
  edge <- window %||% 1
  unknown <- years < min(years) + edge | years > max(years) - edge
  # The classes of the authors `inside`, by year; the class of each was read among all the authors.
  by_year <- \(inside) {
    counts <- unclass(table(factor(seen$year[inside], levels = years), factor(class[inside], levels = classes)))
    counts[unknown, ] <- NA
    counted <- data.frame(year = years, authors = as.vector(table(factor(seen$year[inside], levels = years))),
                          counts, stringsAsFactors = FALSE, row.names = NULL)
    counted[paste0("percent_", classes)] <- lapply(classes, \(name) {
      ifelse(counted$authors > 0, 100 * counted[[name]] / counted$authors, NA_real_)
    })
    counted
  }
  gender <- .gd_arg(gender)
  groups <- if (!is.null(gender)) .gd_groups(.gd_map(data, sep), seen$author)
  # The class of an author is read among all the authors; the count is of all, or of one gender.
  table <- by_year(if (.gd_one(gender)) groups == gender else rep(TRUE, rows))
  compared <- if (identical(gender, "compared")) .gd_by(groups, by_year)
  if (any(unknown)) {
    message(sprintf("authorship_turnover: %s: too close to the ends of the data to tell the classes apart; they are NA",
                    paste(years[unknown], collapse = ", ")))
  }
  .bb_result(table, "turnover", "authors",
             sprintf("Turnover of authors, %s to %s%s", format(min(years)), format(max(years)),
                     if (is.null(window)) "" else sprintf(", window of %s years", format(window))),
             list(tables = list(gender = compared)))
}

# Every pair of authors of every paper: `paper`, and the two authors' codes,
# the smaller first. `long` is in the order of the papers and holds every
# author of each; one pass per number of authors, not per paper.
.ay_pairs <- function(paper, code, size) {
  sizes <- sort(unique(size[size > 1L]))
  one <- \(s) {
    inside <- size == s
    members <- matrix(code[inside], nrow = s)
    index <- utils::combn(s, 2L)
    a <- members[index[1L, ], , drop = FALSE]
    b <- members[index[2L, ], , drop = FALSE]
    data.frame(paper = rep(paper[inside][seq.int(1L, sum(inside), by = s)], each = ncol(index)),
               low = as.vector(pmin(a, b)), high = as.vector(pmax(a, b)))
  }
  do.call(rbind, lapply(sizes, one))
}

#' Estimate newcomers and team freshness by year
#'
#' @description
#' `authorship_joiners()` estimates the renewal of authors and teams in each
#' year: the percentage of authorships held by newcomers,
#' and the node and link freshness of teams, the proportions of authors and of
#' author pairs without an earlier joint paper.
#'
#' @section Estimator:
#' A newcomer is an author without a paper in an earlier year of the corpus.
#' `percent_newcomers` is the percentage of the authorships of the year held by
#' newcomers; all papers of a newcomer in the year of entry count.
#'
#' Two authors of a paper have a prior link if they share a paper of an
#' earlier year. For a paper with \eqn{n \ge 2}{n >= 2} authors,
#' \deqn{F_{node} = 1 - \frac{k}{n}, \qquad F_{link} = 1 -
#' \frac{l}{n(n - 1)/2},}{F_node = 1 - k / n, F_link = 1 - l / (n (n - 1) /
#' 2),}
#' where \eqn{k} is the number of authors with a prior link to another author
#' of the paper and \eqn{l} the number of author pairs with a prior link. The
#' annual values are means over the papers with at least two authors.
#'
#' @section Interpretation:
#' Freshness ranges from 0 to 1. Link freshness is 0 if all pairs of authors
#' have an earlier joint paper; both measures are 1 if no pair has one.
#' `percent_fully_fresh` is the percentage of papers with freshness 1.
#'
#' `percent_repeat_links`, with `repeat_links = TRUE`, is the percentage of
#' pairs with a prior link among all author pairs of the year.
#'
#' @section Assumptions:
#' * Papers of the same year do not count as earlier papers, because their
#'   order is unknown. This overstates freshness.
#' * Papers before the first year, or outside the corpus, are unobserved.
#'   Newcomers and freshness are overstated, and changes over time are more
#'   informative than levels. `burn_in` sets the measures of the first years to
#'   `NA`.
#' * Authors are identified by name, without regard to capitals and spacing.
#'   [author_clean()] unifies name variants.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) and a year (`PY`).
#' @param burn_in Number of initial calendar years used only as history, with
#'   measures `NA`; a non-negative integer. Default 1.
#' @param repeat_links Whether to add `percent_repeat_links`; `TRUE` or
#'   `FALSE`. Default `FALSE`.
#' @param gender Analysis of newcomers by gender, from the `gender` column of
#'   [gender_infer()]. Freshness is a property of teams and has no value by
#'   gender.
#'   * `NULL` (default): all authors, without gender;
#'   * `"female"`, `"male"`: authorships of women or men only;
#'   * `"compared"`: all authors, with a second table by gender.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with one table, or two with `gender =
#'   "compared"`. `plot()` draws the newcomers and both freshness measures by
#'   year; `plot(x, type = "gender")` draws the newcomers by gender.
#'
#'   `get_results(x, "joiners")`, one row per year with papers:
#'   * `year`, `papers`, `authorships`: year, number of papers and of
#'     authorships;
#'   * `newcomers`, `percent_newcomers`: authorships of newcomers, number and
#'     percentage;
#'   * `multi_authored`: number of papers with at least two authors;
#'   * `node_freshness`, `link_freshness`: annual means; `NA` in a year
#'     without papers of at least two authors;
#'   * `percent_fully_fresh`: percentage of `multi_authored` with freshness 1;
#'   * `percent_repeat_links`: with `repeat_links = TRUE`.
#'
#'   With `gender = "female"` or `"male"`, the columns are `year`,
#'   `authorships`, `newcomers` and `percent_newcomers`.
#'
#'   `get_results(x, "gender")`, one row per gender and year: `gender`, `year`,
#'   `authorships`, `newcomers` and `percent_newcomers`; the percentage is `NA`
#'   in a year without authorships of that gender.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors or years in
#'   the data; no paper with both; no `gender` column with `gender`.
#' * Message: years used only as history; number of names repeated on a paper;
#'   number of papers without authors or without a year.
#'
#' @seealso [authorship_turnover()] for the four classes of authors,
#'   [authorship_survival()] for how long cohorts stay, [authorship_trends()], which
#'   tests these measures for a trend, and [authorship_collaboration()].
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;LEE A;PARK S", "PARK S;CHO M", "KIM J;CHO M"),
#'   PY = c(2020, 2021, 2021, 2022)
#' )
#' authorship_joiners(papers)
#' authorship_joiners(papers, burn_in = 0, repeat_links = TRUE)
#' @export
authorship_joiners <- function(data, burn_in = 1, repeat_links = FALSE, gender = NULL, sep = ";", span = NULL) {
  .bb_whole(burn_in, "burn_in", least = 0)
  if (!(isTRUE(repeat_links) || isFALSE(repeat_links))) .bad_input("`repeat_links` must be TRUE or FALSE")
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "authorship_joiners")
  code <- match(long$author, unique(long$author))
  first_year <- as.vector(tapply(long$year, code, min))
  newcomer <- first_year[code] == long$year
  # The papers, numbered in the order of the data.
  paper <- match(long$paper, unique(long$paper))
  first <- !duplicated(paper)
  paper_year <- long$year[first]
  paper_size <- long$size[first]
  # Each pair of authors of a paper, and whether the two share a paper of an earlier year.
  pairs <- .ay_pairs(paper, code, long$size)
  touched <- prior_links <- numeric(length(paper_year))
  if (!is.null(pairs)) {
    key <- pairs$low * (max(code) + 1) + pairs$high
    pair_year <- paper_year[pairs$paper]
    by_year <- order(key, pair_year, method = "radix")
    earliest <- pair_year[by_year][!duplicated(key[by_year])]
    prior <- earliest[match(key, key[by_year][!duplicated(key[by_year])])] < pair_year
    prior_links <- tabulate(pairs$paper[prior], nbins = length(paper_year))
    # The authors of a paper with a prior link to another author of it, each once.
    ends <- unique(data.frame(paper = rep(pairs$paper[prior], 2L), author = c(pairs$low[prior], pairs$high[prior])))
    touched <- tabulate(ends$paper, nbins = length(paper_year))
  }
  multi <- paper_size > 1L
  links <- choose(paper_size, 2L)
  node <- ifelse(multi, 1 - touched / paper_size, NA_real_)
  link <- ifelse(multi, 1 - prior_links / links, NA_real_)
  years <- sort(unique(paper_year))
  per_year <- \(values, of = rep(TRUE, length(values)), by = paper_year, what = sum) {
    # A year without a paper of two authors has no team to measure: NA, not NaN.
    vapply(years, \(y) if (any(of & by == y)) what(values[of & by == y]) else NA_real_, numeric(1))
  }
  table <- data.frame(year = years, papers = per_year(rep(1, length(paper_year))),
                      authorships = per_year(rep(1, nrow(long)), by = long$year),
                      newcomers = per_year(as.numeric(newcomer), by = long$year), stringsAsFactors = FALSE)
  table$percent_newcomers <- 100 * table$newcomers / table$authorships
  table$multi_authored <- per_year(as.numeric(multi))
  table$node_freshness <- per_year(node, of = multi, what = mean)
  table$link_freshness <- per_year(link, of = multi, what = mean)
  table$percent_fully_fresh <- 100 * per_year(as.numeric(touched == 0), of = multi, what = mean)
  if (repeat_links) table$percent_repeat_links <- 100 * per_year(prior_links, of = multi) / per_year(links, of = multi)
  # A year with nothing before it has no newcomers and no fresh teams to speak of.
  history <- years < min(years) + burn_in
  table[history, setdiff(names(table), c("year", "papers", "authorships", "multi_authored"))] <- NA
  if (any(history)) {
    message(sprintf("authorship_joiners: %s %s as history only; %s NA", paste(years[history], collapse = ", "),
                    if (sum(history) == 1L) "serves" else "serve", if (sum(history) == 1L) "its measures are" else "their measures are"))
  }
  # By gender: the newcomers among the authorships of each. A team has no gender, so freshness stays one.
  gender <- .gd_arg(gender)
  groups <- if (!is.null(gender)) .gd_groups(.gd_map(data, sep), long$author)
  of_gender <- \(inside) {
    counted <- data.frame(year = years, authorships = per_year(as.numeric(inside), by = long$year),
                          newcomers = per_year(as.numeric(inside & newcomer), by = long$year))
    counted$percent_newcomers <- ifelse(counted$authorships > 0, 100 * counted$newcomers / counted$authorships, NA_real_)
    counted[history, c("newcomers", "percent_newcomers")] <- NA
    counted
  }
  compared <- if (identical(gender, "compared")) .gd_by(groups, of_gender)
  # The women or the men alone: their authorships and the newcomers among them.
  if (.gd_one(gender)) table <- of_gender(groups == gender)
  .bb_result(table, "teams", "authors",
             sprintf("Newcomers and fresh teams, %s to %s", format(min(years)), format(max(years))),
             list(tables = list(gender = compared)))
}

# Survival by the product-limit method, in whole years: the share of `time`
# still running after 1, 2, ... `upto` years, with the limits survfit() gives
# by default (Greenwood's variance on the log scale). `event` is FALSE for a
# time that was still running when it was last seen. The years with nobody at risk are left out.
.ay_survival <- function(time, event, upto, conf_level) {
  years <- seq_len(upto)
  at_risk <- vapply(years, \(t) sum(time >= t), numeric(1))
  exits <- vapply(years, \(t) sum(event & time == t), numeric(1))
  survival <- cumprod(ifelse(at_risk > 0, 1 - exits / at_risk, 1))
  spread <- sqrt(cumsum(ifelse(at_risk > exits, exits / (at_risk * (at_risk - exits)), NA_real_)))
  # The upper tail directly: 1 - (1 - conf_level) / 2 rounds to 1 (z = Inf) for a level very close to 1.
  z <- stats::qnorm((1 - conf_level) / 2, lower.tail = FALSE)
  curve <- data.frame(years = years, at_risk = at_risk, exits = exits, survival = survival,
                      lower = survival * exp(-z * spread), upper = pmin(1, survival * exp(z * spread)))
  # The curve ends where nobody is followed any longer: past it the estimate is not known, not flat.
  curve[at_risk > 0, , drop = FALSE]
}

#' Estimate the survival of author cohorts
#'
#' @description
#' A cohort is the set of authors with a first paper in the same year.
#' `authorship_survival()` estimates the proportion of each cohort still
#' publishing after a given number of years, with the product-limit
#' (Kaplan-Meier) estimator and Greenwood confidence limits. It also gives the
#' percentages of transients and lead authors.
#'
#' @section Estimator:
#' An author enters in the year of the first paper and exits in the year after
#' the last paper. The duration is the last year minus
#' the first year plus one, so an author with papers in a single year has a
#' duration of one year. The survival function is
#' \deqn{S(t) = \prod_{j \le t} \left(1 - \frac{d_j}{r_j}\right),}{S(t) =
#' product over j <= t of (1 - d_j / r_j),}
#' where \eqn{d_j}{d_j} is the number of authors with an exit after \eqn{j}
#' years and \eqn{r_j}{r_j} the number of authors at risk.
#'
#' Authors with a paper in the last `buffer` years are censored at the last
#' year of the data, because a pause and an exit are indistinguishable. A
#' buffer of three years is usual.
#'
#' @section Inference:
#' Confidence limits use the variance of Greenwood on the logarithmic scale,
#' \eqn{S(t) \exp(\pm z \sqrt{V(t)})}{S(t) exp(+/- z sqrt(V(t)))} with
#' \eqn{V(t) = \sum_{j \le t} d_j / (r_j (r_j - d_j))}{V(t) = the sum over j <=
#' t of d_j / (r_j (r_j - d_j))}, and an upper limit of at most 1. The limits
#' are `NA` from the year in which \eqn{S(t) = 0}{S(t) = 0}.
#'
#' The median duration is the first year with \eqn{S(t) \le 0.5}{S(t) <= 0.5}.
#' Its limits are the first years in which the lower and upper confidence
#' limits are at most 0.5. All three are `NA` if this value is not reached.
#'
#' @section Interpretation:
#' Durations refer to the corpus. In a corpus on one topic, they describe
#' entry into the topic and exit from it, and careers are unobserved.
#'
#' A transient is an author with one paper. A lead author is the first or sole
#' author of at least one paper. The gender comparison combines all cohorts
#' and is descriptive, without a test.
#'
#' @section Assumptions:
#' * Censoring is assumed unrelated to exit.
#' * The length of `buffer` is a convention; results under another value show
#'   the sensitivity.
#' * The first cohorts can include authors with papers before the first year of
#'   the data. `burn_in` excludes these cohorts; no established length exists.
#' * Authors are identified by name, without regard to capitals and spacing.
#'   Name variants shorten durations; [author_clean()] unifies variants.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) and a year (`PY`).
#' @param buffer Number of final years in which a last paper is not an exit; a
#'   non-negative integer. Default 3; with 0, every last paper is an exit.
#' @param burn_in Number of initial calendar years whose cohorts are excluded;
#'   a non-negative integer. Default 0.
#' @param transients Whether authors with one paper are included in the
#'   survival estimates; `TRUE` or `FALSE`. Default `TRUE`.
#' @param conf_level Confidence level of the intervals, between 0 and 1.
#'   Default 0.95.
#' @param gender Analysis by gender, from the `gender` column of
#'   [gender_infer()]:
#'   * `NULL` (default): all authors, without gender;
#'   * `"female"`, `"male"`: cohorts of women or men only;
#'   * `"compared"`: all authors, with two further tables by gender.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with two tables, or four with `gender =
#'   "compared"`. `plot()` draws the survival of each cohort; `plot(x, type =
#'   "gender")` draws the survival by gender.
#'
#'   `get_results(x, "cohorts")`, one row per cohort:
#'   * `cohort`, `authors`: year of the first paper and number of authors;
#'   * `percent_transients`, `percent_lead`: percentages of the cohort;
#'   * `followed`: number of authors in the survival estimates;
#'   * `exited`, `active`: numbers of followed authors with an exit and
#'     censored;
#'   * `percent_exited`: percentage of `followed`; `NA` if exits are not yet
#'     observable;
#'   * `median_years`, `median_lower`, `median_upper`: median duration and
#'     limits.
#'
#'   `get_results(x, "survival")`, one row per cohort and duration, for the
#'   years with observable exits:
#'   * `cohort`, `years`: cohort and years since the first paper;
#'   * `at_risk`, `exits`: numbers of authors at risk and with an exit;
#'   * `survival`, `lower`, `upper`: estimate and confidence limits.
#'
#'   The table is absent if no cohort has observable exits.
#'
#'   `get_results(x, "gender")`, one row per gender, all cohorts combined:
#'   `gender` and the columns of `cohorts` from `authors` to `median_upper`,
#'   without `percent_exited`.
#'
#'   `get_results(x, "gender_survival")`, one row per gender and duration:
#'   `gender` and the columns of `survival` without `cohort`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors or years in
#'   the data; no paper with both; no cohort left after `burn_in`; no `gender`
#'   column with `gender`; no author of the requested gender.
#' * Message: first year of the buffer and number of active authors; cohorts
#'   excluded by `burn_in`; number of names repeated on a paper; number of
#'   papers without authors or without a year.
#'
#' @seealso [authorship_turnover()] and [authorship_joiners()] for the authors of
#'   each year; [authorship_trends()] for trends in the author community.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A", "KIM J"),
#'   PY = c(2015, 2016, 2018, 2019, 2024)
#' )
#' stay <- authorship_survival(papers)
#' stay
#' get_results(stay, "survival")
#' authorship_survival(papers, buffer = 1, transients = FALSE)
#' @export
authorship_survival <- function(data, buffer = 3, burn_in = 0, transients = TRUE, conf_level = 0.95, gender = NULL,
                            sep = ";", span = NULL) {
  .bb_whole(buffer, "buffer", least = 0)
  .bb_whole(burn_in, "burn_in", least = 0)
  if (!(isTRUE(transients) || isFALSE(transients))) .bad_input("`transients` must be TRUE or FALSE")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "authorship_survival")
  start <- min(long$year)
  end <- max(long$year)
  code <- match(long$author, unique(long$author))
  career <- data.frame(author = unique(long$author), first = as.vector(tapply(long$year, code, min)),
                       last = as.vector(tapply(long$year, code, max)),
                       papers = tabulate(code),
                       lead = as.vector(rowsum(as.integer(long$position == 1L), code, reorder = TRUE)) > 0L)
  early <- career$first < start + burn_in
  if (all(early)) .bad_input("`burn_in` leaves no cohort: the data covers fewer years")
  if (any(early)) {
    message(sprintf("authorship_survival: the cohorts of %s to %s (%s authors) are left out by `burn_in`", format(start),
                    format(start + burn_in - 1), format(sum(early), big.mark = ",")))
    career <- career[!early, , drop = FALSE]
  }
  gender <- .gd_arg(gender)
  # The women or the men alone: the cohorts are those of that gender.
  if (.gd_one(gender)) {
    career <- career[.gd_groups(.gd_map(data, sep), career$author) == gender, , drop = FALSE]
    if (nrow(career) == 0L) .bad_input(sprintf("no author is %s in `gender`", gender))
  }
  # Leaving is the year after the last paper; a last paper in the buffer is no exit yet.
  career$exited <- career$last <= end - buffer
  career$time <- ifelse(career$exited, career$last - career$first + 1, end - career$first)
  career$followed <- transients | career$papers > 1L
  one <- \(cohort) {
    all_in <- career[career$first == cohort, , drop = FALSE]
    kept <- all_in[all_in$followed, , drop = FALSE]
    # The years in which an exit of this cohort can be seen.
    seen <- end - buffer - cohort + 1
    curve <- if (seen >= 1 && nrow(kept) > 0L) .ay_survival(kept$time, kept$exited, seen, conf_level)
    reached <- \(values) if (is.null(curve)) NA_real_ else curve$years[which(values <= 0.5)[1L]]
    list(row = data.frame(cohort = cohort, authors = nrow(all_in), percent_transients = 100 * mean(all_in$papers == 1L),
                          percent_lead = 100 * mean(all_in$lead), followed = nrow(kept), exited = sum(kept$exited),
                          active = sum(!kept$exited),
                          # Of a cohort too recent for an exit to be seen, nothing is said.
                          percent_exited = if (nrow(kept) > 0L && seen >= 1) 100 * mean(kept$exited) else NA_real_,
                          median_years = reached(curve$survival), median_lower = reached(curve$lower),
                          median_upper = reached(curve$upper)),
         curve = if (!is.null(curve)) cbind(cohort = cohort, curve))
  }
  parts <- lapply(sort(unique(career$first)), one)
  table <- do.call(rbind, lapply(parts, `[[`, "row"))
  survival <- do.call(rbind, lapply(parts, `[[`, "curve"))
  if (!is.null(survival)) rownames(survival) <- NULL
  # By gender: all the cohorts of each together, by the years since each author's first paper.
  compared <- if (identical(gender, "compared")) {
    groups <- .gd_groups(.gd_map(data, sep), career$author)
    longest <- end - buffer - min(career$first) + 1
    pooled <- \(inside) {
      all_in <- career[inside, , drop = FALSE]
      kept <- all_in[all_in$followed, , drop = FALSE]
      curve <- if (longest >= 1 && nrow(kept) > 0L) .ay_survival(kept$time, kept$exited, longest, conf_level)
      reached <- \(values) if (is.null(curve)) NA_real_ else curve$years[which(values <= 0.5)[1L]]
      list(row = data.frame(authors = nrow(all_in), percent_transients = 100 * mean(all_in$papers == 1L),
                            percent_lead = 100 * mean(all_in$lead), followed = nrow(kept), exited = sum(kept$exited),
                            active = sum(!kept$exited), median_years = reached(curve$survival),
                            median_lower = reached(curve$lower), median_upper = reached(curve$upper)),
           curve = curve)
    }
    list(gender = .gd_by(groups, \(inside) pooled(inside)$row),
         gender_survival = .gd_by(groups, \(inside) pooled(inside)$curve %||% data.frame()))
  }
  message(sprintf("authorship_survival: a last paper in %s or later is not an exit (buffer = %s); %s of %s authors are still active",
                  format(end - buffer + 1), format(buffer), format(sum(table$active), big.mark = ","),
                  format(sum(table$followed), big.mark = ",")))
  .bb_result(table, "cohorts", "authors",
             sprintf("Cohorts of authors, %s to %s: %s authors followed", format(min(table$cohort)),
                     format(max(table$cohort)), format(sum(table$followed), big.mark = ",")),
             list(tables = c(list(survival = survival), compared)))
}

# ---- figures --------------------------------------------------------------------

# Lines by year, one per series, told apart by colour, by shape and by line type.
.ay_lines <- function(long, y_title, x_title = NULL) {
  long <- long[!is.na(long$value), , drop = FALSE]
  if (nrow(long) == 0L) .bad_input("this result has no value to plot")
  series <- unique(long$series)
  long$series <- factor(long$series, levels = series)
  ggplot2::ggplot(long, ggplot2::aes(x = .data$x, y = .data$value, colour = .data$series, shape = .data$series,
                                     linetype = .data$series)) +
    ggplot2::geom_line(linewidth = .bb_lw(0.7)) +
    ggplot2::geom_point(size = .bb_lw(2)) +
    ggplot2::scale_colour_manual(values = .bb_palette[seq_along(series)]) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(x = x_title, y = y_title) +
    .bb_theme() +
    .bb_legend_top()
}

# Several columns of a table as series of one figure: `columns` named by their labels.
.ay_series <- function(table, x, columns, scale = 1) {
  do.call(rbind, lapply(names(columns), \(label) {
    data.frame(x = table[[x]], series = label, value = scale * table[[columns[[label]]]], stringsAsFactors = FALSE)
  }))
}

.bb_plot_turnover <- function(table, about) {
  .ay_lines(.ay_series(table, "year", c(Newcomers = "percent_newcomers", Transients = "percent_transients",
                                        Terminators = "percent_terminators", Continuants = "percent_continuants")),
            "% of the authors of the year")
}

.bb_plot_teams <- function(table, about) {
  newcomers <- .ay_series(table, "year", c("Newcomers among authorships" = "percent_newcomers"))
  # Freshness belongs to a team: the table of the women or of the men alone does not have it.
  fresh <- if ("node_freshness" %in% names(table)) {
    .ay_series(table, "year", c("Node freshness" = "node_freshness", "Link freshness" = "link_freshness"), scale = 100)
  }
  .ay_lines(rbind(newcomers, fresh), "%")
}

.bb_plot_alphabetical <- function(table, about) {
  sized <- table[table$authors != "All" & table$authors != "all", , drop = FALSE]
  sized$authors <- as.numeric(sized$authors)
  .ay_lines(.ay_series(sized, "authors", c("In alphabetical order" = "percent_alphabetical",
                                           "Expected by chance" = "percent_by_chance")),
            "% of papers", "Authors of the paper")
}

.bb_plot_positions <- function(table, about) {
  shown <- .bb_plotted(table)
  places <- c(Sole = "sole", First = "first", Middle = "middle", Last = "last")
  long <- do.call(rbind, lapply(names(places), \(label) {
    data.frame(author = shown$author, place = label, papers = shown[[places[[label]]]], stringsAsFactors = FALSE)
  }))
  long$author <- factor(long$author, levels = rev(unique(shown$author)))
  long$place <- factor(long$place, levels = rev(names(places)))
  ggplot2::ggplot(long, ggplot2::aes(x = .data$papers, y = .data$author, fill = .data$place)) +
    ggplot2::geom_col(width = 0.7) +
    ggplot2::scale_fill_manual(values = stats::setNames(.bb_palette[seq_along(places)], names(places)),
                               breaks = names(places)) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, 0.03)), breaks = .bb_whole_breaks(5L)) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 45L)) +
    ggplot2::labs(x = "Papers", y = NULL) +
    .bb_theme() +
    .bb_legend_top() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
}

# One line per cohort, named at its end by the year of the cohort: no colour to read.
.bb_plot_cohorts <- function(table, about) {
  curves <- about$tables$survival
  if (is.null(curves)) .bad_input("no cohort is old enough for an exit to be seen: there is no curve to plot")
  origin <- data.frame(cohort = unique(curves$cohort), years = 0, survival = 1)
  drawn <- rbind(origin, curves[c("cohort", "years", "survival")])
  drawn <- drawn[order(drawn$cohort, drawn$years), ]
  ends <- drawn[!duplicated(drawn$cohort, fromLast = TRUE), , drop = FALSE]
  ggplot2::ggplot(drawn, ggplot2::aes(x = .data$years, y = 100 * .data$survival, group = .data$cohort)) +
    ggplot2::geom_step(colour = .bb_palette[1L], linewidth = .bb_lw(0.5)) +
    # The year hangs under the end of its line, upright: the ends are a year apart, so no two meet.
    ggplot2::geom_text(data = ends, ggplot2::aes(label = .data$cohort, hjust = ifelse(.data$survival < 0.12, -0.15, 1.15)),
                       angle = 90, size = 3) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L), expand = ggplot2::expansion(mult = c(0.01, 0.08))) +
    ggplot2::scale_y_continuous(limits = c(0, 100), expand = ggplot2::expansion(mult = c(0, 0.02))) +
    ggplot2::labs(x = "Years since the first paper", y = "% of the cohort still publishing") +
    .bb_theme()
}
