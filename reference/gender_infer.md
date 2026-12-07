# Infer the gender of authors from given names

`gender_infer()` assigns a gender to each author from the given name and
adds the column `gender` to the bibliography, one entry per author in
byline order. The assignment uses name registrations of the United
States Social Security Administration, a language model, or known
genders. The column is required by
[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md),
[`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md),
[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
and the argument `gender` of the author analyses.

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

  Sources of the assignment, in order of application: `"names"`
  (default), `"ai"` or both, such as `c("names", "ai")`; `NULL` uses
  `known` only.

- threshold:

  Minimum probability or confidence of an assignment, above 0.5 and at
  most 1. Default 0.95.

- known:

  Data frame with the columns `author` and `gender` (`"female"` or
  `"male"`; missing values are ignored) for authors with a known gender,
  one row per author. Names are matched without regard to capitals and
  spacing. Default `NULL`.

- model, provider, key, url:

  For `method = "ai"`: name of the language model, such as
  `"gpt-5-mini"`; provider set up with
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md);
  API key; and address of the server, such as
  `"http://localhost:11434/v1"`. Default `NULL`: the settings of the
  provider, or the service of the model.

- cache:

  Whether to store the answers of the model by model and name, and to
  use stored answers; `TRUE` or `FALSE`. Default `TRUE`.

- output:

  Form of the result: `"data"` (default), the bibliography with the
  column `gender`; `"authors"`, one row per author.

- sep:

  Separator between the values of one cell. Default `";"`. The column
  `gender` uses the same separator, which must not occur in the labels
  `"female"`, `"male"` and `"unassigned"` or in the names of authors.

- requests:

  Number of simultaneous requests to the model; a positive integer.
  Default 1. A request contains up to 50 names, or 10 for a local model.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

## Value

With `output = "data"`, the bibliography in the format of
[`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
with the column `gender`: `"female"`, `"male"` or `"unassigned"` for
each author, in byline order. An existing column is replaced. The value
is `NA` for papers without authors.

With `output = "authors"`, a data frame with one row per author, ordered
by number of papers:

- `author`, `papers`: name and number of papers;

- `given`: given name used; `NA` for groups;

- `gender`: `"female"` or `"male"`; `NA` if unassigned;

- `probability`: proportion of registrations or confidence of the model;
  `NA` for known genders and names without an answer;

- `source`: `"names"`, `"ai"` or `"known"`; `NA` if unassigned;

- `reason`: reason for a missing assignment: `"initials only"`,
  `"a group, not a person"`, `"not in the name list"`,
  `"below the threshold"`, `"not assigned by the model"` or
  `"not looked up"`.

## Method

The given name is the text after the comma in `Family, Given`, and the
text before the last word otherwise. The first word of the given name is
used. The sources in `method` are applied in order, each to the authors
still unassigned.

- `"names"`: the registrations of 1932 to 2012, from the packages gender
  and genderdata. The gender is the more frequent one among the
  registrations of the name, and the probability is its proportion.
  Accents are ignored. The comparison runs locally.

- `"ai"`: a language model receives the full name, including the family
  name as an indication of the language of origin, and returns female,
  male or unknown with a confidence value. The names are sent to the
  server of the model, after confirmation in an interactive session.

An author is assigned if the probability or confidence is at least
`threshold`. The default is 0.95. Thresholds down to 0.70 are in use and
no value is established; results under another threshold show the
sensitivity.

Genders in `known` take precedence. These authors are neither looked up
nor sent to a model.

## Limits

- Inferred gender is a binary attribution, female or male, based on a
  name. Gender identity is unobserved. Proportions are interpretable for
  groups of authors only.

- Errors occur, more often for names from East and South Asia than for
  European names. Misclassification error is unmeasured and absent from
  all confidence intervals of the package.

- The registrations are those of one country. Nordic and immigrant names
  are often absent, and names with a different gender in another country
  follow the usage of the United States.

- The confidence of a language model is not a measured probability.

- Unassigned authors are not a random sample. Every proportion of women
  refers to the assigned authors and requires the proportion assigned
  for interpretation.

## Names without assignment

The following authors remain unassigned unless listed in `known`:

- Initials: a single letter, an entry with a full stop, or up to three
  capitals in a name that is not entirely in capitals (`Smith, JM`).

- Groups: names with a word such as `Group`, `Consortium`,
  `Collaboration`, `Team`, `Network`, `Committee`, `Investigators`,
  `Society`, `Initiative` or `Study`, and names that begin with `The`.

- Names without an answer from the sources in `method`, or below
  `threshold`.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no authors in the
  data; `method = NULL` without `known`.

- Error `scientometrics_missing_package`: gender or genderdata not
  installed (`"names"`); httr2 or jsonlite not installed (`"ai"`).

- Error `scientometrics_no_key`: no key for a model that requires one.

- Warning `scientometrics_ai_failed`: failed request to the model; the
  names without an answer remain unassigned.

- Warning `scientometrics_cache_unreadable`: stored answers that cannot
  be read; the model is queried again.

- Message: numbers and percentages of authors and authorships assigned,
  and the reasons for missing assignments.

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
# \donttest{
# Unassigned names are sent to a language model; requires a key (key_set()).
if (interactive()) {
gender_infer(papers, method = c("names", "ai"), model = "gpt-5-mini")
}
# }
```
