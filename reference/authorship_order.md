# Count the bylines in alphabetical order against those in order by chance

`authorship_order()` counts, for each number of authors, the papers
whose authors are in alphabetical order of family name, beside the share
that would be in order by chance. It answers whether a field lists its
authors alphabetically. Where it does, the place on the byline says
nothing about who did what, so this comes before
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md).

## Usage

``` r
authorship_order(
  data,
  intentional = FALSE,
  sep = ";",
  span = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with authors (`AU`)
  in the order of the byline. A year (`PY`) is needed only with `span`.

- intentional:

  Add `percent_intentional`, the estimate of the share ordered on
  purpose? `TRUE` or `FALSE` (default).

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` of kind `"alphabetical"`, a list of one data
frame, `get_results(x, "order")`: one row for all the papers with two
authors or more (`authors` is `"all"`) and one per number of authors,
with `authors`, `papers`, `alphabetical` (the papers in order),
`percent_alphabetical`, `percent_by_chance` and, when asked,
`percent_intentional`. `plot(x)` draws the two shares against the number
of authors.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers or has no authors, when `intentional` or `sep` is not as
described, and when no paper has two authors or more.

## Details

Authors listed by contribution are still in alphabetical order by chance
on one paper in `n!` with `n` authors: half of the papers with two
authors, one in six with three (Waltman, 2012). `percent_by_chance` is
the mean of `1/n!` over the papers of a row. A share far above it is the
sign of a convention.

The family name is read from the name as it is written: after the comma
in `Family, Given`, before the initials in `Family G.`, and the last
word otherwise. A family name of several words written without a comma
(`van der Berg`, two Spanish surnames) is then read by its last word,
and a name written family name first without a comma by its given name.
Names equal in family name are ordered by the given name. A name written
twice on a paper counts once, at its first place.

`intentional = TRUE` adds an estimate of the share listed alphabetically
on purpose. If a share `p` of the papers is ordered on purpose and the
rest is in order by chance at the rate `c`, the observed share is
`p + (1 - p) c`, so \$\$p = \frac{\mathrm{observed} - c}{1 - c}.\$\$ `c`
is the mean chance of the row. Waltman (2012) corrects the observed
share for chance; his own formula was not checked against this one,
which is why it is not in the table by default. It is an estimate, and
falls below zero where fewer papers are in order than chance gives.

## References

Waltman, L. (2012). An empirical analysis of the use of alphabetical
authorship in scientific publishing. *Journal of Informetrics, 6*(4),
700-711.
[doi:10.1016/j.joi.2012.07.008](https://doi.org/10.1016/j.joi.2012.07.008)

## See also

[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
for the places on the byline;
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
whose detailed indicators follow the alphabetical bylines year by year.

## Examples

``` r
papers <- data.frame(
  AU = c("Ada Abel; Bo Chen", "Carl Young; Dan Adams", "Eve Baker; Finn Cole; Gia Dunn"),
  PY = 2020:2022
)
authorship_order(papers)
#> Alphabetical bylines: 66.7% of 3 papers with two authors or more, 38.9% expected by chance
#>  authors papers alphabetical percent_alphabetical percent_by_chance
#>      all      3            2                66.67             38.89
#>        2      2            1                50.00             50.00
#>        3      1            1               100.00             16.67
authorship_order(papers, intentional = TRUE)
#> Alphabetical bylines: 66.7% of 3 papers with two authors or more, 38.9% expected by chance
#>  authors papers alphabetical percent_alphabetical percent_by_chance
#>      all      3            2                66.67             38.89
#>        2      2            1                50.00             50.00
#>        3      1            1               100.00             16.67
#>  percent_intentional
#>                45.45
#>                 0.00
#>               100.00
```
