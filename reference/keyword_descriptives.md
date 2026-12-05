# Describe a corpus, or the entries of one of its fields

`keyword_descriptives()` summarises a bibliography in one table.
`field_descriptives()` describes the corpus: how large and how recent it
is, how fast it grows, who writes it and with whom, how it is cited, and
how complete its data is. The function of a subject describes the
entries of one field instead, one row each: `source_descriptives(data)`
gives each venue's papers, the years it was active, its authors and its
citations. It answers "what is in this corpus?" before any analysis is
made.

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

  A bibliography, one row per paper: a data frame with the tidy columns
  of
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...) or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values of one paper share
  a cell, separated by `sep`.

- n:

  How many entries to return, most papers first: a whole number of 1 or
  more, or `Inf` or `"all"` for every one. Default 20. What is asked for
  is what the result holds, what printing shows and what the figures
  draw. For `field_descriptives()`, which describes the corpus and ranks
  nothing, `n` is how many rows of a table are shown.

- column:

  Another column whose entries are described, in place of the field's
  own, read as a keyword field is read. Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- current_year:

  The year that ages and citations per year are counted to: a whole
  number. Default: this year. Set it to make a result repeatable.

- references:

  Count the distinct cited references? `TRUE` (default) or `FALSE`. It
  is the slow part on a large corpus.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- every:

  Describe each period of this many years on its own: `10` for decades
  (`1980-1989`, `1990-1999` ...), `5`, or `1` for single years. Periods
  start at multiples of `every`, so they do not depend on the years the
  data holds. The result is the same table for each period, stacked
  under a first column `period`; papers without a year are left out.
  Default `NULL`: all years together.

- remove:

  Values left out of the entries described: the search terms of the
  study or words too general to say anything. A character vector, or a
  data frame or file whose first column holds them. Only a whole value
  is left out, never part of one; capitals and spacing are overlooked.
  The data is not changed, and a message counts what was left out.
  Default `NULL`: nothing.

- counting:

  How a paper is counted for its countries, for
  `country_descriptives()`: `"corresponding"` (the default) counts it
  once, for its corresponding author's country; `"fractional"`,
  `"harmonic"`, `"arithmetic"`, `"first_last"`, `"geometric"` or
  `"position_weighted"` share it among the countries of all its authors,
  and the ranking, `papers` and its percentages follow. Refused for the
  other fields.

- first_last_weight:

  The weight of the first and the last author with
  `counting = "first_last"`. Default 2.

- position_weights:

  The weights of the places on the byline with
  `counting = "position_weighted"`.

- plus:

  For keywords only: `TRUE` counts the Keywords Plus of the database in
  place of the authors' keywords. Default `FALSE`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result`. For the corpus, its table
`get_results(x, "description")` (also `as.data.frame(x)`) has one row
per measure: `section`, `measure` (what is measured, in words), `value`,
and `percent` (the value as a percentage of what it is a part of: the
papers, the papers that have the field, the authors or the citations;
`NA` for a measure that is not a part).
[`print()`](https://rdrr.io/r/base/print.html) shows it section by
section.

For a field, its table `get_results(x, "entries")` has one row per
entry, most papers first (equal counts in alphabetical order), at most
`n` rows: `rank` (ties share the lowest rank), `name`, `papers`,
`percent_papers` (of all papers); with a year column, `first_year`,
`last_year` and `active_years` (years with a paper); with authors, and
for a field other than the authors, `authors` (distinct authors of the
entry's papers); with citation counts, `citations` (a missing count
taken as 0), `citations_per_paper` and `uncited_percent` (both over the
papers with a count) and `h_index`. With `every`, a first column
`period`.

For `country_descriptives()` with a `counting` other than
`"corresponding"`, the entries are the countries of all the authors, and
the ranking follows the counting asked for: `rank`, `papers` (the sum of
the country's shares of its papers), `percent_papers` and
`cumulative_percent` (both of the papers with a country, so the shares
of all countries add up to the number of those papers). An author in two
countries divides the share between them; a country taken out with
`remove` leaves the shares of the others as they were. The other columns
cannot be shared and are counted whole, over every paper with an author
in the country: `papers_whole` (how many these are), `first_year`,
`last_year`, `active_years`, `authors` (all the authors of these papers,
in whatever country), `citations`, `citations_per_paper`,
`uncited_percent` and `h_index`. Under `"corresponding"` every column is
over the papers whose corresponding author is in the country. `counting`
is refused for the other fields, which have no share to give here
([`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
gives the credit of authors under a counting method).

Raises `scientometrics_bad_input` when `data` is not a data frame with
rows; the field's column (or `column`) is absent; `n`, `sep`,
`current_year`, `span` or `every` is not valid; or `references` is not
`TRUE` or `FALSE`. A message says when the data has addresses but no
`country` column, and counts the papers dated after `current_year`,
which have no citations per year. Warns `scientometrics_no_converge`
when the growth model does not converge.

## Details

The corpus is described in sections, one row per measure. *Corpus*:
papers; the first, last, median and peak year; the years with papers;
the distinct sources; the papers of each document type. *Growth*, with
three years or more: the median and mean papers per calendar year (years
without papers included; the mean in whole papers), and the growth per
year and the doubling time fitted by
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
their 95% intervals in the measure's name. *Authors*: distinct authors,
the mean, median and largest team, the single-authored papers, and the
authors with one paper only. *Collaboration*: the countries of all
authors, the papers with a country, the papers with authors in several
countries, the distinct institutions. *Content*: distinct author
keywords and Keywords Plus, their mean number on the papers that have
any, and the papers without any. *Citations*: the total, the mean and
the median per paper, the mean citations per year since publication (the
year of publication counted as the first), the uncited papers, the
h-index of the corpus (Hirsch, 2005: the largest `h` such that `h`
papers have `h` citations or more each), and the citations held by the
most cited tenth of the papers (at least one paper). *References*: the
distinct cited references, as written, and the papers without
references. *Completeness*: the papers that have each field, since a
count is only as good as its field is full. Entries are counted as
`keyword_descriptives()` counts them; a measure whose field the data
lacks has no row.

The entries of a field are described by the papers that name them: an
entry's papers are those that name it (a paper that names it twice
counts once), and its years, authors and citations are those of these
papers. A paper with several entries counts for each. Its h-index is
that of these papers (Hirsch, 2005).

## On an analysis

Given the result of
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
in place of the papers, the function returns the table the analysis
already holds and computes nothing. An argument that would change the
count (`span`, `remove`, `sep` and the like) is then refused: it is set
in
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

## References

Hirsch, J. E. (2005). An index to quantify an individual's scientific
research output. *Proceedings of the National Academy of Sciences,
102*(46), 16569-16572.
[doi:10.1073/pnas.0507655102](https://doi.org/10.1073/pnas.0507655102)

## See also

`keyword_descriptives()` for the counts of a field;
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)
and
[`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)
for one part in more detail;
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
for every table at once.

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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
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
#> Figures: plot(x), figure_bar(x), figure_treemap(x), figure_marimekko(x), figure_waffle(x)
```
