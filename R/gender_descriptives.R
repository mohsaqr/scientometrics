# ---- gender_descriptives(): how many women and men, and the papers each leads ------------------------------------

# The class of each team size and of each count of papers by an author, as the tables write them.
.gdd_sizes <- c("1", "2", "3", "4-5", "6-10", "11+")
.gdd_size_of <- function(size) {
  .gdd_sizes[findInterval(size, c(1, 2, 3, 4, 6, 11))]
}
.gdd_outputs <- c("1", "2", "3-5", "6-10", "11+")
.gdd_output_of <- function(papers) {
  .gdd_outputs[findInterval(papers, c(1, 2, 3, 6, 11))]
}

# The measures of the papers of one lead gender: `size` (authors per paper), `cited` (citations, NA unknown),
# `women` and `assigned` (among the other authors of each paper). The pooled share of women among the other
# authors is that of their authorships on the papers with two authors or more.
.gdd_measures <- function(size, cited, women, assigned) {
  others <- size > 1L
  c(authors_mean = mean(size),
    percent_women_others = if (sum(assigned[others]) > 0L) 100 * sum(women[others]) / sum(assigned[others]) else NA_real_,
    citations_mean = if (any(!is.na(cited))) mean(cited, na.rm = TRUE) else NA_real_)
}

#' Count the women and men of a bibliography, and describe the papers each leads
#'
#' @description
#' `gender_descriptives()` describes a bibliography whose authors have a
#' gender ([gender_infer()] adds it) in plain counts: how many authors are
#' women, men or unassigned, how many authorships and papers each holds,
#' how the teams are made up, and what the papers led by a woman or by a man
#' are like: how many authors they have, how many of the other authors are
#' women, and how often they are cited. It answers who writes the field and
#' who leads its papers, before any test.
#'
#' @details
#' **The lead** of a paper is its first author (`lead = "first"`) or its
#' last (`lead = "last"`); the sole author of a paper is both.
#'
#' **The teams** are those of the papers: a sole woman, a sole man, all
#' women, all men, mixed (women and men, every author assigned), or with an
#' author left unassigned, whose team cannot be told.
#'
#' **The papers led** by each gender: their number, the mean and median
#' authors per paper, the share of sole-author papers, the women among the
#' other authors (their authorships on the papers with two authors or more,
#' the assigned only), and the median and mean citations, raw, as the data
#' counts them. The means and the share of women carry a percentile
#' bootstrap interval (Efron & Tibshirani, 1993): the papers of each lead
#' gender are resampled `bootstrap` times.
#'
#' The authors left unassigned are not a random part of the field (see
#' [gender_infer()]): every count of women and men is a count among the
#' assigned, and the unassigned are counted beside them.
#'
#' @inheritParams gender_authorship
#' @param lead Which author leads a paper: `"first"` (the default) or
#'   `"last"`.
#' @param bootstrap How many resamples for the intervals, a whole number; `0`
#'   for none. Default 1000.
#' @param conf_level The level of the intervals, between 0 and 1. Default
#'   0.95.
#' @param seed The seed of the resamples, for the same intervals on every
#'   run; `NULL` for none. The caller's random state is put back.
#'
#' @return A `scientometrics_result` of kind `"gender_descriptives"`, a list
#'   of data frames. `get_results(x, "counts")` (also `as.data.frame(x)`), one
#'   row per gender (`female`, `male`, `unassigned`): `gender`, `authors`
#'   and `percent_authors` (people), `authorships` and
#'   `percent_authorships`, `papers_led` and `percent_papers_led`, and
#'   `sole_papers`.
#'
#'   `get_results(x, "teams")`, one row per kind of team: `team`, `papers`,
#'   `percent`.
#'
#'   `get_results(x, "led")`, one row per gender of the lead: `lead_gender`,
#'   `papers`, `authors_mean` with `authors_mean_low` and
#'   `authors_mean_high`, `authors_median`, `percent_sole`,
#'   `percent_women_others` with `percent_women_others_low` and
#'   `percent_women_others_high`, `citations_median`, `citations_mean` with
#'   `citations_mean_low` and `citations_mean_high` (`NA` without citations
#'   in the data; the intervals are `NA` with `bootstrap = 0`).
#'
#'   `get_results(x, "team_size")`, one row per gender of the lead and size
#'   of team (`1`, `2`, `3`, `4-5`, `6-10`, `11+`): `lead_gender`,
#'   `authors`, `papers`, `percent` (of the papers of that lead gender).
#'
#'   `get_results(x, "productivity")`, one row per gender and count of
#'   papers (`1`, `2`, `3-5`, `6-10`, `11+`): `gender`, `papers`,
#'   `authors`, `percent` (of the authors of that gender).
#'
#'   `plot(x)` draws four figures: the papers led by each gender (the means
#'   with their intervals), the teams, the size of the teams by the gender of
#'   the lead, and the papers per author by gender, a panel for each gender.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame of
#'   papers, has no authors or no `gender`, when `lead`, `bootstrap`,
#'   `conf_level`, `seed` or `sep` is not as described.
#'
#' @references
#' Efron, B., & Tibshirani, R. J. (1993). *An introduction to the
#' bootstrap*. Chapman & Hall. \doi{10.1201/9780429246593}
#'
#' Lariviere, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R. (2013).
#' Bibliometrics: Global gender disparities in science. *Nature, 504*(7479),
#' 211-213. \doi{10.1038/504211a}
#'
#' @seealso [gender_infer()] to add the genders, [gender_authorship()] for
#'   the share of women by place on the byline and by year,
#'   [gender_homophily()] for a test of whether women write with women.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; Eva Lind", "Anna Berg"),
#'   PY = c(2020, 2021, 2022, 2022), TC = c(4, 10, 2, 0)
#' )
#' settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg", "Eva Lind"),
#'                       gender = c("female", "male", "female", "female"))
#' with_gender <- gender_infer(papers, method = NULL, known = settled)
#' described <- gender_descriptives(with_gender, bootstrap = 200)
#' described
#' get_results(described, "led")
#' get_results(described, "teams")
#' @export
gender_descriptives <- function(data, lead = c("first", "last"), bootstrap = 1000, conf_level = 0.95, seed = 1,
                                sep = ";", span = NULL) {
  lead <- .bb_arg(lead)
  if (!(is.numeric(bootstrap) && length(bootstrap) == 1L && is.finite(bootstrap) && bootstrap >= 0 && bootstrap == round(bootstrap))) {
    .bad_input("`bootstrap` must be a whole number of 0 or more")
  }
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && is.finite(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be a number between 0 and 1")
  }
  if (!(is.null(seed) || (is.numeric(seed) && length(seed) == 1L && is.finite(seed) &&
                          abs(seed) <= .Machine$integer.max))) {
    .bad_input("`seed` must be one number that set.seed() takes (within R's integer range), or NULL")
  }
  data <- .bb_span(.bb_check(data), span)
  map <- .gd_map(data, sep)
  long <- .ay_long(data, sep, "gender_descriptives", years = FALSE)
  if (nrow(long) == 0L) .bad_input("no paper has an author")
  long$gender <- .gd_groups(map, long$author)
  papers <- sort(unique(long$paper))
  size <- tabulate(long$paper, nbins = nrow(data))[papers]
  # The gender of the lead of each paper: the first or the last of its authors.
  at_lead <- if (lead == "first") long$position == 1L else long$position == long$size
  lead_gender <- long$gender[at_lead][match(papers, long$paper[at_lead])]
  # The other authors of each paper: their women and their assigned.
  others <- !at_lead
  women <- tabulate(long$paper[others & long$gender == "female"], nbins = nrow(data))[papers]
  assigned <- tabulate(long$paper[others & long$gender != "unassigned"], nbins = nrow(data))[papers]
  cited <- if ("TC" %in% names(data)) .bb_number(data$TC)[papers] else rep(NA_real_, length(papers))

  # How many: people, authorships, papers led, sole papers.
  people <- long[!duplicated(long$author), c("author", "gender")]
  count_of <- \(values) as.numeric(table(factor(values, levels = .gd_levels)))
  percent_of <- \(counts) if (sum(counts) > 0) 100 * counts / sum(counts) else rep(NA_real_, length(counts))
  counts <- data.frame(gender = .gd_levels, authors = count_of(people$gender), authorships = count_of(long$gender),
                       papers_led = count_of(lead_gender), sole_papers = count_of(lead_gender[size == 1L]),
                       stringsAsFactors = FALSE)
  counts$percent_authors <- percent_of(counts$authors)
  counts$percent_authorships <- percent_of(counts$authorships)
  counts$percent_papers_led <- percent_of(counts$papers_led)
  counts <- counts[c("gender", "authors", "percent_authors", "authorships", "percent_authorships", "papers_led",
                     "percent_papers_led", "sole_papers")]

  # The teams.
  genders_of <- split(long$gender, long$paper)
  kind <- vapply(genders_of, \(team) {
    if (length(team) == 1L) return(c(female = "sole woman", male = "sole man", unassigned = "sole, unassigned")[[team]])
    if (any(team == "unassigned")) return("with an author unassigned")
    if (all(team == "female")) "all women" else if (all(team == "male")) "all men" else "mixed"
  }, character(1))
  team_kinds <- c("sole woman", "sole man", "sole, unassigned", "all women", "all men", "mixed", "with an author unassigned")
  teams <- data.frame(team = team_kinds, papers = as.numeric(table(factor(kind, levels = team_kinds))),
                      stringsAsFactors = FALSE)
  teams$percent <- percent_of(teams$papers)

  # The papers each gender leads, with the intervals of their means.
  # Without a seed, one is drawn from the random state of the session, which moves on.
  seed <- seed %||% sample.int(.Machine$integer.max, 1L)
  measured <- lapply(stats::setNames(nm = .gd_levels), \(level) {
    rows <- which(lead_gender == level)
    if (length(rows) == 0L) return(NULL)
    point <- .gdd_measures(size[rows], cited[rows], women[rows], assigned[rows])
    bounds <- matrix(NA_real_, nrow = 2L, ncol = length(point), dimnames = list(NULL, names(point)))
    if (bootstrap > 0L && length(rows) > 1L) {
      draws <- .kr_with_seed(seed, vapply(seq_len(bootstrap), \(draw) {
        again <- rows[sample.int(length(rows), length(rows), replace = TRUE)]
        .gdd_measures(size[again], cited[again], women[again], assigned[again])
      }, numeric(length(point))))
      tail <- (1 - conf_level) / 2
      bounds <- apply(matrix(draws, nrow = length(point)), 1L, stats::quantile, probs = c(tail, 1 - tail), na.rm = TRUE,
                      names = FALSE)
      bounds <- matrix(bounds, nrow = 2L, dimnames = list(NULL, names(point)))
    }
    known_cited <- cited[rows][!is.na(cited[rows])]
    data.frame(lead_gender = level, papers = length(rows),
               authors_mean = point[["authors_mean"]], authors_mean_low = bounds[1L, "authors_mean"],
               authors_mean_high = bounds[2L, "authors_mean"], authors_median = stats::median(size[rows]),
               percent_sole = 100 * mean(size[rows] == 1L),
               percent_women_others = point[["percent_women_others"]],
               percent_women_others_low = bounds[1L, "percent_women_others"],
               percent_women_others_high = bounds[2L, "percent_women_others"],
               citations_median = if (length(known_cited) > 0L) stats::median(known_cited) else NA_real_,
               citations_mean = point[["citations_mean"]], citations_mean_low = bounds[1L, "citations_mean"],
               citations_mean_high = bounds[2L, "citations_mean"], stringsAsFactors = FALSE)
  })
  led <- do.call(rbind, Filter(Negate(is.null), measured))
  rownames(led) <- NULL

  # The distributions: the size of the teams by the gender of the lead, the papers of each author by gender.
  team_size <- do.call(rbind, lapply(led$lead_gender, \(level) {
    papers_of <- as.numeric(table(factor(.gdd_size_of(size[lead_gender == level]), levels = .gdd_sizes)))
    data.frame(lead_gender = level, authors = .gdd_sizes, papers = papers_of, percent = percent_of(papers_of),
               stringsAsFactors = FALSE)
  }))
  output <- tabulate(match(long$author, people$author), nbins = nrow(people))
  productivity <- do.call(rbind, lapply(.gd_levels[.gd_levels %in% people$gender], \(level) {
    authors_of <- as.numeric(table(factor(.gdd_output_of(output[people$gender == level]), levels = .gdd_outputs)))
    data.frame(gender = level, papers = .gdd_outputs, authors = authors_of, percent = percent_of(authors_of),
               stringsAsFactors = FALSE)
  }))
  rownames(team_size) <- NULL
  rownames(productivity) <- NULL

  message(sprintf("gender_descriptives: %s authors (%s women, %s men, %s unassigned); %s papers, led by their %s author",
                  format(nrow(people), big.mark = ","), format(counts$authors[1L], big.mark = ","),
                  format(counts$authors[2L], big.mark = ","), format(counts$authors[3L], big.mark = ","),
                  format(length(papers), big.mark = ","), lead))
  .bb_result(counts, "gender_descriptives", "authors",
             sprintf("Women and men: %s authors, %s papers led by their %s author", format(nrow(people), big.mark = ","),
                     format(length(papers), big.mark = ","), lead),
             list(tables = list(teams = teams, led = led, team_size = team_size, productivity = productivity)))
}

# A share as a bar label: a share above 0 that rounds to 0 is "<1%", not "0%".
.gdd_percent_label <- function(percent) {
  ifelse(percent > 0 & percent < 0.5, "<1%", sprintf("%.0f%%", percent))
}

# The figure: the teams; the size of the teams by the gender of the lead; the papers per author by gender. Each
# gender is a panel of its own and named, so no colour has to be read.
.bb_plot_gender_descriptives <- function(table, about) {
  labels <- c(.gd_labels, unassigned = "Unassigned")
  sizes <- about$tables$team_size
  sizes$panel <- factor(sprintf("Led by: %s", labels[sizes$lead_gender]), levels = sprintf("Led by: %s", labels[.gd_levels]))
  sizes$authors <- factor(sizes$authors, levels = .gdd_sizes)
  output <- about$tables$productivity
  output$panel <- factor(labels[output$gender], levels = labels[.gd_levels])
  output$papers <- factor(output$papers, levels = .gdd_outputs)
  teams <- about$tables$teams
  teams$team <- factor(teams$team, levels = rev(teams$team))
  bars <- \(frame, x, y, title, x_title) {
    ggplot2::ggplot(frame, ggplot2::aes(x = .data[[x]], y = .data[[y]])) +
      ggplot2::geom_col(fill = .bb_palette[1L], width = 0.7) +
      ggplot2::geom_text(ggplot2::aes(label = .gdd_percent_label(.data[[y]])), vjust = -0.4, size = 2.8) +
      ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.15))) +
      ggplot2::labs(title = title, x = x_title, y = "%") +
      .bb_theme()
  }
  # The papers led: each measure a panel, each gender of the lead a row, the mean with its interval.
  led <- about$tables$led
  measures <- c(authors_mean = "Authors per paper", percent_women_others = "% women among the other authors",
                citations_mean = "Citations per paper")
  intervals <- do.call(rbind, lapply(names(measures), \(column) {
    data.frame(measure = measures[[column]], lead = labels[led$lead_gender], value = led[[column]],
               low = led[[paste0(column, "_low")]], high = led[[paste0(column, "_high")]], stringsAsFactors = FALSE)
  }))
  intervals <- intervals[!is.na(intervals$value), , drop = FALSE]
  # Authors per paper as the table gives it, to two decimals; the shares and citations to one.
  intervals$label <- ifelse(intervals$measure == measures[["authors_mean"]], sprintf("%.2f", intervals$value),
                            sprintf("%.1f", intervals$value))
  intervals$measure <- factor(intervals$measure, levels = measures)
  intervals$lead <- factor(intervals$lead, levels = rev(labels[.gd_levels]))
  structure(list(
    led = ggplot2::ggplot(intervals, ggplot2::aes(x = .data$value, y = .data$lead)) +
      ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$low, xmax = .data$high), width = 0.2, orientation = "y",
                             colour = .bb_palette[1L], na.rm = TRUE) +
      ggplot2::geom_point(size = 2.2, colour = .bb_palette[1L]) +
      ggplot2::geom_text(ggplot2::aes(label = .data$label), vjust = -0.9, size = 2.8) +
      ggplot2::facet_wrap(ggplot2::vars(.data$measure), nrow = 1L, scales = "free_x") +
      ggplot2::labs(title = "The papers led by each gender: the mean and its interval", x = NULL, y = "Led by") +
      .bb_theme(),
    teams = ggplot2::ggplot(teams, ggplot2::aes(x = .data$papers, y = .data$team)) +
      ggplot2::geom_col(fill = .bb_palette[1L], width = 0.7) +
      ggplot2::geom_text(ggplot2::aes(label = sprintf("%s (%.0f%%)", format(.data$papers, big.mark = ","), .data$percent)),
                         hjust = -0.1, size = 2.8) +
      ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, 0.25))) +
      ggplot2::labs(title = "The teams of the papers", x = "Papers", y = NULL) +
      .bb_theme(),
    team_size = bars(sizes, "authors", "percent", "Authors per paper, by the gender of the lead", "Authors on the paper") +
      ggplot2::facet_wrap(ggplot2::vars(.data$panel), nrow = 1L),
    productivity = bars(output, "papers", "percent", "Papers per author, by gender", "Papers of the author") +
      ggplot2::facet_wrap(ggplot2::vars(.data$panel), nrow = 1L)
  ), class = "scientometrics_figures")
}
