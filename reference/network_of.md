# Construct a bibliometric network

A bibliometric network consists of the entries of a field, such as
authors or keywords, and weighted links between them. `network_of()`
constructs the network of one field with the bibnets package and returns
the links as a data frame.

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
  drop = NULL,
  verbose = FALSE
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

- network:

  Nodes of the network: `"authors"` (default), `"keywords"`,
  `"keywords_plus"`, `"countries"`, `"institutions"`, `"sources"` or
  `"references"`.

- counting:

  Counting method of bibnets: `"full"` (default), `"fractional"`,
  `"paper"` or `"strength"`; for authors also the methods by position on
  the byline, such as `"harmonic"`, `"arithmetic"`, `"geometric"` and
  `"first_last"`.

- similarity:

  Normalisation of the weights by the frequencies of the two entries:
  `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
  `"inclusion"` or `"equivalence"`.

- threshold:

  Minimum weight of a link. Default 0, all links.

- min_occur:

  Minimum number of papers per entry. Default 1. bibnets does not apply
  it with a counting method by position.

- n:

  Number of entries in the network, the most frequent first; a positive
  integer. Default `NULL`, all entries, as are `Inf` and `"all"`.

- column:

  Column of the nodes. Default `NULL`, the column of the field: `AU`,
  `DE`, `ID`, `AU_CO`, `AU_UN`, `SO` or `CR`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Values excluded from the counts, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- cited:

  References of the papers, for papers read without references: the
  table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  read with `id` and matched to `data` by `id`. The table excludes
  references of papers without a year. Default `NULL`, the references in
  `data`.

- ...:

  Further arguments of the bibnets function, such as `type`, `attention`
  or `self_loops`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A `bibnets_network`, a data frame with one row per link:

- `from`, `to`: the two entries, in capitals;

- `weight`: weight of the link, after `counting` and `similarity`;

- `count`: number of papers in common; for sources, number of references
  in common.

## Method

Each network is constructed by a function of bibnets, with the default
`type` of that function:

- `"authors"`, `"countries"`, `"institutions"`: co-authorship. Two
  entries are linked by the papers they have in common
  ([`bibnets::author_network()`](https://rdrr.io/pkg/bibnets/man/author_network.html),
  [`bibnets::country_network()`](https://rdrr.io/pkg/bibnets/man/country_network.html),
  [`bibnets::institution_network()`](https://rdrr.io/pkg/bibnets/man/institution_network.html)).

- `"keywords"`, `"keywords_plus"`: co-occurrence. Two keywords are
  linked by the papers with both
  ([`bibnets::keyword_network()`](https://rdrr.io/pkg/bibnets/man/keyword_network.html)).

- `"sources"`: bibliographic coupling. Two sources are linked by the
  references cited in both
  ([`bibnets::source_network()`](https://rdrr.io/pkg/bibnets/man/source_network.html)).

- `"references"`: co-citation. Two references are linked by the papers
  that cite both
  ([`bibnets::reference_network()`](https://rdrr.io/pkg/bibnets/man/reference_network.html)).

The arguments `counting`, `similarity`, `threshold` and `min_occur`, and
`n` as `top_n`, are passed to bibnets, where the methods are defined.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for the
  nodes; no paper in `span`; `remove` with the references of `cited`.

- Error `scientometrics_missing_package`: bibnets is not installed.

- Message: number of values excluded by `remove`, and the values not
  found.

Invalid values of the arguments of bibnets raise the errors of bibnets.

## See also

[`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)
and
[`plot_map()`](https://pak.dynasite.org/scientometrics/reference/plot_map.md)
to draw the network;
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
to analyse networks;
[`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
for the association between two fields.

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
