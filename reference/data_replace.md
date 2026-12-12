# Replace the values of a column by a table of old and new values

`data_replace()` replaces values of one column of a bibliography by a
table of `from` and `to`: author names, keywords, institutions,
countries, journals, any column. It is how the decisions of a review
sheet of
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
or
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
are applied, and how a person's own list of spellings is. The column as
it was is kept, and a message counts what was replaced and what was not
found.

## Usage

``` r
data_replace(
  data,
  column,
  replace,
  from = "from",
  to = "to",
  merge = "merge",
  sep = ";",
  span = NULL,
  drop = NULL,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame.

- column:

  The column to replace in, one string, under its tidy name
  (`"authors"`, `"keywords"`, `"institutions"`, `"country"`,
  `"journal"`, ...) or its bibliometrix tag (`"DE"`).

- replace:

  The table, one row per value to replace: a data frame, or the path of
  an `.xlsx` or `.csv` file.

- from, to:

  The columns of `replace` that hold the value as written and the value
  to write, one string each. Default `"from"` and `"to"`.

- merge:

  The column, or columns, of `replace` that hold answers, when it is a
  review sheet: only the rows answered `yes` are applied (in any
  capitals, with white space trimmed), and a message counts the yes, the
  no and the unanswered. With several columns, the first with an answer
  decides. A table without such a column is applied whole. Default
  `"merge"`.

- sep:

  The separator of the values of a cell, one string. Default `";"`.
  `NULL` takes each cell as one value (a column such as `journal`).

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

## Value

The bibliography, tidy (a base `data.frame`, one row per paper), with
`column` replaced and, when a value was replaced and it is not already
there, the column as it was in `<column>_original`. A value written
twice in a cell after replacement is written twice (cited references
apart): nothing else is dropped. Raises `scientometrics_bad_input` for a
bad `data`, `column`, `replace`, `from`, `to`, `merge` or `sep`, a file
that is not there, an answer that is not `yes`, `no` or empty, one value
given two different replacements, and a replacement in `id` after which
the ids would no longer be present and different for every paper.

## Details

Each cell is cut at `sep` into its values, and each value is matched
whole, never a part of it: `"Saqr"` does not match `"Saqr, Mohammed"`.
Only capitals and runs of white space are overlooked in the match. A row
of the table that writes a value as it already is does nothing; a row
that changes only its capitals or spacing is applied. Rows with an empty
or missing `from` or `to` are left out and counted. A value replaced by
one that is itself replaced goes to the last of the chain: with A to B
and B to C, A becomes C (ten steps at most; a circle, A to B and B to A,
is a swap). Cited references are cut where a reference begins, as the
reference cleaner cuts them, and two references of one paper that are
one reference once replaced are written once.

Only the papers in which a value is replaced are rewritten, their values
joined with `sep` and a space; every other paper keeps its text exactly.
A column that is a factor is returned as text (a factor cannot hold a
value that is not one of its levels); `<column>_original` keeps the
factor. `id` tells the papers apart: a replacement in `id` that would
leave two papers with one id, or a paper without one, is refused.

## See also

[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
and
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
which write review sheets;
[`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
to edit a field by hand.

## Examples

``` r
papers <- data_tidy(data.frame(
  authors = c("Gasevic, Dragan; Saqr, Mohammed", "Ga\u0161evi\u0107, Dragan"),
  year = c(2022, 2023)
))
data_replace(papers, "authors",
               data.frame(from = "Gasevic, Dragan", to = "Ga\u0161evi\u0107, Dragan"))
#> data_replace: authors: 1 of 1 values found; 1 entries replaced in 1 papers
#>       id                         authors year                authors_original
#> 1 P00001 Gašević, Dragan; Saqr, Mohammed 2022 Gasevic, Dragan; Saqr, Mohammed
#> 2 P00002                 Gašević, Dragan 2023                 Gašević, Dragan
# A review sheet: only the rows answered yes are applied.
sheet <- data.frame(from = c("Gasevic, Dragan", "Saqr, Mohammed"),
                    to = c("Ga\u0161evi\u0107, Dragan", "Saqr, M."), merge = c("yes", "no"))
data_replace(papers, "authors", sheet)
#> data_replace: 1 rows answered yes, 1 no, 0 left open: the rows answered yes are applied
#> data_replace: authors: 1 of 1 values found; 1 entries replaced in 1 papers
#>       id                         authors year                authors_original
#> 1 P00001 Gašević, Dragan; Saqr, Mohammed 2022 Gasevic, Dragan; Saqr, Mohammed
#> 2 P00002                 Gašević, Dragan 2023                 Gašević, Dragan
```
