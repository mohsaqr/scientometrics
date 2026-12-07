# Map research themes by Callon centrality and density

A theme is a community of keywords that occur on the same papers.
`theme_map()` detects the themes of a corpus in its keyword
co-occurrence network and estimates the centrality and density of each
theme. The strategic diagram places the themes by both measures in four
quadrants: motor, basic, niche, and emerging or declining themes.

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

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- plus:

  Whether to analyse the Keywords Plus of the database (`ID`) in place
  of the author keywords (`DE`). Default `FALSE`.

- column:

  Column of terms in place of the keyword column, such as a column added
  by
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md).
  Default `NULL`.

- min_freq:

  Minimum number of papers of a keyword in the measures and the names; a
  non-negative number. Default 5, per thousand papers.

- per_thousand:

  Whether `min_freq` is a number per thousand papers, with a minimum of
  2 papers. Default `TRUE`; `FALSE` gives a number of papers.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20. The estimates, the returned tables and the figure
  do not depend on `n`.

- terms:

  Number of keywords in the network, those with most papers; an integer
  of at least 2, or `NULL`, `Inf` or `"all"` for all keywords. Default
  250.

- counting:

  Contribution of a paper to a link: `"full"` (default), `"fractional"`,
  `"paper"` or `"strength"`, as defined in
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).

- similarity:

  Normalisation of the link weights: `"association"` (default),
  `"cosine"`, `"jaccard"`, `"inclusion"`, `"equivalence"` or `"none"`,
  as defined in
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).

- threshold:

  Minimum weight of a link after normalisation. Default 0.

- min_occur:

  Minimum number of papers of a keyword in the network. Default 1.

- cluster:

  Algorithm of community detection:

  - `"louvain"` (default) or `"leiden"`;

  - `"leading_eigen"`, `"infomap"` or `"spinglass"`, which requires a
    connected network;

  - `"walktrap"`, `"fast_greedy"`, `"edge_betweenness"` or `"optimal"`;

  - `"none"`: all keywords in one theme.

- cluster_on:

  Link weights for community detection and PageRank: `"count"`
  (default), the number of papers with both keywords, or `"weight"`, the
  weight after `counting` and `similarity`.

- resolution:

  Resolution of the Louvain and Leiden algorithms; a positive number.
  Default `NULL`, 1 for Louvain and 0.75 for Leiden.

- runs:

  Number of seeds; a positive integer. Default 10.

- seed:

  First seed; an integer. `seed + runs - 1` is at most 2,147,483,647.
  Default 1234.

- label_weight:

  Weight \\(\alpha\\) of the share of papers in the score of a keyword,
  between 0 and 1. Default 0.5.

- n_labels:

  Number of keywords in `label`, the highest scores first; a positive
  integer. Default 1.

- assign_threshold:

  Minimum share for the assignment of a paper to a theme, above 0 and at
  most 1. Default 0.5.

- synonyms:

  Keywords merged before the analysis, and before `remove`: a data
  frame, or an `.xlsx` or `.csv` file, with columns `from` and `to`; or
  strings of the form `"TERM;SYNONYM 1;SYNONYM 2"`. Default `NULL`.

- size:

  Relative size of the largest bubble of the figure; a positive number.
  Default 0.5.

- repel:

  Whether overlapping labels of the figure are separated, with ggrepel
  where installed. Default `TRUE`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Keywords excluded from the analysis, such as the search terms of the
  study; a character vector, or a data frame or file whose first column
  contains them. Whole keywords are matched, regardless of capitals and
  spacing. Default `NULL`.

- ...:

  The earlier name `top_n` of `terms`, accepted with a warning. Other
  arguments are an error.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default) or `TRUE`.

## Value

A `scientometrics_result` with six tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
strategic diagram, with bubbles proportional in area to `frequency`.

`get_results(x, "themes")`, one row per theme, highest frequency first:

- `cluster`, `name`, `label`: number, name and leading keywords;

- `words`: number of keywords with at least `min_freq` papers;

- `frequency`: sum of the numbers of papers of these keywords;

- `centrality`, `density`: Callon centrality and density;

- `rank_centrality`, `rank_density`: ranks, 1 for the lowest value;

- `quadrant`: `"motor"`, `"niche"`, `"emerging or declining"` or
  `"basic"`;

- `seed_stability`: agreement across runs, at most 1.

`get_results(x, "words")`, one row per keyword of the network:

- `word`, `papers`: the keyword and its number of papers;

- `cluster`, `name`: the theme; `NA` for a community without a keyword
  of `min_freq` papers;

- `share_of_cluster`, `pagerank`, `score`: \\(s_i\\), \\(p_i\\) and the
  score;

- `kept`: whether the keyword has at least `min_freq` papers.

`get_results(x, "links")`, one row per link:

- `from`, `to`, `weight`, `count`: the keywords, the weight and the
  number of papers with both;

- `from_cluster`, `to_cluster`: the themes of the keywords;

- `kept`: whether both keywords have at least `min_freq` papers;

- `within`: whether both are in one theme.

`get_results(x, "papers")`, one row per paper analysed:

- `paper`: row among the papers analysed, after `span` and `drop`;

- `label`, `doi`, `year`, `citations`: `SR`, `DI`, `PY` and `TC`; `NA`
  without the column;

- `terms`, `pagerank`: number of retained keywords and sum of their
  PageRank;

- `cluster`, `name`, `share`: the theme assigned and its share; `NA`
  without an assignment.

`get_results(x, "shares")`, one row per paper and theme: `paper`,
`cluster`, `name` and `share`. The shares of a paper sum to 1.

`get_results(x, "stability")`, one row per run:

- `run`, `seed`, `clusters`, `modularity`: number, seed, number of
  communities and modularity;

- `adjusted_rand`, `nmi`: agreement with the partition retained;

- `kept`: whether the partition is the one retained.

## Network

Two keywords are linked when both occur on the same paper. With
\\(c\_{ij}\\) the number of papers with keywords \\(i\\) and \\(j\\),
and \\(c_i\\) the number of papers with keyword \\(i\\), the default
weight is the association strength, \$\$w\_{ij} = \frac{c\_{ij}}{c_i
c_j}.\$\$ The network contains the `terms` keywords with most papers and
is built with
[`bibnets::keyword_network()`](https://rdrr.io/pkg/bibnets/man/keyword_network.html).

## Community detection

The communities are detected with igraph in the network weighted by the
co-occurrence counts \\(c\_{ij}\\) (`cluster_on = "count"`), or by
\\(w\_{ij}\\) (`cluster_on = "weight"`). The Louvain method, the
default, and the Leiden algorithm (three iterations) maximise modularity
from a random start. Each is run from the seeds `seed`, `seed + 1`, ...,
`seed + runs - 1`, and the partition with the highest modularity,
computed at resolution 1, is retained. `"leading_eigen"`, `"infomap"`
and `"spinglass"` are run from the same seeds, and the partition of the
first is retained. The other algorithms are deterministic and run once.
The random state of the session is unchanged.

## Centrality and density

Centrality is the strength of the links of a theme to the other themes;
density is the strength of the links within the theme. For a theme
\\(T\\) with \\(\|T\|\\) keywords, \$\$c_T = \sum\_{i \in T, j \notin T}
w\_{ij},\$\$ \$\$d_T = 100 \\, \frac{\sum\_{i, j \in T, i \< j}
w\_{ij}}{\|T\|}.\$\$ Only keywords with at least `min_freq` papers enter
both sums and \\(\|T\|\\). With `per_thousand = TRUE` and \\(N\\)
papers, the minimum is \\(\max(2, \lfloor \mathrm{min\\\_freq} \\, N /
1000 \rfloor)\\) papers.

[`bibliometrix::thematicMap()`](https://rdrr.io/pkg/bibliometrix/man/thematicMap.html)
(version 5.5.0) adds a link between two themes to the centrality of one
of them only, and includes the diagonal of the similarity matrix, \\(1 /
c_i\\), in the density.

## Quadrants

Themes are ranked by centrality and by density, with average ranks for
ties. A rank above the mean rank is high; a rank equal to the mean is
low.

|                              |            |         |
|------------------------------|------------|---------|
| Quadrant                     | Centrality | Density |
| Motor themes                 | high       | high    |
| Basic themes                 | high       | low     |
| Niche themes                 | low        | high    |
| Emerging or declining themes | low        | low     |

## Names and papers

The score of keyword \\(i\\) in its community is \$\$100 \\, (\alpha
s_i + (1 - \alpha) p_i),\$\$ where \\(s_i\\) is the number of papers
with the keyword divided by the sum of these numbers over the community,
\\(p_i\\) is the PageRank in the network used for community detection
(damping factor 0.85), and \\(\alpha\\) is `label_weight`. The keyword
with the highest score names the theme.

The share of a theme in a paper is the sum of \\(p_i / c_i\\) over the
keywords of the paper in the theme, divided by the sum over all its
retained keywords. A paper is assigned to the theme with the largest
share when this share is at least `assign_threshold`.

## Interpretation

- The quadrants express positions relative to the other themes of the
  same map. The quadrant of emerging or declining themes gives no
  evidence of change over time;
  [`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md)
  compares periods. A single theme is always in this quadrant.

- `seed_stability` is the mean, over all runs, of the largest Jaccard
  index between the keywords of the theme and a community of the run.
  The value 1 indicates the same community in every run. The mean
  includes the run retained, and is therefore 1 for a single run.

- The table `"stability"` gives the agreement of each run with the
  partition retained, as the adjusted Rand index and the normalised
  mutual information, both 1 for identical partitions. Low values
  indicate a network without a single clear partition.

## Assumptions

- The themes depend on the algorithm, the seeds, the number of runs, the
  resolution and the number of terms.

- Keywords are compared in capitals. Other variants of a keyword are
  separate keywords unless merged with
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  or `synonyms`.

- Papers with fewer than two keywords contribute no links.

- `"edge_betweenness"` interprets link weights as distances, so that a
  strong link is a long distance.

## Conditions

- Error `scientometrics_bad_input`: invalid data or argument; missing
  column; invalid `synonyms`; no paper with two keywords; a network with
  fewer than two keywords or without links; `"spinglass"` with an
  unconnected network; no keyword with `min_freq` papers.

- Error `scientometrics_missing_package`: bibnets or igraph is not
  installed.

- An unknown `counting` or `similarity` is an error of bibnets, without
  a class of this package.

- Warning `scientometrics_renamed`: an argument under its earlier name.

- Messages report the numbers of keywords and communities, and the
  keywords below `min_freq`.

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
