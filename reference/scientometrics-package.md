# scientometrics: cleaning, describing and mapping scholarly literature

The package carries a scientometric study from the exported records to
the tables and figures of a paper. Every verb works on one shape of
data, a bibliography with one row per paper and plain columns
([`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)),
and also takes a bibliometrix data frame as it is.

## Details

- read:
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  for the exports of the main databases
  ([`data_formats()`](https://pak.dynasite.org/scientometrics/reference/data_formats.md)
  lists them),
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  and
  [`data_bibliometrix()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md);
  [`data_filter()`](https://pak.dynasite.org/scientometrics/reference/data_filter.md)
  to keep the years studied;

- clean:
  [`data_clean()`](https://pak.dynasite.org/scientometrics/reference/data_clean.md)
  for the safe steps in one call;
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md),
  [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md)
  and
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md),
  which share their arguments and merge only what `include` names;
  [`data_replace()`](https://pak.dynasite.org/scientometrics/reference/data_replace.md)
  applies the answers of their sheets;
  [`data_duplicates()`](https://pak.dynasite.org/scientometrics/reference/data_duplicates.md)
  and
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md);

- describe:
  [`data_descriptives()`](https://pak.dynasite.org/scientometrics/reference/data_descriptives.md)
  and the describing verbs
  ([`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md),
  [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
  [`author_hindex()`](https://pak.dynasite.org/scientometrics/reference/author_hindex.md),
  [`citation_percentiles()`](https://pak.dynasite.org/scientometrics/reference/citation_percentiles.md),
  [`citation_disruption()`](https://pak.dynasite.org/scientometrics/reference/citation_disruption.md),
  the `author_` and `reference_` verbs, and more), each returning a
  result whose tables
  [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
  gives as data frames;

- map:
  [`three_fields()`](https://pak.dynasite.org/scientometrics/reference/three_fields.md),
  [`network_coupling()`](https://pak.dynasite.org/scientometrics/reference/network_coupling.md)
  and the network verbs;

- draw for print:
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
  [`figure_save()`](https://pak.dynasite.org/scientometrics/reference/figure_save.md);
  in a Quarto or R Markdown document a result is shown as tables
  ([knit_print](https://pak.dynasite.org/scientometrics/reference/knit_print.md)).

## How the functions are named

Every function starts with its subject, except
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md),
which takes the tables of any result.

- The name of a subject alone runs its analyses:
  [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
  [`authorship()`](https://pak.dynasite.org/scientometrics/reference/authorship.md),
  [`keywords()`](https://pak.dynasite.org/scientometrics/reference/keywords.md),
  [`vocabulary()`](https://pak.dynasite.org/scientometrics/reference/vocabulary.md),
  [`themes()`](https://pak.dynasite.org/scientometrics/reference/themes.md),
  [`references()`](https://pak.dynasite.org/scientometrics/reference/references.md),
  [`citations()`](https://pak.dynasite.org/scientometrics/reference/citations.md),
  [`sources()`](https://pak.dynasite.org/scientometrics/reference/sources.md),
  [`countries()`](https://pak.dynasite.org/scientometrics/reference/countries.md),
  [`institutions()`](https://pak.dynasite.org/scientometrics/reference/institutions.md),
  [`field()`](https://pak.dynasite.org/scientometrics/reference/field.md)
  and
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).
  `analysis = "core"` (the default), `"all"`, or the name of one
  analysis.

- `subject_word()` is one operation with its own arguments:
  `authorship(data, analysis = "survival")` is
  [`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md).
  The second word is a verb when the function changes or loads the data
  ([`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
  [`keyword_merge()`](https://pak.dynasite.org/scientometrics/reference/keyword_merge.md),
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md))
  and a noun naming the result when it analyses
  ([`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
  [`citation_ranking()`](https://pak.dynasite.org/scientometrics/reference/citation_ranking.md)).

- `_descriptives` is one row per entry; `_trends` is year by year with
  tests of trend. `author_` and `keyword_` follow single entries;
  `authorship_`, `vocabulary_` and `field_` the whole.

- `plot = TRUE` in an analysis draws its default figure; the `figure_`
  functions
  ([`figure_bar()`](https://pak.dynasite.org/scientometrics/reference/figure_bar.md),
  [`figure_bands()`](https://pak.dynasite.org/scientometrics/reference/figure_bands.md),
  [`figure_lines()`](https://pak.dynasite.org/scientometrics/reference/figure_lines.md)
  and more) choose another. Printing a result names the figures that
  apply to it.

- [`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
  takes the tables of a result.

The earlier names work for one more version with a warning: see
[renamed](https://pak.dynasite.org/scientometrics/reference/renamed.md).

## References

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In *Past, Present and
Future of Computing Education Research* (pp. 79-99). Springer.
[doi:10.1007/978-3-031-25336-2_5](https://doi.org/10.1007/978-3-031-25336-2_5)

## See also

Useful links:

- <https://pak.dynasite.org/scientometrics>

- <https://github.com/mohsaqr/scientometrics>

- Report bugs at <https://github.com/mohsaqr/scientometrics/issues>

## Author

**Maintainer**: Mohammed Saqr <saqr@saqr.me>
([ORCID](https://orcid.org/0000-0001-5881-3109)) \[copyright holder\]

Authors:

- Mohammed Saqr <saqr@saqr.me>
  ([ORCID](https://orcid.org/0000-0001-5881-3109)) \[copyright holder\]

- Sonsoles López-Pernas ([ORCID](https://orcid.org/0000-0002-9621-1392))
  \[copyright holder\]
