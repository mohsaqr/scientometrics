# Give each author one written name

`author_clean()` rewrites the author names of every paper so that one
person is written one way, and keeps the names as they were beside them.
It answers the question a count of authors depends on: which written
forms are one person? By default a name is one whatever its capitals,
its spacing and its special characters, and it is written without them
(`Gasevic`, not `Gašević`). Every other way two names can differ is a
kind that is merged only when named in `include`. With `decisions`, the
pairs that may be one person and were not merged are written to a sheet
for a person to answer;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
applies the answers. Nothing is merged that was not asked for.

## Usage

``` r
author_clean(
  data,
  include = "accents",
  decisions = NULL,
  find = "all",
  threshold = NULL,
  min_papers = 1,
  ids = NULL,
  column = "authors",
  sep = ";",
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
  `"punctuation"`, `"hyphens"`, `"accents"`, `"initials"`, `"ids"`, or
  `"conservative"` (capitals and spacing only, no letter changed) or
  `"all"` (every kind, `"ids"` included, so the data must hold author
  identifiers). Default: `"accents"`, and `"ids"` when the data has
  identifiers.

- decisions:

  `NULL` (the default) writes no sheet. The path of a new `.xlsx` or
  `.csv` file writes the pairs left to decide there; the data is cleaned
  and returned all the same. An `.xlsx` sheet needs writexl.

- find:

  The finders that look for pairs for the sheet: one or more of
  `"spelling"`, `"word_order"`, `"fingerprint"` and `"edit"`, `"all"`
  (the default) or `"none"` (the kinds not included are then the only
  pairs). Read only with `decisions`.

- threshold:

  How alike two values must be for `"spelling"` and `"edit"`: one number
  above 0 and at most 1, which sets both. Default `NULL`: 0.7 for
  `"spelling"`, 0.9 for `"edit"`.

- min_papers:

  Only names in at least this many papers go to the sheet. Default 1.

- ids:

  With `include = "ids"`, for data that has no `author_ids` column: the
  Scopus CSV exports that hold `EID` and `Author(s) ID`, as paths or as
  a data frame. Default `NULL`.

- column:

  The column of author names. Default `"authors"`; a bibliometrix tag
  such as `"AU"` is read too.

- sep:

  The separator of the names of a paper. Default `";"`.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

A `data.frame`, the bibliography in tidy columns, one row per paper and
in the same order: `column` holds the cleaned names, joined by
`"<sep> "`, and `<column>_original` the names as they were (kept from an
earlier run when the data has it). A paper where nothing changes keeps
its cell exactly as written. Messages count the written forms before and
after, the papers changed, and name what was treated as one.

The sheet written to `decisions` has one row per pair: `from` (the name
in fewer papers, or the name in initials), `to`, `kind` (the kinds and
finders that found the pair, `combined` for several kinds at once such
as a hyphen and an accent), `similarity` (the edit similarity, rounded
to three decimals), `papers` and `papers_to` (the papers under each
name), `shared_coauthors` (the co-authors the two names have in common)
and `merge`, empty, for `yes` or `no`.

Raises `scientometrics_bad_input` when `data` is not a data frame with
papers, when `column` is not in it, for an `include`, `find`,
`threshold`, `min_papers`, `column` or `sep` outside the values above,
for a `decisions` path that does not end in `.xlsx` or `.csv` or that
exists, for `ids` without `include = "ids"`, and for `include = "ids"`
(or `"all"`) on data without author identifiers.

## Details

A name is read as written: `Family, Given`, the short form of Scopus
(`Saqr M.`, whose last word is initials) or the full name
(`Mohammed Saqr`). The kinds of `include` are:

- `"punctuation"`: `Baker, Ryan S.` and `Baker, Ryan S`;

- `"hyphens"`: `Delgado-Kloos` and `Delgado Kloos`;

- `"accents"`: `Gašević` and `Gasevic`;

- `"initials"`: `Saqr, M.` and `Saqr, Mohammed`. A name in initials
  joins a spelled-out name only when one spelled-out name alone fits it
  (`Gasevic, D.` stays as written when the data holds both Dragan and
  Danijela); the names left as written are counted in a message;

- `"ids"`: the names written under one author identifier take the name
  most of its papers use. The identifiers are Scopus author IDs (the
  column `author_ids` of a Scopus CSV export read by
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
  or `ids`) or, in a Web of Science export, ORCIDs. Web of Science
  writes an ORCID beside the name of the ORCID record, not in the order
  of the byline, so an ORCID is used only where its family name is in
  the name of exactly one author of the paper; the others are counted in
  the message. The author IDs of OpenAlex are not used: OpenAlex already
  writes one name for each.

Identifiers are used whenever the data has them and `include` is left at
its default, since they join the spellings of one author without reading
the names. Measured on real exports with ORCIDs as the referee, about 1
Scopus author ID in 120 holds two people, which agrees with the
precision of 98.1% that Scopus reports (Baas et al., 2020). Give
`include` without `"ids"` to leave the identifiers unused.

Of the forms that are one name, the one kept is a spelled-out name
before initials, then the form in most papers, then the form with fewer
capital letters, then the first in the alphabet; with `"accents"` it is
written without special characters.

The finders of `find` only look for pairs for the sheet; they merge
nothing. `"spelling"` takes pairs whose three-letter chunks have a
Jaccard similarity of at least 0.7, proposed by MinHash (Broder, 1997)
so that all pairs are never compared. `"word_order"` takes the same
words in another order, which finds a compound family name written two
ways (`Buckingham Shum, Simon` and `Shum, Simon Buckingham`).
`"fingerprint"` takes the same set of letter pairs, which finds a stray
space or hyphen. `"edit"` takes an edit similarity of at least 0.9,
\$\$s = 1 - \frac{d(a, b)}{\max(\|a\|, \|b\|)},\$\$ where \\(d\\) is the
Levenshtein distance and \\(\|a\|\\) the number of characters, on the
names in capitals without accents and signs; a name is compared only
with the names that start with the same two letters, so a slip in the
first two letters is not found.

The sheet has one row per pair. Co-authors in common are the evidence
that two names are one person, and the pairs with most of them come
first; they are not proof. Short names are the weak point of every
measure here (`Chen, Li` and `Chen, Xi` are 0.86 alike).

## References

Baas, J., Schotten, M., Plume, A., Côté, G., & Karimi, R. (2020). Scopus
as a curated, high-quality bibliometric data source for academic
research in quantitative science studies. *Quantitative Science Studies,
1*(1), 377-386.
[doi:10.1162/qss_a_00019](https://doi.org/10.1162/qss_a_00019)

Broder, A. Z. (1997). On the resemblance and containment of documents.
In *Proceedings. Compression and Complexity of SEQUENCES 1997* (pp.
21-29). IEEE.
[doi:10.1109/SEQUEN.1997.666900](https://doi.org/10.1109/SEQUEN.1997.666900)

## See also

[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
to apply the answers of the sheet;
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
and
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
the other cleaners.

## Examples

``` r
papers <- data_tidy(data.frame(
  authors = c("Gašević, Dragan; Saqr, Mohammed", "Gasevic, Dragan; SAQR, Mohammed",
              "Gašević, Dragan; Saqr, M."),
  year = c(2021, 2022, 2023)
))
# Five written forms, three names: Gašević and Gasevic are one, and so
# are Saqr and SAQR.
author_clean(papers)
#> author_clean: 5 written forms are 3 names; 3 papers changed; forms treated as one when they differ only by capitals, spacing, accents
#>       id                         authors year                authors_original
#> 1 P00001 Gasevic, Dragan; Saqr, Mohammed 2021 Gašević, Dragan; Saqr, Mohammed
#> 2 P00002 Gasevic, Dragan; Saqr, Mohammed 2022 Gasevic, Dragan; SAQR, Mohammed
#> 3 P00003       Gasevic, Dragan; Saqr, M. 2023       Gašević, Dragan; Saqr, M.
author_clean(papers, include = "conservative")
#> author_clean: 5 written forms are 4 names; 1 papers changed; forms treated as one when they differ only by capitals, spacing
#>       id                         authors year                authors_original
#> 1 P00001 Gašević, Dragan; Saqr, Mohammed 2021 Gašević, Dragan; Saqr, Mohammed
#> 2 P00002 Gasevic, Dragan; Saqr, Mohammed 2022 Gasevic, Dragan; SAQR, Mohammed
#> 3 P00003       Gašević, Dragan; Saqr, M. 2023       Gašević, Dragan; Saqr, M.
author_clean(papers, include = c("accents", "initials"))
#> author_clean: 5 written forms are 2 names; 3 papers changed; forms treated as one when they differ only by capitals, spacing, accents, initials
#>       id                         authors year                authors_original
#> 1 P00001 Gasevic, Dragan; Saqr, Mohammed 2021 Gašević, Dragan; Saqr, Mohammed
#> 2 P00002 Gasevic, Dragan; Saqr, Mohammed 2022 Gasevic, Dragan; SAQR, Mohammed
#> 3 P00003 Gasevic, Dragan; Saqr, Mohammed 2023       Gašević, Dragan; Saqr, M.

# The pairs left to decide go to a sheet. Answer yes or no in `merge`,
# then apply the answers; a row left empty changes nothing.
sheet <- tempfile(fileext = ".csv")
cleaned <- author_clean(papers, decisions = sheet)
#> author_clean: 5 written forms are 3 names; 3 papers changed; forms treated as one when they differ only by capitals, spacing, accents
#> clean_authors: 1 pairs to decide written to /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpMONs3A/file1065468264f9f.csv (1 initials)
#> clean_authors: answer yes or no in `merge`, then data_replace(data, "authors", "/var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpMONs3A/file1065468264f9f.csv")
pairs <- utils::read.csv(sheet)
answered <- transform(pairs, merge = "yes")
answered
#>       from             to     kind similarity papers papers_to shared_coauthors
#> 1 Saqr, M. Saqr, Mohammed initials      0.462      1         2                1
#>   merge
#> 1   yes
data_replace(cleaned, "authors", answered)
#> data_replace: 1 rows answered yes, 0 no, 0 left open: the rows answered yes are applied
#> data_replace: authors: 1 of 1 values found; 1 entries replaced in 1 papers
#>       id                         authors year                authors_original
#> 1 P00001 Gasevic, Dragan; Saqr, Mohammed 2021 Gašević, Dragan; Saqr, Mohammed
#> 2 P00002 Gasevic, Dragan; Saqr, Mohammed 2022 Gasevic, Dragan; SAQR, Mohammed
#> 3 P00003 Gasevic, Dragan; Saqr, Mohammed 2023       Gašević, Dragan; Saqr, M.
```
