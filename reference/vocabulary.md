# vocabulary(): the analyses of the keywords of a field as a whole

`vocabulary()` runs the analyses of the keywords of a field as a whole:
how large the vocabulary is, how fast it renews itself and how
concentrated it is. Called with the data alone it runs the core analyses
and returns them together; `analysis = "all"` runs every one, and the
name of one analysis runs that one with its own arguments.

Every analysis is also a function of its own:
`vocabulary(data, analysis = "trends")` is `vocabulary_trends(data)`.

|  |  |  |  |
|----|----|----|----|
| `analysis` | Run by | Its function | What it gives |
| `"trends"` | `"core"`, `"all"` | [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md) | The vocabulary year by year: size, renewal and concentration, with tests of trend. |

## Usage

``` r
vocabulary(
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
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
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
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md)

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
found <- vocabulary(papers)
found
#> vocabulary(): 1 analysis
#>   trends         23 rows
#> Take a table with get_results(x, analysis = "trends")
get_results(found, analysis = "trends")
#>        section                         indicator
#>           Size                          keywords
#>           Size                keywords_per_paper
#>           Size              papers_with_keywords
#>           Size                  type_token_ratio
#>           Size                 rarefied_keywords
#>   Distribution               single_use_keywords
#>   Distribution                     zipf_exponent
#>  Concentration                              gini
#>  Concentration                       repeat_rate
#>  Concentration                         consensus
#>  Concentration                 keyword_diversity
#>  Concentration               keyword_diversity_2
#>     Continuity                      new_keywords
#>     Continuity keywords_not_used_the_year_before
#>     Continuity                 keyword_stability
#>     Continuity                   rapid_discovery
#>     Continuity                    core_stability
#>     Continuity                        divergence
#>        Network                             pairs
#>        Network                 pairs_per_keyword
#>        Network                           density
#>        Network                 largest_component
#>        Network                         new_pairs
#>                                                         label  kind years
#>                    Distinct keywords (size of the vocabulary) count     5
#>                                            Keywords per paper  mean     5
#>                                 Papers with keywords, percent share     5
#>                  Distinct keywords per use (type-token ratio) index     5
#>             Distinct keywords expected in 4 papers (rarefied) index     5
#>  Keywords used in one paper only, percent of the year's ke... share     5
#>                      Zipf exponent of the keyword frequencies index     3
#>                   Gini coefficient of the keyword frequencies index     5
#>                             Repeat rate (Simpson, Herfindahl) index     5
#>                Consensus (1 - entropy over its largest value) index     4
#>  Effective number of keywords (Hill 1, exp of Shannon's en... index     5
#>  Effective number of keywords (Hill 2, inverse of the repe... index     5
#>     Keywords new to the field, percent of the year's keywords share     4
#>  Keywords not used the year before, percent of the year's ... share     4
#>        Keywords shared with the year before (stability index) index     4
#>  Rapid discovery (1 - cosine of the keywords present, year... index     4
#>  Stability of the core (cosine of the keyword frequencies,... index     4
#>      Divergence from the year before (Jensen-Shannon, 0 to 1) index     4
#>                       Pairs of keywords used together (links) count     5
#>                            Links per keyword (average degree) index     5
#>                                Density of the keyword network index     4
#>                    Keywords in the largest component, percent index     4
#>           Pairs new to the field, percent of the year's pairs share     4
#>  first_year last_year       first        last         slope    slope_low
#>        2018      2022   1.0000000   2.0000000   0.000000000   -1.0000000
#>        2018      2022   1.0000000   1.2500000   0.000000000    0.0000000
#>        2018      2022 100.0000000 100.0000000   0.000000000    0.0000000
#>        2018      2022   0.2500000   0.4000000   0.000000000   -0.2000000
#>        2018      2022   1.0000000   2.0000000   0.000000000   -1.0000000
#>        2018      2022   0.0000000  50.0000000  10.416666667  -33.3333333
#>        2019      2021   1.0629900   1.0629900            NA           NA
#>        2018      2022   0.0000000   0.3000000   0.070833333   -0.1333333
#>        2018      2022   1.0000000   0.6800000  -0.040000000   -0.5600000
#>        2019      2022   0.1350265   0.2780719   0.071469003   -0.0952562
#>        2018      2022   1.0000000   1.6493849   0.081173111   -0.9370244
#>        2018      2022   1.0000000   1.4705882   0.058823529   -0.8021390
#>        2019      2022  66.6666667   0.0000000 -11.111111111  -66.6666667
#>        2019      2022  66.6666667   0.0000000 -11.111111111  -66.6666667
#>        2019      2022   0.3333333   0.6666667   0.055555556   -0.3333333
#>        2019      2022   0.4226497   0.1835034  -0.039857719   -0.4226497
#>        2019      2022   0.9045340   0.9506542   0.007686686    0.0000000
#>        2019      2022   0.2364528   0.1103403  -0.021018749   -0.1974168
#>        2018      2022   0.0000000   1.0000000   0.000000000    0.0000000
#>        2018      2022   0.0000000   1.0000000   0.194444444    0.0000000
#>        2019      2022   0.3333333   1.0000000   0.111111111    0.0000000
#>        2019      2022  66.6666667 100.0000000   5.555555556    0.0000000
#>        2019      2022 100.0000000 100.0000000   0.000000000 -100.0000000
#>    slope_high    intercept        tau    p_value exact serial_ratio   serial_p
#>    2.00000000      3.00000  0.1195229 1.00000000 FALSE            1 1.00000000
#>    0.12500000      1.25000  0.6324555 0.28884437 FALSE            1 0.28884437
#>    0.00000000    100.00000  0.0000000 1.00000000 FALSE           NA         NA
#>    0.35000000      0.60000  0.1195229 1.00000000 FALSE            1 1.00000000
#>    2.00000000      3.00000  0.1195229 1.00000000 FALSE            1 1.00000000
#>   66.66666667 -21008.33333  0.3162278 0.61335436 FALSE            1 0.61335436
#>            NA           NA         NA         NA    NA           NA         NA
#>    0.26666667   -142.92500  0.7378648 0.12955135 FALSE            1 0.12955135
#>    0.24000000     81.28000  0.0000000 1.00000000  TRUE            1 1.00000000
#>    0.14304543   -144.26804  0.5477226 0.47010076 FALSE            1 0.47010076
#>    1.58640929   -161.46445  0.1054093 1.00000000 FALSE            1 1.00000000
#>    1.27272727   -116.60963  0.0000000 1.00000000  TRUE            1 1.00000000
#>    0.00000000  22461.11111 -0.7071068 0.37109337 FALSE            1 0.37109337
#>    0.00000000  22461.11111 -0.7071068 0.37109337 FALSE            1 0.37109337
#>    0.66666667   -111.47222  0.1825742 1.00000000 FALSE            1 1.00000000
#>    0.18350342     80.66413 -0.1825742 1.00000000 FALSE            1 1.00000000
#>    0.04612012    -14.61873  0.7071068 0.37109337 FALSE            1 0.37109337
#>    0.07130435     42.56409 -0.1825742 1.00000000 FALSE            1 1.00000000
#>    0.50000000      1.00000  0.6324555 0.28884437 FALSE            1 0.28884437
#>    0.66666667   -392.16667  0.8366600 0.09609233 FALSE            1 0.09609233
#>    0.66666667   -224.05556  0.7071068 0.37109337 FALSE            1 0.37109337
#>   33.33333333 -11152.77778  0.7071068 0.37109337 FALSE            1 0.37109337
#>  100.00000000     50.00000  0.0000000 1.00000000 FALSE            1 1.00000000
#>           trend holds
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>            <NA>    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>  no trend shown    NA
#>                                                        source
#>                       Zhang et al. (2008); Cobo et al. (2011)
#>                Fire & Guestrin (2019); Gonzalez et al. (2018)
#>                                        Fire & Guestrin (2019)
#>                                          Berube et al. (2018)
#>  Hurlbert (1971); Colwell, Mao & Chang (2004), as the fixe...
#>                                           Zhang et al. (2008)
#>                   Zhang et al. (2008); Isenberg et al. (2017)
#>                                   Leydesdorff & Rafols (2011)
#>                               Simpson (1949); Rousseau (2018)
#>                               Evans, Gomez & McFarland (2016)
#>                      Shannon (1948); Hill (1973); Jost (2006)
#>                     Hill (1973); Jost (2006); Rousseau (2018)
#>                        Bentley (2008); Gonzalez et al. (2018)
#>                                            Cobo et al. (2011)
#>  Small (1977); Braam, Moed & van Raan (1991); Cobo et al. ...
#>                               Evans, Gomez & McFarland (2016)
#>                               Evans, Gomez & McFarland (2016)
#>                               Hall, Jurafsky & Manning (2008)
#>                                   Radhakrishnan et al. (2017)
#>                                   Radhakrishnan et al. (2017)
#>                                     Uddin, Khan & Baur (2015)
#>  Bettencourt, Kaiser & Kaur (2009), who follow it in co-au...
#>                 Boudreau et al. (2016); Hofstra et al. (2020)
# One analysis, with its figure
vocabulary(papers, analysis = "trends", plot = TRUE)

#> Keyword status, 2018 to 2022: 23 indicators over 5 years; 0 rising, 0 falling, 22 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Size
#>                                                                                                2018             2022  change a year (95% interval)  p      trend
#>   Distinct keywords (size of the vocabulary)                                                      1                2                   0 (-1 to 2)  1.000  no trend shown
#>   Keywords per paper                                                                           1.00             1.25                0 (0 to 0.125)  0.289  no trend shown
#>   Papers with keywords, percent                                                     4 of 4 (100.0%)  4 of 4 (100.0%)                    0 (0 to 0)  1.000  no trend shown
#>   Distinct keywords per use (type-token ratio)                                                 0.25             0.40              0 (-0.2 to 0.35)  1.000  no trend shown
#>   Distinct keywords expected in 4 papers (rarefied)                                            1.00             2.00                   0 (-1 to 2)  1.000  no trend shown
#> 
#> Distribution
#>                                                                                                2018             2022  change a year (95% interval)  p      trend
#>   Keywords used in one paper only, percent of the year's keywords                     0 of 1 (0.0%)   1 of 2 (50.0%)         +10.4 (-33.3 to 66.7)  0.613  no trend shown
#>   Zipf exponent of the keyword frequencies                                            1.06, in 2019    1.06, in 2021                                       too few years
#> 
#> Concentration
#>                                                                                                2018             2022  change a year (95% interval)  p      trend
#>   Gini coefficient of the keyword frequencies                                                  0.00             0.30     +0.0708 (-0.133 to 0.267)  0.130  no trend shown
#>   Repeat rate (Simpson, Herfindahl)                                                            1.00             0.68         -0.04 (-0.56 to 0.24)  1.000  no trend shown
#>   Consensus (1 - entropy over its largest value)                                      0.14, in 2019             0.28    +0.0715 (-0.0953 to 0.143)  0.470  no trend shown
#>   Effective number of keywords (Hill 1, exp of Shannon's entropy)                              1.00             1.65      +0.0812 (-0.937 to 1.59)  1.000  no trend shown
#>   Effective number of keywords (Hill 2, inverse of the repeat rate)                            1.00             1.47      +0.0588 (-0.802 to 1.27)  1.000  no trend shown
#> 
#> Continuity
#>                                                                                                2018             2022  change a year (95% interval)  p      trend
#>   Keywords new to the field, percent of the year's keywords                 2 of 3 (66.7%), in 2019    0 of 2 (0.0%)            -11.1 (-66.7 to 0)  0.371  no trend shown
#>   Keywords not used the year before, percent of the year's keywords         2 of 3 (66.7%), in 2019    0 of 2 (0.0%)            -11.1 (-66.7 to 0)  0.371  no trend shown
#>   Keywords shared with the year before (stability index)                              0.33, in 2019             0.67     +0.0556 (-0.333 to 0.667)  1.000  no trend shown
#>   Rapid discovery (1 - cosine of the keywords present, year on year)                  0.42, in 2019             0.18     -0.0399 (-0.423 to 0.184)  1.000  no trend shown
#>   Stability of the core (cosine of the keyword frequencies, year on year)             0.90, in 2019             0.95        +0.00769 (0 to 0.0461)  0.371  no trend shown
#>   Divergence from the year before (Jensen-Shannon, 0 to 1)                            0.24, in 2019             0.11     -0.021 (-0.197 to 0.0713)  1.000  no trend shown
#> 
#> Network
#>                                                                                                2018             2022  change a year (95% interval)  p      trend
#>   Pairs of keywords used together (links)                                                         0                1                  0 (0 to 0.5)  0.289  no trend shown
#>   Links per keyword (average degree)                                                           0.00             1.00           +0.194 (0 to 0.667)  0.096  no trend shown
#>   Density of the keyword network                                                      0.33, in 2019             1.00           +0.111 (0 to 0.667)  0.371  no trend shown
#>   Keywords in the largest component, percent                                         66.7%, in 2019           100.0%             +5.56 (0 to 33.3)  0.371  no trend shown
#>   Pairs new to the field, percent of the year's pairs                      1 of 1 (100.0%), in 2019  1 of 1 (100.0%)               0 (-100 to 100)  1.000  no trend shown
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares"), get_results(x, "keywords"), get_results(x, "survival").
# Every core analysis, each with its figure
vocabulary(papers, plot = TRUE)

#> vocabulary(): 1 analysis
#>   trends         23 rows
#> Take a table with get_results(x, analysis = "trends")
```
