# Follow cohorts of authors from their first paper until they stop publishing

`authorship_survival()` groups the authors by the year of their first
paper and follows each cohort: how many publish once and never again,
how many ever lead a paper, how many have stopped, and the share still
publishing after each number of years. It answers how long the authors
of a field stay in it, and whether later cohorts stay as long as earlier
ones.

## Usage

``` r
authorship_survival(
  data,
  buffer = 3,
  burn_in = 0,
  transients = TRUE,
  conf_level = 0.95,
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

- buffer:

  The number of last years of the data in which a last paper is not
  taken as an exit, a whole number, 0 or more. Default 3.

- burn_in:

  How many first years have their cohorts left out, a whole number, 0 or
  more. Default 0: none.

- transients:

  Follow the authors with one paper too? `TRUE` (default) or `FALSE`.

- conf_level:

  The confidence level of the limits, between 0 and 1. Default 0.95.

- gender:

  `"female"` or `"male"`: the cohorts of the women or of the men alone.
  `"compared"`: the cohorts of all, with further tables `gender` and
  `gender_survival` that set women, men and the authors left unassigned
  side by side. The genders are read from the `gender` column that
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

A `scientometrics_result` of kind `"cohorts"`, a list of data frames.

`get_results(x, "cohorts")`, one row per cohort: `cohort` (the year of
the first paper), `authors`, `percent_transients`, `percent_lead`,
`followed`, `exited`, `active`, `percent_exited` (of `followed`; `NA`
for a cohort too recent for an exit to be seen), `median_years`,
`median_lower` and `median_upper`.

`get_results(x, "survival")`, one row per cohort and year since the
first paper, for the years in which an exit can be seen: `cohort`,
`years`, `at_risk`, `exits`, `survival`, `lower` and `upper`. The table
is absent when no cohort is old enough for an exit to be seen.

With `gender = "compared"`, `get_results(x, "gender")`, one row per
gender, all its cohorts together (`gender`, `authors`,
`percent_transients`, `percent_lead`, `followed`, `exited`, `active`,
`median_years`, `median_lower`, `median_upper`), and
`get_results(x, "gender_survival")`, the share still publishing by
gender and years since the first paper. `plot(x)` draws the survival of
each cohort, `plot(x, type = "gender")` the comparison.

A message gives the buffer and the authors still active. Raises
`scientometrics_bad_input` when `data` is not a data frame of papers,
has no authors or no years, or no paper has both; when `buffer`,
`burn_in`, `transients`, `conf_level`, `gender` or `sep` is not as
described; when `burn_in` leaves no cohort; and when no author has the
gender asked for.

## Details

An author enters in the year of the first paper and leaves the year
after the last one (Kwiek & Szymula, 2024), so an author with papers in
one year only stays one year. An author whose last paper falls in the
last `buffer` years of the data is not counted as having left: a pause
cannot yet be told from an exit. Those authors are followed to the end
of the data and counted as `active` (censored). Three years is the usual
buffer (Milojevic, Radicchi & Walsh, 2018); it is a choice, and the
result should be checked under another.

The share still publishing is the product-limit (Kaplan-Meier) estimate,
\$\$S(t) = \prod\_{j \le t} \left(1 - \frac{d_j}{r_j}\right),\$\$ with
`d_j` the authors of the cohort who leave after `j` years and `r_j`
those still followed then, and Greenwood's confidence limits on the log
scale. It is given for the years in which an exit can be seen, which for
a recent cohort is few or none. `median_years` is the first year at
which the estimate reaches one half, `NA` when it does not; it is not
extrapolated. `median_lower` and `median_upper` are the same years read
on the lower and the upper limit.

A transient is an author with one paper. `transients = FALSE` follows
only the authors with two papers or more, as Milojevic and colleagues
also report. `percent_lead` is the share of the cohort who are the first
or the only author of at least one paper.

The first cohorts hold authors who published before the data starts;
`burn_in` leaves out the cohorts of that many first years. No source
gives a length for it. On an export about one topic all of this is about
the topic: entering it, staying in it, leaving it. It does not measure
careers.

## References

Kwiek, M., & Szymula, L. (2024). Quantifying attrition in science: A
cohort-based, longitudinal study of scientists in 38 OECD countries.
*Higher Education, 89*(6), 1465-1493.
[doi:10.1007/s10734-024-01284-0](https://doi.org/10.1007/s10734-024-01284-0)

Milojevic, S., Radicchi, F., & Walsh, J. P. (2018). Changing
demographics of scientific careers: The rise of the temporary workforce.
*Proceedings of the National Academy of Sciences, 115*(50), 12616-12623.
[doi:10.1073/pnas.1800478115](https://doi.org/10.1073/pnas.1800478115)

## See also

[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
and
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
for the authors of each year;
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
whose cohort table this verb gives in full.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A", "KIM J"),
  PY = c(2015, 2016, 2018, 2019, 2024)
)
stay <- authorship_survival(papers)
#> author_survival: a last paper in 2022 or later is not an exit (buffer = 3); 1 of 4 authors are still active
stay
#> Cohorts of authors, 2015 to 2018: 4 authors followed
#>  cohort authors percent_transients percent_lead followed exited active
#>    2015       2                  0          100        2      1      1
#>    2016       1                100            0        1      1      0
#>    2018       1                100            0        1      1      0
#>  percent_exited median_years median_lower median_upper
#>              50            5            5           NA
#>             100            1           NA           NA
#>             100            1           NA           NA
#> 
#> survival:
#>  cohort years at_risk exits survival lower upper
#>    2015     1       2     0      1.0 1.000     1
#>    2015     2       2     0      1.0 1.000     1
#>    2015     3       2     0      1.0 1.000     1
#>    2015     4       2     0      1.0 1.000     1
#>    2015     5       2     1      0.5 0.125     1
#>    2015     6       1     0      0.5 0.125     1
#>    2015     7       1     0      0.5 0.125     1
#>    2016     1       1     1      0.0    NA    NA
#>    2016     2       0     0      0.0    NA    NA
#>    2016     3       0     0      0.0    NA    NA
#>    2016     4       0     0      0.0    NA    NA
#>    2016     5       0     0      0.0    NA    NA
#>    2016     6       0     0      0.0    NA    NA
#>    2018     1       1     1      0.0    NA    NA
#>    2018     2       0     0      0.0    NA    NA
#>    2018     3       0     0      0.0    NA    NA
#>    2018     4       0     0      0.0    NA    NA
get_results(stay, "survival")
#>  cohort years at_risk exits survival     lower upper
#>    2015     1       2     0      1.0 1.0000000     1
#>    2015     2       2     0      1.0 1.0000000     1
#>    2015     3       2     0      1.0 1.0000000     1
#>    2015     4       2     0      1.0 1.0000000     1
#>    2015     5       2     1      0.5 0.1250488     1
#>    2015     6       1     0      0.5 0.1250488     1
#>    2015     7       1     0      0.5 0.1250488     1
#>    2016     1       1     1      0.0        NA    NA
#>    2016     2       0     0      0.0        NA    NA
#>    2016     3       0     0      0.0        NA    NA
#>    2016     4       0     0      0.0        NA    NA
#>    2016     5       0     0      0.0        NA    NA
#>    2016     6       0     0      0.0        NA    NA
#>    2018     1       1     1      0.0        NA    NA
#>    2018     2       0     0      0.0        NA    NA
#>    2018     3       0     0      0.0        NA    NA
#>    2018     4       0     0      0.0        NA    NA
authorship_survival(papers, buffer = 1, transients = FALSE)
#> author_survival: a last paper in 2024 or later is not an exit (buffer = 1); 1 of 2 authors are still active
#> Cohorts of authors, 2015 to 2018: 2 authors followed
#>  cohort authors percent_transients percent_lead followed exited active
#>    2015       2                  0          100        2      1      1
#>    2016       1                100            0        0      0      0
#>    2018       1                100            0        0      0      0
#>  percent_exited median_years median_lower median_upper
#>              50            5            5           NA
#>              NA           NA           NA           NA
#>              NA           NA           NA           NA
#> 
#> survival:
#>  cohort years at_risk exits survival lower upper
#>    2015     1       2     0      1.0 1.000     1
#>    2015     2       2     0      1.0 1.000     1
#>    2015     3       2     0      1.0 1.000     1
#>    2015     4       2     0      1.0 1.000     1
#>    2015     5       2     1      0.5 0.125     1
#>    2015     6       1     0      0.5 0.125     1
#>    2015     7       1     0      0.5 0.125     1
#>    2015     8       1     0      0.5 0.125     1
#>    2015     9       1     0      0.5 0.125     1
```
