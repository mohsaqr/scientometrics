# Build a co-authorship, co-word or other bibliometric network

`network_of()` builds the network of one field of the papers with the
bibnets package: who writes with whom, which keywords appear together,
which countries or institutions collaborate, which sources or references
share papers. It answers which entries of a field are linked through the
papers, and how strongly, and returns the links as a data frame that the
functions of bibnets take as it is.

Two entries are linked when they appear in the same paper. The arguments
`counting`, `similarity`, `threshold`, `min_occur` and `n` (the `top_n`
of bibnets) are those of bibnets, with the same defaults and the same
meaning; nothing is added to them and nothing is chosen for them. The
data is first cut to `span` and, with `remove`, the values to leave out
are taken from the column the network is built from.
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
and
[`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md)
take the same arguments.

## Usage

``` r
network_of(
  data,
  network = c("authors", "keywords", "keywords_plus", "countries", "institutions",
    "sources", "references"),
  counting = "full",
  similarity = "none",
  threshold = 0,
  min_occur = 1L,
  n = NULL,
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

  Further arguments of the bibnets function, such as `type`, `attention`
  or `self_loops`. `top_n`, the earlier name of `n`, is taken for this
  version with a warning of class `scientometrics_renamed`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

A `bibnets_network`, a data frame as bibnets returns it, one row per
link: `from`, `to`, `weight` (after `counting` and `similarity`) and
`count` (the papers the two share). bibnets writes the entries in
capitals. [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
gives the plain data frame, and
[`bibnets::prune()`](https://rdrr.io/pkg/bibnets/man/prune.html),
[`bibnets::backbone()`](https://rdrr.io/pkg/bibnets/man/backbone.html),
[`bibnets::to_igraph()`](https://rdrr.io/pkg/bibnets/man/to_igraph.html)
and the other bibnets functions take it as it is.

Raises `scientometrics_bad_input` when `data` is not a data frame, the
column is missing or `sep` is not one string, and
`scientometrics_missing_package` when bibnets is not installed. An
argument bibnets refuses is refused by bibnets, with its own error.

## See also

[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
and
[`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md)
to draw the network,
[`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
for the links between two different fields,
[`bibnets::author_network()`](https://rdrr.io/pkg/bibnets/man/author_network.html).

## Examples

``` r
papers <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M"),
  PY = c(2021, 2022, 2023)
)
if (requireNamespace("bibnets", quietly = TRUE)) {
  # SAQR M shares two papers with each of the others: a weight of 2.
  links <- network_of(papers, network = "authors")
  print(links)
  jaccard <- network_of(papers, network = "authors", counting = "fractional",
                        similarity = "jaccard")
  print(jaccard)
}
#> # bibnets network: author_collaboration | 3 nodes · 3 edges | counting: full 
#>    from            to       weight  count
#> 1  LOPEZ-PERNAS S  SAQR M        2      2
#> 2  SAQR M          TEDRE M       2      2
#> 3  LOPEZ-PERNAS S  TEDRE M       1      1
#> # bibnets network: author_collaboration | 3 nodes · 3 edges | counting: fractional | similarity: jaccard 
#>    from            to       weight  count
#> 1  LOPEZ-PERNAS S  SAQR M      0.6      2
#> 2  SAQR M          TEDRE M     0.6      2
#> 3  LOPEZ-PERNAS S  TEDRE M     0.2      1
```
