# Print, summarise, draw and take the tables of a result

Every verb of the package returns a `scientometrics_result`: a list of
base data frames, each with one row per observation. The main table
comes first, under the name of what it holds (`"frequencies"`,
`"trends"`, `"concentration"` ...); further tables follow it (`"tests"`
for
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
`"summary"` for
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)).
These methods show the result and hand over its tables;
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
hands over all of them at once.

[`print()`](https://rdrr.io/r/base/print.html) writes the title of the
result, then each table under its name. A ranking of entries is shown
whole: the `n` entries asked for when the result was made are the
entries the result holds, the entries printed and the entries drawn, so
`n = 100` prints 100 rows. Any other table (entries by year, a yearly
series, bins) is shown whole when it has at most 50 rows (or `n`, when
more were asked for); a longer one shows its first 20 rows (or `n`) and
a line that says how many more there are and the call that shows them
all. The same rule shows the result in a document, and a table taken
with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md).
`print(x, n = )` shows another number of rows of every table,
`n = "all"` every row. A long name is cut to 60 characters on the screen
only. A table of measures (one with a `measure` column) is shown whole.
The corpus of
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
is printed by section, and a
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md)
result in words. [`summary()`](https://rdrr.io/r/base/summary.html)
lists the tables, their sizes and their columns.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
the main table, or another table by its name;
[`head()`](https://rdrr.io/r/utils/head.html) and
[`tail()`](https://rdrr.io/r/utils/head.html) return the first or last
rows of the main table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
result with ggplot2; the arguments below choose the figure.

The result of a subject, such as
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md)
or
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
is a `scientometrics_bundle` of several results.
[`print()`](https://rdrr.io/r/base/print.html) lists its analyses, and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
figure of each, or of the one named in `analysis`. Several figures form
a `scientometrics_figures`, which
[`print()`](https://rdrr.io/r/base/print.html) draws one after the
other.

## Usage

``` r
# S3 method for class 'scientometrics_result'
head(x, n = 6L, ...)

# S3 method for class 'scientometrics_result'
tail(x, n = 6L, ...)

# S3 method for class 'scientometrics_result'
as.data.frame(x, row.names = NULL, optional = FALSE, ..., table = NULL)

# S3 method for class 'scientometrics_result'
print(x, n = NULL, ...)

# S3 method for class 'scientometrics_result'
summary(object, ...)

# S3 method for class 'scientometrics_result'
plot(
  x,
  type = NULL,
  measure = NULL,
  case = c("title", "asis"),
  label = c("percent", "count", "none"),
  combined = TRUE,
  n = NULL,
  span = NULL,
  drop = NULL,
  ticks = NULL,
  rolling = NULL,
  ...
)

# S3 method for class 'scientometrics_bundle'
as.data.frame(
  x,
  row.names = NULL,
  optional = FALSE,
  ...,
  analysis = NULL,
  table = NULL
)

# S3 method for class 'scientometrics_bundle'
plot(x, analysis = NULL, ...)
```

## Arguments

- x, object:

  A `scientometrics_result`; for
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) also the
  result of a subject, and for
  [`print()`](https://rdrr.io/r/base/print.html) a set of figures.

- n:

  For [`print()`](https://rdrr.io/r/base/print.html): the rows shown of
  each table, a whole number of 1 or more, or `Inf` or `"all"` for every
  row. Default `NULL`: every row of a ranking (the `n` entries asked for
  when the result was made are the entries printed) and of a table of at
  most 50 rows, and the first 20 rows of a longer one, with a line that
  says how many more there are (50 and 20 are `n` when the result was
  made with a larger `n`). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): draw only
  the first `n` entries of the result; default `NULL`, every entry the
  result holds. For [`head()`](https://rdrr.io/r/utils/head.html) and
  [`tail()`](https://rdrr.io/r/utils/head.html): the rows of the main
  table, default 6.

- ...:

  For [`head()`](https://rdrr.io/r/utils/head.html) and
  [`tail()`](https://rdrr.io/r/utils/head.html), passed to
  [`utils::head()`](https://rdrr.io/r/utils/head.html) and
  [`utils::tail()`](https://rdrr.io/r/utils/head.html). For
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of the result
  of a subject, arguments of the figures, such as `measure`; a figure
  without the argument is drawn without it, with a message. Otherwise
  unused.

- row.names, optional:

  Unused; present for the generic.

- table:

  For [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html):
  the name of a table of the result, as
  [`summary()`](https://rdrr.io/r/base/summary.html) lists them, such as
  `"fit"` and `"zones"` for
  [`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md),
  `"fit"` for
  [`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md),
  `"fit"` and `"fitted"` for
  [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
  or `"tests"` for
  [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md).
  Default `NULL`: the main table.

- type:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a
  [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  result of entries by year, the figure. `"lines"` (default): a line per
  entry. `"highlight"`: a panel per entry, the entry drawn strongly over
  the others in grey, the points sized by citations per paper.
  `"panels"`: a panel per entry on its own scale, with the fitted
  straight line. `"bubble"`: a row per entry and a point per year, sized
  by the papers and coloured by their total citations. `"index"`: a row
  per entry and a circle per year, whose area and shade are the entry's
  share of that year's papers. `"distribution"`: a stacked bar per year,
  each entry's share among the entries of the result (past nine entries,
  the eight most frequent and the others together as "Other"). For a
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  or
  [`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
  result: `"bars"` (default), `"treemap"` (needs treemapify), `"map"` (a
  world map, for countries; needs maps) or, for a table by period
  (`every`), `"alluvial"` (the entries' shares flowing across the
  periods; needs ggalluvial; past nine entries, the eight that rank
  highest and the others together as "Other"); for a result computed
  with `gender = "compared"`
  ([`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md),
  [`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md),
  [`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md),
  [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md),
  [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)),
  `"gender"` draws women, men and the unassigned side by side; also
  `"marimekko"` (tiles whose areas are the shares of the entries) and
  `"waffle"` (a hundred squares); both draw every entry of the result,
  the eight most frequent each as a part of its own and the others
  together as "Other". For a trend, also `"citations"`: a line per entry
  with a white bubble on each year, sized by the citations of that
  year's papers. For a
  [`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  result: `"matrix"` (default, bubbles), `"heatmap"`, `"stacked"` (a bar
  per entry cut by the eight most frequent groups), `"marimekko"` (a
  column per group, as wide as the group's papers, cut by the six most
  frequent entries), `"rose"` (a rose for each of the nine most frequent
  groups, a wedge for each of the nine most frequent entries, its area
  the entry's share of the group's papers) or `"contrast"` (each cell
  coloured by its residual: what the entry has more or less of in a
  group than the table as a whole gives; with two groups, a bar to each
  side). `NULL` for every other result.

- measure:

  For `type` `"lines"`, `"highlight"` and `"panels"`, what the y axis
  shows: `"papers"`, `"percent"` (of the year's papers) or `"rank"` (the
  place among the entries shown that year, 1 at the top). Default
  `"rank"` for `"highlight"`, `"papers"` otherwise. For a ranking drawn
  as bars or on a map: `"papers"` (default, the count) or `"percent"`
  (the share of the papers). For a
  [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
  or
  [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
  result: the indicators or sections to draw, by name
  (`measure = c("papers", "references")`; a section is one lowercase
  word); all of them by default.

- case:

  How names read in a figure. `"title"` (default): a name in capitals,
  as bibliographic data stores it, is shown capitalised ("Machine
  Learning"); acronyms, initials and words without a vowel stay in
  capitals ("NLP", "AI", "IEEE") and small words go to lower case.
  `"asis"`: as stored. The tables are never changed.

- label:

  For `type = "marimekko"`, what is written in each tile: `"percent"`
  (default: the entry's share of the appearances shown, or of its column
  for two things), `"count"` (its papers) or `"none"`.

- combined:

  For a figure of several panels: `TRUE` (the default) for the panels in
  one figure, `FALSE` for one figure per panel (the periods of `every`,
  the entries of
  [`plot_panels()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md),
  the indicators of a comparison). A figure of one panel is the same
  either way. For a
  [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md),
  [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
  or
  [`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
  result: `TRUE` (default) draws one figure with a panel per indicator;
  `FALSE` gives one figure per section, a list named by section that
  prints them one after the other.

- span, drop:

  For a figure by year: the years drawn. `span` is the first and the
  last, such as `c(NA, 2025)` (`NA` leaves an end open); `drop` is years
  left out, such as `2026`. The rows of those years are taken from the
  result as it was computed: nothing is counted again, so a share stays
  what it was among all the years. To count without the years, give
  `span` or `drop` to the analysis. Default `NULL`: every year.

- ticks:

  For a figure by year: the years between two labelled years of the
  axis, such as `10` (2000, 2010, 2020), `5` or `3`; the labels fall on
  the multiples of `ticks`. Default `NULL`: a few years, chosen to fit.

- rolling:

  For a figure of values year by year (the trends of
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
  and
  [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
  the papers of each year, the trends of the entries of a subject): the
  years of a rolling mean drawn over the series, an odd number such as
  `3` or `5`. The mean of each year is that of the `rolling` years
  centred on it; a year without that many measured years around it has
  none. The yearly values stay drawn, faint or as points, and the tables
  and the tests of the result are those of the single years. A figure
  without a yearly series refuses it. Default `NULL`: no rolling mean.

- analysis:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) of the
  result of a subject: name of the analysis to draw, or whose table is
  handed over. Default `NULL`: for
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) all analyses
  with a figure, for
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) the
  list of the analyses.

## Value

[`print()`](https://rdrr.io/r/base/print.html): `x`, invisibly.
[`summary()`](https://rdrr.io/r/base/summary.html): a base data frame,
one row per table of the result, with `result` (the kind of result, such
as `"top"` or `"trend"`), `table` (what was counted, such as
`"authors"`), `table` (the name of the table, as
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
and `as.data.frame(table =)` take it), `rows` and `columns` (the names
of its columns, separated by commas).
[`head()`](https://rdrr.io/r/utils/head.html) and
[`tail()`](https://rdrr.io/r/utils/head.html): a base data frame, the
first or last `n` rows of the main table.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html): a base
data frame, the main table or the table named by `table`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html): a `ggplot`
object; with `combined = FALSE`, a list of them, one per section. For
the result of a subject,
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) gives the
`ggplot` of `analysis`, or a `scientometrics_figures`, a list of figures
named by analysis. A warning of class `scientometrics_no_figure` names
an analysis whose data cannot be drawn, and the error
`scientometrics_figure_failed` a figure that failed.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) raises
`scientometrics_bad_input` when `table` is not one non-empty string or
names no table of the result. For the result of a subject,
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) gives the
table of `analysis` (its main table, or the one named by `table`);
without `analysis`, a base data frame of one row per analysis asked for,
with `analysis`, `rows` (the rows of its main table, `NA` when it was
left out) and `reason` (why it was left out, `NA` when it was run).

## See also

[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for every table at once;
[`plot_save()`](https://pak.dynasite.org/scientometrics/reference/plot_save.md)
to write the figure to a file.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
  PY = c(2020, 2020, 2021, 2022),
  TC = c(10, 0, 5, 2)
)
top <- author_descriptives(papers)
top
#> Authors: 4 of 4
#>  rank   name papers percent_papers first_year last_year active_years citations
#>     1  KIM J      3             75       2020      2021            2        15
#>     2  LEE A      2             50       2020      2021            2        15
#>     3  CHO M      1             25       2022      2022            1         2
#>     3 PARK S      1             25       2021      2021            1         5
#>  citations_per_paper uncited_percent h_index percent_total cumulative_percent
#>                  5.0           33.33       2         42.86              42.86
#>                  7.5            0.00       2         28.57              71.43
#>                  2.0            0.00       1         14.29              85.71
#>                  5.0            0.00       1         14.29             100.00
#>  papers_fractional
#>             1.8333
#>             0.8333
#>             1.0000
#>             0.3333
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
print(top, n = 2)
#> Authors: 4 of 4
#>  rank  name papers percent_papers first_year last_year active_years citations
#>     1 KIM J      3             75       2020      2021            2        15
#>     2 LEE A      2             50       2020      2021            2        15
#>  citations_per_paper uncited_percent h_index percent_total cumulative_percent
#>                  5.0           33.33       2         42.86              42.86
#>                  7.5            0.00       2         28.57              71.43
#>  papers_fractional
#>             1.8333
#>             0.8333
#> ... 2 more rows; print(x, n = "all") shows every row, get_results(x, "entries") is the table
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
summary(top)
#>    result    what   table rows
#> 1 entries authors entries    4
#>                                                                                                                                                                                   columns
#> 1 rank, name, papers, percent_papers, first_year, last_year, active_years, citations, citations_per_paper, uncited_percent, h_index, percent_total, cumulative_percent, papers_fractional
head(top, n = 2)
#>   rank  name papers percent_papers first_year last_year active_years citations
#> 1    1 KIM J      3             75       2020      2021            2        15
#> 2    2 LEE A      2             50       2020      2021            2        15
#>   citations_per_paper uncited_percent h_index percent_total cumulative_percent
#> 1                 5.0        33.33333       2      42.85714           42.85714
#> 2                 7.5         0.00000       2      28.57143           71.42857
#>   papers_fractional
#> 1         1.8333333
#> 2         0.8333333
as.data.frame(top)
#>   rank   name papers percent_papers first_year last_year active_years citations
#> 1    1  KIM J      3             75       2020      2021            2        15
#> 2    2  LEE A      2             50       2020      2021            2        15
#> 3    3  CHO M      1             25       2022      2022            1         2
#> 4    3 PARK S      1             25       2021      2021            1         5
#>   citations_per_paper uncited_percent h_index percent_total cumulative_percent
#> 1                 5.0        33.33333       2      42.85714           42.85714
#> 2                 7.5         0.00000       2      28.57143           71.42857
#> 3                 2.0         0.00000       1      14.28571           85.71429
#> 4                 5.0         0.00000       1      14.28571          100.00000
#>   papers_fractional
#> 1         1.8333333
#> 2         0.8333333
#> 3         1.0000000
#> 4         0.3333333
# A result with a second table: the distribution and its summary statistics.
spread <- citation_distribution(papers)
summary(spread)
#>         result      what        table rows
#> 1 distribution citations distribution    4
#> 2 distribution citations      summary    9
#>                                     columns
#> 1 value, count, percent, cumulative_percent
#> 2                            measure, value
as.data.frame(spread, table = "summary")
#>   measure     value
#> 1       n  4.000000
#> 2    mean  4.250000
#> 3      sd  4.349329
#> 4  median  3.500000
#> 5     q25  1.500000
#> 6     q75  6.250000
#> 7     p90  8.500000
#> 8     p99  9.850000
#> 9     max 10.000000
plot(top)

# The result of a subject: every figure, or one.
described <- authors(papers, analysis = c("descriptives", "distribution"))
described
#> authors(): 2 analyses
#>   descriptives   4 rows
#>   distribution   3 rows
#> Take a table with get_results(x, analysis = "descriptives")
plot(described, analysis = "descriptives")
```
