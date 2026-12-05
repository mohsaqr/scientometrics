# Measure the indicators of a field year by year and test each for a trend

**Experimental.** Under review: its arguments, columns and results may
change.

`field_trends()` computes the established indicators of how a field
stands for every year of the data: its output, how its papers are
written together, how new its authors are, what it cites, how large and
how stable its vocabulary is, and how open it is. Each value comes with
its uncertainty in that year and the counts behind it, and each series
is tested for a rising or falling trend. It answers whether a field
grows, collaborates more, cites more recent work or settles its
terminology. The indicators are those of the literature, under the names
their authors gave them; none is made here.

## Usage

``` r
field_trends(
  data,
  span = NULL,
  conf_level = 0.95,
  adjust = "none",
  recent = 5,
  references = TRUE,
  min_papers = 1,
  sample_papers = NULL,
  sep = ";",
  cited = NULL,
  drop = NULL,
  n = 20,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography
  ([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  or a bibliometrix data frame, one row per paper. It needs a year
  (`PY`); the authors (`AU`), countries (`AU_CO`), cited references
  (`CR`), author keywords (`DE`), open access (`open_access`) and
  funding (`funding_details`, `funding_texts`) each add their
  indicators.

- span:

  The years reported and tested: the first and the last, such as
  `c(2011, 2025)`, both included; `NA` leaves an end open. Default
  `NULL`: every year with a paper. The papers before the span are still
  read as the history of the authors (first-time authors); the papers
  after it are not read.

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

- recent:

  The age, in whole years, up to which a reference is recent, for
  Price's index. Default 5, as Price took it.

- references:

  Read the cited references? `TRUE` (default) or `FALSE`. It is the slow
  part on a large corpus; `FALSE` leaves the knowledge base out.

- min_papers:

  The papers, a whole number, a year needs to be among the years tested.
  Default 1: every year with a paper. The years left out are named in a
  message.

- sample_papers:

  The number of papers, a whole number, the rarefied count of keywords
  is for, the same every year. Default `NULL`: the papers with keywords
  of the smallest year tested. A year with fewer papers with keywords
  has no rarefied count.

- sep:

  The separator between the values of one cell. Default `";"`.

- cited:

  The references of the papers, for papers read without them: the table
  of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  (or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md))
  read with `id`, matched to `data` by `id` (see
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)).
  The references of a paper without a year are not in the table. Default
  `NULL`: the references are in `data`.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- n:

  How many rows of each table are shown when the result is printed or
  shown in a document: a whole number of 1 or more, or `Inf` or `"all"`
  for every row. Default 20. The analysis returns no ranking of entries,
  so `n` changes nothing in what is computed or returned: a table of at
  most 50 rows (or `n`, when that is more) is shown whole, a longer one
  to its first 20 rows (or `n`).

- plot:

  Whether to draw the result as well: `FALSE` (the default), `TRUE` for
  its default figure, or the kind of a figure, such as `"bar"`. The
  result is returned either way.

## Value

A `scientometrics_result` of kind `"field_status"`, a list of three data
frames.

`get_results(x, "status")`, one row per indicator the data gives:
`section`, `indicator` (its name in code), `label` (in words), `kind`
(`"count"`, `"share"`, `"mean"`, `"ratio"`, `"median"` or `"index"`),
`years` (the years with a value), `first_year` and `last_year`, `first`
and `last` (the values in these years), `slope` (Sen's, a year),
`slope_low` and `slope_high` (its interval), `intercept` (of the line
through the middle of the points), `tau` (Kendall's tau-b), `p_value`
(Mann-Kendall), `exact` (is the p-value exact?), `p_adjusted` (only with
`adjust`), `serial_ratio` and `serial_p` (Hamed and Rao's variance ratio
and p-value), `trend` (`"rising"`, `"falling"`, `"no trend shown"`, or
`NA` for a series of fewer than four values), `holds` (does a trend stay
with Hamed and Rao's correction? `NA` without a trend) and `source`.

`get_results(x, "years")`, one row per indicator and year: `section`,
`indicator`, `label`, `year`, `value`, `conf_low`, `conf_high`, `n` (the
papers, authors, references or keywords the value rests on), `basis`
(which of these `n` counts) and, for an indicator made of counts, the
raw numbers: `count`, `out_of` and `counted`, which says in words what
they count (330 papers with authors in several countries of 1,297 papers
with a country).

`get_results(x, "shares")`, one row per indicator that is a share:
`indicator`, `label`, `odds_ratio` (a year), `or_low`, `or_high`,
`dispersion` (of the quasi-binomial fit), `chi_squared` and `p_value`
(Cochran-Armitage, one degree of freedom).

`plot(x)` draws every indicator over the years with its intervals and
Sen's line; `plot(x, measure = c("papers", "references"))` draws the
indicators or sections named, and `plot(x, combined = FALSE)` gives one
figure per section. The panels name the indicator only; the tested trend
is in the table.

Raises `scientometrics_bad_input` when `data` is not a data frame of
papers or has no year, when an argument is not as described, and when
fewer than four years have `min_papers` papers. Warns with
`scientometrics_no_converge` when the logistic regression of a share
does not converge; its odds ratio is then `NA`.

## Details

**The indicators.** *Output*: the papers of the year (Price, 1963;
Bornmann & Mutz, 2015). *Collaboration*: the degree of collaboration,
the share of papers with two authors or more (Subramanyam, 1983); the
collaborative index, the mean number of authors of a paper (Lawani,
1986); the collaborative coefficient, one minus the mean of 1/authors
(Ajiferuke, Burrell & Tague, 1988); and the share of papers with authors
in several countries, among the papers with a country (Luukkonen,
Persson & Sivertsen, 1992; Glanzel, 2001). *Community*: the share of the
authors of a year who have no earlier paper in the data (Price & Gursey,
1975; Bettencourt et al., 2008). *References*: the references of a paper
(Yitzhaki & Ben-Tamar, 1991; Dai et al., 2021); Price's index, the share
of the references that are `recent` years old or less (Price, 1970); the
mean age of the references (Lariviere, Archambault & Gingras, 2008); and
their median age, the half-life of Burton and Kebler (1960). A reference
is aged from 0 to 100 years; any other age is taken for a misread year.

*Themes*, on the author keywords, a keyword counting once in a paper.
Size: the distinct keywords of the year and the keywords of a paper
(both followed over periods by Cobo et al., 2011). Size for the papers:
the distinct keywords per paper, which falls as the papers grow because
a vocabulary grows more slowly than the texts that use it (Heaps, 1978);
and the distinct keywords expected in the same number of papers every
year (`sample_papers`), by sample-based rarefaction (Hurlbert, 1971;
Colwell, Mao & Chang, 2004), the size-free count that Milojevic (2015)
takes for the cognitive extent of a field. With `f` the papers of a year
that use a keyword, of `N` papers, the count expected in `m` papers is
exact, with nothing drawn: \$\$E(m) = \sum_k \left(1 - {N - f_k \choose
m} \Big/ {N \choose m}\right)\$\$ Diversity, of the keywords' shares of
the uses: the effective number of keywords of order 1, the exponential
of Shannon's (1948) entropy, and of order 2, the inverse of Simpson's
(1949) index (Hill, 1973; Jost, 2006), the number of equally used
keywords that would be as diverse; and Pielou's (1966) evenness, the
entropy over the largest it could be. Continuity, the keywords of a year
against those of the year before, as Cobo et al. (2011) set two
consecutive periods side by side: the stability index, the keywords the
two years share over the keywords of either (Small, 1977; Braam, Moed &
van Raan, 1991), and the keywords of the year that the year before did
not use, as a share of the keywords of the year. A stability index that
rises says that the field "consolidates its terminology" (Cobo et al.,
2011). Keywords are told without regard to capitals: merge their
spellings first
([`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)).

*Openness*: the share of open-access papers (Piwowar et al., 2018) and
of papers that acknowledge funding (Costas & van Leeuwen, 2012). A paper
whose open-access field is empty is read as closed. An indicator whose
field the data lacks is left out.

**A year.** A share of papers has Wilson's score interval (Wilson, 1927;
Brown, Cai & DasGupta, 2001). A mean over papers has its t interval; a
year with one paper has a mean and no interval. Price's index and the
mean age are counted on references, and the references of one paper are
alike: their interval takes the paper as the unit, by the variance of a
ratio estimator (Cochran, 1977). The count of papers, the median age and
the counts and indexes of the keywords have no interval. The new
keywords have Wilson's interval with the keyword as the unit.

**The trend.** Every series is tested by the Mann-Kendall test (Mann,
1945; Kendall, 1975) on its yearly values. With `x_i` the value of year
`t_i`, the statistic counts the pairs of years that rise less those that
fall: \$\$S = \sum\_{t_i \< t_j} \mathrm{sign}(x_j - x_i)\$\$ It asks
whether the values rise or fall, without assuming a straight line, and
one extreme year moves it little. Without ties and with fewer than 50
years the p-value is exact (the permutation distribution of Kendall's
tau, as [`stats::cor.test()`](https://rdrr.io/r/stats/cor.test.html)
gives it); with ties it is from the normal approximation with the
tie-corrected variance and a continuity correction. The size of the
trend is Sen's slope, the median of the slopes between all pairs of
years, with its interval from the ranks of these slopes (Theil, 1950;
Sen, 1968; Gilbert, 1987). A series needs four years with a value to be
tested: three cannot reach p \< 0.05. A trend is called rising or
falling, by the sign of Kendall's tau, when the p-value is below
`1 - conf_level`. The p-values are not adjusted for the number of
indicators tested: whether and how to adjust is the reader's decision,
made with `adjust` (for example `"BH"`; Benjamini & Hochberg, 1995), and
the trend is then called on the adjusted p-value. The test and the slope
have been used on yearly series of the literature before (Marrone, 2020;
Curiac, Banias & Micea, 2022).

Years that follow each other are seldom independent, and dependence
makes the test find trends too easily. `serial_p` is the p-value after
the correction of Hamed and Rao (1998): the series is detrended by Sen's
slope, the autocorrelations of the ranks of what is left are kept where
they are significant at `conf_level`, and the variance of `S` is
multiplied by their ratio `n / n*` (`serial_ratio`), the number of years
over the effective number. It uses the normal approximation, and it is
given only when no year between the first and the last is missing.
`holds` says whether a trend that was found stays below the threshold
with it. On a short series the correction is itself uncertain: it is a
check, not the test.

**Shares, on the papers.** A share is also tested on the papers
themselves (`get_results(x, "shares")`): the Cochran-Armitage test of a
linear trend in proportions, with the years as scores (Cochran, 1954;
Armitage, 1955), and the odds ratio a year from a logistic regression on
the years. Its standard error is scaled by the dispersion of the years
around the line (quasi-binomial; McCullagh & Nelder, 1989), so the
interval widens when the years scatter more than papers drawn at random
would, and narrows when they scatter less. With thousands of papers the
Cochran-Armitage test finds the smallest trend: read the odds ratio and
its interval.

**What to keep in mind.** Teams, international collaboration, the number
of references and open access rise in all of science (Wuchty, Jones &
Uzzi, 2007; Persson, Glanzel & Danell, 2004; Dai et al., 2021; Piwowar
et al., 2018): a rise in one field is not, alone, a sign that the field
matures. The sources of the two indicators of openness make no claim
about the state of a field. Citations are not among the indicators: a
count of citations cannot be compared between publication years without
a fixed citation window (Waltman, 2016). The papers of the latest years
are still entering the databases (Curiac et al., 2022): leave an
incomplete year out with `span`. Gilbert's interval of the slope is
meant for more than ten years; with fewer it is rough. An author is
"first-time" by the data alone: the first year of the data has no value,
and in the next years nearly every author is new, so start the `span`
some years after the data does (the years before it are still read as
the authors' history).

## References

Ajiferuke, I., Burrell, Q., & Tague, J. (1988). Collaborative
coefficient: A single measure of the degree of collaboration in
research. *Scientometrics, 14*(5-6), 421-433.
[doi:10.1007/BF02017100](https://doi.org/10.1007/BF02017100)

Armitage, P. (1955). Tests for linear trends in proportions and
frequencies. *Biometrics, 11*(3), 375-386.
[doi:10.2307/3001775](https://doi.org/10.2307/3001775)

Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
rate: A practical and powerful approach to multiple testing. *Journal of
the Royal Statistical Society: Series B (Methodological), 57*(1),
289-300.
[doi:10.1111/j.2517-6161.1995.tb02031.x](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x)

Bettencourt, L. M. A., Kaiser, D. I., Kaur, J., Castillo-Chavez, C., &
Wojick, D. E. (2008). Population modeling of the emergence and
development of scientific fields. *Scientometrics, 75*(3), 495-518.
[doi:10.1007/s11192-007-1888-4](https://doi.org/10.1007/s11192-007-1888-4)

Bornmann, L., & Mutz, R. (2015). Growth rates of modern science: A
bibliometric analysis based on the number of publications and cited
references. *Journal of the Association for Information Science and
Technology, 66*(11), 2215-2222.
[doi:10.1002/asi.23329](https://doi.org/10.1002/asi.23329)

Braam, R. R., Moed, H. F., & van Raan, A. F. J. (1991). Mapping of
science by combined co-citation and word analysis. II: Dynamical
aspects. *Journal of the American Society for Information Science,
42*(4), 252-266.

Brown, L. D., Cai, T. T., & DasGupta, A. (2001). Interval estimation for
a binomial proportion. *Statistical Science, 16*(2), 101-133.
[doi:10.1214/ss/1009213286](https://doi.org/10.1214/ss/1009213286)

Burton, R. E., & Kebler, R. W. (1960). The "half-life" of some
scientific and technical literatures. *American Documentation, 11*(1),
18-22.
[doi:10.1002/asi.5090110105](https://doi.org/10.1002/asi.5090110105)

Cochran, W. G. (1954). Some methods for strengthening the common
chi-square tests. *Biometrics, 10*(4), 417-451.
[doi:10.2307/3001616](https://doi.org/10.2307/3001616)

Cochran, W. G. (1977). *Sampling techniques* (3rd ed.). Wiley.

Cobo, M. J., Lopez-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
(2011). An approach for detecting, quantifying, and visualizing the
evolution of a research field: A practical application to the Fuzzy Sets
Theory field. *Journal of Informetrics, 5*(1), 146-166.
[doi:10.1016/j.joi.2010.10.002](https://doi.org/10.1016/j.joi.2010.10.002)

Colwell, R. K., Mao, C. X., & Chang, J. (2004). Interpolating,
extrapolating, and comparing incidence-based species accumulation
curves. *Ecology, 85*(10), 2717-2727.
[doi:10.1890/03-0557](https://doi.org/10.1890/03-0557)

Costas, R., & van Leeuwen, T. N. (2012). Approaching the "reward
triangle": General analysis of the presence of funding acknowledgments
and "peer interactive communication" in scientific publications.
*Journal of the American Society for Information Science and Technology,
63*(8), 1647-1661.
[doi:10.1002/asi.22692](https://doi.org/10.1002/asi.22692)

Curiac, C.-D., Banias, O., & Micea, M. (2022). Evaluating research
trends from journal paper metadata, considering the research publication
latency. *Mathematics, 10*(2), 233.
[doi:10.3390/math10020233](https://doi.org/10.3390/math10020233)

Dai, C., Chen, Q., Wan, T., Liu, F., Gong, Y., & Wang, Q. (2021).
Literary runaway: Increasingly more references cited per academic
research article from 1980 to 2019. *PLoS ONE, 16*(8), e0255849.
[doi:10.1371/journal.pone.0255849](https://doi.org/10.1371/journal.pone.0255849)

Gilbert, R. O. (1987). *Statistical methods for environmental pollution
monitoring*. Van Nostrand Reinhold.

Glanzel, W. (2001). National characteristics in international scientific
co-authorship relations. *Scientometrics, 51*(1), 69-115.
[doi:10.1023/A:1010512628145](https://doi.org/10.1023/A%3A1010512628145)

Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test
for autocorrelated data. *Journal of Hydrology, 204*(1-4), 182-196.
[doi:10.1016/S0022-1694(97)00125-X](https://doi.org/10.1016/S0022-1694%2897%2900125-X)

Heaps, H. S. (1978). *Information retrieval: Computational and
theoretical aspects*. Academic Press.

Hill, M. O. (1973). Diversity and evenness: A unifying notation and its
consequences. *Ecology, 54*(2), 427-432.
[doi:10.2307/1934352](https://doi.org/10.2307/1934352)

Hurlbert, S. H. (1971). The nonconcept of species diversity: A critique
and alternative parameters. *Ecology, 52*(4), 577-586.
[doi:10.2307/1934145](https://doi.org/10.2307/1934145)

Jost, L. (2006). Entropy and diversity. *Oikos, 113*(2), 363-375.
[doi:10.1111/j.2006.0030-1299.14714.x](https://doi.org/10.1111/j.2006.0030-1299.14714.x)

Kendall, M. G. (1975). *Rank correlation methods* (4th ed.). Charles
Griffin.

Lariviere, V., Archambault, E., & Gingras, Y. (2008). Long-term
variations in the aging of scientific literature: From exponential
growth to steady-state science (1900-2004). *Journal of the American
Society for Information Science and Technology, 59*(2), 288-296.
[doi:10.1002/asi.20744](https://doi.org/10.1002/asi.20744)

Lawani, S. M. (1986). Some bibliometric correlates of quality in
scientific research. *Scientometrics, 9*(1-2), 13-25.
[doi:10.1007/BF02016604](https://doi.org/10.1007/BF02016604)

Luukkonen, T., Persson, O., & Sivertsen, G. (1992). Understanding
patterns of international scientific collaboration. *Science,
Technology, & Human Values, 17*(1), 101-126.
[doi:10.1177/016224399201700106](https://doi.org/10.1177/016224399201700106)

Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
13*(3), 245-259. [doi:10.2307/1907187](https://doi.org/10.2307/1907187)

Marrone, M. (2020). Application of entity linking to identify research
fronts and trends. *Scientometrics, 122*(1), 357-379.
[doi:10.1007/s11192-019-03274-x](https://doi.org/10.1007/s11192-019-03274-x)

McCullagh, P., & Nelder, J. A. (1989). *Generalized linear models* (2nd
ed.). Chapman and Hall.

Milojevic, S. (2015). Quantifying the cognitive extent of science.
*Journal of Informetrics, 9*(4), 962-973.
[doi:10.1016/j.joi.2015.10.005](https://doi.org/10.1016/j.joi.2015.10.005)

Persson, O., Glanzel, W., & Danell, R. (2004). Inflationary bibliometric
values: The role of scientific collaboration and the need for relative
indicators in evaluative studies. *Scientometrics, 60*(3), 421-432.
[doi:10.1023/B:SCIE.0000034384.35498.7d](https://doi.org/10.1023/B%3ASCIE.0000034384.35498.7d)

Pielou, E. C. (1966). The measurement of diversity in different types of
biological collections. *Journal of Theoretical Biology, 13*, 131-144.
[doi:10.1016/0022-5193(66)90013-0](https://doi.org/10.1016/0022-5193%2866%2990013-0)

Piwowar, H., Priem, J., Lariviere, V., Alperin, J. P., Matthias, L.,
Norlander, B., Farley, A., West, J., & Haustein, S. (2018). The state of
OA: A large-scale analysis of the prevalence and impact of Open Access
articles. *PeerJ, 6*, e4375.
[doi:10.7717/peerj.4375](https://doi.org/10.7717/peerj.4375)

Price, D. J. de S. (1963). *Little science, big science*. Columbia
University Press.

Price, D. J. de S. (1970). Citation measures of hard science, soft
science, technology, and nonscience. In C. E. Nelson & D. K. Pollock
(Eds.), *Communication among scientists and engineers* (pp. 3-22). Heath
Lexington Books.

Price, D. J. de S., & Gursey, S. (1975). Studies in scientometrics I:
Transience and continuance in scientific authorship. *Ciencia da
Informacao, 4*(1), 27-40.

Sen, P. K. (1968). Estimates of the regression coefficient based on
Kendall's tau. *Journal of the American Statistical Association,
63*(324), 1379-1389.
[doi:10.1080/01621459.1968.10480934](https://doi.org/10.1080/01621459.1968.10480934)

Shannon, C. E. (1948). A mathematical theory of communication. *Bell
System Technical Journal, 27*(3), 379-423.
[doi:10.1002/j.1538-7305.1948.tb01338.x](https://doi.org/10.1002/j.1538-7305.1948.tb01338.x)

Simpson, E. H. (1949). Measurement of diversity. *Nature, 163*(4148),
688. [doi:10.1038/163688a0](https://doi.org/10.1038/163688a0)

Small, H. G. (1977). A co-citation model of a scientific specialty: A
longitudinal study of collagen research. *Social Studies of Science,
7*(2), 139-166.
[doi:10.1177/030631277700700202](https://doi.org/10.1177/030631277700700202)

Subramanyam, K. (1983). Bibliometric studies of research collaboration:
A review. *Journal of Information Science, 6*(1), 33-38.
[doi:10.1177/016555158300600105](https://doi.org/10.1177/016555158300600105)

Theil, H. (1950). A rank-invariant method of linear and polynomial
regression analysis. *Proceedings of the Royal Netherlands Academy of
Sciences, 53*, 386-392, 521-525, 1397-1412.

Waltman, L. (2016). A review of the literature on citation impact
indicators. *Journal of Informetrics, 10*(2), 365-391.
[doi:10.1016/j.joi.2016.02.007](https://doi.org/10.1016/j.joi.2016.02.007)

Wilson, E. B. (1927). Probable inference, the law of succession, and
statistical inference. *Journal of the American Statistical Association,
22*(158), 209-212.
[doi:10.1080/01621459.1927.10502953](https://doi.org/10.1080/01621459.1927.10502953)

Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
teams in production of knowledge. *Science, 316*(5827), 1036-1039.
[doi:10.1126/science.1136099](https://doi.org/10.1126/science.1136099)

Yitzhaki, M., & Ben-Tamar, D. (1991). Number of references in
biochemistry and other fields: A case study of the Journal of Biological
Chemistry throughout 1910-1985. *Scientometrics, 21*(1), 3-22.
[doi:10.1007/BF02019179](https://doi.org/10.1007/BF02019179)

## See also

[`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
and
[`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
for the keywords and the authors in depth;
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
[`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md),
[`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md),
[`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
and
[`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md)
for single indicators;
[`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md)
and
[`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
for the themes.

## Examples

``` r
# Twelve papers a year for ten years, whose teams grow with the years.
set.seed(1)
papers <- data.frame(
  year = rep(2012:2021, each = 12),
  authors = vapply(rep(seq_len(10), each = 12), \(step) {
    paste(sample(LETTERS, sample(seq_len(1 + step %/% 3), 1)), collapse = ";")
  }, character(1))
)
status <- field_trends(papers)
status
#> Field status, 2012 to 2021: 5 indicators over 10 years; 2 rising, 1 falling, 2 with no trend shown
#> Mann-Kendall test of each yearly series, p not adjusted for the number of tests; a trend is called when p is below 0.05.
#> Change a year: Sen's slope. A value of another year than its column says its year.
#> 
#> Output
#>                                                                                2012             2021  change a year (95% interval)  p      trend
#>   Papers                                                                         12               12                    0 (0 to 0)  1.000  no trend shown
#> 
#> Collaboration
#>                                                                                2012             2021  change a year (95% interval)  p      trend
#>   Multi-authored papers, percent (degree of collaboration)           0 of 12 (0.0%)  7 of 12 (58.3%)             +5.95 (0 to 12.5)  0.079  no trend shown
#>   Authors per paper (collaborative index)                                      1.00             2.00      +0.111 (0.0556 to 0.167)  0.012  rising
#>   Collaborative coefficient                                                    0.00             0.35   +0.0394 (0.00694 to 0.0625)  0.030  rising
#> 
#> Community
#>                                                                                2012             2021  change a year (95% interval)  p      trend
#>   First-time authors, percent of the year's authors         4 of 9 (44.4%), in 2013   0 of 17 (0.0%)            -6.19 (-9.26 to 0)  0.004  falling
#> 
#> Every number: get_results(x, "status"); also get_results(x, "years"), get_results(x, "shares").
get_results(status, "status")
#>        section                 indicator
#>         Output                    papers
#>  Collaboration   degree_of_collaboration
#>  Collaboration       collaborative_index
#>  Collaboration collaborative_coefficient
#>      Community        first_time_authors
#>                                                     label  kind years
#>                                                    Papers count    10
#>  Multi-authored papers, percent (degree of collaboration) share    10
#>                   Authors per paper (collaborative index)  mean    10
#>                                 Collaborative coefficient  mean    10
#>         First-time authors, percent of the year's authors share     9
#>  first_year last_year    first       last       slope    slope_low slope_high
#>        2012      2021 12.00000 12.0000000  0.00000000  0.000000000  0.0000000
#>        2012      2021  0.00000 58.3333333  5.95238095  0.000000000 12.5000000
#>        2012      2021  1.00000  2.0000000  0.11111111  0.055555556  0.1666667
#>        2012      2021  0.00000  0.3541667  0.03935185  0.006944444  0.0625000
#>        2013      2021 44.44444  0.0000000 -6.18622449 -9.259259259  0.0000000
#>     intercept        tau     p_value exact serial_ratio    serial_p
#>      12.00000  0.0000000 1.000000000 FALSE           NA          NA
#>  -11964.88095  0.4836508 0.078567625 FALSE            1 0.078567625
#>    -222.52778  0.6592612 0.011580534 FALSE            1 0.011580534
#>     -79.13657  0.5683286 0.030463803 FALSE            1 0.030463803
#>   12490.24235 -0.8498366 0.003972243 FALSE            1 0.003972243
#>           trend holds                                           source
#>  no trend shown    NA             Price (1963); Bornmann & Mutz (2015)
#>  no trend shown    NA                               Subramanyam (1983)
#>          rising  TRUE                                    Lawani (1986)
#>          rising  TRUE                Ajiferuke, Burrell & Tague (1988)
#>         falling  TRUE Price & Gursey (1975); Bettencourt et al. (2008)
# One indicator year by year: the mean number of authors per paper.
team_size <- get_results(status, "years", measure = "collaborative_index")
team_size
#>        section           indicator                                   label year
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2012
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2013
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2014
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2015
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2016
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2017
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2018
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2019
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2020
#>  Collaboration collaborative_index Authors per paper (collaborative index) 2021
#>     value conf_low conf_high  n  basis count out_of counted
#>  1.000000 1.000000  1.000000 12 papers    NA     NA      NA
#>  1.000000 1.000000  1.000000 12 papers    NA     NA      NA
#>  1.583333 1.256163  1.910503 12 papers    NA     NA      NA
#>  1.416667 1.089497  1.743837 12 papers    NA     NA      NA
#>  1.500000 1.168189  1.831811 12 papers    NA     NA      NA
#>  1.500000 1.071634  1.928366 12 papers    NA     NA      NA
#>  2.250000 1.771072  2.728928 12 papers    NA     NA      NA
#>  1.666667 1.102696  2.230637 12 papers    NA     NA      NA
#>  2.166667 1.361460  2.971874 12 papers    NA     NA      NA
#>  2.000000 1.336378  2.663622 12 papers    NA     NA      NA
get_results(status, "shares")
#>                indicator
#>  degree_of_collaboration
#>       first_time_authors
#>                                                     label odds_ratio    or_low
#>  Multi-authored papers, percent (degree of collaboration)  1.2935680 0.9953167
#>         First-time authors, percent of the year's authors  0.4106373 0.2882876
#>    or_high dispersion chi_squared      p_value
#>  1.6811916  2.4981674    13.83793 1.992730e-04
#>  0.5849124  0.4398455    27.47076 1.594876e-07
```
