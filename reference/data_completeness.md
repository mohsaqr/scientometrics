# Count how complete each field of a bibliography is

`data_completeness()` counts, for every field of the data, the papers
missing it and their share, and gives the rating bibliometrix gives it
(`missingData()`; Aria & Cuccurullo, 2017). It answers which counts the
data can bear: a count that rests on a field is only as good as the
field is full.
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
shows the papers that have the main fields; this shows every field.

## Usage

``` r
data_completeness(
  data,
  missing_values = c("", "NA", "none", "NA,0000,NA"),
  zero_citations = TRUE,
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
  or a bibliometrix data frame.

- missing_values:

  The texts that count as missing, besides `NA`: a character vector
  without `NA`. Default `c("", "NA", "none", "NA,0000,NA")`.

- zero_citations:

  When every citation count is 0, count the field as missing for every
  paper? Default `TRUE`, as bibliometrix does.

- span:

  The first and the last year, such as `c(2015, 2024)`. Default `NULL`:
  every paper.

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

A `scientometrics_result`.
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
gives its tables by name, each a data frame:

- `get_results(x, "completeness")` (also `as.data.frame(x)`): one row
  per column of the data, the least missing first (then by name):
  `field` (its tidy name), `tag` (bibliometrix's, `NA` for a column it
  has no tag for), `papers`, `missing`, `percent_missing` and `rating`.

- `get_results(x, "key_fields")`: one row per field bibliometrix rates
  in its main information (`AB`, `AU`, `C1`, `CR`, `DE`, `DI`, `DT`,
  `ID`, `LA`, `PY`, `RP`, `SO`, `TC`, `TI`, `WC`), the least missing
  first, a field the data lacks counted all missing: `tag`, `field`,
  `description`, `missing`, `percent_missing` and `rating`.

`plot(x)` draws the share missing of each field. Raises
`scientometrics_bad_input` for a bad `data`, `missing_values`,
`zero_citations` or `span` (no paper in it).

## Details

A value is missing when it is `NA` or, once trimmed, one of
`missing_values`; the default is what bibliometrix reads as missing (an
empty text, `"NA"`, `"none"` and `"NA,0000,NA"`, its label of a record
without author, year and source). The share missing is
`100 * missing / papers`. When every citation count is 0, bibliometrix
takes the counts to be absent from the export and the field to be
missing for every paper; `zero_citations = TRUE` does the same, visibly.

The rating (bibliometrix's): `Excellent` with no paper missing, `Good`
up to 10\\ above, and `Completely missing` at 100\\ have. bibliometrix
rates the percentage rounded to two decimals, so a field with one paper
missing in more than 200,000 is `Excellent` there; here it is rated as
it is, `Good`.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the main information,
[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md).

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("A", "B", "C", "D"), year = c(2020, 2021, NA, 2022),
  doi = c("10.1/a", "", NA, "10.1/d"), cited_by_count = c(3, 0, 1, 2)
))
# doi: "" and NA are missing, 2 of 4 papers (50%, Poor).
complete <- data_completeness(papers)
#> data_completeness: 5 fields of 4 papers; 11 of the 15 key fields of bibliometrix are not in the data
complete
#> Completeness of 5 fields, 4 papers
#>           field  tag papers missing percent_missing    rating
#>  cited_by_count   TC      4       0               0 Excellent
#>              id <NA>      4       0               0 Excellent
#>           title   TI      4       0               0 Excellent
#>            year   PY      4       1              25      Poor
#>             doi   DI      4       2              50      Poor
#> 
#> key_fields:
#>  tag          field          description missing percent_missing
#>   TI          title                Title       0               0
#>   TC cited_by_count       Total Citation       0               0
#>   PY           year     Publication Year       1              25
#>   DI            doi                  DOI       2              50
#>   AB       abstract             Abstract       4             100
#>   C1      addresses          Affiliation       4             100
#>   AU        authors               Author       4             100
#>   CR     references     Cited References       4             100
#>   RP correspondence Corresponding Author       4             100
#>   DT           type        Document Type       4             100
#>   SO        journal              Journal       4             100
#>   DE       keywords             Keywords       4             100
#>   ID  keywords_plus        Keywords Plus       4             100
#>   LA       language             Language       4             100
#>   WC             WC   Science Categories       4             100
#>              rating
#>           Excellent
#>           Excellent
#>                Poor
#>                Poor
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
get_results(complete, "key_fields")
#>  tag          field          description missing percent_missing
#>   TI          title                Title       0               0
#>   TC cited_by_count       Total Citation       0               0
#>   PY           year     Publication Year       1              25
#>   DI            doi                  DOI       2              50
#>   AB       abstract             Abstract       4             100
#>   C1      addresses          Affiliation       4             100
#>   AU        authors               Author       4             100
#>   CR     references     Cited References       4             100
#>   RP correspondence Corresponding Author       4             100
#>   DT           type        Document Type       4             100
#>   SO        journal              Journal       4             100
#>   DE       keywords             Keywords       4             100
#>   ID  keywords_plus        Keywords Plus       4             100
#>   LA       language             Language       4             100
#>   WC             WC   Science Categories       4             100
#>              rating
#>           Excellent
#>           Excellent
#>                Poor
#>                Poor
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
data_completeness(papers, missing_values = character(0))
#> data_completeness: 5 fields of 4 papers; 11 of the 15 key fields of bibliometrix are not in the data
#> Completeness of 5 fields, 4 papers
#>           field  tag papers missing percent_missing    rating
#>  cited_by_count   TC      4       0               0 Excellent
#>              id <NA>      4       0               0 Excellent
#>           title   TI      4       0               0 Excellent
#>             doi   DI      4       1              25      Poor
#>            year   PY      4       1              25      Poor
#> 
#> key_fields:
#>  tag          field          description missing percent_missing
#>   TI          title                Title       0               0
#>   TC cited_by_count       Total Citation       0               0
#>   DI            doi                  DOI       1              25
#>   PY           year     Publication Year       1              25
#>   AB       abstract             Abstract       4             100
#>   C1      addresses          Affiliation       4             100
#>   AU        authors               Author       4             100
#>   CR     references     Cited References       4             100
#>   RP correspondence Corresponding Author       4             100
#>   DT           type        Document Type       4             100
#>   SO        journal              Journal       4             100
#>   DE       keywords             Keywords       4             100
#>   ID  keywords_plus        Keywords Plus       4             100
#>   LA       language             Language       4             100
#>   WC             WC   Science Categories       4             100
#>              rating
#>           Excellent
#>           Excellent
#>                Poor
#>                Poor
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
#>  Completely missing
plot(complete)
```
