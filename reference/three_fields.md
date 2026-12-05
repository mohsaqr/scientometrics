# Follow the top entries of three fields through the papers they share

`three_fields()` follows the most frequent entries of three fields
through the papers they share: which keywords each leading author writes
about, and in which sources those keywords are published. A link joins
an entry of the left field to an entry of the middle field, or an entry
of the middle field to one of the right field, and its weight is the
number of papers that carry both.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws it as the
Sankey diagram of bibliometrix's `threeFieldsPlot()` (Aria & Cuccurullo,
2017).

## Usage

``` r
three_fields(
  data,
  left = "authors",
  middle = "keywords",
  right = "sources",
  n_left = 20,
  n_middle = 20,
  n_right = 20,
  sep = ";",
  span = NULL,
  remove = NULL,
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

- left, middle, right:

  The three fields, one string each: `"authors"`, `"keywords"`,
  `"keywords_plus"`, `"sources"`, `"countries"`, `"institutions"`,
  `"document_types"` or `"references"`. Default authors, keywords and
  sources. The middle field must differ from the other two; the left and
  the right may be the same.

- n_left, n_middle, n_right:

  How many entries of each field are followed, the most frequent first:
  whole numbers of 1 or more. Default 20 each, as in bibliometrix.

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

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

A `scientometrics_result` with two tables. `get_results(x, "flows")`
(also `as.data.frame(x)`), one row per pair of entries that share at
least one paper: `from_field`, `from`, `to_field`, `to` and `papers`
(the papers with both); the links of the left field to the middle come
first, then those of the middle to the right, each most papers first.
`get_results(x, "entries")`, one row per entry followed: `field`, `rank`
(within its field), `name`, `papers` (its appearances, as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
counts them) and `linked` (whether it shares a paper with the field next
to it). Raises `scientometrics_bad_input` for a bad `data`, field,
number of entries, `sep` or `span`, a missing column, a middle field
equal to one of the others, and data in which no paper carries entries
of two neighbouring fields. Drawing the figure raises
`scientometrics_missing_package` without ggalluvial.

## Details

The entries of each field are ranked as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
ranks them, and the first `n_left`, `n_middle` and `n_right` are
followed. The links are counted by
[`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md):
the weight of the link of entries a and b is the number of papers that
carry both, a paper counted once for a pair even when it writes one of
them twice. The left field is linked only to the middle one and the
middle only to the right one; the left and the right fields are not
linked to each other. When every entry of two neighbouring fields is
followed, the weights of their links add up to the sum over the papers
of the product of their numbers of distinct entries in the two fields.

`"references"` are the cited references as they are written (`CR`), read
as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
reads them: white space, full stops and commas made one space. Two
papers cite the same work only when the two strings are then the same;
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
merges the variants of a reference first. `"countries"` is the country
of the corresponding author (`AU1_CO`), as in
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).

What differs from bibliometrix, on purpose: bibliometrix counts a
keyword (or an author, a source) written twice on a paper twice in a
link, and this function counts the paper once; bibliometrix reads the
fields by its own `cocMatrix()` (a value cut at its third comma, white
space only trimmed), and this function as
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
does (papers with a repeated `SR` counted once in the keyword fields).
bibliometrix also pairs the wrong entries when two neighbouring fields
follow different numbers of entries (its `meltx()` reads the columns by
the row numbers), which this function does not.

An entry that shares no paper with the field next to it is in the table
`entries` with `linked = FALSE` and is not drawn; a message counts them.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

## See also

[`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
and
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
which count the links and the entries;
[`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md);
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md).

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S", "CHO M;KIM J"),
  DE = c("CHATBOTS;FEEDBACK", "CHATBOTS", "FEEDBACK;TUTORING", "TUTORING"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL B"),
  PY = c(2020, 2021, 2021, 2022)
)
fields <- three_fields(papers)
fields
#> Three fields: authors, keywords and sources
#>  from_field     from to_field        to papers
#>     authors    KIM J keywords  CHATBOTS      2
#>     authors    LEE A keywords  FEEDBACK      2
#>     authors    CHO M keywords  TUTORING      1
#>     authors    KIM J keywords  FEEDBACK      1
#>     authors    KIM J keywords  TUTORING      1
#>     authors    LEE A keywords  CHATBOTS      1
#>     authors    LEE A keywords  TUTORING      1
#>     authors   PARK S keywords  FEEDBACK      1
#>     authors   PARK S keywords  TUTORING      1
#>    keywords CHATBOTS  sources JOURNAL A      2
#>    keywords TUTORING  sources JOURNAL B      2
#>    keywords FEEDBACK  sources JOURNAL A      1
#>    keywords FEEDBACK  sources JOURNAL B      1
#> 
#> entries:
#>     field rank      name papers linked
#>   authors    1     KIM J      3   TRUE
#>   authors    2     LEE A      2   TRUE
#>   authors    3     CHO M      1   TRUE
#>   authors    4    PARK S      1   TRUE
#>  keywords    1  CHATBOTS      2   TRUE
#>  keywords    2  FEEDBACK      2   TRUE
#>  keywords    3  TUTORING      2   TRUE
#>   sources    1 JOURNAL A      2   TRUE
#>   sources    2 JOURNAL B      2   TRUE
get_results(fields, "entries")
#>     field rank      name papers linked
#>   authors    1     KIM J      3   TRUE
#>   authors    2     LEE A      2   TRUE
#>   authors    3     CHO M      1   TRUE
#>   authors    4    PARK S      1   TRUE
#>  keywords    1  CHATBOTS      2   TRUE
#>  keywords    2  FEEDBACK      2   TRUE
#>  keywords    3  TUTORING      2   TRUE
#>   sources    1 JOURNAL A      2   TRUE
#>   sources    2 JOURNAL B      2   TRUE
three_fields(papers, left = "keywords", middle = "authors", right = "sources", n_middle = 2)
#> Three fields: keywords, authors and sources
#>  from_field     from to_field        to papers
#>    keywords CHATBOTS  authors     KIM J      2
#>    keywords FEEDBACK  authors     LEE A      2
#>    keywords CHATBOTS  authors     LEE A      1
#>    keywords FEEDBACK  authors     KIM J      1
#>    keywords TUTORING  authors     KIM J      1
#>    keywords TUTORING  authors     LEE A      1
#>     authors    KIM J  sources JOURNAL A      2
#>     authors    KIM J  sources JOURNAL B      1
#>     authors    LEE A  sources JOURNAL A      1
#>     authors    LEE A  sources JOURNAL B      1
#> 
#> entries:
#>     field rank      name papers linked
#>  keywords    1  CHATBOTS      2   TRUE
#>  keywords    2  FEEDBACK      2   TRUE
#>  keywords    3  TUTORING      2   TRUE
#>   authors    1     KIM J      3   TRUE
#>   authors    2     LEE A      2   TRUE
#>   sources    1 JOURNAL A      2   TRUE
#>   sources    2 JOURNAL B      2   TRUE
```
