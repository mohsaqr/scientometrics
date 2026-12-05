# Count the cited references by publication year and find the peak years

`reference_years()` counts the cited references of the papers by the
year the cited works were published, and compares each year with the
median of the five years around it. This is reference publication year
spectroscopy (RPYS; Marx, Bornmann, Barth & Leydesdorff, 2014): the
years that stand out above their neighbours are the years of the works a
field goes back to, its historical roots. The main table is what
[`bibliometrix::rpys()`](https://rdrr.io/pkg/bibliometrix/man/rpys.html)
returns as `rpysTable` (Aria & Cuccurullo, 2017), and a second table
lists the references of each year.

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

  A data frame of papers, one row per paper, with the cited references
  in a column `references` (tidy data) or `CR` (a bibliometrix data
  frame).

- cited_span:

  The cited years to keep in both tables: two numbers, the first and the
  last year, both included, the first no later than the second; `NA`
  leaves an end open, as in `c(1950, NA)`. Default `NULL`: every year.

- median_window:

  The five-year window of the median: `"centered"` (default) or
  `"backward"`. Another value is refused by
  [`match.arg()`](https://rdrr.io/r/base/match.arg.html), with R's own
  error.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id` (see
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)).
  The references of a paper without a year are not in the table. Default
  `NULL`: the references are in `data`.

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

A `scientometrics_result` with two tables.

`get_results(x, "reference_years")` (also `as.data.frame(x)`) has one
row per cited year: `year`; `references` (appearances of references of
that year); `median` (the median of the window); `deviation`
(`references` minus `median`); and `peak` (`TRUE` for a local maximum of
`deviation`).

`get_results(x, "references")` has one row per distinct reference with a
year in `cited_span`, sorted by year, then most cited: `year`,
`reference` (the text), `citations` (appearances) and `papers` (citing
papers). `plot(x)` draws the references and the deviation by year, with
the five highest peaks named by their year.

Raises `scientometrics_bad_input` for a bad `data`, `sep` or
`cited_span`, when the reference column is absent or holds no reference,
when no reference has a year, or when no reference has a year in
`cited_span`.

## Details

A reference is one piece of the reference column split on `sep`, as
[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
reads it. Its year is read from its text by the package's reference
parser: the last year in brackets in a Scopus reference, the second
piece of a Web of Science reference, the year in brackets of an APA
reference, the year before the volume of a Vancouver reference. A
reference without a year is left out, with a message. Every appearance
counts: a work cited by ten papers counts ten in its year. Every year
from the first to the last is a row, with 0 for a year without
references.

With \\(n_t\\) the references of year \\(t\\),
`median_window = "centered"` (default) takes the median of the year, the
two before and the two after, as Marx et al. (2014) do and as
bibliometrix does by default, and the deviation is \$\$d_t = n_t -
\mathrm{median}(n\_{t-2}, n\_{t-1}, n_t, n\_{t+1}, n\_{t+2}).\$\$ At the
two ends the median follows
[`stats::runmed()`](https://rdrr.io/r/stats/runmed.html) with Tukey's
end rule, as in bibliometrix. `"backward"` takes the year and the four
before it, \\(\mathrm{median}(n\_{t-4}, \dots, n_t)\\), the first year
standing in for the years before the data, as bibliometrix does with
`median.window = "backward"`. With fewer than five years of references,
each window holds the years of the data it reaches. `peak` marks a year
whose deviation is above that of the year before and that of the year
after, so the first and the last year are never peaks.

`cited_span` keeps the rows of those years after the medians are taken,
so the medians at its ends still see the years outside it. bibliometrix
keeps by default the years from 100 to 3 before the latest paper; here
the default keeps every year, and that window is one call away:
`cited_span = c(latest - 100, latest - 3)`.

## References

Marx, W., Bornmann, L., Barth, A., & Leydesdorff, L. (2014). Detecting
the historical roots of research fields by reference publication year
spectroscopy (RPYS). *Journal of the Association for Information Science
and Technology*, 65(4), 751-764.
[doi:10.1002/asi.23089](https://doi.org/10.1002/asi.23089)

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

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
