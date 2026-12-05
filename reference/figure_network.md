# Draw a network of authors, keywords, countries, institutions or sources

`figure_network()` draws a bibliometric network. Given the papers, it
draws the network bibnets builds for a field (the authors who write
together, the keywords used together, the countries or institutions that
collaborate) on a circle, as a `ggplot`. Given a network, as
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
returns it, or links, it draws them with
[`cograph::splot()`](https://sonsoles.me/cograph/reference/splot.html),
with the communities of the nodes when asked.

## Usage

``` r
figure_network(
  data,
  network = c("authors", "keywords", "keywords_plus", "countries", "institutions",
    "sources"),
  counting = "full",
  similarity = "none",
  threshold = 0,
  min_occur = 1L,
  n = 20,
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  communities = FALSE,
  ...,
  drop = NULL
)
```

## Arguments

- data:

  The papers: a bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame. Or a network to draw: one built by
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md),
  links (a data frame with `from` and `to`), a matrix of weights or an
  igraph graph.

- network:

  For papers, the nodes: `"authors"` (default), `"keywords"`,
  `"keywords_plus"`, `"countries"`, `"institutions"` or `"sources"`,
  each built by its bibnets function as in
  [`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md).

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
  `"all"` keeps every entry. Default 20, so that the figure can be read.
  For papers only.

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

- communities:

  For a network: colour the nodes by their community? `FALSE` (default):
  one colour. `TRUE`: the communities
  [`cograph::communities()`](https://sonsoles.me/cograph/reference/communities.html)
  finds with `"louvain"`. Or the name of another of its methods, such as
  `"walktrap"`, `"fast_greedy"`, `"leiden"` or `"infomap"`. Not used for
  papers.

- ...:

  For a network or links: any argument of
  [`cograph::splot()`](https://sonsoles.me/cograph/reference/splot.html),
  such as `layout`, `groups`, `node_size_range` or `edge_alpha`; it
  comes before the style the network carries. Not used for papers.
  `top_n`, the earlier name of `n`, is taken for this version with a
  warning of class `scientometrics_renamed`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

From the papers, a `ggplot` of three layers: the links as paths (two
halves per link, their data holding `value`, the weight of the link),
the entries as points, one per entry with a link, and their names. For a
network, links, a matrix or an igraph graph, the `cograph_network` that
was drawn, invisibly.

Raises `scientometrics_bad_input` for a bad `data`, a field that is not
in the data, a network with no link, and a `communities` that is not
`TRUE`, `FALSE` or one method name; `scientometrics_missing_package`
without bibnets (for papers or links) or cograph (for a network). An
argument bibnets refuses is refused by bibnets, and one cograph refuses
by cograph.

## Details

**From the papers.** The network is `network_of(data, network, ...)`,
built by bibnets with the `counting`, `similarity`, `threshold`,
`min_occur` and `n` (the `top_n` of bibnets) given here, with the same
meaning, and drawn as it comes back: every link is a line as wide as its
`weight`, and every entry that has a link is a point. A message states
the arguments used and what was drawn. The entry with most weight (the
sum of the weights of its links) is at the top and the others follow
clockwise round the circle; a line bends towards the middle and takes
the colour of each of its two ends for half its way. It is a figure of
who is tied to whom and how strongly, not a layout that puts close
collaborators near each other. `communities` and `...` are not used
here.

**A network of networks().** `figure_network(x)` draws `x` with
[`cograph::splot()`](https://sonsoles.me/cograph/reference/splot.html).
The network carries the style of a bibliometric figure (cograph's Gephi
layout, small nodes sized by the weight of their links, or by the times
they are cited in a citation network, names below the nodes, links as
wide as their weight), and cograph reads it; an argument given in `...`
replaces the part of the style it names. The other arguments (`network`,
`counting` and the rest) are not used: the network is already built.
With `communities`, cograph finds the communities
([`cograph::communities()`](https://sonsoles.me/cograph/reference/communities.html),
Louvain by default; Blondel et al., 2008) with the seed 1, and each is
drawn in its own colour, with a legend.

**Any network.** `data` can also be links: a network of bibnets, or any
data frame with the columns `from` and `to` (and `weight`, 1 when
absent); they are made a cograph network and drawn in the same style. A
matrix of weights or an igraph graph is handed to
[`cograph::splot()`](https://sonsoles.me/cograph/reference/splot.html)
as it is, and drawn as cograph draws it.

## References

Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
Fast unfolding of communities in large networks. *Journal of Statistical
Mechanics: Theory and Experiment*, 2008(10), P10008.
[doi:10.1088/1742-5468/2008/10/P10008](https://doi.org/10.1088/1742-5468/2008/10/P10008)

## See also

[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
to build and measure a network,
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the links alone,
[`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md)
for countries on a map.

## Examples

``` r
papers <- data_tidy(data.frame(
  keywords = c("MOOC; Chatbot", "MOOC; Feedback", "Chatbot; MOOC; Feedback", "Dashboard"),
  year = 2020:2023
))
if (requireNamespace("bibnets", quietly = TRUE)) {
  figure_network(papers, "keywords")
  figure_network(papers, "keywords", similarity = "jaccard")
}
#> plot_network: keywords network of bibnets: counting = "full", similarity = "none", threshold = 0, min_occur = 1, n = 20: 3 entries, 3 links
#> plot_network: keywords network of bibnets: counting = "full", similarity = "jaccard", threshold = 0, min_occur = 1, n = 20: 3 entries, 3 links

if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
  keywords <- networks(papers, network = "keywords")
  figure_network(keywords, communities = TRUE)
  figure_network(keywords, layout = "circle")
  figure_network(data.frame(from = c("MOOC", "MOOC"), to = c("CHATBOT", "FEEDBACK")))
}


```
