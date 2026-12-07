# Fit a logistic life cycle to the annual number of papers

The life cycle of a research field is a logistic curve of cumulative
output, with accelerating growth, a peak of annual output and
saturation. `field_lifecycle()` estimates the total number of papers at
saturation, the year of peak output and the duration of growth, with
confidence intervals. The model is that of
[`bibliometrix::lifeCycle()`](https://rdrr.io/pkg/bibliometrix/man/lifeCycle.html).

## Usage

``` r
field_lifecycle(
  data,
  year = "PY",
  drop_last = FALSE,
  forecast = 0,
  conf_level = 0.95,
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
  or a bibliometrix data frame, one row per paper, with a year.

- year:

  Column of publication years. Default `"PY"`, which also finds the
  column `year`. Papers without a year are excluded, with a message.

- drop_last:

  Whether to exclude the last year from the fit: `TRUE` or `FALSE`
  (default).

- forecast:

  Number of years after the last year for which the fitted curve is
  computed; a non-negative integer. Default 0.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`. An excluded year is absent from the fit; a year
  without papers enters with 0.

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
annual number of papers as points and the fitted curve as a line, dashed
for a forecast.

`get_results(x, "life_cycle")`, one row per parameter:

- `parameter`: `K`, `peak_year` (\\(t_m\\)), `delta_t`, `peak_papers`,
  `year_10_percent`, `year_90_percent` and `year_99_percent`;

- `estimate`, `std_error`, `conf_low`, `conf_high`: estimate, standard
  error and confidence interval. The last three are `NA` for the derived
  quantities, and for all parameters without convergence.

`get_results(x, "fit")`, one row per measure, with the columns `measure`
and `value`:

- `converged`: 1 or 0; `iterations`: number of iterations of
  [`nls()`](https://rdrr.io/r/stats/nls.html);

- `years`: number of years fitted;

- `peak_in_data`: 1 with the peak within the observed years, otherwise
  0;

- `r_squared`: proportion of the variance explained; `NA` when all years
  have the same number of papers;

- `rmse`, `aic`, `bic`: root mean squared error and information
  criteria, with three parameters, as in bibliometrix.

`get_results(x, "fitted")`, one row per year:

- `year`;

- `papers`, `cumulative`: observed annual and cumulative number of
  papers; `NA` for forecast years;

- `fitted`, `fitted_cumulative`: values of the curves \\(N'(t)\\) and
  \\(N(t)\\).

## Estimator

The cumulative number of papers in year \\(t\\) is \$\$N(t) =
\frac{K}{1 + \exp(-(\ln 81 / \Delta t)(t - t_m))},\$\$ where \\(K\\) is
the number of papers at saturation, \\(t_m\\) the year of peak output,
in which half of \\(K\\) is reached, and \\(\Delta t\\) the number of
years between 10% and 90% of \\(K\\). The derivative \\(N'(t)\\) is
fitted to the annual number of papers by least squares, with 0 for years
without papers. The following quantities are derived:

- peak annual output, \\(K \ln 81 / (4 \Delta t)\\);

- years of 10% and 90% of \\(K\\), \\(t_m \mp \Delta t / 2\\);

- year of 99% of \\(K\\), \\(t_m + \Delta t \ln 99 / \ln 81\\).

The model is fitted with
[`stats::nls()`](https://rdrr.io/r/stats/nls.html), from starting values
refined with [`stats::optim()`](https://rdrr.io/r/stats/optim.html). The
parameters are unbounded, whereas bibliometrix restricts \\(K\\) to
between 1.01 and 10 times the number of papers observed.

## Inference

Confidence intervals are Wald intervals, with the t distribution on the
number of years minus 3 degrees of freedom. The intervals of \\(K\\) and
\\(\Delta t\\) are computed on the log scale and are positive. The
derived quantities have no interval.

## Interpretation

With a peak outside the observed years (`peak_in_data = 0`), \\(K\\) and
\\(t_m\\) are extrapolations. A wide interval or a fit without
convergence indicates that the data do not determine the parameters. A
forecast has at least the uncertainty of \\(K\\).

## Assumptions

- The field follows a single logistic cycle.

- The annual numbers are independent and have equal variance around the
  curve.

- All years are complete. An incomplete last year affects the estimates,
  mainly \\(K\\); `drop_last`, `span` and `drop` exclude such years.

- At least four years are required, from the first to the last.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; `data` without
  rows or without a year; fewer than four years.

- Warning `scientometrics_no_converge`: no convergence of
  [`nls()`](https://rdrr.io/r/stats/nls.html); the estimates are those
  of [`optim()`](https://rdrr.io/r/stats/optim.html), without intervals.

- Message: papers without a year; a fitted peak outside the observed
  years.

## See also

[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md)
for the growth of the papers per year;
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md).

## Examples

``` r
# A field that grows, peaks in 2013 and declines: 277 papers in 16 years.
per_year <- c(1, 2, 4, 7, 12, 19, 27, 34, 38, 37, 32, 25, 17, 11, 7, 4)
papers <- data.frame(year = rep(2005:2020, times = per_year))
cycle <- field_lifecycle(papers)
cycle
#> Life cycle 2005 to 2020: K = 287 papers, peak in 2013.4
#>        parameter estimate std_error conf_low conf_high
#>                K  287.199   2.28589  282.303   292.180
#>        peak_year 2013.381   0.02569 2013.326  2013.437
#>          delta_t    8.159   0.08109    7.986     8.336
#>      peak_papers   38.671        NA       NA        NA
#>  year_10_percent 2009.302        NA       NA        NA
#>  year_90_percent 2017.461        NA       NA        NA
#>  year_99_percent 2021.913        NA       NA        NA
#> 
#> fit:
#>       measure  value
#>     converged      1
#>    iterations      1
#>         years     16
#>  peak_in_data      1
#>     r_squared  0.999
#>          rmse  0.478
#>           aic -17.60
#>           bic -15.28
#> 
#> fitted:
#>  year papers cumulative fitted fitted_cumulative
#>  2005      1          1  1.658             3.112
#>  2006      2          3  2.798             5.292
#>  2007      4          7  4.670             8.950
#>  2008      7         14  7.658            15.003
#>  2009     12         26 12.197            24.785
#>  2010     19         45 18.546            40.008
#>  2011     27         72 26.294            62.359
#>  2012     34        106 33.778            92.522
#>  2013     38        144 38.266           128.910
#>  2014     37        181 37.617           167.311
#>  2015     32        213 32.162           202.515
#>  2016     25        238 24.391           230.863
#>  2017     17        255 16.878           251.398
#>  2018     11        266 10.958           265.163
#>  2019      7        273  6.824           273.915
#>  2020      4        277  4.140           279.295
get_results(cycle, "fit")
#>       measure       value
#>     converged   1.0000000
#>    iterations   1.0000000
#>         years  16.0000000
#>  peak_in_data   1.0000000
#>     r_squared   0.9985930
#>          rmse   0.4782922
#>           aic -17.6010683
#>           bic -15.2833021
plot(cycle)
```
