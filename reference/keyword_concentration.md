# Measure the concentration of papers among the entries of a field

Concentration is the inequality of the distribution of papers over the
entries of a field. `keyword_concentration()` estimates the Gini
coefficient, the Herfindahl-Hirschman index (HHI), the effective number
of keywords and the share of the most frequent keywords. The companion
functions apply the same measures to authors, sources, countries,
institutions and document types.

## Usage

``` r
keyword_concentration(
  data,
  share = c(0.01, 0.05, 0.1),
  boot = 0,
  conf_level = 0.95,
  cores = 1,
  seed = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  ...,
  plus = FALSE,
  drop = NULL,
  n = 20,
  plot = FALSE
)

author_concentration(
  data,
  share = c(0.01, 0.05, 0.1),
  boot = 0,
  conf_level = 0.95,
  cores = 1,
  seed = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  n = 20,
  plot = FALSE
)

source_concentration(
  data,
  share = c(0.01, 0.05, 0.1),
  boot = 0,
  conf_level = 0.95,
  cores = 1,
  seed = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  n = 20,
  plot = FALSE
)

country_concentration(
  data,
  share = c(0.01, 0.05, 0.1),
  boot = 0,
  conf_level = 0.95,
  cores = 1,
  seed = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  n = 20,
  plot = FALSE
)

institution_concentration(
  data,
  share = c(0.01, 0.05, 0.1),
  boot = 0,
  conf_level = 0.95,
  cores = 1,
  seed = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  n = 20,
  plot = FALSE
)

type_concentration(
  data,
  share = c(0.01, 0.05, 0.1),
  boot = 0,
  conf_level = 0.95,
  cores = 1,
  seed = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- share:

  Proportions \\(p\\) of the most frequent entries, above 0 and at
  most 1. Default `c(0.01, 0.05, 0.10)`.

- boot:

  Number of bootstrap samples of papers; a non-negative integer. Default
  0, no intervals.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95.

- cores:

  Number of parallel processes; a positive integer. Default 1. The
  results do not depend on `cores`. On Windows, one process is used.

- seed:

  Seed of the bootstrap samples; a non-negative integer, or `NULL` for a
  seed drawn from the random state of the session. Default `NULL`. With
  a seed, the random state of the session is unchanged.

- column:

  Column analysed in place of the column of the field. The values are
  split at `sep`, and white space, full stops and commas are replaced by
  spaces. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- every:

  Length in years of periods analysed separately, such as `10` for
  decades; a positive integer. Periods start at multiples of `every`
  (`1980-1989`, `1990-1999`); the first and the last are labelled with
  the first and the last year of the data. The tables have a first
  column `period`. Papers without a year are excluded. Default `NULL`,
  all years together.

- remove:

  Values excluded from the counts, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- ...:

  The earlier argument name `top` for `share`, accepted with a warning.
  Other arguments raise an error.

- plus:

  Whether to analyse Keywords Plus in place of the author keywords;
  keywords only. Default `FALSE`.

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

A `scientometrics_result` with one table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
Lorenz curve.

`get_results(x, "concentration")`, one row per measure:

- `period`: the period, with `every`;

- `measure`: `entries` (\\(n\\)), `papers` (\\(T\\)) and the measures
  under Estimator;

- `value`: the value; `NA` for a field without entries, except the two
  counts;

- `conf_low`, `conf_high`: confidence limits, with `boot`; `NA` for
  measures without an interval and when fewer than two papers have an
  entry. The upper limit of `effective_entries` is `Inf` when the lower
  limit of `hhi` is 0;

- `note`: \\(D\\), or the reason for a missing interval, with `boot`.

## Estimator

Let \\(x_i\\) be the number of appearances of entry \\(i\\), in
ascending order, \\(n\\) the number of entries and \\(T\\) the total
number of appearances. Entries are counted as in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).

- `gini`, the Gini coefficient, twice the area between the Lorenz curve
  and the line of equal shares: \$\$G = \frac{\sum\_{i=1}^{n} (2i -
  n - 1) x_i}{n T}.\$\$

- `hhi`, the Herfindahl-Hirschman index: \$\$H = \sum\_{i=1}^{n} (x_i /
  T)^2.\$\$

- `effective_entries`, the number of entries of equal size with the same
  concentration: \\(1 / H\\).

- `top_<p>_percent_share`, for each proportion \\(p\\) in `share`: the
  percentage of appearances of the \\(\lceil p n \rceil\\) most frequent
  entries.

- `entries_for_half`, the smallest number of entries with half of the
  appearances, and `percent_entries_for_half`, the same as a percentage
  of all entries.

## Inference

Confidence intervals of `hhi` and `effective_entries` are obtained from
`boot` bootstrap samples of papers. They refer to the literature from
which the papers are a sample; the values of the corpus itself have no
sampling error.

The HHI of a sample exceeds the HHI of the sampled literature. Each
bootstrap sample is therefore measured with Simpson's unbiased estimate,
the probability that two appearances on different papers are of the same
entry, \$\$D = \frac{P}{P - 1} \\, \frac{\sum_i x_i^2 - \sum_p \sum_i
c\_{pi}^2}{T^2},\$\$ where \\(P\\) is the number of papers and
\\(c\_{pi}\\) the number of appearances of entry \\(i\\) on paper
\\(p\\). Repeated draws of one paper count as different papers. With one
entry per paper, \\(D = \sum_i x_i (x_i - 1) / (T (T - 1))\\). The
limits are the percentiles of the bootstrap values, shifted by \\(D -
H\\) and truncated to the range 0 to 1. The limits of
`effective_entries` are the reciprocals of the limits of `hhi`.

In simulations with 10 to 760 papers, equal shares (10, 50 or 200
sources) or Zipf shares (500 sources), and 1,000 samples per setting,
the 95% interval included the population value in 93.5% to 100% of the
samples.

The other measures have no interval, because entries with few papers are
absent from bootstrap samples.

## Interpretation

The Gini coefficient is 0 when all entries have the same number of
appearances, and approaches \\((n - 1) / n\\) when one entry has nearly
all. The HHI ranges from \\(1 / n\\) (equal shares) to 1 (a single
entry). An effective number of 5 is the concentration of five entries of
equal size.

In small samples the interval of `hhi` can lie below `value`, because it
refers to \\(D\\).

## Assumptions

- Only entries that appear in the corpus are counted.

- The bootstrap treats papers as independent.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the functions return the stored table without computation.
Arguments that change the analysis, such as `span` or `remove`, raise an
error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for the
  field; no paper in `span`.

- Error `scientometrics_boot_failed` or
  `scientometrics_parallel_failed`: failure of a parallel process.

- Warning `scientometrics_boot_undefined`: bootstrap samples without an
  entry, excluded from the intervals.

- Warning `scientometrics_serial`: `cores` above 1 on Windows.

- Warning `scientometrics_renamed`: use of `top`.

- Message: number of entries excluded by `remove`, and the values not
  found; fewer processes than `cores`, for lack of memory.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the counts;
[`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
and
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for the distribution of the counts.

## Examples

``` r
papers <- data.frame(
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B")
)
source_concentration(papers)
#> Concentration of sources: 3 entries, 6 appearances
#>                   measure value
#>                   entries     3
#>                    papers     6
#>                      gini 0.222
#>                       hhi 0.389
#>         effective_entries  2.57
#>       top_1_percent_share    50
#>       top_5_percent_share    50
#>      top_10_percent_share    50
#>          entries_for_half     1
#>  percent_entries_for_half 33.33
source_concentration(papers, share = c(0.5, 1))
#> Concentration of sources: 3 entries, 6 appearances
#>                   measure value
#>                   entries     3
#>                    papers     6
#>                      gini 0.222
#>                       hhi 0.389
#>         effective_entries  2.57
#>      top_50_percent_share 83.33
#>     top_100_percent_share   100
#>          entries_for_half     1
#>  percent_entries_for_half 33.33
source_concentration(papers, boot = 50, seed = 1)
#> Concentration of sources: 3 entries, 6 appearances; 95% intervals from 50 draws
#>                   measure value conf_low conf_high
#>                   entries     3                   
#>                    papers     6                   
#>                      gini 0.222                   
#>                       hhi 0.389   0.0778     0.878
#>         effective_entries  2.57     1.14     12.86
#>       top_1_percent_share    50                   
#>       top_5_percent_share    50                   
#>      top_10_percent_share    50                   
#>          entries_for_half     1                   
#>  percent_entries_for_half 33.33                   
#>   hhi                interval for the literature the papers are a sample of; 0.267 without the bias of a sample
#>   effective_entries  1 / the limits of hhi
#>   entries_for_half   no interval: a sample misses the entries with few papers, and no bootstrap interval covers the number
```
