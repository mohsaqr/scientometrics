# scientometrics

Bibliometric analysis for science of science, in R.

```r
install.packages("scientometrics")
```

| Subject | Functions |
|---|---|
| Import | `data_read()`, `data_merge()`, `data_subset()` |
| Cleaning | `data_clean()`, `author_clean()`, `keyword_clean()`, `institution_clean()`, `reference_clean()` |
| Field | `field()`, `field_trends()`, `field_growth()`, `field_lifecycle()` |
| Authors | `authors()`, `authorship()`, `author_hindex()`, `team_impact()` |
| Mobility | `author_mobility()` |
| Gender | `gender_infer()`, `gender_authorship()`, `gender_homophily()` |
| Topics | `keywords()`, `vocabulary()`, `themes()` |
| Sources and places | `sources()`, `countries()`, `institutions()` |
| Citations | `citations()`, `citation_disruption()`, `paper_novelty()` |
| Cited works | `references()`, `reference_years()`, `reference_bursts()` |
| Networks | `networks()`, `network_coupling()`, `plot_network()` |
| Comparison | `compare =` in the functions of a subject: gender, Global South and North, country |
| Results | `get_results()`, `plot()`, `plot_save()` |

Tutorial: <https://pak.dynasite.org/scientometrics/articles/index.html>
