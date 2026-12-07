# The citations of a field

Citation counts depend on the age and the document type of a paper. This
chapter describes the most cited papers and the distribution of
citations, indicators adjusted for age and document type, the citations
within the corpus, disruption, and the historiograph of the field.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
The influential papers of computing education research are described in
Apiola et al. (2022), and the impact beyond academia in Saqr et al.
(2023).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
Citations are the counts of OpenAlex on 3 December 2026, from all
indexed works. Local citations, disruption and the historiograph use the
reference lists of the 760 papers.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Most cited papers

Papers are ranked by number of citations. Citations per year are
$`c / (Y - y + 1)`$ for a paper of year $`y`$ with $`c`$ citations and a
reference year $`Y`$ of 2026. Normalised citations are defined
[below](#normalised).

\
`ranked`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"ranking"``, n ``=`` ``10``, current_year ``=`` ``2026``)`\
`ranked`

**Most cited papers: 10 of 760**

| paper | doi | citations | citations_per_year | normalized_citations |
|:---|:---|---:|---:|---:|
| Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 10.1145/2576872 | 914 | 70.31 | 13.70 |
| Christian Puhlmann Brackmann, 2017, Workshop in Primary and Secondary Computi... | 10.1145/3137065.3137069 | 537 | 53.70 | 10.92 |
| Shuchi Grover, 2015, Computer Science Education | 10.1080/08993408.2015.1033142 | 535 | 44.58 | 7.48 |
| Paul C. Denny, 2023, ACM Technical Symposium on Computer Science Education (S... | 10.1145/3545945.3569823 | 497 | 124.25 | 28.55 |
| Matti Tedre, 2016, Koli Calling International Conference on Computing Educati... | 10.1145/2999541.2999542 | 452 | 41.09 | 9.53 |
| Linda Werner, 2012, ACM Technical Symposium on Computer Science Education (SI... | 10.1145/2157136.2157200 | 437 | 29.13 | 5.84 |
| Alexander Repenning, 2010, ACM Technical Symposium on Computer Science Educat... | 10.1145/1734263.1734357 | 388 | 22.82 | 5.87 |
| Aman Kumar Yadav, 2011, ACM Technical Symposium on Computer Science Education... | 10.1145/1953163.1953297 | 347 | 21.69 | 3.51 |
| Paul C. Denny, 2024, ACM Technical Symposium on Computer Science Education (S... | 10.1145/3626252.3630909 | 332 | 110.67 | 27.67 |
| Linda M. Seiter, 2013, ACM Conference on International Computing Education Re... | 10.1145/2493394.2493403 | 284 | 20.29 | 5.27 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ranked``)`

![](citation-indicators_files/figure-html/citations-ranking-plot-1.png)

The most cited paper, by Yadav (2014) in *ACM Transactions on Computing
Education*, has 914 citations, 70.31 per year. Two papers by Denny have
the highest citations per year: 124.25 for the paper of 2023 (497
citations) and 110.67 for the paper of 2024 (332 citations).

## Distribution of citations

The distribution of citations is the number of citations per paper.

\
`spread`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"summary"``)`\
`spread_summary`

| measure |  value |
|:--------|-------:|
| n       |    760 |
| mean    |  29.07 |
| sd      |  67.07 |
| median  |      9 |
| q25     |      2 |
| q75     |  28.25 |
| p90     |     71 |
| p99     | 338.15 |
| max     |    914 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](citation-indicators_files/figure-html/citations-distribution-plot-1.png)

The mean is 29.07 citations and the median 9. A quarter of the papers
have at most 2 citations, and 108 papers (14.21%) have none. The figure
omits the 8 papers with 347 to 914 citations.

## Percentiles by year and document type

Papers of the same year and document type form a reference set. In a set
of $`n`$ papers, of which $`b`$ are cited less than a given paper and
$`e`$ equally often (the paper included), the percentile of the paper is

``` math
P = 100 \, \frac{b + e/2}{n} .
```

For a set of papers $`U`$, such as a venue, with $`\tau_i`$ the fraction
of paper $`i`$ that belongs to the top 10% of the reference set, the
percentage of papers in the top 10% (Waltman & Schreiber, 2013) is

``` math
\text{PP}_{\text{top 10\%}} = \frac{100}{|U|} \sum_{i \in U} \tau_i .
```

The expected value is 10. The reference sets contain papers of this
corpus only.

\
`percentiled`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"percentiles"``)`\
`venues`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``percentiled``, table ``=`` ``"units"``)`\
`venues`

| journal | papers | mean_percentile | pp_top_10 | pp_top_1 | percent_outstandingly |
|:---|---:|---:|---:|---:|---:|
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 50.95 | 8.77 | 0.922 | 4.63 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 48.99 | 10.05 | 1.25 | 3.70 |
| Workshop in Primary and Secondary Computing Education | 67 | 52.26 | 11.57 | 1.75 | 7.46 |
| Informatics in Education | 63 | 51.44 | 7.20 | 0.587 | 4.92 |
| Computer Science Education | 61 | 50.71 | 10.52 | 0.713 | 6.78 |
| ACM Conference on International Computing Education Research (ICER) | 49 | 42.76 | 13.47 | 0.531 | 8.16 |
| Koli Calling International Conference on Computing Education Research | 44 | 49.13 | 9.66 | 0.545 | 7.14 |
| ACM Transactions on Computing Education | 40 | 58.95 | 14.25 | 1.70 | 17.95 |
| International Journal of Computer Science Education in Schools | 33 | 36.09 | 9.85 | 1.53 | 9.38 |
| ACM Global Computing Education Conference (CompEd) | 10 | 44.90 | 0 | 0 | 0 |
| Australasian Computing Education Conference | 4 | 74.99 | 50 | 0 | 0 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``percentiled``)`

![](citation-indicators_files/figure-html/citations-percentiles-plot-1.png)

*ACM Transactions on Computing Education* has 14.25% of 40 papers in the
top 10%, ICER 13.47% of 49, SIGCSE 8.77% of 281 and *Informatics in
Education* 7.20%. The values of the Australasian Computing Education
Conference (50%) and CompEd (0%) are based on 4 and 10 papers. The 760
papers form 41 reference sets, and percentiles in small sets are coarse:
Yadav (2014), the most cited of four articles of 2014, has a percentile
of 87.50.

`by = "year"` forms the reference sets by year alone, and
`unit = "type"` summarises the document types.

\
`by_type`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"percentiles"``, by ``=`` ``"year"``, unit ``=`` ``"type"``)`\
`types`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_type``, table ``=`` ``"units"``)`\
`types`

| type | papers | mean_percentile | pp_top_10 | pp_top_1 | percent_outstandingly |
|:---|---:|---:|---:|---:|---:|
| conference-paper | 559 | 43.16 | 5.57 | 0.487 | 2.50 |
| article | 191 | 68.41 | 21.24 | 2.31 | 8.38 |
| review | 10 | 80.47 | 43.00 | 4.70 | 20 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_type``)`

![](citation-indicators_files/figure-html/citations-percentiles-type-plot-1.png)

Among papers of the same year, 21.24% of the 191 articles, 5.57% of the
559 conference papers and 43.00% of the 10 reviews are in the top 10%.
Reference sets without the document type favour venues that publish
articles.

## Normalised citation scores

The normalised citation score (NCS) of paper $`i`$ is the number of
citations $`c_i`$ divided by the mean citations $`\bar{c}_{y}`$ of the
papers of the same year $`y`$ in the corpus; the mean normalised
citation score (MNCS; Waltman et al., 2011) of a set of papers $`U`$ is
the mean of the scores:

``` math
\text{NCS}_i = \frac{c_i}{\bar{c}_{y}}, \qquad
\text{MNCS}_U = \frac{1}{|U|} \sum_{i \in U} \text{NCS}_i .
```

The scores are relative to this corpus. The year 2026 is excluded with
`span`, because mean citations of 0.479 in an incomplete year give a
score of 10.44 to a paper with 5 citations.

\
`normalised`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"normalised"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2007``, ``2025``)``)`\
`normalised_papers`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``normalised``, table ``=`` ``"normalized_citations"``)`\
`normalised_papers`

| paper | year | citations | year_mean_citations | ncs_within_data |
|:---|---:|---:|---:|---:|
| Paul C. Denny, 2023, ACM Technical Symposium on Computer Science Education (S... | 2023 | 497 | 17.41 | 28.55 |
| Paul C. Denny, 2024, ACM Technical Symposium on Computer Science Education (S... | 2024 | 332 | 12 | 27.67 |
| Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 2014 | 914 | 66.72 | 13.70 |
| Christian Puhlmann Brackmann, 2017, Workshop in Primary and Secondary Computi... | 2017 | 537 | 49.17 | 10.92 |
| Wendy Huang, 2020, Computer Science Education | 2020 | 250 | 25.11 | 9.95 |
| Matti Tedre, 2016, Koli Calling International Conference on Computing Educati... | 2016 | 452 | 47.42 | 9.53 |
| Jurgita Bagdonaite, 2025, Informatics in Education | 2025 | 36 | 4.66 | 7.73 |
| Shuchi Grover, 2015, Computer Science Education | 2015 | 535 | 71.54 | 7.48 |
| Orit Hazzan, 2025, ACM Transactions on Computing Education | 2025 | 34 | 4.66 | 7.30 |
| Peter James Denning, 2021, Informatics in Education | 2021 | 151 | 21.92 | 6.89 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``normalised``)`

![](citation-indicators_files/figure-html/citations-normalised-span-plot-1.png)

The papers by Denny have the highest scores, 28.55 and 27.67, followed
by Yadav (2014) with 13.70.

`by = "sources"` gives the scores of the venues, here for all years.

\
`by_venue`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"normalised"``, by ``=`` ``"sources"``, order_by ``=`` ``"mean"``)`\
`venue_scores`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_venue``, table ``=`` ``"normalized_citations"``)`\
`venue_scores`

| name | papers | citations | mean_citations | mean_ncs_within_data | credit | credited_citations | total_ncs_within_data |
|:---|---:|---:|---:|---:|---:|---:|---:|
| ACM Transactions on Computing Education | 40 | 2,456 | 61.40 | 2.33 | 40 | 2,456 | 93.27 |
| Informatics in Education | 63 | 2,546 | 40.41 | 1.89 | 63 | 2,546 | 118.85 |
| Computer Science Education | 61 | 2,156 | 35.34 | 1.49 | 61 | 2,156 | 90.75 |
| International Journal of Computer Science Education in Schools | 33 | 873 | 26.45 | 1.09 | 33 | 873 | 36.04 |
| Australasian Computing Education Conference | 4 | 87 | 21.75 | 1.03 | 4 | 87 | 4.14 |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 7,139 | 25.41 | 0.833 | 281 | 7,139 | 234.12 |
| Workshop in Primary and Secondary Computing Education | 67 | 2,210 | 32.99 | 0.748 | 67 | 2,210 | 50.13 |
| Koli Calling International Conference on Computing Education Research | 44 | 1,107 | 25.16 | 0.741 | 44 | 1,107 | 32.60 |
| ACM Conference on International Computing Education Research (ICER) | 49 | 1,062 | 21.67 | 0.664 | 49 | 1,062 | 32.55 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 2,380 | 22.04 | 0.6 | 108 | 2,380 | 64.81 |
| ACM Global Computing Education Conference (CompEd) | 10 | 75 | 7.50 | 0.275 | 10 | 75 | 2.75 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_venue``)`

![](citation-indicators_files/figure-html/citations-normalised-sources-plot-1.png)

The four journals have the highest mean scores: *ACM Transactions on
Computing Education* 2.33, *Informatics in Education* 1.89, *Computer
Science Education* 1.49 and the *International Journal of Computer
Science Education in Schools* 1.09. SIGCSE has a mean score of 0.833,
ICER 0.664, ITiCSE 0.6 and CompEd 0.275. The scores combine the impact
of a venue with the document type; the percentiles by year and type
separate the two.

## Local citations

The local citation score (`lcs`) is the number of papers of the corpus
that cite a paper; the global citation score (`gcs`) is the count of
OpenAlex. References are matched to papers of the corpus by DOI, and by
title when the DOI is missing.

\
`local`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"local"``)`\
`local_scores`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``local``, table ``=`` ``"local_citations"``)`\
`local_scores`

| id | lcs | gcs | year | title | journal | doi |
|:---|---:|---:|---:|:---|:---|:---|
| 7 | 44 | 914 | 2014 | Computational Thinking in Elementary and Secondary Teacher Education | ACM Transactions on Computing Education | 10.1145/2576872 |
| 20 | 44 | 437 | 2012 | The fairy performance assessment: measuring computational thinking in middle ... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2157136.2157200 |
| 599 | 30 | 535 | 2015 | Designing for deeper learning in a blended computer science course for middle... | Computer Science Education | 10.1080/08993408.2015.1033142 |
| 26 | 28 | 284 | 2013 | Modeling the learning progressions of computational thinking of primary grade... | ACM Conference on International Computing Education Research (ICER) | 10.1145/2493394.2493403 |
| 3 | 26 | 452 | 2016 | The long quest for computational thinking | Koli Calling International Conference on Computing Education Research | 10.1145/2999541.2999542 |
| 40 | 25 | 388 | 2010 | Scalable game design and the development of a checklist for getting computati... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1734263.1734357 |
| 5 | 20 | 203 | 2011 | Recognizing computational thinking patterns | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1953163.1953241 |
| 87 | 19 | 219 | 2016 | Bebras - a Sustainable Community Building Model for the Concept Based Learnin... | Informatics in Education | 10.15388/infedu.2016.02 |
| 427 | 19 | 261 | 2015 | Dr. Scratch: a Web Tool to Automatically Evaluate Scratch Projects | Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818338 |
| 27 | 18 | 153 | 2014 | Introducing teachers to computational thinking using unplugged storytelling | Workshop in Primary and Secondary Computing Education | 10.1145/2670757.2670767 |
| 93 | 17 | 81 | 2019 | Development of a Lean Computational Thinking Abilities Assessment for Middle ... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/3287324.3287390 |
| 6 | 16 | 347 | 2011 | Introducing computational thinking in education courses | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1953163.1953297 |
| 10 | 15 | 159 | 2010 | A framework for computational thinking across the curriculum | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 10.1145/1822090.1822126 |
| 583 | 15 | 71 | 2017 | Exploring Bebras Tasks Content and Performance: A Multinational Study | Informatics in Education | 10.15388/infedu.2017.03 |
| 29 | 14 | 537 | 2017 | Development of Computational Thinking Skills through Unplugged Activities in ... | Workshop in Primary and Secondary Computing Education | 10.1145/3137065.3137069 |
| 18 | 13 | 228 | 2015 | Relationships: computational thinking, pedagogy of programming, and Bloom's T... | Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818315 |
| 108 | 13 | 165 | 2018 | Computational thinking in elementary classrooms: measuring teacher understand... | Computer Science Education | 10.1080/08993408.2018.1560550 |
| 426 | 13 | 192 | 2015 | A Pilot Computer Science and Programming Course for Primary School Students | Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818328 |
| 16 | 12 | 133 | 2011 | Computational Thinking and Expository Writing in the Middle School | ACM Transactions on Computing Education | 10.1145/1993069.1993073 |
| 63 | 12 | 132 | 2019 | PRADA: A Practical Model for Integrating Computational Thinking in K-12 Educa... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/3287324.3287431 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``local``)`

![](citation-indicators_files/figure-html/citations-local-plot-1.png)

Papers of the corpus receive 1,309 of the references (7.32%), and 330 of
the 760 papers are cited by at least one other paper. Yadav (2014) and
the fairy performance assessment of 2012 have the highest local scores,
44 each, with global scores of 914 and 437. Local and global scores rank
the papers differently: the lean assessment of 2019 has 17 local and 81
global citations, and the paper on unplugged activities of 2017 has 14
local and 537 global citations.

## Disruption

The disruption index $`D`$ (Funk & Owen-Smith, 2017) compares three
groups of later papers: $`n_i`$ papers that cite the focal paper and
none of the references of the focal paper, $`n_j`$ papers that cite
both, and $`n_k`$ papers that cite only the references:

``` math
D = \frac{n_i - n_j}{n_i + n_j + n_k} .
```

$`D`$ ranges from $`-1`$ (consolidation of earlier work) to $`1`$
(displacement of earlier work). Citing papers are the papers of the
corpus in the five years after publication.

\
`disrupted`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"disruption"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``disrupted``)`

![](citation-indicators_files/figure-html/citations-disruption-plot-1.png)

The five-year window is complete for papers of 2009 to 2021. The median
index of these years is negative, between -0.0964 (2012) and -0.0073
(2016), and 54.55% (2016) to 91.67% (2015) of the scored papers have a
negative index. Citing papers outside the corpus are unobserved.

An index based on one citing paper or one reference is unreliable. The
analysis is repeated with at least 10 citing papers and 10 references.

\
`strict`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"disruption"``, min_citations ``=`` ``10``, min_references ``=`` ``10``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``strict``)`

![](citation-indicators_files/figure-html/citations-disruption-floors-plot-1.png)

Seven papers, published between 2010 and 2019, meet the criteria, and
all have a negative index. The corpus is too small for yearly estimates
of disruption.

## Historiograph

The historiograph (Garfield, 2004) shows the works most cited by the
corpus in order of publication year, with the citations among the works
as lines. Papers of the corpus have a black ring.

\
`history`` ``<-`` `[`citation_historiograph`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)`(``ct``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``history``)`

![](citation-indicators_files/figure-html/citations-historiograph-plot-1.png)

Of the 21 works, 18 are outside the corpus. Wing (2006) is cited by 339
papers, Grover (2013) by 133 and Barr (2011) by 106. The three papers of
the corpus are Yadav (2014) and the fairy performance assessment of
2012, with 44 local citations each, and the blended course of 2015, with
30. The figure contains seven citations among the works; the references
of works outside the corpus are retrieved from OpenAlex with
`fetch = TRUE`. One work without a year, `W7097357612`, is omitted from
the figure.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"distribution"``)``         ``# number of papers at each number of citations`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``percentiled``, table ``=`` ``"papers"``)``          ``# percentile and citation class of each paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``percentiled``, table ``=`` ``"sets"``)``            ``# size and mean citations of each reference set`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``normalised``, table ``=`` ``"years"``)``            ``# mean citations of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``local``, table ``=`` ``"authors"``)``               ``# local citations of each author`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``local``, table ``=`` ``"matching"``)``              ``# references matched by DOI and by title`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``disrupted``, table ``=`` ``"years"``)``             ``# disruption by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``disrupted``, table ``=`` ``"disruption"``)``        ``# disruption index of each paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``history``, table ``=`` ``"historiograph"``)``       ``# works in the historiograph`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``history``, table ``=`` ``"edges"``)``               ``# citations of the works in the historiograph`

## References

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Funk, R. J., & Owen-Smith, J. (2017). A dynamic network measure of
technological change. *Management Science, 63*(3), 791–817.
<https://doi.org/10.1287/mnsc.2015.2366>

Garfield, E. (2004). Historiographic mapping of knowledge domains
literature. *Journal of Information Science, 30*(2), 119–145.
<https://doi.org/10.1177/0165551504042802>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Saqr, M., López-Pernas, S., & Apiola, M. (2023). Capturing the impact
and the chatter around computing education research beyond academia in
social media, patents, and blogs. In M. Apiola, S. López-Pernas, & M.
Saqr (Eds.), *Past, present and future of computing education research:
A global perspective* (pp. 171–191). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_9>

Waltman, L., & Schreiber, M. (2013). On the calculation of
percentile-based bibliometric indicators. *Journal of the American
Society for Information Science and Technology, 64*(2), 372–379.
<https://doi.org/10.1002/asi.22775>

Waltman, L., van Eck, N. J., van Leeuwen, T. N., Visser, M. S., & van
Raan, A. F. J. (2011). Towards a new crown indicator: Some theoretical
considerations. *Journal of Informetrics, 5*(1), 37–47.
<https://doi.org/10.1016/j.joi.2010.08.001>
