# Give each cited work one written form

`reference_clean()` rewrites the cited references of every paper so that
one work is written one way, and keeps the references as they were
beside them. A work cited in many spellings (an abbreviated journal, a
missing issue, a typo in the title) is otherwise many lines of a ranking
and many nodes of a co-citation network. By default only what carries no
meaning is merged: capitals and spacing. Every other sign that two
references are one work is a kind that is merged only when named in
`include`. With `decisions`, the pairs that may be one work and were not
merged are written to a sheet for a person to answer;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
applies the answers.

## Usage

``` r
reference_clean(
  data,
  include = "conservative",
  decisions = NULL,
  find = "all",
  threshold = NULL,
  min_papers = 1,
  sep = ";",
  block_limit = 500,
  span = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper. Or the table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  for a corpus read without its references: the table is returned with
  each reference in the form of its work and the keys made again from
  the forms, as
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  of the cleaned papers gives it.

- include:

  The kinds of evidence merged without asking: one or more of `"doi"`,
  `"title"` and `"page"`, or `"all"` for every one. Default
  `"conservative"`: capitals and spacing only.

- decisions:

  `NULL` (the default) writes no sheet. The path of a new `.xlsx` or
  `.csv` file writes the pairs left to decide there; the data is cleaned
  and returned all the same. An `.xlsx` sheet needs writexl.

- find:

  `"all"` (the default) or `"edit"` looks for similar references for the
  sheet; `"none"` leaves the kinds not included as the only pairs. Read
  only with `decisions`.

- threshold:

  How alike two references must be for `"edit"`: one number above 0 and
  at most 1. Default `NULL`: 0.75.

- min_papers:

  Only references cited by at least this many papers go to the sheet.
  Default 1. It changes nothing in the data.

- sep:

  The separator of the references of a paper. Default `";"`.

- block_limit:

  The largest number of spellings by one first author and year that are
  compared with each other, a whole number of at least 2. Default 500;
  larger groups are not compared, and are counted in a message.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

A `data.frame`, the bibliography in tidy columns, one row per paper and
in the same order: `references` holds the cleaned references, each work
once per paper, joined by `"<sep> "`, and `references_original` the
references as they were (kept from an earlier run when the data has it).
A message counts the spellings, the works they became and the pairs
joined by each rule.

The sheet written to `decisions` has one row per pair: `from` (the
reference cited by fewer papers), `to`, `kind` (the kinds and the finder
that found the pair), `similarity` (the edit similarity of the first 90
characters after the authors, rounded to three decimals), `papers`,
`papers_to`, `pages` (`same`, `differ` or `unknown`; two pages that
differ may be two works) and `merge`, empty, for `yes` or `no`. Each
side is the form the cleaned data holds.

Raises `scientometrics_bad_input` when `data` is not a data frame with
papers, when it has no `references` column or no reference in it, for an
`include`, `find`, `threshold`, `min_papers`, `sep` or `block_limit`
outside the values above, and for a `decisions` path that does not end
in `.xlsx` or `.csv` or that exists.

## Details

A reference is read as Scopus, Web of Science and bibliometrix write it:
the authors first, then title, source and numbers, with the year; a
title that holds the separator is put back together. The rules follow
the literature on citation matching (Olensky et al., 2016; Thor et al.,
2016): a merge needs evidence that identifies a work, and two pages that
are both written and differ keep two references apart under every rule
but the DOI. The kinds of `include` are:

- `"doi"`: the same DOI. A book and its chapters can share one;

- `"title"`: the same family name of the first author, the same year and
  the same first 40 characters of the text after the authors;

- `"page"`: the same first author and year, the same first page, and
  texts at least 0.7 alike (or `threshold`, when that is lower).

Of the spellings that are one work, the one kept is the spelling most
papers use, then the longest.

The one finder of `find` is `"edit"`, which merges nothing. For one
first author and year, it takes two references whose first 90 characters
after the authors have an edit similarity (1 minus the Levenshtein
distance over the longer length) of at least `threshold`, 0.75 unless
set. In a check of 330 such pairs against Crossref, the pairs 0.9 or
more alike were all one work, and of those between 0.75 and 0.9, 95 in
100.

## References

Olensky, M., Schmidt, M., & van Eck, N. J. (2016). Evaluation of the
citation matching algorithms of CWTS and iFQ in comparison to the Web of
Science. *Journal of the Association for Information Science and
Technology, 67*(10), 2550-2564.
[doi:10.1002/asi.23590](https://doi.org/10.1002/asi.23590)

Thor, A., Marx, W., Leydesdorff, L., & Bornmann, L. (2016). Introducing
CitedReferencesExplorer (CRExplorer): a program for reference
publication year spectroscopy with cited references standardization.
*Journal of Informetrics, 10*(2), 503-515.
[doi:10.1016/j.joi.2016.02.005](https://doi.org/10.1016/j.joi.2016.02.005)

## See also

[`reference_list()`](https://pak.dynasite.org/scientometrics/reference/reference_list.md)
for the references with their counts;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
to apply the answers of the sheet;
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
and
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
the other cleaners.

## Examples

``` r
papers <- data_tidy(data.frame(
  references = c(
    paste("SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT,",
          "COMPUTERS & EDUCATION, 175, (2021);",
          "TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)"),
    paste("SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT,",
          "COMPUT. EDUC., 175, (2021); Tedre M., Computing education, ACM, pp. 1-9, (2020)")),
  year = c(2022, 2023)
))
# Four spellings, three works: the two of Tedre differ only by capitals.
reference_clean(papers)
#> references: 4 spellings are 3 works (1 merged: pairs joined: 1 by capitals and spacing)
#>       id
#> 1 P00001
#> 2 P00002
#>                                                                                                                                                              references
#> 1 SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUTERS & EDUCATION, 175, (2021); TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)
#> 2         SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUT. EDUC., 175, (2021); TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)
#>   year
#> 1 2022
#> 2 2023
#>                                                                                                                                                     references_original
#> 1 SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUTERS & EDUCATION, 175, (2021); TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)
#> 2         SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUT. EDUC., 175, (2021); Tedre M., Computing education, ACM, pp. 1-9, (2020)

# By first author, year and title, the two of Saqr are one work too.
cleaned <- reference_clean(papers, include = "title")
#> references: 4 spellings are 2 works (2 merged: pairs joined: 1 by capitals and spacing, 2 by title)
data_long(cleaned, field = "references")
#>       id
#> 1 P00001
#> 2 P00001
#> 3 P00002
#> 4 P00002
#>                                                                                                          reference
#> 1 SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUTERS & EDUCATION, 175, (2021)
#> 2                                                              TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)
#> 3 SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUTERS & EDUCATION, 175, (2021)
#> 4                                                              TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)
#>   position
#> 1        1
#> 2        2
#> 3        1
#> 4        2

# Or the pair is left for a person to decide.
sheet <- tempfile(fileext = ".csv")
cleaned <- reference_clean(papers, decisions = sheet)
#> references: 4 spellings are 3 works (1 merged: pairs joined: 1 by capitals and spacing)
#> clean_references: 1 pairs to decide written to /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmphUTCOc/file1113f17442def.csv (1 edit, 1 title)
#> clean_references: answer yes or no in `merge`, then data_replace(data, "references", "/var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmphUTCOc/file1113f17442def.csv")
utils::read.csv(sheet)
#>                                                                                                               from
#> 1 SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUTERS & EDUCATION, 175, (2021)
#>                                                                                                         to
#> 1 SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT, COMPUT. EDUC., 175, (2021)
#>          kind similarity papers papers_to   pages merge
#> 1 title, edit      0.879      1         1 unknown    NA
```
