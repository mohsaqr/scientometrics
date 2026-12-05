# The institutions of a field

The institutions of a field are the universities, institutes and other
organisations its authors work in. A study of them asks which
institutions publish most, how unequally the output is shared among
them, how the output of each changes over the years, and whether the
leading institutions write together. Output in science is highly skewed:
a few producers hold a large share of the papers and most appear once
(Seglen, 1992). The inequality is measured by the Gini coefficient
(Gini, 1912) on the Lorenz curve (Lorenz, 1905) and by the
Herfindahl-Hirschman index (Hirschman, 1964); the change of each
institution over the years is tested with the Mann-Kendall test (Mann,
1945) and sized by Sen’s (1968) slope.

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, as applied to
computing education research (Apiola et al., 2022; Apiola et al., 2023)
and to other fields (Saqr et al., 2022; Bobrowicz et al., 2024). Its
data follow the scientometric study of computational thinking by Saqr,
Ng, Oyelere and Tedre (2021).

Everything in this chapter is one subject, the institutions, and is run
in one way:
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md)
with the data runs the core analyses of the institutions, and
`analysis =` names one of them.

\
`whole`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``)``                          ``# the core analyses of the institutions, together`\
`leading`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"trends"``)``   ``# one analysis of the institutions`\
`leading``                                            ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``leading``)``                                      ``# its figure`

The arguments of
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default: `"descriptives"` and `"trends"`), `"all"`, or one or more of `"descriptives"`, `"trends"`, `"distribution"`, `"concentration"`, `"thresholds"`, `"combinations"`, `"timing"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n`, `span` and `remove`, which go to each analysis that has them | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last year read, as `c(2009, 2026)` | every year |
|  | `remove` | Institutions left out of the count, as a character vector | none |
|  | `n` | How many institutions, or rows of the table, are shown and drawn; `Inf` or `"all"` for every one | 20 |
| `"descriptives"` | `current_year` | The year that ages and citations per year are counted to | this year |
|  | `every` | Describe each period of this many years on its own | the whole corpus |
| `"trends"` | `n` | The institutions followed over the years, the most productive first | 20 |
|  | `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
|  | `adjust` | An adjustment of the p-values for the number of institutions, if wanted | `"none"` |
| `"distribution"` | `every` | Count each period of this many years on its own | the whole corpus |
| `"concentration"` | `share` | The shares of the largest institutions whose part of the output is reported | `c(0.01, 0.05, 0.10)` |
|  | `every` | Measure each period of this many years on its own | the whole corpus |
| `"thresholds"` | `min_papers` | The numbers of papers counted up to | `c(1, 2, 5, 10, 20, 50, 100)` |
|  | `every` | Count each period of this many years on its own | the whole corpus |
| `"combinations"` | `entries` | How many of the most productive institutions are followed | 8 |
| `"timing"` | `min_freq` | The fewest papers an institution is shown with | 2 |
|  | `n_per_year` | How many institutions are shown for each median year | 5 |
|  | `median_years` | The first and the last median year shown | the range of the data |

## Data and corpus

The data are the papers on computational thinking published from 2007 to
2026 in the venues of computing education research, as OpenAlex holds
them (Priem et al., 2022): 760 papers, shipped with the package as
`computational_thinking`.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

The institutions are in the column `institutions`: the institutions
OpenAlex links to the authors of each paper, under the names OpenAlex
gives them, each once per paper, with `"; "` between them. OpenAlex has
already given each institution one identifier and one name, so these
names need no cleaning.
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
is for data that holds only the addresses as the authors wrote them,
such as an export from Scopus or the Web of Science: it reads the
institution from each address. Run on these papers, it reads the
addresses and replaces OpenAlex’s institutions with what it finds:

\
`from_addresses`` ``<-`` `[`institution_clean`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)`(``ct``)`\
`#> institutions: 709 institutions in 752 of 760 papers (98.9%)`\
`#> institutions: 33 addresses without an institution left out; 11 names made one across a leading "The"`

The messages say what was read: the addresses give 709 names in 752 of
the 760 papers, read from the text of the addresses and not from a link
by OpenAlex, and 33 addresses name no institution. The institutions as
OpenAlex names them are 516 (see the next section). The chapter
therefore uses `ct`, with OpenAlex’s institutions as they are. They were
not checked further, and the names are not perfect. Each institution
counts once in a paper, however many of the paper’s authors it has.

## Description

The description of the institutions ranks them by their papers and
gives, for each, its share of the papers, its years of activity, its
authors, its citations and its h-index. Ages and citations per year are
counted to 2026.

\
`described`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, current_year ``=`` ``2026``)`\
`described`

**Institutions: 15 of 516**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | University of Florida | 32 | 4.21 | 2016 | 2026 | 11 | 76 | 462 | 14.44 | 15.62 | 12 | 2.58 | 2.58 |
| 2 | North Carolina State University | 25 | 3.29 | 2014 | 2026 | 10 | 59 | 726 | 29.04 | 12 | 11 | 2.02 | 4.60 |
| 3 | Michigan State University | 23 | 3.03 | 2016 | 2026 | 10 | 62 | 519 | 22.57 | 13.04 | 10 | 1.86 | 6.46 |
| 4 | University of Colorado Boulder | 21 | 2.76 | 2010 | 2023 | 10 | 43 | 1,513 | 72.05 | 4.76 | 17 | 1.70 | 8.16 |
| 5 | University of Chicago | 18 | 2.37 | 2012 | 2026 | 8 | 44 | 577 | 32.06 | 0 | 12 | 1.45 | 9.61 |
| 6 | Digital Promise | 15 | 1.97 | 2019 | 2026 | 8 | 41 | 98 | 6.53 | 26.67 | 5 | 1.21 | 10.82 |
| 7 | University of Eastern Finland | 13 | 1.71 | 2010 | 2025 | 10 | 31 | 467 | 35.92 | 0 | 8 | 1.05 | 11.87 |
| 8 | Carnegie Mellon University | 12 | 1.58 | 2007 | 2021 | 6 | 31 | 687 | 57.25 | 0 | 9 | 0.969 | 12.84 |
| 8 | Purdue University West Lafayette | 12 | 1.58 | 2009 | 2024 | 7 | 40 | 1,549 | 129.08 | 8.33 | 9 | 0.969 | 13.81 |
| 8 | SRI International | 12 | 1.58 | 2016 | 2026 | 8 | 41 | 437 | 36.42 | 0 | 10 | 0.969 | 14.78 |
| 11 | Stanford University | 11 | 1.45 | 2009 | 2023 | 7 | 32 | 853 | 77.55 | 0 | 9 | 0.889 | 15.67 |
| 11 | University of California, Irvine | 11 | 1.45 | 2021 | 2026 | 4 | 19 | 189 | 17.18 | 0 | 8 | 0.889 | 16.56 |
| 11 | University of Tübingen | 11 | 1.45 | 2019 | 2026 | 6 | 19 | 128 | 11.64 | 36.36 | 5 | 0.889 | 17.45 |
| 11 | Utah State University | 11 | 1.45 | 2010 | 2026 | 6 | 36 | 307 | 27.91 | 18.18 | 8 | 0.889 | 18.34 |
| 11 | Utrecht University | 11 | 1.45 | 2017 | 2026 | 8 | 22 | 192 | 17.45 | 9.09 | 6 | 0.889 | 19.22 |

Of the 516 institutions, the University of Florida has most papers, 32
(4.21% of the 760 papers), followed by North Carolina State University
(25), Michigan State University (23), the University of Colorado Boulder
(21) and the University of Chicago (18). Five institutions share the
eleventh place with 11 papers each. The fifteen together hold 19.2% of
all the appearances of institutions (`cumulative_percent`): no
institution has a large part of this field. Their citations per paper
range from 6.53 (Digital Promise, first paper in 2019) to 129.08 (Purdue
University West Lafayette, first paper in 2009); these means are not
adjusted for the age of the papers, and the older institutions have had
longer to be cited. The University of Colorado Boulder has the highest
h-index among them, 17.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](institutions_files/figure-html/institutions-descriptives-plot-1.png)

## Trends

The trends follow the share of the papers of each year that each of the
most productive institutions holds. A trend is tested with the
Mann-Kendall test (Mann, 1945), its size is Sen’s (1968) slope in
percentage points a year, and the test is repeated after Hamed and Rao’s
(1998) correction for years that depend on each other. The correction is
computed only when every year of the span has papers, and the trends are
read from 2009 for that reason.

\
`trends`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`trends`

**The 10 most frequent institutions by year, 2009 to 2026**

| year | name                            | papers | percent | rank | citations_per_paper |
|-----:|:--------------------------------|-------:|--------:|-----:|--------------------:|
| 2009 | University of Florida           |      0 |       0 |      |                     |
| 2010 | University of Florida           |      0 |       0 |      |                     |
| 2011 | University of Florida           |      0 |       0 |      |                     |
| 2012 | University of Florida           |      0 |       0 |      |                     |
| 2013 | University of Florida           |      0 |       0 |      |                     |
| 2014 | University of Florida           |      0 |       0 |      |                     |
| 2015 | University of Florida           |      0 |       0 |      |                     |
| 2016 | University of Florida           |      2 |    8.33 |    1 |                   5 |
| 2017 | University of Florida           |      4 |      10 |    1 |               10.75 |
| 2018 | University of Florida           |      1 |    2.22 |    5 |                  43 |
| 2019 | University of Florida           |      1 |    1.41 |    4 |                  81 |
| 2020 | University of Florida           |      4 |    5.71 |    3 |               20.75 |
| 2021 | University of Florida           |      5 |    6.94 |    1 |               17.20 |
| 2022 | University of Florida           |      6 |    9.84 |    1 |                  13 |
| 2023 | University of Florida           |      1 |    1.52 |    3 |                   4 |
| 2024 | University of Florida           |      3 |    4.55 |    2 |                6.33 |
| 2025 | University of Florida           |      3 |    6.38 |    1 |                   5 |
| 2026 | University of Florida           |      2 |    2.82 |    3 |                   0 |
| 2009 | North Carolina State University |      0 |       0 |      |                     |
| 2010 | North Carolina State University |      0 |       0 |      |                     |

*20 of 180 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "trends") is the table.*

**tests**

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| University of Florida | 32 | 2009 | 2026 | 0 | 2.82 | 0.25 | 0 | 0.58 | 0.478 | 0.00873 | rising | 0.00873 | yes | 1.07 | 0.957 | 1.20 |
| Michigan State University | 23 | 2009 | 2026 | 0 | 2.82 | 0.217 | 0 | 0.408 | 0.499 | 0.00682 | rising | 0.00682 | yes | 1.10 | 0.993 | 1.23 |
| Digital Promise | 15 | 2009 | 2026 | 0 | 4.23 | 0.198 | 0 | 0.317 | 0.716 | 1.42e-04 | rising | 0.00503 | yes | 1.31 | 1.17 | 1.46 |
| North Carolina State University | 25 | 2009 | 2026 | 0 | 4.23 | 0.0534 | 0 | 0.379 | 0.268 | 0.152 | no trend shown | 0.152 |  | 1.01 | 0.904 | 1.12 |
| SRI International | 12 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.141 | 0.164 | 0.403 | no trend shown | 0.54 |  | 0.975 | 0.863 | 1.10 |
| Stanford University | 11 | 2009 | 2026 | 12.50 | 0 | 0 | -0.235 | 0 | -0.131 | 0.515 | no trend shown | 0.515 |  | 0.895 | 0.774 | 1.03 |
| University of Chicago | 18 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.278 | 0.249 | 0.195 | no trend shown | 0.195 |  | 1.02 | 0.881 | 1.19 |
| University of Eastern Finland | 13 | 2009 | 2026 | 0 | 0 | 0 | -0.156 | 0.159 | 0.108 | 0.578 | no trend shown | 0.578 |  | 0.958 | 0.861 | 1.07 |
| Purdue University West Lafayette | 12 | 2009 | 2026 | 25 | 0 | -0.237 | -0.784 | 0 | -0.474 | 0.0135 | falling | 0.0135 | yes | 0.802 | 0.651 | 0.987 |
| University of Colorado Boulder | 21 | 2009 | 2026 | 0 | 0 | -0.699 | -1.14 | 0 | -0.499 | 0.00682 | falling | 0.00176 | yes | 0.738 | 0.644 | 0.845 |

Of the ten institutions, three rise and two fall from 2009 to 2026; the
p-values are not adjusted for the ten tests. Digital Promise rises most
clearly (Sen’s slope 0.198 percentage points a year, p = 0.000142; an
odds ratio of 1.31 a year, 95% interval 1.17 to 1.46). The University of
Florida (0.25 points a year, p = 0.00873) and Michigan State University
(0.217, p = 0.00682) rise by the Mann-Kendall test, but their odds
ratios have intervals that include 1 (0.957 to 1.20 and 0.993 to 1.23),
and the intervals of their slopes start at 0: neither has a paper before
2016 (`first_year` in the description above). The University of Colorado
Boulder (-0.699 points a year, p = 0.00682) and Purdue University West
Lafayette (-0.237, p = 0.0135) fall, and their odds ratios agree (0.644
to 0.845 and 0.651 to 0.987). All five trends hold after the correction
for dependent years.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)`

![](institutions_files/figure-html/institutions-trends-plot-1.png)

## Distribution

The distribution counts how many institutions have one paper, two papers
and so on.

\
`spread`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread`

**Papers per entry of institutions: 516 entries, mean 2.40, median 1,
maximum 32**

| value | count | percent | cumulative_percent |
|------:|------:|--------:|-------------------:|
|     1 |   317 |   61.43 |              61.43 |
|     2 |    65 |   12.60 |              74.03 |
|     3 |    50 |    9.69 |              83.72 |
|     4 |    27 |    5.23 |              88.95 |
|     5 |    10 |    1.94 |              90.89 |
|     6 |     9 |    1.74 |              92.64 |
|     7 |     6 |    1.16 |              93.80 |
|     8 |     8 |    1.55 |              95.35 |
|     9 |     6 |    1.16 |              96.51 |
|    10 |     2 |   0.388 |              96.90 |
|    11 |     6 |    1.16 |              98.06 |
|    12 |     3 |   0.581 |              98.64 |
|    13 |     1 |   0.194 |              98.84 |
|    15 |     1 |   0.194 |              99.03 |
|    18 |     1 |   0.194 |              99.22 |
|    21 |     1 |   0.194 |              99.42 |
|    23 |     1 |   0.194 |              99.61 |
|    25 |     1 |   0.194 |              99.81 |
|    32 |     1 |   0.194 |                100 |

**summary**

| measure | value |
|:--------|------:|
| n       |   516 |
| mean    |  2.40 |
| sd      |  3.13 |
| median  |     1 |
| q25     |     1 |
| q75     |     3 |
| p90     |     5 |
| p99     | 14.70 |
| max     |    32 |

Of the 516 institutions, 317 (61.4%) have one paper and 65 have two; the
median is 1 paper, the mean 2.40, and the largest is 32. Most
institutions in this field appear once. The figure stops at 13 papers,
and its caption says what is left out: 6 of the 516 institutions, with
15 to 32 papers, are not drawn; the figure draws the smallest values,
which hold up to 99% of the institutions.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](institutions_files/figure-html/institutions-distribution-plot-1.png)

## Concentration

The concentration measures how unequally the papers are shared among the
institutions: the Gini coefficient (Gini, 1912), twice the area between
the Lorenz curve (Lorenz, 1905) and the line of equal shares; the
Herfindahl-Hirschman index (Hirschman, 1964), the sum of the squared
shares, and its inverse, the number of institutions of equal size that
would be as concentrated; the share of the largest institutions; and the
fewest institutions that hold half of the appearances.

\
`uneven`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"concentration"``)`\
`uneven`

**Concentration of institutions: 516 entries, 1,238 appearances**

| measure                  |   value |
|:-------------------------|--------:|
| entries                  |     516 |
| papers                   |   1,238 |
| gini                     |   0.467 |
| hhi                      | 0.00523 |
| effective_entries        |  191.10 |
| top_1_percent_share      |   10.82 |
| top_5_percent_share      |   27.38 |
| top_10_percent_share     |   41.03 |
| entries_for_half         |      79 |
| percent_entries_for_half |   15.31 |

The Gini coefficient is 0.467. The 1,238 appearances are as concentrated
as 191.10 institutions of equal size would be (HHI 0.00523). The largest
1% of the institutions hold 10.82% of the appearances, the largest 5%
hold 27.38% and the largest 10% hold 41.03%; half of the appearances
come from 79 institutions, 15.31% of all. The output is unequal, but no
small group of institutions dominates the field.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``uneven``)`

![](institutions_files/figure-html/institutions-concentration-plot-1.png)

## Thresholds

The thresholds count the institutions with at least a given number of
papers, and the share of the appearances they hold.

\
`counted`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`counted`

**Institutions with at least n papers: 516 entries, 1,238 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |     516 |             100 |  1,238 |           100 |
|          2 |     199 |           38.57 |    921 |         74.39 |
|          5 |      57 |           11.05 |    533 |         43.05 |
|         10 |      18 |            3.49 |    269 |         21.73 |
|         20 |       4 |           0.775 |    101 |          8.16 |
|         50 |       0 |               0 |      0 |             0 |
|        100 |       0 |               0 |      0 |             0 |

Of the 516 institutions, 199 (38.57%) have two papers or more, and they
hold 74.39% of the appearances; 57 (11.05%) have five or more and hold
43.05%; 18 (3.49%) have ten or more and hold 21.73%. Four institutions
have twenty papers or more, and none has fifty.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``counted``)`

![](institutions_files/figure-html/institutions-thresholds-plot-1.png)

## Combinations

The combinations follow the most productive institutions and count the
papers that carry each combination of them: a paper with one of them and
none of the others, or with two or more of them together. They are drawn
as an UpSet figure (Lex et al., 2014).

\
`together`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"combinations"``, n ``=`` ``15``)`\
`together`

**Combinations of the 8 most frequent institutions: 15 of 15, in 145
papers**

| rank | combination | entries | papers | percent_papers |
|---:|:---|---:|---:|---:|
| 1 | University of Florida | 1 | 24 | 3.16 |
| 2 | North Carolina State University | 1 | 23 | 3.03 |
| 3 | University of Colorado Boulder | 1 | 21 | 2.76 |
| 4 | Michigan State University | 1 | 17 | 2.24 |
| 5 | University of Chicago | 1 | 13 | 1.71 |
| 5 | University of Eastern Finland | 1 | 13 | 1.71 |
| 7 | Digital Promise | 1 | 12 | 1.58 |
| 8 | Carnegie Mellon University | 1 | 8 | 1.05 |
| 9 | University of Florida + Carnegie Mellon University | 2 | 4 | 0.526 |
| 10 | Michigan State University + University of Chicago | 2 | 3 | 0.395 |
| 11 | University of Florida + North Carolina State University | 2 | 2 | 0.263 |
| 11 | Michigan State University + Digital Promise | 2 | 2 | 0.263 |
| 13 | University of Florida + Michigan State University | 2 | 1 | 0.132 |
| 13 | University of Florida + University of Chicago | 2 | 1 | 0.132 |
| 13 | University of Chicago + Digital Promise | 2 | 1 | 0.132 |

Of the eight most productive institutions, at least one is on 145
papers. Most of these papers carry one of them alone: the University of
Florida alone is on 24 papers, North Carolina State University alone on
23. The most frequent pair is the University of Florida with Carnegie
Mellon University, on 4 papers, then Michigan State University with the
University of Chicago, on 3. The leading institutions of the field
seldom publish together.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](institutions_files/figure-html/institutions-combinations-plot-1.png)

## Timing

The timing places each institution in time by the years of its papers:
the first quartile, the median and the third quartile. The institutions
are shown by their median year, up to `n_per_year` for each year.

\
`timed`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"timing"``, n ``=`` ``15``)`\
`#> trend_topics: 15 of 516 terms shown; left out: 426 beyond n_per_year = 5 in their median year, 17 below min_freq = 2, 0 outside median_years 2007 to 2026, 58 beyond n = 15`\
`timed`

**Trend topics of institutions: 15 terms, median years 2013 to 2024**

| term                             | frequency | year_q1 | year_median | year_q3 | rank |
|:---------------------------------|----------:|--------:|------------:|--------:|-----:|
| University of Colorado Boulder   |        21 |    2013 |        2013 |    2015 |    1 |
| Purdue University West Lafayette |        12 |    2010 |        2014 |    2020 |    1 |
| Carnegie Mellon University       |        12 |    2012 |        2016 |    2017 |    1 |
| North Carolina State University  |        25 |    2019 |        2020 |    2021 |    1 |
| University of Chicago            |        18 |    2020 |        2020 |    2022 |    2 |
| University of Eastern Finland    |        13 |    2018 |        2020 |    2021 |    3 |
| SRI International                |        12 |    2018 |        2020 |    2021 |    4 |
| Stanford University              |        11 |    2015 |        2020 |    2020 |    5 |
| University of Florida            |        32 |    2020 |        2021 |    2023 |    1 |
| Utah State University            |        11 |    2020 |        2021 |    2022 |    2 |
| Michigan State University        |        23 |    2020 |        2022 |    2024 |    1 |
| University of California, Irvine |        11 |    2022 |        2022 |    2022 |    2 |
| Utrecht University               |        11 |    2020 |        2022 |    2024 |    3 |
| University of Tübingen           |        11 |    2020 |        2023 |    2026 |    1 |
| Digital Promise                  |        15 |    2022 |        2024 |    2025 |    1 |

**terms**

| term | frequency | year_q1 | year_median | year_q3 | rank | status |
|:---|---:|---:|---:|---:|---:|:---|
| Butler University | 1 | 2007 | 2007 | 2007 | 1 | below_min_freq |
| U.S. National Science Foundation | 3 | 2009 | 2009 | 2010 | 1 | beyond_n |
| Emory University | 1 | 2009 | 2009 | 2009 | 2 | below_min_freq |
| Tuskegee University | 1 | 2009 | 2009 | 2009 | 3 | below_min_freq |
| Washington State University Vancouver | 1 | 2009 | 2009 | 2009 | 4 | below_min_freq |
| Duke University | 4 | 2009 | 2010 | 2015 | 1 | beyond_n |
| Villanova University | 2 | 2010 | 2010 | 2011 | 2 | beyond_n |
| Allegheny College | 1 | 2010 | 2010 | 2010 | 3 | below_min_freq |
| Ithaca College | 1 | 2010 | 2010 | 2010 | 4 | below_min_freq |
| State University of New York at Oswego | 1 | 2010 | 2010 | 2010 | 5 | below_min_freq |
| Tel Aviv University | 1 | 2010 | 2010 | 2010 | 6 | beyond_n_per_year |
| Wheaton College - Massachusetts | 1 | 2010 | 2010 | 2010 | 7 | beyond_n_per_year |
| The College of New Jersey | 6 | 2011 | 2011 | 2012 | 1 | beyond_n |
| Carroll University | 1 | 2011 | 2011 | 2011 | 2 | below_min_freq |
| Metropolitan State University of Denver | 1 | 2011 | 2011 | 2011 | 3 | below_min_freq |
| Towson University | 1 | 2011 | 2011 | 2011 | 4 | below_min_freq |
| University of California San Diego | 1 | 2011 | 2011 | 2011 | 5 | below_min_freq |
| University of Denver | 1 | 2011 | 2011 | 2011 | 6 | beyond_n_per_year |
| DePaul University | 10 | 2010 | 2012 | 2014 | 1 | beyond_n |
| Holon Institute of Technology | 2 | 2011 | 2012 | 2014 | 2 | beyond_n |

*20 of 516 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "terms") is the table.*

The message counts the institutions left out, each under one rule
(`n_per_year`, `min_freq`, `median_years` or `n`), and the table `terms`
lists every institution with its status. The median years of the fifteen
institutions shown run from 2013 to 2024. The University of Colorado
Boulder (2013), Purdue University West Lafayette (2014) and Carnegie
Mellon University (2016) belong to the first years of the field. North
Carolina State University, the University of Chicago, the University of
Eastern Finland, SRI International and Stanford University have their
median in 2020. The University of Florida (2021), Michigan State
University (2022), Utrecht University (2022), the University of Tübingen
(2023) and Digital Promise (2024) are the institutions of the recent
years.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](institutions_files/figure-html/institutions-timing-plot-1.png)

## The institutions in one call

The analyses above are also run together:
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md)
with `analysis = "all"` runs every one and returns them in one result.
`n`, `span` and `remove` go to each analysis that has them. The message
is that of the timing.

\
`whole`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``15``)`\
`#> trend_topics: 15 of 516 terms shown; left out: 426 beyond n_per_year = 5 in their median year, 17 below min_freq = 2, 0 outside median_years 2007 to 2026, 58 beyond n = 15`\
`whole`\
`#> institutions(): 7 analyses`\
`#>   descriptives   15 rows`\
`#>   trends         300 rows`\
`#>   distribution   19 rows`\
`#>   concentration  10 rows`\
`#>   thresholds     7 rows`\
`#>   combinations   15 rows`\
`#>   timing         15 rows`\
`#> Take a table with get_results(x, analysis = "descriptives")`

The figures of all the analyses together:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](institutions_files/figure-html/institutions-plot-1.png)![](institutions_files/figure-html/institutions-plot-2.png)![](institutions_files/figure-html/institutions-plot-3.png)![](institutions_files/figure-html/institutions-plot-4.png)![](institutions_files/figure-html/institutions-plot-5.png)![](institutions_files/figure-html/institutions-plot-6.png)![](institutions_files/figure-html/institutions-plot-7.png)

## Every table and figure of the institutions

Every table and every figure of the institutions is taken from the one
result of
[`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
in the same way.

\
`# Run: institutions(data, analysis = )`\
`whole`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``)``                                     ``# the two core analyses`\
`whole`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"all"``)``                   ``# every analysis`\
`whole`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``15``)``           ``# every analysis; n, span and remove go to each`\
`trends`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``)``       ``# one analysis, with its own arguments`\
`whole`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, plot ``=`` ``TRUE``)``                        ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                                  ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"descriptives"``)``                       ``# one row per institution: papers, years, citations, h-index`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``)``                             ``# one row per institution and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"tests"``)``            ``# one row per institution: slope, test, trend`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``)``                       ``# institutions with 1, 2, 3 ... papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``, table ``=`` ``"summary"``)``    ``# mean, median and quantiles of the papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"concentration"``)``                      ``# Gini, HHI, top shares, institutions for half`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"thresholds"``)``                         ``# institutions with at least 1, 2, 5 ... papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"combinations"``)``                       ``# papers of each combination of the leaders`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``)``                             ``# the institutions shown, by median year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``, table ``=`` ``"terms"``)``            ``# every institution, with why it is shown or not`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                         ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``)``                              ``# papers of each institution, as bars`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``, type ``=`` ``"treemap"``)``            ``# the same as a treemap`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``)``                                    ``# a panel for each institution`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``, type ``=`` ``"lines"``)``                    ``# every institution in one panel`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``, type ``=`` ``"highlight"``)``                ``# each institution over the others in grey`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"distribution"``)``                              ``# institutions by their number of papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"concentration"``)``                             ``# the Lorenz curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"thresholds"``)``                                ``# shares of institutions and appearances`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"combinations"``)``                              ``# the UpSet figure`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"timing"``)``                                    ``# quartiles of the years of each institution`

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

Gini, C. (1912). *Variabilità e mutabilità*. Tipografia di Paolo
Cuppini.

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

Hirschman, A. O. (1964). The paternity of an index. *The American
Economic Review, 54*(5), 761–762.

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

Priem, J., Piwowar, H., & Orr, R. (2022). *OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts* (arXiv
2205.01833). arXiv. <https://doi.org/10.48550/arXiv.2205.01833>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education:
A travelogue through five decades. *IEEE Access, 10*, 32361–32380.
<https://doi.org/10.1109/ACCESS.2022.3159674>

Seglen, P. O. (1992). The skewness of science. *Journal of the American
Society for Information Science, 43*(9), 628–638.
<https://doi.org/10.1002/(SICI)1097-4571(199210)43:9%3C628::AID-ASI5%3E3.0.CO;2-0>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>
