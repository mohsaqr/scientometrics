# Measure how old the references of a corpus are, year by year

`reference_age()` measures how old the works a corpus cites are, citing
year by citing year: the mean and median age of the references, the
share that is recent (Price's index) and the share that is old. For each
citing paper it also gives the mean age of its references and how much
they spread. It answers whether a field builds on recent or on old work,
and how that changes over time.

## Usage

``` r
reference_age(
  data,
  recent = 5,
  old = 10,
  window = 100,
  identity = c("work", "text"),
  sep = ";",
  span = NULL,
  id = NULL,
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

- recent:

  The age up to which a reference counts as recent, for `price_index`:
  one whole number, 0 or more. Default 5.

- old:

  The age from which a reference counts as old, for `percent_old`: one
  whole number, 1 or more. Default 10.

- window:

  The largest age counted: one whole number, 1 or more (`Inf` for no
  limit). Default 100.

- identity:

  How a cited work is known: `"work"` (default) or `"text"`; see
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md).
  The age of a reference does not depend on it, but the measures do: two
  spellings of one work in a paper are one reference under an identity
  that merges them and two under one that does not, so they weigh once
  or twice in that paper's year. A table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  keeps the identity it was read with; another `identity` given with it
  is refused.

- sep:

  The separator between the references of a paper. Default `";"`.

- span:

  The citing years to keep, such as `c(1990, 2025)`; `NA` leaves an end
  open. Default `NULL`: every year.

- id:

  The column of `data` that names each paper, such as `"id"`; its values
  must be present, not blank, and differ from paper to paper. Given, the
  `papers` table has a column `id` beside `paper`. For a table of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  give `id` there. Default `NULL`.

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

A `scientometrics_result` with two tables.

`get_results(x, "ages")`: one row per citing year:

- `year`: the citing year;

- `papers`: papers of the year with at least one reference;

- `references`: their references (distinct works per paper, with or
  without a year);

- `dated`: the references with an age from 0 to `window`, on which every
  age measure is computed;

- `mean_age`, `median_age`: in years, `NA` for a year with no dated
  reference;

- `price_index`: percent of the dated references at most `recent` years
  old;

- `percent_old`: percent at least `old` years old.

`get_results(x, "papers")`: one row per citing paper with a dated
reference: `paper` (its row in `data`), `id` (when `id` is given),
`year`, `references` (its dated references), `mean_age`, `sd_age` (the
sample standard deviation, `NA` for one reference) and `cov_age`
(`sd_age / mean_age`, `NA` when the mean is 0 or the deviation is `NA`).
With no dated reference it has no rows and the same columns.

Raises `scientometrics_bad_input` for a bad argument, when `data` has no
column of references or of years, when a year is infinite or not a whole
number, when no paper with a year has a reference, or when a table of
[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
is given with another `identity` or with `id`.

## Details

The age of a reference is the year of the citing paper minus the year of
the cited work: \\(a = y\_{citing} - y\_{cited}\\). A reference whose
year cannot be read has no age and is left out of the ages (it still
counts in `references`). Ages below 0 (a work cited before its year:
in-press work, or a misread year) and above `window` are left out and
counted in a message (Lariviere, Archambault and Gingras, 2008, read 100
years). A work cited twice in one paper counts once.

For the \\(n\\) ages \\(a_1, \dots, a_n\\) of the references made in a
citing year:

- `mean_age` \\(= \frac{1}{n}\sum_i a_i\\).

- `median_age`: the median age, the citing half-life (R's
  [`median()`](https://rdrr.io/r/stats/median.html): the mean of the two
  middle ages when \\(n\\) is even).

- `price_index` \\(= 100 \cdot n\_{r} / n\\), where \\(n\_{r}\\) is the
  number of ages at most \\(r\\) = `recent`. Price (1970) took the share
  of references to "the last five years"; Egghe (1997) defines it as the
  share not older than a given age. With `recent = 5` a reference of the
  citing year and of the five years before it is recent (six publication
  years); `recent = 4` reads "the last five years" as five publication
  years.

- `percent_old` \\(= 100 \cdot n\_{o} / n\\), where \\(n\_{o}\\) is the
  number of ages at least \\(o\\) = `old` (Verstak and colleagues, 2014,
  used 10 years).

Every measure of a year is over its dated references: the references of
its papers (each work once per paper, also a reference that names no
work but has a year) with an age from 0 to `window`. A paper with many
references weighs more than one with few; and comparing the Price index
with another study needs the same `window` and the same reading of
"recent".

For each citing paper, `cov_age` is the coefficient of variation of the
ages of its references, `sd_age / mean_age`, the spread of the ages that
Mukherjee, Romero, Jones and Uzzi (2017) relate to the impact of a
paper.

Egghe (1997) shows that the Price index is a function of the mean and of
the median reference age under a model of exponential ageing (the number
of references decreasing exponentially with age). The Price index here
is counted directly, with no model: two years with the same mean and
median age can have different Price indexes.

These are synchronous measures (the references made in a year, looking
back), not corrected for the growth of the literature: in a growing
literature references are younger only because there is more recent work
to cite (Egghe, 1997).

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Egghe, L. (1997). Price index and its relation to the mean and median
reference age. *Journal of the American Society for Information
Science*, 48(6), 564-573.
[doi:10.1002/(SICI)1097-4571(199706)48:6\<564::AID-ASI8\>3.0.CO;2-S](https://doi.org/10.1002/%28SICI%291097-4571%28199706%2948%3A6%3C564%3A%3AAID-ASI8%3E3.0.CO%3B2-S)

Lariviere, V., Archambault, E., & Gingras, Y. (2008). Long-term
variations in the aging of scientific literature: From exponential
growth to steady-state science (1900-2004). *Journal of the American
Society for Information Science and Technology*, 59(2), 288-296.
[doi:10.1002/asi.20744](https://doi.org/10.1002/asi.20744)

Mukherjee, S., Romero, D. M., Jones, B., & Uzzi, B. (2017). The nearly
universal link between the age of past knowledge and tomorrow's
breakthroughs in science and technology: The hotspot. *Science
Advances*, 3(4), e1601315.
[doi:10.1126/sciadv.1601315](https://doi.org/10.1126/sciadv.1601315)

Price, D. J. de S. (1970). Citation measures of hard science, soft
science, technology, and nonscience. In C. E. Nelson & D. K. Pollock
(Eds.), *Communication among scientists and engineers* (pp. 3-22).
Heath.

Verstak, A., Acharya, A., Suzuki, H., Henderson, S., Iakhiaev, M., Lin,
C. C. Y., & Shetty, N. (2014). On the shoulders of giants: The growing
impact of older articles. arXiv:1411.0275.
[doi:10.48550/arXiv.1411.0275](https://doi.org/10.48550/arXiv.1411.0275)

## See also

[`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
to read the references once,
[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md)
for the spectrogram of the cited years,
[`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md),
[`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md).

## Examples

``` r
papers <- data.frame(
  id = c("P1", "P2"),
  references = c(
    "Lee A., T1, J X, 1, pp. 1-9, (2001); Kim J., T2, J Y, 2, pp. 3-4, (2010)",
    "Lee A., T1, J X, 1, pp. 1-9, (2001)"
  ),
  year = c(2015, 2020)
)
# 2015: ages 14 and 5 (mean 9.5, half of them recent); 2020: age 19.
aged <- reference_age(papers, id = "id")
#> reference_age: 3 references in 2 papers; 2 distinct cited works (identity "work"); 0 references without a year; 0 that name no work (no letter but a year or a page)
get_results(aged, "ages")
#>  year papers references dated mean_age median_age price_index percent_old
#>  2015      1          2     2      9.5        9.5          50          50
#>  2020      1          1     1     19.0       19.0           0         100
get_results(aged, "papers")
#>  paper id year references mean_age   sd_age   cov_age
#>      1 P1 2015          2      9.5 6.363961 0.6698906
#>      2 P2 2020          1     19.0       NA        NA
```
