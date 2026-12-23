# ---- thematic map and thematic evolution ------------------------------------------
#
# The strategic diagram of Callon et al. (1991) as bibliometrix's thematicMap()
# draws it, and its evolution over periods (Cobo et al., 2011). The co-occurrence
# network comes from bibnets, in its own grammar; the clusters from igraph; the
# rest is here. Every choice bibliometrix makes inside the function is an
# argument here, with bibliometrix's value as the default.

.tm_columns <- c(keywords = "DE", keywords_plus = "ID")
.tm_quadrants <- c("motor", "niche", "emerging or declining", "basic")
# Algorithms that give the same partition whatever the seed: run once.
.tm_fixed <- c("walktrap", "fast_greedy", "edge_betweenness", "optimal", "none")

# One row per paper and term of `column`: `paper` (row of the data) and `term`,
# read as bibnets reads it (split at `sep`, trimmed, in capitals, once per paper).
# The attribute `written` counts every writing of a term, a term written twice in
# a paper twice: bibliometrix orders its terms so.
.tm_terms <- function(data, column, sep) {
  parts <- strsplit(as.character(.bb_flat_field(data[[column]], column)), sep, fixed = TRUE)
  paper <- rep.int(seq_len(nrow(data)), lengths(parts))
  term <- toupper(trimws(unlist(parts, use.names = FALSE)))
  term <- .tm_unquoted(term)
  keep <- !is.na(term) & nzchar(term)
  long <- data.frame(paper = paper[keep], term = term[keep], stringsAsFactors = FALSE)
  written <- table(long$term)
  long <- long[.bb_first_of(long$paper, long$term), , drop = FALSE]
  attr(long, "written") <- written
  long
}

# A term without the quotation marks around it. Versions of bibnets differ in which marks they take off, so the
# terms are given to bibnets without any.
.tm_unquoted <- function(term) trimws(gsub("^[\"'\u201c\u201d]+|[\"'\u201c\u201d]+$", "", trimws(term)))

# Synonyms as a table `from`, `to`: a data frame or file with those columns, or
# bibliometrix's form, one string per term: "NEW;OLD 1;OLD 2".
.tm_synonyms_table <- function(synonyms, sep) {
  if (is.character(synonyms) && !(length(synonyms) == 1L && grepl("\\.(csv|xlsx)$", synonyms, ignore.case = TRUE))) {
    parts <- strsplit(synonyms, sep, fixed = TRUE)
    if (any(lengths(parts) < 2L)) .bad_input("each string of `synonyms` must hold a term and at least one synonym")
    table <- data.frame(from = trimws(unlist(lapply(parts, `[`, -1L), use.names = FALSE)),
                        to = rep(trimws(vapply(parts, `[`, character(1), 1L)), lengths(parts) - 1L),
                        stringsAsFactors = FALSE)
    return(.rp_table(table, "from", "to", "merge")$table)
  }
  .rp_table(synonyms, "from", "to", "merge")$table
}

# `column` with each synonym written as its term; a message counts the replacements.
.tm_apply_synonyms <- function(data, column, synonyms, sep, caller) {
  table <- .tm_synonyms_table(synonyms, sep)
  cells <- as.character(data[[column]])
  pieces <- strsplit(cells, sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  value <- trimws(unlist(pieces, use.names = FALSE))
  hit <- match(.rp_key(value), .rp_key(table$from))
  replaced <- !is.na(hit)
  value[replaced] <- table$to[hit[replaced]]
  changed <- unique(paper[replaced])
  if (length(changed) > 0L) {
    joined <- vapply(split(value[paper %in% changed], paper[paper %in% changed]), paste, character(1),
                     collapse = paste0(sep, " "))
    cells[as.integer(names(joined))] <- joined
    data[[column]] <- cells
  }
  message(sprintf("%s: synonyms: %d of %d synonyms found; %s entries written as their term in %s papers", caller,
                  sum(seq_len(nrow(table)) %in% hit), nrow(table), format(sum(replaced), big.mark = ","),
                  format(length(changed), big.mark = ",")))
  data
}

# The partition of `graph` by `cluster`, after the random state is set to `seed`.
.tm_partition <- function(graph, cluster, resolution, seed) {
  if (cluster == "spinglass" && !igraph::is_connected(graph)) {
    .bad_input("`cluster = \"spinglass\"` needs a network in one piece, and this one has several; choose another `cluster`")
  }
  set.seed(seed)
  groups <- switch(cluster,
                   louvain = igraph::cluster_louvain(graph, resolution = resolution %||% 1),
                   leiden = igraph::cluster_leiden(graph, objective_function = "modularity", n_iterations = 3,
                                                   resolution = resolution %||% 0.75),
                   walktrap = igraph::cluster_walktrap(graph),
                   fast_greedy = igraph::cluster_fast_greedy(graph),
                   leading_eigen = igraph::cluster_leading_eigen(graph),
                   infomap = igraph::cluster_infomap(graph),
                   spinglass = igraph::cluster_spinglass(graph),
                   edge_betweenness = igraph::cluster_edge_betweenness(graph, directed = FALSE),
                   optimal = igraph::cluster_optimal(graph),
                   none = NULL)
  if (is.null(groups)) rep(1L, igraph::vcount(graph)) else as.integer(igraph::membership(groups))
}

# The seeds of `runs` runs: seed, seed + 1, ... The offsets start at zero and are added as doubles, so the largest
# integer is a seed like any other (`seed + 1L - 1L` overflowed there); a last seed past the integers is refused
# by class, where set.seed() would stop with an error of its own.
.tm_seeds <- function(seed, runs) {
  seeds <- as.numeric(seed) + (seq_len(runs) - 1)
  if (max(seeds) > .Machine$integer.max) {
    .bad_input(sprintf("`seed` + `runs` - 1 must be at most %s: the last of %s seeds from %s would be %s",
                       format(.Machine$integer.max, big.mark = ","), format(runs, big.mark = ","),
                       format(seed, big.mark = ",", scientific = FALSE),
                       format(max(seeds), big.mark = ",", scientific = FALSE)))
  }
  as.integer(seeds)
}

# The clusters of `graph` from `runs` seeds (seed, seed + 1, ...). For louvain and
# leiden the partition of highest modularity is kept (the first of equals), as
# bibliometrix keeps it; for the others the partition of `seed`. The random state
# of the session is restored on exit.
.tm_cluster <- function(graph, cluster, resolution, runs, seed) {
  seeds <- .tm_seeds(seed, if (cluster %in% .tm_fixed) 1L else runs)
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  old_seed <- if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE)
  on.exit(if (had_seed) assign(".Random.seed", old_seed, envir = globalenv())
          else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv()),
          add = TRUE, after = FALSE)
  partitions <- lapply(seeds, \(one) .tm_partition(graph, cluster, resolution, one))
  modularity <- vapply(partitions, \(groups) igraph::modularity(graph, groups), numeric(1))
  kept <- if (cluster %in% c("louvain", "leiden")) which.max(modularity) else 1L
  agree <- \(method) vapply(partitions, \(groups) igraph::compare(groups, partitions[[kept]], method = method),
                            numeric(1))
  stability <- data.frame(run = seq_along(seeds), seed = seeds,
                          clusters = vapply(partitions, \(groups) length(unique(groups)), integer(1)),
                          modularity = modularity, adjusted_rand = agree("adjusted.rand"), nmi = agree("nmi"),
                          kept = seq_along(seeds) == kept)
  list(membership = partitions[[kept]], partitions = partitions, stability = stability)
}

# How far each cluster of `membership` is found again in the other runs: for each
# run, the best Jaccard index of its words with a cluster of that run; then the mean.
.tm_reproduced <- function(membership, partitions, words) {
  vapply(sort(unique(membership)), \(group) {
    mine <- words[membership == group]
    mean(vapply(partitions, \(other) {
      max(vapply(split(words, other), \(theirs) length(intersect(mine, theirs)) / length(union(mine, theirs)),
                 numeric(1)))
    }, numeric(1)))
  }, numeric(1))
}

# The PageRank of each word: over the whole network ("network"), or within its own theme, on the
# co-occurrence counts among the words of that theme ("cluster"; Aria et al., 2026), so that a word is read
# against the theme it belongs to and not against the field.
.tm_pagerank <- function(graph, counts, group, where) {
  if (identical(where, "network")) {
    return(as.vector(igraph::page_rank(graph, directed = FALSE, damping = 0.85)$vector))
  }
  damping <- 0.85
  counted <- igraph::set_edge_attr(graph, "weight", value = counts)
  within <- numeric(igraph::vcount(graph))
  for (one in unique(group)) {
    at <- which(group == one)
    theme <- igraph::induced_subgraph(counted, at)
    share <- as.vector(igraph::page_rank(theme, directed = FALSE, damping = damping)$vector)
    # A word that co-occurs with no other word of its own theme takes the share a walk reaches it by at
    # random, as bibliometrix does: the values of a theme then no longer add to 1, and a theme of such
    # words weighs less in a lineage than its number of words would give it.
    share[igraph::degree(theme) == 0] <- (1 - damping) / length(at)
    within[at] <- share
  }
  within
}

# The thematic map of one set of papers: the work of theme_map(), also used by
# theme_evolution() for each period.
.tm_map <- function(data, column, sep, min_freq, per_thousand, counting, similarity, threshold, min_occur, top_n,
                    cluster, cluster_on, resolution, runs, seed, label_weight, n_labels, assign_threshold, caller,
                    pagerank = "network") {
  terms <- .tm_terms(data, column, sep)
  # The least number of papers a word is kept with in the measures (bibliometrix: per thousand papers, at least 2).
  least <- if (per_thousand) max(2, floor(min_freq * nrow(data) / 1000)) else min_freq
  # Without a paper of two terms there is no link (bibnets 0.7.0 then stops with an
  # error of its own under a similarity).
  if (!any(tabulate(terms$paper, nbins = nrow(data)) > 1L)) {
    .bad_input(sprintf("%s: no paper has two terms in `%s`, so the network has no link", caller, column))
  }
  # A network needs two terms: with fewer, bibnets stops with an error that names neither the terms nor the cause.
  occurrences <- table(terms$term)
  least_papers <- if (is.numeric(min_occur) && length(min_occur) == 1L && !is.na(min_occur)) min_occur else 1
  admitted <- min(sum(occurrences >= least_papers), top_n %||% Inf)
  if (admitted < 2) {
    .bad_input(sprintf("%s: the network would have %d term%s and a network needs two: %d of the %s terms of `%s` are in %s paper%s or more (`min_occur`); raise `terms` or lower `min_occur`",
                       caller, admitted, if (admitted == 1) "" else "s", sum(occurrences >= least_papers),
                       format(length(occurrences), big.mark = ","), column, format(least_papers, scientific = FALSE, big.mark = ","),
                       if (least_papers == 1) "" else "s"))
  }
  data[[column]] <- vapply(strsplit(as.character(.bb_flat_field(data[[column]], column)), sep, fixed = TRUE), \(cell) {
    if (all(is.na(cell))) NA_character_ else paste(.tm_unquoted(cell), collapse = sep)
  }, character(1))
  network <- bibnets::keyword_network(data, keywords = column, counting = counting, similarity = similarity,
                                      threshold = threshold, min_occur = min_occur, top_n = top_n, sep = sep)
  network <- as.data.frame(network)[c("from", "to", "weight", "count")]
  if (nrow(network) == 0L) .bad_input(sprintf("%s: the co-occurrence network has no link", caller))
  words <- unique(c(network$from, network$to))
  if (!all(words %in% names(occurrences))) {
    stop(sprintf("%s: bibnets returned terms not read from `%s`", caller, column), call. = FALSE)
  }
  papers_of <- as.vector(occurrences[words])
  # Words in a fixed order, the order of bibliometrix: most writings first (a
  # term written twice in a paper counts twice), then by name. The clusters of
  # louvain and leiden depend on the order of the nodes.
  ordering <- order(-as.vector(attr(terms, "written")[words]), words, method = "radix")
  words <- words[ordering]
  papers_of <- papers_of[ordering]
  from <- match(network$from, words)
  to <- match(network$to, words)
  swap <- from > to
  ends <- cbind(ifelse(swap, to, from), ifelse(swap, from, to))
  linked <- order(ends[, 1L], ends[, 2L])
  network <- network[linked, , drop = FALSE]
  ends <- ends[linked, , drop = FALSE]
  graph <- igraph::make_empty_graph(n = length(words), directed = FALSE) |>
    igraph::add_edges(t(ends), weight = network[[cluster_on]])
  igraph::V(graph)$name <- words
  found <- .tm_cluster(graph, cluster, resolution, runs, seed)
  group <- found$membership
  membership_on <- pagerank
  pagerank <- .tm_pagerank(graph, network$count, group, "network")
  # The PageRank of a word within its own theme (Aria et al., 2026): what a lineage between two themes is
  # measured on, and what `pagerank = "cluster"` assigns papers by. The words table keeps both.
  in_theme <- .tm_pagerank(graph, network$count, group, "cluster")
  for_membership <- if (identical(membership_on, "network")) pagerank else in_theme
  kept <- papers_of >= least
  share <- papers_of / as.vector(rowsum(papers_of, group, reorder = TRUE))[match(group, sort(unique(group)))]
  score <- (label_weight * share + (1 - label_weight) * pagerank) * 100
  if (!any(kept)) .bad_input(sprintf("%s: no word has %d papers or more; lower `min_freq`", caller, least))
  gone_groups <- setdiff(unique(group), unique(group[kept]))
  message(sprintf("%s: %s words in %d clusters; %s words with fewer than %d papers are left out of the measures%s",
                  caller, format(length(words), big.mark = ","), length(unique(group)),
                  format(sum(!kept), big.mark = ","), least,
                  if (length(gone_groups) > 0L) sprintf(", and with them %d clusters", length(gone_groups)) else ""))
  # Callon's measures over the links between kept words, on the weights of bibnets.
  both <- kept[ends[, 1L]] & kept[ends[, 2L]]
  a <- group[ends[both, 1L]]
  b <- group[ends[both, 2L]]
  weight <- network$weight[both]
  within <- a == b
  groups <- sort(unique(group[kept]))
  n_words <- tabulate(match(group[kept], groups), nbins = length(groups))
  external <- .bb_sum_by(weight[!within], match(a[!within], groups), length(groups)) +
    .bb_sum_by(weight[!within], match(b[!within], groups), length(groups))
  internal <- .bb_sum_by(weight[within], match(a[within], groups), length(groups))
  frequency <- .bb_sum_by(papers_of[kept], match(group[kept], groups), length(groups))
  # The name: the kept word of the highest score (the first of equals in the order of the words).
  named <- lapply(groups, \(one) {
    inside <- which(group == one & kept)
    inside[order(-score[inside], inside)]
  })
  themes <- data.frame(group = groups, name = vapply(named, \(inside) words[inside[1L]], character(1)),
                       label = vapply(named, \(inside) paste(words[utils::head(inside, n_labels)], collapse = "; "),
                                      character(1)),
                       words = n_words, frequency = frequency, centrality = external, density = 100 * internal / n_words,
                       stringsAsFactors = FALSE)
  themes$seed_stability <- .tm_reproduced(group, found$partitions, seq_along(group))[match(groups, sort(unique(group)))]
  themes$rank_centrality <- rank(themes$centrality)
  themes$rank_density <- rank(themes$density)
  high_c <- themes$rank_centrality > mean(themes$rank_centrality)
  high_d <- themes$rank_density > mean(themes$rank_density)
  themes$quadrant <- ifelse(high_c, ifelse(high_d, "motor", "basic"), ifelse(high_d, "niche", "emerging or declining"))
  # Clusters numbered by frequency, largest first.
  themes <- themes[order(-themes$frequency, themes$name, method = "radix"), , drop = FALSE]
  themes$cluster <- seq_len(nrow(themes))
  number <- themes$cluster[match(group, themes$group)]
  word_table <- data.frame(word = words, cluster = number, name = themes$name[match(number, themes$cluster)],
                           papers = papers_of, share_of_cluster = share, pagerank = pagerank,
                           pagerank_in_theme = in_theme, score = score,
                           kept = kept, stringsAsFactors = FALSE)
  word_table <- word_table[order(is.na(word_table$cluster), word_table$cluster, -word_table$score, word_table$word,
                                 method = "radix"), , drop = FALSE]
  links <- data.frame(from = words[ends[, 1L]], to = words[ends[, 2L]], weight = network$weight, count = network$count,
                      from_cluster = number[ends[, 1L]], to_cluster = number[ends[, 2L]],
                      kept = kept[ends[, 1L]] & kept[ends[, 2L]], stringsAsFactors = FALSE)
  links$within <- !is.na(links$from_cluster) & !is.na(links$to_cluster) & links$from_cluster == links$to_cluster
  # Papers to clusters, as bibliometrix assigns them: each kept word of a paper
  # brings its pagerank over its papers to its cluster; the paper goes to the
  # cluster with the largest share when that share reaches `assign_threshold`.
  on_map <- match(terms$term, words[kept])
  hits <- terms[!is.na(on_map), , drop = FALSE]
  at <- which(kept)[on_map[!is.na(on_map)]]
  hits$cluster <- number[at]
  hits$weight <- for_membership[at] / papers_of[at]
  hits$pagerank <- pagerank[at]
  cell <- .bb_pair_key(hits$paper, hits$cluster)
  cell <- match(cell, unique(cell))
  shares <- data.frame(paper = hits$paper[!duplicated(cell)], cluster = hits$cluster[!duplicated(cell)])
  shares$weight <- as.vector(rowsum(hits$weight, cell, reorder = TRUE))
  shares$share <- shares$weight / as.vector(rowsum(shares$weight, shares$paper, reorder = TRUE))[
    match(shares$paper, sort(unique(shares$paper)))]
  shares$name <- themes$name[shares$cluster]
  shares <- shares[order(shares$paper, -shares$share, shares$name, method = "radix"), , drop = FALSE]
  best <- shares[!duplicated(shares$paper) & shares$share >= assign_threshold, , drop = FALSE]
  matched <- tabulate(hits$paper, nbins = nrow(data))
  label_of <- \(name) if (name %in% names(data)) as.character(data[[name]]) else rep(NA_character_, nrow(data))
  papers <- data.frame(paper = seq_len(nrow(data)), label = label_of("SR"), doi = label_of("DI"),
                       year = if ("PY" %in% names(data)) .bb_number(data$PY) else NA_real_,
                       citations = if ("TC" %in% names(data)) .bb_number(data$TC) else NA_real_,
                       terms = matched, pagerank = as.vector(rowsum(c(hits$pagerank, numeric(nrow(data))),
                                                                     c(hits$paper, seq_len(nrow(data))),
                                                                     reorder = TRUE)),
                       cluster = best$cluster[match(seq_len(nrow(data)), best$paper)],
                       stringsAsFactors = FALSE)
  papers$name <- themes$name[papers$cluster]
  papers$share <- best$share[match(papers$paper, best$paper)]
  rownames(word_table) <- rownames(links) <- rownames(shares) <- NULL
  list(themes = themes[c("cluster", "name", "label", "words", "frequency", "centrality", "density",
                         "rank_centrality", "rank_density", "quadrant", "seed_stability")],
       words = word_table, links = links, papers = papers,
       shares = shares[c("paper", "cluster", "name", "share")], stability = found$stability, least = least)
}

# The checks and the preparation both verbs share; returns the data ready to map.
.tm_prepare <- function(data, what, column, sep, span, remove, synonyms, caller) {
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  .bb_needs_package("bibnets", caller)
  .bb_needs_package("igraph", caller)
  data <- .bb_span(data, span)
  .bb_one_string(sep, "sep")
  column <- column %||% .tm_columns[[what]]
  .bb_one_string(column, "column")
  .bb_needs(data, column)
  # Synonyms first, then the terms to remove, as bibliometrix applies them.
  if (!is.null(synonyms)) data <- .tm_apply_synonyms(data, column, synonyms, sep, caller)
  if (!is.null(remove)) data <- .rp_remove(data, column, remove, sep, caller, keep_original = FALSE)
  list(data = data, column = column)
}

# The terms admitted to the network, as bibnets takes them (its `top_n`): a whole number of 2 or more, since a
# network needs two terms, or NULL for every term, asked for as NULL, Inf or "all".
.tm_terms_admitted <- function(terms) {
  if (is.null(terms)) return(NULL)
  terms <- .bb_n(terms, "terms", least = 2)
  if (is.finite(terms)) terms else NULL
}

.tm_check_arguments <- function(min_freq, per_thousand, cluster_on, resolution, runs, seed, label_weight, n_labels,
                                assign_threshold, size, repel) {
  number <- \(value) is.numeric(value) && length(value) == 1L && is.finite(value)
  flag <- \(value) isTRUE(value) || isFALSE(value)
  if (!(number(min_freq) && min_freq >= 0)) .bad_input("`min_freq` must be one number, 0 or more")
  if (!flag(per_thousand)) .bad_input("`per_thousand` must be TRUE or FALSE")
  if (!(is.null(resolution) || (number(resolution) && resolution > 0))) {
    .bad_input("`resolution` must be NULL or one positive number")
  }
  .bb_whole(runs, "runs")
  # A seed is an integer of set.seed(): any whole number an integer holds, negative ones too; or NULL.
  if (!is.null(seed)) .bb_whole(seed, "seed", least = -.Machine$integer.max)
  if (!(number(label_weight) && label_weight >= 0 && label_weight <= 1)) {
    .bad_input("`label_weight` must be one number from 0 to 1")
  }
  .bb_whole(n_labels, "n_labels")
  if (!(number(assign_threshold) && assign_threshold > 0 && assign_threshold <= 1)) {
    .bad_input("`assign_threshold` must be one number above 0 and at most 1")
  }
  if (!(number(size) && size > 0)) .bad_input("`size` must be one positive number")
  if (!flag(repel)) .bad_input("`repel` must be TRUE or FALSE")
  invisible(TRUE)
}

#' Map research themes by Callon centrality and density
#'
#' @description
#' A theme is a community of keywords that occur on the same papers.
#' `theme_map()` detects the themes of a corpus in its keyword co-occurrence network
#' and estimates the centrality and density of each theme. The strategic diagram places the themes by both measures in
#' four quadrants: motor, basic, niche, and emerging or declining themes.
#'
#' @section Network:
#' Two keywords are linked when both occur on the same paper. With
#' \eqn{c_{ij}}{c_ij} the number of papers with keywords \eqn{i} and \eqn{j}, and
#' \eqn{c_i} the number of papers with keyword \eqn{i}, the default weight is the
#' association strength,
#' \deqn{w_{ij} = \frac{c_{ij}}{c_i c_j}.}{w_ij = c_ij / (c_i c_j).}
#' The network contains the `terms` keywords with most papers and is built with
#' [bibnets::keyword_network()].
#'
#' @section Community detection:
#' The communities are detected with igraph in the network weighted by the
#' co-occurrence counts \eqn{c_{ij}}{c_ij} (`cluster_on = "count"`), or by
#' \eqn{w_{ij}}{w_ij} (`cluster_on = "weight"`). The Louvain method, the default, and the Leiden algorithm (three iterations) maximise modularity from a random start. Each is run from the seeds
#' `seed`, `seed + 1`, ..., `seed + runs - 1`, and the partition with the highest
#' modularity, computed at resolution 1, is retained. `"leading_eigen"`,
#' `"infomap"` and `"spinglass"` are run from the same seeds, and the partition of
#' the first is retained. The other algorithms are deterministic and run once. The
#' random state of the session is unchanged.
#'
#' @section Centrality and density:
#' Centrality is the strength of the links of a theme to the other themes; density
#' is the strength of the links within the theme. For a theme \eqn{T} with
#' \eqn{|T|} keywords,
#' \deqn{c_T = \sum_{i \in T, j \notin T} w_{ij},}{c_T = sum of w_ij for i in T, j not in T,}
#' \deqn{d_T = 100 \, \frac{\sum_{i, j \in T, i < j}
#' w_{ij}}{|T|}.}{d_T = 100 (sum of w_ij for i < j in T) / |T|.}
#' Only keywords with at least `min_freq` papers enter both sums and
#' \eqn{|T|}. With `per_thousand = TRUE` and \eqn{N} papers, the minimum is
#' \eqn{\max(2, \lfloor \mathrm{min\_freq} \, N / 1000 \rfloor)}{max(2,
#' floor(min_freq N / 1000))} papers.
#'
#' `bibliometrix::thematicMap()` (version 5.5.0) adds a link between two themes to
#' the centrality of one of them only, and includes the diagonal of the similarity
#' matrix, \eqn{1 / c_i}{1/c_i}, in the density.
#'
#' @section Quadrants:
#' Themes are ranked by centrality and by density, with average ranks for ties. A
#' rank above the mean rank is high; a rank equal to the mean is low.
#'
#' | Quadrant | Centrality | Density |
#' |---|---|---|
#' | Motor themes | high | high |
#' | Basic themes | high | low |
#' | Niche themes | low | high |
#' | Emerging or declining themes | low | low |
#'
#' @section Names and papers:
#' The score of keyword \eqn{i} in its community is
#' \deqn{100 \, (\alpha s_i + (1 - \alpha) p_i),}{100 (alpha s_i + (1 - alpha) p_i),}
#' where \eqn{s_i} is the number of papers with the keyword divided by the sum of
#' these numbers over the community, \eqn{p_i} is the PageRank in the network used
#' for community detection (damping factor 0.85), and
#' \eqn{\alpha}{alpha} is `label_weight`. The keyword with the highest score names
#' the theme.
#'
#' The share of a theme in a paper is the sum of \eqn{p_i / c_i} over the keywords of
#' the paper in the theme, divided by the sum over all its retained keywords. A
#' paper is assigned to the theme with the largest share when this share is at
#' least `assign_threshold`.
#'
#' @section Interpretation:
#' * The quadrants express positions relative to the other themes of the same map.
#'   The quadrant of emerging or declining themes gives no evidence of change over
#'   time; [theme_evolution()] compares periods. A single theme is always in this
#'   quadrant.
#' * `seed_stability` is the mean, over all runs, of the largest Jaccard index
#'   between the keywords of the theme and a community of the run. The value 1
#'   indicates the same community in every run. The mean includes the run retained,
#'   and is therefore 1 for a single run.
#' * The table `"stability"` gives the agreement of each run with the partition
#'   retained, as the adjusted Rand index and the normalised mutual information,
#'   both 1 for identical partitions. Low values indicate a network without a
#'   single clear partition.
#'
#' @section Assumptions:
#' * `"edge_betweenness"` interprets a strong link as a long distance.
#'
#' @inheritParams keyword_descriptives
#' @param plus Whether to analyse the Keywords Plus of the database (`ID`) in place
#'   of the author keywords (`DE`). Default `FALSE`.
#' @param column Column of terms in place of the keyword column, such as a column
#'   added by [keyword_extract()]. Default `NULL`.
#' @param min_freq Minimum number of papers of a keyword in the measures and the
#'   names; a non-negative number. Default 5, per thousand papers.
#' @param per_thousand Whether `min_freq` is a number per thousand papers, with a
#'   minimum of 2 papers. Default `TRUE`; `FALSE` gives a number of papers.
#' @param n Number of rows printed of each table; a positive integer, `Inf` or
#'   `"all"`. Default 20. The estimates, the returned tables and the figure do not
#'   depend on `n`.
#' @param terms Number of keywords in the network, those with most papers; an
#'   integer of at least 2, or `NULL`, `Inf` or `"all"` for all keywords. Default
#'   250.
#' @param counting Contribution of a paper to a link: `"full"` (default),
#'   `"fractional"`, `"paper"` or `"strength"`, as defined in [networks()].
#' @param similarity Normalisation of the link weights: `"association"` (default),
#'   `"cosine"`, `"jaccard"`, `"inclusion"`, `"equivalence"` or `"none"`, as defined
#'   in [networks()].
#' @param threshold Minimum weight of a link after normalisation. Default 0.
#' @param min_occur Minimum number of papers of a keyword in the network. Default 1.
#' @param cluster Algorithm of community detection:
#'   * `"louvain"` (default) or `"leiden"`;
#'   * `"leading_eigen"`, `"infomap"` or `"spinglass"`, which requires a connected
#'     network;
#'   * `"walktrap"`, `"fast_greedy"`, `"edge_betweenness"` or `"optimal"`;
#'   * `"none"`: all keywords in one theme.
#' @param pagerank Which PageRank of a word is read: `"network"` (default),
#'   its PageRank over the whole co-occurrence network, or `"cluster"`, the
#'   one within its own theme, on the co-occurrence counts among that theme's
#'   words, as Aria et al. (2026) have it. It decides the theme a paper is
#'   assigned to and, in [theme_evolution()], how a lineage is weighed:
#'   `"cluster"` makes `inc_weighted` the share of the source theme's
#'   PageRank the shared words carry, which runs one way, where `"network"`
#'   keeps the shared occurrences over the smaller theme. The `pagerank` of
#'   the words table is the network one either way, and so is `score`.
#' @param cluster_on Link weights for community detection and PageRank: `"count"`
#'   (default), the number of papers with both keywords, or `"weight"`, the weight
#'   after `counting` and `similarity`.
#' @param resolution Resolution of the Louvain and Leiden algorithms; a positive
#'   number. Default `NULL`, 1 for Louvain and 0.75 for Leiden.
#' @param runs Number of seeds; a positive integer. Default 10.
#' @param seed First seed; an integer, `seed + runs - 1` at most 2,147,483,647, or
#'   `NULL` for a seed drawn from the random state of the session (reproduced by
#'   [set.seed()] before the call). Default `NULL`. The seeds used are in the
#'   stability table; the random state of the session is otherwise unchanged.
#' @param label_weight Weight \eqn{\alpha}{alpha} of the share of papers in the score
#'   of a keyword, between 0 and 1. Default 0.5.
#' @param n_labels Number of keywords in `label`, the highest scores first; a
#'   positive integer. Default 1.
#' @param assign_threshold Minimum share for the assignment of a paper to a theme,
#'   above 0 and at most 1. Default 0.5.
#' @param synonyms Keywords merged before the analysis, and before `remove`: a data
#'   frame, or an `.xlsx` or `.csv` file, with columns `from` and `to`; or strings
#'   of the form `"TERM;SYNONYM 1;SYNONYM 2"`. Default `NULL`.
#' @param size Relative size of the largest bubble of the figure; a positive number.
#'   Default 0.5.
#' @param repel Whether overlapping labels of the figure are separated, with
#'   ggrepel where installed. Default `TRUE`.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers without
#'   a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an incomplete
#'   year. Default `NULL`.
#' @param remove Keywords excluded from the analysis, such as the search terms of
#'   the study; a character vector, or a data frame or file whose first column
#'   contains them. Whole keywords are matched, regardless of capitals and spacing.
#'   Default `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return A `scientometrics_result` with six tables. `plot()` draws the strategic
#'   diagram, with bubbles proportional in area to `frequency`.
#'
#'   `get_results(x, "themes")`, one row per theme, highest frequency first:
#'   * `cluster`, `name`, `label`: number, name and leading keywords;
#'   * `words`: number of keywords with at least `min_freq` papers;
#'   * `frequency`: sum of the numbers of papers of these keywords;
#'   * `centrality`, `density`: Callon centrality and density;
#'   * `rank_centrality`, `rank_density`: ranks, 1 for the lowest value;
#'   * `quadrant`: `"motor"`, `"niche"`, `"emerging or declining"` or `"basic"`;
#'   * `seed_stability`: agreement across runs, at most 1.
#'
#'   `get_results(x, "words")`, one row per keyword of the network:
#'   * `word`, `papers`: the keyword and its number of papers;
#'   * `cluster`, `name`: the theme; `NA` for a community without a keyword of
#'     `min_freq` papers;
#'   * `share_of_cluster`, `pagerank`, `score`: \eqn{s_i}, \eqn{p_i} and the score;
#'   * `pagerank_in_theme`: the PageRank of the keyword within its own theme,
#'     on the co-occurrence counts among that theme's keywords; what
#'     `pagerank = "cluster"` reads;
#'   * `kept`: whether the keyword has at least `min_freq` papers.
#'
#'   `get_results(x, "links")`, one row per link:
#'   * `from`, `to`, `weight`, `count`: the keywords, the weight and the number of
#'     papers with both;
#'   * `from_cluster`, `to_cluster`: the themes of the keywords;
#'   * `kept`: whether both keywords have at least `min_freq` papers;
#'   * `within`: whether both are in one theme.
#'
#'   `get_results(x, "papers")`, one row per paper analysed:
#'   * `paper`: row among the papers analysed, after `span` and `drop`;
#'   * `label`, `doi`, `year`, `citations`: `SR`, `DI`, `PY` and `TC`; `NA` without
#'     the column;
#'   * `terms`, `pagerank`: number of retained keywords and sum of their PageRank;
#'   * `cluster`, `name`, `share`: the theme assigned and its share; `NA` without an
#'     assignment.
#'
#'   `get_results(x, "shares")`, one row per paper and theme: `paper`, `cluster`,
#'   `name` and `share`. The shares of a paper sum to 1.
#'
#'   `get_results(x, "stability")`, one row per run:
#'   * `run`, `seed`, `clusters`, `modularity`: number, seed, number of communities
#'     and modularity;
#'   * `adjusted_rand`, `nmi`: agreement with the partition retained;
#'   * `kept`: whether the partition is the one retained.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid data or argument; missing column;
#'   invalid `synonyms`; no paper with two keywords; a network with fewer than two
#'   keywords or without links; `"spinglass"` with an unconnected network; no
#'   keyword with `min_freq` papers.
#' * Error `scientometrics_missing_package`: bibnets or igraph is not installed.
#' * An unknown `counting` or `similarity` is an error of bibnets, without a class
#'   of this package.
#' * Messages report the numbers of keywords and communities, and the keywords
#'   below `min_freq`.
#'
#' @examples
#' papers <- data.frame(
#'   DE = c("MOOC;DROPOUT;PREDICTION", "MOOC;DROPOUT", "MOOC;PREDICTION;DROPOUT",
#'          "FEEDBACK;ASSESSMENT;WRITING", "FEEDBACK;ASSESSMENT", "WRITING;FEEDBACK;MOOC"),
#'   PY = c(2020, 2021, 2021, 2022, 2022, 2023)
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
#'   themes <- theme_map(papers, min_freq = 1, per_thousand = FALSE)
#'   themes
#'   plot(themes)
#' }
#' @references
#' Callon, Courtial and Laville (1991), \doi{10.1007/BF02019280}: the
#' strategic diagram of centrality and density.
#'
#' Cobo, Lopez-Herrera, Herrera-Viedma and Herrera (2011),
#' \doi{10.1016/j.joi.2010.10.002}: the thematic map and its evolution.
#'
#' Aria, D'Aniello, Misuraca and Spano (2026),
#' \doi{10.1016/j.joi.2026.101877}: themes on the normalised network, and the
#' PageRank within a theme that `pagerank = "cluster"` assigns papers by.
#' @seealso [theme_evolution()] for the themes period by period,
#'   [theme_structure()] for a map of the terms by correspondence
#'   analysis, [networks()] and [network_of()] for the keyword
#'   network, [keyword_clean()] to merge spellings first.
#' @export
theme_map <- function(data, plus = FALSE, column = NULL, min_freq = 5,
                         per_thousand = TRUE, n = 20, terms = 250, counting = "full", similarity = "association",
                         threshold = 0, min_occur = 1L, cluster = c("louvain", "leiden", "walktrap", "fast_greedy", "leading_eigen", "infomap",
                                     "spinglass", "edge_betweenness", "optimal", "none"), cluster_on = c("count", "weight"),
                         resolution = NULL, runs = 10, seed = NULL, label_weight = 0.5, n_labels = 1,
                         assign_threshold = 0.5, pagerank = c("network", "cluster"), synonyms = NULL, size = 0.5, repel = TRUE, sep = ";", span = NULL,
                         remove = NULL) {
  # `n` is the rows shown, kept on the result by .bb_result(); the network is as large as `terms` says.
  n <- .bb_n(n)
  top_n <- .tm_terms_admitted(terms)
  what <- .bb_plus_field(plus)
  cluster <- .bb_arg(cluster)
  cluster_on <- .bb_arg(cluster_on)
  pagerank <- .bb_arg(pagerank)
  .tm_check_arguments(min_freq, per_thousand, cluster_on, resolution, runs, seed, label_weight, n_labels,
                      assign_threshold, size, repel)
  seed <- .seed_or_drawn(seed, room = runs)
  ready <- .tm_prepare(data, what, column, sep, span, remove, synonyms, "theme_map")
  map <- .tm_map(ready$data, ready$column, sep, min_freq, per_thousand, counting, similarity, threshold, min_occur,
                 top_n, cluster, cluster_on, resolution, runs, seed, label_weight, n_labels, assign_threshold,
                 "theme_map", pagerank = pagerank)
  .bb_result(map$themes, "themes", what,
             sprintf("Thematic map of %s: %d themes, words with %d papers or more", .bb_label(what, column),
                     nrow(map$themes), map$least),
             list(tables = map[c("words", "links", "papers", "shares", "stability")], size = size, repel = repel,
                  least = map$least))
}

# The strategic diagram: themes by the ranks of centrality and density, the
# quadrants split at the mean ranks, each bubble named beside it.
.bb_plot_themes <- function(table, about) {
  middle_x <- mean(table$rank_centrality)
  middle_y <- mean(table$rank_density)
  reach_x <- max(abs(table$rank_centrality - middle_x), 0.5) * 1.25
  reach_y <- max(abs(table$rank_density - middle_y), 0.5) * 1.25
  corners <- data.frame(x = middle_x + c(-1, -1, 1, 1) * reach_x, y = middle_y + c(-1, 1, -1, 1) * reach_y,
                        text = c("Emerging or declining", "Niche", "Basic", "Motor"),
                        hjust = c(0, 0, 1, 1), vjust = c(0, 1, 0, 1))
  table$quadrant <- factor(tolower(table$quadrant), levels = .tm_quadrants)
  table$text <- table$label
  shapes <- c(motor = 21, niche = 22, `emerging or declining` = 24, basic = 23)
  repel <- isTRUE(about$repel %||% TRUE) && requireNamespace("ggrepel", quietly = TRUE)
  labels <- if (repel) {
    ggrepel::geom_text_repel(ggplot2::aes(label = .data$text), size = 3.2, lineheight = 0.9, seed = 1L,
                             min.segment.length = 0.3, box.padding = 0.5)
  } else {
    ggplot2::geom_text(ggplot2::aes(label = .data$text), size = 3.2, lineheight = 0.9, vjust = -1.2)
  }
  ggplot2::ggplot(table, ggplot2::aes(x = .data$rank_centrality, y = .data$rank_density)) +
    ggplot2::geom_vline(xintercept = middle_x, linetype = "dashed", colour = "#999999", linewidth = .bb_lw(0.4)) +
    ggplot2::geom_hline(yintercept = middle_y, linetype = "dashed", colour = "#999999", linewidth = .bb_lw(0.4)) +
    ggplot2::geom_text(data = corners, ggplot2::aes(x = .data$x, y = .data$y, label = .data$text, hjust = .data$hjust,
                                                    vjust = .data$vjust), colour = "#666666", size = 3.4,
                       fontface = "italic", inherit.aes = FALSE) +
    ggplot2::geom_point(ggplot2::aes(size = .data$frequency, fill = .data$quadrant, shape = .data$quadrant),
                        colour = "#000000", alpha = 0.75, stroke = .bb_lw(0.3)) +
    labels +
    ggplot2::scale_shape_manual(values = shapes, drop = FALSE, name = NULL) +
    ggplot2::scale_fill_manual(values = stats::setNames(.bb_palette[c(1L, 3L, 2L, 5L)], .tm_quadrants), drop = FALSE,
                               name = NULL) +
    ggplot2::scale_size_area(max_size = 40 * (about$size %||% 0.5), guide = "none") +
    ggplot2::coord_cartesian(xlim = middle_x + c(-1, 1) * reach_x, ylim = middle_y + c(-1, 1) * reach_y,
                             clip = "off") +
    ggplot2::labs(x = "Centrality (rank)", y = "Density (rank)") +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), axis.text = ggplot2::element_blank(),
                   legend.position = "none")
}

# ---- thematic evolution --------------------------------------------------------------

# The periods of `years`, as bibliometrix's timeslice() cuts them: from the first
# year to the first cut, then each cut (excluded) to the next (included), the last
# to the last year.
.tm_periods <- function(data, years, caller) {
  year <- .bb_number(data$PY)
  if (all(is.na(year))) .bad_input("no paper has a year")
  if (!(is.numeric(years) && length(years) >= 1L && !anyNA(years) && !is.unsorted(years, strictly = TRUE))) {
    .bad_input("`years` must be one or more years in increasing order, such as c(2015, 2020)")
  }
  first <- min(year, na.rm = TRUE)
  last <- max(year, na.rm = TRUE)
  if (any(years < first | years >= last)) {
    .bad_input(sprintf("each of `years` must be from %s to %s, before the last year of the papers", first, last - 1))
  }
  undated <- is.na(year)
  if (any(undated)) message(sprintf("%s: %s papers without a year are left out", caller, format(sum(undated), big.mark = ",")))
  breaks <- c(first - 1, years, last)
  period <- cut(year, breaks = breaks, labels = FALSE, right = TRUE)
  names_of <- vapply(seq_len(length(breaks) - 1L), \(k) {
    inside <- year[!is.na(period) & period == k]
    paste0(min(inside), "-", max(inside))
  }, character(1))
  list(period = period, names = names_of)
}

# The links from the themes of one period to those of the next, by the kept words they share.
.tm_links <- function(before, after, period_before, period_after, lineage_weight, on = "network") {
  a <- before$words[before$words$kept, , drop = FALSE]
  b <- after$words[after$words$kept, , drop = FALSE]
  sized <- \(words) data.frame(cluster = sort(unique(words$cluster)),
                               len = tabulate(words$cluster)[sort(unique(words$cluster))],
                               tot = as.vector(rowsum(words$papers, words$cluster, reorder = TRUE)),
                               pr = as.vector(rowsum(words$pagerank, words$cluster, reorder = TRUE)),
                               pr_in = as.vector(rowsum(words$pagerank_in_theme, words$cluster, reorder = TRUE)))
  size_a <- sized(a)
  size_b <- sized(b)
  shared <- merge(a[c("word", "cluster", "papers", "pagerank", "pagerank_in_theme")],
                  b[c("word", "cluster", "papers", "pagerank", "pagerank_in_theme")],
                  by = "word", suffixes = c("_a", "_b"))
  if (nrow(shared) == 0L) return(NULL)
  pair <- paste(shared$cluster_a, shared$cluster_b, sep = "\r")
  key <- factor(pair, levels = unique(pair))
  first <- !duplicated(pair)
  sum_by <- \(value) as.vector(rowsum(value, key))
  links <- data.frame(period_from = period_before, from = shared$cluster_a[first], period_to = period_after,
                      to = shared$cluster_b[first], stringsAsFactors = FALSE)
  links$from_name <- before$themes$name[match(links$from, before$themes$cluster)]
  links$to_name <- after$themes$name[match(links$to, after$themes$cluster)]
  links$shared <- tabulate(as.integer(key), nbins = nlevels(key))
  links$words <- vapply(split(shared$word, key), paste, character(1), collapse = "; ")
  links$occurrences <- sum_by(pmin(shared$papers_a, shared$papers_b))
  of_a <- size_a[match(links$from, size_a$cluster), ]
  of_b <- size_b[match(links$to, size_b$cluster), ]
  links$inclusion <- links$shared / pmin(of_a$len, of_b$len)
  # Two ways of weighing a lineage. `on = "network"`, the default: the shared occurrences over the smaller
  # of the two themes, and the PageRank of each word over the whole network. `on = "cluster"`: the share of
  # the source theme's PageRank carried by the words it shares, which runs one way, as a lineage does, and
  # the PageRank of a word within its own theme (Aria et al., 2026).
  if (identical(on, "cluster")) {
    links$inc_weighted <- sum_by(shared$pagerank_in_theme_a) / of_a$pr_in
    links$pagerank_index <- sqrt(sum_by(shared$pagerank_in_theme_a * shared$pagerank_in_theme_b) /
                                 (of_a$pr_in * of_b$pr_in))
  } else {
    links$inc_weighted <- links$occurrences / pmin(of_a$tot, of_b$tot)
    links$pagerank_index <- sqrt(sum_by(shared$pagerank_a * shared$pagerank_b) / (of_a$pr * of_b$pr))
  }
  links$stability <- links$shared / (of_a$len + of_b$len - links$shared)
  links$lineage_strength <- lineage_weight * links$inc_weighted + (1 - lineage_weight) * links$pagerank_index
  links[order(links$from, -links$inc_weighted, links$to, method = "radix"), , drop = FALSE]
}

#' Measure the continuity of research themes between periods
#'
#' @description
#' Thematic evolution is the continuation, division, merger or disappearance of
#' themes over time. `theme_evolution()` detects the themes of each period with
#' [theme_map()] and measures the overlap between themes of consecutive periods by
#' their shared keywords, with the inclusion and stability indices. It also measures the stability of the whole vocabulary between periods.
#'
#' @section Periods:
#' The first period extends from the first year of the papers to the first of
#' `years`. Each further period begins after one of `years` and extends to the next,
#' included; the last period extends to the last year of the papers. The themes of
#' a period are detected from its papers alone, with a network of `terms` keywords
#' and the same seeds in every period. With `per_thousand = TRUE`, `min_freq` is a
#' number per thousand papers of the period.
#'
#' @section Overlap of themes:
#' Let \eqn{A} and \eqn{B} be the sets of keywords, with at least `min_freq` papers,
#' of two themes of consecutive periods, and \eqn{k = |A \cap B|}{k} the number of
#' shared keywords. Themes with \eqn{k \ge 1}{k >= 1} are linked.
#' * Inclusion index (`inclusion`): \eqn{k / \min(|A|, |B|)}{k / min(|A|, |B|)}, the
#'   proportion of the keywords of the smaller theme that are shared.
#' * Weighted inclusion index (`inc_weighted`):
#'   \eqn{\sum_{i \in A \cap B} \min(f_{iA}, f_{iB}) / \min(F_A, F_B)}{sum of
#'   min(f_iA, f_iB) over the shared keywords i / min(F_A, F_B)}, where
#'   \eqn{f_{iA}}{f_iA} and \eqn{f_{iB}}{f_iB} are the numbers of papers with keyword
#'   \eqn{i} in the two periods, and \eqn{F_A} and \eqn{F_B} their sums over the
#'   keywords of each theme.
#' * Stability index (`stability`): \eqn{k / (|A| + |B| - k)}{k / (|A| + |B| - k)}, the
#'   Jaccard index of the two sets.
#' * PageRank index (`pagerank_index`):
#'   \eqn{\sqrt{\sum_{i \in A \cap B} p_{iA} p_{iB} / (P_A P_B)}}{sqrt(sum of p_iA
#'   p_iB over the shared keywords i / (P_A P_B))}, where \eqn{p_{iA}}{p_iA} and
#'   \eqn{p_{iB}}{p_iB} are the PageRanks of keyword \eqn{i} in the networks of the two
#'   periods, and \eqn{P_A} and \eqn{P_B} their sums over the keywords of each theme,
#'   as in `bibliometrix::thematicEvolution()`.
#' * Lineage strength (`lineage_strength`): the mean of `inc_weighted` and
#'   `pagerank_index`, weighted by `lineage_weight` and `1 - lineage_weight`.
#'
#' @section Stability of the vocabulary:
#' For two consecutive periods with \eqn{V_1} and \eqn{V_2} distinct keywords, of
#' which \eqn{V_{12}}{V_12} occur in both, the stability index is the Jaccard index,
#' \deqn{\frac{V_{12}}{V_1 + V_2 - V_{12}}.}{V_12 / (V_1 + V_2 - V_12).}
#' All keywords of a period are included, regardless of `terms` and `min_freq`.
#'
#' @section Interpretation:
#' All indices range from 0 to 1. The inclusion index is 1 when the smaller theme is
#' contained in the larger, and the stability index is 1 for identical themes. The
#' PageRank index is 1 only for identical themes of one keyword; for identical themes
#' of \eqn{m} keywords with equal PageRank it is \eqn{1 / \sqrt{m}}{1 / sqrt(m)}. The
#' PageRank index and the lineage strength therefore tend to be lower for large
#' themes. A theme linked to several
#' later themes divides; several themes linked to one later theme merge. A rising
#' stability of the vocabulary indicates an increasingly shared terminology.
#'
#' @inheritParams theme_map
#' @param years Last year of each period except the last; one or more increasing
#'   years, such as `c(2015, 2020)`, from the first year of the papers to the year
#'   before the last.
#' @param min_freq Minimum number of papers of a keyword in a period; a non-negative
#'   number. Default 2, per thousand papers of the period.
#' @param terms Number of keywords in the network of each period, those with most
#'   papers; an integer of at least 2, or `NULL`, `Inf` or `"all"` for all
#'   keywords. Default 250.
#' @param lineage_weight Weight of `inc_weighted` in `lineage_strength`, between 0
#'   and 1. Default 0.5.
#' @param flow Index drawn as the width of the links in the figure:
#'   `"lineage_strength"` (default), `"inc_weighted"`, `"inclusion"`, `"stability"`
#'   or `"pagerank_index"`.
#' @param min_flow Minimum value of `flow` for a link in the figure; a non-negative
#'   number. Default 0. The tables contain all links.
#' @param size,repel Arguments of the figure of [theme_map()]; without effect on the
#'   figure of `theme_evolution()`.
#'
#' @return A `scientometrics_result` with seven tables. `plot()` draws the themes of
#'   each period as blocks and the links as flows. The height of a block is the
#'   larger of its total incoming and outgoing flow. Themes without a flow of at
#'   least `min_flow` are not drawn.
#'
#'   `get_results(x, "evolution")`, one row per pair of linked themes:
#'   * `period_from`, `from`, `from_name`: period, number and name of the earlier
#'     theme;
#'   * `period_to`, `to`, `to_name`: the same of the later theme;
#'   * `shared`, `words`: number of shared keywords and the keywords;
#'   * `occurrences`: sum over the shared keywords of the smaller of the two numbers
#'     of papers;
#'   * `inclusion`, `inc_weighted`, `stability`, `pagerank_index`,
#'     `lineage_strength`: the indices.
#'
#'   `get_results(x, "periods")`, one row per period:
#'   * `period`, `first`, `last`: name, first and last year with papers;
#'   * `papers`, `keywords`, `themes`: numbers of papers, distinct keywords and
#'     themes;
#'   * `motor`, `niche`, `emerging_or_declining`, `basic`: number of themes in each
#'     quadrant.
#'
#'   `get_results(x, "themes")`, `"words"`, `"papers"` and `"stability"`, the tables of
#'   [theme_map()] for all periods, with a first column `period`. In `"papers"`, the
#'   column `paper` is the row among the papers of the period.
#'
#'   `get_results(x, "overlap")`, one row per pair of consecutive periods:
#'   * `period_from`, `period_to`: the periods;
#'   * `keywords_from`, `keywords_to`: numbers of distinct keywords;
#'   * `shared`, `discontinued`, `new`: numbers of keywords in both periods, in the
#'     first only and in the second only;
#'   * `stability`: stability index of the vocabulary;
#'   * `percent_new`: `new` as a percentage of `keywords_to`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid data or argument; missing column; no
#'   paper with a year; `years` not increasing or outside the years of the papers;
#'   a period without a theme or with fewer than two keywords; no keyword shared
#'   between themes of consecutive periods.
#' * Error `scientometrics_missing_package`: bibnets or igraph is not installed.
#'
#' @examples
#' papers <- data.frame(
#'   DE = c("MOOC;DROPOUT;PREDICTION", "MOOC;DROPOUT", "FEEDBACK;ASSESSMENT",
#'          "FEEDBACK;ASSESSMENT;MOOC", "MOOC;DROPOUT;FEEDBACK", "MOOC;PREDICTION",
#'          "ASSESSMENT;FEEDBACK;WRITING", "WRITING;FEEDBACK"),
#'   PY = c(2018, 2018, 2019, 2019, 2022, 2022, 2023, 2023)
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("igraph", quietly = TRUE)) {
#'   evolution <- theme_evolution(papers, years = 2020, min_freq = 1, per_thousand = FALSE)
#'   evolution
#'   plot(evolution)
#' }
#' @references
#' Cobo, Lopez-Herrera, Herrera-Viedma and Herrera (2011),
#' \doi{10.1016/j.joi.2010.10.002}: themes followed from period to period.
#'
#' Aria, D'Aniello, Misuraca and Spano (2026),
#' \doi{10.1016/j.joi.2026.101877}: the integrated framework for the
#' strength of a lineage between two themes.
#' @seealso [theme_map()] for the map of one period, [keyword_trends()] for the
#'   keywords year by year.
#' @export
theme_evolution <- function(data, years, plus = FALSE, column = NULL, min_freq = 2,
                               per_thousand = TRUE, n = 20, terms = 250, counting = "full", similarity = "association",
                               threshold = 0, min_occur = 1L, cluster = c("louvain", "leiden", "walktrap", "fast_greedy", "leading_eigen", "infomap",
                                     "spinglass", "edge_betweenness", "optimal", "none"),
                               cluster_on = c("count", "weight"), pagerank = c("network", "cluster"),
                               resolution = NULL, runs = 10, seed = NULL,
                               label_weight = 0.5, n_labels = 1, assign_threshold = 0.5, lineage_weight = 0.5,
                               flow = c("lineage_strength", "inc_weighted", "inclusion", "stability", "pagerank_index"),
                               min_flow = 0, synonyms = NULL, size = 0.5, repel = TRUE, sep = ";", span = NULL,
                               remove = NULL) {
  # `n` is the rows shown, kept on the result by .bb_result(); the network of each period is as large as `terms` says.
  n <- .bb_n(n)
  top_n <- .tm_terms_admitted(terms)
  what <- .bb_plus_field(plus)
  cluster <- .bb_arg(cluster)
  cluster_on <- .bb_arg(cluster_on)
  pagerank <- .bb_arg(pagerank)
  flow <- .bb_arg(flow)
  .tm_check_arguments(min_freq, per_thousand, cluster_on, resolution, runs, seed, label_weight, n_labels,
                      assign_threshold, size, repel)
  if (!(is.numeric(lineage_weight) && length(lineage_weight) == 1L && is.finite(lineage_weight) &&
        lineage_weight >= 0 && lineage_weight <= 1)) {
    .bad_input("`lineage_weight` must be one number from 0 to 1")
  }
  if (!(is.numeric(min_flow) && length(min_flow) == 1L && is.finite(min_flow) && min_flow >= 0)) {
    .bad_input("`min_flow` must be one number, 0 or more")
  }
  # One seed for every period, drawn once when none is given.
  seed <- .seed_or_drawn(seed, room = runs)
  ready <- .tm_prepare(data, what, column, sep, span, remove, synonyms, "theme_evolution")
  .bb_needs(ready$data, "PY")
  cut_at <- .tm_periods(ready$data, years, "theme_evolution")
  names_of <- cut_at$names
  maps <- lapply(seq_along(names_of), \(k) {
    inside <- ready$data[!is.na(cut_at$period) & cut_at$period == k, , drop = FALSE]
    .tm_map(inside, ready$column, sep, min_freq, per_thousand, counting, similarity, threshold, min_occur, top_n,
            cluster, cluster_on, resolution, runs, seed, label_weight, n_labels, assign_threshold,
            sprintf("theme_evolution, %s", names_of[k]))
  })
  links <- Filter(Negate(is.null), lapply(seq_len(length(maps) - 1L), \(k) {
    .tm_links(maps[[k]], maps[[k + 1L]], names_of[k], names_of[k + 1L], lineage_weight, pagerank)
  }))
  if (length(links) == 0L) .bad_input("no theme of a period shares a word with a theme of the next")
  links <- do.call(rbind, links)
  stacked <- \(name) do.call(rbind, Map(\(map, period) cbind(period = period, map[[name]], stringsAsFactors = FALSE),
                                        maps, names_of))
  year <- .bb_number(ready$data$PY)
  periods <- data.frame(period = names_of,
                        first = vapply(seq_along(names_of), \(k) min(year[which(cut_at$period == k)]), numeric(1)),
                        last = vapply(seq_along(names_of), \(k) max(year[which(cut_at$period == k)]), numeric(1)),
                        papers = tabulate(cut_at$period, nbins = length(names_of)), stringsAsFactors = FALSE)
  # All the keywords of each period, not only those kept for the maps: the vocabulary Cobo et al. (2011) set
  # side by side from a period to the next.
  vocabulary <- lapply(seq_along(names_of), \(k) {
    .tm_vocabulary(ready$data[[ready$column]][which(cut_at$period == k)], sep)
  })
  periods$keywords <- lengths(vocabulary)
  kinds <- vapply(maps, \(map) as.numeric(table(factor(map$themes$quadrant, levels = .tm_quadrants))),
                  numeric(length(.tm_quadrants)))
  periods$themes <- vapply(maps, \(map) nrow(map$themes), integer(1))
  periods[gsub(" ", "_", .tm_quadrants, fixed = TRUE)] <- as.data.frame(t(kinds))
  overlap <- do.call(rbind, lapply(seq_len(length(names_of) - 1L), \(k) {
    shared <- length(intersect(vocabulary[[k]], vocabulary[[k + 1L]]))
    from <- length(vocabulary[[k]])
    to <- length(vocabulary[[k + 1L]])
    data.frame(period_from = names_of[k], period_to = names_of[k + 1L], keywords_from = from, keywords_to = to,
               shared = shared, discontinued = from - shared, new = to - shared,
               stability = if (from + to - shared > 0) shared / (from + to - shared) else NA_real_,
               percent_new = if (to > 0) 100 * (to - shared) / to else NA_real_, stringsAsFactors = FALSE)
  }))
  tables <- lapply(stats::setNames(nm = c("themes", "words", "papers", "stability")), stacked)
  tables <- lapply(tables, \(table) {
    rownames(table) <- NULL
    table
  })
  .bb_result(links, "evolution", what,
             sprintf("Thematic evolution of %s over %d periods: %d links", .bb_label(what, column),
                     length(names_of), nrow(links)),
             list(tables = c(list(periods = periods), tables, list(overlap = overlap)), flow = flow, min_flow = min_flow))
}

# The distinct keywords of a set of papers, as the maps name them: in capitals, without the spaces around them.
.tm_vocabulary <- function(cells, sep) {
  words <- toupper(trimws(unlist(strsplit(as.character(cells), sep, fixed = TRUE), use.names = FALSE)))
  unique(words[!is.na(words) & nzchar(words)])
}

# The themes of each period as blocks and the links between consecutive periods
# as flows of width `flow`, drawn with ggplot2 alone. A block is as tall as the
# larger of its flows in and out (as a Sankey diagram draws it); a theme without
# any flow is not drawn. Each block is named beside it.
.bb_plot_evolution <- function(table, about) {
  flow <- about$flow %||% "lineage_strength"
  table <- table[table[[flow]] > 0 & table[[flow]] >= (about$min_flow %||% 0), , drop = FALSE]
  if (nrow(table) == 0L) .bad_input("no flow reaches `min_flow`")
  periods <- about$tables$periods$period
  table$value <- table[[flow]]
  table$source <- paste(table$period_from, table$from, sep = "\r")
  table$target <- paste(table$period_to, table$to, sep = "\r")
  # The blocks: one per theme with a flow, in its period, largest themes on top.
  themes <- about$tables$themes
  themes$key <- paste(themes$period, themes$cluster, sep = "\r")
  blocks <- themes[themes$key %in% c(table$source, table$target), c("period", "cluster", "name", "frequency", "key")]
  blocks$name <- .bb_title_case(blocks$name)
  out_flow <- .bb_sum_by(table$value, match(table$source, blocks$key), nrow(blocks))
  in_flow <- .bb_sum_by(table$value, match(table$target, blocks$key), nrow(blocks))
  blocks$height <- pmax(out_flow, in_flow)
  blocks$x <- match(blocks$period, periods)
  blocks <- blocks[order(blocks$x, -blocks$frequency, blocks$cluster), , drop = FALSE]
  gap <- 0.04 * max(as.vector(rowsum(blocks$height, blocks$x)))
  # Each period stacked from the top: the top of a block is minus what lies above it.
  above <- stats::ave(blocks$height + gap, blocks$x, FUN = cumsum) - (blocks$height + gap)
  blocks$top <- -above
  blocks$bottom <- blocks$top - blocks$height
  width <- 0.12
  # Flows leave a block in the order of their targets and enter in the order of their sources.
  at_source <- match(table$source, blocks$key)
  at_target <- match(table$target, blocks$key)
  leaving <- order(at_source, at_target)
  entering <- order(at_target, at_source)
  offset_out <- numeric(nrow(table))
  offset_in <- numeric(nrow(table))
  offset_out[leaving] <- stats::ave(table$value[leaving], at_source[leaving], FUN = cumsum) - table$value[leaving]
  offset_in[entering] <- stats::ave(table$value[entering], at_target[entering], FUN = cumsum) - table$value[entering]
  y0 <- blocks$top[at_source] - offset_out
  y1 <- blocks$top[at_target] - offset_in
  x0 <- blocks$x[at_source] + width / 2
  x1 <- blocks$x[at_target] - width / 2
  steps <- seq(0, 1, length.out = 40L)
  ease <- 3 * steps^2 - 2 * steps^3
  ribbons <- do.call(rbind, lapply(seq_len(nrow(table)), \(link) {
    upper <- y0[link] + (y1[link] - y0[link]) * ease
    data.frame(link = link, x = c(x0[link] + (x1[link] - x0[link]) * steps, rev(x0[link] + (x1[link] - x0[link]) * steps)),
               y = c(upper, rev(upper - table$value[link])))
  }))
  ggplot2::ggplot() +
    ggplot2::geom_polygon(data = ribbons, ggplot2::aes(x = .data$x, y = .data$y, group = .data$link),
                          fill = .bb_palette[1L], alpha = 0.3, colour = NA) +
    ggplot2::geom_rect(data = blocks, ggplot2::aes(xmin = .data$x - width / 2, xmax = .data$x + width / 2,
                                                   ymin = .data$bottom, ymax = .data$top),
                       fill = "#BDBDBD", colour = "#666666", linewidth = .bb_lw(0.3)) +
    ggplot2::geom_text(data = blocks, ggplot2::aes(x = .data$x + width / 2 + 0.02, y = (.data$top + .data$bottom) / 2,
                                                   label = .data$name),
                       hjust = 0, size = 3, lineheight = 0.9) +
    ggplot2::scale_x_continuous(breaks = seq_along(periods), labels = periods, expand = ggplot2::expansion(add = c(0.2, 0.7))) +
    ggplot2::labs(x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), axis.text.y = ggplot2::element_blank())
}
