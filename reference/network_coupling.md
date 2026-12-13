# Map clusters of coupled documents by centrality and impact

Two documents are bibliographically coupled when both cite the same
reference. `network_coupling()` detects clusters in the coupling network
of documents, authors or sources, and estimates the centrality and the
citation impact of each cluster, with the method implemented in
[`bibliometrix::couplingMap()`](https://rdrr.io/pkg/bibliometrix/man/couplingMap.html).

## Usage

``` r
network_coupling(
  data,
  analysis = c("documents", "authors", "sources"),
  field = c("references", "keywords", "keywords_plus"),
  n = 500,
  minfreq = 5,
  impact = c("global", "local"),
  impact_floor = 1,
  cluster = .ff_algorithms,
  resolution = NULL,
  seed = NULL,
  runs = 10,
  label_field = "keywords",
  n_labels = 3,
  counting = "full",
  similarity = "none",
  threshold = 0,
  min_occur = 1L,
  sep = ";",
  span = NULL,
  remove = NULL,
  cited = NULL,
  ...,
  drop = NULL,
  plot = FALSE,
  verbose = FALSE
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

- analysis:

  Unit of the network: `"documents"` (default), `"authors"` (`AU`) or
  `"sources"` (`SO`).

- field:

  Entries shared by two documents: `"references"` (default),
  `"keywords"` or `"keywords_plus"`. Authors and sources are coupled by
  references only.

- n:

  Number of entries in the network, those with most links; a positive
  integer, `Inf` or `"all"`. Default 500.

- minfreq:

  Minimum size of a cluster on the map, in members per thousand papers
  of `data`; a non-negative number. Default 5; 0 draws all clusters. The
  ranks include all clusters.

- impact:

  Citations of the score: `"global"` (default), the citation counts of
  the database (`TC`), or `"local"`, citations from papers of the data.

- impact_floor:

  Minimum normalised citation score of the members included in the
  impact of a cluster. Default 1.

- cluster:

  Algorithm of community detection: `"walktrap"` (default), `"louvain"`,
  `"leiden"`, `"fast_greedy"`, `"leading_eigen"`, `"infomap"` or
  `"edge_betweenness"`.

- resolution:

  Resolution of the Louvain and Leiden algorithms; a positive number.
  Default `NULL`, 1 for Louvain and 0.75 for Leiden.

- seed:

  First seed of the random algorithms; an integer, or `NULL` for a seed
  drawn from the random state of the session (reproduced by
  [`set.seed()`](https://rdrr.io/r/base/Random.html) before the call).
  Default `NULL`. The seeds used are in the table of runs; the random
  state of the session is otherwise unchanged.

- runs:

  Number of seeds of the random algorithms; a positive integer. Default
  10.

- label_field:

  Labels of the clusters: the most frequent `"keywords"` (default) or
  `"keywords_plus"` of the papers of a cluster, with ties in
  alphabetical order; `NULL` for the member with the highest score.

- n_labels:

  Number of keywords in a label; a positive integer. Default 3.

- counting:

  Contribution of a shared reference to a link: `"full"` (default),
  `"fractional"`, `"paper"` or `"strength"`, as defined in
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
  for coupling.

- similarity:

  Normalisation of the link weights: `"none"` (default),
  `"association"`, `"cosine"`, `"jaccard"`, `"inclusion"` or
  `"equivalence"`, as defined in
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).

- threshold:

  Minimum weight of a link. Default 0.

- min_occur:

  For documents, minimum number of papers with a shared reference or
  keyword; for authors and sources, minimum number of papers of the
  author or source. Default 1.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Keywords excluded from the labels, such as the search terms of the
  study; a character vector, or a data frame or file whose first column
  contains them. Default `NULL`.

- cited:

  References of papers read without them: the table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  read with `id`, matched to `data` by `id`. The table contains no
  references of papers without a year. Default `NULL`, the references in
  `data`.

- ...:

  Further arguments of the bibnets function that builds the network,
  such as `deduplicate` or `strip_quotes`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, `"network"` or `"map"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with three tables. `plot(x)` draws the network
of 30 entries, those with the highest PageRank of each cluster in
proportion to its size, with up to three of the strongest links of each.
`plot(x, type = "map")` draws the clusters by centrality and impact.

`get_results(x, "coupling_clusters")`, one row per cluster:

- `cluster`, `label`, `size`: number, label and number of members;

- `centrality`, `impact`: the two measures;

- `rank_centrality`, `rank_impact`: ranks among all clusters, 1 for the
  lowest value, with average ranks for ties;

- `shown`: whether the cluster has the minimum size of the map.

`get_results(x, "documents")`, `"authors"` or `"sources"`, one row per
entry of the network, by cluster, highest PageRank first:

- `name`: the label `SR` of the paper, the author or the source;

- `cluster`, `pagerank`: cluster and PageRank;

- `papers`: number of papers;

- `citations`: citations; for authors and sources, the mean per paper;
  `NA` when a paper has no count;

- `impact`: normalised citation score; `NA` without a paper with a
  score.

`get_results(x, "stability")`, one row per run:

- `run`, `seed`, `clusters`, `modularity`: number, seed, number of
  clusters and modularity;

- `nmi`, `adjusted_rand`: agreement with the partition retained;

- `kept`: whether the partition is the one retained.

## Network

With \\(R_i\\) the set of references of document \\(i\\), the weight of
a link is the number of shared references, \$\$w\_{ij} = \|R_i \cap
R_j\|.\$\$ For authors and sources, \\(R_i\\) contains the distinct
references of all their papers, each with weight 1; bibliometrix weights
a shared reference by the product of the numbers of papers of both that
cite it. Documents can also be coupled by shared keywords (`field`).
`counting` and `similarity` change the weight, as defined in
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).
The network contains the `n` entries with most links; ties follow the
alphabetical order of the identifiers. Entries without a link are
excluded.

## Community detection

The clusters are communities detected with igraph in the weighted
network. The default, `"walktrap"`, is deterministic, as are
`"fast_greedy"` and `"edge_betweenness"`; each runs once. `"louvain"`,
`"leiden"`, `"leading_eigen"` and `"infomap"` depend on random numbers.
Each is run from the seeds `seed`, `seed + 1`, ..., `seed + runs - 1`,
and the partition with the highest modularity, computed at resolution 1,
is retained. The random state of the session is unchanged.

## Centrality and impact

The centrality of a cluster \\(K\\) with \\(\|K\|\\) members is the mean
PageRank of the members in the weighted network, \$\$C_K =
\frac{100}{\|K\|} \sum\_{i \in K} PR_i.\$\$ The normalised citation
score of a paper is its number of citations divided by the mean of the
papers of the same year in the data, \$\$s_i = c_i /
\bar{c}\_{y(i)}.\$\$ The score of an author or source is the mean over
its papers. The impact of a cluster is the mean score of the members
with a score of at least `impact_floor`, and 0 for a cluster without
such members.

With `impact = "local"`, \\(c_i\\) is the number of citations from
papers of the data, with 0 replaced by 1.

## Interpretation

- A normalised citation score of 1 is the mean of the papers of the same
  year in the data. With the default `impact_floor = 1`, members below
  this mean are excluded, and the impact of a cluster describes the
  other members only. `impact_floor = 0` includes all members.

- The map places the clusters by the ranks of centrality and impact,
  with lines at the mean ranks. The positions are relative to the other
  clusters.

- In the table `"stability"`, the normalised mutual information and the
  adjusted Rand index compare each run with the partition retained; both
  are 1 for identical partitions.

## Assumptions

- Papers without a year or a citation count, and papers of a year
  without any citation, have no score and are excluded from the impact.

- `impact = "local"` requires references given as paper identifiers
  (`id`), as in data from OpenAlex. The formatted references of Scopus
  give no local citations.

- `"edge_betweenness"` interprets a strong link as a long distance.

## Conditions

- Error `scientometrics_bad_input`: invalid data or argument; authors or
  sources coupled by keywords; missing column; a network without links.

- Error `scientometrics_missing_package`: bibnets or igraph is not
  installed.

- Warning `scientometrics_no_local_citations`: `impact = "local"`
  without a citation between papers of the data.

- An unknown `counting` or `similarity` is an error of bibnets, without
  a class of this package.

- Messages report the numbers of entries in the network, the papers
  without a score, the clusters below `minfreq` and the agreement
  between runs.

## See also

[`three_fields()`](https://pak.dynasite.org/scientometrics/reference/three_fields.md);
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the coupling network itself;
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
to merge the variants of a reference first;
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md).

## Examples

``` r
papers <- data.frame(
  SR = c("KIM J, 2020, J A", "LEE A, 2021, J A", "PARK S, 2021, J B", "CHO M, 2022, J B",
         "HAN Y, 2022, J A", "SEO D, 2023, J B"),
  CR = c("R1;R2;R3", "R1;R2;R4", "R2;R3", "R7;R8;R9", "R7;R8", "R8;R9"),
  DE = c("CHATBOTS;FEEDBACK", "CHATBOTS", "FEEDBACK", "MOOCS;DROPOUT", "MOOCS", "DROPOUT"),
  SO = c("J A", "J A", "J B", "J B", "J A", "J B"),
  PY = c(2020, 2021, 2021, 2022, 2022, 2023),
  TC = c(10, 4, 2, 8, 1, 3)
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
  map <- network_coupling(papers, minfreq = 0)
  map
}
#> Coupling map of documents by references: 2 clusters, 6 documents
#>  cluster              label size centrality impact rank_centrality rank_impact
#>        1 CHATBOTS; FEEDBACK    3      16.67  1.167             1.5           1
#>        2     DROPOUT; MOOCS    3      16.67  1.389             1.5           2
#>  shown
#>   TRUE
#>   TRUE
#> 
#> documents:
#>               name cluster pagerank papers citations impact
#>   KIM J, 2020, J A       1   0.1968      1        10 1.0000
#>   LEE A, 2021, J A       1   0.1516      1         4 1.3333
#>  PARK S, 2021, J B       1   0.1516      1         2 0.6667
#>   CHO M, 2022, J B       2   0.1968      1         8 1.7778
#>   HAN Y, 2022, J A       2   0.1516      1         1 0.2222
#>   SEO D, 2023, J B       2   0.1516      1         3 1.0000
#> 
#> stability:
#>  run       seed clusters modularity nmi adjusted_rand kept
#>    1 1378116557        2        0.5   1             1 TRUE
```
