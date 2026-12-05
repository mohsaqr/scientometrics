# Measure how often authors lead the multi-authored papers they write

`author_dominance()` gives, for the most productive authors who lead at
least one multi-authored paper, the share of their multi-authored papers
on which they are the first author. It answers "who leads the teams they
work in, and who mostly joins them?". The table is that of
[`bibliometrix::dominance()`](https://rdrr.io/pkg/bibliometrix/man/dominance.html)
(Aria & Cuccurullo, 2017).

The dominance factor of Kumar and Kumar (2008) is the number of
multi-authored papers the author writes as first author over the number
of multi-authored papers the author writes. Authors are counted as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
counts them. Only authors who are first author of at least one
multi-authored paper are kept; the `n` of them with most papers are
shown (equal counts in alphabetical order), ordered by dominance factor.

## Usage

``` r
author_dominance(
  data,
  n = 20,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with an `authors` (`AU`) column in
  byline order.

- n:

  How many authors, those with most papers: a whole number of 1 or more,
  or `Inf` or `"all"` for every one. Default 20.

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

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. Its table
`get_results(x, "dominance_factor")` (also `as.data.frame(x)`) has one
row per author, highest dominance factor first: `author`,
`dominance_factor` (`first_authored / multi_authored`, from 0 to 1),
`papers` (all the author's papers), `single_authored`, `multi_authored`
(`papers - single_authored`), `first_authored` (multi-authored papers as
first author), `rank_papers` (by `papers`, among the authors shown) and
`rank_dominance` (by `dominance_factor`; ties share the lowest rank).
With `every`, a first column `period`. Unlike bibliometrix, a paper
without authors does not turn the single-authored counts into `NA`.

Raises `scientometrics_bad_input` when `data` is not a data frame with
rows, has no `authors` (`AU`) column, or `n`, `sep`, `span` or `every`
is not valid.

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

Kumar, S., & Kumar, S. (2008). Collaboration in research productivity in
oil seed research institutes of India. In *Proceedings of the Fourth
International Conference on Webometrics, Informetrics and
Scientometrics*.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the authors' papers;
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)
for team sizes;
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md).

## Examples

``` r
# KIM J leads two of three multi-authored papers, LEE A two of three.
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J;CHO M", "LEE A;KIM J", "KIM J", "LEE A;CHO M")
)
author_dominance(papers)
#> Dominance factor of the 2 first authors with most papers
#>  author dominance_factor papers single_authored multi_authored first_authored
#>   KIM J           0.6667      4               1              3              2
#>   LEE A           0.6667      3               0              3              2
#>  rank_papers rank_dominance
#>            1              1
#>            2              1
author_dominance(papers, n = 1)
#> Dominance factor of the 1 first authors with most papers
#>  author dominance_factor papers single_authored multi_authored first_authored
#>   KIM J           0.6667      4               1              3              2
#>  rank_papers rank_dominance
#>            1              1
```
