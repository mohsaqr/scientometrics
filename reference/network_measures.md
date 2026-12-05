# Measure a network, its nodes and its communities with igraph

`network_measures()` builds a network of authors, keywords, countries,
institutions, sources or references from the papers (or takes one
given), and measures it. It gives the summary statistics of the whole
network (size, density, transitivity, diameter, mean path length,
centralisation), the centralities of each node (degree, closeness,
betweenness, eigenvector, PageRank, hub, authority), its communities and
its degree distribution. It is
`bibliometrix::networkStat(stat = "all", type = "all")` on a network
built by bibnets and computed with igraph.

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
  seed = 1,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  ...,
  drop = NULL
)
```

## Arguments

- data:

  Papers (a bibliography or a bibliometrix data frame), or a
  `bibnets_network` edge list as
  [`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
  or bibnets returns it (`from`, `to`, `weight`, `count`).

- network:

  The nodes: `"authors"` (default), `"keywords"`, `"keywords_plus"`,
  `"countries"`, `"institutions"`, `"sources"` or `"references"`. Each
  goes to its bibnets function:
  [`bibnets::author_network()`](https://rdrr.io/pkg/bibnets/man/author_network.html),
  [`bibnets::keyword_network()`](https://rdrr.io/pkg/bibnets/man/keyword_network.html),
  [`bibnets::country_network()`](https://rdrr.io/pkg/bibnets/man/country_network.html),
  [`bibnets::institution_network()`](https://rdrr.io/pkg/bibnets/man/institution_network.html),
  [`bibnets::source_network()`](https://rdrr.io/pkg/bibnets/man/source_network.html),
  [`bibnets::reference_network()`](https://rdrr.io/pkg/bibnets/man/reference_network.html).

- counting:

  How a paper counts for a link, as in bibnets: `"full"` (default),
  `"fractional"`, `"paper"`, `"strength"`, and for authors the methods
  by position (`"harmonic"`, `"arithmetic"`, `"geometric"`,
  `"first_last"` and the others).

- similarity:

  How a link is put in proportion to its two ends, as in bibnets:
  `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
  `"inclusion"` or `"equivalence"`.

- threshold:

  The smallest weight a link is kept at. Default 0: all.

- min_occur:

  The fewest papers an entry is kept with. Default 1.

- n:

  Keep the `n` entries with most papers and the links among them (the
  `top_n` of bibnets): a whole number of 1 or more; `NULL`, `Inf` or
  `"all"` keeps every entry. Default `NULL`: every entry.

- weighted:

  Whether the weights of the links are used: `TRUE` or `FALSE`
  (default). With `TRUE` every weight must be positive and finite. See
  Details.

- communities:

  The algorithm that finds the communities: `"walktrap"` (default),
  `"louvain"`, `"leiden"`, `"fast_greedy"`, `"infomap"`,
  `"label_propagation"`, `"leading_eigen"`, `"edge_betweenness"` or
  `"none"`.

- starts:

  How many random starts a stochastic algorithm is run from: one finite
  whole number, 1 or more. Default 10. Not used by the other algorithms,
  which run once.

- seed:

  The first seed of those runs, and the seed of the eigenvector, hub and
  authority scores: one whole number, 0 or more. Default 1.

- column:

  The column that holds the nodes. Default `NULL`: `AU`, `DE`, `ID`,
  `AU_CO`, `AU_UN`, `SO` or `CR`.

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

- ...:

  Further arguments of the bibnets function, as in
  [`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md);
  not used when `data` is already a network.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

A `scientometrics_result` with four tables, each read with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `get_results(x, "network_measures")` (the main table): one row per
  measure, `measure` and `value`. The measures: `nodes`, `links`,
  `density`, `transitivity` (global), `diameter`, `mean_path_length`,
  `components`, `largest_component` (its nodes),
  `degree_centralization`, `closeness_centralization`,
  `betweenness_centralization`, `eigenvector_centralization`,
  `communities`, `modularity` and, for a stochastic algorithm,
  `community_runs`, `community_partitions` (distinct partitions among
  the runs) and `community_agreement`.

- `get_results(x, "nodes")`: one row per node, most links first, then
  largest strength, then name. `node`, `community`, `degree`, `strength`
  (sum of weights), `degree_centrality`, `closeness`, `betweenness`,
  `eigenvector`, `pagerank`, `hub`, `authority`.

- `get_results(x, "communities")`: one row per community, largest first
  (communities of one size in the algorithm's own order). `community`,
  `nodes`, `links_within`, `links_out`, `top_nodes` (its first three
  nodes in the order of the `nodes` table). Absent with
  `communities = "none"`.

- `get_results(x, "degree_distribution")`: one row per degree. `degree`,
  `nodes`, `proportion` and `cumulative` (the share of nodes with that
  degree or more).

`plot(x)` draws the cumulative degree distribution on logarithmic axes.

Raises `scientometrics_bad_input` for a bad `data`, `weighted`, `starts`
or `seed`; when the papers lack the column of the field; when the
network has no link; and when `weighted = TRUE` meets a weight that is
not positive and finite. Raises `scientometrics_missing_package` without
igraph or bibnets. A `network` or `communities` outside the choices is
refused by [`match.arg()`](https://rdrr.io/r/base/match.arg.html), with
an unclassed error.

## Details

The network is a `bibnets_network` given as `data`, or the one
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
builds from the papers with the bibnets arguments given here
(`counting`, `similarity`, `threshold`, `min_occur`, `n`, and further
ones in `...`), under bibnets' names and meanings. It is turned into an
undirected igraph graph by
[`bibnets::to_igraph()`](https://rdrr.io/pkg/bibnets/man/to_igraph.html);
links of a node to itself are left out, with a message, and repeated
links between the same two nodes are merged, their weights added, with a
message.

`weighted = FALSE` (default) reads every link as one link whatever its
weight, as `networkStat()` reads the adjacency matrix of
[`bibliometrix::biblioNetwork()`](https://rdrr.io/pkg/bibliometrix/man/biblioNetwork.html)
(Aria & Cuccurullo, 2017). `weighted = TRUE` uses the weights: degree
becomes strength in `strength`, eigenvector, PageRank (Brin & Page,
1998), hub, authority (Kleinberg, 1999) and the communities use the
weight as strength of the tie, and closeness, betweenness, the diameter
and the path lengths use `1 / weight` as the length of a link, so a
strong tie is a short one. bibliometrix, given an igraph graph with
weights, uses them as lengths in closeness and betweenness (a strong tie
is then a long one) and ignores them in the diameter and the hubs; that
mix is not reproduced. The `strength` column always holds the sum of the
weights.

The centralisations are those of igraph's `centr_*()` functions, which
read every link as one in both modes (Freeman, 1978). The degree
centralisation is divided by Freeman's maximum for a network without
links of a node to itself, `(n - 1)(n - 2)`; bibliometrix keeps igraph's
default, which allows such links and divides by `n (n - 1)`, so its
value is this one times `(n - 2) / n`. Degree centrality is the degree
over `nodes - 1`; closeness and betweenness are normalised as igraph
normalises them; eigenvector, hub and authority are scaled to a largest
value of 1. In an undirected network the hub and authority scores are
the same.

In a network of several components, closeness is computed over the nodes
each node can reach and the mean path length over the pairs that are
connected (igraph's rules); the diameter is the longest of the shortest
paths. `components` and `largest_component` say how far that matters.
The closeness centralisation of a network of several components is `NA`,
with a message: igraph computes it within the components and it then
exceeds 1 (bibliometrix reports that value). The eigenvector, hub and
authority scores of such a network are those of igraph over the whole
graph: the nodes outside the leading component get scores of 0, or near
0 in floating point.

The communities are found by `communities` (default `"walktrap"`, Pons &
Latapy, 2006, the default of
[`bibliometrix::networkPlot()`](https://rdrr.io/pkg/bibliometrix/man/networkPlot.html));
`"none"` finds none. `"louvain"`, `"leiden"` (here optimising
modularity), `"infomap"` and `"label_propagation"` depend on a random
start: they are run `starts` times from the seeds `seed`, `seed + 1`,
..., the partition with the highest modularity is kept, and the network
table says how many distinct partitions the runs gave and how alike they
are (mean adjusted Rand index with the one kept; Hubert & Arabie, 1985).
The eigenvector, hub and authority scores also start from a random
vector and run from `seed`. The random state of the session is restored
afterwards.

[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
builds and measures the networks of the papers with cograph instead of
igraph.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual
Web search engine. *Computer Networks and ISDN Systems*, 30(1-7),
107-117.
[doi:10.1016/S0169-7552(98)00110-X](https://doi.org/10.1016/S0169-7552%2898%2900110-X)

Freeman, L. C. (1978). Centrality in social networks: Conceptual
clarification. *Social Networks*, 1(3), 215-239.
[doi:10.1016/0378-8733(78)90021-7](https://doi.org/10.1016/0378-8733%2878%2990021-7)

Hubert, L., & Arabie, P. (1985). Comparing partitions. *Journal of
Classification*, 2(1), 193-218.
[doi:10.1007/BF01908075](https://doi.org/10.1007/BF01908075)

Kleinberg, J. M. (1999). Authoritative sources in a hyperlinked
environment. *Journal of the ACM*, 46(5), 604-632.
[doi:10.1145/324133.324140](https://doi.org/10.1145/324133.324140)

Pons, P., & Latapy, M. (2006). Computing communities in large networks
using random walks. *Journal of Graph Algorithms and Applications*,
10(2), 191-218.
[doi:10.7155/jgaa.00124](https://doi.org/10.7155/jgaa.00124)

## See also

[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
for networks built and measured with cograph;
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the network;
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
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
#>          0.1   0.000e+00   0.2432   0         0
#>          0.0   7.923e-17   0.1284   0         0
#>          0.0   1.036e-16   0.1284   0         0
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
#>          0.1 0.000000e+00 0.2432432   0         0
#>          0.0 7.922868e-17 0.1283784   0         0
#>          0.0 1.036421e-16 0.1283784   0         0
#>  community nodes links_within links_out                       top_nodes
#>          1     3            2         0            LEE A; KIM J; PARK S
#>          2     3            3         0 SAQR M; LOPEZ-PERNAS S; TEDRE M
```
