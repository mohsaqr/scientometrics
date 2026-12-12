# Bibliometric analysis with scientometrics

The package describes a research field from its publications: growth,
topics, authors, places, cited works and differences between groups. The
methodology is described in López-Pernas, Saqr and Apiola (2023). The
examples use `computational_thinking`, a corpus of 760 papers from
OpenAlex included in the package.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`\
`ct`` ``<-`` ``computational_thinking`

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
reads the exports of Scopus, Web of Science, OpenAlex and other
databases, and
[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
unifies names and removes duplicates. Chapter: [Reading and preparing
data](https://pak.dynasite.org/scientometrics/articles/reading-data.html).

## Development of the field

[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
tests the trend of annual indicators of output, collaboration and
openness.

\
`development`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``development``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"collaboration"``, ``"openness"``)``, rolling ``=`` ``3``, ticks ``=`` ``5``)`

![Six indicators of collaboration and openness by
year](scientometrics_files/figure-html/field-1.png)

International co-authorship increases from 2014. Open access increases
rapidly from 2016 to 2019. Chapter: [The development of a
field](https://pak.dynasite.org/scientometrics/articles/field-development.html).

## Topics

[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
follows the share of each keyword over time.

\
`topics`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``6``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``,`\
`                   remove ``=`` ``"computational thinking"``)`\
[`plot_highlight`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)`(``topics``, measure ``=`` ``"percent"``)`

![Share of the papers of each year for six
keywords](scientometrics_files/figure-html/topics-1.png)

[`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md)
groups keywords into themes and links the themes of successive periods.

\
`evolved`` ``<-`` `[`themes`](https://pak.dynasite.org/scientometrics/reference/themes.md)`(``ct``, analysis ``=`` ``"evolution"``, years ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2020``)``, min_flow ``=`` ``0.2``,`\
`                  remove ``=`` ``"computational thinking"``, seed ``=`` ``1234``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``evolved``)`

![Themes of three periods and the links between
them](scientometrics_files/figure-html/themes-1.png)

Teacher professional development and programming education are present
in all three periods. Chapters:
[Keywords](https://pak.dynasite.org/scientometrics/articles/keywords.html),
[Conceptual
structure](https://pak.dynasite.org/scientometrics/articles/conceptual-structure.html).

## Authors

[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md)
describes the output and impact of each author.

\
`productive`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"production"``, n ``=`` ``12``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``productive``)`

![Papers and citations per year of the most productive
authors](scientometrics_files/figure-html/authors-1.png)

Alexander Repenning has the most papers (20, from 2010 to 2026).
Chapters:
[Authors](https://pak.dynasite.org/scientometrics/articles/authors.html),
[Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.html),
[Mobility](https://pak.dynasite.org/scientometrics/articles/mobility.html),
[Gender](https://pak.dynasite.org/scientometrics/articles/gender.html).

## Countries

[`plot_map()`](https://pak.dynasite.org/scientometrics/reference/plot_map.md)
draws the papers of each country and the links between countries.

\
[`plot_map`](https://pak.dynasite.org/scientometrics/reference/plot_map.md)`(``ct``, links ``=`` ``TRUE``, n ``=`` ``15``)`

![World map of papers and international
collaboration](scientometrics_files/figure-html/countries-1.png)

The corresponding author of 390 of the 760 papers is in the United
States. The strongest link joins the United States and New Zealand.
Chapters:
[Countries](https://pak.dynasite.org/scientometrics/articles/countries.html),
[Institutions](https://pak.dynasite.org/scientometrics/articles/institutions.html),
[Sources](https://pak.dynasite.org/scientometrics/articles/sources.html).

## Cited works

[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md)
detects bursts, the periods in which a work is cited more often than
expected.

\
`bursts`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"bursts"``, n ``=`` ``12``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``bursts``)`

![Citation bursts of twelve cited
works](scientometrics_files/figure-html/references-1.png)

Citations move from Wing (2006) and Guzdial (2008) to Shute (2017) and
Tang (2020). Chapters: [Cited
references](https://pak.dynasite.org/scientometrics/articles/cited-references.html),
[Citations](https://pak.dynasite.org/scientometrics/articles/citation-indicators.html).

## Networks

[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
builds networks of authors, keywords, countries, institutions, sources
and cited works.

\
`linked`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"keywords"``, n ``=`` ``14``, prune ``=`` ``3``, remove ``=`` ``"computational thinking"``)`\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``linked``, seed ``=`` ``6``, node_fill ``=`` ``"#56B4E9"``, edge_color ``=`` ``"grey70"``, label_size ``=`` ``0.8``)`

![Network of fourteen
keywords](scientometrics_files/figure-html/networks-1.png)

Abstraction and decomposition form the strongest link (25 papers).
Chapter: [Bibliometric
networks](https://pak.dynasite.org/scientometrics/articles/networks.html).

## Comparison of groups

`compare` repeats an analysis for each group: gender, Global South and
North, countries or periods.

\
`regions`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, compare ``=`` ``"north_south"``,`\
`                    groups ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Global South"``, ``"Global North"``)``, n ``=`` ``8``,`\
`                    remove ``=`` ``"computational thinking"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``regions``, measure ``=`` ``"percent"``)`

![Most frequent keywords of each
region](scientometrics_files/figure-html/compare-1.png)![Most frequent
keywords of each region](scientometrics_files/figure-html/compare-2.png)

Programming education occurs in 33.8% of the papers from the Global
South and in 14.7% of those from the Global North. Chapter: [Comparison
of
groups](https://pak.dynasite.org/scientometrics/articles/comparison.html).

## All subjects

| Subject | Functions | Chapter |
|:---|:---|:---|
| Import | [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md), [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md), [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md) | [Reading and preparing data](https://pak.dynasite.org/scientometrics/articles/reading-data.html), [Subsetting](https://pak.dynasite.org/scientometrics/articles/subsetting.html) |
| Cleaning | [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md), [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md), [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md), [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md), [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md) | [Reading and preparing data](https://pak.dynasite.org/scientometrics/articles/reading-data.html#clean) |
| Overview | [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md) | [Overview of a corpus](https://pak.dynasite.org/scientometrics/articles/overview.html) |
| Field | [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md), [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md), [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md), [`field_lifecycle()`](https://pak.dynasite.org/scientometrics/reference/field_lifecycle.md) | [Development over time](https://pak.dynasite.org/scientometrics/articles/field-development.html) |
| Authors | [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md), [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md), [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md), [`team_impact()`](https://pak.dynasite.org/scientometrics/reference/team_impact.md) | [Authors](https://pak.dynasite.org/scientometrics/articles/authors.html), [Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.html) |
| Mobility | [`author_mobility()`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md) | [Mobility of authors](https://pak.dynasite.org/scientometrics/articles/mobility.html) |
| Gender | [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md), [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md), [`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md) | [Gender](https://pak.dynasite.org/scientometrics/articles/gender.html) |
| Topics | [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md), [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md), [`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md) | [Keywords](https://pak.dynasite.org/scientometrics/articles/keywords.html), [Conceptual structure](https://pak.dynasite.org/scientometrics/articles/conceptual-structure.html) |
| Sources, places | [`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md), [`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md), [`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md) | [Sources](https://pak.dynasite.org/scientometrics/articles/sources.html), [Countries](https://pak.dynasite.org/scientometrics/articles/countries.html), [Institutions](https://pak.dynasite.org/scientometrics/articles/institutions.html) |
| Citations | [`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md), [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md), [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md) | [Citations](https://pak.dynasite.org/scientometrics/articles/citation-indicators.html) |
| Cited works | [`references()`](https://pak.dynasite.org/scientometrics/reference/references.md), [`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md), [`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md) | [Cited references](https://pak.dynasite.org/scientometrics/articles/cited-references.html) |
| Networks | [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md), [`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md), [`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md) | [Bibliometric networks](https://pak.dynasite.org/scientometrics/articles/networks.html) |
| Comparison | `compare =` in the functions of a subject: gender, Global South and North, country | [Comparison of groups](https://pak.dynasite.org/scientometrics/articles/comparison.html) |
| Results | [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md), [`plot()`](https://rdrr.io/r/graphics/plot.default.html), [`plot_save()`](https://pak.dynasite.org/scientometrics/reference/plot_save.md) | All chapters |

## Reference

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>
