# Estimate local citation scores of papers and authors

The local citation score (LCS) of a paper is the number of papers of the
corpus that cite the paper. `citation_local()` gives the LCS of papers
and authors and the global citation score (GCS), the number of citations
in the database. The scores are computed by
[`bibnets::local_citations()`](https://rdrr.io/pkg/bibnets/man/local_citations.html)
from the matches of
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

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

  A bibliography, one row per paper, with the cited references
  (`references` or `CR`) and the fields compared: DOI (`DI`), first
  author (`AU`), year (`PY`) and title (`TI`); for references without a
  title also source, volume and pages. A rule without its fields matches
  no reference.

- references:

  Column of the cited references. Default `"references"`, which also
  finds the column `CR`.

- sep:

  Separator between the values of one cell. Default `";"`.

- strip_quotes:

  Whether to remove quotation marks at both ends of a reference. Default
  `TRUE`.

- id:

  Column of paper identifiers in the result, with unique values. Default
  `NULL`: `id`, `SR` or the row number, the first available.

- by:

  Matching rules in the order of application: `"doi"`, `"title"` or
  both. Default `c("doi", "title")`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- n:

  Number of papers returned and drawn, the most locally cited first; a
  positive integer, or `Inf` or `"all"` for all papers. Default 20. The
  scores of authors include all papers for every `n`.

- cited:

  Cited references stored apart from the papers: a table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  created with `id` and matched to the column `id` of `data`, which then
  contains no references. The table excludes papers without a year and
  contains a work repeated in one paper once. Default `NULL`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with three tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the local
citation scores as bars.

`get_results(x, "local_citations")`, one row for each of the `n` papers
with the highest LCS, with ties in the order of the data:

- `id`: identifier of the paper;

- `lcs`, `gcs`: local and global citation score;

- `year`, `title`, `journal`, `doi`: year, title, source and DOI.

Columns absent from the data are omitted.

`get_results(x, "authors")`, one row per author, in descending order of
LCS:

- `author`: author;

- `papers`: number of papers in the corpus;

- `local_citations`: LCS of the author.

`get_results(x, "matching")`, one row per matching rule, as in
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

## Estimator

The LCS of paper \\(i\\) is the number of distinct papers \\(j \ne i\\)
with a reference matched to \\(i\\). The LCS of an author is the sum
over the papers of the author, with full counting: every author of a
paper receives the whole score.

## Interpretation

The LCS measures citation within the corpus and the GCS citation in the
whole database. A paper with a high GCS and a low LCS is cited mainly
from outside the corpus.

## Assumptions

- The scores depend on the coverage of the corpus and on the matching of
  references; see
  [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

- Authors are identified by name. Names that differ only in capitals or
  spacing are one author.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or authors; no reference; missing or repeated identifiers;
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a corpus
  without local citations.

- Error `scientometrics_missing_package`: package bibnets not installed.

- Warning `scientometrics_no_figure`: `plot = TRUE` for a corpus without
  local citations.

- Message: numbers of references by matching rule.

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
