# Cluster coupled documents and place the clusters by centrality and impact

`network_coupling()` groups the documents (or the authors, or the
sources) that cite the same references, and places each group on a map
by how central it is in the coupling network and by how much it is
cited. It answers which bodies of work a field holds, and which of them
are both central and cited. It is bibliometrix's `couplingMap()` (Aria &
Cuccurullo, 2017; Aria, Misuraca & Spano, 2020) on a network built by
bibnets.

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
  seed = 123,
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

- analysis:

  What is coupled: `"documents"` (default), `"authors"` or `"sources"`.
  Authors need `AU`, sources `SO`.

- field:

  What two documents share: `"references"` (default), `"keywords"` or
  `"keywords_plus"`. Authors and sources are coupled by references only.

- n:

  How many entries of the network are kept, those with most links first:
  a whole number of 1 or more. Default 500, as in bibliometrix.

- minfreq:

  The smallest cluster drawn, in members per thousand papers of `data`,
  as bibliometrix's `minfreq`: one number, 0 or more. Default 5. 0 draws
  every cluster.

- impact:

  `"global"` (default: the citations `TC`) or `"local"` (the citations
  from the other papers of the data).

- impact_floor:

  Members whose normalised citation score is below it are left out of
  the impact of their cluster. Default 1, as in bibliometrix; 0 counts
  every member.

- cluster:

  The community algorithm of igraph: `"walktrap"` (default),
  `"louvain"`, `"leiden"`, `"fast_greedy"`, `"leading_eigen"`,
  `"infomap"` or `"edge_betweenness"`.

- resolution:

  The resolution of louvain and leiden, one positive number. Default
  `NULL`: bibliometrix's, 1 for louvain and 0.75 for leiden.

- seed:

  The first seed of the random numbers, a whole number. Default 123, as
  in bibliometrix. The random state of the session is put back after.

- runs:

  How many seeds a random algorithm is run from, a whole number of 1 or
  more. Default 10.

- label_field:

  The keywords that label a cluster: `"keywords"` (default),
  `"keywords_plus"`, or `NULL` to label it by its member of highest
  impact.

- n_labels:

  How many keywords label a cluster, a whole number of 1 or more.
  Default 3.

- counting, similarity, threshold, min_occur:

  Arguments of the bibnets builder, under its names and with its
  defaults: how a reference counts, how a link is put in proportion to
  its two ends, the smallest weight kept, and the fewest papers a
  reference is kept with.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- remove:

  Keywords left out of the labels: the search terms of the study. A
  character vector, or a data frame or file whose first column holds
  them. Default `NULL`: nothing.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id` (see
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)).
  The references of a paper without a year are not in the table. Default
  `NULL`: the references are in `data`.

- ...:

  Further arguments of the bibnets builder, such as `deduplicate` or
  `strip_quotes`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with three tables.
`get_results(x, "coupling_clusters")` (also `as.data.frame(x)`), one row
per cluster in the order of their numbers: `cluster`, `label`, `size`
(members), `centrality`, `impact`, `rank_centrality`, `rank_impact`
(their ranks among all clusters, ties averaged) and `shown` (drawn on
the map). `get_results(x, "documents")` (or `"authors"`, `"sources"`),
one row per entry of the network, by cluster and then most PageRank
first: `name` (the paper's `SR`, the author, the source), `cluster`,
`pagerank`, `papers` (of the entry), `citations` (`TC`, or the local
citations; for an author or a source their mean) and `impact` (the
normalised score; `NA` without a year or a count).
`get_results(x, "stability")`, one row per run of the algorithm: `run`,
`seed`, `clusters`, `modularity`, `nmi` and `adjusted_rand` (the
agreement of the run with the kept partition, 1 for the same) and
`kept`. The numbers of the clusters follow igraph's and can change with
the order of the rows; when `n` keeps every entry, the clusters, their
members and their measures do not.

Raises `scientometrics_bad_input` for a bad `data`, `n`, `minfreq`,
`impact_floor`, `resolution`, `seed`, `runs`, `label_field`, `n_labels`,
`sep` or `span`, authors or sources coupled by keywords, a missing
column, or a network without links; and `scientometrics_missing_package`
without bibnets or igraph. A value of `analysis`, `field`, `impact` or
`cluster` outside its list is refused by
[`match.arg()`](https://rdrr.io/r/base/match.arg.html), with an error of
base R's class. An argument bibnets refuses is refused by bibnets. With
`impact = "local"`, warns `scientometrics_no_local_citations` when no
paper is cited by another of the data.

## Details

Two documents are coupled when they cite the same reference (Kessler,
1963); the weight of their link is the number of references they share.
The network is built by bibnets (`document_network()`,
`author_network()` or `source_network()`, with `type = "coupling"`),
with its arguments `counting`, `similarity`, `threshold` and `min_occur`
under their own names. Scopus writes a reference as a formatted string,
and two papers share a reference only when the two strings are the same:
a reference written two ways is two references.
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
merges such variants first. Two authors (or sources) are coupled by the
number of distinct references their papers share, as bibnets counts it;
bibliometrix multiplies the papers of each that cite a reference.

The `n` entries with most links are kept
([`bibnets::filter_top()`](https://rdrr.io/pkg/bibnets/man/filter_top.html),
ties in alphabetical order of the entry; a document is named by its
`id`, or without one by its row, so that its ties are in the order of
the data), and the entries without a link are left out. The clusters are
the communities of the network weighted by `weight` (`cluster`, as in
bibliometrix's `networkPlot()`). An algorithm that draws random numbers
(louvain, leiden, leading_eigen, infomap) is run `runs` times from the
seeds `seed`, `seed + 1`, ..., and the partition with the highest
modularity is kept, as bibliometrix does for louvain and leiden; the
table `stability` says how far the runs agree. The others run once.
bibliometrix also computes a Salton-normalised copy of the network and
`community.repulsion`, which only place the nodes of its network
drawing; the map does not use them, so they are not arguments here.
`similarity = "none"` gives the network bibliometrix clusters.

The centrality of a cluster is 100 times the mean PageRank of its
members in the weighted network, \\(100 \bar{PR}\_k\\); as PageRank adds
to 1 over the network, the sizes of the clusters times their
centralities add to 100. Its impact is the mean normalised citation
score of its members: a paper's citations over the mean of the papers of
its year in the data, \\(c_i / \bar{c}\_{y(i)}\\) (Waltman, van Eck, van
Leeuwen, Visser & van Raan, 2011); for an author or a source, the mean
over its papers. bibliometrix leaves the members whose score is below 1
out of the mean (`impact_floor`), and gives a cluster without any an
impact of 0. `impact = "global"` divides the citations of the database
(`TC`); `"local"` the citations from the other papers of the data, found
by
[`bibnets::local_citations()`](https://rdrr.io/pkg/bibnets/man/local_citations.html),
which matches a reference to a paper by its identifier (`id`): it suits
data whose references are identifiers (OpenAlex) and finds nothing in
the formatted strings of Scopus. A paper with no local citation counts
as cited once (bibliometrix's rule). The map places the clusters by the
ranks of their centrality and impact, with dashed lines at the mean
ranks, as bibliometrix does.

A cluster is labelled by the `n_labels` keywords that most of its papers
carry (ties in alphabetical order), or, with `label_field = NULL`, by
its member of highest impact. Clusters with fewer than
`floor(minfreq * papers / 1000)` members are in the table with
`shown = FALSE` and are not drawn; their ranks are among all clusters,
as in bibliometrix.

What differs from bibliometrix, on purpose: bibliometrix leaves out of a
Scopus coupling network every document whose label does not start with a
letter A to Z (a name beginning with an accented letter, a digit or a
quote); it finds an author's papers with
[`regexpr()`](https://rdrr.io/r/base/grep.html), so `LI J` also takes
the papers of `LI JX`; it labels a cluster by a relevance rounded to one
decimal, which can reorder two keywords of equal or nearly equal
frequency; it reads the keywords of a source cluster from one paper of
each source; and it gives a paper without a year a score among the other
papers without one, where this function gives it none.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Aria, M., Misuraca, M., & Spano, M. (2020). Mapping the evolution of
social research and data science on 30 years of Social Indicators
Research. *Social Indicators Research*, 149(3), 803-831.
[doi:10.1007/s11205-020-02281-3](https://doi.org/10.1007/s11205-020-02281-3)

Kessler, M. M. (1963). Bibliographic coupling between scientific papers.
*American Documentation*, 14(1), 10-25.
[doi:10.1002/asi.5090140103](https://doi.org/10.1002/asi.5090140103)

Waltman, L., van Eck, N. J., van Leeuwen, T. N., Visser, M. S., & van
Raan, A. F. J. (2011). Towards a new crown indicator: Some theoretical
considerations. *Journal of Informetrics*, 5(1), 37-47.
[doi:10.1016/j.joi.2010.08.001](https://doi.org/10.1016/j.joi.2010.08.001)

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
  get_results(map, "documents")
  get_results(map, "stability")
  network_coupling(papers, analysis = "sources", minfreq = 0)
}
#> Coupling map of sources by references: 1 clusters, 2 sources
#>  cluster                       label size centrality impact rank_centrality
#>        1 CHATBOTS; DROPOUT; FEEDBACK    2         50  1.148               1
#>  rank_impact shown
#>            1  TRUE
#> 
#> sources:
#>  name cluster pagerank papers citations impact
#>   J A       1      0.5      3     5.000 0.8519
#>   J B       1      0.5      3     4.333 1.1481
#> 
#> stability:
#>  run seed clusters modularity nmi adjusted_rand kept
#>    1  123        1          0   1           NaN TRUE
```
