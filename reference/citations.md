# citations(): the analyses of the citations the papers of a field receive

`citations()` runs the analyses of the citations the papers of a field
receive: the most cited papers and how citations are spread among the
papers. Called with the data alone it runs the core analyses and returns
them together; `analysis = "all"` runs every one, and the name of one
analysis runs that one with its own arguments.

Every analysis is also a function of its own:
`citations(data, analysis = "ranking")` is `citation_ranking(data)`.

|  |  |  |  |
|----|----|----|----|
| `analysis` | Run by | Its function | What it gives |
| `"ranking"` | `"core"`, `"all"` | [`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md) | The most cited, in order. |
| `"distribution"` | `"core"`, `"all"` | [`citation_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md) | How many papers have no citation, one citation and so on. |
| `"percentiles"` | `"all"` | [`citation_percentiles()`](https://pak.dynasite.org/scientometrics/reference/citation_percentiles.md) | The percentile of each paper among the papers of its year. |
| `"normalised"` | `"all"` | [`citation_normalised()`](https://pak.dynasite.org/scientometrics/reference/citation_normalised.md) | Citations over the mean of the year. |
| `"disruption"` | `"all"` | [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md) | The disruption index of each paper. |
| `"local"` | `"all"` | [`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md) | How often each paper and author is cited by the other papers of the data. |

## Usage

``` r
citations(
  data,
  analysis = "core",
  plot = FALSE,
  span = NULL,
  drop = NULL,
  ...,
  compare = NULL,
  groups = NULL
)
```

## Arguments

- data:

  A bibliography, one row per paper, as
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  returns it.

- analysis:

  Which analyses to run: `"core"` (the default), `"all"`, or the names
  in the first column of the table above.

- plot:

  Whether to draw the figures as well: `FALSE` (default), `TRUE`, or,
  for a single analysis, the type of figure, such as `"bands"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Default `NULL`, all papers. A
  message names the analyses without this argument.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- ...:

  With one analysis named: the arguments of its function. With several:
  arguments they share, each given to every analysis asked for that has
  it. `n` goes to all of them: how many entries an analysis returns or
  follows and, for one that returns no ranking, how many rows of its
  tables are shown (a whole number of 1 or more, or `Inf` or `"all"`). A
  filter such as `span` or `remove` goes to the analyses that have it,
  and a message names those that have not.

- compare:

  What the papers are grouped by, to run the analysis once for each
  group: `"gender"` (of the first author), `"gender_last"`,
  `"north_south"` (Global South and Global North) or a column of the
  data, such as `"journal"` or `"country"`. See
  [compare](https://pak.dynasite.org/scientometrics/reference/compare.md).
  Default `NULL`: the papers together.

- groups:

  With `compare`: the groups wanted, such as `c("Finland", "Sweden")`,
  or a named list of values. Default `NULL`: the groups of `compare`, or
  the three values with the most papers.

## Value

With one analysis named: the result of its function. Otherwise a
`scientometrics_bundle`, a list of results named by their analysis.
Printing it lists the analyses and their rows.
`get_results(x, analysis = "ranking")` takes the main table of one; with
`table`, another of its tables. An analysis the data cannot support is
left out, and printing the bundle names it with the reason. With
`compare`, a `scientometrics_comparison` of the groups
([compare](https://pak.dynasite.org/scientometrics/reference/compare.md)).

Raises `scientometrics_bad_input` when `analysis` names no analysis of
the subject, when an argument is one of none of the analyses asked for
(the message names it), or when no analysis could be run. With
`plot = TRUE`, an analysis without a figure is passed over; an error in
drawing a figure stops with `scientometrics_figure_failed`, naming the
analysis.

## See also

[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for the tables of the result;
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
[`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md),
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
for the other subjects.

Other subjects:
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md),
[`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md)

## Examples

``` r
siemens <- "SIEMENS G, 2013, AM BEHAV SCI, V57, P1380"
ferguson <- "FERGUSON R, 2012, INT J TECHNOL ENHAN, V4, P304"
gasevic <- "GASEVIC D, 2015, TECHTRENDS, V59, P64"
first_two <- paste(siemens, ferguson, sep = "; ")
last_two <- paste(ferguson, gasevic, sep = "; ")
papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  AU = rep(c("KIM J; LEE A", "LEE A", "CHO M; KIM J", "PARK S"), 5),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
         "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
         "AI", "AI", "AI", "AI; LMS"),
  SO = rep(c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL C"), 5),
  TC = c(12, 3, 0, 7, 9, 1, 4, 0, 6, 2, 8, 1, 5, 0, 3, 2, 1, 0, 2, 0),
  AU_UN = rep(c("UNIV SEOUL; UNIV OSLO", "UNIV OSLO", "UNIV SEOUL", "UNIV TURKU"), 5),
  AU_CO = rep(c("KOREA; NORWAY", "NORWAY", "KOREA", "FINLAND"), 5),
  AU1_CO = rep(c("KOREA", "NORWAY", "KOREA", "FINLAND"), 5),
  CR = rep(c(first_two, siemens, last_two, gasevic), 5)
)
found <- citations(papers)
found
#> citations(): 1 analysis
#>   distribution   11 rows
#> Left out:
#>   ranking        `data` has no column(s) `label` (SR); bibliometrix::metaTagExtraction() adds SR
#> Take a table with get_results(x, analysis = "distribution")
get_results(found, analysis = "distribution")
#>  value count percent cumulative_percent
#>      0     5      25                 25
#>      1     3      15                 40
#>      2     3      15                 55
#>      3     2      10                 65
#>      4     1       5                 70
#>      5     1       5                 75
#>      6     1       5                 80
#>      7     1       5                 85
#>      8     1       5                 90
#>      9     1       5                 95
#>     12     1       5                100
# One analysis, with its figure
citations(papers, analysis = "distribution", plot = TRUE)

#> Citations per paper: 20 papers, mean 3.30, median 2, maximum 12
#>  value count percent cumulative_percent
#>      0     5      25                 25
#>      1     3      15                 40
#>      2     3      15                 55
#>      3     2      10                 65
#>      4     1       5                 70
#>      5     1       5                 75
#>      6     1       5                 80
#>      7     1       5                 85
#>      8     1       5                 90
#>      9     1       5                 95
#>     12     1       5                100
#> 
#> summary:
#>  measure value
#>        n    20
#>     mean  3.30
#>       sd  3.48
#>   median     2
#>      q25  0.75
#>      q75  5.25
#>      p90  8.10
#>      p99 11.43
#>      max    12
# Every core analysis, each with its figure
citations(papers, plot = TRUE)

#> citations(): 1 analysis
#>   distribution   11 rows
#> Left out:
#>   ranking        `data` has no column(s) `label` (SR); bibliometrix::metaTagExtraction() adds SR
#> Take a table with get_results(x, analysis = "distribution")
```
