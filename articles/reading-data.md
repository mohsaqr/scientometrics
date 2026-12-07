# Reading and preparing bibliographic data

Databases record author names, keywords and cited works in several
spellings, and one paper can be recorded more than once. Bibliometric
counts depend on the treatment of these variants. This chapter describes
import, missing values, duplicate records, and the unification of
authors, keywords and references.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Scientometric studies of research fields cover computing education
research (Apiola et al., 2022) and game concepts in digital learning
(Schöbel et al., 2021).

## Import of database exports

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
reads the exports of eight databases and detects the format of each
file.

\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.csv"``)``       ``# Scopus`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.txt"``)``    ``# Web of Science`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"openalex.csv"``)``     ``# OpenAlex`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"exports"``)``          ``# folder of exports`

[`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)
lists the supported formats. The column `references` states the form of
the cited references, the basis of citation and co-citation analyses.

\
`formats`` ``<-`` `[`data_formats`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)`(``)`\
`formats`\
`#>              format         database                                                  export`\
`#> 1        scopus_csv           Scopus                                                     CSV`\
`#> 2     scopus_bibtex           Scopus                                                  BibTeX`\
`#> 3        scopus_ris           Scopus                                                     RIS`\
`#> 4     wos_plaintext   Web of Science                            Plain text file (field tags)`\
`#> 5           wos_tab   Web of Science                                      Tab delimited file`\
`#> 6         wos_excel   Web of Science                                                   Excel`\
`#> 7        wos_bibtex   Web of Science                                                  BibTeX`\
`#> 8           wos_ris   Web of Science                          RIS (other reference software)`\
`#> 9    dimensions_csv       Dimensions                 CSV (also the bibliometric mapping CSV)`\
`#> 10 dimensions_excel       Dimensions                                                   Excel`\
`#> 11         lens_csv             Lens                                                     CSV`\
`#> 12         lens_ris             Lens                                                     RIS`\
`#> 13      lens_bibtex             Lens                                                  BibTeX`\
`#> 14     openalex_csv         OpenAlex                                    CSV (the web export)`\
`#> 15    openalex_json         OpenAlex JSON (the API's works, a page of results or JSON lines)`\
`#> 16   pubmed_medline           PubMed  PubMed / MEDLINE format (.nbib, .txt); also ERIC .nbib`\
`#> 17       pubmed_xml           PubMed                          XML (efetch, PubmedArticleSet)`\
`#> 18         cochrane Cochrane Library                                    Plain text (CENTRAL)`\
`#> 19    crossref_json         Crossref                             JSON (the REST API's works)`\
`#> 20           bibtex              any                              BibTeX of any other source`\
`#> 21              ris              any                                 RIS of any other source`\
`#> 22          generic              any                    a table of named columns, by bibnets`\
`#>                   references`\
`#> 1                       text`\
`#> 2                       text`\
`#> 3                       text`\
`#> 4                       text`\
`#> 5                       text`\
`#> 6                       none`\
`#> 7                       text`\
`#> 8                       none`\
`#> 9            text, rewritten`\
`#> 10           text, rewritten`\
`#> 11               identifiers`\
`#> 12                      none`\
`#> 13                      none`\
`#> 14 identifiers when exported`\
`#> 15               identifiers`\
`#> 16                      none`\
`#> 17                      text`\
`#> 18                      none`\
`#> 19           text, rewritten`\
`#> 20                as written`\
`#> 21                as written`\
`#> 22                as written`

Ten formats contain cited references as text, three contain identifiers
of the cited works, six contain no references, and the three general
formats keep references as written. References are present only when
selected at export.

### References in OpenAlex exports

OpenAlex (Priem et al., 2022) exports identify cited works by codes such
as `W2339183141`.
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)
retrieves the author, year and source of each cited work from OpenAlex.
The function requires an internet connection.

\
`papers`` ``<-`` `[`reference_resolve`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)`(``papers``)`

## Data

The analyses below use `computational_thinking`, a corpus of 760 papers
from OpenAlex included in the package and described in [The development
of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Missing values

[`data_completeness()`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md)
counts the papers without a value in each field.

\
`missing_values`` ``<-`` `[`data_completeness`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md)`(``ct``)`\
`key_fields`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``missing_values``, table ``=`` ``"key_fields"``)`\
`key_fields`

| tag | field | description | missing | percent_missing | rating |
|:---|:---|:---|---:|---:|:---|
| AU | authors | Author | 0 | 0 | Excellent |
| DT | type | Document Type | 0 | 0 | Excellent |
| SO | journal | Journal | 0 | 0 | Excellent |
| DE | keywords | Keywords | 0 | 0 | Excellent |
| LA | language | Language | 0 | 0 | Excellent |
| PY | year | Publication Year | 0 | 0 | Excellent |
| TI | title | Title | 0 | 0 | Excellent |
| TC | cited_by_count | Total Citation | 0 | 0 | Excellent |
| C1 | addresses | Affiliation | 1 | 0.132 | Good |
| DI | doi | DOI | 3 | 0.395 | Good |
| AB | abstract | Abstract | 7 | 0.921 | Good |
| CR | references | Cited References | 15 | 1.97 | Good |
| RP | correspondence | Corresponding Author | 760 | 100 | Completely missing |
| ID | keywords_plus | Keywords Plus | 760 | 100 | Completely missing |
| WC | WC | Science Categories | 760 | 100 | Completely missing |

Cited references are missing in 15 papers (2.0%), abstracts in 7, DOIs
in 3 and affiliations in 1. OpenAlex does not supply the last three
fields. The other fields are complete.

## Combination of databases

[`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)
combines the exports of several databases. The column `origin` records
the database of each paper.

\
`scopus`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.csv"``)`\
`wos`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.txt"``)`\
`papers`` ``<-`` `[`data_merge`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)`(``scopus``, ``wos``)`

## Duplicate records

A paper indexed in two databases occurs twice in the combined corpus.
[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
removes records with the same DOI, and records with the same title and
year. The most complete record is retained.

\
`unique_papers`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``ct``, output ``=`` ``"data"``)`\
`#> data_deduplicate: 0 of 760 records removed (0.0%; doi: 0, title_year: 0); 760 papers remain`

`computational_thinking` contains no duplicate records.

## Publication years

An incomplete final year can produce an artificial decline in a time
series.
[`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)
keeps the years in `include` and removes the years in `exclude`.

\
`ct_years`` ``<-`` `[`data_filter`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)`(``ct``, include ``=`` ``2010``:``2025``)`\
`#> data_filter: 678 of 760 papers kept (89.2%), 2010-2025; left out: 2007 (3), 2009 (8), 2026 (71)`

The years 2010 to 2025 contain 678 of the 760 papers (89.2%). Selection
by words is described in [Subsetting a
corpus](https://pak.dynasite.org/scientometrics/articles/subsetting.md).

## Author names

[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
gives each author a single spelling. Names that differ in capitals,
spacing or accents are merged, as are names with the same author
identifier. The original names are kept in `authors_original`.

\
`named`` ``<-`` `[`author_clean`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)`(``ct``, decisions ``=`` ``"authors.csv"``)`

The 1,756 names of the corpus are unchanged, because OpenAlex writes one
name per author identifier. `decisions` writes similar names to a
spreadsheet for manual review. The sheet contains four pairs:

    #>               from               to                                             kind similarity
    #> 1            Simon          - Simon hyphens, initials, word_order, fingerprint, edit      1.000
    #> 2       KyuHan Koh      Kyu Han Koh                                fingerprint, edit      0.909
    #> 3      Wendy Smith       Andy Smith                                         spelling      0.818
    #> 4 GULBAHAR Yasemin Yasemin Gulbahar                                       word_order      0.000
    #>   papers papers_to shared_coauthors merge
    #> 1      1         1                1    NA
    #> 2      1         9                1    NA
    #> 3      1         5                0    NA
    #> 4      1         3                0    NA

`KyuHan Koh` and `Kyu Han Koh` share a co-author, evidence for a single
person. `Wendy Smith` and `Andy Smith` share no co-author. A pair with
“yes” in the column `merge` is replaced by
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md).

\
`renamed`` ``<-`` `[`data_replace`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)`(``ct``, column ``=`` ``"authors"``, replace ``=`` ``"authors.csv"``)`

## Keywords

[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
gives each keyword a single spelling, in capitals. `include` adds
differences to merge, and `remove` excludes keywords such as the search
term of the corpus.

\
`keyworded`` ``<-`` `[`keyword_clean`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"plurals"``, ``"hyphens"``, ``"punctuation"``)``,`\
`                           remove ``=`` ``"computational thinking"``, decisions ``=`` ``"keywords.csv"``)`

Plurals, hyphens and punctuation reduce the 2,286 keywords to 2,285. The
search term is removed from 731 papers. The sheet contains nine pairs of
similar keywords:

    #>                              from                               to     kind similarity papers
    #> 1             IN-SERVICE TEACHERS             PRE-SERVICE TEACHERS spelling      0.850     12
    #> 2 K-12 COMPUTER SCIENCE EDUCATION       COMPUTER SCIENCE EDUCATION spelling      0.839     26
    #> 3        K-12 COMPUTING EDUCATION              COMPUTING EDUCATION spelling      0.792     18
    #> 4          PROGRAMMING EXPERIENCE     PRIOR PROGRAMMING EXPERIENCE spelling      0.786      5
    #> 5                       SCRATCHJR                          SCRATCH spelling      0.778      5
    #> 6        PROFESSIONAL DEVELOPMENT  ONLINE PROFESSIONAL DEVELOPMENT spelling      0.774      6
    #> 7   GENDER DIVERSITY IN COMPUTING           DIVERSITY IN COMPUTING spelling      0.759      5
    #> 8        PROFESSIONAL DEVELOPMENT TEACHER PROFESSIONAL DEVELOPMENT spelling      0.750      6
    #> 9            HIGH SCHOOL STUDENTS      JUNIOR HIGH SCHOOL STUDENTS spelling      0.741     35
    #>   papers_to merge
    #> 1        27    NA
    #> 2       112    NA
    #> 3        38    NA
    #> 4         5    NA
    #> 5        48    NA
    #> 6         6    NA
    #> 7         5    NA
    #> 8       118    NA
    #> 9        47    NA

`IN-SERVICE TEACHERS` and `PRE-SERVICE TEACHERS` are similar in spelling
and denote two groups of teachers.

## Cited references

[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
gives each cited work a single spelling. Works are matched by DOI, by
first author, year and title, and by first author, year and first page.

\
`referenced`` ``<-`` `[`reference_clean`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"doi"``, ``"title"``, ``"page"``)``)`

The 10,090 spellings correspond to 10,070 works: 18 pairs are matched by
title and 9 by page.

## Institutions and countries

[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
and
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
extract institutions and countries from author addresses in Scopus and
Web of Science exports. OpenAlex supplies both directly. The column
`author_institutions` gives the institutions of each author, the basis
of [mobility between
institutions](https://pak.dynasite.org/scientometrics/articles/mobility.html#institutions).

\
`papers`` ``<-`` `[`institution_clean`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)`(``papers``)`\
`papers`` ``<-`` `[`country_extract`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)`(``papers``)`

## Combined cleaning

[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
removes duplicates and unifies authors, keywords, institutions and
countries in one call. Institutions and countries are switched off for
OpenAlex data.

\
`ct_clean`` ``<-`` `[`data_clean`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)`(``ct``, countries ``=`` ``FALSE``, institutions ``=`` ``FALSE``)`\
`#> data_clean: 760 papers`\
`#>   duplicates removed: 0 (0.0%)`\
`#>   author names unified in 0 (0.0%)`\
`#>   keywords unified in 760 (100.0%)`

## Conversion

[`data_bibliometrix()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
converts a bibliography to the bibliometrix format (Aria & Cuccurullo,
2017), and
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
converts a bibliometrix data frame to a bibliography.
[`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
gives one row per paper and value of a field.

\
`authorships`` ``<-`` `[`data_long`](https://pak.dynasite.org/scientometrics/reference/data_long.md)`(``ct``, field ``=`` ``"authors"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``authorships``, n ``=`` ``8``)`\
`#>   id              author position`\
`#> 1  1  Peter B. Henderson        1`\
`#> 2  1   Thomas J. Cortina        2`\
`#> 3  1   Jeannette M. Wing        3`\
`#> 4  2  Fatih Kursat Cansu        1`\
`#> 5  2         Sibel Cansu        2`\
`#> 6  3         Matti Tedre        1`\
`#> 7  3 Peter James Denning        2`\
`#> 8  4 James Jian Qiang Lu        1`

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``missing_values``, table ``=`` ``"completeness"``)``             ``# missing values of all 37 fields`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``missing_values``)``                                            ``# missing values as a figure`\
`pairs`` ``<-`` `[`data_duplicates`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)`(``papers``)``                                ``# candidate duplicates`\
`checked`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``papers``)``                             ``# duplicates with the rule of each removal`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``checked``, table ``=`` ``"removed"``)``                         ``# removed records`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``checked``, table ``=`` ``"review"``)``                          ``# undecided pairs`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``checked``)``                                                   ``# removed records by rule and database`\
`tagged`` ``<-`` `[`data_bibliometrix`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)`(``ct``)``                                 ``# bibliometrix format`

## References

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics,
11*(4), 959–975. <https://doi.org/10.1016/j.joi.2017.08.007>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Priem, J., Piwowar, H., & Orr, R. (2022). *OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts*. arXiv.
<https://doi.org/10.48550/arXiv.2205.01833>

Schöbel, S., Saqr, M., & Janson, A. (2021). Two decades of game concepts
in digital learning environments: A bibliometric study and research
agenda. *Computers & Education, 173*, 104296.
<https://doi.org/10.1016/j.compedu.2021.104296>
