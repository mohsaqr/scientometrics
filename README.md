# scientometrics

Bibliometric analysis for science of science, in R.

```r
install.packages("scientometrics")
```

<img src="man/figures/pipeline.svg" alt="Import reads the exports of nine databases; cleaning gives one written form to each name; analysis runs a subject and returns its tables and figures." width="100%">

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

## Databases

`data_read()` detects the format of each file. The exports that carry the cited
references are the ones citation analysis can be run on.

| Database | Exports read | With cited references |
|---|---|---|
| Scopus | CSV, BibTeX, RIS | all |
| Web of Science | plain text, tab delimited, Excel, BibTeX, RIS | plain text, tab delimited, BibTeX |
| Dimensions | CSV, Excel | all |
| Lens | CSV, RIS, BibTeX | CSV |
| OpenAlex | CSV, JSON | all |
| PubMed | MEDLINE/.nbib, XML | XML |
| Cochrane Library | plain text | none |
| Crossref | JSON | all |
| Any other | BibTeX, RIS, named columns | all |

`data_formats()` gives the table, one row per format, with the field each
reads the references from.

Tutorial: <https://pak.dynasite.org/scientometrics/articles/index.html>
