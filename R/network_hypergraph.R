# The hypergraph of a field: each paper is one hyperedge that joins all its entries of one field (its authors, its
# keywords, its references). The measures are computed here, in base R on integer codes, so that a field of millions
# of papers is measured without a matrix of entries by entries and without a pass over all pairs of papers: pairs
# of entries are made only within a paper of at most `max_size` entries. The hypergraphs package builds the
# hypergraph itself (output = "hypergraph"), and gives the PageRank and the communities of its entries.

# Whether the hypergraphs package can be used. One place, so that its absence can be simulated in the tests.
.hy_installed <- function() requireNamespace("hypergraphs", quietly = TRUE)

# The communities of the hypergraphs package are found on a dense matrix of entries by entries, which grows with
# the square of the entries: measured, 3,627 entries took 52 s and 1.4 GB for 10 seeds, so 5,000 take about twice
# that, and 20,000 would need tens of gigabytes.
.hy_most_for_communities <- 5000L

#' Analyse the hypergraph of a field: teams, repetition and nesting
#'
#' @description
#' A hypergraph joins any number of nodes in one hyperedge. In the hypergraph of
#' a field each paper is one hyperedge that joins all its entries of one field:
#' all its authors, all its keywords or all its references. A network of pairs
#' ([network_of()]) breaks a paper of five authors into ten links and forgets
#' that the five wrote one paper together; the hypergraph keeps the paper whole.
#' `network_hypergraph()` measures the size of the hyperedges (the size of
#' teams), each entry, how often teams repeat or are new, and how the hyperedges
#' nest in each other. `output = "hypergraph"` returns the hypergraph itself,
#' for the functions of the hypergraphs package.
#'
#' @section Hypergraph:
#' The entries of a paper are the values of its cell, split at `sep`, without
#' the spaces at their ends and in capitals, so that `"Saqr M"` and `"SAQR M"`
#' are one entry. An entry written twice on one paper counts once there, and a
#' message says how many were collapsed. An empty entry and an entry written
#' `"NA"` are no entry. A paper without an entry is no hyperedge and is left
#' out, with a message. Each row of `data` is a paper: two records of one paper
#' are two papers, so duplicates are best removed first ([data_deduplicate()]).
#'
#' Two papers with the same entries are two hyperedges, both kept: repeated
#' hyperedges are the repeat of a team, which the table `repetition` measures.
#'
#' @section Hyperauthorship and `max_size`:
#' A paper of hundreds of authors (hyperauthorship; Cronin, 2001) is one team
#' only in name, and its pairs of authors (tens of thousands) would swamp every
#' measure of pairs. A paper of more than `max_size` entries is therefore kept
#' in `sizes` and in the papers of each entry (`papers` of `nodes`), and left
#' out of every measure of pairs: the co-members and the strength of `nodes`,
#' the repetition and freshness of teams, the encapsulation, the triangles and
#' the edge density. A message says how many papers that is. The default of 25
#' follows Benson et al. (2018), who restricted their hypergraphs to simplices
#' of at most 25 nodes; `max_size = Inf` keeps every paper. A paper of one
#' entry has no pair: it is in `sizes`, in `papers` of `nodes`, and in the
#' encapsulation as a paper that a larger one can contain, and not in the
#' other measures of pairs.
#'
#' For `network = "references"`, the overlap of two hyperedges is the
#' bibliographic coupling of two papers (the references they share). Reference
#' lists are long, often longer than 25, so `max_size` decides which papers are
#' measured.
#'
#' @section Measures:
#' With \eqn{e} a paper and \eqn{|e|} its number of entries:
#' * Size of a paper (`sizes`, `sizes_by_year`, `size_classes`): \eqn{|e|}, the
#'   size of a team for authors (Wuchty, Jones and Uzzi, 2007; Milojević,
#'   2014).
#' * `papers` of an entry: its hyperdegree, the number of papers it is on.
#' * `co_members`: the number of distinct entries it shares a paper with, on
#'   papers of 2 to `max_size` entries: its degree in the network of pairs.
#' * `strength`: the strength of the entry in the network of Newman (2001), in
#'   which two entries are linked with the weight
#'   \eqn{w_{ij} = \sum_e \delta_i^e \delta_j^e / (|e| - 1)}{w_ij = sum over
#'   papers e with both i and j of 1 / (|e| - 1)}, over papers of two entries or
#'   more. The strength \eqn{\sum_j w_{ij}}{sum over j of w_ij} is then the
#'   number of papers the entry shares with others, as Newman notes, here on
#'   papers of 2 to `max_size` entries.
#' * `pagerank`: the PageRank of the random walk on the hypergraph of Chitra and
#'   Raphael (2019), from an entry to one of its papers and on to one of the
#'   entries of that paper, with damping 0.85 ([hypergraphs::hg_pagerank()] on
#'   the hypergraph of `output = "hypergraph"`, every paper included).
#' * Exact repeat (`share_repeat`): the share of papers whose entries are
#'   exactly those of a paper of an earlier year.
#' * Freshness (Zeng, Fan, Di, Wang and Havlin, 2021): `node_freshness` is the
#'   share of the entries of a paper that had shared no paper of an earlier year
#'   with any other entry of it; `link_freshness`, the share of its pairs of
#'   entries that had shared no paper of an earlier year. Each is the mean over
#'   the papers of the year.
#' * Encapsulation (LaRock and Lambiotte, 2023): a paper encapsulates another
#'   when the entries of the other are a part, and not all, of its own. The
#'   share of papers that encapsulate a paper of an earlier year or of the same
#'   year, a paper of one entry included.
#' * Triangles (Benson et al., 2018): in the network of pairs, three entries
#'   each two of which share a paper form a triangle. It is closed when one
#'   paper holds all three, and open otherwise. `triangles_open` is the share of
#'   open triangles.
#' * `edge_density`: the pairs of entries that share a paper, over all the
#'   pairs of the entries of the papers of 1 to `max_size` entries.
#'
#' Earlier means an earlier year: papers of the same year are not earlier than
#' each other, whatever their order in the data, so that no measure depends on
#' that order. The repetition and the freshness need the year of the papers
#' (`PY`); without it the table `repetition` is left out. Without `PY`, the
#' encapsulation takes every other paper, as if all were of one year; a paper
#' without a year is left out of every measure by year and of the
#' encapsulation.
#'
#' @section Communities:
#' `communities = TRUE` finds communities of entries with
#' [hypergraphs::hg_communities()]: Infomap (Rosvall and Bergstrom, 2008) on
#' the normalised association graph of the hypergraph, as in Coupette, Hartung
#' and Katz (2024), run from the seeds `seed`, `seed + 1`, ...,
#' `seed + runs - 1`, each with 100 trials; the partition that agrees most with
#' the others (the largest sum of adjusted mutual information) is kept. It is
#' off by default: the hypergraphs package builds a dense matrix of entries by
#' entries, so it is refused for more than 5,000 entries; narrow the field with
#' `span` or `remove` first. It needs the hypergraphs and igraph packages.
#'
#' @section Interpretation:
#' * The first years of the data have no earlier year to look back on: every
#'   team then looks fresh, and none repeats. The freshness of a year is
#'   comparable with that of other years once several years lie before it.
#' * The encapsulation counts a paper of one entry as a paper a team can
#'   contain: an author's paper alone is encapsulated by any later paper of a
#'   team with that author. The table `encapsulation` gives the share by size of
#'   the paper.
#' * A larger `max_size` adds the large teams, with many pairs each, to every
#'   measure of pairs.
#'
#' @section Scale:
#' Entries are integer codes, the hypergraph a sparse incidence, and pairs are
#' made only within the papers of 2 to `max_size` entries, at most
#' \eqn{\binom{25}{2} = 300}{300} per paper with the default `max_size`. The
#' triangles are counted on the network of pairs with each pair oriented
#' towards the entry of higher degree, and the closed ones from the triples of
#' entries within each paper. They are counted with `closure = TRUE` only: on a
#' synthetic field of 2,000,000 papers (team sizes 1 + Poisson(3), 200 papers of
#' 300 authors, 1.5 million authors) the call took 37 s without them and 150 s
#' with them; on 200,000 such papers, 2.5 s and 5.1 s.
#'
#' @inheritParams keyword_descriptives
#' @param network The field whose entries are the nodes: `"authors"`
#'   (default), `"keywords"`, `"keywords_plus"`, `"countries"`,
#'   `"institutions"` or `"references"`.
#' @param max_size Largest paper, in entries, measured by pairs; a whole number
#'   of 2 or more, or `Inf` for every paper. Default 25. Papers above it count
#'   in `sizes` and in the papers of each entry only.
#' @param group_size Largest group of `get_results(x, "cooccurrence")`, in
#'   entries: `2` for pairs, `3` (default) for pairs and triads, `4` adds the
#'   groups of four, and so on; a whole number of 2 or more, at most
#'   `max_size`.
#' @param min_papers Fewest papers a group must be on together to be in
#'   `get_results(x, "cooccurrence")`, and for a pair to be a tie of
#'   `get_results(x, "clusters")`; a whole number of 2 or more. Default 3.
#' @param min_degree Fewest ties an entry needs to be in
#'   `get_results(x, "clusters")`: a tie is a pair of entries together on
#'   `min_papers` papers or more. A whole number of 1 or more. Default 3, as in
#'   Saqr, Poquet and López-Pernas (2022).
#' @param n Number of rows printed of each table, the entries in most papers
#'   first, and of entries drawn by `plot(x, type = "nodes")`; a positive
#'   integer, `Inf` or `"all"`. Default 20. The tables hold every row.
#' @param output What is returned: `"result"` (default), the tables; or
#'   `"hypergraph"`, the hypergraph as a `net_hg` of the hypergraphs package,
#'   for its `hg_*()` functions. `max_size`, `n`, `group_size`, `min_papers`,
#'   `min_degree`, `closure`, `communities`, `runs` and `seed` are for the
#'   tables and are refused with
#'   `"hypergraph"`.
#' @param closure Whether to count the triangles of the network of pairs and
#'   the share of them that are open. Default `FALSE`: on a synthetic field of
#'   2,000,000 papers they took 112 s of the 150 s of the whole call (section
#'   Scale).
#' @param communities Whether to find the communities of the entries (section
#'   Communities). Default `FALSE`.
#' @param runs Number of seeds of the communities and of the clusters; a
#'   positive integer. Default 10.
#' @param seed First seed of the communities and of the clusters; an integer.
#'   Default 123.
#' @param column Column of the entries. Default `NULL`, the column of the
#'   field: `AU`, `DE`, `ID`, `AU_CO`, `AU_UN` or `CR`.
#' @param sep Separator between the entries of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`,
#'   both included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param remove Entries excluded, such as the search terms of the study; a
#'   character vector, or a data frame or file whose first column contains them.
#'   Whole entries are matched, regardless of capitals and spacing. Default
#'   `NULL`.
#' @param verbose `TRUE` or `FALSE`: report the progress of the work, at most
#'   once a tenth, with the time left. Default `FALSE`.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return With `output = "result"`, a `scientometrics_result`. Printed, it
#'   names its figures: `plot(x)` draws the share of papers of each size by
#'   year (without years, the papers of each size); `plot(x, type =
#'   "repetition")` the repeat and freshness of teams by year; `plot(x, type =
#'   "nodes")` the `n` entries in most papers; with igraph, `plot(x, type =
#'   "clusters")` the network of ties of the `n` largest clusters (`n = "all"`
#'   for every cluster), coloured and shaped by cluster, with a legend up to 12
#'   clusters (with cograph and bibnets), and `plot(x, type = "hypergraph")` the sets of each
#'   of the `n` largest clusters (`n = "all"` for every cluster) as a
#'   hypergraph, one figure per cluster, each set a hull coloured by its
#'   papers (with the hypergraphs package).
#'
#'   `get_results(x, "sizes")`, one row per size of paper:
#'   * `size`: number of entries; `papers`: papers of that size; `share`: their
#'     share of the papers.
#'   * `teams`: the distinct teams of that size (a team is the entries of a
#'     paper; two papers with the same entries are one team); `repeated`: the
#'     teams whose entries are together on two papers or more, alone or with
#'     others; `most`: the most papers of one team of that size. Teams are
#'     matched whole, so papers above `max_size` are counted here too.
#'
#'   `get_results(x, "teams")`, one row per team of two entries or more whose
#'   entries are together on two papers or more, most papers first, then the
#'   larger team:
#'   * `size`: its entries; `papers`: the papers that hold all of them;
#'   * `alone`: of those, the papers of exactly this team; `with_others`: the
#'     papers on which the team is with other entries (`papers - alone`);
#'   * `first_year`, `last_year`: of its papers (`NA` without `PY`);
#'   * `members`: its entries, joined by `"; "`.
#'
#'   `get_results(x, "cooccurrence")`, one row per group of 2 to `group_size`
#'   entries together on `min_papers` papers or more, most papers first, then
#'   the larger group. A group is counted on every paper of 2 to `max_size`
#'   entries that holds all of its entries, with or without other entries: the
#'   support of a set of items (Agrawal and Srikant, 1994), the weight of a
#'   face of the complex of collaborations (Patania et al., 2017). Pairs and
#'   triads that never published alone are counted too.
#'   * `size`: its entries (2, a pair; 3, a triad); `papers`: the papers that
#'     hold all of them;
#'   * `alone`: of those, the papers of exactly this group; `with_others`:
#'     `papers - alone`;
#'   * `overlap`: `papers` divided by the papers of the member on fewest
#'     papers, all papers of that member counted: the share of the rarest
#'     member's work done with the whole group, 1 when every paper of that
#'     member has the group;
#'   * `cohesion`: `papers` divided by the papers of the member on most
#'     papers, all papers of that member counted: the smallest share of any
#'     member's work done with the whole group, the h-confidence of the group
#'     (Xiong, Tan and Kumar, 2006): low when a member has most of their
#'     papers without the group;
#'   * `first_year`, `last_year`: of its papers (`NA` without `PY`);
#'   * `members`: its entries, alphabetically, joined by `"; "`.
#'
#'   `get_results(x, "clusters")`, with igraph, one row per cluster of the
#'   network of ties, found as Saqr, Poquet and López-Pernas (2022) found the
#'   groups of a co-authorship network: a tie joins two entries together on
#'   `min_papers` papers or more, weighted by fractional counting (the weight
#'   of Newman, 2001, section Measures; Perianes-Rodriguez et al., 2016); the
#'   entries with `min_degree` ties or more are kept, with the ties between
#'   them; Louvain (Blondel et al., 2008) is run from `runs` seeds from `seed`
#'   and the partition of highest modularity kept. Each entry is in one
#'   cluster, so a team is one row, not every group within it.
#'   * `cluster`: 1 the largest; `size`: its entries; `ties`: the ties within
#'     it;
#'   * `papers`: the papers of 2 to `max_size` entries with two of its entries
#'     or more; `first_year`, `last_year`: of those papers;
#'   * `members`: its entries, those with most weight of ties within it first.
#'
#'   `get_results(x, "cluster_sets")`, with igraph, one row per distinct set
#'   of a cluster's entries on its papers (each paper reduced to its entries
#'   in the cluster, two or more), by cluster, most papers first: `cluster`,
#'   `size`, `papers` (the papers with exactly that set of the cluster's
#'   entries) and `members`. These are the hyperedges `plot(x, type =
#'   "hypergraph")` draws, counted as [hypergraphs::hypergraph_membership()]
#'   counts sets within groups.
#'
#'   `get_results(x, "ties")`, with igraph, one row per tie between the
#'   entries kept, most papers first: `from`, `to`, `papers`, `weight` and
#'   `cluster` (`NA` for a tie between two clusters).
#'
#'   `get_results(x, "cluster_fit")`, with igraph, one row: the `entries` and
#'   `ties` of the network, its `clusters`, the `modularity` of the partition
#'   kept, the `runs`, the distinct `partitions` they gave and their
#'   `agreement` with the one kept (mean adjusted Rand index; 1 when every run
#'   gave it).
#'
#'   `get_results(x, "sizes_by_year")`, one row per year (with `PY`):
#'   * `year`, `papers`; `mean_size`, `median_size`: entries per paper;
#'   * `share_single`: share of papers of one entry; `share_above`: share of
#'     papers of more than `max_size` entries.
#'
#'   `get_results(x, "size_classes")`, one row per year and class of size (with
#'   `PY`): `year`, `class` (such as `"4-5"` or `"over 25"`), `papers` and
#'   `share` of the papers of the year.
#'
#'   `get_results(x, "nodes")`, one row per entry, most papers first, then by
#'   name:
#'   * `name`; `papers`: its papers (hyperdegree);
#'   * `co_members`, `strength`: section Measures;
#'   * `pagerank`: with the hypergraphs package only.
#'
#'   `get_results(x, "repetition")`, one row per year (with `PY`), over the
#'   papers of 2 to `max_size` entries:
#'   * `year`, `papers`;
#'   * `share_repeat`, `node_freshness`, `link_freshness`: section Measures.
#'
#'   `get_results(x, "nesting")`, one row per measure: `measure`
#'   (`"encapsulation"`, `"triangles_open"`, `"edge_density"`), `value`, and
#'   the `count` and the `of` it is the share of: papers that encapsulate
#'   another of papers of 2 to `max_size` entries; open triangles of
#'   triangles; pairs that share a paper of pairs of entries. `triangles_open`
#'   only with `closure = TRUE`.
#'
#'   `get_results(x, "encapsulation")`, one row per size of 2 to `max_size`:
#'   `size`, `papers`, `encapsulating` (the papers that encapsulate an earlier
#'   or same-year paper) and their `share`.
#'
#'   With `communities = TRUE`, `get_results(x, "communities")`, one row per
#'   entry: `name` and `community` (1 the largest); and
#'   `get_results(x, "community_summary")`, one row per community:
#'   `community`, `size` (entries), `papers` (papers with an entry in it) and
#'   `papers_within` (papers whose entries are all in it).
#'
#'   With `output = "hypergraph"`, a `net_hg` of the hypergraphs package: one
#'   node per entry, one hyperedge per paper, named by the column `id` when
#'   every paper has a distinct one, else by its row.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid data or argument; no column for
#'   the entries; no paper with an entry; no paper in `span`; an argument of the
#'   tables with `output = "hypergraph"`; `communities = TRUE` for more than
#'   5,000 entries.
#' * Error `scientometrics_missing_package`: `output = "hypergraph"` or
#'   `communities = TRUE` without the hypergraphs package; `communities = TRUE`
#'   without igraph.
#' * Messages report the papers without an entry, the entries written `"NA"`,
#'   the entries written twice on one paper, the papers above `max_size`, the
#'   papers without a year, and the tables or columns left out (the
#'   repetition without `PY`, the PageRank without the hypergraphs package,
#'   the clusters without igraph).
#' * The warnings of the hypergraphs package (such as a PageRank that did not
#'   converge) are passed on.
#'
#' @references
#' Agrawal, R., & Srikant, R. (1994). Fast algorithms for mining association
#' rules. *Proceedings of the 20th International Conference on Very Large Data
#' Bases*, 487-499.
#'
#' Benson, A. R., Abebe, R., Schaub, M. T., Jadbabaie, A., & Kleinberg, J.
#' (2018). Simplicial closure and higher-order link prediction. *Proceedings of
#' the National Academy of Sciences*, 115(48), E11221-E11230.
#' \doi{10.1073/pnas.1800683115}
#'
#' Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
#' Fast unfolding of communities in large networks. *Journal of Statistical
#' Mechanics: Theory and Experiment*, 2008(10), P10008.
#' \doi{10.1088/1742-5468/2008/10/P10008}
#'
#' Chitra, U., & Raphael, B. J. (2019). Random walks on hypergraphs with
#' edge-dependent vertex weights. *Proceedings of the 36th International
#' Conference on Machine Learning*, PMLR 97, 1172-1181.
#'
#' Coupette, C., Hartung, D., & Katz, D. M. (2024). Legal hypergraphs.
#' *Philosophical Transactions of the Royal Society A*, 382(2270), 20230141.
#' \doi{10.1098/rsta.2023.0141}
#'
#' Cronin, B. (2001). Hyperauthorship: A postmodern perversion or evidence of a
#' structural shift in scholarly communication practices? *Journal of the
#' American Society for Information Science and Technology*, 52(7), 558-569.
#' \doi{10.1002/asi.1097}
#'
#' LaRock, T., & Lambiotte, R. (2023). Encapsulation structure and dynamics in
#' hypergraphs. *Journal of Physics: Complexity*, 4(4), 045007.
#' \doi{10.1088/2632-072X/ad0b39}
#'
#' Milojević, S. (2014). Principles of scientific research team formation and
#' evolution. *Proceedings of the National Academy of Sciences*, 111(11),
#' 3984-3989. \doi{10.1073/pnas.1309723111}
#'
#' Newman, M. E. J. (2001). Scientific collaboration networks. II. Shortest
#' paths, weighted networks, and centrality. *Physical Review E*, 64(1),
#' 016132. \doi{10.1103/PhysRevE.64.016132}
#'
#' Patania, A., Petri, G., & Vaccarino, F. (2017). The shape of collaborations.
#' *EPJ Data Science*, 6(1), 18. \doi{10.1140/epjds/s13688-017-0114-8}
#'
#' Perianes-Rodriguez, A., Waltman, L., & van Eck, N. J. (2016). Constructing
#' bibliometric networks: A comparison between full and fractional counting.
#' *Journal of Informetrics*, 10(4), 1178-1195.
#' \doi{10.1016/j.joi.2016.10.006}
#'
#' Rosvall, M., & Bergstrom, C. T. (2008). Maps of random walks on complex
#' networks reveal community structure. *Proceedings of the National Academy of
#' Sciences*, 105(4), 1118-1123. \doi{10.1073/pnas.0706851105}
#'
#' Saqr, M., Poquet, O., & López-Pernas, S. (2022). Networks in education: A
#' travelogue through five decades. *IEEE Access*, 10, 32361-32380.
#' \doi{10.1109/ACCESS.2022.3159674}
#'
#' Wuchty, S., Jones, B. F., & Uzzi, B. (2007). The increasing dominance of
#' teams in production of knowledge. *Science*, 316(5827), 1036-1039.
#' \doi{10.1126/science.1136099}
#'
#' Xiong, H., Tan, P.-N., & Kumar, V. (2006). Hyperclique pattern discovery.
#' *Data Mining and Knowledge Discovery*, 13(2), 219-242.
#' \doi{10.1007/s10618-006-0043-9}
#'
#' Zeng, A., Fan, Y., Di, Z., Wang, Y., & Havlin, S. (2021). Fresh teams are
#' associated with original and multidisciplinary research. *Nature Human
#' Behaviour*, 5(10), 1314-1322. \doi{10.1038/s41562-021-01084-x}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("SAQR M", "SAQR M;LOPEZ-PERNAS S", "SAQR M;LOPEZ-PERNAS S",
#'          "SAQR M;LOPEZ-PERNAS S;TEDRE M", "TEDRE M;KIM J", "KIM J"),
#'   PY = c(2019, 2020, 2021, 2021, 2022, 2022)
#' )
#' # The team of 2021 with Tedre contains the pair of 2020: it encapsulates it.
#' teams <- network_hypergraph(papers)
#' teams
#' get_results(teams, "repetition")
#' # With the triangles of the network of pairs: S-L-T is closed by one paper.
#' closed <- network_hypergraph(papers, closure = TRUE)
#' get_results(closed, "nesting")
#' plot(teams)
#' @seealso [network_of()] for the links between pairs of entries;
#'   [authorship_collaboration()] for the authors per paper;
#'   [hypergraphs::hypergraph_membership()] for the hypergraph itself.
#' @export
network_hypergraph <- function(data,
                               network = c("authors", "keywords", "keywords_plus", "countries", "institutions",
                                           "references"),
                               max_size = 25, n = 20, output = c("result", "hypergraph"), group_size = 3,
                               min_papers = 3, min_degree = 3, closure = FALSE, communities = FALSE, runs = 10, seed = 123, column = NULL, sep = ";", span = NULL,
                               remove = NULL, verbose = FALSE) {
  progress <- .bb_progress("network_hypergraph", verbose)
  # What only the tables read changes nothing in the hypergraph: given with output = "hypergraph", it is refused.
  given <- c(max_size = !missing(max_size), n = !missing(n), group_size = !missing(group_size),
             min_papers = !missing(min_papers), min_degree = !missing(min_degree), closure = !missing(closure),
             communities = !missing(communities), runs = !missing(runs), seed = !missing(seed))
  network <- .bb_arg(network)
  output <- .bb_arg(output)
  .bb_whole(max_size, "max_size", least = 2, most = Inf)
  .bb_whole(group_size, "group_size", least = 2)
  .bb_whole(min_papers, "min_papers", least = 2)
  .bb_whole(min_degree, "min_degree")
  if (group_size > max_size) .bad_input("`group_size` must be at most `max_size`: groups are found within papers of up to `max_size` entries")
  n <- .bb_n(n)
  if (!(isTRUE(closure) || isFALSE(closure))) .bad_input("`closure` must be TRUE or FALSE")
  if (!(isTRUE(communities) || isFALSE(communities))) .bad_input("`communities` must be TRUE or FALSE")
  .bb_whole(runs, "runs")
  .bb_whole(seed, "seed", least = -.Machine$integer.max)
  .bb_one_string(sep, "sep")
  if (output == "hypergraph") {
    if (any(given)) {
      .bad_input(sprintf("%s %s for the tables: output = \"hypergraph\" returns the hypergraph alone",
                         paste(sprintf("`%s`", names(given)[given]), collapse = ", "),
                         if (sum(given) == 1L) "is" else "are"))
    }
    .bb_needs_package("hypergraphs", "network_hypergraph(output = \"hypergraph\")", present = .hy_installed())
  }
  if (communities) {
    .bb_needs_package("hypergraphs", "network_hypergraph(communities = TRUE)", present = .hy_installed())
    .bb_needs_package("igraph", "network_hypergraph(communities = TRUE)")
  }
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  column <- column %||% .bb_network_columns[[network]]
  .bb_one_string(column, "column")
  .bb_needs(data, column)
  data <- .bb_country_cells(data, column, sep)
  if (!is.null(remove) && is.list(data[[column]])) {
    .bad_input("`remove` is not for references kept as a list: leave them out of the table")
  }
  if (!is.null(remove)) data <- .rp_remove(data, column, remove, sep, "network_hypergraph", keep_original = FALSE)
  # A paper is named in the hypergraph by its `id` when every paper has a distinct one, else by its row, written
  # so that the alphabetical order is the order of the data.
  ids <- if ("id" %in% names(data)) as.character(data$id)
  if (is.null(ids) || anyNA(ids) || anyDuplicated(ids) > 0L) ids <- formatC(seq_len(nrow(data)), width = nchar(nrow(data)), flag = "0")
  year <- if ("PY" %in% names(data)) .bb_years(data$PY, "PY")
  field <- gsub("_", " ", network, fixed = TRUE)

  progress$stage("the entries")
  entries <- .hy_entries(data, column, sep, field)
  if (output == "hypergraph") {
    return(.hy_hypergraph(entries, ids) |> .bb_done(progress))
  }
  # Refused before any table is made: the communities could not be found.
  if (communities && length(entries$names) > .hy_most_for_communities) {
    .bad_input(sprintf(paste0("communities = TRUE is for at most %s entries: the hypergraphs package finds them on a ",
                              "dense matrix of entries by entries, and these papers have %s; narrow them with `span` ",
                              "or `remove`"), .bb_counted(.hy_most_for_communities), .bb_counted(length(entries$names))))
  }
  result <- .hy_tables(entries, year, max_size, closure, field, progress, group_size, min_papers, min_degree,
                       runs, seed)
  if (.hy_installed()) {
    progress$stage("the PageRank")
    ranked <- hypergraphs::hg_pagerank(.hy_hypergraph(entries, ids))
    result$nodes$pagerank <- ranked$pagerank[match(result$nodes$name, ranked$node)]
  } else {
    message("network_hypergraph: the PageRank of the entries is left out: it needs the hypergraphs package")
  }
  if (communities) {
    progress$stage("the communities")
    found <- .hy_communities(entries, ids, runs, seed)
    result$communities <- found$communities
    result$community_summary <- found$summary
  }
  if (length(result$skipped) > 0L) {
    message(sprintf("network_hypergraph: %d table(s) left out: %s", length(result$skipped),
                    paste(result$skipped, collapse = "; ")))
  }
  tables <- result[setdiff(names(result), c("sizes", "skipped", "counts"))]
  counts <- result$counts
  made <- .bb_result(result$sizes, "hypergraph", network,
                     sprintf("Hypergraph of %s: %s, %s %s; pairs within papers of 2 to %s %s", field,
                             .bb_papers(counts$papers), .bb_counted(counts$entries), field,
                             if (is.finite(max_size)) .bb_counted(max_size) else "any number of", field),
                     list(max_size = max_size, asked = n, tables = tables))
  .bb_done(made, progress)
}

# The entries of each paper as integer codes. `paper` and `code`, one element per entry of a paper, sorted by paper
# and then by code, an entry written twice on a paper kept once; `names`, the entries in alphabetical order, which
# the codes number; `papers`, the rows of the data. Says what is left out and what is collapsed.
.hy_entries <- function(data, column, sep, field) {
  cells <- as.character(.bb_flat_field(data[[column]], column))
  parts <- strsplit(cells, sep, fixed = TRUE)
  rm(cells)
  paper <- rep.int(seq_along(parts), lengths(parts))
  name <- unlist(parts, use.names = FALSE) %||% character()
  papers <- length(parts)
  rm(parts)
  # One spelling per entry, made once for each distinct spelling.
  name <- .bb_on_unique(name, \(written) toupper(trimws(gsub("[[:space:]]+", " ", written))))
  written_na <- !is.na(name) & name == "NA"
  if (any(written_na)) {
    message(sprintf("network_hypergraph: %s entries written \"NA\" are left out", .bb_counted(sum(written_na))))
  }
  kept <- !is.na(name) & nzchar(name) & !written_na
  paper <- paper[kept]
  name <- name[kept]
  names <- .bb_sort_text(unique(name))
  code <- match(name, names)
  rm(name)
  sorted <- order(paper, code, method = "radix")
  paper <- paper[sorted]
  code <- code[sorted]
  # Integer codes: an entry repeated on a paper is the same paper and code as the row before it.
  repeated <- c(FALSE, paper[-1L] == paper[-length(paper)] & code[-1L] == code[-length(code)])
  if (any(repeated)) {
    message(sprintf("network_hypergraph: %s entries written twice or more on one paper are counted once there",
                    .bb_counted(sum(repeated))))
  }
  paper <- paper[!repeated]
  code <- code[!repeated]
  size <- tabulate(paper, nbins = papers)
  if (!any(size > 0L)) .bad_input(sprintf("no paper has an entry of %s", field))
  if (any(size == 0L)) {
    message(sprintf("network_hypergraph: %s without %s %s left out", .bb_papers(sum(size == 0L)), field,
                    if (sum(size == 0L) == 1L) "is" else "are"))
  }
  list(paper = paper, code = code, names = names, size = size, papers = papers)
}

# The hypergraph of the hypergraphs package: one node per entry, one hyperedge per paper with an entry, sparse.
.hy_hypergraph <- function(entries, ids) {
  hypergraphs::hypergraph_membership(data.frame(entry = entries$names[entries$code], paper = ids[entries$paper],
                                                stringsAsFactors = FALSE),
                                     node = "entry", hyperedge = "paper", sparse = TRUE)
}

# The positions, in `paper` and `code` of .hy_entries(), of the entries of `papers`, all of `s` entries: a matrix of
# one row per paper and one column per entry, in the order of the codes. The entries of a paper are consecutive.
.hy_positions <- function(start, papers, s) {
  matrix(rep(start[papers], each = s) + rep.int(seq_len(s) - 1L, length(papers)), ncol = s, byrow = TRUE)
}

# Every pair (a, b), a < b, of the places 1..s: in the order of a, then b.
.hy_pair_places <- function(s) {
  list(a = rep.int(seq_len(s - 1L), (s - 1L):1L), b = sequence((s - 1L):1L, from = 2:s))
}

# Rows in groups of at most `most` cells, for work on `per_row` cells a row: memory stays bounded however many rows.
.hy_chunks <- function(rows, per_row, most = 4e6) {
  each <- max(1L, as.integer(floor(most / max(1, per_row))))
  split(seq_len(rows), ceiling(seq_len(rows) / each))
}

# The smallest value of each group, NA for a group without a known value.
.hy_first_of <- function(value, group, groups) {
  known <- which(!is.na(value) & !is.na(group))
  ordered <- known[order(group[known], value[known], method = "radix")]
  first <- ordered[!duplicated(group[ordered])]
  out <- vector(typeof(value), groups)
  out[] <- NA
  out[group[first]] <- value[first]
  out
}

# Every table of the result but the PageRank and the communities.
.hy_tables <- function(entries, year, max_size, closure, field, progress, group_size = 3L, min_papers = 3L,
                       min_degree = 3L, runs = 10L, seed = 123L) {
  paper <- entries$paper
  code <- entries$code
  size <- entries$size
  n_entries <- length(entries$names)
  n_papers <- entries$papers
  start <- cumsum(size) - size + 1L
  with_entry <- size > 0L
  above <- size > max_size
  if (any(above)) {
    message(sprintf(paste0("network_hypergraph: %s %s more than %s %s (max_size); they count in `sizes` and in the ",
                           "papers of each entry, and are left out of the measures of pairs"),
                    .bb_papers(sum(above)), if (sum(above) == 1L) "has" else "have", .bb_counted(max_size), field))
  }
  has_year <- !is.null(year)
  # Without years every paper is of one time: what is earlier or of the same year is every other paper.
  when <- if (has_year) as.integer(year) else integer(n_papers)
  dated <- !is.na(when)
  if (has_year && any(with_entry & !dated)) {
    message(sprintf("network_hypergraph: %s without a year %s left out of the tables by year and of the encapsulation",
                    .bb_papers(sum(with_entry & !dated)), if (sum(with_entry & !dated) == 1L) "is" else "are"))
  }

  progress$stage("the sizes")
  sizes <- .hy_sizes(size, with_entry)
  by_year <- if (has_year) .hy_sizes_by_year(size, when, with_entry & dated, max_size)

  progress$stage("the pairs of entries")
  paired <- which(size >= 2L & size <= max_size)
  blocks <- split(paired, size[paired])
  pairs <- .hy_pairs(blocks, start)
  # The pairs sorted by their two entries, the earliest year first: each distinct pair is one run of rows.
  pair_paper <- paper[pairs$i]
  sorted <- order(code[pairs$i], code[pairs$j], when[pair_paper], method = "radix", na.last = TRUE)
  m <- length(sorted)
  sorted_first <- code[pairs$i[sorted]]
  sorted_second <- code[pairs$j[sorted]]
  new_pair <- if (m > 0L) c(TRUE, sorted_first[-1L] != sorted_first[-m] | sorted_second[-1L] != sorted_second[-m]) else logical()
  edges <- list(i = sorted_first[new_pair], j = sorted_second[new_pair])
  rm(sorted_first, sorted_second)
  run <- cumsum(new_pair)
  co_members <- tabulate(edges$i, nbins = n_entries) + tabulate(edges$j, nbins = n_entries)

  hyperdegree <- tabulate(code, nbins = n_entries)
  strength <- tabulate(code[size[paper] >= 2L & size[paper] <= max_size], nbins = n_entries)
  nodes <- data.frame(name = entries$names, papers = hyperdegree, co_members = co_members, strength = strength,
                      stringsAsFactors = FALSE)
  nodes <- nodes[order(-nodes$papers, nodes$name, method = "radix"), , drop = FALSE]
  rownames(nodes) <- NULL

  # Each occurrence of a pair: whether it was on a paper of an earlier year (the first year of its run is earlier).
  sorted_when <- when[pair_paper[sorted]]
  earlier <- logical(m)
  earlier[sorted] <- sorted_when > sorted_when[new_pair][run]
  rm(sorted_when)
  progress$stage("the teams")
  teamed <- .hy_teams(sizes, size, start, paper, code, n_entries, entries$names, when, has_year)
  progress$stage("the groups together")
  together <- .hy_cooccurrence(paper, code, size, max_size, when, has_year, n_entries, entries$names,
                               as.integer(min_papers), as.integer(group_size))
  tables <- list(sizes = teamed$sizes, sizes_by_year = by_year$table, size_classes = by_year$classes, nodes = nodes,
                 teams = teamed$teams, cooccurrence = together$table)
  # The clusters of the network of ties, with igraph (Suggests); without it the tables are left out, and said so.
  if (requireNamespace("igraph", quietly = TRUE)) {
    progress$stage("the clusters")
    clustered <- .hy_clusters(together$ties, n_entries, entries$names, as.integer(min_degree), runs, seed, paper,
                              code, size, max_size, when, has_year)
    tables <- c(tables, clustered)
  } else {
    message("network_hypergraph: the tables clusters, ties and cluster_fit are left out: they need igraph")
  }
  rm(teamed)
  skipped <- character()
  sets <- .hy_sets(blocks, start, code)
  if (has_year) {
    progress$stage("the repetition of teams")
    tables$repetition <- .hy_repetition(size, when, dated, paired, pairs, pair_paper, earlier, sets, paper,
                                        length(code))
  } else {
    skipped <- c(skipped, "repetition (the data has no year `PY`)")
  }

  progress$stage("the nesting of papers")
  encapsulating <- .hy_encapsulating(entries, start, when, dated, max_size, sets, pairs, pair_paper, sorted, run,
                                     new_pair)
  targets <- paired[dated[paired]]
  encapsulation <- .hy_encapsulation_table(size[targets], encapsulating[targets])
  in_projection <- unique(code[size[paper] <= max_size])
  possible <- length(in_projection) * (length(in_projection) - 1) / 2
  nesting <- data.frame(measure = "encapsulation", value = if (length(targets) > 0L) mean(encapsulating[targets]) else NA_real_,
                        count = sum(encapsulating[targets]), of = length(targets), stringsAsFactors = FALSE)
  if (closure) {
    progress$stage("the triangles")
    triangles <- .hy_triangles(edges, co_members, n_entries)
    closed <- .hy_closed_triangles(blocks, start, code, edges, n_entries)
    nesting <- rbind(nesting, data.frame(measure = "triangles_open",
                                         value = if (triangles > 0) (triangles - closed) / triangles else NA_real_,
                                         count = triangles - closed, of = triangles, stringsAsFactors = FALSE))
  }
  nesting <- rbind(nesting, data.frame(measure = "edge_density",
                                       value = if (possible > 0) length(edges$i) / possible else NA_real_,
                                       count = length(edges$i), of = possible, stringsAsFactors = FALSE))
  tables$nesting <- nesting
  tables$encapsulation <- encapsulation
  if (!has_year) skipped <- c("sizes_by_year and size_classes (the data has no year `PY`)", skipped)
  tables <- Filter(Negate(is.null), tables)
  c(tables, list(skipped = skipped, counts = list(papers = sum(with_entry), entries = n_entries)))
}

# The teams of each size, and the teams whose entries are together on more than one paper. A team is the set of
# entries of a paper, matched whole (two papers with the same entries are one team), so a paper above max_size is a
# team too. A team is on every paper that holds all its entries: alone (the paper's entries are the team's) or with
# others (the paper holds more entries). `sizes` gains, for each size, its distinct teams, how many of them are together
# on two papers or more, and the most papers of one of them; `teams` is one row per team of two entries or more
# together on two papers or more.
.hy_teams <- function(sizes, size, start, paper, code, n_entries, names, when, has_year) {
  with_entry <- which(size >= 1L)
  sets <- .hy_sets(split(with_entry, size[with_entry]), start, code)
  n_sets <- max(c(0L, sets), na.rm = TRUE)
  alone <- tabulate(sets, nbins = n_sets)
  # The first paper of each team, in the order of the teams' numbers: its entries are the team's.
  first <- with_entry[!duplicated(sets[with_entry])]
  first <- first[order(sets[first], method = "radix")]
  team_size <- size[first]
  together <- .hy_together(first, team_size, start, size, paper, code, n_entries, when)
  papers <- together$papers
  at <- match(team_size, sizes$size)
  sizes$teams <- tabulate(at, nbins = nrow(sizes))
  sizes$repeated <- tabulate(at[papers >= 2L], nbins = nrow(sizes))
  # The most papers of one team of each size: the first of each size, the teams in decreasing order of papers.
  most <- order(at, -papers, method = "radix")
  top <- most[!duplicated(at[most])]
  sizes$most <- integer(nrow(sizes))
  sizes$most[at[top]] <- papers[top]
  kept <- which(papers >= 2L & team_size >= 2L)
  no_year <- rep(NA_integer_, length(kept))
  members <- vapply(first[kept], \(one) paste(names[code[seq.int(start[one], length.out = size[one])]],
                                              collapse = "; "), character(1))
  teams <- data.frame(size = team_size[kept], papers = papers[kept], alone = alone[kept],
                      with_others = papers[kept] - alone[kept],
                      first_year = if (has_year) together$first_year[kept] else no_year,
                      last_year = if (has_year) together$last_year[kept] else no_year,
                      members = members, stringsAsFactors = FALSE)
  teams <- teams[order(-teams$papers, -teams$size, teams$first_year, teams$members, method = "radix"), , drop = FALSE]
  rownames(teams) <- NULL
  list(sizes = sizes, teams = teams)
}

# For each team (`first`, a paper whose entries are the team's; `k`, its size): the papers that hold all its entries,
# and the first and last year of those papers. Those papers are among the papers of the team's entry on fewest papers;
# each of them is tested for every entry of the team by binary search in the entries, which are sorted by paper, then
# by code. The work is done in groups of at most 4 million tests, so memory stays bounded at any size of field.
.hy_together <- function(first, k, start, size, paper, code, n_entries, when) {
  n_teams <- length(first)
  degree <- tabulate(code, nbins = n_entries)
  entry_papers <- paper[order(code, paper, method = "radix")]
  entry_start <- cumsum(degree) - degree + 1L
  # One number per entry of a paper, increasing as the entries are sorted by paper, then code (a double: it can pass
  # the largest integer); a test is matched back on the integer paper and code, so no double is compared.
  key <- (paper - 1) * n_entries + code
  team_of <- rep.int(seq_len(n_teams), k)
  members <- code[sequence(k, from = start[first])]
  fewest <- order(team_of, degree[members], method = "radix")
  rarest <- members[fewest][!duplicated(team_of[fewest])]
  rm(team_of, members, fewest)
  papers <- degree[rarest]
  tested <- which(k >= 2L)
  work <- as.numeric(degree[rarest[tested]]) * (k[tested] - 1L)
  groups <- split(tested, floor(cumsum(work) / 4e6))
  holding <- lapply(groups, \(teams) {
    team <- rep.int(teams, degree[rarest[teams]])
    candidate <- entry_papers[sequence(degree[rarest[teams]], from = entry_start[rarest[teams]])]
    large_enough <- size[candidate] >= k[team]
    team <- team[large_enough]
    candidate <- candidate[large_enough]
    # Each candidate holds the team's rarest entry: the other entries are tested.
    need <- k[team]
    row <- rep.int(seq_along(team), need)
    member <- code[sequence(need, from = start[first[team]])]
    other <- member != rarest[team[row]]
    row <- row[other]
    member <- member[other]
    need <- need - 1L
    at_paper <- candidate[row]
    position <- findInterval((at_paper - 1) * n_entries + member, key)
    found <- position > 0L
    found[found] <- paper[position[found]] == at_paper[found] & code[position[found]] == member[found]
    holds <- tabulate(row[found], nbins = length(team)) == need
    list(team = team[holds], paper = candidate[holds])
  })
  held_team <- unlist(lapply(holding, `[[`, "team"), use.names = FALSE) %||% integer()
  held_paper <- unlist(lapply(holding, `[[`, "paper"), use.names = FALSE) %||% integer()
  papers[tested] <- tabulate(held_team, nbins = n_teams)[tested]
  # The years of the teams of one entry are those of the entry's papers.
  single <- which(k == 1L)
  held_team <- c(held_team, rep.int(single, degree[rarest[single]]))
  held_paper <- c(held_paper, entry_papers[sequence(degree[rarest[single]], from = entry_start[rarest[single]])])
  held_when <- when[held_paper]
  list(papers = papers, first_year = .hy_first_of(held_when, held_team, n_teams),
       last_year = -.hy_first_of(-held_when, held_team, n_teams))
}

# The groups of 2 to `group_size` entries together on `min_papers` papers or more, counted on every paper of 2 to
# max_size entries that holds the whole group, alone or with other entries: the support of a set of items (Agrawal and
# Srikant 1994), the weight of a face of the co-authorship complex (Patania, Petri and Vaccarino 2017). Every subset of
# a group on `min_papers` papers is on as many, so a group of k entries is looked for only among the entries of a
# paper that are in a group of k - 1 on `min_papers` papers or more (the a priori rule): the count of every group kept
# is exact, and the work stays small at any size of field. The pairs kept are also the ties of the clusters.
.hy_cooccurrence <- function(paper, code, size, max_size, when, has_year, n_entries, names, min_papers, group_size) {
  degree <- tabulate(code, nbins = n_entries)
  counted <- size[paper] >= 2L & size[paper] <= max_size
  # The entries of each paper that can be in a group: on min_papers papers or more of 2 to max_size entries.
  usable <- tabulate(code[counted], nbins = n_entries) >= min_papers
  keep <- counted & usable[code]
  held_paper <- paper[keep]
  held_code <- code[keep]
  levels <- list()
  ties <- data.frame(from = integer(), to = integer(), papers = integer(), weight = numeric())
  k <- 2L
  # One level a size of group: each needs the entries kept by the level before it, so the levels run in turn.
  while (k <= group_size && length(held_paper) > 0L) {
    found <- .hy_groups_of(held_paper, held_code, k, min_papers)
    if (is.null(found)) break
    if (k == 2L) ties <- .hy_ties(found, size)
    levels[[length(levels) + 1L]] <- .hy_group_table(found, k, size, when, has_year, degree, names)
    held_paper <- found$next_paper
    held_code <- found$next_code
    k <- k + 1L
  }
  empty <- data.frame(size = integer(), papers = integer(), alone = integer(), with_others = integer(),
                      overlap = numeric(), cohesion = numeric(), first_year = integer(), last_year = integer(), members = character(),
                      stringsAsFactors = FALSE)
  table <- do.call(rbind, c(list(empty), levels))
  table <- table[order(-table$papers, -table$size, table$members, method = "radix"), , drop = FALSE]
  rownames(table) <- NULL
  list(table = table, ties = ties)
}

# The pairs of the first level as ties: the codes of their two entries, their papers and their weight in the network
# of Newman (2001), the sum over their papers of 1 / (entries - 1) (fractional counting, Perianes-Rodriguez, Waltman
# and van Eck 2016), so that a paper of many entries ties each pair less.
.hy_ties <- function(found, size) {
  groups <- nrow(found$members)
  data.frame(from = found$members[, 1L], to = found$members[, 2L], papers = tabulate(found$group, nbins = groups),
             weight = as.vector(rowsum(1 / (size[found$paper] - 1), found$group, reorder = TRUE)))
}

# The clusters of the network of ties, as Saqr, Poquet and López-Pernas (2022) found the groups of a co-authorship
# network: the ties are the pairs together on min_papers papers or more, weighted by fractional counting; the entries
# with min_degree ties or more are kept, with the ties between them; Louvain (Blondel et al. 2008) is run from
# `runs` seeds and the partition of highest modularity kept, with the agreement of the runs with it (the adjusted
# Rand index), since Louvain depends on the order it visits the entries. Returns the clusters, one row each, the
# ties, one row each, and the fit, one row.
.hy_clusters <- function(ties, n_entries, names, min_degree, runs, seed, paper, code, size, max_size, when, has_year) {
  degree <- tabulate(c(ties$from, ties$to), nbins = n_entries)
  kept <- degree >= min_degree
  ties <- ties[kept[ties$from] & kept[ties$to], , drop = FALSE]
  empty_clusters <- data.frame(cluster = integer(), size = integer(), ties = integer(), papers = integer(),
                               first_year = integer(), last_year = integer(), members = character(),
                               stringsAsFactors = FALSE)
  empty_ties <- data.frame(from = character(), to = character(), papers = integer(), weight = numeric(),
                           cluster = integer(), stringsAsFactors = FALSE)
  if (nrow(ties) == 0L) {
    return(list(clusters = empty_clusters,
                cluster_sets = data.frame(cluster = integer(), size = integer(), papers = integer(),
                                          members = character(), stringsAsFactors = FALSE),
                ties = empty_ties,
                cluster_fit = data.frame(entries = 0L, ties = 0L, clusters = 0L, modularity = NA_real_,
                                         runs = as.integer(runs), partitions = NA_integer_, agreement = NA_real_)))
  }
  graph <- igraph::graph_from_data_frame(data.frame(from = names[ties$from], to = names[ties$to],
                                                    weight = ties$weight, stringsAsFactors = FALSE), directed = FALSE)
  restore_seed <- .nm_restore_seed()
  on.exit(restore_seed(), add = TRUE, after = FALSE)
  partition <- .nm_partition(graph, "louvain", igraph::E(graph)$weight, as.integer(runs), seed)
  vertex_code <- match(igraph::V(graph)$name, names)
  # Clusters numbered by size, the largest first; among equals by their first entry in alphabetical order.
  found <- partition$membership
  members_of <- tabulate(found)
  first_code <- vapply(seq_along(members_of), \(group) min(vertex_code[found == group]), integer(1))
  number <- integer(length(members_of))
  number[order(-members_of, first_code, method = "radix")] <- seq_along(members_of)
  cluster <- rep(NA_integer_, n_entries)
  cluster[vertex_code] <- number[found]
  count <- length(members_of)
  inside <- cluster[ties$from] == cluster[ties$to]
  tie_cluster <- ifelse(inside, cluster[ties$from], NA_integer_)
  # The papers of a cluster: those of 2 to max_size entries with two of its entries or more.
  counted <- size[paper] >= 2L & size[paper] <= max_size & !is.na(cluster[code])
  held_paper <- paper[counted]
  held_cluster <- cluster[code[counted]]
  key <- (as.numeric(held_paper) - 1) * count + held_cluster
  twice <- unique(key[duplicated(key)])
  cluster_paper <- (twice - 1) %/% count + 1
  cluster_of <- as.integer((twice - 1) %% count + 1)
  years <- when[cluster_paper]
  # The exact sets of each cluster: on each paper, its entries in the cluster (two or more), counted as
  # hypergraphs::hypergraph_membership() counts sets within groups.
  in_paper <- (as.numeric(held_paper) - 1) * count + held_cluster
  shared <- in_paper %in% twice
  set_key <- in_paper[shared]
  set_code <- code[counted][shared]
  set_order <- order(set_key, names[set_code], method = "radix")
  set_text <- vapply(split(names[set_code[set_order]], set_key[set_order]), paste, character(1), collapse = "; ")
  set_cluster <- as.integer((as.numeric(names(set_text)) - 1) %% count + 1)
  set_size <- as.vector(table(set_key)[names(set_text)])
  set_id <- paste(set_cluster, set_text, sep = "\r")
  set_count <- table(set_id)
  first_set <- !duplicated(set_id)
  sets <- data.frame(cluster = set_cluster[first_set], size = as.integer(set_size[first_set]),
                     papers = as.integer(set_count[set_id[first_set]]), members = unname(set_text[first_set]),
                     stringsAsFactors = FALSE)
  sets <- sets[order(sets$cluster, -sets$papers, -sets$size, sets$members, method = "radix"), , drop = FALSE]
  rownames(sets) <- NULL
  # The members of each cluster, those with most weight inside it first, then alphabetically.
  strength <- as.vector(tapply(c(ties$weight[inside], ties$weight[inside]), factor(c(ties$from[inside], ties$to[inside]),
                                                                                   levels = seq_len(n_entries)), sum))
  strength[is.na(strength)] <- 0
  placed <- which(!is.na(cluster))
  placed <- placed[order(cluster[placed], -strength[placed], names[placed], method = "radix")]
  clusters <- data.frame(
    cluster = seq_len(count), size = tabulate(cluster[placed], nbins = count),
    ties = tabulate(tie_cluster[inside], nbins = count), papers = tabulate(cluster_of, nbins = count),
    first_year = if (has_year) .hy_first_of(years, cluster_of, count) else rep(NA_integer_, count),
    last_year = if (has_year) -.hy_first_of(-years, cluster_of, count) else rep(NA_integer_, count),
    members = vapply(split(names[placed], cluster[placed]), paste, character(1), collapse = "; "),
    stringsAsFactors = FALSE)
  rownames(clusters) <- NULL
  links <- data.frame(from = names[ties$from], to = names[ties$to], papers = ties$papers, weight = ties$weight,
                      cluster = tie_cluster, stringsAsFactors = FALSE)
  links <- links[order(-links$papers, -links$weight, links$from, links$to, method = "radix"), , drop = FALSE]
  rownames(links) <- NULL
  fit <- data.frame(entries = as.integer(igraph::vcount(graph)), ties = as.integer(igraph::ecount(graph)), clusters = count,
                    modularity = igraph::modularity(graph, found, weights = igraph::E(graph)$weight),
                    runs = as.integer(partition$runs), partitions = as.integer(partition$distinct),
                    agreement = partition$agreement)
  list(clusters = clusters, cluster_sets = sets, ties = links, cluster_fit = fit)
}

# The groups of k entries on min_papers papers or more, from the entries `held_code` of the papers `held_paper`
# (sorted by paper, then code). Each paper gives every k of its entries, the papers of one number of entries at a
# time, in groups of rows that keep memory bounded. Returns the code of each member of each group kept, the paper and
# group of each occurrence, and the entries of each paper that are in a group kept, for the next level.
.hy_groups_of <- function(held_paper, held_code, k, min_papers) {
  held <- tabulate(held_paper)
  papers_of <- which(held >= k)
  if (length(papers_of) == 0L) return(NULL)
  first <- cumsum(held) - held + 1L
  by_size <- split(papers_of, held[papers_of])
  occurrences <- lapply(names(by_size), \(s) {
    s <- as.integer(s)
    choices <- utils::combn(s, k)
    per_paper <- ncol(choices)
    lapply(.hy_chunks(length(by_size[[as.character(s)]]), per_paper * k), \(rows) {
      papers <- by_size[[as.character(s)]][rows]
      members <- matrix(held_code[.hy_positions(first, papers, s)], ncol = s)
      # Every k of the s entries of each paper: one row per paper and choice, the choices of a paper together.
      tuple <- vapply(seq_len(k), \(place) as.vector(t(members[, choices[place, ], drop = FALSE])),
                      integer(length(papers) * per_paper))
      list(paper = rep(papers, each = per_paper), tuple = matrix(tuple, ncol = k))
    })
  }) |> unlist(recursive = FALSE)
  paper <- unlist(lapply(occurrences, `[[`, "paper"), use.names = FALSE)
  tuple <- do.call(rbind, lapply(occurrences, `[[`, "tuple"))
  rm(occurrences)
  ordered <- do.call(order, c(lapply(seq_len(k), \(place) tuple[, place]), list(method = "radix")))
  rows <- length(ordered)
  differs <- if (rows > 1L) rowSums(tuple[ordered[-1L], , drop = FALSE] != tuple[ordered[-rows], , drop = FALSE]) > 0L
  run <- cumsum(c(TRUE, differs))
  group <- integer(rows)
  group[ordered] <- run
  times <- tabulate(group)
  good <- times >= min_papers
  kept <- good[group]
  if (!any(kept)) return(NULL)
  # The groups kept, numbered anew; the members of each from its first occurrence.
  number <- cumsum(good) * good
  occurrence_group <- number[group[kept]]
  occurrence_paper <- paper[kept]
  first_of <- which(kept)[!duplicated(occurrence_group)]
  members <- tuple[first_of[order(number[group[first_of]], method = "radix")], , drop = FALSE]
  # The entries of each paper in a group kept: the next level looks only among them.
  pairs <- unique(data.frame(paper = rep(occurrence_paper, k), code = as.vector(tuple[kept, , drop = FALSE])))
  pairs <- pairs[order(pairs$paper, pairs$code, method = "radix"), , drop = FALSE]
  list(members = members, group = occurrence_group, paper = occurrence_paper, next_paper = pairs$paper,
       next_code = pairs$code)
}

# One row per group of one level: its papers, those of exactly the group, its overlap with its rarest member, its
# years and its members.
.hy_group_table <- function(found, k, size, when, has_year, degree, names) {
  groups <- nrow(found$members)
  papers <- tabulate(found$group, nbins = groups)
  alone <- tabulate(found$group[size[found$paper] == k], nbins = groups)
  rarest <- do.call(pmin, lapply(seq_len(k), \(place) degree[found$members[, place]]))
  busiest <- do.call(pmax, lapply(seq_len(k), \(place) degree[found$members[, place]]))
  years <- when[found$paper]
  data.frame(size = rep(k, groups), papers = papers, alone = alone, with_others = papers - alone,
             overlap = papers / rarest, cohesion = papers / busiest,
             first_year = if (has_year) .hy_first_of(years, found$group, groups) else rep(NA_integer_, groups),
             last_year = if (has_year) -.hy_first_of(-years, found$group, groups) else rep(NA_integer_, groups),
             members = do.call(paste, c(lapply(seq_len(k), \(place) names[found$members[, place]]), sep = "; ")),
             stringsAsFactors = FALSE)
}

# One row per size of paper: its papers and their share.
.hy_sizes <- function(size, with_entry) {
  counted <- tabulate(size[with_entry])
  present <- which(counted > 0L)
  data.frame(size = present, papers = counted[present], share = counted[present] / sum(with_entry))
}

# The sizes of each year, and the share of papers of each class of size in each year.
.hy_sizes_by_year <- function(size, year, counted, max_size) {
  years <- sort(unique(year[counted]))
  at <- match(year[counted], years)
  sized <- size[counted]
  papers <- tabulate(at, nbins = length(years))
  medians <- vapply(split(sized, factor(at, levels = seq_along(years))), stats::median, numeric(1), USE.NAMES = FALSE)
  table <- data.frame(year = years, papers = papers, mean_size = .bb_sum_by(sized, at, length(years)) / papers,
                      median_size = medians,
                      share_single = tabulate(at[sized == 1L], nbins = length(years)) / papers,
                      share_above = tabulate(at[sized > max_size], nbins = length(years)) / papers)
  # Classes of size: 1, 2, 3, 4-5, 6-10, 11 to max_size, and over max_size.
  tops <- c(c(1, 2, 3, 5, 10)[c(1, 2, 3, 5, 10) < max_size], max_size)
  lows <- c(1, utils::head(tops, -1L) + 1)
  labels <- ifelse(lows == tops, format(lows, trim = TRUE),
                   ifelse(is.finite(tops), sprintf("%s-%s", format(lows, trim = TRUE), format(tops, trim = TRUE)),
                          sprintf("%s or more", format(lows, trim = TRUE))))
  if (is.finite(max_size)) {
    tops <- c(tops, Inf)
    labels <- c(labels, sprintf("over %s", format(max_size, trim = TRUE)))
  }
  class <- findInterval(sized, c(0, tops), left.open = TRUE)
  cell <- (at - 1L) * length(labels) + class
  counts <- tabulate(cell, nbins = length(years) * length(labels))
  classes <- data.frame(year = rep(years, each = length(labels)),
                        class = factor(rep(labels, times = length(years)), levels = labels),
                        papers = counts, share = counts / rep(papers, each = length(labels)))
  list(table = table, classes = classes)
}

# Every pair of entries within each paper of `blocks` (the papers of each size, named by it): `i` and `j`, the
# positions of the two entries in `paper` and `code`, the first one first.
.hy_pairs <- function(blocks, start) {
  made <- lapply(names(blocks), \(s) {
    s <- as.integer(s)
    places <- .hy_pair_places(s)
    at <- .hy_positions(start, blocks[[as.character(s)]], s)
    list(i = as.vector(at[, places$a]), j = as.vector(at[, places$b]))
  })
  list(i = unlist(lapply(made, `[[`, "i"), use.names = FALSE) %||% integer(),
       j = unlist(lapply(made, `[[`, "j"), use.names = FALSE) %||% integer())
}

# The papers of each size of `blocks` grouped by their entries: one number per paper (NA for a paper not in a
# block) that two papers share when their entries are the same. Each size is sorted by its columns, so that equal
# rows are neighbours; the numbers of each size follow those of the size before.
.hy_sets <- function(blocks, start, code) {
  id <- rep(NA_integer_, length(start))
  if (length(blocks) == 0L) return(id)
  grouped <- lapply(names(blocks), \(s) {
    s <- as.integer(s)
    papers <- blocks[[as.character(s)]]
    members <- matrix(code[.hy_positions(start, papers, s)], ncol = s)
    ordered <- do.call(order, c(lapply(seq_len(s), \(k) members[, k]), list(method = "radix")))
    rows <- length(papers)
    differs <- if (rows > 1L) rowSums(members[ordered[-1L], , drop = FALSE] != members[ordered[-rows], , drop = FALSE]) > 0L
    list(papers = papers[ordered], group = cumsum(c(TRUE, differs)))
  })
  offsets <- utils::head(cumsum(c(0L, vapply(grouped, \(one) max(one$group), integer(1)))), -1L)
  id[unlist(lapply(grouped, `[[`, "papers"), use.names = FALSE)] <-
    unlist(Map(\(one, offset) one$group + offset, grouped, offsets), use.names = FALSE)
  id
}

# The repeat and the freshness of the teams of each year, over the papers of 2 to max_size entries with a year.
.hy_repetition <- function(size, when, dated, paired, pairs, pair_paper, earlier, sets, paper, positions) {
  n_papers <- length(size)
  # Exact repeat: the entries of an earlier paper, the earliest of its set being of an earlier year.
  first_of_set <- .hy_first_of(when, sets, max(c(0L, sets), na.rm = TRUE))
  repeats <- !is.na(sets) & dated & when > first_of_set[sets]
  # Link freshness: the pairs of the paper never on a paper of an earlier year.
  pairs_of <- size * (size - 1) / 2
  fresh_links <- tabulate(pair_paper[which(!earlier)], nbins = n_papers) / pairs_of
  # Node freshness: the entries of the paper with no pair of it on a paper of an earlier year.
  old <- logical(positions)
  old[c(pairs$i[which(earlier)], pairs$j[which(earlier)])] <- TRUE
  fresh_nodes <- 1 - tabulate(paper[old], nbins = n_papers) / size
  counted <- paired[dated[paired]]
  years <- sort(unique(when[counted]))
  at <- match(when[counted], years)
  papers <- tabulate(at, nbins = length(years))
  data.frame(year = years, papers = papers,
             share_repeat = tabulate(at[repeats[counted]], nbins = length(years)) / papers,
             node_freshness = .bb_sum_by(fresh_nodes[counted], at, length(years)) / papers,
             link_freshness = .bb_sum_by(fresh_links[counted], at, length(years)) / papers)
}

# Whether each paper of 2 to max_size entries encapsulates a paper of an earlier or the same year: holds all the
# entries of a smaller paper. A paper of one entry is found by its entry, one of two by its pair; a larger one
# through the rarest of its pairs: the papers that hold that pair are the only ones that can hold the whole paper,
# and each is checked.
.hy_encapsulating <- function(entries, start, when, dated, max_size, sets, pairs, pair_paper, sorted, run, new_pair) {
  paper <- entries$paper
  code <- entries$code
  size <- entries$size
  n_entries <- length(entries$names)
  target <- size >= 2L & size <= max_size & dated
  # Papers of one entry: the first year of each entry alone.
  alone <- size[paper] == 1L & dated[paper]
  first_alone <- .hy_first_of(when[paper[alone]], code[alone], n_entries)
  held <- target[paper] & !is.na(first_alone[code]) & first_alone[code] <= when[paper]
  found <- tabulate(paper[held], nbins = length(size)) > 0L
  if (length(sorted) == 0L) return(found)
  # Papers of two entries: a larger paper holds one when it holds its pair, and each pair is one run of the sorted
  # pairs, with the first year of a paper of that pair alone.
  sorted_paper <- pair_paper[sorted]
  two <- size[sorted_paper] == 2L & dated[sorted_paper]
  first_two <- .hy_first_of(when[sorted_paper][two], run[two], max(run))
  later <- size[sorted_paper] > 2L & target[sorted_paper] & !is.na(first_two[run]) & first_two[run] <= when[sorted_paper]
  found[sorted_paper[later]] <- TRUE
  # Papers of 3 to max_size - 1 entries: one of each set, the earliest, with the year of the set.
  smaller <- which(!is.na(sets) & dated & size >= 3L & size < max_size)
  if (length(smaller) == 0L) return(found)
  set_year <- .hy_first_of(when, sets, max(sets, na.rm = TRUE))
  earliest <- smaller[when[smaller] == set_year[sets[smaller]]]
  earliest <- earliest[!duplicated(sets[earliest])]
  # The rarest pair of each: the run of the pair with the fewest papers.
  run_length <- tabulate(run)
  occurrence_run <- integer(length(sorted))
  occurrence_run[sorted] <- run
  of_earliest <- which(pair_paper %in% earliest)
  ranked <- of_earliest[order(pair_paper[of_earliest], run_length[occurrence_run[of_earliest]], method = "radix")]
  chosen <- ranked[!duplicated(pair_paper[ranked])]
  source <- pair_paper[chosen]
  chosen_run <- occurrence_run[chosen]
  # The papers that hold that pair: the rows of its run, in the sorted order.
  run_start <- which(new_pair)
  reach <- run_length[chosen_run]
  rows <- rep.int(run_start[chosen_run], reach) + sequence(reach) - 1L
  candidate <- pair_paper[sorted[rows]]
  source <- rep.int(source, reach)
  keep <- size[candidate] > size[source] & target[candidate] & when[candidate] >= when[source] & !found[candidate]
  candidate <- candidate[keep]
  source <- source[keep]
  if (length(candidate) == 0L) return(found)
  # Each entry of the source looked for among the entries of the candidate, by a key that grows with paper and
  # code as the entries are sorted. Keys are whole numbers below 2^53, exact in a double.
  width <- size[source]
  asked <- rep.int(seq_along(candidate), width)
  member <- code[rep.int(start[source], width) + sequence(width) - 1L]
  key <- (as.numeric(candidate[asked]) - 1) * n_entries + member
  known <- (as.numeric(paper) - 1) * n_entries + code
  place <- findInterval(key, known)
  present <- place > 0L & known[pmax(place, 1L)] == key
  whole <- tabulate(asked[present], nbins = length(candidate)) == width
  found[candidate[whole]] <- TRUE
  found
}

# One row per size: the papers with a year, those that encapsulate another, and their share.
.hy_encapsulation_table <- function(size, encapsulating) {
  if (length(size) == 0L) return(data.frame(size = integer(), papers = integer(), encapsulating = integer(), share = numeric()))
  sizes <- sort(unique(size))
  at <- match(size, sizes)
  papers <- tabulate(at, nbins = length(sizes))
  held <- tabulate(at[encapsulating], nbins = length(sizes))
  data.frame(size = sizes, papers = papers, encapsulating = held, share = held / papers)
}

# The triangles of the network of pairs (`edges`, sorted by i then j, i < j). Each pair points from the entry of
# lower degree to the one of higher degree (by code among equals); a triangle is then found once, at its entry of
# lowest rank, as two of the pairs that leave it whose ends are themselves a pair.
.hy_triangles <- function(edges, degree, n_entries) {
  if (length(edges$i) < 3L) return(0)
  rank <- integer(n_entries)
  rank[order(degree, seq_len(n_entries), method = "radix")] <- seq_len(n_entries)
  low <- ifelse(rank[edges$i] < rank[edges$j], edges$i, edges$j)
  high <- ifelse(rank[edges$i] < rank[edges$j], edges$j, edges$i)
  ordered <- order(low, high, method = "radix")
  low <- low[ordered]
  high <- high[ordered]
  out <- tabulate(low, nbins = n_entries)
  start <- cumsum(out) - out + 1L
  # Keys of the pairs, whole numbers below 2^53 and sorted as the edges are: exact in a double.
  key <- (as.numeric(edges$i) - 1) * n_entries + edges$j
  hubs <- which(out >= 2L)
  by_out <- split(hubs, out[hubs])
  counted <- vapply(names(by_out), \(d) {
    d <- as.integer(d)
    places <- .hy_pair_places(d)
    sources <- by_out[[as.character(d)]]
    pair_chunks <- .hy_chunks(length(places$a), 1)
    sum(vapply(pair_chunks, \(columns) {
      row_chunks <- .hy_chunks(length(sources), length(columns))
      sum(vapply(row_chunks, \(rows) {
        ends <- matrix(high[.hy_positions(start, sources[rows], d)], ncol = d)
        x <- as.vector(ends[, places$a[columns], drop = FALSE])
        y <- as.vector(ends[, places$b[columns], drop = FALSE])
        wanted <- (as.numeric(pmin(x, y)) - 1) * n_entries + pmax(x, y)
        place <- findInterval(wanted, key)
        as.numeric(sum(place > 0L & key[pmax(place, 1L)] == wanted))
      }, numeric(1)))
    }, numeric(1)))
  }, numeric(1))
  sum(counted)
}

# The closed triangles: the distinct triples of entries that one paper of 3 to max_size entries holds. A triple is
# keyed by the number of its first pair among the edges and its third entry.
.hy_closed_triangles <- function(blocks, start, code, edges, n_entries) {
  wide <- names(blocks)[as.integer(names(blocks)) >= 3L]
  if (length(wide) == 0L) return(0)
  pair_key <- (as.numeric(edges$i) - 1) * n_entries + edges$j
  keys <- unlist(lapply(wide, \(s) {
    s <- as.integer(s)
    triples <- utils::combn(s, 3L)
    papers <- blocks[[as.character(s)]]
    lapply(.hy_chunks(length(papers), ncol(triples)), \(rows) {
      members <- matrix(code[.hy_positions(start, papers[rows], s)], ncol = s)
      x <- as.vector(members[, triples[1L, ], drop = FALSE])
      y <- as.vector(members[, triples[2L, ], drop = FALSE])
      z <- as.vector(members[, triples[3L, ], drop = FALSE])
      pair <- findInterval((as.numeric(x) - 1) * n_entries + y, pair_key)
      (as.numeric(pair) - 1) * n_entries + z
    })
  }), use.names = FALSE)
  as.numeric(length(unique(keys)))
}

# The communities of the entries, with hypergraphs::hg_communities(), and a summary of each.
.hy_communities <- function(entries, ids, runs, seed) {
  graph <- .hy_hypergraph(entries, ids)
  fit <- hypergraphs::hg_communities(graph, n_runs = runs, seeds = seed + seq_len(runs) - 1L)
  medoid <- hypergraphs::hg_get(fit)
  found <- as.character(medoid$community[match(entries$names, medoid$node)])
  # Communities numbered by size, the largest first; among equals by their first entry.
  members <- tabulate(match(found, unique(found)))
  first_entry <- entries$names[!duplicated(found)]
  labels <- unique(found)[order(-members, first_entry, method = "radix")]
  community <- match(found, labels)
  count <- length(labels)
  # The communities of each paper, each once.
  held <- community[entries$code]
  once <- !duplicated((as.numeric(entries$paper) - 1) * count + held)
  spread <- tabulate(entries$paper[once], nbins = entries$papers)
  within <- once & spread[entries$paper] == 1L
  list(communities = data.frame(name = entries$names, community = community, stringsAsFactors = FALSE),
       summary = data.frame(community = seq_len(count), size = tabulate(community, nbins = count),
                            papers = tabulate(held[once], nbins = count), papers_within = tabulate(held[within], nbins = count)))
}

# ---- figures ------------------------------------------------------------------------------------------------

# The figures of a hypergraph: the sizes of the papers by year (the default), the repetition and freshness of
# teams by year, and the entries in most papers.
.bb_plot_hypergraph <- function(table, about, type = "sizes") {
  if (!(is.character(type) && length(type) == 1L && type %in% c("sizes", "repetition", "nodes"))) {
    .bad_input("`type` must be \"sizes\", \"repetition\", \"nodes\" or \"clusters\" for a result of network_hypergraph()")
  }
  switch(type, sizes = .hy_plot_sizes(table, about), repetition = .hy_plot_repetition(about),
         nodes = .hy_plot_nodes(about))
}

.hy_plot_sizes <- function(table, about) {
  classes <- about$tables$size_classes
  if (is.null(classes)) {
    # Without years: the papers of each size.
    return(ggplot2::ggplot(table, ggplot2::aes(x = .data$size, y = .data$papers)) +
             ggplot2::geom_col(fill = .bb_palette[1L], width = 0.8) +
             ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
             ggplot2::scale_y_continuous(labels = \(v) format(v, big.mark = ",")) +
             ggplot2::labs(title = about$title, x = sprintf("Entries per paper (%s)", gsub("_", " ", about$what)),
                           y = "Papers") +
             .bb_theme())
  }
  kinds <- levels(classes$class)
  marks <- c(16, 17, 15, 18, 3, 4, 8)[seq_along(kinds)]
  ggplot2::ggplot(classes, ggplot2::aes(x = .data$year, y = 100 * .data$share, colour = .data$class,
                                        shape = .data$class, linetype = .data$class)) +
    ggplot2::geom_line(linewidth = .bb_lw(0.7)) +
    ggplot2::geom_point(size = .bb_lw(1.8)) +
    ggplot2::scale_colour_manual(values = stats::setNames(.bb_palette[seq_along(kinds)], kinds)) +
    ggplot2::scale_shape_manual(values = stats::setNames(marks, kinds)) +
    .bb_year_axis(n = 5L) +
    ggplot2::scale_y_continuous(limits = c(0, 100), labels = \(v) paste0(v, "%")) +
    ggplot2::labs(title = about$title, x = NULL, y = sprintf("Papers by number of %s", gsub("_", " ", about$what))) +
    .bb_theme() + .bb_legend_top()
}

.hy_plot_repetition <- function(about) {
  yearly <- about$tables$repetition
  if (is.null(yearly)) .bad_input("the repetition of teams needs the year of the papers (`PY`)")
  series <- c(share_repeat = "Exact repeat", node_freshness = "Node freshness", link_freshness = "Link freshness")
  long <- data.frame(year = rep(yearly$year, times = length(series)),
                     series = factor(rep(series, each = nrow(yearly)), levels = series),
                     value = 100 * unlist(yearly[names(series)], use.names = FALSE))
  ggplot2::ggplot(long, ggplot2::aes(x = .data$year, y = .data$value, colour = .data$series, linetype = .data$series,
                                     shape = .data$series)) +
    ggplot2::geom_line(linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(size = .bb_lw(2)) +
    ggplot2::scale_colour_manual(values = stats::setNames(.bb_palette[c(4L, 1L, 3L)], series)) +
    .bb_year_axis(n = 5L) +
    ggplot2::scale_y_continuous(limits = c(0, 100), labels = \(v) paste0(v, "%")) +
    ggplot2::labs(title = about$title, x = NULL, y = sprintf("Papers of 2 or more %s", gsub("_", " ", about$what))) +
    .bb_theme() + .bb_legend_top()
}

.hy_plot_nodes <- function(about) {
  shown <- .bb_head(about$tables$nodes, about$asked %||% 20)
  shown$label <- factor(.bb_title_case(shown$name), levels = rev(unique(.bb_title_case(shown$name))))
  ggplot2::ggplot(shown, ggplot2::aes(x = .data$papers, y = .data$label)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.75) +
    ggplot2::scale_x_continuous(labels = \(v) format(v, big.mark = ","), expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(title = about$title, x = "Papers", y = NULL) +
    .bb_theme()
}

# What a hypergraph says under its tables: the figures it can be drawn as.
.hy_notes <- function(x) {
  tables <- names(unclass(x))
  sprintf("Figures: plot(x) draws %s; %splot(x, type = \"nodes\") the entries in most papers%s.",
          if ("size_classes" %in% tables) "the papers of each size by year" else "the papers of each size",
          if ("repetition" %in% tables) "plot(x, type = \"repetition\") the repeat and freshness of teams by year; " else "",
          if ("clusters" %in% tables) paste0("; plot(x, type = \"clusters\") the network of ties, by cluster; ",
                                             "plot(x, type = \"hypergraph\") the sets of each cluster as a hypergraph") else "")
}

# The sets of each of the first `n` clusters as a hypergraph of the hypergraphs package: every paper of the cluster is
# a set of its entries in it, the sets are counted within the cluster (hypergraph_membership() with `group`), and
# plot() of the hypergraphs package draws each set as a hull, coloured by its papers, every entry sized by the sets
# that hold it. One figure per cluster.
.hy_plot_cluster_sets <- function(tables, n) {
  .bb_needs_package("hypergraphs", "plot(x, type = \"hypergraph\")", present = .hy_installed())
  if (!"cluster_sets" %in% names(tables)) .bad_input("the result has no clusters: it needs igraph when it is made")
  sets <- tables$cluster_sets
  if (nrow(sets) == 0L) .bad_input("no cluster to draw: lower `min_papers` or `min_degree`")
  shown <- utils::head(sort(unique(sets$cluster)), if (is.null(n)) 20L else n)
  figures <- lapply(shown, \(k) {
    own <- sets[sets$cluster == k, , drop = FALSE]
    # One transaction per paper: each set repeated as many times as its papers.
    members <- strsplit(own$members, "; ", fixed = TRUE)
    times <- rep(seq_len(nrow(own)), own$papers)
    transaction <- rep(seq_along(times), lengths(members)[times])
    long <- data.frame(node = unlist(members[times], use.names = FALSE), paper = transaction,
                       cluster = paste("Cluster", k), stringsAsFactors = FALSE)
    graph <- hypergraphs::hypergraph_membership(long, node = "node", hyperedge = "paper", group = "cluster",
                                                top = Inf, min_size = 2L)
    plot(graph, group = paste("Cluster", k))
  })
  names(figures) <- paste("Cluster", shown)
  if (length(figures) == 1L) figures[[1L]] else structure(figures, class = "scientometrics_figures")
}

# The network of ties drawn by cograph, each cluster in a colour and a shape of its own, as Saqr, Poquet and
# López-Pernas (2022) drew theirs (Fruchterman-Reingold layout, a colour per community).
.hy_network <- function(tables, n = NULL) {
  if (!"ties" %in% names(tables)) .bad_input("the result has no table of ties: it needs igraph when it is made")
  if (nrow(tables$ties) == 0L) .bad_input("no tie to draw: lower `min_papers` or `min_degree`")
  # The ties within and between the `n` largest clusters (20 by default), so that the figure can be read.
  drawn <- utils::head(tables$clusters, if (is.null(n)) 20L else n)
  members <- strsplit(drawn$members, "; ", fixed = TRUE)
  member_cluster <- rep(drawn$cluster, lengths(members))
  member_name <- unlist(members, use.names = FALSE)
  ties <- tables$ties[tables$ties$from %in% member_name & tables$ties$to %in% member_name, , drop = FALSE]
  made <- bibnets::to_cograph(ties[c("from", "to", "weight")], directed = FALSE)
  cluster <- member_cluster[match(cograph::get_nodes(made)$label, member_name)]
  among <- setdiff(.bb_palette, "#000000")
  forms <- c("circle", "triangle", "square", "diamond", "pentagon")
  made$meta$splot <- list(renderer = "network", defaults = utils::modifyList(.an_style(made, ties, FALSE), list(
    node_fill = among[(cluster - 1L) %% length(among) + 1L], node_shape = forms[(cluster - 1L) %% length(forms) + 1L],
    groups = paste("Cluster", cluster), legend = nrow(drawn) <= 12L, legend_position = "bottomleft", legend_size = 0.6,
    legend_edge_colors = FALSE, layout = "fr")))
  made
}
