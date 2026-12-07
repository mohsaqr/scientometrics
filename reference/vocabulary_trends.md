# Test trends in the keywords of a research field

The vocabulary of a research field is the set of keywords of its papers.
`vocabulary_trends()` estimates 25 published indicators of the size,
distribution, concentration, continuity and co-occurrence of the
keywords for each year, and tests each annual series for a monotonic
trend with the Mann-Kendall test.

For the `n` most frequent keywords the function estimates the period of
use, the trend, the strongest burst and an emergence score. The duration
of use of all keywords is estimated by survival analysis.

## Usage

``` r
vocabulary_trends(
  data,
  plus = FALSE,
  n = 20,
  span = NULL,
  conf_level = 0.95,
  adjust = "none",
  leading = 10,
  min_papers = 1,
  sample_papers = NULL,
  s = 2,
  gamma = 1,
  survival_years = 10,
  column = NULL,
  sep = ";",
  ...,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with a year (`PY`)
  and keywords (`DE` or `ID`). Authors (`AU`) are used for the emergence
  of keywords.

- plus:

  Whether to analyse the Keywords Plus of the database (`ID`) in place
  of the author keywords (`DE`): `TRUE` or `FALSE` (default).

- n:

  Number of keywords in the table `keywords`, the most frequent first; a
  positive integer, `Inf` or `"all"`. Default 20.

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

- leading:

  Number of most frequent keywords compared in `top_turnover`; a
  positive integer. Default 10.

- min_papers:

  Minimum number of papers per year; a positive integer. Years with
  fewer papers are excluded from the series, with a message. Default 1.

- sample_papers:

  Number of papers \\(m\\) for the rarefied number of keywords; a
  positive integer. Default `NULL`, the smallest annual number of papers
  with keywords. Years with fewer papers with keywords have the value
  `NA`.

- s, gamma:

  Parameters of the burst model: `s`, the ratio of the burst rate to the
  overall rate, above 1 (default 2); `gamma`, the cost of entering a
  burst, 0 or more (default 1). Larger values give fewer bursts.

- survival_years:

  Maximum duration in years in the table `survival`; a positive integer.
  Default 10.

- column:

  Column of keywords analysed in place of `DE` or `ID`. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- ...:

  The earlier argument name `top` for `leading`, accepted with a
  warning. Other arguments are refused.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with five tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
annual values with their intervals and Sen's line; `measure` selects
indicators or sections, such as `measure = c("keywords", "continuity")`,
and `combined = FALSE` gives one figure per section.

`get_results(x, "status")`, one row per indicator,
`get_results(x, "years")`, one row per indicator and year, and
`get_results(x, "shares")`, one row per percentage, have the columns
described in
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md).

`get_results(x, "keywords")`, one row per keyword, in decreasing order
of `slope`:

- `keyword`: the keyword as first written;

- `papers`: number of papers in the years tested;

- `first_used`, `year_q1`, `year_median`, `year_q3`, `year_mean`: first
  year, quartiles and mean of the publication years;

- `first_percent`, `last_percent`: percentage of papers in the first and
  the last year;

- `slope`, `slope_low`, `slope_high`: Sen's slope in percentage points
  per year, and confidence interval;

- `tau`, `p_value`, `trend`, `serial_p`, `holds`: as in
  [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md);
  `p_adjusted`, with `adjust`;

- `odds_ratio`, `or_low`, `or_high`: odds ratio per year and confidence
  interval;

- `z_score`: the last year against the earlier years; `NA` when the
  earlier years do not vary;

- `burst_start`, `burst_end`, `burst_weight`: strongest burst; `NA`
  without a burst;

- `emergence_score`, `emergent`: `NA` unless the last ten years are
  consecutive.

The columns from `first_percent` to `or_high` are `NA` when fewer than
four years have keywords; the most frequent keyword is then first.

`get_results(x, "survival")`, one row per duration:

- `years`: duration in years;

- `keywords_at_risk`, `left`: numbers of keywords followed and of exits;

- `percent_in_use`, `conf_low`, `conf_high`: percentage still in use and
  confidence interval.

The table `survival` is absent when no keyword is first used after the
first year of the data.

## Indicators

In a year with \\(N\\) papers with keywords, \\(V\\) is the number of
distinct keywords, \\(f_k\\) the number of papers with keyword \\(k\\),
\\(U = \sum_k f_k\\) the number of uses, \\(p_k = f_k / U\\) and \\(H =
-\sum_k p_k \ln p_k\\) the entropy.

**Size**

- `keywords`: \\(V\\).

- `keywords_per_paper`: mean number of keywords, among papers with
  keywords.

- `papers_with_keywords`: percentage of papers with keywords.

- `type_token_ratio`: \\(V / U\\). The number of words explains over 90%
  of the variation of this ratio.

- `rarefied_keywords`: expected number of distinct keywords in
  `sample_papers` papers, the same number in every year.
  [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
  gives the formula.

**Distribution**

- `single_use_keywords`: percentage of keywords with \\(f_k = 1\\).

- `zipf_exponent`: negative least-squares slope of \\(\ln f_k\\) on the
  logarithm of the rank, for three or more keywords. The estimate is
  approximate and no test of a power law.

- `top_turnover`: percentage of the `leading` most frequent keywords
  absent from the same list of the preceding year. Ties are resolved
  alphabetically. The value is `NA` when either year has fewer than
  `leading` keywords.

**Concentration**

- `gini`: Gini coefficient of \\(f_k\\).

- `repeat_rate`: \\(\sum_k p_k^2\\).

- `consensus`: \\(1 - H / \ln V\\), from 0 (equal use) to 1.

- `keyword_diversity`, `keyword_diversity_2`: effective numbers of
  keywords of order 1, \\(\exp(H)\\), and of order 2, \\(1 / \sum_k
  p_k^2\\).

**Continuity**, between the year and the preceding year unless stated

- `new_keywords`: percentage of keywords not used in any earlier year of
  the data.

- `keywords_not_used_the_year_before`: percentage of keywords not used
  in the preceding year.

- `keyword_stability`: number of shared keywords divided by the number
  of keywords used in either year.

- `rapid_discovery`: 1 minus the cosine similarity of the keyword sets
  (presence or absence).

- `core_stability`: cosine similarity of the frequencies \\(f_k\\).

- `divergence`: Jensen-Shannon divergence of the distributions
  \\(p_k\\), with logarithms to base 2; from 0 (identical) to 1.

**Network**, with the keywords of the year linked when they occur on the
same paper

- `pairs`, `pairs_per_keyword`: number of links, and mean number of
  links per keyword.

- `density`: proportion of the possible links present.

- `clustering`: global clustering coefficient.

- `largest_component`: percentage of keywords in the largest connected
  component.

- `new_pairs`: percentage of links absent from all earlier years of the
  data.

## Inference

Each annual series is tested with the Mann-Kendall test, with Sen's
slope as the change per year. `serial_p` is the p-value after the
Hamed-Rao correction for serial dependence. Percentages are also tested
on the underlying counts with the Cochran-Armitage test and a
quasi-binomial logistic regression, which gives the odds ratio per year.
A trend is reported when the p-value is below `1 - conf_level`. P-values
are unadjusted by default.
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
describes the tests and the intervals of the annual values.

## Individual keywords

- **Trend**: the same tests, applied to the percentage of the papers
  with keywords that contain the keyword.

- **z-score**: the percentage in the last year minus the mean of the
  earlier years, in standard deviations of the earlier years.

- **Burst**: an interval of years in the burst state of the two-state
  model of Kleinberg (2003, section 4), with a rate `s` times the
  overall rate of the keyword. The interval with the largest weight is
  reported.

**Emergence score**. The score is computed from the last ten years when
these are consecutive, as three base years and seven active years: \$\$E
= 2\\,\[q(5,7) - q(1,3)\] + 10\\,\[q(6,7) - q(4,5)\] +
\frac{10}{3}\\,\[q(7,7) - q(4,4)\],\$\$ where \\(q(a, b) =
\sum\_{i=a}^{b} r_i / \sum\_{i=a}^{b} \sqrt{d_i}\\) over the active
years \\(a\\) to \\(b\\), with \\(r_i\\) papers with the keyword among
\\(d_i\\) papers with keywords in active year \\(i\\).

A keyword is emergent when all of the following hold:

- \\(E \> 1.77\\), an incidental threshold;

- use in at least three years and seven papers of the ten years;

- at least twice as many papers in the active as in the base years;

- use in fewer than 15% of the papers of the base years;

- at least two authors with different sets of papers on the keyword,
  when the data contain authors.

## Survival

Each keyword first used after the first year of the data is followed
from the first to the last year of use. Exit is absence from the last
year of the data; keywords used in that year are censored. The
percentage in use after 1, 2, ... years is the product-limit estimate,
with Greenwood confidence limits on the log scale.

## Interpretation

- Sen's slope is the change per year in the unit of the indicator; for a
  keyword, in percentage points per year.

- Most indicators depend on the number of papers per year. Only
  `rarefied_keywords` refers to the same number of papers in every year.

- Interpretations of turnover differ. A rising stability index has been
  interpreted as consolidation of the terminology, and turnover of
  peripheral keywords with a stable core as a characteristic of mature
  science.

- Interpretations of the network indicators also differ between studies;
  the indicators are descriptive.

## Assumptions

- Keywords are compared without regard to capitals and surrounding
  spaces, and each counts once per paper. A spelling variant counts as a
  new, a single-use and a lost keyword.
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  merges variants.

- Earlier years are those in the data. Comparisons with earlier years
  are `NA` in the first year, and comparisons with the preceding year
  also after a year without keywords.

- The Mann-Kendall test assumes serially independent years. The
  correction requires a value in every year and is uncertain for short
  series.

- `clustering` and `largest_component` require the igraph package and
  are omitted without it.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; `data` without
  rows, a year or a column of keywords; no keyword in the years tested;
  fewer than four years with `min_papers` papers.

- Warning `scientometrics_no_converge`: no convergence of the logistic
  regression of a percentage; the odds ratio is `NA`.

- Warning `scientometrics_renamed`: use of the earlier argument name
  `top`.

- Message: years excluded by `min_papers`.

## See also

[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
for the field as a whole,
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
for its authors;
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
[`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md),
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
and
[`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md)
for the topics;
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
to merge spellings first.

## Examples

``` r
# Twelve papers a year for ten years, each with three of eight keywords.
set.seed(1)
words <- c("networks", "learning", "feedback", "games", "writing", "tutoring",
           "dashboards", "ethics")
papers <- data.frame(
  year = rep(2012:2021, each = 12),
  keywords = vapply(seq_len(120), \(i) paste(sample(words, 3), collapse = "; "), character(1))
)
status <- vocabulary_trends(papers, n = 8, leading = 3)
status
#> Keyword status, 2012 to 2021: 25 indicators over 10 years; 0 rising, 1 falling, 24 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Size
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Distinct keywords (size of the vocabulary)                                                      8                  8                       0 (0 to 0)  1.000  no trend shown
#>   Keywords per paper                                                                           3.00               3.00                       0 (0 to 0)  1.000  no trend shown
#>   Papers with keywords, percent                                                   12 of 12 (100.0%)  12 of 12 (100.0%)                       0 (0 to 0)  1.000  no trend shown
#>   Distinct keywords per use (type-token ratio)                                                 0.22               0.22                       0 (0 to 0)  1.000  no trend shown
#>   Distinct keywords expected in 12 papers (rarefied)                                           8.00               8.00                       0 (0 to 0)  1.000  no trend shown
#> 
#> Distribution
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Keywords used in one paper only, percent of the year's keywords                     0 of 8 (0.0%)      0 of 8 (0.0%)                       0 (0 to 0)  0.695  no trend shown
#>   Zipf exponent of the keyword frequencies                                                     0.45               0.42     -0.00432 (-0.0606 to 0.0295)  0.530  no trend shown
#>   Turnover of the 3 most used keywords, percent                                      33.3%, in 2013              66.7%                    0 (0 to 6.67)  0.270  no trend shown
#> 
#> Concentration
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Gini coefficient of the keyword frequencies                                                  0.17               0.16    -0.00154 (-0.0185 to 0.00972)  0.653  no trend shown
#>   Repeat rate (Simpson, Herfindahl)                                                            0.14               0.14    -0.00022 (-0.0027 to 0.00154)  0.650  no trend shown
#>   Consensus (1 - entropy over its largest value)                                             0.0257              0.023  -0.000384 (-0.00619 to 0.00349)  0.530  no trend shown
#>   Effective number of keywords (Hill 1, exp of Shannon's entropy)                              7.58               7.63     +0.00608 (-0.0547 to 0.0935)  0.530  no trend shown
#>   Effective number of keywords (Hill 2, inverse of the repeat rate)                            7.28               7.36       +0.0118 (-0.0775 to 0.133)  0.650  no trend shown
#> 
#> Continuity
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Keywords new to the field, percent of the year's keywords                  0 of 8 (0.0%), in 2013      0 of 8 (0.0%)                       0 (0 to 0)  1.000  no trend shown
#>   Keywords not used the year before, percent of the year's keywords          0 of 8 (0.0%), in 2013      0 of 8 (0.0%)                       0 (0 to 0)  1.000  no trend shown
#>   Keywords shared with the year before (stability index)                              1.00, in 2013               1.00                       0 (0 to 0)  1.000  no trend shown
#>   Rapid discovery (1 - cosine of the keywords present, year on year)                  0.00, in 2013               0.00                       0 (0 to 0)  1.000  no trend shown
#>   Stability of the core (cosine of the keyword frequencies, year on year)             0.86, in 2013               0.91     +0.00335 (-0.0085 to 0.0178)  0.477  no trend shown
#>   Divergence from the year before (Jensen-Shannon, 0 to 1)                          0.0753, in 2013             0.0408    -0.00311 (-0.0089 to 0.00183)  0.180  no trend shown
#> 
#> Network
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Pairs of keywords used together (links)                                                        22                 22                0 (-0.5 to 0.571)  0.854  no trend shown
#>   Links per keyword (average degree)                                                           5.50               5.50              0 (-0.125 to 0.143)  0.854  no trend shown
#>   Density of the keyword network                                                               0.79               0.79            0 (-0.0179 to 0.0204)  0.854  no trend shown
#>   Clustering coefficient of the keyword network                                                0.76               0.81    +0.00344 (-0.00759 to 0.0238)  1.000  no trend shown
#>   Keywords in the largest component, percent                                                 100.0%             100.0%                       0 (0 to 0)  1.000  no trend shown
#>   Pairs new to the field, percent of the year's pairs                      5 of 19 (26.3%), in 2013     0 of 22 (0.0%)                   0 (-1.59 to 0)  0.043  falling
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares"), get_results(x, "keywords").
get_results(status, "keywords")
#>     keyword papers first_used year_q1 year_median year_q3 year_mean
#>  dashboards     49       2012 2014.00      2017.0 2019.00  2017.041
#>       games     47       2012 2014.50      2017.0 2019.00  2016.851
#>    feedback     38       2012 2015.00      2016.0 2019.00  2016.526
#>    networks     50       2012 2014.25      2017.0 2019.00  2016.740
#>     writing     42       2012 2015.00      2017.5 2019.00  2016.881
#>    learning     44       2012 2013.00      2016.0 2018.25  2016.205
#>      ethics     47       2012 2013.50      2016.0 2018.50  2015.936
#>    tutoring     43       2012 2013.00      2015.0 2018.00  2015.744
#>  first_percent last_percent     slope slope_low slope_high        tau
#>       16.66667     50.00000  3.333333  0.000000   7.142857  0.4836508
#>       25.00000     41.66667  1.666667  0.000000   4.166667  0.3676073
#>       33.33333     50.00000  0.000000 -6.250000   5.555556  0.0000000
#>       50.00000     41.66667  0.000000  0.000000   3.333333  0.3265986
#>       41.66667     41.66667  0.000000 -1.666667   5.555556  0.1987616
#>       50.00000     33.33333 -1.388889 -4.166667   0.000000 -0.3975232
#>       33.33333     16.66667 -2.083333 -6.666667   0.000000 -0.4242641
#>       50.00000     25.00000 -3.333333 -5.555556   0.000000 -0.5656854
#>     p_value          trend   serial_p holds odds_ratio    or_low   or_high
#>  0.07686102 no trend shown 0.07686102    NA  1.1190922 0.9813170 1.2762109
#>  0.19300561 no trend shown 0.19300561    NA  1.0729157 0.9757133 1.1798015
#>  1.00000000 no trend shown 1.00000000    NA  1.0046790 0.8273742 1.2199800
#>  0.26322343 no trend shown 0.26322343    NA  1.0512962 0.9611530 1.1498936
#>  0.50958886 no trend shown 0.57540769    NA  1.0741153 0.8978304 1.2850128
#>  0.15883379 no trend shown 0.15883379    NA  0.9448071 0.8291023 1.0766591
#>  0.11965831 no trend shown 0.11965831    NA  0.8921226 0.7724653 1.0303152
#>  0.03525130        falling 0.03525130  TRUE  0.8636463 0.7726482 0.9653615
#>     z_score burst_start burst_end burst_weight emergence_score emergent
#>   0.7122763          NA        NA           NA      -0.5773503    FALSE
#>   0.2721655          NA        NA           NA       1.1547005    FALSE
#>   1.3501761          NA        NA           NA       9.4300544    FALSE
#>   0.0000000          NA        NA           NA       3.2716515    FALSE
#>   0.4523674        2018      2018     2.452418      -6.8319782    FALSE
#>  -0.2944841          NA        NA           NA       1.3471506    FALSE
#>  -1.8973666          NA        NA           NA      -2.7905263    FALSE
#>  -0.8666667          NA        NA           NA      -5.0037023    FALSE
stability <- get_results(status, "years", measure = "keyword_stability")
stability
#>     section         indicator
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>                                                   label year value conf_low
#>  Keywords shared with the year before (stability index) 2012    NA       NA
#>  Keywords shared with the year before (stability index) 2013     1       NA
#>  Keywords shared with the year before (stability index) 2014     1       NA
#>  Keywords shared with the year before (stability index) 2015     1       NA
#>  Keywords shared with the year before (stability index) 2016     1       NA
#>  Keywords shared with the year before (stability index) 2017     1       NA
#>  Keywords shared with the year before (stability index) 2018     1       NA
#>  Keywords shared with the year before (stability index) 2019     1       NA
#>  Keywords shared with the year before (stability index) 2020     1       NA
#>  Keywords shared with the year before (stability index) 2021     1       NA
#>  conf_high n    basis count out_of counted
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
```
