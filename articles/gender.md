# Gender

A bibliography does not record the gender of its authors. What it
records is their names, and a first name is registered more often for
girls or for boys. This chapter reads a gender from the first given name
of each author, and then asks how many of the authorships of a field are
held by women, on which places of the byline, how that changed over the
years, and whether men and women write, stay and are cited alike (West
et al., 2013; Larivière et al., 2013; Holman, Stuart-Fox & Hauser,
2018).

In this chapter, and in every function of the package, `gender` as an
argument is the gender of the authors. The papers that are about gender,
whoever wrote them, are a different question, with a short section of
its own at the end.

## What is measured, and what is not

Every result of this chapter rests on the same step, and that step has
limits that no later analysis removes.

- A gender read from a name is an ascription on a binary, female or
  male. It is not how a person identifies, and the package has no other
  gender.
- It is wrong for some people. It is wrong more often for names from
  East and South Asia than for European names (Santamaría & Mihaljević,
  2018).
- The list of names is from one country: the registrations of the United
  States Social Security Administration, 1932 to 2012. A name given to
  boys in one country and to girls in another is read as that list has
  it.
- The authors left unassigned are not a random part of the field. Every
  share of women is therefore a share among the assigned authors, and it
  is printed with the share assigned beside it.
- Nothing in the package measures the error of the assignment. No result
  carries the misclassification it rests on.
- The results on homophily rest only on the papers on which every author
  is assigned.
- An author is a name as it is written. Two people of one name are one
  author with one gender.

The shares are read over many authors, never for one person.

## The pattern

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds the gender to the data once. Every analysis after it reads that
column.

\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``)``                                ``# the data, with a gender for each author`\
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

## Data

The data are `computational_thinking`, the bibliography that ships with
the package: the papers with “computational thinking” in their title or
abstract in the venues of computing education research, taken from
OpenAlex. The chapter on describing a field says how it was built and
what its limits are. OpenAlex gives the names of the authors in full, so
the first names are there to be read.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Assigning a gender

The first word of the given name of each author is looked up, without
its accents, in the records of the United States Social Security
Administration, through the gender package and its data package
genderdata. Both are read on the computer: no name is sent anywhere. The
name is assigned the gender it was registered with more often, and only
when at least 95% of the registrations agree (`threshold = 0.95`), the
rule of West et al. (2013) and of Holman, Stuart-Fox and Hauser (2018).
An author with initials only is never assigned.

\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``)`\
`#> gender_infer: 1,327 of 1,756 authors assigned (75.6%), 2,069 of 2,702 authorships (76.6%); threshold 0.95; not assigned: 108 below the threshold,  21 initials only, 300 not in the name list`\
`` #> gender_infer: `gender` has one entry per author, in the order of the authors ``

The message is the first result to read. Of the 1,756 authors, 1,327 are
assigned a gender (75.6%), and they hold 2,069 of the 2,702 authorships
(76.6%). The 429 others are left unassigned: 300 have a first name that
is not in the list, 108 a name whose registrations are below the
threshold, and 21 initials only. A quarter of the field is outside every
share that follows.

### Checking the assignment

`output = "authors"` gives one row per author instead of the data: the
name that was looked up, the gender, the probability, and the reason an
author is left unassigned. It is the table to read before anything is
counted, starting with the authors who have the most papers.

\
`names_read`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, output ``=`` ``"authors"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``names_read``, ``10``)`\
`#>                   author papers     given gender probability source               reason`\
`#> 1    Alexander Repenning     20 ALEXANDER   male       0.992  names                 <NA>`\
`#> 2      Diana M. Franklin     18     DIANA female       0.997  names                 <NA>`\
`#> 3            Maya Israel     18      MAYA female       0.998  names                 <NA>`\
`#> 4      Tiffany M. Barnes     18   TIFFANY female       0.997  names                 <NA>`\
`#> 5       Aman Kumar Yadav     16      AMAN   <NA>       0.915   <NA>  below the threshold`\
`#> 6        Veronica Catete     12  VERONICA female       0.996  names                 <NA>`\
`#> 7  Ashok Ram Basawapatna     11     ASHOK   male       1.000  names                 <NA>`\
`#> 8     Jennifer L. Albert     11  JENNIFER female       0.997  names                 <NA>`\
`#> 9       Merijke Coenraad     11   MERIJKE   <NA>          NA   <NA> not in the name list`\
`#> 10        Nicholas Lytle     10  NICHOLAS   male       0.996  names                 <NA>`

Two of the ten authors with the most papers are unassigned, one because
the name is below the threshold (a probability of 0.915) and one because
the name is not in the list. The table shows what the method is: a name
and a share of registrations, and nothing about the person.

### Another threshold

There is no agreed threshold: values down to 0.70 are used. The result
is therefore run under another one, and the shares compared.

\
`gendered_70`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, threshold ``=`` ``0.70``)`\
`#> gender_infer: 1,410 of 1,756 authors assigned (80.3%), 2,226 of 2,702 authorships (82.4%); threshold 0.7; not assigned:  25 below the threshold,  21 initials only, 300 not in the name list`\
`` #> gender_infer: `gender` has one entry per author, in the order of the authors ``\
`women_70`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered_70``)`\
`positions_70`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women_70``, table ``=`` ``"positions"``)`\
`positions_70`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 2,702 | 2,226 | 82.38 | 1,209 | 1,017 | 54.31 | 51.62 |
| first | 637 | 499 | 78.34 | 288 | 211 | 57.72 |  |
| last | 637 | 533 | 83.67 | 253 | 280 | 47.47 |  |
| middle | 1,305 | 1,086 | 83.22 | 612 | 474 | 56.35 |  |
| sole | 123 | 108 | 87.80 | 56 | 52 | 51.85 |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women_70``)`

![](gender_files/figure-html/threshold-plot-1.png)

With a threshold of 0.70, 82.4% of the authorships are assigned, and the
names below the threshold fall from 108 to 25. The share of women among
the assigned authorships is 54.3%, among first authors 57.7% and among
last authors 47.5%. The section on women in authorship gives the same
shares at 0.95: they differ by less than one and a half points, and the
order of the places is the same.

### Genders you settled yourself

`known` takes a table with the columns `author` and `gender` for the
authors whose gender you have settled yourself, from their own pages or
by asking them. These authors are not looked up, and their gender
overrules every other source. The table of `output = "authors"` is the
place to start: write it to a file, fill in the authors that matter, and
read it back. The chapter settles nobody’s gender, so the call is shown
and not run.

\
`settled`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``"settled.csv"``)``                 ``# columns: author, gender ("female" or "male")`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, known ``=`` ``settled``)`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, method ``=`` ``NULL``, known ``=`` ``settled``)``   ``# the settled authors alone`

### A language model

`method = "ai"` asks a language model, which is given the whole name so
that it can judge where the name comes from, and answers female, male or
unknown with a confidence. This is the less settled method. The
confidence of a model is not a measured probability, and the assignment
has not been compared with a labelled set. The names of the authors are
sent to the server of the model. With `c("names", "ai")` the model is
asked only about the authors the list left unassigned, and `requests`
sends several requests at once. The call is shown and not run.

\
`gendered_ai`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"names"``, ``"ai"``)``, model ``=`` ``"a-model"``, requests ``=`` ``4``)`

## Women in authorship

The share of women is the number of authorships assigned to women over
those assigned a gender, $`w = W/(W + M)`$: over all the authorships,
and by place on the byline, for the first, last and middle authors of
papers with two authors or more and for sole authors (Larivière et al.,
2013; West et al., 2013). An authorship is a name on a byline, so an
author of three papers counts three times. The fractional share gives
every paper the same weight.

\
`women`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered``)`\
`positions`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"positions"``)`\
`positions`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 2,702 | 2,069 | 76.57 | 1,125 | 944 | 54.37 | 51.85 |
| first | 637 | 454 | 71.27 | 267 | 187 | 58.81 |  |
| last | 637 | 498 | 78.18 | 235 | 263 | 47.19 |  |
| middle | 1,305 | 1,016 | 77.85 | 572 | 444 | 56.30 |  |
| sole | 123 | 101 | 82.11 | 51 | 50 | 50.50 |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women``)`

![](gender_files/figure-html/women-plot-1.png)

Women hold 54.4% of the assigned authorships (1,125 of 2,069), and 51.9%
when every paper counts once. They are 58.8% of the first authors and
47.2% of the last authors of multi-authored papers, 56.3% of the middle
authors and 50.5% of the sole authors. The share assigned lies between
71.3% (first authors) and 82.1% (sole authors).

These shares leave out the unassigned, and the table says how far that
can matter. Of the 2,702 authorships, 2,702 − 2,069 = 633 are
unassigned. If none of them is a woman, women hold 1,125 / 2,702 = 41.6%
of the authorships. If all of them are women, women hold (1,125 + 633) /
2,702 = 65.1%. The share of women among all the authorships lies between
41.6% and 65.1%, and 54.4% is its value only if the unassigned are like
the assigned, which is not known.

The same arithmetic on the first and the last authors: among the 637
first authors, 183 are unassigned, so the share of women lies between
267 / 637 = 41.9% and (267 + 183) / 637 = 70.6%. Among the 637 last
authors, 139 are unassigned, and the share lies between 235 / 637 =
36.9% and (235 + 139) / 637 = 58.7%. The two ranges overlap. Among the
assigned, women are first authors more often than last authors (58.8%
against 47.2%), and the unassigned could close that difference or widen
it. The table has no interval and no test for it.

By year, the same counts:

\
`women_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"years"``)`\
`women_years`

| year | authorships | assigned | percent_assigned | women | men | percent_women |
|-----:|------------:|---------:|-----------------:|------:|----:|--------------:|
| 2007 |           6 |        6 |              100 |     2 |   4 |         33.33 |
| 2009 |          30 |       27 |               90 |     9 |  18 |         33.33 |
| 2010 |          55 |       43 |            78.18 |    14 |  29 |         32.56 |
| 2011 |          46 |       39 |            84.78 |    16 |  23 |         41.03 |
| 2012 |          30 |       28 |            93.33 |    14 |  14 |            50 |
| 2013 |          79 |       68 |            86.08 |    33 |  35 |         48.53 |
| 2014 |          84 |       65 |            77.38 |    35 |  30 |         53.85 |
| 2015 |          76 |       63 |            82.89 |    28 |  35 |         44.44 |
| 2016 |          66 |       50 |            75.76 |    22 |  28 |            44 |
| 2017 |         124 |      102 |            82.26 |    44 |  58 |         43.14 |
| 2018 |         153 |      123 |            80.39 |    66 |  57 |         53.66 |
| 2019 |         267 |      204 |            76.40 |   125 |  79 |         61.27 |
| 2020 |         252 |      185 |            73.41 |   109 |  76 |         58.92 |
| 2021 |         303 |      227 |            74.92 |   130 |  97 |         57.27 |
| 2022 |         246 |      188 |            76.42 |   117 |  71 |         62.23 |
| 2023 |         231 |      176 |            76.19 |    91 |  85 |         51.70 |
| 2024 |         238 |      184 |            77.31 |   106 |  78 |         57.61 |
| 2025 |         168 |      123 |            73.21 |    66 |  57 |         53.66 |
| 2026 |         248 |      168 |            67.74 |    98 |  70 |         58.33 |

The share of women among the assigned authorships was 33.3% in 2009 (9
of 27) and between 51.7% and 62.2% in every year from 2018 on. The share
assigned fell over the same years, from 90.0% in 2009 to 67.7% in 2026,
so the later shares rest on less of the field. `plot(women)` draws the
places on the byline; the years are drawn, with their intervals, in the
section on the share of women year by year.

## Authorship by gender

The analyses of authors read the `gender` column. With
`gender = "compared"` each sets women, men and the unassigned side by
side in a further table, `"gender"`, and `plot(x, type = "gender")`
draws the comparison. With `gender = "female"` or `"male"` the analysis
is that of the authors of one gender. The unassigned are kept as a group
of their own, so that what they would change can be seen. None of these
comparisons has an interval or a test: they describe the authors of this
corpus.

### Places on the byline

[`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
counts, for each author, the papers written alone and as first, last and
middle author.

\
`positions_compared`` ``<-`` `[`author_positions`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)`(``gendered``, gender ``=`` ``"compared"``)`\
`positions_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``positions_compared``, table ``=`` ``"gender"``)`\
`positions_by_gender`

| gender | authors | papers | papers_per_author | median_papers | credit_per_author | percent_sole | percent_first | percent_last | percent_middle | percent_lead |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 694 | 1,125 | 1.62 | 1 | 0.441 | 4.53 | 24.86 | 21.88 | 53.26 | 34.44 |
| male | 633 | 944 | 1.49 | 1 | 0.418 | 5.30 | 20.92 | 29.42 | 49.66 | 28.91 |
| unassigned | 429 | 633 | 1.48 | 1 | 0.441 | 3.48 | 29.95 | 22.75 | 47.30 | 36.13 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``positions_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/positions-plot-1.png)

The 694 women wrote 1.62 papers each on average and the 633 men 1.49;
the median author of every group wrote one paper. Of the authorships of
women on multi-authored papers, 24.9% are first and 21.9% last; of those
of men, 20.9% are first and 29.4% last. 34.4% of the women and 28.9% of
the men led a paper at least once. The 429 unassigned authors are first
authors most often (30.0% of their authorships) and led a paper most
often (36.1%), which is one sign that they are not a random part of the
field.

### The h-index and citations

[`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
gives the h-index of each author (Hirsch, 2005). By gender it gives the
authors, the papers and the citations per author, the citations per
paper, and the mean and the median h-index. The citations are raw
counts: they are not normalised by field or by year.

\
`hindex_compared`` ``<-`` `[`author_hindex`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)`(``gendered``, gender ``=`` ``"compared"``)`\
`hindex_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``hindex_compared``, table ``=`` ``"gender"``)`\
`hindex_by_gender`

| gender | authors | papers_per_author | citations_per_author | citations_per_paper | mean_h_index | median_h_index | mean_h_frac | median_h_frac |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 694 | 1.62 | 41.34 | 25.50 | 1.25 | 1 | 0.886 | 1 |
| male | 633 | 1.49 | 55.60 | 37.28 | 1.24 | 1 | 0.942 | 1 |
| unassigned | 429 | 1.48 | 46.75 | 31.68 | 1.14 | 1 | 0.858 | 1 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``hindex_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/hindex-plot-1.png)

The mean h-index is 1.25 for women and 1.24 for men, and the median is 1
for every group: most authors have one paper in these venues. The papers
of an average woman have 41.3 citations in all and those of an average
man 55.6, and a paper has 25.5 citations on average among the papers of
women and 37.3 among those of men. These are means of raw citations,
which a few highly cited papers move a long way, and they have no
interval. The `h_frac` columns divide the citations of a paper among its
authors and are not read here.

### Turnover

Each author of a year is a newcomer (a first paper, and more later), a
transient (a paper in that year alone), a terminator (earlier papers and
none later) or a continuant (papers before and after) (Price & Gursey,
1975). The first and the last year cannot be classed. With
`gender = "female"` the table is that of the women:

\
`turnover_women`` ``<-`` `[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"female"``)`\
`#> author_turnover: 2007, 2026: too close to the ends of the data to tell the classes apart; they are NA`\
`turnover_women`

**Turnover of authors, 2007 to 2026**

| year | authors | newcomers | transients | terminators | continuants | percent_newcomers | percent_transients | percent_terminators | percent_continuants |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | 2 |  |  |  |  |  |  |  |  |
| 2009 | 6 | 3 | 3 | 0 | 0 | 50 | 50 | 0 | 0 |
| 2010 | 13 | 4 | 6 | 1 | 2 | 30.77 | 46.15 | 7.69 | 15.38 |
| 2011 | 13 | 1 | 8 | 1 | 3 | 7.69 | 61.54 | 7.69 | 23.08 |
| 2012 | 14 | 6 | 7 | 0 | 1 | 42.86 | 50 | 0 | 7.14 |
| 2013 | 31 | 9 | 14 | 5 | 3 | 29.03 | 45.16 | 16.13 | 9.68 |
| 2014 | 33 | 7 | 20 | 1 | 5 | 21.21 | 60.61 | 3.03 | 15.15 |
| 2015 | 24 | 5 | 10 | 5 | 4 | 20.83 | 41.67 | 20.83 | 16.67 |
| 2016 | 21 | 5 | 13 | 2 | 1 | 23.81 | 61.90 | 9.52 | 4.76 |
| 2017 | 38 | 10 | 20 | 2 | 6 | 26.32 | 52.63 | 5.26 | 15.79 |
| 2018 | 63 | 20 | 29 | 4 | 10 | 31.75 | 46.03 | 6.35 | 15.87 |
| 2019 | 100 | 19 | 52 | 12 | 17 | 19 | 52 | 12 | 17 |
| 2020 | 92 | 24 | 41 | 12 | 15 | 26.09 | 44.57 | 13.04 | 16.30 |
| 2021 | 116 | 22 | 53 | 24 | 17 | 18.97 | 45.69 | 20.69 | 14.66 |
| 2022 | 107 | 11 | 60 | 12 | 24 | 10.28 | 56.07 | 11.21 | 22.43 |
| 2023 | 83 | 7 | 39 | 17 | 20 | 8.43 | 46.99 | 20.48 | 24.10 |
| 2024 | 95 | 8 | 59 | 16 | 12 | 8.42 | 62.11 | 16.84 | 12.63 |
| 2025 | 62 | 2 | 38 | 12 | 10 | 3.23 | 61.29 | 19.35 | 16.13 |
| 2026 | 94 |  |  |  |  |  |  |  |  |

With `gender = "compared"` the three groups are in one table,
`get_results(x, table = "gender")`, and in one figure:

\
`turnover_compared`` ``<-`` `[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"compared"``)`\
`#> author_turnover: 2007, 2026: too close to the ends of the data to tell the classes apart; they are NA`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/turnover-plot-1.png)

Among the women, transients are the largest class in every year but
2009, when three newcomers and three transients tie: between 41.7%
(2015) and 62.1% (2024) of the women of a year publish in these venues
in that year only. The figure shows transients as the largest class of
the men in every year as well. The unassigned of the early years are
few, and their shares jump from year to year.

### Newcomers

The newcomers among the authorships of a year are those of people with
no paper in an earlier year of the data (Guimerà et al., 2005). The
first year serves as history only.

The table of the three groups has 57 rows, and `n = 60` prints every
one.

\
`joiners_compared`` ``<-`` `[`authorship_joiners`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)`(``gendered``, gender ``=`` ``"compared"``, n ``=`` ``60``)`\
`#> author_joiners: 2007 serves as history only; its measures are NA`\
`joiners_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``joiners_compared``, table ``=`` ``"gender"``)`\
`joiners_by_gender`

| gender     | year | authorships | newcomers | percent_newcomers |
|:-----------|-----:|------------:|----------:|------------------:|
| female     | 2007 |           2 |           |                   |
| female     | 2009 |           9 |         9 |               100 |
| female     | 2010 |          14 |        10 |             71.43 |
| female     | 2011 |          16 |        10 |             62.50 |
| female     | 2012 |          14 |        13 |             92.86 |
| female     | 2013 |          33 |        24 |             72.73 |
| female     | 2014 |          35 |        28 |                80 |
| female     | 2015 |          28 |        18 |             64.29 |
| female     | 2016 |          22 |        19 |             86.36 |
| female     | 2017 |          44 |        33 |                75 |
| female     | 2018 |          66 |        50 |             75.76 |
| female     | 2019 |         125 |        79 |             63.20 |
| female     | 2020 |         109 |        72 |             66.06 |
| female     | 2021 |         130 |        77 |             59.23 |
| female     | 2022 |         117 |        74 |             63.25 |
| female     | 2023 |          91 |        47 |             51.65 |
| female     | 2024 |         106 |        74 |             69.81 |
| female     | 2025 |          66 |        40 |             60.61 |
| female     | 2026 |          98 |        59 |             60.20 |
| male       | 2007 |           4 |           |                   |
| male       | 2009 |          18 |        18 |               100 |
| male       | 2010 |          29 |        29 |               100 |
| male       | 2011 |          23 |        15 |             65.22 |
| male       | 2012 |          14 |        11 |             78.57 |
| male       | 2013 |          35 |        22 |             62.86 |
| male       | 2014 |          30 |        15 |                50 |
| male       | 2015 |          35 |        21 |                60 |
| male       | 2016 |          28 |        25 |             89.29 |
| male       | 2017 |          58 |        46 |             79.31 |
| male       | 2018 |          57 |        44 |             77.19 |
| male       | 2019 |          79 |        56 |             70.89 |
| male       | 2020 |          76 |        58 |             76.32 |
| male       | 2021 |          97 |        63 |             64.95 |
| male       | 2022 |          71 |        46 |             64.79 |
| male       | 2023 |          85 |        53 |             62.35 |
| male       | 2024 |          78 |        48 |             61.54 |
| male       | 2025 |          57 |        38 |             66.67 |
| male       | 2026 |          70 |        51 |             72.86 |
| unassigned | 2007 |           0 |           |                   |
| unassigned | 2009 |           3 |         3 |               100 |
| unassigned | 2010 |          12 |        12 |               100 |
| unassigned | 2011 |           7 |         6 |             85.71 |
| unassigned | 2012 |           2 |         2 |               100 |
| unassigned | 2013 |          11 |        11 |               100 |
| unassigned | 2014 |          19 |        12 |             63.16 |
| unassigned | 2015 |          13 |        10 |             76.92 |
| unassigned | 2016 |          16 |        14 |             87.50 |
| unassigned | 2017 |          22 |        19 |             86.36 |
| unassigned | 2018 |          30 |        24 |                80 |
| unassigned | 2019 |          63 |        47 |             74.60 |
| unassigned | 2020 |          67 |        48 |             71.64 |
| unassigned | 2021 |          76 |        50 |             65.79 |
| unassigned | 2022 |          58 |        33 |             56.90 |
| unassigned | 2023 |          55 |        35 |             63.64 |
| unassigned | 2024 |          54 |        32 |             59.26 |
| unassigned | 2025 |          45 |        29 |             64.44 |
| unassigned | 2026 |          80 |        62 |             77.50 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/joiners-plot-1.png)

In the early years nearly every authorship is a newcomer’s, in every
group. From 2019 on, the share of newcomers among the authorships of
women lies between 51.7% (2023) and 69.8% (2024), and among those of men
between 61.5% (2024) and 76.3% (2020). It is lower for women than for
men in seven of those eight years, 2024 being the exception: more of the
authorships of women are of people who had published in these venues
before. The yearly counts are of 57 to 130 authorships in each group,
and the difference has no interval or test.

### Leavers

The authors are followed from their first paper until they stop
publishing in these venues: an author leaves the year after the last
paper, and a last paper in the last three years of the data
(`buffer = 3`) is not yet an exit (Milojević, Radicchi & Walsh, 2018;
Kwiek & Szymula, 2024). The share still publishing is the product-limit
estimate, and the cohorts of every year are pooled within each group.

\
`survival_compared`` ``<-`` `[`authorship_survival`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)`(``gendered``, gender ``=`` ``"compared"``)`\
`#> author_survival: a last paper in 2024 or later is not an exit (buffer = 3); 547 of 1,756 authors are still active`\
`survival_by_gender`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_compared``, table ``=`` ``"gender"``)`\
`survival_by_gender`

| gender | authors | percent_transients | percent_lead | followed | exited | active | median_years | median_lower | median_upper |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 694 | 74.78 | 34.44 | 694 | 475 | 219 | 1 | 1 | 1 |
| male | 633 | 78.52 | 28.91 | 633 | 452 | 181 | 1 | 1 | 1 |
| unassigned | 429 | 80.42 | 36.13 | 429 | 282 | 147 | 1 | 1 | 1 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival_compared``, type ``=`` ``"gender"``)`

![](gender_files/figure-html/survival-plot-1.png)

Of the 694 women, 74.8% have one paper; of the 633 men, 78.5%; of the
429 unassigned, 80.4%. The median author of each group publishes for one
year, with limits of 1 and 1. As the message says, 547 of the 1,756
authors have a paper in 2024 or later and count as still active: 219
women, 181 men and 147 unassigned. The curves of women and men are
compared by eye only: the package gives no test of their difference. In
the figure the curve of the women lies above that of the men for the
first eight years after the first paper and below it after. The right
ends of the curves rest on the few authors of the first years of the
data and are not read.

## The share of women year by year

[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
with `detailed = TRUE` follows the share of women among the authorships
with a gender, among the first authors and among the last authors of
multi-authored papers, year by year. Each yearly share has a Wilson
interval (Wilson, 1927), and each series is tested for a trend by the
Mann-Kendall test with Sen’s slope as the change a year (Mann, 1945;
Sen, 1968), repeated with the correction of Hamed and Rao (1998) for the
dependence between years. The correction needs every year between the
first and the last, and 2008 has no paper, so the years read are 2009 to
2026.

\
`gender_trends`` ``<-`` `[`authorship_trends`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)`(``gendered``, detailed ``=`` ``TRUE``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`women_trend`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"status"``, measure ``=`` ``"gender"``)`\
`women_trend`

| section | set | indicator | label | kind | years | first_year | last_year | first | last | slope | slope_low | slope_high | intercept | tau | p_value | exact | serial_ratio | serial_p | trend | holds | source |
|:---|:---|:---|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|---:|:---|:---|:---|
| Gender | detailed | women | Women, percent of the authorships with a gender | share | 18 | 2009 | 2026 | 33.33 | 58.33 | 1.27 | 0.595 | 1.92 | -2,513.56 | 0.525 | 0.00275 | no | 1 | 0.00275 | rising | yes | Lariviere et al. (2013); West et al. (2013) |
| Gender | detailed | women_first | Women, percent of the first authors with a gender | share | 18 | 2009 | 2026 | 40 | 55.56 | 1.50 | 0 | 2.89 | -2,973.43 | 0.356 | 0.0442 | no | 0.556 | 0.00696 | rising | yes | Lariviere et al. (2013); West et al. (2013) |
| Gender | detailed | women_last | Women, percent of the last authors with a gender | share | 18 | 2009 | 2026 | 20 | 47.50 | 0.375 | -0.722 | 1.56 | -710.71 | 0.131 | 0.471 | no | 1 | 0.471 | no trend shown |  | Lariviere et al. (2013); West et al. (2013) |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``)`

![](gender_files/figure-html/trends-plot-1.png)

The share of women among the authorships with a gender rose from 33.3%
in 2009 to 58.3% in 2026, by 1.27 points a year (95% interval 0.595 to
1.92, p = 0.00275), and the trend holds after the correction. Among
first authors it rose from 40.0% to 55.6%, by 1.50 points a year (0 to
2.89, p = 0.0442). Among last authors no trend is shown (20.0% to 47.5%,
p = 0.471). The p-values are not adjusted for the three series. The
early years rest on few authorships, as the width of their intervals in
the figure shows, and every point is a share among the assigned.

## Homophily in co-authorship

[`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
is experimental: the package marks it as under review, and its arguments
and results may change. It asks whether men write with men, and women
with women, more often than chance would have them, with the coefficient
of Holman and Morandin (2019). On a paper of $`n`$ authors, $`m`$ of
them men, the share of men among the co-authors of a man is
$`(m - 1)/(n - 1)`$ and among the co-authors of a woman $`m/(n - 1)`$.
Averaged over the papers,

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
as far from the centre of the null as the data (Phipson & Smyth, 2010),
and is not adjusted for the three rows. The intervals are percentiles
over resamples of the papers.

A paper counts only when it has two authors or more and every one of
them has a gender.

There are two ways to shuffle. Place by place (`shuffle = "places"`, the
default, as Holman and Morandin did), the genders are exchanged among
the places on the bylines, so one author on several papers can be a man
on one and a woman on another. Author by author (`shuffle = "authors"`),
each author keeps one gender on all their papers. Both are run here with
1,000 shuffles and 1,000 resamples, the defaults, and seed 1.

\
`homophily_places`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"places"``, permutations ``=`` ``1000``,`\
`                                     bootstrap ``=`` ``1000``, seed ``=`` ``1``)`\
`#> gender_homophily: 253 of 760 papers with authors have two authors or more, each with a gender; 123 have one author and 384 an author without one`\
`#> gender_homophily: 40 of 253 papers (16%) are alone in their journal x year stratum, 73 more in strata of 2-3; a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can change), so for all authors it is the same in the data and the null`\
`` #> gender_homophily: 238 of 919 author places (26%) are of an author seen before; the shuffle is place by place, which reads the papers of one team as independent and can make the p-value too small. `shuffle = "authors"` keeps the gender of each author ``\
`homophily_places_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_places``, table ``=`` ``"homophily"``)`\
`homophily_places_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 253 | 0.347 | 0.587 | -0.24 | -0.307 | -0.17 | -0.254 | 0.0134 | 0.601 | -0.0477 | 0.0699 | 1,000 | 1,000 | 1,000 |
| first | 253 | 0.524 | 0.477 | 0.0463 | -0.051 | 0.149 | 0.0168 | 0.0295 | 0.453 | -0.057 | 0.119 | 1,000 | 1,000 | 1,000 |
| last | 253 | 0.464 | 0.415 | 0.0493 | -0.0549 | 0.146 | 0.0155 | 0.0339 | 0.393 | -0.0679 | 0.113 | 1,000 | 1,000 | 1,000 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily_places``, case ``=`` ``"asis"``)`

![](gender_files/figure-html/homophily-places-plot-1.png)

\
`homophily_authors`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"authors"``, permutations ``=`` ``1000``,`\
`                                      bootstrap ``=`` ``1000``, seed ``=`` ``1``)`\
`#> gender_homophily: 253 of 760 papers with authors have two authors or more, each with a gender; 123 have one author and 384 an author without one`\
`#> gender_homophily: 40 of 253 papers (16%) are alone in their journal x year stratum, 73 more in strata of 2-3; a shuffle keeps the mix of men and women of a paper alone (only the order of its byline can change), so for all authors it is the same in the data and the null`\
`homophily_authors_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_authors``, table ``=`` ``"homophily"``)`\
`homophily_authors_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 253 | 0.347 | 0.587 | -0.24 | -0.304 | -0.175 | -0.252 | 0.012 | 0.705 | -0.0484 | 0.0721 | 1,000 | 1,000 | 1,000 |
| first | 253 | 0.524 | 0.477 | 0.0463 | -0.0492 | 0.143 | 0.0269 | 0.0195 | 0.694 | -0.0732 | 0.106 | 1,000 | 1,000 | 1,000 |
| last | 253 | 0.464 | 0.415 | 0.0493 | -0.0446 | 0.147 | 0.017 | 0.0324 | 0.477 | -0.054 | 0.119 | 1,000 | 1,000 | 1,000 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily_authors``, case ``=`` ``"asis"``)`

![](gender_files/figure-html/homophily-authors-plot-1.png)

The messages come first. Of the 760 papers, 253 are measured: 123 have
one author, and 384 have an author without a gender. The result is about
a third of the corpus, and not a random third: a paper with more
authors, or with authors whose names the list does not hold, is left out
more often. Of the 253 papers, 40 are alone in their venue and year, and
73 more are in strata of two or three papers, where a shuffle can change
little.

The third message of the first call is the reason for the second call:
238 of the 919 author places are of an author seen before. Place by
place, the papers of one team are read as independent papers, and the
p-value can be too small. The shuffle by authors is the one to trust
when authors recur, as they do here, because it keeps what is true of
the data: a person has one gender on every paper.

The two calls give the same answer. On the papers kept, the co-authors
of a man are on average 34.7% men ($`p`$ = 0.347) and those of a woman
58.7% men ($`q`$ = 0.587), so $`\alpha`$ for all authors is $`-0.24`$.
The shuffles give about the same: their median is $`-0.254`$ place by
place and $`-0.252`$ author by author, and $`\alpha'`$ is 0.0134 (95%
interval $`-0.0477`$ to 0.0699, p = 0.601) and 0.012 ($`-0.0484`$ to
0.0721, p = 0.705). For first authors $`\alpha'`$ is 0.0295 (p = 0.453)
and 0.0195 (p = 0.694), for last authors 0.0339 (p = 0.393) and 0.0324
(p = 0.477). Every interval of $`\alpha'`$ includes 0, and in both
figures the observed $`\alpha`$ lies near the median of the shuffled
corpora. Each p-value is larger with the authors shuffled than with the
places.

The result to report is that of `shuffle = "authors"`: on these 253
papers, no homophily is shown. That is not a finding that there is none.
The papers are a selected third of the corpus, the intervals run from
about $`-0.05`$ to 0.07 for all authors, and they resample the papers as
if they were independent, which papers that share an author are not.

## Papers about gender

All of the above is about who writes. The papers that are about gender
are found in the text of the papers, their titles, abstracts and
keywords, with
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
and its argument `gender_terms`.
[`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
gives the list of terms looked for and, with `data`, the papers each
term finds.

\
`terms`` ``<-`` `[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``group ``=`` ``"subject"``, data ``=`` ``ct``)`\
`terms`\
`#>      group                      category               term papers in_title_or_keywords`\
`#> 1  subject                        gender            gender*     56                   51`\
`#> 2  subject                sex as a topic     sex difference      0                    0`\
`#> 3  subject                sex as a topic            sex gap      0                    0`\
`#> 4  subject                sex as a topic           sex bias      0                    0`\
`#> 5  subject                sex as a topic sex discrimination      0                    0`\
`#> 6  subject                sex as a topic       sex equality      0                    0`\
`#> 7  subject                sex as a topic         sex equity      0                    0`\
`#> 8  subject                sex as a topic    sex segregation      0                    0`\
`#> 9  subject                sex as a topic           sex role      0                    0`\
`#> 10 subject                sex as a topic          sex based      0                    0`\
`#> 11 subject                sex as a topic       sex specific      0                    0`\
`#> 12 subject                sex as a topic        sex related      0                    0`\
`#> 13 subject                sex as a topic             sexism      0                    0`\
`#> 14 subject                sex as a topic             sexist      0                    0`\
`#> 15 subject               women and girls              woman     17                    9`\
`#> 16 subject               women and girls               girl     16                    7`\
`#> 17 subject                        theory           feminis*      0                    0`\
`#> 18 subject                        theory           feminin*      0                    0`\
`#> 19 subject                        theory          masculin*      0                    0`\
`#> 20 subject                        theory         patriarch*      0                    0`\
`#> 21 subject               named phenomena     male dominated      0                    0`\
`#> 22 subject               named phenomena   female dominated      0                    0`\
`#> 23 subject               named phenomena      glass ceiling      0                    0`\
`#> 24 subject               named phenomena     leaky pipeline      0                    0`\
`#> 25 subject               named phenomena  stereotype threat      0                    0`\
`#> 26 subject               named phenomena  sexual harassment      0                    0`\
`#> 27 subject gender identity and sexuality              lgbt*      0                    0`\
`#> 28 subject gender identity and sexuality        transgender      0                    0`\
`#> 29 subject gender identity and sexuality         non binary      0                    0`\
`#> 30 subject gender identity and sexuality          nonbinary      0                    0`\
`#> 31 subject gender identity and sexuality              queer      0                    0`\
`#> 32 subject gender identity and sexuality sexual orientation      0                    0`\
`#> 33 subject             intersectionality    intersectional*      1                    1`\
`about_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``gendered``, gender_terms ``=`` ``"subject"``)`\
`#> data_subset: 72 of 760 papers kept (9.5%): holding a term of gender: 72 of the subject; 64 name gender or sex in the title or keywords`

The subset is a bibliography like any other, and every analysis of the
package runs on it. The two meanings of gender meet when the authors of
the papers about gender are counted:

\
`women_about`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``about_gender``)`\
`positions_about`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women_about``, table ``=`` ``"positions"``)`\
`positions_about`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 277 | 219 | 79.06 | 116 | 103 | 52.97 | 57.27 |
| first | 64 | 46 | 71.88 | 28 | 18 | 60.87 |  |
| last | 64 | 52 | 81.25 | 20 | 32 | 38.46 |  |
| middle | 141 | 114 | 80.85 | 63 | 51 | 55.26 |  |
| sole | 8 | 7 | 87.50 | 5 | 2 | 71.43 |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women_about``)`

![](gender_files/figure-html/about-women-plot-1.png)

The subset holds 72 of the 760 papers, with 277 authorships, of which
219 (79.1%) are assigned. Women hold 53.0% of them, 60.9% of the first
authors (28 of 46) and 38.5% of the last (20 of 52). These are small
counts: among the 46 first and the 52 last authors, one author more or
less moves the share by about two points, and there is no interval. Set
against the whole corpus, they do not say whether women write about
gender more often than men do; the package has no test of that.

The list of terms has not been measured on a labelled sample: read the
papers it finds. The chapter [Subsetting a
corpus](https://pak.dynasite.org/scientometrics/articles/subsetting.md)
covers
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md),
the three groups of terms and how to add or remove terms.

## Every table and figure

\
`# Assign: gender_infer(data, method = , threshold = , known = , output = )`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``)``                                    ``` # the data with `gender` ``\
`names_read`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, output ``=`` ``"authors"``)``              ``# one row per author: name read, gender, why not`\
`gendered_70`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, threshold ``=`` ``0.70``)``               ``# another threshold`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``ct``, known ``=`` ``settled``)``                   ``# with the authors you settled`\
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
`turnover_compared`` ``<-`` `[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``turnover_compared``, table ``=`` ``"gender"``)``                ``# the four classes by gender and year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover_compared``, type ``=`` ``"gender"``)`\
`joiners_compared`` ``<-`` `[`authorship_joiners`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)`(``gendered``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``joiners_compared``, table ``=`` ``"gender"``)``                 ``# newcomers by gender and year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners_compared``, type ``=`` ``"gender"``)`\
`survival_compared`` ``<-`` `[`authorship_survival`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)`(``gendered``, gender ``=`` ``"compared"``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_compared``, table ``=`` ``"gender"``)``                ``# the authors of each gender, together`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_compared``, table ``=`` ``"gender_survival"``)``       ``# the share still publishing by gender`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``survival_compared``, type ``=`` ``"gender"``)`\
\
`# The share of women year by year`\
`gender_trends`` ``<-`` `[`authorship_trends`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)`(``gendered``, detailed ``=`` ``TRUE``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"status"``, measure ``=`` ``"gender"``)``  ``# first, last, slope, test, trend`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"years"``, measure ``=`` ``"gender"``)``   ``# each year with its interval`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``)`\
\
`# Homophily (experimental)`\
`homophily`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"authors"``, seed ``=`` ``1``)``   ``# each author keeps one gender`\
`homophily_places`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, shuffle ``=`` ``"places"``, seed ``=`` ``1``)``  ``# place by place`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily``, table ``=`` ``"homophily"``)``                     ``# alpha, its null and alpha prime`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily``, table ``=`` ``"strata"``)``                        ``# the venues and years shuffled within`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``homophily``, case ``=`` ``"asis"``)`\
\
`# Papers about gender`\
[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``)``                                                  ``# the terms, in three groups`\
[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``group ``=`` ``"subject"``, data ``=`` ``ct``)``                      ``# the papers each term finds`\
`about_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``gendered``, gender_terms ``=`` ``"subject"``)`` ``# the papers that name gender`\
`women_about`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``about_gender``)``                  ``# women among their authors`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``women_about``)`

## References

Guimerà, R., Uzzi, B., Spiro, J., & Amaral, L. A. N. (2005). Team
assembly mechanisms determine collaboration network structure and team
performance. *Science, 308*(5722), 697–702.
<https://doi.org/10.1126/science.1106340>

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

Holman, L., & Morandin, C. (2019). Researchers collaborate with
same-gendered colleagues more often than expected across the life
sciences. *PLOS ONE, 14*(4), e0216128.
<https://doi.org/10.1371/journal.pone.0216128>

Holman, L., Stuart-Fox, D., & Hauser, C. E. (2018). The gender gap in
science: How long until women are equally represented? *PLOS Biology,
16*(4), e2004956. <https://doi.org/10.1371/journal.pbio.2004956>

Hirsch, J. E. (2005). An index to quantify an individual’s scientific
research output. *Proceedings of the National Academy of Sciences,
102*(46), 16569–16572. <https://doi.org/10.1073/pnas.0507655102>

Kwiek, M., & Szymula, L. (2024). Quantifying attrition in science: A
cohort-based, longitudinal study of scientists in 38 OECD countries.
*Higher Education, 89*(6), 1465–1493.
<https://doi.org/10.1007/s10734-024-01284-0>

Larivière, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R.
(2013). Bibliometrics: Global gender disparities in science. *Nature,
504*(7479), 211–213. <https://doi.org/10.1038/504211a>

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

Milojević, S., Radicchi, F., & Walsh, J. P. (2018). Changing
demographics of scientific careers: The rise of the temporary workforce.
*Proceedings of the National Academy of Sciences, 115*(50), 12616–12623.
<https://doi.org/10.1073/pnas.1800478115>

Phipson, B., & Smyth, G. K. (2010). Permutation p-values should never be
zero: Calculating exact p-values when permutations are randomly drawn.
*Statistical Applications in Genetics and Molecular Biology, 9*(1),
Article 39. <https://doi.org/10.2202/1544-6115.1585>

Price, D. J. de S., & Gursey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciencia da
Informacao, 4*(1), 27–40.

Santamaría, L., & Mihaljević, H. (2018). Comparison and benchmark of
name-to-gender inference services. *PeerJ Computer Science, 4*, e156.
<https://doi.org/10.7717/peerj-cs.156>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>

West, J. D., Jacquet, J., King, M. M., Correll, S. J., & Bergstrom, C.
T. (2013). The role of gender in scholarly authorship. *PLOS ONE, 8*(7),
e66212. <https://doi.org/10.1371/journal.pone.0066212>

Wilson, E. B. (1927). Probable inference, the law of succession, and
statistical inference. *Journal of the American Statistical Association,
22*(158), 209–212. <https://doi.org/10.1080/01621459.1927.10502953>
