# Assign a gender to each author from the given name

`gender_infer()` assigns a gender to each author from the given name and
adds it to the bibliography as `gender`, one entry per author in the
order of the authors, as
[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
adds `country`. The verbs about authors then take `gender = "female"`,
`"male"` or `"compared"`,
[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
gives the share of women and
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
whether men and women write with their own gender. With
`output = "authors"` it gives one row per author instead, to check the
assignment and correct it.

## Usage

``` r
gender_infer(
  data,
  method = "names",
  threshold = 0.95,
  known = NULL,
  model = NULL,
  provider = NULL,
  key = NULL,
  url = NULL,
  cache = TRUE,
  output = c("data", "authors"),
  sep = ";",
  requests = 1,
  span = NULL,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with authors.

- method:

  The sources of the assignment, in the order they are asked: `"names"`,
  `"ai"`, or both (`c("names", "ai")`). Default `"names"`. `NULL` uses
  `known` alone.

- threshold:

  The least probability at which an author is assigned, a number above
  0.5 and at most 1. Default 0.95.

- known:

  A data frame with the columns `author` and `gender` (`"female"` or
  `"male"`; an empty gender is ignored): the authors whose gender you
  have settled, each named once. Names are matched without regard to
  capitals or spacing. Default `NULL`.

- model, provider, key, url:

  For `method = "ai"`: the model, and where it is reached, as in
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md).
  Default `NULL` each.

- cache:

  For `method = "ai"`: keep the answers of the model, and read those
  kept before? `TRUE` (default) or `FALSE`.

- output:

  `"data"` (default): the bibliography with `gender` added. `"authors"`:
  one row per author.

- sep:

  The separator of the authors. Default `";"`. `gender` is written with
  it (with the default, as `"; "`), so it must not occur inside a gender
  label (`"female"`, `"male"`, `"unassigned"`; a separator such as `"a"`
  is refused), nor inside an author's name, which it would split.

- requests:

  For `method = "ai"`: how many requests are sent to the model at once,
  a whole number from 1. Default 1. Each request carries 50 names (10
  for a model on this computer).

- span, drop:

  The papers the verb works on, by their year: `span` is the first and
  the last year, such as `c(2000, 2025)`, both included (`NA` leaves an
  end open; papers without a year are then left out); `drop` is years
  left out, such as `2026`. The papers of other years are taken out
  first, so the result is that of the same call on the papers left.
  Default `NULL`: every paper.

## Value

With `output = "data"`, the bibliography as
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
gives it, with `gender` added (replaced if present): `"female"`,
`"male"` or `"unassigned"` for each author, in the order of the authors
and separated as they are, so the verbs given the same `sep` read one
gender per author. A paper without authors has no `gender`.

With `output = "authors"`, a data frame with one row per author, most
papers first: `author`, `papers`, `given` (the name looked up), `gender`
(`NA` when not assigned), `probability`, `source` (`"names"`, `"ai"` or
`"known"`) and `reason`, why an author is left unassigned
(`"initials only"`, `"a group, not a person"`, `"not in the name list"`,
`"below the threshold"`, `"not assigned by the model"` or
`"not looked up"`). An author whose name holds a word of a group
(`Group`, `Consortium`, `Collaboration`, `Team`, `Network`, `Committee`,
`Investigators`, `Society`, `Initiative`, `Study`, ...) or begins with
"The" is a group and is left unassigned.

Raises `scientometrics_bad_input` when `data` has no authors or no paper
has one, when `method`, `threshold`, `known`, `cache` or `sep` is not as
described, and when `method` is `NULL` without `known`;
`scientometrics_missing_package` without the gender and genderdata
packages (`"names"`) or httr2 and jsonlite (`"ai"`);
`scientometrics_no_key` when the model needs a key and none is found.
Warns with `scientometrics_ai_failed` when a request to the model fails;
the names not answered stay unassigned.

## Details

**What is measured.** A given name is looked up and assigned the gender
it is usually registered with. That is an ascription by name on a
binary: it says nothing about how a person identifies, it is wrong for
some people, and it is wrong more often for names from East and South
Asia than for European ones (Santamaria & Mihaljevic, 2018). The authors
left unassigned are not a random part of the field, so the share of
women is a share among the assigned. Read it with the share assigned
beside it, over many authors, and not for one person.

**How a name is assigned.** The given name is read from the name as it
is written (after the comma in `Family, Given`); its first word is
looked up, without its accents. An author with only initials is never
assigned, and up to three capitals in a name not written in capitals
throughout (`Smith, JM`) are initials. `method` names the sources, in
order; each is asked only about the authors the earlier ones left
unassigned.

- `"names"` (default) looks the first given name up in the records of
  the United States Social Security Administration, 1932 to 2012,
  through the gender package and its data package genderdata, both read
  on the computer: nothing is sent. It gives the gender the name was
  registered with more often, and the share of the registrations that
  had it. It is a list of names given in one country.

- `"ai"` asks a language model, which is given the whole name so that it
  can judge where the name comes from, and answers female, male or
  unknown with a confidence. This is the less settled method: its
  confidence is not a measured probability. The names of the authors are
  sent to the server of the model; an interactive session asks first.
  Answers are kept in the cache of the package by model and name and not
  asked for again. `model`, `provider`, `key` and `url` are those of
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md);
  see
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md).

An author is assigned only when the probability (the share of the
registrations, or the model's confidence) is `threshold` or above: 0.95
by default, the rule of West et al. (2013) and of Holman, Stuart-Fox and
Hauser (2018). Lower values, down to 0.70, are also used and there is no
agreed one, so the result should be checked under another. `known`
overrules everything: a table of authors whose gender you have settled
yourself, who are then not looked up and not sent to a model. A message
gives the authors and the authorships assigned, and why the others are
not.

## References

Holman, L., Stuart-Fox, D., & Hauser, C. E. (2018). The gender gap in
science: How long until women are equally represented? *PLoS Biology,
16*(4), e2004956.
[doi:10.1371/journal.pbio.2004956](https://doi.org/10.1371/journal.pbio.2004956)

Santamaria, L., & Mihaljevic, H. (2018). Comparison and benchmark of
name-to-gender inference services. *PeerJ Computer Science, 4*, e156.
[doi:10.7717/peerj-cs.156](https://doi.org/10.7717/peerj-cs.156)

West, J. D., Jacquet, J., King, M. M., Correll, S. J., & Bergstrom, C.
T. (2013). The role of gender in scholarly authorship. *PLoS ONE, 8*(7),
e66212.
[doi:10.1371/journal.pone.0066212](https://doi.org/10.1371/journal.pone.0066212)

## See also

[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
for the share of women,
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md),
[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md),
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md),
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
and
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
for the comparison by gender;
[`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md).

## Examples

``` r
papers <- data.frame(
  AU = c("Silva, Maria; Smith, John", "Smith, John", "Berg, Anna; Silva, Maria; Doe, J."),
  PY = c(2020, 2021, 2022)
)
settled <- data.frame(author = c("Silva, Maria", "Smith, John", "Berg, Anna"),
                      gender = c("female", "male", "female"))
with_gender <- gender_infer(papers, method = NULL, known = settled)
#> gender_infer: 3 of 4 authors assigned (75.0%), 5 of 6 authorships (83.3%); threshold 0.95; not assigned: 1 initials only
#> gender_infer: `gender` has one entry per author, in the order of the authors
subset(with_gender, select = c(authors, gender))
#>                             authors                     gender
#> 1         Silva, Maria; Smith, John               female; male
#> 2                       Smith, John                       male
#> 3 Berg, Anna; Silva, Maria; Doe, J. female; female; unassigned
positions <- author_positions(with_gender, gender = "compared")
get_results(positions, "gender")
#>      gender authors papers papers_per_author median_papers credit_per_author
#>      female       2      3               1.5           1.5         0.6969697
#>        male       1      2               2.0           2.0         1.3333333
#>  unassigned       1      1               1.0           1.0         0.2727273
#>  percent_sole percent_first percent_last percent_middle percent_lead
#>             0      66.66667            0       33.33333          100
#>            50       0.00000          100        0.00000          100
#>             0       0.00000          100        0.00000            0
# The name list is read on the computer; it needs gender and genderdata.
if (requireNamespace("gender", quietly = TRUE) &&
    requireNamespace("genderdata", quietly = TRUE)) {
  gender_infer(papers, output = "authors")
}
#> gender_infer: 3 of 4 authors assigned (75.0%), 5 of 6 authorships (83.3%); threshold 0.95; not assigned: 1 initials only
#>         author papers given gender probability source        reason
#> 1 Silva, Maria      2 MARIA female      0.9928  names          <NA>
#> 2  Smith, John      2  JOHN   male      0.9961  names          <NA>
#> 3   Berg, Anna      1  ANNA female      0.9971  names          <NA>
#> 4      Doe, J.      1     J   <NA>          NA   <NA> initials only
if (FALSE) { # \dontrun{
# Names the list leaves open go to a model, which sees the whole name.
gender_infer(papers, method = c("names", "ai"), model = "gpt-5-mini")
} # }
```
