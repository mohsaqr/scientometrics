# The development of a field over time

A field develops as a whole: it publishes more each year, draws more
authors and spreads over more venues. Four fits describe this. Growth is
the yearly rate at which the papers increase and the years the output
takes to double. The life cycle is a logistic curve, whose cumulative
papers level off at a ceiling. Lotka’s law says that the number of
authors who write $`x`$ papers falls as $`1/x^{\beta}`$, with $`\beta`$
near 2, so that most authors write one paper and few write many.
Bradford’s law says that the papers are held by a small core of sources
and then scatter over more and more sources, in zones whose numbers of
sources grow as $`1 : k : k^2`$.

[An overview of a
corpus](https://pak.dynasite.org/scientometrics/articles/overview.md)
describes the corpus as it is, with
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).
This chapter runs the same call on all the years, on periods (`every`)
and on chosen years (`span`, `drop`), and reads its fits and how they
change; each table is taken by name and drawn by name. The life cycle
and the yearly trends come from one other call,
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md).
No author, venue or keyword is followed by name.

\
`overview``  ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``)``                  ``# the corpus and every field, together`\
`lotka_fit`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"lotka_fit"``)``     ``# one table, by name`\
`lotka_fit`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"lotka"``)``                     ``# its figure, by name`\
`by_period`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, every ``=`` ``5``)``       ``# the corpus in periods of five years`\
`cycle``     ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``)``      ``# one analysis of the field`

## Arguments

The arguments of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
used here:

| Argument | What it says | Default |
|----|----|----|
| `data` | The papers, one row per paper |  |
| `every` | Tables for each period of this many years as well, the periods on multiples of `every` (2010-2014, 2015-2019) | none |
| `span` | The first and the last year read, as `c(2010, 2014)`; the papers of other years are taken out before anything is counted | every year |
| `drop` | Years left out, such as `2026` for a year still under way | none |
| `n` | The entries each ranking holds | 20 |
| `references` | Whether the cited references are counted (the slow part) | `TRUE` |

The arguments of
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md):

| Argument | What it says | Default |
|----|----|----|
| `data` | The papers, one row per paper |  |
| `analysis` | The analysis run: `"lifecycle"` or `"trends"` here; `"all"` runs every analysis of the field | `"core"` |
| `span`, `drop` | The years read and the years left out, as in [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md) | every year |
| `forecast` | With `"lifecycle"`, the years after the last that the curve is drawn to | 0 |
| `conf_level` | The level of the intervals; with `"trends"`, a trend is called when p is below 1 less this | 0.95 |
| `adjust` | With `"trends"`, an adjustment of the p-values for the number of indicators, if wanted | `"none"` |

A table of the result is taken with `get_results(x, "name")` and drawn
with `plot(x, table = "name")`; `summary(x)` lists the names. The
figures by year take two arguments of
[`plot()`](https://rdrr.io/r/graphics/plot.default.html):

| Argument | What it says | Default |
|----|----|----|
| `table` | The table drawn, by its name in `summary(x)` | the overview |
| `ticks` | The years between two labelled years of the axis, such as `5` (2010, 2015, 2020) | a few years, chosen to fit |
| `rolling` | The years of a centred rolling mean drawn over a yearly series, an odd number such as `3` | none |

## Data

The data are `computational_thinking`, the bibliography that ships with
the package: the papers with “computational thinking” in their title or
abstract in eleven venues of computing education research (SIGCSE,
ITiCSE, ICER, Koli Calling, WiPSCE, the Australasian Computing Education
Conference, CompEd, ACM Transactions on Computing Education, Computer
Science Education, Informatics in Education and the International
Journal of Computer Science Education in Schools). They were taken from
OpenAlex on 3 December 2026 and read by
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md);
editorials, abstracts of talks and the front matter of proceedings were
left out. The script that builds them is
`data-raw/computational_thinking.R` in the source of the package.

The keywords are those OpenAlex assigns to a paper, not those its
authors chose. The citation counts are those of the day the data were
taken, and the year 2026 was then not over, so its papers are nearly,
but not certainly, all in.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Overview

\
`overview`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``)`

Printed, `overview` is the overview read in [An overview of a
corpus](https://pak.dynasite.org/scientometrics/articles/overview.md);
this chapter takes from it the growth, Lotka’s law and Bradford’s law.

## Growth

The papers of every year, years without papers counted as 0, are
regressed on the year with a log link, allowing the counts to scatter
more than Poisson counts (quasi-Poisson):

``` math
\log E(n_t) = a + b\, t , \qquad r = 100\,(e^{b} - 1), \qquad T_2 = \frac{\ln 2}{b} ,
```

where $`n_t`$ is the number of papers of year $`t`$, $`r`$ the growth
rate in percent a year and $`T_2`$ the doubling time in years.

\
`growth`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"growth"``)`\
`growth`

| measure | value | conf_low | conf_high | note |
|:---|---:|---:|---:|:---|
| years | 20 |  |  | 2007 to 2026 |
| papers | 760 |  |  |  |
| growth_percent_per_year | 12.05 | 8.33 | 15.90 | fitted to every year (quasi-Poisson regression): the rate to report |
| doubling_time_years | 6.09 | 4.70 | 8.66 | from the fitted rate |
| cagr_percent | 18.12 |  |  | first and last year only: 2007 (3 papers) to 2026 (71 papers) |
| average_growth_percent | 14.42 | -12.69 | 41.53 | mean of 18 year-to-year changes: unstable when a year has few papers |
| dispersion | 5.13 |  |  | of the fit: 1 is Poisson scatter, above 1 the intervals widen |

\
`growth_fitted`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"growth_fitted"``)`\
`growth_fitted`

| year | papers | fitted |
|-----:|-------:|-------:|
| 2007 |      3 |  10.48 |
| 2008 |      0 |  11.75 |
| 2009 |      8 |  13.16 |
| 2010 |     17 |  14.75 |
| 2011 |     11 |  16.53 |
| 2012 |     11 |  18.52 |
| 2013 |     26 |  20.75 |
| 2014 |     25 |  23.25 |
| 2015 |     26 |  26.05 |
| 2016 |     24 |  29.20 |
| 2017 |     40 |  32.71 |
| 2018 |     45 |  36.66 |
| 2019 |     71 |  41.08 |
| 2020 |     70 |  46.03 |
| 2021 |     72 |  51.57 |
| 2022 |     61 |  57.79 |
| 2023 |     66 |  64.75 |
| 2024 |     66 |  72.56 |
| 2025 |     47 |  81.30 |
| 2026 |     71 |  91.10 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"growth"``)`

![](field-development_files/figure-html/growth-plot-1.png)

The 760 papers from 2007 to 2026 grow by 12.05% a year (95% interval
8.33% to 15.90%), doubling every 6.09 years (4.70 to 8.66). The compound
rate of 18.12% rests on the first and last years alone, and the mean of
the yearly changes, 14.42% (-12.69% to 41.53%), on single years that
swing with a few papers; neither is the rate to report. The counts
scatter 5.13 times more than Poisson counts, because the curve does not
have their shape: they stay below 30 a year to 2016, reach about 70 in
2019 and have not risen since, so they lie above the curve from 2017 to
2023 and below it from 2024 to 2026 (47 papers in 2025 against 81.30
fitted). One rate for all the years describes neither the rise nor the
plateau. A low year in eleven venues can come from the proceedings of
one venue missing from OpenAlex, so the 47 papers of 2025 are better
checked venue by venue
([Sources](https://pak.dynasite.org/scientometrics/articles/sources.md))
before they are read as a fall of the field.

## Life cycle

The life cycle is a logistic curve: the cumulative papers rise along an
S to a ceiling, so the yearly papers rise to a peak and fall again. The
curve is fitted to the yearly papers and has three parameters: the
ceiling $`K`$, the papers the field would reach in all; the year of the
peak, when the yearly output is largest; and $`\Delta t`$, the years the
field takes to grow from 10% to 90% of $`K`$.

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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cycle``)`

![](field-development_files/figure-html/lifecycle-plot-1.png)

The fitted ceiling is 1,026 papers (95% interval 851 to 1,236), of which
the 760 published so far are about three quarters. The yearly output
peaks in 2022.4 (2021.2 to 2023.5) at about 70 papers, and the field
takes 16.2 years (13.0 to 20.1) to go from 10% to 90% of the ceiling,
from 2014 to 2030. The curve explains 90.9% of the variance of the
yearly counts. Its peak lies inside the data: the plateau that the
exponential curve misses is, for the logistic curve, the top of the life
cycle of computational thinking in these venues. The ceiling is an
extrapolation, and the last year moves it ([Sensitivity](#sensitivity)).

## Lotka’s law

Lotka’s law is fitted in two ways. The regression fits a line to the
logarithm of the share of authors against the logarithm of the papers
written, one point per number of papers. The maximum-likelihood
exponent, `beta_mle`, is fitted to the papers of every author, with an
interval. The distance of the data from the law is the
Kolmogorov-Smirnov statistic, with a p-value by simulation, for
$`\beta = 2`$ (`ks_beta2`) and for the fitted exponent (`ks_fitted`).
Authors are names as OpenAlex writes them, not merged, so one author
under two spellings counts as two.

\
`lotka`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"lotka"``)`\
`lotka`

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

\
`lotka_fit`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"lotka_fit"``)`\
`lotka_fit`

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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"lotka"``)`

![](field-development_files/figure-html/lotka-plot-1.png)

In all, 1,361 authors wrote one paper, a share of 0.775, where
$`\beta = 2`$ gives 0.635. The exponent is above 2 by both fits, 2.47 by
the regression ($`R^2`$ = 0.926) and 2.65 by maximum likelihood (2.56 to
2.74): more authors write one paper, and fewer write several, than the
law with $`\beta = 2`$ has it. That law is far from the data (KS 0.167,
p = 0.000999); the fitted law is close (KS 0.0133), though with this
many authors even that distance exceeds chance (p = 0.013). In the
figure the observed shares (black) follow the fitted line (blue,
dot-dashed) and lie below the line of $`\beta = 2`$ (orange, dashed)
from two papers on.

## Bradford’s law

The sources are ranked by their papers and cut into three zones of about
a third of the papers each. By Bradford’s law the numbers of sources in
the zones grow as $`1 : k : k^2`$; `multiplier` is $`k`$, and the fit is
a line of the running sum of papers on the logarithm of the rank.

\
`bradford`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"bradford"``)`\
`bradford`

| source | rank | papers | cumulative_papers | zone |
|:---|---:|---:|---:|:---|
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 1 | 281 | 281 | Zone 1 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 2 | 108 | 389 | Zone 2 |
| Workshop in Primary and Secondary Computing Education | 3 | 67 | 456 | Zone 2 |
| Informatics in Education | 4 | 63 | 519 | Zone 2 |
| Computer Science Education | 5 | 61 | 580 | Zone 3 |
| ACM Conference on International Computing Education Research (ICER) | 6 | 49 | 629 | Zone 3 |
| Koli Calling International Conference on Computing Education Research | 7 | 44 | 673 | Zone 3 |
| ACM Transactions on Computing Education | 8 | 40 | 713 | Zone 3 |
| International Journal of Computer Science Education in Schools | 9 | 33 | 746 | Zone 3 |
| ACM Global Computing Education Conference (CompEd) | 10 | 10 | 756 | Zone 3 |
| Australasian Computing Education Conference | 11 | 4 | 760 | Zone 3 |

\
`bradford_zones`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"bradford_zones"``)`\
`bradford_zones`

| zone   | sources | percent_sources | papers | percent_papers |
|:-------|--------:|----------------:|-------:|---------------:|
| Zone 1 |       1 |            9.09 |    281 |          36.97 |
| Zone 2 |       3 |           27.27 |    238 |          31.32 |
| Zone 3 |       7 |           63.64 |    241 |          31.71 |

\
`bradford_fit`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"bradford_fit"``)`\
`bradford_fit`

| measure      |  value |
|:-------------|-------:|
| intercept    | 247.28 |
| slope        | 216.08 |
| r_squared    |  0.985 |
| multiplier   |   2.67 |
| max_distance | 0.0444 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"bradford"``)`

![](field-development_files/figure-html/bradford-plot-1.png)

One source, the ACM Technical Symposium on Computer Science Education,
is the core, with 36.97% of the papers. The zones hold 1, 3 and 7
sources, a multiplier of 2.67, and the running sum is close to a
straight line on the log of the rank ($`R^2`$ = 0.985), as the law has
it. The eleven venues were chosen in advance, so the law describes how
the papers spread over these venues, not over every venue where
computational thinking is published.

## Periods

`every = 5` adds the description of the corpus for each period of five
years, on multiples of five: 2007-2009, 2010-2014, 2015-2019, 2020-2024
and 2025-2026.

\
`by_period`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, every ``=`` ``5``)`\
`periods`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_period``, ``"periods_describe"``)`\
`periods`

| period | section | measure | value | percent |
|:---|:---|:---|---:|---:|
| 2007-2009 | Corpus | Papers | 11 |  |
| 2007-2009 | Corpus | First year | 2007 |  |
| 2007-2009 | Corpus | Last year | 2009 |  |
| 2007-2009 | Corpus | Years with papers | 2 |  |
| 2007-2009 | Corpus | Median year | 2009 |  |
| 2007-2009 | Corpus | Peak year | 2009 |  |
| 2007-2009 | Corpus | Papers in the peak year | 8 | 72.73 |
| 2007-2009 | Corpus | Sources | 2 |  |
| 2007-2009 | Corpus | Type: Conference-paper | 11 | 100 |
| 2007-2009 | Authors | Authors | 30 |  |
| 2007-2009 | Authors | Authors per paper, mean | 3.27 |  |
| 2007-2009 | Authors | Authors per paper, median | 3 |  |
| 2007-2009 | Authors | Largest team | 9 |  |
| 2007-2009 | Authors | Single-authored papers | 3 | 27.27 |
| 2007-2009 | Authors | Authors with one paper | 25 | 83.33 |
| 2007-2009 | Collaboration | Countries (of all authors) | 2 |  |
| 2007-2009 | Collaboration | Papers with a country | 11 | 100 |
| 2007-2009 | Collaboration | Papers with authors in several countries | 1 | 9.09 |
| 2007-2009 | Collaboration | Institutions | 13 |  |
| 2007-2009 | Content | Author keywords | 37 |  |
| 2007-2009 | Content | Author keywords per paper that has them, mean | 4.91 |  |
| 2007-2009 | Content | Papers without author keywords | 0 | 0 |
| 2007-2009 | Citations | Citations | 716 |  |
| 2007-2009 | Citations | Citations per paper, mean | 65.09 |  |
| 2007-2009 | Citations | Citations per paper, median | 39 |  |
| 2007-2009 | Citations | Citations per paper per year since publication, mean | 3.50 |  |
| 2007-2009 | Citations | Uncited papers | 0 | 0 |
| 2007-2009 | Citations | h-index of the corpus | 9 |  |
| 2007-2009 | Citations | Citations of the most cited 10% of papers | 377 | 52.65 |
| 2007-2009 | References | Cited references, distinct as written | 77 |  |
| 2007-2009 | References | Papers without references | 1 | 9.09 |
| 2007-2009 | Completeness | Papers with authors | 11 | 100 |
| 2007-2009 | Completeness | Papers with a year | 11 | 100 |
| 2007-2009 | Completeness | Papers with a source | 11 | 100 |
| 2007-2009 | Completeness | Papers with a title | 11 | 100 |
| 2007-2009 | Completeness | Papers with an abstract | 8 | 72.73 |
| 2007-2009 | Completeness | Papers with author keywords | 11 | 100 |
| 2007-2009 | Completeness | Papers with addresses | 11 | 100 |
| 2007-2009 | Completeness | Papers with a DOI | 11 | 100 |
| 2007-2009 | Completeness | Papers with references | 10 | 90.91 |
| 2007-2009 | Completeness | Papers with a citation count | 11 | 100 |
| 2010-2014 | Corpus | Papers | 90 |  |
| 2010-2014 | Corpus | First year | 2010 |  |
| 2010-2014 | Corpus | Last year | 2014 |  |
| 2010-2014 | Corpus | Years with papers | 5 |  |
| 2010-2014 | Corpus | Median year | 2013 |  |
| 2010-2014 | Corpus | Peak year | 2013 |  |
| 2010-2014 | Corpus | Papers in the peak year | 26 | 28.89 |
| 2010-2014 | Corpus | Sources | 8 |  |
| 2010-2014 | Corpus | Type: Conference-paper | 83 | 92.22 |
| 2010-2014 | Corpus | Type: Article | 7 | 7.78 |
| 2010-2014 | Growth | Papers per year, median | 17 |  |
| 2010-2014 | Growth | Papers per year, mean | 18 |  |
| 2010-2014 | Growth | Growth per year, % (95% CI -16.4 to 69.5) | 19.06 |  |
| 2010-2014 | Growth | Doubling time, years (95% CI 1.3 to none) | 3.97 |  |
| 2010-2014 | Authors | Authors | 219 |  |
| 2010-2014 | Authors | Authors per paper, mean | 3.27 |  |
| 2010-2014 | Authors | Authors per paper, median | 3 |  |
| 2010-2014 | Authors | Largest team | 9 |  |
| 2010-2014 | Authors | Single-authored papers | 16 | 17.78 |
| 2010-2014 | Authors | Authors with one paper | 182 | 83.11 |
| 2010-2014 | Collaboration | Countries (of all authors) | 15 |  |
| 2010-2014 | Collaboration | Papers with a country | 90 | 100 |
| 2010-2014 | Collaboration | Papers with authors in several countries | 1 | 1.11 |
| 2010-2014 | Collaboration | Institutions | 91 |  |
| 2010-2014 | Content | Author keywords | 384 |  |
| 2010-2014 | Content | Author keywords per paper that has them, mean | 7.21 |  |
| 2010-2014 | Content | Papers without author keywords | 0 | 0 |
| 2010-2014 | Citations | Citations | 6,103 |  |
| 2010-2014 | Citations | Citations per paper, mean | 67.81 |  |
| 2010-2014 | Citations | Citations per paper, median | 31 |  |
| 2010-2014 | Citations | Citations per paper per year since publication, mean | 4.64 |  |
| 2010-2014 | Citations | Uncited papers | 4 | 4.44 |
| 2010-2014 | Citations | h-index of the corpus | 38 |  |
| 2010-2014 | Citations | Citations of the most cited 10% of papers | 3,146 | 51.55 |
| 2010-2014 | References | Cited references, distinct as written | 601 |  |
| 2010-2014 | References | Papers without references | 5 | 5.56 |
| 2010-2014 | Completeness | Papers with authors | 90 | 100 |
| 2010-2014 | Completeness | Papers with a year | 90 | 100 |
| 2010-2014 | Completeness | Papers with a source | 90 | 100 |
| 2010-2014 | Completeness | Papers with a title | 90 | 100 |
| 2010-2014 | Completeness | Papers with an abstract | 89 | 98.89 |
| 2010-2014 | Completeness | Papers with author keywords | 90 | 100 |
| 2010-2014 | Completeness | Papers with addresses | 90 | 100 |
| 2010-2014 | Completeness | Papers with a DOI | 90 | 100 |
| 2010-2014 | Completeness | Papers with references | 85 | 94.44 |
| 2010-2014 | Completeness | Papers with a citation count | 90 | 100 |
| 2015-2019 | Corpus | Papers | 206 |  |
| 2015-2019 | Corpus | First year | 2015 |  |
| 2015-2019 | Corpus | Last year | 2019 |  |
| 2015-2019 | Corpus | Years with papers | 5 |  |
| 2015-2019 | Corpus | Median year | 2018 |  |
| 2015-2019 | Corpus | Peak year | 2019 |  |
| 2015-2019 | Corpus | Papers in the peak year | 71 | 34.47 |
| 2015-2019 | Corpus | Sources | 11 |  |
| 2015-2019 | Corpus | Type: Conference-paper | 164 | 79.61 |
| 2015-2019 | Corpus | Type: Article | 41 | 19.90 |
| 2015-2019 | Corpus | Type: Review | 1 | 0.485 |
| 2015-2019 | Growth | Papers per year, median | 40 |  |
| 2015-2019 | Growth | Papers per year, mean | 41 |  |
| 2015-2019 | Growth | Growth per year, % (95% CI 13.4 to 53.8) | 32.10 |  |
| 2015-2019 | Growth | Doubling time, years (95% CI 1.6 to 5.5) | 2.49 |  |
| 2015-2019 | Authors | Authors | 507 |  |
| 2015-2019 | Authors | Authors per paper, mean | 3.33 |  |
| 2015-2019 | Authors | Authors per paper, median | 3 |  |
| 2015-2019 | Authors | Largest team | 13 |  |
| 2015-2019 | Authors | Single-authored papers | 40 | 19.42 |
| 2015-2019 | Authors | Authors with one paper | 395 | 77.91 |
| 2015-2019 | Collaboration | Countries (of all authors) | 37 |  |
| 2015-2019 | Collaboration | Papers with a country | 203 | 98.54 |
| 2015-2019 | Collaboration | Papers with authors in several countries | 17 | 8.37 |
| 2015-2019 | Collaboration | Institutions | 196 |  |
| 2015-2019 | Content | Author keywords | 855 |  |
| 2015-2019 | Content | Author keywords per paper that has them, mean | 8.17 |  |
| 2015-2019 | Content | Papers without author keywords | 0 | 0 |
| 2015-2019 | Citations | Citations | 9,108 |  |
| 2015-2019 | Citations | Citations per paper, mean | 44.21 |  |
| 2015-2019 | Citations | Citations per paper, median | 16.50 |  |
| 2015-2019 | Citations | Citations per paper per year since publication, mean | 4.62 |  |
| 2015-2019 | Citations | Uncited papers | 15 | 7.28 |
| 2015-2019 | Citations | h-index of the corpus | 52 |  |
| 2015-2019 | Citations | Citations of the most cited 10% of papers | 4,545 | 49.90 |
| 2015-2019 | References | Cited references, distinct as written | 2,601 |  |
| 2015-2019 | References | Papers without references | 4 | 1.94 |
| 2015-2019 | Completeness | Papers with authors | 206 | 100 |
| 2015-2019 | Completeness | Papers with a year | 206 | 100 |
| 2015-2019 | Completeness | Papers with a source | 206 | 100 |
| 2015-2019 | Completeness | Papers with a title | 206 | 100 |
| 2015-2019 | Completeness | Papers with an abstract | 205 | 99.51 |
| 2015-2019 | Completeness | Papers with author keywords | 206 | 100 |
| 2015-2019 | Completeness | Papers with addresses | 205 | 99.51 |
| 2015-2019 | Completeness | Papers with a DOI | 204 | 99.03 |
| 2015-2019 | Completeness | Papers with references | 202 | 98.06 |
| 2015-2019 | Completeness | Papers with a citation count | 206 | 100 |
| 2020-2024 | Corpus | Papers | 335 |  |
| 2020-2024 | Corpus | First year | 2020 |  |
| 2020-2024 | Corpus | Last year | 2024 |  |
| 2020-2024 | Corpus | Years with papers | 5 |  |
| 2020-2024 | Corpus | Median year | 2022 |  |
| 2020-2024 | Corpus | Peak year | 2021 |  |
| 2020-2024 | Corpus | Papers in the peak year | 72 | 21.49 |
| 2020-2024 | Corpus | Sources | 11 |  |
| 2020-2024 | Corpus | Type: Conference-paper | 229 | 68.36 |
| 2020-2024 | Corpus | Type: Article | 102 | 30.45 |
| 2020-2024 | Corpus | Type: Review | 4 | 1.19 |
| 2020-2024 | Growth | Papers per year, median | 66 |  |
| 2020-2024 | Growth | Papers per year, mean | 67 |  |
| 2020-2024 | Growth | Growth per year, % (95% CI -8.0 to 4.2) | -2.07 |  |
| 2020-2024 | Growth | Doubling time, years (95% CI 16.7 to none) | Inf |  |
| 2020-2024 | Authors | Authors | 891 |  |
| 2020-2024 | Authors | Authors per paper, mean | 3.79 |  |
| 2020-2024 | Authors | Authors per paper, median | 3 |  |
| 2020-2024 | Authors | Largest team | 17 |  |
| 2020-2024 | Authors | Single-authored papers | 47 | 14.03 |
| 2020-2024 | Authors | Authors with one paper | 700 | 78.56 |
| 2020-2024 | Collaboration | Countries (of all authors) | 45 |  |
| 2020-2024 | Collaboration | Papers with a country | 331 | 98.81 |
| 2020-2024 | Collaboration | Papers with authors in several countries | 35 | 10.57 |
| 2020-2024 | Collaboration | Institutions | 294 |  |
| 2020-2024 | Content | Author keywords | 1,209 |  |
| 2020-2024 | Content | Author keywords per paper that has them, mean | 8.01 |  |
| 2020-2024 | Content | Papers without author keywords | 0 | 0 |
| 2020-2024 | Citations | Citations | 5,911 |  |
| 2020-2024 | Citations | Citations per paper, mean | 17.64 |  |
| 2020-2024 | Citations | Citations per paper, median | 8 |  |
| 2020-2024 | Citations | Citations per paper per year since publication, mean | 3.56 |  |
| 2020-2024 | Citations | Uncited papers | 27 | 8.06 |
| 2020-2024 | Citations | h-index of the corpus | 37 |  |
| 2020-2024 | Citations | Citations of the most cited 10% of papers | 3,063 | 51.82 |
| 2020-2024 | References | Cited references, distinct as written | 5,272 |  |
| 2020-2024 | References | Papers without references | 5 | 1.49 |
| 2020-2024 | Completeness | Papers with authors | 335 | 100 |
| 2020-2024 | Completeness | Papers with a year | 335 | 100 |
| 2020-2024 | Completeness | Papers with a source | 335 | 100 |
| 2020-2024 | Completeness | Papers with a title | 335 | 100 |
| 2020-2024 | Completeness | Papers with an abstract | 333 | 99.40 |
| 2020-2024 | Completeness | Papers with author keywords | 335 | 100 |
| 2020-2024 | Completeness | Papers with addresses | 335 | 100 |
| 2020-2024 | Completeness | Papers with a DOI | 334 | 99.70 |
| 2020-2024 | Completeness | Papers with references | 330 | 98.51 |
| 2020-2024 | Completeness | Papers with a citation count | 335 | 100 |
| 2025-2026 | Corpus | Papers | 118 |  |
| 2025-2026 | Corpus | First year | 2025 |  |
| 2025-2026 | Corpus | Last year | 2026 |  |
| 2025-2026 | Corpus | Years with papers | 2 |  |
| 2025-2026 | Corpus | Median year | 2026 |  |
| 2025-2026 | Corpus | Peak year | 2026 |  |
| 2025-2026 | Corpus | Papers in the peak year | 71 | 60.17 |
| 2025-2026 | Corpus | Sources | 8 |  |
| 2025-2026 | Corpus | Type: Conference-paper | 72 | 61.02 |
| 2025-2026 | Corpus | Type: Article | 41 | 34.75 |
| 2025-2026 | Corpus | Type: Review | 5 | 4.24 |
| 2025-2026 | Authors | Authors | 372 |  |
| 2025-2026 | Authors | Authors per paper, mean | 3.53 |  |
| 2025-2026 | Authors | Authors per paper, median | 3 |  |
| 2025-2026 | Authors | Largest team | 9 |  |
| 2025-2026 | Authors | Single-authored papers | 17 | 14.41 |
| 2025-2026 | Authors | Authors with one paper | 341 | 91.67 |
| 2025-2026 | Collaboration | Countries (of all authors) | 37 |  |
| 2025-2026 | Collaboration | Papers with a country | 116 | 98.31 |
| 2025-2026 | Collaboration | Papers with authors in several countries | 22 | 18.97 |
| 2025-2026 | Collaboration | Institutions | 150 |  |
| 2025-2026 | Content | Author keywords | 612 |  |
| 2025-2026 | Content | Author keywords per paper that has them, mean | 8.75 |  |
| 2025-2026 | Content | Papers without author keywords | 0 | 0 |
| 2025-2026 | Citations | Citations | 253 |  |
| 2025-2026 | Citations | Citations per paper, mean | 2.14 |  |
| 2025-2026 | Citations | Citations per paper, median | 0 |  |
| 2025-2026 | Citations | Citations per paper per year since publication, mean | 1.22 |  |
| 2025-2026 | Citations | Uncited papers | 62 | 52.54 |
| 2025-2026 | Citations | h-index of the corpus | 7 |  |
| 2025-2026 | Citations | Citations of the most cited 10% of papers | 154 | 60.87 |
| 2025-2026 | References | Cited references, distinct as written | 3,459 |  |
| 2025-2026 | References | Papers without references | 0 | 0 |
| 2025-2026 | Completeness | Papers with authors | 118 | 100 |
| 2025-2026 | Completeness | Papers with a year | 118 | 100 |
| 2025-2026 | Completeness | Papers with a source | 118 | 100 |
| 2025-2026 | Completeness | Papers with a title | 118 | 100 |
| 2025-2026 | Completeness | Papers with an abstract | 118 | 100 |
| 2025-2026 | Completeness | Papers with author keywords | 118 | 100 |
| 2025-2026 | Completeness | Papers with addresses | 118 | 100 |
| 2025-2026 | Completeness | Papers with a DOI | 118 | 100 |
| 2025-2026 | Completeness | Papers with references | 118 | 100 |
| 2025-2026 | Completeness | Papers with a citation count | 118 | 100 |

The figure of this table, `plot(by_period, table = "periods_describe")`,
draws only the completeness of the fields, so the periods are drawn
through their fits below.

The growth within each period shows the turn that the single rate hid:
32.10% a year in 2015-2019 (13.4 to 53.8), then -2.07% in 2020-2024
(-8.0 to 4.2), an output that no longer grows; 2010-2014 is too small to
say (-16.4 to 69.5). Over the same periods the venues fill out (from 8
sources to all 11), journal articles rise from 7.78% of the papers to
30.45%, and papers with authors in several countries from 1.11% to
10.57%, while teams grow only from 3.27 to 3.79 authors per paper. The
citations per paper fall from period to period because the later papers
have had fewer years to be cited, so periods are not compared on them.

### Fits by period

The overview by period holds no fits, so each full period of five years
is described on its own with `span`, which takes the papers of the other
years out first. The two years 2025-2026 are left out: an author has
less time in two years to write a second paper, so their Lotka exponent
cannot be set beside those of five years.

\
`early``  ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2014``)``)`\
`middle`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2019``)``)`\
`late``   ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``2024``)``)`

Lotka’s law in each period:

\
`lotka_early`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``early``, ``"lotka_fit"``)`\
`lotka_early`

| measure             |    value |
|:--------------------|---------:|
| beta                |     2.48 |
| constant            |    0.568 |
| r_squared           |    0.921 |
| ks_beta2_statistic  |    0.223 |
| ks_beta2_p_value    | 9.99e-04 |
| ks_fitted_statistic |   0.0197 |
| ks_fitted_p_value   |    0.125 |
| beta_mle            |     2.96 |
| beta_mle_low        |     2.65 |
| beta_mle_high       |     3.28 |

\
`lotka_middle`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``middle``, ``"lotka_fit"``)`\
`lotka_middle`

| measure             |    value |
|:--------------------|---------:|
| beta                |     2.82 |
| constant            |    0.804 |
| r_squared           |    0.989 |
| ks_beta2_statistic  |    0.179 |
| ks_beta2_p_value    | 9.99e-04 |
| ks_fitted_statistic |   0.0298 |
| ks_fitted_p_value   | 9.99e-04 |
| beta_mle            |     2.84 |
| beta_mle_low        |     2.65 |
| beta_mle_high       |     3.03 |

\
`lotka_late`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``late``, ``"lotka_fit"``)`\
`lotka_late`

| measure             |    value |
|:--------------------|---------:|
| beta                |     2.69 |
| constant            |    0.757 |
| r_squared           |    0.953 |
| ks_beta2_statistic  |    0.178 |
| ks_beta2_p_value    | 9.99e-04 |
| ks_fitted_statistic |   0.0103 |
| ks_fitted_p_value   |    0.173 |
| beta_mle            |     2.76 |
| beta_mle_low        |     2.63 |
| beta_mle_high       |     2.90 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``early``, table ``=`` ``"lotka"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``middle``, table ``=`` ``"lotka"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``late``, table ``=`` ``"lotka"``)`

![From left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/lotka-periods-plot-1.png)![From
left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/lotka-periods-plot-2.png)![From
left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/lotka-periods-plot-3.png)

From left to right: 2010-2014, 2015-2019 and 2020-2024.

The maximum-likelihood exponent falls from 2.96 (2.65 to 3.28) to 2.84
(2.65 to 3.03) and 2.76 (2.63 to 2.90): in each later period a larger
part of the authors write more than one paper. The intervals overlap, so
the fall is a direction, not a settled change. Each exponent is above
that of all the years (2.65), since five years leave less time for
several papers than twenty.

Bradford’s law and the concentration of the papers on sources follow.
The concentration is the Gini coefficient, twice the area between the
Lorenz curve and the line of equal shares; the Herfindahl-Hirschman
index, the sum of the squared shares of the sources; and
`effective_entries`, one over that index, the number of equal sources
that would be as concentrated.

\
`zones_early`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``early``, ``"bradford_zones"``)`\
`zones_early`

| zone   | sources | percent_sources | papers | percent_papers |
|:-------|--------:|----------------:|-------:|---------------:|
| Zone 1 |       1 |           12.50 |     46 |          51.11 |
| Zone 2 |       1 |           12.50 |     18 |             20 |
| Zone 3 |       6 |              75 |     26 |          28.89 |

\
`zones_middle`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``middle``, ``"bradford_zones"``)`\
`zones_middle`

| zone   | sources | percent_sources | papers | percent_papers |
|:-------|--------:|----------------:|-------:|---------------:|
| Zone 1 |       1 |            9.09 |     78 |          37.86 |
| Zone 2 |       3 |           27.27 |     65 |          31.55 |
| Zone 3 |       7 |           63.64 |     63 |          30.58 |

\
`zones_late`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``late``, ``"bradford_zones"``)`\
`zones_late`

| zone   | sources | percent_sources | papers | percent_papers |
|:-------|--------:|----------------:|-------:|---------------:|
| Zone 1 |       1 |            9.09 |    112 |          33.43 |
| Zone 2 |       3 |           27.27 |    113 |          33.73 |
| Zone 3 |       7 |           63.64 |    110 |          32.84 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``early``, table ``=`` ``"bradford"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``middle``, table ``=`` ``"bradford"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``late``, table ``=`` ``"bradford"``)`

![From left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/bradford-periods-plot-1.png)![From
left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/bradford-periods-plot-2.png)![From
left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/bradford-periods-plot-3.png)

From left to right: 2010-2014, 2015-2019 and 2020-2024.

\
`concentration_early`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``early``, ``"concentration_sources"``)`\
`concentration_early`

| measure                  | value |
|:-------------------------|------:|
| entries                  |     8 |
| papers                   |    90 |
| gini                     | 0.583 |
| hhi                      | 0.323 |
| effective_entries        |  3.10 |
| top_1_percent_share      | 51.11 |
| top_5_percent_share      | 51.11 |
| top_10_percent_share     | 51.11 |
| entries_for_half         |     1 |
| percent_entries_for_half | 12.50 |

\
`concentration_middle`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``middle``, ``"concentration_sources"``)`\
`concentration_middle`

| measure                  | value |
|:-------------------------|------:|
| entries                  |    11 |
| papers                   |   206 |
| gini                     | 0.482 |
| hhi                      | 0.196 |
| effective_entries        |  5.09 |
| top_1_percent_share      | 37.86 |
| top_5_percent_share      | 37.86 |
| top_10_percent_share     | 49.51 |
| entries_for_half         |     3 |
| percent_entries_for_half | 27.27 |

\
`concentration_late`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``late``, ``"concentration_sources"``)`\
`concentration_late`

| measure                  | value |
|:-------------------------|------:|
| entries                  |    11 |
| papers                   |   335 |
| gini                     | 0.439 |
| hhi                      |  0.17 |
| effective_entries        |  5.87 |
| top_1_percent_share      | 33.43 |
| top_5_percent_share      | 33.43 |
| top_10_percent_share     | 46.87 |
| entries_for_half         |     3 |
| percent_entries_for_half | 27.27 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``early``, table ``=`` ``"concentration_sources"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``middle``, table ``=`` ``"concentration_sources"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``late``, table ``=`` ``"concentration_sources"``)`

![From left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/concentration-periods-plot-1.png)![From
left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/concentration-periods-plot-2.png)![From
left to right: 2010-2014, 2015-2019 and
2020-2024.](field-development_files/figure-html/concentration-periods-plot-3.png)

From left to right: 2010-2014, 2015-2019 and 2020-2024.

The papers spread over more venues. In 2010-2014 the core source holds
51.11% of the papers and the eight sources fall into zones of 1, 1 and
6, too few for Bradford’s progression; from 2015-2019 the zones are 1, 3
and 7, and the core’s share falls to 37.86% and then 33.43%. The
effective number of sources rises from 3.10 to 5.09 and 5.87, the Gini
coefficient falls from 0.583 to 0.439, and the Lorenz curves move
towards the line of equal shares. The field began in one conference and
now spreads its papers over all eleven venues.

## Trends

`field(ct, analysis = "trends")` follows the field year by year through
21 indicators of all its papers together. Each is tested for a rising or
falling trend by the Mann-Kendall test, with Sen’s slope as its size,
and again with a correction for serial dependence. The correction needs
a value in every year, and 2008 has no paper, so the trends are read
from 2010, the first year with more than ten papers. The line that
begins `field_status:` says how the cited references were read.

\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``)`\
`#> field_status: 17,776 references in 735 papers; 10,030 distinct cited works (identity "work"); 394 references without a year; 0 that name no work (no letter but a year or a page); 66 keys held references with different DOIs (as parsed) and were split by DOI`\
`field_trend`

**Field status, 2010 to 2026: 21 indicators over 17 years; 12 rising, 3
falling, 6 with no trend shown**

Mann-Kendall test of each yearly series, p not adjusted for the number
of tests; a trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2010 | 2026 | change a year (95% interval) | p | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Output | Papers | 17 | 71 | +4 (2.5 to 5) | \< 0.001 | rising |
| Collaboration | Multi-authored papers, percent (degree of collaboration) | 13 of 17 (76.5%) | 59 of 71 (83.1%) | +0.429 (-0.35 to 1.47) | 0.248 | no trend shown |
| Collaboration | Authors per paper (collaborative index) | 3.24 | 3.49 | +0.0386 (-0.0135 to 0.0841) | 0.076 | no trend shown |
| Collaboration | Collaborative coefficient | 0.55 | 0.58 | +0.00572 (-0.0021 to 0.0129) | 0.177 | no trend shown |
| Collaboration | Papers with authors in several countries, percent | 0 of 17 (0.0%) | 14 of 70 (20.0%) | +1.14 (0.616 to 1.47) | \< 0.001 | rising |
| Community | First-time authors, percent of the year's authors | 32 of 43 (74.4%), in 2011 | 168 of 240 (70.0%) | -1.08 (-2.03 to -0.218) | 0.026 | falling |
| References | References per paper | 7.25 | 35.13 | +1.74 (1.28 to 2.15) | \< 0.001 | rising |
| References | References of the last 5 years, percent (Price's index) | 67.5% | 39.3% | -1.2 (-1.63 to -0.546) | \< 0.001 | falling |
| References | Age of the references, mean, years | 7.15 | 9.68 | +0.167 (0.127 to 0.23) | \< 0.001 | rising |
| References | Age of the references, median, years | 4.00 | 7.00 | +0.1 (0 to 0.167) | \< 0.001 | rising |
| Themes | Distinct keywords (size of the vocabulary) | 95 | 408 | +21.8 (15 to 26) | \< 0.001 | rising |
| Themes | Keywords per paper | 7.18 | 8.65 | +0.0844 (0.0118 to 0.126) | 0.027 | rising |
| Themes | Distinct keywords per paper | 5.59 | 5.75 | -0.018 (-0.0617 to 0.0385) | 0.564 | no trend shown |
| Themes | Distinct keywords expected in 11 papers (rarefied) | 64.33 | 79.47 | +0.829 (0.245 to 1.43) | 0.002 | rising |
| Themes | Keyword diversity: effective number (Hill 1, exp of Shannon's entropy) | 72.24 | 252.98 | +12.3 (9.31 to 15.1) | \< 0.001 | rising |
| Themes | Keyword diversity: effective number (Hill 2, inverse of Simpson's index) | 35.61 | 68.37 | +2.07 (1.57 to 2.53) | \< 0.001 | rising |
| Themes | Keyword evenness (Pielou's J) | 0.94 | 0.92 | -0.00189 (-0.00316 to -0.000615) | 0.022 | falling |
| Themes | Keywords shared with the year before (stability index) | 0.10, in 2011 | 0.13 | +0.00365 (0.00192 to 0.00702) | 0.009 | rising |
| Themes | New keywords, percent of the year's keywords | 44 of 58 (75.9%), in 2011 | 328 of 408 (80.4%) | -0.627 (-1.19 to 0.026) | 0.052 | no trend shown |
| Openness | Open-access papers, percent | 0 of 17 (0.0%) | 64 of 71 (90.1%) | +5.14 (3.69 to 6.82) | \< 0.001 | rising |
| Openness | Papers acknowledging funding, percent | 8 of 17 (47.1%) | 23 of 71 (32.4%) | -0.159 (-1.16 to 1.13) | 0.839 | no trend shown |

`ticks = 5` labels every fifth year of the axis, on the multiples of
five:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, ticks ``=`` ``5``)`

![](field-development_files/figure-html/trends-ticks-1.png)

`rolling = 3` draws over each yearly series the mean of the three years
centred on each year, in black, with the yearly values faint beneath it;
the tests are those of the single years:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"collaboration"``, ``"openness"``)``, rolling ``=`` ``3``, ticks ``=`` ``5``)`

![](field-development_files/figure-html/trends-rolling-1.png)

Twelve indicators rise, three fall and six show no trend, and no trend
is marked “not after the correction”. The field cites more and older
work (references per paper from 7.25 to 35.13, their mean age from 7.15
to 9.68 years) and becomes open (open-access papers from none to 90.1%),
while the size of teams shows no trend (p = 0.076). The rolling mean
shows what the yearly scatter hides: international co-authorship climbs
from 2014 on, and open access rises fast from 2016 to 2019 and more
slowly after.

`measure` names a section, as above, or one indicator:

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
| Themes | Distinct keywords expected in as many papers as the smallest year has (rarefied) | `"rarefied_keywords"` |
| Themes | Keyword diversity: effective number (Hill 1, exp of Shannon’s entropy) | `"keyword_diversity"` |
| Themes | Keyword diversity: effective number (Hill 2, inverse of Simpson’s index) | `"keyword_diversity_2"` |
| Themes | Keyword evenness (Pielou’s J) | `"keyword_evenness"` |
| Themes | Keywords shared with the year before (stability index) | `"keyword_stability"` |
| Themes | New keywords, percent of the year’s keywords | `"new_keywords"` |
| Openness | Open-access papers, percent | `"open_access"` |
| Openness | Papers acknowledging funding, percent | `"funding_acknowledged"` |

## Sensitivity

Two choices can change the reading: the length of the periods and the
last year. Periods of ten years:

\
`by_decade`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, every ``=`` ``10``)`\
`decades`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_decade``, ``"periods_describe"``)`\
`decades`

| period | section | measure | value | percent |
|:---|:---|:---|---:|---:|
| 2007-2009 | Corpus | Papers | 11 |  |
| 2007-2009 | Corpus | First year | 2007 |  |
| 2007-2009 | Corpus | Last year | 2009 |  |
| 2007-2009 | Corpus | Years with papers | 2 |  |
| 2007-2009 | Corpus | Median year | 2009 |  |
| 2007-2009 | Corpus | Peak year | 2009 |  |
| 2007-2009 | Corpus | Papers in the peak year | 8 | 72.73 |
| 2007-2009 | Corpus | Sources | 2 |  |
| 2007-2009 | Corpus | Type: Conference-paper | 11 | 100 |
| 2007-2009 | Authors | Authors | 30 |  |
| 2007-2009 | Authors | Authors per paper, mean | 3.27 |  |
| 2007-2009 | Authors | Authors per paper, median | 3 |  |
| 2007-2009 | Authors | Largest team | 9 |  |
| 2007-2009 | Authors | Single-authored papers | 3 | 27.27 |
| 2007-2009 | Authors | Authors with one paper | 25 | 83.33 |
| 2007-2009 | Collaboration | Countries (of all authors) | 2 |  |
| 2007-2009 | Collaboration | Papers with a country | 11 | 100 |
| 2007-2009 | Collaboration | Papers with authors in several countries | 1 | 9.09 |
| 2007-2009 | Collaboration | Institutions | 13 |  |
| 2007-2009 | Content | Author keywords | 37 |  |
| 2007-2009 | Content | Author keywords per paper that has them, mean | 4.91 |  |
| 2007-2009 | Content | Papers without author keywords | 0 | 0 |
| 2007-2009 | Citations | Citations | 716 |  |
| 2007-2009 | Citations | Citations per paper, mean | 65.09 |  |
| 2007-2009 | Citations | Citations per paper, median | 39 |  |
| 2007-2009 | Citations | Citations per paper per year since publication, mean | 3.50 |  |
| 2007-2009 | Citations | Uncited papers | 0 | 0 |
| 2007-2009 | Citations | h-index of the corpus | 9 |  |
| 2007-2009 | Citations | Citations of the most cited 10% of papers | 377 | 52.65 |
| 2007-2009 | References | Cited references, distinct as written | 77 |  |
| 2007-2009 | References | Papers without references | 1 | 9.09 |
| 2007-2009 | Completeness | Papers with authors | 11 | 100 |
| 2007-2009 | Completeness | Papers with a year | 11 | 100 |
| 2007-2009 | Completeness | Papers with a source | 11 | 100 |
| 2007-2009 | Completeness | Papers with a title | 11 | 100 |
| 2007-2009 | Completeness | Papers with an abstract | 8 | 72.73 |
| 2007-2009 | Completeness | Papers with author keywords | 11 | 100 |
| 2007-2009 | Completeness | Papers with addresses | 11 | 100 |
| 2007-2009 | Completeness | Papers with a DOI | 11 | 100 |
| 2007-2009 | Completeness | Papers with references | 10 | 90.91 |
| 2007-2009 | Completeness | Papers with a citation count | 11 | 100 |
| 2010-2019 | Corpus | Papers | 296 |  |
| 2010-2019 | Corpus | First year | 2010 |  |
| 2010-2019 | Corpus | Last year | 2019 |  |
| 2010-2019 | Corpus | Years with papers | 10 |  |
| 2010-2019 | Corpus | Median year | 2017 |  |
| 2010-2019 | Corpus | Peak year | 2019 |  |
| 2010-2019 | Corpus | Papers in the peak year | 71 | 23.99 |
| 2010-2019 | Corpus | Sources | 11 |  |
| 2010-2019 | Corpus | Type: Conference-paper | 247 | 83.45 |
| 2010-2019 | Corpus | Type: Article | 48 | 16.22 |
| 2010-2019 | Corpus | Type: Review | 1 | 0.338 |
| 2010-2019 | Growth | Papers per year, median | 25.50 |  |
| 2010-2019 | Growth | Papers per year, mean | 30 |  |
| 2010-2019 | Growth | Growth per year, % (95% CI 12.9 to 28.7) | 20.57 |  |
| 2010-2019 | Growth | Doubling time, years (95% CI 2.7 to 5.7) | 3.71 |  |
| 2010-2019 | Authors | Authors | 685 |  |
| 2010-2019 | Authors | Authors per paper, mean | 3.31 |  |
| 2010-2019 | Authors | Authors per paper, median | 3 |  |
| 2010-2019 | Authors | Largest team | 13 |  |
| 2010-2019 | Authors | Single-authored papers | 56 | 18.92 |
| 2010-2019 | Authors | Authors with one paper | 527 | 76.93 |
| 2010-2019 | Collaboration | Countries (of all authors) | 41 |  |
| 2010-2019 | Collaboration | Papers with a country | 293 | 98.99 |
| 2010-2019 | Collaboration | Papers with authors in several countries | 18 | 6.14 |
| 2010-2019 | Collaboration | Institutions | 245 |  |
| 2010-2019 | Content | Author keywords | 1,095 |  |
| 2010-2019 | Content | Author keywords per paper that has them, mean | 7.88 |  |
| 2010-2019 | Content | Papers without author keywords | 0 | 0 |
| 2010-2019 | Citations | Citations | 15,211 |  |
| 2010-2019 | Citations | Citations per paper, mean | 51.39 |  |
| 2010-2019 | Citations | Citations per paper, median | 19 |  |
| 2010-2019 | Citations | Citations per paper per year since publication, mean | 4.62 |  |
| 2010-2019 | Citations | Uncited papers | 19 | 6.42 |
| 2010-2019 | Citations | h-index of the corpus | 66 |  |
| 2010-2019 | Citations | Citations of the most cited 10% of papers | 7,796 | 51.25 |
| 2010-2019 | References | Cited references, distinct as written | 3,024 |  |
| 2010-2019 | References | Papers without references | 9 | 3.04 |
| 2010-2019 | Completeness | Papers with authors | 296 | 100 |
| 2010-2019 | Completeness | Papers with a year | 296 | 100 |
| 2010-2019 | Completeness | Papers with a source | 296 | 100 |
| 2010-2019 | Completeness | Papers with a title | 296 | 100 |
| 2010-2019 | Completeness | Papers with an abstract | 294 | 99.32 |
| 2010-2019 | Completeness | Papers with author keywords | 296 | 100 |
| 2010-2019 | Completeness | Papers with addresses | 295 | 99.66 |
| 2010-2019 | Completeness | Papers with a DOI | 294 | 99.32 |
| 2010-2019 | Completeness | Papers with references | 287 | 96.96 |
| 2010-2019 | Completeness | Papers with a citation count | 296 | 100 |
| 2020-2026 | Corpus | Papers | 453 |  |
| 2020-2026 | Corpus | First year | 2020 |  |
| 2020-2026 | Corpus | Last year | 2026 |  |
| 2020-2026 | Corpus | Years with papers | 7 |  |
| 2020-2026 | Corpus | Median year | 2023 |  |
| 2020-2026 | Corpus | Peak year | 2021 |  |
| 2020-2026 | Corpus | Papers in the peak year | 72 | 15.89 |
| 2020-2026 | Corpus | Sources | 11 |  |
| 2020-2026 | Corpus | Type: Conference-paper | 301 | 66.45 |
| 2020-2026 | Corpus | Type: Article | 143 | 31.57 |
| 2020-2026 | Corpus | Type: Review | 9 | 1.99 |
| 2020-2026 | Growth | Papers per year, median | 66 |  |
| 2020-2026 | Growth | Papers per year, mean | 65 |  |
| 2020-2026 | Growth | Growth per year, % (95% CI -8.7 to 4.5) | -2.29 |  |
| 2020-2026 | Growth | Doubling time, years (95% CI 15.6 to none) | Inf |  |
| 2020-2026 | Authors | Authors | 1,176 |  |
| 2020-2026 | Authors | Authors per paper, mean | 3.72 |  |
| 2020-2026 | Authors | Authors per paper, median | 3 |  |
| 2020-2026 | Authors | Largest team | 17 |  |
| 2020-2026 | Authors | Single-authored papers | 64 | 14.13 |
| 2020-2026 | Authors | Authors with one paper | 938 | 79.76 |
| 2020-2026 | Collaboration | Countries (of all authors) | 50 |  |
| 2020-2026 | Collaboration | Papers with a country | 447 | 98.68 |
| 2020-2026 | Collaboration | Papers with authors in several countries | 57 | 12.75 |
| 2020-2026 | Collaboration | Institutions | 373 |  |
| 2020-2026 | Content | Author keywords | 1,583 |  |
| 2020-2026 | Content | Author keywords per paper that has them, mean | 8.21 |  |
| 2020-2026 | Content | Papers without author keywords | 0 | 0 |
| 2020-2026 | Citations | Citations | 6,164 |  |
| 2020-2026 | Citations | Citations per paper, mean | 13.61 |  |
| 2020-2026 | Citations | Citations per paper, median | 5 |  |
| 2020-2026 | Citations | Citations per paper per year since publication, mean | 2.95 |  |
| 2020-2026 | Citations | Uncited papers | 89 | 19.65 |
| 2020-2026 | Citations | h-index of the corpus | 37 |  |
| 2020-2026 | Citations | Citations of the most cited 10% of papers | 3,485 | 56.54 |
| 2020-2026 | References | Cited references, distinct as written | 7,902 |  |
| 2020-2026 | References | Papers without references | 5 | 1.10 |
| 2020-2026 | Completeness | Papers with authors | 453 | 100 |
| 2020-2026 | Completeness | Papers with a year | 453 | 100 |
| 2020-2026 | Completeness | Papers with a source | 453 | 100 |
| 2020-2026 | Completeness | Papers with a title | 453 | 100 |
| 2020-2026 | Completeness | Papers with an abstract | 451 | 99.56 |
| 2020-2026 | Completeness | Papers with author keywords | 453 | 100 |
| 2020-2026 | Completeness | Papers with addresses | 453 | 100 |
| 2020-2026 | Completeness | Papers with a DOI | 452 | 99.78 |
| 2020-2026 | Completeness | Papers with references | 448 | 98.90 |
| 2020-2026 | Completeness | Papers with a citation count | 453 | 100 |

The turn remains: the output grows by 20.57% a year in 2010-2019 (12.9
to 28.7) and by -2.29% in 2020-2026 (-8.7 to 4.5). `drop = 2026` leaves
out the unfinished last year:

\
`settled`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, drop ``=`` ``2026``)`\
`settled_growth`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``settled``, ``"growth"``)`\
`settled_growth`

| measure | value | conf_low | conf_high | note |
|:---|---:|---:|---:|:---|
| years | 19 |  |  | 2007 to 2025 |
| papers | 689 |  |  |  |
| growth_percent_per_year | 13.00 | 8.87 | 17.28 | fitted to every year (quasi-Poisson regression): the rate to report |
| doubling_time_years | 5.67 | 4.35 | 8.15 | from the fitted rate |
| cagr_percent | 16.52 |  |  | first and last year only: 2007 (3 papers) to 2025 (47 papers) |
| average_growth_percent | 12.27 | -16.22 | 40.75 | mean of 17 year-to-year changes: unstable when a year has few papers |
| dispersion | 4.99 |  |  | of the fit: 1 is Poisson scatter, above 1 the intervals widen |

\
`settled_lotka`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``settled``, ``"lotka_fit"``)`\
`settled_lotka`

| measure             |    value |
|:--------------------|---------:|
| beta                |     2.55 |
| constant            |    0.706 |
| r_squared           |    0.924 |
| ks_beta2_statistic  |    0.159 |
| ks_beta2_p_value    | 9.99e-04 |
| ks_fitted_statistic |   0.0123 |
| ks_fitted_p_value   |    0.039 |
| beta_mle            |     2.63 |
| beta_mle_low        |     2.54 |
| beta_mle_high       |     2.72 |

\
`settled_zones`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``settled``, ``"bradford_zones"``)`\
`settled_zones`

| zone   | sources | percent_sources | papers | percent_papers |
|:-------|--------:|----------------:|-------:|---------------:|
| Zone 1 |       1 |            9.09 |    259 |          37.59 |
| Zone 2 |       3 |           27.27 |    218 |          31.64 |
| Zone 3 |       7 |           63.64 |    212 |          30.77 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``settled``, table ``=`` ``"growth"``, ticks ``=`` ``5``)`

![](field-development_files/figure-html/settled-plot-1.png)

Without 2026 the papers grow by 13.00% a year (8.87% to 17.28%) and
double every 5.67 years (4.35 to 8.15), a little faster, since 2026 lay
below the curve. Lotka’s exponent is 2.63 against 2.65 and the core
holds 37.59% of the papers against 36.97%: these fits hardly depend on
the last year. The life cycle does:

\
`settled_cycle`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``, drop ``=`` ``2026``)`\
`settled_cycle`

**Life cycle 2007 to 2025: K = 880 papers, peak in 2021.5**

| parameter       | estimate | std_error | conf_low | conf_high |
|:----------------|---------:|----------:|---------:|----------:|
| K               |   880.08 |     60.77 |   760.24 |  1,018.81 |
| peak_year       |  2021.49 |     0.356 |  2020.73 |   2022.24 |
| delta_t         |    13.89 |      1.16 |    11.64 |     16.56 |
| peak_papers     |    69.63 |           |          |           |
| year_10_percent |  2014.54 |           |          |           |
| year_90_percent |  2028.43 |           |          |           |
| year_99_percent |  2036.01 |           |          |           |

**fit**

| measure      | value |
|:-------------|------:|
| converged    |     1 |
| iterations   |     1 |
| years        |    19 |
| peak_in_data |     1 |
| r_squared    | 0.939 |
| rmse         |  6.09 |
| aic          | 74.65 |
| bic          | 77.48 |

**fitted**

| year | papers | cumulative | fitted | fitted_cumulative |
|-----:|-------:|-----------:|-------:|------------------:|
| 2007 |      3 |          3 |   2.79 |              8.89 |
| 2008 |      0 |          3 |   3.79 |             12.15 |
| 2009 |      8 |         11 |   5.15 |             16.59 |
| 2010 |     17 |         28 |   6.97 |             22.61 |
| 2011 |     11 |         39 |   9.39 |             30.74 |
| 2012 |     11 |         50 |  12.55 |             41.64 |
| 2013 |     26 |         76 |  16.64 |             56.15 |
| 2014 |     25 |        101 |  21.78 |             75.27 |
| 2015 |     26 |        127 |  28.07 |            100.10 |
| 2016 |     24 |        151 |  35.46 |            131.78 |
| 2017 |     40 |        191 |  43.66 |            171.29 |
| 2018 |     45 |        236 |  52.09 |            219.17 |
| 2019 |     71 |        307 |  59.86 |            275.25 |
| 2020 |     70 |        377 |  65.91 |            338.32 |
| 2021 |     72 |        449 |  69.22 |            406.15 |
| 2022 |     61 |        510 |  69.17 |            475.63 |
| 2023 |     66 |        576 |  65.79 |            543.37 |
| 2024 |     66 |        642 |  59.69 |            606.30 |
| 2025 |     47 |        689 |  51.88 |            662.18 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``settled_cycle``)`

![](field-development_files/figure-html/settled-cycle-plot-1.png)

Without 2026 the ceiling is 880 papers (760 to 1,019) and the peak falls
in 2021.5 (2020.7 to 2022.2), against 1,026 and 2022.4 with it. The 47
papers of 2025, taken as the last year, bend the curve down sooner; the
71 of 2026 lift it. The peak in the early 2020s holds either way, the
ceiling does not.

## Every table and figure

`field(ct, analysis = "all")` runs every analysis of the field in one
call: the description of the corpus, the papers of each year, growth,
the life cycle and the trends.

\
`# Run: data_descriptives(data, every = , span = , drop = )`\
`overview``  ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``)``                              ``# the corpus, every year`\
`by_period`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, every ``=`` ``5``)``                   ``# and by periods of five years`\
`by_decade`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, every ``=`` ``10``)``                  ``# and by decades`\
`early``     ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2014``)``)``        ``# one period, with its fits`\
`settled``   ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, drop ``=`` ``2026``)``                 ``# a year left out`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``overview``)``                                               ``# the name of every table`\
\
`# Tables: get_results(x, "name")`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"growth"``)``                                 ``# growth rate, doubling time`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"growth_fitted"``)``                          ``# papers and fitted papers of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"production"``)``                             ``# papers, share and citations of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"lotka"``)``                                  ``# authors by papers written, and the law`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"lotka_fit"``)``                              ``# the exponent and its tests`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"bradford"``)``                               ``# the sources in their zones`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"bradford_zones"``)``                         ``# the zones`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"bradford_fit"``)``                           ``# the multiplier and the fit`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, ``"concentration_sources"``)``                  ``# Gini, HHI, effective sources`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_period``, ``"periods_describe"``)``                      ``# the corpus in each period`\
\
`# Figures: plot(x, table = , ticks = , rolling = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"growth"``)``                                ``# papers per year and the fitted curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"growth"``, ticks ``=`` ``5``)``                     ``# every fifth year labelled`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"production"``, rolling ``=`` ``3``)``               ``# papers per year, rolling mean`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"lotka"``)``                                 ``# Lotka's law`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"bradford"``)``                              ``# Bradford's law`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"concentration_sources"``)``                 ``# the Lorenz curve of the sources`\
\
`# The field: field(data, analysis = , span = , drop = )`\
`whole``       ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"all"``)``                      ``# every analysis of the field`\
`cycle``       ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``, drop ``=`` ``2026``)``   ``# one analysis, a year left out`\
`ahead``       ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``, forecast ``=`` ``10``)`` ``# the curve drawn ten years ahead`\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                              ``# the main table of each analysis`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"lifecycle"``, table ``=`` ``"fit"``)``       ``# one table of one analysis`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cycle``)``                                              ``# the ceiling, the peak and the duration`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cycle``, table ``=`` ``"fit"``)``                               ``# how well the curve fits`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cycle``, table ``=`` ``"fitted"``)``                            ``# papers and fitted papers of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"status"``)``                      ``# one row per indicator`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"years"``)``                       ``# one row per indicator and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"shares"``)``                      ``# the counts behind the shares`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                     ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"lifecycle"``)``                             ``# the figure of one analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ahead``)``                                                     ``# the curve and the ten years ahead`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, ticks ``=`` ``5``)``                                    ``# every indicator`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` ``"openness"``, rolling ``=`` ``3``)``            ``# one section, rolling mean`
