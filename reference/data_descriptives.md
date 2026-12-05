# Run every descriptive table of a corpus in one call

`data_descriptives()` runs the descriptive verbs of the package on a
bibliometrix data frame and keeps their tables together in one object:
the main information, the annual production and its growth,
collaboration, the most cited papers, countries, Lotka's and Bradford's
laws, h-indices, and for each field (sources, authors, institutions,
countries, keywords, Keywords Plus, document types) its ranking,
thresholds, concentration, distribution and trend. It answers what a
corpus looks like in one pass, and each table is then taken from it by
name or by the verb that makes it.

Each field is split once and its tables are built from that one count;
each table is the one its own verb returns with the same arguments. A
table whose columns `data` lacks is left out, and a message says which;
any other failure stops the run. With `cores` above 1 the tables are
made in forked processes
([`parallel::mclapply()`](https://rdrr.io/r/parallel/mclapply.html));
the result does not depend on `cores`.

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
  ...,
  drop = NULL,
  plot = FALSE
)

# S3 method for class 'scientometrics_analysis'
as.data.frame(x, row.names = NULL, optional = FALSE, ..., table = "describe")

# S3 method for class 'scientometrics_analysis'
summary(object, analysis = NULL, ...)

# S3 method for class 'scientometrics_analysis'
print(x, detailed = FALSE, ...)

# S3 method for class 'scientometrics_analysis'
plot(x, table = NULL, detailed = FALSE, ...)
```

## Arguments

- data:

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- fields:

  The fields to describe, such as `c("authors", "sources")`. Default
  `NULL`: every field whose column `data` has.

- n:

  How many entries each ranking holds: a whole number of 1 or more, or
  `Inf` or `"all"` for every one. Default 20.

- min_papers:

  The thresholds: whole numbers of 1 or more, in any order; repeated
  values are counted once. Default `c(1, 2, 5, 10, 20, 50, 100)`.

- share:

  The shares of the largest entries to report, as proportions of the
  entries: numbers above 0 and up to 1. Default `c(0.01, 0.05, 0.10)`:
  the top 1, 5 and 10 percent of entries.

- current_year:

  The year ages, citations per year and the m-index are counted to: one
  whole number. Default: the current year. Set it to make the result
  reproducible.

- references:

  Count the distinct cited references? `TRUE` (default) or `FALSE`. It
  is the slow part on a large corpus.

- cores:

  The number of processes the tables are made in: one whole number.
  Default 1. Windows runs on one.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- every:

  Add two kinds of table by period of this many years (`10` for
  decades): the description of the corpus
  ([`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md))
  and the ranking of each field
  ([`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)),
  for each period. Default `NULL`: no tables by period.

- remove:

  Values left out of the count: the search terms of the study
  (`learning analytics` in a study of learning analytics) or words too
  general to say anything. A character vector, or a data frame or file
  whose first column holds them. Only a whole value is left out, never
  part of one; capitals and spacing are overlooked. The data is not
  changed, and a message counts what was left out. Default `NULL`:
  nothing.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id` (see
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)).
  The references of a paper without a year are not in the table. Default
  `NULL`: the references are in `data`.

- ...:

  For [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), passed to
  the print or plot method of each table. For `data_descriptives()`:
  `top`, the earlier name of `share`, taken for this version with a
  warning of class `scientometrics_renamed`; any other argument is
  refused.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

- x, object:

  A `scientometrics_analysis`.

- row.names, optional:

  Unused; present for the generic.

- table:

  For [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), the name of
  one table, as `summary(x)` lists it in its column `table`
  (`"frequencies_authors"`, `"lotka"`). For
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) the
  default is `"describe"`.

- analysis:

  For [`summary()`](https://rdrr.io/r/base/summary.html), one part of
  the analysis (`"corpus"`, `"citations"` or a field such as
  `"authors"`), which may be written without quotes; default `NULL`, the
  list of all tables.

- detailed:

  For [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html): `TRUE`
  prints every table, or draws every figure. Default `FALSE`: one for
  each part. In print, the first table of each part (the corpus, the
  most cited papers, each field described); in plot, the papers per
  year, the most cited papers and the first table of each field.

## Value

`data_descriptives()` returns a `scientometrics_analysis`, made of
parts: `"corpus"`, `"citations"` and one per field described. Each table
is the `scientometrics_result` its own verb returns, and the verb takes
it back from the analysis without computing it again:
`keyword_descriptives(x)`, `keyword_trends(x)`, `field_growth(x)`.
`get_results(x)` gives every table as one named list of data frames, and
`get_results(x, "lotka_fit")` one of them.

`summary(x)` returns a data frame with one row per table: `part`,
`table` (its name), `result` (its kind), `what`, `rows` and `title`.
`summary(x, "authors")` returns the tables of that part, a
`scientometrics_tables`. `as.data.frame(x, table = )` returns the main
data frame of one table. `print(x)` returns `x`, invisibly. `plot(x)`
draws the figures and returns them, invisibly, as a named list of
`ggplot` objects; a message names the tables that have no figure.
`plot(x, table = )` returns the `ggplot` of one table.

Raises `scientometrics_bad_input` when `data` is not a data frame,
`fields` is not a field, `n`, `cores` or `current_year` is not a whole
number, `min_papers`, `share`, `references` or `every` is not valid, or,
for the methods, `table` or `analysis` names no table or part of `x` or
`detailed` is not `TRUE` or `FALSE`. Raises
`scientometrics_parallel_failed` when a process fails or returns
nothing. Warns `scientometrics_serial` when `cores` is above 1 on
Windows.

## See also

[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md),
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md),
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md),
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md),
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md),
[`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md),
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md),
[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md),
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md),
[`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md),
[`figure_save()`](https://pak.dynasite.org/scientometrics/reference/figure_save.md)
to write every figure of the analysis to a folder.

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
#> analysis: 2 table(s) left out: `data` has no column(s) `label` (SR); bibliometrix::metaTagExtraction() adds SR; `data` has no column(s) `corresponding_country` (AU1_CO), `country` (AU_CO); country_extract() adds the countries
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
#> Citations per paper: 5 papers, mean 3.60, median 2, maximum 10
#>  value count percent cumulative_percent
#>      0     1      20                 20
#>      1     1      20                 40
#>      2     1      20                 60
#>      5     1      20                 80
#>     10     1      20                100
#> 
#> summary:
#>  measure value
#>        n     5
#>     mean  3.60
#>       sd  4.04
#>   median     2
#>      q25     1
#>      q75     5
#>      p90     8
#>      p99  9.80
#>      max    10
#> 
#> Sources: 3 of 3
#>  rank      name papers percent_papers first_year last_year active_years authors
#>     1 JOURNAL A      3             60       2020      2022            2       3
#>     2 JOURNAL B      1             20       2021      2021            1       3
#>     2 JOURNAL C      1             20       2022      2022            1       2
#>  citations citations_per_paper uncited_percent h_index
#>         12                   4           33.33       2
#>          5                   5            0.00       1
#>          1                   1            0.00       1
#> 
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
#> 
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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
#> 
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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
#> 
#> Every table: print(x, detailed = TRUE). One part: summary(x, "authors") or x$authors; parts: corpus, citations, sources, authors, keywords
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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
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
#> Figures: plot(x), figure_lines(x), figure_bands(x), figure_highlight(x), figure_panels(x), figure_bubble(x), figure_index(x), figure_distribution(x), figure_citations(x)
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
#>     ks_beta2_p_value  0.951
#>  ks_fitted_statistic 0.0886
#>    ks_fitted_p_value  0.719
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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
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
#> Figures: plot(x), figure_lines(x), figure_bands(x), figure_highlight(x), figure_panels(x), figure_bubble(x), figure_index(x), figure_distribution(x), figure_citations(x)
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
