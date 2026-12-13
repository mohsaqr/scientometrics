# Package index

## Overview

- [`scientometrics`](https://pak.dynasite.org/scientometrics/reference/scientometrics-package.md)
  [`scientometrics-package`](https://pak.dynasite.org/scientometrics/reference/scientometrics-package.md)
  : scientometrics: Bibliometric Analysis for Science of Science

## Subjects

The name of a subject alone runs its analyses: `authors(data)`,
`authorship(data)`, `keywords(data)`. Each page lists the analyses of
the subject and the function of each.

- [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md)
  : authors(): the analyses of the individual authors of a field
- [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
  : authorship(): the analyses of the way a field authors its papers
- [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
  : keywords(): the analyses of the individual keywords of a field
- [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md)
  : vocabulary(): the analyses of the keywords of a field as a whole
- [`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md)
  : themes(): the analyses of the themes of a field
- [`references()`](https://pak.dynasite.org/scientometrics/reference/references.md)
  : references(): the analyses of the cited references of a field, its
  knowledge base
- [`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md)
  : citations(): the analyses of the citations the papers of a field
  receive
- [`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md)
  : sources(): the analyses of the journals and proceedings of a field
- [`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md)
  : countries(): the analyses of the countries of a field
- [`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md)
  : institutions(): the analyses of the institutions of a field
- [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
  : field(): the analyses of a field as a whole
- [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
  : Construct and measure a bibliometric network
- [`print(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`as.data.frame(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`summary(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`plot(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`knit_print(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  : Compare analyses between groups of papers

## Data

Read, clean, filter and reshape a bibliography.

- [`data_bibnets()`](https://pak.dynasite.org/scientometrics/reference/data_bibnets.md)
  : Turn a bibliography read by bibnets into the tidy bibliography of
  this package
- [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
  : Run the safe cleaning steps of a bibliography in one call
- [`data_completeness()`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md)
  : Count how complete each field of a bibliography is
- [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
  : Remove the records that repeat, by named rules
- [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`as.data.frame(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`summary(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`print(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`plot(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  : Compute all descriptive tables of a corpus
- [`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
  : List the records that may be one paper twice
- [`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)
  : Keep or leave out the papers of some years
- [`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)
  : List the bibliographic exports that can be read
- [`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
  [`data_wide()`](https://pak.dynasite.org/scientometrics/reference/data_long.md)
  : Split a field of several values into one row per value, and join it
  back
- [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md)
  : Stack the exports of several databases or searches into one
  bibliography
- [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  : Read bibliographic exports into one tidy bibliography
- [`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
  : Replace the values of a column by a table of old and new values
- [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
  : Subset a bibliography: by years, by words, by the terms of gender
- [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  [`data_bibliometrix()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  : Give a bibliography plain column names and an id for every paper
- [`computational_thinking`](https://pak.dynasite.org/scientometrics/reference/computational_thinking.md)
  : Computational thinking in the venues of computing education research
- [`gendernordics`](https://pak.dynasite.org/scientometrics/reference/gendernordics.md)
  : Gender equality in the research of the Nordic countries
- [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`key_get()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`key_list()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`key_remove()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`print(`*`<scientometrics_key>`*`)`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`format(`*`<scientometrics_key>`*`)`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  : Store, find, list and remove the API keys of web services

## Field

The corpus as a whole and its development.

- [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md)
  : Estimate the growth rate and doubling time of a field
- [`field_lifecycle()`](https://pak.dynasite.org/scientometrics/reference/field_lifecycle.md)
  : Fit a logistic life cycle to the annual number of papers
- [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md)
  : Test trends in the annual indicators of a research field
- [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`author_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`source_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`institution_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`type_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  : Describe a corpus and the entries of its fields
- [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`author_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`source_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`country_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`institution_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`type_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  : Test monotonic trends in the prevalence of keywords, authors,
  sources, countries and institutions

## Authors and authorship

`author_` functions describe single authors; `authorship_` functions
describe the community.

- [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  : Give each author one written name
- [`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md)
  : Estimate the dominance factor of authors
- [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
  [`source_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
  : Compute the h-index and related indices of authors and sources
- [`author_mobility()`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)
  : Classify the international and institutional mobility of authors
- [`author_positions()`](https://pak.dynasite.org/scientometrics/reference/author_positions.md)
  : Estimate byline positions and authorship credit
- [`author_production()`](https://pak.dynasite.org/scientometrics/reference/author_production.md)
  : Describe the production of authors over time
- [`keyword_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`author_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`country_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`institution_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  : Count the combinations of the most frequent entries of a field
- [`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`author_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`source_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`country_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`institution_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`type_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  : Measure the concentration of papers among the entries of a field
- [`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`author_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`source_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`country_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`institution_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`type_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  : Cross-tabulate the entries of two fields
- [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`author_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`source_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`institution_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`type_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  : Describe a corpus and the entries of its fields
- [`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`author_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`source_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`country_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`institution_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`type_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`citation_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  : Tabulate the distribution of papers per entry
- [`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`author_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`source_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`country_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`institution_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`type_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  : Count the entries with at least a given number of papers
- [`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`author_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`source_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`country_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`institution_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`type_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  : Summarise the period of use of keywords and other entries
- [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`author_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`source_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`country_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`institution_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`type_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  : Test monotonic trends in the prevalence of keywords, authors,
  sources, countries and institutions
- [`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)
  : Measure co-authorship by year
- [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
  : Estimate newcomers and team freshness by year
- [`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md)
  : Fit Lotka's law to the number of papers per author
- [`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md)
  : Estimate the prevalence of alphabetical author order
- [`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
  : Estimate the survival of author cohorts
- [`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
  : Test trends in the author community of a research field
- [`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md)
  : Classify the annual turnover of authors
- [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
  : Estimate the share of women among authorships
- [`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)
  : Describe women and men among authors and lead authors
- [`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md)
  : Test gender homophily in co-authorship
- [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  : Infer the gender of authors from given names
- [`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
  : List the terms that mark a paper as about gender
- [`team_impact()`](https://pak.dynasite.org/scientometrics/reference/team_impact.md)
  : Estimate the relative citation impact of teams

## Keywords, vocabulary and themes

- [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  : Give each keyword one written form
- [`keyword_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`author_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`country_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`institution_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  : Count the combinations of the most frequent entries of a field
- [`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`author_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`source_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`country_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`institution_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`type_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  : Measure the concentration of papers among the entries of a field
- [`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`author_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`source_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`country_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`institution_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`type_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  : Cross-tabulate the entries of two fields
- [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`author_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`source_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`institution_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`type_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  : Describe a corpus and the entries of its fields
- [`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`author_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`source_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`country_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`institution_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`type_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`citation_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  : Tabulate the distribution of papers per entry
- [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md)
  : Read keywords out of the abstracts
- [`keyword_merge()`](https://pak.dynasite.org/scientometrics/reference/keyword_merge.md)
  : Apply a checked sheet of keyword names
- [`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`author_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`source_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`country_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`institution_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`type_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  : Count the entries with at least a given number of papers
- [`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`author_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`source_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`country_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`institution_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`type_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  : Summarise the period of use of keywords and other entries
- [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`author_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`source_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`country_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`institution_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`type_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  : Test monotonic trends in the prevalence of keywords, authors,
  sources, countries and institutions
- [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
  : Test trends in the keywords of a research field
- [`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md)
  : Measure the continuity of research themes between periods
- [`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
  : Map research themes by Callon centrality and density
- [`theme_structure()`](https://pak.dynasite.org/scientometrics/reference/theme_structure.md)
  : Map the conceptual structure of a field by factorial analysis
- [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  : Ask a language model to judge suggested keyword merges
- [`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md)
  : Read a checked keyword review sheet
- [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
  : Suggest pairs of keywords that may name one concept
- [`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
  : Write suggested keyword merges to a sheet for a person to check

## Sources, countries, institutions and document types

- [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
  [`source_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md)
  : Compute the h-index and related indices of authors and sources
- [`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`author_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`source_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`country_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`institution_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  [`type_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md)
  : Measure the concentration of papers among the entries of a field
- [`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`author_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`source_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`country_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`institution_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  [`type_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md)
  : Cross-tabulate the entries of two fields
- [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`author_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`source_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`country_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`institution_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`type_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  [`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
  : Describe a corpus and the entries of its fields
- [`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`author_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`source_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`country_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`institution_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`type_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`citation_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  : Tabulate the distribution of papers per entry
- [`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`author_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`source_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`country_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`institution_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  [`type_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md)
  : Count the entries with at least a given number of papers
- [`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`author_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`source_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`country_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`institution_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  [`type_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md)
  : Summarise the period of use of keywords and other entries
- [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`author_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`source_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`country_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`institution_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`type_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  [`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  : Test monotonic trends in the prevalence of keywords, authors,
  sources, countries and institutions
- [`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md)
  : Fit Bradford's law to the papers per source
- [`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
  : Measure international collaboration by country
- [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
  : Read the country of each author from the addresses
- [`keyword_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`author_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`country_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  [`institution_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md)
  : Count the combinations of the most frequent entries of a field
- [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
  : Read the institutions of each paper from its addresses and give each
  one name
- [`institution_list()`](https://pak.dynasite.org/scientometrics/reference/institution_list.md)
  : List what each address became when its institution was read
- [`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md)
  : Apply a checked sheet of institution names

## References and citations

- [`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md)
  : Measure the age of cited references
- [`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md)
  : Detect citation bursts of cited works
- [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  : Give each cited work one written form
- [`reference_concentration()`](https://pak.dynasite.org/scientometrics/reference/reference_concentration.md)
  : Measure the concentration of citations over cited works
- [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  : Extract the cited references of a bibliography
- [`reference_list()`](https://pak.dynasite.org/scientometrics/reference/reference_list.md)
  : List the cited references of a bibliography with the papers citing
  each
- [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md)
  : Match cited references to the papers of a corpus
- [`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md)
  : Detect persistent historical roots by citing period
- [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md)
  : Rank cited works, cited authors and cited sources
- [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  : Read the cited references of export files
- [`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md)
  : Write the references of OpenAlex data as references
- [`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md)
  : Estimate the survival of cited works
- [`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md)
  : Classify the citation trajectories of cited works
- [`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md)
  : Measure the turnover of cited works
- [`reference_years()`](https://pak.dynasite.org/scientometrics/reference/reference_years.md)
  : Detect the historical roots of a field (RPYS)
- [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md)
  : Estimate the disruption index of papers
- [`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md)
  : Construct the historiograph of a field
- [`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md)
  : Estimate local citation scores of papers and authors
- [`citation_normalised()`](https://pak.dynasite.org/scientometrics/reference/citation_normalised.md)
  : Normalise citations by publication year within the corpus
- [`citation_percentiles()`](https://pak.dynasite.org/scientometrics/reference/citation_percentiles.md)
  : Estimate citation percentiles and top-cited shares
- [`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)
  : Rank papers by citations
- [`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`author_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`source_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`country_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`institution_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`type_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  [`citation_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md)
  : Tabulate the distribution of papers per entry
- [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md)
  : Estimate the combinatorial novelty of papers

## Networks

- [`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md)
  : Map clusters of coupled documents by centrality and impact
- [`network_measures()`](https://pak.dynasite.org/scientometrics/reference/network_measures.md)
  : Measure the structure, centrality and communities of a network
- [`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
  : Construct a bibliometric network
- [`three_fields()`](https://pak.dynasite.org/scientometrics/reference/three_fields.md)
  : Count the links between the leading entries of three fields

## Figures

- [`plot_alluvial()`](https://pak.dynasite.org/scientometrics/reference/plot_alluvial.md)
  : Draw the flows between the layers of a network as an alluvial
  diagram
- [`plot_bands()`](https://pak.dynasite.org/scientometrics/reference/plot_bands.md)
  : Draw entries over time as bands of marks, one mark per paper
- [`plot_bar()`](https://pak.dynasite.org/scientometrics/reference/plot_bar.md)
  [`plot_treemap()`](https://pak.dynasite.org/scientometrics/reference/plot_bar.md)
  [`plot_marimekko()`](https://pak.dynasite.org/scientometrics/reference/plot_bar.md)
  [`plot_waffle()`](https://pak.dynasite.org/scientometrics/reference/plot_bar.md)
  : Draw a ranking of entries as bars, a treemap, a marimekko, a waffle
  or alluvials
- [`plot_lines()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_highlight()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_panels()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_bubble()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_index()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_distribution()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_citations()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_matrix()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_heatmap()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_stacked()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_contrast()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  [`plot_rose()`](https://pak.dynasite.org/scientometrics/reference/plot_lines.md)
  : Draw a result as one kind of figure
- [`plot_map()`](https://pak.dynasite.org/scientometrics/reference/plot_map.md)
  : Draw the countries of a corpus on a world map, with their
  collaboration links
- [`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)
  : Draw a network of authors, keywords, countries, institutions or
  sources
- [`plot_save()`](https://pak.dynasite.org/scientometrics/reference/plot_save.md)
  : Write figures to files sized for a printed page

## Results

Take the tables of a result, format them and print them.

- [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
  : Take the tables of a result as data frames
- [`result_format()`](https://pak.dynasite.org/scientometrics/reference/result_format.md)
  : Format the main table of a result for a manuscript
- [`head(`*`<scientometrics_result>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  [`tail(`*`<scientometrics_result>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  [`as.data.frame(`*`<scientometrics_result>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  [`print(`*`<scientometrics_result>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  [`summary(`*`<scientometrics_result>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  [`plot(`*`<scientometrics_result>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  [`as.data.frame(`*`<scientometrics_bundle>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  [`plot(`*`<scientometrics_bundle>`*`)`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md)
  : Print, summarise, draw and take the tables of a result
- [`print(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`as.data.frame(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`summary(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`plot(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  [`knit_print(`*`<scientometrics_comparison>`*`)`](https://pak.dynasite.org/scientometrics/reference/compare.md)
  : Compare analyses between groups of papers
- [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`as.data.frame(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`summary(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`print(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  [`plot(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  : Compute all descriptive tables of a corpus
- [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`key_get()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`key_list()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`key_remove()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`print(`*`<scientometrics_key>`*`)`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  [`format(`*`<scientometrics_key>`*`)`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  : Store, find, list and remove the API keys of web services
- [`knit_print(`*`<scientometrics_result>`*`)`](https://pak.dynasite.org/scientometrics/reference/knit_print.md)
  [`knit_print(`*`<scientometrics_table>`*`)`](https://pak.dynasite.org/scientometrics/reference/knit_print.md)
  [`knit_print(`*`<scientometrics_table_list>`*`)`](https://pak.dynasite.org/scientometrics/reference/knit_print.md)
  [`knit_print(`*`<scientometrics_analysis>`*`)`](https://pak.dynasite.org/scientometrics/reference/knit_print.md)
  : Show a result as HTML tables in a Quarto or R Markdown document
