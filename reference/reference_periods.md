# Detect persistent historical roots by citing period

Multi-RPYS applies reference publication year spectroscopy to successive
periods of citing years. `reference_periods()` identifies the peaks of
each period among the cited years, and the cited years that are peaks in
several periods, termed sticky.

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

  A bibliography, one row per paper, with the cited references and the
  publication year (`references` and `year`, or `CR` and `PY`), or the
  table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  or
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md).

- width:

  Number of citing years per period; a positive integer. Default 5.

- n:

  Number of largest deviations of a period eligible as peaks; a positive
  integer, or `Inf` or `"all"` for all positive deviations. Default 10.
  The table `periods` contains all cited years for every `n`.

- cited_span:

  First and last cited year included, such as `c(1850, 2000)`. Default
  `NULL`, all cited years.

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

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the ranks
as a heatmap of periods by cited years, with a point for each peak.

`get_results(x, "periods")`, one row per period and cited year:

- `period`: first and last citing year, such as `"1990-1994"`;

- `cited_year`: cited year;

- `references`: number of references, \\(n_y\\);

- `median`, `deviation`: five-year median and deviation \\(d_y\\);

- `rank`: rank of the deviation, from 1 to the number of cited years;

- `peak`: whether the cited year is a peak of the period.

`get_results(x, "peaks")`, one row per cited year with a peak:

- `cited_year`: cited year;

- `periods`: number of periods with a peak;

- `first_period`, `last_period`: first and last of these periods;

- `years_spanned`: citing years from the start of the first to the end
  of the last of these periods;

- `sticky`: whether the cited year is sticky.

## Estimator

For \\(n_y\\) references of a period to works of year \\(y\\), the
deviation from the five-year median is \$\$d_y = n_y -
\mathrm{median}(n\_{y-2}, n\_{y-1}, n_y, n\_{y+1}, n\_{y+2}).\$\$ The
first and last cited years of a period follow the end rule of Tukey
([`stats::runmed()`](https://rdrr.io/r/stats/runmed.html) with
`endrule = "median"`). With fewer than five cited years, the median
covers the available years of the window.

The deviations of a period are ranked, with the highest rank for the
largest deviation and mean ranks for ties. The ranks refer to the signed
deviation.

## Classification

- **Peak**: a positive deviation among the `n` largest of the period,
  ties included.

- **Sticky**: a cited year that is a peak in at least three periods,
  with at least ten citing years from the start of the first to the end
  of the last of these periods.

The number and sign of the deviations that define a peak are definitions
of this function.

## Interpretation

A sticky year recurs as a peak of the knowledge base. The works behind
the peak can differ between periods;
[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md)
lists the works of a cited year. A year that is not sticky has too few
peaks or too short a span, which is no evidence of transience.

## Assumptions

- Periods start at the first citing year with references. The last
  period may be shorter and counts as a full period in the
  classification.

- Periods without references are omitted, as are periods that end before
  the first cited year, with a message.

- Intermediate periods without a peak are included in `years_spanned`.

- References without a year, outside `cited_span`, or to a year after
  the end of the period are excluded.

- A work repeated in one paper counts once. A reference with a year that
  identifies no work is included.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; an infinite or fractional year; no paper with a
  year and references; no reference with a year within `cited_span` and
  up to the end of the citing period.

- Warning `scientometrics_renamed`: an argument under its earlier name.

- Message: numbers of periods, peaks, sticky years and excluded
  references.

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
#> reference_periods: 16 references in 8 papers; 5 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
#> reference_periods: 4 periods of 5 years; 5 cited years are peaks of a period, 1 sticky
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
