# scientometrics 0.1.3

* In a Quarto or R Markdown document every result is shown as tables, one per data frame (`knit_print()`);
  the console keeps the text views.
* `plot_bar()`, `plot_treemap()`, `plot_marimekko()`, `plot_waffle()` and `plot_alluvials()`: one verb per
  figure of a ranking; `plot(x, type = )` still works. Treemap, marimekko and waffle draw a ranking by period
  as a panel per period, with the entries most frequent overall in fixed colours and numbered.
* Periods made with `every =` are named by the years of the data they hold.
* Figures: acronyms keep their capitals (DOI, MOOCs), long names wrap, the growth figure names its fitted line,
  the country ranking says how papers are counted.

# scientometrics 0.1.2

* `read_data()` reads every export of the main databases with all their fields: Scopus (CSV, BibTeX, RIS),
  Web of Science (plain text, tab-delimited, Excel, BibTeX, RIS), Dimensions (CSV, Excel), Lens (CSV, RIS,
  BibTeX), OpenAlex (CSV, JSON), PubMed (MEDLINE, XML), ERIC, Cochrane and Crossref. `read_formats()` lists them.
  Web of Science references are parsed (author, year, volume, page, DOI) and matched without titles.
* The 14 experimental verbs were reviewed against their sources and independent oracles, fixed, and documented.
* Readable output: one line per step with shares; `growth()` prints in words; `describe()` counts countries of all
  authors once each and labels its means; `remove_duplicates(output = "data")` returns the papers.
* Fixed: authors with a generational suffix (Jr., Sr., III) lost their country.

# scientometrics 0.1.1

First version.

## Experimental

These are under review; their arguments, columns and results may change:
`reference_table()`, `reference_age()`, `reference_turnover()`,
`reference_survival()`, `reference_trajectories()`,
`reference_concentration()`, `reference_bursts()`,
`reference_years_by_period()`, `cited_references()`, `disruption_index()`,
`novelty_index()`, `citation_percentiles()`, `gender_homophily()` and
`team_impact()`. Each help page says so under "Status".

## Reading and cleaning

* `read_data()` reads Scopus CSV and BibTeX exports with the package's own
  readers (every field kept) and other databases through
  `bibnets::read_biblio()` and `from_bibnets()`. The 2025 Scopus CSV form,
  which separates the authors inside a reference with `;`, is repaired at
  reading.
* `clean_data()` runs the conservative cleaning steps in order and reports
  each: duplicates removed in passes (`remove_duplicates()`), countries,
  authors, keywords and institutions (`clean_authors()`, `clean_keywords()`,
  `clean_institutions()`, `clean_references()`). Every cleaner keeps the
  original column and writes what it did not decide to a sheet;
  `replace_data()` applies the answers.
* `infer_gender()`, `extract_countries()` and `extract_keywords()` add
  fields.

## Describing

* The counts of `bibliometrix` reproduced exactly: `frequencies()`,
  `concentration()`, `fit_lotka()`, `fit_bradford()`, `hindex()`,
  `growth()`, `collaboration()`, `trends()`, `trend_topics()` and more;
  `analysis()` runs them all.
* Authors: `author_positions()` (FLAE normalised counting by default),
  `author_order()`, `author_turnover()`, `author_joiners()`,
  `author_survival()`, `author_gender()`, `author_production()`.
* Citation impact: `normalized_citations()`, `citation_percentiles()`
  (percentile ranks, top 10% and 1% with ties shared, characteristic scores
  and scales), `disruption_index()` (CD and its variants),
  `novelty_index()` (commonness), `team_impact()` (team share and relative
  team impact), `gender_homophily()` (Holman and Morandin's alpha against
  shuffles).
* Cited references: `reference_table()` reads them once for
  `reference_age()`, `reference_turnover()`, `reference_survival()`,
  `reference_trajectories()` (beauty coefficient, CRExplorer types),
  `reference_concentration()`, `reference_bursts()` (Kleinberg's two-state
  model) and `reference_years_by_period()` (multi-RPYS).
* Structure: `network_of()` (networks in bibnets' grammar),
  `network_measures()`, `conceptual_structure()`, `thematic_map()`,
  `thematic_evolution()`, `three_fields()`, `coupling_map()`.

## Results

* Every verb returns a `scientometrics_result`, a list of data frames with
  the main table first, reached by name or with `get_results()`; `plot()`
  draws its figure in the Okabe-Ito palette, without titles;
  `save_figures()` writes figures sized for print.
