# Sort the authors of each year into newcomers, transients, terminators and continuants

`authorship_turnover()` puts the authors of each year in the four
classes of Price and Gursey (1975): `newcomers`, who publish for the
first time that year and publish again later; `transients`, who publish
that year and in no other; `terminators`, who published before and
publish for the last time that year; and `continuants`, who published
before and publish again later. It answers how much of a field's
authorship is passing through and how much stays.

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

  The number of years before and after a year that count as "earlier"
  and "later", a whole number. Default `NULL`: all of them.

- gender:

  `"female"` or `"male"`: the authors of that gender alone, each still
  classed among all the authors. `"compared"`: the table of all, with a
  further table `gender` with the same columns for each gender and year.
  The genders are read from the `gender` column that
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  adds. Default `NULL`: gender is not looked at.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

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

A `scientometrics_result` of kind `"turnover"`, a list of data frames.

`get_results(x, "turnover")`, one row per year with a paper: `year`,
`authors`, `newcomers`, `transients`, `terminators`, `continuants`, and
`percent_newcomers`, `percent_transients`, `percent_terminators` and
`percent_continuants` of the authors of the year. The classes are `NA`
in the years that cannot be classed.

With `gender = "compared"`, `get_results(x, "gender")`, the same columns
for each gender and year, under a first column `gender`. `plot(x)` draws
the four shares by year, `plot(x, type = "gender")` the comparison.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers, has no authors or no years, or no paper has both; when `window`,
`gender` or `sep` is not as described; and when `gender` is asked for
and the data has no `gender` column.

## Details

An author is counted once in each year with a paper, and is classed by
whether the data holds a paper of the author in an earlier year and in a
later year. With `window`, "earlier" is within the `window` years before
and "later" within the `window` years after, so an author who returns
after a longer gap is a newcomer again. The classes of the four sum to
the authors of the year.

The first year cannot tell a newcomer from a continuant, nor the last a
terminator from a continuant, so the classes of those two years are `NA`
(with `window`, of the first and the last `window` years), and a message
names them; the years next to them lean the same way, less each year.
`window` is the less settled part: later studies use windows of
different lengths, and Price and Gursey show that the shares move with
the rule for gaps.

The classes describe presence in the data. On an export about one topic,
a newcomer is new to the topic, not to science, and a terminator has
left the topic. An author is a name as it is written: merge spellings
first
([`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)).

## References

Price, D. J. de S., & Gursey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciencia da
Informacao, 4*(1), 27-40.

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
#> author_turnover: 2020, 2024: too close to the ends of the data to tell the classes apart; they are NA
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
#> author_turnover: 2020, 2024: too close to the ends of the data to tell the classes apart; they are NA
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
