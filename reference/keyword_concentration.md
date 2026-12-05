# Measure how concentrated the papers are among the entries of a field

`keyword_concentration()` measures how unevenly the appearances of one
field are spread over its entries: whether a few journals, authors or
keywords hold most of the corpus, or many share it evenly. It returns
the Gini coefficient, the Herfindahl-Hirschman index and its number of
equivalent entries, the share held by the top entries, and the fewest
entries that hold half of the appearances.

The entries are counted as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
counts them. With `x_i` the appearances of entry `i`, sorted from least
to most, `n` entries and `T` appearances in all:

- `gini`, the Gini coefficient (Gini, 1912), the area between the Lorenz
  curve (Lorenz, 1905) and the line of equality, doubled: \$\$G =
  \frac{\sum\_{i=1}^{n} (2i - n - 1) x_i}{n T},\$\$ 0 when every entry
  has as many appearances, nearing `(n - 1) / n` as one entry holds
  nearly all;

- `hhi`, the Herfindahl-Hirschman index (Hirschman, 1964), the sum of
  the squared shares \\(\sum (x_i / T)^2\\), from `1 / n` to 1;

- `effective_entries`, `1 / hhi`: the number of entries of equal size
  that would be as concentrated;

- `top_<p>_percent_share`, for each proportion `p` of `share`: the
  percentage of appearances held by the `ceiling(p n)` largest entries,
  at least one;

- `entries_for_half`, the fewest entries that hold half of the
  appearances, and `percent_entries_for_half`, the same as a percentage
  of all entries.

With `boot` above 0, `hhi` and `effective_entries` get an interval. It
is an interval for the concentration of the literature that the papers
are a sample of (the shares the entries would have in all of it), not
for the corpus, whose own value has no error. The HHI of a sample is
larger than that of the literature it is drawn from, by about
`(1 - hhi) / papers`, and a draw of papers with replacement repeats
papers, which looks like concentration again. So each of the `boot`
draws is measured with the estimate of the HHI that has no such bias,
the chance that two different papers name the same entry (Simpson,
1949), and the percentile limits of the draws are moved by the distance
between that estimate and the HHI of the corpus, which is the value the
draws scatter about (Efron & Tibshirani, 1993). The interval can
therefore lie below `value` where the papers are few; its `note` gives
the estimate it surrounds. The limits of `effective_entries` are 1 over
those of `hhi`, with no upper limit (`Inf`) where the lower limit of
`hhi` is 0. In samples of 10 to 760 papers from sources with equal
shares (10, 50 or 200 sources) and with Zipf shares (500 sources), 1,000
samples each, the 95% interval held the value of the population in 93.5%
to 100% of the samples; the percentile interval of the HHI itself held
it in 0% to 91% (the simulation is in `tmp/fix/counting/coverage_sim.R`
of the source repository).

`entries_for_half` gets no interval: the percentile, basic, BCa,
bias-shifted and m-out-of-n intervals were tried on the same samples and
none held the value of the population reliably (0% of the samples in
most cases), because a sample misses the entries with few papers. Its
limits are `NA` and its `note` says so. The other measures count the
entries, and a resample loses the entries with few papers: they get no
interval either. A corpus that is the whole population needs no
interval, so the default is none. Each draw has its own random stream
(L'Ecuyer-CMRG), so the intervals are the same on one process or
several. The caller's kind of random number generator and its state are
restored afterwards; with `seed = NULL` the state is that after the one
draw that picks the seed.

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- share:

  The shares of the largest entries to report, as proportions of the
  entries: numbers above 0 and up to 1. Default `c(0.01, 0.05, 0.10)`:
  the top 1, 5 and 10 percent of entries.

- boot:

  Bootstrap draws for the intervals: a whole number, 0 or more. Default
  0, no intervals.

- conf_level:

  The level of the intervals, between 0 and 1. Default 0.95.

- cores:

  Processes to run the draws on: a whole number, 1 or more. Default 1.
  The result does not depend on it. On Windows the draws run on one
  process.

- seed:

  A whole number, 0 or more, that makes the draws repeatable. Default
  `NULL`: a seed is drawn from the session's generator.

- column:

  Another column whose entries are described, in place of the field's
  own, read as a keyword field is read. Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- every:

  Describe each period of this many years on its own: `10` for decades
  (`1980-1989`, `1990-1999` ...), `5`, or `1` for single years. Periods
  start at multiples of `every`, so they do not depend on the years the
  data holds. The result is the same table for each period, stacked
  under a first column `period`; papers without a year are left out.
  Default `NULL`: all years together.

- remove:

  Values left out of the entries described: the search terms of the
  study or words too general to say anything. A character vector, or a
  data frame or file whose first column holds them. Only a whole value
  is left out, never part of one; capitals and spacing are overlooked.
  The data is not changed, and a message counts what was left out.
  Default `NULL`: nothing.

- ...:

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top` for `share`. Any
  other argument is refused.

- plus:

  For keywords only: `TRUE` counts the Keywords Plus of the database in
  place of the authors' keywords. Default `FALSE`.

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

A `scientometrics_result`. Its table `get_results(x, "concentration")`
(also `as.data.frame(x)`) has one row per measure: `measure` (`entries`,
`papers` (all appearances), `gini`, `hhi`, `effective_entries`, one
`top_<p>_percent_share` per value of `share`, `entries_for_half` and
`percent_entries_for_half`) and `value`. With `boot` above 0 it also has
`conf_low` and `conf_high`, the bootstrap interval of `hhi` and
`effective_entries` (`NA` for the measures that get none, and for these
two when fewer than two papers name an entry), and `note`, which says
what the interval is for or why there is none; without `boot` no
interval is computed and the three columns are absent. A field without
any entry has `entries` and `papers` of 0 and the other measures `NA`.
With `every`, a first column `period`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
Lorenz curve.

Raises `scientometrics_bad_input` when `data` is not a data frame with
rows; the field's column (or `column`) is absent; `share` is not
proportions above 0 and up to 1; `boot`, `cores` or `seed` is not a
whole number in its range; `conf_level` is not between 0 and 1; or
`sep`, `span` or `every` is not valid. Warns
`scientometrics_boot_undefined` when some draws hold no entry (they are
left out of the intervals) and `scientometrics_serial` when `cores` is
above 1 on Windows. Raises `scientometrics_boot_failed` when a draw
fails on another process.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Efron, B., & Tibshirani, R. J. (1993). *An introduction to the
bootstrap*. Chapman & Hall.
[doi:10.1201/9780429246593](https://doi.org/10.1201/9780429246593)

Gini, C. (1912). *Variabilita e mutabilita*. Tipografia di Paolo
Cuppini.

Hirschman, A. O. (1964). The paternity of an index. *The American
Economic Review, 54*(5), 761-762.

Lorenz, M. O. (1905). Methods of measuring the concentration of wealth.
*Publications of the American Statistical Association, 9*(70), 209-219.
[doi:10.1080/15225437.1905.10503443](https://doi.org/10.1080/15225437.1905.10503443)

Simpson, E. H. (1949). Measurement of diversity. *Nature, 163*, 688.
[doi:10.1038/163688a0](https://doi.org/10.1038/163688a0)

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the counts;
[`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
and
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for the shape of the counts;
[`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md).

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
