# Cited references: the knowledge base of a field

The reference list of a paper names the earlier works on which it
builds. Taken over all the papers of a field, the reference lists
describe the literature the field draws on: its knowledge base. Garfield
(1955) built the citation index on this record, and Price (1965)
distinguished in it a small and recent part that new papers cite
densely, the research front, from the larger body of older work that is
cited rarely. The analysis of cited references asks which works a field
cites, how old they are, from which years its roots come, how evenly its
citations are spread over the works, how fast the set of cited works
changes, and how the citations to single works rise and fall.

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, as applied to
computing education research (Apiola et al., 2022; Apiola et al., 2023)
and to other fields (Saqr et al., 2022; Bobrowicz et al., 2024). Its
data are the literature on computational thinking in the venues of
computing education research, the subject of the scientometric study of
Saqr, Ng, Oyelere and Tedre (2021). The citations that the papers of the
corpus receive are the subject of the chapter on citations; this chapter
is about the works they cite.

Everything in this chapter is one subject, the cited references, and is
run in one way:
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md)
with the data runs the core analyses of the cited references, and
`analysis =` names one of them.

\
`whole`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``)``                        ``# the core analyses of the references, together`\
`aged`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"age"``)``       ``# one analysis of the references`\
`aged``                                           ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``aged``)``                                     ``# its figure`

The arguments of
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper, with their cited references | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `analysis` | Which analyses to run | `"core"` (the default: `"ranking"`, `"age"`, `"years"`), `"all"`, or one or more of `"ranking"`, `"age"`, `"years"`, `"periods"`, `"concentration"`, `"turnover"`, `"survival"`, `"bursts"`, `"trajectories"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n` alone | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last citing year read, as `c(2010, 2026)` | every year |
| every one but `"periods"` and `"turnover"` | `n` | How many entries are listed, most cited first, or how many rows of a long table are printed; `Inf` or `"all"` for every one | 20 |
| every one but `"ranking"` and `"years"` | `identity` | How a cited work is known: `"work"` (first author, year and first page) or `"text"` (the reference as written) | `"work"` |
| `"ranking"` | `field` | What is ranked: `"article"` (the works), `"author"` or `"source"` | `"article"` |
|  | `authors` | With `field = "author"`: every author of a reference, or `"first"` | `"all"` |
|  | `remove` | Values left out of the count | none |
| `"age"` | `recent` | The age up to which a reference is recent, for Price’s index | 5 |
|  | `old` | The age from which a reference is old | 10 |
|  | `window` | The largest age counted | 100 |
| `"years"` | `cited_span` | The first and the last cited year shown | every year |
|  | `median_window` | The five years of the median: `"centered"` or `"backward"` | `"centered"` |
| `"periods"` | `width` | The citing years of each period | 5 |
|  | `n` | Its own meaning here: how many of the largest deviations of a period are its peaks | 10 |
|  | `cited_span` | The first and the last cited year read | every year |
| `"concentration"` | `share` | The shares of the most cited works whose part of the citations is given | `c(0.001, 0.01, 0.1)` |
| `"turnover"` | `window` | How many years before and after count as “before” and “later” | all of them |
|  | `n` | Its own meaning here: how many of the most cited works of a year enter the rank correlation | 50 |
| `"survival"` | `buffer` | The last years of the data in which a last citation is not yet an end | 3 |
|  | `min_citations` | The fewest citing papers a work needs to be followed | 1 |
|  | `conf_level` | The level of the intervals | 0.95 |
| `"bursts"` | `s` | How many times the base rate the burst state is | 2 |
|  | `gamma` | The cost of entering a burst | 1 |
|  | `min_citations` | The fewest citing papers a work needs to be searched | 10 |
| `"trajectories"` | `min_citations` | The fewest citing papers a work needs to be given a type | 10 |

## Data and corpus

The data are the papers on computational thinking published from 2007 to
2026 in the venues of computing education research, as OpenAlex holds
them (Priem et al., 2022); the dataset `computational_thinking` ships
with the package. OpenAlex gives the references of a paper as the
identifiers of the cited works, such as `W2130736456`, which carry no
author or year. When the data was built,
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)
looked each cited work up on OpenAlex and wrote it as a reference: first
author, year, source, volume, first page and DOI, as in “Wing JM, 2006,
Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215”. The
call needs the network and is not run here; the identifiers as exported
are kept in the column `references_raw`.

\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"works.jsonl"``, format ``=`` ``"openalex_json"``)``   ``# references as OpenAlex identifiers`\
`papers`` ``<-`` `[`reference_resolve`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)`(``papers``)``                             ``# each identifier written as a reference`

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

The messages printed with the first two analyses below count what the
data holds: 745 of the 760 papers have references, 17,873 in all, to
10,088 distinct works, and 396 references have no year. A cited work for
which OpenAlex gave no usable description keeps its identifier as
exported; the ranking below shows one, `W7097357612`, cited by 52
papers, with no author and no year. Every analysis that needs the year
of a cited work leaves such references out. One piece of a reference
list names no work and is left out, as the message of the ranking says.
The resolved references name the first author only, and a name is
written as OpenAlex writes it. The analyses from the age on know a cited
work by its first author, its year and its first page, as the CRExplorer
does (Thor et al., 2016), so that references written in two ways that
agree in these are one work.

## Ranking

The most cited works are the core of the knowledge base (Garfield,
1955). `citations` counts the appearances of a work and `papers` the
citing papers; two references are one work when they differ only in
capitals and spacing.

\
`ranked`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"ranking"``, n ``=`` ``15``)`\
`#> reference_ranking: 15 of 760 papers have no references`\
`#> cited_references: 1 pieces name no work (no comma or no word), such as "Kieran C" (1 appearances), left out`\
`ranked`

**Most cited references: 15 of 10,089, in the references of 745 papers**

| rank | reference | first_author | year | doi | citations | papers | percent_papers |
|---:|:---|:---|---:|:---|---:|---:|---:|
| 1 | Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215 | WING J M | 2006 | 10.1145/1118178.1118215 | 339 | 339 | 45.50 |
| 2 | Grover S, 2013, Educational Researcher, V42, P38, DOI 10.3102/0013189x12463051 | GROVER S | 2013 | 10.3102/0013189X12463051 | 133 | 133 | 17.85 |
| 3 | Barr V, 2011, ACM Inroads, V2, P48, DOI 10.1145/1929887.1929905 | BARR V | 2011 | 10.1145/1929887.1929905 | 106 | 106 | 14.23 |
| 4 | Shute VJ, 2017, Educational Research Review, V22, P142, DOI 10.1016/j.edurev.... | SHUTE V J | 2017 | 10.1016/J.EDUREV.2017.09.003 | 90 | 90 | 12.08 |
| 5 | Papert SA, 1980 | PAPERT S A | 1980 |  | 89 | 89 | 11.95 |
| 5 | Weintrop D, 2015, Journal of Science Education and Technology, V25, P127, DOI... | WEINTROP D | 2015 | 10.1007/S10956-015-9581-5 | 89 | 89 | 11.95 |
| 7 | Román-González M, 2016, Computers in Human Behavior, V72, P678, DOI 10.1016/j... | ROMÁN GONZÁLEZ M | 2016 | 10.1016/J.CHB.2016.08.047 | 72 | 72 | 9.66 |
| 8 | Lye SY, 2014, Computers in Human Behavior, V41, P51, DOI 10.1016/j.chb.2014.0... | LYE S Y | 2014 | 10.1016/J.CHB.2014.09.012 | 65 | 65 | 8.72 |
| 9 | Resnick M, 2009, Communications of the ACM, V52, P60, DOI 10.1145/1592761.159... | RESNICK M | 2009 | 10.1145/1592761.1592779 | 61 | 61 | 8.19 |
| 10 | Wing JM, 2008, Philosophical Transactions of the Royal Society A Mathematical... | WING J M | 2008 | 10.1098/RSTA.2008.0118 | 54 | 54 | 7.25 |
| 11 | Tang X, 2020, Computers & Education, V148, P103798, DOI 10.1016/j.compedu.201... | TANG X | 2020 | 10.1016/J.COMPEDU.2019.103798 | 53 | 53 | 7.11 |
| 12 | Lee IA, 2011, ACM Inroads, V2, P32, DOI 10.1145/1929887.1929902 | LEE I A | 2011 | 10.1145/1929887.1929902 | 52 | 52 | 6.98 |
| 12 | W7097357612 |  |  |  | 52 | 52 | 6.98 |
| 14 | Werner L, 2012, ACM Technical Symposium on Computer Science Education (SIGCSE... | WERNER L | 2012 | 10.1145/2157136.2157200 | 44 | 44 | 5.91 |
| 14 | Yadav AK, 2014, ACM Transactions on Computing Education, V14, P1, DOI 10.1145... | YADAV A K | 2014 | 10.1145/2576872 | 44 | 44 | 5.91 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ranked``)`

![](cited-references_files/figure-html/ranking-plot-1.png)

Wing (2006), in *Communications of the ACM*, is cited by 339 of the 745
papers with references (45.5%), more than twice as often as any other
work. Grover (2013), in the *Educational Researcher*, follows with 133
papers and Barr (2011), in *ACM Inroads*, with 106. Papert (1980) and
Weintrop (2015) are cited by 89 papers each. Of the 14 with a year, all
but Papert (1980) were published between 2006 and 2020, so the most
cited works are those of the field’s own years, not older works.

The sources of the cited works are ranked with `field = "source"`.

\
`cited_sources`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"ranking"``, field ``=`` ``"source"``, n ``=`` ``15``)`\
`cited_sources`

**Most cited sources of references: 15 of 2,416, in the references of
745 papers**

| rank | source | citations | references | papers | percent_papers |
|---:|:---|---:|---:|---:|---:|
| 1 | ACM TECHNICAL SYMPOSIUM ON COMPUTER SCIENCE EDUCATION (SIGCSE) | 1,387 | 606 | 443 | 59.46 |
| 2 | COMMUNICATIONS OF THE ACM | 777 | 148 | 442 | 59.33 |
| 3 | COMPUTERS & EDUCATION | 566 | 175 | 243 | 32.62 |
| 4 | ACM CONFERENCE ON INNOVATION AND TECHNOLOGY IN COMPUTER SCIENCE EDUCATION (IT... | 502 | 265 | 238 | 31.95 |
| 5 | ACM TRANSACTIONS ON COMPUTING EDUCATION | 381 | 125 | 234 | 31.41 |
| 6 | COMPUTER SCIENCE EDUCATION | 372 | 134 | 200 | 26.85 |
| 7 | ACM CONFERENCE ON INTERNATIONAL COMPUTING EDUCATION RESEARCH (ICER) | 353 | 153 | 194 | 26.04 |
| 8 | ACM INROADS | 299 | 56 | 216 | 28.99 |
| 9 | COMPUTERS IN HUMAN BEHAVIOR | 280 | 51 | 170 | 22.82 |
| 10 | SPRINGER EBOOKS | 263 | 152 | 152 | 20.40 |
| 11 | WORKSHOP IN PRIMARY AND SECONDARY COMPUTING EDUCATION | 260 | 97 | 151 | 20.27 |
| 12 | LECTURE NOTES IN COMPUTER SCIENCE | 259 | 155 | 141 | 18.93 |
| 13 | EDUCATION AND INFORMATION TECHNOLOGIES | 238 | 112 | 144 | 19.33 |
| 14 | JOURNAL OF SCIENCE EDUCATION AND TECHNOLOGY | 235 | 48 | 164 | 22.01 |
| 15 | ACM SIGCSE BULLETIN | 233 | 134 | 144 | 19.33 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cited_sources``)`

![](cited-references_files/figure-html/ranking-sources-plot-1.png)

The proceedings of SIGCSE are the most cited source, with 1,387
appearances in 443 papers (59.5% of the papers with references), and
*Communications of the ACM* follows with 777 appearances in 442 papers.
The field cites its own venues (ITiCSE, *ACM Transactions on Computing
Education*, *Computer Science Education*, ICER, *ACM Inroads*) beside
journals of educational technology, such as *Computers & Education* and
*Computers in Human Behavior*. `field = "author"` ranks the authors of
the cited works; since the resolved references name the first author
only, it counts first authors here.

## Age

The age of a reference is the difference between the year of the citing
paper and the year of the cited work,

``` math
a = y_{\text{citing}} - y_{\text{cited}} .
```

The ages of the references made in one year are summarised by their
mean, their median (the citing half-life, after Burton and Kebler, 1960)
and the shares of recent and old references. With $`n`$ dated references
in a year, $`n_r`$ of them at most $`r`$ years old and $`n_o`$ at least
$`o`$ years old,

``` math
\text{Price index} = 100 \, \frac{n_r}{n}, \qquad \text{percent old} = 100 \, \frac{n_o}{n},
```

with $`r = 5`$ and $`o = 10`$ (Egghe, 1997). Ages below 0 and above 100
years are left out (Larivière et al., 2008).

\
`aged`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"age"``)`\
`#> reference_age: 17,873 references in 745 papers; 10,088 distinct cited works (identity "work"); 396 references without a year; 0 that name no work (no letter but a year or a page); 69 keys held references with different DOIs (as parsed) and were split by DOI`\
`#> reference_age: 34 references with an age below 0 or above 100 are left out of the ages`\
`aged`

**Age of the references, 2007 to 2026; recent: 5 years or less**

| year | papers | references | dated | mean_age | median_age | price_index | percent_old |
|-----:|-------:|-----------:|------:|---------:|-----------:|------------:|------------:|
| 2007 |      3 |         20 |    20 |     3.70 |          2 |          70 |           5 |
| 2009 |      7 |         77 |    74 |     4.36 |          3 |       77.03 |        9.46 |
| 2010 |     16 |        116 |   114 |     7.15 |          4 |       67.54 |       19.30 |
| 2011 |     11 |        115 |   113 |     6.41 |          4 |       69.03 |       21.24 |
| 2012 |     10 |         77 |    75 |     6.59 |          4 |       57.33 |          20 |
| 2013 |     25 |        243 |   239 |     7.42 |          5 |       56.07 |       23.85 |
| 2014 |     23 |        316 |   310 |     7.73 |          6 |       48.39 |       22.90 |
| 2015 |     26 |        395 |   385 |     7.96 |          6 |       46.75 |       28.31 |
| 2016 |     23 |        316 |   310 |    11.37 |          6 |       46.45 |       39.03 |
| 2017 |     39 |        562 |   546 |     8.70 |          6 |       47.07 |       28.94 |
| 2018 |     45 |        846 |   812 |     8.71 |          5 |       51.48 |       28.33 |
| 2019 |     69 |      1,843 | 1,795 |     8.39 |          6 |       48.08 |       27.02 |
| 2020 |     68 |      1,364 | 1,334 |     8.56 |          6 |       45.80 |       28.56 |
| 2021 |     71 |      2,178 | 2,126 |     9.34 |          6 |       45.86 |       32.17 |
| 2022 |     59 |      1,389 | 1,359 |     8.57 |          6 |       45.40 |       31.35 |
| 2023 |     66 |      2,063 | 2,016 |     8.98 |          6 |       44.00 |       31.25 |
| 2024 |     66 |      1,696 | 1,653 |     9.02 |          6 |       42.83 |       30.31 |
| 2025 |     47 |      1,763 | 1,732 |     9.64 |          6 |       44.80 |       33.31 |
| 2026 |     71 |      2,494 | 2,430 |     9.68 |          7 |       39.26 |       34.81 |

**papers**

| paper | year | references | mean_age | sd_age | cov_age |
|------:|-----:|-----------:|---------:|-------:|--------:|
|     1 | 2007 |          2 |        1 |      0 |       0 |
|     2 | 2019 |         25 |    11.16 |  10.41 |   0.933 |
|     3 | 2016 |         44 |    29.48 |  17.51 |   0.594 |
|     4 | 2009 |          8 |     4.88 |   7.81 |    1.60 |
|     5 | 2011 |         12 |     3.92 |   3.92 |    1.00 |
|     6 | 2011 |          9 |     2.78 |   1.72 |   0.618 |
|     7 | 2014 |         21 |     6.29 |   4.92 |   0.783 |
|     8 | 2021 |        122 |    22.85 |  20.55 |   0.899 |
|     9 | 2019 |         18 |    14.94 |  14.24 |   0.953 |
|    10 | 2010 |          4 |     3.25 |   2.87 |   0.884 |
|    11 | 2020 |         63 |     4.95 |   3.24 |   0.655 |
|    12 | 2017 |         12 |     4.83 |   2.82 |   0.584 |
|    13 | 2018 |         16 |        5 |   5.43 |    1.09 |
|    14 | 2018 |         24 |     3.46 |   4.73 |    1.37 |
|    15 | 2013 |          9 |        3 |   2.35 |   0.782 |
|    16 | 2011 |         24 |     7.83 |   6.99 |   0.893 |
|    17 | 2012 |         17 |     6.59 |   5.71 |   0.867 |
|    18 | 2015 |         27 |     9.30 |   5.24 |   0.564 |
|    19 | 2021 |          5 |    13.80 |  16.08 |    1.17 |
|    20 | 2012 |         14 |     5.43 |   7.17 |    1.32 |

*20 of 744 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "papers") is the table.*

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``aged``)`

![](cited-references_files/figure-html/age-plot-1.png)

The references grow older. The share of references at most five years
old falls from 67.5% in 2010 to 39.3% in 2026, while the share ten years
old or more rises from 19.3% to 34.8%. The median age is 4 years from
2010 to 2012, 6 years in every year from 2014 to 2025 but 2018 (5
years), and 7 years in 2026; the mean age rises from 7.15 years in 2010
to 9.68 in 2026, with a high of 11.37 in 2016. A young field first cites
the work of its own first years; as those works age and stay cited, Wing
(2006) among them, the references age with them. The first years rest on
few papers: 3 in 2007 and 7 in 2009.

The table of the papers gives the same measures for each citing paper,
with the coefficient of variation of the ages of its references, their
spread relative to their mean (Mukherjee et al., 2017).

\
`aged_papers`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``aged``, table ``=`` ``"papers"``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``aged_papers``)`\
`#>      paper          year        references       mean_age         sd_age         cov_age     `\
`#>  Min.   :  1   Min.   :2007   Min.   :  1.0   Min.   : 0.50   Min.   : 0.00   Min.   :0.000  `\
`#>  1st Qu.:192   1st Qu.:2018   1st Qu.:  6.0   1st Qu.: 5.33   1st Qu.: 4.17   1st Qu.:0.681  `\
`#>  Median :380   Median :2021   Median : 16.0   Median : 7.78   Median : 6.66   Median :0.850  `\
`#>  Mean   :381   Mean   :2020   Mean   : 23.4   Mean   : 8.16   Mean   : 7.26   Mean   :0.867  `\
`#>  3rd Qu.:572   3rd Qu.:2023   3rd Qu.: 32.2   3rd Qu.:10.24   3rd Qu.: 9.58   3rd Qu.:1.016  `\
`#>  Max.   :760   Max.   :2026   Max.   :247.0   Max.   :30.50   Max.   :34.65   Max.   :2.351  `\
`#>                                                               NAs    :29      NAs    :29`

Half of the papers have a mean reference age of 7.78 years or less, and
the ages within a paper vary widely: the median coefficient of variation
is 0.850, so the standard deviation of the ages of a paper’s references
is close to their mean.

## Years: reference publication year spectroscopy

Reference publication year spectroscopy (RPYS) counts the references by
the year of the cited work, $`n_t`$ for year $`t`$, and compares each
year with the median of the five years around it (Marx et al., 2014):

``` math
d_t = n_t - \operatorname{median}(n_{t-2}, n_{t-1}, n_t, n_{t+1}, n_{t+2}).
```

A year whose deviation $`d_t`$ is above those of the years before and
after it is a peak, and the peaks point to the historical roots of a
field. The spectrum is shown for the cited years 1950 to 2010; the
medians at the ends of the span still see the years outside it.

\
`roots`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"years"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1950``, ``2010``)``)`\
`roots`

**Reference publication year spectroscopy, 1950 to 2010: 5,063
references, centered median**

| year | references | median | deviation | peak |
|-----:|-----------:|-------:|----------:|:-----|
| 1950 |          1 |      0 |         1 | no   |
| 1951 |          5 |      1 |         4 | yes  |
| 1952 |          0 |      1 |        -1 | no   |
| 1953 |          1 |      1 |         0 | no   |
| 1954 |          3 |      1 |         2 | yes  |
| 1955 |          0 |      1 |        -1 | no   |
| 1956 |          2 |      2 |         0 | yes  |
| 1957 |          1 |      2 |        -1 | no   |
| 1958 |          3 |      3 |         0 | no   |
| 1959 |          7 |      3 |         4 | no   |
| 1960 |         17 |      3 |        14 | yes  |
| 1961 |          2 |      4 |        -2 | no   |
| 1962 |          3 |      4 |        -1 | no   |
| 1963 |          4 |      4 |         0 | no   |
| 1964 |          5 |      5 |         0 | no   |
| 1965 |          7 |      7 |         0 | no   |
| 1966 |         10 |      7 |         3 | yes  |
| 1967 |          8 |      8 |         0 | no   |
| 1968 |          6 |      8 |        -2 | no   |
| 1969 |          8 |      8 |         0 | no   |

*20 of 61 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "reference_years") is the table.*

**references**

| year | reference | citations | papers |
|---:|:---|---:|---:|
| 1950 | Turing AM, 1950, Mind, VLIX, P433, DOI 10.1093/mind/lix.236.433 | 1 | 1 |
| 1951 | Cronbach LJ, 1951, Psychometrika, V16, P297, DOI 10.1007/bf02310555 | 4 | 4 |
| 1951 | Burks AW, 1951, The Philosophical Review, V60, P398, DOI 10.2307/2181879 | 1 | 1 |
| 1953 | Piaget J, 1953, Scientific American, V189, P74, DOI 10.1038/scientificamerica... | 1 | 1 |
| 1954 | Bartlett MS, 1954, Journal of the Royal Statistical Society Series B (Statist... | 1 | 1 |
| 1954 | Piaget J, 1954, Basic Books, DOI 10.1037/11168-000 | 1 | 1 |
| 1954 | Tutte WT, 1954, Canadian Journal of Mathematics, V6, P347, DOI 10.4153/cjm-19... | 1 | 1 |
| 1956 | Bloom BS, 1956 | 1 | 1 |
| 1956 | Seidman JI, 1956, Industrial and Labor Relations Review, V9, P353, DOI 10.117... | 1 | 1 |
| 1957 | Super DE, 1957, Bureau of Publications Teachers College Columbia University... | 1 | 1 |
| 1958 | Dunn OJ, 1958, The Annals of Mathematical Statistics, V29, P1095, DOI 10.1214... | 1 | 1 |
| 1958 | Hamblen JW, 1958, American Mathematical Monthly, V65, P719, DOI 10.2307/2308734 | 1 | 1 |
| 1958 | Inhelder B, 1958, Basic Books, DOI 10.1037/10034-000 | 1 | 1 |
| 1959 | Forsythe GE, 1959, American Mathematical Monthly, V66, P651, DOI 10.1080/0002... | 2 | 2 |
| 1959 | Samuel AL, 1959, IBM Journal of Research and Development, V3, P210, DOI 10.11... | 2 | 2 |
| 1959 | Fein L, 1959, Communications of the ACM, V2, P7, DOI 10.1145/368424.368427 | 1 | 1 |
| 1959 | Fein L, 1959, Western Joint IRE-AIEE-ACM Computer Conference (WJCC), P119, DO... | 1 | 1 |
| 1959 | Mantel N, 1959, JNCI Journal of the National Cancer Institute, V22, P719, DOI... | 1 | 1 |
| 1960 | Cohen J, 1960, Educational and Psychological Measurement, V20, P37, DOI 10.11... | 5 | 5 |
| 1960 | Bruner JS, 1960, Harvard University Press eBooks, V31, P468, DOI 10.4159/9780... | 4 | 4 |

*20 of 3,075 rows shown; knitr::knit_print(x, n = "all") shows every
row, get_results(x, "references") is the table.*

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``roots``)`

![](cited-references_files/figure-html/years-plot-1.png)

Two peaks stand out. The works of one cited year are listed by the
spectrum of that year alone, most cited first; the figure of one year is
a single point, so these are not drawn.

\
`roots_1980`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"years"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1980``, ``1980``)``)`\
`roots_1980`

**Reference publication year spectroscopy, 1980 to 1980: 122 references,
centered median**

| year | references | median | deviation | peak |
|-----:|-----------:|-------:|----------:|:-----|
| 1980 |        122 |     12 |       110 | yes  |

**references**

| year | reference | citations | papers |
|---:|:---|---:|---:|
| 1980 | Papert SA, 1980 | 89 | 89 |
| 1980 | VYGOTSKY LS, 1980, Harvard University Press eBooks, DOI 10.2307/j.ctvjf9vz4 | 5 | 5 |
| 1980 | 1980, Harvard University Press eBooks, P79, DOI 10.2307/j.ctvjf9vz4.11 | 3 | 3 |
| 1980 | Ericsson KA, 1980, Psychological Review, V87, P215, DOI 10.1037/0033-295x.87.... | 2 | 2 |
| 1980 | Ajzen I, 1980, 기초학문자료센터(KRM) (Korea Research Foundation) | 1 | 1 |
| 1980 | Arden BW, 1980 | 1 | 1 |
| 1980 | Avolio AP, 1980, Medical & Biological Engineering & Computing, V18, P709, DOI... | 1 | 1 |
| 1980 | Backus J, 1980, Elsevier eBooks, P125, DOI 10.1016/b978-0-12-491650-0.50017-4 | 1 | 1 |
| 1980 | Bentler PM, 1980, Psychological Bulletin, V88, P588, DOI 10.1037/0033-2909.88... | 1 | 1 |
| 1980 | Bringuier JC, 1980, Society, V17, P56, DOI 10.1007/bf02694634 | 1 | 1 |
| 1980 | Burnett SA, 1980, Intelligence, V4, P233, DOI 10.1016/0160-2896(80)90021-5 | 1 | 1 |
| 1980 | Clement JJ, 1980, ACM Annual Conference, P467, DOI 10.1145/800176.810002 | 1 | 1 |
| 1980 | Dijkstra EW, 1980, Elsevier eBooks, P563, DOI 10.1016/b978-0-12-491650-0.50041-1 | 1 | 1 |
| 1980 | Dreyfus SE, 1980, Defense Technical Information Center (DTIC), DOI 10.21236/a... | 1 | 1 |
| 1980 | Gick ML, 1980, Cognitive Psychology, V12, P306, DOI 10.1016/0010-0285(80)90013-4 | 1 | 1 |
| 1980 | Hamming RW, 1980, American Mathematical Monthly, V87, P81, DOI 10.1080/000298... | 1 | 1 |
| 1980 | Howard GS, 1980, Evaluation Review, V4, P93, DOI 10.1177/0193841x8000400105 | 1 | 1 |
| 1980 | Just MA, 1980, Psychological Review, V87, P329, DOI 10.1037/0033-295x.87.4.329 | 1 | 1 |
| 1980 | Kass GV, 1980, Journal of the Royal Statistical Society Series C (Applied Sta... | 1 | 1 |
| 1980 | Krippendorff K, 1980, ScholarlyCommons (University of Pennsylvania), P69 | 1 | 1 |
| 1980 | Nussinov R, 1980, Proceedings of the National Academy of Sciences, V77, P6309... | 1 | 1 |
| 1980 | Ralston A, 1980, Communications of the ACM, V23, P67, DOI 10.1145/358818.358820 | 1 | 1 |
| 1980 | Sabatier P, 1980, Policy Studies Journal, V8, P538, DOI 10.1111/j.1541-0072.1... | 1 | 1 |
| 1980 | Sheil BA, 1980, ACM Annual Conference, P125, DOI 10.1145/800176.809944 | 1 | 1 |
| 1980 | Trefethen LN, 1980, SIAM Journal on Scientific and Statistical Computing, V1,... | 1 | 1 |
| 1980 | Tschirgi JE, 1980, Child Development, V51, P1, DOI 10.1111/j.1467-8624.1980.t... | 1 | 1 |
| 1980 | Webb NM, 1980, Educational Psychologist, V15, P69, DOI 10.1080/00461528009529217 | 1 | 1 |

\
`roots_2006`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"years"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2006``, ``2006``)``)`\
`roots_2006`

**Reference publication year spectroscopy, 2006 to 2006: 692 references,
centered median**

| year | references | median | deviation | peak |
|-----:|-----------:|-------:|----------:|:-----|
| 2006 |        692 |    360 |       332 | yes  |

**references**

| year | reference | citations | papers |
|---:|:---|---:|---:|
| 2006 | Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215 | 339 | 339 |
| 2006 | Braun V, 2006, Qualitative Research in Psychology, V3, P77, DOI 10.1191/14780... | 18 | 18 |
| 2006 | Mislevy RJ, 2006, Educational Measurement Issues and Practice, V25, P6, DOI 1... | 18 | 18 |
| 2006 | Repenning A, 2006, ACM SIGGRAPH Symposium on Video Games (Sandbox), P169, DOI... | 9 | 9 |
| 2006 | Kirschner PA, 2006, Educational Psychologist, V41, P75, DOI 10.1207/s15326985... | 8 | 8 |
| 2006 | Futschek G, 2006, Lecture notes in computer science, P159, DOI 10.1007/119153... | 7 | 7 |
| 2006 | Tai RH, 2006, Science, V312, P1143, DOI 10.1126/science.1128690 | 7 | 7 |
| 2006 | Mishra P, 2006, Teachers College Record The Voice of Scholarship in Education... | 6 | 6 |
| 2006 | Parsons D, 2006, Australasian Computing Education Conference, P157 | 6 | 6 |
| 2006 | Eglash R, 2006, American Anthropologist, V108, P347, DOI 10.1525/aa.2006.108.... | 5 | 5 |
| 2006 | Dagienė V, 2006, Informatics in Education, V5, P37, DOI 10.15388/infedu.2006.03 | 4 | 4 |
| 2006 | Goode J, 2006, The MIT Press eBooks, P89, DOI 10.7551/mitpress/7272.003.0005 | 4 | 4 |
| 2006 | Wilensky UJ, 2006, Cognition and Instruction, V24, P171, DOI 10.1207/s1532690... | 4 | 4 |
| 2006 | 2006, Communications of the ACM, V49, DOI 10.1145/1118178 | 3 | 3 |
| 2006 | Fereday JA, 2006, International Journal of Qualitative Methods, V5, P80, DOI ... | 3 | 3 |
| 2006 | Hidi SE, 2006, Educational Psychologist, V41, P111, DOI 10.1207/s15326985ep41... | 3 | 3 |
| 2006 | Kafai YB, 2006, Games and Culture, V1, P36, DOI 10.1177/1555412005281767 | 3 | 3 |
| 2006 | Lister R, 2006, ACM SIGCSE Bulletin, V38, P118, DOI 10.1145/1140123.1140157 | 3 | 3 |
| 2006 | Ahn LV, 2006, Computer, V39, P92, DOI 10.1109/mc.2006.196 | 2 | 2 |
| 2006 | Barnes DJ, 2006, Prentice-Hall Inc eBooks | 2 | 2 |

*20 of 234 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "references") is the table.*

The year 2006 has 692 references, 332 above the median of its
neighbours, and 339 of them are to Wing (2006): the peak is one work.
The year 1980 has 122 references, 110 above the median, and 89 of them
are to Papert (1980), a root older than the field; a book of Vygotsky
from Harvard University Press is cited in two forms, one of them without
its author. The smaller peaks of the figure, 1960, 1977 and 1986, are
read in the same way.

## Periods: multi-RPYS

A root that a field keeps citing peaks in the spectrum of every period
of its citing papers, while a transient one peaks for a while only. The
multi-RPYS of Comins and Leydesdorff (2017) computes the spectrum for
each period of five citing years and ranks the deviations within it; the
ten largest positive deviations of a period are its peaks, and a cited
year that is a peak in at least three periods spanning ten citing years
or more is sticky. The cited years from 1950 are read.

\
`by_period`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"periods"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1950``, ``2026``)``)`\
`period_peaks`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_period``, table ``=`` ``"peaks"``)`\
`period_peaks`

| cited_year | periods | first_period | last_period | years_spanned | sticky |
|-----------:|--------:|:-------------|:------------|--------------:|:-------|
|       1950 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       1959 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       1960 |       3 | 2007-2011    | 2022-2026   |            20 | yes    |
|       1970 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       1974 |       1 | 2017-2021    | 2017-2021   |             5 | no     |
|       1975 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       1977 |       2 | 2017-2021    | 2022-2026   |            10 | no     |
|       1980 |       4 | 2007-2011    | 2022-2026   |            20 | yes    |
|       1985 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       1986 |       3 | 2012-2016    | 2022-2026   |            15 | yes    |
|       1987 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       1990 |       1 | 2012-2016    | 2012-2016   |             5 | no     |
|       1992 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       1993 |       1 | 2012-2016    | 2012-2016   |             5 | no     |
|       1994 |       1 | 2017-2021    | 2017-2021   |             5 | no     |
|       1995 |       2 | 2007-2011    | 2022-2026   |            20 | no     |
|       1996 |       2 | 2012-2016    | 2017-2021   |            10 | no     |
|       1998 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       2000 |       1 | 2022-2026    | 2022-2026   |             5 | no     |
|       2003 |       2 | 2007-2011    | 2012-2016   |            10 | no     |
|       2006 |       4 | 2007-2011    | 2022-2026   |            20 | yes    |
|       2008 |       1 | 2007-2011    | 2007-2011   |             5 | no     |
|       2010 |       2 | 2007-2011    | 2012-2016   |            10 | no     |
|       2011 |       2 | 2012-2016    | 2017-2021   |            10 | no     |
|       2013 |       1 | 2012-2016    | 2012-2016   |             5 | no     |
|       2016 |       1 | 2017-2021    | 2017-2021   |             5 | no     |
|       2017 |       2 | 2017-2021    | 2022-2026   |            10 | no     |
|       2019 |       1 | 2022-2026    | 2022-2026   |             5 | no     |
|       2020 |       1 | 2022-2026    | 2022-2026   |             5 | no     |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_period``)`

![](cited-references_files/figure-html/periods-plot-1.png)

The four periods run from 2007-2011 to 2022-2026. Four cited years are
sticky: 1980 and 2006 are peaks in all four periods, and 1960 and 1986
in three. Papert (1980) and Wing (2006) are the roots that every period
of the field cites. The other peaks appear in one or two periods only.
In the figure the shade of a tile is the rank of its deviation within
the period, and the dots mark the peaks.

## Concentration

The concentration of the citations of a year over the works cited in it
is measured with the Gini coefficient, the Herfindahl index and the
effective number of works. For the $`n`$ works cited in a year, with
$`c_i`$ citations each, $`C = \sum_i c_i`$ and shares $`s_i = c_i / C`$,

``` math
G = \frac{\sum_i \sum_j |c_i - c_j|}{2 n^2 \bar{c}}, \qquad
\text{HHI} = \sum_i s_i^2, \qquad
N_{\text{eff}} = \frac{1}{\text{HHI}},
```

where $`\bar{c} = C / n`$ (Laakso & Taagepera, 1979). The shares of the
citations held by the most cited 0.1%, 1% and 10% of the works follow
Chu and Evans (2021), who relate a narrowing canon to the growth of
fields; the share of the works that holds half of the citations
completes the measures.

\
`concentrated`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"concentration"``)`\
`concentrated`

**Concentration of citations to cited works, 2007 to 2026**

| year | works | citations | gini | hhi | effective_entries | top_0.1_percent_share | top_1_percent_share | top_10_percent_share | entries_for_half | percent_entries_for_half |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | 17 | 20 | 0.135 | 0.07 | 14.29 | 15 | 15 | 25 | 7 | 41.18 |
| 2009 | 62 | 77 | 0.183 | 0.0251 | 39.79 | 7.79 | 7.79 | 28.57 | 24 | 38.71 |
| 2010 | 104 | 116 | 0.102 | 0.0171 | 58.50 | 9.48 | 11.21 | 19.83 | 46 | 44.23 |
| 2011 | 100 | 115 | 0.125 | 0.0138 | 72.27 | 6.09 | 6.09 | 21.74 | 43 | 43 |
| 2012 | 71 | 77 | 0.0754 | 0.0164 | 61.12 | 5.19 | 5.19 | 18.18 | 33 | 46.48 |
| 2013 | 189 | 243 | 0.206 | 0.0111 | 89.88 | 7.41 | 9.05 | 27.57 | 68 | 35.98 |
| 2014 | 278 | 316 | 0.113 | 0.00515 | 194.27 | 3.80 | 6.33 | 20.89 | 120 | 43.17 |
| 2015 | 338 | 395 | 0.134 | 0.00397 | 252.06 | 2.03 | 6.08 | 23.04 | 141 | 41.72 |
| 2016 | 289 | 316 | 0.083 | 0.00473 | 211.56 | 3.48 | 6.01 | 17.72 | 131 | 45.33 |
| 2017 | 456 | 562 | 0.176 | 0.00393 | 254.30 | 3.20 | 8.54 | 25.80 | 175 | 38.38 |
| 2018 | 679 | 846 | 0.183 | 0.00249 | 401.64 | 2.25 | 6.97 | 25.89 | 256 | 37.70 |
| 2019 | 1,426 | 1,843 | 0.211 | 0.0016 | 626.34 | 3.20 | 9.44 | 28.27 | 505 | 35.41 |
| 2020 | 1,039 | 1,364 | 0.217 | 0.00179 | 560.05 | 2.64 | 8.28 | 27.42 | 357 | 34.36 |
| 2021 | 1,579 | 2,178 | 0.252 | 0.00149 | 670.20 | 2.62 | 9.78 | 30.76 | 490 | 31.03 |
| 2022 | 1,136 | 1,389 | 0.17 | 0.00148 | 674.35 | 2.38 | 7.42 | 25.41 | 442 | 38.91 |
| 2023 | 1,654 | 2,063 | 0.185 | 0.00114 | 878.06 | 2.13 | 7.80 | 26.42 | 623 | 37.67 |
| 2024 | 1,384 | 1,696 | 0.172 | 0.00125 | 801.68 | 2.18 | 7.25 | 25.71 | 536 | 38.73 |
| 2025 | 1,594 | 1,763 | 0.0909 | 8.12e-04 | 1,231.93 | 1.47 | 4.54 | 18.66 | 713 | 44.73 |
| 2026 | 2,110 | 2,494 | 0.145 | 8.26e-04 | 1,211.07 | 2.37 | 7.26 | 23.86 | 863 | 40.90 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``concentrated``)`

![](cited-references_files/figure-html/concentration-plot-1.png)

The cited works of a year grow from 104 in 2010 to 2,110 in 2026. The
Gini coefficient stays low, between 0.075 and 0.252, because most works
are cited once in a year. From 2014 on, the most cited 1% of the works
holds between 4.54% and 9.78% of the citations of a year, and half of
the citations go to between 31.0% and 45.3% of the works. Citing has not
narrowed on a canon as the field grew: the concentration moves from year
to year without a direction, and the share of the most cited 1% is
lowest in 2025.

## Turnover

Each work cited in a year belongs to one of four classes: newcomers
(cited for the first time and again later), transients (cited in that
year only), terminators (cited before and for the last time) and
continuants (cited before and again later). With $`R_t`$ the set of
works cited in year $`t`$, the reuse of the previous year’s works and
the overlap of the two years are

``` math
\text{retention}_t = 100 \, \frac{|R_{t-1} \cap R_t|}{|R_{t-1}|}, \qquad
J_t = \frac{|R_{t-1} \cap R_t|}{|R_{t-1} \cup R_t|},
```

the first after Zhou et al. (2023) and the second the Jaccard index,
which Small (1977) used for the stability of co-citation clusters. The
stability of the canon is Spearman’s correlation between the citations
of the 50 most cited works of a year in that year and in the next (Chu &
Evans, 2021). The classes cannot be told apart in the first and the last
year.

\
`renewal`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"turnover"``)`\
`renewal`

**Turnover of the cited works, 2007 to 2026**

| year | works | newcomers | transients | terminators | continuants | percent_newcomers | percent_transients | percent_terminators | percent_continuants | retention | jaccard | top_rank_correlation |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | 17 |  |  |  |  |  |  |  |  |  |  |  |
| 2009 | 62 | 13 | 47 | 0 | 2 | 20.97 | 75.81 | 0 | 3.23 |  |  | 0.471 |
| 2010 | 104 | 36 | 64 | 1 | 3 | 34.62 | 61.54 | 0.962 | 2.88 | 4.84 | 0.0184 | 0.624 |
| 2011 | 100 | 39 | 39 | 1 | 21 | 39 | 39 | 1 | 21 | 18.27 | 0.103 | 0.395 |
| 2012 | 71 | 33 | 24 | 0 | 14 | 46.48 | 33.80 | 0 | 19.72 | 14.00 | 0.0892 | 0.52 |
| 2013 | 189 | 66 | 78 | 9 | 36 | 34.92 | 41.27 | 4.76 | 19.05 | 26.76 | 0.0788 | 0.556 |
| 2014 | 278 | 69 | 144 | 16 | 49 | 24.82 | 51.80 | 5.76 | 17.63 | 24.34 | 0.109 | 0.504 |
| 2015 | 338 | 98 | 169 | 11 | 60 | 28.99 | 50 | 3.25 | 17.75 | 15.83 | 0.0769 | 0.511 |
| 2016 | 289 | 106 | 124 | 17 | 42 | 36.68 | 42.91 | 5.88 | 14.53 | 9.17 | 0.052 | 0.715 |
| 2017 | 456 | 127 | 195 | 21 | 113 | 27.85 | 42.76 | 4.61 | 24.78 | 21.80 | 0.0924 | 0.596 |
| 2018 | 679 | 220 | 302 | 31 | 126 | 32.40 | 44.48 | 4.57 | 18.56 | 20.18 | 0.0882 | 0.65 |
| 2019 | 1,426 | 305 | 771 | 113 | 237 | 21.39 | 54.07 | 7.92 | 16.62 | 30.04 | 0.107 | 0.678 |
| 2020 | 1,039 | 196 | 476 | 121 | 246 | 18.86 | 45.81 | 11.65 | 23.68 | 18.65 | 0.121 | 0.617 |
| 2021 | 1,579 | 275 | 839 | 171 | 294 | 17.42 | 53.13 | 10.83 | 18.62 | 23.48 | 0.103 | 0.658 |
| 2022 | 1,136 | 180 | 567 | 128 | 261 | 15.85 | 49.91 | 11.27 | 22.98 | 15.20 | 0.097 | 0.699 |
| 2023 | 1,654 | 179 | 895 | 240 | 340 | 10.82 | 54.11 | 14.51 | 20.56 | 22.54 | 0.101 | 0.638 |
| 2024 | 1,384 | 109 | 751 | 253 | 271 | 7.88 | 54.26 | 18.28 | 19.58 | 17.78 | 0.107 | 0.585 |
| 2025 | 1,594 | 84 | 1,045 | 304 | 161 | 5.27 | 65.56 | 19.07 | 10.10 | 14.96 | 0.0747 | 0.62 |
| 2026 | 2,110 |  |  |  |  |  |  |  |  | 15.37 | 0.0708 |  |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``renewal``)`

![](cited-references_files/figure-html/turnover-plot-1.png)

From 2011 to 2025, between 33.8% and 65.6% of the works cited in a year
are transients, cited in no other year of the corpus. The share of
newcomers falls from 46.5% in 2012 to 5.27% in 2025; a newcomer must be
cited again later, and a work first cited in a recent year has had few
years in which to be cited again. Retention lies between 9.17% and 30.0%
from 2011 on, and between 15% and 25% in 11 of those 16 years: about one
in five of a year’s cited works is cited again in the next. The ranking
of the most cited works changes moderately from one year to the next,
with rank correlations between 0.395 and 0.715.

## Survival

The time a work stays in use is estimated on cohorts of works, grouped
by the year the corpus first cites them. The share of a cohort still
cited after $`t`$ years is the product-limit estimate of Kaplan and
Meier (1958),

``` math
\hat S(t) = \prod_{u \le t} \left(1 - \frac{e_u}{n_u}\right),
```

where $`n_u`$ is the number of works still followed $`u`$ years after
their first citation and $`e_u`$ the number that leave then. A work
leaves in the year after its last citation; one last cited in the final
three years of the data has not left, since a pause cannot yet be told
from an end (Milojević et al., 2018).

\
`kept`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"survival"``)`\
`kept`

**Cohorts of cited works by first citing year, 2007 to 2026**

| cohort | works | percent_once | followed | ended | still_cited | percent_ended | median_years | median_lower | median_upper |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | 17 | 64.71 | 17 | 13 | 4 | 76.47 | 1 | 1 |  |
| 2009 | 60 | 78.33 | 60 | 57 | 3 | 95 | 1 | 1 | 1 |
| 2010 | 100 | 64 | 100 | 92 | 8 | 92 | 1 | 1 | 1 |
| 2011 | 78 | 50 | 78 | 60 | 18 | 76.92 | 1 | 1 | 8 |
| 2012 | 57 | 42.11 | 57 | 45 | 12 | 78.95 | 4 | 1 | 9 |
| 2013 | 144 | 54.17 | 144 | 122 | 22 | 84.72 | 1 | 1 | 2 |
| 2014 | 213 | 67.61 | 213 | 190 | 23 | 89.20 | 1 | 1 | 1 |
| 2015 | 267 | 63.30 | 267 | 234 | 33 | 87.64 | 1 | 1 | 1 |
| 2016 | 230 | 53.91 | 230 | 193 | 37 | 83.91 | 1 | 1 | 3 |
| 2017 | 322 | 60.56 | 322 | 265 | 57 | 82.30 | 1 | 1 | 1 |
| 2018 | 522 | 57.85 | 522 | 438 | 84 | 83.91 | 1 | 1 | 1 |
| 2019 | 1,076 | 71.65 | 1,076 | 937 | 139 | 87.08 | 1 | 1 | 1 |
| 2020 | 672 | 70.83 | 672 | 558 | 114 | 83.04 | 1 | 1 | 1 |
| 2021 | 1,114 | 75.31 | 1,114 | 920 | 194 | 82.59 | 1 | 1 | 1 |
| 2022 | 747 | 75.90 | 747 | 606 | 141 | 81.12 | 1 | 1 | 1 |
| 2023 | 1,074 | 83.33 | 1,074 | 895 | 179 | 83.33 | 1 | 1 | 1 |
| 2024 | 860 | 87.33 | 860 | 0 | 860 |  |  |  |  |
| 2025 | 1,129 | 92.56 | 1,129 | 0 | 1,129 |  |  |  |  |
| 2026 | 1,406 | 100 | 1,406 | 0 | 1,406 |  |  |  |  |

**survival**

| cohort | years | at_risk | exits | survival |  lower | upper |
|-------:|------:|--------:|------:|---------:|-------:|------:|
|   2007 |     1 |      17 |    11 |    0.353 |  0.185 | 0.672 |
|   2007 |     2 |       6 |     0 |    0.353 |  0.185 | 0.672 |
|   2007 |     3 |       6 |     0 |    0.353 |  0.185 | 0.672 |
|   2007 |     4 |       6 |     1 |    0.294 |  0.141 | 0.614 |
|   2007 |     5 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |     6 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |     7 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |     8 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |     9 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |    10 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |    11 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |    12 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |    13 |       5 |     0 |    0.294 |  0.141 | 0.614 |
|   2007 |    14 |       5 |     1 |    0.235 | 0.0999 | 0.554 |
|   2007 |    15 |       4 |     0 |    0.235 | 0.0999 | 0.554 |
|   2007 |    16 |       4 |     0 |    0.235 | 0.0999 | 0.554 |
|   2007 |    17 |       4 |     0 |    0.235 | 0.0999 | 0.554 |
|   2009 |     1 |      60 |    47 |    0.217 |  0.134 | 0.351 |
|   2009 |     2 |      13 |     0 |    0.217 |  0.134 | 0.351 |
|   2009 |     3 |      13 |     1 |      0.2 |  0.121 | 0.332 |

*20 of 137 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "survival") is the table.*

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``kept``)`

![](cited-references_files/figure-html/survival-plot-1.png)

In the cohorts from 2010 to 2023, between 42.1% and 83.3% of the works
are cited in one year only, and the share tends to grow with the cohort:
54.2% of the works first cited in 2013, 71.7% of those of 2019 and 83.3%
of those of 2023. The median time in use is one year for every cohort
from 2007 to 2023 but that of 2012, at four years. In the cohorts of
2024 to 2026 no work has ended and no median is given, since their last
citations fall in the final three years. The citations are those of the
corpus alone, so these shares say how long a work stays in use within
it, not in science at large.

## Bursts

A burst is a period in which a work is cited much more than its usual
rate. In the two-state model of Kleinberg (2002, 2003), $`r_t`$ is the
number of papers of year $`t`$ citing a work and $`d_t`$ the number of
papers of year $`t`$ with references. In the base state a paper cites
the work at its overall rate $`p_0 = \sum_t r_t / \sum_t d_t`$, in the
burst state at $`p_1 = s \, p_0`$. The cost of year $`t`$ in state $`i`$
is

``` math
\sigma_i(t) = -\ln\left[\binom{d_t}{r_t} p_i^{r_t} (1 - p_i)^{d_t - r_t}\right],
```

entering the burst state costs $`\gamma \ln n`$ for $`n`$ years, and the
sequence of states of least total cost is found exactly. The weight of a
burst is $`\sum_t (\sigma_0(t) - \sigma_1(t))`$ over its years.
Kleinberg’s usual values $`s = 2`$ and $`\gamma = 1`$ are used, and
works cited by at least ten papers are searched; CiteSpace (Chen, 2006)
applies the same model to cited references.

\
`bursting`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"bursts"``)`\
`#> reference_bursts: 17,873 references in 745 papers; 10,088 distinct cited works (identity "work"); 396 references without a year; 0 that name no work (no letter but a year or a page); 69 keys held references with different DOIs (as parsed) and were split by DOI`\
`#> reference_bursts: 43 bursts in 43 of 147 works cited 10 times or more (s = 2, gamma = 1)`\
`bursting`

**Bursts of citation, 2007 to 2026**

| reference | cited_year | start | end | years | citations | weight | work |
|:---|---:|---:|---:|---:|---:|---:|:---|
| Tang X, 2020, Computers & Education, V148, P103798, DOI 10.1016/j.compedu.201... | 2020 | 2021 | 2026 | 6 | 52 | 9.91 | TANG\|2020\|P103798 |
| Zhang L, 2019, Computers & Education, V141, P103607, DOI 10.1016/j.compedu.20... | 2019 | 2021 | 2024 | 4 | 21 | 6.40 | ZHANG\|2019\|P103607 |
| Guzdial M, 2008, Communications of the ACM, V51, P25, DOI 10.1145/1378704.137... | 2008 | 2008 | 2014 | 7 | 13 | 6.22 | GUZDIAL\|2008\|P25 |
| Shute VJ, 2017, Educational Research Review, V22, P142, DOI 10.1016/j.edurev.... | 2017 | 2021 | 2026 | 6 | 74 | 6.06 | SHUTE\|2017\|P142 |
| Braun V, 2006, Qualitative Research in Psychology, V3, P77, DOI 10.1191/14780... | 2006 | 2023 | 2026 | 4 | 17 | 5.94 | BRAUN\|2006\|P77 |
| Mislevy RJ, 2006, Educational Measurement Issues and Practice, V25, P6, DOI 1... | 2006 | 2020 | 2021 | 2 | 13 | 5.85 | MISLEVY\|2006\|P6 |
| Yadav AK, 2014, ACM Transactions on Computing Education, V14, P1, DOI 10.1145... | 2014 | 2018 | 2021 | 4 | 29 | 5.58 | YADAV\|2014\|P1 |
| Repenning A, 2010, ACM Technical Symposium on Computer Science Education (SIG... | 2010 | 2010 | 2015 | 6 | 13 | 5.55 | REPENNING\|2010\|P265 |
| Lee IA, 2011, ACM Inroads, V2, P32, DOI 10.1145/1929887.1929902 | 2011 | 2019 | 2020 | 2 | 21 | 5.51 | LEE\|2011\|P32 |
| Weintrop D, 2015, Journal of Science Education and Technology, V25, P127, DOI... | 2015 | 2019 | 2021 | 3 | 42 | 4.91 | WEINTROP\|2015\|P127 |
| Grover S, 2013, Educational Researcher, V42, P38, DOI 10.3102/0013189x12463051 | 2013 | 2019 | 2019 | 1 | 23 | 4.67 | GROVER\|2013\|P38 |
| Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215 | 2006 | 2007 | 2009 | 3 | 9 | 4.44 | WING\|2006\|P33 |
| Grover S, 2017, ACM Technical Symposium on Computer Science Education (SIGCSE... | 2017 | 2018 | 2022 | 5 | 17 | 4.39 | GROVER\|2017\|P267 |
| Papert SA, 1980 | 1980 | 2019 | 2019 | 1 | 17 | 4.20 | PAPERT\|1980\|T |
| Basawapatna AR, 2011, ACM Technical Symposium on Computer Science Education (... | 2011 | 2012 | 2015 | 4 | 9 | 4.14 | BASAWAPATNA\|2011\|P245 |
| Voogt JM, 2015, Education and Information Technologies, V20, P715, DOI 10.100... | 2015 | 2021 | 2023 | 3 | 17 | 4.11 | VOOGT\|2015\|P715 |
| Resnick M, 2009, Communications of the ACM, V52, P60, DOI 10.1145/1592761.159... | 2009 | 2013 | 2015 | 3 | 14 | 4.10 | RESNICK\|2009\|P60 |
| Seiter LM, 2013, ACM Conference on International Computing Education Research... | 2013 | 2015 | 2021 | 7 | 24 | 4.01 | SEITER\|2013\|P59 |
| Olmo‐Muñoz JD, 2020, Computers & Education, V150, P103832, DOI 10.1016/j.comp... | 2020 | 2022 | 2026 | 5 | 14 | 4.00 | OLMOMUÑOZ\|2020\|P103832 |
| Koh KH, 2010, IEEE Symposium on Visual Languages and Human-Centric Computing ... | 2010 | 2011 | 2017 | 7 | 11 | 3.96 | KOH\|2010\|P59 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``bursting``)`

![](cited-references_files/figure-html/bursts-plot-1.png)

Of the 147 works cited by ten papers or more, 43 have a burst, and the
20 strongest are listed and drawn. The strongest is that of Tang (2020)
in *Computers & Education*, cited by 52 papers from 2021 to 2026 (weight
9.91), followed by Zhang (2019), in the same journal, from 2021 to 2024.
The bursts follow the years of the field: Wing (2006) from 2007 to 2009,
Guzdial (2008) from 2008 to 2014 and Repenning (2010) from 2010 to 2015
in its first years; Grover (2013), Weintrop (2015) and Papert (1980)
around 2019; and, in the last years, Braun (2006), in *Qualitative
Research in Psychology*, from 2023 to 2026.

## Trajectories

The trajectory of a work is its number of citing papers in each year.
For a work with $`c_t`$ citations $`t`$ years after its publication and
its peak at $`t_m`$, the beauty coefficient of Ke et al. (2015) measures
delayed recognition:

``` math
B = \sum_{t=0}^{t_m} \frac{\frac{c_{t_m} - c_0}{t_m}\, t + c_0 - c_t}{\max(1, c_t)},
```

the distance of the yearly citations below the straight line from the
publication year to the peak, each year weighted by $`1/\max(1, c_t)`$.
$`B`$ is 0 for a work that grows along the line and larger the longer a
work slept before its peak. The trajectory types of Thor et al. (2018),
among them the sleeping beauty, rest instead on the sign of the
deviation of a work’s yearly citations from those expected for the works
of its cited year (`sequence`). The twelve most cited works are
followed.

\
`paths`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"trajectories"``, n ``=`` ``12``)`\
`#> reference_trajectories: 17,873 references in 745 papers; 10,088 distinct cited works (identity "work"); 396 references without a year; 0 that name no work (no letter but a year or a page); 69 keys held references with different DOIs (as parsed) and were split by DOI`\
`#> reference_trajectories: 27 citations by papers older than the work they cite are left out`\
`#> reference_trajectories: 2 of the 12 works are older than the corpus (first year 2007): their beauty is NA`\
`paths`

**Trajectories of the 12 most cited works**

| reference | cited_year | citations | first_cited | last_cited | peak_year | peak_citations | years_to_peak | beauty | awakening_year | sequence | type | work |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|:---|:---|
| Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215 | 2006 | 339 | 2007 | 2026 | 2021 | 39 | 15 |  |  | 00000+0000000000000 | constant_performer | WING\|2006\|P33 |
| Grover S, 2013, Educational Researcher, V42, P38, DOI 10.3102/0013189x12463051 | 2013 | 133 | 2014 | 2026 | 2019 | 23 | 6 | 8.85 | 2018 | 0--0+-00000+00 | sleeping_beauty | GROVER\|2013\|P38 |
| Barr V, 2011, ACM Inroads, V2, P48, DOI 10.1145/1929887.1929905 | 2011 | 106 | 2012 | 2026 | 2021 | 16 | 10 | 6.75 | 2020 | 0000-000-000++00 | constant_performer | BARR\|2011\|P48 |
| Shute VJ, 2017, Educational Research Review, V22, P142, DOI 10.1016/j.edurev.... | 2017 | 90 | 2019 | 2026 | 2021 | 18 | 4 | 5.43 | 2020 | --0-00000+ | sleeping_beauty | SHUTE\|2017\|P142 |
| Papert SA, 1980 | 1980 | 89 | 2011 | 2026 | 2019 | 17 | 39 |  |  | 000-0000000000 | constant_performer | PAPERT\|1980\|T |
| Weintrop D, 2015, Journal of Science Education and Technology, V25, P127, DOI... | 2015 | 89 | 2017 | 2026 | 2020 | 15 | 5 | 8.29 | 2017 | 0--0-++0000+ | sleeping_beauty | WEINTROP\|2015\|P127 |
| Román-González M, 2016, Computers in Human Behavior, V72, P678, DOI 10.1016/j... | 2016 | 72 | 2017 | 2026 | 2026 | 13 | 10 | 4.51 | 2025 | 0---000++0+ | sleeping_beauty | ROMÁNGONZÁLEZ\|2016\|P678 |
| Lye SY, 2014, Computers in Human Behavior, V41, P51, DOI 10.1016/j.chb.2014.0... | 2014 | 65 | 2016 | 2026 | 2021 | 11 | 7 | 2.40 | 2015 | 0-000-00+0000 | constant_performer | LYE\|2014\|P51 |
| Resnick M, 2009, Communications of the ACM, V52, P60, DOI 10.1145/1592761.159... | 2009 | 61 | 2013 | 2026 | 2021 | 10 | 12 | 11.86 | 2020 | 0--000+00000++00-0 | sleeping_beauty + life_cycle | RESNICK\|2009\|P60 |
| Wing JM, 2008, Philosophical Transactions of the Royal Society A Mathematical... | 2008 | 54 | 2011 | 2026 | 2019 | 7 | 11 | 11.83 | 2018 | --00+-0+0000000+-0 | sleeping_beauty | WING\|2008\|P3717 |
| Tang X, 2020, Computers & Education, V148, P103798, DOI 10.1016/j.compedu.201... | 2020 | 53 | 2020 | 2026 | 2026 | 13 | 6 | 1.48 | 2021 | 0+000-0 | constant_performer | TANG\|2020\|P103798 |
| Lee IA, 2011, ACM Inroads, V2, P32, DOI 10.1145/1929887.1929902 | 2011 | 52 | 2012 | 2026 | 2020 | 14 | 9 | 29.74 | 2017 | 00-00--00+000+-0 | none | LEE\|2011\|P32 |

**counts**

| work              | citing_year | citations |
|:------------------|------------:|----------:|
| WING\|2006\|P33   |        2007 |         3 |
| WING\|2006\|P33   |        2009 |         6 |
| WING\|2006\|P33   |        2010 |        11 |
| WING\|2006\|P33   |        2011 |         7 |
| WING\|2006\|P33   |        2012 |         4 |
| WING\|2006\|P33   |        2013 |        18 |
| WING\|2006\|P33   |        2014 |        12 |
| WING\|2006\|P33   |        2015 |         8 |
| WING\|2006\|P33   |        2016 |        11 |
| WING\|2006\|P33   |        2017 |        18 |
| WING\|2006\|P33   |        2018 |        19 |
| WING\|2006\|P33   |        2019 |        36 |
| WING\|2006\|P33   |        2020 |        21 |
| WING\|2006\|P33   |        2021 |        39 |
| WING\|2006\|P33   |        2022 |        23 |
| WING\|2006\|P33   |        2023 |        32 |
| WING\|2006\|P33   |        2024 |        24 |
| WING\|2006\|P33   |        2025 |        18 |
| WING\|2006\|P33   |        2026 |        29 |
| GROVER\|2013\|P38 |        2014 |         1 |

*20 of 147 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "counts") is the table.*

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``paths``)`

![](cited-references_files/figure-html/trajectories-plot-1.png)

Wing (2006) is cited in every year of the corpus and peaks in 2021, with
39 citing papers. The works peak 4 to 15 years after their publication,
Papert (1980) 39 years after it, and the beauty coefficients of the ten
that have one lie between 1.48 and 29.74; the largest is that of Lee
(2011), which peaked with 14 citing papers in 2020, nine years after its
publication. Six of the twelve are called sleeping beauties by the types
of Thor et al., since their first years of citation drew fewer citations
than expected among the works of their year, and more later. Wing (2006)
and Papert (1980) have no beauty coefficient, since they are older than
the corpus and their first years of citation are not in the data.

## The references in one call

The analyses above are also run together:
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md)
with the data alone runs the three core analyses (the ranking, the age
and the years) and returns them in one result; `analysis = "all"` runs
all nine. `n` alone is given to the analyses that list entries; here the
ranking lists 10 works. In `"periods"` and `"turnover"` `n` has its own
meaning (the peaks of a period, the top works compared), and a call of
several analyses leaves it at their defaults.

\
`whole`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, n ``=`` ``10``)`\
`whole`\
`#> references(): 3 analyses`\
`#>   ranking        10 rows`\
`#>   age            19 rows`\
`#>   years          195 rows`\
`#> Take a table with get_results(x, analysis = "ranking")`

The figures of the core analyses together. Run without `cited_span`, the
spectrum covers every cited year, back to the 1830s.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](cited-references_files/figure-html/references-plot-1.png)![](cited-references_files/figure-html/references-plot-2.png)![](cited-references_files/figure-html/references-plot-3.png)

## Every table and figure of the references

Every table and every figure of the references is taken from the one
result of
[`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
in the same way.

\
`# Run: references(data, analysis = )`\
`whole`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``)``                                    ``# the three core analyses`\
`whole`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"all"``)``                  ``# all nine analyses`\
`whole`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``)``          ``# n goes to the analyses that list entries; periods and turnover keep their own`\
`aged`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"age"``, recent ``=`` ``3``)``       ``# one analysis, with its own arguments`\
`whole`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, plot ``=`` ``TRUE``)``                       ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                                   ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"ranking"``)``                             ``# the most cited works`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"age"``)``                                 ``# the age of the references of each citing year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"age"``, table ``=`` ``"papers"``)``               ``# the age of the references of each paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"years"``)``                               ``# references, median and deviation of each cited year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"years"``, table ``=`` ``"references"``)``         ``# the works of each cited year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"periods"``)``                             ``# the spectrum of each period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"periods"``, table ``=`` ``"peaks"``)``            ``# the peak years, and which are sticky`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"concentration"``)``                       ``# Gini, Herfindahl and top shares of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"turnover"``)``                            ``# newcomers, transients, retention of each year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"survival"``)``                            ``# the cohorts of cited works`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"survival"``, table ``=`` ``"survival"``)``        ``# the survival curve of each cohort`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"bursts"``)``                              ``# the bursts, strongest first`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trajectories"``)``                        ``# peak, beauty and type of the most cited works`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"trajectories"``, table ``=`` ``"counts"``)``      ``# their citing papers in each year`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                          ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"ranking"``)``                                    ``# the most cited works, as bars`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"age"``)``                                        ``# ages and shares of recent and old references`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"years"``)``                                      ``# the spectrum with its peaks`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"periods"``)``                                    ``# the rank of each cited year in each period`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"concentration"``)``                              ``# the top shares of each year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"turnover"``)``                                   ``# the four classes of each year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"survival"``)``                                   ``# the survival curve of each cohort`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"bursts"``)``                                     ``# each burst over the years of the corpus`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"trajectories"``)``                               ``# the citing papers of each work, year by year`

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

Burton, R. E., & Kebler, R. W. (1960). The “half-life” of some
scientific and technical literatures. *American Documentation, 11*(1),
18–22. <https://doi.org/10.1002/asi.5090110105>

Chen, C. (2006). CiteSpace II: Detecting and visualizing emerging trends
and transient patterns in scientific literature. *Journal of the
American Society for Information Science and Technology, 57*(3),
359–377. <https://doi.org/10.1002/asi.20317>

Chu, J. S. G., & Evans, J. A. (2021). Slowed canonical progress in large
fields of science. *Proceedings of the National Academy of Sciences,
118*(41), e2021636118. <https://doi.org/10.1073/pnas.2021636118>

Comins, J. A., & Leydesdorff, L. (2017). Identification of long-term
concept-symbols among citations: Do common intellectual histories
structure citation behavior? *Journal of the Association for Information
Science and Technology, 68*(5), 1224–1233.
<https://doi.org/10.1002/asi.23769>

Egghe, L. (1997). Price index and its relation to the mean and median
reference age. *Journal of the American Society for Information Science,
48*(6), 564–573.
<https://doi.org/10.1002/(SICI)1097-4571(199706)48:6%3C564::AID-ASI8%3E3.0.CO;2-S>

Garfield, E. (1955). Citation indexes for science: A new dimension in
documentation through association of ideas. *Science, 122*(3159),
108–111. <https://doi.org/10.1126/science.122.3159.108>

Kaplan, E. L., & Meier, P. (1958). Nonparametric estimation from
incomplete observations. *Journal of the American Statistical
Association, 53*(282), 457–481.
<https://doi.org/10.1080/01621459.1958.10501452>

Ke, Q., Ferrara, E., Radicchi, F., & Flammini, A. (2015). Defining and
identifying Sleeping Beauties in science. *Proceedings of the National
Academy of Sciences, 112*(24), 7426–7431.
<https://doi.org/10.1073/pnas.1424329112>

Kleinberg, J. (2002). Bursty and hierarchical structure in streams. In
*Proceedings of the Eighth ACM SIGKDD International Conference on
Knowledge Discovery and Data Mining* (pp. 91–101). ACM.
<https://doi.org/10.1145/775047.775061>

Kleinberg, J. (2003). Bursty and hierarchical structure in streams.
*Data Mining and Knowledge Discovery, 7*(4), 373–397.
<https://doi.org/10.1023/A:1024940629314>

Laakso, M., & Taagepera, R. (1979). “Effective” number of parties: A
measure with application to West Europe. *Comparative Political Studies,
12*(1), 3–27. <https://doi.org/10.1177/001041407901200101>

Larivière, V., Archambault, É., & Gingras, Y. (2008). Long-term
variations in the aging of scientific literature: From exponential
growth to steady-state science (1900–2004). *Journal of the American
Society for Information Science and Technology, 59*(2), 288–296.
<https://doi.org/10.1002/asi.20744>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Marx, W., Bornmann, L., Barth, A., & Leydesdorff, L. (2014). Detecting
the historical roots of research fields by reference publication year
spectroscopy (RPYS). *Journal of the Association for Information Science
and Technology, 65*(4), 751–764. <https://doi.org/10.1002/asi.23089>

Milojević, S., Radicchi, F., & Walsh, J. P. (2018). Changing
demographics of scientific careers: The rise of the temporary workforce.
*Proceedings of the National Academy of Sciences, 115*(50), 12616–12623.
<https://doi.org/10.1073/pnas.1800478115>

Mukherjee, S., Romero, D. M., Jones, B., & Uzzi, B. (2017). The nearly
universal link between the age of past knowledge and tomorrow’s
breakthroughs in science and technology: The hotspot. *Science Advances,
3*(4), e1601315. <https://doi.org/10.1126/sciadv.1601315>

Price, D. J. de S. (1965). Networks of scientific papers. *Science,
149*(3683), 510–515. <https://doi.org/10.1126/science.149.3683.510>

Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index
of scholarly works, authors, venues, institutions, and concepts.
<https://doi.org/10.48550/arXiv.2205.01833>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education:
A travelogue through five decades. *IEEE Access, 10*, 32361–32380.
<https://doi.org/10.1109/ACCESS.2022.3159674>

Small, H. (1977). A co-citation model of a scientific specialty: A
longitudinal study of collagen research. *Social Studies of Science,
7*(2), 139–166. <https://doi.org/10.1177/030631277700700202>

Thor, A., Bornmann, L., Marx, W., & Mutz, R. (2018). Identifying single
influential publications in a research field: New analysis opportunities
of the CRExplorer. *Scientometrics, 116*(1), 591–608.
<https://doi.org/10.1007/s11192-018-2733-7>

Thor, A., Marx, W., Leydesdorff, L., & Bornmann, L. (2016). Introducing
CitedReferencesExplorer (CRExplorer): A program for reference
publication year spectroscopy with cited references standardization.
*Journal of Informetrics, 10*(2), 503–515.
<https://doi.org/10.1016/j.joi.2016.02.005>

Zhou, H., Dong, K., & Xia, Y. (2023). Knowledge inheritance in
disciplines: Quantifying the successive and distant reuse of references.
*Journal of the Association for Information Science and Technology,
74*(13), 1515–1531. <https://doi.org/10.1002/asi.24833>
