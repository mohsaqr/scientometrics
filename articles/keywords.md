# The keywords of a field

The keywords of a paper say what it is about, and counted over a
literature they are the first description of what a field studies: which
topics it returns to, which it touches once, and which grow or fade over
the years. Their frequencies are counted as papers, their spread over
the papers is measured as the concentration of a distribution (Lorenz,
1905; Gini, 1912), and the trend of each keyword over the years is
tested with the Mann-Kendall test and sized with Sen’s slope (Mann,
1945; Sen, 1968). The keywords that appear together on a paper are
counted as combinations, drawn as an UpSet figure (Lex et al., 2014).

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, and the reading
of keyword trends in computing education research by Apiola et
al. (2022) and Apiola, López-Pernas and Saqr (2023). Its data follow the
scientometric study of computational thinking by Saqr, Ng, Oyelere and
Tedre (2021). The themes that keywords form together, their maps, and
the size and renewal of the vocabulary as a whole are the subjects of
other chapters; this one is about the individual keywords.

Everything in this chapter is one subject, the keywords, and is run in
one way:
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
with the data runs the core analyses of the keywords, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``)``                                  ``# the core analyses of the keywords, together`\
`used`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``)``        ``# one analysis of the keywords`\
`used``                                                   ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``used``)``                                             ``# its figure`

The arguments of
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default: `"descriptives"` and `"trends"`), `"all"`, or one of `"descriptives"`, `"trends"`, `"distribution"`, `"concentration"`, `"thresholds"`, `"combinations"`, `"timing"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n`, `span` and `remove`, which go to each analysis | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `remove` | Keywords left out of the count, such as the search terms of the study | none |
|  | `span` | The first and the last year read, as `c(2009, 2026)` | every year |
|  | `column` | Another column of the data to count in place of the keywords, such as `"topics"` | the keywords |
|  | `sep` | The separator of the keywords of a paper | `";"` |
|  | `plus` | Count the Keywords Plus of the database in place of the keywords | `FALSE` |
|  | `n` | How many keywords are listed, followed and drawn, or the rows of a long table that are printed; `Inf` or `"all"` for all | 20 |
| `"descriptives"` | `current_year` | The year that ages and citations per year are counted to | this year |
|  | `every` | Count each period of this many years on its own | the whole corpus |
| `"trends"` | `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
|  | `adjust` | An adjustment of the p-values for the number of keywords, if wanted | `"none"` |
| `"distribution"` | `every` | Count each period of this many years on its own | the whole corpus |
| `"concentration"` | `share` | The shares of the keywords whose share of the appearances is given | 1%, 5% and 10% |
|  | `boot`, `conf_level`, `seed` | Bootstrap draws for the intervals, their level and seed | 0 (no intervals), 0.95, none |
|  | `every` | Measure each period of this many years on its own | the whole corpus |
| `"thresholds"` | `min_papers` | The counts of papers a keyword reaches at least | 1, 2, 5, 10, 20, 50, 100 |
|  | `every` | Count each period of this many years on its own | the whole corpus |
| `"combinations"` | `entries` | How many of the most frequent keywords are followed; `n` is then the combinations listed | 8 |
| `"timing"` | `min_freq` | The fewest appearances a keyword is shown with | 2 |
|  | `n_per_year` | How many keywords are shown for each median year | 5 |
|  | `median_years` | Only the keywords whose median year lies between these two | every median year |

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

Three columns of the data could describe what a paper is about:
`keywords`, `topics` and `concepts`. The analyses of this chapter read
`keywords`, the field that bibliometrix calls `DE`. In data from
OpenAlex these are the keywords that OpenAlex assigns to a paper from
its text, not the keywords its authors chose: OpenAlex does not hold
author keywords. The `topics` are OpenAlex’s broader classification, a
few labels per paper, which `column = "topics"` would count in place of
the keywords; the older `concepts` of OpenAlex are empty in this data.
The completeness of the fields shows which of them can be read.

\
`completeness`` ``<-`` `[`data_completeness`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md)`(``ct``)`\
`#> data_completeness: 36 fields of 760 papers; 3 of the 15 key fields of bibliometrix are not in the data`\
`completeness`

**Completeness of 36 fields, 760 papers**

| field | tag | papers | missing | percent_missing | rating |
|:---|:---|---:|---:|---:|:---|
| authors | AU | 760 | 0 | 0 | Excellent |
| authors_raw |  | 760 | 0 | 0 | Excellent |
| cited_by_count | TC | 760 | 0 | 0 | Excellent |
| database | DB | 760 | 0 | 0 | Excellent |
| id |  | 760 | 0 | 0 | Excellent |
| journal | SO | 760 | 0 | 0 | Excellent |
| keywords | DE | 760 | 0 | 0 | Excellent |
| language | LA | 760 | 0 | 0 | Excellent |
| open_access |  | 760 | 0 | 0 | Excellent |
| publication_date |  | 760 | 0 | 0 | Excellent |
| source_id | UT | 760 | 0 | 0 | Excellent |
| title | TI | 760 | 0 | 0 | Excellent |
| topics |  | 760 | 0 | 0 | Excellent |
| type | DT | 760 | 0 | 0 | Excellent |
| year | PY | 760 | 0 | 0 | Excellent |
| addresses | C1 | 760 | 1 | 0.132 | Good |
| author_ids |  | 760 | 3 | 0.395 | Good |
| doi | DI | 760 | 3 | 0.395 | Good |
| abstract | AB | 760 | 7 | 0.921 | Good |
| corresponding_country | AU1_CO | 760 | 9 | 1.18 | Good |
| country | AU_CO | 760 | 9 | 1.18 | Good |
| country_codes |  | 760 | 9 | 1.18 | Good |
| institutions | AU_UN | 760 | 9 | 1.18 | Good |
| page_end |  | 760 | 14 | 1.84 | Good |
| page_start |  | 760 | 14 | 1.84 | Good |
| references | CR | 760 | 15 | 1.97 | Good |
| references_raw |  | 760 | 15 | 1.97 | Good |
| orcids |  | 760 | 33 | 4.34 | Good |
| funding_details |  | 760 | 452 | 59.47 | Critical |
| issn |  | 760 | 563 | 74.08 | Critical |
| corresponding_authors |  | 760 | 567 | 74.61 | Critical |
| volume |  | 760 | 575 | 75.66 | Critical |
| issue |  | 760 | 578 | 76.05 | Critical |
| concepts |  | 760 | 760 | 100 | Completely missing |
| pmid |  | 760 | 760 | 100 | Completely missing |
| reference_count |  | 760 | 760 | 100 | Completely missing |

**key_fields**

| tag | field | description | missing | percent_missing | rating |
|:---|:---|:---|---:|---:|:---|
| AU | authors | Author | 0 | 0 | Excellent |
| DT | type | Document Type | 0 | 0 | Excellent |
| SO | journal | Journal | 0 | 0 | Excellent |
| DE | keywords | Keywords | 0 | 0 | Excellent |
| LA | language | Language | 0 | 0 | Excellent |
| PY | year | Publication Year | 0 | 0 | Excellent |
| TI | title | Title | 0 | 0 | Excellent |
| TC | cited_by_count | Total Citation | 0 | 0 | Excellent |
| C1 | addresses | Affiliation | 1 | 0.132 | Good |
| DI | doi | DOI | 3 | 0.395 | Good |
| AB | abstract | Abstract | 7 | 0.921 | Good |
| CR | references | Cited References | 15 | 1.97 | Good |
| RP | correspondence | Corresponding Author | 760 | 100 | Completely missing |
| ID | keywords_plus | Keywords Plus | 760 | 100 | Completely missing |
| WC | WC | Science Categories | 760 | 100 | Completely missing |

Every one of the 760 papers has keywords, and the Keywords Plus of Web
of Science (`ID`) are completely missing, as they are in any data from
OpenAlex, so `plus = TRUE` cannot be used here. Because OpenAlex assigns
the keywords, they are complete and spelled consistently, but they are
the choices of an algorithm. Spellings that differ only in capitals are
counted as one keyword; other variants (singular and plural, a term and
its abbreviation) were not merged.

The search term of the corpus is itself a keyword, and nearly every
paper carries it.

\
`searched`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``5``, current_year ``=`` ``2026``)`\
`searched`

**Keywords: 5 of 2,286**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | computational thinking | 731 | 96.18 | 2007 | 2026 | 19 | 1,701 | 21,605 | 29.56 | 13.41 | 71 | 11.98 | 11.98 |
| 2 | programming education | 129 | 16.97 | 2010 | 2026 | 16 | 338 | 4,522 | 35.05 | 11.63 | 32 | 2.11 | 14.09 |
| 3 | teacher professional development | 118 | 15.53 | 2010 | 2026 | 16 | 376 | 4,049 | 34.31 | 16.10 | 31 | 1.93 | 16.02 |
| 4 | computer science education | 112 | 14.74 | 2009 | 2026 | 18 | 329 | 3,061 | 27.33 | 12.50 | 29 | 1.84 | 17.86 |
| 5 | elementary school students | 61 | 8.03 | 2013 | 2026 | 14 | 142 | 1,737 | 28.48 | 16.39 | 17 | 1 | 18.86 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``searched``)`

![](keywords_files/figure-html/keywords-search-term-plot-1.png)

Computational thinking is a keyword of 731 papers, 96.2% of the corpus,
nearly six times as many as the next keyword. It says how the corpus was
chosen, not what its papers study, and it would lead every table and
figure below; every analysis that follows leaves it out with `remove`.

## Description

The description lists the keywords by the number of papers that carry
them, with the share of all the papers, the years in which each was
used, the authors who used it and the citations of its papers. It is the
frequency table with which a study of a field’s topics begins
(López-Pernas et al., 2023). The lines that begin `describe:` and
`frequencies:` are the messages of the analysis: they say that the
keyword named in `remove` was found and how many of its entries were
left out.

\
`used`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, remove ``=`` ``"computational thinking"``,`\
`                 current_year ``=`` ``2026``)`\
`#> describe: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> frequencies: remove: 1 of 1 values found in keywords; 731 entries left out`\
`used`

**Keywords: 15 of 2,285**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | programming education | 129 | 16.97 | 2010 | 2026 | 16 | 338 | 4,522 | 35.05 | 11.63 | 32 | 2.40 | 2.40 |
| 2 | teacher professional development | 118 | 15.53 | 2010 | 2026 | 16 | 376 | 4,049 | 34.31 | 16.10 | 31 | 2.20 | 4.60 |
| 3 | computer science education | 112 | 14.74 | 2009 | 2026 | 18 | 329 | 3,061 | 27.33 | 12.50 | 29 | 2.08 | 6.68 |
| 4 | elementary school students | 61 | 8.03 | 2013 | 2026 | 14 | 142 | 1,737 | 28.48 | 16.39 | 17 | 1.14 | 7.82 |
| 5 | Scratch | 48 | 6.32 | 2010 | 2026 | 14 | 136 | 1,848 | 38.50 | 6.25 | 20 | 0.894 | 8.71 |
| 6 | abstraction | 47 | 6.18 | 2009 | 2026 | 15 | 155 | 1,777 | 37.81 | 6.38 | 18 | 0.875 | 9.59 |
| 6 | block-based programming | 47 | 6.18 | 2015 | 2026 | 12 | 148 | 951 | 20.23 | 23.40 | 16 | 0.875 | 10.46 |
| 6 | junior high school students | 47 | 6.18 | 2010 | 2026 | 16 | 155 | 2,734 | 58.17 | 8.51 | 21 | 0.875 | 11.34 |
| 9 | algorithmic thinking | 44 | 5.79 | 2013 | 2026 | 13 | 146 | 1,314 | 29.86 | 20.45 | 17 | 0.819 | 12.16 |
| 10 | K-12 education | 42 | 5.53 | 2012 | 2026 | 14 | 149 | 2,125 | 50.60 | 7.14 | 16 | 0.782 | 12.94 |
| 11 | problem solving | 39 | 5.13 | 2010 | 2026 | 14 | 111 | 949 | 24.33 | 15.38 | 14 | 0.726 | 13.66 |
| 12 | assessment of computational thinking | 38 | 5 | 2010 | 2026 | 14 | 138 | 1,971 | 51.87 | 5.26 | 19 | 0.707 | 14.37 |
| 12 | computing education | 38 | 5 | 2009 | 2026 | 15 | 106 | 1,841 | 48.45 | 7.89 | 15 | 0.707 | 15.08 |
| 12 | decomposition | 38 | 5 | 2015 | 2026 | 11 | 127 | 1,399 | 36.82 | 7.89 | 15 | 0.707 | 15.79 |
| 15 | high school students | 35 | 4.61 | 2012 | 2026 | 12 | 114 | 507 | 14.49 | 14.29 | 14 | 0.652 | 16.44 |

Without the search term, the 760 papers carry 2,285 distinct keywords.
Three stand apart: programming education (129 papers, 16.97% of the
corpus), teacher professional development (118, 15.53%) and computer
science education (112, 14.74%). The next, elementary school students,
is on 61 papers, and the other keywords of the first fifteen on 35 to 48
each; together the fifteen hold 16.44% of all the appearances of
keywords. The list reads as the agenda of the topic: programming as its
vehicle (Scratch, block-based programming), the components of
computational thinking (abstraction, algorithmic thinking,
decomposition, problem solving), the school levels where it is taught,
the teachers who teach it, and its assessment. The citations differ more
than the counts: 58.17 per paper for junior high school students, 51.87
for assessment of computational thinking and 50.60 for K-12 education,
against 20.23 for block-based programming, a keyword first used in 2015
whose papers have had less time to be cited and of which 23.40% are
uncited.

The figure writes a keyword in lower case in title case, so that
“programming education” reads as Programming Education, and keeps the
capitals of one written with them, such as K-12;
`plot(used, case = "asis")` writes them all as OpenAlex does.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``used``)`

![](keywords_files/figure-html/keywords-descriptives-plot-1.png)

## Trends

The use of each of the most frequent keywords is followed year by year
as the share of the year’s papers that carry it. A trend is tested with
the Mann-Kendall test (Mann, 1945) and sized with Sen’s (1968) slope in
percentage points a year; `serial_p` repeats the test after Hamed and
Rao’s (1998) correction for years that depend on each other, and the
odds ratio a year comes from a logistic regression of the papers that
carry the keyword on the year. The p-values are not adjusted for the
number of keywords. No paper of the corpus is from 2008, and the
correction needs every year to have papers, so the trends are read from
2009. `n = 10` follows the ten most frequent keywords, so that each has
a panel that can be read; the default is 20. The first table has one row
per keyword and year, of which 20 are printed; the second, `tests`, has
one row per keyword.

\
`trends`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, remove ``=`` ``"computational thinking"``,`\
`                   span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`#> trends: remove: 1 of 1 values found in keywords; 728 entries left out`\
`trends`

**The 10 most frequent keywords by year, 2009 to 2026**

| year | name                             | papers | percent | rank | citations_per_paper |
|-----:|:---------------------------------|-------:|--------:|-----:|--------------------:|
| 2009 | programming education            |      0 |       0 |      |                     |
| 2010 | programming education            |      2 |   11.76 |    2 |               80.50 |
| 2011 | programming education            |      0 |       0 |      |                     |
| 2012 | programming education            |      1 |    9.09 |    4 |                  42 |
| 2013 | programming education            |      2 |    7.69 |    4 |                 136 |
| 2014 | programming education            |      4 |      16 |    1 |               51.50 |
| 2015 | programming education            |      7 |   26.92 |    1 |              115.86 |
| 2016 | programming education            |      1 |    4.17 |    6 |                  36 |
| 2017 | programming education            |     13 |   32.50 |    1 |               69.23 |
| 2018 | programming education            |      9 |      20 |    2 |               26.44 |
| 2019 | programming education            |     13 |   18.31 |    1 |               43.08 |
| 2020 | programming education            |     17 |   24.29 |    1 |               18.29 |
| 2021 | programming education            |     12 |   16.67 |    2 |               17.17 |
| 2022 | programming education            |     12 |   19.67 |    2 |               16.08 |
| 2023 | programming education            |     15 |   22.73 |    1 |                7.27 |
| 2024 | programming education            |     12 |   18.18 |    1 |               38.08 |
| 2025 | programming education            |      5 |   10.64 |    3 |                   4 |
| 2026 | programming education            |      4 |    5.63 |    7 |                   0 |
| 2009 | teacher professional development |      0 |       0 |      |                     |
| 2010 | teacher professional development |      3 |   17.65 |    1 |              192.33 |

*20 of 180 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "trends") is the table.*

**tests**

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| programming education | 129 | 2009 | 2026 | 0 | 5.63 | 0.659 | -0.524 | 1.51 | 0.21 | 0.24 | no trend shown | 0.24 |  | 0.999 | 0.935 | 1.07 |
| elementary school students | 61 | 2009 | 2026 | 0 | 9.86 | 0.646 | 0.385 | 0.833 | 0.54 | 0.00229 | rising | 0.00229 | yes | 1.07 | 1.01 | 1.13 |
| teacher professional development | 118 | 2009 | 2026 | 0 | 19.72 | 0.594 | -0.101 | 1.07 | 0.296 | 0.0951 | no trend shown | 0.0951 |  | 1.04 | 0.991 | 1.09 |
| block-based programming | 47 | 2009 | 2026 | 0 | 9.86 | 0.491 | 0.246 | 0.833 | 0.559 | 0.00196 | rising | 0.00196 | yes | 1.10 | 1.02 | 1.20 |
| algorithmic thinking | 44 | 2009 | 2026 | 0 | 14.08 | 0.317 | 0 | 0.81 | 0.385 | 0.0318 | rising | 9.90e-05 | yes | 1.08 | 0.984 | 1.18 |
| K-12 education | 42 | 2009 | 2026 | 0 | 7.04 | 0.227 | -0.194 | 0.469 | 0.174 | 0.34 | no trend shown | 0.34 |  | 1.01 | 0.944 | 1.09 |
| Scratch | 48 | 2009 | 2026 | 0 | 4.23 | 0 | -0.583 | 0.613 | -0.00667 | 1 | no trend shown | 1 |  | 0.973 | 0.895 | 1.06 |
| abstraction | 47 | 2009 | 2026 | 12.50 | 8.45 | 0 | -0.583 | 0.485 | -0.0199 | 0.939 | no trend shown | 0.939 |  | 0.981 | 0.911 | 1.06 |
| junior high school students | 47 | 2009 | 2026 | 0 | 5.63 | -0.35 | -0.814 | 0.108 | -0.262 | 0.139 | no trend shown | 0.139 |  | 0.94 | 0.87 | 1.02 |
| computer science education | 112 | 2009 | 2026 | 37.50 | 5.63 | -0.793 | -1.70 | 0.0271 | -0.333 | 0.0574 | no trend shown | 0.0407 |  | 0.938 | 0.886 | 0.992 |

Of the ten keywords, three rise. Elementary school students gains 0.646
percentage points of the papers a year (95% interval 0.385 to 0.833; p =
0.00229), and block-based programming 0.491 (0.246 to 0.833; p =
0.00196); their odds ratios a year, 1.07 (1.01 to 1.13) and 1.10 (1.02
to 1.20), agree. Algorithmic thinking rises by 0.317 points a year (p =
0.0318), but its interval starts at 0 and the interval of its odds
ratio, 0.984 to 1.18, includes 1, so its rise is the weakest of the
three. All three hold after the correction for dependent years (`holds`
is yes). The two most frequent keywords, programming education and
teacher professional development, show no trend (p = 0.24 and 0.0951):
they are steady parts of the topic rather than rising ones. Computer
science education is on 37.50% of the papers of 2009 and 5.63% of those
of 2026; its Sen’s slope, -0.793 points a year (-1.70 to 0.0271; p =
0.0574), falls just short of a trend, while its odds ratio, 0.938 (0.886
to 0.992), says it declines. The figure draws the share of each year’s
papers that carry each keyword, the quantity that is tested;
`plot(trends)` without `measure` draws the papers.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"percent"``)`

![](keywords_files/figure-html/keywords-trends-plot-1.png)

The first years have few papers, so a test from 2009 rests partly on
shares of very small counts. The trends are tested again over every year
of the data, from 2007.

\
`trends_all_years`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, remove ``=`` ``"computational thinking"``)`\
`#> trends: remove: 1 of 1 values found in keywords; 731 entries left out`\
`trends_all_years`

**The 10 most frequent keywords by year, 2007 to 2026**

| year | name                  | papers | percent | rank | citations_per_paper |
|-----:|:----------------------|-------:|--------:|-----:|--------------------:|
| 2007 | programming education |      0 |       0 |      |                     |
| 2008 | programming education |      0 |       0 |      |                     |
| 2009 | programming education |      0 |       0 |      |                     |
| 2010 | programming education |      2 |   11.76 |    2 |               80.50 |
| 2011 | programming education |      0 |       0 |      |                     |
| 2012 | programming education |      1 |    9.09 |    4 |                  42 |
| 2013 | programming education |      2 |    7.69 |    4 |                 136 |
| 2014 | programming education |      4 |      16 |    1 |               51.50 |
| 2015 | programming education |      7 |   26.92 |    1 |              115.86 |
| 2016 | programming education |      1 |    4.17 |    6 |                  36 |
| 2017 | programming education |     13 |   32.50 |    1 |               69.23 |
| 2018 | programming education |      9 |      20 |    2 |               26.44 |
| 2019 | programming education |     13 |   18.31 |    1 |               43.08 |
| 2020 | programming education |     17 |   24.29 |    1 |               18.29 |
| 2021 | programming education |     12 |   16.67 |    2 |               17.17 |
| 2022 | programming education |     12 |   19.67 |    2 |               16.08 |
| 2023 | programming education |     15 |   22.73 |    1 |                7.27 |
| 2024 | programming education |     12 |   18.18 |    1 |               38.08 |
| 2025 | programming education |      5 |   10.64 |    3 |                   4 |
| 2026 | programming education |      4 |    5.63 |    7 |                   0 |

*20 of 200 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "trends") is the table.*

**tests**

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| programming education | 129 | 2007 | 2026 | 0 | 5.63 | 0.747 | -0.082 | 1.53 | 0.283 | 0.0993 | no trend shown |  |  | 1.00 | 0.94 | 1.07 |
| teacher professional development | 118 | 2007 | 2026 | 0 | 19.72 | 0.649 | 0.0371 | 1.17 | 0.361 | 0.0353 | rising |  |  | 1.04 | 0.995 | 1.09 |
| elementary school students | 61 | 2007 | 2026 | 0 | 9.86 | 0.616 | 0.402 | 0.805 | 0.573 | 8.91e-04 | rising |  |  | 1.07 | 1.02 | 1.13 |
| block-based programming | 47 | 2007 | 2026 | 0 | 9.86 | 0.463 | 0.246 | 0.758 | 0.583 | 9.27e-04 | rising |  |  | 1.11 | 1.02 | 1.20 |
| algorithmic thinking | 44 | 2007 | 2026 | 0 | 14.08 | 0.317 | 0 | 0.744 | 0.429 | 0.014 | rising |  |  | 1.08 | 0.989 | 1.18 |
| K-12 education | 42 | 2007 | 2026 | 0 | 7.04 | 0.266 | -0.0631 | 0.469 | 0.242 | 0.168 | no trend shown |  |  | 1.02 | 0.949 | 1.09 |
| Scratch | 48 | 2007 | 2026 | 0 | 4.23 | 0.101 | -0.411 | 0.606 | 0.0783 | 0.671 | no trend shown |  |  | 0.977 | 0.901 | 1.06 |
| abstraction | 47 | 2007 | 2026 | 0 | 8.45 | 0.0689 | -0.405 | 0.491 | 0.0717 | 0.699 | no trend shown |  |  | 0.984 | 0.917 | 1.06 |
| junior high school students | 47 | 2007 | 2026 | 0 | 5.63 | -0.227 | -0.748 | 0.297 | -0.142 | 0.42 | no trend shown |  |  | 0.944 | 0.877 | 1.02 |
| computer science education | 112 | 2007 | 2026 | 0 | 5.63 | -0.462 | -1.44 | 0.414 | -0.193 | 0.267 | no trend shown |  |  | 0.943 | 0.892 | 0.996 |

The correction for serial dependence (Hamed and Rao) was not computed
for these trends: a year in the span has no value. `span` over years
that all have one gives it.

Over every year, the three rises stand (p = 8.91e-04, 9.27e-04 and
0.014), and teacher professional development is called rising as well
(0.649 points a year, 0.0371 to 1.17; p = 0.0353). Its verdict depends
on whether the three papers of 2007 are in the series, so it is not a
finding to build on. Computer science education moves away from a trend
(p = 0.267). With a year without papers in the series, the correction
for dependent years was not computed, so `serial_p` and `holds` are
empty in this table: it could not be worked out, which is not the same
as a trend that failed it.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends_all_years``, measure ``=`` ``"percent"``)`

![](keywords_files/figure-html/keywords-trends-all-plot-1.png)

## Distribution

The distribution counts how many keywords are carried by one paper, by
two papers, and so on. It shows how many keywords the field uses once
and how few it uses often.

\
`spread`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"distribution"``, remove ``=`` ``"computational thinking"``)`\
`#> distribution: remove: 1 of 1 values found in keywords; 731 entries left out`\
`spread`

**Papers per entry of keywords: 2,285 entries, mean 2.35, median 1,
maximum 129**

| value | count | percent | cumulative_percent |
|------:|------:|--------:|-------------------:|
|     1 | 1,639 |   71.73 |              71.73 |
|     2 |   278 |   12.17 |              83.89 |
|     3 |   107 |    4.68 |              88.58 |
|     4 |    69 |    3.02 |              91.60 |
|     5 |    48 |    2.10 |              93.70 |
|     6 |    24 |    1.05 |              94.75 |
|     7 |    22 |   0.963 |              95.71 |
|     8 |    17 |   0.744 |              96.46 |
|     9 |    14 |   0.613 |              97.07 |
|    10 |     4 |   0.175 |              97.24 |
|    11 |     7 |   0.306 |              97.55 |
|    12 |     6 |   0.263 |              97.81 |
|    13 |     5 |   0.219 |              98.03 |
|    14 |     5 |   0.219 |              98.25 |
|    15 |     2 |  0.0875 |              98.34 |
|    16 |     2 |  0.0875 |              98.42 |
|    17 |     1 |  0.0438 |              98.47 |
|    18 |     3 |   0.131 |              98.60 |
|    19 |     1 |  0.0438 |              98.64 |
|    21 |     3 |   0.131 |              98.77 |
|    22 |     1 |  0.0438 |              98.82 |
|    26 |     4 |   0.175 |              98.99 |
|    27 |     5 |   0.219 |              99.21 |
|    29 |     1 |  0.0438 |              99.26 |
|    33 |     1 |  0.0438 |              99.30 |
|    35 |     2 |  0.0875 |              99.39 |
|    38 |     3 |   0.131 |              99.52 |
|    39 |     1 |  0.0438 |              99.56 |
|    42 |     1 |  0.0438 |              99.61 |
|    44 |     1 |  0.0438 |              99.65 |
|    47 |     3 |   0.131 |              99.78 |
|    48 |     1 |  0.0438 |              99.82 |
|    61 |     1 |  0.0438 |              99.87 |
|   112 |     1 |  0.0438 |              99.91 |
|   118 |     1 |  0.0438 |              99.96 |
|   129 |     1 |  0.0438 |                100 |

**summary**

| measure | value |
|:--------|------:|
| n       | 2,285 |
| mean    |  2.35 |
| sd      |  5.99 |
| median  |     1 |
| q25     |     1 |
| q75     |     2 |
| p90     |     4 |
| p99     | 26.16 |
| max     |   129 |

Of the 2,285 keywords, 1,639 (71.73%) are on one paper and 278 (12.17%)
on two; 93.70% are on five papers or fewer. The mean is 2.35 papers a
keyword, the median 1 and the 99th percentile 26.16, while the most
frequent keyword is on 129. The vocabulary is a long tail of keywords
used once around a small core used often. The figure draws the smallest
values, those that hold up to 99% of the keywords, so that the bulk can
be read, and its caption says what is not drawn: 23 of the 2,285
keywords, on 27 to 129 papers each. The table holds them.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](keywords_files/figure-html/keywords-distribution-plot-1.png)

## Concentration

The concentration measures how unequally the appearances are shared
among the keywords: the Gini coefficient (Gini, 1912), twice the area
between the Lorenz curve (Lorenz, 1905) and the line of equal shares;
the Herfindahl-Hirschman index (`hhi`), the sum of the squared shares,
and its inverse, the number of equally used keywords that would give the
same index (`effective_entries`); the share of the appearances held by
the top 1%, 5% and 10% of the keywords; and the fewest keywords that
hold half of the appearances.

\
`concentrated`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"concentration"``, remove ``=`` ``"computational thinking"``)`\
`#> concentration: remove: 1 of 1 values found in keywords; 731 entries left out`\
`concentrated`

**Concentration of keywords: 2,285 entries, 5,372 appearances**

| measure                  |   value |
|:-------------------------|--------:|
| entries                  |   2,285 |
| papers                   |   5,372 |
| gini                     |   0.514 |
| hhi                      | 0.00328 |
| effective_entries        |  305.21 |
| top_1_percent_share      |   20.76 |
| top_5_percent_share      |   40.23 |
| top_10_percent_share     |   50.78 |
| entries_for_half         |     219 |
| percent_entries_for_half |    9.58 |

The Gini coefficient of the keywords is 0.514. The top 1% of the
keywords hold 20.76% of the 5,372 appearances, the top 5% hold 40.23%
and the top 10% hold 50.78%; half of the appearances fall on 219
keywords, 9.58% of them. The appearances are spread as evenly as among
305.21 equally used keywords. The straight first part of the Lorenz
curve is the keywords used once: they are most of the keywords but hold
the smallest part of the appearances. The vocabulary is moderately
concentrated: a core of a few hundred keywords carries half of what the
field says about itself.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``concentrated``)`

![](keywords_files/figure-html/keywords-concentration-plot-1.png)

## Thresholds

The thresholds count the keywords that reach at least 1, 2, 5, 10, 20,
50 and 100 papers, and the share of all the appearances that those
keywords hold. They say how many keywords a study can follow once it
sets a minimum frequency, as maps of co-occurring keywords do.

\
`reached`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"thresholds"``, remove ``=`` ``"computational thinking"``)`\
`#> thresholds: remove: 1 of 1 values found in keywords; 731 entries left out`\
`reached`

**Keywords with at least n papers: 2,285 entries, 5,372 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |   2,285 |             100 |  5,372 |           100 |
|          2 |     646 |           28.27 |  3,733 |         69.49 |
|          5 |     192 |            8.40 |  2,580 |         48.03 |
|         10 |      67 |            2.93 |  1,780 |         33.13 |
|         20 |      31 |            1.36 |  1,304 |         24.27 |
|         50 |       4 |           0.175 |    420 |          7.82 |
|        100 |       3 |           0.131 |    359 |          6.68 |

646 keywords (28.27%) are on two papers or more, and they hold 69.49% of
the appearances; 192 (8.40%) are on five or more and hold 48.03%; 67
(2.93%) are on ten or more and hold 33.13%. Only four keywords reach 50
papers and three reach 100. A map of keywords with at least ten papers
would therefore show 67 keywords and a third of what the papers say; one
with at least five, 192 keywords and nearly half.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``reached``)`

![](keywords_files/figure-html/keywords-thresholds-plot-1.png)

## Combinations

The combinations follow the eight most frequent keywords and count the
papers that carry each set of them: a paper is counted once, in the set
of the followed keywords it carries, whatever other keywords it has. The
figure is an UpSet plot (Lex et al., 2014): the bars are the papers of
each combination, and the dots below name its keywords.

\
`combined`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"combinations"``, n ``=`` ``15``, remove ``=`` ``"computational thinking"``)`\
`#> combinations: remove: 1 of 1 values found in keywords; 731 entries left out`\
`combined`

**Combinations of the 8 most frequent keywords: 15 of 47, in 447
papers**

| rank | combination | entries | papers | percent_papers |
|---:|:---|---:|---:|---:|
| 1 | teacher professional development | 1 | 73 | 9.61 |
| 2 | computer science education | 1 | 66 | 8.68 |
| 3 | programming education | 1 | 57 | 7.50 |
| 4 | abstraction | 1 | 26 | 3.42 |
| 5 | elementary school students | 1 | 24 | 3.16 |
| 5 | block-based programming | 1 | 24 | 3.16 |
| 7 | junior high school students | 1 | 22 | 2.89 |
| 8 | Scratch | 1 | 16 | 2.11 |
| 8 | teacher professional development + computer science education | 2 | 16 | 2.11 |
| 10 | programming education + elementary school students | 2 | 12 | 1.58 |
| 10 | programming education + Scratch | 2 | 12 | 1.58 |
| 12 | programming education + teacher professional development | 2 | 9 | 1.18 |
| 12 | programming education + junior high school students | 2 | 9 | 1.18 |
| 14 | computer science education + elementary school students | 2 | 7 | 0.921 |
| 15 | programming education + computer science education | 2 | 5 | 0.658 |

Of the 760 papers, 447 carry at least one of the eight keywords, in 47
combinations. Most carry one of them alone: teacher professional
development alone is on 73 papers (9.61%), computer science education
alone on 66 (8.68%) and programming education alone on 57 (7.50%). The
most frequent pair is teacher professional development with computer
science education, on 16 papers (2.11%), followed by programming
education with elementary school students and with Scratch, 12 papers
each. No set of three keywords is among the fifteen. The leading
keywords seldom meet on one paper: they mark separate strands of the
topic (the teachers, the curriculum, programming, the school levels)
more than one shared agenda.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``combined``)`

![](keywords_files/figure-html/keywords-combinations-plot-1.png)

## Timing

The timing places each keyword in time by the quartiles of the years of
its papers: the median year says when it was used most, and the first
and third quartiles how long its use lasted. Of the keywords used at
least twice, the five most frequent of each median year are kept, and of
these the `n` most frequent.

\
`timed`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"timing"``, n ``=`` ``15``, remove ``=`` ``"computational thinking"``)`\
`#> trend_topics: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> trend_topics: 15 of 2,285 terms shown; left out: 2,195 beyond n_per_year = 5 in their median year, 12 below min_freq = 2, 0 outside median_years 2009 to 2026, 63 beyond n = 15`\
`timed`

**Trend topics of keywords: 15 terms, median years 2018 to 2022**

| term | frequency | year_q1 | year_median | year_q3 | rank |
|:---|---:|---:|---:|---:|---:|
| curriculum development | 29 | 2015 | 2018 | 2020 | 1 |
| computer science education | 112 | 2016 | 2019 | 2023 | 1 |
| programming education | 129 | 2018 | 2020 | 2023 | 1 |
| Scratch | 48 | 2018 | 2020 | 2022 | 2 |
| abstraction | 47 | 2018 | 2020 | 2022 | 3 |
| junior high school students | 47 | 2016 | 2020 | 2022 | 4 |
| K-12 education | 42 | 2018 | 2020 | 2024 | 5 |
| teacher professional development | 118 | 2018 | 2021 | 2024 | 1 |
| elementary school students | 61 | 2019 | 2021 | 2024 | 2 |
| algorithmic thinking | 44 | 2019 | 2021 | 2025 | 3 |
| assessment of computational thinking | 38 | 2017 | 2021 | 2023 | 4 |
| high school students | 35 | 2019 | 2021 | 2023 | 5 |
| block-based programming | 47 | 2020 | 2022 | 2024 | 1 |
| problem solving | 39 | 2018 | 2022 | 2023 | 2 |
| decomposition | 38 | 2019 | 2022 | 2025 | 3 |

**terms**

| term | frequency | year_q1 | year_median | year_q3 | rank | status |
|:---|---:|---:|---:|---:|---:|:---|
| bioinformatics education | 1 | 2009 | 2009 | 2009 | 1 | below_min_freq |
| capstone course | 1 | 2009 | 2009 | 2009 | 2 | below_min_freq |
| computer laboratory exercises | 1 | 2009 | 2009 | 2009 | 3 | below_min_freq |
| distributed expertise | 1 | 2009 | 2009 | 2009 | 4 | below_min_freq |
| interdisciplinary course design | 1 | 2009 | 2009 | 2009 | 5 | below_min_freq |
| peer-assisted learning | 1 | 2009 | 2009 | 2009 | 6 | beyond_n_per_year |
| problem-driven learning | 1 | 2009 | 2009 | 2009 | 7 | beyond_n_per_year |
| shared expertise | 1 | 2009 | 2009 | 2009 | 8 | beyond_n_per_year |
| undergraduate biology education | 1 | 2009 | 2009 | 2009 | 9 | beyond_n_per_year |
| interdisciplinary research | 3 | 2010 | 2010 | 2016 | 1 | beyond_n |
| interactive journalism | 2 | 2010 | 2010 | 2011 | 2 | beyond_n |
| scientific simulation | 2 | 2010 | 2010 | 2010 | 3 | beyond_n |
| video games | 2 | 2009 | 2010 | 2012 | 4 | beyond_n |
| abstract concepts | 1 | 2010 | 2010 | 2010 | 5 | below_min_freq |
| asynchronous execution | 1 | 2010 | 2010 | 2010 | 6 | beyond_n_per_year |
| auxiliary variables | 1 | 2010 | 2010 | 2010 | 7 | beyond_n_per_year |
| ballistics | 1 | 2010 | 2010 | 2010 | 8 | beyond_n_per_year |
| cognitive difficulties | 1 | 2010 | 2010 | 2010 | 9 | beyond_n_per_year |
| college-bound students | 1 | 2010 | 2010 | 2010 | 10 | beyond_n_per_year |
| complexity theory | 1 | 2010 | 2010 | 2010 | 11 | beyond_n_per_year |

*20 of 2,285 rows shown; knitr::knit_print(x, n = "all") shows every
row, get_results(x, "terms") is the table.*

The fifteen keywords have median years from 2018 to 2022. Curriculum
development is the earliest, with its median in 2018 (quartiles 2015 and
2020), and computer science education follows in 2019 (2016 to 2023), in
line with its falling share. Block-based programming, problem solving
and decomposition are the latest, with medians in 2022; block-based
programming is used from 2020 to 2024 in its middle half, in line with
its rising trend. Every median lies between 2018 and 2022, so timing
separates these keywords by a few years only. The table `terms` gives
every keyword with the reason it is shown or left out.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](keywords_files/figure-html/keywords-timing-plot-1.png)

## The keywords in one call

The analyses above are also run together:
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
with `analysis = "all"` runs every one and returns them in one result.
Given several analyses,
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
passes `n`, `span` and `remove` to each of them, so the search term is
left out of all seven here, and each lists or follows ten keywords.

\
`whole`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``, remove ``=`` ``"computational thinking"``)`\
`#> describe: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> frequencies: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> trends: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> distribution: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> concentration: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> thresholds: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> combinations: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> trend_topics: remove: 1 of 1 values found in keywords; 731 entries left out`\
`#> trend_topics: 10 of 2,285 terms shown; left out: 2,195 beyond n_per_year = 5 in their median year, 12 below min_freq = 2, 0 outside median_years 2009 to 2026, 68 beyond n = 10`\
`whole`\
`#> keywords(): 7 analyses`\
`#>   descriptives   10 rows`\
`#>   trends         200 rows`\
`#>   distribution   36 rows`\
`#>   concentration  10 rows`\
`#>   thresholds     7 rows`\
`#>   combinations   10 rows`\
`#>   timing         10 rows`\
`#> Take a table with get_results(x, analysis = "descriptives")`

The figures of all the analyses together:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](keywords_files/figure-html/keywords-all-plot-1.png)![](keywords_files/figure-html/keywords-all-plot-2.png)![](keywords_files/figure-html/keywords-all-plot-3.png)![](keywords_files/figure-html/keywords-all-plot-4.png)![](keywords_files/figure-html/keywords-all-plot-5.png)![](keywords_files/figure-html/keywords-all-plot-6.png)![](keywords_files/figure-html/keywords-all-plot-7.png)

## Every table and figure of the keywords

Every table and every figure of the keywords is taken from the one
result of
[`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
in the same way.

\
`# Run: keywords(data, analysis = )`\
`whole`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``)``                                       ``# the two core analyses`\
`whole`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``)``             ``# every analysis; n, span and remove go to each`\
`used`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, remove ``=`` ``"computational thinking"``)`\
`whole`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, plot ``=`` ``TRUE``)``                          ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                          ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"descriptives"``)``               ``# one row per keyword: papers, years, authors, citations`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``)``                     ``# one row per keyword and year: papers, share, rank`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"tests"``)``    ``# one row per keyword: Sen's slope, Mann-Kendall test, odds ratio`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``)``               ``# keywords with 1, 2, ... papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``, table ``=`` ``"summary"``)``  ``# mean, median and quantiles of papers per keyword`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"concentration"``)``              ``# Gini, HHI, top shares, keywords for half`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"thresholds"``)``                 ``# keywords with at least 1, 2, 5, ... papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"combinations"``)``               ``# papers of each combination of the leading keywords`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``)``                     ``# quartiles of the years of each keyword shown`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``, table ``=`` ``"terms"``)``    ``# every keyword, with why it is shown or not`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                 ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``)``                      ``# papers per keyword, as bars`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``)``                            ``# one panel per keyword, papers per year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"percent"``)``                           ``# one panel per keyword, share of the year's papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"distribution"``)``                      ``# keywords by their number of papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"concentration"``)``                     ``# the Lorenz curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"thresholds"``)``                        ``# shares of keywords and appearances by threshold`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"combinations"``)``                      ``# the UpSet plot`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"timing"``)``                            ``# quartiles of the years of each keyword`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``used``, case ``=`` ``"asis"``)``                                   ``# keywords as written, not in title case`

## References

Apiola, M., López-Pernas, S., & Saqr, M. (2023). The evolving themes of
computing education research: Trends, topic models, and emerging
research. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past,
present and future of computing education research: A global
perspective* (pp. 151–169). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_8>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Gini, C. (1912). *Variabilità e mutabilità*. Tipografia di Paolo
Cuppini.

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

Lex, A., Gehlenborg, N., Strobelt, H., Vuillemot, R., & Pfister, H.
(2014). UpSet: Visualization of intersecting sets. *IEEE Transactions on
Visualization and Computer Graphics, 20*(12), 1983–1992.
<https://doi.org/10.1109/TVCG.2014.2346248>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Lorenz, M. O. (1905). Methods of measuring the concentration of wealth.
*Publications of the American Statistical Association, 9*(70), 209–219.
<https://doi.org/10.1080/15225437.1905.10503443>

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts.
<https://doi.org/10.48550/arXiv.2205.01833>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>
