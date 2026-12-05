# Estimate how long cited works go on being cited

`reference_survival()` groups the cited works by the year the corpus
first cites them (their cohort) and follows each cohort: how many are
cited in one year only, how many have stopped being cited, and the share
still cited after each number of years. It answers how long a work stays
in use in a field once the field has taken it up.

## Usage

``` r
reference_survival(
  data,
  buffer = 3,
  min_citations = 1,
  conf_level = 0.95,
  identity = c("work", "text"),
  sep = ";",
  span = NULL,
  cited = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography with one row per paper (tidy columns `references` and
  `year`, or bibliometrix's `CR` and `PY`), or the table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  which is read once for every `reference_` verb.

- buffer:

  The last years of the data in which a last citation is not taken as an
  end: one whole number, 0 or more. Default 3.

- min_citations:

  The fewest citing papers a work needs to be followed: one whole
  number, 1 or more. Default 1: every cited work. Works below it still
  count in `works` and `percent_once`.

- conf_level:

  The confidence level of the limits, above 0 and below 1. Default 0.95.

- identity:

  How a cited work is known: `"work"` (default) or `"text"`; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).
  A table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  keeps the identity it was read with.

- sep:

  The separator between the references of a paper. Default `";"`.

- span:

  The citing years to keep, such as `c(1990, 2025)`; `NA` leaves an end
  open. Default `NULL`: every year.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id`. The references of the
  papers of `data` are counted from it, as from the table given alone.
  Default `NULL`: the references are in `data`, or `data` is the table.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with two tables. `plot(x)` draws the share
still cited of each cohort.

`get_results(x, "cohorts")`, one row per cohort (first citing year):
`cohort`; `works`, the works first cited that year; `percent_once`, the
percentage of them cited in one year only; `followed`, those with
`min_citations` citing papers or more; `ended` and `still_cited`, the
followed works that have left and that have not; `percent_ended`,
`ended` as a percentage of `followed` (`NA` when the cohort has no
curve: no exit can be seen yet, or no work of it is followed);
`median_years`, `median_lower` and `median_upper`, in years.

`get_results(x, "survival")`, one row per cohort and year since the
first citation, for the years in which an exit can be seen (no rows when
there are none): `cohort`, `years`, `at_risk`, `exits`, `survival`
(`S(t)`, a share from 0 to 1), `lower` and `upper` (its limits).

Raises `scientometrics_bad_input` for a bad argument, when `data` has no
column of references or of years, when a year is infinite or not a whole
number, when no paper has a reference, or when no reference names a
cited work. `plot(x)` raises it when no cohort has a curve.

## Details

A work enters in the first year a paper of the corpus cites it and
leaves the year after the last: the event is its first silent year after
its last citation, and its time in the corpus is `last - first + 1`
years. The end is dated back to that year once it is confirmed: a work
last cited in the final `buffer` years of the data has not left, since a
pause cannot yet be told from an end. It is followed to the end of the
data (`end - first` years) and counted as `still_cited`. The end of the
data is the last year in which a paper of the data has a reference, also
one whose references name no work; a year in which no paper has a
reference is not observed. With `buffer = 0` a citation in the last year
is an end, in the year after the data.

The share of a cohort still cited after `t` years is the product-limit
estimate of Kaplan and Meier (1958), \$\$S(t) = \prod\_{u \le t} (1 -
e_u / n_u),\$\$ where `n_u` works are still followed `u` years after
their first citation (`at_risk`) and `e_u` of them leave then (`exits`).
Its limits use Greenwood's (1926) variance on the log scale, \$\$S(t)
\exp(\pm z \sqrt{\textstyle\sum\_{u \le t} e_u / (n_u (n_u -
e_u))}),\$\$ the default of
[`survival::survfit()`](https://rdrr.io/pkg/survival/man/survfit.html),
the upper limit capped at 1 (both `NA` once \\(S(t) = 0\\), as in
`survfit()`). A curve runs for the years in which an exit can be seen,
`end - buffer - cohort + 1`, which for a recent cohort is none.
`median_years` is the first year with `S(t) <= 0.5`, and `median_lower`
and `median_upper` the first years at which the lower and the upper
limit reach 0.5 (to within rounding); each is `NA` when that is not
reached, never extrapolated. This first crossing is the rule of this
package: `survival`'s `quantile.survfit()` takes the middle of a flat
stretch of the curve at exactly 0.5 instead (a curve at 0.5 from year 1
until the next exit in year 3 gives 1 here and 2 there).

Milojevic, Radicchi and Walsh (2018) follow the careers of authors and
take an author as still active when the author published in the last
years of the database; that is the precedent for `buffer`. Survival
analysis of the last citation of a cited work is this package's
transfer, which no published work makes, and the event, no citation in
the corpus after a year, is a choice. The citations are those of the
corpus alone: a work no longer cited here may be cited elsewhere, and a
growing corpus cites more works each year, so survival rises with
growth.

The time of a work runs from its first citation in the corpus, not from
its first citation ever: the curves are conditional on the first
citation the corpus shows, and the observations given (the data and
`span`) decide a work's cohort. Any cohort can hold a work that was
cited before: one cited in 1998 and 2002 is in cohort 1998 with the
whole data and in cohort 2002 when `span` starts in 2000. The first
cohort holds most of them, every work cited both before the data and in
its first year. Milojevic and colleagues used earlier years to find the
true first appearances: read the early cohorts with care, or start the
data earlier than the years studied.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Greenwood, M. (1926). *The natural duration of cancer* (Reports on
Public Health and Medical Subjects No. 33). His Majesty's Stationery
Office.

Kaplan, E. L., & Meier, P. (1958). Nonparametric estimation from
incomplete observations. *Journal of the American Statistical
Association*, 53(282), 457-481.
[doi:10.1080/01621459.1958.10501452](https://doi.org/10.1080/01621459.1958.10501452)

Milojevic, S., Radicchi, F., & Walsh, J. P. (2018). Changing
demographics of scientific careers: The rise of the temporary workforce.
*Proceedings of the National Academy of Sciences*, 115(50), 12616-12623.
[doi:10.1073/pnas.1800478115](https://doi.org/10.1073/pnas.1800478115)

## See also

[`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md)
for the year-to-year classes,
[`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md),
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
for the same estimate of authors.

## Examples

``` r
papers <- data.frame(
  references = c(
    "Lee A., T1, J, 1, pp. 1-9, (2001)",
    "Lee A., T1, J, 1, pp. 1-9, (2001); Kim J., T2, J, 2, pp. 3-4, (2005)",
    "Kim J., T2, J, 2, pp. 3-4, (2005)",
    "Park S., T3, J, 3, pp. 5-6, (2008)"
  ),
  year = c(2010, 2011, 2012, 2020)
)
# Lee (cohort 2010) leaves after 2 years; Kim (cohort 2011) after 2 years.
lasting <- reference_survival(papers)
#> reference_survival: 5 references in 4 papers; 3 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
#> reference_survival: a last citation in 2018 or later is not an end (buffer = 3)
get_results(lasting, "cohorts")
#>  cohort works percent_once followed ended still_cited percent_ended
#>    2010     1            0        1     1           0           100
#>    2011     1            0        1     1           0           100
#>    2020     1          100        1     0           1            NA
#>  median_years median_lower median_upper
#>             2           NA           NA
#>             2           NA           NA
#>            NA           NA           NA
get_results(lasting, "survival")
#>  cohort years at_risk exits survival lower upper
#>    2010     1       1     0        1     1     1
#>    2010     2       1     1        0    NA    NA
#>    2010     3       0     0        0    NA    NA
#>    2010     4       0     0        0    NA    NA
#>    2010     5       0     0        0    NA    NA
#>    2010     6       0     0        0    NA    NA
#>    2010     7       0     0        0    NA    NA
#>    2010     8       0     0        0    NA    NA
#>    2011     1       1     0        1     1     1
#>    2011     2       1     1        0    NA    NA
#>    2011     3       0     0        0    NA    NA
#>    2011     4       0     0        0    NA    NA
#>    2011     5       0     0        0    NA    NA
#>    2011     6       0     0        0    NA    NA
#>    2011     7       0     0        0    NA    NA
```
