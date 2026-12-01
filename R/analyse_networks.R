# analyse_networks(): one verb that builds a bibliometric network with bibnets, any kind of node and any kind of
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
    fractional = if (coupled) "the shared references in proportion to the reference lists of the two ends (their cosine)"
                 else "a paper with n entries adds 1/(n - 1) to each of its links",
    paper = if (coupled) "the shared references in proportion to the reference lists of the two ends (their cosine)"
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
    note <- "each reference was matched to the paper of the data it cites, as match_references() does"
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

#' Build a bibliometric network
#'
#' @description
#' Builds a network from the papers with the bibnets package and returns it
#' as a cograph network. `network` chooses the nodes and `type` the link
#' between them, so that every network bibnets builds is reached from one
#' call: who writes with whom, which keywords are used together, which
#' references, authors or sources are cited together, which papers,
#' authors, sources, countries or institutions cite the same works, and
#' which paper cites which.
#'
#' The result is a `cograph_network`. It carries the properties of the
#' network and the centralities of its nodes, both computed by cograph
#' ([cograph::network_summary()], [cograph::centrality()]), and
#' [plot_network()] draws it, with the communities when asked
#' (`plot_network(x, communities = TRUE)`).
#'
#' @details
#' **Building.** The network is built by bibnets, with its own arguments
#' under its own names and meanings: `counting`, `similarity`, `threshold`,
#' `min_occur`, `top_n`, `attention`. The defaults are those of bibnets
#' (every paper counts 1, no normalisation), but for one: the network is
#' of the 50 entries on most papers unless told otherwise (`top_n`), where
#' bibnets keeps all; `top_n = Inf` or `"all"` keeps all. The decisions the network was built with are kept in
#' the result, in words: `get_results(x, "construction")`.
#'
#' **The links by kind of node** (`type`; the first is the default):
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
#' Collaboration and co-occurrence link two entries on the same paper.
#' Coupling links two entries whose papers cite the same reference (Kessler,
#' 1963). Co-citation links two entries cited by the same paper (Small,
#' 1973); for authors these are the first authors of the references (White
#' and Griffith, 1981), and for sources the sources of the references, both
#' read from the text of each reference, and the construction says in how
#' many they could be read. Citation links a paper to each paper of the data
#' it cites, with a direction, after each reference is matched to its paper
#' as [match_references()] does (`match_by`). Equivalence is the cosine of
#' the profiles of two entries, as bibnets defines it; `counting` and
#' `similarity` do not apply to it.
#'
#' **Linked by another field.** `by` links the nodes by the entries of
#' another field that they share ([bibnets::conetwork()]), with the same
#' counting and similarity.
#'
#' **Leaving links out.** After the network is built, `prune` and
#' `filter_top` are applied in that order, each by the bibnets function of
#' its name ([bibnets::prune()], [bibnets::filter_top()]), and the
#' construction says how many links each leaves. The disparity filter is
#' that of cograph, on the result: [cograph::disparity_filter()].
#'
#' **Counting by place on the byline** is used by bibnets for the
#' collaboration of authors only. For the other networks of authors bibnets
#' counts `"full"`, and a message says so; for the other kinds of node
#' bibnets refuses it.
#'
#' **Periods.** `window` builds the same network, with the same arguments,
#' in periods of that many years ([bibnets::temporal_network()]) and
#' returns one cograph network per period.
#'
#' **Only linked nodes are in the network.** bibnets returns links, so an
#' author who never writes with another is not a node.
#'
#' @inheritParams frequencies
#' @param network The nodes of the network: `"authors"` (default),
#'   `"keywords"`, `"keywords_plus"`, `"countries"`, `"institutions"`,
#'   `"sources"`, `"references"` or `"documents"` (the papers themselves).
#' @param type The link between two nodes; see the table in Details. Default
#'   `NULL`: the first of the kinds of link the nodes have.
#' @param counting How a paper counts for a link, as in bibnets: `"full"`
#'   (default), `"fractional"`, `"paper"`, `"strength"`, and for the
#'   collaboration of authors the methods by place on the byline
#'   (`"harmonic"`, `"arithmetic"`, `"geometric"`, `"adaptive_geometric"`,
#'   `"golden"`, `"first"`, `"last"`, `"first_last"`,
#'   `"position_weighted"`).
#' @param similarity How a link is put in proportion to its two ends, as in
#'   bibnets: `"none"` (default), `"association"`, `"cosine"`, `"jaccard"`,
#'   `"inclusion"` or `"equivalence"`.
#' @param threshold The smallest weight a link is kept at. Default 0: all.
#' @param min_occur The fewest papers an entry is kept with. Default 1.
#' @param top_n How many entries the network holds: the `top_n` on most
#'   papers, and the links among them. Default 50. `Inf` or `"all"` keeps
#'   every entry, which for the authors or the references of a field is
#'   thousands of nodes; betweenness then takes long (`measures`).
#' @param attention Weights by the place of an entry in the paper, as in
#'   bibnets: `"proximity"`, `"lead"`, `"last"` or `"circular"`; `type` and
#'   `counting` are then not used. For authors, keywords, countries and
#'   institutions. Default `NULL`: none.
#' @param by Another field whose shared entries link the nodes, as in
#'   [bibnets::conetwork()]: `network = "authors", by = "keywords"` links
#'   two authors who use the same keyword. One of the kinds of node (but
#'   documents) or the name of a column. Used in place of `type`. Default
#'   `NULL`: the link is that of `type`.
#' @param prune Keep, for each node, this many of its heaviest links, as
#'   [bibnets::prune()] does with `top_n`. Default `NULL`: every link.
#' @param filter_top Keep the links among this many nodes with most links,
#'   as [bibnets::filter_top()] does. Default `NULL`: every node.
#' @param measures The centralities of the nodes to return, as
#'   [cograph::centrality()] names them. Default: `"degree"`, `"strength"`,
#'   `"eigenvector"` and `"betweenness"`. Others of cograph can be named,
#'   such as `"closeness"` or `"pagerank"`. `NULL`: none. On thousands of
#'   nodes betweenness takes minutes; `top_n` keeps a network small.
#' @param plot Draw the network as well, with [plot_network()]? Default
#'   `FALSE`.
#' @param window The years of a period, to build one network per period.
#'   Default `NULL`: one network of all the papers.
#' @param step The years from the start of one period to the start of the
#'   next. Default `NULL`: `window` for fixed periods, 1 for the others.
#' @param strategy How the periods are laid, as in bibnets: `"fixed"`
#'   (default), `"sliding"` or `"cumulative"`.
#' @param match_by How a reference is matched to the paper it cites, for
#'   `type = "citation"`: `"doi"`, `"title"` or both (default), as `by` in
#'   [match_references()].
#' @param column The column that holds the nodes. Default `NULL`: the column
#'   of `network`.
#' @param ... Further arguments of the bibnets function that builds the
#'   network, such as `self_loops`, `position_weights` or
#'   `first_last_weight`.
#'
#' @return A `cograph_network`, as [bibnets::to_cograph()] makes it from the
#'   links bibnets built: its nodes, its links (`from`, `to`, `weight`, and
#'   `count`, the papers behind the link) and whether the links have a
#'   direction (a citation network). [get_results()] gives its tables by
#'   name, each a data frame. `get_results(x, "measures")`: one row per
#'   node, most links first, with the centralities asked for with
#'   `measures`, as [cograph::centrality()] gives them (`degree_all`,
#'   `strength_all`, `eigenvector`, `betweenness`).
#'   `get_results(x, "nodes")`: the nodes alone. `get_results(x, "edges")`:
#'   one row per edge (`from`, `to`, `weight`, and `count`, the papers
#'   behind it). `get_results(x, "properties")`: the network as a whole, one
#'   row, as [cograph::network_summary()] gives it (nodes, edges, density,
#'   components, centralisation, transitivity and the rest).
#'   `get_results(x, "construction")`: one row per decision that built the
#'   network, with `step`, `setting` (the argument and its value) and
#'   `meaning` (what it does, in words).
#'   For documents the nodes carry `paper`, the short reference of each
#'   paper. With `window`, a list of such networks named by their
#'   periods.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument, a `type` the nodes
#' do not have, a missing column, and a network with no link;
#' `scientometrics_missing_package` without bibnets or cograph. An argument
#' bibnets refuses is refused by bibnets.
#'
#' @references
#' Kessler, M. M. (1963). Bibliographic coupling between scientific papers.
#' *American Documentation*, 14(1), 10-25. \doi{10.1002/asi.5090140103}
#'
#' Small, H. (1973). Co-citation in the scientific literature: A new measure
#' of the relationship between two documents. *Journal of the American
#' Society for Information Science*, 24(4), 265-269.
#' \doi{10.1002/asi.4630240406}
#'
#' White, H. D., & Griffith, B. C. (1981). Author cocitation: A literature
#' measure of intellectual structure. *Journal of the American Society for
#' Information Science*, 32(3), 163-171. \doi{10.1002/asi.4630320302}
#'
#' Perianes-Rodriguez, A., Waltman, L., & van Eck, N. J. (2016).
#' Constructing bibliometric networks: A comparison between full and
#' fractional counting. *Journal of Informetrics*, 10(4), 1178-1195.
#' \doi{10.1016/j.joi.2016.10.006}
#'
#' van Eck, N. J., & Waltman, L. (2009). How to normalize cooccurrence data?
#' An analysis of some well-known similarity measures. *Journal of the
#' American Society for Information Science and Technology*, 60(8),
#' 1635-1651. \doi{10.1002/asi.21075}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M", "KIM J;LEE A",
#'          "LEE A;PARK S", "KIM J;PARK S"),
#'   DE = c("MOOC;CHATBOT", "MOOC;FEEDBACK", "CHATBOT;MOOC;FEEDBACK", "DASHBOARD;FEEDBACK",
#'          "DASHBOARD;MOOC", "CHATBOT;DASHBOARD"),
#'   PY = 2018:2023
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
#'   authors <- analyse_networks(papers, network = "authors")
#'   authors
#'   get_results(authors, "measures")
#'   get_results(authors, "edges")
#'   get_results(authors, "properties")
#'   get_results(authors, "construction")
#'   plot_network(authors, communities = TRUE)
#'   analyse_networks(papers, network = "keywords", counting = "fractional", similarity = "association")
#'   analyse_networks(papers, network = "authors", by = "keywords")
#' }
#' @seealso [bibnets::to_cograph()], [cograph::splot()], [cograph::centrality()],
#'   [cograph::communities()], [cograph::network_summary()]
#' @export
analyse_networks <- function(data,
                             network = c("authors", "keywords", "keywords_plus", "countries", "institutions", "sources",
                                         "references", "documents"),
                             type = NULL, counting = "full", similarity = "none", threshold = 0, min_occur = 1L,
                             top_n = 50, attention = NULL, by = NULL, prune = NULL, filter_top = NULL,
                             measures = c("degree", "strength", "eigenvector", "betweenness"), plot = FALSE, window = NULL, step = NULL,
                             strategy = c("fixed", "sliding", "cumulative"), match_by = c("doi", "title"),
                             column = NULL, sep = ";", span = NULL, remove = NULL, ...) {
  # The kind of node, under the name the rest of the package gives it.
  what <- match.arg(network)
  strategy <- match.arg(strategy)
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
  # Every entry is asked for in words, `top_n = Inf` or `top_n = "all"`; bibnets takes it as no limit (NULL).
  every_entry <- identical(top_n, "all") || (is.numeric(top_n) && length(top_n) == 1L && is.infinite(top_n) && top_n > 0)
  if (every_entry) {
    top_n <- NULL
  } else {
    if (is.null(top_n) || is.character(top_n)) .bad_input("`top_n` must be a number of entries, such as 50, or Inf or \"all\" for every entry")
    .bb_whole(top_n, "top_n")
  }
  if (!is.null(prune)) .bb_whole(prune, "prune")
  if (!is.null(filter_top)) .bb_whole(filter_top, "filter_top")
  if (!is.null(window)) .bb_whole(window, "window")
  if (!is.null(step)) .bb_whole(step, "step")
  # bibnets counts the authors by their place on the byline in a collaboration network only; for their other
  # networks it counts "full" without a word, so it is said here.
  place_unused <- what == "authors" && is.null(by) && is.null(attention) && type != "collaboration" && counting %in% .an_by_place
  if (place_unused) {
    message(sprintf("analyse_networks: bibnets uses counting = \"%s\" for the collaboration of authors only; for type = \"%s\" it counts \"full\"",
                    counting, type))
  }
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  .bb_needs_package("bibnets", "analyse_networks()")
  .bb_needs_package("cograph", "analyse_networks()")
  data <- .bb_span(data, span)
  column <- column %||% .an_columns[[what]]
  .bb_needs(data, column)
  if (!is.null(window)) .bb_needs(data, "PY")
  if (!is.null(remove)) {
    if (what == "documents") .bad_input("`remove` is not for a network of documents")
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
    made$meta$properties <- cograph::network_summary(made)
    if (!is.null(measures)) {
      # The centralities of cograph, as columns of the node table: as.data.frame(x, what = "nodes") holds them.
      measured <- cograph::centrality(made, measures = measures)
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
  build <- .an_builder(what, type, column, grammar, attention, NULL, list(...), by_column)
  if (is.null(window)) {
    made <- as_network(build(prepared$data), data)
    if (plot) plot_network(made)
    return(made)
  }
  # One network per period, built by bibnets::temporal_network() with the same arguments.
  periods <- bibnets::temporal_network(prepared$data, build, window = window, step = step, strategy = strategy,
                                       time_col = "PY")
  if (length(periods) == 0L) .bad_input("no period of `window` years holds a network")
  year <- .bb_number(data$PY)
  ends <- lapply(strsplit(names(periods), "-", fixed = TRUE), as.numeric)
  Map(\(built, span) as_network(built, data[!is.na(year) & year >= span[1L] & year <= span[2L], , drop = FALSE]),
      periods, ends)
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
  years <- if ("PY" %in% names(data)) range(.bb_number(data$PY), na.rm = TRUE) else c(NA, NA)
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
    step_of("kept", sprintf("min_occur = %s, top_n = %s, threshold = %s", quoted(grammar$min_occur), quoted(grammar$top_n),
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
  measures <- setdiff(names(nodes), c("id", "label", "name", "x", "y", "paper"))
  table <- data.frame(node = nodes$label, stringsAsFactors = FALSE)
  if ("paper" %in% names(nodes)) table$paper <- nodes$paper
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
    nodes = measured[intersect(c("node", "paper"), names(measured))],
    # cograph's own table of the edges: the class of this package is taken off, so that cograph's method answers
    edges = as.data.frame(structure(x, class = setdiff(class(x), "scientometrics_network"))),
    # the centralities of each node, most links first; absent when none was asked for
    measures = if (length(setdiff(names(measured), c("node", "paper"))) > 0L) measured,
    properties = about$properties,
    construction = about$construction))
}

#' Print a network
#'
#' A network built by [analyse_networks()] prints how it was built and its
#' nodes with most links. Its tables, each a data frame, are given by
#' [get_results()]: `get_results(x, "measures")`, `"nodes"`, `"edges"`,
#' `"properties"` and `"construction"`.
#'
#' @param x A network built by [analyse_networks()].
#' @param n How many nodes are listed. Default 10.
#' @param ... Unused.
#'
#' @return `x`, invisibly.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M"),
#'   PY = 2021:2023
#' )
#' if (requireNamespace("bibnets", quietly = TRUE) && requireNamespace("cograph", quietly = TRUE)) {
#'   authors <- analyse_networks(papers, network = "authors")
#'   authors
#'   get_results(authors, "measures")
#'   get_results(authors, "edges")
#' }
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
