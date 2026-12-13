# Write the references of OpenAlex data as references

OpenAlex gives the references of a paper as the identifiers of the cited
works (`"W2130736456"`), which the analyses of references cannot read:
they need a first author, a year and a source. `reference_resolve()`
looks the cited works up on OpenAlex and writes each identifier as a
reference in the form the other readers write,
`"Sweller J, 1988, Cognitive Science, V12, P257, DOI 10.1207/s15516709cog1202_4"`.
After it,
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md),
[`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md)
and the networks of cited works run on the data.

The works are asked for a hundred at a time; some 80,000 cited works
take a few minutes. What OpenAlex sends is checked against what was
asked: an answer in several pages is read to its last page, and the
identifiers that did not come back are asked for again in smaller
batches, down to one at a time, which takes about two more requests for
each such identifier.

Three things can happen to an identifier, and the message counts each:

- the work is **found** and written as a reference;

- the work is **found without a usable description**: OpenAlex holds it
  with no author, no year and no source, so there is nothing to write,
  and the identifier stays as it is;

- the work is **not found**, after being asked for alone: OpenAlex no
  longer holds it under that identifier, and the identifier stays as it
  is.

The identifiers as exported are kept in `references_raw`. A DOI is
written as OpenAlex gives it, except that a `;` or a `,` inside it,
which would part the reference, is written as its code (`%3B`, `%2C`).

## Usage

``` r
reference_resolve(data, key = NULL, verbose = FALSE, span = NULL, drop = NULL)
```

## Arguments

- data:

  A bibliography read from OpenAlex by
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
  with the identifiers of the cited works in `references`. Or the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  of such a bibliography: the table is returned with each identifier
  written as a reference and the keys made again; it has no
  `references_raw`.

- key:

  An OpenAlex API key. Default `NULL`: the key stored by
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  when there is one, and none otherwise; OpenAlex answers these requests
  without a key, more slowly.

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

`data` as a tidy bibliography, with `references` rewritten and the
identifiers as exported in `references_raw`. A message counts the cited
works found, those found without a usable description and those not
found, and the requests made. The result has two attributes, each a data
frame with one row per identifier in the column `id`: `not_found`, the
identifiers OpenAlex did not return, and `not_described`, those it
returned with no author, year or source. Raises
`scientometrics_bad_input` when `data` has no column `references` or it
holds no OpenAlex identifier; an error of httr2 when OpenAlex cannot be
reached or refuses a request, in which case nothing is returned: there
is never a result made of a part of the answers.

## See also

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
for reading OpenAlex data;
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
and
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
for the references of other databases.

## Examples

``` r
# 40 works from OpenAlex, whose data is in the public domain (CC0)
if (requireNamespace("jsonlite", quietly = TRUE)) {
  works <- data_read(system.file("extdata", "openalex_works.jsonl", package = "scientometrics"))
}
#> data_read: openalex_works.jsonl (OpenAlex): 40 records (2007-2024), 23 fields, 37 (92.5%) with references; `references` are the OpenAlex IDs of the cited works; `doi` without https://doi.org/; `author_institutions` has one entry per author, "A | B" for an author at two institutions; `country` has one entry per author, the names of the two-letter codes OpenAlex writes (as exported in `country_codes`); `corresponding_country`: of the author flagged as corresponding in 22 papers, of the first author with a country in 17 (`corresponding_country_inferred` says which)
# \donttest{
# Asks the OpenAlex API about the works the papers cite: run it yourself, online.
if (interactive()) {
works <- reference_resolve(works)
cited <- references(works)
}
# }
```
