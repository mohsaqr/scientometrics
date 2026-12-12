# Measure international collaboration by country

International collaboration is measured by co-authorship between
countries. `country_collaboration()` assigns each paper to the country
of the corresponding author and divides the papers of a country into
single-country papers (`scp`), with all authors in one country, and
multiple-country papers (`mcp`), with authors in several countries. The
table combines `$MostProdCountries` and `$TCperCountries` of the
bibliometrix [`summary()`](https://rdrr.io/r/base/summary.html).

## Usage

``` r
country_collaboration(
  data,
  n = 20,
  span = NULL,
  every = NULL,
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with `corresponding_country`
  (`AU1_CO`) and `country` (`AU_CO`), one entry per author separated by
  `;`.
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
  adds both. `cited_by_count` (`TC`) is optional.

- n:

  Number of countries returned, most papers first; a positive integer,
  `Inf` or `"all"`. Default 20.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- every:

  Length in years of periods analysed separately, such as `10` for
  decades; a positive integer. Periods start at multiples of `every`
  (`1980-1989`, `1990-1999`); the first and the last are labelled with
  the first and the last year of the data. The tables have a first
  column `period`. Papers without a year are excluded. Default `NULL`,
  all years together.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with one table. `plot(x, type = "map")` draws
the countries on a world map.

`get_results(x, "countries")`, one row per country, most papers first:

- `period`: the period, with `every`;

- `rank`: rank by `papers`; ties share the lowest rank;

- `country`: the country;

- `papers`: number of papers with a corresponding author in the country;

- `share`, `percent`: `papers` as a proportion and as a percentage of
  the sum over all countries;

- `scp`, `mcp`: numbers of single-country and multiple-country papers;

- `mcp_ratio`: proportion of multiple-country papers;

- `citations`, `citations_per_paper`: total and mean citations, with a
  citation column; `NA` when a paper has no count.

## Estimator

The proportion of multiple-country papers of a country is
\$\$\frac{MCP}{SCP + MCP}.\$\$

## Classification

- The countries of a paper are the distinct entries of `country`
  (`AU_CO`). Both countries of an author with two (`"Finland | Sweden"`)
  count. Two spellings of one country (`"Turkey"`, `"Turkiye"`) count as
  one country here, and as two rows of the table.

- A paper with one country is a single-country paper. A paper without a
  country for any author is assigned to the class of the corresponding
  author alone.

- A paper with a corresponding author in two countries is a
  multiple-country paper and counts for both.

## Interpretation

The ratio ranges from 0, no international collaboration, to 1. Papers
led from another country are absent from the counts of a country.
[`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
with `counting` includes all authors.

## Assumptions

- Papers without a corresponding country are excluded.

- Records with the same `label` (`SR`) count once in `papers` and
  separately in `scp` and the citations, which lowers `mcp`;
  [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
  removes repeated records.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the function returns the stored table without computation;
`n` shortens the table. Arguments that change the analysis, such as
`span`, raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no
  `corresponding_country` or `country` column; no paper in `span`.

## See also

[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
to extract the countries from addresses;
[`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for fractional counts;
[`plot_map()`](https://pak.dynasite.org/scientometrics/reference/plot_map.md)
for a map with the links between countries.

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
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
```
