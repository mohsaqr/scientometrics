# Find the authors who move: migrants and travellers between countries or institutions

`author_mobility()` reads the affiliation of every author on every paper
and finds the authors who are in one place and later in another. It
answers "who moved, from where to where and when?", and "which countries
send and receive researchers?".

The places of an author are read year by year, and the places of the
first year are the **origin**. Following Robinson-Garcia et al. (2019):

- a **migrant** is later affiliated, in at least one year, without any
  place of the origin: the tie with the origin is broken. `returned`
  says whether a place of the origin comes back in a later year;

- a **traveller** adds a place while every year keeps a place of the
  origin. A traveller is `"directional"` when the origin is one place,
  and `"nondirectional"` when the first year already holds several
  places, so that no one place is the origin;

- an author always in one place is **not mobile**.

Only what the papers show is seen: a move that leaves no paper before or
after it is not found, and the year of a move is the year of the first
paper from the new place.

An author is followed from paper to paper by the identifier the data
gives (the column `author_ids` of a Scopus or OpenAlex export, one entry
per author), and an author with no identifier is followed by the written
name. A name is a weaker thread: it splits one author written two ways
and joins two people written alike, who then look like one author who
moved. The message counts the authors followed each way, the column
`followed_by` says which for every author listed, and `by_name = FALSE`
leaves out the authors with no identifier. Clean the names first with
[`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md).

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

  A bibliography, one row per paper, with the place of each author in
  the order of the authors: for countries the column `country` that
  [`country_extract()`](https://pak.dynasite.org/scientometrics/reference/country_extract.md)
  adds (or `AU_CO`).

- level:

  The places compared: `"country"` (the default) or `"institution"`,
  which needs a column `institutions` with one entry per author.

- n:

  The mobile authors shown, those with most papers first: a whole
  number, or `Inf` or `"all"` for every one. Default 20. It is the same
  authors everywhere: the table `authors` lists them, and both figures
  (the flows, and the map) draw the moves of those authors and of no
  other, so `n = 1` is one author and that author's one move. A figure
  that does not draw every mobile author says so in its caption: a
  traveller with no one origin is in no flow, and a country the map does
  not hold has no arrow. The tables `types`, `flows` and `places` always
  count every author read.

- min_papers:

  The fewest papers with a place and a year an author needs to be read:
  a whole number of 2 or more, since one paper shows no move. Default 2.

- span:

  The years read, as `c(first, last)`. Default `NULL`: all.

- sep:

  The separator between the authors of a paper. Default `";"`.

- by_name:

  Whether an author with no identifier is followed by the written name:
  `TRUE` (the default) or `FALSE`, which leaves those authorships out
  and counts them in the message. With `FALSE`, data that has no
  identifiers at all has no author to follow and is refused.

- drop:

  Years left out, such as `2026` for a year still under way or
  `c(2020, 2021)`: their papers are taken out before anything is
  counted, as those outside `span` are. Default `NULL`: none.

- plot:

  Whether to draw as well: `FALSE` (the default) or `TRUE`, the flows of
  the authors shown, migrants and travellers apart.
  `plot(x, type = "map")` and
  [`figure_map()`](https://pak.dynasite.org/scientometrics/reference/figure_map.md)
  draw those flows as arrows on a map of the world, each country shaded
  by its migrants in less its migrants out among the authors shown.

## Value

A `scientometrics_result`. Its main table `authors` has one row per
mobile author, most papers first: `rank`, `name`, `type` (`"migrant"` or
`"traveller"`), `direction` (of a traveller), `origin` (the places of
the first year), `destination` (the first new place), `destinations`
(every new place, in the order of the first paper from each),
`first_year`, `move_year` (the year of the first paper from a new
place), `last_year`, `papers`, `places`, `returned` (of a migrant) and
`followed_by` (`"identifier"` or `"name"`: how the author was followed
from paper to paper). Further tables, taken with
[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md):

- `types`: the authors of each type and their percent of the authors
  read;

- `flows`: one row per pair `from` and `to`, with `migrants`,
  `travellers` and `authors`, the largest first. A non-directional
  traveller has no origin and is in no flow;

- `places`: one row per place, with `authors` (ever there),
  `not_mobile`, `emigrants` and `immigrants` (migrants out and in),
  `travellers_out`, `travellers_in`, and `net` (immigrants less
  emigrants).

A message counts the authors followed by their identifiers and those
followed by name only, the authorships left out by `by_name = FALSE`,
and the papers left out because their authors and places do not line up.
An empty entry at the end of a list (`"A1;"` beside two authors) is an
author whose identifier or place is not known, and such a paper is read.
Raises `scientometrics_bad_input` when `data` has no place of each
author for the `level`, no author has `min_papers` papers, no author has
an identifier and `by_name = FALSE`, or an argument is outside the
values above.

## References

Robinson-Garcia, N., Sugimoto, C. R., Murray, D., Yegros-Yegros, A.,
Larivière, V., & Costas, R. (2019). The many faces of mobility: Using
bibliometric data to measure the movement of scientists. *Journal of
Informetrics, 13*(1), 50-63.
[doi:10.1016/j.joi.2018.11.002](https://doi.org/10.1016/j.joi.2018.11.002)

Moed, H. F., & Halevi, G. (2014). A bibliometric approach to tracking
international scientific migration. *Scientometrics, 101*(3), 1987-2001.
[doi:10.1007/s11192-014-1307-6](https://doi.org/10.1007/s11192-014-1307-6)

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
