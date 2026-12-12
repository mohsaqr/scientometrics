# Run the safe cleaning steps of a bibliography in one call

`data_clean()` runs the cleaning steps that are safe to run without
looking, in order, each at its conservative default, and says what each
one did: repeated records removed, the country of each author read from
the addresses, and the names of authors, the keywords and the
institutions written one way where they differ only in how they are
typed. It is the first step after
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md);
the merges that need a judgement are left to the cleaning verbs run one
by one.

## Usage

``` r
data_clean(
  data,
  duplicates = TRUE,
  countries = TRUE,
  authors = TRUE,
  keywords = TRUE,
  institutions = TRUE,
  references = FALSE,
  output = c("data", "report"),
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
  or a bibliometrix data frame.

- duplicates, countries, authors, keywords, institutions, references:

  `TRUE` or `FALSE`: run the step. Default `TRUE` for all but
  `references`.

- output:

  `"data"` (default): the cleaned bibliography. `"report"`: the table of
  what each step did, without the data.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left; each step reports its own. Default `FALSE`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

With `output = "data"`, the cleaned bibliography: a base `data.frame` as
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
returns it, one row per paper that remains, with the columns the steps
added. With `output = "report"`, a base `data.frame` with one row per
step, in the order they run: `step`, `run` (`FALSE` for a step switched
off or left out), `papers_before`, `papers_after`, `changed` (records
removed, papers given a country or an institution, or papers with a
value rewritten; `NA` for a step that did not run), `unit` (what
`changed` counts), `seconds` (the time the step took) and `said` (what
the step said, or why it was left out). Raises
`scientometrics_bad_input` for a bad `data` or a switch that is not
`TRUE` or `FALSE`; an `output` outside the two is refused with
`scientometrics_bad_input`. An error in a step is the error of its verb.

## Details

Each step is a verb of the package, run as that verb runs by default,
and can be switched off:

- `duplicates`:
  [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md),
  in three passes. A record is removed when it has the id the source
  gave to another record of the same database (`source_id`: the EID of
  Scopus), which is that record exported twice; the same id in two
  databases is two records. Then when it has the DOI of another whose
  title is not different; then when it has the title, the year, the
  first author and the first 50 words of the abstract of another. Of
  each group the record with most fields filled is kept. A title and a
  year alone remove nothing: a paper published in parts, and every
  "Editorial", share them.

- `countries`:
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md).
  Adds `country`, one entry per author, and `corresponding_country`,
  read from the addresses. The countries a database states author by
  author are kept: a record of the OpenAlex API names the countries of
  each author and flags the corresponding author, and the addresses are
  read only for its papers without a country. `country_source` and
  `corresponding_country_inferred` say, paper by paper, where each comes
  from. To read every paper's addresses instead, run
  `country_extract(replace = TRUE)` yourself.

- `authors`:
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md).
  Names that differ only by capitals, spacing or accents are one name.

- `keywords`:
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md).
  Keywords that differ only by capitals or spacing are one keyword,
  written in capitals.

- `institutions`:
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md).
  Adds `institutions`, read from the addresses.

- `references`:
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md).
  Off by default: it is slow on a large corpus.

Nothing beyond that is merged. Spellings, word order, plurals, initials
and anything else that needs a judgement are not touched here: each of
those verbs proposes them in a decisions sheet when it is run by itself.
A step whose column the data does not have is left out, and said. The
columns a step rewrites keep what they held under a name ending in
`_original`, as the verbs do. The gender of authors is an inference and
not a cleaning: see
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).

The steps run in the order of the list above; each takes the papers the
step before it left. The verbs' own messages are kept in the report
(`said`), and one message at the end says what each step did, each count
with its share of the papers the step was given.

## See also

[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
and
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md),
the steps;
[`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
to see repeated records before removing them;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
to apply a review sheet.

## Examples

``` r
papers <- data_tidy(data.frame(
  authors = c("Maria Silva; John Smith", "MARIA SILVA", "Maria Silva; John Smith"),
  keywords = c("Learning analytics; MOOC", "learning  analytics", "Learning analytics; MOOC"),
  title = c("A study", "Another study", "A study"), year = c(2020, 2021, 2020),
  doi = c("10.1/a", "10.1/b", "10.1/a")
))
data_clean(papers)
#> data_clean: countries: left out: the data has no `addresses`
#> data_clean: institutions: left out: the data has no `addresses`
#> data_clean: 2 papers
#>   duplicates removed: 1 (33.3%)
#>   author names unified in 1 (50.0%)
#>   keywords unified in 2 (100.0%)
#>       id                 authors                 keywords         title year
#> 1 P00001 Maria Silva; John Smith LEARNING ANALYTICS; MOOC       A study 2020
#> 2 P00002             Maria Silva       LEARNING ANALYTICS Another study 2021
#>      doi        authors_original        keywords_original
#> 1 10.1/a Maria Silva; John Smith Learning analytics; MOOC
#> 2 10.1/b             MARIA SILVA      learning  analytics
data_clean(papers, output = "report")
#> data_clean: countries: left out: the data has no `addresses`
#> data_clean: institutions: left out: the data has no `addresses`
#> data_clean: 2 papers
#>   duplicates removed: 1 (33.3%)
#>   author names unified in 1 (50.0%)
#>   keywords unified in 2 (100.0%)
#>           step   run papers_before papers_after changed
#> 1   duplicates  TRUE             3            2       1
#> 2    countries FALSE             2            2      NA
#> 3      authors  TRUE             2            2       1
#> 4     keywords  TRUE             2            2       2
#> 5 institutions FALSE             2            2      NA
#> 6   references FALSE             2            2      NA
#>                                unit seconds
#> 1                   records removed   0.048
#> 2            papers given a country      NA
#> 3      papers with a name rewritten   0.001
#> 4   papers with a keyword rewritten   0.014
#> 5       papers given an institution      NA
#> 6 papers with a reference rewritten      NA
#>                                                                                                                                    said
#> 1                                                             data_deduplicate: 1 of 3 records removed (33.3%; doi: 1); 2 papers remain
#> 2                                                                                                 left out: the data has no `addresses`
#> 3 author_clean: 3 written forms are 2 names; 1 papers changed; forms treated as one when they differ only by capitals, spacing, accents
#> 4                                                                           keywords: 2 keywords from 3 written forms, 2 papers changed
#> 5                                                                                                 left out: the data has no `addresses`
#> 6                                                                                                                          switched off
```
