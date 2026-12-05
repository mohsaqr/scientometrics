# Find the cited years a field keeps citing, period by period (multi-RPYS)

`reference_periods()` draws the spectrogram of
[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md)
for each period of citing years and ranks the cited years within each
period. It answers which historical roots a field keeps citing
("sticky") and which it cites only for a while ("transient"): the
multi-RPYS of Comins and Leydesdorff (2017).

## Usage

``` r
reference_periods(
  data,
  width = 5,
  n = 10,
  cited_span = NULL,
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

- width:

  The citing years in each period: one whole number, 1 or more. Default
  5.

- n:

  How many of the largest deviations of a period are its peaks: a whole
  number of 1 or more, or `Inf` or `"all"` for every positive deviation.
  Default 10. It defines the peaks, not the rows returned: the table has
  one row per cited year and period.

- cited_span:

  The first and last cited years kept, such as `c(1850, 2000)`, both
  included; `NULL` (default) keeps all.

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

A `scientometrics_result` with two tables. `plot(x)` draws the ranks as
a heatmap of period by cited year, with a point on each peak.

`get_results(x, "periods")`, one row per period and cited year: `period`
(its first and last citing year, such as "1990-1994"; one year alone for
a period of one year), `cited_year`, `references` (\\(n_y\\)), `median`
(of the five years around), `deviation`, `rank` and `peak` (`TRUE` or
`FALSE`).

`get_results(x, "peaks")`, one row per cited year that is a peak of at
least one period: `cited_year`, `periods` (in how many), `first_period`
and `last_period`, `years_spanned` (citing years from the start of the
first to the end of the last) and `sticky`.

Raises `scientometrics_bad_input` for a bad argument, when `data` has no
column of references or of years, when a year is infinite or not a whole
number, when no paper has a reference, when no reference has a year in
`cited_span`, or when every such reference is to a year after the end of
its period.

## Details

The citing years of the papers with a reference are cut into periods of
`width` years from the first of them; the last period ends with the data
and may be shorter. The periods are cut before any reference is left
out, so `cited_span` and references without a year never move a period:
a period none of whose references is kept has counts of 0 over its cited
years (and no row when it has none, below). A period in which no paper
has a reference is not a row.

A reference without a year, one outside `cited_span`, and one to a year
after the end of its period (in press) are left out, the last with a
message. In each period the kept references are counted by cited year
\\(y\\) (\\(n_y\\)), every year from the first cited year kept in the
corpus to the period's last citing year or the last cited year kept in
the corpus, whichever is earlier (a period that ends before the first
cited year kept has no cited year, so no row, and a message names it),
and each count is compared with the median of the five years around it,
as in the reference publication year spectroscopy (RPYS) of Marx,
Bornmann, Barth and Leydesdorff (2014): \$\$\mathrm{deviation}\_y =
n_y - \mathrm{median}(n\_{y-2}, n\_{y-1}, n_y, n\_{y+1}, n\_{y+2}).\$\$
At the two ends of a period of five cited years or more the median
follows Tukey's end rule, as `stats::runmed(endrule = "median")` and
[`bibliometrix::rpys()`](https://rdrr.io/pkg/bibliometrix/man/rpys.html)
do; a period of fewer than five cited years takes the median of the
years of its window that exist (at an end, the year and the two after or
before it, when the series has three years). The ends are a choice: Marx
and colleagues give no rule for them. Every reference counts once in its
citing paper (a work written twice in one paper counts once).

Within each period the deviations are rank-transformed, the largest
taking the highest rank (`rank`, from 1 to the number of cited years of
the period, ties averaged). The rank is of the signed deviation, so a
year far below its median ranks lowest: Marx and colleagues use signed
count deviations, while Comins and Leydesdorff speak of "absolute
deviation", which may mean the deviation in counts (not in percent)
rather than its size. A cited year is a `peak` of a period when its
deviation is above 0 and among the `n` largest of the period (ties at
the cut-off included); `n`, the positive sign and the handling of ties
are choices of this package, since Comins and Leydesdorff's "highly
referenced" has no number.

A cited year is `sticky` when it is a peak in at least three periods
whose span, from the start of the first to the end of the last, is at
least ten citing years: the numbers by which Comins and Leydesdorff
label "sticky knowledge claims". The flag is a screen of cited years
that recur as peaks, not a finding: the span counts the periods between
the peaks whether or not they are peaks too, a short last period counts
as a whole period, and the flag does not say which works make a year
peak (they can differ from period to period). Read the works of a sticky
year
([`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md))
before calling it a lasting root; `FALSE` means only that the record of
peaks is too short, not that the year was transient (the trajectories of
single papers of Baumgartner and Leydesdorff, 2014, answer that).

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Baumgartner, S. E., & Leydesdorff, L. (2014). Group-based trajectory
modeling (GBTM) of citations in scholarly literature: Dynamic qualities
of "transient" and "sticky knowledge claims". *Journal of the
Association for Information Science and Technology*, 65(4), 797-811.
[doi:10.1002/asi.23009](https://doi.org/10.1002/asi.23009)

Comins, J. A., & Leydesdorff, L. (2017). Identification of long-term
concept-symbols among citations: Do common intellectual histories
structure citation behavior? *Journal of the Association for Information
Science and Technology*, 68(5), 1224-1233.
[doi:10.1002/asi.23769](https://doi.org/10.1002/asi.23769)

Marx, W., Bornmann, L., Barth, A., & Leydesdorff, L. (2014). Detecting
the historical roots of research fields by reference publication year
spectroscopy (RPYS). *Journal of the Association for Information Science
and Technology*, 65(4), 751-764.
[doi:10.1002/asi.23089](https://doi.org/10.1002/asi.23089)

## See also

[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md)
for the spectrogram of the whole corpus,
[`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md),
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

## Examples

``` r
old <- "Pavlov I., Conditioned reflexes, (1927)"
papers <- data.frame(
  year = rep(c(1990, 1995, 2000, 2005), each = 2),
  references = paste(old, sprintf("Lee A., T%d, J, 1, pp. 1-9, (%d)", 1:8,
                                  rep(c(1985, 1990, 1995, 2000), each = 2)),
                     sep = "; ")
)
# Pavlov (1927) peaks in all four periods, 1990 to 2005: a sticky year.
roots <- reference_periods(papers, width = 5, n = 1)
#> reference_years_by_period: 16 references in 8 papers; 5 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
#> reference_years_by_period: 4 periods of 5 years; 5 cited years are peaks of a period, 1 sticky
get_results(roots, "peaks")
#>  cited_year periods first_period last_period years_spanned sticky
#>        1927       4    1990-1994        2005            16   TRUE
#>        1985       1    1990-1994   1990-1994             5  FALSE
#>        1990       1    1995-1999   1995-1999             5  FALSE
#>        1995       1    2000-2004   2000-2004             5  FALSE
#>        2000       1         2005        2005             1  FALSE
periods <- get_results(roots, "periods")
subset(periods, peak)
#>     period cited_year references median deviation rank peak
#>  1990-1994       1927          2      0         2 67.5 TRUE
#>  1990-1994       1985          2      0         2 67.5 TRUE
#>  1995-1999       1927          2      0         2 72.5 TRUE
#>  1995-1999       1990          2      0         2 72.5 TRUE
#>  2000-2004       1927          2      0         2 73.5 TRUE
#>  2000-2004       1995          2      0         2 73.5 TRUE
#>       2005       1927          2      0         2 73.5 TRUE
#>       2005       2000          2      0         2 73.5 TRUE
```
