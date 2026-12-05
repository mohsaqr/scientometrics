# Draw a set of figures one after the other

[`print()`](https://rdrr.io/r/base/print.html) of a
`scientometrics_figures` draws each of its figures in turn on the
current graphics device. Such a set is what `plot(x, combined = FALSE)`
returns for a
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md),
[`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
or
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
result: one `ggplot` per section of indicators, in place of one figure
with a panel for every indicator.

## Usage

``` r
# S3 method for class 'scientometrics_figures'
print(x, ...)
```

## Arguments

- x:

  A `scientometrics_figures`: a list of `ggplot` objects named by their
  section.

- ...:

  Unused.

## Value

`x`, invisibly. The figures are drawn as a side effect.

## See also

[`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md),
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)

## Examples

``` r
papers <- data.frame(year = rep(2012:2021, each = 6), authors = "A; B",
                     keywords = rep(c("a; b", "b; c", "c; d"), 20))
status <- field_trends(papers, references = FALSE)
figures <- plot(status, combined = FALSE)
names(figures)
#> [1] "Output"        "Collaboration" "Community"     "Themes"       
figures



```
