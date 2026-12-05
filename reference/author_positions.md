# Count the places of each author on the byline and the credit they take

`author_positions()` gives, for each author, the papers, the credit for
them under a counting method, and how often the author is the only
author, the first, the last or in the middle of the byline. It answers
who leads the papers of a field and who contributes to them, and how a
ranking of authors moves with the way a paper is shared among them.

## Usage

``` r
author_positions(
  data,
  n = 20,
  counting = c("flae_normalized", "fractional", "full", "harmonic_parabolic", "first",
    "last", "harmonic", "position_weighted"),
  position_weights = c(1, 0.8, 0.6, 0.4),
  gender = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with authors (`AU`)
  in the order of the byline. A year (`PY`) is needed only with `span`,
  and a `gender` column only with `gender`.

- n:

  How many authors to return, those with most papers first (then most
  credit): a whole number of 1 or more, or `Inf` or `"all"` for every
  one. Default 20.

- counting:

  The credit an author takes for a paper: `"flae_normalized"` (default),
  `"fractional"`, `"full"`, `"harmonic_parabolic"`, `"first"`, `"last"`,
  `"harmonic"` or `"position_weighted"`, by its whole name (see
  Details).

- position_weights:

  For `counting = "position_weighted"`: positive weights for the places
  on the byline, the first author's first. On each paper they are
  divided by their sum; the last weight serves every later place.
  Default `c(1, 0.8, 0.6, 0.4)`.

- gender:

  `"female"` or `"male"`: the table of the women or of the men alone.
  `"compared"`: the table of all, with a column `gender` and a further
  table `gender` that sets women, men and the authors left unassigned
  side by side. The genders are read from the `gender` column that
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  adds. Default `NULL`: gender is not looked at.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- remove:

  Values left out of the entries described: the search terms of the
  study or words too general to say anything. A character vector, or a
  data frame or file whose first column holds them. Only a whole value
  is left out, never part of one; capitals and spacing are overlooked.
  The data is not changed, and a message counts what was left out.
  Default `NULL`: nothing.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` of kind `"positions"`, a list of data frames.

`get_results(x, "positions")`, one row per author, at most `n`:
`author`, `papers`, `credit` (under `counting`), `sole`, `first`,
`last`, `middle`, `multi_authored` (papers with two authors or more),
`percent_first`, `percent_last` and `percent_middle` (of
`multi_authored`; `NA` without any), `lead`, and with
`gender = "compared"` the author's `gender`.

With `gender = "compared"`, `get_results(x, "gender")`, one row per
gender over all its authors, not the first `n`: `gender`, `authors`,
`papers`, `papers_per_author`, `median_papers`, `credit_per_author`,
`percent_sole` (of its authorships), `percent_first`, `percent_last`,
`percent_middle` (of its authorships on papers with two authors or more)
and `percent_lead` (of its authors). `plot(x, type = "gender")` draws
it.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers or has no authors, when no paper has an author, when `n`,
`counting`, `position_weights`, `gender` or `sep` is not as described,
when no author is left after `remove`, and when no author has the gender
asked for.

## Details

The first and the last author are read on papers with two authors or
more; a paper with one author is `sole`, counted apart. The shares are
of the author's papers with two authors or more. `lead` is `TRUE` for an
author who is the first or the only author of at least one paper
(Milojevic, Radicchi & Walsh, 2018); their further rule for bylines in
alphabetical order needs the corresponding author, which the data does
not hold, and is not applied. In a field that lists authors
alphabetically the place says nothing: see
[`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
first.

`counting` sets the credit an author takes for a paper of `n` authors,
in which the author holds place `i`. Every method but `"full"` gives the
paper away once: the credits of a paper add to 1.

- `"full"` gives each author 1, and `"fractional"` gives each `1/n`.
  Waltman (2016) reads the two as measures of different things,
  participation and contribution.

- `"first"` and `"last"` give the whole paper to one author.

- `"flae_normalized"` (the default) is the first-last-author-emphasis of
  Tscharntke et al. (2007): the first author takes all of the paper, the
  last author half of it, and each author between them `1/n`. As
  published, the credits of a paper add to more than 1 (2.1 for five
  authors); here they are divided by their sum (0.476, 0.095, 0.095,
  0.095, 0.238 for five authors). The division is an adaptation, not the
  published scoring.

- `"harmonic_parabolic"` gives most to the first and the last author and
  least to the middle of the byline (Aziz & Rozing, 2013): \$\$\frac{1 +
  \|n + 1 - 2i\|}{n^2/2 + n(1 - D)},\$\$ with `D = 0` for an even number
  of authors and `1 / (2n)` for an odd one: 3/7, 1/7, 3/7 for three
  authors. Against the contribution statements of papers in chemical
  biology it distributed the credit as the authors' tasks did better
  than the arithmetic, fractional, geometric and harmonic methods
  (Sundling, 2023).

- `"harmonic"` gives `1/i`, divided by its sum over the paper (Hagen,
  2008), and `"position_weighted"` the weights of `position_weights`,
  divided by their sum over the paper. Both put the last author lowest
  or near it; the choice between them is a judgement.

The credit of a paper is shared among all its authors before `remove`
leaves any out. The papers are those in the data: on an export about one
topic they are the author's papers on that topic, not the author's work.

## References

Aziz, N. A., & Rozing, M. P. (2013). Profit (p)-index: The degree to
which authors profit from co-authors. *PLoS ONE, 8*(4), e59814.
[doi:10.1371/journal.pone.0059814](https://doi.org/10.1371/journal.pone.0059814)

Hagen, N. T. (2008). Harmonic allocation of authorship credit:
Source-level correction of bibliometric bias assures accurate
publication and citation analysis. *PLoS ONE, 3*(12), e4021.
[doi:10.1371/journal.pone.0004021](https://doi.org/10.1371/journal.pone.0004021)

Milojevic, S., Radicchi, F., & Walsh, J. P. (2018). Changing
demographics of scientific careers: The rise of the temporary workforce.
*Proceedings of the National Academy of Sciences, 115*(50), 12616-12623.
[doi:10.1073/pnas.1800478115](https://doi.org/10.1073/pnas.1800478115)

Sundling, P. (2023). Author contributions and allocation of authorship
credit: Testing the validity of different counting methods in the field
of chemical biology. *Scientometrics, 128*(5), 2737-2762.
[doi:10.1007/s11192-023-04680-y](https://doi.org/10.1007/s11192-023-04680-y)

Tscharntke, T., Hochberg, M. E., Rand, T. A., Resh, V. H., & Krauss, J.
(2007). Author sequence and credit for contributions in multiauthored
publications. *PLoS Biology, 5*(1), e18.
[doi:10.1371/journal.pbio.0050018](https://doi.org/10.1371/journal.pbio.0050018)

Waltman, L. (2016). A review of the literature on citation impact
indicators. *Journal of Informetrics, 10*(2), 365-391.
[doi:10.1016/j.joi.2016.02.007](https://doi.org/10.1016/j.joi.2016.02.007)

## See also

[`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
to check the bylines for alphabetical order first;
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md),
[`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md),
[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md).

## Examples

``` r
papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M;KIM J"),
  PY = c(2020, 2021, 2021, 2022)
)
author_positions(papers)
#> Byline positions, flae-normalized counting: 4 of 4 authors
#>  author papers credit sole first last middle multi_authored percent_first
#>   KIM J      4 2.2727    1     1    2      0              3         33.33
#>   LEE A      2 0.8788    0     1    1      0              2         50.00
#>   CHO M      1 0.6667    0     1    0      0              1        100.00
#>  PARK S      1 0.1818    0     0    0      1              1          0.00
#>  percent_last percent_middle  lead
#>         66.67              0  TRUE
#>         50.00              0  TRUE
#>          0.00              0  TRUE
#>          0.00            100 FALSE
author_positions(papers, counting = "fractional")
#> Byline positions, fractional counting: 4 of 4 authors
#>  author papers credit sole first last middle multi_authored percent_first
#>   KIM J      4 2.3333    1     1    2      0              3         33.33
#>   LEE A      2 0.8333    0     1    1      0              2         50.00
#>   CHO M      1 0.5000    0     1    0      0              1        100.00
#>  PARK S      1 0.3333    0     0    0      1              1          0.00
#>  percent_last percent_middle  lead
#>         66.67              0  TRUE
#>         50.00              0  TRUE
#>          0.00              0  TRUE
#>          0.00            100 FALSE
author_positions(papers, counting = "harmonic_parabolic", n = 2)
#> Byline positions, harmonic-parabolic counting: 2 of 4 authors
#>  author papers credit sole first last middle multi_authored percent_first
#>   KIM J      4 2.4286    1     1    2      0              3         33.33
#>   LEE A      2 0.9286    0     1    1      0              2         50.00
#>  percent_last percent_middle lead
#>         66.67              0 TRUE
#>         50.00              0 TRUE
```
