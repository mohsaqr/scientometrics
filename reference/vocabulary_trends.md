# Measure the keywords of a field year by year and keyword by keyword

**Experimental.** Under review: its arguments, columns and results may
change.

`vocabulary_trends()` reads what the keywords of a field say about where
it stands. Year by year it measures how large the vocabulary is, how
evenly the keywords are used, how much of the vocabulary carries over
from one year to the next and how the keywords hang together, and tests
each series for a trend. Keyword by keyword it says which rise and fall,
which burst, which emerge, and how long a keyword stays in use. Every
indicator is one the literature defines, and the table names its source.

## Usage

``` r
vocabulary_trends(
  data,
  plus = FALSE,
  n = 20,
  span = NULL,
  conf_level = 0.95,
  adjust = "none",
  leading = 10,
  min_papers = 1,
  sample_papers = NULL,
  s = 2,
  gamma = 1,
  survival_years = 10,
  column = NULL,
  sep = ";",
  ...,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper, with a year (`PY`)
  and keywords. With authors (`AU`), the emergence of a keyword asks for
  more than one group of authors.

- plus:

  `TRUE` reads the Keywords Plus of the database (`ID`) in place of the
  authors' keywords (`DE`). Default `FALSE`.

- n:

  How many keywords are followed one by one in the table `keywords`, the
  most used first: a whole number of 1 or more, or `Inf` or `"all"` for
  every one. Default 20.

- span:

  The years reported and tested: the first and the last, such as
  `c(2011, 2025)`, both included; `NA` leaves an end open. Default
  `NULL`: every year with a paper. The papers before the span are still
  read as the history of the keywords (new keywords, new pairs,
  survival); the papers after it are not read.

- conf_level:

  The level of the intervals, between 0 and 1; a trend is called when
  its p-value is below `1 - conf_level`. Default 0.95.

- adjust:

  An adjustment of the p-values for the number of indicators tested, if
  wanted: a method of
  [`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) such as
  `"BH"` or `"holm"`. Default `"none"`: no adjustment is made. When one
  is asked for, the status table gains `p_adjusted` and the trends are
  called on it.

- leading:

  The length of the list of most used keywords whose turnover is
  followed, a whole number of 1 or more. Default 10.

- min_papers:

  The papers, a whole number, a year needs to be among the years tested.
  Default 1: every year with a paper. The years left out are named in a
  message.

- sample_papers:

  The number of papers, a whole number, the rarefied count of keywords
  is for, the same every year. Default `NULL`: the papers with keywords
  of the smallest year tested. A year with fewer papers with keywords
  has no rarefied count.

- s, gamma:

  Kleinberg's burst model: `s` is the rate of a burst over the base
  rate, a number above 1 (default 2), and `gamma` the cost of entering a
  burst, 0 or more (default 1). A larger value of either finds fewer
  bursts.

- survival_years:

  The number of years the survival is given for, a whole number. Default
  10.

- column:

  The name of a column of keywords to read in place of that of the
  field. Default `NULL`.

- sep:

  The separator between the values of one cell. Default `";"`.

- ...:

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top` for `leading`. Any
  other argument is refused.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` of kind `"keyword_status"`, a list of five
data frames.

`get_results(x, "status")`, one row per indicator of the field, with the
columns of the status table of
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md):
`section`, `indicator`, `label`, `kind`, `years`, `first_year`,
`last_year`, `first`, `last`, `slope`, `slope_low`, `slope_high`,
`intercept`, `tau`, `p_value`, `exact`, `p_adjusted` (only with
`adjust`), `serial_ratio`, `serial_p`, `trend`, `holds` and `source`.

`get_results(x, "years")`, one row per indicator and year, as in
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
(`value`, with `conf_low` and `conf_high` for a share or a mean, `n`,
`basis`, and `count`, `out_of` and `counted` for a share);
`get_results(x, "shares")`, one row per share tested on its units (the
odds ratio a year and the Cochran-Armitage test).

`get_results(x, "keywords")`, one row per keyword followed, the fastest
risers first: `keyword` (as first written), `papers` in the span,
`first_used`, `year_q1`, `year_median`, `year_q3` and `year_mean` (the
years of its papers), `first_percent` and `last_percent` (its share of
the papers with keywords in the first and last year), `slope`,
`slope_low` and `slope_high` (Sen's, in percentage points a year),
`tau`, `p_value`, `p_adjusted` (only with `adjust`), `trend`,
`serial_p`, `holds`, `odds_ratio`, `or_low`, `or_high`, `z_score`,
`burst_start`, `burst_end` and `burst_weight` (`NA` without a burst),
`emergence_score` and `emergent` (`NA` when the span has fewer than ten
years in a row).

`get_results(x, "survival")`, one row per number of years: `years`,
`keywords_at_risk`, `left`, `percent_in_use`, `conf_low`, `conf_high`.
The table is absent when no keyword enters after the first year of the
data.

`plot(x)` draws every indicator of the field over the years;
`plot(x, measure = c("keywords", "continuity"))` draws the indicators or
sections named, and `plot(x, combined = FALSE)` one figure per section.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers, has no year or no keywords, or no paper of the years tested has
a keyword; when a numeric argument is not as described; and when fewer
than four years have `min_papers` papers. Warns with
`scientometrics_no_converge` when the logistic regression of a share
does not converge.

## Details

A keyword counts once in a paper and is told without regard to capitals
or the spaces around it. Spellings are not merged: do that first
([`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)),
since a variant spelling counts as a new keyword, a single-use keyword
and a lost one (Isenberg et al., 2017, lose 7% of their vocabulary to
merging). The history of a keyword is read in all the papers up to the
last year of the span, the years before the span too.

**Size.** The distinct keywords of the year (Zhang et al., 2008), the
keywords of a paper and the share of papers that have any (Fire &
Guestrin, 2019). The type-token ratio, distinct keywords over uses,
falls as a year grows whatever the field does (Berube et al., 2018, find
that the number of words explains over 90% of its variation): it is
given because the literature reports it, beside the count that does not
have this fault, the distinct keywords expected in the same number of
papers every year (`sample_papers`). That count is sample-based
rarefaction (Hurlbert, 1971; Colwell, Mao & Chang, 2004), computed
exactly as in
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md);
no study of keywords uses it under that name, and it is the fixed quota
by which Milojevic (2015) measures the cognitive extent of a field on
title phrases.

**Distribution.** The keywords used in one paper only (Zhang et al.,
2008); the Zipf exponent, the slope of the logarithm of use on the
logarithm of rank by least squares, given for three keywords or more
(Zhang et al., 2008; a rough estimate: a slope on logarithms is no test
of a power law); and the turnover of the `leading` most used keywords,
the share of the list that was not on the list of the year before
(Bentley, 2008), ties broken by the alphabet and no value when either
year has fewer than `leading` keywords.

**Concentration.** The Gini coefficient of the uses (Leydesdorff &
Rafols, 2011) and the repeat rate, the sum of the squared shares
(Simpson, 1949; Rousseau, 2018); consensus, one minus the entropy of the
keywords over the entropy of equal use, `log V`, which Evans, Gomez and
McFarland (2016) find higher in paradigmatic fields; and the effective
numbers of keywords of order 1 and 2 (Hill, 1973; Jost, 2006).

**Continuity**, a year against the year before, or against all the years
before. Keywords new to the field, never used in an earlier year of the
data (Bentley, 2008; Gonzalez et al., 2018). Keywords not used the year
before, and the stability index, the keywords two years share over the
keywords of either (Small, 1977; Braam et al., 1991; Cobo et al., 2011,
who read a rising index as a field consolidating its terminology). Rapid
discovery, one minus the cosine of the sets of keywords present, and
stability of the core, the cosine of their frequencies (Evans et al.,
2016, who read turnover at the edge with a stable core as the mark of a
mature science: the two readings of turnover in the literature are
opposite). The Jensen-Shannon divergence, with logarithms to base 2, of
the distribution of use from that of the year before (Hall, Jurafsky &
Manning, 2008), from 0 (the same) to 1. The first year of the data has
no year before it and no value.

**Network**, the keywords of a year linked when a paper uses both: the
links and the links per keyword (Radhakrishnan et al., 2017), the
density (Uddin, Khan & Baur, 2015), the global clustering coefficient
(Watts & Strogatz, 1998), the share of the keywords in the largest
component (which Bettencourt, Kaiser & Kaur, 2009, follow in
co-authorship networks; no study of keywords was found that uses it),
and the pairs new to the field (Boudreau et al., 2016; Hofstra et al.,
2020). The literature reads these in opposite ways (a rising average
degree as new keywords entering, a falling one as knowledge expanding):
they describe, they do not judge. The clustering and the component need
the igraph package; without it they are left out.

**The keywords.** For the `n` most used in the span: the years of use,
with the median and quartiles
([`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md))
and the mean; the trend of the share of a year's papers with keywords
that use the keyword, tested as in
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
(Mann-Kendall, Sen's slope in percentage points a year, Hamed and Rao's
correction, and the odds ratio a year); the z-score of the last year
against the years before (Marrone, 2020); the strongest burst by the
two-state model of Kleinberg (2003, section 4), with `s` and `gamma` as
in
[`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md);
and the emergence score of Porter et al. (2019) on the last ten years
(three base years and seven active), given when the span ends in ten
years in a row. A keyword is emergent when it is used in three years and
seven papers or more, at least twice as often in the active years as in
the base years, in fewer than 15% of the papers of the base years, by
more than one group of authors (when the data has authors), and scores
above 1.77, a threshold its authors call incidental.

**Survival.** Every keyword that enters after the first year of the data
is followed from its first year to its last, and has left when the last
year of the data does not use it (Gonzalez et al., 2018; Peset et al.,
2020): the share still in use after 1, 2, ... years, by the
product-limit method with Greenwood's limits on the log scale.

**The trend** of each yearly indicator is tested as
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
tests it: the Mann-Kendall test with Sen's slope and the correction of
Hamed and Rao, and for the shares the Cochran-Armitage test and the odds
ratio a year. The p-values are adjusted only when `adjust` asks for it.
Nearly all of these indicators grow or shrink with the papers of a year:
only the rarefied count is of the same number of papers every year.

## References

Bentley, R. A. (2008). Random drift versus selection in academic
vocabulary: An evolutionary analysis of published keywords. *PLoS ONE,
3*(8), e3057.
[doi:10.1371/journal.pone.0003057](https://doi.org/10.1371/journal.pone.0003057)

Berube, N., Sainte-Marie, M., Mongeon, P., & Lariviere, V. (2018). Words
by the tail: Assessing lexical diversity in scholarly titles using
frequency-rank distribution tail fits. *PLoS ONE, 13*(7), e0197775.
[doi:10.1371/journal.pone.0197775](https://doi.org/10.1371/journal.pone.0197775)

Bettencourt, L. M. A., Kaiser, D. I., & Kaur, J. (2009). Scientific
discovery and topological transitions in collaboration networks.
*Journal of Informetrics, 3*(3), 210-221.
[doi:10.1016/j.joi.2009.03.001](https://doi.org/10.1016/j.joi.2009.03.001)

Boudreau, K. J., Guinan, E. C., Lakhani, K. R., & Riedl, C. (2016).
Looking across and looking beyond the knowledge frontier: Intellectual
distance, novelty, and resource allocation in science. *Management
Science, 62*(10), 2765-2783.
[doi:10.1287/mnsc.2015.2285](https://doi.org/10.1287/mnsc.2015.2285)

Cobo, M. J., Lopez-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
(2011). An approach for detecting, quantifying, and visualizing the
evolution of a research field: A practical application to the Fuzzy Sets
Theory field. *Journal of Informetrics, 5*(1), 146-166.
[doi:10.1016/j.joi.2010.10.002](https://doi.org/10.1016/j.joi.2010.10.002)

Evans, E. D., Gomez, C. J., & McFarland, D. A. (2016). Measuring
paradigmaticness of disciplines using text. *Sociological Science, 3*,
757-778. [doi:10.15195/v3.a32](https://doi.org/10.15195/v3.a32)

Fire, M., & Guestrin, C. (2019). Over-optimization of academic
publishing metrics: Observing Goodhart's Law in action. *GigaScience,
8*(6), giz053.
[doi:10.1093/gigascience/giz053](https://doi.org/10.1093/gigascience/giz053)

Gonzalez, L.-M., Garcia-Masso, X., Pardo-Ibanez, A., Peset, F., &
Devis-Devis, J. (2018). An author keyword analysis for mapping Sport
Sciences. *PLoS ONE, 13*(8), e0201435.
[doi:10.1371/journal.pone.0201435](https://doi.org/10.1371/journal.pone.0201435)

Hall, D., Jurafsky, D., & Manning, C. D. (2008). Studying the history of
ideas using topic models. In *Proceedings of the 2008 Conference on
Empirical Methods in Natural Language Processing* (pp. 363-371).
Association for Computational Linguistics.

Hofstra, B., Kulkarni, V. V., Munoz-Najar Galvez, S., He, B., Jurafsky,
D., & McFarland, D. A. (2020). The diversity-innovation paradox in
science. *Proceedings of the National Academy of Sciences, 117*(17),
9284-9291.
[doi:10.1073/pnas.1915378117](https://doi.org/10.1073/pnas.1915378117)

Isenberg, P., Isenberg, T., Sedlmair, M., Chen, J., & Moller, T. (2017).
Visualization as seen through its research paper keywords. *IEEE
Transactions on Visualization and Computer Graphics, 23*(1), 771-780.
[doi:10.1109/TVCG.2016.2598827](https://doi.org/10.1109/TVCG.2016.2598827)

Kleinberg, J. (2003). Bursty and hierarchical structure in streams.
*Data Mining and Knowledge Discovery, 7*(4), 373-397.
[doi:10.1023/A:1024940629314](https://doi.org/10.1023/A%3A1024940629314)

Leydesdorff, L., & Rafols, I. (2011). Indicators of the
interdisciplinarity of journals: Diversity, centrality, and citations.
*Journal of Informetrics, 5*(1), 87-100.
[doi:10.1016/j.joi.2010.09.002](https://doi.org/10.1016/j.joi.2010.09.002)

Marrone, M. (2020). Application of entity linking to identify research
fronts and trends. *Scientometrics, 122*(1), 357-379.
[doi:10.1007/s11192-019-03274-x](https://doi.org/10.1007/s11192-019-03274-x)

Peset, F., Garzon-Farinos, F., Gonzalez, L.-M., Garcia-Masso, X.,
Ferrer-Sapena, A., Toca-Herrera, J. L., & Sanchez-Perez, E. A. (2020).
Survival analysis of author keywords: An application to the library and
information sciences area. *Journal of the Association for Information
Science and Technology, 71*(4), 462-473.
[doi:10.1002/asi.24248](https://doi.org/10.1002/asi.24248)

Porter, A. L., Garner, J., Carley, S. F., & Newman, N. C. (2019).
Emergence scoring to identify frontier R&D topics and key players.
*Technological Forecasting and Social Change, 146*, 628-643.
[doi:10.1016/j.techfore.2018.04.016](https://doi.org/10.1016/j.techfore.2018.04.016)

Radhakrishnan, S., Erbis, S., Isaacs, J. A., & Kamarthi, S. (2017).
Novel keyword co-occurrence network-based methods to foster systematic
reviews of scientific literature. *PLoS ONE, 12*(3), e0172778.
[doi:10.1371/journal.pone.0172778](https://doi.org/10.1371/journal.pone.0172778)

Rousseau, R. (2018). The repeat rate: From Hirschman to Stirling.
*Scientometrics, 116*(1), 645-653.
[doi:10.1007/s11192-018-2724-8](https://doi.org/10.1007/s11192-018-2724-8)

Uddin, S., Khan, A., & Baur, L. A. (2015). A framework to explore the
knowledge structure of multidisciplinary research fields. *PLoS ONE,
10*(4), e0123537.
[doi:10.1371/journal.pone.0123537](https://doi.org/10.1371/journal.pone.0123537)

Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
"small-world" networks. *Nature, 393*(6684), 440-442.
[doi:10.1038/30918](https://doi.org/10.1038/30918)

Zhang, Z.-K., Lu, L., Liu, J.-G., & Zhou, T. (2008). Empirical analysis
on a keyword-based semantic system. *The European Physical Journal B,
66*(4), 557-561.
[doi:10.1140/epjb/e2008-00453-9](https://doi.org/10.1140/epjb/e2008-00453-9)

The sources of the trend tests and of the diversity and rarefaction
measures (Mann, Kendall, Sen, Hamed and Rao, Cochran, Armitage, Hill,
Jost, Simpson, Shannon, Hurlbert, Colwell, Milojevic, Small, Braam) are
given in
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md).

## See also

[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
for the field as a whole,
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
for its authors;
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
[`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md),
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
and
[`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md)
for the topics;
[`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
to merge spellings first.

## Examples

``` r
# Twelve papers a year for ten years, each with three of eight keywords.
set.seed(1)
words <- c("networks", "learning", "feedback", "games", "writing", "tutoring",
           "dashboards", "ethics")
papers <- data.frame(
  year = rep(2012:2021, each = 12),
  keywords = vapply(seq_len(120), \(i) paste(sample(words, 3), collapse = "; "), character(1))
)
status <- vocabulary_trends(papers, n = 8, leading = 3)
status
#> Keyword status, 2012 to 2021: 25 indicators over 10 years; 0 rising, 1 falling, 24 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Size
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Distinct keywords (size of the vocabulary)                                                      8                  8                       0 (0 to 0)  1.000  no trend shown
#>   Keywords per paper                                                                           3.00               3.00                       0 (0 to 0)  1.000  no trend shown
#>   Papers with keywords, percent                                                   12 of 12 (100.0%)  12 of 12 (100.0%)                       0 (0 to 0)  1.000  no trend shown
#>   Distinct keywords per use (type-token ratio)                                                 0.22               0.22                       0 (0 to 0)  1.000  no trend shown
#>   Distinct keywords expected in 12 papers (rarefied)                                           8.00               8.00                       0 (0 to 0)  1.000  no trend shown
#> 
#> Distribution
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Keywords used in one paper only, percent of the year's keywords                     0 of 8 (0.0%)      0 of 8 (0.0%)                       0 (0 to 0)  0.695  no trend shown
#>   Zipf exponent of the keyword frequencies                                                     0.45               0.42     -0.00432 (-0.0606 to 0.0295)  0.530  no trend shown
#>   Turnover of the 3 most used keywords, percent                                      33.3%, in 2013              66.7%                    0 (0 to 6.67)  0.270  no trend shown
#> 
#> Concentration
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Gini coefficient of the keyword frequencies                                                  0.17               0.16    -0.00154 (-0.0185 to 0.00972)  0.653  no trend shown
#>   Repeat rate (Simpson, Herfindahl)                                                            0.14               0.14    -0.00022 (-0.0027 to 0.00154)  0.650  no trend shown
#>   Consensus (1 - entropy over its largest value)                                             0.0257              0.023  -0.000384 (-0.00619 to 0.00349)  0.530  no trend shown
#>   Effective number of keywords (Hill 1, exp of Shannon's entropy)                              7.58               7.63     +0.00608 (-0.0547 to 0.0935)  0.530  no trend shown
#>   Effective number of keywords (Hill 2, inverse of the repeat rate)                            7.28               7.36       +0.0118 (-0.0775 to 0.133)  0.650  no trend shown
#> 
#> Continuity
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Keywords new to the field, percent of the year's keywords                  0 of 8 (0.0%), in 2013      0 of 8 (0.0%)                       0 (0 to 0)  1.000  no trend shown
#>   Keywords not used the year before, percent of the year's keywords          0 of 8 (0.0%), in 2013      0 of 8 (0.0%)                       0 (0 to 0)  1.000  no trend shown
#>   Keywords shared with the year before (stability index)                              1.00, in 2013               1.00                       0 (0 to 0)  1.000  no trend shown
#>   Rapid discovery (1 - cosine of the keywords present, year on year)                  0.00, in 2013               0.00                       0 (0 to 0)  1.000  no trend shown
#>   Stability of the core (cosine of the keyword frequencies, year on year)             0.86, in 2013               0.91     +0.00335 (-0.0085 to 0.0178)  0.477  no trend shown
#>   Divergence from the year before (Jensen-Shannon, 0 to 1)                          0.0753, in 2013             0.0408    -0.00311 (-0.0089 to 0.00183)  0.180  no trend shown
#> 
#> Network
#>                                                                                                2012               2021     change a year (95% interval)  p      trend
#>   Pairs of keywords used together (links)                                                        22                 22                0 (-0.5 to 0.571)  0.854  no trend shown
#>   Links per keyword (average degree)                                                           5.50               5.50              0 (-0.125 to 0.143)  0.854  no trend shown
#>   Density of the keyword network                                                               0.79               0.79            0 (-0.0179 to 0.0204)  0.854  no trend shown
#>   Clustering coefficient of the keyword network                                                0.76               0.81    +0.00344 (-0.00759 to 0.0238)  1.000  no trend shown
#>   Keywords in the largest component, percent                                                 100.0%             100.0%                       0 (0 to 0)  1.000  no trend shown
#>   Pairs new to the field, percent of the year's pairs                      5 of 19 (26.3%), in 2013     0 of 22 (0.0%)                   0 (-1.59 to 0)  0.043  falling
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares"), get_results(x, "keywords").
get_results(status, "keywords")
#>     keyword papers first_used year_q1 year_median year_q3 year_mean
#>  dashboards     49       2012 2014.00      2017.0 2019.00  2017.041
#>       games     47       2012 2014.50      2017.0 2019.00  2016.851
#>    feedback     38       2012 2015.00      2016.0 2019.00  2016.526
#>    networks     50       2012 2014.25      2017.0 2019.00  2016.740
#>     writing     42       2012 2015.00      2017.5 2019.00  2016.881
#>    learning     44       2012 2013.00      2016.0 2018.25  2016.205
#>      ethics     47       2012 2013.50      2016.0 2018.50  2015.936
#>    tutoring     43       2012 2013.00      2015.0 2018.00  2015.744
#>  first_percent last_percent     slope slope_low slope_high        tau
#>       16.66667     50.00000  3.333333  0.000000   7.142857  0.4836508
#>       25.00000     41.66667  1.666667  0.000000   4.166667  0.3676073
#>       33.33333     50.00000  0.000000 -6.250000   5.555556  0.0000000
#>       50.00000     41.66667  0.000000  0.000000   3.333333  0.3265986
#>       41.66667     41.66667  0.000000 -1.666667   5.555556  0.1987616
#>       50.00000     33.33333 -1.388889 -4.166667   0.000000 -0.3975232
#>       33.33333     16.66667 -2.083333 -6.666667   0.000000 -0.4242641
#>       50.00000     25.00000 -3.333333 -5.555556   0.000000 -0.5656854
#>     p_value          trend   serial_p holds odds_ratio    or_low   or_high
#>  0.07686102 no trend shown 0.07686102    NA  1.1190922 0.9813170 1.2762109
#>  0.19300561 no trend shown 0.19300561    NA  1.0729157 0.9757133 1.1798015
#>  1.00000000 no trend shown 1.00000000    NA  1.0046790 0.8273742 1.2199800
#>  0.26322343 no trend shown 0.26322343    NA  1.0512962 0.9611530 1.1498936
#>  0.50958886 no trend shown 0.57540769    NA  1.0741153 0.8978304 1.2850128
#>  0.15883379 no trend shown 0.15883379    NA  0.9448071 0.8291023 1.0766591
#>  0.11965831 no trend shown 0.11965831    NA  0.8921226 0.7724653 1.0303152
#>  0.03525130        falling 0.03525130  TRUE  0.8636463 0.7726482 0.9653615
#>     z_score burst_start burst_end burst_weight emergence_score emergent
#>   0.7122763          NA        NA           NA      -0.5773503    FALSE
#>   0.2721655          NA        NA           NA       1.1547005    FALSE
#>   1.3501761          NA        NA           NA       9.4300544    FALSE
#>   0.0000000          NA        NA           NA       3.2716515    FALSE
#>   0.4523674        2018      2018     2.452418      -6.8319782    FALSE
#>  -0.2944841          NA        NA           NA       1.3471506    FALSE
#>  -1.8973666          NA        NA           NA      -2.7905263    FALSE
#>  -0.8666667          NA        NA           NA      -5.0037023    FALSE
stability <- get_results(status, "years", measure = "keyword_stability")
stability
#>     section         indicator
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>  Continuity keyword_stability
#>                                                   label year value conf_low
#>  Keywords shared with the year before (stability index) 2012    NA       NA
#>  Keywords shared with the year before (stability index) 2013     1       NA
#>  Keywords shared with the year before (stability index) 2014     1       NA
#>  Keywords shared with the year before (stability index) 2015     1       NA
#>  Keywords shared with the year before (stability index) 2016     1       NA
#>  Keywords shared with the year before (stability index) 2017     1       NA
#>  Keywords shared with the year before (stability index) 2018     1       NA
#>  Keywords shared with the year before (stability index) 2019     1       NA
#>  Keywords shared with the year before (stability index) 2020     1       NA
#>  Keywords shared with the year before (stability index) 2021     1       NA
#>  conf_high n    basis count out_of counted
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
#>         NA 8 keywords    NA     NA      NA
```
