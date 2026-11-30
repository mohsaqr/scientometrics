# ---- authors: positions, bylines, turnover, teams, cohorts ---------------------
#
# Five verbs on the same reading of the data: one row per author of a paper,
# with the place on the byline, the number of authors and the year. An author
# is a name as it is written in the data; two spellings are two authors, so
# clean_authors() comes first.

# One row per author of a paper, in the order of the byline: `paper` (the row
# of the data), `author`, `position`, `size` (authors of the paper) and, with
# `years`, `year`. Says what is left out, and why.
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
    long$year <- .bb_number(data$PY)[paper]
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

#' The place of authors on the byline
#'
#' @description
#' For each author: the papers, the credit for them under a counting method,
#' and how often the author is the only author, the first, the last or in
#' the middle.
#'
#' @details
#' The first and the last author are read on papers with two authors or
#' more; a paper with one author is `sole`, counted apart. The shares are of
#' the author's papers with two authors or more. `lead` is `TRUE` for an
#' author who is the first or the only author of at least one paper
#' (Milojevic, Radicchi and Walsh, 2018); their further rule for bylines in
#' alphabetical order needs the corresponding author, which the data does
#' not hold, and is not applied. In a field that lists authors
#' alphabetically the place says nothing: see [author_order()] first.
#'
#' `counting` sets the credit. The default, `"flae_normalized"`, is the
#' first-last-author-emphasis described below, divided so that a paper is
#' given away once. `"fractional"` gives each of the `n` authors of a paper
#' `1/n`, which is what the reviews of counting methods recommend
#' (Waltman, 2016). `"full"` gives each author 1.
#' `"first"` and `"last"` give
#' the whole paper to one author. `"harmonic_parabolic"` gives most to
#' the first and the last author and least to the middle of the byline:
#' the author in place `i` of `n` takes
#' `(1 + |n + 1 - 2i|) / (n^2 / 2 + n (1 - D))`, with `D = 0` for an even
#' number of authors and `1 / (2n)` for an odd one (Aziz and Rozing, 2013),
#' which is 3/7, 1/7, 3/7 for three authors. Against the contribution
#' statements of papers in chemical biology it identified the main
#' contributors better than the fractional, harmonic, arithmetic and
#' geometric methods (Sundling, 2023). `"flae_normalized"` is the
#' first-last-author-emphasis of Tscharntke and colleagues (2007): the
#' first author takes all of the paper, the last author half of it, and
#' each author between them `1/n`. As published, the credits of a paper add
#' to more than 1 (2.1 for five authors); here they are divided by their
#' sum (0.476, 0.095, 0.095, 0.095, 0.238 for five authors), so that a
#' paper is given away once. The division is an adaptation, not the
#' published scoring. The methods by
#' position share the paper unequally, and all add to 1 over a paper:
#' `"harmonic"` (`1/i`) and `"position_weighted"`.
#' They are the less settled ones: the choice
#' between them is a judgement, and each puts the last author lowest or
#' near it.
#'
#' The papers are those in the data. On an export about one topic they are
#' the author's papers on that topic, not the author's work.
#'
#' @inheritParams frequencies
#' @param gender `"female"` or `"male"`: the result for the women or the men
#'   alone. `"compared"`: the result for all, with a further table
#'   `x$gender` that sets women, men and the authors left unassigned side
#'   by side. The genders are read from the `gender` of the data, which
#'   [infer_gender()] adds. Default `NULL`: gender is not looked at.
#' @param n How many authors to return, those with most papers first.
#'   Default 20; `Inf` for all.
#' @param counting The credit an author takes for a paper:
#'   `"flae_normalized"` (default), `"fractional"`, `"full"`,
#'   `"harmonic_parabolic"`, `"first"`, `"last"`, `"harmonic"`,
#'   or `"position_weighted"`.
#' @param position_weights For `counting = "position_weighted"`: weights of
#'   your own for the places on the byline, the first author's first. On
#'   each paper they are made to add to 1; the last weight serves every
#'   later place. Default `c(1, 0.8, 0.6, 0.4)`.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$positions`: one row per author, most
#'   papers first (then credit, then name): `author`, `papers`, `credit`
#'   (under `counting`), `sole`, `first`, `last`, `middle`,
#'   `multi_authored`, `percent_first`, `percent_last`, `percent_middle`
#'   (of `multi_authored`; `NA` without any) and `lead`. With `gender = "compared"`,
#'   the table has a `gender` column, and `x$gender` has one row per
#'   gender over all its authors: `authors`, `papers`,
#'   `papers_per_author`, `median_papers`, `credit_per_author`,
#'   `percent_sole` (of its authorships), `percent_first`, `percent_last`,
#'   `percent_middle` (of its authorships on papers with two authors or
#'   more) and `percent_lead` (of its authors).
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `n`, `sep` or
#' weights, or when no paper has an author.
#'
#' @references
#' Aziz, N. A., & Rozing, M. P. (2013). Profit (p)-index: The degree to
#' which authors profit from co-authors. *PLOS ONE*, 8(4), e59814.
#' \doi{10.1371/journal.pone.0059814}
#'
#' Milojevic, S., Radicchi, F., & Walsh, J. P. (2018). Changing demographics
#' of scientific careers: The rise of the temporary workforce. *Proceedings
#' of the National Academy of Sciences*, 115(50), 12616-12623.
#' \doi{10.1073/pnas.1800478115}
#'
#' Sundling, P. (2023). Author contributions and allocation of authorship
#' credit: Testing the validity of different counting methods in the field
#' of chemical biology. *Scientometrics*, 128, 2737-2762.
#' \doi{10.1007/s11192-023-04680-y}
#'
#' Tscharntke, T., Hochberg, M. E., Rand, T. A., Resh, V. H., & Krauss, J.
#' (2007). Author sequence and credit for contributions in multiauthored
#' publications. *PLoS Biology*, 5(1), e18.
#' \doi{10.1371/journal.pbio.0050018}
#'
#' Waltman, L. (2016). A review of the literature on citation impact
#' indicators. *Journal of Informetrics*, 10(2), 365-391.
#' \doi{10.1016/j.joi.2016.02.007}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M;KIM J"),
#'   PY = c(2020, 2021, 2021, 2022)
#' )
#' author_positions(papers)
#' author_positions(papers, counting = "harmonic")
#' @seealso [author_order()], [dominance_factor()], [hindex()]
#' @export
author_positions <- function(data, n = 20,
                      counting = c("flae_normalized", "fractional", "full", "harmonic_parabolic", "first", "last",
                                   "harmonic", "position_weighted"),
                      position_weights = c(1, 0.8, 0.6, 0.4), gender = NULL, sep = ";", span = NULL, remove = NULL) {
  counting <- .ay_counting(counting, eval(formals(author_positions)$counting))
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  .bb_whole(n, "n")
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
      multi <- sum(of$multi_authored)
      data.frame(authors = nrow(of), papers = sum(of$papers), papers_per_author = mean(of$papers),
                 median_papers = stats::median(of$papers), credit_per_author = mean(of$credit),
                 percent_sole = 100 * sum(of$sole) / sum(of$papers), percent_first = 100 * sum(of$first) / multi,
                 percent_last = 100 * sum(of$last) / multi, percent_middle = 100 * sum(of$middle) / multi,
                 percent_lead = 100 * mean(of$lead), stringsAsFactors = FALSE)
    })
  }
  shown <- utils::head(table, n)
  .bb_result(shown, "positions", "authors",
             sprintf("Byline positions, %s counting: %s of %s authors", gsub("_", "-", counting, fixed = TRUE),
                     format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ",")),
             list(tables = list(gender = compared)))
}

#' How often the authors are listed in alphabetical order
#'
#' @description
#' For each number of authors, the papers whose authors are in alphabetical
#' order of family name, beside the share expected by chance. Where authors
#' are listed alphabetically on purpose, the place on the byline says
#' nothing about who did what, so this comes before [author_positions()].
#'
#' @details
#' Authors listed by contribution are still in alphabetical order by chance
#' on one paper in `n!` with `n` authors: half of the papers with two
#' authors, one in six with three (Waltman, 2012). A share far above
#' `percent_by_chance` is the sign of a convention.
#'
#' The family name is read from the name as it is written: after the comma
#' in `Family, Given`, before the initials in `Family G.`, and the last
#' word otherwise. A family name of several words written without a comma
#' (`van der Berg`, two Spanish surnames) is then read by its last word,
#' and a name written family name first without a comma by its given name.
#' Names that are equal in family name are ordered by the given name.
#'
#' `intentional = TRUE` adds an estimate of the share listed alphabetically
#' on purpose: if a share `p` of the papers is ordered on purpose and the
#' rest is in order by chance at the rate `c`, the observed share is
#' `p + (1 - p) c`, so `p = (observed - c) / (1 - c)`. Waltman (2012)
#' makes this correction; his own formula was not checked against this one,
#' which is why it is not in the table by default. It is an estimate and
#' falls below zero where fewer papers are in order than chance gives.
#'
#' @inheritParams frequencies
#' @param intentional Add `percent_intentional`, the estimate of the share
#'   ordered on purpose? Default `FALSE`.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$order`: one row for all papers with
#'   two authors or more (`authors` is `"all"`) and one per number of
#'   authors: `authors`, `papers`, `alphabetical`, `percent_alphabetical`,
#'   `percent_by_chance` and, when asked, `percent_intentional`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `intentional` or
#' `sep`, or when no paper has two authors.
#'
#' @references
#' Waltman, L. (2012). An empirical analysis of the use of alphabetical
#' authorship in scientific publishing. *Journal of Informetrics*, 6(4),
#' 700-711. \doi{10.1016/j.joi.2012.07.008}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("Ada Abel; Bo Chen", "Carl Young; Dan Adams", "Eve Baker; Finn Cole; Gia Dunn"),
#'   PY = 2020:2022
#' )
#' author_order(papers)
#' @seealso [author_positions()]
#' @export
author_order <- function(data, intentional = FALSE, sep = ";", span = NULL) {
  if (!(isTRUE(intentional) || isFALSE(intentional))) .bad_input("`intentional` must be TRUE or FALSE")
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "author_order", years = FALSE)
  long <- long[long$size > 1L, , drop = FALSE]
  if (nrow(long) == 0L) .bad_input("no paper has two authors or more")
  # The order of the names, the same on every system: family name, then given name.
  key <- paste(.au_family(long$author), .au_given(long$author), sep = "\r")
  place <- match(key, sort(unique(key), method = "radix"))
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

#' Authors who arrive, pass through, stay and leave, by year
#'
#' @description
#' The authors of each year in four classes, after Price and Gursey (1975):
#' `newcomers`, who publish for the first time that year and publish again
#' later; `transients`, who publish that year and in no other; `terminators`,
#' who published before and publish for the last time that year; and
#' `continuants`, who published before and publish again later.
#'
#' @details
#' An author is counted once in each year with a paper. "Before" and "later"
#' are any earlier and any later year of the data. The first year cannot
#' tell a newcomer from a continuant, nor the last a terminator from a
#' continuant, so the classes of those two years are `NA`; the years next to
#' them lean the same way, less each year.
#'
#' `window` is the less settled part. With `window = 3`, "before" is the
#' three years before and "later" the three years after, so an author who
#' returns after a longer gap is a newcomer again; the first three and the
#' last three years are then `NA`. Later studies use such windows of
#' different lengths, and Price and Gursey show that the shares move with
#' the rule for gaps. Default `NULL`: no window.
#'
#' The classes describe presence in the data. On an export about one topic,
#' a newcomer is new to the topic, not to science, and a terminator has left
#' the topic.
#'
#' @inheritParams frequencies
#' @param gender `"female"` or `"male"`: the result for the women or the men
#'   alone. `"compared"`: the result for all, with a further table
#'   `x$gender` that sets women, men and the authors left unassigned side
#'   by side. The genders are read from the `gender` of the data, which
#'   [infer_gender()] adds. Default `NULL`: gender is not looked at.
#' @param window How many years before and after count as "before" and
#'   "later". Default `NULL`: all of them.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$turnover`: one row per year with a
#'   paper: `year`, `authors`, `newcomers`, `transients`, `terminators`,
#'   `continuants`, and `percent_newcomers`, `percent_transients`,
#'   `percent_terminators`, `percent_continuants` of the authors of the
#'   year. The classes are `NA` in the years that cannot be classified.
#'   With `gender = "compared"`, `x$gender` has the same columns for each gender and
#'   year.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `window` or `sep`,
#' or when no paper has an author and a year.
#'
#' @references
#' Price, D. de S., & Gursey, S. (1975). Studies in scientometrics I:
#' Transience and continuance in scientific authorship. *Ciencia da
#' Informacao*, 4(1), 27-40.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A"),
#'   PY = c(2020, 2021, 2022, 2023)
#' )
#' author_turnover(papers)
#' @seealso [author_joiners()], [author_survival()]
#' @export
author_turnover <- function(data, window = NULL, gender = NULL, sep = ";", span = NULL) {
  if (!is.null(window)) .bb_whole(window, "window")
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "author_turnover")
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
    counted[paste0("percent_", classes)] <- lapply(classes, \(name) 100 * counted[[name]] / counted$authors)
    counted
  }
  gender <- .gd_arg(gender)
  groups <- if (!is.null(gender)) .gd_groups(.gd_map(data, sep), seen$author)
  # The class of an author is read among all the authors; the count is of all, or of one gender.
  table <- by_year(if (.gd_one(gender)) groups == gender else rep(TRUE, rows))
  compared <- if (identical(gender, "compared")) .gd_by(groups, by_year)
  if (any(unknown)) {
    message(sprintf("author_turnover: %s: too close to the ends of the data to tell the classes apart; they are NA",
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

#' Newcomers and fresh teams, by year
#'
#' @description
#' How far the papers of each year are written by people new to the data,
#' and by people who had not written together before: the newcomers among
#' the authors (Guimera, Uzzi, Spiro and Amaral, 2005) and the freshness of
#' the teams (Zeng, Fan, Di, Wang and Havlin, 2021).
#'
#' @details
#' A newcomer is an author with no paper in an earlier year of the data;
#' the others are incumbents. `percent_newcomers` is the share of the
#' authorships of the year that are a newcomer's (an author with two papers
#' in the first year is counted on both).
#'
#' On a paper with two authors or more, two authors have a prior link when
#' they share a paper in an earlier year. Node freshness is the share of
#' the authors of the paper with no prior link to any other author of it;
#' link freshness is the share of its pairs of authors with no prior link.
#' Both run from 0, a team that has all written together, to 1, a team in
#' which nobody has. `node_freshness` and `link_freshness` are the means
#' over the papers of the year, and `percent_fully_fresh` the papers with
#' node freshness 1.
#'
#' "Earlier" is a strictly earlier year: papers of the same year are not
#' each other's past, since their order within the year is not known. This
#' leans towards fresh.
#'
#' The first year has no past, so its measures are `NA`. `burn_in` sets how
#' many first years are used as history only; the years after them still
#' count authors as new who published before the data starts. On an export
#' about one topic, joint papers outside it are not seen either: freshness
#' and newcomers are overstated, and the level means less than the change
#' over the years.
#'
#' `repeat_links = TRUE` adds `percent_repeat_links`, the pairs with a
#' prior link among all the pairs of the year. Guimera and colleagues name
#' this fraction; whether they divide by all the links or by those between
#' incumbents was not checked, which is why it is not in the table by
#' default.
#'
#' @inheritParams frequencies
#' @param gender `"female"` or `"male"`: the result for the women or the men
#'   alone. `"compared"`: the result for all, with a further table
#'   `x$gender` that sets women, men and the authors left unassigned side
#'   by side. The genders are read from the `gender` of the data, which
#'   [infer_gender()] adds. Default `NULL`: gender is not looked at.
#' @param burn_in How many first years serve as history only, their
#'   measures `NA`. Default 1.
#' @param repeat_links Add `percent_repeat_links`? Default `FALSE`.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$joiners`: one row per year with a
#'   paper: `year`, `papers`, `authorships`, `newcomers`,
#'   `percent_newcomers`, `multi_authored`, `node_freshness`,
#'   `link_freshness`, `percent_fully_fresh` and, when asked,
#'   `percent_repeat_links`. With `gender = "compared"`, `x$gender` has,
#'   for each gender and year, `authorships`, `newcomers` and
#'   `percent_newcomers`; freshness belongs to a team and is not split.
#'   With `gender = "female"` or `"male"` the table is those three
#'   columns for that gender.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `burn_in`,
#' `repeat_links` or `sep`, or when no paper has an author and a year.
#'
#' @references
#' Guimera, R., Uzzi, B., Spiro, J., & Amaral, L. A. N. (2005). Team
#' assembly mechanisms determine collaboration network structure and team
#' performance. *Science*, 308(5722), 697-702.
#' \doi{10.1126/science.1106340}
#'
#' Zeng, A., Fan, Y., Di, Z., Wang, Y., & Havlin, S. (2021). Fresh teams
#' are associated with original and multidisciplinary research. *Nature
#' Human Behaviour*, 5(10), 1314-1322. \doi{10.1038/s41562-021-01084-x}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;LEE A;PARK S", "PARK S;CHO M", "KIM J;CHO M"),
#'   PY = c(2020, 2021, 2021, 2022)
#' )
#' author_joiners(papers)
#' @seealso [author_turnover()], [author_survival()], [collaboration()]
#' @export
author_joiners <- function(data, burn_in = 1, repeat_links = FALSE, gender = NULL, sep = ";", span = NULL) {
  .bb_whole(burn_in, "burn_in", least = 0)
  if (!(isTRUE(repeat_links) || isFALSE(repeat_links))) .bad_input("`repeat_links` must be TRUE or FALSE")
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "author_joiners")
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
    message(sprintf("author_joiners: %s %s as history only; %s NA", paste(years[history], collapse = ", "),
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
# time that was still running when it was last seen.
.ay_survival <- function(time, event, upto, conf_level) {
  years <- seq_len(upto)
  at_risk <- vapply(years, \(t) sum(time >= t), numeric(1))
  exits <- vapply(years, \(t) sum(event & time == t), numeric(1))
  survival <- cumprod(ifelse(at_risk > 0, 1 - exits / at_risk, 1))
  spread <- sqrt(cumsum(ifelse(at_risk > exits, exits / (at_risk * (at_risk - exits)), NA_real_)))
  # The upper tail directly: 1 - (1 - conf_level) / 2 rounds to 1 (z = Inf) for a level very close to 1.
  z <- stats::qnorm((1 - conf_level) / 2, lower.tail = FALSE)
  data.frame(years = years, at_risk = at_risk, exits = exits, survival = survival,
             lower = survival * exp(-z * spread), upper = pmin(1, survival * exp(z * spread)))
}

#' Cohorts of authors and how long they stay
#'
#' @description
#' The authors grouped by the year of their first paper, and for each
#' cohort: how many publish once and never again, how many ever lead a
#' paper, how many have stopped, and the share still publishing after each
#' number of years.
#'
#' @details
#' An author enters in the year of the first paper and leaves the year
#' after the last one (Kwiek and Szymula, 2024), so an author with papers
#' in one year only stays one year. An author whose last paper falls in the
#' last `buffer` years of the data is not counted as having left: a pause
#' cannot yet be told from an exit. Three years is the usual choice
#' (Milojevic, Radicchi and Walsh, 2018); it is a choice, and the result
#' should be checked under another. Those authors are followed to the end
#' of the data and counted as `active`.
#'
#' The share still publishing is the product-limit (Kaplan-Meier) estimate
#' with Greenwood's confidence limits on the log scale; it is given for the
#' years in which an exit can be seen, which for a recent cohort is few or
#' none. `median_years` is the first year by which half the cohort has
#' left, `NA` when that is not reached; it is not extrapolated.
#'
#' A transient is an author with one paper. `transients = FALSE` follows
#' only the authors with two papers or more, as Milojevic and colleagues
#' also report. `percent_lead` is the share of the cohort who are the first
#' or the only author of at least one paper.
#'
#' The first cohorts hold authors who published before the data starts;
#' `burn_in` leaves out the cohorts of that many first years. No source
#' gives a length for it. On an export about one topic all of this is
#' about the topic: entering it, staying in it, leaving it. It does not
#' measure careers.
#'
#' @inheritParams frequencies
#' @param gender `"female"` or `"male"`: the result for the women or the men
#'   alone. `"compared"`: the result for all, with a further table
#'   `x$gender` that sets women, men and the authors left unassigned side
#'   by side. The genders are read from the `gender` of the data, which
#'   [infer_gender()] adds. Default `NULL`: gender is not looked at.
#' @param buffer The last years of the data in which a last paper is not
#'   taken as an exit. Default 3.
#' @param burn_in How many first years have their cohorts left out.
#'   Default 0: none.
#' @param transients Follow the authors with one paper too? Default `TRUE`.
#' @param conf_level The confidence level of the limits. Default 0.95.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$cohorts`: one row per cohort:
#'   `cohort` (the year of the first paper), `authors`,
#'   `percent_transients`, `percent_lead`, `followed`, `exited`, `active`,
#'   `percent_exited` (of `followed`; `NA` for a cohort too recent for an
#'   exit to be seen), `median_years`, `median_lower` and
#'   `median_upper`. `x$survival` gives one row
#'   per cohort and year since the first paper: `cohort`, `years`,
#'   `at_risk`, `exits`, `survival`, `lower` and `upper`. With
#'   `gender = "compared"`, `x$gender` has one row per gender, all its cohorts together
#'   (`authors`, `percent_transients`, `percent_lead`, `followed`,
#'   `exited`, `active`, `median_years` and its limits), and
#'   `x$gender_survival` the share still publishing by gender and years
#'   since the first paper.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `buffer`, `burn_in`,
#' `transients`, `conf_level` or `sep`, when no paper has an author and a
#' year, and when `burn_in` leaves no cohort.
#'
#' @references
#' Kwiek, M., & Szymula, L. (2024). Quantifying attrition in science: A
#' cohort-based, longitudinal study of scientists in 38 OECD countries.
#' *Higher Education*. \doi{10.1007/s10734-024-01284-0}
#'
#' Milojevic, S., Radicchi, F., & Walsh, J. P. (2018). Changing demographics
#' of scientific careers: The rise of the temporary workforce. *Proceedings
#' of the National Academy of Sciences*, 115(50), 12616-12623.
#' \doi{10.1073/pnas.1800478115}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A", "KIM J"),
#'   PY = c(2015, 2016, 2018, 2019, 2024)
#' )
#' stay <- author_survival(papers)
#' stay
#' stay$survival
#' @seealso [author_turnover()], [author_joiners()]
#' @export
author_survival <- function(data, buffer = 3, burn_in = 0, transients = TRUE, conf_level = 0.95, gender = NULL,
                            sep = ";", span = NULL) {
  .bb_whole(buffer, "buffer", least = 0)
  .bb_whole(burn_in, "burn_in", least = 0)
  if (!(isTRUE(transients) || isFALSE(transients))) .bad_input("`transients` must be TRUE or FALSE")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  data <- .bb_span(.bb_check(data), span)
  long <- .ay_long(data, sep, "author_survival")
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
    message(sprintf("author_survival: the cohorts of %s to %s (%s authors) are left out by `burn_in`", format(start),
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
  message(sprintf("author_survival: a last paper in %s or later is not an exit (buffer = %s); %s of %s authors are still active",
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
  table$node <- 100 * table$node_freshness
  table$link <- 100 * table$link_freshness
  .ay_lines(.ay_series(table, "year", c("Newcomers among authorships" = "percent_newcomers", "Node freshness" = "node",
                                        "Link freshness" = "link")), "%")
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
