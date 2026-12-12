# List what each address became when its institution was read

`institution_list()` is the record of how
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
reads institutions from address text: one row per distinct address, the
part taken as its institution, the rule that picked it, and whether and
why the part is left out. It answers the questions a reader of the
cleaned institutions asks: where did this name come from, and which
addresses gave none? Nothing in the data is changed.

## Usage

``` r
institution_list(
  data,
  affiliations = "addresses",
  sep = ";",
  span = NULL,
  drop = NULL,
  verbose = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper.

- affiliations:

  The column of addresses. Default `"addresses"`; the bibliometrix tag
  `"C1"` is read too.

- sep:

  The separator of the addresses of a paper. Default `";"`.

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

A `data.frame` with one row per distinct address (as written, trimmed),
the addresses in most papers first, then in the order of the alphabet:
`address`; `institution`, the part taken, in capitals; `rule`, the kind
that picked it (`"university"`, `"college, academy or hospital"`,
`"institute or organisation"` or `"first part"`); `kept`, `FALSE` when
the default of
[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
leaves the part out; `reason`, why it is left out (`"a place"`,
`"the bare word"`, `"a unit or a title"`), else `NA`; `papers`, the
papers with the address; `country`, the last part of the address when it
is a country, else `NA`; and `several_countries`, `TRUE` when addresses
in more than one country give this institution.

Raises `scientometrics_bad_input` when `data` is not a data frame with
papers, when `affiliations` is not in it, and for an `affiliations` or
`sep` that is not one non-empty string.

## Details

The part taken is the first part of the address of the strongest kind: a
university, then a college, academy or hospital, then an institute or
another organisation; with none of these, the first part longer than
three letters (rule `"first part"`). A part is left out when it is a
place, a bare word such as `UNIVERSITY`, or, unless a word marks it as a
university, a unit or a title (`Department of Medicine`). The country of
an address is its last part when that is a country. An institution name
written in addresses from more than one country is flagged: one name may
be two institutions (`Queen's University` in Canada and in the United
Kingdom). A Web of Science list of authors in square brackets before an
address is dropped first.

## See also

[`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
which takes the institutions;
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
for the countries of the addresses.

## Examples

``` r
papers <- data_tidy(data.frame(addresses = c(
  paste("Department of Physics, Queen's University, Kingston, Canada",
        "Queen's University, Belfast, United Kingdom", sep = "; "),
  "Department of Medicine, Springfield, United States",
  "Queen's University, Belfast, United Kingdom")))
found <- institution_list(papers)
found
#>                                                       address
#> 1                 Queen's University, Belfast, United Kingdom
#> 2          Department of Medicine, Springfield, United States
#> 3 Department of Physics, Queen's University, Kingston, Canada
#>              institution       rule  kept            reason papers
#> 1     QUEEN'S UNIVERSITY university  TRUE              <NA>      2
#> 2 DEPARTMENT OF MEDICINE first part FALSE a unit or a title      1
#> 3     QUEEN'S UNIVERSITY university  TRUE              <NA>      1
#>          country several_countries
#> 1 United Kingdom              TRUE
#> 2  United States             FALSE
#> 3         Canada              TRUE
# The addresses that give no institution, and why.
subset(found, !kept)
#>                                              address            institution
#> 2 Department of Medicine, Springfield, United States DEPARTMENT OF MEDICINE
#>         rule  kept            reason papers       country several_countries
#> 2 first part FALSE a unit or a title      1 United States             FALSE
```
