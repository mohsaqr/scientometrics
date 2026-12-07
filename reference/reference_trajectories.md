# Classify the citation trajectories of cited works

The trajectory of a cited work is the number of citing papers per year.
`reference_trajectories()` describes the trajectories of the most cited
works with the year of the peak, the beauty coefficient of delayed
recognition and the sequence types.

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

  A bibliography, one row per paper, with the cited references and the
  publication year (`references` and `year`, or `CR` and `PY`), or the
  table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  or
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md).

- n:

  Number of works, the most cited first; a positive integer, or `Inf` or
  `"all"` for all works. Default 20.

- min_citations:

  Minimum number of citing papers for a classification; a positive
  integer. Default 10.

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

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
citing papers of each work by year, with one panel per work.

`get_results(x, "trajectories")`, one row per work, the most cited
first:

- `reference`: most frequent text of the reference;

- `cited_year`: publication year;

- `citations`: number of citing papers;

- `first_cited`, `last_cited`: first and last citing year;

- `peak_year`, `peak_citations`, `years_to_peak`: year of the peak,
  number of citing papers in that year, and years since publication;

- `beauty`, `awakening_year`: beauty coefficient and awakening year,
  `NA` for works published before the corpus;

- `sequence`: codes of the years, `NA` without a classification;

- `type`: `"sleeping_beauty"`, `"constant_performer"`, `"hot_paper"` and
  `"life_cycle"`, joined by `" + "`, or `"none"`; `NA` without a
  classification;

- `work`: identity of the work; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

`get_results(x, "counts")`, one row per work and year with a citation:

- `work`, `citing_year`: work and citing year;

- `citations`: number of citing papers.

## Estimator

For \\(c_t\\) citing papers \\(t\\) years after publication and a peak
at \\(t_m\\), the beauty coefficient is \$\$B = \sum\_{t=0}^{t_m}
\frac{\frac{c\_{t_m} - c_0}{t_m} \\, t + c_0 - c_t}{\max(1, c_t)}.\$\$
\\(B\\) is the distance of the yearly citations below the straight line
from publication to the peak, and 0 for a peak in the year of
publication. The first year with the maximum is the peak. The awakening
year is the year with the largest perpendicular distance from the line,
above or below.

## Classification

For the works of one publication year, the expected number of citations
of a work in a citing year is \$\$e = \frac{R \\, K}{N},\$\$ where
\\(R\\) is the number of citations of the work, \\(K\\) the number of
citations of all works of the publication year in the citing year, and
\\(N\\) the number of citations of all works of the publication year.
With \\(o\\) the observed number and \\(z = (o - e) / \sqrt{e}\\), a
year has the code `+` for \\(z \> 1\\), `-` for \\(z \< -1\\) and `0`
otherwise. The types are:

- **Sleeping beauty**: `-` in at least two of the first three years, and
  `+` in at least one later year.

- **Constant performer**: cited in more than 80% of the years, and `0`
  or `+` in more than 80% of the years; at least three years.

- **Hot paper**: `+` in at least two of the first three years.

- **Life cycle**: `0` or `-` in at least two of the first four years,
  `+` in at least two later years, and no `+` in the last three years;
  at least seven years.

A work can have several types, or `"none"`. The minimum numbers of years
are those of bibliometrix.

## Interpretation

\\(B\\) is 0 for citations that grow along the line, negative for early
growth that levels off, and increases with the delay of recognition. The
types describe a work relative to other works of the same publication
year cited in the corpus.

## Assumptions

- \\(B\\) requires the citations since publication and is `NA` for works
  published before the first year of the corpus. The sequence of such a
  work starts with the corpus.

- A peak in the last years may be truncated by the end of the data.

- The sequence contains the citing years of the corpus in which at least
  one work of the publication year is cited. Other years are omitted,
  and the first three years are the first three coded years.

- Works with fewer than `min_citations` citing papers, and works alone
  in a publication year, are not classified.

- Citations by papers published before the cited work are excluded, with
  a message. References without a year and references that identify no
  work are excluded.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; an infinite or fractional year; no paper with a
  year and references; no reference to an identified work with a year up
  to that of the citing paper.

- Message: numbers of citations excluded and of works published before
  the corpus.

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
# Lee is cited once in 2002 and again from 2010: beauty 11, awakening in
# 2009. Kim is cited from 2006 to 2009: beauty 3.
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
