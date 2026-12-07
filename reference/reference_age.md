# Measure the age of cited references

The age of a reference is the publication year of the citing paper minus
the publication year of the cited work. `reference_age()` estimates, for
each citing year, the mean and median age, the Price index and the
percentage of old references. For each citing paper, the function gives
the mean and the coefficient of variation of the ages.

## Usage

``` r
reference_age(
  data,
  recent = 5,
  old = 10,
  window = 100,
  identity = c("work", "text"),
  sep = ";",
  span = NULL,
  id = NULL,
  cited = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the cited references and the
  publication year (`references` and `year`, or `CR` and `PY`), or the
  table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  or
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md).

- recent:

  Maximum age of a recent reference, in years; a non-negative integer.
  Default 5.

- old:

  Minimum age of an old reference, in years; a positive integer. Default
  10.

- window:

  Maximum age included, in years; a positive integer, or `Inf` for no
  limit. Default 100.

- identity:

  Identification of cited works: `"work"` (default), by first author,
  year and first page, or `"text"`, by the whole reference; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).
  A table of references retains the identification used to create the
  table, and a different value is an error.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers with a year.

- id:

  Column of paper identifiers, such as `"id"`, with a unique, non-empty
  value for every row of `data`; an error for a table of references.
  Default `NULL`, no identifiers.

- cited:

  Cited references stored apart from the papers: a table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  created with `id` and matched to the column `id` of `data`, which then
  contains no references. Default `NULL`.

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

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the mean
and median age, the Price index and the percentage of old references by
year.

`get_results(x, "ages")`, one row per citing year:

- `year`: citing year;

- `papers`: number of papers with references;

- `references`: number of references, with or without a year;

- `dated`: number of references with an age from 0 to `window`, the
  denominator \\(n\\);

- `mean_age`, `median_age`: mean and median age in years;

- `price_index`: percentage of dated references of at most `recent`
  years;

- `percent_old`: percentage of dated references of at least `old` years.

The age measures are `NA` for a year without dated references.

`get_results(x, "papers")`, one row per citing paper with a dated
reference:

- `paper`, `id`: row of the paper in `data`, counted before `span` and
  after `drop`, and the identifier, when present;

- `year`: publication year;

- `references`: number of dated references;

- `mean_age`: mean age;

- `sd_age`: sample standard deviation, `NA` for one reference;

- `cov_age`: coefficient of variation, `NA` for a mean age of 0 or one
  reference.

## Estimator

For the \\(n\\) dated references of a citing year, with ages \\(a_1,
\dots, a_n\\), \$\$\bar{a} = \frac{1}{n} \sum_i a_i, \qquad P = 100 \\,
\frac{n_r}{n}, \qquad O = 100 \\, \frac{n_o}{n},\$\$ where \\(P\\) is
the Price index (`price_index`), \\(O\\) the percentage of old
references (`percent_old`), \\(n_r\\) the number of ages of at most
`recent` years and \\(n_o\\) the number of ages of at least `old` years.
The median age is the citing half-life.

With `recent = 5`, the Price index covers six publication years, the
citing year and the five years before. `recent = 4` covers five
publication years.

For each paper, the coefficient of variation (`cov_age`) is the sample
standard deviation of the ages divided by the mean age.

## Interpretation

The Price index ranges from 0 to 100. High values indicate citation of
recent literature. The Price index is a function of the mean and of the
median age under exponential ageing; the index is counted here without a
model, and years with equal mean and median ages can differ in the
index. Values of different studies are comparable only for equal
`recent` and `window`.

## Assumptions

- The measures are synchronous and uncorrected for the growth of the
  literature. Growth alone lowers the age of references.

- References are weighted equally. Papers with many references have more
  weight in the estimate of a year.

- References without a readable year have no age. Ages below 0, from
  works in press or misread years, and above `window` are excluded, with
  a message.

- A work repeated in one paper counts once. A reference with a year that
  identifies no work is included.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; an infinite or fractional year; no paper with a
  year and references; a table of references with a different `identity`
  or with `id`.

- Message: numbers of references read, and of ages outside 0 to
  `window`.

## See also

[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
to read the references once,
[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md)
for the spectrogram of the cited years,
[`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md),
[`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md).

## Examples

``` r
papers <- data.frame(
  id = c("P1", "P2"),
  references = c(
    "Lee A., T1, J X, 1, pp. 1-9, (2001); Kim J., T2, J Y, 2, pp. 3-4, (2010)",
    "Lee A., T1, J X, 1, pp. 1-9, (2001)"
  ),
  year = c(2015, 2020)
)
# 2015: ages 14 and 5 (mean 9.5, half of them recent); 2020: age 19.
aged <- reference_age(papers, id = "id")
#> reference_age: 3 references in 2 papers; 2 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
get_results(aged, "ages")
#>  year papers references dated mean_age median_age price_index percent_old
#>  2015      1          2     2      9.5        9.5          50          50
#>  2020      1          1     1     19.0       19.0           0         100
get_results(aged, "papers")
#>  paper id year references mean_age   sd_age   cov_age
#>      1 P1 2015          2      9.5 6.363961 0.6698906
#>      2 P2 2020          1     19.0       NA        NA
```
