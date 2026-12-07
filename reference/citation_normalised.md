# Normalise citations by publication year within the corpus

The normalised citation score (NCS) of a paper is its number of
citations divided by the mean citations of the papers of the same year
in the corpus. `citation_normalised()` estimates the score of each
paper, and the mean and total score of authors, sources or countries, as
[`bibliometrix::normalizeCitationScore()`](https://rdrr.io/pkg/bibliometrix/man/normalizeCitationScore.html)
with `impact.measure = "global"`.

The reference set is the corpus. The mean normalised citation score
(MNCS) uses all papers of the same field and year in a citation
database, and the two scores are not comparable.

## Usage

``` r
citation_normalised(
  data,
  by = c("papers", "authors", "sources", "countries"),
  n = 20,
  min_papers = 1,
  counting = c("flae_normalized", "full", "fractional", "harmonic_parabolic", "first",
    "last", "harmonic", "position_weighted"),
  order_by = c("total", "mean"),
  position_weights = NULL,
  citations = "TC",
  column = NULL,
  sep = ";",
  span = NULL,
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

- by:

  Unit of the scores: `"papers"` (default), `"authors"`, `"sources"` or
  `"countries"`.

- n:

  Number of rows returned, the highest scores first; a positive integer,
  `Inf` or `"all"`. Default 20.

- min_papers:

  Minimum number of papers of an author, source or country; a positive
  integer. Default 1.

- counting:

  Credit of an author for a paper with \\(m\\) authors:

  - `"flae_normalized"` (default): first-last-author-emphasis, with 1
    for the first author, 1/2 for the last and \\(1/m\\) for each other
    author. The credits are divided by their sum, in contrast to the
    published method;

  - `"full"`: 1 for each author;

  - `"fractional"`: \\(1/m\\) for each author;

  - `"harmonic_parabolic"`, `"first"`, `"last"`, `"harmonic"`,
    `"position_weighted"`: see
    [`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md).

  Sources and countries are always counted in full.

- order_by:

  Order of the authors, sources or countries: `"total"` (default), by
  `total_ncs_within_data`, or `"mean"`, by `mean_ncs_within_data`, as in
  bibliometrix. Ties are resolved by number of papers, then by name.

- position_weights:

  Weights of the author positions for `counting = "position_weighted"`,
  the first author first, such as `c(0.5, 0.3, 0.2)`. The weights are
  rescaled to a sum of 1 on each paper, and the last weight applies to
  all later positions. Default `NULL`.

- citations:

  Column of citation counts. Default `"TC"`, which also finds the column
  `cited_by_count`. A column of local citations gives local scores.

- column:

  Column analysed in place of the column of authors, sources or
  countries. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with two tables, or four for authors.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
scores of the papers or the totals; with `order_by = "mean"`, the means,
with a dashed line at 1.

`get_results(x, "normalized_citations")`, for papers, one row per paper:

- `paper`, `year`, `citations`;

- `year_mean_citations`: mean citations of the papers of the same year;

- `ncs_within_data`: normalised citation score; `NA` in a year without
  cited papers.

For authors, sources and countries, one row per name:

- `name`, `papers`, `citations`, `mean_citations`;

- `mean_ncs_within_data`: mean score;

- `credit`, `credited_citations`: sums of the credits, and of the
  citations multiplied by the credits;

- `total_ncs_within_data`: total score;

- `first_author`, `last_author`, for authors: numbers of papers as first
  author, and as last of two or more authors;

- `ncs_full`, `ncs_fractional` and the column of `counting`, such as
  `ncs_flae_normalized`, for authors: total score under each method.

`get_results(x, "years")`, one row per year: `year`, `papers` and
`mean_citations`.

`get_results(x, "credit")` and `get_results(x, "credited_citations")`,
for authors, one row per author: `name`, and the papers or citations
under `counting`, `full` and `fractional`.

## Estimator

For paper \\(i\\) of year \\(y\\) with \\(c_i\\) citations,
\$\$\mathrm{NCS}\_i = \frac{c_i}{\bar{c}\_y},\$\$ where \\(\bar{c}\_y\\)
is the mean citations of the papers of year \\(y\\) in the corpus. For
the set \\(U\\) of papers of an author, source or country,
\$\$\mathrm{MNCS}\_U = \frac{1}{\|U\|} \sum\_{i \in U} \mathrm{NCS}\_i,
\qquad \mathrm{TNCS}\_U = \sum\_{i \in U} w_i\\, \mathrm{NCS}\_i,\$\$
where \\(w_i\\) is the credit for paper \\(i\\) under `counting`. The
mean is unaffected by `counting`.

## Interpretation

A score of 1 equals the mean of the year, and a score of 2 twice the
mean. The mean score of the papers of each year is 1. Mean scores of few
papers are imprecise; `papers` gives the number, and `min_papers` sets a
minimum. The total increases with the number of papers. In an incomplete
or recent year the mean is small, and few citations give a high score.

## Assumptions

- Each row of `data` is one paper; repeated records are not merged.

- Papers without a year or a citation count are excluded. A year without
  cited papers has no scores.

- Authors, sources and countries are names as recorded. Authors are
  matched by the complete name, whereas bibliometrix also matches longer
  names that contain the name. Commas in the names of sources are
  ignored.

- A paper counts once for each author and each country. Papers without
  an author, source or country remain in the mean of their year.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; `counting` other
  than `"full"`, or `position_weights`, for papers, sources or
  countries; no label (`SR`, or `id` in a bibliography), year, citations
  or column of the field in `data`; no paper with a year and citations;
  no name with `min_papers` papers.

- Message: numbers of papers without a year, citations or a name; years
  without cited papers; names excluded by `min_papers`.

## See also

[`citation_percentiles()`](https://pak.dynasite.org/scientometrics/reference/citation_percentiles.md)
for percentiles within reference sets;
[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)
and
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
for citation counts;
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
for the ways of sharing a paper.

## Examples

``` r
# The papers of 2020 have 20 citations on average and those of 2021 have
# 8, so 30 citations in 2020 and 12 in 2021 are both 1.5 times the mean.
papers <- data.frame(
  SR = c("KIM J, 2020, J A", "LEE A, 2020, J B", "KIM J, 2021, J A", "CHO M, 2021, J B"),
  AU = c("KIM J;LEE A", "LEE A", "KIM J", "CHO M"),
  SO = c("J A", "J B", "J A", "J B"),
  PY = c(2020, 2020, 2021, 2021),
  TC = c(30, 10, 4, 12)
)
citation_normalised(papers)
#> Citations over the mean of the year in the data, by papers: 4 of 4
#>             paper year citations year_mean_citations ncs_within_data
#>  CHO M, 2021, J B 2021        12                   8             1.5
#>  KIM J, 2020, J A 2020        30                  20             1.5
#>  KIM J, 2021, J A 2021         4                   8             0.5
#>  LEE A, 2020, J B 2020        10                  20             0.5
#> 
#> years:
#>  year papers mean_citations
#>  2020      2             20
#>  2021      2              8
by_author <- citation_normalised(papers, by = "authors")
get_results(by_author, "normalized_citations")
#>   name papers citations mean_citations mean_ncs_within_data   credit
#>  KIM J      2        34             17                  1.0 1.666667
#>  CHO M      1        12             12                  1.5 1.000000
#>  LEE A      2        40             20                  1.0 1.333333
#>  credited_citations total_ncs_within_data first_author last_author
#>                  24                   1.5            2           0
#>                  12                   1.5            1           0
#>                  20                   1.0            1           1
#>  ncs_flae_normalized ncs_full ncs_fractional
#>                  1.5      2.0           1.25
#>                  1.5      1.5           1.50
#>                  1.0      2.0           1.25
get_results(by_author, "credit")
#>   name flae_normalized full fractional
#>  KIM J        1.666667    2        1.5
#>  CHO M        1.000000    1        1.0
#>  LEE A        1.333333    2        1.5
```
