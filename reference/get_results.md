# Take the tables of a result as data frames

`get_results()` returns the tables of any result of the package as base
data frames. Called with the result alone it returns the data frame
itself when the result holds one table, and a named list of data frames
when it holds several; with the name of a table it returns that table.
It answers two questions without reaching into the object: which tables
a result holds, and what is in each.

It takes four kinds of object. A single result (`scientometrics_result`,
from any verb) gives its own tables: the main table first, under the
name of what it holds (`"frequencies"`, `"trends"` ...), then its
further tables (`"tests"`, `"summary"` ...). A set of results, one per
field (`scientometrics_tables`, from a verb called without `table`), and
the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
give the main table of each result under the name of the result
(`"authors"`; `"frequencies_authors"` in an analysis), and each further
table under the name of the result and of the table joined by `_`
(`"distribution_authors_summary"`). A network built by
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
(`scientometrics_network`) gives `"nodes"`, `"edges"`, `"measures"`
(when centralities were computed), `"properties"` and `"construction"`.

## Usage

``` r
get_results(x, analysis = NULL, measure = NULL, table = NULL)
```

## Arguments

- x:

  A result of the package: a `scientometrics_result`, a
  `scientometrics_tables`, the result of a subject such as
  [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
  the result of
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  or a network built by
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md);
  or the list of tables `get_results()` itself returned, to take one of
  them by its name.

- analysis:

  The name of one table, as `summary(x)` lists the tables of a single
  result in its column `table`; for the result of a subject, such as
  [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
  the name of one of its analyses. Default `NULL`: every table.

- measure:

  For a table of indicators
  ([`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md),
  [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md),
  [`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)):
  the indicators or sections whose rows are wanted, such as
  `"concentration"` or `c("papers", "references")`, as
  `plot(x, measure = )` reads them. Default `NULL`: every row.

- table:

  For the result of a subject: another table of the analysis named, such
  as `"tests"`, in place of its main table. Default `NULL`.

## Value

Each table is a base data frame that also has the class
`scientometrics_table`, so that a Quarto or R Markdown document shows it
as a table (numbers rounded, long text shortened, a wide table
scrolling) and not as console text; in code it is a data frame like any
other. It holds every row; printed, it is shown by the rule of
[`print.scientometrics_table_list()`](https://pak.dynasite.org/scientometrics/reference/print.scientometrics_table_list.md),
as the result itself is: whole up to 50 rows, a longer one to its first
20 rows (or the `n` asked for) with the call that shows them all,
`print(x, n = "all")`. With `x` alone: for a single result that holds
one table, that data frame; for a single result that holds several
tables, and for every other kind of result (a set of results, an
analysis, a network, the result of a subject), a named list of data
frames, one per table, named as above. With `analysis`, the one data
frame of that name, as the verb made it: for a single result, one row
per entry, year or measure, as the help of the verb describes. Raises
`scientometrics_bad_input` when `x` is not a result of the package, when
`table` is not one non-empty string, when `x` has no table of that name
(the message lists the names there are), or when `measure` is given for
a table without indicators or names no indicator or section.

## See also

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) for the
main table of one result;
[scientometrics_result](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
and
[scientometrics_tables](https://pak.dynasite.org/scientometrics/reference/scientometrics_tables.md)
for the methods of the results.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
  PY = c(2020, 2020, 2021, 2022),
  TC = c(10, 0, 5, 2)
)
# One table: the data frame itself.
top <- author_descriptives(papers)
get_results(top)
#>  rank   name papers percent_papers first_year last_year active_years citations
#>     1  KIM J      3             75       2020      2021            2        15
#>     2  LEE A      2             50       2020      2021            2        15
#>     3  CHO M      1             25       2022      2022            1         2
#>     3 PARK S      1             25       2021      2021            1         5
#>  citations_per_paper uncited_percent h_index percent_total cumulative_percent
#>                  5.0        33.33333       2      42.85714           42.85714
#>                  7.5         0.00000       2      28.57143           71.42857
#>                  2.0         0.00000       1      14.28571           85.71429
#>                  5.0         0.00000       1      14.28571          100.00000
#>  papers_fractional
#>          1.8333333
#>          0.8333333
#>          1.0000000
#>          0.3333333
# Several tables: a named list, or one of them by name.
spread <- citation_distribution(papers)
tables <- get_results(spread)
names(tables)
#> [1] "distribution" "summary"     
get_results(spread, analysis = "summary")
#>  measure     value
#>        n  4.000000
#>     mean  4.250000
#>       sd  4.349329
#>   median  3.500000
#>      q25  1.500000
#>      q75  6.250000
#>      p90  8.500000
#>      p99  9.850000
#>      max 10.000000
# The analyses of a subject: each table is named by its analysis.
writers <- authors(papers, analysis = c("descriptives", "trends"))
tables <- get_results(writers)
names(tables)
#> [1] "descriptives" "trends"      
get_results(writers, analysis = "trends")
#>  year   name papers percent rank citations_per_paper
#>  2020  KIM J      2     100    1                   5
#>  2021  KIM J      1     100    1                   5
#>  2022  KIM J      0       0   NA                  NA
#>  2020  LEE A      1      50    2                  10
#>  2021  LEE A      1     100    1                   5
#>  2022  LEE A      0       0   NA                  NA
#>  2020  CHO M      0       0   NA                  NA
#>  2021  CHO M      0       0   NA                  NA
#>  2022  CHO M      1     100    1                   2
#>  2020 PARK S      0       0   NA                  NA
#>  2021 PARK S      1     100    1                   5
#>  2022 PARK S      0       0   NA                  NA
```
