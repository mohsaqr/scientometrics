# Draw the countries of a corpus on a world map, with their collaboration links

`plot_map()` shades each country of the papers on a world map by its
papers and, with `links = TRUE`, draws the collaboration network of the
countries over it. It answers where a field is published and which
countries publish together. It is a figure of geography; for a network
without a map, see
[`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md).

## Usage

``` r
plot_map(
  data,
  measure = c("papers", "percent"),
  links = FALSE,
  counting = "full",
  similarity = "none",
  threshold = 0,
  min_occur = 1L,
  n = 20,
  span = NULL,
  ...,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, with the countries in it
  ([`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)).
  Or the result of
  [`author_mobility()`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md):
  its flows are drawn as arrows, as wide as the authors who moved, and
  each country is shaded by its migrants in less its migrants out; the
  other arguments are then not used.

- measure:

  What a country is shaded by: `"papers"` (default), the count, or
  `"percent"`, the share of the papers.

- links:

  `TRUE` draws the links between the countries. Default `FALSE`: the
  countries alone.

- counting:

  Counting method of bibnets: `"full"` (default), `"fractional"`,
  `"paper"` or `"strength"`; for authors also the methods by position on
  the byline, such as `"harmonic"`, `"arithmetic"`, `"geometric"` and
  `"first_last"`.

- similarity:

  Normalisation of the weights by the frequencies of the two entries:
  `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
  `"inclusion"` or `"equivalence"`.

- threshold:

  Minimum weight of a link. Default 0, all links.

- min_occur:

  Minimum number of papers per entry. Default 1. bibnets does not apply
  it with a counting method by position.

- n:

  With `links = TRUE`, keep the `n` countries with most papers and the
  links among them (the `top_n` of bibnets): a whole number of 1 or
  more; `NULL`, `Inf` or `"all"` keeps every entry. Default 20, so that
  the lines can be told apart.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- ...:

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top_n` for `n`. Any other
  argument is refused.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

## Value

A `ggplot`: one polygon layer of the countries (the shading in the
column `papers` of its data, `NA` for a country without papers) and,
with `links = TRUE`, a second layer of segments, one per link drawn.

Raises `scientometrics_bad_input` for a bad `data` or `links`, when the
data has no countries, and when the network has no link;
`scientometrics_missing_package` when maps, or bibnets for the links, is
not installed. Warns `scientometrics_map_unmatched` for a country that
is not on the map (Hong Kong, Macao), which is then not drawn. A
`measure` other than the two is refused with `scientometrics_bad_input`.

## Details

A country is shaded by the papers of its corresponding authors, as
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
counts them (`measure = "papers"`), or by its share of those papers, in
percent (`measure = "percent"`). Names that are one region of the map
(England and Scotland) add up. The links are the country network of
bibnets, `network_of(data, "countries", ...)`, built with the
`counting`, `similarity`, `threshold`, `min_occur` and `n` given here,
and drawn as they come back: each link is a line between the middles of
the two countries, as wide as its `weight`. A message states the
arguments used and the links drawn.

## See also

[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
for the counts,
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the links,
[`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)
for a network without a map.

## Examples

``` r
papers <- data_tidy(data.frame(
  country = c("Finland; Spain", "Finland", "Spain; Australia"),
  corresponding_country = c("Finland", "Finland", "Spain"), year = 2021:2023
))
if (requireNamespace("maps", quietly = TRUE)) {
  plot_map(papers)
  plot_map(papers, measure = "percent")
  if (requireNamespace("bibnets", quietly = TRUE)) plot_map(papers, links = TRUE)
}
#> plot_map: countries network of bibnets: counting = "full", similarity = "none", threshold = 0, min_occur = 1, n = 20: 3 entries, 2 links
```
