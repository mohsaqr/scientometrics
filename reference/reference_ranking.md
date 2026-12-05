# Count the most cited works, cited authors or cited sources in the reference lists

`reference_ranking()` reads the reference lists of the papers and counts
which works are cited most (`field = "article"`), which authors of cited
works (`field = "author"`) or which sources, journals mostly
(`field = "source"`). Beside each count it gives the number of citing
papers and their share. It answers which works, people and journals the
field builds on, the starting point of co-citation analysis (Garfield,
1955, 1972).

The counts of works and of authors are those of
[`bibliometrix::citations()`](https://rdrr.io/pkg/bibliometrix/man/citations.html)
(appearances in the reference lists; Aria & Cuccurullo, 2017); the count
of sources is this package's own (bibliometrix gives a source only
beside a cited work).

## Usage

``` r
reference_ranking(
  data,
  field = c("article", "author", "source"),
  n = 20,
  authors = c("all", "first"),
  sep = ";",
  span = NULL,
  remove = NULL,
  cited = NULL,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A data frame of papers, one row per paper, with the cited references
  in a column `references` (tidy data) or `CR` (a bibliometrix data
  frame).

- field:

  What is counted. `"article"` (default): the cited works. `"author"`:
  the authors of the cited works. `"source"`: the sources the cited
  works appeared in (journals, mostly).

- n:

  How many rows to return, most cited first: a whole number of 1 or
  more, or `Inf` or `"all"` for every one. Default 20.

- authors:

  With `field = "author"` only: `"all"` (default) counts every author of
  a reference, `"first"` its first author alone. Any other field with
  `"first"` is refused.

- sep:

  The separator between the values of one cell. Default `";"`.

- span:

  The years to describe: the first and the last, such as
  `c(1980, 2025)`, both included; `NA` leaves an end open, as in
  `c(2000, NA)`. Papers outside it, and papers without a year, are left
  out before anything is counted, so the result is that of the same call
  on those papers alone. Default `NULL`: every paper.

- remove:

  Values left out of the count: works, names of authors or sources, by
  `field`. A character vector, or a data frame or file whose first
  column holds them. Only a whole value is left out; capitals and
  spacing are overlooked, and a name of an author is read as the names
  in the table are written (`"Smith J."` is `SMITH J`). A message counts
  what was left out. Default `NULL`: nothing.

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

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` with one table,
`get_results(x, "cited_references")` (also `as.data.frame(x)`): the
first `n` rows, most cited first.

For `field = "article"`, one row per cited work:

- `rank`:

  Competition rank of `citations` (integer).

- `reference`:

  The work, as it is written most often.

- `first_author`:

  Its first author, in capitals; `NA` when it names none.

- `year`:

  Its year, read from the text; `NA` when none is found.

- `doi`:

  Its DOI in capitals, when the text holds one; else `NA`.

- `citations`:

  Appearances in the reference lists.

- `papers`:

  Papers that cite it.

- `percent_papers`:

  `papers` as a percentage of the papers with references.

For `field = "author"`, one row per cited author: `rank`, `author`
(family name and initials, in capitals), `citations` (appearances of
works naming the author, once per naming), `references` (distinct works
naming the author), `papers` (papers citing a work of the author) and
`percent_papers`.

For `field = "source"`, one row per source: `rank`, `source` (in
capitals), `citations` (appearances of its works), `references`
(distinct works of the source), `papers` and `percent_papers`.

`print(x)` shows the table, `plot(x)` draws its rows as bars.

Raises `scientometrics_bad_input` for a bad `data`, `field`, `authors`,
`n`, `sep`, `span` or `remove`; for `authors = "first"` with a field
other than `"author"`; when `data` has no column `references` (`CR`), or
it holds no reference or no piece that names a work; when no reference
names an author (`field = "author"`) or a source that can be read
(`field = "source"`); and when `remove` leaves nothing.

## Details

**What one reference is.** A reference is one piece of the column
`references` (`CR` in a bibliometrix data frame) split on `sep`, both
ends trimmed. A format is repaired where it is known: the readers of
this package
([`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
write a `;` inside a reference as `,` and repair Scopus's newer form,
which writes `;` between the authors of a reference. For lists made
elsewhere, and with `sep = ";"` only, three pieces that cannot be
references of their own are joined to a neighbour, each on evidence in
the two pieces alone (a cell is never rewritten as a whole): an author
alone (`Kim J.`, `van der Berg A.`) to the reference after it when that
one ends as Scopus ends (`, (2001)`); the volume and pages of a
Vancouver reference cut at its `;`
(`Lee A. Title. J. 2001 Jan;1(2):1-9.`, a colon and a page needed:
`1984.` is not); and the rest of a title holding `;`
(`Smith J., Research; a history, J X, 1, (2020)`), when it ends as
Scopus ends, opens with no author, and the piece before opens with
authors with stops and does not end with its year (a piece before that
holds a year in brackets takes only a rest in lower case). Every other
piece is a reference; a list joined with another `sep` is cut as
written.

Two pieces are one work when they differ only in capitals, spacing, the
typographic forms of quotes and apostrophes (curly or straight) or of
dashes (en, em or hyphen); a piece that is a work identifier alone is
known by the identifier (`https://openalex.org/W123` and `W123` are one
work, `PMID: 12` and `pmid 12` too). The table shows the spelling
written most often. Any other difference makes two works:
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
comes first when that matters.

A piece names no work, and is left out of every count with a message,
when it has no letter, or no comma unless it is a free-text reference
(APA or Vancouver: a year the reference parser reads and a word of three
letters) or a work identifier (OpenAlex, Lens, Dimensions, a PubMed ID
with its `PMID`): a year alone (`(2017)`, which Scopus writes for a
reference it could not read), the end of a DOI cut at its `;` (`2-Q`),
`NO TITLE CAPTURED`, a bare number. bibliometrix keeps only the pieces
with a comma (and of some length); the counts of the pieces both keep
are the same.

**What is counted.** `citations` counts appearances, as bibliometrix
does: a paper that lists one work twice counts twice. `papers` counts
the citing papers, each once. `percent_papers` is their share of the
papers with at least one reference piece (in `span`): a paper whose only
pieces name no work (`(2017)`) has references and counts in the
denominator, as it counts in the message about papers without
references. So `citations >= papers` and `percent_papers <= 100` on
every row.

**Authors.** The authors of a reference are the names at its start, each
between commas: a family name, then initials with or without stops
(`HODGES C.`, `DE MIRANDA D.M.`, `MCLEOD P`, `TIJSSEN RJW`), or the
older Scopus form `ABBASI, A.`; in a Vancouver reference, the names
before the first stop (`Ajzen I, Fishbein M. Title.`). The first piece
that is not such a name ends them; `ET AL.` is not a name. A family part
longer than four words, or one with a word in lower case that is not a
particle (`de`, `van`, `von`, ...) in a reference written in both cases,
is a title, not a name. The authors also end where the title begins.
When the names run up to the first number of a reference, its title and
source were read as names: a reference with a volume, an issue or pages
has a title and a source before them, so its authors are then the pieces
at least three before the first number (two before a year in brackets,
one before a bare Web of Science year), and one at least.
`Smith AB, Health Education UK, Journal A, 1, (2001)` names one author.
A piece past that point whose initials have stops is still an author
(`Dawson S., Siemens G., (2019)` names two), and names that end before a
piece that is no name (the title) are all kept
(`Smith A.B., Lee C, A study, Journal A, 1, (2001)` names two). A
dotless name with no title or source after it
(`Smith J, Lee K, 1, (2001)`) loses its last authors this way. A
reference without authors (an organisation, a manual) names none and a
message counts them.

A name is counted in capitals: the family name with its signs as spaces,
then each initial a letter of its own (`LOPEZ PERNAS S`, `SMITH A B`),
so `Smith A.B.`, `SMITH A. B.` and `Smith AB` are one name. Two authors
with the same family name and initials are one name, and a name written
twice in one reference counts twice, as in bibliometrix (which writes
`SMITH A B` for `SMITH A.B.` but keeps `SMITH AB` as written, a second
name).

`authors = "all"` (default) counts every author of a reference
(all-author counting); `"first"` counts the first author alone
(first-author counting), which is all a Web of Science reference names.
The two can rank authors differently (Persson, 2001; Zhao, 2006).

**Sources.** The source of a reference is read from its text: in the
current Scopus form the part before the volume or the pages (`pp.` in
any case), in the older Scopus and the Web of Science forms the part
after the year, in the Vancouver form the part before the year. A
current Scopus reference with no volume and no pages
(`Smith J., A title, Journal of Learning Analytics, (2025)`) names its
source in the part before its year when it is written as title, source
and year after its authors, and that part is a source another reference
names with its numbers; otherwise the part may be the end of a title or
a publisher (`Jones A., Handbook, lessons from, Journal X, (2001)`), and
the reference names no source. An online-first article alone in the
data, or whose title holds a comma, is read without its source. A source
read with no letter (`123`) is no source. Sources are one when their
letters and digits agree, `&` read as `and`, a leading `The` left out. A
reference that names no source that can be read (a book, a report) is
left out and counted in a message. `references` counts the distinct
works of a source.

**Order and rank.** Rows are sorted by `citations`, then `papers`, then
by name, so the order does not depend on the order of the papers. `rank`
is the competition rank of `citations`: tied rows share the best rank
and the next rank skips (1, 1, 3).

The year and the DOI of a work (`field = "article"`) are read from its
text by the package's reference parser: the year is the last year in
brackets for Scopus, the second piece for Web of Science, the year in
brackets for APA and the year before the volume for Vancouver; a DOI
ends before the signs that follow it and before a `)` it did not open.

## Known limits

The reading of a reference list rests on its text; on unusual inputs:

- An author-shaped title alone before a reference that ends with its
  year is read as Scopus's newer author list and joined to it:
  `Plan A.; Lee A., Work, J, 1, (2001)` is one reference.

- A Vancouver year followed by a number, a colon and a page in an
  unrelated entry is read as its volume and pages:
  `Committee. Guidance. 2001;2003:12 World health report (2003)` is one
  reference.

- The rest of a title holding `;` is recognised by its end (`, (2020)`)
  and its first letter:
  `Smith J., Undated report; World Health Organization, Global guidance, (2020)`
  is joined into one reference;
  `Smith J., Research (2018); A History, J X, 1, (2020)` stays two; a
  title holding two `;`
  (`Smith J., Research; Phase I; a history, J X, 1, (2020)`) is three
  pieces.

- Name-shaped titles and sources with stops can be read as authors, and
  a dotless second author with nothing after it can be lost:
  `Smith J., Plan A., Journal B., 1, (2001)` names SMITH J, PLAN A and
  JOURNAL B; `Smith J., Lee C, (2001)` names SMITH J alone; in
  `Smith AB, Health Education UK, a comparative report, Journal A, 1, (2001)`
  HEALTH EDUCATION U K is read as an author.

- A journal article written without volume or pages is given its journal
  only when another reference of the data names that journal with its
  numbers: `Smith J., A title, Journal of Learning Analytics, (2025)`
  alone names no source.

## Status

**Experimental.** Under review: its arguments, columns and results may
change without notice. Do not rely on it in published work yet.

## References

Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
comprehensive science mapping analysis. *Journal of Informetrics*,
11(4), 959-975.
[doi:10.1016/j.joi.2017.08.007](https://doi.org/10.1016/j.joi.2017.08.007)

Garfield, E. (1955). Citation indexes for science: A new dimension in
documentation through association of ideas. *Science*, 122(3159),
108-111.
[doi:10.1126/science.122.3159.108](https://doi.org/10.1126/science.122.3159.108)

Garfield, E. (1972). Citation analysis as a tool in journal evaluation.
*Science*, 178(4060), 471-479.
[doi:10.1126/science.178.4060.471](https://doi.org/10.1126/science.178.4060.471)

Persson, O. (2001). All author citations versus first author citations.
*Scientometrics*, 50(2), 339-344.
[doi:10.1023/A:1010534009428](https://doi.org/10.1023/A%3A1010534009428)

Zhao, D. (2006). Towards all-author co-citation analysis. *Information
Processing & Management*, 42(6), 1578-1591.
[doi:10.1016/j.ipm.2006.03.022](https://doi.org/10.1016/j.ipm.2006.03.022)

## See also

[`reference_list()`](https://pak.dynasite.org/scientometrics/reference/reference_list.md)
for every reference as written,
[`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
to make the spellings of a work one,
[`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md)
for the cited works by year,
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
for the references that cite a paper of the data.

## Examples

``` r
# The second paper writes the first work in capitals: it is still one work.
papers <- data.frame(
  year = c(2022, 2023, 2024),
  references = c(
    "Tedre M., Saqr M., Computing education, Computers & Education, 12, pp. 1-9, (2020)",
    paste("TEDRE M., SAQR M., COMPUTING EDUCATION, COMPUTERS & EDUCATION, 12, PP. 1-9, (2020)",
          "Saqr M., Networks, PLOS ONE, 5, (2019)", sep = "; "),
    paste("Tedre M., Saqr M., Computing education, Computers & Education, 12, pp. 1-9, (2020)",
          "Saqr M., Networks, PLOS ONE, 5, (2019)", sep = "; ")
  )
)
reference_ranking(papers)
#> Most cited references: 2 of 2, in the references of 3 papers
#>  rank                                                    reference first_author
#>     1 Tedre M., Saqr M., Computing education, Computers & Educa...      TEDRE M
#>     2                       Saqr M., Networks, PLOS ONE, 5, (2019)       SAQR M
#>  year doi citations papers percent_papers
#>  2020  NA         3      3         100.00
#>  2019  NA         2      2          66.67
reference_ranking(papers, field = "author")
#> Most cited authors of references: 2 of 2, in the references of 3 papers
#>  rank  author citations references papers percent_papers
#>     1  SAQR M         5          2      3            100
#>     2 TEDRE M         3          1      3            100
reference_ranking(papers, field = "author", authors = "first")
#> Most cited first authors of references: 2 of 2, in the references of 3 papers
#>  rank  author citations references papers percent_papers
#>     1 TEDRE M         3          1      3         100.00
#>     2  SAQR M         2          1      2          66.67
reference_ranking(papers, field = "source")
#> Most cited sources of references: 2 of 2, in the references of 3 papers
#>  rank                source citations references papers percent_papers
#>     1 COMPUTERS & EDUCATION         3          1      3         100.00
#>     2              PLOS ONE         2          1      2          66.67
```
