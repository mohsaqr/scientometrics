# The countries of a field

The geography of a field is read from the countries of its authors:
where its papers come from, how the part of each country changes over
the years, how unevenly the papers are shared among the countries, and
how much of each country’s work is written with authors abroad. A paper
is given to a country by the address of one of its authors, and a paper
whose authors are in more than one country is a paper of international
collaboration (Luukkonen et al., 1992; Luukkonen et al., 1993). The
share of each country is tested for a trend with the Mann-Kendall test
and Sen’s slope (Mann, 1945; Sen, 1968), and the inequality among
countries is measured by the Lorenz curve, the Gini coefficient and the
Herfindahl-Hirschman index (Lorenz, 1905; Gini, 1912; Hirschman, 1964).

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, as applied to
computing education research (Apiola et al., 2022; Apiola et al., 2023)
and to other fields (Saqr et al., 2022; Bobrowicz et al., 2024). The
data follow the scientometric study of computational thinking by Saqr,
Ng, Oyelere and Tedre (2021).

Everything in this chapter is one subject, the countries, and is run in
one way:
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md)
with the data runs the core analyses of the countries, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``)``                                   ``# the core analyses of the countries, together`\
`shared`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"collaboration"``)``      ``# one analysis of the countries`\
`shared``                                                   ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shared``)``                                             ``# its figure`

The arguments of
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default: `"descriptives"`, `"trends"`, `"collaboration"`), `"all"`, or one or more of these and `"distribution"`, `"concentration"`, `"thresholds"`, `"combinations"`, `"timing"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n`, `span` and `remove`, which go to each analysis that has them | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last year read, as `c(2009, 2026)` | every year |
|  | `n` | How many countries, or rows of the table, are shown and drawn; `Inf` or `"all"` for every one | 20 |
| every one but `"collaboration"` | `column` | A column counted in place of the country of the corresponding author, such as `"country"`, the country of every author | `corresponding_country` |
|  | `remove` | Countries left out before the count | none |
| `"descriptives"` | `current_year` | The year that ages are counted to | this year |
|  | `every` | Describe each period of this many years on its own | the whole corpus |
|  | `counting` | How a paper is counted for its countries: `"corresponding"`, once for the country of the corresponding author, or shared among the countries of all its authors by `"fractional"`, `"harmonic"`, `"arithmetic"`, `"first_last"`, `"geometric"` or `"position_weighted"` | `"corresponding"` |
|  | `first_last_weight` | The weight of the first and the last author with `counting = "first_last"` | 2 |
|  | `position_weights` | The weights of the places on the byline with `counting = "position_weighted"` | `c(1, 0.8, 0.6, 0.4)` |
| `"trends"` | `n` | The countries followed, most papers first | 20 |
|  | `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
|  | `adjust` | An adjustment of the p-values for the number of countries, if wanted | `"none"` |
| `"collaboration"` | `every` | Count each period of this many years on its own | the whole corpus |
| `"distribution"` | `every` | Each period of this many years on its own | the whole corpus |
| `"concentration"` | `share` | The shares of the largest countries reported | `c(0.01, 0.05, 0.10)` |
|  | `boot` | Bootstrap draws for intervals | 0 (none) |
|  | `conf_level` | The level of the intervals | 0.95 |
|  | `seed` | A seed that makes the draws repeatable | none |
| `"thresholds"` | `min_papers` | The numbers of papers counted up to | `c(1, 2, 5, 10, 20, 50, 100)` |
| `"combinations"` | `entries` | How many of the most frequent countries are followed | 8 |
| `"timing"` | `min_freq` | The fewest papers a country is shown with | 2 |
|  | `n_per_year` | How many countries are shown for each median year | 5 |
|  | `median_years` | The first and the last median year shown | every year |

## Data and corpus

The data are the papers on computational thinking in the venues of
computing education research that ship with the package: 760 papers from
2007 to 2026, taken from OpenAlex (Priem et al., 2022).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

OpenAlex states the country of each author, and the data hold it as it
came. The column `country` has one entry per author, in the order of the
authors (`United States; Finland` for a paper with an author in each);
an author at institutions in two countries has both
(`United States | Finland`), and counts for both. The column
`corresponding_country` holds one country per paper: that of the author
OpenAlex flags as corresponding, and otherwise that of the first author
who has a country. Every analysis of this chapter counts a paper for
that one country, unless `counting` shares the paper among the countries
of all its authors or `column = "country"` reads them all.

[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
reads the countries from the addresses of a Scopus or Web of Science
export. It is not needed here: the data already hold the countries.

Countries are named as OpenAlex names them. Institutions and authors
were not disambiguated, and the coverage of OpenAlex, like that of any
database, is not complete: a country is as present here as its papers
are in the venues of the data.

## Description

The countries are described one row each: their papers, the share of all
papers, the years they were active, their authors and their citations.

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

The corresponding authors are in 53 countries. The United States hold
390 papers, 51.3% of the 760, written by 994 authors, with an h-index of
53. Germany follows with 33 papers (4.3%), Turkey and the United Kingdom
with 28 each, Finland with 24 and the Netherlands with 23; the fifteen
countries listed hold 83.6% of the papers with a country
(`cumulative_percent`). Turkey (2016) and Switzerland (2017) entered
late; the United Kingdom has papers from 2009 and the United States from
2007. Citations per paper run from 9.2 for Austria and 10.0 for Germany
to 71.5 for Brazil and 107.7 for New Zealand. These means are of a few
papers and are not adjusted for their age: a country whose papers are
recent has had less time to be cited.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](countries_files/figure-html/countries-descriptives-plot-1.png)

### Counting a paper for all its countries

Counting a paper for one country gives nothing to the countries of its
other authors. Fractional counting shares each paper among its authors,
an author of a paper of $`a`$ authors carrying $`1/a`$ of it to their
country, so that every paper still counts once in all (Waltman & van
Eck, 2015). `counting = "fractional"` ranks the countries by these
shares.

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

`papers` is now the sum of the shares and `papers_whole` the number of
papers with at least one author in the country; the years, the authors
and the citations are those of the whole papers, since they cannot be
shared. The count finds 56 countries where the corresponding authors
were in 53. The United States keep their place with 392.70 papers
(52.3%), of 407 papers with an American author, and Germany and Turkey
stay second and third. Below them the order changes. The United Kingdom
(27.01) is no longer level with Turkey (27.67). The Netherlands (23.35)
pass Finland (22.67). Spain rises from ninth to seventh (13.68, from 17
papers) and Italy from eleventh to eighth (12.58), while Switzerland
goes from seventh to ninth, Brazil from seventh to tenth, Ireland from
ninth to eleventh and Chile from eleventh to fifteenth. The distance
between `papers` and `papers_whole` is the work shared with other
countries: New Zealand has an author on 18 papers that are worth 10.95
to it, and Chile on 11 that are worth 10.12.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fractional``)`

![](countries_files/figure-html/countries-fractional-plot-1.png)

The bars are the fractional counts of the table; the label of the axis
still names the corresponding author’s country, which is not what is
drawn here.

The other countings share a paper unequally, by the place of each author
on the byline, and are asked for in the same way.

## Trends

The share of each year’s papers that each country holds is tested for a
monotonic trend with the Mann-Kendall test (Mann, 1945); the size of the
trend is Sen’s (1968) slope, in percentage points a year. Years that
depend on each other make the test too ready to call a trend, so the
test is repeated with the correction of Hamed and Rao (1998)
(`serial_p`, `holds`). The correction is computed only when every year
of the span has papers, and the years read here start in 2009 for that
reason.

\
`trends`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`trends`

**The 10 most frequent countries by year, 2009 to 2026**

| year | name          | papers | percent | rank | citations_per_paper |
|-----:|:--------------|-------:|--------:|-----:|--------------------:|
| 2009 | United States |      7 |   87.50 |    1 |               66.57 |
| 2010 | United States |     14 |   82.35 |    1 |               78.43 |
| 2011 | United States |     11 |     100 |    1 |               98.91 |
| 2012 | United States |      6 |   54.55 |    1 |              119.17 |
| 2013 | United States |     19 |   73.08 |    1 |               50.21 |
| 2014 | United States |     16 |      64 |    1 |               84.88 |
| 2015 | United States |     13 |      50 |    1 |               76.85 |
| 2016 | United States |     14 |   58.33 |    1 |               19.71 |
| 2017 | United States |     17 |   42.50 |    1 |                  49 |
| 2018 | United States |     19 |   42.22 |    1 |               26.16 |
| 2019 | United States |     38 |   53.52 |    1 |               30.13 |
| 2020 | United States |     37 |   52.86 |    1 |               17.32 |
| 2021 | United States |     35 |   48.61 |    1 |               19.14 |
| 2022 | United States |     36 |   59.02 |    1 |                9.42 |
| 2023 | United States |     24 |   36.36 |    1 |                   8 |
| 2024 | United States |     30 |   45.45 |    1 |                4.17 |
| 2025 | United States |     24 |   51.06 |    1 |                2.79 |
| 2026 | United States |     27 |   38.03 |    1 |               0.444 |
| 2009 | Germany       |      0 |       0 |      |                     |
| 2010 | Germany       |      0 |       0 |      |                     |

*20 of 180 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "trends") is the table.*

**tests**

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

The table of tests lists the ten countries with most papers, the fastest
risers first. The share of the United States falls from 87.5% of the
papers of 2009 to 38.0% of those of 2026, by 2.28 points a year (95%
interval 1.17 to 3.54), and the fall holds after the correction. Germany
rises by 0.31 points a year (0.07 to 0.63), to 11.3% of the papers of
2026. Turkey, Ireland, Spain and Switzerland are also called rising, but
their slopes are 0.12 points a year or less. The odds that a paper comes
from a country change each year by the odds ratio in the last columns,
and its interval leaves 1 only for Spain (1.32; 1.02 to 1.70), Germany
(1.18; 1.04 to 1.34) and the United States (0.921; 0.879 to 0.964): the
field is moving away from its American beginnings, slowly, with Germany
ahead of the others. The ten p-values are not adjusted for the ten tests
(`adjust` does that when wanted).

The figure draws the share of each year’s papers, the quantity the test
is made on.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``trends``, measure ``=`` ``"percent"``)`

![](countries_files/figure-html/countries-trends-plot-1.png)

## International collaboration

A country’s papers, by the country of the corresponding author, are
split into single-country papers (`scp`), whose authors are all in that
country, and multiple-country papers (`mcp`), written with authors
abroad; `mcp_ratio` is the share of the second (Luukkonen et al., 1992).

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

International collaboration is rare in the largest country and common in
some of the small ones. The United States write 4.1% of their papers
with other countries (16 of 390), Germany 27.3% (9 of 33), Finland 20.8%
(5 of 24), Austria 33.3% (3 of 9) and New Zealand 45.5% (5 of 11); the
Netherlands, Spain and Italy wrote none of theirs with authors abroad.
That a large country writes less of its work with others is what
Luukkonen et al. (1992) found across the sciences.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``shared``)`

![](countries_files/figure-html/countries-collaboration-plot-1.png)

The same counts drawn on a map of the world, every country shaded by the
papers of its corresponding authors:

\
`everywhere`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"collaboration"``, n ``=`` ``"all"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``everywhere``, type ``=`` ``"map"``)`\
`#> Warning: not on the map (1): Hong Kong`

![](countries_files/figure-html/countries-map-1.png)

The map shows one dark country and a pale rest: the shading runs on the
count, and the United States hold more papers than all the other
countries together. The warning names what the map could not place: Hong
Kong has no region of its own on this map of the world and is not drawn.
The links between the countries can be drawn over the map with
`figure_map(ct, links = TRUE)`; the network of countries is the subject
of the chapter on networks.

The movement of authors from one country to another is an analysis of
the authors, `authors(ct, analysis = "mobility")`, in the chapter on
authors.

## Distribution

The distribution counts how many countries have one paper, two papers
and so on.

\
`spread`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread`

**Papers per entry of countries: 53 entries, mean 14.17, median 4,
maximum 390**

| value | count | percent | cumulative_percent |
|------:|------:|--------:|-------------------:|
|     1 |    10 |   18.87 |              18.87 |
|     2 |     8 |   15.09 |              33.96 |
|     3 |     7 |   13.21 |              47.17 |
|     4 |     6 |   11.32 |              58.49 |
|     6 |     2 |    3.77 |              62.26 |
|     7 |     1 |    1.89 |              64.15 |
|     8 |     3 |    5.66 |              69.81 |
|     9 |     2 |    3.77 |              73.58 |
|    10 |     1 |    1.89 |              75.47 |
|    11 |     3 |    5.66 |              81.13 |
|    12 |     2 |    3.77 |              84.91 |
|    13 |     2 |    3.77 |              88.68 |
|    23 |     1 |    1.89 |              90.57 |
|    24 |     1 |    1.89 |              92.45 |
|    28 |     2 |    3.77 |              96.23 |
|    33 |     1 |    1.89 |              98.11 |
|   390 |     1 |    1.89 |                100 |

**summary**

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

Ten of the 53 countries (18.9%) have one paper and 31 (58.5%) have four
or fewer; the median country has 4 papers and the mean is 14.17, pulled
up by the 390 papers of the United States. Above 13 papers there are
only six countries, at 23, 24, 28, 28, 33 and 390.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](countries_files/figure-html/countries-distribution-plot-1.png)

The figure stops at 33 papers. Its caption says what is left out: one of
the 53 countries, with 390 papers, is not drawn, and the figure draws
the smallest values, which hold up to 99% of the countries.

## Concentration

The concentration of the papers in a few countries is measured by the
Gini coefficient (Gini, 1912), twice the area between the Lorenz curve
(Lorenz, 1905) and the line of equal shares, and by the
Herfindahl-Hirschman index (Hirschman, 1964), the sum of the squared
shares; its inverse is the number of countries of equal size that would
be as concentrated. With `boot`, the index and that number have a
bootstrap interval; the column `note` says what each interval is and why
a measure has none.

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

The Gini coefficient is 0.749, on a scale from 0, when every country has
as many papers, to just under 1, when one country has them all. The
Herfindahl-Hirschman index is 0.279 (95% interval 0.243 to 0.314): the
papers are as concentrated as if 3.58 countries (3.18 to 4.11) shared
them equally. The largest country, 1% of the 53, holds 51.9% of the 751
papers, and one country is enough for half of them; that count has no
interval.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``uneven``)`

![](countries_files/figure-html/countries-concentration-plot-1.png)

## Thresholds

The thresholds count how many countries have at least a given number of
papers, and what share of the papers they hold.

\
`above`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`above`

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

The 22 countries with five papers or more (41.5% of the countries) hold
90.6% of the papers; the 14 with ten or more hold 82.4%, and the 6 with
twenty or more hold 70.0%. Only the United States pass fifty.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``above``)`

![](countries_files/figure-html/countries-thresholds-plot-1.png)

## Combinations

The combinations are the sets of countries that the papers carry,
counted for the most frequent countries and drawn as an UpSet plot (Lex
et al., 2014). The corresponding author gives a paper one country, so
the combinations are read from the countries of all the authors,
`column = "country"`.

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

Of the 591 papers with an author in one of the ten countries followed,
nearly all have authors in one of them alone: 397 papers in the United
States alone, 34 in Germany alone. The most frequent pair, the United
States with Ireland, has three papers, and the next pairs have two each.
The collaboration of this field, where it crosses borders, is spread
over many pairs of countries, none of them a lasting partnership.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](countries_files/figure-html/countries-combinations-plot-1.png)

## Timing

The timing places each country in the years of its papers: the first
quartile, the median and the third quartile of the years of its papers.
The countries are ordered by their median year, so the figure reads as
the order in which the countries came to the field.

\
`timed`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"timing"``, n ``=`` ``15``)`\
`#> trend_topics: 15 of 53 terms shown; left out: 14 beyond n_per_year = 5 in their median year, 6 below min_freq = 2, 0 outside median_years 2013 to 2026, 18 beyond n = 15`\
`timed`

**Trend topics of countries: 15 terms, median years 2017 to 2024**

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

**terms**

| term           | frequency | year_q1 | year_median | year_q3 | rank | status            |
|:---------------|----------:|--------:|------------:|--------:|-----:|:------------------|
| Slovakia       |         1 |    2013 |        2013 |    2013 |    1 | below_min_freq    |
| Israel         |         8 |    2012 |        2014 |    2025 |    1 | beyond_n          |
| Romania        |         1 |    2014 |        2014 |    2014 |    2 | below_min_freq    |
| Italy          |        11 |    2017 |        2017 |    2019 |    1 | shown             |
| Puerto Rico    |         1 |    2018 |        2018 |    2018 |    1 | below_min_freq    |
| Brazil         |        13 |    2018 |        2019 |    2021 |    1 | shown             |
| Sweden         |        10 |    2017 |        2019 |    2024 |    2 | shown             |
| Denmark        |         9 |    2017 |        2019 |    2021 |    3 | beyond_n          |
| Australia      |         7 |    2018 |        2019 |    2022 |    4 | beyond_n          |
| Greece         |         6 |    2018 |        2019 |    2020 |    5 | beyond_n          |
| Singapore      |         4 |    2018 |        2019 |    2020 |    6 | beyond_n_per_year |
| China          |         3 |    2019 |        2019 |    2019 |    7 | beyond_n_per_year |
| France         |         3 |    2018 |        2019 |    2022 |    8 | beyond_n_per_year |
| Peru           |         2 |    2018 |        2019 |    2020 |    9 | beyond_n_per_year |
| United States  |       390 |    2016 |        2020 |    2023 |    1 | shown             |
| United Kingdom |        28 |    2015 |        2020 |    2023 |    2 | shown             |
| Finland        |        24 |    2018 |        2020 |    2022 |    3 | shown             |
| New Zealand    |        11 |    2017 |        2020 |    2022 |    4 | shown             |
| Hungary        |         2 |    2018 |        2020 |    2022 |    5 | beyond_n          |
| Turkey         |        28 |    2020 |        2021 |    2023 |    1 | shown             |

*20 of 53 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "terms") is the table.*

The message counts the countries left out, each under one rule
(`n_per_year`, `min_freq`, `median_years` or `n`), and the table `terms`
lists every country with its status. Italy has the earliest median year
of the fifteen countries shown (2017), then Brazil and Sweden (2019);
the United States, the United Kingdom, Finland and New Zealand have
their median in 2020. Germany (2023) and Spain (2024) have the latest
medians, which matches their rising shares in the trends above.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](countries_files/figure-html/countries-timing-plot-1.png)

## The countries in one call

The analyses above are also run together:
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md)
with `analysis = "all"` runs every one, and `n`, `span` and `remove` go
to each analysis that has them.

\
`whole`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``)`\
`#> trend_topics: 10 of 53 terms shown; left out: 14 beyond n_per_year = 5 in their median year, 6 below min_freq = 2, 0 outside median_years 2013 to 2026, 23 beyond n = 10`\
`whole`\
`#> countries(): 8 analyses`\
`#>   descriptives   10 rows`\
`#>   trends         200 rows`\
`#>   collaboration  10 rows`\
`#>   distribution   17 rows`\
`#>   concentration  10 rows`\
`#>   thresholds     7 rows`\
`#>   combinations   8 rows`\
`#>   timing         10 rows`\
`#> Take a table with get_results(x, analysis = "descriptives")`

In this one call each analysis runs with its defaults and the `n` given:
the trends read every year, and the combinations are those of the
corresponding author’s country, so each is one country alone. For the
sets of countries on the papers, run the combinations alone with
`column = "country"`, as above.

The figures of all the analyses together:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](countries_files/figure-html/countries-plot-1.png)![](countries_files/figure-html/countries-plot-2.png)![](countries_files/figure-html/countries-plot-3.png)![](countries_files/figure-html/countries-plot-4.png)![](countries_files/figure-html/countries-plot-5.png)![](countries_files/figure-html/countries-plot-6.png)![](countries_files/figure-html/countries-plot-7.png)![](countries_files/figure-html/countries-plot-8.png)

## Every table and figure of the countries

Every table and every figure of the countries is taken from the one
result of
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
in the same way.

\
`# Run: countries(data, analysis = )`\
`whole`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``)``                                       ``# the three core analyses`\
`whole`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``)``             ``# every analysis; n, span and remove go to each`\
`shared`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"collaboration"``, n ``=`` ``15``)``  ``# one analysis, with its own arguments`\
`fractional`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, analysis ``=`` ``"descriptives"``, counting ``=`` ``"fractional"``)``  ``# papers shared among the countries`\
`whole`` ``<-`` `[`countries`](https://pak.dynasite.org/scientometrics/reference/countries.md)`(``ct``, plot ``=`` ``TRUE``)``                          ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                                  ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"descriptives"``)``                       ``# papers, years, authors, citations of each country`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``)``                             ``# papers and share of each country in each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"tests"``)``            ``# the test of trend of each country`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"collaboration"``)``                      ``# papers, scp, mcp and citations of each country`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``)``                       ``# countries with one paper, two papers ...`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``, table ``=`` ``"summary"``)``    ``# mean, median, quantiles of the papers per country`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"concentration"``)``                      ``# Gini, HHI, top shares, countries for half`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"thresholds"``)``                         ``# countries with at least 1, 2, 5 ... papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"combinations"``)``                       ``# the sets of countries on the papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``)``                             ``# quartiles of the years of each country shown`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``, table ``=`` ``"terms"``)``            ``# every country, with why it is shown or not`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                         ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``)``                              ``# papers of each country`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``, type ``=`` ``"treemap"``)``            ``# the same as a treemap`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``)``                                    ``# papers of each country, year by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``, measure ``=`` ``"percent"``)``               ``# the share of each year's papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"collaboration"``)``                             ``# single- and multiple-country papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"collaboration"``, type ``=`` ``"map"``)``               ``# the countries on a world map`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"distribution"``)``                              ``# countries by number of papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"concentration"``)``                             ``# the Lorenz curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"thresholds"``)``                                ``# shares of countries and papers above each threshold`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"combinations"``)``                              ``# the UpSet plot of the combinations`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"timing"``)``                                    ``# the years of each country`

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

Luukkonen, T., Persson, O., & Sivertsen, G. (1992). Understanding
patterns of international scientific collaboration. *Science,
Technology, & Human Values, 17*(1), 101–126.
<https://doi.org/10.1177/016224399201700106>

Luukkonen, T., Tijssen, R. J. W., Persson, O., & Sivertsen, G. (1993).
The measurement of international scientific collaboration.
*Scientometrics, 28*(1), 15–36. <https://doi.org/10.1007/BF02016282>

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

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

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>

Waltman, L., & van Eck, N. J. (2015). Field-normalized citation impact
indicators and the choice of an appropriate counting method. *Journal of
Informetrics, 9*(4), 872–894.
<https://doi.org/10.1016/j.joi.2015.08.001>
