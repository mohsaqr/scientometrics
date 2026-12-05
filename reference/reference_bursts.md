# Find the bursts of citation to cited works

`reference_bursts()` finds the years in which a cited work is cited much
more than its usual rate: its bursts, by the two-state model of
Kleinberg (2003). It answers which works drew sudden attention, when,
for how long and how strongly. CiteSpace (Chen, 2006) applies
Kleinberg's burst detection to bibliometric data; this is an
implementation of Kleinberg's model, not of CiteSpace.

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

  A bibliography with one row per paper (tidy columns `references` and
  `year`, or bibliometrix's `CR` and `PY`), or the table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  which is read once for every `reference_` verb.

- n:

  How many bursts to return, the strongest first: a whole number of 1 or
  more, or `Inf` or `"all"` for every one. Default 20.

- s:

  How many times the base rate the burst state is: one finite number
  above 1. Default 2.

- gamma:

  The cost of entering a burst, in units of \\(\ln n\\): one finite
  positive number. Default 1. A larger `gamma` makes entering a burst
  costlier, so that no more bursts are found.

- min_citations:

  The fewest citing papers a work needs to be searched for bursts: one
  whole number, 1 or more. Default 10.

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

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with one table, `get_results(x, "bursts")`,
one row per burst, by decreasing weight (ties by work and start):
`reference` (the most frequent text of the work), `cited_year` (the year
the references give most often), `start` and `end` (the first and last
citing year of the burst), `years` (its length), `citations` (its citing
papers in those years), `weight` (in natural-log units) and `work` (the
key of the work, see
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)).
`plot(x)` draws each burst as a bar over the years of the corpus.

Raises `scientometrics_bad_input` for a bad argument, when `data` has no
column of references or of years, when a year is infinite or not a whole
number, when no paper has a reference, when no reference names a cited
work, or when no work has `min_citations` citing papers.

## Details

For each work cited by at least `min_citations` papers, \\(r_t\\) is the
number of papers of year `t` citing it and \\(d_t\\) the number of
papers of year `t` with references, over every year from the first to
the last citing year of the corpus (\\(n\\) years). This is Kleinberg's
batched model with two states. In the base state a paper cites the work
at its overall rate \\(p_0 = \sum r_t / \sum d_t\\); in the burst state
at \\(p_1 = s p_0\\). As Kleinberg defines it, the burst state exists
only when \\(s p_0 \le 1\\): a work cited by so many papers that \\(s
p_0 \> 1\\) has no burst state and no burst (a message counts such
works). At \\(p_1 = 1\\), a year in which some paper does not cite the
work cannot be in the burst state. The cost of year `t` in state `i` is
\$\$\sigma_i(t) = -\ln\left\[\binom{d_t}{r_t} p_i^{r_t} (1 - p_i)^{d_t -
r_t}\right\],\$\$ entering the burst state costs \\(\gamma \ln n\\),
leaving it is free, and every work starts in the base state. The
sequence of states of least total cost is found exactly by dynamic
programming (the Viterbi algorithm). A burst is a run of years in the
burst state; its `weight` is \\(\sum (\sigma_0(t) - \sigma_1(t))\\) over
those years, which is never below \\(\gamma \ln n\\).

`s` and `gamma` are choices: 2 and 1 are Kleinberg's usual values. The
choices of this implementation are its own: the trials of a year are its
papers with references (named or not), every calendar year from the
first to the last citing year is a batch (a year without papers is an
empty one), and `s` and `gamma` are as given. CiteSpace's own choices,
defaults and output were not compared, and parity with it is not
claimed. The base rate is the work's rate over all the years, including
those before it was published, so a work that is cited only after some
year is in a burst for much of the time after it. A corpus in which no
work bursts gives a table with no rows, and a message.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Chen, C. (2006). CiteSpace II: Detecting and visualizing emerging trends
and transient patterns in scientific literature. *Journal of the
American Society for Information Science and Technology*, 57(3),
359-377. [doi:10.1002/asi.20317](https://doi.org/10.1002/asi.20317)

Kleinberg, J. (2003). Bursty and hierarchical structure in streams.
*Data Mining and Knowledge Discovery*, 7(4), 373-397.
[doi:10.1023/A:1024940629314](https://doi.org/10.1023/A%3A1024940629314)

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
