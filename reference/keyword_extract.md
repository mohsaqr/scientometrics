# Read keywords out of the abstracts

`keyword_extract()` reads keywords out of a text column, the abstracts
by default, and writes them to a new column beside the authors' own. The
result is a keyword column like any other:
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
and
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
work on it, and it gives keywords to the papers whose authors gave none.
It needs no language model and no other package.

## Usage

``` r
keyword_extract(
  data,
  method = c("rake", "tfidf", "textrank", "ngrams"),
  n = 5,
  ngrams = 3,
  min_papers = 2,
  column = "abstract",
  to = NULL,
  stop_words = NULL,
  boilerplate = FALSE,
  window = 2,
  scores = FALSE,
  span = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper.

- method:

  `"rake"` (the default), `"tfidf"`, `"textrank"` or `"ngrams"`.

- n:

  The most keywords per paper, a whole number of at least 1. Default 5;
  for `"ngrams"`, every term unless `n` is given.

- ngrams:

  The longest phrase, in words; for `"ngrams"`, the length of every
  term. Default 3.

- min_papers:

  A phrase is kept when at least this many texts have it. Default 2.

- column:

  The text column. Default `"abstract"`; a bibliometrix tag such as
  `"AB"` is read too.

- to:

  The new column the keywords are written to. Default `NULL`:
  `keywords_<method>`, such as `keywords_rake`.

- stop_words:

  Words that end a phrase, added to the English stop words the function
  knows; capitals do not matter. Default `NULL`: none added.

- boilerplate:

  `TRUE` also ends a phrase at four words that head the parts of an
  abstract: `paper`, `results`, `methods` and `discussion`. Default
  `FALSE`: no word is set aside but the stop words.

- window:

  For `"textrank"`, two words are joined when at most this many words
  apart, counting both: a whole number of at least 2. Default 2, next to
  each other.

- scores:

  `TRUE` returns the keywords with their scores in place of the
  bibliography. Default `FALSE`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

With `scores = FALSE`, a `data.frame`: the bibliography in tidy columns,
one row per paper and in the same order, with the column `to` added: the
keywords of the paper, best first, joined by `"; "`, and `NA` for a
paper without text or without a kept phrase. With `scores = TRUE`, a
`data.frame` with one row per paper and keyword: `id` (the paper),
`rank` (1 for the best of the paper), `keyword` and `score` (the score
of the method). A message counts the papers with text, the keywords and
the distinct keywords.

Raises `scientometrics_bad_input` when `data` is not a data frame with
papers, when `column` is not in it, when no text holds a word, when `to`
is a column the data already has (with `scores = FALSE`), and for an
`n`, `ngrams`, `min_papers`, `window`, `stop_words`, `boilerplate` or
`scores` outside the values above. Warns `scientometrics_no_converge`
when the PageRank of `"textrank"` has not settled after 200 passes.

## Details

A candidate phrase is a stretch of words between two stop words or two
punctuation marks; a number ends a phrase too, and the copyright line
that ends a Scopus abstract is left out. The methods rank the candidates
of each text:

- `"rake"` (Rose et al., 2010): a word scores its degree over its
  frequency, the number of words it stands with in the candidate phrases
  of the text (itself included) over the times it is written, and a
  phrase the sum of its words. It favours longer phrases, and reads one
  text at a time. A phrase longer than `ngrams` words is no candidate.

- `"tfidf"` (Sparck Jones, 1972; Salton & Buckley, 1988): every stretch
  of one to `ngrams` words scores \$\$\mathrm{tf} \times \log(N /
  n),\$\$ the times it is written in the text, times the logarithm of
  the number of texts \\(N\\) over the number of texts that have it
  \\(n\\). It favours what sets a text apart; a phrase in every text
  scores 0 and comes last.

- `"textrank"`: the words of a text are a graph, two words joined when
  they are written within `window` words of each other in one phrase,
  weighted by the times they are; a word scores its PageRank in that
  graph (Brin & Page, 1998; damping 0.85, until no score moves by 1e-8,
  at most 200 passes), and a phrase the sum of its words. The scores of
  the words of a text add to 1.

- `"ngrams"`: every stretch of exactly `ngrams` words, scored by the
  times it is written in the text: the terms of
  [`bibliometrix::termExtraction()`](https://rdrr.io/pkg/bibliometrix/man/termExtraction.html)
  for counting across the corpus, except that a stretch never runs over
  a stop word, a number or a punctuation mark, so no term joins the end
  of one sentence to the start of the next. All are kept unless `n` is
  given.

None of the four reads grammar: a phrase is what the stop words leave,
not a noun phrase, and it may hold a verb. A phrase is kept only when at
least `min_papers` texts have it, since a keyword that one paper alone
carries joins nothing; with one text, every phrase is kept. A phrase
written twice in a text is one keyword of it. Among phrases of equal
score the first written comes first.

## References

Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual
Web search engine. *Computer Networks and ISDN Systems, 30*(1-7),
107-117.
[doi:10.1016/S0169-7552(98)00110-X](https://doi.org/10.1016/S0169-7552%2898%2900110-X)

Rose, S., Engel, D., Cramer, N., & Cowley, W. (2010). Automatic keyword
extraction from individual documents. In M. W. Berry & J. Kogan (Eds.),
*Text mining: Applications and theory* (pp. 1-20). Wiley.
[doi:10.1002/9780470689646.ch1](https://doi.org/10.1002/9780470689646.ch1)

Salton, G., & Buckley, C. (1988). Term-weighting approaches in automatic
text retrieval. *Information Processing & Management, 24*(5), 513-523.
[doi:10.1016/0306-4573(88)90021-0](https://doi.org/10.1016/0306-4573%2888%2990021-0)

Sparck Jones, K. (1972). A statistical interpretation of term
specificity and its application in retrieval. *Journal of Documentation,
28*(1), 11-21. [doi:10.1108/eb026526](https://doi.org/10.1108/eb026526)

## See also

[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
to clean the column;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
and
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
to count it.

## Examples

``` r
papers <- data_tidy(data.frame(
  abstract = c("Learning analytics supports feedback in online learning.",
               "We study feedback and learning analytics in higher education.",
               "Online learning in higher education needs timely feedback.",
               NA),
  year = 2021:2024
))
keyword_extract(papers)
#> extract_keywords: rake: 3 of 4 papers have text in `abstract`; 2 keywords, 1 distinct, for 2 papers
#>       id                                                      abstract year
#> 1 P00001      Learning analytics supports feedback in online learning. 2021
#> 2 P00002 We study feedback and learning analytics in higher education. 2022
#> 3 P00003    Online learning in higher education needs timely feedback. 2023
#> 4 P00004                                                          <NA> 2024
#>     keywords_rake
#> 1 online learning
#> 2            <NA>
#> 3 online learning
#> 4            <NA>
# "analytics" is in two of the three texts: log(3 / 2) = 0.41.
keyword_extract(papers, method = "tfidf", ngrams = 1, scores = TRUE)
#> extract_keywords: tfidf: 3 of 4 papers have text in `abstract`; 14 keywords, 6 distinct, for 3 papers
#>        id rank   keyword     score
#> 1  P00001    1 analytics 0.4054651
#> 2  P00001    2    online 0.4054651
#> 3  P00001    3  learning 0.0000000
#> 4  P00001    4  feedback 0.0000000
#> 5  P00002    1 analytics 0.4054651
#> 6  P00002    2    higher 0.4054651
#> 7  P00002    3 education 0.4054651
#> 8  P00002    4  feedback 0.0000000
#> 9  P00002    5  learning 0.0000000
#> 10 P00003    1    online 0.4054651
#> 11 P00003    2    higher 0.4054651
#> 12 P00003    3 education 0.4054651
#> 13 P00003    4  learning 0.0000000
#> 14 P00003    5  feedback 0.0000000
keyword_extract(papers, method = "ngrams", ngrams = 2, scores = TRUE)
#> extract_keywords: ngrams: 3 of 4 papers have text in `abstract`; 6 keywords, 3 distinct, for 3 papers
#>       id rank            keyword score
#> 1 P00001    1 learning analytics     1
#> 2 P00001    2    online learning     1
#> 3 P00002    1 learning analytics     1
#> 4 P00002    2   higher education     1
#> 5 P00003    1    online learning     1
#> 6 P00003    2   higher education     1
```
