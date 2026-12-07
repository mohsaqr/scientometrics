# Format the main table of a result for a manuscript

`result_format()` turns the main table of a result of a describing verb
into a formatted table, as a 'gt' table or as LaTeX to paste into a
manuscript. It answers how to put a result into a paper without
formatting it by hand.

Column names become headings (underscores read as spaces, a leading
`percent` as `%`, the first letter in capitals), text columns are put in
title case unless `case = "asis"`, whole numbers are written with
thousands separators and no decimals (years and ranks without
separators), other numbers with one decimal, and missing values as empty
cells. The result itself is not changed.

## Usage

``` r
result_format(
  x,
  n = NULL,
  format = c("gt", "latex"),
  case = c("title", "asis"),
  title = FALSE
)
```

## Arguments

- x:

  A `scientometrics_result`, the result of a describing verb.

- n:

  The number of rows to show, from the top: one whole number. Default
  `NULL`: all of them.

- format:

  `"gt"` (default) for a 'gt' table, or `"latex"` for its LaTeX.

- case:

  How names read, as in
  [`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md):
  `"title"` (default) or `"asis"`.

- title:

  `TRUE` puts the result's title above the table. Default `FALSE`.

## Value

A `gt_tbl` object, or for `format = "latex"` one character string of
LaTeX.

Raises `scientometrics_bad_input` when `x` is not a result of a
describing verb, `n` is not a whole number of 1 or more, or `title` is
not `TRUE` or `FALSE`, and `scientometrics_missing_package` when gt is
not installed.

## See also

[`plot_save()`](https://pak.dynasite.org/scientometrics/reference/plot_save.md)
for the figures,
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
and the other describing verbs for the results.

## Examples

``` r
papers <- data.frame(
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B"),
  PY = c(2020, 2020, 2021)
)
top <- source_descriptives(papers)
if (requireNamespace("gt", quietly = TRUE)) {
  table <- result_format(top)
}
if (requireNamespace("gt", quietly = TRUE)) {
  latex <- result_format(top, format = "latex", title = TRUE)
  cat(latex)
}
#> \begin{table}[t]
#> \caption*{
#> {\fontsize{20}{25}\selectfont  Sources: 2 of 2\fontsize{12}{15}\selectfont }
#> } 
#> \fontsize{12.0pt}{14.0pt}\selectfont
#> \begin{tabular*}{\linewidth}{@{\extracolsep{\fill}}rlrrrrrrr}
#> \toprule
#> Rank & Name & Papers & \% papers & First year & Last year & Active years & \% total & Cumulative percent \\ 
#> \midrule\addlinespace[2.5pt]
#> 1 & Journal A & 2 & 66.7 & 2,020 & 2,020 & 1 & 66.7 & 66.7 \\ 
#> 2 & Journal B & 1 & 33.3 & 2,021 & 2,021 & 1 & 33.3 & 100.0 \\ 
#> \bottomrule
#> \end{tabular*}
#> \end{table}
```
