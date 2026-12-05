# Draw the figures of the result of a subject

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) of the result
of a subject, such as `field(data)`, draws the figure of every analysis
it holds, or of the one named in `analysis`.

## Usage

``` r
# S3 method for class 'scientometrics_bundle'
plot(x, analysis = NULL, ...)
```

## Arguments

- x:

  A `scientometrics_bundle`, the result of a subject such as
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
  or
  [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md).

- analysis:

  The analysis whose figure is wanted, one of the names the result
  prints. Default `NULL`: the figure of every analysis that has one.

- ...:

  Named arguments of the figures: for instance `measure` for the
  indicators of `field(data, analysis = "trends")`, `combined`, or `n`.
  With `analysis` they go to that figure. Without it each figure that
  takes them is drawn with them; a figure that refuses them is drawn
  without, and a message names it. When no figure takes them, a
  `scientometrics_bad_input` says why.

## Value

With `analysis`, the `ggplot` of that analysis. Without it, a
`scientometrics_figures`, a list of the figures named by their analysis,
which prints each in turn. An analysis that has no figure is passed
over; one whose figure refuses these data (nothing to draw in them) is
left out with a warning of class `scientometrics_no_figure` that names
it. Raises `scientometrics_bad_input` when `analysis` names no analysis
of the result or no analysis has a figure, and
`scientometrics_figure_failed`, naming the analysis, when drawing a
figure fails for any other reason: such an error is never passed over.

## See also

[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for the tables.

## Examples

``` r
papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
         "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
         "AI", "AI", "AI", "AI; LMS")
)
topics <- keywords(papers)
plot(topics)


plot(topics, analysis = "trends")
```
