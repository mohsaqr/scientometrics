# Count the papers that share an entry of one field and an entry of another

`keyword_cooccurrence()` counts, for each pair of an entry of one field
and an entry of another, the papers that carry both: which keywords each
country writes about, which sources each keyword is published in. It
answers how two fields are tied together, and which pairs occur more
often than the totals of the two entries lead one to expect.

The `n` most frequent entries of the field and the `by_n` most frequent
of `by` are followed, ranked as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
ranks them; a paper counts once for a pair. Over the table of the pairs
followed, with \\(n\_{ij}\\) the papers of a pair, \\(n\_{i+}\\) and
\\(n\_{+j}\\) the sums of its row and its column and \\(n\_{++}\\) the
sum of the table, `expected` is \\(n\_{i+} n\_{+j} / n\_{++}\\) and
`residual` the Pearson residual \\((n\_{ij} - expected) /
\sqrt{expected}\\). The residual describes the table and is not a test:
a paper with several entries is in several cells.

## Usage

``` r
keyword_cooccurrence(
  data,
  by = "countries",
  n = 20,
  column = NULL,
  by_column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  by_n = n,
  plus = FALSE,
  drop = NULL,
  plot = FALSE
)

author_cooccurrence(
  data,
  by = "countries",
  n = 20,
  column = NULL,
  by_column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  by_n = n,
  drop = NULL,
  plot = FALSE
)

source_cooccurrence(
  data,
  by = "countries",
  n = 20,
  column = NULL,
  by_column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  by_n = n,
  drop = NULL,
  plot = FALSE
)

country_cooccurrence(
  data,
  by = "keywords",
  n = 20,
  column = NULL,
  by_column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  by_n = n,
  drop = NULL,
  plot = FALSE
)

institution_cooccurrence(
  data,
  by = "countries",
  n = 20,
  column = NULL,
  by_column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  by_n = n,
  drop = NULL,
  plot = FALSE
)

type_cooccurrence(
  data,
  by = "countries",
  n = 20,
  column = NULL,
  by_column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  by_n = n,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- by:

  The field to cross the entries with: `"countries"`, `"keywords"`,
  `"authors"`, `"sources"`, `"institutions"`, `"keywords_plus"` or
  `"document_types"`; not the field of the function itself.

- n:

  How many of the most frequent entries of the field to follow: a whole
  number of 1 or more, or `Inf` or `"all"` for every one. Default 20, as
  everywhere in the package. `n` counts entries, and an entry takes one
  row for each entry of `by` it shares a paper with, so the table can be
  up to `n` times `by_n` rows long.

- column, by_column:

  A column to read in place of the field's own, for the field and for
  `by`. Default `NULL`: the field's own column.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- remove:

  Values left out of the count: the search terms of the study
  (`learning analytics` in a study of learning analytics) or words too
  general to say anything. A character vector, or a data frame or file
  whose first column holds them. Only a whole value is left out, never
  part of one; capitals and spacing are overlooked. The data is not
  changed, and a message counts what was left out. Default `NULL`:
  nothing.

- by_n:

  How many of the most frequent entries of `by` to follow: one whole
  number. Default: `n`.

- plus:

  For keywords only: `TRUE` counts the Keywords Plus of the database in
  place of the authors' keywords. Default `FALSE`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. `get_results(x, "cooccurrence")` has one row
per pair of followed entries that share at least one paper, most papers
first (then `name`, then `by`): `name` (the entry of the subject), `by`
(the entry of `by`), `papers` (papers with both), `percent_name` (the
pair's percent of the papers of `name` over the pairs followed),
`percent_by` (the same for `by`), `expected` (the papers the totals give
the pair, were the two unrelated) and `residual` (the Pearson residual:
above 0, more papers than expected). `plot(x, type = )` draws it as a
matrix of bubbles (the default), a heatmap and other figures listed in
[`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md).

Raises `scientometrics_bad_input` when `data` is not a data frame, `by`
is not a field, the two are the same field read from the same column,
`n` or `by_n` is not a whole number of 1 or more, `sep` is not one
string, or a column is missing.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for each field alone,
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the links within one field.

## Examples

``` r
papers <- data.frame(
  DE = c("LEARNING ANALYTICS;MOOCS", "LEARNING ANALYTICS", "MOOCS"),
  AU1_CO = c("FINLAND", "SPAIN", "FINLAND"),
  SR = c("A, 2020", "B, 2021", "C, 2021")
)
# MOOCS is in two Finnish papers; LEARNING ANALYTICS in one Finnish and one Spanish.
keyword_cooccurrence(papers, by = "countries")
#> Keywords by countries
#>                name      by papers percent_name percent_by expected residual
#>               MOOCS FINLAND      2          100      66.67      1.5   0.4082
#>  LEARNING ANALYTICS FINLAND      1           50      33.33      1.5  -0.4082
#>  LEARNING ANALYTICS   SPAIN      1           50     100.00      0.5   0.7071
#> 
#> Figures: plot(x), figure_matrix(x), figure_heatmap(x), figure_stacked(x), figure_contrast(x), figure_rose(x), figure_marimekko(x)
keyword_cooccurrence(papers, by = "countries", n = 1)
#> Keywords by countries
#>                name      by papers percent_name percent_by expected residual
#>  LEARNING ANALYTICS FINLAND      1          100        100        1        0
#> 
#> Figures: plot(x), figure_matrix(x), figure_heatmap(x), figure_stacked(x), figure_contrast(x), figure_rose(x), figure_marimekko(x)
```
