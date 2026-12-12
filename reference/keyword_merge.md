# Apply a checked sheet of keyword names

`keyword_merge()` cleans the keywords as
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
does, then applies a sheet of merges that a person, a language model or
a tool such as OpenRefine has checked. The sheet has the columns
`keyword`, `keyword_backup`, `name` and `merge`. A sheet written by
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
with `from`, `to` and `merge`, is applied by
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md).

## Usage

``` r
keyword_merge(
  data,
  decisions,
  by = c("merge", "edit"),
  columns = "DE",
  replace = NULL,
  output = c("all", "minimal"),
  merge_column = "merge",
  include = "conservative",
  verbose = FALSE,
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

- decisions:

  The checked sheet: a data frame (as read with
  [`readxl::read_excel()`](https://readxl.tidyverse.org/reference/read_excel.html)),
  or the path of the `.csv`, `.xlsx` or `.xls` file.

- by:

  `"merge"` (the default) reads the answers in `merge_column`; `"edit"`
  reads the edits of `keyword` against `keyword_backup`.

- columns:

  The keyword columns. Default `"DE"`, the bibliometrix tag of the tidy
  column `keywords`; tidy names are read too.

- replace:

  A table of replacements applied first, as in
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md).
  Default `NULL`.

- output:

  `"all"` (the default) keeps the keywords as they were in
  `<column>_original`; `"minimal"` rewrites the keyword columns and adds
  nothing.

- merge_column:

  With `by = "merge"`, the column of `yes` and `no` answers. Default
  `"merge"`. Several columns, such as `c("merge_KB", "merge_LLM")`, are
  read in order: on each row the first with an answer decides, and a
  later column is read only where the earlier ones are empty. Not read
  with `by = "edit"`.

- include:

  The kinds of difference merged without asking, as in
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md).
  Default `"conservative"`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

A `data.frame`, the bibliography in tidy columns, one row per paper and
in the same order, with the keyword columns rewritten where they change
(in capitals, joined by `"; "`) and, with `output = "all"`, the keywords
as they were in `<column>_original`. Messages count, per column, the
written forms and the keywords they became, and the rows applied from
the sheet.

Raises `scientometrics_bad_input` when `data` is not a data frame, when
a column of `columns` is not in it or holds no text, when `decisions` is
missing or is not a data frame or the path of a file that exists; with
`by = "merge"`, for a sheet without `name`, every column of
`merge_column` and `keyword_backup` (or `keyword`), for an answer other
than empty, `yes` or `no`, and for a `merge_column` that is not distinct
column names; with `by = "edit"`, for a sheet without `keyword` and
`keyword_backup`; and for the arguments
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
refuses. Raises `scientometrics_missing_package` for an `.xlsx` file
without readxl.

## Details

A sheet is read one of two ways. With `by = "merge"`, each row answers
`yes` or `no` in `merge_column`: `yes` gives the keyword its `name`;
`no` keeps its own spelling, also where cleaning had merged it; an empty
answer leaves what cleaning does. `status` is not read, so a tool that
overwrites it changes nothing, and rows without a `keyword` or a `name`,
such as a prompt pasted under the table, are skipped. With
`by = "edit"`, every keyword whose `keyword` no longer equals its
untouched `keyword_backup` becomes the new text: an edited `confirmed`
row moves only that spelling, any other edited keyword moves with all
its spellings, and an edit of capitals or spacing alone changes nothing.
Rows are matched on `keyword_backup` (on `keyword` when a sheet has no
backup column). Pass the data as it was before cleaning, with the same
`columns` and `replace` as to
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md):
a confirmed merge marked `no` can only be undone from there.

The sheet decides nothing it leaves open: a keyword it gives two names
is merged only when both end at one name through the rest of the sheet,
and otherwise keeps its own, named by a warning of class
`scientometrics_replace_conflict`. In a `replace` table the later row
wins, for its order is the user's.

## See also

[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
and
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
for sheets with `from` and `to`;
[`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md),
its counterpart for institutions.

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("Chatbots in class", "Bots that talk", "Fairness at work"),
  keywords = c("CHATBOT; NATURAL LANGUAGE PROCESSING", "CHAT-BOTS; NLP",
               "INTERPERSONAL JUSTICE; NLP"),
  year = 2020:2022
))
# A checked sheet: NLP becomes its long form,
# CHAT-BOTS keeps its spelling.
checked <- data.frame(keyword = c("NLP", "CHAT-BOTS"),
                      keyword_backup = c("NLP", "CHAT-BOTS"),
                      name = c("NATURAL LANGUAGE PROCESSING", "CHATBOT"),
                      merge = c("yes", "no"))
keyword_merge(papers, decisions = checked)
#> keywords: 4 keywords from 5 written forms, 2 papers changed
#> keyword_merge: 1 merged, 1 kept apart (the decisions data frame)
#>       id             title                                           keywords
#> 1 P00001 Chatbots in class               CHATBOT; NATURAL LANGUAGE PROCESSING
#> 2 P00002    Bots that talk             CHAT-BOTS; NATURAL LANGUAGE PROCESSING
#> 3 P00003  Fairness at work INTERPERSONAL JUSTICE; NATURAL LANGUAGE PROCESSING
#>   year                    keywords_original
#> 1 2020 CHATBOT; NATURAL LANGUAGE PROCESSING
#> 2 2021                       CHAT-BOTS; NLP
#> 3 2022           INTERPERSONAL JUSTICE; NLP

# The same merge, as OpenRefine writes it: `keyword` edited,
# `keyword_backup` untouched.
edited <- data.frame(keyword = "NATURAL LANGUAGE PROCESSING", keyword_backup = "NLP")
keyword_merge(papers, decisions = edited, by = "edit")
#> keywords: 4 keywords from 5 written forms, 2 papers changed
#> keyword_merge: 1 edited keywords applied, 0 to a spelling not in the data (the decisions data frame)
#>       id             title                                           keywords
#> 1 P00001 Chatbots in class               CHATBOT; NATURAL LANGUAGE PROCESSING
#> 2 P00002    Bots that talk             CHAT-BOTS; NATURAL LANGUAGE PROCESSING
#> 3 P00003  Fairness at work INTERPERSONAL JUSTICE; NATURAL LANGUAGE PROCESSING
#>   year                    keywords_original
#> 1 2020 CHATBOT; NATURAL LANGUAGE PROCESSING
#> 2 2021                       CHAT-BOTS; NLP
#> 3 2022           INTERPERSONAL JUSTICE; NLP

# The answers of two reviewers: the first column with an answer decides.
reviewed <- transform(checked, merge_KB = merge, merge_LLM = "no", merge = NULL)
keyword_merge(papers, decisions = reviewed, merge_column = "merge_KB")
#> keywords: 4 keywords from 5 written forms, 2 papers changed
#> keyword_merge: 1 merged, 1 kept apart (the decisions data frame)
#>       id             title                                           keywords
#> 1 P00001 Chatbots in class               CHATBOT; NATURAL LANGUAGE PROCESSING
#> 2 P00002    Bots that talk             CHAT-BOTS; NATURAL LANGUAGE PROCESSING
#> 3 P00003  Fairness at work INTERPERSONAL JUSTICE; NATURAL LANGUAGE PROCESSING
#>   year                    keywords_original
#> 1 2020 CHATBOT; NATURAL LANGUAGE PROCESSING
#> 2 2021                       CHAT-BOTS; NLP
#> 3 2022           INTERPERSONAL JUSTICE; NLP
keyword_merge(papers, decisions = reviewed, merge_column = c("merge_LLM", "merge_KB"))
#> keywords: 5 keywords from 5 written forms, 0 papers changed
#> keyword_merge: 0 merged, 2 kept apart (the decisions data frame)
#>       id             title                             keywords year
#> 1 P00001 Chatbots in class CHATBOT; NATURAL LANGUAGE PROCESSING 2020
#> 2 P00002    Bots that talk                       CHAT-BOTS; NLP 2021
#> 3 P00003  Fairness at work           INTERPERSONAL JUSTICE; NLP 2022
#>                      keywords_original
#> 1 CHATBOT; NATURAL LANGUAGE PROCESSING
#> 2                       CHAT-BOTS; NLP
#> 3           INTERPERSONAL JUSTICE; NLP
```
