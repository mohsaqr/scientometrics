# Tables of a keyword review report

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) on a
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
result gives the decisions on the pairs of the checked sheet, or the
table of replacements they make.

## Usage

``` r
# S3 method for class 'saqr_review'
as.data.frame(
  x,
  row.names = NULL,
  optional = FALSE,
  table = c("decisions", "replace"),
  ...
)
```

## Arguments

- x:

  A
  [`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
  result.

- row.names, optional:

  Not used; present for the generic.

- table:

  `"decisions"` (the default) or `"replace"`.

- ...:

  Not used.

## Value

A `data.frame`. With `table = "decisions"`, one row per pair, in the
order of `pair`: `pair`, `keyword`, `variant`, `decision` (the AI's),
`decision_2` (the person's, `NA` where none), `final` (`decision_2`
where given, else `decision`), `name`, `ai_verdict` (`NA` when the AI's
answers are not at hand) and `blind` (`TRUE` for a blind pair). With
`table = "replace"`, one row per keyword of an accepted pair that is not
already its `name`: `OLD` (the keyword) and `NEW` (the name), the table
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
applies through `replace`. Raises an error from
[`match.arg()`](https://rdrr.io/r/base/match.arg.html) for another
`table`.

## See also

[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
  keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
               "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
  year = 2021:2023
))
merges <- review_suggest(papers, meaning = FALSE)
sheet <- tempfile(fileext = ".csv")
review_write(merges, sheet)
#> file1113f4efed38b.csv: 3 pair(s) to check (0 of them blind), 0 accepted and 0 rejected by the AI. Write yours in decision_2.
pairs <- utils::read.csv(sheet)
answered <- transform(pairs, decision_2 = c("accept", "reject", "accept"))
utils::write.csv(answered, sheet, row.names = FALSE, na = "")
report <- review_read(sheet)
as.data.frame(report)
#>   pair                     keyword           variant decision decision_2  final
#> 1    1              SOCIAL NETWORK SOCIAL NETWORKING    check     accept accept
#> 2    2             BEHAVIOR CHANGE  BEHAVIOUR CHANGE    check     reject reject
#> 3    3 NATURAL LANGUAGE PROCESSING               NLP    check     accept accept
#>                          name ai_verdict blind
#> 1              SOCIAL NETWORK         NA FALSE
#> 2             BEHAVIOR CHANGE         NA FALSE
#> 3 NATURAL LANGUAGE PROCESSING         NA FALSE
as.data.frame(report, table = "replace")
#>                 OLD                         NEW
#> 1 SOCIAL NETWORKING              SOCIAL NETWORK
#> 2               NLP NATURAL LANGUAGE PROCESSING
```
