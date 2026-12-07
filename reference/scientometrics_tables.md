# Print, stack and draw the tables a verb returns for every field

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md),
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
and
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md),
called for every field, count every field the data has and return a
`scientometrics_tables`: one result per field, named by the field
(`"sources"`, `"authors"`, `"institutions"`, `"countries"`,
`"keywords"`, `"keywords_plus"`, `"document_types"`), each the result
the verb returns for that field alone. These methods print the set,
stack it into one data frame, and draw it.

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) puts the
main tables one under the other, the field in a first column `what`. A
column that one field's table lacks (such as `papers_fractional`, which
only the authors have) is `NA` for the other fields. With `table`, it
returns the main table of one field.
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
hands over every table of the set, further tables included, as a named
list.

## Usage

``` r
# S3 method for class 'scientometrics_tables'
print(x, ...)

# S3 method for class 'scientometrics_tables'
as.data.frame(x, row.names = NULL, optional = FALSE, ..., table = NULL)

# S3 method for class 'scientometrics_tables'
plot(x, ...)
```

## Arguments

- x:

  A `scientometrics_tables`, from one of the verbs above called for
  every field.

- ...:

  For [`print()`](https://rdrr.io/r/base/print.html), passed to the
  print method of each result (for example `n`, the rows shown of each).
  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html), passed
  to the plot method of each result (for example `type` or `measure`).

- row.names, optional:

  Unused; present for the generic.

- table:

  For [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html):
  the field whose table is wanted, such as `"keywords"`. Default `NULL`:
  every table, stacked.

## Value

[`print()`](https://rdrr.io/r/base/print.html) prints the result of each
field, a blank line after each, and returns `x` invisibly.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns a
base data frame: without `table`, one row per entry of each field, with
a first column `what` (the field) before the columns of the tables; with
`table`, the main table of that field alone.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) prints the
figure of each field and returns the figures invisibly, a list of
`ggplot` objects named by field. Raises `scientometrics_bad_input` when
`table` is not one non-empty string or names a field the set does not
hold.

## See also

[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for every table of the set;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md),
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
and
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md),
which make it.
