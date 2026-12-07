# Write suggested keyword merges to a sheet for a person to check

`review_write()` writes the pairs of an
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
or
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
result to a file a person can check in a spreadsheet and pass back
later. `decision` is the AI's (see
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md));
`decision_2` is the person's and starts empty. Where `decision_2` is
filled (`accept`, `reject` or `check`) it overrules `decision`; where it
is left empty, the AI's `decision` stands. `name` is the name both
keywords will get, and may be corrected. The checked file is applied
with `keyword_clean(replace = )` and read with
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md).
(Author merges are decided in the sheet of
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md).)

## Usage

``` r
review_write(x, file)
```

## Arguments

- x:

  An
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  result, or a
  [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
  result (every pair is then `check`).

- file:

  The file to write, which must not exist, since it may hold decisions:
  an `.xlsx` file, with two sheets, `review` and `ai` (needs writexl),
  or a `.csv` file, with the AI's answers, the hidden ones included, in
  a second file beside it, `<name>_ai.csv`, to be kept for
  [`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md).
  A `.csv` is written in UTF-8 with a byte-order mark, and is read back
  also when saved with `;` between the columns, as Excel does in many
  countries.

## Value

`file`, invisibly. The sheet `review` (or the `.csv` file) has one row
per pair: `decision`, `decision_2`, `name`, `keyword`, `variant`,
`keyword_papers`, `variant_papers`, `cosine`, `ai_verdict`,
`ai_confidence`, `ai_reason` (all three empty on a blind pair), `audit`
(`TRUE` on a blind pair), `note` (empty, for the person), `found_by`,
`together`, `shared_keywords`, `example_keyword`, `example_variant`,
`column` and `pair`. The sheet `ai` (or `<name>_ai.csv`) has one row per
pair with the AI's own answers: `pair`, `ai_decision`, `ai_verdict`,
`ai_name`, `ai_confidence`, `ai_reason`, `ai_model` and `prompt` (the
version of the instructions). A message counts the pairs to check, the
blind ones and those the AI accepted and rejected.

Raises `scientometrics_bad_input` when `x` is not a
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
or
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
result, when `file` does not end in `.xlsx` or `.csv`, and when it, or
its `_ai.csv`, exists; `scientometrics_missing_package` for an `.xlsx`
file without writexl.

## Details

The pairs to `check` come first, then `reject`, then `accept`; within
each, in the order of the result. One in ten of the pairs the AI
accepted or rejected (at least one when there are any), drawn at random
with a fixed seed, is shown blind: its `decision` is `check` and the
AI's answer is hidden. The person's `decision_2` on those pairs tells
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
how often the AI is right. The random state of the session is left as it
was.

## See also

[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
for the AI's decisions;
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
to read the checked sheet;
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
to apply it.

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
#> file11c032e726455.csv: 3 pair(s) to check (0 of them blind), 0 accepted and 0 rejected by the AI. Write yours in decision_2.
utils::read.csv(sheet)
#>   decision decision_2                        name                     keyword
#> 1    check         NA              SOCIAL NETWORK              SOCIAL NETWORK
#> 2    check         NA             BEHAVIOR CHANGE             BEHAVIOR CHANGE
#> 3    check         NA NATURAL LANGUAGE PROCESSING NATURAL LANGUAGE PROCESSING
#>             variant keyword_papers variant_papers cosine ai_verdict
#> 1 SOCIAL NETWORKING              2              1     NA         NA
#> 2  BEHAVIOUR CHANGE              1              1     NA         NA
#> 3               NLP              1              1     NA         NA
#>   ai_confidence ai_reason audit note    found_by together shared_keywords
#> 1            NA        NA FALSE   NA word ending        0             0.0
#> 2            NA        NA FALSE   NA    spelling        0             0.0
#> 3            NA        NA FALSE   NA     acronym        0             0.5
#>                                     example_keyword
#> 1 Coaching for behavior change | Networks at school
#> 2                      Coaching for behavior change
#> 3                                Networks at school
#>                example_variant column pair
#> 1     Behaviour change at work     DE    1
#> 2     Behaviour change at work     DE    2
#> 3 Coaching for behavior change     DE    3
```
