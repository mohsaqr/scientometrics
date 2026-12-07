# Estimate newcomers and team freshness by year

`authorship_joiners()` estimates the renewal of authors and teams in
each year: the percentage of authorships held by newcomers, and the node
and link freshness of teams, the proportions of authors and of author
pairs without an earlier joint paper.

## Usage

``` r
authorship_joiners(
  data,
  burn_in = 1,
  repeat_links = FALSE,
  gender = NULL,
  sep = ";",
  span = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with authors (`AU`)
  and a year (`PY`).

- burn_in:

  Number of initial calendar years used only as history, with measures
  `NA`; a non-negative integer. Default 1.

- repeat_links:

  Whether to add `percent_repeat_links`; `TRUE` or `FALSE`. Default
  `FALSE`.

- gender:

  Analysis of newcomers by gender, from the `gender` column of
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).
  Freshness is a property of teams and has no value by gender.

  - `NULL` (default): all authors, without gender;

  - `"female"`, `"male"`: authorships of women or men only;

  - `"compared"`: all authors, with a second table by gender.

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

## Value

A `scientometrics_result` with one table, or two with
`gender = "compared"`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
newcomers and both freshness measures by year;
`plot(x, type = "gender")` draws the newcomers by gender.

`get_results(x, "joiners")`, one row per year with papers:

- `year`, `papers`, `authorships`: year, number of papers and of
  authorships;

- `newcomers`, `percent_newcomers`: authorships of newcomers, number and
  percentage;

- `multi_authored`: number of papers with at least two authors;

- `node_freshness`, `link_freshness`: annual means; `NA` in a year
  without papers of at least two authors;

- `percent_fully_fresh`: percentage of `multi_authored` with freshness
  1;

- `percent_repeat_links`: with `repeat_links = TRUE`.

With `gender = "female"` or `"male"`, the columns are `year`,
`authorships`, `newcomers` and `percent_newcomers`.

`get_results(x, "gender")`, one row per gender and year: `gender`,
`year`, `authorships`, `newcomers` and `percent_newcomers`; the
percentage is `NA` in a year without authorships of that gender.

## Estimator

A newcomer is an author without a paper in an earlier year of the
corpus. `percent_newcomers` is the percentage of the authorships of the
year held by newcomers; all papers of a newcomer in the year of entry
count.

Two authors of a paper have a prior link if they share a paper of an
earlier year. For a paper with \\(n \ge 2\\) authors, \$\$F\_{node} =
1 - \frac{k}{n}, \qquad F\_{link} = 1 - \frac{l}{n(n - 1)/2},\$\$ where
\\(k\\) is the number of authors with a prior link to another author of
the paper and \\(l\\) the number of author pairs with a prior link. The
annual values are means over the papers with at least two authors.

## Interpretation

Freshness ranges from 0 to 1. Link freshness is 0 if all pairs of
authors have an earlier joint paper; both measures are 1 if no pair has
one. `percent_fully_fresh` is the percentage of papers with freshness 1.

`percent_repeat_links`, with `repeat_links = TRUE`, is the percentage of
pairs with a prior link among all author pairs of the year.

## Assumptions

- Papers of the same year do not count as earlier papers, because their
  order is unknown. This overstates freshness.

- Papers before the first year, or outside the corpus, are unobserved.
  Newcomers and freshness are overstated, and changes over time are more
  informative than levels. `burn_in` sets the measures of the first
  years to `NA`.

- Authors are identified by name, without regard to capitals and
  spacing.
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  unifies name variants.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors or
  years in the data; no paper with both; no `gender` column with
  `gender`.

- Message: years used only as history; number of names repeated on a
  paper; number of papers without authors or without a year.

## See also

[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
for the four classes of authors,
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
for how long cohorts stay,
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
which tests these measures for a trend, and
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md).

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J;LEE A;PARK S", "PARK S;CHO M", "KIM J;CHO M"),
  PY = c(2020, 2021, 2021, 2022)
)
authorship_joiners(papers)
#> authorship_joiners: 2020 serves as history only; its measures are NA
#> Newcomers and fresh teams, 2020 to 2022
#>  year papers authorships newcomers percent_newcomers multi_authored
#>  2020      1           2        NA                NA              1
#>  2021      2           5         3                60              2
#>  2022      1           2         0                 0              1
#>  node_freshness link_freshness percent_fully_fresh
#>              NA             NA                  NA
#>          0.6667         0.8333                  50
#>          1.0000         1.0000                 100
authorship_joiners(papers, burn_in = 0, repeat_links = TRUE)
#> Newcomers and fresh teams, 2020 to 2022
#>  year papers authorships newcomers percent_newcomers multi_authored
#>  2020      1           2         2               100              1
#>  2021      2           5         3                60              2
#>  2022      1           2         0                 0              1
#>  node_freshness link_freshness percent_fully_fresh percent_repeat_links
#>          1.0000         1.0000                 100                    0
#>          0.6667         0.8333                  50                   25
#>          1.0000         1.0000                 100                    0
```
