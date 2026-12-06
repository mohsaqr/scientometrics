# Count the women and men of a bibliography, and describe the papers each leads

`gender_descriptives()` describes a bibliography whose authors have a
gender
([`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds it) in plain counts: how many authors are women, men or unassigned,
how many authorships and papers each holds, how the teams are made up,
and what the papers led by a woman or by a man are like: how many
authors they have, how many of the other authors are women, and how
often they are cited. It answers who writes the field and who leads its
papers, before any test.

## Usage

``` r
gender_descriptives(
  data,
  lead = c("first", "last"),
  bootstrap = 1000,
  conf_level = 0.95,
  seed = 1,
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

- lead:

  Which author leads a paper: `"first"` (the default) or `"last"`.

- bootstrap:

  How many resamples for the intervals, a whole number; `0` for none.
  Default 1000.

- conf_level:

  The level of the intervals, between 0 and 1. Default 0.95.

- seed:

  The seed of the resamples, for the same intervals on every run; `NULL`
  for none. The caller's random state is put back.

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

A `scientometrics_result` of kind `"gender_descriptives"`, a list of
data frames. `get_results(x, "counts")` (also `as.data.frame(x)`), one
row per gender (`female`, `male`, `unassigned`): `gender`, `authors` and
`percent_authors` (people), `authorships` and `percent_authorships`,
`papers_led` and `percent_papers_led`, and `sole_papers`.

`get_results(x, "teams")`, one row per kind of team: `team`, `papers`,
`percent`.

`get_results(x, "led")`, one row per gender of the lead: `lead_gender`,
`papers`, `authors_mean` with `authors_mean_low` and
`authors_mean_high`, `authors_median`, `percent_sole`,
`percent_women_others` with `percent_women_others_low` and
`percent_women_others_high`, `citations_median`, `citations_mean` with
`citations_mean_low` and `citations_mean_high` (`NA` without citations
in the data; the intervals are `NA` with `bootstrap = 0`).

`get_results(x, "team_size")`, one row per gender of the lead and size
of team (`1`, `2`, `3`, `4-5`, `6-10`, `11+`): `lead_gender`, `authors`,
`papers`, `percent` (of the papers of that lead gender).

`get_results(x, "productivity")`, one row per gender and count of papers
(`1`, `2`, `3-5`, `6-10`, `11+`): `gender`, `papers`, `authors`,
`percent` (of the authors of that gender).

`plot(x)` draws four figures: the papers led by each gender (the means
with their intervals), the teams, the size of the teams by the gender of
the lead, and the papers per author by gender, a panel for each gender.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers, has no authors or no `gender`, when `lead`, `bootstrap`,
`conf_level`, `seed` or `sep` is not as described.

## Details

**The lead** of a paper is its first author (`lead = "first"`) or its
last (`lead = "last"`); the sole author of a paper is both.

**The teams** are those of the papers: a sole woman, a sole man, all
women, all men, mixed (women and men, every author assigned), or with an
author left unassigned, whose team cannot be told.

**The papers led** by each gender: their number, the mean and median
authors per paper, the share of sole-author papers, the women among the
other authors (their authorships on the papers with two authors or more,
the assigned only), and the median and mean citations, raw, as the data
counts them. The means and the share of women carry a percentile
bootstrap interval (Efron & Tibshirani, 1993): the papers of each lead
gender are resampled `bootstrap` times.

The authors left unassigned are not a random part of the field (see
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)):
every count of women and men is a count among the assigned, and the
unassigned are counted beside them.

## References

Efron, B., & Tibshirani, R. J. (1993). *An introduction to the
bootstrap*. Chapman & Hall.
[doi:10.1201/9780429246593](https://doi.org/10.1201/9780429246593)

Lariviere, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R.
(2013). Bibliometrics: Global gender disparities in science. *Nature,
504*(7479), 211-213.
[doi:10.1038/504211a](https://doi.org/10.1038/504211a)

## See also

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
to add the genders,
[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
for the share of women by place on the byline and by year,
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
for a test of whether women write with women.

## Examples

``` r
papers <- data.frame(
  AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; Eva Lind", "Anna Berg"),
  PY = c(2020, 2021, 2022, 2022), TC = c(4, 10, 2, 0)
)
settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg", "Eva Lind"),
                      gender = c("female", "male", "female", "female"))
with_gender <- gender_infer(papers, method = NULL, known = settled)
#> gender_infer: 4 of 4 authors assigned (100.0%), 7 of 7 authorships (100.0%); threshold 0.95; not assigned: none
#> gender_infer: `gender` has one entry per author, in the order of the authors
described <- gender_descriptives(with_gender, bootstrap = 200)
#> gender_descriptives: 4 authors (3 women, 1 men, 0 unassigned); 4 papers, led by their first author
described
#> Women and men: 4 authors, 4 papers led by their first author
#>      gender authors percent_authors authorships percent_authorships papers_led
#>      female       3              75           5               71.43          3
#>        male       1              25           2               28.57          1
#>  unassigned       0               0           0                0.00          0
#>  percent_papers_led sole_papers
#>                  75           1
#>                  25           1
#>                   0           0
#> 
#> teams:
#>                       team papers percent
#>                 sole woman      1      25
#>                   sole man      1      25
#>           sole, unassigned      0       0
#>                  all women      1      25
#>                    all men      0       0
#>                      mixed      1      25
#>  with an author unassigned      0       0
#> 
#> led:
#>  lead_gender papers authors_mean authors_mean_low authors_mean_high
#>       female      3            2                1                 3
#>         male      1            1               NA                NA
#>  authors_median percent_sole percent_women_others percent_women_others_low
#>               2        33.33                66.67                        0
#>               1       100.00                   NA                       NA
#>  percent_women_others_high citations_median citations_mean citations_mean_low
#>                        100                2              2                  0
#>                         NA               10             10                 NA
#>  citations_mean_high
#>                    4
#>                   NA
#> 
#> team_size:
#>  lead_gender authors papers percent
#>       female       1      1   33.33
#>       female       2      1   33.33
#>       female       3      1   33.33
#>       female     4-5      0    0.00
#>       female    6-10      0    0.00
#>       female     11+      0    0.00
#>         male       1      1  100.00
#>         male       2      0    0.00
#>         male       3      0    0.00
#>         male     4-5      0    0.00
#>         male    6-10      0    0.00
#>         male     11+      0    0.00
#> 
#> productivity:
#>  gender papers authors percent
#>  female      1       1   33.33
#>  female      2       2   66.67
#>  female    3-5       0    0.00
#>  female   6-10       0    0.00
#>  female    11+       0    0.00
#>    male      1       0    0.00
#>    male      2       1  100.00
#>    male    3-5       0    0.00
#>    male   6-10       0    0.00
#>    male    11+       0    0.00
get_results(described, "led")
#>  lead_gender papers authors_mean authors_mean_low authors_mean_high
#>       female      3            2                1                 3
#>         male      1            1               NA                NA
#>  authors_median percent_sole percent_women_others percent_women_others_low
#>               2     33.33333             66.66667                        0
#>               1    100.00000                   NA                       NA
#>  percent_women_others_high citations_median citations_mean citations_mean_low
#>                        100                2              2                  0
#>                         NA               10             10                 NA
#>  citations_mean_high
#>                    4
#>                   NA
get_results(described, "teams")
#>                       team papers percent
#>                 sole woman      1      25
#>                   sole man      1      25
#>           sole, unassigned      0       0
#>                  all women      1      25
#>                    all men      0       0
#>                      mixed      1      25
#>  with an author unassigned      0       0
```
