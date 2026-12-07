# Construct the historiograph of a field

A historiograph shows the works most cited by a corpus in order of
publication year, with the citations among the works.
`citation_historiograph()` selects the works with the highest local
citation score (LCS), the number of papers of the corpus that cite the
work. The tables are constructed by
[`bibnets::historiograph()`](https://rdrr.io/pkg/bibnets/man/historiograph.html)
from the matches of
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

By default, works outside the corpus are included. `outside = FALSE`
restricts the historiograph to the papers of the corpus.

## Usage

``` r
citation_historiograph(
  data,
  n = 20,
  min_lcs = 1,
  references = "references",
  sep = ";",
  strip_quotes = TRUE,
  id = NULL,
  by = c("doi", "title"),
  span = NULL,
  outside = TRUE,
  cited_span = NULL,
  fetch = FALSE,
  key = NULL,
  plot = FALSE,
  cited = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the cited references and the
  year (`PY`), and for the matching the first author (`AU`), title
  (`TI`) and DOI (`DI`).

- n:

  Number of works with a year, the most locally cited first; a positive
  integer, or `Inf` or `"all"` for all works. Default 20.

- min_lcs:

  Minimum LCS; a non-negative integer. Default 1. The value 0 includes
  the papers of the corpus without local citations.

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

- outside:

  Whether to include works outside the corpus. Default `TRUE`.

- cited_span:

  With `outside = TRUE`, first and last publication year of the works
  outside the corpus, such as `c(2000, 2026)`; `NA` leaves an end open.
  Works outside the corpus without a year are then excluded. Papers of
  the corpus are always included. Default `NULL`, all years.

- fetch:

  With `outside = TRUE`, whether to retrieve the references of the
  selected works outside the corpus from OpenAlex. Requires data read
  from OpenAlex, with the identifiers of the cited works in
  `references_raw`; see
  [`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md).
  Failed requests are repeated, with at most five attempts. Default
  `FALSE`.

- key:

  OpenAlex API key for `fetch = TRUE`. Default `NULL`, the key stored by
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md),
  if any.

- plot:

  Whether to draw the figure as well: `FALSE` (default) or `TRUE`.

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

## Value

A `scientometrics_result` with three tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the works
by year and the citations among them.

`get_results(x, "historiograph")`, one row per work, in descending order
of LCS:

- `id`: identifier of a paper of the corpus, or the identity of a work
  outside the corpus with the prefix `doi:`, `id:` or `work:`;

- `lcs`: local citation score;

- `in_data`: whether the work is a paper of the corpus;

- `gcs`, `year`, `title`, `journal`, `doi`: citations in the database,
  year, title, source and DOI, for columns present in the data; `NA`
  when unknown;

- `references_read`: with `fetch = TRUE`, whether the references of the
  work are known.

`get_results(x, "edges")`, one row per citation of a selected work:

- `from`, `to`: citing and cited work; the citing work can be any paper
  of the corpus;

- `year_from`, `year_to`: publication years of the two works.

`get_results(x, "matching")`, one row per matching rule, as in
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

## Identification of works

A reference matched to a paper of the corpus is that paper. A reference
that matches several papers is assigned to the paper with the first
identifier in alphabetical order. A work outside the corpus is
identified by the first available of:

1.  the DOI;

2.  the identifier that forms the reference, such as an OpenAlex code;

3.  the first author, year and first page, or the start of the title, as
    in
    [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

A reference without a DOI belongs to the work with a DOI when the
references with the same author, year and page state a single DOI. An
unmatched reference to the same work as references matched to one paper
is also assigned to that paper. When `by` excludes `"doi"`, unmatched
references with the DOI or identifier of a paper of the corpus are
excluded, with a message.

## Selection of works

Works with an LCS of at least `min_lcs` are ranked by LCS. Ties are
resolved by the order of the first citation in the data, or by the order
of the papers with `outside = FALSE`. The order of the rows can
therefore change the works selected at the last rank.

Works without a year appear in the table and are omitted from the
figure. The table contains the ranking up to the `n`-th work with a
year, and can therefore exceed `n` rows. With fewer than `n` dated
works, the table contains the first `n` works and all dated works.

## Assumptions

- The LCS depends on the coverage of the corpus and on the matching of
  references; see
  [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

- The references of works outside the corpus are unknown without
  `fetch = TRUE`. Citations among these works are then absent.

- A work counts once per citing paper, and citations of a paper by
  itself are excluded.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references or years; no reference; missing or repeated identifiers;
  `outside = TRUE` with a version of bibnets without this option;
  `fetch = TRUE` without OpenAlex identifiers;
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) without a
  dated work.

- Error `scientometrics_missing_package`: package bibnets not installed,
  or httr2 with `fetch = TRUE`.

- Warning `scientometrics_openalex_failed`: references of a work not
  retrieved from OpenAlex. The work has `references_read` `FALSE`.

- Warning `scientometrics_no_figure`: `plot = TRUE` without a dated
  work.

- Message: numbers of matched references, of works outside the corpus
  and of works without a year.

## See also

[`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md)
for the scores of every paper and author,
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
for the links,
[`bibnets::historiograph()`](https://rdrr.io/pkg/bibnets/man/historiograph.html).

## Examples

``` r
papers <- data.frame(
  SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
  AU = c("KIM J", "LEE A;KIM J", "CHO M"),
  TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
  PY = c(2018, 2020, 2021),
  CR = c("SMITH J., OLD WORK, (2001)",
         "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
         paste("KIM J., LEARNING NETWORKS, J A, (2018)",
               "LEE A., KIM J., MAPS OF SCIENCE, J B, (2020)", sep = "; "))
)
# Papers 1 and 2 are cited; paper 3 cites both and is kept only as a citer.
# The works outside the data need a bibnets that reads them.
if (requireNamespace("bibnets", quietly = TRUE) &&
    "outside" %in% names(formals(bibnets::historiograph))) {
  history <- citation_historiograph(papers, n = 5)
  print(history)
  edges <- get_results(history, "edges")
  print(edges)
}
#> citation_historiograph: 3 of 4 references (75.0%) point to a paper of the data: 0 by doi, 3 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 3 citations between papers
#> citation_historiograph: 1 of the 3 works kept are outside the data; 2 citations join two of the works kept; what a work outside the data cites is not known without `fetch = TRUE`
#> Historiograph: 3 works cited by 1 paper of the data or more, 4 citations of them
#>                        id lcs in_data year             title
#>          KIM J, 2018, J A   2    TRUE 2018 LEARNING NETWORKS
#>  work:SMITH|2001|TOLDWORK   1   FALSE 2001              <NA>
#>          LEE A, 2020, J B   1    TRUE 2020   MAPS OF SCIENCE
#> 
#> edges:
#>              from                       to year_from year_to
#>  KIM J, 2018, J A work:SMITH|2001|TOLDWORK      2018    2001
#>  LEE A, 2020, J B         KIM J, 2018, J A      2020    2018
#>  CHO M, 2021, J C         KIM J, 2018, J A      2021    2018
#>  CHO M, 2021, J C         LEE A, 2020, J B      2021    2020
#> 
#> matching:
#>   rule references percent_references own_paper several_papers
#>    doi          0                  0         0              0
#>  title          3                 75         0              0
#>   none          1                 25         0              0
#>              from                       to year_from year_to
#>  KIM J, 2018, J A work:SMITH|2001|TOLDWORK      2018    2001
#>  LEE A, 2020, J B         KIM J, 2018, J A      2020    2018
#>  CHO M, 2021, J C         KIM J, 2018, J A      2021    2018
#>  CHO M, 2021, J C         LEE A, 2020, J B      2021    2020
```
