# Comparison of groups

A comparison applies one analysis to several groups of papers. The
argument `compare` defines the groups by the gender of the first author,
by Global South and Global North, or by a field such as year, journal or
country. All subjects of the package accept the argument.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Related studies describe computing education research in the Global
South (Agbo et al., 2023) and by country, institution and venue (Apiola
et al., 2022).

## Data

Two corpora are used: `computational_thinking` (760 papers), described
in [The development of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data),
and `gendernordics` (3,410 papers on gender equality), described in
[Gender](https://pak.dynasite.org/scientometrics/articles/gender.html#data).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``gendernordics``)`

## Interpretation

Each group is analysed as a separate corpus. Counts and the h-index
increase with the number of papers, so groups of different size are
compared by shares, means and medians. The comparison is descriptive and
contains no significance test.

Percentiles, normalised citations, disruption and local citations refer
to all papers of a corpus and are unavailable within groups.

## Gender of the first author

`compare = "gender"` groups papers by the gender of the first author,
and `"gender_last"` by the gender of the last author. Gender is inferred
from first names, with the limits described in
[Gender](https://pak.dynasite.org/scientometrics/articles/gender.html#limits)
(Santamaría & Mihaljević, 2018). The search term of the corpus and the
names of the countries are removed from the keywords.

\
`topics`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``gendered``, analysis ``=`` ``"descriptives"``, compare ``=`` ``"gender"``, n ``=`` ``10``,`\
`                   remove ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"gender equality"``, ``"Sweden"``, ``"Norway"``, ``"Finland"``, ``"Denmark"``)``)`

`measure = "percent"` draws the share of the papers of each group.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``topics``, measure ``=`` ``"percent"``)`

![](comparison_files/figure-html/gender-plot-1.png)![](comparison_files/figure-html/gender-plot-2.png)

A woman is the first author of 2,021 papers and a man of 589; the first
author of 800 papers is unassigned. Gender equality policy is the most
frequent keyword of papers with a woman as first author (8.9%, against
4.4% with a man). Masculinity is the most frequent keyword of papers
with a man as first author (5.8%) and is outside the ten most frequent
with a woman. Gender inequality, gender norms, gender equality policy
and women’s rights are among the ten most frequent keywords of both
groups.

Differences in citations between women and men are reported for many
fields (Larivière et al., 2013). The years 2010 to 2023 exclude the most
recent papers, which had little time to be cited.

\
`cited`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``gendered``, analysis ``=`` ``"distribution"``, compare ``=`` ``"gender"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2023``)``)`\
`cited_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cited``, table ``=`` ``"summary"``)`\
`cited_summary`

| group               | measure |  value |
|:--------------------|:--------|-------:|
| First author female | n       |  1,382 |
| First author female | mean    |  28.85 |
| First author female | sd      |  54.19 |
| First author female | median  |     12 |
| First author female | q25     |      2 |
| First author female | q75     |  34.75 |
| First author female | p90     |     70 |
| First author female | p99     | 231.19 |
| First author female | max     |    954 |
| First author male   | n       |    386 |
| First author male   | mean    |  32.80 |
| First author male   | sd      |  66.48 |
| First author male   | median  |     12 |
| First author male   | q25     |      1 |
| First author male   | q75     |     35 |
| First author male   | p90     |     73 |
| First author male   | p99     | 378.90 |
| First author male   | max     |    598 |

The median is 12 citations in both groups. The mean is 28.8 with a woman
and 32.8 with a man as first author; the difference between means and
medians reflects a small number of highly cited papers.

## Global South and Global North

`compare = "north_south"` groups papers by the countries of all authors.
The Global North comprises the developed economies of UNCTAD (2025):
Europe, Northern America, Israel, Japan, the Republic of Korea,
Australia and New Zealand. The Global South comprises all other
countries. Papers with authors in both form a third group.

\
`regions`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, compare ``=`` ``"north_south"``, n ``=`` ``10``,`\
`                    remove ``=`` ``"computational thinking"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``regions``, measure ``=`` ``"percent"``)`

![](comparison_files/figure-html/north-south-plot-1.png)![](comparison_files/figure-html/north-south-plot-2.png)![](comparison_files/figure-html/north-south-plot-3.png)

The Global South contributes 74 papers (9.7%), the Global North 653
(85.9%), and both together 24 (3.2%); 9 papers have no country.
Programming education is the most frequent keyword of the Global South
(33.8% of the papers, against 14.7% in the Global North). Teacher
professional development is the most frequent keyword of the Global
North (16.1%, against 10.8%). Percentages of the third group rest on 24
papers.

## Periods

`groups` selects values of a field. A named list combines several values
in one group, here the years of two periods.

\
`periods`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"descriptives"``, compare ``=`` ``"year"``, current_year ``=`` ``2026``,`\
`                   groups ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``"2007-2016"`` ``=`` ``2007``:``2016``, ``"2017-2026"`` ``=`` ``2017``:``2026``)``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``periods``, measure ``=`` ``"percent"``)`

![](comparison_files/figure-html/periods-plot-1.png)![](comparison_files/figure-html/periods-plot-2.png)

The first period contains 151 papers in nine venues and the second 609
papers in eleven. The share of SIGCSE decreases from 48.3% to 34.2%. The
share of Informatics in Education increases from 2.0% to 9.9%, and the
share of Computer Science Education from 2.6% to 9.4%.

## Countries

A paper with authors in two of the countries belongs to both groups.

\
`nations`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"distribution"``, compare ``=`` ``"country"``,`\
`                     groups ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"United States"``, ``"Finland"``)``)`\
`nations_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``nations``, table ``=`` ``"summary"``)`\
`nations_summary`

| group         | measure |  value |
|:--------------|:--------|-------:|
| United States | n       |    407 |
| United States | mean    |  30.94 |
| United States | sd      |  73.37 |
| United States | median  |      9 |
| United States | q25     |      2 |
| United States | q75     |     30 |
| United States | p90     |     71 |
| United States | p99     | 346.10 |
| United States | max     |    914 |
| Finland       | n       |     28 |
| Finland       | mean    |  23.39 |
| Finland       | sd      |  39.43 |
| Finland       | median  |      8 |
| Finland       | q25     |      3 |
| Finland       | q75     |  22.50 |
| Finland       | p90     |  50.20 |
| Finland       | p99     | 153.19 |
| Finland       | max     |    154 |

Authors in the United States contribute to 407 papers and authors in
Finland to 28; 2 papers belong to both groups. The median is 9 citations
for the United States and 8 for Finland, and the mean 30.9 and 23.4. The
most cited paper has 914 citations in the first group and 154 in the
second.

## Further tables and figures

\
`topics``                                                         ``# table of each group`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``topics``)``                                            ``# all groups in one table`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``topics``)``                                                ``# number of papers in each group`\
[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, compare ``=`` ``"journal"``)``   ``# three largest venues`\
[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, compare ``=`` ``"north_south"``)``                        ``# core analyses of authorship`\
[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, compare ``=`` ``"country"``,   ``# groups of countries`\
`         groups ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``Nordic ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Finland"``, ``"Sweden"``, ``"Norway"``, ``"Denmark"``)``,`\
`                       Baltic ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Estonia"``, ``"Latvia"``, ``"Lithuania"``)``)``)`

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

Larivière, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R.
(2013). Bibliometrics: Global gender disparities in science. *Nature,
504*(7479), 211–213. <https://doi.org/10.1038/504211a>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Santamaría, L., & Mihaljević, H. (2018). Comparison and benchmark of
name-to-gender inference services. *PeerJ Computer Science, 4*, e156.
<https://doi.org/10.7717/peerj-cs.156>

UNCTAD. (2025). *UNCTADstat: Classifications*.
<https://unctadstat.unctad.org/EN/Classifications.html>
