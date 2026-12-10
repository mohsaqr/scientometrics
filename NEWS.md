# scientometrics 0.6.7

First CRAN release.

* `keyword_merge()` and `institution_merge()` decide nothing the sheet leaves
  open: a spelling the sheet gives two names (one spelling in two groups) is
  merged only when both end at one name through the rest of the sheet, and
  otherwise keeps its own spelling, named by the warning. The later row no
  longer wins by its place in the sheet. In a `replace` table it still does.
* The warning of class `scientometrics_replace_conflict` names three of the
  contradicting rows, not all of them; all are kept in the warning, as `rows`.
* `data_read()` and `reference_read()` stop between two files only when the
  reading of the next file would not fit in the memory free at that moment.
  They no longer project the memory the first files took onto the files to
  come, which refused corpora exported by year: with `drop = "references"`
  the old files take several times the memory per byte of the recent ones
  (on 142 Scopus files of 20 GB, 38.5 GB foreseen for about 8 GB held).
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
