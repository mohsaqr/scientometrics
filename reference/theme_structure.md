# Map the conceptual structure of a field by factorial analysis

The conceptual structure of a field is the set of its topics and the
relations among them. `theme_structure()` places the terms of a corpus
(keywords, or words of titles or abstracts) on a plane by multiple
correspondence analysis, correspondence analysis or metric
multidimensional scaling, and groups the terms by hierarchical
clustering of the coordinates. Papers are placed on the same plane by
the first two methods.

## Usage

``` r
theme_structure(
  data,
  field = c("keywords", "keywords_plus", "titles", "abstracts"),
  method = c("MCA", "CA", "MDS"),
  min_degree = 2,
  clusters = "auto",
  k_max = 5,
  linkage = "average",
  coordinates = NULL,
  binary = FALSE,
  top_documents = 2,
  ngrams = 1,
  stemming = FALSE,
  stop_words = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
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

- field:

  Source of the terms:

  - `"keywords"` (default): author keywords, `DE`;

  - `"keywords_plus"`: Keywords Plus, `ID`;

  - `"titles"`: words of the titles, `TI`;

  - `"abstracts"`: words of the abstracts, `AB`.

- method:

  Method of the analysis: `"MCA"` (default), `"CA"` or `"MDS"`.

- min_degree:

  Minimum column total of a retained term; a positive integer. The total
  is the number of papers for `"MCA"` or `binary = TRUE`, and the number
  of occurrences otherwise. Default 2.

- clusters:

  Number of clusters; a positive integer up to the number of retained
  terms, or `"auto"` (default).

- k_max:

  Maximum number of clusters with `clusters = "auto"`; a positive
  integer. Default 5.

- linkage:

  Linkage of the clustering, a method of
  [`stats::hclust()`](https://rdrr.io/r/stats/hclust.html): `"average"`
  (default), `"ward.D"`, `"ward.D2"`, `"single"`, `"complete"`,
  `"mcquitty"`, `"median"` or `"centroid"`.

- coordinates:

  Coordinates of terms and papers: `"principal"`, `"standard"` or `NULL`
  (default), which gives standard coordinates for `"CA"` and principal
  coordinates for `"MCA"`. Not used by `"MDS"`.

- binary:

  Whether a term repeated on one paper counts once, for `"CA"` and
  `"MDS"`. Default `FALSE`. For `"MCA"`, a term always counts once per
  paper.

- top_documents:

  Number of papers listed per cluster in the tables `"contributing"` and
  `"cited"`; a positive integer. Default 2.

- ngrams:

  Number of words per term, for titles and abstracts; a positive
  integer. Default 1.

- stemming:

  Whether words of titles and abstracts are reduced to their Porter
  stems (package SnowballC). Default `FALSE`.

- stop_words:

  Additional stop words for titles and abstracts; a character vector.
  Default `NULL`, the English stop words alone.

- column:

  Column of terms separated by `sep`, in place of the column of `field`,
  such as a column added by
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md).
  Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Terms excluded from the analysis, such as the search terms of the
  study; a character vector, or a data frame or file whose first column
  contains them. Whole terms are matched, regardless of capitals and
  spacing. Default `NULL`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20; tables of up to 50 rows are printed in full. The
  estimates and the returned tables do not depend on `n`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, `"map"` or `"dendrogram"`.

## Value

A `scientometrics_result` with seven tables, or four for `"MDS"`, which
places no papers. `plot(x)` draws the map and
`plot(x, type = "dendrogram")` the tree. A map of more than 30 terms
labels the 30 terms with most papers and the first three of each
cluster; a tree of more than 100 terms has no labels.

`get_results(x, "term_map")`, one row per retained term, most
occurrences first:

- `term`, `papers`, `occurrences`: the term, its number of papers and
  its number of occurrences;

- `dim1`, `dim2`: coordinates;

- `contribution`: contribution to the two dimensions; `NA` for `"MDS"`;

- `cluster`: number of the cluster.

`get_results(x, "dimensions")`, one row per dimension:

- `dimension`, `eigenvalue`: number and eigenvalue; for `"MDS"`,
  positive eigenvalues only;

- `percent`, `cumulative_percent`: percentage of the sum of the
  eigenvalues;

- `benzecri_eigenvalue`, `benzecri_percent`: corrected values, for
  `"MCA"`. The columns are also present for `"CA"`, to which the
  correction does not apply, and absent for `"MDS"`.

`get_results(x, "clusters")`, one row per cluster:

- `cluster`, `terms`: number of the cluster and number of terms;

- `dim1`, `dim2`: centroid;

- `top_terms`: the three terms with most papers.

`get_results(x, "documents")`, one row per paper on the plane, not for
`"MDS"`:

- `paper`: the label `SR`, or the row number;

- `row`: row among the papers analysed, after `span` and `drop`;

- `dim1`, `dim2`, `contribution`, `cluster`: as for the terms;

- `cited`: citations, `TC`; `NA` without a citation count.

`get_results(x, "contributing")` and `get_results(x, "cited")`, the
`top_documents` papers of each cluster with the largest contribution and
with most citations: `cluster`, `rank` and the columns of `"documents"`.
Not for `"MDS"`; `"cited"` requires citation counts.

`get_results(x, "dendrogram")`, one row per merge:

- `step`: number of the merge;

- `left`, `right`: the groups merged, each a term or `"step k"` for the
  group formed at step k;

- `height`: height of the merge;

- `clusters`: number of clusters after the merge.

## Method

Let \\(n\_{ij}\\) be the number of times term \\(j\\) occurs on paper
\\(i\\). A term is retained when its column total is at least
`min_degree`. Papers without a retained term are excluded.

**Correspondence analysis** (`"CA"`) is the singular value decomposition
of the standardised residuals, \$\$s\_{ij} = \frac{p\_{ij} - r_i
c_j}{\sqrt{r_i c_j}},\$\$ where \\(p\_{ij}\\) is \\(n\_{ij}\\) divided
by the total of the table, and \\(r_i\\) and \\(c_j\\) are the row and
column sums of \\(p\_{ij}\\), the masses. The eigenvalues
\\(\lambda_k\\) are the squared singular values. Their sum is the total
inertia, the chi-square statistic of the table divided by its total.

**Multiple correspondence analysis** (`"MCA"`) treats each of the
\\(Q\\) terms as a variable with two categories, present and absent, and
places the term at the category present. The eigenvalues are those of
the correlation matrix of the terms divided by \\(Q\\), with sum 1. This
coding inflates the total inertia, and the eigenvalues are corrected
with the Benzecri formula, \$\$\tilde\lambda_k = \left(\frac{Q}{Q -
1}\right)^2 \left(\lambda_k - \frac{1}{Q}\right)^2\$\$ for \\(\lambda_k
\> 1/Q\\), and 0 otherwise.

**Metric multidimensional scaling** (`"MDS"`;
[`stats::cmdscale()`](https://rdrr.io/r/stats/cmdscale.html)) uses the
distance \\(1 - a\_{jl}\\) between terms \\(j\\) and \\(l\\), where
\$\$a\_{jl} = \frac{c\_{jl}}{c\_{jj} c\_{ll}}, \qquad c\_{jl} = \sum_i
n\_{ij} n\_{il},\$\$ With `binary = TRUE`, \\(c\_{jl}\\) is the number
of papers with both terms and \\(a\_{jl}\\) the association strength.

## Coordinates

Standard coordinates are the singular vectors divided by the square
roots of the masses. Principal coordinates are the standard coordinates
multiplied by the singular value of the dimension. The sign of a
dimension is arbitrary; the term farthest from the origin is placed on
the positive side.

## Clustering

The terms are clustered on the Euclidean distances between their two
coordinates ([`stats::hclust()`](https://rdrr.io/r/stats/hclust.html)).
With `clusters = "auto"`, the tree is cut at the largest increase
between consecutive merge heights, into at most `k_max` clusters. Each
paper is assigned to the cluster with the nearest centroid. The
contribution of a paper or term is its mass multiplied by its squared
standard coordinate, summed over the two dimensions; the contributions
of all papers sum to 2.

## Interpretation

Terms close together on the plane tend to occur on the same papers. The
plane represents two dimensions, whose proportion of the inertia may be
small; the table `"dimensions"` reports it. For `"MCA"`, the figure
gives the corrected percentages; for `"CA"`, the uncorrected ones.
Standard coordinates place rare terms far from the origin.

## Assumptions

- The clusters depend on `min_degree`, the linkage and the rule that
  selects their number. The analysis has no random component.

- Keywords that differ only in capitals are one term, in the most
  frequent spelling. Other variants are separate terms;
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  merges them.

- Terms of titles and abstracts are all sequences of exactly `ngrams`
  words without an intervening stop word, number or punctuation mark, as
  in
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md)
  with `method = "ngrams"`.

- For `"MCA"`, a term that occurs on every paper is excluded, with a
  message.

- The table of papers by terms, and the square matrix that is
  decomposed, are limited to 200 million cells each;
  `options(scientometrics.dense_cells = )` sets another limit.

## Conditions

- Error `scientometrics_bad_input`: invalid data or argument; missing
  column; `ngrams`, `stemming` or `stop_words` with keywords; more
  clusters than terms; fewer than three terms or three papers retained;
  too few distinct sets of terms for two dimensions.

- Error `scientometrics_too_large` (also `scientometrics_bad_input`): a
  table larger than the limit of cells; a higher `min_degree` reduces
  it.

- Error `scientometrics_missing_package`: `stemming = TRUE` without
  SnowballC.

- Messages report the numbers of terms and papers retained, the method
  and the number of clusters.

## See also

[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
for themes from the keyword network,
[`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md)
for terms of titles and abstracts,
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md),
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md).

## Examples

``` r
papers <- data.frame(
  DE = c("MOOCS; DROPOUT; LEARNING ANALYTICS", "MOOCS; DROPOUT", "MOOCS; ENGAGEMENT; DROPOUT",
         "FEEDBACK; ASSESSMENT; WRITING", "FEEDBACK; ASSESSMENT; MOOCS",
         "FEEDBACK; WRITING; LEARNING ANALYTICS",
         "ENGAGEMENT; LEARNING ANALYTICS; MOOCS", "ASSESSMENT; WRITING; ENGAGEMENT"),
  TC = c(10, 4, 7, 12, 1, 3, 9, 2),
  PY = 2017:2024
)
map <- theme_structure(papers, method = "CA", clusters = 2)
#> conceptual_structure: 7 author keywords of 7 kept, at least 2 appearances each; 8 of 8 papers have a kept term, the others are left out
#> conceptual_structure: CA, standard coordinates; 2 clusters (as given), average linkage
map
#> Conceptual structure of the author keywords (CA): 7 terms in 2 clusters
#>                term papers occurrences    dim1       dim2 contribution cluster
#>               MOOCS      5           5  0.8601  5.295e-16       0.1608       1
#>          ASSESSMENT      3           3 -1.1479  1.029e+00       0.3101       2
#>             DROPOUT      3           3  1.4139  1.535e-15       0.2607       1
#>          ENGAGEMENT      3           3  0.3481  1.665e+00       0.3776       1
#>            FEEDBACK      3           3 -1.1479 -1.029e+00       0.3101       2
#>  LEARNING ANALYTICS      3           3  0.3481 -1.665e+00       0.3776       2
#>             WRITING      3           3 -1.2478 -6.950e-16       0.2031       2
#> 
#> dimensions:
#>  dimension eigenvalue percent cumulative_percent benzecri_eigenvalue
#>          1   0.680182 47.8253              47.83             0.37972
#>          2   0.290893 20.4534              68.28             0.02222
#>          3   0.270451 19.0161              87.29             0.01551
#>          4   0.133283  9.3714              96.67             0.00000
#>          5   0.042441  2.9841              99.65             0.00000
#>          6   0.004973  0.3497             100.00             0.00000
#>  benzecri_percent
#>            90.961
#>             5.323
#>             3.715
#>             0.000
#>             0.000
#>             0.000
#> 
#> clusters:
#>  cluster terms    dim1    dim2                                top_terms
#>        1     3  0.8740  0.5552               MOOCS; DROPOUT; ENGAGEMENT
#>        2     4 -0.7989 -0.4164 ASSESSMENT; FEEDBACK; LEARNING ANALYTICS
#> 
#> documents:
#>  paper row    dim1       dim2 contribution cited cluster
#>      1   1  1.0598 -1.029e+00      0.28469    10       1
#>      2   2  1.3786  2.009e-15      0.16527     4       1
#>      3   3  1.0598  1.029e+00      0.28469     7       1
#>      4   4 -1.4322  8.766e-16      0.26755    12       2
#>      5   5 -0.5802  1.591e-15      0.04391     1       2
#>      6   6 -0.8276 -1.665e+00      0.45114     3       2
#>      7   7  0.6290 -2.047e-15      0.05161     9       1
#>      8   8 -0.8276  1.665e+00      0.45114     2       1
#> 
#> contributing:
#>  cluster rank paper row    dim1       dim2 contribution cited
#>        1    1     8   8 -0.8276  1.665e+00       0.4511     2
#>        1    2     1   1  1.0598 -1.029e+00       0.2847    10
#>        2    1     6   6 -0.8276 -1.665e+00       0.4511     3
#>        2    2     4   4 -1.4322  8.766e-16       0.2676    12
#> 
#> cited:
#>  cluster rank paper row    dim1       dim2 contribution cited
#>        1    1     1   1  1.0598 -1.029e+00      0.28469    10
#>        1    2     7   7  0.6290 -2.047e-15      0.05161     9
#>        2    1     4   4 -1.4322  8.766e-16      0.26755    12
#>        2    2     6   6 -0.8276 -1.665e+00      0.45114     3
#> 
#> dendrogram:
#>  step               left   right height clusters
#>     1              MOOCS DROPOUT 0.5537        6
#>     2           FEEDBACK WRITING 1.0342        5
#>     3         ASSESSMENT  step 2 1.5464        4
#>     4         ENGAGEMENT  step 1 1.8599        3
#>     5 LEARNING ANALYTICS  step 3 2.3381        2
#>     6             step 4  step 5 2.4058        1
get_results(map, "dimensions")
#>  dimension  eigenvalue    percent cumulative_percent benzecri_eigenvalue
#>          1 0.680181893 47.8252894           47.82529          0.37972496
#>          2 0.290892665 20.4533905           68.27868          0.02222222
#>          3 0.270451177 19.0160984           87.29478          0.01551056
#>          4 0.133282659  9.3714370           96.66622          0.00000000
#>          5 0.042440668  2.9841095           99.65032          0.00000000
#>          6 0.004973159  0.3496753          100.00000          0.00000000
#>  benzecri_percent
#>         90.961292
#>          5.323227
#>          3.715481
#>          0.000000
#>          0.000000
#>          0.000000
get_results(map, "contributing")
#>  cluster rank paper row       dim1          dim2 contribution cited
#>        1    1     8   8 -0.8276002  1.665481e+00    0.4511411     2
#>        1    2     1   1  1.0597675 -1.029324e+00    0.2846889    10
#>        2    1     6   6 -0.8276002 -1.665481e+00    0.4511411     3
#>        2    2     4   4 -1.4322086  8.765869e-16    0.2675506    12
plot(map)

plot(map, type = "dendrogram")

theme_structure(papers, method = "MCA", clusters = 2)
#> conceptual_structure: 7 author keywords of 7 kept, at least 2 papers each; 8 of 8 papers have a kept term, the others are left out
#> conceptual_structure: MCA, principal coordinates; 2 clusters (as given), average linkage
#> Conceptual structure of the author keywords (MCA): 7 terms in 2 clusters
#>                term papers occurrences    dim1       dim2 contribution cluster
#>               MOOCS      5           5 -0.6746 -3.203e-16      0.08385       1
#>          ASSESSMENT      3           3  0.9697  5.671e-01      0.19034       2
#>             DROPOUT      3           3 -1.0341 -3.540e-16      0.11821       1
#>          ENGAGEMENT      3           3 -0.2959  9.176e-01      0.23581       1
#>            FEEDBACK      3           3  0.9697 -5.671e-01      0.19034       2
#>  LEARNING ANALYTICS      3           3 -0.2959 -9.176e-01      0.23581       1
#>             WRITING      3           3  1.1243  4.106e-16      0.13975       2
#> 
#> dimensions:
#>  dimension eigenvalue percent cumulative_percent benzecri_eigenvalue
#>          1    0.48456  48.456              48.46            0.158929
#>          2    0.19947  19.947              68.40            0.004362
#>          3    0.18128  18.128              86.53            0.002009
#>          4    0.09773   9.773              96.30            0.000000
#>          5    0.02910   2.910              99.21            0.000000
#>          6    0.00785   0.785             100.00            0.000000
#>          7    0.00000   0.000             100.00            0.000000
#>  benzecri_percent
#>            96.145
#>             2.639
#>             1.216
#>             0.000
#>             0.000
#>             0.000
#>             0.000
#> 
#> clusters:
#>  cluster terms    dim1       dim2                     top_terms
#>        1     4 -0.5751  5.551e-17    MOOCS; DROPOUT; ENGAGEMENT
#>        2     3  1.0213 -1.913e-16 ASSESSMENT; FEEDBACK; WRITING
#> 
#> documents:
#>  paper row    dim1       dim2 contribution cited cluster
#>      1   1 -0.7522 -4.696e-01      0.28415    10       1
#>      2   2 -0.6550 -3.258e-16      0.11069     4       1
#>      3   3 -0.7522  4.696e-01      0.28415     7       1
#>      4   4  1.0597 -1.157e-16      0.28968    12       2
#>      5   5  0.3213 -5.986e-16      0.02664     1       2
#>      6   6  0.6441 -7.598e-01      0.46883     3       2
#>      7   7 -0.5098  3.497e-16      0.06705     9       1
#>      8   8  0.6441  7.598e-01      0.46883     2       2
#> 
#> contributing:
#>  cluster rank paper row    dim1    dim2 contribution cited
#>        1    1     1   1 -0.7522 -0.4696       0.2842    10
#>        1    2     3   3 -0.7522  0.4696       0.2842     7
#>        2    1     8   8  0.6441  0.7598       0.4688     2
#>        2    2     6   6  0.6441 -0.7598       0.4688     3
#> 
#> cited:
#>  cluster rank paper row    dim1       dim2 contribution cited
#>        1    1     1   1 -0.7522 -4.696e-01      0.28415    10
#>        1    2     7   7 -0.5098  3.497e-16      0.06705     9
#>        2    1     4   4  1.0597 -1.157e-16      0.28968    12
#>        2    2     6   6  0.6441 -7.598e-01      0.46883     3
#> 
#> dendrogram:
#>  step               left   right height clusters
#>     1              MOOCS DROPOUT 0.3595        6
#>     2         ASSESSMENT WRITING 0.5878        5
#>     3           FEEDBACK  step 2 0.8610        4
#>     4 LEARNING ANALYTICS  step 1 1.0852        3
#>     5         ENGAGEMENT  step 4 1.3352        2
#>     6             step 3  step 5 1.7926        1
```
