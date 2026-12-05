# Print how a network was built and its leading nodes

[`print()`](https://rdrr.io/r/base/print.html) on a network built by
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
writes its title (the nodes, the link and their numbers), each decision
that built it, in words, and the `n` nodes ranked first by the first
centrality computed. The tables themselves, each a data frame, are given
by
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):
`"measures"`, `"nodes"`, `"edges"`, `"properties"` and `"construction"`.

## Usage

``` r
# S3 method for class 'scientometrics_network'
print(x, n = 10, ...)
```

## Arguments

- x:

  A network built by
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).

- n:

  How many nodes are listed. Default 10.

- ...:

  Unused.

## Value

`x`, invisibly, unchanged. Called for what it writes to the console.

## See also

[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md),
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md),
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)

## Examples

``` r
papers <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M"),
  PY = 2021:2023
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
  authors <- networks(papers, network = "authors")
  print(authors, n = 2)
  get_results(authors, "measures")
}
#> Network of authors (collaboration): 3 nodes, 3 links
#>   papers      the papers the network is built from, 2021 to 2023
#>   nodes       authors, read in the column AU
#>   link        two authors are linked when they are on the same paper
#>   counting    each paper adds 1 to a link
#>   similarity  the weight of a link is the count as it is
#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 3 links
#> 
#> The 2 nodes with most links:
#>            node degree_all strength_all eigenvector betweenness
#>  LOPEZ-PERNAS S          2            3       0.843         0.0
#>          SAQR M          2            4       1.000         0.5
#> 
#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"
#>            node degree_all strength_all eigenvector betweenness
#>  LOPEZ-PERNAS S          2            3   0.8430703         0.0
#>          SAQR M          2            4   1.0000000         0.5
#>         TEDRE M          2            3   0.8430703         0.0
```
