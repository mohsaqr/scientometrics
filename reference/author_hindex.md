# Compute the h-, g-, m- and i10-index of each author or source

`author_hindex()` gives the citation indices of every author or source
in the corpus, from the citations of its papers in the data. It answers
which authors or sources combine many papers with many citations, rather
than a few highly cited papers or many uncited ones. The values are
those of
[`bibliometrix::Hindex()`](https://rdrr.io/pkg/bibliometrix/man/Hindex.html),
with the fractional h-index and the i10-index added.

Each entry's papers are sorted by citations, most first; the \\(r\\)-th
of them has \\(c_r\\) citations.

- `h_index`: the largest \\(h\\) with \\(c_h \ge h\\), that is \\(h\\)
  papers cited at least \\(h\\) times each (Hirsch, 2005).

- `g_index`: the largest \\(g\\) whose \\(g\\) most cited papers have at
  least \\(g^2\\) citations together, \\(\sum\_{r \le g} c_r \ge g^2\\),
  with \\(g\\) not above the number of papers (Egghe, 2006).

- `m_index`: \\(h\\) divided by the years from the first paper to
  `current_year`, both counted (Hirsch, 2005):
  `h_index / (current_year - first_year + 1)`.

- `h_frac`, for authors: the h-index of the citations of each paper
  divided by its number of authors (Koltun & Hafner, 2021).

- `i10_index`: the number of papers with ten citations or more.

Papers without a citation count are left out, without a message. Author
names are read as bibliometrix reads them here (commas and repeated
spaces made one space). Unlike bibliometrix, an author or source whose
papers have no citations is kept, with an index of 0, and a missing name
is not an entry. All indices count the papers in the data: on an export
about one topic they are indices within the topic, not of a career, and
`m_index` counts from the first paper in the data.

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- n:

  How many entries to return, most papers first: a whole number of 1 or
  more, or `Inf` or `"all"` for every one. Default 20. What is asked for
  is what the result holds, what printing shows and what the figures
  draw. For
  [`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
  which describes the corpus and ranks nothing, `n` is how many rows of
  a table are shown.

- sep:

  The separator between the values of one cell. Default `";"`.

- current_year:

  The year the m-index is counted to: one whole number. Default: the
  current year, as bibliometrix does. Set it to make the result
  reproducible.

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

  Values left out of the count: the search terms of the study
  (`learning analytics` in a study of learning analytics) or words too
  general to say anything. A character vector, or a data frame or file
  whose first column holds them. Only a whole value is left out, never
  part of one; capitals and spacing are overlooked. The data is not
  changed, and a message counts what was left out. Default `NULL`:
  nothing.

- gender:

  For authors. `"female"` or `"male"`: the table of the women or the men
  alone. `"compared"`: the table of all with a `gender` column, and a
  further table, `get_results(x, "gender")`, that sets women, men and
  the authors left unassigned side by side, over all authors and not
  only the first `n`: `authors`, `papers_per_author`,
  `citations_per_author`, `citations_per_paper`, and the mean and median
  of `h_index` and `h_frac`. The genders are read from the `gender` of
  the data, which
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  adds. Default `NULL`.

- position:

  For authors: the place on the byline the papers are counted at.
  `"first"`, `"last"`, `"middle"`: the indices of an author on the
  papers with two authors or more where the author stands there.
  `"sole"`: on the papers the author wrote alone. `"lead"`: as the first
  or the only author. `"compared"`: the indices on all papers, with a
  further table, `get_results(x, "position")`, that gives, for each
  author shown and each of the four places (`"first"`, `"last"`,
  `"middle"`, `"sole"`) the author holds, `papers`, `citations`,
  `h_index`, `h_frac`, `i10_index`, `percent_papers` and
  `percent_citations` (the share of the author's papers and citations
  that come from that place; `NA` for an author without citations). The
  indices of all papers are the same for every author of a paper,
  whoever led it; this argument is how to tell them apart. In a field
  that lists authors alphabetically the place says nothing
  ([`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)).
  Default `NULL`: all papers.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. `get_results(x, "hindex")` has one row per
author or source, the first `n`, highest `h_index` first (then
`g_index`, `citations`, `name`): `name`, `h_index`, for authors
`h_frac`, then `g_index`, `m_index`, `i10_index`, `citations` (the sum
over the entry's papers), `papers` and `first_year` (`NA`, and so
`m_index`, when a paper of the entry has no year). With
`gender = "compared"` it has a further column `gender` and a table
`"gender"`; with `position = "compared"` a table `"position"` (see the
arguments). With `every`, the tables are stacked under a first column
`period`.

Raises `scientometrics_bad_input` when `data` is not a data frame, `TC`,
`PY` or the name column is missing, `n` or `current_year` is not a whole
number, `sep` is not one string, `gender` or `position` is given for
sources or is not one of its values, `gender` is given and the data has
no `gender` column, or no author holds the `position` asked for.

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Hirsch, J. E. (2005). An index to quantify an individual's scientific
research output. *Proceedings of the National Academy of Sciences*,
102(46), 16569-16572.
[doi:10.1073/pnas.0507655102](https://doi.org/10.1073/pnas.0507655102)

Egghe, L. (2006). Theory and practise of the g-index. *Scientometrics*,
69(1), 131-152.
[doi:10.1007/s11192-006-0144-7](https://doi.org/10.1007/s11192-006-0144-7)

Koltun, V., & Hafner, D. (2021). The h-index is no longer an effective
correlate of scientific reputation. *PLOS ONE*, 16(6), e0253397.
[doi:10.1371/journal.pone.0253397](https://doi.org/10.1371/journal.pone.0253397)

## See also

[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)
for the most cited papers,
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the papers per author or source,
[`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
for whether author order carries meaning in the field.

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
