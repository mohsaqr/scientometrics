# Compute the h-index and related indices of authors and sources

The h-index is the largest number \\(h\\) of papers with at least
\\(h\\) citations each. `author_hindex()` computes the h-index of each
author from the papers and citations in the data, with the g-, m- and
i10-index and the fractional h-index. `source_hindex()` computes the
same indices for sources, without the fractional h-index.

## Usage

``` r
author_hindex(
  data,
  n = 20,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  span = NULL,
  every = NULL,
  remove = NULL,
  gender = NULL,
  position = NULL,
  drop = NULL,
  plot = FALSE
)

source_hindex(
  data,
  n = 20,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  span = NULL,
  every = NULL,
  remove = NULL,
  gender = NULL,
  position = NULL,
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

  Number of authors or sources returned, highest h-index first; a
  positive integer, `Inf` or `"all"`. Default 20.

- sep:

  Separator between the values of one cell. Default `";"`.

- current_year:

  Last year \\(Y\\) of the m-index; an integer. Default: the current
  calendar year.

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

- gender:

  Gender of the authors returned; authors only. Genders are read from
  the `gender` column of
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).
  Default `NULL`, all authors.

  - `"female"`, `"male"`: women or men only;

  - `"compared"`: all authors, with a column `gender` and a table
    `gender`.

- position:

  Position on the byline of the papers included; authors only. Default
  `NULL`, all papers.

  - `"first"`, `"middle"`, `"last"`: multi-authored papers with the
    author in that position;

  - `"sole"`: single-authored papers;

  - `"lead"`: papers as first or sole author;

  - `"compared"`: all papers, with a table `position`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result`. With `every`, the tables have a first column
`period`.

`get_results(x, "hindex")`, one row per author or source, ordered by
`h_index`, `g_index`, `citations` and `name`:

- `name`: the author or source;

- `h_index`, `h_frac`, `g_index`, `m_index`, `i10_index`: the indices;
  `h_frac` for authors only. `m_index` is `NA` without `first_year` and
  for a first paper after `current_year`;

- `citations`, `papers`: total citations and number of papers;

- `first_year`: year of the first paper; `NA` when a paper has no year;

- `gender`: `"female"`, `"male"` or `"unassigned"`, with
  `gender = "compared"`.

`get_results(x, "gender")`, with `gender = "compared"`, one row per
gender, over all authors:

- `gender`, `authors`: gender and number of authors;

- `papers_per_author`, `citations_per_author`: means per author;

- `citations_per_paper`: sum of the citations divided by the sum of the
  papers of the authors;

- `mean_h_index`, `median_h_index`, `mean_h_frac`, `median_h_frac`: mean
  and median of the two indices.

`get_results(x, "position")`, with `position = "compared"`, one row per
author returned and position held (`"first"`, `"last"`, `"middle"`,
`"sole"`):

- `name`, `position`: author and position;

- `papers`, `citations`, `h_index`, `h_frac`, `i10_index`: the values
  over the papers in that position;

- `percent_papers`, `percent_citations`: percentage of the papers and
  citations of the author; `percent_citations` is `NA` without
  citations.

## Estimator

With the papers of an author or source sorted by decreasing citations
and \\(c_r\\) the citations of the paper of rank \\(r\\):

- `h_index`: \$\$h = \max \\{ r : c_r \ge r \\}.\$\$

- `g_index`, at most the number of papers: \$\$g = \max \left\\{ r :
  \sum\_{s=1}^{r} c_s \ge r^2 \right\\}.\$\$

- `m_index`: \\(h / (Y - t_1 + 1)\\), with \\(Y\\) the `current_year`
  and \\(t_1\\) the year of the first paper in the data.

- `i10_index`: number of papers with at least 10 citations.

- `h_frac`: the h-index of the citations of each paper divided by the
  number of authors.

## Interpretation

The indices cover the papers in the data only. In a corpus on one topic
they describe the impact within the topic, not over a career. All
authors of a paper receive the same citations in the h-, g-, m- and
i10-index; `position` restricts the indices to one position on the
byline.

## Assumptions

- Papers without a citation count are excluded.

- Authors and sources are identified by name, ignoring case; commas in
  author names are replaced by spaces.

- An author named twice on a paper counts once.

- Positions are informative where authors are ordered by contribution
  ([`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)).

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the functions return the stored table without computation;
`n` shortens the table. Arguments that change the analysis, such as
`span` or `position`, raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no name, citation
  or year column; no paper in `span`; `gender` or `position` for
  sources; `gender` without a `gender` column; no author of the `gender`
  or in the `position`.

- Message: number of entries excluded by `remove`, and the values not
  found; number of papers without one gender per author.

## See also

[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)
for the most cited papers;
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
for the positions on the byline;
[`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
for the order of names.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
  TC = c(10, 3, 5, 0),
  PY = c(2020, 2021, 2021, 2022)
)
# KIM J: papers cited 10, 5 and 3 times, so h = 3; first paper in 2020.
author_hindex(papers, current_year = 2026)
#> h-index of authors: 4 of 4
#>    name h_index h_frac g_index m_index i10_index citations papers first_year
#>   KIM J       3      2       3  0.4286         1        18      3       2020
#>   LEE A       2      1       2  0.2857         1        15      2       2020
#>  PARK S       1      1       1  0.1667         0         5      1       2021
#>   CHO M       0      0       0  0.0000         0         0      1       2022
source_hindex(papers, current_year = 2026)
#> h-index of sources: 2 of 2
#>       name h_index g_index m_index i10_index citations papers first_year
#>  JOURNAL A       2       3  0.2857         1        13      3       2020
#>  JOURNAL B       1       1  0.1667         0         5      1       2021
# The indices of each author on the papers they wrote as first author.
author_hindex(papers, position = "first", current_year = 2026)
#> h-index of authors, as first author: 2 of 2
#>   name h_index h_frac g_index m_index i10_index citations papers first_year
#>  KIM J       1      1       1  0.1429         1        10      1       2020
#>  LEE A       1      1       1  0.1667         0         5      1       2021
```
