# Apply a checked sheet of institution names

`institution_merge()` reads institutions from the addresses as
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
does, then applies a sheet of merges that a person, a language model or
a tool such as OpenRefine has checked. The sheet has the columns `name`,
`institution`, `institution_backup`, `status` and `merge`. A sheet
written by
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
with `from`, `to` and `merge`, is applied by
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md).

## Usage

``` r
institution_merge(
  data,
  decisions,
  by = c("merge", "edit"),
  affiliations = "C1",
  doi = "DI",
  replace = NULL,
  openalex = FALSE,
  cache = .in_default_cache(),
  mailto = NULL,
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

  The checked sheet: a data frame, or the path of the `.csv`, `.xlsx` or
  `.xls` file.

- by:

  `"merge"` (the default) reads the answers in `merge_column`; `"edit"`
  reads the edits of `institution` against `institution_backup`.

- affiliations:

  The column of addresses. Default `"C1"`, the bibliometrix tag of the
  tidy column `addresses`.

- doi:

  The column of DOIs, read only with `openalex = TRUE`. Default `"DI"`,
  the tag of the tidy column `doi`.

- replace:

  A table of replacements for the names read from the addresses, as in
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md).
  Default `NULL`.

- openalex:

  `TRUE` asks OpenAlex, as in
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md);
  its answers come from the cache when it holds them. Default `FALSE`:
  nothing leaves the computer.

- cache:

  With `openalex = TRUE`, the folder where OpenAlex's answers are kept,
  or `NULL` to keep none. Default: a folder under
  [`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html).

- mailto:

  With `openalex = TRUE`, an e-mail address for OpenAlex's polite pool.
  Default `NULL`.

- output:

  `"all"` (the default) adds `institutions_id` and, when the data has
  `institutions` already, `institutions_original`; `"minimal"` writes
  `institutions` and adds nothing else.

- merge_column:

  With `by = "merge"`, the column of `yes` and `no` answers. Default
  `"merge"`. Several columns, such as `c("merge_KB", "merge_LLM")`, are
  read in order: on each row the first with an answer decides. Not read
  with `by = "edit"`.

- include:

  The kinds of difference merged without asking, as in
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md).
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
in the same order, with `institutions` (the institutions of the paper,
joined by `"; "`, `NA` for a paper without one) and, with
`output = "all"`, `institutions_id` (the OpenAlex ID of each, the text
`NA` for one not identified) and `institutions_original`, as from
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md).
A message counts the merges applied and the confirmed merges undone.

Raises `scientometrics_bad_input` when `data` is not a data frame with
papers, when `affiliations` is not in it, when `decisions` is missing or
is not a data frame or the path of a file that exists; with
`by = "merge"`, for a sheet without `name`, `status`, every column of
`merge_column` and `institution_backup` (or `institution`), for an
answer other than empty, `yes` or `no`, and for a `merge_column` that is
not distinct column names; with `by = "edit"`, for a sheet without
`institution` and `institution_backup`; and for the arguments
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
refuses. Raises `scientometrics_missing_package` for `openalex = TRUE`
without httr2 and for an `.xlsx` file without readxl.

## Details

A sheet is read one of two ways. With `by = "merge"`, each row answers
`yes` or `no` in `merge_column`: a `needs_revision` row marked `yes`
becomes its `name` (and joins it when the name is an institution
OpenAlex identified); a `confirmed` row becomes its `name` unless marked
`no`, read from the sheet, so that the merges OpenAlex found when the
sheet was written hold also with `openalex = FALSE`; a `confirmed` row
marked `no` keeps its own name, also when it came to an identified
institution by its address or name; a `needs_revision` row not marked
`yes` is not merged. A merge of the sheet whose spelling is still an
institution of the result raises a warning of class
`scientometrics_merge_unapplied`. The sheet decides nothing it leaves
open: a spelling it gives two names (one spelling in two groups) is
merged only when both end at one name through the rest of the sheet, and
otherwise keeps its own, named by a warning of class
`scientometrics_replace_conflict`. With `by = "edit"`, every row whose
`institution` no longer equals its untouched `institution_backup`
becomes the new text; an edited `confirmed` row moves only that
spelling, and the names of identified institutions never change. Pass
the same arguments as to
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
so that the same names are read.

## See also

[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
and
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
for sheets with `from` and `to`;
[`keyword_merge()`](https://pak.dynasite.org/scientometrics/reference/keyword_merge.md),
its counterpart for keywords.

## Examples

``` r
papers <- data_tidy(data.frame(
  addresses = c("UNIVERSITY OF TURKU, FINLAND", "TURKU UNIVERSITY, FINLAND",
                "UNIVERSITY OF OULU, FINLAND"),
  year = 2020:2022
))
# A checked sheet: TURKU UNIVERSITY is to become
# UNIVERSITY OF TURKU.
checked <- data.frame(name = "UNIVERSITY OF TURKU", institution = "TURKU UNIVERSITY",
                      institution_backup = "TURKU UNIVERSITY", status = "needs_revision",
                      merge = "yes")
institution_merge(papers, decisions = checked)
#> institution_merge: 1 merged, 0 unmerged (the decisions data frame)
#> institutions: 2 institutions in 3 of 3 papers (100.0%)
#>       id                    addresses year        institutions institutions_id
#> 1 P00001 UNIVERSITY OF TURKU, FINLAND 2020 UNIVERSITY OF TURKU              NA
#> 2 P00002    TURKU UNIVERSITY, FINLAND 2021 UNIVERSITY OF TURKU              NA
#> 3 P00003  UNIVERSITY OF OULU, FINLAND 2022  UNIVERSITY OF OULU              NA

# The same merge, as OpenRefine writes it: `institution` edited,
# `institution_backup` untouched.
edited <- data.frame(institution = "UNIVERSITY OF TURKU",
                     institution_backup = "TURKU UNIVERSITY")
institution_merge(papers, decisions = edited, by = "edit")
#> institution_merge: 1 merged, 0 unmerged (the decisions data frame)
#> institutions: 2 institutions in 3 of 3 papers (100.0%)
#>       id                    addresses year        institutions institutions_id
#> 1 P00001 UNIVERSITY OF TURKU, FINLAND 2020 UNIVERSITY OF TURKU              NA
#> 2 P00002    TURKU UNIVERSITY, FINLAND 2021 UNIVERSITY OF TURKU              NA
#> 3 P00003  UNIVERSITY OF OULU, FINLAND 2022  UNIVERSITY OF OULU              NA
```
