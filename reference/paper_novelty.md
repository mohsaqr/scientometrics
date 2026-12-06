# Measure how unusual the combinations of sources a paper cites are

`paper_novelty()` scores each paper of a corpus by how unusual the
combinations of sources (journals, mostly) in its reference list are,
against all the combinations made by the papers of the same year. A high
novelty means the paper combines sources that the year's papers rarely
combine; a low (or negative) one that it combines sources that are
combined often. A table by year gives the mean and median novelty of
each year.

## Usage

``` r
paper_novelty(
  data,
  method = c("commonness"),
  percentile = 0.1,
  id = NULL,
  sep = ";",
  span = NULL,
  pairs = c("sources", "references"),
  cited = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A data frame of papers, one row per paper: the cited references
  (`references` or `CR`), and for the rules the first authors (`AU`),
  years (`PY`), titles (`TI`) and DOIs (`DI`) of the papers. A rule
  whose columns are missing matches nothing.

- method:

  The novelty measure: `"commonness"` (Lee, Walsh & Wang, 2015), the one
  method so far and the default.

- percentile:

  Which percentile of a paper's commonness values is its score: one
  number from 0 to 1. Default 0.1 (Lee et al.); 0 is the rarest pair,
  0.5 the median pair.

- id:

  The column that identifies the papers in the result. Default `NULL`:
  the column `id` when the data has one, else `SR` (a bibliometrix data
  frame), else the row number. Its values must be present and distinct.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- pairs:

  What a pair is: `"sources"` (default), each pair of distinct sources
  of a paper once, or `"references"`, each pair of references, as Lee et
  al. (2015). See Details.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id` (see
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)).
  The references of a paper without a year are not in the table. Default
  `NULL`: the references are in `data`.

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

A `scientometrics_result` with two tables, each read with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `get_results(x, "novelty")` (the main table): one row per paper with a
  year, in the order of the data. `paper` (its identifier, see `id`),
  `year`, `sources` (distinct sources its references name that can be
  read), `pairs` (the pairs its percentile is taken over, pairs of
  sources or of references; 0 when it has none), `commonness` (the
  `percentile` of the commonness of its pairs; `NA` without pairs) and
  `novelty` (`-log(commonness)`; `NA` without pairs).

- `get_results(x, "years")`: one row per year with papers. `year`,
  `papers` (papers of that year in the data), `scored` (of these, papers
  with a novelty), `mean_novelty` and `median_novelty` (over the scored
  papers; `NA` when none is scored).

`plot(x)` draws the mean and the median novelty by year.

Raises `scientometrics_too_large` (also a `scientometrics_bad_input`)
when the pairs of sources of one year would not fit the free memory.
Raises `scientometrics_bad_input` for a bad argument (`method`, `pairs`,
`percentile`, `id`, `sep`, `span`); when the data has no `references` or
no `year` column; when a year is not a whole number (infinite or
fractional); when no paper has a reference; when no reference names a
source that can be read; or when no paper with a year has one.

## Details

The measure is commonness novelty (Lee, Walsh & Wang, 2015). For the
papers of year \\(t\\) (the year is the universe: pairs of other years
do not count), let \\(N\_{ij}\\) be the number of pairs of sources
\\(i\\) and \\(j\\), \\(N_i\\) the number of pairs that hold source
\\(i\\) and \\(N\\) the number of all pairs. The commonness of a pair is
\$\$C\_{ij} = \frac{N\_{ij} N}{N_i N_j},\$\$ observed over the number
Lee et al. call expected, \\((N_i / N)(N_j / N) N\\). A paper's
`commonness` is the `percentile` (default the 10th, as Lee et al.) of
the commonness of its pairs
([`stats::quantile()`](https://rdrr.io/r/stats/quantile.html) type 7,
which interpolates between two pairs: the value need not be that of any
pair), and its `novelty` is \\(-\ln\\) of it (natural log, sign changed:
higher is more novel).

What a pair is depends on `pairs`:

- `"sources"` (default): each pair of distinct sources a paper cites,
  once, however many of its references cite the two sources. A pair of a
  source with itself does not count, so a paper citing fewer than two
  sources has no novelty.

- `"references"`: each pair of the paper's references, as Lee et
  al. (2015) do: two sources cited by \\(r_i\\) and \\(r_j\\) references
  make \\(r_i r_j\\) pairs, and a source cited by \\(r_i \ge 2\\)
  references makes \\(r_i (r_i - 1) / 2\\) pairs with itself (which
  count once in \\(N_i\\)). A paper's percentile is taken over all its
  reference pairs.

The source of each reference is read from its text and known by its key,
exactly as
[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
with `field = "source"` reads and joins sources: letters and digits in
capitals, `&` read as `and`, a leading `The` left out (`The Journal A`
and `Journal A.` are one source), a source read with no letter (`123`)
no source, and a reference with no volume and no pages given the source
before its year only when another reference names that source with its
numbers. A reference whose source cannot be read (most books, reports)
is left out, and the count is given in a message. A reference repeated
in one paper counts once, however its capitals, spaces and typographic
quotes and dashes are written (the work key of
[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md));
two spellings that differ otherwise are two references.

A commonness of 1 is a pair seen as often as the product of its
marginals says, the published formula; it is not the expectation of a
random pairing. Pairing the \\(2N\\) ends of the year's pairs at random,
two distinct sources with \\(d_i\\) and \\(d_j\\) ends meet \\(d_i d_j /
(2N - 1)\\) times. With `pairs = "sources"` (no pair of a source with
itself, so \\(d_i = N_i\\)) a random pairing gives commonness \\(N /
(2N - 1)\\), near 1/2, and novelty near \\(\ln 2\\), an offset that
depends on \\(N\\) only. With `pairs = "references"` a pair of a source
with itself counts once in \\(N_i\\) but holds two ends, so the
random-pairing value is \\(N/(2N - 1) \cdot (d_i / N_i)(d_j / N_j)\\),
which differs from pair to pair and can exceed 1: neither the half nor a
common offset holds there. Compare values within a year, and across
years with that in mind.

Two departures from Lee et al. hold for both: the pairs are those of the
corpus, not of a whole database (a field export sees the combinations
its own papers make, and a combination common elsewhere can look rare
inside it; Bradley et al., 2020, show how much the background changes
such measures), and every source counts (Lee et al. checked their
results without the 25% least cited journals).

A pair of two sources that occur only in that one pair in the whole year
(\\(N\_{ij} = N_i = N_j = 1\\), with `pairs = "sources"`) has commonness
\\(N\\), so a paper made of such pairs gets a novelty near \\(-\ln N\\)
(about -10 for 20,000 pairs). A source cited by one paper only is not
enough: a paper citing three sources no other paper cites makes three
pairs, each source in two of them (\\(N_i = 2\\)), and their commonness
is \\(N / 4\\). Sources read badly from reference texts (book titles,
variant spellings) make such pairs. The median of a year
(`median_novelty`) is the safer summary.

Uzzi et al. (2013) score the same pairs against a randomised citation
network (a z-score per pair), and Wang, Veugelers and Stephan (2017)
score the first combinations of journals; `method` is the place for such
measures, none built yet. Bornmann et al. (2019) compare these
indicators with peer assessments.

## Known limits

A journal article written without volume or pages is given its source
only when another reference of the data names that source with its
numbers, and only when written as title, source and year:
`Smith J., A title, Journal of Learning Analytics, (2025)` alone, or
with a comma in its title, makes no pair. The splitting of reference
lists has the limits listed in
[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
("Known limits"):
`Committee. Guidance. 2001;2003:12 World health report (2003)` is read
as one reference, with one source.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Bornmann, L., Tekles, A., Zhang, H. H., & Ye, F. Y. (2019). Do we
measure novelty when we analyze unusual combinations of cited
references? A validation study of bibliometric novelty indicators based
on F1000Prime data. *Journal of Informetrics*, 13(4), 100979.
[doi:10.1016/j.joi.2019.100979](https://doi.org/10.1016/j.joi.2019.100979)

Bradley, J. R., Devarakonda, S., Davey, A., Korobskiy, D., Liu, S.,
Lakhdar-Hamina, D., Warnow, T., & Chacko, G. (2020). Co-citations in
context: Disciplinary heterogeneity is relevant. *Quantitative Science
Studies*, 1(1), 264-276.
[doi:10.1162/qss_a_00007](https://doi.org/10.1162/qss_a_00007)

Lee, Y.-N., Walsh, J. P., & Wang, J. (2015). Creativity in scientific
teams: Unpacking novelty and impact. *Research Policy*, 44(3), 684-697.
[doi:10.1016/j.respol.2014.10.007](https://doi.org/10.1016/j.respol.2014.10.007)

Uzzi, B., Mukherjee, S., Stringer, M., & Jones, B. (2013). Atypical
combinations and scientific impact. *Science*, 342(6157), 468-472.
[doi:10.1126/science.1240474](https://doi.org/10.1126/science.1240474)

Wang, J., Veugelers, R., & Stephan, P. (2017). Bias against novelty in
science: A cautionary tale for users of bibliometric indicators.
*Research Policy*, 46(8), 1416-1436.
[doi:10.1016/j.respol.2017.06.006](https://doi.org/10.1016/j.respol.2017.06.006)

## See also

[`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md)
for whether later papers cite a paper in place of its references;
[`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
for the sources cited.

## Examples

``` r
# P1 cites journals A, B and C; P2 cites A and B; P3 cites A and D.
# The year makes N = 5 pairs; A is in 4 of them, B in 3, C in 2, D in 1.
papers <- data.frame(
  id = c("P1", "P2", "P3"),
  year = 2020,
  references = c(
    paste("Lee A., T1, J A, 1, pp. 1-9, (2001)", "Kim J., T2, J B, 2, pp. 3-4, (2005)",
          "Park S., T3, J C, 3, pp. 5-6, (2008)", sep = "; "),
    "Lee A., T1, J A, 1, pp. 1-9, (2001); Kim J., T2, J B, 2, pp. 3-4, (2005)",
    "Lee A., T1, J A, 1, pp. 1-9, (2001); Cho M., T4, J D, 4, pp. 7-8, (2010)"
  )
)
x <- paper_novelty(papers)
#> novelty_index: 7 of 7 references name a source that can be read; the others are left out
#> novelty_index: 3 of 3 papers with a year have pairs and a novelty
# P3's one pair, A and D: commonness 1 x 5 / (4 x 1) = 1.25.
get_results(x, "novelty")
#>  paper year sources pairs commonness    novelty
#>     P1 2020       3     3  0.6666667  0.4054651
#>     P2 2020       2     1  0.8333333  0.1823216
#>     P3 2020       2     1  1.2500000 -0.2231436
get_results(x, "years")
#>  year papers scored mean_novelty median_novelty
#>  2020      3      3    0.1215477      0.1823216
median_pair <- paper_novelty(papers, percentile = 0.5)
#> novelty_index: 7 of 7 references name a source that can be read; the others are left out
#> novelty_index: 3 of 3 papers with a year have pairs and a novelty
get_results(median_pair, "novelty")
#>  paper year sources pairs commonness    novelty
#>     P1 2020       3     3  0.8333333  0.1823216
#>     P2 2020       2     1  0.8333333  0.1823216
#>     P3 2020       2     1  1.2500000 -0.2231436
```
