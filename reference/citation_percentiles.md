# Estimate citation percentiles and top-cited shares

A citation percentile is the position of a paper among the papers of its
reference set, by default the papers of the same year and document type.
`citation_percentiles()` estimates the percentile of each paper, its
share in the top 10% and top 1%, and its class of characteristic scores
and scales. The values are summarised for units such as journals.

## Usage

``` r
citation_percentiles(
  data,
  by = c("year", "type"),
  unit = c("journal", "year", "type"),
  span = NULL,
  id = NULL,
  min_papers = 1,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with citation counts
  (`TC`) and a year (`PY`); a document type (`DT`) and a journal (`SO`)
  for the default sets and units.

- by:

  Columns that define the reference sets: `"year"`, optionally with
  `"type"` and `"journal"`. Default `c("year", "type")`, or the year
  alone for data without types.

- unit:

  Units summarised: `"journal"` (default), `"year"` or `"type"`. The
  default is the year for data without journals.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- id:

  Column of unique paper identifiers. Default `NULL`: the column `id`,
  otherwise `SR`, otherwise the row number in `data`.

- min_papers:

  Minimum number of papers per unit in the table `units`; a positive
  integer. Default 1.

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

A `scientometrics_result` with three tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws
`pp_top_10` for the 25 units with most papers, with the reference value
of 10.

`get_results(x, "papers")`, one row per paper with a citation count and
a year:

- `paper`, `year`, `type`, `journal`: identifier, year, document type
  (if in `by`) and journal;

- `citations`, `set_size`: number of citations and of papers in the
  reference set;

- `percentile`: from 0 to 100;

- `top_10`, `top_1`: shares in the top 10% and 1%, from 0 to 1;

- `class`: factor with the four classes; `NA` in a set without classes.

`get_results(x, "sets")`, one row per reference set:

- the columns in `by`;

- `papers`, `mean_citations`: number of papers and mean citations;

- `b1`, `b2`, `b3`: characteristic scores;

- `percent_poorly`, `percent_fairly`, `percent_remarkably`,
  `percent_outstandingly`: percentages of papers in each class; `NA`
  without classes.

`get_results(x, "units")`, one row per unit, ordered by papers:

- `journal`, `year` or `type`: the unit;

- `papers`, `mean_percentile`: number of papers and mean percentile;

- `pp_top_10`, `pp_top_1`: percentages of papers in the top 10% and 1%;

- `percent_outstandingly`: percentage of `"outstandingly"` cited papers
  among the papers with a class; `NA` without such papers.

## Estimator

In a reference set of \\(n\\) papers, let \\(b\\) be the number of
papers with fewer citations than a given paper, and \\(e\\) the number
with equal citations, the paper included.

- **Percentile**: \$\$P = 100 \\, \frac{b + e/2}{n},\$\$ the mean of the
  Hazen percentiles (type 5 of
  [`stats::quantile()`](https://rdrr.io/r/stats/quantile.html)) over the
  tied ranks. Every set has a mean percentile of 50.

- **Top shares**: the papers with equal citations occupy the ranks
  \\(b + 1\\) to \\(b + e\\) in ascending order. The share of a paper in
  the top \\(x\\) percent is the proportion of this range within the
  highest \\(n x / 100\\) ranks, so that the shares of a set sum to \\(n
  x / 100\\).

- **Classes**: with \\(b_1\\) the mean citations of the set, \\(b_2\\)
  the mean of the papers with at least \\(b_1\\) citations and \\(b_3\\)
  the mean of the papers with at least \\(b_2\\), papers are cited
  `"poorly"` below \\(b_1\\), `"fairly"` from \\(b_1\\), `"remarkably"`
  from \\(b_2\\) and `"outstandingly"` from \\(b_3\\). A set with equal
  citations of all papers has no classes.

For a unit \\(U\\) with top 10% shares \\(\tau_i\\), the percentage of
papers in the top 10% is \$\$PP\_{top\\,10\\%} = \frac{100}{\|U\|}
\sum\_{i \in U} \tau_i.\$\$

## Interpretation

Higher percentiles indicate more citations relative to the reference
set. The reference values of a unit are 10 for `pp_top_10`, 1 for
`pp_top_1` and 50 for `mean_percentile`. A unit composed of whole
reference sets has these values by construction. This is the case for
`unit = "year"` and for every unit also in `by`.

`pp_top_10` corresponds in form to the PP(top 10%) of the Leiden
Ranking. The Leiden reference sets are fields, years and document types
of the Web of Science, without author self-citations. The sets here
contain papers of the corpus only.

Under the alternative rule that counts only papers with fewer citations,
uncited papers have a percentile of 0.

## Assumptions

- Papers without a citation count or year are excluded.

- Papers without a type or journal form a separate set in each year, if
  `by` includes that column.

- Percentiles in small sets are coarse, and the percentages of units
  with few papers are unstable; `min_papers` excludes small units.

- Journal names that differ only in capitals are one journal.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no citation counts
  or years in the data; no paper with both; a requested column absent
  from the data; a negative or infinite citation count; an infinite or
  fractional year; missing or repeated identifiers.

- Warning `scientometrics_units_are_sets`: `unit` is also in `by`.

- Message: numbers of papers and reference sets; number of papers
  without a citation count or year, or without a type or journal; number
  of units below `min_papers`; sets or units by year because a column is
  absent.

## See also

[`citation_normalised()`](https://pak.dynasite.org/scientometrics/reference/citation_normalised.md)
for citations over the mean of the year;
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for the tables.

## Examples

``` r
# 90 papers uncited, 10 cited 10 times,
# 5 cited 20 times, in three journals of 35 papers.
papers <- data.frame(
  id = sprintf("P%03d", seq_len(105)),
  year = 2020,
  journal = rep(c("J A", "J B", "J C"), each = 35),
  cited_by_count = c(rep(0, 90), rep(10, 10), rep(20, 5))
)
shares <- citation_percentiles(papers)
#> citation_percentiles: no document type in the data; the reference sets are the years
#> citation_percentiles: 105 papers in 1 reference sets (by year)
get_results(shares, "units")
#>  journal papers mean_percentile pp_top_10 pp_top_1 percent_outstandingly
#>      J A     35        42.85714         0        0               0.00000
#>      J B     35        42.85714         0        0               0.00000
#>      J C     35        64.28571        30        3              14.28571
get_results(shares, "sets")
#>  year papers mean_citations       b1       b2 b3 percent_poorly percent_fairly
#>  2020    105       1.904762 1.904762 13.33333 20       85.71429        9.52381
#>  percent_remarkably percent_outstandingly
#>                   0              4.761905
# Each paper cited 10 times holds 0.55 of a place in the top 10%.
each_paper <- get_results(shares, "papers")
subset(each_paper, citations > 0)
#>  paper year journal citations set_size percentile top_10 top_1         class
#>   P091 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P092 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P093 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P094 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P095 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P096 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P097 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P098 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P099 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P100 2020     J C        10      105   90.47619   0.55  0.00        fairly
#>   P101 2020     J C        20      105   97.61905   1.00  0.21 outstandingly
#>   P102 2020     J C        20      105   97.61905   1.00  0.21 outstandingly
#>   P103 2020     J C        20      105   97.61905   1.00  0.21 outstandingly
#>   P104 2020     J C        20      105   97.61905   1.00  0.21 outstandingly
#>   P105 2020     J C        20      105   97.61905   1.00  0.21 outstandingly
```
