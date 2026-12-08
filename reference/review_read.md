# Read a checked keyword review sheet

`review_read()` reads a sheet from
[`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
after a person has checked it. It says how many pairs were accepted,
rejected or are still to check, how often the person overruled the AI,
and how often the AI agreed with the person on the pairs the person
decided blind. Each pair's `final` decision is the person's `decision_2`
where one is given, else the AI's `decision`; capitals and spaces around
a decision do not matter.

## Usage

``` r
review_read(file)
```

## Arguments

- file:

  The checked sheet: the `.xlsx` or `.csv` file
  [`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
  wrote. For a `.csv` file, the `_ai.csv` file beside it supplies the
  AI's answers, when it is there.

## Value

The decisions on the pairs.
[`print()`](https://rdrr.io/r/base/print.html) writes the report.

`as.data.frame(x)`, one row per pair:

- `pair`, `keyword`, `variant`, `name`: number, the two keywords and the
  name for both;

- `decision`, `decision_2`, `final`: decision of the language model, of
  the person (`NA` without one), and the final decision;

- `ai_verdict`: answer of the language model; `NA` when unavailable;

- `blind`: whether the answer was hidden from the person.

`as.data.frame(x, table = "replace")`, one row per keyword to replace:
`OLD` and `NEW`, as applied by
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md).

`summary(x)`, one row for the `"blind"` pairs and one for `"all"` pairs:

- `total`, `accept`, `reject`, `check`: numbers of pairs;

- `ai_agreed`, `ai_disagreed`: numbers of pairs decided by the person
  and judged `same` or `different` by the language model;

- `agreement`, `ci_low`, `ci_high`: proportion of agreement and 95%
  Wilson interval; `NA` without such pairs.

Raises `scientometrics_bad_input` when `file` is not one path to a file
that exists, for an `.xlsx` file without a `review` sheet, for a sheet
without the columns `pair`, `decision`, `name`, `keyword` and `variant`,
for a `decision` or `decision_2` other than `accept`, `reject` or
`check`, and for an accepted pair without a `name`;
`scientometrics_missing_package` for an `.xlsx` file without readxl.

## Details

The AI agreed with the person on a pair when it said `same` and the
person accepted it, or `different` and the person rejected it; pairs the
AI was `unsure` about, and pairs the person did not decide, are left
out. The agreement is the share of pairs on which it agreed, \\(k /
n\\), with the 95% Wilson score interval, \$\$\frac{\hat p +
\frac{z^2}{2n} \pm z \sqrt{\frac{\hat p (1 - \hat p)}{n} +
\frac{z^2}{4n^2}}}{1 + \frac{z^2}{n}},\$\$ where \\(\hat p = k / n\\)
and \\(z = 1.96\\). Only the blind pairs give an unbiased measure of the
AI: on the others the person saw its answer.

## See also

[`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
for the sheet;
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
#> fileffb92f19efd1.csv: 3 pair(s) to check (0 of them blind), 0 accepted and 0 rejected by the AI. Write yours in decision_2.
# The person's decisions in decision_2, written back to the sheet.
pairs <- utils::read.csv(sheet, fileEncoding = "UTF-8-BOM")
answered <- transform(pairs, decision_2 = c("accept", "reject", "accept"))
utils::write.csv(answered, sheet, row.names = FALSE, na = "")
report <- review_read(sheet)
report
#> fileffb92f19efd1.csv: 3 pairs, 2 accepted, 1 rejected, 0 still to check
#> You decided 3 pair(s) in decision_2, overruling the AI on 0
summary(report)
#>   pairs total accept reject check ai_agreed ai_disagreed agreement ci_low
#> 1 blind     0      0      0     0         0            0        NA     NA
#> 2   all     3      2      1     0         0            0        NA     NA
#>   ci_high
#> 1      NA
#> 2      NA
as.data.frame(report, table = "replace")
#>                 OLD                         NEW
#> 1 SOCIAL NETWORKING              SOCIAL NETWORK
#> 2               NLP NATURAL LANGUAGE PROCESSING
keyword_clean(papers, replace = report)
#> keywords: 4 keywords from 6 written forms, 2 papers changed
#>       id                        title
#> 1 P00001 Coaching for behavior change
#> 2 P00002     Behaviour change at work
#> 3 P00003           Networks at school
#>                                                       keywords year
#> 1 BEHAVIOR CHANGE; SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING 2021
#> 2                             BEHAVIOUR CHANGE; SOCIAL NETWORK 2022
#> 3                  SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING 2023
#>                             keywords_original
#> 1        BEHAVIOR CHANGE; SOCIAL NETWORK; NLP
#> 2         BEHAVIOUR CHANGE; SOCIAL NETWORKING
#> 3 SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING
```
