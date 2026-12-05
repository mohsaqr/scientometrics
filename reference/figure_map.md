# Draw the countries of a corpus on a world map, with their collaboration links

`figure_map()` shades each country of the papers on a world map by its
papers and, with `links = TRUE`, draws the collaboration network of the
countries over it. It answers where a field is published and which
countries publish together. It is a figure of geography; for a network
without a map, see
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md).

## Usage

``` r
figure_map(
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

  How a paper counts for a link, as in bibnets: `"full"` (default),
  `"fractional"`, `"paper"`, `"strength"`, and for authors the methods
  by position (`"harmonic"`, `"arithmetic"`, `"geometric"`,
  `"first_last"` and the others).

- similarity:

  How a link is put in proportion to its two ends, as in bibnets:
  `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
  `"inclusion"` or `"equivalence"`.

- threshold:

  The smallest weight a link is kept at. Default 0: all.

- min_occur:

  The fewest papers an entry is kept with. Default 1.

- n:

  With `links = TRUE`, keep the `n` countries with most papers and the
  links among them (the `top_n` of bibnets): a whole number of 1 or
  more; `NULL`, `Inf` or `"all"` keeps every entry. Default 20, so that
  the lines can be told apart.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- ...:

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top_n` for `n`. Any other
  argument is refused.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

A `ggplot`: one polygon layer of the countries (the shading in the
column `papers` of its data, `NA` for a country without papers) and,
with `links = TRUE`, a second layer of segments, one per link drawn.

Raises `scientometrics_bad_input` for a bad `data` or `links`, when the
data has no countries, and when the network has no link;
`scientometrics_missing_package` when maps, or bibnets for the links, is
not installed. Warns `scientometrics_map_unmatched` for a country that
is not on the map (Hong Kong, Macao), which is then not drawn. A
`measure` other than the two is refused by
[`match.arg()`](https://rdrr.io/r/base/match.arg.html).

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
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
for a network without a map.

## Examples

``` r
papers <- data_tidy(data.frame(
  country = c("Finland; Spain", "Finland", "Spain; Australia"),
  corresponding_country = c("Finland", "Finland", "Spain"), year = 2021:2023
))
if (requireNamespace("maps", quietly = TRUE)) {
  figure_map(papers)
  figure_map(papers, measure = "percent")
  if (requireNamespace("bibnets", quietly = TRUE)) figure_map(papers, links = TRUE)
}
#> plot_map: countries network of bibnets: counting = "full", similarity = "none", threshold = 0, min_occur = 1, n = 20: 3 entries, 2 links
```
