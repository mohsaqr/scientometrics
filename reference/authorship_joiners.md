# Measure the newcomers and the freshness of the teams of each year

`authorship_joiners()` measures how far the papers of each year are
written by people new to the data, and by people who had not written
together before: the newcomers among the authorships (Guimera, Uzzi,
Spiro & Amaral, 2005) and the node and link freshness of the teams
(Zeng, Fan, Di, Wang & Havlin, 2021). It answers whether a field renews
its authors and whether its teams are formed anew or repeat.

## Usage

``` r
authorship_joiners(
  data,
  burn_in = 1,
  repeat_links = FALSE,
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

- burn_in:

  How many first years serve as history only, their measures `NA`, a
  whole number, 0 or more. Default 1.

- repeat_links:

  Add `percent_repeat_links`? `TRUE` or `FALSE` (default).

- gender:

  `"female"` or `"male"`: the authorships of that gender and the
  newcomers among them, alone. `"compared"`: the table of all, with a
  further table `gender` with those counts for each gender and year.
  Freshness belongs to a team and is not split. The genders are read
  from the `gender` column that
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

A `scientometrics_result` of kind `"teams"`, a list of data frames.

`get_results(x, "joiners")`, one row per year with a paper: `year`,
`papers`, `authorships`, `newcomers`, `percent_newcomers`,
`multi_authored` (papers with two authors or more), `node_freshness`,
`link_freshness`, `percent_fully_fresh` and, when asked,
`percent_repeat_links`. A year without a paper of two authors has no
freshness (`NA`). With `gender = "female"` or `"male"` the table is
`year`, `authorships`, `newcomers` and `percent_newcomers` for that
gender.

With `gender = "compared"`, `get_results(x, "gender")`, one row per
gender and year: `gender`, `year`, `authorships`, `newcomers` and
`percent_newcomers`. `plot(x)` draws the newcomers and the two freshness
measures by year, `plot(x, type = "gender")` the comparison.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers, has no authors or no years, or no paper has both; when
`burn_in`, `repeat_links`, `gender` or `sep` is not as described; and
when `gender` is asked for and the data has no `gender` column.

## Details

A newcomer is an author with no paper in an earlier year of the data;
the others are incumbents. `percent_newcomers` is the share of the
authorships of the year that are a newcomer's (an author with two papers
in the first year is counted on both).

On a paper with two authors or more, two authors have a prior link when
they share a paper of an earlier year. Node freshness is the share of
the authors of the paper with no prior link to any other author of it,
and link freshness the share of its pairs of authors with no prior link.
For a paper of `n` authors, `k` of them with a prior link and `l` prior
links among its pairs: \$\$\mathrm{node} = 1 - \frac{k}{n}, \qquad
\mathrm{link} = 1 - \frac{l}{n(n - 1)/2}.\$\$ Both run from 0, a team
that has all written together, to 1, a team in which nobody has.
`node_freshness` and `link_freshness` are the means over the papers of
the year with two authors or more, and `percent_fully_fresh` the share
of these papers with node freshness 1. "Earlier" is a strictly earlier
year: papers of the same year are not each other's past, since their
order within the year is not known. This leans towards fresh.

The first year has no past. `burn_in` sets how many first years serve as
history only, their measures `NA`; the years after them still count as
new the authors who published before the data starts. On an export about
one topic, joint papers outside it are not seen either: freshness and
newcomers are overstated, and the level means less than the change over
the years.

`repeat_links = TRUE` adds `percent_repeat_links`, the pairs with a
prior link among all the pairs of the year's papers with two authors or
more. Guimera and colleagues name this fraction; whether they divide by
all the links or by those between incumbents was not checked, which is
why it is not in the table by default.

## References

Guimera, R., Uzzi, B., Spiro, J., & Amaral, L. A. N. (2005). Team
assembly mechanisms determine collaboration network structure and team
performance. *Science, 308*(5722), 697-702.
[doi:10.1126/science.1106340](https://doi.org/10.1126/science.1106340)

Zeng, A., Fan, Y., Di, Z., Wang, Y., & Havlin, S. (2021). Fresh teams
are associated with original and multidisciplinary research. *Nature
Human Behaviour, 5*(10), 1314-1322.
[doi:10.1038/s41562-021-01084-x](https://doi.org/10.1038/s41562-021-01084-x)

## See also

[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
for the four classes of authors,
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
for how long cohorts stay,
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
which tests these measures for a trend, and
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md).

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J;LEE A;PARK S", "PARK S;CHO M", "KIM J;CHO M"),
  PY = c(2020, 2021, 2021, 2022)
)
authorship_joiners(papers)
#> author_joiners: 2020 serves as history only; its measures are NA
#> Newcomers and fresh teams, 2020 to 2022
#>  year papers authorships newcomers percent_newcomers multi_authored
#>  2020      1           2        NA                NA              1
#>  2021      2           5         3                60              2
#>  2022      1           2         0                 0              1
#>  node_freshness link_freshness percent_fully_fresh
#>              NA             NA                  NA
#>          0.6667         0.8333                  50
#>          1.0000         1.0000                 100
authorship_joiners(papers, burn_in = 0, repeat_links = TRUE)
#> Newcomers and fresh teams, 2020 to 2022
#>  year papers authorships newcomers percent_newcomers multi_authored
#>  2020      1           2         2               100              1
#>  2021      2           5         3                60              2
#>  2022      1           2         0                 0              1
#>  node_freshness link_freshness percent_fully_fresh percent_repeat_links
#>          1.0000         1.0000                 100                    0
#>          0.6667         0.8333                  50                   25
#>          1.0000         1.0000                 100                    0
```
