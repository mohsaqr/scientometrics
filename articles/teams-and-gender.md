# How a field authors its papers

Authorship is the way a field writes its papers: how large its community
of authors is, how many authors share a paper, who enters, who stays and
who leaves, how unequally the papers are spread over the authors, and
how the names are ordered on the byline. It is a question about the
papers and the community, not about any one author; the authors one by
one are the subject of the chapter on authors.

Each analysis rests on a measure from the literature. The share of
papers with more than one author is the degree of collaboration
(Subramanyam, 1983), and the collaborative coefficient weighs each paper
by its number of authors (Ajiferuke, Burell & Tague, 1988). Price and
Gursey (1975) sorted the authors of each year into newcomers,
transients, terminators and continuants; the newcomers on a team and the
freshness of its links follow Guimerà et al. (2005) and Zeng et
al. (2021); how long authors keep publishing is followed by cohort, as
Milojević, Radicchi and Walsh (2018) and Kwiek and Szymula (2024) did
for science as a whole. Lotka (1926) found that the number of authors
with $`x`$ papers falls as $`1/x^2`$, and alphabetical bylines are
compared with the share chance would give (Waltman, 2012). Teams came to
dominate the production of knowledge in nearly every field (Wuchty,
Jones & Uzzi, 2007), which is why the change of these measures over the
years is tested.

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, as applied to
computing education research (Apiola et al., 2022; Apiola et al., 2023)
and to other fields (Saqr et al., 2022; Bobrowicz et al., 2024). Its
data follow the scientometric study of computational thinking by Saqr,
Ng, Oyelere and Tedre (2021), whose question of who writes the field is
the question of this chapter.

Everything in this chapter is one subject, authorship, and is run in one
way:
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
with the data runs the core analyses of authorship, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``)``                                      ``# the core analyses of authorship, together`\
`collaboration`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"collaboration"``)``  ``# one analysis of authorship`\
`collaboration``                                                ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``collaboration``)``                                          ``# its figure`

The arguments of
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default: `"trends"`, `"collaboration"`, `"turnover"`), `"all"`, or one or more of these and `"lotka"`, `"survival"`, `"joiners"`, `"order"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n`, `span` and `remove`, which go to each analysis that has them | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last year read, as `c(2009, 2026)` | every year |
|  | `sep` | The separator of the authors | `";"` |
|  | `n` | How many rows of a table are shown; in `"trends"`, the most productive authors described one by one | 20 |
| `"trends"` | `period` | The years up to each year whose papers make its productivity and its co-authorship network | 5 |
|  | `window` | The years before and after a year that make an author known before or active later | 3 |
|  | `share` | The proportion of the most productive authors whose share of authorships is followed | 0.1 |
|  | `buffer` | The last years in which a paper makes an author still publishing | 3 |
|  | `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
|  | `adjust` | An adjustment of the p-values for the number of indicators, if wanted | `"none"` |
|  | `min_papers` | The papers a year needs to be among the years tested | 1 |
|  | `detailed` | Add the detailed indicators (freshness, byline, network, gender) | `FALSE` |
| `"collaboration"` | `year` | The column of the year; `NULL` gives the whole corpus alone | `"PY"` |
| `"turnover"` | `window` | The years before and after that count as earlier and later | every year |
|  | `gender` | `"female"`, `"male"` or `"compared"`, with a `gender` column | none |
| `"lotka"` | `conf_level` | The level of the interval of the fitted exponent | 0.95 |
|  | `boot` | The sets of authors drawn from the law for the p-values of the tests of fit | 1000 |
|  | `seed` | The seed of those draws | 1 |
| `"survival"` | `buffer` | The last years in which a last paper is not taken as an exit | 3 |
|  | `burn_in` | The first years whose cohorts are left out | 0 |
|  | `transients` | Follow the authors with one paper too | `TRUE` |
|  | `conf_level` | The level of the limits | 0.95 |
|  | `gender` | `"female"`, `"male"` or `"compared"` | none |
| `"joiners"` | `burn_in` | The first years that serve as history only | 1 |
|  | `repeat_links` | Add the share of pairs of authors who wrote together before | `FALSE` |
|  | `gender` | `"female"`, `"male"` or `"compared"` | none |
| `"order"` | `intentional` | Add the estimate of the share ordered alphabetically on purpose | `FALSE` |

## Data and corpus

The data are `computational_thinking`, the bibliography that ships with
the package: 760 papers with “computational thinking” in their title or
abstract, published from 2007 to 2026 in the venues dedicated to
computing education research. It follows the study of Saqr et al. (2021)
and was taken from OpenAlex (Priem et al., 2022) on 3 December 2026. The
analyses use the authors in the order of the byline, the year, the
venue, the citation count and the country of each author.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

An author is a name as OpenAlex writes it, and names were not
disambiguated: two spellings of one person are two authors, which adds
to the newcomers, the transients and the authors with one paper. An
author new to these venues is not new to science, and one who leaves
them may publish elsewhere. The first year, 2007, has three papers, and
2008 has none.

## Trends

The community is described year by year by twelve indicators: its size,
its productivity, the concentration of its papers, the flows of its
authors, its teams and its geography. Each yearly series is tested for a
trend by the Mann-Kendall test with Sen’s slope as the change a year
(Mann, 1945; Sen, 1968). Since years that follow each other are seldom
independent, the test is repeated with the correction of Hamed and Rao
(1998), which needs every year between the first and the last. The years
read are therefore 2009 to 2026, and the three papers of 2007 are left
out: an author is first-time among the papers from 2009 on.

\
`trends`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`trends`

**Author status, 2009 to 2026: 12 indicators over 18 years; 4 rising, 2
falling, 6 with no trend shown**

Mann-Kendall test of each yearly series, p not adjusted for the number
of tests; a trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2009 | 2026 | change a year (95% interval) | p | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Size | Authors | 26 | 240 | +13.2 (8.33 to 17.8) | \< 0.001 | rising |
| Size | First-time authors, percent of the year's authors | 48 of 51 (94.1%), in 2010 | 168 of 240 (70.0%) | -1.26 (-2.14 to -0.276) | 0.013 | falling |
| Productivity | Papers per author | 0.31 | 0.30 | -0.00334 (-0.00635 to 0.000295) | 0.063 | no trend shown |
| Concentration | Authors with one paper in 5 years, percent | 155 of 184 (84.2%), in 2013 | 714 of 860 (83.0%) | -0.33 (-0.647 to 0.0718) | 0.101 | no trend shown |
| Concentration | Lotka exponent of the papers per author in 5 years | 3.06, in 2013 | 3.01 | -0.0198 (-0.0366 to -0.000559) | 0.036 | falling |
| Flows | Continuants (papers before and later), percent of the year's authors | 4 of 30 (13.3%), in 2012 | 35 of 215 (16.3%), in 2023 | +0.802 (-0.0771 to 1.77) | 0.086 | no trend shown |
| Teams | Authors per paper | 3.75 | 3.49 | +0.0249 (-0.0179 to 0.0732) | 0.201 | no trend shown |
| Teams | Multi-authored papers, percent | 6 of 8 (75.0%) | 59 of 71 (83.1%) | +0.565 (-0.21 to 1.31) | 0.129 | no trend shown |
| Teams | Collaborative coefficient | 0.55 | 0.58 | +0.00526 (-0.00116 to 0.0119) | 0.131 | no trend shown |
| Geography | Papers with authors in several countries, percent | 1 of 8 (12.5%) | 14 of 70 (20.0%) | +0.847 (0.419 to 1.33) | 0.003 | rising |
| Geography | Countries per paper | 1.12 | 1.23 | +0.0112 (0.00609 to 0.0157) | \< 0.001 | rising |
| Geography | Countries with an author | 2 | 29 | +1.6 (1.33 to 2) | \< 0.001 | rising |

Of the 12 indicators, 4 rise, 2 fall and 6 show no trend. The community
grew from 26 authors in 2009 to 240 in 2026, by 13.2 authors a year (95%
interval 8.33 to 17.8), and drew them from more countries: from 2 to 29,
and the papers with authors in several countries rose from 12.5% to
20.0% (0.847 points a year, p = 0.003). The share of first-time authors
fell from 94.1% in 2010, the first year that has a year before it, to
70.0%, by 1.26 points a year (p = 0.013). The teams show no trend: 3.75
authors per paper in 2009 and 3.49 in 2026 (p = 0.201), and the share of
multi-authored papers from 75.0% to 83.1% (p = 0.129). Productivity
stays low, near 0.3 papers per author a year (p = 0.063). Over five-year
periods, the first of which ends in 2013, the share of authors with one
paper shows no trend (84.2% in 2013, 83.0% in 2026, p = 0.101), and the
exponent of Lotka’s law of the period falls from 3.06 to 3.01 (p =
0.036): a slow move towards a longer tail of more productive authors.

Each indicator has a figure of its own, asked for by its name in
`measure`:

| Section | Indicator | Its figure |
|----|----|----|
| Size | Authors | `plot(trends, measure = "authors")` |
| Size | First-time authors, percent of the year’s authors | `plot(trends, measure = "first_time_authors")` |
| Productivity | Papers per author | `plot(trends, measure = "papers_per_author")` |
| Concentration | Authors with one paper in 5 years, percent | `plot(trends, measure = "one_paper_authors")` |
| Concentration | Lotka exponent of the papers per author in 5 years | `plot(trends, measure = "lotka_exponent")` |
| Flows | Continuants (papers before and later), percent of the year’s authors | `plot(trends, measure = "continuants")` |
| Teams | Authors per paper | `plot(trends, measure = "authors_per_paper")` |
| Teams | Multi-authored papers, percent | `plot(trends, measure = "multi_authored")` |
| Teams | Collaborative coefficient | `plot(trends, measure = "collaborative_coefficient")` |
| Geography | Papers with authors in several countries, percent | `plot(trends, measure = "international_collaboration")` |
| Geography | Countries per paper | `plot(trends, measure = "countries_per_paper")` |
| Geography | Countries with an author | `plot(trends, measure = "countries")` |

One of them, the authors per paper:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"authors_per_paper"``)`

![](teams-and-gender_files/figure-html/authorship-trends-one-1.png)

The figure of the trends draws every indicator with its interval and
Sen’s line:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)`

![](teams-and-gender_files/figure-html/authorship-trends-plot-1.png)

## Collaboration

Collaboration is measured on the whole corpus and on each year: the
papers with one author and with several, the authors per paper, the
degree of collaboration (Subramanyam, 1983), the collaboration index,
the collaborative coefficient (Ajiferuke, Burell & Tague, 1988) and its
modified form (Savanur & Srikanth, 2010).

\
`collaboration`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"collaboration"``)`\
`collaboration`

**Collaboration: 83.8% of 760 papers multi-authored, 3.56 authors per
paper**

| period | papers | single_authored | multi_authored | authors | authors_per_paper | degree_of_collaboration | collaboration_index | collaboration_coefficient | modified_coefficient |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 760 | 123 | 637 | 1,756 | 3.56 | 0.838 | 2.58 | 0.584 | 0.584 |
| 2007 | 3 | 1 | 2 | 4 | 2 | 0.667 | 1.50 | 0.389 | 0.519 |
| 2009 | 8 | 2 | 6 | 26 | 3.75 | 0.75 | 4 | 0.551 | 0.573 |
| 2010 | 17 | 4 | 13 | 51 | 3.24 | 0.765 | 3.62 | 0.551 | 0.562 |
| 2011 | 11 | 1 | 10 | 43 | 4.18 | 0.909 | 4.20 | 0.66 | 0.675 |
| 2012 | 11 | 5 | 6 | 30 | 2.73 | 0.545 | 4.17 | 0.401 | 0.414 |
| 2013 | 26 | 3 | 23 | 69 | 3.04 | 0.885 | 2.87 | 0.578 | 0.587 |
| 2014 | 25 | 3 | 22 | 74 | 3.36 | 0.88 | 3.23 | 0.609 | 0.617 |
| 2015 | 26 | 7 | 19 | 68 | 2.92 | 0.731 | 3.21 | 0.481 | 0.489 |
| 2016 | 24 | 5 | 19 | 63 | 2.75 | 0.792 | 3.05 | 0.517 | 0.525 |
| 2017 | 40 | 10 | 30 | 107 | 3.10 | 0.75 | 3.23 | 0.526 | 0.531 |
| 2018 | 45 | 9 | 36 | 145 | 3.40 | 0.8 | 3.78 | 0.542 | 0.546 |
| 2019 | 71 | 9 | 62 | 218 | 3.76 | 0.873 | 3.37 | 0.605 | 0.608 |
| 2020 | 70 | 13 | 57 | 219 | 3.60 | 0.814 | 3.61 | 0.571 | 0.573 |
| 2021 | 72 | 7 | 65 | 269 | 4.21 | 0.903 | 4.03 | 0.65 | 0.653 |
| 2022 | 61 | 7 | 54 | 227 | 4.03 | 0.885 | 4.07 | 0.635 | 0.638 |
| 2023 | 66 | 10 | 56 | 215 | 3.50 | 0.848 | 3.66 | 0.585 | 0.588 |
| 2024 | 66 | 10 | 56 | 215 | 3.61 | 0.848 | 3.66 | 0.592 | 0.595 |
| 2025 | 47 | 5 | 42 | 156 | 3.57 | 0.894 | 3.60 | 0.63 | 0.634 |
| 2026 | 71 | 12 | 59 | 240 | 3.49 | 0.831 | 3.86 | 0.576 | 0.578 |

Of the 760 papers, 637 have more than one author, a degree of
collaboration of 0.838, and the papers have 3.56 authors on average,
written by 1,756 distinct authors. The collaborative coefficient is
0.584. The degree was lowest in 2012 (0.545, 6 of 11 papers) and 0.8 or
more in every year from 2018, with its highest value, 0.903, in 2021,
the year with the most authors per paper (4.21).

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``collaboration``)`

![](teams-and-gender_files/figure-html/authorship-collaboration-plot-1.png)

## Turnover

Each author of a year is a newcomer (first paper, and more later), a
transient (a paper in that year alone), a terminator (earlier papers,
and none later) or a continuant (papers before and after) (Price &
Gursey, 1975). The first and the last year cannot be classed.

\
`turnover`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"turnover"``)`\
`#> author_turnover: 2007, 2026: too close to the ends of the data to tell the classes apart; they are NA`\
`turnover`

**Turnover of authors, 2007 to 2026**

| year | authors | newcomers | transients | terminators | continuants | percent_newcomers | percent_transients | percent_terminators | percent_continuants |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | 4 |  |  |  |  |  |  |  |  |
| 2009 | 26 | 8 | 18 | 0 | 0 | 30.77 | 69.23 | 0 | 0 |
| 2010 | 51 | 16 | 32 | 1 | 2 | 31.37 | 62.75 | 1.96 | 3.92 |
| 2011 | 43 | 6 | 24 | 2 | 11 | 13.95 | 55.81 | 4.65 | 25.58 |
| 2012 | 30 | 9 | 17 | 0 | 4 | 30 | 56.67 | 0 | 13.33 |
| 2013 | 69 | 17 | 37 | 7 | 8 | 24.64 | 53.62 | 10.14 | 11.59 |
| 2014 | 74 | 12 | 41 | 8 | 13 | 16.22 | 55.41 | 10.81 | 17.57 |
| 2015 | 68 | 16 | 30 | 11 | 11 | 23.53 | 44.12 | 16.18 | 16.18 |
| 2016 | 63 | 19 | 37 | 4 | 3 | 30.16 | 58.73 | 6.35 | 4.76 |
| 2017 | 107 | 24 | 63 | 9 | 11 | 22.43 | 58.88 | 8.41 | 10.28 |
| 2018 | 145 | 37 | 77 | 12 | 19 | 25.52 | 53.10 | 8.28 | 13.10 |
| 2019 | 218 | 44 | 119 | 27 | 28 | 20.18 | 54.59 | 12.39 | 12.84 |
| 2020 | 219 | 50 | 114 | 18 | 37 | 22.83 | 52.05 | 8.22 | 16.89 |
| 2021 | 269 | 44 | 140 | 44 | 41 | 16.36 | 52.04 | 16.36 | 15.24 |
| 2022 | 227 | 27 | 122 | 25 | 53 | 11.89 | 53.74 | 11.01 | 23.35 |
| 2023 | 215 | 13 | 120 | 46 | 36 | 6.05 | 55.81 | 21.40 | 16.74 |
| 2024 | 215 | 14 | 130 | 45 | 26 | 6.51 | 60.47 | 20.93 | 12.09 |
| 2025 | 156 | 7 | 100 | 32 | 17 | 4.49 | 64.10 | 20.51 | 10.90 |
| 2026 | 240 |  |  |  |  |  |  |  |  |

Transients are the largest class in every year: between 44.1% (2015) and
69.2% (2009) of the authors of a year publish in these venues in that
year only. Continuants are between 0% and 25.6%. Newcomers fall from
30.8% in 2009 to 4.5% in 2025, and terminators rise to between 20.5% and
21.4% in 2023 to 2025; both are pulled by the end of the data, since an
author of the last years has had little time to publish again.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover``)`

![](teams-and-gender_files/figure-html/authorship-turnover-plot-1.png)

The classes move with the rule for gaps. With `window = 3`, earlier and
later mean within three years, an author who returns after a longer gap
is a newcomer again, and the years 2010 to 2023 are classed:

\
`turnover_window`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"turnover"``, window ``=`` ``3``)`\
`#> author_turnover: 2007, 2009, 2024, 2025, 2026: too close to the ends of the data to tell the classes apart; they are NA`\
`turnover_window`

**Turnover of authors, 2007 to 2026, window of 3 years**

| year | authors | newcomers | transients | terminators | continuants | percent_newcomers | percent_transients | percent_terminators | percent_continuants |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | 4 |  |  |  |  |  |  |  |  |
| 2009 | 26 |  |  |  |  |  |  |  |  |
| 2010 | 51 | 11 | 37 | 1 | 2 | 21.57 | 72.55 | 1.96 | 3.92 |
| 2011 | 43 | 4 | 26 | 4 | 9 | 9.30 | 60.47 | 9.30 | 20.93 |
| 2012 | 30 | 9 | 17 | 0 | 4 | 30 | 56.67 | 0 | 13.33 |
| 2013 | 69 | 12 | 43 | 10 | 4 | 17.39 | 62.32 | 14.49 | 5.80 |
| 2014 | 74 | 8 | 47 | 11 | 8 | 10.81 | 63.51 | 14.86 | 10.81 |
| 2015 | 68 | 11 | 38 | 12 | 7 | 16.18 | 55.88 | 17.65 | 10.29 |
| 2016 | 63 | 13 | 44 | 3 | 3 | 20.63 | 69.84 | 4.76 | 4.76 |
| 2017 | 107 | 22 | 66 | 12 | 7 | 20.56 | 61.68 | 11.21 | 6.54 |
| 2018 | 145 | 32 | 88 | 15 | 10 | 22.07 | 60.69 | 10.34 | 6.90 |
| 2019 | 218 | 44 | 131 | 21 | 22 | 20.18 | 60.09 | 9.63 | 10.09 |
| 2020 | 219 | 46 | 120 | 21 | 32 | 21.00 | 54.79 | 9.59 | 14.61 |
| 2021 | 269 | 45 | 147 | 43 | 34 | 16.73 | 54.65 | 15.99 | 12.64 |
| 2022 | 227 | 30 | 126 | 25 | 46 | 13.22 | 55.51 | 11.01 | 20.26 |
| 2023 | 215 | 14 | 128 | 38 | 35 | 6.51 | 59.53 | 17.67 | 16.28 |
| 2024 | 215 |  |  |  |  |  |  |  |  |
| 2025 | 156 |  |  |  |  |  |  |  |  |
| 2026 | 240 |  |  |  |  |  |  |  |  |

With the window, transients are between 54.65% (2021) and 72.55% (2010)
of the authors of a year, and newcomers fall from 22.1% in 2018 to 6.5%
in 2023. With either rule, transients are the largest class in every
year.

## Lotka’s law

Lotka’s law says that the number of authors with $`x`$ papers falls as
$`1/x^{\beta}`$, with $`\beta`$ near 2 (Lotka, 1926). The exponent is
fitted by the least-squares line of the log proportions, and by maximum
likelihood on the papers of every author (Clauset, Shalizi & Newman,
2009). The distance of the data from the law is the Kolmogorov-Smirnov
statistic, for Lotka’s own law ($`\beta = 2`$) and for the fitted law.
Its p-value is found by simulation: `boot` sets of as many authors are
drawn from the law, the exponent refitted to each for the fitted law,
and the p-value is the share of the sets at least as far from the law as
the data. `seed` fixes the draws.

\
`lotka`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"lotka"``)`\
`lotka`

**Lotka's law: 1,756 authors; beta 2.466 (regression), 2.652 (maximum
likelihood)**

| papers_written | authors | proportion | theoretical |   fitted |
|---------------:|--------:|-----------:|------------:|---------:|
|              1 |   1,361 |      0.775 |       0.635 |    0.746 |
|              2 |     195 |      0.111 |       0.159 |    0.135 |
|              3 |      98 |     0.0558 |      0.0706 |   0.0497 |
|              4 |      28 |     0.0159 |      0.0397 |   0.0244 |
|              5 |      29 |     0.0165 |      0.0254 |   0.0141 |
|              6 |      10 |    0.00569 |      0.0176 |  0.00899 |
|              7 |      12 |    0.00683 |       0.013 |  0.00615 |
|              8 |       6 |    0.00342 |     0.00992 |  0.00442 |
|              9 |       7 |    0.00399 |     0.00784 |  0.00331 |
|             10 |       1 |   5.69e-04 |     0.00635 |  0.00255 |
|             11 |       3 |    0.00171 |     0.00525 |  0.00202 |
|             12 |       1 |   5.69e-04 |     0.00441 |  0.00163 |
|             16 |       1 |   5.69e-04 |     0.00248 | 8.01e-04 |
|             18 |       3 |    0.00171 |     0.00196 | 5.99e-04 |
|             20 |       1 |   5.69e-04 |     0.00159 | 4.62e-04 |

**fit**

| measure             |    value |
|:--------------------|---------:|
| beta                |     2.47 |
| constant            |     0.63 |
| r_squared           |    0.926 |
| ks_beta2_statistic  |    0.167 |
| ks_beta2_p_value    | 9.99e-04 |
| ks_fitted_statistic |   0.0133 |
| ks_fitted_p_value   |    0.013 |
| beta_mle            |     2.65 |
| beta_mle_low        |     2.56 |
| beta_mle_high       |     2.74 |

Of the 1,756 authors, 1,361 (77.5%) wrote one paper, 195 two and 98
three; one author wrote 20. Lotka’s law with $`\beta = 2`$ expects 63.5%
of the authors to have one paper; the field has more authors with one
paper and fewer with many. The regression gives $`\beta`$ = 2.47
($`R^2`$ = 0.926) and maximum likelihood 2.65 (95% interval 2.56 to
2.74). The data is far from Lotka’s own law (KS statistic 0.167, p =
0.000999, the smallest value 1,000 draws can give), and also farther
from the fitted law than chance explains (statistic 0.0133, p = 0.013).
The p-values are not adjusted for the two tests.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``lotka``)`

![](teams-and-gender_files/figure-html/authorship-lotka-plot-1.png)

The p-values rest on random draws, so the tests are repeated with
another seed and twice the draws:

\
`lotka_again`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"lotka"``, boot ``=`` ``2000``, seed ``=`` ``2``)`\
`fit_again`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``lotka_again``, table ``=`` ``"fit"``)`\
`fit_again`

| measure             |    value |
|:--------------------|---------:|
| beta                |     2.47 |
| constant            |     0.63 |
| r_squared           |    0.926 |
| ks_beta2_statistic  |    0.167 |
| ks_beta2_p_value    | 5.00e-04 |
| ks_fitted_statistic |   0.0133 |
| ks_fitted_p_value   |    0.012 |
| beta_mle            |     2.65 |
| beta_mle_low        |     2.56 |
| beta_mle_high       |     2.74 |

With 2,000 draws and seed 2 the p-values are 0.0005 for Lotka’s own law
and 0.012 for the fitted law: both conclusions stay.

## Survival

The authors are grouped by the year of their first paper, and each
cohort is followed until it stops publishing: an author leaves the year
after the last paper, and a last paper in the last three years of the
data (`buffer`) is not yet an exit (Milojević, Radicchi & Walsh, 2018;
Kwiek & Szymula, 2024). The share still publishing is the product-limit
estimate with Greenwood’s limits. The first year, with its 4 authors, is
left out with `burn_in = 1`, since its cohort holds authors who
published before the data starts.

\
`survival`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"survival"``, burn_in ``=`` ``1``)`\
`` #> author_survival: the cohorts of 2007 to 2007 (4 authors) are left out by `burn_in` ``\
`#> author_survival: a last paper in 2024 or later is not an exit (buffer = 3); 547 of 1,752 authors are still active`\
`survival`

**Cohorts of authors, 2009 to 2026: 1,752 authors followed**

| cohort | authors | percent_transients | percent_lead | followed | exited | active | percent_exited | median_years | median_lower | median_upper |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2009 | 26 | 69.23 | 34.62 | 26 | 26 | 0 | 100 | 1 | 1 | 3 |
| 2010 | 48 | 64.58 | 41.67 | 48 | 45 | 3 | 93.75 | 1 | 1 | 1 |
| 2011 | 30 | 80 | 20 | 30 | 28 | 2 | 93.33 | 1 | 1 | 1 |
| 2012 | 26 | 65.38 | 38.46 | 26 | 26 | 0 | 100 | 1 | 1 | 2 |
| 2013 | 54 | 68.52 | 40.74 | 54 | 51 | 3 | 94.44 | 1 | 1 | 1 |
| 2014 | 53 | 77.36 | 35.85 | 53 | 50 | 3 | 94.34 | 1 | 1 | 1 |
| 2015 | 46 | 63.04 | 41.30 | 46 | 41 | 5 | 89.13 | 1 | 1 | 3 |
| 2016 | 56 | 66.07 | 42.86 | 56 | 53 | 3 | 94.64 | 1 | 1 | 1 |
| 2017 | 87 | 63.22 | 37.93 | 87 | 79 | 8 | 90.80 | 1 | 1 | 1 |
| 2018 | 114 | 66.67 | 32.46 | 114 | 103 | 11 | 90.35 | 1 | 1 | 1 |
| 2019 | 163 | 68.71 | 32.52 | 163 | 151 | 12 | 92.64 | 1 | 1 | 1 |
| 2020 | 164 | 67.68 | 32.93 | 164 | 141 | 23 | 85.98 | 1 | 1 | 1 |
| 2021 | 184 | 75.54 | 29.35 | 184 | 159 | 25 | 86.41 | 1 | 1 | 1 |
| 2022 | 149 | 80.54 | 28.19 | 149 | 132 | 17 | 88.59 | 1 | 1 | 1 |
| 2023 | 133 | 89.47 | 31.58 | 133 | 120 | 13 | 90.23 | 1 | 1 | 1 |
| 2024 | 144 | 88.19 | 31.94 | 144 | 0 | 144 |  |  |  |  |
| 2025 | 107 | 93.46 | 32.71 | 107 | 0 | 107 |  |  |  |  |
| 2026 | 168 | 98.21 | 29.17 | 168 | 0 | 168 |  |  |  |  |

**survival**

| cohort | years | at_risk | exits | survival |   lower | upper |
|-------:|------:|--------:|------:|---------:|--------:|------:|
|   2009 |     1 |      26 |    18 |    0.308 |   0.173 | 0.548 |
|   2009 |     2 |       8 |     1 |    0.269 |   0.143 | 0.507 |
|   2009 |     3 |       7 |     1 |    0.231 |   0.114 | 0.466 |
|   2009 |     4 |       6 |     0 |    0.231 |   0.114 | 0.466 |
|   2009 |     5 |       6 |     0 |    0.231 |   0.114 | 0.466 |
|   2009 |     6 |       6 |     3 |    0.115 |  0.0398 | 0.334 |
|   2009 |     7 |       3 |     0 |    0.115 |  0.0398 | 0.334 |
|   2009 |     8 |       3 |     0 |    0.115 |  0.0398 | 0.334 |
|   2009 |     9 |       3 |     2 |   0.0385 | 0.00563 | 0.263 |
|   2009 |    10 |       1 |     0 |   0.0385 | 0.00563 | 0.263 |
|   2009 |    11 |       1 |     0 |   0.0385 | 0.00563 | 0.263 |
|   2009 |    12 |       1 |     0 |   0.0385 | 0.00563 | 0.263 |
|   2009 |    13 |       1 |     0 |   0.0385 | 0.00563 | 0.263 |
|   2009 |    14 |       1 |     1 |        0 |         |       |
|   2009 |    15 |       0 |     0 |        0 |         |       |
|   2010 |     1 |      48 |    32 |    0.333 |   0.223 | 0.497 |
|   2010 |     2 |      16 |     1 |    0.313 |   0.205 | 0.475 |
|   2010 |     3 |      15 |     0 |    0.313 |   0.205 | 0.475 |
|   2010 |     4 |      15 |     1 |    0.292 |   0.188 | 0.453 |
|   2010 |     5 |      14 |     1 |    0.271 |    0.17 | 0.431 |

*20 of 120 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "survival") is the table.*

In every cohort from 2009 to 2023 the median author publishes for one
year, and between 63.0% (2015) and 89.5% (2023) of a cohort are
transients, with one paper. After one year, 30.8% of the cohort of 2009
and 33.3% of that of 2010 were still publishing. Of the cohorts old
enough to be judged, between 86.0% (2020) and 100% (2009, 2012) have
left. The cohorts of 2024 to 2026 are too recent for an exit to be seen:
as the message says, 547 of the 1,752 authors followed have a paper in
2024 or later and count as still active.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival``)`

![](teams-and-gender_files/figure-html/authorship-survival-plot-1.png)

The curves fall steeply after the first year in every cohort; the labels
of the cohorts overlap the curves of others where the curves meet.

## Newcomers and fresh teams

The newcomers among the authorships of a year are those of people with
no paper in an earlier year of the data (Guimerà et al., 2005). On a
paper of two authors or more, node freshness is the share of its authors
with no earlier paper with another of its authors, and link freshness
the share of its pairs of authors who have not written together before
(Zeng et al., 2021). Both run from 0, a team that has all written
together, to 1, a team in which nobody has.

\
`joiners`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"joiners"``)`\
`#> author_joiners: 2007 serves as history only; its measures are NA`\
`joiners`

**Newcomers and fresh teams, 2007 to 2026**

| year | papers | authorships | newcomers | percent_newcomers | multi_authored | node_freshness | link_freshness | percent_fully_fresh |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | 3 | 6 |  |  | 2 |  |  |  |
| 2009 | 8 | 30 | 30 | 100 | 6 | 1 | 1 | 100 |
| 2010 | 17 | 55 | 51 | 92.73 | 13 | 1 | 1 | 100 |
| 2011 | 11 | 46 | 31 | 67.39 | 10 | 0.72 | 0.82 | 60 |
| 2012 | 11 | 30 | 26 | 86.67 | 6 | 0.833 | 0.833 | 83.33 |
| 2013 | 26 | 79 | 57 | 72.15 | 23 | 0.892 | 0.942 | 82.61 |
| 2014 | 25 | 84 | 55 | 65.48 | 22 | 0.757 | 0.814 | 68.18 |
| 2015 | 26 | 76 | 49 | 64.47 | 19 | 0.787 | 0.861 | 68.42 |
| 2016 | 24 | 66 | 58 | 87.88 | 19 | 0.895 | 0.947 | 84.21 |
| 2017 | 40 | 124 | 98 | 79.03 | 30 | 0.864 | 0.888 | 83.33 |
| 2018 | 45 | 153 | 118 | 77.12 | 36 | 0.87 | 0.902 | 77.78 |
| 2019 | 71 | 267 | 182 | 68.16 | 62 | 0.783 | 0.819 | 74.19 |
| 2020 | 70 | 252 | 178 | 70.63 | 57 | 0.839 | 0.895 | 73.68 |
| 2021 | 72 | 303 | 190 | 62.71 | 65 | 0.712 | 0.799 | 61.54 |
| 2022 | 61 | 246 | 153 | 62.20 | 54 | 0.744 | 0.838 | 61.11 |
| 2023 | 66 | 231 | 135 | 58.44 | 56 | 0.684 | 0.744 | 62.50 |
| 2024 | 66 | 238 | 154 | 64.71 | 56 | 0.785 | 0.862 | 66.07 |
| 2025 | 47 | 168 | 107 | 63.69 | 42 | 0.816 | 0.871 | 76.19 |
| 2026 | 71 | 248 | 172 | 69.35 | 59 | 0.81 | 0.854 | 74.58 |

The share of newcomers among the authorships fell from 100% in 2009 and
92.7% in 2010 to between 58.4% (2023) and 69.4% (2026) from 2021 on. The
teams stay fresh: node freshness was between 0.684 (2023) and 0.895
(2016) from 2011 on, and link freshness between 0.744 (2023) and 0.947
(2016). In every year from 2011 at least 60% of the team papers were
written by people none of whom had written with another before.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners``)`

![](teams-and-gender_files/figure-html/authorship-joiners-plot-1.png)

## Order of the names on the byline

A field that lists its authors alphabetically gives the place on the
byline no meaning. By chance, authors listed by contribution are in
alphabetical order on one paper in $`n!`$ with $`n`$ authors: half of
the papers with two, one in six with three (Waltman, 2012).
`intentional = TRUE` estimates the share listed alphabetically on
purpose, $`(\text{observed} - c)/(1 - c)`$ with $`c`$ the share by
chance.

\
`order_of_names`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"order"``, intentional ``=`` ``TRUE``)`\
`order_of_names`

**Alphabetical bylines: 19.5% of 637 papers with two authors or more,
16.9% expected by chance**

| authors | papers | alphabetical | percent_alphabetical | percent_by_chance | percent_intentional |
|:---|---:|---:|---:|---:|---:|
| all | 637 | 124 | 19.47 | 16.90 | 3.09 |
| 2 | 147 | 79 | 53.74 | 50 | 7.48 |
| 3 | 172 | 30 | 17.44 | 16.67 | 0.93 |
| 4 | 111 | 11 | 9.91 | 4.17 | 5.99 |
| 5 | 92 | 2 | 2.17 | 0.833 | 1.35 |
| 6 | 46 | 1 | 2.17 | 0.139 | 2.04 |
| 7 | 32 | 0 | 0 | 0.0198 | -0.0198 |
| 8 | 10 | 1 | 10 | 0.00248 | 10.00 |
| 9 | 7 | 0 | 0 | 2.76e-04 | -2.76e-04 |
| 10 | 10 | 0 | 0 | 2.76e-05 | -2.76e-05 |
| 11 | 5 | 0 | 0 | 2.51e-06 | -2.51e-06 |
| 12 | 2 | 0 | 0 | 2.09e-07 | -2.09e-07 |
| 13 | 2 | 0 | 0 | 1.61e-08 | -1.61e-08 |
| 17 | 1 | 0 | 0 | 2.81e-13 | -2.81e-13 |

Of the 637 papers with two authors or more, 19.5% list their authors
alphabetically, against 16.9% by chance, so about 3.1% are ordered on
purpose. Papers with two authors are in order in 53.7% of cases against
50% by chance, and papers with four in 9.9% against 4.2%; the peak of
the figure at eight authors is one paper of ten. Computing education
research on computational thinking orders its bylines by contribution,
so the first and the last place can be read.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``order_of_names``)`

![](teams-and-gender_files/figure-html/authorship-order-plot-1.png)

## The authorship in one call

The analyses above are also run together:
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
with `analysis = "all"` runs every one and returns them in one result.
Run together, each analysis takes its defaults, so the trends cover
every year from 2007 and the survival includes the cohort of 2007.

\
`whole`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"all"``)`\
`#> author_turnover: 2007, 2026: too close to the ends of the data to tell the classes apart; they are NA`\
`#> author_survival: a last paper in 2024 or later is not an exit (buffer = 3); 547 of 1,756 authors are still active`\
`#> author_joiners: 2007 serves as history only; its measures are NA`\
`whole`\
`#> authorship(): 7 analyses`\
`#>   trends         12 rows`\
`#>   collaboration  20 rows`\
`#>   turnover       19 rows`\
`#>   lotka          15 rows`\
`#>   survival       19 rows`\
`#>   joiners        19 rows`\
`#>   order          14 rows`\
`#> Take a table with get_results(x, analysis = "trends")`

The figures of all the analyses together:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](teams-and-gender_files/figure-html/authorship-plot-1.png)![](teams-and-gender_files/figure-html/authorship-plot-2.png)![](teams-and-gender_files/figure-html/authorship-plot-3.png)![](teams-and-gender_files/figure-html/authorship-plot-4.png)![](teams-and-gender_files/figure-html/authorship-plot-5.png)![](teams-and-gender_files/figure-html/authorship-plot-6.png)![](teams-and-gender_files/figure-html/authorship-plot-7.png)

## Part two: team impact and gender, each by its own function

The analyses that follow are not analyses of
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md):
each is run by a function of its own.
[`team_impact()`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)
sets the citations of team papers against those of solo papers,
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds the gender of each author to the data,
[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
counts the women among the authorships, and
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
tests whether men and women write with their own gender more often than
chance. The gender that
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds is then read by the analyses of authorship themselves, through
their `gender` argument.

## Team size and citation impact

Wuchty, Jones and Uzzi (2007) measured the citation advantage of teams
by the relative team impact, the mean citations of the team papers of a
year over the mean citations of its solo papers,

``` math
\mathrm{RTI}_t = \frac{\bar c_{T,t}}{\bar c_{S,t}} ,
```

where $`T_t`$ are the papers of year $`t`$ with two authors or more and
$`S_t`$ those with one. A ratio above 1 means that team papers are cited
more; comparing papers of the same year gives them about the same time
to be cited. Larivière et al. (2015) found the advantage of larger teams
throughout the twentieth century. The interval is a percentile bootstrap
in which team and solo papers are resampled separately (Efron &
Tibshirani, 1993; Davison & Hinkley, 1997). This field has few solo
papers in a year, so a ratio is given only for the years with five or
more (`min_solo = 5`).

\
`impact`` ``<-`` `[`team_impact`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)`(``ct``, min_solo ``=`` ``5``, seed ``=`` ``2026``)`\
`impact`

**Team papers and their relative impact, by year; 95% intervals from
1000 resamples**

| year | papers | team_papers | solo_papers | percent_teams | mean_team_size | mean_citations_team | mean_citations_solo | rti | rti_low | rti_high | rti_resamples | rti_infinite | rti_note |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| 2007 | 3 | 2 | 1 | 66.67 | 2 | 98 | 39 |  |  |  |  |  | fewer than 5 solo papers |
| 2009 | 8 | 6 | 2 | 75 | 3.75 | 69.17 | 33 |  |  |  |  |  | fewer than 5 solo papers |
| 2010 | 17 | 13 | 4 | 76.47 | 3.24 | 79.62 | 22.25 |  |  |  |  |  | fewer than 5 solo papers |
| 2011 | 11 | 10 | 1 | 90.91 | 4.18 | 87.50 | 213 |  |  |  |  |  | fewer than 5 solo papers |
| 2012 | 11 | 6 | 5 | 54.55 | 2.73 | 120.50 | 20 | 6.03 | 1.24 | 25.70 | 1,000 | 0 |  |
| 2013 | 26 | 23 | 3 | 88.46 | 3.04 | 58.74 | 16.33 |  |  |  |  |  | fewer than 5 solo papers |
| 2014 | 25 | 22 | 3 | 88 | 3.36 | 74.55 | 9.33 |  |  |  |  |  | fewer than 5 solo papers |
| 2015 | 26 | 19 | 7 | 73.08 | 2.92 | 80.32 | 47.71 | 1.68 | 0.442 | 18.38 | 1,000 | 0 |  |
| 2016 | 24 | 19 | 5 | 79.17 | 2.75 | 56.42 | 13.20 | 4.27 | 1.02 | 72.64 | 1,000 | 0 |  |
| 2017 | 40 | 30 | 10 | 75 | 3.10 | 61.87 | 11.10 | 5.57 | 2.20 | 16.04 | 1,000 | 0 |  |
| 2018 | 45 | 36 | 9 | 80 | 3.40 | 42.03 | 4.78 | 8.80 | 5.37 | 15.39 | 1,000 | 0 |  |
| 2019 | 71 | 62 | 9 | 87.32 | 3.76 | 41.15 | 4 | 10.29 | 4.83 | 48.77 | 1,000 | 0 |  |
| 2020 | 70 | 57 | 13 | 81.43 | 3.60 | 29.44 | 6.15 | 4.78 | 2.56 | 10.65 | 1,000 | 0 |  |
| 2021 | 72 | 65 | 7 | 90.28 | 4.21 | 22.62 | 15.43 | 1.47 | 0.729 | 7.09 | 1,000 | 0 |  |
| 2022 | 61 | 54 | 7 | 88.52 | 4.03 | 11.33 | 3.14 | 3.61 | 1.67 | 16.85 | 1,000 | 3 |  |
| 2023 | 66 | 56 | 10 | 84.85 | 3.50 | 19.86 | 3.70 | 5.37 | 1.70 | 15.79 | 1,000 | 0 |  |
| 2024 | 66 | 56 | 10 | 84.85 | 3.61 | 12.55 | 8.90 | 1.41 | 0.45 | 4.16 | 1,000 | 0 |  |
| 2025 | 47 | 42 | 5 | 89.36 | 3.57 | 5 | 1.80 | 2.78 | 1.24 | 11.76 | 1,000 | 13 |  |
| 2026 | 71 | 59 | 12 | 83.10 | 3.49 | 0.542 | 0.167 | 3.25 | 1.10 | Inf | 1,000 | 114 |  |

A ratio is given for 13 years, 2012 and 2015 to 2026, each on 5 to 13
solo papers. It ranges from 1.41 (2024) to 10.29 (2019), and in 10 of
the 13 years its interval lies wholly above 1; in 2015, 2021 and 2024 it
includes 1. The intervals are wide: the solo papers of a year are few,
and in 2026, whose 12 solo papers have 0.167 citations on average, 114
of the 1,000 resamples have no cited solo paper and an infinite ratio,
so the interval has no upper end. Team papers in these venues are cited
more than solo papers, by a factor the data cannot pin down.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``impact``)`

![](teams-and-gender_files/figure-html/team-impact-plot-1.png)

## Gender inferred from first names

Each author is assigned a gender, female or male, from the first given
name, or left unassigned. The method assigns the gender with which a
name was most often registered in the records of the United States
Social Security Administration, read from the genderdata package on the
computer, and only when at least 95% of the registrations agree
(`threshold = 0.95`; West et al., 2013; Holman, Stuart-Fox & Hauser,
2018). It describes the shares of women and men among many authors; it
cannot say how any person identifies, it is wrong for some people, and
it leaves unassigned, or assigns wrongly, more names from East and South
Asia than from Europe (Santamaría & Mihaljević, 2018). OpenAlex gives
the full names of the authors, so the first names are there to be read.

\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``)`\
`#> gender_infer: 1,327 of 1,756 authors assigned (75.6%), 2,069 of 2,702 authorships (76.6%); threshold 0.95; not assigned: 108 below the threshold,  21 initials only, 300 not in the name list`\
`` #> gender_infer: `gender` has one entry per author, in the order of the authors ``

Of the 1,756 authors, 1,327 (75.6%) are assigned a gender, holding 76.6%
of the authorships. Of the others, 301 have a first name that is not in
the list, 108 a name below the threshold and 20 initials only. The
shares below are shares among the assigned authorships.

## Women in authorship

The share of women is the number of authorships assigned to women over
those assigned a gender, $`w = W/(W + M)`$, over all and by place on the
byline: first, last and middle authors of multi-authored papers, and
sole authors (Larivière et al., 2013; West et al., 2013). The fractional
share gives every paper the same weight.

\
`women`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered``)`\
`women`

**Women among authorships: 54.4% of the 76.6% assigned a gender by
name**

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 2,702 | 2,069 | 76.57 | 1,125 | 944 | 54.37 | 51.85 |
| first | 637 | 454 | 71.27 | 267 | 187 | 58.81 |  |
| last | 637 | 498 | 78.18 | 235 | 263 | 47.19 |  |
| middle | 1,305 | 1,016 | 77.85 | 572 | 444 | 56.30 |  |
| sole | 123 | 101 | 82.11 | 51 | 50 | 50.50 |  |

**years**

| year | authorships | assigned | percent_assigned | women | men | percent_women |
|-----:|------------:|---------:|-----------------:|------:|----:|--------------:|
| 2007 |           6 |        6 |              100 |     2 |   4 |         33.33 |
| 2009 |          30 |       27 |               90 |     9 |  18 |         33.33 |
| 2010 |          55 |       43 |            78.18 |    14 |  29 |         32.56 |
| 2011 |          46 |       39 |            84.78 |    16 |  23 |         41.03 |
| 2012 |          30 |       28 |            93.33 |    14 |  14 |            50 |
| 2013 |          79 |       68 |            86.08 |    33 |  35 |         48.53 |
| 2014 |          84 |       65 |            77.38 |    35 |  30 |         53.85 |
| 2015 |          76 |       63 |            82.89 |    28 |  35 |         44.44 |
| 2016 |          66 |       50 |            75.76 |    22 |  28 |            44 |
| 2017 |         124 |      102 |            82.26 |    44 |  58 |         43.14 |
| 2018 |         153 |      123 |            80.39 |    66 |  57 |         53.66 |
| 2019 |         267 |      204 |            76.40 |   125 |  79 |         61.27 |
| 2020 |         252 |      185 |            73.41 |   109 |  76 |         58.92 |
| 2021 |         303 |      227 |            74.92 |   130 |  97 |         57.27 |
| 2022 |         246 |      188 |            76.42 |   117 |  71 |         62.23 |
| 2023 |         231 |      176 |            76.19 |    91 |  85 |         51.70 |
| 2024 |         238 |      184 |            77.31 |   106 |  78 |         57.61 |
| 2025 |         168 |      123 |            73.21 |    66 |  57 |         53.66 |
| 2026 |         248 |      168 |            67.74 |    98 |  70 |         58.33 |

**authors**

| author                   | papers | gender     |
|:-------------------------|-------:|:-----------|
| Alexander Repenning      |     20 | male       |
| Diana M. Franklin        |     18 | female     |
| Maya Israel              |     18 | female     |
| Tiffany M. Barnes        |     18 | female     |
| Aman Kumar Yadav         |     16 | unassigned |
| Veronica Catete          |     12 | female     |
| Ashok Ram Basawapatna    |     11 | male       |
| Jennifer L. Albert       |     11 | female     |
| Merijke Coenraad         |     11 | unassigned |
| Nicholas Lytle           |     10 | male       |
| Deepti Joshi             |      9 | female     |
| Eric Wiebe               |      9 | male       |
| Erik Barendsen           |      9 | male       |
| Jean Salac               |      9 | unassigned |
| Kyu Han Koh              |      9 | male       |
| Mark Warschauer          |      9 | male       |
| Robin Jocius             |      9 | unassigned |
| Amber Settle             |      8 | female     |
| Christina Gardner-McCune |      8 | female     |
| Kyle M. Dunbar           |      8 | male       |

*20 of 1,756 rows shown; knitr::knit_print(x, n = "all") shows every
row, get_results(x, "authors") is the table.*

Women hold 54.4% of the assigned authorships, and 51.9% when every paper
counts once. They are 58.8% of the first authors and 47.2% of the last
authors of multi-authored papers, 56.3% of the middle authors and 50.5%
of the sole authors. Women are first authors more often, and last
authors less often, than their share of the authorships gives. The share
assigned a gender lies between 71.3% (first authors) and 82.1% (sole
authors). By year, the share of women was 33.3% in 2009 and between
51.7% and 62.2% from 2018 on.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women``)`

![](teams-and-gender_files/figure-html/women-plot-1.png)

## Authorship by gender

The analyses of authorship read the `gender` column that
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds, so the trend of the share of women is an indicator of
`authorship(analysis = "trends")` with `detailed = TRUE`, tested as the
others are:

\
`gender_trends`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``gendered``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``, detailed ``=`` ``TRUE``)`\
`women_by_year`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"status"``, measure ``=`` ``"gender"``)`\
`women_by_year`

| section | set | indicator | label | kind | years | first_year | last_year | first | last | slope | slope_low | slope_high | intercept | tau | p_value | exact | serial_ratio | serial_p | trend | holds | source |
|:---|:---|:---|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|---:|:---|:---|:---|
| Gender | detailed | women | Women, percent of the authorships with a gender | share | 18 | 2009 | 2026 | 33.33 | 58.33 | 1.27 | 0.595 | 1.92 | -2,513.56 | 0.525 | 0.00275 | no | 1 | 0.00275 | rising | yes | Lariviere et al. (2013); West et al. (2013) |
| Gender | detailed | women_first | Women, percent of the first authors with a gender | share | 18 | 2009 | 2026 | 40 | 55.56 | 1.50 | 0 | 2.89 | -2,973.43 | 0.356 | 0.0442 | no | 0.556 | 0.00696 | rising | yes | Lariviere et al. (2013); West et al. (2013) |
| Gender | detailed | women_last | Women, percent of the last authors with a gender | share | 18 | 2009 | 2026 | 20 | 47.50 | 0.375 | -0.722 | 1.56 | -710.71 | 0.131 | 0.471 | no | 1 | 0.471 | no trend shown |  | Lariviere et al. (2013); West et al. (2013) |

The share of women among the authorships with a gender rose from 33.3%
in 2009 to 58.3% in 2026, by 1.27 points a year (95% interval 0.595 to
1.92, p = 0.00275), and among first authors from 40% to 55.6%, by 1.50
points a year (0 to 2.89, p = 0.0442). Among last authors it shows no
trend (20% to 47.5%, p = 0.471).

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``)`

![](teams-and-gender_files/figure-html/gender-trends-plot-1.png)

The cohorts of `"survival"` are compared by gender with
`gender = "compared"`:

\
`survival_by_gender`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``gendered``, analysis ``=`` ``"survival"``, gender ``=`` ``"compared"``)`\
`#> author_survival: a last paper in 2024 or later is not an exit (buffer = 3); 547 of 1,756 authors are still active`\
`stay_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_by_gender``, table ``=`` ``"gender"``)`\
`stay_by_gender`

| gender | authors | percent_transients | percent_lead | followed | exited | active | median_years | median_lower | median_upper |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 694 | 74.78 | 34.44 | 694 | 475 | 219 | 1 | 1 | 1 |
| male | 633 | 78.52 | 28.91 | 633 | 452 | 181 | 1 | 1 | 1 |
| unassigned | 429 | 80.42 | 36.13 | 429 | 282 | 147 | 1 | 1 | 1 |

Of the 694 women, 74.8% have one paper and 34.4% led a paper at least
once; of the 633 men, 78.5% have one paper and 28.9% led one. For women,
men and the unassigned alike, the median author publishes for one year.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival_by_gender``, type ``=`` ``"gender"``)`

![](teams-and-gender_files/figure-html/gender-survival-plot-1.png)

The turnover and the newcomers of each year are compared in the same
way, with
`authorship(gendered, analysis = "turnover", gender = "compared")` and
`analysis = "joiners"`, each drawn with `plot(x, type = "gender")`.

## Gender homophily in co-authorship

Homophily is measured by the coefficient of Holman and Morandin (2019).
On a paper of $`n`$ authors, $`m`$ of them men, the share of men among
the co-authors of a man is $`(m - 1)/(n - 1)`$ and among the co-authors
of a woman $`m/(n - 1)`$. Averaged over the papers,

``` math
p = \frac{1}{|P_M|} \sum_{i \in P_M} \frac{m_i - 1}{n_i - 1}, \qquad
q = \frac{1}{|P_W|} \sum_{i \in P_W} \frac{m_i}{n_i - 1}, \qquad
\alpha = p - q,
```

where $`P_M`$ is the set of papers with at least one man and $`P_W`$ the
set with at least one woman. Because nobody is their own co-author,
$`\alpha`$ is negative under chance on small teams, so the measure is
$`\alpha' = \alpha - \alpha_0`$, where $`\alpha_0`$ is the median of
$`\alpha`$ over corpora in which the genders are shuffled among the
author places, each paper keeping its number of authors; $`\alpha' > 0`$
is homophily. The same is computed for first and for last authors. A
paper counts when it has two authors or more, each with a gender. The
shuffles run within each venue and year, so that a venue or a year with
more women does not appear as homophily. The p-value is two-sided,
$`(1 + b)/(1 + B)`$ for $`b`$ of $`B`$ shuffles at least as far from the
centre of the null as the data (Phipson & Smyth, 2010), and is not
adjusted for the three rows.

\
`homophily`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, seed ``=`` ``1``)`\
`#> gender_homophily: 253 of 760 papers with authors have two authors or more, each with a gender; 123 have one author and 384 an author without one`\
`#> gender_homophily: 40 of 253 papers (16%) are alone in their journal x year stratum, 73 more in strata of 2-3; a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can change), so for all authors it is the same in the data and the null`\
`` #> gender_homophily: 238 of 919 author places (26%) are of an author seen before; the shuffle is place by place, which reads the papers of one team as independent and can make the p-value too small. `shuffle = "authors"` keeps the gender of each author ``\
`homophily`

**Gender homophily of co-authorship, 253 papers, 1000 shuffles of places
within journal and year; alpha_prime interval on a bank of 50 shuffles**

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 253 | 0.347 | 0.587 | -0.24 | -0.307 | -0.17 | -0.254 | 0.0134 | 0.601 | -0.0477 | 0.0699 | 1,000 | 1,000 | 1,000 |
| first | 253 | 0.524 | 0.477 | 0.0463 | -0.051 | 0.149 | 0.0168 | 0.0295 | 0.453 | -0.057 | 0.119 | 1,000 | 1,000 | 1,000 |
| last | 253 | 0.464 | 0.415 | 0.0493 | -0.0549 | 0.146 | 0.0155 | 0.0339 | 0.393 | -0.0679 | 0.113 | 1,000 | 1,000 | 1,000 |

**strata**

| journal | year | papers | authorships | women | kept |
|:---|---:|---:|---:|---:|:---|
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2019 | 11 | 40 | 0.625 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2024 | 11 | 47 | 0.553 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2018 | 9 | 33 | 0.545 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2020 | 9 | 42 | 0.524 | yes |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 2025 | 7 | 20 | 0.75 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2022 | 7 | 44 | 0.705 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2013 | 6 | 20 | 0.5 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2017 | 6 | 24 | 0.542 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2026 | 6 | 28 | 0.571 | yes |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 2023 | 5 | 19 | 0.579 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2014 | 5 | 16 | 0.625 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2016 | 5 | 14 | 0.429 | yes |
| Computer Science Education | 2026 | 5 | 19 | 0.632 | yes |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 2013 | 4 | 13 | 0.538 | yes |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 2018 | 4 | 10 | 0.6 | yes |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 2022 | 4 | 13 | 0.538 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2010 | 4 | 17 | 0.412 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2011 | 4 | 19 | 0.316 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2021 | 4 | 11 | 0.273 | yes |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 2025 | 4 | 17 | 0.353 | yes |

*20 of 95 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "strata") is the table.*

Of the 760 papers, 253 have two authors or more, each with a gender. On
these, the co-authors of a man are on average 34.7% men ($`p`$) and
those of a woman 58.7% men ($`q`$), so $`\alpha`$ for all authors is
$`-0.24`$; the shuffles give $`-0.254`$, and $`\alpha'`$ is 0.0134 (95%
interval $`-0.0477`$ to 0.0699, p = 0.601). For first authors
$`\alpha'`$ is 0.0295 ($`-0.057`$ to 0.119, p = 0.453) and for last
authors 0.0339 ($`-0.0679`$ to 0.113, p = 0.393). No set of authors
shows homophily: the observed $`\alpha`$ lies close to the median of the
shuffled corpora, and every interval of $`\alpha'`$ includes 0.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily``, case ``=`` ``"asis"``)`

![](teams-and-gender_files/figure-html/homophily-plot-1.png)

Of the 253 papers, 40 are alone in their venue and year, so their
genders cannot be exchanged with another paper’s. Shuffling within years
alone keeps them in the null:

\
`homophily_year`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, within ``=`` ``"year"``, seed ``=`` ``1``)`\
`#> gender_homophily: 253 of 760 papers with authors have two authors or more, each with a gender; 123 have one author and 384 an author without one`\
`` #> gender_homophily: 238 of 919 author places (26%) are of an author seen before; the shuffle is place by place, which reads the papers of one team as independent and can make the p-value too small. `shuffle = "authors"` keeps the gender of each author ``\
`homophily_year_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_year``, table ``=`` ``"homophily"``)`\
`homophily_year_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 253 | 0.347 | 0.587 | -0.24 | -0.307 | -0.17 | -0.26 | 0.0194 | 0.518 | -0.0501 | 0.0889 | 1,000 | 1,000 | 1,000 |
| first | 253 | 0.524 | 0.477 | 0.0463 | -0.051 | 0.149 | 0.00612 | 0.0402 | 0.382 | -0.0601 | 0.141 | 1,000 | 1,000 | 1,000 |
| last | 253 | 0.464 | 0.415 | 0.0493 | -0.0549 | 0.146 | 0.00454 | 0.0448 | 0.329 | -0.0698 | 0.135 | 1,000 | 1,000 | 1,000 |

Within years, $`\alpha'`$ is 0.0194 for all authors (p = 0.518), 0.0402
for first authors (p = 0.382) and 0.0448 for last authors (p = 0.329),
and every interval still includes 0. The shuffles are random, so the
analysis within venues and years is repeated with a second seed:

\
`homophily_seed`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, seed ``=`` ``2``)`\
`#> gender_homophily: 253 of 760 papers with authors have two authors or more, each with a gender; 123 have one author and 384 an author without one`\
`#> gender_homophily: 40 of 253 papers (16%) are alone in their journal x year stratum, 73 more in strata of 2-3; a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can change), so for all authors it is the same in the data and the null`\
`` #> gender_homophily: 238 of 919 author places (26%) are of an author seen before; the shuffle is place by place, which reads the papers of one team as independent and can make the p-value too small. `shuffle = "authors"` keeps the gender of each author ``\
`homophily_seed_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_seed``, table ``=`` ``"homophily"``)`\
`homophily_seed_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 253 | 0.347 | 0.587 | -0.24 | -0.31 | -0.172 | -0.254 | 0.0138 | 0.581 | -0.0449 | 0.0765 | 1,000 | 1,000 | 1,000 |
| first | 253 | 0.524 | 0.477 | 0.0463 | -0.0537 | 0.144 | 0.0167 | 0.0297 | 0.451 | -0.0544 | 0.118 | 1,000 | 1,000 | 1,000 |
| last | 253 | 0.464 | 0.415 | 0.0493 | -0.0506 | 0.14 | 0.0168 | 0.0326 | 0.391 | -0.0566 | 0.115 | 1,000 | 1,000 | 1,000 |

With seed 2, $`\alpha'`$ is 0.0138, 0.0297 and 0.0326, with p-values of
0.581, 0.451 and 0.391: the conclusion does not depend on the seed or on
the strata. In this corpus men and women write with each other about as
often as chance would have them.

## Every table and figure of the authorship

Every table and every figure of authorship is taken from the one result
of
[`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
in the same way.

\
`# Run: authorship(data, analysis = )`\
`whole`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``)``                                 ``# the three core analyses`\
`whole`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"all"``)``               ``# every analysis`\
`whole`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, n ``=`` ``10``)``                         ``# the core analyses, 10 authors followed one by one`\
`trends`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)``  ``# one analysis, with its own arguments`\
`whole`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, plot ``=`` ``TRUE``)``                    ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = , measure = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                                   ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``)``                              ``# one row per indicator: first, last, slope, test, trend`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"years"``)``             ``# one row per indicator and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"shares"``)``            ``# the counts behind the indicators that are shares`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"authors"``)``           ``# the most productive authors, one by one`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"cohorts"``)``           ``# the authors of each first year, and who stays`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, measure ``=`` ``"teams"``)``           ``# one section, or one indicator by its name`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"collaboration"``)``                       ``# single- and multi-authored papers, whole and by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"turnover"``)``                            ``# newcomers, transients, terminators, continuants by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"lotka"``)``                               ``# authors by papers written, with the law`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"lotka"``, table ``=`` ``"fit"``)``                ``# the exponents and the tests of fit`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"survival"``)``                            ``# one row per cohort`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"survival"``, table ``=`` ``"survival"``)``        ``# the share still publishing, by cohort and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"joiners"``)``                             ``# newcomers and freshness of teams by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"order"``)``                               ``# alphabetical bylines against chance`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                          ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``)``                                     ``# every indicator, year by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``, measure ``=`` ``"teams"``)``                  ``# one section, or one indicator by its name`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``, combined ``=`` ``FALSE``)``                   ``# one figure per section`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"collaboration"``)``                              ``# multi-authored papers and the coefficient`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"turnover"``)``                                   ``# the four classes of authors by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"lotka"``)``                                      ``# the law against the data, on log scales`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"survival"``)``                                   ``# the survival of each cohort`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"joiners"``)``                                    ``# newcomers and freshness by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"order"``)``                                      ``# alphabetical bylines against chance`\
\
`# By gender: the data with gender_infer(), then gender = "compared"`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``)`\
`gender_trends`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``gendered``, analysis ``=`` ``"trends"``, detailed ``=`` ``TRUE``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``)``                              ``# the share of women, of first and of last authors`\
`turnover_by_gender`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``gendered``, analysis ``=`` ``"turnover"``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``turnover_by_gender``, table ``=`` ``"gender"``)``                    ``# the four classes by gender and year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover_by_gender``, type ``=`` ``"gender"``)`\
`joiners_by_gender`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``gendered``, analysis ``=`` ``"joiners"``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``joiners_by_gender``, table ``=`` ``"gender"``)``                     ``# newcomers by gender and year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners_by_gender``, type ``=`` ``"gender"``)`\
`survival_by_gender`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``gendered``, analysis ``=`` ``"survival"``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_by_gender``, table ``=`` ``"gender"``)``                    ``# the cohorts of each gender, together`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_by_gender``, table ``=`` ``"gender_survival"``)``           ``# the share still publishing by gender`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival_by_gender``, type ``=`` ``"gender"``)`\
\
`# The functions of their own`\
`impact`` ``<-`` `[`team_impact`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)`(``ct``, seed ``=`` ``2026``)``                               ``# team and solo papers by year, with the RTI`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``impact``)`\
`impact_by_venue`` ``<-`` `[`team_impact`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)`(``ct``, by ``=`` ``"journal"``, seed ``=`` ``2026``)``      ``# by venue and year (no figure)`\
`names_read`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, output ``=`` ``"authors"``)``                   ``# one row per author: name read, gender, why not`\
`women`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"positions"``)``                              ``# the share of women by place on the byline`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"years"``)``                                  ``# the share of women by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women``)`\
`homophily`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, seed ``=`` ``1``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily``, table ``=`` ``"homophily"``)``                          ``# alpha, its null and alpha prime`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily``, table ``=`` ``"strata"``)``                             ``# the venues and years shuffled within`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily``, case ``=`` ``"asis"``)`

## References

Ajiferuke, I., Burell, Q., & Tague, J. (1988). Collaborative
coefficient: A single measure of the degree of collaboration in
research. *Scientometrics, 14*(5–6), 421–433.
<https://doi.org/10.1007/BF02017100>

Apiola, M., López-Pernas, S., & Saqr, M. (Eds.). (2023). *Past, present
and future of computing education research: A global perspective*.
Springer. <https://doi.org/10.1007/978-3-031-25336-2>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Bobrowicz, K., López-Pernas, S., Teuber, Z., Saqr, M., & Greiff, S.
(2024). Prospects in the field of learning and individual differences:
Examining the past to forecast the future using bibliometrics. *Learning
and Individual Differences, 109*, 102399.
<https://doi.org/10.1016/j.lindif.2023.102399>

Clauset, A., Shalizi, C. R., & Newman, M. E. J. (2009). Power-law
distributions in empirical data. *SIAM Review, 51*(4), 661–703.
<https://doi.org/10.1137/070710111>

Davison, A. C., & Hinkley, D. V. (1997). *Bootstrap methods and their
application*. Cambridge University Press.
<https://doi.org/10.1017/CBO9780511802843>

Efron, B., & Tibshirani, R. J. (1993). *An introduction to the
bootstrap*. Chapman & Hall. <https://doi.org/10.1201/9780429246593>

Guimerà, R., Uzzi, B., Spiro, J., & Amaral, L. A. N. (2005). Team
assembly mechanisms determine collaboration network structure and team
performance. *Science, 308*(5722), 697–702.
<https://doi.org/10.1126/science.1106340>

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

Holman, L., & Morandin, C. (2019). Researchers collaborate with
same-gendered colleagues more often than expected across the life
sciences. *PLOS ONE, 14*(4), e0216128.
<https://doi.org/10.1371/journal.pone.0216128>

Holman, L., Stuart-Fox, D., & Hauser, C. E. (2018). The gender gap in
science: How long until women are equally represented? *PLOS Biology,
16*(4), e2004956. <https://doi.org/10.1371/journal.pbio.2004956>

Kwiek, M., & Szymula, L. (2024). Quantifying attrition in science: A
cohort-based, longitudinal study of scientists in 38 OECD countries.
*Higher Education, 89*(6), 1465–1493.
<https://doi.org/10.1007/s10734-024-01284-0>

Larivière, V., Gingras, Y., Sugimoto, C. R., & Tsou, A. (2015). Team
size matters: Collaboration and scientific impact since 1900. *Journal
of the Association for Information Science and Technology, 66*(7),
1323–1332. <https://doi.org/10.1002/asi.23266>

Larivière, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R.
(2013). Bibliometrics: Global gender disparities in science. *Nature,
504*(7479), 211–213. <https://doi.org/10.1038/504211a>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Lotka, A. J. (1926). The frequency distribution of scientific
productivity. *Journal of the Washington Academy of Sciences, 16*(12),
317–323.

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

Milojević, S., Radicchi, F., & Walsh, J. P. (2018). Changing
demographics of scientific careers: The rise of the temporary workforce.
*Proceedings of the National Academy of Sciences, 115*(50), 12616–12623.
<https://doi.org/10.1073/pnas.1800478115>

Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
zero: Calculating exact p-values when permutations are randomly drawn.
*Statistical Applications in Genetics and Molecular Biology, 9*(1),
Article 39. <https://doi.org/10.2202/1544-6115.1585>

Price, D. J. de S., & Gursey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciencia da
Informacao, 4*(1), 27–40.

Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts.
<https://doi.org/10.48550/arXiv.2205.01833>

Santamaría, L., & Mihaljević, H. (2018). Comparison and benchmark of
name-to-gender inference services. *PeerJ Computer Science, 4*, e156.
<https://doi.org/10.7717/peerj-cs.156>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education:
A travelogue through five decades. *IEEE Access, 10*, 32361–32380.
<https://doi.org/10.1109/ACCESS.2022.3159674>

Savanur, K., & Srikanth, R. (2010). Modified collaborative coefficient:
A new measure for quantifying the degree of research collaboration.
*Scientometrics, 84*(2), 365–371.
<https://doi.org/10.1007/s11192-009-0100-4>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>

Subramanyam, K. (1983). Bibliometric studies of research collaboration:
A review. *Journal of Information Science, 6*(1), 33–38.
<https://doi.org/10.1177/016555158300600105>

Waltman, L. (2012). An empirical analysis of the use of alphabetical
authorship in scientific publishing. *Journal of Informetrics, 6*(4),
700–711. <https://doi.org/10.1016/j.joi.2012.07.008>

West, J. D., Jacquet, J., King, M. M., Correll, S. J., & Bergstrom, C.
T. (2013). The role of gender in scholarly authorship. *PLOS ONE, 8*(7),
e66212. <https://doi.org/10.1371/journal.pone.0066212>

Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
teams in production of knowledge. *Science, 316*(5827), 1036–1039.
<https://doi.org/10.1126/science.1136099>

Zeng, A., Fan, Y., Di, Z., Wang, Y., & Havlin, S. (2021). Fresh teams
are associated with original and multidisciplinary research. *Nature
Human Behaviour, 5*(10), 1314–1322.
<https://doi.org/10.1038/s41562-021-01084-x>
