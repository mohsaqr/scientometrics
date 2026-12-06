# Changelog

## scientometrics 0.4.5

Ticks and rolling means on the figures by year, and a second dataset.

- `plot(x, ticks = )` labels the year axis every so many years, on their
  multiples: `ticks = 10`, `5` or `3`.
- `plot(x, rolling = )` draws a rolling mean, centred on its year, over
  a yearly series: the trends of
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
  and
  [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
  the papers of each year, and the trends of the entries of a subject.
  The yearly values stay drawn; the tables and tests are those of single
  years. A figure without a yearly series refuses it.
- [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  reads the CSV of the works page of openalex.org (2026), with its
  columns named “Title”, “Author”, “Citation count” and “Work ID”.
- `nordic_gender_equality`: 3,410 works on gender equality with an
  author at a Nordic institution, 1965 to 2026, from OpenAlex. The
  chapter on gender runs on it.
- [`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)
  counts the women, men and unassigned among the people, the authorships
  and the papers they lead; tells the teams (all women, all men, mixed);
  and describes the papers led by each gender, first or last author:
  authors per paper, the women among the other authors and raw
  citations, the means with bootstrap intervals. Its figures are the
  distributions, a panel for each gender.
- [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  leaves an author that is a group (“The EUGenMed”, a “Clinical Study
  Group”, a “Consortium”) unassigned, with the reason “a group, not a
  person”; “The” was read as a man’s name.
- `gender_infer(method = "ai")` reads a model’s kept answers before it
  looks for its server: a model whose answers are all in the cache needs
  no key and sends nothing. Answers made in the browser, such as by
  Chrome’s Gemini Nano, are read this way.
- The chapter on gender runs on `nordic_gender_equality`, opens with the
  counts of
  [`gender_descriptives()`](https://pak.dynasite.org/scientometrics/reference/gender_descriptives.md)
  and assigns the names the list misses with Gemini Nano.
- “Describing a field” is merged into “The development of a field over
  time”, built on
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md);
  growth and trends are described once. The chapters lose their
  repetitions and their lists of references.

## scientometrics 0.4.4

Three chapters, and corrections found while writing them.

- New chapters: “Gender” (assigning a gender from names and its limits,
  women in authorship, the comparisons by gender, homophily) and
  “Subsetting a corpus”
  ([`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
  by years, words and the terms of gender). “Teams and gender” is now
  “Teams”; “The development of a field over time” reads the corpus as a
  whole with
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
  alone.
- The figure of
  [`field_production()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md)
  breaks its line at a year missing from the table (no paper that year,
  or left out by `drop`) instead of joining the years on either side;
  the axis of a count or a share starts at 0.
- `plot(x, span = , drop = )` draws the years asked for on the trends of
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md)
  and
  [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
  which it refused.
- The fitted line of a trend stays within the bounds of its indicator:
  not below 0, not above 100 for a percentage.
- A survival curve ends with the last year someone is still followed.
- Panel titles keep long names whole (up to 90 characters in the panels
  of a trend, 72 in the highlighted panels).
- The comparisons by gender of four measures are drawn on two rows, so
  their axes no longer run into each other.
- `keyword_descriptives(remove = )` and the other descriptives say once
  which values were left out.
- A table cut in a document says `print(x, n = "all")` shows every row.
- [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) of the
  tables
  [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
  gives returns the first table, or the one named with `table =`.
- [`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
  cites all its sources.
- The vocabulary survival of
  [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
  ends, like that of the authors, where no keyword is followed any
  longer.

## scientometrics 0.4.3

One verb gives fewer papers.

- [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
  subsets a bibliography by years (`span`, `drop`), by words (`search`,
  `include`, `remove`, or a `query`) and by the terms of gender
  (`gender_terms`), alone or together. It is
  [`data_search()`](https://pak.dynasite.org/scientometrics/reference/renamed.md)
  under a new name, with `terms`, `all` and `exclude` now `search`,
  `include` and `remove`; the earlier names work in this version, with a
  warning. Years alone are enough:
  `data_subset(papers, span = c(2015, 2020))`.
- `data_subset(gender_terms = )` names which of the three lists of
  [`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
  keep a paper: `"subject"`, `"variable"`, `"equality"`, or a table of
  your own. Each paper kept says which terms it holds, in which fields,
  and which words of equality stand beside them.
- [`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
  lists the terms, in three groups (subject, variable, equality),
  compiled from published search queries and filters. `include` adds
  terms and `remove` takes them out; `data =` counts the papers of each
  term.
- `gender_infer(method = "ai", requests = )` sends several requests to
  the model at once. Default 1.

## scientometrics 0.4.2

A corpus larger than the memory, second part.

- With `cores` above 1,
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md),
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md)
  and the bootstrap of the `_concentration()` verbs use no more
  processes than the free memory holds, and say so.
- `data_deduplicate(tolerance = )` compares similar titles a part at a
  time in both directions: a year of many titles of like length made one
  table as wide as the year.
- A DOI shared by many titles and many records without a title gave a
  pair for each of the one with each of the other. Past 10,000 such
  pairs of one DOI, each record without a title is put beside the first
  title of its DOI, and a message says so.
- [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  no longer reads the initials of the Web of Science as names:
  `Smith, JM` and `Smith, AL` were assigned male. Up to three capitals
  in a name not written in capitals throughout are initials.
- [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  looks a given name up without its accents: `José` and `Jürgen` had no
  row in the list and stayed unassigned.
- `gender_homophily(shuffle = "authors")` shuffles the genders among the
  authors, each keeping one gender on all their papers. The default,
  `"places"`, reads the papers of one team as independent: two teams of
  eight papers each gave p = 0.002 where the answer is 1/3. A classed
  message counts the places of authors seen before.
- An author written in two spellings that differ by capitals or spaces
  is one author across the papers, shown under the most used spelling,
  in every verb about authors. They were one author on a paper and two
  in the counts of authors, newcomers and careers.
- `author_hindex(gender = )` found no gender for a name written with a
  comma (`Silva, Maria`): every such author was unassigned.
- [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
  failed when no author had a gender; it gives the counts, with `NA` for
  the shares.
- An author who is unassigned on one paper and has a gender on another
  has that gender, whatever the order of the papers.
- The messages of
  [`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md)
  and
  [`gender_authorship()`](https://pak.dynasite.org/scientometrics/reference/gender_authorship.md)
  name those functions.
- [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md)
  counts the pairs of sources of each year before it makes them and
  refuses, with what they need, a year that does not fit the memory
  (`scientometrics_too_large`).

## scientometrics 0.4.1

Corrections after a review of 0.4.0.

- One rule says which years are inside a `span` in every verb: a year
  within rounding of a whole year is that year. The trends verbs
  compared the year as written, so a paper at an end of the span could
  be in for the reference verbs and out for the trends.
- A `span` whose papers have no reference is named as such by
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  and the `reference_` verbs; the message said the data had no
  reference.
- With `cited` and `span`, references of papers of the span that are not
  in `data` are said again; the message was silent whenever `span` was
  given.
- The help of
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  and
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  says that a table read once keeps its keys when cut with `span` later.
- The chapters on the development of a field and on teams and gender say
  what `span` now means, with the numbers of 0.4.0.

## scientometrics 0.4.0

`span` means one thing in every verb: the papers of those years are the
corpus, and nothing of another year is read.

- [`field_trends()`](https://pak.dynasite.org/scientometrics/reference/field_trends.md),
  [`vocabulary_trends()`](https://pak.dynasite.org/scientometrics/reference/vocabulary_trends.md)
  and
  [`authorship_trends()`](https://pak.dynasite.org/scientometrics/reference/authorship_trends.md)
  read the papers of `span` alone. They read the earlier papers as
  history before, so a first-time author or a new keyword is now first
  or new among the papers of the span. Results with `span` change.
- [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md),
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  and the `reference_` verbs given papers tell the cited works apart
  among the references of the papers of `span`. They used the references
  of every paper before, so a paper outside the span could split a work
  inside it. A table of references read earlier keeps its own keys.

## scientometrics 0.3.2

An overview of a corpus, and corrections after an audit of the arguments
every verb shares.

- A new chapter, “An overview of a corpus”.

- `drop` reads the years in the column the verb reads them in: with
  `year = "other"` it dropped by the standard year column.

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a subject
  gives each argument to the figures that take it and keeps the others.
  A figure that refused one argument was drawn without any, so years
  left out by `span` came back. A wrong `combined`, `n`, `span` or
  `drop` is an error of the call.

- `plot(x, span = , drop = )` chooses the years in the table the figure
  is drawn from (`year` or `citing_year`); a figure that is not by year
  is refused, not drawn unchanged.
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a result
  refuses an argument it has not.

- [`reference_age()`](https://pak.dynasite.org/scientometrics/reference/reference_age.md),
  [`reference_bursts()`](https://pak.dynasite.org/scientometrics/reference/reference_bursts.md),
  [`reference_concentration()`](https://pak.dynasite.org/scientometrics/reference/reference_concentration.md),
  [`reference_periods()`](https://pak.dynasite.org/scientometrics/reference/reference_periods.md),
  [`reference_survival()`](https://pak.dynasite.org/scientometrics/reference/reference_survival.md),
  [`reference_trajectories()`](https://pak.dynasite.org/scientometrics/reference/reference_trajectories.md)
  and
  [`reference_turnover()`](https://pak.dynasite.org/scientometrics/reference/reference_turnover.md)
  take `cited`, so `references(data, cited = )` runs every analysis.

- A ranking by period of more than 40 entries a period is drawn; it
  failed on a missing column.

- `networks(window = , plot = TRUE)` draws the network of each period
  and returns a `scientometrics_networks`, which prints its periods.
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
  of several kinds of node refuses `cited`.

- [`network_measures()`](https://pak.dynasite.org/scientometrics/reference/network_measures.md)
  on a network already built refuses `n`, `column`, `span` and `remove`;
  they were ignored.

- A value outside the choices of an argument (`output = "bogus"`) is
  refused with `scientometrics_bad_input` in every verb; some gave an
  error of base R’s class.

- `drop = Inf` is refused.

- [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  prints an overview: the summary of the corpus, then one line for each
  leading paper and entry with its main counts, in place of wide tables
  that wrapped. `print(x, n = 5)` shows fewer. `plot(x)` draws the
  papers per year, the most cited papers and one figure with a panel of
  the leading entries of each field; `combined = FALSE` gives one figure
  for each field, and `n` fewer bars.

- The reference to Aria & Cuccurullo (2017) is taken out of the help.

## scientometrics 0.3.0

### A corpus larger than the memory

- [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  says the size of the files and the free memory, and refuses
  (`scientometrics_too_large`) what cannot fit before the system ends
  the session. `cache = "folder"` keeps each file once read; `drop =`
  and `keep =` choose the columns, and a name that is no column is
  refused with the nearest one.
- [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  reads the cited references file by file into the table every
  `reference_` verb takes. `cited =` gives that table to the verbs that
  read references
  ([`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md),
  [`reference_ranking()`](https://pak.dynasite.org/scientometrics/reference/reference_ranking.md),
  [`citation_local()`](https://pak.dynasite.org/scientometrics/reference/citation_local.md),
  [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md),
  [`paper_novelty()`](https://pak.dynasite.org/scientometrics/reference/paper_novelty.md),
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  and others), for papers read with `drop = "references"`.
- The free memory counts the limit of a container, and the last step of
  a reading no longer holds the files and the result at once.

### Years, figures and messages

- `drop =` leaves out years (`drop = 2026`) on every analysis that has
  `span`. The subjects
  ([`field()`](https://pak.dynasite.org/scientometrics/reference/field.md),
  [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
  [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md)
  …) and the verbs that clean or reshape the papers take `span` and
  `drop` too.
- `plot(x, span = , drop = )` draws the years asked for;
  `combined = FALSE` gives the panels of any figure one by one.
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a subject
  passes such arguments to the figures that take them.
- The cleaning verbs say one short line each, with counts written
  `1,150,158`.
- [`data_deduplicate()`](https://pak.dynasite.org/scientometrics/reference/data_deduplicate.md)
  says its steps on a large corpus (`progress =`).

### Corrections

- After an outside review of 0.2.5 (22 findings): deduplication by
  `"id"` within a database, DOIs with several titles sent to `review`,
  countries and provenance kept from OpenAlex, empty author places kept
  aligned, years and counts that are not whole refused, keys sent only
  to their provider over `https`, stored files written by rename. Data
  cleaned with 0.2.5 is worth cleaning again.
- The decisions sheet of
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  and
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
  is written with its `merge` column.
- A bootstrap of one draw made seven; `author_clean(ids = )` read every
  column of every export.
