# Estimate the prevalence of alphabetical author order

Alphabetical authorship is the convention of listing the authors of a
paper by family name. `authorship_order()` gives the percentage of
papers with an alphabetical byline, by number of authors, with the
percentage expected by chance.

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
  in byline order. A year (`PY`) is required for `span` and `drop`.

- intentional:

  Whether to estimate the percentage of papers in intentional
  alphabetical order; `TRUE` or `FALSE`. Default `FALSE`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20; tables of up to 50 rows are printed in full. The
  estimates and the returned tables do not depend on `n`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
observed and expected percentages by number of authors.

`get_results(x, "order")`, one row for all papers with at least two
authors (`"all"`) and one row per number of authors:

- `authors`: number of authors;

- `papers`, `alphabetical`: number of papers and of alphabetical
  bylines;

- `percent_alphabetical`, `percent_by_chance`: observed and expected
  percentages;

- `percent_intentional`: estimate of intentional order, with
  `intentional = TRUE`.

## Estimator

Of the papers with \\(n\\) authors in an order unrelated to the
alphabet, a proportion \\(1/n!\\) is alphabetical by chance: 1/2 for two
authors and 1/6 for three. The expected proportion \\(c\\) of a set of
papers is the mean of \\(1/n!\\). With `intentional = TRUE`, the
proportion of papers in intentional alphabetical order is \$\$p =
\frac{o - c}{1 - c},\$\$ where \\(o\\) is the observed proportion of
alphabetical bylines. The estimate follows from \\(o = p + (1 - p) c\\).

## Interpretation

A percentage far above `percent_by_chance` indicates an alphabetical
convention. Byline positions are then uninformative about contributions
([`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)).
`percent_intentional` is negative where fewer bylines are alphabetical
than expected by chance.

## Assumptions

- Papers with at least two authors are included. A name repeated on a
  paper counts once, in its first position.

- The family name is the text before the comma in `Family, Given`, the
  text before the initials in `Family G.`, and the last word otherwise.
  Family names of several words without a comma or initials are
  therefore reduced to the last word, and names written as
  `Family Given` are read by the given name.

- Authors with the same family name are ordered by given name.

- Accented letters sort with the plain letters.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors in the
  data; no paper with at least two authors.

- Message: number of names repeated on a paper; number of papers without
  authors.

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
