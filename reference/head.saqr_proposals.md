# Keep the first suggested keyword merges

[`head()`](https://rdrr.io/r/utils/head.html) on a
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
or
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
result keeps its first `n` pairs, in its order: the closest in meaning
(`cosine`) first, or, without `cosine`, the pairs touching most papers.
Use it to try a model on a few pairs before sending them all to
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md).

## Usage

``` r
# S3 method for class 'saqr_proposals'
head(x, n = 20L, ...)
```

## Arguments

- x:

  A
  [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
  or
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  result.

- n:

  The number of pairs to keep, 0 or more. Default 20.

- ...:

  Not used.

## Value

A result of the same class, `saqr_proposals`, with at most `n` pairs;
every other part is unchanged. Raises `scientometrics_bad_input` for an
`n` that is not one number, 0 or more.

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
head(merges, 2)
#> 2 possible merges in DE (spelling 1, word ending 1)
#> AI: not asked yet
#> 
#>  pair keyword         variant           found_by   
#>  1    SOCIAL NETWORK  SOCIAL NETWORKING word ending
#>  2    BEHAVIOR CHANGE BEHAVIOUR CHANGE  spelling   
```
