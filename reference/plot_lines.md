# Draw a result as one kind of figure

Each `plot_` function draws a result in one form. `plot(x)`, or
`plot = TRUE` in the call that made the result, draws its default
figure; these functions choose another. Printing a result names the
figures that apply to it.

For a result of entries by year
([`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
and the like): `plot_lines()`, `plot_highlight()` (each entry over the
others in grey), `plot_panels()` (a panel per entry), `plot_bubble()`,
`plot_index()` (each entry against its first year),
`plot_distribution()` (the shares of each year), `plot_citations()`
(with the citations per paper) and
[`plot_bands()`](https://pak.dynasite.org/scientometrics/reference/plot_bands.md).

For a result of two fields crossed
([`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
and the like): `plot_matrix()`, `plot_heatmap()`, `plot_stacked()`,
`plot_contrast()`, `plot_rose()` and
[`plot_marimekko()`](https://pak.dynasite.org/scientometrics/reference/plot_bar.md).

For a ranking of entries see
[`plot_bar()`](https://pak.dynasite.org/scientometrics/reference/plot_bar.md).

## Usage

``` r
plot_lines(x, n = NULL, ...)

plot_highlight(x, n = NULL, ...)

plot_panels(x, n = NULL, ...)

plot_bubble(x, n = NULL, ...)

plot_index(x, n = NULL, ...)

plot_distribution(x, n = NULL, ...)

plot_citations(x, n = NULL, ...)

plot_matrix(x, n = NULL, ...)

plot_heatmap(x, n = NULL, ...)

plot_stacked(x, n = NULL, ...)

plot_contrast(x, n = NULL, ...)

plot_rose(x, n = NULL, ...)
```

## Arguments

- x:

  A result of the package that the figure applies to.

- n:

  Draw only the first `n` entries of the result: a whole number of 1 or
  more. Default `NULL`: every entry the result holds, the same set in
  every kind of figure. `plot_distribution()` gives each of up to nine
  entries a band; past nine, the eight most frequent a band each and the
  others one band together, "Other".

- ...:

  Further arguments of
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), such as
  `measure` or `case`.

## Value

A `ggplot`.

Raises `scientometrics_bad_input` when `x` is not a result of the
package or the figure does not apply to it.

## See also

[`plot_bar()`](https://pak.dynasite.org/scientometrics/reference/plot_bar.md),
[`plot_bands()`](https://pak.dynasite.org/scientometrics/reference/plot_bands.md),
[`plot_save()`](https://pak.dynasite.org/scientometrics/reference/plot_save.md)

## Examples

``` r
papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
         "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
         "AI", "AI", "AI", "AI; LMS")
)
topics <- keyword_trends(papers, n = 3)
plot_lines(topics)

plot_panels(topics)
```
