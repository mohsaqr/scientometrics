# The keywords of a field

Keywords describe the topics of the papers. This chapter describes the
frequency of individual keywords, trends in use, the concentration of
the vocabulary, and the joint use of the most frequent keywords. Themes
are described in [The conceptual structure of a
field](https://pak.dynasite.org/scientometrics/articles/conceptual-structure.md).

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Trends in keywords are described for computing education research
(Apiola et al., 2022, 2023) and for computational thinking (Saqr et al.,
2021).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
The keywords are assigned by OpenAlex from the text of each paper. All
760 papers have keywords. Keywords that differ only in capitals are
counted as one; singular and plural forms and abbreviations are counted
separately.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Search term of the corpus

The corpus was collected with the search term “computational thinking”,
which is also a keyword.

\
`searched`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``5``, current_year ``=`` ``2026``)`\
`searched`

**Keywords: 5 of 2,286**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | computational thinking | 731 | 96.18 | 2007 | 2026 | 19 | 1,701 | 21,605 | 29.56 | 13.41 | 71 | 11.98 | 11.98 |
| 2 | programming education | 129 | 16.97 | 2010 | 2026 | 16 | 338 | 4,522 | 35.05 | 11.63 | 32 | 2.11 | 14.09 |
| 3 | teacher professional development | 118 | 15.53 | 2010 | 2026 | 16 | 376 | 4,049 | 34.31 | 16.10 | 31 | 1.93 | 16.02 |
| 4 | computer science education | 112 | 14.74 | 2009 | 2026 | 18 | 329 | 3,061 | 27.33 | 12.50 | 29 | 1.84 | 17.86 |
| 5 | elementary school students | 61 | 8.03 | 2013 | 2026 | 14 | 142 | 1,737 | 28.48 | 16.39 | 17 | 1 | 18.86 |

The search term is a keyword of 731 papers (96.2%). All further analyses
exclude this keyword with `remove`.

## Frequency and citation impact

Keywords are ranked by number of papers. Ages and citations per year are
computed to 2026.

\
`used`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, remove ``=`` ``"computational thinking"``,`\
`                 current_year ``=`` ``2026``)`\
`used`

**Keywords: 15 of 2,285**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | programming education | 129 | 16.97 | 2010 | 2026 | 16 | 338 | 4,522 | 35.05 | 11.63 | 32 | 2.40 | 2.40 |
| 2 | teacher professional development | 118 | 15.53 | 2010 | 2026 | 16 | 376 | 4,049 | 34.31 | 16.10 | 31 | 2.20 | 4.60 |
| 3 | computer science education | 112 | 14.74 | 2009 | 2026 | 18 | 329 | 3,061 | 27.33 | 12.50 | 29 | 2.08 | 6.68 |
| 4 | elementary school students | 61 | 8.03 | 2013 | 2026 | 14 | 142 | 1,737 | 28.48 | 16.39 | 17 | 1.14 | 7.82 |
| 5 | Scratch | 48 | 6.32 | 2010 | 2026 | 14 | 136 | 1,848 | 38.50 | 6.25 | 20 | 0.894 | 8.71 |
| 6 | abstraction | 47 | 6.18 | 2009 | 2026 | 15 | 155 | 1,777 | 37.81 | 6.38 | 18 | 0.875 | 9.59 |
| 6 | block-based programming | 47 | 6.18 | 2015 | 2026 | 12 | 148 | 951 | 20.23 | 23.40 | 16 | 0.875 | 10.46 |
| 6 | junior high school students | 47 | 6.18 | 2010 | 2026 | 16 | 155 | 2,734 | 58.17 | 8.51 | 21 | 0.875 | 11.34 |
| 9 | algorithmic thinking | 44 | 5.79 | 2013 | 2026 | 13 | 146 | 1,314 | 29.86 | 20.45 | 17 | 0.819 | 12.16 |
| 10 | K-12 education | 42 | 5.53 | 2012 | 2026 | 14 | 149 | 2,125 | 50.60 | 7.14 | 16 | 0.782 | 12.94 |
| 11 | problem solving | 39 | 5.13 | 2010 | 2026 | 14 | 111 | 949 | 24.33 | 15.38 | 14 | 0.726 | 13.66 |
| 12 | assessment of computational thinking | 38 | 5 | 2010 | 2026 | 14 | 138 | 1,971 | 51.87 | 5.26 | 19 | 0.707 | 14.37 |
| 12 | computing education | 38 | 5 | 2009 | 2026 | 15 | 106 | 1,841 | 48.45 | 7.89 | 15 | 0.707 | 15.08 |
| 12 | decomposition | 38 | 5 | 2015 | 2026 | 11 | 127 | 1,399 | 36.82 | 7.89 | 15 | 0.707 | 15.79 |
| 15 | high school students | 35 | 4.61 | 2012 | 2026 | 12 | 114 | 507 | 14.49 | 14.29 | 14 | 0.652 | 16.44 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``used``)`

![](keywords_files/figure-html/keywords-descriptives-plot-1.png)

The corpus contains 2,285 further keywords. The most frequent are
programming education (129 papers, 16.97% of the corpus), teacher
professional development (118, 15.53%) and computer science education
(112, 14.74%), followed by elementary school students (61). The 15 most
frequent keywords account for 16.44% of all keyword appearances.
Citations per paper are highest for junior high school students (58.17),
assessment of computational thinking (51.87) and K-12 education (50.60).
Block-based programming, first used in 2015, has 20.23 citations per
paper.

## Trends in use

The annual share of papers with each keyword is tested with the
Mann-Kendall test (Mann, 1945) and Sen’s slope (Sen, 1968), as defined
in [The development of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#trends).
The series starts in 2009, the first year of an unbroken sequence of
publication years.

\
`trends`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, remove ``=`` ``"computational thinking"``,`\
`                   span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"tests"``)`\
`tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| programming education | 129 | 2009 | 2026 | 0 | 5.63 | 0.659 | -0.524 | 1.51 | 0.21 | 0.24 | no trend shown | 0.24 |  | 0.999 | 0.935 | 1.07 |
| elementary school students | 61 | 2009 | 2026 | 0 | 9.86 | 0.646 | 0.385 | 0.833 | 0.54 | 0.00229 | rising | 0.00229 | yes | 1.07 | 1.01 | 1.13 |
| teacher professional development | 118 | 2009 | 2026 | 0 | 19.72 | 0.594 | -0.101 | 1.07 | 0.296 | 0.0951 | no trend shown | 0.0951 |  | 1.04 | 0.991 | 1.09 |
| block-based programming | 47 | 2009 | 2026 | 0 | 9.86 | 0.491 | 0.246 | 0.833 | 0.559 | 0.00196 | rising | 0.00196 | yes | 1.10 | 1.02 | 1.20 |
| algorithmic thinking | 44 | 2009 | 2026 | 0 | 14.08 | 0.317 | 0 | 0.81 | 0.385 | 0.0318 | rising | 9.90e-05 | yes | 1.08 | 0.984 | 1.18 |
| K-12 education | 42 | 2009 | 2026 | 0 | 7.04 | 0.227 | -0.194 | 0.469 | 0.174 | 0.34 | no trend shown | 0.34 |  | 1.01 | 0.944 | 1.09 |
| Scratch | 48 | 2009 | 2026 | 0 | 4.23 | 0 | -0.583 | 0.613 | -0.00667 | 1 | no trend shown | 1 |  | 0.973 | 0.895 | 1.06 |
| abstraction | 47 | 2009 | 2026 | 12.50 | 8.45 | 0 | -0.583 | 0.485 | -0.0199 | 0.939 | no trend shown | 0.939 |  | 0.981 | 0.911 | 1.06 |
| junior high school students | 47 | 2009 | 2026 | 0 | 5.63 | -0.35 | -0.814 | 0.108 | -0.262 | 0.139 | no trend shown | 0.139 |  | 0.94 | 0.87 | 1.02 |
| computer science education | 112 | 2009 | 2026 | 37.50 | 5.63 | -0.793 | -1.70 | 0.0271 | -0.333 | 0.0574 | no trend shown | 0.0407 |  | 0.938 | 0.886 | 0.992 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"percent"``)`

![](keywords_files/figure-html/keywords-trends-plot-1.png)

Three of the ten keywords show an increasing share (unadjusted
p-values), and all three trends remain after correction for serial
dependence. Elementary school students increases by 0.646 percentage
points per year (95% CI 0.385 to 0.833, p = 0.00229; odds ratio 1.07,
1.01 to 1.13) and block-based programming by 0.491 points (0.246 to
0.833, p = 0.00196; odds ratio 1.10, 1.02 to 1.20). Algorithmic thinking
increases by 0.317 points (p = 0.0318); the confidence interval of the
odds ratio includes 1 (0.984 to 1.18). Programming education (p = 0.24)
and teacher professional development (p = 0.0951) show no trend. The
share of computer science education is 37.50% in 2009 and 5.63% in 2026;
Sen’s slope is −0.793 points (−1.70 to 0.0271, p = 0.0574) and the odds
ratio 0.938 (0.886 to 0.992).

### Sensitivity to the first year

The same test is applied to all publication years, including the three
papers of 2007.

\
`trends_all_years`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, remove ``=`` ``"computational thinking"``)`\
`tests_all_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends_all_years``, table ``=`` ``"tests"``)`\
`tests_all_years`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| programming education | 129 | 2007 | 2026 | 0 | 5.63 | 0.747 | -0.082 | 1.53 | 0.283 | 0.0993 | no trend shown |  |  | 1.00 | 0.94 | 1.07 |
| teacher professional development | 118 | 2007 | 2026 | 0 | 19.72 | 0.649 | 0.0371 | 1.17 | 0.361 | 0.0353 | rising |  |  | 1.04 | 0.995 | 1.09 |
| elementary school students | 61 | 2007 | 2026 | 0 | 9.86 | 0.616 | 0.402 | 0.805 | 0.573 | 8.91e-04 | rising |  |  | 1.07 | 1.02 | 1.13 |
| block-based programming | 47 | 2007 | 2026 | 0 | 9.86 | 0.463 | 0.246 | 0.758 | 0.583 | 9.27e-04 | rising |  |  | 1.11 | 1.02 | 1.20 |
| algorithmic thinking | 44 | 2007 | 2026 | 0 | 14.08 | 0.317 | 0 | 0.744 | 0.429 | 0.014 | rising |  |  | 1.08 | 0.989 | 1.18 |
| K-12 education | 42 | 2007 | 2026 | 0 | 7.04 | 0.266 | -0.0631 | 0.469 | 0.242 | 0.168 | no trend shown |  |  | 1.02 | 0.949 | 1.09 |
| Scratch | 48 | 2007 | 2026 | 0 | 4.23 | 0.101 | -0.411 | 0.606 | 0.0783 | 0.671 | no trend shown |  |  | 0.977 | 0.901 | 1.06 |
| abstraction | 47 | 2007 | 2026 | 0 | 8.45 | 0.0689 | -0.405 | 0.491 | 0.0717 | 0.699 | no trend shown |  |  | 0.984 | 0.917 | 1.06 |
| junior high school students | 47 | 2007 | 2026 | 0 | 5.63 | -0.227 | -0.748 | 0.297 | -0.142 | 0.42 | no trend shown |  |  | 0.944 | 0.877 | 1.02 |
| computer science education | 112 | 2007 | 2026 | 0 | 5.63 | -0.462 | -1.44 | 0.414 | -0.193 | 0.267 | no trend shown |  |  | 0.943 | 0.892 | 0.996 |

The three increases remain. Teacher professional development also shows
an increase (0.649 points, 0.0371 to 1.17, p = 0.0353), a result that
depends on the papers of 2007. The correction for serial dependence
requires papers in every year; 2008 has none, and the columns `serial_p`
and `holds` are empty.

## Distribution of use

The distribution of use is the number of papers per keyword.

\
`spread`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"distribution"``, remove ``=`` ``"computational thinking"``)`\
`spread_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"summary"``)`\
`spread_summary`

| measure | value |
|:--------|------:|
| n       | 2,285 |
| mean    |  2.35 |
| sd      |  5.99 |
| median  |     1 |
| q25     |     1 |
| q75     |     2 |
| p90     |     4 |
| p99     | 26.16 |
| max     |   129 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](keywords_files/figure-html/keywords-distribution-plot-1.png)

A single paper is recorded for 1,639 keywords (71.73%) and two papers
for 278 (12.17%). The median is 1 paper, the mean 2.35 and the maximum
129. The figure omits the 23 keywords with 27 to 129 papers.

## Concentration of use

The Gini coefficient, the Herfindahl-Hirschman index (HHI) and the
effective number of keywords are defined in [The sources of a
field](https://pak.dynasite.org/scientometrics/articles/sources.html#concentration).

\
`concentrated`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"concentration"``, remove ``=`` ``"computational thinking"``)`\
`concentrated`

**Concentration of keywords: 2,285 entries, 5,372 appearances**

| measure                  |   value |
|:-------------------------|--------:|
| entries                  |   2,285 |
| papers                   |   5,372 |
| gini                     |   0.514 |
| hhi                      | 0.00328 |
| effective_entries        |  305.21 |
| top_1_percent_share      |   20.76 |
| top_5_percent_share      |   40.23 |
| top_10_percent_share     |   50.78 |
| entries_for_half         |     219 |
| percent_entries_for_half |    9.58 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``concentrated``)`

![](keywords_files/figure-html/keywords-concentration-plot-1.png)

The Gini coefficient is 0.514, and the effective number of keywords
305.21. The most frequent 1%, 5% and 10% of the keywords account for
20.76%, 40.23% and 50.78% of the 5,372 appearances. Half of the
appearances belong to 219 keywords (9.58%).

## Frequency thresholds

The thresholds give the number of keywords with at least a given number
of papers and the share of the appearances held. The table supports the
choice of a minimum frequency for keyword maps.

\
`counted`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"thresholds"``, remove ``=`` ``"computational thinking"``)`\
`counted`

**Keywords with at least n papers: 2,285 entries, 5,372 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |   2,285 |             100 |  5,372 |           100 |
|          2 |     646 |           28.27 |  3,733 |         69.49 |
|          5 |     192 |            8.40 |  2,580 |         48.03 |
|         10 |      67 |            2.93 |  1,780 |         33.13 |
|         20 |      31 |            1.36 |  1,304 |         24.27 |
|         50 |       4 |           0.175 |    420 |          7.82 |
|        100 |       3 |           0.131 |    359 |          6.68 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``counted``)`

![](keywords_files/figure-html/keywords-thresholds-plot-1.png)

Two or more papers are recorded for 646 keywords (28.27%), which account
for 69.49% of the appearances; five or more for 192 keywords (8.40%;
48.03% of appearances); and ten or more for 67 (2.93%; 33.13%). Three
keywords have at least 100 papers.

## Joint use of the leading keywords

Each paper is classified by the exact combination of the eight most
frequent keywords. The combinations are drawn as an UpSet plot (Lex et
al., 2014).

\
`together`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"combinations"``, n ``=`` ``15``, remove ``=`` ``"computational thinking"``)`\
`together`

**Combinations of the 8 most frequent keywords: 15 of 47, in 447
papers**

| rank | combination | entries | papers | percent_papers |
|---:|:---|---:|---:|---:|
| 1 | teacher professional development | 1 | 73 | 9.61 |
| 2 | computer science education | 1 | 66 | 8.68 |
| 3 | programming education | 1 | 57 | 7.50 |
| 4 | abstraction | 1 | 26 | 3.42 |
| 5 | elementary school students | 1 | 24 | 3.16 |
| 5 | block-based programming | 1 | 24 | 3.16 |
| 7 | junior high school students | 1 | 22 | 2.89 |
| 8 | Scratch | 1 | 16 | 2.11 |
| 8 | teacher professional development + computer science education | 2 | 16 | 2.11 |
| 10 | programming education + elementary school students | 2 | 12 | 1.58 |
| 10 | programming education + Scratch | 2 | 12 | 1.58 |
| 12 | programming education + teacher professional development | 2 | 9 | 1.18 |
| 12 | programming education + junior high school students | 2 | 9 | 1.18 |
| 14 | computer science education + elementary school students | 2 | 7 | 0.921 |
| 15 | programming education + computer science education | 2 | 5 | 0.658 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](keywords_files/figure-html/keywords-combinations-plot-1.png)

At least one of the eight keywords appears on 447 papers, in 47
combinations. The most frequent combinations contain a single keyword:
teacher professional development (73 papers), computer science education
(66) and programming education (57). The most frequent pair is teacher
professional development with computer science education (16 papers),
followed by programming education with elementary school students and
with Scratch (12 papers each).

## Period of use

The period of use of a keyword is summarised by the quartiles of the
publication years. At most five keywords are shown for each median year.

\
`timed`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"timing"``, n ``=`` ``15``, remove ``=`` ``"computational thinking"``)`\
`median_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"trend_topics"``)`\
`median_years`

| term | frequency | year_q1 | year_median | year_q3 | rank |
|:---|---:|---:|---:|---:|---:|
| curriculum development | 29 | 2015 | 2018 | 2020 | 1 |
| computer science education | 112 | 2016 | 2019 | 2023 | 1 |
| programming education | 129 | 2018 | 2020 | 2023 | 1 |
| Scratch | 48 | 2018 | 2020 | 2022 | 2 |
| abstraction | 47 | 2018 | 2020 | 2022 | 3 |
| junior high school students | 47 | 2016 | 2020 | 2022 | 4 |
| K-12 education | 42 | 2018 | 2020 | 2024 | 5 |
| teacher professional development | 118 | 2018 | 2021 | 2024 | 1 |
| elementary school students | 61 | 2019 | 2021 | 2024 | 2 |
| algorithmic thinking | 44 | 2019 | 2021 | 2025 | 3 |
| assessment of computational thinking | 38 | 2017 | 2021 | 2023 | 4 |
| high school students | 35 | 2019 | 2021 | 2023 | 5 |
| block-based programming | 47 | 2020 | 2022 | 2024 | 1 |
| problem solving | 39 | 2018 | 2022 | 2023 | 2 |
| decomposition | 38 | 2019 | 2022 | 2025 | 3 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](keywords_files/figure-html/keywords-timing-plot-1.png)

The median publication years of the 15 keywords shown range from 2018 to
2022. Curriculum development has the earliest median (2018), followed by
computer science education (2019). Block-based programming, problem
solving and decomposition have the latest (2022).

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"trends"``)``          ``# papers and share of each keyword and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"distribution"``)``    ``# number of keywords at each number of papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"terms"``)``            ``# publication years of all keywords`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``used``, case ``=`` ``"asis"``)``                      ``# keywords in the original capitals`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)``                                   ``# papers of each keyword and year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends_all_years``)``                         ``# papers of each keyword since 2007`

## References

Apiola, M., Saqr, M., & López-Pernas, S. (2023). The evolving themes of
computing education research: Trends, topic models, and emerging
research. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past,
present and future of computing education research: A global
perspective* (pp. 151–169). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_8>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Lex, A., Gehlenborg, N., Strobelt, H., Vuillemot, R., & Pfister, H.
(2014). UpSet: Visualization of intersecting sets. *IEEE Transactions on
Visualization and Computer Graphics, 20*(12), 1983–1992.
<https://doi.org/10.1109/TVCG.2014.2346248>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>
