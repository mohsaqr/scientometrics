# The citations of a field

The citations a paper receives are the most used measure of its impact,
and the study of them answers three questions: which papers a field
reads most, how unequally attention is shared among its papers, and
which papers the field itself builds on. Raw counts cannot be compared
across papers of different ages or document types: an older paper has
had more time to be cited, and journal articles are cited at other rates
than conference papers (Waltman, 2016). Two families of indicators
correct for this. Ratio indicators divide the citations of a paper by
the mean of a reference set of comparable papers (Waltman et al., 2011);
percentile indicators place each paper in the citation distribution of
its reference set and count the share of a unit’s papers in the top 10%
(Bornmann et al., 2013; Waltman & Schreiber, 2013). Citations can also
be read inside the collection itself: the local citations of a paper are
those it receives from the other papers of the field. The disruption
index asks whether later papers cite a paper in place of the works it
cites or together with them (Funk & Owen-Smith, 2017; Wu et al., 2019).

The chapter follows the methodology that López-Pernas, Saqr and Apiola
(2023) set out for the scientometric study of a field, as applied to
computing education research (Apiola et al., 2022; Apiola et al., 2023)
and to other fields (Saqr et al., 2022; Bobrowicz et al., 2024). The
data follow the scientometric study of computational thinking by Saqr,
Ng, Oyelere and Tedre (2021).

Everything in this chapter is one subject, the citations the papers
receive, and is run in one way:
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md)
with the data runs the core analyses of the citations, and `analysis =`
names one of them.

\
`whole`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``)``                               ``# the core analyses of the citations, together`\
`ranked`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"ranking"``)``        ``# one analysis of the citations`\
`ranked``                                               ``# its tables`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ranked``)``                                         ``# its figure`

The arguments of
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md)
are four.

| Argument | What it says | Values |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography, such as `computational_thinking` |
| `analysis` | Which analyses to run | `"core"` (the default: `"ranking"` and `"distribution"`), `"all"`, or one or more of `"ranking"`, `"distribution"`, `"percentiles"`, `"normalised"`, `"disruption"`, `"local"` |
| `plot` | Whether to draw as well | `FALSE` (the default) or `TRUE` |
| `...` | With one analysis named, the arguments of that analysis; with several, `n` alone | see the next table |

Each analysis has arguments of its own, given after `analysis =`.

| Analysis | Argument | What it says | Default |
|----|----|----|----|
| every one | `span` | The first and the last year read, as `c(2007, 2025)` | every year |
|  | `n` | How many entries are listed, and drawn where the figure draws entries; `Inf` or `"all"` for every one | 20 |
| `"ranking"` | `current_year` | The year citations per year are counted to | this year |
|  | `every` | Rank the papers of each period of this many years on their own | the whole corpus |
| `"distribution"` | `every` | Tabulate each period of this many years on its own | the whole corpus |
| `"percentiles"` | `by` | The columns that make a reference set; must hold `"year"`, may add `"journal"` | `c("year", "type")` |
|  | `unit` | What the shares of the top 10% are summed up for: `"journal"`, `"year"` or `"type"` | `"journal"` |
|  | `min_papers` | The fewest papers a unit needs to be shown | 1 |
|  | `id` | The column that names each paper, such as `"title"` | the column `id` |
| `"normalised"` | `by` | What the ratios are given for: `"papers"`, `"authors"`, `"sources"` or `"countries"` | `"papers"` |
|  | `order_by` | Order by the sum of the ratios (`"total"`) or their mean (`"mean"`) | `"total"` |
|  | `min_papers` | The fewest papers an author, source or country needs | 1 |
|  | `counting` | The credit an author takes for a paper | `"flae_normalized"` |
| `"disruption"` | `window` | The years after a paper in which its citers are counted | 5 |
|  | `min_citations` | The fewest citers a paper needs to be given an index | 1 |
|  | `min_references` | The fewest references a paper needs to be given an index | 1 |
|  | `shared`, `shared_variant` | The references a citer must share for the variant `disruption_shared` | 5, `"threshold"` |
|  | `by` | How a reference is matched to a paper of the data | `c("doi", "title")` |
|  | `id` | The column that names each paper | the column `id` |
| `"local"` | `by` | How a reference is matched to a paper of the data | `c("doi", "title")` |
|  | `id` | The column that names each paper | the column `id` |

## Data and corpus

The data are the papers with “computational thinking” in their title or
abstract that were published in the journals and conferences of
computing education research, as OpenAlex held them on 3 December 2026
(Priem et al., 2022). They ship with the package as
`computational_thinking`. The citations of a paper are those OpenAlex
counted on that day, from every work it indexes; the papers of 2026 had
less than a year to be cited. The local citations and the disruption
index read the reference lists instead, and see only the citations
between the papers of the data. Authors are identified by name as
written, and a paper whose reference list OpenAlex does not hold cites
nothing here.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## The most cited papers

The most cited papers are ranked by their citations, with two
corrections for age. The citations per year divide the citations $`c`$
of a paper of year $`y`$ by its age, $`c / (Y - y + 1)`$, with $`Y`$ the
`current_year`; the normalised citations divide $`c`$ by the mean
citations of the papers of the same year in the data, so that 1 is the
average paper of its year (Waltman, 2016). Citations are counted to 2026
so that the table does not change with the year it is computed in.

\
`ranked`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"ranking"``, n ``=`` ``10``, current_year ``=`` ``2026``)`\
`ranked`

**Most cited papers: 10 of 760**

| paper | doi | citations | citations_per_year | normalized_citations |
|:---|:---|---:|---:|---:|
| Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 10.1145/2576872 | 914 | 70.31 | 13.70 |
| Christian Puhlmann Brackmann, 2017, Workshop in Primary and Secondary Computi... | 10.1145/3137065.3137069 | 537 | 53.70 | 10.92 |
| Shuchi Grover, 2015, Computer Science Education | 10.1080/08993408.2015.1033142 | 535 | 44.58 | 7.48 |
| Paul C. Denny, 2023, ACM Technical Symposium on Computer Science Education (S... | 10.1145/3545945.3569823 | 497 | 124.25 | 28.55 |
| Matti Tedre, 2016, Koli Calling International Conference on Computing Educati... | 10.1145/2999541.2999542 | 452 | 41.09 | 9.53 |
| Linda Werner, 2012, ACM Technical Symposium on Computer Science Education (SI... | 10.1145/2157136.2157200 | 437 | 29.13 | 5.84 |
| Alexander Repenning, 2010, ACM Technical Symposium on Computer Science Educat... | 10.1145/1734263.1734357 | 388 | 22.82 | 5.87 |
| Aman Kumar Yadav, 2011, ACM Technical Symposium on Computer Science Education... | 10.1145/1953163.1953297 | 347 | 21.69 | 3.51 |
| Paul C. Denny, 2024, ACM Technical Symposium on Computer Science Education (S... | 10.1145/3626252.3630909 | 332 | 110.67 | 27.67 |
| Linda M. Seiter, 2013, ACM Conference on International Computing Education Re... | 10.1145/2493394.2493403 | 284 | 20.29 | 5.27 |

The most cited paper, Yadav’s of 2014 in *ACM Transactions on Computing
Education*, has 914 citations, 70.31 a year and 13.70 times the mean of
its year. Eight of the ten appeared between 2010 and 2017. Two recent
SIGCSE papers by Denny stand out once age is taken into account: the
paper of 2023 has 497 citations, 124.25 a year and 28.55 times the mean
of its year, and the paper of 2024 has 332 citations, 110.67 a year and
27.67 times the mean of its year.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ranked``)`

![](citation-indicators_files/figure-html/citations-ranking-plot-1.png)

## The distribution of citations

The distribution of citations is described by the number of papers with
each number of citations and by its quantiles.

\
`spread`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"distribution"``)`\
`spread`

**Citations per paper: 760 papers, mean 29.07, median 9, maximum 914**

| value | count | percent | cumulative_percent |
|------:|------:|--------:|-------------------:|
|     0 |   108 |   14.21 |              14.21 |
|     1 |    64 |    8.42 |              22.63 |
|     2 |    43 |    5.66 |              28.29 |
|     3 |    33 |    4.34 |              32.63 |
|     4 |    36 |    4.74 |              37.37 |
|     5 |    29 |    3.82 |              41.18 |
|     6 |    20 |    2.63 |              43.82 |
|     7 |    22 |    2.89 |              46.71 |
|     8 |    24 |    3.16 |              49.87 |
|     9 |    17 |    2.24 |              52.11 |
|    10 |    14 |    1.84 |              53.95 |
|    11 |    18 |    2.37 |              56.32 |
|    12 |    15 |    1.97 |              58.29 |
|    13 |     7 |   0.921 |              59.21 |
|    14 |    15 |    1.97 |              61.18 |
|    15 |    17 |    2.24 |              63.42 |
|    16 |    13 |    1.71 |              65.13 |
|    17 |    11 |    1.45 |              66.58 |
|    18 |    13 |    1.71 |              68.29 |
|    19 |    11 |    1.45 |              69.74 |

*20 of 124 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "distribution") is the table.*

**summary**

| measure |  value |
|:--------|-------:|
| n       |    760 |
| mean    |  29.07 |
| sd      |  67.07 |
| median  |      9 |
| q25     |      2 |
| q75     |  28.25 |
| p90     |     71 |
| p99     | 338.15 |
| max     |    914 |

The 760 papers have a mean of 29.07 citations and a median of 9, with a
standard deviation of 67.07. 108 papers (14.21%) are uncited and a
quarter have 2 citations or fewer. The third quartile is 28.25, the 90th
percentile 71 and the 99th percentile 338.15, and the most cited paper
has 914. The mean is three times the median because of this long tail.
The figure draws the smallest values, which hold up to 99% of the
papers, so that the bulk of the papers can be read; its caption counts
what is not drawn: 8 of the 760 papers, with 347 to 914 citations.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``spread``)`

![](citation-indicators_files/figure-html/citations-distribution-plot-1.png)

## Percentiles within reference sets

Within a reference set of $`n`$ papers, a paper with $`b`$ papers cited
less and $`e`$ papers cited as often (itself included) has the
percentile rank

``` math
P = 100 \, \frac{b + e/2}{n},
```

so that the mean percentile of every set is 50 (Bornmann et al., 2013).
Its share in the top 10%, $`\tau`$, is the part of its places that lies
in the last $`n/10`$ places of its set, so that tied papers share the
top 10% fractionally (Waltman & Schreiber, 2013). For a unit $`U`$ of
papers, such as a venue,

``` math
\text{PP}_{\text{top 10\%}} = \frac{100}{|U|} \sum_{i \in U} \tau_i ,
```

the indicator of the Leiden Ranking (Waltman et al., 2012), with 10 as
its benchmark. Each paper is also given a class (poorly, fairly,
remarkably or outstandingly cited) from the characteristic scores
$`b_1`$, $`b_2`$ and $`b_3`$ of its set, the mean of the set and the
means of the papers above each (Glänzel & Schubert, 1988).

The reference set of a paper is the papers of the data with the same
year and document type. It is not a field of science: the data hold one
topic, in eleven venues of one field, and three document types. A
percentile here says where a paper stands among the computational
thinking papers of its year and type in these venues, not among all
papers of computing education or of education. The titles name the
papers (`id = "title"`).

\
`percentiled`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"percentiles"``, id ``=`` ``"title"``)`\
`percentiled`

**Percentiles of citation impact, by year and type**

| paper | year | type | journal | citations | set_size | percentile | top_10 | top_1 | class |
|:---|---:|:---|:---|---:|---:|---:|---:|---:|:---|
| Computational thinking | 2007 | conference-paper | ACM Technical Symposium on Computer Science Education (SIGCSE) | 113 | 3 | 83.33 | 0.3 | 0.03 | outstandingly |
| An Overview of Computational Thinking | 2019 | article | International Journal of Computer Science Education in Schools | 213 | 16 | 96.88 | 1 | 0.16 | outstandingly |
| The long quest for computational thinking | 2016 | conference-paper | Koli Calling International Conference on Computing Education Research | 452 | 22 | 97.73 | 1 | 0.22 | outstandingly |
| Thinking about computational thinking | 2009 | conference-paper | ACM Technical Symposium on Computer Science Education (SIGCSE) | 264 | 8 | 93.75 | 0.8 | 0.08 | outstandingly |
| Recognizing computational thinking patterns | 2011 | conference-paper | ACM Technical Symposium on Computer Science Education (SIGCSE) | 203 | 9 | 72.22 | 0 | 0 | fairly |
| Introducing computational thinking in education courses | 2011 | conference-paper | ACM Technical Symposium on Computer Science Education (SIGCSE) | 347 | 9 | 94.44 | 0.9 | 0.09 | outstandingly |
| Computational Thinking in Elementary and Secondary Teacher Education | 2014 | article | ACM Transactions on Computing Education | 914 | 4 | 87.50 | 0.4 | 0.04 | outstandingly |
| Computational Thinking: A Disciplinary Perspective | 2021 | article | Informatics in Education | 151 | 30 | 98.33 | 1 | 0.3 | outstandingly |
| A Framework for Decomposition in Computational Thinking | 2019 | conference-paper | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 96 | 54 | 95.37 | 1 | 0 | remarkably |
| A framework for computational thinking across the curriculum | 2010 | conference-paper | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 159 | 16 | 90.62 | 0.6 | 0 | fairly |
| A Model for Developing Computational Thinking Skills | 2020 | article | Informatics in Education | 155 | 17 | 91.18 | 0.7 | 0 | remarkably |
| Assessing Computational Thinking in CS Unplugged Activities | 2017 | conference-paper | ACM Technical Symposium on Computer Science Education (SIGCSE) | 162 | 32 | 95.31 | 1 | 0 | fairly |
| Teaching how to teach computational thinking | 2018 | conference-paper | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 93 | 33 | 98.48 | 1 | 0.33 | outstandingly |
| Computational Thinking Relationship with Digital Competence | 2018 | article | Informatics in Education | 90 | 12 | 54.17 | 0 | 0 | fairly |
| cs4fn and computational thinking unplugged | 2013 | conference-paper | Workshop in Primary and Secondary Computing Education | 48 | 26 | 63.46 | 0 | 0 | poorly |
| Computational Thinking and Expository Writing in the Middle School | 2011 | article | ACM Transactions on Computing Education | 133 | 2 | 75 | 0.2 | 0.02 | outstandingly |
| Promoting computational thinking with programming | 2012 | conference-paper | Workshop in Primary and Secondary Computing Education | 42 | 11 | 68.18 | 0 | 0 | poorly |
| Relationships: computational thinking, pedagogy of programming, and Bloom's T... | 2015 | conference-paper | Workshop in Primary and Secondary Computing Education | 228 | 23 | 93.48 | 1 | 0 | outstandingly |
| Assessing computational thinking: an overview of the field | 2021 | article | Computer Science Education | 73 | 30 | 91.67 | 1 | 0 | remarkably |
| The fairy performance assessment: measuring computational thinking in middle ... | 2012 | conference-paper | ACM Technical Symposium on Computer Science Education (SIGCSE) | 437 | 11 | 95.45 | 1 | 0.11 | outstandingly |

*20 of 760 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "papers") is the table.*

**sets**

| year | type | papers | mean_citations | b1 | b2 | b3 | percent_poorly | percent_fairly | percent_remarkably | percent_outstandingly |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2007 | conference-paper | 3 | 78.33 | 78.33 | 98 | 113 | 33.33 | 33.33 | 0 | 33.33 |
| 2009 | conference-paper | 8 | 60.12 | 60.12 | 138.33 | 264 | 62.50 | 25 | 0 | 12.50 |
| 2010 | article | 1 | 18 | 18 | 18 | 18 |  |  |  |  |
| 2010 | conference-paper | 16 | 69.12 | 69.12 | 202.25 | 388 | 75 | 18.75 | 0 | 6.25 |
| 2011 | article | 2 | 72.50 | 72.50 | 133 | 133 | 50 | 0 | 0 | 50 |
| 2011 | conference-paper | 9 | 104.78 | 104.78 | 254.33 | 347 | 66.67 | 22.22 | 0 | 11.11 |
| 2012 | conference-paper | 11 | 74.82 | 74.82 | 224.67 | 437 | 72.73 | 18.18 | 0 | 9.09 |
| 2013 | conference-paper | 26 | 53.85 | 53.85 | 130.62 | 207.33 | 69.23 | 19.23 | 7.69 | 3.85 |
| 2014 | article | 4 | 248.25 | 248.25 | 914 | 914 | 75 | 0 | 0 | 25 |
| 2014 | conference-paper | 21 | 32.14 | 32.14 | 62.25 | 153 | 61.90 | 33.33 | 0 | 4.76 |
| 2015 | article | 3 | 274.67 | 274.67 | 535 | 535 | 66.67 | 0 | 0 | 33.33 |
| 2015 | conference-paper | 23 | 45.04 | 45.04 | 160.80 | 227 | 78.26 | 8.70 | 4.35 | 8.70 |
| 2016 | article | 2 | 127.50 | 127.50 | 219 | 219 | 50 | 0 | 0 | 50 |
| 2016 | conference-paper | 22 | 40.14 | 40.14 | 167.25 | 452 | 81.82 | 13.64 | 0 | 4.55 |
| 2017 | article | 8 | 87.50 | 87.50 | 139.75 | 188 | 50 | 37.50 | 0 | 12.50 |
| 2017 | conference-paper | 32 | 39.59 | 39.59 | 166.83 | 537 | 81.25 | 15.62 | 0 | 3.12 |
| 2018 | article | 12 | 76.08 | 76.08 | 115.29 | 141.33 | 41.67 | 33.33 | 16.67 | 8.33 |
| 2018 | conference-paper | 33 | 19.48 | 19.48 | 45 | 70 | 63.64 | 24.24 | 6.06 | 6.06 |
| 2019 | article | 16 | 59.44 | 59.44 | 95.86 | 213 | 56.25 | 37.50 | 0 | 6.25 |
| 2019 | conference-paper | 54 | 27.44 | 27.44 | 71.50 | 100 | 70.37 | 16.67 | 9.26 | 3.70 |
| 2019 | review | 1 | 154 | 154 | 154 | 154 |  |  |  |  |
| 2020 | article | 17 | 52.24 | 52.24 | 126.40 | 202.50 | 70.59 | 17.65 | 5.88 | 5.88 |
| 2020 | conference-paper | 53 | 16.42 | 16.42 | 32.41 | 50.62 | 58.49 | 26.42 | 7.55 | 7.55 |
| 2021 | article | 30 | 35.30 | 35.30 | 62.27 | 90.75 | 63.33 | 23.33 | 10 | 3.33 |
| 2021 | conference-paper | 41 | 11.44 | 11.44 | 22.19 | 40 | 60.98 | 29.27 | 4.88 | 4.88 |
| 2021 | review | 1 | 50 | 50 | 50 | 50 |  |  |  |  |
| 2022 | article | 12 | 26.58 | 26.58 | 45.20 | 68 | 58.33 | 33.33 | 0 | 8.33 |
| 2022 | conference-paper | 48 | 6.08 | 6.08 | 13.35 | 18.29 | 64.58 | 20.83 | 8.33 | 6.25 |
| 2022 | review | 1 | 23 | 23 | 23 | 23 |  |  |  |  |
| 2023 | article | 24 | 14.25 | 14.25 | 25.60 | 37.75 | 58.33 | 25 | 8.33 | 8.33 |
| 2023 | conference-paper | 41 | 17.07 | 17.07 | 258.50 | 497 | 95.12 | 2.44 | 0 | 2.44 |
| 2023 | review | 1 | 107 | 107 | 107 | 107 |  |  |  |  |
| 2024 | article | 19 | 11.63 | 11.63 | 19.62 | 28.33 | 57.89 | 26.32 | 5.26 | 10.53 |
| 2024 | conference-paper | 46 | 11.11 | 11.11 | 79.40 | 332 | 89.13 | 8.70 | 0 | 2.17 |
| 2024 | review | 1 | 60 | 60 | 60 | 60 |  |  |  |  |
| 2025 | article | 14 | 7.71 | 7.71 | 14.80 | 34 | 64.29 | 28.57 | 0 | 7.14 |
| 2025 | conference-paper | 30 | 2.10 | 2.10 | 5 | 7.75 | 66.67 | 20 | 10 | 3.33 |
| 2025 | review | 3 | 16 | 16 | 36 | 36 | 66.67 | 0 | 0 | 33.33 |
| 2026 | article | 27 | 0.704 | 0.704 | 1.58 | 2.75 | 55.56 | 29.63 | 11.11 | 3.70 |
| 2026 | conference-paper | 42 | 0.357 | 0.357 | 1.88 | 2.75 | 80.95 | 9.52 | 4.76 | 4.76 |
| 2026 | review | 2 | 0 | 0 | 0 | 0 |  |  |  |  |

**units**

| journal | papers | mean_percentile | pp_top_10 | pp_top_1 | percent_outstandingly |
|:---|---:|---:|---:|---:|---:|
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 50.95 | 8.77 | 0.922 | 4.63 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 48.99 | 10.05 | 1.25 | 3.70 |
| Workshop in Primary and Secondary Computing Education | 67 | 52.26 | 11.57 | 1.75 | 7.46 |
| Informatics in Education | 63 | 51.44 | 7.20 | 0.587 | 4.92 |
| Computer Science Education | 61 | 50.71 | 10.52 | 0.713 | 6.78 |
| ACM Conference on International Computing Education Research (ICER) | 49 | 42.76 | 13.47 | 0.531 | 8.16 |
| Koli Calling International Conference on Computing Education Research | 44 | 49.13 | 9.66 | 0.545 | 7.14 |
| ACM Transactions on Computing Education | 40 | 58.95 | 14.25 | 1.70 | 17.95 |
| International Journal of Computer Science Education in Schools | 33 | 36.09 | 9.85 | 1.53 | 9.38 |
| ACM Global Computing Education Conference (CompEd) | 10 | 44.90 | 0 | 0 | 0 |
| Australasian Computing Education Conference | 4 | 74.99 | 50 | 0 | 0 |

The 760 papers fall into 41 sets, many of them small: the articles of
2010 form a set of one paper, those of 2011 a set of two and those of
2014 a set of four. In a small set the percentile is coarse. Yadav’s
paper of 2014, the most cited of the corpus with 914 citations, has the
percentile 87.50 and a share of 0.4 in the top 10%: it is first of the
four articles of its year, and the top tenth of a set of four is 0.4 of
a place. Within a year, articles are cited more than conference papers:
248.25 citations against 32.14 on average in 2014, and 59.44 against
27.44 in 2019.

Of the venues, *ACM Transactions on Computing Education* has 14.25% of
its 40 papers in the top 10% of their sets and the ICER conference
13.47% of 49; SIGCSE, the largest venue with 281 papers, has 8.77% and
*Informatics in Education* 7.20%. The 50% of the Australasian Computing
Education Conference and the 0% of CompEd rest on 4 and 10 papers.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``percentiled``)`

![](citation-indicators_files/figure-html/citations-percentiles-plot-1.png)

How much the document type matters is seen when the sets are the year
alone and the shares are summed up by type.

\
`by_type`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"percentiles"``, by ``=`` ``"year"``, unit ``=`` ``"type"``)`\
`by_type_units`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``by_type``, table ``=`` ``"units"``)`\
`by_type_units`

| type | papers | mean_percentile | pp_top_10 | pp_top_1 | percent_outstandingly |
|:---|---:|---:|---:|---:|---:|
| conference-paper | 559 | 43.16 | 5.57 | 0.487 | 2.50 |
| article | 191 | 68.41 | 21.24 | 2.31 | 8.38 |
| review | 10 | 80.47 | 43.00 | 4.70 | 20 |

Against the papers of their year alone, the 191 articles have 21.24% of
their papers in the top 10% and a mean percentile of 68.41, the 559
conference papers 5.57% and 43.16, and the 10 reviews 43.00% and 80.47.
A reference set that leaves out the type would rank venues largely by
how many articles they publish.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_type``)`

![](citation-indicators_files/figure-html/citations-percentiles-type-plot-1.png)

## Normalised citation scores

The normalised citation score of a paper $`i`$ of year $`y`$ divides its
citations by the mean citations of the papers of that year in the data,

``` math
\text{NCS}_i = \frac{c_i}{\bar{c}_{y}}, \qquad
\text{MNCS}_U = \frac{1}{|U|} \sum_{i \in U} \text{NCS}_i ,
```

and the mean normalised citation score of a unit $`U`$ is the mean over
its papers (Waltman et al., 2011). The reference set is the year alone,
within the data: neither the field nor the document type enters. The
score is therefore not the field-normalised MNCS of the Leiden Ranking,
which is why its columns are named `ncs_within_data`; it says how a
paper compares with the computational thinking papers of its year in
these venues.

\
`normalised`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"normalised"``, n ``=`` ``10``)`\
`normalised`

**Citations over the mean of the year in the data, by papers: 10 of
760**

| paper | year | citations | year_mean_citations | ncs_within_data |
|:---|---:|---:|---:|---:|
| Paul C. Denny, 2023, ACM Technical Symposium on Computer Science Education (S... | 2023 | 497 | 17.41 | 28.55 |
| Paul C. Denny, 2024, ACM Technical Symposium on Computer Science Education (S... | 2024 | 332 | 12 | 27.67 |
| Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 2014 | 914 | 66.72 | 13.70 |
| Christian Puhlmann Brackmann, 2017, Workshop in Primary and Secondary Computi... | 2017 | 537 | 49.17 | 10.92 |
| Fiona Fairlie, 2026, ACM Transactions on Computing Education | 2026 | 5 | 0.479 | 10.44 |
| Wendy Huang, 2020, Computer Science Education | 2020 | 250 | 25.11 | 9.95 |
| Matti Tedre, 2016, Koli Calling International Conference on Computing Educati... | 2016 | 452 | 47.42 | 9.53 |
| Zhixian Christopher Liding, 2026, ACM Technical Symposium on Computer Science... | 2026 | 4 | 0.479 | 8.35 |
| Jurgita Bagdonaite, 2025, Informatics in Education | 2025 | 36 | 4.66 | 7.73 |
| Shuchi Grover, 2015, Computer Science Education | 2015 | 535 | 71.54 | 7.48 |

**years**

| year | papers | mean_citations |
|-----:|-------:|---------------:|
| 2007 |      3 |          78.33 |
| 2009 |      8 |          60.12 |
| 2010 |     17 |          66.12 |
| 2011 |     11 |          98.91 |
| 2012 |     11 |          74.82 |
| 2013 |     26 |          53.85 |
| 2014 |     25 |          66.72 |
| 2015 |     26 |          71.54 |
| 2016 |     24 |          47.42 |
| 2017 |     40 |          49.17 |
| 2018 |     45 |          34.58 |
| 2019 |     71 |          36.44 |
| 2020 |     70 |          25.11 |
| 2021 |     72 |          21.92 |
| 2022 |     61 |          10.39 |
| 2023 |     66 |          17.41 |
| 2024 |     66 |             12 |
| 2025 |     47 |           4.66 |
| 2026 |     71 |          0.479 |

The mean citations of a year fall from 98.91 for the papers of 2011 to
4.66 for those of 2025 and 0.479 for those of 2026. A mean so close to
zero makes a few citations a large ratio: a paper of 2026 with 5
citations has a score of 10.44 and another with 4 citations 8.35,
between papers with hundreds of citations. The two papers by Denny have
the highest scores, 28.55 and 27.67.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``normalised``)`

![](citation-indicators_files/figure-html/citations-normalised-plot-1.png)

The papers of the last, incomplete year are better left out of the
reference sets, with `span`.

\
`normalised_to_2025`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"normalised"``, n ``=`` ``10``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2007``, ``2025``)``)`\
`normalised_to_2025`

**Citations over the mean of the year in the data, by papers: 10 of
689**

| paper | year | citations | year_mean_citations | ncs_within_data |
|:---|---:|---:|---:|---:|
| Paul C. Denny, 2023, ACM Technical Symposium on Computer Science Education (S... | 2023 | 497 | 17.41 | 28.55 |
| Paul C. Denny, 2024, ACM Technical Symposium on Computer Science Education (S... | 2024 | 332 | 12 | 27.67 |
| Aman Kumar Yadav, 2014, ACM Transactions on Computing Education | 2014 | 914 | 66.72 | 13.70 |
| Christian Puhlmann Brackmann, 2017, Workshop in Primary and Secondary Computi... | 2017 | 537 | 49.17 | 10.92 |
| Wendy Huang, 2020, Computer Science Education | 2020 | 250 | 25.11 | 9.95 |
| Matti Tedre, 2016, Koli Calling International Conference on Computing Educati... | 2016 | 452 | 47.42 | 9.53 |
| Jurgita Bagdonaite, 2025, Informatics in Education | 2025 | 36 | 4.66 | 7.73 |
| Shuchi Grover, 2015, Computer Science Education | 2015 | 535 | 71.54 | 7.48 |
| Orit Hazzan, 2025, ACM Transactions on Computing Education | 2025 | 34 | 4.66 | 7.30 |
| Peter James Denning, 2021, Informatics in Education | 2021 | 151 | 21.92 | 6.89 |

**years**

| year | papers | mean_citations |
|-----:|-------:|---------------:|
| 2007 |      3 |          78.33 |
| 2009 |      8 |          60.12 |
| 2010 |     17 |          66.12 |
| 2011 |     11 |          98.91 |
| 2012 |     11 |          74.82 |
| 2013 |     26 |          53.85 |
| 2014 |     25 |          66.72 |
| 2015 |     26 |          71.54 |
| 2016 |     24 |          47.42 |
| 2017 |     40 |          49.17 |
| 2018 |     45 |          34.58 |
| 2019 |     71 |          36.44 |
| 2020 |     70 |          25.11 |
| 2021 |     72 |          21.92 |
| 2022 |     61 |          10.39 |
| 2023 |     66 |          17.41 |
| 2024 |     66 |             12 |
| 2025 |     47 |           4.66 |

Without 2026 the ranking holds 689 papers, and the two papers of 2026
give their places to a paper of 2025 with 34 citations (7.30) and one of
2021 with 151 (6.89).

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``normalised_to_2025``)`

![](citation-indicators_files/figure-html/citations-normalised-span-plot-1.png)

The mean scores of the venues compare them by the citations of their
papers relative to their year.

\
`by_venue`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"normalised"``, by ``=`` ``"sources"``, order_by ``=`` ``"mean"``)`\
`by_venue`

**Citations over the mean of the year in the data, by sources: 11 of
11**

| name | papers | citations | mean_citations | mean_ncs_within_data | credit | credited_citations | total_ncs_within_data |
|:---|---:|---:|---:|---:|---:|---:|---:|
| ACM Transactions on Computing Education | 40 | 2,456 | 61.40 | 2.33 | 40 | 2,456 | 93.27 |
| Informatics in Education | 63 | 2,546 | 40.41 | 1.89 | 63 | 2,546 | 118.85 |
| Computer Science Education | 61 | 2,156 | 35.34 | 1.49 | 61 | 2,156 | 90.75 |
| International Journal of Computer Science Education in Schools | 33 | 873 | 26.45 | 1.09 | 33 | 873 | 36.04 |
| Australasian Computing Education Conference | 4 | 87 | 21.75 | 1.03 | 4 | 87 | 4.14 |
| ACM Technical Symposium on Computer Science Education (SIGCSE) | 281 | 7,139 | 25.41 | 0.833 | 281 | 7,139 | 234.12 |
| Workshop in Primary and Secondary Computing Education | 67 | 2,210 | 32.99 | 0.748 | 67 | 2,210 | 50.13 |
| Koli Calling International Conference on Computing Education Research | 44 | 1,107 | 25.16 | 0.741 | 44 | 1,107 | 32.60 |
| ACM Conference on International Computing Education Research (ICER) | 49 | 1,062 | 21.67 | 0.664 | 49 | 1,062 | 32.55 |
| ACM Conference on Innovation and Technology in Computer Science Education (IT... | 108 | 2,380 | 22.04 | 0.6 | 108 | 2,380 | 64.81 |
| ACM Global Computing Education Conference (CompEd) | 10 | 75 | 7.50 | 0.275 | 10 | 75 | 2.75 |

**years**

| year | papers | mean_citations |
|-----:|-------:|---------------:|
| 2007 |      3 |          78.33 |
| 2009 |      8 |          60.12 |
| 2010 |     17 |          66.12 |
| 2011 |     11 |          98.91 |
| 2012 |     11 |          74.82 |
| 2013 |     26 |          53.85 |
| 2014 |     25 |          66.72 |
| 2015 |     26 |          71.54 |
| 2016 |     24 |          47.42 |
| 2017 |     40 |          49.17 |
| 2018 |     45 |          34.58 |
| 2019 |     71 |          36.44 |
| 2020 |     70 |          25.11 |
| 2021 |     72 |          21.92 |
| 2022 |     61 |          10.39 |
| 2023 |     66 |          17.41 |
| 2024 |     66 |             12 |
| 2025 |     47 |           4.66 |
| 2026 |     71 |          0.479 |

The four journals have the highest mean scores, all above 1: *ACM
Transactions on Computing Education* 2.33, *Informatics in Education*
1.89, *Computer Science Education* 1.49 and the *International Journal
of Computer Science Education in Schools* 1.09. Every conference with
more than four papers lies below 1, from SIGCSE with 0.833 to ITiCSE
with 0.6 and CompEd with 0.275. The ICER conference has a mean score of
0.664 although 13.47% of its papers are in the top 10% of the sets of
their year and type: normalised by the year alone, its conference papers
are compared with articles that are cited more. With one field and the
year as the only reference, the mean score of a venue mixes its impact
with its document type; the percentiles by year and type separate the
two.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``by_venue``)`

![](citation-indicators_files/figure-html/citations-normalised-sources-plot-1.png)

## Local citations

The local citation score (LCS) of a paper is the number of other papers
of the data that cite it; the global citation score (GCS) is the count
of the database, from everywhere (Garfield, 2004). A paper with many
global and few local citations is read mostly outside the field the data
cover. The local scores need the references of the papers to be matched
to the papers of the data, by DOI first and by title when a reference
has no DOI.

\
`local`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"local"``)`\
`local`

**Local citations: 330 of 760 papers are cited by another paper of the
data**

| id | lcs | gcs | year | title | journal | doi |
|:---|---:|---:|---:|:---|:---|:---|
| 7 | 44 | 914 | 2014 | Computational Thinking in Elementary and Secondary Teacher Education | ACM Transactions on Computing Education | 10.1145/2576872 |
| 20 | 44 | 437 | 2012 | The fairy performance assessment: measuring computational thinking in middle ... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2157136.2157200 |
| 599 | 30 | 535 | 2015 | Designing for deeper learning in a blended computer science course for middle... | Computer Science Education | 10.1080/08993408.2015.1033142 |
| 26 | 28 | 284 | 2013 | Modeling the learning progressions of computational thinking of primary grade... | ACM Conference on International Computing Education Research (ICER) | 10.1145/2493394.2493403 |
| 3 | 26 | 452 | 2016 | The long quest for computational thinking | Koli Calling International Conference on Computing Education Research | 10.1145/2999541.2999542 |
| 40 | 25 | 388 | 2010 | Scalable game design and the development of a checklist for getting computati... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1734263.1734357 |
| 5 | 20 | 203 | 2011 | Recognizing computational thinking patterns | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1953163.1953241 |
| 87 | 19 | 219 | 2016 | Bebras - a Sustainable Community Building Model for the Concept Based Learnin... | Informatics in Education | 10.15388/infedu.2016.02 |
| 427 | 19 | 261 | 2015 | Dr. Scratch: a Web Tool to Automatically Evaluate Scratch Projects | Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818338 |
| 27 | 18 | 153 | 2014 | Introducing teachers to computational thinking using unplugged storytelling | Workshop in Primary and Secondary Computing Education | 10.1145/2670757.2670767 |
| 93 | 17 | 81 | 2019 | Development of a Lean Computational Thinking Abilities Assessment for Middle ... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/3287324.3287390 |
| 6 | 16 | 347 | 2011 | Introducing computational thinking in education courses | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/1953163.1953297 |
| 10 | 15 | 159 | 2010 | A framework for computational thinking across the curriculum | ACM Conference on Innovation and Technology in Computer Science Education (IT... | 10.1145/1822090.1822126 |
| 583 | 15 | 71 | 2017 | Exploring Bebras Tasks Content and Performance: A Multinational Study | Informatics in Education | 10.15388/infedu.2017.03 |
| 29 | 14 | 537 | 2017 | Development of Computational Thinking Skills through Unplugged Activities in ... | Workshop in Primary and Secondary Computing Education | 10.1145/3137065.3137069 |
| 18 | 13 | 228 | 2015 | Relationships: computational thinking, pedagogy of programming, and Bloom's T... | Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818315 |
| 108 | 13 | 165 | 2018 | Computational thinking in elementary classrooms: measuring teacher understand... | Computer Science Education | 10.1080/08993408.2018.1560550 |
| 426 | 13 | 192 | 2015 | A Pilot Computer Science and Programming Course for Primary School Students | Workshop in Primary and Secondary Computing Education | 10.1145/2818314.2818328 |
| 16 | 12 | 133 | 2011 | Computational Thinking and Expository Writing in the Middle School | ACM Transactions on Computing Education | 10.1145/1993069.1993073 |
| 63 | 12 | 132 | 2019 | PRADA: A Practical Model for Integrating Computational Thinking in K-12 Educa... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/3287324.3287431 |

**authors**

| author                 | papers | local_citations |
|:-----------------------|-------:|----------------:|
| Alexander Repenning    |     20 |             122 |
| Aman Kumar Yadav       |     16 |              86 |
| Kyu Han Koh            |      9 |              76 |
| Susanne E. Hambrusch   |      5 |              73 |
| John T. Korb           |      3 |              70 |
| Ashok Ram Basawapatna  |     11 |              69 |
| David Christopher Webb |      4 |              63 |
| Diana M. Franklin      |     18 |              61 |
| Chris Mayfield         |      3 |              60 |
| Ninger Zhou            |      2 |              60 |
| Tiffany M. Barnes      |     18 |              44 |
| Damon Chizuru Kawamoto |      1 |              44 |
| Jill Denner            |      1 |              44 |
| Linda Werner           |      1 |              44 |
| Shannon Campe          |      1 |              44 |
| Amber Settle           |      8 |              42 |
| Veronica Catete        |     12 |              39 |
| Yihuan Dong            |      8 |              37 |
| Hilarie Nickerson      |      6 |              37 |
| Maya Israel            |     18 |              36 |

*20 of 1,756 rows shown; knitr::knit_print(x, n = "all") shows every
row, get_results(x, "authors") is the table.*

**matching**

| rule  | references | percent_references | own_paper | several_papers |
|:------|-----------:|-------------------:|----------:|---------------:|
| doi   |      1,309 |               7.32 |         0 |              0 |
| title |          0 |                  0 |         0 |              0 |
| none  |     16,564 |              92.68 |         0 |              0 |

Of the references of the corpus, 1,309 (7.32%) are matched to a paper of
the data, all by DOI, and 16,564 (92.68%) cite works outside it; 330 of
the 760 papers are cited by at least one other paper of the data. The
two most locally cited papers have 44 local citations each: Yadav’s of
2014 (914 global) and the fairy performance assessment of 2012 (437
global). Global and local counts do not rank the papers alike. The lean
assessment of computational thinking abilities of 2019 has 17 local
citations of 81, while the unplugged activities paper of 2017 has 14 of
537 and is read mostly outside these venues. Among the authors, counted
as written, Repenning has 122 local citations over 20 papers and Yadav
86 over 16.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``local``)`

![](citation-indicators_files/figure-html/citations-local-plot-1.png)

The figure draws the 20 papers the table lists; `n` sets how many, for
both.

## Disruption

The disruption index of Funk and Owen-Smith (2017), applied to science
by Wu, Wang and Evans (2019), asks whether later papers cite a paper in
place of the works it cites, in which case the paper displaced its
predecessors, or together with them, in which case it consolidated them.
For a focal paper,

``` math
D = \frac{n_i - n_j}{n_i + n_j + n_k},
```

where $`n_i`$ is the number of later papers that cite the focal paper
and none of its references, $`n_j`$ the number that cite the focal paper
and at least one of its references, and $`n_k`$ the number that cite at
least one of its references but not the focal paper. $`D`$ runs from
$`-1`$, complete consolidation, to $`1`$, complete disruption. The
citers are the papers of the data published in the five years after the
focal paper (CD5, as Park et al., 2023), found by the same matching of
references as the local citations. Only the 7.32% of references matched
to a paper of the data link papers to papers; the other references are
works outside the data, known by their author, year and page, and are
counted in $`n_j`$ and $`n_k`$ when a later paper cites them too.

\
`disrupted`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"disruption"``, id ``=`` ``"title"``)`\
`disrupted`

**Disruption, 5-year window**

| paper | year | references | citations | n_i | n_j | n_k | disruption | disruption_nok | disruption_shared | window_complete |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| Computational thinking | 2007 | 2 | 3 | 0 | 3 | 25 | -0.107 | -1 | 1 | no |
| An Overview of Computational Thinking | 2019 | 25 | 4 | 0 | 4 | 187 | -0.0209 | -1 | 0.069 | yes |
| The long quest for computational thinking | 2016 | 45 | 17 | 2 | 15 | 148 | -0.0788 | -0.765 | 0.474 | yes |
| Thinking about computational thinking | 2009 | 8 | 5 | 0 | 5 | 48 | -0.0943 | -1 | 1 | yes |
| Recognizing computational thinking patterns | 2011 | 12 | 9 | 1 | 8 | 15 | -0.292 | -0.778 | 0.7 | yes |
| Introducing computational thinking in education courses | 2011 | 9 | 3 | 0 | 3 | 51 | -0.0556 | -1 | 0.333 | yes |
| Computational Thinking in Elementary and Secondary Teacher Education | 2014 | 22 | 16 | 0 | 16 | 93 | -0.147 | -1 | 0.75 | yes |
| Computational Thinking: A Disciplinary Perspective | 2021 | 128 | 3 | 0 | 3 | 182 | -0.0162 | -1 | -0.0263 | yes |
| A Framework for Decomposition in Computational Thinking | 2019 | 18 | 0 | 0 | 0 | 180 |  |  |  | yes |
| A framework for computational thinking across the curriculum | 2010 | 4 | 7 | 0 | 7 | 42 | -0.143 | -1 | 1 | yes |
| A Model for Developing Computational Thinking Skills | 2020 | 64 | 3 | 0 | 3 | 197 | -0.015 | -1 | 0.0175 | yes |
| Assessing Computational Thinking in CS Unplugged Activities | 2017 | 12 | 4 | 0 | 4 | 147 | -0.0265 | -1 | 0.4 | yes |
| Teaching how to teach computational thinking | 2018 | 17 | 8 | 1 | 7 | 178 | -0.0323 | -0.75 | 0.364 | yes |
| Computational Thinking Relationship with Digital Competence | 2018 | 27 | 2 | 0 | 2 | 201 | -0.00985 | -1 | 0.105 | yes |
| cs4fn and computational thinking unplugged | 2013 | 10 | 4 | 0 | 4 | 70 | -0.0541 | -1 | 1 | yes |
| Computational Thinking and Expository Writing in the Middle School | 2011 | 24 | 2 | 1 | 1 | 56 | 0 | 0 | 0.667 | yes |
| Promoting computational thinking with programming | 2012 | 17 | 0 | 0 | 0 | 16 |  |  |  | yes |
| Relationships: computational thinking, pedagogy of programming, and Bloom's T... | 2015 | 28 | 5 | 0 | 5 | 116 | -0.0413 | -1 | 0.833 | yes |
| Assessing computational thinking: an overview of the field | 2021 | 5 | 4 | 0 | 4 | 163 | -0.024 | -1 | 1 | yes |
| The fairy performance assessment: measuring computational thinking in middle ... | 2012 | 14 | 8 | 0 | 8 | 75 | -0.0964 | -1 | 1 | yes |

*20 of 760 rows shown; knitr::knit_print(x, n = "all") shows every row,
get_results(x, "disruption") is the table.*

**years**

| year | papers | with_references | scored | mean_disruption | median_disruption | percent_disruptive | percent_consolidating | mean_disruption_nok | window_complete |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| 2007 | 3 | 3 | 3 | -0.0714 | -0.0714 | 0 | 100 | -1 | no |
| 2009 | 8 | 7 | 5 | -0.0278 | -0.0377 | 20 | 80 | -0.6 | yes |
| 2010 | 17 | 16 | 11 | 0.193 | -0.0204 | 36.36 | 63.64 | -0.288 | yes |
| 2011 | 11 | 11 | 7 | 0.0779 | -0.0339 | 14.29 | 71.43 | -0.483 | yes |
| 2012 | 11 | 10 | 5 | -0.0744 | -0.0964 | 20 | 80 | -0.633 | yes |
| 2013 | 26 | 25 | 15 | -0.0236 | -0.0278 | 20 | 80 | -0.579 | yes |
| 2014 | 25 | 23 | 14 | 0.0447 | -0.0143 | 21.43 | 71.43 | -0.405 | yes |
| 2015 | 26 | 26 | 12 | -0.0612 | -0.0538 | 8.33 | 91.67 | -0.836 | yes |
| 2016 | 24 | 23 | 11 | 0.0975 | -0.0073 | 36.36 | 54.55 | -0.124 | yes |
| 2017 | 40 | 39 | 21 | -0.0328 | -0.014 | 14.29 | 80.95 | -0.639 | yes |
| 2018 | 45 | 45 | 26 | 0.0574 | -0.0103 | 23.08 | 73.08 | -0.438 | yes |
| 2019 | 71 | 69 | 41 | 0.0115 | -0.0109 | 19.51 | 78.05 | -0.574 | yes |
| 2020 | 70 | 68 | 30 | 0.0221 | -0.00997 | 20 | 66.67 | -0.413 | yes |
| 2021 | 72 | 71 | 39 | 0.0135 | -0.0137 | 10.26 | 82.05 | -0.68 | yes |
| 2022 | 61 | 59 | 21 | -0.0662 | -0.014 | 9.52 | 85.71 | -0.738 | no |
| 2023 | 66 | 66 | 19 | -0.00329 | -0.0137 | 10.53 | 84.21 | -0.737 | no |
| 2024 | 66 | 66 | 20 | -0.121 | -0.0299 | 20 | 80 | -0.6 | no |
| 2025 | 47 | 47 | 5 | -0.092 | -0.0909 | 20 | 80 | -0.6 | no |
| 2026 | 71 | 71 | 0 |  |  |  |  |  | no |

The window is complete for the papers of 2009 to 2021: the papers from
2022 have fewer than five later years in the data, and the papers of
2007 meet 2008, a year without papers. In each of the complete years the
median index is negative, between -0.0964 (2012) and -0.0073 (2016), and
from 54.55% (2016) to 91.67% (2015) of the scored papers have a negative
index: they are cited together with their own references. In most of
these years the mean lies above the median, up to 0.193 in 2010, because
a few papers have a large positive index. Most values are close to zero
because $`n_k`$ is large: *An Overview of Computational Thinking* (2019)
is cited by 4 later papers, all of which also cite its references, while
187 papers cite its references alone, so its $`D`$ is -0.0209 and its
`disruption_nok`, the variant without $`n_k`$, is -1.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``disrupted``)`

![](citation-indicators_files/figure-html/citations-disruption-plot-1.png)

These values describe the place of a paper within computational thinking
in these venues. Citers in other journals are not seen, and a paper with
one citer and one reference gets an index. Studies of the index now ask
for at least 10 citations and 10 references (Leibel & Bornmann, 2024).

\
`strict`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"disruption"``, id ``=`` ``"title"``, min_citations ``=`` ``10``, min_references ``=`` ``10``)`\
`strict_years`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``strict``, table ``=`` ``"years"``)`\
`strict_years`

| year | papers | with_references | scored | mean_disruption | median_disruption | percent_disruptive | percent_consolidating | mean_disruption_nok | window_complete |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| 2007 | 3 | 3 | 0 |  |  |  |  |  | no |
| 2009 | 8 | 7 | 0 |  |  |  |  |  | yes |
| 2010 | 17 | 16 | 1 | -0.0345 | -0.0345 | 0 | 100 | -0.167 | yes |
| 2011 | 11 | 11 | 0 |  |  |  |  |  | yes |
| 2012 | 11 | 10 | 0 |  |  |  |  |  | yes |
| 2013 | 26 | 25 | 0 |  |  |  |  |  | yes |
| 2014 | 25 | 23 | 1 | -0.147 | -0.147 | 0 | 100 | -1 | yes |
| 2015 | 26 | 26 | 1 | -0.0625 | -0.0625 | 0 | 100 | -0.429 | yes |
| 2016 | 24 | 23 | 2 | -0.0749 | -0.0749 | 0 | 100 | -0.882 | yes |
| 2017 | 40 | 39 | 1 | -0.0613 | -0.0613 | 0 | 100 | -1 | yes |
| 2018 | 45 | 45 | 0 |  |  |  |  |  | yes |
| 2019 | 71 | 69 | 1 | -0.0746 | -0.0746 | 0 | 100 | -1 | yes |
| 2020 | 70 | 68 | 0 |  |  |  |  |  | yes |
| 2021 | 72 | 71 | 0 |  |  |  |  |  | yes |
| 2022 | 61 | 59 | 0 |  |  |  |  |  | no |
| 2023 | 66 | 66 | 0 |  |  |  |  |  | no |
| 2024 | 66 | 66 | 0 |  |  |  |  |  | no |
| 2025 | 47 | 47 | 0 |  |  |  |  |  | no |
| 2026 | 71 | 71 | 0 |  |  |  |  |  | no |

With these floors, 7 papers are scored, between 2010 and 2019, and every
one has a negative index. A corpus of 760 papers is too small for the
index to describe a year; it can describe a few papers.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``strict``)`

![](citation-indicators_files/figure-html/citations-disruption-floors-plot-1.png)

## The historiograph

[`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)
is a function of its own, not an analysis of
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md).
It keeps the works that the papers of the data cite most, whether they
are papers of the data or works outside it, and sets them by year, each
on its own level, with the citations among them as lines (Garfield,
2004). `n` is the number of works kept, 20 by default; a work without a
year is kept beside them in the table, since it cannot be set on the
axis of the years.

\
`history`` ``<-`` `[`citation_historiograph`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)`(``ct``)`\
`#> citation_historiograph: 15 of 760 papers have no references`\
`` #> citation_historiograph: 1,309 of 17,873 references (7.3%) point to a paper of the data: 1,309 by doi, 0 by title; 0 point only to their own paper and are left out; 0 point to several papers whose titles match equally well (each kept, see `several_papers`); 1,309 citations between papers ``\
`` #> citation_historiograph: 18 of the 21 works kept are outside the data; 7 citations join two of the works kept; what a work outside the data cites is not known without `fetch = TRUE` ``\
`` #> citation_historiograph: 1 of the 21 works kept has no year: it stays in the table with `year = NA` and cannot be set on the axis of the years; 0 citations between two works kept are not drawn for it ``\
`history_works`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``history``, table ``=`` ``"historiograph"``)`\
`history_works`

| id | lcs | in_data | gcs | year | title | journal | doi |
|:---|---:|:---|---:|---:|:---|:---|:---|
| doi:10.1145/1118178.1118215 | 339 | no |  | 2006 |  |  |  |
| doi:10.3102/0013189x12463051 | 133 | no |  | 2013 |  |  |  |
| doi:10.1145/1929887.1929905 | 106 | no |  | 2011 |  |  |  |
| doi:10.1016/j.edurev.2017.09.003 | 90 | no |  | 2017 |  |  |  |
| doi:10.1007/s10956-015-9581-5 | 89 | no |  | 2015 |  |  |  |
| work:PAPERT\|1980\|T | 89 | no |  | 1980 |  |  |  |
| doi:10.1016/j.chb.2016.08.047 | 72 | no |  | 2016 |  |  |  |
| doi:10.1016/j.chb.2014.09.012 | 65 | no |  | 2014 |  |  |  |
| doi:10.1145/1592761.1592779 | 61 | no |  | 2009 |  |  |  |
| doi:10.1098/rsta.2008.0118 | 54 | no |  | 2008 |  |  |  |
| doi:10.1016/j.compedu.2019.103798 | 53 | no |  | 2020 |  |  |  |
| doi:10.1145/1929887.1929902 | 52 | no |  | 2011 |  |  |  |
| id:W7097357612 | 52 | no |  |  |  |  |  |
| 7 | 44 | yes | 914 | 2014 | Computational Thinking in Elementary and Secondary Teacher Education | ACM Transactions on Computing Education | 10.1145/2576872 |
| 20 | 44 | yes | 437 | 2012 | The fairy performance assessment: measuring computational thinking in middle ... | ACM Technical Symposium on Computer Science Education (SIGCSE) | 10.1145/2157136.2157200 |
| work:SELBY\|2013\|TEPRINTSSOTONUNIVERSITYOFSOUTHAMPTON | 36 | no |  | 2013 |  |  |  |
| work:ANGELI\|2016\|P47 | 32 | no |  | 2016 |  |  |  |
| doi:10.1145/2998438 | 32 | no |  | 2017 |  |  |  |
| doi:10.1007/s11528-016-0087-7 | 31 | no |  | 2016 |  |  |  |
| doi:10.1007/s10639-015-9412-6 | 30 | no |  | 2015 |  |  |  |
| 599 | 30 | yes | 535 | 2015 | Designing for deeper learning in a blended computer science course for middle... | Computer Science Education | 10.1080/08993408.2015.1033142 |

Of the 21 works kept, 18 are outside the data. The work of 2006 that
leads (`doi:10.1145/1118178.1118215`, Wing in the figure) is cited by
339 papers of the data, far more than the next two, of 2013 with 133
(Grover in the figure) and of 2011 with 106 (Barr). The three papers of
the data among them are Yadav’s of 2014 and the fairy performance
assessment of 2012, with 44 local citations each, and the blended course
of 2015, with 30. A work outside the data is named by its DOI (`doi:`),
or without one by its OpenAlex identifier (`id:`) or by its first
author, year and page (`work:`), and has no title here; the figure
labels each work with its first author and year.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``history``)`

![](citation-indicators_files/figure-html/citations-historiograph-plot-1.png)

The papers of the data have a black ring. Only 7 citations join two of
the works kept, since what a work outside the data cites is not known
without `fetch = TRUE`, which asks OpenAlex and is not run here. The
caption counts what is not drawn: 1 work without a year, the identifier
`W7097357612`, cited by 52 papers.

## The citations in one call

The analyses above are also run together:
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md)
with `analysis = "all"` runs every one and returns them in one result.
`n` is the one argument given to all of them: the ranking, the
normalised scores and the local citations then list 10 papers each. The
other arguments stay at their defaults.

\
`whole`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``)`\
`whole`\
`#> citations(): 6 analyses`\
`#>   ranking        10 rows`\
`#>   distribution   124 rows`\
`#>   percentiles    760 rows`\
`#>   normalised     10 rows`\
`#>   disruption     760 rows`\
`#>   local          10 rows`\
`#> Take a table with get_results(x, analysis = "ranking")`

The figures of all the analyses together:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)`

![](citation-indicators_files/figure-html/citations-all-plot-1.png)![](citation-indicators_files/figure-html/citations-all-plot-2.png)![](citation-indicators_files/figure-html/citations-all-plot-3.png)![](citation-indicators_files/figure-html/citations-all-plot-4.png)![](citation-indicators_files/figure-html/citations-all-plot-5.png)![](citation-indicators_files/figure-html/citations-all-plot-6.png)

## Every table and figure of the citations

Every table and every figure of the citations is taken from the one
result of
[`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
in the same way.

\
`# Run: citations(data, analysis = )`\
`whole`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``)``                                   ``# the two core analyses: ranking and distribution`\
`whole`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"all"``)``                 ``# every analysis`\
`whole`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"all"``, n ``=`` ``10``)``         ``# every analysis, 10 entries each`\
`ranked`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, analysis ``=`` ``"ranking"``, n ``=`` ``10``)``    ``# one analysis, with its own arguments`\
`whole`` ``<-`` `[`citations`](https://pak.dynasite.org/scientometrics/reference/citations.md)`(``ct``, plot ``=`` ``TRUE``)``                      ``# run and draw in one call`\
\
`# Tables: get_results(whole, analysis = , table = )`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``)``                                                     ``# the main table of each analysis, as a named list`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"ranking"``)``                               ``# the most cited papers, per year and normalised`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``)``                          ``# papers with each number of citations`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"distribution"``, table ``=`` ``"summary"``)``       ``# mean, median, quartiles, 90th and 99th percentiles`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"percentiles"``)``                           ``# one row per paper: its set, percentile, top 10% and class`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"percentiles"``, table ``=`` ``"sets"``)``           ``# one row per reference set: size, mean, class scores`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"percentiles"``, table ``=`` ``"units"``)``          ``# one row per venue: mean percentile, PP(top 10%)`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"normalised"``)``                            ``# one row per paper: citations over the mean of its year`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"normalised"``, table ``=`` ``"years"``)``           ``# the mean citations of each year, the reference`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"disruption"``)``                            ``# one row per paper: n_i, n_j, n_k and the indices`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"disruption"``, table ``=`` ``"years"``)``           ``# one row per year: scored papers, mean and median`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"local"``)``                                 ``# one row per paper: local and global citations`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"local"``, table ``=`` ``"authors"``)``              ``# one row per author: papers and local citations`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``whole``, analysis ``=`` ``"local"``, table ``=`` ``"matching"``)``             ``# the references matched by DOI, by title, or not`\
`history`` ``<-`` `[`citation_historiograph`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)`(``ct``)``                                  ``# the historiograph, a function of its own`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``history``, table ``=`` ``"historiograph"``)``                          ``# one row per work kept`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``history``, table ``=`` ``"edges"``)``                                  ``# one row per citation of a work kept`\
\
`# Figures: plot(whole, analysis = )`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``)``                                                            ``# the figure of every analysis`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"ranking"``)``                                      ``# the most cited papers, with citations per year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"distribution"``)``                                 ``# papers by number of citations; the caption counts what is not drawn`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"percentiles"``)``                                  ``# PP(top 10%) of each venue against 10%`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"normalised"``)``                                   ``# the normalised scores of the papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"disruption"``)``                                   ``# mean and median disruption by year`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``whole``, analysis ``=`` ``"local"``)``                                        ``# the n most locally cited papers`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``history``)``                                                          ``# the works kept by year, with the citations among them`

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

Bornmann, L., Leydesdorff, L., & Mutz, R. (2013). The use of percentiles
and percentile rank classes in the analysis of bibliometric data:
Opportunities and limits. *Journal of Informetrics, 7*(1), 158–165.
<https://doi.org/10.1016/j.joi.2012.10.001>

Funk, R. J., & Owen-Smith, J. (2017). A dynamic network measure of
technological change. *Management Science, 63*(3), 791–817.
<https://doi.org/10.1287/mnsc.2015.2366>

Garfield, E. (2004). Historiographic mapping of knowledge domains
literature. *Journal of Information Science, 30*(2), 119–145.
<https://doi.org/10.1177/0165551504042802>

Glänzel, W., & Schubert, A. (1988). Characteristic scores and scales in
assessing citation impact. *Journal of Information Science, 14*(2),
123–127. <https://doi.org/10.1177/016555158801400208>

Leibel, C., & Bornmann, L. (2024). What do we know about the disruption
index in scientometrics? An overview of the literature. *Scientometrics,
129*(1), 601–639. <https://doi.org/10.1007/s11192-023-04873-5>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Park, M., Leahey, E., & Funk, R. J. (2023). Papers and patents are
becoming less disruptive over time. *Nature, 613*(7942), 138–144.
<https://doi.org/10.1038/s41586-022-05543-x>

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

Waltman, L. (2016). A review of the literature on citation impact
indicators. *Journal of Informetrics, 10*(2), 365–391.
<https://doi.org/10.1016/j.joi.2016.02.007>

Waltman, L., Calero-Medina, C., Kosten, J., Noyons, E. C. M., Tijssen,
R. J. W., van Eck, N. J., van Leeuwen, T. N., van Raan, A. F. J.,
Visser, M. S., & Wouters, P. (2012). The Leiden Ranking 2011/2012: Data
collection, indicators, and interpretation. *Journal of the American
Society for Information Science and Technology, 63*(12), 2419–2432.
<https://doi.org/10.1002/asi.22708>

Waltman, L., & Schreiber, M. (2013). On the calculation of
percentile-based bibliometric indicators. *Journal of the American
Society for Information Science and Technology, 64*(2), 372–379.
<https://doi.org/10.1002/asi.22775>

Waltman, L., van Eck, N. J., van Leeuwen, T. N., Visser, M. S., & van
Raan, A. F. J. (2011). Towards a new crown indicator: Some theoretical
considerations. *Journal of Informetrics, 5*(1), 37–47.
<https://doi.org/10.1016/j.joi.2010.08.001>

Wu, L., Wang, D., & Evans, J. A. (2019). Large teams develop and small
teams disrupt science and technology. *Nature, 566*(7744), 378–382.
<https://doi.org/10.1038/s41586-019-0941-9>
