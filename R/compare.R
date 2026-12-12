# ---- compare: one analysis, group by group ----------------------------------------------------
# `compare` of a subject (authors(), keywords() ...) names what the papers are grouped by, `groups` which groups.
# Each group is a set of rows of the data, and the analysis is run on each as on a corpus of its own: nothing in
# the analyses knows of it. .compared() is called from one place, .subject().

# UNCTAD's developed economies (UNCTADstat, classification 1500, read 7 December 2026), as .bb_paper_countries()
# writes them, with the other names the databases give them. Every other country the package knows is developing.
.cp_north <- c(
  "ALAND ISLANDS", "ALBANIA", "ANDORRA", "AUSTRALIA", "AUSTRIA", "BELARUS", "BELGIUM", "BERMUDA",
  "BOSNIA AND HERZEGOVINA", "BOSNIA & HERCEG", "BULGARIA", "BYELARUS", "CANADA", "CHRISTMAS ISLAND", "COCOS ISLANDS",
  "CROATIA", "CYPRUS", "CZECH REPUBLIC", "CZECHOSLOVAKIA", "DENMARK", "ESTONIA", "FAROE ISLANDS", "FINLAND", "FRANCE",
  "GERMANY", "GIBRALTAR", "GREECE", "GREENLAND", "GUERNSEY", "HEARD ISLAND AND MCDONALD ISLANDS", "HUNGARY",
  "ICELAND", "IRELAND", "ISLE OF MAN", "ISRAEL", "ITALY", "JAPAN", "JERSEY", "KOSOVO", "LATVIA", "LIECHTENSTEIN",
  "LITHUANIA", "LUXEMBOURG", "MALTA", "MOLDOVA", "MONACO", "MONTENEGRO", "NETHERLANDS", "NEW ZEALAND",
  "NORFOLK ISLAND", "NORTH MACEDONIA", "NORWAY", "POLAND", "PORTUGAL", "ROMANIA", "RUSSIA",
  "SAINT PIERRE AND MIQUELON", "SAN MARINO", "SERBIA", "SERBIA AND MONTENEGRO", "SLOVAKIA", "SLOVENIA",
  "SOUTH KOREA", "SPAIN", "SVALBARD AND JAN MAYEN", "SWEDEN", "SWITZERLAND", "THE NETHERLANDS", "UK", "UKRAINE",
  "UNITED STATES MINOR OUTLYING ISLANDS", "USA", "USSR", "VATICAN", "VATICAN CITY", "YUGOSLAVIA")

# Names of countries in the databases that the world map and the country tables do not use.
.cp_also <- c("U.S.A." = "USA", "U.S." = "USA", "US" = "USA", "U.K." = "UK", "GREAT BRITAIN" = "UK",
              "KOREA, REPUBLIC OF" = "SOUTH KOREA", "SLOVAK REPUBLIC" = "SLOVAKIA", "MOLDOVA, REPUBLIC OF" = "MOLDOVA",
              "REPUBLIC OF MOLDOVA" = "MOLDOVA", "REPUBLIC OF IRELAND" = "IRELAND", "FED REP GER" = "GERMANY",
              "GER DEM REP" = "GERMANY", "WEST GERMANY" = "GERMANY", "EAST GERMANY" = "GERMANY", "HONG KONG SAR" = "HONG KONG",
              "PEOPLE'S REPUBLIC OF CHINA" = "CHINA", "STATE OF PALESTINE" = "PALESTINE")

# Analyses that place a paper among the others of the corpus, or count who cites it there. Within one group the
# normalised citations average 1 whatever the group, and the citing papers of the other groups are lost.
.cp_whole <- c("citation_percentiles", "citation_normalised", "citation_disruption", "citation_local")

# The fields that hold several values in a cell.
.cp_several <- c("authors", "authors_full", "keywords", "keywords_plus", "institutions", "country")

# How a value is compared: capitals and outer spaces are overlooked; one country written two ways is one country.
.cp_key <- function(values, compare) {
  key <- toupper(trimws(as.character(values)))
  if (!(compare %in% c("country", "corresponding_country"))) return(key)
  key <- unname(ifelse(key %in% names(.bb_map_names), toupper(.bb_map_names[key]), key))
  unname(ifelse(key %in% names(.cp_also), .cp_also[key], key))
}

# What the papers are grouped by: one row per paper and value, with `row` (of the papers), `key` (the value as it is
# compared) and `label` (as it is shown).
.cp_values <- function(papers, compare, sep) {
  if (compare %in% c("gender", "gender_last")) return(.cp_gender(papers, compare == "gender_last", sep))
  if (compare == "north_south") return(.cp_north_south(papers, sep))
  if (!(compare %in% names(papers))) {
    .bad_input(sprintf("`compare` must be \"gender\", \"gender_last\", \"north_south\" or a column of the data; there is no column \"%s\"",
                       compare))
  }
  cells <- as.character(papers[[compare]])
  if (compare %in% c("country", "corresponding_country")) cells <- gsub("|", sep, cells, fixed = TRUE)
  parts <- if (compare %in% c(.cp_several, "corresponding_country")) strsplit(cells, sep, fixed = TRUE) else as.list(cells)
  held <- data.frame(row = rep.int(seq_along(parts), lengths(parts)),
                     label = trimws(as.character(unlist(parts, use.names = FALSE))), stringsAsFactors = FALSE)
  held <- held[!is.na(held$label) & nzchar(held$label), , drop = FALSE]
  held$key <- .cp_key(held$label, compare)
  held[!duplicated(held[c("row", "key")]), , drop = FALSE]
}

.cp_gender <- function(papers, last, sep) {
  data <- .bb_check(papers)
  map <- .gd_map(data, sep)
  long <- .ay_long(data, sep, "compare", years = FALSE)
  lead <- long[long$position == (if (last) long$size else 1L), , drop = FALSE]
  gender <- .gd_groups(map, lead$author)
  data.frame(row = lead$paper, key = toupper(gender),
             label = sprintf("%s author %s", if (last) "Last" else "First", gender), stringsAsFactors = FALSE)
}

.cp_north_south <- function(papers, sep) {
  data <- .bb_check(papers)
  .bb_needs(data, "AU_CO")
  countries <- .bb_paper_countries(data, sep)
  held <- data.frame(row = countries$paper, country = .cp_key(countries$name, "country"), stringsAsFactors = FALSE)
  known <- held$country %in% c(.cp_north, .cp_key(c(.sc_countries, .oa_countries), "country"), .cp_key(.bb_map_names, "country"))
  if (any(!known)) {
    unknown <- unique(held$country[!known])
    message(sprintf("compare: %s not known as countries, left out: %s%s", format(length(unknown), big.mark = ","),
                    paste(utils::head(unknown, 5L), collapse = ", "), if (length(unknown) > 5L) ", ..." else ""))
  }
  held <- held[known, , drop = FALSE]
  north <- seq_along(countries$count) %in% held$row[held$country %in% .cp_north]
  south <- seq_along(countries$count) %in% held$row[!(held$country %in% .cp_north)]
  placed <- which(north | south)
  label <- ifelse(north & south, "South and North", ifelse(south, "Global South", "Global North"))[placed]
  data.frame(row = placed, key = toupper(label), label = label, stringsAsFactors = FALSE)
}

# The groups asked for: a list of keys named by the label of its group. `counted` is the values of the papers of
# the years asked for, from which the groups are taken when none is named.
.cp_groups <- function(groups, counted, compare) {
  label_of <- \(keys) {
    vapply(keys, \(key) {
      written <- table(counted$label[counted$key == key])
      if (length(written) == 0L) NA_character_ else names(written)[which.max(written)]
    }, character(1), USE.NAMES = FALSE)
  }
  if (nrow(counted) == 0L) .bad_input(sprintf("`compare` needs two groups or more; no paper has a value of %s", compare))
  if (is.null(groups)) {
    sizes <- table(counted$key)
    ranked <- names(sizes)[order(-as.integer(sizes), names(sizes), method = "radix")]
    keys <- switch(compare, gender = , gender_last = intersect(c("FEMALE", "MALE"), ranked),
                   north_south = intersect(c("GLOBAL SOUTH", "GLOBAL NORTH", "SOUTH AND NORTH"), ranked),
                   utils::head(ranked, 3L))
    found <- stats::setNames(as.list(keys), label_of(keys))
  } else {
    if (!(is.atomic(groups) || is.list(groups)) || length(groups) == 0L || anyNA(unlist(groups)) || any(lengths(groups) == 0L)) {
      .bad_input("`groups` must be values, such as c(\"Finland\", \"Sweden\"), or a named list of values")
    }
    if (is.list(groups) && (is.null(names(groups)) || !all(nzchar(names(groups))))) {
      .bad_input("every group of a list must be named: groups = list(Nordic = c(\"Finland\", \"Sweden\"), Baltic = \"Estonia\")")
    }
    found <- lapply(groups, .cp_key, compare = compare)
    absent <- unlist(lapply(groups, as.character), use.names = FALSE)[!(unlist(found, use.names = FALSE) %in% counted$key)]
    # A list names each group by hand, and a year or a country of it may have no paper; a value that is a group must have some.
    if (length(absent) > 0L && !is.list(groups)) {
      .bad_input(sprintf("no paper has %s \"%s\"", compare, paste(absent, collapse = "\", \"")))
    }
    empty <- names(found)[!vapply(found, \(keys) any(keys %in% counted$key), logical(1))]
    if (length(empty) > 0L) .bad_input(sprintf("no paper is in the group \"%s\"", paste(empty, collapse = "\", \"")))
    if (is.null(names(found))) names(found) <- label_of(unlist(found, use.names = FALSE))
    unnamed <- !nzchar(names(found))
    names(found)[unnamed] <- label_of(unlist(found[unnamed], use.names = FALSE))
  }
  if (length(found) < 2L) .bad_input(sprintf("`compare` needs two groups or more; by %s there %s", compare,
                                             if (length(found) == 0L) "is none" else sprintf("is one, \"%s\"", names(found))))
  if (anyDuplicated(names(found)) > 0L) .bad_input(sprintf("the group \"%s\" is given twice", names(found)[duplicated(names(found))][1L]))
  found
}

# What an analysis says of one group starts with the name of the group; its class stays.
.cp_named <- function(expr, group) {
  named <- \(condition) {
    condition$message <- sprintf("%s: %s", group, conditionMessage(condition))
    condition
  }
  withCallingHandlers(expr,
    message = \(said) {
      message(named(said))
      invokeRestart("muffleMessage")
    },
    warning = \(said) {
      warning(named(said))
      invokeRestart("muffleWarning")
    })
}

.compared <- function(subject, data, chosen, plot, span, drop, compare, groups, given) {
  .bb_one_string(compare, "compare")
  if (!is.data.frame(data) || .rf_is_table(data)) .bad_input("`compare` needs the papers, one row per paper")
  if (!is.null(given$cited)) .bad_input("`compare` reads the references of each group from its papers: leave `cited` out")
  if (!(isTRUE(plot) || isFALSE(plot) || (is.character(plot) && length(plot) == 1L && !is.na(plot)))) {
    .bad_input("`plot` must be TRUE, FALSE or the kind of a figure, such as \"bar\"")
  }
  prefix <- .subjects[[subject]]$prefix
  whole <- paste0(prefix, "_", chosen) %in% .cp_whole
  reason <- "is measured against the whole corpus, not within a group"
  if (all(whole)) .bad_input(sprintf("%s() cannot `compare` %s: it %s", subject, paste(dQuote(chosen, FALSE), collapse = ", "), reason))
  papers <- data_tidy(data)
  compare <- .bb_tidy_names(compare)
  values <- .cp_values(papers, compare, given$sep %||% ";")
  # The papers of the years asked for are counted; the analysis is given the years itself.
  papers$.row <- seq_len(nrow(papers))
  # The years are read in the column the analysis reads them in.
  year <- .bb_tidy_names(given$year %||% "year")
  dated <- .bb_drop(.bb_span(papers, span, year), drop, year)$.row
  counted <- values[values$row %in% dated, , drop = FALSE]
  wanted <- .cp_groups(groups, counted, compare)
  rows <- lapply(wanted, \(keys) sort(unique(values$row[values$key %in% keys])))
  within <- lapply(rows, intersect, y = dated)
  sizes <- lengths(within)
  times <- tabulate(unlist(within, use.names = FALSE), nbins = nrow(papers))
  number <- \(x) format(x, big.mark = ",", trim = TRUE)
  message(sprintf("%s(): compared by %s: %s%s%s", subject, compare,
                  paste(sprintf("%s %s papers", names(sizes), vapply(sizes, number, character(1))), collapse = "; "),
                  if (any(times > 1L)) sprintf("; %s in more than one group", number(sum(times > 1L))) else "",
                  if (length(dated) > sum(times > 0L)) sprintf("; %s in none", number(length(dated) - sum(times > 0L))) else ""))
  made <- Map(\(at, group) {
    tryCatch(.cp_named(do.call(.subject, c(list(subject, data[at, , drop = FALSE], chosen[!whole], FALSE, span, drop), given)), group),
             scientometrics_bad_input = \(refusal) refusal)
  }, rows, names(rows))
  refused <- vapply(made, inherits, logical(1), what = "condition")
  if (all(refused)) .bad_input(sprintf("%s() could be run on none of the groups: %s", subject, conditionMessage(made[[1L]])))
  skipped <- rbind(
    data.frame(left_out = names(made)[refused], reason = vapply(made[refused], conditionMessage, character(1), USE.NAMES = FALSE),
               stringsAsFactors = FALSE),
    data.frame(left_out = chosen[whole], reason = rep(reason, sum(whole)), stringsAsFactors = FALSE))
  result <- structure(made[!refused], class = "scientometrics_comparison", subject = subject, analysis = chosen[!whole],
                      compare = compare, skipped = skipped,
                      papers = data.frame(group = names(sizes), papers = unname(sizes),
                                          percent_papers = 100 * unname(sizes) / length(dated), stringsAsFactors = FALSE))
  if (isTRUE(plot)) {
    # As for one corpus: a result that holds nothing to draw is still the result.
    tryCatch(print(.cp_figures(result, \(part) .figure_made(part, plot))), scientometrics_bad_input = \(refusal) {
      warning(warningCondition(sprintf("no figure is drawn: %s", conditionMessage(refusal)),
                               class = "scientometrics_no_figure", call = NULL))
    })
  } else if (is.character(plot)) {
    print(.cp_figures(result, \(part) .figure_made(part, plot)))
  }
  result
}

# ---- the result ------------------------------------------------------------------------------------

.cp_parts <- function(x) {
  parts <- unclass(x)
  attributes(parts) <- list(names = names(x))
  parts
}

# "Finland (28 papers)", for each group there is a result of.
.cp_titles <- function(x) {
  counts <- attr(x, "papers")
  sprintf("%s (%s papers)", names(x), format(counts$papers[match(names(x), counts$group)], big.mark = ",", trim = TRUE))
}

# One table of every group, one under the other, with the group in the first column.
.cp_stack <- function(tables) {
  tables <- Filter(Negate(is.null), tables)
  columns <- unique(unlist(lapply(tables, names), use.names = FALSE))
  # A table that has a column `group` of its own keeps it.
  first <- if ("group" %in% columns) "compared" else "group"
  stacked <- do.call(rbind, c(unname(Map(\(table, group) {
    ranked <- as.data.frame(table)
    class(ranked) <- "data.frame"
    ranked[setdiff(columns, names(ranked))] <- rep(list(rep(NA, nrow(ranked))), length(setdiff(columns, names(ranked))))
    cbind(stats::setNames(data.frame(rep(group, nrow(ranked)), stringsAsFactors = FALSE), first), ranked[columns])
  }, tables, names(tables))), list(make.row.names = FALSE)))
  stacked <- .bb_as_table(stacked)
  attr(stacked, "ranking") <- attr(tables[[1L]], "ranking")
  attr(stacked, "asked") <- attr(tables[[1L]], "asked")
  stacked
}

.cp_get <- function(x, analysis, measure, table) {
  # A group too small for one of the analyses has no table of it: it is named, and the other groups are given.
  held <- lapply(.cp_parts(x), \(part) tryCatch({
    found <- get_results(part, analysis = analysis, measure = measure, table = table)
    if (is.data.frame(found)) list(found) else .cp_parts(found)
  }, scientometrics_bad_input = \(refusal) refusal))
  without <- vapply(held, inherits, logical(1), what = "condition")
  if (all(without)) stop(held[[1L]])
  if (any(without)) {
    message(sprintf("get_results: no such table for %s", paste(dQuote(names(held)[without], FALSE), collapse = ", ")))
  }
  held <- held[!without]
  tables <- unique(unlist(lapply(held, names), use.names = FALSE))
  if (is.null(tables)) return(.cp_stack(lapply(held, `[[`, 1L)))
  structure(lapply(stats::setNames(nm = tables), \(name) .cp_stack(lapply(held, \(one) one[[name]]))),
            class = c("scientometrics_table_list", "list"))
}

# The figures of the groups, each titled by its group; `draw` gives the figure, or the figures, of one part.
.cp_figures <- function(x, draw) {
  titled <- \(figure, title) figure + ggplot2::labs(title = title) +
    ggplot2::theme(plot.title = ggplot2::element_text(size = 12, face = "bold", hjust = 0), plot.title.position = "plot")
  # A group there is nothing to draw of is named in a warning; what every group refuses is refused.
  refusals <- list()
  made <- Map(\(part, group) {
    if (inherits(part, "scientometrics_bundle")) {
      figures <- .bundle_figures(.cp_parts(part), draw)
      return(stats::setNames(figures, sprintf("%s: %s", group, names(figures))))
    }
    tryCatch(stats::setNames(list(draw(part)), group), scientometrics_bad_input = \(refusal) {
      refusals[[group]] <<- refusal
      list()
    })
  }, .cp_parts(x), names(x))
  if (length(refusals) == length(made)) stop(refusals[[1L]])
  invisible(Map(\(refusal, group) {
    warning(warningCondition(sprintf("no figure is drawn for the group \"%s\": %s", group, conditionMessage(refusal)),
                             class = "scientometrics_no_figure", call = NULL))
  }, refusals, names(refusals)))
  drawn <- Map(\(figures, title) {
    do.call(c, unname(Map(\(figure, name) {
      if (inherits(figure, "ggplot")) return(stats::setNames(list(titled(figure, title)), name))
      inner <- .cp_parts(figure)
      stats::setNames(lapply(inner, titled, title = title), sprintf("%s: %s", name, names(inner) %||% seq_along(inner)))
    }, figures, names(figures))))
  }, made, .cp_titles(x))
  figures <- do.call(c, unname(drawn))
  if (length(figures) == 0L) .no_figure("no analysis of this result has a figure")
  structure(figures, class = "scientometrics_figures")
}

#' Compare analyses between groups of papers
#'
#' @description
#' A comparison applies one analysis to several groups of papers. `compare` is an
#' argument of every subject function: [authors()], [authorship()],
#' [keywords()], [vocabulary()], [themes()], [references()], [citations()],
#' [sources()], [countries()], [institutions()] and [field()].
#'
#' | `compare` | Groups |
#' |---|---|
#' | `"gender"` | Gender of the first author, female and male, from [gender_infer()]. |
#' | `"gender_last"` | Gender of the last author. |
#' | `"north_south"` | Global South, Global North, and papers with authors in both. |
#' | A column, such as `"journal"`, `"country"`, `"type"` or `"year"` | The three values with most papers, or the values in `groups`. |
#' | `"origin"` | The corpora combined by [data_merge()]. |
#'
#' @section Groups:
#' The argument `groups` selects values, such as `groups = c("Finland",
#' "Sweden")`. A named list combines several values in one group, such as
#' `groups = list(early = 2007:2016, late = 2017:2026)`. Capitals are ignored.
#' The values for `"gender"` are `"female"`, `"male"` and `"unassigned"`.
#'
#' @section Interpretation:
#' * Each group is analysed as a separate corpus. A newcomer, for example, is an
#'   author without earlier papers in the group.
#' * Groups consist of papers. `authors(data, compare = "gender")` describes all
#'   authors of papers with a woman or a man as first author. Women and men are
#'   compared as authors with `gender = "compared"` in [author_hindex()],
#'   [author_positions()] and the analyses of [authorship()].
#' * Counts and the h-index increase with the number of papers. Groups of
#'   different size are compared by proportions, means and rates.
#' * The comparison is descriptive, without a significance test.
#' * A paper with several values, such as two countries, belongs to several
#'   groups.
#' * Percentiles, normalised citations, disruption and local citations refer to
#'   all papers of a corpus and are unavailable within groups.
#'
#' @section Global South and Global North:
#' The Global North comprises the developed economies in the classification of UNCTAD: Europe,
#' Northern America, Israel, Japan, the Republic of Korea, Australia and New
#' Zealand. The Global South comprises all other countries, including China,
#' Singapore and Turkey. The classification of UNCTAD serves statistical purposes
#' and does not use the two names. Papers are grouped by the countries of all
#' authors. Other definitions are specified with `compare = "country"` and
#' `groups = list(...)`.
#'
#' @param x,object Result of a subject function with `compare`.
#' @param n Number of rows printed of each table. Default `NULL`, the number set
#'   in the analysis.
#' @param row.names,optional Unused.
#' @param table Name of another table of the analysis. Default `NULL`, the main
#'   table.
#' @param analysis For `as.data.frame()` of a subject that ran several
#'   analyses: the analysis whose table is handed over, such as
#'   `"descriptives"`. Default `NULL`: the only analysis, when there is one.
#' @param options Chunk options, supplied by knitr.
#' @param ... For `plot()`, arguments of the figure, such as `type`, `measure` or
#'   `n`. Unused by the other methods.
#'
#' @return A subject function with `compare` returns a
#'   `scientometrics_comparison`, a list with the result of each group.
#'   * `print()`: the result of each group; returns `x` invisibly.
#'   * `as.data.frame()`: the main table of all groups as one data frame, with
#'     the first column `group`; for a subject that ran several analyses, the
#'     table of `analysis`.
#'   * [get_results()]: the main table or another table of all groups, with the
#'     first column `group`.
#'   * `plot()`: a `scientometrics_figures`, with one or more figures per group.
#'   * `summary()`: a data frame with one row per group: `group`, `papers` and
#'     `percent_papers`, the percentage of the papers within `span` and `drop`.
#'   * `knit_print()`: the tables of each group, for a document.
#'
#'   The first column is `compared` for tables with a column `group` of their
#'   own. Groups with too few papers for the analysis, and analyses that require
#'   the whole corpus, are omitted; `print()` lists them with the reason.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid `compare` or `groups`; a value or
#'   group without papers; fewer than two groups; only analyses that require the
#'   whole corpus; no group with enough papers for the analysis.
#' * Warning `scientometrics_no_figure`: a group or analysis without a figure.
#' * Message: number of papers in each group, in several groups and in none.
#'
#' @seealso [data_subset()] for one group alone; [gender_descriptives()] for
#'   the teams and citations of papers led by women and by men, with intervals.
#'
#' @examples
#' ct <- computational_thinking
#' south_north <- keywords(ct, analysis = "descriptives", compare = "north_south",
#'                         n = 5, remove = "computational thinking")
#' south_north
#' get_results(south_north)
#' plot(south_north)
#' summary(south_north)
#' # Two countries, and two periods
#' authorship(ct, analysis = "collaboration", compare = "country", groups = c("Finland", "Sweden"))
#' sources(ct, analysis = "descriptives", compare = "year",
#'         groups = list(early = 2007:2016, late = 2017:2026))
#' @name compare
#' @aliases scientometrics_comparison
NULL

#' @rdname compare
#' @export
print.scientometrics_comparison <- function(x, n = NULL, ...) {
  cat(sprintf("%s(): %s, compared by %s\n", attr(x, "subject"), paste(attr(x, "analysis"), collapse = ", "), attr(x, "compare")))
  invisible(Map(\(part, title) {
    cat(sprintf("\n---- %s ----\n", title))
    if (inherits(part, "scientometrics_bundle")) print(part) else print(part, n = n)
  }, .cp_parts(x), .cp_titles(x)))
  skipped <- attr(x, "skipped")
  if (nrow(skipped) > 0L) cat("\nLeft out:\n", sprintf("  %s: %s\n", skipped$left_out, skipped$reason), sep = "")
  cat("\nAll groups in one table: get_results(x)\n")
  invisible(x)
}

#' @rdname compare
#' @export
as.data.frame.scientometrics_comparison <- function(x, row.names = NULL, optional = FALSE, ..., table = NULL,
                                                    analysis = NULL) {
  first <- .cp_parts(x)[[1L]]
  if (inherits(first, "scientometrics_bundle")) {
    if (is.null(analysis) && length(first) > 1L) {
      .bad_input(sprintf("this result holds several analyses: name one in `analysis`, such as as.data.frame(x, analysis = \"%s\")",
                         names(first)[1L]))
    }
    if (!is.null(analysis)) {
      .bb_one_string(analysis, "analysis")
      if (!analysis %in% names(first)) {
        .bad_input(sprintf("there is no analysis \"%s\"; there are %s", analysis, paste(dQuote(names(first), FALSE), collapse = ", ")))
      }
    }
    found <- .cp_get(x, analysis %||% names(first), NULL, table)
  } else {
    if (!is.null(analysis)) .bad_input("`analysis` chooses among the analyses of a subject; this result is one analysis")
    found <- .cp_get(x, table %||% names(.bb_tables(first))[1L], NULL, NULL)
  }
  class(found) <- "data.frame"
  found
}

#' @rdname compare
#' @export
summary.scientometrics_comparison <- function(object, ...) attr(object, "papers")

#' @rdname compare
#' @export
plot.scientometrics_comparison <- function(x, ...) .cp_figures(x, \(part) graphics::plot(part, ...))

#' @rdname compare
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_comparison <- function(x, options = list(), n = NULL, ...) {
  if (inherits(.cp_parts(x)[[1L]], "scientometrics_bundle")) return(knitr::normal_print(x))
  rows <- .kn_rows(n, options)
  skipped <- attr(x, "skipped")
  .kn_output(c(unlist(Map(\(part, title) c(.kn_title(title), "<div style=\"overflow-x: auto;\">", .kn_result_tables(part, rows), "</div>"),
                          .cp_parts(x), .cp_titles(x)), use.names = FALSE),
               if (nrow(skipped) > 0L) .kn_notes(sprintf("Left out: %s: %s", skipped$left_out, skipped$reason))))
}
