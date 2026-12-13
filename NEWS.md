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
