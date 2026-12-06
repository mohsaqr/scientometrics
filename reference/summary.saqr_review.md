# Count the decisions of a keyword review

[`summary()`](https://rdrr.io/r/base/summary.html) on a
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
result counts the final decisions, and how often the AI agreed with the
person, on the blind pairs and on all pairs.
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
gives the formula of the agreement and its interval.

## Usage

``` r
# S3 method for class 'saqr_review'
summary(object, ...)
```

## Arguments

- object:

  A
  [`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
  result.

- ...:

  Not used.

## Value

A `data.frame` with two rows, `pairs` = `"blind"` (the pairs shown
without the AI's answer: the unbiased measure of the AI) and `"all"`,
and the columns `total` (the pairs), `accept`, `reject` and `check` (the
final decisions), `ai_agreed` and `ai_disagreed` (over the pairs the
person decided and the AI judged `same` or `different`), `agreement`
(`ai_agreed` over the two, rounded to three decimals) and `ci_low` and
`ci_high` (its 95% Wilson interval). `agreement` and its interval are
`NA` when no pair counts.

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
#> file106547c9cc49c.csv: 3 pair(s) to check (0 of them blind), 0 accepted and 0 rejected by the AI. Write yours in decision_2.
pairs <- utils::read.csv(sheet)
answered <- transform(pairs, decision_2 = c("accept", "reject", "check"))
utils::write.csv(answered, sheet, row.names = FALSE, na = "")
report <- review_read(sheet)
summary(report)
#>   pairs total accept reject check ai_agreed ai_disagreed agreement ci_low
#> 1 blind     0      0      0     0         0            0        NA     NA
#> 2   all     3      1      1     1         0            0        NA     NA
#>   ci_high
#> 1      NA
#> 2      NA
```
