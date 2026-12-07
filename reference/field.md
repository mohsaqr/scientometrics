# field(): the analyses of a field as a whole

`field()` runs the analyses of a field as a whole: its size, its yearly
production, how fast it grows and how it changes. Called with the data
alone it runs the core analyses and returns them together;
`analysis = "all"` runs every one, and the name of one analysis runs
that one with its own arguments.

Every analysis is also a function of its own:
`field(data, analysis = "descriptives")` is `field_descriptives(data)`.

|  |  |  |  |
|----|----|----|----|
| `analysis` | Run by | Its function | What it gives |
| `"descriptives"` | `"core"`, `"all"` | [`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md) | The corpus in one table: size, years, growth, authors, citations and completeness. |
| `"production"` | `"core"`, `"all"` | [`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md) | The papers of each year. |
| `"growth"` | `"core"`, `"all"` | [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md) | The annual growth rate and the doubling time. |
| `"trends"` | `"core"`, `"all"` | [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md) | The field year by year: its size, impact, collaboration and breadth, with tests of trend. |
| `"lifecycle"` | `"all"` | [`field_lifecycle()`](https://pak.dynasite.org/scientometrics/reference/field_lifecycle.md) | The stage of the field on a logistic curve of growth. |

## Usage

``` r
field(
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
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md)
for the other subjects.

Other subjects:
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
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
found <- field(papers)
#> field_status: 30 references in 20 papers; 3 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
found
#> field(): 4 analyses
#>   descriptives   40 rows
#>   production     5 rows
#>   growth         7 rows
#>   trends         19 rows
#> Take a table with get_results(x, analysis = "descriptives")
get_results(found, analysis = "descriptives")
#>        section                                                 measure
#>         Corpus                                                  Papers
#>         Corpus                                              First year
#>         Corpus                                               Last year
#>         Corpus                                       Years with papers
#>         Corpus                                             Median year
#>         Corpus                                               Peak year
#>         Corpus                                 Papers in the peak year
#>         Corpus                                                 Sources
#>         Growth                                 Papers per year, median
#>         Growth                                   Papers per year, mean
#>         Growth                 Growth per year, % (95% CI -0.0 to 0.0)
#>         Growth Doubling time, years (95% CI 529127171768647.7 to none)
#>        Authors                                                 Authors
#>        Authors                                 Authors per paper, mean
#>        Authors                               Authors per paper, median
#>        Authors                                            Largest team
#>        Authors                                  Single-authored papers
#>        Authors                                  Authors with one paper
#>  Collaboration                              Countries (of all authors)
#>  Collaboration                                   Papers with a country
#>  Collaboration                Papers with authors in several countries
#>  Collaboration                                            Institutions
#>        Content                                         Author keywords
#>        Content           Author keywords per paper that has them, mean
#>        Content                          Papers without author keywords
#>      Citations                                               Citations
#>      Citations                               Citations per paper, mean
#>      Citations                             Citations per paper, median
#>      Citations    Citations per paper per year since publication, mean
#>      Citations                                          Uncited papers
#>      Citations                                   h-index of the corpus
#>      Citations               Citations of the most cited 10% of papers
#>     References                   Cited references, distinct as written
#>     References                               Papers without references
#>   Completeness                                     Papers with authors
#>   Completeness                                      Papers with a year
#>   Completeness                                    Papers with a source
#>   Completeness                             Papers with author keywords
#>   Completeness                                  Papers with references
#>   Completeness                            Papers with a citation count
#>         value   percent
#>    20.0000000        NA
#>  2018.0000000        NA
#>  2022.0000000        NA
#>     5.0000000        NA
#>  2020.0000000        NA
#>  2018.0000000        NA
#>     4.0000000  20.00000
#>     3.0000000        NA
#>     4.0000000        NA
#>     4.0000000        NA
#>     0.0000000        NA
#>           Inf        NA
#>     4.0000000        NA
#>     1.5000000        NA
#>     1.5000000        NA
#>     2.0000000        NA
#>    10.0000000  50.00000
#>     0.0000000   0.00000
#>     3.0000000        NA
#>    20.0000000 100.00000
#>     5.0000000  25.00000
#>     3.0000000        NA
#>     3.0000000        NA
#>     1.2000000        NA
#>     0.0000000   0.00000
#>    66.0000000        NA
#>     3.3000000        NA
#>     2.0000000        NA
#>     0.4444841        NA
#>     5.0000000  25.00000
#>     5.0000000        NA
#>    21.0000000  31.81818
#>     3.0000000        NA
#>     0.0000000   0.00000
#>    20.0000000 100.00000
#>    20.0000000 100.00000
#>    20.0000000 100.00000
#>    20.0000000 100.00000
#>    20.0000000 100.00000
#>    20.0000000 100.00000
# One analysis, with its figure
field(papers, analysis = "descriptives", plot = TRUE)

#> 20 papers, 2018 to 2022
#> 
#> Corpus
#>   Papers                                                     20
#>   First year                                               2018
#>   Last year                                                2022
#>   Years with papers                                           5
#>   Median year                                              2020
#>   Peak year                                                2018
#>   Papers in the peak year                                     4  20.0%
#>   Sources                                                     3
#> 
#> Growth
#>   Papers per year, median                                     4
#>   Papers per year, mean                                       4
#>   Growth per year, % (95% CI -0.0 to 0.0)                     0
#>   Doubling time, years (95% CI 529127171768647.7 to none)  none
#> 
#> Authors
#>   Authors                                                     4
#>   Authors per paper, mean                                  1.50
#>   Authors per paper, median                                1.50
#>   Largest team                                                2
#>   Single-authored papers                                     10  50.0%
#>   Authors with one paper                                      0  0.0%
#> 
#> Collaboration
#>   Countries (of all authors)                                  3
#>   Papers with a country                                      20  100.0%
#>   Papers with authors in several countries                    5  25.0%
#>   Institutions                                                3
#> 
#> Content
#>   Author keywords                                             3
#>   Author keywords per paper that has them, mean            1.20
#>   Papers without author keywords                              0  0.0%
#> 
#> Citations
#>   Citations                                                  66
#>   Citations per paper, mean                                3.30
#>   Citations per paper, median                                 2
#>   Citations per paper per year since publication, mean     0.44
#>   Uncited papers                                              5  25.0%
#>   h-index of the corpus                                       5
#>   Citations of the most cited 10% of papers                  21  31.8%
#> 
#> References
#>   Cited references, distinct as written                       3
#>   Papers without references                                   0  0.0%
#> 
#> Completeness
#>   Papers with authors                                        20  100.0%
#>   Papers with a year                                         20  100.0%
#>   Papers with a source                                       20  100.0%
#>   Papers with author keywords                                20  100.0%
#>   Papers with references                                     20  100.0%
#>   Papers with a citation count                               20  100.0%
# Every core analysis, each with its figure
field(papers, plot = TRUE)
#> field_status: 30 references in 20 papers; 3 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)




#> field(): 4 analyses
#>   descriptives   40 rows
#>   production     5 rows
#>   growth         7 rows
#>   trends         19 rows
#> Take a table with get_results(x, analysis = "descriptives")
```
