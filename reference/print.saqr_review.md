# Print a keyword review report

Prints the name of the checked sheet, the pairs accepted, rejected and
still to check, the pairs the person decided and on how many of them the
person overruled the AI, and, for the blind pairs, how often the AI
agreed with the person, with the 95% Wilson interval.

## Usage

``` r
# S3 method for class 'saqr_review'
print(x, ...)
```

## Arguments

- x:

  A
  [`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
  result.

- ...:

  Not used.

## Value

`x`, invisibly.

## See also

[`summary.saqr_review()`](https://pak.dynasite.org/scientometrics/reference/summary.saqr_review.md)
for the counts as a table.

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
#> file1113f5a95b97f.csv: 3 pair(s) to check (0 of them blind), 0 accepted and 0 rejected by the AI. Write yours in decision_2.
report <- review_read(sheet)
print(report)
#> file1113f5a95b97f.csv: 3 pairs, 0 accepted, 0 rejected, 3 still to check
#> You decided 0 pair(s) in decision_2, overruling the AI on 0
```
