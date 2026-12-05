# Fit a logistic life cycle to the papers per year

`field_lifecycle()` fits the logistic "life cycle" of a field to its
papers per year: growth that speeds up, peaks and slows to a saturation.
It answers how many papers the field will reach in all, in which year
its production peaks, and how long its growth takes. The parameters come
with confidence intervals, and whether the fit converged is part of the
result. The model is that of
[`bibliometrix::lifeCycle()`](https://rdrr.io/pkg/bibliometrix/man/lifeCycle.html)
(Aria & Cuccurullo, 2017).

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- year:

  The publication-year column. Default `"PY"` (`year` in a
  bibliography). Papers without a year are left out, with a message.

- drop_last:

  Whether the last year is left out of the fit, as an incomplete year:
  `TRUE` or `FALSE` (default).

- forecast:

  How many years after the last the fitted curve is extended to: one
  finite whole number, 0 or more. Default 0: none. A forecast from a
  logistic fit is as uncertain as `K`.

- conf_level:

  Level of the intervals: one number between 0 and 1. Default 0.95.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with three tables, each read with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `get_results(x, "life_cycle")` (the main table): one row per
  parameter, `parameter`, `estimate`, `std_error`, `conf_low`,
  `conf_high`. The parameters: `K`, `peak_year`, `delta_t`, and, derived
  from them without an interval, `peak_papers`, `year_10_percent`,
  `year_90_percent` and `year_99_percent`.

- `get_results(x, "fit")`: one row per measure, `measure` and `value`.
  `converged` (1 or 0), `iterations` (of
  [`nls()`](https://rdrr.io/r/stats/nls.html)), `years`, `peak_in_data`
  (1 when the fitted peak is within the years of the data, 0 when it is
  an extrapolation), `r_squared` (`NA` when every year has the same
  papers), `rmse`, `aic`, `bic` (as bibliometrix computes them, with
  three parameters).

- `get_results(x, "fitted")`: one row per year, forecast years last.
  `year`, `papers` and `cumulative` (`NA` for a forecast year), `fitted`
  (papers of the year on the curve) and `fitted_cumulative` (the
  cumulative curve).

`plot(x)` draws the papers per year as points and the fitted curve as a
line (a forecast dashed).

Raises `scientometrics_bad_input` for a bad `data`, `year`, `drop_last`,
`forecast` or `conf_level`; a missing year column, or one that holds no
year; or fewer than four years (from the first to the last, after
`drop_last`). Warns with `scientometrics_no_converge` when the fit does
not converge.

## Details

The papers of year `t` are the yearly increase of a cumulative logistic
curve (Meyer, Yung & Ausubel, 1999) \$\$N(t) = \frac{K}{1 + \exp(-(\ln
81 / \Delta t)(t - t_m))},\$\$ where \\(t_m\\) is `peak_year` and
\\(\Delta t\\) is `delta_t`, fitted by least squares to the papers of
each year. `K` is the total number of papers the field reaches;
`peak_year` the year of most papers, where half of `K` is reached;
`delta_t` the years from 10% to 90% of `K`. From them: `peak_papers`,
the papers in the peak year, `K log(81) / (4 delta_t)`;
`year_10_percent` and `year_90_percent`, `peak_year - delta_t / 2` and
`peak_year + delta_t / 2`; and `year_99_percent`,
`peak_year + delta_t log(99) / log(81)`.

The fit assumes that the field follows one logistic cycle, that every
year's count scatters about the curve with the same variance (least
squares), and that the years are independent. A field still growing fast
has no peak in the data, and its `K` and `peak_year` are then
extrapolations: wide intervals, `peak_in_data = 0` with a message, or a
fit that does not converge say so. The last year of an export is often
incomplete (`drop_last`).

The fit: [`stats::optim()`](https://rdrr.io/r/stats/optim.html)
(Nelder-Mead, on the logarithms of `K` and `delta_t`) from
bibliometrix's starting values, then
[`stats::nls()`](https://rdrr.io/r/stats/nls.html) from its result,
whose convergence is reported (`converged`) and whose standard errors
give Wald intervals with the t distribution on `years - 3` degrees of
freedom (for `K` and `delta_t` on the log scale, so that they stay
positive). A fit that does not converge warns with class
`scientometrics_no_converge`, its estimates are those of
[`optim()`](https://rdrr.io/r/stats/optim.html), and its intervals are
`NA`.

Differences from bibliometrix, on purpose: every year from the first to
the last is fitted, a year without papers as 0 (bibliometrix fits only
the years given to it); the parameters are not bounded (bibliometrix
keeps `K` between 1.01 and 10 times the papers so far, and returns a
bound without a word when the fit runs into it); no forecast is made
unless `forecast` asks.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Meyer, P. S., Yung, J. W., & Ausubel, J. H. (1999). A primer on logistic
growth and substitution: The mathematics of the Loglet Lab software.
*Technological Forecasting and Social Change*, 61(3), 247-271.
[doi:10.1016/S0040-1625(99)00021-9](https://doi.org/10.1016/S0040-1625%2899%2900021-9)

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
