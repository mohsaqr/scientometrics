# Gender

A bibliography does not record the gender of its authors. It records
their names, and a first name is registered more often for girls or for
boys. This chapter reads a gender from the first given name of each
author, then counts the authorships held by women, by place on the
byline and by year, and compares how men and women write, stay and are
cited. The research is that on gender equality with an author in one of
the five Nordic countries, and the subject is who writes it.

In this chapter, and in every function of the package, `gender` as an
argument is the gender of the authors. The papers that are about gender,
whoever wrote them, are a different matter, with a short section of its
own at the end.

## Limits

Every result of this chapter rests on gender inference, and its limits
hold for every later analysis. They are stated here once.

- A gender read from a name is an ascription on a binary, female or
  male. It is not how a person identifies, and the package has no other
  gender. The shares are read over many authors, never for one person.
- It is wrong for some people, and more often for names from East and
  South Asia than for European names.
- The list of names is from one country: the registrations of the United
  States Social Security Administration, 1932 to 2012. The authors here
  are mostly in Denmark, Finland, Iceland, Norway and Sweden. A Nordic
  given name, or the name of an immigrant to those countries, is often
  not in that list or is read less surely than an English one, and a
  name given to boys in one country and to girls in another is read as
  the United States has it.
- The authors left unassigned are therefore not a random part of the
  research. Every share of women is a share among the assigned authors,
  printed with the share assigned beside it.
- Nothing in the package measures the error of the inference. No result
  carries the misclassification it rests on.
- An author is a name as it is written. Two people of one name are one
  author with one gender.
- The papers are a subject corpus: works on gender equality. The share
  of women describes who writes on this subject. It is not the share of
  women in Nordic research.

## The pattern

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds the gender to the data once. Every analysis after it reads that
column.

\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``)``                            ``# the data, with a gender for each author`\
`described`` ``<-`` `[`gender_descriptives`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)`(``gendered``)``                  ``# how many women and men, and what they lead`\
`women`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered``)``                        ``# the share of women, by place and by year`\
`women``                                                       ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women``)``                                                 ``# its figure`\
`survival`` ``<-`` `[`authorship_survival`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)`(``gendered``, gender ``=`` ``"compared"``)``  ``# an analysis of authors, by gender`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival``, type ``=`` ``"gender"``)``                             ``# the comparison drawn`

The arguments of
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md):

| Argument | What it says | Default |
|----|----|----|
| `data` | The papers, one row per paper, with their authors |  |
| `method` | The sources of the assignment, in the order asked: `"names"`, `"ai"` or both; `NULL` uses `known` alone | `"names"` |
| `threshold` | The least probability at which an author is assigned, above 0.5 and at most 1 | 0.95 |
| `known` | A table with the columns `author` and `gender` that you settled yourself; it overrules the rest | none |
| `model`, `provider`, `key`, `url` | For `method = "ai"`: the model and where it is reached | none |
| `requests` | For `method = "ai"`: the requests sent to the model at once | 1 |
| `cache` | For `method = "ai"`: keep the answers of the model and read those kept before | `TRUE` |
| `output` | `"data"`, the papers with `gender` added, or `"authors"`, one row per author | `"data"` |
| `sep` | The separator of the authors | `";"` |
| `span`, `drop` | The first and last year read, and years left out | every year |

The arguments that read the gender afterwards:

| Function | Argument | What it says | Default |
|----|----|----|----|
| [`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md) | `lead` | Who leads a paper: its `"first"` or its `"last"` author | `"first"` |
|  | `bootstrap`, `conf_level`, `seed` | The resamples, level and seed of the intervals of the means | 1000, 0.95, 1 |
| [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md) | `span`, `drop`, `sep` | The years and the separator, as above | every year, `";"` |
|  | `n` | The rows of a table that are printed | 20 |
| [`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md), [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md), [`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md), [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md), [`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md) | `gender` | `"female"` or `"male"`: the analysis for the authors of that gender. `"compared"`: women, men and the unassigned side by side, in a further table `"gender"` | none |
| [`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md) | `detailed` | Add the detailed indicators, among them the share of women year by year | `FALSE` |
| [`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md) | `within` | The columns within which the genders are shuffled | `c("journal", "year")` |
|  | `shuffle` | What the genders are shuffled among: `"places"` on the bylines, or `"authors"` | `"places"` |
|  | `permutations`, `bootstrap` | The shuffles for the p-value and the resamples for the intervals | 1000 each |
|  | `interval_shuffles` | The shuffles resampled with the papers for the interval of $`\alpha'`$; 0 leaves that interval out | 50 |
|  | `seed` | The seed of the shuffles and the resamples | 1 |
|  | `min_stratum` | The fewest papers a stratum must hold for its papers to be measured | 1 |
|  | `adjust` | An adjustment of the three p-values, if wanted | `"none"` |

The arguments of
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) for a figure by
year:

| Argument | What it says | Default |
|----|----|----|
| `ticks` | The years between two labelled years of the axis, such as `5` (2000, 2005, 2010) | a few years, chosen to fit |
| `rolling` | For a series year by year: the years of a centred rolling mean drawn over it, an odd number such as `3` | none |
| `span`, `drop` | The years drawn, taken from the result as it was computed | every year |

## Data

The data are `nordic_gender_equality`, the second bibliography that
ships with the package: 3,410 works on gender equality, every one with
an author at an institution in Denmark, Finland, Iceland, Norway or
Sweden, published from 1965 to 2026. They were exported from
openalex.org on 6 December 2026, so 2026 is not complete. OpenAlex gives
the names of the authors in full, so the first names are there to be
read.
[`?nordic_gender_equality`](https://pak.dynasite.org/scientometrics/reference/nordic_gender_equality.md)
describes each column.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`papers`` ``<-`` ``nordic_gender_equality`

## Gender inference

The first word of the given name of each author is looked up, without
its accents, in the registrations of the United States Social Security
Administration, through the gender package and its data package
genderdata. Both are read on the computer: no name is sent anywhere. The
name is assigned the gender it was registered with more often, and only
when at least 95% of the registrations agree (`threshold = 0.95`), a
rule common in studies of gender in authorship. An author with initials
only is never assigned.

\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``)`\
`#> gender_infer: 2 names are written twice on a paper; each counts once`\
`#> gender_infer: 5,069 of 6,818 authors assigned (74.3%), 7,943 of 10,415 authorships (76.3%); threshold 0.95; not assigned:     3 a group, not a person,   362 below the threshold,    99 initials only, 1,285 not in the name list`\
`` #> gender_infer: `gender` has one entry per author, in the order of the authors ``

Of the 6,818 authors, 5,069 are assigned a gender (74.3%), and they hold
7,943 of the 10,415 authorships (76.3%). Of the 1,749 left unassigned,
1,285 have a first name that is not in the list, 362 a name whose
registrations are below the threshold, 99 initials only, and 3 are
groups, not persons (“The EUGenMed”, a “Clinical Study Group” and a
“Task Force”). Most of the unassigned are names the list does not know.

### Checking the inference

`output = "authors"` gives one row per author instead of the data: the
name looked up, the gender, the probability, and the reason an author is
left unassigned. It is the table to read before anything is counted,
starting with the authors who have the most papers.

\
`names_read`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, output ``=`` ``"authors"``)`\
`#> gender_infer: 2 names are written twice on a paper; each counts once`\
`#> gender_infer: 5,069 of 6,818 authors assigned (74.3%), 7,943 of 10,415 authorships (76.3%); threshold 0.95; not assigned:     3 a group, not a person,   362 below the threshold,    99 initials only, 1,285 not in the name list`\
[`head`](https://rdrr.io/r/utils/head.html)`(``names_read``, ``20``)`\
`#>                         author papers     given gender probability source               reason`\
`#> 1              Johanna Kantola     40   JOHANNA female       0.997  names                 <NA>`\
`#> 2                 Anna Elomaki     31      ANNA female       0.997  names                 <NA>`\
`#> 3           Ann-Zofie Duvander     28 ANN-ZOFIE   <NA>          NA   <NA> not in the name list`\
`#> 4                   Birte Siim     25     BIRTE   <NA>          NA   <NA> not in the name list`\
`#> 5                  Mari Teigen     24      MARI female       1.000  names                 <NA>`\
`#> 6  Evanthia Kalpazidou Schmidt     20  EVANTHIA female       1.000  names                 <NA>`\
`#> 7                Berit Brandth     19     BERIT female       1.000  names                 <NA>`\
`#> 8               Hanna Ylostalo     19     HANNA female       0.997  names                 <NA>`\
`#> 9                 Petra Ahrens     18     PETRA female       0.998  names                 <NA>`\
`#> 10              Lena Wangnerud     17      LENA female       0.998  names                 <NA>`\
`#> 11                   Ann Ohman     16       ANN female       0.997  names                 <NA>`\
`#> 12      Lise Rolandsen Agustin     16      LISE female       1.000  names                 <NA>`\
`#> 13              Malin Ronnblom     16     MALIN   <NA>       0.738   <NA>  below the threshold`\
`#> 14            Anette Borchorst     14    ANETTE female       1.000  names                 <NA>`\
`#> 15      Oystein Gullvag Holter     14   OYSTEIN   <NA>          NA   <NA> not in the name list`\
`#> 16              Drude Dahlerup     13     DRUDE   <NA>          NA   <NA> not in the name list`\
`#> 17             Elin Bjarnegard     13      ELIN female       0.976  names                 <NA>`\
`#> 18                 Elin Kvande     13      ELIN female       0.976  names                 <NA>`\
`#> 19               Maria Jansson     13     MARIA female       0.993  names                 <NA>`\
`#> 20     Paula Koskinen Sandberg     13     PAULA female       0.997  names                 <NA>`

Five of these twenty authors, among the most active of the corpus, are
unassigned. Birte, Drude and Oystein are not in the list. Malin is in it
at a probability of 0.738, below the threshold. Ann-Zofie is looked up
whole, hyphen and all, and is not found.

### Threshold

There is no agreed threshold: values down to 0.70 are used. The shares
are therefore computed again under 0.70.

\
`gendered_70`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, threshold ``=`` ``0.70``)`\
`#> gender_infer: 2 names are written twice on a paper; each counts once`\
`#> gender_infer: 5,357 of 6,818 authors assigned (78.6%), 8,372 of 10,415 authorships (80.4%); threshold 0.7; not assigned:     3 a group, not a person,    74 below the threshold,    99 initials only, 1,285 not in the name list`\
`` #> gender_infer: `gender` has one entry per author, in the order of the authors ``\
`women_70`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered_70``)`\
`#> gender_authorship: 2 names are written twice on a paper; each counts once`\
`positions_70`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women_70``, table ``=`` ``"positions"``)`\
`positions_70`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 10,415 | 8,372 | 80.38 | 5,925 | 2,447 | 70.77 | 74.47 |
| first | 2,078 | 1,653 | 79.55 | 1,239 | 414 | 74.95 |  |
| last | 2,078 | 1,698 | 81.71 | 1,233 | 465 | 72.61 |  |
| middle | 4,927 | 3,933 | 79.83 | 2,600 | 1,333 | 66.11 |  |
| sole | 1,332 | 1,088 | 81.68 | 853 | 235 | 78.40 |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women_70``)`

![](gender_files/figure-html/threshold-plot-1.png)

At 0.70, 80.4% of the authorships are assigned: the names below the
threshold fall from 362 to 74, and the 1,285 names not in the list stay
out. The share of women is 70.8% of the assigned authorships, 74.95% of
first authors and 72.6% of last authors, within one point of the shares
at 0.95 in the section on women in authorship, with the places in the
same order. A lower threshold does not reach the names the list does not
hold.

### Known genders

`known` takes a table with the columns `author` and `gender` for the
authors whose gender you have settled yourself, from their own pages or
by asking them. These authors are not looked up, and their gender
overrules every other source. The table of `output = "authors"` is the
place to start: write it to a file, fill in the authors that matter
(here, the unassigned near its top), and read it back. The chapter
settles nobody’s gender, so the call is shown and not run.

\
`settled`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``"settled.csv"``)``                 ``# columns: author, gender ("female" or "male")`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, known ``=`` ``settled``)`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, method ``=`` ``NULL``, known ``=`` ``settled``)``   ``# the settled authors alone`

### Language model

`method = "ai"` asks a language model, which is given the whole name and
answers female, male or unknown with a confidence. With
`c("names", "ai")` the model is asked only about the authors the list
left unassigned. A model’s confidence is not a measured probability.

The model here is Gemini Nano, the model built into Chrome, which runs
on the computer: no name is sent anywhere. The package cannot call a
model inside the browser, so its answers for the 1,647 names the list
did not assign were made in Chrome, with the instruction
[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
gives every model, and written to the package’s cache of answers under
the name `"gemini-nano"`. The call reads them from the cache and sends
nothing. Nano’s confidence is coarse, 0.90 or 0.95 for most names, so
the threshold is 0.90, which applies to the list as well.

\
`gendered_nano`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"names"``, ``"ai"``)``, model ``=`` ``"gemini-nano"``, threshold ``=`` ``0.90``)`\
`#> gender_infer: 2 names are written twice on a paper; each counts once`\
`#> gender_infer: 1,523 of 1,523 names were answered by gemini-nano before and are read from the cache`\
`#> gender_infer: 6,414 of 6,818 authors assigned (94.1%), 9,898 of 10,415 authorships (95.0%); threshold 0.9; not assigned:   3 a group, not a person, 253 below the threshold,  99 initials only,  49 not assigned by the model`\
`` #> gender_infer: `gender` has one entry per author, in the order of the authors ``\
`names_nano`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"names"``, ``"ai"``)``, model ``=`` ``"gemini-nano"``, threshold ``=`` ``0.90``,`\
`                           output ``=`` ``"authors"``)`\
`#> gender_infer: 2 names are written twice on a paper; each counts once`\
`#> gender_infer: 1,523 of 1,523 names were answered by gemini-nano before and are read from the cache`\
`#> gender_infer: 6,414 of 6,818 authors assigned (94.1%), 9,898 of 10,415 authorships (95.0%); threshold 0.9; not assigned:   3 a group, not a person, 253 below the threshold,  99 initials only,  49 not assigned by the model`\
[`head`](https://rdrr.io/r/utils/head.html)`(``names_nano``, ``20``)`\
`#>                         author papers     given gender probability source reason`\
`#> 1              Johanna Kantola     40   JOHANNA female       0.997  names   <NA>`\
`#> 2                 Anna Elomaki     31      ANNA female       0.997  names   <NA>`\
`#> 3           Ann-Zofie Duvander     28 ANN-ZOFIE female       0.900     ai   <NA>`\
`#> 4                   Birte Siim     25     BIRTE female       0.950     ai   <NA>`\
`#> 5                  Mari Teigen     24      MARI female       1.000  names   <NA>`\
`#> 6  Evanthia Kalpazidou Schmidt     20  EVANTHIA female       1.000  names   <NA>`\
`#> 7                Berit Brandth     19     BERIT female       1.000  names   <NA>`\
`#> 8               Hanna Ylostalo     19     HANNA female       0.997  names   <NA>`\
`#> 9                 Petra Ahrens     18     PETRA female       0.998  names   <NA>`\
`#> 10              Lena Wangnerud     17      LENA female       0.998  names   <NA>`\
`#> 11                   Ann Ohman     16       ANN female       0.997  names   <NA>`\
`#> 12      Lise Rolandsen Agustin     16      LISE female       1.000  names   <NA>`\
`#> 13              Malin Ronnblom     16     MALIN female       0.900     ai   <NA>`\
`#> 14            Anette Borchorst     14    ANETTE female       1.000  names   <NA>`\
`#> 15      Oystein Gullvag Holter     14   OYSTEIN   male       0.900     ai   <NA>`\
`#> 16              Drude Dahlerup     13     DRUDE female       0.900     ai   <NA>`\
`#> 17             Elin Bjarnegard     13      ELIN female       0.976  names   <NA>`\
`#> 18                 Elin Kvande     13      ELIN female       0.976  names   <NA>`\
`#> 19               Maria Jansson     13     MARIA female       0.993  names   <NA>`\
`#> 20     Paula Koskinen Sandberg     13     PAULA female       0.997  names   <NA>`

Of the 6,818 authors, 6,414 are now assigned (94.1%), holding 95.0% of
the authorships: 1,221 by the model, the rest by the list. The five
unassigned among the twenty most active authors are all assigned,
Øystein Gullvåg Holter as a man and the four others as women. Before it
was used, Nano was given 400 authors the list had assigned: it answered
397 of them and agreed with the list on 392 (98.7%). Of the five it gave
the other gender, two are names the list reads wrong for their country,
an Estonian and a Turkish woman’s name.

\
`women_nano`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered_nano``)`\
`#> gender_authorship: 2 names are written twice on a paper; each counts once`\
`positions_nano`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women_nano``, table ``=`` ``"positions"``)`\
`positions_nano`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 10,415 | 9,898 | 95.04 | 6,975 | 2,923 | 70.47 | 74.50 |
| first | 2,078 | 1,982 | 95.38 | 1,483 | 499 | 74.82 |  |
| last | 2,078 | 1,993 | 95.91 | 1,411 | 582 | 70.80 |  |
| middle | 4,927 | 4,634 | 94.05 | 3,063 | 1,571 | 66.10 |  |
| sole | 1,332 | 1,289 | 96.77 | 1,018 | 271 | 78.98 |  |

The share of women hardly moves: 70.5% of the assigned authorships,
74.8% of first authors and 70.8% of last authors, against 71.4%, 75.6%
and 73.1% from the list alone. What changes is how far the unassigned
can move it. With 517 authorships left unassigned instead of 2,472, the
share of women among all the authorships lies between 67.0% and 71.9%,
against 54.5% and 78.2% before.

## Counts of women and men

[`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)
counts the women, the men and the unassigned among the people, the
authorships and the papers they lead, says how the teams are made up,
and describes the papers led by each gender: their authors, the share of
women among the other authors, and their citations. The citations, here
and in the rest of the chapter, are raw counts as the data gives them.

\
`described`` ``<-`` `[`gender_descriptives`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)`(``gendered``)`\
`#> gender_descriptives: 2 names are written twice on a paper; each counts once`\
`#> gender_descriptives: 6,818 authors (3,436 women, 1,633 men, 1,749 unassigned); 3,410 papers, led by their first author`\
`described`

**Women and men: 6,818 authors, 3,410 papers led by their first author**

| gender | authors | percent_authors | authorships | percent_authorships | papers_led | percent_papers_led | sole_papers |
|:---|---:|---:|---:|---:|---:|---:|---:|
| female | 3,436 | 50.40 | 5,675 | 54.49 | 2,021 | 59.27 | 819 |
| male | 1,633 | 23.95 | 2,268 | 21.78 | 589 | 17.27 | 201 |
| unassigned | 1,749 | 25.65 | 2,472 | 23.73 | 800 | 23.46 | 312 |

**teams**

| team                      | papers | percent |
|:--------------------------|-------:|--------:|
| sole woman                |    819 |   24.02 |
| sole man                  |    201 |    5.89 |
| sole, unassigned          |    312 |    9.15 |
| all women                 |    537 |   15.75 |
| all men                   |     71 |    2.08 |
| mixed                     |    367 |   10.76 |
| with an author unassigned |  1,103 |   32.35 |

**led**

| lead_gender | papers | authors_mean | authors_mean_low | authors_mean_high | authors_median | percent_sole | percent_women_others | percent_women_others_low | percent_women_others_high | citations_median | citations_mean | citations_mean_low | citations_mean_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 2,021 | 2.98 | 2.68 | 3.35 | 2 | 40.52 | 72.62 | 70.02 | 75.16 | 8 | 25.26 | 23.13 | 27.71 |
| male | 589 | 3.66 | 2.89 | 4.70 | 2 | 34.13 | 56.10 | 49.58 | 61.55 | 7 | 27.52 | 22.58 | 32.95 |
| unassigned | 800 | 2.79 | 2.40 | 3.35 | 2 | 39 | 70.16 | 66.53 | 73.68 | 8 | 30.76 | 24.55 | 39.70 |

**team_size**

| lead_gender | authors | papers | percent |
|:------------|:--------|-------:|--------:|
| female      | 1       |    819 |   40.52 |
| female      | 2       |    558 |   27.61 |
| female      | 3       |    279 |   13.81 |
| female      | 4-5     |    229 |   11.33 |
| female      | 6-10    |     87 |    4.30 |
| female      | 11+     |     49 |    2.42 |
| male        | 1       |    201 |   34.13 |
| male        | 2       |    161 |   27.33 |
| male        | 3       |    100 |   16.98 |
| male        | 4-5     |     73 |   12.39 |
| male        | 6-10    |     39 |    6.62 |
| male        | 11+     |     15 |    2.55 |
| unassigned  | 1       |    312 |      39 |
| unassigned  | 2       |    210 |   26.25 |
| unassigned  | 3       |    119 |   14.88 |
| unassigned  | 4-5     |    107 |   13.38 |
| unassigned  | 6-10    |     41 |    5.12 |
| unassigned  | 11+     |     11 |    1.38 |

**productivity**

| gender     | papers | authors | percent |
|:-----------|:-------|--------:|--------:|
| female     | 1      |   2,551 |   74.24 |
| female     | 2      |     408 |   11.87 |
| female     | 3-5    |     369 |   10.74 |
| female     | 6-10   |      83 |    2.42 |
| female     | 11+    |      25 |   0.728 |
| male       | 1      |   1,302 |   79.73 |
| male       | 2      |     178 |   10.90 |
| male       | 3-5    |     131 |    8.02 |
| male       | 6-10   |      21 |    1.29 |
| male       | 11+    |       1 |  0.0612 |
| unassigned | 1      |   1,397 |   79.87 |
| unassigned | 2      |     201 |   11.49 |
| unassigned | 3-5    |     126 |    7.20 |
| unassigned | 6-10   |      20 |    1.14 |
| unassigned | 11+    |       5 |   0.286 |

Among the assigned, two people in three are women. Women lead (as first
author) 2,021 of the 3,410 papers and men 589, and women write 819
papers alone against 201 by men.

\
`teams`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"teams"``)`\
`teams`

| team                      | papers | percent |
|:--------------------------|-------:|--------:|
| sole woman                |    819 |   24.02 |
| sole man                  |    201 |    5.89 |
| sole, unassigned          |    312 |    9.15 |
| all women                 |    537 |   15.75 |
| all men                   |     71 |    2.08 |
| mixed                     |    367 |   10.76 |
| with an author unassigned |  1,103 |   32.35 |

Of the 975 papers with two authors or more, every one assigned, 537 are
written by women alone and 71 by men alone. A third of all papers
(1,103) cannot be classed, because an author is unassigned.

\
`led`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"led"``)`\
`led`

| lead_gender | papers | authors_mean | authors_mean_low | authors_mean_high | authors_median | percent_sole | percent_women_others | percent_women_others_low | percent_women_others_high | citations_median | citations_mean | citations_mean_low | citations_mean_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 2,021 | 2.98 | 2.68 | 3.35 | 2 | 40.52 | 72.62 | 70.02 | 75.16 | 8 | 25.26 | 23.13 | 27.71 |
| male | 589 | 3.66 | 2.89 | 4.70 | 2 | 34.13 | 56.10 | 49.58 | 61.55 | 7 | 27.52 | 22.58 | 32.95 |
| unassigned | 800 | 2.79 | 2.40 | 3.35 | 2 | 39 | 70.16 | 66.53 | 73.68 | 8 | 30.76 | 24.55 | 39.70 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](gender_files/figure-html/descriptives-plot-1.png)![](gender_files/figure-html/descriptives-plot-2.png)![](gender_files/figure-html/descriptives-plot-3.png)![](gender_files/figure-html/descriptives-plot-4.png)

The first figure sets the papers led by women beside those led by men,
each mean with its 95% bootstrap interval. Papers led by men have more
authors on average, 3.66 (2.89 to 4.70) against 2.98 (2.68 to 3.35), but
the intervals overlap and the median is two for both. Women write alone
more often, 40.5% of the papers they lead against 34.1%. Under a woman
as first author 72.6% of the other authors are women (70.0 to 75.2),
under a man 56.1% (49.6 to 61.6): the intervals do not meet, and the
section on homophily tests this against chance. Papers led by men have
27.5 citations on average against 25.3, but the intervals overlap and
the medians are 7 and 8: no difference in citation is shown.

The other figures are the distributions behind the means. Papers led by
men are slightly larger (9.2% have six authors or more, against 6.7%).
Most authors write one paper in the corpus, 74.2% of the women and 79.7%
of the men; 3.1% of the women write six or more, against 1.4% of the
men.

`lead = "last"` reads the last author as the one who leads, the place a
senior author often takes.

\
`described_last`` ``<-`` `[`gender_descriptives`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)`(``gendered``, lead ``=`` ``"last"``)`\
`#> gender_descriptives: 2 names are written twice on a paper; each counts once`\
`#> gender_descriptives: 6,818 authors (3,436 women, 1,633 men, 1,749 unassigned); 3,410 papers, led by their last author`\
`led_last`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described_last``, table ``=`` ``"led"``)`\
`led_last`

| lead_gender | papers | authors_mean | authors_mean_low | authors_mean_high | authors_median | percent_sole | percent_women_others | percent_women_others_low | percent_women_others_high | citations_median | citations_mean | citations_mean_low | citations_mean_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 1,993 | 3.06 | 2.69 | 3.53 | 2 | 41.09 | 75.49 | 73.20 | 77.64 | 9 | 25.53 | 23.36 | 28.14 |
| male | 633 | 3.28 | 2.81 | 4.00 | 2 | 31.75 | 56.90 | 53.43 | 60.40 | 8 | 33.21 | 26.13 | 43.33 |
| unassigned | 784 | 2.85 | 2.54 | 3.23 | 2 | 39.80 | 62.85 | 57.29 | 68.55 | 7 | 25.46 | 21.45 | 29.53 |

The difference is the same: under a woman as last author, 75.5% of the
other authors are women (73.2 to 77.6), under a man 56.9% (53.4 to
60.4).

## Women in authorship

The share of women is the number of authorships assigned to women over
those assigned a gender, $`w = W/(W + M)`$: over all the authorships,
and by place on the byline, for the first, last and middle authors of
papers with two authors or more and for sole authors. An authorship is a
name on a byline, so an author of three papers counts three times. The
fractional share gives every paper the same weight.

\
`women`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered``)`\
`#> gender_authorship: 2 names are written twice on a paper; each counts once`\
`positions`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"positions"``)`\
`positions`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 10,415 | 7,943 | 76.27 | 5,675 | 2,268 | 71.45 | 75.34 |
| first | 2,078 | 1,590 | 76.52 | 1,202 | 388 | 75.60 |  |
| last | 2,078 | 1,606 | 77.29 | 1,174 | 432 | 73.10 |  |
| middle | 4,927 | 3,727 | 75.64 | 2,480 | 1,247 | 66.54 |  |
| sole | 1,332 | 1,020 | 76.58 | 819 | 201 | 80.29 |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women``)`

![](gender_files/figure-html/women-plot-1.png)

Women hold 71.4% of the assigned authorships (75.3% when every paper
counts once) and the majority at every place, from 66.5% of the middle
authors to 80.3% of the sole authors. About a quarter of the names at
every place are unassigned.

The bounds of these shares follow from the counts. Of the 10,415
authorships, 10,415 − 7,943 = 2,472 are unassigned. If all of them are
men, women hold 5,675 / 10,415 = 54.5% of the authorships; if all are
women, (5,675 + 2,472) / 10,415 = 78.2%. 71.4% is the share only if the
unassigned are like the assigned. Even the lower bound is above one
half: if the assigned are read right, women hold most of the authorships
of this research whatever the unassigned are. Among the 2,078 first
authors, 488 are unassigned, and the share of women lies between 1,202 /
2,078 = 57.8% and (1,202 + 488) / 2,078 = 81.3%; among the 2,078 last
authors, 472 are unassigned, and it lies between 1,174 / 2,078 = 56.5%
and (1,174 + 472) / 2,078 = 79.2%. Among the assigned, women are first
authors a little more often than last authors (75.6% against 73.1%), but
the two ranges overlap almost wholly.

By year:

\
`women_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"years"``)`\
`women_years`

| year | authorships | assigned | percent_assigned | women | men | percent_women |
|-----:|------------:|---------:|-----------------:|------:|----:|--------------:|
| 1965 |           1 |        1 |              100 |     0 |   1 |             0 |
| 1972 |           3 |        2 |            66.67 |     2 |   0 |           100 |
| 1976 |           1 |        1 |              100 |     0 |   1 |             0 |
| 1978 |           1 |        1 |              100 |     1 |   0 |           100 |
| 1982 |           2 |        1 |               50 |     1 |   0 |           100 |
| 1983 |           1 |        1 |              100 |     1 |   0 |           100 |
| 1984 |           1 |        0 |                0 |     0 |   0 |               |
| 1985 |           2 |        1 |               50 |     1 |   0 |           100 |
| 1986 |           2 |        2 |              100 |     1 |   1 |            50 |
| 1987 |           2 |        2 |              100 |     2 |   0 |           100 |
| 1988 |           1 |        0 |                0 |     0 |   0 |               |
| 1989 |           4 |        2 |               50 |     1 |   1 |            50 |
| 1990 |           4 |        3 |               75 |     3 |   0 |           100 |
| 1991 |          11 |        7 |            63.64 |     5 |   2 |         71.43 |
| 1992 |           1 |        1 |              100 |     1 |   0 |           100 |
| 1993 |           3 |        2 |            66.67 |     0 |   2 |             0 |
| 1994 |           6 |        5 |            83.33 |     5 |   0 |           100 |
| 1995 |           3 |        1 |            33.33 |     1 |   0 |           100 |
| 1996 |          16 |       10 |            62.50 |    10 |   0 |           100 |
| 1997 |           6 |        6 |              100 |     4 |   2 |         66.67 |
| 1998 |          13 |       10 |            76.92 |     9 |   1 |            90 |
| 1999 |          10 |        7 |               70 |     5 |   2 |         71.43 |
| 2000 |          17 |        9 |            52.94 |     6 |   3 |         66.67 |
| 2001 |          17 |       11 |            64.71 |     6 |   5 |         54.55 |
| 2002 |          25 |       19 |               76 |    15 |   4 |         78.95 |
| 2003 |          30 |       23 |            76.67 |    17 |   6 |         73.91 |
| 2004 |          23 |       18 |            78.26 |    11 |   7 |         61.11 |
| 2005 |          52 |       42 |            80.77 |    30 |  12 |         71.43 |
| 2006 |          64 |       50 |            78.12 |    38 |  12 |            76 |
| 2007 |          97 |       72 |            74.23 |    60 |  12 |         83.33 |
| 2008 |          61 |       43 |            70.49 |    30 |  13 |         69.77 |
| 2009 |         120 |       92 |            76.67 |    71 |  21 |         77.17 |
| 2010 |         109 |       83 |            76.15 |    63 |  20 |         75.90 |
| 2011 |         205 |      156 |            76.10 |   116 |  40 |         74.36 |
| 2012 |         202 |      147 |            72.77 |   110 |  37 |         74.83 |
| 2013 |         206 |      149 |            72.33 |   107 |  42 |         71.81 |
| 2014 |         226 |      170 |            75.22 |   116 |  54 |         68.24 |
| 2015 |         268 |      207 |            77.24 |   152 |  55 |         73.43 |
| 2016 |         327 |      247 |            75.54 |   184 |  63 |         74.49 |
| 2017 |         485 |      374 |            77.11 |   272 | 102 |         72.73 |
| 2018 |         405 |      314 |            77.53 |   218 |  96 |         69.43 |
| 2019 |         545 |      412 |            75.60 |   296 | 116 |         71.84 |
| 2020 |         860 |      664 |            77.21 |   451 | 213 |         67.92 |
| 2021 |         858 |      675 |            78.67 |   494 | 181 |         73.19 |
| 2022 |       1,056 |      787 |            74.53 |   562 | 225 |         71.41 |
| 2023 |       1,093 |      851 |            77.86 |   569 | 282 |         66.86 |
| 2024 |       1,298 |      985 |            75.89 |   717 | 268 |         72.79 |
| 2025 |         779 |      585 |            75.10 |   407 | 178 |         69.57 |
| 2026 |         891 |      691 |            77.55 |   503 | 188 |         72.79 |

The corpus is thin before the 2000s: no year before 2002 has 20
authorships, and the share of women in those years moves between 0% and
100%. From 2005 on every year has more than 40 authorships with a
gender, the share of women lies between 66.9% (2023) and 83.3% (2007),
and the share assigned between 70.5% (2008) and 80.8% (2005). The years
are drawn with their intervals in the section on the share of women by
year.

## Authorship by gender

The measures are those of the chapters
[Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.md)
(turnover, newcomers, survival) and [The authors of a
field](https://pak.dynasite.org/scientometrics/articles/authors.md)
(places on the byline, h-index); here they are read by gender. With
`gender = "compared"` each analysis sets women, men and the unassigned
side by side in a further table, `"gender"`, and
`plot(x, type = "gender")` draws the comparison. With
`gender = "female"` or `"male"` the analysis is that of the authors of
one gender. The unassigned are kept as a group of their own, so that
what they would change can be seen. None of these comparisons has an
interval or a test: they describe the authors of this corpus.

### Byline positions

\
`positions_compared`` ``<-`` `[`author_positions`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)`(``gendered``, gender ``=`` ``"compared"``)`\
`#> author_positions: 2 names are written twice on a paper; each counts once`\
`positions_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``positions_compared``, table ``=`` ``"gender"``)`\
`positions_by_gender`

| gender | authors | papers | papers_per_author | median_papers | credit_per_author | percent_sole | percent_first | percent_last | percent_middle | percent_lead |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 3,436 | 5,675 | 1.65 | 1 | 0.583 | 14.43 | 24.75 | 24.18 | 51.07 | 38.50 |
| male | 1,633 | 2,268 | 1.39 | 1 | 0.375 | 8.86 | 18.77 | 20.90 | 60.33 | 28.66 |
| unassigned | 1,749 | 2,472 | 1.41 | 1 | 0.455 | 12.62 | 22.59 | 21.85 | 55.56 | 33.39 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``positions_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/positions-plot-1.png)

Women write alone more often than men (14.4% of their authorships
against 8.9%) and lead more often (38.5% of the women led a paper at
least once, against 28.7% of the men). Men are more often in the middle
of a byline (60.3% of their authorships against 51.1%). The unassigned
lie between the two groups on every column.

### h-index and citations

\
`hindex_compared`` ``<-`` `[`author_hindex`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)`(``gendered``, gender ``=`` ``"compared"``)`\
`hindex_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``hindex_compared``, table ``=`` ``"gender"``)`\
`hindex_by_gender`

| gender | authors | papers_per_author | citations_per_author | citations_per_paper | mean_h_index | median_h_index | mean_h_frac | median_h_frac |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 3,436 | 1.65 | 61.78 | 37.41 | 1.31 | 1 | 0.859 | 1 |
| male | 1,633 | 1.39 | 71.23 | 51.29 | 1.15 | 1 | 0.723 | 1 |
| unassigned | 1,749 | 1.41 | 59.61 | 42.18 | 1.16 | 1 | 0.747 | 1 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``hindex_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/hindex-plot-1.png)

Women have more papers each (1.65 against 1.39) and a higher mean
h-index (1.31 against 1.15); the median h-index is 1 in every group,
because most authors have one paper here. A paper has 37.4 citations on
average among the papers of women and 51.3 among those of men; means of
citations move with a few highly cited papers.

### Turnover

Because the years before 2000 hold only a few authors each, this
analysis and the next read the years 2000 to 2026
(`span = c(2000, 2026)`); an author whose only earlier paper is from
before 2000 is then counted as new in 2000 or after. With
`gender = "female"` the table is that of the women:

\
`turnover_women`` ``<-`` `[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"female"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`\
`#> author_turnover: 2 names are written twice on a paper; each counts once`\
`#> author_turnover: 2000, 2026: too close to the ends of the data to tell the classes apart; they are NA`\
`turnover_women`

**Turnover of authors, 2000 to 2026**

| year | authors | newcomers | transients | terminators | continuants | percent_newcomers | percent_transients | percent_terminators | percent_continuants |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2000 | 6 |  |  |  |  |  |  |  |  |
| 2001 | 6 | 5 | 1 | 0 | 0 | 83.33 | 16.67 | 0 | 0 |
| 2002 | 13 | 6 | 7 | 0 | 0 | 46.15 | 53.85 | 0 | 0 |
| 2003 | 16 | 9 | 6 | 0 | 1 | 56.25 | 37.50 | 0 | 6.25 |
| 2004 | 11 | 7 | 3 | 0 | 1 | 63.64 | 27.27 | 0 | 9.09 |
| 2005 | 27 | 13 | 13 | 0 | 1 | 48.15 | 48.15 | 0 | 3.70 |
| 2006 | 35 | 11 | 23 | 0 | 1 | 31.43 | 65.71 | 0 | 2.86 |
| 2007 | 56 | 17 | 32 | 3 | 4 | 30.36 | 57.14 | 5.36 | 7.14 |
| 2008 | 28 | 5 | 14 | 4 | 5 | 17.86 | 50 | 14.29 | 17.86 |
| 2009 | 66 | 17 | 24 | 7 | 18 | 25.76 | 36.36 | 10.61 | 27.27 |
| 2010 | 60 | 23 | 24 | 4 | 9 | 38.33 | 40 | 6.67 | 15 |
| 2011 | 106 | 34 | 53 | 4 | 15 | 32.08 | 50 | 3.77 | 14.15 |
| 2012 | 88 | 21 | 42 | 9 | 16 | 23.86 | 47.73 | 10.23 | 18.18 |
| 2013 | 100 | 34 | 33 | 9 | 24 | 34 | 33 | 9 | 24 |
| 2014 | 106 | 30 | 37 | 9 | 30 | 28.30 | 34.91 | 8.49 | 28.30 |
| 2015 | 140 | 29 | 66 | 15 | 30 | 20.71 | 47.14 | 10.71 | 21.43 |
| 2016 | 160 | 31 | 62 | 22 | 45 | 19.38 | 38.75 | 13.75 | 28.12 |
| 2017 | 229 | 41 | 117 | 27 | 44 | 17.90 | 51.09 | 11.79 | 19.21 |
| 2018 | 199 | 33 | 117 | 18 | 31 | 16.58 | 58.79 | 9.05 | 15.58 |
| 2019 | 238 | 30 | 129 | 26 | 53 | 12.61 | 54.20 | 10.92 | 22.27 |
| 2020 | 385 | 131 | 179 | 35 | 40 | 34.03 | 46.49 | 9.09 | 10.39 |
| 2021 | 427 | 90 | 189 | 42 | 106 | 21.08 | 44.26 | 9.84 | 24.82 |
| 2022 | 524 | 41 | 302 | 37 | 144 | 7.82 | 57.63 | 7.06 | 27.48 |
| 2023 | 536 | 79 | 287 | 101 | 69 | 14.74 | 53.54 | 18.84 | 12.87 |
| 2024 | 615 | 26 | 324 | 147 | 118 | 4.23 | 52.68 | 23.90 | 19.19 |
| 2025 | 371 | 20 | 245 | 86 | 20 | 5.39 | 66.04 | 23.18 | 5.39 |
| 2026 | 472 |  |  |  |  |  |  |  |  |

`ticks = 5` labels the year axis of the comparison every five years.

\
`turnover_compared`` ``<-`` `[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"compared"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`\
`#> author_turnover: 2 names are written twice on a paper; each counts once`\
`#> author_turnover: 2000, 2026: too close to the ends of the data to tell the classes apart; they are NA`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover_compared``, type ``=`` ``"gender"``, ticks ``=`` ``5``)`

![](gender_files/figure-html/turnover-plot-1.png)

Among the women, transients are the largest class in every year from
2009 to 2025 but 2013: between 34.9% (2014) and 66.0% (2025) of the
women of a year publish in this corpus in that year only. In the figure
the share of transients is higher among the men than among the women in
every year from 2009 to 2025, and the share of continuants is higher
among the women in most years: more of the women who write on gender
equality come back to it. The end of the data shapes the last years in
every group alike: among the women newcomers fall to 4.23% in 2024 and
terminators rise to 23.90%.

### Newcomers

The table of the three groups has 81 rows, and `n = "all"` prints every
one.

\
`joiners_compared`` ``<-`` `[`authorship_joiners`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)`(``gendered``, gender ``=`` ``"compared"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``, n ``=`` ``"all"``)`\
`#> author_joiners: 2 names are written twice on a paper; each counts once`\
`#> author_joiners: 2000 serves as history only; its measures are NA`\
`joiners_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``joiners_compared``, table ``=`` ``"gender"``)`\
`joiners_by_gender`

| gender     | year | authorships | newcomers | percent_newcomers |
|:-----------|-----:|------------:|----------:|------------------:|
| female     | 2000 |           6 |           |                   |
| female     | 2001 |           6 |         6 |               100 |
| female     | 2002 |          15 |        15 |               100 |
| female     | 2003 |          17 |        16 |             94.12 |
| female     | 2004 |          11 |        10 |             90.91 |
| female     | 2005 |          30 |        28 |             93.33 |
| female     | 2006 |          38 |        37 |             97.37 |
| female     | 2007 |          60 |        52 |             86.67 |
| female     | 2008 |          30 |        21 |                70 |
| female     | 2009 |          71 |        42 |             59.15 |
| female     | 2010 |          63 |        50 |             79.37 |
| female     | 2011 |         116 |        92 |             79.31 |
| female     | 2012 |         110 |        72 |             65.45 |
| female     | 2013 |         107 |        70 |             65.42 |
| female     | 2014 |         116 |        69 |             59.48 |
| female     | 2015 |         152 |        99 |             65.13 |
| female     | 2016 |         184 |       105 |             57.07 |
| female     | 2017 |         272 |       178 |             65.44 |
| female     | 2018 |         218 |       157 |             72.02 |
| female     | 2019 |         296 |       174 |             58.78 |
| female     | 2020 |         451 |       341 |             75.61 |
| female     | 2021 |         494 |       301 |             60.93 |
| female     | 2022 |         562 |       352 |             62.63 |
| female     | 2023 |         569 |       378 |             66.43 |
| female     | 2024 |         717 |       368 |             51.32 |
| female     | 2025 |         407 |       287 |             70.52 |
| female     | 2026 |         503 |       296 |             58.85 |
| male       | 2000 |           3 |           |                   |
| male       | 2001 |           5 |         5 |               100 |
| male       | 2002 |           4 |         4 |               100 |
| male       | 2003 |           6 |         6 |               100 |
| male       | 2004 |           7 |         7 |               100 |
| male       | 2005 |          12 |        12 |               100 |
| male       | 2006 |          12 |        10 |             83.33 |
| male       | 2007 |          12 |        11 |             91.67 |
| male       | 2008 |          13 |         8 |             61.54 |
| male       | 2009 |          21 |        18 |             85.71 |
| male       | 2010 |          20 |        19 |                95 |
| male       | 2011 |          40 |        25 |             62.50 |
| male       | 2012 |          37 |        27 |             72.97 |
| male       | 2013 |          42 |        38 |             90.48 |
| male       | 2014 |          54 |        42 |             77.78 |
| male       | 2015 |          55 |        45 |             81.82 |
| male       | 2016 |          63 |        49 |             77.78 |
| male       | 2017 |         102 |        82 |             80.39 |
| male       | 2018 |          96 |        79 |             82.29 |
| male       | 2019 |         116 |        78 |             67.24 |
| male       | 2020 |         213 |       186 |             87.32 |
| male       | 2021 |         181 |       136 |             75.14 |
| male       | 2022 |         225 |       156 |             69.33 |
| male       | 2023 |         282 |       219 |             77.66 |
| male       | 2024 |         268 |       164 |             61.19 |
| male       | 2025 |         178 |       141 |             79.21 |
| male       | 2026 |         188 |       121 |             64.36 |
| unassigned | 2000 |           8 |           |                   |
| unassigned | 2001 |           6 |         6 |               100 |
| unassigned | 2002 |           6 |         6 |               100 |
| unassigned | 2003 |           7 |         7 |               100 |
| unassigned | 2004 |           5 |         5 |               100 |
| unassigned | 2005 |          10 |         8 |                80 |
| unassigned | 2006 |          14 |        14 |               100 |
| unassigned | 2007 |          25 |        22 |                88 |
| unassigned | 2008 |          18 |        12 |             66.67 |
| unassigned | 2009 |          28 |        24 |             85.71 |
| unassigned | 2010 |          26 |        22 |             84.62 |
| unassigned | 2011 |          49 |        35 |             71.43 |
| unassigned | 2012 |          55 |        47 |             85.45 |
| unassigned | 2013 |          57 |        40 |             70.18 |
| unassigned | 2014 |          56 |        37 |             66.07 |
| unassigned | 2015 |          61 |        46 |             75.41 |
| unassigned | 2016 |          80 |        48 |                60 |
| unassigned | 2017 |         111 |        79 |             71.17 |
| unassigned | 2018 |          91 |        71 |             78.02 |
| unassigned | 2019 |         133 |        88 |             66.17 |
| unassigned | 2020 |         196 |       155 |             79.08 |
| unassigned | 2021 |         183 |       125 |             68.31 |
| unassigned | 2022 |         269 |       196 |             72.86 |
| unassigned | 2023 |         242 |       176 |             72.73 |
| unassigned | 2024 |         313 |       208 |             66.45 |
| unassigned | 2025 |         194 |       162 |             83.51 |
| unassigned | 2026 |         200 |       130 |                65 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners_compared``, type ``=`` ``"gender"``, ticks ``=`` ``5``)`

![](gender_files/figure-html/joiners-plot-1.png)

From 2001 to 2007 at least 80% of the authorships of every group are
newcomers’, in part because of the short history the span leaves. From
2009 on, the share of newcomers among the authorships of women lies
between 51.32% (2024) and 79.37% (2010), and among those of men between
61.19% (2024) and 95% (2010). It is lower for women than for men in 17
of those 18 years, 2011 being the exception: more of the authorships of
women are of people who had written in this corpus before. The men’s
yearly counts are small until the mid-2010s (20 to 63 authorships a year
from 2009 to 2016).

### Leavers

The cohorts of every year are pooled within each group.

\
`survival_compared`` ``<-`` `[`authorship_survival`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)`(``gendered``, gender ``=`` ``"compared"``)`\
`#> author_survival: 2 names are written twice on a paper; each counts once`\
`#> author_survival: 1 papers without a year are left out`\
`#> author_survival: a last paper in 2024 or later is not an exit (buffer = 3); 2,422 of 6,817 authors are still active`\
`survival_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_compared``, table ``=`` ``"gender"``)`\
`survival_by_gender`

| gender | authors | percent_transients | percent_lead | followed | exited | active | median_years | median_lower | median_upper |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 3,436 | 74.24 | 38.50 | 3,436 | 2,162 | 1,274 | 1 | 1 | 1 |
| male | 1,633 | 79.73 | 28.66 | 1,633 | 1,097 | 536 | 1 | 1 | 1 |
| unassigned | 1,748 | 79.86 | 33.41 | 1,748 | 1,136 | 612 | 1 | 1 | 1 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/survival-plot-1.png)

The unassigned count 1,748 here, one fewer than above, because the paper
without a year is left out. The median author of each group publishes
for one year. As the message says, 2,422 of the 6,817 authors have a
paper in 2024 or later and count as still active. In the figure the
curve of the women lies above that of the men at every year where both
are drawn: in this corpus women go on publishing on the subject for
longer. The right ends of the curves rest on the few authors of the
first years of the data and are not read.

## Share of women by year

[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
with `detailed = TRUE` follows the share of women among the authorships
with a gender, among the first authors and among the last authors of
multi-authored papers, year by year. Each yearly share has a score
interval for a proportion. Each series is tested for a monotonic trend
with a rank test, the change a year is the median of the slopes between
all pairs of years, and the test is repeated with a correction for the
dependence between years. The correction needs every year between the
first and the last; each year from 2000 to 2026 has papers.

\
`gender_trends`` ``<-`` `[`authorship_trends`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)`(``gendered``, detailed ``=`` ``TRUE``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`\
`#> author_status: 2 names are written twice on a paper; each counts once`\
`women_trend`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"status"``, measure ``=`` ``"gender"``)`\
`women_trend`

| section | set | indicator | label | kind | years | first_year | last_year | first | last | slope | slope_low | slope_high | intercept | tau | p_value | exact | serial_ratio | serial_p | trend | holds | source |
|:---|:---|:---|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|---:|:---|:---|:---|
| Gender | detailed | women | Women, percent of the authorships with a gender | share | 27 | 2000 | 2026 | 66.67 | 72.79 | -0.145 | -0.342 | 0.135 | 364.09 | -0.134 | 0.341 | yes | 1 | 0.338 | no trend shown |  | Lariviere et al. (2013); West et al. (2013) |
| Gender | detailed | women_first | Women, percent of the first authors with a gender | share | 27 | 2000 | 2026 | 50 | 70.87 | 0.294 | -0.0893 | 0.768 | -518.51 | 0.184 | 0.189 | no | 1 | 0.189 | no trend shown |  | Lariviere et al. (2013); West et al. (2013) |
| Gender | detailed | women_last | Women, percent of the last authors with a gender | share | 27 | 2000 | 2026 | 100 | 72.22 | -0.0337 | -0.464 | 0.303 | 140.44 | -0.0258 | 0.867 | no | 1 | 0.867 | no trend shown |  | Lariviere et al. (2013); West et al. (2013) |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``, ticks ``=`` ``5``)`

![](gender_files/figure-html/trends-plot-1.png)

No series shows a trend. The share of women among all the authorships
with a gender changes by −0.145 points a year (95% interval −0.342 to
0.135, p = 0.341), among first authors by 0.294 (−0.0893 to 0.768, p =
0.189), and among last authors p = 0.867. The column `holds` is empty
because there is no trend for the correction to confirm. The first
values are those of 2000, a year with a handful of authors; the figure
shows the share at about three women in four from the mid-2000s on, with
intervals that narrow as the yearly counts grow. The p-values are not
adjusted for the three series.

`rolling = 3` draws over each series the mean of the three years centred
on each year; the yearly values stay in the figure, faint, and the table
and the test are those of the single years.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``, ticks ``=`` ``5``, rolling ``=`` ``3``)`

![](gender_files/figure-html/trends-rolling-plot-1.png)

The three-year mean removes most of the jumps of the early years. From
2006 on it stays between about 70% and 77% for all the authorships, with
first and last authors close to it: the series is flat, as the test
says.

## Homophily

[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
is experimental: the package marks it as under review, and its arguments
and results may change. It measures how much more often men write with
men, and women with women, than chance would have them. On a paper of
$`n`$ authors, $`m`$ of them men, the share of men among the co-authors
of a man is $`(m - 1)/(n - 1)`$ and among the co-authors of a woman
$`m/(n - 1)`$. Averaged over the papers,

``` math
p = \frac{1}{|P_M|} \sum_{i \in P_M} \frac{m_i - 1}{n_i - 1}, \qquad
q = \frac{1}{|P_W|} \sum_{i \in P_W} \frac{m_i}{n_i - 1}, \qquad
\alpha = p - q,
```

where $`P_M`$ is the set of papers with at least one man and $`P_W`$ the
set with at least one woman. Nobody is their own co-author, so
$`\alpha`$ is below 0 by chance on small teams. The measure is therefore
$`\alpha' = \alpha - \alpha_0`$, with $`\alpha_0`$ the median of
$`\alpha`$ over corpora in which the genders are shuffled; $`\alpha'`$
above 0 is homophily. The same is computed for the first and for the
last authors. The shuffles run within each venue and year, so that a
venue or a year with more women does not pass for homophily. The p-value
is two-sided, $`(1 + b)/(1 + B)`$ for $`b`$ of $`B`$ shuffles at least
as far from the centre of the null as the data, and is not adjusted for
the three rows. The intervals are percentiles over resamples of the
papers. A paper counts only when it has two authors or more and every
one of them has a gender.

There are two ways to shuffle. Place by place (`shuffle = "places"`, the
default), the genders are exchanged among the places on the bylines, so
one author on several papers can be a man on one and a woman on another.
Author by author (`shuffle = "authors"`), each author keeps one gender
on all their papers. Both are run with 1,000 shuffles and 1,000
resamples, the defaults, and seed 1; each call takes a few seconds on
this corpus.

\
`homophily_places`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"places"``, permutations ``=`` ``1000``,`\
`                                     bootstrap ``=`` ``1000``, seed ``=`` ``1``)`\
`#> gender_homophily: 2 names are written twice on a paper; each counts once`\
`#> gender_homophily: 975 of 3,410 papers with authors have two authors or more, each with a gender; 1,332 have one author and 1,103 an author without one`\
`#> gender_homophily: 727 of 975 papers (75%) are alone in their journal x year stratum, 178 more in strata of 2-3; a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can change), so for all authors it is the same in the data and the null`\
`` #> gender_homophily: 804 of 2,665 author places (30%) are of an author seen before; the shuffle is place by place, which reads the papers of one team as independent and can make the p-value too small. `shuffle = "authors"` keeps the gender of each author ``\
`homophily_places_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_places``, table ``=`` ``"homophily"``)`\
`homophily_places_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 975 | 0.265 | 0.301 | -0.0357 | -0.0855 | 0.0112 | -0.0542 | 0.0186 | 0.041 | 4.49e-04 | 0.0426 | 1,000 | 1,000 | 1,000 |
| first | 975 | 0.439 | 0.198 | 0.241 | 0.173 | 0.309 | 0.213 | 0.0278 | 0.0589 | -0.007 | 0.0673 | 1,000 | 1,000 | 1,000 |
| last | 975 | 0.414 | 0.186 | 0.228 | 0.166 | 0.283 | 0.212 | 0.015 | 0.294 | -0.0141 | 0.0485 | 1,000 | 1,000 | 1,000 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily_places``, case ``=`` ``"asis"``)`

![](gender_files/figure-html/homophily-places-plot-1.png)

\
`homophily_authors`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"authors"``, permutations ``=`` ``1000``,`\
`                                      bootstrap ``=`` ``1000``, seed ``=`` ``1``)`\
`#> gender_homophily: 2 names are written twice on a paper; each counts once`\
`#> gender_homophily: 975 of 3,410 papers with authors have two authors or more, each with a gender; 1,332 have one author and 1,103 an author without one`\
`#> gender_homophily: 727 of 975 papers (75%) are alone in their journal x year stratum, 178 more in strata of 2-3; a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can change), so for all authors it is the same in the data and the null`\
`homophily_authors_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_authors``, table ``=`` ``"homophily"``)`\
`homophily_authors_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 975 | 0.265 | 0.301 | -0.0357 | -0.0867 | 0.00966 | -0.0683 | 0.0326 | 0.0569 | 0.00825 | 0.0598 | 1,000 | 1,000 | 1,000 |
| first | 975 | 0.439 | 0.198 | 0.241 | 0.173 | 0.304 | 0.205 | 0.0366 | 0.158 | -5.24e-04 | 0.0815 | 1,000 | 1,000 | 1,000 |
| last | 975 | 0.414 | 0.186 | 0.228 | 0.166 | 0.284 | 0.199 | 0.0287 | 0.181 | -0.00755 | 0.0611 | 1,000 | 1,000 | 1,000 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily_authors``, case ``=`` ``"asis"``)`

![](gender_files/figure-html/homophily-authors-plot-1.png)

The messages come first. Of the 3,410 papers, 975 are measured: 1,332
have one author, and 1,103 have an author without a gender, so a paper
with more authors, or with an author the list does not know, is left out
more often. Of the 975, 727 (75%) are alone in their venue and year, and
178 more are in strata of two or three. The third message of the first
call is the reason for the second call: 804 of the 2,665 author places
(30%) are of an author seen before. Place by place, the papers of one
team are read as independent papers, and the p-value can be too small;
the shuffle by authors keeps what is true of the data, one gender for a
person on every paper, and is the one to trust when authors recur.

The co-authors of a man are on average 26.5% men ($`p`$ = 0.265) and
those of a woman 30.1% men ($`q`$ = 0.301), so $`\alpha`$ for all
authors is $`-0.0357`$. The median of the shuffles is lower, $`-0.0542`$
place by place and $`-0.0683`$ author by author, so $`\alpha'`$ is
0.0186 (95% interval 0.000449 to 0.0426, p = 0.041) and 0.0326 (0.00825
to 0.0598, p = 0.0569). For first and last authors no homophily is shown
in either call (p from 0.0589 to 0.294). In both figures the observed
$`\alpha`$ lies to the right of the median of the shuffled corpora,
inside its interval. With the authors shuffled, the interval of
$`\alpha'`$ for all authors lies just above 0 while its p-value is just
above 0.05: the two are computed in different ways and disagree at the
margin, and a p-value this close to 0.05 can fall on either side of it
with another `seed`.

That small value is in part the work of the strata. A shuffle within a
stratum of one paper can only reorder its byline, so the 727 papers
alone in their venue and year are the same in the data and in every
shuffle; they add nothing to $`\alpha'`$ and pull it towards 0.
`min_stratum = 2` leaves them out and measures the papers that the
shuffles can move. The choice was made after reading the message of the
first call:

\
`homophily_strata`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"authors"``, min_stratum ``=`` ``2``,`\
`                                     permutations ``=`` ``1000``, bootstrap ``=`` ``1000``, seed ``=`` ``1``)`\
`#> gender_homophily: 2 names are written twice on a paper; each counts once`\
`#> gender_homophily: 975 of 3,410 papers with authors have two authors or more, each with a gender; 1,332 have one author and 1,103 an author without one`\
`#> gender_homophily: 727 of 975 papers (75%) are alone in their journal x year stratum, 178 more in strata of 2-3; a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can change), so for all authors it is the same in the data and the null`\
`` #> gender_homophily: 727 papers in strata of fewer than 2 papers are left out (`min_stratum`) ``\
`homophily_strata_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_strata``, table ``=`` ``"homophily"``)`\
`homophily_strata_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 248 | 0.297 | 0.275 | 0.0224 | -0.0721 | 0.124 | -0.114 | 0.136 | 0.002 | 0.0491 | 0.228 | 1,000 | 1,000 | 1,000 |
| first | 248 | 0.527 | 0.18 | 0.347 | 0.217 | 0.474 | 0.142 | 0.205 | 9.99e-04 | 0.0853 | 0.331 | 1,000 | 1,000 | 1,000 |
| last | 248 | 0.462 | 0.162 | 0.3 | 0.184 | 0.421 | 0.149 | 0.151 | 0.00799 | 0.0383 | 0.266 | 1,000 | 1,000 | 1,000 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily_strata``, case ``=`` ``"asis"``)`

![](gender_files/figure-html/homophily-strata-plot-1.png)

On the 248 papers that share their venue and year with at least one
other, $`\alpha'`$ for all authors is 0.136 (95% interval 0.0491 to
0.228, p = 0.002), for first authors 0.205 (0.0853 to 0.331, p =
0.000999) and for last authors 0.151 (0.0383 to 0.266, p = 0.00799). In
the figure the median of the shuffled corpora lies outside the interval
of the observed $`\alpha`$ in every row: on these papers men write with
men, and women with women, more often than the shuffles would have them.

The result is therefore in two parts: at most a small homophily over the
975 papers, three quarters of which cannot be shuffled, and a clear one
over the 248 that can. Those 248 are the papers of the venues that
publish this research more than once in a year, not a random part of the
975. The intervals resample the papers as if they were independent,
which papers that share an author are not. `within = "year"` would
shuffle among all the papers of a year and leave no paper alone, but a
venue with more women than another would then pass for homophily.

## Papers about gender

All of the above is about who writes. The papers that are about gender
are found in their titles, abstracts and keywords with
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
and its argument `gender_terms`. In this corpus that subset is nearly
the whole, because the corpus was built from a subject of gender:

\
`about_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``gendered``, gender_terms ``=`` ``"subject"``)`\
`#> data_subset: 3,382 of 3,410 papers kept (99.2%): holding a term of gender: 3,382 of the subject; 3,336 name gender or sex in the title or keywords`

The subset keeps 3,382 of the 3,410 papers (99.2%), so the shares above
are already those of the authors of the papers about gender. The chapter
[Subsetting a
corpus](https://pak.dynasite.org/scientometrics/articles/subsetting.md)
covers
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md),
[`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md),
the three groups of terms and how to add or remove terms.

## Every table and figure

\
`papers`` ``<-`` ``nordic_gender_equality`\
\
`# Gender inference: gender_infer(data, method = , threshold = , known = , output = )`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``)``                                ``` # the data with `gender` ``\
`names_read`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, output ``=`` ``"authors"``)``          ``# one row per author: name read, gender, why not`\
`gendered_70`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, threshold ``=`` ``0.70``)``           ``# another threshold`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, known ``=`` ``settled``)``               ``# with the authors you settled`\
`gendered_nano`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"names"``, ``"ai"``)``, model ``=`` ``"gemini-nano"``, threshold ``=`` ``0.90``)``  ``# with a model`\
\
`# Counts of women and men`\
`described`` ``<-`` `[`gender_descriptives`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)`(``gendered``)``                      ``# people, authorships, papers led`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"teams"``)``                         ``# the teams of the papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"led"``)``                           ``# the papers each gender leads, with intervals`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"team_size"``)``                     ``# authors per paper, by the gender of the lead`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"productivity"``)``                  ``# papers per author, by gender`\
[`gender_descriptives`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)`(``gendered``, lead ``=`` ``"last"``)``                    ``# the last author leads`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)``                                                 ``# four figures`\
\
`# Women in authorship`\
`women`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"positions"``)``                         ``# by place on the byline`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"years"``)``                             ``# by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"authors"``)``                           ``# one row per author`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women``)``                                                     ``# the share of women by place`\
\
`# The analyses of authors, by gender: gender = "female", "male" or "compared"`\
`positions_compared`` ``<-`` `[`author_positions`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)`(``gendered``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``positions_compared``, table ``=`` ``"gender"``)``               ``# places on the byline by gender`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``positions_compared``, type ``=`` ``"gender"``)`\
`hindex_compared`` ``<-`` `[`author_hindex`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)`(``gendered``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``hindex_compared``, table ``=`` ``"gender"``)``                  ``# papers, raw citations and h-index by gender`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``hindex_compared``, type ``=`` ``"gender"``)`\
`turnover_compared`` ``<-`` `[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"compared"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``turnover_compared``, table ``=`` ``"gender"``)``                ``# the four classes by gender and year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover_compared``, type ``=`` ``"gender"``, ticks ``=`` ``5``)`\
`joiners_compared`` ``<-`` `[`authorship_joiners`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)`(``gendered``, gender ``=`` ``"compared"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``joiners_compared``, table ``=`` ``"gender"``)``                 ``# newcomers by gender and year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners_compared``, type ``=`` ``"gender"``, ticks ``=`` ``5``)`\
`survival_compared`` ``<-`` `[`authorship_survival`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)`(``gendered``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_compared``, table ``=`` ``"gender"``)``                ``# the authors of each gender, together`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_compared``, table ``=`` ``"gender_survival"``)``       ``# the share still publishing by gender`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival_compared``, type ``=`` ``"gender"``)`\
\
`# Share of women by year`\
`gender_trends`` ``<-`` `[`authorship_trends`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)`(``gendered``, detailed ``=`` ``TRUE``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"status"``, measure ``=`` ``"gender"``)``  ``# first, last, slope, test, trend`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"years"``, measure ``=`` ``"gender"``)``   ``# each year with its interval`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``, ticks ``=`` ``5``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``, ticks ``=`` ``5``, rolling ``=`` ``3``)``   ``# with a 3-year rolling mean`\
\
`# Homophily (experimental)`\
`homophily`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"authors"``, seed ``=`` ``1``)``   ``# each author keeps one gender`\
`homophily_places`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"places"``, seed ``=`` ``1``)``  ``# place by place`\
`homophily_strata`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"authors"``, min_stratum ``=`` ``2``, seed ``=`` ``1``)``  ``# strata of 2 papers or more`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily``, table ``=`` ``"homophily"``)``                     ``# alpha, its null and alpha prime`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily``, table ``=`` ``"strata"``)``                        ``# the venues and years shuffled within`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily``, case ``=`` ``"asis"``)`\
\
`# Papers about gender`\
[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``)``                                                  ``# the terms, in three groups`\
[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``group ``=`` ``"subject"``, data ``=`` ``papers``)``                  ``# the papers each term finds`\
`about_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``gendered``, gender_terms ``=`` ``"subject"``)`` ``# the papers that name gender`
