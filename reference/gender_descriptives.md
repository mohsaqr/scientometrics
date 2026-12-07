# Describe women and men among authors and lead authors

`gender_descriptives()` gives the numbers of women and men among
authors, authorships and lead authors, the gender composition of teams,
and the team size, co-authors and citations of papers led by women and
by men, with bootstrap confidence intervals. Genders are those of
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).

## Usage

``` r
gender_descriptives(
  data,
  lead = c("first", "last"),
  bootstrap = 1000,
  conf_level = 0.95,
  seed = 1,
  sep = ";",
  span = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with authors (`AU`)
  and the `gender` column that
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  adds. Citation counts (`TC`) are optional; a year (`PY`) is required
  for `span` and `drop`.

- lead:

  Lead author of a paper: `"first"` (default) or `"last"`.

- bootstrap:

  Number of bootstrap samples; a non-negative integer. Default 1000; 0
  omits the intervals.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95.

- seed:

  Seed of the bootstrap samples; an integer, or `NULL` for a seed drawn
  from the random state of the session. Default 1. With a seed, the
  random state of the session is unchanged.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- n:

  Number of rows printed of each table; a positive integer, `Inf` or
  `"all"`. Default 20; tables of up to 50 rows are printed in full. The
  estimates and the returned tables do not depend on `n`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with five tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws four
figures: the papers led by each gender, the composition of teams, the
team size by lead gender, and the papers per author by gender.

`get_results(x, "counts")`, one row per gender (`"female"`, `"male"`,
`"unassigned"`):

- `gender`: the gender;

- `authors`, `percent_authors`: authors, number and percentage;

- `authorships`, `percent_authorships`: authorships, number and
  percentage;

- `papers_led`, `percent_papers_led`: papers by gender of the lead
  author, number and percentage;

- `sole_papers`: number of papers with one author.

`get_results(x, "teams")`, one row per composition: `team`
(`"sole woman"`, `"sole man"`, `"sole, unassigned"`, `"all women"`,
`"all men"`, `"mixed"`, `"with an author unassigned"`), `papers` and
`percent`.

`get_results(x, "led")`, one row per lead gender with papers:

- `lead_gender`, `papers`: gender of the lead author and number of
  papers;

- `authors_mean`, `authors_median`: authors per paper;

- `percent_sole`: percentage of papers with one author;

- `percent_women_others`: percentage of women among the co-authors;

- `citations_median`, `citations_mean`: citations per paper; `NA`
  without citation counts;

- columns ending in `_low` and `_high`: confidence limits of
  `authors_mean`, `percent_women_others` and `citations_mean`; `NA` with
  `bootstrap = 0` or a single paper.

`get_results(x, "team_size")`, one row per lead gender and team size
(`1`, `2`, `3`, `4-5`, `6-10`, `11+`): `lead_gender`, `authors`,
`papers` and `percent` of the papers of that lead gender.

`get_results(x, "productivity")`, one row per gender and number of
papers (`1`, `2`, `3-5`, `6-10`, `11+`): `gender`, `papers`, `authors`
and `percent` of the authors of that gender.

## Method

The lead author of a paper is the first author (`lead = "first"`) or the
last author (`lead = "last"`). A sole author is the lead author under
both definitions.

For the papers of each lead gender, `percent_women_others` is the
percentage of women among the assigned authorships of the co-authors,
pooled over papers with at least two authors. Citations are raw counts;
papers without a count are excluded from their mean and median.

## Inference

Intervals are percentile bootstrap intervals for the means and the
percentage of women. The papers of each lead gender are resampled
`bootstrap` times with replacement. The differences between women and
men are not tested.

## Interpretation

Differences in citations between women and men are reported for many
fields. The raw counts are not adjusted for year, document type or
subject.

## Assumptions

- Papers are treated as independent; authors with several papers violate
  this assumption.

- Unassigned authors are not a random sample. Counts of women and men
  refer to the assigned authors, and unassigned authors are given
  separately. The error of inference is absent from the intervals; see
  the limits in
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md).

- The composition of a team with an unassigned author is unclassified.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors or no
  `gender` column in the data; a separator that occurs in a gender
  label.

- Message: numbers of women, men and unassigned authors, and of papers;
  number of papers without one gender per author; number of papers
  without authors.

## See also

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
to add the genders,
[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
for the share of women by place on the byline and by year,
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
for a test of gender homophily.

## Examples

``` r
papers <- data.frame(
  AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; Eva Lind", "Anna Berg"),
  PY = c(2020, 2021, 2022, 2022), TC = c(4, 10, 2, 0)
)
settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg", "Eva Lind"),
                      gender = c("female", "male", "female", "female"))
with_gender <- gender_infer(papers, method = NULL, known = settled)
#> gender_infer: 4 of 4 authors assigned (100.0%), 7 of 7 authorships (100.0%); threshold 0.95; not assigned: none
#> gender_infer: `gender` has one entry per author, in the order of the authors
described <- gender_descriptives(with_gender, bootstrap = 200)
#> gender_descriptives: 4 authors (3 women, 1 men, 0 unassigned); 4 papers, led by their first author
described
#> Women and men: 4 authors, 4 papers led by their first author
#>      gender authors percent_authors authorships percent_authorships papers_led
#>      female       3              75           5               71.43          3
#>        male       1              25           2               28.57          1
#>  unassigned       0               0           0                0.00          0
#>  percent_papers_led sole_papers
#>                  75           1
#>                  25           1
#>                   0           0
#> 
#> teams:
#>                       team papers percent
#>                 sole woman      1      25
#>                   sole man      1      25
#>           sole, unassigned      0       0
#>                  all women      1      25
#>                    all men      0       0
#>                      mixed      1      25
#>  with an author unassigned      0       0
#> 
#> led:
#>  lead_gender papers authors_mean authors_mean_low authors_mean_high
#>       female      3            2                1                 3
#>         male      1            1               NA                NA
#>  authors_median percent_sole percent_women_others percent_women_others_low
#>               2        33.33                66.67                        0
#>               1       100.00                   NA                       NA
#>  percent_women_others_high citations_median citations_mean citations_mean_low
#>                        100                2              2                  0
#>                         NA               10             10                 NA
#>  citations_mean_high
#>                    4
#>                   NA
#> 
#> team_size:
#>  lead_gender authors papers percent
#>       female       1      1   33.33
#>       female       2      1   33.33
#>       female       3      1   33.33
#>       female     4-5      0    0.00
#>       female    6-10      0    0.00
#>       female     11+      0    0.00
#>         male       1      1  100.00
#>         male       2      0    0.00
#>         male       3      0    0.00
#>         male     4-5      0    0.00
#>         male    6-10      0    0.00
#>         male     11+      0    0.00
#> 
#> productivity:
#>  gender papers authors percent
#>  female      1       1   33.33
#>  female      2       2   66.67
#>  female    3-5       0    0.00
#>  female   6-10       0    0.00
#>  female    11+       0    0.00
#>    male      1       0    0.00
#>    male      2       1  100.00
#>    male    3-5       0    0.00
#>    male   6-10       0    0.00
#>    male    11+       0    0.00
get_results(described, "led")
#>  lead_gender papers authors_mean authors_mean_low authors_mean_high
#>       female      3            2                1                 3
#>         male      1            1               NA                NA
#>  authors_median percent_sole percent_women_others percent_women_others_low
#>               2     33.33333             66.66667                        0
#>               1    100.00000                   NA                       NA
#>  percent_women_others_high citations_median citations_mean citations_mean_low
#>                        100                2              2                  0
#>                         NA               10             10                 NA
#>  citations_mean_high
#>                    4
#>                   NA
get_results(described, "teams")
#>                       team papers percent
#>                 sole woman      1      25
#>                   sole man      1      25
#>           sole, unassigned      0       0
#>                  all women      1      25
#>                    all men      0       0
#>                      mixed      1      25
#>  with an author unassigned      0       0
```
