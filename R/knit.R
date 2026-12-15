# ---- results in a document: tables, not console text ---------------------------------

# In a Quarto or R Markdown document a result is shown as what it is, a set of data frames:
# each one an HTML table with its title, numbers written for reading. The console keeps the
# text print methods. knitr calls these methods on its own; nothing is needed in the document.

# Numbers as a reader writes them: whole numbers with thousands separated (not years), other
# numbers at two decimals, three significant digits below one; text cut at `chars` characters.
.kn_written <- function(table, chars = 80L) {
  # A year or a seed is never written "2,026", whether its column or its measure names it
  # (.bb_never_separated(), the one helper for this, in describe.R).
  year_like <- unlist(Map(.bb_year_column, names(table), table), use.names = FALSE)
  by_measure <- .bb_year_rows(table)
  # A note is read whole: it says what a number is, and half of it says nothing.
  table[] <- Map(\(column, is_year, whole_text) {
    if (is.list(column)) column <- vapply(column, \(v) paste(v, collapse = "; "), character(1))
    if (is.numeric(column)) {
      # A whole number is exactly whole: a p-value of 6e-10 is not 0 (so no tolerance here).
      whole <- is.finite(column) & column == round(column)
      return(ifelse(is.na(column), "", ifelse(is.infinite(column), ifelse(column > 0, "Inf", "-Inf"),
             ifelse(whole, ifelse(is_year | by_measure, formatC(column, format = "f", digits = 0, big.mark = ""),
                                  formatC(column, format = "f", digits = 0, big.mark = ",")),
                    ifelse(abs(column) < 0.001, formatC(column, format = "e", digits = 2),
                    ifelse(abs(column) < 1, formatC(column, format = "fg", digits = 3),
                           ifelse(is_year | by_measure, sub("0$", "", formatC(column, format = "f", digits = 2, big.mark = "")),
                                  formatC(column, format = "f", digits = 2, big.mark = ","))))))))
    }
    if (is.logical(column)) return(ifelse(is.na(column), "", ifelse(column, "yes", "no")))
    column <- as.character(column)
    ifelse(is.na(column), "", if (whole_text) column else .bb_short(column, chars))
  }, table, year_like, names(table) == "note")
  table
}

# One data frame as an HTML table, with a title above it and, when it is cut, how much is shown and the calls
# that give every row. The rows shown are those of the one rule of the package, .bb_rows_of(): `n` is the `n`
# of knit_print(), NULL for the rule. `name` is the name of the table in its result.
.kn_table <- function(table, title = NULL, n = NULL, chars = 80L, name = NULL) {
  rows <- nrow(table)
  shown <- .bb_head(table, .bb_rows_of(table, n))
  class(shown) <- "data.frame"
  # Word boundaries let narrow HTML columns wrap without altering the data.
  labels <- .bb_sentence(gsub("_", " ", names(shown), fixed = TRUE))
  labels <- sub("^Cagr( |$)", "CAGR\\1", labels)
  html <- knitr::kable(.kn_written(shown, chars), col.names = labels, format = "html", row.names = FALSE, escape = TRUE,
                       align = ifelse(vapply(shown, is.numeric, logical(1)), "r", "l"),
                       table.attr = 'class="table table-sm table-striped"')
  c(.kn_title(title), html,
    if (rows > nrow(shown)) {
      sprintf("<p><em>%s of %s rows shown; %s.</em></p>", nrow(shown), format(rows, big.mark = ","),
              .kn_escape(sub("^.* more rows; ", "", .bb_more_rows(rows, nrow(shown), name))))
    })
}

.kn_escape <- function(text) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", text, fixed = TRUE), fixed = TRUE),
                                  fixed = TRUE)

.kn_title <- function(title) if (!is.null(title)) sprintf("<p><strong>%s</strong></p>", .kn_escape(title))

# The lines a result says beside its tables (.bb_notes()), each a paragraph; a name between backticks as code.
.kn_notes <- function(lines) {
  if (length(lines) == 0L) return(NULL)
  sprintf("<p>%s</p>", gsub("`([^`]+)`", "<code>\\1</code>", .kn_escape(lines)))
}

# Raw HTML, so that the document's Markdown never reads a cell such as "(2019)" or "1." as Markdown.
.kn_output <- function(lines) knitr::asis_output(paste0("\n```{=html}\n", paste(lines, collapse = "\n"), "\n```\n"))

# The tables of one result as a reader should see them: the corpus summary as sections, growth in
# words, every other table as it is.
.kn_result_tables <- function(x, n = NULL, combined = TRUE) {
  display <- function(table, title = NULL, n = NULL, name = NULL) {
    sections <- if (!combined) .bb_sections(table)
    if (is.null(sections)) return(.kn_table(table, title, n, name = name))
    c(.kn_title(title), unlist(Map(\(part, section) {
      if (is.character(part$share) && isTRUE(all(part$share == ""))) part$share <- NULL
      .kn_table(part, section, n, name = name)
    }, sections, names(sections)), use.names = FALSE))
  }
  about <- attr(x, "describe")
  tables <- .bb_tables(x)
  if (!is.null(n)) n <- .bb_n(n)
  # What the console print says beside the tables is said here too: above them and below them.
  notes <- .bb_notes(x)
  # The corpus, the growth and the status are shown whole, as print() shows them.
  if (identical(about$kind, "describe") && "section" %in% names(tables[[1L]])) {
    corpus <- tables[[1L]]
    class(corpus) <- "data.frame"
    corpus$value <- .bb_corpus_values(corpus)
    corpus$percent <- ifelse(is.na(corpus$percent), "", sprintf("%.1f%%", corpus$percent))
    names(corpus)[names(corpus) == "percent"] <- "share"
    return(display(corpus, about$title, n = Inf))
  }
  if (identical(about$kind, "growth")) {
    growth <- if (combined) .bb_growth_lines(x, tables[[1L]]) else .bb_growth_display(tables[[1L]], about$conf_level)
    return(c(display(growth, about$title, n = Inf),
             if (!is.null(x$fitted)) .kn_table(data.frame(year = x$fitted$year, papers = x$fitted$papers,
                                                          fitted = round(x$fitted$fitted)),
                                               "Papers per year, observed and fitted", n = Inf)))
  }
  if (about$kind %in% c("field_status", "keyword_status", "author_status") && "trend" %in% names(tables[[1L]])) {
    return(c(.kn_title(about$title), .kn_notes(notes$above), display(.ft_lines(x), n = Inf), .kn_notes(notes$below)))
  }
  # Every other result: each table to the rows of the one rule of the package (.bb_rows_of()), as print() shows it.
  c(.kn_title(about$title), .kn_notes(notes$above),
    unlist(Map(\(table, name, first) display(table, if (!first) name, n, name = name),
               tables, names(tables), seq_along(tables) == 1L), use.names = FALSE),
    .kn_notes(notes$below))
}

#' Show a result as HTML tables in a Quarto or R Markdown document
#'
#' @description
#' In a document, a result of this package is shown as tables, one for each
#' of its data frames, with its title above; the console keeps the text
#' print methods. knitr calls these methods itself: a chunk that ends with
#' `field_descriptives(papers)` or `data_descriptives(papers)` shows tables, with no `##` text,
#' and nothing needs to be written in the document to have them.
#'
#' @details
#' Each table of the result ([get_results()]) is one HTML table: the first
#' under the title of the result, the others under their names. The numbers
#' are written for reading: whole numbers with a comma between thousands
#' (but not in a column of years), other numbers at two decimals, and
#' numbers below one at three significant digits; `TRUE` and `FALSE` are
#' `yes` and `no`, a missing value is an empty cell, and text is cut at 80
#' characters. The rows shown are those `print()` shows in the console: a
#' ranking of entries whole; any other table whole when it has at most 50
#' rows (or the `n` the result was made with, when that is more), and a
#' longer one to its first 20 rows (or that `n`), with a line that says how
#' many there are and the call that shows them all. A table taken with
#' [get_results()], and the list of them, are shown by the same rule. The
#' corpus summary of [keyword_descriptives()] is shown by its sections,
#' [field_growth()] in words with the fitted counts as a second table, and a
#' status verb ([field_trends()] and the like) by its lines. What `print()`
#' says beside the tables in the console, such as a correction that could not
#' be computed, is written in the document as well.
#'
#' An analysis ([data_descriptives()]) is shown as its print method shows it, in
#' brief: the first result of each of its parts (the corpus, the
#' citations, the sources, the authors, ...) with its tables, then a line
#' naming the parts. The HTML is written as raw
#' HTML (a fenced `{=html}` block), so that the document's Markdown never
#' reads a cell such as `(2019)` or `1.` as Markdown.
#'
#' @param x A result of the package: a `scientometrics_result`, a
#'   `scientometrics_analysis`, a subject bundle, or a table or the list of tables that
#'   [get_results()] returns.
#' @param options The chunk options, given by knitr. Two are read: `rows`,
#'   the rows shown of each table, as `n` below (in a Quarto chunk,
#'   `#| rows: all`); and, for a table or a list of tables of
#'   [get_results()], `chars`, the characters a text is cut at (default 80).
#' @param n The rows shown of each table: a whole number of 1 or more, or
#'   `Inf` or `"all"` for every row. Default `NULL`: the chunk option `rows`
#'   when there is one, and otherwise every row of a ranking and of a table
#'   of at most 50 rows, and the first 20 rows of a longer one (50 and 20
#'   are the `n` the result was made with, when that is more).
#' @param combined With `FALSE`, show each section under its own heading.
#'   This is the default for subject bundles. For a single result the
#'   default is one table with a section column.
#' @param ... Not used.
#'
#' @return A `knit_asis` object, the HTML of the tables as one string,
#'   which knitr writes into the document. Raises
#'   `scientometrics_bad_input` when `n` or the chunk option `rows` is not a
#'   whole number of 1 or more, `Inf` or `"all"`.
#'
#' @examples
#' papers <- data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))
#' grown <- field_growth(papers)
#' if (requireNamespace("knitr", quietly = TRUE)) knitr::knit_print(grown)
#' if (requireNamespace("knitr", quietly = TRUE)) {
#'   authors <- data.frame(AU = c("KIM J;LEE A", "KIM J", "PARK S"), PY = c(2020, 2021, 2022))
#'   top <- author_descriptives(authors)
#'   knitr::knit_print(top, n = 2)
#' }
#' @seealso [get_results()] for the tables of a result as data frames.
#' @name knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_result <- function(x, options = list(), n = NULL, ..., combined = TRUE) {
  .bb_check_combined(combined)
  .kn_output(.kn_result_tables(x, .kn_rows(n, options), combined))
}

#' @rdname knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_bundle <- function(x, options = list(), n = NULL, ..., combined = FALSE) {
  .bb_check_combined(combined)
  .kn_output(.kn_bundle_tables(x, .kn_rows(n, options), combined))
}

.kn_bundle_tables <- function(x, rows, combined) {
  skipped <- attr(x, "skipped")
  c(unlist(lapply(names(x), \(name) {
    part <- x[[name]]
    if (inherits(part, "scientometrics_result")) return(.kn_result_tables(part, rows, combined))
    if (is.data.frame(part)) return(.kn_table(part, name, rows))
    .kn_title(name)
  }), use.names = FALSE),
  if (nrow(skipped)) .kn_notes(sprintf("Left out: %s (%s)", skipped$analysis, skipped$reason)))
}

# The rows asked for in a document: `n` of knit_print(), or the chunk option `rows`; NULL for the rule of the
# package. Both are read by the one check of every `n`, so "all" and Inf are every row.
.kn_rows <- function(n, options) {
  if (!is.null(n)) return(.bb_n(n))
  if (!is.null(options$rows)) return(.bb_n(options$rows, "rows"))
  NULL
}

#' @rdname knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_table <- function(x, options = list(), n = NULL, ...) {
  # A table of get_results(), to the rows of the one rule of the package: the ranking of a result whole, any
  # other table whole up to 50 rows, a longer one to its first 20 (or the `n` its verb was called with). A
  # wide table scrolls sideways.
  .kn_output(c("<div style=\"overflow-x: auto;\">",
               .kn_table(x, n = .kn_rows(n, options), chars = options$chars %||% 80L), "</div>"))
}

#' @rdname knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_table_list <- function(x, options = list(), n = NULL, ...) {
  # The tables of get_results() without the name of one: each under its name, to the rows of the same rule.
  rows <- .kn_rows(n, options)
  tables <- unclass(x)
  .kn_output(unlist(lapply(names(tables), \(name) {
    c("<div style=\"overflow-x: auto;\">",
      .kn_table(tables[[name]], name, n = rows, chars = options$chars %||% 80L, name = name), "</div>")
  }), use.names = FALSE))
}

#' @rdname knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_analysis <- function(x, options = list(), n = NULL, ...) {
  # As print() shows it in brief: the corpus, the most cited papers and the first table of each field.
  parts <- unclass(x)
  shown <- lapply(parts, \(part) unclass(part)[[1L]])
  lines <- c(sprintf("<p><strong>Analysis of %s papers</strong></p>", format(attr(x, "papers"), big.mark = ",")),
             unlist(lapply(shown, \(result) .kn_result_tables(result, .kn_rows(n, options))), use.names = FALSE),
             sprintf("<p><em>Every table: summary(x, \"authors\") and the like; parts: %s.</em></p>",
                     paste(names(parts), collapse = ", ")))
  .kn_output(lines)
}
