# Construct and measure a bibliometric network

A bibliometric network links the entries of a literature: authors,
keywords, countries, institutions, sources, cited references or papers.
`networks()` constructs networks of collaboration, co-occurrence,
bibliographic coupling, co-citation, citation and equivalence, and
estimates the centrality of the nodes and the properties of the network.
The networks are built with bibnets and measured with cograph.

## Usage

``` r
networks(
  data,
  network = c("authors", "keywords", "keywords_plus", "countries", "institutions",
    "sources", "references", "documents"),
  type = NULL,
  counting = "full",
  similarity = "none",
  threshold = 0,
  min_occur = 1L,
  n = 50,
  attention = NULL,
  by = NULL,
  prune = NULL,
  filter_top = NULL,
  measures = c("degree", "strength", "eigenvector", "betweenness"),
  plot = FALSE,
  window = NULL,
  step = NULL,
  strategy = c("fixed", "sliding", "cumulative"),
  match_by = c("doi", "title"),
  column = NULL,
  sep = ";",
  span = NULL,
  remove = NULL,
  cited = NULL,
  ...,
  drop = NULL
)
```

## Arguments

- data:

  A bibliography, one row per paper, with the columns of
  [`data_read()`](https://pak.dynasite.org/scientometrics/reference/data_read.md)
  and
  [`data_tidy()`](https://pak.dynasite.org/scientometrics/reference/data_tidy.md)
  (`authors`, `journal`, `keywords`, `year` ...), or a bibliometrix data
  frame (`AU`, `SO`, `DE`, `PY` ...). Several values in one cell are
  separated by `sep`.

- network:

  Kind of node: `"authors"` (default), `"keywords"`, `"keywords_plus"`,
  `"countries"`, `"institutions"`, `"sources"`, `"references"` or
  `"documents"`, the papers. Two or more kinds give a multipartite
  network.

- type:

  Type of link, from the table in the section Links. Default `NULL`, the
  first type of the kind of node.

- counting:

  Counting method, not applied to citation and equivalence:

  - `"full"` (default), `"fractional"`, `"paper"` or `"strength"`;

  - positional methods, for collaboration of authors: `"harmonic"`,
    `"arithmetic"`, `"geometric"`, `"adaptive_geometric"`, `"golden"`,
    `"first"`, `"last"`, `"first_last"` or `"position_weighted"`, as
    defined in
    [`bibnets::author_network()`](https://rdrr.io/pkg/bibnets/man/author_network.html).
    `"first"` and `"last"` credit one author per paper and give no
    links. Other networks of authors use full counting, with a message.

- similarity:

  Normalisation of the weights, not applied to citation and equivalence:
  `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
  `"inclusion"` or `"equivalence"`.

- threshold:

  Minimum weight of a link, not applied to citation. Default 0.

- min_occur:

  Minimum number of papers of an entry; for documents, minimum number of
  papers that cite a reference. Default 1. Not applied to citation, with
  `attention` or with positional counting.

- n:

  Number of entries, those of largest size (section Normalisation): most
  papers, or most references in coupling networks; for citation, the
  papers with most links. A positive integer, `Inf` or `"all"`. Default
  50.

- attention:

  Weight of an entry by its position on the paper: `"proximity"`,
  `"lead"`, `"last"` or `"circular"`, as defined in
  [`bibnets::author_network()`](https://rdrr.io/pkg/bibnets/man/author_network.html).
  For authors, keywords, countries and institutions on the same paper;
  `type` and `counting` are then not used. Default `NULL`.

- by:

  Field whose shared entries link the nodes, in place of `type`: a kind
  of node except `"documents"`, or the name of a column
  ([`bibnets::conetwork()`](https://rdrr.io/pkg/bibnets/man/conetwork.html)).
  Not for networks of documents. Default `NULL`.

- prune:

  Number of heaviest links retained per node; a positive integer. A link
  is retained when among the heaviest of either end, and ties are
  retained
  ([`bibnets::prune()`](https://rdrr.io/pkg/bibnets/man/prune.html)).
  Default `NULL`, all links.

- filter_top:

  Number of nodes retained, those with most links, after `prune`
  ([`bibnets::filter_top()`](https://rdrr.io/pkg/bibnets/man/filter_top.html));
  a positive integer. Default `NULL`, all nodes.

- measures:

  Centralities, as named in
  [`cograph::centrality()`](https://sonsoles.me/cograph/reference/centrality.html).
  Default `"degree"`, `"strength"`, `"eigenvector"` and `"betweenness"`;
  `NULL` for none. Betweenness is slow for networks of thousands of
  nodes.

- plot:

  Whether to draw the network as well, with
  [`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md),
  or with
  [`plot_alluvial()`](https://pak.dynasite.org/scientometrics/reference/plot_alluvial.md)
  for several kinds of node: `FALSE` (default) or `TRUE`.

- window:

  Number of years per period; a positive integer. Default `NULL`, one
  network of all papers.

- step:

  Number of years between the starts (for `"cumulative"`, the ends) of
  consecutive periods. Default `NULL`, `window` for fixed periods and 1
  otherwise.

- strategy:

  Type of period: `"fixed"` (default), `"sliding"` or `"cumulative"`.

- match_by:

  Fields that match references to papers, for `type = "citation"`:
  `"doi"`, `"title"` or both (default), as `by` in
  [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

- column:

  Column of the nodes. Default `NULL`, the column of `network`: `AU`,
  `DE`, `ID`, `AU_CO`, `AU_UN`, `SO`, or `CR` for references and
  documents.

- sep:

  Separator between the values of one cell. Default `";"`.

- span:

  First and last year of the analysis, such as `c(2000, 2025)`, both
  included; `NA` leaves an end open. Papers outside the span and papers
  without a year are excluded before the analysis. Default `NULL`, all
  papers.

- remove:

  Entries excluded from the nodes, such as the search terms of the
  study; a character vector, or a data frame or file whose first column
  contains them. Whole entries are matched, regardless of capitals and
  spacing. Not for documents or for references from `cited`. Default
  `NULL`.

- cited:

  References of papers read without them
  (`data_read(path, drop = "references")`): the table of
  [`reference_read()`](https://pak.dynasite.org/scientometrics/reference/reference_read.md)
  or
  [`reference_extract()`](https://pak.dynasite.org/scientometrics/reference/reference_extract.md)
  read with `id`, matched to `data` by `id`. The table contains no
  references of papers without a year. Default `NULL`, the references in
  `data`.

- ...:

  Further arguments of the bibnets function that builds the network. The
  earlier name `top_n` of `n` is accepted with a warning.

- drop:

  Years excluded before the analysis, such as `2026` for an incomplete
  year. Default `NULL`.

## Value

A `scientometrics_network`, which is also a `cograph_network` and is
accepted by the functions of cograph. With `window`, a list of networks
named by period, such as `"2018-2020"`.
[`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)
draws the network, and `plot_network(x, communities = TRUE)` its
communities.

`get_results(x, "measures")`, one row per node, highest value of the
first centrality first; absent with `measures = NULL`:

- `node`: the entry; `paper`, the label of the paper, for documents;
  `layer` and `papers`, the kind of node and its number of occurrences,
  for several kinds of node;

- one column per centrality, by default `degree_all`, `strength_all`,
  `eigenvector` and `betweenness`.

`get_results(x, "nodes")`, one row per node: the columns that identify
it.

`get_results(x, "edges")`, one row per link:

- `from`, `to`: the nodes;

- `weight`: weight after counting and normalisation;

- `count`: number of shared papers, references or entries.

`get_results(x, "properties")`, one row for the network
([`cograph::network_summary()`](https://sonsoles.me/cograph/reference/network_summary.html)):

- `node_count`, `edge_count`, `density`, `component_count`: size,
  proportion of possible links present and number of components;

- `diameter`, `mean_distance`: longest and mean shortest path, with the
  inverse of the weight as the length of a link;

- `transitivity`, `reciprocity`, `assortativity_degree`, the
  centralisations and `min_cut`.

`get_results(x, "construction")`, one row per setting of the network:
`step`, `setting` and `meaning`.

## Links

`type` defines the link between two nodes. The first type in each row is
the default.

|  |  |
|----|----|
| `network` | `type` |
| `"authors"` | `"collaboration"`, `"coupling"`, `"co_citation"`, `"equivalence"` |
| `"keywords"`, `"keywords_plus"` | `"co_occurrence"` |
| `"countries"`, `"institutions"` | `"collaboration"`, `"coupling"`, `"equivalence"` |
| `"sources"` | `"coupling"`, `"co_citation"`, `"equivalence"` |
| `"references"` | `"co_citation"`, `"equivalence"` |
| `"documents"` | `"coupling"`, `"citation"`, `"equivalence"` |

- **Collaboration** and **co-occurrence**: both entries are on the same
  paper.

- **Coupling**: both entries cite the same reference. The references of
  all papers of an author, source, country or institution are pooled,
  and each counts once.

- **Co-citation**: one paper cites both entries. Cited authors are the
  first authors of the references. Cited authors and sources are read
  from the text of the references.

- **Citation**: a directed link from a paper to each paper of the data
  that it cites, with weight 1. References are matched to papers as in
  [`reference_match()`](https://pak.dynasite.org/scientometrics/reference/reference_match.md).

- **Equivalence**: the cosine, defined under Normalisation, of the full
  counts of collaboration (authors, countries, institutions),
  co-citation (references) or coupling (sources, documents).

With `by`, two entries are linked by the distinct entries of another
field on their papers, such as authors by shared keywords.

## Counting

Let \\(b\_{ki} = 1\\) when entry \\(i\\) is on paper \\(k\\) and 0
otherwise, and let \\(n_k\\) be the number of entries on paper \\(k\\).
The weight of a link of collaboration, co-occurrence or co-citation is
\$\$c\_{ij} = \sum_k v_k \\, b\_{ki} b\_{kj}, \qquad i \ne j,\$\$ where
\\(v_k\\) is the contribution of paper \\(k\\) to each of its links:

- `"full"`: \\(v_k = 1\\); \\(c\_{ij}\\) is the number of papers with
  both entries;

- `"fractional"`: \\(v_k = 1 / (n_k - 1)\\); the links of one entry from
  one paper sum to 1;

- `"paper"`: \\(v_k = 2 / (n_k (n_k - 1))\\); the links of one paper sum
  to 1;

- `"strength"`: the full count multiplied by \\(\sqrt{\log(m / s_i)
  \log(m / s_j)}\\), for \\(m\\) papers and \\(s_i\\) papers with entry
  \\(i\\).

In coupling networks, \\(c\_{ij}\\) is the number of shared references
under `"full"`. With \\(r_i\\) the number of references of entry
\\(i\\), `"fractional"` and `"paper"` both divide it by \\(\sqrt{r_i
r_j}\\). `"strength"` sums \\(\log(m / f)\\) over the shared references,
where \\(f\\) of the \\(m\\) citing entries cite the reference, and
divides the sum by \\(r_i r_j\\) when `similarity = "none"`.

With `by`, \\(c\_{ij}\\) is the number of shared entries under `"full"`.
With \\(g_i\\) the number of distinct entries of the other field on the
papers of entry \\(i\\), `"fractional"` divides it by \\(\sqrt{(g_i -
1)(g_j - 1)}\\) and `"paper"` by \\(\sqrt{g_i (g_i - 1) g_j (g_j - 1)} /
2\\), for \\(g_i\\) and \\(g_j\\) above 1. `"strength"` is defined as
for coupling.

For collaboration of authors, a positional method gives the authors of a
paper credits with sum 1 according to their position, and a paper adds
the product of the credits of two authors to their link. `"harmonic"`
credits are proportional to \\(1 / r\\) for position \\(r\\),
`"arithmetic"` to \\(n_k + 1 - r\\) and `"geometric"` to \\(2^{-r}\\).

## Normalisation

Normalisation expresses a link in proportion to the sizes of both
entries. With \\(c\_{ij}\\) the weight after counting and \\(s_i\\) the
size of entry \\(i\\), the measures are:

- `"association"`: \\(c\_{ij} / (s_i s_j)\\);

- `"cosine"`: \\(c\_{ij} / \sqrt{s_i s_j}\\);

- `"jaccard"`: \\(c\_{ij} / (s_i + s_j - c\_{ij})\\);

- `"inclusion"`: \\(c\_{ij} / \min(s_i, s_j)\\);

- `"equivalence"`: \\(c\_{ij}^2 / (s_i s_j)\\).

Under full counting, the size is the number of papers of the entry, the
number of distinct references in coupling networks, and the number of
distinct entries of the other field with `by`. Under other methods, it
is the sum of the contributions of these papers, references or entries.
The association strength is proportional to the ratio of the observed
count to the count expected under independence, and is recommended for
co-occurrence data.

## Centrality

- Degree is the number of links of a node.

- Strength is the sum of the weights of its links.

- Eigenvector centrality is high for nodes linked to other central
  nodes.

- Betweenness is the number of shortest paths between other nodes that
  pass through the node. The length of a link is the inverse of its
  weight, so that a strong link is a short distance.

## Periods

With `window`, the same network is constructed for periods of `window`
years:

- `"fixed"`: consecutive periods from the first year; the last may be
  shorter;

- `"sliding"`: periods that begin every `step` years;

- `"cumulative"`: periods from the first year, extended by `step` years.

Periods with fewer than two papers or without links are omitted. The `n`
entries are selected in each period.

## Networks of several kinds of node

Two or more values of `network`, such as `c("countries", "keywords")`,
give a multipartite network with one layer per kind of node, in the
order given. Entries of neighbouring layers are linked by the number of
papers that contain both. The layers are authors, keywords, Keywords
Plus, countries, institutions, sources, `"document_types"` or
references. `n` is the number of entries per layer, one value or one per
layer (default 15), and the default measures are degree and strength.
The arguments `threshold`, `measures`, `plot`, `sep`, `span`, `drop` and
`remove` apply; the others are an error.

## Assumptions

- Only linked entries are nodes. Authors without a co-author among the
  `n` entries are absent, and the network may have fewer than `n` nodes.

- Names are compared as text, in capitals. Homonyms are one node and
  variants are several;
  [`author_clean()`](https://pak.dynasite.org/scientometrics/reference/author_clean.md),
  [`keyword_clean()`](https://pak.dynasite.org/scientometrics/reference/keyword_clean.md)
  and
  [`reference_clean()`](https://pak.dynasite.org/scientometrics/reference/reference_clean.md)
  merge variants.

- Eigenvector centrality is 0 outside the component with the largest
  eigenvalue, and ranks the nodes of that component only. In a citation
  network without cycles it is 1 for papers that cite no other paper of
  the network and 0 for the others, with a warning of igraph.

- Co-authors share the references and keywords of their joint papers.
  Coupling of authors, and links by shared keywords, therefore partly
  repeat co-authorship.

## Conditions

- Error `scientometrics_bad_input`: invalid data or argument; a `type`
  not available for the kind of node; `by` with `type`, with `attention`
  or for documents; missing column; a network without links, also after
  `prune` and `filter_top`; no period with a network.

- Error `scientometrics_missing_package`: bibnets or cograph is not
  installed.

- Error `cograph_unknown_measure`: unknown centrality.

- Warning `scientometrics_renamed`: an argument under its earlier name.

- An unknown `counting` or `similarity` is an error of bibnets, without
  a class of this package.

## See also

[`plot_network()`](https://pak.dynasite.org/scientometrics/reference/plot_network.md)
to draw the network,
[`network_of()`](https://pak.dynasite.org/scientometrics/reference/network_of.md)
for the links alone,
[`theme_map()`](https://pak.dynasite.org/scientometrics/reference/theme_map.md)
for the themes of a keyword network;
[`bibnets::to_cograph()`](https://rdrr.io/pkg/bibnets/man/to_cograph.html),
[`cograph::centrality()`](https://sonsoles.me/cograph/reference/centrality.html),
[`cograph::communities()`](https://sonsoles.me/cograph/reference/communities.html),
[`cograph::network_summary()`](https://sonsoles.me/cograph/reference/network_summary.html).

## Examples

``` r
papers <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M",
         "KIM J;LEE A", "LEE A;PARK S", "KIM J;PARK S"),
  DE = c("MOOC;CHATBOT", "MOOC;FEEDBACK", "CHATBOT;MOOC;FEEDBACK", "DASHBOARD;FEEDBACK",
         "DASHBOARD;MOOC", "CHATBOT;DASHBOARD"),
  PY = 2018:2023
)
if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
  authors <- networks(papers, network = "authors")
  authors
  get_results(authors, "measures")
  get_results(authors, "edges")
  get_results(authors, "properties")
  get_results(authors, "construction")
  plot_network(authors, communities = TRUE)
  # Each paper adds 1 in all: 1/3 to each link of the paper of three authors.
  shared <- networks(papers, network = "authors", counting = "paper")
  get_results(shared, "edges")
  keywords <- networks(papers, network = "keywords", similarity = "association")
  get_results(keywords, "edges")
  networks(papers, network = "authors", by = "keywords")
  networks(papers, network = "authors", window = 3)
}

#> Networks of 2 periods
#>   2018-2020  Network of authors (collaboration): 3 nodes, 3 links
#>   2021-2023  Network of authors (collaboration): 3 nodes, 3 links
#> 
#> One period: x[["2018-2020"]]
```
