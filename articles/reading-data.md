# Reading and preparing bibliographic data

A bibliometric indicator counts entities: papers, authors, keywords,
institutions, countries and cited works. A database export identifies
none of these entities. It records how each was written in each record.
One person appears under several spellings and two people can share one
name; one concept is written in the singular and in the plural, with and
without a hyphen; one cited work is written by each citing paper in its
own way; and one paper can be recorded twice in one export, or once in
each of two searches. The decision about which written forms are one
entity is made before any indicator is computed, and it fixes the counts
that every later analysis reports.

The size of these effects is documented. When authors are identified by
family name and first initial, Kim and Diesner (2016) found that 18% to
39% of the authors of six large corpora were merged with another author
or split from themselves, that productivity per author rose by 22% on
average and that the density of the co-authorship network rose by 48%.
Fegley and Torvik (2013) showed that identification by name distorts the
statistics of large co-authorship networks, and Strotmann and Zhao
(2012) that it distorts the rankings of authors by citations. The error
depends on the corpus and the method: on simulated data, Milojević
(2013) found that the first initial identified 97% of authors correctly.
Keywords show the same problem at a smaller scale: in 1,039
visualisation papers, merging singulars and plurals, spelling mistakes
and acronyms reduced 2,823 distinct keywords to 2,629 (Isenberg et al.,
2017). The common inaccuracies of a cited reference are in the author
name, the journal title, the publication year, the volume and the
starting page (Olensky et al., 2016), and programs that analyse
reference years first group the variants of one reference (Thor et al.,
2016). Duplicate records are a further source of error: in a sample of
references that Scopus failed to link to the cited paper, van Eck and
Waltman (2019) traced 30% to duplicate publications.

The retrieval and the cleaning of the data are the first steps of the
methodology that López-Pernas, Saqr and Apiola (2023) set out for the
scientometric study of computing education research, and the steps on
which the study of computational thinking by Saqr et al. (2021), which
the data of these chapters follows, rests. Each problem above is treated
here as a set of named rules. By default only differences that carry no
meaning are merged: capitals and spacing, and for author names also
accents. Every other kind of difference is merged only when it is named,
or when a person answers on a decisions sheet that two forms are one. A
rewritten field keeps its original content beside it.

This chapter is not about one subject of a field but about the data
every subject is computed from. Its functions are the `data_*` and
`*_clean` family, and each is run in one way: one call with named
arguments, its result assigned to a name, then printed.

\
`works`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``works_file``, format ``=`` ``"openalex_json"``)``  ``# read an export`\
`complete`` ``<-`` `[`data_completeness`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md)`(``ct``)``                          ``# check the fields`\
`both`` ``<-`` `[`data_merge`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)`(``venues ``=`` ``ct``, export ``=`` ``works``)``            ``# stack two exports`\
`checked`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``both``)``                          ``# remove the duplicates`\
`found`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``)``              ``# keep the papers on a topic`\
`named`` ``<-`` `[`author_clean`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)`(``ct``, include ``=`` ``"all"``)``                 ``# give each author one name`\
`complete``                                                   ``# print the result`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``complete``)``                                             ``# and its figure, where it has one`

The steps of the preparation and their functions:

| Step | Function | What it returns | Figure |
|----|----|----|----|
| The formats read | [`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md) | One row per export format | none |
| Reading | [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) | The bibliography, one row per paper | none |
| References of OpenAlex | [`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md) | The bibliography, its references written as text | none |
| Completeness | [`data_completeness()`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md) | The share of papers missing each field | [`plot()`](https://rdrr.io/r/graphics/plot.default.html) |
| Several exports | [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md) | The exports stacked, each record with its origin | none |
| Duplicates | [`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md), [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md) | The candidate pairs; the records removed by each rule | [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md) |
| Years | [`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md) | The papers of the years kept | none |
| Search | [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md) | The papers that hold given terms | none |
| Authors | [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md) | The bibliography with one name per author, and a sheet of pairs | none |
| Keywords | [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md) | The bibliography with one spelling per keyword, and a sheet of pairs | none |
| Cited references | [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md) | The bibliography with one spelling per cited work, and a sheet of pairs | none |
| Institutions | [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md) | The bibliography with the institutions read from the addresses | none |
| Decisions | [`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md) | The bibliography with the answers of a sheet applied | none |
| All conservative steps | [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md) | The cleaned bibliography, or the report of each step | none |
| Other shapes | [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md), [`data_bibliometrix()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md), [`data_bibnets()`](https://pak.dynasite.org/scientometrics/reference/data_bibnets.md), [`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md), [`data_wide()`](https://pak.dynasite.org/scientometrics/reference/data_long.md) | The bibliography in another shape | none |

## Data and corpus

Two data sets are used, and both ship with the package. The reading step
reads a raw OpenAlex export (Priem et al., 2022),
`openalex_works.jsonl`: 40 works on computational thinking from the
venues of computing education research, as the OpenAlex API returns
them, one JSON record per line. Every other step uses the bibliography
`computational_thinking`: the 760 papers on computational thinking
published in those venues, read from OpenAlex by
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
and with their references resolved by
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md).
The 40 works of the export are among the 760. The keywords are those
OpenAlex assigns, not those of the authors.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`\
`works_file`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"openalex_works.jsonl"``, package ``=`` ``"scientometrics"``)`

## Export formats

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
reads the exports of eight databases and three formats that any source
writes. The formats differ in what they hold of the cited references,
the field on which citation, co-citation and coupling analyses rest.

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

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
has four arguments.

| Argument | What it says | Default |
|----|----|----|
| `path` | A file, several files, or a folder | (required) |
| `format` | The format, a value of the `format` column above; `"auto"` tells each file’s format by its first lines | `"auto"` |
| `cores` | How many files are read at the same time | 1 |
| `drop` | Columns left out, such as `"references"`, for a corpus that does not fit in memory | none |
| `...` | Arguments of [`bibnets::read_biblio()`](https://rdrr.io/pkg/bibnets/man/read_biblio.html), for `format = "generic"` |  |

The call is the same for every database; only `format` changes, and it
can be left at `"auto"`. A folder holding the exports of several
databases is read in one call.

\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.csv"``, format ``=`` ``"scopus_csv"``)``             ``# Scopus CSV`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.bib"``, format ``=`` ``"scopus_bibtex"``)``          ``# Scopus BibTeX`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.ris"``, format ``=`` ``"scopus_ris"``)``             ``# Scopus RIS`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.txt"``, format ``=`` ``"wos_plaintext"``)``       ``# Web of Science plain text`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.txt"``, format ``=`` ``"wos_tab"``)``             ``# Web of Science tab delimited`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.xls"``, format ``=`` ``"wos_excel"``)``           ``# Web of Science Excel`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.bib"``, format ``=`` ``"wos_bibtex"``)``          ``# Web of Science BibTeX`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"savedrecs.ris"``, format ``=`` ``"wos_ris"``)``             ``# Web of Science RIS`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"dimensions.csv"``, format ``=`` ``"dimensions_csv"``)``     ``# Dimensions CSV`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"dimensions.xlsx"``, format ``=`` ``"dimensions_excel"``)``  ``# Dimensions Excel`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"lens.csv"``, format ``=`` ``"lens_csv"``)``                 ``# Lens CSV`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"lens.ris"``, format ``=`` ``"lens_ris"``)``                 ``# Lens RIS`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"lens.bib"``, format ``=`` ``"lens_bibtex"``)``              ``# Lens BibTeX`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"openalex.csv"``, format ``=`` ``"openalex_csv"``)``         ``# OpenAlex CSV (web export)`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"works.jsonl"``, format ``=`` ``"openalex_json"``)``         ``# OpenAlex JSON (API)`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"pubmed.nbib"``, format ``=`` ``"pubmed_medline"``)``        ``# PubMed MEDLINE; also ERIC .nbib`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"pubmed.xml"``, format ``=`` ``"pubmed_xml"``)``             ``# PubMed XML`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"central.txt"``, format ``=`` ``"cochrane"``)``              ``# Cochrane Library`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"crossref.json"``, format ``=`` ``"crossref_json"``)``       ``# Crossref JSON`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"library.bib"``, format ``=`` ``"bibtex"``)``                ``# BibTeX of any source`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"library.ris"``, format ``=`` ``"ris"``)``                   ``# RIS of any source`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"table.csv"``, format ``=`` ``"generic"``)``                 ``# a table of named columns`\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"exports"``, format ``=`` ``"auto"``)``                      ``# a folder of exports`

Of the 22 formats, ten hold the cited references as text, three of them
rebuilt as text from the parts of a reference the database gives
(`"text, rewritten"`). Three hold only the identifiers of the cited
works, among them both formats of OpenAlex, and six hold no references,
among them the Excel and RIS exports of Web of Science and the MEDLINE
format of PubMed. A format holds references only when the field was
selected at export.

## Reading an export

The raw OpenAlex file is read into one row per record, and every field
is kept.

\
`works`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``works_file``, format ``=`` ``"openalex_json"``)`\
`` #> data_read: openalex_works.jsonl (OpenAlex): 40 records (2007-2024), 23 fields, 37 (92.5%) with references; `references` are the OpenAlex IDs of the cited works; `doi` without https://doi.org/; `country` has one entry per author, the names of the two-letter codes OpenAlex writes (as exported in `country_codes`); `corresponding_country`: of the author flagged as corresponding in 22 papers, of the first author with a country in 17 (`corresponding_country_inferred` says which) ``

The file holds 40 records from 2007 to 2024 in 23 fields, of which 37
(92.5%) have references. The reader writes the two-letter country codes
of OpenAlex as names, one per author, and takes the corresponding
country from the author OpenAlex flags as corresponding in 22 papers and
from the first author with a country in 17.

The references of OpenAlex are the identifiers of the cited works
(`W2339183141`), which hold no author, year or source, so the analyses
of references cannot read them.
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)
looks each cited work up on OpenAlex and writes it as a reference in the
form the other readers write. It needs the internet, so the call is
shown and not run here; the references of `computational_thinking` were
written this way, and the identifiers are kept in `references_raw`.

\
`resolved`` ``<-`` `[`reference_resolve`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)`(``works``)`

## Completeness of the fields

A count that rests on a field can be no more complete than the field.
The completeness of a field is the share of papers in which it is
missing, rated Excellent with none missing, Good up to 10%, Acceptable
up to 20%, Poor up to 50% and Critical above 50%, and Completely missing
at 100%.

| Argument | What it says | Default |
|----|----|----|
| `missing_values` | The texts counted as missing besides `NA` | `c("", "NA", "none", "NA,0000,NA")` |
| `zero_citations` | Count the citations as missing when every count is 0 | `TRUE` |
| `span` | The first and the last year read, as `c(2010, 2025)` | every year |
| `plot` | Whether to draw as well | `FALSE` |

\
`complete`` ``<-`` `[`data_completeness`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md)`(``ct``)`\
`#> data_completeness: 36 fields of 760 papers; 3 of the 15 key fields of bibliometrix are not in the data`\
`complete`

**Completeness of 36 fields, 760 papers**

| field | tag | papers | missing | percent_missing | rating |
|:---|:---|---:|---:|---:|:---|
| authors | AU | 760 | 0 | 0 | Excellent |
| authors_raw |  | 760 | 0 | 0 | Excellent |
| cited_by_count | TC | 760 | 0 | 0 | Excellent |
| database | DB | 760 | 0 | 0 | Excellent |
| id |  | 760 | 0 | 0 | Excellent |
| journal | SO | 760 | 0 | 0 | Excellent |
| keywords | DE | 760 | 0 | 0 | Excellent |
| language | LA | 760 | 0 | 0 | Excellent |
| open_access |  | 760 | 0 | 0 | Excellent |
| publication_date |  | 760 | 0 | 0 | Excellent |
| source_id | UT | 760 | 0 | 0 | Excellent |
| title | TI | 760 | 0 | 0 | Excellent |
| topics |  | 760 | 0 | 0 | Excellent |
| type | DT | 760 | 0 | 0 | Excellent |
| year | PY | 760 | 0 | 0 | Excellent |
| addresses | C1 | 760 | 1 | 0.132 | Good |
| author_ids |  | 760 | 3 | 0.395 | Good |
| doi | DI | 760 | 3 | 0.395 | Good |
| abstract | AB | 760 | 7 | 0.921 | Good |
| corresponding_country | AU1_CO | 760 | 9 | 1.18 | Good |
| country | AU_CO | 760 | 9 | 1.18 | Good |
| country_codes |  | 760 | 9 | 1.18 | Good |
| institutions | AU_UN | 760 | 9 | 1.18 | Good |
| page_end |  | 760 | 14 | 1.84 | Good |
| page_start |  | 760 | 14 | 1.84 | Good |
| references | CR | 760 | 15 | 1.97 | Good |
| references_raw |  | 760 | 15 | 1.97 | Good |
| orcids |  | 760 | 33 | 4.34 | Good |
| funding_details |  | 760 | 452 | 59.47 | Critical |
| issn |  | 760 | 563 | 74.08 | Critical |
| corresponding_authors |  | 760 | 567 | 74.61 | Critical |
| volume |  | 760 | 575 | 75.66 | Critical |
| issue |  | 760 | 578 | 76.05 | Critical |
| concepts |  | 760 | 760 | 100 | Completely missing |
| pmid |  | 760 | 760 | 100 | Completely missing |
| reference_count |  | 760 | 760 | 100 | Completely missing |

**key_fields**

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

The fields that the analyses of the field need are nearly complete. The
authors, the year, the title, the source, the type, the keywords and the
citation counts are present in all 760 papers. The addresses are missing
in 1 paper, the DOI in 3, the abstract in 7 and the cited references in
15 (2.0%). The correspondence address, the indexed keywords and the
subject categories are fields of Scopus and Web of Science that OpenAlex
does not have.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``complete``)`

![](reading-data_files/figure-html/completeness-plot-1.png)

Of the other fields, the volume, the issue, the ISSN and the
corresponding authors are missing in about three quarters of the papers,
and the funding in more than half. The dashed lines mark 10%, 20% and
50%, the limits of the ratings. The table of the key fields alone:

\
`key_fields`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``complete``, table ``=`` ``"key_fields"``)`\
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

## Several exports

A study that searches several databases, or runs several searches,
stacks the exports into one corpus and then removes the records that
repeat across them.
[`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)
takes each export under a name, and each record keeps that name in
`origin`. Here the venue data and the small export are stacked.

\
`both`` ``<-`` `[`data_merge`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)`(``venues ``=`` ``ct``, export ``=`` ``works``)`\
`#> data_merge: 800 records (venues: 760, export: 40); nothing removed: data_deduplicate() removes the records that repeat`\
`#> data_merge: fields empty for the records of a source that lacks them: venues has no corresponding_country_inferred, country_source, file; export has no references_raw`\
`#> data_merge: authors and references are as each database writes them; the same author or reference can be written two ways across the sources (author_clean(), reference_clean())`

The two hold 800 records together, 760 and 40, and nothing is removed
yet. The second message names the fields one source lacks: the venue
data has no `file` and the export no `references_raw`. The third warns
that authors and references are as each source writes them: here the
references of the venue data were resolved and those of the export are
identifiers, and a field must be written the same way in every source
before it is counted.

## Duplicate records

Two records are candidate duplicates when they share a DOI, or a title
and a year.

\
`pairs`` ``<-`` `[`data_duplicates`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)`(``ct``)`\
`pairs`\
`#>  [1] id                   other_id             by                   title               `\
`#>  [5] other_title          same_title           same_pages           same_journal        `\
`#>  [9] cited_by_count       other_cited_by_count`\
`#> <0 rows> (or 0-length row.names)`

The venue data holds no candidate pair. The stacked corpus does, since
the works of the export are also in the venue data.

\
`pairs`` ``<-`` `[`data_duplicates`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)`(``both``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``pairs``, n ``=`` ``8``)`\
`#>       id other_id  by`\
`#> 1 P00001   P00761 doi`\
`#> 2 P00017   P00762 doi`\
`#> 3 P00019   P00763 doi`\
`#> 4 P00024   P00764 doi`\
`#> 5 P00026   P00765 doi`\
`#> 6 P00028   P00766 doi`\
`#> 7 P00031   P00767 doi`\
`#> 8 P00051   P00768 doi`\
`#>                                                                                    title`\
`#> 1                                                                 Computational thinking`\
`#> 2                                      Promoting computational thinking with programming`\
`#> 3                             Assessing computational thinking: an overview of the field`\
`#> 4                                                             Computational Thinking 2.0`\
`#> 5 Modeling the learning progressions of computational thinking of primary grade students`\
`#> 6                                       The present and future of computational thinking`\
`#> 7                                              Classroom Talk and Computational Thinking`\
`#> 8             Teaching computational thinking through bioinformatics to biology students`\
`#>                                                                              other_title same_title`\
`#> 1                                                                 Computational thinking       TRUE`\
`#> 2                                      Promoting computational thinking with programming       TRUE`\
`#> 3                             Assessing computational thinking: an overview of the field       TRUE`\
`#> 4                                                             Computational Thinking 2.0       TRUE`\
`#> 5 Modeling the learning progressions of computational thinking of primary grade students       TRUE`\
`#> 6                                       The present and future of computational thinking       TRUE`\
`#> 7                                              Classroom Talk and Computational Thinking       TRUE`\
`#> 8             Teaching computational thinking through bioinformatics to biology students       TRUE`\
`#>   same_pages same_journal cited_by_count other_cited_by_count`\
`#> 1         NA         TRUE            113                  113`\
`#> 2         NA         TRUE             42                   42`\
`#> 3         NA         TRUE             73                   73`\
`#> 4         NA         TRUE             11                   11`\
`#> 5         NA         TRUE            284                  284`\
`#> 6         NA         TRUE             27                   27`\
`#> 7         NA         TRUE             19                   19`\
`#> 8         NA         TRUE             63                   63`

Each pair shown shares a DOI (`by`) and its title, and its two records
have the same citation count, as two copies of one record do. A pair
that shares only a title and a year is weaker evidence than a shared
DOI, and is a candidate, not yet a duplicate.

[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
removes duplicates by named rules. Under `"doi"`, two records are one
paper when they share a DOI and their titles do not differ; under
`"title_year"`, when they share a title and a year and, within one
source, the journal. Of each group of duplicates the record with most
fields filled is kept, and the pairs a rule finds but does not settle
are kept for review.

| Argument | What it says | Default |
|----|----|----|
| `rules` | The rules a record is removed by: `"doi"`, `"title_year"`, `"id"` (the same record ID of the database), `"abstract"` (the same title, year, first author and start of the abstract), `"doi_any_title"` | `c("doi", "title_year")` |
| `keep` | The record kept of each group: `"filled"` (most fields filled) or `"first"` | `"filled"` |
| `prefer` | The sources preferred, by their names in [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md) | none |
| `tolerance` | A similarity of titles, such as 0.95, at which pairs are put in review | none |
| `within_year` | With `tolerance`, compare only titles of the same year | `TRUE` |
| `confirmed` | Pairs to remove besides the rules, such as checked rows of the review | none |
| `output` | `"result"`, or `"data"` for the bibliography without the duplicates | `"result"` |

With `prefer`, the record of the venue data is kept of each group of
duplicates, because it holds the resolved references.

\
`checked`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``both``, prefer ``=`` ``"venues"``)`\
`#> data_deduplicate: 40 of 800 records removed (5.0%; doi: 40, title_year: 0); 760 papers remain`\
`rules`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``checked``, table ``=`` ``"rules"``)`\
`rules`

| rule | description | removed | review |
|:---|:---|---:|---:|
| doi | same DOI, titles not different | 40 | 0 |
| title_year | same title and year; in one source, journals not different | 0 | 0 |

The rule of the DOI removes 40 of the 800 records (5.0%), the rule of
title and year none, and 760 papers remain. No pair is left for review
here. A pair goes to review when a rule finds it and cannot settle it,
such as two records with one title and year in different journals;
whether such a pair is one paper is a decision for the study, and the
rows a person has checked are removed with `confirmed`. The figure shows
the records removed by each rule and source: all 40 are records of the
export.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``checked``)`

![](reading-data_files/figure-html/dedup-plot-1.png)

`output = "data"` returns the bibliography itself, ready for the next
step.

\
`corpus`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``both``, prefer ``=`` ``"venues"``, output ``=`` ``"data"``)`\
`#> data_deduplicate: 40 of 800 records removed (5.0%; doi: 40, title_year: 0); 760 papers remain`

## Publication years

The last year of an export may be incomplete, and a trend that included
it would end in a fall that is an artefact of the date of the export.
[`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)
keeps the years asked for (`include`) or leaves some out (`remove`).

\
`ct_years`` ``<-`` `[`data_filter`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)`(``ct``, include ``=`` ``2010``:``2025``)`\
`#> data_filter: 678 of 760 papers kept (89.2%), 2010-2025; left out: 2007 (3), 2009 (8), 2026 (71)`

The venue data spans 2007 to 2026. Keeping 2010 to 2025 leaves 678 of
the 760 papers (89.2%), and leaves out 3 papers of 2007, 8 of 2009 and
71 of 2026, the year in which the data were taken.

## Searching the bibliography

[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
keeps the papers whose title, abstract or keywords hold given words or
phrases. It makes a subset to analyse on its own, and it can apply the
search string of the study to a broader export. Capitals and accents are
overlooked, a word finds its singular and its plural, and a term is
matched as whole words. The terms are written as in a Scopus search: `*`
for any ending, `?` for one letter, a phrase in braces taken exactly as
written, `W/n` for two terms within n words and `PRE/n` for the first
before the second.

| Argument | What it says | Default |
|----|----|----|
| `search` | Words or phrases: a paper is kept when it holds any of them | none |
| `include` | Words or phrases that a paper must hold, every one of them | none |
| `remove` | Words or phrases: a paper that holds any of them is left out | none |
| `query` | A whole search written as in Scopus, in place of the three above | none |
| `fields` | The fields searched: `"title"`, `"abstract"`, `"keywords"`, `"keywords_plus"`, `"source"`, `"authors"`, `"affiliation"`, `"country"` | the first four the data has |
| `whole` | Whether a term is matched as a whole word | `TRUE` |

The message of each search counts the papers kept, and how many of them
hold each term.

### Search, include and remove

A paper is kept when it holds any of the terms of `search`. The chapter
[Subsetting a
corpus](https://pak.dynasite.org/scientometrics/articles/subsetting.md)
takes
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
further: the years, the terms of gender, and the analysis of a subset.

\
`unplugged`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``)`\
`#> data_subset: 49 of 760 papers kept (6.4%): in title, abstract, keywords: "unplugged" 49`\
`blocks`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scratch"``, ``"block-based"``)``)`\
`#> data_subset: 106 of 760 papers kept (13.9%): in title, abstract, keywords: "scratch" 63, "block-based" 51`

`unplugged`, computing taught without computers, is in 49 of the 760
papers (6.4%). Scratch or block-based programming is in 106 papers
(13.9%): 63 hold the first term and 51 the second, so some hold both.

`include` keeps the papers that hold every one of its terms, and
`remove` leaves out the papers that hold any of its terms.

\
`development`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"teacher*"``, ``"professional development"``)``)`\
`#> data_subset: 127 of 760 papers kept (16.7%): in title, abstract, keywords: "teacher*" 127, "professional development" 127`\
`in_service`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"teacher*"``, remove ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"pre-service"``, ``"preservice"``)``)`\
`` #> data_subset: 256 of 760 papers kept (33.7%): in title, abstract, keywords: "teacher*" 256; 41 left out by `remove` ``

127 papers (16.7%) speak of teachers and of professional development. Of
the papers that speak of teachers, 41 are about pre-service teachers and
are left out, which leaves 256 (33.7%).

`fields` limits the search to some fields, or extends it to the source,
the authors, the affiliations or the countries.

\
`unplugged_titles`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``, fields ``=`` ``"title"``)`\
`#> data_subset: 18 of 760 papers kept (2.4%): in title: "unplugged" 18`\
`finland`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"Finland"``, fields ``=`` ``"country"``)`\
`#> data_subset: 28 of 760 papers kept (3.7%): in country: "Finland" 28`

`unplugged` is in the title of 18 papers, against 49 in title, abstract
or keywords. 28 papers have an author in Finland.

### A query written as in Scopus

`query` takes the advanced search of Scopus, so that a search string can
be pasted from a study and run on the data. The field codes are
`TITLE-ABS-KEY()`, `TITLE-ABS()`, `TITLE()`, `ABS()`, `KEY()`,
`AUTHKEY()`, `INDEXTERMS()`, `AUTH()`, `SRCTITLE()`, `AFFIL()`,
`AFFILCOUNTRY()`, `DOCTYPE()`, `LANGUAGE()`, `REF()`, `DOI()` and
`ALL()`. `OR` is read first, then `AND`, then `AND NOT`, and brackets
group. `PUBYEAR >`, `<`, `=`, `AFT` and `BEF` limit the years.

\
`blocks_query`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``'TITLE-ABS-KEY(scratch OR "block-based")'``)`\
`#> data_subset: 106 of 760 papers kept (13.9%): by the query`

The query keeps 106 papers, as many as the two terms above.

\
`assessed`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``'TITLE-ABS-KEY(assess* AND (primary OR elementary)) AND NOT TITLE(teacher*)'``)`\
`#> data_subset: 54 of 760 papers kept (7.1%): by the query`

54 papers (7.1%) are about assessment in primary or elementary school,
without teachers in the title.

\
`unplugged_recent`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"TITLE-ABS-KEY(unplugged) AND PUBYEAR > 2019"``)`\
`#> data_subset: 32 of 760 papers kept (4.2%): by the query`

32 of the 49 papers on unplugged activities were published after 2019.

\
`gender_within`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"ABS(gender W/3 difference*)"``)`\
`#> data_subset: 8 of 760 papers kept (1.1%): by the query`\
`gender_before`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"ABS(gender PRE/3 difference*)"``)`\
`#> data_subset: 5 of 760 papers kept (0.7%): by the query`

`gender` within three words of `difference` or `differences`, in either
order, is in the abstracts of 8 papers; with `gender` first, of 5.

\
`toce_recent`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``'SRCTITLE("Transactions on Computing Education") AND PUBYEAR AFT 2020'``)`\
`#> data_subset: 29 of 760 papers kept (3.8%): by the query`\
`finland_teachers`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"AFFILCOUNTRY(Finland) AND TITLE-ABS-KEY(teacher*)"``)`\
`#> data_subset: 7 of 760 papers kept (0.9%): by the query`

ACM Transactions on Computing Education published 29 of the papers after
2020, and 7 papers with an author in Finland speak of teachers. A search
that keeps no paper is an error of class `scientometrics_bad_input`, as
is a field code that is not read.

## Author names

[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
rewrites the author names of every paper so that one person is written
one way, and keeps the names as they were in `authors_original`. By
default a name is one whatever its capitals, its spacing and its
accents. Author identifiers are used whenever the data has them and
`include` is left at its default: the names written under one identifier
take the name most of its papers use. The identifiers are the author IDs
of a Scopus CSV export, the ORCIDs of a Web of Science export, and the
author IDs of OpenAlex. Scopus reports a precision of 98.1% for its
author IDs (Baas et al., 2020).

| Argument | What it says | Default |
|----|----|----|
| `include` | The kinds of difference merged without asking: `"punctuation"`, `"hyphens"`, `"accents"`, `"initials"`, `"ids"`, or `"conservative"` (capitals and spacing only) or `"all"` | `"accents"`, and `"ids"` when the data has identifiers |
| `decisions` | The path of a new `.csv` or `.xlsx` sheet to which the pairs left to decide are written | none |
| `find` | The finders that look for pairs for the sheet: `"spelling"`, `"word_order"`, `"fingerprint"`, `"edit"`, `"all"` or `"none"` | `"all"` |
| `threshold` | How alike two names must be for `"spelling"` and `"edit"` | 0.7 and 0.9 |
| `min_papers` | Only names in at least this many papers go to the sheet | 1 |
| `ids` | Scopus exports with `EID` and `Author(s) ID`, for data without `author_ids` | none |
| `column` | The column of author names | `"authors"` |
| `sep` | The separator of the names of a paper | `";"` |

\
`named`` ``<-`` `[`author_clean`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)`(``ct``)`\
`#> author_clean: ids: 0 author IDs written in more than one way; 0 entries rewritten in 0 papers`\
`#> author_clean: 1,756 written forms are 1,756 names; 0 papers changed; forms treated as one when they differ only by capitals, spacing, accents`

The identifiers were used, and changed nothing: no OpenAlex author ID is
written in more than one way, because OpenAlex writes the name of its
author record, not the name printed on the paper. For the same reason
capitals, spacing and accents leave the 1,756 written forms as 1,756
names. In a Scopus export the same step joins the spellings of one
author ID. What OpenAlex cannot repair is one person split over two
records, or two people joined in one, and these are found by the name.

`include` names the further kinds of difference that are merged without
asking. `"conservative"` merges capitals and spacing only, and `"all"`
every kind.

\
`named_all`` ``<-`` `[`author_clean`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)`(``ct``, include ``=`` ``"all"``)`\
`#> author_clean: ids: 0 author IDs written in more than one way; 0 entries rewritten in 0 papers`\
`#> author_clean: 1,756 written forms are 1,755 names; 1 papers changed; forms treated as one when they differ only by capitals, spacing, punctuation, hyphens, accents, initials`

Every kind together joins two of the 1,756 written forms into one name,
in 1 paper. The other pairs that may be one person are written to a
decisions sheet, with the evidence for each.

\
`author_sheet`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext ``=`` ``".csv"``)`\
`named`` ``<-`` `[`author_clean`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)`(``ct``, decisions ``=`` ``author_sheet``)`\
`#> author_clean: ids: 0 author IDs written in more than one way; 0 entries rewritten in 0 papers`\
`#> author_clean: 1,756 written forms are 1,756 names; 0 papers changed; forms treated as one when they differ only by capitals, spacing, accents`\
`#> clean_authors: 4 pairs to decide written to /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpJnlCte/file118cc799e9492.csv (2 edit, 2 fingerprint, 1 hyphens, 1 initials, 1 spelling, 2 word_order)`\
`` #> clean_authors: answer yes or no in `merge`, then data_replace(data, "authors", "/var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpJnlCte/file118cc799e9492.csv") ``\
`author_pairs`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``author_sheet``)`\
`author_pairs`\
`#>               from               to                                             kind similarity`\
`#> 1            Simon          - Simon hyphens, initials, word_order, fingerprint, edit      1.000`\
`#> 2       KyuHan Koh      Kyu Han Koh                                fingerprint, edit      0.909`\
`#> 3      Wendy Smith       Andy Smith                                         spelling      0.818`\
`#> 4 GULBAHAR Yasemin Yasemin Gulbahar                                       word_order      0.000`\
`#>   papers papers_to shared_coauthors merge`\
`#> 1      1         1                1    NA`\
`#> 2      1         9                1    NA`\
`#> 3      1         5                0    NA`\
`#> 4      1         3                0    NA`

The sheet holds 4 pairs. The first is a name OpenAlex wrote with a
leading hyphen. Shared co-authors are the strongest evidence:
`KyuHan Koh` (1 paper) and `Kyu Han Koh` (9 papers) differ by a space
and share a co-author. `Wendy Smith` and `Andy Smith` are 0.82 alike and
share no co-author, which is why a similar spelling is proposed, never
merged. The answers are given in `merge`;
[`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
applies the rows answered `yes`, or a table of names written by hand.

\
`decided`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``from ``=`` ``"KyuHan Koh"``, to ``=`` ``"Kyu Han Koh"``)`\
`renamed`` ``<-`` `[`data_replace`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)`(``ct``, column ``=`` ``"authors"``, replace ``=`` ``decided``)`\
`#> data_replace: authors: 1 of 1 values found; 1 entries replaced in 1 papers`

## Keywords

[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
merges keywords that differ only in capitals and spacing and writes them
in capitals. Plurals, hyphens, punctuation, accents and brackets are
merged when named in `include`, and `remove` takes out keywords that say
nothing, such as the search term of the study.

| Argument | What it says | Default |
|----|----|----|
| `include` | The kinds merged without asking: `"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"`, `"brackets"` or `"all"` | `"conservative"` (capitals and spacing) |
| `decisions` | The path of a new sheet for the pairs left to decide | none |
| `find` | The finders for the sheet: `"spelling"`, `"word_order"`, `"fingerprint"`, `"stem"`, `"acronym"`, `"edit"`, `"all"` or `"none"` | `"all"` |
| `threshold` | How alike two keywords must be for `"spelling"` and `"edit"` | 0.7 and 0.9 |
| `min_papers` | Only keywords in at least this many papers go to the sheet | 5 |
| `columns` | The keyword columns, cleaned together | `"keywords"` |
| `replace` | A table of replacements applied first | none |
| `remove` | Keywords taken out after the cleaning | none |

\
`keyword_sheet`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext ``=`` ``".csv"``)`\
`keyworded`` ``<-`` `[`keyword_clean`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)`(``ct``, decisions ``=`` ``keyword_sheet``)`\
`#> keywords: 2,286 keywords from 2,286 written forms, 760 papers changed`\
`#> clean_keywords: 9 pairs to decide written to /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpJnlCte/file118cc17794c23.csv (9 spelling)`\
`` #> clean_keywords: answer yes or no in `merge`, then data_replace(data, "keywords", "/var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpJnlCte/file118cc17794c23.csv") ``\
`keyword_pairs`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``keyword_sheet``)`\
`keyword_pairs`\
`#>                              from                               to     kind similarity papers`\
`#> 1             IN-SERVICE TEACHERS             PRE-SERVICE TEACHERS spelling      0.850     12`\
`#> 2 K-12 COMPUTER SCIENCE EDUCATION       COMPUTER SCIENCE EDUCATION spelling      0.839     26`\
`#> 3        K-12 COMPUTING EDUCATION              COMPUTING EDUCATION spelling      0.792     18`\
`#> 4          PROGRAMMING EXPERIENCE     PRIOR PROGRAMMING EXPERIENCE spelling      0.786      5`\
`#> 5                       SCRATCHJR                          SCRATCH spelling      0.778      5`\
`#> 6        PROFESSIONAL DEVELOPMENT  ONLINE PROFESSIONAL DEVELOPMENT spelling      0.774      6`\
`#> 7   GENDER DIVERSITY IN COMPUTING           DIVERSITY IN COMPUTING spelling      0.759      5`\
`#> 8        PROFESSIONAL DEVELOPMENT TEACHER PROFESSIONAL DEVELOPMENT spelling      0.750      6`\
`#> 9            HIGH SCHOOL STUDENTS      JUNIOR HIGH SCHOOL STUDENTS spelling      0.741     35`\
`#>   papers_to merge`\
`#> 1        27    NA`\
`#> 2       112    NA`\
`#> 3        38    NA`\
`#> 4         5    NA`\
`#> 5        48    NA`\
`#> 6         6    NA`\
`#> 7         5    NA`\
`#> 8       118    NA`\
`#> 9        47    NA`

The keywords of OpenAlex are already one spelling each: the 2,286
written forms stay 2,286 keywords, and every paper counts as changed
only because the keywords are now in capitals. Of the keywords in at
least five papers, 9 pairs are alike in spelling, and the sheet shows
why none is merged without an answer: `IN-SERVICE TEACHERS` and
`PRE-SERVICE TEACHERS` are 0.85 alike and are two groups of teachers,
and `SCRATCHJR` is a language of its own beside `SCRATCH`.

\
`keyworded`` ``<-`` `[`keyword_clean`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"plurals"``, ``"hyphens"``, ``"punctuation"``)``,`\
`                           remove ``=`` ``"computational thinking"``)`\
`#> keywords: 2,285 keywords from 2,286 written forms, 760 papers changed`\
`#> keywords: forms that differ only by plurals, hyphens, punctuation are one keyword`\
`#> clean_keywords: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`

Plurals, hyphens and punctuation join one more pair.
`computational thinking` describes the search that retrieved the corpus,
not the content of a paper: it is removed from 731 papers, and one paper
is left without a keyword.

## Cited references

[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
merges references that differ only in capitals and spacing. Three
further kinds of evidence identify one work: the same DOI; the same
first author, year and first 40 characters after the authors
(`"title"`); and the same first author, year and first page with texts
at least 0.7 alike (`"page"`).

| Argument | What it says | Default |
|----|----|----|
| `include` | The kinds of evidence merged without asking: `"doi"`, `"title"`, `"page"` or `"all"` | `"conservative"` (capitals and spacing) |
| `decisions` | The path of a new sheet for the pairs left to decide | none |
| `find` | `"all"` or `"edit"` looks for similar references for the sheet; `"none"` does not | `"all"` |
| `threshold` | How alike two references must be for `"edit"` | 0.75 |
| `min_papers` | Only references cited by at least this many papers go to the sheet | 1 |
| `sep` | The separator of the references of a paper | `";"` |
| `block_limit` | The largest group of spellings by one first author and year that is compared | 500 |

\
`reference_sheet`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext ``=`` ``".csv"``)`\
`referenced`` ``<-`` `[`reference_clean`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)`(``ct``, decisions ``=`` ``reference_sheet``, min_papers ``=`` ``5``)`\
`#> references: 10,090 spellings are 10,090 works (0 merged: pairs joined: 0 by capitals and spacing)`\
`#> clean_references: 4 pairs to decide written to /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpJnlCte/file118ccc3a3d4f.csv (4 edit, 1 page, 1 title)`\
`` #> clean_references: answer yes or no in `merge`, then data_replace(data, "references", "/var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpJnlCte/file118ccc3a3d4f.csv") ``\
`reference_pairs`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``reference_sheet``)`\
`reference_pairs`\
`#>                                                                                                 from`\
`#> 1 Lee IA, 2019, Journal of Science Education and Technology, V29, P9, DOI 10.1007/s10956-019-09802-x`\
`#> 2          Angeli C, 2019, Computers in Human Behavior, V105, P106185, DOI 10.1016/j.chb.2019.106185`\
`#> 3               Sorva J, 2013, ACM Transactions on Computing Education, V13, P1, DOI 10.1145/2490822`\
`#> 4                         Denning PJ, 2017, Communications of the ACM, V60, P31, DOI 10.1145/3041047`\
`#>                                                                                                   to`\
`#> 1 Lee IA, 2019, Journal of Science Education and Technology, V29, P1, DOI 10.1007/s10956-019-09803-w`\
`#> 2          Angeli C, 2019, Computers in Human Behavior, V105, P105954, DOI 10.1016/j.chb.2019.03.018`\
`#> 3       Sorva J, 2013, ACM Transactions on Computing Education, V13, P1, DOI 10.1145/2483710.2483713`\
`#> 4                         Denning PJ, 2017, Communications of the ACM, V60, P33, DOI 10.1145/2998438`\
`#>                kind similarity papers papers_to  pages merge`\
`#> 1              edit      0.955      9        10 differ    NA`\
`#> 2              edit      0.862     10        10 differ    NA`\
`#> 3 title, page, edit      0.841      5         8   same    NA`\
`#> 4              edit      0.818      6        32 differ    NA`

The references written by
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)
come from one record per cited work, so capitals and spacing merge none
of the 10,090 spellings. Among the references cited by at least five
papers, 4 pairs may be one work. The first two are two papers of one
author and year with different DOIs and pages, and are two works; the
third, by Sorva (2013), has the same first page under two DOIs.

\
`referenced`` ``<-`` `[`reference_clean`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"doi"``, ``"title"``, ``"page"``)``)`\
`#> references: 10,090 spellings are 10,070 works (20 merged: pairs joined: 0 by capitals and spacing, 0 by doi, 18 by title, 9 by page)`

With the three kinds of evidence, the 10,090 spellings become 10,070
works: 18 pairs are joined by title and 9 by page, none by DOI.

## Institutions and countries

[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
reads the institution of each author from the text of the address, and
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
reads the country from its last part. They are for the exports that give
addresses only, such as Scopus and Web of Science. OpenAlex states the
institution and the country of each author itself, and
`computational_thinking` holds them in `institutions` and `country`;
read from the address text, they would be replaced by one entry per
address. The institutions and the countries are the subjects of chapters
of their own.

\
`placed`` ``<-`` `[`institution_clean`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)`(``papers``)``          ``# institutions from the addresses`\
`addresses`` ``<-`` `[`institution_list`](https://pak.dynasite.org/scientometrics/reference/institution_list.md)`(``papers``)``        ``# each address and the institution read from it`\
`located`` ``<-`` `[`country_extract`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)`(``papers``)``           ``# countries from the addresses`

## Every conservative step in one call

[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
runs the steps that need no judgement as one procedure, each at its
default: duplicate records (by the record ID of the database, the DOI
and the abstract, never by a title and a year alone), countries, author
names, keywords and institutions; the cited references when asked. Each
step can be switched off, and `output = "report"` returns what each step
did. For OpenAlex data the countries and the institutions are switched
off, for the reason given above.

| Argument | What it says | Default |
|----|----|----|
| `duplicates`, `countries`, `authors`, `keywords`, `institutions` | Run the step | `TRUE` |
| `references` | Run the cleaning of the cited references, slow on a large corpus | `FALSE` |
| `output` | `"data"`, the cleaned bibliography, or `"report"`, the table of what each step did | `"data"` |

\
`report`` ``<-`` `[`data_clean`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)`(``ct``, countries ``=`` ``FALSE``, institutions ``=`` ``FALSE``, output ``=`` ``"report"``)`\
`#> data_clean: 760 papers`\
`#>   duplicates removed: 0 (0.0%)`\
`#>   author names unified in 0 (0.0%)`\
`#>   keywords unified in 760 (100.0%)`\
`report`\
`#>           step   run papers_before papers_after changed                              unit seconds`\
`#> 1   duplicates  TRUE           760          760       0                   records removed   0.038`\
`#> 2    countries FALSE           760          760      NA            papers given a country      NA`\
`#> 3      authors  TRUE           760          760       0      papers with a name rewritten   0.064`\
`#> 4     keywords  TRUE           760          760     760   papers with a keyword rewritten   0.054`\
`#> 5 institutions FALSE           760          760      NA       papers given an institution      NA`\
`#> 6   references FALSE           760          760      NA papers with a reference rewritten      NA`\
`#>                                                                                                                                                                                                                                            said`\
`#> 1                                                                                                                                              data_deduplicate: 0 of 760 records removed (0.0%; id: 0, doi: 0, abstract: 0); 760 papers remain`\
`#> 2                                                                                                                                                                                                                                  switched off`\
`#> 3 author_clean: ids: 0 author IDs written in more than one way; 0 entries rewritten in 0 papers | author_clean: 1,756 written forms are 1,756 names; 0 papers changed; forms treated as one when they differ only by capitals, spacing, accents`\
`#> 4                                                                                                                                                                         keywords: 2,286 keywords from 2,286 written forms, 760 papers changed`\
`#> 5                                                                                                                                                                                                                                  switched off`\
`#> 6                                                                                                                                                                                                                                  switched off`

No record of the venue data is a duplicate, no author name is rewritten,
and the keywords of all 760 papers are rewritten in capitals. With
`output = "data"` the same call returns the cleaned bibliography.

\
`ct_clean`` ``<-`` `[`data_clean`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)`(``ct``, countries ``=`` ``FALSE``, institutions ``=`` ``FALSE``)`\
`#> data_clean: 760 papers`\
`#>   duplicates removed: 0 (0.0%)`\
`#>   author names unified in 0 (0.0%)`\
`#>   keywords unified in 760 (100.0%)`

## Other shapes of a bibliography

Every verb of the package reads a tidy bibliography: one row per paper,
plain column names and an `id`.
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
makes one from a bibliometrix data frame,
[`data_bibliometrix()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
is the way back for bibliometrix and biblioshiny, and
[`data_bibnets()`](https://pak.dynasite.org/scientometrics/reference/data_bibnets.md)
takes the result of a reader of bibnets.
[`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
splits a field of several values into one row per paper and value, so
that the field can be counted or edited, and
[`data_wide()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
joins it back.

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

\
`tagged`` ``<-`` `[`data_bibliometrix`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)`(``ct``)``                              ``# bibliometrix tags (AU, DE, PY, ...)`\
`tidied`` ``<-`` `[`data_tidy`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)`(``tagged``)``                                  ``# and back to plain names`\
`rejoined`` ``<-`` `[`data_wide`](https://pak.dynasite.org/scientometrics/reference/data_long.md)`(``ct``, long ``=`` ``authorships``, field ``=`` ``"authors"``)``  ``# a long table joined back`

## Every call of the chapter

\
`# Read`\
`formats`` ``<-`` `[`data_formats`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)`(``)``                                         ``# the formats read`\
`works`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``works_file``, format ``=`` ``"openalex_json"``)``          ``# one export; format = "auto" detects it`\
`resolved`` ``<-`` `[`reference_resolve`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)`(``works``)``                              ``# OpenAlex references as text (online)`\
\
`# Check`\
`complete`` ``<-`` `[`data_completeness`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md)`(``ct``)``                                 ``# the share of papers missing each field`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``complete``, table ``=`` ``"completeness"``)``                     ``# every field`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``complete``, table ``=`` ``"key_fields"``)``                       ``# the fields the analyses need`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``complete``)``                                                    ``# its figure`\
\
`# Several exports and duplicates`\
`both`` ``<-`` `[`data_merge`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)`(``venues ``=`` ``ct``, export ``=`` ``works``)``                   ``# stack exports under names`\
`pairs`` ``<-`` `[`data_duplicates`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)`(``both``)``                                    ``# candidate pairs`\
`checked`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``both``)``                                 ``# removed by the default rules`\
`checked`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``both``, prefer ``=`` ``"venues"``)``              ``# keep the record of one source`\
`checked`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``both``, rules ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"id"``, ``"doi"``, ``"abstract"``)``)``    ``# other rules`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``checked``, table ``=`` ``"rules"``)``                             ``# records removed by each rule`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``checked``, table ``=`` ``"removed"``)``                           ``# the records removed`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``checked``, table ``=`` ``"review"``)``                            ``# pairs left for review`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``checked``, table ``=`` ``"papers"``)``                            ``# the papers kept`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``checked``)``                                                     ``# records removed by rule and source`\
`corpus`` ``<-`` `[`data_deduplicate`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)`(``both``, prefer ``=`` ``"venues"``, output ``=`` ``"data"``)``   ``# the bibliography without duplicates`\
\
`# Years and search`\
`ct_years`` ``<-`` `[`data_filter`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)`(``ct``, include ``=`` ``2010``:``2025``)``                  ``# keep years; exclude = leaves out`\
`found`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``)``                     ``# any of the terms`\
`found`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"teacher*"``, ``"professional development"``)``)``   ``# every term`\
`found`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"teacher*"``, remove ``=`` ``"pre-service"``)``       ``# leave some out`\
`found`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``, fields ``=`` ``"title"``)``             ``# in some fields`\
`found`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"TITLE-ABS-KEY(unplugged) AND PUBYEAR > 2019"``)``   ``# as in Scopus`\
\
`# Clean`\
`named`` ``<-`` `[`author_clean`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)`(``ct``)``                                         ``# capitals, spacing, accents, identifiers`\
`named`` ``<-`` `[`author_clean`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)`(``ct``, include ``=`` ``"all"``, decisions ``=`` ``"authors.csv"``)``       ``# more kinds, and a sheet`\
`keyworded`` ``<-`` `[`keyword_clean`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)`(``ct``, include ``=`` ``"plurals"``, remove ``=`` ``"computational thinking"``)`\
`referenced`` ``<-`` `[`reference_clean`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)`(``ct``, include ``=`` ``"all"``, decisions ``=`` ``"references.csv"``)`\
`placed`` ``<-`` `[`institution_clean`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)`(``papers``)``                               ``# for exports that give addresses only`\
`located`` ``<-`` `[`country_extract`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)`(``papers``)``                                ``# for exports that give addresses only`\
`renamed`` ``<-`` `[`data_replace`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)`(``ct``, column ``=`` ``"authors"``, replace ``=`` ``"authors.csv"``)``    ``# apply a sheet's answers`\
`ct_clean`` ``<-`` `[`data_clean`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)`(``ct``, countries ``=`` ``FALSE``, institutions ``=`` ``FALSE``)``          ``# every conservative step`\
`report`` ``<-`` `[`data_clean`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)`(``ct``, countries ``=`` ``FALSE``, institutions ``=`` ``FALSE``, output ``=`` ``"report"``)`\
\
`# Other shapes`\
`tagged`` ``<-`` `[`data_bibliometrix`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)`(``ct``)``                                   ``# to bibliometrix`\
`tidied`` ``<-`` `[`data_tidy`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)`(``tagged``)``                                       ``# from bibliometrix`\
`authorships`` ``<-`` `[`data_long`](https://pak.dynasite.org/scientometrics/reference/data_long.md)`(``ct``, field ``=`` ``"authors"``)``                   ``# one row per paper and author`\
`rejoined`` ``<-`` `[`data_wide`](https://pak.dynasite.org/scientometrics/reference/data_long.md)`(``ct``, long ``=`` ``authorships``, field ``=`` ``"authors"``)``  ``# and back`

## References

Baas, J., Schotten, M., Plume, A., Côté, G., & Karimi, R. (2020). Scopus
as a curated, high-quality bibliometric data source for academic
research in quantitative science studies. *Quantitative Science Studies,
1*(1), 377–386. <https://doi.org/10.1162/qss_a_00019>

Fegley, B. D., & Torvik, V. I. (2013). Has large-scale named-entity
network analysis been resting on a flawed assumption? *PLoS ONE, 8*(7),
e70299. <https://doi.org/10.1371/journal.pone.0070299>

Isenberg, P., Isenberg, T., Sedlmair, M., Chen, J., & Möller, T. (2017).
Visualization as seen through its research paper keywords. *IEEE
Transactions on Visualization and Computer Graphics, 23*(1), 771–780.
<https://doi.org/10.1109/TVCG.2016.2598827>

Kim, J., & Diesner, J. (2016). Distortive effects of initial-based name
disambiguation on measurements of large-scale coauthorship networks.
*Journal of the Association for Information Science and Technology,
67*(6), 1446–1461. <https://doi.org/10.1002/asi.23489>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Milojević, S. (2013). Accuracy of simple, initials-based methods for
author name disambiguation. *Journal of Informetrics, 7*(4), 767–773.
<https://doi.org/10.1016/j.joi.2013.06.006>

Olensky, M., Schmidt, M., & van Eck, N. J. (2016). Evaluation of the
citation matching algorithms of CWTS and iFQ in comparison to the Web of
Science. *Journal of the Association for Information Science and
Technology, 67*(10), 2550–2564. <https://doi.org/10.1002/asi.23590>

Priem, J., Piwowar, H., & Orr, R. (2022). *OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts*
(arXiv:2205.01833). arXiv. <https://doi.org/10.48550/arXiv.2205.01833>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Strotmann, A., & Zhao, D. (2012). Author name disambiguation: What
difference does it make in author-based citation analysis? *Journal of
the American Society for Information Science and Technology, 63*(9),
1820–1833. <https://doi.org/10.1002/asi.22695>

Thor, A., Marx, W., Leydesdorff, L., & Bornmann, L. (2016). Introducing
CitedReferencesExplorer (CRExplorer): A program for reference
publication year spectroscopy with cited references standardization.
*Journal of Informetrics, 10*(2), 503–515.
<https://doi.org/10.1016/j.joi.2016.02.005>

van Eck, N. J., & Waltman, L. (2019). *Accuracy of citation data in Web
of Science and Scopus* (arXiv:1906.07011). arXiv.
<https://doi.org/10.48550/arXiv.1906.07011>
