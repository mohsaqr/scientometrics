# Read the institutions of each paper from its addresses and give each one name

`institution_clean()` reads the institution of every address of a paper
and writes the institutions of the paper, one name each, to the column
`institutions`. It answers the question a count of institutions depends
on: which part of an address names the institution, and which written
names are one institution? By default only what carries no meaning is
merged: capitals and spacing, and a leading "The" when the forms with
and without it are both written from one country. Every other difference
is a kind that is merged only when named in `include`. With `decisions`,
the pairs that may be one institution and were not merged are written to
a sheet for a person to answer;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
applies the answers.

## Usage

``` r
institution_clean(
  data,
  include = "conservative",
  decisions = NULL,
  find = "all",
  threshold = NULL,
  min_papers = 1,
  affiliations = "addresses",
  replace = NULL,
  openalex = FALSE,
  mailto = NULL,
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

- include:

  The kinds of difference merged without asking: one or more of
  `"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"`, `"brackets"`
  and `"units"`, or `"all"` for every one. Default `"conservative"`:
  capitals, spacing and the leading "The" rule only.

- decisions:

  `NULL` (the default) writes no sheet. The path of a new `.xlsx` or
  `.csv` file writes the pairs left to decide there; the data is cleaned
  and returned all the same. An `.xlsx` sheet needs writexl.

- find:

  The finders that look for pairs for the sheet: one or more of
  `"spelling"`, `"word_order"`, `"fingerprint"`, `"stem"` and `"edit"`,
  `"all"` (the default) or `"none"`. Read only with `decisions`.

- threshold:

  How alike two values must be for `"spelling"` and `"edit"`: one number
  above 0 and at most 1, which sets both. Default `NULL`: 0.7 for
  `"spelling"`, 0.9 for `"edit"`.

- min_papers:

  Only names in at least this many papers go to the sheet. Default 1. It
  changes nothing in the data.

- affiliations:

  The column of addresses, `;` between the addresses of a paper. Default
  `"addresses"`; the bibliometrix tag `"C1"` is read too. A Web of
  Science list of authors in square brackets before an address is
  dropped.

- replace:

  A table of replacements for the names read from the addresses, as in
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md):
  a data frame with the columns `OLD` and `NEW`, or the path of a
  `.csv`, `.xlsx` or `.xls` file holding one. It never renames an
  institution OpenAlex identified. Default `NULL`.

- openalex:

  `TRUE` asks OpenAlex, which needs httr2 and the column `doi`. Default
  `FALSE`: nothing leaves the computer.

- mailto:

  With `openalex = TRUE`, an e-mail address for OpenAlex's polite pool,
  sent only to OpenAlex. Default `NULL`: none.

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
in the same order, with two columns added or replaced: `institutions`
(the institutions of the paper in the order of its addresses, each once,
joined by `"; "`; `NA` for a paper without one) and `institutions_id`
(the OpenAlex ID of each of them in the same order, the text `NA` for
one OpenAlex did not identify). When the data already has
`institutions`, it is kept in `institutions_original`. Where the data
states which author is at which address (the columns
`authors_with_addresses` and `authors_short` that
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
makes from Scopus CSV, Web of Science, Dimensions and PubMed exports),
`author_institutions` is added: one entry per author in the order of the
authors, `"A | B"` for an author at two institutions, empty for an
author without one and for two authors of a paper written alike.
[`author_mobility()`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)
reads it. Messages count the institutions, where the names came from,
the names joined by the "The" rule and the addresses left out.

The sheet written to `decisions` has one row per pair: `from` (the name
in fewer papers), `to`, `kind`, `similarity` (the edit similarity,
rounded to three decimals), `papers`, `papers_to`, `countries` and
`countries_to` (the countries that end the addresses each name is
written in, `"; "` between them) and `merge`, empty, for `yes` or `no`.

Raises `scientometrics_bad_input` when `data` is not a data frame with
papers, when `affiliations` is not in it or holds no text, for an
`include`, `find`, `threshold`, `min_papers`, `openalex` or `mailto`
outside the values above, for `openalex = TRUE` without a `doi` column,
for a bad `replace`, and for a `decisions` path that does not end in
`.xlsx` or `.csv` or that exists. Raises
`scientometrics_missing_package` for `openalex = TRUE` without httr2 and
for an `.xlsx` file without readxl or writexl. Warns
`scientometrics_openalex_failed` when OpenAlex requests fail; those
papers take their institutions from their addresses and are asked again
on the next run.

## Details

The institution of an address is its first part of the strongest kind,
in capitals: a university, then a college, academy or hospital, then an
institute or another organisation; with none of these, its first part
longer than three letters. A part that is only a unit, a title, a place
or a bare word gives no institution
(`Department of Medicine, Springfield, United States`), and is counted
in a message.
[`institution_list()`](https://pak.dynasite.org/scientometrics/reference/institution_list.md)
shows what each address became and why. The kinds of `include` are those
of
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
(`"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"`, `"brackets"`)
and `"units"`, which keeps the parts the default leaves out. Of the
forms that are one name, the one in most papers is kept. The finders of
`find` are those of
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
but `"acronym"`, and merge nothing; a leading "The" not joined by the
country rule is proposed as the kind `article`. One name written from
two countries is often two institutions, which is why the sheet gives
the countries of each name.

With `openalex = TRUE`, OpenAlex is asked which institutions each paper
with a DOI has. Its names are used where it identifies the institutions,
and its answers are kept in a cache folder under
[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html), so a
second run asks nothing again.

## See also

[`institution_list()`](https://pak.dynasite.org/scientometrics/reference/institution_list.md)
for what each address became;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
to apply the answers of the sheet;
[`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md)
for a sheet of checked names;
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
and
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
the other cleaners.

## Examples

``` r
papers <- data_tidy(data.frame(
  addresses = c("Department of Computing, University of Turku, Turku, Finland",
                "UNIVERSITY OF TURKU, Turku, Finland; Universty of Oulu, Oulu, Finland",
                "The University of Oulu, Oulu, Finland",
                "University of Oulu, Oulu, Finland"),
  year = 2020:2023
))
# The department is set aside, capitals and the leading "The" are one name.
cleaned <- institution_clean(papers)
#> institutions: 3 institutions in 4 of 4 papers (100.0%)
#> institutions: 1 names made one across a leading "The"
data_long(cleaned, field = "institutions")
#>       id         institution position
#> 1 P00001 UNIVERSITY OF TURKU        1
#> 2 P00002 UNIVERSITY OF TURKU        1
#> 3 P00002   UNIVERSTY OF OULU        2
#> 4 P00003  UNIVERSITY OF OULU        1
#> 5 P00004  UNIVERSITY OF OULU        1

# The typo in "Universty" is left for a person to decide.
sheet <- tempfile(fileext = ".csv")
cleaned <- institution_clean(papers, decisions = sheet)
#> institutions: 3 institutions in 4 of 4 papers (100.0%)
#> institutions: 1 names made one across a leading "The"
#> institution_clean: 1 pairs to decide written to /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpKjrHJ1/file361d31437aaf.csv (1 edit, 1 spelling)
#> institution_clean: answer yes or no in `merge`, then data_replace(data, "institutions", "/var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpKjrHJ1/file361d31437aaf.csv")
utils::read.csv(sheet)
#>                from                 to           kind similarity papers
#> 1 UNIVERSTY OF OULU UNIVERSITY OF OULU spelling, edit      0.944      1
#>   papers_to countries countries_to merge
#> 1         2   Finland      Finland    NA
```
