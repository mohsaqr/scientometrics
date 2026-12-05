# Remove the records that repeat, by named rules

`data_deduplicate()` removes the records that are one paper twice, as a
stack of several exports holds them
([`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)),
by rules named in `rules`. It answers which records are the same paper,
and which record of each is kept. Every removed record is returned with
the rule that removed it and the record kept in its place; looser
matches are returned for review, not applied.

## Usage

``` r
data_deduplicate(
  data,
  rules = c("doi", "title_year"),
  keep = c("filled", "first"),
  prefer = NULL,
  tolerance = NULL,
  within_year = TRUE,
  confirmed = NULL,
  output = c("result", "data"),
  progress = NULL,
  span = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography
  ([`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md))
  or a bibliometrix data frame.

- rules:

  The rules a record is removed by: `"doi"` and `"title_year"` (default,
  both), `"id"` (the same id of the source), `"abstract"` (the same
  title, year, first author and start of the abstract), and
  `"doi_any_title"`, which removes the pairs with the same DOI and
  different titles that `"doi"` puts in `review`. Each once.

- keep:

  The record kept of each group: `"filled"` (default, most fields
  filled) or `"first"` (first in the data).

- prefer:

  The sources, by their names in `origin`, in order of preference, such
  as `c("wos", "scopus")`; applied before `keep`. Default `NULL`: no
  preference.

- tolerance:

  A similarity of titles above 0 and at most 1, such as 0.95, at which
  pairs of similar titles are put in `review`. Default `NULL`: none
  looked for.

- within_year:

  With `tolerance`, compare only titles of the same year? Default
  `TRUE`. `FALSE` compares every pair of titles, which is slow on a
  large corpus.

- confirmed:

  Pairs to remove besides the rules, as a data frame with `id` (the
  record removed) and `other_id` (the record it repeats), such as the
  rows of `review` a person has checked. Default `NULL`.

- output:

  `"result"` (default): the result described below. `"data"`: the
  bibliography without the duplicates, ready for the next step, as
  [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
  returns it.

- progress:

  Say each step as it starts, with the seconds so far? Default `NULL`:
  for 50,000 records or more, where the steps take time. `TRUE` or
  `FALSE` to say them always or never.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

With `output = "data"`, a data frame, one row per record kept, as it
came in. Otherwise a `scientometrics_result`;
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
gives its tables by name, each a data frame:

- `get_results(x, "rules")` (also `as.data.frame(x)`): one row per rule
  used: `rule`, `description`, `removed` (records it removed) and
  `review` (pairs it put in review).

- `get_results(x, "papers")`: the bibliography without the removed
  records, as it came in otherwise. This is the data to analyse next.

- `get_results(x, "removed")`: one row per removed record: `id`, `rule`,
  `duplicate_of` (the record it was paired with by that rule) and `kept`
  (the record of its group that is kept), then all its fields.

- `get_results(x, "review")`: one row per pair not applied: `id`,
  `other_id`, `reason`, `similarity` (for similar titles), `title`,
  `other_title`, `year`, `other_year`, `doi`, `other_doi` and, with
  sources, `origin` and `other_origin`.

`plot(x)` draws the records removed by rule and source. Raises
`scientometrics_bad_input` for a bad `data`, `rules`, `output`, `prefer`
(or `prefer` without `origin`), `tolerance`, `within_year` or
`confirmed` (an `id` not in the data), for the rule `"id"` without
`source_id`, for the rule `"abstract"` without `title`, `year`,
`authors` and `abstract`, and when the data has neither `doi` nor
`title` for the other rules. A `keep` that is not one of the two is
refused by [`match.arg()`](https://rdrr.io/r/base/match.arg.html).

## Details

- `"id"`: the same id of the source (`source_id`: the EID of Scopus, the
  accession number of another database) in the same database. It is the
  record itself exported twice, as happens when yearly exports overlap,
  and it is the safest rule: on 198,991 Scopus records it removed
  10,162, and in all 9,029 of those pairs that have two abstracts the
  abstracts are the same. A database numbers its own records only, so
  the id is read with the `database` of the record (in capitals): the
  same id in two databases is two records, and nothing is removed
  between them. A record that names no database is read with the
  bibliography it came with (`origin`), and data with neither is taken
  as one source. The same id under two such sources, or with a database
  on one side only, is not removed but put in `review`. A record without
  an id, or with a blank one, is never taken for another.

- `"abstract"`: the same title, year and first author, and an abstract
  that starts with the same 50 words, each read in capitals with its
  letters and digits only. It finds one paper under two ids or two DOIs.
  A record without one of the four, or with an abstract of fewer than 15
  words, is never removed by it. On 122,842 articles from 2000 on it
  joined 6,453 pairs, none of which could be shown to be two papers; a
  title, year and first author alone are not enough, because a paper
  published in parts carries one title.

The other pairs are those
[`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
lists, which this function builds on:

- `"doi"`: the same DOI, read in capitals and without a resolver in
  front (`https://doi.org/`, `doi:`), so that the DOIs of all databases
  compare. The chapters of a book can carry the book's DOI: a pair with
  the same DOI and different titles is not removed but put in `review`.
  A record without a title takes the one title of its DOI; under a DOI
  with several different titles it can be any of them, and is put in
  `review` with each instead of joining them. Across databases such a
  pair is often one paper whose title one database shortens or
  translates; `"doi_any_title"` removes these pairs too, under its own
  name. On a Scopus and an OpenAlex export of one field (25,649 records)
  `"doi"` removed 5,602 records and put 642 such pairs in `review`.

- `"title_year"`: the same title, in capitals and with its letters and
  digits only, and the same year; a record without a year, or whose
  title has no letter or digit, is not matched. A pair that also shares
  a DOI is found by this rule too, when it is the only one asked for.
  Two records of one source (one `origin`, or data without `origin`)
  with the same title and year in two different journals are not removed
  but put in `review`: they are most often reviews of one book in two
  journals. Across sources the journal is not compared, since databases
  write it differently (`"BMJ"` and `"BRITISH MEDICAL JOURNAL"`).

Records joined by pairs, directly or through another record, are one
group, and one record of each group is kept: the record of the source
first in `prefer`, when it is given; then, with `keep = "filled"`, the
record with most fields filled, which loses least; with
`keep = "first"`, the record that comes first in the data (the order of
the arguments of
[`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)).
A tie is broken by the order of the data. The fields of the removed
records are not copied into the kept one. Kept and removed records
together are the records given, each once.

`tolerance` looks for similar titles, as bibliometrix's
`duplicatedMatching()` does (Aria & Cuccurullo, 2017): the similarity of
two titles is 1 minus their edit distance (Levenshtein, 1966) over the
length of the longer one. It is off by default because a similar title
is not the same paper (a paper and its erratum, two parts of a series).
The pairs found are put in `review` and removed only when given back in
`confirmed`.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Levenshtein, V. I. (1966). Binary codes capable of correcting deletions,
insertions, and reversals. *Soviet Physics Doklady*, 10(8), 707-710.

## See also

[`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
for the pairs,
[`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)
for the step before,
[`data_completeness()`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md).

## Examples

``` r
scopus <- data_tidy(data.frame(title = c("A study", "Another"), year = c(2020, 2021),
                             doi = c("10.1/a", NA), journal = c("J", NA)))
wos <- data_tidy(data.frame(title = c("A STUDY", "Another!", "Third"), year = c(2020, 2021, 2022),
                          doi = c("https://doi.org/10.1/A", NA, "10.1/c")))
both <- data_merge(scopus = scopus, wos = wos)
#> data_merge: 5 records (scopus: 2, wos: 3); nothing removed: data_deduplicate() removes the records that repeat
#> data_merge: fields empty for the records of a source that lacks them: wos has no journal
#> data_merge: authors and references are as each database writes them; the same author or reference can be written two ways across the sources (author_clean(), reference_clean())
papers <- data_deduplicate(both, output = "data")
#> data_deduplicate: 2 of 5 records removed (40.0%; doi: 1, title_year: 1); 3 papers remain
papers
#>       id   title year    doi journal origin origin_id
#> 1 P00001 A study 2020 10.1/a       J scopus    P00001
#> 2 P00002 Another 2021   <NA>    <NA> scopus    P00002
#> 3 P00005   Third 2022 10.1/c    <NA>    wos    P00003
deduplicated <- data_deduplicate(both)
#> data_deduplicate: 2 of 5 records removed (40.0%; doi: 1, title_year: 1); 3 papers remain
deduplicated
#> 3 records kept of 5, 2 removed
#>        rule                                                description removed
#>         doi                             same DOI, titles not different       1
#>  title_year same title and year; in one source, journals not different       1
#>  review
#>       0
#>       0
#> 
#> papers:
#>      id   title year    doi journal origin origin_id
#>  P00001 A study 2020 10.1/a       J scopus    P00001
#>  P00002 Another 2021   <NA>    <NA> scopus    P00002
#>  P00005   Third 2022 10.1/c    <NA>    wos    P00003
#> 
#> removed:
#>      id       rule duplicate_of   kept    title year                    doi
#>  P00003        doi       P00001 P00001  A STUDY 2020 https://doi.org/10.1/A
#>  P00004 title_year       P00002 P00002 Another! 2021                   <NA>
#>  journal origin origin_id
#>       NA    wos    P00001
#>       NA    wos    P00002
#> 
#> review:
#>  [1] id           other_id     reason       similarity   title       
#>  [6] other_title  year         other_year   doi          other_doi   
#> [11] origin       other_origin
#> <0 rows> (or 0-length row.names)
get_results(deduplicated, "removed")
#>      id       rule duplicate_of   kept    title year                    doi
#>  P00003        doi       P00001 P00001  A STUDY 2020 https://doi.org/10.1/A
#>  P00004 title_year       P00002 P00002 Another! 2021                   <NA>
#>  journal origin origin_id
#>       NA    wos    P00001
#>       NA    wos    P00002
data_deduplicate(both, prefer = "wos")
#> data_deduplicate: 2 of 5 records removed (40.0%; doi: 1, title_year: 1); 3 papers remain
#> 3 records kept of 5, 2 removed
#>        rule                                                description removed
#>         doi                             same DOI, titles not different       1
#>  title_year same title and year; in one source, journals not different       1
#>  review
#>       0
#>       0
#> 
#> papers:
#>      id    title year                    doi journal origin origin_id
#>  P00003  A STUDY 2020 https://doi.org/10.1/A      NA    wos    P00001
#>  P00004 Another! 2021                   <NA>      NA    wos    P00002
#>  P00005    Third 2022                 10.1/c      NA    wos    P00003
#> 
#> removed:
#>      id       rule duplicate_of   kept   title year    doi journal origin
#>  P00001        doi       P00003 P00003 A study 2020 10.1/a       J scopus
#>  P00002 title_year       P00004 P00004 Another 2021   <NA>    <NA> scopus
#>  origin_id
#>     P00001
#>     P00002
#> 
#> review:
#>  [1] id           other_id     reason       similarity   title       
#>  [6] other_title  year         other_year   doi          other_doi   
#> [11] origin       other_origin
#> <0 rows> (or 0-length row.names)
# Similar titles are put in review, not removed.
by_doi <- data_deduplicate(both, rules = "doi", tolerance = 0.8)
#> data_deduplicate: 1 of 5 records removed (20.0%; doi: 1, similar_title: 0); 4 papers remain; 1 possible pairs to check in `$review`
get_results(by_doi, "review")
#>      id other_id         reason similarity   title other_title year other_year
#>  P00002   P00004 similar titles          1 Another    Another! 2021       2021
#>  doi other_doi origin other_origin
#>   NA        NA scopus          wos
```
