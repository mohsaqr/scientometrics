# Fit Lotka's law to the number of papers per author

Lotka's law describes the distribution of papers over authors: the
proportion of authors with \\(x\\) papers is proportional to \\(1 /
x^\beta\\), with \\(\beta\\) near 2. `authorship_lotka()` estimates the
exponent by least squares and by maximum likelihood, and tests the fit
of the law by simulation.

## Usage

``` r
authorship_lotka(
  data,
  sep = ";",
  conf_level = 0.95,
  span = NULL,
  boot = 1000,
  seed = NULL,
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

- sep:

  Separator between the values of one cell. Default `";"`.

- conf_level:

  Confidence level of the interval of `beta_mle`, between 0 and 1.
  Default 0.95.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- boot:

  Number of simulated samples \\(B\\) for the p-values; a non-negative
  integer. Default 1000; 0 omits the p-values.

- seed:

  Seed of the simulation; a non-negative integer, or `NULL` for a seed
  drawn from the random state of the session (reproduced by
  [`set.seed()`](https://rdrr.io/r/base/Random.html) before the call).
  Default `NULL`. With a seed, the random state of the session is
  unchanged.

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

`get_results(x, "lotka")`, one row per number of papers that occurs:

- `papers_written`: number of papers \\(x\\);

- `authors`, `proportion`: number and proportion of authors with \\(x\\)
  papers;

- `theoretical`, `fitted`: proportions under the law with \\(\beta =
  2\\) and with the least-squares estimate, rescaled to a sum of 1 over
  the rows.

`get_results(x, "fit")`, one row per statistic, with the columns
`measure` and `value`:

- `beta`, `constant`, `r_squared`: least-squares estimates and
  coefficient of determination;

- `ks_beta2_statistic`, `ks_beta2_p_value`: distance and p-value for
  \\(\beta = 2\\);

- `ks_fitted_statistic`, `ks_fitted_p_value`: distance and p-value for
  `beta_mle`;

- `beta_mle`, `beta_mle_low`, `beta_mle_high`: maximum-likelihood
  estimate and confidence interval.

## Estimator

With \\(f(x)\\) the observed proportion of authors with \\(x\\) papers,
the least-squares estimate (`beta`) is the slope, with reversed sign, of
\$\$\log\_{10} f(x) = \log\_{10} C - \beta \log\_{10} x,\$\$ with one
observation for each number of papers that occurs; `constant` is
\\(C\\). This is the regression of
[`bibliometrix::lotka()`](https://rdrr.io/pkg/bibliometrix/man/lotka.html).

The maximum-likelihood estimate (`beta_mle`) is based on the discrete
power law, \$\$p(x) = \frac{x^{-\beta}}{\zeta(\beta)}, \qquad x \ge
1,\$\$ where \\(\zeta\\) is the Riemann zeta function. The likelihood is
maximised for exponents between 1 and 200. Least squares weights all
numbers of papers equally, and maximum likelihood all authors equally.

## Inference

The confidence interval of `beta_mle` is a Wald interval from the
curvature of the log-likelihood.

The distance between the data and the law is the Kolmogorov-Smirnov
statistic, \$\$KS = \max_k \left\| F(k) - \sum\_{j=1}^{k}
\frac{j^{-\beta}}{\zeta(\beta)} \right\|,\$\$ where \\(F(k)\\) is the
observed proportion of authors with at most \\(k\\) papers. It is
computed for \\(\beta = 2\\) (`ks_beta2_statistic`) and for \\(\beta\\)
equal to `beta_mle` (`ks_fitted_statistic`). The p-value is \$\$P =
\frac{1 + b}{1 + B},\$\$ where \\(b\\) of \\(B\\) samples simulated from
the law, each with the observed number of authors, have a distance at
least as large as the observed distance. For the fitted law, the
exponent is estimated again in each sample. Simulated values above
100,000 papers are set to 100,000.

## Interpretation

A larger exponent corresponds to a larger proportion of authors with one
paper. Under the law with \\(\beta = 2\\), 61% of the authors have one
paper. A small p-value indicates a departure from the law. With many
authors, a small distance can be statistically significant.

## Assumptions

- Names are compared as written: a difference in case or spacing gives
  two authors.

- Missing author fields together count as one author, and empty names,
  also after a final separator, as another.

- The exponent decreases with the length of the period; exponents of
  periods of different length are not comparable.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the function returns the stored tables without computation.
Arguments that change the analysis, such as `span` or `boot`, raise an
error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no `authors`
  column; no paper in `span`; the same number of papers for all authors.

- Warning `scientometrics_no_converge`: no maximum of the likelihood
  between 1 and 200; the confidence limits are `NA`.

## See also

[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for the distribution of papers per author;
[`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md)
for the distribution of papers over sources.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P")
)
# KIM J wrote 4 papers, LEE A 2, and PARK S, CHO M and RAO P 1 each.
law <- authorship_lotka(papers)
law
#> Lotka's law: 5 authors; beta 0.792 (regression), 2.216 (maximum likelihood)
#>  papers_written authors proportion theoretical fitted
#>               1       3        0.6     0.76190 0.5234
#>               2       1        0.2     0.19048 0.3022
#>               4       1        0.2     0.04762 0.1745
#> 
#> fit:
#>              measure  value
#>                 beta  0.792
#>             constant    0.5
#>            r_squared   0.75
#>   ks_beta2_statistic  0.135
#>     ks_beta2_p_value   0.94
#>  ks_fitted_statistic 0.0886
#>    ks_fitted_p_value   0.68
#>             beta_mle   2.22
#>         beta_mle_low   1.06
#>        beta_mle_high   3.38
get_results(law, "fit")
#>              measure      value
#>                 beta 0.79248125
#>             constant 0.49960991
#>            r_squared 0.75000000
#>   ks_beta2_statistic 0.13454822
#>     ks_beta2_p_value 0.94005994
#>  ks_fitted_statistic 0.08862608
#>    ks_fitted_p_value 0.68031968
#>             beta_mle 2.21649067
#>         beta_mle_low 1.05584685
#>        beta_mle_high 3.37713450
```
