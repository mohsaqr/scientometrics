# The sources of a field

The sources of a field are the journals and conference proceedings in
which the papers appear. This chapter describes the output and citation
impact of sources, trends in output, and the concentration of papers in
a small number of sources.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Related studies describe the venues of computing education research
(Apiola et al., 2022, 2023) and the SIGCSE technical symposium
(López-Pernas, Apiola, et al., 2023).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
The papers come from eleven venues of computing education research
selected before collection. Measures of scattering and concentration
therefore describe the distribution of papers among these eleven venues;
papers published elsewhere are outside the corpus.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Output and citation impact

Sources are ranked by number of papers. Ages and citations per year are
computed to 2026.

\
`described`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"descriptives"``, current_year ``=`` ``2026``)`\
`described`

**Sources: 11 of 11**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 36.97 | 2007 | 2026 | 19 | 786 | 7,139 | 25.41 | 15.66 | 41 | 36.97 | 36.97 |
| 2 | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 14.21 | 2009 | 2026 | 18 | 307 | 2,380 | 22.04 | 15.74 | 22 | 14.21 | 51.18 |
| 3 | Workshop in Primary and Secondary Computing Education | 67 | 8.82 | 2012 | 2026 | 14 | 184 | 2,210 | 32.99 | 11.94 | 19 | 8.82 | 60 |
| 4 | Informatics in Education | 63 | 8.29 | 2014 | 2026 | 13 | 160 | 2,546 | 40.41 | 3.17 | 29 | 8.29 | 68.29 |
| 5 | Computer Science Education | 61 | 8.03 | 2010 | 2026 | 13 | 202 | 2,156 | 35.34 | 14.75 | 22 | 8.03 | 76.32 |
| 6 | ACM Conference on International Computing Education Research (ICER) | 49 | 6.45 | 2013 | 2026 | 13 | 119 | 1,062 | 21.67 | 18.37 | 14 | 6.45 | 82.76 |
| 7 | Koli Calling International Conference on Computing Education Research | 44 | 5.79 | 2013 | 2026 | 14 | 102 | 1,107 | 25.16 | 20.45 | 14 | 5.79 | 88.55 |
| 8 | ACM Transactions on Computing Education | 40 | 5.26 | 2011 | 2026 | 11 | 146 | 2,456 | 61.40 | 17.50 | 21 | 5.26 | 93.82 |
| 9 | International Journal of Computer Science Education in Schools | 33 | 4.34 | 2017 | 2024 | 8 | 99 | 873 | 26.45 | 6.06 | 15 | 4.34 | 98.16 |
| 10 | ACM Global Computing Education Conference (CompEd) | 10 | 1.32 | 2019 | 2023 | 2 | 34 | 75 | 7.50 | 10 | 6 | 1.32 | 99.47 |
| 11 | Australasian Computing Education Conference | 4 | 0.526 | 2015 | 2022 | 4 | 15 | 87 | 21.75 | 0 | 4 | 0.526 | 100.00 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](sources_files/figure-html/sources-descriptives-plot-1.png)

The SIGCSE technical symposium published 281 of the 760 papers (36.97%)
and ITiCSE 108 (14.21%). Six venues published 40 to 67 papers each. The
smallest are the Global Computing Education Conference (10 papers) and
the Australasian Computing Education Conference (4). Citations per paper
are highest in three journals: ACM Transactions on Computing Education
(61.40), Informatics in Education (40.41) and Computer Science Education
(35.34). The corresponding values are 25.41 for SIGCSE and 22.04 for
ITiCSE.

## Trends in output

The annual share of papers of each source is tested with the
Mann-Kendall test and Sen’s slope, as defined in [The development of a
field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#trends).
The series starts in 2009, the first year of an unbroken sequence of
publication years.

\
`trends`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"tests"``)`\
`tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Computer Science Education | 61 | 2009 | 2026 | 0 | 16.90 | 0.699 | 0.321 | 1.11 | 0.534 | 0.00279 | rising | 0.00279 | yes | 1.18 | 1.06 | 1.30 |
| Informatics in Education | 63 | 2009 | 2026 | 0 | 9.86 | 0.656 | 0.206 | 1.10 | 0.521 | 0.00357 | rising | 0.00357 | yes | 1.08 | 0.983 | 1.18 |
| ACM Transactions on Computing Education | 40 | 2009 | 2026 | 0 | 12.68 | 0.413 | 0 | 0.798 | 0.366 | 0.0459 | rising | 0.0459 | yes | 1.13 | 0.979 | 1.30 |
| International Journal of Computer Science Education in Schools | 33 | 2009 | 2026 | 0 | 0 | 0.379 | 0 | 0.703 | 0.445 | 0.0191 | rising | 0.0191 | yes | 1.07 | 0.954 | 1.19 |
| Koli Calling International Conference on Computing Education Research | 44 | 2009 | 2026 | 0 | 7.04 | 0.297 | 0.0196 | 0.505 | 0.41 | 0.022 | rising | 0.022 | yes | 1.01 | 0.913 | 1.12 |
| ACM Conference on International Computing Education Research (ICER) | 49 | 2009 | 2026 | 0 | 4.23 | 0 | -0.573 | 0.556 | 0.0678 | 0.73 | no trend shown | 0.788 |  | 0.958 | 0.887 | 1.04 |
| ACM Global Computing Education Conference (CompEd) | 10 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.211 | 0.327 | no trend shown | 0.411 |  | 1.09 | 0.807 | 1.47 |
| Australasian Computing Education Conference | 4 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.144 | 0.495 | no trend shown | 0.495 |  | 0.971 | 0.795 | 1.19 |
| Workshop in Primary and Secondary Computing Education | 67 | 2009 | 2026 | 0 | 9.86 | 0 | -1.24 | 0.635 | -0.0333 | 0.879 | no trend shown | 0.879 |  | 0.966 | 0.893 | 1.04 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 2009 | 2026 | 25 | 8.45 | -0.662 | -1.31 | -0.117 | -0.373 | 0.0324 | falling | 0.0339 | yes | 0.977 | 0.921 | 1.04 |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 278 | 2009 | 2026 | 75 | 30.99 | -2.11 | -3.13 | -0.787 | -0.498 | 0.00447 | falling | 0.00447 | yes | 0.937 | 0.884 | 0.993 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"percent"``)`

![](sources_files/figure-html/sources-trends-percent-1.png)

Five sources show an increasing share and two a decreasing share
(unadjusted p-values). All seven trends remain after correction for
serial dependence. The share of SIGCSE decreases by 2.11 percentage
points per year (95% CI 0.79 to 3.13), from 75% in 2009 to 31.0% in
2026, while the annual number of SIGCSE papers increases from 6 to 22.
The share of ITiCSE decreases by 0.66 points per year. Computer Science
Education has the largest increase (0.70 points per year, 95% CI 0.32 to
1.11), followed by Informatics in Education (0.66) and ACM Transactions
on Computing Education (0.41). The confidence interval of the odds ratio
excludes 1 for Computer Science Education (1.06 to 1.30) and SIGCSE
(0.88 to 0.99).

The founding of a venue during the period contributes to the trends. The
International Journal of Computer Science Education in Schools has
papers in the corpus from 2017 and a share of zero in earlier years.

## Bradford’s law

Bradford’s law (Bradford, 1934/1985) describes the scattering of papers
over sources. Sources are ranked by number of papers and divided into
three zones, each with about one third of the papers. The numbers of
sources in the zones follow

``` math
n_1 : n_2 : n_3 = 1 : k : k^2 ,
```

where $`n_z`$ is the number of sources in zone $`z`$ and $`k`$ the
Bradford multiplier, computed as the mean of the two ratios between
consecutive zones. In the graphical form of the law, the cumulative
number of papers $`R(r)`$ of the $`r`$ most productive sources increases
with the logarithm of the rank,

``` math
R(r) = a + b \ln r ,
```

with $`a`$ and $`b`$ estimated by least squares. The distance between
the observed and the fitted cumulative shares is descriptive; the
distribution of this distance under the law is unknown.

\
`bradford`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"bradford"``)`\
`zones`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``bradford``, table ``=`` ``"zones"``)`\
`zones`

| zone   | sources | percent_sources | papers | percent_papers |
|:-------|--------:|----------------:|-------:|---------------:|
| Zone 1 |       1 |            9.09 |    281 |          36.97 |
| Zone 2 |       3 |           27.27 |    238 |          31.32 |
| Zone 3 |       7 |           63.64 |    241 |          31.71 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``bradford``)`

![](sources_files/figure-html/sources-bradford-plot-1.png)

The core zone contains one source, SIGCSE, with 37.0% of the papers. The
second zone contains three sources (ITiCSE, the Workshop in Primary and
Secondary Computing Education and Informatics in Education; 31.3%) and
the third zone seven sources (31.7%). The multiplier is 2.67. The fitted
line explains 98.5% of the variance of the cumulative counts, with a
maximum distance of 0.044 between observed and fitted cumulative shares.
The fit rests on eleven preselected sources. A test of the law requires
a corpus collected by subject from all sources.

## Citation indices

The h, g, m and i10 indices are defined in [The authors of a
field](https://pak.dynasite.org/scientometrics/articles/authors.html#h-index).
The m-index is computed to 2026.

\
`impact`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"hindex"``, current_year ``=`` ``2026``)`\
`impact`

**h-index of sources: 11 of 11**

| name | h_index | g_index | m_index | i10_index | citations | papers | first_year |
|:---|---:|---:|---:|---:|---:|---:|---:|
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 41 | 77 | 2.05 | 124 | 7,139 | 281 | 2007 |
| Informatics in Education | 29 | 50 | 2.23 | 45 | 2,546 | 63 | 2014 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 22 | 47 | 1.22 | 40 | 2,380 | 108 | 2009 |
| Computer Science Education | 22 | 46 | 1.29 | 36 | 2,156 | 61 | 2010 |
| ACM Transactions on Computing Education | 21 | 40 | 1.31 | 27 | 2,456 | 40 | 2011 |
| Workshop in Primary and Secondary Computing Education | 19 | 46 | 1.27 | 31 | 2,210 | 67 | 2012 |
| International Journal of Computer Science Education in Schools | 15 | 29 | 1.50 | 22 | 873 | 33 | 2017 |
| Koli Calling International Conference on Computing Education Research | 14 | 33 | 1 | 18 | 1,107 | 44 | 2013 |
| ACM Conference on International Computing Education Research (ICER) | 14 | 32 | 1 | 16 | 1,062 | 49 | 2013 |
| ACM Global Computing Education Conference (CompEd) | 6 | 8 | 0.75 | 2 | 75 | 10 | 2019 |
| Australasian Computing Education Conference | 4 | 4 | 0.333 | 3 | 87 | 4 | 2015 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``impact``)`

![](sources_files/figure-html/sources-hindex-plot-1.png)

SIGCSE has the highest h-index (41, from 281 papers), followed by
Informatics in Education (29, from 63 papers). Informatics in Education
has the highest m-index (2.23), with a first paper in 2014. ITiCSE and
Computer Science Education have an h-index of 22, from 108 and 61
papers, and ACM Transactions on Computing Education of 21, from 40
papers. The h-index increases with the number of papers.

## Distribution of output

The distribution of output is the number of papers per source.

\
`spread`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"summary"``)`\
`spread_summary`

| measure |  value |
|:--------|-------:|
| n       |     11 |
| mean    |  69.09 |
| sd      |  75.79 |
| median  |     49 |
| q25     |  36.50 |
| q75     |     65 |
| p90     |    108 |
| p99     | 263.70 |
| max     |    281 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](sources_files/figure-html/sources-distribution-plot-1.png)

Output ranges from 4 to 281 papers per source, with a mean of 69.09 and
a median of 49. The figure omits SIGCSE (281 papers).

## Concentration of output

Concentration is the inequality of the distribution of papers over
sources. With $`x_i`$ the number of papers of source $`i`$ in ascending
order, $`n`$ sources and $`T`$ papers in total, the Gini coefficient is

``` math
G = \frac{\sum_{i=1}^{n} (2i - n - 1)\, x_i}{n T} ,
```

twice the area between the Lorenz curve (Lorenz, 1905) and the line of
equal shares. The coefficient is 0 when all sources have the same number
of papers and $`(n - 1)/n`$ when one source has all papers. The
Herfindahl-Hirschman index (Hirschman, 1964) is the sum of the squared
shares,

``` math
\text{HHI} = \sum_i (x_i / T)^2 ,
```

and the effective number of sources is $`1/\text{HHI}`$, the number of
sources of equal size with the same concentration. The share of the
largest sources and the smallest number of sources with half of the
papers complete the measures.

Confidence intervals of the HHI and the effective number are obtained
from 1,000 bootstrap samples of the papers (`boot = 1000`). Each sample
is measured with Simpson’s unbiased estimate of the index, and the
percentile limits are centred on the observed value. The intervals refer
to the literature from which the papers are a sample; the value for the
corpus has no sampling error. `share` sets the proportions of the
largest sources.

\
`uneven`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"concentration"``, share ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.1``, ``0.25``, ``0.5``)``, boot ``=`` ``1000``,`\
`                  seed ``=`` ``2026``)`\
`uneven`

**Concentration of sources: 11 entries, 760 appearances; 95% intervals
from 1000 draws**

| measure | value | conf_low | conf_high | note |
|:---|---:|---:|---:|:---|
| entries | 11 |  |  |  |
| papers | 760 |  |  |  |
| gini | 0.465 |  |  |  |
| hhi | 0.19 | 0.17 | 0.209 | interval for the literature the papers are a sample of; 0.189 without the bias of a sample |
| effective_entries | 5.25 | 4.78 | 5.87 | 1 / the limits of hhi |
| top_10_percent_share | 51.18 |  |  |  |
| top_25_percent_share | 60 |  |  |  |
| top_50_percent_share | 82.76 |  |  |  |
| entries_for_half | 2 |  |  | no interval: a sample misses the entries with few papers, and no bootstrap interval covers the number |
| percent_entries_for_half | 18.18 |  |  |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``uneven``)`

![](sources_files/figure-html/sources-concentration-plot-1.png)

The Gini coefficient is 0.465; the maximum for eleven sources is 10/11.
The HHI is 0.19 (95% CI 0.17 to 0.209), equivalent to 5.25 sources of
equal size (4.78 to 5.87). SIGCSE and ITiCSE together account for half
of the papers. The three largest sources account for 60% of the papers
and the six largest for 82.76%.

## Productivity thresholds

The thresholds give the number of sources with at least a given number
of papers and the share of the papers held.

\
`counted`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`counted`

**Sources with at least n papers: 11 entries, 760 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |      11 |             100 |    760 |           100 |
|          2 |      11 |             100 |    760 |           100 |
|          5 |      10 |           90.91 |    756 |         99.47 |
|         10 |      10 |           90.91 |    756 |         99.47 |
|         20 |       9 |           81.82 |    746 |         98.16 |
|         50 |       5 |           45.45 |    580 |         76.32 |
|        100 |       2 |           18.18 |    389 |         51.18 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``counted``)`

![](sources_files/figure-html/sources-thresholds-plot-1.png)

Five or more papers are recorded for 10 of the 11 sources (99.47% of the
papers), 50 or more for five sources (76.32%), and 100 or more for two
(51.18%).

## Period of activity

The period of activity of a source is summarised by the quartiles of the
publication years.

\
`timed`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"timing"``)`\
`median_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"trend_topics"``)`\
`median_years`

| term | frequency | year_q1 | year_median | year_q3 | rank |
|:---|---:|---:|---:|---:|---:|
| ACM Conference on International Computing Education Research (ICER) | 49 | 2017 | 2019 | 2022 | 1 |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 2016 | 2020 | 2023 | 1 |
| Workshop in Primary and Secondary Computing Education | 67 | 2015 | 2020 | 2023 | 2 |
| Koli Calling International Conference on Computing Education Research | 44 | 2017 | 2020 | 2023 | 3 |
| Australasian Computing Education Conference | 4 | 2019 | 2020 | 2021 | 4 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 2017 | 2021 | 2023 | 1 |
| Informatics in Education | 63 | 2019 | 2021 | 2024 | 2 |
| International Journal of Computer Science Education in Schools | 33 | 2019 | 2021 | 2023 | 3 |
| Computer Science Education | 61 | 2021 | 2023 | 2025 | 1 |
| ACM Transactions on Computing Education | 40 | 2019 | 2023 | 2025 | 2 |
| ACM Global Computing Education Conference (CompEd) | 10 | 2019 | 2023 | 2023 | 3 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](sources_files/figure-html/sources-timing-plot-1.png)

Median publication years range from 2019 to 2023. ICER has the earliest
median (2019), followed by SIGCSE, the Workshop in Primary and Secondary
Computing Education, Koli Calling and the Australasian Computing
Education Conference (2020). Computer Science Education, ACM
Transactions on Computing Education and the Global Computing Education
Conference have the latest median (2023).

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"trends"``)``          ``# papers and share of each source and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``bradford``, table ``=`` ``"sources"``)``       ``# rank, cumulative papers and zone of each source`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``bradford``, table ``=`` ``"fit"``)``           ``# fitted line, multiplier and distance`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"distribution"``)``    ``# number of sources at each number of papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"terms"``)``            ``# publication years of all sources`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)``                                   ``# papers of each source and year`

## References

Apiola, M., López-Pernas, S., & Saqr, M. (2023). The venues that shaped
computing education research: Dissemination under the lens. In M.
Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past, present and future of
computing education research: A global perspective* (pp. 121–150).
Springer. <https://doi.org/10.1007/978-3-031-25336-2_7>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Bradford, S. C. (1985). Sources of information on specific subjects.
*Journal of Information Science, 10*(4), 176–180. (Original work
published 1934) <https://doi.org/10.1177/016555158501000407>

Hirschman, A. O. (1964). The paternity of an index. *The American
Economic Review, 54*(5), 761–762.

López-Pernas, S., Apiola, M., Saqr, M., Pears, A., & Tedre, M. (2023). A
scientometric perspective on the evolution of the SIGCSE technical
symposium: 1970–2021. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.),
*Past, present and future of computing education research: A global
perspective* (pp. 193–212). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_10>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Lorenz, M. O. (1905). Methods of measuring the concentration of wealth.
*Publications of the American Statistical Association, 9*(70), 209–219.
<https://doi.org/10.1080/15225437.1905.10503443>
