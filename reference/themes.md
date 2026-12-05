# themes(): the analyses of the themes of a field

`themes()` runs the analyses of the themes of a field: the groups of
keywords used together, how central and how developed each is, and how
they follow one another. Called with the data alone it runs the core
analyses and returns them together; `analysis = "all"` runs every one,
and the name of one analysis runs that one with its own arguments.

Every analysis is also a function of its own:
`themes(data, analysis = "map")` is `theme_map(data)`.

|  |  |  |  |
|----|----|----|----|
| `analysis` | Run by | Its function | What it gives |
| `"map"` | `"core"`, `"all"` | [`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md) | The thematic map: the themes by centrality and density. |
| `"structure"` | `"all"` | [`theme_structure()`](https://pak.dynasite.org/scientometrics/reference/theme_structure.md) | The terms mapped on a plane and clustered. |
| `"evolution"` | `"all"` | [`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md) | The themes of successive periods and the links between them. |

## Usage

``` r
themes(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...)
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

  Whether to draw as well: `FALSE` (the default), `TRUE` for the default
  figure of each analysis that has one, or the kind of a figure (such as
  `"bands"`) when one analysis is named.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open. Given to
  every analysis asked for that has it; a message names those that have
  not. Default `NULL`: every paper.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted. Given as `span` is. Default `NULL`: none.

- ...:

  With one analysis named: the arguments of its function. With several:
  arguments they share, each given to every analysis asked for that has
  it. `n` goes to all of them: how many entries an analysis returns or
  follows and, for one that returns no ranking, how many rows of its
  tables are shown (a whole number of 1 or more, or `Inf` or `"all"`). A
  filter such as `span` or `remove` goes to the analyses that have it,
  and a message names those that have not.

## Value

With one analysis named: the result of its function. Otherwise a
`scientometrics_bundle`, a list of results named by their analysis.
Printing it lists the analyses and their rows.
`get_results(x, analysis = "map")` takes the main table of one; with
`table`, another of its tables. An analysis the data cannot support is
left out, and printing the bundle names it with the reason.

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
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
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
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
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
found <- themes(papers)
#> theme_map: 3 words in 1 clusters; 0 words with fewer than 2 papers are left out of the measures
found
#> themes(): 1 analysis
#>   map            1 rows
#> Take a table with get_results(x, analysis = "map")
get_results(found, analysis = "map")
#>  cluster name label words frequency centrality  density rank_centrality
#>        1   AI    AI     3        24          0 1.833333               1
#>  rank_density              quadrant seed_stability
#>             1 emerging or declining              1
# One analysis, with its figure
themes(papers, analysis = "map", plot = TRUE)
#> theme_map: 3 words in 1 clusters; 0 words with fewer than 2 papers are left out of the measures

#> Thematic map of keywords: 1 themes, words with 2 papers or more
#>  cluster name label words frequency centrality density rank_centrality
#>        1   AI    AI     3        24          0   1.833               1
#>  rank_density              quadrant seed_stability
#>             1 emerging or declining              1
#> 
#> words:
#>  word cluster name papers share_of_cluster pagerank score kept
#>    AI       1   AI     10           0.4167   0.4865 45.16 TRUE
#>  MOOC       1   AI     10           0.4167   0.3601 38.84 TRUE
#>   LMS       1   AI      4           0.1667   0.1534 16.00 TRUE
#> 
#> links:
#>  from   to weight count from_cluster to_cluster kept within
#>    AI MOOC  0.030     3            1          1 TRUE   TRUE
#>    AI  LMS  0.025     1            1          1 TRUE   TRUE
#> 
#> papers:
#>  paper label doi year citations terms pagerank cluster name share
#>      1    NA  NA 2018        12     1   0.3601       1   AI     1
#>      2    NA  NA 2018         3     1   0.3601       1   AI     1
#>      3    NA  NA 2018         0     1   0.3601       1   AI     1
#>      4    NA  NA 2018         7     1   0.3601       1   AI     1
#>      5    NA  NA 2019         9     2   0.8466       1   AI     1
#>      6    NA  NA 2019         1     1   0.3601       1   AI     1
#>      7    NA  NA 2019         4     1   0.3601       1   AI     1
#>      8    NA  NA 2019         0     1   0.1534       1   AI     1
#>      9    NA  NA 2020         6     2   0.8466       1   AI     1
#>     10    NA  NA 2020         2     1   0.4865       1   AI     1
#>     11    NA  NA 2020         8     1   0.3601       1   AI     1
#>     12    NA  NA 2020         1     1   0.1534       1   AI     1
#>     13    NA  NA 2021         5     1   0.4865       1   AI     1
#>     14    NA  NA 2021         0     2   0.8466       1   AI     1
#>     15    NA  NA 2021         3     1   0.4865       1   AI     1
#>     16    NA  NA 2021         2     1   0.1534       1   AI     1
#>     17    NA  NA 2022         1     1   0.4865       1   AI     1
#>     18    NA  NA 2022         0     1   0.4865       1   AI     1
#>     19    NA  NA 2022         2     1   0.4865       1   AI     1
#>     20    NA  NA 2022         0     2   0.6399       1   AI     1
#> 
#> shares:
#>  paper cluster name share
#>      1       1   AI     1
#>      2       1   AI     1
#>      3       1   AI     1
#>      4       1   AI     1
#>      5       1   AI     1
#>      6       1   AI     1
#>      7       1   AI     1
#>      8       1   AI     1
#>      9       1   AI     1
#>     10       1   AI     1
#>     11       1   AI     1
#>     12       1   AI     1
#>     13       1   AI     1
#>     14       1   AI     1
#>     15       1   AI     1
#>     16       1   AI     1
#>     17       1   AI     1
#>     18       1   AI     1
#>     19       1   AI     1
#>     20       1   AI     1
#> 
#> stability:
#>  run seed clusters modularity adjusted_rand nmi  kept
#>    1 1234        1          0           NaN   1  TRUE
#>    2 1235        1          0           NaN   1 FALSE
#>    3 1236        1          0           NaN   1 FALSE
#>    4 1237        1          0           NaN   1 FALSE
#>    5 1238        1          0           NaN   1 FALSE
#>    6 1239        1          0           NaN   1 FALSE
#>    7 1240        1          0           NaN   1 FALSE
#>    8 1241        1          0           NaN   1 FALSE
#>    9 1242        1          0           NaN   1 FALSE
#>   10 1243        1          0           NaN   1 FALSE
# Every core analysis, each with its figure
themes(papers, plot = TRUE)
#> theme_map: 3 words in 1 clusters; 0 words with fewer than 2 papers are left out of the measures

#> themes(): 1 analysis
#>   map            1 rows
#> Take a table with get_results(x, analysis = "map")
```
