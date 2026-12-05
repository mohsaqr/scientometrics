# scientometrics

Cleaning, describing and mapping scholarly literature in R.

`scientometrics` follows the workflow of a scientometric study from the
export of a bibliographic database to the tables and figures of a paper,
as set out by López-Pernas, Saqr and Apiola (2023):

1.  **read** the export into a tidy bibliography, one row per paper;
2.  **clean** it conservatively and transparently: duplicates removed in
    passes, author names, keywords, institutions and cited references
    merged only where a rule or your own decision says so, every change
    kept beside the original;
3.  **describe** the literature: the counts of `bibliometrix` reproduced
    exactly, and indicators it does not have;
4.  **draw** figures sized for print, and build networks with
    [bibnets](https://github.com/mohsaqr/bibnets).

Every analysis returns a `scientometrics_result`: a list of plain data
frames, the main table first. Print it, take its tables with
`get_results(x)`, and draw it with `plot(x)` or with `plot = TRUE` in
the call that made it.

## How the functions are named

Every function starts with its subject, except
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md),
which takes the tables of any result.

- **`subject()`** runs the analyses of a subject:
  [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
  [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
  [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
  [`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md),
  [`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
  [`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
  [`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
  [`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
  [`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).
  `analysis = "core"` (the default), `"all"`, or the name of one
  analysis.
- **`subject_word()`** is one operation with its own arguments:
  `authorship(la, analysis = "survival")` is `authorship_survival(la)`.
  The second word is a verb when the function changes or loads the data
  ([`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
  [`keyword_merge()`](https://pak.dynasite.org/scientometrics/reference/keyword_merge.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  and a noun naming the result when it analyses
  ([`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
  [`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)).
- **`_descriptives`** is one row per entry; **`_trends`** is year by
  year with tests of trend. `author_` and `keyword_` follow single
  entries; `authorship_`, `vocabulary_` and `field_` the whole.
- **Figures**: `plot = TRUE` draws the default figure of an analysis;
  the `figure_` functions
  ([`figure_bar()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md),
  [`figure_bands()`](https://pak.dynasite.org/scientometrics/reference/figure_bands.md),
  [`figure_lines()`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)
  and more) choose another. Printing a result names the figures that
  apply.
- **Tables**: `get_results(x)` is the data frame of a result with one
  table, and a named list of data frames when it has several.
- **`n`** says how many entries a ranking returns, 20 by default;
  `n = Inf` or `n = "all"` gives every one. What is asked for is what
  the result holds, what printing shows and what every figure draws:
  `source_hindex(la, n = 100)` prints 100 rows and
  [`figure_bar()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md)
  of it draws 100 bars. A subject passes it on: `authors(la, n = 100)`.

\
`la`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.csv"``)`\
`topics`` ``<-`` `[`keyword_trends`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)`(``la``, plot ``=`` ``TRUE``)`\
`tests`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``topics``, analysis ``=`` ``"tests"``)`\
`community`` ``<-`` `[`authorship`](https://pak.dynasite.org/scientometrics/reference/authorship.md)`(``la``)`\
`survival`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``community``, analysis ``=`` ``"survival"``)`

The names of earlier versions work for one more version, with a warning
([`?renamed`](https://pak.dynasite.org/scientometrics/reference/renamed.md)
lists them).

## Where it comes from

The package grows from the scientometric work of its authors: the
methodology for mapping a scientific field and the studies that applied
it, and their work on network analysis.

| Work | What it is |
|----|----|
| López-Pernas, Saqr & Apiola (2023), [Scientometrics: A concise introduction and a detailed methodology for mapping the scientific field of computing education research](https://doi.org/10.1007/978-3-031-25336-2_5) | The methodology the package follows |
| Apiola, Saqr, López-Pernas & Tedre (2022), [Computing education research compiled](https://doi.org/10.1109/ACCESS.2022.3157609) | A field study: keyword trends, building blocks, creators and dissemination |
| Apiola, López-Pernas & Saqr (Eds.) (2023), [Past, present and future of computing education research](https://doi.org/10.1007/978-3-031-25336-2) | The book: the venues, themes and impact of a field |
| López-Pernas, Apiola, Saqr, Pears & Tedre (2023), [A scientometric perspective on the evolution of the SIGCSE technical symposium](https://doi.org/10.1007/978-3-031-25336-2_10) | A venue study, 1970 to 2021 |
| Saqr, Poquet & López-Pernas (2022), [Networks in education: A travelogue through five decades](https://doi.org/10.1109/ACCESS.2022.3159674) | A field study of network research |
| Bobrowicz, López-Pernas, Teuber, Saqr & Greiff (2024), [Prospects in the field of learning and individual differences](https://doi.org/10.1016/j.lindif.2023.102399) | A field study with bibliometrics |
| Saqr, López-Pernas, Conde-González & Hernández-García (2024), [Social network analysis: A primer, a guide and a tutorial in R](https://doi.org/10.1007/978-3-031-54464-4_15) | Network methods |
| Hernández-García, Cuenca-Enrique, Traxler, López-Pernas, Conde-González & Saqr (2024), [Community detection in learning networks using R](https://doi.org/10.1007/978-3-031-54464-4_16) | Network methods: communities |
| Saqr (2024), [Temporal network analysis: Introduction, methods and analysis with R](https://doi.org/10.1007/978-3-031-54464-4_17) | Network methods: networks over time |
| Saqr & López-Pernas (2022), [The curious case of centrality measures](https://doi.org/10.18608/jla.2022.7415) | Network methods: centrality compared |

The tutorial chapters cite these works where their methods are used.

## Installation

The package is not on CRAN. Install it from GitHub; the `Remotes` field
brings `bibnets` (networks), `sbert` (keyword meaning) and `genderdata`
(gender from first names) with it when suggested packages are asked for:

\
`# install.packages("remotes")`\
`remotes``::`[`install_github`](https://remotes.r-lib.org/reference/install_github.html)`(``"mohsaqr/scientometrics"``, dependencies ``=`` ``TRUE``)`

`bibnets` is also on R-universe:

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"bibnets"``, repos ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"https://mohsaqr.r-universe.dev"``, ``"https://cloud.r-project.org"``)``)`

R 4.4 or later is required.

## A short example

A bibliography is a data frame with one row per paper. Columns have
plain names (`authors`, `year`, `journal`, `keywords`, `cited_by_count`,
`references`, …); several values of one paper share a cell, separated by
`;`. The tags of a `bibliometrix` data frame (`AU`, `PY`, `SO`, …) work
as well.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`\
\
`papers`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  authors ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Saqr M.; Lopez-Pernas S."``, ``"Lopez-Pernas S.; Saqr M.; Apiola M."``, ``"Apiola M."``,`\
`              ``"Kim J.; Lee A."``, ``"Saqr M."``, ``"Lee A.; Kim J.; Saqr M."``)``,`\
`  title ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Temporal networks of learning"``, ``"Mapping computing education research"``,`\
`            ``"Teaching programming"``, ``"Learning analytics dashboards"``,`\
`            ``"Transition network analysis"``, ``"Process mining of learning"``)``,`\
`  year ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2019``, ``2020``, ``2020``, ``2021``, ``2022``, ``2023``)``,`\
`  journal ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Computers & Education"``, ``"Computers & Education"``, ``"ACM TOCE"``, ``"ACM TOCE"``,`\
`              ``"Computers & Education"``, ``"Learning and Instruction"``)``,`\
`  keywords ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"learning analytics; networks"``, ``"scientometrics; computing education"``, ``"programming"``,`\
`               ``"learning analytics; dashboards"``, ``"networks; learning analytics"``,`\
`               ``"process mining; learning analytics"``)``,`\
`  cited_by_count ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``40``, ``25``, ``3``, ``12``, ``8``, ``2``)`\
`)`\
\
[`keyword_descriptives`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)`(``papers``)`\
`#> Top keywords: 7 of 7, 11 appearances in 6 papers`\
`#>  rank                name papers percent_papers percent_total`\
`#>     1  learning analytics      4          66.67        36.364`\
`#>     2            networks      2          33.33        18.182`\
`#>     3 computing education      1          16.67         9.091`\
`#>     3          dashboards      1          16.67         9.091`\
`#>     3      process mining      1          16.67         9.091`\
`#>     3         programming      1          16.67         9.091`\
`#>     3      scientometrics      1          16.67         9.091`\
`#>  cumulative_percent`\
`#>               36.36`\
`#>               54.55`\
`#>               63.64`\
`#>               72.73`\
`#>               81.82`\
`#>               90.91`\
`#>              100.00`\
\
[`authorship_collaboration`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)`(``papers``)``            ``# authors per paper, multi-authored share, by year`\
[`author_hindex`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)`(``papers``)`` ``# h, g and m indices of each author`\
[`team_impact`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)`(``papers``)``              ``# share of team papers and their relative impact`\
\
`keywords`` ``<-`` `[`keyword_descriptives`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)`(``papers``)`\
`keywords``$``frequencies``             ``# the table itself`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``keywords``)``                   ``# a ggplot, sized for print`

With a real export the first steps are:

\
`papers`` ``<-`` `[`data_read`](https://pak.dynasite.org/scientometrics/reference/data_read.md)`(``"scopus.csv"``)``   ``# Scopus CSV or BibTeX; other databases through bibnets`\
`papers`` ``<-`` `[`data_clean`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)`(``papers``)``        ``# duplicates, countries, authors, keywords, institutions`\
`everything`` ``<-`` `[`data_descriptives`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)`(``papers``)``      ``# every description at once`\
[`figure_save`](https://pak.dynasite.org/scientometrics/reference/figure_save.md)`(``everything``, ``"figures"``)`

## The verbs

| Family | Verbs |
|----|----|
| Reading and shaping | [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md), [`data_bibnets()`](https://pak.dynasite.org/scientometrics/reference/data_bibnets.md), [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md), [`data_bibliometrix()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md), [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md), [`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md), [`data_wide()`](https://pak.dynasite.org/scientometrics/reference/data_long.md), [`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md), [`data_completeness()`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md) |
| Duplicates | [`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md), [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md) |
| Cleaning | [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md), [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md), [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md), [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md), [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md), [`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md), [`institution_list()`](https://pak.dynasite.org/scientometrics/reference/institution_list.md), [`reference_list()`](https://pak.dynasite.org/scientometrics/reference/reference_list.md) |
| Adding fields | [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md), [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md), [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md) |
| Keyword review | [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md), [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md), [`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md), [`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md); keys with [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md), [`key_get()`](https://pak.dynasite.org/scientometrics/reference/key_list.md), [`key_list()`](https://pak.dynasite.org/scientometrics/reference/key_list.md), [`key_remove()`](https://pak.dynasite.org/scientometrics/reference/key_list.md) |
| Describing | [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md), [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md), [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md), [`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md), [`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md), [`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md), [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md), [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md), [`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md), [`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md), [`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md), [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md), [`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md), [`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md), [`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md), [`keyword_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md), [`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md), [`field_lifecycle()`](https://pak.dynasite.org/scientometrics/reference/field_lifecycle.md), [`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md) |
| Authors | [`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md), [`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md), [`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md), [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md), [`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md), [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md), [`author_production()`](https://pak.dynasite.org/scientometrics/reference/author_production.md), [`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md), [`team_impact()`](https://pak.dynasite.org/scientometrics/reference/team_impact.md) |
| Citation impact | [`citation_normalised()`](https://pak.dynasite.org/scientometrics/reference/citation_normalised.md), [`citation_percentiles()`](https://pak.dynasite.org/scientometrics/reference/citation_percentiles.md), [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md), [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md) |
| Cited references | [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md), [`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md), [`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md), [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md), [`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md), [`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md), [`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md), [`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md), [`reference_concentration()`](https://pak.dynasite.org/scientometrics/reference/reference_concentration.md), [`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md), [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md), [`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md), [`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md) |
| Structure and networks | [`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md), [`network_measures()`](https://pak.dynasite.org/scientometrics/reference/network_measures.md), [`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md), [`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md), [`theme_structure()`](https://pak.dynasite.org/scientometrics/reference/theme_structure.md), [`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md), [`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md), [`three_fields()`](https://pak.dynasite.org/scientometrics/reference/three_fields.md), [`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md) |
| Results and output | [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md), [`figure_save()`](https://pak.dynasite.org/scientometrics/reference/figure_save.md), [`result_format()`](https://pak.dynasite.org/scientometrics/reference/result_format.md) |

Each help page states the method, cites its source and lists the choices
that change the values.

## Citation

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: a
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In *Past, Present and
Future of Computing Education Research*. Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

## License

MIT, Sonsoles López-Pernas and Mohammed Saqr.
