# Cut the sources into Bradford's zones and find the core

`source_bradford()` ranks the sources (journals, proceedings) by their
papers and cuts them into Bradford's three zones, each holding about a
third of the papers. It answers which sources form the core of a field
(zone 1) and how fast the papers scatter over further sources: by
Bradford's law the numbers of sources in the three zones grow as \\(1 :
k : k^2\\).

The method is that of
[`bibliometrix::bradford()`](https://rdrr.io/pkg/bibliometrix/man/bradford.html)
(Bradford, 1934). The sources are ranked by papers, most first, ties in
alphabetical order, and the papers are summed down the ranking. Zone 1
runs to the first source at which the running sum passes a third of all
papers (a sum equal to a third does not end it), zone 2 to the first at
which it passes two thirds, and zone 3 holds the rest. One case differs
from bibliometrix 5.5.0 on purpose: when the core alone holds two thirds
of the papers there is no zone 2, where bibliometrix relabels the core
as zone 2. The multiplier \\(k\\) is the mean of the two ratios of
sources between consecutive zones. The fit is a least-squares line of
the running sum of papers on the natural log of the rank. `max_distance`
is the largest gap, at the same rank, between the running share of the
papers the sources hold and the share the fitted line gives them. It is
a distance, not a test: the ranks are made from the data and no
distribution of this gap under the law is known, so no p-value is given
(bibliometrix gives one from a two-sample test of the two vectors, which
is not valid here). A missing source is left out, and when `SO` is not
all in capitals, names that differ only in capitals are one source, as
in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).

## Usage

``` r
source_bradford(data, n = 20, span = NULL, drop = NULL, plot = FALSE)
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

  How many sources the table lists, most papers first: a whole number of
  1 or more, or `Inf` or `"all"` for every one. Default 20. `n` is the
  sources listed in the table and nothing else: the zones and the fit
  are computed from every source, and the figure always draws the whole
  curve, every source of the data, whatever `n`.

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

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with three tables. `get_results(x, "sources")`
has one row per source listed, in rank order: `source`, `rank`,
`papers`, `cumulative_papers` (the running sum) and `zone` (`"Zone 1"`,
`"Zone 2"` or `"Zone 3"`). `get_results(x, "zones")` has one row per
zone: `zone`, `sources`, `percent_sources`, `papers` and
`percent_papers`. `get_results(x, "fit")` has one row per statistic,
`measure` and `value`: `intercept`, `slope`, `r_squared`, `multiplier`
(Bradford's \\(k\\); `NA` when a zone is empty) and `max_distance`.

Raises `scientometrics_bad_input` when `data` is not a data frame, `SO`
is missing, `n` is not valid, or there are fewer than two sources.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Bradford, S. C. (1934). Sources of information on specific subjects.
*Engineering*, 137, 85-86. Reprinted in *Journal of Information
Science*, 10(4), 176-180 (1985).
[doi:10.1177/016555158501000407](https://doi.org/10.1177/016555158501000407)

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the ranking of the sources,
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
for the shares of the top sources,
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md)
for the law of the authors.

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
