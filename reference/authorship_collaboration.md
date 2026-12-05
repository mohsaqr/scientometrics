# Measure co-authorship in the whole corpus and in each year

`authorship_collaboration()` computes the standard indicators of
co-authorship, for the whole corpus and for each publication year. It
answers how much of the field's work is written in teams, how large the
teams are, and whether either changes over the years.

With \\(N\\) papers that have at least one author, \\(N_s\\) of them
single-authored and \\(N_m = N - N_s\\) multi-authored, \\(a_i\\) the
authors of paper \\(i\\) and \\(A\\) the distinct authors of the period:

- `authors_per_paper`: the mean of \\(a_i\\) (bibliometrix's "Co-Authors
  per Doc").

- `degree_of_collaboration`: \\(N_m / N\\), the share of multi-authored
  papers (Subramanyam, 1983).

- `collaboration_index`: \\((A - A_s) / N_m\\), with \\(A_s\\) the
  distinct authors of the single-authored papers, as bibliometrix's
  [`summary()`](https://rdrr.io/r/base/summary.html) computes it. An
  author who wrote both kinds of paper is not counted in \\(A - A_s\\).
  `NA` without multi-authored papers.

- `collaboration_coefficient`: \\(1 - \sum_i (1 / a_i) / N\\), 0 when
  every paper has one author and nearer 1 the more authors share each
  paper (Ajiferuke, Burell & Tague, 1988).

- `modified_coefficient`: the same times \\(A / (A - 1)\\), so that it
  is 1 when every author is on every paper (Savanur & Srikanth, 2010).
  `NA` with a single author.

Authors are split from `AU` as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
splits them. A paper without authors is left out, and a message says how
many.

## Usage

``` r
authorship_collaboration(
  data,
  year = "PY",
  sep = ";",
  span = NULL,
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

- year:

  The publication-year column, by name. Default `"PY"`. With `NULL`, or
  when `data` has no such column, the table has only the row for the
  whole corpus.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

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

A `scientometrics_result`. `get_results(x, "collaboration")` has one row
for the whole corpus (`period` `"all"`) and then one per year with
papers, in order: `period`, `papers` (with at least one author),
`single_authored`, `multi_authored`, `authors` (distinct),
`authors_per_paper`, `degree_of_collaboration`, `collaboration_index`,
`collaboration_coefficient` and `modified_coefficient`.

Raises `scientometrics_bad_input` when `data` is not a data frame, `AU`
is missing or `sep` is not one string.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Subramanyam, K. (1983). Bibliometric studies of research collaboration:
A review. *Journal of Information Science*, 6(1), 33-38.
[doi:10.1177/016555158300600105](https://doi.org/10.1177/016555158300600105)

Ajiferuke, I., Burell, Q., & Tague, J. (1988). Collaborative
coefficient: A single measure of the degree of collaboration in
research. *Scientometrics*, 14(5-6), 421-433.
[doi:10.1007/BF02017100](https://doi.org/10.1007/BF02017100)

Savanur, K., & Srikanth, R. (2010). Modified collaborative coefficient:
A new measure for quantifying the degree of research collaboration.
*Scientometrics*, 84(2), 365-371.
[doi:10.1007/s11192-009-0100-4](https://doi.org/10.1007/s11192-009-0100-4)

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the corpus in figures,
[`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md)
for the authors who lead the multi-authored papers.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
  PY = c(2020, 2020, 2021, 2021)
)
# Two of the four papers have more than one author: a degree of 0.5.
authorship_collaboration(papers)
#> Collaboration: 50.0% of 4 papers multi-authored, 1.75 authors per paper
#>  period papers single_authored multi_authored authors authors_per_paper
#>     all      4               2              2       4              1.75
#>    2020      2               1              1       2              1.50
#>    2021      2               1              1       4              2.00
#>  degree_of_collaboration collaboration_index collaboration_coefficient
#>                      0.5                   1                    0.2917
#>                      0.5                   1                    0.2500
#>                      0.5                   3                    0.3333
#>  modified_coefficient
#>                0.3889
#>                0.5000
#>                0.4444
```
