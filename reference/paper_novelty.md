# Estimate the combinatorial novelty of papers

Combinatorial novelty is the rarity of the combinations of sources in
the reference list of a paper. `paper_novelty()` estimates the
commonness-based novelty of each paper, relative to the papers of the
same year in the corpus, with a summary by year.

## Usage

``` r
paper_novelty(
  data,
  method = c("commonness"),
  percentile = 0.1,
  id = NULL,
  sep = ";",
  span = NULL,
  pairs = c("sources", "references"),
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
  (`CR`) and a year (`PY`).

- method:

  Novelty indicator: `"commonness"`, the only value.

- percentile:

  Percentile of the commonness of the pairs of a paper, between 0
  (rarest pair) and 1. Default 0.1.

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

- pairs:

  Pairs of a paper: `"sources"` (default) or `"references"`; see
  Estimator.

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
and median novelty by year.

`get_results(x, "novelty")`, one row per paper with a year:

- `paper`, `year`: identifier and year;

- `sources`: number of distinct cited sources;

- `pairs`: number of pairs;

- `commonness`, `novelty`: percentile of the commonness and novelty;
  `NA` without pairs.

`get_results(x, "years")`, one row per year with papers:

- `year`, `papers`, `scored`: year, number of papers and of papers with
  a novelty;

- `mean_novelty`, `median_novelty`: mean and median; `NA` without
  values.

## Estimator

Among the papers of one year, let \\(N\_{ij}\\) be the number of pairs
of sources \\(i\\) and \\(j\\), \\(N_i\\) the number of pairs with
source \\(i\\), and \\(N\\) the number of all pairs. The commonness of a
pair is \$\$C\_{ij} = \frac{N\_{ij} N}{N_i N_j}.\$\$ The commonness
\\(C\\) of a paper is the 10th percentile (`percentile`) of the
commonness of its pairs, with interpolation (type 7 of
[`stats::quantile()`](https://rdrr.io/r/stats/quantile.html)). The
novelty is \\(-\ln C\\), with the natural logarithm.

The argument `pairs` defines the pairs of a paper:

- `"sources"`: each pair of distinct cited sources counts once. Papers
  with fewer than two sources have no novelty.

- `"references"`: each pair of references counts. Sources with \\(r_i\\)
  and \\(r_j\\) references form \\(r_i r_j\\) pairs, and a source with
  \\(r_i\\) references forms \\(r_i (r_i - 1)/2\\) pairs with itself,
  which count once in \\(N_i\\).

## Interpretation

Higher values indicate rarer combinations. A novelty of 0 corresponds to
a commonness of 1, the product of the marginal proportions. This is not
the expected value under random pairing. With `pairs = "sources"`,
random pairing gives a commonness of \\(N / (2N - 1)\\), close to 1/2,
and a novelty close to \\(\ln 2\\) = 0.69. With `pairs = "references"`,
the random value differs between pairs. Values are comparable within a
year; between years, this reference value has to be considered.

Two sources that occur only with each other in a year have a commonness
of \\(N\\), and a paper with only such pairs has a novelty of \\(-\ln
N\\), about -10 for 20,000 pairs. Misread sources produce such pairs.
The median of a year is less affected than the mean.

## Assumptions

- Pairs are those of the corpus, not of a whole database. A combination
  that is common elsewhere can be rare in the corpus.

- All sources are included, whatever their number of citations.

- Sources are read from the text of the references and identified as in
  [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
  with `field = "source"`: capitals, punctuation and a leading `The` are
  ignored. References without a readable source, such as most books and
  reports, are excluded.

- A reference without volume and pages has a source only if another
  reference names the same source with these numbers.

- A reference repeated in one paper counts once. Errors in the
  separation of reference lists affect the pairs; see
  [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md).

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no references or
  years in the data; an infinite or fractional year; no reference with a
  readable source in a paper with a year; missing or repeated
  identifiers.

- Error `scientometrics_too_large` (also `scientometrics_bad_input`):
  pairs of one year that exceed the free memory.

- Message: numbers of references with a readable source and of papers
  with a novelty.

## See also

[`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md)
for the disruption index;
[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
for the sources cited.

## Examples

``` r
# P1 cites journals A, B and C; P2 cites A and B; P3 cites A and D.
# The year makes N = 5 pairs; A is in 4 of them, B in 3, C in 2, D in 1.
papers <- data.frame(
  id = c("P1", "P2", "P3"),
  year = 2020,
  references = c(
    paste("Lee A., T1, J A, 1, pp. 1-9, (2001)", "Kim J., T2, J B, 2, pp. 3-4, (2005)",
          "Park S., T3, J C, 3, pp. 5-6, (2008)", sep = "; "),
    "Lee A., T1, J A, 1, pp. 1-9, (2001); Kim J., T2, J B, 2, pp. 3-4, (2005)",
    "Lee A., T1, J A, 1, pp. 1-9, (2001); Cho M., T4, J D, 4, pp. 7-8, (2010)"
  )
)
x <- paper_novelty(papers)
#> paper_novelty: 7 of 7 references name a source that can be read; the others are left out
#> paper_novelty: 3 of 3 papers with a year have pairs and a novelty
# P3's one pair, A and D: commonness 1 x 5 / (4 x 1) = 1.25.
get_results(x, "novelty")
#>  paper year sources pairs commonness    novelty
#>     P1 2020       3     3  0.6666667  0.4054651
#>     P2 2020       2     1  0.8333333  0.1823216
#>     P3 2020       2     1  1.2500000 -0.2231436
get_results(x, "years")
#>  year papers scored mean_novelty median_novelty
#>  2020      3      3    0.1215477      0.1823216
median_pair <- paper_novelty(papers, percentile = 0.5)
#> paper_novelty: 7 of 7 references name a source that can be read; the others are left out
#> paper_novelty: 3 of 3 papers with a year have pairs and a novelty
get_results(median_pair, "novelty")
#>  paper year sources pairs commonness    novelty
#>     P1 2020       3     3  0.8333333  0.1823216
#>     P2 2020       2     1  0.8333333  0.1823216
#>     P3 2020       2     1  1.2500000 -0.2231436
```
