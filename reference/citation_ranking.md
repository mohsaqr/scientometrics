# Rank papers by citations

`citation_ranking()` ranks the papers of a corpus by the number of
citations, and gives the citations per year since publication and the
citations normalised by publication year. The table follows
[`bibliometrix::biblioAnalysis()`](https://rdrr.io/pkg/bibliometrix/man/biblioAnalysis.html)
(`$MostCitedPapers`).

## Usage

``` r
citation_ranking(
  data,
  n = 20,
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  span = NULL,
  every = NULL,
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with `label` (`SR`),
  `cited_by_count` (`TC`) and `year` (`PY`); `doi` (`DI`) is optional.
  For tidy data with an `id` and no `label`, the label is made of the
  first author, the year and the journal.

- n:

  Number of papers returned, most cited first; a positive integer, `Inf`
  or `"all"`. Default 20.

- current_year:

  Last year of the citation period \\(Y\\); an integer. Default: the
  current calendar year.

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

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with one table.

`get_results(x, "cited")`, one row per paper, most cited first, papers
without a count last:

- `period`: the period, with `every`; papers are ranked within periods;

- `paper`: label of the paper;

- `doi`: DOI; empty without a DOI column;

- `citations`: number of citations;

- `citations_per_year`: citations per year; `NA` for a paper without a
  year or dated after `current_year`;

- `normalized_citations`: citations divided by the mean of the year.

## Estimator

For a paper published in year \\(t\\) with \\(c\\) citations,
\$\$c\_{year} = \frac{c}{Y - t + 1}, \qquad c\_{norm} = c /
\bar{c}\_t,\$\$ where \\(Y\\) is `current_year` and \\(\bar{c}\_t\\) the
mean number of citations of the papers of the corpus published in year
\\(t\\). The year of publication is the first year of the citation
period.

## Interpretation

Normalised citations of 1 are the mean of the publication year in this
corpus, and 2 are twice the mean. The reference set is the corpus, not
all papers of the year.

## Assumptions

- Normalised citations are `NA` for all papers of a year in which one
  paper has no citation count, and in a year without citations.

- Papers without a year form one reference set.

- Papers with equal citations keep the order of the data.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the function returns the stored table without computation;
`n` shortens the table. Arguments that change the analysis, such as
`span` or `current_year`, raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no label, citation
  or year column; no paper in `span`.

- Message: number of papers dated after `current_year`.

## See also

[`citation_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for the distribution of citations;
[`citation_percentiles()`](https://pak.dynasite.org/scientometrics/reference/citation_percentiles.md)
for percentiles within years;
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
for authors and sources.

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
