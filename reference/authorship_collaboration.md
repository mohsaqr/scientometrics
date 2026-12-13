# Measure co-authorship by year

`authorship_collaboration()` computes five indicators of co-authorship
for the whole corpus and for each publication year: the mean number of
authors per paper, the degree of collaboration, the collaboration index,
the collaborative coefficient and the modified collaborative
coefficient.

## Usage

``` r
authorship_collaboration(
  data,
  year = "PY",
  sep = ";",
  span = NULL,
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

- year:

  Column of publication years. Default `"PY"`, which also finds the
  column `year`. With `NULL` or without the column, the table has the
  row of the whole corpus only.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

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

`get_results(x, "collaboration")`, one row for the whole corpus and one
per year with papers:

- `period`: `"all"` or the year;

- `papers`, `single_authored`, `multi_authored`: number of papers with
  authors, with one author and with several;

- `authors`: number of distinct authors;

- `authors_per_paper`, `degree_of_collaboration`, `collaboration_index`,
  `collaboration_coefficient`, `modified_coefficient`: the indicators.
  `collaboration_index` is `NA` without multi-authored papers, and
  `modified_coefficient` with one distinct author.

## Estimator

Let \\(N\\) be the number of papers with at least one author, \\(N_m\\)
of them with several authors, \\(a_i\\) the number of authors of paper
\\(i\\), \\(A\\) the number of distinct authors, and \\(A_s\\) the
number of distinct authors of single-authored papers.

- `authors_per_paper`: the mean of \\(a_i\\).

- `degree_of_collaboration`: \\(DC = N_m / N\\).

- `collaboration_index`: \\(CI = (A - A_s) / N_m\\), as in the
  bibliometrix [`summary()`](https://rdrr.io/r/base/summary.html).
  Authors with single-authored and multi-authored papers are excluded
  from \\(A - A_s\\).

- `collaboration_coefficient`: \$\$CC = 1 - \frac{1}{N} \sum\_{i=1}^{N}
  \frac{1}{a_i}.\$\$

- `modified_coefficient`: \$\$MCC = \frac{A}{A - 1} \\, CC.\$\$

## Interpretation

The degree of collaboration ranges from 0, single-authored papers only,
to 1, multi-authored papers only. The collaborative coefficient is 0
when all papers have one author and approaches 1 as the number of
authors per paper increases. The modified coefficient is 1 when every
author is on every paper.

## Assumptions

- Papers without a year are included in the row of the whole corpus
  only.

- Names are compared as written: a difference in case gives two authors.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the function returns the stored table without computation.
Arguments that change the analysis, such as `span`, raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no `authors`
  column; no paper in `span`; no paper with an author.

- Message: number of papers without authors.

## See also

[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
for tests of trend;
[`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md)
for the first authors of multi-authored papers;
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
for collaboration between countries.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
  PY = c(2020, 2020, 2021, 2021)
)
# Two of the four papers have more than one author: a degree of 0.5.
authorship_collaboration(papers)
#> Collaboration: 50.0% of 4 papers multi-authored, 1.75 authors per paper
#>  period papers single_authored multi_authored authors authors_per_paper
#>     all      4               2              2       4              1.75
#>    2020      2               1              1       2              1.50
#>    2021      2               1              1       4              2.00
#>  degree_of_collaboration collaboration_index collaboration_coefficient
#>                      0.5                   1                    0.2917
#>                      0.5                   1                    0.2500
#>                      0.5                   3                    0.3333
#>  modified_coefficient
#>                0.3889
#>                0.5000
#>                0.4444
```
