# Measure how concentrated the citations to cited works are, year by year

`reference_concentration()` measures, for each citing year, how
unequally the citations made that year are spread over the works they
cite: the Gini coefficient, the Herfindahl index and its effective
number of works, the share held by the most cited works, and how few
works hold half of the citations. It answers whether a field cites a
narrow canon or a broad literature, and whether that canon narrows over
time.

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

  A bibliography with one row per paper (tidy columns `references` and
  `year`, or bibliometrix's `CR` and `PY`), or the table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  which is read once for every `reference_` verb.

- share:

  The shares of the most cited works to report, as proportions above 0
  and up to 1. Default `c(0.001, 0.01, 0.1)`: the top 0.1%, 1% and 10%.
  They are sorted and each is one column; values whose percents are
  equal to 15 significant digits are one column.

- identity:

  How a cited work is known: `"work"` (default) or `"text"`; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).
  A table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  keeps the identity it was read with.

- sep:

  The separator between the references of a paper. Default `";"`.

- span:

  The citing years to keep, such as `c(1990, 2025)`; `NA` leaves an end
  open. Default `NULL`: every year.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id`. The references of the
  papers of `data` are counted from it, as from the table given alone.
  Default `NULL`: the references are in `data`, or `data` is the table.

- ...:

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top` for `share`. Any
  other argument is refused.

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

A `scientometrics_result` with one table,
`get_results(x, "concentration")`, one row per citing year with a named
work:

- `year`: the citing year;

- `works`: the distinct works cited that year (\\(n\\));

- `citations`: the citations made to them (\\(C\\));

- `gini`, `hhi`, `effective_entries`: as in *Details*;

- `top_<x>_percent_share`: one column per value of `share`, in
  increasing order, named by its percent to 15 significant digits
  whatever `options(digits)` is (`top_0.1_percent_share`,
  `top_1_percent_share`, ...);

- `entries_for_half`, `percent_entries_for_half`.

Raises `scientometrics_bad_input` for a bad argument (`share` must be
proportions above 0 and up to 1), when `data` has no column of
references or of years, when a year is infinite or not a whole number,
when no paper has a reference, or when no reference names a work.

## Details

A citation is a paper of the year citing a work (a work cited twice in
one paper counts once). For the \\(n\\) works cited in year \\(t\\),
with \\(c_i\\) citations each, \\(C = \sum_i c_i\\) and shares \\(s_i =
c_i / C\\):

- `gini` \\(= \sum_i \sum_j \|c_i - c_j\| / (2 n^2 \bar{c})\\) (Gini,
  1912), computed from the counts in increasing order as \\(\sum_i (2i -
  n - 1) c\_{(i)} / (n C)\\). 0 when every work has the same count; at
  most \\((n - 1)/n\\). No small-sample correction.

- `hhi` \\(= \sum_i s_i^2\\) (Herfindahl, 1950; Hirschman, 1964), from
  \\(1/n\\) (even) to 1 (one work): the chance that two citations drawn
  independently, with replacement, go to the same work.

- `effective_entries` \\(= 1 / \mathrm{hhi}\\): the number of equally
  cited works with the same HHI (Laakso and Taagepera, 1979).

- `top_<x>_percent_share`: percent of the citations held by the
  \\(\lceil x n / 100 \rceil\\) most cited works (at least one), one
  column for each value of `share` (Chu and Evans, 2021, report the top
  0.1% and 1%). A product \\(x n / 100\\) that is a whole number up to
  rounding is that number (the top 7% of 100 works is 7 works, though
  0.07 x 100 is 7.000000000000001 in floating point). Ties at the
  cut-off do not change the share.

- `entries_for_half`: the fewest works holding half of the citations;
  `percent_entries_for_half` as a percent of \\(n\\).

These are the measures of
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md),
year by year. Works never cited in the year are not seen, so the shares
are among cited works only (Chu and Evans measure all papers of a field,
cited or not); as most works are cited once a year, the Gini of cited
works is small. A work written two ways is two works and distorts the
distribution, in no one direction: splitting counts (2, 2) into (2,
1, 1) raises the Gini from 0 to 1/6 and lowers the HHI from 1/2 to 3/8.
Clean the references first
([`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)).

A year whose references name no work (each is a year alone) has no row.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Chu, J. S. G., & Evans, J. A. (2021). Slowed canonical progress in large
fields of science. *Proceedings of the National Academy of Sciences*,
118(41), e2021636118.
[doi:10.1073/pnas.2021636118](https://doi.org/10.1073/pnas.2021636118)

Gini, C. (1912). *Variabilita e mutabilita*. Tipografia di Paolo
Cuppini.

Herfindahl, O. C. (1950). *Concentration in the steel industry*
(Doctoral dissertation). Columbia University.

Hirschman, A. O. (1964). The paternity of an index. *American Economic
Review*, 54(5), 761.

Laakso, M., & Taagepera, R. (1979). "Effective" number of parties: A
measure with application to West Europe. *Comparative Political
Studies*, 12(1), 3-27.
[doi:10.1177/001041407901200101](https://doi.org/10.1177/001041407901200101)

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
