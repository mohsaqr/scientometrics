# Changelog

## scientometrics 0.6.25

First release on CRAN.

- Import and cleaning:
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md),
  [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md),
  [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md),
  [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md),
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
  [`keyword_merge()`](https://pak.dynasite.org/scientometrics/reference/keyword_merge.md),
  [`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md).
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  keeps every field of an export; `drop` and `keep` leave out the
  columns named, and `drop_empty` those a given share of which is empty
  (such as `0.9`), never `id`, `title`, `authors`, `abstract`, `year` or
  `doi`.
- Overview:
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md),
  with
  [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
  for its tables.
- Field:
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
  [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md),
  [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md),
  [`field_lifecycle()`](https://pak.dynasite.org/scientometrics/reference/field_lifecycle.md).
- Authors and mobility:
  [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
  [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md),
  [`team_impact()`](https://pak.dynasite.org/scientometrics/reference/team_impact.md),
  [`author_mobility()`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md).
- Gender:
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md),
  [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md),
  [`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md).
- Topics:
  [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
  [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
  [`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md).
- Sources and places:
  [`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
  [`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
  [`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md).
- Citations and references:
  [`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
  [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md),
  [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md),
  [`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
  [`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md),
  [`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md).
- Networks:
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md),
  [`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md),
  [`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md).
- Comparison of groups: the `compare` argument of every subject.
- Verbs that can take long on a large corpus take `verbose` and report
  their progress.
- Verbs that draw random numbers (bootstrap, permutation, simulation,
  community detection) take `seed`, `NULL` by default: the random
  numbers of the session, so
  [`set.seed()`](https://rdrr.io/r/base/Random.html) before a call
  reproduces it.
