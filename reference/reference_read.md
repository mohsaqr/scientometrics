# Read the cited references of exports into one table, file by file

`reference_read()` reads the cited references of a file, several files
or a folder of exports into the table every `reference_` verb takes: one
row per citing paper and cited work, with the year of each and the key
that tells cited works apart. It is
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
for a corpus too large to hold with its references: the files are read
one at a time, and the text of the references of the whole corpus is
never in memory at once.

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
  ...
)
```

## Arguments

- path:

  A character vector: a file, several files, or a folder, as for
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md).

- format:

  The format, one string, as for
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md).
  Default `"auto"`.

- identity:

  How a cited work is known: `"work"` (default; first author, year and
  first page) or `"text"` (the whole reference). See
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

- cores:

  How many files are read at the same time, a whole number of 1 or more.
  Default 1. The table is the same whatever the number.

- sep:

  The separator between the references of a paper: one non-empty string.
  Default `";"`.

- span:

  The citing years to keep: the first and the last, such as
  `c(1990, 2025)`, both included; `NA` leaves an end open. Default
  `NULL`: every paper with a year.

- id:

  The identifier of each paper in a column `id` beside `paper`: `"id"`
  for the one
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  gives the papers of `path` (`P00001` onwards), or a column of the
  exports by its name in the result of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
  such as `"source_id"`, whose values must be present and differ from
  paper to paper. Default `NULL`: no `id` column.

- spellings:

  `"all"` (default): each reference as written. `"one"`: one spelling
  for each cited work, which takes far less memory. See *Details*.

- cache:

  A folder, one string, in which what is read of each file is kept and
  from which it is taken at the next call, so that a reading that stops
  loses one file. A file
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  kept in the same folder is read from there. Default `NULL`: a folder
  of the session, removed when the table is made.

- check_memory:

  Whether the reading is refused when the files would not fit in the
  free memory. Default `TRUE`.

- ...:

  Further arguments of
  [`bibnets::read_biblio()`](https://rdrr.io/pkg/bibnets/man/read_biblio.html),
  for `format = "generic"`.

## Value

A `scientometrics_result` as
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
returns it, with one table, `get_results(x, "references")`, one row per
citing paper and cited work: `paper`, `id` (when `id` is given),
`reference`, `citing_year`, `cited_year` and `work`. Messages say the
size, each file as it is read, and what the table holds. Raises
`scientometrics_bad_input` for what
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
and
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
refuse, for a bad `spellings`, `cache` or `check_memory`, when no file
holds references or years, and for an `id` that is absent, blank or
repeated; `scientometrics_too_large` (also a `scientometrics_bad_input`)
when the files do not fit in the free memory;
`scientometrics_not_written` when a file of `cache` cannot be written.

## Details

The table is the one `reference_extract(data_read(path))` gives with the
same `span`: the same rows in the same order, the same keys. `paper` is
the row of the paper in `data_read(path)`, so the table goes with the
papers read by `data_read(path, drop = "references")`, which fit where
the papers with their references do not.

Each file is read for its references and years alone, its references
split and read (see
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
for how), and what was read is kept in `cache`. The key of a cited work
depends on the other references of the corpus (one first author, year
and page in two volumes, or with two DOIs, are two works), so the keys
are made once every file is read, and each file then gives its rows.

With `spellings = "all"` each row holds its reference as the paper wrote
it, as
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
does; the text of every distinct spelling is then in memory. With
`spellings = "one"` every row of a cited work holds the first spelling
met of that work: the keys, the years and every count are the same, the
memory is that of one text per work, and a table that names a work (the
most cited works, the trajectories) names it by that spelling, where it
would otherwise name it by its most frequent one.

The free memory is watched as in
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md):
the size is said first, and the reading stops with an error, the session
kept, when the files to come would not fit. Measured on Scopus CSV
exports of made-up text (4 files of 112 MB, 45 references a paper drawn
from a pool of cited works, 2,160,000 references to 60,000 works): the
table took 0.1 GB, and the session 1.4 GB at its peak, against 2.7 GB
for `reference_extract(data_read(path))`; the reading of one file took
0.8 GB, about six times its size, which is what the peak is made of.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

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
records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
cited <- reference_read(records)
#> reference_read: wos_records.txt: 4 records, 13 references
#> reference_read: 13 references in 3 papers; 10 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
cited
#> 13 references to 10 cited works, identity "work"
#>  paper                                                    reference citing_year
#>      1                  Winne PH, 1998, METACOGNITION ED THEO, P277        2016
#>      1 Zimmerman BJ, 2000, HDB SELF REGULATION, P13, DOI 10.1016...        2016
#>      1 Ajzen I, 1991, ORGAN BEHAV HUM DEC, V50, P179, DOI 10.101...        2016
#>      2 Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469, DOI 10.1016...        2017
#>      2                  Winne PH, 1998, METACOGNITION ED THEO, P277        2017
#>      2 Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/js...        2017
#>      3                 Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469        2021
#>      3              Jovanovic J, 2017, INTERNET HIGH EDUC, V33, P74        2021
#>      3 Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/js...        2021
#>      3              Jovanovic J, 2017, INTERNET HIGH EDUC, V34, P74        2021
#>      3 Ainley M, 1997, J AM SOC INFORM SCI, V48, P693, DOI 10.10...        2021
#>      3                             [Anonymous], 2019, WORLD DEV REP        2021
#>      3 Kovanovic V, 2015, P 5 INT C LEARN AN, P184, DOI [10.1145...        2021
#>  cited_year                        work
#>        1998             WINNE|1998|P277
#>        2000          ZIMMERMAN|2000|P13
#>        1991             AJZEN|1991|P179
#>        2016           SIADATY|2016|P469
#>        1998             WINNE|1998|P277
#>        2011           GABADINHO|2011|P1
#>        2016           SIADATY|2016|P469
#>        2017      JOVANOVIC|2017|P74|V33
#>        2011           GABADINHO|2011|P1
#>        2017      JOVANOVIC|2017|P74|V34
#>        1997            AINLEY|1997|P693
#>        2019 ANONYMOUS|2019|TWORLDDEVREP
#>        2015         KOVANOVIC|2015|P184
aged <- reference_age(cited)
aged
#> Age of the references, 2016 to 2021; recent: 5 years or less
#>  year papers references dated mean_age median_age price_index percent_old
#>  2016      1          3     3   19.667         18        0.00      100.00
#>  2017      1          3     3    8.667          6       33.33       33.33
#>  2021      1          7     7    7.857          5       57.14       28.57
#> 
#> papers:
#>  paper year references mean_age sd_age cov_age
#>      1 2016          3   19.667  4.726  0.2403
#>      2 2017          3    8.667  9.292  1.0721
#>      3 2021          7    7.857  7.537  0.9593
# The papers without their references, and the references, of one folder.
papers <- data_read(records, drop = "references")
#> data_read: wos_records.txt (Web of Science): 4 records (2016-2022), 49 fields, 3 (75.0%) with references; 1 references held ";", now written ","; `authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`
cited <- reference_read(records, id = "id", spellings = "one")
#> reference_read: wos_records.txt: 4 records, 13 references
#> reference_read: 13 references in 3 papers; 10 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
```
