# Link each cited reference to the paper of the data it cites

`reference_match()` finds, for each cited reference, the paper of the
data it cites, if any. It answers which papers of a collection cite
which others: the local citations, on which
[`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md),
[`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)
and
[`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md)
are built. Scopus writes a reference as text, not as an identifier, so
the link is found by matching: by DOI, then by first author, year and
title, the rule of bibliometrix's historiograph (Garfield, 2004; Aria &
Cuccurullo, 2017). Matching references to records is error-prone in
every database (Olensky, Schmidt & van Eck, 2016); the second table says
how many references each rule matched.

## Usage

``` r
reference_match(
  data,
  by = c("doi", "title"),
  id = NULL,
  strip_quotes = TRUE,
  sep = ";",
  span = NULL,
  cited = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A data frame of papers, one row per paper: the cited references
  (`references` or `CR`), and for the rules the first authors (`AU`),
  years (`PY`), titles (`TI`) and DOIs (`DI`) of the papers. A rule
  whose columns are missing matches nothing.

- by:

  The rules, in the order they are tried: `"doi"`, `"title"` or both,
  each once. Default `c("doi", "title")`. `by = "title"` is the rule of
  bibliometrix alone, with the differences of the details.

- id:

  The column that identifies the papers in the result. Default `NULL`:
  the column `id` when the data has one, else `SR` (a bibliometrix data
  frame), else the row number. Its values must be present and distinct.

- strip_quotes:

  Whether quote characters at the two ends of each reference are
  removed, as bibnets does: `TRUE` (default) or `FALSE`.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id` (see
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)).
  The references of a paper without a year are not in the table. Default
  `NULL`: the references are in `data`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

## Value

A `scientometrics_result` with two tables.

`get_results(x, "matches")` (also `as.data.frame(x)`) has one row per
appearance of a reference that points to another paper of the data:
`citing` and `cited` (the identifiers of the two papers); `reference`
(the text); `rule` (`"doi"` or `"title"`, the rule that matched it); and
`candidates` (the number of papers the reference matched; above 1 for a
tie).

`get_results(x, "matching")` has one row per rule of `by`, in order, and
one for the references no rule matched (`"none"`): `rule`; `references`
(appearances of references); `percent_references` (their share of all
appearances, summing to 100); `own_paper` (of them, those pointing only
to the paper that lists them, left out of the matches); and
`several_papers` (those matching more than one paper). A message gives
the same counts.

Raises `scientometrics_bad_input` for a bad `data`, `by`, `id`,
`strip_quotes` or `sep`, when the reference column is absent or holds no
reference, or when the identifiers are missing or repeated.

## Details

The rules are tried in the order of `by`; a reference matched by one
rule is not tried by the next.

- `"doi"`: the DOI written in the reference is the DOI of the paper
  (capitals, `https://doi.org/` and `doi:` overlooked). Scopus writes a
  DOI in few references, but where it is written it identifies the work.

- `"title"`: the rule of bibliometrix (`histNetwork()`): the first
  author of the reference has the family name of the first author of the
  paper, the year in brackets is the paper's year, and the whole title
  of the paper is in the text of the reference. A family name is
  compared by its first word, as bibliometrix compares it
  (`VAN DER BERG` is `VAN`), read from the name as it is written: the
  first piece of the reference before a comma; on the paper,
  `Family, Given`, `Given Family`, or a name in capitals with up to four
  initials at its end (`JOAQUIN JJB`, as bibliometrix writes it), a `JR`
  at the end set aside.

Five choices differ from bibliometrix, each toward a match that is
right:

- Accents are folded (`KONIG J.` is `KONIG J` with its accent, which
  bibliometrix misses), and a hyphen also ends the first word of a
  family name (`DE-BOER H.` is `DE BOER H`).

- The title must be in the reference as whole words (bibliometrix
  accepts `PANDEMIC` inside `PANDEMICPROSPECTS`).

- The title must lie in the title part of the reference: after its
  authors (as
  [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
  reads them) and before its first number (a volume, pages, a year), so
  a paper whose title is the cited author's name is not matched by the
  name. There it must be the reference's title, not a phrase inside a
  longer one: its words must be at least half the words of the piece it
  lies in, at one of the places it lies in (a piece ends at a comma, a
  stop or a bracket; a colon or a question mark does not end one).
  `Attention` is not the title of
  `Smith J., Attention in classrooms, J X, (2001)` (one word of three),
  nor `Learning analytics` that of
  `Social learning analytics: Navigating the changing settings of higher education`
  (two of ten). The title is read as written first; only a reference
  that then matches no paper is read again without the words a database
  writes around a title: a year before it (`2001 Attention`) and
  `Conference Paper`, `Conference or Workshop Item`, `Journal Article`,
  `Book Chapter` or `Authors` after it (so `Supporting Authors` is the
  title of `Smith J., Supporting Authors, J X, 1, (2001)`). Other words
  around a title lower the share; a reference buried in them can be
  missed.

- DOIs are compared as whole tokens, a `;` inside one included
  (`10.1234/j;alpha` is not `10.1234/j;beta`), both by the rule `"doi"`
  and as a guard of the title rule: a reference that states a DOI other
  than the paper's is another work, whatever its title. A DOI of the old
  Wiley form cut at its `;` by the list (`...3.0.CO` for
  `...3.0.CO;2-O`) names the paper whose DOI continues it, when exactly
  one paper's does.

- Of several papers a reference matches by title, it points to the one
  whose title is a whole piece of the title part (all its words); then
  to the one whose title comes first in it, as a title comes before a
  source (`Smith J., Attention, Journal Studies, 1, (2001)` is
  `Attention`, in a source called `Journal Studies`); then to the one
  whose title has most words
  (`Kim J., Learning analytics dashboards in schools, J Z, (2010)` holds
  `Learning analytics dashboards`, three words of five). Papers left
  level (two records of one work, two works with one title) each keep
  it, as in bibliometrix, and it is counted in `several_papers` and in
  the message;
  [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md)
  leaves such a reference out of its citation graph.

Text is compared in capitals, every sign a space. A reference matched by
DOI that names two papers (two records with one DOI) points to each. A
reference that matches only its own paper is left out and counted in
`own_paper`. Nothing else is left out, and nothing is merged: run
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
first to make the spellings of a work one.

## Known limits

- Two papers by one first author and year with one title (`Attention`
  and `Attention`) both receive a reference to that title: the matches
  name both, with `candidates = 2`, and the reference is counted in
  `several_papers`.

- A reference glued to the one before it by the database (two references
  in one piece, the first with its numbers) is matched only by the title
  of the first: the title of the second lies after a number.

- With `sep = ";"` a DOI holding `;` is cut by the list itself, so a
  reference to `10.1234/j;beta` reads as `10.1234/j` and names a paper
  whose DOI is `10.1234/j;alpha` when it is the only one so continued:
  the conflict is no longer in the text.

## References

Garfield, E. (2004). Historiographic mapping of knowledge domains
literature. *Journal of Information Science*, 30(2), 119-145.
[doi:10.1177/0165551504042802](https://doi.org/10.1177/0165551504042802)

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Olensky, M., Schmidt, M., & van Eck, N. J. (2016). Evaluation of the
citation matching algorithms of CWTS and iFQ in comparison to the Web of
Science. *Journal of the Association for Information Science and
Technology*, 67(10), 2550-2564.
[doi:10.1002/asi.23590](https://doi.org/10.1002/asi.23590)

## See also

[`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md)
and
[`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md),
built on these links;
[`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md);
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
to make the spellings of a work one first.

## Examples

``` r
papers <- data.frame(
  SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
  AU = c("KIM J", "LEE A;KIM J", "CHO M"),
  TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
  PY = c(2018, 2020, 2021),
  DI = c("10.1000/a1", "10.1000/b2", NA),
  CR = c("SMITH J., OLD WORK, (2001)",
         "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
         paste("KIM J., LEARNING NETWORKS, J A, (2018)",
               "LEE A., KIM J., MAPS, DOI 10.1000/B2, (2020)", sep = "; "))
)
# Papers 2 and 3 cite paper 1 by its title; paper 3 cites paper 2 by its DOI.
links <- reference_match(papers)
#> reference_match: 3 of 4 references (75.0%) point to a paper of the data: 1 by doi, 2 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 3 citations between papers
links
#> References that point to a paper of the data: 3 of 4
#>            citing            cited                                    reference
#>  LEE A, 2020, J B KIM J, 2018, J A   KIM J., LEARNING NETWORKS, J. A, 3, (2018)
#>  CHO M, 2021, J C KIM J, 2018, J A       KIM J., LEARNING NETWORKS, J A, (2018)
#>  CHO M, 2021, J C LEE A, 2020, J B LEE A., KIM J., MAPS, DOI 10.1000/B2, (2020)
#>   rule candidates
#>  title          1
#>  title          1
#>    doi          1
#> 
#> matching:
#>   rule references percent_references own_paper several_papers
#>    doi          1                 25         0              0
#>  title          2                 50         0              0
#>   none          1                 25         0              0
get_results(links, "matching")
#>   rule references percent_references own_paper several_papers
#>    doi          1                 25         0              0
#>  title          2                 50         0              0
#>   none          1                 25         0              0
# Without the DOI rule, paper 3's citation of paper 2 is lost.
reference_match(papers, by = "title")
#> reference_match: 2 of 4 references (50.0%) point to a paper of the data: 2 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 2 citations between papers
#> References that point to a paper of the data: 2 of 4
#>            citing            cited                                  reference
#>  LEE A, 2020, J B KIM J, 2018, J A KIM J., LEARNING NETWORKS, J. A, 3, (2018)
#>  CHO M, 2021, J C KIM J, 2018, J A     KIM J., LEARNING NETWORKS, J A, (2018)
#>   rule candidates
#>  title          1
#>  title          1
#> 
#> matching:
#>   rule references percent_references own_paper several_papers
#>  title          2                 50         0              0
#>   none          2                 50         0              0
```
