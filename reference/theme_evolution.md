# Follow the themes of a field from one period to the next

`theme_evolution()` cuts the papers into periods at `years`, maps the
themes of each period with
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md),
and links each theme of a period to the themes of the next period that
share words with it. It answers which themes continue, split, merge or
vanish over time, with the measures of
[`bibliometrix::thematicEvolution()`](https://rdrr.io/pkg/bibliometrix/man/thematicEvolution.html)
(Aria & Cuccurullo, 2017): the inclusion index, the weighted inclusion
index, the stability index and the PageRank index (Cobo et al., 2011).
It also sets the whole keyword vocabulary of consecutive periods side by
side.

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- years:

  The years that cut the periods: one or more, increasing, each from the
  first year of the papers to the year before the last.

- plus:

  `TRUE` reads the Keywords Plus of the database (`ID`, bibliometrix's
  default) in place of the authors' keywords (`DE`). Default `FALSE`.

- column:

  The column that holds the terms, in place of the field's own: for
  instance a column written by
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md).
  Default `NULL`.

- min_freq:

  The fewest papers a word is kept with in each period. Default 2, per
  thousand papers of the period.

- per_thousand:

  Read `min_freq` per thousand papers, with a floor of 2, as
  bibliometrix does? Default `TRUE`. `FALSE` reads it as papers.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. Every link is computed, returned and drawn
  whatever `n`; a theme takes one row per link it has, so the table of
  links is longer than the number of themes. The size of the network of
  each period is `terms`.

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

- lineage_weight:

  The weight of `inc_weighted` against `pagerank_index` in
  `lineage_strength`, from 0 to 1. Default 0.5.

- flow:

  The measure the figure draws the flows by: `"lineage_strength"`
  (default), `"inc_weighted"`, `"inclusion"`, `"stability"` or
  `"pagerank_index"`.

- min_flow:

  Flows weaker than this are not drawn, 0 or more. Default 0: all.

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

- `get_results(x, "evolution")` (also `as.data.frame(x)`): one row per
  link between a theme of a period and a theme of the next:
  `period_from`, `from` (the theme's `cluster` in that period),
  `period_to`, `to`, `from_name`, `to_name`, `shared` (words in common),
  `words` (them, joined by `"; "`), `occurrences` (the sum of the
  smaller papers of each shared word), `inclusion`, `inc_weighted`,
  `stability`, `pagerank_index` and `lineage_strength`.

- `get_results(x, "periods")`: one row per period: `period`, `first`,
  `last` (years), `papers`, `keywords` (all the distinct keywords of the
  period), `themes`, and the themes of each kind: `motor`, `niche`,
  `emerging_or_declining` and `basic`.

- `get_results(x, "themes")`, `"words"`, `"papers"` and `"stability"`:
  the tables of
  [`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
  for every period, stacked, with a first column `period`.

- `get_results(x, "overlap")`: one row per pair of consecutive periods:
  `period_from`, `period_to`, `keywords_from`, `keywords_to`, `shared`
  (keywords of both), `discontinued` (of the first only), `new` (of the
  second only), `stability` and `percent_new` (of the keywords of the
  second period).

`plot(x)` draws the flows. Raises `scientometrics_bad_input` for a bad
`data` or argument, `years` that are not increasing or not inside the
years of the papers, data without years, a period without a theme or
with fewer than two terms, and no theme of a period sharing a word with
a theme of the next; `scientometrics_missing_package` without bibnets or
igraph. A `flow` or `cluster` that is not one of the names is refused by
[`match.arg()`](https://rdrr.io/r/base/match.arg.html).

## Details

**The periods** are those of bibliometrix: from the first year to the
first of `years`, then from each of `years` (excluded) to the next
(included), and from the last of `years` (excluded) to the last year.
Papers without a year are left out, and a message says how many. Each
period is mapped on its own papers, with the arguments of
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md);
with `per_thousand = TRUE`, `min_freq` is read per thousand papers of
the period (bibliometrix's `minFreq`, default 2).

**The links.** Two themes of consecutive periods are linked when their
kept words share at least one word. For themes `A` and `B` with `k`
words in common (Cobo et al., 2011):

- `inclusion` = `k / min(|A|, |B|)`, the words in common over the words
  of the smaller theme;

- `inc_weighted` = the sum over the shared words of the smaller of their
  papers in the two periods, over the smaller of the two themes' papers;

- `stability` = `k / (|A| + |B| - k)`, the Jaccard index of the two sets
  of words;

- `pagerank_index` = `sqrt(sum(p_a p_b) / (P_A P_B))`, with `p_a`, `p_b`
  the PageRank of a shared word in each period and `P_A`, `P_B` the
  summed PageRank of the kept words of each theme, as bibliometrix
  computes it;

- `lineage_strength` =
  `lineage_weight * inc_weighted + (1 - lineage_weight) * pagerank_index`,
  which bibliometrix draws the flows by.

**The vocabulary.** The table `"overlap"` is the overlapping map of Cobo
et al. (2011, section 3.3) as a table: for each pair of consecutive
periods, the distinct keywords of each (all of them, read in capitals,
not only those kept for the maps), those of both, of the first only and
of the second only, and the stability index of Small (1977) and Braam et
al. (1991), `shared / (keywords_from + keywords_to - shared)`. One that
rises says the field consolidates its terminology.

**The figure** draws the links as flows of width `flow` (default
`lineage_strength`, as bibliometrix's `plotThematicEvolution()`) between
the themes of each period, drawn as blocks as tall as the larger of
their flows in and out; flows below `min_flow` are not drawn, nor a
theme without a flow. bibliometrix also colours lineages of themes (its
`assignEvolutionColors()`); that colouring is for the eye only, not a
measure, and is not built here: each block is named instead.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Braam, R. R., Moed, H. F., & van Raan, A. F. J. (1991). Mapping of
science by combined co-citation and word analysis. II: Dynamical
aspects. *Journal of the American Society for Information Science*,
42(4), 252-266.
[doi:10.1002/(SICI)1097-4571(199105)42:4\<252::AID-ASI2\>3.0.CO;2-G](https://doi.org/10.1002/%28SICI%291097-4571%28199105%2942%3A4%3C252%3A%3AAID-ASI2%3E3.0.CO%3B2-G)

Cobo, M. J., Lopez-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
(2011). An approach for detecting, quantifying, and visualizing the
evolution of a research field: A practical application to the Fuzzy Sets
Theory field. *Journal of Informetrics*, 5(1), 146-166.
[doi:10.1016/j.joi.2010.10.002](https://doi.org/10.1016/j.joi.2010.10.002)

Small, H. G. (1977). A co-citation model of a scientific specialty: A
longitudinal study of collagen research. *Social Studies of Science*,
7(2), 139-166.
[doi:10.1177/030631277700700202](https://doi.org/10.1177/030631277700700202)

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
