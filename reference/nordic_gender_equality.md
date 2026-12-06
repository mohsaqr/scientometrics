# Gender equality in the research of the Nordic countries

A second bibliography that ships with the package, for the chapter on
gender and for examples about it: 3,410 works on gender equality with an
author at an institution in Denmark, Finland, Iceland, Norway or Sweden,
published from 1965 to 2026. It was exported from the works page of
openalex.org on 6 December 2026 and read by
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md).

Of the works, 2,641 are articles, 499 book chapters, 116 preprints, 105
conference papers and 49 reviews. An author in Sweden is on 1,641 of
them, in Norway on 726, in Denmark on 677, in Finland on 598 and in
Iceland on 19. 1,970 works have an abstract and 2,775 a reference list.

The data is what OpenAlex holds, and is not perfect: the keywords are
those OpenAlex assigns, a name may be written in two ways, the
references are OpenAlex identifiers of works, not written out, and 2026
is not complete. It is a set to learn on, not a census of the field.

## Usage

``` r
nordic_gender_equality
```

## Format

A tidy bibliography
([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)):
a data frame with 3,410 rows, one per work, and 23 columns:

- id:

  The number of the work in the data.

- source_id:

  The OpenAlex identifier of the work.

- title, abstract:

  The title and the abstract.

- year, publication_date:

  The year and the date of publication.

- journal, issn:

  The source and its ISSNs.

- type:

  `"article"`, `"book-chapter"`, `"preprint"`, `"conference-paper"` or
  `"review"`.

- language:

  The language, as a two-letter code.

- authors:

  The authors, full names, separated by `"; "`.

- author_ids, orcids:

  The OpenAlex identifier and the ORCID of each author, in the order of
  the authors.

- institutions:

  The institution of each author, in the order of the authors.

- country, country_codes:

  The country of each author, in the order of the authors, by name and
  by two-letter code.

- keywords, topics:

  The keywords and the topics OpenAlex assigns to the work.

- references:

  The cited works, as OpenAlex identifiers.

- cited_by_count:

  The citations OpenAlex counted on the day the data was taken.

- doi:

  The DOI.

- open_access, funding_details:

  The open-access status and the funders.

## Source

OpenAlex (<https://openalex.org>), whose data is dedicated to the public
domain (CC0). The export and the script that builds the data are in
`data-raw/` in the source of the package.

## References

Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts.
[doi:10.48550/arXiv.2205.01833](https://doi.org/10.48550/arXiv.2205.01833)

## Examples

``` r
papers <- nordic_gender_equality
assigned <- gender_infer(papers)
#> gender_infer: 2 names are written twice on a paper; each counts once
#> gender_infer: 5,069 of 6,818 authors assigned (74.3%), 7,943 of 10,415 authorships (76.3%); threshold 0.95; not assigned:     3 a group, not a person,   362 below the threshold,    99 initials only, 1,285 not in the name list
#> gender_infer: `gender` has one entry per author, in the order of the authors
women <- gender_authorship(assigned)
#> gender_authorship: 2 names are written twice on a paper; each counts once
women
#> Women among authorships: 71.4% of the 76.3% assigned a gender by name
#>  position authorships assigned percent_assigned women  men percent_women
#>       all       10415     7943            76.27  5675 2268         71.45
#>     first        2078     1590            76.52  1202  388         75.60
#>      last        2078     1606            77.29  1174  432         73.10
#>    middle        4927     3727            75.64  2480 1247         66.54
#>      sole        1332     1020            76.58   819  201         80.29
#>  percent_women_fractional
#>                     75.34
#>                        NA
#>                        NA
#>                        NA
#>                        NA
#> 
#> years:
#>  year authorships assigned percent_assigned women men percent_women
#>  1965           1        1           100.00     0   1          0.00
#>  1972           3        2            66.67     2   0        100.00
#>  1976           1        1           100.00     0   1          0.00
#>  1978           1        1           100.00     1   0        100.00
#>  1982           2        1            50.00     1   0        100.00
#>  1983           1        1           100.00     1   0        100.00
#>  1984           1        0             0.00     0   0            NA
#>  1985           2        1            50.00     1   0        100.00
#>  1986           2        2           100.00     1   1         50.00
#>  1987           2        2           100.00     2   0        100.00
#>  1988           1        0             0.00     0   0            NA
#>  1989           4        2            50.00     1   1         50.00
#>  1990           4        3            75.00     3   0        100.00
#>  1991          11        7            63.64     5   2         71.43
#>  1992           1        1           100.00     1   0        100.00
#>  1993           3        2            66.67     0   2          0.00
#>  1994           6        5            83.33     5   0        100.00
#>  1995           3        1            33.33     1   0        100.00
#>  1996          16       10            62.50    10   0        100.00
#>  1997           6        6           100.00     4   2         66.67
#>  1998          13       10            76.92     9   1         90.00
#>  1999          10        7            70.00     5   2         71.43
#>  2000          17        9            52.94     6   3         66.67
#>  2001          17       11            64.71     6   5         54.55
#>  2002          25       19            76.00    15   4         78.95
#>  2003          30       23            76.67    17   6         73.91
#>  2004          23       18            78.26    11   7         61.11
#>  2005          52       42            80.77    30  12         71.43
#>  2006          64       50            78.12    38  12         76.00
#>  2007          97       72            74.23    60  12         83.33
#>  2008          61       43            70.49    30  13         69.77
#>  2009         120       92            76.67    71  21         77.17
#>  2010         109       83            76.15    63  20         75.90
#>  2011         205      156            76.10   116  40         74.36
#>  2012         202      147            72.77   110  37         74.83
#>  2013         206      149            72.33   107  42         71.81
#>  2014         226      170            75.22   116  54         68.24
#>  2015         268      207            77.24   152  55         73.43
#>  2016         327      247            75.54   184  63         74.49
#>  2017         485      374            77.11   272 102         72.73
#>  2018         405      314            77.53   218  96         69.43
#>  2019         545      412            75.60   296 116         71.84
#>  2020         860      664            77.21   451 213         67.92
#>  2021         858      675            78.67   494 181         73.19
#>  2022        1056      787            74.53   562 225         71.41
#>  2023        1093      851            77.86   569 282         66.86
#>  2024        1298      985            75.89   717 268         72.79
#>  2025         779      585            75.10   407 178         69.57
#>  2026         891      691            77.55   503 188         72.79
#> 
#> authors:
#>                       author papers     gender
#>              Johanna Kantola     40     female
#>                 Anna Elomaki     31     female
#>           Ann-Zofie Duvander     28 unassigned
#>                   Birte Siim     25 unassigned
#>                  Mari Teigen     24     female
#>  Evanthia Kalpazidou Schmidt     20     female
#>                Berit Brandth     19     female
#>               Hanna Ylostalo     19     female
#>                 Petra Ahrens     18     female
#>               Lena Wangnerud     17     female
#>                    Ann Ohman     16     female
#>       Lise Rolandsen Agustin     16     female
#>               Malin Ronnblom     16 unassigned
#>             Anette Borchorst     14     female
#>       Oystein Gullvag Holter     14 unassigned
#>               Drude Dahlerup     13 unassigned
#>              Elin Bjarnegard     13     female
#>                  Elin Kvande     13     female
#>                Maria Jansson     13     female
#>      Paula Koskinen Sandberg     13     female
#> ... 6,798 more rows; print(x, n = "all") shows every row, get_results(x, "authors") is the table
```
