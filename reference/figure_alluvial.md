# Draw the flows between the layers of a network as an alluvial diagram

`figure_alluvial()` draws a network of several kinds of node, built by
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
with two or more kinds in `network`, as an alluvial diagram: one column
per kind of node, each entry a block as tall as its papers in the
figure, and a band between two entries of neighbouring columns as wide
as the number of papers that hold both. It shows which entries of one
kind go with which entries of the next: which countries write on which
topics, and where those topics are published.

## Usage

``` r
figure_alluvial(x, n = NULL, ...)
```

## Arguments

- x:

  A network of several kinds of node from
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).
  A ranking of
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  or
  [`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
  is drawn as
  [`plot_alluvials()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md)
  draws it.

- n:

  For a ranking by period only, as in
  [`plot_alluvials()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md).
  A network is drawn with the entries it was built with.

- ...:

  Arguments of
  [`cograph::plot_transitions()`](https://sonsoles.me/cograph/reference/plot_transitions.html),
  such as `label_size`, `flow_fill`, `flow_color_by`, `show_values`,
  `min_flow` or `title`.

## Value

A `ggplot`. Raises `scientometrics_bad_input` when `x` is a network of
one kind of node, and `scientometrics_missing_package` when cograph is
not installed.

## Details

The diagram is drawn by cograph
([`cograph::plot_transitions()`](https://sonsoles.me/cograph/reference/plot_transitions.html),
the engine of its `figure_alluvial()`). The columns are in the order of
the layers of the network, titled by the kind of node; the bands are
grey and translucent, so that bands that cross can be read; a long name
is cut at 28 characters. Every argument of
[`cograph::plot_transitions()`](https://sonsoles.me/cograph/reference/plot_transitions.html)
can be given and comes before these defaults.

## See also

[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
to build the network;
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
to draw it as a network.

## Examples

``` r
papers <- data.frame(
  AU_CO = c("FINLAND;SPAIN", "FINLAND", "SPAIN", "FINLAND;SPAIN", "JAPAN"),
  DE = c("MOOC;FEEDBACK", "MOOC", "DASHBOARD;FEEDBACK", "MOOC;DASHBOARD", "FEEDBACK"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL B", "JOURNAL A")
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
  flows <- networks(papers, network = c("countries", "keywords", "sources"))
  flows
  figure_alluvial(flows)
}
```
