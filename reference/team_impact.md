# Estimate the relative citation impact of teams

Relative team impact (RTI) is the ratio of the mean citations of team
papers to the mean citations of solo papers. `team_impact()` estimates
the percentage of team papers and the RTI by year, or by journal and
year, with bootstrap confidence intervals.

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
  plot = FALSE,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with authors (`AU`),
  a year (`PY`) and a citation count (`TC`), and a journal (`SO`) for
  `by = "journal"`.

- by:

  Cells of the analysis: `"year"` (default), or `"journal"` for each
  journal and year. Journal names that differ only in capitals are one
  journal.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- min_solo:

  Minimum number of solo papers per cell for an RTI; a positive integer.
  Default 1.

- bootstrap:

  Number of bootstrap samples; a non-negative integer. Default 1000; 0
  omits the intervals.

- level:

  Confidence level of the intervals, between 0 and 1. Default 0.95.

- seed:

  Seed of the bootstrap samples; an integer, or `NULL` for the random
  state of the session. Default `NULL`. With a seed, the random state of
  the session is unchanged.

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

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with one table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
percentage of team papers and the RTI with its interval by year, for
`by = "year"`.

`get_results(x, "teams")`, one row per cell, ordered by year and
journal:

- `year`, `journal`: the cell; `journal` only with `by = "journal"`;

- `papers`, `team_papers`, `solo_papers`: numbers of papers;

- `percent_teams`: percentage of team papers;

- `mean_team_size`: mean number of authors, solo papers included;

- `mean_citations_team`, `mean_citations_solo`: mean citations; `NA`
  without papers of that kind;

- `rti`: relative team impact;

- `rti_low`, `rti_high`: confidence limits; `NA` without an `rti` or an
  interval;

- `rti_resamples`, `rti_infinite`: numbers of bootstrap samples with a
  ratio and with an infinite ratio; `NA` if no samples are drawn;

- `rti_note`: reason for a missing `rti`: `"no team paper"`,
  `"no solo paper"`, `"fewer than <min_solo> solo papers"` or
  `"solo papers never cited"`; `NA` otherwise.

## Estimator

A team paper has at least two authors, a solo paper one. In a cell (a
year, or a journal in a year), \$\$RTI = \bar{c}\_{team} /
\bar{c}\_{solo},\$\$ where \\(\bar{c}\_{team}\\) and
\\(\bar{c}\_{solo}\\) are the mean citations of team and solo papers.
With `by = "year"`, the papers of all journals are pooled; an average of
the ratios of subfields gives different values. With `by = "journal"`,
the journal is an approximation of the field.

## Inference

Intervals are percentile bootstrap intervals from a two-sample
bootstrap: team papers and solo papers are resampled separately with
replacement, with the numbers of both fixed. The limits are the \\((1 -
L)/2\\) and \\((1 + L)/2\\) quantiles of the resampled ratios (type 7 of
[`stats::quantile()`](https://rdrr.io/r/stats/quantile.html)), with
\\(L\\) the `level`.

- A sample with cited team papers and only uncited solo papers has an
  infinite ratio and is included. A limit can therefore be `Inf`.

- A sample with only uncited papers has no ratio and is excluded.

- A cell with a single team paper or a single solo paper has no
  interval, because resampling one paper has no variation.

- With few solo papers, coverage can be below the nominal `level`.

## Interpretation

An RTI above 1 indicates more citations of team papers, an RTI of 1
equal means, and an RTI below 1 more citations of solo papers. Values
based on few solo papers are unstable; `min_solo` excludes such cells.

Comparison within a year limits differences in the time available for
citation. Papers of one year differ in age by up to one year.

## Assumptions

- The intervals treat papers as independent.

- Papers without authors, a year or a citation count are excluded from
  all columns, including the percentage of team papers.

- Self-citations are included; their exclusion can reduce the RTI.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors, years
  or citation counts in the data, or no journals with `by = "journal"`;
  no paper with all of these; a negative or infinite citation count; an
  infinite or fractional year.

- Message: number of papers without authors, without a year or citation
  count, and without a journal; number of names repeated on a paper.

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
