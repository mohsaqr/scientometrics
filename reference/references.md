# references(): the analyses of the cited references of a field, its knowledge base

`references()` runs the analyses of the cited references of a field, its
knowledge base: which are cited most, how old they are and how the
references change. Called with the data alone it runs the core analyses
and returns them together; `analysis = "all"` runs every one, and the
name of one analysis runs that one with its own arguments.

Every analysis is also a function of its own:
`references(data, analysis = "ranking")` is `reference_ranking(data)`.

|  |  |  |  |
|----|----|----|----|
| `analysis` | Run by | Its function | What it gives |
| `"ranking"` | `"core"`, `"all"` | [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md) | The most cited, in order. |
| `"age"` | `"core"`, `"all"` | [`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md) | How old the references are, year by year. |
| `"years"` | `"core"`, `"all"` | [`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md) | The years of the cited references, with the peaks that mark historical roots. |
| `"bursts"` | `"all"` | [`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md) | The references cited in sudden bursts. |
| `"concentration"` | `"all"` | [`reference_concentration()`](https://pak.dynasite.org/scientometrics/reference/reference_concentration.md) | How unequally the citations are shared among the references. |
| `"survival"` | `"all"` | [`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md) | How long references keep being cited. |
| `"trajectories"` | `"all"` | [`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md) | The yearly citations of the most cited works, with the type of each path. |
| `"turnover"` | `"all"` | [`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md) | The references that enter and leave the knowledge base in each year. |
| `"periods"` | `"all"` | [`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md) | The cited years the field keeps citing, period by period. |

## Usage

``` r
references(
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
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
for the other subjects.

Other subjects:
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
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
found <- references(papers)
#> reference_age: 30 references in 20 papers; 3 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
found
#> references(): 3 analyses
#>   ranking        3 rows
#>   age            5 rows
#>   years          4 rows
#> Take a table with get_results(x, analysis = "ranking")
get_results(found, analysis = "ranking")
#>  rank                                       reference first_author year doi
#>     1 FERGUSON R, 2012, INT J TECHNOL ENHAN, V4, P304   FERGUSON R 2012  NA
#>     1           GASEVIC D, 2015, TECHTRENDS, V59, P64    GASEVIC D 2015  NA
#>     1       SIEMENS G, 2013, AM BEHAV SCI, V57, P1380    SIEMENS G 2013  NA
#>  citations papers percent_papers
#>         10     10             50
#>         10     10             50
#>         10     10             50
# One analysis, with its figure
references(papers, analysis = "ranking", plot = TRUE)

#> Most cited references: 3 of 3, in the references of 20 papers
#>  rank                                       reference first_author year doi
#>     1 FERGUSON R, 2012, INT J TECHNOL ENHAN, V4, P304   FERGUSON R 2012  NA
#>     1           GASEVIC D, 2015, TECHTRENDS, V59, P64    GASEVIC D 2015  NA
#>     1       SIEMENS G, 2013, AM BEHAV SCI, V57, P1380    SIEMENS G 2013  NA
#>  citations papers percent_papers
#>         10     10             50
#>         10     10             50
#>         10     10             50
# Every core analysis, each with its figure
references(papers, plot = TRUE)
#> reference_age: 30 references in 20 papers; 3 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)



#> references(): 3 analyses
#>   ranking        3 rows
#>   age            5 rows
#>   years          4 rows
#> Take a table with get_results(x, analysis = "ranking")
```
