# Count the links between the leading entries of three fields

A three-field analysis describes the association between three fields of
a bibliography, such as authors, keywords and sources, by the papers
that contain entries of both. `three_fields()` counts the papers shared
by the most frequent entries of the left and the middle field, and of
the middle and the right field. The figure is the Sankey diagram of
[`bibliometrix::threeFieldsPlot()`](https://rdrr.io/pkg/bibliometrix/man/threeFieldsPlot.html).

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

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- left, middle, right:

  The three fields: `"authors"`, `"keywords"`, `"keywords_plus"`,
  `"sources"`, `"countries"`, `"institutions"`, `"document_types"` or
  `"references"`. Defaults `"authors"`, `"keywords"` and `"sources"`.
  The middle field differs from the other two; the left and right fields
  may be the same.

- n_left, n_middle, n_right:

  Number of entries of each field, the most frequent first; positive
  integers. Default 20 each.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Values excluded from the three fields, such as the search terms of the
  study; a character vector, or a data frame or file whose first column
  contains them. Whole values are matched, regardless of capitals and
  spacing. Default `NULL`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

## Value

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
Sankey diagram, which requires ggalluvial.

`get_results(x, "flows")`, one row per pair of entries with at least one
shared paper, the links of the left field first, then most papers first:

- `from_field`, `from`: field and entry on the left of the link;

- `to_field`, `to`: field and entry on the right of the link;

- `papers`: number of papers with both entries.

`get_results(x, "entries")`, one row per selected entry:

- `field`, `rank`, `name`: field, rank in the field and name;

- `papers`: number of occurrences, as in
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md);

- `linked`: whether the entry shares a paper with a selected entry of a
  neighbouring field. Entries without a link are not drawn.

## Counting

The weight of the link between entry \\(a\\) of one field and entry
\\(b\\) of the next is the number of papers that contain both. A paper
counts once per link, including papers on which an entry is repeated;
[`bibliometrix::threeFieldsPlot()`](https://rdrr.io/pkg/bibliometrix/man/threeFieldsPlot.html)
counts each repetition. The left and right fields are linked only
through the middle field.

## Interpretation

A paper with \\(p\\) entries of one field and \\(q\\) of the next
contributes to \\(pq\\) links. The sum of the weights therefore exceeds
the number of papers where papers have several entries. The links
describe joint occurrence and involve no test or comparison with chance.

## Assumptions

- Entries are read and ranked as in
  [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md).
  In keyword, country and reference fields, records with a repeated
  label (`SR`) count once.

- `"countries"` is the country of the corresponding author (`AU1_CO`).

- `"references"` are the cited references as written (`CR`), with each
  full stop, comma and run of spaces replaced by a space. Variants of a
  reference are separate entries;
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  merges them.

## Conditions

- Error `scientometrics_bad_input`: invalid data or argument; missing
  column; a middle field equal to the left or right field; no paper with
  entries of two neighbouring fields.

- Error `scientometrics_missing_package`: figure without ggalluvial.

- A message reports the number of entries without a link.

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
