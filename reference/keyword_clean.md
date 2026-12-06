# Give each keyword one written form

`keyword_clean()` rewrites the keywords of every paper so that one
keyword is written one way, and keeps the keywords as they were beside
them. It answers the question every count of keywords depends on: which
written forms are one keyword? By default only what carries no meaning
is merged: capitals and spacing, and every keyword is written in
capitals. Every other way two keywords can differ is a kind that is
merged only when named in `include`. With `decisions`, the pairs that
may be one keyword and were not merged are written to a sheet for a
person to answer;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
applies the answers.

## Usage

``` r
keyword_clean(
  data,
  include = "conservative",
  decisions = NULL,
  find = "all",
  threshold = NULL,
  min_papers = 5,
  columns = "keywords",
  replace = NULL,
  remove = NULL,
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

- include:

  The kinds of difference merged without asking: one or more of
  `"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"` and
  `"brackets"`, or `"all"` for every one. Default `"conservative"`:
  capitals and spacing only.

- decisions:

  `NULL` (the default) writes no sheet. The path of a new `.xlsx` or
  `.csv` file writes the pairs left to decide there; the data is cleaned
  and returned all the same. An `.xlsx` sheet needs writexl.

- find:

  The finders that look for pairs for the sheet: one or more of
  `"spelling"`, `"word_order"`, `"fingerprint"`, `"stem"`, `"acronym"`
  and `"edit"`, `"all"` (the default) or `"none"` (the kinds not
  included are then the only pairs). Read only with `decisions`.

- threshold:

  How alike two values must be for `"spelling"` and `"edit"`: one number
  above 0 and at most 1, which sets both. Default `NULL`: 0.7 for
  `"spelling"`, 0.9 for `"edit"`.

- min_papers:

  Only keywords in at least this many papers go to the sheet. Default 5.
  It changes nothing in the data.

- columns:

  The keyword columns, cleaned together so that they agree on every
  spelling. Default `"keywords"`; bibliometrix tags such as `"DE"` and
  `"ID"` are read too.

- replace:

  A table of replacements applied before anything else: a data frame
  with the columns `OLD` and `NEW`, the path of a `.csv`, `.xlsx` or
  `.xls` file holding one, an
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  result or a
  [`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
  file (its accepted pairs are applied), or a list of them, applied in
  order so that a later table corrects an earlier one. Default `NULL`:
  none.

- remove:

  Keywords to take out after the cleaning: the search terms of the study
  (`learning analytics` in a study of learning analytics) or words too
  general to say anything. A character vector, or a data frame, `.csv`
  or `.xlsx` file whose first column holds them. Only a whole keyword is
  removed, never part of one (`learning` leaves `machine learning`);
  capitals and spacing are overlooked, and a paper left with no keyword
  gets `NA`. A message counts what was removed and names the values the
  data does not hold. Default `NULL`: nothing.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

A `data.frame`, the bibliography in tidy columns, one row per paper and
in the same order: each column of `columns` holds the cleaned keywords
in capitals, joined by `"; "`, each keyword once per paper, and
`<column>_original` the keywords as they were (kept from an earlier run
when the data has it). A paper where nothing changes keeps its cell
exactly as written. Messages count the written forms and the keywords
they became, the papers changed, and name what was treated as one.

The sheet written to `decisions` has one row per pair: `from` (the
keyword in fewer papers), `to`, `kind` (the kinds and finders that found
the pair, `combined` for several kinds at once), `similarity` (the edit
similarity, rounded to three decimals), `papers` and `papers_to` (the
papers under each keyword) and `merge`, empty, for `yes` or `no`. The
pairs most alike come first.

Raises `scientometrics_bad_input` when `data` is not a data frame, when
a column of `columns` is not in it or holds no text, for an `include`,
`find`, `threshold` or `min_papers` outside the values above, for a
`replace` table without `OLD` and `NEW` or a `replace` file that does
not exist, for a `remove` that holds no value, and for a `decisions`
path that does not end in `.xlsx` or `.csv` or that exists. Raises
`scientometrics_missing_package` for an `.xlsx` file without readxl or
writexl. Warns `scientometrics_replace_conflict` when two rows of
`replace` give one keyword two new forms (the later row wins).

## Details

The kinds of `include` are `"punctuation"` (`E-LEARNING.` and
`E-LEARNING`; a leading `#`, quotes and other signs), `"hyphens"`
(`CHAT-BOT`, `CHAT BOT`, `CHATBOT`), `"accents"` (`NAIVE` and `NAÏVE`),
`"plurals"` (`MOOCS` and `MOOC`; `CASE STUDIES` and `CASE STUDY`) and
`"brackets"` (a plural marker as in `VOICE ASSISTANT(S)`, or an acronym
in brackets as in `NATURAL LANGUAGE PROCESSING (NLP)`, is dropped). Of
the forms that are one keyword, the one kept is a `NEW` term of
`replace` when one is among them, then the form in most papers, then the
shorter, then the first in the alphabet. The order of the words is never
changed.

The finders of `find` only look for pairs for the sheet; they merge
nothing. `"spelling"` takes pairs whose three-letter chunks have a
Jaccard similarity of at least 0.7, proposed by MinHash (Broder, 1997);
`"word_order"` the same words in another order (`PSYCHOLOGY, CLINICAL`);
`"fingerprint"` the same set of letter pairs; `"stem"` words with the
same stems, by the Snowball English stemmer, a revision of Porter's
(Porter, 1980), which needs SnowballC; `"acronym"` a keyword whose
letters are the initials of another (`NLP` and
`NATURAL LANGUAGE PROCESSING`); and `"edit"` an edit similarity of at
least 0.9 (1 minus the Levenshtein distance over the longer length),
among keywords that start with the same two letters. Spelled alike is
not the same concept (`JUSTICE` and `INJUSTICE`), which is why a pair is
never merged without an answer.

## References

Broder, A. Z. (1997). On the resemblance and containment of documents.
In *Proceedings. Compression and Complexity of SEQUENCES 1997* (pp.
21-29). IEEE.
[doi:10.1109/SEQUEN.1997.666900](https://doi.org/10.1109/SEQUEN.1997.666900)

Porter, M. F. (1980). An algorithm for suffix stripping. *Program,
14*(3), 130-137.
[doi:10.1108/eb046814](https://doi.org/10.1108/eb046814)

## See also

[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
to apply the answers of the sheet;
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
for pairs judged by a language model;
[`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md);
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
and
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
the other cleaners.

## Examples

``` r
papers <- data_tidy(data.frame(
  keywords = c("MOOC; Chat-bots; Learning analytics", "moocs; Chatbot", "MOOC; NLP",
               "Moocs; chatbot; natural language processing"),
  year = 2020:2023
))
# Nine written forms, seven keywords: only capitals are set aside.
keyword_clean(papers)
#> keywords: 7 keywords from 9 written forms, 3 papers changed
#>       id                                    keywords year
#> 1 P00001         MOOC; CHAT-BOTS; LEARNING ANALYTICS 2020
#> 2 P00002                              MOOCS; CHATBOT 2021
#> 3 P00003                                   MOOC; NLP 2022
#> 4 P00004 MOOCS; CHATBOT; NATURAL LANGUAGE PROCESSING 2023
#>                             keywords_original
#> 1         MOOC; Chat-bots; Learning analytics
#> 2                              moocs; Chatbot
#> 3                                   MOOC; NLP
#> 4 Moocs; chatbot; natural language processing
keyword_clean(papers, include = c("plurals", "hyphens"))
#> keywords: 5 keywords from 9 written forms, 3 papers changed
#> keywords: forms that differ only by plurals, hyphens are one keyword
#>       id                                   keywords year
#> 1 P00001          MOOC; CHATBOT; LEARNING ANALYTICS 2020
#> 2 P00002                              MOOC; CHATBOT 2021
#> 3 P00003                                  MOOC; NLP 2022
#> 4 P00004 MOOC; CHATBOT; NATURAL LANGUAGE PROCESSING 2023
#>                             keywords_original
#> 1         MOOC; Chat-bots; Learning analytics
#> 2                              moocs; Chatbot
#> 3                                   MOOC; NLP
#> 4 Moocs; chatbot; natural language processing
keyword_clean(papers, replace = data.frame(OLD = "NLP", NEW = "NATURAL LANGUAGE PROCESSING"))
#> keywords: 6 keywords from 9 written forms, 4 papers changed
#>       id                                    keywords year
#> 1 P00001         MOOC; CHAT-BOTS; LEARNING ANALYTICS 2020
#> 2 P00002                              MOOCS; CHATBOT 2021
#> 3 P00003           MOOC; NATURAL LANGUAGE PROCESSING 2022
#> 4 P00004 MOOCS; CHATBOT; NATURAL LANGUAGE PROCESSING 2023
#>                             keywords_original
#> 1         MOOC; Chat-bots; Learning analytics
#> 2                              moocs; Chatbot
#> 3                                   MOOC; NLP
#> 4 Moocs; chatbot; natural language processing
keyword_clean(papers, remove = "learning analytics")
#> keywords: 7 keywords from 9 written forms, 3 papers changed
#> clean_keywords: remove: keywords: 1 of 1 values found; 1 entries removed from 1 papers; 0 papers left with none
#>       id                                    keywords year
#> 1 P00001                             MOOC; CHAT-BOTS 2020
#> 2 P00002                              MOOCS; CHATBOT 2021
#> 3 P00003                                   MOOC; NLP 2022
#> 4 P00004 MOOCS; CHATBOT; NATURAL LANGUAGE PROCESSING 2023
#>                             keywords_original
#> 1         MOOC; Chat-bots; Learning analytics
#> 2                              moocs; Chatbot
#> 3                                   MOOC; NLP
#> 4 Moocs; chatbot; natural language processing

# The pairs left to decide, for a person to answer.
sheet <- tempfile(fileext = ".csv")
cleaned <- keyword_clean(papers, decisions = sheet, min_papers = 1)
#> keywords: 7 keywords from 9 written forms, 3 papers changed
#> clean_keywords: 3 pairs to decide written to /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpZpz3j9/file16aeb7441c2f4.csv (1 acronym, 1 combined, 1 plurals, 1 stem)
#> clean_keywords: answer yes or no in `merge`, then data_replace(data, "keywords", "/var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpZpz3j9/file16aeb7441c2f4.csv")
utils::read.csv(sheet)
#>        from                          to          kind similarity papers
#> 1     MOOCS                        MOOC plurals, stem      0.800      2
#> 2 CHAT-BOTS                     CHATBOT      combined      0.778      1
#> 3       NLP NATURAL LANGUAGE PROCESSING       acronym      0.111      1
#>   papers_to merge
#> 1         2    NA
#> 2         2    NA
#> 3         1    NA
```
