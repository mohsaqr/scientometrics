# Estimate the share of women among authorships

An authorship is one author on one paper. `gender_authorship()`
estimates the percentage of women among the authorships of a
bibliography, overall, by byline position and by year, with whole and
fractional counting. Genders are those of
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).

## Usage

``` r
gender_authorship(
  data,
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
  and the `gender` column that
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  adds. A year (`PY`) is required for the percentages by year.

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

A `scientometrics_result` with three tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
percentage of women by byline position.

`get_results(x, "positions")`, one row per position:

- `position`: `"all"`, `"first"`, `"last"`, `"middle"` or `"sole"`;

- `authorships`: number of authorships;

- `assigned`, `percent_assigned`: authorships with an assigned gender,
  number and percentage;

- `women`, `men`: numbers of authorships;

- `percent_women`: percentage of `assigned`; `NA` without assigned
  authorships;

- `percent_women_fractional`: fractional percentage, for `"all"` only.

`get_results(x, "years")`, one row per year: `year` and the columns from
`authorships` to `percent_women`. The table is absent without years.

`get_results(x, "authors")`, one row per author, ordered by papers:
`author`, `papers` and `gender` (`"female"`, `"male"` or
`"unassigned"`).

## Estimator

With \\(W\\) authorships of women and \\(M\\) of men, the percentage of
women is \$\$100 \\, \frac{W}{W + M}.\$\$ The fractional percentage
gives each paper equal weight, \$\$\frac{100}{\|P\|} \sum\_{i \in P}
\frac{W_i}{W_i + M_i},\$\$ where \\(P\\) is the set of papers with at
least one assigned author, and \\(W_i\\) and \\(M_i\\) are the numbers
of women and men among the authors of paper \\(i\\).

First, last and middle authors are those of papers with at least two
authors. Sole authors are counted separately.

## Interpretation

Every percentage of women refers to the assigned authorships.
`percent_assigned` gives their proportion. With \\(U\\) unassigned
authorships, the percentage among all authorships lies between \\(100 W
/ (W + M + U)\\), if all unassigned authors are men, and \\(100 (W + U)
/ (W + M + U)\\), if all are women.

## Assumptions

- Unassigned authors are not a random sample of the authors.

- Inferred gender is a binary attribution from a name, with errors; see
  the limits in
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).

- Authors are identified by name, without regard to capitals and
  spacing, and have one gender on all papers.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors or no
  `gender` column in the data; a separator that occurs in a gender
  label.

- Message: number of papers without one gender per author; number of
  authors with different genders on different papers, of which the first
  is used; number of names repeated on a paper; number of papers without
  authors.

## See also

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
to add the genders,
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md),
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
whose detailed indicators follow the share of women year by year, and
the `gender` argument of
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md),
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md),
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
and
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md).

## Examples

``` r
papers <- data.frame(
  AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; J. Doe"),
  PY = c(2020, 2021, 2022)
)
settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg"),
                      gender = c("female", "male", "female"))
with_gender <- gender_infer(papers, method = NULL, known = settled)
#> gender_infer: 3 of 4 authors assigned (75.0%), 5 of 6 authorships (83.3%); threshold 0.95; not assigned: 1 initials only
#> gender_infer: `gender` has one entry per author, in the order of the authors
women <- gender_authorship(with_gender)
women
#> Women among authorships: 60.0% of the 83.3% assigned a gender by name
#>  position authorships assigned percent_assigned women men percent_women
#>       all           6        5            83.33     3   2            60
#>     first           2        2           100.00     2   0           100
#>      last           2        1            50.00     0   1             0
#>    middle           1        1           100.00     1   0           100
#>      sole           1        1           100.00     0   1             0
#>  percent_women_fractional
#>                        50
#>                        NA
#>                        NA
#>                        NA
#>                        NA
#> 
#> years:
#>  year authorships assigned percent_assigned women men percent_women
#>  2020           2        2           100.00     1   1            50
#>  2021           1        1           100.00     0   1             0
#>  2022           3        2            66.67     2   0           100
#> 
#> authors:
#>       author papers     gender
#>   John Smith      2       male
#>  Maria Silva      2     female
#>    Anna Berg      1     female
#>       J. Doe      1 unassigned
get_results(women, "years")
#>  year authorships assigned percent_assigned women men percent_women
#>  2020           2        2        100.00000     1   1            50
#>  2021           1        1        100.00000     0   1             0
#>  2022           3        2         66.66667     2   0           100
get_results(women, "authors")
#>       author papers     gender
#>   John Smith      2       male
#>  Maria Silva      2     female
#>    Anna Berg      1     female
#>       J. Doe      1 unassigned
```
