# The authors of a field

The authors of a field are the people who write its papers. Who writes
most, when each of them was active, how often they are cited, where they
stand on the byline and whether they move between countries describe the
individuals behind a literature. Price (1963) saw that the output of
science is spread very unequally over its authors; the inequality is
measured here by the Gini coefficient and the Lorenz curve (Gini, 1912;
Lorenz, 1905). The impact of an author is summarised by the h-index
(Hirsch, 2005) and the indices built on it (Egghe, 2006; Koltun &
Hafner, 2021), the place on the byline by the credit of Tscharntke et
al. (2007) and the dominance factor of Kumar and Kumar (2008), and the
movement of authors between countries by the migrants and travellers of
Robinson-Garcia et al. (2019).

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, as applied to
computing education research (Apiola et al., 2022; Apiola et al., 2023)
and to other fields (Saqr et al., 2022; Bobrowicz et al., 2024). The
data are those of a study of the computational thinking literature by
Saqr, Ng, Oyelere and Tedre (2021), whose “people” were its most
productive authors. How the authors of a field work together (teams, the
community as a whole, Lotka’s law, the order of the byline) is the
subject of the chapter on authorship.

Everything in this chapter is one subject, the authors, and is run in
one way:
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md)
with the data runs the core analyses of the authors, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``)``                          ``# the core analyses of the authors, together`\
`cited`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"hindex"``)``     ``# one analysis of the authors`\
`cited``                                         ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cited``)``                                   ``# its figure`

The arguments of
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md), such as `computational_thinking` |
| `analysis` | Which analyses to run | `"core"` (the default: `"descriptives"`, `"trends"`, `"production"`, `"hindex"`), `"all"`, or one or more of these and `"positions"`, `"dominance"`, `"distribution"`, `"concentration"`, `"thresholds"`, `"combinations"`, `"timing"`, `"mobility"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n`, `span` and `remove`, which go to each analysis that has them | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last year read, as `c(2013, 2025)` | every year |
|  | `n` | How many authors, or rows of the table, are shown and drawn; `Inf` or `"all"` for every one | 20 |
| every one but `"mobility"` | `remove` | Names left out before the count | none |
| `"descriptives"` | `current_year` | The year that citations per year are counted to | this year |
|  | `every` | Describe each period of this many years on its own | the whole corpus |
| `"trends"` | `n` | The authors followed over the years, most papers first | 20 |
|  | `conf_level` | The level of the intervals; a trend is called when p is below 1 less this | 0.95 |
|  | `adjust` | An adjustment of the p-values for the number of authors, if wanted | `"none"` |
| `"production"` | `n` | The authors followed over the years, most papers first | 20 |
|  | `current_year` | The year that citations per year are counted to | this year |
| `"hindex"` | `current_year` | The year the m-index is counted to | this year |
|  | `position` | Count only the papers where the author is `"first"`, `"last"`, `"middle"`, `"sole"` or `"lead"`; `"compared"` gives each place apart | all papers |
|  | `every` | Each period of this many years on its own | the whole corpus |
| `"positions"` | `counting` | The credit for a place on the byline: `"flae_normalized"`, `"fractional"`, `"full"`, `"harmonic_parabolic"`, `"first"`, `"last"`, `"harmonic"` or `"position_weighted"` | `"flae_normalized"` |
|  | `position_weights` | The weights of the places, for `"position_weighted"` | `c(1, 0.8, 0.6, 0.4)` |
| `"dominance"` | `every` | Each period of this many years on its own | the whole corpus |
| `"distribution"` | `every` | Each period of this many years on its own | the whole corpus |
| `"concentration"` | `share` | The shares of the most productive authors whose papers are reported | `c(0.01, 0.05, 0.10)` |
|  | `boot` | Bootstrap draws for intervals | 0, no intervals |
|  | `seed` | A seed that makes the draws repeatable | none |
| `"thresholds"` | `min_papers` | The numbers of papers counted up to | `c(1, 2, 5, 10, 20, 50, 100)` |
| `"combinations"` | `entries` | The authors followed, most papers first | 8 |
| `"timing"` | `min_freq` | The fewest papers an author is shown with | 2 |
|  | `n_per_year` | The authors shown for each median year | 5 |
| `"mobility"` | `level` | The places compared: `"country"` or `"institution"` | `"country"` |
|  | `n` | The mobile authors shown, most papers first | 20 |
|  | `min_papers` | The fewest papers an author needs to be read | 2 |
|  | `by_name` | Whether an author with no identifier is followed by the name; `FALSE` leaves such authors out | `TRUE` |

## Data and corpus

The data are the papers on computational thinking published in the
venues of computing education research, as the package ships them in
`computational_thinking`: 760 papers from 2007 to 2026, taken from
OpenAlex. The analyses use the authors in the order of the byline, the
year, the citations OpenAlex counted and the country of each author.
Authors are identified by their names as OpenAlex writes them; the names
were not merged further
([`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
in the chapter on reading data, does that). The mobility alone follows
an author by the identifier OpenAlex gives, and by the name where there
is none.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Description

The description lists the authors with most papers, with the years of
their first and last paper, their citations and h-index, and their
papers counted whole and fractionally (a paper of $`a`$ authors counts
$`1/a`$ for each). Citations per paper are counted to 2026, so that the
description does not change with the year it is computed in.

\
`described`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"descriptives"``, n ``=`` ``15``, current_year ``=`` ``2026``)`\
`described`

**Authors: 15 of 1,756**

| rank | name | papers | percent_papers | first_year | last_year | active_years | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent | papers_fractional |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | Alexander Repenning | 20 | 2.63 | 2010 | 2026 | 12 | 1,571 | 78.55 | 5 | 15 | 0.74 | 0.74 | 7.57 |
| 2 | Diana M. Franklin | 18 | 2.37 | 2014 | 2026 | 9 | 495 | 27.50 | 0 | 13 | 0.666 | 1.41 | 3.63 |
| 2 | Maya Israel | 18 | 2.37 | 2020 | 2026 | 7 | 256 | 14.22 | 11.11 | 8 | 0.666 | 2.07 | 4.11 |
| 2 | Tiffany M. Barnes | 18 | 2.37 | 2011 | 2026 | 9 | 669 | 37.17 | 5.56 | 11 | 0.666 | 2.74 | 3.02 |
| 5 | Aman Kumar Yadav | 16 | 2.11 | 2011 | 2026 | 10 | 1,544 | 96.50 | 12.50 | 9 | 0.592 | 3.33 | 3.93 |
| 6 | Veronica Catete | 12 | 1.58 | 2014 | 2021 | 5 | 465 | 38.75 | 0 | 9 | 0.444 | 3.77 | 1.81 |
| 7 | Ashok Ram Basawapatna | 11 | 1.45 | 2010 | 2021 | 7 | 862 | 78.36 | 0 | 9 | 0.407 | 4.18 | 3.20 |
| 7 | Jennifer L. Albert | 11 | 1.45 | 2015 | 2026 | 9 | 248 | 22.55 | 27.27 | 4 | 0.407 | 4.59 | 1.77 |
| 7 | Merijke Coenraad | 11 | 1.45 | 2022 | 2026 | 5 | 66 | 6 | 27.27 | 4 | 0.407 | 5.00 | 2.55 |
| 10 | Nicholas Lytle | 10 | 1.32 | 2018 | 2020 | 3 | 448 | 44.80 | 0 | 8 | 0.37 | 5.37 | 1.48 |
| 11 | Deepti Joshi | 9 | 1.18 | 2019 | 2026 | 8 | 246 | 27.33 | 22.22 | 4 | 0.333 | 5.70 | 1.30 |
| 11 | Eric Wiebe | 9 | 1.18 | 2018 | 2022 | 5 | 298 | 33.11 | 0 | 6 | 0.333 | 6.03 | 1.34 |
| 11 | Erik Barendsen | 9 | 1.18 | 2013 | 2023 | 6 | 285 | 31.67 | 0 | 9 | 0.333 | 6.37 | 2.12 |
| 11 | Jean Salac | 9 | 1.18 | 2019 | 2023 | 4 | 158 | 17.56 | 0 | 7 | 0.333 | 6.70 | 2.83 |
| 11 | Kyu Han Koh | 9 | 1.18 | 2010 | 2015 | 6 | 916 | 101.78 | 0 | 9 | 0.333 | 7.03 | 2.23 |

The 760 papers carry 1,756 author names. The most productive author,
Alexander Repenning, has 20 papers (2.6% of all papers), from 2010 to
2026; Diana M. Franklin, Maya Israel and Tiffany M. Barnes follow with
18 each. Counted fractionally the four are far apart: Repenning’s 20
papers are worth 7.57 papers, Israel’s 18 are worth 4.11, Franklin’s
3.63 and Barnes’s only 3.02, since Barnes writes in larger teams. The 10
most productive authors hold 5.4% of all authorships. Maya Israel and
Merijke Coenraad published their first paper here in 2020 and 2022.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``described``)`

![](authors_files/figure-html/authors-descriptives-plot-1.png)

## Trends

The share of each year’s papers that carry an author is tested for a
monotonic trend with the Mann-Kendall test (Mann, 1945), and the size of
the trend is Sen’s (1968) slope, in percentage points a year. The test
is repeated with the correction of Hamed and Rao (1998) for years that
depend on each other (`serial_p`, `holds`); the correction is computed
only when every year of the span has papers, so the ten authors with
most papers are followed from 2009 to 2026.

\
`followed`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"trends"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2009``, ``2026``)``)`\
`followed`

**The 10 most frequent authors by year, 2009 to 2026**

| year | name                | papers | percent | rank | citations_per_paper |
|-----:|:--------------------|-------:|--------:|-----:|--------------------:|
| 2009 | Alexander Repenning |      0 |       0 |      |                     |
| 2010 | Alexander Repenning |      2 |   11.76 |    1 |                 263 |
| 2011 | Alexander Repenning |      1 |    9.09 |    2 |                 203 |
| 2012 | Alexander Repenning |      1 |    9.09 |    1 |                  81 |
| 2013 | Alexander Repenning |      4 |   15.38 |    1 |               58.50 |
| 2014 | Alexander Repenning |      2 |       8 |    1 |               34.50 |
| 2015 | Alexander Repenning |      3 |   11.54 |    1 |               92.67 |
| 2016 | Alexander Repenning |      0 |       0 |      |                     |
| 2017 | Alexander Repenning |      1 |    2.50 |    1 |                  54 |
| 2018 | Alexander Repenning |      1 |    2.22 |    4 |                  93 |
| 2019 | Alexander Repenning |      1 |    1.41 |    6 |                  13 |
| 2020 | Alexander Repenning |      0 |       0 |      |                     |
| 2021 | Alexander Repenning |      2 |    2.78 |    3 |                   8 |
| 2022 | Alexander Repenning |      0 |       0 |      |                     |
| 2023 | Alexander Repenning |      0 |       0 |      |                     |
| 2024 | Alexander Repenning |      1 |    1.52 |    3 |                   4 |
| 2025 | Alexander Repenning |      0 |       0 |      |                     |
| 2026 | Alexander Repenning |      1 |    1.41 |    4 |                   0 |
| 2009 | Diana M. Franklin   |      0 |       0 |      |                     |
| 2010 | Diana M. Franklin   |      0 |       0 |      |                     |

*20 of 180 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "trends") is the table.*

**tests**

| name | papers | first_year | last_year | first_percent | last_percent | slope | slope_low | slope_high | tau | p_value | trend | serial_p | holds | odds_ratio | or_low | or_high |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|---:|:---|---:|---:|---:|
| Aman Kumar Yadav | 16 | 2009 | 2026 | 0 | 2.82 | 0.142 | 0 | 0.275 | 0.348 | 0.0613 | no trend shown | 0.0613 |  | 1.09 | 0.948 | 1.25 |
| Jennifer L. Albert | 11 | 2009 | 2026 | 0 | 2.82 | 0.138 | 0 | 0.193 | 0.565 | 0.00258 | rising | 0.00258 | yes | 1.12 | 0.998 | 1.27 |
| Maya Israel | 18 | 2009 | 2026 | 0 | 1.41 | 0.108 | 0 | 0.216 | 0.566 | 0.00317 | rising | 0.0354 | yes | 1.16 | 0.988 | 1.37 |
| Ashok Ram Basawapatna | 11 | 2009 | 2026 | 0 | 0 | 0 | -0.606 | 0 | -0.386 | 0.0459 | falling | 0.0459 | yes | 0.785 | 0.682 | 0.905 |
| Diana M. Franklin | 18 | 2009 | 2026 | 0 | 1.41 | 0 | 0 | 0.328 | 0.262 | 0.167 | no trend shown | 0.167 |  | 1.01 | 0.897 | 1.14 |
| Merijke Coenraad | 11 | 2009 | 2026 | 0 | 2.82 | 0 | 0 | 0.205 | 0.644 | 0.00102 | rising | 0.0619 | no | 1.59 | 1.30 | 1.96 |
| Nicholas Lytle | 10 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.0934 | 0.68 | no trend shown | 0.773 |  | 0.952 | 0.769 | 1.18 |
| Tiffany M. Barnes | 18 | 2009 | 2026 | 0 | 1.41 | 0 | -0.364 | 0.0879 | -0.0523 | 0.807 | no trend shown | 0.807 |  | 0.909 | 0.803 | 1.03 |
| Veronica Catete | 12 | 2009 | 2026 | 0 | 0 | 0 | 0 | 0 | 0.0467 | 0.847 | no trend shown | 0.847 |  | 0.943 | 0.797 | 1.12 |
| Alexander Repenning | 20 | 2009 | 2026 | 0 | 1.41 | -0.556 | -0.98 | 0 | -0.444 | 0.0147 | falling | 0.0147 | yes | 0.806 | 0.73 | 0.89 |

Three of the ten authors rise: Merijke Coenraad (p = 0.00102), Jennifer
L. Albert (p = 0.00258) and Maya Israel (p = 0.00317). The rises of
Albert and Israel hold after the correction. That of Coenraad does not
(`serial_p` 0.0619): once the dependence between the years is allowed
for, her trend is not shown. Two fall, and both falls hold: Alexander
Repenning, the most productive author, by 0.556 points a year (p =
0.0147), and Ashok Ram Basawapatna (p = 0.0459). Each author carries a
few papers a year at most, and most years are zero, so most slopes are
0. The odds ratio a year, from a logistic regression of the papers that
carry the author on the year, says the same of the clearest cases: its
interval lies below 1 for Repenning (0.806; 0.730 to 0.890) and
Basawapatna (0.785; 0.682 to 0.905) and above 1 for Coenraad (1.59; 1.30
to 1.96). The p-values are not adjusted for the ten tests.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``followed``)`

![](authors_files/figure-html/authors-trends-plot-1.png)

## Production over time

The production of an author is the papers and citations of each year,
for the ten authors with most papers. Citations per year divide the
citations of a paper by the years it has been out, so that older papers
do not win by age alone.

\
`produced`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"production"``, n ``=`` ``10``, current_year ``=`` ``2026``)`\
`produced`

**Production over time of the 10 authors with most papers, 2010 to
2026**

| author              | rank | year | papers | citations | citations_per_year |
|:--------------------|-----:|-----:|-------:|----------:|-------------------:|
| Alexander Repenning |    1 | 2010 |      2 |       526 |              30.94 |
| Alexander Repenning |    1 | 2011 |      1 |       203 |              12.69 |
| Alexander Repenning |    1 | 2012 |      1 |        81 |               5.40 |
| Alexander Repenning |    1 | 2013 |      4 |       234 |              16.71 |
| Alexander Repenning |    1 | 2014 |      2 |        69 |               5.31 |
| Alexander Repenning |    1 | 2015 |      3 |       278 |              23.17 |
| Alexander Repenning |    1 | 2017 |      1 |        54 |               5.40 |
| Alexander Repenning |    1 | 2018 |      1 |        93 |              10.33 |
| Alexander Repenning |    1 | 2019 |      1 |        13 |               1.62 |
| Alexander Repenning |    1 | 2021 |      2 |        16 |               2.67 |
| Alexander Repenning |    1 | 2024 |      1 |         4 |               1.33 |
| Alexander Repenning |    1 | 2026 |      1 |         0 |                  0 |
| Diana M. Franklin   |    2 | 2014 |      1 |        60 |               4.62 |
| Diana M. Franklin   |    2 | 2015 |      1 |        18 |               1.50 |
| Diana M. Franklin   |    2 | 2018 |      1 |        75 |               8.33 |
| Diana M. Franklin   |    2 | 2019 |      2 |       103 |              12.88 |
| Diana M. Franklin   |    2 | 2020 |      5 |       137 |              19.57 |
| Diana M. Franklin   |    2 | 2021 |      3 |        62 |              10.33 |
| Diana M. Franklin   |    2 | 2022 |      1 |        19 |               3.80 |
| Diana M. Franklin   |    2 | 2023 |      3 |        20 |                  5 |

*20 of 76 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "production") is the table.*

**papers**

| author | year | paper | title | source | doi | citations | citations_per_year |
|:---|---:|:---|:---|:---|:---|---:|---:|
| Alexander Repenning | 2026 | Alexander Repenning, 2026, ACM Transactions on Computing Education | Proxy-Based Programming: Making Programming More Accessible through Virtual, ... | ACM Transactions on Computing Education | 10.1145/3786759 | 0 | 0 |
| Alexander Repenning | 2024 | Alexander Repenning, 2024, Workshop in Primary and Secondary Computing Education | Escaping the Turing Tar-Pit with AI Programming Blocks | Workshop in Primary and Secondary Computing Education | 10.1145/3677619.3677646 | 4 | 1.33 |
| Alexander Repenning | 2021 | Alexander Repenning, 2021, ACM Technical Symposium on Computer Science Educat... | Computing Effect Sizes of a Science-first-then-didactics Computational Thinki... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/3408877.3432446 | 9 | 1.50 |
| Alexander Repenning | 2021 | Alexander Repenning, 2021, ACM Technical Symposium on Computer Science Educat... | Smacking Screws with Hammers: Experiencing Affordances of Block-based Program... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/3408877.3432444 | 7 | 1.17 |
| Alexander Repenning | 2019 | Ashok Ram Basawapatna, 2019, ACM Technical Symposium on Computer Science Educ... | The Zones of Proximal Flow Tutorial: Designing Computational Thinking Cliffha... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/3287324.3287361 | 13 | 1.62 |
| Alexander Repenning | 2018 | Anna Lamprou, 2018, ACM Conference on Innovation and Technology in Computer S... | Teaching how to teach computational thinking | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 10.1145/3197091.3197120 | 93 | 10.33 |
| Alexander Repenning | 2017 | Anna Lamprou, 2017, ACM Conference on Innovation and Technology in Computer S... | The Solothurn Project: Bringing Computer Science Education to Primary Schools... | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 10.1145/3059009.3059017 | 54 | 5.40 |
| Alexander Repenning | 2015 | Hilarie Nickerson, 2015, ACM Conference on International Computing Education ... | Grounding Computational Thinking Skill Acquisition Through Contextualized Ins... | ACM Conference on International Computing Education Research (ICER) | 10.1145/2787622.2787720 | 23 | 1.92 |
| Alexander Repenning | 2015 | Alexander Repenning, 2015, ACM Transactions on Computing Education | Scalable Game Design: A Strategy to Bring Systemic Computer Science Education... | ACM Transactions on Computing Education | 10.1145/2700517 | 229 | 19.08 |
| Alexander Repenning | 2015 | Ashok Ram Basawapatna, 2015, ACM Technical Symposium on Computer Science Educ... | Closing The Cyberlearning Loop: Enabling Teachers To Formatively Assess Stude... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2676723.2677269 | 26 | 2.17 |
| Alexander Repenning | 2014 | Kyu Han Koh, 2014, ACM Conference on Innovation and Technology in Computer Sc... | Early validation of computational thinking pattern analysis | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 10.1145/2591708.2591724 | 40 | 3.08 |
| Alexander Repenning | 2014 | Ashok Ram Basawapatna, 2014, ACM Technical Symposium on Computer Science Educ... | The consume - create spectrum: balancing convenience and computational thinki... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2538862.2538950 | 29 | 2.23 |
| Alexander Repenning | 2013 | Vicki E. Bennett, 2013, ACM Technical Symposium on Computer Science Education... | Computing creativity: divergence in computational thinking | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2445196.2445302 | 33 | 2.36 |
| Alexander Repenning | 2013 | Ashok Ram Basawapatna, 2013, ACM Conference on International Computing Educat... | The zones of proximal flow: guiding students through a space of computational... | ACM Conference on International Computing Education Research (ICER) | 10.1145/2493394.2493404 | 137 | 9.79 |
| Alexander Repenning | 2013 | Kyu Han Koh, 2013, ACM Technical Symposium on Computer Science Education (SIG... | Will it stick? exploring the sustainability of computational thinking educati... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2445196.2445372 | 33 | 2.36 |
| Alexander Repenning | 2013 | Ashok Ram Basawapatna, 2013, ACM Technical Symposium on Computer Science Educ... | The simulation creation toolkit: an initial exploration into making programmi... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2445196.2445346 | 31 | 2.21 |
| Alexander Repenning | 2012 | David Christopher Webb, 2012, ACM Technical Symposium on Computer Science Edu... | Toward an emergent theory of broadening participation in computer science edu... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2157136.2157191 | 81 | 5.40 |
| Alexander Repenning | 2011 | Ashok Ram Basawapatna, 2011, ACM Technical Symposium on Computer Science Educ... | Recognizing computational thinking patterns | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1953163.1953241 | 203 | 12.69 |
| Alexander Repenning | 2010 | Alexander Repenning, 2010, ACM Technical Symposium on Computer Science Educat... | Scalable game design and the development of a checklist for getting computati... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1734263.1734357 | 388 | 22.82 |
| Alexander Repenning | 2010 | Ashok Ram Basawapatna, 2010, ACM Conference on Innovation and Technology in C... | Using scalable game design to teach computer science from middle school to gr... | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 10.1145/1822090.1822154 | 138 | 8.12 |

*20 of 145 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "papers") is the table.*

The figure shows when each author was active. Alexander Repenning
published in 2010 and in nearly every year after, with his most cited
years at the start: the 2 papers of 2010 have 526 citations, 30.9 a
year. Ashok Ram Basawapatna was active from 2010 to 2021, Veronica
Catete and Nicholas Lytle around 2019, and Maya Israel and Merijke
Coenraad from 2020 and 2022 on. The authors of the first years are fewer
in the data, and their papers have had longer to be cited.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``produced``)`

![](authors_files/figure-html/authors-production-plot-1.png)

## h-index

The h-index of an author is the largest number $`h`$ of the author’s
papers that have each been cited at least $`h`$ times (Hirsch, 2005).
With the papers sorted by citations, most first, and $`c_r`$ the
citations of the paper of rank $`r`$,

``` math
h = \max \{\, r : c_r \ge r \,\} .
```

Beside it stand the g-index, the largest $`g`$ whose $`g`$ most cited
papers have at least $`g^2`$ citations together (Egghe, 2006); the
fractional h-index `h_frac`, computed on citations divided by the number
of authors (Koltun & Hafner, 2021); the m-index, $`h`$ divided by the
years since the first paper; and the i10-index, the papers with ten
citations or more.

\
`cited`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"hindex"``, n ``=`` ``15``, current_year ``=`` ``2026``)`\
`cited`

**h-index of authors: 15 of 1,756**

| name | h_index | h_frac | g_index | m_index | i10_index | citations | papers | first_year |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| Alexander Repenning | 15 | 10 | 20 | 0.882 | 16 | 1,571 | 20 | 2010 |
| Diana M. Franklin | 13 | 5 | 18 | 1 | 15 | 495 | 18 | 2014 |
| Tiffany M. Barnes | 11 | 6 | 18 | 0.688 | 11 | 669 | 18 | 2011 |
| Aman Kumar Yadav | 9 | 5 | 16 | 0.562 | 8 | 1,544 | 16 | 2011 |
| Veronica Catete | 9 | 4 | 12 | 0.692 | 8 | 465 | 12 | 2014 |
| Ashok Ram Basawapatna | 9 | 7 | 11 | 0.529 | 9 | 862 | 11 | 2010 |
| Kyu Han Koh | 9 | 7 | 9 | 0.529 | 9 | 916 | 9 | 2010 |
| Erik Barendsen | 9 | 4 | 9 | 0.643 | 8 | 285 | 9 | 2013 |
| Maya Israel | 8 | 4 | 16 | 1.14 | 8 | 256 | 18 | 2020 |
| Nicholas Lytle | 8 | 4 | 10 | 0.889 | 7 | 448 | 10 | 2018 |
| Amber Settle | 8 | 6 | 8 | 0.444 | 7 | 479 | 8 | 2009 |
| Yihuan Dong | 8 | 3 | 8 | 0.889 | 7 | 435 | 8 | 2018 |
| Mark Warschauer | 7 | 4 | 9 | 1.17 | 7 | 170 | 9 | 2021 |
| Jean Salac | 7 | 3 | 9 | 0.875 | 7 | 158 | 9 | 2019 |
| Leen-Kiat Soh | 7 | 5 | 8 | 0.389 | 7 | 196 | 8 | 2009 |

Alexander Repenning has the highest h-index, 15, with a g-index of 20
(as large as his papers can make it) and a fractional h-index of 10;
Diana M. Franklin follows with 13 and Tiffany M. Barnes with 11. Maya
Israel has 18 papers but an h-index of 8, since her papers are recent;
her m-index, 1.14, is second only to the 1.17 of Mark Warschauer, whose
first paper here is of 2021. Kyu Han Koh and Erik Barendsen have an
h-index of 9 on 9 papers: every one of their papers is cited at least 9
times. The indices count the papers of this corpus only, so they
describe each author within computational thinking in these venues, not
a career.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cited``)`

![](authors_files/figure-html/authors-hindex-plot-1.png)

## Places on the byline

An author can be the sole author of a paper, its first, its last, or in
the middle. The credit of an author follows the first-last-author
emphasis of Tscharntke et al. (2007): the first author takes 1, the last
author 1/2 and each author between them $`1/a`$ on a paper of $`a`$
authors, divided by their sum so that each paper gives away one unit of
credit. An author who is the first or the only author of a paper at
least once is a lead author (Milojević et al., 2018). Places on the
byline carry meaning only where authors are not listed alphabetically;
that check is in the chapter on authorship.

\
`placed`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"positions"``, n ``=`` ``15``)`\
`placed`

**Byline positions, flae-normalized counting: 15 of 1,756 authors**

| author | papers | credit | sole | first | last | middle | multi_authored | percent_first | percent_last | percent_middle | lead |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| Alexander Repenning | 20 | 6.94 | 2 | 4 | 5 | 9 | 18 | 22.22 | 27.78 | 50 | yes |
| Diana M. Franklin | 18 | 4.22 | 0 | 3 | 10 | 5 | 18 | 16.67 | 55.56 | 27.78 | yes |
| Maya Israel | 18 | 4.12 | 0 | 2 | 10 | 6 | 18 | 11.11 | 55.56 | 33.33 | yes |
| Tiffany M. Barnes | 18 | 2.50 | 0 | 0 | 8 | 10 | 18 | 0 | 44.44 | 55.56 | no |
| Aman Kumar Yadav | 16 | 4.82 | 0 | 6 | 5 | 5 | 16 | 37.50 | 31.25 | 31.25 | yes |
| Veronica Catete | 12 | 2.37 | 0 | 4 | 0 | 8 | 12 | 33.33 | 0 | 66.67 | yes |
| Ashok Ram Basawapatna | 11 | 4.42 | 0 | 7 | 2 | 2 | 11 | 63.64 | 18.18 | 18.18 | yes |
| Merijke Coenraad | 11 | 3.30 | 0 | 5 | 1 | 5 | 11 | 45.45 | 9.09 | 45.45 | yes |
| Jennifer L. Albert | 11 | 1.59 | 0 | 2 | 0 | 9 | 11 | 18.18 | 0 | 81.82 | yes |
| Nicholas Lytle | 10 | 2.04 | 0 | 3 | 1 | 6 | 10 | 30 | 10 | 60 | yes |
| Jean Salac | 9 | 4.16 | 1 | 6 | 0 | 2 | 8 | 75 | 0 | 25 | yes |
| Mark Warschauer | 9 | 2.17 | 0 | 0 | 9 | 0 | 9 | 0 | 100 | 0 | no |
| Kyu Han Koh | 9 | 2.08 | 0 | 2 | 2 | 5 | 9 | 22.22 | 22.22 | 55.56 | yes |
| Erik Barendsen | 9 | 1.86 | 0 | 1 | 3 | 5 | 9 | 11.11 | 33.33 | 55.56 | yes |
| Robin Jocius | 9 | 1.76 | 0 | 3 | 0 | 6 | 9 | 33.33 | 0 | 66.67 | yes |

The most productive authors hold different places. Mark Warschauer is
the last author on all 9 of his papers, and Tiffany M. Barnes never
first: she is last on 8 of her 18 papers and in the middle on 10. Ashok
Ram Basawapatna is first on 7 of 11 (63.6%), and Jean Salac first on 6
of her 8 papers with co-authors and sole author of one more. Credit
reorders the authors: Alexander Repenning takes most (6.94), Aman Kumar
Yadav 4.82 on 16 papers, and Barnes 2.50 on 18. Thirteen of the fifteen
are lead authors.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``placed``)`

![](authors_files/figure-html/authors-positions-plot-1.png)

## Dominance

The dominance factor of an author is the share of the author’s
multi-authored papers on which the author is first (Kumar & Kumar,
2008). It says who leads the teams an author works in and who mostly
joins them. Only authors who are first on at least one multi-authored
paper are read, the most productive of them shown.

\
`dominant`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"dominance"``, n ``=`` ``15``)`\
`dominant`

**Dominance factor of the 15 first authors with most papers**

| author | dominance_factor | papers | single_authored | multi_authored | first_authored | rank_papers | rank_dominance |
|:---|---:|---:|---:|---:|---:|---:|---:|
| Jean Salac | 0.75 | 9 | 1 | 8 | 6 | 10 | 1 |
| Ashok Ram Basawapatna | 0.636 | 11 | 0 | 11 | 7 | 6 | 2 |
| Merijke Coenraad | 0.455 | 11 | 0 | 11 | 5 | 6 | 3 |
| Aman Kumar Yadav | 0.375 | 16 | 0 | 16 | 6 | 4 | 4 |
| Veronica Catete | 0.333 | 12 | 0 | 12 | 4 | 5 | 5 |
| Deepti Joshi | 0.333 | 9 | 0 | 9 | 3 | 10 | 5 |
| Robin Jocius | 0.333 | 9 | 0 | 9 | 3 | 10 | 5 |
| Nicholas Lytle | 0.3 | 10 | 0 | 10 | 3 | 9 | 8 |
| Alexander Repenning | 0.222 | 20 | 2 | 18 | 4 | 1 | 9 |
| Kyu Han Koh | 0.222 | 9 | 0 | 9 | 2 | 10 | 9 |
| Jennifer L. Albert | 0.182 | 11 | 0 | 11 | 2 | 6 | 11 |
| Diana M. Franklin | 0.167 | 18 | 0 | 18 | 3 | 2 | 12 |
| Maya Israel | 0.111 | 18 | 0 | 18 | 2 | 2 | 13 |
| Eric Wiebe | 0.111 | 9 | 0 | 9 | 1 | 10 | 13 |
| Erik Barendsen | 0.111 | 9 | 0 | 9 | 1 | 10 | 13 |

Jean Salac leads 6 of her 8 multi-authored papers (0.75) and Ashok Ram
Basawapatna 7 of 11 (0.64). The authors with most papers lead few of
them: Alexander Repenning 4 of 18 (0.22), Diana M. Franklin 3 of 18
(0.17) and Maya Israel 2 of 18 (0.11). Tiffany M. Barnes and Mark
Warschauer, never first, are not in the table.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dominant``)`

![](authors_files/figure-html/authors-dominance-plot-1.png)

## Distribution of papers over authors

The distribution counts the authors with one paper, two papers and so
on, and summarises the papers per author.

\
`spread`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread`

**Papers per entry of authors: 1,756 entries, mean 1.54, median 1,
maximum 20**

| value | count | percent | cumulative_percent |
|------:|------:|--------:|-------------------:|
|     1 | 1,361 |   77.51 |              77.51 |
|     2 |   195 |   11.10 |              88.61 |
|     3 |    98 |    5.58 |              94.19 |
|     4 |    28 |    1.59 |              95.79 |
|     5 |    29 |    1.65 |              97.44 |
|     6 |    10 |   0.569 |              98.01 |
|     7 |    12 |   0.683 |              98.69 |
|     8 |     6 |   0.342 |              99.03 |
|     9 |     7 |   0.399 |              99.43 |
|    10 |     1 |  0.0569 |              99.49 |
|    11 |     3 |   0.171 |              99.66 |
|    12 |     1 |  0.0569 |              99.72 |
|    16 |     1 |  0.0569 |              99.77 |
|    18 |     3 |   0.171 |              99.94 |
|    20 |     1 |  0.0569 |                100 |

**summary**

| measure | value |
|:--------|------:|
| n       | 1,756 |
| mean    |  1.54 |
| sd      |  1.54 |
| median  |     1 |
| q25     |     1 |
| q75     |     1 |
| p90     |     3 |
| p99     |     8 |
| max     |    20 |

Of the 1,756 authors, 1,361 (77.5%) have one paper and 195 (11.1%) two;
the mean is 1.54 papers and the median 1. Ninety-nine percent of the
authors have 8 papers or fewer, and one has 20. Most people who write on
computational thinking in these venues do so once. The fit of Lotka’s
law to this distribution is in the chapter on authorship.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](authors_files/figure-html/authors-distribution-plot-1.png)

The caption of the figure says what is left out: 23 of the 1,756
authors, with 8 to 20 papers, are not drawn; the figure draws the
smallest values, which hold up to 99% of the authors.

## Concentration

The concentration of the authorships over the authors is measured by the
Gini coefficient, the area between the Lorenz curve and the line of
equal shares, doubled (Gini, 1912; Lorenz, 1905); by the share held by
the top 1, 5 and 10 percent of authors; and by the fewest authors who
hold half of the authorships.

\
`concentrated`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"concentration"``)`\
`concentrated`

**Concentration of authors: 1,756 entries, 2,702 appearances**

| measure                  |   value |
|:-------------------------|--------:|
| entries                  |   1,756 |
| papers                   |   2,702 |
| gini                     |   0.305 |
| hhi                      | 0.00114 |
| effective_entries        |  876.45 |
| top_1_percent_share      |    7.99 |
| top_5_percent_share      |   22.24 |
| top_10_percent_share     |   32.53 |
| entries_for_half         |     405 |
| percent_entries_for_half |   23.06 |

The Gini coefficient is 0.305. The top 1% of the authors hold 7.99% of
the 2,702 authorships, the top 5% hold 22.24% and the top 10% hold
32.53%, and 405 authors (23.06%) hold half of them. The Gini is moderate
because 77.5% of the authors are tied at one paper: the Lorenz curve is
a straight line over them and bends only for the 22.5% of the authors
with more (see the thresholds below).

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``concentrated``)`

![](authors_files/figure-html/authors-concentration-plot-1.png)

## Thresholds

The thresholds count the authors with at least 1, 2, 5, 10, 20, 50 and
100 papers, and the share of all authorships they hold.

\
`counted`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"thresholds"``)`\
`counted`

**Authors with at least n papers: 1,756 entries, 2,702 appearances**

| min_papers | entries | percent_entries | papers | percent_total |
|-----------:|--------:|----------------:|-------:|--------------:|
|          1 |   1,756 |             100 |  2,702 |           100 |
|          2 |     395 |           22.49 |  1,341 |         49.63 |
|          5 |      74 |            4.21 |    545 |         20.17 |
|         10 |      10 |           0.569 |    145 |          5.37 |
|         20 |       1 |          0.0569 |     20 |          0.74 |
|         50 |       0 |               0 |      0 |             0 |
|        100 |       0 |               0 |      0 |             0 |

The 395 authors with two papers or more, 22.5% of all, hold 49.6% of the
authorships. The 74 with five or more (4.2%) hold 20.2%, the 10 with ten
or more hold 5.4%, and one author reaches 20. No author has 50 papers on
the topic in these venues.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``counted``)`

![](authors_files/figure-html/authors-thresholds-plot-1.png)

## Combinations

The combinations count the papers that carry each set of the eight most
productive authors: a paper with two of them and none of the other six
counts once, for that pair, and not for each author. The figure is an
UpSet plot (Lex et al., 2014): bars for the papers of each set above a
matrix of dots that marks its authors.

\
`together`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"combinations"``)`\
`together`

**Combinations of the 8 most frequent authors: 12 of 12, in 93 papers**

| rank | combination | entries | papers | percent_papers |
|---:|:---|---:|---:|---:|
| 1 | Diana M. Franklin | 1 | 17 | 2.24 |
| 2 | Maya Israel | 1 | 16 | 2.11 |
| 3 | Aman Kumar Yadav | 1 | 15 | 1.97 |
| 4 | Alexander Repenning + Ashok Ram Basawapatna | 2 | 11 | 1.45 |
| 5 | Alexander Repenning | 1 | 9 | 1.18 |
| 6 | Tiffany M. Barnes + Veronica Catete | 2 | 8 | 1.05 |
| 7 | Jennifer L. Albert | 1 | 5 | 0.658 |
| 8 | Tiffany M. Barnes | 1 | 4 | 0.526 |
| 8 | Tiffany M. Barnes + Veronica Catete + Jennifer L. Albert | 3 | 4 | 0.526 |
| 10 | Tiffany M. Barnes + Jennifer L. Albert | 2 | 2 | 0.263 |
| 11 | Diana M. Franklin + Maya Israel | 2 | 1 | 0.132 |
| 11 | Maya Israel + Aman Kumar Yadav | 2 | 1 | 0.132 |

The eight authors appear on 93 papers. Diana M. Franklin (17), Maya
Israel (16) and Aman Kumar Yadav (15) write almost all of their papers
without the other seven. Alexander Repenning and Ashok Ram Basawapatna
write 11 papers together, more than Repenning writes without him (9):
every paper of Basawapatna has Repenning on it. Tiffany M. Barnes,
Veronica Catete and Jennifer L. Albert form the other group, with 8
papers of Barnes and Catete and 4 of all three.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``together``)`

![](authors_files/figure-html/authors-combinations-plot-1.png)

## Timing

The timing of an author is the first quartile, the median and the third
quartile of the years of the author’s papers. The authors are sorted by
their median year, and for each median year the five with most papers
are kept, with two papers at least.

\
`timed`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"timing"``)`\
`#> trend_topics: 20 of 1,756 terms shown; left out: 1,662 beyond n_per_year = 5 in their median year, 9 below min_freq = 2, 0 outside median_years 2007 to 2026, 65 beyond n = 20`\
`timed`

**Trend topics of authors: 20 terms, median years 2010 to 2024**

| term                     | frequency | year_q1 | year_median | year_q3 | rank |
|:-------------------------|----------:|--------:|------------:|--------:|-----:|
| Amber Settle             |         8 |    2010 |        2010 |    2012 |    1 |
| Kyu Han Koh              |         9 |    2012 |        2013 |    2014 |    1 |
| Alexander Repenning      |        20 |    2013 |        2014 |    2018 |    1 |
| Ashok Ram Basawapatna    |        11 |    2013 |        2014 |    2017 |    2 |
| Erik Barendsen           |         9 |    2014 |        2015 |    2021 |    1 |
| Christina Gardner-McCune |         8 |    2017 |        2017 |    2021 |    1 |
| Leen-Kiat Soh            |         8 |    2015 |        2018 |    2019 |    1 |
| Tiffany M. Barnes        |        18 |    2017 |        2019 |    2020 |    1 |
| Veronica Catete          |        12 |    2019 |        2019 |    2020 |    2 |
| Nicholas Lytle           |        10 |    2019 |        2019 |    2020 |    3 |
| Eric Wiebe               |         9 |    2019 |        2019 |    2020 |    4 |
| Diana M. Franklin        |        18 |    2019 |        2020 |    2022 |    1 |
| Jean Salac               |         9 |    2020 |        2020 |    2021 |    2 |
| Maya Israel              |        18 |    2021 |        2022 |    2024 |    1 |
| Aman Kumar Yadav         |        16 |    2021 |        2022 |    2024 |    2 |
| Jennifer L. Albert       |        11 |    2020 |        2022 |    2024 |    3 |
| Deepti Joshi             |         9 |    2020 |        2022 |    2024 |    4 |
| Mark Warschauer          |         9 |    2021 |        2022 |    2023 |    5 |
| Merijke Coenraad         |        11 |    2024 |        2024 |    2025 |    1 |
| Kyle M. Dunbar           |         8 |    2024 |        2024 |    2025 |    2 |

**terms**

| term | frequency | year_q1 | year_median | year_q3 | rank | status |
|:---|---:|---:|---:|---:|---:|:---|
| Thomas J. Cortina | 3 | 2007 | 2007 | 2007 | 1 | beyond_n |
| Jeannette M. Wing | 1 | 2007 | 2007 | 2007 | 2 | below_min_freq |
| Lenore Blum | 1 | 2007 | 2007 | 2007 | 3 | below_min_freq |
| Peter B. Henderson | 1 | 2007 | 2007 | 2007 | 4 | below_min_freq |
| Joan Peckham | 3 | 2009 | 2009 | 2010 | 1 | beyond_n |
| Owen L. Astrachan | 3 | 2009 | 2009 | 2010 | 2 | beyond_n |
| Antony L. Hosking | 1 | 2009 | 2009 | 2009 | 3 | below_min_freq |
| Ashok K. Samal | 1 | 2009 | 2009 | 2009 | 4 | below_min_freq |
| Brian Moore | 1 | 2009 | 2009 | 2009 | 5 | below_min_freq |
| Christoph M. Hoffmann | 1 | 2009 | 2009 | 2009 | 6 | beyond_n_per_year |
| Eric S. Roberts | 1 | 2009 | 2009 | 2009 | 7 | beyond_n_per_year |
| Etsuko N. Moriyama | 1 | 2009 | 2009 | 2009 | 8 | beyond_n_per_year |
| George E. Meyer | 1 | 2009 | 2009 | 2009 | 9 | beyond_n_per_year |
| George Fletcher | 1 | 2009 | 2009 | 2009 | 10 | beyond_n_per_year |
| Harriet G. Taylor | 1 | 2009 | 2009 | 2009 | 11 | beyond_n_per_year |
| Hong Qin | 1 | 2009 | 2009 | 2009 | 12 | beyond_n_per_year |
| James Jian Qiang Lu | 1 | 2009 | 2009 | 2009 | 13 | beyond_n_per_year |
| Lillian N Cassel | 1 | 2009 | 2009 | 2009 | 14 | beyond_n_per_year |
| Mark P. Haugan | 1 | 2009 | 2009 | 2009 | 15 | beyond_n_per_year |
| Sridhara Potluri | 1 | 2009 | 2009 | 2009 | 16 | beyond_n_per_year |

*20 of 1,756 rows shown; knitr::knit_print(x, n = "all") shows every
row, get_results(x, "terms") is the table.*

The median years run from 2010, for Amber Settle, to 2024, for Merijke
Coenraad and Kyle M. Dunbar. Kyu Han Koh, Alexander Repenning and Ashok
Ram Basawapatna have their median in 2013 and 2014; Tiffany M. Barnes,
Veronica Catete, Nicholas Lytle and Eric Wiebe in 2019; and Maya Israel,
Aman Kumar Yadav, Jennifer L. Albert, Deepti Joshi and Mark Warschauer
in 2022. Each period of the field has its own most active authors, and
for 13 of the 20 the middle half of their papers lies within three
years.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``timed``)`

![](authors_files/figure-html/authors-timing-plot-1.png)

## Mobility: migrants and travellers

An author moves when the affiliation on the papers changes from one
country to another. The countries of an author are read year by year,
and those of the first year are the origin. Following Robinson-Garcia et
al. (2019), a **migrant** is later affiliated, in at least one year,
without any country of the origin: the tie with it is broken. A
**traveller** adds a country while every year keeps one of the origin;
the traveller is directional when the origin is one country and
non-directional when the first year already holds several. Only authors
with two or more papers are read, since one paper shows no move. An
author is followed by the identifier OpenAlex gives; an author with no
identifier is followed by the name, and `by_name = FALSE` leaves such
authors out.

\
`moved`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"mobility"``)`\
`` #> author_mobility: 371 authors with 2 or more papers read, 368 followed by their identifiers and 3 by name only, having no identifier: two people who share a name cannot be told apart (`by_name = FALSE` leaves them out) ``\
`moved`

**Mobility of authors between countries: 9 migrants and 9 travellers
among 371 authors with 2 or more papers**

| rank | name | type | direction | origin | destination | destinations | first_year | move_year | last_year | papers | places | returned | followed_by |
|---:|:---|:---|:---|:---|:---|:---|---:|---:|---:|---:|---:|:---|:---|
| 1 | Alexander Repenning | migrant |  | United States | Switzerland | Switzerland | 2010 | 2017 | 2026 | 20 | 2 | no | identifier |
| 2 | Matti Tedre | migrant |  | Sweden | Finland | Finland | 2016 | 2020 | 2022 | 5 | 2 | no | identifier |
| 3 | Korbinian Moeller | traveller | directional | Germany | United Kingdom | United Kingdom | 2019 | 2020 | 2023 | 4 | 2 |  | identifier |
| 3 | Linda Mannila | traveller | directional | Sweden | Finland | Finland | 2017 | 2025 | 2026 | 4 | 2 |  | identifier |
| 3 | Manuel Ninaus | migrant |  | Germany | Austria | Austria | 2019 | 2023 | 2023 | 4 | 2 | no | identifier |
| 3 | Michael Lodi | traveller | directional | Italy | France | France | 2017 | 2019 | 2019 | 4 | 2 |  | identifier |
| 7 | Ferenc Kemeny | traveller | directional | Austria | Hungary | Hungary | 2020 | 2022 | 2025 | 3 | 2 |  | identifier |
| 7 | Karin Landerl | traveller | directional | Austria | Australia | Australia | 2020 | 2022 | 2025 | 3 | 2 |  | identifier |
| 7 | Solomon Sunday Oyelere | migrant |  | Finland | Sweden | Sweden | 2019 | 2021 | 2021 | 3 | 2 | no | identifier |
| 7 | Yifan Zhang | migrant |  | United States | China | China | 2021 | 2025 | 2025 | 3 | 2 | no | identifier |
| 11 | Bernadette Spieler | migrant |  | Germany | Switzerland | Switzerland | 2020 | 2022 | 2022 | 2 | 2 | no | identifier |
| 11 | Bhagya Munasinghe | traveller | directional | New Zealand | Sri Lanka | Sri Lanka | 2021 | 2023 | 2023 | 2 | 2 |  | identifier |
| 11 | Konstantinos Chorianopoulos | migrant |  | Norway | Greece | Greece | 2015 | 2019 | 2019 | 2 | 2 | no | identifier |
| 11 | Liina Malva | traveller | nondirectional | Estonia; Germany |  |  | 2024 |  | 2026 | 2 | 2 |  | identifier |
| 11 | Marika Parviainen | traveller | directional | Finland | Lithuania | Lithuania | 2023 | 2026 | 2026 | 2 | 2 |  | identifier |
| 11 | Martina Landman | migrant |  | Austria | United Kingdom | United Kingdom | 2023 | 2026 | 2026 | 2 | 2 | no | identifier |
| 11 | Melike Aslan-Unlu | migrant |  | United Kingdom | Turkey | Turkey | 2024 | 2026 | 2026 | 2 | 2 | no | identifier |
| 11 | Mohammed Saqr | traveller | nondirectional | Finland; Sweden |  |  | 2021 |  | 2025 | 2 | 2 |  | identifier |

**types**

| type       | direction      | authors | percent |
|:-----------|:---------------|--------:|--------:|
| not mobile |                |     353 |   95.15 |
| migrant    |                |       9 |    2.43 |
| traveller  | directional    |       7 |    1.89 |
| traveller  | nondirectional |       2 |   0.539 |

**flows**

| from           | to             | migrants | travellers | authors |
|:---------------|:---------------|---------:|-----------:|--------:|
| Sweden         | Finland        |        1 |          1 |       2 |
| Austria        | Australia      |        0 |          1 |       1 |
| Austria        | Hungary        |        0 |          1 |       1 |
| Austria        | United Kingdom |        1 |          0 |       1 |
| Finland        | Lithuania      |        0 |          1 |       1 |
| Finland        | Sweden         |        1 |          0 |       1 |
| Germany        | Austria        |        1 |          0 |       1 |
| Germany        | Switzerland    |        1 |          0 |       1 |
| Germany        | United Kingdom |        0 |          1 |       1 |
| Italy          | France         |        0 |          1 |       1 |
| New Zealand    | Sri Lanka      |        0 |          1 |       1 |
| Norway         | Greece         |        1 |          0 |       1 |
| United Kingdom | Turkey         |        1 |          0 |       1 |
| United States  | China          |        1 |          0 |       1 |
| United States  | Switzerland    |        1 |          0 |       1 |

**places**

| place | authors | not_mobile | emigrants | immigrants | travellers_out | travellers_in | net |
|:---|---:|---:|---:|---:|---:|---:|---:|
| United States | 216 | 214 | 2 | 0 | 0 | 0 | -2 |
| Germany | 20 | 16 | 2 | 0 | 1 | 0 | -2 |
| Netherlands | 14 | 14 | 0 | 0 | 0 | 0 | 0 |
| Finland | 13 | 8 | 1 | 1 | 1 | 1 | 0 |
| Ireland | 13 | 13 | 0 | 0 | 0 | 0 | 0 |
| United Kingdom | 11 | 8 | 1 | 1 | 0 | 1 | 0 |
| Austria | 10 | 6 | 1 | 1 | 2 | 0 | 0 |
| Chile | 9 | 9 | 0 | 0 | 0 | 0 | 0 |
| Italy | 7 | 6 | 0 | 0 | 1 | 0 | 0 |
| New Zealand | 7 | 6 | 0 | 0 | 1 | 0 | 0 |
| Sweden | 7 | 3 | 1 | 1 | 1 | 0 | 0 |
| Turkey | 7 | 6 | 0 | 1 | 0 | 0 | 1 |
| Spain | 6 | 6 | 0 | 0 | 0 | 0 | 0 |
| Brazil | 5 | 5 | 0 | 0 | 0 | 0 | 0 |
| Lithuania | 5 | 4 | 0 | 0 | 0 | 1 | 0 |
| Denmark | 4 | 4 | 0 | 0 | 0 | 0 | 0 |
| Greece | 4 | 3 | 0 | 1 | 0 | 0 | 1 |
| Switzerland | 4 | 2 | 0 | 2 | 0 | 0 | 2 |
| Estonia | 3 | 2 | 0 | 0 | 0 | 0 | 0 |
| Israel | 3 | 3 | 0 | 0 | 0 | 0 | 0 |
| Japan | 3 | 3 | 0 | 0 | 0 | 0 | 0 |
| Singapore | 3 | 3 | 0 | 0 | 0 | 0 | 0 |
| Australia | 2 | 1 | 0 | 0 | 0 | 1 | 0 |
| Canada | 2 | 2 | 0 | 0 | 0 | 0 | 0 |
| China | 2 | 1 | 0 | 1 | 0 | 0 | 1 |
| Taiwan | 2 | 2 | 0 | 0 | 0 | 0 | 0 |
| Belgium | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| Colombia | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| France | 1 | 0 | 0 | 0 | 0 | 1 | 0 |
| Hungary | 1 | 0 | 0 | 0 | 0 | 1 | 0 |
| Malta | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| Norway | 1 | 0 | 1 | 0 | 0 | 0 | -1 |
| Sri Lanka | 1 | 0 | 0 | 0 | 0 | 1 | 0 |

The message says how the authors were followed: 371 authors with two or
more papers were read, 368 by their identifiers and 3 by name only, and
two people who share a name cannot be told apart. The column
`followed_by` says which for every author listed; all 18 mobile authors
are followed by their identifier. Of the 371 authors, 353 (95.2%) stay
in one country, 9 are migrants and 9 travellers, 7 of them directional.
Among the migrants are Alexander Repenning, from the United States to
Switzerland in 2017, and Matti Tedre, from Sweden to Finland in 2020. A
move is dated by the first paper from the new country, and only what the
papers of this topic show is seen.

The figure of the mobility is the flows between countries, migrants and
travellers apart.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``)`

![](authors_files/figure-html/authors-mobility-plot-1.png)

Every flow but one has a single author; Sweden to Finland has two, a
migrant and a traveller. The two non-directional travellers have no one
origin and are in no flow, as the caption says.

The same flows are drawn on a map of the world: each arrow is a flow, as
wide as its authors, dashed where it leaves and solid where it arrives,
and each country is shaded by its migrants in less its migrants out.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``, type ``=`` ``"map"``)`

![](authors_files/figure-html/authors-mobility-map-1.png)

The United States and Germany each lose 2 migrants, and Switzerland
gains 2 (table `places`). Most of the flows run between the countries of
Europe, where the arrows lie close together at the scale of the world;
the table of flows above is the exact record.

## The authors in one call

The core analyses are also run together:
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md)
with the data alone runs the description, the trends, the production and
the h-index and returns them in one result; `analysis = "all"` runs all
twelve.

\
`whole`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``)`\
`whole`\
`#> authors(): 4 analyses`\
`#>   descriptives   20 rows`\
`#>   trends         400 rows`\
`#>   production     131 rows`\
`#>   hindex         20 rows`\
`#> Take a table with get_results(x, analysis = "descriptives")`

The figures of the core analyses together:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](authors_files/figure-html/authors-plot-1.png)![](authors_files/figure-html/authors-plot-2.png)![](authors_files/figure-html/authors-plot-3.png)![](authors_files/figure-html/authors-plot-4.png)

## Every table and figure of the authors

Every table and every figure of the authors is taken from the one result
of
[`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
in the same way.

\
`# Run: authors(data, analysis = )`\
`whole`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``)``                                  ``# the four core analyses`\
`whole`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"all"``)``                ``# all twelve analyses`\
`whole`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``)``        ``# all twelve; n, span and remove go to each`\
`cited`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"hindex"``, n ``=`` ``15``)``     ``# one analysis, with its own arguments`\
`whole`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, plot ``=`` ``TRUE``)``                     ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                                  ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"descriptives"``)``                       ``# papers, years, citations, h-index of each author`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``)``                             ``# each author's papers and share of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trends"``, table ``=`` ``"tests"``)``            ``# one row per author: Sen's slope, Mann-Kendall test, trend`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"production"``)``                         ``# papers and citations of each author and year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"production"``, table ``=`` ``"papers"``)``       ``# the papers of each followed author`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"hindex"``)``                             ``# h, fractional h, g, m and i10 of each author`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"positions"``)``                          ``# sole, first, middle and last papers, and credit`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"dominance"``)``                          ``# the dominance factor of each author`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``)``                       ``# authors with 1, 2, 3 ... papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``, table ``=`` ``"summary"``)``    ``# mean, median, quantiles of papers per author`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"concentration"``)``                      ``# Gini, HHI, top shares, authors for half`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"thresholds"``)``                         ``# authors with at least 1, 2, 5 ... papers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"combinations"``)``                       ``# the papers of each set of the leading authors`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``)``                             ``# the quartiles of the years of each author shown`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"timing"``, table ``=`` ``"terms"``)``            ``# every author, with why it is shown or not`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"mobility"``)``                           ``# one row per mobile author`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"mobility"``, table ``=`` ``"types"``)``          ``# authors not mobile, migrants and travellers`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"mobility"``, table ``=`` ``"flows"``)``          ``# one row per pair of countries`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"mobility"``, table ``=`` ``"places"``)``         ``# one row per country: emigrants, immigrants, net`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                         ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"descriptives"``)``                              ``# papers of the leading authors`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trends"``)``                                    ``# papers of each followed author, year by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"production"``)``                                ``# the years of each author, by papers and citations`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"hindex"``)``                                    ``# h-index and g-index`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"positions"``)``                                 ``# places on the byline`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"dominance"``)``                                 ``# the dominance factor`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"distribution"``)``                              ``# authors by papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"concentration"``)``                             ``# the Lorenz curve`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"thresholds"``)``                                ``# shares of authors and authorships above each threshold`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"combinations"``)``                              ``# the UpSet plot`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"timing"``)``                                    ``# the quartiles of the years of each author`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"mobility"``)``                                  ``# the flows between countries`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"mobility"``, type ``=`` ``"map"``)``                    ``# the flows on a map of the world`

## References

Apiola, M., López-Pernas, S., & Saqr, M. (Eds.). (2023). *Past, present
and future of computing education research: A global perspective*.
Springer. <https://doi.org/10.1007/978-3-031-25336-2>

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Bobrowicz, K., López-Pernas, S., Teuber, Z., Saqr, M., & Greiff, S.
(2024). Prospects in the field of learning and individual differences:
Examining the past to forecast the future using bibliometrics. *Learning
and Individual Differences, 109*, 102399.
<https://doi.org/10.1016/j.lindif.2023.102399>

Egghe, L. (2006). Theory and practise of the g-index. *Scientometrics,
69*(1), 131–152. <https://doi.org/10.1007/s11192-006-0144-7>

Gini, C. (1912). *Variabilità e mutabilità*. Tipografia di Paolo
Cuppini.

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1–4), 182–196.
<https://doi.org/10.1016/S0022-1694(97)00125-X>

Hirsch, J. E. (2005). An index to quantify an individual’s scientific
research output. *Proceedings of the National Academy of Sciences,
102*(46), 16569–16572. <https://doi.org/10.1073/pnas.0507655102>

Koltun, V., & Hafner, D. (2021). The h-index is no longer an effective
correlate of scientific reputation. *PLOS ONE, 16*(6), e0253397.
<https://doi.org/10.1371/journal.pone.0253397>

Kumar, S., & Kumar, S. (2008). Collaboration in research productivity in
oil seed research institutes of India. In *Proceedings of the Fourth
International Conference on Webometrics, Informetrics and
Scientometrics*.

Lex, A., Gehlenborg, N., Strobelt, H., Vuillemot, R., & Pfister, H.
(2014). UpSet: Visualization of intersecting sets. *IEEE Transactions on
Visualization and Computer Graphics, 20*(12), 1983–1992.
<https://doi.org/10.1109/TVCG.2014.2346248>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Lorenz, M. O. (1905). Methods of measuring the concentration of wealth.
*Publications of the American Statistical Association, 9*(70), 209–219.
<https://doi.org/10.1080/15225437.1905.10503443>

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245–259. <https://doi.org/10.2307/1907187>

Milojević, S., Radicchi, F., & Walsh, J. P. (2018). Changing
demographics of scientific careers: The rise of the temporary workforce.
*Proceedings of the National Academy of Sciences, 115*(50), 12616–12623.
<https://doi.org/10.1073/pnas.1800478115>

Price, D. J. de S. (1963). *Little science, big science*. Columbia
University Press.

Robinson-Garcia, N., Sugimoto, C. R., Murray, D., Yegros-Yegros, A.,
Larivière, V., & Costas, R. (2019). The many faces of mobility: Using
bibliometric data to measure the movement of scientists. *Journal of
Informetrics, 13*(1), 50–63. <https://doi.org/10.1016/j.joi.2018.11.002>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education:
A travelogue through five decades. *IEEE Access, 10*, 32361–32380.
<https://doi.org/10.1109/ACCESS.2022.3159674>

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall’s tau. *Journal of the American Statistical Association,
63*(324), 1379–1389. <https://doi.org/10.1080/01621459.1968.10480934>

Tscharntke, T., Hochberg, M. E., Rand, T. A., Resh, V. H., & Krauss, J.
(2007). Author sequence and credit for contributions in multiauthored
publications. *PLoS Biology, 5*(1), e18.
<https://doi.org/10.1371/journal.pbio.0050018>
