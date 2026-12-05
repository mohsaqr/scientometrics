# Fit Lotka's law to the number of papers per author

`authorship_lotka()` counts the authors who wrote 1, 2, 3 ... papers and
fits Lotka's law to these counts. It answers how author productivity is
spread: by Lotka's law the number of authors with \\(x\\) papers falls
as \\(1 / x^\beta\\), with \\(\beta\\) near 2, so that most authors
write one paper and few write many.

Lotka's law (Lotka, 1926) is fitted in two ways. The first is the
regression of
[`bibliometrix::lotka()`](https://rdrr.io/pkg/bibliometrix/man/lotka.html):
a least-squares line of \\(\log\_{10}\\) of the proportion of authors on
\\(\log\_{10} x\\), one point per number of papers, whose slope with its
sign turned gives `beta` and whose intercept gives `constant`
(\\(10^{intercept}\\)), with `r_squared`. A slope that rises gives a
negative `beta`: it is not made positive, as bibliometrix makes it. The
second is `beta_mle`, the maximum-likelihood exponent of a discrete
power law on the papers of every author, \\(p(x) = x^{-\beta} /
\zeta(\beta)\\) for \\(x \ge 1\\) (Clauset et al., 2009), found on the
interval (1, 200), with a Wald interval from the curvature of the
log-likelihood. The regression weights every number of papers equally
and the likelihood weights every author equally, so the two exponents
differ most when a few very productive authors stretch the tail.

Authors are split from `AU` at `sep` and trimmed, and every piece
counts, as bibliometrix reads them here: all missing author lists
together count as one author, and so do all empty names.

## Usage

``` r
authorship_lotka(
  data,
  sep = ";",
  conf_level = 0.95,
  span = NULL,
  boot = 1000,
  seed = 1,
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

- sep:

  The separator between the values of one cell. Default `";"`.

- conf_level:

  The level of the interval of `beta_mle`: one number between 0 and 1.
  Default 0.95.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- boot:

  The number of sets of authors drawn from the law for the p-values of
  the two tests of fit: a whole number, 0 for no p-value. Default 1000.

- seed:

  The seed of those draws, a whole number, so that the p-values are the
  same every time; the random numbers of the session are left as they
  were. Default 1.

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

A `scientometrics_result` with two tables. `get_results(x, "lotka")` has
one row per number of papers written: `papers_written`, `authors` (the
authors who wrote that many), `proportion` (their share of all authors),
`theoretical` (the share Lotka's law gives with \\(\beta = 2\\)) and
`fitted` (the share it gives with the regression \\(\beta\\));
`theoretical` and `fitted` are rescaled to sum to 1 over the rows.
`get_results(x, "fit")` has one row per statistic, `measure` and
`value`: `beta`, `constant`, `r_squared`, `ks_beta2_statistic`,
`ks_beta2_p_value`, `ks_fitted_statistic`, `ks_fitted_p_value`,
`beta_mle` and, after it, the two ends of its interval, `beta_mle_low`
and `beta_mle_high`.

Raises `scientometrics_bad_input` when `data` is not a data frame, `AU`
is missing, `sep` is not one string, `boot` or `seed` is not a whole
number, `conf_level` is not one number between 0 and 1, or every author
has the same number of papers. Warns `scientometrics_no_converge` when
the maximum-likelihood exponent does not settle inside (1, 200);
`beta_mle_low` and `beta_mle_high` are then `NA`.

## The tests of fit

The distance of the data from the law is the Kolmogorov-Smirnov
statistic: the largest gap between the share of authors with \\(k\\)
papers or fewer and the share the law gives, \\(\sum\_{j \le k}
j^{-\beta} / \zeta(\beta)\\). It is given for Lotka's own law (\\(\beta
= 2\\), `ks_beta2_statistic`) and for the law with the
maximum-likelihood exponent (`ks_fitted_statistic`). Each p-value is
found by simulation, after Clauset et al. (2009): `boot` sets of as many
authors are drawn from the law, and the p-value is the share of the sets
at least as far from the law as the data. For the fitted law the
exponent is fitted again to every set, as it was to the data; without
this the p-value would be too large. A small p-value says that the data
is farther from the law than chance explains. bibliometrix compares the
two vectors of proportions with a two-sample test, which is not a test
of this: its statistic and p-value are not reproduced.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Lotka, A. J. (1926). The frequency distribution of scientific
productivity. *Journal of the Washington Academy of Sciences*, 16(12),
317-323.

Clauset, A., Shalizi, C. R., & Newman, M. E. J. (2009). Power-law
distributions in empirical data. *SIAM Review*, 51(4), 661-703.
[doi:10.1137/070710111](https://doi.org/10.1137/070710111)

## See also

[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for the papers per author without a law,
[`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md)
for the law of the sources.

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
#>     ks_beta2_p_value  0.951
#>  ks_fitted_statistic 0.0886
#>    ks_fitted_p_value  0.719
#>             beta_mle   2.22
#>         beta_mle_low   1.06
#>        beta_mle_high   3.38
get_results(law, "fit")
#>              measure      value
#>                 beta 0.79248125
#>             constant 0.49960991
#>            r_squared 0.75000000
#>   ks_beta2_statistic 0.13454822
#>     ks_beta2_p_value 0.95104895
#>  ks_fitted_statistic 0.08862608
#>    ks_fitted_p_value 0.71928072
#>             beta_mle 2.21649067
#>         beta_mle_low 1.05584685
#>        beta_mle_high 3.37713450
```
