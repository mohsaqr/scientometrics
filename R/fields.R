# ---- three fields, and the coupling map ------------------------------------------
#
# Two maps of bibliometrix rebuilt in the grammar of this package: the
# three-field plot (threeFieldsPlot()), which follows the top entries of three
# fields through the papers they share, and the coupling map (couplingMap()),
# which places the clusters of a bibliographic coupling network by centrality
# and impact.

# The fields a three-field plot can follow: those of keyword_descriptives(), and the
# cited references, read as keyword_descriptives() reads them (bibliometrix's tableTag()).
.ff_fields <- c(names(.bb_fields), "references")

# The field as keyword_descriptives() and keyword_cooccurrence() take it: `what` and `column`.
.ff_field <- function(field) {
  if (identical(field, "references")) list(what = "keywords", column = "CR") else list(what = field, column = NULL)
}

#' Follow the top entries of three fields through the papers they share
#'
#' @description
#' `three_fields()` follows the most frequent entries of three fields
#' through the papers they share: which keywords each leading author writes
#' about, and in which sources those keywords are published. A link joins
#' an entry of the left field to an entry of the middle field, or an entry
#' of the middle field to one of the right field, and its weight is the
#' number of papers that carry both. `plot()` draws it as the Sankey diagram
#' of bibliometrix's `threeFieldsPlot()`.
#'
#' @details
#' The entries of each field are ranked as [keyword_descriptives()] ranks them, and
#' the first `n_left`, `n_middle` and `n_right` are followed. The links are
#' counted by [keyword_cooccurrence()]: the weight of the link of entries a and b is
#' the number of papers that carry both, a paper counted once for a pair
#' even when it writes one of them twice. The left field is linked only to
#' the middle one and the middle only to the right one; the left and the
#' right fields are not linked to each other. When every entry of two
#' neighbouring fields is followed, the weights of their links add up to
#' the sum over the papers of the product of their numbers of distinct
#' entries in the two fields.
#'
#' `"references"` are the cited references as they are written (`CR`), read
#' as [keyword_descriptives()] reads them: white space, full stops and commas made one
#' space. Two papers cite the same work only when the two strings are then
#' the same; [reference_clean()] merges the variants of a reference first.
#' `"countries"` is the country of the corresponding author (`AU1_CO`), as
#' in [keyword_descriptives()].
#'
#' What differs from bibliometrix, on purpose: bibliometrix counts a keyword
#' (or an author, a source) written twice on a paper twice in a link, and
#' this function counts the paper once; bibliometrix reads the fields by
#' its own `cocMatrix()` (a value cut at its third comma, white space only
#' trimmed), and this function as [keyword_descriptives()] does (papers with a
#' repeated `SR` counted once in the keyword fields). bibliometrix also pairs
#' the wrong entries when two neighbouring fields follow different numbers of
#' entries (its `meltx()` reads the columns by the row numbers), which this
#' function does not.
#'
#' An entry that shares no paper with the field next to it is in the table
#' `entries` with `linked = FALSE` and is not drawn; a message counts them.
#'
#' @inheritParams keyword_descriptives
#' @param left,middle,right The three fields, one string each:
#'   `"authors"`, `"keywords"`, `"keywords_plus"`, `"sources"`,
#'   `"countries"`, `"institutions"`, `"document_types"` or
#'   `"references"`. Default authors, keywords and sources. The middle field
#'   must differ from the other two; the left and the right may be the same.
#' @param n_left,n_middle,n_right How many entries of each field are
#'   followed, the most frequent first: whole numbers of 1 or more. Default
#'   20 each, as in bibliometrix.
#'
#' @return A `scientometrics_result` with two tables. `get_results(x,
#'   "flows")` (also `as.data.frame(x)`), one row per pair of entries that
#'   share at least one paper: `from_field`, `from`, `to_field`, `to` and
#'   `papers` (the papers with both); the links of the left field to the
#'   middle come first, then those of the middle to the right, each most
#'   papers first. `get_results(x, "entries")`, one row per entry followed:
#'   `field`, `rank` (within its field), `name`, `papers` (its appearances,
#'   as [keyword_descriptives()] counts them) and `linked` (whether it shares a paper
#'   with the field next to it). Raises `scientometrics_bad_input` for a bad
#'   `data`, field, number of entries, `sep` or `span`, a missing column, a
#'   middle field equal to one of the others, and data in which no paper
#'   carries entries of two neighbouring fields. Drawing the figure raises
#'   `scientometrics_missing_package` without ggalluvial.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S", "CHO M;KIM J"),
#'   DE = c("CHATBOTS;FEEDBACK", "CHATBOTS", "FEEDBACK;TUTORING", "TUTORING"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL B"),
#'   PY = c(2020, 2021, 2021, 2022)
#' )
#' fields <- three_fields(papers)
#' fields
#' get_results(fields, "entries")
#' three_fields(papers, left = "keywords", middle = "authors", right = "sources", n_middle = 2)
#' @seealso [keyword_cooccurrence()] and [keyword_descriptives()], which count the links and
#'   the entries; [network_coupling()]; [get_results()].
#' @export
three_fields <- function(data, left = "authors", middle = "keywords", right = "sources", n_left = 20, n_middle = 20,
                         n_right = 20, sep = ";", span = NULL, remove = NULL) {
  sides <- list(left = left, middle = middle, right = right)
  valid <- \(field) is.character(field) && length(field) == 1L && field %in% .ff_fields
  Map(\(field, side) if (!valid(field)) {
    .bad_input(sprintf("`%s` must be one of %s", side, paste(dQuote(.ff_fields, FALSE), collapse = ", ")))
  }, sides, names(sides))
  if (identical(middle, left) || identical(middle, right)) {
    .bad_input("`middle` must differ from `left` and `right`: a field is not linked to itself")
  }
  sizes <- list(n_left = n_left, n_middle = n_middle, n_right = n_right)
  Map(.bb_whole, sizes, names(sizes))
  fields <- unlist(sides)
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  .bb_one_string(sep, "sep")
  read <- lapply(fields, .ff_field)
  # Each field ranked once, as keyword_descriptives() ranks it; what `remove` leaves out is said here, once per field.
  ranked <- Map(\(field, how, n) {
    counted <- .bb_table(data, how$what, how$column, sep, remove, "three_fields", only_found = TRUE)
    kept <- min(n, length(counted$name))
    data.frame(field = rep(field, kept), rank = seq_len(kept), name = counted$name[seq_len(kept)],
               papers = counted$papers[seq_len(kept)], stringsAsFactors = FALSE)
  }, fields, read, sizes)
  quiet <- .bb_remove_quiet(remove)
  # The links of two neighbouring fields are those keyword_cooccurrence() counts.
  linked <- \(from, to, n_from, n_to) {
    pairs <- as.data.frame(.cooccurrence(data, what = read[[from]]$what, by = read[[to]]$what, n = n_from,
                                        column = read[[from]]$column, by_column = read[[to]]$column, sep = sep,
                                        remove = quiet, by_n = n_to))
    data.frame(from_field = rep(fields[[from]], nrow(pairs)), from = pairs$name, to_field = rep(fields[[to]], nrow(pairs)),
               to = pairs$by, papers = pairs$papers, stringsAsFactors = FALSE)
  }
  flows <- rbind(linked("left", "middle", n_left, n_middle), linked("middle", "right", n_middle, n_right))
  if (nrow(flows) == 0L) .bad_input("no paper carries entries of two neighbouring fields: there is no link")
  entries <- do.call(rbind, unname(ranked))
  # An entry is drawn when it is an end of a link: left and right entries on their one side, middle ones on either.
  ends <- \(side) {
    if (side == "middle") c(flows$to[flows$to_field == middle], flows$from[flows$from_field == middle])
    else if (side == "left") flows$from[flows$from_field == left & flows$to_field == middle]
    else flows$to[flows$to_field == right & flows$from_field == middle]
  }
  entries$linked <- unlist(Map(\(side, table) table$name %in% ends(side), names(fields), ranked), use.names = FALSE)
  if (any(!entries$linked)) {
    message(sprintf("three_fields: %d of %d entries share no paper with the field next to them and are not drawn",
                    sum(!entries$linked), nrow(entries)))
  }
  rownames(entries) <- NULL
  label <- \(field) gsub("_", " ", field, fixed = TRUE)
  .bb_result(flows, "flows", middle,
             sprintf("Three fields: %s, %s and %s", label(left), label(middle), label(right)),
             list(fields = unname(fields), tables = list(entries = entries)))
}

# The flows of a three-field result: an alluvium per link, from one axis to the
# next, and the entries as the strata of each axis, named beside them.
.bb_plot_flows <- function(table, about) {
  .bb_needs_package("ggalluvial", "a three-field plot")
  fields <- about$fields
  # Which axis a link leaves from: the left (1) or the middle (2). The plot may have put the names in title case.
  step <- ifelse(tolower(table$from_field) == tolower(fields[2L]), 2L, 1L)
  link <- seq_len(nrow(table))
  # One key per field and entry, so an entry of two fields is two strata; ranked as in its field.
  key <- \(axis, name) paste(axis, name, sep = "\r")
  lodes <- data.frame(axis = c(step, step + 1L), key = c(key(step, table$from), key(step + 1L, table$to)),
                      link = c(link, link), papers = c(table$papers, table$papers),
                      leaves = factor(c(step, step), levels = 1:2, labels = c("left", "middle")),
                      stringsAsFactors = FALSE)
  # Strata from the top down by their papers in the figure, the largest first.
  weight <- tapply(lodes$papers, lodes$key, sum)
  ordered <- names(weight)[order(as.integer(sub("\r.*$", "", names(weight))), -weight, names(weight), method = "radix")]
  lodes$key <- factor(lodes$key, levels = ordered)
  lodes$axis <- factor(lodes$axis, levels = 1:3, labels = .bb_sentence(gsub("_", " ", fields, fixed = TRUE)))
  # A stratum is named only when it is at least one line of text tall (a 28th of the tallest axis),
  # so that no two names overlap; every entry is in the table. The tallest axis is the middle one.
  tallest <- max(tapply(lodes$papers, lodes$axis, sum))
  name_of <- \(stratum, ymin, ymax) {
    ifelse(ymax - ymin >= tallest / 28, .bb_short(sub("^[^\r]*\r", "", as.character(stratum)), 24L), "")
  }
  # Names stand outside the outer axes, to their left and their right, and on the middle one.
  named <- \(axis, nudge, hjust) {
    ggplot2::geom_text(data = \(lodes) lodes[as.integer(lodes$axis) == axis, , drop = FALSE], stat = ggalluvial::StatStratum,
                       ggplot2::aes(label = ggplot2::after_stat(name_of(.data$stratum, .data$ymin, .data$ymax))),
                       nudge_x = nudge, hjust = hjust, size = 2.4)
  }
  ggplot2::ggplot(lodes, ggplot2::aes(x = .data$axis, stratum = .data$key, alluvium = .data$link, y = .data$papers)) +
    ggalluvial::geom_flow(ggplot2::aes(fill = .data$leaves), alpha = 0.35, width = 0.12) +
    ggalluvial::geom_stratum(fill = "#F2F2F2", colour = "#4D4D4D", linewidth = .bb_lw(0.3), width = 0.12) +
    named(1L, -0.08, 1) + named(2L, 0, 0.5) + named(3L, 0.08, 0) +
    ggplot2::scale_fill_manual(values = c(left = .bb_palette[1L], middle = .bb_palette[2L]), guide = "none") +
    ggplot2::scale_x_discrete(position = "top", expand = ggplot2::expansion(add = c(1.25, 1.25))) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), axis.text.y = ggplot2::element_blank(),
                   axis.text.x.top = ggplot2::element_text(face = "bold"))
}

# ---- the coupling map --------------------------------------------------------------

.ff_algorithms <- c("walktrap", "louvain", "leiden", "fast_greedy", "leading_eigen", "infomap", "edge_betweenness")
# The algorithms whose result depends on the random numbers: run from several seeds.
.ff_random <- c("louvain", "leiden", "leading_eigen", "infomap")

# `code` run with the random numbers started at `seed`; the caller's random state is put back after.
.ff_seeded <- function(seed, code) {
  global <- globalenv()
  had <- exists(".Random.seed", envir = global, inherits = FALSE)
  saved <- if (had) get(".Random.seed", envir = global, inherits = FALSE)
  on.exit({
    if (had) assign(".Random.seed", saved, envir = global)
    else if (exists(".Random.seed", envir = global, inherits = FALSE)) rm(".Random.seed", envir = global)
  }, add = TRUE)
  set.seed(seed)
  code
}

# The communities of `graph` by one algorithm of igraph, as bibliometrix's networkPlot() calls it.
.ff_communities <- function(graph, cluster, resolution) {
  switch(cluster,
         walktrap = igraph::cluster_walktrap(graph),
         louvain = igraph::cluster_louvain(graph, resolution = resolution %||% 1),
         leiden = igraph::cluster_leiden(graph, objective_function = "modularity", n_iterations = 3,
                                         resolution = resolution %||% 0.75),
         fast_greedy = igraph::cluster_fast_greedy(graph),
         leading_eigen = igraph::cluster_leading_eigen(graph),
         infomap = igraph::cluster_infomap(graph),
         edge_betweenness = igraph::cluster_edge_betweenness(graph))
}

# The citations of each paper over the mean of the papers of its year in the
# data, as bibliometrix's normalizeCitationScore() divides them; NA for a paper
# without a year or a count, or of a year whose papers are all uncited.
.ff_normalized <- function(year, citations) {
  known <- !is.na(year) & !is.na(citations)
  year_mean <- stats::ave(ifelse(known, citations, 0), ifelse(known, year, -Inf), FUN = mean)
  ifelse(known & year_mean > 0, citations / year_mean, NA_real_)
}

#' Cluster coupled documents and place the clusters by centrality and impact
#'
#' @description
#' `network_coupling()` groups the documents (or the authors, or the sources)
#' that cite the same references, and places each group on a map by how
#' central it is in the coupling network and by how much it is cited. It
#' answers which bodies of work a field holds, and which of them are both
#' central and cited. It is bibliometrix's `couplingMap()` (Aria, Misuraca & Spano, 2020) on a network built by
#' bibnets.
#'
#' @details
#' Two documents are coupled when they cite the same reference (Kessler,
#' 1963); the weight of their link is the number of references they share.
#' The network is built by bibnets (`document_network()`, `author_network()`
#' or `source_network()`, with `type = "coupling"`), with its arguments
#' `counting`, `similarity`, `threshold` and `min_occur` under their own
#' names. Scopus writes a reference as a formatted string, and two papers
#' share a reference only when the two strings are the same: a reference
#' written two ways is two references. [reference_clean()] merges such
#' variants first. Two authors (or sources) are coupled by the number of
#' distinct references their papers share, as bibnets counts it;
#' bibliometrix multiplies the papers of each that cite a reference.
#'
#' The `n` entries with most links are kept (`bibnets::filter_top()`, ties
#' in alphabetical order of the entry; a document is named by its `id`,
#' or without one by its row, so that its ties are in the order of the
#' data), and the entries
#' without a link are left out. The clusters are the communities of the
#' network weighted by `weight` (`cluster`, as in bibliometrix's
#' `networkPlot()`). An algorithm that draws random numbers (louvain,
#' leiden, leading_eigen, infomap) is run `runs` times from the seeds
#' `seed`, `seed + 1`, ..., and the partition with the highest modularity is
#' kept, as bibliometrix does for louvain and leiden; the table `stability`
#' says how far the runs agree. The others run once. bibliometrix also computes a
#' Salton-normalised copy of the network and `community.repulsion`, which
#' only place the nodes of its network drawing; the map does not use them,
#' so they are not arguments here. `similarity = "none"` gives the network
#' bibliometrix clusters.
#'
#' The centrality of a cluster is 100 times the mean PageRank of its
#' members in the weighted network, \eqn{100 \bar{PR}_k}{100 mean(PR)}; as
#' PageRank adds to 1 over the network, the sizes of the clusters times
#' their centralities add to 100. Its impact is the mean normalised
#' citation score of its members: a paper's citations over the mean of the
#' papers of its year in the data, \eqn{c_i / \bar{c}_{y(i)}}{c_i / mean(c of year y(i))}
#' (Waltman, van Eck, van Leeuwen, Visser & van Raan, 2011); for an author
#' or a source, the mean over its papers.
#' bibliometrix leaves the members whose score is below 1 out of the mean
#' (`impact_floor`), and gives a cluster without any an impact of 0.
#' `impact = "global"` divides the citations of the database (`TC`);
#' `"local"` the citations from the other papers of the data, found by
#' `bibnets::local_citations()`, which matches a reference to a paper by
#' its identifier (`id`): it suits data whose references are identifiers
#' (OpenAlex) and finds nothing in the formatted strings of Scopus. A paper
#' with no local citation counts as cited once (bibliometrix's rule). The
#' map places the clusters by the ranks of their centrality and impact,
#' with dashed lines at the mean ranks, as bibliometrix does.
#'
#' A cluster is labelled by the `n_labels` keywords that most of its papers
#' carry (ties in alphabetical order), or, with `label_field = NULL`, by
#' its member of highest impact. Clusters with fewer than
#' `floor(minfreq * papers / 1000)` members are in the table with
#' `shown = FALSE` and are not drawn; their ranks are among all clusters,
#' as in bibliometrix.
#'
#' What differs from bibliometrix, on purpose: bibliometrix leaves out of a
#' Scopus coupling network every document whose label does not start with
#' a letter A to Z (a name beginning with an accented letter, a digit or
#' a quote); it finds an author's papers
#' with `regexpr()`, so `LI J` also takes the papers of `LI JX`; it labels
#' a cluster by a relevance rounded to one decimal, which can reorder two
#' keywords of equal or nearly equal frequency; it reads the keywords of a
#' source cluster from one paper of each source; and it gives a paper
#' without a year a score among the other papers without one, where this
#' function gives it none.
#'
#' @inheritParams keyword_descriptives
#' @param analysis What is coupled: `"documents"` (default), `"authors"` or
#'   `"sources"`. Authors need `AU`, sources `SO`.
#' @param field What two documents share: `"references"` (default),
#'   `"keywords"` or `"keywords_plus"`. Authors and sources are coupled by
#'   references only.
#' @param n How many entries of the network are kept, those with most links
#'   first: a whole number of 1 or more. Default 500, as in bibliometrix.
#' @param minfreq The smallest cluster drawn, in members per thousand
#'   papers of `data`, as bibliometrix's `minfreq`: one number, 0 or more.
#'   Default 5. 0 draws every cluster.
#' @param impact `"global"` (default: the citations `TC`) or `"local"` (the
#'   citations from the other papers of the data).
#' @param impact_floor Members whose normalised citation score is below it
#'   are left out of the impact of their cluster. Default 1, as in
#'   bibliometrix; 0 counts every member.
#' @param cluster The community algorithm of igraph: `"walktrap"`
#'   (default), `"louvain"`, `"leiden"`, `"fast_greedy"`,
#'   `"leading_eigen"`, `"infomap"` or `"edge_betweenness"`.
#' @param resolution The resolution of louvain and leiden, one positive
#'   number. Default `NULL`: bibliometrix's, 1 for louvain and 0.75 for
#'   leiden.
#' @param seed The first seed of the random numbers, a whole number.
#'   Default 123, as in bibliometrix. The random state of the session is put
#'   back after.
#' @param runs How many seeds a random algorithm is run from, a whole number
#'   of 1 or more. Default 10.
#' @param label_field The keywords that label a cluster: `"keywords"`
#'   (default), `"keywords_plus"`, or `NULL` to label it by its member of
#'   highest impact.
#' @param n_labels How many keywords label a cluster, a whole number of 1 or
#'   more. Default 3.
#' @param counting,similarity,threshold,min_occur Arguments of the bibnets
#'   builder, under its names and with its defaults: how a reference
#'   counts, how a link is put in proportion to its two ends, the smallest
#'   weight kept, and the fewest papers a reference is kept with.
#' @param remove Keywords left out of the labels: the search terms of the
#'   study. A character vector, or a data frame or file whose first column
#'   holds them. Default `NULL`: nothing.
#' @param ... Further arguments of the bibnets builder, such as
#'   `deduplicate` or `strip_quotes`.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @param cited The references of the papers, for papers read without them:
#'   the table of [reference_read()] (or [reference_extract()]) read with
#'   `id`, matched to `data` by `id` (see [reference_read()]). The
#'   references of a paper without a year are not in the table. Default
#'   `NULL`: the references are in `data`.
#' @return A `scientometrics_result` with three tables. `plot(x)` draws the
#'   network: 30 entries, those of highest PageRank of each cluster in
#'   proportion to its size, with up to three strongest links of each,
#'   coloured by cluster. `plot(x, type = "map")` places the
#'   clusters by centrality and impact.
#'   `get_results(x, "coupling_clusters")` (also `as.data.frame(x)`), one
#'   row per cluster in the order of their numbers: `cluster`, `label`,
#'   `size` (members), `centrality`, `impact`, `rank_centrality`,
#'   `rank_impact` (their ranks among all clusters, ties averaged) and
#'   `shown` (drawn on the map). `get_results(x, "documents")` (or
#'   `"authors"`, `"sources"`), one row per entry of the network, by
#'   cluster and then most PageRank first: `name` (the paper's `SR`, the
#'   author, the source), `cluster`, `pagerank`, `papers` (of the entry),
#'   `citations` (`TC`, or the local citations; for an author or a source
#'   their mean) and `impact` (the normalised score; `NA` without a year or
#'   a count). `get_results(x, "stability")`, one row per run of the
#'   algorithm: `run`, `seed`, `clusters`, `modularity`, `nmi` and
#'   `adjusted_rand` (the agreement of the run with the kept partition, 1
#'   for the same) and `kept`. The numbers of the clusters follow igraph's
#'   and can change with the order of the rows; when `n` keeps every entry,
#'   the clusters, their members and their measures do not.
#'
#'   Raises `scientometrics_bad_input` for a bad `data`, `n`, `minfreq`,
#'   `impact_floor`, `resolution`, `seed`, `runs`, `label_field`,
#'   `n_labels`, `sep` or `span`, authors or sources coupled by keywords, a
#'   missing column, or a network without links; and
#'   `scientometrics_missing_package` without bibnets or igraph. A value of
#'   `analysis`, `field`, `impact` or `cluster` outside its list is refused
#'   with `scientometrics_bad_input`. An argument bibnets
#'   refuses is refused by bibnets. With `impact = "local"`, warns
#'   `scientometrics_no_local_citations` when no paper is cited by another
#'   of the data.
#'
#' @references
#' Aria, M., Misuraca, M., & Spano, M. (2020). Mapping the evolution of
#' social research and data science on 30 years of Social Indicators
#' Research. *Social Indicators Research*, 149(3), 803-831.
#' \doi{10.1007/s11205-020-02281-3}
#'
#' Kessler, M. M. (1963). Bibliographic coupling between scientific papers.
#' *American Documentation*, 14(1), 10-25. \doi{10.1002/asi.5090140103}
#'
#' Waltman, L., van Eck, N. J., van Leeuwen, T. N., Visser, M. S., & van
#' Raan, A. F. J. (2011). Towards a new crown indicator: Some theoretical
#' considerations. *Journal of Informetrics*, 5(1), 37-47.
#' \doi{10.1016/j.joi.2010.08.001}
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2020, J A", "LEE A, 2021, J A", "PARK S, 2021, J B", "CHO M, 2022, J B",
#'          "HAN Y, 2022, J A", "SEO D, 2023, J B"),
#'   CR = c("R1;R2;R3", "R1;R2;R4", "R2;R3", "R7;R8;R9", "R7;R8", "R8;R9"),
#'   DE = c("CHATBOTS;FEEDBACK", "CHATBOTS", "FEEDBACK", "MOOCS;DROPOUT", "MOOCS", "DROPOUT"),
#'   SO = c("J A", "J A", "J B", "J B", "J A", "J B"),
#'   PY = c(2020, 2021, 2021, 2022, 2022, 2023),
#'   TC = c(10, 4, 2, 8, 1, 3)
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
#'   map <- network_coupling(papers, minfreq = 0)
#'   map
#'   get_results(map, "documents")
#'   get_results(map, "stability")
#'   network_coupling(papers, analysis = "sources", minfreq = 0)
#' }
#' @seealso [three_fields()]; [network_of()] for the coupling network
#'   itself; [reference_clean()] to merge the variants of a reference
#'   first; [get_results()].
#' @export
network_coupling <- function(data, analysis = c("documents", "authors", "sources"),
                         field = c("references", "keywords", "keywords_plus"), n = 500, minfreq = 5,
                         impact = c("global", "local"), impact_floor = 1, cluster = .ff_algorithms, resolution = NULL,
                         seed = 123, runs = 10, label_field = "keywords", n_labels = 3, counting = "full",
                         similarity = "none", threshold = 0, min_occur = 1L, sep = ";", span = NULL, remove = NULL,
                         cited = NULL, ...) {
  analysis <- .bb_arg(analysis)
  field <- .bb_arg(field)
  impact <- .bb_arg(impact)
  cluster <- .bb_arg(cluster)
  if (analysis != "documents" && field != "references") {
    .bad_input("authors and sources are coupled by their references only: `field` must be \"references\"")
  }
  n <- .bb_n(n)
  if (!(is.numeric(minfreq) && length(minfreq) == 1L && !is.na(minfreq) && minfreq >= 0)) {
    .bad_input("`minfreq` must be one number, 0 or more")
  }
  if (!(is.numeric(impact_floor) && length(impact_floor) == 1L && is.finite(impact_floor))) {
    .bad_input("`impact_floor` must be one number")
  }
  if (!is.null(resolution) && !(is.numeric(resolution) && length(resolution) == 1L && is.finite(resolution) &&
                                resolution > 0)) {
    .bad_input("`resolution` must be one positive number, or NULL")
  }
  .bb_whole(seed, "seed", least = -.Machine$integer.max)
  .bb_whole(runs, "runs")
  if (!is.null(label_field) && !(is.character(label_field) && length(label_field) == 1L &&
                                 label_field %in% c("keywords", "keywords_plus"))) {
    .bad_input("`label_field` must be \"keywords\", \"keywords_plus\" or NULL")
  }
  .bb_whole(n_labels, "n_labels")
  .bb_one_string(sep, "sep")
  remove <- .bb_remove_list(remove)
  .bb_needs_package("bibnets", "network_coupling()")
  .bb_needs_package("igraph", "network_coupling()")
  data <- .bb_cited(.bb_check(data), cited, "network_coupling", span)
  shared <- c(references = "CR", keywords = "DE", keywords_plus = "ID")[[field]]
  .bb_needs(data, c(shared, "PY", if (impact == "global") "TC",
                    switch(analysis, authors = "AU", sources = "SO", NULL)))
  # A paper is named in the network by its `id` when the data has one for every paper (local citations are
  # found by it), else by its row, written so that the alphabetical order is the order of the data.
  ids <- if ("id" %in% names(data)) as.character(data$id)
  if (is.null(ids) || anyNA(ids) || anyDuplicated(ids) > 0L) ids <- formatC(seq_len(nrow(data)), width = nchar(nrow(data)), flag = "0")
  data$id <- ids
  # bibnets reads the references of authors and sources from a column `references`.
  if (analysis != "documents") data$references <- data$CR
  grammar <- list(type = "coupling", counting = counting, similarity = similarity, threshold = threshold,
                  min_occur = min_occur, sep = sep, id = "id", ...)
  network <- switch(analysis,
                    documents = do.call(bibnets::document_network, c(list(data, references = shared), grammar)),
                    authors = do.call(bibnets::author_network, c(list(data, authors = "AU", references_sep = sep), grammar)),
                    sources = do.call(bibnets::source_network, c(list(data, journal = "SO", references_sep = sep), grammar)))
  network <- network[network$from != network$to, , drop = FALSE]
  if (nrow(network) == 0L) .bad_input(sprintf("no two %s share a %s: the coupling network has no link", analysis,
                                              sub("s$", "", field)))
  linked <- unique(c(network$from, network$to))
  if (n < length(linked)) {
    network <- bibnets::filter_top(network, n)
    message(sprintf("network_coupling: the %s %s with most links of %s are kept (n = %s)", format(n, big.mark = ","),
                    analysis, format(length(linked), big.mark = ","), format(n, big.mark = ",")))
    if (nrow(network) == 0L) .bad_input(sprintf("the %s kept (n = %s) have no link between them: raise `n`", analysis,
                                                format(n, big.mark = ",")))
  }
  graph <- bibnets::to_igraph(network)
  # The nodes in a fixed order (documents in the order of the data, authors and sources by name), so that
  # nothing depends on the order of the links.
  names_now <- igraph::V(graph)$name
  place <- if (analysis == "documents") match(names_now, ids) else names_now
  graph <- igraph::permute(graph, order(order(place, method = "radix")))
  node <- igraph::V(graph)$name
  of_papers <- switch(analysis, documents = nrow(data),
                      authors = length(unique(toupper(trimws(unlist(strsplit(as.character(data$AU), sep, fixed = TRUE)))))),
                      sources = length(unique(toupper(trimws(data$SO)))))
  if (length(node) < of_papers) {
    message(sprintf("network_coupling: %s of %s %s are in the network; the others share no %s with another or are past `n`",
                    format(length(node), big.mark = ","), format(of_papers, big.mark = ","), analysis,
                    sub("s$", "", field)))
  }
  # The communities, from one seed or several; the partition of highest modularity is kept.
  seeds <- .tm_seeds(seed, if (cluster %in% .ff_random) runs else 1L)
  partitions <- lapply(seeds, \(one) igraph::membership(.ff_seeded(one, .ff_communities(graph, cluster, resolution))))
  modularity <- vapply(partitions, \(groups) igraph::modularity(graph, groups), numeric(1))
  best <- which.max(modularity)
  group <- as.integer(partitions[[best]])
  agree <- \(method) vapply(partitions, \(groups) igraph::compare(groups, group, method = method), numeric(1))
  stability <- data.frame(run = seq_along(seeds), seed = seeds,
                          clusters = vapply(partitions, \(groups) length(unique(groups)), integer(1)),
                          modularity = modularity, nmi = agree("nmi"), adjusted_rand = agree("adjusted.rand"),
                          kept = seq_along(seeds) == best)
  if (length(seeds) > 1L) {
    message(sprintf("network_coupling: %s from %d seeds: %d gave the kept partition; agreement with it (NMI) %.2f to %.2f",
                    cluster, length(seeds), sum(stability$nmi > 1 - 1e-12), min(stability$nmi), max(stability$nmi)))
  }
  # Each paper's normalised citation score, and each entry's papers.
  year <- .bb_number(data$PY)
  citations <- if (impact == "global") .bb_number(data$TC) else {
    local <- bibnets::local_citations(data, references = "CR", sep = sep, id = "id")
    found <- local$lcs[match(ids, local$id)]
    if (!any(found > 0, na.rm = TRUE)) {
      warning(warningCondition(paste("no paper is cited by another paper of the data under its identifier: every local",
                                     "count is 0; Scopus references are formatted strings, so use impact = \"global\""),
                               class = "scientometrics_no_local_citations", call = NULL))
    }
    # bibliometrix counts a paper without a local citation as cited once.
    pmax(found, 1)
  }
  score <- .ff_normalized(year, citations)
  if (anyNA(score)) {
    message(sprintf("network_coupling: %s papers without a year, a citation count or a cited paper in their year have no impact",
                    format(sum(is.na(score)), big.mark = ",")))
  }
  holders <- switch(analysis,
                    documents = list(row = seq_len(nrow(data)), name = ids),
                    authors = {
                      parts <- strsplit(as.character(data$AU), sep, fixed = TRUE)
                      long <- unique(data.frame(row = rep.int(seq_len(nrow(data)), lengths(parts)),
                                                name = toupper(trimws(unlist(parts, use.names = FALSE)))))
                      long[!is.na(long$name) & nzchar(long$name), , drop = FALSE]
                    },
                    sources = list(row = seq_len(nrow(data)), name = toupper(trimws(data$SO))))
  inside <- holders$name %in% node
  papers_of <- split(holders$row[inside], factor(holders$name[inside], levels = node))
  members <- data.frame(name = if (analysis == "documents") {
                          if ("SR" %in% names(data)) as.character(data$SR)[match(node, ids)] else node
                        } else node,
                        cluster = group, pagerank = as.numeric(igraph::page_rank(graph)$vector),
                        papers = lengths(papers_of),
                        citations = vapply(papers_of, \(rows) mean(citations[rows]), numeric(1)),
                        impact = vapply(papers_of, \(rows) {
                          known <- score[rows][!is.na(score[rows])]
                          if (length(known) == 0L) NA_real_ else mean(known)
                        }, numeric(1)), stringsAsFactors = FALSE)
  rownames(members) <- NULL
  # The clusters: their size, centrality and impact, and their ranks among all of them.
  clusters <- sort(unique(group))
  of_cluster <- split(seq_len(nrow(members)), factor(members$cluster, levels = clusters))
  table <- data.frame(cluster = clusters, label = NA_character_, size = lengths(of_cluster),
                      centrality = vapply(of_cluster, \(rows) 100 * mean(members$pagerank[rows]), numeric(1)),
                      impact = vapply(of_cluster, \(rows) {
                        counted <- members$impact[rows]
                        counted <- counted[!is.na(counted) & counted >= impact_floor]
                        if (length(counted) == 0L) 0 else mean(counted)
                      }, numeric(1)), stringsAsFactors = FALSE)
  table$rank_centrality <- rank(table$centrality)
  table$rank_impact <- rank(table$impact)
  smallest <- max(0, floor(minfreq * nrow(data) / 1000))
  table$shown <- table$size >= smallest
  if (any(!table$shown)) {
    message(sprintf("network_coupling: %d of %d clusters have fewer than %s members (minfreq = %s per thousand papers) and are not drawn",
                    sum(!table$shown), nrow(table), format(smallest), format(minfreq)))
  }
  # A cluster's label: the keywords most of its papers carry, or its member of highest impact.
  table$label <- if (is.null(label_field)) {
    vapply(of_cluster, \(rows) {
      ordered <- rows[order(-members$impact[rows], method = "radix")]
      members$name[ordered[1L]]
    }, character(1))
  } else {
    terms <- .bb_table(data, label_field, NULL, sep, remove, "network_coupling")
    # One spelling per keyword over all the papers, so that two clusters write it alike.
    terms$term <- .bb_one_spelling(terms$term)
    vapply(of_cluster, \(rows) {
      cluster_papers <- unique(unlist(papers_of[rows], use.names = FALSE))
      counted <- .bb_count(terms$term[terms$row %in% cluster_papers])
      if (length(counted$name) == 0L) NA_character_ else paste(utils::head(counted$name, n_labels), collapse = "; ")
    }, character(1))
  }
  rownames(table) <- NULL
  drawn <- .ff_drawn(network, node, members)
  members <- members[order(members$cluster, -members$pagerank, members$name, method = "radix"), , drop = FALSE]
  .bb_result(table, "coupling_clusters", analysis,
             sprintf("Coupling map of %s by %s: %d clusters, %s %s", analysis, field, nrow(table),
                     format(nrow(members), big.mark = ","), analysis),
             list(analysis = analysis, drawn = drawn, tables = stats::setNames(list(members, stability), c(analysis, "stability"))))
}

# The part of the coupling network a figure can show: `most` entries, those of highest PageRank of each cluster in
# proportion to its size (Webster's divisors: the k-th of a cluster of s comes at (k - 1/2) / s), and the links
# between them, pruned by bibnets to the three heaviest of each entry. `node` names the entries in the links.
.ff_drawn <- function(network, node, members, most = 30L) {
  ranked <- order(members$cluster, -members$pagerank, members$name, method = "radix")
  cluster <- members$cluster[ranked]
  turn <- (stats::ave(cluster, cluster, FUN = seq_along) - 0.5) / stats::ave(cluster, cluster, FUN = length)
  kept <- utils::head(ranked[order(turn, cluster)], most)
  links <- network[network$from %in% node[kept] & network$to %in% node[kept], , drop = FALSE]
  if (nrow(links) > 0L) links <- bibnets::prune(links, top_n = 3)
  list(nodes = data.frame(id = node[kept], paper = members$name[kept], cluster = members$cluster[kept], stringsAsFactors = FALSE),
       links = links)
}

# The network of the clusters of `table` for plot_network(): their entries of about$drawn, in the style of every
# network, the clusters told by their colours and named in the legend.
.ff_network <- function(table, about) {
  nodes <- about$drawn$nodes
  nodes <- nodes[nodes$cluster %in% table$cluster, , drop = FALSE]
  links <- about$drawn$links
  links <- links[links$from %in% nodes$id & links$to %in% nodes$id, , drop = FALSE]
  if (nrow(links) == 0L) .bad_input("the entries drawn have no link between them")
  made <- bibnets::to_cograph(links, nodes = nodes[c("id", "paper")], directed = FALSE)
  cluster <- nodes$cluster[match(cograph::get_nodes(made)$label, nodes$id)]
  label <- table$label[match(cluster, table$cluster)]
  # A colour and a shape for each cluster.
  order_of <- match(cluster, table$cluster)
  among <- setdiff(.bb_palette, "#000000")
  forms <- c("circle", "triangle", "square", "diamond", "pentagon")
  made$meta$splot <- list(renderer = "network", defaults = utils::modifyList(.an_style(made, links, FALSE), list(
    node_fill = among[(order_of - 1L) %% length(among) + 1L], node_shape = forms[(order_of - 1L) %% length(forms) + 1L],
    groups = ifelse(is.na(label), paste("Cluster", cluster), sprintf("%d: %s", cluster, .bb_short(label, 38L))),
    legend = TRUE, legend_position = "bottomleft", legend_size = 0.6, legend_edge_colors = FALSE,
    layout = "fr")))
  made
}

# The clusters by the ranks of their centrality and impact, sized by their members
# and named beside them; dashed lines at the mean ranks, as in bibliometrix.
.bb_plot_coupling_clusters <- function(table, about, type = "map") {
  if (!identical(type, "map")) .bad_input("`type` must be \"network\" or \"map\" for a result of network_coupling()")
  middle_x <- mean(table$rank_centrality)
  middle_y <- mean(table$rank_impact)
  shown <- table[table$shown, , drop = FALSE]
  if (nrow(shown) == 0L) .bad_input("no cluster is large enough to be drawn; lower `minfreq`")
  shown$text <- gsub("; ", "\n", .bb_short(ifelse(is.na(shown$label), "", shown$label), 90L), fixed = TRUE)
  ggplot2::ggplot(shown, ggplot2::aes(x = .data$rank_centrality, y = .data$rank_impact)) +
    ggplot2::geom_hline(yintercept = middle_y, linetype = "dashed", colour = "#4D4D4D", linewidth = .bb_lw(0.4)) +
    ggplot2::geom_vline(xintercept = middle_x, linetype = "dashed", colour = "#4D4D4D", linewidth = .bb_lw(0.4)) +
    ggplot2::geom_point(ggplot2::aes(size = .data$size), shape = 21, fill = .bb_palette[1L], colour = "#000000",
                        alpha = 0.45, stroke = .bb_lw(0.3)) +
    ggplot2::geom_text(ggplot2::aes(label = .data$text), size = 2.6, lineheight = 0.9, vjust = 0.5) +
    ggplot2::scale_size_area(max_size = .bb_lw(22), name = "Members", breaks = .bb_whole_breaks(3L)) +
    # Room at the sides for a label as wide as a long keyword, written centred on its cluster.
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = 0.25), breaks = NULL) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = 0.15), breaks = NULL) +
    ggplot2::labs(x = "Centrality (rank)", y = "Impact (rank)") +
    .bb_theme() +
    ggplot2::theme(legend.position = "bottom", panel.grid = ggplot2::element_blank(),
                   panel.border = ggplot2::element_rect(fill = NA, colour = "#BFBFBF"))
}
