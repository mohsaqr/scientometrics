# Test trends in the author community of a research field

The author community of a research field is the set of authors of its
papers. `authorship_trends()` estimates published indicators of the
size, productivity, concentration, turnover and collaboration of the
authors for each year, and tests each annual series for a monotonic
trend with the Mann-Kendall test. Twelve core indicators are the
default; `detailed = TRUE` adds 21.

The function also describes the `n` most productive authors, and the
cohorts of authors by year of first paper.

## Usage

``` r
authorship_trends(
  data,
  n = 20,
  span = NULL,
  conf_level = 0.95,
  adjust = "none",
  period = 5,
  window = 3,
  share = 0.1,
  buffer = 3,
  min_papers = 1,
  detailed = FALSE,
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
  or a bibliometrix data frame, one row per paper, with authors (`AU`)
  and a year (`PY`). Countries (`AU_CO`, see
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md))
  add the geography, and the column `gender` (see
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md))
  the percentages of women.

- n:

  Number of authors in the table `authors`, the most productive first; a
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

- period:

  Number of years, up to and including each year, for the indicators of
  a period; a positive integer. Default 5.

- window:

  Number of years before and after each year for the flows; a positive
  integer, or `NULL` for all earlier and later years. Default 3.

- share:

  Proportion of the most productive authors in `top_share`, above 0 and
  below 1. Default 0.1.

- buffer:

  Number of last years of the data in which a paper classifies an author
  as still publishing, in the table `cohorts`; a non-negative integer.
  Default 3.

- min_papers:

  Minimum number of papers per year; a positive integer. Years with
  fewer papers are excluded from the series, with a message; their
  papers still count as earlier and later papers of an author. Default
  1.

- detailed:

  Whether to add the detailed indicators: `TRUE` or `FALSE` (default).

- sep:

  Separator between the values of one cell. Default `";"`.

- ...:

  The earlier argument name `top`, a percentage, for `share`, accepted
  with a warning. Other arguments are refused.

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
indicators or sections, and `combined = FALSE` gives one figure per
section.

`get_results(x, "status")`, one row per indicator,
`get_results(x, "years")`, one row per indicator and year, and
`get_results(x, "shares")`, one row per percentage, have the columns
described in
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md).
The table `status` also has the column `set`, `"core"` or `"detailed"`.

`get_results(x, "authors")`, one row per author, in decreasing order of
`papers`, ties by name:

- `author`;

- `papers`, `papers_fractional`: number of papers in the years tested,
  in full and divided by the number of authors;

- `first_year`, `last_year`, `active_years`: first and last year and
  number of years with a paper, in all years of the data;

- `sole`, `first`, `last`, `middle`: number of papers by position of the
  author;

- `share_change_per_year`, `share_change_low`, `share_change_high`:
  Sen's slope in percentage points per year, and confidence interval;

- `tau`, `p_value`, `trend`, `serial_p`, `holds`: as in
  [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md);
  `p_adjusted`, with `adjust`. These columns and the slope are absent
  when fewer than four years have papers with authors.

`get_results(x, "cohorts")`, one row per year of first paper:

- `entered`, `authors`: the year and the number of authors;

- `one_paper_only`, `percent_one_paper_only`: authors with a single
  paper;

- `led_a_paper`, `percent_led_a_paper`: authors with a paper as first or
  sole author;

- `still_publishing`, `percent_still_publishing`: authors with a paper
  in the last `buffer` years of the data; `NA` for cohorts of those
  years.

## Core indicators

- `authors`: number of distinct authors.

- `first_time_authors`: percentage of the authors without a paper in an
  earlier year of the data.

- `papers_per_author`: number of papers divided by the number of
  authors.

- `one_paper_authors`: percentage of authors with one paper in the
  period, the transience index.

- `lotka_exponent`: exponent of Lotka's law in the period, by maximum
  likelihood with a Wald interval.

- `continuants`: percentage of the authors with papers both before and
  after the year, within `window` years.

- `authors_per_paper`: mean number of authors per paper.

- `multi_authored`: percentage of papers with two or more authors.

- `collaborative_coefficient`: \\(1 - \mathrm{mean}(1/n)\\), with
  \\(n\\) the number of authors of a paper.

- `international_collaboration`: percentage of papers with authors in
  two or more countries, among papers with a country.

- `countries_per_paper`: mean number of countries per paper.

- `countries`: number of countries with an author.

The period is the `period` years up to and including the year, because
the distribution of productivity is defined over several years. Papers
are counted in full for each author.

## Detailed indicators

**Size and productivity**

- `authorships`: number of author names on the papers.

- `authorships_per_author`: authorships divided by authors.

**Concentration**, of the papers per author in the period

- `gini`: Gini coefficient.

- `top_share`: percentage of the authorships held by the proportion
  `share` of most productive authors.

- `price_elite`: percentage of the authorships held by the
  \\(\sqrt{A}\\) most productive of \\(A\\) authors; one half under
  Price's law.

**Flows**, as percentages of the authors of the year, by papers in the
`window` years before and after

- `transients`: no paper before or after.

- `recruits`: papers after, none before.

- `terminators`: papers before, none after.

**Freshness**, relative to earlier years of the data

- `incumbents`: percentage of the authorships held by authors with an
  earlier paper.

- `node_freshness`: mean proportion of the authors of a multi-authored
  paper without an earlier joint paper with a co-author of that paper.

- `link_freshness`: mean proportion of author pairs without an earlier
  joint paper.

**Byline**, among multi-authored papers

- `alphabetical`: percentage of papers with authors in alphabetical
  order of family name.

- `intentional_alphabetical`: percentage ordered alphabetically on
  purpose, 100 times the mean of \\((z - 1/n!) / (1 - 1/n!)\\) over
  papers, with \\(n\\) authors and \\(z = 1\\) for alphabetical order,
  otherwise 0. Negative values indicate fewer alphabetical papers than
  expected by chance.

**Network**, of co-authorship in the period

- `collaborators_per_author`: mean number of co-authors.

- `largest_component`: percentage of authors in the largest connected
  component.

- `mean_distance`: mean shortest path between the authors of that
  component.

- `clustering`: global clustering coefficient.

**Geography**

- `multilateral`: percentage of papers with authors in three or more
  countries, among papers with a country.

**Gender**

- `women`: percentage of women among authorships with an assigned
  gender.

- `women_first`, `women_last`: the same among first and last authors of
  multi-authored papers.

## Inference

Each annual series is tested with the Mann-Kendall test, with Sen's
slope as the change per year. `serial_p` is the p-value after the
Hamed-Rao correction for serial dependence. Percentages are also tested
on the underlying counts with the Cochran-Armitage test and a
quasi-binomial logistic regression, which gives the odds ratio per year.
A trend is reported when the p-value is below `1 - conf_level`. P-values
are unadjusted by default.
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
describes the tests and the intervals of the annual values. For
individual authors, the tested series is the percentage of the papers of
each year with the author.

## Interpretation

- Sen's slope is the change per year in the unit of the indicator.

- `papers_per_author` decreases with growing teams, and
  `authorships_per_author` does not; the two are interpreted together.

- An author without an earlier paper in the data may have published
  elsewhere.

- The literature defines no value of these indicators at which a field
  is mature.

## Assumptions

- An author is a name as recorded. Name variants count as different
  authors and increase `first_time_authors`, `transients` and
  `one_paper_authors`;
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  merges variants.

- The periods of successive years overlap (four of five years with
  `period = 5`). The annual values of `one_paper_authors`,
  `lotka_exponent`, the concentration and the network are therefore
  strongly dependent.

- The Mann-Kendall test assumes serially independent years. The
  correction requires a value in every year and is uncertain for short
  series.

- Indicators of a period are `NA` in the first `period - 1` years of the
  data, and indicators relative to earlier years in the first year.

- Flows are `NA` in the first and last `window` years of the data. With
  `window = NULL` only the first and the last year are `NA`, and
  transients and terminators are overestimated in the last years,
  because later papers are not yet observed.

- The Lotka exponent has no maximum-likelihood estimate within its range
  (1 to 200) when nearly all authors have one paper. The estimate is
  then at the bound, without an interval and with a warning.

- `largest_component`, `mean_distance` and `clustering` require the
  igraph package.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; `data` without
  rows, authors or a year; fewer than four years with `min_papers`
  papers.

- Warning `scientometrics_no_converge`: no estimate of the Lotka
  exponent within its range; no convergence of the logistic regression
  of a percentage.

- Warning `scientometrics_renamed`: use of the earlier argument name
  `top`.

- Message: years excluded by `min_papers`; papers without authors; names
  repeated on a paper, counted once.

## See also

[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
and
[`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
for the field and its keywords;
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md),
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md),
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
and
[`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
for one indicator in depth;
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md),
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md).

## Examples

``` r
# Ten papers a year for twelve years by 40 people, one to four authors each.
set.seed(4)
people <- sprintf("Author %02d, A.", 1:40)
papers <- data.frame(
  year = rep(2010:2021, each = 10),
  authors = vapply(seq_len(120), \(i) paste(sample(people, sample(1:4, 1)), collapse = "; "),
                   character(1))
)
status <- authorship_trends(papers, n = 5, period = 3, window = 2)
status
#> Author status, 2010 to 2021: 9 indicators over 12 years; 0 rising, 1 falling, 8 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Size
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Authors                                                                                      26                         25        -0.101 (-0.75 to 0.75)  0.677  no trend shown
#>   First-time authors, percent of the year's authors                      7 of 20 (35.0%), in 2011             0 of 25 (0.0%)           -0.877 (-4.17 to 0)  0.005  falling
#> 
#> Productivity
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Papers per author                                                                          0.38                       0.40  +0.00216 (-0.0158 to 0.0179)  0.677  no trend shown
#> 
#> Concentration
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Authors with one paper in 3 years, percent                            14 of 38 (36.8%), in 2012           15 of 39 (38.5%)              0 (-1.09 to 2.1)  1.000  no trend shown
#>   Lotka exponent of the papers per author in 3 years                                1.98, in 2012                       1.96   -0.00128 (-0.013 to 0.0197)  0.862  no trend shown
#> 
#> Flows
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Continuants (papers before and later), percent of the year's authors   8 of 17 (47.1%), in 2012  10 of 18 (55.6%), in 2019         +1.16 (-5.72 to 6.42)  0.548  no trend shown
#> 
#> Teams
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Authors per paper                                                                          3.20                       3.20            0 (-0.0714 to 0.1)  0.945  no trend shown
#>   Multi-authored papers, percent                                                  8 of 10 (80.0%)          10 of 10 (100.0%)                0 (-2 to 2.86)  0.721  no trend shown
#>   Collaborative coefficient                                                                  0.57                       0.67  +0.00167 (-0.0167 to 0.0167)  1.000  no trend shown
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares"), get_results(x, "authors"), get_results(x, "cohorts").
get_results(status, "authors")
#>         author papers papers_fractional first_year last_year active_years sole
#>  Author 01, A.     14          4.416667       2010      2021            9    0
#>  Author 11, A.     14          5.166667       2010      2021           10    1
#>  Author 26, A.     13          5.500000       2011      2021            9    1
#>  Author 04, A.     11          3.666667       2011      2021            9    0
#>  Author 05, A.     11          3.666667       2010      2019            8    0
#>  first last middle share_change_per_year share_change_low share_change_high
#>      5    3      6              0.000000        -2.500000          1.111111
#>      9    1      3              0.000000        -1.666667          0.000000
#>      5    5      2              0.000000         0.000000          2.500000
#>      4    1      6              0.000000         0.000000          1.250000
#>      6    3      2             -1.339286        -2.500000          0.000000
#>         tau    p_value          trend   serial_p holds
#>  -0.1740777 0.51231857 no trend shown 0.51231857    NA
#>  -0.2064840 0.43811962 no trend shown 0.43811962    NA
#>   0.3052306 0.23260498 no trend shown 0.23260498    NA
#>   0.1872563 0.50449137 no trend shown 0.50449137    NA
#>  -0.5206874 0.03882285        falling 0.03882285  TRUE
get_results(status, "cohorts")
#>  entered authors one_paper_only percent_one_paper_only led_a_paper
#>     2010      26              0                      0          25
#>     2011       7              0                      0           7
#>     2012       5              0                      0           5
#>     2013       1              0                      0           0
#>     2015       1              0                      0           0
#>  percent_led_a_paper still_publishing percent_still_publishing
#>             96.15385               26                      100
#>            100.00000                7                      100
#>            100.00000                4                       80
#>              0.00000                1                      100
#>              0.00000                1                      100
detailed <- authorship_trends(papers, n = 5, period = 3, window = 2, detailed = TRUE)
# Two sections the detailed indicators fill.
added <- get_results(detailed, "status", measure = c("freshness", "network"))
added
#>    section      set                indicator
#>  Freshness detailed               incumbents
#>  Freshness detailed           node_freshness
#>  Freshness detailed           link_freshness
#>    Network detailed collaborators_per_author
#>    Network detailed        largest_component
#>    Network detailed            mean_distance
#>    Network detailed               clustering
#>                                                         label  kind years
#>  Incumbents among the team members, percent of the authors... share    11
#>  Team freshness: members with no earlier paper with anothe...  mean    11
#>  Link freshness: pairs of members with no earlier paper to...  mean    11
#>                           Collaborators per author in 3 years index    10
#>          Authors in the largest component in 3 years, percent index    10
#>  Mean distance between authors of the largest component in... index    10
#>  Clustering coefficient of the co-authorship network of 3 ... index    10
#>  first_year last_year      first        last        slope    slope_low
#>        2011      2021 64.0000000 100.0000000  0.689655172  0.000000000
#>        2011      2021  0.8888889   0.2833333 -0.045855379 -0.079629630
#>        2011      2021  0.9629630   0.5166667 -0.035714286 -0.054012346
#>        2012      2021  4.3157895   4.5128205  0.021892338 -0.134878194
#>        2012      2021 86.8421053  97.4358974  0.089285714 -0.029708853
#>        2012      2021  2.5890152   2.8207681  0.033651026 -0.008914141
#>        2012      2021  0.4137931   0.4004684  0.002705628 -0.006369732
#>    slope_high    intercept         tau     p_value exact serial_ratio
#>   4.232804233 -1292.623688  0.69374594 0.008290541 FALSE    1.0000000
#>  -0.008680556    93.104056 -0.52727273 0.026384480  TRUE    1.0000000
#>  -0.005952381    72.784392 -0.52727273 0.026384480  TRUE    0.3444583
#>   0.120915033   -39.833954  0.08989331 0.787615767 FALSE    1.0000000
#>   1.470588235   -83.109703  0.38646346 0.149113055 FALSE    1.0000000
#>   0.059774487   -65.249389  0.46666667 0.072550154  TRUE    1.0000000
#>   0.010101010    -5.071429  0.15555556 0.600653660  TRUE    1.0000000
#>      serial_p          trend holds                                 source
#>  0.0082905413         rising  TRUE                  Guimera et al. (2005)
#>  0.0292725092        falling  TRUE                     Zeng et al. (2021)
#>  0.0002039685        falling  TRUE                     Zeng et al. (2021)
#>  0.7876157667 no trend shown    NA                          Newman (2001)
#>  0.1491130551 no trend shown    NA   Newman (2001); Guimera et al. (2005)
#>  0.0736382701 no trend shown    NA                          Newman (2001)
#>  0.5915050370 no trend shown    NA Watts & Strogatz (1998); Newman (2001)
```
