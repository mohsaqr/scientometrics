# The conceptual structure of a field

The conceptual structure of a field is the set of topics studied and the
relations among the topics. Co-word analysis (Callon et al., 1983)
derives this structure from the keywords of the papers: keywords that
occur on the same papers form themes. This chapter maps the themes of a
corpus, the position of the keywords on a plane, and the evolution of
the themes over three periods.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Related studies describe the themes of computing education research
(Apiola et al., 2022, 2023) and of research on learning and individual
differences (Bobrowicz et al., 2024).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
The keywords are assigned by OpenAlex; singular and plural forms were
not merged. The search term *computational thinking* is a keyword of
nearly every paper and is excluded from each analysis with `remove`.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Strategic diagram of the themes

Themes are communities of the keyword network, in which two keywords are
linked when both occur on the same paper. The weight $`w_{ij}`$ of a
link is the association strength ([Bibliometric
networks](https://pak.dynasite.org/scientometrics/articles/networks.html#normalisation)).
The communities are detected with the Louvain method (Blondel et al.,
2008) in a network of the 250 most frequent keywords. Each theme $`T`$
has a centrality, the strength of the links to the rest of the network,
and a density, the strength of the links within the theme (Callon et
al., 1991):

``` math
c_T = \sum_{i \in T,\, j \notin T} w_{ij}, \qquad
d_T = 100\, \frac{\sum_{i, j \in T,\, i < j} w_{ij}}{|T|},
```

where $`|T|`$ is the number of keywords of the theme. The strategic
diagram places the themes by the ranks of both measures and divides the
plane at the mean ranks into four quadrants:

| Quadrant                     | Centrality | Density |
|------------------------------|------------|---------|
| Motor themes                 | high       | high    |
| Basic themes                 | high       | low     |
| Niche themes                 | low        | high    |
| Emerging or declining themes | low        | low     |

`n_labels = 3` labels each theme with the three leading keywords, by
share of papers and PageRank.

\
`mapped`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"map"``, n_labels ``=`` ``3``, remove ``=`` ``"computational thinking"``, seed ``=`` ``1234``)`\
`mapped_themes`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``mapped``, table ``=`` ``"themes"``)`\
`mapped_themes`

| cluster | name | label | words | frequency | centrality | density | rank_centrality | rank_density | quadrant | seed_stability |
|---:|:---|:---|---:|---:|---:|---:|---:|---:|:---|---:|
| 1 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION; ELEMENTARY SCHOOL STUDENTS; BLOCK-BASED PROGRAMMING | 67 | 816 | 10.18 | 8.54 | 4 | 3 | motor | 0.61 |
| 2 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT; K-12 EDUCATION; PRE-SERVICE TEACHERS | 70 | 729 | 9.45 | 9.68 | 3 | 4 | motor | 0.818 |
| 3 | ABSTRACTION | ABSTRACTION; JUNIOR HIGH SCHOOL STUDENTS; ALGORITHMIC THINKING | 52 | 644 | 9.16 | 8.21 | 2 | 2 | emerging or declining | 0.532 |
| 4 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION; STUDENT MOTIVATION; INTRODUCTORY PROGRAMMING | 61 | 623 | 8.87 | 7.86 | 1 | 1 | emerging or declining | 0.532 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``mapped``)`

![](conceptual-structure_files/figure-html/map-plot-1.png)

The 250 keywords form four themes of 52 to 70 keywords. Two are motor
themes: programming education, with the highest centrality (10.18), and
teacher professional development, with the highest density (9.68).
Abstraction and computer science education are in the quadrant of
emerging or declining themes. The quadrants are relative to the four
themes, and the centralities differ little (8.87 to 10.18). The diagram
describes positions in the network over all years and gives no evidence
of decline.

## Stability of the themes across random starts

The Louvain method starts from a random order of the keywords, and the
themes can differ between starts. The analysis uses ten starts and keeps
the partition with the highest modularity. The agreement of each other
partition with the partition kept is measured by the adjusted Rand index
and the normalised mutual information, both equal to 1 for identical
partitions.

\
`stability`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``mapped``, table ``=`` ``"stability"``)`\
`stability`

| run | seed | clusters | modularity | adjusted_rand |   nmi | kept |
|----:|-----:|---------:|-----------:|--------------:|------:|:-----|
|   1 | 1234 |        6 |      0.221 |         0.419 | 0.396 | no   |
|   2 | 1235 |        6 |       0.22 |         0.504 | 0.498 | no   |
|   3 | 1236 |        5 |      0.222 |         0.484 | 0.486 | no   |
|   4 | 1237 |        5 |      0.219 |         0.453 | 0.441 | no   |
|   5 | 1238 |        5 |      0.225 |         0.529 | 0.523 | no   |
|   6 | 1239 |        4 |      0.225 |             1 |     1 | yes  |
|   7 | 1240 |        5 |      0.223 |         0.344 |  0.33 | no   |
|   8 | 1241 |        7 |      0.222 |         0.506 | 0.539 | no   |
|   9 | 1242 |        6 |      0.223 |         0.557 |  0.56 | no   |
|  10 | 1243 |        6 |      0.218 |         0.495 | 0.464 | no   |

The ten starts give four to seven themes. Modularity is nearly constant
(0.218 to 0.225), and the adjusted Rand indices range from 0.344 to
0.557. The network therefore has no single clear partition. The column
`seed_stability` of the themes measures how consistently the keywords of
a theme are grouped together across starts: 0.818 for teacher
professional development, 0.610 for programming education, and 0.532 for
abstraction and for computer science education.

The analysis is repeated with thirty starts (`runs = 30`).

\
`wider`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"map"``, runs ``=`` ``30``, n_labels ``=`` ``3``, remove ``=`` ``"computational thinking"``, seed ``=`` ``1234``)`\
`wider_themes`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``wider``, table ``=`` ``"themes"``)`\
`wider_themes`

| cluster | name | label | words | frequency | centrality | density | rank_centrality | rank_density | quadrant | seed_stability |
|---:|:---|:---|---:|---:|---:|---:|---:|---:|:---|---:|
| 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT; COMPUTER SCIENCE EDUCATION; K-12 EDUCATION | 78 | 953 | 10.00 | 9.72 | 6 | 6 | motor | 0.701 |
| 2 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION; ELEMENTARY SCHOOL STUDENTS; SCRATCH | 60 | 707 | 9.51 | 7.97 | 5 | 3 | basic | 0.647 |
| 3 | ABSTRACTION | ABSTRACTION; JUNIOR HIGH SCHOOL STUDENTS; ALGORITHMIC THINKING | 51 | 632 | 9.43 | 8.05 | 4 | 4 | motor | 0.568 |
| 4 | STUDENT MOTIVATION | STUDENT MOTIVATION; INTRODUCTORY PROGRAMMING; SCAFFOLDING | 48 | 443 | 6.72 | 8.15 | 3 | 5 | niche | 0.536 |
| 5 | UNDERREPRESENTED STUDENTS | UNDERREPRESENTED STUDENTS; WIDENING PARTICIPATION; CULTURALLY RESPONSIVE TEAC... | 8 | 48 | 1.46 | 5.97 | 2 | 1 | emerging or declining | 0.193 |
| 6 | SCIENCE EDUCATION | SCIENCE EDUCATION; ACTIVE LEARNING; INTERDISCIPLINARY COMPUTING | 5 | 29 | 1.28 | 6.73 | 1 | 2 | emerging or declining | 0.158 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``wider``)`

![](conceptual-structure_files/figure-html/map-runs-plot-1.png)

The partition kept has six themes. Teacher professional development,
programming education and abstraction are again present, as the three
largest themes. Computer science education joins teacher professional
development, and student motivation forms a niche theme with
introductory programming and scaffolding. Abstraction becomes a motor
theme and programming education a basic theme. The two small themes,
underrepresented students (8 keywords) and science education (5
keywords), have seed stabilities of 0.193 and 0.158. The three large
themes are robust to the number of starts. The quadrants and the small
themes vary.

## Map of the keywords

Multiple correspondence analysis places keywords that occur on the same
papers close together on a plane. Each keyword is a variable with two
categories, present and absent. This coding inflates the total inertia,
and the eigenvalues $`\lambda`$ are corrected with Benzécri’s formula.
With $`Q`$ keywords,

``` math
\tilde\lambda = \left(\frac{Q}{Q - 1}\right)^2 \left(\lambda - \frac{1}{Q}\right)^2 \quad
\text{for } \lambda > \frac{1}{Q},
```

and 0 otherwise. The keywords are clustered on the first two dimensions
with Ward’s criterion (`linkage = "ward.D2"`). `min_degree = 25` keeps
the keywords of at least 25 papers.

\
`structured`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"structure"``, min_degree ``=`` ``25``, linkage ``=`` ``"ward.D2"``,`\
`                     remove ``=`` ``"computational thinking"``)`\
`structured_clusters`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"clusters"``)`\
`structured_clusters`

| cluster | terms | dim1 | dim2 | top_terms |
|---:|---:|---:|---:|:---|
| 1 | 16 | 0.162 | -0.61 | programming education; elementary school students; Scratch |
| 2 | 8 | -0.412 | 0.944 | teacher professional development; computer science education; K-12 education |
| 3 | 3 | 2.57 | 0.408 | abstraction; algorithmic thinking; decomposition |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``structured``)`

![](conceptual-structure_files/figure-html/structure-plot-1.png)

The first two dimensions account for 50.2% and 23.9% of the corrected
inertia (7.06% and 6.02% uncorrected). The 27 keywords form three
clusters:

- programming in school (16 keywords), with programming education,
  elementary school students, Scratch, block-based programming and
  game-based learning;
- teachers and the curriculum (8 keywords), with teacher professional
  development, computer science education, K-12 education, pre-service
  teachers and curriculum integration;
- concepts of computational thinking (3 keywords): abstraction,
  algorithmic thinking and decomposition.

The first dimension separates the concepts from the other keywords. The
second separates programming in school from teachers and the curriculum.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``structured``, type ``=`` ``"dendrogram"``)`

![](conceptual-structure_files/figure-html/structure-dendrogram-1.png)

In the dendrogram, the three concepts join the other keywords at the
last merge.

The analysis is repeated with the keywords of at least 30 papers.

\
`narrower`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"structure"``, min_degree ``=`` ``30``, linkage ``=`` ``"ward.D2"``,`\
`                   remove ``=`` ``"computational thinking"``)`\
`narrower_clusters`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``narrower``, table ``=`` ``"clusters"``)`\
`narrower_clusters`

| cluster | terms | dim1 | dim2 | top_terms |
|---:|---:|---:|---:|:---|
| 1 | 8 | -0.095 | 0.824 | programming education; elementary school students; Scratch |
| 2 | 6 | -0.159 | -0.723 | teacher professional development; computer science education; K-12 education |
| 3 | 3 | 2.47 | 0.283 | abstraction; algorithmic thinking; decomposition |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``narrower``)`

![](conceptual-structure_files/figure-html/structure-narrower-plot-1.png)

The 17 remaining keywords form three clusters with the same leading
keywords: programming in school (8 keywords), teachers and the
curriculum (6) and the three concepts. High school students and student
motivation are now in the cluster of teachers and the curriculum. The
concepts lie on the positive side of the first dimension; the sign of a
dimension is arbitrary.

## Evolution of the themes

The themes of each period are mapped from the papers of that period, and
themes of successive periods are linked by shared keywords (Cobo et al.,
2011). For two themes $`A`$ and $`B`$ with $`k`$ shared keywords, the
inclusion index is $`k / \min(|A|, |B|)`$. The weighted inclusion index
counts the papers of the shared keywords. The lineage strength is the
mean of the weighted inclusion index and an index of shared PageRank.

`years = c(2015, 2020)` sets the last years of the first two periods,
which gives periods of 127, 250 and 383 papers. The figure shows links
with a lineage strength of at least 0.2 (`min_flow`).

\
`evolved`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"evolution"``, years ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2020``)``, min_flow ``=`` ``0.2``,`\
`                  remove ``=`` ``"computational thinking"``, seed ``=`` ``1234``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``evolved``)`

![](conceptual-structure_files/figure-html/evolution-plot-1.png)

The periods have 10, 8 and 7 themes. The themes of 2007-2015 are small
(at most 13 keywords), because 158 of the 250 keywords occur on fewer
than two papers and are excluded from the measures.

Teacher professional development is the theme with the highest frequency
in each period (60, 238 and 536), a motor theme in the first two periods
and a basic theme in the third. Programming education is also present in
all three periods. The strongest link connects computer science
education in 2007-2015 and 2016-2020 (5 shared keywords, weighted
inclusion 0.704); in 2021-2026 this theme continues in teacher
professional development. Abstraction, a niche theme in 2007-2015 and a
motor theme in 2016-2020, divides into algorithmic thinking and
unplugged activities.

Three themes of 2021-2026 have no link of at least 0.2 to an earlier
theme: debugging, the assessment of computational thinking, and K-12
computer science education. Debugging is the only motor theme of this
period. Algorithmic thinking and the assessment of computational
thinking are in the quadrant of emerging or declining themes with
frequencies of 178 and 171; the quadrant expresses a position among the
themes of the period and is independent of size. Seed stability ranges
from 0.251 (algorithmic thinking, 2016-2020) to 0.857 (teacher
professional development, 2021-2026).

## Renewal of the vocabulary

The overlap of two periods is the number of keywords present in both.
The stability of the vocabulary is the Jaccard index,
$`k / (|A| + |B| - k)`$, with $`A`$ and $`B`$ the keywords of the two
periods and $`k`$ the number of shared keywords.

\
`overlap`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"overlap"``)`\
`overlap`

| period_from | period_to | keywords_from | keywords_to | shared | discontinued | new | stability | percent_new |
|:---|:---|---:|---:|---:|---:|---:|---:|---:|
| 2007-2015 | 2016-2020 | 507 | 977 | 181 | 326 | 796 | 0.139 | 81.47 |
| 2016-2020 | 2021-2026 | 977 | 1,402 | 358 | 619 | 1,044 | 0.177 | 74.47 |

Of the 977 keywords of 2016-2020, 81.47% are absent from 2007-2015. Of
the 1,402 keywords of 2021-2026, 74.47% are absent from 2016-2020. The
stability of the vocabulary increases from 0.139 to 0.177.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``mapped``, table ``=`` ``"words"``)``              ``# theme, papers and PageRank of each keyword`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``mapped``, table ``=`` ``"links"``)``              ``# links of the keyword network`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``mapped``, table ``=`` ``"papers"``)``             ``# theme assigned to each paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``mapped``, table ``=`` ``"shares"``)``             ``# share of each theme in each paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"term_map"``)``       ``# coordinates and cluster of each keyword`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"dimensions"``)``     ``# inertia of each dimension`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"documents"``)``      ``# coordinates of each paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"contributing"``)``   ``# papers with the largest contribution to each cluster`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"cited"``)``          ``# most cited papers of each cluster`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"dendrogram"``)``     ``# merges of the clustering`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"themes"``)``            ``# themes of each period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"evolution"``)``         ``# links between themes of successive periods`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"periods"``)``           ``# papers, keywords and themes of each period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"stability"``)``         ``# random starts of each period`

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

Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
Fast unfolding of communities in large networks. *Journal of Statistical
Mechanics: Theory and Experiment, 2008*(10), P10008.
<https://doi.org/10.1088/1742-5468/2008/10/P10008>

Bobrowicz, K., López-Pernas, S., Teuber, Z., Saqr, M., & Greiff, S.
(2024). Prospects in the field of learning and individual differences:
Examining the past to forecast the future using bibliometrics. *Learning
and Individual Differences, 109*, 102399.
<https://doi.org/10.1016/j.lindif.2023.102399>

Callon, M., Courtial, J.-P., & Laville, F. (1991). Co-word analysis as a
tool for describing the network of interactions between basic and
technological research: The case of polymer chemistry. *Scientometrics,
22*(1), 155–205. <https://doi.org/10.1007/BF02019280>

Callon, M., Courtial, J.-P., Turner, W. A., & Bauin, S. (1983). From
translations to problematic networks: An introduction to co-word
analysis. *Social Science Information, 22*(2), 191–235.
<https://doi.org/10.1177/053901883022002003>

Cobo, M. J., López-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
(2011). An approach for detecting, quantifying, and visualizing the
evolution of a research field: A practical application to the Fuzzy Sets
Theory field. *Journal of Informetrics, 5*(1), 146–166.
<https://doi.org/10.1016/j.joi.2010.10.002>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>
