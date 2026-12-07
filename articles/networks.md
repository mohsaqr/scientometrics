# Bibliometric networks

A bibliometric network links the entries of a literature: authors,
keywords, countries, institutions, sources, cited references or papers.
This chapter describes networks of collaboration, bibliographic
coupling, co-citation and co-occurrence, followed by the choices that
change a network: counting, normalisation, size and period.

The methodology is described in López-Pernas, Saqr and Apiola (2023).
Network analysis in R is described in Saqr et al. (2024), centrality
measures in Saqr and López-Pernas (2022), and networks in educational
research in Saqr et al. (2022).

## Data

The corpus is `computational_thinking`, described in [The development of
a field over
time](https://pak.dynasite.org/scientometrics/articles/field-development.html#data).
Authors and institutions are identified by name as recorded; names were
not disambiguated. The references were written from the OpenAlex
identifiers of the cited works, so each cited work has the same text in
all reference lists. Identifiers that OpenAlex could not resolve remain
as identifiers.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## Co-authorship

Two authors are linked when both sign the same paper, and the weight of
the link is the number of joint papers. By default the network contains
the 50 authors with most papers. Each author has four centralities:

- degree, the number of co-authors in the network;
- strength, the sum of the weights of the links;
- eigenvector centrality, high for authors linked to other central
  authors;
- betweenness, the number of shortest paths between other authors that
  pass through the author.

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

Of the 50 authors, 44 have a co-author among the others; 97 links
connect these 44 authors. Tiffany M. Barnes and Veronica Catete have the
highest strength (58 and 55) and, with Yihuan Dong, the most co-authors
(10 each). Aman Kumar Yadav and Diana M. Franklin have the highest
betweenness in the network (46.7 and 41.3) and connect groups of
authors. The eigenvector centrality of both is 0, because this
centrality ranks only the component of Tiffany M. Barnes.

The properties describe the network as a whole.

\
`coauthors_properties`` ``<-`` `[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"properties"``)`\
`coauthors_properties`

| node_count | edge_count | density | component_count | diameter | mean_distance | min_cut | centralization_degree | centralization_in_degree | centralization_out_degree | centralization_betweenness | centralization_closeness | centralization_eigen | transitivity | reciprocity | assortativity_degree |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 44 | 97 | 0.103 | 7 | 2.17 | 0.879 | 0 | 0.136 |  |  | 0.053 | 0.647 | 0.824 | 0.721 |  | 0.525 |

The density is 0.103: 10.3% of the possible pairs of authors are linked.
The network has seven components. The transitivity of 0.721 is the share
of connected triples of authors that form a triangle, and is high in
teams with repeated joint publication. The degree assortativity of 0.525
indicates links mainly between authors with similar numbers of
co-authors. The length of a path is the sum of 1/weight over the links,
so a strong link is a short distance. The diameter (2.17), the mean
distance (0.879) and the betweenness are based on these lengths.

[`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)
draws the network. Communities are detected with the Louvain method
(`communities = TRUE`), node size represents strength and link width
represents weight. `seed` fixes the layout.

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``coauthors``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/coauthors-plot-1.png)

The authors form ten communities. The largest contains ten authors,
including Tiffany M. Barnes, Veronica Catete, Nicholas Lytle and Yihuan
Dong. The next largest contains eight, including Merijke Coenraad, Kyle
M. Dunbar, Alessandra Rangel and Aman Kumar Yadav. The heaviest links
join Tiffany M. Barnes and Veronica Catete (12 joint papers), and
Alexander Repenning and Ashok Ram Basawapatna (11).

## Bibliographic coupling of authors

Two authors are bibliographically coupled (Kessler, 1963) when papers of
both cite the same reference, and the weight is the number of shared
references. All 435 pairs of the 30 authors with the most cited
references are coupled, so each author keeps the three heaviest links
(`prune = 3`). The authors are ranked by strength, the first of the
centralities in `measures`, because in dense networks nearly all nodes
are linked to each other.

\
`by_strength`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"strength"``, ``"degree"``, ``"eigenvector"``, ``"betweenness"``)`\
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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``coupled``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/coupled-plot-1.png)

Pruning leaves 76 links. Mohammed Saqr has the highest strength (1,078),
followed by Hung Nguyen, Lauri Malmi, Mikko Apiola and Sonsoles
López-Pernas (988 each). These five authors wrote papers together and
form one community. The references of all papers of an author are
pooled, so co-authors are always coupled and coupling partly repeats
co-authorship. Maya Israel has the most links (18) and the highest
betweenness (195), in a community of twelve authors with Matti Tedre,
Alexander Repenning and Valentina Dagienė.

## Co-citation of authors

Two authors are co-cited (Small, 1973) when one paper cites works of
both. The nodes are the cited authors, each read as the first author of
a reference and written with initials.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``cocited``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/cocited-plot-1.png)

The first author was read in 17,807 of the 17,873 references (99.6%).
Wing JM (strength 1,475) and Grover S (1,112) have 28 links each,
followed by Weintrop D (536, 15 links). The authors form three
communities: one around Wing JM, with Papert SA, Barr V and Denning PJ;
one around Grover S, with Weintrop D, Lye SY and Kafai YB; and one of
Shute VJ, Román-González M, Tang X and Dagienė V. The node W7097357612
is the identifier of a frequently cited work without a usable
description in OpenAlex.

## Co-occurrence of keywords

Two keywords are linked when both occur on the same paper. The search
term *computational thinking* occurs on 731 of the 760 papers and is
excluded with `remove`.

\
`topics`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` ``"keywords"``, remove ``=`` ``"computational thinking"``, n ``=`` ``30``, prune ``=`` ``3``,`\
`                   measures ``=`` ``by_strength``)`\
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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``topics``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/topics-plot-1.png)

Programming education has the highest strength (151) and the most links
(18), followed by teacher professional development (123) and computer
science education (99). The three communities correspond to the clusters
of [The conceptual structure of a
field](https://pak.dynasite.org/scientometrics/articles/conceptual-structure.md):
programming in school, teachers and the curriculum, and the concepts of
computational thinking. The third community also contains problem
solving, debugging and the assessment of computational thinking.

## Collaboration of countries

Two countries are linked when authors from both sign the same paper. An
author with two countries counts for both.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``nations``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/nations-plot-1.png)

Of the 50 countries with most authorships, 38 share a paper with another
country, with 86 links. The United States has the most partners (23) and
the highest strength (46), eigenvector centrality and betweenness.
Germany has 13 partners; Germany and New Zealand have the second highest
strength (21). The heaviest link joins the United States and New
Zealand.

The countries form six communities, partly regional. The two largest
contain ten countries each: the United States with New Zealand, Ireland,
the Netherlands, Canada and five others; and Finland, Sweden, Lithuania,
Estonia, Poland, France and Italy with India, Nigeria and Chile. The
others are Germany, the United Kingdom, Austria, Turkey, Hungary, Peru
and Egypt; Australia, Norway, China, Malaysia, Indonesia and Greece;
Spain, Argentina and Brazil; and Hong Kong and Macao.

## Collaboration of institutions

Two institutions are linked when authors from both sign the same paper.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``places``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/places-plot-1.png)

Of the 50 institutions, 40 share a paper with another institution, with
78 links. The highest values belong to four institutions: the University
of Florida in number of partners (10), the University of Chicago in
strength (21), North Carolina State University in eigenvector centrality
and Michigan State University in betweenness (222).

The communities are groups of institutions with joint papers, including
the University of Groningen, Radboud University Nijmegen and the Open
University of the Netherlands; and Digital Promise, SRI International,
the Georgia Institute of Technology and the University of Maryland. The
University of Auckland and University College Dublin are linked only to
each other.

## Bibliographic coupling of sources

Two sources are coupled when papers of both cite the same reference.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``venues``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/venues-plot-1.png)

All 55 pairs of the eleven venues share references, and the venues form
one community. The SIGCSE Technical Symposium (strength 2,321), Computer
Science Education (2,298) and ACM Transactions on Computing Education
(2,151) share the most references. The ACM Global Computing Education
Conference (280) and the Australasian Computing Education Conference
(197) share the fewest.

## Co-citation of sources

Two sources are co-cited when one paper cites a work in each. The source
is read from the text of the reference, so a source written in two ways
forms two nodes.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``read_venues``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/read-venues-plot-1.png)

The source was read in 16,951 of the 17,873 references (94.8%).
Communications of the ACM (strength 3,119) and the SIGCSE Technical
Symposium (3,053) have 29 links each, followed by Computers & Education
(1,880, 22 links). The sources form two communities. One contains mainly
venues of computing education (the SIGCSE Technical Symposium, ITiCSE,
ICER, ACM Transactions on Computing Education, ACM Inroads). The other
contains mainly journals of educational research and technology
(Computers & Education, Computers in Human Behavior, Educational
Researcher), together with Communications of the ACM, Computer Science
Education, Informatics in Education and Koli Calling.

## Co-citation of references

Two references are co-cited when one paper cites both. The nodes are the
30 most cited references.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``cited_works``, communities ``=`` ``TRUE``, seed ``=`` ``2``)`

![](networks_files/figure-html/cited-works-plot-1.png)

Wing (2006) has the highest strength (998) and is linked to all 29 other
references, followed by Grover (2013; 681, 28 links) and Barr (2011;
378, 16 links). The references form three communities: one around Wing
(2006), with Barr (2011), Papert (1980), Denning (2017) and Lye (2014);
one around Grover (2013), with Weintrop (2015), Wing (2008) and Werner
(2012); and one with Shute (2017), Román-González (2016), Tang (2020)
and Hsu (2018).

## Bibliographic coupling of papers

Two papers are coupled when both cite the same reference. The network
contains the 30 papers with the longest reference lists.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``papers``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/papers-plot-1.png)

Gresse von Wangenheim (2018) and da Cruz Alves (2019), both in
*Informatics in Education*, have the highest strength (84 and 79) and
share more references than any other pair (56). Denning (2021) has the
most links (10) and the highest betweenness (116). The papers form five
communities.

## Equivalence of references

Equivalence is the cosine similarity of the sets of papers citing two
references, $`c_{ij} / \sqrt{c_i c_j}`$, where $`c_{ij}`$ is the number
of papers citing both and $`c_i`$ the number citing reference $`i`$. The
value is 1 when the same papers cite both references, and 0 when no
paper cites both.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``alike``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/alike-plot-1.png)

Grover (2013) has the highest strength (5.49) and the most links (18).
Wing (2006), first in the co-citation network, is second (3.25). The
references form four communities. One contains Shute (2017),
Román-González (2016), Tang (2020), Hsu (2018) and five other works.

## Authors linked by shared keywords

`by = "keywords"` links two authors by the keywords that occur on papers
of both.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``shared_topics``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/shared-topics-plot-1.png)

Tiffany M. Barnes (strength 420, 19 links) and Veronica Catete (308)
have the highest strength, as in the co-authorship network. Co-authors
share the keywords of joint papers, so this network largely repeats
co-authorship.

## Countries and keywords

A network of two kinds of node has one layer per kind. An entry of one
layer is linked to an entry of the other by the papers that contain
both.

\
`flows`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, network ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"countries"``, ``"keywords"``)``, remove ``=`` ``"computational thinking"``, n ``=`` ``12``)`\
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

\
[`plot_alluvial`](https://pak.dynasite.org/scientometrics/reference/plot_alluvial.md)`(``flows``)`

![](networks_files/figure-html/flows-plot-1.png)

The United States is linked to all 12 keywords (strength 364), most
strongly to teacher professional development, computer science education
and programming education. For countries, the column `papers` counts
authorships (1,521 for the United States). The colours of the figure
have no meaning.

## Full and fractional counting

Counting determines the contribution of a paper to a link. Let
$`b_{ki} = 1`$ when entry $`i`$ is on paper $`k`$ and 0 otherwise, for
$`m`$ papers, and let $`n_k`$ be the number of entries on paper $`k`$.
Full counting, the default, gives

``` math
c_{ij} = \sum_{k=1}^{m} b_{ki}\, b_{kj}, \qquad i \neq j,
```

the number of papers with both entries. A paper adds $`n_k(n_k-1)/2`$ to
the network, and papers with many authors dominate. Fractional counting
(Newman, 2001) gives

``` math
c^{*}_{ij} = \sum_{k=1}^{m} \frac{b_{ki}\, b_{kj}}{n_k - 1},
```

so the links of one entry from one paper sum to 1 for any team size.
`counting = "paper"` divides by $`n_k(n_k-1)/2`$, so each paper adds 1
to the network.

Both methods are compared on the network of all authors (`n = Inf`).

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

Both networks have the same 1,694 authors and 4,233 links. Under full
counting Tiffany M. Barnes has a strength of 112 and Veronica Catete of
85. Under fractional counting the strength is the number of papers
written with co-authors: 18 for Alexander Repenning, Maya Israel, Diana
M. Franklin and Tiffany M. Barnes, and 12 for Veronica Catete.

Counting also changes the selection of the 50 authors, which are ranked
by papers under the same method.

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``fractional``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/fractional-plot-1.png)

The network has 32 authors and 28 links, compared with 44 and 97 under
full counting, and eleven communities. Authors in small teams enter the
first 50, many without a co-author in the selection. The heaviest links
join Alexander Repenning and Ashok Ram Basawapatna, and Gordon Fraser
and Luisa Greifenstein. The large team around Tiffany M. Barnes is
reduced to one link with Veronica Catete.

## Normalisation

Normalisation expresses a link in proportion to the size of both
entries, because frequent entries co-occur with most others. With
$`c_{ij}`$ the count of a link and $`s_i`$, $`s_j`$ the numbers of
papers of the entries, the four common measures are

``` math
\text{association} = \frac{c_{ij}}{s_i s_j}, \qquad
\text{cosine} = \frac{c_{ij}}{\sqrt{s_i s_j}}, \qquad
\text{Jaccard} = \frac{c_{ij}}{s_i + s_j - c_{ij}}, \qquad
\text{inclusion} = \frac{c_{ij}}{\min(s_i, s_j)}.
```

The association strength is proportional to the ratio of the observed
count to the count expected under independence, $`s_i s_j / m`$ for
$`m`$ papers. The other three measures retain higher values for frequent
entries. The association strength is therefore recommended for
co-occurrence data (van Eck & Waltman, 2009).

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

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``associated``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/associated-plot-1.png)

Decomposition (0.0344), debugging (0.0328) and gender differences
(0.0288) have the highest strength. The three keywords with the highest
strength by count (programming education, teacher professional
development and computer science education) are absent from the first
ten. The heaviest link joins abstraction and decomposition.

## Size of the network

Four arguments set the size of a network: the number of nodes (`n`), the
minimum weight of a link (`threshold`), the number of heaviest links
kept per node (`prune`) and the number of nodes with most links
(`filter_top`). The co-authorship network of 100 authors is the
reference.

\
`wide`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``)`

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``wide``, seed ``=`` ``1``)`

![](networks_files/figure-html/wide-plot-1.png)

Of the 100 authors, 89 have a co-author among the others, with 222 links
in 12 components.

### Threshold

\
`strong`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``, threshold ``=`` ``3``)`

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``strong``, seed ``=`` ``1``)`

![](networks_files/figure-html/strong-plot-1.png)

With a threshold of three joint papers, 74 authors and 142 links remain,
in 16 components. The components are stable teams, including a group of
seven authors, all linked to each other, with Bradford Mott, Andy Smith
and James Minogue.

### Pruning

\
`pruned`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``, prune ``=`` ``1``)`

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``pruned``, seed ``=`` ``2``)`

![](networks_files/figure-html/pruned-plot-1.png)

Pruning to the heaviest link keeps all 89 authors, with 119 links in 16
components. A link is kept when among the heaviest of either end, and
links of equal weight are kept together. The group of Bradford Mott
therefore remains dense.

### Nodes with most links

\
`central`` ``<-`` `[`networks`](https://pak.dynasite.org/scientometrics/reference/networks.md)`(``ct``, n ``=`` ``100``, filter_top ``=`` ``30``)`

\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``central``, seed ``=`` ``1``)`

![](networks_files/figure-html/central-plot-1.png)

The 30 authors with most links have 118 links in two components and a
density of 0.271, compared with 0.057 for the 89 authors. This core
consists mainly of the groups of Tiffany M. Barnes and Bradford Mott.

## Co-authorship by period

The co-authorship network is built for three periods (`span`), each with
the 30 most productive authors of the period.

### 2007 to 2016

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
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``early``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/early-plot-1.png)

The network has 26 authors and 40 links. The heaviest links are in the
group of Alexander Repenning, Kyu Han Koh, Ashok Ram Basawapatna and
Hilarie Nickerson. A second group contains Erik Barendsen, Nataša
Grgurina, Klaas van Veen, Idzard Stoker and Bert Zwaneveld. Amber Settle
and Susanne E. Hambrusch have the most co-authors (6 each).

### 2017 to 2021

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
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``middle``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/middle-plot-1.png)

The network has 25 authors and 56 links. The largest community contains
eleven authors; Tiffany M. Barnes, Veronica Catete, Nicholas Lytle and
Yihuan Dong have 10 co-authors each. The two groups named in the first
period are absent.

### 2022 to 2026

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
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``late``, communities ``=`` ``TRUE``, seed ``=`` ``1``)`

![](networks_files/figure-html/late-plot-1.png)

The network has 27 authors and 49 links. Merijke Coenraad, Alessandra
Rangel, Kyle M. Dunbar, Aman Kumar Yadav and Sharin Rawhiya Jacob have
the most co-authors (7 each). Tiffany M. Barnes and Veronica Catete are
absent. Deepti Joshi and Jennifer L. Albert, members of the largest
community of the second period, form a community with Robin Jocius and
Melanie Blanton. The leading group changes in each period.

## Further tables and figures

\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"measures"``)``                     ``# centralities of all nodes`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"nodes"``)``                        ``# nodes of the network`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"edges"``)``                        ``# links with weight and count`\
[`get_results`](https://pak.dynasite.org/scientometrics/reference/get_results.md)`(``coauthors``, table ``=`` ``"construction"``)``                 ``# settings of the network`\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``coauthors``, communities ``=`` ``"walktrap"``, seed ``=`` ``1``)``  ``# communities by another method`\
[`plot_network`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)`(``coauthors``, layout ``=`` ``"kk"``, seed ``=`` ``1``)``             ``# another layout`

## References

Kessler, M. M. (1963). Bibliographic coupling between scientific papers.
*American Documentation, 14*(1), 10–25.
<https://doi.org/10.1002/asi.5090140103>

López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A
concise introduction and a detailed methodology for mapping the
scientific field of computing education research. In M. Apiola, S.
López-Pernas, & M. Saqr (Eds.), *Past, present and future of computing
education research: A global perspective* (pp. 79–99). Springer.
<https://doi.org/10.1007/978-3-031-25336-2_5>

Newman, M. E. J. (2001). Scientific collaboration networks. II. Shortest
paths, weighted networks, and centrality. *Physical Review E, 64*(1),
016132. <https://doi.org/10.1103/PhysRevE.64.016132>

Saqr, M., & López-Pernas, S. (2022). The curious case of centrality
measures: A large-scale empirical investigation. *Journal of Learning
Analytics, 9*(1), 13–31. <https://doi.org/10.18608/jla.2022.7415>

Saqr, M., López-Pernas, S., Conde-González, M. Á., & Hernández-García,
Á. (2024). Social network analysis: A primer, a guide and a tutorial in
R. In M. Saqr & S. López-Pernas (Eds.), *Learning analytics methods and
tutorials* (pp. 491–518). Springer.
<https://doi.org/10.1007/978-3-031-54464-4_15>

Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education:
A travelogue through five decades. *IEEE Access, 10*, 32361–32380.
<https://doi.org/10.1109/ACCESS.2022.3159674>

Small, H. (1973). Co-citation in the scientific literature: A new
measure of the relationship between two documents. *Journal of the
American Society for Information Science, 24*(4), 265–269.
<https://doi.org/10.1002/asi.4630240406>

van Eck, N. J., & Waltman, L. (2009). How to normalize cooccurrence
data? An analysis of some well-known similarity measures. *Journal of
the American Society for Information Science and Technology, 60*(8),
1635–1651. <https://doi.org/10.1002/asi.21075>
