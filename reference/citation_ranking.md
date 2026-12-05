# List the most cited papers, with citations per year and normalised citations

`citation_ranking()` orders the papers of a corpus by their citations
and gives, for each, its citations per year since publication and its
citations normalised by the papers of the same year. It answers "which
papers are the most cited, and how do they compare with papers of their
own age?". The table is the one
[`bibliometrix::biblioAnalysis()`](https://rdrr.io/pkg/bibliometrix/man/biblioAnalysis.html)
returns as `$MostCitedPapers` (Aria & Cuccurullo, 2017).

The age of a paper counts its year of publication as the first:
`citations_per_year` is `citations / (current_year - year + 1)`.
`normalized_citations` is the paper's citations over the mean citations
of the papers published in the same year, so 1 is the average of its
year; papers without a year are compared with each other. It is `NA` for
every paper of a year in which one paper has no count. A paper dated
after `current_year` (an early-access record) has no age yet: its
citations per year are `NA`, and a message counts such papers.

## Usage

``` r
citation_ranking(
  data,
  n = 20,
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  span = NULL,
  every = NULL,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with a `label` (`SR`), a
  `cited_by_count` (`TC`) and a `year` (`PY`) column; a `doi` (`DI`)
  column is used when present. Tidy data with an `id` column and no
  `label` gets a label made of the first author, the year and the
  journal.

- n:

  How many papers to return, the most cited first: a whole number of 1
  or more, or `Inf` or `"all"` for every one. Default 20.

- current_year:

  The year citations per year are counted to: a whole number. Default:
  this year, as bibliometrix does. Set it to make a result repeatable.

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

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. Its table `get_results(x, "cited")` (also
`as.data.frame(x)`) has one row per paper, most citations first (papers
without a count last), at most `n` rows: `paper` (the label), `doi`
(empty when the data has no DOI column), `citations`,
`citations_per_year` and `normalized_citations`. With `every`, a first
column `period`, and each period's papers ranked on their own.

Raises `scientometrics_bad_input` when `data` is not a data frame with
rows; the label, citation or year column is absent; or `n`,
`current_year`, `span` or `every` is not valid.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics,
11*(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the citations of the whole corpus;
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
for the h-index of authors and sources;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).

## Examples

``` r
papers <- data.frame(
  SR = c("KIM J, 2020, J A", "LEE A, 2020, J A", "CHO M, 2021, J B", "PARK S, 2021, J B"),
  DI = c("10.1/a", NA, "10.1/c", "10.1/d"),
  TC = c(30, 10, 4, 12),
  PY = c(2020, 2020, 2021, 2021)
)
citation_ranking(papers, current_year = 2026)
#> Most cited papers: 4 of 4
#>              paper    doi citations citations_per_year normalized_citations
#>   KIM J, 2020, J A 10.1/a        30             4.2857                  1.5
#>  PARK S, 2021, J B 10.1/d        12             2.0000                  1.5
#>   LEE A, 2020, J A   <NA>        10             1.4286                  0.5
#>   CHO M, 2021, J B 10.1/c         4             0.6667                  0.5
citation_ranking(papers, n = 2, current_year = 2026)
#> Most cited papers: 2 of 4
#>              paper    doi citations citations_per_year normalized_citations
#>   KIM J, 2020, J A 10.1/a        30              4.286                  1.5
#>  PARK S, 2021, J B 10.1/d        12              2.000                  1.5
```
