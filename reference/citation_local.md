# Count how often each paper and each author is cited by the other papers of the data

`citation_local()` counts how often each paper of the data is cited by
the other papers of the data, its local citation score (LCS), and sets
it beside its global citation score (GCS, the citations the database
counts from everywhere). It answers which papers matter within the
collection itself, not only in the whole literature: a paper with many
global and few local citations is cited mostly from outside the field
the data covers (Garfield, 2004). It returns what
[`bibliometrix::localCitations()`](https://rdrr.io/pkg/bibliometrix/man/localCitations.html)
returns, per paper and per author (Aria & Cuccurullo, 2017). The scores
are computed by
[`bibnets::local_citations()`](https://rdrr.io/pkg/bibnets/man/local_citations.html),
on the links that
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
finds.

## Usage

``` r
citation_local(
  data,
  references = "references",
  sep = ";",
  strip_quotes = TRUE,
  id = NULL,
  by = c("doi", "title"),
  span = NULL,
  n = 20,
  cited = NULL,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A data frame of papers, one row per paper: the cited references
  (`references` or `CR`), and for the rules the first authors (`AU`),
  years (`PY`), titles (`TI`) and DOIs (`DI`) of the papers. A rule
  whose columns are missing matches nothing.

- references:

  The column of the cited references: one string. Default `"references"`
  (`CR` in a bibliometrix data frame).

- sep:

  The separator between the values of one cell. Default `";"`.

- strip_quotes:

  Whether quote characters at the two ends of each reference are
  removed, as bibnets does: `TRUE` (default) or `FALSE`.

- id:

  The column that identifies the papers in the result. Default `NULL`:
  the column `id` when the data has one, else `SR` (a bibliometrix data
  frame), else the row number. Its values must be present and distinct.

- by:

  The rules, in the order they are tried: `"doi"`, `"title"` or both,
  each once. Default `c("doi", "title")`. `by = "title"` is the rule of
  bibliometrix alone, with the differences of the details.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id` (see
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)).
  The references of a paper without a year are not in the table. Default
  `NULL`: the references are in `data`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with three tables.

`get_results(x, "local_citations")` (also `as.data.frame(x)`) holds the
first `n` rows of the table of
[`bibnets::local_citations()`](https://rdrr.io/pkg/bibnets/man/local_citations.html)
as bibnets returns it: one row per paper, most locally cited first, ties
in the order of the data. Its columns are `id` (the identifier of the
paper, see `id`) and `lcs`, then those the data allows: `gcs` (the `TC`
of the data), `year` (`PY`), `title` (`TI`), `journal` (`SO`) and `doi`
(`DI`).

`get_results(x, "authors")` has one row per author (`AU`, as written),
most local citations first, then most papers, then by name: `author`,
`papers` (the author's papers in the data) and `local_citations` (the
sum of the LCS of those papers).

`get_results(x, "matching")` counts the references by matching rule, as
in
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).
`plot(x)` draws one bar for each paper of the table, and
`plot(x, n = 5)` the first five.

Raises `scientometrics_bad_input` for a bad `data`, `by`, `id`,
`references`, `strip_quotes`, `sep` or `n`, and
`scientometrics_missing_package` when bibnets is not installed.
`plot(x)` raises `scientometrics_bad_input` when no paper of the data is
cited by another.

## Details

bibnets needs references that use the identifiers of the papers. Scopus
writes them as text, so each reference is first matched to the paper it
cites by the rules of `by` (see
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md));
the papers are then handed to bibnets with, as references, the
identifiers of the papers they cite, each once: a paper citing a work in
two spellings cites it once, and a paper does not cite itself.
`references`, `sep`, `strip_quotes` and `id` are the arguments of
bibnets, with its names and defaults, and say how the data is read.

The LCS of a paper \\(i\\) is the number of distinct papers \\(j \ne
i\\) of the data with a reference matched to \\(i\\). The LCS of an
author is the sum of the LCS of the author's papers, as in bibliometrix
(full counting): a paper with three authors adds its score to each.

## References

Garfield, E. (2004). Historiographic mapping of knowledge domains
literature. *Journal of Information Science*, 30(2), 119-145.
[doi:10.1177/0165551504042802](https://doi.org/10.1177/0165551504042802)

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

## See also

[`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)
for the citations among the most locally cited papers,
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
for the links themselves,
[`bibnets::local_citations()`](https://rdrr.io/pkg/bibnets/man/local_citations.html).

## Examples

``` r
papers <- data.frame(
  SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
  AU = c("KIM J", "LEE A;KIM J", "CHO M"),
  TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
  PY = c(2018, 2020, 2021),
  TC = c(12, 5, 0),
  CR = c("SMITH J., OLD WORK, (2001)",
         "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
         "KIM J., LEARNING NETWORKS, J A, (2018); LEE A., KIM J., MAPS OF SCIENCE, J B, (2020)")
)
# Paper 1 is cited by papers 2 and 3 (LCS 2), paper 2 by paper 3 (LCS 1).
if (requireNamespace("bibnets", quietly = TRUE)) {
  scores <- citation_local(papers)
  print(scores)
  authors <- get_results(scores, "authors")
  print(authors)
}
#> citation_local: 3 of 4 references (75.0%) point to a paper of the data: 0 by doi, 3 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 3 citations between papers
#> Local citations: 2 of 3 papers are cited by another paper of the data
#>                id lcs gcs year             title
#>  KIM J, 2018, J A   2  12 2018 LEARNING NETWORKS
#>  LEE A, 2020, J B   1   5 2020   MAPS OF SCIENCE
#>  CHO M, 2021, J C   0   0 2021           A STUDY
#> 
#> authors:
#>  author papers local_citations
#>   KIM J      2               3
#>   LEE A      1               1
#>   CHO M      1               0
#> 
#> matching:
#>   rule references percent_references own_paper several_papers
#>    doi          0                  0         0              0
#>  title          3                 75         0              0
#>   none          1                 25         0              0
#>  author papers local_citations
#>   KIM J      2               3
#>   LEE A      1               1
#>   CHO M      1               0
```
