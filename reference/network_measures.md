# Measure the structure, centrality and communities of a network

`network_measures()` estimates the structure of a bibliometric network,
the centrality of the nodes, the communities and the degree
distribution. The network is built from the papers with
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
or given as `data`. The measures are those of
[`bibliometrix::networkStat()`](https://rdrr.io/pkg/bibliometrix/man/networkStat.html),
computed with igraph.
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
measures the networks of a corpus with cograph.

## Usage

``` r
network_measures(
  data,
  network = c("authors", "keywords", "keywords_plus", "countries", "institutions",
    "sources", "references"),
  counting = "full",
  similarity = "none",
  threshold = 0,
  min_occur = 1L,
  n = NULL,
  weighted = FALSE,
  communities = c("walktrap", "louvain", "leiden", "fast_greedy", "infomap",
    "label_propagation", "leading_eigen", "edge_betweenness", "none"),
  starts = 10,
  seed = NULL,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  ...,
  drop = NULL,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography or a bibliometrix data frame, one row per paper; or a
  network from
  [`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
  or bibnets, with the columns `from`, `to` and `weight`.

- network:

  Nodes of the network: `"authors"` (default), `"keywords"`,
  `"keywords_plus"`, `"countries"`, `"institutions"`, `"sources"` or
  `"references"`.

- counting:

  Counting method of bibnets: `"full"` (default), `"fractional"`,
  `"paper"` or `"strength"`; for authors also the methods by position on
  the byline, such as `"harmonic"`, `"arithmetic"`, `"geometric"` and
  `"first_last"`.

- similarity:

  Normalisation of the weights by the frequencies of the two entries:
  `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
  `"inclusion"` or `"equivalence"`.

- threshold:

  Minimum weight of a link. Default 0, all links.

- min_occur:

  Minimum number of papers per entry. Default 1. bibnets does not apply
  it with a counting method by position.

- n:

  Number of entries in the network, the most frequent first; a positive
  integer. Default `NULL`, all entries, as are `Inf` and `"all"`.

- weighted:

  Whether the measures use the weights of the links: `TRUE`, for
  positive and finite weights, or `FALSE` (default).

- communities:

  Algorithm for the communities: `"walktrap"` (default), `"louvain"`,
  `"leiden"` (with modularity as the objective), `"fast_greedy"`,
  `"infomap"`, `"label_propagation"`, `"leading_eigen"`,
  `"edge_betweenness"`, or `"none"`.

- starts:

  Number of runs of an algorithm with a random component; a positive
  integer. Default 10.

- seed:

  Seed of the first run and of the eigenvector, hub and authority
  scores; a non-negative integer, or `NULL` for a seed drawn from the
  random state of the session (reproduced by
  [`set.seed()`](https://rdrr.io/r/base/Random.html) before the call).
  Later runs use `seed + 1`, `seed + 2`, ... Default `NULL`. The random
  state of the session is otherwise unchanged.

- column:

  Column of the nodes. Default `NULL`, the column of the field: `AU`,
  `DE`, `ID`, `AU_CO`, `AU_UN`, `SO` or `CR`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Values excluded from the counts, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- ...:

  Further arguments of the bibnets function, as in
  [`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md);
  unused when `data` is a network.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `scientometrics_result` with four tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
cumulative degree distribution on logarithmic axes.

`get_results(x, "network_measures")`, one row per measure, with the
columns `measure` and `value`:

- `nodes`, `links`, `density`, `transitivity`, `diameter`,
  `mean_path_length`;

- `components`, `largest_component`: number of components, and number of
  nodes in the largest;

- `degree_centralization`, `closeness_centralization`,
  `betweenness_centralization`, `eigenvector_centralization`;

- `communities`, `modularity`: `NA` with `communities = "none"`;

- `community_runs`, `community_partitions`, `community_agreement`:
  number of runs, number of distinct partitions and agreement, for
  algorithms with a random component.

`get_results(x, "nodes")`, one row per node, in decreasing order of
degree, then of strength:

- `node`, `community`;

- `degree`, `strength`: number of links, and sum of the weights;

- `degree_centrality`, `closeness`, `betweenness`, `eigenvector`,
  `pagerank`, `hub`, `authority`.

`get_results(x, "communities")`, one row per community, largest first;
absent with `communities = "none"`:

- `community`, `nodes`;

- `links_within`, `links_out`: numbers of links within the community and
  to other communities;

- `top_nodes`: first three nodes in the order of the table `nodes`.

`get_results(x, "degree_distribution")`, one row per degree:

- `degree`, `nodes`, `proportion`;

- `cumulative`: proportion of nodes with this degree or a higher degree.

## Measures

The network is undirected, with \\(n\\) nodes. Links of a node to itself
are removed, and repeated links are merged, with the sum of their
weights.

**Network**

- Density: proportion of the possible links present.

- Transitivity: proportion of connected triples of nodes that form a
  triangle.

- Diameter and mean path length: longest and mean shortest path between
  connected nodes.

- Centralisation of degree, closeness, betweenness and eigenvector
  centrality: from 0 (equal centrality) to 1 (maximum concentration on
  one node). The links are unweighted. The maximum of the degree
  centralisation is \\((n - 1)(n - 2)\\); bibliometrix uses \\(n(n -
  1)\\), which gives smaller values by the factor \\((n - 2)/n\\).

**Nodes**

- Degree centrality: degree divided by \\(n - 1\\).

- Closeness: inverse of the mean distance to the nodes that can be
  reached.

- Betweenness: proportion of the shortest paths between other nodes that
  pass through the node.

- Eigenvector centrality, and hub and authority scores: scaled to a
  maximum of 1. Hub and authority scores are equal in an undirected
  network.

- PageRank: damping factor 0.85.

**Communities** are estimated with the algorithm `communities`.
Algorithms with a random component (`"louvain"`, `"leiden"`,
`"infomap"`, `"label_propagation"`) are run `starts` times, and the
partition with the highest modularity is retained. Agreement between the
runs is the mean adjusted Rand index with the retained partition; 1
indicates identical partitions.

## Weights

With `weighted = FALSE` all links are equal, as in
[`bibliometrix::networkStat()`](https://rdrr.io/pkg/bibliometrix/man/networkStat.html)
for an adjacency matrix. With `weighted = TRUE`, eigenvector centrality,
PageRank, hub and authority scores and communities use the weight as the
strength of a link. Closeness, betweenness, diameter and path length use
1/weight as the length of a link, so that a strong link is a short
distance; the algorithm `"edge_betweenness"` interprets a strong link as
a long distance. Degree, density and transitivity are unweighted in both
cases, and `strength` is always the sum of the weights.

## Assumptions

- In a network of several components, closeness refers to the component
  of the node and can be high in a small component. The closeness
  centralisation is `NA`.

- Eigenvector, hub and authority scores are 0, or close to 0, outside
  the leading component.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of the
  field in `data`; a network without links; `weighted = TRUE` with a
  weight that is not positive and finite; `n`, `column`, `span` or
  `remove` with a network as `data`.

- Error `scientometrics_missing_package`: igraph or bibnets not
  installed.

- Message: links of a node to itself removed; repeated links merged;
  several components.

## See also

[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
for networks built and measured with cograph;
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the network;
[`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)
to draw it.

## Examples

``` r
papers <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M",
         "KIM J;LEE A", "LEE A;PARK S"),
  PY = 2019:2023
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
  measured <- network_measures(papers, network = "authors")
  print(measured)
  nodes <- get_results(measured, "nodes")
  print(nodes)
  get_results(measured, "communities")
}
#> network_measures: the network has 2 components; closeness is computed within each, and its centralisation is NA
#> Network of authors: 6 nodes, 5 links, unweighted, 2 communities (walktrap)
#>                     measure value
#>                       nodes     6
#>                       links     5
#>                     density 0.333
#>                transitivity  0.75
#>                    diameter     2
#>            mean_path_length  1.17
#>                  components     2
#>           largest_component     3
#>       degree_centralization   0.1
#>    closeness_centralization      
#>  betweenness_centralization   0.1
#>  eigenvector_centralization  0.75
#>                 communities     2
#>                  modularity 0.408
#> 
#> nodes:
#>            node community degree strength degree_centrality closeness
#>          SAQR M         2      2        4               0.4    1.0000
#>  LOPEZ-PERNAS S         2      2        3               0.4    1.0000
#>         TEDRE M         2      2        3               0.4    1.0000
#>           LEE A         1      2        2               0.4    1.0000
#>           KIM J         1      1        1               0.2    0.6667
#>          PARK S         1      1        1               0.2    0.6667
#>  betweenness eigenvector pagerank hub authority
#>          0.0   1.000e+00   0.1667   1         1
#>          0.0   1.000e+00   0.1667   1         1
#>          0.0   1.000e+00   0.1667   1         1
#>          0.1   5.313e-16   0.2432   0         0
#>          0.0   9.567e-17   0.1284   0         0
#>          0.0   1.718e-16   0.1284   0         0
#> 
#> communities:
#>  community nodes links_within links_out                       top_nodes
#>          1     3            2         0            LEE A; KIM J; PARK S
#>          2     3            3         0 SAQR M; LOPEZ-PERNAS S; TEDRE M
#> 
#> degree_distribution:
#>  degree nodes proportion cumulative
#>       1     2     0.3333     1.0000
#>       2     4     0.6667     0.6667
#>            node community degree strength degree_centrality closeness
#>          SAQR M         2      2        4               0.4 1.0000000
#>  LOPEZ-PERNAS S         2      2        3               0.4 1.0000000
#>         TEDRE M         2      2        3               0.4 1.0000000
#>           LEE A         1      2        2               0.4 1.0000000
#>           KIM J         1      1        1               0.2 0.6666667
#>          PARK S         1      1        1               0.2 0.6666667
#>  betweenness  eigenvector  pagerank hub authority
#>          0.0 1.000000e+00 0.1666667   1         1
#>          0.0 1.000000e+00 0.1666667   1         1
#>          0.0 1.000000e+00 0.1666667   1         1
#>          0.1 5.312577e-16 0.2432432   0         0
#>          0.0 9.566847e-17 0.1283784   0         0
#>          0.0 1.717986e-16 0.1283784   0         0
#>  community nodes links_within links_out                       top_nodes
#>          1     3            2         0            LEE A; KIM J; PARK S
#>          2     3            3         0 SAQR M; LOPEZ-PERNAS S; TEDRE M
```
