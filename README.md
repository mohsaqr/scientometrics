# scientometrics

Cleaning, describing and mapping scholarly literature in R.

`scientometrics` follows the workflow of a scientometric study from the
export of a bibliographic database to the tables and figures of a paper,
as set out by López-Pernas, Saqr and Apiola (2023):

1. **read** the export into a tidy bibliography, one row per paper;
2. **clean** it conservatively and transparently: duplicates removed in
   passes, author names, keywords, institutions and cited references merged
   only where a rule or your own decision says so, every change kept beside
   the original;
3. **describe** the literature: the counts of `bibliometrix` reproduced
   exactly, and indicators it does not have;
4. **draw** figures sized for print, and build networks with
   [bibnets](https://github.com/mohsaqr/bibnets).

Every analysis returns a `scientometrics_result`: a list of plain data
frames, the main table first. Print it, take its tables with
`get_results(x)`, and draw it with `plot(x)` or with `plot = TRUE` in the
call that made it.

## How the functions are named

Every function starts with its subject, except `get_results()`, which takes the tables of any result.

- **`subject()`** runs the analyses of a subject: `authors()`,
  `authorship()`, `keywords()`, `vocabulary()`, `themes()`, `references()`,
  `citations()`, `sources()`, `countries()`, `institutions()`, `field()`,
  `networks()`. `analysis = "core"` (the default), `"all"`, or the name of
  one analysis.
- **`subject_word()`** is one operation with its own arguments:
  `authorship(la, analysis = "survival")` is `authorship_survival(la)`. The
  second word is a verb when the function changes or loads the data
  (`author_clean()`, `keyword_merge()`, `data_read()`) and a noun naming the
  result when it analyses (`keyword_trends()`, `citation_ranking()`).
- **`_descriptives`** is one row per entry; **`_trends`** is year by year
  with tests of trend. `author_` and `keyword_` follow single entries;
  `authorship_`, `vocabulary_` and `field_` the whole.
- **Figures**: `plot = TRUE` draws the default figure of an analysis; the
  `figure_` functions (`figure_bar()`, `figure_bands()`, `figure_lines()` and
  more) choose another. Printing a result names the figures that apply.
- **Tables**: `get_results(x)` is the data frame of a result with one table,
  and a named list of data frames when it has several.
- **`n`** says how many entries a ranking returns, 20 by default; `n = Inf`
  or `n = "all"` gives every one. What is asked for is what the result
  holds, what printing shows and what every figure draws:
  `source_hindex(la, n = 100)` prints 100 rows and `figure_bar()` of it
  draws 100 bars. A subject passes it on: `authors(la, n = 100)`.

```r
la <- data_read("scopus.csv")
topics <- keyword_trends(la, plot = TRUE)
tests <- get_results(topics, analysis = "tests")
community <- authorship(la)
survival <- get_results(community, analysis = "survival")
```

The names of earlier versions work for one more version, with a warning
(`?renamed` lists them).

## Where it comes from

The package grows from the scientometric work of its authors: the methodology for mapping a scientific
field and the studies that applied it, and their work on network analysis.

| Work | What it is |
|---|---|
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

```r
# install.packages("remotes")
remotes::install_github("mohsaqr/scientometrics", dependencies = TRUE)
```

`bibnets` is also on R-universe:

```r
install.packages("bibnets", repos = c("https://mohsaqr.r-universe.dev", "https://cloud.r-project.org"))
```

R 4.4 or later is required.

## A short example

A bibliography is a data frame with one row per paper. Columns have plain
names (`authors`, `year`, `journal`, `keywords`, `cited_by_count`,
`references`, ...); several values of one paper share a cell, separated by
`;`. The tags of a `bibliometrix` data frame (`AU`, `PY`, `SO`, ...) work as
well.

```r
library(scientometrics)

papers <- data.frame(
  authors = c("Saqr M.; Lopez-Pernas S.", "Lopez-Pernas S.; Saqr M.; Apiola M.", "Apiola M.",
              "Kim J.; Lee A.", "Saqr M.", "Lee A.; Kim J.; Saqr M."),
  title = c("Temporal networks of learning", "Mapping computing education research",
            "Teaching programming", "Learning analytics dashboards",
            "Transition network analysis", "Process mining of learning"),
  year = c(2019, 2020, 2020, 2021, 2022, 2023),
  journal = c("Computers & Education", "Computers & Education", "ACM TOCE", "ACM TOCE",
              "Computers & Education", "Learning and Instruction"),
  keywords = c("learning analytics; networks", "scientometrics; computing education", "programming",
               "learning analytics; dashboards", "networks; learning analytics",
               "process mining; learning analytics"),
  cited_by_count = c(40, 25, 3, 12, 8, 2)
)

keyword_descriptives(papers)
#> Top keywords: 7 of 7, 11 appearances in 6 papers
#>  rank                name papers percent_papers percent_total
#>     1  learning analytics      4          66.67        36.364
#>     2            networks      2          33.33        18.182
#>     3 computing education      1          16.67         9.091
#>     3          dashboards      1          16.67         9.091
#>     3      process mining      1          16.67         9.091
#>     3         programming      1          16.67         9.091
#>     3      scientometrics      1          16.67         9.091
#>  cumulative_percent
#>               36.36
#>               54.55
#>               63.64
#>               72.73
#>               81.82
#>               90.91
#>              100.00

authorship_collaboration(papers)            # authors per paper, multi-authored share, by year
author_hindex(papers) # h, g and m indices of each author
team_impact(papers)              # share of team papers and their relative impact

keywords <- keyword_descriptives(papers)
keywords$frequencies             # the table itself
plot(keywords)                   # a ggplot, sized for print
```

With a real export the first steps are:

```r
papers <- data_read("scopus.csv")   # Scopus CSV or BibTeX; other databases through bibnets
papers <- data_clean(papers)        # duplicates, countries, authors, keywords, institutions
everything <- data_descriptives(papers)      # every description at once
figure_save(everything, "figures")
```

## The verbs

| Family | Verbs |
|---|---|
| Reading and shaping | `data_read()`, `data_bibnets()`, `data_tidy()`, `data_bibliometrix()`, `data_merge()`, `data_long()`, `data_wide()`, `data_filter()`, `data_completeness()` |
| Duplicates | `data_duplicates()`, `data_deduplicate()` |
| Cleaning | `data_clean()`, `author_clean()`, `keyword_clean()`, `institution_clean()`, `reference_clean()`, `data_replace()`, `institution_list()`, `reference_list()` |
| Adding fields | `country_extract()`, `keyword_extract()`, `gender_infer()` |
| Keyword review | `review_suggest()`, `review_ai()`, `review_write()`, `review_read()`; keys with `key_set()`, `key_get()`, `key_list()`, `key_remove()` |
| Describing | `data_descriptives()`, `keyword_descriptives()`, `keyword_descriptives()`, `keyword_thresholds()`, `keyword_concentration()`, `keyword_distribution()`, `keyword_trends()`, `field_growth()`, `authorship_collaboration()`, `country_collaboration()`, `citation_ranking()`, `author_hindex()`, `author_dominance()`, `authorship_lotka()`, `source_bradford()`, `keyword_combinations()`, `keyword_cooccurrence()`, `field_lifecycle()`, `keyword_timing()` |
| Authors | `author_positions()`, `authorship_order()`, `authorship_turnover()`, `authorship_joiners()`, `authorship_survival()`, `gender_authorship()`, `author_production()`, `gender_homophily()`, `team_impact()` |
| Citation impact | `citation_normalised()`, `citation_percentiles()`, `citation_disruption()`, `paper_novelty()` |
| Cited references | `reference_ranking()`, `reference_years()`, `reference_periods()`, `reference_extract()`, `reference_age()`, `reference_turnover()`, `reference_survival()`, `reference_trajectories()`, `reference_concentration()`, `reference_bursts()`, `reference_match()`, `citation_local()`, `citation_historiograph()` |
| Structure and networks | `network_of()`, `network_measures()`, `figure_network()`, `figure_map()`, `theme_structure()`, `theme_map()`, `theme_evolution()`, `three_fields()`, `network_coupling()` |
| Results and output | `get_results()`, `figure_save()`, `result_format()` |

Each help page states the method, cites its source and lists the choices
that change the values.

## Citation

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: a concise
introduction and a detailed methodology for mapping the scientific field of
computing education research. In *Past, Present and Future of Computing
Education Research*. Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

## License

MIT, Sonsoles López-Pernas and Mohammed Saqr.
