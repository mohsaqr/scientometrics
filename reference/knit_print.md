# Show a result as HTML tables in a Quarto or R Markdown document

In a document, a result of this package is shown as tables, one for each
of its data frames, with its title above; the console keeps the text
print methods. knitr calls these methods itself: a chunk that ends with
`field_descriptives(papers)` or `data_descriptives(papers)` shows
tables, with no `##` text, and nothing needs to be written in the
document to have them.

## Usage

``` r
# S3 method for class 'scientometrics_result'
knit_print(x, options = list(), n = NULL, ...)

# S3 method for class 'scientometrics_table'
knit_print(x, options = list(), n = NULL, ...)

# S3 method for class 'scientometrics_table_list'
knit_print(x, options = list(), n = NULL, ...)

# S3 method for class 'scientometrics_analysis'
knit_print(x, options = list(), n = NULL, ...)
```

## Arguments

- x:

  A result of the package: a `scientometrics_result`, a
  `scientometrics_analysis`, or a table or the list of tables that
  [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
  returns.

- options:

  The chunk options, given by knitr. Two are read: `rows`, the rows
  shown of each table, as `n` below (in a Quarto chunk, `#| rows: all`);
  and, for a table or a list of tables of
  [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md),
  `chars`, the characters a text is cut at (default 80).

- n:

  The rows shown of each table: a whole number of 1 or more, or `Inf` or
  `"all"` for every row. Default `NULL`: the chunk option `rows` when
  there is one, and otherwise every row of a ranking and of a table of
  at most 50 rows, and the first 20 rows of a longer one (50 and 20 are
  the `n` the result was made with, when that is more).

- ...:

  Not used.

## Value

A `knit_asis` object, the HTML of the tables as one string, which knitr
writes into the document. Raises `scientometrics_bad_input` when `n` or
the chunk option `rows` is not a whole number of 1 or more, `Inf` or
`"all"`.

## Details

Each table of the result
([`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md))
is one HTML table: the first under the title of the result, the others
under their names. The numbers are written for reading: whole numbers
with a comma between thousands (but not in a column of years), other
numbers at two decimals, and numbers below one at three significant
digits; `TRUE` and `FALSE` are `yes` and `no`, a missing value is an
empty cell, and text is cut at 80 characters. The rows shown are those
[`print()`](https://rdrr.io/r/base/print.html) shows in the console: a
ranking of entries whole; any other table whole when it has at most 50
rows (or the `n` the result was made with, when that is more), and a
longer one to its first 20 rows (or that `n`), with a line that says how
many there are and the call that shows them all. A table taken with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md),
and the list of them, are shown by the same rule. The corpus summary of
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
is shown by its sections,
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md)
in words with the fitted counts as a second table, and a status verb
([`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
and the like) by its lines. What
[`print()`](https://rdrr.io/r/base/print.html) says beside the tables in
the console, such as a correction that could not be computed, is written
in the document as well.

An analysis
([`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md))
is shown as its print method shows it, in brief: the first result of
each of its parts (the corpus, the citations, the sources, the authors,
...) with its tables, then a line naming the parts. The HTML is written
as raw HTML (a fenced `{=html}` block), so that the document's Markdown
never reads a cell such as `(2019)` or `1.` as Markdown.

## See also

[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for the tables of a result as data frames.

## Examples

``` r
papers <- data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))
grown <- field_growth(papers)
if (requireNamespace("knitr", quietly = TRUE)) knitr::knit_print(grown)
#> [1] "\n```{=html}\n<p><strong>Growth of the production, 2015 to 2024</strong></p>\n<table class=\"table table-sm table-striped\">\n <thead>\n  <tr>\n   <th style=\"text-align:left;\"> what </th>\n   <th style=\"text-align:left;\"> value </th>\n   <th style=\"text-align:left;\"> detail </th>\n  </tr>\n </thead>\n<tbody>\n  <tr>\n   <td style=\"text-align:left;\"> Papers </td>\n   <td style=\"text-align:left;\"> 91 </td>\n   <td style=\"text-align:left;\"> in 10 years, 2015 to 2024 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:left;\"> Growth per year </td>\n   <td style=\"text-align:left;\"> 30.0% </td>\n   <td style=\"text-align:left;\"> 95% CI 27.8% to 32.3%; fitted to every year: the rate to report </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:left;\"> Doubling time </td>\n   <td style=\"text-align:left;\"> 2.6 years </td>\n   <td style=\"text-align:left;\"> 95% CI 2.5 years to 2.8 years </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:left;\"> Compound annual growth (CAGR) </td>\n   <td style=\"text-align:left;\"> 30.5% </td>\n   <td style=\"text-align:left;\"> from the first and last year only: 2015 (2 papers) to 2024 (22 papers) </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:left;\"> Mean of yearly changes </td>\n   <td style=\"text-align:left;\"> 31.8% </td>\n   <td style=\"text-align:left;\"> 95% CI 16.8% to 46.8%; unstable when a year has few papers </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:left;\"> Overdispersion </td>\n   <td style=\"text-align:left;\"> 0.0 </td>\n   <td style=\"text-align:left;\"> 1 is Poisson scatter; above 1 the intervals widen </td>\n  </tr>\n</tbody>\n</table>\n<p><strong>Papers per year, observed and fitted</strong></p>\n<table class=\"table table-sm table-striped\">\n <thead>\n  <tr>\n   <th style=\"text-align:right;\"> year </th>\n   <th style=\"text-align:right;\"> papers </th>\n   <th style=\"text-align:right;\"> fitted </th>\n  </tr>\n </thead>\n<tbody>\n  <tr>\n   <td style=\"text-align:right;\"> 2015 </td>\n   <td style=\"text-align:right;\"> 2 </td>\n   <td style=\"text-align:right;\"> 2 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2016 </td>\n   <td style=\"text-align:right;\"> 3 </td>\n   <td style=\"text-align:right;\"> 3 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2017 </td>\n   <td style=\"text-align:right;\"> 3 </td>\n   <td style=\"text-align:right;\"> 4 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2018 </td>\n   <td style=\"text-align:right;\"> 5 </td>\n   <td style=\"text-align:right;\"> 5 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2019 </td>\n   <td style=\"text-align:right;\"> 6 </td>\n   <td style=\"text-align:right;\"> 6 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2020 </td>\n   <td style=\"text-align:right;\"> 8 </td>\n   <td style=\"text-align:right;\"> 8 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2021 </td>\n   <td style=\"text-align:right;\"> 11 </td>\n   <td style=\"text-align:right;\"> 10 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2022 </td>\n   <td style=\"text-align:right;\"> 13 </td>\n   <td style=\"text-align:right;\"> 13 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2023 </td>\n   <td style=\"text-align:right;\"> 18 </td>\n   <td style=\"text-align:right;\"> 17 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2024 </td>\n   <td style=\"text-align:right;\"> 22 </td>\n   <td style=\"text-align:right;\"> 23 </td>\n  </tr>\n</tbody>\n</table>\n```\n"
#> attr(,"class")
#> [1] "knit_asis"
#> attr(,"knit_cacheable")
#> [1] NA
if (requireNamespace("knitr", quietly = TRUE)) {
  authors <- data.frame(AU = c("KIM J;LEE A", "KIM J", "PARK S"), PY = c(2020, 2021, 2022))
  top <- author_descriptives(authors)
  knitr::knit_print(top, n = 2)
}
#> [1] "\n```{=html}\n<p><strong>Authors: 3 of 3</strong></p>\n<table class=\"table table-sm table-striped\">\n <thead>\n  <tr>\n   <th style=\"text-align:right;\"> rank </th>\n   <th style=\"text-align:left;\"> name </th>\n   <th style=\"text-align:right;\"> papers </th>\n   <th style=\"text-align:right;\"> percent_papers </th>\n   <th style=\"text-align:right;\"> first_year </th>\n   <th style=\"text-align:right;\"> last_year </th>\n   <th style=\"text-align:right;\"> active_years </th>\n   <th style=\"text-align:right;\"> percent_total </th>\n   <th style=\"text-align:right;\"> cumulative_percent </th>\n   <th style=\"text-align:right;\"> papers_fractional </th>\n  </tr>\n </thead>\n<tbody>\n  <tr>\n   <td style=\"text-align:right;\"> 1 </td>\n   <td style=\"text-align:left;\"> KIM J </td>\n   <td style=\"text-align:right;\"> 2 </td>\n   <td style=\"text-align:right;\"> 66.67 </td>\n   <td style=\"text-align:right;\"> 2020 </td>\n   <td style=\"text-align:right;\"> 2021 </td>\n   <td style=\"text-align:right;\"> 2 </td>\n   <td style=\"text-align:right;\"> 50 </td>\n   <td style=\"text-align:right;\"> 50 </td>\n   <td style=\"text-align:right;\"> 1.50 </td>\n  </tr>\n  <tr>\n   <td style=\"text-align:right;\"> 2 </td>\n   <td style=\"text-align:left;\"> LEE A </td>\n   <td style=\"text-align:right;\"> 1 </td>\n   <td style=\"text-align:right;\"> 33.33 </td>\n   <td style=\"text-align:right;\"> 2020 </td>\n   <td style=\"text-align:right;\"> 2020 </td>\n   <td style=\"text-align:right;\"> 1 </td>\n   <td style=\"text-align:right;\"> 25 </td>\n   <td style=\"text-align:right;\"> 75 </td>\n   <td style=\"text-align:right;\"> 0.5 </td>\n  </tr>\n</tbody>\n</table>\n<p><em>2 of 3 rows shown; knitr::knit_print(x, n = \"all\") shows every row, get_results(x, \"entries\") is the table.</em></p>\n```\n"
#> attr(,"class")
#> [1] "knit_asis"
#> attr(,"knit_cacheable")
#> [1] NA
```
