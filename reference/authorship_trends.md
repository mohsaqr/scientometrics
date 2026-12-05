# Measure the authors of a field year by year and test each indicator for a trend

**Experimental.** Under review: its arguments, columns and results may
change.

`authorship_trends()` computes the established indicators of the authors
of a field for every year: how many there are and how many are new, how
productive they are and how concentrated their output is, who stays, and
how their papers are written together. Each value comes with its
uncertainty and the counts behind it, and each series is tested for a
trend. It answers whether a field draws new authors and keeps them,
whether a few authors write most of it, and whether its teams grow. The
most productive authors are then described one by one, and the authors
are followed by the year of their first paper. The indicators are those
of the literature on authors, under the names their authors gave them;
none is made here.

## Usage

``` r
authorship_trends(
  data,
  n = 20,
  span = NULL,
  conf_level = 0.95,
  adjust = "none",
  period = 5,
  window = 3,
  share = 0.1,
  buffer = 3,
  min_papers = 1,
  detailed = FALSE,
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
  or a bibliometrix data frame, one row per paper, with authors (`AU`)
  and a year (`PY`). Countries (`AU_CO`) add the geography, and a
  `gender` column the shares of women.

- n:

  How many authors are described one by one in the table `authors`, the
  most productive first: a whole number of 1 or more, or `Inf` or
  `"all"` for every one. Default 20.

- span:

  The years reported and tested: the first and the last, such as
  `c(2011, 2025)`, both included; `NA` leaves an end open. Default
  `NULL`: every year with a paper. Every dated paper is still read: the
  years before the span are the history of the authors, and the flows,
  the cohorts and the first and last years of an author look past it.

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

- period:

  The number of years, up to and with each year, whose papers make the
  productivity distribution and the co-authorship network of that year,
  a whole number. Default 5, the period most used in the literature.

- window:

  The number of years before and after a year in which a paper makes an
  author known before or active later, for the four classes of flows, a
  whole number. Default 3. `NULL`: all earlier and all later years.

- share:

  The proportion of the most productive authors whose share of the
  authorships is followed, above 0 and below 1. Default 0.1, the most
  productive tenth. It matters to a detailed indicator only.

- buffer:

  The number of last years of the data in which a paper makes an author
  still publishing, in the cohorts, a whole number, 0 or more. Default
  3.

- min_papers:

  The papers, a whole number, a year needs to be among the years tested.
  Default 1: every year with a paper. The years left out are named in a
  message.

- detailed:

  `FALSE` (default) gives the twelve core indicators; `TRUE` gives the
  detailed ones as well.

- sep:

  The separator between the values of one cell. Default `";"`.

- ...:

  An argument under its earlier name, taken for this version with a
  warning of class `scientometrics_renamed`: `top`, a percentage (10),
  for `share`, a proportion (0.1). Any other argument is refused.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` of kind `"author_status"`, a list of five data
frames.

`get_results(x, "status")`, one row per indicator: `section`, `set`
(`"core"` or `"detailed"`), then the columns of the status table of
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md):
`indicator`, `label`, `kind`, `years`, `first_year`, `last_year`,
`first`, `last`, `slope`, `slope_low`, `slope_high`, `intercept`, `tau`,
`p_value`, `exact`, `p_adjusted` (only with `adjust`), `serial_ratio`,
`serial_p`, `trend`, `holds` and `source`.

`get_results(x, "years")`, one row per indicator and year: `section`,
`indicator`, `label`, `year`, `value`, `conf_low`, `conf_high`, `n`,
`basis`, and for an indicator made of counts `count`, `out_of` and
`counted`, which says in words what they count.

`get_results(x, "shares")`, one row per indicator that is a share: the
odds ratio a year with its interval, the dispersion and the
Cochran-Armitage test, as in
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md).

`get_results(x, "authors")`, one row per author followed, most papers
first: `author`, `papers` (in the years tested), `papers_fractional` (a
paper of four authors gives each a quarter), `first_year`, `last_year`
and `active_years` (the distinct years with a paper, in the whole data),
the papers as `sole`, `first`, `last` and `middle` author, and the test
of the share of each year's papers that carry the author:
`share_change_per_year` (Sen's slope, in percentage points a year) with
`share_change_low` and `share_change_high`, `tau`, `p_value`,
`p_adjusted` (only with `adjust`), `trend`, `serial_p` and `holds`.

`get_results(x, "cohorts")`, one row per year tested in which an author
published a first paper: `entered` (the year), `authors`,
`one_paper_only` and `percent_one_paper_only`, `led_a_paper` (first or
only author at least once) and `percent_led_a_paper`, and
`still_publishing` (a paper in the last `buffer` years of the data) with
`percent_still_publishing`. The cohorts of the last `buffer` years are
too recent to say who has stopped: those two columns are `NA` for them.
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
gives the survival curve of each cohort.

`plot(x)` draws every indicator over the years; `plot(x, measure = )`
the indicators or sections named, and `plot(x, combined = FALSE)` one
figure per section.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers, has no authors or no years, or no paper has both; when an
argument is not as described; and when fewer than four years have
`min_papers` papers. Warns with `scientometrics_no_converge` when
Lotka's exponent of a period does not settle inside its range, or the
logistic regression of a share does not converge.

## Details

**The indicators** are of two sets. The twelve core indicators are
always given: the authors and the first-time authors; the papers per
author; the authors with one paper and Lotka's exponent; the
continuants; the authors per paper, the multi-authored papers and the
collaborative coefficient; and, when the data has countries, the papers
of several countries, the countries per paper and the countries with an
author. The other 21 are given with `detailed = TRUE`: each says a core
indicator in another form, or is the matter of a verb of its own
([`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md),
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md),
[`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md),
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md),
[`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)).
The column `set` of the status table says which is which. All of them:

*Size*: the authors of the year, each counted once (Price, 1963;
Bettencourt et al., 2008); the authorships, the names on the bylines
(Price & Gursey, 1975; Plume & van Weijen, 2014); and the share of the
authors who have no earlier paper in the data (Price & Gursey, 1975;
Bettencourt et al., 2008), which the first year of the data does not
have.

*Productivity*: the papers of the year over its authors, and the
authorships over its authors (Persson, Glanzel & Danell, 2004; Newman,
2001; Plume & van Weijen, 2014). The first falls when teams grow and the
second does not: they are read together.

*Concentration*, of the papers each author has in the `period` years up
to the year, because the distribution of productivity is defined on a
period and within one year nearly every author has one paper: the share
of authors with one paper (Lotka, 1926; the transience index of
Valderrama-Zurian et al., 2017); the exponent of Lotka's law by maximum
likelihood, with its Wald interval (Clauset, Shalizi & Newman, 2009);
the Gini coefficient of the papers per author (Allison, 1978; Nielsen &
Andersen, 2021); the share of the authorships held by the `share` most
productive authors (Kwiek, 2016, 2018); and the share held by as many of
the most productive authors as the square root of all, which Price's law
puts at one half (Price, 1963; Nicholls, 1988). Authorships are counted
whole: a paper counts once for each of its authors. A year with fewer
than `period` years of data behind it has no value. When nearly every
author of a period has one paper, the likelihood of Lotka's exponent has
no maximum inside its range, the estimate stops at the bound of 200
without an interval, and a warning says so.

*Flows*, the four classes of Price and Gursey (1975) among the authors
of a year, by whether an author has a paper in the `window` years before
and in the `window` years after: transients (neither), recruits (after
only), terminators (before only) and continuants (both). A year closer
than `window` years to an end of the data has no classes. Without a
window (`window = NULL`) the classes look at all earlier and later
years, only the first and the last year of the data have none, and the
last years hold too many transients and terminators, since their authors
have had no time to publish again.

*Freshness* of teams: the share of the authorships of the year by
incumbents, people with an earlier paper in the data (Guimera et al.,
2005); and, over the multi-authored papers, the mean share of team
members with no earlier paper with another member and the mean share of
pairs of members with no earlier paper together (team and link
freshness; Zeng et al., 2021). "Earlier" is a strictly earlier year.

*Teams*: the authors of a paper (Lawani, 1986; Wuchty, Jones & Uzzi,
2007), the share of multi-authored papers (Subramanyam, 1983) and the
collaborative coefficient, one minus the mean of 1/authors (Ajiferuke,
Burrell & Tague, 1988).

*Byline*: the share of multi-authored papers whose authors are in
alphabetical order of family name, and Waltman's (2012) estimate of the
share put so on purpose, the mean over the papers of the
chance-corrected order \$\$\frac{a - 1/n!}{1 - 1/n!},\$\$ where `a` is 1
for an alphabetical byline and 0 otherwise and `n` is the number of
authors. It falls below zero where fewer bylines are in order than
chance gives.

*Network*, of the co-authorships of the `period` years up to the year
(Newman, 2001, who takes five years): the collaborators of an author,
the share of the authors in the largest connected component (Newman,
2001; Guimera et al., 2005), the global clustering coefficient (Watts &
Strogatz, 1998), and the mean distance between the authors of that
component (Newman, 2001). All but the first need the igraph package.

*Geography*, when the data has the countries of the authors
([`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
adds them): the share of papers with authors in several countries
(Luukkonen, Persson & Sivertsen, 1992) and in three or more, the
countries of a paper (Lariviere et al., 2015) and the countries with an
author in the year (Leydesdorff & Wagner, 2008).

*Gender*, with `detailed = TRUE` and when the data has a `gender`
([`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
adds it): the share of women among the authorships with a gender, among
the first authors and among the last authors of multi-authored papers
(Lariviere et al., 2013; West et al., 2013).

**The test** is that of
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md):
the Mann-Kendall test with Sen's slope, the correction of Hamed and Rao
for the dependence between years, and, for the shares, the
Cochran-Armitage test and the odds ratio a year on the counts
themselves. The indicators of a period overlap from one year to the next
(with five years, four are shared), so their yearly values are far from
independent: read their tests with that in mind. No p-value is adjusted
for the number of tests unless `adjust` asks for it.

**The authors one by one.** The `n` authors with most papers in the
years tested (ties by name) are described by their papers, whole and
fractional, the years of their first and last paper, their place on the
byline, and the trend of the share of each year's papers that carry
them, tested as
[`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
tests an entry.

**What the data cannot tell.** An author is a name as it is written: two
spellings of a person are two authors, which raises the newcomers, the
transients and the authors with one paper
([`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
merges them). An author new to the data is not new to science. The
literature gives no value of any of these indicators at which a field is
mature.

## References

Ajiferuke, I., Burrell, Q., & Tague, J. (1988). Collaborative
coefficient: A single measure of the degree of collaboration in
research. *Scientometrics, 14*(5-6), 421-433.
[doi:10.1007/BF02017100](https://doi.org/10.1007/BF02017100)

Allison, P. D. (1978). Measures of inequality. *American Sociological
Review, 43*(6), 865-880.
[doi:10.2307/2094626](https://doi.org/10.2307/2094626)

Bettencourt, L. M. A., Kaiser, D. I., Kaur, J., Castillo-Chavez, C., &
Wojick, D. E. (2008). Population modeling of the emergence and
development of scientific fields. *Scientometrics, 75*(3), 495-518.
[doi:10.1007/s11192-007-1888-4](https://doi.org/10.1007/s11192-007-1888-4)

Clauset, A., Shalizi, C. R., & Newman, M. E. J. (2009). Power-law
distributions in empirical data. *SIAM Review, 51*(4), 661-703.
[doi:10.1137/070710111](https://doi.org/10.1137/070710111)

Guimera, R., Uzzi, B., Spiro, J., & Amaral, L. A. N. (2005). Team
assembly mechanisms determine collaboration network structure and team
performance. *Science, 308*(5722), 697-702.
[doi:10.1126/science.1106340](https://doi.org/10.1126/science.1106340)

Kwiek, M. (2016). The European research elite: A cross-national study of
highly productive academics in 11 countries. *Higher Education, 71*(3),
379-397.
[doi:10.1007/s10734-015-9910-x](https://doi.org/10.1007/s10734-015-9910-x)

Kwiek, M. (2018). High research productivity in vertically
undifferentiated higher education systems: Who are the top performers?
*Scientometrics, 115*(1), 415-462.
[doi:10.1007/s11192-018-2644-7](https://doi.org/10.1007/s11192-018-2644-7)

Lariviere, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R.
(2013). Bibliometrics: Global gender disparities in science. *Nature,
504*(7479), 211-213.
[doi:10.1038/504211a](https://doi.org/10.1038/504211a)

Lariviere, V., Gingras, Y., Sugimoto, C. R., & Tsou, A. (2015). Team
size matters: Collaboration and scientific impact since 1900. *Journal
of the Association for Information Science and Technology, 66*(7),
1323-1332. [doi:10.1002/asi.23266](https://doi.org/10.1002/asi.23266)

Lawani, S. M. (1986). Some bibliometric correlates of quality in
scientific research. *Scientometrics, 9*(1-2), 13-25.
[doi:10.1007/BF02016604](https://doi.org/10.1007/BF02016604)

Leydesdorff, L., & Wagner, C. S. (2008). International collaboration in
science and the formation of a core group. *Journal of Informetrics,
2*(4), 317-325.
[doi:10.1016/j.joi.2008.07.003](https://doi.org/10.1016/j.joi.2008.07.003)

Lotka, A. J. (1926). The frequency distribution of scientific
productivity. *Journal of the Washington Academy of Sciences, 16*(12),
317-323.

Luukkonen, T., Persson, O., & Sivertsen, G. (1992). Understanding
patterns of international scientific collaboration. *Science,
Technology, & Human Values, 17*(1), 101-126.
[doi:10.1177/016224399201700106](https://doi.org/10.1177/016224399201700106)

Newman, M. E. J. (2001). The structure of scientific collaboration
networks. *Proceedings of the National Academy of Sciences, 98*(2),
404-409.
[doi:10.1073/pnas.98.2.404](https://doi.org/10.1073/pnas.98.2.404)

Nicholls, P. T. (1988). Price's square root law: Empirical validity and
relation to Lotka's law. *Information Processing & Management, 24*(4),
469-477.
[doi:10.1016/0306-4573(88)90049-0](https://doi.org/10.1016/0306-4573%2888%2990049-0)

Nielsen, M. W., & Andersen, J. P. (2021). Global citation inequality is
on the rise. *Proceedings of the National Academy of Sciences, 118*(7),
e2012208118.
[doi:10.1073/pnas.2012208118](https://doi.org/10.1073/pnas.2012208118)

Persson, O., Glanzel, W., & Danell, R. (2004). Inflationary bibliometric
values: The role of scientific collaboration and the need for relative
indicators in evaluative studies. *Scientometrics, 60*(3), 421-432.
[doi:10.1023/B:SCIE.0000034384.35498.7d](https://doi.org/10.1023/B%3ASCIE.0000034384.35498.7d)

Plume, A., & van Weijen, D. (2014). Publish or perish? The rise of the
fractional author. *Research Trends, 38*.

Price, D. J. de S. (1963). *Little science, big science*. Columbia
University Press.

Price, D. J. de S., & Gursey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciencia da
Informacao, 4*(1), 27-40.

Subramanyam, K. (1983). Bibliometric studies of research collaboration:
A review. *Journal of Information Science, 6*(1), 33-38.
[doi:10.1177/016555158300600105](https://doi.org/10.1177/016555158300600105)

Valderrama-Zurian, J. C., Aguilar-Moya, R., Cepeda-Benito, A.,
Melero-Fuentes, D., Navarro-Moreno, M. A., Gandia-Balaguer, A., &
Aleixandre-Benavent, R. (2017). Productivity trends and collaboration
patterns: A diachronic study in the eating disorders field. *PLoS ONE,
12*(8), e0182760.
[doi:10.1371/journal.pone.0182760](https://doi.org/10.1371/journal.pone.0182760)

Waltman, L. (2012). An empirical analysis of the use of alphabetical
authorship in scientific publishing. *Journal of Informetrics, 6*(4),
700-711.
[doi:10.1016/j.joi.2012.07.008](https://doi.org/10.1016/j.joi.2012.07.008)

Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
"small-world" networks. *Nature, 393*(6684), 440-442.
[doi:10.1038/30918](https://doi.org/10.1038/30918)

West, J. D., Jacquet, J., King, M. M., Correll, S. J., & Bergstrom, C.
T. (2013). The role of gender in scholarly authorship. *PLoS ONE, 8*(7),
e66212.
[doi:10.1371/journal.pone.0066212](https://doi.org/10.1371/journal.pone.0066212)

Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
teams in production of knowledge. *Science, 316*(5827), 1036-1039.
[doi:10.1126/science.1136099](https://doi.org/10.1126/science.1136099)

Zeng, A., Fan, Y., Di, Z., Wang, Y., & Havlin, S. (2021). Fresh teams
are associated with original and multidisciplinary research. *Nature
Human Behaviour, 5*(10), 1314-1322.
[doi:10.1038/s41562-021-01084-x](https://doi.org/10.1038/s41562-021-01084-x)

The sources of the trend tests are given in
[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md).

## See also

[`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
and
[`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
for the field and its keywords;
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md),
[`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md),
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
and
[`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
for one indicator in depth;
[`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md),
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md).

## Examples

``` r
# Ten papers a year for twelve years by 40 people, one to four authors each.
set.seed(4)
people <- sprintf("Author %02d, A.", 1:40)
papers <- data.frame(
  year = rep(2010:2021, each = 10),
  authors = vapply(seq_len(120), \(i) paste(sample(people, sample(1:4, 1)), collapse = "; "),
                   character(1))
)
status <- authorship_trends(papers, n = 5, period = 3, window = 2)
status
#> Author status, 2010 to 2021: 9 indicators over 12 years; 0 rising, 1 falling, 8 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Size
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Authors                                                                                      26                         25        -0.101 (-0.75 to 0.75)  0.677  no trend shown
#>   First-time authors, percent of the year's authors                      7 of 20 (35.0%), in 2011             0 of 25 (0.0%)           -0.877 (-4.17 to 0)  0.005  falling
#> 
#> Productivity
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Papers per author                                                                          0.38                       0.40  +0.00216 (-0.0158 to 0.0179)  0.677  no trend shown
#> 
#> Concentration
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Authors with one paper in 3 years, percent                            14 of 38 (36.8%), in 2012           15 of 39 (38.5%)              0 (-1.09 to 2.1)  1.000  no trend shown
#>   Lotka exponent of the papers per author in 3 years                                1.98, in 2012                       1.96   -0.00128 (-0.013 to 0.0197)  0.862  no trend shown
#> 
#> Flows
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Continuants (papers before and later), percent of the year's authors   8 of 17 (47.1%), in 2012  10 of 18 (55.6%), in 2019         +1.16 (-5.72 to 6.42)  0.548  no trend shown
#> 
#> Teams
#>                                                                                              2010                       2021  change a year (95% interval)  p      trend
#>   Authors per paper                                                                          3.20                       3.20            0 (-0.0714 to 0.1)  0.945  no trend shown
#>   Multi-authored papers, percent                                                  8 of 10 (80.0%)          10 of 10 (100.0%)                0 (-2 to 2.86)  0.721  no trend shown
#>   Collaborative coefficient                                                                  0.57                       0.67  +0.00167 (-0.0167 to 0.0167)  1.000  no trend shown
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares"), get_results(x, "authors"), get_results(x, "cohorts").
get_results(status, "authors")
#>         author papers papers_fractional first_year last_year active_years sole
#>  Author 01, A.     14          4.416667       2010      2021            9    0
#>  Author 11, A.     14          5.166667       2010      2021           10    1
#>  Author 26, A.     13          5.500000       2011      2021            9    1
#>  Author 04, A.     11          3.666667       2011      2021            9    0
#>  Author 05, A.     11          3.666667       2010      2019            8    0
#>  first last middle share_change_per_year share_change_low share_change_high
#>      5    3      6              0.000000        -2.500000          1.111111
#>      9    1      3              0.000000        -1.666667          0.000000
#>      5    5      2              0.000000         0.000000          2.500000
#>      4    1      6              0.000000         0.000000          1.250000
#>      6    3      2             -1.339286        -2.500000          0.000000
#>         tau    p_value          trend   serial_p holds
#>  -0.1740777 0.51231857 no trend shown 0.51231857    NA
#>  -0.2064840 0.43811962 no trend shown 0.43811962    NA
#>   0.3052306 0.23260498 no trend shown 0.23260498    NA
#>   0.1872563 0.50449137 no trend shown 0.50449137    NA
#>  -0.5206874 0.03882285        falling 0.03882285  TRUE
get_results(status, "cohorts")
#>  entered authors one_paper_only percent_one_paper_only led_a_paper
#>     2010      26              0                      0          25
#>     2011       7              0                      0           7
#>     2012       5              0                      0           5
#>     2013       1              0                      0           0
#>     2015       1              0                      0           0
#>  percent_led_a_paper still_publishing percent_still_publishing
#>             96.15385               26                      100
#>            100.00000                7                      100
#>            100.00000                4                       80
#>              0.00000                1                      100
#>              0.00000                1                      100
detailed <- authorship_trends(papers, n = 5, period = 3, window = 2, detailed = TRUE)
# Two sections the detailed indicators fill.
added <- get_results(detailed, "status", measure = c("freshness", "network"))
added
#>    section      set                indicator
#>  Freshness detailed               incumbents
#>  Freshness detailed           node_freshness
#>  Freshness detailed           link_freshness
#>    Network detailed collaborators_per_author
#>    Network detailed        largest_component
#>    Network detailed            mean_distance
#>    Network detailed               clustering
#>                                                         label  kind years
#>  Incumbents among the team members, percent of the authors... share    11
#>  Team freshness: members with no earlier paper with anothe...  mean    11
#>  Link freshness: pairs of members with no earlier paper to...  mean    11
#>                           Collaborators per author in 3 years index    10
#>          Authors in the largest component in 3 years, percent index    10
#>  Mean distance between authors of the largest component in... index    10
#>  Clustering coefficient of the co-authorship network of 3 ... index    10
#>  first_year last_year      first        last        slope    slope_low
#>        2011      2021 64.0000000 100.0000000  0.689655172  0.000000000
#>        2011      2021  0.8888889   0.2833333 -0.045855379 -0.079629630
#>        2011      2021  0.9629630   0.5166667 -0.035714286 -0.054012346
#>        2012      2021  4.3157895   4.5128205  0.021892338 -0.134878194
#>        2012      2021 86.8421053  97.4358974  0.089285714 -0.029708853
#>        2012      2021  2.5890152   2.8207681  0.033651026 -0.008914141
#>        2012      2021  0.4137931   0.4004684  0.002705628 -0.006369732
#>    slope_high    intercept         tau     p_value exact serial_ratio
#>   4.232804233 -1292.623688  0.69374594 0.008290541 FALSE    1.0000000
#>  -0.008680556    93.104056 -0.52727273 0.026384480  TRUE    1.0000000
#>  -0.005952381    72.784392 -0.52727273 0.026384480  TRUE    0.3444583
#>   0.120915033   -39.833954  0.08989331 0.787615767 FALSE    1.0000000
#>   1.470588235   -83.109703  0.38646346 0.149113055 FALSE    1.0000000
#>   0.059774487   -65.249389  0.46666667 0.072550154  TRUE    1.0000000
#>   0.010101010    -5.071429  0.15555556 0.600653660  TRUE    1.0000000
#>      serial_p          trend holds                                 source
#>  0.0082905413         rising  TRUE                  Guimera et al. (2005)
#>  0.0292725092        falling  TRUE                     Zeng et al. (2021)
#>  0.0002039685        falling  TRUE                     Zeng et al. (2021)
#>  0.7876157667 no trend shown    NA                          Newman (2001)
#>  0.1491130551 no trend shown    NA   Newman (2001); Guimera et al. (2005)
#>  0.0736382701 no trend shown    NA                          Newman (2001)
#>  0.5915050370 no trend shown    NA Watts & Strogatz (1998); Newman (2001)
```
