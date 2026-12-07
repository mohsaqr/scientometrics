# Cited references: the knowledge base of a field

The cited references of a field form the knowledge base of the field.
This chapter describes the most cited works and sources, the age of the
references, the historical roots of the field, and the concentration,
turnover, survival, bursts and trajectories of the cited works.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Scientometric studies of research fields cover computational thinking
(Saqr et al., 2021), computing education research (Apiola et al., 2022)
and game concepts in digital learning (Schöbel et al., 2021).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
The references were written as text with
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)
([Reading and preparing bibliographic
data](https://pak.dynasite.org/scientometrics/articles/reading-data.html#resolve))
and contain the first author, year, source, volume, first page and DOI
of each cited work. References without a year are excluded from the
analyses of age and time.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Most cited works

Cited works are ranked by number of citations; `papers` is the number of
citing papers.

\
`ranked`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"ranking"``, n ``=`` ``15``)`\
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

References are available for 745 of the 760 papers. Wing (2006) is cited
by 339 papers (45.5%), Grover (2013) by 133 and Barr (2011) by 106.
Papert (1980) and Weintrop (2015) are cited by 89 papers each. Of the 14
works with a year, 13 were published between 2006 and 2020.
`W7097357612` is the identifier of a work without a description in
OpenAlex.

## Most cited sources

`field = "source"` ranks the journals and proceedings of the cited
works.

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

The SIGCSE proceedings are the most cited source, with 1,387 citations
in 443 papers (59.5%), followed by *Communications of the ACM* with 777
citations in 442 papers. The most cited sources comprise venues of
computing education and journals of educational technology, such as
*Computers & Education* and *Computers in Human Behavior*.

## Age of the references

The age of a reference is the publication year of the citing paper minus
the publication year of the cited work. For the $`n`$ dated references
of a year, of which $`n_r`$ are at most 5 years old and $`n_o`$ at least
10 years old, the Price index (Price, 1970) and the share of old
references are

``` math
\text{Price index} = 100 \, \frac{n_r}{n}, \qquad \text{percent old} = 100 \, \frac{n_o}{n} .
```

Cited works are identified by first author, year and first page in this
and the following analyses. The historical roots are the exception:
works are separated by the text of the reference. Ages below 0 and above
100 years are excluded.

\
`aged`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"age"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``aged``)`

![](cited-references_files/figure-html/age-plot-1.png)

The Price index decreases from 67.5% in 2010 to 39.3% in 2026, and the
share of references at least ten years old increases from 19.3% to
34.8%. The mean age increases from 7.15 to 9.68 years, with a maximum of
11.37 in 2016, and the median age from 4 to 7 years. The values of 2007
and 2009 are based on 3 and 7 papers.

## Historical roots

Reference publication year spectroscopy (Marx et al., 2014) counts the
references $`n_t`$ to works of each year $`t`$ and gives the deviation
$`d_t`$ from the median of the five years around $`t`$:

``` math
d_t = n_t - \operatorname{median}(n_{t-2}, n_{t-1}, n_t, n_{t+1}, n_{t+2}).
```

A peak is a year with a larger deviation than the years before and
after. `cited_span` sets the cited years shown.

\
`roots`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"years"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1950``, ``2010``)``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``roots``)`

![](cited-references_files/figure-html/years-plot-1.png)

The two largest peaks are 1980 and 2006. The five most cited works of
each of these years are:

\
`roots_1980`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"years"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1980``, ``1980``)``)`\
`works_1980`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``roots_1980``, table ``=`` ``"references"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``works_1980``, ``5``)`

| year | reference | citations | papers |
|---:|:---|---:|---:|
| 1980 | Papert SA, 1980 | 89 | 89 |
| 1980 | VYGOTSKY LS, 1980, Harvard University Press eBooks, DOI 10.2307/j.ctvjf9vz4 | 5 | 5 |
| 1980 | 1980, Harvard University Press eBooks, P79, DOI 10.2307/j.ctvjf9vz4.11 | 3 | 3 |
| 1980 | Ericsson KA, 1980, Psychological Review, V87, P215, DOI 10.1037/0033-295x.87.... | 2 | 2 |
| 1980 | Ajzen I, 1980, 기초학문자료센터(KRM) (Korea Research Foundation) | 1 | 1 |

\
`roots_2006`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"years"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2006``, ``2006``)``)`\
`works_2006`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``roots_2006``, table ``=`` ``"references"``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``works_2006``, ``5``)`

| year | reference | citations | papers |
|---:|:---|---:|---:|
| 2006 | Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215 | 339 | 339 |
| 2006 | Braun V, 2006, Qualitative Research in Psychology, V3, P77, DOI 10.1191/14780... | 18 | 18 |
| 2006 | Mislevy RJ, 2006, Educational Measurement Issues and Practice, V25, P6, DOI 1... | 18 | 18 |
| 2006 | Repenning A, 2006, ACM SIGGRAPH Symposium on Video Games (Sandbox), P169, DOI... | 9 | 9 |
| 2006 | Kirschner PA, 2006, Educational Psychologist, V41, P75, DOI 10.1207/s15326985... | 8 | 8 |

Works of 2006 receive 692 references, 332 above the median; 339 of the
references cite Wing (2006). Works of 1980 receive 122 references, 110
above the median; 89 of the references cite Papert (1980).

## Persistence of the roots

The spectroscopy is repeated for each period of five citing years. The
ten largest positive deviations of a period are the peaks of the period.
A cited year is sticky when the year is a peak in at least three periods
that span ten citing years or more.

\
`by_period`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"periods"``, cited_span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1950``, ``2026``)``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_period``)`

![](cited-references_files/figure-html/periods-plot-1.png)

Four cited years are sticky: 1980 and 2006 are peaks in all four
periods, and 1960 and 1986 in three. All other peaks occur in one or two
periods. The shade of a tile is the rank of the deviation within the
period, and the dots mark the peaks.

## Concentration of the citations

The concentration of the citations of each year over the cited works is
measured with the Gini coefficient, the Herfindahl-Hirschman index and
the effective number of works, defined in [The sources of a
field](https://pak.dynasite.org/scientometrics/articles/sources.html#concentration).

\
`concentrated`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"concentration"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``concentrated``)`

![](cited-references_files/figure-html/concentration-plot-1.png)

The number of works cited per year increases from 104 in 2010 to 2,110
in 2026. The Gini coefficient lies between 0.075 and 0.252, because most
works are cited once in a year. From 2014 on, the most cited 1% of the
works receive 4.54% to 9.78% of the citations of a year, without a
consistent direction; the minimum is in 2025.

## Turnover of the cited works

The works cited in a year are newcomers (first citation, cited again
later), transients (cited in that year only), terminators (cited before,
last citation) or continuants (cited before and later). For the set
$`R_t`$ of works cited in year $`t`$, retention is the percentage of the
works of the previous year cited again, and $`J_t`$ the Jaccard index of
the two years:

``` math
\text{retention}_t = 100 \, \frac{|R_{t-1} \cap R_t|}{|R_{t-1}|}, \qquad
J_t = \frac{|R_{t-1} \cap R_t|}{|R_{t-1} \cup R_t|} .
```

The rank correlation is the Spearman correlation between the citations
of the 50 most cited works of a year in that year and in the next.

\
`renewal`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"turnover"``)`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``renewal``)`

![](cited-references_files/figure-html/turnover-plot-1.png)

From 2011 to 2025, transients account for 33.8% to 65.6% of the works
cited in a year. Retention lies between 9.17% and 30.0% from 2011 on,
and between 15% and 25% in 11 of the 16 years. The rank correlations lie
between 0.395 and 0.715. The share of newcomers decreases from 46.5% in
2012 to 5.27% in 2025, in part because works first cited in recent years
have had little time for a second citation.

## Survival of the cited works

The works are grouped in cohorts by the year of the first citation in
the corpus. The share of a cohort still cited after a given number of
years is the product-limit estimate defined in
[Teams](https://pak.dynasite.org/scientometrics/articles/teams-and-gender.html#survival).
Works cited in the last three years of the data count as still cited.

\
`kept`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"survival"``)`\
`cohorts`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``kept``, table ``=`` ``"cohorts"``)`\
`cohorts`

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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``kept``)`

![](cited-references_files/figure-html/survival-plot-1.png)

In the cohorts of 2010 to 2023, 42.1% to 83.3% of the works are cited in
a single year: 54.2% in the cohort of 2013, 71.7% in 2019 and 83.3% in
2023. The median time in use is one year in every cohort from 2007 to
2023 except 2012 (four years). The estimates describe use within the
corpus.

## Citation bursts

A burst is a period in which a work is cited at a higher rate than usual
(Kleinberg, 2003). For $`r_t`$ papers citing the work among the $`d_t`$
papers with references in year $`t`$, the base rate is
$`p_0 = \sum_t r_t / \sum_t d_t`$ and the burst rate $`p_1 = s \, p_0`$.
The cost of year $`t`$ in state $`i`$ (0 base, 1 burst) is

``` math
\sigma_i(t) = -\ln\left[\binom{d_t}{r_t} p_i^{r_t} (1 - p_i)^{d_t - r_t}\right] .
```

Entry into the burst state costs $`\gamma \ln n`$ for $`n`$ years, and
the sequence of states with the lowest total cost is selected. The
weight of a burst is $`\sum_t (\sigma_0(t) - \sigma_1(t))`$ over the
years of the burst. The defaults are $`s = 2`$, $`\gamma = 1`$ and a
minimum of ten citing papers.

\
`bursting`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"bursts"``)`\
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

Of the 147 works cited by at least ten papers, 43 have a burst; the 20
strongest are shown. The strongest burst is that of Tang (2020), from
2021 to 2026 (weight 9.91), followed by Zhang (2019), from 2021 to 2024.
The earliest bursts are those of Wing (2006), from 2007 to 2009, Guzdial
(2008), from 2008 to 2014, and Repenning (2010), from 2010 to 2015.

## Citation trajectories

The trajectory of a work is the number of citing papers per year. For
$`c_t`$ citations $`t`$ years after publication and a peak at $`t_m`$,
the beauty coefficient (Ke et al., 2015) measures delayed recognition as
the distance of the yearly citations below the straight line from
publication to the peak:

``` math
B = \sum_{t=0}^{t_m} \frac{\frac{c_{t_m} - c_0}{t_m}\, t + c_0 - c_t}{\max(1, c_t)} .
```

$`B`$ is 0 for citations that grow along the line and increases with the
delay. The column `type` classifies each work by the deviation of the
yearly citations from the citations expected for works of the same year.

\
`paths`` ``<-`` `[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"trajectories"``, n ``=`` ``12``)`\
`trajectories`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``paths``, table ``=`` ``"trajectories"``)`\
`trajectories`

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

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``paths``)`

![](cited-references_files/figure-html/trajectories-plot-1.png)

Wing (2006) is cited in every year of the corpus and peaks in 2021 with
39 citing papers. Papert (1980) peaks 39 years after publication and the
other works after 4 to 15 years. The beauty coefficients lie between
1.48 and 29.74; the maximum is that of Lee (2011), with a peak of 14
citing papers in 2020. Six of the twelve works are classified as
sleeping beauties. Wing (2006) and Papert (1980) have no coefficient,
because the publication years precede the corpus.

## Further tables and figures

\
[`references`](https://pak.dynasite.org/scientometrics/reference/references.md)`(``ct``, analysis ``=`` ``"ranking"``, field ``=`` ``"author"``)``    ``# most cited first authors`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``aged``, table ``=`` ``"ages"``)``                         ``# age of the references by year`\
`concentrated``                                              ``# concentration by year`\
`renewal``                                                   ``# turnover by year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``aged``, table ``=`` ``"papers"``)``                       ``# reference age of each citing paper`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``roots``, table ``=`` ``"reference_years"``)``             ``# references and deviation of each cited year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_period``, table ``=`` ``"peaks"``)``                   ``# peaks and persistence of each cited year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_period``, table ``=`` ``"periods"``)``                 ``# deviation of each cited year and period`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``kept``, table ``=`` ``"survival"``)``                     ``# survival curve of each cohort`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``paths``, table ``=`` ``"counts"``)``                      ``# citing papers of each work and year`

## References

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Ke, Q., Ferrara, E., Radicchi, F., & Flammini, A. (2015). Defining and
identifying Sleeping Beauties in science. *Proceedings of the National
Academy of Sciences, 112*(24), 7426–7431.
<https://doi.org/10.1073/pnas.1424329112>

Kleinberg, J. (2003). Bursty and hierarchical structure in streams.
*Data Mining and Knowledge Discovery, 7*(4), 373–397.
<https://doi.org/10.1023/A:1024940629314>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Marx, W., Bornmann, L., Barth, A., & Leydesdorff, L. (2014). Detecting
the historical roots of research fields by reference publication year
spectroscopy (RPYS). *Journal of the Association for Information Science
and Technology, 65*(4), 751–764. <https://doi.org/10.1002/asi.23089>

Price, D. J. de S. (1970). Citation measures of hard science, soft
science, technology, and nonscience. In C. E. Nelson & D. K. Pollock
(Eds.), *Communication among scientists and engineers* (pp. 3–22).
Heath.

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Schöbel, S., Saqr, M., & Janson, A. (2021). Two decades of game concepts
in digital learning environments: A bibliometric study and research
agenda. *Computers & Education, 173*, 104296.
<https://doi.org/10.1016/j.compedu.2021.104296>
