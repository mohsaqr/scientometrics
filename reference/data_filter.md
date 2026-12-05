# Keep or leave out the papers of some years

`data_filter()` takes years in or out of a bibliography before it is
analysed: the current year, which is not over; the early-access records
dated ahead; the first sparse years of a field. Every verb then works on
the years that remain.

## Usage

``` r
data_filter(data, include = NULL, exclude = NULL)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, with a `year` (`PY`) column.

- include:

  The years to keep, whole numbers such as `2011:2025`. Default `NULL`:
  every year.

- exclude:

  The years to leave out, whole numbers such as `2026` or `2026:2027`.
  Default `NULL`: none. Given with `include`, a year in both is left
  out.

## Value

The bibliography, tidy (a base `data.frame` as
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
returns it), with the papers of the years that remain, in their order
and with their `id`. Raises `scientometrics_bad_input` for a bad `data`,
an `include` or `exclude` that is not finite whole numbers without `NA`
(`Inf` is no year), when neither is given, when the data has no `year`,
and when no paper would remain.

## Details

A paper is kept when its year is in `include` (any year when `include`
is `NULL`) and not in `exclude`. A year written as text (`"2024"`) is
read as a number. With `include`, a paper without a year is left out,
since it is in none of the years asked for; with `exclude` alone it is
kept. The message counts the papers kept, their share and the years they
span, and the papers left out, year by year: nothing is dropped without
being counted there. When none of the papers kept has a year (an
`exclude` that takes out every dated paper), the message says "no dated
papers" where the years would be.

## See also

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md);
[`subset()`](https://rdrr.io/r/base/subset.html) for any other rule.

## Examples

``` r
papers <- data_tidy(data.frame(journal = c("A", "B", "A", "A"), year = c(2024, 2025, 2026, NA)))
data_filter(papers, exclude = 2026)
#> data_filter: 3 of 4 papers kept (75.0%), 2024-2025; left out: 2026 (1)
#>       id journal year
#> 1 P00001       A 2024
#> 2 P00002       B 2025
#> 3 P00004       A   NA
data_filter(papers, include = 2024:2025)
#> data_filter: 2 of 4 papers kept (50.0%), 2024-2025; left out: 2026 (1), no year (1)
#>       id journal year
#> 1 P00001       A 2024
#> 2 P00002       B 2025
```
