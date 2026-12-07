# Measure the turnover of cited works

Turnover is the change in the set of cited works from one citing year to
the next. `reference_turnover()` classifies the works cited in each year
as newcomers, transients, terminators or continuants, and estimates
retention, the overlap of adjacent years and the stability of the
ranking of the most cited works.

The classes are adapted from the demography of authors.

## Usage

``` r
reference_turnover(
  data,
  window = NULL,
  n = 50,
  identity = c("work", "text"),
  sep = ";",
  span = NULL,
  cited = NULL,
  ...,
  drop = NULL,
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

- window:

  Number of years before and after \\(t\\) in which citations count as
  earlier and later; a positive integer. Default `NULL` (or `Inf`), all
  years.

- n:

  Number of most cited works in the rank correlation; an integer of at
  least 3, or `Inf` or `"all"` for all works. Default 50. The table has
  one row per year for every `n`.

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

  The earlier name `top` of the argument `n`, accepted with a warning.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
percentages of the four classes by year.

`get_results(x, "turnover")`, one row per citing year with an identified
work:

- `year`: citing year;

- `works`: number of works cited;

- `newcomers`, `transients`, `terminators`, `continuants`: number of
  works in each class, with the sum `works`;

- `percent_newcomers`, `percent_transients`, `percent_terminators`,
  `percent_continuants`: percentages of `works`;

- `retention`: percentage of the works of the previous year cited again;

- `jaccard`: Jaccard index with the previous year;

- `top_rank_correlation`: Spearman correlation with the next year.

Classes are `NA` near the ends of the data. `retention` and `jaccard`
are `NA` without identified works in the previous calendar year.
`top_rank_correlation` is `NA` without identified works in the next
calendar year, for fewer than three works, and for constant numbers of
citations.

## Classification

A work cited in year \\(t\\) belongs to one class:

- **Newcomer**: first citation in \\(t\\), with later citations.

- **Transient**: citations in \\(t\\) only.

- **Terminator**: earlier citations, and the last citation in \\(t\\).

- **Continuant**: earlier and later citations.

Earlier and later citations are those of the corpus, within `window`
years of \\(t\\) when `window` is given. The classes are mutually
exclusive.

## Estimator

For the set \\(R_t\\) of works cited in year \\(t\\),
\$\$\mathrm{retention}\_t = 100 \\, \frac{\|R\_{t-1} \cap
R_t\|}{\|R\_{t-1}\|},\$\$ \$\$J_t = \frac{\|R\_{t-1} \cap
R_t\|}{\|R\_{t-1} \cup R_t\|}.\$\$ Retention is the percentage of the
works of the previous year cited again, and \\(J_t\\) (`jaccard`) the
Jaccard index of the two years. All cited works are included.

The rank correlation (`top_rank_correlation`) is the Spearman
correlation between the numbers of citations in \\(t\\) and in \\(t +
1\\) of the `n` works most cited in \\(t\\). Works without a citation in
\\(t + 1\\) have the value 0, and ties receive the mean rank. Works tied
at rank `n` are included in the order of `work`, and a message names the
years affected, because the correlation can depend on the choice.

## Interpretation

Retention ranges from 0 to 100 and the Jaccard index from 0 to 1, with 0
for no common work and the maximum for complete retention or identical
sets. The rank correlation ranges from -1 to 1, with 1 for an unchanged
ranking.

## Assumptions

- The measures depend on the size of the citing literature. Larger years
  cite and retain more works.

- Citations before and after the corpus are unobserved. The classes are
  `NA` in the first and the last year, or in the first and last `window`
  years. Works first cited in recent years have had little time for a
  second citation.

- Only adjacent calendar years are compared.

- A work in two spellings counts as two works and inflates the number of
  transients.
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  unifies the spellings.

- References that identify no work are excluded.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; an infinite or fractional year; no paper with a
  year and references; no reference that identifies a work.

- Warning `scientometrics_renamed`: an argument under its earlier name.

- Message: years with undefined measures, and years with ties at rank
  `n`.

## See also

[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
[`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md)
for how long works go on being cited,
[`reference_concentration()`](https://pak.dynasite.org/scientometrics/reference/reference_concentration.md),
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
for the same classes of authors.

## Examples

``` r
papers <- data.frame(
  references = c(
    "Lee A., T1, J, 1, pp. 1-9, (2001)",
    "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
    "Kim J., T2, J, 2, pp. 3-4, (2005)",
    "Park S., T3, J, 3, pp. 5-6, (2008)"
  ),
  year = 2010:2013
)
# 2011: Kim is a newcomer (cited again in 2012), Lee a terminator (cited in
# 2010, not after 2011). 2012 cites one of the two works of 2011 again.
turnover <- reference_turnover(papers)
#> reference_turnover: 5 references in 4 papers; 3 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
#> reference_turnover: 2010, 2013: too close to the ends of the data to tell the classes apart; they are NA
get_results(turnover, "turnover")
#>  year works newcomers transients terminators continuants percent_newcomers
#>  2010     1        NA         NA          NA          NA                NA
#>  2011     2         1          0           1           0                50
#>  2012     1         0          0           1           0                 0
#>  2013     1        NA         NA          NA          NA                NA
#>  percent_transients percent_terminators percent_continuants retention jaccard
#>                  NA                  NA                  NA        NA      NA
#>                   0                  50                   0       100     0.5
#>                   0                 100                   0        50     0.5
#>                  NA                  NA                  NA         0     0.0
#>  top_rank_correlation
#>                    NA
#>                    NA
#>                    NA
#>                    NA
```
