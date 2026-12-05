# Follow the yearly citations of the most cited works and type their paths

`reference_trajectories()` follows the works the corpus cites most, year
by year: how often each is cited, when it peaks, whether it was
recognised late (the beauty coefficient of sleeping beauties) and the
type of its trajectory. It answers which works rose early, which slept
before they were taken up, and which keep being cited.

## Usage

``` r
reference_trajectories(
  data,
  n = 20,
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

  How many works to return, the most cited first: a whole number of 1 or
  more, or `Inf` or `"all"` for every one. Default 20.

- min_citations:

  The fewest citing papers a work needs to be typed: one whole number, 1
  or more. Default 10. Works below it are still listed when they are
  among the `n` most cited, with `sequence` and `type` `NA`.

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

A `scientometrics_result` with two tables. `plot(x)` draws the citations
of each work by year, one panel each.

`get_results(x, "trajectories")`, one row per work, most cited first
(ties by key): `reference` (the most frequent text of the work),
`cited_year` (its year), `citations` (citing papers, from its year on),
`first_cited`, `last_cited`, `peak_year`, `peak_citations`,
`years_to_peak`, `beauty` (B), `awakening_year`, `sequence` (the codes,
one per coded year, `NA` when not typed), `type` (`NA` when not typed)
and `work` (the key of the work, see
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)).

`get_results(x, "counts")`, one row per work and citing year in which it
is cited: `work`, `citing_year`, `citations`.

Raises `scientometrics_bad_input` for a bad argument, when `data` has no
column of references or of years, when a year is infinite or not a whole
number, when no paper has a reference, or when no reference names a work
with a year at or before its citing paper's.

## Details

A work's citations in a year, \\(c_t\\), are the papers of the corpus
citing it that year, `t` years after the work's year (`t = 0` is the
year it was published). A citation by a paper published before the work
(an "in press" reference or an error) is left out, with a message.

- `peak_year`, `peak_citations` and `years_to_peak`: the year of most
  citations (the first such year on a tie), how many, and `t` then.

- `beauty` is the beauty coefficient of Ke, Ferrara, Radicchi and
  Flammini (2015), \$\$B = \sum\_{t=0}^{t_m} \frac{(c\_{t_m} - c_0) t /
  t_m + c_0 - c_t}{\max(1, c_t)},\$\$ where \\(t_m\\) is the year of the
  peak: the distance of the citations below the straight line from the
  work's year to its peak, each year weighted by \\(1 / \max(1, c_t)\\).
  B is 0 for a work that peaks in its first year or grows along the
  line, negative for one that rises early and levels off, and larger the
  longer a work slept. `awakening_year` is the year farthest from the
  line by perpendicular distance, above or below it (Ke and colleagues'
  awakening time \\(t_a\\), as a year; the first such year on a tie, and
  the work's own year when it peaks then). B needs the citations from
  the work's year: for a work published before the first year of the
  corpus they are not seen, and `beauty` and `awakening_year` are `NA`.
  A peak in the last years may be cut off by the end of the data.

- `sequence` and `type` follow the sequence analysis of CRExplorer
  (Thor, Bornmann, Marx and Mutz, 2018). The works of one cited year and
  the citing years form a contingency table; the expected count of a
  work in a year is its row total times the year's column total over the
  table's total, and \\(z = (o - e) / \sqrt{e}\\) is coded `+` when
  above 1, `-` when below -1, `0` otherwise, over the citing years of
  the corpus from the work's year on. A year in which no work of that
  cited year is cited has no code. The types (Thor and colleagues, Table
  5): a *sleeping beauty* is `-` in two of the first three coded years
  and `+` at least once after; a *constant performer* is cited in more
  than 80% of the coded years and is not `-` in more than 80% of them
  (and has more than two); a *hot paper* is `+` in two of the first
  three; a *life cycle* is not `+` in two of the first four, `+` in at
  least two of the later years and not `+` in the last three (and has
  more than six). A work can have several types, or `"none"`. Only works
  with `min_citations` citing papers or more are typed; the table of
  their cited year counts every work of that year. A work alone in its
  cited year has nothing to be compared with and is not typed.

  The sequence is that of the coded years only, one after the other: a
  year in which no work of the cited year is cited is dropped, not kept
  as a gap, so "the first three years" are the first three coded years
  and the 80% of a constant performer is of the coded years. For a work
  published before the first year of the corpus the sequence starts with
  the corpus, not with the work's year, so its "first years" are not the
  first years of its life. A hot paper needs two `+` among its first
  three codes, so two codes can make one. The least lengths (more than
  two codes for a constant performer, more than six for a life cycle)
  are those of bibliometrix, not of Thor and colleagues. These are
  choices of this package: read the type of an old or rarely coded work
  with care.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Ke, Q., Ferrara, E., Radicchi, F., & Flammini, A. (2015). Defining and
identifying Sleeping Beauties in science. *Proceedings of the National
Academy of Sciences*, 112(24), 7426-7431.
[doi:10.1073/pnas.1424329112](https://doi.org/10.1073/pnas.1424329112)

Thor, A., Bornmann, L., Marx, W., & Mutz, R. (2018). Identifying single
influential publications in a research field: New analysis opportunities
of the CRExplorer. *Scientometrics*, 116(1), 591-608.
[doi:10.1007/s11192-018-2733-7](https://doi.org/10.1007/s11192-018-2733-7)

## See also

[`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md)
for the years of sudden attention,
[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md),
[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md),
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

## Examples

``` r
cites <- c(rep("Lee A., T1, J, 1, pp. 1-9, (2002)", 6),
           rep("Kim J., T2, J, 2, pp. 3-4, (2002)", 6))
papers <- data.frame(references = cites,
                     year = c(2002, 2010, 2011, 2011, 2012, 2012,
                              2006, 2006, 2007, 2007, 2008, 2009))
# Lee is cited once in 2002, then sleeps until 2010: beauty 11, awakening
# in 2009. Kim rises from 2006 and fades: beauty 3.
paths <- reference_trajectories(papers, min_citations = 2)
#> reference_trajectories: 12 references in 12 papers; 2 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
get_results(paths, "trajectories")
#>                          reference cited_year citations first_cited last_cited
#>  Kim J., T2, J, 2, pp. 3-4, (2002)       2002         6        2006       2009
#>  Lee A., T1, J, 1, pp. 1-9, (2002)       2002         6        2002       2012
#>  peak_year peak_citations years_to_peak beauty awakening_year sequence type
#>       2006              2             4      3           2005 00000000 none
#>       2011              2             9     11           2009 00000000 none
#>         work
#>  KIM|2002|P3
#>  LEE|2002|P1
get_results(paths, "counts")
#>         work citing_year citations
#>  KIM|2002|P3        2006         2
#>  KIM|2002|P3        2007         2
#>  KIM|2002|P3        2008         1
#>  KIM|2002|P3        2009         1
#>  LEE|2002|P1        2002         1
#>  LEE|2002|P1        2010         1
#>  LEE|2002|P1        2011         2
#>  LEE|2002|P1        2012         2
```
