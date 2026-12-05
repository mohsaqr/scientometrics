# Compare the citations of team papers with those of solo papers, year by year

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

`team_impact()` counts, year by year, the papers written by teams (two
authors or more) and gives how many times more a team paper is cited
than a solo paper of the same year: the team share and the relative team
impact (RTI) of Wuchty, Jones and Uzzi (2007), with a bootstrap interval
for the RTI. It answers whether teams write a growing part of a field
and whether their papers are cited more.

## Usage

``` r
team_impact(
  data,
  by = c("year", "journal"),
  sep = ";",
  span = NULL,
  min_solo = 1,
  bootstrap = 1000,
  level = 0.95,
  seed = NULL,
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
  or a bibliometrix data frame, one row per paper, with authors (`AU`),
  a year (`PY`) and a citation count (`TC`), and with `by = "journal"` a
  journal (`SO`).

- by:

  `"year"` (default): one row per year. `"journal"`: one row per journal
  and year; papers without a journal are left out, and said. Journals
  whose names differ only by capitals are one journal.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- min_solo:

  The fewest solo papers a cell needs for an `rti`, a whole number.
  Default 1: every cell with a solo paper. A larger value leaves the RTI
  of a cell resting on few solo papers `NA`, with the reason in
  `rti_note`.

- bootstrap:

  How many resamples for the interval of `rti`, a whole number from 0 to
  `.Machine$integer.max`. Default 1000; 0 gives no interval.

- level:

  The nominal coverage of the interval, between 0 and 1. Default 0.95.

- seed:

  `NULL` (default): the resamples come from the caller's random stream,
  like any other random draw in R. A number within R's integer range:
  the resamples start from `set.seed(seed)` and the caller's random
  state is put back after.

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

A `scientometrics_result` of kind `"team_impact"`, a list of one data
frame, `get_results(x, "teams")`: one row per year (with
`by = "journal"`, per journal and year), sorted by year (and journal),
with the columns

- `year`:

  The publication year.

- `journal`:

  The journal (only with `by = "journal"`).

- `papers`:

  Papers with authors, a year and a citation count.

- `team_papers`:

  Papers with two authors or more.

- `solo_papers`:

  Papers with one author.

- `percent_teams`:

  `100 * team_papers / papers`.

- `mean_team_size`:

  Mean authors per paper, solo papers included (as Wuchty et al.).

- `mean_citations_team`, `mean_citations_solo`:

  Mean citations of the team and of the solo papers; `NA` for a group
  with no paper.

- `rti`:

  `mean_citations_team / mean_citations_solo`, or `NA` (see `rti_note`).

- `rti_low`, `rti_high`:

  The bootstrap percentile interval of `rti` at `level`; `NA` when `rti`
  is `NA`, when `bootstrap = 0`, when the team or the solo group has a
  single paper, or when no resample has a ratio.

- `rti_resamples`:

  The resamples the interval rests on: those with a ratio, an infinite
  one included. `NA` when no interval is drawn.

- `rti_infinite`:

  How many of those ratios are infinite. `NA` when no interval is drawn.

- `rti_note`:

  Why `rti` is `NA`: `"no team paper"`, `"no solo paper"`,
  `"fewer than <min_solo> solo papers"` or `"solo papers never cited"`;
  `NA` when there is an `rti`.

`plot(x)` draws the percent of team papers and the RTI with its
interval, by year (for `by = "year"` only).

Raises `scientometrics_bad_input` when `by`, `sep`, `span`, `min_solo`,
`bootstrap`, `level` or `seed` is not as described; when the data has no
authors, years or citation counts (or no journal with `by = "journal"`);
when a citation count is negative or infinite; when a year is infinite
or fractional; and when no paper has authors, a year and a citation
count.

## Details

A team paper has two authors or more, a solo paper one (Wuchty et al.,
2007). The RTI of a cell (a year, or a journal in a year) is the mean
citations of its team papers over the mean citations of its solo papers:
\$\$RTI = \bar{c}\_{team} / \bar{c}\_{solo}.\$\$ Comparing within a year
keeps the time to be cited about the same (the counts run to the date of
the export; papers of one year still differ by up to a year in age).
Wuchty et al. define the RTI for a field and a period. With
`by = "year"` all the journals of a year make one pooled ratio, whereas
Wuchty et al. average the ratios of their subfields; pooling and
averaging differ. With `by = "journal"` the comparison is within each
journal and year, the journal standing in for the field, which it only
approximates (a venue, not a discipline). Lariviere et al. (2015) follow
the citations of papers by the size of their teams since 1900, and Wu,
Wang and Evans (2019) compare large and small teams by how their papers
develop or disrupt the work they cite.

The papers counted are those with authors, a year and a citation count
(and a journal, with `by = "journal"`): `papers`, `percent_teams` and
`mean_team_size` are over these complete cases, so a paper with authors
but no citation count is not in the team share either. A message counts
the papers left out.

A cell has no `rti`, and `rti_note` says why, when it has no team paper,
no solo paper, fewer than `min_solo` solo papers, or solo papers that
are never cited (a ratio over zero). The RTI of a cell with a handful of
solo papers swings widely; `solo_papers` and the interval show how much
it rests on.

**The interval** is a percentile bootstrap (Efron & Tibshirani, 1993).
In each of `bootstrap` resamples the team papers and the solo papers of
the cell are drawn again with replacement, each group keeping its size
(a two-sample bootstrap; Davison & Hinkley, 1997), and the RTI is
recomputed; `rti_low` and `rti_high` are the `(1 - level) / 2` and
`(1 + level) / 2` quantiles of these RTIs (type 7 of
[`stats::quantile()`](https://rdrr.io/r/stats/quantile.html)). It treats
papers as independent. A resample whose solo papers are all uncited has
an infinite RTI and is kept; a resample whose team and solo papers are
all uncited has no RTI and is left out, so the quantiles are those of
the resamples with a ratio, and `rti_resamples` says how many there are.
When that is none, the interval is `NA` even though `rti` exists.
`rti_infinite` counts the infinite ratios among them. An end is `Inf`
when the quantile reaches an infinite resample, directly or by
interpolating between a finite and an infinite one
(`quantile(c(1, Inf), 0.01)` is `Inf`).

A cell with one team paper or one solo paper gets no interval: that
group would be resampled to itself, its uncertainty counted as none, and
the interval would rest on the other group alone. `level` is the nominal
coverage; the actual coverage depends on the distributions of the counts
and the sizes of the groups, and with few solo papers it can be below
`level`. The resamples are drawn in the order of the rows of the result,
from the citation counts sorted within each group, so the order of the
papers in `data` does not change the interval for a given `seed`. Means
and ratios are computed with each sample scaled by its own largest
count, so that counts near the largest number R holds do not overflow
and very small counts are not lost.

Self-citations cannot be told apart in a count, so they are not removed.
Wuchty et al. report that removing them can reduce the RTI in some
fields.

## References

Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
application*. Cambridge University Press.
[doi:10.1017/CBO9780511802843](https://doi.org/10.1017/CBO9780511802843)

Efron, B., & Tibshirani, R. J. (1993). *An introduction to the
bootstrap*. Chapman & Hall.
[doi:10.1201/9780429246593](https://doi.org/10.1201/9780429246593)

Lariviere, V., Gingras, Y., Sugimoto, C. R., & Tsou, A. (2015). Team
size matters: Collaboration and scientific impact since 1900. *Journal
of the Association for Information Science and Technology, 66*(7),
1323-1332. [doi:10.1002/asi.23266](https://doi.org/10.1002/asi.23266)

Wu, L., Wang, D., & Evans, J. A. (2019). Large teams develop and small
teams disrupt science and technology. *Nature, 566*(7744), 378-382.
[doi:10.1038/s41586-019-0941-9](https://doi.org/10.1038/s41586-019-0941-9)

Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
teams in production of knowledge. *Science, 316*(5827), 1036-1039.
[doi:10.1126/science.1136099](https://doi.org/10.1126/science.1136099)

## See also

[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)
for the team sizes without citations,
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md),
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md).

## Examples

``` r
papers <- data.frame(
  AU = c("A", "B;C", "D;E;F", "G", "H;I", "J", "K;L", "M"),
  PY = c(2020, 2020, 2020, 2020, 2021, 2021, 2021, 2021),
  TC = c(2, 4, 8, 3, 9, 0, 5, 4)
)
team_impact(papers, bootstrap = 200, seed = 1)
#> Team papers and their relative impact, by year; 95% intervals from 200 resamples
#>  year papers team_papers solo_papers percent_teams mean_team_size
#>  2020      4           2           2            50           1.75
#>  2021      4           2           2            50           1.50
#>  mean_citations_team mean_citations_solo rti rti_low rti_high rti_resamples
#>                    6                 2.5 2.4   1.333     3.22           200
#>                    7                 2.0 3.5   1.250      Inf           200
#>  rti_infinite rti_note
#>             0       NA
#>            52       NA
team_impact(papers, min_solo = 3, bootstrap = 0)
#> Team papers and their relative impact, by year
#>  year papers team_papers solo_papers percent_teams mean_team_size
#>  2020      4           2           2            50           1.75
#>  2021      4           2           2            50           1.50
#>  mean_citations_team mean_citations_solo rti rti_low rti_high rti_resamples
#>                    6                 2.5  NA      NA       NA            NA
#>                    7                 2.0  NA      NA       NA            NA
#>  rti_infinite                 rti_note
#>            NA fewer than 3 solo papers
#>            NA fewer than 3 solo papers
```
