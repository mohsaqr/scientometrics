# Select the most locally cited papers and the citations among them, laid out in time

`citation_historiograph()` keeps the `n` works most cited by the papers
of the data and lists the citations they receive, each with the years of
the citing and the cited work. Laid out by year, these works and links
form the historiograph of a field (Garfield, 2004; Garfield, Pudovkin &
Istomin, 2003): which works the later papers of the collection build on,
and in what order. It returns what
[`bibliometrix::histNetwork()`](https://rdrr.io/pkg/bibliometrix/man/histNetwork.html)
and `histPlot()` show (Aria & Cuccurullo, 2017). The tables are built by
[`bibnets::historiograph()`](https://rdrr.io/pkg/bibnets/man/historiograph.html),
on the links that
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
finds.

## Usage

``` r
citation_historiograph(
  data,
  n = 20,
  min_lcs = 1,
  references = "references",
  sep = ";",
  strip_quotes = TRUE,
  id = NULL,
  by = c("doi", "title"),
  span = NULL,
  outside = TRUE,
  cited_span = NULL,
  fetch = FALSE,
  key = NULL,
  plot = FALSE,
  cited = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A data frame of papers, one row per paper, with the cited references
  and the publication years (`PY`), and for the matching the first
  authors (`AU`), titles (`TI`) and DOIs (`DI`).

- n:

  How many of the most locally cited works to keep: a whole number of 1
  or more, or `Inf` or `"all"` for every one. Default 20. Works without
  a year are not counted in `n` (see Details).

- min_lcs:

  The smallest local citation score of a work kept: one whole number of
  0 or more. Default 1, so papers no other paper of the data cites are
  left out; 0 keeps them too.

- references:

  The column of the cited references: one string, the name of any column
  of `data`. Default `"references"` (`CR` in a bibliometrix data frame).

- sep:

  The separator between the values of one cell. Default `";"`.

- strip_quotes:

  Whether quote characters at the two ends of each reference are
  removed, as bibnets does: `TRUE` (default) or `FALSE`.

- id:

  The column that identifies the papers in the result. Default `NULL`:
  the column `id` when the data has one, else `SR` (a bibliometrix data
  frame), else the row number. Its values must be present and distinct.

- by:

  The rules, in the order they are tried: `"doi"`, `"title"` or both,
  each once. Default `c("doi", "title")`. `by = "title"` is the rule of
  bibliometrix alone, with the differences of the details.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- outside:

  Whether the most cited works are kept whether or not they are papers
  of the data (`TRUE`, the default), or only the papers of the data
  (`FALSE`, the historiograph of Garfield). A field stands on works that
  a collection of its own journals cites and does not hold: with
  `outside = TRUE` they are in the figure, where the history begins.

- cited_span:

  With `outside = TRUE`, the first and the last year of publication of
  the works outside the data that are kept, as `c(2000, 2026)`; `NA`
  leaves an end open, so `c(NA, 2000)` keeps the works up to 2000.
  Default `NULL`: every year. One early classic sets the years of the
  figure far apart. A work outside the data without a year lies in no
  span and is left out when one is given; a paper of the data is never
  left out.

- fetch:

  With `outside = TRUE`, whether OpenAlex is asked what the works
  outside the data cite (`TRUE`), so that the citations between them are
  drawn. Default `FALSE`: only the citations by the papers of the data
  are known. For data read from OpenAlex, with the identifiers of the
  cited works in `references_raw` (see
  [`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)).
  A request that fails for a time (too many requests, a busy server, a
  dropped connection) is made again, up to five times. A request that
  still fails is not an empty reference list: the work is marked as not
  read in the column `references_read`, and a warning says how many
  works could not be read and why.

- key:

  With `fetch = TRUE`, an OpenAlex API key. Default `NULL`: the key
  stored by
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  when there is one.

- plot:

  Whether to draw the result as well: `FALSE` (the default), or `TRUE`
  for its figure. The result is returned either way.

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

A `scientometrics_result` with three tables; the first two are those of
[`bibnets::historiograph()`](https://rdrr.io/pkg/bibnets/man/historiograph.html).

`get_results(x, "historiograph")` (bibnets' `nodes`; also
`as.data.frame(x)`) has one row per work kept, most locally cited first:
`id` (the identifier of a paper of the data; `doi:`, `id:` or `work:`
and the identity of a work outside it, see Details) and `lcs`, `in_data`
(whether the work is a paper of the data), then those the data allows:
`gcs` (`TC`), `year` (`NA` when it is not known), `title`, `journal` and
`doi`. With `fetch = TRUE`, `references_read` says whether the
references of the work are known: `TRUE` for a paper of the data and for
a work whose reference list OpenAlex gave, `FALSE` for a work whose list
could not be read (the request failed, or the data holds no OpenAlex
identifier for it).

`get_results(x, "edges")` has one row per citation of a work kept:
`from` (the citing work), `to` (the cited work), `year_from` and
`year_to` (their years).

`get_results(x, "matching")` counts the references by matching rule, as
in
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).
`plot(x)` draws the works by year and the citations among them; the
works without a year are not drawn and are counted under the figure.

Raises `scientometrics_bad_input` for a bad `data`, `by`, `id`,
`references`, `strip_quotes`, `sep`, `n`, `min_lcs`, `outside`,
`cited_span`, `fetch` or `plot`, or when `PY` is absent, and
`scientometrics_missing_package` when bibnets is not installed.
`plot(x)` raises `scientometrics_bad_input` when no work kept has a
year. With `fetch = TRUE`, warns `scientometrics_openalex_failed` when
the reference list of a work could not be read.

## Details

**The links.** The references are matched to the papers as in
[`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md),
once, under the rules of `by` and with `strip_quotes` as given, and the
papers are handed to bibnets with, as references, the identifiers of the
works they cite, each once. `references`, `sep`, `strip_quotes` and `id`
say how the data is read. A paper does not cite itself: a reference of a
paper to itself gives no link, however it is written.

**Which work a reference is** (`outside = TRUE`). A reference matched to
a paper of the data is that paper. A reference that fits two papers of
the data or more (two records of one work, two papers with one DOI) is
read as the paper whose identifier comes first when the identifiers are
sorted as text in code-point order, so the order of the rows does not
decide; a message counts these references. Any other reference is a work
outside the data, known by:

1.  its DOI, in lower case and without `https://doi.org/`, when it
    states one (`doi:10.1145/1118178.1118215`): references with one DOI
    are one work whatever pages they give;

2.  else its identifier, when the reference is an identifier (an
    OpenAlex work, `id:W2162700863`);

3.  else the key
    [`references()`](https://pak.dynasite.org/scientometrics/reference/references.md)
    uses, the first author, the year and the first page or the start of
    the title (`work:WING|2006|P33`). Two references with one such key
    and different DOIs are two works. A reference without a DOI is the
    work of the one DOI the references of its key state, when they state
    one and only one.

A reference that the rules of `by` did not match is still the paper of
the data when it is the same work, by the three steps above, as
references that were matched to one paper: a paper of the data is one
work in the result, never two. With a `by` that leaves out `"doi"`, a
reference that states the DOI or the identifier of a paper of the data
and is not matched to it is left out, and a message counts these
references: the rule asked for does not make it that paper, and it is no
other work.

**Which works are kept.** The works are ranked by their local citation
score (LCS), the number of papers of the data that cite them; those
below `min_lcs` are dropped. Works tied are taken in the order in which
the data first cites them (the papers of the data alone, with
`outside = FALSE`: in the order of the data), so reordering the rows can
change which of the works tied at the last place is kept. The score of a
work does not depend on whether its year, or the year of the papers
citing it, is known.

`min_lcs = 0` also keeps the papers of the data that no paper cites,
after the works that are cited, with `outside = TRUE` as with
`outside = FALSE`. A work outside the data is known only because a paper
cites it, so its score is 1 at the least.

**Works without a year.** A work whose year is not known cannot be set
on the axis of the years: it stays in the table with `year = NA` and is
not drawn. Such a work does not take the place of a work that can be
drawn: the table holds the ranking down to the `n`-th work with a year,
so the figure draws `n` works when the data has them, and the works
without a year that rank before the last of them are rows besides. When
fewer than `n` works have a year, the table holds the first `n` works of
the ranking and every work with a year. A message counts the works
without a year and the citations between two works kept that are not
drawn for it; the figure says the same under its axis.

As in bibnets, the cited work of a link is a work kept, but the citing
paper may be any paper of the data; the figure draws the links between
the works kept.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Garfield, E. (2004). Historiographic mapping of knowledge domains
literature. *Journal of Information Science*, 30(2), 119-145.
[doi:10.1177/0165551504042802](https://doi.org/10.1177/0165551504042802)

Garfield, E., Pudovkin, A. I., & Istomin, V. S. (2003). Why do we need
algorithmic historiography? *Journal of the American Society for
Information Science and Technology*, 54(5), 400-412.
[doi:10.1002/asi.10226](https://doi.org/10.1002/asi.10226)

## See also

[`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md)
for the scores of every paper and author,
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
for the links,
[`bibnets::historiograph()`](https://rdrr.io/pkg/bibnets/man/historiograph.html).

## Examples

``` r
papers <- data.frame(
  SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
  AU = c("KIM J", "LEE A;KIM J", "CHO M"),
  TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
  PY = c(2018, 2020, 2021),
  CR = c("SMITH J., OLD WORK, (2001)",
         "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
         paste("KIM J., LEARNING NETWORKS, J A, (2018)",
               "LEE A., KIM J., MAPS OF SCIENCE, J B, (2020)", sep = "; "))
)
# Papers 1 and 2 are cited; paper 3 cites both and is kept only as a citer.
# The works outside the data need a bibnets that reads them.
if (requireNamespace("bibnets", quietly = TRUE) &&
    "outside" %in% names(formals(bibnets::historiograph))) {
  history <- citation_historiograph(papers, n = 5)
  print(history)
  edges <- get_results(history, "edges")
  print(edges)
}
#> citation_historiograph: 3 of 4 references (75.0%) point to a paper of the data: 0 by doi, 3 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 3 citations between papers
#> citation_historiograph: 1 of the 3 works kept are outside the data; 2 citations join two of the works kept; what a work outside the data cites is not known without `fetch = TRUE`
#> Historiograph: 3 works cited by 1 paper of the data or more, 4 citations of them
#>                        id lcs in_data year             title
#>          KIM J, 2018, J A   2    TRUE 2018 LEARNING NETWORKS
#>  work:SMITH|2001|TOLDWORK   1   FALSE 2001              <NA>
#>          LEE A, 2020, J B   1    TRUE 2020   MAPS OF SCIENCE
#> 
#> edges:
#>              from                       to year_from year_to
#>  KIM J, 2018, J A work:SMITH|2001|TOLDWORK      2018    2001
#>  LEE A, 2020, J B         KIM J, 2018, J A      2020    2018
#>  CHO M, 2021, J C         KIM J, 2018, J A      2021    2018
#>  CHO M, 2021, J C         LEE A, 2020, J B      2021    2020
#> 
#> matching:
#>   rule references percent_references own_paper several_papers
#>    doi          0                  0         0              0
#>  title          3                 75         0              0
#>   none          1                 25         0              0
#>              from                       to year_from year_to
#>  KIM J, 2018, J A work:SMITH|2001|TOLDWORK      2018    2001
#>  LEE A, 2020, J B         KIM J, 2018, J A      2020    2018
#>  CHO M, 2021, J C         KIM J, 2018, J A      2021    2018
#>  CHO M, 2021, J C         LEE A, 2020, J B      2021    2020
```
