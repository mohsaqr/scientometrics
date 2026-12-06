# The development of a field over time

A field develops in all its parts at once: it publishes more, draws new
authors, writes in larger teams, cites more and older work, and widens
and settles its vocabulary. Price (1963) described science by the growth
of its output; later work followed the authors who enter a field and
stay in it (Price & Gürsey, 1975; Bettencourt et al., 2008), the size of
teams and their spread over countries (Subramanyam, 1983; Luukkonen et
al., 1992), the age of the references (Price, 1970; Larivière et al.,
2008) and the stability of the vocabulary (Cobo et al., 2011).
Keathley-Herring et al. (2016) reviewed how such indicators have been
used to judge the maturity of a research area. Following a field year by
year is part of the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, and it is how
Saqr, Ng, Oyelere and Tedre (2021) traced the people and ideas of
computational thinking and Apiola et al. (2022) the keyword trends of
computing education research.

This chapter describes the development of the dataset as a whole. It
reads the field through indicators of all its papers together (how many
there are, how they are written, what they cite, the words they use, how
open they are) and asks of each whether it rises or falls over the
years. No author, venue, country or keyword is followed by name: that is
the work of the chapters on each subject.

Everything in this chapter is one subject, the field, and is run in one
way:
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
with the data, `analysis =` and the years to read. Its main analysis
here is `"trends"`; `"growth"` and `"lifecycle"` describe the output
that the trends begin with.

\
`years`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``                                         ``# the first and the last year read`\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)``    ``# the field year by year, tested`\
`field_trend``                                                    ``# its table`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` ``"collaboration"``)``                   ``# the figure of one section`

## What a trend test is here

Each indicator gives one value a year. The series is tested by the
Mann-Kendall test (Mann, 1945; Kendall, 1975), which asks whether the
values rise or fall without assuming a straight line. With $`x_i`$ the
value of year $`t_i`$, its statistic counts the pairs of years in which
the later value is higher, less those in which it is lower:

``` math
S = \sum_{t_i < t_j} \operatorname{sgn}(x_j - x_i), \qquad
\operatorname{Var}(S) = \frac{n(n-1)(2n+5) - \sum_{p} t_p (t_p - 1)(2 t_p + 5)}{18} ,
```

where $`n`$ is the number of years and $`t_p`$ the size of the $`p`$-th
group of tied values. Without ties the p-value is exact, from the
permutation distribution of Kendall’s tau; with ties it comes from the
normal approximation with a continuity correction. The size of the trend
is Sen’s slope, the median of the slopes between all pairs of years
(Theil, 1950; Sen, 1968),

``` math
\hat{\beta} = \operatorname{median}_{t_i < t_j} \frac{x_j - x_i}{t_j - t_i} ,
```

in the unit of the indicator per year (percentage points a year for a
share), with a confidence interval from the ranks of the pairwise slopes
(Gilbert, 1987). A trend is called rising or falling when the p-value is
below `1 - conf_level`, 0.05 by default; a series needs four years with
a value to be tested.

Years that follow each other are seldom independent, and positive
dependence makes the test find trends too often. The test is therefore
repeated after the correction of Hamed and Rao (1998), which multiplies
the variance of $`S`$ by the ratio of the number of years to their
effective number,

``` math
\frac{n}{n^{*}} = 1 + \frac{2}{n(n-1)(n-2)} \sum_{k=1}^{n-1} (n-k)(n-k-1)(n-k-2)\, \rho_k ,
```

where $`\rho_k`$ is the autocorrelation at lag $`k`$ of the ranks of the
series after Sen’s trend is removed, kept only where it is significant.
A trend that disappears with the correction is printed as “not after the
correction”. The correction needs a value in every year between the
first and the last; where a year has none it is not computed, which the
table says in a line under it, and that is not a trend that failed it.

A share rests on a different number of papers each year, which the
Mann-Kendall test ignores. A share is therefore also tested on the
papers themselves: by the Cochran-Armitage test of a linear trend in
proportions (Cochran, 1954; Armitage, 1955), and by the odds ratio a
year from a logistic regression on the year, whose interval is widened
when the years scatter more than papers drawn at random would
(quasi-binomial; McCullagh & Nelder, 1989).

The p-values are not adjusted for the number of indicators tested.
Whether and how to adjust is the reader’s decision, made with `adjust`,
for example `adjust = "BH"` for the false discovery rate (Benjamini &
Hochberg, 1995); the trend is then called on the adjusted p-value. The
test and the slope have been used on yearly series of the literature
before (Marrone, 2020; Curiac et al., 2022).

## The arguments

[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
takes the data, `analysis =`, `plot =`, and the arguments of the
analysis named. Those of `analysis = "trends"`:

| Argument | What it says | Default |
|----|----|----|
| `span` | The papers read, by their year: the first and the last, as `c(2010, 2026)`, both included | every year with a paper |
| `drop` | Years left out inside the span, such as `2026` for a year still under way, or `c(2020, 2021)` | `NULL`, none |
| `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
| `adjust` | An adjustment of the p-values for the number of indicators, a method of [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such as `"BH"` | `"none"` |
| `plot` | Whether to draw the figure as well | `FALSE` |
| `n` | The rows of a long table that are printed; `Inf` for all | 20 |
| `recent` | The age up to which a reference is recent, for Price’s index | 5 |
| `references` | Read the cited references (the slow part) | `TRUE` |
| `cited` | The references of the papers, for data read without them: the table of [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md) | `NULL`, they are in the data |
| `min_papers` | The papers a year needs to be among the years tested | 1 |
| `sample_papers` | The papers the rarefied count of keywords is for | the smallest year |

`span` and `drop` mean the same in every analysis and every verb of the
package: the papers of the other years are taken out first, and the
result is that of the same call on the papers that are left. Nothing is
read from the years outside, so an author or a keyword is new among the
papers kept, and a share is a share of them. Give them to the analysis,
so that the tests are made on the years asked for;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) of the trends
refuses them.

`analysis = "growth"` and `analysis = "lifecycle"` take `span`, `drop`,
`conf_level`, `n` and `plot` as well, and `drop_last` (leave the last
year out of the fit, default `FALSE`); `"lifecycle"` also takes
`forecast`, the years after the last that the fitted curve is drawn to
(default 0).

## Data and corpus

The data are the papers on computational thinking that ship with the
package, taken from OpenAlex on 3 December 2026 from the venues of
computing education research
([`?computational_thinking`](https://pak.dynasite.org/scientometrics/reference/computational_thinking.md)).
The data has no paper from 2008 and few before 2010 (the papers of each
year are in the chapter [Describing a
field](https://pak.dynasite.org/scientometrics/articles/describing-literature.md)),
so the field is read from 2010 to 2026, years without a gap, with
`span`. The papers before 2010 are taken out first, so an author or a
keyword is new among the papers from 2010 on, and what is new has no
value in 2010. The year 2026 was almost over when the data was taken and
is kept; the last section reads the field without it, with `drop`.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`\
`years`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)`

The data has limits that every section below shares. Authors are names
as OpenAlex writes them, not merged, so a first-time author may be a
known author under another spelling; the keywords are those OpenAlex
assigns to a paper, not the authors’ own; and the venues were chosen in
advance, so the field is the field as these venues publish it.

## The field year by year

The field is followed through 21 indicators in six sections: its output,
the papers (Price, 1963); its collaboration, the share of multi-authored
papers (Subramanyam, 1983), the authors per paper (Lawani, 1986), the
collaborative coefficient (Ajiferuke et al., 1988) and the share of
papers with authors in several countries (Luukkonen et al., 1992); its
community, the share of first-time authors (Price & Gürsey, 1975); its
references, the references per paper, Price’s (1970) index and the age
of the references (Larivière et al., 2008); its themes, the size,
diversity and continuity of the keywords (Cobo et al., 2011; Milojević,
2015); and its openness, the shares of open-access papers (Piwowar et
al., 2018) and of papers that acknowledge funding (Costas & van Leeuwen,
2012).

\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)`\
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

The message above the table says what the indicators of the references
rest on: 17,776 references in 735 of the papers, 394 of them without a
year. Twelve indicators rise, three fall and six show no trend, and
every trend called holds after the correction for serial dependence. The
sections below read the table by section, each with its figure. Each
figure draws the yearly values with their 95% interval where the
indicator has one, and Sen’s line, dashed.

The indicators that are shares are also tested on the papers themselves,
with the odds ratio a year:

\
`field_shares`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"shares"``)`\
`field_shares`

| indicator | label | odds_ratio | or_low | or_high | dispersion | chi_squared | p_value |
|:---|:---|---:|---:|---:|---:|---:|---:|
| degree_of_collaboration | Multi-authored papers, percent (degree of collaboration) | 1.04 | 0.99 | 1.09 | 1.00 | 2.96 | 0.0853 |
| international_collaboration | Papers with authors in several countries, percent | 1.15 | 1.08 | 1.24 | 0.827 | 16.73 | 4.32e-05 |
| first_time_authors | First-time authors, percent of the year's authors | 0.947 | 0.912 | 0.982 | 1.92 | 19.48 | 1.02e-05 |
| new_keywords | New keywords, percent of the year's keywords | 0.971 | 0.941 | 1.00 | 2.21 | 8.76 | 0.00308 |
| open_access | Open-access papers, percent | 1.31 | 1.17 | 1.46 | 4.79 | 146.09 | 1.24e-33 |
| funding_acknowledged | Papers acknowledging funding, percent | 0.997 | 0.96 | 1.03 | 0.946 | 0.0363 | 0.849 |

## Production and growth

The output is the first sign of a developing field. In the table above
the papers rise from 17 in 2010 to 71 in 2026, by 4 papers a year (Sen’s
slope, 2.5 to 5). The production, growth and life cycle of the whole
corpus are the subject of [Describing a
field](https://pak.dynasite.org/scientometrics/articles/describing-literature.md);
here they are read on the same years as the trends. The growth is the
papers of each year regressed on the year with a log link
(quasi-Poisson), whose slope gives the yearly rate and the doubling
time.

\
`grown`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``, span ``=`` ``years``)`\
`grown`

**Growth of the production, 2010 to 2026**

| what | value | detail |
|:---|:---|:---|
| Papers | 749 | in 17 years, 2010 to 2026 |
| Growth per year | 9.8% | 95% CI 6.1% to 13.7%; fitted to every year: the rate to report |
| Doubling time | 7.4 years | 95% CI 5.4 years to 11.7 years |
| Compound annual growth (CAGR) | 9.3% | from the first and last year only: 2010 (17 papers) to 2026 (71 papers) |
| Mean of yearly changes | 15.4% | 95% CI -7.5% to 38.4%; unstable when a year has few papers |
| Overdispersion | 4.2 | 1 is Poisson scatter; above 1 the intervals widen |

**Papers per year, observed and fitted**

| year | papers | fitted |
|-----:|-------:|-------:|
| 2010 |     17 |     19 |
| 2011 |     11 |     21 |
| 2012 |     11 |     23 |
| 2013 |     26 |     25 |
| 2014 |     25 |     27 |
| 2015 |     26 |     30 |
| 2016 |     24 |     33 |
| 2017 |     40 |     36 |
| 2018 |     45 |     40 |
| 2019 |     71 |     44 |
| 2020 |     70 |     48 |
| 2021 |     72 |     53 |
| 2022 |     61 |     58 |
| 2023 |     66 |     64 |
| 2024 |     66 |     70 |
| 2025 |     47 |     77 |
| 2026 |     71 |     84 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``grown``)`

![](field-development_files/figure-html/growth-plot-1.png)

From 2010 the output grows by 9.8% a year (95% interval 6.1% to 13.7%)
and doubles every 7.4 years (5.4 to 11.7). The counts scatter 4.2 times
more than Poisson counts would, and the curve does not describe their
shape: they lie well above it from 2019 to 2021 (71, 70 and 72 papers
against 44, 48 and 53 fitted) and below it from 2024 to 2026, where the
curve expects 77 papers in 2025 and 84 in 2026 and the data has 47 and
71.

A logistic curve of the cumulative papers describes growth that slows
towards a ceiling (Meyer et al., 1999): $`K`$ is the papers the field
would reach in all, the peak year is when the yearly output is largest,
and $`\Delta t`$ is the years the field takes from 10% to 90% of $`K`$.

\
`cycle`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``, span ``=`` ``years``)`\
`cycle`

**Life cycle 2010 to 2026: K = 1038 papers, peak in 2022.4**

| parameter       | estimate | std_error | conf_low | conf_high |
|:----------------|---------:|----------:|---------:|----------:|
| K               | 1,037.54 |    105.68 |   833.92 |  1,290.88 |
| peak_year       |   2022.4 |     0.601 |  2021.11 |   2023.69 |
| delta_t         |    16.42 |      1.96 |    12.71 |     21.22 |
| peak_papers     |    69.42 |           |          |           |
| year_10_percent |  2014.19 |           |          |           |
| year_90_percent |  2030.61 |           |          |           |
| year_99_percent |  2039.57 |           |          |           |

**fit**

| measure      | value |
|:-------------|------:|
| converged    |     1 |
| iterations   |     0 |
| years        |    17 |
| peak_in_data |     1 |
| r_squared    | 0.868 |
| rmse         |  8.13 |
| aic          | 77.23 |
| bic          | 79.73 |

**fitted**

| year | papers | cumulative | fitted | fitted_cumulative |
|-----:|-------:|-----------:|-------:|------------------:|
| 2010 |     17 |         17 |   9.36 |             36.24 |
| 2011 |     11 |         28 |  11.97 |             46.85 |
| 2012 |     11 |         39 |  15.22 |             60.39 |
| 2013 |     26 |         65 |  19.20 |             77.54 |
| 2014 |     25 |         90 |  23.98 |             99.06 |
| 2015 |     26 |        116 |  29.58 |            125.78 |
| 2016 |     24 |        140 |  35.93 |            158.48 |
| 2017 |     40 |        180 |  42.85 |            197.84 |
| 2018 |     45 |        225 |  49.98 |            244.25 |
| 2019 |     71 |        296 |  56.81 |            297.70 |
| 2020 |     70 |        366 |  62.71 |            357.57 |
| 2021 |     72 |        438 |  67.03 |            422.60 |
| 2022 |     61 |        499 |  69.22 |            490.92 |
| 2023 |     66 |        565 |  68.97 |            560.22 |
| 2024 |     66 |        631 |  66.34 |            628.06 |
| 2025 |     47 |        678 |  61.66 |            692.21 |
| 2026 |     71 |        749 |  55.52 |            750.89 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cycle``)`

![](field-development_files/figure-html/lifecycle-plot-1.png)

The curve places the peak of the yearly output in 2022.4 (2021.1 to
2023.7), at about 69 papers a year, inside the data, and a ceiling of
1,038 papers (834 to 1,291) for these venues from 2010 on, of which the
749 read are about seven in ten. It explains 86.8% of the variance of
the yearly counts. The two readings agree with the shape of the counts:
rapid growth to 2019, then a plateau. The ceiling is an extrapolation,
and a few more years would move it.

## Collaboration and the community of authors

How the papers are written: by how many authors, from how many
countries, and how many of the year’s authors are new to the field.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"collaboration"``, ``"community"``)``)`

![](field-development_files/figure-html/collaboration-plot-1.png)

Of the collaboration indicators only the international one shows a
trend. The papers with authors in several countries rise from none in
2010 to 20.0% in 2026, by 1.14 percentage points a year, with an odds
ratio of 1.15 a year (1.08 to 1.24); in 2026 they are 14 of the 70
papers with a country. The size of teams does not change enough to be
called a trend: 3.24 authors per paper in 2010 and 3.49 in 2026 (p =
0.076), the share of multi-authored papers 76.5% and 83.1% (p = 0.248),
and the collaborative coefficient 0.55 and 0.58 (p = 0.177). The papers
had more than three authors on average from the start, and the field
opened across borders without growing its teams. The share of first-time
authors falls from 74.4% of the authors of 2011 to 70.0% of those of
2026, by 1.08 percentage points a year (odds ratio 0.947, 0.912 to
0.982): the field keeps more of its authors, although seven in ten of
the authors of a year are still new to it.

## The knowledge base

What the field cites: how many references a paper has, how recent they
are, and how old.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` ``"references"``)`

![](field-development_files/figure-html/references-plot-1.png)

All four indicators move, and together. The references per paper rise
from 7.25 in 2010 to 35.13 in 2026, by 1.74 a year. Price’s index, the
share of references of the last five years, falls from 67.5% to 39.3%;
the mean age of the references rises from 7.15 to 9.68 years, and their
median age from 4 to 7. A young field cites recent work because there is
little older work to cite; this one now cites a literature whose
references are, on average, close to ten years old. References per paper
rise across all of science (Dai et al., 2021), so the size of the
knowledge base says less about this field than its age does.

## The vocabulary

The themes of the field as measured on its keywords taken together,
without following any keyword by name: how many distinct keywords a year
has, how many per paper, how many in the same number of papers each year
(rarefied; Hurlbert, 1971), how evenly they are used (the effective
number of keywords and Pielou’s evenness; Hill, 1973; Pielou, 1966), and
how much a year shares with the year before (the stability index; Small,
1977; Cobo et al., 2011) and how much of it is new.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` ``"themes"``)`

![](field-development_files/figure-html/themes-plot-1.png)

The vocabulary grows. The distinct keywords of a year rise from 95 to
408, and the effective number of keywords from 72.2 to 253.0 (order 1)
and from 35.6 to 68.4 (order 2), in large part because a year has more
papers. The rarefied count removes the number of papers: in the same 11
papers each year the distinct keywords expected rise from 64.3 to 79.5,
so the field also widens the range of what it writes about. The keywords
per paper rise from 7.18 to 8.65, while the distinct keywords per paper
show no trend (5.59 and 5.75, p = 0.564). The keywords are used a little
less evenly (Pielou’s evenness from 0.94 to 0.92). The stability index
rises from 0.10 in 2011 to 0.13 in 2026: a year shares more of its
keywords with the year before than it did, although the figure shows the
index falling back after its high of 2022. The new keywords, the share
of a year’s keywords that the year before did not use, show no trend by
the Mann-Kendall test (75.9% in 2011, 80.4% in 2026, p = 0.052). The
table of shares gives an odds ratio of 0.971 a year (0.941 to 1.00),
whose interval reaches 1, and a Cochran-Armitage p of 0.003. The help of
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
advises reading the odds ratio and its interval, since on many units the
Cochran-Armitage test finds the smallest trend; the units here are
keywords, up to 408 a year. Cobo et al. (2011) read a rising stability
index as a field that consolidates its terminology; here the core of the
vocabulary settles while most of each year’s keywords are still new to
the year before.

## Openness and funding

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` ``"openness"``)`

![](field-development_files/figure-html/openness-plot-1.png)

Open-access papers rise from none in 2010 to 90.1% in 2026, by 5.14
percentage points a year, with an odds ratio of 1.31 a year (1.17 to
1.46). The share of papers that acknowledge funding shows no trend
(47.1% in 2010, 32.4% in 2026, p = 0.839; odds ratio 0.997, 0.960 to
1.03). Open access has risen across all of science (Piwowar et al.,
2018), and the funding field depends on what OpenAlex reads from each
paper.

## Reading the indicators together

From 2010 to 2026 the field grows, then levels off: from 2019 on it
publishes 61 to 72 papers a year, with 47 in 2025. It opens across
countries without growing its teams, keeps more of its authors, cites a
larger and older literature, and widens its vocabulary while its core
settles. Teams, international co-authorship, references per paper and
open access rise across all of science (Wuchty et al., 2007; Dai et al.,
2021; Piwowar et al., 2018), so a rise here describes the field without
showing, by itself, that it matures, and no value of these indicators
marks a field as mature.

## Checking the choices

Two choices can change the verdicts: the years read and the adjustment
of the p-values. Starting the span in 2013 takes out the papers of 2010
to 2012, the first three years of the span and, as the table of growth
shows, its smallest.

\
`later`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2013``, ``2026``)``)`\
`#> field_status: 17,468 references in 698 papers; 9,901 distinct cited works (identity "work"); 389 references without a year; 0 that name no work (no letter but a year or a page); 62 keys held references with different DOIs (as parsed) and were split by DOI`\
`later`

**Field status, 2013 to 2026: 21 indicators over 14 years; 12 rising, 2
falling, 7 with no trend shown**

Mann-Kendall test of each yearly series, p not adjusted for the number
of tests; a trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2013 | 2026 | change a year (95% interval) | p | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Output | Papers | 26 | 71 | +3.8 (0.875 to 5) | 0.013 | rising, not after the correction |
| Collaboration | Multi-authored papers, percent (degree of collaboration) | 23 of 26 (88.5%) | 59 of 71 (83.1%) | +0.387 (-0.408 to 1.41) | 0.298 | no trend shown |
| Collaboration | Authors per paper (collaborative index) | 3.04 | 3.49 | +0.0518 (0.00152 to 0.107) | 0.047 | rising |
| Collaboration | Collaborative coefficient | 0.58 | 0.58 | +0.00631 (-0.00159 to 0.013) | 0.127 | no trend shown |
| Collaboration | Papers with authors in several countries, percent | 0 of 26 (0.0%) | 14 of 70 (20.0%) | +1.26 (0.68 to 1.68) | 0.001 | rising |
| Community | First-time authors, percent of the year's authors | 62 of 74 (83.8%), in 2014 | 169 of 240 (70.4%) | -1.7 (-3.13 to -0.821) | 0.003 | falling |
| References | References per paper | 9.72 | 35.13 | +1.82 (1.23 to 2.53) | \< 0.001 | rising |
| References | References of the last 5 years, percent (Price's index) | 56.1% | 39.3% | -0.605 (-1.19 to -0.302) | \< 0.001 | falling |
| References | Age of the references, mean, years | 7.42 | 9.68 | +0.139 (0.0626 to 0.209) | 0.003 | rising |
| References | Age of the references, median, years | 5.00 | 7.00 | 0 (0 to 0) | 0.045 | rising |
| Themes | Distinct keywords (size of the vocabulary) | 124 | 408 | +20.3 (13 to 28.9) | \< 0.001 | rising |
| Themes | Keywords per paper | 7.08 | 8.65 | +0.0803 (0.0107 to 0.123) | 0.047 | rising |
| Themes | Distinct keywords per paper | 4.77 | 5.75 | 0 (-0.0714 to 0.0752) | 1.000 | no trend shown |
| Themes | Distinct keywords expected in 24 papers (rarefied) | 116.11 | 160.39 | +1.89 (0.16 to 3.23) | 0.019 | rising |
| Themes | Keyword diversity: effective number (Hill 1, exp of Shannon's entropy) | 84.18 | 252.98 | +11.2 (8.61 to 16) | \< 0.001 | rising |
| Themes | Keyword diversity: effective number (Hill 2, inverse of Simpson's index) | 35.49 | 68.37 | +2.05 (1.39 to 2.55) | \< 0.001 | rising |
| Themes | Keyword evenness (Pielou's J) | 0.92 | 0.92 | -0.000813 (-0.00252 to 0.000951) | 0.388 | no trend shown |
| Themes | Keywords shared with the year before (stability index) | 0.13, in 2014 | 0.13 | +0.00271 (-0.000567 to 0.00674) | 0.204 | no trend shown |
| Themes | New keywords, percent of the year's keywords | 105 of 135 (77.8%), in 2014 | 328 of 408 (80.4%) | -0.506 (-1.06 to 0.224) | 0.204 | no trend shown |
| Openness | Open-access papers, percent | 0 of 26 (0.0%) | 64 of 71 (90.1%) | +5.69 (3.72 to 8) | \< 0.001 | rising |
| Openness | Papers acknowledging funding, percent | 9 of 26 (34.6%) | 23 of 71 (32.4%) | +0.303 (-0.835 to 1.14) | 0.830 | no trend shown |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``later``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"collaboration"``, ``"themes"``)``)`

![](field-development_files/figure-html/check-span-plot-1.png)

From 2013, 13 of the 15 trends called from 2010 remain. The falling
evenness of the keywords and the rising stability index are no longer
called (p = 0.388 and 0.204), and the authors per paper become a rising
trend (p = 0.047); the figure draws the two sections where these
verdicts change. The rise of the output is still called but no longer
holds after the correction for serial dependence. The trends of
international co-authorship, the references and open access do not
depend on where the span starts. The values change with the papers read:
the first-time authors of 2026 are 169 of 240 (70.4%) and not 168
(70.0%), because an author whose only earlier paper was before 2013 is
now new.

The year 2026 was not over when the data was taken. Leaving it out with
`drop` reads the same years to 2025:

\
`complete`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, drop ``=`` ``2026``)`\
`#> field_status: 15,282 references in 664 papers; 8,624 distinct cited works (identity "work"); 332 references without a year; 0 that name no work (no letter but a year or a page); 61 keys held references with different DOIs (as parsed) and were split by DOI`\
`complete`

**Field status, 2010 to 2025: 21 indicators over 16 years; 11 rising, 4
falling, 6 with no trend shown**

Mann-Kendall test of each yearly series, p not adjusted for the number
of tests; a trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2010 | 2025 | change a year (95% interval) | p | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Output | Papers | 17 | 47 | +4.2 (2.5 to 5.25) | 0.001 | rising |
| Collaboration | Multi-authored papers, percent (degree of collaboration) | 13 of 17 (76.5%) | 42 of 47 (89.4%) | +0.621 (-0.229 to 1.64) | 0.176 | no trend shown |
| Collaboration | Authors per paper (collaborative index) | 3.24 | 3.57 | +0.055 (-0.00511 to 0.106) | 0.052 | no trend shown |
| Collaboration | Collaborative coefficient | 0.55 | 0.63 | +0.00798 (-0.00159 to 0.0149) | 0.116 | no trend shown |
| Collaboration | Papers with authors in several countries, percent | 0 of 17 (0.0%) | 8 of 46 (17.4%) | +0.942 (0.533 to 1.39) | 0.002 | rising |
| Community | First-time authors, percent of the year's authors | 32 of 43 (74.4%), in 2011 | 107 of 156 (68.6%) | -1.38 (-2.26 to -0.287) | 0.021 | falling |
| References | References per paper | 7.25 | 37.51 | +1.63 (1.2 to 2.16) | \< 0.001 | rising |
| References | References of the last 5 years, percent (Price's index) | 67.5% | 44.8% | -1.14 (-1.77 to -0.436) | \< 0.001 | falling |
| References | Age of the references, mean, years | 7.15 | 9.64 | +0.167 (0.12 to 0.235) | \< 0.001 | rising |
| References | Age of the references, median, years | 4.00 | 6.00 | 0 (0 to 0.167) | 0.004 | rising |
| Themes | Distinct keywords (size of the vocabulary) | 95 | 284 | +21.6 (13.5 to 28.8) | \< 0.001 | rising |
| Themes | Keywords per paper | 7.18 | 8.89 | +0.0806 (-0.00477 to 0.142) | 0.079 | no trend shown |
| Themes | Distinct keywords per paper | 5.59 | 6.04 | -0.0273 (-0.0804 to 0.0303) | 0.321 | no trend shown |
| Themes | Distinct keywords expected in 11 papers (rarefied) | 64.33 | 81.12 | +0.812 (0.116 to 1.42) | 0.009 | rising |
| Themes | Keyword diversity: effective number (Hill 1, exp of Shannon's entropy) | 72.24 | 191.92 | +11.6 (8.97 to 16) | \< 0.001 | rising |
| Themes | Keyword diversity: effective number (Hill 2, inverse of Simpson's index) | 35.61 | 65.64 | +1.98 (1.45 to 2.49) | \< 0.001 | rising |
| Themes | Keyword evenness (Pielou's J) | 0.94 | 0.93 | -0.00209 (-0.00346 to -0.000768) | 0.009 | falling |
| Themes | Keywords shared with the year before (stability index) | 0.10, in 2011 | 0.13 | +0.00462 (0.00201 to 0.00804) | 0.006 | rising |
| Themes | New keywords, percent of the year's keywords | 44 of 58 (75.9%), in 2011 | 214 of 284 (75.4%) | -0.861 (-1.43 to -0.143) | 0.016 | falling |
| Openness | Open-access papers, percent | 0 of 17 (0.0%) | 29 of 47 (61.7%) | +4.77 (3.26 to 6.67) | \< 0.001 | rising |
| Openness | Papers acknowledging funding, percent | 8 of 17 (47.1%) | 20 of 47 (42.6%) | +0.318 (-0.962 to 1.3) | 0.757 | no trend shown |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``complete``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"themes"``, ``"openness"``)``)`

![](field-development_files/figure-html/check-drop-plot-1.png)

Without 2026, eleven indicators rise, four fall and six show no trend,
and every trend called holds after the correction. Two verdicts change,
both among the keywords, which the figure draws: the keywords per paper
no longer rise (p = 0.079), and the new keywords now fall (p = 0.016),
since the turn upwards of 2026 (80.4%, against 75.4% in 2025) is left
out. The other 19 verdicts are those with 2026. The values at the end
move more than the verdicts: 2025 has 47 papers against 71 in 2026, and
61.7% of them are open access against 90.1%, so the last value of a
share depends on the year taken as the last.

Adjusting the p-values of the 21 indicators for the false discovery
rate:

\
`adjusted`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, adjust ``=`` ``"BH"``)`\
`#> field_status: 17,776 references in 735 papers; 10,030 distinct cited works (identity "work"); 394 references without a year; 0 that name no work (no letter but a year or a page); 66 keys held references with different DOIs (as parsed) and were split by DOI`\
`adjusted`

**Field status, 2010 to 2026: 21 indicators over 17 years; 12 rising, 3
falling, 6 with no trend shown**

Mann-Kendall test of each yearly series, p adjusted together (BH); a
trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2010 | 2026 | change a year (95% interval) | adjusted p (BH) | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Output | Papers | 17 | 71 | +4 (2.5 to 5) | 0.001 | rising |
| Collaboration | Multi-authored papers, percent (degree of collaboration) | 13 of 17 (76.5%) | 59 of 71 (83.1%) | +0.429 (-0.35 to 1.47) | 0.274 | no trend shown |
| Collaboration | Authors per paper (collaborative index) | 3.24 | 3.49 | +0.0386 (-0.0135 to 0.0841) | 0.094 | no trend shown |
| Collaboration | Collaborative coefficient | 0.55 | 0.58 | +0.00572 (-0.0021 to 0.0129) | 0.206 | no trend shown |
| Collaboration | Papers with authors in several countries, percent | 0 of 17 (0.0%) | 14 of 70 (20.0%) | +1.14 (0.616 to 1.47) | 0.001 | rising |
| Community | First-time authors, percent of the year's authors | 32 of 43 (74.4%), in 2011 | 168 of 240 (70.0%) | -1.08 (-2.03 to -0.218) | 0.038 | falling |
| References | References per paper | 7.25 | 35.13 | +1.74 (1.28 to 2.15) | \< 0.001 | rising |
| References | References of the last 5 years, percent (Price's index) | 67.5% | 39.3% | -1.2 (-1.63 to -0.546) | \< 0.001 | falling |
| References | Age of the references, mean, years | 7.15 | 9.68 | +0.167 (0.127 to 0.23) | \< 0.001 | rising |
| References | Age of the references, median, years | 4.00 | 7.00 | +0.1 (0 to 0.167) | 0.002 | rising |
| Themes | Distinct keywords (size of the vocabulary) | 95 | 408 | +21.8 (15 to 26) | \< 0.001 | rising |
| Themes | Keywords per paper | 7.18 | 8.65 | +0.0844 (0.0118 to 0.126) | 0.038 | rising |
| Themes | Distinct keywords per paper | 5.59 | 5.75 | -0.018 (-0.0617 to 0.0385) | 0.592 | no trend shown |
| Themes | Distinct keywords expected in 11 papers (rarefied) | 64.33 | 79.47 | +0.829 (0.245 to 1.43) | 0.005 | rising |
| Themes | Keyword diversity: effective number (Hill 1, exp of Shannon's entropy) | 72.24 | 252.98 | +12.3 (9.31 to 15.1) | \< 0.001 | rising |
| Themes | Keyword diversity: effective number (Hill 2, inverse of Simpson's index) | 35.61 | 68.37 | +2.07 (1.57 to 2.53) | \< 0.001 | rising |
| Themes | Keyword evenness (Pielou's J) | 0.94 | 0.92 | -0.00189 (-0.00316 to -0.000615) | 0.035 | falling |
| Themes | Keywords shared with the year before (stability index) | 0.10, in 2011 | 0.13 | +0.00365 (0.00192 to 0.00702) | 0.015 | rising |
| Themes | New keywords, percent of the year's keywords | 44 of 58 (75.9%), in 2011 | 328 of 408 (80.4%) | -0.627 (-1.19 to 0.026) | 0.068 | no trend shown |
| Openness | Open-access papers, percent | 0 of 17 (0.0%) | 64 of 71 (90.1%) | +5.14 (3.69 to 6.82) | \< 0.001 | rising |
| Openness | Papers acknowledging funding, percent | 8 of 17 (47.1%) | 23 of 71 (32.4%) | -0.159 (-1.16 to 1.13) | 0.839 | no trend shown |

Every trend called without the adjustment is still called with it; the
largest adjusted p-value of a trend is 0.038, for the first-time authors
and the keywords per paper. The figures are those of the sections above,
since an adjustment changes the verdicts and not the values.

## Every table and figure of the development of the field

The development of the field is one result of
[`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
and its tables and figures are taken from it in the same way.

\
`# Run: field(data, analysis = , span = , ...)`\
`years``       ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)`\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)``                   ``# the 21 indicators, tested`\
`later``       ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2013``, ``2026``)``)``           ``# other years`\
`complete``    ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, drop ``=`` ``2026``)``      ``# a year left out`\
`adjusted``    ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, adjust ``=`` ``"BH"``)``    ``# p adjusted`\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, plot ``=`` ``TRUE``)``      ``# run and draw`\
`produced``    ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"production"``, span ``=`` ``years``)``               ``# the papers of each year`\
`grown``       ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"growth"``, span ``=`` ``years``)``                   ``# growth rate, doubling time`\
`cycle``       ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"lifecycle"``, span ``=`` ``years``, forecast ``=`` ``10``)`` ``# life cycle, drawn 10 years on`\
\
`# Tables: get_results(x, table = , measure = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``)``                                              ``# every table, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"status"``)``                            ``# one row per indicator: ends, slope, tests`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"status"``, measure ``=`` ``"references"``)``    ``# the indicators of one section`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"years"``)``                             ``# one row per indicator and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"years"``, measure ``=`` ``"papers"``)``         ``# one indicator year by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"shares"``)``                            ``# the shares tested on the papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``grown``, table ``=`` ``"fitted"``)``                                  ``# papers and fitted papers of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``cycle``, table ``=`` ``"fit"``)``                                     ``# how well the logistic curve fits`\
\
`# Figures: plot(x, measure = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``)``                                                     ``# every indicator over the years`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` ``"collaboration"``)``                          ``# the indicators of one section`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"papers"``, ``"open_access"``)``)``               ``# named indicators`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, combined ``=`` ``FALSE``)``                                   ``# one figure per section`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``produced``)``                                                        ``# papers per year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``grown``)``                                                           ``# papers per year with the fitted curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cycle``)``                                                           ``# the logistic curve`

The sections of `measure` are `"output"`, `"collaboration"`,
`"community"`, `"references"`, `"themes"` and `"openness"`; the names of
the 21 indicators are in the table of [Describing a
field](https://pak.dynasite.org/scientometrics/articles/describing-literature.html#trends).

The trends of each subject, entry by entry, are in the chapters on the
[authors](https://pak.dynasite.org/scientometrics/articles/authors.md),
[keywords](https://pak.dynasite.org/scientometrics/articles/keywords.md),
[sources](https://pak.dynasite.org/scientometrics/articles/sources.md),
[countries](https://pak.dynasite.org/scientometrics/articles/countries.md)
and
[institutions](https://pak.dynasite.org/scientometrics/articles/institutions.md),
and the one-call overview of a corpus is in [An overview of a
corpus](https://pak.dynasite.org/scientometrics/articles/overview.md).

## References

Ajiferuke, I., Burrell, Q., & Tague, J. (1988). Collaborative
coefficient: A single measure of the degree of collaboration in
research. *Scientometrics, 14*(5–6), 421–433.
<https://doi.org/10.1007/BF02017100>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Armitage, P. (1955). Tests for linear trends in proportions and
frequencies. *Biometrics, 11*(3), 375–386.
<https://doi.org/10.2307/3001775>

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B (Methodological), 57*(1),
289–300. <https://doi.org/10.1111/j.2517-6161.1995.tb02031.x>

Bettencourt, L. M. A., Kaiser, D. I., Kaur, J., Castillo-Chávez, C., &
Wojick, D. E. (2008). Population modeling of the emergence and
development of scientific fields. *Scientometrics, 75*(3), 495–518.
<https://doi.org/10.1007/s11192-007-1888-4>

Cobo, M. J., López-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
(2011). An approach for detecting, quantifying, and visualizing the
evolution of a research field: A practical application to the Fuzzy Sets
Theory field. *Journal of Informetrics, 5*(1), 146–166.
<https://doi.org/10.1016/j.joi.2010.10.002>

Cochran, W. G. (1954). Some methods for strengthening the common
$`\chi^2`$ tests. *Biometrics, 10*(4), 417–451.
<https://doi.org/10.2307/3001616>

Costas, R., & van Leeuwen, T. N. (2012). Approaching the “reward
triangle”: General analysis of the presence of funding acknowledgments
and “peer interactive communication” in scientific publications.
*Journal of the American Society for Information Science and Technology,
63*(8), 1647–1661. <https://doi.org/10.1002/asi.22692>

Curiac, C.-D., Banias, O., & Micea, M. (2022). Evaluating research
trends from journal paper metadata, considering the research publication
latency. *Mathematics, 10*(2), 233.
<https://doi.org/10.3390/math10020233>

Dai, C., Chen, Q., Wan, T., Liu, F., Gong, Y., & Wang, Q. (2021).
Literary runaway: Increasingly more references cited per academic
research article from 1980 to 2019. *PLoS ONE, 16*(8), e0255849.
<https://doi.org/10.1371/journal.pone.0255849>

Gilbert, R. O. (1987). *Statistical methods for environmental pollution
monitoring*. Van Nostrand Reinhold.

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

Hill, M. O. (1973). Diversity and evenness: A unifying notation and its
consequences. *Ecology, 54*(2), 427–432.
<https://doi.org/10.2307/1934352>

Hurlbert, S. H. (1971). The nonconcept of species diversity: A critique
and alternative parameters. *Ecology, 52*(4), 577–586.
<https://doi.org/10.2307/1934145>

Keathley-Herring, H., Van Aken, E., Gonzalez-Aleu, F., Deschamps, F.,
Letens, G., & Orlandini, P. C. (2016). Assessing the maturity of a
research area: Bibliometric review and proposed framework.
*Scientometrics, 109*(2), 927–951.
<https://doi.org/10.1007/s11192-016-2096-x>

Kendall, M. G. (1975). *Rank correlation methods* (4th ed.). Charles
Griffin.

Larivière, V., Archambault, É., & Gingras, Y. (2008). Long-term
variations in the aging of scientific literature: From exponential
growth to steady-state science (1900–2004). *Journal of the American
Society for Information Science and Technology, 59*(2), 288–296.
<https://doi.org/10.1002/asi.20744>

Lawani, S. M. (1986). Some bibliometric correlates of quality in
scientific research. *Scientometrics, 9*(1–2), 13–25.
<https://doi.org/10.1007/BF02016604>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Luukkonen, T., Persson, O., & Sivertsen, G. (1992). Understanding
patterns of international scientific collaboration. *Science,
Technology, & Human Values, 17*(1), 101–126.
<https://doi.org/10.1177/016224399201700106>

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

Marrone, M. (2020). Application of entity linking to identify research
fronts and trends. *Scientometrics, 122*(1), 357–379.
<https://doi.org/10.1007/s11192-019-03274-x>

McCullagh, P., & Nelder, J. A. (1989). *Generalized linear models* (2nd
ed.). Chapman and Hall. <https://doi.org/10.1007/978-1-4899-3242-6>

Meyer, P. S., Yung, J. W., & Ausubel, J. H. (1999). A primer on logistic
growth and substitution: The mathematics of the Loglet Lab software.
*Technological Forecasting and Social Change, 61*(3), 247–271.
<https://doi.org/10.1016/S0040-1625(99)00021-9>

Milojević, S. (2015). Quantifying the cognitive extent of science.
*Journal of Informetrics, 9*(4), 962–973.
<https://doi.org/10.1016/j.joi.2015.10.005>

Pielou, E. C. (1966). The measurement of diversity in different types of
biological collections. *Journal of Theoretical Biology, 13*, 131–144.
<https://doi.org/10.1016/0022-5193(66)90013-0>

Piwowar, H., Priem, J., Larivière, V., Alperin, J. P., Matthias, L.,
Norlander, B., Farley, A., West, J., & Haustein, S. (2018). The state of
OA: A large-scale analysis of the prevalence and impact of Open Access
articles. *PeerJ, 6*, e4375. <https://doi.org/10.7717/peerj.4375>

Price, D. J. de S. (1963). *Little science, big science*. Columbia
University Press.

Price, D. J. de S. (1970). Citation measures of hard science, soft
science, technology, and nonscience. In C. E. Nelson & D. K. Pollock
(Eds.), *Communication among scientists and engineers* (pp. 3–22). Heath
Lexington Books.

Price, D. J. de S., & Gürsey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciência da
Informação, 4*(1), 27–40.

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>

Small, H. G. (1977). A co-citation model of a scientific specialty: A
longitudinal study of collagen research. *Social Studies of Science,
7*(2), 139–166. <https://doi.org/10.1177/030631277700700202>

Subramanyam, K. (1983). Bibliometric studies of research collaboration:
A review. *Journal of Information Science, 6*(1), 33–38.
<https://doi.org/10.1177/016555158300600105>

Theil, H. (1950). A rank-invariant method of linear and polynomial
regression analysis, I, II, III. *Proceedings of the Koninklijke
Nederlandse Akademie van Wetenschappen, 53*, 386–392, 521–525,
1397–1412.

Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
teams in production of knowledge. *Science, 316*(5827), 1036–1039.
<https://doi.org/10.1126/science.1136099>
