# The sources of a field

The sources of a field are the journals and proceedings that publish its
papers. Bradford (1934) found that when the journals of a subject are
ranked by their papers and cut into zones that hold equal numbers of
papers, the numbers of journals in successive zones grow geometrically:
a small core holds as many papers as a long tail. The inequality of such
a distribution is summarised by the Lorenz curve (Lorenz, 1905) and the
Gini coefficient (Gini, 1912), which Burrell (1992) set out for
bibliometric distributions, and the h-index (Hirsch, 2005) joins the
papers of a source and their citations in one number.

The study of the venues of a field follows the methodology of
López-Pernas, Saqr and Apiola (2023), the account of the venues that
shaped computing education research by Apiola, López-Pernas and Saqr
(2023), and the scientometric history of one venue, the SIGCSE technical
symposium, by López-Pernas, Apiola, et al. (2023). The data of this
chapter follow the study of computational thinking by Saqr, Ng, Oyelere
and Tedre (2021).

Everything in this chapter is one subject, the sources, and is run in
one way:
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md)
with the data runs the core analyses of the sources, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``)``                              ``# the core analyses of the sources, together`\
`zones`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"bradford"``)``       ``# one analysis of the sources`\
`zones``                                             ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``zones``)``                                       ``# its figure`

The arguments of
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default: `"descriptives"`, `"trends"`, `"bradford"`), `"all"`, or one or more of `"descriptives"`, `"trends"`, `"bradford"`, `"hindex"`, `"distribution"`, `"concentration"`, `"thresholds"`, `"timing"` |
| `plot` | Whether to draw as well | `FALSE` (the default), `TRUE`, or the kind of a figure when one analysis is named |
| `...` | With one analysis named, the arguments of that analysis; with several, `n`, `span` and `remove`, which go to each analysis | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last year read, as `c(2009, 2026)` | every year |
|  | `remove` | Sources left out of the count | none |
|  | `n` | How many sources are listed and drawn, or the rows of a long table that are printed; `Inf` or `"all"` for all | 20 |
| `"descriptives"` | `current_year` | The year that ages and citations per year are counted to | this year |
|  | `every` | Describe each period of this many years on its own | the whole corpus |
| `"trends"` | `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
|  | `adjust` | An adjustment of the p-values for the number of sources, if wanted | `"none"` |
| `"bradford"` | none beside these; the zones and the fit use every source, whatever `n` |  |  |
| `"hindex"` | `current_year` | The year the m-index counts the years to | this year |
|  | `every` | The indices of each period of this many years | the whole corpus |
| `"distribution"` | `every` | The distribution of each period of this many years | the whole corpus |
| `"concentration"` | `share` | The shares of the largest sources to report, as proportions of the sources | `c(0.01, 0.05, 0.10)` |
|  | `boot` | Bootstrap draws for the intervals | 0, no intervals |
|  | `conf_level` | The level of the intervals | 0.95 |
|  | `seed` | A seed that makes the draws repeatable | none |
|  | `cores` | Processes to run the draws on | 1 |
| `"thresholds"` | `min_papers` | The thresholds: at least this many papers | `c(1, 2, 5, 10, 20, 50, 100)` |
| `"timing"` | `min_freq` | The fewest papers a source is shown with | 2 |
|  | `n_per_year` | How many sources are shown for each median year | 5 |
|  | `median_years` | Only the sources whose median year lies between these two | the range of the data |

## Data and corpus

The data are the papers with “computational thinking” in their title or
abstract published from 2007 to 2026 in the venues dedicated to
computing education research, as OpenAlex holds them: 760 papers,
shipped with the package as `computational_thinking`. The venues were
chosen before the papers were collected, and the corpus therefore has
few sources, eleven. That shapes every analysis of this chapter.
Bradford’s law and the measures of concentration describe how a
literature scatters over all the journals that publish it; here they
describe how the papers are shared among a fixed set of eleven venues,
and say nothing about the papers on computational thinking published
elsewhere. Names of venues are those of OpenAlex, and OpenAlex does not
hold every paper of every venue.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Description

The description of the sources lists each source with its papers and
their share, the first and the last year in which it published on the
subject, its authors, its citations and its h-index. Ages are counted to
2026, so that the description does not change with the year it is
computed in.

\
`described`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"descriptives"``, current_year ``=`` ``2026``)`\
`described`

**Sources: 11 of 11**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 36.97 | 2007 | 2026 | 19 | 786 | 7,139 | 25.41 | 15.66 | 41 | 36.97 | 36.97 |
| 2 | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 14.21 | 2009 | 2026 | 18 | 307 | 2,380 | 22.04 | 15.74 | 22 | 14.21 | 51.18 |
| 3 | Workshop in Primary and Secondary Computing Education | 67 | 8.82 | 2012 | 2026 | 14 | 184 | 2,210 | 32.99 | 11.94 | 19 | 8.82 | 60 |
| 4 | Informatics in Education | 63 | 8.29 | 2014 | 2026 | 13 | 160 | 2,546 | 40.41 | 3.17 | 29 | 8.29 | 68.29 |
| 5 | Computer Science Education | 61 | 8.03 | 2010 | 2026 | 13 | 202 | 2,156 | 35.34 | 14.75 | 22 | 8.03 | 76.32 |
| 6 | ACM Conference on International Computing Education Research (ICER) | 49 | 6.45 | 2013 | 2026 | 13 | 119 | 1,062 | 21.67 | 18.37 | 14 | 6.45 | 82.76 |
| 7 | Koli Calling International Conference on Computing Education Research | 44 | 5.79 | 2013 | 2026 | 14 | 102 | 1,107 | 25.16 | 20.45 | 14 | 5.79 | 88.55 |
| 8 | ACM Transactions on Computing Education | 40 | 5.26 | 2011 | 2026 | 11 | 146 | 2,456 | 61.40 | 17.50 | 21 | 5.26 | 93.82 |
| 9 | International Journal of Computer Science Education in Schools | 33 | 4.34 | 2017 | 2024 | 8 | 99 | 873 | 26.45 | 6.06 | 15 | 4.34 | 98.16 |
| 10 | ACM Global Computing Education Conference (CompEd) | 10 | 1.32 | 2019 | 2023 | 2 | 34 | 75 | 7.50 | 10 | 6 | 1.32 | 99.47 |
| 11 | Australasian Computing Education Conference | 4 | 0.526 | 2015 | 2022 | 4 | 15 | 87 | 21.75 | 0 | 4 | 0.526 | 100.00 |

The SIGCSE technical symposium publishes 281 of the 760 papers (36.97%)
and ITiCSE 108 (14.21%); the two together hold 51.18%. Six venues follow
with 40 to 67 papers each, the International Journal of Computer Science
Education in Schools has 33, and two hold few: the Global Computing
Education Conference 10 papers and the Australasian Computing Education
Conference 4. SIGCSE is the only venue with papers in the first year,
2007, and has published on the subject in 19 years. Per paper, three
journals are cited most: ACM Transactions on Computing Education with
61.40 citations a paper, Informatics in Education with 40.41 and
Computer Science Education with 35.34, against 25.41 for SIGCSE and
22.04 for ITiCSE. Of the papers of Informatics in Education 3.17% are
uncited, the fewest of any venue but the Australasian conference with
its 4 papers.

The figure ranks the sources by their papers, with the names as OpenAlex
writes them.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](sources_files/figure-html/sources-descriptives-plot-1.png)

## Trends

The share of the papers of each year that each source publishes is
tested for a trend with the Mann-Kendall test (Mann, 1945), and its size
is Sen’s (1968) slope, in percentage points a year. `serial_p` repeats
the test after Hamed and Rao’s (1998) correction for years that depend
on each other, and `holds` says whether a trend is still called after
it. The correction needs every year present. The data have no paper of
2008, so the test is run from 2009, which leaves out the three papers of
2007. The default `n = 20` follows all eleven sources.

\
`trends`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"trends"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`trends`

**The 11 most frequent sources by year, 2009 to 2026**

| year | name | papers | percent | rank | citations_per_paper |
|---:|:---|---:|---:|---:|---:|
| 2009 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 6 | 75 | 1 | 76.67 |
| 2010 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 11 | 64.71 | 1 | 72 |
| 2011 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 7 | 63.64 | 1 | 100.43 |
| 2012 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 5 | 45.45 | 1 | 108 |
| 2013 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 12 | 46.15 | 1 | 37.92 |
| 2014 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 11 | 44 | 1 | 27.55 |
| 2015 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 6 | 23.08 | 2 | 22.50 |
| 2016 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 12 | 50 | 1 | 12.75 |
| 2017 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 12 | 30 | 1 | 24.33 |
| 2018 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 17 | 37.78 | 1 | 17.47 |
| 2019 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 31 | 43.66 | 1 | 28.39 |
| 2020 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 33 | 47.14 | 1 | 17.58 |
| 2021 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 18 | 25 | 1 | 9.89 |
| 2022 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 23 | 37.70 | 1 | 3.22 |
| 2023 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 8 | 12.12 | 3 | 70.88 |
| 2024 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 30 | 45.45 | 1 | 14.57 |
| 2025 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 14 | 29.79 | 1 | 3.36 |
| 2026 | ACM Technical Symposium on Computer Science Education (SIGCSE) | 22 | 30.99 | 1 | 0.5 |
| 2009 | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 2 | 25 | 2 | 10.50 |
| 2010 | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 5 | 29.41 | 2 | 62.80 |

*20 of 198 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "trends") is the table.*

**tests**

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Computer Science Education | 61 | 2009 | 2026 | 0 | 16.90 | 0.699 | 0.321 | 1.11 | 0.534 | 0.00279 | rising | 0.00279 | yes | 1.18 | 1.06 | 1.30 |
| Informatics in Education | 63 | 2009 | 2026 | 0 | 9.86 | 0.656 | 0.206 | 1.10 | 0.521 | 0.00357 | rising | 0.00357 | yes | 1.08 | 0.983 | 1.18 |
| ACM Transactions on Computing Education | 40 | 2009 | 2026 | 0 | 12.68 | 0.413 | 0 | 0.798 | 0.366 | 0.0459 | rising | 0.0459 | yes | 1.13 | 0.979 | 1.30 |
| International Journal of Computer Science Education in Schools | 33 | 2009 | 2026 | 0 | 0 | 0.379 | 0 | 0.703 | 0.445 | 0.0191 | rising | 0.0191 | yes | 1.07 | 0.954 | 1.19 |
| Koli Calling International Conference on Computing Education Research | 44 | 2009 | 2026 | 0 | 7.04 | 0.297 | 0.0196 | 0.505 | 0.41 | 0.022 | rising | 0.022 | yes | 1.01 | 0.913 | 1.12 |
| ACM Conference on International Computing Education Research (ICER) | 49 | 2009 | 2026 | 0 | 4.23 | 0 | -0.573 | 0.556 | 0.0678 | 0.73 | no trend shown | 0.788 |  | 0.958 | 0.887 | 1.04 |
| ACM Global Computing Education Conference (CompEd) | 10 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.211 | 0.327 | no trend shown | 0.411 |  | 1.09 | 0.807 | 1.47 |
| Australasian Computing Education Conference | 4 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.144 | 0.495 | no trend shown | 0.495 |  | 0.971 | 0.795 | 1.19 |
| Workshop in Primary and Secondary Computing Education | 67 | 2009 | 2026 | 0 | 9.86 | 0 | -1.24 | 0.635 | -0.0333 | 0.879 | no trend shown | 0.879 |  | 0.966 | 0.893 | 1.04 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 2009 | 2026 | 25 | 8.45 | -0.662 | -1.31 | -0.117 | -0.373 | 0.0324 | falling | 0.0339 | yes | 0.977 | 0.921 | 1.04 |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 278 | 2009 | 2026 | 75 | 30.99 | -2.11 | -3.13 | -0.787 | -0.498 | 0.00447 | falling | 0.00447 | yes | 0.937 | 0.884 | 0.993 |

The first table has one row per source and year, 198 rows of which the
first 20 are printed; the second, `tests`, has one row per source.

Five sources rise and two fall between 2009 and 2026, and every trend
called holds after the correction for serial dependence. SIGCSE falls
the most: from 75% of the papers of 2009 to 31.0% of those of 2026, 2.11
percentage points a year (95% interval 0.79 to 3.13). ITiCSE falls by
0.66 points a year. Computer Science Education rises the most, by 0.70
points a year (0.32 to 1.11), to 16.9% in 2026, followed by Informatics
in Education (0.66) and ACM Transactions on Computing Education (0.41).
The odds ratio of the logistic regression agrees for two of the seven
only: its interval excludes 1 for Computer Science Education (1.06 to
1.30) and SIGCSE (0.88 to 0.99). Part of these trends is the making of
the corpus: a venue that began to publish within the period, such as the
International Journal of Computer Science Education in Schools in 2017,
rises from zero by construction, and the share of SIGCSE falls as other
venues join. The trends describe how the subject spreads from the oldest
conference to the journals, not that SIGCSE publishes less on it: its
papers rise from 6 in 2009 to 22 in 2026.

The figure draws the papers of each source in each year, one panel per
source.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)`

![](sources_files/figure-html/sources-trends-plot-1.png)

The shares that were tested are drawn with `measure = "percent"`.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"percent"``)`

![](sources_files/figure-html/sources-trends-percent-1.png)

## Bradford’s zones

Bradford’s law is fitted in two forms. In its zonal form, the sources
are ranked by their papers and cut into three zones that each hold about
a third of the papers; the numbers of sources in the zones then stand as

``` math
n_1 : n_2 : n_3 = 1 : k : k^2 ,
```

where $`n_z`$ is the number of sources in zone $`z`$ and $`k`$ is the
Bradford multiplier, the mean of the two ratios between consecutive
zones. In its graphical form, the cumulative number of papers of the
$`r`$ most productive sources grows with the logarithm of the rank,

``` math
R(r) = a + b \ln r ,
```

where $`R(r)`$ is the number of papers in the sources of rank 1 to
$`r`$, and $`a`$ and $`b`$ are fitted by least squares. The fitted line
is compared with the observed curve by the largest gap between the two
cumulative shares at the same rank; this is a distance and not a test,
since no distribution of the gap under the law is known.

\
`zones`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"bradford"``)`\
`zones`

**Bradford's law: 11 sources; the core is 1 (9.1%) with 37.0% of the
papers**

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

**zones**

| zone   | sources | percent_sources | papers | percent_papers |
|:-------|--------:|----------------:|-------:|---------------:|
| Zone 1 |       1 |            9.09 |    281 |          36.97 |
| Zone 2 |       3 |           27.27 |    238 |          31.32 |
| Zone 3 |       7 |           63.64 |    241 |          31.71 |

**fit**

| measure      |  value |
|:-------------|-------:|
| intercept    | 247.28 |
| slope        | 216.08 |
| r_squared    |  0.985 |
| multiplier   |   2.67 |
| max_distance | 0.0444 |

The core is one source, SIGCSE, which alone passes a third of the papers
(37.0%). The second zone holds three sources (ITiCSE, the Workshop in
Primary and Secondary Computing Education and Informatics in Education)
with 31.3% of the papers, and the third seven sources with 31.7%. The
zones stand as 1 : 3 : 7, a multiplier of 2.67. The line on the
logarithm of the rank explains 98.5% of the variance of the cumulative
counts, and the largest gap between the observed and the fitted
cumulative share is 0.044, 4.4 percentage points.

These numbers must be read for what the corpus is. Bradford’s law is
about the scattering of a subject over the hundreds of journals that
publish on it, most of them rarely; its third zone is a long tail of
sources with one or two papers. Here there is no tail: the eleven venues
were chosen in advance, and the smallest of them has 4 papers. The zones
say that one venue holds a third of the papers and that the other two
thirds are spread over ten, and the close fit of the line follows from
the few points it is fitted to, not from the law. A test of Bradford’s
law needs a corpus collected by subject from all the sources that
publish it.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``zones``)`

![](sources_files/figure-html/sources-bradford-plot-1.png)

## The h-index

The h-index of a source is the largest number $`h`$ of its papers that
have each been cited at least $`h`$ times (Hirsch, 2005). With the
papers sorted by citations, most first, and $`c_r`$ the citations of the
paper of rank $`r`$,

``` math
h = \max \{\, r : c_r \ge r \,\} .
```

Three related indices stand beside it: the g-index, the largest $`g`$
whose $`g`$ most cited papers have at least $`g^2`$ citations together
(Egghe, 2006); the m-index, $`h`$ divided by the years from the first
paper of the source to `current_year`, both counted; and the i10-index,
the papers with ten citations or more. The citations are those OpenAlex
counted when the data were taken.

\
`impact`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"hindex"``, current_year ``=`` ``2026``)`\
`impact`

**h-index of sources: 11 of 11**

| name | h_index | g_index | m_index | i10_index | citations | papers | first_year |
|:---|---:|---:|---:|---:|---:|---:|---:|
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 41 | 77 | 2.05 | 124 | 7,139 | 281 | 2007 |
| Informatics in Education | 29 | 50 | 2.23 | 45 | 2,546 | 63 | 2014 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 22 | 47 | 1.22 | 40 | 2,380 | 108 | 2009 |
| Computer Science Education | 22 | 46 | 1.29 | 36 | 2,156 | 61 | 2010 |
| ACM Transactions on Computing Education | 21 | 40 | 1.31 | 27 | 2,456 | 40 | 2011 |
| Workshop in Primary and Secondary Computing Education | 19 | 46 | 1.27 | 31 | 2,210 | 67 | 2012 |
| International Journal of Computer Science Education in Schools | 15 | 29 | 1.50 | 22 | 873 | 33 | 2017 |
| Koli Calling International Conference on Computing Education Research | 14 | 33 | 1 | 18 | 1,107 | 44 | 2013 |
| ACM Conference on International Computing Education Research (ICER) | 14 | 32 | 1 | 16 | 1,062 | 49 | 2013 |
| ACM Global Computing Education Conference (CompEd) | 6 | 8 | 0.75 | 2 | 75 | 10 | 2019 |
| Australasian Computing Education Conference | 4 | 4 | 0.333 | 3 | 87 | 4 | 2015 |

SIGCSE has the highest h-index, 41, from 281 papers. Informatics in
Education comes second with 29 from 63 papers, and has the highest
m-index, 2.23, since its first paper on the subject dates from 2014.
ITiCSE and Computer Science Education share an h-index of 22, from 108
and 61 papers; ACM Transactions on Computing Education reaches 21 with
40. The h-index rises with the number of papers, so a large venue ranks
high on it even when its papers are cited less on average than those of
a journal.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``impact``)`

![](sources_files/figure-html/sources-hindex-plot-1.png)

## Distribution

The distribution counts how many sources publish one paper, two papers
and so on, the form in which the laws of scattering are usually stated.

\
`spread`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread`

**Papers per entry of sources: 11 entries, mean 69.09, median 49,
maximum 281**

| value | count | percent | cumulative_percent |
|------:|------:|--------:|-------------------:|
|     4 |     1 |    9.09 |               9.09 |
|    10 |     1 |    9.09 |              18.18 |
|    33 |     1 |    9.09 |              27.27 |
|    40 |     1 |    9.09 |              36.36 |
|    44 |     1 |    9.09 |              45.45 |
|    49 |     1 |    9.09 |              54.55 |
|    61 |     1 |    9.09 |              63.64 |
|    63 |     1 |    9.09 |              72.73 |
|    67 |     1 |    9.09 |              81.82 |
|   108 |     1 |    9.09 |              90.91 |
|   281 |     1 |    9.09 |                100 |

**summary**

| measure |  value |
|:--------|-------:|
| n       |     11 |
| mean    |  69.09 |
| sd      |  75.79 |
| median  |     49 |
| q25     |  36.50 |
| q75     |     65 |
| p90     |    108 |
| p99     | 263.70 |
| max     |    281 |

Each of the eleven sources has a number of papers of its own, so every
count is 1 and the table is the list of the sources’ papers: from 4 to
281, a mean of 69.09 and a median of 49. A distribution of this kind
says something when there are many sources and many share a count; on
eleven chosen venues the description above says the same more plainly.

The figure draws the smallest values, those that hold up to 99% of the
sources, and its caption says what is not drawn. On eleven sources that
is one, SIGCSE with 281 papers, so the axis ends at 108.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](sources_files/figure-html/sources-distribution-plot-1.png)

## Concentration

Concentration is the inequality with which papers are spread over the
sources. With $`x_i`$ the papers of source $`i`$, sorted from fewest to
most, $`n`$ sources and $`T`$ papers in all, the Gini coefficient (Gini,
1912) is

``` math
G = \frac{\sum_{i=1}^{n} (2i - n - 1)\, x_i}{n T} ,
```

twice the area between the Lorenz curve (Lorenz, 1905) and the line of
equal shares. It is 0 when every source has the same number of papers
and approaches $`(n - 1)/n`$ when one source holds them all. Beside it
stand the Herfindahl-Hirschman index $`\sum_i (x_i / T)^2`$ (Hirschman,
1964), its inverse as an effective number of sources, the shares of the
largest sources, and the fewest sources that hold half of the papers.
The default shares are those of the top 1%, 5% and 10% of the sources;
with eleven sources the top 1% and 5% are both one source, so `share`
asks for the top 10%, 25% and 50%.

`boot` gives an interval to two of the measures, the
Herfindahl-Hirschman index and the effective number of sources. The
interval is for the concentration of the literature of which the papers
are a sample, not for the corpus, whose own value has no error. The
papers are drawn again with replacement 1,000 times, each draw is
measured with the estimate of the index that is free of the bias of a
sample (Simpson, 1949), and the percentile limits of the draws are
placed about the value of the corpus (Efron & Tibshirani, 1993). The
limits of the effective number are 1 over those of the index. The column
`note` says what each interval is, and why the number of sources that
hold half of the papers has none; the printed table shortens the notes.

\
`uneven`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"concentration"``, share ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.1``, ``0.25``, ``0.5``)``, boot ``=`` ``1000``,`\
`                  seed ``=`` ``2026``)`\
`uneven`

**Concentration of sources: 11 entries, 760 appearances; 95% intervals
from 1000 draws**

| measure | value | conf_low | conf_high | note |
|:---|---:|---:|---:|:---|
| entries | 11 |  |  |  |
| papers | 760 |  |  |  |
| gini | 0.465 |  |  |  |
| hhi | 0.19 | 0.17 | 0.209 | interval for the literature the papers are a sample of; 0.189 without the bias of a sample |
| effective_entries | 5.25 | 4.78 | 5.87 | 1 / the limits of hhi |
| top_10_percent_share | 51.18 |  |  |  |
| top_25_percent_share | 60 |  |  |  |
| top_50_percent_share | 82.76 |  |  |  |
| entries_for_half | 2 |  |  | no interval: a sample misses the entries with few papers, and no bootstrap interval covers the number |
| percent_entries_for_half | 18.18 |  |  |  |

The Gini coefficient of the sources is 0.465, about half of the largest
value eleven sources can reach, 10/11. Half of the papers appear in 2 of
the 11 sources (18.18%), SIGCSE and ITiCSE; the largest 3 sources (25%)
hold 60% of the papers and the largest 6 (50%) hold 82.76%. The
Herfindahl-Hirschman index is 0.19 (95% interval 0.17 to 0.209), so the
corpus is as concentrated as one of 5.25 sources of equal size (4.78 to
5.87). The Gini coefficient, the shares of the largest sources and the
number of sources that hold half of the papers have no interval. These
are measures of how eleven chosen venues share the subject, not of the
concentration of the subject in the literature as a whole, which would
count every source that publishes on it.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``uneven``)`

![](sources_files/figure-html/sources-concentration-plot-1.png)

## Thresholds

The thresholds count the sources with at least a given number of papers,
and the share of all the papers they hold.

\
`cutoffs`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`cutoffs`

**Sources with at least n papers: 11 entries, 760 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |      11 |             100 |    760 |           100 |
|          2 |      11 |             100 |    760 |           100 |
|          5 |      10 |           90.91 |    756 |         99.47 |
|         10 |      10 |           90.91 |    756 |         99.47 |
|         20 |       9 |           81.82 |    746 |         98.16 |
|         50 |       5 |           45.45 |    580 |         76.32 |
|        100 |       2 |           18.18 |    389 |         51.18 |

Every source has at least 2 papers, and 10 of the 11 have at least 5,
with 99.47% of the papers. Five sources have 50 papers or more and hold
76.32% of the papers; two have 100 or more and hold 51.18%.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cutoffs``)`

![](sources_files/figure-html/sources-thresholds-plot-1.png)

## Timing

The timing of a source is the spread of the years of its papers: the
first quartile, the median and the third quartile of the years. A source
with a late median published most of its papers on the subject late in
the period. The line that begins `trend_topics:` is the message of the
analysis: it says how many sources are shown and why any were left out,
here none.

\
`timing`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"timing"``)`\
`#> trend_topics: 11 of 11 terms shown; left out: 0 beyond n_per_year = 5 in their median year, 0 below min_freq = 2, 0 outside median_years 2019 to 2023, 0 beyond n = 20`\
`timing`

**Trend topics of sources: 11 terms, median years 2019 to 2023**

| term | frequency | year_q1 | year_median | year_q3 | rank |
|:---|---:|---:|---:|---:|---:|
| ACM Conference on International Computing Education Research (ICER) | 49 | 2017 | 2019 | 2022 | 1 |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 2016 | 2020 | 2023 | 1 |
| Workshop in Primary and Secondary Computing Education | 67 | 2015 | 2020 | 2023 | 2 |
| Koli Calling International Conference on Computing Education Research | 44 | 2017 | 2020 | 2023 | 3 |
| Australasian Computing Education Conference | 4 | 2019 | 2020 | 2021 | 4 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 2017 | 2021 | 2023 | 1 |
| Informatics in Education | 63 | 2019 | 2021 | 2024 | 2 |
| International Journal of Computer Science Education in Schools | 33 | 2019 | 2021 | 2023 | 3 |
| Computer Science Education | 61 | 2021 | 2023 | 2025 | 1 |
| ACM Transactions on Computing Education | 40 | 2019 | 2023 | 2025 | 2 |
| ACM Global Computing Education Conference (CompEd) | 10 | 2019 | 2023 | 2023 | 3 |

**terms**

| term | frequency | year_q1 | year_median | year_q3 | rank | status |
|:---|---:|---:|---:|---:|---:|:---|
| ACM Conference on International Computing Education Research (ICER) | 49 | 2017 | 2019 | 2022 | 1 | shown |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 2016 | 2020 | 2023 | 1 | shown |
| Workshop in Primary and Secondary Computing Education | 67 | 2015 | 2020 | 2023 | 2 | shown |
| Koli Calling International Conference on Computing Education Research | 44 | 2017 | 2020 | 2023 | 3 | shown |
| Australasian Computing Education Conference | 4 | 2019 | 2020 | 2021 | 4 | shown |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 2017 | 2021 | 2023 | 1 | shown |
| Informatics in Education | 63 | 2019 | 2021 | 2024 | 2 | shown |
| International Journal of Computer Science Education in Schools | 33 | 2019 | 2021 | 2023 | 3 | shown |
| Computer Science Education | 61 | 2021 | 2023 | 2025 | 1 | shown |
| ACM Transactions on Computing Education | 40 | 2019 | 2023 | 2025 | 2 | shown |
| ACM Global Computing Education Conference (CompEd) | 10 | 2019 | 2023 | 2023 | 3 | shown |

The medians run from 2019 to 2023. ICER has the earliest median, 2019;
SIGCSE, the Workshop in Primary and Secondary Computing Education, Koli
Calling and the Australasian Computing Education Conference have 2020.
Computer Science Education, ACM Transactions on Computing Education and
the Global Computing Education Conference have the latest, 2023; the
first quartile of Computer Science Education is 2021, so about three
quarters of its papers on the subject appeared from 2021 on. The
journals came to the subject after the conferences, as the trends
showed.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timing``)`

![](sources_files/figure-html/sources-timing-plot-1.png)

## The sources in one call

The analyses above are also run together:
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md)
with `analysis = "all"` runs every one and returns them in one result.
With the default `n = 20` each analysis follows all eleven sources.

\
`whole`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"all"``)`\
`#> trend_topics: 11 of 11 terms shown; left out: 0 beyond n_per_year = 5 in their median year, 0 below min_freq = 2, 0 outside median_years 2019 to 2023, 0 beyond n = 20`\
`whole`\
`#> sources(): 8 analyses`\
`#>   descriptives   11 rows`\
`#>   trends         220 rows`\
`#>   bradford       11 rows`\
`#>   hindex         11 rows`\
`#>   distribution   11 rows`\
`#>   concentration  10 rows`\
`#>   thresholds     7 rows`\
`#>   timing         11 rows`\
`#> Take a table with get_results(x, analysis = "descriptives")`

The figures of all the analyses together:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](sources_files/figure-html/sources-plot-1.png)![](sources_files/figure-html/sources-plot-2.png)![](sources_files/figure-html/sources-plot-3.png)![](sources_files/figure-html/sources-plot-4.png)![](sources_files/figure-html/sources-plot-5.png)![](sources_files/figure-html/sources-plot-6.png)![](sources_files/figure-html/sources-plot-7.png)![](sources_files/figure-html/sources-plot-8.png)

## Every table and figure of the sources

Every table and every figure of the sources is taken from the one result
of
[`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
in the same way.

\
`# Run: sources(data, analysis = )`\
`whole`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``)``                                  ``# the three core analyses`\
`whole`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"all"``)``                ``# every analysis`\
`whole`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``5``)``         ``# every analysis, the five largest sources`\
`zones`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, analysis ``=`` ``"bradford"``)``           ``# one analysis, with its own arguments`\
`whole`` ``<-`` `[`sources`](https://pak.dynasite.org/scientometrics/reference/sources.md)`(``ct``, plot ``=`` ``TRUE``)``                     ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                                ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"descriptives"``)``                     ``# one row per source: papers, years, authors, citations`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``)``                           ``# one row per source and year: papers, share, rank`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"tests"``)``          ``# one row per source: slope, test, trend, odds ratio`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"bradford"``)``                         ``# one row per source: rank, cumulative papers, zone`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"bradford"``, table ``=`` ``"zones"``)``        ``# one row per zone: sources and papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"bradford"``, table ``=`` ``"fit"``)``          ``# the fitted line, the multiplier and the distance`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"hindex"``)``                           ``# one row per source: h, g, m and i10 indices`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``)``                     ``# how many sources have each number of papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``, table ``=`` ``"summary"``)``  ``# mean, median, quantiles and maximum`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"concentration"``)``                    ``# Gini, HHI, effective sources, top shares`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"thresholds"``)``                       ``# sources and papers at each threshold`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``)``                           ``# quartiles of the years of each source`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``, table ``=`` ``"terms"``)``          ``# every source, with whether it is shown`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                       ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``)``                            ``# papers per source`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``)``                                  ``# papers per year, a panel per source`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``, measure ``=`` ``"percent"``)``             ``# the share of each year, a panel per source`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"bradford"``)``                                ``# cumulative papers on the log of the rank, with the zones`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"hindex"``)``                                  ``# the h-index of each source`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"distribution"``)``                            ``# sources by their number of papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"concentration"``)``                           ``# the Lorenz curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"thresholds"``)``                              ``# shares of sources and papers at each threshold`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"timing"``)``                                  ``# the quartiles of the years of each source`

## References

Apiola, M., López-Pernas, S., & Saqr, M. (2023). The venues that shaped
computing education research: Dissemination under the lens. In M.
Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past, present and future of
computing education research: A global perspective* (pp. 121–150).
Springer. <https://doi.org/10.1007/978-3-031-25336-2_7>

Bradford, S. C. (1934). Sources of information on specific subjects.
*Engineering, 137*, 85–86. Reprinted in *Journal of Information Science,
10*(4), 176–180 (1985). <https://doi.org/10.1177/016555158501000407>

Burrell, Q. L. (1992). The Gini index and the Leimkuhler curve for
bibliometric processes. *Information Processing & Management, 28*(1),
19–33. <https://doi.org/10.1016/0306-4573(92)90089-I>

Efron, B., & Tibshirani, R. J. (1993). *An introduction to the
bootstrap*. Chapman & Hall.

Egghe, L. (2006). Theory and practise of the g-index. *Scientometrics,
69*(1), 131–152. <https://doi.org/10.1007/s11192-006-0144-7>

Gini, C. (1912). *Variabilità e mutabilità*. Tipografia di Paolo
Cuppini.

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

Hirsch, J. E. (2005). An index to quantify an individual’s scientific
research output. *Proceedings of the National Academy of Sciences,
102*(46), 16569–16572. <https://doi.org/10.1073/pnas.0507655102>

Hirschman, A. O. (1964). The paternity of an index. *The American
Economic Review, 54*(5), 761–762.

López-Pernas, S., Apiola, M., Saqr, M., Pears, A., & Tedre, M. (2023). A
scientometric perspective on the evolution of the SIGCSE technical
symposium: 1970-2021. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.),
*Past, present and future of computing education research: A global
perspective* (pp. 193–212). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_10>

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

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>

Simpson, E. H. (1949). Measurement of diversity. *Nature, 163*, 688.
<https://doi.org/10.1038/163688a0>
