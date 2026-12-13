# Read the cited references of export files

`reference_read()` reads the cited references of bibliographic exports,
one file at a time, into the table of
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md):
one row per citing paper and cited work, with the publication years and
the identity of the work. The function is intended for a corpus whose
references exceed the available memory.

## Usage

``` r
reference_read(
  path,
  format = "auto",
  identity = c("work", "text"),
  cores = 1,
  sep = ";",
  span = NULL,
  id = NULL,
  spellings = c("all", "one"),
  cache = NULL,
  check_memory = TRUE,
  verbose = FALSE,
  ...
)
```

## Arguments

- path:

  A file, several files or a folder, as for
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md).

- format:

  Format of the files, as for
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md).
  Default `"auto"`.

- identity:

  Identification of cited works: `"work"` (default), by first author,
  year and first page, or `"text"`, by the whole reference; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

- cores:

  Number of files read in parallel; a positive integer. Default 1. The
  result does not depend on `cores`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers with a year.

- id:

  Identifier of the citing papers: `"id"` for the identifiers assigned
  by
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  (`P00001` onwards), or a column of the result of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  with unique, non-empty values, such as `"source_id"`. Default `NULL`,
  no identifiers.

- spellings:

  Text in the column `reference`: `"all"` (default), each reference as
  written, or `"one"`, one spelling per work, which requires less
  memory.

- cache:

  Folder for the intermediate results of each file, reused by later
  calls. Default `NULL`, a temporary folder deleted at the end.

- check_memory:

  Whether to stop when the files exceed the free memory. Default `TRUE`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

- ...:

  Further arguments of
  [`bibnets::read_biblio()`](https://rdrr.io/pkg/bibnets/man/read_biblio.html),
  for `format = "generic"`.

## Value

A `scientometrics_result` with one table.

`get_results(x, "references")`, one row per citing paper and cited work:

- `paper`: row of the citing paper in `data_read(path)`;

- `id`: identifier of the citing paper, with `id`;

- `reference`: text of the reference;

- `citing_year`: publication year of the citing paper;

- `cited_year`: publication year of the cited work, `NA` when
  unreadable;

- `work`: identity of the cited work, `NA` for a reference that
  identifies no work.

## Identification of cited works

Works are identified by the rules of
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
compared across all files. The table equals that of
`reference_extract(data_read(path))` with the same `span`. The column
`paper` is the row of the paper in `data_read(path)`, and therefore also
in `data_read(path, drop = "references")`, the papers without their
references.

With `spellings = "one"`, all rows of a work have the text of the first
spelling read. The identities, years and numbers of citations are
unchanged. Tables that show the text of a work then show the first
spelling in place of the most frequent one.

## Memory

The required memory is compared with the free memory before and during
reading, as in
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
and reading stops with an error when the remaining files do not fit.

Memory was measured on four synthetic Scopus CSV files of 112 MB each,
with 2,160,000 references to 60,000 works. The table required 0.1 GB.
The maximum was 1.4 GB, compared with 2.7 GB for
`reference_extract(data_read(path))`. Reading one file required 0.8 GB,
about six times the size of the file.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; files refused by
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md);
  no references or no years in the files; an infinite or fractional
  year; no paper with a year and references; a missing column `id`, or
  missing, blank or repeated values in it.

- Error `scientometrics_too_large`, also of class
  `scientometrics_bad_input`: files larger than the free memory allows.

- Error `scientometrics_not_written`: a file of `cache` that cannot be
  written.

- Message: size of the files, progress, and numbers of references,
  papers and works.

## See also

[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
for papers in memory;
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
for the papers;
[`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md),
[`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md),
[`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md)
and the other `reference_` verbs, which take the table.

## Examples

``` r
# Four invented records, written in the format of a Web of Science export
records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
cited <- reference_read(records)
#> reference_read: wos_records.txt: 4 records, 13 references
#> reference_read: 13 references in 3 papers; 10 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
cited
#> 13 references to 10 cited works, identity "work"
#>  paper                                                    reference citing_year
#>      1                Norberg PH, 1998, METACOGNITION ED THEO, P277        2016
#>      1 Varga BJ, 2000, HDB SELF REGULATION, P13, DOI 10.5555/hdb...        2016
#>      1 Albers I, 1991, ORGAN BEHAV HUM DEC, V50, P179, DOI 10.55...        2016
#>      2 Lindqvist A, 2016, J WORKPL LEARN STUD, V59, P469, DOI 10...        2017
#>      2                Norberg PH, 1998, METACOGNITION ED THEO, P277        2017
#>      2 Brandt A, 2011, J STAT SOFTW, V40, P1, DOI 10.5555/jss.v0...        2017
#>      3            Lindqvist A, 2016, J WORKPL LEARN STUD, V59, P469        2021
#>      3                Petrovic M, 2017, J DIGIT HIGH EDUC, V33, P74        2021
#>      3 Brandt A, 2011, J STAT SOFTW, V40, P1, DOI 10.5555/jss.v0...        2021
#>      3                Petrovic M, 2017, J DIGIT HIGH EDUC, V34, P74        2021
#>      3 Ortega M, 1997, J AM SOC INFORM SCI, V48, P693, DOI 10.55...        2021
#>      3                             [Anonymous], 2019, WORLD DEV REP        2021
#>      3 Kowalski V, 2015, P 5 INT C LEARN AN, P184, DOI [10.5555/...        2021
#>  cited_year                        work
#>        1998           NORBERG|1998|P277
#>        2000              VARGA|2000|P13
#>        1991            ALBERS|1991|P179
#>        2016         LINDQVIST|2016|P469
#>        1998           NORBERG|1998|P277
#>        2011              BRANDT|2011|P1
#>        2016         LINDQVIST|2016|P469
#>        2017       PETROVIC|2017|P74|V33
#>        2011              BRANDT|2011|P1
#>        2017       PETROVIC|2017|P74|V34
#>        1997            ORTEGA|1997|P693
#>        2019 ANONYMOUS|2019|TWORLDDEVREP
#>        2015          KOWALSKI|2015|P184
```
