# Mobility of authors

Mobility is the change of affiliation of an author between countries or
institutions. Affiliations on published papers give the origin, the
destination and the year of each move (Moed & Halevi, 2014). Mobile
scientists differ in the ties kept with the country of origin (Sugimoto
et al., 2017).

The methodology of the field analysis is described in López-Pernas, Saqr
and Apiola (2023), and the authors of computing education research in
Apiola et al. (2023).

## Data

The corpus is `computational_thinking` (760 papers), described in [The
development of a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
Authors are followed by OpenAlex identifier, and by name where the
identifier is missing.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Types of mobility

The countries of the first publication year of an author are the origin.
The classes follow Robinson-Garcia et al. (2019).

| Class | Definition |
|----|----|
| Not mobile | One country in all years |
| Migrant | At least one later year without any country of origin |
| Traveller, directional | One country of origin, kept in every year, and another country added later |
| Traveller, non-directional | Several countries in the first year, at least one kept in every year |

Authors with at least two papers are included.

\
`moved`` ``<-`` `[`authors`](https://pak.dynasite.org/scientometrics/reference/authors.md)`(``ct``, analysis ``=`` ``"mobility"``)`\
`mobility_types`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved``, table ``=`` ``"types"``)`\
`mobility_types`

| type       | direction      | authors | percent |
|:-----------|:---------------|--------:|--------:|
| not mobile |                |     353 |   95.15 |
| migrant    |                |       9 |    2.43 |
| traveller  | directional    |       7 |    1.89 |
| traveller  | nondirectional |       2 |   0.539 |

Of the 371 authors included, 353 (95.1%) are not mobile, 9 (2.4%) are
migrants and 9 (2.4%) are travellers. Seven of the travellers are
directional.

## Mobile authors

`move_year` is the year of the first paper from the new country.
`returned` marks migrants with a later paper from the country of origin.

\
`moved`

**Mobility of authors between countries: 9 migrants and 9 travellers
among 371 authors with 2 or more papers**

| rank | name | type | direction | origin | destination | destinations | first_year | move_year | last_year | papers | places | returned | followed_by |
|---:|:---|:---|:---|:---|:---|:---|---:|---:|---:|---:|---:|:---|:---|
| 1 | Alexander Repenning | migrant |  | United States | Switzerland | Switzerland | 2010 | 2017 | 2026 | 20 | 2 | no | identifier |
| 2 | Matti Tedre | migrant |  | Sweden | Finland | Finland | 2016 | 2020 | 2022 | 5 | 2 | no | identifier |
| 3 | Korbinian Moeller | traveller | directional | Germany | United Kingdom | United Kingdom | 2019 | 2020 | 2023 | 4 | 2 |  | identifier |
| 3 | Linda Mannila | traveller | directional | Sweden | Finland | Finland | 2017 | 2025 | 2026 | 4 | 2 |  | identifier |
| 3 | Manuel Ninaus | migrant |  | Germany | Austria | Austria | 2019 | 2023 | 2023 | 4 | 2 | no | identifier |
| 3 | Michael Lodi | traveller | directional | Italy | France | France | 2017 | 2019 | 2019 | 4 | 2 |  | identifier |
| 7 | Ferenc Kemeny | traveller | directional | Austria | Hungary | Hungary | 2020 | 2022 | 2025 | 3 | 2 |  | identifier |
| 7 | Karin Landerl | traveller | directional | Austria | Australia | Australia | 2020 | 2022 | 2025 | 3 | 2 |  | identifier |
| 7 | Solomon Sunday Oyelere | migrant |  | Finland | Sweden | Sweden | 2019 | 2021 | 2021 | 3 | 2 | no | identifier |
| 7 | Yifan Zhang | migrant |  | United States | China | China | 2021 | 2025 | 2025 | 3 | 2 | no | identifier |
| 11 | Bernadette Spieler | migrant |  | Germany | Switzerland | Switzerland | 2020 | 2022 | 2022 | 2 | 2 | no | identifier |
| 11 | Bhagya Munasinghe | traveller | directional | New Zealand | Sri Lanka | Sri Lanka | 2021 | 2023 | 2023 | 2 | 2 |  | identifier |
| 11 | Konstantinos Chorianopoulos | migrant |  | Norway | Greece | Greece | 2015 | 2019 | 2019 | 2 | 2 | no | identifier |
| 11 | Liina Malva | traveller | nondirectional | Estonia; Germany |  |  | 2024 |  | 2026 | 2 | 2 |  | identifier |
| 11 | Marika Parviainen | traveller | directional | Finland | Lithuania | Lithuania | 2023 | 2026 | 2026 | 2 | 2 |  | identifier |
| 11 | Martina Landman | migrant |  | Austria | United Kingdom | United Kingdom | 2023 | 2026 | 2026 | 2 | 2 | no | identifier |
| 11 | Melike Aslan-Unlu | migrant |  | United Kingdom | Turkey | Turkey | 2024 | 2026 | 2026 | 2 | 2 | no | identifier |
| 11 | Mohammed Saqr | traveller | nondirectional | Finland; Sweden |  |  | 2021 |  | 2025 | 2 | 2 |  | identifier |

**types**

| type       | direction      | authors | percent |
|:-----------|:---------------|--------:|--------:|
| not mobile |                |     353 |   95.15 |
| migrant    |                |       9 |    2.43 |
| traveller  | directional    |       7 |    1.89 |
| traveller  | nondirectional |       2 |   0.539 |

**flows**

| from           | to             | migrants | travellers | authors |
|:---------------|:---------------|---------:|-----------:|--------:|
| Sweden         | Finland        |        1 |          1 |       2 |
| Austria        | Australia      |        0 |          1 |       1 |
| Austria        | Hungary        |        0 |          1 |       1 |
| Austria        | United Kingdom |        1 |          0 |       1 |
| Finland        | Lithuania      |        0 |          1 |       1 |
| Finland        | Sweden         |        1 |          0 |       1 |
| Germany        | Austria        |        1 |          0 |       1 |
| Germany        | Switzerland    |        1 |          0 |       1 |
| Germany        | United Kingdom |        0 |          1 |       1 |
| Italy          | France         |        0 |          1 |       1 |
| New Zealand    | Sri Lanka      |        0 |          1 |       1 |
| Norway         | Greece         |        1 |          0 |       1 |
| United Kingdom | Turkey         |        1 |          0 |       1 |
| United States  | China          |        1 |          0 |       1 |
| United States  | Switzerland    |        1 |          0 |       1 |

**places**

| place | authors | not_mobile | emigrants | immigrants | travellers_out | travellers_in | net |
|:---|---:|---:|---:|---:|---:|---:|---:|
| United States | 216 | 214 | 2 | 0 | 0 | 0 | -2 |
| Germany | 20 | 16 | 2 | 0 | 1 | 0 | -2 |
| Netherlands | 14 | 14 | 0 | 0 | 0 | 0 | 0 |
| Finland | 13 | 8 | 1 | 1 | 1 | 1 | 0 |
| Ireland | 13 | 13 | 0 | 0 | 0 | 0 | 0 |
| United Kingdom | 11 | 8 | 1 | 1 | 0 | 1 | 0 |
| Austria | 10 | 6 | 1 | 1 | 2 | 0 | 0 |
| Chile | 9 | 9 | 0 | 0 | 0 | 0 | 0 |
| Italy | 7 | 6 | 0 | 0 | 1 | 0 | 0 |
| New Zealand | 7 | 6 | 0 | 0 | 1 | 0 | 0 |
| Sweden | 7 | 3 | 1 | 1 | 1 | 0 | 0 |
| Turkey | 7 | 6 | 0 | 1 | 0 | 0 | 1 |
| Spain | 6 | 6 | 0 | 0 | 0 | 0 | 0 |
| Brazil | 5 | 5 | 0 | 0 | 0 | 0 | 0 |
| Lithuania | 5 | 4 | 0 | 0 | 0 | 1 | 0 |
| Denmark | 4 | 4 | 0 | 0 | 0 | 0 | 0 |
| Greece | 4 | 3 | 0 | 1 | 0 | 0 | 1 |
| Switzerland | 4 | 2 | 0 | 2 | 0 | 0 | 2 |
| Estonia | 3 | 2 | 0 | 0 | 0 | 0 | 0 |
| Israel | 3 | 3 | 0 | 0 | 0 | 0 | 0 |
| Japan | 3 | 3 | 0 | 0 | 0 | 0 | 0 |
| Singapore | 3 | 3 | 0 | 0 | 0 | 0 | 0 |
| Australia | 2 | 1 | 0 | 0 | 0 | 1 | 0 |
| Canada | 2 | 2 | 0 | 0 | 0 | 0 | 0 |
| China | 2 | 1 | 0 | 1 | 0 | 0 | 1 |
| Taiwan | 2 | 2 | 0 | 0 | 0 | 0 | 0 |
| Belgium | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| Colombia | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| France | 1 | 0 | 0 | 0 | 0 | 1 | 0 |
| Hungary | 1 | 0 | 0 | 0 | 0 | 1 | 0 |
| Malta | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| Norway | 1 | 0 | 1 | 0 | 0 | 0 | -1 |
| Sri Lanka | 1 | 0 | 0 | 0 | 0 | 1 | 0 |

The moves are dated between 2017 and 2026. No migrant returned to the
country of origin within the corpus.

## Network of countries

An arrow leads from the country of origin to the destination, and the
width gives the number of authors. The size of a node gives the
in-degree: the number of countries from which authors arrived.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``, type ``=`` ``"network"``)`

![](mobility_files/figure-html/network-1.png)

Switzerland and the United Kingdom have the highest in-degree, 2.
Authors arrived in Switzerland from Germany and the United States, and
in the United Kingdom from Austria and Germany. Germany and Austria have
the highest out-degree, with three destinations each. Sweden and Finland
are the only pair with moves in both directions. Five countries have
departures only: Germany, Italy, New Zealand, Norway and the United
States.

## Flows

The flows give the number of migrants and travellers for each pair of
countries.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``)`

![](mobility_files/figure-html/flows-1.png)

The 16 moves form 15 flows. Two authors moved from Sweden to Finland,
one migrant and one traveller. Every other flow contains one author. The
two non-directional travellers have no single origin and are absent from
the flows.

## Gains and losses

The map shades each country by immigrants minus emigrants. Travellers
are excluded from the balance.

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``moved``, type ``=`` ``"map"``)`

![](mobility_files/figure-html/map-1.png)

Switzerland has a net gain of 2 migrants, and China, Greece and Turkey
of 1 each. Germany and the United States have a net loss of 2 each, and
Norway of 1.

## Mobility between institutions

The same classes apply to institutions. The column `author_institutions`
gives the institutions of each author.

\
`moved_institutions`` ``<-`` `[`author_mobility`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)`(``ct``, level ``=`` ``"institution"``, n ``=`` ``"all"``)`\
`institution_types`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved_institutions``, table ``=`` ``"types"``)`\
`institution_types`

| type       | direction      | authors | percent |
|:-----------|:---------------|--------:|--------:|
| not mobile |                |     292 |   78.71 |
| migrant    |                |      51 |   13.75 |
| traveller  | directional    |      11 |    2.96 |
| traveller  | nondirectional |      17 |    4.58 |

Of the 371 authors, 51 (13.7%) are migrants and 28 (7.5%) are travellers
between institutions, against 9 and 9 between countries. Three migrants
returned to the institution of origin.

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``moved_institutions``, label_size ``=`` ``0.6``)`

![](mobility_files/figure-html/institutions-network-1.png)

The 62 moves with a single origin connect 94 institutions. Michigan
State University has the highest in-degree, 3, with arrivals from Purdue
University, Rensselaer Polytechnic Institute and Utah State University.
Digital Promise, the University of Cambridge and the University of
Florida have an in-degree of 2. The only flow with two authors leads
from the University of Colorado Boulder to AgentSheets.

## Limits

The origin is the country of the first paper in the corpus; the country
of birth or training is unknown. Moves without a paper before and after
are invisible. The corpus covers eleven venues, and papers published
elsewhere can contain further moves. The 16 moves between countries
describe individual authors and are too few for comparisons between
countries.

Institutions are recorded under the names of OpenAlex. Two of the 62
moves between institutions are changes of name: Indiana University
Bloomington to Indiana University, and FHNW University of Applied
Sciences and Arts Northwestern Switzerland to Stiftung FHNW.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved``, table ``=`` ``"flows"``)``                        ``# migrants and travellers of each flow`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved``, table ``=`` ``"places"``)``                       ``# arrivals and departures of each country`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``moved_institutions``, table ``=`` ``"flows"``)``           ``# flows between institutions`\
[`author_mobility`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)`(``ct``, by_name ``=`` ``FALSE``)``                       ``# authors with an identifier only`\
[`author_mobility`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)`(``ct``, min_papers ``=`` ``3``)``                        ``# authors with at least three papers`\
[`author_mobility`](https://pak.dynasite.org/scientometrics/reference/author_mobility.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``2025``)``)``                  ``# moves within a period`

## References

Apiola, M., Saqr, M., & López-Pernas, S. (2023). The hands that made
computing education research: Top authors, networks, collaboration and
newcomers. In M. Apiola, S. López-Pernas, & M. Saqr (Eds.), *Past,
present and future of computing education research: A global
perspective* (pp. 101–119). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_6>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Moed, H. F., & Halevi, G. (2014). A bibliometric approach to tracking
international scientific migration. *Scientometrics, 101*(3), 1987–2001.
<https://doi.org/10.1007/s11192-014-1307-6>

Robinson-Garcia, N., Sugimoto, C. R., Murray, D., Yegros-Yegros, A.,
Larivière, V., & Costas, R. (2019). The many faces of mobility: Using
bibliometric data to measure the movement of scientists. *Journal of
Informetrics, 13*(1), 50–63. <https://doi.org/10.1016/j.joi.2018.11.002>

Sugimoto, C. R., Robinson-Garcia, N., Murray, D. S., Yegros-Yegros, A.,
Costas, R., & Larivière, V. (2017). Scientists have most impact when
they’re free to move. *Nature, 550*(7674), 29–31.
<https://doi.org/10.1038/550029a>
