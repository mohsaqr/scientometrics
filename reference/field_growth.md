# Estimate the growth rate and doubling time of a field

Growth is the annual rate of increase in the number of papers.
`field_growth()` estimates the growth rate and the doubling time with a
quasi-Poisson regression of the number of papers on the year, with
confidence intervals. Both are established measures of the growth of a
literature. The compound and the average annual growth rate are given
for comparison.

## Usage

``` r
field_growth(
  data,
  year = "PY",
  drop_last = FALSE,
  conf_level = 0.95,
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
  column `year`.

- drop_last:

  Whether to exclude the last year. Default `FALSE`.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95.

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

A `scientometrics_result` with two tables.

`get_results(x, "growth")`, one row per measure:

- `measure`: `years` and `papers` (the numbers in the analysis),
  `growth_percent_per_year`, `doubling_time_years`, `cagr_percent`,
  `average_growth_percent` and `dispersion`;

- `value`: the estimate;

- `conf_low`, `conf_high`: confidence limits; `NA` for measures without
  an interval;

- `note`: the data on which the measure is based.

`get_results(x, "fitted")`, one row per year:

- `year`, `papers`: year and observed number of papers;

- `fitted`: expected number of papers.

## Estimator

\$\$\log E(n_t) = a + b t, \qquad r = 100 (e^b - 1), \qquad T_2 =
\frac{\ln 2}{b},\$\$ where \\(n_t\\) is the number of papers in year
\\(t\\), \\(r\\) the growth rate in percent per year
(`growth_percent_per_year`) and \\(T_2\\) the doubling time in years
(`doubling_time_years`), infinite for \\(b \le 0\\). All years from the
first to the last are included, with 0 for years without papers. The
variance is proportional to the mean, with an estimated dispersion.

Two further rates are computed:

- `cagr_percent`, the compound annual growth rate between the first year
  \\(f\\) and the last year \\(l\\) with papers, as in the bibliometrix
  [`summary()`](https://rdrr.io/r/base/summary.html), rounded to two
  decimals: \$\$100 \left\[ (n_l / n_f)^{1 / (l - f)} - 1 \right\].\$\$

- `average_growth_percent`, the mean of the annual changes \\(100 (n_t /
  n\_{t-1} - 1)\\), over consecutive years of which the first has
  papers.

## Inference

The confidence limits of \\(r\\) and \\(T_2\\) are transformed from \\(b
\pm t\_{T - 2} \\, SE(b)\\), with \\(T\\) the number of years. The
interval of `average_growth_percent` is the t interval of the mean of
the annual changes. `cagr_percent` has no interval.

## Interpretation

A rate of 10 is an increase of 10% per year, with a doubling time of 7.3
years. A doubling time with an infinite upper limit is compatible with
no growth. The compound rate depends on the first and the last year
alone, and the average rate is unstable when a year has few papers. A
dispersion of 1 corresponds to Poisson variation; a large value
indicates a poor fit of a single rate.

## Assumptions

- The intervals assume a constant growth rate and independent annual
  numbers of papers.

- An incomplete last year lowers the rate; `drop_last` or `drop`
  excludes it. A year excluded by `drop` is absent from the fit.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the function returns the stored tables without computation.
Arguments that change the analysis, such as `span` or `drop_last`, raise
an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no year column; no
  valid year; no paper in `span`; fewer than three years; papers in
  fewer than two years.

- Warning `scientometrics_no_converge`: no convergence of the
  regression.

- Message: number of papers with a fractional year, which are excluded.

## See also

[`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
for the number of papers per year;
[`field_lifecycle()`](https://pak.dynasite.org/scientometrics/reference/field_lifecycle.md)
for a logistic model of growth;
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
for tests of trend.

## Examples

``` r
papers <- data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))
grown <- field_growth(papers)
grown
#> Growth of the production, 2015 to 2024
#>   Papers                                91  in 10 years, 2015 to 2024
#>   Growth per year                    30.0%  95% CI 27.8% to 32.3%; fitted to every year: the rate to report
#>   Doubling time                  2.6 years  95% CI 2.5 years to 2.8 years
#>   Compound annual growth (CAGR)      30.5%  from the first and last year only: 2015 (2 papers) to 2024 (22 papers)
#>   Mean of yearly changes             31.8%  95% CI 16.8% to 46.8%; unstable when a year has few papers
#>   Overdispersion                       0.0  1 is Poisson scatter; above 1 the intervals widen
#> 
#> Papers per year, observed and fitted:
#>  year papers fitted
#>  2015      2      2
#>  2016      3      3
#>  2017      3      4
#>  2018      5      5
#>  2019      6      6
#>  2020      8      8
#>  2021     11     10
#>  2022     13     13
#>  2023     18     17
#>  2024     22     23
get_results(grown, "fitted")
#>  year papers    fitted
#>  2015      2  2.131125
#>  2016      3  2.771278
#>  2017      3  3.603721
#>  2018      5  4.686216
#>  2019      6  6.093874
#>  2020      8  7.924367
#>  2021     11 10.304709
#>  2022     13 13.400063
#>  2023     18 17.425209
#>  2024     22 22.659437
# Without the last year, which may be incomplete.
field_growth(papers, drop_last = TRUE)
#> Growth of the production, 2015 to 2023
#>   Papers                                69  in 9 years, 2015 to 2023
#>   Growth per year                    30.9%  95% CI 28.0% to 33.8%; fitted to every year: the rate to report
#>   Doubling time                  2.6 years  95% CI 2.4 years to 2.8 years
#>   Compound annual growth (CAGR)      31.6%  from the first and last year only: 2015 (2 papers) to 2023 (18 papers)
#>   Mean of yearly changes             33.0%  95% CI 15.9% to 50.2%; unstable when a year has few papers
#>   Overdispersion                       0.0  1 is Poisson scatter; above 1 the intervals widen
#> 
#> Papers per year, observed and fitted:
#>  year papers fitted
#>  2015      2      2
#>  2016      3      3
#>  2017      3      4
#>  2018      5      5
#>  2019      6      6
#>  2020      8      8
#>  2021     11     10
#>  2022     13     14
#>  2023     18     18
```
