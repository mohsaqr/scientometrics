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
  long <- long[!duplicated(paste(long$paper, long$term, sep = "\r")), , drop = FALSE]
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

# The thematic map of one set of papers: the work of theme_map(), also used by
# theme_evolution() for each period.
.tm_map <- function(data, column, sep, min_freq, per_thousand, counting, similarity, threshold, min_occur, top_n,
                    cluster, cluster_on, resolution, runs, seed, label_weight, n_labels, assign_threshold, caller) {
  terms <- .tm_terms(data, column, sep)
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
  pagerank <- as.vector(igraph::page_rank(graph, directed = FALSE, damping = 0.85)$vector)
  # The least number of papers a word is kept with in the measures (bibliometrix: per thousand papers, at least 2).
  least <- if (per_thousand) max(2, floor(min_freq * nrow(data) / 1000)) else min_freq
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
                           papers = papers_of, share_of_cluster = share, pagerank = pagerank, score = score,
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
  hits$weight <- pagerank[at] / papers_of[at]
  hits$pagerank <- pagerank[at]
  cell <- paste(hits$paper, hits$cluster, sep = "\r")
  shares <- data.frame(paper = hits$paper[!duplicated(cell)], cluster = hits$cluster[!duplicated(cell)])
  shares$weight <- as.vector(rowsum(hits$weight, factor(cell, levels = unique(cell))))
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
  # A seed is an integer of set.seed(): any whole number an integer holds, negative ones too.
  .bb_whole(seed, "seed", least = -.Machine$integer.max)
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

#' Map the themes of a field by their centrality and density: Callon's strategic diagram
#'
#' @description
#' `theme_map()` finds the themes of a field as clusters of its keyword
#' co-occurrence network and places each theme by its centrality (how
#' strongly its words are linked to the words of the other themes) and its
#' density (how strongly its words are linked to each other). It answers
#' which themes drive a field and which are on its margins: motor themes
#' (central and dense), niche themes (dense, not central), basic themes
#' (central, not dense) and emerging or declining themes (neither). This is
#' the analysis of `bibliometrix::thematicMap()`,
#' with every choice it makes inside as an argument here.
#'
#' @details
#' **The network.** [bibnets::keyword_network()] builds it, with bibnets'
#' own arguments under their own names: `counting`, `similarity`,
#' `threshold`, `min_occur` and `top_n`, which is `terms` here. bibliometrix takes the
#' 250 most frequent terms (its `n`, `terms = 250` here) and puts each co-occurrence
#' `c_ij` in proportion to the papers of the two terms, `c_ij / (c_i c_j)`:
#' that is bibnets' `similarity = "association"` with `counting = "full"`,
#' the defaults here, which give the same weights to the last digit. bibnets'
#' `"equivalence"`, `c_ij^2 / (c_i c_j)`, is bibliometrix's `"equivalence"`.
#' bibnets ranks the terms for `terms` by their papers; bibliometrix by
#' their appearances, so a term written twice in one paper counts twice
#' there: near the 250th term the two may keep different terms.
#'
#' **The clusters.** igraph finds them on the network weighted by the papers
#' two words share (`cluster_on = "count"`, as bibliometrix clusters the
#' counts, not the proportions); `cluster_on = "weight"` clusters the weights
#' of `similarity`. Louvain (Blondel et al., 2008) and Leiden (Traag et al.,
#' 2019) start from chance: the clusters are found from `runs` seeds, `seed`,
#' `seed + 1`, ..., and the partition of highest modularity is kept, as
#' bibliometrix does (10 runs from seed 1234). Leiden uses modularity, 3
#' iterations and a resolution of 0.75, as in bibliometrix; Louvain a
#' resolution of 1. The other algorithms use the partition of `seed`, and a
#' deterministic one (walktrap, fast greedy, edge betweenness, optimal) is
#' run once. The random state of the session is restored after. The table
#' `"stability"` holds every run beside the kept one, and the column
#' `seed_stability` says for each theme how far its words are found together
#' again in the other runs (the mean, over the runs, of the best Jaccard
#' index with a cluster of that run; 1 = found as it is every time).
#'
#' **The measures** (Callon et al., 1991; Cobo et al., 2011). Only the words
#' with at least `min_freq` papers count. bibliometrix reads `min_freq` per
#' thousand papers, `max(2, floor(min_freq * papers / 1000))`
#' (`per_thousand = TRUE`); `per_thousand = FALSE` reads it as papers. With
#' `w_ij` the weight of the link between words `i` and `j`, the centrality of
#' a theme `T` is the sum of the weights of the links between its words and
#' the words of other themes, and its density is 100 times the sum of the
#' weights of the links among its own words, over its number of words:
#' \deqn{c_T = \sum_{i \in T, j \notin T} w_{ij}, \qquad
#'   d_T = 100 \frac{\sum_{i, j \in T, i < j} w_{ij}}{|T|}.}
#' The map places the themes by their ranks (average ranks for ties), and
#' the quadrant is read against the mean rank: above the mean is central, or
#' dense. A theme on the mean counts as below it.
#'
#' Where this differs from bibliometrix 5.5.0, on purpose: bibliometrix
#' reads the upper triangle of the similarity matrix and gives each link
#' between two themes to the theme of its more frequent word only, so a link
#' adds to the centrality of one of its two themes; here it adds to both, as
#' Callon defines it. bibliometrix also counts in the density the diagonal of
#' the matrix, `1 / c_i` for each word, which is not a link; here it does
#' not. On the same network and clusters the two give the same numbers once
#' these two steps are made alike (see the tests).
#'
#' **The names.** Each word has a score, `100 * (label_weight * s + (1 -
#' label_weight) * p)`, where `s` is its papers over those of all the words
#' of its cluster and `p` its PageRank in the network (Brin & Page, 1998;
#' damping 0.85); a theme is named by its kept word of highest score, and
#' `label` joins its `n_labels` best.
#'
#' **The papers.** A paper's kept words each bring their PageRank over their
#' papers to their theme; the paper is assigned to the theme with the largest
#' share when the share is at least `assign_threshold` (0.5, as in
#' bibliometrix), and is not assigned otherwise.
#'
#' What bibliometrix does that is not done here: `stemming` and `ngrams`
#' apply in bibliometrix only to terms taken from titles or abstracts. To map
#' such terms, write them to a column with [keyword_extract()] (which has
#' `ngrams`) and pass that `column`. `community.repulsion` places the nodes
#' of bibliometrix's drawing of the network and has no bearing on the map.
#' bibliometrix's `subgraphs = TRUE` returns the network of each cluster:
#' the table `"links"` holds every link with the clusters of its two ends.
#' The words of a theme are read as they are written (in capitals); two
#' spellings of one keyword are two words unless [keyword_clean()] or
#' `synonyms` merges them first.
#'
#' @inheritParams keyword_descriptives
#' @param plus `TRUE` reads the Keywords Plus of the database (`ID`,
#'   bibliometrix's default) in place of the authors' keywords (`DE`). Default
#'   `FALSE`.
#' @param column The column that holds the terms, in place of the field's own:
#'   for instance a column written by [keyword_extract()]. Default `NULL`.
#' @param min_freq The fewest papers a word is kept with in the measures and
#'   the names. Default 5, per thousand papers (see `per_thousand`).
#' @param per_thousand Read `min_freq` per thousand papers, with a floor of 2,
#'   as bibliometrix does? Default `TRUE`. `FALSE` reads it as papers.
#' @param n How many rows of each table are shown when the result is printed or
#'   shown in a document, as everywhere in the package: a whole number of 1 or
#'   more, or `Inf` or `"all"` for every row. Default 20. Every theme is
#'   computed, returned and drawn whatever `n`: the map places each theme
#'   against all the others, so none can be left out of it. The size of the
#'   network is `terms`.
#' @param terms How many terms the network is built from: those with most
#'   papers (the `top_n` of [bibnets::keyword_network()], the `n` of
#'   bibliometrix). A whole number of 2 or more, or `NULL`, `Inf` or `"all"`
#'   for every term. Default 250, as bibliometrix. Up to version 0.2.5 this
#'   was `n`.
#' @param counting,similarity,threshold,min_occur The network, as in
#'   [bibnets::keyword_network()]: how a paper counts (default
#'   `"full"`), the proportion a link is put in (default `"association"`;
#'   `"none"` keeps the counts), the smallest weight kept (default 0) and the
#'   fewest papers a term is read with (default 1).
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top_n` for `terms`. Any other
#'   argument is refused.
#' @param cluster The algorithm of igraph: `"louvain"` (default),
#'   `"leiden"`, `"walktrap"`, `"fast_greedy"`, `"leading_eigen"`,
#'   `"infomap"`, `"spinglass"`, `"edge_betweenness"`, `"optimal"` or
#'   `"none"` (one cluster).
#' @param cluster_on The link weights the clusters are found on: `"count"`
#'   (default, the papers two words share, as bibliometrix) or `"weight"`
#'   (after `counting` and `similarity`).
#' @param resolution The resolution of louvain and leiden, one positive
#'   number. Default `NULL`: bibliometrix's, 1 for louvain and 0.75 for
#'   leiden.
#' @param runs How many seeds the clusters are found from. Default 10.
#' @param seed The first seed, one whole number that an integer holds (up
#'   to 2,147,483,647); the last seed, `seed + runs - 1`, must be one too, or
#'   the call stops with an error of class `scientometrics_bad_input`.
#'   Default 1234, as bibliometrix.
#' @param label_weight The weight of the share of papers against the
#'   PageRank in a word's score, from 0 to 1. Default 0.5, bibliometrix's
#'   `alpha`.
#' @param n_labels How many words `label` joins. Default 1.
#' @param assign_threshold The least share a paper is assigned to a theme
#'   with, above 0 and at most 1. Default 0.5.
#' @param synonyms Terms to write as one before the network is built: a data
#'   frame (or an `.xlsx` or `.csv` file) with columns `from` and `to`, or
#'   strings in bibliometrix's form, `"TERM;SYNONYM 1;SYNONYM 2"`. Default
#'   `NULL`: none. Applied before `remove`; a message counts the synonyms
#'   found.
#' @param size The largest bubble of the figure, relative (bibliometrix's
#'   `size`). Default 0.5.
#' @param repel Keep the labels of the figure apart (with ggrepel when it is
#'   installed)? Default `TRUE`.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. [get_results()] gives its tables by
#'   name, each a data frame:
#'   * `get_results(x, "themes")` (also `as.data.frame(x)`): one row per
#'     theme, most papers first: `cluster` (its number), `name`, `label`,
#'     `words` (its kept words), `frequency` (the sum of their papers),
#'     `centrality`, `density`, `rank_centrality`, `rank_density` (average
#'     ranks, 1 = lowest), `quadrant` (`"motor"`, `"niche"`, `"emerging or
#'     declining"` or `"basic"`) and `seed_stability`.
#'   * `get_results(x, "words")`: one row per word of the network: `word`,
#'     `cluster`, `name` (of its theme; both `NA` for a cluster whose words
#'     are all left out), `papers`, `share_of_cluster`, `pagerank`, `score`
#'     and `kept` (has `min_freq` papers).
#'   * `get_results(x, "links")`: one row per link of the network: `from`,
#'     `to`, `weight`, `count` (as bibnets returns them), `from_cluster`,
#'     `to_cluster`, `kept` (both ends kept) and `within` (both ends in one
#'     theme).
#'   * `get_results(x, "papers")`: one row per paper: `paper` (its row),
#'     `label` (`SR`), `doi`, `year`, `citations`, `terms` (its kept words),
#'     `pagerank` (theirs, summed), `cluster`, `name` and `share` (`NA` when
#'     not assigned).
#'   * `get_results(x, "shares")`: one row per paper and theme it has words
#'     of: `paper`, `cluster`, `name` and `share` (the shares of a paper add
#'     to 1).
#'   * `get_results(x, "stability")`: one row per run: `run`, `seed`,
#'     `clusters`, `modularity`, `adjusted_rand` and `nmi` (agreement with
#'     the kept partition) and `kept`.
#'
#'   `plot(x)` draws the map. Raises `scientometrics_bad_input` for a bad
#'   `data` or argument (`terms` below 2 among them), a missing column, bad
#'   `synonyms`, no paper with two terms, a network of fewer than two terms
#'   or without links, and no word with `min_freq` papers;
#'   `scientometrics_missing_package` without bibnets or igraph. A `cluster`
#'   that is not one of the names is refused with `scientometrics_bad_input`, and an unknown
#'   `counting` or `similarity` by bibnets.
#'
#' @references
#' Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008).
#' Fast unfolding of communities in large networks. *Journal of Statistical
#' Mechanics: Theory and Experiment*, 2008(10), P10008.
#' \doi{10.1088/1742-5468/2008/10/P10008}
#'
#' Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual Web
#' search engine. *Computer Networks and ISDN Systems*, 30(1-7), 107-117.
#' \doi{10.1016/S0169-7552(98)00110-X}
#'
#' Callon, M., Courtial, J. P., & Laville, F. (1991). Co-word analysis as a
#' tool for describing the network of interactions between basic and
#' technological research: The case of polymer chemistry. *Scientometrics*,
#' 22(1), 155-205. \doi{10.1007/BF02019280}
#'
#' Cobo, M. J., Lopez-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
#' (2011). An approach for detecting, quantifying, and visualizing the
#' evolution of a research field: A practical application to the Fuzzy Sets
#' Theory field. *Journal of Informetrics*, 5(1), 146-166.
#' \doi{10.1016/j.joi.2010.10.002}
#'
#' Traag, V. A., Waltman, L., & van Eck, N. J. (2019). From Louvain to
#' Leiden: Guaranteeing well-connected communities. *Scientific Reports*, 9,
#' 5233. \doi{10.1038/s41598-019-41695-z}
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
#'   get_results(themes, "words")
#'   get_results(themes, "papers")
#'   # The raw counts in place of the association strength.
#'   counted <- theme_map(papers, min_freq = 1, per_thousand = FALSE, similarity = "none")
#'   get_results(counted, "themes")
#'   plot(themes)
#' }
#' @seealso [theme_evolution()] for the themes period by period,
#'   [theme_structure()] for a map of the terms by correspondence
#'   analysis, [networks()] and [network_of()] for the keyword
#'   network, [keyword_clean()] to merge spellings first.
#' @export
theme_map <- function(data, plus = FALSE, column = NULL, min_freq = 5,
                         per_thousand = TRUE, n = 20, terms = 250, counting = "full", similarity = "association",
                         threshold = 0, min_occur = 1L, cluster = c("louvain", "leiden", "walktrap", "fast_greedy", "leading_eigen", "infomap",
                                     "spinglass", "edge_betweenness", "optimal", "none"), cluster_on = c("count", "weight"),
                         resolution = NULL, runs = 10, seed = 1234, label_weight = 0.5, n_labels = 1,
                         assign_threshold = 0.5, synonyms = NULL, size = 0.5, repel = TRUE, sep = ";", span = NULL,
                         remove = NULL, ...) {
  earlier <- .earlier_arguments(list(...), c(top_n = "terms"), if (!missing(terms)) "terms")$now
  if ("terms" %in% names(earlier)) terms <- earlier$terms
  # `n` is the rows shown, kept on the result by .bb_result(); the network is as large as `terms` says.
  n <- .bb_n(n)
  top_n <- .tm_terms_admitted(terms)
  what <- .bb_plus_field(plus)
  cluster <- .bb_arg(cluster)
  cluster_on <- .bb_arg(cluster_on)
  .tm_check_arguments(min_freq, per_thousand, cluster_on, resolution, runs, seed, label_weight, n_labels,
                      assign_threshold, size, repel)
  ready <- .tm_prepare(data, what, column, sep, span, remove, synonyms, "theme_map")
  map <- .tm_map(ready$data, ready$column, sep, min_freq, per_thousand, counting, similarity, threshold, min_occur,
                 top_n, cluster, cluster_on, resolution, runs, seed, label_weight, n_labels, assign_threshold,
                 "theme_map")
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
.tm_links <- function(before, after, period_before, period_after, lineage_weight) {
  a <- before$words[before$words$kept, , drop = FALSE]
  b <- after$words[after$words$kept, , drop = FALSE]
  sized <- \(words) data.frame(cluster = sort(unique(words$cluster)),
                               len = tabulate(words$cluster)[sort(unique(words$cluster))],
                               tot = as.vector(rowsum(words$papers, words$cluster, reorder = TRUE)),
                               pr = as.vector(rowsum(words$pagerank, words$cluster, reorder = TRUE)))
  size_a <- sized(a)
  size_b <- sized(b)
  shared <- merge(a[c("word", "cluster", "papers", "pagerank")], b[c("word", "cluster", "papers", "pagerank")],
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
  links$inc_weighted <- links$occurrences / pmin(of_a$tot, of_b$tot)
  links$stability <- links$shared / (of_a$len + of_b$len - links$shared)
  links$pagerank_index <- sqrt(sum_by(shared$pagerank_a * shared$pagerank_b) / (of_a$pr * of_b$pr))
  links$lineage_strength <- lineage_weight * links$inc_weighted + (1 - lineage_weight) * links$pagerank_index
  links[order(links$from, -links$inc_weighted, links$to, method = "radix"), , drop = FALSE]
}

#' Follow the themes of a field from one period to the next
#'
#' @description
#' `theme_evolution()` cuts the papers into periods at `years`, maps the
#' themes of each period with [theme_map()], and links each theme of a
#' period to the themes of the next period that share words with it. It
#' answers which themes continue, split, merge or vanish over time, with the
#' measures of `bibliometrix::thematicEvolution()`: the inclusion index, the weighted inclusion index, the stability
#' index and the PageRank index (Cobo et al., 2011). It also sets the whole
#' keyword vocabulary of consecutive periods side by side.
#'
#' @details
#' **The periods** are those of bibliometrix: from the first year to the
#' first of `years`, then from each of `years` (excluded) to the next
#' (included), and from the last of `years` (excluded) to the last year.
#' Papers without a year are left out, and a message says how many. Each
#' period is mapped on its own papers, with the arguments of
#' [theme_map()]; with `per_thousand = TRUE`, `min_freq` is read per
#' thousand papers of the period (bibliometrix's `minFreq`, default 2).
#'
#' **The links.** Two themes of consecutive periods are linked when their
#' kept words share at least one word. For themes `A` and `B` with `k` words
#' in common (Cobo et al., 2011):
#' * `inclusion` = `k / min(|A|, |B|)`, the words in common over the words
#'   of the smaller theme;
#' * `inc_weighted` = the sum over the shared words of the smaller of their
#'   papers in the two periods, over the smaller of the two themes' papers;
#' * `stability` = `k / (|A| + |B| - k)`, the Jaccard index of the two sets
#'   of words;
#' * `pagerank_index` = `sqrt(sum(p_a p_b) / (P_A P_B))`, with `p_a`, `p_b`
#'   the PageRank of a shared word in each period and `P_A`, `P_B` the
#'   summed PageRank of the kept words of each theme, as bibliometrix
#'   computes it;
#' * `lineage_strength` = `lineage_weight * inc_weighted + (1 -
#'   lineage_weight) * pagerank_index`, which bibliometrix draws the flows
#'   by.
#'
#' **The vocabulary.** The table `"overlap"` is the overlapping map of Cobo
#' et al. (2011, section 3.3) as a table: for each pair of consecutive
#' periods, the distinct keywords of each (all of them, read in capitals,
#' not only those kept for the maps), those of both, of the first only and
#' of the second only, and the stability index of Small (1977) and Braam et
#' al. (1991), `shared / (keywords_from + keywords_to - shared)`. One that
#' rises says the field consolidates its terminology.
#'
#' **The figure** draws the links as flows of width `flow` (default
#' `lineage_strength`, as bibliometrix's `plotThematicEvolution()`) between
#' the themes of each period, drawn as blocks as tall as the larger of their
#' flows in and out; flows below `min_flow` are not drawn, nor a theme
#' without a flow. bibliometrix also colours lineages of themes (its
#' `assignEvolutionColors()`); that colouring is for the eye only, not a
#' measure, and is not built here: each block is named instead.
#'
#' @inheritParams theme_map
#' @param n How many rows of each table are shown when the result is printed or
#'   shown in a document: a whole number of 1 or more, or `Inf` or `"all"` for
#'   every row. Default 20. Every link is computed, returned and drawn whatever
#'   `n`; a theme takes one row per link it has, so the table of links is
#'   longer than the number of themes. The size of the network of each period
#'   is `terms`.
#' @param years The years that cut the periods: one or more, increasing,
#'   each from the first year of the papers to the year before the last.
#' @param min_freq The fewest papers a word is kept with in each period.
#'   Default 2, per thousand papers of the period.
#' @param lineage_weight The weight of `inc_weighted` against
#'   `pagerank_index` in `lineage_strength`, from 0 to 1. Default 0.5.
#' @param flow The measure the figure draws the flows by:
#'   `"lineage_strength"` (default), `"inc_weighted"`, `"inclusion"`,
#'   `"stability"` or `"pagerank_index"`.
#' @param min_flow Flows weaker than this are not drawn, 0 or more. Default
#'   0: all.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. [get_results()] gives its tables by
#'   name, each a data frame:
#'   * `get_results(x, "evolution")` (also `as.data.frame(x)`): one row per
#'     link between a theme of a period and a theme of the next:
#'     `period_from`, `from` (the theme's `cluster` in that period),
#'     `period_to`, `to`, `from_name`, `to_name`, `shared` (words in common),
#'     `words` (them, joined by `"; "`), `occurrences` (the sum of the
#'     smaller papers of each shared word), `inclusion`, `inc_weighted`,
#'     `stability`, `pagerank_index` and `lineage_strength`.
#'   * `get_results(x, "periods")`: one row per period: `period`, `first`,
#'     `last` (years), `papers`, `keywords` (all the distinct keywords of the
#'     period), `themes`, and the themes of each kind: `motor`, `niche`,
#'     `emerging_or_declining` and `basic`.
#'   * `get_results(x, "themes")`, `"words"`, `"papers"` and `"stability"`:
#'     the tables of [theme_map()] for every period, stacked, with a first
#'     column `period`.
#'   * `get_results(x, "overlap")`: one row per pair of consecutive periods:
#'     `period_from`, `period_to`, `keywords_from`, `keywords_to`, `shared`
#'     (keywords of both), `discontinued` (of the first only), `new` (of the
#'     second only), `stability` and `percent_new` (of the keywords of the
#'     second period).
#'
#'   `plot(x)` draws the flows. Raises `scientometrics_bad_input` for a bad
#'   `data` or argument, `years` that are not increasing or not inside the
#'   years of the papers, data without years, a period without a theme or with
#'   fewer than two terms, and
#'   no theme of a period sharing a word with a theme of the next;
#'   `scientometrics_missing_package` without bibnets or igraph. A `flow` or
#'   `cluster` that is not one of the names is refused with `scientometrics_bad_input`.
#'
#' @references
#' Braam, R. R., Moed, H. F., & van Raan, A. F. J. (1991). Mapping of science
#' by combined co-citation and word analysis. II: Dynamical aspects. *Journal
#' of the American Society for Information Science*, 42(4), 252-266.
#' \doi{10.1002/(SICI)1097-4571(199105)42:4<252::AID-ASI2>3.0.CO;2-G}
#'
#' Cobo, M. J., Lopez-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
#' (2011). An approach for detecting, quantifying, and visualizing the
#' evolution of a research field: A practical application to the Fuzzy Sets
#' Theory field. *Journal of Informetrics*, 5(1), 146-166.
#' \doi{10.1016/j.joi.2010.10.002}
#'
#' Small, H. G. (1977). A co-citation model of a scientific specialty: A
#' longitudinal study of collagen research. *Social Studies of Science*,
#' 7(2), 139-166. \doi{10.1177/030631277700700202}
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
#'   get_results(evolution, "periods")
#'   get_results(evolution, "overlap")
#'   plot(evolution)
#' }
#' @seealso [theme_map()] for the map of one period, [keyword_trends()] for the
#'   keywords year by year.
#' @export
theme_evolution <- function(data, years, plus = FALSE, column = NULL, min_freq = 2,
                               per_thousand = TRUE, n = 20, terms = 250, counting = "full", similarity = "association",
                               threshold = 0, min_occur = 1L, cluster = c("louvain", "leiden", "walktrap", "fast_greedy", "leading_eigen", "infomap",
                                     "spinglass", "edge_betweenness", "optimal", "none"),
                               cluster_on = c("count", "weight"), resolution = NULL, runs = 10, seed = 1234,
                               label_weight = 0.5, n_labels = 1, assign_threshold = 0.5, lineage_weight = 0.5,
                               flow = c("lineage_strength", "inc_weighted", "inclusion", "stability", "pagerank_index"),
                               min_flow = 0, synonyms = NULL, size = 0.5, repel = TRUE, sep = ";", span = NULL,
                               remove = NULL, ...) {
  earlier <- .earlier_arguments(list(...), c(top_n = "terms"), if (!missing(terms)) "terms")$now
  if ("terms" %in% names(earlier)) terms <- earlier$terms
  # `n` is the rows shown, kept on the result by .bb_result(); the network of each period is as large as `terms` says.
  n <- .bb_n(n)
  top_n <- .tm_terms_admitted(terms)
  what <- .bb_plus_field(plus)
  cluster <- .bb_arg(cluster)
  cluster_on <- .bb_arg(cluster_on)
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
    .tm_links(maps[[k]], maps[[k + 1L]], names_of[k], names_of[k + 1L], lineage_weight)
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
