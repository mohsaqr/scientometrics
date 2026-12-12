# Changelog

## scientometrics 0.6.21

- Large Scopus CSV imports skip unrequested byline conversions. The
  memory estimate accounts for projected columns and cache hits.
- Reference extraction parses distinct spellings in batches and resolves
  volume and DOI conflicts across the corpus. Reference lists,
  publication years, ages, turnover and bursts use less intermediate
  storage.
- Descriptive rankings restrict expensive summaries to the displayed
  entries. Lotka simulations process large tails in batches. Vocabulary
  trends count distinct pairs by year. Large sparse term maps use Matrix
  when installed.
- A PMID stored in two identifier fields counts once per target paper.
  Scopus files with mixed byline formats use multiple author IDs to
  identify older comma-separated bylines.
- Removed `network_hypergraph()`, its figures, and the optional
  dependency on the hypergraphs package.

## scientometrics 0.6.20

- `network_hypergraph()` gains the table `cluster_sets` (with igraph):
  the distinct sets of each cluster’s entries on its papers and their
  papers. `plot(x, type = "hypergraph")` draws them with the hypergraphs
  package, one figure per cluster, each set a hull coloured by its
  papers; `n` is the number of clusters drawn (`"all"` for every
  cluster).
- `plot(x, type = "clusters")` draws the `n` largest clusters (default
  20), with a legend up to 12 clusters.

## scientometrics 0.6.19

- `network_hypergraph()` gains the tables `clusters`, `ties` and
  `cluster_fit` (with igraph) and the figure
  `plot(x, type = "clusters")`: the network of ties is built as in Saqr,
  Poquet and López-Pernas (2022). A tie joins two entries on
  `min_papers` papers or more, weighted by fractional counting. The
  entries with `min_degree` ties or more (default 3) are kept, and
  Louvain is run from `runs` seeds, keeping the partition of highest
  modularity and reporting how far the runs agree. Each entry is in one
  cluster, so a team is one row, not every group within it.
- `network_hypergraph()`: `min_cohesion` (0.6.18) is removed; groups in
  `cooccurrence` are thresholded on their papers only, and `cohesion`
  stays a column. `min_papers` now defaults to 3, the threshold of the
  ties.

## scientometrics 0.6.18

- `network_hypergraph()`: a group of `cooccurrence` must also hold at
  least `min_cohesion` (default 0.2) of the papers of every member, its
  new column `cohesion` (its papers over those of its member on most
  papers, the h-confidence of Xiong, Tan and Kumar 2006). An entry no
  longer forms groups with a productive one only because it was on a few
  of their papers.

## scientometrics 0.6.17

- `network_hypergraph()` gains the table `cooccurrence`: every pair,
  triad and larger group of entries (up to `group_size`, default 3)
  together on `min_papers` papers or more (default 5), counted on every
  paper that holds the whole group, with or without others (the support
  of a set of items, Agrawal and Srikant 1994). Each group gives its
  `papers`, those of exactly the group (`alone`), `with_others`,
  `overlap` (its papers over those of its rarest member), its first and
  last year and its members. Pairs and triads that never published alone
  are counted too.
- `network_hypergraph()`: a team in `teams` is now counted on every
  paper that holds all its members (`papers`), with `alone` and
  `with_others`; `repeated` and `most` in `sizes` count the same way.

## scientometrics 0.6.16

- `network_hypergraph()` counts how often a team publishes again:
  `sizes` gains, for each size, its distinct `teams`, how many are
  `repeated` (on two papers or more) and the `most` papers of one team;
  the new table `teams` gives each team on two papers or more, with its
  size, papers, first and last year and members, most papers first. A
  team is matched whole, so teams larger than `max_size` (consortia) are
  counted too.

## scientometrics 0.6.15

- `network_hypergraph()` analyses the hypergraph of a field, in which
  each paper is one hyperedge that joins all its authors, keywords,
  countries, institutions or references. Its tables: the size of the
  papers (the size of teams) overall, by year and by class of size; each
  entry’s papers, distinct co-members and Newman’s strength, with its
  PageRank on the hypergraph (Chitra and Raphael) when the hypergraphs
  package is installed; by year, the share of teams that repeat an
  earlier team exactly and their node and link freshness (Zeng et
  al. 2021); the share of papers that encapsulate an earlier or
  same-year paper (LaRock and Lambiotte 2023), overall and by size; the
  edge density of the network of pairs, and with `closure = TRUE` the
  share of its triangles that are open (Benson et al. 2018), off by
  default because it took 112 s of 150 s on 2,000,000 papers.
  `communities = TRUE` adds the Infomap communities of the hypergraphs
  package, for fields of up to 5,000 entries. Papers of more than
  `max_size` entries (default 25) count in the sizes and in each entry’s
  papers and are left out of every measure of pairs, with a message
  (hyperauthorship). `output = "hypergraph"` returns the hypergraph as a
  `net_hg` of the hypergraphs package, for its `hg_*()` functions.
  Everything but the PageRank and the communities is computed in base R
  on integer codes, with pairs made only within papers of at most
  `max_size` entries, so whole fields are measured. `plot(x)` draws the
  share of papers of each size by year; `plot(x, type = "repetition")`
  and `plot(x, type = "nodes")` the repetition of teams and the entries
  in most papers.

## scientometrics 0.6.14

- `verbose = FALSE` on every verb that can take long on a large corpus:
  the readers, the cleaning and merging verbs,
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md),
  every analysis, the networks, and the verbs that send requests to a
  server or a model. With `verbose = TRUE` a verb says how far it has
  come at most once a tenth of the work, with how much is done of how
  much and the time left, such as
  `data_read: the files read, 40% (8 of 20 files), about 3.2 min left`,
  and ends with one line, `data_read: done in 8.1 min`. Nothing is said
  in the first two seconds, so a quick verb says only its end. The
  results are the same with or without it. The parts counted: the files
  of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md);
  the groups of
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md);
  the requests of
  [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md),
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  and
  [`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md);
  the analyses of
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  (on one process); the papers of
  [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md);
  the bootstrap draws, resamples and shuffles of the concentration
  measures,
  [`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)
  and
  [`gender_homophily()`](https://pak.dynasite.org/scientometrics/reference/gender_homophily.md).
  The subjects
  ([`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
  [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
  …) give `verbose` to each analysis they run. The lines are messages of
  class `scientometrics_progress`.
- [`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
  and
  [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
  take `verbose` in place of `progress`, and say nothing unless asked:
  before, their steps were said for 50,000 records and more.
- [`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)
  no longer says each request (“request 3 of 12”), and the OpenAlex
  lookup of `institution_clean(openalex = TRUE)` and
  [`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md)
  no longer says each round: both are counted with `verbose = TRUE`.
- The growth figure of
  [`field_growth()`](https://pak.dynasite.org/scientometrics/reference/field_growth.md)
  names its fitted line at its end, above the last bars, where it used
  to float above the first years.

## scientometrics 0.6.13

- [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
  given the papers, where the result of an analysis was meant, says so
  and names what to give: the result of
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  or of another analysis.

## scientometrics 0.6.12

- `key_set(file = "settings.md")` reads a file of API settings (the
  block between its first two `---` lines: `api_key`, `base_url`,
  `model`, `key_name`) and stores its key, server and model under its
  `key_name`, as if each had been given by hand.

## scientometrics 0.6.11

- A biblatex file (Paperpile, Zotero’s Better BibTeX) gives each paper
  its year from `date` and its journal from `journaltitle`. A Paperpile
  export of 11,485 papers had no year before; now 11,248 have one.

## scientometrics 0.6.10

- [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  takes half the time and less memory, with the same results: each field
  is counted once per run and shared by every analysis that reads it,
  the distinct authors of each entry are counted in blocks, names are
  put in order without the locale’s sort when a plain order is already
  the locale’s, and
  [`authorship_collaboration()`](https://pak.dynasite.org/scientometrics/reference/authorship_collaboration.md)
  computes all years at once. On 200,000 papers: 21-24 seconds and 1.0
  GB of resident memory before, 10-13 seconds and 0.73 GB now.

## scientometrics 0.6.9

- Analyses of large corpora need less memory and time. Every place that
  found distinct pairs with
  [`unique()`](https://rdrr.io/r/base/unique.html) of a data frame,
  joined with [`merge()`](https://rdrr.io/r/base/merge.html), keyed
  pairs by pasting them into text, or ran
  [`stats::ave()`](https://rdrr.io/r/stats/ave.html) or
  [`tapply()`](https://rdrr.io/r/base/tapply.html) once per paper,
  author or record now works on whole-number keys: the per-paper
  countries (field and authorship trends, country collaboration), the
  authors of each year (trends, turnover, joiners), the pairs of authors
  of a byline, `*_combinations()`,
  [`keyword_cooccurrence()`](https://pak.dynasite.org/scientometrics/reference/keyword_cooccurrence.md),
  the references,
  [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md),
  [`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md),
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
  the themes,
  [`keyword_extract()`](https://pak.dynasite.org/scientometrics/reference/keyword_extract.md)
  and the Web of Science, PubMed and RIS readers. On 200,000 papers the
  peak of
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  fell from 661 to 435 MB,
  [`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
  from 532 to 357 MB (7.9 to 0.8 seconds),
  [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
  from 906 to 666 MB and the combinations by half. The results are the
  same: every analysis was compared on one corpus with the version
  before.
- Faster analyses, with the same results. On 200,000 papers:
  [`author_mobility()`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)
  takes 5 seconds instead of 47 and half the memory: each author’s
  places are classed on whole numbers in one pass, not per author.
  [`authorship_joiners()`](https://pak.dynasite.org/scientometrics/reference/authorship_joiners.md)
  groups each year’s teams once instead of scanning every paper per
  year, and the yearly author measures of
  [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md)
  and
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
  read each window’s rows directly.
- [`authorship_lotka()`](https://pak.dynasite.org/scientometrics/reference/authorship_lotka.md)’s
  simulation test makes its 1,000 draws together, as one matrix, instead
  of one author at a time: the whole call takes 1.1 seconds instead of
  13 on 200,000 papers. The draws are multinomial, and the exponent of
  each draw is read from the likelihood equation tabulated once. The
  p-values come from a different stream of random numbers than before,
  so for one seed they can differ by simulation error.

## scientometrics 0.6.8

First CRAN release.

- [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  needs a fifth of the memory it needed: the tables of entries find each
  entry’s papers, years and authors on whole numbers, without
  [`unique()`](https://rdrr.io/r/base/unique.html) and
  [`merge()`](https://rdrr.io/r/base/merge.html) of data frames of the
  papers and their entries. On a corpus of 200,000 papers the peak above
  the data went from 14.7 to 2.7 times the data, and the run from 76 to
  45 seconds; the tables are the same.
- [`keyword_merge()`](https://pak.dynasite.org/scientometrics/reference/keyword_merge.md)
  and
  [`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md)
  decide nothing the sheet leaves open: a spelling the sheet gives two
  names (one spelling in two groups) is merged only when both end at one
  name through the rest of the sheet, and otherwise keeps its own
  spelling, named by the warning. The later row no longer wins by its
  place in the sheet. In a `replace` table it still does.
- The warning of class `scientometrics_replace_conflict` names three of
  the contradicting rows, not all of them; all are kept in the warning,
  as `rows`.
- [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  stop between two files only when the reading of the next file would
  not fit in the memory free at that moment. They no longer project the
  memory the first files took onto the files to come, which refused
  corpora exported by year: with `drop = "references"` the old files
  take several times the memory per byte of the recent ones (on 142
  Scopus files of 20 GB, 38.5 GB foreseen for about 8 GB held).
- [`institution_merge()`](https://pak.dynasite.org/scientometrics/reference/institution_merge.md)
  applies the `confirmed` rows of the sheet itself, unless marked `no`,
  so that the merges OpenAlex found when the sheet was written hold also
  with `openalex = FALSE`; a merge of the sheet that is not applied
  raises a warning of class `scientometrics_merge_unapplied`.
- Import and cleaning:
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md),
  [`data_merge()`](https://pak.dynasite.org/scientometrics/reference/data_merge.md),
  [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md),
  [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md),
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md).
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
- Comparison of groups: `compare`.
