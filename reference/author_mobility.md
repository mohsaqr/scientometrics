# Classify the international and institutional mobility of authors

`author_mobility()` infers the mobility of authors from changes of
affiliation between publications, and classifies authors by the
countries or institutions of their papers.

## Usage

``` r
author_mobility(
  data,
  level = c("country", "institution"),
  n = 20,
  min_papers = 2,
  span = NULL,
  sep = ";",
  by_name = TRUE,
  drop = NULL,
  plot = FALSE
)
```

## Arguments

- data:

  A bibliography, one row per paper, with authors, a year, and the place
  of each author in byline order. For countries, this is the column
  `country` (or `AU_CO`) of
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md).

- level:

  Places compared:

  - `"country"` (default);

  - `"institution"`: the column `author_institutions`, present in
    records of the OpenAlex API and added by
    [`institution_clean()`](https://pak.dynasite.org/scientometrics/reference/institution_clean.md),
    which applies merged names. Without this column, institutions are
    read from the addresses of Scopus CSV, Web of Science, Dimensions
    and PubMed exports. Other data requires a column `institutions` with
    one entry per author.

- n:

  Number of mobile authors in the table `authors` and in the figures,
  ranked by papers; a positive integer, `Inf` or `"all"`. Default 20.
  The tables `types`, `flows` and `places` include all authors.

- min_papers:

  Minimum number of papers per author with a place and a year; an
  integer of at least 2. Default 2.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- sep:

  Separator between the values of one cell. Default `";"`. Several
  places of one author are separated by `"|"`.

- by_name:

  Whether authors without an identifier are linked by name; `TRUE` or
  `FALSE`. Default `TRUE`. `FALSE` excludes these authorships.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

- plot:

  Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
  type of figure, such as `"network"`.

## Value

A `scientometrics_result` with four tables. The figures include the
authors in the table `authors`; a caption states the omission of mobile
authors.

- `plot(x)`: number of migrants and travellers in each flow;

- `plot(x, type = "map")` or
  [`plot_map()`](https://pak.dynasite.org/scientometrics/reference/plot_map.md):
  flows as arrows on a world map, with countries shaded by immigrants
  minus emigrants;

- `plot(x, type = "network")` or
  [`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md):
  directed network of places, with arrow width by number of authors and
  node size by in-degree.

`get_results(x, "authors")`, one row per mobile author:

- `rank`, `name`: rank by papers and name;

- `type`, `direction`: `"migrant"` or `"traveller"`, and `"directional"`
  or `"nondirectional"` for travellers;

- `origin`: places of the first year;

- `destination`: first new place, or the first in alphabetical order
  among new places of the same year; `NA` for non-directional
  travellers;

- `destinations`: all new places, by year of the first paper; `NA`
  without a new place;

- `first_year`, `move_year`, `last_year`: years of the first paper, the
  first paper from a new place and the last paper; `move_year` is `NA`
  without a new place;

- `papers`, `places`: numbers of papers and places;

- `returned`: for migrants, whether a later paper has a place of origin;

- `followed_by`: `"identifier"` or `"name"`.

`get_results(x, "types")`, one row per class: `type`, `direction`,
`authors` and `percent` of all authors with `min_papers` papers.

`get_results(x, "flows")`, one row per pair of places, largest first:

- `from`: place of origin; with several, the place with most papers in
  the first year;

- `to`: `destination`;

- `migrants`, `travellers`, `authors`: numbers of authors.

Non-directional travellers have no single origin and are absent from the
flows.

`get_results(x, "places")`, one row per place:

- `place`, `authors`: place and number of authors with a paper from it;

- `not_mobile`: number of authors without mobility;

- `emigrants`, `immigrants`: migrants from and to the place;

- `travellers_out`, `travellers_in`: directional travellers from and to
  the place;

- `net`: immigrants minus emigrants.

## Classification

Let \\(O\\) be the set of countries (or institutions) in the first
publication year of an author, the origin, and \\(A_t\\) the set in a
later year \\(t\\).

- **Not mobile**: one and the same country in all years.

- **Migrant**: no country of origin in at least one later year, \\(A_t
  \cap O = \emptyset\\) for some \\(t\\). The column `returned` records
  a later return to a country of origin.

- **Traveller, directional**: several countries in total, with a single
  country of origin retained in every year.

- **Traveller, non-directional**: several countries of origin, at least
  one retained in every year.

## Assumptions

- The affiliation on a paper is a proxy for location. The year of a move
  is the year of the first paper from the new country, which follows the
  actual move by the publication delay.

- Moves between two publications, or outside the corpus, are unobserved.

- Authors are linked across papers by author identifier, or by name
  where no identifier exists. Homonyms produce false moves, and name
  variants conceal true moves.
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md)
  unifies name variants, `by_name = FALSE` restricts the analysis to
  identifiers, and the column `followed_by` records the link of each
  author.

- Variants of a country name count as one country. England, Scotland,
  Wales and Northern Ireland are the United Kingdom.

## Conditions

- Error `scientometrics_bad_input`: invalid argument; no place of each
  author at the requested `level`; no author with `min_papers` papers;
  no author identifier with `by_name = FALSE`.

- Message: numbers of authors linked by identifier and by name; number
  of authorships excluded by `by_name = FALSE`; number of papers
  excluded because the numbers of authors and places differ. An empty
  last entry (`"A1;"` for two authors) is a missing value, and the paper
  is included.

## See also

[`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
for the country of each author;
[`country_collaboration()`](https://pak.dynasite.org/scientometrics/reference/country_collaboration.md)
for papers written across countries;
[`authorship_survival()`](https://pak.dynasite.org/scientometrics/reference/authorship_survival.md)
for how long authors stay in a field.

## Examples

``` r
papers <- data.frame(
  authors = c("Aster A; Birch B", "Aster A; Birch B", "Aster A", "Birch B; Cedar C",
              "Cedar C", "Cedar C", "Dahl D", "Dahl D"),
  country = c("Finland; Norway", "Finland; Norway", "Sweden", "Norway | Spain; Chile",
              "Chile", "Chile", "Japan | Korea", "Japan"),
  year = c(2018, 2019, 2021, 2021, 2022, 2023, 2019, 2020)
)
moved <- author_mobility(papers)
#> author_mobility: 4 authors with 2 or more papers read, followed by their written names: two people who share a name cannot be told apart (clean the names first with author_clean())
moved
#> Mobility of authors between countries: 1 migrants and 2 travellers among 4 authors with 2 or more papers
#>  rank    name      type      direction       origin destination destinations
#>     1 Aster A   migrant           <NA>      Finland      Sweden       Sweden
#>     1 Birch B traveller    directional       Norway       Spain        Spain
#>     3  Dahl D traveller nondirectional Japan; Korea        <NA>         <NA>
#>  first_year move_year last_year papers places returned followed_by
#>        2018      2021      2021      3      2    FALSE        name
#>        2018      2021      2021      3      2       NA        name
#>        2019        NA      2020      2      2       NA        name
#> 
#> types:
#>        type      direction authors percent
#>  not mobile           <NA>       1      25
#>     migrant           <NA>       1      25
#>   traveller    directional       1      25
#>   traveller nondirectional       1      25
#> 
#> flows:
#>     from     to migrants travellers authors
#>  Finland Sweden        1          0       1
#>   Norway  Spain        0          1       1
#> 
#> places:
#>    place authors not_mobile emigrants immigrants travellers_out travellers_in
#>    Chile       1          1         0          0              0             0
#>  Finland       1          0         1          0              0             0
#>    Japan       1          0         0          0              0             0
#>    Korea       1          0         0          0              0             0
#>   Norway       1          0         0          0              1             0
#>    Spain       1          0         0          0              0             1
#>   Sweden       1          0         0          1              0             0
#>  net
#>    0
#>   -1
#>    0
#>    0
#>    0
#>    0
#>    1
get_results(moved, analysis = "flows")
#>     from     to migrants travellers authors
#>  Finland Sweden        1          0       1
#>   Norway  Spain        0          1       1
get_results(moved, analysis = "places")
#>    place authors not_mobile emigrants immigrants travellers_out travellers_in
#>    Chile       1          1         0          0              0             0
#>  Finland       1          0         1          0              0             0
#>    Japan       1          0         0          0              0             0
#>    Korea       1          0         0          0              0             0
#>   Norway       1          0         0          0              1             0
#>    Spain       1          0         0          0              0             1
#>   Sweden       1          0         0          1              0             0
#>  net
#>    0
#>   -1
#>    0
#>    0
#>    0
#>    0
#>    1
```
