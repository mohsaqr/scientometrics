# Match cited references to the papers of a corpus

`reference_match()` identifies the cited references that refer to papers
of the corpus, by DOI and by first author, year and title. The matches
are the citations within the corpus used by
[`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md),
[`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)
and
[`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md).

The matching of references to records contains errors in all databases.
The table `matching` gives the number of references matched by each
rule.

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

  A bibliography, one row per paper, with the cited references
  (`references` or `CR`) and the fields compared: DOI (`DI`), first
  author (`AU`), year (`PY`) and title (`TI`); for references without a
  title also source, volume and pages. A rule without its fields matches
  no reference.

- by:

  Matching rules in the order of application: `"doi"`, `"title"` or
  both. Default `c("doi", "title")`.

- id:

  Column of paper identifiers in the result, with unique values. Default
  `NULL`: `id`, `SR` or the row number, the first available.

- strip_quotes:

  Whether to remove quotation marks at both ends of a reference. Default
  `TRUE`.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- cited:

  Cited references stored apart from the papers: a table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  created with `id` and matched to the column `id` of `data`, which then
  contains no references. The table excludes papers without a year and
  contains a work repeated in one paper once. Default `NULL`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

## Value

A `scientometrics_result` with two tables.

`get_results(x, "matches")`, one row per reference and matched paper:

- `citing`, `cited`: identifiers of the citing and the cited paper;

- `reference`: text of the reference;

- `rule`: `"doi"` or `"title"`;

- `candidates`: number of papers matched by the reference.

`get_results(x, "matching")`, one row per rule, and `"none"` for
references without a match:

- `rule`: matching rule;

- `references`, `percent_references`: number and percentage of
  references;

- `own_paper`: number of references that match only the citing paper;

- `several_papers`: number of references that match several papers.

## Matching rules

The rules are applied in the order of `by`. A reference matched by one
rule is not compared by the next.

- `"doi"`: the DOI in the reference equals the DOI of the paper. A
  reference that consists of an OpenAlex, Lens or Dimensions identifier,
  or states a PubMed ID, is matched by that identifier.

- `"title"`: the first author, the year and the title agree. Family
  names are compared by their first word, without accents. The title of
  the paper must occur as whole words between the authors and the first
  number of the reference, with at least half of the words of the part
  of the text that contains it. Parts end at commas, full stops and
  brackets. `Attention` is therefore not the title of
  `Smith J., Attention in classrooms, J X, (2001)`.

- References without a title (Web of Science) are matched under
  `"title"` by year, source, first page or article number, and first
  author. The volume replaces a missing page. A conflicting volume or
  page excludes the match.

A reference with a DOI different from that of the paper is never matched
by title. The title rule follows
[`bibliometrix::histNetwork()`](https://rdrr.io/pkg/bibliometrix/man/histNetwork.html),
which distinguishes accented letters, accepts a title inside a word or a
longer title, and does not compare DOIs.

## Ties

When the titles of several papers occur in a reference, a title that is
a complete part of the text has priority, followed by the first title in
the text and the title with the most words. Papers that remain tied,
such as two records of one work, all receive the reference. `candidates`
and `several_papers` report these references, and
[`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md)
excludes them.

## Assumptions

- References that match only the citing paper are excluded and counted
  in `own_paper`.

- Two references in one entry of the list are matched by the first title
  only.

- With `sep = ";"`, a DOI that contains ";" is truncated. The truncated
  DOI is matched when exactly one paper has a DOI that continues it,
  which can be the wrong paper.

- Additional words next to a title can prevent a match. Common additions
  of databases, such as `Conference Paper`, are ignored when the text as
  written has no match.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column of
  references; no reference; missing or repeated identifiers.

- Message: numbers of references by rule.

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
