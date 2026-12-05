# Divide each paper's citations by the mean of the papers of its year in the data

`citation_normalised()` divides the citations of each paper by the mean
citations of the papers of the same year in the data, and sums the ratio
up for each author, source or country. It answers which papers, authors,
sources or countries are cited more than the papers of their years in
this corpus. It is
[`bibliometrix::normalizeCitationScore()`](https://rdrr.io/pkg/bibliometrix/man/normalizeCitationScore.html)
with `impact.measure = "global"` (its `NGCS` and `MNGCS`).

This is a normalisation WITHIN THE DATA. The reference set is the papers
of the same year in the export at hand, not the papers of the same
field, year and document type in a citation database: it is not the
field normalised MNCS of Waltman et al. (2011) or of the CWTS Leiden
Ranking, and the two must not be compared. The columns say so in their
names (`ncs_within_data`, `mean_ncs_within_data`).

## Usage

``` r
citation_normalised(
  data,
  by = c("papers", "authors", "sources", "countries"),
  n = 20,
  min_papers = 1,
  counting = c("flae_normalized", "full", "fractional", "harmonic_parabolic", "first",
    "last", "harmonic", "position_weighted"),
  order_by = c("total", "mean"),
  position_weights = NULL,
  citations = "TC",
  column = NULL,
  sep = ";",
  span = NULL,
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

- by:

  What the ratios are given for: `"papers"` (default), `"authors"`,
  `"sources"` or `"countries"`.

- n:

  How many rows to return, in the order of `order_by` (for papers, the
  highest ratio first): a whole number of 1 or more, or `Inf` or `"all"`
  for every one. Default 20.

- min_papers:

  The fewest papers an author, source or country is shown with: one
  whole number, 1 or more. Default 1: all. Not used for `"papers"`.

- counting:

  For authors: the credit an author takes for a paper when the citations
  are added up. `"flae_normalized"` (default): the
  first-last-author-emphasis of Tscharntke et al. (2007), the first
  author 1, the last author one half and each author between them `1/n`,
  divided by their sum so that a paper is given away once (the division
  is an adaptation, not the published scoring). `"full"`: the whole
  paper to each author. `"fractional"`: `1/n` each. The others are those
  of
  [`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md):
  `"harmonic_parabolic"`, `"first"`, `"last"`, `"harmonic"` and
  `"position_weighted"`. The means are not touched by it. For sources
  and countries a paper is always counted whole, and any other
  `counting` is refused.

- order_by:

  `"total"` (default): the entries with the largest
  `total_ncs_within_data` first; impact adds up, and a mean puts the
  author of a few papers above the author of the same papers and many
  more. `"mean"`: by `mean_ncs_within_data`, as bibliometrix orders.
  Ties go to the entry with more papers, then by name.

- position_weights:

  For `counting = "position_weighted"`, and needed by it: weights of
  your own for the places on the byline, the first author's first, such
  as `c(0.5, 0.3, 0.2)`. On each paper they are made to add to 1; the
  last weight serves every later place. Default `NULL`.

- citations:

  The column of citations to normalise. Default `"TC"` (`cited_by_count`
  in a bibliography).

- column:

  Another column whose entries are described, in place of the field's
  own, read as a keyword field is read. Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`, each table read with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `get_results(x, "normalized_citations")` (the main table). For
  `"papers"`, one row per paper with a year and citations, highest ratio
  first: `paper` (`SR`), `year`, `citations`, `year_mean_citations` (the
  mean of the papers of its year in the data) and `ncs_within_data`. For
  the other fields, one row per entry: `name`, `papers`, `citations`
  (their sum), `mean_citations`, `mean_ncs_within_data`, and the sums
  that `counting` shares: `credit` (the papers, each for the part the
  entry has in it), `credited_citations` and `total_ncs_within_data`.
  With `counting = "full"` the credit is the papers and the credited
  citations are the citations. For authors there are also `first_author`
  and `last_author` (the papers the author is first on, and last on
  among those with two authors or more), and the total under the
  counting asked for beside the two every reader knows:
  `ncs_<counting>`, `ncs_full` and `ncs_fractional`.

- `get_results(x, "years")`: one row per year, `year`, `papers` and
  `mean_citations` (the reference of each paper of that year).

- For authors only, `get_results(x, "credit")` and
  `get_results(x, "credited_citations")`: one row per author shown, in
  the same order, with `name` and the papers or the citations of the
  author under the counting asked for, `full` and `fractional`. No way
  of sharing a paper is the right one, which is why they stand beside
  each other.

`plot(x)` draws the rows of the result: the totals, or with
`order_by = "mean"` the means against a dashed line at 1, the mean of
the year.

Raises `scientometrics_bad_input` for a bad `data`, `n`, `min_papers`,
`counting`, `position_weights`, `citations` or `sep`; when `SR`, the
year, the citations or the field's column is absent; when no paper has
both a year and citations; and when no entry has `min_papers` papers. A
`by` or `order_by` outside the choices is refused by
[`match.arg()`](https://rdrr.io/r/base/match.arg.html), with an
unclassed error.

## Details

For a paper `i` of year `y`, `ncs_within_data = citations_i / m_y`,
where `m_y` is the mean citations of the papers of year `y` in the data
(Waltman et al., 2011, define the same ratio against a field). A value
of 2 is twice the citations of an average paper of the same year in this
data, and the mean ratio of every year with a cited paper is 1. The
ratio of an author, source or country is the mean over its papers
(`mean_ncs_within_data`); with few papers it says little, which is why
`papers` stands beside it and `min_papers` is an argument. Impact also
adds up: `total_ncs_within_data` is the sum of the ratios of an entry's
papers, each paper counted for the credit the entry has in it
(`counting`).

Read as bibliometrix reads (Aria & Cuccurullo, 2017): every row of
`data` is a paper (repeated records are not merged), the citations are
`TC` (or `cited_by_count`), and a year whose papers are all uncited has
no ratio. Differences from bibliometrix, on purpose: papers without a
year or without a citation count are left out, with a message
(bibliometrix compares the papers without a year with each other); an
author's papers are those that list the author's name exactly
(bibliometrix finds them with
[`regexpr()`](https://rdrr.io/r/base/grep.html), so `LI J` also takes
the papers of `LI JX`); a source is read as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
reads it, commas deleted. A paper without an entry (no source, no
country) is left out of the entries, with a message, and stays in the
mean of its year (bibliometrix makes a group of the papers without a
source). Countries are not in bibliometrix: a paper belongs to each
country of `AU_CO` once.

Local citations (bibliometrix's `MNLCS`) are not computed here: give a
column of local citations as `citations` to normalise those instead.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Tscharntke, T., Hochberg, M. E., Rand, T. A., Resh, V. H., & Krauss, J.
(2007). Author sequence and credit for contributions in multiauthored
publications. *PLoS Biology*, 5(1), e18.
[doi:10.1371/journal.pbio.0050018](https://doi.org/10.1371/journal.pbio.0050018)

Waltman, L., van Eck, N. J., van Leeuwen, T. N., Visser, M. S., & van
Raan, A. F. J. (2011). Towards a new crown indicator: Some theoretical
considerations. *Journal of Informetrics*, 5(1), 37-47.
[doi:10.1016/j.joi.2010.08.001](https://doi.org/10.1016/j.joi.2010.08.001)

## See also

[`citation_percentiles()`](https://pak.dynasite.org/scientometrics/reference/citation_percentiles.md)
for percentiles within reference sets;
[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)
and
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
for citation counts;
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
for the ways of sharing a paper.

## Examples

``` r
# The papers of 2020 have 20 citations on average and those of 2021 have
# 8, so 30 citations in 2020 and 12 in 2021 are both 1.5 times the mean.
papers <- data.frame(
  SR = c("KIM J, 2020, J A", "LEE A, 2020, J B", "KIM J, 2021, J A", "CHO M, 2021, J B"),
  AU = c("KIM J;LEE A", "LEE A", "KIM J", "CHO M"),
  SO = c("J A", "J B", "J A", "J B"),
  PY = c(2020, 2020, 2021, 2021),
  TC = c(30, 10, 4, 12)
)
citation_normalised(papers)
#> Citations over the mean of the year in the data, by papers: 4 of 4
#>             paper year citations year_mean_citations ncs_within_data
#>  CHO M, 2021, J B 2021        12                   8             1.5
#>  KIM J, 2020, J A 2020        30                  20             1.5
#>  KIM J, 2021, J A 2021         4                   8             0.5
#>  LEE A, 2020, J B 2020        10                  20             0.5
#> 
#> years:
#>  year papers mean_citations
#>  2020      2             20
#>  2021      2              8
by_author <- citation_normalised(papers, by = "authors")
get_results(by_author, "normalized_citations")
#>   name papers citations mean_citations mean_ncs_within_data   credit
#>  KIM J      2        34             17                  1.0 1.666667
#>  CHO M      1        12             12                  1.5 1.000000
#>  LEE A      2        40             20                  1.0 1.333333
#>  credited_citations total_ncs_within_data first_author last_author
#>                  24                   1.5            2           0
#>                  12                   1.5            1           0
#>                  20                   1.0            1           1
#>  ncs_flae_normalized ncs_full ncs_fractional
#>                  1.5      2.0           1.25
#>                  1.5      1.5           1.50
#>                  1.0      2.0           1.25
get_results(by_author, "credit")
#>   name flae_normalized full fractional
#>  KIM J        1.666667    2        1.5
#>  CHO M        1.000000    1        1.0
#>  LEE A        1.333333    2        1.5
```
