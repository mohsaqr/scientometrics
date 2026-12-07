# Extract the cited references of a bibliography

`reference_extract()` splits the reference lists of a bibliography into
a table with one row per citing paper and cited work, reads the
publication year of each cited work, and assigns an identity to each
work. The `reference_` functions of age, turnover, survival,
trajectories, concentration, bursts and periods accept the table in
place of the papers, so that a large corpus is read once.

## Usage

``` r
reference_extract(
  data,
  identity = c("work", "text"),
  cores = 1,
  sep = ";",
  span = NULL,
  id = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the cited references and the
  publication year: `references` and `year`
  ([`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)),
  or `CR` and `PY` (bibliometrix).

- identity:

  Identification of cited works: `"work"` (default), by first author,
  year and first page, or `"text"`, by the whole reference.

- cores:

  Number of parallel processes; a positive integer. Default 1. The
  result does not depend on `cores`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers with a year.

- id:

  Column of paper identifiers, such as `"id"`, with a unique, non-empty
  value for every row of `data`. Default `NULL`, no identifiers.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

## Value

A `scientometrics_result` with one table.

`get_results(x, "references")`, one row per citing paper and cited work:

- `paper`: row of the citing paper in `data`, counted before `span` and
  after `drop`;

- `id`: identifier of the citing paper, with `id`;

- `reference`: text of the reference, the first spelling for a work
  repeated in one paper;

- `citing_year`: publication year of the citing paper;

- `cited_year`: publication year of the cited work, `NA` when
  unreadable;

- `work`: identity of the cited work, `NA` for a reference that
  identifies no work.

## Reading of the references

The references of a paper are separated at `sep`. With `sep = ";"`, a
fragment recognised as part of a neighbouring reference is joined to
that reference: the volume and pages of a Vancouver reference, the end
of a title that contains ";", and an author list separated by ";"
(Scopus). Other separators are applied as given. The fields depend on
the format:

- Year: in brackets (Scopus, APA), after the first author (Web of
  Science) or before the volume (Vancouver).

- First page: "pp. 1-9" or "p. 5" (Scopus), "P55" (Web of Science),
  after volume and issue (APA), or after the colon (Vancouver,
  "2001;12(3):179-211").

- Volume: Web of Science only ("V33").

- DOI: any format that states one.

## Identification of cited works

With `identity = "work"`, a work is identified by the family name of the
first author, the year and the first page, such as `LEE|2001|P1`. The
following rules complete the identification:

- Without a page, the first 40 letters and digits of the text after the
  authors replace the page.

- References with the same author, year and page in several volumes are
  separate works, one per volume.

- References that still share an identity and state different DOIs are
  separate works, one per DOI. A message reports the number of
  identities divided by DOI.

- A reference without a volume (or DOI), where several volumes (or DOIs)
  exist, retains the undivided identity.

- A reference without a readable family name or year is identified by
  the whole text.

With `identity = "text"`, a work is identified by the letters and digits
of the whole reference, in capitals. Any other difference in spelling
gives a separate work.

CRExplorer instead matches references by the similarity of author and
source, refined by volume, page and DOI.

## Assumptions

- Two works of one first author and year with the same first page, in
  different journals, are one work when no DOI or volume separates them.

- Variants of a work without a page, such as a book, can be separate
  works.
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  unifies the variants.

- Volumes are compared before DOIs. References with one DOI and two
  volumes can be two works.

- A DOI alone, without author and year, is identified by its text.

- A reference without letters, apart from markers of pages, volumes and
  issues, such as "(2019)", identifies no work. The reference has `work`
  `NA`, is included in
  [`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md)
  and
  [`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md),
  and is excluded from counts of works.

- A work repeated in one paper counts once.

- Papers without a year are excluded, with a message.

- Works are identified among the references extracted together. A later
  `span` on the table retains the identities of the whole table, which
  can differ from those of an extraction with the same `span`.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; `data` without
  rows, or already a table of references; no column of references or
  years; an infinite or fractional year; no paper with a year and
  references; missing, blank or repeated values in `id`.

- Message: numbers of references, papers, works, references without a
  year and repeated references.

## See also

[`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
for the same table read from the files of a corpus too large to hold
with its references;
[`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md),
[`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md),
[`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md),
[`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md),
[`reference_concentration()`](https://pak.dynasite.org/scientometrics/reference/reference_concentration.md),
[`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md),
[`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md)
take the table;
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
merges spellings of one work first.

## Examples

``` r
papers <- data.frame(
  id = c("P1", "P2"),
  references = c(
    "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
    "LEE A., Title one, J X, 1, pp. 1-9, (2001)"
  ),
  year = c(2010, 2011)
)
# The two spellings of Lee (2001) are one work, LEE|2001|P1.
cited <- reference_extract(papers, id = "id")
#> reference_extract: 3 references in 2 papers; 2 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
get_results(cited, "references")
#>  paper id                                  reference citing_year cited_year
#>      1 P1          Lee A., T1, J, 1, pp. 1-9, (2001)        2010       2001
#>      1 P1          Kim J., T2, J, 2, pp. 3-4, (2005)        2010       2005
#>      2 P2 LEE A., Title one, J X, 1, pp. 1-9, (2001)        2011       2001
#>         work
#>  LEE|2001|P1
#>  KIM|2005|P3
#>  LEE|2001|P1
# Under "text" they are two works.
as_written <- reference_extract(papers, identity = "text")
#> reference_extract: 3 references in 2 papers; 3 distinct cited works (identity "text"); 0 references without a year; 0 that name no work (no letter but a year or a page)
get_results(as_written, "references")
#>  paper                                  reference citing_year cited_year
#>      1          Lee A., T1, J, 1, pp. 1-9, (2001)        2010       2001
#>      1          Kim J., T2, J, 2, pp. 3-4, (2005)        2010       2005
#>      2 LEE A., Title one, J X, 1, pp. 1-9, (2001)        2011       2001
#>                     work
#>         LEEAT1J1PP192001
#>         KIMJT2J2PP342005
#>  LEEATITLEONEJX1PP192001
# The table is read once and given to the other reference_ verbs.
aged <- reference_age(cited)
get_results(aged, "ages")
#>  year papers references dated mean_age median_age price_index percent_old
#>  2010      1          2     2        7          7          50           0
#>  2011      1          1     1       10         10           0         100
```
