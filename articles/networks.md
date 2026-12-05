# Bibliometric networks

A bibliometric network links the entries of a literature (authors,
keywords, countries, institutions, sources, cited references or the
papers themselves) by what the papers record about them. Three relations
are classical. Two authors are linked by co-authorship when they sign
the same paper (Newman, 2001). Two papers are bibliographically coupled
when they cite the same reference (Kessler, 1963). Two references are
co-cited when one paper cites both (Small, 1973). Co-authorship
describes who works with whom; coupling describes which works draw on
the same literature, and is fixed once the papers are published;
co-citation describes which works the field reads together, and changes
as the field goes on citing. A fourth relation, the co-occurrence of
keywords on the same paper, describes which topics are written about
together (Callon et al., 1983). The same relations apply to aggregates:
authors are coupled through the pooled references of their papers (Zhao
& Strotmann, 2008) and co-cited as the first authors of the references
(White & Griffith, 1981); countries collaborate when their institutions
sign the same paper (Luukkonen et al., 1993).

The network methods of this chapter are those of network research in
education, whose five decades Saqr, Poquet and López-Pernas (2022)
reviewed. They are taught step by step, with R, by Saqr et al. (2024)
for social network analysis, by Hernández-García et al. (2024) for the
detection of communities and by Saqr (2024) for temporal networks; Saqr
and López-Pernas (2022) compared the measures of centrality on a large
number of networks. The scientometric use of these networks to map a
field is set out by López-Pernas, Saqr and Apiola (2023), and was
applied to computing education research (Apiola et al., 2022) and to
computational thinking, the literature of this chapter, by Saqr, Ng,
Oyelere and Tedre (2021).

Everything in this chapter is one subject, networks, and is run in one
way:
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md)
with the data builds one network, `network =` names its nodes and
`type =` the link between them, and
[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
draws it.

\
`coauthors`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``)``                  ``# one network: its nodes and its link`\
`coauthors``                                                       ``# how it was built and its leading nodes`\
`coauthors_properties`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"properties"``)``  ``# one of its tables`\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``coauthors``, communities ``=`` ``TRUE``, seed ``=`` ``1``)``          ``# its figure`

The arguments of
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md):

| Argument | What it says | Default |
|----|----|----|
| `data` | The papers, one row per paper | a bibliography read by [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md) |
| `network` | The nodes: `"authors"`, `"keywords"`, `"keywords_plus"`, `"countries"`, `"institutions"`, `"sources"`, `"references"` or `"documents"` (the papers themselves); two or more kinds give a network of several layers | `"authors"` |
| `type` | The link between two nodes (the next table) | the first link of the nodes |
| `by` | Link the nodes by the entries of another field they share, in place of `type` | none |
| `counting` | How a paper counts for a link: `"full"`, `"fractional"`, `"paper"`, `"strength"`, or for co-authorship a count by place on the byline (`"harmonic"`, `"first_last"` and others) | `"full"` |
| `similarity` | How a link is put in proportion to its two ends: `"none"`, `"association"`, `"cosine"`, `"jaccard"`, `"inclusion"`, `"equivalence"` | `"none"` |
| `n` | How many entries the network holds: the `n` on most papers; `Inf` or `"all"` for every one | 50 |
| `threshold` | The smallest weight a link is kept at | 0 |
| `min_occur` | The fewest papers an entry is kept with | 1 |
| `prune` | Keep, for each node, this many of its heaviest links | every link |
| `filter_top` | Keep the links among this many nodes with most links | every node |
| `remove` | Entries to leave out, such as the search term | none |
| `span` | The first and the last year read, as `c(2007, 2016)` | every year |
| `measures` | The centralities of the nodes, the first of which ranks them | `"degree"`, `"strength"`, `"eigenvector"`, `"betweenness"` |
| `attention` | Weigh each entry by its place in the paper: `"proximity"`, `"lead"`, `"last"`, `"circular"` | none |
| `window`, `step`, `strategy` | Build the network period by period | one network of all the papers |
| `plot` | Draw the network as well | `FALSE` |

The links each kind of node has, given in `type`; the first is the
default.

| `network` | `type` | Two nodes are linked when |
|----|----|----|
| `"authors"` | `"collaboration"` | they sign the same paper |
|  | `"coupling"` | their papers cite the same reference |
|  | `"co_citation"` | a paper cites both, each as the first author of a reference |
|  | `"equivalence"` | their profiles of links are alike (cosine) |
| `"keywords"`, `"keywords_plus"` | `"co_occurrence"` | they are on the same paper |
| `"countries"`, `"institutions"` | `"collaboration"`, `"coupling"`, `"equivalence"` | as for authors |
| `"sources"` | `"coupling"`, `"co_citation"`, `"equivalence"` | their papers cite the same reference; a paper cites both |
| `"references"` | `"co_citation"`, `"equivalence"` | a paper cites both |
| `"documents"` | `"coupling"`, `"citation"`, `"equivalence"` | they cite the same reference; one cites the other |

[`figure_network()`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)
draws the network with the `cograph` package. Its arguments:

| Argument | What it says | Default |
|----|----|----|
| `data` | A network built by [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md) |  |
| `communities` | Colour the nodes by their community: `TRUE` for the Louvain method, or the name of another method such as `"walktrap"` | `FALSE` |
| `seed` | The seed of the layout, which starts from random positions | 42 |
| `layout` | The layout, such as `"kk"` or `"circle"` | `"gephi"` |

## Data and corpus

The data are the 760 papers on computational thinking published from
2007 to 2026 in the venues of computing education research, taken from
OpenAlex, which ship with the package as `computational_thinking`. The
networks use the authors, the keywords, the countries and institutions
of the authors, the venues and the cited references of each paper.
Authors and institutions are identified by name as recorded; names were
not disambiguated. The keywords are those OpenAlex assigns to a paper,
not those the authors chose. The references were written from the
OpenAlex identifiers of the cited works, so that a work has the same
text in every reference list that cites it; the few identifiers OpenAlex
could not resolve stay as identifiers.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`\
`by_strength`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"strength"``, ``"degree"``, ``"eigenvector"``, ``"betweenness"``)`

In the dense networks below nearly every node is linked to every other,
and the number of links ranks nothing; there the nodes are ranked by
strength, named first in `measures` (`by_strength`).

## Co-authorship of authors

The co-authorship network links two of the 50 authors with most papers
when they sign the same paper; every paper counts 1 and the links are
not normalised, so the weight of a link is the number of joint papers.
Each author is described by four centralities, which the `cograph`
package computes: degree, the number of co-authors in the network;
strength, the sum of the weights of the links, here the joint papers
with those co-authors (Opsahl et al., 2010); eigenvector centrality,
which is high for authors linked to other central authors (Bonacich,
1972); and betweenness, the number of shortest paths between other
authors that pass through the author (Freeman, 1978; Brandes, 2001).

\
`coauthors`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``)`\
`coauthors`\
`#> Network of authors (collaboration): 44 nodes, 97 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 97 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                      node degree_all strength_all eigenvector betweenness`\
`#>         TIFFANY M. BARNES         10           58       1.000      21.750`\
`#>           VERONICA CATETE         10           55       0.964       1.000`\
`#>               YIHUAN DONG         10           45       0.809       0.000`\
`#>            NICHOLAS LYTLE          9           45       0.823       0.000`\
`#>             BRADFORD MOTT          8           18       0.144      20.000`\
`#>  DANIELLE CADIEUX BOULDEN          8           31       0.538       4.500`\
`#>         DIANA M. FRANKLIN          8           25       0.000      41.333`\
`#>          AMAN KUMAR YADAV          7           12       0.000      46.667`\
`#>              DEEPTI JOSHI          7           39       0.654       0.583`\
`#>        JENNIFER L. ALBERT          7           41       0.693       7.833`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Of the 50 authors, 44 have a co-author among the others and form the
network, with 97 links. TIFFANY M. BARNES and VERONICA CATETE have the
most co-authors (10 each) and the largest strength (58 and 55 joint
papers with the other authors of the network). DIANA M. FRANKLIN and
AMAN KUMAR YADAV have fewer co-authors but the largest betweenness of
the ten listed (41.3 and 46.7): they join groups that are otherwise
apart. Their eigenvector centrality is 0 because they are not in the
component of TIFFANY M. BARNES, the only component this centrality
ranks.

The links, heaviest first:

\
`coauthors_edges`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"edges"``)`\
`coauthors_edges`

| from                  | to                    | weight | count |
|:----------------------|:----------------------|-------:|------:|
| TIFFANY M. BARNES     | VERONICA CATETE       |     12 |    12 |
| ALEXANDER REPENNING   | ASHOK RAM BASAWAPATNA |     11 |    11 |
| TIFFANY M. BARNES     | NICHOLAS LYTLE        |      9 |     9 |
| VERONICA CATETE       | NICHOLAS LYTLE        |      9 |     9 |
| JENNIFER L. ALBERT    | DEEPTI JOSHI          |      9 |     9 |
| ALEXANDER REPENNING   | KYU HAN KOH           |      9 |     9 |
| JENNIFER L. ALBERT    | ROBIN JOCIUS          |      9 |     9 |
| DEEPTI JOSHI          | ROBIN JOCIUS          |      9 |     9 |
| DIANA M. FRANKLIN     | JEAN SALAC            |      8 |     8 |
| MAYA ISRAEL           | WEI YAN               |      8 |     8 |
| TIFFANY M. BARNES     | YIHUAN DONG           |      8 |     8 |
| VERONICA CATETE       | YIHUAN DONG           |      8 |     8 |
| TIFFANY M. BARNES     | ERIC WIEBE            |      7 |     7 |
| ASHOK RAM BASAWAPATNA | KYU HAN KOH           |      7 |     7 |
| MERIJKE COENRAAD      | KYLE M. DUNBAR        |      7 |     7 |
| NICHOLAS LYTLE        | YIHUAN DONG           |      7 |     7 |
| MERIJKE COENRAAD      | ALESSANDRA RANGEL     |      7 |     7 |
| MAYA ISRAEL           | FEIYA LUO             |      7 |     7 |
| GORDON FRASER         | LUISA GREIFENSTEIN    |      7 |     7 |
| TIFFANY M. BARNES     | JENNIFER L. ALBERT    |      6 |     6 |

*20 of 97 rows shown; knitr::knit_print(x, n = "all") shows every row.*

The heaviest tie joins TIFFANY M. BARNES and VERONICA CATETE (12 joint
papers), followed by ALEXANDER REPENNING and ASHOK RAM BASAWAPATNA (11).
The properties of the network as a whole:

\
`coauthors_properties`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"properties"``)`\
`coauthors_properties`

| node_count | edge_count | density | component_count | diameter | mean_distance | min_cut | centralization_degree | centralization_in_degree | centralization_out_degree | centralization_betweenness | centralization_closeness | centralization_eigen | transitivity | reciprocity | assortativity_degree |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 44 | 97 | 0.103 | 7 | 2.17 | 0.879 | 0 | 0.136 |  |  | 0.053 | 0.647 | 0.824 | 0.721 |  | 0.525 |

The density is 0.103: 10.3% of the possible pairs of the 44 authors are
linked. The network has seven components, and its transitivity is 0.721,
the share of connected triples of authors that close into a triangle, as
they do in teams that publish together again and again. The degree
assortativity of 0.525 says that authors with many co-authors are mostly
linked to each other. Distances are measured with the weights inverted,
so that a strong tie is a short one: the length of a path is the sum of
1/weight over its links. The diameter, 2.17, and the mean distance,
0.879, are such lengths, not numbers of steps; the same holds for
betweenness and for every other measure that follows paths.

Communities of authors are found by the Louvain method (Blondel et al.,
2008). In the figure each community has its own colour, the nodes are
sized by strength and the links are as wide as their weight. The layout
starts from random positions; `seed` fixes them, so that the figure is
the same at every run.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``coauthors``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/coauthors-plot-1.png)

The Louvain method finds ten communities. The largest gathers TIFFANY M.
BARNES, VERONICA CATETE, NICHOLAS LYTLE, YIHUAN DONG and six other
authors, joined by the widest links of the figure; ALEXANDER REPENNING,
ASHOK RAM BASAWAPATNA, KYU HAN KOH and HILARIE NICKERSON form a second;
MAYA ISRAEL with WEI YAN, FEIYA LUO and RUOHAN LIU a third; MERIJKE
COENRAAD, ALESSANDRA RANGEL, KYLE M. DUNBAR, AMAN KUMAR YADAV and their
co-authors a fourth. DIANA M. FRANKLIN sits between groups, as her
betweenness said. GORDON FRASER, LUISA GREIFENSTEIN and BARBARA SABITZER
stand at the edge, linked to each other.

## Bibliographic coupling of authors

Two authors are bibliographically coupled when their papers cite the
same reference, and the weight of the link is the number of references
they share (Zhao & Strotmann, 2008). Nearly every pair of active authors
shares some reference, so the network is kept to 30 authors (`n = 30`),
and each author keeps its three heaviest links (`prune = 3`).

\
`coupled`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``, type ``=`` ``"coupling"``, n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`coupled`\
`#> Network of authors (coupling): 30 nodes, 76 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when their papers cite the same reference`\
`#>   counting    each shared reference adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 435 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 76 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                   node strength_all degree_all eigenvector betweenness`\
`#>          MOHAMMED SAQR         1078          6    1.000000         100`\
`#>            HUNG NGUYEN          988          4    0.996025           0`\
`#>            LAURI MALMI          988          4    0.996025           0`\
`#>           MIKKO APIOLA          988          4    0.996025           0`\
`#>  SONSOLES LOPEZ-PERNAS          988          4    0.996025           0`\
`#>      DIANA M. FRANKLIN          872         14    0.000257         110`\
`#>            MAYA ISRAEL          631         18    0.002279         195`\
`#>       AMAN KUMAR YADAV          527         10    0.002486          69`\
`#>        MARK WARSCHAUER          489          5    0.000115          48`\
`#>   SHARIN RAWHIYA JACOB          486          5    0.000319          45`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Before pruning, all 435 pairs of the 30 authors are coupled; pruning
leaves 76 links. MOHAMMED SAQR has the largest strength (1,078 shared
references), and HUNG NGUYEN, LAURI MALMI, MIKKO APIOLA and SONSOLES
LOPEZ-PERNAS follow with 988 each and an eigenvector centrality of
0.996: they are coupled through the references of the papers they wrote
together. The references of all the papers of an author are pooled, so
co-authors are always coupled, and coupling partly repeats
co-authorship. MAYA ISRAEL keeps the most links (18) and the largest
betweenness (195).

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``coupled``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/coupled-plot-1.png)

The five authors who wrote together (MOHAMMED SAQR, SONSOLES
LOPEZ-PERNAS, MIKKO APIOLA, LAURI MALMI and HUNG NGUYEN) form one
community, joined by the widest links of the figure. The other
communities gather authors whose papers cite alike: AMAN KUMAR YADAV,
KYLE M. DUNBAR, MERIJKE COENRAAD and SHARIN RAWHIYA JACOB in one; MAYA
ISRAEL, MATTI TEDRE, ALEXANDER REPENNING, VALENTINA DAGIENE and others
in another.

## Co-citation of authors

Two authors are co-cited when one paper cites works of both. The nodes
are the authors the field cites, each read as the first author of a
reference (White & Griffith, 1981), and written as in the reference
lists, with initials. Co-citation needs the cited author to be read in
each reference; the construction says in how many it was.

\
`cocited`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``, type ``=`` ``"co_citation"``, n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`cocited`\
`#> Network of authors (co-citation): 30 nodes, 85 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when a paper cites both, each as the first author of a reference; the first author was read in 17,807 of 17,873 references (99.6%)`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 435 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 85 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>              node strength_all degree_all eigenvector betweenness`\
`#>           WING JM         1475         28       1.000       355.5`\
`#>          GROVER S         1112         28       0.849        36.5`\
`#>        WEINTROP D          536         15       0.548         0.0`\
`#>          YADAV AK          349          9       0.422         1.0`\
`#>            BARR V          254          6       0.362         0.0`\
`#>  ROMÁN-GONZÁLEZ M          233          6       0.303         0.0`\
`#>          SHUTE VJ          226          5       0.307         0.0`\
`#>         PAPERT SA          170          3       0.321         0.0`\
`#>        DENNING PJ          168          4       0.274         0.0`\
`#>            LEE IA          158          4       0.257         0.0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

The first author was read in 17,807 of the 17,873 references (99.6%).
WING JM (strength 1,475, 28 links) and GROVER S (1,112, 28 links) are
among the three most co-cited authors of nearly every other cited
author; WEINTROP D follows with 536 and 15 links.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``cocited``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/cocited-plot-1.png)

WING JM and GROVER S are at the centre, each linked to almost every
other node. Louvain finds three communities: one around WING JM (with
PAPERT SA, BARR V, DENNING PJ, RESNICK M, GUZDIAL M and YADAV AK), one
around GROVER S (with WEINTROP D, LYE SY, LEE IA, KAFAI YB and BERS MU),
and a third of four authors (SHUTE VJ, ROMÁN-GONZÁLEZ, TANG X, DAGIENĖ
V). One node, W7097357612, is the OpenAlex identifier of a cited work
for which OpenAlex gave no usable description, read as if it were a
first author: the work is cited often, but its name is missing from the
data.

## Co-occurrence of keywords

The co-occurrence of keywords links two keywords on the same paper
(Callon et al., 1983). The search term of the corpus, *computational
thinking*, is on almost every paper and co-occurs with every other
keyword; it is left out (`remove`). The 30 most frequent of the other
keywords form a dense network, so each keeps its three heaviest links.

\
`topics`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"keywords"``, remove ``=`` ``"computational thinking"``, n ``=`` ``30``, prune ``=`` ``3``,`\
`                   measures ``=`` ``by_strength``)`\
`#> analyse_networks: remove: keywords: 1 of 1 values found; 731 entries removed from 731 papers; 1 papers left with none`\
`topics`\
`#> Network of keywords (co-occurrence): 30 nodes, 88 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       keywords, read in the column DE`\
`#>   link        two keywords are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 321 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 88 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                              node strength_all degree_all eigenvector betweenness`\
`#>             PROGRAMMING EDUCATION          151         18       1.000       212.5`\
`#>  TEACHER PROFESSIONAL DEVELOPMENT          123         12       0.844       213.0`\
`#>        COMPUTER SCIENCE EDUCATION           99         12       0.771        58.5`\
`#>        ELEMENTARY SCHOOL STUDENTS           67          8       0.619        55.0`\
`#>                     DECOMPOSITION           56          6       0.121         3.0`\
`#>                           SCRATCH           54          9       0.422        25.0`\
`#>              ALGORITHMIC THINKING           51          6       0.190        45.5`\
`#>                       ABSTRACTION           48          4       0.106         2.0`\
`#>       JUNIOR HIGH SCHOOL STUDENTS           42          8       0.342         3.0`\
`#>                    K-12 EDUCATION           39          5       0.416         1.0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

*Computational thinking* is on 731 of the 760 papers. Of the others,
PROGRAMMING EDUCATION has the largest strength (151) and the most links
(18), followed by TEACHER PROFESSIONAL DEVELOPMENT (123) and COMPUTER
SCIENCE EDUCATION (99).

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``topics``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/topics-plot-1.png)

Three communities appear. The first holds the learning of programming in
school (PROGRAMMING EDUCATION, SCRATCH, BLOCK-BASED PROGRAMMING,
ELEMENTARY and JUNIOR HIGH SCHOOL STUDENTS, STUDENT MOTIVATION, GENDER
DIFFERENCES); the second the teachers and the curriculum (TEACHER
PROFESSIONAL DEVELOPMENT, PRE-SERVICE TEACHERS, COMPUTER SCIENCE
EDUCATION, CURRICULUM DEVELOPMENT, K-12 EDUCATION); the third the parts
of computational thinking and their assessment (ABSTRACTION,
DECOMPOSITION, ALGORITHMIC THINKING, PROBLEM SOLVING, DEBUGGING,
ASSESSMENT OF COMPUTATIONAL THINKING).

## Collaboration of countries

Two countries collaborate when authors from both sign the same paper
(Luukkonen et al., 1993). The country of each author is the one OpenAlex
records for the author’s institution.

\
`nations`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"countries"``)`\
`nations`\
`#> Network of countries (collaboration): 38 nodes, 86 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       countries, read in the column AU_CO`\
`#>   link        two countries are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 86 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>            node degree_all strength_all eigenvector betweenness`\
`#>   UNITED STATES         23           46       1.000      450.38`\
`#>         GERMANY         13           21       0.378      118.23`\
`#>       AUSTRALIA         11           13       0.345       15.28`\
`#>         IRELAND         10           16       0.557       43.00`\
`#>     NEW ZEALAND         10           21       0.806       41.08`\
`#>           SPAIN          9           11       0.265       44.67`\
`#>         FINLAND          8           13       0.258       94.92`\
`#>       LITHUANIA          8            9       0.163        4.75`\
`#>  UNITED KINGDOM          7           13       0.308      131.47`\
`#>           ITALY          6            6       0.108       55.93`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Of the 50 countries with most authorships, 38 share a paper with another
and form 86 links. The UNITED STATES collaborates with the most
countries (23) and has the largest strength (46 shared papers),
eigenvector centrality and betweenness; GERMANY follows with 13
partners, and GERMANY and NEW ZEALAND share the second largest strength
(21). An author with two countries counts for both.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``nations``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/nations-plot-1.png)

The widest link joins the UNITED STATES and NEW ZEALAND. Louvain finds
six communities, partly regional. The largest two have ten countries
each: the United States with New Zealand, Ireland, the Netherlands,
Canada and five others; and Finland, Sweden, Lithuania, Estonia, Poland,
France and Italy with India, Nigeria and Chile. Germany, the United
Kingdom, Austria, Turkey and Hungary are in a third, with Peru and
Egypt; Spain, Argentina and Brazil form a fourth; Australia, Norway,
China, Malaysia, Indonesia and Greece a fifth; Hong Kong and Macao the
sixth.

## Collaboration of institutions

Two institutions collaborate when authors from both sign the same paper.

\
`places`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"institutions"``)`\
`places`\
`#> Network of institutions (collaboration): 40 nodes, 78 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       institutions, read in the column AU_UN`\
`#>   link        two institutions are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 78 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                             node degree_all strength_all eigenvector betweenness`\
`#>            UNIVERSITY OF FLORIDA         10           20      0.6729       177.8`\
`#>        MICHIGAN STATE UNIVERSITY          9           14      0.3573       222.0`\
`#>            UNIVERSITY OF CHICAGO          9           21      0.7927       129.0`\
`#>  NORTH CAROLINA STATE UNIVERSITY          8           18      1.0000       150.5`\
`#>                DEPAUL UNIVERSITY          7            7      0.1321        43.5`\
`#>                  DIGITAL PROMISE          7            9      0.2729        40.5`\
`#>                SRI INTERNATIONAL          6            7      0.1961        19.0`\
`#>       UNIVERSITY OF PENNSYLVANIA          6            7      0.2409        13.5`\
`#>            UTAH STATE UNIVERSITY          6           10      0.1147        52.0`\
`#>               UTRECHT UNIVERSITY          6            6      0.0519        96.0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Of the 50 institutions, 40 share a paper with another, with 78 links.
The UNIVERSITY OF FLORIDA has the most partners (10), the UNIVERSITY OF
CHICAGO the largest strength (21), NORTH CAROLINA STATE UNIVERSITY the
largest eigenvector centrality and MICHIGAN STATE UNIVERSITY the largest
betweenness (222).

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``places``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/places-plot-1.png)

The communities are groups of institutions that write together: the
UNIVERSITY OF GRONINGEN, RADBOUD UNIVERSITY NIJMEGEN and the OPEN
UNIVERSITY OF THE NETHERLANDS form one; the CITADEL, the COLLEGE OF
CHARLESTON, NORTH CAROLINA STATE UNIVERSITY and the UNIVERSITY OF TEXAS
another; DIGITAL PROMISE, SRI INTERNATIONAL, the GEORGIA INSTITUTE OF
TECHNOLOGY and the UNIVERSITY OF MARYLAND a third. The UNIVERSITY OF
AUCKLAND and UNIVERSITY COLLEGE DUBLIN are linked only to each other.

## Coupling and co-citation of sources

Two sources are coupled when their papers cite the same reference. The
corpus comes from eleven venues, and all eleven are kept.

\
`venues`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"sources"``, measures ``=`` ``by_strength``)`\
`venues`\
`#> Network of sources (coupling): 11 nodes, 55 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       sources, read in the column SO`\
`#>   link        two sources are linked when their papers cite the same reference`\
`#>   counting    each shared reference adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 55 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                                                                                node strength_all`\
`#>                      ACM TECHNICAL SYMPOSIUM ON COMPUTER SCIENCE EDUCATION (SIGCSE)         2321`\
`#>                                                          COMPUTER SCIENCE EDUCATION         2298`\
`#>                                             ACM TRANSACTIONS ON COMPUTING EDUCATION         2151`\
`#>                                                            INFORMATICS IN EDUCATION         1846`\
`#>  ACM CONFERENCE ON INNOVATION AND TECHNOLOGY IN COMPUTER SCIENCE EDUCATION (ITICSE)         1616`\
`#>                               WORKSHOP IN PRIMARY AND SECONDARY COMPUTING EDUCATION         1438`\
`#>                      INTERNATIONAL JOURNAL OF COMPUTER SCIENCE EDUCATION IN SCHOOLS         1417`\
`#>               KOLI CALLING INTERNATIONAL CONFERENCE ON COMPUTING EDUCATION RESEARCH         1395`\
`#>                 ACM CONFERENCE ON INTERNATIONAL COMPUTING EDUCATION RESEARCH (ICER)         1235`\
`#>                                  ACM GLOBAL COMPUTING EDUCATION CONFERENCE (COMPED)          280`\
`#>  degree_all eigenvector betweenness`\
`#>          10       0.998          16`\
`#>          10       1.000           3`\
`#>          10       0.948           0`\
`#>          10       0.820           0`\
`#>          10       0.729           0`\
`#>          10       0.646           0`\
`#>          10       0.649           0`\
`#>          10       0.632           0`\
`#>          10       0.575           0`\
`#>          10       0.124           0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Every pair of the 11 venues shares references (55 links). The SIGCSE
Technical Symposium (strength 2,321), COMPUTER SCIENCE EDUCATION (2,298)
and ACM TRANSACTIONS ON COMPUTING EDUCATION (2,151) share the most; the
ACM GLOBAL COMPUTING EDUCATION CONFERENCE is the last of the ten listed
(280), and the eleventh venue, the Australasian Computing Education
Conference, is not listed.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``venues``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/venues-plot-1.png)

The figure is a complete graph: Louvain finds one community, and only
the widths of the links tell the venues apart.

Two sources are co-cited when one paper cites a work in each. The source
of each reference is read from the text of the reference.

\
`read_venues`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"sources"``, type ``=`` ``"co_citation"``, n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`read_venues`\
`#> Network of sources (co-citation): 30 nodes, 86 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       sources, read in the column SO`\
`#>   link        two sources are linked when a paper cites both; the source was read in 16,951 of 17,873 references (94.8%)`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 435 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 86 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                                                                                node strength_all`\
`#>                                                           COMMUNICATIONS OF THE ACM         3119`\
`#>                      ACM TECHNICAL SYMPOSIUM ON COMPUTER SCIENCE EDUCATION (SIGCSE)         3053`\
`#>                                                               COMPUTERS & EDUCATION         1880`\
`#>                                             ACM TRANSACTIONS ON COMPUTING EDUCATION          785`\
`#>  ACM CONFERENCE ON INNOVATION AND TECHNOLOGY IN COMPUTER SCIENCE EDUCATION (ITICSE)          734`\
`#>                                                                         ACM INROADS          463`\
`#>                                                          COMPUTER SCIENCE EDUCATION          430`\
`#>                 ACM CONFERENCE ON INTERNATIONAL COMPUTING EDUCATION RESEARCH (ICER)          378`\
`#>                                                         COMPUTERS IN HUMAN BEHAVIOR          376`\
`#>                                                              EDUCATIONAL RESEARCHER          373`\
`#>  degree_all eigenvector betweenness`\
`#>          29       1.000         250`\
`#>          29       0.994         110`\
`#>          22       0.673           0`\
`#>           7       0.480           0`\
`#>           7       0.415           0`\
`#>           4       0.342           0`\
`#>           3       0.352           0`\
`#>           3       0.287           0`\
`#>           3       0.303           0`\
`#>           3       0.308           0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

The source was read in 16,951 of the 17,873 references (94.8%).
COMMUNICATIONS OF THE ACM (strength 3,119) and the SIGCSE Technical
Symposium (3,053) are among the three most co-cited sources of nearly
every other source (29 links each), followed by COMPUTERS & EDUCATION
(1,880, 22 links).

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``read_venues``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/read-venues-plot-1.png)

Louvain finds two communities: one of venues of computing education (the
SIGCSE Technical Symposium, ITiCSE, ICER, ACM TRANSACTIONS ON COMPUTING
EDUCATION, ACM INROADS, the SIGCSE BULLETIN) and one mostly of journals
of educational research and technology, with COMMUNICATIONS OF THE ACM
at its centre (COMPUTERS & EDUCATION, COMPUTERS IN HUMAN BEHAVIOR,
EDUCATIONAL RESEARCHER, the BRITISH JOURNAL OF EDUCATIONAL TECHNOLOGY).
The split is not clean: COMPUTER SCIENCE EDUCATION, INFORMATICS IN
EDUCATION and Koli Calling fall in the second. A source is read from the
text of a reference, so a source written in two ways would be two nodes.

## Co-citation of references

Two cited works are co-cited when one paper cites both (Small, 1973).
The nodes are the 30 most cited references, each keeping its three
heaviest links.

\
`cited_works`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"references"``, n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`cited_works`\
`#> Network of references (co-citation): 30 nodes, 90 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       references, read in the column CR`\
`#>   link        two cited references are linked when a paper cites both`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 431 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 90 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                                                                                                                                                      node`\
`#>                                                                           WING JM, 2006, COMMUNICATIONS OF THE ACM, V49, P33, DOI 10.1145/1118178.1118215`\
`#>                                                                            GROVER S, 2013, EDUCATIONAL RESEARCHER, V42, P38, DOI 10.3102/0013189X12463051`\
`#>                                                                                           BARR V, 2011, ACM INROADS, V2, P48, DOI 10.1145/1929887.1929905`\
`#>                                                                  SHUTE VJ, 2017, EDUCATIONAL RESEARCH REVIEW, V22, P142, DOI 10.1016/J.EDUREV.2017.09.003`\
`#>                                                             ROMÁN-GONZÁLEZ M, 2016, COMPUTERS IN HUMAN BEHAVIOR, V72, P678, DOI 10.1016/J.CHB.2016.08.047`\
`#>                                                   WEINTROP D, 2015, JOURNAL OF SCIENCE EDUCATION AND TECHNOLOGY, V25, P127, DOI 10.1007/S10956-015-9581-5`\
`#>                                                                                                                                           PAPERT SA, 1980`\
`#>                                                                        LYE SY, 2014, COMPUTERS IN HUMAN BEHAVIOR, V41, P51, DOI 10.1016/J.CHB.2014.09.012`\
`#>                                                                     TANG X, 2020, COMPUTERS & EDUCATION, V148, P103798, DOI 10.1016/J.COMPEDU.2019.103798`\
`#>  WING JM, 2008, PHILOSOPHICAL TRANSACTIONS OF THE ROYAL SOCIETY A MATHEMATICAL PHYSICAL AND ENGINEERING SCIENCES, V366, P3717, DOI 10.1098/RSTA.2008.0118`\
`#>  strength_all degree_all eigenvector betweenness`\
`#>           998         29       1.000         388`\
`#>           681         28       0.797           0`\
`#>           378         16       0.556           0`\
`#>           266         11       0.426           0`\
`#>           191          7       0.351           0`\
`#>           176          6       0.381           0`\
`#>           136          4       0.351           0`\
`#>           125          5       0.292           0`\
`#>           104          4       0.221           0`\
`#>            95          5       0.223           0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Wing (2006) has the largest strength (998) and is among the three most
co-cited references of all 29 others; Grover (2013) follows (681, 28
links), then Barr (2011; 378, 16 links).

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``cited_works``, communities ``=`` ``TRUE``, seed ``=`` ``2``)`

![](networks_files/figure-html/cited-works-plot-1.png)

Louvain finds three communities: one around Wing (2006), with Barr
(2011), Papert (1980), Denning (2017) and Lye (2014); one around Grover
(2013), with Weintrop (2015), Wing (2008) and Werner (2012); and one of
works from 2011 to 2020, among them Shute (2017), Román-González (2016),
Tang (2020) and Hsu (2018). The node W7097357612 is the OpenAlex
identifier of a cited work without a usable description: one work, cited
often, whose name is missing. The seed 2 is used here; a seed is any
number, and another gives another arrangement of the same network.

## Bibliographic coupling of papers

Two papers of the corpus are coupled when they cite the same reference
(Kessler, 1963), and the weight is the number of references they share.
For papers, `n` keeps the 30 with the longest reference lists.

\
`papers`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"documents"``, n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`papers`\
`#> Network of papers (coupling): 30 nodes, 76 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       the papers themselves, read in the column CR`\
`#>   link        two papers are linked when their papers cite the same reference`\
`#>   counting    each shared reference adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 354 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 76 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>  node`\
`#>   434`\
`#>   281`\
`#>     8`\
`#>   309`\
`#>   742`\
`#>   232`\
`#>    58`\
`#>   104`\
`#>   122`\
`#>    54`\
`#>                                                                                                     paper`\
`#>                                          Christiane Gresse von Wangenheim, 2018, Informatics in Education`\
`#>                                                    Nathalia da Cruz Alves, 2019, Informatics in Education`\
`#>                                                       Peter James Denning, 2021, Informatics in Education`\
`#>                                                                Arif Rafiq, 2023, Informatics in Education`\
`#>                                                Lauri Malmi, 2025, ACM Transactions on Computing Education`\
`#>                                             Heather Killen, 2023, ACM Transactions on Computing Education`\
`#>  Sebastian Mateos Nicolajsen, 2021, Koli Calling International Conference on Computing Education Research`\
`#>                                                     Halil Ibrahim Haseski, 2019, Informatics in Education`\
`#>                                                      Ermias Abebe Kassa, 2022, Computer Science Education`\
`#>                                          Alejandro Espinal, 2024, ACM Transactions on Computing Education`\
`#>  strength_all degree_all eigenvector betweenness`\
`#>            84          6     1.00000        22.0`\
`#>            79          4     0.99915        24.0`\
`#>            78         10     0.07576       116.0`\
`#>            58          9     0.02229        41.2`\
`#>            48          9     0.28277       111.0`\
`#>            45          5     0.00755        43.0`\
`#>            44          7     0.03256        28.2`\
`#>            42          6     0.02388        67.2`\
`#>            39          7     0.02441         7.0`\
`#>            36          6     0.00892        20.5`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

The papers of Gresse von Wangenheim (2018) and da Cruz Alves (2019) in
*Informatics in Education* have the largest strength (84 and 79 shared
references), the paper of Denning (2021) the most links (10).

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``papers``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/papers-plot-1.png)

The widest link joins the papers of Gresse von Wangenheim (2018) and da
Cruz Alves (2019), which share more references than any other pair. The
papers fall into five communities, and the paper of Denning (2021) links
several of them.

## Equivalence of references

Equivalence compares the profiles of two nodes: the cosine of their rows
of co-occurrence, which is high when two references are co-cited with
the same other references, whether or not they are often co-cited with
each other. `counting` and `similarity` do not apply to it.

\
`alike`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"references"``, type ``=`` ``"equivalence"``, n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`alike`\
`#> Network of references (equivalence): 30 nodes, 74 links`\
`#>   papers    the papers the network is built from, 2007 to 2026`\
`#>   nodes     references, read in the column CR`\
`#>   link      two cited references are linked by how alike their profiles are (cosine)`\
`` #>   counting  `counting` and `similarity` are not used for type = "equivalence" ``\
`#>   kept      entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 431 links`\
`#>   prune     the 3 heaviest links of each node (bibnets::prune()): 74 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                                                                                                                    node`\
`#>                                          GROVER S, 2013, EDUCATIONAL RESEARCHER, V42, P38, DOI 10.3102/0013189X12463051`\
`#>                                         WING JM, 2006, COMMUNICATIONS OF THE ACM, V49, P33, DOI 10.1145/1118178.1118215`\
`#>                                                         BARR V, 2011, ACM INROADS, V2, P48, DOI 10.1145/1929887.1929905`\
`#>                                SHUTE VJ, 2017, EDUCATIONAL RESEARCH REVIEW, V22, P142, DOI 10.1016/J.EDUREV.2017.09.003`\
`#>                                      LYE SY, 2014, COMPUTERS IN HUMAN BEHAVIOR, V41, P51, DOI 10.1016/J.CHB.2014.09.012`\
`#>                           ROMÁN-GONZÁLEZ M, 2016, COMPUTERS IN HUMAN BEHAVIOR, V72, P678, DOI 10.1016/J.CHB.2016.08.047`\
`#>                 WEINTROP D, 2015, JOURNAL OF SCIENCE EDUCATION AND TECHNOLOGY, V25, P127, DOI 10.1007/S10956-015-9581-5`\
`#>                                                              ANGELI C, 2016, EDUCATIONAL TECHNOLOGY & SOCIETY, V19, P47`\
`#>  SEITER LM, 2013, ACM CONFERENCE ON INTERNATIONAL COMPUTING EDUCATION RESEARCH (ICER), P59, DOI 10.1145/2493394.2493403`\
`#>                                                                                                         PAPERT SA, 1980`\
`#>  strength_all degree_all eigenvector betweenness`\
`#>          5.49         18       1.000         178`\
`#>          3.25         10       0.689          77`\
`#>          3.23         10       0.706          68`\
`#>          2.88          9       0.483          70`\
`#>          2.22          8       0.522          29`\
`#>          2.00          6       0.369          15`\
`#>          1.79          6       0.433          24`\
`#>          1.39          5       0.313           4`\
`#>          1.34          5       0.223           8`\
`#>          1.22          4       0.376           0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Grover (2013) has the largest strength (5.49) and the most links (18):
its profile of co-citation is the most like those of the other
references. Wing (2006), which leads the co-citation network by count,
is second here (3.25).

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``alike``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/alike-plot-1.png)

The links are of nearly equal width: cosines of profiles vary less than
counts. Of the four communities, one gathers Shute (2017),
Román-González (2016), Tang (2020), Hsu (2018) and five other works,
cited together with the same other references.

## Authors linked by their keywords

`by` links the nodes by the entries of another field they share: here
two authors are linked by the keywords of their papers, a map of who
writes on the same topics.

\
`shared_topics`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``, by ``=`` ``"keywords"``, n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`shared_topics`\
`#> Network of authors (by keywords): 30 nodes, 82 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they share an entry of keywords, read in the column DE`\
`#>   counting    each shared reference adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 435 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 82 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                 node strength_all degree_all eigenvector betweenness`\
`#>    TIFFANY M. BARNES          420         19     1.00000       210.5`\
`#>      VERONICA CATETE          308         13     0.90116        10.0`\
`#>          MAYA ISRAEL          190         10     0.02274       124.5`\
`#>  ALEXANDER REPENNING          189         11     0.19651        85.5`\
`#>       NICHOLAS LYTLE          182          6     0.69164         0.0`\
`#>          YIHUAN DONG          167          5     0.66844         0.0`\
`#>         DEEPTI JOSHI          145          5     0.46357         0.0`\
`#>         ROBIN JOCIUS          145          5     0.46357         0.0`\
`#>    DIANA M. FRANKLIN          131          5     0.00507        55.0`\
`#>   JENNIFER L. ALBERT          127          4     0.38870         2.0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

TIFFANY M. BARNES (strength 420, 19 links) and VERONICA CATETE (308)
lead, as they lead the co-authorship network: authors who write together
share their keywords.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``shared_topics``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/shared-topics-plot-1.png)

The communities are close to those of co-authorship: TIFFANY M. BARNES,
VERONICA CATETE, NICHOLAS LYTLE and YIHUAN DONG in one; ALEXANDER
REPENNING, ASHOK RAM BASAWAPATNA and KYU HAN KOH in another; MAYA
ISRAEL, WEI YAN and RUOHAN LIU in a third. Authors who write together
use the same keywords, so linking by keywords repeats much of
co-authorship.

## Networks of two kinds of node

With two or more kinds of node in `network`, the network has one layer
per kind, and an entry of one layer is linked to an entry of the next by
the papers that hold both. Here the 12 countries with most authorships
are linked to the 12 most frequent keywords.
[`figure_alluvial()`](https://pak.dynasite.org/scientometrics/reference/figure_alluvial.md)
draws it, with each entry a block and each link a band as wide as its
papers.

\
`flows`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"countries"``, ``"keywords"``)``, remove ``=`` ``"computational thinking"``, n ``=`` ``12``)`\
`#> analyse_networks: remove: 1 of 1 values found in keywords; 731 entries left out`\
`flows`\
`#> Network of countries, keywords (bipartite): 24 nodes, 110 links`\
`#>   papers  the papers read`\
`#>   layers  one layer for each kind of node, in this order: countries, keywords`\
`#>   link    two entries of neighbouring layers are linked by the papers that hold both; the weight is that number of papers`\
`#>   kept    the entries on most papers of each layer; an entry with no link to a neighbouring layer is not a node`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                              node     layer papers degree_all strength_all`\
`#>                     United States countries   1521         12          364`\
`#>             programming education  keywords    129         12          106`\
`#>                            Brazil countries     52         11           21`\
`#>                           Finland countries     69         11           31`\
`#>                       Netherlands countries     78         11           24`\
`#>                            Turkey countries     56         11           39`\
`#>        computer science education  keywords    112         11           92`\
`#>  teacher professional development  keywords    118         11          103`\
`#>                           Germany countries     95         10           61`\
`#>                    United Kingdom countries     56         10           43`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

The UNITED STATES writes on all 12 keywords (strength 364) and is the
largest block. The column `papers` counts, for the countries, the
authorships rather than the papers: 1,521 for the United States, more
than the 760 papers of the corpus.

\
[`figure_alluvial`](https://pak.dynasite.org/scientometrics/reference/figure_alluvial.md)`(``flows``)`

![](networks_files/figure-html/flows-plot-1.png)

The bands of the UNITED STATES go to every keyword, widest to TEACHER
PROFESSIONAL DEVELOPMENT, PROGRAMMING EDUCATION and COMPUTER SCIENCE
EDUCATION. The other countries are small blocks whose bands spread over
the keywords. Each block is named beside it; the colours repeat and
carry no meaning.

## Full and fractional counting

Every network above counts each paper 1 for each of its links (full
counting). Let $`B`$ be the $`m \times n`$ matrix of $`m`$ papers by
$`n`$ entries, with $`b_{ki} = 1`$ when entry $`i`$ is on paper $`k`$.
Under full counting the weight of the link between $`i`$ and $`j`$ is

``` math
c_{ij} = \sum_{k=1}^{m} b_{ki}\, b_{kj}, \qquad i \neq j,
```

the number of papers on which both are, so a paper with $`n_k`$ entries
adds $`n_k(n_k-1)/2`$ units to the network and long author lists
dominate. Under fractional counting each link of paper $`k`$ receives

``` math
c^{*}_{ij} = \sum_{k=1}^{m} \frac{b_{ki}\, b_{kj}}{n_k - 1},
```

so that the links of one entry from one paper add up to 1 whatever the
size of the team (Newman, 2001; Perianes-Rodriguez et al., 2016).
`counting = "paper"` divides by $`n_k(n_k-1)/2`$ instead, so that each
paper adds 1 to the network in all (Leydesdorff & Park, 2017).
Perianes-Rodriguez et al. (2016) show that full and fractional counting
can rank links and nodes differently, and argue for fractional counting
for many purposes.

The two are compared on the whole co-authorship network, every author
kept (`n = Inf`), with the authors ranked by strength.

\
`every_full`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``Inf``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"strength"``, ``"degree"``)``)`\
`every_full`\
`#> Network of authors (collaboration): 1,694 nodes, 4,233 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers; links with a weight of at least 0: 4,233 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                node strength_all degree_all`\
`#>   TIFFANY M. BARNES          112         46`\
`#>     VERONICA CATETE           85         29`\
`#>   DIANA M. FRANKLIN           77         42`\
`#>         MAYA ISRAEL           70         43`\
`#>      NICHOLAS LYTLE           68         23`\
`#>  JENNIFER L. ALBERT           66         20`\
`#>         YIHUAN DONG           66         20`\
`#>          ERIC WIEBE           61         25`\
`#>    AMAN KUMAR YADAV           60         45`\
`#>        DEEPTI JOSHI           58         14`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

\
`every_fractional`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``Inf``, counting ``=`` ``"fractional"``, measures ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"strength"``, ``"degree"``)``)`\
`every_fractional`\
`#> Network of authors (collaboration): 1,694 nodes, 4,233 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they are on the same paper`\
`#>   counting    a paper with n entries adds 1/(n - 1) to each of its links`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers; links with a weight of at least 0: 4,233 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                   node strength_all degree_all`\
`#>    ALEXANDER REPENNING           18         21`\
`#>            MAYA ISRAEL           18         43`\
`#>      DIANA M. FRANKLIN           18         42`\
`#>      TIFFANY M. BARNES           18         46`\
`#>       AMAN KUMAR YADAV           16         45`\
`#>        VERONICA CATETE           12         29`\
`#>  ASHOK RAM BASAWAPATNA           11         15`\
`#>     JENNIFER L. ALBERT           11         20`\
`#>       MERIJKE COENRAAD           11         18`\
`#>         NICHOLAS LYTLE           10         23`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

The 1,694 authors and 4,233 links are the same under both. Under full
counting TIFFANY M. BARNES has a strength of 112 and VERONICA CATETE of
85: they write in large teams that publish together again and again.
Under fractional counting the strength of an author is the number of
papers written with co-authors, and four authors share the first place
with 18 such papers: ALEXANDER REPENNING, MAYA ISRAEL, DIANA M. FRANKLIN
and TIFFANY M. BARNES. VERONICA CATETE falls to 12.

`n` ranks the authors by their papers as counted under the scheme
chosen, so the 50 authors kept under fractional counting are not those
kept under full counting.

\
`fractional`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, counting ``=`` ``"fractional"``)`\
`fractional`\
`#> Network of authors (collaboration): 32 nodes, 28 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they are on the same paper`\
`#>   counting    a paper with n entries adds 1/(n - 1) to each of its links`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 50 with most papers; links with a weight of at least 0: 28 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                      node degree_all strength_all eigenvector betweenness`\
`#>         DIANA M. FRANKLIN          5         4.37       0.000        21.0`\
`#>          AMAN KUMAR YADAV          4         1.09       0.000        15.0`\
`#>               MAYA ISRAEL          4         2.98       0.000        20.0`\
`#>             GORDON FRASER          3         5.07       0.000         0.5`\
`#>        LUISA GREIFENSTEIN          3         5.07       0.000         0.5`\
`#>       ALEXANDER REPENNING          2         7.93       1.000         0.0`\
`#>           ASHISH AGGARWAL          2         4.00       0.000         0.0`\
`#>     ASHOK RAM BASAWAPATNA          2         7.18       0.952         0.0`\
`#>          BARBARA SABITZER          2         0.40       0.000         0.0`\
`#>  CHRISTINA GARDNER-MCCUNE          2         4.00       0.000         0.0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

Under fractional counting the 50 authors give a network of 32 authors
and 28 links, against 44 and 97 under full counting: authors of small
teams now rank among the first 50, and many of them have no co-author
among the others.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``fractional``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/fractional-plot-1.png)

The heaviest links now join authors who write in small teams: ALEXANDER
REPENNING and ASHOK RAM BASAWAPATNA, LUISA GREIFENSTEIN and GORDON
FRASER, JOHAN T. JEURING and IMKE DE JONG. The large team around TIFFANY
M. BARNES, which dominated the full count, is reduced to a single link
with VERONICA CATETE, and the network falls into eleven small
communities.

## Normalisation

Frequent entries co-occur with almost everything, so a link can be put
in proportion to the size of its two ends. With $`c_{ij}`$ the count of
a link and $`s_i`$, $`s_j`$ the papers of its ends, the four common
measures are

``` math
\text{association} = \frac{c_{ij}}{s_i s_j}, \qquad
\text{cosine} = \frac{c_{ij}}{\sqrt{s_i s_j}}, \qquad
\text{Jaccard} = \frac{c_{ij}}{s_i + s_j - c_{ij}}, \qquad
\text{inclusion} = \frac{c_{ij}}{\min(s_i, s_j)}.
```

The association strength is proportional to the ratio of the observed
count to the count expected if the two entries occurred independently,
$`s_i s_j / m`$. van Eck and Waltman (2009) show that it is the only one
of the four that is a probabilistic measure, and that the cosine,
Jaccard and inclusion indices still give higher values to frequent
entries; they recommend the association strength for normalising
co-occurrence data. The keyword network is built again with the
association strength (`similarity`).

\
`associated`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"keywords"``, remove ``=`` ``"computational thinking"``, similarity ``=`` ``"association"``,`\
`                       n ``=`` ``30``, prune ``=`` ``3``, measures ``=`` ``by_strength``)`\
`associated`\
`#> Network of keywords (co-occurrence): 30 nodes, 62 links`\
`#>   papers      the papers the network is built from, 2007 to 2026`\
`#>   nodes       keywords, read in the column DE`\
`#>   link        two keywords are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the count divided by the product of the papers of the two ends`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 321 links`\
`#>   prune       the 3 heaviest links of each node (bibnets::prune()): 62 links left`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                             node strength_all degree_all eigenvector betweenness`\
`#>                    DECOMPOSITION       0.0344          6      1.0000          50`\
`#>                        DEBUGGING       0.0328          8      0.5067         103`\
`#>               GENDER DIFFERENCES       0.0288          7      0.1288          68`\
`#>                      ABSTRACTION       0.0273          4      0.9568          30`\
`#>             ALGORITHMIC THINKING       0.0232          4      0.7790          10`\
`#>               NOVICE PROGRAMMERS       0.0203          4      0.0516          13`\
`#>               STUDENT MOTIVATION       0.0196          6      0.0481          42`\
`#>                      SCAFFOLDING       0.0188          5      0.0515          45`\
`#>  K-12 COMPUTER SCIENCE EDUCATION       0.0171          4      0.1483          42`\
`#>                  PROBLEM SOLVING       0.0168          5      0.3564          19`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

The keywords that led by count (PROGRAMMING EDUCATION, TEACHER
PROFESSIONAL DEVELOPMENT, COMPUTER SCIENCE EDUCATION) are not among the
first ten. DECOMPOSITION (0.0344), DEBUGGING (0.0328) and GENDER
DIFFERENCES (0.0288) lead: keywords on fewer papers whose co-occurrences
are more than their frequency would predict. The count says how often
two topics meet; the association strength how much more often than by
chance.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``associated``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/associated-plot-1.png)

The widest link now joins ABSTRACTION and DECOMPOSITION, two parts of
computational thinking that are named together far more often than their
frequency predicts. PROGRAMMING EDUCATION, the hub of the network by
count, is a small node at the edge.

## Reduction of size: nodes, thresholds and pruning

Four arguments set the size of a network: the number of nodes (`n`), the
smallest weight at which a link is kept (`threshold`), the number of
heaviest links each node keeps (`prune`) and the number of nodes with
most links that are kept (`filter_top`). With the 100 authors with most
papers, the co-authorship network is larger than a figure can show well.
The figures of this section are drawn in one colour.

\
`wide`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``)`\
`wide_properties`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``wide``, table ``=`` ``"properties"``)`\
`wide_properties`

| node_count | edge_count | density | component_count | diameter | mean_distance | min_cut | centralization_degree | centralization_in_degree | centralization_out_degree | centralization_betweenness | centralization_closeness | centralization_eigen | transitivity | reciprocity | assortativity_degree |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 89 | 222 | 0.057 | 12 | 4.50 | 1.41 | 0 | 0.093 |  |  | 0.052 | 0.712 | 0.862 | 0.724 |  | 0.675 |

Of the 100 authors, 89 have a co-author among the others, with 222 links
in 12 components.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``wide``, seed ``=`` ``1``)`

![](networks_files/figure-html/wide-plot-1.png)

The dense group around TIFFANY M. BARNES and VERONICA CATETE fills the
lower part of the figure; around it are groups of three to eight authors
and pairs with no link to the rest.

\
`strong`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``, threshold ``=`` ``3``)`\
`strong_properties`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``strong``, table ``=`` ``"properties"``)`\
`strong_properties`

| node_count | edge_count | density | component_count | diameter | mean_distance | min_cut | centralization_degree | centralization_in_degree | centralization_out_degree | centralization_betweenness | centralization_closeness | centralization_eigen | transitivity | reciprocity | assortativity_degree |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 74 | 142 | 0.053 | 16 | 0.833 | 0.317 | 0 | 0.101 |  |  | 0.006 | 0.314 | 0.886 | 0.835 |  | 0.754 |

With a threshold of three joint papers, 74 authors and 142 links remain,
in 16 components: the network falls apart into stable teams.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``strong``, seed ``=`` ``1``)`

![](networks_files/figure-html/strong-plot-1.png)

The teams now stand apart: the group of TIFFANY M. BARNES and VERONICA
CATETE, a group of seven authors all linked to each other (BRADFORD
MOTT, ANDY SMITH, JAMES MINOGUE, CATHY RINGSTAFF and three others), the
team of MERIJKE COENRAAD and KYLE M. DUNBAR, and that of ALEXANDER
REPENNING and KYU HAN KOH.

\
`pruned`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``, prune ``=`` ``1``)`\
`pruned_properties`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``pruned``, table ``=`` ``"properties"``)`\
`pruned_properties`

| node_count | edge_count | density | component_count | diameter | mean_distance | min_cut | centralization_degree | centralization_in_degree | centralization_out_degree | centralization_betweenness | centralization_closeness | centralization_eigen | transitivity | reciprocity | assortativity_degree |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 89 | 119 | 0.03 | 16 | 5.50 | 1.50 | 0 | 0.05 |  |  | 0.032 | 0.719 | 0.943 | 0.651 |  | 0.431 |

When every author keeps only its heaviest link, all 89 authors remain,
with 119 links in 16 components. Pruning keeps every node and thins the
links; a threshold keeps only the strong links and drops the nodes left
without one.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``pruned``, seed ``=`` ``2``)`

![](networks_files/figure-html/pruned-plot-1.png)

A link is kept when it is among the heaviest of either of its two ends,
and links of equal weight are kept together. The group of BRADFORD MOTT,
ANDY SMITH and JAMES MINOGUE therefore stays dense: they wrote the same
papers, and their links tie. The group of TIFFANY M. BARNES is thinned
to its strongest ties. With the seed 1 the layout of this network had
not settled after its last pass and warned; the seed 2 settles.

\
`central`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``, filter_top ``=`` ``30``)`\
`central_properties`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``central``, table ``=`` ``"properties"``)`\
`central_properties`

| node_count | edge_count | density | component_count | diameter | mean_distance | min_cut | centralization_degree | centralization_in_degree | centralization_out_degree | centralization_betweenness | centralization_closeness | centralization_eigen | transitivity | reciprocity | assortativity_degree |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 30 | 118 | 0.271 | 2 | 1.79 | 0.65 | 0 | 0.19 |  |  | 0.045 | 0.323 | 0.572 | 0.768 |  | 0.572 |

Keeping the 30 authors with most links leaves 118 links in two
components, with a density of 0.271 against 0.057 for the 89 authors:
the core of the network.

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``central``, seed ``=`` ``1``)`

![](networks_files/figure-html/central-plot-1.png)

The core is the group of TIFFANY M. BARNES, VERONICA CATETE and YIHUAN
DONG with the group of BRADFORD MOTT and his co-authors; only a few
authors of other groups, such as MAYA ISRAEL and MERIJKE COENRAAD, have
enough links to remain.

## Evolution over time

The co-authorship network is built for three periods (`span`), each with
the 30 authors with most papers in that period: 2007 to 2016, when the
field was small, and the two halves of the decade that followed.

\
`early`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2007``, ``2016``)``, n ``=`` ``30``)`\
`early`\
`#> Network of authors (collaboration): 26 nodes, 40 links`\
`#>   papers      the papers the network is built from, 2007 to 2016`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 40 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                    node degree_all strength_all eigenvector betweenness`\
`#>            AMBER SETTLE          6            8    4.78e-04          74`\
`#>    SUSANNE E. HAMBRUSCH          6            9    2.89e-05          41`\
`#>     ALEXANDER REPENNING          5           27    1.00e+00          39`\
`#>   ASHOK RAM BASAWAPATNA          5           21    8.60e-01           0`\
`#>          BERT ZWANEVELD          4           14    0.00e+00           0`\
`#>  DAVID CHRISTOPHER WEBB          4           10    4.53e-01           0`\
`#>          ERIK BARENDSEN          4           15    0.00e+00           0`\
`#>       HILARIE NICKERSON          4           13    5.85e-01           0`\
`#>           IDZARD STOKER          4           12    0.00e+00           0`\
`#>            JOAN PECKHAM          4            5    5.17e-05           3`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``early``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/early-plot-1.png)

From 2007 to 2016 the 30 most productive authors give 26 nodes and 40
links. ALEXANDER REPENNING, ASHOK RAM BASAWAPATNA, KYU HAN KOH and
HILARIE NICKERSON form the strongest group, and a group of authors from
the Netherlands (ERIK BARENDSEN, NATASA GRGURINA, KLAAS VAN VEEN, IDZARD
STOKER, BERT ZWANEVELD) another. AMBER SETTLE and SUSANNE E. HAMBRUSCH
have the most co-authors (6 each).

\
`middle`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2017``, ``2021``)``, n ``=`` ``30``)`\
`middle`\
`#> Network of authors (collaboration): 25 nodes, 56 links`\
`#>   papers      the papers the network is built from, 2017 to 2021`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 56 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                      node degree_all strength_all eigenvector betweenness`\
`#>            NICHOLAS LYTLE         10           48       0.878         0.0`\
`#>         TIFFANY M. BARNES         10           57       1.000         8.5`\
`#>           VERONICA CATETE         10           56       0.987         2.5`\
`#>               YIHUAN DONG         10           47       0.836         1.0`\
`#>             BRADFORD MOTT          7           10       0.175         0.0`\
`#>  DANIELLE CADIEUX BOULDEN          7           33       0.632         1.5`\
`#>                ERIC WIEBE          7           33       0.645         5.5`\
`#>      JENNIFER K. HOUCHINS          7           21       0.395         0.0`\
`#>        ASHLEY RAY ANDREWS          6           23       0.431         0.0`\
`#>              DEEPTI JOSHI          6           23       0.431         0.0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``middle``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/middle-plot-1.png)

From 2017 to 2021 the network has 25 authors and 56 links. One community
dominates: TIFFANY M. BARNES, VERONICA CATETE, NICHOLAS LYTLE and YIHUAN
DONG, with 10 co-authors each, and their team. ALEXANDER REPENNING and
the group from the Netherlands are no longer among the 30; TIFFANY M.
BARNES, a small node with one link in the first period, now leads.

\
`late`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2022``, ``2026``)``, n ``=`` ``30``)`\
`late`\
`#> Network of authors (collaboration): 27 nodes, 49 links`\
`#>   papers      the papers the network is built from, 2022 to 2026`\
`#>   nodes       authors, read in the column AU`\
`#>   link        two authors are linked when they are on the same paper`\
`#>   counting    each paper adds 1 to a link`\
`#>   similarity  the weight of a link is the count as it is`\
`#>   kept        entries on at least 1 of the papers, the 30 with most papers; links with a weight of at least 0: 49 links`\
`#> `\
`#> The 10 nodes with most links:`\
`#>                  node degree_all strength_all eigenvector betweenness`\
`#>     ALESSANDRA RANGEL          7           26      0.8839         0.0`\
`#>      AMAN KUMAR YADAV          7           12      0.3316        26.5`\
`#>        KYLE M. DUNBAR          7           26      0.8773        18.0`\
`#>      MERIJKE COENRAAD          7           31      1.0000        21.5`\
`#>  SHARIN RAWHIYA JACOB          7           14      0.3037        32.0`\
`#>     DIANA M. FRANKLIN          5            9      0.0410         6.5`\
`#>           KELLY MILLS          5           17      0.6448         0.0`\
`#>             PATI RUIZ          5           13      0.5122         0.0`\
`#>           QUINN BURKE          5           16      0.6052         0.0`\
`#>  LEINY YESENIA GARCIA          4           10      0.0307         0.0`\
`#> `\
`#> Tables: get_results(x, "measures"), "nodes", "edges", "properties", "construction"`

\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``late``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/late-plot-1.png)

From 2022 to 2026 the network has 27 authors and 49 links. MERIJKE
COENRAAD, ALESSANDRA RANGEL, KYLE M. DUNBAR, AMAN KUMAR YADAV and SHARIN
RAWHIYA JACOB lead, with 7 co-authors each, and the team of TIFFANY M.
BARNES is no longer among the most productive; DEEPTI JOSHI, JENNIFER L.
ALBERT, ROBIN JOCIUS and MELANIE BLANTON, who wrote with that team, now
form a community of their own. Over the three periods, the most
productive group of one period is not that of the next.

## A network in one call

`plot = TRUE` builds the network and draws it in the same call, with the
default seed of the layout and without communities.

\
`drawn`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``, plot ``=`` ``TRUE``)`

![](networks_files/figure-html/one-call-1.png)

## Every table and figure of a network

Every table and every figure of a network is taken from the one result
of
[`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md),
in the same way.

\
`# Build: networks(data, network = , type = , ...)`\
`coauthors`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``)``                                   ``# co-authorship`\
`coupled`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``, type ``=`` ``"coupling"``, prune ``=`` ``3``)``       ``# bibliographic coupling of authors`\
`cocited`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``, type ``=`` ``"co_citation"``, prune ``=`` ``3``)``    ``# co-citation of authors`\
`topics`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"keywords"``, remove ``=`` ``"computational thinking"``)``  ``# co-occurrence of keywords`\
`nations`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"countries"``)``                                  ``# collaboration of countries`\
`places`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"institutions"``)``                                ``# collaboration of institutions`\
`venues`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"sources"``)``                                     ``# coupling of sources`\
`read_venues`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"sources"``, type ``=`` ``"co_citation"``)``           ``# co-citation of sources`\
`cited_works`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"references"``)``                             ``# co-citation of references`\
`papers`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"documents"``)``                                   ``# coupling of papers`\
`alike`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"references"``, type ``=`` ``"equivalence"``)``              ``# equivalence`\
`shared_topics`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"authors"``, by ``=`` ``"keywords"``)``              ``# linked by another field`\
`flows`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"countries"``, ``"keywords"``)``)``                     ``# two kinds of node`\
`fractional`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, counting ``=`` ``"fractional"``)``                             ``# fractional counting`\
`associated`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"keywords"``, similarity ``=`` ``"association"``)``     ``# normalised`\
`strong`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``, threshold ``=`` ``3``)``                                  ``# reduced by a threshold`\
`early`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2007``, ``2016``)``)``                                     ``# one period`\
\
`# Tables: get_results(x, table = )`\
`coauthors``                                                       ``# how it was built and its first nodes`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"measures"``)``                      ``# one row per node, with its centralities`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"nodes"``)``                         ``# one row per node`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"edges"``)``                         ``# one row per link: from, to, weight, count`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"properties"``)``                    ``# one row for the network as a whole`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"construction"``)``                  ``# one row per decision that built it`\
\
`# Figures: figure_network(x, communities = , seed = )`\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``coauthors``)``                                       ``# the network, in one colour`\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``coauthors``, communities ``=`` ``TRUE``, seed ``=`` ``1``)``         ``# with its communities (Louvain)`\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``coauthors``, communities ``=`` ``"walktrap"``, seed ``=`` ``1``)``   ``# with another method of communities`\
[`figure_network`](https://pak.dynasite.org/scientometrics/reference/figure_network.md)`(``coauthors``, layout ``=`` ``"kk"``, seed ``=`` ``1``)``              ``# another layout`\
[`figure_alluvial`](https://pak.dynasite.org/scientometrics/reference/figure_alluvial.md)`(``flows``)``                                          ``# a network of two or more kinds of node`

## References

Apiola, M., Saqr, M., López-Pernas, S., & Tedre, M. (2022). Computing
education research compiled: Keyword trends, building blocks, creators,
and dissemination. *IEEE Access, 10*, 27041–27068.
<https://doi.org/10.1109/ACCESS.2022.3157609>

Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
Fast unfolding of communities in large networks. *Journal of Statistical
Mechanics: Theory and Experiment*, 2008(10), P10008.
<https://doi.org/10.1088/1742-5468/2008/10/P10008>

Bonacich, P. (1972). Factoring and weighting approaches to status scores
and clique identification. *The Journal of Mathematical Sociology*,
2(1), 113–120. <https://doi.org/10.1080/0022250X.1972.9989806>

Brandes, U. (2001). A faster algorithm for betweenness centrality. *The
Journal of Mathematical Sociology*, 25(2), 163–177.
<https://doi.org/10.1080/0022250X.2001.9990249>

Callon, M., Courtial, J.-P., Turner, W. A., & Bauin, S. (1983). From
translations to problematic networks: An introduction to co-word
analysis. *Social Science Information*, 22(2), 191–235.
<https://doi.org/10.1177/053901883022002003>

Freeman, L. C. (1978). Centrality in social networks: Conceptual
clarification. *Social Networks*, 1(3), 215–239.
<https://doi.org/10.1016/0378-8733(78)90021-7>

Hernández-García, Á., Cuenca-Enrique, C., Traxler, A., López-Pernas, S.,
Conde-González, M. Á., & Saqr, M. (2024). Community detection in
learning networks using R. In M. Saqr & S. López-Pernas (Eds.),
*Learning analytics methods and tutorials: A practical guide using R*
(pp. 519–540). Springer. <https://doi.org/10.1007/978-3-031-54464-4_16>

Kessler, M. M. (1963). Bibliographic coupling between scientific papers.
*American Documentation*, 14(1), 10–25.
<https://doi.org/10.1002/asi.5090140103>

Leydesdorff, L., & Park, H. W. (2017). Full and fractional counting in
bibliometric networks. *Journal of Informetrics*, 11(1), 117–120.
<https://doi.org/10.1016/j.joi.2016.11.007>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Luukkonen, T., Tijssen, R. J. W., Persson, O., & Sivertsen, G. (1993).
The measurement of international scientific collaboration.
*Scientometrics*, 28(1), 15–36. <https://doi.org/10.1007/BF02016282>

Newman, M. E. J. (2001). Scientific collaboration networks. II. Shortest
paths, weighted networks, and centrality. *Physical Review E*, 64(1),
016132. <https://doi.org/10.1103/PhysRevE.64.016132>

Opsahl, T., Agneessens, F., & Skvoretz, J. (2010). Node centrality in
weighted networks: Generalizing degree and shortest paths. *Social
Networks*, 32(3), 245–251.
<https://doi.org/10.1016/j.socnet.2010.03.006>

Perianes-Rodriguez, A., Waltman, L., & van Eck, N. J. (2016).
Constructing bibliometric networks: A comparison between full and
fractional counting. *Journal of Informetrics*, 10(4), 1178–1195.
<https://doi.org/10.1016/j.joi.2016.10.006>

Saqr, M., & López-Pernas, S. (2022). The curious case of centrality
measures: A large-scale empirical investigation. *Journal of Learning
Analytics, 9*(1), 13–31. <https://doi.org/10.18608/jla.2022.7415>

Saqr, M. (2024). Temporal network analysis: Introduction, methods and
analysis with R. In M. Saqr & S. López-Pernas (Eds.), *Learning
analytics methods and tutorials: A practical guide using R*
(pp. 541–567). Springer. <https://doi.org/10.1007/978-3-031-54464-4_17>

Saqr, M., López-Pernas, S., Conde-González, M. Á., & Hernández-García,
Á. (2024). Social network analysis: A primer, a guide and a tutorial in
R. In M. Saqr & S. López-Pernas (Eds.), *Learning analytics methods and
tutorials: A practical guide using R* (pp. 491–518). Springer.
<https://doi.org/10.1007/978-3-031-54464-4_15>

Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
milestones: A scientometric study of computational thinking. *ACM
Transactions on Computing Education, 21*(3), 1–17.
<https://doi.org/10.1145/3445984>

Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education:
A travelogue through five decades. *IEEE Access, 10*, 32361–32380.
<https://doi.org/10.1109/ACCESS.2022.3159674>

Small, H. (1973). Co-citation in the scientific literature: A new
measure of the relationship between two documents. *Journal of the
American Society for Information Science*, 24(4), 265–269.
<https://doi.org/10.1002/asi.4630240406>

van Eck, N. J., & Waltman, L. (2009). How to normalize cooccurrence
data? An analysis of some well-known similarity measures. *Journal of
the American Society for Information Science and Technology*, 60(8),
1635–1651. <https://doi.org/10.1002/asi.21075>

White, H. D., & Griffith, B. C. (1981). Author cocitation: A literature
measure of intellectual structure. *Journal of the American Society for
Information Science*, 32(3), 163–171.
<https://doi.org/10.1002/asi.4630320302>

Zhao, D., & Strotmann, A. (2008). Evolution of research activities and
intellectual influences in information science 1996–2005: Introducing
author bibliographic-coupling analysis. *Journal of the American Society
for Information Science and Technology*, 59(13), 2070–2086.
<https://doi.org/10.1002/asi.20910>
