# Count the women among the authorships, by place on the byline and by year

`gender_authorship()` gives the share of women among the authorships of
a bibliography whose authors have a gender
([`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds it): over all, among first, last, middle and sole authors, and by
year. The authorships left unassigned are counted beside every share. It
answers how many of a field's authors are women, and whether women lead
its papers as often as they write them.

## Usage

``` r
gender_authorship(
  data,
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
  and the `gender` column that
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  adds. With a year (`PY`), the shares are also given by year.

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

A `scientometrics_result` of kind `"gender"`, a list of data frames.

`get_results(x, "positions")`, one row per place on the byline (`all`,
`first`, `last`, `middle`, `sole`): `position`, `authorships`,
`assigned`, `percent_assigned`, `women`, `men`, `percent_women` (`NA`
when none is assigned) and `percent_women_fractional` (for `all` only).

`get_results(x, "years")`, one row per year: `year` and the same counts
as the positions, over all the authorships of the year (no fractional
share). The table is absent when the data has no year.

`get_results(x, "authors")`, one row per author, most papers first:
`author`, `papers` and `gender` (`"female"`, `"male"` or
`"unassigned"`). `plot(x)` draws the share of women by place.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers, has no authors or no `gender`, when no paper has an author, and
when `sep` is not as described or occurs inside a gender label.

## Details

An authorship is a name on a byline: an author of three papers counts
three times. `percent_women` is the women among the assigned
authorships, and `percent_assigned` the assigned among all. First, last
and middle authors are read on papers with two authors or more, sole
authors apart. `percent_women_fractional`, for all authorships, gives
each paper the same weight: each assigned authorship counts `1/m` on a
paper with `m` assigned authors, so it is the mean over the papers with
an assigned author of the share of women among them (Lariviere et al.,
2013).

The authors left unassigned are not a random part of the field, so the
share of women is a share among the assigned: read it with
`percent_assigned` beside it. See
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
for what a gender read from a name is and is not.

## References

Lariviere, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R.
(2013). Bibliometrics: Global gender disparities in science. *Nature,
504*(7479), 211-213.
[doi:10.1038/504211a](https://doi.org/10.1038/504211a)

## See also

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
to add the genders,
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md),
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
whose detailed indicators follow the share of women year by year, and
the `gender` argument of
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md),
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md),
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
and
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md).

## Examples

``` r
papers <- data.frame(
  AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; J. Doe"),
  PY = c(2020, 2021, 2022)
)
settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg"),
                      gender = c("female", "male", "female"))
with_gender <- gender_infer(papers, method = NULL, known = settled)
#> gender_infer: 3 of 4 authors assigned (75.0%), 5 of 6 authorships (83.3%); threshold 0.95; not assigned: 1 initials only
#> gender_infer: `gender` has one entry per author, in the order of the authors
women <- gender_authorship(with_gender)
women
#> Women among authorships: 60.0% of the 83.3% assigned a gender by name
#>  position authorships assigned percent_assigned women men percent_women
#>       all           6        5            83.33     3   2            60
#>     first           2        2           100.00     2   0           100
#>      last           2        1            50.00     0   1             0
#>    middle           1        1           100.00     1   0           100
#>      sole           1        1           100.00     0   1             0
#>  percent_women_fractional
#>                        50
#>                        NA
#>                        NA
#>                        NA
#>                        NA
#> 
#> years:
#>  year authorships assigned percent_assigned women men percent_women
#>  2020           2        2           100.00     1   1            50
#>  2021           1        1           100.00     0   1             0
#>  2022           3        2            66.67     2   0           100
#> 
#> authors:
#>       author papers     gender
#>   John Smith      2       male
#>  Maria Silva      2     female
#>    Anna Berg      1     female
#>       J. Doe      1 unassigned
get_results(women, "years")
#>  year authorships assigned percent_assigned women men percent_women
#>  2020           2        2        100.00000     1   1            50
#>  2021           1        1        100.00000     0   1             0
#>  2022           3        2         66.66667     2   0           100
get_results(women, "authors")
#>       author papers     gender
#>   John Smith      2       male
#>  Maria Silva      2     female
#>    Anna Berg      1     female
#>       J. Doe      1 unassigned
```
