# Computational thinking in the venues of computing education research

A bibliography that ships with the package, for the examples and the
tutorials: the 760 papers with "computational thinking" in their title
or abstract that were published from 2007 to 2026 in the venues
dedicated to computing education research. It was taken from OpenAlex on
3 December 2026 and read by
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md);
the references were written out by
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md).
Every analysis of the package runs on it.

The venues are the ACM Technical Symposium on Computer Science Education
(SIGCSE), the ACM Conference on Innovation and Technology in Computer
Science Education (ITiCSE), the ACM Conference on International
Computing Education Research (ICER), Koli Calling, the Australasian
Computing Education Conference, the Workshop in Primary and Secondary
Computing Education, the ACM Global Computing Education Conference, ACM
Transactions on Computing Education, Computer Science Education,
Informatics in Education and the International Journal of Computer
Science Education in Schools. Of the papers, 559 are conference papers,
191 articles and 10 reviews; editorials, abstracts of talks and the
front matter of proceedings were left out.

The data is what OpenAlex holds, and is not perfect: a paper may lack an
abstract or a reference list, a name may be written in two ways, and the
keywords are those OpenAlex assigns, not those of the authors. It is a
set to learn on and to test with, not a census of the field.

## Usage

``` r
computational_thinking
```

## Format

A tidy bibliography
([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)):
a data frame with 760 rows, one per paper, and 37 columns. The ones the
analyses read are:

- id:

  The number of the paper in the data.

- title, abstract:

  The title and the abstract.

- year, publication_date:

  The year and the date of publication.

- journal, issn:

  The venue and its ISSN.

- type:

  `"article"`, `"conference-paper"` or `"review"`.

- authors:

  The authors, full names, separated by `"; "`.

- author_ids, orcids:

  The OpenAlex identifier and the ORCID of each author, in the order of
  the authors.

- corresponding_authors:

  The authors OpenAlex flags as corresponding.

- institutions, addresses:

  The institutions of the paper, each once, and the addresses as
  written.

- author_institutions:

  The institutions of each author, in the order of the authors,
  `"A | B"` for an author at two.

- country, country_codes:

  The country of each author, in the order of the authors, by name and
  by two-letter code.

- corresponding_country:

  The country of the corresponding author, or of the first author who
  has one.

- keywords, topics:

  The keywords and the topics OpenAlex assigns to the paper.

- references:

  The cited works, each written as first author, year, source, volume,
  page and DOI.

- references_raw:

  The cited works as OpenAlex identifiers.

- cited_by_count:

  The citations OpenAlex counted on the day the data was taken.

- doi, source_id:

  The DOI and the OpenAlex identifier of the paper.

- open_access, language, funding_details:

  The open-access status, the language and the funders.

## Source

OpenAlex (<https://openalex.org>), whose data is dedicated to the public
domain (CC0). The script that builds the data is
`data-raw/computational_thinking.R` in the source of the package.

## Examples

``` r
overview <- field(computational_thinking, analysis = "descriptives")
overview
#> 760 papers, 2007 to 2026
#> 
#> Corpus
#>   Papers                                                   760
#>   First year                                              2007
#>   Last year                                               2026
#>   Years with papers                                         19
#>   Median year                                             2021
#>   Peak year                                               2021
#>   Papers in the peak year                                   72  9.5%
#>   Sources                                                   11
#>   Type: Conference-paper                                   559  73.6%
#>   Type: Article                                            191  25.1%
#>   Type: Review                                              10  1.3%
#> 
#> Growth
#>   Papers per year, median                                   33
#>   Papers per year, mean                                     38
#>   Growth per year, % (95% CI 8.3 to 15.9)                12.05
#>   Doubling time, years (95% CI 4.7 to 8.7)                6.09
#> 
#> Authors
#>   Authors                                                1,756
#>   Authors per paper, mean                                 3.56
#>   Authors per paper, median                                  3
#>   Largest team                                              17
#>   Single-authored papers                                   123  16.2%
#>   Authors with one paper                                 1,361  77.5%
#> 
#> Collaboration
#>   Countries (of all authors)                                56
#>   Papers with a country                                    751  98.8%
#>   Papers with authors in several countries                  76  10.1%
#>   Institutions                                             516
#> 
#> Content
#>   Author keywords                                        2,286
#>   Author keywords per paper that has them, mean           8.03
#>   Papers without author keywords                             0  0.0%
#> 
#> Citations
#>   Citations                                             22,091
#>   Citations per paper, mean                              29.07
#>   Citations per paper, median                                9
#>   Citations per paper per year since publication, mean    3.61
#>   Uncited papers                                           108  14.2%
#>   h-index of the corpus                                     72
#>   Citations of the most cited 10% of papers             13,112  59.4%
#> 
#> References
#>   Cited references, distinct as written                 10,090
#>   Papers without references                                 15  2.0%
#> 
#> Completeness
#>   Papers with authors                                      760  100.0%
#>   Papers with a year                                       760  100.0%
#>   Papers with a source                                     760  100.0%
#>   Papers with a title                                      760  100.0%
#>   Papers with an abstract                                  753  99.1%
#>   Papers with author keywords                              760  100.0%
#>   Papers with addresses                                    759  99.9%
#>   Papers with a DOI                                        757  99.6%
#>   Papers with references                                   745  98.0%
#>   Papers with a citation count                             760  100.0%
cited <- references(computational_thinking, analysis = "ranking", n = 5)
#> reference_ranking: 15 of 760 papers have no references
#> reference_ranking: 1 pieces name no work (no comma or no word), such as "Kieran C" (1 appearances), left out
cited
#> Most cited references: 5 of 10,089, in the references of 745 papers
#>  rank                                                    reference first_author
#>     1 Wing JM, 2006, Communications of the ACM, V49, P33, DOI 1...     WING J M
#>     2 Grover S, 2013, Educational Researcher, V42, P38, DOI 10....     GROVER S
#>     3 Barr V, 2011, ACM Inroads, V2, P48, DOI 10.1145/1929887.1...       BARR V
#>     4 Shute VJ, 2017, Educational Research Review, V22, P142, D...    SHUTE V J
#>     5                                              Papert SA, 1980   PAPERT S A
#>  year                          doi citations papers percent_papers
#>  2006      10.1145/1118178.1118215       339    339          45.50
#>  2013     10.3102/0013189X12463051       133    133          17.85
#>  2011      10.1145/1929887.1929905       106    106          14.23
#>  2017 10.1016/J.EDUREV.2017.09.003        90     90          12.08
#>  1980                         <NA>        89     89          11.95
```
