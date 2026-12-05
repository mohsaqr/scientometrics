# Map the terms of a field on a plane and cluster them: its conceptual structure

`theme_structure()` places the terms of a field (keywords, keywords
plus, or the words of titles or abstracts) on a plane, so that terms
written in the same papers stand together and terms rarely written
together stand apart, and groups the terms of the plane into clusters.
It answers which groups of concepts make up a field. This is the
conceptual structure map of
[`bibliometrix::conceptualStructure()`](https://rdrr.io/pkg/bibliometrix/man/conceptualStructure.html)
(Aria & Cuccurullo, 2017; Cuccurullo et al., 2016). The papers are
placed on the same plane, and for each cluster the papers that do most
to set its dimensions, and the most cited, are named.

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- field:

  The terms: `"keywords"` (default, `DE`), `"keywords_plus"` (`ID`),
  `"titles"` (`TI`) or `"abstracts"` (`AB`).

- method:

  `"MCA"` (default), `"CA"` or `"MDS"`.

- min_degree:

  The least that the column of a term adds to for the term to be kept,
  one whole number. Default 2.

- clusters:

  `"auto"` (default) or the number of clusters, one whole number from 1
  to the number of terms kept.

- k_max:

  The most clusters `"auto"` gives. Default 5.

- linkage:

  The linkage of
  [`stats::hclust()`](https://rdrr.io/r/stats/hclust.html): `"average"`
  (default), `"ward.D"`, `"ward.D2"`, `"single"`, `"complete"`,
  `"mcquitty"`, `"median"` or `"centroid"`.

- coordinates:

  `"principal"`, `"standard"` or `NULL` (default): standard for `"CA"`
  and principal for `"MCA"`, as in bibliometrix. Not used by `"MDS"`.

- binary:

  For `"CA"` and `"MDS"`: count a term once in a paper that writes it
  twice? Default `FALSE`, as in bibliometrix. `"MCA"` always counts it
  once.

- top_documents:

  The papers named in each cluster. Default 2.

- ngrams:

  For titles and abstracts, the words of a term. Default 1.

- stemming:

  For titles and abstracts, write each word as its stem? Default
  `FALSE`.

- stop_words:

  For titles and abstracts, words that end a term, added to the English
  stop words. Default `NULL`.

- column:

  A column to read the terms from, split on `sep`, in place of the
  column of `field`; for instance one written by
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md).
  Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- remove:

  Values left out of the entries described: the search terms of the
  study or words too general to say anything. A character vector, or a
  data frame or file whose first column holds them. Only a whole value
  is left out, never part of one; capitals and spacing are overlooked.
  The data is not changed, and a message counts what was left out.
  Default `NULL`: nothing.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`.
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
gives its tables by name, each a data frame:

- `get_results(x, "term_map")` (also `as.data.frame(x)`): one row per
  term kept, most written first: `term`, `papers` (papers with it),
  `occurrences` (times written), `dim1`, `dim2`, `contribution` (its
  share of the inertia of the two dimensions; `NA` for `"MDS"`) and
  `cluster`.

- `get_results(x, "dimensions")`: one row per dimension: `dimension`,
  `eigenvalue`, `percent`, `cumulative_percent` and, for `"CA"` and
  `"MCA"`, `benzecri_eigenvalue` and `benzecri_percent`. For `"MDS"`,
  the eigenvalues of
  [`stats::cmdscale()`](https://rdrr.io/r/stats/cmdscale.html) above 0,
  `percent` their share of the sum of those.

- `get_results(x, "clusters")`: one row per cluster: `cluster`, `terms`,
  `dim1` and `dim2` (the centre) and `top_terms` (the three terms with
  most papers).

- `get_results(x, "documents")` (not for `"MDS"`): one row per paper on
  the map: `paper` (the `SR` of the paper, or its row), `row`, `dim1`,
  `dim2`, `contribution`, `cited` (`TC`, `NA` without it) and `cluster`.

- `get_results(x, "contributing")` and `get_results(x, "cited")` (not
  for `"MDS"`; `"cited"` only with `TC`): the papers named in each
  cluster: `cluster`, `rank` and the columns of `"documents"`.

- `get_results(x, "dendrogram")`: one row per merge of the tree: `step`,
  `left`, `right` (a term, or `"step k"` for the group made at step k),
  `height` and `clusters` (the clusters after the merge).

`plot(x)` draws the map; `plot(x, type = "dendrogram")` the tree. Raises
`scientometrics_bad_input` for a bad `data` or argument, a missing
column, `ngrams`, `stemming` or `stop_words` given for keywords, more
clusters than terms, and fewer than three terms or three papers left;
`scientometrics_too_large` (also a `scientometrics_bad_input`) when the
table of the papers and terms kept is larger than the analysis takes on
(see Size); `scientometrics_missing_package` for `stemming = TRUE`
without SnowballC. A `method` or `field` that is not one of the names is
refused by [`match.arg()`](https://rdrr.io/r/base/match.arg.html).

## Details

**The table.** Each paper is a row and each term a column. A term is
kept when its column adds to at least `min_degree`: for `"MCA"`, or with
`binary = TRUE`, the papers that have it; otherwise the times it is
written, a term written twice in one paper counting twice (as in
bibliometrix). Papers without a kept term are left out, and the message
says how many. For `"MCA"`, a term in every paper kept separates none
and is left out too.

**The plane.**

- `"CA"`, correspondence analysis of the table of papers by terms: the
  singular value decomposition of its standardised residuals,
  `(p_ij - r_i c_j) / sqrt(r_i c_j)`, with `p_ij` the share of the table
  in a cell and `r_i`, `c_j` the shares of its row and column
  (Greenacre, 2017). The eigenvalues add to the total inertia, the
  chi-square of the table over its total. The coordinates are the same
  as those of [`ca::ca()`](https://rdrr.io/pkg/ca/man/ca.html) and
  [`FactoMineR::CA()`](https://rdrr.io/pkg/FactoMineR/man/CA.html) up to
  the sign of a dimension.

- `"MCA"` (default, as in bibliometrix), multiple correspondence
  analysis: each term a variable with two categories, present and
  absent, and the term placed at its category "present" (Le Roux &
  Rouanet, 2010). The eigenvalues add to 1. The same numbers as
  `ca::mjca(lambda = "indicator")`, which bibliometrix uses.

- `"MDS"`, metric multidimensional scaling
  ([`stats::cmdscale()`](https://rdrr.io/r/stats/cmdscale.html)) of one
  minus the association strength of each pair of terms, the papers they
  share over the product of their papers (van Eck & Waltman, 2009). No
  paper is placed and no paper table is made.

`coordinates` says how the terms and papers are scaled. bibliometrix
draws `"CA"` in standard coordinates, which spread the rare terms far
from the centre, and `"MCA"` in principal coordinates (standard ones
times the singular value of the dimension), the distances of the
analysis; `NULL` (default) does the same. Give `"principal"` or
`"standard"` to choose. The variance of a dimension is its share of the
inertia (`percent`); for `"MCA"` the shares understate the dimensions,
and Benzecri's correction is the one commonly read (Benzecri, 1979):
with `Q` the number of dimensions, an eigenvalue `e` above `1 / Q`
becomes `(Q / (Q - 1))^2 (e - 1 / Q)^2`, and one below becomes 0
(`benzecri_eigenvalue`, `benzecri_percent`). bibliometrix labels the
axes of `"CA"` with the corrected shares too, a correction meant for
`"MCA"`: here the map of `"CA"` is labelled with `percent`.

**The clusters.** The terms are clustered on their two coordinates by
hierarchical clustering
([`stats::hclust()`](https://rdrr.io/r/stats/hclust.html),
`linkage = "average"` as in bibliometrix). With `clusters = "auto"` the
tree is cut below the merge after which the merge heights jump the most,
into at most `k_max` clusters: bibliometrix's rule. A number gives that
many clusters (bibliometrix caps it at `k_max` without saying so; here
it is used as given). The tree is in the table `"dendrogram"`.

**The papers.** A paper's contribution is the share of the inertia of
the first two dimensions it accounts for, its mass times its squared
standard coordinate summed over the two (each dimension adds to 1, so
the contributions of all the papers add to 2). A paper belongs to the
cluster with the nearest centre on the plane. For each cluster, the
`top_documents` papers with the largest contribution and the most cited
are named.

**Titles and abstracts.** Their terms are every stretch of exactly
`ngrams` words, read as
[`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md)
reads them with `method = "ngrams"`: English stop words, numbers and
punctuation end a stretch. bibliometrix uses the stop words of the
tidytext package and lets a stretch run over punctuation, so its terms
of titles and abstracts are not the same. `stemming = TRUE` writes every
word as its Porter stem (SnowballC).

**Limits.** The map shows two dimensions, which often hold a small part
of the inertia; read the table `"dimensions"` with it. The clusters
depend on the rule that cuts the tree, and on the terms kept: try
another `min_degree`. A keyword is read as it is written, except that
spellings differing only in capitals are one keyword, shown as most
papers write it (as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
counts them; data all in capitals is read as it is). Clean the keywords
first
([`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)).

**Size.** The terms and papers kept are settled first, counting on the
list of appearances, and only their table is made: memory follows the
terms kept by `min_degree`, not the vocabulary. The analysis is dense. A
table of more than 200 million cells (the papers kept times the terms
kept, or the terms times the terms when that is more) is refused before
it is made, with the numbers: raise `min_degree`. Where the memory is
there, `options(scientometrics.dense_cells = )` sets another limit.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Benzecri, J.-P. (1979). Sur le calcul des taux d'inertie dans l'analyse
d'un questionnaire, addendum et erratum a \[BIN. MULT.\]. *Les Cahiers
de l'Analyse des Donnees*, 4(3), 377-378.
<https://www.numdam.org/item/CAD_1979__4_3_377_0/>

Cuccurullo, C., Aria, M., & Sarto, F. (2016). Foundations and trends in
performance management. A twenty-five years bibliometric analysis in
business and public administration domains. *Scientometrics*, 108(2),
595-611.
[doi:10.1007/s11192-016-1948-8](https://doi.org/10.1007/s11192-016-1948-8)

Greenacre, M. (2017). *Correspondence analysis in practice* (3rd ed.).
Chapman and Hall/CRC.
[doi:10.1201/9781315369983](https://doi.org/10.1201/9781315369983)

Le Roux, B., & Rouanet, H. (2010). *Multiple correspondence analysis*.
SAGE. [doi:10.4135/9781412993906](https://doi.org/10.4135/9781412993906)

van Eck, N. J., & Waltman, L. (2009). How to normalize cooccurrence
data? An analysis of some well-known similarity measures. *Journal of
the American Society for Information Science and Technology*, 60(8),
1635-1651. [doi:10.1002/asi.21075](https://doi.org/10.1002/asi.21075)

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
#>               MOOCS      5           5  0.6746 -3.203e-16      0.08385       1
#>          ASSESSMENT      3           3 -0.9697  5.671e-01      0.19034       2
#>             DROPOUT      3           3  1.0341 -3.540e-16      0.11821       1
#>          ENGAGEMENT      3           3  0.2959  9.176e-01      0.23581       1
#>            FEEDBACK      3           3 -0.9697 -5.671e-01      0.19034       2
#>  LEARNING ANALYTICS      3           3  0.2959 -9.176e-01      0.23581       1
#>             WRITING      3           3 -1.1243  4.106e-16      0.13975       2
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
#>        1     4  0.5751  5.551e-17    MOOCS; DROPOUT; ENGAGEMENT
#>        2     3 -1.0213 -1.913e-16 ASSESSMENT; FEEDBACK; WRITING
#> 
#> documents:
#>  paper row    dim1       dim2 contribution cited cluster
#>      1   1  0.7522 -4.696e-01      0.28415    10       1
#>      2   2  0.6550 -3.258e-16      0.11069     4       1
#>      3   3  0.7522  4.696e-01      0.28415     7       1
#>      4   4 -1.0597 -1.157e-16      0.28968    12       2
#>      5   5 -0.3213 -5.986e-16      0.02664     1       2
#>      6   6 -0.6441 -7.598e-01      0.46883     3       2
#>      7   7  0.5098  3.497e-16      0.06705     9       1
#>      8   8 -0.6441  7.598e-01      0.46883     2       2
#> 
#> contributing:
#>  cluster rank paper row    dim1    dim2 contribution cited
#>        1    1     1   1  0.7522 -0.4696       0.2842    10
#>        1    2     3   3  0.7522  0.4696       0.2842     7
#>        2    1     8   8 -0.6441  0.7598       0.4688     2
#>        2    2     6   6 -0.6441 -0.7598       0.4688     3
#> 
#> cited:
#>  cluster rank paper row    dim1       dim2 contribution cited
#>        1    1     1   1  0.7522 -4.696e-01      0.28415    10
#>        1    2     7   7  0.5098  3.497e-16      0.06705     9
#>        2    1     4   4 -1.0597 -1.157e-16      0.28968    12
#>        2    2     6   6 -0.6441 -7.598e-01      0.46883     3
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
