# Changelog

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
