# Compute all descriptive tables of a corpus

`data_descriptives()` computes the descriptive analyses of a corpus in
one call and stores the results in one object: the description of the
corpus, annual production and growth, collaboration, the most cited
papers, Lotka's and Bradford's laws, the h-index, and, for each field,
the description of the entries, frequencies, thresholds, concentration,
distribution and trends.

## Usage

``` r
data_descriptives(
  data,
  fields = NULL,
  n = 20,
  min_papers = c(1, 2, 5, 10, 20, 50, 100),
  share = c(0.01, 0.05, 0.1),
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  cores = 1,
  sep = ";",
  span = NULL,
  every = NULL,
  remove = NULL,
  cited = NULL,
  seed = NULL,
  verbose = FALSE,
  drop = NULL,
  plot = FALSE
)

# S3 method for class 'scientometrics_analysis'
as.data.frame(x, row.names = NULL, optional = FALSE, ..., table = "describe")

# S3 method for class 'scientometrics_analysis'
summary(object, analysis = NULL, ...)

# S3 method for class 'scientometrics_analysis'
print(x, detailed = FALSE, n = NULL, ...)

# S3 method for class 'scientometrics_analysis'
plot(x, table = NULL, detailed = FALSE, combined = TRUE, n = NULL, ...)
```

## Arguments

- data:

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- fields:

  Fields with tables of entries: any of `"sources"`, `"authors"`,
  `"institutions"`, `"countries"`, `"keywords"`, `"keywords_plus"` and
  `"document_types"`. Default `NULL`, all fields in the data. The other
  tables are computed for any value of `fields`.

- n:

  For `data_descriptives()`, number of entries or papers in each
  ranking; a positive integer, `Inf` or `"all"`. Default 20. The table
  of Bradford's law has 20 sources for any value of `n`. For
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), number of
  papers and entries per field in the overview; default `NULL`, all
  stored.

- min_papers:

  Thresholds of the number of papers, for
  [`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md);
  positive integers. Default `c(1, 2, 5, 10, 20, 50, 100)`.

- share:

  Proportions of the most frequent entries, for
  [`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md),
  above 0 and at most 1. Default `c(0.01, 0.05, 0.10)`.

- current_year:

  Last year of the citation period, for the citations per year and the
  m-index; an integer. Default: the current calendar year.

- references:

  Whether to count the cited references, the slowest measure in a large
  corpus. Default `TRUE`.

- cores:

  Number of parallel processes; a positive integer. Default 1. The
  results do not depend on `cores`. On Windows, one process is used.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- every:

  Length in years of periods, such as `10` for decades; a positive
  integer. The description of the corpus and the frequencies of each
  field are then also given by period. Default `NULL`, no tables by
  period.

- remove:

  Values excluded from the tables of entries, such as the search terms
  of the study: a character vector, or a data frame, .xlsx or .csv file
  with the values in the first column. Whole values are matched,
  ignoring case and repeated spaces. The h-index, the dominance factor,
  Lotka's and Bradford's laws and the table of international
  collaboration include all entries. Default `NULL`.

- cited:

  References of the papers, for papers read without references: the
  table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  read with `id` and matched to `data` by `id`. The table excludes
  references of papers without a year. Default `NULL`, the references in
  `data`.

- seed:

  Seed of the simulation test of Lotka's law
  ([`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md));
  a non-negative integer, or `NULL` for a seed drawn from the random
  state of the session (reproduced by
  [`set.seed()`](https://rdrr.io/r/base/Random.html) before the call).
  Default `NULL`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figures as well: `FALSE` (default) or `TRUE`.

- x, object:

  A `scientometrics_analysis`.

- row.names, optional:

  Unused; arguments of the generic.

- ...:

  For [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), arguments of
  the methods of the tables.

- table:

  Name of one table, as listed by `summary(x)`, such as `"lotka"` or
  `"frequencies_authors"`. Default `"describe"` for
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html), and
  `NULL`, the overview, for
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html).

- analysis:

  For [`summary()`](https://rdrr.io/r/base/summary.html), one part of
  the analysis: `"corpus"`, `"citations"` or a field, such as
  `"authors"`. Default `NULL`, a list of all tables.

- detailed:

  For [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), whether to
  show all tables or figures. Default `FALSE`, the overview: the
  description or annual production of the corpus, the most cited papers
  and the most frequent entries of each field.

- combined:

  For the overview of
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), whether to
  draw the fields as panels of one figure. Default `TRUE`; `FALSE` draws
  one figure per field.

## Value

`data_descriptives()` returns a `scientometrics_analysis` with the parts
`"corpus"`, `"citations"` and one per field. Each table is a
`scientometrics_result`.

- `get_results(x)`: all tables, as a named list of data frames;
  `get_results(x, "lotka_fit")`: one of them.

- `keyword_descriptives(x)`, `field_growth(x)` and the other functions
  of the analyses: the stored result, without computation.

- `summary(x)`: a data frame with one row per table and the columns
  `part`, `table` (name), `result` (type), `what` (field), `rows` and
  `title`; `summary(x, "authors")`: the tables of one part.

- `as.data.frame(x, table = )`: the main data frame of one table.

- `print(x)`: `x`, invisibly.

- `plot(x)`: the figures, invisibly, as a named list of `ggplot`
  objects; `plot(x, table = )`: the `ggplot` of one table.

## Details

Each table is the result of the function of the analysis, listed under
See Also, and the estimators are defined on the page of that function.
The default values of these functions apply to all other arguments.
Tables without the required columns are omitted, with a message.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no paper in
  `span`; years that are not integers; unknown table or part; `cited`
  with references in `data`, or without a common `id`.

- Error `scientometrics_parallel_failed`: failure of a parallel process.

- Warning `scientometrics_no_converge`: no convergence of a model.

- Warning `scientometrics_serial`: `cores` above 1 on Windows.

- Message: tables omitted, with the reason; number of entries excluded
  by `remove`; fewer processes than `cores`, for lack of memory; tables
  without a figure, for `plot(x, detailed = TRUE)`.

## See also

[`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md),
[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md),
[`citation_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md),
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md),
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md),
[`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md),
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md),
[`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md),
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md),
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md),
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
and
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
for the analyses;
[`plot_save()`](https://pak.dynasite.org/scientometrics/reference/plot_save.md)
to save the figures.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C"),
  PY = c(2020, 2020, 2021, 2022, 2022),
  TC = c(10, 0, 5, 2, 1),
  DE = c("CHATBOT; LEARNING", "CHATBOT", NA, "LEARNING; TUTORING", "CHATBOT")
)
report <- data_descriptives(papers, current_year = 2026)
#> data_descriptives: 2 table(s) left out: `data` has no column(s) `label` (SR); bibliometrix::metaTagExtraction() adds SR; `data` has no column(s) `corresponding_country` (AU1_CO), `country` (AU_CO); country_extract() adds the countries
report
#> Analysis of 5 papers
#> 
#> 5 papers, 2020 to 2022
#> 
#> Corpus
#>   Papers                                                   5
#>   First year                                            2020
#>   Last year                                             2022
#>   Years with papers                                        3
#>   Median year                                           2021
#>   Peak year                                             2020
#>   Papers in the peak year                                  2  40.0%
#>   Sources                                                  3
#> 
#> Growth
#>   Papers per year, median                                  2
#>   Papers per year, mean                                    2
#>   Growth per year, % (95% CI -98.8 to 8057.8)             -0
#>   Doubling time, years (95% CI 0.2 to none)             none
#> 
#> Authors
#>   Authors                                                  5
#>   Authors per paper, mean                               1.80
#>   Authors per paper, median                                2
#>   Largest team                                             3
#>   Single-authored papers                                   2  40.0%
#>   Authors with one paper                                   3  60.0%
#> 
#> Content
#>   Author keywords                                          3
#>   Author keywords per paper that has them, mean         1.50
#>   Papers without author keywords                           1  20.0%
#> 
#> Citations
#>   Citations                                               18
#>   Citations per paper, mean                             3.60
#>   Citations per paper, median                              2
#>   Citations per paper per year since publication, mean  0.57
#>   Uncited papers                                           1  20.0%
#>   h-index of the corpus                                    2
#>   Citations of the most cited 10% of papers               10  55.6%
#> 
#> Completeness
#>   Papers with authors                                      5  100.0%
#>   Papers with a year                                       5  100.0%
#>   Papers with a source                                     5  100.0%
#>   Papers with author keywords                              4  80.0%
#>   Papers with a citation count                             5  100.0%
#> 
#> Sources: 3 of 3      papers     %  citations  h
#>   1 JOURNAL A             3  60.0         12  2
#>   2 JOURNAL B             1  20.0          5  1
#>   3 JOURNAL C             1  20.0          1  1
#> 
#> Authors: 5 of 5      papers     %  citations  h
#>   1 KIM J                 4  80.0         16  2
#>   2 LEE A                 2  40.0         15  2
#>   3 CHO M                 1  20.0          2  1
#>   4 PARK S                1  20.0          5  1
#>   5 RAO P                 1  20.0          1  1
#> 
#> Keywords: 3 of 3      papers     %  citations  h
#>   1 CHATBOT                3  60.0         11  1
#>   2 LEARNING               2  40.0         12  2
#>   3 TUTORING               1  20.0          2  1
#> 
#> Every table in full: print(x, detailed = TRUE). One part: summary(x, "authors"). Figures: plot(x). Parts: corpus, citations, sources, authors, keywords
```
