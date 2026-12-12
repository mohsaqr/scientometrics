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
summary(report)
#>         part                  table           result      what rows
#> 1     corpus               describe         describe    corpus   33
#> 2     corpus             production            trend documents    3
#> 3     corpus                 growth           growth documents    7
#> 4     corpus          collaboration    collaboration   authors    4
#> 5  citations distribution_citations     distribution citations    5
#> 6    sources       describe_sources          entries   sources    3
#> 7    sources    frequencies_sources              top   sources    3
#> 8    sources     thresholds_sources        threshold   sources    7
#> 9    sources  concentration_sources        dominance   sources   10
#> 10   sources   distribution_sources     distribution   sources    2
#> 11   sources         trends_sources            trend   sources    9
#> 12   sources         hindex_sources           hindex   sources    3
#> 13   sources               bradford         bradford   sources    3
#> 14   authors       describe_authors          entries   authors    5
#> 15   authors    frequencies_authors              top   authors    5
#> 16   authors     thresholds_authors        threshold   authors    7
#> 17   authors  concentration_authors        dominance   authors   10
#> 18   authors   distribution_authors     distribution   authors    3
#> 19   authors         trends_authors            trend   authors   15
#> 20   authors         hindex_authors           hindex   authors    5
#> 21   authors       dominance_factor dominance_factor   authors    2
#> 22   authors                  lotka            lotka   authors    3
#> 23  keywords      describe_keywords          entries  keywords    3
#> 24  keywords   frequencies_keywords              top  keywords    3
#> 25  keywords    thresholds_keywords        threshold  keywords    7
#> 26  keywords concentration_keywords        dominance  keywords   10
#> 27  keywords  distribution_keywords     distribution  keywords    3
#> 28  keywords        trends_keywords            trend  keywords    9
#>                                                                          title
#> 1                                                       5 papers, 2020 to 2022
#> 2                                    Annual production: 5 papers, 2020 to 2022
#> 3                                       Growth of the production, 2020 to 2022
#> 4      Collaboration: 60.0% of 5 papers multi-authored, 1.80 authors per paper
#> 5               Citations per paper: 5 papers, mean 3.60, median 2, maximum 10
#> 6                                                              Sources: 3 of 3
#> 7                               Top sources: 3 of 3, 5 appearances in 5 papers
#> 8                     Sources with at least n papers: 3 entries, 5 appearances
#> 9                           Concentration of sources: 3 entries, 5 appearances
#> 10      Papers per entry of sources: 3 entries, mean 1.67, median 1, maximum 3
#> 11                           The 3 most frequent sources by year, 2020 to 2022
#> 12                                                  h-index of sources: 3 of 3
#> 13   Bradford's law: 3 sources; the core is 1 (33.3%) with 60.0% of the papers
#> 14                                                             Authors: 5 of 5
#> 15                              Top authors: 5 of 5, 9 appearances in 5 papers
#> 16                    Authors with at least n papers: 5 entries, 9 appearances
#> 17                          Concentration of authors: 5 entries, 9 appearances
#> 18      Papers per entry of authors: 5 entries, mean 1.80, median 1, maximum 4
#> 19                           The 5 most frequent authors by year, 2020 to 2022
#> 20                                                  h-index of authors: 5 of 5
#> 21                    Dominance factor of the 2 first authors with most papers
#> 22 Lotka's law: 5 authors; beta 0.792 (regression), 2.216 (maximum likelihood)
#> 23                                                            Keywords: 3 of 3
#> 24                             Top keywords: 3 of 3, 6 appearances in 5 papers
#> 25                   Keywords with at least n papers: 3 entries, 6 appearances
#> 26                         Concentration of keywords: 3 entries, 6 appearances
#> 27     Papers per entry of keywords: 3 entries, mean 2.00, median 2, maximum 3
#> 28                          The 3 most frequent keywords by year, 2020 to 2022
as.data.frame(report, table = "lotka")
#>   papers_written authors proportion theoretical    fitted
#> 1              1       3        0.6  0.76190476 0.5233729
#> 2              2       1        0.2  0.19047619 0.3021695
#> 3              4       1        0.2  0.04761905 0.1744576
summary(report, "authors")
#> Authors: 5 of 5
#>  rank   name papers percent_papers first_year last_year active_years citations
#>     1  KIM J      4             80       2020      2022            3        16
#>     2  LEE A      2             40       2020      2021            2        15
#>     3  CHO M      1             20       2022      2022            1         2
#>     3 PARK S      1             20       2021      2021            1         5
#>     3  RAO P      1             20       2022      2022            1         1
#>  citations_per_paper uncited_percent h_index
#>                  4.0              25       2
#>                  7.5               0       2
#>                  2.0               0       1
#>                  5.0               0       1
#>                  1.0               0       1
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
#> 
#> Top authors: 5 of 5, 9 appearances in 5 papers
#>  rank   name papers percent_papers percent_total cumulative_percent
#>     1  KIM J      4             80         44.44              44.44
#>     2  LEE A      2             40         22.22              66.67
#>     3  CHO M      1             20         11.11              77.78
#>     3 PARK S      1             20         11.11              88.89
#>     3  RAO P      1             20         11.11             100.00
#>  papers_fractional
#>             2.3333
#>             0.8333
#>             1.0000
#>             0.3333
#>             0.5000
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
#> 
#> Authors with at least n papers: 5 entries, 9 appearances
#>  min_papers entries percent_entries papers percent_total
#>           1       5             100      9        100.00
#>           2       2              40      6         66.67
#>           5       0               0      0          0.00
#>          10       0               0      0          0.00
#>          20       0               0      0          0.00
#>          50       0               0      0          0.00
#>         100       0               0      0          0.00
#> 
#> Concentration of authors: 5 entries, 9 appearances
#>                   measure value
#>                   entries     5
#>                    papers     9
#>                      gini 0.311
#>                       hhi 0.284
#>         effective_entries  3.52
#>       top_1_percent_share 44.44
#>       top_5_percent_share 44.44
#>      top_10_percent_share 44.44
#>          entries_for_half     2
#>  percent_entries_for_half    40
#> 
#> Papers per entry of authors: 5 entries, mean 1.80, median 1, maximum 4
#>  value count percent cumulative_percent
#>      1     3      60                 60
#>      2     1      20                 80
#>      4     1      20                100
#> 
#> summary:
#>  measure value
#>        n     5
#>     mean  1.80
#>       sd  1.30
#>   median     1
#>      q25     1
#>      q75     2
#>      p90  3.20
#>      p99  3.92
#>      max     4
#> 
#> The 5 most frequent authors by year, 2020 to 2022
#>  year   name papers percent rank citations_per_paper
#>  2020  KIM J      2     100    1                   5
#>  2021  KIM J      1     100    1                   5
#>  2022  KIM J      1      50    1                   1
#>  2020  LEE A      1      50    2                  10
#>  2021  LEE A      1     100    1                   5
#>  2022  LEE A      0       0   NA                  NA
#>  2020  CHO M      0       0   NA                  NA
#>  2021  CHO M      0       0   NA                  NA
#>  2022  CHO M      1      50    1                   2
#>  2020 PARK S      0       0   NA                  NA
#>  2021 PARK S      1     100    1                   5
#>  2022 PARK S      0       0   NA                  NA
#>  2020  RAO P      0       0   NA                  NA
#>  2021  RAO P      0       0   NA                  NA
#>  2022  RAO P      1      50    1                   1
#> 
#> Figures: plot(x), plot_lines(x), plot_bands(x), plot_highlight(x), plot_panels(x), plot_bubble(x), plot_index(x), plot_distribution(x), plot_citations(x)
#> 
#> h-index of authors: 5 of 5
#>    name h_index h_frac g_index m_index i10_index citations papers first_year
#>   KIM J       2      1       4  0.2857         1        16      4       2020
#>   LEE A       2      1       2  0.2857         1        15      2       2020
#>  PARK S       1      1       1  0.1667         0         5      1       2021
#>   CHO M       1      1       1  0.2000         0         2      1       2022
#>   RAO P       1      0       1  0.2000         0         1      1       2022
#> 
#> Dominance factor of the 2 first authors with most papers
#>  author dominance_factor papers single_authored multi_authored first_authored
#>   KIM J           0.6667      4               1              3              2
#>   LEE A           0.5000      2               0              2              1
#>  rank_papers rank_dominance
#>            1              1
#>            2              2
#> 
#> Lotka's law: 5 authors; beta 0.792 (regression), 2.216 (maximum likelihood)
#>  papers_written authors proportion theoretical fitted
#>               1       3        0.6     0.76190 0.5234
#>               2       1        0.2     0.19048 0.3022
#>               4       1        0.2     0.04762 0.1745
#> 
#> fit:
#>              measure  value
#>                 beta  0.792
#>             constant    0.5
#>            r_squared   0.75
#>   ks_beta2_statistic  0.135
#>     ks_beta2_p_value  0.963
#>  ks_fitted_statistic 0.0886
#>    ks_fitted_p_value  0.705
#>             beta_mle   2.22
#>         beta_mle_low   1.06
#>        beta_mle_high   3.38
#> 
keyword_descriptives(report)
#> Keywords: 3 of 3
#>  rank     name papers percent_papers first_year last_year active_years authors
#>     1  CHATBOT      3             60       2020      2022            2       3
#>     2 LEARNING      2             40       2020      2022            2       3
#>     3 TUTORING      1             20       2022      2022            1       1
#>  citations citations_per_paper uncited_percent h_index
#>         11               3.667           33.33       1
#>         12               6.000            0.00       2
#>          2               2.000            0.00       1
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
keyword_descriptives(report, n = 10)
#> Keywords: 3 of 3
#>  rank     name papers percent_papers first_year last_year active_years authors
#>     1  CHATBOT      3             60       2020      2022            2       3
#>     2 LEARNING      2             40       2020      2022            2       3
#>     3 TUTORING      1             20       2022      2022            1       1
#>  citations citations_per_paper uncited_percent h_index
#>         11               3.667           33.33       1
#>         12               6.000            0.00       2
#>          2               2.000            0.00       1
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
author_trends(report)
#> The 5 most frequent authors by year, 2020 to 2022
#>  year   name papers percent rank citations_per_paper
#>  2020  KIM J      2     100    1                   5
#>  2021  KIM J      1     100    1                   5
#>  2022  KIM J      1      50    1                   1
#>  2020  LEE A      1      50    2                  10
#>  2021  LEE A      1     100    1                   5
#>  2022  LEE A      0       0   NA                  NA
#>  2020  CHO M      0       0   NA                  NA
#>  2021  CHO M      0       0   NA                  NA
#>  2022  CHO M      1      50    1                   2
#>  2020 PARK S      0       0   NA                  NA
#>  2021 PARK S      1     100    1                   5
#>  2022 PARK S      0       0   NA                  NA
#>  2020  RAO P      0       0   NA                  NA
#>  2021  RAO P      0       0   NA                  NA
#>  2022  RAO P      1      50    1                   1
#> 
#> Figures: plot(x), plot_lines(x), plot_bands(x), plot_highlight(x), plot_panels(x), plot_bubble(x), plot_index(x), plot_distribution(x), plot_citations(x)
field_growth(report)
#> Growth of the production, 2020 to 2022
#>   Papers                             5  in 3 years, 2020 to 2022
#>   Growth per year                 0.0%  95% CI -98.8% to 8057.8%; fitted to every year: the rate to report
#>   Doubling time                  never  95% CI 0.2 years to never
#>   Compound annual growth (CAGR)   0.0%  from the first and last year only: 2020 (2 papers) to 2022 (2 papers)
#>   Mean of yearly changes         25.0%  95% CI -928.0% to 978.0%; unstable when a year has few papers
#>   Overdispersion                   0.4  1 is Poisson scatter; above 1 the intervals widen
#> 
#> Papers per year, observed and fitted:
#>  year papers fitted
#>  2020      2      2
#>  2021      1      2
#>  2022      2      2
authors <- author_descriptives(report)
plot(authors)
```
