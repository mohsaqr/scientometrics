# Draw entries over time as bands of marks, one mark per paper

`plot_bands()` draws the entries followed by
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
(keywords, sources, authors and the like) as horizontal bands on one
time axis. In a band, each tick or dot is one paper that names the
entry, placed at random within its year, so a dense stretch is a time of
much use. It answers "when was each topic written about, and how much?".

A diamond marks the mean year of the marks of the band, and the bands
are ordered by it, the earliest at the top. The colour of a band is the
verdict of the trend test of
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
on the share of the entry (`"rising"`, `"falling"` or `"no trend"`).
With `labels = TRUE` the verdict is written at the right of the band,
after the highest share of a year's papers the entry reached and the
year it reached it.

With `unit = "papers"` a mark is one paper, and the number of marks in a
band is the number written after the name. A field that grows then fills
every band towards the right. With `unit = "rate"` a mark is one paper
in every 1,000 papers of the year, which takes the growth of the field
out: a band then thins where the share of the entry falls.

The entries drawn are the `n` with the highest mean share in the first,
the middle or the last third of the years, so that an entry that led
early and then faded is kept beside those that lead now.

## Usage

``` r
plot_bands(
  x,
  marks = c("ticks", "dots", "points", "lines"),
  unit = c("papers", "rate"),
  colour = c("trend", "year", "none"),
  background = c("light", "dark"),
  n = NULL,
  thickness = NULL,
  size = NULL,
  jitter = 1,
  height = 0.72,
  diamond = TRUE,
  labels = FALSE,
  counts = TRUE,
  colours = NULL,
  case = c("title", "asis"),
  seed = NULL
)
```

## Arguments

- x:

  The result of
  [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  for entries by year, such as `keyword_trends(data)`.

- marks:

  What a paper is drawn as: `"ticks"` (a vertical line across the band),
  `"dots"` (a small dot at a random height in the band) or `"points"`
  (no single papers: one point per year, its area the share of the
  year's papers) or `"lines"` (no single papers: one solid line per
  entry, darker where its share of the year's papers is higher, with a
  ring at the year of its highest share in place of the diamond).

- unit:

  What one mark stands for: `"papers"` (one paper) or `"rate"` (one
  paper in every 1,000 of the year). Not used by `"points"` or
  `"lines"`, which show the share.

- colour:

  What the colour of a mark shows (lines are always coloured by the
  share, and `background` is not used by them): `"trend"` (the verdict
  of the trend test, also written at the right), `"year"` (the year,
  from the first to the last) or `"none"` (one colour).

- background:

  The band behind the marks: `"light"` or `"dark"`.

- n:

  How many entries to draw: a whole number of 1 or more. Default `NULL`:
  every entry the result holds. With a number, the entries drawn are
  those with the highest mean share of the papers in the first, the
  middle or the last third of the years.

- thickness:

  The width of a tick or of a line, in the line widths of ggplot2: a
  number from 0.05 to 10. Default: 0.3 for ticks, 4.2 for lines.

- size:

  The size of a dot, or of the largest point: a number from 0.05 to 30.
  Default: 0.7 for dots, 9 for points.

- jitter:

  How far the marks of a year spread over it: a number from 0 (all on
  the year) to 1 (over the whole year, the default).

- height:

  The height of a band, as a share of the room of a row: a number from
  0.1 to 1. Default 0.72.

- diamond:

  Whether to mark the mean year of each band: `TRUE` or `FALSE`.

- labels:

  Whether to write the peak share and the trend at the right of each
  band: `TRUE` or `FALSE` (the default).

- counts:

  Whether to write the number of papers after the name of each entry:
  `TRUE` or `FALSE`.

- colours:

  Colours in place of those of the package: three for `colour = "trend"`
  (rising, no trend, falling), two or more for `"year"` (first year to
  last), one for `"none"`; for `marks = "lines"`, two or more, from the
  lowest share to the highest.

- case:

  `"title"` writes the names in title case; `"asis"` leaves them as they
  are in the data.

- seed:

  The seed of the random places of the marks: one whole number, or
  `NULL` for a seed drawn from the random state of the session
  (reproduced by [`set.seed()`](https://rdrr.io/r/base/Random.html)
  before the call). Default `NULL`. The same seed gives the same figure;
  with a seed, the random numbers of the session are left untouched.

## Value

A `ggplot`: a layer of bands, a layer of marks, a layer of diamonds
unless `diamond = FALSE` and, with `labels = TRUE`, two of text.

Raises `scientometrics_bad_input` when `x` is not a
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
result of entries by year, when an argument is not one of its values, or
when no entry has a paper. A result without trend tests (fewer than four
years) is drawn in one colour, with no verdict.

## See also

[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
for the counts and the tests drawn;
[`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
for its other figures.

## Examples

``` r
papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
         "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
         "AI", "AI", "AI", "AI; LMS")
)
topics <- keyword_trends(papers, n = 3)
plot_bands(topics)

plot_bands(topics, marks = "dots", colour = "year", size = 2)

plot_bands(topics, background = "dark", thickness = 1, jitter = 0.5)

plot_bands(topics, marks = "points")
```
