# Test monotonic trends in the prevalence of keywords, authors, sources, countries and institutions

`keyword_trends()` estimates the annual prevalence of each keyword and
tests for a monotonic trend over time. The prevalence of keyword \\(i\\)
in year \\(t\\) is the percentage of papers with the keyword,
\$\$p\_{it} = 100 \\, x\_{it} / N_t,\$\$ where \\(x\_{it}\\) is the
number of papers with the keyword and \\(N_t\\) the number of papers of
the year. Division by \\(N_t\\) separates change in a topic from growth
of the field.

The companion functions apply the same estimator to authors, sources,
countries, institutions and document types. `field_production()` gives
the number of papers per year, without a test;
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
tests the indicators of a whole field.

## Usage

``` r
keyword_trends(
  data,
  n = 20,
  year = "PY",
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  conf_level = 0.95,
  adjust = "none",
  plus = FALSE,
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)

author_trends(
  data,
  n = 20,
  year = "PY",
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  conf_level = 0.95,
  adjust = "none",
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)

source_trends(
  data,
  n = 20,
  year = "PY",
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  conf_level = 0.95,
  adjust = "none",
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)

country_trends(
  data,
  n = 20,
  year = "PY",
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  conf_level = 0.95,
  adjust = "none",
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)

institution_trends(
  data,
  n = 20,
  year = "PY",
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  conf_level = 0.95,
  adjust = "none",
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)

type_trends(
  data,
  n = 20,
  year = "PY",
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  conf_level = 0.95,
  adjust = "none",
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)

field_production(
  data,
  n = 20,
  year = "PY",
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  conf_level = 0.95,
  adjust = "none",
  drop = NULL,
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

- n:

  Number of entries analysed, the most frequent over all years; a
  positive integer, `Inf` or `"all"`. Default 20. For
  `field_production()`, the number of rows printed.

- year:

  Column of publication years. Default `"PY"`, which also finds the
  column `year`.

- column:

  Column analysed in place of the column of the field. The values are
  split at `sep`, and white space, full stops and commas are replaced by
  spaces. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Values excluded from the counts, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95. A
  trend is reported when the p-value is below `1 - conf_level`.

- adjust:

  Adjustment of the p-values for the number of tests; a method of
  [`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such as
  `"BH"`. Default `"none"`. With an adjustment, trends are reported on
  the adjusted p-values.

- plus:

  Whether to analyse Keywords Plus in place of the author keywords;
  keywords only. Default `FALSE`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with two tables. `field_production()` returns
the first only, with one row per year with papers.

`get_results(x, "trends")`, one row per entry and year, from the first
to the last year of the data:

- `year`: publication year;

- `name`: the entry; `"documents"` for `field_production()`;

- `papers`: number of papers with the entry;

- `percent`: prevalence, the percentage of the papers of the year; 0 in
  a year without papers. For `field_production()`, the percentage of all
  papers with a year;

- `rank`: rank by `papers` in the year, among the entries analysed; ties
  share the lowest rank; `NA` without papers;

- `citations_per_paper`: mean citations of the papers; `NA` without
  papers, without a citation column, or when a paper has no count.

`get_results(x, "tests")`, one row per entry, largest slope first:

- `name`, `papers`: the entry and the number of papers;

- `first_year`, `last_year`, `first_percent`, `last_percent`: first and
  last year of the series, and the prevalence in these years;

- `slope`, `slope_low`, `slope_high`: Sen's slope, in percentage points
  per year, and confidence interval;

- `tau`, `p_value`: Kendall's tau and p-value of the Mann-Kendall test;

- `p_adjusted`: adjusted p-value, with `adjust`;

- `trend`: `"rising"`, `"falling"` or `"no trend shown"`;

- `serial_p`: p-value after the correction for autocorrelation; `NA`
  when the series has a year without papers;

- `holds`: whether the trend remains significant after this correction;
  `NA` without a trend or without `serial_p`;

- `odds_ratio`, `or_low`, `or_high`: odds ratio per year and confidence
  interval; `NA` for an entry on every paper or on none.

The table `tests` is absent with fewer than four years with papers.

## Method

The null hypothesis of no monotonic trend is tested with the
Mann-Kendall test, an established test of topic frequencies. The rate of
change is Sen's slope, the median of the slopes between all pairs of
years, in percentage points per year, with a confidence interval. A
quasi-binomial logistic regression of keyword occurrence on year gives
the odds ratio per year, with a confidence interval adjusted for
overdispersion.

## Assumptions

- The Mann-Kendall test assumes serially independent years. Positive
  autocorrelation makes `p_value` too small; `serial_p` is corrected for
  it.

## Interpretation

A slope of 0.5 is an increase in prevalence of half a percentage point
per year. A non-significant test is compatible with a stable, a
non-monotonic or an imprecisely estimated series. Incomplete indexing of
the most recent years biases the number of papers; `span` and `drop`
exclude such years.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the functions return the stored tables without computation;
`n` has no effect. Arguments that change the analysis, such as `span` or
`remove`, raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for the
  field or the years; years that are missing throughout or are not
  integers; no paper in `span`; `remove` in `field_production()`; more
  than 20 million rows in the table `trends`.

- Warning `scientometrics_no_converge`: no convergence of the logistic
  regression of an entry.

- Message: number of papers without a year, which are excluded; number
  of entries excluded by `remove`, and the values not found.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the counts over all years;
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
for the indicators of a whole field.

## Examples

``` r
# Four papers a year: AI rises, MOOC falls, LMS stays near one paper a year.
papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
         "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
         "AI", "AI", "AI", "AI; LMS")
)
field_production(papers)
#> Annual production: 20 papers, 2018 to 2022
#>  year      name papers percent rank citations_per_paper
#>  2018 documents      4      20    1                  NA
#>  2019 documents      4      20    1                  NA
#>  2020 documents      4      20    1                  NA
#>  2021 documents      4      20    1                  NA
#>  2022 documents      4      20    1                  NA
topics <- keyword_trends(papers, n = 3)
topics
#> The 3 most frequent keywords by year, 2018 to 2022
#>  year name papers percent rank citations_per_paper
#>  2018   AI      0       0   NA                  NA
#>  2019   AI      1      25    2                  NA
#>  2020   AI      2      50    1                  NA
#>  2021   AI      3      75    1                  NA
#>  2022   AI      4     100    1                  NA
#>  2018 MOOC      4     100    1                  NA
#>  2019 MOOC      3      75    1                  NA
#>  2020 MOOC      2      50    1                  NA
#>  2021 MOOC      1      25    2                  NA
#>  2022 MOOC      0       0   NA                  NA
#>  2018  LMS      0       0   NA                  NA
#>  2019  LMS      1      25    2                  NA
#>  2020  LMS      1      25    3                  NA
#>  2021  LMS      1      25    2                  NA
#>  2022  LMS      1      25    2                  NA
#> 
#> tests:
#>  name papers first_year last_year first_percent last_percent slope slope_low
#>    AI     10       2018      2022             0          100    25        25
#>   LMS      4       2018      2022             0           25     0         0
#>  MOOC     10       2018      2022           100            0   -25       -25
#>  slope_high     tau p_value          trend serial_p holds odds_ratio  or_low
#>        25.0  1.0000 0.01667         rising  0.02749  TRUE     4.8910 1.79810
#>        12.5  0.6325 0.28884 no trend shown  0.28884    NA     1.3818 0.64206
#>       -25.0 -1.0000 0.01667        falling  0.02749  TRUE     0.2045 0.07516
#>  or_high
#>  13.3041
#>   2.9737
#>   0.5561
#> 
#> Figures: plot(x), plot_lines(x), plot_bands(x), plot_highlight(x), plot_panels(x), plot_bubble(x), plot_index(x), plot_distribution(x), plot_citations(x)
get_results(topics, analysis = "tests")
#>  name papers first_year last_year first_percent last_percent slope slope_low
#>    AI     10       2018      2022             0          100    25        25
#>   LMS      4       2018      2022             0           25     0         0
#>  MOOC     10       2018      2022           100            0   -25       -25
#>  slope_high        tau    p_value          trend   serial_p holds odds_ratio
#>        25.0  1.0000000 0.01666667         rising 0.02748634  TRUE  4.8910204
#>        12.5  0.6324555 0.28884437 no trend shown 0.28884437    NA  1.3817770
#>       -25.0 -1.0000000 0.01666667        falling 0.02748634  TRUE  0.2044563
#>      or_low    or_high
#>  1.79809703 13.3041100
#>  0.64205700  2.9737353
#>  0.07516474  0.5561435
```
