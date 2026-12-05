# Count the papers that carry each combination of the most frequent entries

`keyword_combinations()` counts the papers that carry each combination
of the most frequent entries of a field: the keywords used together, the
countries that publish together. Where
[`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
crosses two fields and a network counts pairs, this counts whole sets,
so that three keywords used together on a paper are one combination, not
three pairs. [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
draws the result as bars over a matrix of dots (an UpSet plot; Lex et
al., 2014).

## Usage

``` r
keyword_combinations(
  data,
  n = 20,
  entries = 8,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  ...,
  plus = FALSE,
  drop = NULL,
  plot = FALSE
)

author_combinations(
  data,
  n = 20,
  entries = 8,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  plot = FALSE
)

country_combinations(
  data,
  n = 20,
  entries = 8,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  plot = FALSE
)

institution_combinations(
  data,
  n = 20,
  entries = 8,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame.

- n:

  How many combinations to return, most papers first: a whole number of
  1 or more, or `Inf` or `"all"` for every one. Default 20. Until 0.2.2
  this was `top`, and `n` was what `entries` is now.

- entries:

  How many of the most frequent entries are followed: a whole number of
  2 or more, or `Inf` or `"all"`. Default 8, the rows a figure of dots
  under the bars still reads well with.

- column:

  A column to count in place of the field's own. Default `NULL`.

- sep:

  The separator of the entries of a paper. Default `";"`.

- span:

  The years to count, the first and the last. Default `NULL`: all.

- remove:

  Values left out of the count, as in
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).
  Default `NULL`.

- ...:

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top` for `n`. A call that
  gives `top` is read as it was written: its `n`, if any, is the present
  `entries`. Any other argument is refused.

- plus:

  For keywords only: `TRUE` counts the Keywords Plus of the database in
  place of the authors' keywords. Default `FALSE`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. Its table, `get_results(x, "combinations")`
(or `as.data.frame(x)`), has one row per combination, most papers first:
`rank` (ties share the lowest rank), `combination` (the entries, joined
by `" + "`, most frequent first), `entries` (how many), `papers` and
`percent_papers` (of all the papers of `data`, with or without a
followed entry). `plot(x)` draws it.

Raises `scientometrics_bad_input` for a bad `data`, `entries` below 2, a
bad `n` or `sep`, no paper in `span`, and a field or column that is not
in the data.

## Details

The `entries` entries on most papers are followed. A paper's combination
is the set of followed entries it carries, whatever else it carries; a
paper with none of them is not counted. A combination of one entry is a
paper with that entry and none of the other followed ones. Each counted
paper is in exactly one combination, so `papers` adds to the papers with
a followed entry (before `n` cuts the table). Combinations are ranked by
their papers; among equals the smaller combination comes first, then the
one of the more frequent entries.

## References

Lex, A., Gehlenborg, N., Strobelt, H., Vuillemot, R., & Pfister, H.
(2014). UpSet: Visualization of intersecting sets. *IEEE Transactions on
Visualization and Computer Graphics*, 20(12), 1983-1992.
[doi:10.1109/TVCG.2014.2346248](https://doi.org/10.1109/TVCG.2014.2346248)

## See also

[`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
for two fields crossed,
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
and
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
for pairs,
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for single entries.

## Examples

``` r
papers <- data_tidy(data.frame(
  keywords = c("MOOC; Chatbot", "MOOC", "Chatbot; MOOC; Feedback", "Feedback", "MOOC; Chatbot"),
  year = 2019:2023
))
pairs <- keyword_combinations(papers)
pairs
#> Combinations of the 3 most frequent keywords: 4 of 4, in 5 papers
#>  rank               combination entries papers percent_papers
#>     1            MOOC + Chatbot       2      2             40
#>     2                      MOOC       1      1             20
#>     2                  Feedback       1      1             20
#>     2 MOOC + Chatbot + Feedback       3      1             20
# Following the two most frequent keywords only: paper 3 counts as MOOC + Chatbot.
keyword_combinations(papers, entries = 2)
#> Combinations of the 2 most frequent keywords: 2 of 2, in 4 papers
#>  rank    combination entries papers percent_papers
#>     1 MOOC + Chatbot       2      3             60
#>     2           MOOC       1      1             20
plot(pairs)
```
