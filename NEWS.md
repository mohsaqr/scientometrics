# scientometrics 0.8.2

* `citation_historiograph()` draws the papers of the data by default:
  `outside` is `FALSE`, since the works outside them need a bibnets that
  reads them, which no released version does. `outside = TRUE` asks for
  them and says so where it cannot. The default call worked nowhere before.
* `theme_map()` and `theme_evolution()` take `pagerank`: `"cluster"` reads
  the PageRank of a keyword within its own theme, where `"network"`, the
  default, reads it over the whole co-occurrence network. It decides the
  theme a paper is assigned to, and in `theme_evolution()` how a lineage is
  weighed: the share of the source theme's PageRank its shared keywords
  carry, which runs one way, where the default keeps the shared occurrences
  over the smaller theme. With `cluster_on = "weight"` it is the method of
  Aria, D'Aniello, Misuraca and Spano (2026), which the help pages now cite
  beside Callon et al. (1991) and Cobo et al. (2011). The words of a map
  carry their `pagerank_in_theme`. Nothing changes for a caller who does not
  ask for it.
* A result that has one figure says so when `plot` asks for a kind of
  figure, in place of the refusal of a `keyword_trends()` result it was
  taken for: `field_growth()`, `field_lifecycle()`, `field_trends()`,
  `author_hindex()`, `team_impact()` and `authorship()` among them. The
  help of those functions no longer offers a type of figure they have not.
* `author_clean(include = "ids", ids = )` reads a bibliography of
  `data_read()`, which holds the Scopus EID as `source_id`; it asked for a
  column `eid` that such a bibliography never has.
* `institution_clean()` and `reference_clean()` name what their columns
  hold when one is not text, in place of "keyword column(s)", and name the
  column as it was given (`addresses (C1)`). `reference_clean()` now
  refuses a column of numbers, as the other cleaners do.
* The `replace` of the cleaners names `.xls` among the files it reads, as
  it has read them all along.
* An argument of none of the analyses is refused by name when one analysis
  is asked for, as it already was for several.
* The help of `data_read()` says that `drop` and `keep` refuse a name that
  is no column of the files, which is what they do; and the help of `n`
  says that 20 rows is the fewest printed of a long table.
* `get_results()` now defaults to `type = "main"`. A single analysis
  returns its main data frame. Use `type = "all"` for the previous
  output or `type = "detailed"` for supplementary tables only.
* Field, authorship and vocabulary trends now return a seven-column
  summary by default. Use `get_results(x, table = "status")` for the
  full statistics.
* Use `burn_in` to reserve early years for historical comparisons. Supply
  a number of years, a fraction, a percentage such as `"10%"`, or `"mid"`.
* `field_patterns()` identifies recurring movements and possible changes
  of regime. New field analyses cover growth periods, sensitivity, shares,
  workforce, cohesion, uptake, integration and exchange.
* Use `combined = FALSE` to separate plots or split tables by section.
* The new Field trends vignette demonstrates trend estimation and sensitivity
  to the reporting window. Three companion vignettes and the anonymised
  `learning_analytics` dataset are included.

# scientometrics 0.8.1

First release on CRAN.

* Import and cleaning: `data_read()`, `reference_read()`, `data_merge()`,
  `data_subset()`, `data_clean()`, `author_clean()`, `keyword_clean()`,
  `institution_clean()`, `reference_clean()`, `keyword_merge()`,
  `institution_merge()`. `data_read()` keeps every field of an export; `drop`
  leaves out the columns named, `keep` keeps only those, and `drop_empty` those a given share
  of which is empty (such as `0.9`), never `id`, `title`, `authors`,
  `abstract`, `year` or `doi`.
* Overview: `data_descriptives()`, with `get_results()` for its tables.
* Field: `field()`, `field_trends()`, `field_growth()`, `field_lifecycle()`.
* Authors and mobility: `authors()`, `authorship()`, `author_hindex()`,
  `team_impact()`, `author_mobility()`.
* Gender: `gender_infer()`, `gender_authorship()`, `gender_homophily()`.
* Topics: `keywords()`, `vocabulary()`, `themes()`.
* Sources and places: `sources()`, `countries()`, `institutions()`.
* Citations and references: `citations()`, `citation_disruption()`,
  `paper_novelty()`, `references()`, `reference_years()`, `reference_bursts()`.
* Networks: `networks()`, `network_coupling()`, `plot_network()`.
* Comparison of groups: the `compare` argument of every subject.
* Verbs that can take long on a large corpus take `verbose` and report their
  progress.
* Verbs that draw random numbers (bootstrap, permutation, simulation,
  community detection) take `seed`, `NULL` by default: the random numbers of
  the session, so `set.seed()` before a call reproduces it.
