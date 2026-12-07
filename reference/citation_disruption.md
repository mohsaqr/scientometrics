# Estimate the disruption index of papers

Disruption is the degree to which later papers cite a paper without the
works it cites. `citation_disruption()` estimates the CD index with unit
weights, \\(D\\), for each paper of a corpus, with two variants and a
summary by year. Citing papers are the papers of the corpus.

## Usage

``` r
citation_disruption(
  data,
  window = 5,
  shared = 5,
  min_citations = 1,
  by = c("doi", "title"),
  identity = c("work", "text"),
  id = NULL,
  sep = ";",
  span = NULL,
  cores = 1,
  min_references = 1,
  shared_variant = c("threshold", "crossdi"),
  cited = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with cited references
  (`CR`) and a year (`PY`). Authors (`AU`), titles (`TI`) and DOIs
  (`DI`) are used to match references to papers.

- window:

  Number of years after publication in which citing papers are counted;
  a positive integer. Default 5.

- shared:

  Minimum number of common references \\(l\\) for `disruption_shared`; a
  positive integer. Default 5.

- min_citations:

  Minimum number of papers in the window that cite the focal paper; a
  non-negative integer. Default 1. With 0, an uncited paper with cited
  references has an index of 0.

- by:

  Matching rules in the order of application: `"doi"`, `"title"` or
  both. Default `c("doi", "title")`.

- identity:

  Identification of cited works outside the corpus: `"work"` (default),
  by first author, year and first page, or `"text"`, by the full
  reference; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

- id:

  Column of paper identifiers in the result, with unique values. Default
  `NULL`: `id`, `SR` or the row number, the first available.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- cores:

  Number of parallel processes; a positive integer. Default 1. The
  result does not depend on `cores`.

- min_references:

  Minimum number of distinct works cited by the focal paper; a positive
  integer. Default 1.

- shared_variant:

  Variant of `disruption_shared`: `"threshold"` (default) or
  `"crossdi"`; see Estimator.

- cited:

  Table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  with an `id`, for papers read without references; matched to `data` by
  `id`. Default `NULL`, the references in `data`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20; tables of up to 50 rows are printed in full. The
  estimates and the returned tables do not depend on `n`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the mean
and median index by year, for years with a complete window.

`get_results(x, "disruption")`, one row per paper with a year:

- `paper`, `year`: identifier and year;

- `references`: number of distinct works cited;

- `citations`: number of citing papers in the window, \\(n_i + n_j\\);

- `n_i`, `n_j`, `n_k`: counts defined above;

- `disruption`, `disruption_nok`, `disruption_shared`: the index and its
  variants; `NA` below `min_citations` or `min_references`, or with a
  denominator of 0;

- `window_complete`: whether all years of the window are in the corpus
  and contain papers with references.

`get_results(x, "years")`, one row per year with papers:

- `year`, `papers`, `with_references`: year, number of papers and of
  papers with references;

- `scored`: number of papers with a `disruption`;

- `mean_disruption`, `median_disruption`, `mean_disruption_nok`: means
  and median; `NA` without values;

- `percent_disruptive`, `percent_consolidating`: percentages of `scored`
  with an index above and below 0;

- `window_complete`: whether the window is complete for the year.

## Estimator

For a focal paper of year \\(t\\), the citing papers are the papers of
the corpus of years \\(t + 1\\) to \\(t + w\\), with \\(w\\) the
`window`. Of these, \\(n_i\\) cite the focal paper and none of its
references, \\(n_j\\) cite the focal paper and at least one of its
references, and \\(n_k\\) cite at least one of its references without
the focal paper: \$\$D = \frac{n_i - n_j}{n_i + n_j + n_k}.\$\$

The column `disruption_nok` is the variant without \\(n_k\\), \\((n_i -
n_j) / (n_i + n_j)\\).

The column `disruption_shared` requires at least \\(l\\) common
references (`shared`), in one of two variants (`shared_variant`):

- `"threshold"`: the threshold applies to all three counts. Papers that
  cite the focal paper and fewer than \\(l\\) of its references count in
  \\(n_i\\); papers that cite only references count in \\(n_k\\) with at
  least \\(l\\) of them. This variant differs from the published DI5.

- `"crossdi"`: the published index. The threshold applies to \\(n_j\\)
  only. Papers that cite the focal paper and 1 to \\(l - 1\\) of its
  references are excluded.

Both variants equal \\(D\\) for `shared = 1`.

## Interpretation

\\(D\\) ranges from -1 to 1. Positive values indicate displacement of
the cited works (disruption), negative values citation together with
them (consolidation). A large \\(n_k\\) gives values near 0 for most
papers; `disruption_nok` is unaffected.

Values based on few citing papers or references are unreliable. Recent
studies require at least 10 of each; `min_citations` and
`min_references` set these minima.

## Assumptions

- Citing papers outside the corpus are unobserved and missing from all
  three counts. The direction of the resulting bias is unknown.

- Papers without references have no index. Such papers produce most of
  the values of 1 in other data.

- Citing papers of the same year as the focal paper are excluded,
  because their order is unknown.

- Years without papers, or without papers with references, contribute no
  citing papers. The column `window_complete` marks papers whose window
  extends beyond the last year or contains such a year.

## Citation links

- A reference matched to one paper of the corpus by
  [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
  is a citation of that paper. Other references are works outside the
  corpus, identified by `identity`.

- A reference with equally good matches to several papers counts as a
  work outside the corpus.

- An unmatched variant of a matched reference, with the same key, counts
  as a citation of the same paper, unless it states a different DOI or
  the key is matched to several papers. A paper cited only in unmatched
  variants counts as a work outside the corpus in these references.

- A reference of a paper to itself is a data error and is excluded.

- Errors in the separation of reference lists affect the links; see
  [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md).

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no references or
  years in the data; no paper with both; an infinite or fractional year;
  no reference that identifies a work; missing or repeated identifiers.

- Message: numbers of papers with references, with an index and with a
  complete window; years without references; numbers of references with
  several matches, of references of a paper to itself, and of citations
  added from variants.

## See also

[`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md)
for unusual combinations of cited sources;
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
and
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
for the citation graph.

## Examples

``` r
# Paper F (2000) cites A. Two later papers cite F alone (n_i = 2), one
# cites F and A (n_j = 1), one cites A alone (n_k = 1): D = (2 - 1) / 4.
f_ref <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
a_ref <- "Smith A., Old work, J X, 1, pp. 1-9, (1990)"
papers <- data.frame(
  id = c("F", "P1", "P2", "P3", "P4"),
  authors = c("Focal A.", "One B.", "Two C.", "Three D.", "Four E."),
  title = c("A focal study", "One", "Two", "Three", "Four"),
  year = c(2000, 2001, 2002, 2003, 2004),
  references = c(a_ref, f_ref, f_ref, paste(f_ref, a_ref, sep = "; "), a_ref)
)
result <- citation_disruption(papers, shared = 1)
#> disruption_index: 3 of 6 references (50.0%) point to a paper of the data: 0 by doi, 3 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 3 citations between papers
#> citation_disruption: 5 papers with a year, 5 with references, 1 with a disruption (at least 1 references and 1 citations in 5 years); 0 of them with a complete window (up to 1999)
get_results(result, "disruption")
#>  paper year references citations n_i n_j n_k disruption disruption_nok
#>      F 2000          1         3   2   1   1       0.25      0.3333333
#>     P1 2001          1         0   0   0   2         NA             NA
#>     P2 2002          1         0   0   0   1         NA             NA
#>     P3 2003          2         0   0   0   1         NA             NA
#>     P4 2004          1         0   0   0   0         NA             NA
#>  disruption_shared window_complete
#>               0.25           FALSE
#>                 NA           FALSE
#>                 NA           FALSE
#>                 NA           FALSE
#>                 NA           FALSE
get_results(result, "years")
#>  year papers with_references scored mean_disruption median_disruption
#>  2000      1               1      1            0.25              0.25
#>  2001      1               1      0              NA                NA
#>  2002      1               1      0              NA                NA
#>  2003      1               1      0              NA                NA
#>  2004      1               1      0              NA                NA
#>  percent_disruptive percent_consolidating mean_disruption_nok window_complete
#>                 100                     0           0.3333333           FALSE
#>                  NA                    NA                  NA           FALSE
#>                  NA                    NA                  NA           FALSE
#>                  NA                    NA                  NA           FALSE
#>                  NA                    NA                  NA           FALSE
```
