# Measure the concentration of citations over cited works

Concentration is the inequality of the distribution of citations over
the cited works. `reference_concentration()` estimates, for each citing
year, the Gini coefficient, the Herfindahl-Hirschman index, the
effective number of works and the share of the most cited works.

## Usage

``` r
reference_concentration(
  data,
  share = c(0.001, 0.01, 0.1),
  identity = c("work", "text"),
  sep = ";",
  span = NULL,
  cited = NULL,
  ...,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the cited references and the
  publication year (`references` and `year`, or `CR` and `PY`), or the
  table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  or
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md).

- share:

  Proportions of most cited works for `top_<x>_percent_share`, above 0
  and up to 1. Default `c(0.001, 0.01, 0.1)`, the top 0.1%, 1% and 10%.

- identity:

  Identification of cited works: `"work"` (default), by first author,
  year and first page, or `"text"`, by the whole reference; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).
  A table of references retains the identification used to create the
  table, and a different value is an error.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers with a year.

- cited:

  Cited references stored apart from the papers: a table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  created with `id` and matched to the column `id` of `data`, which then
  contains no references. Default `NULL`.

- ...:

  The earlier name `top` of the argument `share`, accepted with a
  warning.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20; tables of up to 50 rows are printed in full. The
  estimates and the returned tables do not depend on `n`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
shares of the most cited works by year.

`get_results(x, "concentration")`, one row per citing year with an
identified work:

- `year`: citing year;

- `works`: number of works cited, \\(n\\);

- `citations`: number of citations, \\(C\\);

- `gini`, `hhi`, `effective_entries`: Gini coefficient, HHI and
  effective number of works;

- `top_<x>_percent_share`: percentage of citations of the most cited
  \\(x\\) percent of the works, one column per value of `share` in
  ascending order, such as `top_0.1_percent_share`;

- `entries_for_half`, `percent_entries_for_half`: number of works with
  half of the citations, and percentage of \\(n\\).

## Estimator

For the \\(n\\) works cited in a year, with \\(c_i\\) citing papers in
ascending order and \\(C = \sum_i c_i\\) citations in total, \$\$G =
\frac{\sum\_{i=1}^{n} (2i - n - 1) \\, c_i}{n C}, \qquad \mathrm{HHI} =
\sum_i \left(\frac{c_i}{C}\right)^2.\$\$

- `effective_entries` is \\(1 / \mathrm{HHI}\\), the number of equally
  cited works with the same HHI.

- `top_<x>_percent_share` is the percentage of citations received by the
  \\(\lceil x n / 100 \rceil\\) most cited works.

- `entries_for_half` is the smallest number of works with at least half
  of the citations.

## Interpretation

\\(G\\) is 0 for equally cited works and at most \\((n - 1) / n\\),
without correction for small samples. The HHI ranges from \\(1 / n\\)
for equally cited works to 1 for a single work, and is the probability
that two citations sampled with replacement refer to the same work. Most
works are cited once in a year, and the Gini coefficient is therefore
small.

## Assumptions

- Only works cited in the year are included.

- A work in two spellings counts as two works. The effect has no fixed
  direction: the division of the counts (2, 2) into (2, 1, 1) raises the
  Gini coefficient from 0 to 1/6 and lowers the HHI from 1/2 to 3/8.
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  unifies the spellings.

- A work repeated in one paper counts once. References that identify no
  work are excluded.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; an infinite or fractional year; no paper with a
  year and references; no reference that identifies a work.

- Warning `scientometrics_renamed`: an argument under its earlier name.

## See also

[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
for the same measures of any count,
[`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md),
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

## Examples

``` r
papers <- data.frame(
  references = c(
    "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
    "Lee A., T1, J, 1, pp. 1-9, (2001)",
    "Lee A., T1, J, 1, pp. 1-9, (2001)"
  ),
  year = c(2010, 2010, 2011)
)
# 2010: Lee cited twice, Kim once: Gini 1/6, HHI 5/9, top work 2/3 of the
# citations.
concentrated <- reference_concentration(papers, share = 0.5)
#> reference_concentration: 4 references in 3 papers; 2 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
get_results(concentrated, "concentration")
#>  year works citations      gini       hhi effective_entries
#>  2010     2         3 0.1666667 0.5555556               1.8
#>  2011     1         1 0.0000000 1.0000000               1.0
#>  top_50_percent_share entries_for_half percent_entries_for_half
#>              66.66667                1                       50
#>             100.00000                1                      100
```
