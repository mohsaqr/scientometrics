# Read the cited references of a corpus into one table, once

`reference_extract()` reads the references of every paper into one
table, one row per citing paper and cited work, with the year of each
and the key that tells cited works apart. It answers which works each
paper cites, and when. Every `reference_` verb takes this table in place
of the papers, so that a large corpus is read once for all of them.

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

  A bibliography with one row per paper: a tidy one (columns
  `references` and `year`, as
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  gives) or a bibliometrix data frame (`CR` and `PY`).

- identity:

  How a cited work is known: `"work"` (default; first author, year and
  first page) or `"text"` (the whole reference). See *Details*.

- cores:

  How many parts of the references are read at the same time: one whole
  number, 1 or more. Default 1. The keys are the same for any number of
  cores.

- sep:

  The separator between the references of a paper: one non-empty string.
  Default `";"`.

- span:

  The citing years to keep: the first and the last, such as
  `c(1990, 2025)`, both included; `NA` leaves an end open. Default
  `NULL`: every paper with a year.

- id:

  The column of `data` that names each paper, such as `"id"`; its values
  must be present, not blank, and differ from paper to paper, over every
  row of `data` (also the rows outside `span`). Given, the table has a
  column `id` beside `paper`. Default `NULL`: no `id` column.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

A `scientometrics_result` with one table,
`get_results(x, "references")`, one row per citing paper and cited work:

- `paper`: the row of the paper in `data` (as given, before `span`);

- `id`: the paper's identifier, only when `id` is given;

- `reference`: the reference as written (the first spelling, when the
  paper cites the work twice);

- `citing_year`: the year of the citing paper;

- `cited_year`: the year of the cited work, `NA` when it cannot be read;

- `work`: the key of the cited work under `identity`, `NA` for a
  reference that names no work.

Raises `scientometrics_bad_input` for a bad argument, when `data` is not
a data frame with rows or is already a table of references, when it has
no column of references or of years, when a year is infinite or not a
whole number, when no paper (in `span`) has a reference, or when `id`
names a missing column or one with missing, blank or repeated values.

## Details

The references of a paper are split at `sep`, and each is read for its
year and its first author, page and volume. What is read depends on the
form of the reference:

- the year: in brackets (Scopus, APA), after the first author (Web of
  Science) or before the volume (Vancouver);

- the first page: "pp. 1-9" or "p. 5" (Scopus), "P55" (Web of Science),
  ", 1(2), 1-9" after the volume (APA) and ":179-211" after the date
  (Vancouver: "2001;12(3):179-211", also with a month, "2001
  Jan;1(2):1-9", or without a volume, "2001:1-9");

- the volume: only where Web of Science states it ("V33"); the volume of
  a Scopus, APA or Vancouver reference is not read.

A cited work is then known by `identity`:

- `"work"` (default): its first author's family name (letters only, in
  capitals), its year and its first page, as in `LEE|2001|P1`; without a
  page, the first 40 letters and digits of the text after the authors
  (which can hold the year, a volume or an issue, so that two spellings
  of a page-less work, a book mostly, can be two works). When one key
  holds references to two or more volumes (Web of Science writes "V33,
  P74"), each volume is a work of its own; a reference without a volume
  joins its key's only volume. A reference whose family name or year
  cannot be read is known by its whole text, as under `"text"`. Two
  spellings of one work ("Lee A., T1, J, 1, pp. 1-9" and "LEE A., Title
  one, J X, 1, pp. 1-9", both 2001) are one work. When the references of
  one key state two or more different DOIs, each DOI is a work of its
  own (two papers of one first author and year that start on the same
  page of two journals); a reference without a DOI under such a key
  cannot be placed and keeps the key without one, and a key whose
  references state one DOI, or none, is not split. A message counts the
  keys split. The DOIs are those the parser reads (whole, also one that
  holds ";"), and the source is not read: two such works without DOIs
  are still one work. This key is a choice of this package: the
  CRExplorer of Thor, Marx, Leydesdorff and Bornmann (2016) matches
  references by the similarity of the authors and the source, refined by
  volume, page and DOI.

  Known limit: the DOI only splits a work inside a key that author, year
  and page already made; it never joins or separates references on its
  own. "Lee A., T, J X, 1, pp. 1-9, (2001)" and "Lee A., T, J Y, 1, pp.
  1-9, (2001)", two journals with no DOI, stay one work (`LEE|2001|P1`);
  with DOIs 10.1234/X and 10.1234/Y they are two. The volume is applied
  first: references of one DOI in volumes V1 and V2 are split by volume
  before their DOIs are compared, so one DOI can be two works. A
  reference that is a DOI alone (no author or year read) is keyed by its
  text, so two spellings of one DOI are two works, and two DOIs written
  alike can be one.

- `"text"`: the whole reference in capitals, its letters and digits
  only: case, spaces and punctuation are dropped, and any other
  difference in writing (a letter, a digit, a word) makes another work.

With `span`, the papers of those years are taken first and the keys are
made among their references alone, as in the same call on those papers.
A table read once keeps the keys it was read with: cut with `span` later
it keeps its rows of those citing years, and a work that the references
of other years split in two stays split. Read the table with the `span`
studied when the two must agree. A work written twice in one paper
counts once there. A reference whose year cannot be read keeps its place
with `cited_year` `NA`. A reference that holds no letter, in any script,
besides its numbers and the markers of pages, volumes and issues
("(2019)", which Scopus writes for some references, or "(2019), pp.
3-9") names no work: its `work` is `NA`; it counts in the ages and not
as a work. A short name ("AI (2001)") or one in another script is a
work. Papers without a year are left out (a message counts their
references). A citing year must be a whole year: one within rounding of
a whole year (at most \\(1.5 \times 10^{-8}\\) from it, such as
`2020 - 1e-9`) is taken as that year, before `span` is applied, from the
papers and from a table alike; an infinite year or one further from a
whole year is refused.

The references are split at `sep`. With `sep = ";"`, a piece that is the
rest of the reference before it is joined back: the volume and pages of
a Vancouver reference ("Lee A. Title. J. 2001;1(2):1-9." stays one
reference), the end of a title that holds ";", and a Scopus author list
written with ";" ("Kim J.; Lee A., Title, ..." is one reference by Kim
and Lee). Another `sep` is split as written. A piece that cannot be told
to be the rest of a reference is a reference of its own; for references
written by hand, a separator they never hold (such as `" | "`) is
safest.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Thor, A., Marx, W., Leydesdorff, L., & Bornmann, L. (2016). Introducing
CitedReferencesExplorer (CRExplorer): A program for reference
publication year spectroscopy with cited references standardization.
*Journal of Informetrics*, 10(2), 503-515.
[doi:10.1016/j.joi.2016.02.005](https://doi.org/10.1016/j.joi.2016.02.005)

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
#> reference_table: 3 references in 2 papers; 2 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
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
#> reference_table: 3 references in 2 papers; 3 distinct cited works (identity "text"); 0 references without a year; 0 that name no work (no letter but a year or a page)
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
