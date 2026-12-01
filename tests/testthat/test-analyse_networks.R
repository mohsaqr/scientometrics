# analyse_networks(): the network of bibnets for every kind of node and link, returned as a cograph network with
# its measures; plot_network() draws it with cograph. The edges of a small network are checked by hand, the rest
# against bibnets and cograph themselves.

skip_if_not_installed("bibnets")
skip_if_not_installed("cograph")

hush <- function(expr) suppressMessages(expr)

# Two groups of three authors. The first: ADA-BOB on papers 1 and 3, ADA-CY on 2 and 3, BOB-CY on 3.
# The second: KIM-LEE, LEE-SU and KIM-SU, each on one paper.
team_papers <- function() {
  data.frame(
    AU = c("ADA A;BOB B", "ADA A;CY C", "BOB B;CY C;ADA A", "KIM J;LEE A", "LEE A;SU P", "KIM J;SU P"),
    DE = c("MOOC;CHATBOT", "MOOC;FEEDBACK", "CHATBOT;MOOC;FEEDBACK", "DASHBOARD;FEEDBACK", "DASHBOARD;MOOC",
           "CHATBOT;DASHBOARD"),
    PY = 2018:2023,
    stringsAsFactors = FALSE)
}

# Four papers that cite each other: 2 cites 1; 3 cites 1 and 2; 4 cites 3 (and itself, which does not count).
citing_papers <- function() {
  data.frame(
    SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "KOENIG J, 2021, J C", "CHO M, 2022, J D"),
    AU = c("KIM J;LEE A", "LEE A;KIM J", "KÖNIG J", "CHO M"),
    TI = c("LEARNING NETWORKS IN SCHOOLS", "MAPS OF SCIENCE", "TEACHING ONLINE", "A STUDY"),
    SO = c("J A", "J B", "J C", "J D"),
    PY = c(2018, 2020, 2021, 2022),
    DI = c("10.1000/a1", "10.1000/b2", NA, NA),
    CR = c("SMITH J., OLD WORK, J X, 4, 2, PP. 1-9, (2001); BROWN K., METHODS, J Y, 7, 1, PP. 3-8, (2010)",
           "KIM J., LEE A., LEARNING NETWORKS IN SCHOOLS, J A, 3, (2018); SMITH J., OLD WORK, J X, 4, 2, PP. 1-9, (2001)",
           paste("KIM J., LEARNING NETWORKS IN SCHOOLS, J. A, (2018); LEE A., KIM J., MAPS, DOI 10.1000/B2, (2020);",
                 "BROWN K., METHODS, J Y, 7, 1, PP. 3-8, (2010)"),
           "KONIG J., TEACHING ONLINE, J C, (2021); CHO M., A STUDY, J D, (2022); SMITH J., OLD WORK, J X, 4, 2, PP. 1-9, (2001)"),
    stringsAsFactors = FALSE)
}

edge_weight <- function(edges, a, b) edges$weight[(edges$from == a & edges$to == b) | (edges$from == b & edges$to == a)]

test_that("the edges of a collaboration network are those counted by hand", {
  full <- get_results(hush(analyse_networks(team_papers(), network = "authors")), "edges")
  expect_equal(edge_weight(full, "ADA A", "BOB B"), 2)
  expect_equal(edge_weight(full, "ADA A", "CY C"), 2)
  expect_equal(edge_weight(full, "BOB B", "CY C"), 1)
  expect_equal(edge_weight(full, "KIM J", "LEE A"), 1)
  expect_equal(nrow(full), 6)
  # Fractional: a paper with n authors adds 1 / (n - 1) to each of its edges (Newman, 2001).
  fractional <- get_results(hush(analyse_networks(team_papers(), network = "authors", counting = "fractional")), "edges")
  expect_equal(edge_weight(fractional, "ADA A", "BOB B"), 1 + 1 / 2)
  expect_equal(edge_weight(fractional, "BOB B", "CY C"), 1 / 2)
  expect_equal(sort(fractional$count), sort(full$count))
})

test_that("the network is a cograph network with its tables as data frames", {
  network <- hush(analyse_networks(team_papers(), network = "authors"))
  expect_s3_class(network, "cograph_network")
  expect_s3_class(network, "scientometrics_network")
  tables <- get_results(network)
  expect_named(tables, c("nodes", "edges", "measures", "properties", "construction"))
  expect_true(all(vapply(tables, is.data.frame, logical(1))))
  expect_named(tables$edges, c("from", "to", "weight", "count"))
  expect_named(tables$measures, c("node", "degree_all", "strength_all", "eigenvector", "betweenness"))
  expect_named(tables$construction, c("step", "setting", "meaning"))
  expect_equal(tables$construction$step, c("papers", "nodes", "link", "counting", "similarity", "kept"))
  # Six authors, each with two co-authors; ADA wrote 2 + 2 joint papers with hers.
  expect_equal(nrow(tables$measures), 6)
  expect_equal(tables$measures$degree_all, rep(2, 6))
  expect_equal(tables$measures$strength_all[tables$measures$node == "ADA A"], 4)
  expect_equal(nrow(tables$properties), 1)
  # The measures are those cograph gives for the same network.
  asked <- cograph::centrality(network, measures = c("degree", "strength", "eigenvector", "betweenness"))
  expect_equal(tables$measures$betweenness, asked$betweenness[match(tables$measures$node, asked$node)])
  # Other measures can be named, and none.
  expect_true("pagerank" %in% names(get_results(hush(analyse_networks(team_papers(), measures = "pagerank")), "measures")))
  expect_false("measures" %in% names(get_results(hush(analyse_networks(team_papers(), measures = NULL)))))
  expect_output(print(network), "Network of authors (collaboration): 6 nodes, 6 links", fixed = TRUE)
})

test_that("the network holds the entries asked for: 50 by default, all with Inf or \"all\"", {
  papers <- team_papers()
  expect_equal(formals(analyse_networks)$top_n, 50)
  expect_equal(nrow(get_results(hush(analyse_networks(papers, top_n = Inf)), "edges")), 6)
  expect_equal(nrow(get_results(hush(analyse_networks(papers, top_n = "all")), "edges")), 6)
  expect_equal(get_results(hush(analyse_networks(papers, top_n = 3)), "edges"),
               as.data.frame(bibnets::author_network(.bb_check(papers), authors = "AU", top_n = 3)), ignore_attr = TRUE)
  expect_error(analyse_networks(papers, top_n = NULL), class = "scientometrics_bad_input")
  expect_error(analyse_networks(papers, top_n = "many"), class = "scientometrics_bad_input")
})

test_that("the other kinds of link are those of bibnets", {
  papers <- citing_papers()
  # Papers 1 and 2 share SMITH; 1 and 3 share BROWN; 1 and 4, and 2 and 4, share SMITH; 2 and 3 share nothing.
  coupled <- hush(analyse_networks(papers, network = "documents"))
  expect_equal(nrow(get_results(coupled, "edges")), 4)
  expect_true("paper" %in% names(get_results(coupled, "nodes")))
  # A citation network keeps the direction of its edges: 2 cites 1; 3 cites 1 and 2; 4 cites 3.
  cited <- hush(analyse_networks(papers, network = "documents", type = "citation"))
  expect_true(isTRUE(cited$directed))
  expect_equal(nrow(get_results(cited, "edges")), 4)
  # The cited first authors and the cited sources are read from the references.
  authors <- get_results(hush(analyse_networks(papers, network = "authors", type = "co_citation")), "edges")
  expect_equal(edge_weight(authors, "SMITH J.", "BROWN K."), 1)
  sources <- get_results(hush(analyse_networks(papers, network = "sources", type = "co_citation")), "edges")
  expect_equal(edge_weight(sources, "J X", "J Y"), 1)
})

test_that("by, prune and filter_top are those of bibnets, and the construction says what was done", {
  papers <- team_papers()
  linked <- hush(analyse_networks(papers, network = "authors", by = "keywords"))
  expect_equal(get_results(linked, "edges"), as.data.frame(bibnets::conetwork(.bb_check(papers), field = "AU", by = "DE")),
               ignore_attr = TRUE)
  expect_equal(get_results(linked, "construction")$setting[3], "by = \"keywords\"")
  built <- bibnets::author_network(.bb_check(papers), authors = "AU")
  pruned <- hush(analyse_networks(papers, network = "authors", prune = 1))
  expect_equal(get_results(pruned, "edges"), as.data.frame(bibnets::prune(built, top_n = 1)), ignore_attr = TRUE)
  expect_true("prune" %in% get_results(pruned, "construction")$step)
  topped <- hush(analyse_networks(papers, network = "authors", filter_top = 3))
  expect_equal(get_results(topped, "edges"), as.data.frame(bibnets::filter_top(built, 3)), ignore_attr = TRUE)
})

test_that("periods give one network each", {
  periods <- hush(analyse_networks(team_papers(), network = "authors", window = 3))
  expect_named(periods, c("2018-2020", "2021-2023"))
  expect_true(all(vapply(periods, inherits, logical(1), what = "cograph_network")))
  expect_equal(nrow(get_results(periods[["2018-2020"]], "edges")), 3)
})

test_that("bad input is refused by class", {
  papers <- team_papers()
  bad <- "scientometrics_bad_input"
  expect_error(analyse_networks(papers, network = "keywords", type = "coupling"), class = bad)
  expect_error(analyse_networks(papers, network = "authors", type = "citation"), class = bad)
  expect_error(analyse_networks(papers, network = "authors", by = "keywords", type = "collaboration"), class = bad)
  expect_error(analyse_networks(papers, network = "authors", by = "authors"), class = bad)
  expect_error(analyse_networks(papers, network = "authors", by = "no_such_column"), class = bad)
  expect_error(analyse_networks(papers, network = "authors", prune = 0), class = bad)
  expect_error(analyse_networks(papers, network = "authors", plot = NA), class = bad)
  expect_error(analyse_networks(papers, network = "documents"), class = bad)
  expect_error(analyse_networks(papers, network = "countries"), class = bad)
})

test_that("plot_network() draws a network with cograph, in the style the network carries", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  network <- hush(analyse_networks(team_papers(), network = "authors"))
  expect_equal(cograph::get_meta(network)$splot$defaults$layout, "gephi")
  expect_s3_class(plot_network(network), "cograph_network")
  expect_s3_class(plot_network(network, communities = TRUE), "cograph_network")
  expect_s3_class(plot_network(network, communities = "walktrap", layout = "circle"), "cograph_network")
  expect_s3_class(hush(analyse_networks(team_papers(), network = "authors", plot = TRUE)), "cograph_network")
  # Any network: edges as a table, and a matrix of weights.
  expect_s3_class(plot_network(get_results(network, "edges")), "cograph_network")
  expect_s3_class(plot_network(data.frame(from = c("a", "a"), to = c("b", "c"))), "cograph_network")
})
