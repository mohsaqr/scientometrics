# scientometrics

`scientometrics` is an R package for the analysis of scientific literature. The package reads the exports of
bibliographic databases, cleans the records, and returns tables and figures on the papers, authors, sources,
keywords, countries, institutions, citations and networks of a field.

## Installation

From CRAN:

```r
install.packages("scientometrics")
```

The development version, from GitHub:

```r
# install.packages("remotes")
remotes::install_github("mohsaqr/scientometrics")
```

R 4.4 or later is required. Two optional packages are on CRAN: `bibnets` (networks) and `sbert` (keyword
meaning). The inference of gender from first names requires `genderdata`:

```r
install.packages("genderdata", repos = "https://mohsaqr.r-universe.dev")
```

## Example

`computational_thinking` is a corpus of 760 papers included in the package.

```r
library(scientometrics)

top_keywords <- keyword_descriptives(computational_thinking, n = 5)
top_keywords
plot(top_keywords)
```

The most frequent keywords are computational thinking (731 papers, 96.2%) and programming education (129
papers, 17.0%).

An analysis of a database export begins with import and cleaning.

```r
papers <- data_read("scopus.csv")
papers <- data_clean(papers)
overview <- data_descriptives(papers)
overview
```

`data_formats()` lists the supported databases.

## Function names

| Form | Content | Example |
|---|---|---|
| Subject | All analyses of a subject | `authors()`, `keywords()`, `countries()` |
| Subject and analysis | One analysis | `author_hindex()`, `keyword_trends()` |
| `get_results()` | Tables of a result | `get_results(trends, table = "tests")` |
| `plot()` | Figure of a result | `plot(trends)` |

`n` sets the number of entries in a table and figure: 20 by default, `n = "all"` for every entry.

## Functions

| Subject | Functions |
|---|---|
| Reading and shaping | `data_read()`, `data_bibnets()`, `data_tidy()`, `data_bibliometrix()`, `data_merge()`, `data_long()`, `data_wide()`, `data_filter()`, `data_subset()`, `data_completeness()` |
| Duplicates | `data_duplicates()`, `data_deduplicate()` |
| Cleaning | `data_clean()`, `author_clean()`, `keyword_clean()`, `institution_clean()`, `reference_clean()`, `data_replace()`, `institution_list()`, `reference_list()` |
| Adding fields | `country_extract()`, `keyword_extract()`, `gender_infer()` |
| Keyword review | `review_suggest()`, `review_ai()`, `review_write()`, `review_read()`; keys with `key_set()`, `key_get()`, `key_list()`, `key_remove()` |
| Describing | `data_descriptives()`, `keyword_descriptives()`, `keyword_thresholds()`, `keyword_concentration()`, `keyword_distribution()`, `keyword_trends()`, `field_growth()`, `authorship_collaboration()`, `country_collaboration()`, `citation_ranking()`, `author_hindex()`, `author_dominance()`, `authorship_lotka()`, `source_bradford()`, `keyword_combinations()`, `keyword_cooccurrence()`, `field_lifecycle()`, `keyword_timing()` |
| Authors | `author_positions()`, `authorship_order()`, `authorship_turnover()`, `authorship_joiners()`, `authorship_survival()`, `gender_authorship()`, `author_production()`, `gender_homophily()`, `team_impact()` |
| Citation impact | `citation_normalised()`, `citation_percentiles()`, `citation_disruption()`, `paper_novelty()` |
| Cited references | `reference_ranking()`, `reference_years()`, `reference_periods()`, `reference_extract()`, `reference_age()`, `reference_turnover()`, `reference_survival()`, `reference_trajectories()`, `reference_concentration()`, `reference_bursts()`, `reference_match()`, `citation_local()`, `citation_historiograph()` |
| Structure and networks | `network_of()`, `network_measures()`, `figure_network()`, `figure_map()`, `theme_structure()`, `theme_map()`, `theme_evolution()`, `three_fields()`, `network_coupling()` |
| Results and output | `get_results()`, `figure_save()`, `result_format()` |

Each help page describes the method and the source of the method.

## Related publications

| Work | Content |
|---|---|
| López-Pernas, Saqr & Apiola (2023), [Scientometrics: A concise introduction and a detailed methodology for mapping the scientific field of computing education research](https://doi.org/10.1007/978-3-031-25336-2_5) | Methodology |
| Saqr, Ng, Oyelere & Tedre (2021), [People, ideas, milestones: A scientometric study of computational thinking](https://doi.org/10.1145/3445984) | Field study of computational thinking |
| Apiola, Saqr, López-Pernas & Tedre (2022), [Computing education research compiled](https://doi.org/10.1109/ACCESS.2022.3157609) | Field study of computing education |
| Schöbel, Saqr & Janson (2021), [Two decades of game concepts in digital learning environments](https://doi.org/10.1016/j.compedu.2021.104296) | Field study of game concepts |
| Apiola, López-Pernas & Saqr (Eds.) (2023), [Past, present and future of computing education research](https://doi.org/10.1007/978-3-031-25336-2) | Book on the same field |
| López-Pernas, Apiola, Saqr, Pears & Tedre (2023), [A scientometric perspective on the evolution of the SIGCSE technical symposium](https://doi.org/10.1007/978-3-031-25336-2_10) | Study of one venue, 1970 to 2021 |
| Saqr, Poquet & López-Pernas (2022), [Networks in education: A travelogue through five decades](https://doi.org/10.1109/ACCESS.2022.3159674) | Field study of network research |
| Bobrowicz, López-Pernas, Teuber, Saqr & Greiff (2024), [Prospects in the field of learning and individual differences](https://doi.org/10.1016/j.lindif.2023.102399) | Field study of individual differences |
| Saqr, López-Pernas, Conde-González & Hernández-García (2024), [Social network analysis: A primer, a guide and a tutorial in R](https://doi.org/10.1007/978-3-031-54464-4_15) | Network methods |
| Hernández-García, Cuenca-Enrique, Traxler, López-Pernas, Conde-González & Saqr (2024), [Community detection in learning networks using R](https://doi.org/10.1007/978-3-031-54464-4_16) | Network methods: communities |
| Saqr (2024), [Temporal network analysis: Introduction, methods and analysis with R](https://doi.org/10.1007/978-3-031-54464-4_17) | Network methods: networks over time |
| Saqr & López-Pernas (2022), [The curious case of centrality measures](https://doi.org/10.18608/jla.2022.7415) | Network methods: centrality compared |

## Authors

Sonsoles López-Pernas (maintainer) and Mohammed Saqr, University of Eastern
Finland.

## Citation

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: a concise
introduction and a detailed methodology for mapping the scientific field of
computing education research. In *Past, Present and Future of Computing
Education Research*. Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

## License

MIT, Sonsoles López-Pernas and Mohammed Saqr.
