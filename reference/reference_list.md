# List the cited references of a bibliography with the papers citing each

`reference_list()` lists every distinct cited reference of the
bibliography, what identifies it (first author, year, first page, DOI),
and the number of papers that cite it: its local citations. It answers
which works the field cites most, and shows how each reference was read.
Each spelling is a row, so a work cited in several spellings is several
rows until
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
has given it one form.

## Usage

``` r
reference_list(
  data,
  n = 20,
  sep = ";",
  span = NULL,
  drop = NULL,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper. Or the table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  for a corpus read without its references: the same list, with a work
  cited twice in one paper counted once.

- n:

  How many references to return, the most cited first: a whole number of
  1 or more, or `Inf` or `"all"` for every one. Default 20.

- sep:

  The separator of the references of a paper. Default `";"`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` holding one table,
`get_results(x, "frequencies")`, with one row per distinct spelling of a
reference, the most cited first (then in the order of the alphabet):
`rank` (1 for the most cited; tied references share the lowest rank),
`name` (the reference as written), `first_author` (as written, such as
`TEDRE M.`), `year`, `page` (the first page, `NA` when not written),
`doi` (in capitals, `NA` when not written), `papers` (the papers citing
it) and `percent_papers` (of the papers with references). The printed
title counts the references shown, all of them and the citing papers.

Raises `scientometrics_bad_input` when `data` is not a data frame with
papers, when it has no `references` column or no reference in it, for an
`n` that is not a whole number of at least 1, and for a `sep` that is
not one non-empty string.

## Details

A reference is read as
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
reads it, and a paper that cites one spelling twice counts once. The
share of a reference is its papers over the papers that have references,
times 100.

## See also

[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
to give each work one form;
[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md).

## Examples

``` r
papers <- data_tidy(data.frame(
  references = c("TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)",
                 paste("TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020);",
                       "SAQR M., NETWORKS, PLOS ONE, 5, (2019), 10.1371/journal.pone.0001"),
                 NA),
  year = c(2022, 2023, 2024)
))
# Two papers have references: Tedre is cited by both (100%), Saqr by one.
cited <- reference_list(papers)
cited
#> Cited references: 2 of 2, cited by 2 papers
#>  rank                                                         name first_author
#>     1          TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)     TEDRE M.
#>     2 SAQR M., NETWORKS, PLOS ONE, 5, (2019), 10.1371/journal.p...      SAQR M.
#>  year page                       doi papers percent_papers
#>  2020    1                      <NA>      2            100
#>  2019 <NA> 10.1371/JOURNAL.PONE.0001      1             50
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
get_results(cited, "frequencies")
#>  rank                                                         name first_author
#>     1          TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)     TEDRE M.
#>     2 SAQR M., NETWORKS, PLOS ONE, 5, (2019), 10.1371/journal.p...      SAQR M.
#>  year page                       doi papers percent_papers
#>  2020    1                      <NA>      2            100
#>  2019 <NA> 10.1371/JOURNAL.PONE.0001      1             50
reference_list(papers, n = 1)
#> Cited references: 1 of 2, cited by 2 papers
#>  rank                                                name first_author year
#>     1 TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)     TEDRE M. 2020
#>  page doi papers percent_papers
#>     1  NA      2            100
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
```
