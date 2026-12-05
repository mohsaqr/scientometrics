# Measure whether later papers cite a paper in place of the works it cites

`citation_disruption()` gives each paper of a corpus a disruption score
from -1 to 1. It asks whether the papers that later cite a paper cite it
in place of the works it cites (the paper disrupted them: near 1) or
together with them (it consolidated them: near -1). The citers, the
paper and its references are all read from the corpus, so the score is
local to the corpus. A table by year gives the mean and median score of
each year.

## Usage

``` r
citation_disruption(
  data,
  window = 5,
  shared = 5,
  min_citations = 1,
  by = c("doi", "title"),
  identity = c("work", "text"),
  id = NULL,
  sep = ";",
  span = NULL,
  cores = 1,
  min_references = 1,
  shared_variant = c("threshold", "crossdi"),
  cited = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A data frame of papers, one row per paper: the cited references
  (`references` or `CR`), and for the rules the first authors (`AU`),
  years (`PY`), titles (`TI`) and DOIs (`DI`) of the papers. A rule
  whose columns are missing matches nothing.

- window:

  How many years after a paper its citers are counted: one whole number,
  1 or more. Default 5 (CD5, as Park et al., 2023). A longer window sees
  more citers and leaves fewer recent papers with a complete window.

- shared:

  The fewest references of the focal paper a citer must also cite to
  count as citing them, for `disruption_shared`: one whole number, 1 or
  more. Default 5 (DI5 with `shared_variant = "crossdi"`). It changes
  only `disruption_shared`.

- min_citations:

  The fewest papers citing a paper in the window for it to be given a
  disruption: one whole number, 0 or more. Default 1.

- by:

  The rules, in the order they are tried: `"doi"`, `"title"` or both,
  each once. Default `c("doi", "title")`. `by = "title"` is the rule of
  bibliometrix alone, with the differences of the details.

- identity:

  How a cited work outside the data is known: `"work"` (default), a key
  of its first author, year and first page, or `"text"`, the whole
  reference; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).

- id:

  The column that identifies the papers in the result. Default `NULL`:
  the column `id` when the data has one, else `SR` (a bibliometrix data
  frame), else the row number. Its values must be present and distinct.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- cores:

  How many processes read the references and count the papers: one whole
  number. Default 1. The result does not depend on it.

- min_references:

  The fewest distinct works a paper must cite for it to be given a
  disruption: one whole number, 1 or more. Default 1.

- shared_variant:

  Which DIl `disruption_shared` is: `"threshold"` (default), the
  threshold applied to every term, or `"crossdi"`, the CrossDI formula.
  See Details.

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

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with two tables, each read with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `get_results(x, "disruption")` (the main table): one row per paper
  with a year, in the order of the data. `paper` (its identifier, see
  `id`), `year`, `references` (the distinct works it cites, a reference
  to itself left out), `citations` (the papers of the corpus citing it
  in the window, `n_i + n_j`), `n_i` (citers of the paper that cite none
  of its references), `n_j` (citers of the paper that cite at least one
  of its references), `n_k` (papers of the window that cite at least one
  of its references and not the paper), `disruption`
  (`(n_i - n_j) / (n_i + n_j + n_k)`, from -1 to 1), `disruption_nok`
  (`(n_i - n_j) / (n_i + n_j)`, from -1 to 1), `disruption_shared` (DIl,
  see `shared_variant`) and `window_complete` (`TRUE` when every year of
  the window is in the data and holds papers with references). The three
  scores are `NA` under the floors `min_references` and `min_citations`
  and when their own denominator is 0.

- `get_results(x, "years")`: one row per year with papers. `year`,
  `papers`, `with_references` (of them, papers holding references),
  `scored` (papers with a `disruption`), `mean_disruption` and
  `median_disruption` (of the scored papers), `percent_disruptive` and
  `percent_consolidating` (percent of the scored papers with
  `disruption` above 0 and below 0), `mean_disruption_nok` and
  `window_complete` (`TRUE` when every paper of the year has a complete
  window).

`plot(x)` draws the mean and the median by year, for the years whose
window is complete.

Raises `scientometrics_bad_input` for a bad argument (`window`,
`shared`, `min_citations`, `min_references`, `cores`, `by`, `identity`,
`shared_variant`, `sep`, `span`); when the data has no `references` or
`year` column; when a year is not a whole number (infinite or
fractional); when no paper has both; when no reference names a cited
work; or when the identifiers of the papers are missing or repeated.

## Details

The score is the CD index of Funk and Owen-Smith (2017) with unit
weights, which Wu, Wang and Evans (2019) called D. For a focal paper of
year `t`, the citers are the papers of the corpus of years `t + 1` to
`t + window`. Of them, `n_i` cite the focal paper and none of its
references, `n_j` cite the focal paper and at least one of its
references, and `n_k` cite at least one of its references and not the
focal paper.

- `disruption` = `(n_i - n_j) / (n_i + n_j + n_k)`, the CD index (DI1).

- `disruption_nok` = `(n_i - n_j) / (n_i + n_j)`: the variant without
  `n_k` (Wu & Yan, 2019; DI1nok in Bornmann et al., 2020). `n_k` is
  often so large that `disruption` is near 0 for most papers.

- `disruption_shared`: a threshold variant of D, where a citer counts as
  citing the focal paper's references only when it cites at least
  `shared` of them, in one of two readings (`shared_variant`):

  - `"threshold"` (default, kept for compatibility): a local, symmetric
    measure that applies the threshold to every term alike. A citer of
    the focal paper sharing fewer than `shared` references counts in
    `n_i`; a citer of the references only counts in `n_k` when it shares
    at least `shared` of them. It is not DI5 as published.

  - `"crossdi"`: DIl as the sources describe it (Bornmann et al., 2020,
    published text and Fig. 1 of the author version, consider the focal
    citers that meet the coupling threshold; Leibel & Bornmann, 2024,
    describe the weakly coupled ones as excluded): \\((N_F - N_B^{(l)})
    / (N_F + N_B^{(l)} + N_R)\\), as the CrossDI data set writes DI5 (Xu
    et al., 2025, equation 3): `n_i` and `n_k` as in `disruption`, `n_j`
    only the citers sharing at least `shared` references; a citer of the
    focal paper sharing from 1 to `shared - 1` references is left out of
    every term.

  With `shared = 1` both are `disruption`. On a paper F (2000) with
  citers I (cites F alone), J1 (F and A) and J2 (F, A and B), and K1 (A)
  and K2 (A and B), `shared = 2` gives 0.25 under `"threshold"`,
  `(2 - 1) / (2 + 1 + 1)`, and 0 under `"crossdi"`,
  `(1 - 1) / (1 + 1 + 2)`.

Each ratio is `NA` when its own denominator is 0: a paper with no citer
of either kind (`n_i + n_j + n_k = 0`) has no `disruption`, a paper with
no citer of its own (`n_i + n_j = 0`) no `disruption_nok`, even when
citers of its references (`n_k > 0`) give it a `disruption` of 0; and
`disruption_shared` is `NA` when none of its terms has a citer. All
three are `NA` for a paper under the `min_references` or `min_citations`
floor (below).

The citation graph is that of Funk and Owen-Smith: a reference that
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
matches to one paper of the data (`by`) is a citation of that paper,
whether the paper is the focal paper or one of its references. A
reference matching several papers equally well names one of them, not
all: it is read as a work outside the data. Any other reference is a
citation of a work outside the data, known by its key
([`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
`identity`). A reference in another spelling of a work that is matched
to one paper (the same key) is a citation of that paper too, so the
graph does not depend on which spelling a paper wrote first; a spelling
that states a DOI other than the paper's stays a work outside the data,
even in a paper whose other spelling of that key is matched; a key whose
spellings are matched to several papers is a citation of a paper only
where the reference itself is matched. A paper of the data cited only in
spellings the matching misses is counted apart from it. A citer of the
same year as the focal paper is not counted: with years alone, which
came first cannot be told. Funk's `cdindex` does the same when its times
are years (it counts only citers stamped later than the focal paper).
Years must be whole numbers; an infinite or fractional year is refused.

Choices that change the values, stated rather than hidden:

- A paper without references has no `disruption` (`NA`), not 1: Holst et
  al. (2026) show that such papers produce most of the values of 1. Its
  `citations` are still counted.

- A paper's reference to itself (a data error: a reference that
  [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
  matches to the paper that holds it, in any spelling, written by that
  paper alone or by others too) is not one of its references. Kept, it
  would make every citer of the paper cite one of its references, and
  the paper a consolidator.

- A paper cited by fewer than `min_citations` papers in the window, or
  holding fewer than `min_references` cited works, has no `disruption`:
  with no citer of the paper the formula gives 0 when its references
  have citers, which says nothing. Leibel and Bornmann (2024) report
  that studies now use at least 10 citations and 10 references.

- Only citers inside the corpus are seen. A corpus of a few journals
  sees only the citers published in them: citers in other journals are
  missing from all three counts, and the direction of the bias is not
  known. Whole-science values for the same papers (SciSciNet, OpenAlex)
  can be joined by DOI to measure it.

- A year between the first and the last of the data that has no paper
  holding references (Scopus has such gaps), or no paper at all, gives
  no citers: the papers of the years before it have fewer citers in
  view. Such years are named in a message, and the `years` table shows
  `with_references` for every year with papers. A year with no paper is
  read as a gap in the data, not as a year in which the field published
  nothing.

- `window_complete` is `FALSE` for a paper whose window runs past the
  last year of the corpus or holds such a year: fewer citers can be
  seen. The figure leaves such years out.

## Known limits

The graph inherits the limits of
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
and of the reading of references
([`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md),
"Known limits"): a reference matching two papers with one title
(`Smith J., Attention, J X, 1, (2001)` for two papers titled
`Attention`) is read as a work outside the data, so neither paper is
cited by it; a reference glued by the database to the one before it is
matched only by the title of the first; and an author-shaped title alone
before a reference (`Plan A.; Lee A., Work, J, 1, (2001)`) is joined to
it, which changes the key of that work.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Bornmann, L., Devarakonda, S., Tekles, A., & Chacko, G. (2020). Are
disruption index indicators convergently valid? The comparison of
several indicator variants with assessments by peers. *Quantitative
Science Studies*, 1(3), 1242-1259.
[doi:10.1162/qss_a_00068](https://doi.org/10.1162/qss_a_00068)

Funk, R. J., & Owen-Smith, J. (2017). A dynamic network measure of
technological change. *Management Science*, 63(3), 791-817.
[doi:10.1287/mnsc.2015.2366](https://doi.org/10.1287/mnsc.2015.2366)

Holst, V., Algaba, A., Tori, F., Wenmackers, S., & Ginis, V. (2026).
Dataset artefacts can partially drive the measured decline in
disruption. *Nature*, 656(8127), E7-E13.
[doi:10.1038/s41586-026-10787-y](https://doi.org/10.1038/s41586-026-10787-y)

Leibel, C., & Bornmann, L. (2024). What do we know about the disruption
index in scientometrics? An overview of the literature.
*Scientometrics*, 129(1), 601-639.
[doi:10.1007/s11192-023-04873-5](https://doi.org/10.1007/s11192-023-04873-5)

Park, M., Leahey, E., & Funk, R. J. (2023). Papers and patents are
becoming less disruptive over time. *Nature*, 613(7942), 138-144.
[doi:10.1038/s41586-022-05543-x](https://doi.org/10.1038/s41586-022-05543-x)

Wu, L., Wang, D., & Evans, J. A. (2019). Large teams develop and small
teams disrupt science and technology. *Nature*, 566(7744), 378-382.
[doi:10.1038/s41586-019-0941-9](https://doi.org/10.1038/s41586-019-0941-9)

Wu, Q., & Yan, Z. (2019). Solo citations, duet citations, and prelude
citations: New measures of the disruption of academic papers. *arXiv*.
[doi:10.48550/arXiv.1905.03461](https://doi.org/10.48550/arXiv.1905.03461)

Xu, S., Wang, C., An, X., & Liu, J. (2025). CrossDI: A comprehensive
dataset crossing three databases for calculating disruption index.
*Scientific Data*, 12, 1974.
[doi:10.1038/s41597-025-06232-w](https://doi.org/10.1038/s41597-025-06232-w)

## See also

[`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md)
for unusual combinations of cited sources;
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
and
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
for the citation graph.

## Examples

``` r
# Paper F (2000) cites A. Two later papers cite F alone (n_i = 2), one
# cites F and A (n_j = 1), one cites A alone (n_k = 1): D = (2 - 1) / 4.
f_ref <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
a_ref <- "Smith A., Old work, J X, 1, pp. 1-9, (1990)"
papers <- data.frame(
  id = c("F", "P1", "P2", "P3", "P4"),
  authors = c("Focal A.", "One B.", "Two C.", "Three D.", "Four E."),
  title = c("A focal study", "One", "Two", "Three", "Four"),
  year = c(2000, 2001, 2002, 2003, 2004),
  references = c(a_ref, f_ref, f_ref, paste(f_ref, a_ref, sep = "; "), a_ref)
)
result <- citation_disruption(papers, shared = 1)
#> disruption_index: 3 of 6 references (50.0%) point to a paper of the data: 0 by doi, 3 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 3 citations between papers
#> disruption_index: 5 papers with a year, 5 with references, 1 with a disruption (at least 1 references and 1 citations in 5 years); 0 of them with a complete window (up to 1999)
get_results(result, "disruption")
#>  paper year references citations n_i n_j n_k disruption disruption_nok
#>      F 2000          1         3   2   1   1       0.25      0.3333333
#>     P1 2001          1         0   0   0   2         NA             NA
#>     P2 2002          1         0   0   0   1         NA             NA
#>     P3 2003          2         0   0   0   1         NA             NA
#>     P4 2004          1         0   0   0   0         NA             NA
#>  disruption_shared window_complete
#>               0.25           FALSE
#>                 NA           FALSE
#>                 NA           FALSE
#>                 NA           FALSE
#>                 NA           FALSE
get_results(result, "years")
#>  year papers with_references scored mean_disruption median_disruption
#>  2000      1               1      1            0.25              0.25
#>  2001      1               1      0              NA                NA
#>  2002      1               1      0              NA                NA
#>  2003      1               1      0              NA                NA
#>  2004      1               1      0              NA                NA
#>  percent_disruptive percent_consolidating mean_disruption_nok window_complete
#>                 100                     0           0.3333333           FALSE
#>                  NA                    NA                  NA           FALSE
#>                  NA                    NA                  NA           FALSE
#>                  NA                    NA                  NA           FALSE
#>                  NA                    NA                  NA           FALSE
```
