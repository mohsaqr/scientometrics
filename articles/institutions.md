# The institutions of a field

The institutions of a field are the universities, institutes and other
organisations of the authors. This chapter describes institutional
output, trends in output, the concentration of output, and the joint
publications of the most productive institutions.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
The institutions of computing education research are described in Apiola
et al. (2022), and the contribution of the Global South in Agbo et
al. (2023).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
OpenAlex assigns each institution one identifier and one name; the
column `institutions` holds these names, each once per paper.
Institutions in exports that contain only addresses are extracted with
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
([Reading and preparing bibliographic
data](https://pak.dynasite.org/scientometrics/articles/reading-data.html#institutions-and-countries)).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Output and citation impact

Institutions are ranked by number of papers. Ages and citations per year
are computed to 2026.

\
`described`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, current_year ``=`` ``2026``)`\
`described`

**Institutions: 15 of 516**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | University of Florida | 32 | 4.21 | 2016 | 2026 | 11 | 76 | 462 | 14.44 | 15.62 | 12 | 2.58 | 2.58 |
| 2 | North Carolina State University | 25 | 3.29 | 2014 | 2026 | 10 | 59 | 726 | 29.04 | 12 | 11 | 2.02 | 4.60 |
| 3 | Michigan State University | 23 | 3.03 | 2016 | 2026 | 10 | 62 | 519 | 22.57 | 13.04 | 10 | 1.86 | 6.46 |
| 4 | University of Colorado Boulder | 21 | 2.76 | 2010 | 2023 | 10 | 43 | 1,513 | 72.05 | 4.76 | 17 | 1.70 | 8.16 |
| 5 | University of Chicago | 18 | 2.37 | 2012 | 2026 | 8 | 44 | 577 | 32.06 | 0 | 12 | 1.45 | 9.61 |
| 6 | Digital Promise | 15 | 1.97 | 2019 | 2026 | 8 | 41 | 98 | 6.53 | 26.67 | 5 | 1.21 | 10.82 |
| 7 | University of Eastern Finland | 13 | 1.71 | 2010 | 2025 | 10 | 31 | 467 | 35.92 | 0 | 8 | 1.05 | 11.87 |
| 8 | Carnegie Mellon University | 12 | 1.58 | 2007 | 2021 | 6 | 31 | 687 | 57.25 | 0 | 9 | 0.969 | 12.84 |
| 8 | Purdue University West Lafayette | 12 | 1.58 | 2009 | 2024 | 7 | 40 | 1,549 | 129.08 | 8.33 | 9 | 0.969 | 13.81 |
| 8 | SRI International | 12 | 1.58 | 2016 | 2026 | 8 | 41 | 437 | 36.42 | 0 | 10 | 0.969 | 14.78 |
| 11 | Stanford University | 11 | 1.45 | 2009 | 2023 | 7 | 32 | 853 | 77.55 | 0 | 9 | 0.889 | 15.67 |
| 11 | University of California, Irvine | 11 | 1.45 | 2021 | 2026 | 4 | 19 | 189 | 17.18 | 0 | 8 | 0.889 | 16.56 |
| 11 | University of Tübingen | 11 | 1.45 | 2019 | 2026 | 6 | 19 | 128 | 11.64 | 36.36 | 5 | 0.889 | 17.45 |
| 11 | Utah State University | 11 | 1.45 | 2010 | 2026 | 6 | 36 | 307 | 27.91 | 18.18 | 8 | 0.889 | 18.34 |
| 11 | Utrecht University | 11 | 1.45 | 2017 | 2026 | 8 | 22 | 192 | 17.45 | 9.09 | 6 | 0.889 | 19.22 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](institutions_files/figure-html/institutions-descriptives-plot-1.png)

The corpus contains 516 institutions. The University of Florida has the
largest output (32 papers, 4.21% of the corpus), followed by North
Carolina State University (25), Michigan State University (23), the
University of Colorado Boulder (21) and the University of Chicago (18).
The 15 most productive institutions account for 19.2% of all
institutional appearances. Citations per paper range from 6.53 (Digital
Promise, first paper in 2019) to 129.08 (Purdue University West
Lafayette, first paper in 2009) and are unadjusted for the age of the
papers. The University of Colorado Boulder has the highest h-index (17).

## Trends in output

The annual share of papers of each institution is tested with the
Mann-Kendall test and Sen’s slope, as defined in [The development of a
field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#trends).
The series starts in 2009, the first year of an unbroken sequence of
publication years.

\
`trends`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"tests"``)`\
`tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| University of Florida | 32 | 2009 | 2026 | 0 | 2.82 | 0.25 | 0 | 0.58 | 0.478 | 0.00873 | rising | 0.00873 | yes | 1.07 | 0.957 | 1.20 |
| Michigan State University | 23 | 2009 | 2026 | 0 | 2.82 | 0.217 | 0 | 0.408 | 0.499 | 0.00682 | rising | 0.00682 | yes | 1.10 | 0.993 | 1.23 |
| Digital Promise | 15 | 2009 | 2026 | 0 | 4.23 | 0.198 | 0 | 0.317 | 0.716 | 1.42e-04 | rising | 0.00503 | yes | 1.31 | 1.17 | 1.46 |
| North Carolina State University | 25 | 2009 | 2026 | 0 | 4.23 | 0.0534 | 0 | 0.379 | 0.268 | 0.152 | no trend shown | 0.152 |  | 1.01 | 0.904 | 1.12 |
| SRI International | 12 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.141 | 0.164 | 0.403 | no trend shown | 0.54 |  | 0.975 | 0.863 | 1.10 |
| Stanford University | 11 | 2009 | 2026 | 12.50 | 0 | 0 | -0.235 | 0 | -0.131 | 0.515 | no trend shown | 0.515 |  | 0.895 | 0.774 | 1.03 |
| University of Chicago | 18 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.278 | 0.249 | 0.195 | no trend shown | 0.195 |  | 1.02 | 0.881 | 1.19 |
| University of Eastern Finland | 13 | 2009 | 2026 | 0 | 0 | 0 | -0.156 | 0.159 | 0.108 | 0.578 | no trend shown | 0.578 |  | 0.958 | 0.861 | 1.07 |
| Purdue University West Lafayette | 12 | 2009 | 2026 | 25 | 0 | -0.237 | -0.784 | 0 | -0.474 | 0.0135 | falling | 0.0135 | yes | 0.802 | 0.651 | 0.987 |
| University of Colorado Boulder | 21 | 2009 | 2026 | 0 | 0 | -0.699 | -1.14 | 0 | -0.499 | 0.00682 | falling | 0.00176 | yes | 0.738 | 0.644 | 0.845 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)`

![](institutions_files/figure-html/institutions-trends-plot-1.png)

Three of the ten institutions show an increasing share and two a
decreasing share (unadjusted p-values). All five trends remain after
correction for serial dependence. Digital Promise increases by 0.198
percentage points per year (p = 0.000142; odds ratio 1.31, 95% CI 1.17
to 1.46). The University of Florida (0.25 points, p = 0.00873) and
Michigan State University (0.217 points, p = 0.00682) also increase; the
confidence intervals of both odds ratios include 1 (0.957 to 1.20 and
0.993 to 1.23), and the first papers of both institutions date from
2016. The University of Colorado Boulder (−0.699 points, p = 0.00682;
odds ratio CI 0.644 to 0.845) and Purdue University West Lafayette
(−0.237 points, p = 0.0135; CI 0.651 to 0.987) decrease.

## Distribution of output

The distribution of output is the number of papers per institution.

\
`spread`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"summary"``)`\
`spread_summary`

| measure | value |
|:--------|------:|
| n       |   516 |
| mean    |  2.40 |
| sd      |  3.13 |
| median  |     1 |
| q25     |     1 |
| q75     |     3 |
| p90     |     5 |
| p99     | 14.70 |
| max     |    32 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](institutions_files/figure-html/institutions-distribution-plot-1.png)

A single paper is recorded for 317 institutions (61.4%) and two papers
for 65. The median is 1 paper, the mean 2.40 and the maximum 32. The
figure omits the six institutions with 15 to 32 papers.

## Concentration of output

The Gini coefficient, derived from the Lorenz curve (Lorenz, 1905), the
Herfindahl-Hirschman index (HHI; Hirschman, 1964) and the effective
number of institutions are defined in [The sources of a
field](https://pak.dynasite.org/scientometrics/articles/sources.html#concentration).

\
`uneven`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"concentration"``)`\
`uneven`

**Concentration of institutions: 516 entries, 1,238 appearances**

| measure                  |   value |
|:-------------------------|--------:|
| entries                  |     516 |
| papers                   |   1,238 |
| gini                     |   0.467 |
| hhi                      | 0.00523 |
| effective_entries        |  191.10 |
| top_1_percent_share      |   10.82 |
| top_5_percent_share      |   27.38 |
| top_10_percent_share     |   41.03 |
| entries_for_half         |      79 |
| percent_entries_for_half |   15.31 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``uneven``)`

![](institutions_files/figure-html/institutions-concentration-plot-1.png)

The Gini coefficient is 0.467 and the HHI 0.00523, equivalent to 191.10
institutions of equal size. The largest 1%, 5% and 10% of the
institutions account for 10.82%, 27.38% and 41.03% of the 1,238
appearances. Half of the appearances belong to 79 institutions (15.31%).

## Productivity thresholds

The thresholds give the number of institutions with at least a given
number of papers and the share of the appearances held.

\
`counted`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`counted`

**Institutions with at least n papers: 516 entries, 1,238 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |     516 |             100 |  1,238 |           100 |
|          2 |     199 |           38.57 |    921 |         74.39 |
|          5 |      57 |           11.05 |    533 |         43.05 |
|         10 |      18 |            3.49 |    269 |         21.73 |
|         20 |       4 |           0.775 |    101 |          8.16 |
|         50 |       0 |               0 |      0 |             0 |
|        100 |       0 |               0 |      0 |             0 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``counted``)`

![](institutions_files/figure-html/institutions-thresholds-plot-1.png)

Two or more papers are recorded for 199 institutions (38.57%), which
account for 74.39% of the appearances; five or more for 57 institutions
(11.05%; 43.05% of appearances); and ten or more for 18 (3.49%; 21.73%).
Four institutions have at least 20 papers.

## Joint publication of the leading institutions

Each paper is classified by the exact combination of the eight most
productive institutions in the affiliations. The combinations are drawn
as an UpSet plot (Lex et al., 2014).

\
`together`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"combinations"``, n ``=`` ``15``)`\
`together`

**Combinations of the 8 most frequent institutions: 15 of 15, in 145
papers**

| rank | combination | entries | papers | percent_papers |
|---:|:---|---:|---:|---:|
| 1 | University of Florida | 1 | 24 | 3.16 |
| 2 | North Carolina State University | 1 | 23 | 3.03 |
| 3 | University of Colorado Boulder | 1 | 21 | 2.76 |
| 4 | Michigan State University | 1 | 17 | 2.24 |
| 5 | University of Chicago | 1 | 13 | 1.71 |
| 5 | University of Eastern Finland | 1 | 13 | 1.71 |
| 7 | Digital Promise | 1 | 12 | 1.58 |
| 8 | Carnegie Mellon University | 1 | 8 | 1.05 |
| 9 | University of Florida + Carnegie Mellon University | 2 | 4 | 0.526 |
| 10 | Michigan State University + University of Chicago | 2 | 3 | 0.395 |
| 11 | University of Florida + North Carolina State University | 2 | 2 | 0.263 |
| 11 | Michigan State University + Digital Promise | 2 | 2 | 0.263 |
| 13 | University of Florida + Michigan State University | 2 | 1 | 0.132 |
| 13 | University of Florida + University of Chicago | 2 | 1 | 0.132 |
| 13 | University of Chicago + Digital Promise | 2 | 1 | 0.132 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](institutions_files/figure-html/institutions-combinations-plot-1.png)

At least one of the eight institutions appears on 145 papers, in most
cases as the only one of the eight: the University of Florida on 24
papers and North Carolina State University on 23. The most frequent
pairs are the University of Florida with Carnegie Mellon University (4
papers) and Michigan State University with the University of Chicago (3
papers).

## Period of activity

The period of activity of an institution is summarised by the quartiles
of the publication years.

\
`timed`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"timing"``, n ``=`` ``15``)`\
`median_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"trend_topics"``)`\
`median_years`

| term                             | frequency | year_q1 | year_median | year_q3 | rank |
|:---------------------------------|----------:|--------:|------------:|--------:|-----:|
| University of Colorado Boulder   |        21 |    2013 |        2013 |    2015 |    1 |
| Purdue University West Lafayette |        12 |    2010 |        2014 |    2020 |    1 |
| Carnegie Mellon University       |        12 |    2012 |        2016 |    2017 |    1 |
| North Carolina State University  |        25 |    2019 |        2020 |    2021 |    1 |
| University of Chicago            |        18 |    2020 |        2020 |    2022 |    2 |
| University of Eastern Finland    |        13 |    2018 |        2020 |    2021 |    3 |
| SRI International                |        12 |    2018 |        2020 |    2021 |    4 |
| Stanford University              |        11 |    2015 |        2020 |    2020 |    5 |
| University of Florida            |        32 |    2020 |        2021 |    2023 |    1 |
| Utah State University            |        11 |    2020 |        2021 |    2022 |    2 |
| Michigan State University        |        23 |    2020 |        2022 |    2024 |    1 |
| University of California, Irvine |        11 |    2022 |        2022 |    2022 |    2 |
| Utrecht University               |        11 |    2020 |        2022 |    2024 |    3 |
| University of Tübingen           |        11 |    2020 |        2023 |    2026 |    1 |
| Digital Promise                  |        15 |    2022 |        2024 |    2025 |    1 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](institutions_files/figure-html/institutions-timing-plot-1.png)

The median publication years of the 15 institutions shown range from
2013 to 2024. The earliest are those of the University of Colorado
Boulder (2013), Purdue University West Lafayette (2014) and Carnegie
Mellon University (2016). North Carolina State University, the
University of Chicago, the University of Eastern Finland, SRI
International and Stanford University have a median of 2020. The
University of Florida and Utah State University have a median of 2021;
Michigan State University, the University of California, Irvine, and
Utrecht University of 2022; the University of Tübingen of 2023; and
Digital Promise of 2024.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"trends"``)``          ``# papers and share of each institution and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"distribution"``)``    ``# number of institutions at each number of papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"terms"``)``            ``# publication years of all institutions`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``, type ``=`` ``"treemap"``)``              ``# output as a treemap`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, type ``=`` ``"lines"``)``                   ``# all institutions in one panel`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, type ``=`` ``"highlight"``)``               ``# each institution against the others in grey`

## References

Agbo, F. J., Ntinda, M., López-Pernas, S., Saqr, M., & Apiola, M.
(2023). Computing education research in the Global South. In M. Apiola,
S. López-Pernas, & M. Saqr (Eds.), *Past, present and future of
computing education research: A global perspective* (pp. 311–333).
Springer. <https://doi.org/10.1007/978-3-031-25336-2_15>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Hirschman, A. O. (1964). The paternity of an index. *The American
Economic Review, 54*(5), 761–762.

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

Lorenz, M. O. (1905). Methods of measuring the concentration of wealth.
*Publications of the American Statistical Association, 9*(70), 209–219.
<https://doi.org/10.1080/15225437.1905.10503443>
