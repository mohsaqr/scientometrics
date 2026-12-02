# scientometrics 0.2.2

## Searching a bibliography

* `data_search()` keeps the papers that hold given terms in their title, abstract, author keywords or indexed
  keywords, and on request in the source, the authors, the affiliations or the countries (`fields`). `terms` keeps
  the papers with any of them, `all` those with every one, `exclude` leaves out those with any. Terms follow the
  conventions of a Scopus search: a word with its singular and plural, a phrase, `*` and `?`, `{an exact phrase}`,
  `W/n` and `PRE/n`; capitals and accents are overlooked.
* `data_search(data, query = )` runs a search written as in Scopus: `AND`, `OR`, `AND NOT`, brackets, field codes
  such as `TITLE-ABS-KEY()`, `AUTH()` and `SRCTITLE()`, and `PUBYEAR`.

## Authors joined by their identifiers

* `author_clean()` uses the author identifiers of the data whenever it has them and `include` is left at its
  default: the spellings written under one Scopus author ID, or under one ORCID of a Web of Science export, take
  the name most papers use. An ORCID of Web of Science is used only where its family name is in the name of
  exactly one author of the paper. Give `include` without `"ids"` to leave identifiers unused. On real exports
  this joins 1,049 Scopus authors and 181 Web of Science authors written in more than one way.

## Reading the exports: checked against bibliometrix on real exports

Every real export at hand (Web of Science Excel and RIS, Dimensions, Lens, Scopus, OpenAlex, ERIC) was read with
`data_read()` and with `bibliometrix::convert2df()` 5.5.0, field by field. What was read wrongly or not at all is
fixed:

* Letters written twice in UTF-8 (`"LÃ³pez"` for `"López"`, `"studentsâ€™"`), which every database exports in a
  few cells, are written once in every field, and the message counts the cells. On the Dimensions data one author
  became two (`"Sonsoles LA3pez-Pernas"` beside `"Sonsoles Lopez-Pernas"`). The sign U+FFFE, which made
  `toupper()` fail on an OpenAlex abstract, is dropped. A letter written as an HTML numeric code
  (`"Ga&#x0161;evi&#x0107;"`; 741 codes in the OpenAlex export, 62 in Dimensions, 20 in Scopus, 6 in ERIC, 4 in
  Lens) is written as the letter: its `";"` cut ERIC's "Dragan Ga&#x0161;evi&#x0107;" into a name with commas. A
  tab or line end written as a code (`"&#13;"`) is a space.
* A year is a word of four digits: ERIC's `"Article em1881 2020"` was read as 1881, now 2020. A record without a
  year whose `publication_date` states one takes the year of the date.
* ERIC: a role after a name (`"Prinsloo, Paul, Ed."`, `"Anu Gokhale, Editor"`, `"Piet Kommers Ed."`) made
  `authors` read `"Editor Anu Gokhale"` or kept the name as written; the role is left out and the editors are
  listed in the new column `editors`. A generational suffix stays last in any reader (`"Willis, James E., III"`
  is `"James E. Willis III"`). The message no longer speaks of MeSH headings or addresses a file does not have.
* Dimensions references: a source title holding `"|"` shifted every field after it (the year became the second
  half of the title); a cited work known by its publication ID alone, which Dimensions writes with `"|"` between
  its letters, was glued to the reference before it; `"&NA;"` and a volume without a digit (`"Publish Ahead of
  Print"`) were written as volume and page. All four are mended: the references counted now equal the references
  exported in every record, and a reference by publication ID is matched by `reference_match()`. Reading the
  references was the slow step: the seven real Dimensions exports (13,436 records) are read in 6 seconds, not 30.
* OpenAlex: `country` names the countries (`"GB"` is `"United Kingdom"`, as in the other databases), the codes
  are kept in the new column `country_codes`; the new columns `corresponding_authors` and
  `corresponding_institutions` are read from OpenAlex's flags and identifiers. **The values of `country` change**
  for OpenAlex data read before.
* RIS: a group author in `A1` beside the persons in `AU` (Web of Science) was dropped; both are kept. A record
  without `M3` takes the reference type of `TY` in words as its `type` (`"JOUR"` is `"Journal Article"`).
* Lens and Scopus BibTeX: `authors_short` (the names with initials, bibliometrix's AU) is worked out. Scopus
  BibTeX gives `page_start`, `page_end` and `article_number` as the other readers do.
* Web of Science: the reprint address is read whatever its capitals (`"(Corresponding Author)"`) and in the form
  before 2020 (`"(Reprint Author)"`), in the plain text, tab-delimited, Excel and BibTeX exports.
* Several files read together: a message counts the records whose record ID is that of a record of another file
  (the real Web of Science folder held one export saved twice). Nothing is removed.
* Messages name the functions by their present names (`data_read:`, `country_extract:`, `data_merge:`,
  `data_deduplicate:`, `data_completeness:`, `data_bibnets:`, `data_filter:`, `data_replace:`, `data_clean:`),
  not by the names before 0.1.7.

# scientometrics 0.2.1

* Printing a result no longer prints a greeting before the first result of a session.

# scientometrics 0.2.0

The first version on the main branch since 0.1.3. It holds everything of 0.1.4 to 0.1.8, listed below.

# scientometrics 0.1.8

* No function takes `what` any more. `theme_map()`, `theme_evolution()` and `vocabulary_trends()` take
  `plus = TRUE` for Keywords Plus; `citation_normalised()` takes `by`; `figure_network()`, `network_of()` and
  `network_measures()` take `network`; `data_long()` and `data_wide()` take `field`; `data_descriptives()` takes
  `fields`. `as.data.frame()` and `plot()` of a result take `table`, and `summary()` of `data_descriptives()`
  takes `analysis`. A call by an earlier name with `what` still runs.
* The tables of a result are taken with `get_results(x, analysis = , measure = , table = )`, the one name that
  starts with its verb. `result_get()`, its name in 0.1.7, works in this version with a warning.
* Each subject has a help page of its own (`?authors`, `?authorship`, `?keywords` and the others) that lists its
  analyses with the function of each, and its examples draw the figures with `plot = TRUE`.

# scientometrics 0.1.7

## Every function is named by its subject

* The name of a subject alone runs its analyses: `authors()`, `authorship()`, `keywords()`, `vocabulary()`,
  `themes()`, `references()`, `citations()`, `sources()`, `countries()`, `institutions()`, `field()` and
  `networks()`. `analysis = "core"` (the default), `"all"`, or the names of analyses. The result of several
  analyses is a `scientometrics_bundle`; an analysis the data cannot support is left out and named with its reason.
* `subject_word()` is one operation with its own arguments: `authorship(data, analysis = "survival")` is
  `authorship_survival(data)`. The second word is a verb when the function changes or loads the data
  (`author_clean()`, `data_read()`), a noun naming the result when it analyses (`keyword_trends()`).
* The analyses that took the field in `what` exist once per subject and take no `what`: `keyword_descriptives()`,
  `author_trends()`, `source_thresholds()`, `country_cooccurrence()` and the like, for authors, keywords, sources,
  countries, institutions and document types (`type_`). Keywords Plus by `plus = TRUE`.
* `_descriptives` holds what `describe()` gave for a field and the shares and counting of `frequencies()` beside it.
  `field_descriptives()` describes the corpus, `field_production()` is the papers per year,
  `citation_distribution()` the citations per paper.
* Every analysis takes `plot`: `TRUE` draws its default figure, a kind of figure (`"bands"`) draws that one; the
  result is returned either way.
* Every figure is a `figure_` function: `figure_bar()`, `figure_bands()`, `figure_lines()`, `figure_highlight()`,
  `figure_panels()`, `figure_bubble()`, `figure_index()`, `figure_distribution()`, `figure_citations()`,
  `figure_matrix()`, `figure_heatmap()`, `figure_stacked()`, `figure_contrast()`, `figure_rose()`,
  `figure_treemap()`, `figure_marimekko()`, `figure_waffle()`, `figure_map()`, `figure_network()`,
  `figure_alluvial()`, `figure_save()`. Printing a result names the figures that apply to it.
* `result_get(x, analysis = , measure = , table = )` takes the tables of a result (formerly
  `get_results(x, what = , measure = )`).
* The earlier names work in this version with a warning of class `scientometrics_renamed`, once in a session, and
  go in the next: `?renamed` lists them. The earlier `countries()` has no alias, since `countries()` is now the
  subject: what it gave is `country_collaboration()`.
* A printed result no longer points to `x$table`; it points to `result_get()`.

## New figure

* `figure_bands()`: entries over time as bands, one tick or dot per paper, with `marks` (`"ticks"`, `"dots"`,
  `"points"`, `"lines"`), `unit`, `colour`, `background`, `thickness`, `size`, `jitter`, `height`, `diamond`,
  `labels`, `counts`, `colours` and `seed`.

# scientometrics 0.1.5

* `author_status()` gives 12 core indicators by default; `detailed = TRUE` adds the other 21. The new column `set`
  of the status table says which is which (`"core"` or `"detailed"`).
* The author table of `author_status()` gains `active_years` (the years with a paper of the author), names the
  trend of an author's share of the papers `share_change_per_year` (with `share_change_low` and
  `share_change_high`, formerly `slope`, `slope_low`, `slope_high`), and no longer has `first_percent` and
  `last_percent`.

# scientometrics 0.1.4

* `field_status()`, `keyword_status()` and `author_status()` (experimental): yearly indicators of a field, of its
  keywords and of its authors, each from the literature and each tested for a trend (Mann-Kendall, Sen's slope),
  with the raw counts of every year. `plot()` draws them, `measure =` chooses indicators, `combined = FALSE` gives
  one figure per section.
* `analyse_networks()` (experimental) builds every network of the bibnets package from one call (`network`, `type`,
  or `by` for another field) and returns it as a cograph network with its measures: `get_results(x, "measures")`,
  `"nodes"`, `"edges"`, `"properties"` and `"construction"`. The network holds the 50 entries on most papers unless
  `top_n` says otherwise (`Inf` or `"all"` for every entry).
* `plot_network()` also draws a network (one from `analyse_networks()`, edges, a matrix or an igraph graph) with
  `cograph::splot()`; `communities = TRUE` or the name of a method colours the communities, and any argument of
  `splot()` can be given.
* p-values are not adjusted for the number of tests unless asked: `adjust = "none"` is the default of `trends()`,
  `gender_homophily()` and the status verbs. `gender_homophily()` has a `p_adjusted` column only when asked.
* cograph is a suggested package.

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
