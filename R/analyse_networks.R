# networks(): one verb that builds a bibliometric network with bibnets, any kind of node and any kind of
# link bibnets has, and describes it: how it was built, the network as a whole, each node, its communities and,
# when asked, the same network period by period.

# ---- what can be built ----------------------------------------------------------------------------------------

# The kinds of link bibnets builds for each kind of node; the first is the default.
.an_types <- list(
  authors = c("collaboration", "coupling", "co_citation", "equivalence"),
  keywords = "co_occurrence",
  keywords_plus = "co_occurrence",
  countries = c("collaboration", "coupling", "equivalence"),
  institutions = c("collaboration", "coupling", "equivalence"),
  sources = c("coupling", "co_citation", "equivalence"),
  references = c("co_citation", "equivalence"),
  documents = c("coupling", "citation", "equivalence")
)

.an_columns <- c(authors = "AU", keywords = "DE", keywords_plus = "ID", countries = "AU_CO", institutions = "AU_UN",
                 sources = "SO", references = "CR", documents = "CR")

# The kinds of node whose entries can be weighted by their place in the paper.
.an_attention <- c("authors", "keywords", "keywords_plus", "countries", "institutions")

# Two nodes are linked when ...: the link in words.
.an_link_words <- function(what, type) {
  one <- c(authors = "authors", keywords = "keywords", keywords_plus = "keywords", countries = "countries",
           institutions = "institutions", sources = "sources", references = "cited references",
           documents = "papers")[[what]]
  words <- switch(
    type,
    collaboration = "two %s are linked when they are on the same paper",
    co_occurrence = "two %s are linked when they are on the same paper",
    coupling = "two %s are linked when their papers cite the same reference",
    co_citation = if (what == "authors") {
      "two %s are linked when a paper cites both, each as the first author of a reference"
    } else "two %s are linked when a paper cites both",
    citation = "a paper is linked to each paper of the data it cites",
    equivalence = "two %s are linked by how alike their profiles are (cosine)"
  )
  if (grepl("%s", words, fixed = TRUE)) sprintf(words, one) else words
}

# The methods that weigh an author by the place on the byline: for the collaboration of authors only.
.an_by_place <- c("harmonic", "arithmetic", "geometric", "adaptive_geometric", "golden", "first", "last", "first_last",
                  "position_weighted")

# What `counting` does, in words. A coupling network counts shared references, the others shared papers, and
# bibnets computes "fractional" and "paper" differently for the two.
.an_counting_words <- function(counting, type) {
  coupled <- type == "coupling"
  known <- c(
    full = if (coupled) "each shared reference adds 1 to a link" else "each paper adds 1 to a link",
    fractional = if (coupled) "the shared references in proportion to the reference lists of the two ends"
                 else "a paper with n entries adds 1/(n - 1) to each of its links",
    paper = if (coupled) "the shared references in proportion to the reference lists of the two ends"
            else "a paper with n entries adds 2/(n(n - 1)) to each of its links, 1 in all",
    strength = if (coupled) "a shared reference adds less the more papers cite it"
               else "an entry on many papers adds less; as bibnets defines it",
    harmonic = "the credit of an author falls with the place on the byline as 1, 1/2, 1/3; a link gets the product of its two ends",
    arithmetic = "the credit of an author falls evenly with the place on the byline; a link gets the product of its two ends",
    geometric = "the credit of an author halves with each place on the byline; a link gets the product of its two ends",
    adaptive_geometric = "the credit of an author falls with the place on the byline, as bibnets defines it",
    golden = "the credit of an author falls with the place on the byline, as bibnets defines it",
    first = "only the first author has credit, so no two authors of a paper are linked",
    last = "only the last author has credit, so no two authors of a paper are linked",
    first_last = "the first and the last author have more credit than the others, as bibnets defines it",
    position_weighted = "the credit of an author is the weight given to the place on the byline"
  )
  if (counting %in% names(known)) known[[counting]] else "as bibnets defines it"
}

.an_similarity_words <- function(similarity) {
  known <- c(
    none = "the weight of a link is the count as it is",
    association = "the count divided by the product of the papers of the two ends",
    cosine = "the count divided by the square root of the product of the papers of the two ends",
    jaccard = "the count divided by the papers that have either end",
    inclusion = "the count divided by the papers of the smaller end",
    equivalence = "the count squared, divided by the product of the papers of the two ends"
  )
  if (similarity %in% names(known)) known[[similarity]] else "as bibnets defines it"
}

# ---- the data bibnets needs ---------------------------------------------------------------------------------

# One list entry per paper: for each of its references, what `read` reads in it (its first author, its source),
# each value once per paper and those that cannot be read left out.
.an_cited <- function(data, sep, read) {
  cited <- .rf_split(data$CR, sep)
  distinct <- unique(cited$reference)
  value <- read(distinct)[match(cited$reference, distinct)]
  read_in <- !is.na(value) & nzchar(value)
  keep <- read_in & !duplicated(paste(cited$paper, value))
  list(cited = unname(split(value[keep], factor(cited$paper[keep], levels = seq_len(nrow(data))))),
       references = nrow(cited), read = sum(read_in))
}

# The papers as bibnets needs them for this kind of link, with what was done to them in words (`note`).
.an_prepare <- function(data, what, type, column, sep, by) {
  note <- NULL
  label <- NULL
  uses_references <- type %in% c("coupling", "co_citation", "citation") || what %in% c("references", "documents")
  if (uses_references) {
    .bb_needs(data, "CR")
    # bibnets reads the references of the citing papers in a column of this name.
    data$references <- data$CR
  }
  if (what == "authors" && type == "co_citation" && !"cited_first_authors" %in% names(data)) {
    found <- .an_cited(data, sep, \(reference) .rf_parse(reference)$first_author)
    data$cited_first_authors <- found$cited
    note <- sprintf("the first author was read in %s of %s references (%.1f%%)", format(found$read, big.mark = ","),
                    format(found$references, big.mark = ","), 100 * found$read / max(found$references, 1L))
  }
  if (what == "sources" && type == "co_citation" && !"cited_journals" %in% names(data)) {
    found <- .an_cited(data, sep, .ct_sources)
    data$cited_journals <- found$cited
    note <- sprintf("the source was read in %s of %s references (%.1f%%)", format(found$read, big.mark = ","),
                    format(found$references, big.mark = ","), 100 * found$read / max(found$references, 1L))
  }
  if (what == "documents") {
    ids <- .ct_ids(data, NULL, "analyse_networks")
    label <- stats::setNames(if ("SR" %in% names(data)) as.character(data$SR) else ids, ids)
    data$id <- ids
  }
  if (what == "documents" && type == "citation") {
    handed <- .ct_bibnets_data(data, "references", by, sep, TRUE, NULL, "analyse_networks")
    matched <- handed$papers
    matched$PY <- matched$year
    note <- "each reference was matched to the paper of the data it cites, as reference_match() does"
    data <- matched
  }
  list(data = data, note = note, label = label)
}

# A function of the papers that returns the links, built by the bibnets function of this kind of node.
.an_builder <- function(what, type, column, grammar, attention, reduce, more, by_column = NULL) {
  shared <- c(grammar, more)
  typed <- c(list(type = type), shared)
  with_attention <- \(arguments) if (is.null(attention)) arguments else c(arguments, list(attention = attention))
  build <- if (!is.null(by_column)) {
    \(papers) do.call(bibnets::conetwork, c(list(papers, field = column, by = by_column), shared))
  } else switch(
    what,
    authors = \(papers) do.call(bibnets::author_network, c(list(papers, authors = column), with_attention(typed),
                                                           list(references_sep = grammar$sep))),
    keywords = ,
    keywords_plus = \(papers) do.call(bibnets::keyword_network, c(list(papers, keywords = column), with_attention(shared))),
    countries = \(papers) do.call(bibnets::country_network, c(list(papers, countries = column), with_attention(typed),
                                                              list(references_sep = grammar$sep))),
    institutions = \(papers) do.call(bibnets::institution_network,
                                     c(list(papers, affiliations = column), with_attention(typed),
                                       list(references_sep = grammar$sep))),
    sources = \(papers) do.call(bibnets::source_network, c(list(papers, journal = column), typed,
                                                           list(references_sep = grammar$sep))),
    references = \(papers) do.call(bibnets::reference_network, c(list(papers, references = column), typed)),
    documents = if (type == "citation") {
      \(papers) do.call(bibnets::document_network, c(list(papers, type = "citation", top_n = grammar$top_n), more))
    } else {
      \(papers) do.call(bibnets::document_network, c(list(papers, references = column), typed))
    }
  )
  if (is.null(reduce)) return(build)
  \(papers) .an_reduce(build(papers), reduce)$links
}

# The links left by bibnets::prune() (each node's heaviest links) and bibnets::filter_top() (the nodes with most
# links), in that order, and how many each left.
.an_reduce <- function(links, reduce) {
  kept <- c(built = nrow(links))
  if (!is.null(reduce$prune) && nrow(links) > 0L) {
    links <- bibnets::prune(links, top_n = reduce$prune)
    kept <- c(kept, prune = nrow(links))
  }
  if (!is.null(reduce$filter_top) && nrow(links) > 0L) {
    links <- bibnets::filter_top(links, reduce$filter_top)
    kept <- c(kept, filter_top = nrow(links))
  }
  list(links = links, kept = kept)
}

# ---- the verb -------------------------------------------------------------------------------------------------

# The words for a number of layers: a network of two kinds of node is bipartite.
.an_partite <- function(layers) {
  if (layers == 2L) "bipartite" else if (layers == 3L) "tripartite" else sprintf("%d-partite", layers)
}

# A multipartite network: one layer per kind of node, in the order given, and a link between two entries of
# neighbouring layers for every paper that holds both. `top_n` entries of each layer are kept, the most frequent
# (one number for all layers, or one per layer). The counts are those of keyword_cooccurrence().
.an_multipartite <- function(data, layers, top_n, measures, sep, span, remove, threshold = 0) {
  known <- .ff_fields
  if (anyNA(layers) || !all(layers %in% known)) {
    .bad_input(sprintf("the kinds of node of a network of several kinds must be among %s",
                       paste(dQuote(known, FALSE), collapse = ", ")))
  }
  if (anyDuplicated(layers) > 0L) .bad_input("each kind of node is one layer: name it once")
  if (!(is.numeric(top_n) && length(top_n) %in% c(1L, length(layers)) && !anyNA(top_n) && all(top_n >= 1) &&
        all(top_n == round(top_n)))) {
    .bad_input("`n` must be one whole number of entries for every layer, or one for each layer")
  }
  if (!(is.null(measures) || is.character(measures))) .bad_input("`measures` must be names of centralities of cograph, or NULL")
  if (!(is.numeric(threshold) && length(threshold) == 1L && !is.na(threshold))) .bad_input("`threshold` must be one number")
  .bb_one_string(sep, "sep")
  .bb_needs_package("bibnets", "networks()")
  .bb_needs_package("cograph", "networks()")
  kept <- rep_len(top_n, length(layers))
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  # A layer is read where the network of that kind alone is read: the countries of every author of a paper,
  # not the country of the first.
  read <- lapply(layers, \(layer) {
    how <- .ff_field(layer)
    if (identical(layer, "countries")) how$column <- .an_columns[["countries"]]
    how
  })
  quiet <- .bb_remove_quiet(remove)
  # What `remove` leaves out is said once per layer, where the entries of the layer are ranked.
  ranked <- Map(\(layer, how, n) {
    counted <- .bb_table(data, how$what, how$column, sep, remove, "networks", only_found = TRUE)
    shown <- min(n, length(counted$name))
    data.frame(layer = rep(layer, shown), name = counted$name[seq_len(shown)], papers = counted$papers[seq_len(shown)],
               stringsAsFactors = FALSE)
  }, layers, read, kept)
  steps <- seq_len(length(layers) - 1L)
  flows <- lapply(steps, \(i) {
    pairs <- as.data.frame(.cooccurrence(data, what = read[[i]]$what, by = read[[i + 1L]]$what, n = kept[i],
                                        column = read[[i]]$column, by_column = read[[i + 1L]]$column, sep = sep,
                                        remove = quiet, by_n = kept[i + 1L]))
    data.frame(from_layer = rep(layers[i], nrow(pairs)), from = pairs$name, to_layer = rep(layers[i + 1L], nrow(pairs)),
               to = pairs$by, weight = pairs$papers, stringsAsFactors = FALSE)
  })
  links <- do.call(rbind, flows)
  if (nrow(links) == 0L) .bad_input("no paper holds entries of two neighbouring layers: the network has no link")
  links <- links[links$weight >= threshold, , drop = FALSE]
  if (nrow(links) == 0L) .bad_input(sprintf("no link has a weight of %s or more", format(threshold)))
  entries <- do.call(rbind, unname(ranked))
  # A name is a node once per layer: a name of two layers is told apart by its layer.
  twice <- entries$name %in% entries$name[duplicated(entries$name)]
  entries$id <- ifelse(twice, sprintf("%s (%s)", entries$name, gsub("_", " ", entries$layer, fixed = TRUE)), entries$name)
  id_of <- \(layer, name) entries$id[match(paste(layer, name, sep = "\r"), paste(entries$layer, entries$name, sep = "\r"))]
  links$from_id <- id_of(links$from_layer, links$from)
  links$to_id <- id_of(links$to_layer, links$to)
  linked <- entries$id %in% c(links$from_id, links$to_id)
  if (any(!linked)) {
    message(sprintf("networks: %d of %d entries have no link to a neighbouring layer and are not nodes",
                    sum(!linked), nrow(entries)))
  }
  entries <- entries[linked, , drop = FALSE]
  edges <- data.frame(from = links$from_id, to = links$to_id, weight = links$weight, count = links$weight,
                      stringsAsFactors = FALSE)
  made <- bibnets::to_cograph(edges, nodes = data.frame(id = entries$id, layer = entries$layer, papers = entries$papers,
                                                        stringsAsFactors = FALSE))
  described <- gsub("_", " ", layers, fixed = TRUE)
  made$meta$construction <- data.frame(
    step = c("papers", "layers", "link", if (threshold > 0) "threshold", "kept"),
    setting = c(format(nrow(data), big.mark = ","), paste(layers, collapse = ", "), "shared papers", if (threshold > 0) format(threshold),
                paste(sprintf("n = %s", format(kept)), collapse = ", ")),
    meaning = c("the papers read", sprintf("one layer for each kind of node, in this order: %s", paste(described, collapse = ", ")),
                "two entries of neighbouring layers are linked by the papers that hold both; the weight is that number of papers",
                if (threshold > 0) sprintf("a link is kept at a weight of %s or more", format(threshold)),
                "the entries on most papers of each layer; an entry with no link to a neighbouring layer is not a node"),
    stringsAsFactors = FALSE)
  made$meta$layers <- layers
  # One table of flows per pair of neighbouring layers, rows the entries of the first, for the alluvial diagram.
  made$meta$flows <- lapply(steps, \(i) {
    step <- links[links$from_layer == layers[i], , drop = FALSE]
    rows <- intersect(entries$id[entries$layer == layers[i]], step$from_id)
    columns <- intersect(entries$id[entries$layer == layers[i + 1L]], step$to_id)
    flow <- matrix(0, length(rows), length(columns), dimnames = list(rows, columns))
    flow[cbind(match(step$from_id, rows), match(step$to_id, columns))] <- step$weight
    flow
  })
  style <- .an_style(made, edges, FALSE)
  made$meta$splot <- list(renderer = "network", defaults = style)
  made$meta$properties <- .an_properties(made)
  if (!is.null(measures)) {
    # A stronger tie is a shorter way, as in a network of one kind of node.
    measured <- suppressMessages(cograph::centrality(made, measures = measures, invert_weights = TRUE))
    nodes <- cograph::get_nodes(made)
    nodes[setdiff(names(measured), "node")] <- measured[match(nodes$label, measured$node), setdiff(names(measured), "node"),
                                                        drop = FALSE]
    made <- cograph::set_nodes(made, nodes)
  }
  made$meta$title <- sprintf("Network of %s (%s): %s nodes, %s links", paste(described, collapse = ", "),
                             .an_partite(length(layers)), format(cograph::n_nodes(made), big.mark = ","),
                             format(cograph::n_edges(made), big.mark = ","))
  class(made) <- c("scientometrics_network", class(made))
  made
}


#' Construct and measure a bibliometric network
#'
#' @description
#' A bibliometric network links the entries of a literature: authors, keywords,
#' countries, institutions, sources, cited references or papers. `networks()`
#' constructs networks of collaboration, co-occurrence, bibliographic coupling,
#' co-citation, citation and equivalence, and estimates the centrality of the
#' nodes and the properties of the network. The networks are built with bibnets and
#' measured with cograph.
#'
#' @section Links:
#' `type` defines the link between two nodes. The first type in each row is the
#' default.
#'
#' | `network` | `type` |
#' |---|---|
#' | `"authors"` | `"collaboration"`, `"coupling"`, `"co_citation"`, `"equivalence"` |
#' | `"keywords"`, `"keywords_plus"` | `"co_occurrence"` |
#' | `"countries"`, `"institutions"` | `"collaboration"`, `"coupling"`, `"equivalence"` |
#' | `"sources"` | `"coupling"`, `"co_citation"`, `"equivalence"` |
#' | `"references"` | `"co_citation"`, `"equivalence"` |
#' | `"documents"` | `"coupling"`, `"citation"`, `"equivalence"` |
#'
#' * **Collaboration** and **co-occurrence**: both entries are on the same paper.
#' * **Coupling**: both entries cite the same reference. The
#'   references of all papers of an author, source, country or institution are
#'   pooled, and each counts once.
#' * **Co-citation**: one paper cites both entries. Cited authors are
#'   the first authors of the references. Cited
#'   authors and sources are read from the text of the references.
#' * **Citation**: a directed link from a paper to each paper of the data that it
#'   cites, with weight 1. References are matched to papers as in
#'   [reference_match()].
#' * **Equivalence**: the cosine, defined under Normalisation, of the full counts of
#'   collaboration (authors, countries, institutions), co-citation (references) or
#'   coupling (sources, documents).
#'
#' With `by`, two entries are linked by the distinct entries of another field on
#' their papers, such as authors by shared keywords.
#'
#' @section Counting:
#' Let \eqn{b_{ki} = 1}{b_ki = 1} when entry \eqn{i} is on paper \eqn{k} and 0
#' otherwise, and let \eqn{n_k} be the number of entries on paper \eqn{k}. The weight
#' of a link of collaboration, co-occurrence or co-citation is
#' \deqn{c_{ij} = \sum_k v_k \, b_{ki} b_{kj}, \qquad i \ne j,}{c_ij = sum over k of v_k
#' b_ki b_kj, for i different from j,}
#' where \eqn{v_k} is the contribution of paper \eqn{k} to each of its links:
#' * `"full"`: \eqn{v_k = 1}; \eqn{c_{ij}}{c_ij} is the number of papers with both
#'   entries;
#' * `"fractional"`: \eqn{v_k = 1 / (n_k - 1)}; the links of one entry from one paper
#'   sum to 1;
#' * `"paper"`: \eqn{v_k = 2 / (n_k (n_k - 1))}; the links of one paper sum to 1;
#' * `"strength"`: the full count multiplied by
#'   \eqn{\sqrt{\log(m / s_i) \log(m / s_j)}}{sqrt(log(m / s_i) log(m / s_j))}, for
#'   \eqn{m} papers and \eqn{s_i} papers with entry \eqn{i}.
#'
#' In coupling networks, \eqn{c_{ij}}{c_ij} is the number of shared references under
#' `"full"`. With \eqn{r_i} the number of references of entry \eqn{i}, `"fractional"`
#' and `"paper"` both divide it by \eqn{\sqrt{r_i r_j}}{sqrt(r_i r_j)}. `"strength"`
#' sums \eqn{\log(m / f)}{log(m / f)} over the shared references, where \eqn{f} of the
#' \eqn{m} citing entries cite the reference, and divides the sum by \eqn{r_i r_j}
#' when `similarity = "none"`.
#'
#' With `by`, \eqn{c_{ij}}{c_ij} is the number of shared entries under `"full"`. With
#' \eqn{g_i} the number of distinct entries of the other field on the papers of entry
#' \eqn{i}, `"fractional"` divides it by \eqn{\sqrt{(g_i - 1)(g_j - 1)}}{sqrt((g_i - 1)
#' (g_j - 1))} and `"paper"` by \eqn{\sqrt{g_i (g_i - 1) g_j (g_j - 1)} / 2}{sqrt(g_i
#' (g_i - 1) g_j (g_j - 1)) / 2}, for \eqn{g_i} and \eqn{g_j} above 1. `"strength"` is
#' defined as for coupling.
#'
#' For collaboration of authors, a positional method gives the authors of a paper
#' credits with sum 1 according to their position, and a paper adds the product of
#' the credits of two authors to their link. `"harmonic"` credits are proportional
#' to \eqn{1 / r} for position \eqn{r}, `"arithmetic"` to \eqn{n_k + 1 - r} and
#' `"geometric"` to \eqn{2^{-r}}{2^(-r)}.
#'
#' @section Normalisation:
#' Normalisation expresses a link in proportion to the sizes of both entries. With
#' \eqn{c_{ij}}{c_ij} the weight after counting and \eqn{s_i} the size of entry
#' \eqn{i}, the measures are:
#' * `"association"`: \eqn{c_{ij} / (s_i s_j)}{c_ij / (s_i s_j)};
#' * `"cosine"`: \eqn{c_{ij} / \sqrt{s_i s_j}}{c_ij / sqrt(s_i s_j)};
#' * `"jaccard"`: \eqn{c_{ij} / (s_i + s_j - c_{ij})}{c_ij / (s_i + s_j - c_ij)};
#' * `"inclusion"`: \eqn{c_{ij} / \min(s_i, s_j)}{c_ij / min(s_i, s_j)};
#' * `"equivalence"`: \eqn{c_{ij}^2 / (s_i s_j)}{c_ij^2 / (s_i s_j)}.
#'
#' Under full counting, the size is the number of papers of the entry, the number
#' of distinct references in coupling networks, and the number of distinct entries
#' of the other field with `by`. Under other methods, it is the sum of the
#' contributions of these papers, references or entries. The association strength
#' is proportional to the ratio of the observed count to the count expected under
#' independence, and is recommended for co-occurrence data.
#'
#' @section Centrality:
#' * Degree is the number of links of a node.
#' * Strength is the sum of the weights of its links.
#' * Eigenvector centrality is high for nodes linked to other central nodes.
#' * Betweenness is the number of shortest paths between other nodes that pass
#'   through the node. The length of a link is the
#'   inverse of its weight, so that a strong link is a short distance.
#'
#' @section Periods:
#' With `window`, the same network is constructed for periods of `window` years:
#' * `"fixed"`: consecutive periods from the first year; the last may be shorter;
#' * `"sliding"`: periods that begin every `step` years;
#' * `"cumulative"`: periods from the first year, extended by `step` years.
#'
#' Periods with fewer than two papers or without links are omitted. The `n` entries
#' are selected in each period.
#'
#' @section Networks of several kinds of node:
#' Two or more values of `network`, such as `c("countries", "keywords")`, give a
#' multipartite network with one layer per kind of node, in the order given. Entries
#' of neighbouring layers are linked by the number of papers that contain both.
#' The layers are authors, keywords, Keywords Plus, countries, institutions,
#' sources, `"document_types"` or references. `n` is the number of entries per layer,
#' one value or one per layer (default 15), and the default measures are degree and
#' strength. The arguments `threshold`, `measures`, `plot`, `sep`, `span`, `drop` and
#' `remove` apply; the others are an error.
#'
#' @section Assumptions:
#' * Entries without a link are absent, so the network may have fewer than `n`
#'   nodes.
#' * Eigenvector centrality is 0 outside the component with the largest
#'   eigenvalue.
#' * In a citation network without cycles, eigenvector centrality is 1 for
#'   papers that cite no paper of the network and 0 for the others.
#'
#' @inheritParams keyword_descriptives
#' @param network Kind of node: `"authors"` (default), `"keywords"`,
#'   `"keywords_plus"`, `"countries"`, `"institutions"`, `"sources"`, `"references"` or
#'   `"documents"`, the papers. Two or more kinds give a multipartite network.
#' @param type Type of link, from the table in the section Links. Default `NULL`, the
#'   first type of the kind of node.
#' @param counting Counting method, not applied to citation and equivalence:
#'   * `"full"` (default), `"fractional"`, `"paper"` or `"strength"`;
#'   * positional methods, for collaboration of authors: `"harmonic"`,
#'     `"arithmetic"`, `"geometric"`, `"adaptive_geometric"`, `"golden"`, `"first"`,
#'     `"last"`, `"first_last"` or `"position_weighted"`, as defined in
#'     [bibnets::author_network()]. `"first"` and `"last"` credit one author per
#'     paper and give no links. Other networks of authors use full counting, with a
#'     message.
#' @param similarity Normalisation of the weights, not applied to citation and
#'   equivalence: `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
#'   `"inclusion"` or `"equivalence"`.
#' @param threshold Minimum weight of a link, not applied to citation. Default 0.
#' @param min_occur Minimum number of papers of an entry; for documents, minimum
#'   number of papers that cite a reference. Default 1. Not applied to citation,
#'   with `attention` or with positional counting.
#' @param n Number of entries, those of largest size (section Normalisation): most
#'   papers, or most references in coupling networks; for citation, the papers with
#'   most links. A positive integer, `Inf` or `"all"`. Default 50.
#' @param attention Weight of an entry by its position on the paper: `"proximity"`,
#'   `"lead"`, `"last"` or `"circular"`, as defined in [bibnets::author_network()]. For
#'   authors, keywords, countries and institutions on the same paper; `type` and
#'   `counting` are then not used. Default `NULL`.
#' @param by Field whose shared entries link the nodes, in place of `type`: a kind of
#'   node except `"documents"`, or the name of a column ([bibnets::conetwork()]). Not
#'   for networks of documents. Default `NULL`.
#' @param prune Number of heaviest links retained per node; a positive integer. A
#'   link is retained when among the heaviest of either end, and ties are retained
#'   ([bibnets::prune()]). Default `NULL`, all links.
#' @param filter_top Number of nodes retained, those with most links, after `prune`
#'   ([bibnets::filter_top()]); a positive integer. Default `NULL`, all nodes.
#' @param measures Centralities, as named in [cograph::centrality()]. Default
#'   `"degree"`, `"strength"`, `"eigenvector"` and `"betweenness"`; `NULL` for none.
#'   Betweenness is slow for networks of thousands of nodes.
#' @param plot Whether to draw the network as well, with [plot_network()], or with
#'   [plot_alluvial()] for several kinds of node: `FALSE` (default) or `TRUE`.
#' @param window Number of years per period; a positive integer. Default `NULL`, one
#'   network of all papers.
#' @param step Number of years between the starts (for `"cumulative"`, the ends) of
#'   consecutive periods. Default `NULL`, `window` for fixed periods and 1 otherwise.
#' @param strategy Type of period: `"fixed"` (default), `"sliding"` or `"cumulative"`.
#' @param match_by Fields that match references to papers, for `type = "citation"`:
#'   `"doi"`, `"title"` or both (default), as `by` in [reference_match()].
#' @param column Column of the nodes. Default `NULL`, the column of `network`: `AU`,
#'   `DE`, `ID`, `AU_CO`, `AU_UN`, `SO`, or `CR` for references and documents.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers without
#'   a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an incomplete
#'   year. Default `NULL`.
#' @param remove Entries excluded from the nodes, such as the search terms of the
#'   study; a character vector, or a data frame or file whose first column contains
#'   them. Whole entries are matched, regardless of capitals and spacing. Not for
#'   documents or for references from `cited`. Default `NULL`.
#' @param cited References of papers read without them
#'   (`data_read(path, drop = "references")`): the table of [reference_read()] or
#'   [reference_extract()] read with `id`, matched to `data` by `id`. The table
#'   contains no references of papers without a year. Default `NULL`, the
#'   references in `data`.
#' @param ... Further arguments of the bibnets function that builds the network.
#'
#' @return A `scientometrics_network`, which is also a `cograph_network` and is
#'   accepted by the functions of cograph. With `window`, a list of networks named
#'   by period, such as `"2018-2020"`. [plot_network()] draws the network, and
#'   `plot_network(x, communities = TRUE)` its communities.
#'
#'   `get_results(x, "measures")`, one row per node, highest value of the first
#'   centrality first; absent with `measures = NULL`:
#'   * `node`: the entry; `paper`, the label of the paper, for documents; `layer`
#'     and `papers`, the kind of node and its number of occurrences, for several
#'     kinds of node;
#'   * one column per centrality, by default `degree_all`, `strength_all`,
#'     `eigenvector` and `betweenness`.
#'
#'   `get_results(x, "nodes")`, one row per node: the columns that identify it.
#'
#'   `get_results(x, "edges")`, one row per link:
#'   * `from`, `to`: the nodes;
#'   * `weight`: weight after counting and normalisation;
#'   * `count`: number of shared papers, references or entries.
#'
#'   `get_results(x, "properties")`, one row for the network
#'   ([cograph::network_summary()]):
#'   * `node_count`, `edge_count`, `density`, `component_count`: size, proportion of
#'     possible links present and number of components;
#'   * `diameter`, `mean_distance`: longest and mean shortest path, with the inverse
#'     of the weight as the length of a link;
#'   * `transitivity`, `reciprocity`, `assortativity_degree`, the centralisations and
#'     `min_cut`.
#'
#'   `get_results(x, "construction")`, one row per setting of the network: `step`,
#'   `setting` and `meaning`.
#'
#'   `as.data.frame(x, table = )` hands over the same tables by name; without
#'   `table` it is cograph's: the edges, or the nodes with `what = "nodes"`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid data or argument; a `type` not
#'   available for the kind of node; `by` with `type`, with `attention` or for
#'   documents; missing column; a network without links, also after `prune` and
#'   `filter_top`; no period with a network.
#' * Error `scientometrics_missing_package`: bibnets or cograph is not installed.
#' * Error `cograph_unknown_measure`: unknown centrality.
#' * An unknown `counting` or `similarity` is an error of bibnets, without a class
#'   of this package.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M",
#'          "KIM J;LEE A", "LEE A;PARK S", "KIM J;PARK S"),
#'   DE = c("MOOC;CHATBOT", "MOOC;FEEDBACK", "CHATBOT;MOOC;FEEDBACK", "DASHBOARD;FEEDBACK",
#'          "DASHBOARD;MOOC", "CHATBOT;DASHBOARD"),
#'   PY = 2018:2023
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
#'   authors <- networks(papers, network = "authors")
#'   authors
#'   get_results(authors, "measures")
#'   get_results(authors, "edges")
#'   get_results(authors, "properties")
#'   get_results(authors, "construction")
#'   plot_network(authors, communities = TRUE)
#'   # Each paper adds 1 in all: 1/3 to each link of the paper of three authors.
#'   shared <- networks(papers, network = "authors", counting = "paper")
#'   get_results(shared, "edges")
#'   keywords <- networks(papers, network = "keywords", similarity = "association")
#'   get_results(keywords, "edges")
#'   networks(papers, network = "authors", by = "keywords")
#'   networks(papers, network = "authors", window = 3)
#' }
#' @seealso [plot_network()] to draw the network, [network_of()] for the links
#'   alone, [theme_map()] for the themes of a keyword network;
#'   [bibnets::to_cograph()], [cograph::centrality()],
#'   [cograph::communities()], [cograph::network_summary()].
#' @export
networks <- function(data,
                             network = c("authors", "keywords", "keywords_plus", "countries", "institutions", "sources",
                                         "references", "documents"),
                             type = NULL, counting = "full", similarity = "none", threshold = 0, min_occur = 1L,
                             n = 50, attention = NULL, by = NULL, prune = NULL, filter_top = NULL,
                             measures = c("degree", "strength", "eigenvector", "betweenness"), plot = FALSE, window = NULL, step = NULL,
                             strategy = c("fixed", "sliding", "cumulative"), match_by = c("doi", "title"),
                             column = NULL, sep = ";", span = NULL, remove = NULL, cited = NULL, ...) {
  further <- list(...)
  n_given <- !missing(n)
  top_n <- n
  if (identical(top_n, "all")) top_n <- Inf
  # The kind of node, under the name the rest of the package gives it.
  # Several kinds of node: a bipartite, tripartite or n-partite network of the entries that share a paper.
  if (!missing(network) && is.character(network) && length(network) > 1L) {
    if (!is.null(cited)) .bad_input("`cited` is for a network of one kind of node; a network of several kinds reads the references of the papers")
    # What has no meaning for these links is refused, not passed over.
    given <- c(type = !missing(type), counting = !missing(counting), similarity = !missing(similarity),
               min_occur = !missing(min_occur), attention = !missing(attention), by = !missing(by), prune = !missing(prune),
               filter_top = !missing(filter_top), window = !missing(window), step = !missing(step),
               strategy = !missing(strategy), match_by = !missing(match_by), column = !missing(column))
    unused <- c(names(given)[given], names(further))
    if (length(unused) > 0L) {
      .bad_input(sprintf("a network of several kinds of node has no argument %s", paste(sprintf("`%s`", unused), collapse = ", ")))
    }
    made <- .an_multipartite(data, network, if (!n_given) 15 else top_n,
                             if (missing(measures)) c("degree", "strength") else measures, sep, span, remove, threshold)
    if (!(isTRUE(plot) || isFALSE(plot))) .bad_input("`plot` must be TRUE or FALSE")
    if (plot) print(plot_alluvial(made))
    return(made)
  }
  what <- .bb_arg(network)
  strategy <- .bb_arg(strategy)
  kinds <- .an_types[[what]]
  if (!is.null(by)) {
    # bibnets::conetwork(): the nodes are linked by the entries of another field that they share.
    .bb_one_string(by, "by")
    if (what == "documents") .bad_input("`by` is not for a network of documents")
    if (!is.null(type)) .bad_input("`by` names what links the nodes: give `by` or `type`, not both")
    if (!is.null(attention)) .bad_input("`attention` is not used with `by`")
    type <- paste0("by_", by)
  } else {
    type <- type %||% kinds[1L]
    if (!(is.character(type) && length(type) == 1L && type %in% kinds)) {
      .bad_input(sprintf("`type` for %s must be one of %s", what, paste(dQuote(kinds, FALSE), collapse = ", ")))
    }
  }
  .bb_one_string(counting, "counting")
  .bb_one_string(similarity, "similarity")
  .bb_one_string(sep, "sep")
  if (!is.null(attention)) {
    .bb_one_string(attention, "attention")
    if (!what %in% .an_attention) .bad_input(sprintf("`attention` is not for a network of %s", what))
  }
  if (!(is.null(measures) || is.character(measures))) .bad_input("`measures` must be names of centralities of cograph, or NULL")
  if (!(isTRUE(plot) || isFALSE(plot))) .bad_input("`plot` must be TRUE or FALSE")
  # Every entry is asked for in words, `n = Inf` or `n = "all"`; bibnets takes it as no limit (NULL).
  if (is.null(top_n)) .bad_input("`n` must be a number of entries, such as 50, or Inf or \"all\" for every entry")
  top_n <- .bb_n_network(top_n)
  if (!is.null(prune)) .bb_whole(prune, "prune")
  if (!is.null(filter_top)) .bb_whole(filter_top, "filter_top")
  if (!is.null(window)) .bb_whole(window, "window")
  if (!is.null(step)) .bb_whole(step, "step")
  # bibnets counts the authors by their place on the byline in a collaboration network only; for their other
  # networks it counts "full" without a word, so it is said here.
  place_unused <- what == "authors" && is.null(by) && is.null(attention) && type != "collaboration" && counting %in% .an_by_place
  if (place_unused) {
    message(sprintf("networks: bibnets uses counting = \"%s\" for the collaboration of authors only; for type = \"%s\" it counts \"full\"",
                    counting, type))
  }
  remove <- .bb_remove_list(remove)
  data <- .bb_cited(.bb_check(data), cited, "networks")
  .bb_needs_package("bibnets", "networks()")
  .bb_needs_package("cograph", "networks()")
  data <- .bb_span(data, span)
  column <- column %||% .an_columns[[what]]
  .bb_needs(data, column)
  data <- .bb_country_cells(data, column, sep)
  if (!is.null(window)) .bb_needs(data, "PY")
  if (!is.null(remove)) {
    if (what == "documents") .bad_input("`remove` is not for a network of documents")
    if (is.list(data[[column]])) .bad_input("`remove` is not for the references of `cited`: leave them out of the table")
    data <- .rp_remove(data, column, remove, sep, "analyse_networks", keep_original = FALSE)
  }
  by_column <- if (!is.null(by)) {
    found_column <- if (by %in% setdiff(names(.an_columns), "documents")) .an_columns[[by]] else by
    .bb_needs(data, found_column)
    if (identical(found_column, column)) .bad_input("`by` must be another field than the nodes")
    found_column
  }
  match_by <- if (what == "documents" && type == "citation") .ct_by(match_by) else NULL
  prepared <- .an_prepare(data, what, type, column, sep, match_by)
  # The grammar of bibnets, handed to bibnets as it is given.
  grammar <- list(counting = counting, similarity = similarity, threshold = threshold, min_occur = min_occur,
                  top_n = top_n, sep = sep)
  reduce <- list(prune = prune, filter_top = filter_top)
  directed <- what == "documents" && type == "citation"
  # The links of bibnets as a cograph network that carries how it was built.
  as_network <- \(built, papers) {
    if (nrow(built) == 0L) .bad_input("the network has no link")
    reduced <- .an_reduce(built, reduce)
    if (nrow(reduced$links) == 0L) .bad_input("the network has no link left after `prune` and `filter_top`")
    labelled <- if (!is.null(prepared$label)) {
      data.frame(id = names(prepared$label), paper = unname(prepared$label), stringsAsFactors = FALSE)
    }
    made <- bibnets::to_cograph(reduced$links, nodes = labelled, directed = directed)
    made$meta$construction <- .an_construction(papers, what, type, column, grammar, attention, reduce, reduced$kept,
                                               prepared$note, built, by, by_column, place_unused)
    # How cograph draws it unless told otherwise (cograph's `meta$splot` contract): an argument given to
    # cograph::splot() or plot_network() comes before these, and these before cograph's own defaults.
    made$meta$splot <- list(renderer = "network", defaults = .an_style(made, reduced$links, directed))
    # What cograph measures: the network as a whole, and each node.
    made$meta$properties <- .an_properties(made)
    if (!is.null(measures)) {
      # The centralities of cograph, as columns of the node table: as.data.frame(x, table = "nodes") holds them.
      # A stronger tie is a shorter way: the measures that follow paths read the weight as closeness, as
      # network_measures() does, not as a distance.
      measured <- suppressMessages(cograph::centrality(made, measures = measures, invert_weights = TRUE))
      nodes <- cograph::get_nodes(made)
      nodes[setdiff(names(measured), "node")] <- measured[match(nodes$label, measured$node), setdiff(names(measured), "node"),
                                                          drop = FALSE]
      made <- cograph::set_nodes(made, nodes)
    }
    made$meta$title <- sprintf("Network of %s (%s): %s nodes, %s links", if (what == "documents") "papers" else what,
                               if (is.null(by)) gsub("_", "-", type, fixed = TRUE) else paste("by", by),
                               format(cograph::n_nodes(made), big.mark = ","), format(cograph::n_edges(made), big.mark = ","))
    # A cograph network still, for everything cograph does with one; with tables and a print of its own.
    class(made) <- c("scientometrics_network", class(made))
    made
  }
  build <- .an_builder(what, type, column, grammar, attention, NULL, further, by_column)
  if (is.null(window)) {
    made <- as_network(build(prepared$data), data)
    if (plot) plot_network(made)
    return(made)
  }
  # One network per period, built by bibnets::temporal_network() with the same arguments.
  # The years as whole numbers: bibnets reads a factor by its codes and cuts 2019.9999999 to 2019.
  prepared$data$PY <- .bb_years(prepared$data$PY)
  periods <- bibnets::temporal_network(prepared$data, build, window = window, step = step, strategy = strategy,
                                       time_col = "PY")
  if (length(periods) == 0L) .bad_input("no period of `window` years holds two papers and a link")
  year <- .bb_years(data$PY)
  ends <- lapply(strsplit(names(periods), "-", fixed = TRUE), as.numeric)
  made <- Map(\(built, span) as_network(built, data[!is.na(year) & year >= span[1L] & year <= span[2L], , drop = FALSE]),
              periods, ends)
  # The network of each period is drawn in turn, as the one network is.
  if (plot) invisible(lapply(made, plot_network))
  structure(made, class = c("scientometrics_networks", "list"))
}

#' @noRd
#' @export
print.scientometrics_networks <- function(x, ...) {
  titles <- vapply(unclass(x), \(network) cograph::get_meta(network)$title %||% "", character(1))
  cat(sprintf("Networks of %d periods\n", length(titles)))
  cat(sprintf("  %-*s  %s", max(nchar(names(titles))), names(titles), titles), sep = "\n")
  cat("\nOne period: x[[\"", names(titles)[1L], "\"]]\n", sep = "")
  invisible(x)
}

# The style of a bibliometric network for cograph::splot(): cograph's defaults suit a network of a few nodes with
# their names inside them, and here there are tens of nodes with long names.
.an_style <- function(network, links, directed) {
  nodes <- cograph::get_nodes(network)
  style <- list(
    layout = "gephi",
    # a node as large as the weight of its links, or as the times it is cited
    scale_nodes_by = if (directed) "indegree" else "strength", node_size_range = c(1, 4),
    # a paper is named by its short reference, not by its number; bibnets writes every other name in capitals,
    # and it is shown capitalised ("Machine Learning", "NLP"); a long name is cut
    labels = if ("paper" %in% names(nodes)) nodes$paper else .bb_title_case(nodes$label), label_abbrev = 28,
    label_size = 0.6, label_position = "below",
    edge_color = "grey60", edge_alpha = 1,
    # or a weight below 0.01 (a similarity) is drawn as no link
    weight_digits = 6)
  if (directed) style$arrow_size <- 0.4
  # where every link weighs the same (a citation), all are thin
  if (length(unique(links$weight)) == 1L) style$edge_width <- 0.4
  style
}

# Every decision that built the network, in words.
.an_construction <- function(data, what, type, column, grammar, attention, reduce, kept, note, built, by, by_column,
                             place_unused) {
  # The years are said only when some paper has one: range() of no years is Inf to -Inf.
  known <- if ("PY" %in% names(data)) .bb_number(data$PY) else NA_real_
  years <- if (any(is.finite(known))) range(known[is.finite(known)]) else c(NA, NA)
  applies <- is.null(attention) && !(type %in% c("equivalence", "citation"))
  quoted <- \(value) if (is.null(value)) "NULL" else if (is.character(value)) sprintf("\"%s\"", value) else format(value)
  count <- \(value) format(value, big.mark = ",")
  step_of <- \(step, setting, meaning) data.frame(step = step, setting = setting, meaning = meaning,
                                                  stringsAsFactors = FALSE)
  rows <- list(
    step_of("papers", sprintf("%s papers", count(nrow(data))),
            if (anyNA(years)) "the papers the network is built from"
            else sprintf("the papers the network is built from, %s to %s", format(years[1L]), format(years[2L]))),
    step_of("nodes", sprintf("network = %s", quoted(what)),
            sprintf("%s, read in the column %s", if (what == "documents") "the papers themselves" else what, column)),
    if (is.null(by)) step_of("link", sprintf("type = %s", quoted(type)),
                             paste(c(.an_link_words(what, type), note), collapse = "; "))
    else step_of("link", sprintf("by = %s", quoted(by)),
                 sprintf("two %s are linked when they share an entry of %s, read in the column %s", what, by, by_column)),
    if (!is.null(attention)) step_of("counting", sprintf("attention = %s", quoted(attention)),
                                     "an entry weighs by its place in the paper; `type` and `counting` are not used"),
    if (applies) step_of("counting", sprintf("counting = %s", quoted(grammar$counting)),
                         if (place_unused) "bibnets counts \"full\" here: each shared reference or paper adds 1 to a link"
                         else .an_counting_words(grammar$counting, if (is.null(by)) type else "coupling")),
    if (applies) step_of("similarity", sprintf("similarity = %s", quoted(grammar$similarity)),
                         .an_similarity_words(grammar$similarity)),
    if (!applies && is.null(attention)) step_of("counting", "not applied",
                                                sprintf("`counting` and `similarity` are not used for type = %s", quoted(type))),
    step_of("kept", sprintf("min_occur = %s, n = %s, threshold = %s", quoted(grammar$min_occur), quoted(grammar$top_n),
                            quoted(grammar$threshold)),
            sprintf("entries on at least %s of the papers%s; links with a weight of at least %s: %s links", quoted(grammar$min_occur),
                    if (is.null(grammar$top_n)) "" else sprintf(", the %s with most papers", quoted(grammar$top_n)),
                    quoted(grammar$threshold), count(nrow(built)))),
    if (!is.null(reduce$prune)) step_of("prune", sprintf("prune = %s", quoted(reduce$prune)),
                                        sprintf("the %s heaviest links of each node (bibnets::prune()): %s links left",
                                                quoted(reduce$prune), count(kept[["prune"]]))),
    if (!is.null(reduce$filter_top)) step_of("filter_top", sprintf("filter_top = %s", quoted(reduce$filter_top)),
                                             sprintf("the %s nodes with most links (bibnets::filter_top()): %s links left",
                                                     quoted(reduce$filter_top), count(kept[["filter_top"]])))
  )
  do.call(rbind, Filter(Negate(is.null), rows))
}

# ---- the tables and the print of a network -----------------------------------------------------------------------

# The nodes as a reader wants them: the name, the short reference of a paper, the measures; most links first.
.an_nodes <- function(x) {
  nodes <- cograph::get_nodes(x)
  measures <- setdiff(names(nodes), c("id", "label", "name", "x", "y", "paper", "layer", "papers"))
  table <- data.frame(node = nodes$label, stringsAsFactors = FALSE)
  if ("paper" %in% names(nodes)) table$paper <- nodes$paper
  # A network of several kinds of node: the layer of each node and the papers that hold it.
  if ("layer" %in% names(nodes)) table[c("layer", "papers")] <- nodes[c("layer", "papers")]
  table[measures] <- nodes[measures]
  if (length(measures) > 0L) table <- table[order(-table[[measures[1L]]], table$node, method = "radix"), , drop = FALSE]
  rownames(table) <- NULL
  table
}

# The tables of a network, by name, each a data frame: get_results(x, "measures") and the others.
.an_tables <- function(x) {
  about <- cograph::get_meta(x)
  measured <- .an_nodes(x)
  Filter(Negate(is.null), list(
    # the nodes and what identifies them
    nodes = measured[intersect(c("node", "paper", "layer", "papers"), names(measured))],
    # cograph's own table of the edges: the class of this package is taken off, so that cograph's method answers
    edges = as.data.frame(structure(x, class = setdiff(class(x), "scientometrics_network"))),
    # the centralities of each node, most links first; absent when none was asked for
    measures = if (length(setdiff(names(measured), c("node", "paper", "layer", "papers"))) > 0L) measured,
    properties = about$properties,
    construction = about$construction))
}

# A table of the network by name, as every result of the package takes it; without `table`, cograph's own
# as.data.frame() (the edges, or the nodes with `what = "nodes"`), which would otherwise pass `table` over unread.
#' @noRd
#' @export
as.data.frame.scientometrics_network <- function(x, row.names = NULL, optional = FALSE, ..., table = NULL) {
  if (is.null(table)) return(NextMethod())
  .bb_one_string(table, "table")
  get_results(x, analysis = table)
}

#' @noRd
#' @export
print.scientometrics_network <- function(x, n = 10, ...) {
  about <- cograph::get_meta(x)
  cat(about$title, "\n", sep = "")
  built <- about$construction
  cat(sprintf("  %-*s  %s", max(nchar(built$step)), built$step, built$meaning), sep = "\n")
  nodes <- utils::head(.an_nodes(x), n)
  cat(sprintf("\nThe %d nodes with most links:\n", nrow(nodes)))
  print(nodes, row.names = FALSE, digits = 3)
  cat("\nTables: get_results(x, \"measures\"), \"nodes\", \"edges\", \"properties\", \"construction\"\n")
  invisible(x)
}

# cograph's summary of a network. In a network without cycles (every citation network) igraph sets eigenvector
# centrality to 1 in the papers that cite none and to 0 elsewhere, and warns that it does: the help of networks()
# says so under "Assumptions", so that one warning is not passed on. Every other warning is.
.an_summary <- function(network) {
  withCallingHandlers(cograph::network_summary(network), warning = \(w) {
    if (grepl("directed and acyclic; returning eigenvector centralities", conditionMessage(w), fixed = TRUE)) {
      invokeRestart("muffleWarning")
    }
  })
}

# What cograph measures of the network as a whole. The lengths of the ways through the network (`diameter`,
# `mean_distance`) are measured with the weights inverted, so that a stronger tie is a shorter way: each is a
# sum of 1 / weight along the shortest way, as in the measures of the nodes that follow paths.
.an_properties <- function(network) {
  properties <- .an_summary(network)
  edges <- cograph::get_edges(network)
  if (!("weight" %in% names(edges)) || nrow(edges) == 0L || any(is.na(edges$weight) | edges$weight <= 0)) return(properties)
  edges$weight <- 1 / edges$weight
  by_closeness <- .an_summary(cograph::set_edges(network, edges))
  lengths_of <- intersect(c("diameter", "mean_distance"), names(properties))
  properties[lengths_of] <- by_closeness[lengths_of]
  properties
}
