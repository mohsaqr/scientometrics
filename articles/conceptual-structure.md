# The conceptual structure of a field

The conceptual structure of a field is the set of topics it studies and
the relations among them. Co-word analysis maps it from the keywords of
the papers: two keywords on the same paper are linked, and groups of
keywords that are often written together are read as themes (Callon et
al., 1983). With $`c_{ij}`$ the papers on which keywords $`i`$ and $`j`$
both occur and $`s_i`$, $`s_j`$ the papers of each, a link is weighted
by the association strength,

``` math
w_{ij} = \frac{c_{ij}}{s_i s_j},
```

which is proportional to the ratio of the observed co-occurrences to
those expected if the two keywords occurred independently (van Eck &
Waltman, 2009). The themes are the communities of this network, found by
the Louvain method (Blondel et al., 2008), and each is named after its
keyword with the highest combination of share of papers and PageRank
(Brin & Page, 1998).

Callon et al. (1991) describe a theme $`T`$ by two measures. Its
centrality is the strength of its links to the rest of the network, and
its density the strength of the links among its own keywords:

``` math
c_T = \sum_{i \in T,\, j \notin T} w_{ij}, \qquad
d_T = 100\, \frac{\sum_{i, j \in T,\, i < j} w_{ij}}{|T|},
```

where $`|T|`$ is the number of keywords of the theme. The strategic
diagram places the themes by the ranks of the two measures and divides
it at the mean ranks into four quadrants (Cobo et al., 2011): motor
themes, central and dense, which structure the field; basic themes,
central but loosely knit; niche themes, dense but peripheral; and
emerging or declining themes, peripheral and loosely knit. Mapping the
themes of successive periods and linking those that share keywords
follows the evolution of the field (Cobo et al., 2011). A second view
places the keywords on a plane by multiple correspondence analysis, so
that keywords written on the same papers lie close together (Le Roux &
Rouanet, 2010; Greenacre, 2017), and groups them by hierarchical
clustering.

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, in which the
themes of a field and their development are one of the main questions,
as in the studies of computing education research (Apiola et al., 2022;
Apiola et al., 2023) and of other fields (Saqr et al., 2022; Bobrowicz
et al., 2024). Its data follow the scientometric study of computational
thinking by Saqr, Ng, Oyelere and Tedre (2021), which traced the ideas
of the field through its keywords. The communities of the keyword
network are found as in the community detection of learning networks
(Hernández-García et al., 2024).

Everything in this chapter is one subject, the themes, and is run in one
way:
[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md)
with the data runs the core analysis of the themes, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``)``                                                    ``# the core analysis, the map`\
`mapped`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"map"``, remove ``=`` ``"computational thinking"``)``  ``# one analysis of the themes`\
`mapped``                                                                 ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``mapped``)``                                                           ``# its figure`

The arguments of
[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default: `"map"`), `"all"`, or one or more of `"map"`, `"structure"`, `"evolution"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n`, `span` and `remove`, which go to each analysis, and `years` for the evolution | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `remove` | Keywords left out, such as the search terms of the study | none |
|  | `span` | The first and the last year read, as `c(2015, 2026)` | every year |
|  | `n` | The rows of a long table that are printed; `Inf` or `"all"` for all | 20 |
| `"map"` | `terms` | The size of the network: the keywords in it, the most frequent first | 250 |
|  | `min_freq` | The fewest papers a keyword needs to count in the measures | 5 per thousand papers, at least 2 |
|  | `per_thousand` | Read `min_freq` per thousand papers | `TRUE` |
|  | `similarity` | How a link is weighted | `"association"` |
|  | `cluster` | The clustering algorithm | `"louvain"` |
|  | `runs` | The random starts the clusters are found from; the partition of highest modularity is kept | 10 |
|  | `seed` | The first seed; the runs use `seed`, `seed + 1`, … | 1234 |
|  | `n_labels` | The keywords that name a theme | 1 |
| `"structure"` | `method` | `"MCA"`, `"CA"` or `"MDS"` | `"MCA"` |
|  | `min_degree` | The fewest papers a keyword needs to be mapped | 2 |
|  | `clusters` | The number of clusters, or `"auto"` | `"auto"` |
|  | `k_max` | The most clusters `"auto"` gives | 5 |
|  | `linkage` | The linkage of the hierarchical clustering | `"average"` |
| `"evolution"` | `years` | The years that close each period but the last (required) | none |
|  | `min_freq` | The fewest papers a keyword needs in a period, per thousand papers of the period | 2 |
|  | `min_flow` | Links weaker than this are not drawn | 0 |
|  | `flow` | The measure the links are drawn by | `"lineage_strength"` |
|  | `runs`, `seed`, `terms`, `n_labels` | As for `"map"`, in each period | as for `"map"` |

## Data and corpus

The data are `computational_thinking`, the bibliography that ships with
the package: 760 papers with “computational thinking” in their title or
abstract, published from 2007 to 2026 in the venues dedicated to
computing education research, taken from OpenAlex (Priem et al., 2022)
on 3 December 2026. It follows the study of Saqr et al. (2021).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

The analyses read the `keywords` of the papers. In data from OpenAlex
these are the keywords OpenAlex assigns to a paper from its text, not
those its authors chose, so they are complete and consistently spelled
but are the choices of an algorithm; singular and plural forms of one
term were not merged. The search term of the corpus, *computational
thinking*, is a keyword of nearly every paper and would be linked to
every topic, so each analysis leaves it out with `remove`.

## The strategic diagram of the themes

The map builds the co-word network of the 250 most frequent keywords
(`terms = 250`, the default), clusters it by the Louvain method from ten
random starts (seeds 1234 to 1243) and keeps the partition of highest
modularity. `n_labels = 3` names each theme by its three leading
keywords. The lines that begin `theme_map:` are the messages of the
analysis: what `remove` left out, and the size of the network and of its
partition. A long table of the result is printed to its first 20 rows.

\
`mapped`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"map"``, n_labels ``=`` ``3``, remove ``=`` ``"computational thinking"``)`\
`#> theme_map: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`\
`#> theme_map: 250 words in 4 clusters; 0 words with fewer than 3 papers are left out of the measures`\
`mapped`

**Thematic map of keywords: 4 themes, words with 3 papers or more**

| cluster | name | label | words | frequency | centrality | density | rank_centrality | rank_density | quadrant | seed_stability |
|---:|:---|:---|---:|---:|---:|---:|---:|---:|:---|---:|
| 1 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION; ELEMENTARY SCHOOL STUDENTS; BLOCK-BASED PROGRAMMING | 67 | 816 | 10.18 | 8.54 | 4 | 3 | motor | 0.61 |
| 2 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT; K-12 EDUCATION; PRE-SERVICE TEACHERS | 70 | 729 | 9.45 | 9.68 | 3 | 4 | motor | 0.818 |
| 3 | ABSTRACTION | ABSTRACTION; JUNIOR HIGH SCHOOL STUDENTS; ALGORITHMIC THINKING | 52 | 644 | 9.16 | 8.21 | 2 | 2 | emerging or declining | 0.532 |
| 4 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION; STUDENT MOTIVATION; INTRODUCTORY PROGRAMMING | 61 | 623 | 8.87 | 7.86 | 1 | 1 | emerging or declining | 0.532 |

**words**

| word | cluster | name | papers | share_of_cluster | pagerank | score | kept |
|:---|---:|:---|---:|---:|---:|---:|:---|
| PROGRAMMING EDUCATION | 1 | PROGRAMMING EDUCATION | 129 | 0.158 | 0.0349 | 9.65 | yes |
| ELEMENTARY SCHOOL STUDENTS | 1 | PROGRAMMING EDUCATION | 61 | 0.0748 | 0.0167 | 4.57 | yes |
| BLOCK-BASED PROGRAMMING | 1 | PROGRAMMING EDUCATION | 47 | 0.0576 | 0.0149 | 3.63 | yes |
| SCRATCH | 1 | PROGRAMMING EDUCATION | 48 | 0.0588 | 0.0136 | 3.62 | yes |
| ASSESSMENT OF COMPUTATIONAL THINKING | 1 | PROGRAMMING EDUCATION | 38 | 0.0466 | 0.0116 | 2.91 | yes |
| GAME-BASED LEARNING | 1 | PROGRAMMING EDUCATION | 33 | 0.0404 | 0.00962 | 2.50 | yes |
| CURRICULUM DEVELOPMENT | 1 | PROGRAMMING EDUCATION | 29 | 0.0355 | 0.00954 | 2.25 | yes |
| SELF-EFFICACY | 1 | PROGRAMMING EDUCATION | 21 | 0.0257 | 0.00683 | 1.63 | yes |
| STEM EDUCATION | 1 | PROGRAMMING EDUCATION | 18 | 0.0221 | 0.00605 | 1.41 | yes |
| ELEMENTARY SCHOOL | 1 | PROGRAMMING EDUCATION | 17 | 0.0208 | 0.00493 | 1.29 | yes |
| UNPLUGGED ACTIVITIES | 1 | PROGRAMMING EDUCATION | 16 | 0.0196 | 0.00578 | 1.27 | yes |
| PROJECT-BASED LEARNING | 1 | PROGRAMMING EDUCATION | 16 | 0.0196 | 0.00507 | 1.23 | yes |
| GAME DESIGN | 1 | PROGRAMMING EDUCATION | 15 | 0.0184 | 0.00539 | 1.19 | yes |
| PROGRAMMING SKILLS | 1 | PROGRAMMING EDUCATION | 14 | 0.0172 | 0.00491 | 1.10 | yes |
| FOURTH GRADE | 1 | PROGRAMMING EDUCATION | 13 | 0.0159 | 0.0045 | 1.02 | yes |
| VISUAL PROGRAMMING | 1 | PROGRAMMING EDUCATION | 12 | 0.0147 | 0.00419 | 0.945 | yes |
| LEARNING TRAJECTORIES | 1 | PROGRAMMING EDUCATION | 12 | 0.0147 | 0.00394 | 0.932 | yes |
| SECONDARY EDUCATION | 1 | PROGRAMMING EDUCATION | 11 | 0.0135 | 0.00424 | 0.886 | yes |
| EARLY CHILDHOOD EDUCATION | 1 | PROGRAMMING EDUCATION | 10 | 0.0123 | 0.00433 | 0.829 | yes |
| PHYSICAL COMPUTING | 1 | PROGRAMMING EDUCATION | 9 | 0.011 | 0.00417 | 0.76 | yes |

*20 of 250 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "words") is the table.*

**links**

| from | to | weight | count | from_cluster | to_cluster | kept | within |
|:---|:---|---:|---:|---:|---:|:---|:---|
| PROGRAMMING EDUCATION | TEACHER PROFESSIONAL DEVELOPMENT | 0.00105 | 16 | 1 | 2 | yes | no |
| PROGRAMMING EDUCATION | COMPUTER SCIENCE EDUCATION | 6.92e-04 | 10 | 1 | 4 | yes | no |
| PROGRAMMING EDUCATION | ELEMENTARY SCHOOL STUDENTS | 0.0028 | 22 | 1 | 1 | yes | yes |
| PROGRAMMING EDUCATION | SCRATCH | 0.00275 | 17 | 1 | 1 | yes | yes |
| PROGRAMMING EDUCATION | ABSTRACTION | 8.25e-04 | 5 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | BLOCK-BASED PROGRAMMING | 0.00165 | 10 | 1 | 1 | yes | yes |
| PROGRAMMING EDUCATION | JUNIOR HIGH SCHOOL STUDENTS | 0.00165 | 10 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | ALGORITHMIC THINKING | 0.00106 | 6 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | K-12 EDUCATION | 0.00129 | 7 | 1 | 2 | yes | no |
| PROGRAMMING EDUCATION | PROBLEM SOLVING | 7.95e-04 | 4 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | ASSESSMENT OF COMPUTATIONAL THINKING | 0.00102 | 5 | 1 | 1 | yes | yes |
| PROGRAMMING EDUCATION | COMPUTING EDUCATION | 6.12e-04 | 3 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | DECOMPOSITION | 4.08e-04 | 2 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | HIGH SCHOOL STUDENTS | 8.86e-04 | 4 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | STUDENT MOTIVATION | 0.00177 | 8 | 1 | 4 | yes | no |
| PROGRAMMING EDUCATION | GAME-BASED LEARNING | 0.00235 | 10 | 1 | 1 | yes | yes |
| PROGRAMMING EDUCATION | CURRICULUM DEVELOPMENT | 0.00107 | 4 | 1 | 1 | yes | yes |
| PROGRAMMING EDUCATION | CURRICULUM INTEGRATION | 8.61e-04 | 3 | 1 | 2 | yes | no |
| PROGRAMMING EDUCATION | DEBUGGING | 2.87e-04 | 1 | 1 | 3 | yes | no |
| PROGRAMMING EDUCATION | INTRODUCTORY PROGRAMMING | 0.00144 | 5 | 1 | 4 | yes | no |

*20 of 3,483 rows shown; knitr::knit_print(x, n = "all") shows every
row, get_results(x, "links") is the table.*

**papers**

| paper | label | doi | year | citations | terms | pagerank | cluster | name | share |
|---:|:---|:---|---:|---:|---:|---:|---:|:---|---:|
| 1 | Peter B. Henderson, 2007, ACM Technical Symposium on Computer Science Educati... | 10.1145/1227310.1227378 | 2007 | 113 | 0 | 0 |  |  |  |
| 2 | Fatih Kursat Cansu, 2019, International Journal of Computer Science Education... | 10.21585/ijcses.v3i1.53 | 2019 | 213 | 0 | 0 |  |  |  |
| 3 | Matti Tedre, 2016, Koli Calling International Conference on Computing Educati... | 10.1145/2999541.2999542 | 2016 | 452 | 1 | 0.00524 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 1 |
| 4 | James Jian Qiang Lu, 2009, ACM Technical Symposium on Computer Science Educat... | 10.1145/1508865.1508959 | 2009 | 264 | 3 | 0.0511 | 4 | COMPUTER SCIENCE EDUCATION | 0.61 |
| 5 | Ashok Ram Basawapatna, 2011, ACM Technical Symposium on Computer Science Educ... | 10.1145/1953163.1953241 | 2011 | 203 | 3 | 0.0216 |  |  |  |
| 6 | Aman Kumar Yadav, 2011, ACM Technical Symposium on Computer Science Education... | 10.1145/1953163.1953297 | 2011 | 347 | 2 | 0.0466 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 1 |
| 7 | Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 10.1145/2576872 | 2014 | 914 | 5 | 0.0736 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 0.83 |
| 8 | Peter James Denning, 2021, Informatics in Education | 10.15388/infedu.2021.21 | 2021 | 151 | 1 | 0.00524 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 1 |
| 9 | Peter Jacob Rich, 2019, ACM Conference on Innovation and Technology in Comput... | 10.1145/3304221.3319793 | 2019 | 96 | 3 | 0.0329 | 3 | ABSTRACTION | 0.727 |
| 10 | Ljubomir Perkovic, 2010, ACM Conference on Innovation and Technology in Compu... | 10.1145/1822090.1822126 | 2010 | 159 | 2 | 0.0114 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 0.564 |
| 11 | Tauno Palts, 2020, Informatics in Education | 10.15388/infedu.2020.06 | 2020 | 155 | 5 | 0.0427 | 3 | ABSTRACTION | 1 |
| 12 | Brandon A. Rodriguez, 2017, ACM Technical Symposium on Computer Science Educa... | 10.1145/3017680.3017779 | 2017 | 162 | 4 | 0.021 | 1 | PROGRAMMING EDUCATION | 1 |
| 13 | Anna Lamprou, 2018, ACM Conference on Innovation and Technology in Computer S... | 10.1145/3197091.3197120 | 2018 | 93 | 6 | 0.0842 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 0.518 |
| 14 | Anita Juskeviciene, 2018, Informatics in Education | 10.15388/infedu.2018.14 | 2018 | 90 | 4 | 0.0171 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 1 |
| 15 | Paul Curzon, 2013, Workshop in Primary and Secondary Computing Education | 10.1145/2532748.2611263 | 2013 | 48 | 4 | 0.0214 | 2 | TEACHER PROFESSIONAL DEVELOPMENT | 0.546 |
| 16 | Ursula Wolz, 2011, ACM Transactions on Computing Education | 10.1145/1993069.1993073 | 2011 | 133 | 4 | 0.0554 |  |  |  |
| 17 | Cynthia C. Selby, 2012, Workshop in Primary and Secondary Computing Education | 10.1145/2481449.2481466 | 2012 | 42 | 3 | 0.0561 |  |  |  |
| 18 | Cynthia C. Selby, 2015, Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818315 | 2015 | 228 | 7 | 0.103 | 3 | ABSTRACTION | 0.534 |
| 19 | David Weintrop, 2021, Computer Science Education | 10.1080/08993408.2021.1918380 | 2021 | 73 | 1 | 0.0116 | 1 | PROGRAMMING EDUCATION | 1 |
| 20 | Linda Werner, 2012, ACM Technical Symposium on Computer Science Education (SI... | 10.1145/2157136.2157200 | 2012 | 437 | 4 | 0.0275 |  |  |  |

*20 of 760 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "papers") is the table.*

**shares**

| paper | cluster | name                             | share |
|------:|--------:|:---------------------------------|------:|
|     3 |       2 | TEACHER PROFESSIONAL DEVELOPMENT |     1 |
|     4 |       4 | COMPUTER SCIENCE EDUCATION       |  0.61 |
|     4 |       3 | ABSTRACTION                      |  0.39 |
|     5 |       3 | ABSTRACTION                      | 0.339 |
|     5 |       4 | COMPUTER SCIENCE EDUCATION       | 0.332 |
|     5 |       1 | PROGRAMMING EDUCATION            | 0.329 |
|     6 |       2 | TEACHER PROFESSIONAL DEVELOPMENT |     1 |
|     7 |       2 | TEACHER PROFESSIONAL DEVELOPMENT |  0.83 |
|     7 |       3 | ABSTRACTION                      |  0.17 |
|     8 |       2 | TEACHER PROFESSIONAL DEVELOPMENT |     1 |
|     9 |       3 | ABSTRACTION                      | 0.727 |
|     9 |       1 | PROGRAMMING EDUCATION            | 0.273 |
|    10 |       2 | TEACHER PROFESSIONAL DEVELOPMENT | 0.564 |
|    10 |       4 | COMPUTER SCIENCE EDUCATION       | 0.436 |
|    11 |       3 | ABSTRACTION                      |     1 |
|    12 |       1 | PROGRAMMING EDUCATION            |     1 |
|    13 |       2 | TEACHER PROFESSIONAL DEVELOPMENT | 0.518 |
|    13 |       4 | COMPUTER SCIENCE EDUCATION       | 0.351 |
|    13 |       1 | PROGRAMMING EDUCATION            | 0.131 |
|    14 |       2 | TEACHER PROFESSIONAL DEVELOPMENT |     1 |

*20 of 1,475 rows shown; knitr::knit_print(x, n = "all") shows every
row, get_results(x, "shares") is the table.*

**stability**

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

The 250 keywords form four themes of 52 to 70 keywords each. Teacher
professional development (with K-12 education and pre-service teachers)
is the densest theme, and programming education (with elementary school
students and block-based programming) the most central; both are motor
themes. Abstraction (with junior high school students and algorithmic
thinking) and computer science education (with student motivation and
introductory programming) fall in the quadrant of emerging or declining
themes. The quadrants are relative: with four themes, two lie on each
side of each mean rank, and the centralities differ little, from 8.87
for computer science education to 10.18 for programming education. The
map says that the field is organised around teaching programming to
children and preparing their teachers, with the concepts of
computational thinking (abstraction, algorithmic thinking) at its edge,
not that the latter are fading.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``mapped``)`

![](conceptual-structure_files/figure-html/map-plot-1.png)

## Stability of the themes across random starts

The Louvain method starts from a random order of the keywords, so the
themes can differ between starts. The table `stability` holds every run:
its seed, its number of themes, its modularity, and its agreement with
the partition kept by the adjusted Rand index (Hubert & Arabie, 1985)
and the normalised mutual information (Danon et al., 2005), both 1 for
the same partition. The column `seed_stability` of the themes says how
far the keywords of each theme are found together again in the other
runs.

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

The ten runs find from four to seven themes. The partition kept, from
seed 1239, has a modularity of 0.225, and the other runs agree with it
only moderately: adjusted Rand indices from 0.344 to 0.557. The
modularity is nearly the same in every run (0.218 to 0.225), so the
network does not hold one clear partition. Theme by theme, teacher
professional development is found again most (seed stability 0.818), and
abstraction and computer science education least (0.532).

More starts give more chances to find a partition of higher modularity.
With thirty starts from the same seed:

\
`wider`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"map"``, runs ``=`` ``30``, n_labels ``=`` ``3``, remove ``=`` ``"computational thinking"``)`\
`#> theme_map: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`\
`#> theme_map: 250 words in 6 clusters; 0 words with fewer than 3 papers are left out of the measures`\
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

With thirty starts the kept partition has six themes. Teacher
professional development, programming education and abstraction are
found again as the three largest, but the fourth theme of the first map
comes apart: computer science education joins teacher professional
development, and student motivation, introductory programming and
scaffolding form a niche theme of their own. The quadrants change too:
abstraction becomes a motor theme and programming education a basic one.
Two small themes of 8 and 5 keywords appear, underrepresented students
and science education, with seed stabilities of 0.193 and 0.158: they
are rarely found again in other runs. The three large themes are a
finding; their places on the diagram, and the small themes, depend on
the starts. A study should report the number of starts and the seed, and
the stability table beside the map.

## The conceptual structure

The structure maps the keywords on a plane by multiple correspondence
analysis. Each keyword is a variable with two categories, present and
absent, and keywords written on the same papers lie close together. With
$`Q`$ keywords, the eigenvalues $`\lambda`$ of this analysis understate
the share of the inertia a dimension holds, and Benzécri (1979) corrects
them as

``` math
\tilde\lambda = \left(\frac{Q}{Q - 1}\right)^2 \left(\lambda - \frac{1}{Q}\right)^2 \quad
\text{for } \lambda > \frac{1}{Q},
```

and 0 otherwise. The keywords are then clustered on the first two
dimensions; Ward’s criterion joins at each step the two groups whose
merger least increases the variance within groups (Ward, 1963). The
default keeps every keyword of two papers or more, too many to read on a
plane, so the map keeps the keywords of at least 25 papers.

\
`structured`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"structure"``, min_degree ``=`` ``25``, linkage ``=`` ``"ward.D2"``,`\
`                     remove ``=`` ``"computational thinking"``)`\
`#> conceptual_structure: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> conceptual_structure: 27 author keywords of 2,285 kept, at least 25 papers each; 617 of 760 papers have a kept term, the others are left out`\
`#> conceptual_structure: MCA, principal coordinates; 3 clusters (chosen by the largest jump in merge heights, at most 5), ward.D2 linkage`\
`structured`

**Conceptual structure of the author keywords (MCA): 27 terms in 3
clusters**

| term | papers | occurrences | dim1 | dim2 | contribution | cluster |
|:---|---:|---:|---:|---:|---:|---:|
| programming education | 129 | 129 | 0.366 | 0.779 | 0.0926 | 1 |
| teacher professional development | 118 | 118 | 0.415 | -1.18 | 0.182 | 2 |
| computer science education | 112 | 112 | 0.401 | -0.56 | 0.0504 | 2 |
| elementary school students | 61 | 61 | 0.173 | 1.32 | 0.107 | 1 |
| Scratch | 48 | 48 | 0.198 | 1.14 | 0.0635 | 1 |
| abstraction | 47 | 47 | -2.65 | -0.487 | 0.291 | 3 |
| block-based programming | 47 | 47 | 0.162 | 0.764 | 0.0284 | 1 |
| junior high school students | 47 | 47 | -0.263 | 0.652 | 0.0227 | 1 |
| algorithmic thinking | 44 | 44 | -2.03 | -0.0443 | 0.155 | 3 |
| K-12 education | 42 | 42 | 0.657 | -1.03 | 0.0597 | 2 |
| problem solving | 39 | 39 | -0.918 | 0.0569 | 0.0281 | 1 |
| assessment of computational thinking | 38 | 38 | -0.376 | 0.154 | 0.00548 | 1 |
| computing education | 38 | 38 | -0.357 | -0.395 | 0.01 | 1 |
| decomposition | 38 | 38 | -3.04 | -0.692 | 0.317 | 3 |
| high school students | 35 | 35 | -0.455 | 0.129 | 0.00673 | 1 |
| student motivation | 35 | 35 | 0.592 | 0.668 | 0.026 | 1 |
| game-based learning | 33 | 33 | 0.0638 | 1.37 | 0.0621 | 1 |
| curriculum development | 29 | 29 | 0.0673 | -0.507 | 0.00755 | 2 |
| curriculum integration | 27 | 27 | 0.71 | -1.45 | 0.0679 | 2 |
| debugging | 27 | 27 | -1.26 | 0.867 | 0.0567 | 1 |
| introductory programming | 27 | 27 | 0.0253 | 0.185 | 9.32e-04 | 1 |
| pre-service teachers | 27 | 27 | 0.469 | -1.95 | 0.108 | 2 |
| primary education | 27 | 27 | 0.195 | -0.362 | 0.0044 | 2 |
| K-12 computer science education | 26 | 26 | -0.22 | 0.476 | 0.00695 | 1 |
| gender differences | 26 | 26 | -0.643 | 1.04 | 0.0372 | 1 |
| scaffolding | 26 | 26 | 0.313 | 0.56 | 0.0103 | 1 |
| teacher perceptions | 26 | 26 | 0.379 | -0.518 | 0.0101 | 2 |

**dimensions**

| dimension | eigenvalue | percent | cumulative_percent | benzecri_eigenvalue | benzecri_percent |
|---:|---:|---:|---:|---:|---:|
| 1 | 0.0706 | 7.06 | 7.06 | 0.00121 | 50.22 |
| 2 | 0.0602 | 6.02 | 13.08 | 5.79e-04 | 23.94 |
| 3 | 0.051 | 5.10 | 18.18 | 2.10e-04 | 8.69 |
| 4 | 0.0491 | 4.91 | 23.09 | 1.57e-04 | 6.48 |
| 5 | 0.0455 | 4.55 | 27.63 | 7.71e-05 | 3.19 |
| 6 | 0.0445 | 4.45 | 32.09 | 6.08e-05 | 2.52 |
| 7 | 0.0431 | 4.31 | 36.40 | 4.00e-05 | 1.65 |
| 8 | 0.0427 | 4.27 | 40.68 | 3.50e-05 | 1.45 |
| 9 | 0.0413 | 4.13 | 44.80 | 1.92e-05 | 0.793 |
| 10 | 0.0409 | 4.09 | 48.89 | 1.61e-05 | 0.668 |
| 11 | 0.0396 | 3.96 | 52.85 | 7.10e-06 | 0.294 |
| 12 | 0.0385 | 3.85 | 56.70 | 2.18e-06 | 0.0904 |
| 13 | 0.0377 | 3.77 | 60.47 | 4.82e-07 | 0.02 |
| 14 | 0.0366 | 3.66 | 64.12 | 0 | 0 |
| 15 | 0.0355 | 3.55 | 67.68 | 0 | 0 |
| 16 | 0.0343 | 3.43 | 71.11 | 0 | 0 |
| 17 | 0.0325 | 3.25 | 74.36 | 0 | 0 |
| 18 | 0.0324 | 3.24 | 77.59 | 0 | 0 |
| 19 | 0.0312 | 3.12 | 80.71 | 0 | 0 |
| 20 | 0.0297 | 2.97 | 83.68 | 0 | 0 |
| 21 | 0.0285 | 2.85 | 86.53 | 0 | 0 |
| 22 | 0.0272 | 2.72 | 89.26 | 0 | 0 |
| 23 | 0.0257 | 2.57 | 91.82 | 0 | 0 |
| 24 | 0.0247 | 2.47 | 94.30 | 0 | 0 |
| 25 | 0.0239 | 2.39 | 96.68 | 0 | 0 |
| 26 | 0.0183 | 1.83 | 98.52 | 0 | 0 |
| 27 | 0.0148 | 1.48 | 100 | 0 | 0 |

**clusters**

| cluster | terms | dim1 | dim2 | top_terms |
|---:|---:|---:|---:|:---|
| 1 | 16 | -0.162 | 0.61 | programming education; elementary school students; Scratch |
| 2 | 8 | 0.412 | -0.944 | teacher professional development; computer science education; K-12 education |
| 3 | 3 | -2.57 | -0.408 | abstraction; algorithmic thinking; decomposition |

**documents**

| paper | row | dim1 | dim2 | contribution | cited | cluster |
|:---|---:|---:|---:|---:|---:|---:|
| James Jian Qiang Lu, 2009, ACM Technical Symposium on Computer Science Educat... | 4 | -0.288 | -0.187 | 0.00284 | 264 | 1 |
| Ashok Ram Basawapatna, 2011, ACM Technical Symposium on Computer Science Educ... | 5 | -0.0126 | 0.0205 | 1.50e-05 | 203 | 1 |
| Aman Kumar Yadav, 2011, ACM Technical Symposium on Computer Science Education... | 6 | 0.183 | -0.533 | 0.00842 | 347 | 2 |
| Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 7 | 0.228 | -0.763 | 0.0169 | 914 | 2 |
| Peter Jacob Rich, 2019, ACM Conference on Innovation and Technology in Comput... | 9 | -0.464 | -0.0908 | 0.00517 | 96 | 1 |
| Ljubomir Perkovic, 2010, ACM Conference on Innovation and Technology in Compu... | 10 | 0.147 | -0.233 | 0.00195 | 159 | 2 |
| Tauno Palts, 2020, Informatics in Education | 11 | -0.808 | -0.195 | 0.016 | 155 | 1 |
| Brandon A. Rodriguez, 2017, ACM Technical Symposium on Computer Science Educa... | 12 | -0.0126 | 0.0205 | 1.50e-05 | 162 | 1 |
| Anna Lamprou, 2018, ACM Conference on Innovation and Technology in Computer S... | 13 | 0.231 | -0.0406 | 0.00127 | 93 | 1 |
| Anita Juskeviciene, 2018, Informatics in Education | 14 | 0.147 | -0.233 | 0.00195 | 90 | 2 |
| Paul Curzon, 2013, Workshop in Primary and Secondary Computing Education | 15 | -0.00968 | -0.0678 | 1.26e-04 | 48 | 1 |
| Ursula Wolz, 2011, ACM Transactions on Computing Education | 16 | 0.0751 | -0.118 | 5.07e-04 | 133 | 1 |
| Cynthia C. Selby, 2012, Workshop in Primary and Secondary Computing Education | 17 | 0.0262 | 0.0719 | 1.55e-04 | 42 | 1 |
| Cynthia C. Selby, 2015, Workshop in Primary and Secondary Computing Education | 18 | -0.923 | -0.181 | 0.0204 | 228 | 1 |
| David Weintrop, 2021, Computer Science Education | 19 | -0.0126 | 0.0205 | 1.50e-05 | 73 | 1 |
| Linda Werner, 2012, ACM Technical Symposium on Computer Science Education (SI... | 20 | -0.0284 | 0.177 | 8.65e-04 | 437 | 1 |
| Imke de Jong, 2020, Koli Calling International Conference on Computing Educat... | 21 | 0.0889 | 0.084 | 3.72e-04 | 66 | 1 |
| James Walden, 2013, ACM Conference on Innovation and Technology in Computer S... | 22 | -0.0126 | 0.0205 | 1.50e-05 | 38 | 1 |
| Matti Tedre, 2022, Workshop in Primary and Secondary Computing Education | 24 | -0.0493 | 0.0389 | 9.65e-05 | 11 | 1 |
| Amber Settle, 2012, ACM Conference on Innovation and Technology in Computer S... | 25 | 0.215 | -0.336 | 0.0041 | 156 | 2 |

*20 of 617 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "documents") is the table.*

**contributing**

| cluster | rank | paper | row | dim1 | dim2 | contribution | cited |
|---:|---:|:---|---:|---:|---:|---:|---:|
| 1 | 1 | Marika Parviainen, 2026, Informatics in Education | 275 | -1.30 | -0.0655 | 0.0387 | 1 |
| 1 | 2 | Riin Saadjarv, 2026, Informatics in Education | 233 | -1.25 | 0.0683 | 0.0358 | 1 |
| 2 | 1 | Yihuan Dong, 2019, ACM Technical Symposium on Computer Science Education (SIG... | 63 | -0.534 | -0.811 | 0.0242 | 132 |
| 2 | 2 | Sukanya Kannan Moudgalya, 2021, ACM Conference on Innovation and Technology i... | 141 | 0.287 | -0.761 | 0.0175 | 11 |
| 3 | 1 | Fiona Fairlie, 2026, ACM Transactions on Computing Education | 205 | -1.25 | -0.193 | 0.0368 | 5 |

**cited**

| cluster | rank | paper | row | dim1 | dim2 | contribution | cited |
|---:|---:|:---|---:|---:|---:|---:|---:|
| 1 | 1 | Christian Puhlmann Brackmann, 2017, Workshop in Primary and Secondary Computi... | 29 | 0.135 | 0.365 | 0.004 | 537 |
| 1 | 2 | Shuchi Grover, 2015, Computer Science Education | 599 | -0.272 | 0.281 | 0.00382 | 535 |
| 2 | 1 | Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 7 | 0.228 | -0.763 | 0.0169 | 914 |
| 2 | 2 | Aman Kumar Yadav, 2011, ACM Technical Symposium on Computer Science Education... | 6 | 0.183 | -0.533 | 0.00842 | 347 |
| 3 | 1 | Fiona Fairlie, 2026, ACM Transactions on Computing Education | 205 | -1.25 | -0.193 | 0.0368 | 5 |

**dendrogram**

| step | left | right | height | clusters |
|---:|:---|:---|---:|---:|
| 1 | computer science education | teacher perceptions | 0.0479 | 26 |
| 2 | assessment of computational thinking | high school students | 0.0823 | 25 |
| 3 | elementary school students | game-based learning | 0.123 | 24 |
| 4 | junior high school students | K-12 computer science education | 0.181 | 23 |
| 5 | curriculum development | primary education | 0.194 | 22 |
| 6 | programming education | block-based programming | 0.204 | 21 |
| 7 | scaffolding | step 6 | 0.251 | 20 |
| 8 | Scratch | step 3 | 0.256 | 19 |
| 9 | teacher professional development | K-12 education | 0.287 | 18 |
| 10 | student motivation | step 7 | 0.384 | 17 |
| 11 | step 1 | step 5 | 0.394 | 16 |
| 12 | curriculum integration | step 9 | 0.442 | 15 |
| 13 | abstraction | decomposition | 0.443 | 14 |
| 14 | introductory programming | step 2 | 0.512 | 13 |
| 15 | step 4 | step 14 | 0.634 | 12 |
| 16 | debugging | gender differences | 0.641 | 11 |
| 17 | problem solving | computing education | 0.72 | 10 |
| 18 | pre-service teachers | step 12 | 0.91 | 9 |
| 19 | step 15 | step 17 | 1.05 | 8 |
| 20 | algorithmic thinking | step 13 | 1.13 | 7 |
| 21 | step 8 | step 10 | 1.15 | 6 |
| 22 | step 16 | step 19 | 1.71 | 5 |
| 23 | step 11 | step 18 | 1.93 | 4 |
| 24 | step 21 | step 22 | 2.71 | 3 |
| 25 | step 23 | step 24 | 5.41 | 2 |
| 26 | step 20 | step 25 | 6.12 | 1 |

The 27 keywords give uncorrected shares of inertia of 7.06% and 6.02%
for the first two dimensions, because the coding of each keyword as two
categories inflates the total inertia. After Benzécri’s correction the
first dimension holds 50.2% and the second 23.9%, about three quarters
together. The keywords fall into three clusters. The first (16 keywords)
is programming in school: programming education, elementary school
students, Scratch, block-based programming and game-based learning. The
second (8 keywords) is the teachers and the curriculum: teacher
professional development, computer science education, K-12 education,
pre-service teachers and curriculum integration. The third (3 keywords)
is the concepts of computational thinking itself: abstraction,
algorithmic thinking and decomposition, which lie apart on the first
dimension.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``structured``)`

![](conceptual-structure_files/figure-html/structure-plot-1.png)

The second dimension separates the classroom cluster (above) from the
teacher cluster (below); the first separates the three concepts from
everything else. The tree of the clustering shows how far apart the
groups are.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``structured``, type ``=`` ``"dendrogram"``)`

![](conceptual-structure_files/figure-html/structure-dendrogram-1.png)

The three concepts join the other keywords only at the last merge. The
cut at 25 papers is a choice, so the analysis is repeated with the
keywords of at least 30 papers.

\
`narrower`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"structure"``, min_degree ``=`` ``30``, linkage ``=`` ``"ward.D2"``,`\
`                   remove ``=`` ``"computational thinking"``)`\
`#> conceptual_structure: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> conceptual_structure: 17 author keywords of 2,285 kept, at least 30 papers each; 557 of 760 papers have a kept term, the others are left out`\
`#> conceptual_structure: MCA, principal coordinates; 3 clusters (chosen by the largest jump in merge heights, at most 5), ward.D2 linkage`\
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

With the keywords of at least 30 papers, 17 keywords and 557 papers
remain, and the same three clusters are found: the classroom (8
keywords), the teachers and the curriculum (6), and the three concepts.
The concepts again lie apart on the first dimension, now on its positive
side; the sign of a dimension is arbitrary. The three groups do not
depend on the cut.

## Thematic evolution across periods

The evolution maps the themes of each period on its own papers and links
each theme to the themes of the next period that share keywords with it.
With $`A`$ and $`B`$ two themes with $`k`$ keywords in common, the
inclusion index is $`k / \min(|A|, |B|)`$ and the stability index, the
Jaccard index, $`k / (|A| + |B| - k)`$ (Cobo et al., 2011). The weighted
inclusion counts the papers of the shared keywords in place of the
keywords, and the lineage strength drawn in the figure averages the
weighted inclusion and an index of the PageRank the two themes share.

The corpus has 127 papers up to 2015, so the periods are cut after 2015
and after 2020: three periods of 127, 250 and 383 papers. A shorter
first period gives themes of a handful of papers. The figure draws the
links with a lineage strength of 0.2 or more (`min_flow = 0.2`); the
table keeps every link.

\
`evolved`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"evolution"``, years ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2020``)``, min_flow ``=`` ``0.2``,`\
`                  remove ``=`` ``"computational thinking"``)`\
`#> theme_evolution: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`\
`#> theme_evolution, 2007-2015: 250 words in 12 clusters; 158 words with fewer than 2 papers are left out of the measures, and with them 2 clusters`\
`#> theme_evolution, 2016-2020: 250 words in 9 clusters; 14 words with fewer than 2 papers are left out of the measures, and with them 1 clusters`\
`#> theme_evolution, 2021-2026: 250 words in 7 clusters; 0 words with fewer than 2 papers are left out of the measures`\
`evolved`

**Thematic evolution of keywords over 3 periods: 79 links**

| period_from | from | period_to | to | from_name | to_name | shared | words | occurrences | inclusion | inc_weighted | stability | pagerank_index | lineage_strength |
|:---|---:|:---|---:|:---|:---|---:|:---|---:|---:|---:|---:|---:|---:|
| 2007-2015 | 1 | 2016-2020 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 5 | COMPUTING EDUCATION; INTERDISCIPLINARY COMPUTING; K-12 EDUCATION; PRE-SERVICE... | 34 | 0.385 | 0.567 | 0.0794 | 0.197 | 0.382 |
| 2007-2015 | 1 | 2016-2020 | 3 | TEACHER PROFESSIONAL DEVELOPMENT | PROGRAMMING EDUCATION | 1 | SCRATCH | 7 | 0.0769 | 0.117 | 0.0222 | 0.111 | 0.114 |
| 2007-2015 | 1 | 2016-2020 | 4 | TEACHER PROFESSIONAL DEVELOPMENT | ABSTRACTION | 1 | UNPLUGGED ACTIVITIES | 2 | 0.0769 | 0.0333 | 0.0208 | 0.0308 | 0.032 |
| 2007-2015 | 2 | 2016-2020 | 2 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION | 5 | COMPUTER SCIENCE EDUCATION; CURRICULUM INTEGRATION; HIGH SCHOOL STUDENTS; INT... | 38 | 0.5 | 0.704 | 0.104 | 0.287 | 0.495 |
| 2007-2015 | 2 | 2016-2020 | 1 | COMPUTER SCIENCE EDUCATION | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 21ST CENTURY SKILLS | 2 | 0.1 | 0.037 | 0.0156 | 0.0327 | 0.0349 |
| 2007-2015 | 2 | 2016-2020 | 5 | COMPUTER SCIENCE EDUCATION | BLOCK-BASED PROGRAMMING | 1 | CURRICULUM EVALUATION | 2 | 0.1 | 0.037 | 0.0303 | 0.0447 | 0.0409 |
| 2007-2015 | 3 | 2016-2020 | 2 | JUNIOR HIGH SCHOOL STUDENTS | COMPUTER SCIENCE EDUCATION | 2 | JUNIOR HIGH SCHOOL STUDENTS; PROJECT-BASED LEARNING | 15 | 0.167 | 0.278 | 0.0377 | 0.112 | 0.195 |
| 2007-2015 | 3 | 2016-2020 | 3 | JUNIOR HIGH SCHOOL STUDENTS | PROGRAMMING EDUCATION | 2 | GAME DESIGN; GAME-BASED LEARNING | 10 | 0.167 | 0.185 | 0.0465 | 0.0888 | 0.137 |
| 2007-2015 | 3 | 2016-2020 | 1 | JUNIOR HIGH SCHOOL STUDENTS | TEACHER PROFESSIONAL DEVELOPMENT | 1 | STEM EDUCATION | 7 | 0.0833 | 0.13 | 0.0152 | 0.0566 | 0.0931 |
| 2007-2015 | 3 | 2016-2020 | 5 | JUNIOR HIGH SCHOOL STUDENTS | BLOCK-BASED PROGRAMMING | 1 | SCAFFOLDING | 3 | 0.0833 | 0.0556 | 0.0286 | 0.0912 | 0.0734 |
| 2007-2015 | 3 | 2016-2020 | 6 | JUNIOR HIGH SCHOOL STUDENTS | ALGORITHMIC THINKING | 1 | GAME PROGRAMMING | 2 | 0.0833 | 0.037 | 0.0417 | 0.0485 | 0.0428 |
| 2007-2015 | 4 | 2016-2020 | 1 | CURRICULUM DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 2 | CURRICULUM DEVELOPMENT; INTRODUCTORY PROGRAMMING | 16 | 0.182 | 0.356 | 0.0312 | 0.133 | 0.244 |
| 2007-2015 | 4 | 2016-2020 | 6 | CURRICULUM DEVELOPMENT | ALGORITHMIC THINKING | 2 | ALGORITHMIC THINKING; K-12 COMPUTER SCIENCE EDUCATION | 9 | 0.182 | 0.2 | 0.0909 | 0.199 | 0.199 |
| 2007-2015 | 4 | 2016-2020 | 3 | CURRICULUM DEVELOPMENT | PROGRAMMING EDUCATION | 2 | ELEMENTARY SCHOOL STUDENTS; FOURTH GRADE | 7 | 0.182 | 0.156 | 0.0476 | 0.0999 | 0.128 |
| 2007-2015 | 4 | 2016-2020 | 4 | CURRICULUM DEVELOPMENT | ABSTRACTION | 1 | ASSESSMENT OF COMPUTATIONAL THINKING | 5 | 0.0909 | 0.111 | 0.0217 | 0.0719 | 0.0915 |
| 2007-2015 | 4 | 2016-2020 | 8 | CURRICULUM DEVELOPMENT | SELF-EFFICACY | 1 | WOMEN IN COMPUTING | 2 | 0.0909 | 0.0465 | 0.04 | 0.0716 | 0.0591 |
| 2007-2015 | 4 | 2016-2020 | 7 | CURRICULUM DEVELOPMENT | INTRODUCTORY COMPUTER SCIENCE | 1 | STUDENT ASSESSMENT | 2 | 0.0909 | 0.0444 | 0.037 | 0.0524 | 0.0484 |
| 2007-2015 | 5 | 2016-2020 | 3 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 1 | PROGRAMMING EDUCATION | 16 | 0.111 | 0.421 | 0.0244 | 0.31 | 0.365 |
| 2007-2015 | 5 | 2016-2020 | 4 | PROGRAMMING EDUCATION | ABSTRACTION | 2 | INFORMATICS EDUCATION; PEDAGOGICAL FRAMEWORK | 7 | 0.222 | 0.184 | 0.0465 | 0.0504 | 0.117 |
| 2007-2015 | 5 | 2016-2020 | 1 | PROGRAMMING EDUCATION | TEACHER PROFESSIONAL DEVELOPMENT | 2 | ELEMENTARY SCHOOL; PROGRAMMING SKILLS | 5 | 0.222 | 0.132 | 0.0323 | 0.0588 | 0.0952 |

*20 of 79 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "evolution") is the table.*

**periods**

| period | first | last | papers | keywords | themes | motor | niche | emerging_or_declining | basic |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007-2015 | 2007 | 2015 | 127 | 507 | 10 | 3 | 2 | 3 | 2 |
| 2016-2020 | 2016 | 2020 | 250 | 977 | 8 | 2 | 2 | 2 | 2 |
| 2021-2026 | 2021 | 2026 | 383 | 1,402 | 7 | 1 | 2 | 2 | 2 |

**themes**

| period | cluster | name | label | words | frequency | centrality | density | rank_centrality | rank_density | quadrant | seed_stability |
|:---|---:|:---|:---|---:|---:|---:|---:|---:|---:|:---|---:|
| 2007-2015 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 13 | 60 | 4.87 | 28.63 | 10 | 10 | motor | 0.701 |
| 2007-2015 | 2 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION | 10 | 54 | 3.60 | 11.52 | 8 | 3 | basic | 0.59 |
| 2007-2015 | 3 | JUNIOR HIGH SCHOOL STUDENTS | JUNIOR HIGH SCHOOL STUDENTS | 12 | 54 | 4.03 | 15.31 | 9 | 4 | basic | 0.527 |
| 2007-2015 | 4 | CURRICULUM DEVELOPMENT | CURRICULUM DEVELOPMENT | 11 | 45 | 2.98 | 20.89 | 6 | 7 | motor | 0.622 |
| 2007-2015 | 5 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 9 | 38 | 1.79 | 17.99 | 3 | 5 | emerging or declining | 0.647 |
| 2007-2015 | 6 | STUDENT MOTIVATION | STUDENT MOTIVATION | 10 | 38 | 3.38 | 18.59 | 7 | 6 | motor | 0.734 |
| 2007-2015 | 7 | ABSTRACTION | ABSTRACTION | 10 | 32 | 2.39 | 21.98 | 4 | 8 | niche | 0.468 |
| 2007-2015 | 8 | COMPUTER SCIENCE CURRICULUM | COMPUTER SCIENCE CURRICULUM | 10 | 30 | 2.61 | 26.25 | 5 | 9 | niche | 0.646 |
| 2007-2015 | 9 | INTERDISCIPLINARY COLLABORATION | INTERDISCIPLINARY COLLABORATION | 4 | 14 | 0.831 | 5.21 | 2 | 1 | emerging or declining | 0.619 |
| 2007-2015 | 10 | GAME DESIGN EDUCATION | GAME DESIGN EDUCATION | 3 | 8 | 0.57 | 11.11 | 1 | 2 | emerging or declining | 0.444 |
| 2016-2020 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 55 | 238 | 15.24 | 28.66 | 8 | 5 | motor | 0.567 |
| 2016-2020 | 2 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION | 43 | 207 | 11.88 | 23.12 | 5 | 3 | basic | 0.531 |
| 2016-2020 | 3 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 33 | 190 | 12.43 | 23.35 | 7 | 4 | basic | 0.663 |
| 2016-2020 | 4 | ABSTRACTION | ABSTRACTION | 36 | 160 | 12.16 | 39.65 | 6 | 7 | motor | 0.723 |
| 2016-2020 | 5 | BLOCK-BASED PROGRAMMING | BLOCK-BASED PROGRAMMING | 24 | 90 | 9.02 | 22.00 | 4 | 2 | emerging or declining | 0.37 |
| 2016-2020 | 6 | ALGORITHMIC THINKING | ALGORITHMIC THINKING | 13 | 60 | 5.67 | 15.09 | 1 | 1 | emerging or declining | 0.251 |
| 2016-2020 | 7 | INTRODUCTORY COMPUTER SCIENCE | INTRODUCTORY COMPUTER SCIENCE | 17 | 58 | 5.93 | 45.20 | 3 | 8 | niche | 0.473 |
| 2016-2020 | 8 | SELF-EFFICACY | SELF-EFFICACY | 15 | 43 | 5.71 | 32.89 | 2 | 6 | niche | 0.55 |
| 2021-2026 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 75 | 536 | 13.54 | 16.95 | 7 | 2 | basic | 0.857 |
| 2021-2026 | 2 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 49 | 358 | 12.09 | 17.00 | 6 | 3 | basic | 0.649 |
| 2021-2026 | 3 | DEBUGGING | DEBUGGING | 42 | 193 | 10.84 | 23.00 | 5 | 5 | motor | 0.689 |
| 2021-2026 | 4 | ALGORITHMIC THINKING | ALGORITHMIC THINKING | 26 | 178 | 8.72 | 18.04 | 3 | 4 | emerging or declining | 0.654 |
| 2021-2026 | 5 | ASSESSMENT OF COMPUTATIONAL THINKING | ASSESSMENT OF COMPUTATIONAL THINKING | 31 | 171 | 9.03 | 16.92 | 4 | 1 | emerging or declining | 0.538 |
| 2021-2026 | 6 | K-12 COMPUTER SCIENCE EDUCATION | K-12 COMPUTER SCIENCE EDUCATION | 19 | 73 | 6.71 | 24.22 | 2 | 6 | niche | 0.393 |
| 2021-2026 | 7 | UNPLUGGED ACTIVITIES | UNPLUGGED ACTIVITIES | 8 | 27 | 2.33 | 33.94 | 1 | 7 | niche | 0.695 |

**words**

| period | word | cluster | name | papers | share_of_cluster | pagerank | score | kept |
|:---|:---|---:|:---|---:|---:|---:|---:|:---|
| 2007-2015 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 13 | 0.173 | 0.0198 | 9.66 | yes |
| 2007-2015 | COMPUTING EDUCATION | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 12 | 0.16 | 0.0199 | 8.99 | yes |
| 2007-2015 | K-12 EDUCATION | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 7 | 0.0933 | 0.0124 | 5.28 | yes |
| 2007-2015 | SCRATCH | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 7 | 0.0933 | 0.0122 | 5.27 | yes |
| 2007-2015 | SCIENCE EDUCATION | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 4 | 0.0533 | 0.00741 | 3.04 | yes |
| 2007-2015 | MIDDLE AND HIGH SCHOOL STUDENTS | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 3 | 0.04 | 0.00683 | 2.34 | yes |
| 2007-2015 | INTERDISCIPLINARY COMPUTING | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 2 | 0.0267 | 0.00582 | 1.62 | yes |
| 2007-2015 | ACTIVE LEARNING | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 2 | 0.0267 | 0.00508 | 1.59 | yes |
| 2007-2015 | LANGUAGE ARTS | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 2 | 0.0267 | 0.0046 | 1.56 | yes |
| 2007-2015 | MOOCS | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 2 | 0.0267 | 0.00409 | 1.54 | yes |
| 2007-2015 | STORYTELLING | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 2 | 0.0267 | 0.00324 | 1.50 | yes |
| 2007-2015 | UNPLUGGED ACTIVITIES | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 2 | 0.0267 | 0.00324 | 1.50 | yes |
| 2007-2015 | PRE-SERVICE TEACHERS | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 2 | 0.0267 | 0.00236 | 1.45 | yes |
| 2007-2015 | CREATIVITY | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 0.0133 | 0.00339 | 0.836 | no |
| 2007-2015 | ASSESSMENT DESIGN | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 0.0133 | 0.00303 | 0.818 | no |
| 2007-2015 | BLENDED LEARNING | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 0.0133 | 0.00303 | 0.818 | no |
| 2007-2015 | DEEPER LEARNING | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 0.0133 | 0.00303 | 0.818 | no |
| 2007-2015 | ANDROID | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 0.0133 | 0.00223 | 0.778 | no |
| 2007-2015 | CREATIVE COMMONS LICENSES | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 0.0133 | 0.00223 | 0.778 | no |
| 2007-2015 | FREE SOFTWARE | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 | 0.0133 | 0.00223 | 0.778 | no |

*20 of 750 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "words") is the table.*

**papers**

| period | paper | label | doi | year | citations | terms | pagerank | cluster | name | share |
|:---|---:|:---|:---|---:|---:|---:|---:|---:|:---|---:|
| 2007-2015 | 1 | Peter B. Henderson, 2007, ACM Technical Symposium on Computer Science Educati... | 10.1145/1227310.1227378 | 2007 | 113 | 0 | 0 |  |  |  |
| 2007-2015 | 2 | James Jian Qiang Lu, 2009, ACM Technical Symposium on Computer Science Educat... | 10.1145/1508865.1508959 | 2009 | 264 | 3 | 0.0593 | 2 | COMPUTER SCIENCE EDUCATION | 0.628 |
| 2007-2015 | 3 | Ashok Ram Basawapatna, 2011, ACM Technical Symposium on Computer Science Educ... | 10.1145/1953163.1953241 | 2011 | 203 | 4 | 0.0231 | 7 | ABSTRACTION | 0.801 |
| 2007-2015 | 4 | Aman Kumar Yadav, 2011, ACM Technical Symposium on Computer Science Education... | 10.1145/1953163.1953297 | 2011 | 347 | 2 | 0.0222 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 1 |
| 2007-2015 | 5 | Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 10.1145/2576872 | 2014 | 914 | 5 | 0.0583 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 0.758 |
| 2007-2015 | 6 | Ljubomir Perkovic, 2010, ACM Conference on Innovation and Technology in Compu... | 10.1145/1822090.1822126 | 2010 | 159 | 2 | 0.0157 | 2 | COMPUTER SCIENCE EDUCATION | 0.512 |
| 2007-2015 | 7 | Paul Curzon, 2013, Workshop in Primary and Secondary Computing Education | 10.1145/2532748.2611263 | 2013 | 48 | 4 | 0.0307 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 0.773 |
| 2007-2015 | 8 | Ursula Wolz, 2011, ACM Transactions on Computing Education | 10.1145/1993069.1993073 | 2011 | 133 | 4 | 0.0495 | 3 | JUNIOR HIGH SCHOOL STUDENTS | 0.774 |
| 2007-2015 | 9 | Cynthia C. Selby, 2012, Workshop in Primary and Secondary Computing Education | 10.1145/2481449.2481466 | 2012 | 42 | 3 | 0.0375 |  |  |  |
| 2007-2015 | 10 | Cynthia C. Selby, 2015, Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818315 | 2015 | 228 | 5 | 0.0864 |  |  |  |
| 2007-2015 | 11 | Linda Werner, 2012, ACM Technical Symposium on Computer Science Education (SI... | 10.1145/2157136.2157200 | 2012 | 437 | 3 | 0.0347 | 3 | JUNIOR HIGH SCHOOL STUDENTS | 0.696 |
| 2007-2015 | 12 | James Walden, 2013, ACM Conference on Innovation and Technology in Computer S... | 10.1145/2462476.2483797 | 2013 | 38 | 3 | 0.0189 |  |  |  |
| 2007-2015 | 13 | Vicki H. Allan, 2010, ACM Technical Symposium on Computer Science Education (... | 10.1145/1734263.1734395 | 2010 | 62 | 1 | 0.00235 | 3 | JUNIOR HIGH SCHOOL STUDENTS | 1 |
| 2007-2015 | 14 | Amber Settle, 2012, ACM Conference on Innovation and Technology in Computer S... | 10.1145/2325296.2325306 | 2012 | 156 | 5 | 0.0571 | 2 | COMPUTER SCIENCE EDUCATION | 1 |
| 2007-2015 | 15 | Linda M. Seiter, 2013, ACM Conference on International Computing Education Re... | 10.1145/2493394.2493403 | 2013 | 284 | 3 | 0.0172 | 4 | CURRICULUM DEVELOPMENT | 1 |
| 2007-2015 | 16 | Paul Curzon, 2014, Workshop in Primary and Secondary Computing Education | 10.1145/2670757.2670767 | 2014 | 153 | 4 | 0.0519 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | 0.749 |
| 2007-2015 | 17 | Owen L. Astrachan, 2009, ACM Technical Symposium on Computer Science Educatio... | 10.1145/1508865.1509053 | 2009 | 27 | 1 | 0.0361 | 2 | COMPUTER SCIENCE EDUCATION | 1 |
| 2007-2015 | 18 | Paul Curzon, 2009, ACM Conference on Innovation and Technology in Computer Sc... | 10.1145/1562877.1562941 | 2009 | 15 | 2 | 0.0435 | 2 | COMPUTER SCIENCE EDUCATION | 1 |
| 2007-2015 | 19 | Vicki E. Bennett, 2013, ACM Technical Symposium on Computer Science Education... | 10.1145/2445196.2445302 | 2013 | 33 | 1 | 0.00558 | 10 | GAME DESIGN EDUCATION | 1 |
| 2007-2015 | 20 | Susanne E. Hambrusch, 2009, ACM Technical Symposium on Computer Science Educa... | 10.1145/1508865.1508931 | 2009 | 88 | 3 | 0.0103 | 7 | ABSTRACTION | 1 |

*20 of 760 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "papers") is the table.*

**stability**

| period    | run | seed | clusters | modularity | adjusted_rand |   nmi | kept |
|:----------|----:|-----:|---------:|-----------:|--------------:|------:|:-----|
| 2007-2015 |   1 | 1234 |       11 |      0.492 |         0.783 | 0.884 | no   |
| 2007-2015 |   2 | 1235 |       11 |      0.479 |          0.41 | 0.654 | no   |
| 2007-2015 |   3 | 1236 |       11 |      0.494 |         0.617 | 0.779 | no   |
| 2007-2015 |   4 | 1237 |       10 |      0.486 |         0.328 |  0.58 | no   |
| 2007-2015 |   5 | 1238 |       13 |      0.487 |         0.656 | 0.789 | no   |
| 2007-2015 |   6 | 1239 |       12 |      0.484 |         0.516 | 0.702 | no   |
| 2007-2015 |   7 | 1240 |       11 |      0.493 |         0.625 | 0.775 | no   |
| 2007-2015 |   8 | 1241 |       10 |      0.492 |         0.527 | 0.711 | no   |
| 2007-2015 |   9 | 1242 |       13 |      0.487 |         0.502 | 0.707 | no   |
| 2007-2015 |  10 | 1243 |       12 |      0.495 |             1 |     1 | yes  |
| 2016-2020 |   1 | 1234 |        9 |       0.34 |         0.375 | 0.539 | no   |
| 2016-2020 |   2 | 1235 |        9 |      0.335 |         0.341 | 0.468 | no   |
| 2016-2020 |   3 | 1236 |        9 |      0.335 |         0.394 | 0.521 | no   |
| 2016-2020 |   4 | 1237 |        8 |      0.336 |         0.452 | 0.563 | no   |
| 2016-2020 |   5 | 1238 |        9 |      0.344 |             1 |     1 | yes  |
| 2016-2020 |   6 | 1239 |        8 |      0.339 |         0.415 | 0.542 | no   |
| 2016-2020 |   7 | 1240 |        9 |      0.343 |         0.462 | 0.595 | no   |
| 2016-2020 |   8 | 1241 |        9 |      0.342 |         0.553 | 0.654 | no   |
| 2016-2020 |   9 | 1242 |        7 |      0.344 |         0.538 |  0.62 | no   |
| 2016-2020 |  10 | 1243 |        9 |      0.332 |         0.379 | 0.512 | no   |
| 2021-2026 |   1 | 1234 |        7 |        0.3 |          0.67 | 0.697 | no   |
| 2021-2026 |   2 | 1235 |        7 |      0.298 |          0.57 | 0.618 | no   |
| 2021-2026 |   3 | 1236 |        7 |      0.296 |         0.538 | 0.592 | no   |
| 2021-2026 |   4 | 1237 |        5 |      0.293 |         0.562 | 0.588 | no   |
| 2021-2026 |   5 | 1238 |        7 |      0.299 |         0.731 | 0.717 | no   |
| 2021-2026 |   6 | 1239 |        6 |      0.299 |         0.612 | 0.605 | no   |
| 2021-2026 |   7 | 1240 |        7 |        0.3 |             1 |     1 | yes  |
| 2021-2026 |   8 | 1241 |        7 |      0.299 |         0.696 |  0.68 | no   |
| 2021-2026 |   9 | 1242 |        7 |        0.3 |          0.57 | 0.583 | no   |
| 2021-2026 |  10 | 1243 |        7 |      0.297 |         0.649 | 0.699 | no   |

**overlap**

| period_from | period_to | keywords_from | keywords_to | shared | discontinued | new | stability | percent_new |
|:---|:---|---:|---:|---:|---:|---:|---:|---:|
| 2007-2015 | 2016-2020 | 507 | 977 | 181 | 326 | 796 | 0.139 | 81.47 |
| 2016-2020 | 2021-2026 | 977 | 1,402 | 358 | 619 | 1,044 | 0.177 | 74.47 |

The three periods have 10, 8 and 7 themes. In the first period, with 127
papers, 158 of the 250 keywords have fewer than two papers and are left
out of the measures, so its themes are small: the largest, teacher
professional development, has 13 keywords. The vocabulary renews itself
fast: 81.47% of the 977 keywords of 2016-2020 were not used in
2007-2015, and 74.47% of the 1,402 keywords of 2021-2026 were not used
in 2016-2020. The stability of the vocabulary, the Jaccard index of the
keywords of two periods, rises from 0.139 to 0.177. Each table of the
result holds 20 rows on the page; the links are ordered by the theme
they come from. The strongest link of the first rows joins computer
science education in 2007-2015 to the theme of the same name in
2016-2020: 5 shared keywords, an inclusion index of 0.5 and a weighted
inclusion of 0.704.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``evolved``)`

![](conceptual-structure_files/figure-html/evolution-plot-1.png)

Teacher professional development runs through the three periods, and in
2021-2026 it also takes in computer science education, which was a theme
of its own in the first two. Programming education runs through the
three periods. Abstraction runs from the first period to the second and
then divides into algorithmic thinking and unplugged activities. Three
themes of 2021-2026 receive no link of 0.2 or more and are not drawn:
debugging, the assessment of computational thinking and K-12 computer
science education. No theme of 2016-2020 passes enough of its keywords
and their papers to them, so they are new themes of the last period
rather than the continuation of one earlier theme.

The themes of every period are one table.

\
`period_themes`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"themes"``)`\
`period_themes`

| period | cluster | name | label | words | frequency | centrality | density | rank_centrality | rank_density | quadrant | seed_stability |
|:---|---:|:---|:---|---:|---:|---:|---:|---:|---:|:---|---:|
| 2007-2015 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 13 | 60 | 4.87 | 28.63 | 10 | 10 | motor | 0.701 |
| 2007-2015 | 2 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION | 10 | 54 | 3.60 | 11.52 | 8 | 3 | basic | 0.59 |
| 2007-2015 | 3 | JUNIOR HIGH SCHOOL STUDENTS | JUNIOR HIGH SCHOOL STUDENTS | 12 | 54 | 4.03 | 15.31 | 9 | 4 | basic | 0.527 |
| 2007-2015 | 4 | CURRICULUM DEVELOPMENT | CURRICULUM DEVELOPMENT | 11 | 45 | 2.98 | 20.89 | 6 | 7 | motor | 0.622 |
| 2007-2015 | 5 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 9 | 38 | 1.79 | 17.99 | 3 | 5 | emerging or declining | 0.647 |
| 2007-2015 | 6 | STUDENT MOTIVATION | STUDENT MOTIVATION | 10 | 38 | 3.38 | 18.59 | 7 | 6 | motor | 0.734 |
| 2007-2015 | 7 | ABSTRACTION | ABSTRACTION | 10 | 32 | 2.39 | 21.98 | 4 | 8 | niche | 0.468 |
| 2007-2015 | 8 | COMPUTER SCIENCE CURRICULUM | COMPUTER SCIENCE CURRICULUM | 10 | 30 | 2.61 | 26.25 | 5 | 9 | niche | 0.646 |
| 2007-2015 | 9 | INTERDISCIPLINARY COLLABORATION | INTERDISCIPLINARY COLLABORATION | 4 | 14 | 0.831 | 5.21 | 2 | 1 | emerging or declining | 0.619 |
| 2007-2015 | 10 | GAME DESIGN EDUCATION | GAME DESIGN EDUCATION | 3 | 8 | 0.57 | 11.11 | 1 | 2 | emerging or declining | 0.444 |
| 2016-2020 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 55 | 238 | 15.24 | 28.66 | 8 | 5 | motor | 0.567 |
| 2016-2020 | 2 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION | 43 | 207 | 11.88 | 23.12 | 5 | 3 | basic | 0.531 |
| 2016-2020 | 3 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 33 | 190 | 12.43 | 23.35 | 7 | 4 | basic | 0.663 |
| 2016-2020 | 4 | ABSTRACTION | ABSTRACTION | 36 | 160 | 12.16 | 39.65 | 6 | 7 | motor | 0.723 |
| 2016-2020 | 5 | BLOCK-BASED PROGRAMMING | BLOCK-BASED PROGRAMMING | 24 | 90 | 9.02 | 22.00 | 4 | 2 | emerging or declining | 0.37 |
| 2016-2020 | 6 | ALGORITHMIC THINKING | ALGORITHMIC THINKING | 13 | 60 | 5.67 | 15.09 | 1 | 1 | emerging or declining | 0.251 |
| 2016-2020 | 7 | INTRODUCTORY COMPUTER SCIENCE | INTRODUCTORY COMPUTER SCIENCE | 17 | 58 | 5.93 | 45.20 | 3 | 8 | niche | 0.473 |
| 2016-2020 | 8 | SELF-EFFICACY | SELF-EFFICACY | 15 | 43 | 5.71 | 32.89 | 2 | 6 | niche | 0.55 |
| 2021-2026 | 1 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 75 | 536 | 13.54 | 16.95 | 7 | 2 | basic | 0.857 |
| 2021-2026 | 2 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 49 | 358 | 12.09 | 17.00 | 6 | 3 | basic | 0.649 |
| 2021-2026 | 3 | DEBUGGING | DEBUGGING | 42 | 193 | 10.84 | 23.00 | 5 | 5 | motor | 0.689 |
| 2021-2026 | 4 | ALGORITHMIC THINKING | ALGORITHMIC THINKING | 26 | 178 | 8.72 | 18.04 | 3 | 4 | emerging or declining | 0.654 |
| 2021-2026 | 5 | ASSESSMENT OF COMPUTATIONAL THINKING | ASSESSMENT OF COMPUTATIONAL THINKING | 31 | 171 | 9.03 | 16.92 | 4 | 1 | emerging or declining | 0.538 |
| 2021-2026 | 6 | K-12 COMPUTER SCIENCE EDUCATION | K-12 COMPUTER SCIENCE EDUCATION | 19 | 73 | 6.71 | 24.22 | 2 | 6 | niche | 0.393 |
| 2021-2026 | 7 | UNPLUGGED ACTIVITIES | UNPLUGGED ACTIVITIES | 8 | 27 | 2.33 | 33.94 | 1 | 7 | niche | 0.695 |

Teacher professional development is the largest theme of every period
(frequency 60, 238 and 536), a motor theme in the first two periods and
a basic theme in the last. Abstraction is a niche theme in 2007-2015 and
a motor theme in 2016-2020. In 2021-2026 debugging is the only motor
theme, and the assessment of computational thinking and algorithmic
thinking are emerging or declining, although each has a frequency above
170: a quadrant places a theme among the themes of its period, not on a
scale of size or growth. The period themes have their own stability
across starts, the column `seed_stability`, from 0.251 for algorithmic
thinking in 2016-2020 to 0.857 for teacher professional development in
2021-2026; the table `stability` of the result holds every run of every
period.

## The themes in one call

[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md)
with the data runs the core analysis, the map, with its defaults;
`remove` goes to it.

\
`whole`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, remove ``=`` ``"computational thinking"``)`\
`#> theme_map: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`\
`#> theme_map: 250 words in 4 clusters; 0 words with fewer than 3 papers are left out of the measures`\
`whole`\
`#> themes(): 1 analysis`\
`#>   map            4 rows`\
`#> Take a table with get_results(x, analysis = "map")`

\
`whole_map`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"map"``)`\
`whole_map`

| cluster | name | label | words | frequency | centrality | density | rank_centrality | rank_density | quadrant | seed_stability |
|---:|:---|:---|---:|---:|---:|---:|---:|---:|:---|---:|
| 1 | PROGRAMMING EDUCATION | PROGRAMMING EDUCATION | 67 | 816 | 10.18 | 8.54 | 4 | 3 | motor | 0.61 |
| 2 | TEACHER PROFESSIONAL DEVELOPMENT | TEACHER PROFESSIONAL DEVELOPMENT | 70 | 729 | 9.45 | 9.68 | 3 | 4 | motor | 0.818 |
| 3 | ABSTRACTION | ABSTRACTION | 52 | 644 | 9.16 | 8.21 | 2 | 2 | emerging or declining | 0.532 |
| 4 | COMPUTER SCIENCE EDUCATION | COMPUTER SCIENCE EDUCATION | 61 | 623 | 8.87 | 7.86 | 1 | 1 | emerging or declining | 0.532 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](conceptual-structure_files/figure-html/themes-plot-1.png)

This is the map of the first section, with each theme named by one
keyword in place of three: the same four themes, with the same
centrality, density and quadrants.

`analysis = "all"` runs the three analyses when `years` is given for the
evolution; `remove` goes to each of them, and a message says which
analysis `years` went to.

\
`every`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"all"``, years ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2020``)``, remove ``=`` ``"computational thinking"``)`\
`` #> themes(): `years` is given to evolution; not to map, structure, which have no such argument ``\
`#> theme_map: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`\
`#> theme_map: 250 words in 4 clusters; 0 words with fewer than 3 papers are left out of the measures`\
`#> conceptual_structure: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> conceptual_structure: 646 author keywords of 2,285 kept, at least 2 papers each; 759 of 760 papers have a kept term, the others are left out`\
`#> conceptual_structure: no paper is nearest the centre of cluster 2, 3: it has no paper named`\
`#> conceptual_structure: MCA, principal coordinates; 3 clusters (chosen by the largest jump in merge heights, at most 5), average linkage`\
`#> theme_evolution: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`\
`#> theme_evolution, 2007-2015: 250 words in 12 clusters; 158 words with fewer than 2 papers are left out of the measures, and with them 2 clusters`\
`#> theme_evolution, 2016-2020: 250 words in 9 clusters; 14 words with fewer than 2 papers are left out of the measures, and with them 1 clusters`\
`#> theme_evolution, 2021-2026: 250 words in 7 clusters; 0 words with fewer than 2 papers are left out of the measures`\
`every`\
`#> themes(): 3 analyses`\
`#>   map            4 rows`\
`#>   structure      646 rows`\
`#>   evolution      79 rows`\
`#> Take a table with get_results(x, analysis = "map")`

The structure, run here with its defaults, maps every keyword of two
papers or more, 646 of them, too many to read on one plane, so the
figures of this result are not drawn: the structure is drawn in its
section above from the keywords of at least 25 papers, and the evolution
in its own with `min_flow = 0.2`. Without `years`, `analysis = "all"`
runs the map and the structure and says that the evolution was left out.

## Every table and figure of the themes

Every table and every figure of the themes is taken from the one result
of
[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md),
in the same way.

\
`# Run: themes(data, analysis = )`\
`whole`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, remove ``=`` ``"computational thinking"``)``      ``# the core analysis, the map`\
`whole`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"all"``)``                       ``# the map and the structure`\
`whole`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"all"``, years ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2020``)``)``  ``# the evolution too`\
`mapped`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"map"``, terms ``=`` ``100``)``         ``# a network of the 100 most frequent keywords`\
`mapped`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"map"``, remove ``=`` ``"computational thinking"``)`\
`structured`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"structure"``, min_degree ``=`` ``25``, remove ``=`` ``"computational thinking"``)`\
`evolved`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"evolution"``, years ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2020``)``, remove ``=`` ``"computational thinking"``)`\
`whole`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, plot ``=`` ``TRUE``)``                            ``# run and draw in one call`\
\
`# Tables: get_results(x, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                          ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"map"``)``                        ``# one row per theme: centrality, density, quadrant`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"map"``, table ``=`` ``"words"``)``       ``# one row per keyword: its theme, papers, PageRank`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"map"``, table ``=`` ``"links"``)``       ``# one row per link of the network`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"map"``, table ``=`` ``"papers"``)``      ``# one row per paper: the theme it is assigned to`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"map"``, table ``=`` ``"shares"``)``      ``# one row per paper and theme it has keywords of`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"map"``, table ``=`` ``"stability"``)``   ``# one row per random start: modularity, agreement`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"term_map"``)``                 ``# one row per keyword: coordinates and cluster`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"dimensions"``)``               ``# one row per dimension: inertia, Benzecri's share`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"clusters"``)``                 ``# one row per cluster: size, centre, leading keywords`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"documents"``)``                ``# one row per paper on the plane`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"contributing"``)``             ``# the papers that contribute most to each cluster`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"cited"``)``                    ``# the most cited papers of each cluster`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``structured``, table ``=`` ``"dendrogram"``)``               ``# one row per merge of the tree`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"evolution"``)``                   ``# one row per link between themes of two periods`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"periods"``)``                     ``# one row per period: papers, keywords, themes`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"themes"``)``                      ``# the themes of every period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``evolved``, table ``=`` ``"overlap"``)``                     ``# the keywords kept, dropped and new between periods`\
\
`# Figures: plot(x, analysis = , type = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                 ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"map"``)``                               ``# the strategic diagram`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``structured``)``                                            ``# the keywords on the plane, by cluster`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``structured``, type ``=`` ``"dendrogram"``)``                       ``# the tree of the clustering`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``evolved``)``                                               ``# the links between the themes of the periods`

## References

Apiola, M., López-Pernas, S., & Saqr, M. (Eds.). (2023). *Past, present
and future of computing education research: A global perspective*.
Springer. <https://doi.org/10.1007/978-3-031-25336-2>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Benzécri, J.-P. (1979). Sur le calcul des taux d’inertie dans l’analyse
d’un questionnaire, addendum et erratum à
``` math
BIN. MULT.
```
. *Les Cahiers de l’Analyse des Données*, 4(3), 377–378.
<https://www.numdam.org/item/CAD_1979__4_3_377_0/>

Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
Fast unfolding of communities in large networks. *Journal of Statistical
Mechanics: Theory and Experiment*, 2008(10), P10008.
<https://doi.org/10.1088/1742-5468/2008/10/P10008>

Bobrowicz, K., López-Pernas, S., Teuber, Z., Saqr, M., & Greiff, S.
(2024). Prospects in the field of learning and individual differences:
Examining the past to forecast the future using bibliometrics. *Learning
and Individual Differences, 109*, 102399.
<https://doi.org/10.1016/j.lindif.2023.102399>

Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual
Web search engine. *Computer Networks and ISDN Systems*, 30(1-7),
107–117. <https://doi.org/10.1016/S0169-7552(98)00110-X>

Callon, M., Courtial, J.-P., & Laville, F. (1991). Co-word analysis as a
tool for describing the network of interactions between basic and
technological research: The case of polymer chemistry. *Scientometrics*,
22(1), 155–205. <https://doi.org/10.1007/BF02019280>

Callon, M., Courtial, J.-P., Turner, W. A., & Bauin, S. (1983). From
translations to problematic networks: An introduction to co-word
analysis. *Social Science Information*, 22(2), 191–235.
<https://doi.org/10.1177/053901883022002003>

Cobo, M. J., López-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
(2011). An approach for detecting, quantifying, and visualizing the
evolution of a research field: A practical application to the Fuzzy Sets
Theory field. *Journal of Informetrics*, 5(1), 146–166.
<https://doi.org/10.1016/j.joi.2010.10.002>

Danon, L., Díaz-Guilera, A., Duch, J., & Arenas, A. (2005). Comparing
community structure identification. *Journal of Statistical Mechanics:
Theory and Experiment*, 2005(09), P09008.
<https://doi.org/10.1088/1742-5468/2005/09/P09008>

Greenacre, M. (2017). *Correspondence analysis in practice* (3rd ed.).
Chapman and Hall/CRC. <https://doi.org/10.1201/9781315369983>

Hernández-García, Á., Cuenca-Enrique, C., Traxler, A., López-Pernas, S.,
Conde-González, M. Á., & Saqr, M. (2024). Community detection in
learning networks using R. In M. Saqr & S. López-Pernas (Eds.),
*Learning analytics methods and tutorials: A practical guide using R*
(pp. 519–540). Springer. <https://doi.org/10.1007/978-3-031-54464-4_16>

Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of
Classification*, 2(1), 193–218. <https://doi.org/10.1007/BF01908075>

Le Roux, B., & Rouanet, H. (2010). *Multiple correspondence analysis*.
SAGE. <https://doi.org/10.4135/9781412993906>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts.
<https://doi.org/10.48550/arXiv.2205.01833>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education:
A travelogue through five decades. *IEEE Access, 10*, 32361–32380.
<https://doi.org/10.1109/ACCESS.2022.3159674>

van Eck, N. J., & Waltman, L. (2009). How to normalize cooccurrence
data? An analysis of some well-known similarity measures. *Journal of
the American Society for Information Science and Technology*, 60(8),
1635–1651. <https://doi.org/10.1002/asi.21075>

Ward, J. H. (1963). Hierarchical grouping to optimize an objective
function. *Journal of the American Statistical Association*, 58(301),
236–244. <https://doi.org/10.1080/01621459.1963.10500845>
