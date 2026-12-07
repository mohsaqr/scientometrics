# Measure the continuity of research themes between periods

Thematic evolution is the continuation, division, merger or
disappearance of themes over time. `theme_evolution()` detects the
themes of each period with
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
and measures the overlap between themes of consecutive periods by their
shared keywords, with the inclusion and stability indices. It also
measures the stability of the whole vocabulary between periods.

## Usage

``` r
theme_evolution(
  data,
  years,
  plus = FALSE,
  column = NULL,
  min_freq = 2,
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
  lineage_weight = 0.5,
  flow = c("lineage_strength", "inc_weighted", "inclusion", "stability",
    "pagerank_index"),
  min_flow = 0,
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

- years:

  Last year of each period except the last; one or more increasing
  years, such as `c(2015, 2020)`, from the first year of the papers to
  the year before the last.

- plus:

  Whether to analyse the Keywords Plus of the database (`ID`) in place
  of the author keywords (`DE`). Default `FALSE`.

- column:

  Column of terms in place of the keyword column, such as a column added
  by
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md).
  Default `NULL`.

- min_freq:

  Minimum number of papers of a keyword in a period; a non-negative
  number. Default 2, per thousand papers of the period.

- per_thousand:

  Whether `min_freq` is a number per thousand papers, with a minimum of
  2 papers. Default `TRUE`; `FALSE` gives a number of papers.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20. The estimates, the returned tables and the figure
  do not depend on `n`.

- terms:

  Number of keywords in the network of each period, those with most
  papers; an integer of at least 2, or `NULL`, `Inf` or `"all"` for all
  keywords. Default 250.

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

- lineage_weight:

  Weight of `inc_weighted` in `lineage_strength`, between 0 and 1.
  Default 0.5.

- flow:

  Index drawn as the width of the links in the figure:
  `"lineage_strength"` (default), `"inc_weighted"`, `"inclusion"`,
  `"stability"` or `"pagerank_index"`.

- min_flow:

  Minimum value of `flow` for a link in the figure; a non-negative
  number. Default 0. The tables contain all links.

- synonyms:

  Keywords merged before the analysis, and before `remove`: a data
  frame, or an `.xlsx` or `.csv` file, with columns `from` and `to`; or
  strings of the form `"TERM;SYNONYM 1;SYNONYM 2"`. Default `NULL`.

- size, repel:

  Arguments of the figure of
  [`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md);
  without effect on the figure of `theme_evolution()`.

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

A `scientometrics_result` with seven tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
themes of each period as blocks and the links as flows. The height of a
block is the larger of its total incoming and outgoing flow. Themes
without a flow of at least `min_flow` are not drawn.

`get_results(x, "evolution")`, one row per pair of linked themes:

- `period_from`, `from`, `from_name`: period, number and name of the
  earlier theme;

- `period_to`, `to`, `to_name`: the same of the later theme;

- `shared`, `words`: number of shared keywords and the keywords;

- `occurrences`: sum over the shared keywords of the smaller of the two
  numbers of papers;

- `inclusion`, `inc_weighted`, `stability`, `pagerank_index`,
  `lineage_strength`: the indices.

`get_results(x, "periods")`, one row per period:

- `period`, `first`, `last`: name, first and last year with papers;

- `papers`, `keywords`, `themes`: numbers of papers, distinct keywords
  and themes;

- `motor`, `niche`, `emerging_or_declining`, `basic`: number of themes
  in each quadrant.

`get_results(x, "themes")`, `"words"`, `"papers"` and `"stability"`, the
tables of
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
for all periods, with a first column `period`. In `"papers"`, the column
`paper` is the row among the papers of the period.

`get_results(x, "overlap")`, one row per pair of consecutive periods:

- `period_from`, `period_to`: the periods;

- `keywords_from`, `keywords_to`: numbers of distinct keywords;

- `shared`, `discontinued`, `new`: numbers of keywords in both periods,
  in the first only and in the second only;

- `stability`: stability index of the vocabulary;

- `percent_new`: `new` as a percentage of `keywords_to`.

## Periods

The first period extends from the first year of the papers to the first
of `years`. Each further period begins after one of `years` and extends
to the next, included; the last period extends to the last year of the
papers. The themes of a period are detected from its papers alone, with
a network of `terms` keywords and the same seeds in every period. With
`per_thousand = TRUE`, `min_freq` is a number per thousand papers of the
period.

## Overlap of themes

Let \\(A\\) and \\(B\\) be the sets of keywords, with at least
`min_freq` papers, of two themes of consecutive periods, and \\(k = \|A
\cap B\|\\) the number of shared keywords. Themes with \\(k \ge 1\\) are
linked.

- Inclusion index (`inclusion`): \\(k / \min(\|A\|, \|B\|)\\), the
  proportion of the keywords of the smaller theme that are shared.

- Weighted inclusion index (`inc_weighted`): \\(\sum\_{i \in A \cap B}
  \min(f\_{iA}, f\_{iB}) / \min(F_A, F_B)\\), where \\(f\_{iA}\\) and
  \\(f\_{iB}\\) are the numbers of papers with keyword \\(i\\) in the
  two periods, and \\(F_A\\) and \\(F_B\\) their sums over the keywords
  of each theme.

- Stability index (`stability`): \\(k / (\|A\| + \|B\| - k)\\), the
  Jaccard index of the two sets.

- PageRank index (`pagerank_index`): \\(\sqrt{\sum\_{i \in A \cap B}
  p\_{iA} p\_{iB} / (P_A P_B)}\\), where \\(p\_{iA}\\) and \\(p\_{iB}\\)
  are the PageRanks of keyword \\(i\\) in the networks of the two
  periods, and \\(P_A\\) and \\(P_B\\) their sums over the keywords of
  each theme, as in
  [`bibliometrix::thematicEvolution()`](https://rdrr.io/pkg/bibliometrix/man/thematicEvolution.html).

- Lineage strength (`lineage_strength`): the mean of `inc_weighted` and
  `pagerank_index`, weighted by `lineage_weight` and
  `1 - lineage_weight`.

## Stability of the vocabulary

For two consecutive periods with \\(V_1\\) and \\(V_2\\) distinct
keywords, of which \\(V\_{12}\\) occur in both, the stability index is
the Jaccard index, \$\$\frac{V\_{12}}{V_1 + V_2 - V\_{12}}.\$\$ All
keywords of a period are included, regardless of `terms` and `min_freq`.

## Interpretation

All indices range from 0 to 1. The inclusion index is 1 when the smaller
theme is contained in the larger, and the stability index is 1 for
identical themes. The PageRank index is 1 only for identical themes of
one keyword; for identical themes of \\(m\\) keywords with equal
PageRank it is \\(1 / \sqrt{m}\\). The PageRank index and the lineage
strength therefore tend to be lower for large themes. A theme linked to
several later themes divides; several themes linked to one later theme
merge. A rising stability of the vocabulary indicates an increasingly
shared terminology.

## Assumptions

- The themes of each period depend on the algorithm and the seeds, as
  described in
  [`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md);
  the column `seed_stability` of the table `"themes"` and the table
  `"stability"` report this dependence. The links inherit it.

- Papers without a year are excluded, with a message.

- Periods with few papers have small themes, because few keywords reach
  `min_freq`.

- Variants of a keyword are separate keywords unless merged with
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  or `synonyms`.

## Conditions

- Error `scientometrics_bad_input`: invalid data or argument; missing
  column; no paper with a year; `years` not increasing or outside the
  years of the papers; a period without a theme or with fewer than two
  keywords; no keyword shared between themes of consecutive periods.

- Error `scientometrics_missing_package`: bibnets or igraph is not
  installed.

- Warning `scientometrics_renamed`: an argument under its earlier name.

## See also

[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
for the map of one period,
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
for the keywords year by year.

## Examples

``` r
papers <- data.frame(
  DE = c("MOOC;DROPOUT;PREDICTION", "MOOC;DROPOUT", "FEEDBACK;ASSESSMENT",
         "FEEDBACK;ASSESSMENT;MOOC", "MOOC;DROPOUT;FEEDBACK", "MOOC;PREDICTION",
         "ASSESSMENT;FEEDBACK;WRITING", "WRITING;FEEDBACK"),
  PY = c(2018, 2018, 2019, 2019, 2022, 2022, 2023, 2023)
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
  evolution <- theme_evolution(papers, years = 2020, min_freq = 1, per_thousand = FALSE)
  evolution
  get_results(evolution, "periods")
  get_results(evolution, "overlap")
  plot(evolution)
}
#> theme_evolution, 2018-2019: 5 words in 2 clusters; 0 words with fewer than 1 papers are left out of the measures
#> theme_evolution, 2022-2023: 6 words in 2 clusters; 0 words with fewer than 1 papers are left out of the measures
```
