# Count the corresponding authors' countries, with single- and multiple-country papers

`country_collaboration()` counts the papers of each country, by the
country of the corresponding author, and splits them into single-country
papers (`scp`, all authors in that one country) and multiple-country
papers (`mcp`, written with authors abroad), with the citations they
received. It answers "which countries publish this literature, and how
much of it do they write with other countries?". The table joins the two
that bibliometrix's [`summary()`](https://rdrr.io/r/base/summary.html)
returns as `$MostProdCountries` and `$TCperCountries` (Aria &
Cuccurullo, 2017).

A paper is a single-country paper when the countries of its authors
(`country`, `AU_CO`, one entry per author, separated by `;`) name one
country. Spaces around an entry, an author at addresses in two countries
(`"Finland | Sweden"`) and two spellings of one country (`"Turkey"`,
`"Turkiye"`) are read before the countries are counted. A paper whose
authors have no country is a single-country paper of its corresponding
author's country, the only one known. `mcp_ratio` is `mcp / papers`, the
share of a country's papers written with other countries.

## Usage

``` r
country_collaboration(
  data,
  n = 20,
  span = NULL,
  every = NULL,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the columns
  `corresponding_country` (`AU1_CO`) and `country` (`AU_CO`), which
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
  adds; `cited_by_count` (`TC`) is used when present.

- n:

  How many countries to return, most papers first: a whole number of 1
  or more, or `Inf` or `"all"` for every one. Default 20.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- every:

  Describe each period of this many years on its own: `10` for decades
  (`1980-1989`, `1990-1999` ...), `5`, or `1` for single years. Periods
  start at multiples of `every`, so they do not depend on the years the
  data holds. The result is the same table for each period, stacked
  under a first column `period`; papers without a year are left out.
  Default `NULL`: all years together.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. Its table `get_results(x, "countries")` (also
`as.data.frame(x)`) has one row per country, most papers first, at most
`n` rows: `rank` (ties share the lowest rank), `country`, `papers`
(papers with a corresponding author in the country), `share` (of all
papers with a corresponding country, a proportion as bibliometrix
reports it), `percent` (the same in percent), `scp`, `mcp`, `mcp_ratio`,
and, when `data` has citation counts, `citations` (the sum over the
country's papers; `NA` when one of them has no count) and
`citations_per_paper`. With `every`, a first column `period`.
`plot(x, type = "map")` draws the countries on a world map;
[`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md)
does the same from the papers and adds the links between countries.

Raises `scientometrics_bad_input` when `data` is not a data frame with
rows; `corresponding_country` (`AU1_CO`) or `country` (`AU_CO`) is
absent (the message names
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md),
which adds them); or `n`, `span` or `every` is not valid.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics,
11*(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

## See also

[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
to read the countries from the addresses;
[`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
and its `counting` for shares of papers;
[`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md).

## Examples

``` r
# Finland leads three papers, one of them written with Spain.
papers <- data.frame(
  AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND"),
  AU_CO = c("FINLAND", "FINLAND;SPAIN", "SPAIN", "FINLAND;FINLAND"),
  TC = c(10, 4, 2, 0)
)
country_collaboration(papers)
#> Corresponding authors' countries: 2 of 2
#>  rank country papers share percent scp mcp mcp_ratio citations
#>     1 FINLAND      3  0.75      75   2   1    0.3333        14
#>     2   SPAIN      1  0.25      25   1   0    0.0000         2
#>  citations_per_paper
#>                4.667
#>                2.000
#> 
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
```
