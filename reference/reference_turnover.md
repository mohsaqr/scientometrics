# Follow how the set of cited works changes from one year to the next

`reference_turnover()` follows how the set of works a corpus cites
changes from one citing year to the next: which works are cited for the
first time, in one year only, for the last time, or before and after;
how much of a year's cited works the next year cites again; and how
stable the ranking of the most cited works is. It answers whether a
field keeps building on the same works or keeps replacing them.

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

  A bibliography with one row per paper (tidy columns `references` and
  `year`, or bibliometrix's `CR` and `PY`), or the table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  which is read once for every `reference_` verb.

- window:

  How many years before and after count as "before" and "later": one
  whole number, 1 or more. Default `NULL` (or `Inf`): all of them.

- n:

  How many of the most cited works of a year enter
  `top_rank_correlation`: a whole number of 3 or more (with two works
  rho is 1, -1 or undefined), or `Inf` or `"all"` for every work.
  Default 50. It is part of the definition of the indicator, not a
  number of rows returned: the table has one row per year.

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
  warning of class `scientometrics_renamed`: `top` for `n`. Any other
  argument is refused.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with one table, `get_results(x, "turnover")`,
one row per citing year with a named work:

- `year`: the citing year;

- `works`: the distinct works cited that year;

- `newcomers`, `transients`, `terminators`, `continuants`: how many of
  those works fall in each class (`NA` where the classes cannot be told
  apart; the four sum to `works` otherwise);

- `percent_newcomers`, `percent_transients`, `percent_terminators`,
  `percent_continuants`: the same as percents of `works`;

- `retention`: percent of the previous year's works cited again;

- `jaccard`: the overlap with the previous year, 0 to 1;

- `top_rank_correlation`: Spearman's rho with the next year, -1 to 1.

Raises `scientometrics_bad_input` for a bad argument (`n` below 3 or
infinite, `window` below 1), when `data` has no column of references or
of years, when a year is infinite or not a whole number, when no paper
has a reference, or when no reference names a work.

## Details

Each cited work falls, in each citing year in which it is cited, in one
of four classes, as authors do in
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md):

- `newcomers`: cited that year for the first time, and again later;

- `transients`: cited that year and in no other;

- `terminators`: cited before, and that year for the last time;

- `continuants`: cited before and again later.

"First", "last", "before" and "later" are within the years the data
covers (and within `window`). The four classes are this package's own,
inspired by the author demography of Price and Gursey (1975) and not a
copy of it. Price and Gursey tell strong from weak continuants and count
as continuants authors who did not publish in a year; in their refined
model transients are counted apart, recruits are those who join the
continuing population and terminators those who leave it, while their
broader flows of births and deaths overlap through the transients (a
transient is born and dies in one year). The four classes here are
exclusive and rest only on the years in which a work is seen cited. And
they are transferred from authors to cited works, which no published
work does.

The years covered run from the first to the last citing year with a
reference (named or not): the classes are counted on what was seen in
them, and a year inside them with no named work is read as a year in
which no work was cited, not as a year unseen. The first and the last
year cannot tell the classes apart (nothing is seen before or after
them), so their counts are `NA`. With `window` \\(w\\), "before" and
"later" reach \\(w\\) years only, and the first and last \\(w\\) years
of the data are `NA` (whatever years hold named works).

With \\(R_t\\) the set of works cited in year \\(t\\):

- `retention` \\(= 100 \cdot \|R\_{t-1} \cap R_t\| / \|R\_{t-1}\|\\):
  the share of the previous year's works cited again (successive
  knowledge inheritance, Zhou, Dong and Xia, 2023, whose denominator is
  the prior year).

- `jaccard` \\(= \|R\_{t-1} \cap R_t\| / \|R\_{t-1} \cup R_t\|\\): the
  overlap of the two years (the stability of Small, 1977, here over all
  cited works, not a cluster).

- `top_rank_correlation`: the Spearman correlation between the citation
  counts in year \\(t\\) and in year \\(t+1\\) of the `n` works most
  cited in \\(t\\) (a work not cited in \\(t+1\\) counts 0), ranked
  among those `n` works only, ties sharing the average rank. Chu and
  Evans (2021) compare the top 50 of a year with the next year by
  Spearman's rho; how they treat ties at the cut-off and works not cited
  in the next year is not stated, so these are choices of this package:
  works tied at the cut-off enter in the order of their keys (another
  choice among them can change rho, or whether it is defined at all; a
  message names every year with a next year whose cut-off splits a tie),
  and a work not cited in the next year counts 0. `NA` with fewer than
  three works, or when either count is constant.

The three year-to-year measures compare adjacent calendar years only,
never a year further away. `retention` and `jaccard` of a year whose
previous calendar year names no work are `NA`; `top_rank_correlation` of
a year whose next calendar year names no work is `NA`. A message names
the years of each kind.

All of these depend on the size of the citing literature: a larger year
cites more works and retains more of them (Zhou and colleagues show it).
A work written two ways counts as two works, which inflates the
transients: clean the references first
([`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)).

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Chu, J. S. G., & Evans, J. A. (2021). Slowed canonical progress in large
fields of science. *Proceedings of the National Academy of Sciences*,
118(41), e2021636118.
[doi:10.1073/pnas.2021636118](https://doi.org/10.1073/pnas.2021636118)

Price, D. de S., & Gursey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciencia da
Informacao*, 4(1), 27-40.

Small, H. (1977). A co-citation model of a scientific specialty: A
longitudinal study of collagen research. *Social Studies of Science*,
7(2), 139-166.
[doi:10.1177/030631277700700202](https://doi.org/10.1177/030631277700700202)

Zhou, H., Dong, K., & Xia, Y. (2023). Knowledge inheritance in
disciplines: Quantifying the successive and distant reuse of references.
*Journal of the Association for Information Science and Technology*,
74(13), 1515-1531.
[doi:10.1002/asi.24833](https://doi.org/10.1002/asi.24833)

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
