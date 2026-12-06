# The earlier names of the functions

From version 0.1.7 every function is named by its subject first:
`subject()` runs the analyses of a subject and `subject_word()` is one
operation. The earlier names below still work in this version, with a
warning of class `scientometrics_renamed` once in a session, and go in
the next.

|  |  |
|----|----|
| Earlier | Now |
| `read_data()`, `read_formats()` | [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md), [`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md) |
| `clean_data()`, `stack_sources()` | [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md), [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md) |
| `filter_years()`, `replace_data()` | [`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md), [`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md) |
| `data_search()` (to 0.4.2) | [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md) |
| `duplicates()`, `remove_duplicates()` | [`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md), [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md) |
| `as_tidy()`, `as_bibliometrix()`, `from_bibnets()` | [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md), [`data_bibliometrix()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md), [`data_bibnets()`](https://pak.dynasite.org/scientometrics/reference/data_bibnets.md) |
| `to_long()`, `to_wide()` | [`data_long()`](https://pak.dynasite.org/scientometrics/reference/data_long.md), [`data_wide()`](https://pak.dynasite.org/scientometrics/reference/data_long.md) |
| `completeness()`, `analysis()` | [`data_completeness()`](https://pak.dynasite.org/scientometrics/reference/data_completeness.md), [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md) |
| `describe()`, `frequencies()` | [`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md) and the like; [`field_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md) |
| `trends()` | [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md) and the like; [`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md) |
| `distribution()`, `concentration()`, `thresholds()` | [`keyword_distribution()`](https://pak.dynasite.org/scientometrics/reference/keyword_distribution.md), [`keyword_concentration()`](https://pak.dynasite.org/scientometrics/reference/keyword_concentration.md), [`keyword_thresholds()`](https://pak.dynasite.org/scientometrics/reference/keyword_thresholds.md) and the like |
| `combinations()`, `cooccurrence()`, `trend_topics()` | [`keyword_combinations()`](https://pak.dynasite.org/scientometrics/reference/keyword_combinations.md), [`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md), [`keyword_timing()`](https://pak.dynasite.org/scientometrics/reference/keyword_timing.md) and the like |
| `hindex()` | [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md), [`source_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md) |
| `clean_authors()`, `dominance_factor()` | [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md), [`author_dominance()`](https://pak.dynasite.org/scientometrics/reference/author_dominance.md) |
| `author_status()`, `collaboration()`, `fit_lotka()` | [`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md), [`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md), [`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md) |
| `author_turnover()`, `author_survival()`, `author_joiners()`, `author_order()` | [`authorship_turnover()`](https://pak.dynasite.org/scientometrics/reference/authorship_turnover.md), [`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md), [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md), [`authorship_order()`](https://pak.dynasite.org/scientometrics/reference/authorship_order.md) |
| `infer_gender()`, `author_gender()` | [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md), [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md) |
| `clean_keywords()`, `extract_keywords()`, `keywords_merge()` | [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md), [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md), [`keyword_merge()`](https://pak.dynasite.org/scientometrics/reference/keyword_merge.md) |
| `keyword_status()` | [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md) |
| `thematic_map()`, `thematic_evolution()`, `conceptual_structure()` | [`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md), [`theme_evolution()`](https://pak.dynasite.org/scientometrics/reference/theme_evolution.md), [`theme_structure()`](https://pak.dynasite.org/scientometrics/reference/theme_structure.md) |
| `suggest_merges()`, `review_sheet()`, `review_report()`, `ask_ai()` | [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md), [`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md), [`review_read()`](https://pak.dynasite.org/scientometrics/reference/review_read.md), [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md) |
| `clean_references()`, `reference_table()`, `list_references()`, `match_references()` | [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md), [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md), [`reference_list()`](https://pak.dynasite.org/scientometrics/reference/reference_list.md), [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md) |
| `cited_references()`, `reference_years_by_period()` | [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md), [`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md) |
| `cited()`, `normalized_citations()` | [`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md), [`citation_normalised()`](https://pak.dynasite.org/scientometrics/reference/citation_normalised.md) |
| `disruption_index()`, `local_citations_of()`, `historiograph_of()` | [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md), [`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md), [`citation_historiograph()`](https://pak.dynasite.org/scientometrics/reference/citation_historiograph.md) |
| `novelty_index()` | [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md) |
| `fit_bradford()`, `extract_countries()` | [`source_bradford()`](https://pak.dynasite.org/scientometrics/reference/source_bradford.md), [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md) |
| `clean_institutions()`, `institutions_merge()`, `list_institutions()` | [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md), [`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md), [`institution_list()`](https://pak.dynasite.org/scientometrics/reference/institution_list.md) |
| `field_status()`, `growth()`, `life_cycle()` | [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md), [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md), [`field_lifecycle()`](https://pak.dynasite.org/scientometrics/reference/field_lifecycle.md) |
| `coupling_map()`, `analyse_networks()` | [`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md), [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md) |
| `plot_bands()`, `plot_bar()`, `plot_map()`, `plot_network()` | [`figure_bands()`](https://pak.dynasite.org/scientometrics/reference/figure_bands.md), [`figure_bar()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md), [`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md), [`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md) |
| `plot_alluvial()`, [`plot_alluvials()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md), `plot_treemap()`, `plot_marimekko()`, `plot_waffle()` | [`figure_alluvial()`](https://pak.dynasite.org/scientometrics/reference/figure_alluvial.md), [`figure_treemap()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md), [`figure_marimekko()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md), [`figure_waffle()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md) |
| `save_figures()`, `export_table()` | [`figure_save()`](https://pak.dynasite.org/scientometrics/reference/figure_save.md), [`result_format()`](https://pak.dynasite.org/scientometrics/reference/result_format.md) |
| `result_get()` (version 0.1.7 only) | [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md) |
| `get_key()`, `set_key()`, `remove_key()`, `keys()` | [`key_get()`](https://pak.dynasite.org/scientometrics/reference/key_list.md), [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md), [`key_remove()`](https://pak.dynasite.org/scientometrics/reference/key_list.md), [`key_list()`](https://pak.dynasite.org/scientometrics/reference/key_list.md) |

The earlier
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md)
has no alias:
[`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md)
is now the subject that runs the analyses of countries, and what it gave
is
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md).

## Arguments

- ...:

  The arguments of the function under its present name. The earlier
  `what` of a function that had it is still read, as the argument that
  took its place: for `keyword_status()`, `thematic_map()` and
  `thematic_evolution()` it must be `"keywords"` or `"keywords_plus"`.

## Value

What the function under its present name returns.

Raises `scientometrics_bad_input` for an earlier `what` that is not one
of its choices, and for `what` given beside the argument that took its
place.
