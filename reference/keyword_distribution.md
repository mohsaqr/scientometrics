# Tabulate the distribution of papers per entry

`keyword_distribution()` gives the frequency distribution of the number
of papers per keyword: the number of keywords with 1, 2, 3 ... papers,
and the mean, the standard deviation and the quantiles. The companion
functions give the same distribution for authors, sources, countries,
institutions and document types. `citation_distribution()` gives the
distribution of citations per paper.

Entries are counted as in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
by appearances: an entry named twice on one paper has two appearances.
Quantiles are of type 7, the default of
[`stats::quantile()`](https://rdrr.io/r/stats/quantile.html).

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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- column:

  Column analysed in place of the column of the field. The values are
  split at `sep`, and white space, full stops and commas are replaced by
  spaces. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- every:

  Length in years of periods analysed separately, such as `10` for
  decades; a positive integer. Periods start at multiples of `every`
  (`1980-1989`, `1990-1999`); the first and the last are labelled with
  the first and the last year of the data. The tables have a first
  column `period`. Papers without a year are excluded. Default `NULL`,
  all years together.

- remove:

  Values excluded from the counts, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- plus:

  Whether to analyse Keywords Plus in place of the author keywords;
  keywords only. Default `FALSE`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20; tables of up to 50 rows are printed in full. The
  estimates and the returned tables do not depend on `n`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with two tables. With `every`, both have a
first column `period`.

`get_results(x, "distribution")`, one row per distinct value:

- `value`: papers per entry, or citations per paper;

- `count`, `percent`: number and percentage of entries (papers) with
  that value;

- `cumulative_percent`: percentage with that value or less.

`get_results(x, "summary")`, one row per statistic, with the columns
`measure` and `value`:

- `n`: number of entries (papers);

- `mean`, `sd`: mean and standard deviation;

- `median`, `q25`, `q75`, `p90`, `p99`: median, quartiles, and 90th and
  99th percentiles;

- `max`: maximum.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the functions return the stored tables without computation.
Arguments that change the analysis, such as `span` or `remove`, raise an
error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for the
  field or the citations; no paper in `span`; `remove` in
  `citation_distribution()`.

- Message: number of papers without a citation count, which are excluded
  from `citation_distribution()`; number of entries excluded by
  `remove`, and the values not found.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the entries;
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md)
for Lotka's law;
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
for the inequality of the distribution.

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
