# Draw a result as one kind of figure

Each `figure_` function draws a result in one form. `plot(x)`, or
`plot = TRUE` in the call that made the result, draws its default
figure; these functions choose another. Printing a result names the
figures that apply to it.

For a result of entries by year
([`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
and the like): `figure_lines()`, `figure_highlight()` (each entry over
the others in grey), `figure_panels()` (a panel per entry),
`figure_bubble()`, `figure_index()` (each entry against its first year),
`figure_distribution()` (the shares of each year), `figure_citations()`
(with the citations per paper) and
[`figure_bands()`](https://pak.dynasite.org/scientometrics/reference/figure_bands.md).

For a result of two fields crossed
([`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
and the like): `figure_matrix()`, `figure_heatmap()`,
`figure_stacked()`, `figure_contrast()`, `figure_rose()` and
[`figure_marimekko()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md).

For a ranking of entries see
[`figure_bar()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md).

## Usage

``` r
figure_lines(x, n = NULL, ...)

figure_highlight(x, n = NULL, ...)

figure_panels(x, n = NULL, ...)

figure_bubble(x, n = NULL, ...)

figure_index(x, n = NULL, ...)

figure_distribution(x, n = NULL, ...)

figure_citations(x, n = NULL, ...)

figure_matrix(x, n = NULL, ...)

figure_heatmap(x, n = NULL, ...)

figure_stacked(x, n = NULL, ...)

figure_contrast(x, n = NULL, ...)

figure_rose(x, n = NULL, ...)
```

## Arguments

- x:

  A result of the package that the figure applies to.

- n:

  Draw only the first `n` entries of the result: a whole number of 1 or
  more. Default `NULL`: every entry the result holds, the same set in
  every kind of figure. `figure_distribution()` gives each of up to nine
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

[`figure_bar()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md),
[`figure_bands()`](https://pak.dynasite.org/scientometrics/reference/figure_bands.md),
[`figure_save()`](https://pak.dynasite.org/scientometrics/reference/figure_save.md)

## Examples

``` r
papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
         "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
         "AI", "AI", "AI", "AI; LMS")
)
topics <- keyword_trends(papers, n = 3)
figure_lines(topics)

figure_panels(topics)
```
