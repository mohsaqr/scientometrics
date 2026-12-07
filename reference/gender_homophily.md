# Test gender homophily in co-authorship

Gender homophily is the tendency of researchers to co-author with
researchers of the same gender. `gender_homophily()` estimates the
homophily coefficient \\(\alpha\\) and tests it against a permutation
null model, for all authors, first authors and last authors.

## Usage

``` r
gender_homophily(
  data,
  within = c("journal", "year"),
  permutations = 1000,
  bootstrap = 1000,
  seed = 1,
  sep = ";",
  span = NULL,
  interval_shuffles = 50,
  min_stratum = 1,
  adjust = "none",
  shuffle = c("places", "authors"),
  authors = c("all", "first", "last"),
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
  adds; a journal (`SO`) and a year (`PY`) for the strata.

- within:

  Strata of the permutation: `c("journal", "year")` (default), one of
  the two, or `NULL` for the whole corpus. A column absent from the data
  is omitted with a message.

- permutations:

  Number of permutations \\(B\\); a positive integer. Default 1000.

- bootstrap:

  Number of bootstrap samples of papers; a positive integer. Default
  1000.

- seed:

  Seed of the permutations and bootstrap samples; an integer, or `NULL`
  for the random state of the session. Default 1. With a seed, the
  random state of the session is unchanged.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- interval_shuffles:

  Number of permutations \\(K\\) for the confidence interval of
  `alpha_prime`; a non-negative integer, at most `permutations` are
  used. Default 50; 0 omits the interval.

- min_stratum:

  Minimum number of papers per stratum. Default 1.

- adjust:

  Adjustment of the p-values for the number of tests; a method of
  [`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such as
  `"BH"`. Default `"none"`.

- shuffle:

  Unit of the permutation:

  - `"places"` (default): authorships;

  - `"authors"`: authors, each with one gender on all papers. An author
    belongs to the stratum with most papers of that author; ties are
    resolved by the earliest year, then by journal in alphabetical
    order.

- authors:

  Sets of authors tested: `"all"`, all pairs of authors on a paper;
  `"first"` and `"last"`, the first or last author and the co-authors.
  Default: all three.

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

A `scientometrics_result` with two tables.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws
\\(\alpha\\) with its confidence interval and the null median.

`get_results(x, "homophily")`, one row per set of authors:

- `authors`: `"all"`, `"first"` or `"last"`;

- `papers`: number of papers included;

- `p`, `q`: proportions of men among the co-authors of men and of women;

- `alpha`, `conf_low`, `conf_high`: coefficient and 95% confidence
  interval;

- `null_median`: median of the permutations;

- `alpha_prime`, `alpha_prime_low`, `alpha_prime_high`: corrected
  coefficient and 95% confidence interval;

- `p_value`: two-sided permutation p-value; `p_adjusted`, with `adjust`;

- `shuffles`, `resamples`, `alpha_prime_resamples`: numbers of
  permutations and bootstrap samples with a defined value.

The estimates are `NA` for a set without men or without women.

`get_results(x, "strata")`, one row per stratum, largest first:

- `journal`, `year`: the stratum, for the columns in `within`;

- `papers`, `authorships`: numbers of papers and authorships;

- `women`: proportion of women among the authorships;

- `kept`: whether the stratum has at least `min_stratum` papers.

## Estimator

For all authors, on a paper with \\(n\\) authors, of whom \\(m\\) are
men, \$\$p = \mathrm{mean}\_{m \ge 1} \frac{m - 1}{n - 1}, \qquad q =
\mathrm{mean}\_{m \< n} \frac{m}{n - 1}, \qquad \alpha = p - q,\$\$
where \\(p\\) is the proportion of men among the co-authors of men and
\\(q\\) the proportion of men among the co-authors of women. For first
(last) authors, \\(p\\) is the mean proportion of men among the
co-authors over papers with a man as first (last) author, and \\(q\\)
the same over papers with a woman in that position.

## Null model

The expected value of \\(\alpha\\) under random mixing is negative for
small teams, because authors are excluded from their own set of
co-authors. For teams of three with gender assigned independently with
probability 1/2, the expected value is -2/7. Genders are therefore
permuted among the authorships of each stratum (journal and year by
default), with team sizes fixed. The corrected coefficient \\(\alpha'\\)
(`alpha_prime`) is the difference between \\(\alpha\\) and the median of
the permutations (`null_median`).

## Inference

The p-value is two-sided, \$\$P = \frac{1 + b}{1 + B},\$\$ where \\(b\\)
of \\(B\\) permutations are at least as far as the observed \\(\alpha\\)
from the median of the observed and permuted values together. The common
centre preserves exchangeability under the null hypothesis. A comparison
of absolute values of \\(\alpha\\) with zero is uninformative for all
authors, because the null distribution is centred below zero.

Confidence intervals are 95% percentile bootstrap intervals over papers.
For \\(\alpha'\\), each bootstrap sample \\(x^\*\\) is corrected with
its own null median, computed from the first \\(K\\) permutations
(`interval_shuffles`): \$\$\alpha'(x^\*) = \alpha(x^\*) - m_K(x^\*) +
m_K(x) - m_B(x),\$\$ where \\(m_K\\) and \\(m_B\\) are the medians of
\\(K\\) and \\(B\\) permutations. The limits depend on the permutations
drawn, materially for small \\(K\\).

P-values are unadjusted by default. The three tests share papers and
permutations and are dependent; the Benjamini-Hochberg control of the
false discovery rate was proved for independent tests.

## Interpretation

\\(\alpha' \> 0\\) indicates homophily, \\(\alpha' = 0\\) random mixing,
and \\(\alpha' \< 0\\) heterophily. Permutation within journals and
years prevents differences in gender composition between venues or
periods from appearing as homophily (the Wahlund effect).

## Assumptions

- Only papers with at least two authors, all with an assigned gender,
  are included. The missing genders are assumed unrelated to mixing.

- Permutation of authorships treats the papers of one author as
  independent. P-values are too small when authors recur;
  `shuffle = "authors"` permutes genders among authors. The bootstrap
  also treats papers as independent.

- A paper alone in its stratum keeps its gender composition in every
  permutation of authorships and contributes no information on all
  authors. In corpora with few papers per journal and year,
  `within = "year"` retains more information without control for
  journals, and `min_stratum` excludes small strata.

- Papers without a journal or year form a stratum of their own.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no `gender`
  column; no paper with two authors of assigned gender; no stratum with
  `min_stratum` papers; only men or only women among the authors.

- Warning `scientometrics_boot_undefined`: bootstrap samples without a
  defined estimate.

- Warning `scientometrics_bank_undefined`: no defined null median for
  the interval of `alpha_prime`.

- Message `scientometrics_small_strata`: number of papers alone in a
  stratum.

- Message `scientometrics_recurring_authors`: number of authorships of
  recurring authors.

## See also

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
to add the genders,
[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
for the share of women.

## Examples

``` r
# 30 three-author papers, five mixes of men and women, all in one year.
papers <- data.frame(
  AU = sprintf("A%d;B%d;C%d", 1:30, 1:30, 1:30),
  gender = rep(c("male;male;male", "female;female;female", "male;male;female",
                 "female;female;male", "male;female;female"), 6),
  PY = 2020
)
homophily <- gender_homophily(papers, within = NULL, permutations = 200,
                              bootstrap = 200, interval_shuffles = 20)
#> gender_homophily: 30 of 30 papers with authors have two authors or more, each with a gender; 0 have one author and 0 an author without one
homophily
#> Gender homophily of co-authorship, 30 papers, 200 shuffles of places; alpha_prime interval on a bank of 20 shuffles
#>  authors papers     p    q  alpha  conf_low conf_high null_median alpha_prime
#>      all     30 0.375 0.50 -0.125 -0.304879   0.09356    -0.30342     0.17842
#>    first     30 0.500 0.25  0.250 -0.004759   0.47696    -0.02632     0.27632
#>     last     30 0.500 0.50  0.000 -0.348981   0.30131    -0.01881     0.01881
#>  p_value alpha_prime_low alpha_prime_high shuffles resamples
#>   0.0199        0.008108           0.4232      200       200
#>   0.0398       -0.032012           0.5458      200       200
#>   0.9701       -0.333979           0.3494      200       200
#>  alpha_prime_resamples
#>                    200
#>                    200
#>                    200
#> 
#> strata:
#>  papers authorships  women kept
#>      30          90 0.5333 TRUE
get_results(homophily, "strata")
#>  papers authorships     women kept
#>      30          90 0.5333333 TRUE
```
