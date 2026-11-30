# ---- the cited references as a population: age, turnover, survival, trajectories -----
#
# The references of a corpus read as one row per citing paper and cited work. A
# cited work is known by a key read from the reference text (see .rf_work()). The
# demography of the cited works (newcomers, transients, leavers, continuants and
# their survival) transfers to references the method Price and Gursey (1975)
# defined for authors: no published work applies it to references.

# The key of a cited work. "work": the family name of the first author, the year
# and the first page; without a page, the first 40 letters of the text after the
# authors. "text": the whole reference, in capitals, its letters and digits only.
.rf_work <- function(parsed, identity) {
  if (identity == "text") return(.rf_letters(parsed$reference))
  family <- parsed$family
  family[!nzchar(family)] <- NA_character_
  tail_key <- ifelse(!is.na(parsed$page), paste0("P", parsed$page), paste0("T", parsed$title_start))
  key <- paste(family, parsed$year, tail_key, sep = "|")
  open <- is.na(family) | is.na(parsed$year)
  key[open] <- .rf_letters(parsed$reference[open])
  # A reference with no letters besides its year ("(2019)", which Scopus writes for some references) names no
  # work: it has no key, and counts in the ages but not as a work.
  key[!grepl("[A-Z]{3}", gsub("[0-9]", "", .rf_letters(parsed$reference)))] <- NA_character_
  key
}

# The rows that name a work.
.rf_named <- function(long) long[!is.na(long$work), , drop = FALSE]

# One row for each cited work in each citing paper: `paper` (the row of the data), `citing_year`,
# `reference` (as written), `cited_year`, `work` (the key). A work cited twice in one paper counts once.
.rf_long <- function(data, identity, sep, caller, cores = 1) {
  # A table made by reference_table() is taken as it is.
  if (inherits(data, "scientometrics_result") && identical(attr(data, "describe")$kind, "reference_table")) {
    return(unclass(data)$references)
  }
  .bb_needs(data, c("CR", "PY"))
  .bb_one_string(sep, "sep")
  pieces <- .ct_split(data$CR, sep)
  if (nrow(pieces) == 0L) .bad_input("no paper has a reference")
  pieces$citing_year <- .bb_number(data$PY)[pieces$paper]
  undated <- is.na(pieces$citing_year)
  if (any(undated)) {
    message(sprintf("%s: %s references of papers without a year are left out", caller,
                    format(sum(undated), big.mark = ",")))
    pieces <- pieces[!undated, , drop = FALSE]
  }
  # Each distinct reference text is read once; with several cores, in as many parts at once.
  texts <- unique(pieces$reference)
  chunks <- split(seq_along(texts), ceiling(seq_along(texts) / ceiling(length(texts) / max(1, cores))))
  read <- .bb_parallel(chunks, \(rows) {
    parsed <- .rf_parse(texts[rows])
    list(year = parsed$year, work = .rf_work(parsed, identity))
  }, min(cores, length(chunks)))
  at <- match(pieces$reference, texts)
  pieces$cited_year <- unlist(lapply(read, `[[`, "year"), use.names = FALSE)[at]
  pieces$work <- unlist(lapply(read, `[[`, "work"), use.names = FALSE)[at]
  repeated <- duplicated(pieces[c("paper", "work")]) & !is.na(pieces$work)
  pieces <- pieces[!repeated, , drop = FALSE]
  rownames(pieces) <- NULL
  message(sprintf("%s: %s references in %s papers; %s distinct cited works (identity \"%s\"); %s references without a year; %s that name no work (no letters but a year)%s",
                  caller, format(nrow(pieces), big.mark = ","), format(length(unique(pieces$paper)), big.mark = ","),
                  format(length(unique(stats::na.omit(pieces$work))), big.mark = ","), identity,
                  format(sum(is.na(pieces$cited_year)), big.mark = ","), format(sum(is.na(pieces$work)), big.mark = ","),
                  if (any(repeated)) sprintf("; %s repeats of a work in one paper counted once", format(sum(repeated), big.mark = ",")) else ""))
  pieces
}

#' The table of references of a corpus, read once
#'
#' @description
#' Reads the references of every paper into one table, one row per citing
#' paper and cited work, with the year of each and the key that tells cited
#' works apart. Every `reference_` function takes this table in place of the
#' papers, so that a large corpus is read once for all of them.
#'
#' @details
#' A cited work is known by `identity`: `"work"` (default), its first
#' author's family name, its year and its first page, or without a page the
#' first 40 letters of the text after the authors; `"text"`, its whole text
#' in capitals, letters and digits only. A work written twice in one paper
#' counts once there. A reference without a year in brackets keeps its
#' place but has no `cited_year`. A reference with no letters besides its
#' year ("(2019)", which Scopus writes for some references) names no work:
#' its `work` is `NA`; it counts in the ages and not as a work. References whose authors Scopus separated
#' by ";" are repaired when they are read ([read_data()]).
#'
#' @inheritParams frequencies
#' @param identity How a cited work is known: `"work"` or `"text"`.
#' @param cores How many parts of the references are read at the same time.
#'   Default 1.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$references`:
#'   one row per citing paper and cited work: `paper` (the row of the data),
#'   `reference` (as written), `citing_year`, `cited_year`, `work` (the
#'   key).
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no paper has
#' a reference.
#'
#' @examples
#' papers <- data.frame(CR = c("Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'                             "Lee A., T1, J, 1, pp. 1-9, (2001)"), PY = c(2010, 2011))
#' cited <- reference_table(papers)
#' cited$references
#' reference_age(cited)
#' @seealso [reference_age()], [reference_turnover()], [reference_survival()]
#' @export
reference_table <- function(data, identity = c("work", "text"), cores = 1, sep = ";", span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  .bb_whole(cores, "cores")
  data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_table", cores)
  .bb_result(long, "reference_table", "references",
             sprintf("%s references to %s cited works, identity \"%s\"", format(nrow(long), big.mark = ","),
                     format(length(unique(long$work)), big.mark = ","), identity), list(identity = identity))
}

.rf_identity <- function(identity) {
  if (!(is.character(identity) && length(identity) == 1L && identity %in% c("work", "text"))) {
    .bad_input("`identity` must be \"work\" or \"text\"")
  }
  identity
}

# How often each pair of values occurs: the distinct pairs of `a` and `b`, sorted, with their count `n`.
# One sort of the pairs and the lengths of their runs, where aggregate() makes a group for every pair.
.rf_pairs_count <- function(a, b) {
  ordered <- order(a, b, method = "radix")
  a <- a[ordered]
  b <- b[ordered]
  starts <- c(TRUE, a[-1L] != a[-length(a)] | b[-1L] != b[-length(b)])
  starts[is.na(starts)] <- TRUE
  first <- which(starts)
  data.frame(a = a[first], b = b[first], n = diff(c(first, length(a) + 1L)), stringsAsFactors = FALSE)
}

# How often each work is cited in each citing year: `work`, `citing_year`, `papers`.
.rf_by_year <- function(long) {
  counted <- .rf_pairs_count(long$work, long$citing_year)
  data.frame(work = counted$a, citing_year = counted$b, papers = counted$n, stringsAsFactors = FALSE)
}

# The most frequent value of `b` for each `a` (the first in sort order among equals), for the `a` in `only`.
.rf_mode_of <- function(a, b, only) {
  inside <- a %in% only
  counted <- .rf_pairs_count(a[inside], b[inside])
  counted <- counted[order(counted$a, -counted$n, counted$b, method = "radix"), , drop = FALSE]
  counted <- counted[!duplicated(counted$a), , drop = FALSE]
  stats::setNames(counted$b, counted$a)
}

#' The age of the references
#'
#' @description
#' How old the works a corpus cites are, citing year by citing year: the
#' mean and median age of the references, the share that is recent (Price's
#' index) and the share that is old.
#'
#' @details
#' The age of a reference is the year of the citing paper minus the year of
#' the cited work, read from the reference ("(2001)"). A reference without a
#' year is left out of the ages. Ages below 0 (a work cited before its year,
#' mostly a misread year) and above `window` (Larivière, Archambault and
#' Gingras, 2008, used 100 years) are left out and counted.
#'
#' * `median_age` is the median age of the references made in the year:
#'   the citing half-life (as R's `median()` takes it: the mean of the two
#'   middle ages when their number is even).
#' * `price_index` is the share of references at most `recent` years old.
#'   Price (1970) wrote "the last five years"; whether that is age 0 to 4 or
#'   0 to 5 is ambiguous in the literature, so `recent` sets it. Default 5.
#' * `percent_old` is the share at least `old` years old (Verstak and
#'   colleagues, 2014, used 10).
#'
#' In a growing literature references are younger only because there is
#' more recent work to cite: these are synchronous measures and are not
#' corrected for growth. Before about 1970 Scopus holds few reference lists.
#'
#' @inheritParams frequencies
#' @param data A bibliography, or the table of [reference_table()], which
#'   is read once for every `reference_` function.
#' @param recent The age up to which a reference counts as recent, for
#'   `price_index`. Default 5.
#' @param old The age from which a reference counts as old. Default 10.
#' @param window The largest age counted. Default 100.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$ages`: one row
#'   per citing year: `year`, `papers` (with references), `references`,
#'   `dated` (references with an age in the window), `mean_age`,
#'   `median_age`, `price_index`, `percent_old`. `x$papers`: one row per
#'   citing paper with an aged reference: `paper` (the row of the data),
#'   `year`, `references`, `mean_age`, `sd_age` (the sample standard
#'   deviation) and `cov_age` (`sd_age / mean_age`; Mukherjee and colleagues,
#'   2017).
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no paper has
#' a reference.
#'
#' @references
#' Larivière, V., Archambault, É., & Gingras, Y. (2008). Long-term variations
#' in the aging of scientific literature: From exponential growth to
#' steady-state science (1900-2004). *Journal of the American Society for
#' Information Science and Technology*, 59(2), 288-296.
#' \doi{10.1002/asi.20744}
#'
#' Mukherjee, S., Romero, D. M., Jones, B., & Uzzi, B. (2017). The nearly
#' universal link between the age of past knowledge and tomorrow's
#' breakthroughs in science and technology: The hotspot. *Science
#' Advances*, 3(4), e1601315. \doi{10.1126/sciadv.1601315}
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("Lee A., A title, J X, 1, pp. 1-9, (2001); Kim J., Another, J Y, 2, pp. 3-4, (2010)",
#'          "Lee A., A title, J X, 1, pp. 1-9, (2001)"),
#'   PY = c(2015, 2020)
#' )
#' aged <- reference_age(papers)
#' aged$ages
#' @seealso [reference_turnover()], [reference_years()]
#' @export
reference_age <- function(data, recent = 5, old = 10, window = 100, identity = c("work", "text"), sep = ";",
                          span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  .bb_whole(recent, "recent", least = 0)
  .bb_whole(old, "old", least = 1)
  .bb_whole(window, "window")
  if (!inherits(data, "scientometrics_result")) data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_age")
  long$age <- long$citing_year - long$cited_year
  outside <- !is.na(long$age) & (long$age < 0 | long$age > window)
  if (any(outside)) {
    message(sprintf("reference_age: %s references with an age below 0 or above %s are left out of the ages",
                    format(sum(outside), big.mark = ","), format(window)))
  }
  aged <- long[!is.na(long$age) & !outside, , drop = FALSE]
  years <- sort(unique(long$citing_year))
  by_year <- \(values, of, what) vapply(years, \(y) { v <- values[of == y]; if (length(v)) what(v) else NA_real_ }, numeric(1))
  ages <- data.frame(year = years,
                     papers = by_year(long$paper, long$citing_year, \(v) length(unique(v))),
                     references = by_year(long$paper, long$citing_year, length),
                     dated = vapply(years, \(y) sum(aged$citing_year == y), numeric(1)),
                     mean_age = by_year(aged$age, aged$citing_year, mean),
                     median_age = by_year(aged$age, aged$citing_year, stats::median),
                     price_index = by_year(aged$age, aged$citing_year, \(v) 100 * mean(v <= recent)),
                     percent_old = by_year(aged$age, aged$citing_year, \(v) 100 * mean(v >= old)))
  per_paper <- split(aged$age, aged$paper)
  papers <- data.frame(paper = as.integer(names(per_paper)),
                       year = aged$citing_year[match(as.integer(names(per_paper)), aged$paper)],
                       references = lengths(per_paper),
                       mean_age = vapply(per_paper, mean, numeric(1)),
                       sd_age = vapply(per_paper, \(v) if (length(v) > 1L) stats::sd(v) else NA_real_, numeric(1)))
  papers$cov_age <- ifelse(papers$mean_age > 0, papers$sd_age / papers$mean_age, NA_real_)
  rownames(papers) <- NULL
  .bb_result(ages, "reference_ages", "references",
             sprintf("Age of the references, %s to %s; recent: %s years or less", format(min(years)), format(max(years)),
                     format(recent)),
             list(tables = list(papers = papers)))
}

# The class of each unit in each year it appears (as author_turnover() reads authors): `newcomer` (first
# year, seen later), `transient` (one year only), `terminator` (seen before, not after), `continuant`.
.rf_demography <- function(unit, year, window) {
  seen <- unique(data.frame(unit = unit, year = year, stringsAsFactors = FALSE))
  seen <- seen[order(seen$unit, seen$year, method = "radix"), , drop = FALSE]
  rows <- nrow(seen)
  same <- seen$unit[-1L] == seen$unit[-rows]
  gap <- diff(seen$year)
  reach <- window %||% Inf
  before <- c(FALSE, same & gap <= reach)
  after <- c(same & gap <= reach, FALSE)
  seen$class <- ifelse(before, ifelse(after, "continuants", "terminators"), ifelse(after, "newcomers", "transients"))
  seen
}

#' The turnover of the cited works, year by year
#'
#' @description
#' How the set of works a corpus cites changes from one citing year to the
#' next: the works cited for the first time, cited in one year only, cited
#' for the last time, and cited before and after; how much of a year's
#' cited works the next year cites again; and how stable the most cited
#' works are.
#'
#' @details
#' A cited work is in four classes in each citing year, as authors are in
#' [author_turnover()] (Price and Gursey, 1975): `newcomers`, cited that
#' year for the first time and again later; `transients`, cited that year
#' and in no other; `terminators`, cited before and for the last time that
#' year; `continuants`, cited before and again later. This transfers to
#' references a method defined for authors: no published work applies it
#' to cited works. The first and the last citing year cannot tell the
#' classes apart and are `NA`; with `window`, "before" and "later" reach
#' that many years only.
#'
#' * `retention` is the share of the previous year's distinct cited works
#'   that are cited again this year (the successive knowledge inheritance of
#'   Zhou, Dong and Xia, 2023).
#' * `jaccard` is the overlap of the two years' sets of cited works (the
#'   stability index of Small, 1977, here over all works, not a core).
#' * `top_rank_correlation` is the Spearman correlation of the citation
#'   counts, in this year and the next, of the `top` works most cited this
#'   year (Chu and Evans, 2021).
#'
#' All of these depend on the size of the citing literature: a larger year
#' cites more works and retains more of them (Zhou and colleagues show it).
#' A work written two ways counts as two works, which inflates the
#' transients: clean the references first ([clean_references()]).
#'
#' @inheritParams reference_age
#' @param window How many years before and after count as "before" and
#'   "later". Default `NULL`: all of them.
#' @param top How many of the most cited works of a year enter
#'   `top_rank_correlation`. Default 50.
#' @param identity How a cited work is known: `"work"` (default), by its
#'   first author's family name, its year and its first page (without a
#'   page, the start of its title); `"text"`, by its whole text.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$turnover`: one
#'   row per citing year: `year`, `works` (distinct cited works),
#'   `newcomers`, `transients`, `terminators`, `continuants` and their
#'   `percent_` shares of `works`, `retention`, `jaccard`,
#'   `top_rank_correlation`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no paper has
#' a reference.
#'
#' @references
#' Price, D. de S., & Gursey, S. (1975). Studies in scientometrics I:
#' Transience and continuance in scientific authorship. *Ciencia da
#' Informacao*, 4(1), 27-40.
#'
#' Zhou, H., Dong, K., & Xia, Y. (2023). Knowledge inheritance in
#' disciplines: Quantifying the successive and distant reuse of references.
#' *Journal of the Association for Information Science and Technology*,
#' 74(13), 1515-1531. \doi{10.1002/asi.24833}
#'
#' Chu, J. S. G., & Evans, J. A. (2021). Slowed canonical progress in large
#' fields of science. *Proceedings of the National Academy of Sciences*,
#' 118(41), e2021636118. \doi{10.1073/pnas.2021636118}
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("Lee A., T1, J, 1, pp. 1-9, (2001)", "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'          "Kim J., T2, J, 2, pp. 3-4, (2005)", "Park S., T3, J, 3, pp. 5-6, (2008)"),
#'   PY = 2010:2013
#' )
#' reference_turnover(papers)
#' @seealso [reference_survival()], [author_turnover()]
#' @export
reference_turnover <- function(data, window = NULL, top = 50, identity = c("work", "text"), sep = ";", span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  if (!is.null(window)) .bb_whole(window, "window")
  .bb_whole(top, "top", least = 2)
  if (!inherits(data, "scientometrics_result")) data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_turnover")
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  seen <- .rf_demography(long$work, long$citing_year, window)
  years <- sort(unique(seen$year))
  classes <- c("newcomers", "transients", "terminators", "continuants")
  counts <- unclass(table(factor(seen$year, levels = years), factor(seen$class, levels = classes)))
  edge <- window %||% 1
  unknown <- years < min(years) + edge | years > max(years) - edge
  counts[unknown, ] <- NA
  works <- as.vector(table(factor(seen$year, levels = years)))
  table <- data.frame(year = years, works = works, counts, stringsAsFactors = FALSE, row.names = NULL)
  table[paste0("percent_", classes)] <- lapply(classes, \(name) 100 * table[[name]] / table$works)
  sets <- split(seen$unit, factor(seen$year, levels = years))
  # Each year against the year before it; the first year has none.
  previous <- c(list(NULL), sets[-length(sets)])
  table$retention <- vapply(seq_along(sets), \(i) if (is.null(previous[[i]])) NA_real_ else
    100 * mean(previous[[i]] %in% sets[[i]]), numeric(1))
  table$jaccard <- vapply(seq_along(sets), \(i) if (is.null(previous[[i]])) NA_real_ else
    length(intersect(previous[[i]], sets[[i]])) / length(union(previous[[i]], sets[[i]])), numeric(1))
  counted <- .rf_by_year(long)
  by_year <- split(counted, factor(counted$citing_year, levels = years))
  # The top works of each year, ranked by their counts this year and next.
  table$top_rank_correlation <- vapply(seq_along(by_year), \(i) {
    if (i == length(by_year)) return(NA_real_)
    this <- by_year[[i]]
    this <- this[order(-this$papers, this$work, method = "radix"), , drop = FALSE]
    leaders <- utils::head(this, top)
    if (nrow(leaders) < 3L) return(NA_real_)
    nxt <- by_year[[i + 1L]]
    later <- nxt$papers[match(leaders$work, nxt$work)]
    later[is.na(later)] <- 0
    if (stats::sd(leaders$papers) == 0 || stats::sd(later) == 0) return(NA_real_)
    stats::cor(leaders$papers, later, method = "spearman")
  }, numeric(1))
  if (any(unknown)) {
    message(sprintf("reference_turnover: %s: too close to the ends of the data to tell the classes apart; they are NA",
                    paste(years[unknown], collapse = ", ")))
  }
  .bb_result(table, "reference_turnover", "references",
             sprintf("Turnover of the cited works, %s to %s", format(min(years)), format(max(years))))
}

#' How long cited works go on being cited
#'
#' @description
#' The cited works grouped by the year they are first cited in the corpus,
#' and for each group how many are cited in one year only, how many stop
#' being cited, and the share still cited after each number of years.
#'
#' @details
#' A work enters in the first year a paper of the corpus cites it and leaves
#' the year after the last. A work last cited in the final `buffer` years of
#' the data is not counted as having left: a pause cannot yet be told from
#' an end. The share still cited is the product-limit (Kaplan-Meier)
#' estimate with Greenwood's limits on the log scale, as in
#' [author_survival()]. This is the author method of Milojevic, Radicchi and
#' Walsh (2018) transferred to cited works; no published work applies
#' survival analysis to the last citation of cited works, and the event, no
#' citation in the corpus after a year, is a choice.
#'
#' The citations are those of the corpus alone: a work no longer cited here
#' may be cited elsewhere. A growing corpus cites more works each year, so
#' survival rises with growth.
#'
#' @inheritParams reference_turnover
#' @param buffer The last years of the data in which a last citation is not
#'   taken as an end. Default 3.
#' @param min_citations The fewest citing papers a work needs to be
#'   followed. Default 1: every cited work.
#' @param conf_level The confidence level of the limits. Default 0.95.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$cohorts`: one
#'   row per first citing year: `cohort`, `works`, `percent_once` (cited in
#'   one year only), `followed`, `ended`, `still_cited`, `percent_ended`,
#'   `median_years`, `median_lower`, `median_upper`. `x$survival`: one row
#'   per cohort and year since the first citation: `cohort`, `years`,
#'   `at_risk`, `exits`, `survival`, `lower`, `upper`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no paper has
#' a reference.
#'
#' @references
#' Milojevic, S., Radicchi, F., & Walsh, J. P. (2018). Changing demographics
#' of scientific careers: The rise of the temporary workforce. *Proceedings
#' of the National Academy of Sciences*, 115(50), 12616-12623.
#' \doi{10.1073/pnas.1800478115}
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("Lee A., T1, J, 1, pp. 1-9, (2001)", "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'          "Kim J., T2, J, 2, pp. 3-4, (2005)", "Park S., T3, J, 3, pp. 5-6, (2008)"),
#'   PY = c(2010, 2011, 2012, 2020)
#' )
#' lasting <- reference_survival(papers)
#' lasting$cohorts
#' @seealso [reference_turnover()], [author_survival()]
#' @export
reference_survival <- function(data, buffer = 3, min_citations = 1, conf_level = 0.95, identity = c("work", "text"),
                               sep = ";", span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  .bb_whole(buffer, "buffer", least = 0)
  .bb_whole(min_citations, "min_citations")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  if (!inherits(data, "scientometrics_result")) data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_survival")
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  end <- max(long$citing_year)
  code <- match(long$work, unique(long$work))
  life <- data.frame(first = as.vector(tapply(long$citing_year, code, min)),
                     last = as.vector(tapply(long$citing_year, code, max)),
                     citations = tabulate(code),
                     years_cited = as.vector(tapply(long$citing_year, code, \(y) length(unique(y)))))
  few <- life$citations < min_citations
  if (any(few)) {
    message(sprintf("reference_survival: %s of %s works cited by fewer than %s papers are not followed",
                    format(sum(few), big.mark = ","), format(nrow(life), big.mark = ","), format(min_citations)))
  }
  life$followed <- !few
  life$ended <- life$last <= end - buffer
  life$time <- ifelse(life$ended, life$last - life$first + 1, end - life$first)
  one <- \(cohort) {
    all_in <- life[life$first == cohort, , drop = FALSE]
    kept <- all_in[all_in$followed, , drop = FALSE]
    seen <- end - buffer - cohort + 1
    curve <- if (seen >= 1 && nrow(kept) > 0L) .ay_survival(kept$time, kept$ended, seen, conf_level)
    reached <- \(values) if (is.null(curve)) NA_real_ else curve$years[which(values <= 0.5)[1L]]
    list(row = data.frame(cohort = cohort, works = nrow(all_in), percent_once = 100 * mean(all_in$years_cited == 1L),
                          followed = nrow(kept), ended = sum(kept$ended), still_cited = sum(!kept$ended),
                          percent_ended = if (nrow(kept) > 0L && seen >= 1) 100 * mean(kept$ended) else NA_real_,
                          median_years = reached(curve$survival), median_lower = reached(curve$lower),
                          median_upper = reached(curve$upper)),
         curve = if (!is.null(curve)) cbind(cohort = cohort, curve))
  }
  parts <- lapply(sort(unique(life$first)), one)
  cohorts <- do.call(rbind, lapply(parts, `[[`, "row"))
  survival <- do.call(rbind, lapply(parts, `[[`, "curve"))
  if (!is.null(survival)) rownames(survival) <- NULL
  message(sprintf("reference_survival: a last citation in %s or later is not an end (buffer = %s)", format(end - buffer + 1),
                  format(buffer)))
  .bb_result(cohorts, "reference_cohorts", "references",
             sprintf("Cohorts of cited works by first citing year, %s to %s", format(min(cohorts$cohort)),
                     format(max(cohorts$cohort))),
             list(tables = list(survival = survival)))
}

# The beauty coefficient and the awakening time of Ke, Ferrara, Radicchi and Flammini (2015), from the
# citations c of a work in the years t = 0, 1, ..., T after its year.
.rf_beauty <- function(c) {
  t_m <- which.max(c) - 1L
  if (t_m == 0L) return(c(beauty = 0, awakening = 0))
  t <- 0:t_m
  c0 <- c[1L]
  cm <- c[t_m + 1L]
  line <- (cm - c0) / t_m * t + c0
  beauty <- sum((line - c[t + 1L]) / pmax(1, c[t + 1L]))
  distance <- abs((cm - c0) * t - t_m * c[t + 1L] + t_m * c0) / sqrt((cm - c0)^2 + t_m^2)
  c(beauty = beauty, awakening = t[which.max(distance)])
}

# The four sequence types of CRExplorer (Thor and colleagues, 2018) from a work's codes in the citing years
# from its year on: "+" above, "-" below, "0" about the expected count of its cited-year cohort.
.rf_types <- function(codes) {
  n <- length(codes)
  first3 <- utils::head(codes, 3L)
  later3 <- if (n > 3L) codes[-(1:3)] else character()
  types <- c(
    sleeping_beauty = sum(first3 == "-") >= 2L && any(later3 == "+"),
    constant_performer = n > 2L && mean(codes != "-") > 0.8,
    hot_paper = sum(first3 == "+") >= 2L,
    life_cycle = n > 6L && sum(utils::head(codes, 4L) != "+") >= 2L && sum(codes[-(1:4)] == "+") >= 2L &&
      all(utils::tail(codes, 3L) != "+"))
  if (any(types)) paste(names(types)[types], collapse = " + ") else "none"
}

#' The citation trajectories of the most cited works
#'
#' @description
#' For the works the corpus cites most: how often they are cited each year,
#' when they peak, whether they were recognised late (the beauty coefficient
#' of sleeping beauties), and the type of their trajectory.
#'
#' @details
#' For each work, `t` is the citing year minus the work's year. Its
#' citations in year `t` are the papers of the corpus citing it that year.
#'
#' * `peak_year`, `peak_citations` and `years_to_peak`.
#' * `beauty` is the beauty coefficient B of Ke, Ferrara, Radicchi and
#'   Flammini (2015): over the years up to the peak, the distance of the
#'   citations below the straight line from the first year to the peak, each
#'   year divided by `max(1, citations)`. B is 0 for a work that peaks in its
#'   first year or grows in a straight line, larger the longer it slept.
#'   `awakening_year` is the year farthest below that line. Citations made
#'   before the corpus begins are not seen, and a peak in the last years is
#'   cut off by the end of the data.
#' * `type` follows the sequence analysis of CRExplorer (Thor and colleagues,
#'   2018): among the works of the same year cited by at least
#'   `min_citations` papers, the expected count of a work in a citing year
#'   is its row total times the year's column total over the grand total,
#'   and `z = (observed - expected) / sqrt(expected)` is coded `+` above 1,
#'   `-` below -1, `0` otherwise, over the citing years from the work's
#'   year. A sleeping beauty is `-` in two of the first three years and `+`
#'   at least once after; a constant performer is not `-` in more than 80%
#'   of the years; a hot paper is `+` in two of the first three years; a life
#'   cycle is not `+` in two of the first four years, `+` in at least two of
#'   the later years and not `+` in the last three. A work can have several
#'   types. The first three years are those from the work's year, whatever
#'   the corpus covers. Unlike bibliometrix, a work needs `min_citations`
#'   citations to be typed at all.
#'
#' @inheritParams reference_turnover
#' @param n How many of the most cited works. Default 20.
#' @param min_citations The fewest citing papers a work needs to be typed
#'   and to enter the expected counts of its year. Default 10.
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$trajectories`: one row per work, most cited first: `reference` (the
#'   most frequent text of the work), `cited_year`, `citations`,
#'   `first_cited`, `last_cited`, `peak_year`, `peak_citations`,
#'   `years_to_peak`, `beauty`, `awakening_year`, `sequence` (the codes, from
#'   the work's year), `type` and `work` (the key of the work). `x$counts`: one row per work and citing
#'   year: `work`, `citing_year`, `citations`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no paper has
#' a dated reference.
#'
#' @references
#' Ke, Q., Ferrara, E., Radicchi, F., & Flammini, A. (2015). Defining and
#' identifying Sleeping Beauties in science. *Proceedings of the National
#' Academy of Sciences*, 112(24), 7426-7431. \doi{10.1073/pnas.1424329112}
#'
#' Thor, A., Bornmann, L., Marx, W., & Mutz, R. (2018). Identifying single
#' influential publications in a research field: New analysis opportunities
#' of the CRExplorer. *Scientometrics*, 116(1), 591-608.
#' \doi{10.1007/s11192-018-2733-7}
#'
#' @examples
#' cites <- c(rep("Lee A., T1, J, 1, pp. 1-9, (2001)", 6), rep("Kim J., T2, J, 2, pp. 3-4, (2005)", 6))
#' papers <- data.frame(CR = cites, PY = c(2002, 2010, 2011, 2011, 2012, 2012, 2006, 2006, 2007, 2007, 2008, 2009))
#' reference_trajectories(papers, min_citations = 2)$trajectories
#' @seealso [reference_years()], [cited_references()]
#' @export
reference_trajectories <- function(data, n = 20, min_citations = 10, identity = c("work", "text"), sep = ";", span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  .bb_whole(n, "n")
  .bb_whole(min_citations, "min_citations")
  if (!inherits(data, "scientometrics_result")) data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_trajectories")
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  long <- long[!is.na(long$cited_year) & long$citing_year >= long$cited_year, , drop = FALSE]
  if (nrow(long) == 0L) .bad_input("no reference has a year at or before the year of the paper that cites it")
  counted <- .rf_by_year(long)
  totals <- tapply(counted$papers, counted$work, sum)
  last_year <- max(long$citing_year)
  # The codes of every work cited at least `min_citations` times, cohort by cohort of its year.
  typed <- names(totals)[totals >= min_citations]
  leaders <- names(totals)[order(-totals, names(totals), method = "radix")]
  leaders <- utils::head(leaders, n)
  # The year of a work is the year its references give most often; read for the works shown or typed only.
  work_year <- .rf_mode_of(long$work, long$cited_year, union(typed, leaders))
  coded <- counted[counted$work %in% typed, , drop = FALSE]
  coded$cohort <- work_year[coded$work]
  sequence_of <- lapply(split(coded, coded$cohort), \(cohort) {
    years <- seq(cohort$cohort[1L], last_year)
    grid <- matrix(0, nrow = length(unique(cohort$work)), ncol = length(years),
                   dimnames = list(sort(unique(cohort$work)), years))
    grid[cbind(match(cohort$work, rownames(grid)), match(cohort$citing_year, years))] <- cohort$papers
    expected <- outer(rowSums(grid), colSums(grid)) / sum(grid)
    z <- ifelse(expected > 0, (grid - expected) / sqrt(expected), 0)
    codes <- ifelse(z > 1, "+", ifelse(z < -1, "-", "0"))
    stats::setNames(lapply(seq_len(nrow(codes)), \(i) codes[i, ]), rownames(grid))
  })
  sequence_of <- unlist(unname(sequence_of), recursive = FALSE)
  texts <- .rf_mode_of(long$work, long$reference, leaders)
  rows <- lapply(leaders, \(work) {
    own <- counted[counted$work == work, , drop = FALSE]
    start <- work_year[[work]]
    years <- seq(start, last_year)
    c_t <- rep(0, length(years))
    c_t[match(own$citing_year, years)] <- own$papers
    measured <- .rf_beauty(c_t)
    codes <- sequence_of[[work]]
    data.frame(reference = texts[[work]], cited_year = start, citations = sum(own$papers),
               first_cited = min(own$citing_year), last_cited = max(own$citing_year),
               peak_year = years[which.max(c_t)], peak_citations = max(c_t), years_to_peak = which.max(c_t) - 1L,
               beauty = measured[["beauty"]], awakening_year = start + measured[["awakening"]],
               sequence = if (is.null(codes)) NA_character_ else paste(codes, collapse = ""),
               type = if (is.null(codes)) NA_character_ else .rf_types(codes), work = work, stringsAsFactors = FALSE)
  })
  table <- do.call(rbind, rows)
  counts <- counted[counted$work %in% leaders, , drop = FALSE]
  names(counts)[names(counts) == "papers"] <- "citations"
  counts <- counts[order(match(counts$work, leaders), counts$citing_year), , drop = FALSE]
  rownames(counts) <- NULL
  .bb_result(table, "reference_trajectories", "references",
             sprintf("Trajectories of the %d most cited works", nrow(table)), list(tables = list(counts = counts)))
}

#' How concentrated the citations to cited works are, year by year
#'
#' @description
#' For each citing year, how unequally the citations of the corpus are
#' spread over the works it cites: the Gini coefficient, the share held by
#' the most cited works, and the Herfindahl index.
#'
#' @details
#' A citation is a paper of the year citing a work. The measures are those
#' of [concentration()], over the works cited in the year (Chu and Evans,
#' 2021, report the Gini coefficient and the shares of the top 0.1% and 1%).
#' Works never cited are not seen, so the shares are of the cited works
#' only. A work written two ways is two works and lowers the concentration:
#' clean the references first.
#'
#' @inheritParams reference_turnover
#' @param top The shares of the most cited works to report. Default
#'   `c(0.001, 0.01, 0.1)`.
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$concentration`: one row per citing year: `year`, `works`,
#'   `citations`, `gini`, `hhi`, `effective_entries`, one
#'   `top_<x>_percent_share` column for each of `top`, `entries_for_half`
#'   and `percent_entries_for_half`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no paper has
#' a reference.
#'
#' @references
#' Chu, J. S. G., & Evans, J. A. (2021). Slowed canonical progress in large
#' fields of science. *Proceedings of the National Academy of Sciences*,
#' 118(41), e2021636118. \doi{10.1073/pnas.2021636118}
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
#'          "Lee A., T1, J, 1, pp. 1-9, (2001)", "Lee A., T1, J, 1, pp. 1-9, (2001)"),
#'   PY = c(2010, 2010, 2011)
#' )
#' reference_concentration(papers)
#' @seealso [concentration()], [reference_turnover()]
#' @export
reference_concentration <- function(data, top = c(0.001, 0.01, 0.1), identity = c("work", "text"), sep = ";",
                                    span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  .bb_check_top(top)
  if (!inherits(data, "scientometrics_result")) data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_concentration")
  # A reference that names no work is not a work here.
  long <- .rf_named(long)
  counted <- .rf_by_year(long)
  years <- sort(unique(counted$citing_year))
  rows <- lapply(years, \(y) {
    measures <- .bb_concentration(counted$papers[counted$citing_year == y], top)
    data.frame(year = y, t(measures), check.names = FALSE)
  })
  table <- do.call(rbind, rows)
  names(table)[names(table) == "entries"] <- "works"
  names(table)[names(table) == "papers"] <- "citations"
  rownames(table) <- NULL
  .bb_result(table, "reference_concentration", "references",
             sprintf("Concentration of citations to cited works, %s to %s", format(min(years)), format(max(years))))
}

# The bursts of Kleinberg's two-state model for every work at once. `r` and `d` are matrices of works x
# years: the papers citing the work and all citing papers in each year. Returns a matrix of states (0, 1)
# and the cost of each state in each year.
.rf_burst_states <- function(r, d, s, gamma) {
  p0 <- rowSums(r) / rowSums(d)
  p1 <- pmin(p0 * s, 0.9999)
  cost <- \(p) -(lchoose(d, r) + r * log(p) + (d - r) * log1p(-p))
  cost0 <- cost(p0)
  cost1 <- cost(p1)
  years <- ncol(r)
  up <- gamma * log(years)
  # The minimum cost of ending each year in each state, year after year, for all works at once (a dynamic
  # programme: each year needs the year before), and the state each came from: `from0` TRUE when the base
  # state of year t is best reached from the burst state, `from1` TRUE when the burst state stays one.
  # On a tie the state stays as it was. Before the first year every work is in the base state at no cost, so
  # `forward[[t + 1]]` is year t.
  start <- list(best0 = 0, best1 = Inf)
  forward <- Reduce(\(before, t) list(
    best0 = cost0[, t] + pmin(before$best0, before$best1),
    best1 = cost1[, t] + pmin(before$best1, before$best0 + up),
    from0 = before$best1 < before$best0,
    from1 = before$best1 <= before$best0 + up),
    seq_len(years), start, accumulate = TRUE)
  # Back from the last year: each year's state is where the next year's came from.
  end <- forward[[years + 1L]]$best1 < forward[[years + 1L]]$best0
  back <- Reduce(\(t, after) ifelse(after, forward[[t + 2L]]$from1, forward[[t + 2L]]$from0),
                 seq_len(years - 1L), end, right = TRUE, accumulate = TRUE)
  states <- matrix(as.numeric(unlist(back, use.names = FALSE)), nrow(r), years)
  list(states = states, gain = cost0 - cost1)
}

#' Bursts of citation to the cited works
#'
#' @description
#' The years in which a cited work is cited much more than its usual rate:
#' its bursts, by the two-state model of Kleinberg (2003) that CiteSpace
#' uses for cited references.
#'
#' @details
#' For each work cited at least `min_citations` times, `r_t` is the number
#' of papers of year `t` citing it and `d_t` the number of papers of year
#' `t` with references. In the base state a paper cites the work at its
#' overall rate `p0 = sum(r) / sum(d)`; in the burst state at `p1 = s * p0`.
#' The cost of a year in a state is `-log(choose(d, r) p^r (1 - p)^(d - r))`,
#' entering the burst state costs `gamma * log(n)` for `n` years, and
#' leaving it is free; the sequence of states of least cost is the result.
#' A burst is a run of years in the burst state; its `weight` is the sum
#' over those years of the cost of the base state minus that of the burst
#' state. `s` and `gamma` are choices: 2 and 1 are Kleinberg's usual
#' values; the defaults of CiteSpace were not checked and parity with it
#' is not claimed. The years are those of the corpus, from its first to
#' its last year.
#'
#' @inheritParams reference_turnover
#' @param n How many bursts, strongest first. Default 20; `Inf` for all.
#' @param s How many times the base rate the burst state is. Default 2.
#' @param gamma The cost of entering a burst, times `log(years)`. Default 1.
#' @param min_citations The fewest citing papers a work needs. Default 10.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$bursts`: one
#'   row per burst, strongest first: `reference` (the most frequent text of
#'   the work), `cited_year`, `start`, `end`, `years`, `citations` (in the
#'   burst), `weight` and `work` (the key of the work).
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no work has
#' `min_citations` citations.
#'
#' @references
#' Kleinberg, J. (2003). Bursty and hierarchical structure in streams.
#' *Data Mining and Knowledge Discovery*, 7(4), 373-397.
#' \doi{10.1023/A:1024940629314}
#'
#' Chen, C. (2006). CiteSpace II: Detecting and visualizing emerging trends
#' and transient patterns in scientific literature. *Journal of the American
#' Society for Information Science and Technology*, 57(3), 359-377.
#' \doi{10.1002/asi.20317}
#'
#' @examples
#' cites <- c(rep("Lee A., T1, J, 1, pp. 1-9, (2001)", 9), rep("Kim J., T2, J, 2, pp. 3-4, (2005)", 6))
#' years <- c(2006, 2010, 2010, 2010, 2010, 2011, 2011, 2011, 2014, 2006:2011)
#' others <- rep("Park S., T3, J, 3, pp. 5-6, (2008)", 18)
#' papers <- data.frame(CR = c(cites, others), PY = c(years, rep(2006:2014, 2)))
#' reference_bursts(papers, min_citations = 5)
#' @seealso [reference_trajectories()]
#' @export
reference_bursts <- function(data, n = 20, s = 2, gamma = 1, min_citations = 10, identity = c("work", "text"),
                             sep = ";", span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  .bb_whole(n, "n")
  .bb_whole(min_citations, "min_citations")
  if (!(is.numeric(s) && length(s) == 1L && !is.na(s) && s > 1)) .bad_input("`s` must be one number above 1")
  if (!(is.numeric(gamma) && length(gamma) == 1L && !is.na(gamma) && gamma > 0)) .bad_input("`gamma` must be one positive number")
  if (!inherits(data, "scientometrics_result")) data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_bursts")
  # The papers with references count every paper; the works, only the references that name one.
  all_rows <- long
  long <- .rf_named(long)
  years <- seq(min(all_rows$citing_year), max(all_rows$citing_year))
  # The papers with references in each year.
  d_year <- tabulate(match(all_rows$citing_year[!duplicated(all_rows$paper)], years), nbins = length(years))
  counted <- .rf_by_year(long)
  totals <- tapply(counted$papers, counted$work, sum)
  works <- names(totals)[totals >= min_citations]
  if (length(works) == 0L) .bad_input(sprintf("no work is cited by %s papers or more", format(min_citations)))
  counted <- counted[counted$work %in% works, , drop = FALSE]
  r <- matrix(0, length(works), length(years))
  r[cbind(match(counted$work, works), match(counted$citing_year, years))] <- counted$papers
  d <- matrix(d_year, length(works), length(years), byrow = TRUE)
  found <- .rf_burst_states(r, d, s, gamma)
  # Runs of the burst state, work by work: where a run starts and where it ends.
  padded <- cbind(0, found$states, 0)
  starts <- which(padded[, -1L] == 1 & padded[, -ncol(padded)] == 0, arr.ind = TRUE)
  ends <- which(padded[, -ncol(padded)] == 1 & padded[, -1L] == 0, arr.ind = TRUE)
  starts <- starts[order(starts[, 1L], starts[, 2L]), , drop = FALSE]
  ends <- ends[order(ends[, 1L], ends[, 2L]), , drop = FALSE]
  if (nrow(starts) == 0L) .bad_input("no work has a burst at these settings")
  span_of <- \(i) seq(starts[i, 2L], ends[i, 2L] - 1L)
  weight <- vapply(seq_len(nrow(starts)), \(i) sum(found$gain[starts[i, 1L], span_of(i)]), numeric(1))
  in_burst <- vapply(seq_len(nrow(starts)), \(i) sum(r[starts[i, 1L], span_of(i)]), numeric(1))
  work_of <- works[starts[, 1L]]
  texts <- .rf_mode_of(long$work, long$reference, unique(work_of))
  cited <- .rf_mode_of(long$work, long$cited_year, unique(work_of))
  table <- data.frame(reference = unname(texts[work_of]), cited_year = unname(cited[work_of]),
                      start = years[starts[, 2L]], end = years[ends[, 2L] - 1L], years = ends[, 2L] - starts[, 2L],
                      citations = in_burst, weight = weight, work = work_of, stringsAsFactors = FALSE)
  table <- table[order(-table$weight, table$work, table$start, method = "radix"), , drop = FALSE]
  rownames(table) <- NULL
  message(sprintf("reference_bursts: %s bursts in %s of %s works cited %s times or more (s = %s, gamma = %s)",
                  format(nrow(table), big.mark = ","), format(length(unique(table$work)), big.mark = ","),
                  format(length(works), big.mark = ","), format(min_citations), format(s), format(gamma)))
  .bb_result(utils::head(table, n), "reference_bursts", "references",
             sprintf("Bursts of citation, %s to %s", format(min(years)), format(max(years))),
             list(first_year = min(years), last_year = max(years)))
}

#' Reference publication year spectroscopy, period by period (multi-RPYS)
#'
#' @description
#' The spectrogram of [reference_years()] for each period of citing years,
#' with the cited years ranked within each period, so that the roots a
#' field keeps citing ("sticky") can be told from those cited only for a
#' while ("transient"): the multi-RPYS of Comins and Leydesdorff (2017).
#'
#' @details
#' The citing years are cut into periods of `width` years from the first.
#' In each period the references are counted by cited year, from the first
#' cited year of the corpus to the period's last year, and each count is
#' compared with the median of the two years before, the year and the two
#' after (`deviation`). The deviations of a period are ranked, the largest
#' highest (`rank`, ties averaged). A cited year is a `peak` of a period
#' when its deviation is above 0 and among the `top` largest of the
#' period. A cited year is `sticky` when it is a peak in at least three
#' periods that together span at least ten years, as Comins and Leydesdorff
#' label "sticky knowledge claims"; their threshold for "highly
#' referenced" is not a number, so `top` is a choice.
#'
#' @inheritParams reference_turnover
#' @param width The years in each period of citing years. Default 5.
#' @param top How many of the largest deviations of a period are its peaks.
#'   Default 10.
#' @param cited_span The first and last cited years kept, such as
#'   `c(1850, 2000)`; `NULL` (default) keeps all.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$periods`:
#'   one row per period and cited year: `period` (such as "1990-1994"),
#'   `cited_year`, `references`, `median`, `deviation`, `rank` and `peak`.
#'   `x$peaks`: one row per cited year that is a peak of some period:
#'   `cited_year`, `periods` (how many), `first_period`, `last_period`,
#'   `years_spanned` and `sticky`. `plot(x)` draws the ranks as a heatmap
#'   of period by cited year, with a point on each peak.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument or when no
#' reference has a year.
#'
#' @references
#' Comins, J. A., & Leydesdorff, L. (2017). Identification of long-term
#' concept-symbols among citations: Do common intellectual histories
#' structure citation behavior? *Journal of the Association for Information
#' Science and Technology*, 68(5), 1224-1233. \doi{10.1002/asi.23769}
#'
#' Marx, W., Bornmann, L., Barth, A., & Leydesdorff, L. (2014). Detecting the
#' historical roots of research fields by reference publication year
#' spectroscopy (RPYS). *Journal of the Association for Information Science
#' and Technology*, 65(4), 751-764. \doi{10.1002/asi.23089}
#'
#' @examples
#' old <- "Pavlov I., Conditioned reflexes, (1927)"
#' papers <- data.frame(
#'   PY = rep(c(1990, 1995, 2000, 2005), each = 2),
#'   CR = paste(old, sprintf("Lee A., T%d, J, 1, pp. 1-9, (%d)", 1:8, rep(c(1985, 1990, 1995, 2000), each = 2)), sep = "; ")
#' )
#' reference_years_by_period(papers, width = 5, top = 1)
#' @seealso [reference_years()]
#' @export
reference_years_by_period <- function(data, width = 5, top = 10, cited_span = NULL, identity = c("work", "text"),
                                      sep = ";", span = NULL) {
  identity <- .rf_identity(identity[[1L]])
  .bb_whole(width, "width")
  .bb_whole(top, "top")
  if (!is.null(cited_span) && !(is.numeric(cited_span) && length(cited_span) == 2L && !anyNA(cited_span) &&
                                cited_span[1L] <= cited_span[2L])) {
    .bad_input("`cited_span` must be two years, the first and the last, such as c(1850, 2000)")
  }
  if (!inherits(data, "scientometrics_result")) data <- .bb_span(.bb_check(data), span)
  long <- .rf_long(data, identity, sep, "reference_years_by_period")
  long <- long[!is.na(long$cited_year), , drop = FALSE]
  if (!is.null(cited_span)) long <- long[long$cited_year >= cited_span[1L] & long$cited_year <= cited_span[2L], , drop = FALSE]
  if (nrow(long) == 0L) .bad_input("no reference has a year in brackets in the cited span")
  first <- min(long$citing_year)
  long$start <- first + width * ((long$citing_year - first) %/% width)
  starts <- sort(unique(long$start))
  lowest <- min(long$cited_year)
  periods <- do.call(rbind, lapply(starts, \(start) {
    years <- seq(lowest, max(lowest, min(start + width - 1, max(long$cited_year))))
    counts <- tabulate(match(long$cited_year[long$start == start], years), nbins = length(years))
    medians <- .ct_medians(counts, "centered")
    deviation <- counts - medians
    rank <- rank(deviation, ties.method = "average")
    largest <- rank(-deviation, ties.method = "min")
    data.frame(period = sprintf("%d-%d", start, start + width - 1), start = start, cited_year = years,
               references = counts, median = medians, deviation = deviation, rank = rank,
               peak = deviation > 0 & largest <= top, stringsAsFactors = FALSE)
  }))
  peaked <- periods[periods$peak, , drop = FALSE]
  rows <- split(seq_len(nrow(peaked)), peaked$cited_year)
  peaks <- do.call(rbind, lapply(names(rows), \(year) {
    one <- peaked[rows[[year]], , drop = FALSE]
    spanned <- max(one$start) + width - min(one$start)
    data.frame(cited_year = as.numeric(year), periods = nrow(one), first_period = one$period[which.min(one$start)],
               last_period = one$period[which.max(one$start)], years_spanned = spanned,
               sticky = nrow(one) >= 3L && spanned >= 10, stringsAsFactors = FALSE)
  }))
  if (is.null(peaks)) {
    peaks <- data.frame(cited_year = numeric(), periods = integer(), first_period = character(),
                        last_period = character(), years_spanned = numeric(), sticky = logical())
  }
  periods$start <- NULL
  rownames(periods) <- NULL
  message(sprintf("reference_years_by_period: %d periods of %d years; %d cited years are peaks of a period, %d sticky",
                  length(starts), width, nrow(peaks), sum(peaks$sticky)))
  .bb_result(periods, "reference_years_by_period", "references",
             sprintf("Multi-RPYS: %d periods of %d citing years", length(starts), width),
             list(tables = list(peaks = peaks)))
}

# ---- figures ----------------------------------------------------------------------

.bb_plot_reference_ages <- function(table, about) {
  long <- rbind(data.frame(x = table$year, series = "Median age", value = table$median_age, panel = "Age (years)"),
                data.frame(x = table$year, series = "Mean age", value = table$mean_age, panel = "Age (years)"),
                data.frame(x = table$year, series = "Price index", value = table$price_index, panel = "% of references"),
                data.frame(x = table$year, series = "Old references", value = table$percent_old, panel = "% of references"))
  .ay_lines(long, NULL) + ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_y")
}

.bb_plot_reference_turnover <- function(table, about) {
  classes <- c(Newcomers = "percent_newcomers", Transients = "percent_transients", Terminators = "percent_terminators",
               Continuants = "percent_continuants")
  .ay_lines(.ay_series(table, "year", classes), "% of the works cited in the year")
}

.bb_plot_reference_cohorts <- function(table, about) {
  .bb_plot_cohorts(table, about) + ggplot2::labs(x = "Years since the first citation", y = "% of the cohort still cited")
}

.bb_plot_reference_trajectories <- function(table, about) {
  counts <- about$tables$counts
  # The counts are in the order of the works of the table; the keys are matched by that order, since the
  # names of the table may have been rewritten for display.
  order_of <- match(counts$work, unique(counts$work))
  label <- make.unique(.bb_short(table$reference, 40L), sep = " #")
  counts$name <- factor(label[order_of], levels = label)
  ggplot2::ggplot(counts, ggplot2::aes(x = .data$citing_year, y = .data$citations)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.8) +
    ggplot2::facet_wrap(ggplot2::vars(.data$name), scales = "free_y", labeller = ggplot2::label_wrap_gen(width = 30)) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(3L)) +
    ggplot2::labs(x = "Citing year", y = "Citing papers") +
    .bb_theme()
}

.bb_plot_reference_concentration <- function(table, about) {
  shares <- grep("^top_.*_percent_share$", names(table), value = TRUE)
  long <- do.call(rbind, lapply(shares, \(column) {
    data.frame(x = table$year, series = sprintf("Top %s%%", sub("^top_(.*)_percent_share$", "\\1", column)),
               value = table[[column]])
  }))
  .ay_lines(long, "% of the citations of the year")
}

# Each burst a bar over its years, the works in the order of the table, the span of the corpus in light grey.
.bb_plot_reference_bursts <- function(table, about) {
  label <- make.unique(.bb_short(table$reference, 50L), sep = " #")
  table$name <- factor(label, levels = rev(label))
  ggplot2::ggplot(table) +
    ggplot2::geom_segment(ggplot2::aes(x = about$first_year, xend = about$last_year, y = .data$name, yend = .data$name),
                          colour = "grey88", linewidth = .bb_lw(3)) +
    ggplot2::geom_segment(ggplot2::aes(x = .data$start - 0.4, xend = .data$end + 0.4, y = .data$name, yend = .data$name),
                          colour = .bb_palette[4L], linewidth = .bb_lw(3)) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::labs(x = "Citing year", y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
}

# The rank of each cited year within each period, as tiles; no numbers inside.
.bb_plot_reference_years_by_period <- function(table, about) {
  table$period <- factor(table$period, levels = rev(unique(table$period)))
  ggplot2::ggplot(table, ggplot2::aes(.data$cited_year, .data$period, fill = .data$rank / ave(.data$rank, .data$period, FUN = max))) +
    ggplot2::geom_tile() +
    # The peaks of each period, marked so they do not rest on colour alone.
    ggplot2::geom_point(data = table[table$peak, , drop = FALSE], ggplot2::aes(.data$cited_year, .data$period),
                        inherit.aes = FALSE, shape = 16, size = 1.6, colour = "black") +
    ggplot2::scale_fill_gradient(low = "white", high = "#4A6FE3", name = "Rank in period", breaks = c(0, 1),
                                 labels = c("low", "high"), limits = c(0, 1)) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(8L)) +
    ggplot2::labs(x = "Cited year", y = "Citing period") +
    .bb_theme()
}

