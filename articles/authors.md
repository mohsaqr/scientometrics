# The authors of a field

The authors of a field differ in output, citation impact, period of
activity and position on the byline. This chapter describes the
individual authors of a corpus, the concentration of authorships, and
the mobility of authors between countries. Teams and the community of
authors are described in
[Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.md).

The methodology is described in López-Pernas, Saqr and Apiola (2023).
The authors of computing education research are described in Apiola et
al. (2022, 2023).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
Authors are identified by name as written by OpenAlex; spellings were
not merged further. Mobility is measured by OpenAlex author identifier,
and by name where no identifier exists.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Output and citations

Authors are ranked by number of papers. The fractional count assigns
$`1/a`$ of a paper to each of $`a`$ authors. Citations per year are
computed to 2026.

\
`described`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, current_year ``=`` ``2026``)`\
`described`

**Authors: 15 of 1,756**

| rank | name | papers | percent_papers | first_year | last_year | active_years | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent | papers_fractional |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | Alexander Repenning | 20 | 2.63 | 2010 | 2026 | 12 | 1,571 | 78.55 | 5 | 15 | 0.74 | 0.74 | 7.57 |
| 2 | Diana M. Franklin | 18 | 2.37 | 2014 | 2026 | 9 | 495 | 27.50 | 0 | 13 | 0.666 | 1.41 | 3.63 |
| 2 | Maya Israel | 18 | 2.37 | 2020 | 2026 | 7 | 256 | 14.22 | 11.11 | 8 | 0.666 | 2.07 | 4.11 |
| 2 | Tiffany M. Barnes | 18 | 2.37 | 2011 | 2026 | 9 | 669 | 37.17 | 5.56 | 11 | 0.666 | 2.74 | 3.02 |
| 5 | Aman Kumar Yadav | 16 | 2.11 | 2011 | 2026 | 10 | 1,544 | 96.50 | 12.50 | 9 | 0.592 | 3.33 | 3.93 |
| 6 | Veronica Catete | 12 | 1.58 | 2014 | 2021 | 5 | 465 | 38.75 | 0 | 9 | 0.444 | 3.77 | 1.81 |
| 7 | Ashok Ram Basawapatna | 11 | 1.45 | 2010 | 2021 | 7 | 862 | 78.36 | 0 | 9 | 0.407 | 4.18 | 3.20 |
| 7 | Jennifer L. Albert | 11 | 1.45 | 2015 | 2026 | 9 | 248 | 22.55 | 27.27 | 4 | 0.407 | 4.59 | 1.77 |
| 7 | Merijke Coenraad | 11 | 1.45 | 2022 | 2026 | 5 | 66 | 6 | 27.27 | 4 | 0.407 | 5.00 | 2.55 |
| 10 | Nicholas Lytle | 10 | 1.32 | 2018 | 2020 | 3 | 448 | 44.80 | 0 | 8 | 0.37 | 5.37 | 1.48 |
| 11 | Deepti Joshi | 9 | 1.18 | 2019 | 2026 | 8 | 246 | 27.33 | 22.22 | 4 | 0.333 | 5.70 | 1.30 |
| 11 | Eric Wiebe | 9 | 1.18 | 2018 | 2022 | 5 | 298 | 33.11 | 0 | 6 | 0.333 | 6.03 | 1.34 |
| 11 | Erik Barendsen | 9 | 1.18 | 2013 | 2023 | 6 | 285 | 31.67 | 0 | 9 | 0.333 | 6.37 | 2.12 |
| 11 | Jean Salac | 9 | 1.18 | 2019 | 2023 | 4 | 158 | 17.56 | 0 | 7 | 0.333 | 6.70 | 2.83 |
| 11 | Kyu Han Koh | 9 | 1.18 | 2010 | 2015 | 6 | 916 | 101.78 | 0 | 9 | 0.333 | 7.03 | 2.23 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](authors_files/figure-html/authors-descriptives-plot-1.png)

The corpus contains 1,756 author names. Alexander Repenning has the
largest output (20 papers, 2.6% of the corpus, 2010 to 2026), followed
by Diana M. Franklin, Maya Israel and Tiffany M. Barnes (18 papers
each). The fractional counts of the four are 7.57 for Repenning, 4.11
for Israel, 3.63 for Franklin and 3.02 for Barnes; a low fractional
count indicates large teams. The ten most productive authors account for
5.4% of all authorships.

## Trends in output

The annual share of papers of each author is tested with the
Mann-Kendall test and Sen’s slope, as defined in [The development of a
field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#trends).

\
`followed`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``followed``, table ``=`` ``"tests"``)`\
`tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Aman Kumar Yadav | 16 | 2009 | 2026 | 0 | 2.82 | 0.142 | 0 | 0.275 | 0.348 | 0.0613 | no trend shown | 0.0613 |  | 1.09 | 0.948 | 1.25 |
| Jennifer L. Albert | 11 | 2009 | 2026 | 0 | 2.82 | 0.138 | 0 | 0.193 | 0.565 | 0.00258 | rising | 0.00258 | yes | 1.12 | 0.998 | 1.27 |
| Maya Israel | 18 | 2009 | 2026 | 0 | 1.41 | 0.108 | 0 | 0.216 | 0.566 | 0.00317 | rising | 0.0354 | yes | 1.16 | 0.988 | 1.37 |
| Ashok Ram Basawapatna | 11 | 2009 | 2026 | 0 | 0 | 0 | -0.606 | 0 | -0.386 | 0.0459 | falling | 0.0459 | yes | 0.785 | 0.682 | 0.905 |
| Diana M. Franklin | 18 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.328 | 0.262 | 0.167 | no trend shown | 0.167 |  | 1.01 | 0.897 | 1.14 |
| Merijke Coenraad | 11 | 2009 | 2026 | 0 | 2.82 | 0 | 0 | 0.205 | 0.644 | 0.00102 | rising | 0.0619 | no | 1.59 | 1.30 | 1.96 |
| Nicholas Lytle | 10 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.0934 | 0.68 | no trend shown | 0.773 |  | 0.952 | 0.769 | 1.18 |
| Tiffany M. Barnes | 18 | 2009 | 2026 | 0 | 1.41 | 0 | -0.364 | 0.0879 | -0.0523 | 0.807 | no trend shown | 0.807 |  | 0.909 | 0.803 | 1.03 |
| Veronica Catete | 12 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.0467 | 0.847 | no trend shown | 0.847 |  | 0.943 | 0.797 | 1.12 |
| Alexander Repenning | 20 | 2009 | 2026 | 0 | 1.41 | -0.556 | -0.98 | 0 | -0.444 | 0.0147 | falling | 0.0147 | yes | 0.806 | 0.73 | 0.89 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``followed``)`

![](authors_files/figure-html/authors-trends-plot-1.png)

Three of the ten authors show an increasing share: Merijke Coenraad (p =
0.00102), Jennifer L. Albert (p = 0.00258) and Maya Israel (p =
0.00317). Two show a decreasing share: Alexander Repenning (−0.556
percentage points per year, p = 0.0147) and Ashok Ram Basawapatna (p =
0.0459). Four of the five trends remain after correction for serial
dependence; the trend of Coenraad does not (p = 0.0619). Odds ratios per
year are 0.806 for Repenning (95% CI 0.730 to 0.890), 0.785 for
Basawapatna (0.682 to 0.905) and 1.59 for Coenraad (1.30 to 1.96). The
p-values are unadjusted for the ten tests. Annual counts per author are
small, and most slopes are 0.

## Production over time

The production of an author is the number of papers and citations of
each publication year. Citations per year divide the citations of a
paper by the years since publication.

\
`produced`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"production"``, n ``=`` ``10``, current_year ``=`` ``2026``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``produced``)`

![](authors_files/figure-html/authors-production-plot-1.png)

Alexander Repenning published from 2010 onwards, with the most cited
papers at the start of the period: the two papers of 2010 have 526
citations, 30.9 per year. Ashok Ram Basawapatna was active from 2010 to
2021, Veronica Catete and Nicholas Lytle around 2019, Maya Israel from
2020 and Merijke Coenraad from 2022.

## h-index and related indices

The h-index (Hirsch, 2005) is the largest number $`h`$ of papers with at
least $`h`$ citations each. With papers sorted by decreasing citations
and $`c_r`$ the citations of the paper of rank $`r`$,

``` math
h = \max \{\, r : c_r \ge r \,\} .
```

The g-index (Egghe, 2006) is the largest $`g`$ for which the $`g`$ most
cited papers have at least $`g^2`$ citations together. The m-index is
$`h`$ divided by the number of years since the first paper. The
i10-index is the number of papers with at least ten citations. The
fractional h-index (`h_frac`) uses citations divided by the number of
authors.

\
`cited`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"hindex"``, n ``=`` ``15``, current_year ``=`` ``2026``)`\
`cited`

**h-index of authors: 15 of 1,756**

| name | h_index | h_frac | g_index | m_index | i10_index | citations | papers | first_year |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| Alexander Repenning | 15 | 10 | 20 | 0.882 | 16 | 1,571 | 20 | 2010 |
| Diana M. Franklin | 13 | 5 | 18 | 1 | 15 | 495 | 18 | 2014 |
| Tiffany M. Barnes | 11 | 6 | 18 | 0.688 | 11 | 669 | 18 | 2011 |
| Aman Kumar Yadav | 9 | 5 | 16 | 0.562 | 8 | 1,544 | 16 | 2011 |
| Veronica Catete | 9 | 4 | 12 | 0.692 | 8 | 465 | 12 | 2014 |
| Ashok Ram Basawapatna | 9 | 7 | 11 | 0.529 | 9 | 862 | 11 | 2010 |
| Kyu Han Koh | 9 | 7 | 9 | 0.529 | 9 | 916 | 9 | 2010 |
| Erik Barendsen | 9 | 4 | 9 | 0.643 | 8 | 285 | 9 | 2013 |
| Maya Israel | 8 | 4 | 16 | 1.14 | 8 | 256 | 18 | 2020 |
| Nicholas Lytle | 8 | 4 | 10 | 0.889 | 7 | 448 | 10 | 2018 |
| Amber Settle | 8 | 6 | 8 | 0.444 | 7 | 479 | 8 | 2009 |
| Yihuan Dong | 8 | 3 | 8 | 0.889 | 7 | 435 | 8 | 2018 |
| Mark Warschauer | 7 | 4 | 9 | 1.17 | 7 | 170 | 9 | 2021 |
| Jean Salac | 7 | 3 | 9 | 0.875 | 7 | 158 | 9 | 2019 |
| Leen-Kiat Soh | 7 | 5 | 8 | 0.389 | 7 | 196 | 8 | 2009 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cited``)`

![](authors_files/figure-html/authors-hindex-plot-1.png)

Alexander Repenning has the highest h-index (15), with a g-index of 20
and a fractional h-index of 10, followed by Diana M. Franklin (13) and
Tiffany M. Barnes (11). Maya Israel has an h-index of 8 from 18 recent
papers and an m-index of 1.14; the highest m-index of the fifteen
authors is 1.17 (Mark Warschauer, first paper in 2021). The indices
cover the papers of this corpus only.

## Byline positions

An author is the sole, first, middle or last author of a paper. Credit
is 1 for the first author, 1/2 for the last author and $`1/a`$ for each
middle author of a paper with $`a`$ authors, normalised to a sum of 1
per paper (Tscharntke et al., 2007). A lead author is the first or sole
author of at least one paper. Positions are informative where bylines
are ordered by contribution, as shown for this corpus in
[Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.html#order).

\
`placed`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"positions"``, n ``=`` ``15``)`\
`placed`

**Byline positions, flae-normalized counting: 15 of 1,756 authors**

| author | papers | credit | sole | first | last | middle | multi_authored | percent_first | percent_last | percent_middle | lead |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| Alexander Repenning | 20 | 6.94 | 2 | 4 | 5 | 9 | 18 | 22.22 | 27.78 | 50 | yes |
| Diana M. Franklin | 18 | 4.22 | 0 | 3 | 10 | 5 | 18 | 16.67 | 55.56 | 27.78 | yes |
| Maya Israel | 18 | 4.12 | 0 | 2 | 10 | 6 | 18 | 11.11 | 55.56 | 33.33 | yes |
| Tiffany M. Barnes | 18 | 2.50 | 0 | 0 | 8 | 10 | 18 | 0 | 44.44 | 55.56 | no |
| Aman Kumar Yadav | 16 | 4.82 | 0 | 6 | 5 | 5 | 16 | 37.50 | 31.25 | 31.25 | yes |
| Veronica Catete | 12 | 2.37 | 0 | 4 | 0 | 8 | 12 | 33.33 | 0 | 66.67 | yes |
| Ashok Ram Basawapatna | 11 | 4.42 | 0 | 7 | 2 | 2 | 11 | 63.64 | 18.18 | 18.18 | yes |
| Merijke Coenraad | 11 | 3.30 | 0 | 5 | 1 | 5 | 11 | 45.45 | 9.09 | 45.45 | yes |
| Jennifer L. Albert | 11 | 1.59 | 0 | 2 | 0 | 9 | 11 | 18.18 | 0 | 81.82 | yes |
| Nicholas Lytle | 10 | 2.04 | 0 | 3 | 1 | 6 | 10 | 30 | 10 | 60 | yes |
| Jean Salac | 9 | 4.16 | 1 | 6 | 0 | 2 | 8 | 75 | 0 | 25 | yes |
| Mark Warschauer | 9 | 2.17 | 0 | 0 | 9 | 0 | 9 | 0 | 100 | 0 | no |
| Kyu Han Koh | 9 | 2.08 | 0 | 2 | 2 | 5 | 9 | 22.22 | 22.22 | 55.56 | yes |
| Erik Barendsen | 9 | 1.86 | 0 | 1 | 3 | 5 | 9 | 11.11 | 33.33 | 55.56 | yes |
| Robin Jocius | 9 | 1.76 | 0 | 3 | 0 | 6 | 9 | 33.33 | 0 | 66.67 | yes |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``placed``)`

![](authors_files/figure-html/authors-positions-plot-1.png)

Mark Warschauer is the last author of all 9 papers. Tiffany M. Barnes is
the last author of 8 papers and a middle author of 10. Ashok Ram
Basawapatna is the first author of 7 of 11 papers (63.6%). Alexander
Repenning has the highest credit (6.94 from 20 papers); Aman Kumar Yadav
has 4.82 from 16 papers and Barnes 2.50 from 18. Thirteen of the fifteen
authors are lead authors.

## Dominance

The dominance factor is the share of the multi-authored papers of an
author with that author in first position. Authors with at least one
first-authored, multi-authored paper are included.

\
`dominant`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"dominance"``, n ``=`` ``15``)`\
`dominant`

**Dominance factor of the 15 first authors with most papers**

| author | dominance_factor | papers | single_authored | multi_authored | first_authored | rank_papers | rank_dominance |
|:---|---:|---:|---:|---:|---:|---:|---:|
| Jean Salac | 0.75 | 9 | 1 | 8 | 6 | 10 | 1 |
| Ashok Ram Basawapatna | 0.636 | 11 | 0 | 11 | 7 | 6 | 2 |
| Merijke Coenraad | 0.455 | 11 | 0 | 11 | 5 | 6 | 3 |
| Aman Kumar Yadav | 0.375 | 16 | 0 | 16 | 6 | 4 | 4 |
| Veronica Catete | 0.333 | 12 | 0 | 12 | 4 | 5 | 5 |
| Deepti Joshi | 0.333 | 9 | 0 | 9 | 3 | 10 | 5 |
| Robin Jocius | 0.333 | 9 | 0 | 9 | 3 | 10 | 5 |
| Nicholas Lytle | 0.3 | 10 | 0 | 10 | 3 | 9 | 8 |
| Alexander Repenning | 0.222 | 20 | 2 | 18 | 4 | 1 | 9 |
| Kyu Han Koh | 0.222 | 9 | 0 | 9 | 2 | 10 | 9 |
| Jennifer L. Albert | 0.182 | 11 | 0 | 11 | 2 | 6 | 11 |
| Diana M. Franklin | 0.167 | 18 | 0 | 18 | 3 | 2 | 12 |
| Maya Israel | 0.111 | 18 | 0 | 18 | 2 | 2 | 13 |
| Eric Wiebe | 0.111 | 9 | 0 | 9 | 1 | 10 | 13 |
| Erik Barendsen | 0.111 | 9 | 0 | 9 | 1 | 10 | 13 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dominant``)`

![](authors_files/figure-html/authors-dominance-plot-1.png)

Jean Salac (6 of 8 papers, 0.75) and Ashok Ram Basawapatna (7 of 11,
0.64) have the highest factors. The most productive authors have low
factors: Alexander Repenning 0.22 (4 of 18), Diana M. Franklin 0.17 (3
of 18) and Maya Israel 0.11 (2 of 18).

## Distribution of output

The distribution of output is the number of papers per author.

\
`spread`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"summary"``)`\
`spread_summary`

| measure | value |
|:--------|------:|
| n       | 1,756 |
| mean    |  1.54 |
| sd      |  1.54 |
| median  |     1 |
| q25     |     1 |
| q75     |     1 |
| p90     |     3 |
| p99     |     8 |
| max     |    20 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](authors_files/figure-html/authors-distribution-plot-1.png)

A single paper is recorded for 1,361 of the 1,756 authors (77.5%) and
two papers for 195 (11.1%). The mean is 1.54 papers, the median 1 and
the maximum 20. The figure omits the 23 authors with 8 to 20 papers.

## Concentration of authorships

The Gini coefficient and the Lorenz curve are defined in [The sources of
a
field](https://pak.dynasite.org/scientometrics/articles/sources.html#concentration).

\
`concentrated`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"concentration"``)`\
`concentrated`

**Concentration of authors: 1,756 entries, 2,702 appearances**

| measure                  |   value |
|:-------------------------|--------:|
| entries                  |   1,756 |
| papers                   |   2,702 |
| gini                     |   0.305 |
| hhi                      | 0.00114 |
| effective_entries        |  876.45 |
| top_1_percent_share      |    7.99 |
| top_5_percent_share      |   22.24 |
| top_10_percent_share     |   32.53 |
| entries_for_half         |     405 |
| percent_entries_for_half |   23.06 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``concentrated``)`

![](authors_files/figure-html/authors-concentration-plot-1.png)

The Gini coefficient is 0.305. The most productive 1%, 5% and 10% of the
authors hold 7.99%, 22.24% and 32.53% of the 2,702 authorships. Half of
the authorships belong to 405 authors (23.06%).

## Productivity thresholds

The thresholds give the number of authors with at least a given number
of papers and the share of authorships held.

\
`counted`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`counted`

**Authors with at least n papers: 1,756 entries, 2,702 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |   1,756 |             100 |  2,702 |           100 |
|          2 |     395 |           22.49 |  1,341 |         49.63 |
|          5 |      74 |            4.21 |    545 |         20.17 |
|         10 |      10 |           0.569 |    145 |          5.37 |
|         20 |       1 |          0.0569 |     20 |          0.74 |
|         50 |       0 |               0 |      0 |             0 |
|        100 |       0 |               0 |      0 |             0 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``counted``)`

![](authors_files/figure-html/authors-thresholds-plot-1.png)

Two or more papers are recorded for 395 authors (22.5%), who hold 49.6%
of the authorships; five or more for 74 authors (4.2%; 20.2% of
authorships); and ten or more for 10 authors (5.4% of authorships).

## Joint publication of the leading authors

Each paper is classified by the exact combination of the eight most
productive authors on the byline. The combinations are drawn as an UpSet
plot.

\
`together`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"combinations"``)`\
`together`

**Combinations of the 8 most frequent authors: 12 of 12, in 93 papers**

| rank | combination | entries | papers | percent_papers |
|---:|:---|---:|---:|---:|
| 1 | Diana M. Franklin | 1 | 17 | 2.24 |
| 2 | Maya Israel | 1 | 16 | 2.11 |
| 3 | Aman Kumar Yadav | 1 | 15 | 1.97 |
| 4 | Alexander Repenning + Ashok Ram Basawapatna | 2 | 11 | 1.45 |
| 5 | Alexander Repenning | 1 | 9 | 1.18 |
| 6 | Tiffany M. Barnes + Veronica Catete | 2 | 8 | 1.05 |
| 7 | Jennifer L. Albert | 1 | 5 | 0.658 |
| 8 | Tiffany M. Barnes | 1 | 4 | 0.526 |
| 8 | Tiffany M. Barnes + Veronica Catete + Jennifer L. Albert | 3 | 4 | 0.526 |
| 10 | Tiffany M. Barnes + Jennifer L. Albert | 2 | 2 | 0.263 |
| 11 | Diana M. Franklin + Maya Israel | 2 | 1 | 0.132 |
| 11 | Maya Israel + Aman Kumar Yadav | 2 | 1 | 0.132 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](authors_files/figure-html/authors-combinations-plot-1.png)

At least one of the eight authors appears on 93 papers. Diana M.
Franklin (17 papers), Maya Israel (16) and Aman Kumar Yadav (15) publish
almost entirely without the other seven. Alexander Repenning and Ashok
Ram Basawapatna share 11 papers. Tiffany M. Barnes and Veronica Catete
share 8 papers, and a further 4 with Jennifer L. Albert.

## Period of activity

The period of activity of an author is summarised by the quartiles of
the publication years. Up to five authors are shown per median year.

\
`timed`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"timing"``)`\
`median_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"trend_topics"``)`\
`median_years`

| term                     | frequency | year_q1 | year_median | year_q3 | rank |
|:-------------------------|----------:|--------:|------------:|--------:|-----:|
| Amber Settle             |         8 |    2010 |        2010 |    2012 |    1 |
| Kyu Han Koh              |         9 |    2012 |        2013 |    2014 |    1 |
| Alexander Repenning      |        20 |    2013 |        2014 |    2018 |    1 |
| Ashok Ram Basawapatna    |        11 |    2013 |        2014 |    2017 |    2 |
| Erik Barendsen           |         9 |    2014 |        2015 |    2021 |    1 |
| Christina Gardner-McCune |         8 |    2017 |        2017 |    2021 |    1 |
| Leen-Kiat Soh            |         8 |    2015 |        2018 |    2019 |    1 |
| Tiffany M. Barnes        |        18 |    2017 |        2019 |    2020 |    1 |
| Veronica Catete          |        12 |    2019 |        2019 |    2020 |    2 |
| Nicholas Lytle           |        10 |    2019 |        2019 |    2020 |    3 |
| Eric Wiebe               |         9 |    2019 |        2019 |    2020 |    4 |
| Diana M. Franklin        |        18 |    2019 |        2020 |    2022 |    1 |
| Jean Salac               |         9 |    2020 |        2020 |    2021 |    2 |
| Maya Israel              |        18 |    2021 |        2022 |    2024 |    1 |
| Aman Kumar Yadav         |        16 |    2021 |        2022 |    2024 |    2 |
| Jennifer L. Albert       |        11 |    2020 |        2022 |    2024 |    3 |
| Deepti Joshi             |         9 |    2020 |        2022 |    2024 |    4 |
| Mark Warschauer          |         9 |    2021 |        2022 |    2023 |    5 |
| Merijke Coenraad         |        11 |    2024 |        2024 |    2025 |    1 |
| Kyle M. Dunbar           |         8 |    2024 |        2024 |    2025 |    2 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](authors_files/figure-html/authors-timing-plot-1.png)

Median publication years of the 20 authors shown range from 2010 (Amber
Settle) to 2024 (Merijke Coenraad and Kyle M. Dunbar). Kyu Han Koh,
Alexander Repenning and Ashok Ram Basawapatna have medians of 2013 and
2014; Tiffany M. Barnes, Veronica Catete, Nicholas Lytle and Eric Wiebe
of 2019; and Maya Israel, Aman Kumar Yadav, Jennifer L. Albert, Deepti
Joshi and Mark Warschauer of 2022. The interquartile range is at most
three years for 13 of the 20 authors.

## Mobility between countries

The countries of the first publication year of an author are the origin.
A migrant has at least one later year without any country of origin. A
traveller has several countries and keeps a country of origin in every
year. A traveller is directional when the origin is a single country and
another country is added later, and non-directional when the first year
already has several countries, with or without a later addition
(Robinson-Garcia et al., 2019). Authors with at least two papers are
included.

\
`moved`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"mobility"``)`\
`mobility_types`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved``, table ``=`` ``"types"``)`\
`mobility_types`

| type       | direction      | authors | percent |
|:-----------|:---------------|--------:|--------:|
| not mobile |                |     353 |   95.15 |
| migrant    |                |       9 |    2.43 |
| traveller  | directional    |       7 |    1.89 |
| traveller  | nondirectional |       2 |   0.539 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``)`

![](authors_files/figure-html/authors-mobility-plot-1.png)

Of the 371 authors included, 353 (95.1%) remain in one country, 9 are
migrants and 9 are travellers, 7 of the travellers directional.
Identifiers are available for 368 authors; 3 are followed by name. Every
flow contains one author except Sweden to Finland, with two. The two
non-directional travellers have no single origin and are absent from the
figure. A move is dated by the first paper from the new country.

On the map, arrow width gives the number of authors, and shading gives
immigrants minus emigrants.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``, type ``=`` ``"map"``)`

![](authors_files/figure-html/authors-mobility-map-1.png)

The United States and Germany each have a net loss of 2 migrants, and
Switzerland a net gain of 2.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``followed``, table ``=`` ``"trends"``)``        ``# papers and share of each author and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``produced``, table ``=`` ``"production"``)``    ``# papers and citations of each author and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``produced``, table ``=`` ``"papers"``)``        ``# papers of the ten authors`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"distribution"``)``    ``# number of authors at each number of papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"terms"``)``            ``# publication years of all authors`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved``, table ``=`` ``"authors"``)``          ``# mobile authors, with origin and destination`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved``, table ``=`` ``"flows"``)``            ``# authors per pair of countries`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved``, table ``=`` ``"places"``)``           ``# emigrants, immigrants and net migration per country`

## References

Apiola, M., Saqr, M., & López-Pernas, S. (2023). The hands that made
computing education research: Top authors, networks, collaboration and
newcomers. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past,
present and future of computing education research: A global
perspective* (pp. 101–119). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_6>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Egghe, L. (2006). Theory and practise of the g-index. *Scientometrics,
69*(1), 131–152. <https://doi.org/10.1007/s11192-006-0144-7>

Hirsch, J. E. (2005). An index to quantify an individual’s scientific
research output. *Proceedings of the National Academy of Sciences,
102*(46), 16569–16572. <https://doi.org/10.1073/pnas.0507655102>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Robinson-Garcia, N., Sugimoto, C. R., Murray, D., Yegros-Yegros, A.,
Larivière, V., & Costas, R. (2019). The many faces of mobility: Using
bibliometric data to measure the movement of scientists. *Journal of
Informetrics, 13*(1), 50–63. <https://doi.org/10.1016/j.joi.2018.11.002>

Tscharntke, T., Hochberg, M. E., Rand, T. A., Resh, V. H., & Krauss, J.
(2007). Author sequence and credit for contributions in multiauthored
publications. *PLoS Biology, 5*(1), e18.
<https://doi.org/10.1371/journal.pbio.0050018>
