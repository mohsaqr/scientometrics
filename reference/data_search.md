# Search the titles, abstracts and keywords of a bibliography

`data_search()` keeps the papers that hold given words or phrases in
their title, abstract, author keywords or indexed keywords. It answers
"which papers of this collection are about dropout?" and makes a subset
to analyse on its own.

- `data_search(data, "dropout")` keeps the papers that hold the word.

- Several terms keep the papers that hold **any** of them:
  `data_search(data, c("dropout", "retention"))`.

- `all` keeps the papers that hold **every** one of its terms, and
  `exclude` leaves out the papers that hold any of its terms.

Terms are written with the shortcuts of a Scopus search:

|  |  |
|----|----|
| Written | Finds |
| `"dropout"` | the word, singular or plural: dropout, dropouts; analysis, analyses |
| `"learning analytics"` | the phrase; punctuation is overlooked, so `"self regulated"` finds "self-regulated" |
| `"predict*"` | any ending: predict, predicts, prediction, predictive |
| `"wom?n"` | one letter in that place: woman, women |
| `"{learning analytics}"` | the phrase exactly as written |
| `"dropout W/3 predict*"` | the two within three words of each other, in any order |
| `"predict* PRE/2 dropout"` | the first before the second, within two words |

Capitals and accents are overlooked (`"gasevic"` finds the name written
with its accents, and the reverse). A term is matched as whole words, so
`"art"` does not find "article"; `whole = FALSE` finds it anywhere.

## Usage

``` r
data_search(
  data,
  terms = NULL,
  all = NULL,
  exclude = NULL,
  query = NULL,
  fields = .ds_fields,
  whole = TRUE,
  span = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography, one row per paper, as
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  returns it.

- terms:

  Words or phrases: a paper is kept when it holds any of them. Default
  `NULL`: no such condition.

- all:

  Words or phrases that a paper must hold, every one of them (each in
  any of the fields). Default `NULL`.

- exclude:

  Words or phrases: a paper that holds any of them is left out. Default
  `NULL`.

- query:

  A search written as in Scopus, one string; see the section below.
  Given in place of `terms`, `all` and `exclude`. Default `NULL`.

- fields:

  The fields searched, among `"title"`, `"abstract"`, `"keywords"` (the
  authors' keywords), `"keywords_plus"` (the indexed keywords of the
  database), `"source"` (the journal or proceedings), `"authors"`,
  `"affiliation"` (the addresses and institutions) and `"country"`.
  Default: the first four, those the data has.

- whole:

  Whether a term is matched as a whole word. Default `TRUE`. Not used
  with `query`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

The rows of `data` that are kept, as a tidy bibliography (the columns of
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)),
in their order. A message counts the papers kept; for `terms` and `all`
it also counts, for each term (up to twenty), the papers kept that hold
it, and the papers left out by `exclude`.

Raises `scientometrics_bad_input` when `data` is not a bibliography, no
term is given, a term is not a non-empty string, `fields` names a field
that is not searched or that `data` does not have, `whole` is not `TRUE`
or `FALSE`, `query` is given with `terms`, `all` or `exclude` or cannot
be read, or no paper is kept.

## A query written as in Scopus

`query` takes the advanced search of Scopus, so a search string can be
pasted from Scopus and run on the data:

`data_search(data, query = 'TITLE-ABS-KEY("learning analytics" AND dropout*) AND NOT TITLE(mooc)')`

- **Operators** `AND`, `OR` and `AND NOT` (or `NOT`), read in the order
  of Scopus: `OR` first, then `AND`, then `AND NOT`. Brackets group. Two
  terms side by side are joined by `AND`.

- **Terms.** A word finds its singular and its plural. Words in double
  quotes are a phrase in which punctuation is overlooked
  (`"self regulated"` finds "self-regulated"). Braces take a phrase
  exactly as written: `{learning analytics}`. `*` stands for any run of
  letters and `?` for one letter.

- **Proximity.** `dropout W/3 predict*` asks for the two within three
  words of each other, in any order; `PRE/3` asks for the first before
  the second.

- **Field codes.** `TITLE-ABS-KEY()`, `TITLE-ABS()`, `TITLE()`, `ABS()`,
  `KEY()`, `AUTHKEY()`, `INDEXTERMS()`, `AUTH()`, `SRCTITLE()`,
  `AFFIL()`, `AFFILCOUNTRY()`, `DOCTYPE()`, `LANGUAGE()`, `REF()`,
  `DOI()` and `ALL()` (every text column). A term outside a field code
  is searched in `fields`. Another code is refused.

- **Limits.** Brackets nest up to 50 deep, `W/n` and `PRE/n` take a
  number up to 255 and join terms of the same field, and a search too
  large for the engine is refused rather than cut.

- **Years.** `PUBYEAR > 2015`, `PUBYEAR < 2020`, `PUBYEAR = 2021`, and
  `PUBYEAR AFT 2015`, `PUBYEAR BEF 2020`.

The data is searched as it is: a field the data does not have finds
nothing, and `DOCTYPE()` reads the document type as the data writes it
(`DOCTYPE(article)`), not the two-letter codes of Scopus.

## See also

[`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)
to keep papers by year;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
for the keywords of the papers kept.

## Examples

``` r
papers <- data.frame(
  TI = c("Predicting dropout in MOOCs", "Dashboards for teachers",
         "Retention and learning analytics", "Predictive models of grades"),
  AB = c("We predict who leaves a course.", "A dashboard study.",
         "Students who stay.", "Grades from clickstream data."),
  DE = c("DROPOUT; MOOC", "DASHBOARD", "RETENTION", "PREDICTION"),
  PY = c(2019, 2020, 2021, 2022)
)
data_search(papers, "dropout")
#> data_search: 1 of 4 papers kept (25.0%) in title, abstract, keywords; "dropout" 1
#>       id                       title                        abstract
#> 1 P00001 Predicting dropout in MOOCs We predict who leaves a course.
#>        keywords year
#> 1 DROPOUT; MOOC 2019
data_search(papers, c("dropout", "retention"))
#> data_search: 2 of 4 papers kept (50.0%) in title, abstract, keywords; "dropout" 1, "retention" 1
#>       id                            title                        abstract
#> 1 P00001      Predicting dropout in MOOCs We predict who leaves a course.
#> 2 P00003 Retention and learning analytics              Students who stay.
#>        keywords year
#> 1 DROPOUT; MOOC 2019
#> 2     RETENTION 2021
data_search(papers, "predict*", exclude = "MOOC*")
#> data_search: 1 of 4 papers kept (25.0%) in title, abstract, keywords; "predict*" 1; 1 left out by `exclude`
#>       id                       title                      abstract   keywords
#> 1 P00004 Predictive models of grades Grades from clickstream data. PREDICTION
#>   year
#> 1 2022
data_search(papers, all = c("predict*", "dropout"))
#> data_search: 1 of 4 papers kept (25.0%) in title, abstract, keywords; "predict*" 1, "dropout" 1
#>       id                       title                        abstract
#> 1 P00001 Predicting dropout in MOOCs We predict who leaves a course.
#>        keywords year
#> 1 DROPOUT; MOOC 2019
data_search(papers, "dashboard", fields = "title")
#> data_search: 1 of 4 papers kept (25.0%) in title; "dashboard" 1
#>       id                   title           abstract  keywords year
#> 1 P00002 Dashboards for teachers A dashboard study. DASHBOARD 2020
# In the names of the sources too
papers$SO <- c("Computers and Education", "Journal of Learning Analytics",
               "Internet and Higher Education", "Computers in Human Behavior")
data_search(papers, "computers", fields = c("title", "abstract", "keywords", "source"))
#> data_search: 2 of 4 papers kept (50.0%) in title, abstract, keywords, source; "computers" 2
#>       id                       title                        abstract
#> 1 P00001 Predicting dropout in MOOCs We predict who leaves a course.
#> 2 P00004 Predictive models of grades   Grades from clickstream data.
#>        keywords year                     journal
#> 1 DROPOUT; MOOC 2019     Computers and Education
#> 2    PREDICTION 2022 Computers in Human Behavior
# The same kind of search, written as in Scopus
data_search(papers, query = "TITLE-ABS-KEY(predict* AND (dropout OR grade)) AND NOT KEY(mooc)")
#> data_search: 1 of 4 papers kept (25.0%) by the query
#>       id                       title                      abstract   keywords
#> 1 P00004 Predictive models of grades Grades from clickstream data. PREDICTION
#>   year                     journal
#> 1 2022 Computers in Human Behavior
data_search(papers, query = "TITLE(dashboard) OR (retention AND PUBYEAR > 2020)")
#> data_search: 2 of 4 papers kept (50.0%) by the query
#>       id                            title           abstract  keywords year
#> 1 P00002          Dashboards for teachers A dashboard study. DASHBOARD 2020
#> 2 P00003 Retention and learning analytics Students who stay. RETENTION 2021
#>                         journal
#> 1 Journal of Learning Analytics
#> 2 Internet and Higher Education
```
