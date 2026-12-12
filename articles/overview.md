# An overview of a corpus

[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
describes a corpus in one call: size, growth, authorship, citations,
references, and the leading papers, sources, authors, institutions,
countries and keywords.

Bibliometrics is the application of mathematical and statistical methods
to publications (Pritchard, 1969). The description of output and
citations is termed performance analysis (Donthu et al., 2021). The
methodology is described in López-Pernas, Saqr and Apiola (2023).
Scientometric studies of research fields cover computing education
research (Apiola et al., 2022) and game concepts in digital learning
(Schöbel et al., 2021).

## Data

The corpus is `computational_thinking` (760 papers), described in [The
development of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Description of the corpus

\
`overview`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, seed ``=`` ``1``)`\
`description`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, table ``=`` ``"describe"``)`\
`description`

| section | measure | value | percent |
|:---|:---|---:|---:|
| Corpus | Papers | 760 |  |
| Corpus | First year | 2007 |  |
| Corpus | Last year | 2026 |  |
| Corpus | Years with papers | 19 |  |
| Corpus | Median year | 2021 |  |
| Corpus | Peak year | 2021 |  |
| Corpus | Papers in the peak year | 72 | 9.47 |
| Corpus | Sources | 11 |  |
| Corpus | Type: Conference-paper | 559 | 73.55 |
| Corpus | Type: Article | 191 | 25.13 |
| Corpus | Type: Review | 10 | 1.32 |
| Growth | Papers per year, median | 33 |  |
| Growth | Papers per year, mean | 38 |  |
| Growth | Growth per year, % (95% CI 8.3 to 15.9) | 12.05 |  |
| Growth | Doubling time, years (95% CI 4.7 to 8.7) | 6.09 |  |
| Authors | Authors | 1,756 |  |
| Authors | Authors per paper, mean | 3.56 |  |
| Authors | Authors per paper, median | 3 |  |
| Authors | Largest team | 17 |  |
| Authors | Single-authored papers | 123 | 16.18 |
| Authors | Authors with one paper | 1,361 | 77.51 |
| Collaboration | Countries (of all authors) | 56 |  |
| Collaboration | Papers with a country | 751 | 98.82 |
| Collaboration | Papers with authors in several countries | 76 | 10.12 |
| Collaboration | Institutions | 516 |  |
| Content | Author keywords | 2,286 |  |
| Content | Author keywords per paper that has them, mean | 8.03 |  |
| Content | Papers without author keywords | 0 | 0 |
| Citations | Citations | 22,091 |  |
| Citations | Citations per paper, mean | 29.07 |  |
| Citations | Citations per paper, median | 9 |  |
| Citations | Citations per paper per year since publication, mean | 3.61 |  |
| Citations | Uncited papers | 108 | 14.21 |
| Citations | h-index of the corpus | 72 |  |
| Citations | Citations of the most cited 10% of papers | 13,112 | 59.35 |
| References | Cited references, distinct as written | 10,090 |  |
| References | Papers without references | 15 | 1.97 |
| Completeness | Papers with authors | 760 | 100 |
| Completeness | Papers with a year | 760 | 100 |
| Completeness | Papers with a source | 760 | 100 |
| Completeness | Papers with a title | 760 | 100 |
| Completeness | Papers with an abstract | 753 | 99.08 |
| Completeness | Papers with author keywords | 760 | 100 |
| Completeness | Papers with addresses | 759 | 99.87 |
| Completeness | Papers with a DOI | 757 | 99.61 |
| Completeness | Papers with references | 745 | 98.03 |
| Completeness | Papers with a citation count | 760 | 100 |

The corpus contains 760 papers from 11 sources, published from 2007 to
2026 by 1,756 authors. Output grows by 12.05% per year (95% CI 8.3 to
15.9). Papers have a mean of 3.56 authors. Of the 751 papers with a
known country, 10.1% have authors in several countries. The median
number of citations is 9 and the mean 29.07. The most cited 10% of the
papers account for 59.4% of the citations.

## Figures

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, n ``=`` ``10``)`

![](overview_files/figure-html/figures-1.png)![](overview_files/figure-html/figures-2.png)![](overview_files/figure-html/figures-3.png)

The figures show the annual number of papers, the most cited papers, and
the leading entries of each field. Each panel has a separate scale.

## Large corpora

Cited references require the most computing time. `references = FALSE`
omits the references, and `cores` distributes the analyses over several
processes.

\
`overview`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, references ``=`` ``FALSE``, cores ``=`` ``4``, seed ``=`` ``1``)`

## Further tables and figures

\
`overview``                                  ``# summary with the leading entries`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, table ``=`` ``"cited"``)``    ``# most cited papers`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``overview``, ``"authors"``)``              ``# all tables of the authors`\
[`print`](https://rdrr.io/r/base/print.html)`(``overview``, detailed ``=`` ``TRUE``)``          ``# all tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, combined ``=`` ``FALSE``)``          ``# one figure per field`\
[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, every ``=`` ``5``)``          ``# periods of five years`

## References

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Donthu, N., Kumar, S., Mukherjee, D., Pandey, N., & Lim, W. M. (2021).
How to conduct a bibliometric analysis: An overview and guidelines.
*Journal of Business Research, 133*, 285–296.
<https://doi.org/10.1016/j.jbusres.2021.04.070>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Pritchard, A. (1969). Statistical bibliography or bibliometrics?
*Journal of Documentation, 25*(4), 348–349.

Schöbel, S., Saqr, M., & Janson, A. (2021). Two decades of game concepts
in digital learning environments: A bibliometric study and research
agenda. *Computers & Education, 173*, 104296.
<https://doi.org/10.1016/j.compedu.2021.104296>
