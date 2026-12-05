# Tabulate the papers per entry or the citations per paper

`keyword_distribution()` gives the frequency distribution behind a
count: how many authors have 1, 2, 3 ... papers (the same for sources,
keywords and the other fields), or how many papers have 0, 1, 2 ...
citations. It answers how skewed production or citation is: whether most
authors write one paper and a few write many. A second table gives the
summary statistics of the same values. Fields are counted as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
counts them.

Each distinct value is one row, with the number of entries (or papers)
that have it, their percent of all entries and the cumulative percent.
The summary statistics are taken over the values themselves, one per
entry (or per paper): the mean, the standard deviation, the median, the
quartiles and the 90th and 99th percentiles, all quantiles as
[`stats::quantile()`](https://rdrr.io/r/stats/quantile.html) computes
them by default (type 7).

## Usage

``` r
keyword_distribution(
  data,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  plus = FALSE,
  drop = NULL,
  n = 20,
  plot = FALSE
)

author_distribution(
  data,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

source_distribution(
  data,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

country_distribution(
  data,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

institution_distribution(
  data,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

type_distribution(
  data,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

citation_distribution(
  data,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- column:

  Another column to read for the field, as in
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).
  Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- every:

  Tabulate each period of this many years on its own: `10` for decades,
  `1` for single years. Both tables then carry a first column `period`.
  Default `NULL`: all years together.

- remove:

  Values left out of the count: the search terms of the study
  (`learning analytics` in a study of learning analytics) or words too
  general to say anything. A character vector, or a data frame or file
  whose first column holds them. Only a whole value is left out, never
  part of one; capitals and spacing are overlooked. The data is not
  changed, and a message counts what was left out. Default `NULL`:
  nothing. Not used by `citation_distribution()`.

- plus:

  For keywords only: `TRUE` counts the Keywords Plus of the database in
  place of the authors' keywords. Default `FALSE`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with two tables.
`get_results(x, "distribution")` has one row per distinct value: `value`
(papers per entry, or citations per paper), `count` (entries, or papers,
with that value), `percent` (of all entries, or papers) and
`cumulative_percent`. `get_results(x, "summary")` has one row per
statistic, `measure` and `value`: `n`, `mean`, `sd`, `median`, `q25`,
`q75`, `p90`, `p99` and `max`. Papers without a citation count are left
out of `"citations"`, and a message says how many.

Raises `scientometrics_bad_input` when `data` is not a data frame, a
column is missing, or `remove` is given to `citation_distribution()`.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the entries themselves,
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md)
for Lotka's law on the papers per author,
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
for the shares of the top entries.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
  TC = c(10, 0, 5, 0)
)
# KIM J has 3 papers, LEE A 2, PARK S and CHO M 1 each.
spread <- author_distribution(papers)
spread
#> Papers per entry of authors: 4 entries, mean 1.75, median 1.5, maximum 3
#>  value count percent cumulative_percent
#>      1     2      50                 50
#>      2     1      25                 75
#>      3     1      25                100
#> 
#> summary:
#>  measure value
#>        n     4
#>     mean  1.75
#>       sd 0.957
#>   median  1.50
#>      q25     1
#>      q75  2.25
#>      p90  2.70
#>      p99  2.97
#>      max     3
get_results(spread, "summary")
#>  measure     value
#>        n 4.0000000
#>     mean 1.7500000
#>       sd 0.9574271
#>   median 1.5000000
#>      q25 1.0000000
#>      q75 2.2500000
#>      p90 2.7000000
#>      p99 2.9700000
#>      max 3.0000000
citation_distribution(papers)
#> Citations per paper: 4 papers, mean 3.75, median 2.5, maximum 10
#>  value count percent cumulative_percent
#>      0     2      50                 50
#>      5     1      25                 75
#>     10     1      25                100
#> 
#> summary:
#>  measure value
#>        n     4
#>     mean  3.75
#>       sd  4.79
#>   median  2.50
#>      q25     0
#>      q75  6.25
#>      p90  8.50
#>      p99  9.85
#>      max    10
```
