# Read bibliographic exports into one tidy bibliography

`data_read()` reads a file, several files or a folder of exports of
Scopus, Web of Science, Dimensions, Lens, OpenAlex, PubMed, ERIC, the
Cochrane Library or Crossref, and returns them as one bibliography in
the shape of
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md):
one row per record, plain columns, an `id` for every record. An export
that is a table or a list of tags is kept whole; of a JSON or XML export
the fields named below are kept (see "What is kept of each format").
[`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)
lists every format read.

## Usage

``` r
data_read(
  path,
  format = "auto",
  cores = 1,
  drop = NULL,
  keep = NULL,
  drop_empty = NULL,
  cache = NULL,
  check_memory = TRUE,
  verbose = FALSE,
  ...
)
```

## Arguments

- path:

  A character vector: a file, several files, or a folder.

- format:

  The format, one string. `"auto"` (default) detects it for each file.
  Otherwise a value of the `format` column of
  [`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md),
  such as `"wos_plaintext"`, `"scopus_csv"` or `"pubmed_medline"`, read
  for every file. The names bibnets uses (`"scopus"`, `"wos"`,
  `"dimensions"`, `"lens"`, `"openalex"`, `"pubmed"`, `"crossref"`, ...)
  are read as the formats of those names; `"generic"` reads a table of
  named columns through
  [`bibnets::read_biblio()`](https://rdrr.io/pkg/bibnets/man/read_biblio.html).

- cores:

  How many files are read at the same time, a whole number of 1 or more.
  Default 1. The result is the same whatever the number; on Windows it
  is always 1, with a warning of class `scientometrics_serial`.

- drop:

  A character vector of columns left out, by their names in the result,
  such as `"references"`: the references are the largest part of a
  Scopus export, and a corpus that does not fit in memory with them may
  fit without (see "Memory"). A name the data does not have is passed
  over. Default `NULL`: every column is kept.

- keep:

  A character vector of the columns kept, by their names in the result,
  such as `c("title", "year", "authors", "keywords")`, in place of
  `drop`: every other column is left out. `id` is always there. A name
  the data does not have is passed over. Default `NULL`.

- drop_empty:

  The share of empty cells (`NA` or blank) from which a column is left
  out: one number above 0 and at most 1, such as `0.9` for the columns
  90% empty or more, or `1` for the wholly empty ones only. It is
  measured on all the files together, after `drop` or `keep`. `id`,
  `title`, `authors`, `abstract`, `year` and `doi` are always kept. The
  columns left out are named in a message. Default `NULL`: no column is
  left out for being empty.

- cache:

  A folder, one string, in which each file is kept once it is read and
  from which it is taken at the next call (see "A corpus of many
  gigabytes"); it is made when it is not there. Default `NULL`: nothing
  is written.

- check_memory:

  Whether the reading is refused when the files would not fit in the
  free memory (see "Memory"). Default `TRUE`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the work, at most once a
  tenth, with the time left. Default `FALSE`.

- ...:

  Further arguments of
  [`bibnets::read_biblio()`](https://rdrr.io/pkg/bibnets/man/read_biblio.html),
  for `format = "generic"`.

## Value

A base `data.frame`, one row per record, as
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
returns it: `id` first, then `title`, `year`, `journal`, `type`,
`authors` and the other fields the exports hold; a field one file lacks
is `NA` for its records. A message for each file counts its records, the
years they span, its fields and how many records hold references. Raises
`scientometrics_bad_input` for a `path` that holds no file, a file whose
format cannot be told, a `format` not read here, a bad `cores`, `drop`,
`keep` (or both of them), `drop_empty`, `cache` or `check_memory`, and a
file without a record (a file with no content at all read under a given
CSV, JSON or XML `format` is refused by the parser instead, with an
error of another class); `scientometrics_missing_package` when a format
needs a package that is not installed (readxl for Excel, jsonlite for
JSON, xml2 for PubMed XML, bibnets for `"generic"`);
`scientometrics_parallel_failed` when a file read on another core fails;
`scientometrics_too_large` (also a `scientometrics_bad_input`, with the
fields `needed` and `free` in bytes) when the files do not fit in the
free memory; `scientometrics_not_written` when a file of `cache` cannot
be written. Warns `scientometrics_cache_unreadable` for a file of
`cache` that cannot be read; its export is read again.

## Details

Every export is read by a reader of this package, which copies: every
record is kept, and its fields under tidy names and as they are written.
What a reader works out is said in a message, and the field as exported
is kept beside it:

- `authors` are the full names, given names first, without special
  characters; the names as exported are in `authors_raw`, the names with
  initials (where the export gives them) in `authors_short`.

- `year` and `cited_by_count` are numbers, read by the same rules in
  every format. As soon as one year of a file is written as more than
  four digits (a date, `"2020 Jun"`, `"in press"`), the years as written
  are kept in `year_raw`. The year of a date is a word of four digits
  ("Article em1881 2020", as ERIC writes it, is 2020). A record without
  a year whose `publication_date` states one takes the year of the date,
  and the message counts them. A citation count is a whole number of 0
  or more: one that is not (`"1.9"`, `"-2"`, a number too large for an
  integer) is `NA`, never a number made to fit; the message counts them
  and the counts as written are kept in `cited_by_count_raw`.

- Two columns of a table whose names are written the same way under tidy
  names (`"X-Y"` and `"X Y"` are both `x_y`) are both kept, the second
  numbered (`x_y_1`).

- Letters written twice in UTF-8 (`"LÃ³pez"` for `"López"`,
  `"studentsâ€™"` for `"students’"`), which every database exports in a
  few cells, are written once, in every field, and the message counts
  the cells; a run of signs whose bytes are no Latin letter or common
  sign stays as written. A letter written as an HTML numeric code
  (`"Ga&#x0161;evi&#x0107;"`, whose `";"` would cut a list of names) is
  written as the letter. The sign U+FFFE, which makes
  [`toupper()`](https://rdrr.io/r/base/chartr.html) fail, is dropped.

- A role after a name (ERIC's `"Prinsloo, Paul, Ed."`,
  `"Anu Gokhale, Editor"`) is left out of `authors` and the editors are
  listed in `editors`; a generational suffix stays last
  (`"Willis, James E., III"` is `"James E. Willis III"`).

- Where the export gives full names only (Lens, Scopus BibTeX), the
  names with initials are worked out into `authors_short`.

- OpenAlex writes the countries as two-letter codes: `country` names
  them (`"GB"` is `"United Kingdom"`) and `country_codes` keeps the
  codes; `corresponding_authors` and `corresponding_institutions` are
  read from OpenAlex's flags and identifiers. The JSON of the API states
  the countries author by author, so `country` has one entry per author
  and `corresponding_country` is the flagged author's; where no author
  with a country is flagged it is the first author's who has one, and
  `corresponding_country_inferred` is `TRUE` for that record (`FALSE`
  for a flagged author's, `NA` without a country). `country_source` is
  `"authors"` for these records, and
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
  and
  [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
  keep their countries.

- RIS: authors written in both `AU` and `A1` are all kept (Web of
  Science writes a group author in `A1`), and a record without a
  document type (`M3`) takes the reference type of `TY` in words
  (`"JOUR"` is `"Journal Article"`).

- Where the export states which author is at which address (Scopus CSV,
  Web of Science C1, PubMed, Dimensions raw affiliations), the pairs are
  in `authors_with_addresses`, in the form
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
  reads; `addresses` lists each address once.

- `file` names the file a record came from, `database` the database and
  `source_id` the database's key for the record.

The fields of the Web of Science tags are named as follows:
`authors_short` (AU), `authors_raw` (AF), `addresses_raw` (C1 as
written), `affiliations` (C3), `correspondence` (RP), `emails` (EM),
`researcher_ids` (RI), `orcids` (OI), `funding_details` (FU),
`funding_texts` (FX), `categories` (WC), `research_areas` (SC),
`cited_by_count` (TC), `cited_by_count_all` (Z9), `journal_short` (JI),
`journal_j9` (J9), `keywords` (DE), `keywords_plus` (ID), `source_id`
(UT); every other tag has its own name (see the reference of
[`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)).

References are kept as the export writes them, one reference between two
`"; "`. Dimensions and Crossref give the parts of a reference as fields;
they are written as text in the Web of Science form
(`FAMILY I, YEAR, SOURCE, Vvolume, Ppage, DOI doi`), which every
reference verb reads, and the export's own is kept in `references_raw`:
the cell as written for Dimensions; for Crossref the list of references
with every field Crossref gives (the key, the DOI and who asserted it,
the unstructured text), as JSON text that
[`jsonlite::fromJSON()`](https://rdrr.io/pkg/jsonlite/man/fromJSON.html)
reads back. OpenAlex and Lens give the identifiers of the cited works,
which
[`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
matches to the papers of the data but which hold no year.

The Scopus readers repair the references whose authors Scopus separated
with `";"`. A Scopus BibTeX export gives `cited_by_count` and
`open_access` in `note`, which is kept.

`format = "auto"` tells each file's format by its first lines (the first
rows of an Excel file). A file named in `path` that is no export read
here is an error; in a folder, such a file (a zip archive, a note) is
passed over and named in a message, and a folder inside the folder is
not read. A folder may hold the exports of several databases. The files
are stacked in the order they are found; the `id` is given once all are
read, `P00001` onwards over the whole result.

Duplicates are not removed here:
[`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
lists them and
[`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
or
[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
removes them. When several files are read, a message counts the records
whose record ID (`source_id`) is that of a record of another file of the
same database (two searches that overlap, or one export saved twice).

## What is kept of each format

- A table (the CSV of Scopus, Dimensions, Lens and OpenAlex, the Excel
  and tab delimited files of Web of Science and Dimensions): every
  column, the ones this package does not name under their own name in
  lower case.

- A list of tags (Web of Science plain text, RIS, BibTeX, MEDLINE of
  PubMed and ERIC, Cochrane): every tag.

- OpenAlex JSON, a nested record: the fields in the result and no other.
  They are the work's identifier, title, year, publication date, type,
  language, DOI, PMID, citation count, volume, issue, pages, open access
  status and abstract; the name and ISSN-L of its primary source; of
  each author the name, identifier, ORCID, countries, institutions'
  names, raw affiliation strings and corresponding flag; the names of
  its keywords, concepts, topics and funders; and the identifiers and
  count of its cited works. The other locations, the institution
  identifiers, the scores of topics and concepts, the counts by year and
  anything else a work holds are not kept.

- Crossref JSON: the DOI, title, container title and its short form,
  year, type, volume, issue, pages, article number, publisher, ISSN,
  language, URL, citation and reference counts, abstract, subjects and
  funders' names; of each author the name, ORCID and affiliations; and
  the references, whole (`references_raw`). Licences, links, assertions,
  the dates other than the year and any other field are not kept.

- PubMed XML: the fields in the result (PMID, DOI, title, abstract,
  journal, year, volume, issue, pages, type, language, authors with
  their affiliations and ORCIDs, keywords, MeSH terms, funding agencies,
  references) and no other.

- `format = "generic"`: the standard fields of bibnets.

Where a format is not kept whole, keep the file itself with the
analysis: a field left out cannot be recovered from the result. The
message of each file counts the fields the export holds, not the fields
kept.

## Memory

The result is held in memory, and its text takes about as much room
there as in the files. Measured on Scopus CSV exports of made-up text
with the columns and the cell lengths of a real export (4 files of 123
MB, R 4.5 on macOS; real exports differ with the length of their
abstracts and references), per gigabyte of files:

|  |  |  |
|----|----|----|
| What is read | Result | Peak of the session |
| every column | 1.2 GB | 2.2 GB |
| `drop = "references"` | 0.5 GB | 1.3 GB |
| `drop = "references"`, from a `cache` already filled | 0.5 GB | 0.8 GB |
| `keep = ` eight short columns | 0.1 GB | 0.7 GB |

The peak is above the result because the reading of one file needs about
three times its size while it lasts, and because memory R has let go of
is not at once given back to the system. With many files the share of
one file is small and the peak is nearer the result.

So that a corpus too large for the machine is refused by `data_read()`
and not ended by the system, which loses the session:

- the number of files, their size and the free memory are said first;

- every column of files larger than the free memory is refused before
  anything is read;

- before each file the free memory is measured again, and the reading
  stops with an error when the reading of that file would not fit. The
  files to come are not judged by the memory the first ones took: with
  `drop = "references"` an old file, with few references, takes several
  times the memory per byte of a recent one. The session and its
  variables are kept, and with `cache` no file is read twice;

- with `cores` above 1, no more files are read side by side than the
  free memory holds at their peak.

The free memory is read from the system on Linux and macOS, and from R's
own limit where one is set; where it cannot be told (Windows) none of
this is checked. `check_memory = FALSE` reads without asking.

`drop` and `keep` make the result smaller. For a Scopus CSV the header
is read first and a column that is not wanted is passed over by the
parser: it is never held in memory, nor repaired. The columns the
reading itself needs (year, citation count and record ID) are read for
diagnostics. Author names are derived only when requested. For a
projected Scopus CSV of at least 32 MiB without a cache, the memory
estimate uses a sample of 128 records. A cache hit budgets for loading
the complete saved table. Estimates depend on record lengths and can
differ from actual memory use. Every other format is parsed whole, as
text, and a column is left out once its file is read. Messages that
count repaired cells count the columns that were read.

## A corpus of many gigabytes

`cache = "folder"` keeps each file in that folder as soon as it is read,
with every column, and a later call takes it from there: a reading that
stops (an error, a refusal for lack of memory, a session that ends)
loses the file it was at and no other, and another choice of `drop` or
`keep` reads no export again. A file is read again when it changed (its
size or its time of change), and after an update of the package; the
earlier files of the folder are then no longer used and may be deleted.
The folder takes less room than the exports (two thirds, on the files
above), and holds their data: keep it where the exports may be kept.

The lightest reading of a large corpus is `cache` with `keep`, or with
`drop = "references"`: the result holds the columns asked for alone, and
the peak is the result and one file.

The references of such a corpus are read apart, by
[`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md),
from the same files and the same `cache`: it gives the table every
`reference_` verb takes, one row per citing paper and cited work,
without ever holding the text of the references of the whole corpus.

## See also

[`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)
for the formats read;
[`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
for the references of a corpus too large to hold with them;
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
for the shape of the result;
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md),
[`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
and
[`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
for the steps that follow.

## Examples

``` r
records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
papers <- data_read(records)
#> data_read: wos_records.txt (Web of Science): 4 records (2016-2022), 49 fields, 3 (75.0%) with references; 1 references held ";", now written "," ("%3B" inside a DOI); `authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`
papers
#>       id
#> 1 P00001
#> 2 P00002
#> 3 P00003
#> 4 P00004
#>                                                                                                                           title
#> 1 Measuring the impact of technological scaffolding interventions on micro-level processes of self-regulated workplace learning
#> 2                                                       Learning analytics to unveil learning strategies in a flipped classroom
#> 3                                                        The longitudinal trajectories of online engagement over a full program
#> 4                                                               Shared regulation in collaborative learning: a conference paper
#>   year
#> 1 2016
#> 2 2017
#> 3 2021
#> 4 2022
#>                                                                                         journal
#> 1                                                                   COMPUTERS IN HUMAN BEHAVIOR
#> 2                                                                 INTERNET AND HIGHER EDUCATION
#> 3                                                                         COMPUTERS & EDUCATION
#> 4 PROCEEDINGS OF THE 15TH INTERNATIONAL CONFERENCE ON COMPUTER-SUPPORTED COLLABORATIVE LEARNING
#>                type
#> 1           Article
#> 2           Article
#> 3           Article
#> 4 Proceedings Paper
#>                                                                          authors
#> 1                                   Melody Siadaty; Dragan Gasevic; Marek Hatala
#> 2 Jelena Jovanovic; Dragan Gasevic; Shane Dawson; Abelardo Pardo; Negin Mirriahi
#> 3                                           Mohammed Saqr; Sonsoles Lopez-Pernas
#> 4                                                       Sanna Jarvela; Wei Zhang
#>                                           authors_short
#> 1                        Siadaty M; Gasevic D; Hatala M
#> 2 Jovanovic J; Gasevic D; Dawson S; Pardo A; Mirriahi N
#> 3                                Saqr M; Lopez-Pernas S
#> 4                                    Jarvela S; Zhang W
#>                                                                   orcids
#> 1 Gasevic, Dragan/0000-0001-9265-1908; Hatala, Marek/0000-0001-7418-9529
#> 2                                                                   <NA>
#> 3                                     Saqr, Mohammed/0000-0001-5881-3109
#> 4                                                                   <NA>
#>                                                                                                       keywords
#> 1 Self-regulated learning; Micro-level processes; Learning scaffolding; Learning analytics; Workplace learning
#> 2                                Learning analytics; Flipped classroom; Learning strategies; Sequence analysis
#> 3                                                            Engagement; Learning analytics; Sequence analysis
#> 4                                                                                                         <NA>
#>                                                    keywords_plus
#> 1 KNOWLEDGE SHARING VISIBILITY; SOFTWARE TECHNOLOGIES; FRAMEWORK
#> 2                              SELF-REGULATED LEARNING; STUDENTS
#> 3                                                           <NA>
#> 4                                                           <NA>
#>                                                                                                                                                                                                                          addresses
#> 1 Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                 Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Univ South Australia, Adelaide, SA, Australia; Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                            Univ Eastern Finland, Sch Comp, Joensuu, Finland; Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                  Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                                                                                                                                                                                                    authors_with_addresses
#> 1 Siadaty M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Gasevic D, Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland; Hatala M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada
#> 2                                  Jovanovic J, Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Dawson S, Univ South Australia, Adelaide, SA, Australia; Pardo A, Univ South Australia, Adelaide, SA, Australia; Mirriahi N, Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                                                                                                                           Saqr M, Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas S, Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                                                                                     Jarvela S, Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Zhang W, Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                  correspondence
#> 1                                                      Gasevic, D (corresponding author), Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                                                                             Jovanovic, J (corresponding author), Univ Belgrade, Fac Org Sci, Belgrade, Serbia
#> 3 Saqr, M (corresponding author), Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas, S (corresponding author), Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                          <NA>
#>                                                                                                                                                                                                                                                                                                                                                                                                                                                               references
#> 1                                                                                                                                                                                                                                                       Winne PH, 1998, METACOGNITION ED THEO, P277; Zimmerman BJ, 2000, HDB SELF REGULATION, P13, DOI 10.1016/B978-012109890-2/50031-7; Ajzen I, 1991, ORGAN BEHAV HUM DEC, V50, P179, DOI 10.1016/0749-5978(91)90020-T
#> 2                                                                                                                                                                                                                                                                          Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469, DOI 10.1016/j.chb.2016.02.025; Winne PH, 1998, METACOGNITION ED THEO, P277; Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/jss.v040.i04
#> 3 Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469; Jovanovic J, 2017, INTERNET HIGH EDUC, V33, P74; Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/jss.v040.i04; Jovanovic J, 2017, INTERNET HIGH EDUC, V34, P74; Ainley M, 1997, J AM SOC INFORM SCI, V48, P693, DOI 10.1002/(SICI)1097-4571(199708)48:8<693::AID-ASI4>3.0.CO%3B2-O; [Anonymous], 2019, WORLD DEV REP; Kovanovic V, 2015, P 5 INT C LEARN AN, P184, DOI [10.1145/2723576.2723585, 10.1145/2723576]
#> 4                                                                                                                                                                                                                                                                                                                                                                                                                                                                   <NA>
#>   cited_by_count     open_access                           doi
#> 1             54 Green Published     10.1016/j.chb.2016.02.025
#> 2            120            <NA>  10.1016/j.iheduc.2017.02.001
#> 3             25          hybrid 10.1016/j.compedu.2021.104325
#> 4              0            <NA>                          <NA>
#>                                                                                              abstract
#> 1        This study examined how technological scaffolding affects self-regulated workplace learning.
#> 2                    This study examined learning strategies in a flipped classroom using trace data.
#> 3 We studied the longitudinal trajectories of students' engagement, the "full program" of four years.
#> 4                                                                                                <NA>
#>   volume page_start page_end publication_type
#> 1     59        469      482                J
#> 2     33         74       85                J
#> 3    175       <NA>     <NA>                J
#> 4   <NA>         11       18                C
#>                                                                           authors_raw
#> 1                                     Siadaty, Melody; Gasevic, Dragan; Hatala, Marek
#> 2 Jovanovic, Jelena; Gasevic, Dragan; Dawson, Shane; Pardo, Abelardo; Mirriahi, Negin
#> 3                                              Saqr, Mohammed; Lopez-Pernas, Sonsoles
#> 4                                                          Järvelä, Sanna; Zhang, Wei
#>   language
#> 1  English
#> 2  English
#> 3  English
#> 4  English
#>                                                                                                                                                                                                                                                                                                   addresses_raw
#> 1      [Siadaty, Melody; Hatala, Marek] Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada.; [Gasevic, Dragan] Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland.
#> 2 [Jovanovic, Jelena] Univ Belgrade, Fac Org Sci, Belgrade, Serbia.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland.; [Dawson, Shane; Pardo, Abelardo] Univ South Australia, Adelaide, SA, Australia.; [Mirriahi, Negin] Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA.
#> 3                                                                                                                                                                             [Saqr, Mohammed] Univ Eastern Finland, Sch Comp, Joensuu, Finland.; [Lopez-Pernas, Sonsoles] Univ Politecn Madrid, Madrid, Spain.
#> 4                                                                                                                                                               [Järvelä, Sanna] Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland.; [Zhang, Wei] Beijing Normal Univ, Beijing 100875, Peoples R China.
#>                                                                                          affiliations
#> 1                           Simon Fraser University; University of Edinburgh; University of Edinburgh
#> 2 University of Belgrade; University of Edinburgh; University of South Australia; Stanford University
#> 3                                                                                                <NA>
#> 4                                                                                                <NA>
#>                                        emails              researcher_ids
#> 1                            dgasevic@acm.org Gasevic, Dragan/A-1234-2010
#> 2                               jeljov@fon.rs                        <NA>
#> 3 mohammed.saqr@uef.fi; sonsoles.lopez@upm.es                        <NA>
#> 4                                        <NA>                        <NA>
#>                                                                               funding_details
#> 1 Natural Sciences and Engineering Research Council of Canada; Canada Research Chairs program
#> 2                                                                                        <NA>
#> 3                                                                 Academy of Finland [350560]
#> 4                                                                                        <NA>
#>                                                                                           funding_texts
#> 1 This work was partially supported by the Natural Sciences and Engineering Research Council of Canada.
#> 2                                                                                                  <NA>
#> 3                                                                                                  <NA>
#> 4                                                                                                  <NA>
#>   reference_count cited_by_count_all usage_180_days usage_since_2013
#> 1               3                 62              1               55
#> 2               3                131           <NA>             <NA>
#> 3               7                 27           <NA>             <NA>
#> 4               0                  0           <NA>             <NA>
#>                       publisher publisher_city
#> 1 PERGAMON-ELSEVIER SCIENCE LTD         OXFORD
#> 2                          <NA>           <NA>
#> 3                          <NA>           <NA>
#> 4                          <NA>           <NA>
#>                                                   publisher_address      issn
#> 1 THE BOULEVARD, LANGFORD LANE, KIDLINGTON, OXFORD OX5 1GB, ENGLAND 0747-5632
#> 2                                                              <NA> 1096-7516
#> 3                                                              <NA> 0360-1315
#> 4                                                              <NA>      <NA>
#>       eissn         journal_j9        journal_short publication_date page_count
#> 1 1873-7692   COMPUT HUM BEHAV  Comput. Hum. Behav.              JUN         14
#> 2 1873-5525 INTERNET HIGH EDUC Internet High. Educ.              APR         12
#> 3 1873-782X        COMPUT EDUC        Comput. Educ.              DEC         16
#> 4      <NA>               <NA>                 <NA>             <NA>          8
#>                                                                           categories
#> 1                            Psychology, Multidisciplinary; Psychology, Experimental
#> 2                                                   Education & Educational Research
#> 3 Computer Science, Interdisciplinary Applications; Education & Educational Research
#> 4                                                   Education & Educational Research
#>                                  index
#> 1 Social Science Citation Index (SSCI)
#> 2                                 <NA>
#> 3                                 <NA>
#> 4                                 <NA>
#>                                       research_areas document_delivery
#> 1                                         Psychology             DI8KB
#> 2                   Education & Educational Research              <NA>
#> 3 Computer Science; Education & Educational Research              <NA>
#> 4                   Education & Educational Research              <NA>
#>   export_date           source_id article_number
#> 1  2026-04-15 WOS:000373748800051           <NA>
#> 2  2026-04-15 WOS:000398004000008           <NA>
#> 3  2026-04-15 WOS:000701234500001         104325
#> 4  2026-04-15 WOS:000812345600002           <NA>
#>                                                                   conference
#> 1                                                                       <NA>
#> 2                                                                       <NA>
#> 3                                                                       <NA>
#> 4 15th International Conference on Computer-Supported Collaborative Learning
#>   conference_date conference_location            file       database
#> 1            <NA>                <NA> wos_records.txt Web of Science
#> 2            <NA>                <NA> wos_records.txt Web of Science
#> 3            <NA>                <NA> wos_records.txt Web of Science
#> 4 JUN 06-10, 2022    Hiroshima, JAPAN wos_records.txt Web of Science
data_read(records, drop = "references")
#> data_read: wos_records.txt (Web of Science): 4 records (2016-2022), 49 fields, 3 (75.0%) with references; 1 references held ";", now written "," ("%3B" inside a DOI); `authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`
#>       id
#> 1 P00001
#> 2 P00002
#> 3 P00003
#> 4 P00004
#>                                                                                                                           title
#> 1 Measuring the impact of technological scaffolding interventions on micro-level processes of self-regulated workplace learning
#> 2                                                       Learning analytics to unveil learning strategies in a flipped classroom
#> 3                                                        The longitudinal trajectories of online engagement over a full program
#> 4                                                               Shared regulation in collaborative learning: a conference paper
#>   year
#> 1 2016
#> 2 2017
#> 3 2021
#> 4 2022
#>                                                                                         journal
#> 1                                                                   COMPUTERS IN HUMAN BEHAVIOR
#> 2                                                                 INTERNET AND HIGHER EDUCATION
#> 3                                                                         COMPUTERS & EDUCATION
#> 4 PROCEEDINGS OF THE 15TH INTERNATIONAL CONFERENCE ON COMPUTER-SUPPORTED COLLABORATIVE LEARNING
#>                type
#> 1           Article
#> 2           Article
#> 3           Article
#> 4 Proceedings Paper
#>                                                                          authors
#> 1                                   Melody Siadaty; Dragan Gasevic; Marek Hatala
#> 2 Jelena Jovanovic; Dragan Gasevic; Shane Dawson; Abelardo Pardo; Negin Mirriahi
#> 3                                           Mohammed Saqr; Sonsoles Lopez-Pernas
#> 4                                                       Sanna Jarvela; Wei Zhang
#>                                           authors_short
#> 1                        Siadaty M; Gasevic D; Hatala M
#> 2 Jovanovic J; Gasevic D; Dawson S; Pardo A; Mirriahi N
#> 3                                Saqr M; Lopez-Pernas S
#> 4                                    Jarvela S; Zhang W
#>                                                                   orcids
#> 1 Gasevic, Dragan/0000-0001-9265-1908; Hatala, Marek/0000-0001-7418-9529
#> 2                                                                   <NA>
#> 3                                     Saqr, Mohammed/0000-0001-5881-3109
#> 4                                                                   <NA>
#>                                                                                                       keywords
#> 1 Self-regulated learning; Micro-level processes; Learning scaffolding; Learning analytics; Workplace learning
#> 2                                Learning analytics; Flipped classroom; Learning strategies; Sequence analysis
#> 3                                                            Engagement; Learning analytics; Sequence analysis
#> 4                                                                                                         <NA>
#>                                                    keywords_plus
#> 1 KNOWLEDGE SHARING VISIBILITY; SOFTWARE TECHNOLOGIES; FRAMEWORK
#> 2                              SELF-REGULATED LEARNING; STUDENTS
#> 3                                                           <NA>
#> 4                                                           <NA>
#>                                                                                                                                                                                                                          addresses
#> 1 Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                 Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Univ South Australia, Adelaide, SA, Australia; Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                            Univ Eastern Finland, Sch Comp, Joensuu, Finland; Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                  Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                                                                                                                                                                                                    authors_with_addresses
#> 1 Siadaty M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Gasevic D, Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland; Hatala M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada
#> 2                                  Jovanovic J, Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Dawson S, Univ South Australia, Adelaide, SA, Australia; Pardo A, Univ South Australia, Adelaide, SA, Australia; Mirriahi N, Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                                                                                                                           Saqr M, Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas S, Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                                                                                     Jarvela S, Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Zhang W, Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                  correspondence
#> 1                                                      Gasevic, D (corresponding author), Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                                                                             Jovanovic, J (corresponding author), Univ Belgrade, Fac Org Sci, Belgrade, Serbia
#> 3 Saqr, M (corresponding author), Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas, S (corresponding author), Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                          <NA>
#>   cited_by_count     open_access                           doi
#> 1             54 Green Published     10.1016/j.chb.2016.02.025
#> 2            120            <NA>  10.1016/j.iheduc.2017.02.001
#> 3             25          hybrid 10.1016/j.compedu.2021.104325
#> 4              0            <NA>                          <NA>
#>                                                                                              abstract
#> 1        This study examined how technological scaffolding affects self-regulated workplace learning.
#> 2                    This study examined learning strategies in a flipped classroom using trace data.
#> 3 We studied the longitudinal trajectories of students' engagement, the "full program" of four years.
#> 4                                                                                                <NA>
#>   volume page_start page_end publication_type
#> 1     59        469      482                J
#> 2     33         74       85                J
#> 3    175       <NA>     <NA>                J
#> 4   <NA>         11       18                C
#>                                                                           authors_raw
#> 1                                     Siadaty, Melody; Gasevic, Dragan; Hatala, Marek
#> 2 Jovanovic, Jelena; Gasevic, Dragan; Dawson, Shane; Pardo, Abelardo; Mirriahi, Negin
#> 3                                              Saqr, Mohammed; Lopez-Pernas, Sonsoles
#> 4                                                          Järvelä, Sanna; Zhang, Wei
#>   language
#> 1  English
#> 2  English
#> 3  English
#> 4  English
#>                                                                                                                                                                                                                                                                                                   addresses_raw
#> 1      [Siadaty, Melody; Hatala, Marek] Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada.; [Gasevic, Dragan] Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland.
#> 2 [Jovanovic, Jelena] Univ Belgrade, Fac Org Sci, Belgrade, Serbia.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland.; [Dawson, Shane; Pardo, Abelardo] Univ South Australia, Adelaide, SA, Australia.; [Mirriahi, Negin] Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA.
#> 3                                                                                                                                                                             [Saqr, Mohammed] Univ Eastern Finland, Sch Comp, Joensuu, Finland.; [Lopez-Pernas, Sonsoles] Univ Politecn Madrid, Madrid, Spain.
#> 4                                                                                                                                                               [Järvelä, Sanna] Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland.; [Zhang, Wei] Beijing Normal Univ, Beijing 100875, Peoples R China.
#>                                                                                          affiliations
#> 1                           Simon Fraser University; University of Edinburgh; University of Edinburgh
#> 2 University of Belgrade; University of Edinburgh; University of South Australia; Stanford University
#> 3                                                                                                <NA>
#> 4                                                                                                <NA>
#>                                        emails              researcher_ids
#> 1                            dgasevic@acm.org Gasevic, Dragan/A-1234-2010
#> 2                               jeljov@fon.rs                        <NA>
#> 3 mohammed.saqr@uef.fi; sonsoles.lopez@upm.es                        <NA>
#> 4                                        <NA>                        <NA>
#>                                                                               funding_details
#> 1 Natural Sciences and Engineering Research Council of Canada; Canada Research Chairs program
#> 2                                                                                        <NA>
#> 3                                                                 Academy of Finland [350560]
#> 4                                                                                        <NA>
#>                                                                                           funding_texts
#> 1 This work was partially supported by the Natural Sciences and Engineering Research Council of Canada.
#> 2                                                                                                  <NA>
#> 3                                                                                                  <NA>
#> 4                                                                                                  <NA>
#>   reference_count cited_by_count_all usage_180_days usage_since_2013
#> 1               3                 62              1               55
#> 2               3                131           <NA>             <NA>
#> 3               7                 27           <NA>             <NA>
#> 4               0                  0           <NA>             <NA>
#>                       publisher publisher_city
#> 1 PERGAMON-ELSEVIER SCIENCE LTD         OXFORD
#> 2                          <NA>           <NA>
#> 3                          <NA>           <NA>
#> 4                          <NA>           <NA>
#>                                                   publisher_address      issn
#> 1 THE BOULEVARD, LANGFORD LANE, KIDLINGTON, OXFORD OX5 1GB, ENGLAND 0747-5632
#> 2                                                              <NA> 1096-7516
#> 3                                                              <NA> 0360-1315
#> 4                                                              <NA>      <NA>
#>       eissn         journal_j9        journal_short publication_date page_count
#> 1 1873-7692   COMPUT HUM BEHAV  Comput. Hum. Behav.              JUN         14
#> 2 1873-5525 INTERNET HIGH EDUC Internet High. Educ.              APR         12
#> 3 1873-782X        COMPUT EDUC        Comput. Educ.              DEC         16
#> 4      <NA>               <NA>                 <NA>             <NA>          8
#>                                                                           categories
#> 1                            Psychology, Multidisciplinary; Psychology, Experimental
#> 2                                                   Education & Educational Research
#> 3 Computer Science, Interdisciplinary Applications; Education & Educational Research
#> 4                                                   Education & Educational Research
#>                                  index
#> 1 Social Science Citation Index (SSCI)
#> 2                                 <NA>
#> 3                                 <NA>
#> 4                                 <NA>
#>                                       research_areas document_delivery
#> 1                                         Psychology             DI8KB
#> 2                   Education & Educational Research              <NA>
#> 3 Computer Science; Education & Educational Research              <NA>
#> 4                   Education & Educational Research              <NA>
#>   export_date           source_id article_number
#> 1  2026-04-15 WOS:000373748800051           <NA>
#> 2  2026-04-15 WOS:000398004000008           <NA>
#> 3  2026-04-15 WOS:000701234500001         104325
#> 4  2026-04-15 WOS:000812345600002           <NA>
#>                                                                   conference
#> 1                                                                       <NA>
#> 2                                                                       <NA>
#> 3                                                                       <NA>
#> 4 15th International Conference on Computer-Supported Collaborative Learning
#>   conference_date conference_location            file       database
#> 1            <NA>                <NA> wos_records.txt Web of Science
#> 2            <NA>                <NA> wos_records.txt Web of Science
#> 3            <NA>                <NA> wos_records.txt Web of Science
#> 4 JUN 06-10, 2022    Hiroshima, JAPAN wos_records.txt Web of Science
data_read(records, keep = c("title", "year", "authors"))
#> data_read: wos_records.txt (Web of Science): 4 records (2016-2022), 49 fields, 3 (75.0%) with references; 1 references held ";", now written "," ("%3B" inside a DOI); `authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`
#>       id
#> 1 P00001
#> 2 P00002
#> 3 P00003
#> 4 P00004
#>                                                                                                                           title
#> 1 Measuring the impact of technological scaffolding interventions on micro-level processes of self-regulated workplace learning
#> 2                                                       Learning analytics to unveil learning strategies in a flipped classroom
#> 3                                                        The longitudinal trajectories of online engagement over a full program
#> 4                                                               Shared regulation in collaborative learning: a conference paper
#>   year
#> 1 2016
#> 2 2017
#> 3 2021
#> 4 2022
#>                                                                          authors
#> 1                                   Melody Siadaty; Dragan Gasevic; Marek Hatala
#> 2 Jelena Jovanovic; Dragan Gasevic; Shane Dawson; Abelardo Pardo; Negin Mirriahi
#> 3                                           Mohammed Saqr; Sonsoles Lopez-Pernas
#> 4                                                       Sanna Jarvela; Wei Zhang
# The columns three quarters empty or more left out (13 of 55 here); title,
# authors, abstract, year and doi stay however empty they are.
data_read(records, drop_empty = 0.75)
#> data_read: wos_records.txt (Web of Science): 4 records (2016-2022), 49 fields, 3 (75.0%) with references; 1 references held ";", now written "," ("%3B" inside a DOI); `authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`
#> data_read: 13 columns at least 75% empty left out: researcher_ids (75% empty), funding_texts (75% empty), usage_180_days (75% empty), usage_since_2013 (75% empty), publisher (75% empty), publisher_city (75% empty), publisher_address (75% empty), index (75% empty), document_delivery (75% empty), article_number (75% empty), conference (75% empty), conference_date (75% empty), conference_location (75% empty)
#>       id
#> 1 P00001
#> 2 P00002
#> 3 P00003
#> 4 P00004
#>                                                                                                                           title
#> 1 Measuring the impact of technological scaffolding interventions on micro-level processes of self-regulated workplace learning
#> 2                                                       Learning analytics to unveil learning strategies in a flipped classroom
#> 3                                                        The longitudinal trajectories of online engagement over a full program
#> 4                                                               Shared regulation in collaborative learning: a conference paper
#>   year
#> 1 2016
#> 2 2017
#> 3 2021
#> 4 2022
#>                                                                                         journal
#> 1                                                                   COMPUTERS IN HUMAN BEHAVIOR
#> 2                                                                 INTERNET AND HIGHER EDUCATION
#> 3                                                                         COMPUTERS & EDUCATION
#> 4 PROCEEDINGS OF THE 15TH INTERNATIONAL CONFERENCE ON COMPUTER-SUPPORTED COLLABORATIVE LEARNING
#>                type
#> 1           Article
#> 2           Article
#> 3           Article
#> 4 Proceedings Paper
#>                                                                          authors
#> 1                                   Melody Siadaty; Dragan Gasevic; Marek Hatala
#> 2 Jelena Jovanovic; Dragan Gasevic; Shane Dawson; Abelardo Pardo; Negin Mirriahi
#> 3                                           Mohammed Saqr; Sonsoles Lopez-Pernas
#> 4                                                       Sanna Jarvela; Wei Zhang
#>                                           authors_short
#> 1                        Siadaty M; Gasevic D; Hatala M
#> 2 Jovanovic J; Gasevic D; Dawson S; Pardo A; Mirriahi N
#> 3                                Saqr M; Lopez-Pernas S
#> 4                                    Jarvela S; Zhang W
#>                                                                   orcids
#> 1 Gasevic, Dragan/0000-0001-9265-1908; Hatala, Marek/0000-0001-7418-9529
#> 2                                                                   <NA>
#> 3                                     Saqr, Mohammed/0000-0001-5881-3109
#> 4                                                                   <NA>
#>                                                                                                       keywords
#> 1 Self-regulated learning; Micro-level processes; Learning scaffolding; Learning analytics; Workplace learning
#> 2                                Learning analytics; Flipped classroom; Learning strategies; Sequence analysis
#> 3                                                            Engagement; Learning analytics; Sequence analysis
#> 4                                                                                                         <NA>
#>                                                    keywords_plus
#> 1 KNOWLEDGE SHARING VISIBILITY; SOFTWARE TECHNOLOGIES; FRAMEWORK
#> 2                              SELF-REGULATED LEARNING; STUDENTS
#> 3                                                           <NA>
#> 4                                                           <NA>
#>                                                                                                                                                                                                                          addresses
#> 1 Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                 Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Univ South Australia, Adelaide, SA, Australia; Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                            Univ Eastern Finland, Sch Comp, Joensuu, Finland; Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                  Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                                                                                                                                                                                                    authors_with_addresses
#> 1 Siadaty M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Gasevic D, Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland; Hatala M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada
#> 2                                  Jovanovic J, Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Dawson S, Univ South Australia, Adelaide, SA, Australia; Pardo A, Univ South Australia, Adelaide, SA, Australia; Mirriahi N, Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                                                                                                                           Saqr M, Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas S, Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                                                                                     Jarvela S, Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Zhang W, Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                  correspondence
#> 1                                                      Gasevic, D (corresponding author), Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                                                                             Jovanovic, J (corresponding author), Univ Belgrade, Fac Org Sci, Belgrade, Serbia
#> 3 Saqr, M (corresponding author), Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas, S (corresponding author), Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                          <NA>
#>                                                                                                                                                                                                                                                                                                                                                                                                                                                               references
#> 1                                                                                                                                                                                                                                                       Winne PH, 1998, METACOGNITION ED THEO, P277; Zimmerman BJ, 2000, HDB SELF REGULATION, P13, DOI 10.1016/B978-012109890-2/50031-7; Ajzen I, 1991, ORGAN BEHAV HUM DEC, V50, P179, DOI 10.1016/0749-5978(91)90020-T
#> 2                                                                                                                                                                                                                                                                          Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469, DOI 10.1016/j.chb.2016.02.025; Winne PH, 1998, METACOGNITION ED THEO, P277; Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/jss.v040.i04
#> 3 Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469; Jovanovic J, 2017, INTERNET HIGH EDUC, V33, P74; Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/jss.v040.i04; Jovanovic J, 2017, INTERNET HIGH EDUC, V34, P74; Ainley M, 1997, J AM SOC INFORM SCI, V48, P693, DOI 10.1002/(SICI)1097-4571(199708)48:8<693::AID-ASI4>3.0.CO%3B2-O; [Anonymous], 2019, WORLD DEV REP; Kovanovic V, 2015, P 5 INT C LEARN AN, P184, DOI [10.1145/2723576.2723585, 10.1145/2723576]
#> 4                                                                                                                                                                                                                                                                                                                                                                                                                                                                   <NA>
#>   cited_by_count     open_access                           doi
#> 1             54 Green Published     10.1016/j.chb.2016.02.025
#> 2            120            <NA>  10.1016/j.iheduc.2017.02.001
#> 3             25          hybrid 10.1016/j.compedu.2021.104325
#> 4              0            <NA>                          <NA>
#>                                                                                              abstract
#> 1        This study examined how technological scaffolding affects self-regulated workplace learning.
#> 2                    This study examined learning strategies in a flipped classroom using trace data.
#> 3 We studied the longitudinal trajectories of students' engagement, the "full program" of four years.
#> 4                                                                                                <NA>
#>   volume page_start page_end publication_type
#> 1     59        469      482                J
#> 2     33         74       85                J
#> 3    175       <NA>     <NA>                J
#> 4   <NA>         11       18                C
#>                                                                           authors_raw
#> 1                                     Siadaty, Melody; Gasevic, Dragan; Hatala, Marek
#> 2 Jovanovic, Jelena; Gasevic, Dragan; Dawson, Shane; Pardo, Abelardo; Mirriahi, Negin
#> 3                                              Saqr, Mohammed; Lopez-Pernas, Sonsoles
#> 4                                                          Järvelä, Sanna; Zhang, Wei
#>   language
#> 1  English
#> 2  English
#> 3  English
#> 4  English
#>                                                                                                                                                                                                                                                                                                   addresses_raw
#> 1      [Siadaty, Melody; Hatala, Marek] Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada.; [Gasevic, Dragan] Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland.
#> 2 [Jovanovic, Jelena] Univ Belgrade, Fac Org Sci, Belgrade, Serbia.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland.; [Dawson, Shane; Pardo, Abelardo] Univ South Australia, Adelaide, SA, Australia.; [Mirriahi, Negin] Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA.
#> 3                                                                                                                                                                             [Saqr, Mohammed] Univ Eastern Finland, Sch Comp, Joensuu, Finland.; [Lopez-Pernas, Sonsoles] Univ Politecn Madrid, Madrid, Spain.
#> 4                                                                                                                                                               [Järvelä, Sanna] Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland.; [Zhang, Wei] Beijing Normal Univ, Beijing 100875, Peoples R China.
#>                                                                                          affiliations
#> 1                           Simon Fraser University; University of Edinburgh; University of Edinburgh
#> 2 University of Belgrade; University of Edinburgh; University of South Australia; Stanford University
#> 3                                                                                                <NA>
#> 4                                                                                                <NA>
#>                                        emails
#> 1                            dgasevic@acm.org
#> 2                               jeljov@fon.rs
#> 3 mohammed.saqr@uef.fi; sonsoles.lopez@upm.es
#> 4                                        <NA>
#>                                                                               funding_details
#> 1 Natural Sciences and Engineering Research Council of Canada; Canada Research Chairs program
#> 2                                                                                        <NA>
#> 3                                                                 Academy of Finland [350560]
#> 4                                                                                        <NA>
#>   reference_count cited_by_count_all      issn     eissn         journal_j9
#> 1               3                 62 0747-5632 1873-7692   COMPUT HUM BEHAV
#> 2               3                131 1096-7516 1873-5525 INTERNET HIGH EDUC
#> 3               7                 27 0360-1315 1873-782X        COMPUT EDUC
#> 4               0                  0      <NA>      <NA>               <NA>
#>          journal_short publication_date page_count
#> 1  Comput. Hum. Behav.              JUN         14
#> 2 Internet High. Educ.              APR         12
#> 3        Comput. Educ.              DEC         16
#> 4                 <NA>             <NA>          8
#>                                                                           categories
#> 1                            Psychology, Multidisciplinary; Psychology, Experimental
#> 2                                                   Education & Educational Research
#> 3 Computer Science, Interdisciplinary Applications; Education & Educational Research
#> 4                                                   Education & Educational Research
#>                                       research_areas export_date
#> 1                                         Psychology  2026-04-15
#> 2                   Education & Educational Research  2026-04-15
#> 3 Computer Science; Education & Educational Research  2026-04-15
#> 4                   Education & Educational Research  2026-04-15
#>             source_id            file       database
#> 1 WOS:000373748800051 wos_records.txt Web of Science
#> 2 WOS:000398004000008 wos_records.txt Web of Science
#> 3 WOS:000701234500001 wos_records.txt Web of Science
#> 4 WOS:000812345600002 wos_records.txt Web of Science
# Each file is kept in the folder once read; the second call reads no export.
folder <- tempfile("read")
data_read(records, cache = folder)
#> data_read: wos_records.txt (Web of Science): 4 records (2016-2022), 49 fields, 3 (75.0%) with references; 1 references held ";", now written "," ("%3B" inside a DOI); `authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`
#>       id
#> 1 P00001
#> 2 P00002
#> 3 P00003
#> 4 P00004
#>                                                                                                                           title
#> 1 Measuring the impact of technological scaffolding interventions on micro-level processes of self-regulated workplace learning
#> 2                                                       Learning analytics to unveil learning strategies in a flipped classroom
#> 3                                                        The longitudinal trajectories of online engagement over a full program
#> 4                                                               Shared regulation in collaborative learning: a conference paper
#>   year
#> 1 2016
#> 2 2017
#> 3 2021
#> 4 2022
#>                                                                                         journal
#> 1                                                                   COMPUTERS IN HUMAN BEHAVIOR
#> 2                                                                 INTERNET AND HIGHER EDUCATION
#> 3                                                                         COMPUTERS & EDUCATION
#> 4 PROCEEDINGS OF THE 15TH INTERNATIONAL CONFERENCE ON COMPUTER-SUPPORTED COLLABORATIVE LEARNING
#>                type
#> 1           Article
#> 2           Article
#> 3           Article
#> 4 Proceedings Paper
#>                                                                          authors
#> 1                                   Melody Siadaty; Dragan Gasevic; Marek Hatala
#> 2 Jelena Jovanovic; Dragan Gasevic; Shane Dawson; Abelardo Pardo; Negin Mirriahi
#> 3                                           Mohammed Saqr; Sonsoles Lopez-Pernas
#> 4                                                       Sanna Jarvela; Wei Zhang
#>                                           authors_short
#> 1                        Siadaty M; Gasevic D; Hatala M
#> 2 Jovanovic J; Gasevic D; Dawson S; Pardo A; Mirriahi N
#> 3                                Saqr M; Lopez-Pernas S
#> 4                                    Jarvela S; Zhang W
#>                                                                   orcids
#> 1 Gasevic, Dragan/0000-0001-9265-1908; Hatala, Marek/0000-0001-7418-9529
#> 2                                                                   <NA>
#> 3                                     Saqr, Mohammed/0000-0001-5881-3109
#> 4                                                                   <NA>
#>                                                                                                       keywords
#> 1 Self-regulated learning; Micro-level processes; Learning scaffolding; Learning analytics; Workplace learning
#> 2                                Learning analytics; Flipped classroom; Learning strategies; Sequence analysis
#> 3                                                            Engagement; Learning analytics; Sequence analysis
#> 4                                                                                                         <NA>
#>                                                    keywords_plus
#> 1 KNOWLEDGE SHARING VISIBILITY; SOFTWARE TECHNOLOGIES; FRAMEWORK
#> 2                              SELF-REGULATED LEARNING; STUDENTS
#> 3                                                           <NA>
#> 4                                                           <NA>
#>                                                                                                                                                                                                                          addresses
#> 1 Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                 Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Univ South Australia, Adelaide, SA, Australia; Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                            Univ Eastern Finland, Sch Comp, Joensuu, Finland; Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                  Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                                                                                                                                                                                                    authors_with_addresses
#> 1 Siadaty M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Gasevic D, Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland; Hatala M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada
#> 2                                  Jovanovic J, Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Dawson S, Univ South Australia, Adelaide, SA, Australia; Pardo A, Univ South Australia, Adelaide, SA, Australia; Mirriahi N, Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                                                                                                                           Saqr M, Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas S, Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                                                                                     Jarvela S, Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Zhang W, Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                  correspondence
#> 1                                                      Gasevic, D (corresponding author), Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                                                                             Jovanovic, J (corresponding author), Univ Belgrade, Fac Org Sci, Belgrade, Serbia
#> 3 Saqr, M (corresponding author), Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas, S (corresponding author), Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                          <NA>
#>                                                                                                                                                                                                                                                                                                                                                                                                                                                               references
#> 1                                                                                                                                                                                                                                                       Winne PH, 1998, METACOGNITION ED THEO, P277; Zimmerman BJ, 2000, HDB SELF REGULATION, P13, DOI 10.1016/B978-012109890-2/50031-7; Ajzen I, 1991, ORGAN BEHAV HUM DEC, V50, P179, DOI 10.1016/0749-5978(91)90020-T
#> 2                                                                                                                                                                                                                                                                          Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469, DOI 10.1016/j.chb.2016.02.025; Winne PH, 1998, METACOGNITION ED THEO, P277; Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/jss.v040.i04
#> 3 Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469; Jovanovic J, 2017, INTERNET HIGH EDUC, V33, P74; Gabadinho A, 2011, J STAT SOFTW, V40, P1, DOI 10.18637/jss.v040.i04; Jovanovic J, 2017, INTERNET HIGH EDUC, V34, P74; Ainley M, 1997, J AM SOC INFORM SCI, V48, P693, DOI 10.1002/(SICI)1097-4571(199708)48:8<693::AID-ASI4>3.0.CO%3B2-O; [Anonymous], 2019, WORLD DEV REP; Kovanovic V, 2015, P 5 INT C LEARN AN, P184, DOI [10.1145/2723576.2723585, 10.1145/2723576]
#> 4                                                                                                                                                                                                                                                                                                                                                                                                                                                                   <NA>
#>   cited_by_count     open_access                           doi
#> 1             54 Green Published     10.1016/j.chb.2016.02.025
#> 2            120            <NA>  10.1016/j.iheduc.2017.02.001
#> 3             25          hybrid 10.1016/j.compedu.2021.104325
#> 4              0            <NA>                          <NA>
#>                                                                                              abstract
#> 1        This study examined how technological scaffolding affects self-regulated workplace learning.
#> 2                    This study examined learning strategies in a flipped classroom using trace data.
#> 3 We studied the longitudinal trajectories of students' engagement, the "full program" of four years.
#> 4                                                                                                <NA>
#>   volume page_start page_end publication_type
#> 1     59        469      482                J
#> 2     33         74       85                J
#> 3    175       <NA>     <NA>                J
#> 4   <NA>         11       18                C
#>                                                                           authors_raw
#> 1                                     Siadaty, Melody; Gasevic, Dragan; Hatala, Marek
#> 2 Jovanovic, Jelena; Gasevic, Dragan; Dawson, Shane; Pardo, Abelardo; Mirriahi, Negin
#> 3                                              Saqr, Mohammed; Lopez-Pernas, Sonsoles
#> 4                                                          Järvelä, Sanna; Zhang, Wei
#>   language
#> 1  English
#> 2  English
#> 3  English
#> 4  English
#>                                                                                                                                                                                                                                                                                                   addresses_raw
#> 1      [Siadaty, Melody; Hatala, Marek] Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada.; [Gasevic, Dragan] Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland.
#> 2 [Jovanovic, Jelena] Univ Belgrade, Fac Org Sci, Belgrade, Serbia.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland.; [Dawson, Shane; Pardo, Abelardo] Univ South Australia, Adelaide, SA, Australia.; [Mirriahi, Negin] Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA.
#> 3                                                                                                                                                                             [Saqr, Mohammed] Univ Eastern Finland, Sch Comp, Joensuu, Finland.; [Lopez-Pernas, Sonsoles] Univ Politecn Madrid, Madrid, Spain.
#> 4                                                                                                                                                               [Järvelä, Sanna] Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland.; [Zhang, Wei] Beijing Normal Univ, Beijing 100875, Peoples R China.
#>                                                                                          affiliations
#> 1                           Simon Fraser University; University of Edinburgh; University of Edinburgh
#> 2 University of Belgrade; University of Edinburgh; University of South Australia; Stanford University
#> 3                                                                                                <NA>
#> 4                                                                                                <NA>
#>                                        emails              researcher_ids
#> 1                            dgasevic@acm.org Gasevic, Dragan/A-1234-2010
#> 2                               jeljov@fon.rs                        <NA>
#> 3 mohammed.saqr@uef.fi; sonsoles.lopez@upm.es                        <NA>
#> 4                                        <NA>                        <NA>
#>                                                                               funding_details
#> 1 Natural Sciences and Engineering Research Council of Canada; Canada Research Chairs program
#> 2                                                                                        <NA>
#> 3                                                                 Academy of Finland [350560]
#> 4                                                                                        <NA>
#>                                                                                           funding_texts
#> 1 This work was partially supported by the Natural Sciences and Engineering Research Council of Canada.
#> 2                                                                                                  <NA>
#> 3                                                                                                  <NA>
#> 4                                                                                                  <NA>
#>   reference_count cited_by_count_all usage_180_days usage_since_2013
#> 1               3                 62              1               55
#> 2               3                131           <NA>             <NA>
#> 3               7                 27           <NA>             <NA>
#> 4               0                  0           <NA>             <NA>
#>                       publisher publisher_city
#> 1 PERGAMON-ELSEVIER SCIENCE LTD         OXFORD
#> 2                          <NA>           <NA>
#> 3                          <NA>           <NA>
#> 4                          <NA>           <NA>
#>                                                   publisher_address      issn
#> 1 THE BOULEVARD, LANGFORD LANE, KIDLINGTON, OXFORD OX5 1GB, ENGLAND 0747-5632
#> 2                                                              <NA> 1096-7516
#> 3                                                              <NA> 0360-1315
#> 4                                                              <NA>      <NA>
#>       eissn         journal_j9        journal_short publication_date page_count
#> 1 1873-7692   COMPUT HUM BEHAV  Comput. Hum. Behav.              JUN         14
#> 2 1873-5525 INTERNET HIGH EDUC Internet High. Educ.              APR         12
#> 3 1873-782X        COMPUT EDUC        Comput. Educ.              DEC         16
#> 4      <NA>               <NA>                 <NA>             <NA>          8
#>                                                                           categories
#> 1                            Psychology, Multidisciplinary; Psychology, Experimental
#> 2                                                   Education & Educational Research
#> 3 Computer Science, Interdisciplinary Applications; Education & Educational Research
#> 4                                                   Education & Educational Research
#>                                  index
#> 1 Social Science Citation Index (SSCI)
#> 2                                 <NA>
#> 3                                 <NA>
#> 4                                 <NA>
#>                                       research_areas document_delivery
#> 1                                         Psychology             DI8KB
#> 2                   Education & Educational Research              <NA>
#> 3 Computer Science; Education & Educational Research              <NA>
#> 4                   Education & Educational Research              <NA>
#>   export_date           source_id article_number
#> 1  2026-04-15 WOS:000373748800051           <NA>
#> 2  2026-04-15 WOS:000398004000008           <NA>
#> 3  2026-04-15 WOS:000701234500001         104325
#> 4  2026-04-15 WOS:000812345600002           <NA>
#>                                                                   conference
#> 1                                                                       <NA>
#> 2                                                                       <NA>
#> 3                                                                       <NA>
#> 4 15th International Conference on Computer-Supported Collaborative Learning
#>   conference_date conference_location            file       database
#> 1            <NA>                <NA> wos_records.txt Web of Science
#> 2            <NA>                <NA> wos_records.txt Web of Science
#> 3            <NA>                <NA> wos_records.txt Web of Science
#> 4 JUN 06-10, 2022    Hiroshima, JAPAN wos_records.txt Web of Science
data_read(records, cache = folder, drop = "references")
#> data_read: 1 of 1 file are in the cache /var/folders/rg/qb7ymyqd243f7rgr727ntsfh0000gp/T//Rtmp4fu5yr/read30102f104dfb and are not read again
#> data_read: wos_records.txt (Web of Science): 4 records (2016-2022), 49 fields, 3 (75.0%) with references; 1 references held ";", now written "," ("%3B" inside a DOI); `authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`
#>       id
#> 1 P00001
#> 2 P00002
#> 3 P00003
#> 4 P00004
#>                                                                                                                           title
#> 1 Measuring the impact of technological scaffolding interventions on micro-level processes of self-regulated workplace learning
#> 2                                                       Learning analytics to unveil learning strategies in a flipped classroom
#> 3                                                        The longitudinal trajectories of online engagement over a full program
#> 4                                                               Shared regulation in collaborative learning: a conference paper
#>   year
#> 1 2016
#> 2 2017
#> 3 2021
#> 4 2022
#>                                                                                         journal
#> 1                                                                   COMPUTERS IN HUMAN BEHAVIOR
#> 2                                                                 INTERNET AND HIGHER EDUCATION
#> 3                                                                         COMPUTERS & EDUCATION
#> 4 PROCEEDINGS OF THE 15TH INTERNATIONAL CONFERENCE ON COMPUTER-SUPPORTED COLLABORATIVE LEARNING
#>                type
#> 1           Article
#> 2           Article
#> 3           Article
#> 4 Proceedings Paper
#>                                                                          authors
#> 1                                   Melody Siadaty; Dragan Gasevic; Marek Hatala
#> 2 Jelena Jovanovic; Dragan Gasevic; Shane Dawson; Abelardo Pardo; Negin Mirriahi
#> 3                                           Mohammed Saqr; Sonsoles Lopez-Pernas
#> 4                                                       Sanna Jarvela; Wei Zhang
#>                                           authors_short
#> 1                        Siadaty M; Gasevic D; Hatala M
#> 2 Jovanovic J; Gasevic D; Dawson S; Pardo A; Mirriahi N
#> 3                                Saqr M; Lopez-Pernas S
#> 4                                    Jarvela S; Zhang W
#>                                                                   orcids
#> 1 Gasevic, Dragan/0000-0001-9265-1908; Hatala, Marek/0000-0001-7418-9529
#> 2                                                                   <NA>
#> 3                                     Saqr, Mohammed/0000-0001-5881-3109
#> 4                                                                   <NA>
#>                                                                                                       keywords
#> 1 Self-regulated learning; Micro-level processes; Learning scaffolding; Learning analytics; Workplace learning
#> 2                                Learning analytics; Flipped classroom; Learning strategies; Sequence analysis
#> 3                                                            Engagement; Learning analytics; Sequence analysis
#> 4                                                                                                         <NA>
#>                                                    keywords_plus
#> 1 KNOWLEDGE SHARING VISIBILITY; SOFTWARE TECHNOLOGIES; FRAMEWORK
#> 2                              SELF-REGULATED LEARNING; STUDENTS
#> 3                                                           <NA>
#> 4                                                           <NA>
#>                                                                                                                                                                                                                          addresses
#> 1 Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                 Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Univ South Australia, Adelaide, SA, Australia; Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                            Univ Eastern Finland, Sch Comp, Joensuu, Finland; Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                  Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                                                                                                                                                                                                    authors_with_addresses
#> 1 Siadaty M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada; Gasevic D, Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland; Hatala M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada
#> 2                                  Jovanovic J, Univ Belgrade, Fac Org Sci, Belgrade, Serbia; Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland; Dawson S, Univ South Australia, Adelaide, SA, Australia; Pardo A, Univ South Australia, Adelaide, SA, Australia; Mirriahi N, Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA
#> 3                                                                                                                                                                                                                                           Saqr M, Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas S, Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                                                                                     Jarvela S, Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland; Zhang W, Beijing Normal Univ, Beijing 100875, Peoples R China
#>                                                                                                                                                  correspondence
#> 1                                                      Gasevic, D (corresponding author), Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland
#> 2                                                                             Jovanovic, J (corresponding author), Univ Belgrade, Fac Org Sci, Belgrade, Serbia
#> 3 Saqr, M (corresponding author), Univ Eastern Finland, Sch Comp, Joensuu, Finland; Lopez-Pernas, S (corresponding author), Univ Politecn Madrid, Madrid, Spain
#> 4                                                                                                                                                          <NA>
#>   cited_by_count     open_access                           doi
#> 1             54 Green Published     10.1016/j.chb.2016.02.025
#> 2            120            <NA>  10.1016/j.iheduc.2017.02.001
#> 3             25          hybrid 10.1016/j.compedu.2021.104325
#> 4              0            <NA>                          <NA>
#>                                                                                              abstract
#> 1        This study examined how technological scaffolding affects self-regulated workplace learning.
#> 2                    This study examined learning strategies in a flipped classroom using trace data.
#> 3 We studied the longitudinal trajectories of students' engagement, the "full program" of four years.
#> 4                                                                                                <NA>
#>   volume page_start page_end publication_type
#> 1     59        469      482                J
#> 2     33         74       85                J
#> 3    175       <NA>     <NA>                J
#> 4   <NA>         11       18                C
#>                                                                           authors_raw
#> 1                                     Siadaty, Melody; Gasevic, Dragan; Hatala, Marek
#> 2 Jovanovic, Jelena; Gasevic, Dragan; Dawson, Shane; Pardo, Abelardo; Mirriahi, Negin
#> 3                                              Saqr, Mohammed; Lopez-Pernas, Sonsoles
#> 4                                                          Järvelä, Sanna; Zhang, Wei
#>   language
#> 1  English
#> 2  English
#> 3  English
#> 4  English
#>                                                                                                                                                                                                                                                                                                   addresses_raw
#> 1      [Siadaty, Melody; Hatala, Marek] Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada.; [Gasevic, Dragan] Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland.
#> 2 [Jovanovic, Jelena] Univ Belgrade, Fac Org Sci, Belgrade, Serbia.; [Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland.; [Dawson, Shane; Pardo, Abelardo] Univ South Australia, Adelaide, SA, Australia.; [Mirriahi, Negin] Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA.
#> 3                                                                                                                                                                             [Saqr, Mohammed] Univ Eastern Finland, Sch Comp, Joensuu, Finland.; [Lopez-Pernas, Sonsoles] Univ Politecn Madrid, Madrid, Spain.
#> 4                                                                                                                                                               [Järvelä, Sanna] Univ Oulu, Learning & Educ Technol Res Lab, Oulu, Finland.; [Zhang, Wei] Beijing Normal Univ, Beijing 100875, Peoples R China.
#>                                                                                          affiliations
#> 1                           Simon Fraser University; University of Edinburgh; University of Edinburgh
#> 2 University of Belgrade; University of Edinburgh; University of South Australia; Stanford University
#> 3                                                                                                <NA>
#> 4                                                                                                <NA>
#>                                        emails              researcher_ids
#> 1                            dgasevic@acm.org Gasevic, Dragan/A-1234-2010
#> 2                               jeljov@fon.rs                        <NA>
#> 3 mohammed.saqr@uef.fi; sonsoles.lopez@upm.es                        <NA>
#> 4                                        <NA>                        <NA>
#>                                                                               funding_details
#> 1 Natural Sciences and Engineering Research Council of Canada; Canada Research Chairs program
#> 2                                                                                        <NA>
#> 3                                                                 Academy of Finland [350560]
#> 4                                                                                        <NA>
#>                                                                                           funding_texts
#> 1 This work was partially supported by the Natural Sciences and Engineering Research Council of Canada.
#> 2                                                                                                  <NA>
#> 3                                                                                                  <NA>
#> 4                                                                                                  <NA>
#>   reference_count cited_by_count_all usage_180_days usage_since_2013
#> 1               3                 62              1               55
#> 2               3                131           <NA>             <NA>
#> 3               7                 27           <NA>             <NA>
#> 4               0                  0           <NA>             <NA>
#>                       publisher publisher_city
#> 1 PERGAMON-ELSEVIER SCIENCE LTD         OXFORD
#> 2                          <NA>           <NA>
#> 3                          <NA>           <NA>
#> 4                          <NA>           <NA>
#>                                                   publisher_address      issn
#> 1 THE BOULEVARD, LANGFORD LANE, KIDLINGTON, OXFORD OX5 1GB, ENGLAND 0747-5632
#> 2                                                              <NA> 1096-7516
#> 3                                                              <NA> 0360-1315
#> 4                                                              <NA>      <NA>
#>       eissn         journal_j9        journal_short publication_date page_count
#> 1 1873-7692   COMPUT HUM BEHAV  Comput. Hum. Behav.              JUN         14
#> 2 1873-5525 INTERNET HIGH EDUC Internet High. Educ.              APR         12
#> 3 1873-782X        COMPUT EDUC        Comput. Educ.              DEC         16
#> 4      <NA>               <NA>                 <NA>             <NA>          8
#>                                                                           categories
#> 1                            Psychology, Multidisciplinary; Psychology, Experimental
#> 2                                                   Education & Educational Research
#> 3 Computer Science, Interdisciplinary Applications; Education & Educational Research
#> 4                                                   Education & Educational Research
#>                                  index
#> 1 Social Science Citation Index (SSCI)
#> 2                                 <NA>
#> 3                                 <NA>
#> 4                                 <NA>
#>                                       research_areas document_delivery
#> 1                                         Psychology             DI8KB
#> 2                   Education & Educational Research              <NA>
#> 3 Computer Science; Education & Educational Research              <NA>
#> 4                   Education & Educational Research              <NA>
#>   export_date           source_id article_number
#> 1  2026-04-15 WOS:000373748800051           <NA>
#> 2  2026-04-15 WOS:000398004000008           <NA>
#> 3  2026-04-15 WOS:000701234500001         104325
#> 4  2026-04-15 WOS:000812345600002           <NA>
#>                                                                   conference
#> 1                                                                       <NA>
#> 2                                                                       <NA>
#> 3                                                                       <NA>
#> 4 15th International Conference on Computer-Supported Collaborative Learning
#>   conference_date conference_location            file       database
#> 1            <NA>                <NA> wos_records.txt Web of Science
#> 2            <NA>                <NA> wos_records.txt Web of Science
#> 3            <NA>                <NA> wos_records.txt Web of Science
#> 4 JUN 06-10, 2022    Hiroshima, JAPAN wos_records.txt Web of Science
```
