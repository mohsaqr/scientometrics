# countries(): the analyses of the countries of a field

`countries()` runs the analyses of the countries of a field: where its
papers come from, how each country changes, and how countries work
together. Called with the data alone it runs the core analyses and
returns them together; `analysis = "all"` runs every one, and the name
of one analysis runs that one with its own arguments.

Every analysis is also a function of its own:
`countries(data, analysis = "descriptives")` is
`country_descriptives(data)`.

|  |  |  |  |
|----|----|----|----|
| `analysis` | Run by | Its function | What it gives |
| `"descriptives"` | `"core"`, `"all"` | [`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md) | One row per entry: papers, years of activity, citations and shares. |
| `"trends"` | `"core"`, `"all"` | [`country_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md) | The use of each entry year by year, with tests of trend. |
| `"collaboration"` | `"core"`, `"all"` | [`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md) | Papers of one country and of several, by the country of the corresponding author. |
| `"distribution"` | `"all"` | [`country_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md) | How many entries have one paper, two papers and so on. |
| `"concentration"` | `"all"` | [`country_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md) | How unequally the papers are shared among the entries. |
| `"thresholds"` | `"all"` | [`country_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md) | How many entries have at least a given number of papers. |
| `"combinations"` | `"all"` | [`country_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md) | The papers that carry each combination of the most frequent entries. |
| `"timing"` | `"all"` | [`country_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md) | The years in which each entry is used. |

## Usage

``` r
countries(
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
`get_results(x, analysis = "descriptives")` takes the main table of one;
with `table`, another of its tables. An analysis the data cannot support
is left out, and printing the bundle names it with the reason. With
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
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
for the other subjects.

Other subjects:
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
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
found <- countries(papers)
found
#> countries(): 3 analyses
#>   descriptives   3 rows
#>   trends         15 rows
#>   collaboration  3 rows
#> Take a table with get_results(x, analysis = "descriptives")
get_results(found, analysis = "descriptives")
#>  rank    name papers percent_papers first_year last_year active_years authors
#>     1   KOREA     10             50       2018      2022            5       3
#>     2 FINLAND      5             25       2018      2022            5       1
#>     2  NORWAY      5             25       2018      2022            5       1
#>  citations citations_per_paper uncited_percent h_index percent_total
#>         50                 5.0              10       5            50
#>         10                 2.0              40       2            25
#>          6                 1.2              40       2            25
#>  cumulative_percent
#>                  50
#>                  75
#>                 100
# One analysis, with its figure
countries(papers, analysis = "descriptives", plot = TRUE)

#> Countries: 3 of 3
#>  rank    name papers percent_papers first_year last_year active_years authors
#>     1   KOREA     10             50       2018      2022            5       3
#>     2 FINLAND      5             25       2018      2022            5       1
#>     2  NORWAY      5             25       2018      2022            5       1
#>  citations citations_per_paper uncited_percent h_index percent_total
#>         50                 5.0              10       5            50
#>         10                 2.0              40       2            25
#>          6                 1.2              40       2            25
#>  cumulative_percent
#>                  50
#>                  75
#>                 100
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
# Every core analysis, each with its figure
countries(papers, plot = TRUE)



#> countries(): 3 analyses
#>   descriptives   3 rows
#>   trends         15 rows
#>   collaboration  3 rows
#> Take a table with get_results(x, analysis = "descriptives")
```
