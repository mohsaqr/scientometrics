# The development of a field over time

The development of a field is described by the change in annual output,
in the productivity of authors and in the scattering of papers over
sources. This chapter estimates growth, the life cycle and Lotka’s law
for a whole corpus, compares periods of five years, and tests 21 annual
indicators for trends.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Scientometric studies of research fields cover computational thinking
(Saqr et al., 2021), computing education research (Apiola et al., 2022)
and game concepts in digital learning (Schöbel et al., 2021).

## Data

The corpus `computational_thinking` ships with the package and contains
760 papers with “computational thinking” in the title or abstract,
published from 2007 to 2026 in eleven venues of computing education
research:

- conferences: the ACM Technical Symposium on Computer Science Education
  (SIGCSE), ITiCSE, ICER, Koli Calling, WiPSCE, the Australasian
  Computing Education Conference and CompEd;
- journals: ACM Transactions on Computing Education, Computer Science
  Education, Informatics in Education and the International Journal of
  Computer Science Education in Schools.

The records were retrieved from OpenAlex on 3 December 2026. Editorials,
abstracts of talks and the front matter of proceedings were excluded.
The script `data-raw/computational_thinking.R` in the source of the
package builds the corpus.

Four properties of the corpus affect the analyses:

- The keywords are assigned by OpenAlex from the text of each paper.
  Keywords chosen by the authors are absent.
- Citation counts are those of the retrieval date.
- The year 2026 was incomplete at retrieval.
- No paper was published in 2008.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Growth

Growth is the annual rate of increase in the number of papers. The
number of papers of each year, with 0 for years without papers, is
regressed on the year in a quasi-Poisson model with a log link:

``` math
\log E(n_t) = a + b\, t , \qquad r = 100\,(e^{b} - 1), \qquad T_2 = \frac{\ln 2}{b} ,
```

where $`n_t`$ is the number of papers in year $`t`$, $`r`$ the growth
rate in percent per year and $`T_2`$ the doubling time in years.

\
`overview`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, seed ``=`` ``1``)`\
`growth`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, table ``=`` ``"growth"``)`\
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
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"growth"``)`

![](field-development_files/figure-html/growth-plot-1.png)

Output grows by 12.05% per year (95% CI 8.33% to 15.90%), with a
doubling time of 6.09 years (4.70 to 8.66). The compound rate of 18.12%
depends on the first and last years alone, and the mean of the annual
changes (14.42%, 95% CI −12.69% to 41.53%) is unstable in years with few
papers.

The dispersion of 5.13 indicates a poor fit of a single rate. Output
stays below 30 papers per year until 2016, reaches about 70 in 2019 and
shows no further increase. Observed counts exceed the fitted curve from
2017 to 2023 and fall below the curve from 2024 to 2026 (47 papers in
2025, 81.30 fitted). The low count of 2025 may reflect proceedings
missing from OpenAlex; the output of each venue is given in [The sources
of a
field](https://pak.dynasite.org/scientometrics/articles/sources.md).

## Life cycle

The life cycle is a logistic curve of cumulative output, fitted to the
annual number of papers. The parameters are the ceiling $`K`$, the total
number of papers at saturation; the year of peak annual output; and
$`\Delta t`$, the number of years between 10% and 90% of $`K`$.

\
`cycle`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``)`\
`cycle_parameters`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cycle``, table ``=`` ``"life_cycle"``)`\
`cycle_parameters`

| parameter       | estimate | std_error | conf_low | conf_high |
|:----------------|---------:|----------:|---------:|----------:|
| K               | 1,025.77 |     90.55 |   851.46 |  1,235.78 |
| peak_year       |  2022.37 |     0.532 |  2021.24 |   2023.49 |
| delta_t         |    16.18 |      1.67 |    13.02 |     20.11 |
| peak_papers     |    69.65 |           |          |           |
| year_10_percent |  2014.28 |           |          |           |
| year_90_percent |  2030.46 |           |          |           |
| year_99_percent |  2039.28 |           |          |           |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cycle``)`

![](field-development_files/figure-html/lifecycle-plot-1.png)

The estimated ceiling is 1,026 papers (95% CI 851 to 1,236); the 760
papers published are about three quarters of this number. Annual output
peaks in 2022.4 (2021.2 to 2023.5) at about 70 papers. The interval from
10% to 90% of the ceiling lasts 16.2 years (13.0 to 20.1), from 2014 to
2030. The curve explains 90.9% of the variance of the annual counts. The
peak lies within the observed years. The ceiling is an extrapolation and
depends on the last year ([Sensitivity](#sensitivity)).

## Lotka’s law

Lotka’s law (Lotka, 1926) describes the distribution of papers over
authors: the number of authors with $`x`$ papers is proportional to
$`1/x^{\beta}`$, with $`\beta`$ near 2. The exponent is estimated by
least squares on the logarithms of the shares of authors and of the
numbers of papers (`beta`), and by maximum likelihood (`beta_mle`). The
Kolmogorov-Smirnov statistic (KS) is the maximum distance between the
observed and the theoretical cumulative distributions, for $`\beta = 2`$
(`ks_beta2`) and for the fitted exponent (`ks_fitted`). The p-values are
obtained by simulation. Names are used as recorded in OpenAlex; an
author recorded under two names counts as two authors.

\
`lotka_fit`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, table ``=`` ``"lotka_fit"``)`\
`lotka_fit`

| measure             |    value |
|:--------------------|---------:|
| beta                |     2.47 |
| constant            |     0.63 |
| r_squared           |    0.926 |
| ks_beta2_statistic  |    0.167 |
| ks_beta2_p_value    | 9.99e-04 |
| ks_fitted_statistic |   0.0133 |
| ks_fitted_p_value   |    0.018 |
| beta_mle            |     2.65 |
| beta_mle_low        |     2.56 |
| beta_mle_high       |     2.74 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"lotka"``)`

![](field-development_files/figure-html/lotka-plot-1.png)

A single paper is recorded for 1,361 authors, a share of 0.775; the law
with $`\beta = 2`$ predicts 0.635. Both estimates of the exponent exceed
2: 2.47 by least squares ($`R^2`$ = 0.926) and 2.65 by maximum
likelihood (95% CI 2.56 to 2.74). The distribution departs from the law
with $`\beta = 2`$ (KS 0.167, p = 0.000999). The distance from the
fitted law is small (KS 0.0133) and statistically significant (p =
0.013).

## Periods of five years

### Composition of the corpus by period

`every = 5` describes the corpus in periods of five years.

\
`by_period`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, every ``=`` ``5``)`\
`periods`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_period``, table ``=`` ``"periods_describe"``)`

The table gives the main values of the three complete periods.

| Measure | 2010-2014 | 2015-2019 | 2020-2024 |
|----|----|----|----|
| Papers | 90 | 206 | 335 |
| Sources | 8 | 11 | 11 |
| Journal articles | 7.8% | 19.9% | 30.4% |
| Papers with authors in several countries | 1.1% | 8.4% | 10.6% |
| Authors per paper, mean | 3.27 | 3.33 | 3.79 |
| Growth per year (95% CI) | 19.1% (−16.4 to 69.5) | 32.1% (13.4 to 53.8) | −2.1% (−8.0 to 4.2) |

Journal articles and international co-authorship increase over the three
periods. Output grows fastest in 2015-2019 and is stable in 2020-2024.
Citations per paper are not comparable between periods, because later
papers have had less time to be cited.

### Lotka’s law by period

`span` restricts the corpus to the years given. The period 2025-2026 is
omitted, because two years leave less time for a second paper than five.

\
`early`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2014``)``, seed ``=`` ``1``)`\
`middle`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2019``)``, seed ``=`` ``1``)`\
`late`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``2024``)``, seed ``=`` ``1``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``early``, table ``=`` ``"lotka"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``middle``, table ``=`` ``"lotka"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``late``, table ``=`` ``"lotka"``)`

![Lotka's law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).](field-development_files/figure-html/lotka-periods-plot-1.png)![Lotka's
law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).](field-development_files/figure-html/lotka-periods-plot-2.png)![Lotka's
law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).](field-development_files/figure-html/lotka-periods-plot-3.png)

Lotka’s law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).

The maximum-likelihood exponent is 2.96 in 2010-2014 (95% CI 2.65 to
3.28), 2.84 in 2015-2019 (2.65 to 3.03) and 2.76 in 2020-2024 (2.63 to
2.90), and the confidence intervals overlap. The share of authors with
one paper decreases from 83.1% in 2010-2014 to 77.9% in 2015-2019 and is
78.6% in 2020-2024. The exponents of the periods exceed the exponent of
the whole corpus (2.65), because five years leave less time for several
papers than twenty.

### Scattering over sources by period

Bradford’s law and the measures of concentration are defined in [The
sources of a
field](https://pak.dynasite.org/scientometrics/articles/sources.html#bradford)
([concentration](https://pak.dynasite.org/scientometrics/articles/sources.html#concentration)).

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``early``, table ``=`` ``"bradford"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``middle``, table ``=`` ``"bradford"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``late``, table ``=`` ``"bradford"``)`

![Bradford's law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).](field-development_files/figure-html/bradford-periods-plot-1.png)![Bradford's
law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).](field-development_files/figure-html/bradford-periods-plot-2.png)![Bradford's
law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).](field-development_files/figure-html/bradford-periods-plot-3.png)

Bradford’s law in 2010-2014 (left), 2015-2019 (centre) and 2020-2024
(right).

In 2010-2014 the core zone, SIGCSE, contains 51.11% of the papers, and
the zones contain 1, 1 and 6 sources, too few for an assessment of the
law. In 2015-2019 and 2020-2024 the zones contain 1, 3 and 7 sources,
and the share of the core decreases to 37.86% and 33.43%.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``early``, table ``=`` ``"concentration_sources"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``middle``, table ``=`` ``"concentration_sources"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``late``, table ``=`` ``"concentration_sources"``)`

![Lorenz curves of the sources in 2010-2014 (left), 2015-2019 (centre)
and 2020-2024
(right).](field-development_files/figure-html/concentration-periods-plot-1.png)![Lorenz
curves of the sources in 2010-2014 (left), 2015-2019 (centre) and
2020-2024
(right).](field-development_files/figure-html/concentration-periods-plot-2.png)![Lorenz
curves of the sources in 2010-2014 (left), 2015-2019 (centre) and
2020-2024
(right).](field-development_files/figure-html/concentration-periods-plot-3.png)

Lorenz curves of the sources in 2010-2014 (left), 2015-2019 (centre) and
2020-2024 (right).

The effective number of sources increases from 3.10 to 5.09 and 5.87,
and the Gini coefficient decreases from 0.583 to 0.482 and 0.439. The
concentration of output on one conference decreases over the three
periods.

## Trends in annual indicators

A trend is a monotonic increase or decrease of an annual series. The
following methods apply to the trends of all chapters.

- **Mann-Kendall test** (Mann, 1945). The test compares the values of
  all pairs of years. A trend is reported when the p-value is below
  0.05. The p-values are unadjusted for the number of series unless
  `adjust` is set.
- **Sen’s slope** (Sen, 1968). The slope is the median of the slopes
  between all pairs of years, in units of the series per year, with a
  95% confidence interval.
- **Serial correction.** Dependence between successive years produces
  false trends. The correction of Hamed and Rao (1998) multiplies the
  variance of the test statistic by a ratio estimated from the
  autocorrelation of the ranks of the detrended series. The corrected
  p-value is `serial_p`; `holds` indicates whether a trend remains. On
  short series the correction is uncertain.
- **Odds ratio.** For shares of papers, a quasi-binomial logistic
  regression on the year gives the odds ratio per year with a 95%
  confidence interval. A ratio above 1 indicates an increase.

The serial correction requires a value in every year, and 2008 has no
papers. The series of the other chapters therefore start in 2009, the
first year of an unbroken sequence. The indicators of this section start
in 2010, the first year with more than ten papers.

\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``)`\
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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, ticks ``=`` ``5``)`

![](field-development_files/figure-html/trends-ticks-1.png)

Twelve indicators increase, three decrease and six show no trend. All
fifteen trends remain after correction for serial dependence. References
per paper increase from 7.25 to 35.13 and the mean age of the references
from 7.15 to 9.68 years. The share of open-access papers increases from
0% to 90.1%.

The number of authors per paper shows no trend (p = 0.076). The same
series starts in 2009 in
[Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.md),
with p = 0.201; the difference results from the additional year, in
which eight papers have a mean of 3.75 authors.

`measure` selects a section or an indicator, and `rolling = 3` adds the
centred mean of three years.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"collaboration"``, ``"openness"``)``, rolling ``=`` ``3``, ticks ``=`` ``5``)`

![](field-development_files/figure-html/trends-rolling-1.png)

The rolling mean of international co-authorship increases from 2014. The
rolling mean of open access increases rapidly from 2016 to 2019 and more
slowly thereafter.

## Sensitivity to periods and to the last year

### Periods of ten years

\
`first_decade`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2019``)``)`\
`first_growth`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``first_decade``, table ``=`` ``"growth"``)`\
`first_growth`

| measure | value | conf_low | conf_high | note |
|:---|---:|---:|---:|:---|
| years | 10 |  |  | 2010 to 2019 |
| papers | 296 |  |  |  |
| growth_percent_per_year | 20.57 | 12.95 | 28.71 | fitted to every year (quasi-Poisson regression): the rate to report |
| doubling_time_years | 3.71 | 2.75 | 5.69 | from the fitted rate |
| cagr_percent | 17.21 |  |  | first and last year only: 2010 (17 papers) to 2019 (71 papers) |
| average_growth_percent | 25.61 | -14.67 | 65.89 | mean of 9 year-to-year changes: unstable when a year has few papers |
| dispersion | 1.66 |  |  | of the fit: 1 is Poisson scatter, above 1 the intervals widen |

\
`second_decade`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``2026``)``)`\
`second_growth`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``second_decade``, table ``=`` ``"growth"``)`\
`second_growth`

| measure | value | conf_low | conf_high | note |
|:---|---:|---:|---:|:---|
| years | 7 |  |  | 2020 to 2026 |
| papers | 453 |  |  |  |
| growth_percent_per_year | -2.29 | -8.67 | 4.53 | fitted to every year (quasi-Poisson regression): the rate to report |
| doubling_time_years | Inf | 15.63 | Inf | from the fitted rate |
| cagr_percent | 0.24 |  |  | first and last year only: 2020 (70 papers) to 2026 (71 papers) |
| average_growth_percent | 3.01 | -25.50 | 31.52 | mean of 6 year-to-year changes: unstable when a year has few papers |
| dispersion | 1.25 |  |  | of the fit: 1 is Poisson scatter, above 1 the intervals widen |

Output grows by 20.57% per year in 2010-2019 (95% CI 12.9% to 28.7%) and
by −2.29% in 2020-2026 (−8.7% to 4.5%). The end of growth around 2020
appears with both lengths of period.

### Exclusion of 2026

`drop = 2026` excludes the incomplete last year.

\
`settled`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``ct``, drop ``=`` ``2026``)`\
`settled_growth`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``settled``, table ``=`` ``"growth"``)`\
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
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``settled``, table ``=`` ``"growth"``, ticks ``=`` ``5``)`

![](field-development_files/figure-html/settled-plot-1.png)

Without 2026, output grows by 13.00% per year (95% CI 8.87% to 17.28%)
and doubles every 5.67 years (4.35 to 8.15). Lotka’s exponent is 2.63
(2.65 with 2026), and the core source contains 37.59% of the papers
(36.97% with 2026).

\
`settled_cycle`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``, drop ``=`` ``2026``)`\
`settled_parameters`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``settled_cycle``, table ``=`` ``"life_cycle"``)`\
`settled_parameters`

| parameter       | estimate | std_error | conf_low | conf_high |
|:----------------|---------:|----------:|---------:|----------:|
| K               |   880.08 |     60.77 |   760.24 |  1,018.81 |
| peak_year       |  2021.49 |     0.356 |  2020.73 |   2022.24 |
| delta_t         |    13.89 |      1.16 |    11.64 |     16.56 |
| peak_papers     |    69.63 |           |          |           |
| year_10_percent |  2014.54 |           |          |           |
| year_90_percent |  2028.43 |           |          |           |
| year_99_percent |  2036.01 |           |          |           |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``settled_cycle``)`

![](field-development_files/figure-html/settled-cycle-plot-1.png)

The ceiling of the life cycle decreases to 880 papers (95% CI 760 to
1,019), from 1,026 with 2026, and the peak moves from 2022.4 to 2021.5
(2020.7 to 2022.2). The peak in the early 2020s is robust to the last
year; the ceiling is sensitive to the last year.

## Further tables and figures

\
[`summary`](https://rdrr.io/r/base/summary.html)`(``overview``)``                                  ``# names of all tables`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, table ``=`` ``"growth_fitted"``)``     ``# observed and fitted papers of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, table ``=`` ``"production"``)``        ``# papers, share and citations of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``overview``, table ``=`` ``"lotka"``)``             ``# authors by number of papers, observed and fitted`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``early``, table ``=`` ``"lotka_fit"``)``            ``# Lotka's law in one period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``early``, table ``=`` ``"bradford_zones"``)``       ``# zones of Bradford in one period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``early``, table ``=`` ``"concentration_sources"``)``  ``# concentration in one period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cycle``, table ``=`` ``"fit"``)``                  ``# goodness of fit of the life cycle`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cycle``, table ``=`` ``"fitted"``)``               ``# observed and fitted papers of the life cycle`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"status"``)``         ``# all statistics of each indicator`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"years"``)``          ``# value of each indicator and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"shares"``)``         ``# odds ratio per year of each share`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``overview``, table ``=`` ``"production"``, rolling ``=`` ``3``)``  ``# papers per year with the rolling mean`\
`ahead`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``, forecast ``=`` ``10``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ahead``)``                                        ``# life cycle extended by ten years`

## References

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Lotka, A. J. (1926). The frequency distribution of scientific
productivity. *Journal of the Washington Academy of Sciences, 16*(12),
317–323.

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Schöbel, S., Saqr, M., & Janson, A. (2021). Two decades of game concepts
in digital learning environments: A bibliometric study and research
agenda. *Computers & Education, 173*, 104296.
<https://doi.org/10.1016/j.compedu.2021.104296>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>
