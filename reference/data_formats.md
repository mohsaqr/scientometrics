# List the bibliographic exports that can be read

`data_formats()` lists every database and export format that
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
reads, the name its `format` argument takes for it, and what the export
holds of the cited references. It answers two questions before a search
is exported: which export to choose, and whether the reference verbs
will have references to work on. `data_read(format = "auto")` tells
every one of these apart by itself, except `"generic"`, which is only
read when asked for.

## Usage

``` r
data_formats()
```

## Value

A base `data.frame`, one row per format: `format` (the value of
`data_read(format = )`), `database` (`"any"` for a format any source
writes), `export` (the export as the database names it) and
`references`: `"text"`, references as text, read by every reference
verb; `"text, rewritten"`, references the database gives as fields,
written as text in the Web of Science form, the export's own in
`references_raw`; `"identifiers"`, the identifiers of the cited works,
which
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
matches to the papers of the data but which hold no year;
`"identifiers when exported"`, the same when the export includes them;
`"none"`, the export has none; `"as written"`, whatever the file holds.
Raises no error: it takes no argument.

## See also

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)

## Examples

``` r
formats <- data_formats()
formats
#>              format         database
#> 1        scopus_csv           Scopus
#> 2     scopus_bibtex           Scopus
#> 3        scopus_ris           Scopus
#> 4     wos_plaintext   Web of Science
#> 5           wos_tab   Web of Science
#> 6         wos_excel   Web of Science
#> 7        wos_bibtex   Web of Science
#> 8           wos_ris   Web of Science
#> 9    dimensions_csv       Dimensions
#> 10 dimensions_excel       Dimensions
#> 11         lens_csv             Lens
#> 12         lens_ris             Lens
#> 13      lens_bibtex             Lens
#> 14     openalex_csv         OpenAlex
#> 15    openalex_json         OpenAlex
#> 16   pubmed_medline           PubMed
#> 17       pubmed_xml           PubMed
#> 18         cochrane Cochrane Library
#> 19    crossref_json         Crossref
#> 20           bibtex              any
#> 21              ris              any
#> 22          generic              any
#>                                                     export
#> 1                                                      CSV
#> 2                                                   BibTeX
#> 3                                                      RIS
#> 4                             Plain text file (field tags)
#> 5                                       Tab delimited file
#> 6                                                    Excel
#> 7                                                   BibTeX
#> 8                           RIS (other reference software)
#> 9                  CSV (also the bibliometric mapping CSV)
#> 10                                                   Excel
#> 11                                                     CSV
#> 12                                                     RIS
#> 13                                                  BibTeX
#> 14                                    CSV (the web export)
#> 15 JSON (the API's works, a page of results or JSON lines)
#> 16  PubMed / MEDLINE format (.nbib, .txt); also ERIC .nbib
#> 17                          XML (efetch, PubmedArticleSet)
#> 18                                    Plain text (CENTRAL)
#> 19                             JSON (the REST API's works)
#> 20                              BibTeX of any other source
#> 21                                 RIS of any other source
#> 22                    a table of named columns, by bibnets
#>                   references
#> 1                       text
#> 2                       text
#> 3                       text
#> 4                       text
#> 5                       text
#> 6                       none
#> 7                       text
#> 8                       none
#> 9            text, rewritten
#> 10           text, rewritten
#> 11               identifiers
#> 12                      none
#> 13                      none
#> 14 identifiers when exported
#> 15               identifiers
#> 16                      none
#> 17                      text
#> 18                      none
#> 19           text, rewritten
#> 20                as written
#> 21                as written
#> 22                as written
subset(formats, database == "Scopus")
#>          format database export references
#> 1    scopus_csv   Scopus    CSV       text
#> 2 scopus_bibtex   Scopus BibTeX       text
#> 3    scopus_ris   Scopus    RIS       text
```
