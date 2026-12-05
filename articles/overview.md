# An overview of a corpus

A study of a literature begins with one page that says what the corpus
holds: how many papers, over which years, written by whom, published
where, about what, and cited how often. The later chapters take each of
these subjects in turn. This chapter is the page before them: one call
that describes the corpus and names the leading sources, authors,
institutions, countries and keywords, with one figure for all of them.

The call is
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).
It runs the description of the corpus and of each field of the
bibliography, and returns them together. Printed, it is an overview;
every table behind the overview is kept and can be asked for.

\
`overview`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``)``        ``# the corpus and every field, together`\
`overview``                                 ``# the overview`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``)``                           ``# its figures`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``overview``, ``"authors"``)``             ``# one part, in full`\
[`print`](https://rdrr.io/r/base/print.html)`(``overview``, detailed ``=`` ``TRUE``)``         ``# every table, in full`

| Argument | What it says | Default |
|----|----|----|
| `data` | The papers, one row per paper |  |
| `fields` | The fields described, such as `c("sources", "authors")` | every field the data has |
| `n` | The entries each ranking holds | 20 |
| `span`, `drop` | The first and last year read, and years left out | every year |
| `every` | Tables for each period of this many years as well | none |
| `references` | Whether the cited references are counted (the slow part) | `TRUE` |
| `cited` | The references read apart by [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md), for a large corpus | in the data |
| `cores` | The processes the analyses are run on | 1 |

## Data

The data are `computational_thinking`, the bibliography that ships with
the package: the papers with “computational thinking” in their title or
abstract in the venues of computing education research, taken from
OpenAlex. The chapter on describing a field says how it was built and
what its limits are.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## The overview

\
`overview`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``)`

Printed, the overview has two halves. The first is the summary of the
corpus, in sections: its size and years, its growth with a confidence
interval, its authors and their collaboration, its content, its
citations, its references, and how complete each field of the data is.
The second names the leading papers and entries, one line each. A paper
is given with its citations, in all and per year since it was published.
An entry of a field is given with its papers, the share of the corpus
they are, the citations of those papers and the h-index of the entry.

`n` in [`print()`](https://rdrr.io/r/base/print.html) says how many
lines each ranking is given. Without it every entry the overview holds
is printed, 20 of each field by default.

\
[`print`](https://rdrr.io/r/base/print.html)`(``overview``, n ``=`` ``5``)`\
`#> Analysis of 760 papers`\
`#> `\
`#> 760 papers, 2007 to 2026`\
`#> `\
`#> Corpus`\
`#>   Papers                                                   760`\
`#>   First year                                              2007`\
`#>   Last year                                               2026`\
`#>   Years with papers                                         19`\
`#>   Median year                                             2021`\
`#>   Peak year                                               2021`\
`#>   Papers in the peak year                                   72  9.5%`\
`#>   Sources                                                   11`\
`#>   Type: Conference-paper                                   559  73.6%`\
`#>   Type: Article                                            191  25.1%`\
`#>   Type: Review                                              10  1.3%`\
`#> `\
`#> Growth`\
`#>   Papers per year, median                                   33`\
`#>   Papers per year, mean                                     38`\
`#>   Growth per year, % (95% CI 8.3 to 15.9)                12.05`\
`#>   Doubling time, years (95% CI 4.7 to 8.7)                6.09`\
`#> `\
`#> Authors`\
`#>   Authors                                                1,756`\
`#>   Authors per paper, mean                                 3.56`\
`#>   Authors per paper, median                                  3`\
`#>   Largest team                                              17`\
`#>   Single-authored papers                                   123  16.2%`\
`#>   Authors with one paper                                 1,361  77.5%`\
`#> `\
`#> Collaboration`\
`#>   Countries (of all authors)                                56`\
`#>   Papers with a country                                    751  98.8%`\
`#>   Papers with authors in several countries                  76  10.1%`\
`#>   Institutions                                             516`\
`#> `\
`#> Content`\
`#>   Author keywords                                        2,286`\
`#>   Author keywords per paper that has them, mean           8.03`\
`#>   Papers without author keywords                             0  0.0%`\
`#> `\
`#> Citations`\
`#>   Citations                                             22,091`\
`#>   Citations per paper, mean                              29.07`\
`#>   Citations per paper, median                                9`\
`#>   Citations per paper per year since publication, mean    3.61`\
`#>   Uncited papers                                           108  14.2%`\
`#>   h-index of the corpus                                     72`\
`#>   Citations of the most cited 10% of papers             13,112  59.4%`\
`#> `\
`#> References`\
`#>   Cited references, distinct as written                 10,090`\
`#>   Papers without references                                 15  2.0%`\
`#> `\
`#> Completeness`\
`#>   Papers with authors                                      760  100.0%`\
`#>   Papers with a year                                       760  100.0%`\
`#>   Papers with a source                                     760  100.0%`\
`#>   Papers with a title                                      760  100.0%`\
`#>   Papers with an abstract                                  753  99.1%`\
`#>   Papers with author keywords                              760  100.0%`\
`#>   Papers with addresses                                    759  99.9%`\
`#>   Papers with a DOI                                        757  99.6%`\
`#>   Papers with references                                   745  98.0%`\
`#>   Papers with a citation count                             760  100.0%`\
`#> `\
`#> Most cited papers: 5 of 20                                  citations  per year`\
`#>   1 Aman Kumar Yadav, 2014, ACM Transactions on Computi...        914      70.3`\
`#>   2 Christian Puhlmann Brackmann, 2017, Workshop in Pri...        537      53.7`\
`#>   3 Shuchi Grover, 2015, Computer Science Education               535      44.6`\
`#>   4 Paul C. Denny, 2023, ACM Technical Symposium on Com...        497     124.2`\
`#>   5 Matti Tedre, 2016, Koli Calling International Confe...        452      41.1`\
`#> `\
`#> Sources: 5 of 11                                            papers     %  citations   h`\
`#>   1 ACM Technical Symposium on Computer Science Educati...     281  37.0      7,139  41`\
`#>   2 ACM Conference on Innovation and Technology in Comp...     108  14.2      2,380  22`\
`#>   3 Workshop in Primary and Secondary Computing Education       67   8.8      2,210  19`\
`#>   4 Informatics in Education                                    63   8.3      2,546  29`\
`#>   5 Computer Science Education                                  61   8.0      2,156  22`\
`#> `\
`#> Authors: 5 of 20         papers    %  citations   h`\
`#>   1 Alexander Repenning      20  2.6      1,571  15`\
`#>   2 Diana M. Franklin        18  2.4        495  13`\
`#>   3 Maya Israel              18  2.4        256   8`\
`#>   4 Tiffany M. Barnes        18  2.4        669  11`\
`#>   5 Aman Kumar Yadav         16  2.1      1,544   9`\
`#> `\
`#> Institutions: 5 of 20                papers    %  citations   h`\
`#>   1 University of Florida                32  4.2        462  12`\
`#>   2 North Carolina State University      25  3.3        726  11`\
`#>   3 Michigan State University            23  3.0        519  10`\
`#>   4 University of Colorado Boulder       21  2.8      1,513  17`\
`#>   5 University of Chicago                18  2.4        577  12`\
`#> `\
`#> Countries: 5 of 20      papers     %  citations   h`\
`#>   1 United States          390  51.3     11,710  53`\
`#>   2 Germany                 33   4.3        331  10`\
`#>   3 Turkey                  28   3.7        964  16`\
`#>   4 United Kingdom          28   3.7        830  12`\
`#>   5 Finland                 24   3.2        644  12`\
`#> `\
`#> Keywords: 5 of 20                     papers     %  citations   h`\
`#>   1 computational thinking               731  96.2     21,605  71`\
`#>   2 programming education                129  17.0      4,522  32`\
`#>   3 teacher professional development     118  15.5      4,049  31`\
`#>   4 computer science education           112  14.7      3,061  29`\
`#>   5 elementary school students            61   8.0      1,737  17`\
`#> `\
`#> Document types: 3 of 3      papers     %  citations   h`\
`#>   1 conference-paper           559  73.6     13,894  57`\
`#>   2 article                    191  25.1      7,755  45`\
`#>   3 review                      10   1.3        442   6`\
`#> `\
`#> Every table in full: print(x, detailed = TRUE). One part: summary(x, "authors"). Figures: plot(x). Parts: corpus, citations, sources, authors, institutions, countries, keywords, document_types`

The summary is read before any ranking. A corpus in which most papers
come from a few sources, or in which a large share of the papers lack a
field, is a corpus whose rankings need care: the completeness section
says which counts rest on all the papers and which on a part of them. In
these data every field is nearly complete. The keywords are those
OpenAlex assigns, so no paper is without them.

## The figures

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
overview as three figures: the papers of each year, the most cited
papers, and the leading entries of every field in one figure, a panel
for each field. `n` says how many papers and entries are drawn.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, n ``=`` ``10``)`

![](overview_files/figure-html/figures-1.png)![](overview_files/figure-html/figures-2.png)![](overview_files/figure-html/figures-3.png)

The panels have each their own scale: a bar is read against the other
bars of its panel, not against those of another field. A country holds
many more papers than an author does, and a shared scale would leave the
authors unreadable.

With `combined = FALSE` each field is a figure of its own, for a page or
a slide that takes one.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, combined ``=`` ``FALSE``, n ``=`` ``10``)`

![](overview_files/figure-html/apart-1.png)![](overview_files/figure-html/apart-2.png)![](overview_files/figure-html/apart-3.png)![](overview_files/figure-html/apart-4.png)![](overview_files/figure-html/apart-5.png)![](overview_files/figure-html/apart-6.png)![](overview_files/figure-html/apart-7.png)![](overview_files/figure-html/apart-8.png)

## One part in full

The overview shows the first table of each part.
[`summary()`](https://rdrr.io/r/base/summary.html) with the name of a
part prints all of its tables: for the authors, the ranking with every
column, the distribution of papers over authors, the concentration, the
thresholds, the h-index and Lotka’s law.

\
[`summary`](https://rdrr.io/r/base/summary.html)`(``overview``, ``"authors"``)`\
`#> Authors: 20 of 1,756`\
`#>  rank                     name papers percent_papers first_year last_year active_years citations`\
`#>     1      Alexander Repenning     20          2.632       2010      2026           12      1571`\
`#>     2        Diana M. Franklin     18          2.368       2014      2026            9       495`\
`#>     2              Maya Israel     18          2.368       2020      2026            7       256`\
`#>     2        Tiffany M. Barnes     18          2.368       2011      2026            9       669`\
`#>     5         Aman Kumar Yadav     16          2.105       2011      2026           10      1544`\
`#>     6          Veronica Catete     12          1.579       2014      2021            5       465`\
`#>     7    Ashok Ram Basawapatna     11          1.447       2010      2021            7       862`\
`#>     7       Jennifer L. Albert     11          1.447       2015      2026            9       248`\
`#>     7         Merijke Coenraad     11          1.447       2022      2026            5        66`\
`#>    10           Nicholas Lytle     10          1.316       2018      2020            3       448`\
`#>    11             Deepti Joshi      9          1.184       2019      2026            8       246`\
`#>    11               Eric Wiebe      9          1.184       2018      2022            5       298`\
`#>    11           Erik Barendsen      9          1.184       2013      2023            6       285`\
`#>    11               Jean Salac      9          1.184       2019      2023            4       158`\
`#>    11              Kyu Han Koh      9          1.184       2010      2015            6       916`\
`#>    11          Mark Warschauer      9          1.184       2021      2026            4       170`\
`#>    11             Robin Jocius      9          1.184       2019      2026            8       246`\
`#>    18             Amber Settle      8          1.053       2009      2017            6       479`\
`#>    18 Christina Gardner-McCune      8          1.053       2016      2024            5        65`\
`#>    18           Kyle M. Dunbar      8          1.053       2024      2026            3        25`\
`#>  citations_per_paper uncited_percent h_index`\
`#>               78.550           5.000      15`\
`#>               27.500           0.000      13`\
`#>               14.222          11.111       8`\
`#>               37.167           5.556      11`\
`#>               96.500          12.500       9`\
`#>               38.750           0.000       9`\
`#>               78.364           0.000       9`\
`#>               22.545          27.273       4`\
`#>                6.000          27.273       4`\
`#>               44.800           0.000       8`\
`#>               27.333          22.222       4`\
`#>               33.111           0.000       6`\
`#>               31.667           0.000       9`\
`#>               17.556           0.000       7`\
`#>              101.778           0.000       9`\
`#>               18.889           0.000       7`\
`#>               27.333          22.222       4`\
`#>               59.875           0.000       8`\
`#>                8.125          12.500       4`\
`#>                3.125          25.000       3`\
`#> `\
`#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)`\
`#> `\
`#> Top authors: 20 of 1,756, 2,702 appearances in 760 papers`\
`#>  rank                     name papers percent_papers percent_total cumulative_percent`\
`#>     1      Alexander Repenning     20          2.632        0.7402             0.7402`\
`#>     2        Diana M. Franklin     18          2.368        0.6662             1.4064`\
`#>     2              Maya Israel     18          2.368        0.6662             2.0725`\
`#>     2        Tiffany M. Barnes     18          2.368        0.6662             2.7387`\
`#>     5         Aman Kumar Yadav     16          2.105        0.5922             3.3309`\
`#>     6          Veronica Catete     12          1.579        0.4441             3.7750`\
`#>     7    Ashok Ram Basawapatna     11          1.447        0.4071             4.1821`\
`#>     7       Jennifer L. Albert     11          1.447        0.4071             4.5892`\
`#>     7         Merijke Coenraad     11          1.447        0.4071             4.9963`\
`#>    10           Nicholas Lytle     10          1.316        0.3701             5.3664`\
`#>    11             Deepti Joshi      9          1.184        0.3331             5.6995`\
`#>    11               Eric Wiebe      9          1.184        0.3331             6.0326`\
`#>    11           Erik Barendsen      9          1.184        0.3331             6.3657`\
`#>    11               Jean Salac      9          1.184        0.3331             6.6987`\
`#>    11              Kyu Han Koh      9          1.184        0.3331             7.0318`\
`#>    11          Mark Warschauer      9          1.184        0.3331             7.3649`\
`#>    11             Robin Jocius      9          1.184        0.3331             7.6980`\
`#>    18             Amber Settle      8          1.053        0.2961             7.9941`\
`#>    18 Christina Gardner-McCune      8          1.053        0.2961             8.2902`\
`#>    18           Kyle M. Dunbar      8          1.053        0.2961             8.5862`\
`#>  papers_fractional`\
`#>              7.567`\
`#>              3.631`\
`#>              4.113`\
`#>              3.023`\
`#>              3.933`\
`#>              1.805`\
`#>              3.200`\
`#>              1.775`\
`#>              2.552`\
`#>              1.481`\
`#>              1.298`\
`#>              1.341`\
`#>              2.117`\
`#>              2.826`\
`#>              2.233`\
`#>              1.879`\
`#>              1.298`\
`#>              2.210`\
`#>              2.400`\
`#>              1.543`\
`#> `\
`#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)`\
`#> `\
`#> Authors with at least n papers: 1,756 entries, 2,702 appearances`\
`#>  min_papers entries percent_entries papers percent_total`\
`#>           1    1756       100.00000   2702      100.0000`\
`#>           2     395        22.49431   1341       49.6299`\
`#>           5      74         4.21412    545       20.1702`\
`#>          10      10         0.56948    145        5.3664`\
`#>          20       1         0.05695     20        0.7402`\
`#>          50       0         0.00000      0        0.0000`\
`#>         100       0         0.00000      0        0.0000`\
`#> `\
`#> Concentration of authors: 1,756 entries, 2,702 appearances`\
`#>                   measure   value`\
`#>                   entries   1,756`\
`#>                    papers   2,702`\
`#>                      gini   0.305`\
`#>                       hhi 0.00114`\
`#>         effective_entries  876.45`\
`#>       top_1_percent_share    7.99`\
`#>       top_5_percent_share   22.24`\
`#>      top_10_percent_share   32.53`\
`#>          entries_for_half     405`\
`#>  percent_entries_for_half   23.06`\
`#> `\
`#> Papers per entry of authors: 1,756 entries, mean 1.54, median 1, maximum 20`\
`#>  value count  percent cumulative_percent`\
`#>      1  1361 77.50569              77.51`\
`#>      2   195 11.10478              88.61`\
`#>      3    98  5.58087              94.19`\
`#>      4    28  1.59453              95.79`\
`#>      5    29  1.65148              97.44`\
`#>      6    10  0.56948              98.01`\
`#>      7    12  0.68337              98.69`\
`#>      8     6  0.34169              99.03`\
`#>      9     7  0.39863              99.43`\
`#>     10     1  0.05695              99.49`\
`#>     11     3  0.17084              99.66`\
`#>     12     1  0.05695              99.72`\
`#>     16     1  0.05695              99.77`\
`#>     18     3  0.17084              99.94`\
`#>     20     1  0.05695             100.00`\
`#> `\
`#> summary:`\
`#>  measure value`\
`#>        n 1,756`\
`#>     mean  1.54`\
`#>       sd  1.54`\
`#>   median     1`\
`#>      q25     1`\
`#>      q75     1`\
`#>      p90     3`\
`#>      p99     8`\
`#>      max    20`\
`#> `\
`#> The 20 most frequent authors by year, 2007 to 2026`\
`#>  year                name papers percent rank citations_per_paper`\
`#>  2007 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2008 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2009 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2010 Alexander Repenning      2  11.765    1              263.00`\
`#>  2011 Alexander Repenning      1   9.091    2              203.00`\
`#>  2012 Alexander Repenning      1   9.091    1               81.00`\
`#>  2013 Alexander Repenning      4  15.385    1               58.50`\
`#>  2014 Alexander Repenning      2   8.000    1               34.50`\
`#>  2015 Alexander Repenning      3  11.538    1               92.67`\
`#>  2016 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2017 Alexander Repenning      1   2.500    2               54.00`\
`#>  2018 Alexander Repenning      1   2.222    4               93.00`\
`#>  2019 Alexander Repenning      1   1.408    9               13.00`\
`#>  2020 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2021 Alexander Repenning      2   2.778    4                8.00`\
`#>  2022 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2023 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2024 Alexander Repenning      1   1.515    4                4.00`\
`#>  2025 Alexander Repenning      0   0.000   NA                  NA`\
`#>  2026 Alexander Repenning      1   1.408    4                0.00`\
`#> ... 380 more rows; print(x, n = "all") shows every row, get_results(x, "trends") is the table`\
`#> `\
`#> tests:`\
`#>                      name papers first_year last_year first_percent last_percent   slope slope_low`\
`#>          Aman Kumar Yadav     16       2007      2026             0        2.817  0.1398    0.0000`\
`#>        Jennifer L. Albert     11       2007      2026             0        2.817  0.1263    0.0000`\
`#>              Deepti Joshi      9       2007      2026             0        1.408  0.1054    0.0000`\
`#>              Robin Jocius      9       2007      2026             0        1.408  0.1054    0.0000`\
`#>               Maya Israel     18       2007      2026             0        1.408  0.0939    0.0000`\
`#>              Amber Settle      8       2007      2026             0        0.000  0.0000   -0.7353`\
`#>     Ashok Ram Basawapatna     11       2007      2026             0        0.000  0.0000   -0.4525`\
`#>  Christina Gardner-McCune      8       2007      2026             0        0.000  0.0000    0.0000`\
`#>         Diana M. Franklin     18       2007      2026             0        1.408  0.0000    0.0000`\
`#>                Eric Wiebe      9       2007      2026             0        0.000  0.0000    0.0000`\
`#>            Erik Barendsen      9       2007      2026             0        0.000  0.0000    0.0000`\
`#>                Jean Salac      9       2007      2026             0        0.000  0.0000    0.0000`\
`#>            Kyle M. Dunbar      8       2007      2026             0        1.408  0.0000    0.0000`\
`#>               Kyu Han Koh      9       2007      2026             0        0.000  0.0000   -0.5455`\
`#>           Mark Warschauer      9       2007      2026             0        1.408  0.0000    0.0000`\
`#>          Merijke Coenraad     11       2007      2026             0        2.817  0.0000    0.0000`\
`#>            Nicholas Lytle     10       2007      2026             0        0.000  0.0000    0.0000`\
`#>         Tiffany M. Barnes     18       2007      2026             0        1.408  0.0000   -0.1538`\
`#>           Veronica Catete     12       2007      2026             0        0.000  0.0000    0.0000`\
`#>       Alexander Repenning     20       2007      2026             0        1.408 -0.4209   -0.8333`\
`#>  slope_high      tau   p_value          trend serial_p holds odds_ratio or_low or_high`\
`#>     0.25253  0.38316 0.0341422         rising       NA    NA     1.0889 0.9535  1.2435`\
`#>     0.17730  0.57686 0.0015790         rising       NA    NA     1.1249 1.0031  1.2615`\
`#>     0.14903  0.60614 0.0009940         rising       NA    NA     1.1520 1.0328  1.2849`\
`#>     0.14903  0.60614 0.0009940         rising       NA    NA     1.1520 1.0328  1.2849`\
`#>     0.20121  0.56990 0.0022627         rising       NA    NA     1.1654 0.9943  1.3659`\
`#>     0.00000 -0.58998 0.0018066        falling       NA    NA     0.6324 0.5416  0.7384`\
`#>     0.00000 -0.29995 0.1123397 no trend shown       NA    NA     0.7986 0.6997  0.9116`\
`#>     0.00000  0.20520 0.2954801 no trend shown       NA    NA     0.9401 0.7621  1.1595`\
`#>     0.28409  0.29976 0.1021298 no trend shown       NA    NA     1.0160 0.9041  1.1418`\
`#>     0.00000  0.22230 0.2554768 no trend shown       NA    NA     0.9830 0.8294  1.1651`\
`#>     0.00000 -0.00793 1.0000000 no trend shown       NA    NA     0.8824 0.7596  1.0249`\
`#>     0.00000  0.28239 0.1514175 no trend shown       NA    NA     1.0256 0.8231  1.2778`\
`#>     0.00000  0.50329 0.0105618         rising       NA    NA     1.7107 1.2012  2.4364`\
`#>     0.00000 -0.44090 0.0208726        falling       NA    NA     0.7164 0.6133  0.8369`\
`#>     0.00000  0.41417 0.0334134         rising       NA    NA     1.1750 0.9447  1.4614`\
`#>     0.16835  0.63269 0.0008987         rising       NA    NA     1.5931 1.3043  1.9457`\
`#>     0.00000  0.11779 0.5783192 no trend shown       NA    NA     0.9556 0.7796  1.1715`\
`#>     0.08791  0.01363 0.9696763 no trend shown       NA    NA     0.9141 0.8120  1.0290`\
`#>     0.00000  0.08550 0.6822660 no trend shown       NA    NA     0.9471 0.8068  1.1120`\
`#>     0.00000 -0.32687 0.0661926 no trend shown       NA    NA     0.8174 0.7439  0.8982`\
`#> `\
`#> The correction for serial dependence (Hamed and Rao) was not computed for these trends: a year in`\
`` #> the span has no value. `span` over years that all have one gives it. ``\
`#> `\
`#> Figures: plot(x), figure_lines(x), figure_bands(x), figure_highlight(x), figure_panels(x), figure_bubble(x), figure_index(x), figure_distribution(x), figure_citations(x)`\
`#> `\
`#> h-index of authors: 20 of 1,756`\
`#>                   name h_index h_frac g_index m_index i10_index citations papers first_year`\
`#>    Alexander Repenning      15     10      20  0.8824        16      1571     20       2010`\
`#>      Diana M. Franklin      13      5      18  1.0000        15       495     18       2014`\
`#>      Tiffany M. Barnes      11      6      18  0.6875        11       669     18       2011`\
`#>       Aman Kumar Yadav       9      5      16  0.5625         8      1544     16       2011`\
`#>        Veronica Catete       9      4      12  0.6923         8       465     12       2014`\
`#>  Ashok Ram Basawapatna       9      7      11  0.5294         9       862     11       2010`\
`#>            Kyu Han Koh       9      7       9  0.5294         9       916      9       2010`\
`#>         Erik Barendsen       9      4       9  0.6429         8       285      9       2013`\
`#>            Maya Israel       8      4      16  1.1429         8       256     18       2020`\
`#>         Nicholas Lytle       8      4      10  0.8889         7       448     10       2018`\
`#>           Amber Settle       8      6       8  0.4444         7       479      8       2009`\
`#>            Yihuan Dong       8      3       8  0.8889         7       435      8       2018`\
`#>        Mark Warschauer       7      4       9  1.1667         7       170      9       2021`\
`#>             Jean Salac       7      3       9  0.8750         7       158      9       2019`\
`#>          Leen-Kiat Soh       7      5       8  0.3889         7       196      8       2009`\
`#>             Eric Wiebe       6      3       9  0.6667         5       298      9       2018`\
`#>                Wei Yan       6      2       8  0.8571         4       106      8       2020`\
`#>          Shuchi Grover       6      4       7  0.5000         5       731      7       2015`\
`#>               Tim Bell       6      4       7  0.4000         6       343      7       2012`\
`#>    Daisy Wise Rutstein       6      4       6  0.6000         6       263      6       2017`\
`#> `\
`#> Dominance factor of the 20 first authors with most papers`\
`#>                    author dominance_factor papers single_authored multi_authored first_authored`\
`#>                Jean Salac           0.7500      9               1              8              6`\
`#>     Ashok Ram Basawapatna           0.6364     11               0             11              7`\
`#>          Merijke Coenraad           0.4545     11               0             11              5`\
`#>          Aman Kumar Yadav           0.3750     16               0             16              6`\
`#>                   Wei Yan           0.3750      8               0              8              3`\
`#>           Veronica Catete           0.3333     12               0             12              4`\
`#>              Deepti Joshi           0.3333      9               0              9              3`\
`#>              Robin Jocius           0.3333      9               0              9              3`\
`#>            Nicholas Lytle           0.3000     10               0             10              3`\
`#>              Amber Settle           0.2500      8               0              8              2`\
`#>            Kyle M. Dunbar           0.2500      8               0              8              2`\
`#>       Alexander Repenning           0.2222     20               2             18              4`\
`#>               Kyu Han Koh           0.2222      9               0              9              2`\
`#>        Jennifer L. Albert           0.1818     11               0             11              2`\
`#>         Diana M. Franklin           0.1667     18               0             18              3`\
`#>  Christina Gardner-McCune           0.1250      8               0              8              1`\
`#>             Leen-Kiat Soh           0.1250      8               0              8              1`\
`#>               Maya Israel           0.1111     18               0             18              2`\
`#>                Eric Wiebe           0.1111      9               0              9              1`\
`#>            Erik Barendsen           0.1111      9               0              9              1`\
`#>  rank_papers rank_dominance`\
`#>           10              1`\
`#>            6              2`\
`#>            6              3`\
`#>            4              4`\
`#>           16              4`\
`#>            5              6`\
`#>           10              6`\
`#>           10              6`\
`#>            9              9`\
`#>           16             10`\
`#>           16             10`\
`#>            1             12`\
`#>           10             12`\
`#>            6             14`\
`#>            2             15`\
`#>           16             16`\
`#>           16             16`\
`#>            2             18`\
`#>           10             18`\
`#>           10             18`\
`#> `\
`#> Lotka's law: 1,756 authors; beta 2.466 (regression), 2.652 (maximum likelihood)`\
`#>  papers_written authors proportion theoretical    fitted`\
`#>               1    1361  0.7750569    0.635135 0.7458442`\
`#>               2     195  0.1110478    0.158784 0.1350100`\
`#>               3      98  0.0558087    0.070571 0.0496774`\
`#>               4      28  0.0159453    0.039696 0.0244390`\
`#>               5      29  0.0165148    0.025405 0.0140969`\
`#>               6      10  0.0056948    0.017643 0.0089924`\
`#>               7      12  0.0068337    0.012962 0.0061489`\
`#>               8       6  0.0034169    0.009924 0.0044239`\
`#>               9       7  0.0039863    0.007841 0.0033088`\
`#>              10       1  0.0005695    0.006351 0.0025518`\
`#>              11       3  0.0017084    0.005249 0.0020173`\
`#>              12       1  0.0005695    0.004411 0.0016278`\
`#>              16       1  0.0005695    0.002481 0.0008008`\
`#>              18       3  0.0017084    0.001960 0.0005989`\
`#>              20       1  0.0005695    0.001588 0.0004619`\
`#> `\
`#> fit:`\
`#>              measure    value`\
`#>                 beta     2.47`\
`#>             constant     0.63`\
`#>            r_squared    0.926`\
`#>   ks_beta2_statistic    0.167`\
`#>     ks_beta2_p_value 0.000999`\
`#>  ks_fitted_statistic   0.0133`\
`#>    ks_fitted_p_value    0.013`\
`#>             beta_mle     2.65`\
`#>         beta_mle_low     2.56`\
`#>        beta_mle_high     2.74`

A single table is taken by name with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md),
as a data frame.

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"frequencies_keywords"``)`

| rank | name | papers | percent_papers | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|
| 1 | computational thinking | 731 | 96.18 | 11.98 | 11.98 |
| 2 | programming education | 129 | 16.97 | 2.11 | 14.09 |
| 3 | teacher professional development | 118 | 15.53 | 1.93 | 16.02 |
| 4 | computer science education | 112 | 14.74 | 1.84 | 17.86 |
| 5 | elementary school students | 61 | 8.03 | 1 | 18.86 |
| 6 | Scratch | 48 | 6.32 | 0.786 | 19.65 |
| 7 | abstraction | 47 | 6.18 | 0.77 | 20.42 |
| 7 | block-based programming | 47 | 6.18 | 0.77 | 21.19 |
| 7 | junior high school students | 47 | 6.18 | 0.77 | 21.96 |
| 10 | algorithmic thinking | 44 | 5.79 | 0.721 | 22.68 |
| 11 | K-12 education | 42 | 5.53 | 0.688 | 23.37 |
| 12 | problem solving | 39 | 5.13 | 0.639 | 24.00 |
| 13 | assessment of computational thinking | 38 | 5 | 0.623 | 24.63 |
| 13 | computing education | 38 | 5 | 0.623 | 25.25 |
| 13 | decomposition | 38 | 5 | 0.623 | 25.87 |
| 16 | high school students | 35 | 4.61 | 0.573 | 26.45 |
| 16 | student motivation | 35 | 4.61 | 0.573 | 27.02 |
| 18 | game-based learning | 33 | 4.34 | 0.541 | 27.56 |
| 19 | curriculum development | 29 | 3.82 | 0.475 | 28.04 |
| 20 | curriculum integration | 27 | 3.55 | 0.442 | 28.48 |

## Years and periods

`span` and `drop` choose the papers by year before anything is counted,
as in every analysis of the package. A year still under way is left out
with `drop`.

\
`settled`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, drop ``=`` ``2026``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``settled``, n ``=`` ``3``)`\
`#> Analysis of 689 papers`\
`#> `\
`#> 689 papers, 2007 to 2025`\
`#> `\
`#> Corpus`\
`#>   Papers                                                   689`\
`#>   First year                                              2007`\
`#>   Last year                                               2025`\
`#>   Years with papers                                         18`\
`#>   Median year                                             2020`\
`#>   Peak year                                               2021`\
`#>   Papers in the peak year                                   72  10.4%`\
`#>   Sources                                                   11`\
`#>   Type: Conference-paper                                   517  75.0%`\
`#>   Type: Article                                            164  23.8%`\
`#>   Type: Review                                               8  1.2%`\
`#> `\
`#> Growth`\
`#>   Papers per year, median                                   26`\
`#>   Papers per year, mean                                     36`\
`#>   Growth per year, % (95% CI 8.9 to 17.3)                13.00`\
`#>   Doubling time, years (95% CI 4.3 to 8.2)                5.67`\
`#> `\
`#> Authors`\
`#>   Authors                                                1,588`\
`#>   Authors per paper, mean                                 3.56`\
`#>   Authors per paper, median                                  3`\
`#>   Largest team                                              17`\
`#>   Single-authored papers                                   111  16.1%`\
`#>   Authors with one paper                                 1,218  76.7%`\
`#> `\
`#> Collaboration`\
`#>   Countries (of all authors)                                55`\
`#>   Papers with a country                                    681  98.8%`\
`#>   Papers with authors in several countries                  62  9.1%`\
`#>   Institutions                                             472`\
`#> `\
`#> Content`\
`#>   Author keywords                                        2,084`\
`#>   Author keywords per paper that has them, mean           7.97`\
`#>   Papers without author keywords                             0  0.0%`\
`#> `\
`#> Citations`\
`#>   Citations                                             22,057`\
`#>   Citations per paper, mean                              32.01`\
`#>   Citations per paper, median                               11`\
`#>   Citations per paper per year since publication, mean    3.93`\
`#>   Uncited papers                                            57  8.3%`\
`#>   h-index of the corpus                                     72`\
`#>   Citations of the most cited 10% of papers             12,608  57.2%`\
`#> `\
`#> References`\
`#>   Cited references, distinct as written                  8,684`\
`#>   Papers without references                                 15  2.2%`\
`#> `\
`#> Completeness`\
`#>   Papers with authors                                      689  100.0%`\
`#>   Papers with a year                                       689  100.0%`\
`#>   Papers with a source                                     689  100.0%`\
`#>   Papers with a title                                      689  100.0%`\
`#>   Papers with an abstract                                  682  99.0%`\
`#>   Papers with author keywords                              689  100.0%`\
`#>   Papers with addresses                                    688  99.9%`\
`#>   Papers with a DOI                                        686  99.6%`\
`#>   Papers with references                                   674  97.8%`\
`#>   Papers with a citation count                             689  100.0%`\
`#> `\
`#> Most cited papers: 3 of 20                                  citations  per year`\
`#>   1 Aman Kumar Yadav, 2014, ACM Transactions on Computi...        914      70.3`\
`#>   2 Christian Puhlmann Brackmann, 2017, Workshop in Pri...        537      53.7`\
`#>   3 Shuchi Grover, 2015, Computer Science Education               535      44.6`\
`#> `\
`#> Sources: 3 of 11                                            papers     %  citations   h`\
`#>   1 ACM Technical Symposium on Computer Science Educati...     259  37.6      7,128  41`\
`#>   2 ACM Conference on Innovation and Technology in Comp...     102  14.8      2,379  22`\
`#>   3 Workshop in Primary and Secondary Computing Education       60   8.7      2,210  19`\
`#> `\
`#> Authors: 3 of 20         papers    %  citations   h`\
`#>   1 Alexander Repenning      19  2.8      1,571  15`\
`#>   2 Diana M. Franklin        17  2.5        494  13`\
`#>   3 Maya Israel              17  2.5        256   8`\
`#> `\
`#> Institutions: 3 of 20                papers    %  citations   h`\
`#>   1 University of Florida                30  4.4        462  12`\
`#>   2 North Carolina State University      22  3.2        726  11`\
`#>   3 Michigan State University            21  3.0        519  10`\
`#> `\
`#> Countries: 3 of 20      papers     %  citations   h`\
`#>   1 United States          363  52.7     11,698  53`\
`#>   2 Turkey                  27   3.9        963  16`\
`#>   3 Germany                 25   3.6        331  10`\
`#> `\
`#> Keywords: 3 of 20               papers     %  citations   h`\
`#>   1 computational thinking         666  96.7     21,575  71`\
`#>   2 programming education          125  18.1      4,522  32`\
`#>   3 computer science education     108  15.7      3,061  29`\
`#> `\
`#> Document types: 3 of 3      papers     %  citations   h`\
`#>   1 conference-paper           517  75.0     13,879  57`\
`#>   2 article                    164  23.8      7,736  45`\
`#>   3 review                       8   1.2        442   6`\
`#> `\
`#> Every table in full: print(x, detailed = TRUE). One part: summary(x, "authors"). Figures: plot(x). Parts: corpus, citations, sources, authors, institutions, countries, keywords, document_types`

## A large corpus

On a corpus of millions of papers the references are the slow part.
`references = FALSE` leaves them out of the overview, and `cores` runs
the analyses on several processes at once. When the papers were read
without their references, `cited` takes the table of
[`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md).

\
`quick`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``papers``, references ``=`` ``FALSE``, cores ``=`` ``4``)`

## Where to go next

Each part of the overview has a chapter: the field as a whole and its
growth, the sources, the authors, the keywords, the countries, the
institutions, the cited references and the citation indicators. Each
chapter runs its subject in one call, as this chapter runs the corpus.
