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
      whole <- is.finite(column) & abs(column - round(column)) < 1e-9
      return(ifelse(is.na(column), "", ifelse(is.infinite(column), ifelse(column > 0, "Inf", "-Inf"),
             ifelse(whole, formatC(column, format = "f", digits = 0, big.mark = if (is_year) "" else ","),
                    ifelse(abs(column) < 1, formatC(column, format = "fg", digits = 3),
                           formatC(column, format = "f", digits = 2, big.mark = ","))))))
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
.kn_result_tables <- function(x, n = 20) {
  about <- attr(x, "describe")
  tables <- get_results(x)
  if (is.data.frame(tables)) tables <- stats::setNames(list(tables), names(x)[1L])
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
  unlist(Map(\(table, name, first) .kn_table(table, if (first) about$title else name, n),
             tables, names(tables), seq_along(tables) == 1L), use.names = FALSE)
}

#' Results in a Quarto or R Markdown document
#'
#' @description
#' In a document, a result of this package is shown as tables, one for each
#' of its data frames, with its title above; the console keeps the text
#' print methods. knitr calls these methods itself: a chunk that ends with
#' `describe(papers)` or `analysis(papers)` shows tables, with no `##` text.
#'
#' @param x A result of the package.
#' @param options The chunk options, given by knitr.
#' @param n Rows shown of each table. Default 20.
#' @param ... Unused.
#'
#' @return A `knit_asis` object: the HTML of the tables.
#'
#' @examples
#' papers <- data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))
#' if (requireNamespace("knitr", quietly = TRUE)) knitr::knit_print(growth(papers))
#' @name knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_result <- function(x, options = list(), n = 20, ...) {
  .kn_output(.kn_result_tables(x, n))
}

#' @rdname knit_print
#' @exportS3Method knitr::knit_print
knit_print.scientometrics_analysis <- function(x, options = list(), n = 20, ...) {
  # As print() shows it in brief: the corpus, the most cited papers and the first table of each field.
  parts <- unclass(x)
  shown <- lapply(parts, \(part) unclass(part)[[1L]])
  lines <- c(sprintf("<p><strong>Analysis of %s papers</strong></p>", format(attr(x, "papers"), big.mark = ",")),
             unlist(lapply(shown, \(result) .kn_result_tables(result, n)), use.names = FALSE),
             sprintf("<p><em>Every table: summary(x, \"authors\") and the like; parts: %s.</em></p>",
                     paste(names(parts), collapse = ", ")))
  .kn_output(lines)
}
