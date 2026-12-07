# Summarise the period of use of keywords and other entries

The period of use of a keyword is summarised by the quartiles of the
publication years of its papers. `keyword_timing()` estimates the
quartiles for each keyword and selects the most frequent keywords of
each median year, the "trend topics" of
[`bibliometrix::fieldByYear()`](https://rdrr.io/pkg/bibliometrix/man/fieldByYear.html).
`author_timing()`, `source_timing()`, `country_timing()`,
`institution_timing()` and `type_timing()` do the same for authors,
sources, countries, institutions and document types.

## Usage

``` r
keyword_timing(
  data,
  n = 20,
  min_freq = 2,
  n_per_year = 5,
  median_years = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  plus = FALSE,
  drop = NULL,
  plot = FALSE
)

author_timing(
  data,
  n = 20,
  min_freq = 2,
  n_per_year = 5,
  median_years = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE
)

source_timing(
  data,
  n = 20,
  min_freq = 2,
  n_per_year = 5,
  median_years = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE
)

country_timing(
  data,
  n = 20,
  min_freq = 2,
  n_per_year = 5,
  median_years = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE
)

institution_timing(
  data,
  n = 20,
  min_freq = 2,
  n_per_year = 5,
  median_years = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE
)

type_timing(
  data,
  n = 20,
  min_freq = 2,
  n_per_year = 5,
  median_years = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE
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

  Number of keywords returned; a positive integer, `Inf` or `"all"`.
  Default 20.

- min_freq:

  Minimum number of appearances; a positive integer. Default 2, as
  `min.freq` in bibliometrix.

- n_per_year:

  Maximum number of keywords per median year; a positive integer.
  Default 5, as `n.items` in bibliometrix.

- median_years:

  First and last median year of the keywords returned, both included,
  such as `c(2015, 2025)`. Default `NULL`, all median years. `span`
  selects papers instead.

- column:

  Column analysed in place of the column of the field. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Entries excluded from the analysis, such as the search terms of the
  corpus; a character vector, or a data frame or file with the entries
  in the first column. Whole entries are matched, without regard to
  capitals and spacing. Default `NULL`.

- plus:

  Whether to analyse Keywords Plus in place of the author keywords;
  keywords only. Default `FALSE`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws each
keyword as a line from the first to the third quartile, with a point at
the median, sized by frequency.

`get_results(x, "trend_topics")`, one row per keyword selected, ordered
by median year, then by decreasing frequency:

- `term`: the keyword or other entry;

- `frequency`: number of appearances;

- `year_q1`, `year_median`, `year_q3`: rounded quartiles of the
  publication years;

- `rank`: rank by frequency among all keywords of the same median year.

`get_results(x, "terms")`, one row per keyword with a publication year,
has the same columns and `status`: `"shown"`, or the first criterion not
met, `"beyond_n_per_year"`, `"below_min_freq"`, `"outside_median_years"`
or `"beyond_n"`.

## Method

The quartiles are sample quantiles of type 7, rounded to whole years
with [`round()`](https://rdrr.io/r/base/Round.html), which rounds a half
to the even number. A keyword written twice on a paper counts twice in
`frequency` and in the quartiles.

Keywords are selected in four steps:

- the `n_per_year` most frequent keywords of each median year, ties by
  name;

- of these, the keywords with at least `min_freq` appearances;

- of these, the keywords with a median year within `median_years`;

- of these, the `n` most frequent.

## Interpretation

About half of the appearances of a keyword fall between the first and
the third quartile. A keyword used throughout the span has a median year
near the middle of the publication years. The median depends on the
years of the corpus and on an incomplete last year.
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
tests the trend of each keyword.

## Assumptions

- Entries are read as in
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).
  For keywords, repeated records (the same `SR`) count once, and full
  stops and commas are read as spaces.
  [`bibliometrix::fieldByYear()`](https://rdrr.io/pkg/bibliometrix/man/fieldByYear.html)
  keeps such variants apart, and the frequencies can differ.

- Papers without a year are excluded, with a message.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; `data` without
  rows, a year or the column of the field; no entry with a year; no
  entry selected.

- Message: numbers of entries selected and excluded by each criterion;
  appearances on papers without a year; entries excluded by `remove`.

## See also

[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
for the papers of each year by term;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for how the terms are read and counted.

## Examples

``` r
# MOOC appears in 2015, 2016 and 2017: quartiles 2015.5, 2016 and 2016.5,
# rounded to 2016. CHATBOT appears in 2017, 2021, 2022 and 2023.
papers <- data.frame(
  keywords = c("MOOC; DASHBOARD", "MOOC", "MOOC; CHATBOT", "CHATBOT; DASHBOARD",
               "CHATBOT", "CHATBOT"),
  year = c(2015, 2016, 2017, 2021, 2022, 2023)
)
topics <- keyword_timing(papers)
#> trend_topics: 3 of 3 terms shown; left out: 0 beyond n_per_year = 5 in their median year, 0 below min_freq = 2, 0 outside median_years 2016 to 2022, 0 beyond n = 20
get_results(topics, "trend_topics")
#>       term frequency year_q1 year_median year_q3 rank
#>       MOOC         3    2016        2016    2016    1
#>  DASHBOARD         2    2016        2018    2020    1
#>    CHATBOT         4    2020        2022    2022    1
frequent <- keyword_timing(papers, min_freq = 3)
#> trend_topics: 2 of 3 terms shown; left out: 0 beyond n_per_year = 5 in their median year, 1 below min_freq = 3, 0 outside median_years 2016 to 2022, 0 beyond n = 20
get_results(frequent, "terms")
#>       term frequency year_q1 year_median year_q3 rank         status
#>       MOOC         3    2016        2016    2016    1          shown
#>  DASHBOARD         2    2016        2018    2020    1 below_min_freq
#>    CHATBOT         4    2020        2022    2022    1          shown
plot(topics)
```
