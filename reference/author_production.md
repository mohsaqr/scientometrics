# Count the papers and citations of the most productive authors, year by year

`author_production()` follows the `n` authors with most papers in the
data and counts, for each of them and each year, the papers they wrote
and the citations those papers have received. It answers when the main
authors of a field were active and in which years their most cited work
appeared. The main table is the one
[`bibliometrix::authorProdOverTime()`](https://rdrr.io/pkg/bibliometrix/man/authorProdOverTime.html)
returns as `dfAU`, and the second table lists the papers behind it, as
`dfPapersAU` does (Aria & Cuccurullo, 2017).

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- n:

  How many authors to follow over the years, those with most papers
  first: a whole number of 1 or more, or `Inf` or `"all"` for every one.
  Default 10, the rows a figure of authors by year still reads well
  with.

- current_year:

  The year to which citations per year are counted: one whole number.
  Default: the year of today's date, as in bibliometrix, so
  `citations_per_year` changes from one year to the next; pass a year
  for a result that can be reproduced.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- remove:

  Authors left out before the ranking: a character vector, or a data
  frame or file whose first column holds the names. Only a whole name is
  left out; capitals and spacing are overlooked. A message counts what
  was left out. Default `NULL`: nobody.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with two tables.

`get_results(x, "production")` (also `as.data.frame(x)`) has one row per
followed author and year with at least one paper, sorted by rank, then
year: `author`; `rank` (the author's place by papers, 1 for most);
`year`; `papers`; `citations` (the sum of `TC`); and
`citations_per_year`.

`get_results(x, "papers")` has one row per paper of a followed author (a
paper with two followed authors gives two rows), sorted by rank, then
latest year first: `author`; `year`; `paper` (the `SR` label of the
paper, `NA` without the column); `title` (`TI`); `source` (`SO`); `doi`
(`DI`); `citations` (`TC`); and `citations_per_year`. `plot(x)` draws
the years of each author, each point sized by papers and shaded by
citations per year.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers, when `n` or `current_year` is not one whole number of 1 or more,
when `sep` is not one string, when `AU` or `PY` is absent, when no paper
has both an author and a year, or when `remove` leaves no author.

## Details

The authors are ranked by their number of papers in the data (full
counting: each author of a paper counts the paper once), ties broken by
name in code-point order, and the first `n` are followed. For a followed
author \\(a\\) and a year \\(t\\), with \\(P\_{a,t}\\) the papers of
\\(a\\) published in \\(t\\), \\(TC_p\\) the citations of paper \\(p\\)
(`TC`, as the database gave them at the time of the export) and \\(Y\\)
the `current_year`, `papers` is the number of papers in \\(P\_{a,t}\\),
`citations` is \\(\sum\_{p \in P\_{a,t}} TC_p\\), and
`citations_per_year` divides each paper's citations by the years it has
been out, the year of publication included: \$\$\sum\_{p \in P\_{a,t}}
\frac{TC_p}{Y - t + 1}.\$\$ A paper dated after `current_year` has no
citations per year (`NA`), with a message.

A name written twice on one paper is one author of it, with a message;
bibliometrix counts it twice. A paper without a year is left out, with a
message, as bibliometrix leaves it out. A paper without `TC` (or data
without the column) gives `NA` citations. The papers are those of the
data: on an export about one topic they are the author's papers on that
topic, not the author's whole work.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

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
