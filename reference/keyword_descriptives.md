# Describe a corpus and the entries of its fields

`keyword_descriptives()` describes the keywords of a corpus: the number
of papers with each keyword, the years of use, and the citations of
these papers. The companion functions describe authors, sources,
countries, institutions and document types by the same measures.

`field_descriptives()` describes the corpus as a whole: size, growth,
authorship, collaboration, content, citations and completeness of the
data.

## Usage

``` r
keyword_descriptives(
  data,
  n = 20,
  column = NULL,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  span = NULL,
  every = NULL,
  remove = NULL,
  counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
    "geometric", "position_weighted"),
  first_last_weight = 2,
  position_weights = c(1, 0.8, 0.6, 0.4),
  plus = FALSE,
  drop = NULL,
  plot = FALSE
)

author_descriptives(
  data,
  n = 20,
  column = NULL,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  span = NULL,
  every = NULL,
  remove = NULL,
  counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
    "geometric", "position_weighted"),
  first_last_weight = 2,
  position_weights = c(1, 0.8, 0.6, 0.4),
  drop = NULL,
  plot = FALSE
)

source_descriptives(
  data,
  n = 20,
  column = NULL,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  span = NULL,
  every = NULL,
  remove = NULL,
  counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
    "geometric", "position_weighted"),
  first_last_weight = 2,
  position_weights = c(1, 0.8, 0.6, 0.4),
  drop = NULL,
  plot = FALSE
)

country_descriptives(
  data,
  n = 20,
  column = NULL,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  span = NULL,
  every = NULL,
  remove = NULL,
  counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
    "geometric", "position_weighted"),
  first_last_weight = 2,
  position_weights = c(1, 0.8, 0.6, 0.4),
  drop = NULL,
  plot = FALSE
)

institution_descriptives(
  data,
  n = 20,
  column = NULL,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  span = NULL,
  every = NULL,
  remove = NULL,
  counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
    "geometric", "position_weighted"),
  first_last_weight = 2,
  position_weights = c(1, 0.8, 0.6, 0.4),
  drop = NULL,
  plot = FALSE
)

type_descriptives(
  data,
  n = 20,
  column = NULL,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  span = NULL,
  every = NULL,
  remove = NULL,
  counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
    "geometric", "position_weighted"),
  first_last_weight = 2,
  position_weights = c(1, 0.8, 0.6, 0.4),
  drop = NULL,
  plot = FALSE
)

field_descriptives(
  data,
  column = NULL,
  sep = ";",
  current_year = as.numeric(format(Sys.Date(), "%Y")),
  references = TRUE,
  span = NULL,
  every = NULL,
  remove = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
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

- n:

  Number of entries returned, most papers first; a positive integer,
  `Inf` or `"all"`. Default 20. Percentages are computed over all
  entries. For `field_descriptives()`, the number of rows printed.

- column:

  Column analysed in place of the column of the field. The values are
  split at `sep`, and white space, full stops and commas are replaced by
  spaces. Default `NULL`.

- sep:

  Separator between the values of one cell. Default `";"`.

- current_year:

  Last year of the citation period, for the citations per year of
  `field_descriptives()`; an integer. Default: the current calendar
  year.

- references:

  Whether `field_descriptives()` counts the cited references, the
  slowest measure in a large corpus. Default `TRUE`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- every:

  Length in years of periods analysed separately, such as `10` for
  decades; a positive integer. Periods start at multiples of `every`
  (`1980-1989`, `1990-1999`); the first and the last are labelled with
  the first and the last year of the data. The tables have a first
  column `period`. Papers without a year are excluded. Default `NULL`,
  all years together.

- remove:

  Values excluded from the counts, such as the search terms of the
  study: a character vector, or a data frame, .xlsx or .csv file with
  the values in the first column. Whole values are matched, ignoring
  case and repeated spaces. Default `NULL`.

- counting:

  Counting method of `country_descriptives()`: `"corresponding"`
  (default), or a method under *Counting of countries*. Other fields
  raise an error.

- first_last_weight:

  Weight of the first and the last author with
  `counting = "first_last"`; a positive number. Default 2.

- position_weights:

  Weights of the byline positions with `counting = "position_weighted"`;
  positive numbers. Default `c(1, 0.8, 0.6, 0.4)`.

- plus:

  Whether to analyse Keywords Plus in place of the author keywords;
  keywords only. Default `FALSE`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table.

`get_results(x, "entries")`, for the entries of a field, one row per
entry, most papers first, ties in alphabetical order:

- `period`: the period, with `every`;

- `rank`: rank by `papers`; ties share the lowest rank;

- `name`: the entry;

- `papers`, `percent_papers`: number of papers, and percentage of all
  papers in the data;

- `first_year`, `last_year`, `active_years`: first and last year, and
  number of years with a paper; with a year column;

- `authors`: number of distinct authors of the papers; absent for
  authors;

- `citations`: total citations, with missing counts as 0; with a
  citation column, as are the next three;

- `citations_per_paper`, `uncited_percent`: mean citations and
  percentage of uncited papers, over the papers with a count; `NA`
  without any;

- `h_index`: h-index;

- `percent_total`: percentage of all appearances of entries; an entry
  named twice on a paper has two appearances;

- `cumulative_percent`: cumulative sum of `percent_total`;

- `papers_fractional`: sum over papers of 1 / number of authors; for
  authors only.

For `country_descriptives()` with `counting` other than
`"corresponding"`, `papers` is the sum of the shares of the country,
`percent_papers` and `cumulative_percent` are percentages of the papers
with a country, and `percent_total` is absent. The column `papers_whole`
is the number of papers with at least one author in the country. The
years, authors, citations and h-index are computed over these papers,
unweighted.

`get_results(x, "description")`, for `field_descriptives()`, one row per
measure:

- `section`, `measure`: group and label of the measure;

- `value`: the value;

- `percent`: the value as a percentage of the papers, of the papers with
  the field, of the authors or of the citations; `NA` for other
  measures.

## Counting of entries

The papers of an entry are the papers that name it. A paper with several
entries counts for each of them, and once for an entry named twice.
Spellings that differ only in case are one entry, shown in the most
frequent spelling. Values are otherwise read by the rules of
[`bibliometrix::biblioAnalysis()`](https://rdrr.io/pkg/bibliometrix/man/biblioAnalysis.html):

- White space around author names is removed, and commas are deleted
  from source titles. In keywords and countries, white space, full stops
  and commas are replaced by spaces.

- Keywords and countries are counted once per `label` (`SR`): later
  records with the same label are excluded. Data without labels are
  counted in full.

- A record with an empty text as `institutions` (`AU_UN`) counts under
  the institution `"NA"`; a missing value is excluded.

The h-index of an entry is the largest \\(h\\) for which \\(h\\) of its
papers have at least \\(h\\) citations each.

## Counting of countries

By default a paper counts once, for the country of the corresponding
author. The other methods of `counting` divide each paper among the
authors with a country. The share of the author in position \\(j\\) is
\$\$s_j = \frac{w_j}{\sum\_{k \in C} w_k},\$\$ where \\(C\\) is the set
of authors of the paper with a country. With \\(N\\) authors on the
paper, the weights \\(w_j\\) are:

- `"fractional"`: 1;

- `"harmonic"`: \\(1 / j\\);

- `"arithmetic"`: \\(N - j + 1\\);

- `"geometric"`: \\(2^{1 - j}\\);

- `"first_last"`: `first_last_weight` for the first and the last author,
  1 for the others;

- `"position_weighted"`: element \\(j\\) of `position_weights`; the last
  element applies to all later positions.

The share of an author with two countries (`"Finland | Sweden"`) is
divided equally between them. The shares of a paper sum to 1. Countries
in `remove` are excluded after the shares are computed.

## Measures of the corpus

`field_descriptives()` gives the following measures, for the columns
present in the data:

- Corpus: papers; first, last, median and peak year; years with papers;
  papers in the peak year; distinct sources; papers of each document
  type.

- Growth, for at least three publication years: median and mean number
  of papers per calendar year, including years without papers (the mean
  is rounded to whole papers); growth rate and doubling time of
  [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
  with 95% confidence intervals in the label.

- Authors: distinct authors; mean, median and maximum number of authors
  per paper; single-authored papers; authors with one paper.

- Collaboration: distinct countries of all authors; papers with a
  country; papers with authors in several countries; distinct
  institutions.

- Content, for author keywords and Keywords Plus: distinct keywords;
  mean number per paper with keywords; papers without keywords.

- Citations: total, mean and median per paper; mean citations per year
  since publication, with the year of publication as the first year;
  uncited papers; h-index of the corpus; citations of the most cited 10%
  of papers.

- References: distinct cited references, as written; papers without
  references.

- Completeness: papers with each field.

## Assumptions

- Entries are identified by name. Variants of a name count as separate
  entries.

- Citation counts are unadjusted for the age of the papers.

- The h-index covers the papers in the data only.

- A measure is representative of the corpus only as far as the field is
  complete.

## Stored results

With a result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
as `data`, the functions return the stored table without computation;
`n` shortens the table. Arguments that change the analysis, such as
`span`, `remove` or `counting`, raise an error.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no column for the
  field; no paper in `span`; `counting` other than `"corresponding"` for
  a field other than countries, with `column`, or without a `country`
  column; `column` or `remove` in `field_descriptives()`.

- Warning `scientometrics_no_converge`: no convergence of the growth
  model of `field_descriptives()`.

- Message: number of entries excluded by `remove`, and the values not
  found; addresses without a `country` column; number of papers dated
  after `current_year`, which have no citations per year.

## See also

[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
[`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md),
[`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
and
[`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
for the same counts over years and entries;
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
for the credit of authors;
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)
and
[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)
for parts of the description of the corpus;
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
for all tables.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
  PY = c(2020, 2020, 2021, 2022),
  TC = c(10, 0, 5, 2),
  DT = c("ARTICLE", "ARTICLE", "REVIEW", "ARTICLE")
)
field_descriptives(papers, current_year = 2026)
#> 4 papers, 2020 to 2022
#> 
#> Corpus
#>   Papers                                                     4
#>   First year                                              2020
#>   Last year                                               2022
#>   Years with papers                                          3
#>   Median year                                           2020.5
#>   Peak year                                               2020
#>   Papers in the peak year                                    2  50.0%
#>   Sources                                                    2
#>   Type: Article                                              3  75.0%
#>   Type: Review                                               1  25.0%
#> 
#> Growth
#>   Papers per year, median                                    1
#>   Papers per year, mean                                      1
#>   Growth per year, % (95% CI -93.8 to 648.9)            -31.90
#>   Doubling time, years (95% CI 0.3 to none)               none
#> 
#> Authors
#>   Authors                                                    4
#>   Authors per paper, mean                                 1.75
#>   Authors per paper, median                               1.50
#>   Largest team                                               3
#>   Single-authored papers                                     2  50.0%
#>   Authors with one paper                                     2  50.0%
#> 
#> Citations
#>   Citations                                                 17
#>   Citations per paper, mean                               4.25
#>   Citations per paper, median                             3.50
#>   Citations per paper per year since publication, mean    0.67
#>   Uncited papers                                             1  25.0%
#>   h-index of the corpus                                      2
#>   Citations of the most cited 10% of papers                 10  58.8%
#> 
#> Completeness
#>   Papers with authors                                        4  100.0%
#>   Papers with a year                                         4  100.0%
#>   Papers with a source                                       4  100.0%
#>   Papers with a citation count                               4  100.0%
source_descriptives(papers)
#> Sources: 2 of 2
#>  rank      name papers percent_papers first_year last_year active_years authors
#>     1 JOURNAL A      3             75       2020      2022            2       3
#>     2 JOURNAL B      1             25       2021      2021            1       3
#>  citations citations_per_paper uncited_percent h_index percent_total
#>         12                   4           33.33       2            75
#>          5                   5            0.00       1            25
#>  cumulative_percent
#>                  75
#>                 100
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
author_descriptives(papers, n = 2)
#> Authors: 2 of 4
#>  rank  name papers percent_papers first_year last_year active_years citations
#>     1 KIM J      3             75       2020      2021            2        15
#>     2 LEE A      2             50       2020      2021            2        15
#>  citations_per_paper uncited_percent h_index percent_total cumulative_percent
#>                  5.0           33.33       2         42.86              42.86
#>                  7.5            0.00       2         28.57              71.43
#>  papers_fractional
#>             1.8333
#>             0.8333
#> 
#> Figures: plot(x), plot_bar(x), plot_treemap(x), plot_marimekko(x), plot_waffle(x)
```
