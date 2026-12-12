# Fit Bradford's law to the papers per source

Bradford's law describes the scattering of papers over sources.
`source_bradford()` ranks the sources by number of papers, divides them
into three zones with about one third of the papers each, and fits the
graphical form of the law. Zone 1 is the core of the field. The zones
are those of
[`bibliometrix::bradford()`](https://rdrr.io/pkg/bibliometrix/man/bradford.html).

## Usage

``` r
source_bradford(
  data,
  n = 20,
  span = NULL,
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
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

  Number of sources in the table `sources`, most papers first; a
  positive integer, `Inf` or `"all"`. Default 20. The zones, the fit and
  the figure include all sources.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with three tables.

`get_results(x, "sources")`, one row per source, most papers first:

- `source`, `rank`: the source and its rank;

- `papers`, `cumulative_papers`: number and cumulative number of papers;

- `zone`: `"Zone 1"`, `"Zone 2"` or `"Zone 3"`.

`get_results(x, "zones")`, one row per zone:

- `zone`: the zone;

- `sources`, `percent_sources`: number and percentage of sources;

- `papers`, `percent_papers`: number and percentage of papers.

`get_results(x, "fit")`, one row per statistic, with the columns
`measure` and `value`:

- `intercept`, `slope`, `r_squared`: \\(a\\), \\(b\\) and the
  coefficient of determination;

- `multiplier`: \\(k\\); `NA` when a zone is empty;

- `max_distance`: maximum distance.

## Estimator

According to the law, the numbers of sources in the zones follow \$\$n_1
: n_2 : n_3 = 1 : k : k^2.\$\$ The Bradford multiplier \\(k\\) is
estimated as the mean of \\(n_2 / n_1\\) and \\(n_3 / n_2\\).

In the graphical form, the cumulative number of papers \\(R(r)\\) of the
\\(r\\) most productive sources increases with the logarithm of the
rank, \$\$R(r) = a + b \ln r,\$\$ with \\(a\\) and \\(b\\) estimated by
least squares.

## Classification

Zone 1 ends with the first source at which the cumulative number of
papers exceeds one third of the total, and zone 2 with the first source
at which it exceeds two thirds. If zone 1 contains more than two thirds
of the papers, zone 2 is empty. Sources with equal numbers of papers are
ranked in alphabetical order.

## Interpretation

A larger multiplier corresponds to a smaller proportion of the sources
in the core. `max_distance` is the maximum absolute difference, over
ranks, between the observed and the fitted cumulative proportions of
papers, with fitted values truncated to the range 0 to 1. The distance
is descriptive: its distribution under the law is unknown, and no
p-value is given.

## Assumptions

- Papers without a source are excluded. Names that differ only in case
  are one source.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the function returns the stored tables without computation;
`n` has no effect. Arguments that change the analysis, such as `span`,
raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no `journal`
  (`SO`) column; no paper in `span`; fewer than two sources.

## See also

[`source_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the ranking of the sources;
[`source_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
for measures of concentration;
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md)
for the distribution of papers over authors.

## Examples

``` r
papers <- data.frame(SO = c(rep("JOURNAL A", 6), rep("JOURNAL B", 3),
                            "JOURNAL C", "JOURNAL D", "JOURNAL E"))
# 12 papers: JOURNAL A holds 6, past a third, so it alone is the core.
core <- source_bradford(papers)
core
#> Bradford's law: 5 sources; the core is 1 (20.0%) with 50.0% of the papers
#>     source rank papers cumulative_papers   zone
#>  JOURNAL A    1      6                 6 Zone 1
#>  JOURNAL B    2      3                 9 Zone 2
#>  JOURNAL C    3      1                10 Zone 3
#>  JOURNAL D    4      1                11 Zone 3
#>  JOURNAL E    5      1                12 Zone 3
#> 
#> zones:
#>    zone sources percent_sources papers percent_papers
#>  Zone 1       1              20      6             50
#>  Zone 2       1              20      3             25
#>  Zone 3       3              60      3             25
#> 
#> fit:
#>       measure  value
#>     intercept   6.15
#>         slope   3.61
#>     r_squared  0.991
#>    multiplier      2
#>  max_distance 0.0295
get_results(core, "zones")
#>    zone sources percent_sources papers percent_papers
#>  Zone 1       1              20      6             50
#>  Zone 2       1              20      3             25
#>  Zone 3       3              60      3             25
```
