# ---- teams against solo authors: share and relative impact --------------------------

#' The share of team papers and their impact against solo papers
#'
#' @description
#' Year by year, how many papers are written by teams (more than one
#' author) and how many times more a team paper is cited than a solo paper
#' of the same year: the team share and the relative team impact (RTI) of
#' Wuchty, Jones and Uzzi (2007).
#'
#' @details
#' `rti` is the mean citations of the team papers of a year over the mean
#' citations of its solo papers. Comparing within a year keeps the time to
#' be cited the same (the counts run to the date of the export); with
#' `by = "journal"` the comparison is also within each journal of each
#' year, as Wuchty et al. compare within fields. Self-citations cannot be
#' told apart in a count, so they are not removed (Wuchty et al. find that
#' removing them lowers the RTI by 5 to 10%). A cell without a solo paper
#' with a citation has no `rti`.
#'
#' @inheritParams author_gender
#' @param by `"year"` (default): one row per year. `"journal"`: one row per
#'   journal and year.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$teams`: one
#'   row per year (and journal): `year`, (`journal`), `papers` (with
#'   authors and a citation count), `team_papers`, `percent_teams`,
#'   `mean_team_size` (authors per paper), `mean_citations_team`,
#'   `mean_citations_solo` and `rti`. `plot(x)` draws the percent of team
#'   papers and the RTI by year.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `by`, or when the data has no
#' authors, years or citation counts.
#'
#' @references
#' Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
#' teams in production of knowledge. *Science*, 316(5827), 1036-1039.
#' \doi{10.1126/science.1136099}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("A", "B;C", "D;E;F", "G", "H;I"),
#'   PY = c(2020, 2020, 2020, 2021, 2021),
#'   TC = c(2, 4, 8, 3, 9)
#' )
#' team_impact(papers)
#' @seealso [collaboration()], [author_positions()]
#' @export
team_impact <- function(data, by = c("year", "journal"), sep = ";", span = NULL) {
  by <- match.arg(by)
  data <- .bb_span(.bb_check(data), span)
  .bb_needs(data, c("AU", "PY", "TC", if (by == "journal") "SO"))
  long <- .ay_long(data, sep, "team_impact", years = FALSE)
  size <- tabulate(long$paper, nbins = nrow(data))
  citations <- .bb_number(data$TC)
  year <- .bb_number(data$PY)
  usable <- size > 0L & !is.na(citations) & !is.na(year)
  if (!any(usable)) .bad_input("no paper has authors, a year and a citation count")
  if (sum(!usable & size > 0L) > 0L) {
    message(sprintf("team_impact: %s papers with authors but without a year or a citation count are left out",
                    format(sum(!usable & size > 0L), big.mark = ",")))
  }
  journal <- if (by == "journal") .bb_one_spelling(as.character(data$SO)) else rep("", nrow(data))
  cell <- paste(year, journal, sep = "\r")[usable]
  rows <- split(which(usable), cell)
  table <- do.call(rbind, lapply(rows, \(r) {
    team <- size[r] > 1L
    solo_mean <- if (any(!team)) mean(citations[r][!team]) else NA_real_
    team_mean <- if (any(team)) mean(citations[r][team]) else NA_real_
    data.frame(year = year[r[1L]], journal = journal[r[1L]], papers = length(r), team_papers = sum(team),
               percent_teams = 100 * mean(team), mean_team_size = mean(size[r]), mean_citations_team = team_mean,
               mean_citations_solo = solo_mean,
               rti = if (!is.na(solo_mean) && solo_mean > 0) team_mean / solo_mean else NA_real_, stringsAsFactors = FALSE)
  }))
  table <- table[order(table$year, table$journal, method = "radix"), , drop = FALSE]
  if (by == "year") table$journal <- NULL
  rownames(table) <- NULL
  .bb_result(table, "team_impact", "papers", sprintf("Team papers and their relative impact, by %s", by))
}

# Percent of team papers, and the RTI, by year: two panels sharing the years.
.bb_plot_team_impact <- function(table, about) {
  if ("journal" %in% names(table)) .bad_input("the figure is drawn for `by = \"year\"`")
  long <- data.frame(year = rep(table$year, 2L), value = c(table$percent_teams, table$rti),
                     panel = factor(rep(c("% of papers by teams", "Relative team impact (RTI)"), each = nrow(table)),
                                    levels = c("% of papers by teams", "Relative team impact (RTI)")))
  long <- long[!is.na(long$value), , drop = FALSE]
  reference <- data.frame(panel = factor("Relative team impact (RTI)", levels = levels(long$panel)), value = 1)
  ggplot2::ggplot(long, ggplot2::aes(.data$year, .data$value)) +
    ggplot2::geom_hline(data = reference, ggplot2::aes(yintercept = .data$value), colour = "grey60", linetype = "dashed") +
    ggplot2::geom_line(colour = .bb_palette[5L], linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(colour = .bb_palette[5L], size = 1.6) +
    ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_y") +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::labs(x = "Year", y = NULL) +
    .bb_theme()
}
