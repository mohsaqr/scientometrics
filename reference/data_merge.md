# Stack the exports of several databases or searches into one bibliography

`data_merge()` stacks the bibliographies of several databases, or of
several searches, into one, and keeps where each record came from. It is
the first step of a study that searches more than one database. Nothing
is removed: the records that repeat across the exports are removed next
by
[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md),
by rules it names.

## Usage

``` r
data_merge(...)
```

## Arguments

- ...:

  Bibliographies, two or more: tidy
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)),
  bibliometrix data frames, or results of a bibnets reader, preferably
  named.

## Value

A base data frame, one row per record of every bibliography, in the
order given, so that it has as many rows as the bibliographies together:
`id` (new, `P00001`, ...), the fields of all the bibliographies, then
`origin` (the name of the bibliography the record first came from) and
`origin_id` (its `id` there). When a bibliography already stated an
`origin` or an `origin_id`, `origin_merge` (the name of the bibliography
of this call the record came in with) comes before the two.

Raises `scientometrics_bad_input` when fewer than two bibliographies are
given, one is not a data frame with rows, one cannot be named (no name
and no single `database`), two have the same name, or one is named as a
source that the records of another already come from.

## Details

Each bibliography is named by its argument name
(`data_merge(scopus = a, wos = b)`), written into the column `origin`;
an unnamed one is named by its `database` (or `DB`) column when that
holds one name. The record's `id` in its own bibliography is kept as
`origin_id`, and every record is given a new `id` in the order of the
arguments. A field that one export lacks is empty (`NA`) for its
records; a message names those fields.

A bibliography that was merged before, or that otherwise states where
its records came from, keeps what it states: a record with an `origin`
keeps it, and one with an `origin_id` keeps it, so that a corpus put
together in several steps still names the first source of every record
and its `id` there. Only a record without one is given the name of its
bibliography, or its `id`. The name such a bibliography has in this call
is then written into `origin_merge`, for every record of the call; a
message says so. A new bibliography cannot take the name of a source
that another one already holds.

A bibliography read by bibnets (list-columns) is first made tidy with
[`data_bibnets()`](https://pak.dynasite.org/scientometrics/reference/data_bibnets.md);
a bibliometrix data frame with
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md).

Each database writes authors and references in its own way. bibliometrix
(`mergeDbSources()`; Aria & Cuccurullo, 2017) empties the cited
references of a merged collection for that reason; here they are kept as
written, and the message says that a reference, or an author, can then
be written two ways across the sources.
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
and
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
can bring them together.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

## See also

[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md),
the next step;
[`data_bibnets()`](https://pak.dynasite.org/scientometrics/reference/data_bibnets.md),
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md).

## Examples

``` r
scopus <- data_tidy(data.frame(title = c("A study", "Another"), year = c(2020, 2021),
                             doi = c("10.1/a", NA), authors = c("Ann Lee", "Bo Kim")))
wos <- data_tidy(data.frame(title = c("A STUDY", "Third"), year = c(2020, 2022),
                          doi = c("10.1/A", "10.1/c"), authors = c("A LEE", "C PARK")))
stacked <- data_merge(scopus = scopus, wos = wos)
#> data_merge: 4 records (scopus: 2, wos: 2); nothing removed: data_deduplicate() removes the records that repeat
#> data_merge: authors and references are as each database writes them; the same author or reference can be written two ways across the sources (author_clean(), reference_clean())
stacked
#>       id   title year    doi authors origin origin_id
#> 1 P00001 A study 2020 10.1/a Ann Lee scopus    P00001
#> 2 P00002 Another 2021   <NA>  Bo Kim scopus    P00002
#> 3 P00003 A STUDY 2020 10.1/A   A LEE    wos    P00001
#> 4 P00004   Third 2022 10.1/c  C PARK    wos    P00002
# The record of both databases is removed next, by a named rule.
data_deduplicate(stacked)
#> data_deduplicate: 1 of 4 records removed (25.0%; doi: 1, title_year: 0); 3 papers remain
#> 3 records kept of 4, 1 removed
#>        rule                                                description removed
#>         doi                             same DOI, titles not different       1
#>  title_year same title and year; in one source, journals not different       0
#>  review
#>       0
#>       0
#> 
#> papers:
#>      id   title year    doi authors origin origin_id
#>  P00001 A study 2020 10.1/a Ann Lee scopus    P00001
#>  P00002 Another 2021   <NA>  Bo Kim scopus    P00002
#>  P00004   Third 2022 10.1/c  C PARK    wos    P00002
#> 
#> removed:
#>      id rule duplicate_of   kept   title year    doi authors origin origin_id
#>  P00003  doi       P00001 P00001 A STUDY 2020 10.1/A   A LEE    wos    P00001
#> 
#> review:
#>  [1] id           other_id     reason       similarity   title       
#>  [6] other_title  year         other_year   doi          other_doi   
#> [11] origin       other_origin
#> <0 rows> (or 0-length row.names)
```
