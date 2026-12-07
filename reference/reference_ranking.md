# Rank cited works, cited authors and cited sources

`reference_ranking()` ranks the works, authors or sources in the
reference lists of a corpus by number of citations, and gives the number
and percentage of citing papers. Rankings of cited works and journals
belong to citation analysis.

The numbers of citations of works and authors correspond to
[`bibliometrix::citations()`](https://rdrr.io/pkg/bibliometrix/man/citations.html).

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

  A bibliography, one row per paper, with the cited references in the
  column `references` or `CR`.

- field:

  Unit of the ranking:

  - `"article"` (default): cited works;

  - `"author"`: authors of the cited works;

  - `"source"`: journals and other sources of the cited works.

- n:

  Number of rows, the most cited first; a positive integer, or `Inf` or
  `"all"` for all rows. Default 20.

- authors:

  Counting of authors with `field = "author"`: `"all"` (default) authors
  of a cited work, or the `"first"` author. `"first"` is an error for
  other fields.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Works, authors or sources excluded from the ranking: a character
  vector, or a data frame or file with the values in the first column.
  Whole values are compared, without regard to capitals and spacing.
  Default `NULL`.

- cited:

  Cited references stored apart from the papers: a table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  created with `id` and matched to the column `id` of `data`, which then
  contains no references. The table excludes papers without a year and
  contains a work repeated in one paper once. Default `NULL`.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"bar"`.

## Value

A `scientometrics_result` with one table.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
citations as bars.

`get_results(x, "cited_references")`, one row per work, author or
source:

- `rank`: rank by `citations`;

- `reference`, `author` or `source`: the work in the most frequent
  spelling, the author, or the source;

- `first_author`, `year`, `doi`: for works, the first author,
  publication year and DOI, `NA` when unreadable;

- `citations`: number of appearances in the reference lists;

- `references`: for authors and sources, the number of distinct works;

- `papers`, `percent_papers`: number and percentage of citing papers.

## Counting

- `citations` is the number of appearances in the reference lists. A
  work listed twice in one paper counts twice.

- `papers` is the number of citing papers.

- `percent_papers` is `papers` as a percentage of the papers with at
  least one entry in the reference list.

- With `authors = "all"`, every author of a cited work receives a
  citation; with `authors = "first"`, only the first author. The two
  methods can rank authors differently. References of Web of Science
  name the first author only.

Rows are sorted by `citations`, `papers` and name. Ties in `citations`
share the lowest rank (1, 1, 3).

## Identification of works, authors and sources

- **Works**: references that differ only in capitals, spacing, or the
  typography of quotation marks and dashes are one work. Other variants
  are separate works;
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  unifies them. A reference that consists of an identifier (OpenAlex,
  Lens, Dimensions, PubMed) is identified by it.

- **Authors**: the names at the start of a reference, each a family name
  with initials, up to the title. `Smith A.B.`, `SMITH A. B.` and
  `Smith AB` are one author, `SMITH A B`. Authors with the same family
  name and initials are not distinguished.

- **Sources**: the text before the volume or pages (Scopus), after the
  year (older Scopus, Web of Science) or before the year (Vancouver).
  Names with equal letters and digits are one source, with `&` equal to
  `and` and without an initial `The`. A reference without volume and
  pages has a source only when another reference with a volume or pages
  has the same source.

Entries of the reference lists that identify no work, such as "(2017)",
are excluded, with a message. These are entries without letters, and
entries without a comma that are neither a dated free-text reference
(APA, Vancouver) nor an identifier.

## Assumptions

The fields are read from the text of the references, with errors for
unusual formats:

- With `sep = ";"`, fragments recognised as parts of one reference are
  joined. Two references can be joined in error when the first resembles
  an author (`Plan A.`), an incomplete title, or a Vancouver year
  followed by volume and pages. A title that contains ";" can be divided
  when the remainder is not recognised.

- Titles and sources that resemble names can be read as authors:
  `Smith J., Plan A., Journal B., 1, (2001)` has three authors.

- In a reference without a title, the last authors can be lost when the
  initials have no full stops: `Smith J, Lee K, 1, (2001)` has one
  author.

- Books and reports often have no readable source, and organisations no
  author. Messages report the number of these references.

## Conditions

- Error `scientometrics_bad_input`: invalid argument;
  `authors = "first"` with a field other than `"author"`; no column of
  references; no reference that identifies a work; no readable author or
  source; no row left after `remove`.

- Message: numbers of papers without references, of excluded entries,
  and of references without a readable author or source.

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
