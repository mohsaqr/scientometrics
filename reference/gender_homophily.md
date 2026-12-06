# Test whether men and women co-author with their own gender more than chance

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

`gender_homophily()` asks whether men co-author with men, and women with
women, more often than chance would have them. It gives the homophily
coefficient of Holman and Morandin (2019) for all authors, for the first
authors and for the last authors: `alpha` is how much more often a
co-author of a man is a man than a co-author of a woman is, and
`alpha_prime` is `alpha` less its value when the genders are shuffled
among the authors. `alpha_prime` above 0 is homophily.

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

  The columns within which the genders are shuffled:
  `c("journal", "year")` (default), either one, or `NULL` for the whole
  corpus. A column the data does not have is left out, and a message
  says so.

- permutations:

  How many shuffles, a whole number from 1 to `.Machine$integer.max`.
  Default 1000.

- bootstrap:

  How many resamples of the papers, a whole number from 1 to
  `.Machine$integer.max`. Default 1000.

- seed:

  The seed of the shuffles and resamples, a number within R's integer
  range, or `NULL` to use the caller's random state. Default 1.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- interval_shuffles:

  How many of the shuffles (the bank) are resampled with the papers to
  give each resample its null median, for the interval of `alpha_prime`.
  A whole number from 0 to `.Machine$integer.max`. Default 50 (at most
  `permutations` are used); 0 skips that interval.

- min_stratum:

  The fewest papers a stratum must hold for its papers to be measured, a
  finite whole number. Default 1: every paper.

- adjust:

  An adjustment of the p-values for the three rows, if wanted: a method
  of [`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such
  as `"BH"`. Default `"none"`: no adjustment is made and the result has
  no `p_adjusted`.

- shuffle:

  What the genders are shuffled among. `"places"` (default, as Holman
  and Morandin): the author places of a stratum, so one author on
  several papers can get different genders in a shuffle. `"authors"`:
  the authors, each keeping one gender on all their papers; an author
  belongs to the stratum that holds most of their papers (the first
  among equals). Use it when authors recur: place by place, the papers
  of one team count as independent and the p-value can be far too small.
  A classed message (`scientometrics_recurring_authors`) counts the
  places of authors seen before.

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

A `scientometrics_result` of kind `"gender_homophily"`, a list of two
data frames.

`get_results(x, "homophily")`, one row per set of authors:

- `authors`: `"all"`, `"first"` or `"last"`.

- `papers`: papers measured (two authors or more, each with a gender),
  the same on the three rows.

- `p`, `q`: the mean share of men among the co-authors of a man (of a
  man first or last author), and of a woman; 0 to 1.

- `alpha`: `p - q`, -1 to 1; `conf_low`, `conf_high`: its 95% bootstrap
  percentile interval.

- `null_median`: the median `alpha` of the shuffles with a value.

- `alpha_prime`: `alpha - null_median`; 0 is no homophily, above 0
  homophily.

- `p_value`: the two-sided permutation p-value; `p_adjusted`, only with
  `adjust`.

- `alpha_prime_low`, `alpha_prime_high`: the 95% bootstrap percentile
  interval of `alpha_prime`, each resample with its own null from the
  bank.

- `shuffles`: the shuffles with a value, on which `null_median` and
  `p_value` rest; `resamples` and `alpha_prime_resamples`: the resamples
  with a value, on which each interval rests (`NA` when the estimate is
  `NA` or the interval is skipped).

A set without a paper of one sex (no woman first author, say) has `NA`
in `p` or `q` and in `alpha`, `alpha_prime`, `p_value`, `p_adjusted` and
the intervals; its `null_median` can still have a value, since the
shuffles can put a woman first.

`get_results(x, "strata")`, one row per stratum of the shuffle: the
columns of `within` the data has (`journal`, `year`), `papers` (with two
authors or more, each with a gender, counted before `min_stratum`),
`authorships`, `women` (their share of the authorships, not of distinct
people) and `kept` (`papers` at least `min_stratum`), largest first.
`plot(x)` draws `alpha` with its interval beside the null median.

Raises `scientometrics_bad_input` for an argument not as described, when
the data has no `gender`, when no paper has two authors with a gender
each, when no stratum holds `min_stratum` papers, and when the papers
kept have no man or no woman. Messages count the papers left out; the
message of class `scientometrics_small_strata` counts the papers alone
in their stratum. Warns with `scientometrics_boot_undefined` when some
resamples have no value for a row that has one (counted apart for
`alpha` and `alpha_prime`), and with `scientometrics_bank_undefined`
when the bank has no value for a row with an estimate.

## Details

The genders are read from the `gender` column
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds. As in Holman and Morandin, a paper counts only when it has two
authors or more and every author has a gender (`"female"` or `"male"`);
a message counts the papers left out.

**The coefficient.** For all authors, `p` is the share of men among the
co-authors of a man, averaged over the papers with a man, and `q` the
share of men among the co-authors of a woman, averaged over the papers
with a woman. On a paper of `n` authors, `m` of them men: \$\$p =
\mathrm{mean}\_{m \ge 1} \frac{m - 1}{n - 1}, \qquad q =
\mathrm{mean}\_{m \< n} \frac{m}{n - 1}, \qquad \alpha = p - q.\$\$ For
the first (last) authors, `p` is the share of men among the co-authors
of the first (last) author, averaged over the papers whose first (last)
author is a man, and `q` the same over those whose first (last) author
is a woman. For all authors `alpha` is not 0 by chance when papers are
small, because nobody is their own co-author: on three-author papers
whose authors are men or women independently with probability 1/2,
`p = 2.5/7` and `q = 4.5/7`, so `alpha = -2/7`. The measure is therefore
`alpha_prime`, the distance from the shuffles.

**The null.** The genders are shuffled among the author places of each
stratum (`within`; see `shuffle` for the shuffle among authors), every
paper keeping its number of authors, `permutations` times, and `alpha`
is computed on each shuffle. The shuffle fixes the number of men in each
stratum, so the number on a paper is hypergeometric rather than
binomial. It treats author places as exchangeable: one author on several
papers can get different genders in a shuffle. `null_median` is the
median of the shuffles with a value, and
`alpha_prime = alpha - null_median` is the effect.

**The p-value** is two-sided, on the distance of `alpha` from a centre:
the median of all the values, the observed `alpha` and the shuffled ones
together. With `B` shuffles, `b` of them at least as far from the centre
as the data, \$\$p = \frac{1 + b}{1 + B}\$\$ (Phipson & Smyth, 2010),
never 0. Under the null the observed and the shuffled values are
exchangeable, and a centre that treats them all alike keeps their
distances exchangeable, so the p-value is valid (`P(p <= a) <= a` for
`a` a multiple of `1 / (1 + shuffles)`). The distance is from the
typical value under the null, not from 0. Holman and Morandin publish a
different rule: the share of shuffles whose `|alpha|` is strictly above
the observed `|alpha|`, which can be 0, and which for all authors, whose
null is far from 0, tests a question that is not homophily and can give
a p-value near 1 for a clear homophily. Shuffles without a value (no
woman first author in the shuffle, say) are left out: `shuffles` counts
those used. A tie with the data, to rounding, counts as at least as far.

The p-values are not adjusted for the three rows. With `adjust`,
`p_adjusted` applies that method of
[`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) to the rows
that have a p-value. The three rows rest on the same papers and the same
shuffles, so they are dependent, and the false discovery rate control of
a method proved for independent tests (Benjamini & Hochberg, 1995) is
not guaranteed here: read `p_adjusted` as a guide.

**The intervals.** `conf_low` and `conf_high` are the 2.5th and 97.5th
percentiles of `alpha` over `bootstrap` resamples of the papers, as in
Holman and Morandin; resamples without a value for a row are left out,
and a warning says how many. Papers are resampled as independent units,
although an author on several papers ties them together.

`alpha_prime_low` and `alpha_prime_high` are the same percentiles of
`alpha_prime` over the same resamples, each resample carrying its own
null, read from a fixed bank: the first
`K = min(interval_shuffles, permutations)` shuffled corpora. With
`m_K(x*)` the median `alpha` of the bank on the papers of resample `x*`,
`m_K(x)` that median on all the papers and `m_B(x)` the `null_median`, a
resample's `alpha_prime` is `alpha(x*) - m_K(x*) + (m_K(x) - m_B(x))`,
so the resample that draws every paper once gives the point estimate.
The interval carries how the null moves with the papers drawn (their
sizes and strata), as measured on the bank. It is a nominal 95% interval
conditional on that bank: its ends can change with `K` and the seed,
materially when `K` is small, and its coverage is not established when
authors recur across papers. Shuffling each resample afresh is not used
because it changes the null: a paper drawn twice into a small stratum
becomes two papers whose genders a new shuffle can mix, which the data
never could. When the bank has no value on the whole data for a row,
that row has no interval of `alpha_prime`, and a warning says so.
`interval_shuffles = 0` skips this interval.

**The strata.** Shuffling within each journal and year keeps a journal
or a year with more women from posing as homophily (a Wahlund effect,
which Holman and Morandin avoided by computing `alpha` journal by
journal and period by period). The price: a paper alone in its stratum
keeps its mix of men and women in every shuffle, so its share of `alpha`
for all authors is the same in the data and in the null (only the order
of its byline can change, so for first and last authors it can still
move), and strata of two or three papers can exchange little. A corpus
of many venues with a few papers each (conference series, a topic
search) has many such papers, whose part of `alpha` is the same in the
data and in the null, which dilutes the difference; a classed message
counts them. `within = "year"` keeps them in play at the risk of the
journal effect; `min_stratum` leaves out the papers of the smaller
strata, which changes the papers measured. A paper without a journal or
year shares the stratum of the others without one, which is never merged
with a written value (a journal named `"NA"` is a journal). Journals
whose names differ only by capitals are one journal, shown in their most
used spelling, and an empty name is no name. A year must be a whole
number.

**Sampler and seed.** Each shuffle orders the places of a stratum by a
permutation from [`sample.int()`](https://rdrr.io/r/base/sample.html),
so it is exactly uniform under R's default sampler
(`RNGkind(sample.kind = "Rejection")`), and slightly non-uniform under
the legacy `"Rounding"`. With a number for `seed`, the shuffles and
resamples run from that seed and the caller's random state is put back
afterwards. With `NULL`, they draw from the caller's random state, which
moves on.

## References

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B (Methodological), 57*(1),
289-300.
[doi:10.1111/j.2517-6161.1995.tb02031.x](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x)

Holman, L., & Morandin, C. (2019). Researchers collaborate with
same-gendered colleagues more often than expected across the life
sciences. *PLoS ONE, 14*(4), e0216128.
[doi:10.1371/journal.pone.0216128](https://doi.org/10.1371/journal.pone.0216128)

Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
zero: Calculating exact p-values when permutations are randomly drawn.
*Statistical Applications in Genetics and Molecular Biology, 9*(1),
Article 39.
[doi:10.2202/1544-6115.1585](https://doi.org/10.2202/1544-6115.1585)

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
