# Count the entries of a field that reach each number of papers

`keyword_thresholds()` counts, for each threshold, the entries of one
field with that many papers or more, and the share of all entries and of
all appearances they hold. It answers questions such as "how many
journals published ten papers or more, and what part of the corpus do
they carry?" and shows how thin the tail of a field is.

The entries are counted as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
counts them: one appearance per paper that names the entry. For a
threshold `k`, `entries` is the number of entries with `k` appearances
or more and `papers` the sum of their appearances; the percentages
divide these by all entries and by all appearances of the field.

## Usage

``` r
keyword_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  plus = FALSE,
  drop = NULL,
  n = 20,
  plot = FALSE
)

author_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

source_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

country_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

institution_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)

type_thresholds(
  data,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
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

- min_papers:

  The thresholds: whole numbers of 1 or more, in any order; repeated
  values are counted once. Default `c(1, 2, 5, 10, 20, 50, 100)`.

- column:

  Another column whose entries are described, in place of the field's
  own, read as a keyword field is read. Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- every:

  Describe each period of this many years on its own: `10` for decades
  (`1980-1989`, `1990-1999` ...), `5`, or `1` for single years. Periods
  start at multiples of `every`, so they do not depend on the years the
  data holds. The result is the same table for each period, stacked
  under a first column `period`; papers without a year are left out.
  Default `NULL`: all years together.

- remove:

  Values left out of the entries described: the search terms of the
  study or words too general to say anything. A character vector, or a
  data frame or file whose first column holds them. Only a whole value
  is left out, never part of one; capitals and spacing are overlooked.
  The data is not changed, and a message counts what was left out.
  Default `NULL`: nothing.

- plus:

  For keywords only: `TRUE` counts the Keywords Plus of the database in
  place of the authors' keywords. Default `FALSE`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. Its table `get_results(x, "thresholds")`
(also `as.data.frame(x)`) has one row per threshold, smallest first:
`min_papers` (the threshold), `entries` (entries with at least that many
appearances), `percent_entries` (of all entries), `papers` (the
appearances of those entries) and `percent_total` (of all appearances).
With `every`, a first column `period`.

Raises `scientometrics_bad_input` when `data` is not a data frame with
rows; the field's column (or `column`) is absent; `min_papers` is empty,
missing or not whole numbers of 1 or more; `sep` is not one non-empty
string; or `span` or `every` is not valid.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the entries themselves;
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
and
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for how unevenly the papers are spread.

## Examples

``` r
papers <- data.frame(
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
  AU = c("KIM J;LEE A", "KIM J", "LEE A", "CHO M", "KIM J", "PARK S")
)
source_thresholds(papers, min_papers = c(1, 2, 3))
#> Sources with at least n papers: 3 entries, 6 appearances
#>  min_papers entries percent_entries papers percent_total
#>           1       3          100.00      6        100.00
#>           2       2           66.67      5         83.33
#>           3       1           33.33      3         50.00
author_thresholds(papers, min_papers = c(1, 2, 3))
#> Authors with at least n papers: 4 entries, 7 appearances
#>  min_papers entries percent_entries papers percent_total
#>           1       4             100      7        100.00
#>           2       2              50      5         71.43
#>           3       1              25      3         42.86
```
