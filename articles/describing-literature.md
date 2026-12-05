# Describing a field

A field is first described as a whole: how large it is, what it is made
of, how its output is spread over the years and how fast it grows. These
descriptions form the first part of a bibliometric study and precede the
study of its sources, authors, keywords and citations, each of which has
a chapter of its own. The growth of a literature is described by an
exponential rate and its doubling time, the measures with which Price
(1963) described the growth of science and Bornmann and Mutz (2015)
estimated its long-run rates; a logistic curve describes growth that
slows towards a ceiling (Meyer et al., 1999).

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, as applied to
computing education research (Apiola et al., 2022; Apiola et al., 2023)
and to other fields (Saqr et al., 2022; Bobrowicz et al., 2024). Its
data follow the scientometric study of computational thinking by Saqr,
Ng, Oyelere and Tedre (2021). The description of the field as a whole is
where such a study begins.

Everything in this chapter is one subject, the field, and is run in one
way:
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
with the data runs the core analyses of the field, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``)``                          ``# the core analyses of the field, together`\
`grown`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``)``     ``# one analysis of the field`\
`grown``                                       ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``grown``)``                                 ``# its figure`

The arguments of
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default), `"all"`, or one or more of `"descriptives"`, `"production"`, `"growth"`, `"trends"`, `"lifecycle"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last year read, as `c(2013, 2025)` | every year |
|  | `n` | The rows of a long table that are printed; `Inf` for all | 20 |
| `"descriptives"` | `current_year` | The year that ages and citations per year are counted to | this year |
|  | `references` | Whether the cited references are counted (the slow part) | `TRUE` |
|  | `every` | Describe each period of this many years on its own | the whole corpus |
| `"production"` | none beside `span` |  |  |
| `"growth"` | `drop_last` | Leave the last year out of the fit, as an incomplete year | `FALSE` |
|  | `conf_level` | The level of the intervals | 0.95 |
| `"lifecycle"` | `drop_last` | Leave the last year out of the fit | `FALSE` |
|  | `forecast` | The years after the last that the fitted curve is drawn to | 0 |
|  | `conf_level` | The level of the intervals | 0.95 |
| `"trends"` | `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
|  | `adjust` | An adjustment of the p-values for the number of indicators, if wanted | `"none"` |
|  | `recent` | The age up to which a reference is recent, for Price’s index | 5 |
|  | `references` | Whether the cited references are read (the slow part) | `TRUE` |
|  | `min_papers` | The papers a year needs to be among the years tested | 1 |
|  | `sample_papers` | The number of papers the rarefied count of keywords is for | the smallest year |

## Data and corpus

The data are `computational_thinking`, the bibliography that ships with
the package: the papers with “computational thinking” in their title or
abstract published in the venues dedicated to computing education
research (SIGCSE, ITiCSE, ICER, Koli Calling, WiPSCE, the Australasian
Computing Education Conference, CompEd, ACM Transactions on Computing
Education, Computer Science Education, Informatics in Education and the
International Journal of Computer Science Education in Schools). It
follows the study of Saqr et al. (2021) and was taken from OpenAlex
(Priem et al., 2022) on 3 December 2026 and read by
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md);
editorials, abstracts of talks and the front matter of proceedings were
left out. The script that builds it is
`data-raw/computational_thinking.R` in the source of the package.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

The data is used as it ships. OpenAlex gives the country of each
author’s institution, so the countries are already in the data, and
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md),
which reads countries from addresses as written, is not needed: run on
this data it finds fewer countries than OpenAlex gives. The data has
limits. Authors are identified by name as recorded, and names were not
disambiguated. The keywords are those OpenAlex assigns to a paper, not
those its authors chose, although the description below calls them
author keywords. The citation counts are those of the day the data was
taken, and the year 2026 ends a month after it, so its papers are
nearly, but not certainly, all in.

## Description

The composition of the corpus is described by its size and time span,
its sources and document types, its authors and their teams, the
countries of the authors, its keywords, its citations and references,
and the completeness of each field. Ages and citations per year are
counted to 2026, the year the data was taken, so that the description
does not change with the year it is computed in.

\
`described`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"descriptives"``, current_year ``=`` ``2026``)`\
`described`

**760 papers, 2007 to 2026**

| section | measure | value | share |
|:---|:---|:---|:---|
| Corpus | Papers | 760 |  |
| Corpus | First year | 2007 |  |
| Corpus | Last year | 2026 |  |
| Corpus | Years with papers | 19 |  |
| Corpus | Median year | 2021 |  |
| Corpus | Peak year | 2021 |  |
| Corpus | Papers in the peak year | 72 | 9.5% |
| Corpus | Sources | 11 |  |
| Corpus | Type: Conference-paper | 559 | 73.6% |
| Corpus | Type: Article | 191 | 25.1% |
| Corpus | Type: Review | 10 | 1.3% |
| Growth | Papers per year, median | 33 |  |
| Growth | Papers per year, mean | 38 |  |
| Growth | Growth per year, % (95% CI 8.3 to 15.9) | 12.05 |  |
| Growth | Doubling time, years (95% CI 4.7 to 8.7) | 6.09 |  |
| Authors | Authors | 1,756 |  |
| Authors | Authors per paper, mean | 3.56 |  |
| Authors | Authors per paper, median | 3 |  |
| Authors | Largest team | 17 |  |
| Authors | Single-authored papers | 123 | 16.2% |
| Authors | Authors with one paper | 1,361 | 77.5% |
| Collaboration | Countries (of all authors) | 56 |  |
| Collaboration | Papers with a country | 751 | 98.8% |
| Collaboration | Papers with authors in several countries | 76 | 10.1% |
| Collaboration | Institutions | 516 |  |
| Content | Author keywords | 2,286 |  |
| Content | Author keywords per paper that has them, mean | 8.03 |  |
| Content | Papers without author keywords | 0 | 0.0% |
| Citations | Citations | 22,091 |  |
| Citations | Citations per paper, mean | 29.07 |  |
| Citations | Citations per paper, median | 9 |  |
| Citations | Citations per paper per year since publication, mean | 3.61 |  |
| Citations | Uncited papers | 108 | 14.2% |
| Citations | h-index of the corpus | 72 |  |
| Citations | Citations of the most cited 10% of papers | 13,112 | 59.4% |
| References | Cited references, distinct as written | 10,090 |  |
| References | Papers without references | 15 | 2.0% |
| Completeness | Papers with authors | 760 | 100.0% |
| Completeness | Papers with a year | 760 | 100.0% |
| Completeness | Papers with a source | 760 | 100.0% |
| Completeness | Papers with a title | 760 | 100.0% |
| Completeness | Papers with an abstract | 753 | 99.1% |
| Completeness | Papers with author keywords | 760 | 100.0% |
| Completeness | Papers with addresses | 759 | 99.9% |
| Completeness | Papers with a DOI | 757 | 99.6% |
| Completeness | Papers with references | 745 | 98.0% |
| Completeness | Papers with a citation count | 760 | 100.0% |

The 760 papers appeared in 11 venues from 2007 to 2026, in 19 years: no
paper is from 2008. Half of them were published in 2021 or later, and
2021 is the largest year, with 72 papers (9.5%). Conference papers are
73.6% of the corpus, articles 25.1% and reviews 1.3%, as fits a field
whose venues are mostly conferences. The papers have 1,756 authors, 3.56
per paper on average; 16.2% of the papers have one author, and 77.5% of
the authors have one paper, so most authors pass through the topic once.
The authors come from 56 countries, and 10.1% of the papers have authors
in several countries. The papers hold 22,091 citations, a mean of 29.07
and a median of 9 per paper; 14.2% are uncited, and the most cited tenth
of the papers hold 59.4% of all citations. The h-index of the corpus is
72. The fields are nearly complete: 99.1% of the papers have an
abstract, 99.6% a DOI and 98.0% a reference list; every paper has
keywords, because OpenAlex assigns them.

The figure of the description shows the last of these: the share of the
papers that hold each field.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](describing-literature_files/figure-html/field-descriptives-plot-1.png)

## Production

The production of the field is the number of its papers in each year,
with their share of all the papers and their mean citations.

\
`produced`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"production"``)`\
`produced`

**Annual production: 760 papers, 2007 to 2026**

| year | name      | papers | percent | rank | citations_per_paper |
|-----:|:----------|-------:|--------:|-----:|--------------------:|
| 2007 | documents |      3 |   0.395 |    1 |               78.33 |
| 2009 | documents |      8 |    1.05 |    1 |               60.12 |
| 2010 | documents |     17 |    2.24 |    1 |               66.12 |
| 2011 | documents |     11 |    1.45 |    1 |               98.91 |
| 2012 | documents |     11 |    1.45 |    1 |               74.82 |
| 2013 | documents |     26 |    3.42 |    1 |               53.85 |
| 2014 | documents |     25 |    3.29 |    1 |               66.72 |
| 2015 | documents |     26 |    3.42 |    1 |               71.54 |
| 2016 | documents |     24 |    3.16 |    1 |               47.42 |
| 2017 | documents |     40 |    5.26 |    1 |               49.17 |
| 2018 | documents |     45 |    5.92 |    1 |               34.58 |
| 2019 | documents |     71 |    9.34 |    1 |               36.44 |
| 2020 | documents |     70 |    9.21 |    1 |               25.11 |
| 2021 | documents |     72 |    9.47 |    1 |               21.92 |
| 2022 | documents |     61 |    8.03 |    1 |               10.39 |
| 2023 | documents |     66 |    8.68 |    1 |               17.41 |
| 2024 | documents |     66 |    8.68 |    1 |                  12 |
| 2025 | documents |     47 |    6.18 |    1 |                4.66 |
| 2026 | documents |     71 |    9.34 |    1 |               0.479 |

The field has 3 papers in 2007, none in 2008, and between 8 and 26 a
year from 2009 to 2016. The output rises to 40 in 2017 and 45 in 2018,
and reaches about 70 a year from 2019 to 2021 (71, 70 and 72). It has
not risen since: 61 to 66 papers a year from 2022 to 2024, 47 in 2025
and 71 in 2026. A fall in one year of a corpus of eleven venues can come
from the proceedings of one venue missing from OpenAlex in that year, so
the low count of 2025 is better checked venue by venue (the chapter on
sources) before it is read as a fall of the field. The mean citations of
a year’s papers fall from 98.9 for the papers of 2011 to 0.5 for those
of 2026, since recent papers have had less time to be cited.

The table has no row for 2008, the year without a paper; the figure
below shows the years that have papers.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``produced``)`

![](describing-literature_files/figure-html/field-production-plot-1.png)

## Growth

The growth of the literature is estimated by regressing the papers of
each year on the year with a log link,

``` math
\log E(n_t) = a + b\, t ,
```

where $`n_t`$ is the number of papers of year $`t`$, and estimates the
dispersion of the counts (quasi-Poisson; Wedderburn, 1974). The annual
growth rate and the doubling time follow from the slope $`b`$:

``` math
r = 100\,(e^{b} - 1), \qquad T_2 = \frac{\ln 2}{b} ,
```

with $`r`$ in percent a year and $`T_2`$ in years. Two simpler rates
stand beside them: the compound annual growth rate between the first and
the last year, and the mean of the year-to-year changes.

\
`grown`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``)`\
`grown`

**Growth of the production, 2007 to 2026**

| what | value | detail |
|:---|:---|:---|
| Papers | 760 | in 20 years, 2007 to 2026 |
| Growth per year | 12.1% | 95% CI 8.3% to 15.9%; fitted to every year: the rate to report |
| Doubling time | 6.1 years | 95% CI 4.7 years to 8.7 years |
| Compound annual growth (CAGR) | 18.1% | from the first and last year only: 2007 (3 papers) to 2026 (71 papers) |
| Mean of yearly changes | 14.4% | 95% CI -12.7% to 41.5%; unstable when a year has few papers |
| Overdispersion | 5.1 | 1 is Poisson scatter; above 1 the intervals widen |

**Papers per year, observed and fitted**

| year | papers | fitted |
|-----:|-------:|-------:|
| 2007 |      3 |     10 |
| 2008 |      0 |     12 |
| 2009 |      8 |     13 |
| 2010 |     17 |     15 |
| 2011 |     11 |     17 |
| 2012 |     11 |     19 |
| 2013 |     26 |     21 |
| 2014 |     25 |     23 |
| 2015 |     26 |     26 |
| 2016 |     24 |     29 |
| 2017 |     40 |     33 |
| 2018 |     45 |     37 |
| 2019 |     71 |     41 |
| 2020 |     70 |     46 |
| 2021 |     72 |     52 |
| 2022 |     61 |     58 |
| 2023 |     66 |     65 |
| 2024 |     66 |     73 |
| 2025 |     47 |     81 |
| 2026 |     71 |     91 |

The output grows by 12.1% a year (95% interval 8.3% to 15.9%) and
doubles every 6.1 years (4.7 to 8.7). The fit counts 2008 as a year with
no paper. The two simpler rates rest on single years: from 3 papers in
2007 to 71 in 2026, the compound rate is 18.1%, and the mean of the
yearly changes is 14.4% with an interval from -12.7% to 41.5%. The
exponential curve does not describe the shape of the growth. The counts
scatter 5.1 times more than Poisson counts would; they lie above the
fitted curve from 2017 to 2023 and below it from 2024 to 2026, where the
curve expects 91 papers in 2026 and the data has 71. The output grew
faster than exponential to 2019 and has not grown since.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``grown``)`

![](describing-literature_files/figure-html/field-growth-plot-1.png)

The last year of an export may be incomplete and pull the rate down, so
the fit is repeated without it.

\
`grown_without_last`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``, drop_last ``=`` ``TRUE``)`\
`grown_without_last`

**Growth of the production, 2007 to 2025**

| what | value | detail |
|:---|:---|:---|
| Papers | 689 | in 19 years, 2007 to 2025 |
| Growth per year | 13.0% | 95% CI 8.9% to 17.3%; fitted to every year: the rate to report |
| Doubling time | 5.7 years | 95% CI 4.3 years to 8.2 years |
| Compound annual growth (CAGR) | 16.5% | from the first and last year only: 2007 (3 papers) to 2025 (47 papers) |
| Mean of yearly changes | 12.3% | 95% CI -16.2% to 40.8%; unstable when a year has few papers |
| Overdispersion | 5.0 | 1 is Poisson scatter; above 1 the intervals widen |

**Papers per year, observed and fitted**

| year | papers | fitted |
|-----:|-------:|-------:|
| 2007 |      3 |     10 |
| 2008 |      0 |     11 |
| 2009 |      8 |     12 |
| 2010 |     17 |     14 |
| 2011 |     11 |     16 |
| 2012 |     11 |     18 |
| 2013 |     26 |     20 |
| 2014 |     25 |     23 |
| 2015 |     26 |     26 |
| 2016 |     24 |     29 |
| 2017 |     40 |     33 |
| 2018 |     45 |     37 |
| 2019 |     71 |     42 |
| 2020 |     70 |     48 |
| 2021 |     72 |     54 |
| 2022 |     61 |     61 |
| 2023 |     66 |     69 |
| 2024 |     66 |     78 |
| 2025 |     47 |     88 |

Without 2026 the rate is 13.0% a year (8.9% to 17.3%) and the doubling
time 5.7 years (4.3 to 8.2). The intervals with and without the last
year overlap almost entirely.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``grown_without_last``)`

![](describing-literature_files/figure-html/field-growth-drop-plot-1.png)

## Life cycle

Exponential growth cannot last. The life cycle of a field is described
by a logistic curve of its cumulative papers, which grows fastest at its
middle and levels off at a ceiling (Meyer et al., 1999). The curve has
three parameters: the ceiling $`K`$, the papers the field would reach in
all; the year of the peak, when the yearly output is largest; and the
time $`\Delta t`$ the field takes to grow from 10% to 90% of $`K`$.

\
`cycle`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``)`\
`cycle`

**Life cycle 2007 to 2026: K = 1026 papers, peak in 2022.4**

| parameter       | estimate | std_error | conf_low | conf_high |
|:----------------|---------:|----------:|---------:|----------:|
| K               | 1,025.77 |     90.55 |   851.46 |  1,235.78 |
| peak_year       |  2022.37 |     0.532 |  2021.24 |   2023.49 |
| delta_t         |    16.18 |      1.67 |    13.02 |     20.11 |
| peak_papers     |    69.65 |           |          |           |
| year_10_percent |  2014.28 |           |          |           |
| year_90_percent |  2030.46 |           |          |           |
| year_99_percent |  2039.28 |           |          |           |

**fit**

| measure      | value |
|:-------------|------:|
| converged    |     1 |
| iterations   |     0 |
| years        |    20 |
| peak_in_data |     1 |
| r_squared    | 0.909 |
| rmse         |  7.60 |
| aic          | 87.13 |
| bic          | 90.12 |

**fitted**

| year | papers | cumulative | fitted | fitted_cumulative |
|-----:|-------:|-----------:|-------:|------------------:|
| 2007 |      3 |          3 |   4.16 |             15.55 |
| 2008 |      0 |          3 |   5.41 |             20.31 |
| 2009 |      8 |         11 |   7.01 |             26.48 |
| 2010 |     17 |         28 |   9.05 |             34.47 |
| 2011 |     11 |         39 |  11.63 |             44.76 |
| 2012 |     11 |         50 |  14.85 |             57.93 |
| 2013 |     26 |         76 |  18.81 |             74.70 |
| 2014 |     25 |        101 |  23.60 |             95.83 |
| 2015 |     26 |        127 |  29.23 |            122.18 |
| 2016 |     24 |        151 |  35.65 |            154.56 |
| 2017 |     40 |        191 |  42.67 |            193.69 |
| 2018 |     45 |        236 |  49.93 |            239.99 |
| 2019 |     71 |        307 |  56.90 |            293.46 |
| 2020 |     70 |        377 |  62.93 |            353.48 |
| 2021 |     72 |        449 |  67.31 |            418.76 |
| 2022 |     61 |        510 |  69.48 |            487.36 |
| 2023 |     66 |        576 |  69.14 |            556.88 |
| 2024 |     66 |        642 |  66.34 |            624.82 |
| 2025 |     47 |        689 |  61.45 |            688.86 |
| 2026 |     71 |        760 |  55.11 |            747.24 |

The fitted ceiling is 1,026 papers (95% interval 851 to 1,236), of which
the 760 published so far are about three quarters. The peak of the
yearly output falls in 2022.4 (2021.2 to 2023.5) at about 70 papers a
year, and the field takes 16.2 years (13.0 to 20.1) from 10% to 90% of
the ceiling, which the curve places in 2014 and 2030. The curve explains
90.9% of the variance of the yearly counts. Here, unlike in a field
still growing, the peak lies inside the data: the curve says that the
output of these venues on computational thinking passed its peak around
2022. The ceiling is an extrapolation all the same, and a few more years
of data would move it.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cycle``)`

![](describing-literature_files/figure-html/field-lifecycle-plot-1.png)

## Trends

The yearly indicators of the field (its output, collaboration,
community, references, themes and openness) are each tested for a trend
with the Mann-Kendall test, and the change a year is Sen’s slope. They
are the subject of the chapter on the development of a field over time;
here they are run to show that they are one more analysis of the same
subject.

\
`trends`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``)`\
`#> field_status: 17,873 references in 745 papers; 10,088 distinct cited works (identity "work"); 396 references without a year; 0 that name no work (no letter but a year or a page); 69 keys held references with different DOIs (as parsed) and were split by DOI`\
`trends`

**Field status, 2007 to 2026: 21 indicators over 19 years; 14 rising, 4
falling, 3 with no trend shown**

Mann-Kendall test of each yearly series, p not adjusted for the number
of tests; a trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2007 | 2026 | change a year (95% interval) | p | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Output | Papers | 3 | 71 | +3.87 (2.88 to 4.83) | \< 0.001 | rising |
| Collaboration | Multi-authored papers, percent (degree of collaboration) | 2 of 3 (66.7%) | 59 of 71 (83.1%) | +0.714 (0 to 1.39) | 0.050 | rising |
| Collaboration | Authors per paper (collaborative index) | 2.00 | 3.49 | +0.0437 (-0.0096 to 0.0907) | 0.068 | no trend shown |
| Collaboration | Collaborative coefficient | 0.39 | 0.58 | +0.00649 (0.000671 to 0.013) | 0.041 | rising |
| Collaboration | Papers with authors in several countries, percent | 0 of 3 (0.0%) | 14 of 70 (20.0%) | +0.839 (0.481 to 1.26) | 0.001 | rising |
| Community | First-time authors, percent of the year's authors | 26 of 26 (100.0%), in 2009 | 168 of 240 (70.0%) | -1.59 (-2.34 to -0.53) | 0.003 | falling |
| References | References per paper | 6.67 | 35.13 | +1.54 (1.18 to 1.95) | \< 0.001 | rising |
| References | References of the last 5 years, percent (Price's index) | 70.0% | 39.3% | -1.4 (-2.01 to -0.918) | \< 0.001 | falling |
| References | Age of the references, mean, years | 3.70 | 9.68 | +0.215 (0.146 to 0.321) | \< 0.001 | rising |
| References | Age of the references, median, years | 2.00 | 7.00 | +0.167 (0 to 0.231) | \< 0.001 | rising |
| Themes | Distinct keywords (size of the vocabulary) | 10 | 408 | +21.3 (17.1 to 25.5) | \< 0.001 | rising |
| Themes | Keywords per paper | 4.00 | 8.65 | +0.121 (0.0588 to 0.212) | 0.001 | rising |
| Themes | Distinct keywords per paper | 3.33 | 5.75 | +0.0273 (-0.0388 to 0.11) | 0.506 | no trend shown |
| Themes | Distinct keywords expected in 3 papers (rarefied) | 10.00 | 23.76 | +0.362 (0.196 to 0.639) | \< 0.001 | rising |
| Themes | Keyword diversity: effective number (Hill 1, exp of Shannon's entropy) | 9.12 | 252.98 | +12.5 (10.4 to 14.3) | \< 0.001 | rising |
| Themes | Keyword diversity: effective number (Hill 2, inverse of Simpson's index) | 8.00 | 68.37 | +2.4 (1.88 to 3.06) | \< 0.001 | rising |
| Themes | Keyword evenness (Pielou's J) | 0.96 | 0.92 | -0.00194 (-0.00309 to -0.000768) | 0.003 | falling |
| Themes | Keywords shared with the year before (stability index) | 0.0862, in 2010 | 0.13 | +0.00381 (0.002 to 0.00657) | 0.002 | rising |
| Themes | New keywords, percent of the year's keywords | 85 of 95 (89.5%), in 2010 | 328 of 408 (80.4%) | -0.809 (-1.22 to -0.143) | 0.013 | falling |
| Openness | Open-access papers, percent | 0 of 3 (0.0%) | 64 of 71 (90.1%) | +4.66 (3.17 to 5.84) | \< 0.001 | rising |
| Openness | Papers acknowledging funding, percent | 0 of 3 (0.0%) | 23 of 71 (32.4%) | +0.829 (-0.57 to 2.35) | 0.332 | no trend shown |

The correction for serial dependence (Hamed and Rao) was not computed
for 15 of the trends: a year in the span has no value. `span` over years
that all have one gives it.

Of the 21 indicators, 14 rise, 4 fall and 3 show no trend between 2007
and 2026. The papers grow by 3.87 a year (Sen’s slope; 95% interval 2.88
to 4.83). The share of papers with authors in several countries rises
from none to 20.0%, the references per paper from 6.67 to 35.13, and the
open-access papers from none to 90.1%; the references of the last five
years fall from 70.0% to 39.3% of all references (Price’s index), so the
field cites an older literature as it ages. The authors per paper rise
from 2.00 to 3.49, but the rise is not shown (p = 0.068).

The line above the table, which begins `field_status:`, is the message
of the package on how the cited references were read for the indicators
of the references.

A trend that the test finds can be checked against the dependence of
successive years with the correction of Hamed and Rao (1998). A trend
that does not hold once that dependence is allowed for is marked “not
after the correction” in the table. The correction needs a value in
every year of the span, and this corpus has no paper in 2008, so, as the
line under the table says, it was not computed for 15 of the trends: for
them it could not be worked out, which is not the same as a trend that
failed it. No trend in the table is marked “not after the correction”.
Reading from 2009, with `span = c(2009, 2026)`, gives the correction for
every trend; the chapter on the development of a field does that.

Each indicator has a figure of its own, asked for by its name in
`measure`. The names are these.

| Section | Indicator | `measure` |
|----|----|----|
| Output | Papers | `"papers"` |
| Collaboration | Multi-authored papers, percent (degree of collaboration) | `"degree_of_collaboration"` |
| Collaboration | Authors per paper (collaborative index) | `"collaborative_index"` |
| Collaboration | Collaborative coefficient | `"collaborative_coefficient"` |
| Collaboration | Papers with authors in several countries, percent | `"international_collaboration"` |
| Community | First-time authors, percent of the year’s authors | `"first_time_authors"` |
| References | References per paper | `"references_per_paper"` |
| References | References of the last 5 years, percent (Price’s index) | `"price_index"` |
| References | Age of the references, mean, years | `"mean_reference_age"` |
| References | Age of the references, median, years | `"median_reference_age"` |
| Themes | Distinct keywords (size of the vocabulary) | `"keywords"` |
| Themes | Keywords per paper | `"keywords_per_paper"` |
| Themes | Distinct keywords per paper | `"distinct_keywords_per_paper"` |
| Themes | Distinct keywords expected in 3 papers (rarefied) | `"rarefied_keywords"` |
| Themes | Keyword diversity: effective number (Hill 1) | `"keyword_diversity"` |
| Themes | Keyword diversity: effective number (Hill 2) | `"keyword_diversity_2"` |
| Themes | Keyword evenness (Pielou’s J) | `"keyword_evenness"` |
| Themes | Keywords shared with the year before (stability index) | `"keyword_stability"` |
| Themes | New keywords, percent of the year’s keywords | `"new_keywords"` |
| Openness | Open-access papers, percent | `"open_access"` |
| Openness | Papers acknowledging funding, percent | `"funding_acknowledged"` |

One of them, the papers of each year:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"papers"``)`

![](describing-literature_files/figure-html/field-trends-plot-1.png)

## The field in one call

The analyses above are also run together:
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
with `analysis = "all"` runs every one and returns them in one result.

\
`whole`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"all"``)`\
`#> field_status: 17,873 references in 745 papers; 10,088 distinct cited works (identity "work"); 396 references without a year; 0 that name no work (no letter but a year or a page); 69 keys held references with different DOIs (as parsed) and were split by DOI`\
`whole`\
`#> field(): 5 analyses`\
`#>   descriptives   47 rows`\
`#>   production     19 rows`\
`#>   growth         7 rows`\
`#>   trends         21 rows`\
`#>   lifecycle      7 rows`\
`#> Take a table with get_results(x, analysis = "descriptives")`

The figures of all the analyses, one after the other (drawn taller here,
so that the panels of the trends can be read):

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](describing-literature_files/figure-html/field-plot-1.png)![](describing-literature_files/figure-html/field-plot-2.png)![](describing-literature_files/figure-html/field-plot-3.png)![](describing-literature_files/figure-html/field-plot-4.png)![](describing-literature_files/figure-html/field-plot-5.png)

## Every table and figure of the field

Every table and every figure of the field is taken from the one result
of
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
in the same way.

\
`# Run: field(data, analysis = )`\
`whole`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``)``                          ``# the four core analyses`\
`whole`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"all"``)``        ``# every analysis, the life cycle too`\
`grown`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``)``     ``# one analysis, with its own arguments`\
`whole`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, plot ``=`` ``TRUE``)``             ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = , measure = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                              ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"descriptives"``)``                   ``# the corpus: size, years, authors, citations, completeness`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"production"``)``                     ``# papers, share and citations of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"growth"``)``                         ``# growth rate, doubling time, compound and average rates`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"growth"``, table ``=`` ``"fitted"``)``       ``# papers and fitted papers of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``)``                         ``# one row per indicator: first, last, slope, test, trend`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"years"``)``        ``# one row per indicator and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"shares"``)``       ``# the counts behind the indicators that are shares`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, measure ``=`` ``"papers"``)``     ``# one indicator`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"lifecycle"``)``                      ``# the ceiling, the peak and the duration`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"lifecycle"``, table ``=`` ``"fit"``)``       ``# how well the curve fits`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"lifecycle"``, table ``=`` ``"fitted"``)``    ``# papers and fitted papers of each year`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                     ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``)``                          ``# the share of the papers that hold each field`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"production"``)``                            ``# papers per year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"growth"``)``                                ``# papers per year with the fitted curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``)``                                ``# every indicator, year by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``, measure ``=`` ``"papers"``)``            ``# one indicator`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"lifecycle"``)``                             ``# the logistic curve`

## References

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

Bornmann, L., & Mutz, R. (2015). Growth rates of modern science: A
bibliometric analysis based on the number of publications and cited
references. *Journal of the Association for Information Science and
Technology, 66*(11), 2215–2222. <https://doi.org/10.1002/asi.23329>

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1-4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Meyer, P. S., Yung, J. W., & Ausubel, J. H. (1999). A primer on logistic
growth and substitution: The mathematics of the Loglet Lab software.
*Technological Forecasting and Social Change, 61*(3), 247–271.
<https://doi.org/10.1016/S0040-1625(99)00021-9>

Price, D. J. de S. (1963). *Little science, big science*. Columbia
University Press.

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

Wedderburn, R. W. M. (1974). Quasi-likelihood functions, generalized
linear models, and the Gauss-Newton method. *Biometrika, 61*(3),
439–447. <https://doi.org/10.1093/biomet/61.3.439>
