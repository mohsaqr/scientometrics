# Map the themes of a field by their centrality and density: Callon's strategic diagram

`theme_map()` finds the themes of a field as clusters of its keyword
co-occurrence network and places each theme by its centrality (how
strongly its words are linked to the words of the other themes) and its
density (how strongly its words are linked to each other). It answers
which themes drive a field and which are on its margins: motor themes
(central and dense), niche themes (dense, not central), basic themes
(central, not dense) and emerging or declining themes (neither). This is
the analysis of
[`bibliometrix::thematicMap()`](https://rdrr.io/pkg/bibliometrix/man/thematicMap.html)
(Aria & Cuccurullo, 2017), with every choice it makes inside as an
argument here.

## Usage

``` r
theme_map(
  data,
  plus = FALSE,
  column = NULL,
  min_freq = 5,
  per_thousand = TRUE,
  n = 20,
  terms = 250,
  counting = "full",
  similarity = "association",
  threshold = 0,
  min_occur = 1L,
  cluster = c("louvain", "leiden", "walktrap", "fast_greedy", "leading_eigen", "infomap",
    "spinglass", "edge_betweenness", "optimal", "none"),
  cluster_on = c("count", "weight"),
  resolution = NULL,
  runs = 10,
  seed = 1234,
  label_weight = 0.5,
  n_labels = 1,
  assign_threshold = 0.5,
  synonyms = NULL,
  size = 0.5,
  repel = TRUE,
  sep = ";",
  span = NULL,
  remove = NULL,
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

- plus:

  `TRUE` reads the Keywords Plus of the database (`ID`, bibliometrix's
  default) in place of the authors' keywords (`DE`). Default `FALSE`.

- column:

  The column that holds the terms, in place of the field's own: for
  instance a column written by
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md).
  Default `NULL`.

- min_freq:

  The fewest papers a word is kept with in the measures and the names.
  Default 5, per thousand papers (see `per_thousand`).

- per_thousand:

  Read `min_freq` per thousand papers, with a floor of 2, as
  bibliometrix does? Default `TRUE`. `FALSE` reads it as papers.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document, as everywhere in the package: a whole number of 1
  or more, or `Inf` or `"all"` for every row. Default 20. Every theme is
  computed, returned and drawn whatever `n`: the map places each theme
  against all the others, so none can be left out of it. The size of the
  network is `terms`.

- terms:

  How many terms the network is built from: those with most papers (the
  `top_n` of
  [`bibnets::keyword_network()`](https://rdrr.io/pkg/bibnets/man/keyword_network.html),
  the `n` of bibliometrix). A whole number of 2 or more, or `NULL`,
  `Inf` or `"all"` for every term. Default 250, as bibliometrix. Up to
  version 0.2.5 this was `n`.

- counting, similarity, threshold, min_occur:

  The network, as in
  [`bibnets::keyword_network()`](https://rdrr.io/pkg/bibnets/man/keyword_network.html):
  how a paper counts (default `"full"`), the proportion a link is put in
  (default `"association"`; `"none"` keeps the counts), the smallest
  weight kept (default 0) and the fewest papers a term is read with
  (default 1).

- cluster:

  The algorithm of igraph: `"louvain"` (default), `"leiden"`,
  `"walktrap"`, `"fast_greedy"`, `"leading_eigen"`, `"infomap"`,
  `"spinglass"`, `"edge_betweenness"`, `"optimal"` or `"none"` (one
  cluster).

- cluster_on:

  The link weights the clusters are found on: `"count"` (default, the
  papers two words share, as bibliometrix) or `"weight"` (after
  `counting` and `similarity`).

- resolution:

  The resolution of louvain and leiden, one positive number. Default
  `NULL`: bibliometrix's, 1 for louvain and 0.75 for leiden.

- runs:

  How many seeds the clusters are found from. Default 10.

- seed:

  The first seed, one whole number that an integer holds (up to
  2,147,483,647); the last seed, `seed + runs - 1`, must be one too, or
  the call stops with an error of class `scientometrics_bad_input`.
  Default 1234, as bibliometrix.

- label_weight:

  The weight of the share of papers against the PageRank in a word's
  score, from 0 to 1. Default 0.5, bibliometrix's `alpha`.

- n_labels:

  How many words `label` joins. Default 1.

- assign_threshold:

  The least share a paper is assigned to a theme with, above 0 and at
  most 1. Default 0.5.

- synonyms:

  Terms to write as one before the network is built: a data frame (or an
  `.xlsx` or `.csv` file) with columns `from` and `to`, or strings in
  bibliometrix's form, `"TERM;SYNONYM 1;SYNONYM 2"`. Default `NULL`:
  none. Applied before `remove`; a message counts the synonyms found.

- size:

  The largest bubble of the figure, relative (bibliometrix's `size`).
  Default 0.5.

- repel:

  Keep the labels of the figure apart (with ggrepel when it is
  installed)? Default `TRUE`.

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

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top_n` for `terms`. Any
  other argument is refused.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`.
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
gives its tables by name, each a data frame:

- `get_results(x, "themes")` (also `as.data.frame(x)`): one row per
  theme, most papers first: `cluster` (its number), `name`, `label`,
  `words` (its kept words), `frequency` (the sum of their papers),
  `centrality`, `density`, `rank_centrality`, `rank_density` (average
  ranks, 1 = lowest), `quadrant` (`"motor"`, `"niche"`,
  `"emerging or declining"` or `"basic"`) and `seed_stability`.

- `get_results(x, "words")`: one row per word of the network: `word`,
  `cluster`, `name` (of its theme; both `NA` for a cluster whose words
  are all left out), `papers`, `share_of_cluster`, `pagerank`, `score`
  and `kept` (has `min_freq` papers).

- `get_results(x, "links")`: one row per link of the network: `from`,
  `to`, `weight`, `count` (as bibnets returns them), `from_cluster`,
  `to_cluster`, `kept` (both ends kept) and `within` (both ends in one
  theme).

- `get_results(x, "papers")`: one row per paper: `paper` (its row),
  `label` (`SR`), `doi`, `year`, `citations`, `terms` (its kept words),
  `pagerank` (theirs, summed), `cluster`, `name` and `share` (`NA` when
  not assigned).

- `get_results(x, "shares")`: one row per paper and theme it has words
  of: `paper`, `cluster`, `name` and `share` (the shares of a paper add
  to 1).

- `get_results(x, "stability")`: one row per run: `run`, `seed`,
  `clusters`, `modularity`, `adjusted_rand` and `nmi` (agreement with
  the kept partition) and `kept`.

`plot(x)` draws the map. Raises `scientometrics_bad_input` for a bad
`data` or argument (`terms` below 2 among them), a missing column, bad
`synonyms`, no paper with two terms, a network of fewer than two terms
or without links, and no word with `min_freq` papers;
`scientometrics_missing_package` without bibnets or igraph. A `cluster`
that is not one of the names is refused by
[`match.arg()`](https://rdrr.io/r/base/match.arg.html), and an unknown
`counting` or `similarity` by bibnets.

## Details

**The network.**
[`bibnets::keyword_network()`](https://rdrr.io/pkg/bibnets/man/keyword_network.html)
builds it, with bibnets' own arguments under their own names:
`counting`, `similarity`, `threshold`, `min_occur` and `top_n`, which is
`terms` here. bibliometrix takes the 250 most frequent terms (its `n`,
`terms = 250` here) and puts each co-occurrence `c_ij` in proportion to
the papers of the two terms, `c_ij / (c_i c_j)`: that is bibnets'
`similarity = "association"` with `counting = "full"`, the defaults
here, which give the same weights to the last digit. bibnets'
`"equivalence"`, `c_ij^2 / (c_i c_j)`, is bibliometrix's
`"equivalence"`. bibnets ranks the terms for `terms` by their papers;
bibliometrix by their appearances, so a term written twice in one paper
counts twice there: near the 250th term the two may keep different
terms.

**The clusters.** igraph finds them on the network weighted by the
papers two words share (`cluster_on = "count"`, as bibliometrix clusters
the counts, not the proportions); `cluster_on = "weight"` clusters the
weights of `similarity`. Louvain (Blondel et al., 2008) and Leiden
(Traag et al., 2019) start from chance: the clusters are found from
`runs` seeds, `seed`, `seed + 1`, ..., and the partition of highest
modularity is kept, as bibliometrix does (10 runs from seed 1234).
Leiden uses modularity, 3 iterations and a resolution of 0.75, as in
bibliometrix; Louvain a resolution of 1. The other algorithms use the
partition of `seed`, and a deterministic one (walktrap, fast greedy,
edge betweenness, optimal) is run once. The random state of the session
is restored after. The table `"stability"` holds every run beside the
kept one, and the column `seed_stability` says for each theme how far
its words are found together again in the other runs (the mean, over the
runs, of the best Jaccard index with a cluster of that run; 1 = found as
it is every time).

**The measures** (Callon et al., 1991; Cobo et al., 2011). Only the
words with at least `min_freq` papers count. bibliometrix reads
`min_freq` per thousand papers,
`max(2, floor(min_freq * papers / 1000))` (`per_thousand = TRUE`);
`per_thousand = FALSE` reads it as papers. With `w_ij` the weight of the
link between words `i` and `j`, the centrality of a theme `T` is the sum
of the weights of the links between its words and the words of other
themes, and its density is 100 times the sum of the weights of the links
among its own words, over its number of words: \$\$c_T = \sum\_{i \in T,
j \notin T} w\_{ij}, \qquad d_T = 100 \frac{\sum\_{i, j \in T, i \< j}
w\_{ij}}{\|T\|}.\$\$ The map places the themes by their ranks (average
ranks for ties), and the quadrant is read against the mean rank: above
the mean is central, or dense. A theme on the mean counts as below it.

Where this differs from bibliometrix 5.5.0, on purpose: bibliometrix
reads the upper triangle of the similarity matrix and gives each link
between two themes to the theme of its more frequent word only, so a
link adds to the centrality of one of its two themes; here it adds to
both, as Callon defines it. bibliometrix also counts in the density the
diagonal of the matrix, `1 / c_i` for each word, which is not a link;
here it does not. On the same network and clusters the two give the same
numbers once these two steps are made alike (see the tests).

**The names.** Each word has a score,
`100 * (label_weight * s + (1 - label_weight) * p)`, where `s` is its
papers over those of all the words of its cluster and `p` its PageRank
in the network (Brin & Page, 1998; damping 0.85); a theme is named by
its kept word of highest score, and `label` joins its `n_labels` best.

**The papers.** A paper's kept words each bring their PageRank over
their papers to their theme; the paper is assigned to the theme with the
largest share when the share is at least `assign_threshold` (0.5, as in
bibliometrix), and is not assigned otherwise.

What bibliometrix does that is not done here: `stemming` and `ngrams`
apply in bibliometrix only to terms taken from titles or abstracts. To
map such terms, write them to a column with
[`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md)
(which has `ngrams`) and pass that `column`. `community.repulsion`
places the nodes of bibliometrix's drawing of the network and has no
bearing on the map. bibliometrix's `subgraphs = TRUE` returns the
network of each cluster: the table `"links"` holds every link with the
clusters of its two ends. The words of a theme are read as they are
written (in capitals); two spellings of one keyword are two words unless
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
or `synonyms` merges them first.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
Fast unfolding of communities in large networks. *Journal of Statistical
Mechanics: Theory and Experiment*, 2008(10), P10008.
[doi:10.1088/1742-5468/2008/10/P10008](https://doi.org/10.1088/1742-5468/2008/10/P10008)

Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual
Web search engine. *Computer Networks and ISDN Systems*, 30(1-7),
107-117.
[doi:10.1016/S0169-7552(98)00110-X](https://doi.org/10.1016/S0169-7552%2898%2900110-X)

Callon, M., Courtial, J. P., & Laville, F. (1991). Co-word analysis as a
tool for describing the network of interactions between basic and
technological research: The case of polymer chemistry. *Scientometrics*,
22(1), 155-205.
[doi:10.1007/BF02019280](https://doi.org/10.1007/BF02019280)

Cobo, M. J., Lopez-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
(2011). An approach for detecting, quantifying, and visualizing the
evolution of a research field: A practical application to the Fuzzy Sets
Theory field. *Journal of Informetrics*, 5(1), 146-166.
[doi:10.1016/j.joi.2010.10.002](https://doi.org/10.1016/j.joi.2010.10.002)

Traag, V. A., Waltman, L., & van Eck, N. J. (2019). From Louvain to
Leiden: Guaranteeing well-connected communities. *Scientific Reports*,
9, 5233.
[doi:10.1038/s41598-019-41695-z](https://doi.org/10.1038/s41598-019-41695-z)

## See also

[`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md)
for the themes period by period,
[`theme_structure()`](https://pak.dynasite.org/scientometrics/reference/theme_structure.md)
for a map of the terms by correspondence analysis,
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
and
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the keyword network,
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
to merge spellings first.

## Examples

``` r
papers <- data.frame(
  DE = c("MOOC;DROPOUT;PREDICTION", "MOOC;DROPOUT", "MOOC;PREDICTION;DROPOUT",
         "FEEDBACK;ASSESSMENT;WRITING", "FEEDBACK;ASSESSMENT", "WRITING;FEEDBACK;MOOC"),
  PY = c(2020, 2021, 2021, 2022, 2022, 2023)
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
  themes <- theme_map(papers, min_freq = 1, per_thousand = FALSE)
  themes
  get_results(themes, "words")
  get_results(themes, "papers")
  # The raw counts in place of the association strength.
  counted <- theme_map(papers, min_freq = 1, per_thousand = FALSE, similarity = "none")
  get_results(counted, "themes")
  plot(themes)
}
#> theme_map: 6 words in 2 clusters; 0 words with fewer than 1 papers are left out of the measures
#> theme_map: 6 words in 2 clusters; 0 words with fewer than 1 papers are left out of the measures
```
