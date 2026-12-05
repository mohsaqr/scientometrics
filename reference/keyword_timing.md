# Find the years in which each term of a field is used

`keyword_timing()` gives, for each term of a field (author keywords by
default), how often it appears and the quartiles of the years of the
papers it appears in. It then shows, for each median year, the most
frequent terms whose use is centred on that year. It answers which
topics belong to which period of a field. A second table keeps every
term with the reason it is shown or not.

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- n:

  How many terms to return: a whole number of 1 or more, or `Inf` or
  `"all"` for every one. Default 20. Of the terms that pass `min_freq`,
  `n_per_year` and `median_years`, the `n` with most appearances are
  kept (ties by the name), in the order of the table, by median year;
  the table `terms` marks the others `beyond_n`.

- min_freq:

  The fewest appearances a term is shown with: one whole number, 1 or
  more. Default 2, as bibliometrix (`min.freq`).

- n_per_year:

  How many terms are shown for each median year, those with most
  appearances: one whole number, 1 or more. Default 5, as bibliometrix
  (`n.items`).

- median_years:

  Two years, the first and the last: only the terms whose median year is
  between them (both included) are shown. Default `NULL`: the range of
  the median years of all terms, as bibliometrix (`timespan`). `span` is
  different: it chooses the papers that are read.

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

  Values left out of the entries described: the search terms of the
  study or words too general to say anything. A character vector, or a
  data frame or file whose first column holds them. Only a whole value
  is left out, never part of one; capitals and spacing are overlooked.
  The data is not changed, and a message counts what was left out.
  Default `NULL`: nothing.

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

A `scientometrics_result` with two tables, each read with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `get_results(x, "trend_topics")` (the main table): one row per term
  shown, earliest median year first, then most appearances, then name.
  `term`, `frequency` (appearances), `year_q1`, `year_median`, `year_q3`
  (the quartiles of the years of its appearances, rounded) and `rank`
  (its place by `frequency` among all the terms of its median year).

- `get_results(x, "terms")`: one row per term of the field with a year,
  in the same order and with the same columns, and `status`: `"shown"`,
  `"beyond_n_per_year"`, `"below_min_freq"` or `"outside_median_years"`
  (the first reason that applies, in that order).

`plot(x)` draws each term shown as a line from its first to its third
quartile, with a point at the median as large as its frequency.

Raises `scientometrics_bad_input` for a bad `data`, `min_freq`,
`n_per_year`, `median_years`, `sep` or `column`; when the data has no
year column or no column for the field; when no term has a year; and
when no term is left to show.

## Details

This is the "trend topics" analysis of
[`bibliometrix::fieldByYear()`](https://rdrr.io/pkg/bibliometrix/man/fieldByYear.html)
(Aria & Cuccurullo, 2017), with the selection it makes inside
(`min.freq`, `n.items`, `timespan`) as arguments. A term is counted once
for each time it is written: a paper that gives a keyword twice counts
twice in `frequency` and gives its year twice to the quartiles, as
[`bibliometrix::fieldByYear()`](https://rdrr.io/pkg/bibliometrix/man/fieldByYear.html)
counts (it reads the field with `cocMatrix(binary = FALSE)`). The
quartiles are those of
[`stats::quantile()`](https://rdrr.io/r/stats/quantile.html) (type 7;
Hyndman & Fan, 1996) over those years, rounded to whole years with
[`round()`](https://rdrr.io/r/base/Round.html) as bibliometrix rounds
them, so a median of 2019.5 is 2020 and one of 2020.5 is 2020 (R rounds
a half to the even number).

The selection, in bibliometrix's order: the terms are grouped by their
median year; in each year the `n_per_year` terms with most appearances
are kept (ties by name); of those, the terms with fewer than `min_freq`
appearances are left out, and so are the terms whose median year is
outside `median_years`.

The terms are read as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
reads the field, which is not quite how `fieldByYear()` reads it: here
repeated records (the same `SR`) are counted once and full stops, commas
and runs of white space are made one space, so `SELF-REGULATED LEARNING`
and `SELF-REGULATED LEARNING` are one term. bibliometrix keeps them
apart, cuts a term at its third comma, and stops with an error on a data
frame with repeated `SR`. Papers without a year are left out here, with
a message; bibliometrix counts their terms in the frequency but not in
the years.

The median year says when a term was used most, within the years of the
data: in an export that ends in an incomplete year every median is
pulled a little earlier, and a term used throughout has a median in the
middle.
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
gives the papers of each year for the most frequent terms.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Hyndman, R. J., & Fan, Y. (1996). Sample quantiles in statistical
packages. *The American Statistician*, 50(4), 361-365.
[doi:10.1080/00031305.1996.10473566](https://doi.org/10.1080/00031305.1996.10473566)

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
