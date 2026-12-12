# Count the entries with at least a given number of papers

`keyword_thresholds()` gives the number of keywords with at least
\\(k\\) papers, for each threshold \\(k\\), and the percentage of all
keyword appearances they account for. The companion functions apply the
same counts to authors, sources, countries, institutions and document
types. The table supports the choice of a minimum frequency, for example
for a keyword map.

Entries are counted as in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
by appearances: an entry named twice on one paper has two appearances.

## Usage

``` r
keyword_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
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

author_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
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

source_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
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

country_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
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

institution_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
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

type_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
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

- min_papers:

  Thresholds \\(k\\); positive integers. Default
  `c(1, 2, 5, 10, 20, 50, 100)`.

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

A `scientometrics_result` with one table.

`get_results(x, "thresholds")`, one row per threshold, in ascending
order:

- `period`: the period, with `every`;

- `min_papers`: the threshold;

- `entries`, `percent_entries`: number of entries with at least that
  many appearances, and percentage of all entries;

- `papers`, `percent_total`: number of appearances of these entries, and
  percentage of all appearances.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the functions return the stored table without computation.
Arguments that change the analysis, such as `span` or `remove`, raise an
error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for the
  field; no paper in `span`.

- Message: number of entries excluded by `remove`, and the values not
  found.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the entries;
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
and
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for the inequality and the distribution of the counts.

## Examples

``` r
papers <- data.frame(
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
  AU = c("KIM J;LEE A", "KIM J", "LEE A", "CHO M", "KIM J", "PARK S")
)
source_thresholds(papers, min_papers = c(1, 2, 3))
#> Sources with at least n papers: 3 entries, 6 appearances
#>  min_papers entries percent_entries papers percent_total
#>           1       3          100.00      6        100.00
#>           2       2           66.67      5         83.33
#>           3       1           33.33      3         50.00
author_thresholds(papers, min_papers = c(1, 2, 3))
#> Authors with at least n papers: 4 entries, 7 appearances
#>  min_papers entries percent_entries papers percent_total
#>           1       4             100      7        100.00
#>           2       2              50      5         71.43
#>           3       1              25      3         42.86
```
