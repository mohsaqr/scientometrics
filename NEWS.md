# scientometrics 0.3.0

## A corpus larger than the memory

* `data_read()` says the size of the files and the free memory, and refuses (`scientometrics_too_large`) what
  cannot fit before the system ends the session. `cache = "folder"` keeps each file once read; `drop = ` and
  `keep = ` choose the columns, and a name that is no column is refused with the nearest one.
* `reference_read()` reads the cited references file by file into the table every `reference_` verb takes.
  `cited = ` gives that table to the verbs that read references (`networks()`, `reference_ranking()`,
  `citation_local()`, `citation_disruption()`, `paper_novelty()`, `data_descriptives()` and others), for papers
  read with `drop = "references"`.
* The free memory counts the limit of a container, and the last step of a reading no longer holds the files and
  the result at once.

## Years, figures and messages

* `drop = ` leaves out years (`drop = 2026`) on every analysis that has `span`. The subjects (`field()`,
  `authors()`, `keywords()` ...) and the verbs that clean or reshape the papers take `span` and `drop` too.
* `plot(x, span = , drop = )` draws the years asked for; `combined = FALSE` gives the panels of any figure one
  by one. `plot()` of a subject passes such arguments to the figures that take them.
* The cleaning verbs say one short line each, with counts written `1,150,158`.
* `data_deduplicate()` says its steps on a large corpus (`progress = `).

## Corrections

* After an outside review of 0.2.5 (22 findings): deduplication by `"id"` within a database, DOIs with several
  titles sent to `review`, countries and provenance kept from OpenAlex, empty author places kept aligned, years
  and counts that are not whole refused, keys sent only to their provider over `https`, stored files written by
  rename. Data cleaned with 0.2.5 is worth cleaning again.
* The decisions sheet of `keyword_clean()` and `institution_clean()` is written with its `merge` column.
* A bootstrap of one draw made seven; `author_clean(ids = )` read every column of every export.
