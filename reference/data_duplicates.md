# List the records that may be one paper twice

`data_duplicates()` lists the pairs of records that share a DOI, or a
title and a year, with what they agree and differ on, so that a person
can decide. Nothing is removed or marked in the data. A shared DOI is
not proof: the chapters of a book can carry the book's DOI, which is why
the pages are shown.

## Usage

``` r
data_duplicates(data, progress = NULL, span = NULL, drop = NULL)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, with `doi`, `title` or both.

- progress:

  Say each step as it starts, with the seconds so far? Default `NULL`:
  for 50,000 records or more, where the steps take time. `TRUE` or
  `FALSE` to say them always or never.

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

A base `data.frame`, one row per pair: `id` (the first record) and
`other_id` (the later one), `by` (`"doi"` or `"title and year"`),
`title` and `other_title`, `same_title`, `same_pages` and `same_journal`
(each `TRUE`, `FALSE`, or `NA` when a side has no value; titles and
journals compared on their letters and digits, pages as written), and
`cited_by_count` and `other_cited_by_count` when the data has them. No
rows when no record repeats. Raises `scientometrics_bad_input` for a bad
`data`, or when it has neither `doi` nor `title`.

## Details

Two DOIs are the same when they are equal after white space is trimmed
and the letters are put in capitals. Two titles are the same when their
letters and digits are, in capitals, with every other sign and space
left out; a title counts only with a year. A title without a letter or a
digit (`"!!!"`) is no title: it is not the same as another, and a
comparison with it is `NA`.

The records that share a title and a year are first put together by
their journal: those of one journal are each paired with the first of
them, and the first record of each journal, like each record without a
journal, with the first of all. The records that share a DOI are first
put together by their title. Those with one title are each paired with
the first of them; the first records of the different titles are each
paired with the first of those (`same_title` is `FALSE`: the chapters of
a book). A record without a title is paired with the one title of its
DOI when there is one, and with every different title when there are
several, since it can be any of them (`same_title` is `NA`). So the
pairs of a DOI do not depend on which of its records comes first. A pair
found both by DOI and by title and year is listed once, under `"doi"`.

## See also

[`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md);
[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
and
[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md),
which remove repeated records.

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("A study", "A study", "Another"), year = c(2020, 2020, 2021),
  doi = c("10.1/a", "10.1/A", NA), pages = c("1-9", "1-9", "3-5")
))
data_duplicates(papers)
#>       id other_id  by   title other_title same_title same_pages same_journal
#> 1 P00001   P00002 doi A study     A study       TRUE       TRUE           NA
```
