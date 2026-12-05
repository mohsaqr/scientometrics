# Print the networks of several periods

[`print()`](https://rdrr.io/r/base/print.html) of the result of
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
with `window`: the periods and the size of the network of each. Each
element is the network of its period, as
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
returns one.

## Usage

``` r
# S3 method for class 'scientometrics_networks'
print(x, ...)
```

## Arguments

- x:

  A `scientometrics_networks`: a list of networks named by their period.

- ...:

  Unused.

## Value

`x`, invisibly.

## Examples

``` r
papers <- data.frame(
  year = rep(2018:2023, each = 2),
  authors = rep(c("Hill A; Cruz B", "Cruz B; Park C"), 6)
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
  networks(papers, network = "authors", window = 3)
}
#> Networks of 2 periods
#>   2018-2020  Network of authors (collaboration): 3 nodes, 2 links
#>   2021-2023  Network of authors (collaboration): 3 nodes, 2 links
#> 
#> One period: x[["2018-2020"]]
```
