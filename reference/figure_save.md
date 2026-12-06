# Write figures to files sized for a printed page

`figure_save()` writes the figure of one result of a describing verb, or
every figure of an
[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md),
to files sized for a printed page. It answers how to put the package's
figures into a manuscript or a book without resizing them by hand: the
width is given in millimetres, every piece of text has one size that
reads at that width, and no figure has a title, since the caption says
what it shows.

Each figure is the one
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws
([`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)),
with lines and points drawn at half their screen width and all text set
to `text_size` points. PDF and SVG are vector formats and stay sharp at
any size. PDF files are written with the system's device that can draw
letters outside Latin-1 (the Quartz device on macOS, Cairo elsewhere
when it is available).

## Usage

``` r
figure_save(
  x,
  path,
  type = NULL,
  measure = NULL,
  width = 160,
  height = NULL,
  format = c("pdf", "svg", "png", "tiff"),
  dpi = 600,
  text_size = 9,
  case = c("title", "asis")
)
```

## Arguments

- x:

  A `scientometrics_result`, the result of a describing verb, or a
  `scientometrics_analysis`, the result of
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md).

- path:

  For one result, the file to write; its extension gives the format
  (`.pdf`, `.svg`, `.png` or `.tiff`). For an analysis, the folder to
  write to, created if missing; each file is named by its number and its
  table, such as `05_frequencies_sources.pdf`.

- type, measure:

  The figure of one result, as in
  [`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md).
  Default `NULL`: the result's own figure. Not used for an analysis.

- width:

  Width of the figure in millimetres: one positive number. Default 160.

- height:

  Height in millimetres: one positive number. Default `NULL`: 0.62 of
  the width, or 0.95 of it for a figure of several panels.

- format:

  The format of an analysis's files: `"pdf"` (default), `"svg"` (needs
  svglite), `"png"` or `"tiff"`. Not used for one result, whose format
  comes from `path`.

- dpi:

  Resolution of `"png"` and `"tiff"`, in dots per inch: one positive
  number. Default 600.

- text_size:

  The size of every piece of text in the figure, in points: one positive
  number. Default 9.

- case:

  How names read in the figure, as in
  [`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md):
  `"title"` (default) or `"asis"`.

## Value

A data frame, one row per figure: `figure` (for one result, its kind,
such as `"top"`; for an analysis, the name of the table), `file` (the
path written, or `NA` when the table has no figure), `width_mm`,
`height_mm` and `note` (why a figure was not written, or `NA`). The
files are written as a side effect.

Raises `scientometrics_bad_input` when `x` is neither kind of result,
`path` is not one string or has another extension, `width`, `height`,
`dpi` or `text_size` is not one positive number, `type` or `measure` is
given for an analysis, the folder cannot be created, one result cannot
be drawn, or `"svg"` is asked for without the svglite package. For an
analysis, a table that cannot be drawn is not an error: its row has a
`note`.

## See also

[`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
for every figure of a corpus,
[`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
for the figures on screen,
[`result_format()`](https://pak.dynasite.org/scientometrics/reference/result_format.md)
for the tables.

## Examples

``` r
papers <- data.frame(
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
  PY = c(2020, 2020, 2021, 2022)
)
top <- source_descriptives(papers)
figure_save(top, tempfile(fileext = ".pdf"))
#>    figure
#> 1 entries
#>                                                                                 file
#> 1 /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpMONs3A/file106544461091a.pdf
#>   width_mm height_mm note
#> 1      160      99.2 <NA>
rising <- source_trends(papers, n = 2)
figure_save(rising, tempfile(fileext = ".pdf"), type = "highlight", measure = "papers")
#>   figure
#> 1  trend
#>                                                                                 file
#> 1 /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpMONs3A/file106543e9cad08.pdf
#>   width_mm height_mm note
#> 1      160       152 <NA>
figure_save(top, tempfile(fileext = ".png"), width = 80, dpi = 300)
#>    figure
#> 1 entries
#>                                                                                 file
#> 1 /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//RtmpMONs3A/file1065420240855.png
#>   width_mm height_mm note
#> 1       80      49.6 <NA>
```
