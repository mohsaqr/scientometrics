# Draw a ranking of entries as bars, a treemap, a marimekko, a waffle or alluvials

`plot_bar()`, `plot_treemap()`, `plot_marimekko()`, `plot_waffle()` and
[`plot_alluvial()`](https://pak.dynasite.org/scientometrics/reference/plot_alluvial.md)
each draw a ranking of entries (sources, authors, countries, keywords,
document types and the like) as one kind of figure. Each is
`plot(x, type = ...)` under a name of its own, and takes the same
further arguments.

Every kind draws the entries the result holds, the same set in each: the
`n` entries asked for when the result was made. `n` here draws only the
first `n` of them.

- `plot_bar()`: a bar per entry, as long as its papers, the count
  written at its end; a table by period has a panel per period. Up to 40
  entries are one column of bars; more are set in columns side by side
  (two up to 80 entries, three up to 120, four up to 160), each
  continuing the ranking of the one before on the same axis, with
  smaller text. Past 160 entries the first 160 are drawn, the most whose
  names can be read, and a message says so.

- `plot_treemap()`: a tile per entry, its area the papers; a panel per
  period. Needs treemapify.

- `plot_marimekko()`: tiles whose areas are shares of the papers of the
  entries of the result. The eight most frequent entries are a tile
  each; the other entries of the result are one tile together, "Other",
  named with how many they are. A panel per period, an entry in the same
  colour in each.

- `plot_waffle()`: a hundred squares shared among the same parts (the
  eight most frequent entries and "Other" for the others of the result)
  in proportion to their papers; a panel per period.

- [`plot_alluvial()`](https://pak.dynasite.org/scientometrics/reference/plot_alluvial.md):
  the entries' shares flowing from period to period. It needs a table by
  period (`every =`). Needs ggalluvial. Past nine entries, the eight
  that rank highest in any period flow each on its own and the others
  together as "Other".

## Usage

``` r
plot_bar(x, n = NULL, ...)

plot_treemap(x, n = NULL, ...)

plot_marimekko(x, n = NULL, ...)

plot_waffle(x, n = NULL, ...)
```

## Arguments

- x:

  A ranking: the result of
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  or
  [`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md),
  with or without `every`.

- n:

  Draw only the first `n` entries of the result (of each period, for a
  table by period): a whole number of 1 or more. Default `NULL`: every
  entry the result holds.

- ...:

  Further arguments of
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), such as
  `case`, `label` (for a marimekko: `"percent"`, `"count"` or `"none"`)
  or `measure` (for bars: `"papers"` or `"percent"`).

## Value

A `ggplot`. A bar figure has a layer of bars and one of counts; a waffle
a layer of a hundred tiles per panel; a marimekko a layer of one
rectangle per part drawn.

Raises `scientometrics_bad_input` when `x` is not a result of the
package, when the figure does not apply to it (a ranking of another
result, an alluvial plot of a table that is not by period) or an
argument does not apply to the figure, and
`scientometrics_missing_package` when treemapify or ggalluvial is needed
and not installed.

## Details

The squares of a waffle are shared by largest remainders: each entry
takes the whole part of `100 * share`, and the squares left go to the
largest fractional parts, so that they add to a hundred. The tiles of a
marimekko fill the space once: the first entry takes its share of the
longer side, and the others are laid out in what is left. Shares are of
the papers of the entries the table holds. In the figures of parts each
part is numbered, and the number is written on the figure and in the
legend, so that no part is read by colour alone.

## See also

[`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md),
the method these call;
[`plot_map()`](https://pak.dynasite.org/scientometrics/reference/plot_map.md)
for countries on a world map;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).

## Examples

``` r
papers <- data.frame(
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
  PY = c(2020, 2020, 2021, 2022, 2022, 2023)
)
sources <- source_descriptives(papers)
plot_bar(sources)

plot_marimekko(sources)

# 50, 33 and 17 squares: the 17th square of 1/6 goes to the largest remainder.
plot_waffle(sources)

if (requireNamespace("treemapify", quietly = TRUE)) plot_treemap(sources)

by_period <- source_descriptives(papers, every = 2)
plot_bar(by_period)

if (requireNamespace("ggalluvial", quietly = TRUE)) plot_alluvial(by_period)
```
