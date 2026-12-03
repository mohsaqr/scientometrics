# scientometrics 0.2.5

## A bibliography in the package

* `computational_thinking` ships with the package: the 760 papers with "computational thinking" in their title or
  abstract published from 2007 to 2026 in the venues dedicated to computing education research, taken from
  OpenAlex, whose data is in the public domain. Every analysis of the package runs on it, so the examples and the
  tutorials need no file of the reader.
* `reference_resolve()` writes the references of OpenAlex data, which are identifiers of the cited works, as
  references with first author, year, source, volume, page and DOI, by looking the works up on OpenAlex. After it
  the analyses of references run on OpenAlex data.
* Reading OpenAlex JSON gives `corresponding_country`, the country of the author flagged as corresponding or of
  the first author who has one, so that `countries()` runs; and the funders, which OpenAlex now writes under
  another name.

## Figures and articles

* `plot()` of the result of a subject, such as `plot(field(data))`, draws the figure of every analysis it holds;
  `plot(x, analysis = "growth")` draws one.
* The tutorial on describing a body of literature is now "Describing a field" and holds the field alone, every
  analysis run as `field(data, analysis = )`. The sources, the keywords and the countries have articles of their
  own, the authors article gains the h-index and the mobility of authors, and the citations article the
  distribution of citations and the most cited papers.

## One `n`, by every route

* `n` is the rows shown everywhere: on screen, in a document, in a table taken with `get_results()` and in the
  list of tables `get_results(x)` gives. A ranking is whole; another table is whole up to `max(50, n)` rows and
  otherwise shows `max(20, n)` with a line saying how to see all of it. Every analysis takes `n`, called by itself
  or through its subject, and a call of several analyses passes `n`, `span`, `remove` and the other shared
  arguments to each analysis that has them.
* The default of `n` is 20 in the trends, the co-occurrences, `author_production()` and the thematic maps.
* **Changed:** in `theme_map()`, `theme_evolution()` and `themes()`, `n` is the rows shown; the number of terms
  admitted to the network is `terms` (default 250). `citation_local()` has `n` and draws the `n` papers it lists.
  In `author_mobility()`, `n` is the mobile authors shown, and the figures draw the moves of those authors.
* `plot()` of several analyses no longer hides a figure that fails: it stops and names the analysis. An analysis
  that has no figure is passed over.

## Corrections after an outside review

* `country_descriptives(counting = "fractional")`, and the other countings, rank and count by the shares asked
  for (they reported the corresponding-author counts); the column `papers_whole` gives the papers behind the
  other measures. An author with two countries is two countries, in the counts and in the networks, and a
  country taken out with `remove` no longer hands its share to the others. `counting` is refused for the fields
  it does not apply to.
* The interval of `*_concentration(boot = )` was biased towards concentration: resampled papers looked like
  repeated entries. It is now built on Simpson's unbiased estimate, for the HHI and the effective number of
  entries, and its coverage was checked by simulation; the entries holding half the papers have no interval, and
  the table says why in `note`.
* `citation_historiograph()`: a paper of the data is one work however it is cited, and does not cite itself; a
  work outside the data is known by its DOI or identifier; `by` and `references` are followed in every path; an
  open end of `cited_span` is no bound; scores do not depend on the years, and works without a year are counted
  and said, not drawn; a request OpenAlex refuses is a warning, never an empty reference list. It takes `plot`.
* `author_mobility()` says how many authors it follows by identifier and how many by name alone (column
  `followed_by`), and `by_name = FALSE` leaves the latter out; a paper whose last identifier is empty is no
  longer lost; the arrowheads of the map do not meet.
* Reading OpenAlex JSON: the corresponding country is that of the flagged author even when that author has no
  name, and the invisible marks of direction are taken out of names.
* `reference_resolve()` reads every page of an answer, asks again for what a short answer left out, and lists
  what OpenAlex does not hold (attribute `not_found`); a work found without author, year or source keeps its
  identifier; a DOI holding ";" or "," is written and read back whole.
* The figure of a distribution says how many observations lie beyond what is drawn. Names written with capitals
  keep them in figures ("ICER", "SRI International"). A year or a seed is never written "2,026". What `print()`
  says beside a status table is said in a document too, and a trend whose correction for serial dependence could
  not be worked out is "not computed", not "not after the correction".

# scientometrics 0.2.4

* `author_mobility()` finds the authors who move between countries (or institutions) by reading the affiliation of
  each author on each paper, year by year, after Robinson-Garcia et al. (2019). A **migrant** is later affiliated
  without any place of the first year; a **traveller** adds a place and keeps one of the first year, directional
  when the first year is one place. The result lists the mobile authors with their origin, destinations and the
  year of the move, and holds the tables `types`, `flows` (from, to, migrants, travellers) and `places`
  (emigrants, immigrants, travellers out and in, net). `authors(data, analysis = "mobility")` runs it, and
  `plot = TRUE` draws the largest flows. Authors are told apart by identifiers when the data has them. `figure_map()` of the
  result, or `plot(x, type = "map")`, draws the flows as arrows on a map of the world, each country shaded by
  its migrants in less its migrants out.

## The laws: correct tests of fit in place of those of bibliometrix

* `authorship_lotka()`: the two tests of fit now measure the Kolmogorov-Smirnov distance between the share of
  authors with k papers or fewer and the share Lotka's law gives, for the inverse-square law and for the law with
  the maximum-likelihood exponent, with p-values by simulation (Clauset et al., 2009; `boot = 1000` sets,
  `seed = 1`). bibliometrix compares two vectors of proportions with a two-sample test, which is not a test of
  the law; its numbers are no longer reproduced, so `ks_beta2_statistic`, `ks_beta2_p_value`,
  `ks_fitted_statistic` and `ks_fitted_p_value` change. `beta` keeps its sign: a proportion that rises with the
  papers gives a negative exponent, which bibliometrix makes positive.
* `source_bradford()`: `max_distance`, the largest gap between the observed and the fitted cumulative share at the
  same rank, takes the place of `ks_statistic` and `ks_p_value`. It is a distance, not a test.
* `networks()`: `diameter` and `mean_distance` are measured with the weights inverted (a sum of 1 / weight along
  the shortest way), as the measures of the nodes that follow paths already were.

## More corrections from the review of 0.2.2

* `data_search(query = )` needs only the fields the query names (a search by `SRCTITLE()` or `PUBYEAR` alone
  runs), and a chain of thousands of `AND` or `OR` is read.
* `sep` is the separator as written in every analysis: `sep = "|"` parts the values at `|` (it was read as a
  pattern in `_trends()`, `_descriptives()` and `author_hindex()`).
* `country_cooccurrence()` runs with the `by = "keywords"` it shows as its default.
* `plot = TRUE` on a result with nothing to draw returns the result, with a warning of class
  `scientometrics_no_figure`.
* An author written twice on a byline is one author in the fractional credit of `citation_normalised()`, so the
  credits of a paper add to one.
* `field_growth()` leaves out and counts a year that is not a whole number, and refuses data with papers in one
  year only; `author_hindex()` gives no m-index to an author whose first paper is after `current_year`.
* The running share (`cumulative_percent`) of `_descriptives()` follows the rows as they are shown.
* Reading: an author written under both `AU` and `A1` of a RIS record is one author; a Scopus year written with
  more beside it (`"2022 Jun"`) is read; an OpenAlex export without authors is read; `country_extract()` keeps a
  country the data states where no address gives one; a code of one digit (`&#9;`) is read.

# scientometrics 0.2.3

## One argument, `n`, says how many entries

What is asked for with `n` is what the result holds, what printing shows and what the figures draw. The
default is 20; every entry is `n = Inf` or `n = "all"`.

* **`n` on every ranking.** Every analysis whose main table has one row per entry (author, keyword, source,
  country, institution, document type, reference or paper) takes `n`, default 20: the first `n` entries in the
  order of the ranking. `n` is a whole number of 1 or more, `Inf` or `"all"`; anything else is refused with a
  `scientometrics_bad_input`. It only cuts the table: totals, shares, zones and fits are still computed over
  every entry.
  * Gained `n`: `source_bradford()` (it returned every source; the zones, the fit and the curve are those of
    every source whatever `n`) and the six `_timing()` functions (`keyword_timing()`, `author_timing()`,
    `source_timing()`, `country_timing()`, `institution_timing()`, `type_timing()`), which return the `n` terms
    with most appearances among those that pass `min_freq`, `n_per_year` and `median_years`, in the order of
    their median years; the table `terms` marks the others `beyond_n`.
  * Default now 20: `author_dominance()` (was 10), `citation_historiograph()` (was 30), `reference_list()` (was
    every reference), `vocabulary_trends()` (the keywords followed in its table `keywords`; was 50).
  * Defaults kept where `n` is the number of entries followed and not the rows returned: the `_trends()`
    functions and `author_production()` follow 10 entries (the table has one row per entry and year, and ten
    lines or panels are what a figure of entries by year reads well with); the `_cooccurrence()` functions follow
    15 entries of each field (a matrix of 15 by 15); the networks keep their own sizes (`networks()` 50,
    `figure_network()` and `figure_map()` 20, `theme_map()` and `theme_evolution()` 250, `network_coupling()`
    500), since a network of 20 entries is not the default any of them was built for.
  * No `n`: the tables with one row per bin, threshold, year or measure (`_distribution()`, `_thresholds()`,
    `_concentration()`, `authorship_lotka()`, growth and tests of trend), and the tables of one row per paper in
    the order of the data, which are indicators to join to the papers and not rankings
    (`citation_percentiles()`, `citation_disruption()`, `citation_local()`, `paper_novelty()`).
* **Printing shows what was asked.** `print()` of a result, and its table in a Quarto or R Markdown document,
  shows every row of a ranking: `source_hindex(data, n = 100)` prints 100 rows (it printed 20). A long table that
  is not a ranking of `n` entries (entries by year, a yearly series, bins) still shows its first 20 rows and the
  line that says how many more there are. `print(x, n = )` still says otherwise.
* **Figures draw what the result holds.** `plot()` and every `figure_` function draw the entries of the result,
  the same set in every kind, and each takes `n` to draw only the first `n` (default `NULL`: all of them).
  Before, bars drew 30 entries at most, a treemap all of them, a marimekko 9 and a waffle 8.
  * `figure_bar()` draws every entry: up to 40 in one column, more in two, three or four columns side by side
    on the same axis, with smaller text. Past 160 entries it draws the first 160, the most whose names can be
    read, and says so in a message; `figure_treemap()` draws all of them.
  * `figure_marimekko()` and `figure_waffle()` give the eight most frequent entries a part each and gather the
    other entries of the result as one part, "Other", named with how many they are; the shares are of all the
    entries of the result. `plot_alluvials()` and `figure_distribution()` do the same past nine entries
    (`figure_distribution()` refused a result of more than nine).
  * `figure_bands()` draws every entry of the result by default (`n = NULL`; it was 20).
* **One name.** No function has an argument `top` or `top_n` any more. The earlier names still work in this
  version, with a warning of class `scientometrics_renamed`, and go in the next.

  | Function | Earlier | Now |
  |---|---|---|
  | `networks()`, `network_of()`, `network_measures()`, `theme_map()`, `theme_evolution()`, `figure_network()`, `figure_map()` | `top_n` | `n` |
  | `reference_periods()`, `reference_turnover()` | `top` | `n` |
  | `keyword_combinations()`, `author_combinations()`, `country_combinations()`, `institution_combinations()` | `top` (combinations returned), `n` (entries followed) | `n` (combinations returned, default 20), `entries` (entries followed, default 8) |
  | `vocabulary_trends()` | `top` (the list of most used keywords whose turnover is followed) | `leading` |
  | `authorship_trends()` | `top` (a percentage, 10) | `share` (a proportion, 0.1) |
  | the `_concentration()` functions, `reference_concentration()`, `data_descriptives()` | `top` | `share` |

  In the combinations the table ranks combinations, so `n` is now the number of combinations returned, as in
  every other ranking, and the entries followed have a name of their own. A call written with `top` is read as
  it was written (its `n` is the entries followed); **a call that gives `n` alone now asks for `n`
  combinations**, where it asked for the combinations of `n` entries. In `reference_periods()` and
  `reference_turnover()` `n` is part of the definition of an indicator (the peaks marked, the works compared),
  not a number of rows, and keeps its default (10 and 50); `Inf` and `"all"` are taken there too.
* **Subjects pass `n` on.** `authors(data, n = 100)` and `sources(data, analysis = "all", n = Inf)` give `n` to
  each of their analyses that takes it and run the others as they are (they were refused). Any other argument
  still needs one analysis named. `reference_turnover()` and `reference_periods()`, where `n` defines an
  indicator, are left at their own `n`.
* **`get_results(x)` gives the data frame when there is one.** For a result with one table `get_results(x)` is
  that data frame, to be used as one (it was a list of one). A result with several tables, and the result of a
  subject, give a named list as before. A data frame printed in the console shows all its rows.
* **Interval columns only where there are intervals.** The `fit` table of `authorship_lotka()` has the columns
  `measure` and `value` alone; the interval of the maximum-likelihood exponent is the rows `beta_mle_low` and
  `beta_mle_high` after `beta_mle` (it was two columns filled for one row). The `_concentration()` functions
  have `conf_low` and `conf_high` only with `boot` above 0, when intervals are computed (the columns were there
  and empty).

## Authors joined by their identifiers: corrections

* An identifier renames the author at its own place on the byline; the same number in two databases is two
  authors; and an ORCID of Web of Science is matched on the family name of the author, with the given names
  starting alike.

## Corrections after an outside review of 0.2.2

* A keyword written several times on one paper is one paper of the keyword in `keyword_trends()` and the other
  `_trends()`: a share of the papers of a year no longer passes 100%.
* Papers without a label (`SR` missing or empty) are no longer taken for repeats of one another and dropped from the
  keyword analyses.
* An author written twice on one byline has that paper once in `author_hindex()`. bibliometrix counts it twice, so
  such authors can have a lower index here.
* In `networks()` the measures that follow paths (betweenness, closeness) read a stronger tie as a shorter way, as
  `network_measures()` does.
* `citation_normalised(by = "countries")` gives each country its paper when an author has institutions in two
  countries, instead of a country named for both.
* Reading: a Dimensions reference written after `"; "` is kept; an OpenAlex field that holds one value (the DOI,
  the title) is never rewritten as a list; an OpenAlex or Crossref JSON file whose text holds `&#34;` is read; the
  codes of `;` and `|` are written `,` and `/`, so that a name does not become two.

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
