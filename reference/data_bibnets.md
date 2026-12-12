# Turn a bibliography read by bibnets into the tidy bibliography of this package

`data_bibnets()` gives the result of a bibnets reader the tidy shape of
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
under the names every verb of this package reads, so that an export of
Web of Science, OpenAlex, Dimensions, Lens, or a RIS or BibTeX file is
described as a Scopus export is. The readers of bibnets
([`bibnets::read_biblio()`](https://rdrr.io/pkg/bibnets/man/read_biblio.html),
`read_wos()`, `read_openalex_csv()`, `read_dimensions()`, `read_lens()`,
`read_ris()`, `read_bibtex()`, `read_crossref()`, `read_openalex()`)
return one row per record with list-columns; this makes each a column of
text.

## Usage

``` r
data_bibnets(data, database = NULL, span = NULL, drop = NULL, verbose = FALSE)
```

## Arguments

- data:

  The result of a bibnets reader: a data frame with one row per record,
  with or without list-columns.

- database:

  The name of the database the records come from, such as
  `"Web of Science"`, one string written into the column `database`.
  Default `NULL`: no such column is added (one already there is kept).

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

A base data frame, one row per record in the order given, as
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
returns it: `id` first, then `title`, `year`, `journal`, `doi`,
`cited_by_count`, `abstract`, `type`, `authors`, `authors_raw`,
`references`, `keywords` and, where the reader gives them,
`keywords_plus`, `institutions`, `addresses`, `country`, `language`,
`database`, then `source_id` and any other column under its own name. No
column is a list.

Raises `scientometrics_bad_input` when `data` is not a data frame with
at least one row, or `database` is not one non-empty string.

## Details

What is done, column by column (each step is said in a message):

- The list-columns become text, the values of a record separated by
  `"; "`. An empty cell, or an empty text, is `NA`.

- `id`, the key the database gave the record, is kept as `source_id`;
  the `id` of the bibliography (`P00001`, ...) is made here, in the
  order of the records.

- `authors`: each person under the full name, given names first, without
  special characters, as the readers of this package write them
  (`"SMITH, J"` becomes `"J SMITH"`). Most bibnets readers (Web of
  Science, Scopus, Dimensions, Lens, RIS, BibTeX) write names in
  capitals and without the dots of the initials; the case of the export
  is lost there, not here. OpenAlex names are as OpenAlex writes them.
  The names as bibnets gave them are kept in `authors_raw`.

- `index_keywords` (Scopus) becomes `keywords_plus`, the field of
  indexed keywords this package counts beside the authors' keywords.

- `affiliations` as a list of institutions (Dimensions, OpenAlex)
  becomes `institutions`; as the text of the addresses (Scopus) it
  becomes `addresses`.

- `countries` (Dimensions, OpenAlex) becomes `country`. It holds the
  countries as the database lists them, one entry per affiliation, not
  one per author; OpenAlex writes two-letter codes (`"GB"`), which
  bibnets keeps (where
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  names the country). No corresponding author's country is stated by
  these exports, so the counts that rest on it
  ([`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md),
  [`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md))
  need `corresponding_country`, which is not made up here.

- `database`, when given, names the database of every record.

A column is renamed only when the new name is not already taken. The
fields bibnets keeps are its standard fields: the identifier, title,
year, journal, DOI, citation count, abstract, type, authors, references
and keywords, and a few extras. What else the export held is not in its
result. Web of Science records without a citation count are given 0 by
bibnets, and RIS and BibTeX exports state no count. References are as
each database writes them.

## See also

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
to read an export directly,
[`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)
to join several exports,
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md).

## Examples

``` r
# Two records as a bibnets reader returns them, authors and keywords as lists.
records <- list2DF(list(
  id = c("WOS:1", "WOS:2"), title = c("A study", "Another"),
  year = c(2021L, 2022L), journal = c("J ONE", "J TWO"),
  authors = list(c("SMITH, J", "JONES, A"), "LEE, K"),
  keywords = list(c("networks", "education"), character(0))
))
data_bibnets(records, database = "Web of Science")
#> data_bibnets: 2 records, 8 fields; `id` is `source_id`; `authors` under the full name, given names first, without special characters (as bibnets gave them in `authors_raw`)
#>       id   title year journal          authors        authors_raw
#> 1 P00001 A study 2021   J ONE J SMITH; A JONES SMITH, J; JONES, A
#> 2 P00002 Another 2022   J TWO            K LEE             LEE, K
#>              keywords       database source_id
#> 1 networks; education Web of Science     WOS:1
#> 2                <NA> Web of Science     WOS:2
if (requireNamespace("bibnets", quietly = TRUE)) {
  wos_file <- system.file("extdata", "wos_sample.txt", package = "bibnets")
  if (nzchar(wos_file)) {
    exported <- bibnets::read_biblio(wos_file)
    papers <- data_bibnets(exported)
    first_three <- head(papers, n = 3)
    print(first_three)
  }
}
#> data_bibnets: 2 records, 13 fields; `id` is `source_id`; `authors` under the full name, given names first, without special characters (as bibnets gave them in `authors_raw`)
#>       id                                       title year
#> 1 P00001 Bibliometric networks in education research 2022
#> 2 P00002  Co-citation analysis of learning analytics 2021
#>                     journal                  doi cited_by_count
#> 1 Journal of Scientometrics 10.1000/jos.2022.001             12
#> 2        Learning Analytics  10.1000/la.2021.077              8
#>                                                     abstract    type
#> 1 An overview of bibliometric networks applied to education. Article
#> 2     Co-citation patterns in learning analytics literature. Article
#>            authors        authors_raw
#> 1 J SMITH; A JONES SMITH, J; JONES, A
#> 2   M DAVIS; K LEE   DAVIS, M; LEE, K
#>                                                            references
#> 1 BROWN T, 2018, J EDUC RES, V10, P55; LEE K, 2020, SCI LETT, V5, P12
#> 2                                       SMITH J, 2022, J SCI, V12, P1
#>                             keywords               keywords_plus
#> 1 bibliometrics; networks; education SCIENTOMETRICS; CO-CITATION
#> 2    learning analytics; co-citation                   ANALYTICS
#>             source_id
#> 1 WOS:000000000000001
#> 2 WOS:000000000000002
```
