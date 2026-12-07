# Estimate byline positions and authorship credit

`author_positions()` counts, for each author, the papers as sole, first,
middle and last author, and the credit for these papers under a counting
method. Full and fractional counting measure participation and
contribution; the other methods depend on the position on the byline.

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
  in byline order. A year (`PY`) is required for `span` and `drop`, a
  `gender` column for `gender`.

- n:

  Number of authors returned, ranked by papers, then by credit; a
  positive integer, `Inf` or `"all"`. Default 20.

- counting:

  Counting method, by its full name: `"flae_normalized"` (default),
  `"fractional"`, `"full"`, `"harmonic_parabolic"`, `"first"`, `"last"`,
  `"harmonic"` or `"position_weighted"`; see Estimator.

- position_weights:

  Positive weights of the byline positions, first author first, for
  `counting = "position_weighted"`. The last weight applies to all later
  positions. Default `c(1, 0.8, 0.6, 0.4)`.

- gender:

  Analysis by gender, from the `gender` column of
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md):

  - `NULL` (default): all authors, without gender;

  - `"female"`, `"male"`: women or men only;

  - `"compared"`: all authors, with a second table by gender.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Authors excluded from the table: a character vector, or a data frame
  or file with the names in the first column. Whole names are matched
  without regard to capitals and spacing. Default `NULL`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table, or two with
`gender = "compared"`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
positions of each author; `plot(x, type = "gender")` draws the
comparison by gender.

`get_results(x, "positions")`, one row per author, at most `n`:

- `author`, `papers`: name and number of papers;

- `credit`: sum of the credits under `counting`;

- `sole`, `first`, `last`, `middle`: number of papers in each position;

- `multi_authored`: number of papers with at least two authors;

- `percent_first`, `percent_last`, `percent_middle`: percentages of
  `multi_authored`; `NA` without such papers;

- `lead`: whether the author is the first or sole author of a paper;

- `gender`: with `gender = "compared"`.

`get_results(x, "gender")`, one row per gender (`"female"`, `"male"`,
`"unassigned"`), over all authors regardless of `n`:

- `authors`, `papers`: numbers of authors and authorships;

- `papers_per_author`, `median_papers`, `credit_per_author`: mean and
  median papers and mean credit per author;

- `percent_sole`: percentage of the authorships;

- `percent_first`, `percent_last`, `percent_middle`: percentages of the
  authorships on papers with at least two authors; `NA` without such
  authorships;

- `percent_lead`: percentage of lead authors among the authors.

## Estimator

On a paper with \\(n\\) authors, the author in position \\(i\\) receives
the credit \\(c_i\\). The credit of an author is the sum over papers.

- `"flae_normalized"` (default): first-last-author emphasis, with \\(w_1
  = 1\\), \\(w_n = 1/2\\) and \\(w_i = 1/n\\) for the middle authors,
  divided by the sum of the weights: 0.476, 0.095, 0.095, 0.095 and
  0.238 for five authors. The published scores are undivided and sum to
  more than 1.

- `"fractional"`: \\(c_i = 1/n\\).

- `"full"`: \\(c_i = 1\\).

- `"harmonic_parabolic"`: weights highest for the first and last author,
  \$\$c_i = \frac{1 + \|n + 1 - 2i\|}{n^2/2 + n(1 - D)},\$\$ with \\(D =
  0\\) for even \\(n\\) and \\(D = 1/(2n)\\) for odd \\(n\\): 3/7, 1/7
  and 3/7 for three authors.

- `"first"`, `"last"`: \\(c_i = 1\\) for the first (last) author, 0 for
  the others.

- `"harmonic"`: \\(1/i\\), divided by the sum over the paper.

- `"position_weighted"`: the weights in `position_weights`, divided by
  the sum over the paper.

The credits of a paper sum to 1 under every method except `"full"`.
Credit is computed before `remove` excludes authors.

## Interpretation

First, middle and last positions refer to papers with at least two
authors; papers with one author are counted as `sole`. A lead author is
the first or sole author of at least one paper. Alphabetical bylines
receive no separate treatment.

In papers of chemical biology, harmonic parabolic counting agreed better
with statements of author contributions than arithmetic, fractional,
geometric and harmonic counting.

## Assumptions

- Positions are informative where authors are ordered by contribution.
  [`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
  estimates the prevalence of alphabetical order.

- Authors are identified by name, without regard to capitals and
  spacing. Homonyms count as one author and name variants as several;
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  unifies variants.

- Counts refer to the papers of the corpus.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors in the
  data; no `gender` column with `gender`; no author of the requested
  gender; no author left after `remove`.

- Message: number of names repeated on a paper, counted once; number of
  papers without authors.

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
