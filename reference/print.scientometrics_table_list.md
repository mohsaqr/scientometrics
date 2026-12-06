# Show the tables of a result

[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
called without the name of a table, on a result that has several,
returns them all as a named list, and with the name of a table that
table alone. Printed, a table is shown by the rule every result of the
package is shown by, in the console and in a document alike: a ranking
whole, since its rows are the `n` entries asked for; any other table
whole when it has at most 50 rows (or `n`, when more were asked for),
and a longer one to its first 20 rows (or `n`), with a line that says
how many more there are and the call that shows them all. A table of
measures is shown whole. The tables themselves are whole: only what is
printed is cut.

## Usage

``` r
# S3 method for class 'scientometrics_table_list'
print(x, n = NULL, ...)

# S3 method for class 'scientometrics_table_list'
as.data.frame(x, row.names = NULL, optional = FALSE, ..., table = NULL)

# S3 method for class 'scientometrics_table'
print(x, n = NULL, ...)
```

## Arguments

- x:

  The tables of a result, or one of them, from
  [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md).

- n:

  How many rows of each table to show: a whole number of 1 or more, or
  `Inf` or `"all"` for every row, which are then all printed whatever
  `options(max.print)` says. Default `NULL`: as above.

- ...:

  Passed on to [`print()`](https://rdrr.io/r/base/print.html) of a data
  frame.

- row.names, optional:

  Unused; as in
  [`base::as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).

- table:

  For [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html),
  the name of the table wanted. Default `NULL`: the first, the main
  table of the result.

## Value

[`print()`](https://rdrr.io/r/base/print.html): `x`, invisibly.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html): one
table, a data frame. Raises `scientometrics_bad_input` when `n` is not a
whole number of 1 or more, `Inf` or `"all"`, or `table` names no table
of the list.

## Examples

``` r
papers <- data.frame(AU = c("KIM J;LEE A", "KIM J", "PARK S", "LEE A"),
                     PY = c(2020, 2021, 2022, 2022))
spread <- author_distribution(papers)
tables <- get_results(spread)
tables
#> distribution: 2 rows
#>  value count  percent cumulative_percent
#>      1     1 33.33333           33.33333
#>      2     2 66.66667          100.00000
#> 
#> summary: 9 rows
#>  measure     value
#>        n 3.0000000
#>     mean 1.6666667
#>       sd 0.5773503
#>   median 2.0000000
#>      q25 1.5000000
#>      q75 2.0000000
#>      p90 2.0000000
#>      p99 2.0000000
#>      max 2.0000000
#> 
print(tables, n = "all")
#> distribution: 2 rows
#>  value count  percent cumulative_percent
#>      1     1 33.33333           33.33333
#>      2     2 66.66667          100.00000
#> 
#> summary: 9 rows
#>  measure     value
#>        n 3.0000000
#>     mean 1.6666667
#>       sd 0.5773503
#>   median 2.0000000
#>      q25 1.5000000
#>      q75 2.0000000
#>      p90 2.0000000
#>      p99 2.0000000
#>      max 2.0000000
#> 
# One of them, from the result or from the list.
get_results(tables, "summary")
#>  measure     value
#>        n 3.0000000
#>     mean 1.6666667
#>       sd 0.5773503
#>   median 2.0000000
#>      q25 1.5000000
#>      q75 2.0000000
#>      p90 2.0000000
#>      p99 2.0000000
#>      max 2.0000000
# As a data frame: the first table, or one named.
as.data.frame(tables)
#>   value count  percent cumulative_percent
#> 1     1     1 33.33333           33.33333
#> 2     2     2 66.66667          100.00000
as.data.frame(tables, table = "summary")
#>   measure     value
#> 1       n 3.0000000
#> 2    mean 1.6666667
#> 3      sd 0.5773503
#> 4  median 2.0000000
#> 5     q25 1.5000000
#> 6     q75 2.0000000
#> 7     p90 2.0000000
#> 8     p99 2.0000000
#> 9     max 2.0000000
```
