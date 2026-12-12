# Cross-tabulate the entries of two fields

`keyword_cooccurrence()` counts the papers with each pair of a keyword
and an entry of a second field, such as a country or a source, and
compares each count with the count expected from the totals of the two
entries. The companion functions cross-tabulate authors, sources,
countries, institutions and document types with a second field.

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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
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
  plot = FALSE,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- by:

  Second field: `"countries"`, `"keywords"`, `"keywords_plus"`,
  `"authors"`, `"sources"`, `"institutions"` or `"document_types"`.
  Default `"countries"`; for `country_cooccurrence()`, `"keywords"`.

- n:

  Number of entries of the field in the table, the most frequent first;
  a positive integer, `Inf` or `"all"`. Default 20.

- column, by_column:

  Columns analysed in place of the columns of the field and of `by`.
  Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Values excluded from both fields, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- by_n:

  Number of entries of `by` in the table, the most frequent first; a
  positive integer, `Inf` or `"all"`. Default `n`.

- plus:

  Whether to analyse Keywords Plus in place of the author keywords;
  keywords only. Default `FALSE`.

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

A `scientometrics_result` with one table. `plot(x, type = )` draws the
figures listed in
[`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md).

`get_results(x, "cooccurrence")`, one row per pair with at least one
paper, most papers first:

- `name`, `by`: entries of the field and of `by`;

- `papers`: number of papers with both entries;

- `percent_name`, `percent_by`: `papers` as a percentage of the sum over
  the pairs of `name` and over the pairs of `by`;

- `expected`: expected count under independence;

- `residual`: Pearson residual.

## Estimator

The table contains the `n` most frequent entries of the field and the
`by_n` most frequent entries of `by`, counted as in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).
A paper counts once for a pair. With \\(n\_{ij}\\) the number of papers
with entries \\(i\\) and \\(j\\), \\(n\_{i+}\\) and \\(n\_{+j}\\) the
row and column sums and \\(n\_{++}\\) the sum of the table, the expected
count and the Pearson residual are \$\$E\_{ij} = \frac{n\_{i+}
n\_{+j}}{n\_{++}}, \qquad r\_{ij} = \frac{n\_{ij} -
E\_{ij}}{\sqrt{E\_{ij}}}.\$\$

## Interpretation

A positive residual indicates more papers with both entries than
expected under independence, and a negative residual fewer. The residual
is descriptive: a paper with several entries contributes to several
cells, and the cells are not independent. Expected counts and
percentages depend on `n` and `by_n`.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for a
  field; no paper in `span`; the same field and column twice.

- Message: number of entries excluded by `remove`, and the values not
  found.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for one field;
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for links within one field;
[`keyword_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
for combinations of entries of one field.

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
#> Figures: plot(x), plot_matrix(x), plot_heatmap(x), plot_stacked(x), plot_contrast(x), plot_rose(x), plot_marimekko(x)
keyword_cooccurrence(papers, by = "countries", n = 1)
#> Keywords by countries
#>                name      by papers percent_name percent_by expected residual
#>  LEARNING ANALYTICS FINLAND      1          100        100        1        0
#> 
#> Figures: plot(x), plot_matrix(x), plot_heatmap(x), plot_stacked(x), plot_contrast(x), plot_rose(x), plot_marimekko(x)
```
