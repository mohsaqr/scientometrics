# Classify the annual turnover of authors

Turnover is the entry and exit of authors in a field.
`authorship_turnover()` classifies the authors of each year as
newcomers, transients, terminators or continuants.

## Usage

``` r
authorship_turnover(
  data,
  window = NULL,
  gender = NULL,
  sep = ";",
  span = NULL,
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
  or a bibliometrix data frame, one row per paper, with authors (`AU`)
  and a year (`PY`).

- window:

  Number of years before and after each year in which earlier and later
  papers are considered; a positive integer. Default `NULL`, all years.

- gender:

  Analysis by gender, from the `gender` column of
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).
  The classes are unchanged by the selection.

  - `NULL` (default): all authors, without gender;

  - `"female"`, `"male"`: women or men only;

  - `"compared"`: all authors, with a second table by gender.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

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

A `scientometrics_result` with one table, or two with
`gender = "compared"`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the four
percentages by year; `plot(x, type = "gender")` draws the comparison by
gender.

`get_results(x, "turnover")`, one row per year with papers:

- `year`, `authors`: year and number of authors;

- `newcomers`, `transients`, `terminators`, `continuants`: number of
  authors in each class;

- `percent_newcomers`, `percent_transients`, `percent_terminators`,
  `percent_continuants`: percentages of the authors of the year.

The classes are `NA` in the years at the ends of the corpus. The
percentages are `NA` in a year without authors of the selected gender.

`get_results(x, "gender")`, one row per gender and year: `gender` and
the same columns.

## Classification

An author counts once in each year with a paper. The class depends on
papers in earlier and later years of the corpus.

- **Newcomer**: no earlier paper, at least one later paper.

- **Transient**: no earlier and no later paper.

- **Terminator**: at least one earlier paper, no later paper.

- **Continuant**: at least one earlier and one later paper.

The four classes sum to the authors of the year. With `window`, earlier
and later papers are those within `window` years before and after. An
author who returns after a longer gap is classified as without earlier
papers.

## Assumptions

- The first and last year of the corpus have no earlier or later papers.
  The classes of these years are `NA`; with `window`, those of the first
  and last `window` years.

- Papers before and after the observation period are unobserved. Without
  `window`, authors with such papers can count as newcomers or
  transients in early years and as terminators or transients in late
  years.

- Results depend on the treatment of gaps, and published studies use
  windows of different length.

- Entry and exit refer to the corpus. In a corpus on one topic, a
  newcomer is new to the topic and a terminator has left the topic.

- Authors are identified by name, without regard to capitals and
  spacing. Name variants increase the number of transients;
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  unifies variants.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors or
  years in the data; no paper with both; no `gender` column with
  `gender`.

- Message: years without classes; number of names repeated on a paper;
  number of papers without authors or without a year.

## See also

[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
for the newcomers among the authorships and the freshness of teams;
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
for how long cohorts stay;
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
which tests the classes for a trend.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A", "PARK S;CHO M"),
  PY = c(2020, 2021, 2022, 2023, 2024)
)
authorship_turnover(papers)
#> authorship_turnover: 2020, 2024: too close to the ends of the data to tell the classes apart; they are NA
#> Turnover of authors, 2020 to 2024
#>  year authors newcomers transients terminators continuants percent_newcomers
#>  2020       2        NA         NA          NA          NA                NA
#>  2021       2         1          0           0           1             50.00
#>  2022       3         1          0           1           1             33.33
#>  2023       1         0          0           1           0              0.00
#>  2024       2        NA         NA          NA          NA                NA
#>  percent_transients percent_terminators percent_continuants
#>                  NA                  NA                  NA
#>                   0                0.00               50.00
#>                   0               33.33               33.33
#>                   0              100.00                0.00
#>                  NA                  NA                  NA
authorship_turnover(papers, window = 1)
#> authorship_turnover: 2020, 2024: too close to the ends of the data to tell the classes apart; they are NA
#> Turnover of authors, 2020 to 2024, window of 1 years
#>  year authors newcomers transients terminators continuants percent_newcomers
#>  2020       2        NA         NA          NA          NA                NA
#>  2021       2         0          1           0           1              0.00
#>  2022       3         1          1           1           0             33.33
#>  2023       1         0          0           1           0              0.00
#>  2024       2        NA         NA          NA          NA                NA
#>  percent_transients percent_terminators percent_continuants
#>                  NA                  NA                  NA
#>               50.00                0.00                  50
#>               33.33               33.33                   0
#>                0.00              100.00                   0
#>                  NA                  NA                  NA
```
