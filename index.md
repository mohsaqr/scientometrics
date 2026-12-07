# scientometrics

**Bibliometric analysis for science of science**

`scientometrics` is an R package for the study of research fields from
bibliographic records. Besides traditional bibliometric analysis, it
offers modern science of science analyses: the development of research
fields, research trends, the mobility of researchers, gender dynamics,
and comparative trends between groups, countries and regions.

Records are imported from Scopus, Web of Science, OpenAlex, Dimensions,
Lens, PubMed, Cochrane and Crossref.

| Question | Analysis | Functions |
|----|----|----|
| Development of a field | Growth, life cycle, 21 indicators of collaboration, renewal, themes and openness | [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md), [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md) |
| Research trends | Rising and declining topics, theme evolution, vocabulary turnover, citation bursts | [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md), [`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md), [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md), [`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md) |
| Mobility | Migrants and travellers between countries and between institutions | [`author_mobility()`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md) |
| Gender dynamics | Authorship, byline positions, retention, citations and homophily by gender | [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md), [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md), [`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md) |
| Comparative trends | Any subject by gender, Global South and North, country, journal or period | `compare =` |
| Research community | Newcomers, turnover, survival, team size and impact | [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md), [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md), [`team_impact()`](https://pak.dynasite.org/scientometrics/reference/team_impact.md) |
| Knowledge base and impact | Cited works, disruption, novelty, normalised citations, h-index | [`references()`](https://pak.dynasite.org/scientometrics/reference/references.md), [`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md), [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md) |
| Networks | Co-authorship, co-citation, coupling, keyword co-occurrence | [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md), [`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md), [`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md) |

## Installation

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"scientometrics"``)`

The development version is on GitHub:

\
`# install.packages("remotes")`\
`remotes``::`[`install_github`](https://remotes.r-lib.org/reference/install_github.html)`(``"mohsaqr/scientometrics"``)`

R 4.4 or later is required. Networks use the optional packages `bibnets`
and `cograph`. The inference of gender from first names uses `gender`
and `genderdata`:

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"gender"``)`\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"genderdata"``, repos ``=`` ``"https://mohsaqr.r-universe.dev"``)`

## Import and cleaning

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`\
\
`scopus`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.csv"``)`\
`wos`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.txt"``)`\
`papers`` ``<-`` `[`data_merge`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)`(``scopus``, ``wos``)`\
`papers`` ``<-`` `[`data_clean`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)`(``papers``)`

[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
removes duplicates and unifies the names of authors, keywords,
institutions and countries.

The examples below use two corpora included in the package:
`computational_thinking` (760 papers) and `gendernordics` (3,410 papers
on gender equality).

## Development of a field

\
`development`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``computational_thinking``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``development``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"collaboration"``, ``"openness"``)``, rolling ``=`` ``3``)`

![Collaboration and openness by
year](reference/figures/README-field.png)

Collaboration and openness by year

Papers with authors in several countries increase from 0% in 2010 to
20.0% in 2026, by 1.14 percentage points per year (95% CI 0.62 to 1.47).
Open-access papers increase from 0% to 90.1%.

## Research trends

\
`topics`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``computational_thinking``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``, n ``=`` ``12``,`\
`                   remove ``=`` ``"computational thinking"``)`\
[`plot_bands`](https://pak.dynasite.org/scientometrics/reference/plot_bands.md)`(``topics``)`

![Papers of twelve keywords over
time](reference/figures/README-trends.png)

Papers of twelve keywords over time

Each line is a paper and each diamond the mean year. Elementary school
students and block-based programming are rising topics (blue); junior
high school students is a declining topic (orange).

## Mobility

\
`moved`` ``<-`` `[`author_mobility`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)`(``computational_thinking``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``, type ``=`` ``"map"``)`

![Moves of authors between
countries](reference/figures/README-mobility.png)

Moves of authors between countries

Of 371 authors with at least two papers, 9 are migrants, who left the
country of origin, and 9 are travellers, who kept a country of origin
and published from others. `level = "institution"` follows moves between
institutions.

## Gender dynamics

\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``gendernordics``)`\
`positions`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``gendered``, analysis ``=`` ``"positions"``, gender ``=`` ``"compared"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``positions``, type ``=`` ``"gender"``)`

![Byline positions of women and
men](reference/figures/README-gender.png)

Byline positions of women and men

Women hold 71.4% of the authorships with an assigned gender, 75.6% of
first and 73.1% of last positions. Sole authorship accounts for 14.4% of
the authorships of women and 8.9% of those of men.

## Comparative trends

`compare` runs an analysis for each group of papers.

\
`regions`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``computational_thinking``, analysis ``=`` ``"trends"``, compare ``=`` ``"north_south"``,`\
`                    remove ``=`` ``"computational thinking"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``regions``)`\
\
[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``gendered``, compare ``=`` ``"gender"``)``                        ``# gender of the first author`\
[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``computational_thinking``, compare ``=`` ``"north_south"``)``   ``# Global South and Global North`\
[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``computational_thinking``, compare ``=`` ``"country"``)``        ``# countries`

Programming education is a keyword of 33.8% of the papers of the Global
South and 14.7% of the papers of the Global North.

## Results

| Call | Content |
|----|----|
| `keywords(papers)` | Main analyses of a subject |
| `keyword_trends(papers)` | One analysis |
| `get_results(trends, table = "tests")` | A table of a result, as a data frame |
| `plot(trends)`, `plot_bands(trends)` | Figures of a result |
| [`plot_save()`](https://pak.dynasite.org/scientometrics/reference/plot_save.md) | Figure sized for print |

## Documentation

The
[tutorial](https://pak.dynasite.org/scientometrics/articles/index.html)
has a chapter for each subject, including [the development of a
field](https://pak.dynasite.org/scientometrics/articles/field-development.html),
[keywords](https://pak.dynasite.org/scientometrics/articles/keywords.html),
[mobility](https://pak.dynasite.org/scientometrics/articles/mobility.html),
[gender](https://pak.dynasite.org/scientometrics/articles/gender.html),
[comparison of
groups](https://pak.dynasite.org/scientometrics/articles/comparison.html)
and
[networks](https://pak.dynasite.org/scientometrics/articles/networks.html).
Each help page describes the method.

## Related publications

| Work | Content |
|----|----|
| López-Pernas, Saqr & Apiola (2023), [Scientometrics: A concise introduction and a detailed methodology for mapping the scientific field of computing education research](https://doi.org/10.1007/978-3-031-25336-2_5) | Methodology |
| Saqr, Ng, Oyelere & Tedre (2021), [People, ideas, milestones: A scientometric study of computational thinking](https://doi.org/10.1145/3445984) | Field study of computational thinking |
| Apiola, Saqr, López-Pernas & Tedre (2022), [Computing education research compiled](https://doi.org/10.1109/ACCESS.2022.3157609) | Field study of computing education |
| Schöbel, Saqr & Janson (2021), [Two decades of game concepts in digital learning environments](https://doi.org/10.1016/j.compedu.2021.104296) | Field study of game concepts |
| Apiola, López-Pernas & Saqr (Eds.) (2023), [Past, present and future of computing education research](https://doi.org/10.1007/978-3-031-25336-2) | Book on the same field |
| López-Pernas, Apiola, Saqr, Pears & Tedre (2023), [A scientometric perspective on the evolution of the SIGCSE technical symposium](https://doi.org/10.1007/978-3-031-25336-2_10) | Study of one venue, 1970 to 2021 |
| Saqr, Poquet & López-Pernas (2022), [Networks in education: A travelogue through five decades](https://doi.org/10.1109/ACCESS.2022.3159674) | Field study of network research |
| Bobrowicz, López-Pernas, Teuber, Saqr & Greiff (2024), [Prospects in the field of learning and individual differences](https://doi.org/10.1016/j.lindif.2023.102399) | Field study of individual differences |
| Saqr, López-Pernas, Conde-González & Hernández-García (2024), [Social network analysis: A primer, a guide and a tutorial in R](https://doi.org/10.1007/978-3-031-54464-4_15) | Network methods |
| Hernández-García, Cuenca-Enrique, Traxler, López-Pernas, Conde-González & Saqr (2024), [Community detection in learning networks using R](https://doi.org/10.1007/978-3-031-54464-4_16) | Network methods: communities |
| Saqr (2024), [Temporal network analysis: Introduction, methods and analysis with R](https://doi.org/10.1007/978-3-031-54464-4_17) | Network methods: networks over time |
| Saqr & López-Pernas (2022), [The curious case of centrality measures](https://doi.org/10.18608/jla.2022.7415) | Network methods: centrality compared |

## Authors

Sonsoles López-Pernas (maintainer) and Mohammed Saqr, University of
Eastern Finland.

## Citation

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: a
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In *Past, Present and
Future of Computing Education Research*. Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

## License

MIT, Sonsoles López-Pernas and Mohammed Saqr.
