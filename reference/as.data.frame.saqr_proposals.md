# Tables of suggested keyword merges

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) on a
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
or
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
result gives its pairs as a data frame: the pairs with the AI's answers,
or the evidence behind each pair. This is the way to read the full
result; printing shows the first pairs only.

## Usage

``` r
# S3 method for class 'saqr_proposals'
as.data.frame(
  x,
  row.names = NULL,
  optional = FALSE,
  table = c("pairs", "evidence"),
  ...
)
```

## Arguments

- x:

  A
  [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
  or
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  result.

- row.names, optional:

  Not used; present for the generic.

- table:

  `"pairs"` (the default) or `"evidence"`.

- ...:

  Not used.

## Value

A `data.frame` with one row per pair, in the order of the result. With
`table = "pairs"`: `pair` (its number), `keyword` (the suggested name),
`variant`, `decision` (`accept`, `reject` or `check`), `found_by`,
`keyword_papers`, `variant_papers`, `cosine`, `ai_verdict`, `ai_name`,
`ai_confidence` and `ai_reason`. With `table = "evidence"`: `pair`,
`column`, `together`, `shared_keywords`, `similarity`,
`example_keyword`, `example_variant` and `ai_model`.
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
says what each column holds. Raises an error from
[`match.arg()`](https://rdrr.io/r/base/match.arg.html) for another
`table`.

## See also

[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md),
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
  keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
               "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
  year = 2021:2023
))
merges <- review_suggest(papers, meaning = FALSE)
as.data.frame(merges)
#>   pair                     keyword           variant decision    found_by
#> 1    1              SOCIAL NETWORK SOCIAL NETWORKING    check word ending
#> 2    2             BEHAVIOR CHANGE  BEHAVIOUR CHANGE    check    spelling
#> 3    3 NATURAL LANGUAGE PROCESSING               NLP    check     acronym
#>   keyword_papers variant_papers cosine ai_verdict ai_name ai_confidence
#> 1              2              1     NA       <NA>    <NA>            NA
#> 2              1              1     NA       <NA>    <NA>            NA
#> 3              1              1     NA       <NA>    <NA>            NA
#>   ai_reason
#> 1      <NA>
#> 2      <NA>
#> 3      <NA>
as.data.frame(merges, table = "evidence")
#>   pair column together shared_keywords similarity
#> 1    1     DE        0             0.0       0.82
#> 2    2     DE        0             0.0       0.94
#> 3    3     DE        0             0.5       0.11
#>                                     example_keyword
#> 1 Coaching for behavior change | Networks at school
#> 2                      Coaching for behavior change
#> 3                                Networks at school
#>                example_variant ai_model
#> 1     Behaviour change at work     <NA>
#> 2     Behaviour change at work     <NA>
#> 3 Coaching for behavior change     <NA>
```
