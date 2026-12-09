# scientometrics 0.6.4

First CRAN release.

* `institution_merge()` applies the `confirmed` rows of the sheet itself, unless
  marked `no`, so that the merges OpenAlex found when the sheet was written hold
  also with `openalex = FALSE`; a merge of the sheet that is not applied raises
  a warning of class `scientometrics_merge_unapplied`.
* Import and cleaning: `data_read()`, `data_merge()`, `data_subset()`,
  `data_clean()`, `author_clean()`, `keyword_clean()`, `institution_clean()`,
  `reference_clean()`.
* Field: `field()`, `field_trends()`, `field_growth()`, `field_lifecycle()`.
* Authors and mobility: `authors()`, `authorship()`, `author_hindex()`,
  `team_impact()`, `author_mobility()`.
* Gender: `gender_infer()`, `gender_authorship()`, `gender_homophily()`.
* Topics: `keywords()`, `vocabulary()`, `themes()`.
* Sources and places: `sources()`, `countries()`, `institutions()`.
* Citations and references: `citations()`, `citation_disruption()`,
  `paper_novelty()`, `references()`, `reference_years()`, `reference_bursts()`.
* Networks: `networks()`, `network_coupling()`, `plot_network()`.
* Comparison of groups: `compare`.
