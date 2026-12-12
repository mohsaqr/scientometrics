# Read the country of each author from the addresses

`country_extract()` reads the country at the end of each address of a
bibliography and adds two columns: `country`, in which a country is
written once for every author who is there, and `corresponding_country`,
the corresponding author's. A Scopus or Web of Science record states
addresses, not countries, so this is the step that the country counts of
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
and
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
need. An ending that is not the name of a country is left out and
reported.

## Usage

``` r
country_extract(
  data,
  corresponding = TRUE,
  infer = TRUE,
  known = NULL,
  sep = ";",
  replace = FALSE,
  span = NULL,
  drop = NULL,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography with `addresses` (`C1`), as
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  returns it, or a bibliometrix data frame.

- corresponding:

  `TRUE` (default) or `FALSE`: add the corresponding author's country as
  well.

- infer:

  `TRUE` (default) or `FALSE`: with `corresponding = TRUE`, give a paper
  without a country in its correspondence address the country of its
  first address. `FALSE` leaves it `NA`.

- known:

  A character vector of further names to accept as countries, beside the
  list the package holds. Default `NULL`.

- sep:

  The separator of the addresses of a paper, one string. Default `";"`.

- replace:

  `FALSE` (default) or `TRUE`. `FALSE` keeps the countries a database
  states author by author, and any other country where the addresses
  give none. `TRUE` reads the addresses of every paper and replaces what
  the data held.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

The bibliography, tidy (a base `data.frame`, one row per paper), with
four columns added, or written again when present: `country`;
`country_source` (`"authors"` for countries a database states author by
author, `"addresses"` for countries read here, `"stated"` for other
countries the data held, `NA` for a paper without a country);
`corresponding_country`; and `corresponding_country_inferred` (`FALSE`
for a country stated for the corresponding author, `TRUE` for one
inferred, `NA` for a paper without one). With `corresponding = FALSE`
the last two are left as they are. A paper with no country found has
`NA`. Messages say what `country` holds, count what was read and what
was kept, and show up to three addresses whose ending is not a country.
Raises `scientometrics_bad_input` for a bad `data`, `corresponding`,
`infer`, `known`, `sep` or `replace`, and when there is no `addresses`
column.

## Details

The country of an address is its last part after a comma, without a
final full stop; a United States address of Web of Science that ends in
a state and a postcode (`"Stanford, CA 94305 USA"`) gives `USA`. It is a
country when it is, in any capitals, one of the names the package holds
(the countries, some territories, and the short forms Web of Science and
PubMed write, such as `Peoples R China`) or one of `known`. A country is
written under one name whatever the database: `USA` and `United States`
are `United States`; `England`, `Scotland`, `Wales` and
`Northern Ireland` are `United Kingdom`. Names are kept as written:
`Turkey` and `Türkiye` stay two names, as do `USA` and `United States`.

`country` has one entry per author, in the order of `authors`: for three
authors in Switzerland, Germany and Germany it is
`Switzerland; Germany; Germany`. It is what fractional counting shares a
paper among (`country_descriptives(counting = "fractional")`). An author
at addresses in two countries has both (`Finland | Sweden`); an author
without a stated country has an empty entry. That needs the data to
state which author is at which address (the columns
`authors_with_addresses` and `authors_short`, which
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
makes where the export states it; see its help). Without them `country`
has one entry per address, in the order of the addresses, and a message
says so.

`corresponding_country` is the country of the correspondence address:
the part of `correspondence` before `email:`, read as an address. It is
the measure bibliometrix uses and the default way of counting countries.
A paper without a country there takes the country of its first address
(`infer = TRUE`), and the message counts how many were inferred. The
first address is usually, but not always, the corresponding author's: in
one Scopus corpus of 5,602 papers that state both, they agreed in 97
percent of them. `corresponding_country_inferred` says for each paper
which of the two it is.

Countries a database states author by author are evidence that a list of
addresses cannot better, and are kept. A record of the OpenAlex API
(JSON) names the countries of each author and flags the corresponding
author
([`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
marks it `"authors"` in `country_source`): its `country` and
`corresponding_country` stay as read, and the addresses are read only
for a paper that has no country. One entry is filled inside such a list:
that of an author without a country, where the data states which author
is at which address and lists as many authors. A corresponding country
that was itself inferred (OpenAlex flags no corresponding author in some
records, and
[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
then takes the first author with a country) gives way to a
correspondence address that states one. Other countries the data holds
(Dimensions and the OpenAlex CSV list them by organisation, not by
author) are replaced by what the addresses give and stay where the
addresses give nothing. `country_source` says for each paper where its
countries come from. Countries read from the addresses by an earlier
call are read again, so calling the function twice gives what calling it
once gives. `replace = TRUE` reads the addresses of every paper instead.

## See also

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md);
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
and
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md),
which count the countries;
[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md),
which runs this step.

## Examples

``` r
papers <- data_tidy(data.frame(
  addresses = c("University of Eastern Finland, Joensuu, Finland; UPM, Madrid, Spain",
                "Stockholm University, Stockholm, Sweden"),
  correspondence = c(paste("M. Saqr; University of Eastern Finland, Joensuu, Finland;",
                           "email: m@example.org"), NA)
))
country_extract(papers)
#> country_extract: the data does not state which author is at which address: `country` has one entry per address, not per author; 2 of 2 papers have a country
#> country_extract: `corresponding_country`: from the correspondence address in 1 papers, inferred from the first address in 1, missing in 0
#>       id                                                           addresses
#> 1 P00001 University of Eastern Finland, Joensuu, Finland; UPM, Madrid, Spain
#> 2 P00002                             Stockholm University, Stockholm, Sweden
#>                                                                   correspondence
#> 1 M. Saqr; University of Eastern Finland, Joensuu, Finland; email: m@example.org
#> 2                                                                           <NA>
#>          country country_source corresponding_country
#> 1 Finland; Spain      addresses               Finland
#> 2         Sweden      addresses                Sweden
#>   corresponding_country_inferred
#> 1                          FALSE
#> 2                           TRUE
country_extract(papers, corresponding = FALSE)
#> country_extract: the data does not state which author is at which address: `country` has one entry per address, not per author; 2 of 2 papers have a country
#>       id                                                           addresses
#> 1 P00001 University of Eastern Finland, Joensuu, Finland; UPM, Madrid, Spain
#> 2 P00002                             Stockholm University, Stockholm, Sweden
#>                                                                   correspondence
#> 1 M. Saqr; University of Eastern Finland, Joensuu, Finland; email: m@example.org
#> 2                                                                           <NA>
#>          country country_source
#> 1 Finland; Spain      addresses
#> 2         Sweden      addresses
# A name the list does not hold is accepted when it is given.
address <- data.frame(addresses = "Station, Ross Island, Antarctica")
station <- data_tidy(address)
country_extract(station, known = "Antarctica")
#> country_extract: the data does not state which author is at which address: `country` has one entry per address, not per author; 1 of 1 papers have a country
#> country_extract: `corresponding_country`: from the correspondence address in 0 papers, inferred from the first address in 1, missing in 0
#>       id                        addresses    country country_source
#> 1 P00001 Station, Ross Island, Antarctica Antarctica      addresses
#>   corresponding_country corresponding_country_inferred
#> 1            Antarctica                           TRUE
# Countries stated author by author are kept; `replace = TRUE` reads the addresses instead.
stated <- data_tidy(data.frame(addresses = "Aalto University, Espoo, Finland",
                               country = "Finland; Sweden", country_source = "authors"))
country_extract(stated)
#> country_extract: the data does not state which author is at which address: `country` has one entry per address, not per author; 1 of 1 papers have a country
#> country_extract: the countries the data states are kept in 1 of 1 papers (1 of them stated author by author), and the addresses are read for the others (`country_source`); `replace = TRUE` reads every paper's addresses
#> country_extract: `corresponding_country`: from the correspondence address in 0 papers, inferred from the first address in 1, missing in 0
#>       id                        addresses         country country_source
#> 1 P00001 Aalto University, Espoo, Finland Finland; Sweden        authors
#>   corresponding_country corresponding_country_inferred
#> 1               Finland                           TRUE
country_extract(stated, replace = TRUE)
#> country_extract: the data does not state which author is at which address: `country` has one entry per address, not per author; 1 of 1 papers have a country
#> country_extract: `corresponding_country`: from the correspondence address in 0 papers, inferred from the first address in 1, missing in 0
#>       id                        addresses country country_source
#> 1 P00001 Aalto University, Espoo, Finland Finland      addresses
#>   corresponding_country corresponding_country_inferred
#> 1               Finland                           TRUE
```
