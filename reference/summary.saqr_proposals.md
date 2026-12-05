# Count suggested keyword merges by how they were found

[`summary()`](https://rdrr.io/r/base/summary.html) on a
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
or
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
result counts the pairs for each way they were found, and how the AI
judged them. It says where the pairs come from, and how far
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
has got.

## Usage

``` r
# S3 method for class 'saqr_proposals'
summary(object, ...)
```

## Arguments

- object:

  A
  [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
  or
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  result.

- ...:

  Not used.

## Value

A `data.frame` with one row per distinct `found_by` (such as
`"spelling"` or `"spelling + word order"`), in the order of the
alphabet: `found_by`, `pairs`, and of those pairs how many the AI judged
`same`, `different` or `unsure`, how many it `failed` to answer
readably, and how many it has not been asked about (`not_asked`). The
five counts add to `pairs`. No row for a result without pairs.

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
summary(merges)
#>      found_by pairs same different unsure failed not_asked
#> 1     acronym     1    0         0      0      0         1
#> 2    spelling     1    0         0      0      0         1
#> 3 word ending     1    0         0      0      0         1
```
