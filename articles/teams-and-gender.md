# Teams

Authorship describes the community of authors of a field: the number of
authors, collaboration, entry, retention and exit, the order of names on
the byline, and the citation impact of teams. Individual authors are
described in [The authors of a
field](https://pak.dynasite.org/scientometrics/articles/authors.md), and
the gender of authors in
[Gender](https://pak.dynasite.org/scientometrics/articles/gender.md).

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Collaboration and newcomers in computing education research are
described in Apiola et al. (2022, 2023).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
Authors are identified by name as written by OpenAlex. Two spellings of
one name count as two authors, which increases the numbers of newcomers,
transients and single-paper authors. Entry and exit refer to the venues
of the corpus.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Trends in the author community

Twelve annual indicators describe the size, productivity, concentration,
renewal, team size and geography of the author community. Each series is
tested with the Mann-Kendall test and Sen’s slope, as defined in [The
development of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#trends).
The series starts in 2009, the first year of an unbroken sequence of
publication years.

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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)`

![](teams-and-gender_files/figure-html/authorship-trends-plot-1.png)

Four indicators increase, two decrease and six show no trend. The number
of authors increases from 26 in 2009 to 240 in 2026, by 13.2 per year
(95% CI 8.33 to 17.8), and the number of countries from 2 to 29. Papers
with authors in several countries increase from 12.5% to 20.0% (0.847
percentage points per year, p = 0.003). First-time authors decrease from
94.1% in 2010 to 70.0% (−1.26 points per year, p = 0.013). The Lotka
exponent of five-year periods decreases from 3.06 to 3.01 (p = 0.036).
Authors per paper (3.75 in 2009, 3.49 in 2026; p = 0.201) and the share
of multi-authored papers (p = 0.129) show no trend.

## Collaboration

The degree of collaboration (Subramanyam, 1983) is the share of papers
with more than one author. The collaborative coefficient (Ajiferuke et
al., 1988) weights each paper by the number of authors and ranges from 0
(single-authored papers only) towards 1.

\
`collaboration`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"collaboration"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``collaboration``)`

![](teams-and-gender_files/figure-html/authorship-collaboration-plot-1.png)

Of the 760 papers, 637 have more than one author (degree of
collaboration 0.838). The mean is 3.56 authors per paper and the
collaborative coefficient 0.584. The degree of collaboration is lowest
in 2012 (0.545, 6 of 11 papers) and highest in 2011 (0.909, 10 of 11
papers). From 2018 the degree is at least 0.8 in every year, with a
maximum of 0.903 in 2021.

## Turnover of authors

The authors of a year form four classes (Price & Gürsey, 1975):
newcomers (first paper, with later papers), transients (papers in that
year only), terminators (earlier papers and no later papers) and
continuants (earlier and later papers). The first and the last year are
unclassified.

\
`turnover`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"turnover"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover``)`

![](teams-and-gender_files/figure-html/authorship-turnover-plot-1.png)

Transients are the largest class in every year, between 44.1% (2015) and
69.2% (2009) of the authors. Continuants range from 0% to 25.6%.
Newcomers decrease from 30.8% in 2009 to 4.5% in 2025, and terminators
reach 20.5% to 21.4% in 2023 to 2025. Both changes partly reflect the
end of the observation period.

`window = 3` restricts earlier and later papers to three years before
and after each year.

\
`turnover_window`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"turnover"``, window ``=`` ``3``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover_window``)`

![](teams-and-gender_files/figure-html/authorship-turnover-window-1.png)

Transients remain the largest class in every year, between 54.65% (2021)
and 72.55% (2010).

## Lotka’s law

Lotka’s law, the estimation methods and the fit to this corpus with
1,000 simulations are described in [The development of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#lotkas-law).
The fit is repeated with another seed and 2,000 simulations.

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

The maximum-likelihood exponent is 2.65 (95% CI 2.56 to 2.74). The
p-values are 0.0005 for $`\beta = 2`$ and 0.012 for the fitted exponent,
against 0.000999 and 0.013 with 1,000 simulations. The result is stable.

## Survival of author cohorts

A cohort contains the authors with a first paper in the same year.
Survival is the share of a cohort still publishing after a given number
of years, estimated with the product-limit estimator (Kaplan & Meier,
1958) and Greenwood confidence limits. Exit occurs in the year after the
last paper; authors with a paper in the last three years of the data
count as active. `burn_in = 1` excludes the cohort of 2007.

\
`survival`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"survival"``, burn_in ``=`` ``1``)`\
`cohorts`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival``, table ``=`` ``"cohorts"``)`\
`cohorts`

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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival``)`

![](teams-and-gender_files/figure-html/authorship-survival-plot-1.png)

The median duration is one year in every cohort from 2009 to 2023.
Single-paper authors account for between 63.0% (2015) and 89.5% (2023)
of a cohort. In the cohorts of 2009 and 2010, 30.8% and 33.3% of the
authors were still publishing after one year. Of the 1,752 authors, 547
have a paper in 2024 or later and count as active; exits of the cohorts
from 2024 to 2026 are not yet observable.

## Newcomers and team freshness

Newcomers are authors with no paper in an earlier year. Node freshness
is the share of the authors of a paper without an earlier joint paper
with a co-author of that paper. Link freshness is the share of author
pairs without an earlier joint paper. Both measures range from 0
(established team) to 1 (new team).

\
`joiners`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"joiners"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners``)`

![](teams-and-gender_files/figure-html/authorship-joiners-plot-1.png)

Newcomers hold 92.7% of the authorships in 2010 and between 58.4% (2023)
and 69.4% (2026) from 2021. From 2011, node freshness ranges from 0.684
(2023) to 0.895 (2016) and link freshness from 0.744 (2023) to 0.947
(2016). In every year from 2011, at least 60% of the multi-authored
papers have no pair of authors with an earlier joint paper.

## Order of names on the byline

Byline positions are informative where authors are ordered by
contribution. Bylines of $`n`$ authors ordered by contribution are
alphabetical by chance in one of $`n!`$ papers. The share ordered
alphabetically on purpose is estimated as
$`(\text{observed} - c)/(1 - c)`$, with $`c`$ the share expected by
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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``order_of_names``)`

![](teams-and-gender_files/figure-html/authorship-order-plot-1.png)

Of the 637 multi-authored papers, 19.5% have alphabetical bylines,
against 16.9% expected by chance; an estimated 3.1% are alphabetical on
purpose. Deliberate alphabetical order is rare in this corpus, and the
first and last positions are interpretable. The peak at eight authors is
one paper of ten.

## Team size and citation impact

Relative team impact (RTI) is the ratio of the mean citations of
multi-authored papers to the mean citations of single-authored papers of
the same year,

``` math
\mathrm{RTI}_t = \frac{\bar c_{T,t}}{\bar c_{S,t}} .
```

The 95% interval is a percentile bootstrap. `min_solo = 5` restricts the
ratio to years with at least five single-authored papers.

\
`impact`` ``<-`` `[`team_impact`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)`(``ct``, min_solo ``=`` ``5``, seed ``=`` ``2026``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``impact``)`

![](teams-and-gender_files/figure-html/team-impact-plot-1.png)

The ratio is available for 13 years (2012 and 2015 to 2026), each with 5
to 13 single-authored papers. Values range from 1.41 (2024) to 10.29
(2019). The interval lies above 1 in 10 of the 13 years and includes 1
in 2015, 2021 and 2024. Multi-authored papers receive more citations;
the small numbers of single-authored papers leave the size of the
difference uncertain. The interval of 2026 has no upper limit, because
114 of the 1,000 resamples contain no cited single-authored paper.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"status"``)``          ``# all statistics of each indicator`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"years"``)``           ``# indicators by year`\
`collaboration``                                  ``# measures of collaboration by year`\
`turnover``                                       ``# classes of authors by year`\
`joiners``                                        ``# newcomers and freshness by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"shares"``)``          ``# counts behind the percentage indicators`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"authors"``)``         ``# most productive authors`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival``, table ``=`` ``"survival"``)``      ``# survival of each cohort by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"authors_per_paper"``)``    ``# one indicator`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"teams"``)``                ``# one group of indicators`\
`impact``                                         ``# relative team impact by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``lotka_again``)``                              ``# observed and fitted distribution`\
[`team_impact`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)`(``ct``, by ``=`` ``"journal"``, seed ``=`` ``2026``)``   ``# relative team impact by venue and year`

## References

Ajiferuke, I., Burell, Q., & Tague, J. (1988). Collaborative
coefficient: A single measure of the degree of collaboration in
research. *Scientometrics, 14*(5–6), 421–433.
<https://doi.org/10.1007/BF02017100>

Apiola, M., Saqr, M., & López-Pernas, S. (2023). The hands that made
computing education research: Top authors, networks, collaboration and
newcomers. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past,
present and future of computing education research: A global
perspective* (pp. 101–119). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_6>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Kaplan, E. L., & Meier, P. (1958). Nonparametric estimation from
incomplete observations. *Journal of the American Statistical
Association, 53*(282), 457–481.
<https://doi.org/10.1080/01621459.1958.10501452>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Price, D. J. de S., & Gürsey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciência da
Informação, 4*(1), 27–40.

Subramanyam, K. (1983). Bibliometric studies of research collaboration:
A review. *Journal of Information Science, 6*(1), 33–38.
<https://doi.org/10.1177/016555158300600105>
