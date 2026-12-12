# Estimate the dominance factor of authors

The dominance factor of an author is the proportion of multi-authored
papers on which the author is the first author. `author_dominance()`
computes the factor for the authors with most papers, among those who
are first author of at least one multi-authored paper.

## Usage

``` r
author_dominance(
  data,
  n = 20,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with `authors` (`AU`) in the order
  of the byline.

- n:

  Number of authors returned, those with most papers; a positive
  integer, `Inf` or `"all"`. Default 20.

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

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with one table.

`get_results(x, "dominance_factor")`, one row per author, highest factor
first:

- `period`: the period, with `every`;

- `author`: the author;

- `dominance_factor`: `first_authored / multi_authored`;

- `papers`, `single_authored`, `multi_authored`: number of papers, of
  single-authored and of multi-authored papers;

- `first_authored`: number of multi-authored papers as first author;

- `rank_papers`, `rank_dominance`: ranks by `papers` and by
  `dominance_factor` among the authors returned; ties share the lowest
  rank.

## Estimator

\$\$DF = N_f / N_m,\$\$ where \\(N_m\\) is the number of multi-authored
papers of the author and \\(N_f\\) the number of these papers with the
author in first position. Authors are counted as in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).
The table follows
[`bibliometrix::dominance()`](https://rdrr.io/pkg/bibliometrix/man/dominance.html).

## Interpretation

The factor is above 0 and at most 1. A value of 1 is an author in first
position on every multi-authored paper. Authors who are never first
author of a multi-authored paper are absent from the table.

## Assumptions

- The factor is informative only where authors are ordered by
  contribution;
  [`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
  estimates the prevalence of alphabetical order.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the function returns the stored table without computation;
`n` shortens the table. Arguments that change the analysis, such as
`span` or `remove`, raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no `authors`
  column; no paper in `span`.

- Message: number of entries excluded by `remove`, and the values not
  found.

## See also

[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
for all positions on the byline;
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)
for the number of authors per paper.

## Examples

``` r
# KIM J leads two of three multi-authored papers, LEE A two of three.
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J;CHO M", "LEE A;KIM J", "KIM J", "LEE A;CHO M")
)
author_dominance(papers)
#> Dominance factor of the 2 first authors with most papers
#>  author dominance_factor papers single_authored multi_authored first_authored
#>   KIM J           0.6667      4               1              3              2
#>   LEE A           0.6667      3               0              3              2
#>  rank_papers rank_dominance
#>            1              1
#>            2              1
author_dominance(papers, n = 1)
#> Dominance factor of the 1 first authors with most papers
#>  author dominance_factor papers single_authored multi_authored first_authored
#>   KIM J           0.6667      4               1              3              2
#>  rank_papers rank_dominance
#>            1              1
```
