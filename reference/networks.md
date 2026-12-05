# Build a bibliometric network of authors, keywords, sources, references or papers

`networks()` builds one network from the papers with the bibnets package
and describes it: how it was built, the network as a whole and each of
its nodes. `network` chooses the nodes and `type` the link between them,
so that one call answers who writes with whom, which keywords are used
together, which references, authors or sources are cited together, which
papers, authors, sources, countries or institutions cite the same works,
and which paper cites which. With `window`, it builds the same network
period by period.

The result is a `cograph_network`: every function of cograph takes it,
and
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
draws it, with its communities when asked
(`figure_network(x, communities = TRUE)`).

## Usage

``` r
networks(
  data,
  network = c("authors", "keywords", "keywords_plus", "countries", "institutions",
    "sources", "references", "documents"),
  type = NULL,
  counting = "full",
  similarity = "none",
  threshold = 0,
  min_occur = 1L,
  n = 50,
  attention = NULL,
  by = NULL,
  prune = NULL,
  filter_top = NULL,
  measures = c("degree", "strength", "eigenvector", "betweenness"),
  plot = FALSE,
  window = NULL,
  step = NULL,
  strategy = c("fixed", "sliding", "cumulative"),
  match_by = c("doi", "title"),
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  cited = NULL,
  ...,
  drop = NULL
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

- network:

  The nodes: `"authors"` (default), `"keywords"`, `"keywords_plus"`,
  `"countries"`, `"institutions"`, `"sources"`, `"references"` or
  `"documents"` (the papers themselves).

- type:

  The link between two nodes; see the table in Details. Default `NULL`:
  the first kind of link the nodes have.

- counting:

  How a paper counts for a link, as in bibnets: `"full"` (default),
  `"fractional"`, `"paper"`, `"strength"` and, for the collaboration of
  authors, the counts by place on the byline (`"harmonic"`,
  `"arithmetic"`, `"geometric"`, `"adaptive_geometric"`, `"golden"`,
  `"first"`, `"last"`, `"first_last"`, `"position_weighted"`). See
  Details.

- similarity:

  How a link is put in proportion to its two ends, as in bibnets:
  `"none"` (default, the count as it is), `"association"`, `"cosine"`,
  `"jaccard"`, `"inclusion"` or `"equivalence"`. See Details.

- threshold:

  The smallest weight a link is kept at. Default 0: all.

- min_occur:

  The fewest papers an entry is kept with. Default 1.

- n:

  How many entries the network holds: the `n` on most papers, and the
  links among them (the `top_n` of bibnets). Default 50. `Inf` or
  `"all"` keeps every entry, which for the authors or the references of
  a field is thousands of nodes; betweenness then takes long
  (`measures`).

- attention:

  Weights each entry by its place in the paper, as in bibnets:
  `"proximity"`, `"lead"`, `"last"` or `"circular"`; `type` and
  `counting` are then not used. For authors, keywords, countries and
  institutions. Default `NULL`: none.

- by:

  Another field whose shared entries link the nodes, as in
  [`bibnets::conetwork()`](https://rdrr.io/pkg/bibnets/man/conetwork.html):
  `network = "authors", by = "keywords"` links two authors who use the
  same keyword. One of the kinds of node (not documents) or the name of
  a column. Used in place of `type`. Default `NULL`: the link is that of
  `type`.

- prune:

  Keep, for each node, this many of its heaviest links, as
  [`bibnets::prune()`](https://rdrr.io/pkg/bibnets/man/prune.html) does
  with `top_n`. Default `NULL`: every link.

- filter_top:

  Keep the links among this many nodes with most links, as
  [`bibnets::filter_top()`](https://rdrr.io/pkg/bibnets/man/filter_top.html)
  does. Default `NULL`: every node.

- measures:

  The centralities of the nodes to compute, as
  [`cograph::centrality()`](https://sonsoles.me/cograph/reference/centrality.html)
  names them. Default: `"degree"`, `"strength"`, `"eigenvector"` and
  `"betweenness"`. Others of cograph can be named, such as `"closeness"`
  or `"pagerank"`. `NULL`: none, and the result has no table
  `"measures"`. On thousands of nodes betweenness takes minutes; `n`
  keeps a network small.

- plot:

  Draw the network as well, with
  [`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)?
  Default `FALSE`.

- window:

  The years of a period, to build one network per period. Default
  `NULL`: one network of all the papers.

- step:

  The years from the start of one period to the start of the next.
  Default `NULL`: `window` for fixed periods, 1 for the others.

- strategy:

  How the periods are laid, as in bibnets: `"fixed"` (default),
  `"sliding"` or `"cumulative"`.

- match_by:

  How a reference is matched to the paper it cites, for
  `type = "citation"`: `"doi"`, `"title"` or both (default), as `by` in
  [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

- column:

  The column that holds the nodes. Default `NULL`: the column of
  `network` (`AU`, `DE`, `ID`, `AU_CO`, `AU_UN`, `SO`, or `CR` for
  references and documents).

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

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id`. A corpus too large to hold
  with its references is read as `data_read(path, drop = "references")`
  and `reference_read(path, id = "id")`; the networks of references, the
  coupling and the co-citation are then those of the papers read whole,
  except that the references of a paper without a year are not in the
  table. `remove` is not applied to them. Default `NULL`: the references
  are in `data`.

- ...:

  Further arguments of the bibnets function that builds the network.
  `top_n`, the earlier name of `n`, is taken for this version with a
  warning of class `scientometrics_renamed`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

A `scientometrics_network`, which is also a `cograph_network` as
[`bibnets::to_cograph()`](https://rdrr.io/pkg/bibnets/man/to_cograph.html)
makes it from the links bibnets built; a citation network has directed
links.
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
gives its tables by name, each a data frame:

- `get_results(x, "measures")`: one row per node, by the first
  centrality, highest first (ties by name): `node`, `paper` (for
  documents, the short reference of the paper) and one column per
  centrality asked for in `measures`, as
  [`cograph::centrality()`](https://sonsoles.me/cograph/reference/centrality.html)
  names it (`degree_all`, `strength_all`, `eigenvector`, `betweenness`).

- `get_results(x, "nodes")`: one row per node: `node` and, for
  documents, `paper`.

- `get_results(x, "edges")`: one row per link: `from`, `to`, `weight`
  (after `counting` and `similarity`) and `count` (the papers or shared
  references behind it).

- `get_results(x, "properties")`: one row for the whole network, as
  [`cograph::network_summary()`](https://sonsoles.me/cograph/reference/network_summary.html)
  gives it: `node_count`, `edge_count`, `density`, `component_count`,
  `diameter`, `mean_distance` (the lengths of the shortest ways, each a
  sum of 1 / weight, so that a stronger tie is a shorter way), the
  centralisations, `transitivity`, `reciprocity` and
  `assortativity_degree`, among others.

- `get_results(x, "construction")`: one row per decision that built the
  network: `step`, `setting` (the argument and its value) and `meaning`
  (what it does, in words).

With `window`, a list of such networks named by their periods
(`"2018-2020"`).

Raises `scientometrics_bad_input` for a bad `data` or argument, a `type`
the nodes do not have, `by` given with `type` or for documents, a
missing column, and a network with no link (also after `prune` and
`filter_top`); `scientometrics_missing_package` without bibnets or
cograph. An argument bibnets refuses (an unknown `counting` or
`similarity`) is refused by bibnets, and an unknown centrality by
cograph (`cograph_unknown_measure`).

## Details

**Building.** bibnets builds the network, with its own arguments under
their own names and meanings: `counting`, `similarity`, `threshold`,
`min_occur`, `top_n` (here `n`) and `attention`. The defaults are those
of bibnets (every paper counts 1, no normalisation), except one: the
network holds the 50 entries on most papers (`n`), where bibnets keeps
all; `n = Inf` or `"all"` keeps all. Every decision is kept in the
result, in words: `get_results(x, "construction")`.

**The links by kind of node** (`type`; the first is the default):

|  |  |
|----|----|
| `network` | `type` |
| `"authors"` | `"collaboration"`, `"coupling"`, `"co_citation"`, `"equivalence"` |
| `"keywords"`, `"keywords_plus"` | `"co_occurrence"` |
| `"countries"`, `"institutions"` | `"collaboration"`, `"coupling"`, `"equivalence"` |
| `"sources"` | `"coupling"`, `"co_citation"`, `"equivalence"` |
| `"references"` | `"co_citation"`, `"equivalence"` |
| `"documents"` | `"coupling"`, `"citation"`, `"equivalence"` |

Collaboration and co-occurrence link two entries on the same paper: with
`B` the papers-by-entries table of 0 and 1, the counts are `B'B` with
its diagonal set to 0. Coupling links two entries whose papers cite the
same reference (Kessler, 1963). Co-citation links two entries cited by
the same paper (Small, 1973); for authors these are the first authors of
the references (White & Griffith, 1981; Eom, 2008), and for sources the
sources of the references, both read from the text of each reference,
and the construction says in how many they could be read. Citation links
a paper to each paper of the data it cites, with a direction, after each
reference is matched to its paper as
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
does (`match_by`); a paper citing itself is left out. Equivalence is the
cosine of the profiles of two entries, as bibnets defines it; `counting`
and `similarity` do not apply to it.

**How a paper counts** (`counting`). `"full"`: each paper adds 1 to each
of its links. `"fractional"`: a paper with `n` entries adds
`1 / (n - 1)` to each of its links (Newman, 2001; Perianes-Rodriguez et
al., 2016). `"paper"`: it adds `2 / (n (n - 1))`, so that each paper
adds 1 in all (Leydesdorff & Park, 2017). In a coupling network bibnets
reads `"fractional"` and `"paper"` otherwise: the shared references over
the square root of the product of the two reference lists (their
cosine). The counts by place on the byline (`"harmonic"` and the others)
are used by bibnets for the collaboration of authors only; for the other
networks of authors bibnets counts `"full"`, and a message says so; for
the other kinds of node bibnets refuses them.

**Similarity** (van Eck & Waltman, 2009). With `c_ij` the count of a
link and `c_i`, `c_j` the papers of its two ends: `"association"` is
`c_ij / (c_i c_j)`, `"cosine"` `c_ij / sqrt(c_i c_j)`, `"jaccard"`
`c_ij / (c_i + c_j - c_ij)`, `"inclusion"` `c_ij / min(c_i, c_j)` and
`"equivalence"` `c_ij^2 / (c_i c_j)`. The column `count` keeps `c_ij`.

**Linked by another field.** `by` links the nodes by the entries of
another field that they share
([`bibnets::conetwork()`](https://rdrr.io/pkg/bibnets/man/conetwork.html)),
with the same counting and similarity.

**Leaving links out.** After the network is built, `prune` and
`filter_top` are applied in that order, each by the bibnets function of
its name
([`bibnets::prune()`](https://rdrr.io/pkg/bibnets/man/prune.html),
[`bibnets::filter_top()`](https://rdrr.io/pkg/bibnets/man/filter_top.html)),
and the construction says how many links each leaves. The disparity
filter is that of cograph, on the result:
[`cograph::disparity_filter()`](https://sonsoles.me/cograph/reference/disparity_filter.html).

**The measures.** cograph computes the properties of the network
([`cograph::network_summary()`](https://sonsoles.me/cograph/reference/network_summary.html))
and the centralities of the nodes
([`cograph::centrality()`](https://sonsoles.me/cograph/reference/centrality.html)):
degree, the number of links; strength, the sum of their weights (Opsahl
et al., 2010); eigenvector centrality (Bonacich, 1972); and betweenness
(Freeman, 1978; Brandes, 2001).

**Periods.** `window` builds the same network, with the same arguments,
in periods of that many years
([`bibnets::temporal_network()`](https://rdrr.io/pkg/bibnets/man/temporal_network.html))
and returns one network per period.

**Limits.** Only linked nodes are in the network: bibnets returns links,
so an author who never writes with another is not a node. Eigenvector
centrality is 0 for every node outside the component with the largest
eigenvalue, so in a network of several components it ranks one component
only. A citation network has a direction and no cycle: igraph then gives
an eigenvector centrality of 1 to the papers that cite no paper of the
data and 0 to the others, and warns.

## References

Bonacich, P. (1972). Factoring and weighting approaches to status scores
and clique identification. *The Journal of Mathematical Sociology*,
2(1), 113-120.
[doi:10.1080/0022250X.1972.9989806](https://doi.org/10.1080/0022250X.1972.9989806)

Brandes, U. (2001). A faster algorithm for betweenness centrality. *The
Journal of Mathematical Sociology*, 25(2), 163-177.
[doi:10.1080/0022250X.2001.9990249](https://doi.org/10.1080/0022250X.2001.9990249)

Eom, S. (2008). All author cocitation analysis and first author
cocitation analysis: A comparative empirical investigation. *Journal of
Informetrics*, 2(1), 53-64.
[doi:10.1016/j.joi.2007.09.001](https://doi.org/10.1016/j.joi.2007.09.001)

Freeman, L. C. (1978). Centrality in social networks: Conceptual
clarification. *Social Networks*, 1(3), 215-239.
[doi:10.1016/0378-8733(78)90021-7](https://doi.org/10.1016/0378-8733%2878%2990021-7)

Kessler, M. M. (1963). Bibliographic coupling between scientific papers.
*American Documentation*, 14(1), 10-25.
[doi:10.1002/asi.5090140103](https://doi.org/10.1002/asi.5090140103)

Leydesdorff, L., & Park, H. W. (2017). Full and fractional counting in
bibliometric networks. *Journal of Informetrics*, 11(1), 117-120.
[doi:10.1016/j.joi.2016.11.007](https://doi.org/10.1016/j.joi.2016.11.007)

Newman, M. E. J. (2001). Scientific collaboration networks. II. Shortest
paths, weighted networks, and centrality. *Physical Review E*, 64(1),
016132.
[doi:10.1103/PhysRevE.64.016132](https://doi.org/10.1103/PhysRevE.64.016132)

Opsahl, T., Agneessens, F., & Skvoretz, J. (2010). Node centrality in
weighted networks: Generalizing degree and shortest paths. *Social
Networks*, 32(3), 245-251.
[doi:10.1016/j.socnet.2010.03.006](https://doi.org/10.1016/j.socnet.2010.03.006)

Perianes-Rodriguez, A., Waltman, L., & van Eck, N. J. (2016).
Constructing bibliometric networks: A comparison between full and
fractional counting. *Journal of Informetrics*, 10(4), 1178-1195.
[doi:10.1016/j.joi.2016.10.006](https://doi.org/10.1016/j.joi.2016.10.006)

Small, H. (1973). Co-citation in the scientific literature: A new
measure of the relationship between two documents. *Journal of the
American Society for Information Science*, 24(4), 265-269.
[doi:10.1002/asi.4630240406](https://doi.org/10.1002/asi.4630240406)

van Eck, N. J., & Waltman, L. (2009). How to normalize cooccurrence
data? An analysis of some well-known similarity measures. *Journal of
the American Society for Information Science and Technology*, 60(8),
1635-1651. [doi:10.1002/asi.21075](https://doi.org/10.1002/asi.21075)

White, H. D., & Griffith, B. C. (1981). Author cocitation: A literature
measure of intellectual structure. *Journal of the American Society for
Information Science*, 32(3), 163-171.
[doi:10.1002/asi.4630320302](https://doi.org/10.1002/asi.4630320302)

## See also

[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
to draw the network,
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the links alone,
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
for the themes of a keyword network;
[`bibnets::to_cograph()`](https://rdrr.io/pkg/bibnets/man/to_cograph.html),
[`cograph::centrality()`](https://sonsoles.me/cograph/reference/centrality.html),
[`cograph::communities()`](https://sonsoles.me/cograph/reference/communities.html),
[`cograph::network_summary()`](https://sonsoles.me/cograph/reference/network_summary.html).

## Examples

``` r
papers <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M",
         "KIM J;LEE A", "LEE A;PARK S", "KIM J;PARK S"),
  DE = c("MOOC;CHATBOT", "MOOC;FEEDBACK", "CHATBOT;MOOC;FEEDBACK", "DASHBOARD;FEEDBACK",
         "DASHBOARD;MOOC", "CHATBOT;DASHBOARD"),
  PY = 2018:2023
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
  authors <- networks(papers, network = "authors")
  authors
  get_results(authors, "measures")
  get_results(authors, "edges")
  get_results(authors, "properties")
  get_results(authors, "construction")
  figure_network(authors, communities = TRUE)
  # Each paper adds 1 in all: 1/3 to each link of the paper of three authors.
  shared <- networks(papers, network = "authors", counting = "paper")
  get_results(shared, "edges")
  keywords <- networks(papers, network = "keywords", similarity = "association")
  get_results(keywords, "edges")
  networks(papers, network = "authors", by = "keywords")
  networks(papers, network = "authors", window = 3)
}

#> $`2018-2020`
#> Network of authors (collaboration): 3 nodes, 3 links
#>   papers      the papers the network is built from, 2018 to 2020
#>   nodes       authors, read in the column AU
#>   link        two authors are linked when they are on the same paper
#>   counting    each paper adds 1 to a link
#>   similarity  the weight of a link is the count as it is
#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 3 links
#> 
#> The 3 nodes with most links:
#>            node degree_all strength_all eigenvector betweenness
#>  LOPEZ-PERNAS S          2            3       0.843         0.0
#>          SAQR M          2            4       1.000         0.5
#>         TEDRE M          2            3       0.843         0.0
#> 
#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"
#> 
#> $`2021-2023`
#> Network of authors (collaboration): 3 nodes, 3 links
#>   papers      the papers the network is built from, 2021 to 2023
#>   nodes       authors, read in the column AU
#>   link        two authors are linked when they are on the same paper
#>   counting    each paper adds 1 to a link
#>   similarity  the weight of a link is the count as it is
#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 3 links
#> 
#> The 3 nodes with most links:
#>    node degree_all strength_all eigenvector betweenness
#>   KIM J          2            2           1           0
#>   LEE A          2            2           1           0
#>  PARK S          2            2           1           0
#> 
#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"
#> 
```
