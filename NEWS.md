# scientometrics 0.2.9

* `data_deduplicate()` and `data_duplicates()` say each step as it starts, with the seconds so far, for 50,000
  records or more; `progress = TRUE` or `FALSE` says them always or never. With `tolerance`, the years are said
  one by one as their titles are compared.
* The sheet `institution_clean()` and `keyword_clean()` write has its column `merge`, empty, for the answers; it
  had to be added by hand. `institution_merge()` and `keyword_merge()` read the answers in `merge` or in the
  columns `merge_column` names; a sheet with neither is refused with both ways out named, and a `merge` with no
  answer is said.

# scientometrics 0.2.8

* `data_read()` refuses a name in `drop` or `keep` that is no column of the files, before the reading, and names
  the nearest column (`scientometrics_unknown_column`). A misspelt `drop = "refernces"` was passed over without
  a word, and every column was read.

# scientometrics 0.2.7

* `cited = ` also gives the references of papers read without them to `network_of()`, `network_coupling()`,
  `field_trends()` and `data_descriptives()`, from the table of `reference_read(path, id = "id")`. Each gives
  what it gives of the papers read whole.

# scientometrics 0.2.6

Corrections after an outside review of 0.2.5 (22 findings). Several change what a cleaned bibliography holds:
data cleaned with an earlier version through the paths named below is worth cleaning again.

## The papers and their provenance

* `data_deduplicate()` and `data_clean()`: the rule `"id"` reads `source_id` within the record's `database`. The
  same identifier in two databases no longer removes a paper; where a database is not stated, the pair goes to
  `review`. A blank identifier matches nothing.
* `data_deduplicate(rules = "doi")`: a record without a title under a DOI with several different titles goes to
  `review` with each of them and no longer joins them, whatever the order of the rows.
  `rules = "title_year"` finds the pairs that also share a DOI. A title with no letter or digit matches nothing,
  and `data_duplicates()` gives `NA`, not `TRUE`, for `same_title`, `same_journal` and `same_pages` when a side
  is empty.
* `data_merge()` keeps an `origin` and `origin_id` the records already state and writes the name given in a
  second merge in `origin_merge`. A name that is already a source of another input is refused.
* `country_extract()` and `data_clean()` keep the countries OpenAlex states author by author and its flagged
  corresponding country; `country_extract(replace = TRUE)` reads the addresses instead. New columns
  `country_source` and `corresponding_country_inferred` say where each record's countries come from.
* A name made only of invisible signs is an empty place and no longer takes the name of another author.
  A list of names keeps its empty places, so that names, ORCIDs and positions stay aligned; Crossref records
  with an unnamed author read as `"Ana One; ; Ben Two"`.
* `data_replace()` returns a factor column as text and refuses a replacement that leaves a missing or repeated
  `id`.
* `data_wide()` leaves out missing and blank values, with a message; the text `"NA"` is kept.
* A field given under its tidy name and its tag at once (`authors` and `AU`) is one column when the two agree
  and refused (`scientometrics_column_conflict`) when they differ, by every route. Cleaning twice no longer
  writes `*_original.1`. `data_bibliometrix()` writes `authors_original` as `AU_ORIGINAL` and `authors_id` as
  `AU_ID`.

## A corpus larger than the memory

* `data_read()` says the number of files, their size and the free memory before it reads, and refuses
  (`scientometrics_too_large`) what cannot fit: every column of files larger than the free memory before
  anything is read, and otherwise between two files, as soon as the files read so far show that the ones to come
  would not fit. The session is kept; before, the system ended it. `check_memory = FALSE` reads without asking.
* `data_read(cache = "folder")` keeps each file in the folder once it is read and takes it from there at the next
  call: a reading that stops loses one file, and another choice of columns reads no export again.
* `data_read(keep = )` names the columns kept, in place of `drop`; a Scopus CSV does not parse the others.
* `reference_read()` reads the cited references of exports file by file into the table every `reference_` verb
  takes. It is the table `reference_extract(data_read(path))` gives, row for row and key for key, made without
  ever holding the references of the whole corpus: the papers are read with `data_read(path, drop =
  "references")`, the references with `reference_read(path)`. `spellings = "one"` keeps one text for each cited
  work. What is read of each file is kept in `cache`, shared with `data_read()`.
* `cited = ` gives a verb the references of papers read without them, from the table of
  `reference_read(path, id = "id")`: `networks()` (the networks of references, the coupling, the co-citation),
  `reference_ranking()`, `reference_years()`, `reference_match()`, `citation_local()`,
  `citation_historiograph()`, `citation_disruption()` and `paper_novelty()`. Each gives what it gives of the
  papers read whole. The text of a reference is then held once however many papers cite it.
* `reference_list()`, `reference_clean()` and `reference_resolve()` take the table of `reference_read()` or
  `reference_extract()` in place of the papers. The last two return the table with its references rewritten and
  its keys made again, as `reference_extract()` of the cleaned or resolved papers gives it.
* With `cores` above 1, no more files are read side by side than the free memory holds.
* The help page gives the memory measured per gigabyte of Scopus CSV: 1.2 GB for the result with every column
  (peak 2.2), 0.5 without the references (peak 1.3, or 0.8 from a filled cache).

## Reading

* Scopus CSV: a citation count that is not a whole number of 0 or more is `NA`, with the text kept in
  `cited_by_count_raw` (`1.9` used to become 1, and `-2` stayed). `year_raw` is kept whenever a year is written
  with more than its four digits. Two headers that normalise to one name are both kept (`x_y`, `x_y_1`).
* `data_read(drop = )` no longer parses the dropped columns of a Scopus CSV. The help page says what each format
  keeps, and tells the size of the result from the memory needed while reading.
* Crossref JSON: `references_raw` holds the references as given, as JSON. OpenAlex JSON keeps
  `corresponding_country_inferred` per record.

## Numbers and arguments

* A year that is not a whole number is refused (`scientometrics_bad_input`) by `field_production()`, the
  trends, `data_descriptives()` and every table by period. Such a paper used to be dropped without a word.
* Counts, years and seeds must be exactly whole and within R's integer range: `Inf`, `1e8 + 0.5` and larger
  values are refused. `n` still takes `Inf` and `"all"`; `reference_age(window = Inf)`,
  `reference_turnover(window = Inf)` still mean no limit. The largest integer is a valid `seed`; a `seed` whose
  later runs would pass it is refused, in `theme_map()`, `theme_evolution()`, `network_coupling()` and
  `network_measures()`.
* `data_filter()` refuses an infinite year and says "no dated papers" when none of the kept papers has a year.
* `vocabulary_trends()`: rapid discovery is no longer `NA` for vocabularies of 46,341 keywords or more.
* An earlier name called with `what` (`keyword_status()`, `thematic_map()`, `thematic_evolution()`) refuses a
  value other than `"keywords"` or `"keywords_plus"`; it used to give the author keywords for any value.
  `what` beside the argument that replaced it is refused.
* An analysis no longer fails when the data is in a variable called `engine_`.
* `theme_structure()` builds only the table of the kept papers and terms, so its memory follows `min_degree`;
  the results are the same. A table past 200 million cells is refused (`scientometrics_too_large`);
  `options(scientometrics.dense_cells = )` moves the limit.

## Figures

* The figures of the field, keyword and author trends stop the observed line and the interval band at a year
  without a value. A year standing alone shows its point and its interval as a vertical line.

## Keys and stored files

* A stored key is sent only to the origin of its provider (scheme, host and port: the service's own, or the
  `url` given to `key_set()`). The provider is no longer guessed from a host name. A server that is not this
  computer and has no provider set up needs `key =` (`scientometrics_untrusted_endpoint`).
* A key never leaves the computer over `http://` (`scientometrics_insecure_endpoint`); servers on this computer
  work without a key as before. Addresses with a user name, `?` or `#` are refused, and redirects of a model
  server are not followed.
* The settings of `key_set()`, the OpenAlex cache of the institutions and the cache of gender answers are
  written beside the file and put in place by rename. Sessions running at once no longer lose settings or cache
  rounds, and a file that cannot be read is passed over with a warning that names it.

