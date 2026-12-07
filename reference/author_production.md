# Describe the production of authors over time

The production of an author is the number of papers and citations of
each publication year. `author_production()` gives the production of the
authors with the most papers. The tables correspond to `dfAU` and
`dfPapersAU` of
[`bibliometrix::authorProdOverTime()`](https://rdrr.io/pkg/bibliometrix/man/authorProdOverTime.html).

## Usage

``` r
author_production(
  data,
  n = 20,
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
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

- n:

  Number of authors, those with the most papers first; a positive
  integer, or `Inf` or `"all"` for all authors. Default 20.

- current_year:

  Last year \\(Y\\) of the citation period; a positive integer. Default:
  the current calendar year. A fixed year gives reproducible results.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Authors excluded before the ranking: a character vector, or a data
  frame or file with the names in the first column. Whole names are
  compared, without regard to capitals and spacing. Default `NULL`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the years
of each author, with points sized by papers and shaded by citations per
year.

`get_results(x, "production")`, one row per author and year with a
paper:

- `author`, `rank`: author and rank by number of papers;

- `year`: publication year;

- `papers`: number of papers;

- `citations`: number of citations;

- `citations_per_year`: citations per year.

`get_results(x, "papers")`, one row per author and paper, the most
recent first:

- `author`, `year`: author and publication year;

- `paper`, `title`, `source`, `doi`: label (`SR`), title, source and DOI
  of the paper, `NA` when absent from the data;

- `citations`, `citations_per_year`: citations and citations per year.

The citations are `NA` when the number of citations of a paper is
missing. `citations_per_year` is also `NA` for a paper dated after
`current_year`.

## Estimator

For the set \\(P\_{a,t}\\) of papers of author \\(a\\) in year \\(t\\),
with \\(c_p\\) citations of paper \\(p\\) in the database and \\(Y\\)
the `current_year`, the citations per year are \$\$\sum\_{p \in
P\_{a,t}} \frac{c_p}{Y - t + 1}.\$\$ The year of publication counts as
the first year.

Authors are ranked by number of papers, with full counting. Ties are
resolved by name in alphabetical order.

## Assumptions

- Only the papers of the corpus are included. For a corpus on one topic,
  the production is that of the author on the topic.

- Authors are identified by name. Names that differ only in capitals or
  spacing are one author.
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  unifies other variants.

- A name repeated on one paper counts once, with a message; bibliometrix
  counts the name twice.

- Papers without a year are excluded, with a message.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  authors or years; no paper with an author and a year; no author left
  after `remove`.

- Message: numbers of repeated names, of papers without authors or a
  year, of papers dated after `current_year`, and of authors excluded by
  `remove`.

## See also

[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
for the places of the authors on their papers,
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
for their h-index,
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the counts of papers alone.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M;KIM J"),
  PY = c(2020, 2021, 2021, 2022),
  TC = c(10, 4, 6, 0)
)
# KIM J has four papers and LEE A two: in 2021 KIM J has two papers,
# 4 + 6 = 10 citations, and 4 / 5 + 6 / 5 = 2 citations per year.
production <- author_production(papers, n = 2, current_year = 2025)
production
#> Production over time of the 2 authors with most papers, 2020 to 2022
#>  author rank year papers citations citations_per_year
#>   KIM J    1 2020      1        10              1.667
#>   KIM J    1 2021      2        10              2.000
#>   KIM J    1 2022      1         0              0.000
#>   LEE A    2 2020      1        10              1.667
#>   LEE A    2 2021      1         6              1.200
#> 
#> papers:
#>  author year paper title source doi citations citations_per_year
#>   KIM J 2022    NA    NA     NA  NA         0              0.000
#>   KIM J 2021    NA    NA     NA  NA         4              0.800
#>   KIM J 2021    NA    NA     NA  NA         6              1.200
#>   KIM J 2020    NA    NA     NA  NA        10              1.667
#>   LEE A 2021    NA    NA     NA  NA         6              1.200
#>   LEE A 2020    NA    NA     NA  NA        10              1.667
get_results(production, "papers")
#>  author year paper title source doi citations citations_per_year
#>   KIM J 2022    NA    NA     NA  NA         0           0.000000
#>   KIM J 2021    NA    NA     NA  NA         4           0.800000
#>   KIM J 2021    NA    NA     NA  NA         6           1.200000
#>   KIM J 2020    NA    NA     NA  NA        10           1.666667
#>   LEE A 2021    NA    NA     NA  NA         6           1.200000
#>   LEE A 2020    NA    NA     NA  NA        10           1.666667
```
