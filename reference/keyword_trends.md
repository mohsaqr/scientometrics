# Count papers per year, in all or for the most frequent entries, and test their trends

`keyword_trends()` follows a corpus over the years. `field_production()`
gives the annual production, the papers of each year, as bibliometrix's
[`summary()`](https://rdrr.io/r/base/summary.html) reports it. With a
field, it follows the `n` most frequent entries of that field (as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
ranks them over all years) and gives, for each year, their appearances
and their share of that year's papers, then tests whether each entry's
share rises or falls. It answers "which topics, journals or countries
are gaining ground, and which are fading?".

The share of a year's papers that name an entry is tested over the years
with the Mann-Kendall test (Mann, 1945) and its size is Sen's (1968)
slope, as Marrone (2019) and Curiac, Banias and Micea (2022) test the
yearly frequency of a topic;
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
gives the statistics and their sources. Years that depend on each other
make the test too ready to find a trend; `serial_p` repeats it after
Hamed and Rao's (1998) correction for that dependence, when no year is
missing. The odds ratio a year comes from a logistic regression of the
papers that name the entry on the year, its interval widened by the
scatter of the years around the line (quasi-binomial). A test needs four
years with papers or more. The p-values are not adjusted for the number
of entries unless `adjust` asks for it. The latest years are still
entering the databases (Curiac et al., 2022): leave an incomplete year
out with `span`.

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
  plot = FALSE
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
  plot = FALSE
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
  plot = FALSE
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
  plot = FALSE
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
  plot = FALSE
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
  plot = FALSE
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

- n:

  How many entries to follow over the years, the most frequent over all
  years: a whole number of 1 or more, or `Inf` or `"all"` for every one.
  Default 20, as everywhere in the package. `n` counts entries, and an
  entry takes one row for each year, so the table is `n` times the years
  long: printed, it is shown whole up to 50 rows (or `n`), and a longer
  one to its first 20 rows (or `n`) with the call that shows them all.
  The figures draw the `n` entries. For `field_production()`, which
  follows the papers and no entry, `n` is that number of rows shown.

- year:

  The column of publication years. Default `"PY"`, which also finds the
  tidy `year` column.

- column:

  Another column whose entries are described, in place of the field's
  own, read as a keyword field is read. Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- remove:

  Values left out of the count, for a field (not for `"documents"`): the
  search terms of the study or words too general to say anything. A
  character vector, or a data frame or file whose first column holds
  them. Only a whole value is left out, never part of one; capitals and
  spacing are overlooked. The data is not changed, and a message counts
  what was left out. Default `NULL`: nothing.

- conf_level:

  The level of the intervals of the tests, between 0 and 1; a trend is
  called when its p-value is below `1 - conf_level`. Default 0.95.

- adjust:

  An adjustment of the p-values for the number of entries tested, if
  wanted: a method of
  [`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such as
  `"BH"`. Default `"none"`: no adjustment is made. When one is asked
  for, the table of tests gains `p_adjusted` and the trends are called
  on it.

- plus:

  For keywords only: `TRUE` counts the Keywords Plus of the database in
  place of the authors' keywords. Default `FALSE`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. Its table `get_results(x, "trends")` (also
`as.data.frame(x)`) has, for `"documents"`, one row per year with
papers, and for a field, one row per entry and year, every year from the
first to the last of the data. Its columns: `year`; `name` (the entry,
or `"documents"`); `papers` (the papers of the year, or the entry's
appearances in it); `percent` (for `"documents"`, of all papers with a
year; for an entry, its appearances over the papers of that year, 0 in a
year without papers); `rank` (the entry's place among the followed
entries that year, ties sharing the lowest; `NA` without papers; 1 for
`"documents"`); and `citations_per_paper` (the mean `cited_by_count`
(`TC`) of those papers; `NA` without that column, in a year without
papers, or when one of the papers has no count).

For a field with four years of papers or more, a second table
`get_results(x, "tests")` has one row per entry, the fastest risers
first: `name`, `papers` (the papers that name it), `first_year`,
`last_year`, `first_percent` and `last_percent` (its share of the papers
of these years), `slope` (Sen's slope, in percentage points a year),
`slope_low` and `slope_high` (its interval), `tau` (Kendall's tau),
`p_value` (Mann-Kendall), `p_adjusted` (only with `adjust`), `trend`
(`"rising"`, `"falling"` or `"no trend shown"`), `serial_p` (after Hamed
and Rao's correction; `NA` when a year is missing), `holds` (whether a
trend called is still called after that correction; `NA` when none is
called), and `odds_ratio`, `or_low` and `or_high` (the odds ratio a year
and its interval; `NA` for an entry on no paper or on every paper).

Raises `scientometrics_bad_input` when `data` is not a data frame with
rows; the field's column, `column` or the `year` column is absent; the
year column holds no year; `n`, `sep` or `span` is not valid; `remove`
is given for `"documents"`; `conf_level` is not between 0 and 1;
`adjust` is not a method of
[`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html); or the
table would pass 20 million rows (lower `n` or narrow `span`). A message
counts the papers without a year, which are left out. Warns
`scientometrics_no_converge` when the logistic regression of an entry
does not converge.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Curiac, C.-D., Banias, O., & Micea, M. (2022). Evaluating research
trends from journal paper metadata, considering the research publication
latency. *Mathematics, 10*(2), 233.
[doi:10.3390/math10020233](https://doi.org/10.3390/math10020233)

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1-4), 182-196.
[doi:10.1016/S0022-1694(97)00125-X](https://doi.org/10.1016/S0022-1694%2897%2900125-X)

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245-259. [doi:10.2307/1907187](https://doi.org/10.2307/1907187)

Marrone, M. (2019). Application of entity linking to identify research
fronts and trends. *Scientometrics, 122*(1), 357-379.
[doi:10.1007/s11192-019-03274-x](https://doi.org/10.1007/s11192-019-03274-x)

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall's tau. *Journal of the American Statistical Association,
63*(324), 1379-1389.
[doi:10.1080/01621459.1968.10480934](https://doi.org/10.1080/01621459.1968.10480934)

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the counts over all years;
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
for the trends of a whole field;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).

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
#> Figures: plot(x), figure_lines(x), figure_bands(x), figure_highlight(x), figure_panels(x), figure_bubble(x), figure_index(x), figure_distribution(x), figure_citations(x)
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
