# Detect the historical roots of a field (RPYS)

Reference publication year spectroscopy (RPYS) identifies the historical
roots of a field from the publication years of the cited references.
`reference_years()` counts the references to works of each year and
estimates the deviation of each year from the five-year median. The main
table corresponds to `rpysTable` of
[`bibliometrix::rpys()`](https://rdrr.io/pkg/bibliometrix/man/rpys.html).

## Usage

``` r
reference_years(
  data,
  cited_span = NULL,
  median_window = c("centered", "backward"),
  sep = ";",
  span = NULL,
  cited = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the cited references in the
  column `references` or `CR`.

- cited_span:

  First and last cited year in both tables, such as `c(1950, 2000)`,
  both included; `NA` leaves an end open. Default `NULL`, all cited
  years.

- median_window:

  Window of the median: `"centered"` (default), two years on each side,
  or `"backward"`, the four years before.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- cited:

  Cited references stored apart from the papers: a table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  created with `id` and matched to the column `id` of `data`, which then
  contains no references. The table excludes papers without a year and
  contains a work repeated in one paper once. Default `NULL`.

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

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
references and the deviation by cited year, with labels for up to five
of the largest peaks.

`get_results(x, "reference_years")`, one row per cited year, including
years without references:

- `year`: cited year;

- `references`: number of references, \\(n_t\\);

- `median`, `deviation`: five-year median and deviation \\(d_t\\);

- `peak`: whether the year is a peak.

`get_results(x, "references")`, one row per distinct reference, by year
and in descending order of citations:

- `year`, `reference`: cited year and text of the reference;

- `citations`: number of appearances;

- `papers`: number of citing papers.

## Estimator

For \\(n_t\\) references to works of year \\(t\\), the deviation is
\$\$d_t = n_t - \mathrm{median}(n\_{t-2}, n\_{t-1}, n_t, n\_{t+1},
n\_{t+2}).\$\$ The first and last years follow the end rule of Tukey
([`stats::runmed()`](https://rdrr.io/r/stats/runmed.html) with
`endrule = "median"`), as in bibliometrix. With
`median_window = "backward"`, the median covers the year and the four
years before, \\(n\_{t-4}, \dots, n_t\\); the value of the first year
replaces the years before the data. With fewer than five years, the
median covers the available years of the window.

A peak is a year with a larger deviation than the years before and
after. The first and the last year are never peaks.

## Interpretation

A positive deviation indicates more references than in the neighbouring
years. A large peak indicates one or several highly cited works, listed
in the table `references`. A peak is defined relative to the adjacent
years only, and the deviation of a peak can be 0 or negative.

## Assumptions

- Every appearance of a reference counts. A work cited by ten papers
  counts ten times.

- References without a readable year are excluded, with a message.

- The table `references` distinguishes references by text. Variants of
  one work are separate rows;
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  unifies them. The deviations do not depend on the spelling.

- The medians are estimated before `cited_span` is applied. bibliometrix
  retains by default the cited years from 100 to 3 years before the
  latest paper.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references; no reference; no reference with a readable year, or none
  within `cited_span`.

- Message: numbers of papers without references and of references
  without a year.

## See also

[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
for the most cited works,
[`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md)
for the spectrum of each period of the citing papers,
[`reference_list()`](https://pak.dynasite.org/scientometrics/reference/reference_list.md)
for every reference as written.

## Examples

``` r
papers <- data.frame(
  CR = c("TEDRE M., COMPUTING EDUCATION, ACM, (2010); SAQR M., NETWORKS, PLOS ONE, (2012)",
         paste("TEDRE M., COMPUTING EDUCATION, ACM, (2010); KIM J., MODELS, (2011)",
               "LEE A., MAPS, (2014)", sep = "; ")),
  PY = c(2020, 2021)
)
# 2010 is cited twice, 2011, 2012 and 2014 once each, 2013 never.
spectrum <- reference_years(papers)
spectrum
#> Reference publication year spectroscopy, 2010 to 2014: 5 references, centered median
#>  year references median deviation  peak
#>  2010          2      1         1 FALSE
#>  2011          1      1         0 FALSE
#>  2012          1      1         0 FALSE
#>  2013          0      1        -1 FALSE
#>  2014          1      1         0 FALSE
#> 
#> references:
#>  year                                  reference citations papers
#>  2010 TEDRE M., COMPUTING EDUCATION, ACM, (2010)         2      2
#>  2011                     KIM J., MODELS, (2011)         1      1
#>  2012        SAQR M., NETWORKS, PLOS ONE, (2012)         1      1
#>  2014                       LEE A., MAPS, (2014)         1      1
get_results(spectrum, "references")
#>  year                                  reference citations papers
#>  2010 TEDRE M., COMPUTING EDUCATION, ACM, (2010)         2      2
#>  2011                     KIM J., MODELS, (2011)         1      1
#>  2012        SAQR M., NETWORKS, PLOS ONE, (2012)         1      1
#>  2014                       LEE A., MAPS, (2014)         1      1
reference_years(papers, median_window = "backward", cited_span = c(2011, NA))
#> Reference publication year spectroscopy, 2011 to 2014: 3 references, backward median
#>  year references median deviation  peak
#>  2011          1      2        -1 FALSE
#>  2012          1      2        -1 FALSE
#>  2013          0      1        -1 FALSE
#>  2014          1      1         0 FALSE
#> 
#> references:
#>  year                           reference citations papers
#>  2011              KIM J., MODELS, (2011)         1      1
#>  2012 SAQR M., NETWORKS, PLOS ONE, (2012)         1      1
#>  2014                LEE A., MAPS, (2014)         1      1
```
