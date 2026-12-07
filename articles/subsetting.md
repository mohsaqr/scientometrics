# Subsetting a corpus

A subset is a part of a corpus selected by publication year, by words or
by gender terms.
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
returns the selected papers with all columns, ready for any analysis of
the package. Each call reports the number of papers selected.

Lexical queries are an established method for the delineation of
research fields (Zitt & Bassecoulard, 2006). The methodology is
described in López-Pernas, Saqr and Apiola (2023). Scientometric studies
of research fields cover computing education research (Apiola et al.,
2022) and game concepts in digital learning (Schöbel et al., 2021).

## Data

The corpus is `computational_thinking` (760 papers), described in [The
development of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Selection by year

`span` gives the first and last year, and `drop` excludes single years.

\
`recent`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2018``, ``2025``)``)`\
`#> data_subset: 498 of 760 papers kept (65.5%): of the years asked for`\
`settled`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, drop ``=`` ``2026``)`\
`#> data_subset: 689 of 760 papers kept (90.7%): of the years asked for`

The years 2018 to 2025 contain 498 papers (65.5%). Exclusion of 2026,
the incomplete final year, leaves 689 papers (90.7%).

## Selection by words

`search` selects papers with at least one of the terms in the title,
abstract or keywords. `include` requires every term. `remove` excludes
papers with any of the terms.

\
`blocks`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scratch"``, ``"block-based"``)``)`\
`development`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"teacher*"``, ``"professional development"``)``)`\
`in_service`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"teacher*"``, remove ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"pre-service"``, ``"preservice"``)``)`

Scratch or block-based programming occurs in 106 papers (13.9%).
Teachers and professional development occur together in 127 papers
(16.7%). Teachers occur without pre-service teachers in 256 papers
(33.7%).

### Fields searched

`fields` restricts the search to given fields, or extends the search to
sources, authors, affiliations and countries.

\
`programming_titles`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"programming"``, fields ``=`` ``"title"``)`\
`finland`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"Finland"``, fields ``=`` ``"country"``)`

The word “programming” occurs in 108 titles. Authors in Finland
contributed to 28 papers.

### Search syntax

Terms follow the syntax of a Scopus search. Capitals and accents are
ignored, and terms match whole words.

| Term                     | Matches                                       |
|--------------------------|-----------------------------------------------|
| `"robot"`                | robot, robots                                 |
| `"robot*"`               | all endings: robot, robots, robotics, robotic |
| `"{robot}"`              | the exact word                                |
| `"wom?n"`                | one variable letter: woman, women             |
| `"primary school"`       | the phrase                                    |
| `"assess* W/3 skill*"`   | two terms within three words, in any order    |
| `"primary PRE/1 school"` | two terms within one word, in the given order |

\
`robots`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"robot"``, ``"robot*"``, ``"{robot}"``)``)`

The three forms match 26, 44 and 16 papers.

### Scopus queries

`query` accepts a complete Scopus search string, with field codes such
as `TITLE-ABS-KEY()`, `SRCTITLE()`, `AFFILCOUNTRY()` and `PUBYEAR`.

\
`assessed`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``'TITLE-ABS-KEY(assess* AND (primary OR elementary)) AND NOT TITLE(teacher*)'``)`\
`finland_teachers`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"AFFILCOUNTRY(Finland) AND TITLE-ABS-KEY(teacher*)"``)`

The first query selects 54 papers (7.1%) on assessment in primary or
elementary school. The second selects 7 papers on teachers with an
author in Finland.

## Selection by gender terms

`gender_terms` selects papers about gender from the title, abstract and
keywords. The terms form three lists.

| List | Content | Examples |
|----|----|----|
| `"subject"` | Gender as the subject of a paper | `gender*`, `woman`, `girl`, `sexism` |
| `"variable"` | Sex as a characteristic of a sample | `female`, `male` |
| `"equality"` | Equality terms, counted only together with a subject term | `equity`, `bias*`, `diversity` |

\
`about_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, gender_terms ``=`` ``"subject"``)`\
`gender_or_sex`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, gender_terms ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"subject"``, ``"variable"``)``)`

Subject terms occur in 72 papers (9.5%), and subject or variable terms
in 86 (11.3%). Four added columns record the matched terms and fields of
each paper.

The lists are compiled from published search queries, documented in
[`?gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md).
Precision and sensitivity, the criteria for such queries (Lorenzetti &
Lin, 2017), have not been measured on a labelled sample, so the selected
papers require manual review.
[`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
adds or removes terms.

\
`wider_terms`` ``<-`` `[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``group ``=`` ``"subject"``, include ``=`` ``"female student*"``)`\
`about_gender_wider`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, gender_terms ``=`` ``wider_terms``)`

The added term selects 4 further papers, 76 in total. The gender of
authors is described in
[Gender](https://pak.dynasite.org/scientometrics/articles/gender.md).

## Combined conditions

A paper is selected when all conditions are met.

\
`teachers_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``2025``)``, search ``=`` ``"teacher*"``,`\
`                               gender_terms ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"subject"``, ``"variable"``)``)`

Among the papers of 2020 to 2025, 156 mention teachers, and 13 of these
contain a gender term.

## Analysis of a subset

All analyses accept a subset. The example gives the most frequent
keywords of the 72 papers about gender.

\
`gender_keywords`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``about_gender``, analysis ``=`` ``"descriptives"``, n ``=`` ``10``, remove ``=`` ``"computational thinking"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_keywords``)`

![](subsetting_files/figure-html/analysis-1.png)

The keyword “gender differences” occurs in 26 of the 72 papers (36.1%).
Programming education and computer science education occur in 12 papers
each.

## Limits

A word in an abstract can be incidental to the subject of a paper;
`fields = "title"` gives a stricter selection. Papers without an
abstract are searched by title and keywords only. The keywords of this
corpus are assigned by OpenAlex.

## References

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Lorenzetti, D. L., & Lin, Y. (2017). Locating sex- and gender-specific
data in health promotion research: Evaluating the sensitivity and
precision of published filters. *Journal of the Medical Library
Association, 105*(3), 216–225. <https://doi.org/10.5195/jmla.2017.236>

Schöbel, S., Saqr, M., & Janson, A. (2021). Two decades of game concepts
in digital learning environments: A bibliometric study and research
agenda. *Computers & Education, 173*, 104296.
<https://doi.org/10.1016/j.compedu.2021.104296>

Zitt, M., & Bassecoulard, E. (2006). Delineating complex scientific
fields by an hybrid lexical-citation method: An application to
nanosciences. *Information Processing & Management, 42*(6), 1513–1531.
<https://doi.org/10.1016/j.ipm.2006.03.016>
