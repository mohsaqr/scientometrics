# Split a field of several values into one row per value, and join it back

`data_long()` splits a field that holds several values in a cell (the
authors, the keywords, the cited references of a paper) into one row per
paper and value. `data_wide()` joins a long table back into the
bibliography, so that a field can be counted, filtered or edited in the
long form and returned to the papers.

## Usage

``` r
data_long(
  data,
  field = c("authors", "keywords", "keywords_plus", "institutions", "countries",
    "references"),
  sep = ";",
  span = NULL,
  drop = NULL,
  verbose = FALSE
)

data_wide(
  data,
  long,
  field = c("authors", "keywords", "keywords_plus", "institutions", "countries",
    "references"),
  sep = ";"
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame.

- field:

  The field: `"authors"` (default), `"keywords"`, `"keywords_plus"`,
  `"institutions"`, `"countries"` (the column `country`) or
  `"references"`.

- sep:

  The separator of the values, one string. Default `";"`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

- long:

  A data frame with `id` and the value column `data_long()` names for
  `field` (`author`, `keyword`, ...), and optionally `position`; most
  often the result of `data_long()`, edited.

## Value

`data_long()`: a base `data.frame`, one row per paper and value, with
`id`, the value (`author`, `keyword`, `keyword_plus`, `institution`,
`country` or `reference`, as text) and `position` (an integer, its place
in the paper's list). A paper without a value has no row. `data_wide()`:
`data`, tidy, one row per paper, with the field replaced by the values
of `long` that are neither missing nor blank. Raises
`scientometrics_bad_input` for a bad `data` or `sep`, a field `data`
does not have, a `long` that is not a data frame with `id` and the value
column, or an `id` of `long` that `data` does not have. A `field`
outside the list is refused with `scientometrics_bad_input`.

## Details

Each cell is cut at `sep` and each piece trimmed of white space; empty
pieces and missing cells give no row, and `position` numbers the values
that remain, from 1 in each paper. The cited references are cut where a
reference begins, as the reference verbs cut them, so that a `sep`
inside the title of a reference does not cut it in two.

`data_wide()` orders the rows of `long` by the papers of `data` and then
by `position` (by their order in `long` when it has no `position`), and
joins the values of each paper with `sep` and a space. The field is
replaced in every paper: a paper with no row in `long` gets `NA`. A row
of `long` whose value is missing (`NA`) or blank is no value, as an
empty piece is none in `data_long()`: it is left out before the values
are joined, a message counts such rows, and a paper whose rows are all
so gets `NA`. The text `"NA"` is a value like any other and is kept.

## See also

[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md);
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
to replace values by a table.

## Examples

``` r
papers <- data_tidy(data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "TEDRE M"),
  PY = c(2023, 2024)
))
long <- data_long(papers, field = "authors")
long
#>       id         author position
#> 1 P00001         SAQR M        1
#> 2 P00001 LOPEZ-PERNAS S        2
#> 3 P00002        TEDRE M        1
data_wide(papers, long, field = "authors")
#>       id                authors year
#> 1 P00001 SAQR M; LOPEZ-PERNAS S 2023
#> 2 P00002                TEDRE M 2024
# Edit in the long form, then return it: the second author of the first paper goes.
first_authors <- subset(long, position == 1)
data_wide(papers, first_authors, field = "authors")
#>       id authors year
#> 1 P00001  SAQR M 2023
#> 2 P00002 TEDRE M 2024
```
