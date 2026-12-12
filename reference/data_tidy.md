# Give a bibliography plain column names and an id for every paper

`data_tidy()` turns a bibliometrix data frame (`AU`, `DE`, `PY`, ...) or
a data frame with list-columns into the one shape every verb of this
package works on: one row per paper, plain columns under plain names,
and an `id` for every paper. `data_bibliometrix()` is the way back, for
bibliometrix and biblioshiny. The verbs also take a bibliometrix data
frame as it is; the cleaners return tidy data whatever they were given.

## Usage

``` r
data_tidy(data)

data_bibliometrix(data, span = NULL, drop = NULL, verbose = FALSE)
```

## Arguments

- data:

  A data frame with one row per paper: a bibliometrix data frame, a tidy
  bibliography, or the result of
  [`bibnets::read_biblio()`](https://rdrr.io/pkg/bibnets/man/read_biblio.html).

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

`data_tidy()`: a base `data.frame`, one row per paper, `id` first and
then the other columns in their order, with no list-column and no row
names. `data_bibliometrix()`: a data frame of class
`c("bibliometrixDB", "data.frame")`, one row per paper, under
bibliometrix's tags, with `id` kept beside them. Raises
`scientometrics_bad_input` when `data` is not a data frame with at least
one row, and (in `data_tidy()`) when an `id` it holds is missing or
repeated; `scientometrics_column_conflict` (which is also a
`scientometrics_bad_input`) when a field is given under both its names
with different values.

## Details

Each bibliometrix tag is renamed by one fixed table: `AU` is `authors`,
`AF` `authors_full`, `DE` `keywords`, `ID` `keywords_plus`, `AU_UN`
`institutions`, `AU1_UN` `institution`, `AU_CO` `country`, `AU1_CO`
`corresponding_country`, `PY` `year`, `SO` `journal`, `JI`
`journal_short`, `DT` `type`, `TC` `cited_by_count`, `CR` `references`,
`TI` `title`, `AB` `abstract`, `DI` `doi`, `SR` `label`, `C1`
`addresses`, `RP` `correspondence`, `LA` `language`, `DB` `database` and
`UT` `source_id`. A tag followed by `_ORIGINAL` or `_ID` is renamed the
same way (`AU_ORIGINAL` is `authors_original`). A column the table does
not know keeps its name.

A field given under both names (`authors` and `AU`, `year` and `PY`,
`authors_original` and `AU_ORIGINAL`) is one field. When the two columns
hold the same values (a number and the same number as text are the same)
they are one column, at the place of the first and under the tidy name.
When they differ, nothing says which is the field, and the data is
refused with an error of class `scientometrics_column_conflict`: remove
or rename one of them. The verbs and the cleaners follow the same rule,
so the result is the same whether the data is tidied first or not, and
whatever the order of the two columns. Two columns under one and the
same name are kept, the second with `.1` after its name
([`make.unique()`](https://rdrr.io/r/base/make.unique.html)).

A list-column is written as text, its values joined by `"; "` and its
missing values dropped; a cell with no value is `NA`. A `";"` inside one
of the references of such a list would part it in two, so it is written
`","`, and `"%3B"` inside a DOI. Every other column is kept as it is.
The `id` is made here, `P00001`, `P00002`, ... in the order of the rows,
unless the data has one, which is then kept.
[`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
gives one row per value of a field of several values.

`data_bibliometrix()` renames the tidy columns back to their tags (and
`authors_original` to `AU_ORIGINAL`, `authors_id` to `AU_ID`, by the
same table), writes the fields `AU`, `AF`, `DE`, `ID`, `AU_UN`,
`AU1_UN`, `AU_CO`, `AU1_CO`, `SO`, `JI`, `DT`, `TI` and `SR` in capitals
with `";"` between values (bibliometrix compares in capitals), takes
`SR` from `id` when the data has no label, and sets the row names to
`SR` when every `SR` is present and different.

## See also

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
to read exports into this shape;
[`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
and
[`data_wide()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
for one row per value;
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## Examples

``` r
M <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "TEDRE M"),
  DE = c("LEARNING ANALYTICS;MOOCS", "COMPUTING EDUCATION"),
  PY = c(2023, 2024),
  SO = c("COMPUTERS AND EDUCATION", "ACM TRANSACTIONS ON COMPUTING EDUCATION"),
  TC = c(41, 3)
)
papers <- data_tidy(M)
papers
#>       id               authors                 keywords year
#> 1 P00001 SAQR M;LOPEZ-PERNAS S LEARNING ANALYTICS;MOOCS 2023
#> 2 P00002               TEDRE M      COMPUTING EDUCATION 2024
#>                                   journal cited_by_count
#> 1                 COMPUTERS AND EDUCATION             41
#> 2 ACM TRANSACTIONS ON COMPUTING EDUCATION              3
author_descriptives(papers)
#> Authors: 3 of 3
#>  rank           name papers percent_papers first_year last_year active_years
#>     1 LOPEZ-PERNAS S      1             50       2023      2023            1
#>     1         SAQR M      1             50       2023      2023            1
#>     1        TEDRE M      1             50       2024      2024            1
#>  citations citations_per_paper uncited_percent h_index percent_total
#>         41                  41               0       1         33.33
#>         41                  41               0       1         33.33
#>          3                   3               0       1         33.33
#>  cumulative_percent papers_fractional
#>               33.33               0.5
#>               66.67               0.5
#>              100.00               1.0
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
data_bibliometrix(papers)
#>            id                    AU                       DE   PY
#> P00001 P00001 SAQR M;LOPEZ-PERNAS S LEARNING ANALYTICS;MOOCS 2023
#> P00002 P00002               TEDRE M      COMPUTING EDUCATION 2024
#>                                             SO TC     SR
#> P00001                 COMPUTERS AND EDUCATION 41 P00001
#> P00002 ACM TRANSACTIONS ON COMPUTING EDUCATION  3 P00002
```
