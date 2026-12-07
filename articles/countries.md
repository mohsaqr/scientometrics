# The countries of a field

The geography of a field is described by the countries of the authors.
This chapter describes national output, trends in output, international
collaboration, and the concentration of papers in a small number of
countries.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
The countries of computing education research are described in Apiola et
al. (2022), and the contribution of the Global South in Agbo et al.
(2023).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
OpenAlex supplies the country of each author. The column `country`
contains one entry per author; an author with institutions in two
countries counts for both. The column `corresponding_country` contains
one country per paper: the country of the corresponding author flagged
by OpenAlex or, without a flag, of the first author with a country.
Papers are counted by `corresponding_country` unless stated otherwise.
Countries in exports that contain only addresses are extracted with
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
([Reading and preparing bibliographic
data](https://pak.dynasite.org/scientometrics/articles/reading-data.html#institutions-and-countries)).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Output and citation impact

Countries are ranked by number of papers. Ages are computed to 2026.

\
`described`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, current_year ``=`` ``2026``)`\
`described`

**Countries: 15 of 53**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | United States | 390 | 51.32 | 2007 | 2026 | 19 | 994 | 11,710 | 30.03 | 14.62 | 53 | 51.93 | 51.93 |
| 2 | Germany | 33 | 4.34 | 2012 | 2026 | 11 | 59 | 331 | 10.03 | 33.33 | 10 | 4.39 | 56.32 |
| 3 | Turkey | 28 | 3.68 | 2016 | 2026 | 8 | 51 | 964 | 34.43 | 7.14 | 16 | 3.73 | 60.05 |
| 3 | United Kingdom | 28 | 3.68 | 2009 | 2026 | 14 | 48 | 830 | 29.64 | 10.71 | 12 | 3.73 | 63.78 |
| 5 | Finland | 24 | 3.16 | 2010 | 2026 | 11 | 54 | 644 | 26.83 | 12.50 | 12 | 3.20 | 66.98 |
| 6 | Netherlands | 23 | 3.03 | 2013 | 2026 | 12 | 38 | 554 | 24.09 | 8.70 | 12 | 3.06 | 70.04 |
| 7 | Brazil | 13 | 1.71 | 2014 | 2026 | 7 | 49 | 929 | 71.46 | 0 | 10 | 1.73 | 71.77 |
| 7 | Switzerland | 13 | 1.71 | 2017 | 2026 | 6 | 25 | 208 | 16 | 15.38 | 5 | 1.73 | 73.50 |
| 9 | Ireland | 12 | 1.58 | 2016 | 2025 | 8 | 29 | 199 | 16.58 | 8.33 | 6 | 1.60 | 75.10 |
| 9 | Spain | 12 | 1.58 | 2015 | 2026 | 6 | 28 | 350 | 29.17 | 16.67 | 5 | 1.60 | 76.70 |
| 11 | Chile | 11 | 1.45 | 2018 | 2024 | 7 | 28 | 130 | 11.82 | 0 | 5 | 1.46 | 78.16 |
| 11 | Italy | 11 | 1.45 | 2017 | 2024 | 4 | 22 | 426 | 38.73 | 0 | 8 | 1.46 | 79.63 |
| 11 | New Zealand | 11 | 1.45 | 2012 | 2024 | 8 | 23 | 1,185 | 107.73 | 0 | 8 | 1.46 | 81.09 |
| 14 | Sweden | 10 | 1.32 | 2014 | 2026 | 7 | 17 | 568 | 56.80 | 20 | 4 | 1.33 | 82.42 |
| 15 | Austria | 9 | 1.18 | 2013 | 2026 | 9 | 23 | 83 | 9.22 | 22.22 | 4 | 1.20 | 83.62 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](countries_files/figure-html/countries-descriptives-plot-1.png)

Corresponding authors are located in 53 countries. The United States has
the largest output (390 papers, 51.3% of the corpus) and the highest
h-index (53), followed by Germany (33 papers, 4.3%), Turkey and the
United Kingdom (28 each), Finland (24) and the Netherlands (23). The 15
most productive countries account for 83.6% of the papers with a
country. Citations per paper range from 9.2 (Austria) to 107.7 (New
Zealand) and are unadjusted for the age of the papers.

## Fractional counting of countries

Fractional counting (Waltman & van Eck, 2015) divides each paper equally
among the authors and assigns each share to the country of the author.
Every paper has a total weight of 1.

\
`fractional`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, current_year ``=`` ``2026``,`\
`                        counting ``=`` ``"fractional"``)`\
`fractional`

**Top countries, fractional counting: 15 of 56, in 751 papers with a
country**

| rank | name | papers | percent_papers | papers_whole | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | United States | 392.70 | 52.29 | 407 | 2007 | 2026 | 19 | 1,035 | 12,594 | 30.94 | 14.25 | 56 | 52.29 |
| 2 | Germany | 31.57 | 4.20 | 39 | 2012 | 2026 | 11 | 84 | 459 | 11.77 | 30.77 | 12 | 56.49 |
| 3 | Turkey | 27.67 | 3.68 | 30 | 2016 | 2026 | 8 | 53 | 965 | 32.17 | 10 | 16 | 60.18 |
| 4 | United Kingdom | 27.01 | 3.60 | 35 | 2009 | 2026 | 14 | 72 | 905 | 25.86 | 11.43 | 14 | 63.78 |
| 5 | Netherlands | 23.35 | 3.11 | 25 | 2013 | 2026 | 12 | 51 | 562 | 22.48 | 8 | 12 | 66.88 |
| 6 | Finland | 22.67 | 3.02 | 28 | 2010 | 2026 | 12 | 72 | 655 | 23.39 | 14.29 | 12 | 69.90 |
| 7 | Spain | 13.68 | 1.82 | 17 | 2015 | 2026 | 9 | 56 | 985 | 57.94 | 11.76 | 6 | 71.72 |
| 8 | Italy | 12.58 | 1.67 | 14 | 2017 | 2024 | 5 | 30 | 538 | 38.43 | 0 | 10 | 73.40 |
| 9 | Switzerland | 12.50 | 1.66 | 14 | 2017 | 2026 | 7 | 26 | 221 | 15.79 | 14.29 | 6 | 75.06 |
| 10 | Brazil | 12.43 | 1.66 | 14 | 2014 | 2026 | 8 | 54 | 939 | 67.07 | 0 | 10 | 76.72 |
| 11 | Ireland | 11.95 | 1.59 | 17 | 2016 | 2025 | 9 | 53 | 669 | 39.35 | 5.88 | 7 | 78.31 |
| 12 | New Zealand | 10.95 | 1.46 | 18 | 2012 | 2026 | 12 | 45 | 1,353 | 75.17 | 0 | 11 | 79.77 |
| 13 | Sweden | 10.70 | 1.42 | 13 | 2014 | 2026 | 8 | 27 | 719 | 55.31 | 15.38 | 7 | 81.19 |
| 14 | Austria | 10.20 | 1.36 | 13 | 2013 | 2026 | 10 | 36 | 127 | 9.77 | 23.08 | 7 | 82.55 |
| 15 | Chile | 10.12 | 1.35 | 11 | 2018 | 2024 | 7 | 28 | 130 | 11.82 | 0 | 5 | 83.90 |

The column `papers` is the sum of the shares, and `papers_whole` the
number of papers with at least one author in the country. Authors are
located in 56 countries. The United States has 392.70 fractional papers
(52.3%) from 407 whole papers; Germany and Turkey remain second and
third. Spain moves from ninth to seventh place (13.68) and Italy from
eleventh to eighth (12.58). Brazil moves from seventh to tenth place and
Chile from eleventh to fifteenth. The difference between the two counts
reflects collaboration with other countries: New Zealand has 18 whole
papers and 10.95 fractional papers.

## Trends in output

The annual share of papers of each country is tested with the
Mann-Kendall test and Sen’s slope, as defined in [The development of a
field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#trends).
The series starts in 2009, the first year of an unbroken sequence of
publication years.

\
`trends`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"tests"``)`\
`tests`

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Germany | 33 | 2009 | 2026 | 0 | 11.27 | 0.313 | 0.0694 | 0.625 | 0.535 | 0.00333 | rising | 0.00333 | yes | 1.18 | 1.04 | 1.34 |
| Netherlands | 23 | 2009 | 2026 | 0 | 2.82 | 0.126 | -0.0794 | 0.303 | 0.206 | 0.262 | no trend shown | 0.262 |  | 0.993 | 0.905 | 1.09 |
| Ireland | 12 | 2009 | 2026 | 0 | 0 | 0.116 | 0 | 0.204 | 0.436 | 0.0215 | rising | 0.0215 | yes | 1.10 | 0.949 | 1.28 |
| Turkey | 28 | 2009 | 2026 | 0 | 1.41 | 0.108 | 0 | 0.505 | 0.43 | 0.0238 | rising | 0.00821 | yes | 1.07 | 0.945 | 1.22 |
| Finland | 24 | 2009 | 2026 | 0 | 2.82 | 0.0402 | -0.115 | 0.317 | 0.162 | 0.389 | no trend shown | 0.389 |  | 0.995 | 0.903 | 1.10 |
| Brazil | 13 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.108 | 0.163 | 0.41 | no trend shown | 0.41 |  | 0.969 | 0.84 | 1.12 |
| Spain | 12 | 2009 | 2026 | 0 | 2.82 | 0 | 0 | 0.275 | 0.511 | 0.0084 | rising | 0.0084 | yes | 1.32 | 1.02 | 1.70 |
| Switzerland | 13 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.235 | 0.407 | 0.0366 | rising | 0.0366 | yes | 1.13 | 0.93 | 1.38 |
| United Kingdom | 28 | 2009 | 2026 | 12.50 | 4.23 | -0.0742 | -0.648 | 0.216 | -0.0669 | 0.731 | no trend shown | 0.731 |  | 0.951 | 0.859 | 1.05 |
| United States | 387 | 2009 | 2026 | 87.50 | 38.03 | -2.28 | -3.54 | -1.17 | -0.582 | 4.61e-04 | falling | 8.58e-04 | yes | 0.921 | 0.879 | 0.964 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"percent"``)`

![](countries_files/figure-html/countries-trends-plot-1.png)

The share of the United States decreases by 2.28 percentage points per
year (95% CI 1.17 to 3.54), from 87.5% in 2009 to 38.0% in 2026, and the
decrease remains after correction for serial dependence. Germany
increases by 0.31 points per year (95% CI 0.07 to 0.63), to 11.3% in
2026. Turkey, Ireland, Spain and Switzerland increase by 0.12 points per
year or less. The confidence interval of the odds ratio excludes 1 for
Spain (1.32; 1.02 to 1.70), Germany (1.18; 1.04 to 1.34) and the United
States (0.921; 0.879 to 0.964). The p-values are unadjusted.

## International collaboration

International collaboration is measured by co-authorship (Luukkonen et
al., 1993). The papers of a country are divided into single-country
papers (`scp`), with all authors in that country, and multiple-country
papers (`mcp`), with at least one author abroad. `mcp_ratio` is the
share of multiple-country papers.

\
`shared`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"collaboration"``, n ``=`` ``15``)`\
`shared`

**Corresponding authors' countries: 15 of 53**

| rank | country | papers | share | percent | scp | mcp | mcp_ratio | citations | citations_per_paper |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | United States | 390 | 0.519 | 51.93 | 374 | 16 | 0.041 | 11,710 | 30.03 |
| 2 | Germany | 33 | 0.0439 | 4.39 | 24 | 9 | 0.273 | 331 | 10.03 |
| 3 | Turkey | 28 | 0.0373 | 3.73 | 25 | 3 | 0.107 | 964 | 34.43 |
| 3 | United Kingdom | 28 | 0.0373 | 3.73 | 23 | 5 | 0.179 | 830 | 29.64 |
| 5 | Finland | 24 | 0.032 | 3.20 | 19 | 5 | 0.208 | 644 | 26.83 |
| 6 | Netherlands | 23 | 0.0306 | 3.06 | 23 | 0 | 0 | 554 | 24.09 |
| 7 | Brazil | 13 | 0.0173 | 1.73 | 12 | 1 | 0.0769 | 929 | 71.46 |
| 7 | Switzerland | 13 | 0.0173 | 1.73 | 11 | 2 | 0.154 | 208 | 16 |
| 9 | Ireland | 12 | 0.016 | 1.60 | 10 | 2 | 0.167 | 199 | 16.58 |
| 9 | Spain | 12 | 0.016 | 1.60 | 12 | 0 | 0 | 350 | 29.17 |
| 11 | Chile | 11 | 0.0146 | 1.46 | 10 | 1 | 0.0909 | 130 | 11.82 |
| 11 | Italy | 11 | 0.0146 | 1.46 | 11 | 0 | 0 | 426 | 38.73 |
| 11 | New Zealand | 11 | 0.0146 | 1.46 | 6 | 5 | 0.455 | 1,185 | 107.73 |
| 14 | Sweden | 10 | 0.0133 | 1.33 | 9 | 1 | 0.1 | 568 | 56.80 |
| 15 | Austria | 9 | 0.012 | 1.20 | 6 | 3 | 0.333 | 83 | 9.22 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shared``)`

![](countries_files/figure-html/countries-collaboration-plot-1.png)

The share of multiple-country papers is 4.1% in the United States (16 of
390), 20.8% in Finland (5 of 24), 27.3% in Germany (9 of 33), 33.3% in
Austria (3 of 9) and 45.5% in New Zealand (5 of 11). The Netherlands,
Spain and Italy have no multiple-country papers.

The map shows the number of papers of each country.

\
`everywhere`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"collaboration"``, n ``=`` ``"all"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``everywhere``, type ``=`` ``"map"``)`\
`#> Warning: not on the map (1): Hong Kong`

![](countries_files/figure-html/countries-map-1.png)

Hong Kong has no separate region on the map. The network of
collaborating countries is described in [Bibliometric
networks](https://pak.dynasite.org/scientometrics/articles/networks.md),
and the movement of authors between countries in [The authors of a
field](https://pak.dynasite.org/scientometrics/articles/authors.html#mobility).

## Distribution of output

The distribution of output is the number of papers per country.

\
`spread`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread_summary`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"summary"``)`\
`spread_summary`

| measure |  value |
|:--------|-------:|
| n       |     53 |
| mean    |  14.17 |
| sd      |  53.17 |
| median  |      4 |
| q25     |      2 |
| q75     |     10 |
| p90     |  21.00 |
| p99     | 204.36 |
| max     |    390 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](countries_files/figure-html/countries-distribution-plot-1.png)

A single paper is recorded for ten of the 53 countries (18.9%), and four
papers or fewer for 31 (58.5%). The median is 4 papers and the mean
14.17. The figure omits the United States (390 papers).

## Concentration of output

The Gini coefficient, the Herfindahl-Hirschman index (HHI), the
effective number of countries and the bootstrap intervals are defined in
[The sources of a
field](https://pak.dynasite.org/scientometrics/articles/sources.html#concentration).

\
`uneven`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"concentration"``, boot ``=`` ``1000``, seed ``=`` ``2026``)`\
`uneven`

**Concentration of countries: 53 entries, 751 appearances; 95% intervals
from 1000 draws**

| measure | value | conf_low | conf_high | note |
|:---|---:|---:|---:|:---|
| entries | 53 |  |  |  |
| papers | 751 |  |  |  |
| gini | 0.749 |  |  |  |
| hhi | 0.279 | 0.243 | 0.314 | interval for the literature the papers are a sample of; 0.279 without the bias of a sample |
| effective_entries | 3.58 | 3.18 | 4.11 | 1 / the limits of hhi |
| top_1_percent_share | 51.93 |  |  |  |
| top_5_percent_share | 60.05 |  |  |  |
| top_10_percent_share | 70.04 |  |  |  |
| entries_for_half | 1 |  |  | no interval: a sample misses the entries with few papers, and no bootstrap interval covers the number |
| percent_entries_for_half | 1.89 |  |  |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``uneven``)`

![](countries_files/figure-html/countries-concentration-plot-1.png)

The Gini coefficient is 0.749. The HHI is 0.279 (95% CI 0.243 to 0.314),
equivalent to 3.58 countries of equal size (3.18 to 4.11). The United
States accounts for 51.9% of the 751 papers with a country.

## Productivity thresholds

The thresholds give the number of countries with at least a given number
of papers and the share of the papers held.

\
`counted`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`counted`

**Countries with at least n papers: 53 entries, 751 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |      53 |             100 |    751 |           100 |
|          2 |      43 |           81.13 |    741 |         98.67 |
|          5 |      22 |           41.51 |    680 |         90.55 |
|         10 |      14 |           26.42 |    619 |         82.42 |
|         20 |       6 |           11.32 |    526 |         70.04 |
|         50 |       1 |            1.89 |    390 |         51.93 |
|        100 |       1 |            1.89 |    390 |         51.93 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``counted``)`

![](countries_files/figure-html/countries-thresholds-plot-1.png)

Five or more papers are recorded for 22 countries (41.5%), which account
for 90.6% of the papers; ten or more for 14 countries (82.4% of the
papers); and 20 or more for 6 (70.0%). The United States is the only
country with at least 50 papers.

## Joint publication of the leading countries

Each paper is classified by the exact combination of the ten most
productive countries among the authors. `column = "country"` includes
the countries of all authors. The combinations are drawn as an UpSet
plot (Lex et al., 2014).

\
`together`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"combinations"``, column ``=`` ``"country"``, entries ``=`` ``10``, n ``=`` ``15``)`\
`together`

**Combinations of the 10 most frequent country: 15 of 22, in 591
papers**

| rank | combination                    | entries | papers | percent_papers |
|-----:|:-------------------------------|--------:|-------:|---------------:|
|    1 | United States                  |       1 |    397 |          52.24 |
|    2 | Germany                        |       1 |     34 |           4.47 |
|    3 | Turkey                         |       1 |     25 |           3.29 |
|    3 | United Kingdom                 |       1 |     25 |           3.29 |
|    5 | Netherlands                    |       1 |     24 |           3.16 |
|    6 | Finland                        |       1 |     23 |           3.03 |
|    7 | Spain                          |       1 |     13 |           1.71 |
|    8 | Brazil                         |       1 |     12 |           1.58 |
|    9 | Ireland                        |       1 |     10 |           1.32 |
|    9 | Chile                          |       1 |     10 |           1.32 |
|   11 | United States + Ireland        |       2 |      3 |          0.395 |
|   12 | United States + Finland        |       2 |      2 |          0.263 |
|   12 | United States + United Kingdom |       2 |      2 |          0.263 |
|   12 | Germany + United Kingdom       |       2 |      2 |          0.263 |
|   12 | Turkey + United Kingdom        |       2 |      2 |          0.263 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](countries_files/figure-html/countries-combinations-plot-1.png)

At least one of the ten countries appears on 591 papers, in most cases
as the only one of the ten: the United States on 397 papers and Germany
on 34. The most frequent pair is the United States with Ireland (3
papers).

## Period of activity

The period of activity of a country is summarised by the quartiles of
the publication years. At most five countries are shown for each median
year.

\
`timed`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"timing"``, n ``=`` ``15``)`\
`median_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"trend_topics"``)`\
`median_years`

| term           | frequency | year_q1 | year_median | year_q3 | rank |
|:---------------|----------:|--------:|------------:|--------:|-----:|
| Italy          |        11 |    2017 |        2017 |    2019 |    1 |
| Brazil         |        13 |    2018 |        2019 |    2021 |    1 |
| Sweden         |        10 |    2017 |        2019 |    2024 |    2 |
| United States  |       390 |    2016 |        2020 |    2023 |    1 |
| United Kingdom |        28 |    2015 |        2020 |    2023 |    2 |
| Finland        |        24 |    2018 |        2020 |    2022 |    3 |
| New Zealand    |        11 |    2017 |        2020 |    2022 |    4 |
| Turkey         |        28 |    2020 |        2021 |    2023 |    1 |
| Netherlands    |        23 |    2017 |        2021 |    2023 |    2 |
| Switzerland    |        13 |    2021 |        2022 |    2024 |    1 |
| Ireland        |        12 |    2021 |        2022 |    2023 |    2 |
| Chile          |        11 |    2020 |        2022 |    2024 |    3 |
| Austria        |         9 |    2018 |        2022 |    2024 |    4 |
| Germany        |        33 |    2020 |        2023 |    2025 |    1 |
| Spain          |        12 |    2023 |        2024 |    2025 |    1 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](countries_files/figure-html/countries-timing-plot-1.png)

The median publication years of the 15 countries shown range from 2017
to 2024. Italy has the earliest median (2017), followed by Brazil and
Sweden (2019). The United States, the United Kingdom, Finland and New
Zealand have a median of 2020. Germany (2023) and Spain (2024) have the
latest medians.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``trends``, table ``=`` ``"trends"``)``          ``# papers and share of each country and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``spread``, table ``=`` ``"distribution"``)``    ``# number of countries at each number of papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``timed``, table ``=`` ``"terms"``)``            ``# publication years of all countries`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``, type ``=`` ``"treemap"``)``              ``# output as a treemap`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fractional``)``                               ``# output by fractional counting`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``)``                                   ``# papers of each country and year`\
[`plot_map`](https://pak.dynasite.org/scientometrics/reference/plot_map.md)`(``ct``, links ``=`` ``TRUE``)``                   ``# collaboration between countries on a map`

## References

Agbo, F. J., Ntinda, M., López-Pernas, S., Saqr, M., & Apiola, M.
(2023). Computing education research in the Global South. In M. Apiola,
S. López-Pernas, & M. Saqr (Eds.), *Past, present and future of
computing education research: A global perspective* (pp. 311–333).
Springer. <https://doi.org/10.1007/978-3-031-25336-2_15>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Lex, A., Gehlenborg, N., Strobelt, H., Vuillemot, R., & Pfister, H.
(2014). UpSet: Visualization of intersecting sets. *IEEE Transactions on
Visualization and Computer Graphics, 20*(12), 1983–1992.
<https://doi.org/10.1109/TVCG.2014.2346248>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Luukkonen, T., Tijssen, R. J. W., Persson, O., & Sivertsen, G. (1993).
The measurement of international scientific collaboration.
*Scientometrics, 28*(1), 15–36. <https://doi.org/10.1007/BF02016282>

Waltman, L., & van Eck, N. J. (2015). Field-normalized citation impact
indicators and the choice of an appropriate counting method. *Journal of
Informetrics, 9*(4), 872–894.
<https://doi.org/10.1016/j.joi.2015.08.001>
