# Estimate the annual growth rate and doubling time of the production

`field_growth()` fits exponential growth to the papers per year and
gives the annual growth rate and the doubling time, with confidence
intervals. It answers how fast a literature grows: by what percent the
papers of a year exceed those of the year before, and in how many years
the annual output doubles. These are the usual measures of the growth of
a literature (Bornmann & Mutz, 2015).

The papers of every year from the first to the last, years without
papers counted as 0, are regressed on the year with a log link, \\(\log
E(n_t) = a + b t\\), and the dispersion is estimated (quasi-Poisson;
Wedderburn, 1974; McCullagh & Nelder, 1989), so a year without papers
needs no special treatment and the intervals widen when the counts
scatter more than a Poisson count would. The growth rate is \\(100
(e^b - 1)\\) percent a year and the doubling time \\(\log 2 / b\\) years
(`Inf` when \\(b \le 0\\)). Their intervals are those of \\(b \pm
t\_{T-2} \\, se(b)\\), with \\(T\\) the years, carried through the same
formulas. Two simpler rates stand beside it:

- `cagr_percent`: the compound annual growth rate of bibliometrix's
  [`summary()`](https://rdrr.io/r/base/summary.html), from the first and
  the last year with papers alone, \\(100 ((n\_{last} / n\_{first})^{1 /
  (last - first)} - 1)\\), rounded to two decimals.

- `average_growth_percent`: the mean of the year-to-year changes \\(100
  (n_t / n\_{t-1} - 1)\\), over every pair of consecutive years whose
  first year has papers, with the t interval of that mean. A few papers
  in the early years make single changes very large, and the mean with
  them: read it beside the other two.

The last year of a corpus is often incomplete and pulls the rate down:
compare the result with `drop_last = TRUE`.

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

  The publication-year column, by name. Default `"PY"`.

- drop_last:

  `TRUE` leaves the last year out of every measure; `FALSE` (default)
  keeps it.

- conf_level:

  The level of the intervals: one number between 0 and 1. Default 0.95.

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

A `scientometrics_result` with two tables. `get_results(x, "growth")`
has one row per measure: `measure`, `value`, `conf_low`, `conf_high` and
`note` (what the measure is and what it rests on). The measures are
`years` (in the fit), `papers`, `growth_percent_per_year`,
`doubling_time_years` (an interval reaching `Inf` when no growth cannot
be ruled out), `cagr_percent`, `average_growth_percent` and `dispersion`
(1 for Poisson scatter). `get_results(x, "fitted")` has one row per
year: `year`, `papers` and `fitted` (the papers the model gives).

Raises `scientometrics_bad_input` when `data` is not a data frame, the
year column is missing or holds no year, `drop_last` is not `TRUE` or
`FALSE`, `conf_level` is not one number between 0 and 1, or the fit
would cover fewer than three years. Warns `scientometrics_no_converge`
when the regression does not converge.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Bornmann, L., & Mutz, R. (2015). Growth rates of modern science: A
bibliometric analysis based on the number of publications and cited
references. *Journal of the Association for Information Science and
Technology*, 66(11), 2215-2222.
[doi:10.1002/asi.23329](https://doi.org/10.1002/asi.23329)

McCullagh, P., & Nelder, J. A. (1989). *Generalized linear models* (2nd
ed.). Chapman and Hall.
[doi:10.1007/978-1-4899-3242-6](https://doi.org/10.1007/978-1-4899-3242-6)

Wedderburn, R. W. M. (1974). Quasi-likelihood functions, generalized
linear models, and the Gauss-Newton method. *Biometrika*, 61(3),
439-447.
[doi:10.1093/biomet/61.3.439](https://doi.org/10.1093/biomet/61.3.439)

## See also

[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
for the papers per year,
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the corpus in figures.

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
