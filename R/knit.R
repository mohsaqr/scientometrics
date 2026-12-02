# ---- results in a document: tables, not console text ---------------------------------

# In a Quarto or R Markdown document a result is shown as what it is, a set of data frames:
# each one an HTML table with its title, numbers written for reading. The console keeps the
# text print methods. knitr calls these methods on its own; nothing is needed in the document.

# Numbers as a reader writes them: whole numbers with thousands separated (not years), other
# numbers at two decimals, three significant digits below one; text cut at `chars` characters.
.kn_written <- function(table, chars = 80L) {
  year_like <- grepl("year|cohort|period|^start$|^end$|^(first|last)_cited$", names(table))
  table[] <- Map(\(column, is_year) {
    if (is.list(column)) column <- vapply(column, \(v) paste(v, collapse = "; "), character(1))
    if (is.numeric(column)) {
      # A whole number is exactly whole: a p-value of 6e-10 is not 0 (so no tolerance here).
      whole <- is.finite(column) & column == round(column)
      return(ifelse(is.na(column), "", ifelse(is.infinite(column), ifelse(column > 0, "Inf", "-Inf"),
             ifelse(whole, formatC(column, format = "f", digits = 0, big.mark = if (is_year) "" else ","),
                    ifelse(abs(column) < 0.001, formatC(column, format = "e", digits = 2),
                    ifelse(abs(column) < 1, formatC(column, format = "fg", digits = 3),
                           formatC(column, format = "f", digits = 2, big.mark = ",")))))))
    }
    if (is.logical(column)) return(ifelse(is.na(column), "", ifelse(column, "yes", "no")))
    column <- as.character(column)
    ifelse(is.na(column), "", .bb_short(column, chars))
  }, table, year_like)
  table
}

# One data frame as an HTML table, with a title above it and, when it is cut, how much is shown.
.kn_table <- function(table, title = NULL, n = Inf, chars = 80L) {
  rows <- nrow(table)
  shown <- utils::head(table, n)
  html <- knitr::kable(.kn_written(shown, chars), format = "html", row.names = FALSE, escape = TRUE,
                       align = ifelse(vapply(shown, is.numeric, logical(1)), "r", "l"),
                       table.attr = 'class="table table-sm table-striped"')
  c(if (!is.null(title)) sprintf("<p><strong>%s</strong></p>", .kn_escape(title)),
    html,
    if (rows > nrow(shown)) sprintf("<p><em>%s of %s rows shown.</em></p>", nrow(shown), format(rows, big.mark = ",")))
}

.kn_escape <- function(text) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", text, fixed = TRUE), fixed = TRUE),
                                  fixed = TRUE)

# Raw HTML, so that the document's Markdown never reads a cell such as "(2019)" or "1." as Markdown.
.kn_output <- function(lines) knitr::asis_output(paste0("\n```{=html}\n", paste(lines, collapse = "\n"), "\n```\n"))

# The tables of one result as a reader should see them: the corpus summary as sections, growth in
# words, every other table as it is.
.kn_result_tables <- function(x, n = NULL) {
  about <- attr(x, "describe")
  tables <- .bb_tables(x)
  # A ranking is shown whole: the entries asked for are the entries shown. Any other table shows 20 rows.
  if (!is.null(n)) n <- .bb_n(n)
  rows <- c(n %||% if (.bb_is_ranking(x)) Inf else 20, rep(n %||% 20, length(tables) - 1L))
  if (identical(about$kind, "describe") && "section" %in% names(tables[[1L]])) {
    corpus <- tables[[1L]]
    corpus$value <- .bb_corpus_values(corpus)
    corpus$percent <- ifelse(is.na(corpus$percent), "", sprintf("%.1f%%", corpus$percent))
    names(corpus)[names(corpus) == "percent"] <- "share"
    return(c(.kn_table(corpus, about$title)))
  }
  if (identical(about$kind, "growth")) {
    return(c(.kn_table(.bb_growth_lines(x, tables[[1L]]), about$title),
             if (!is.null(x$fitted)) .kn_table(data.frame(year = x$fitted$year, papers = x$fitted$papers,
                                                          fitted = round(x$fitted$fitted)),
                                               "Papers per year, observed and fitted")))
  }
  if (about$kind %in% c("field_status", "keyword_status", "author_status") && "trend" %in% names(tables[[1L]])) {
    return(c(.kn_table(.ft_lines(x), about$title, n = Inf)))
  }
  unlist(Map(\(table, name, first, shown) .kn_table(table, if (first) about$title else name, shown),
             tables, names(tables), seq_along(tables) == 1L, rows), use.names = FALSE)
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
#' characters. A ranking of entries is shown whole; any other table longer
#' than 20 rows (or `n`) shows its first rows and says how many there are. The corpus summary of [keyword_descriptives()] is shown by its
#' sections, [field_growth()] in words with the fitted counts as a second table,
#' and a status verb by its lines.
#'
#' An analysis ([data_descriptives()]) is shown as its print method shows it, in
#' brief: the first result of each of its parts (the corpus, the
#' citations, the sources, the authors, ...) with its tables, then a line
#' naming the parts. The HTML is written as raw
#' HTML (a fenced `{=html}` block), so that the document's Markdown never
#' reads a cell such as `(2019)` or `1.` as Markdown.
#'
#' @param x A result of the package: a `scientometrics_result` or a
#'   `scientometrics_analysis`.
#' @param options The chunk options, given by knitr. Not used.
#' @param n The number of rows shown of each table, a whole number. Default
#'   `NULL`: every row of a ranking (the entries asked for are the entries shown)
#'   and the first 20 rows of any other table.
#' @param ... Not used.
#'
#' @return A `knit_asis` object, the HTML of the tables as one string,
#'   which knitr writes into the document. Raises no classed error of its
#'   own.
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
knit_print.scientometrics_result <- function(x, options = list(), n = NULL, ...) {
  .kn_output(.kn_result_tables(x, n))
}

#' @rdname knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_table <- function(x, options = list(), ...) {
  # A table of get_results(): the ranking of a result whole, since its rows are the entries asked for; of any
  # other table every row up to 50, the first 20 of a longer one (chunk option `rows` says otherwise). A wide
  # table scrolls sideways.
  ranking <- isTRUE(attr(x, "ranking"))
  class(x) <- "data.frame"
  rows <- options$rows %||% (if (ranking || nrow(x) <= 50L) Inf else 20L)
  .kn_output(c("<div style=\"overflow-x: auto;\">", .kn_table(x, n = rows, chars = options$chars %||% 80L), "</div>"))
}

#' @rdname knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_analysis <- function(x, options = list(), n = NULL, ...) {
  # As print() shows it in brief: the corpus, the most cited papers and the first table of each field.
  parts <- unclass(x)
  shown <- lapply(parts, \(part) unclass(part)[[1L]])
  lines <- c(sprintf("<p><strong>Analysis of %s papers</strong></p>", format(attr(x, "papers"), big.mark = ",")),
             unlist(lapply(shown, \(result) .kn_result_tables(result, n)), use.names = FALSE),
             sprintf("<p><em>Every table: summary(x, \"authors\") and the like; parts: %s.</em></p>",
                     paste(names(parts), collapse = ", ")))
  .kn_output(lines)
}
