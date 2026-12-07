# Count the combinations of the most frequent entries of a field

`keyword_combinations()` classifies each paper by the exact combination
of the most frequent keywords and counts the papers with each
combination. Three keywords on one paper form one combination, whereas a
network counts three pairs. The companion functions apply the same
classification to authors, countries and institutions.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws an UpSet
plot.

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

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- n:

  Number of combinations returned, most papers first; a positive
  integer, `Inf` or `"all"`. Default 20.

- entries:

  Number of most frequent entries classified; an integer of at least 2,
  `Inf` or `"all"`. Default 8.

- column:

  Column analysed in place of the column of the field. The values are
  split at `sep`, and white space, full stops and commas are replaced by
  spaces. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Values excluded from the counts, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- ...:

  The earlier argument name `top` for `n`, accepted with a warning. In a
  call with `top`, `n` is read as `entries`. Other arguments raise an
  error.

- plus:

  Whether to analyse Keywords Plus in place of the author keywords;
  keywords only. Default `FALSE`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table.

`get_results(x, "combinations")`, one row per combination, most papers
first, ties by the smaller number of entries:

- `rank`: rank by `papers`; ties share the lowest rank;

- `combination`: the entries, most frequent first, joined by `" + "`;

- `entries`: number of entries in the combination;

- `papers`, `percent_papers`: number of papers, and percentage of all
  papers in the data.

## Classification

The combination of a paper is the set of its entries among the `entries`
most frequent of the field; other entries are ignored. A combination of
one entry contains the papers with that entry and none of the other
frequent entries. Each paper belongs to one combination at most, and
papers without a frequent entry are excluded. Entries are counted as in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).

## Interpretation

The numbers of papers of all combinations sum to the number of papers
with at least one frequent entry. The number of papers of a combination
is smaller than the number of papers with the same entries together when
some of these papers contain a further frequent entry. The combinations
depend on `entries`.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for the
  field; no paper in `span`.

- Warning `scientometrics_renamed`: use of `top`.

- Message: number of entries excluded by `remove`, and the values not
  found.

## See also

[`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
for two fields;
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
and
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
for pairs of entries;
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
