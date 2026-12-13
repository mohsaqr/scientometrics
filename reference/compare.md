# Compare analyses between groups of papers

A comparison applies one analysis to several groups of papers. `compare`
is an argument of every subject function:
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
and
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md).

|  |  |
|----|----|
| `compare` | Groups |
| `"gender"` | Gender of the first author, female and male, from [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md). |
| `"gender_last"` | Gender of the last author. |
| `"north_south"` | Global South, Global North, and papers with authors in both. |
| A column, such as `"journal"`, `"country"`, `"type"` or `"year"` | The three values with most papers, or the values in `groups`. |
| `"origin"` | The corpora combined by [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md). |

## Usage

``` r
# S3 method for class 'scientometrics_comparison'
print(x, n = NULL, ...)

# S3 method for class 'scientometrics_comparison'
as.data.frame(
  x,
  row.names = NULL,
  optional = FALSE,
  ...,
  table = NULL,
  analysis = NULL
)

# S3 method for class 'scientometrics_comparison'
summary(object, ...)

# S3 method for class 'scientometrics_comparison'
plot(x, ...)

# S3 method for class 'scientometrics_comparison'
knit_print(x, options = list(), n = NULL, ...)
```

## Arguments

- x, object:

  Result of a subject function with `compare`.

- n:

  Number of rows printed of each table. Default `NULL`, the number set
  in the analysis.

- ...:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html),
  arguments of the figure, such as `type`, `measure` or `n`. Unused by
  the other methods.

- row.names, optional:

  Unused.

- table:

  Name of another table of the analysis. Default `NULL`, the main table.

- analysis:

  For [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) of
  a subject that ran several analyses: the analysis whose table is
  handed over, such as `"descriptives"`. Default `NULL`: the only
  analysis, when there is one.

- options:

  Chunk options, supplied by knitr.

## Value

A subject function with `compare` returns a `scientometrics_comparison`,
a list with the result of each group.

- [`print()`](https://rdrr.io/r/base/print.html): the result of each
  group; returns `x` invisibly.

- [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html): the
  main table of all groups as one data frame, with the first column
  `group`; for a subject that ran several analyses, the table of
  `analysis`.

- [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):
  the main table or another table of all groups, with the first column
  `group`.

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html): a
  `scientometrics_figures`, with one or more figures per group.

- [`summary()`](https://rdrr.io/r/base/summary.html): a data frame with
  one row per group: `group`, `papers` and `percent_papers`, the
  percentage of the papers within `span` and `drop`.

- [`knit_print()`](https://pak.dynasite.org/scientometrics/reference/knit_print.md):
  the tables of each group, for a document.

The first column is `compared` for tables with a column `group` of their
own. Groups with too few papers for the analysis, and analyses that
require the whole corpus, are omitted;
[`print()`](https://rdrr.io/r/base/print.html) lists them with the
reason.

## Groups

The argument `groups` selects values, such as
`groups = c("Finland", "Sweden")`. A named list combines several values
in one group, such as
`groups = list(early = 2007:2016, late = 2017:2026)`. Capitals are
ignored. The values for `"gender"` are `"female"`, `"male"` and
`"unassigned"`.

## Interpretation

- Each group is analysed as a separate corpus. A newcomer, for example,
  is an author without earlier papers in the group.

- Groups consist of papers. `authors(data, compare = "gender")`
  describes all authors of papers with a woman or a man as first author.
  Women and men are compared as authors with `gender = "compared"` in
  [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md),
  [`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
  and the analyses of
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md).

- Counts and the h-index increase with the number of papers. Groups of
  different size are compared by proportions, means and rates.

- The comparison is descriptive, without a significance test.

- A paper with several values, such as two countries, belongs to several
  groups.

- Percentiles, normalised citations, disruption and local citations
  refer to all papers of a corpus and are unavailable within groups.

## Global South and Global North

The Global North comprises the developed economies in the classification
of UNCTAD: Europe, Northern America, Israel, Japan, the Republic of
Korea, Australia and New Zealand. The Global South comprises all other
countries, including China, Singapore and Turkey. The classification of
UNCTAD serves statistical purposes and does not use the two names.
Papers are grouped by the countries of all authors. Other definitions
are specified with `compare = "country"` and `groups = list(...)`.

## Conditions

- Error `scientometrics_bad_input`: invalid `compare` or `groups`; a
  value or group without papers; fewer than two groups; only analyses
  that require the whole corpus; no group with enough papers for the
  analysis.

- Warning `scientometrics_no_figure`: a group or analysis without a
  figure.

- Message: number of papers in each group, in several groups and in
  none.

## See also

[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
for one group alone;
[`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)
for the teams and citations of papers led by women and by men, with
intervals.

## Examples

``` r
ct <- computational_thinking
south_north <- keywords(ct, analysis = "descriptives", compare = "north_south",
                        n = 5, remove = "computational thinking")
#> keywords(): compared by north_south: Global South 74 papers; Global North 653 papers; South and North 24 papers; 9 in none
#> Global South: describe: remove: 1 of 1 values found in keywords; 72 entries left out
#> Global North: describe: remove: 1 of 1 values found in keywords; 626 entries left out
#> South and North: describe: remove: 1 of 1 values found in keywords; 24 entries left out
south_north
#> keywords(): descriptives, compared by north_south
#> 
#> ---- Global South (74 papers) ----
#> Keywords: 5 of 354
#>  rank                             name papers percent_papers first_year
#>     1            programming education     25         33.784       2013
#>     2      junior high school students     10         13.514       2019
#>     3       computer science education      9         12.162       2013
#>     4 teacher professional development      8         10.811       2018
#>     5                    decomposition      7          9.459       2016
#>  last_year active_years authors citations citations_per_paper uncited_percent
#>       2024            8      67       651               26.04            12.0
#>       2024            5      25       377               37.70             0.0
#>       2021            7      33       372               41.33             0.0
#>       2026            7      29        80               10.00            12.5
#>       2025            6      19       316               45.14             0.0
#>  h_index percent_total cumulative_percent
#>       13         4.664              4.664
#>        9         1.866              6.530
#>        8         1.679              8.209
#>        4         1.493              9.701
#>        6         1.306             11.007
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
#> 
#> ---- Global North (653 papers) ----
#> Keywords: 5 of 2,046
#>  rank                             name papers percent_papers first_year
#>     1 teacher professional development    105         16.080       2010
#>     2       computer science education     97         14.855       2009
#>     3            programming education     96         14.701       2010
#>     4       elementary school students     54          8.270       2013
#>     5                          Scratch     44          6.738       2010
#>  last_year active_years authors citations citations_per_paper uncited_percent
#>       2026           16     336      3899               37.13          16.190
#>       2026           18     278      2621               27.02          13.402
#>       2026           15     251      3131               32.61           9.375
#>       2026           14     124      1141               21.13          14.815
#>       2026           14     124      1811               41.16           6.818
#>  h_index percent_total cumulative_percent
#>       30        2.2891              2.289
#>       27        2.1147              4.404
#>       28        2.0929              6.497
#>       16        1.1772              7.674
#>       20        0.9592              8.633
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
#> 
#> ---- South and North (24 papers) ----
#> Keywords: 5 of 143
#>  rank                       name papers percent_papers first_year last_year
#>     1      programming education      5          20.83       2016      2023
#>     2                abstraction      4          16.67       2016      2025
#>     2       algorithmic thinking      4          16.67       2023      2026
#>     2 computer science education      4          16.67       2020      2025
#>     2              decomposition      4          16.67       2020      2026
#>  active_years authors citations citations_per_paper uncited_percent h_index
#>             5      20       738              147.60              20       4
#>             4      12        53               13.25               0       2
#>             3      13        23                5.75              50       1
#>             3      14        50               12.50               0       3
#>             4      16        38                9.50              25       2
#>  percent_total cumulative_percent
#>          2.793              2.793
#>          2.235              5.028
#>          2.235              7.263
#>          2.235              9.497
#>          2.235             11.732
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
#> 
#> All groups in one table: get_results(x)
get_results(south_north)
#>            group rank                             name papers percent_papers
#>     Global South    1            programming education     25      33.783784
#>     Global South    2      junior high school students     10      13.513514
#>     Global South    3       computer science education      9      12.162162
#>     Global South    4 teacher professional development      8      10.810811
#>     Global South    5                    decomposition      7       9.459459
#>     Global North    1 teacher professional development    105      16.079632
#>     Global North    2       computer science education     97      14.854518
#>     Global North    3            programming education     96      14.701378
#>     Global North    4       elementary school students     54       8.269525
#>     Global North    5                          Scratch     44       6.738132
#>  South and North    1            programming education      5      20.833333
#>  South and North    2                      abstraction      4      16.666667
#>  South and North    2             algorithmic thinking      4      16.666667
#>  South and North    2       computer science education      4      16.666667
#>  South and North    2                    decomposition      4      16.666667
#>  first_year last_year active_years authors citations citations_per_paper
#>        2013      2024            8      67       651            26.04000
#>        2019      2024            5      25       377            37.70000
#>        2013      2021            7      33       372            41.33333
#>        2018      2026            7      29        80            10.00000
#>        2016      2025            6      19       316            45.14286
#>        2010      2026           16     336      3899            37.13333
#>        2009      2026           18     278      2621            27.02062
#>        2010      2026           15     251      3131            32.61458
#>        2013      2026           14     124      1141            21.12963
#>        2010      2026           14     124      1811            41.15909
#>        2016      2023            5      20       738           147.60000
#>        2016      2025            4      12        53            13.25000
#>        2023      2026            3      13        23             5.75000
#>        2020      2025            3      14        50            12.50000
#>        2020      2026            4      16        38             9.50000
#>  uncited_percent h_index percent_total cumulative_percent
#>        12.000000      13     4.6641791           4.664179
#>         0.000000       9     1.8656716           6.529851
#>         0.000000       8     1.6791045           8.208955
#>        12.500000       4     1.4925373           9.701493
#>         0.000000       6     1.3059701          11.007463
#>        16.190476      30     2.2890778           2.289078
#>        13.402062      27     2.1146719           4.403750
#>         9.375000      28     2.0928712           6.496621
#>        14.814815      16     1.1772400           7.673861
#>         6.818182      20     0.9592326           8.633094
#>        20.000000       4     2.7932961           2.793296
#>         0.000000       2     2.2346369           5.027933
#>        50.000000       1     2.2346369           7.262570
#>         0.000000       3     2.2346369           9.497207
#>        25.000000       2     2.2346369          11.731844
plot(south_north)



summary(south_north)
#>             group papers percent_papers
#> 1    Global South     74       9.736842
#> 2    Global North    653      85.921053
#> 3 South and North     24       3.157895
# Two countries, and two periods
authorship(ct, analysis = "collaboration", compare = "country", groups = c("Finland", "Sweden"))
#> authorship(): compared by country: Finland 28 papers; Sweden 13 papers; 3 in more than one group; 722 in none
#> authorship(): collaboration, compared by country
#> 
#> ---- Finland (28 papers) ----
#> Collaboration: 67.9% of 28 papers multi-authored, 3.18 authors per paper
#>  period papers single_authored multi_authored authors authors_per_paper
#>     all     28               9             19      72             3.179
#>    2010      1               1              0       1             1.000
#>    2015      2               0              2       5             2.500
#>    2017      2               0              2       7             3.500
#>    2018      3               3              0       3             1.000
#>    2019      2               0              2       6             3.000
#>    2020      2               0              2      17             8.500
#>    2021      5               1              4      13             3.000
#>    2022      1               1              0       1             1.000
#>    2023      3               2              1       5             1.667
#>    2024      1               0              1       6             6.000
#>    2025      2               0              2       9             4.500
#>    2026      4               1              3      14             3.500
#>  degree_of_collaboration collaboration_index collaboration_coefficient
#>                   0.6786               3.368                    0.4818
#>                   0.0000                  NA                    0.0000
#>                   1.0000               2.500                    0.5833
#>                   1.0000               3.500                    0.6500
#>                   0.0000                  NA                    0.0000
#>                   1.0000               3.000                    0.6250
#>                   1.0000               8.500                    0.8365
#>                   0.8000               3.000                    0.5500
#>                   0.0000                  NA                    0.0000
#>                   0.3333               3.000                    0.2222
#>                   1.0000               6.000                    0.8333
#>                   1.0000               4.500                    0.7750
#>                   0.7500               4.333                    0.5750
#>  modified_coefficient
#>                0.4886
#>                    NA
#>                0.7292
#>                0.7583
#>                0.0000
#>                0.7500
#>                0.8888
#>                0.5958
#>                    NA
#>                0.2778
#>                1.0000
#>                0.8719
#>                0.6192
#> 
#> ---- Sweden (13 papers) ----
#> Collaboration: 76.9% of 13 papers multi-authored, 2.77 authors per paper
#>  period papers single_authored multi_authored authors authors_per_paper
#>     all     13               3             10      27             2.769
#>    2014      1               0              1       2             2.000
#>    2016      1               0              1       2             2.000
#>    2017      3               2              1       7             2.333
#>    2018      1               0              1       2             2.000
#>    2020      2               0              2       5             3.500
#>    2021      2               0              2       7             4.000
#>    2025      1               0              1       4             4.000
#>    2026      2               1              1       4             2.000
#>  degree_of_collaboration collaboration_index collaboration_coefficient
#>                   0.7692                 2.4                    0.5103
#>                   1.0000                 2.0                    0.5000
#>                   1.0000                 2.0                    0.5000
#>                   0.3333                 5.0                    0.2667
#>                   1.0000                 2.0                    0.5000
#>                   1.0000                 2.5                    0.7083
#>                   1.0000                 3.5                    0.7500
#>                   1.0000                 4.0                    0.7500
#>                   0.5000                 3.0                    0.3333
#>  modified_coefficient
#>                0.5299
#>                1.0000
#>                1.0000
#>                0.3111
#>                1.0000
#>                0.8854
#>                0.8750
#>                1.0000
#>                0.4444
#> 
#> All groups in one table: get_results(x)
sources(ct, analysis = "descriptives", compare = "year",
        groups = list(early = 2007:2016, late = 2017:2026))
#> sources(): compared by year: early 151 papers; late 609 papers
#> sources(): descriptives, compared by year
#> 
#> ---- early (151 papers) ----
#> Sources: 9 of 9
#>  rank                                                         name papers
#>     1 ACM Technical Symposium on Computer Science Education (SI...     73
#>     2 ACM Conference on Innovation and Technology in Computer S...     27
#>     3        Workshop in Primary and Secondary Computing Education     21
#>     4 ACM Conference on International Computing Education Resea...     12
#>     5                      ACM Transactions on Computing Education      5
#>     5 Koli Calling International Conference on Computing Educat...      5
#>     7                                   Computer Science Education      4
#>     8                                     Informatics in Education      3
#>     9                  Australasian Computing Education Conference      1
#>  percent_papers first_year last_year active_years authors citations
#>         48.3444       2007      2016            9     196      3776
#>         17.8808       2009      2016            8      78      1501
#>         13.9073       2012      2016            5      40      1233
#>          7.9470       2013      2016            4      20       546
#>          3.3113       2011      2015            3      26      1325
#>          3.3113       2013      2016            4      12       518
#>          2.6490       2010      2016            4       7       605
#>          1.9868       2014      2016            3       9       305
#>          0.6623       2015      2015            1       5         8
#>  citations_per_paper uncited_percent h_index percent_total cumulative_percent
#>                51.73           9.589      33       48.3444              48.34
#>                55.59           3.704      17       17.8808              66.23
#>                58.71           0.000      14       13.9073              80.13
#>                45.50           0.000       7        7.9470              88.08
#>               265.00           0.000       5        3.3113              91.39
#>               103.60           0.000       5        3.3113              94.70
#>               151.25           0.000       4        2.6490              97.35
#>               101.67           0.000       3        1.9868              99.34
#>                 8.00           0.000       1        0.6623             100.00
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
#> 
#> ---- late (609 papers) ----
#> Sources: 11 of 11
#>  rank                                                         name papers
#>     1 ACM Technical Symposium on Computer Science Education (SI...    208
#>     2 ACM Conference on Innovation and Technology in Computer S...     81
#>     3                                     Informatics in Education     60
#>     4                                   Computer Science Education     57
#>     5        Workshop in Primary and Secondary Computing Education     46
#>     6 Koli Calling International Conference on Computing Educat...     39
#>     7 ACM Conference on International Computing Education Resea...     37
#>     8                      ACM Transactions on Computing Education     35
#>     9 International Journal of Computer Science Education in Sc...     33
#>    10           ACM Global Computing Education Conference (CompEd)     10
#>    11                  Australasian Computing Education Conference      3
#>  percent_papers first_year last_year active_years authors citations
#>         34.1544       2017      2026           10     620      3363
#>         13.3005       2017      2026           10     233       879
#>          9.8522       2017      2026           10     153      2241
#>          9.3596       2017      2026            9     195      1551
#>          7.5534       2017      2026            9     150       977
#>          6.4039       2017      2026           10      92       589
#>          6.0755       2017      2026            9      99       516
#>          5.7471       2017      2026            8     122      1131
#>          5.4187       2017      2024            8      99       873
#>          1.6420       2019      2023            2      34        75
#>          0.4926       2020      2022            3      10        79
#>  citations_per_paper uncited_percent h_index percent_total cumulative_percent
#>                16.17          17.788      28       34.1544              34.15
#>                10.85          19.753      14       13.3005              47.45
#>                37.35           3.333      27        9.8522              57.31
#>                27.21          15.789      21        9.3596              66.67
#>                21.24          17.391      12        7.5534              74.22
#>                15.10          23.077      13        6.4039              80.62
#>                13.95          24.324      10        6.0755              86.70
#>                32.31          20.000      17        5.7471              92.45
#>                26.45           6.061      15        5.4187              97.87
#>                 7.50          10.000       6        1.6420              99.51
#>                26.33           0.000       3        0.4926             100.00
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
#> 
#> All groups in one table: get_results(x)
```
