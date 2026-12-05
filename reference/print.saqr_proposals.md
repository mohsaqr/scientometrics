# Print suggested keyword merges

Prints the number of pairs of a
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
or
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
result, how they were found, what the AI answered and decided so far,
and the first `n` pairs, clipped to the width of the console.

## Usage

``` r
# S3 method for class 'saqr_proposals'
print(x, n = 10, ...)
```

## Arguments

- x:

  A
  [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
  or
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  result.

- n:

  The number of pairs shown. Default 10.

- ...:

  Not used.

## Value

`x`, invisibly.

## See also

[`as.data.frame.saqr_proposals()`](https://pak.dynasite.org/scientometrics/reference/as.data.frame.saqr_proposals.md)
for every pair.

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
  keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
               "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
  year = 2021:2023
))
merges <- review_suggest(papers, meaning = FALSE)
print(merges, n = 2)
#> 3 possible merges in DE (spelling 1, word ending 1, acronym 1)
#> AI: not asked yet
#> 
#>  pair keyword         variant           found_by   
#>  1    SOCIAL NETWORK  SOCIAL NETWORKING word ending
#>  2    BEHAVIOR CHANGE BEHAVIOUR CHANGE  spelling   
#> ... 1 more: as.data.frame(x)
```
