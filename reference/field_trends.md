# Test trends in the annual indicators of a research field

Annual indicators describe the development of a research field: output,
collaboration, renewal of authors, cited references, keywords and
openness. `field_trends()` estimates up to 21 published indicators for
each year and tests each annual series for a monotonic trend with the
Mann-Kendall test and Sen's slope. Indicators whose column is absent
from the data are omitted.

## Usage

``` r
field_trends(
  data,
  span = NULL,
  conf_level = 0.95,
  adjust = "none",
  recent = 5,
  references = TRUE,
  min_papers = 1,
  sample_papers = NULL,
  sep = ";",
  cited = NULL,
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
  or a bibliometrix data frame, one row per paper, with a year (`PY`).
  Authors (`AU`), countries (`AU_CO`), cited references (`CR`), author
  keywords (`DE`), open access (`open_access`) and funding
  (`funding_details`, `funding_texts`) each add indicators.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95. A
  trend is reported when the p-value is below `1 - conf_level`.

- adjust:

  Adjustment of the p-values for the number of tests; a method of
  [`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such as
  `"BH"`. Default `"none"`. With an adjustment, trends are reported from
  the adjusted p-values.

- recent:

  Maximum age in years of a recent reference, for `price_index`; a
  non-negative integer. Default 5.

- references:

  Whether to compute the indicators of the cited references: `TRUE`
  (default) or `FALSE`, which is faster for large corpora.

- min_papers:

  Minimum number of papers per year; a positive integer. Years with
  fewer papers are excluded from the series, with a message. Default 1.

- sample_papers:

  Number of papers \\(m\\) for the rarefied number of keywords; a
  positive integer. Default `NULL`, the smallest annual number of papers
  with keywords. Years with fewer papers with keywords have the value
  `NA`.

- sep:

  Separator between the values of one cell. Default `";"`.

- cited:

  Cited references of papers read without references: the table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  read with `id` and matched to `data` by `id`. Default `NULL`, the
  references in `data`.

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
annual values with their intervals and Sen's line; `measure` selects
indicators or sections, such as `measure = c("papers", "references")`,
and `combined = FALSE` gives one figure per section.

`get_results(x, "status")`, one row per indicator:

- `section`, `indicator`, `label`: group, name and description;

- `kind`: `"count"`, `"share"`, `"mean"`, `"ratio"`, `"median"` or
  `"index"`;

- `years`: number of years with a value;

- `first_year`, `last_year`, `first`, `last`: first and last year with a
  value, and the values;

- `slope`, `slope_low`, `slope_high`, `intercept`: Sen's slope per year,
  confidence interval and intercept of the line;

- `tau`: Kendall's tau-b;

- `p_value`, `exact`: Mann-Kendall p-value, and whether it is exact;
  `p_adjusted`, with `adjust`;

- `serial_ratio`, `serial_p`: variance ratio and p-value of the
  correction for serial dependence. Both are `NA` when a year is
  missing; `serial_p` is also `NA` when the ratio is zero or negative;

- `trend`: `"rising"`, `"falling"` or `"no trend shown"`; `NA` with
  fewer than four values;

- `holds`: whether a reported trend remains after the correction; `NA`
  without a trend or without `serial_p`;

- `source`: publications that define or use the indicator.

`get_results(x, "years")`, one row per indicator and year:

- `section`, `indicator`, `label`, `year`;

- `value`, `conf_low`, `conf_high`: estimate and confidence interval;

- `n`, `basis`: number and type of units (papers, authors, references or
  keywords);

- `count`, `out_of`, `counted`: numerator, denominator and their
  description, for percentages and ratios.

`get_results(x, "shares")`, one row per percentage:

- `indicator`, `label`;

- `odds_ratio`, `or_low`, `or_high`: odds ratio per year and confidence
  interval;

- `dispersion`: dispersion of the quasi-binomial model;

- `chi_squared`, `p_value`: Cochran-Armitage test, one degree of
  freedom.

## Indicators

**Output**

- `papers`: number of papers.

**Collaboration**

- `degree_of_collaboration`: percentage of papers with two or more
  authors, among papers with authors.

- `collaborative_index`: mean number of authors per paper.

- `collaborative_coefficient`: \\(1 - \mathrm{mean}(1/n)\\), with
  \\(n\\) the number of authors of a paper; from 0 (single-authored
  papers only) towards 1.

- `international_collaboration`: percentage of papers with authors in
  two or more countries, among papers with a country.

**Community**

- `first_time_authors`: percentage of the authors of the year without a
  paper in an earlier year of the data.

**References**, with the age of a reference in years, from the cited to
the citing year; ages below 0 or above 100 are excluded

- `references_per_paper`: mean number of references, among papers with
  references.

- `price_index`: percentage of references aged at most `recent` years.

- `mean_reference_age`: mean age.

- `median_reference_age`: median age, the citing half-life.

**Themes**, with \\(V\\) distinct author keywords on \\(N\\) papers with
keywords, and \\(p_k\\) the proportion of all keyword uses that belong
to keyword \\(k\\)

- `keywords`: \\(V\\).

- `keywords_per_paper`: mean number of keywords per paper.

- `distinct_keywords_per_paper`: \\(V / N\\). The ratio decreases with
  \\(N\\), because a vocabulary grows more slowly than the texts.

- `rarefied_keywords`: expected number of distinct keywords in \\(m\\)
  papers (`sample_papers`), the same \\(m\\) in every year.

- `keyword_diversity`: \\(\exp(H)\\), with Shannon's entropy \\(H =
  -\sum_k p_k \ln p_k\\); the effective number of keywords of order 1.

- `keyword_diversity_2`: \\(1 / \sum_k p_k^2\\), the inverse of
  Simpson's index; the effective number of order 2.

- `keyword_evenness`: \\(H / \ln V\\), from 0 to 1.

- `keyword_stability`: number of keywords shared with the preceding
  year, divided by the number of keywords used in either year; from 0 to
  1.

- `new_keywords`: percentage of the keywords of the year not used in the
  preceding year.

The rarefied number of keywords is exact, without random sampling:
\$\$E(m) = \sum_k \left(1 - {N - f_k \choose m} \Big/ {N \choose
m}\right),\$\$ where \\(f_k\\) is the number of papers with keyword
\\(k\\).

**Openness**

- `open_access`: percentage of open-access papers.

- `funding_acknowledged`: percentage of papers that acknowledge funding.

## Annual estimates

- Percentages of papers, authors or keywords have Wilson score
  intervals.

- Means over papers have t intervals; the interval is `NA` in a year
  with one paper.

- `price_index` and `mean_reference_age` are ratios of sums over papers.
  The interval uses the variance of a ratio estimator, with the paper as
  the sampling unit.

- The other indicators have no interval.

## Inference

The Mann-Kendall statistic for the annual values \\(x_i\\) of years
\\(t_i\\) is \$\$S = \sum\_{t_i \< t_j} \mathrm{sign}(x_j - x_i).\$\$
The p-value is two-sided. It is exact for series of fewer than 50 years
without ties, and otherwise from the normal approximation with a
tie-corrected variance and a continuity correction. Sen's slope is the
median of the slopes between all pairs of years, with a rank-based
confidence interval. A trend is reported when the p-value is below
`1 - conf_level`, with the direction of Kendall's tau. The method has
been applied to annual series of publications.

The Hamed-Rao correction for serial dependence multiplies the variance
of \\(S\\) by a ratio (`serial_ratio`) estimated from the significant
autocorrelations of the ranks of the detrended series. The corrected
p-value (`serial_p`) uses the normal approximation.

Percentages are also tested on the underlying counts (table `shares`):
the Cochran-Armitage test for a linear trend in proportions, and the
odds ratio per year from a quasi-binomial logistic regression, with a
standard error scaled by the dispersion of the years around the fitted
line.

P-values are unadjusted by default; `adjust = "BH"` controls the false
discovery rate.

## Interpretation

- Sen's slope is the change per year in the unit of the indicator, such
  as percentage points for a percentage.

- An odds ratio above 1 indicates an increase. In large corpora the
  Cochran-Armitage test is significant for very small trends; the odds
  ratio and its interval give the size.

- Team size, international collaboration, the number of references and
  open access increase in science as a whole. An increase in one field
  is not sufficient evidence of maturity.

- A rising stability index indicates consolidation of the terminology.

- Citations are excluded, because citation counts of different
  publication years are comparable only with a fixed citation window.

## Assumptions

- The Mann-Kendall test assumes serially independent years. The
  correction requires a value in every year between the first and the
  last, and is uncertain for short series.

- At least four annual values are required for a test. The interval of
  Sen's slope is approximate for ten years or fewer.

- Incomplete indexing of the most recent years biases the number of
  papers; `span` and `drop` exclude such years.

- Earlier papers are those in the data. `first_time_authors` is `NA` in
  the first year and overestimated in the years that follow.

- Team size is the number of names on a paper. Two identical names on
  one paper count as two in the collaboration indicators and as one in
  `first_time_authors`.

- Keywords are compared without regard to capitals, and each counts once
  per paper. Spelling variants count as different keywords;
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  merges variants.

- A paper with an empty open-access field counts as closed, and a paper
  with empty funding fields as unfunded.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; `data` without
  rows or without a year; fewer than four years with `min_papers`
  papers; no paper of `data` in `cited`.

- Warning `scientometrics_no_converge`: no convergence of the logistic
  regression of a percentage; the odds ratio is `NA`.

- Message: years excluded by `min_papers`; papers without authors; names
  repeated on a paper.

## See also

[`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
and
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
for the keywords and the authors in depth;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md),
[`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md),
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
and
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md)
for single indicators;
[`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md)
and
[`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
for the themes.

## Examples

``` r
# Twelve papers a year for ten years, whose teams grow with the years.
set.seed(1)
papers <- data.frame(
  year = rep(2012:2021, each = 12),
  authors = vapply(rep(seq_len(10), each = 12), \(step) {
    paste(sample(LETTERS, sample(seq_len(1 + step %/% 3), 1)), collapse = ";")
  }, character(1))
)
status <- field_trends(papers)
status
#> Field status, 2012 to 2021: 5 indicators over 10 years; 2 rising, 1 falling, 2 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Output
#>                                                                                2012             2021  change a year (95% interval)  p      trend
#>   Papers                                                                         12               12                    0 (0 to 0)  1.000  no trend shown
#> 
#> Collaboration
#>                                                                                2012             2021  change a year (95% interval)  p      trend
#>   Multi-authored papers, percent (degree of collaboration)           0 of 12 (0.0%)  7 of 12 (58.3%)             +5.95 (0 to 12.5)  0.079  no trend shown
#>   Authors per paper (collaborative index)                                      1.00             2.00      +0.111 (0.0556 to 0.167)  0.012  rising
#>   Collaborative coefficient                                                    0.00             0.35   +0.0394 (0.00694 to 0.0625)  0.030  rising
#> 
#> Community
#>                                                                                2012             2021  change a year (95% interval)  p      trend
#>   First-time authors, percent of the year's authors         4 of 9 (44.4%), in 2013   0 of 17 (0.0%)            -6.19 (-9.26 to 0)  0.004  falling
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares").
get_results(status, "status")
#>        section                 indicator
#>         Output                    papers
#>  Collaboration   degree_of_collaboration
#>  Collaboration       collaborative_index
#>  Collaboration collaborative_coefficient
#>      Community        first_time_authors
#>                                                     label  kind years
#>                                                    Papers count    10
#>  Multi-authored papers, percent (degree of collaboration) share    10
#>                   Authors per paper (collaborative index)  mean    10
#>                                 Collaborative coefficient  mean    10
#>         First-time authors, percent of the year's authors share     9
#>  first_year last_year    first       last       slope    slope_low slope_high
#>        2012      2021 12.00000 12.0000000  0.00000000  0.000000000  0.0000000
#>        2012      2021  0.00000 58.3333333  5.95238095  0.000000000 12.5000000
#>        2012      2021  1.00000  2.0000000  0.11111111  0.055555556  0.1666667
#>        2012      2021  0.00000  0.3541667  0.03935185  0.006944444  0.0625000
#>        2013      2021 44.44444  0.0000000 -6.18622449 -9.259259259  0.0000000
#>     intercept        tau     p_value exact serial_ratio    serial_p
#>      12.00000  0.0000000 1.000000000 FALSE           NA          NA
#>  -11964.88095  0.4836508 0.078567625 FALSE            1 0.078567625
#>    -222.52778  0.6592612 0.011580534 FALSE            1 0.011580534
#>     -79.13657  0.5683286 0.030463803 FALSE            1 0.030463803
#>   12490.24235 -0.8498366 0.003972243 FALSE            1 0.003972243
#>           trend holds                                           source
#>  no trend shown    NA             Price (1963); Bornmann & Mutz (2015)
#>  no trend shown    NA                               Subramanyam (1983)
#>          rising  TRUE                                    Lawani (1986)
#>          rising  TRUE                Ajiferuke, Burrell & Tague (1988)
#>         falling  TRUE Price & Gursey (1975); Bettencourt et al. (2008)
# One indicator year by year: the mean number of authors per paper.
team_size <- get_results(status, "years", measure = "collaborative_index")
team_size
#>        section           indicator                                   label year
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2012
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2013
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2014
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2015
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2016
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2017
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2018
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2019
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2020
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2021
#>     value conf_low conf_high  n  basis count out_of counted
#>  1.000000 1.000000  1.000000 12 papers    NA     NA      NA
#>  1.000000 1.000000  1.000000 12 papers    NA     NA      NA
#>  1.583333 1.256163  1.910503 12 papers    NA     NA      NA
#>  1.416667 1.089497  1.743837 12 papers    NA     NA      NA
#>  1.500000 1.168189  1.831811 12 papers    NA     NA      NA
#>  1.500000 1.071634  1.928366 12 papers    NA     NA      NA
#>  2.250000 1.771072  2.728928 12 papers    NA     NA      NA
#>  1.666667 1.102696  2.230637 12 papers    NA     NA      NA
#>  2.166667 1.361460  2.971874 12 papers    NA     NA      NA
#>  2.000000 1.336378  2.663622 12 papers    NA     NA      NA
get_results(status, "shares")
#>                indicator
#>  degree_of_collaboration
#>       first_time_authors
#>                                                     label odds_ratio    or_low
#>  Multi-authored papers, percent (degree of collaboration)  1.2935680 0.9953167
#>         First-time authors, percent of the year's authors  0.4106373 0.2882876
#>    or_high dispersion chi_squared      p_value
#>  1.6811916  2.4981674    13.83793 1.992730e-04
#>  0.5849124  0.4398455    27.47076 1.594876e-07
```
