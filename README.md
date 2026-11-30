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

Every verb returns a `scientometrics_result`: a list of plain data frames,
the main table first. Print it, reach a table by name (`x$frequencies`) or
take all of them with `get_results(x)`, and draw it with `plot(x)`.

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

frequencies(papers, what = "keywords")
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

collaboration(papers)            # authors per paper, multi-authored share, by year
hindex(papers, what = "authors") # h, g and m indices of each author
team_impact(papers)              # share of team papers and their relative impact

keywords <- frequencies(papers, what = "keywords")
keywords$frequencies             # the table itself
plot(keywords)                   # a ggplot, sized for print
```

With a real export the first steps are:

```r
papers <- read_data("scopus.csv")   # Scopus CSV or BibTeX; other databases through bibnets
papers <- clean_data(papers)        # duplicates, countries, authors, keywords, institutions
everything <- analysis(papers)      # every description at once
save_figures(everything, "figures")
```

## The verbs

| Family | Verbs |
|---|---|
| Reading and shaping | `read_data()`, `from_bibnets()`, `as_tidy()`, `as_bibliometrix()`, `stack_sources()`, `to_long()`, `to_wide()`, `filter_years()`, `completeness()` |
| Duplicates | `duplicates()`, `remove_duplicates()` |
| Cleaning | `clean_data()`, `clean_authors()`, `clean_keywords()`, `clean_institutions()`, `clean_references()`, `replace_data()`, `list_institutions()`, `list_references()` |
| Adding fields | `extract_countries()`, `extract_keywords()`, `infer_gender()` |
| Keyword review | `suggest_merges()`, `ask_ai()`, `review_sheet()`, `review_report()`; keys with `set_key()`, `get_key()`, `keys()`, `remove_key()` |
| Describing | `analysis()`, `describe()`, `frequencies()`, `thresholds()`, `concentration()`, `distribution()`, `trends()`, `growth()`, `collaboration()`, `countries()`, `cited()`, `hindex()`, `dominance_factor()`, `fit_lotka()`, `fit_bradford()`, `combinations()`, `cooccurrence()`, `life_cycle()`, `trend_topics()` |
| Authors | `author_positions()`, `author_order()`, `author_turnover()`, `author_joiners()`, `author_survival()`, `author_gender()`, `author_production()`, `gender_homophily()`, `team_impact()` |
| Citation impact | `normalized_citations()`, `citation_percentiles()`, `disruption_index()`, `novelty_index()` |
| Cited references | `cited_references()`, `reference_years()`, `reference_years_by_period()`, `reference_table()`, `reference_age()`, `reference_turnover()`, `reference_survival()`, `reference_trajectories()`, `reference_concentration()`, `reference_bursts()`, `match_references()`, `local_citations_of()`, `historiograph_of()` |
| Structure and networks | `network_of()`, `network_measures()`, `plot_network()`, `plot_map()`, `conceptual_structure()`, `thematic_map()`, `thematic_evolution()`, `three_fields()`, `coupling_map()` |
| Results and output | `get_results()`, `save_figures()`, `export_table()` |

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
