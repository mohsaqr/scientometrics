# Suggest pairs of keywords that may name one concept

`review_suggest()` finds pairs of keywords that may name the same
concept, so that a language model
([`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md))
and a person
([`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md))
can judge them. Nothing is merged here. Use it on data that
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
has already cleaned, so that the forms it merges are not proposed again.

## Usage

``` r
review_suggest(
  data,
  columns = "DE",
  skip = NULL,
  meaning = TRUE,
  include = "conservative",
  span = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, usually the result of
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md).
  Its titles, when it has them, give the example titles.

- columns:

  The keyword columns, each read on its own. Default `"DE"`, the
  bibliometrix tag of the tidy column `keywords`; tidy names are read
  too.

- skip:

  Paths of review sheets from earlier rounds
  ([`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
  files): the pairs decided there (`accept` or `reject`) are not
  suggested again. Default `NULL`.

- meaning:

  `TRUE` (the default) compares meanings with Sentence-BERT: it adds the
  `meaning` pairs and the `cosine` that orders all pairs. It needs the
  sbert package and its model, downloaded once. `FALSE` leaves `cosine`
  empty.

- include:

  What already counts as one keyword, as in
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md):
  forms that are one are not proposed as a pair. Default
  `"conservative"`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

A `saqr_proposals` object: the pairs, with room for the AI's answers.
Print it for an overview. `as.data.frame(x)` gives one row per pair, in
the order above: `pair` (its number), `keyword` (the suggested name),
`variant`, `decision` (`check` until
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
fills it), `found_by` (`spelling`, `word order`, `word ending`,
`acronym`, `meaning`, or several joined by `" + "`), `keyword_papers`,
`variant_papers`, `cosine` (-1 to 1, `NA` without `meaning`), and the
AI's `ai_verdict`, `ai_name`, `ai_confidence` and `ai_reason` (`NA`
until
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)).
`as.data.frame(x, table = "evidence")` gives, per `pair`: `column`,
`together` (the papers that list both: a hint that the two differ),
`shared_keywords` (the share of the other keywords of the two that they
have in common, `NA` when they have none), `similarity` (1 minus the
edit distance over the longer length, rounded to two decimals),
`example_keyword` and `example_variant` (up to two titles of papers with
each) and `ai_model`. [`summary()`](https://rdrr.io/r/base/summary.html)
counts the pairs by `found_by`.

Raises `scientometrics_bad_input` when `data` is not a data frame, when
a column of `columns` is not in it or holds no text, for a `meaning`
that is not `TRUE` or `FALSE`, for an `include` outside the kinds of
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
for a `skip` that is not paths, and for a `skip` sheet
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
refuses; `scientometrics_missing_package` when `meaning = TRUE` and
sbert is not installed.

## Details

A pair is suggested when the two keywords differ by

- **spelling**: one or two letters (`BEHAVIOR CHANGE` and
  `BEHAVIOUR CHANGE`). One edit needs keywords of five letters or more,
  two edits ten or more, and the numbers must agree, so `WEB 2.0` and
  `WEB 3.0`, or `AI` and `AR`, are not suggested. Keywords are compared
  with those that share their first or their last letter;

- **word order**: the same words in another order, stop words and
  plurals set aside (`DATA ANALYSIS` and `ANALYSIS OF DATA`);

- **word ending**: the same words once one common ending is taken off
  each, where four letters remain (`SOCIAL NETWORK` and
  `SOCIAL NETWORKING`);

- **acronym**: one is the other's initials (`RNN` and
  `RECURRENT NEURAL NETWORK`), at most five long forms per acronym; a
  phrase that holds the acronym as a word (`AI INTERVIEWER`) is not its
  long form;

- **meaning**: the two mean nearly the same, by a cosine of at least 0.9
  between their Sentence-BERT embeddings (Reimers & Gurevych, 2019;
  all-MiniLM-L6-v2, through the sbert package). A narrower term
  (`CHATBOT` and `SMART CHATBOT`) is not suggested this way.

The keyword in more papers is suggested as the name (`keyword`), then
the shorter, then the first in the alphabet; for an acronym, the long
form. Look-alikes such as `MEDIATION` and `MEDITATION` are suggested on
purpose: telling them apart is the reviewer's job. With `meaning = TRUE`
every pair gets a `cosine`, how close the two are in meaning, and the
pairs closest in meaning come first, so that look-alikes with different
meanings (`ONTOLOGY` and `ONCOLOGY`, 0.26) sink to the bottom. The
embeddings cannot read acronyms, so acronym pairs score low whether
right or wrong, and they barely see word order (`TEXT TO SPEECH` and
`SPEECH TO TEXT`, 0.97). The cosine orders the pairs;
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
and the person decide them. Without `meaning`, the pairs touching most
papers come first.

## References

Reimers, N., & Gurevych, I. (2019). Sentence-BERT: Sentence embeddings
using Siamese BERT-networks. In *Proceedings of the 2019 Conference on
Empirical Methods in Natural Language Processing and the 9th
International Joint Conference on Natural Language Processing
(EMNLP-IJCNLP)* (pp. 3982-3992). Association for Computational
Linguistics.
[doi:10.18653/v1/D19-1410](https://doi.org/10.18653/v1/D19-1410)

## See also

[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
to have a language model judge the pairs;
[`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
and
[`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
for a person to check them;
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
to apply them.

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
  keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
               "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
  year = 2021:2023
))
merges <- review_suggest(papers, meaning = FALSE)
# By spelling, word order, word ending and acronym; `meaning = TRUE` adds
# the sbert model, once downloaded.
merges
#> 3 possible merges in DE (spelling 1, word ending 1, acronym 1)
#> AI: not asked yet
#> 
#>  pair keyword                     variant           found_by   
#>  1    SOCIAL NETWORK              SOCIAL NETWORKING word ending
#>  2    BEHAVIOR CHANGE             BEHAVIOUR CHANGE  spelling   
#>  3    NATURAL LANGUAGE PROCESSING NLP               acronym    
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
summary(merges)
#>      found_by pairs same different unsure failed not_asked
#> 1     acronym     1    0         0      0      0         1
#> 2    spelling     1    0         0      0      0         1
#> 3 word ending     1    0         0      0      0         1
```
