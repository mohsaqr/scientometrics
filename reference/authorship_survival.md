# Estimate the survival of author cohorts

A cohort is the set of authors with a first paper in the same year.
`authorship_survival()` estimates the proportion of each cohort still
publishing after a given number of years, with the product-limit
(Kaplan-Meier) estimator and Greenwood confidence limits. It also gives
the percentages of transients and lead authors.

## Usage

``` r
authorship_survival(
  data,
  buffer = 3,
  burn_in = 0,
  transients = TRUE,
  conf_level = 0.95,
  gender = NULL,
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
  and a year (`PY`).

- buffer:

  Number of final years in which a last paper is not an exit; a
  non-negative integer. Default 3; with 0, every last paper is an exit.

- burn_in:

  Number of initial calendar years whose cohorts are excluded; a
  non-negative integer. Default 0.

- transients:

  Whether authors with one paper are included in the survival estimates;
  `TRUE` or `FALSE`. Default `TRUE`.

- conf_level:

  Confidence level of the intervals, between 0 and 1. Default 0.95.

- gender:

  Analysis by gender, from the `gender` column of
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md):

  - `NULL` (default): all authors, without gender;

  - `"female"`, `"male"`: cohorts of women or men only;

  - `"compared"`: all authors, with two further tables by gender.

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

A `scientometrics_result` with two tables, or four with
`gender = "compared"`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
survival of each cohort; `plot(x, type = "gender")` draws the survival
by gender.

`get_results(x, "cohorts")`, one row per cohort:

- `cohort`, `authors`: year of the first paper and number of authors;

- `percent_transients`, `percent_lead`: percentages of the cohort;

- `followed`: number of authors in the survival estimates;

- `exited`, `active`: numbers of followed authors with an exit and
  censored;

- `percent_exited`: percentage of `followed`; `NA` if exits are not yet
  observable;

- `median_years`, `median_lower`, `median_upper`: median duration and
  limits.

`get_results(x, "survival")`, one row per cohort and duration, for the
years with observable exits:

- `cohort`, `years`: cohort and years since the first paper;

- `at_risk`, `exits`: numbers of authors at risk and with an exit;

- `survival`, `lower`, `upper`: estimate and confidence limits.

The table is absent if no cohort has observable exits.

`get_results(x, "gender")`, one row per gender, all cohorts combined:
`gender` and the columns of `cohorts` from `authors` to `median_upper`,
without `percent_exited`.

`get_results(x, "gender_survival")`, one row per gender and duration:
`gender` and the columns of `survival` without `cohort`.

## Estimator

An author enters in the year of the first paper and exits in the year
after the last paper. The duration is the last year minus the first year
plus one, so an author with papers in a single year has a duration of
one year. The survival function is \$\$S(t) = \prod\_{j \le t} \left(1 -
\frac{d_j}{r_j}\right),\$\$ where \\(d_j\\) is the number of authors
with an exit after \\(j\\) years and \\(r_j\\) the number of authors at
risk.

Authors with a paper in the last `buffer` years are censored at the last
year of the data, because a pause and an exit are indistinguishable. A
buffer of three years is usual.

## Inference

Confidence limits use the variance of Greenwood on the logarithmic
scale, \\(S(t) \exp(\pm z \sqrt{V(t)})\\) with \\(V(t) = \sum\_{j \le t}
d_j / (r_j (r_j - d_j))\\), and an upper limit of at most 1. The limits
are `NA` from the year in which \\(S(t) = 0\\).

The median duration is the first year with \\(S(t) \le 0.5\\). Its
limits are the first years in which the lower and upper confidence
limits are at most 0.5. All three are `NA` if this value is not reached.

## Interpretation

Durations refer to the corpus. In a corpus on one topic, they describe
entry into the topic and exit from it, and careers are unobserved.

A transient is an author with one paper. A lead author is the first or
sole author of at least one paper. The gender comparison combines all
cohorts and is descriptive, without a test.

## Assumptions

- Censoring is assumed unrelated to exit.

- The length of `buffer` is a convention; results under another value
  show the sensitivity.

- The first cohorts can include authors with papers before the first
  year of the data. `burn_in` excludes these cohorts; no established
  length exists.

- Authors are identified by name, without regard to capitals and
  spacing. Name variants shorten durations;
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  unifies variants.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors or
  years in the data; no paper with both; no cohort left after `burn_in`;
  no `gender` column with `gender`; no author of the requested gender.

- Message: first year of the buffer and number of active authors;
  cohorts excluded by `burn_in`; number of names repeated on a paper;
  number of papers without authors or without a year.

## See also

[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
and
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
for the authors of each year;
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
for trends in the author community.

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A", "KIM J"),
  PY = c(2015, 2016, 2018, 2019, 2024)
)
stay <- authorship_survival(papers)
#> authorship_survival: a last paper in 2022 or later is not an exit (buffer = 3); 1 of 4 authors are still active
stay
#> Cohorts of authors, 2015 to 2018: 4 authors followed
#>  cohort authors percent_transients percent_lead followed exited active
#>    2015       2                  0          100        2      1      1
#>    2016       1                100            0        1      1      0
#>    2018       1                100            0        1      1      0
#>  percent_exited median_years median_lower median_upper
#>              50            5            5           NA
#>             100            1           NA           NA
#>             100            1           NA           NA
#> 
#> survival:
#>  cohort years at_risk exits survival lower upper
#>    2015     1       2     0      1.0 1.000     1
#>    2015     2       2     0      1.0 1.000     1
#>    2015     3       2     0      1.0 1.000     1
#>    2015     4       2     0      1.0 1.000     1
#>    2015     5       2     1      0.5 0.125     1
#>    2015     6       1     0      0.5 0.125     1
#>    2015     7       1     0      0.5 0.125     1
#>    2016     1       1     1      0.0    NA    NA
#>    2018     1       1     1      0.0    NA    NA
get_results(stay, "survival")
#>  cohort years at_risk exits survival     lower upper
#>    2015     1       2     0      1.0 1.0000000     1
#>    2015     2       2     0      1.0 1.0000000     1
#>    2015     3       2     0      1.0 1.0000000     1
#>    2015     4       2     0      1.0 1.0000000     1
#>    2015     5       2     1      0.5 0.1250488     1
#>    2015     6       1     0      0.5 0.1250488     1
#>    2015     7       1     0      0.5 0.1250488     1
#>    2016     1       1     1      0.0        NA    NA
#>    2018     1       1     1      0.0        NA    NA
authorship_survival(papers, buffer = 1, transients = FALSE)
#> authorship_survival: a last paper in 2024 or later is not an exit (buffer = 1); 1 of 2 authors are still active
#> Cohorts of authors, 2015 to 2018: 2 authors followed
#>  cohort authors percent_transients percent_lead followed exited active
#>    2015       2                  0          100        2      1      1
#>    2016       1                100            0        0      0      0
#>    2018       1                100            0        0      0      0
#>  percent_exited median_years median_lower median_upper
#>              50            5            5           NA
#>              NA           NA           NA           NA
#>              NA           NA           NA           NA
#> 
#> survival:
#>  cohort years at_risk exits survival lower upper
#>    2015     1       2     0      1.0 1.000     1
#>    2015     2       2     0      1.0 1.000     1
#>    2015     3       2     0      1.0 1.000     1
#>    2015     4       2     0      1.0 1.000     1
#>    2015     5       2     1      0.5 0.125     1
#>    2015     6       1     0      0.5 0.125     1
#>    2015     7       1     0      0.5 0.125     1
#>    2015     8       1     0      0.5 0.125     1
#>    2015     9       1     0      0.5 0.125     1
```
