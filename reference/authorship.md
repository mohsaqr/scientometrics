# authorship(): the analyses of the way a field authors its papers

`authorship()` runs the analyses of the way a field authors its papers:
the size of its community, how its authors work together, who joins, who
stays and who leaves. Called with the data alone it runs the core
analyses and returns them together; `analysis = "all"` runs every one,
and the name of one analysis runs that one with its own arguments.

Every analysis is also a function of its own:
`authorship(data, analysis = "trends")` is `authorship_trends(data)`.

|  |  |  |  |
|----|----|----|----|
| `analysis` | Run by | Its function | What it gives |
| `"trends"` | `"core"`, `"all"` | [`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md) | The community year by year: its size, productivity, concentration and collaboration, with tests of trend. |
| `"collaboration"` | `"core"`, `"all"` | [`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md) | Papers by one author and by several, and authors per paper. |
| `"turnover"` | `"core"`, `"all"` | [`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md) | The authors who join, stay, return and leave in each year. |
| `"lotka"` | `"all"` | [`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md) | The fit of Lotka's law to the papers per author. |
| `"survival"` | `"all"` | [`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md) | How long authors keep publishing after their first paper. |
| `"joiners"` | `"all"` | [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md) | The newcomers and the freshness of the teams of each year. |
| `"order"` | `"all"` | [`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md) | Bylines in alphabetical order against those expected by chance. |

## Usage

``` r
authorship(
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
`get_results(x, analysis = "trends")` takes the main table of one; with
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
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
[`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md),
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
for the other subjects.

Other subjects:
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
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
found <- authorship(papers)
#> authorship_turnover: 2018, 2022: too close to the ends of the data to tell the classes apart; they are NA
found
#> authorship(): 3 analyses
#>   trends         12 rows
#>   collaboration  6 rows
#>   turnover       5 rows
#> Take a table with get_results(x, analysis = "trends")
get_results(found, analysis = "trends")
#>        section  set                   indicator
#>           Size core                     authors
#>           Size core          first_time_authors
#>   Productivity core           papers_per_author
#>  Concentration core           one_paper_authors
#>  Concentration core              lotka_exponent
#>          Flows core                 continuants
#>          Teams core           authors_per_paper
#>          Teams core              multi_authored
#>          Teams core   collaborative_coefficient
#>      Geography core international_collaboration
#>      Geography core         countries_per_paper
#>      Geography core                   countries
#>                                                         label  kind years
#>                                                       Authors count     5
#>             First-time authors, percent of the year's authors share     4
#>                                             Papers per author index     5
#>                    Authors with one paper in 5 years, percent share     1
#>            Lotka exponent of the papers per author in 5 years index     1
#>  Continuants (papers before and later), percent of the yea... share     0
#>                                             Authors per paper  mean     5
#>                                Multi-authored papers, percent share     5
#>                                     Collaborative coefficient  mean     5
#>             Papers with authors in several countries, percent share     5
#>                                           Countries per paper  mean     5
#>                                      Countries with an author count     5
#>  first_year last_year     first      last slope slope_low slope_high intercept
#>        2018      2022  4.000000  4.000000     0         0          0      4.00
#>        2019      2022  0.000000  0.000000     0         0          0      0.00
#>        2018      2022  1.000000  1.000000     0         0          0      1.00
#>        2022      2022  0.000000  0.000000    NA        NA         NA        NA
#>        2022      2022  1.405718  1.405718    NA        NA         NA        NA
#>          NA        NA        NA        NA    NA        NA         NA        NA
#>        2018      2022  1.500000  1.500000     0         0          0      1.50
#>        2018      2022 50.000000 50.000000     0         0          0     50.00
#>        2018      2022  0.250000  0.250000     0         0          0      0.25
#>        2018      2022 25.000000 25.000000     0         0          0     25.00
#>        2018      2022  1.250000  1.250000     0         0          0      1.25
#>        2018      2022  3.000000  3.000000     0         0          0      3.00
#>  tau p_value exact serial_ratio serial_p          trend holds
#>    0       1 FALSE           NA       NA no trend shown    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>   NA      NA    NA           NA       NA           <NA>    NA
#>   NA      NA    NA           NA       NA           <NA>    NA
#>   NA      NA    NA           NA       NA           <NA>    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>    0       1 FALSE           NA       NA no trend shown    NA
#>                                                        source
#>                       Price (1963); Bettencourt et al. (2008)
#>              Price & Gursey (1975); Bettencourt et al. (2008)
#>   Persson, Glanzel & Danell (2004); Plume & van Weijen (2014)
#>                 Lotka (1926); Valderrama-Zurian et al. (2017)
#>                Lotka (1926); Clauset, Shalizi & Newman (2009)
#>                                         Price & Gursey (1975)
#>                    Lawani (1986); Wuchty, Jones & Uzzi (2007)
#>               Subramanyam (1983); Wuchty, Jones & Uzzi (2007)
#>                             Ajiferuke, Burrell & Tague (1988)
#>  Luukkonen, Persson & Sivertsen (1992); Lariviere et al. (...
#>                                       Lariviere et al. (2015)
#>                                   Leydesdorff & Wagner (2008)
# One analysis, with its figure
authorship(papers, analysis = "trends", plot = TRUE)

#> Author status, 2018 to 2022: 12 indicators over 5 years; 0 rising, 0 falling, 9 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Size
#>                                                                                           2018            2022  change a year (95% interval)  p      trend
#>   Authors                                                                                    4               4                    0 (0 to 0)  1.000  no trend shown
#>   First-time authors, percent of the year's authors                     0 of 4 (0.0%), in 2019   0 of 4 (0.0%)                    0 (0 to 0)  1.000  no trend shown
#> 
#> Productivity
#>                                                                                           2018            2022  change a year (95% interval)  p      trend
#>   Papers per author                                                                       1.00            1.00                    0 (0 to 0)  1.000  no trend shown
#> 
#> Concentration
#>                                                                                           2018            2022  change a year (95% interval)  p      trend
#>   Authors with one paper in 5 years, percent                            0 of 4 (0.0%), in 2022   0 of 4 (0.0%)                                       too few years
#>   Lotka exponent of the papers per author in 5 years                             1.41, in 2022            1.41                                       too few years
#> 
#> Flows
#>                                                                                           2018            2022  change a year (95% interval)  p      trend
#>   Continuants (papers before and later), percent of the year's authors                                                                               too few years
#> 
#> Teams
#>                                                                                           2018            2022  change a year (95% interval)  p      trend
#>   Authors per paper                                                                       1.50            1.50                    0 (0 to 0)  1.000  no trend shown
#>   Multi-authored papers, percent                                                2 of 4 (50.0%)  2 of 4 (50.0%)                    0 (0 to 0)  1.000  no trend shown
#>   Collaborative coefficient                                                               0.25            0.25                    0 (0 to 0)  1.000  no trend shown
#> 
#> Geography
#>                                                                                           2018            2022  change a year (95% interval)  p      trend
#>   Papers with authors in several countries, percent                             1 of 4 (25.0%)  1 of 4 (25.0%)                    0 (0 to 0)  1.000  no trend shown
#>   Countries per paper                                                                     1.25            1.25                    0 (0 to 0)  1.000  no trend shown
#>   Countries with an author                                                                   3               3                    0 (0 to 0)  1.000  no trend shown
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares"), get_results(x, "authors"), get_results(x, "cohorts").
# Every core analysis, each with its figure
authorship(papers, plot = TRUE)
#> authorship_turnover: 2018, 2022: too close to the ends of the data to tell the classes apart; they are NA



#> authorship(): 3 analyses
#>   trends         12 rows
#>   collaboration  6 rows
#>   turnover       5 rows
#> Take a table with get_results(x, analysis = "trends")
```
