# The development of a field over time

A field develops in all its parts at once: it publishes more, draws new
authors, writes in larger teams, cites more and older work, and changes
its vocabulary. Price (1963) described science by the growth of its
output; later work followed the authors who enter a field and stay in it
(Price & Gürsey, 1975; Bettencourt et al., 2008), the size of teams and
their spread over countries (Subramanyam, 1983; Luukkonen et al., 1992),
the age of the references (Price, 1970; Larivière et al., 2008) and the
stability of the vocabulary (Cobo et al., 2011). Keathley-Herring et
al. (2016) reviewed how such indicators have been used to judge the
maturity of a research area. Following a field year by year is part of
the methodology that López-Pernas, Saqr and Apiola (2023) set out for
the scientometric study of a field, and it is how Saqr, Ng, Oyelere and
Tedre (2021) traced the people and ideas of computational thinking and
Apiola et al. (2022) the keyword trends of computing education research.

The size of the field, its growth rate and its life cycle are described
in the chapter [Describing a
field](https://pak.dynasite.org/scientometrics/articles/describing-literature.md).
This chapter asks one question of every part of the field: does it rise
or fall over the years?

Everything in this chapter is one analysis, `"trends"`, asked of each
subject in the same way: the subject function with the data,
`analysis = "trends"` and the years to read.

\
`years`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)``                                      ``# the first and the last year tested`\
`writers`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)``   ``# the trends of one subject`\
`writers``                                                     ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``writers``)``                                               ``# its figure`

The eight subjects that have a `"trends"` analysis, in the order of this
chapter:

| Subject | What is followed year by year | Its table of tests |
|----|----|----|
| [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md) | 21 indicators of the whole field: output, collaboration, community, references, themes, openness | the main table |
| [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md) | the share of each year’s papers that each of the most productive authors writes | `table = "tests"` |
| [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md) | 12 indicators of the authors as a community: size, productivity, concentration, flows, teams, geography | the main table |
| [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md) | the share of each year’s papers that use each of the most used keywords | `table = "tests"` |
| [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md) | 25 indicators of the keywords as a whole: size, distribution, concentration, continuity, network | the main table |
| [`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md) | the share of each year’s papers that each of the main venues publishes | `table = "tests"` |
| [`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md) | the share of each year’s papers that each of the main countries takes part in | `table = "tests"` |
| [`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md) | the share of each year’s papers that each of the main institutions takes part in | `table = "tests"` |

Three subjects (the field, its authorship and its vocabulary) are
followed through indicators of the whole; the other five through their
entries one by one. Both kinds are tested in the same way.

## What a trend test is here

Each indicator, or each entry, gives one value a year. The series is
tested by the Mann-Kendall test (Mann, 1945; Kendall, 1975), which asks
whether the values rise or fall without assuming a straight line. With
$`x_i`$ the value of year $`t_i`$, its statistic counts the pairs of
years in which the later value is higher, less those in which it is
lower:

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
(quasi-binomial; McCullagh & Nelder, 1989). For an entry that appears in
few papers, Sen’s slope is often 0, because most years have none of its
papers; the odds ratio is then the better measure of its trend.

The p-values are not adjusted for the number of indicators or entries
tested. Whether and how to adjust is the reader’s decision, made with
`adjust`, for example `adjust = "BH"` for the false discovery rate
(Benjamini & Hochberg, 1995); the trend is then called on the adjusted
p-value. The test and the slope have been used on yearly series of the
literature before (Marrone, 2020; Curiac et al., 2022).

## The arguments of the trends analysis

`analysis = "trends"` calls the trends function of the subject, so the
arguments after it are those of that function. Four are shared by all
eight subjects.

| Argument | What it says | Default |
|----|----|----|
| `span` | The first and the last year read, as `c(2010, 2026)`; the papers of other years are left out | every year with a paper |
| `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
| `adjust` | An adjustment of the p-values for the number of tests, a method of [`p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such as `"BH"` | `"none"` |
| `plot` | Whether to draw the figure as well | `FALSE` |

The others belong to some subjects only.

| Subject | Argument | What it says | Default |
|----|----|----|----|
| [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md), [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md), [`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md), [`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md), [`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md) | `n` | How many entries to follow, the most frequent over all years | 20 |
|  | `remove` | Values left out of the count, such as the search term | `NULL` |
|  | `column`, `year`, `sep` | The column read, the column of years, the separator of values | the subject’s own |
| [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md), [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md) | `plus` | Count the Keywords Plus of the database in place of the authors’ keywords | `FALSE` |
| [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md) | `recent` | The age up to which a reference is recent, for Price’s index | 5 |
|  | `references` | Read the cited references (the slow part) | `TRUE` |
| [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md), [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md), [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md) | `min_papers` | The papers a year needs to be among the years tested | 1 |
| [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md), [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md) | `sample_papers` | The papers the rarefied count of keywords is for | the smallest year |
| [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md) | `n` | How many authors are described one by one | 20 |
|  | `period` | The years whose papers make the productivity of a year | 5 |
|  | `window` | The years before and after that make an author a continuant | 3 |
|  | `share`, `buffer`, `detailed` | The top share followed, the last years that count as still publishing, the detailed indicators | 0.1, 3, `FALSE` |
| [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md) | `n` | How many keywords are followed one by one | 20 |
|  | `leading` | The length of the list of most used keywords whose turnover is followed | 10 |
|  | `s`, `gamma` | Kleinberg’s burst model: the rate of a burst and the cost of entering one | 2, 1 |
|  | `survival_years` | The years the survival of keywords is given for | 10 |

## Data and corpus

The data are the papers on computational thinking that ship with the
package: 760 papers from 2007 to 2026 in the venues of computing
education research, taken from OpenAlex on 3 December 2026
([`?computational_thinking`](https://pak.dynasite.org/scientometrics/reference/computational_thinking.md)).
The data has no paper from 2008 and few from 2007 and 2009, so the
trends are tested from 2010 to 2026, years without a gap; the papers
before 2010 are left out, so an author or a keyword is new among the
papers from 2010 on, and what is new has no value in 2010. The year 2026
was almost over when the data was taken and is kept. The subjects
followed entry by entry are asked for their ten largest entries with
`n = 10`: the default, 20, gives a figure of twenty small panels and a
table of entries with a handful of papers each, and the point of each
section is made by the ten.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`\
`years`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)`

The data has limits that every section below shares. Authors are names
as OpenAlex writes them, not merged; the keywords are those OpenAlex
assigns to a paper, not the authors’ own; and the venues were chosen in
advance, so a venue’s share is its share among these venues.

## The field

The field as a whole is followed through 21 indicators of the
literature: its papers (Price, 1963); the share of multi-authored papers
(Subramanyam, 1983), the authors per paper (Lawani, 1986), the
collaborative coefficient (Ajiferuke et al., 1988) and the share of
papers with authors in several countries (Luukkonen et al., 1992); the
share of first-time authors (Price & Gürsey, 1975); the references per
paper, Price’s (1970) index and the age of the references (Larivière et
al., 2008); the size, diversity and continuity of the keywords (Cobo et
al., 2011; Milojević, 2015); and the shares of open-access papers
(Piwowar et al., 2018) and of papers that acknowledge funding (Costas &
van Leeuwen, 2012).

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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``)`

![](field-development_files/figure-html/field-plot-1.png)

Each panel draws the yearly values with their 95% interval and Sen’s
line, dashed. The shares are also tested on the papers themselves, with
the odds ratio a year:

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

Twelve indicators rise, three fall and six show no trend, and every
trend called holds after the correction for serial dependence. The
output grows from 17 papers in 2010 to 71 in 2026, by 4 papers a year
(2.5 to 5). Papers with authors in several countries rise from none to
20.0%, by 1.14 percentage points a year, with an odds ratio of 1.15 a
year (1.08 to 1.24); the size of teams does not change enough to be
called a trend (3.24 authors per paper in 2010, 3.49 in 2026, p =
0.076). The share of first-time authors falls from 74.4% in 2011 to
70.0% (odds ratio 0.947, 0.912 to 0.983): the field keeps more of its
authors. The knowledge base grows and ages: the references per paper
rise from 7.25 to 35.13, Price’s index falls from 67.5% to 39.3%, and
the mean age of the references rises from 7.15 to 9.68 years.
Open-access papers rise from none to 90.1%, while the share that
acknowledges funding shows no trend. Teams, international co-authorship,
references per paper and open access rise across all of science (Wuchty
et al., 2007; Dai et al., 2021; Piwowar et al., 2018), so a rise here
describes the field without showing, by itself, that it matures.

## The authors

The trends of the authors follow each of the ten most productive authors
through the share of each year’s papers that they write, tested as
above.

\
`writers`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`writers_tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``writers``, table ``=`` ``"tests"``)`\
`writers_tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Jennifer L. Albert | 11 | 2010 | 2026 | 0 | 2.82 | 0.146 | 0 | 0.205 | 0.55 | 0.00444 | rising | 0.00444 | yes | 1.12 | 0.991 | 1.27 |
| Aman Kumar Yadav | 16 | 2010 | 2026 | 0 | 2.82 | 0.142 | 0 | 0.286 | 0.305 | 0.113 | no trend shown | 0.113 |  | 1.08 | 0.94 | 1.25 |
| Maya Israel | 18 | 2010 | 2026 | 0 | 1.41 | 0.122 | 0 | 0.303 | 0.56 | 0.0046 | rising | 0.0241 | yes | 1.16 | 0.978 | 1.38 |
| Diana M. Franklin | 18 | 2010 | 2026 | 0 | 1.41 | 0 | 0 | 0.352 | 0.215 | 0.275 | no trend shown | 0.275 |  | 1.01 | 0.886 | 1.14 |
| Merijke Coenraad | 11 | 2010 | 2026 | 0 | 2.82 | 0 | 0 | 0.253 | 0.656 | 0.00117 | rising | 0.0629 | no | 1.59 | 1.28 | 1.98 |
| Nicholas Lytle | 10 | 2010 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.0639 | 0.802 | no trend shown | 0.86 |  | 0.942 | 0.752 | 1.18 |
| Tiffany M. Barnes | 18 | 2010 | 2026 | 0 | 1.41 | 0 | -0.444 | 0.0476 | -0.132 | 0.512 | no trend shown | 0.512 |  | 0.897 | 0.788 | 1.02 |
| Veronica Catete | 12 | 2010 | 2026 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | no trend shown | 1 |  | 0.933 | 0.781 | 1.11 |
| Ashok Ram Basawapatna | 11 | 2010 | 2026 | 5.88 | 0 | -0.295 | -0.699 | 0 | -0.488 | 0.0138 | falling | 0.0138 | yes | 0.762 | 0.654 | 0.887 |
| Alexander Repenning | 20 | 2010 | 2026 | 11.76 | 1.41 | -0.7 | -1.10 | -0.278 | -0.585 | 0.00169 | falling | 0.00169 | yes | 0.785 | 0.709 | 0.87 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``writers``, measure ``=`` ``"percent"``)`

![](field-development_files/figure-html/authors-plot-1.png)

Alexander Repenning, the most productive author, falls from 11.76% of
the papers of 2010 to 1.41% of those of 2026, by 0.7 percentage points a
year (odds ratio 0.785, 0.709 to 0.87), and Ashok Ram Basawapatna falls
with him (odds ratio 0.762, 0.654 to 0.887). Jennifer L. Albert, Maya
Israel and Merijke Coenraad rise, but each less clearly: the odds ratios
of the first two have intervals that hold 1, and Coenraad’s rise, the
steepest by its odds ratio (1.59, 1.28 to 1.98), does not hold after the
correction for serial dependence (p = 0.0629). Several authors have a
Sen’s slope of 0 because they have no paper in most years. The most
productive author of the early years gives way to others, and none of
the ten has more than 2.82% of the papers of 2026.

## The authorship

The authorship of the field is its authors taken together, as a
community: how many there are and how many are new (Price & Gürsey,
1975; Bettencourt et al., 2008), how many papers each writes, how
concentrated their output is in the five years up to each year (Lotka,
1926; Clauset et al., 2009), how many stay from one period to the next
(Price & Gürsey, 1975), and how they write together.

\
`community`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)`\
`community`

**Author status, 2010 to 2026: 12 indicators over 17 years; 5 rising, 2
falling, 5 with no trend shown**

Mann-Kendall test of each yearly series, p not adjusted for the number
of tests; a trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2010 | 2026 | change a year (95% interval) | p | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Size | Authors | 51 | 240 | +13.9 (8 to 19) | \< 0.001 | rising |
| Size | First-time authors, percent of the year's authors | 32 of 43 (74.4%), in 2011 | 168 of 240 (70.0%) | -1.08 (-2.03 to -0.218) | 0.026 | falling |
| Productivity | Papers per author | 0.33 | 0.30 | -0.00414 (-0.00817 to -0.000674) | 0.032 | falling |
| Concentration | Authors with one paper in 5 years, percent | 182 of 219 (83.1%), in 2014 | 714 of 860 (83.0%) | -0.259 (-0.637 to 0.17) | 0.306 | no trend shown |
| Concentration | Lotka exponent of the papers per author in 5 years | 2.96, in 2014 | 3.01 | -0.0192 (-0.0376 to 0.0041) | 0.100 | no trend shown |
| Flows | Continuants (papers before and later), percent of the year's authors | 4 of 69 (5.8%), in 2013 | 35 of 215 (16.3%), in 2023 | +1.26 (0.261 to 1.88) | 0.017 | rising |
| Teams | Authors per paper | 3.24 | 3.49 | +0.0386 (-0.0135 to 0.0841) | 0.076 | no trend shown |
| Teams | Multi-authored papers, percent | 13 of 17 (76.5%) | 59 of 71 (83.1%) | +0.429 (-0.35 to 1.47) | 0.248 | no trend shown |
| Teams | Collaborative coefficient | 0.55 | 0.58 | +0.00572 (-0.0021 to 0.0129) | 0.177 | no trend shown |
| Geography | Papers with authors in several countries, percent | 0 of 17 (0.0%) | 14 of 70 (20.0%) | +1.14 (0.616 to 1.47) | \< 0.001 | rising |
| Geography | Countries per paper | 1.00 | 1.23 | +0.0134 (0.0087 to 0.0173) | \< 0.001 | rising |
| Geography | Countries with an author | 3 | 29 | +1.64 (1.31 to 2) | \< 0.001 | rising |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``community``)`

![](field-development_files/figure-html/authorship-plot-1.png)

The authors of a year grow from 51 in 2010 to 240 in 2026, by 13.9 a
year, and the countries with an author from 3 to 29. Each author writes
fewer papers a year (0.33 in 2010, 0.30 in 2026). Output stays spread
over many occasional authors: 83.0% of the authors of the five years to
2026 have one paper in them, against 83.1% in 2014, the first year with
five years of the span behind it, and no trend is called (p = 0.306).
Lotka’s exponent shows none either (2.96 in 2014, 3.01 in 2026, p =
0.100). Continuants, authors with papers both in the three years before
and in the three years after, rise from 5.8% in 2013, the first year
with three years of the span before it, to 16.3% in 2023, the last year
that has three years after it, by 1.26 percentage points a year (p =
0.017). The indicators of teams and geography are those of the field
above, with the same verdicts. The indicators of a five-year period
overlap from one year to the next, so their tests are less independent
than the years suggest.

## The keywords

The trends of the keywords follow the ten most used keywords through the
share of each year’s papers that use them, the test that Marrone (2020)
and Curiac et al. (2022) apply to the yearly frequency of a topic. The
search term itself, “computational thinking”, is on nearly every paper
and is left out with `remove`.

\
`topics`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``,`\
`                   remove ``=`` ``"computational thinking"``)`\
`#> trends: remove: 1 of 1 values found in keywords; 720 entries left out`\
`topics_tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``topics``, table ``=`` ``"tests"``)`\
`topics_tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| elementary school students | 61 | 2010 | 2026 | 0 | 9.86 | 0.618 | 0.217 | 0.833 | 0.498 | 0.00639 | rising | 0.00639 | yes | 1.06 | 1.01 | 1.12 |
| block-based programming | 47 | 2010 | 2026 | 0 | 9.86 | 0.513 | 0.215 | 0.947 | 0.529 | 0.00445 | rising | 0.00445 | yes | 1.10 | 1.01 | 1.20 |
| programming education | 129 | 2010 | 2026 | 11.76 | 5.63 | 0.456 | -1.11 | 1.33 | 0.118 | 0.542 | no trend shown | 0.537 |  | 0.99 | 0.925 | 1.06 |
| teacher professional development | 118 | 2010 | 2026 | 17.65 | 19.72 | 0.373 | -0.336 | 0.852 | 0.214 | 0.248 | no trend shown | 0.248 |  | 1.03 | 0.985 | 1.08 |
| algorithmic thinking | 44 | 2010 | 2026 | 0 | 14.08 | 0.311 | 0 | 0.872 | 0.331 | 0.0744 | no trend shown | 0.002 |  | 1.07 | 0.976 | 1.18 |
| abstraction | 46 | 2010 | 2026 | 5.88 | 8.45 | 0.0862 | -0.533 | 0.58 | 0.0818 | 0.679 | no trend shown | 0.679 |  | 0.986 | 0.91 | 1.07 |
| K-12 education | 42 | 2010 | 2026 | 0 | 7.04 | 0.0549 | -0.34 | 0.469 | 0.0896 | 0.649 | no trend shown | 0.649 |  | 1.01 | 0.936 | 1.08 |
| Scratch | 48 | 2010 | 2026 | 11.76 | 4.23 | -0.146 | -0.732 | 0.613 | -0.112 | 0.563 | no trend shown | 0.563 |  | 0.964 | 0.885 | 1.05 |
| junior high school students | 47 | 2010 | 2026 | 11.76 | 5.63 | -0.52 | -0.974 | -0.0754 | -0.412 | 0.0217 | falling | 0.0235 | yes | 0.929 | 0.858 | 1.01 |
| computer science education | 109 | 2010 | 2026 | 11.76 | 5.63 | -0.54 | -1.41 | 0.189 | -0.265 | 0.151 | no trend shown | 0.149 |  | 0.943 | 0.888 | 1.00 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``topics``, measure ``=`` ``"percent"``)`

![](field-development_files/figure-html/keywords-plot-1.png)

Two keywords rise and hold after the correction: elementary school
students, from none of the papers of 2010 to 9.86% of those of 2026
(0.618 percentage points a year; odds ratio 1.06, 1.01 to 1.12), and
block-based programming, from none to 9.86% (odds ratio 1.10, 1.01 to
1.20). Junior high school students falls by the Mann-Kendall test (p =
0.0217), but its odds ratio, 0.929, has an interval from 0.858 to 1.01
that holds 1. The other seven, programming education, teacher
professional development, computer science education and Scratch among
them, show no trend: the most used topics of the field hold their share.
The work moves towards younger pupils and the block-based languages
taught to them.

## The vocabulary

The vocabulary is the keywords taken together: how many there are,
rarefied to the same number of papers each year (Hurlbert, 1971;
Milojević, 2015); how unequally they are used (Zhang et al., 2008); how
much the keywords of a year share with those before (Small, 1977;
Bentley, 2008; Cobo et al., 2011; Evans et al., 2016); and the network
of the keywords used on one paper (Watts & Strogatz, 1998).

\
`vocab`` ``<-`` `[`vocabulary`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)`\
`vocab`

**Keyword status, 2010 to 2026: 25 indicators over 17 years; 12 rising,
10 falling, 3 with no trend shown**

Mann-Kendall test of each yearly series, p not adjusted for the number
of tests; a trend is called when p is below 0.05.

Change a year: Sen's slope. A value of another year than its column says
its year.

| section | indicator | 2010 | 2026 | change a year (95% interval) | p | trend |
|:---|:---|:---|:---|:---|:---|:---|
| Size | Distinct keywords (size of the vocabulary) | 95 | 408 | +21.8 (15 to 26) | \< 0.001 | rising |
| Size | Keywords per paper | 7.18 | 8.65 | +0.0844 (0.0118 to 0.126) | 0.027 | rising |
| Size | Papers with keywords, percent | 17 of 17 (100.0%) | 71 of 71 (100.0%) | 0 (0 to 0) | 1.000 | no trend shown |
| Size | Distinct keywords per use (type-token ratio) | 0.78 | 0.66 | -0.00994 (-0.0154 to -0.00237) | 0.010 | falling |
| Size | Distinct keywords expected in 11 papers (rarefied) | 64.33 | 79.47 | +0.829 (0.245 to 1.43) | 0.002 | rising |
| Distribution | Keywords used in one paper only, percent of the year's keywords | 84 of 95 (88.4%) | 343 of 408 (84.1%) | -0.544 (-0.843 to -0.206) | 0.003 | falling |
| Distribution | Zipf exponent of the keyword frequencies | 0.30 | 0.42 | +0.00845 (0.00164 to 0.0143) | 0.017 | rising |
| Distribution | Turnover of the 10 most used keywords, percent | 70.0%, in 2011 | 50.0% | -2 (-3.64 to 0) | 0.030 | falling |
| Concentration | Gini coefficient of the keyword frequencies | 0.21 | 0.31 | +0.00901 (0.00211 to 0.014) | 0.010 | rising |
| Concentration | Repeat rate (Simpson, Herfindahl) | 0.0281 | 0.0146 | -0.000904 (-0.00118 to -0.000639) | \< 0.001 | falling |
| Concentration | Consensus (1 - entropy over its largest value) | 0.0602 | 0.0795 | +0.00189 (0.000615 to 0.00316) | 0.022 | rising |
| Concentration | Effective number of keywords (Hill 1, exp of Shannon's entropy) | 72.24 | 252.98 | +12.3 (9.31 to 15.1) | \< 0.001 | rising |
| Concentration | Effective number of keywords (Hill 2, inverse of the repeat rate) | 35.61 | 68.37 | +2.07 (1.57 to 2.53) | \< 0.001 | rising |
| Continuity | Keywords new to the field, percent of the year's keywords | 44 of 58 (75.9%), in 2011 | 203 of 408 (49.8%) | -2.4 (-2.94 to -1.75) | \< 0.001 | falling |
| Continuity | Keywords not used the year before, percent of the year's keywords | 44 of 58 (75.9%), in 2011 | 328 of 408 (80.4%) | -0.627 (-1.19 to 0.026) | 0.052 | no trend shown |
| Continuity | Keywords shared with the year before (stability index) | 0.10, in 2011 | 0.13 | +0.00365 (0.00192 to 0.00702) | 0.009 | rising |
| Continuity | Rapid discovery (1 - cosine of the keywords present, year on year) | 0.81, in 2011 | 0.76 | -0.00575 (-0.0103 to -0.0023) | 0.009 | falling |
| Continuity | Stability of the core (cosine of the keyword frequencies, year on year) | 0.74, in 2011 | 0.88 | +0.0127 (0.00684 to 0.0182) | 0.002 | rising |
| Continuity | Divergence from the year before (Jensen-Shannon, 0 to 1) | 0.67, in 2011 | 0.58 | -0.0088 (-0.0152 to -0.00499) | 0.003 | falling |
| Network | Pairs of keywords used together (links) | 409 | 2,347 | +134 (94.9 to 156) | \< 0.001 | rising |
| Network | Links per keyword (average degree) | 8.61 | 11.50 | +0.196 (0.115 to 0.286) | \< 0.001 | rising |
| Network | Density of the keyword network | 0.0916 | 0.0283 | -0.00456 (-0.00677 to -0.0026) | \< 0.001 | falling |
| Network | Clustering coefficient of the keyword network | 0.38 | 0.19 | -0.015 (-0.0236 to -0.00842) | \< 0.001 | falling |
| Network | Keywords in the largest component, percent | 100.0% | 100.0% | 0 (0 to 0) | 0.185 | no trend shown |
| Network | Pairs new to the field, percent of the year's pairs | 213 of 227 (93.8%), in 2011 | 1,981 of 2,347 (84.4%) | -0.923 (-1.21 to -0.657) | \< 0.001 | falling |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``vocab``)`

![](field-development_files/figure-html/vocabulary-plot-1.png)

The vocabulary grows beyond what the growth in papers explains: in the
same 11 papers each year, the distinct keywords expected rise from 64.33
to 79.47. Its use becomes more unequal, the Gini coefficient rising from
0.21 to 0.31, and it settles. Keywords new to the field fall from 75.9%
of a year’s keywords in 2011 to 49.8% in 2026, by 2.40 percentage points
a year; the stability of the core, the cosine between the keyword
frequencies of consecutive years, rises from 0.74 to 0.88; the
divergence from the year before falls from 0.67 to 0.58; and the
turnover of the ten most used keywords falls from 70.0% to 50.0%. The
keyword network grows and thins: links per keyword rise from 8.61 to
11.50 while the density falls from 0.0916 to 0.0283 and the clustering
coefficient from 0.38 to 0.19. Every paper has keywords because OpenAlex
assigns them, so the share of papers with keywords says nothing here.
Evans et al. (2016) read a stable core with renewal at the edge as a
mark of a settled field; the indicators describe that pattern, and the
literature gives no value at which a field is mature.

## The sources

The trends of the sources follow each of the ten venues with most papers
through the share of each year’s papers that it publishes.

\
`venues`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`venues_tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``venues``, table ``=`` ``"tests"``)`\
`venues_tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Computer Science Education | 61 | 2010 | 2026 | 5.88 | 16.90 | 0.721 | 0.229 | 1.24 | 0.496 | 0.00699 | rising | 0.00699 | yes | 1.17 | 1.05 | 1.31 |
| Informatics in Education | 63 | 2010 | 2026 | 0 | 9.86 | 0.687 | 0.181 | 1.30 | 0.481 | 0.00894 | rising | 0.00894 | yes | 1.07 | 0.975 | 1.18 |
| ACM Transactions on Computing Education | 40 | 2010 | 2026 | 0 | 12.68 | 0.423 | 0 | 0.851 | 0.32 | 0.0913 | no trend shown | 0.0913 |  | 1.12 | 0.971 | 1.30 |
| International Journal of Computer Science Education in Schools | 33 | 2010 | 2026 | 0 | 0 | 0.413 | 0 | 0.758 | 0.422 | 0.0312 | rising | 0.0312 | yes | 1.06 | 0.945 | 1.19 |
| Koli Calling International Conference on Computing Education Research | 44 | 2010 | 2026 | 0 | 7.04 | 0.285 | 0 | 0.505 | 0.352 | 0.0569 | no trend shown | 0.0569 |  | 1.01 | 0.903 | 1.12 |
| ACM Conference on International Computing Education Research (ICER) | 49 | 2010 | 2026 | 0 | 4.23 | 0 | -0.769 | 0.556 | -0.0226 | 0.934 | no trend shown | 0.934 |  | 0.949 | 0.877 | 1.03 |
| ACM Global Computing Education Conference (CompEd) | 10 | 2010 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.2 | 0.372 | no trend shown | 0.372 |  | 1.08 | 0.792 | 1.49 |
| Workshop in Primary and Secondary Computing Education | 67 | 2010 | 2026 | 0 | 9.86 | -0.426 | -1.39 | 0.615 | -0.141 | 0.457 | no trend shown | 0.457 |  | 0.957 | 0.882 | 1.04 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 106 | 2010 | 2026 | 29.41 | 8.45 | -0.521 | -1.31 | 0.0466 | -0.338 | 0.063 | no trend shown | 0.0638 |  | 0.98 | 0.92 | 1.04 |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 272 | 2010 | 2026 | 64.71 | 30.99 | -1.68 | -2.71 | -0.256 | -0.435 | 0.0168 | falling | 0.0168 | yes | 0.943 | 0.887 | 1.00 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``venues``, measure ``=`` ``"percent"``)`

![](field-development_files/figure-html/sources-plot-1.png)

The field moves away from its first venue. SIGCSE published 64.71% of
the papers of 2010 and 30.99% of those of 2026, a fall of 1.68
percentage points a year (p = 0.0168), although its odds ratio, 0.943,
has an interval that reaches 1.00. Three journals rise by the
Mann-Kendall test: Computer Science Education from 5.88% to 16.90% (odds
ratio 1.17, 1.05 to 1.31), Informatics in Education from none to 9.86%,
and the International Journal of Computer Science Education in Schools,
which has no paper in either end year but more in the years between. The
odds ratios of the last two hold 1, so only the rise of Computer Science
Education is clear on both measures. The other venues show no trend.

## The countries

The trends of the countries follow each of the ten countries with most
papers through the share of each year’s papers that have an author
there.

\
`nations`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`nations_tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``nations``, table ``=`` ``"tests"``)`\
`nations_tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Germany | 33 | 2010 | 2026 | 0 | 11.27 | 0.355 | 0.0694 | 0.673 | 0.507 | 0.00689 | rising | 0.00689 | yes | 1.18 | 1.04 | 1.34 |
| Ireland | 12 | 2010 | 2026 | 0 | 0 | 0.126 | 0 | 0.231 | 0.412 | 0.0351 | rising | 0.0351 | yes | 1.10 | 0.939 | 1.29 |
| Turkey | 28 | 2010 | 2026 | 0 | 1.41 | 0.123 | 0 | 0.556 | 0.405 | 0.0389 | rising | 0.0179 | yes | 1.07 | 0.936 | 1.22 |
| Netherlands | 23 | 2010 | 2026 | 0 | 2.82 | 0.0913 | -0.198 | 0.304 | 0.138 | 0.477 | no trend shown | 0.477 |  | 0.985 | 0.896 | 1.08 |
| Brazil | 13 | 2010 | 2026 | 0 | 1.41 | 0 | 0 | 0.128 | 0.117 | 0.578 | no trend shown | 0.578 |  | 0.961 | 0.826 | 1.12 |
| Finland | 24 | 2010 | 2026 | 5.88 | 2.82 | 0 | -0.25 | 0.317 | 0.0939 | 0.642 | no trend shown | 0.642 |  | 0.988 | 0.893 | 1.09 |
| Spain | 12 | 2010 | 2026 | 0 | 2.82 | 0 | 0 | 0.303 | 0.505 | 0.0116 | rising | 0.0116 | yes | 1.31 | 1.01 | 1.72 |
| Switzerland | 13 | 2010 | 2026 | 0 | 1.41 | 0 | 0 | 0.278 | 0.391 | 0.0522 | no trend shown | 0.0522 |  | 1.13 | 0.919 | 1.39 |
| United Kingdom | 27 | 2010 | 2026 | 0 | 4.23 | 0 | -0.427 | 0.253 | 0.0226 | 0.934 | no trend shown | 0.934 |  | 0.961 | 0.858 | 1.08 |
| United States | 380 | 2010 | 2026 | 82.35 | 38.03 | -2.07 | -3.26 | -0.664 | -0.544 | 0.00178 | falling | 0.00264 | yes | 0.925 | 0.881 | 0.971 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``nations``, measure ``=`` ``"percent"``)`

![](field-development_files/figure-html/countries-plot-1.png)

The United States take part in 82.35% of the papers of 2010 and 38.03%
of those of 2026, a fall of 2.07 percentage points a year (odds ratio
0.925, 0.881 to 0.971) that holds after the correction. Germany rises
from none to 11.27% (odds ratio 1.18, 1.04 to 1.34) and Spain from none
to 2.82% (odds ratio 1.31, 1.01 to 1.72). Ireland and Turkey rise by the
Mann-Kendall test with a Sen’s slope near 0 and odds ratios whose
intervals hold 1; the other countries show no trend. The field, American
at first, now has most of its papers from elsewhere.

## The institutions

The trends of the institutions follow each of the ten institutions with
most papers through the share of each year’s papers that have an author
there.

\
`places`` ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`places_tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``places``, table ``=`` ``"tests"``)`\
`places_tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| University of Florida | 32 | 2010 | 2026 | 0 | 2.82 | 0.267 | 0 | 0.631 | 0.444 | 0.0181 | rising | 0.0181 | yes | 1.07 | 0.948 | 1.20 |
| Michigan State University | 23 | 2010 | 2026 | 0 | 2.82 | 0.235 | 0 | 0.455 | 0.472 | 0.013 | rising | 0.013 | yes | 1.10 | 0.985 | 1.23 |
| Digital Promise | 15 | 2010 | 2026 | 0 | 4.23 | 0.23 | 0.0631 | 0.352 | 0.72 | 1.98e-04 | rising | 1.98e-04 | yes | 1.30 | 1.16 | 1.46 |
| North Carolina State University | 25 | 2010 | 2026 | 0 | 4.23 | 0.0291 | 0 | 0.417 | 0.216 | 0.265 | no trend shown | 0.265 |  | 1 | 0.894 | 1.12 |
| University of Tübingen | 11 | 2010 | 2026 | 0 | 5.63 | 0.0108 | 0 | 0.231 | 0.524 | 0.00876 | rising | 0.00876 | yes | 1.26 | 1.07 | 1.49 |
| SRI International | 12 | 2010 | 2026 | 0 | 1.41 | 0 | 0 | 0.156 | 0.112 | 0.59 | no trend shown | 0.673 |  | 0.967 | 0.851 | 1.10 |
| University of California, Irvine | 11 | 2010 | 2026 | 0 | 1.41 | 0 | 0 | 0 | 0.405 | 0.0506 | no trend shown | 0.147 |  | 1.17 | 0.896 | 1.52 |
| University of Chicago | 18 | 2010 | 2026 | 0 | 1.41 | 0 | 0 | 0.317 | 0.206 | 0.302 | no trend shown | 0.302 |  | 1.02 | 0.869 | 1.19 |
| University of Eastern Finland | 13 | 2010 | 2026 | 5.88 | 0 | 0 | -0.25 | 0.164 | 0.04 | 0.864 | no trend shown | 0.864 |  | 0.949 | 0.848 | 1.06 |
| University of Colorado Boulder | 21 | 2010 | 2026 | 11.76 | 0 | -0.794 | -1.30 | -0.286 | -0.632 | 8.34e-04 | falling | 0.0155 | yes | 0.706 | 0.615 | 0.811 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``places``, measure ``=`` ``"percent"``)`

![](field-development_files/figure-html/institutions-plot-1.png)

No institution holds a large share of the recent years: among the ten,
the highest share in 2026 is 5.63%, the University of Tübingen. The
University of Colorado Boulder falls from 11.76% of the papers of 2010
to none in 2026 (odds ratio 0.706, 0.615 to 0.811). Digital Promise
rises from none to 4.23% (odds ratio 1.30, 1.16 to 1.46) and the
University of Tübingen from none to 5.63% (odds ratio 1.26, 1.07 to
1.49). The University of Florida and Michigan State University rise by
the Mann-Kendall test, with odds ratios whose intervals hold 1.
Institutions are named as OpenAlex holds them, and the figure keeps
their capitals as written (SRI International).

## Emerging and declining topics

The trends of the vocabulary also follow its 20 most used keywords one
by one. Beside the test of the share of each, the table gives the
strongest burst of each keyword, a period of unusually frequent use in
the two-state model of Kleinberg (2003), and the emergence score of
Porter et al. (2019) on the last ten years. A keyword is emergent when
it is used in three years and seven papers or more, at least twice as
often in the seven active years as in the three base years, in fewer
than 15% of the papers of the base years, by more than one group of
authors, and scores above 1.77. The table is a further table of the same
result, `vocab`, and has no figure of its own; the shares of the ten
most used keywords are drawn in the figure of the keywords above.

\
`emerging`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``vocab``, table ``=`` ``"keywords"``)`\
`emerging`

| keyword | papers | first_used | year_q1 | year_median | year_q3 | year_mean | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high | z_score | burst_start | burst_end | burst_weight | emergence_score | emergent |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| elementary school students | 61 | 2013 | 2019 | 2021 | 2024 | 2021.07 | 0 | 9.86 | 0.618 | 0.217 | 0.833 | 0.498 | 0.00639 | rising | 0.00639 | yes | 1.06 | 1.01 | 1.12 | 0.783 |  |  |  | -3.05 | no |
| decomposition | 38 | 2015 | 2019 | 2021.5 | 2025 | 2021.71 | 0 | 8.45 | 0.537 | 0.138 | 0.782 | 0.569 | 0.00237 | rising | 0.00237 | yes | 1.12 | 1.02 | 1.22 | 1.36 |  |  |  | 4.99 | yes |
| block-based programming | 47 | 2015 | 2019.5 | 2022 | 2024 | 2021.53 | 0 | 9.86 | 0.513 | 0.215 | 0.947 | 0.529 | 0.00445 | rising | 0.00445 | yes | 1.10 | 1.01 | 1.20 | 1.27 |  |  |  | 3.01 | yes |
| programming education | 129 | 2010 | 2018 | 2020 | 2023 | 2020.02 | 11.76 | 5.63 | 0.456 | -1.11 | 1.33 | 0.118 | 0.542 | no trend shown | 0.537 |  | 0.99 | 0.925 | 1.06 | -1.23 |  |  |  | -16.83 | no |
| teacher professional development | 118 | 2010 | 2018.25 | 2021 | 2024 | 2020.62 | 17.65 | 19.72 | 0.373 | -0.336 | 0.852 | 0.214 | 0.248 | no trend shown | 0.248 |  | 1.03 | 0.985 | 1.08 | 0.781 |  |  |  | 3.01 | no |
| debugging | 27 | 2017 | 2019.5 | 2022 | 2024 | 2021.81 | 0 | 4.23 | 0.351 | 0 | 0.546 | 0.546 | 0.00407 | rising | 1.02e-04 | yes | 1.12 | 1.03 | 1.23 | 0.657 |  |  |  | 0.31 | no |
| algorithmic thinking | 44 | 2013 | 2019 | 2021 | 2025 | 2021.23 | 0 | 14.08 | 0.311 | 0 | 0.872 | 0.331 | 0.0744 | no trend shown | 0.002 |  | 1.07 | 0.976 | 1.18 | 2.93 | 2026 | 2026 | 3.00 | 8.95 | yes |
| high school students | 35 | 2012 | 2019 | 2021 | 2023 | 2021.06 | 0 | 5.63 | 0.281 | 0 | 0.656 | 0.284 | 0.132 | no trend shown | 0.132 |  | 1.06 | 0.964 | 1.17 | 0.55 |  |  |  | -4.63 | no |
| abstraction | 46 | 2010 | 2018 | 2020 | 2022.75 | 2019.93 | 5.88 | 8.45 | 0.0862 | -0.533 | 0.58 | 0.0818 | 0.679 | no trend shown | 0.679 |  | 0.986 | 0.91 | 1.07 | 0.603 |  |  |  | 5.97 | yes |
| K-12 education | 42 | 2012 | 2018 | 2020 | 2023.75 | 2020.26 | 0 | 7.04 | 0.0549 | -0.34 | 0.469 | 0.0896 | 0.649 | no trend shown | 0.649 |  | 1.01 | 0.936 | 1.08 | 0.356 |  |  |  | 0.285 | no |
| student motivation | 34 | 2011 | 2016.25 | 2021 | 2024 | 2020.15 | 0 | 2.82 | 0.0217 | -0.417 | 0.303 | 0.0448 | 0.836 | no trend shown | 0.703 |  | 0.999 | 0.887 | 1.13 | -0.504 |  |  |  | 2.95 | yes |
| assessment of computational thinking | 38 | 2010 | 2017.25 | 2021 | 2023 | 2020.08 | 5.88 | 1.41 | 0 | -0.464 | 0.476 | 0 | 1 | no trend shown | 1 |  | 0.995 | 0.898 | 1.10 | -0.904 |  |  |  | -5.52 | no |
| problem solving | 39 | 2010 | 2018 | 2022 | 2023 | 2020.31 | 5.88 | 4.23 | -0.039 | -0.303 | 0.369 | -0.0524 | 0.804 | no trend shown | 0.594 |  | 1.01 | 0.931 | 1.09 | -0.276 |  |  |  | -2.23 | no |
| Scratch | 48 | 2010 | 2018 | 2020 | 2022 | 2019.56 | 11.76 | 4.23 | -0.146 | -0.732 | 0.613 | -0.112 | 0.563 | no trend shown | 0.563 |  | 0.964 | 0.885 | 1.05 | -0.424 | 2019 | 2020 | 2.99 | -2.81 | no |
| game-based learning | 33 | 2010 | 2016 | 2020 | 2022 | 2019.24 | 11.76 | 1.41 | -0.191 | -0.732 | 0.189 | -0.174 | 0.361 | no trend shown | 0.361 |  | 0.948 | 0.857 | 1.05 | -0.857 |  |  |  | 0.583 | no |
| computing education | 36 | 2011 | 2014.75 | 2020 | 2022 | 2018.94 | 0 | 1.41 | -0.201 | -1.16 | 0.273 | -0.164 | 0.385 | no trend shown | 0.385 |  | 0.932 | 0.835 | 1.04 | -0.785 | 2011 | 2013 | 3.47 | 0.459 | no |
| computational thinking | 720 | 2010 | 2018 | 2021 | 2023 | 2020.09 | 100 | 91.55 | -0.398 | -0.626 | -0.0168 | -0.491 | 0.00885 | falling | 0.00885 | yes | 0.876 | 0.779 | 0.985 | -1.85 |  |  |  | -8.58 | no |
| junior high school students | 47 | 2010 | 2015.5 | 2020 | 2022 | 2018.91 | 11.76 | 5.63 | -0.52 | -0.974 | -0.0754 | -0.412 | 0.0217 | falling | 0.0235 | yes | 0.929 | 0.858 | 1.01 | -0.348 |  |  |  | 0.547 | no |
| computer science education | 109 | 2010 | 2016 | 2019 | 2023 | 2019.28 | 11.76 | 5.63 | -0.54 | -1.41 | 0.189 | -0.265 | 0.151 | no trend shown | 0.149 |  | 0.943 | 0.888 | 1.00 | -1.36 |  |  |  | -4.95 | no |
| curriculum development | 29 | 2010 | 2015 | 2018 | 2020 | 2017.59 | 11.76 | 1.41 | -0.552 | -1.05 | 0 | -0.336 | 0.0724 | no trend shown | 0.0724 |  | 0.868 | 0.784 | 0.96 | -0.751 | 2010 | 2015 | 3.31 | -2.80 | no |

Five keywords are emergent: decomposition (score 4.99), block-based
programming (3.01), algorithmic thinking (8.95, with a burst in 2026),
abstraction (5.97) and student motivation (2.95). Three had bursts that
are over: computing education in 2011 to 2013, curriculum development in
2010 to 2015 and Scratch in 2019 and 2020. The keywords that rise in
share are elementary school students, decomposition, block-based
programming and debugging; those that fall are computational thinking
itself, which the vocabulary analysis cannot leave out, and junior high
school students. A keyword can be emergent without a rising share
(abstraction, student motivation) because the score weighs the last
years, while the test reads the whole span.

How long a keyword stays in use is a second table of the same result:
every keyword that enters after the first year of the data is followed
to its last year of use, by the product-limit method (Peset et al.,
2020).

\
`persistence`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``vocab``, table ``=`` ``"survival"``)`\
`persistence`

| years | keywords_at_risk |  left | percent_in_use | conf_low | conf_high |
|------:|-----------------:|------:|---------------:|---------:|----------:|
|     1 |            2,182 | 1,419 |          34.97 |    33.02 |     37.03 |
|     2 |              560 |    46 |          32.10 |    30.16 |     34.16 |
|     3 |              507 |    48 |          29.06 |    27.14 |     31.11 |
|     4 |              451 |    45 |          26.16 |    24.27 |     28.19 |
|     5 |              392 |    34 |          23.89 |    22.03 |     25.90 |
|     6 |              350 |    38 |          21.30 |    19.49 |     23.27 |
|     7 |              302 |    34 |          18.90 |    17.14 |     20.83 |
|     8 |              252 |    36 |          16.20 |    14.51 |     18.08 |
|     9 |              198 |    26 |          14.07 |    12.45 |     15.90 |
|    10 |              155 |    16 |          12.62 |    11.04 |     14.42 |

Of the keywords that enter the field, 34.97% are still in use a year
after their first (95% interval 33.02% to 37.03%), 23.89% after five
years and 12.62% after ten. Most keywords are used in one year only.
This table has no figure.

## Checking the choices

Two choices change the verdicts: the years tested and the adjustment of
the p-values. Starting the span in 2013 leaves out the years 2010 to
2012, the first years of the span.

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
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``later``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"community"``, ``"themes"``)``)`

![](field-development_files/figure-html/check-span-plot-1.png)

From 2013, 13 of the 15 trends called from 2010 remain. The falling
evenness of the keywords and the rising stability index are no longer
called (p = 0.388 and 0.204), and the authors per paper become a rising
trend (p = 0.047); the figure draws the two sections where the verdicts
change. The rise of the output is still called but no longer holds after
the correction for serial dependence. The trends of international
co-authorship, the references and open access do not depend on where the
span starts.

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
and the keywords per paper. The figure is that of the field above, since
an adjustment changes the verdicts and not the values.

## Every table and figure of the trends

Each subject’s trends are one result, and its tables and figures are
taken from it in the same way.

\
`# Run: subject(data, analysis = "trends", ...), with the arguments of that subject's trends`\
`years`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``2010``, ``2026``)`\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)`\
`writers``     ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`community``   ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)`\
`topics``      ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``, remove ``=`` ``"computational thinking"``)`\
`vocab``       ``<-`` `[`vocabulary`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``)`\
`venues``      ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`nations``     ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`places``      ``<-`` `[`institutions`](https://pak.dynasite.org/scientometrics/reference/institutions.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, n ``=`` ``10``)`\
`adjusted``    ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, adjust ``=`` ``"BH"``)``    ``# p adjusted`\
`field_trend`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` ``years``, plot ``=`` ``TRUE``)``      ``# run and draw`\
`whole``       ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``)``                    ``# "trends" is a core analysis of all eight subjects`\
\
`# Tables of the indicator subjects: field, authorship, vocabulary`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``)``                                             ``# every table, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"status"``)``                           ``# one row per indicator: ends, slope, tests`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"status"``, measure ``=`` ``"references"``)``   ``# the indicators of one section`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"years"``)``                            ``# one row per indicator and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"years"``, measure ``=`` ``"papers"``)``        ``# one indicator year by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``field_trend``, table ``=`` ``"shares"``)``                           ``# the shares tested on the papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``community``, table ``=`` ``"authors"``)``                            ``# the most productive authors one by one`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``community``, table ``=`` ``"cohorts"``)``                            ``# the authors by the year of their first paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``vocab``, table ``=`` ``"keywords"``)``                               ``# the keywords one by one: trend, burst, emergence`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``vocab``, table ``=`` ``"survival"``)``                               ``# how long keywords stay in use`\
\
`# Tables of the entry subjects: authors, keywords, sources, countries, institutions`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``writers``)``                                                 ``# both tables, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``writers``, table ``=`` ``"trends"``)``                               ``# one row per entry and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``writers``, table ``=`` ``"tests"``)``                                ``# one row per entry: slope, tests, odds ratio`\
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(``writers``)``                                               ``# the main table`\
\
`# Figures of the indicator subjects`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``)``                                                    ``# every indicator over the years`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` ``"references"``)``                            ``# the indicators of one section`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, measure ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"papers"``, ``"open_access"``)``)``              ``# named indicators`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``field_trend``, combined ``=`` ``FALSE``)``                                  ``# one figure per section`\
\
`# Figures of the entry subjects`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``writers``)``                                                        ``# papers of each entry by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``writers``, measure ``=`` ``"percent"``)``                                   ``# the share that is tested`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``writers``, measure ``=`` ``"percent"``, n ``=`` ``5``)``                            ``# the first five entries`\
[`figure_lines`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)`(``writers``)``                                                ``# one panel or line per entry`\
[`figure_highlight`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)`(``writers``)``                                            ``# each entry over the others in grey`\
[`figure_panels`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)`(``writers``)``                                               ``# a panel per entry`\
[`figure_bubble`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)`(``writers``)``                                               ``# entries by years as bubbles`\
[`figure_index`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)`(``writers``)``                                                ``# each entry against its first year`\
[`figure_distribution`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)`(``writers``)``                                         ``# the shares of each year`\
[`figure_citations`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)`(``writers``, n ``=`` ``5``)``                                     ``# with the citations per paper (8 entries at most)`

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

Bentley, R. A. (2008). Random drift versus selection in academic
vocabulary: An evolutionary analysis of published keywords. *PLoS ONE,
3*(8), e3057. <https://doi.org/10.1371/journal.pone.0003057>

Bettencourt, L. M. A., Kaiser, D. I., Kaur, J., Castillo-Chávez, C., &
Wojick, D. E. (2008). Population modeling of the emergence and
development of scientific fields. *Scientometrics, 75*(3), 495–518.
<https://doi.org/10.1007/s11192-007-1888-4>

Clauset, A., Shalizi, C. R., & Newman, M. E. J. (2009). Power-law
distributions in empirical data. *SIAM Review, 51*(4), 661–703.
<https://doi.org/10.1137/070710111>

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

Evans, E. D., Gomez, C. J., & McFarland, D. A. (2016). Measuring
paradigmaticness of disciplines using text. *Sociological Science, 3*,
757–778. <https://doi.org/10.15195/v3.a32>

Gilbert, R. O. (1987). *Statistical methods for environmental pollution
monitoring*. Van Nostrand Reinhold.

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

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

Kleinberg, J. (2003). Bursty and hierarchical structure in streams.
*Data Mining and Knowledge Discovery, 7*(4), 373–397.
<https://doi.org/10.1023/A:1024940629314>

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

Lotka, A. J. (1926). The frequency distribution of scientific
productivity. *Journal of the Washington Academy of Sciences, 16*(12),
317–323.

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

Milojević, S. (2015). Quantifying the cognitive extent of science.
*Journal of Informetrics, 9*(4), 962–973.
<https://doi.org/10.1016/j.joi.2015.10.005>

Peset, F., Garzón-Farinós, F., González, L.-M., García-Massó, X.,
Ferrer-Sapena, A., Toca-Herrera, J. L., & Sánchez-Pérez, E. A. (2020).
Survival analysis of author keywords: An application to the library and
information sciences area. *Journal of the Association for Information
Science and Technology, 71*(4), 462–473.
<https://doi.org/10.1002/asi.24248>

Piwowar, H., Priem, J., Larivière, V., Alperin, J. P., Matthias, L.,
Norlander, B., Farley, A., West, J., & Haustein, S. (2018). The state of
OA: A large-scale analysis of the prevalence and impact of Open Access
articles. *PeerJ, 6*, e4375. <https://doi.org/10.7717/peerj.4375>

Porter, A. L., Garner, J., Carley, S. F., & Newman, N. C. (2019).
Emergence scoring to identify frontier R&D topics and key players.
*Technological Forecasting and Social Change, 146*, 628–643.
<https://doi.org/10.1016/j.techfore.2018.04.016>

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

Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
“small-world” networks. *Nature, 393*(6684), 440–442.
<https://doi.org/10.1038/30918>

Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
teams in production of knowledge. *Science, 316*(5827), 1036–1039.
<https://doi.org/10.1126/science.1136099>

Zhang, Z.-K., Lü, L., Liu, J.-G., & Zhou, T. (2008). Empirical analysis
on a keyword-based semantic system. *The European Physical Journal B,
66*(4), 557–561. <https://doi.org/10.1140/epjb/e2008-00453-9>
