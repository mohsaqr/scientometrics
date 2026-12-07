# Detect citation bursts of cited works

A citation burst is a period in which a work is cited at a higher rate
than usual. `reference_bursts()` detects bursts with the two-state
batched Kleinberg model, applied to the papers of each citing year.

CiteSpace also applies Kleinberg burst detection to bibliometric data.
The results of the two implementations have not been compared.

## Usage

``` r
reference_bursts(
  data,
  n = 20,
  s = 2,
  gamma = 1,
  min_citations = 10,
  identity = c("work", "text"),
  sep = ";",
  span = NULL,
  cited = NULL,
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

- n:

  Number of bursts, the strongest first; a positive integer, or `Inf` or
  `"all"` for all bursts. Default 20.

- s:

  Ratio of the burst rate to the base rate; a number above 1. Default 2.

- gamma:

  Cost \\(\gamma\\) of entry into the burst state, in units of \\(\ln
  T\\); a positive number. Default 1. Larger values give fewer or
  equally many bursts.

- min_citations:

  Minimum number of citing papers of a work; a positive integer. Default
  10.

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

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws each
burst as a bar over the years of the corpus.

`get_results(x, "bursts")`, one row per burst, in descending order of
weight:

- `reference`: most frequent text of the reference;

- `cited_year`: most frequent publication year in the references;

- `start`, `end`: first and last citing year of the burst;

- `years`: number of years;

- `citations`: number of citing papers during the burst;

- `weight`: weight of the burst;

- `work`: identity of the work; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

The table has no rows when no work has a burst.

## Estimator

For a work cited by \\(r_t\\) of the \\(d_t\\) papers with references in
year \\(t\\), the base rate is \\(p_0 = \sum_t r_t / \sum_t d_t\\) and
the burst rate \\(p_1 = s \\, p_0\\). The cost of year \\(t\\) in state
\\(i\\) (0 base, 1 burst) is \$\$\sigma_i(t) =
-\ln\left\[\binom{d_t}{r_t} p_i^{r_t} (1 - p_i)^{d_t - r_t}\right\].\$\$
Entry into the burst state costs \\(\gamma \ln T\\) for \\(T\\) years,
and the return to the base state has no cost. Every work starts in the
base state. The sequence of states with the lowest total cost is
determined by dynamic programming. A burst is a run of consecutive years
in the burst state, with the weight \$\$\sum_t \left(\sigma_0(t) -
\sigma_1(t)\right)\$\$ over the years of the burst.

## Interpretation

The weight is the reduction in cost, in natural logarithms, of the burst
state relative to the base state, and is at least \\(\gamma \ln T\\).
Larger weights indicate stronger bursts. The weight is not a test of
significance.

## Assumptions

- The base rate is the rate over all years from the first to the last
  citing year, including the years before publication. The base rate of
  a work published during the period is therefore low, and the work can
  be in a burst for much of the time after publication.

- The burst state requires \\(s \\, p_0 \le 1\\). More frequently cited
  works have no burst, and a message reports the number of these works.
  For \\(p_1 = 1\\), a burst contains only years in which all papers
  cite the work.

- All papers with references are included in \\(d_t\\). Calendar years
  without papers are included in \\(T\\).

- The values 2 and 1 for `s` and `gamma` are the usual values of
  Kleinberg (2003). The bursts depend on both.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; an infinite or fractional year; no paper with a
  year and references; no reference that identifies a work; no work with
  `min_citations` citing papers.

- Warning `scientometrics_no_figure`: `plot = TRUE` for a result without
  bursts.

- Message: numbers of bursts, of works analysed and of works without a
  burst state.

## See also

[`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md)
for the yearly citations of the most cited works,
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

## Examples

``` r
# Ten papers a year; one of them cites Lee (2001), except in 2010 and 2011,
# when eight do. Every paper cites Own (2000), which has no burst state.
lee <- rep(c(1, 1, 1, 1, 8, 8, 1, 1, 1), each = 10) >= rep(1:10, times = 9)
cites <- ifelse(
  lee,
  "Own A., T0, J, 1, pp. 1-2, (2000); Lee A., T1, J, 1, pp. 1-9, (2001)",
  "Own A., T0, J, 1, pp. 1-2, (2000)"
)
papers <- data.frame(references = cites, year = rep(2006:2014, each = 10))
bursts <- reference_bursts(papers, min_citations = 5)
#> reference_bursts: 113 references in 90 papers; 2 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
#> reference_bursts: 1 bursts in 1 of 2 works cited 5 times or more (s = 2, gamma = 1); 1 works are cited so often that s times their rate is above 1: they have no burst state
get_results(bursts, "bursts")
#>                          reference cited_year start  end years citations
#>  Lee A., T1, J, 1, pp. 1-9, (2001)       2001  2010 2011     2        16
#>    weight        work
#>  9.408343 LEE|2001|P1
```
