# Gender

Bibliographic records contain the names of authors and no information on
gender. This chapter infers gender from first names and describes the
representation of women among authors, the composition of teams, author
careers by gender, and gender homophily in co-authorship.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
The authors of computing education research are described in Apiola et
al. (2023), and the attention to gender research in the news media in
Saqr et al. (2023).

## Limits of gender inference

- Inferred gender is a binary attribution, female or male, based on a
  name. Gender identity is unobserved. Shares are interpretable for
  groups of authors only.
- Errors occur, more often for East and South Asian names than for
  European names (Santamaría & Mihaljević, 2018).
- The reference list contains registrations of the United States Social
  Security Administration from 1932 to 2012. Nordic and immigrant names
  are often absent, and names with a different gender in another country
  follow the usage of the United States.
- Unassigned authors are not a random sample. Every share of women
  refers to the assigned authors.
- Misclassification error is unmeasured and absent from all intervals.
- Authors are identified by name as written. Two people with one name
  count as one author.

## Data

The corpus is `gendernordics`: 3,410 works on gender equality with at
least one author at an institution in Denmark, Finland, Iceland, Norway
or Sweden, published from 1965 to 2026 and exported from OpenAlex on 6
December 2026. The results describe authors of research on gender
equality; Nordic research as a whole is outside the scope of the corpus.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`papers`` ``<-`` ``gendernordics`

## Gender inference

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
compares the first given name of each author with the registrations. A
gender is assigned when at least 95% of the registrations of a name
agree (West et al., 2013). The comparison runs locally.

\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``)`\
`names_read`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, output ``=`` ``"authors"``)`\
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

Of the 6,818 authors, 5,069 (74.3%) are assigned; these authors hold
7,943 of the 10,415 authorships (76.3%). Of the 1,749 unassigned
authors, 1,285 have a name absent from the list, 362 a name below the
threshold and 99 initials only; 3 are groups. Five of the 20 authors
shown are unassigned: Birte, Drude, Oystein and Ann-Zofie are absent
from the list, and Malin has a probability of 0.738.

### Sensitivity to the threshold

Thresholds down to 0.70 are in use.

\
`gendered_70`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, threshold ``=`` ``0.70``)`\
`women_70`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered_70``)`\
`positions_70`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women_70``, table ``=`` ``"positions"``)`\
`positions_70`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 10,415 | 8,372 | 80.38 | 5,925 | 2,447 | 70.77 | 74.47 |
| first | 2,078 | 1,653 | 79.55 | 1,239 | 414 | 74.95 |  |
| last | 2,078 | 1,698 | 81.71 | 1,233 | 465 | 72.61 |  |
| middle | 4,927 | 3,933 | 79.83 | 2,600 | 1,333 | 66.11 |  |
| sole | 1,332 | 1,088 | 81.68 | 853 | 235 | 78.40 |  |

At 0.70, 80.4% of the authorships are assigned. Women hold 70.8% of the
assigned authorships, 74.95% of first and 72.6% of last authorships,
within one percentage point of the shares at 0.95. Names absent from the
list remain unassigned at any threshold.

### Known genders

`known` takes a table with the columns `author` and `gender` for authors
with a confirmed gender. Confirmed values take precedence over inferred
values.

\
`settled`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``"settled.csv"``)`\
`gendered`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, known ``=`` ``settled``)`

### Language model

`method = c("names", "ai")` submits the authors unassigned by the list
to a language model. The model here is Gemini Nano, which runs locally
in Chrome. The answers for 1,647 names were generated in the browser and
stored in the cache of the package; the call reads the 1,523 answers
needed at this threshold. Model confidence is not a measured
probability. The threshold is 0.90, because most confidence values are
0.90 or 0.95.

\
`gendered_nano`` ``<-`` `[`gender_infer`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)`(``papers``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"names"``, ``"ai"``)``, model ``=`` ``"gemini-nano"``, threshold ``=`` ``0.90``)`\
`women_nano`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered_nano``)`\
`positions_nano`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women_nano``, table ``=`` ``"positions"``)`\
`positions_nano`

| position | authorships | assigned | percent_assigned | women | men | percent_women | percent_women_fractional |
|:---|---:|---:|---:|---:|---:|---:|---:|
| all | 10,415 | 9,898 | 95.04 | 6,975 | 2,923 | 70.47 | 74.50 |
| first | 2,078 | 1,982 | 95.38 | 1,483 | 499 | 74.82 |  |
| last | 2,078 | 1,993 | 95.91 | 1,411 | 582 | 70.80 |  |
| middle | 4,927 | 4,634 | 94.05 | 3,063 | 1,571 | 66.10 |  |
| sole | 1,332 | 1,289 | 96.77 | 1,018 | 271 | 78.98 |  |

The assigned share increases to 94.1% of the authors (6,414 of 6,818)
and 95.0% of the authorships. Women hold 70.5% of the assigned
authorships, 74.8% of first and 70.8% of last authorships, within 2.3
percentage points of the shares from the list alone. In a validation on
400 authors assigned by the list, the model answered 397 and agreed in
392 cases (98.7%).

## Women and men among authors

[`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)
describes the papers by the gender of the first author. Intervals are
95% bootstrap intervals, and citations are raw counts.

\
`described`` ``<-`` `[`gender_descriptives`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)`(``gendered``, seed ``=`` ``1``)`\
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

Women are first or sole authors of 2,021 of the 3,410 papers and men of
589. Single-authored papers account for 40.5% of the papers led by women
and 34.1% of the papers led by men. Women form 72.6% of the co-authors
of papers led by women (70.0 to 75.2) and 56.1% of the co-authors of
papers led by men (49.6 to 61.6). Mean team size (2.98 and 3.66 authors)
and mean citations (25.3 and 27.5) have overlapping intervals.

Most authors have one paper in the corpus: 74.2% of the women and 79.7%
of the men. Six or more papers are recorded for 3.1% of the women and
1.3% of the men.

### Composition of teams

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

Of the 975 multi-authored papers with every author assigned, 537 have
only women as authors and 71 only men. A further 1,103 papers contain an
unassigned author and are unclassified.

### Last authors

`lead = "last"` defines the last author as the lead.

\
`described_last`` ``<-`` `[`gender_descriptives`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)`(``gendered``, lead ``=`` ``"last"``, seed ``=`` ``1``)`\
`led_last`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described_last``, table ``=`` ``"led"``)`\
`led_last`

| lead_gender | papers | authors_mean | authors_mean_low | authors_mean_high | authors_median | percent_sole | percent_women_others | percent_women_others_low | percent_women_others_high | citations_median | citations_mean | citations_mean_low | citations_mean_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| female | 1,993 | 3.06 | 2.69 | 3.53 | 2 | 41.09 | 75.49 | 73.20 | 77.64 | 9 | 25.53 | 23.36 | 28.14 |
| male | 633 | 3.28 | 2.81 | 4.00 | 2 | 31.75 | 56.90 | 53.43 | 60.40 | 8 | 33.21 | 26.13 | 43.33 |
| unassigned | 784 | 2.85 | 2.54 | 3.23 | 2 | 39.80 | 62.85 | 57.29 | 68.55 | 7 | 25.46 | 21.45 | 29.53 |

The difference in co-authors remains: women form 75.5% of the co-authors
under a woman as last author (73.2 to 77.6) and 56.9% under a man (53.4
to 60.4).

## Share of women by byline position

The share of women is $`W/(W + M)`$, with $`W`$ and $`M`$ the
authorships assigned to women and men. The fractional share gives every
paper equal weight (Larivière et al., 2013).

\
`women`` ``<-`` `[`gender_authorship`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)`(``gendered``)`\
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

Women hold 71.4% of the assigned authorships (fractional share 75.3%),
from 66.5% of middle to 80.3% of sole authorships. The share is 75.6%
for first and 73.1% for last authors.

### Bounds for unassigned authors

The 2,472 unassigned authorships set the range of possible shares. The
lower bound treats all unassigned authors as men and the upper bound
treats all as women.

| Authorships                  | Share among assigned | Lower bound | Upper bound |
|------------------------------|----------------------|-------------|-------------|
| All (10,415)                 | 71.4%                | 54.5%       | 78.2%       |
| First authors (2,078)        | 75.6%                | 57.8%       | 81.3%       |
| Last authors (2,078)         | 73.1%                | 56.5%       | 79.2%       |
| All, with the language model | 70.5%                | 67.0%       | 71.9%       |

Every lower bound exceeds one half.

## Share of women by year

[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
with `detailed = TRUE` gives the annual share of women among all, first
and last authors. The test is defined in [The development of a field
over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#trends).
The series starts in 2000; earlier years contain few authorships.

\
`gender_trends`` ``<-`` `[`authorship_trends`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)`(``gendered``, detailed ``=`` ``TRUE``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`

`ticks = 5` labels every fifth year, and `rolling = 3` adds a centred
three-year mean.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_trends``, measure ``=`` ``"gender"``, ticks ``=`` ``5``, rolling ``=`` ``3``)`

![](gender_files/figure-html/trends-rolling-plot-1.png)

No series shows a trend: −0.145 percentage points per year for all
authorships (95% CI −0.342 to 0.135, p = 0.341), 0.294 for first authors
(−0.0893 to 0.768, p = 0.189), and p = 0.867 for last authors. The
p-values are unadjusted for the three tests. From 2005 the annual share
of women lies between 66.9% (2023) and 83.3% (2007).

## Author careers by gender

`gender = "compared"` computes an analysis for women, men and unassigned
authors. The measures are defined in [The authors of a
field](https://pak.dynasite.org/scientometrics/articles/authors.md) and
[Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.md).
The comparisons are descriptive, without intervals or tests.

### Byline positions

\
`positions_compared`` ``<-`` `[`author_positions`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)`(``gendered``, gender ``=`` ``"compared"``)`\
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

Sole authorships account for 14.4% of the authorships of women and 8.9%
of those of men, and middle positions for 51.1% and 60.3%. Lead authors
of at least one paper are 38.5% of the women and 28.7% of the men.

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

Women have more papers per author (1.65 against 1.39) and a higher mean
h-index (1.31 against 1.15). The median h-index is 1 in every group.
Mean citations per paper are 37.4 for women and 51.3 for men; a few
highly cited papers strongly affect these means.

### Turnover

\
`turnover_compared`` ``<-`` `[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"compared"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``turnover_compared``, type ``=`` ``"gender"``, ticks ``=`` ``5``)`

![](gender_files/figure-html/turnover-plot-1.png)

The share of transients is higher among men than among women in every
year from 2009 to 2025. The share of continuants is higher among women
in most years. The last years reflect the end of the observation period
in every group.

### Newcomers

\
`joiners_compared`` ``<-`` `[`authorship_joiners`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)`(``gendered``, gender ``=`` ``"compared"``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2000``, ``2026``)``, n ``=`` ``"all"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``joiners_compared``, type ``=`` ``"gender"``, ticks ``=`` ``5``)`

![](gender_files/figure-html/joiners-plot-1.png)

From 2009, newcomers hold between 51.32% (2024) and 79.37% (2010) of the
authorships of women and between 61.19% (2024) and 95% (2010) of the
authorships of men. The share is lower for women in 17 of the 18 years.
Men hold 20 to 63 authorships per year from 2009 to 2016.

### Survival

\
`survival_compared`` ``<-`` `[`authorship_survival`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)`(``gendered``, gender ``=`` ``"compared"``)`\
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

The median duration is one year in every group. The survival curve of
women lies above the curve of men at every duration observed for both.
Of the 6,817 authors of dated papers, 2,422 have a paper in 2024 or
later and count as active. The right ends of the curves rest on few
authors.

## Gender homophily

Homophily is the tendency of authors to publish with authors of the same
gender. Two authors work together when both are on the same paper; the
order of names has no role. On a paper of $`n`$ authors with $`m`$ men,
the share of men among the co-authors is $`(m - 1)/(n - 1)`$ for a man
and $`m/(n - 1)`$ for a woman. Averaged over papers,

``` math
p = \frac{1}{|P_M|} \sum_{i \in P_M} \frac{m_i - 1}{n_i - 1}, \qquad
q = \frac{1}{|P_W|} \sum_{i \in P_W} \frac{m_i}{n_i - 1}, \qquad
\alpha = p - q,
```

where $`P_M`$ and $`P_W`$ are the papers with at least one man and at
least one woman. Homophily is measured by
$`\alpha' = \alpha - \alpha_0`$, with $`\alpha_0`$ the median of
$`\alpha`$ after random permutation of gender; positive values indicate
homophily (Holman & Morandin, 2019). Gender is permuted among all
authors, and each author keeps one gender on all papers. Intervals are
percentiles over resampled papers. Multi-authored papers with every
author assigned are included.

\
`homophily`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, within ``=`` ``NULL``, shuffle ``=`` ``"authors"``, authors ``=`` ``"all"``,`\
`                              permutations ``=`` ``1000``, bootstrap ``=`` ``1000``, seed ``=`` ``1``)`\
`homophily_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily``, table ``=`` ``"homophily"``)`\
`homophily_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 975 | 0.265 | 0.301 | -0.0357 | -0.0867 | 0.00966 | -0.246 | 0.211 | 9.99e-04 | 0.157 | 0.252 | 1,000 | 1,000 | 1,000 |

In the 975 papers, men are 26.5% of the co-authors of men and 30.1% of
the co-authors of women ($`\alpha`$ = −0.0357). Random permutation gives
−0.246. $`\alpha'`$ is 0.211 (95% CI 0.157 to 0.252, p = 0.000999):
authors publish with authors of the same gender more often than expected
by chance.

Venues and subjects with more women or more men contribute to this
result. The same measure is computed with gender permuted within each
venue and year.

\
`homophily_venue`` ``<-`` `[`gender_homophily`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)`(``gendered``, within ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"journal"``, ``"year"``)``, authors ``=`` ``"all"``,`\
`                                    permutations ``=`` ``1000``, bootstrap ``=`` ``1000``, seed ``=`` ``1``)`\
`homophily_venue_table`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_venue``, table ``=`` ``"homophily"``)`\
`homophily_venue_table`

| authors | papers | p | q | alpha | conf_low | conf_high | null_median | alpha_prime | p_value | alpha_prime_low | alpha_prime_high | shuffles | resamples | alpha_prime_resamples |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| all | 975 | 0.265 | 0.301 | -0.0357 | -0.0855 | 0.0112 | -0.0542 | 0.0186 | 0.041 | 4.49e-04 | 0.0426 | 1,000 | 1,000 | 1,000 |

Within venues and years, $`\alpha'`$ is 0.0186 (95% CI 0.000449 to
0.0426, p = 0.041). This value is a conservative estimate of homophily:
727 of the 975 papers (75%) are the only paper of a venue and year, and
permutation leaves the numbers of women and men on these papers
unchanged. The p-value can be too small, because 804 of the 2,665
authorships (30%) belong to an author counted before.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"team_size"``)``              ``# authors per paper by gender of the lead`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``described``, table ``=`` ``"productivity"``)``           ``# papers per author by gender`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"years"``)``                      ``# share of women by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``women``, table ``=`` ``"authors"``)``                    ``# authors with inferred gender`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"status"``, measure ``=`` ``"gender"``)``  ``# tests of the three series`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``gender_trends``, table ``=`` ``"years"``, measure ``=`` ``"gender"``)``  ``# annual shares with intervals`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``turnover_compared``, table ``=`` ``"gender"``)``         ``# turnover classes by gender and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``joiners_compared``, table ``=`` ``"gender"``)``          ``# newcomers by gender and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``survival_compared``, table ``=`` ``"gender_survival"``)``  ``# survival by gender and duration`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``homophily_venue``, table ``=`` ``"strata"``)``           ``# papers per venue and year`\
[`authorship_turnover`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)`(``gendered``, gender ``=`` ``"female"``)``         ``# turnover of women only`

## References

Apiola, M., Saqr, M., & López-Pernas, S. (2023). The hands that made
computing education research: Top authors, networks, collaboration and
newcomers. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past,
present and future of computing education research: A global
perspective* (pp. 101–119). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_6>

Holman, L., & Morandin, C. (2019). Researchers collaborate with
same-gendered colleagues more often than expected across the life
sciences. *PLoS ONE, 14*(4), e0216128.
<https://doi.org/10.1371/journal.pone.0216128>

Larivière, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R.
(2013). Bibliometrics: Global gender disparities in science. *Nature,
504*(7479), 211–213. <https://doi.org/10.1038/504211a>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Santamaría, L., & Mihaljević, H. (2018). Comparison and benchmark of
name-to-gender inference services. *PeerJ Computer Science, 4*, e156.
<https://doi.org/10.7717/peerj-cs.156>

Saqr, M., López-Pernas, S., & Apiola, M. (2023). Capturing the impact
and the chatter around computing education research beyond academia in
social media, patents, and blogs. In M. Apiola, S. López-Pernas, & M.
Saqr (Eds.), *Past, present and future of computing education research:
A global perspective* (pp. 171–191). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_9>

West, J. D., Jacquet, J., King, M. M., Correll, S. J., & Bergstrom, C.
T. (2013). The role of gender in scholarly authorship. *PLoS ONE, 8*(7),
e66212. <https://doi.org/10.1371/journal.pone.0066212>
