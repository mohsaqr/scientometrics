# Place each paper among the papers of its year and type by its citations

`citation_percentiles()` places each paper among the papers of its
reference set (by default the same year and the same document type) by
its citations. For each paper it gives the percentile rank, the share in
the top 10% and the top 1%, and the class of characteristic scores and
scales. It then sums these up for a unit, such as a journal: the share
of its papers in the top 10% (PP(top 10%)) and in the top class. It
answers whether the papers of a journal, a year or a type are cited more
or less than the papers they are published beside.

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- by:

  The columns that make a reference set: `"year"` and `"type"` (default;
  the year alone when the data has no `type`, with a message),
  optionally with `"journal"`. Must hold `"year"`; each name at most
  once.

- unit:

  The column whose values are summed up in the `units` table:
  `"journal"` (default; the year when the data has no journal, with a
  message), `"year"` or `"type"`. A unit that is also in `by` gives the
  expected values only (see Details) and warns.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- id:

  The column that identifies the papers, shown as `paper`. Default
  `NULL`: the column `id` when the data has one, else `SR` (a
  bibliometrix data frame), else the row number in `data` (as text; the
  number of the row before `span`, so it points back into `data`). The
  identifiers are read as text, and must be present and differ from
  paper to paper among the papers within `span` (papers without a count
  or a year included).

- min_papers:

  The fewest papers a unit needs to be in the `units` table, one whole
  number. Default 1 (every unit). A share of a few papers says little;
  the units left out are counted in a message. The Leiden Ranking
  2011/2012 itself kept universities with many publications (the 500
  largest), which is not a rule for venues of a topic corpus.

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

A `scientometrics_result` with three tables, each read with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `get_results(x, "papers")` (the main table): one row per paper with a
  count and a year, in the order of the data. `paper` (its identifier,
  see `id`), `year`, `type` (when `by` holds it), `journal` (`NA` when
  the data has none), `citations`, `set_size` (papers in its reference
  set), `percentile` (0 to 100, see Details), `top_10` and `top_1` (its
  share in the top 10% or 1% of its set, 0 to 1) and `class` (a factor
  of `"poorly"`, `"fairly"`, `"remarkably"`, `"outstandingly"`; `NA` in
  a set without classes).

- `get_results(x, "sets")`: one row per reference set, sorted by the
  `by` columns in the order of `by`. The `by` columns, `papers`,
  `mean_citations`, the characteristic scores `b1`, `b2`, `b3`, and the
  percent of its papers in each class (`percent_poorly`,
  `percent_fairly`, `percent_remarkably`, `percent_outstandingly`; `NA`
  when the set has no classes).

- `get_results(x, "units")`: one row per value of `unit` with at least
  `min_papers` papers, most papers first. The unit (a column named
  `journal`, `year` or `type`), `papers`, `mean_percentile`, `pp_top_10`
  and `pp_top_1` (percent of its papers in the top 10% or 1%, ties
  shared; expected 10 and 1) and `percent_outstandingly` (percent of its
  papers with a class that are `"outstandingly"`; `NA` when none has a
  class).

`plot(x)` draws `pp_top_10` of the 25 units with most papers against the
expected 10%.

Raises `scientometrics_bad_input` for a bad `by`, `unit`, `id` or
`min_papers`; when the data has no citation counts or years (or no
column asked for by `by` or a written-out `unit`); when no paper has
both; when a year is infinite or fractional; or when a count is negative
or infinite. Warns with `scientometrics_units_are_sets` when `unit` is
in `by`.

## Details

Within a reference set of `n` papers, a paper with `below` papers cited
less and `equal` papers cited as much (itself included):

- `percentile` = `100 (below + equal / 2) / n`. Sorted from least to
  most cited, the paper and its ties fill places `below + 1` to
  `below + equal`; its percentile is the mean of the Hazen percentiles
  `100 (i - 0.5) / n` of those places (Hazen, 1914; type 5 of Hyndman &
  Fan, 1996). Ties get one value, the mean percentile of every set is 50
  (exactly in real arithmetic, to rounding in floating point), and a
  higher value is a more cited paper. Leydesdorff et al. (2011) count
  only the papers cited less (`100 below / n`), so uncited papers sit at
  0 and a set's mean is below 50; Bornmann, Leydesdorff and Mutz (2013)
  compare the two rules.

- `top_10`, `top_1`: the share of the paper in the top 10% or 1%, ties
  shared fractionally (Waltman & Schreiber, 2013): the part of its
  places that lies in the last `n x / 100` places of the set. The shares
  of a set therefore sum to 10% of its papers (exactly in real
  arithmetic), however many ties there are. With 90 papers uncited, 10
  cited 10 times and 5 cited 20 times, each paper cited 10 times counts
  0.55 (their example).

- `class`: `"poorly"` below `b1`, `"fairly"` at or above `b1`,
  `"remarkably"` at or above `b2` and `"outstandingly"` at or above
  `b3`, where `b1` is the mean of the set, `b2` the mean of the papers
  at or above `b1` and `b3` the mean of those at or above `b2` (Glänzel
  & Schubert, 1988; Glänzel, Thijs & Debackere, 2014): each truncation
  keeps the papers at or above the last mean. The scores are not for
  comparing fields. A class can be empty in a set with spread: counts 0,
  2 and 4 give `b1 = 2`, `b2 = 3` and `b3 = 4`, so no paper is
  `"remarkably"`; counts 0 and 4 give `b2 = b3 = 4`, two thresholds that
  coincide. A set in which every paper has the same count (no paper
  cited, or a set of one paper) has no classes (`NA`): `b1 = b2 = b3`
  and every paper would be in the top class. Leaving such a set
  unclassed is the package's rule, not one of the sources.

A unit's `pp_top_10` is the mean of its papers' `top_10` in percent: a
corpus-relative analogue of the PP(top 10%) of the Leiden Ranking
(Waltman et al., 2012). It shares the indicator's structure (the mean of
fractional top 10% shares) but not its data: the Leiden reference sets
are a field, a year and a document type over the whole Web of Science,
with author self-citations left out, letters weighted one quarter, and
full or fractional counting of institutions; here the sets are those of
`by` within the corpus, the counts are those of the data, and each paper
counts whole for its unit. A union of whole reference sets has 10 (and
1, and a mean percentile of 50) in real arithmetic; for any other unit
these are a benchmark, not an expectation. A unit that is also in `by`
is such a union, so its values are fixed by construction, and a classed
warning says so. Since every set has one year, `unit = "year"` always
gives these values; only `percent_outstandingly` differs.

The citations are those of the data (`cited_by_count`, counted to the
date of the export), so papers of one year have had the same time to be
cited; a set of one export is its own reference: a paper is placed among
the papers of the corpus, not of all science. Conference papers and
journal articles are cited at different rates, hence the default sets of
year and type. A year must be a whole number (an infinite or fractional
year is refused). A paper without a count or a year is left out and
counted in a message; counts are checked (zero or more, finite) on the
papers with a year. Papers without a type (or a journal, when `by` holds
it) form a set of their own in each year, and are counted; an empty or
blank type or journal counts as missing, and a missing value never
merges with a written one (a type written `"NA"` is a type). Journals
whose names differ only by capitals are one journal, shown in their most
used spelling, as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
counts them.

Which sets and units: the default `by` falls back to the year alone when
the data has no type, with a message; a `by` that names `"type"`
otherwise needs the column. Likewise the default `unit` falls back to
the year when the data has no journal, while `unit = "journal"` written
out needs the column. A journal column with no value gives a `units`
table without rows. `type` is a column of the `papers` table only when
`by` holds it.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Bornmann, L., Leydesdorff, L., & Mutz, R. (2013). The use of percentiles
and percentile rank classes in the analysis of bibliometric data:
Opportunities and limits. *Journal of Informetrics*, 7(1), 158-165.
[doi:10.1016/j.joi.2012.10.001](https://doi.org/10.1016/j.joi.2012.10.001)

Glänzel, W., & Schubert, A. (1988). Characteristic scores and scales in
assessing citation impact. *Journal of Information Science*, 14(2),
123-127.
[doi:10.1177/016555158801400208](https://doi.org/10.1177/016555158801400208)

Glänzel, W., Thijs, B., & Debackere, K. (2014). The application of
citation-based performance classes to the disciplinary and
multidisciplinary assessment in national comparison and institutional
research assessment. *Scientometrics*, 101(2), 939-952.
[doi:10.1007/s11192-014-1247-1](https://doi.org/10.1007/s11192-014-1247-1)

Hazen, A. (1914). Storage to be provided in impounding municipal water
supply. *Transactions of the American Society of Civil Engineers*, 77,
1539-1640.
[doi:10.1061/TACEAT.0002563](https://doi.org/10.1061/TACEAT.0002563)

Hyndman, R. J., & Fan, Y. (1996). Sample quantiles in statistical
packages. *The American Statistician*, 50(4), 361-365.
[doi:10.1080/00031305.1996.10473566](https://doi.org/10.1080/00031305.1996.10473566)

Leydesdorff, L., Bornmann, L., Mutz, R., & Opthof, T. (2011). Turning
the tables on citation analysis one more time: Principles for comparing
sets of documents. *Journal of the American Society for Information
Science and Technology*, 62(7), 1370-1381.
[doi:10.1002/asi.21534](https://doi.org/10.1002/asi.21534)

Waltman, L., Calero-Medina, C., Kosten, J., Noyons, E. C. M., Tijssen,
R. J. W., van Eck, N. J., van Leeuwen, T. N., van Raan, A. F. J.,
Visser, M. S., & Wouters, P. (2012). The Leiden Ranking 2011/2012: Data
collection, indicators, and interpretation. *Journal of the American
Society for Information Science and Technology*, 63(12), 2419-2432.
[doi:10.1002/asi.22708](https://doi.org/10.1002/asi.22708)

Waltman, L., & Schreiber, M. (2013). On the calculation of
percentile-based bibliometric indicators. *Journal of the American
Society for Information Science and Technology*, 64(2), 372-379.
[doi:10.1002/asi.22775](https://doi.org/10.1002/asi.22775)

## See also

[`citation_normalised()`](https://pak.dynasite.org/scientometrics/reference/citation_normalised.md)
for citations over the mean of the year;
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for the tables.

## Examples

``` r
# Waltman and Schreiber's example: 90 papers uncited, 10 cited 10 times,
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
