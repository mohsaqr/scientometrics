# Estimate the survival of cited works

Survival is the proportion of a cohort of works still cited a given
number of years after the first citation in the corpus.
`reference_survival()` groups the cited works by the year of the first
citation and estimates the survival of each cohort with the
product-limit estimator.

## Usage

``` r
reference_survival(
  data,
  buffer = 3,
  min_citations = 1,
  conf_level = 0.95,
  identity = c("work", "text"),
  sep = ";",
  span = NULL,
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

- buffer:

  Number of final years in which a last citation is not an exit; a
  non-negative integer. Default 3.

- min_citations:

  Minimum number of citing papers of a work in the survival estimate; a
  positive integer. Default 1. Works below the minimum contribute to
  `works` and `percent_once` only.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95.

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
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
survival curve of each cohort.

`get_results(x, "cohorts")`, one row per cohort:

- `cohort`: year of the first citation;

- `works`: number of works;

- `percent_once`: percentage of works cited in a single year;

- `followed`: number of works with at least `min_citations` citing
  papers;

- `ended`, `still_cited`: numbers of followed works with an exit and
  censored;

- `percent_ended`: percentage of followed works with an exit, `NA` for a
  cohort without a curve;

- `median_years`, `median_lower`, `median_upper`: median duration and
  confidence limits, `NA` when 0.5 is not reached.

`get_results(x, "survival")`, one row per cohort and year since the
first citation:

- `cohort`, `years`: cohort and number of years;

- `at_risk`, `exits`: numbers of works at risk and of exits;

- `survival`: \\(S(t)\\), a proportion;

- `lower`, `upper`: confidence limits, `NA` once \\(S(t) = 0\\).

A curve covers the years in which exits are observable,
`end - buffer - cohort + 1` at most, and ends when no work is at risk.
Recent cohorts have no curve.

## Estimator

A work enters in the year of the first citation and exits in the year
after the last citation, with a duration of `last - first + 1` years. A
work cited in the last `buffer` years of the data is censored at the end
of the data, after `end - first` years, and counts as still cited.
Survival after \\(t\\) years is \$\$S(t) = \prod\_{u \le t} \left(1 -
\frac{e_u}{n_u}\right),\$\$ where \\(n_u\\) is the number of works at
risk at \\(u\\) years (`at_risk`) and \\(e_u\\) the number of exits at
\\(u\\) years (`exits`).

The median duration (`median_years`) is the first year with \\(S(t) \le
0.5\\). [`quantile()`](https://rdrr.io/r/stats/quantile.html) of the
package survival instead uses the midpoint of an interval in which
\\(S(t)\\) equals 0.5.

## Inference

The confidence limits use Greenwood's variance on the log scale, the
default of
[`survival::survfit()`](https://rdrr.io/pkg/survival/man/survfit.html):
\$\$S(t) \exp\left(\pm z \sqrt{\sum\_{u \le t} \frac{e_u}{n_u (n_u -
e_u)}}\right),\$\$ where \\(z\\) is the normal quantile of `conf_level`.
The upper limit is at most 1. The limits of the median are the first
years in which the lower and the upper limit of \\(S(t)\\) reach 0.5.

## Interpretation

\\(S(t)\\) is 1 when all works of a cohort are still cited after \\(t\\)
years and 0 when none is. The estimates describe use within the corpus.
A work without further citations in the corpus may be cited elsewhere.

## Assumptions

- The event is the absence of later citations in the corpus. Exits are
  confirmed after `buffer` years without a citation. With `buffer = 0`,
  every last citation is an exit.

- The cohort depends on the years of the data. A work first cited before
  the data, or before `span`, belongs to the cohort of the first
  observed citation. The first cohort contains most of these works.

- A growing corpus cites more works each year, which raises survival.

- The end of the data is the last year with a paper with references.

- References that identify no work are excluded.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; an infinite or fractional year; no paper with a
  year and references; no reference that identifies a work;
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a result
  without a curve.

- Warning `scientometrics_no_figure`: `plot = TRUE` for a result without
  a curve.

- Message: first year in which a last citation is not an exit, and
  number of works below `min_citations`.

## See also

[`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md)
for the year-to-year classes,
[`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md),
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
for the same estimate of authors.

## Examples

``` r
papers <- data.frame(
  references = c(
    "Lee A., T1, J, 1, pp. 1-9, (2001)",
    "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
    "Kim J., T2, J, 2, pp. 3-4, (2005)",
    "Park S., T3, J, 3, pp. 5-6, (2008)"
  ),
  year = c(2010, 2011, 2012, 2020)
)
# Lee (cohort 2010) leaves after 2 years; Kim (cohort 2011) after 2 years.
lasting <- reference_survival(papers)
#> reference_survival: 5 references in 4 papers; 3 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
#> reference_survival: a last citation in 2018 or later is not an end (buffer = 3)
get_results(lasting, "cohorts")
#>  cohort works percent_once followed ended still_cited percent_ended
#>    2010     1            0        1     1           0           100
#>    2011     1            0        1     1           0           100
#>    2020     1          100        1     0           1            NA
#>  median_years median_lower median_upper
#>             2           NA           NA
#>             2           NA           NA
#>            NA           NA           NA
get_results(lasting, "survival")
#>  cohort years at_risk exits survival lower upper
#>    2010     1       1     0        1     1     1
#>    2010     2       1     1        0    NA    NA
#>    2011     1       1     0        1     1     1
#>    2011     2       1     1        0    NA    NA
```
