# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# ---- three_fields() ---------------------------------------------------------------

three_papers <- data.frame(
  AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S", "CHO M;KIM J"),
  DE = c("CHATBOTS;FEEDBACK", "CHATBOTS", "FEEDBACK;TUTORING", "TUTORING"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL B"),
  PY = c(2020, 2021, 2021, 2022),
  stringsAsFactors = FALSE
)

link_of <- function(x, from, to) {
  flows <- x$flows
  hit <- flows$from == from & flows$to == to
  if (any(hit)) flows$papers[hit] else 0
}

test_that("three_fields() counts the papers two entries share, by hand", {
  x <- three_fields(three_papers)
  expect_s3_class(x, "scientometrics_result")
  expect_named(x, c("flows", "entries"))
  expect_named(x$flows, c("from_field", "from", "to_field", "to", "papers"))
  # KIM J writes papers 1 (CHATBOTS, FEEDBACK), 2 (CHATBOTS) and 4 (TUTORING): 2, 1, 1.
  expect_equal(link_of(x, "KIM J", "CHATBOTS"), 2)
  expect_equal(link_of(x, "KIM J", "FEEDBACK"), 1)
  expect_equal(link_of(x, "KIM J", "TUTORING"), 1)
  # LEE A writes papers 1 (CHATBOTS, FEEDBACK) and 3 (FEEDBACK, TUTORING): 1, 2, 1.
  expect_equal(link_of(x, "LEE A", "FEEDBACK"), 2)
  expect_equal(link_of(x, "CHO M", "CHATBOTS"), 0)
  # FEEDBACK is in paper 1 (JOURNAL A) and paper 3 (JOURNAL B); TUTORING in 3 and 4 (both JOURNAL B).
  expect_equal(link_of(x, "FEEDBACK", "JOURNAL A"), 1)
  expect_equal(link_of(x, "TUTORING", "JOURNAL B"), 2)
  # Authors to keywords: 3 + 3 + 2 (PARK S) + 1 (CHO M) = 9 pairs; keywords to sources: 1 + 2 + 1 = 4.
  expect_equal(sum(x$flows$from_field == "authors"), 9L)
  expect_equal(sum(x$flows$from_field == "keywords"), 4L)
  expect_equal(x$entries$name[x$entries$field == "authors"], c("KIM J", "LEE A", "CHO M", "PARK S"))
  expect_equal(x$entries$papers[x$entries$field == "authors"], c(3, 2, 1, 1))
  expect_true(all(x$entries$linked))
})

test_that("three_fields() follows only the first n entries of each field", {
  x <- three_fields(three_papers, n_left = 2, n_middle = 1)
  # Two authors (KIM J, LEE A) and one keyword (CHATBOTS, first of three with 2 papers): KIM 2, LEE 1.
  expect_setequal(x$flows$from[x$flows$from_field == "authors"], c("KIM J", "LEE A"))
  expect_equal(unique(x$flows$to[x$flows$from_field == "authors"]), "CHATBOTS")
  expect_equal(link_of(x, "LEE A", "CHATBOTS"), 1)
  expect_equal(nrow(x$entries), 2L + 1L + 2L)
})

test_that("three_fields() counts a paper once for a pair, even with a keyword written twice", {
  twice <- three_papers
  twice$DE[2] <- "CHATBOTS;CHATBOTS"
  x <- three_fields(twice)
  expect_equal(link_of(x, "KIM J", "CHATBOTS"), 2)
  expect_equal(link_of(x, "CHATBOTS", "JOURNAL A"), 2)
})

test_that("three_fields() is the same whichever way round the outer fields are", {
  forward <- three_fields(three_papers, left = "authors", middle = "keywords", right = "sources")
  back <- three_fields(three_papers, left = "sources", middle = "keywords", right = "authors")
  # The links of keywords to authors, read from either end, are the same pairs with the same papers.
  ahead <- forward$flows[forward$flows$from_field == "authors", c("from", "to", "papers")]
  behind <- back$flows[back$flows$from_field == "keywords", c("to", "from", "papers")]
  names(behind) <- c("from", "to", "papers")
  key <- \(table) table[order(table$from, table$to), ]
  expect_equal(key(ahead), key(behind), ignore_attr = TRUE)
  # The order of the papers changes nothing.
  shuffled <- three_fields(three_papers[c(4, 2, 1, 3), ])
  expect_equal(key(shuffled$flows), key(forward$flows), ignore_attr = TRUE)
})

test_that("three_fields() leaves out the values of `remove`, says so, and reads references", {
  expect_message(x <- three_fields(three_papers, remove = "CHATBOTS"), "remove")
  expect_false("CHATBOTS" %in% x$flows$to)
  refs <- three_papers
  refs$CR <- c("SMITH J, 2001, J X;DOE A, 2005, J Y", "SMITH J, 2001, J X", "DOE A, 2005, J Y", "DOE A, 2005, J Y")
  y <- three_fields(refs, left = "authors", middle = "sources", right = "references")
  # JOURNAL B holds papers 3 and 4, both citing DOE A 2005; each comma is read as a space, as .describe() reads it.
  expect_equal(link_of(y, "JOURNAL B", "DOE A  2005  J Y"), 2)
  expect_equal(link_of(y, "JOURNAL A", "SMITH J  2001  J X"), 2)
})

test_that("three_fields() refuses bad arguments with a classed error", {
  expect_error(three_fields(three_papers, left = "planets"), class = "scientometrics_bad_input")
  expect_error(three_fields(three_papers, middle = "authors"), class = "scientometrics_bad_input")
  expect_error(three_fields(three_papers, n_left = 0), class = "scientometrics_bad_input")
  expect_error(three_fields(three_papers, right = c("sources", "authors")), class = "scientometrics_bad_input")
  expect_error(three_fields(data.frame()), class = "scientometrics_bad_input")
  expect_error(three_fields(three_papers, right = "countries"), class = "scientometrics_bad_input")
})

test_that("three_fields() draws the flows", {
  skip_if_not_installed("ggalluvial")
  figure <- plot(three_fields(three_papers))
  expect_s3_class(figure, "ggplot")
  expect_no_error(ggplot2::ggplot_build(figure))
})

test_that("a three-field figure names only the strata at least a line tall", {
  skip_if_not_installed("ggalluvial")
  # Twenty sources, one with 40 papers and nineteen with one: the 19 small ones are a 28th or less
  # of the tallest axis and are not named; the large one is.
  papers <- data.frame(AU = paste0("AUTHOR ", c(rep(1, 40), 2:20)), DE = "TOPIC",
                       SO = c(rep("BIG JOURNAL", 40), paste("SMALL", 2:20)), PY = 2020)
  layers <- ggplot2::ggplot_build(plot(suppressMessages(three_fields(papers))))$data
  named <- do.call(rbind, lapply(Filter(\(layer) "label" %in% names(layer), layers), \(layer) layer[c("label", "ymin", "ymax")]))
  written <- named[nzchar(named$label), , drop = FALSE]
  expect_true("Big Journal" %in% written$label)
  expect_false(any(grepl("^Small", written$label)))
  expect_true(all(written$ymax - written$ymin >= max(named$ymax) / 28))
})

# The link counts bibliometrix computes inside threeFieldsPlot(): its own lines, up to the two
# cross-products, the matrices read by their row and column names.
bibliometrix_links <- function(M, fields, n, binary) {
  WM <- bibliometrix::cocMatrix(M, fields[2], binary = binary, n = n[2])
  WL <- bibliometrix::cocMatrix(M, fields[1], binary = binary, n = n[1])
  WR <- bibliometrix::cocMatrix(M, fields[3], binary = binary, n = n[3])
  melt <- \(X) {
    X <- as.matrix(X)
    data.frame(from = rep(rownames(X), ncol(X)), to = rep(colnames(X), each = nrow(X)), bx = as.vector(X))
  }
  links <- rbind(melt(Matrix::crossprod(WL, WM)), melt(Matrix::crossprod(WM, WR)))
  links[links$bx > 0, ]
}
matched <- function(bx, ours) {
  # Names compared by their letters and digits: bibliometrix keeps commas and full stops in some fields.
  key <- \(v) gsub("[^[:alnum:]]", "", v)
  bx$from <- key(bx$from); bx$to <- key(bx$to)
  flows <- data.frame(from = key(ours$flows$from), to = key(ours$flows$to), papers = ours$flows$papers)
  merge(bx, flows, by = c("from", "to"), all = TRUE)
}

# A copy where nothing is read two ways: no term twice in a paper, no comma or full stop, single spaces.
read_alike <- function(M) {
  tidy_up <- \(v) ifelse(is.na(v), NA, vapply(strsplit(v, ";"), \(x) {
    x <- trimws(gsub("\\s+", " ", gsub("[.,]", " ", x)))
    paste(unique(x[nzchar(x)]), collapse = ";")
  }, character(1)))
  M$DE <- tidy_up(M$DE)
  M$ID <- tidy_up(M$ID)
  M$AU <- tidy_up(M$AU)
  M$SO <- gsub(",", "", M$SO)
  M
}

test_that("three_fields() counts the links bibliometrix's threeFieldsPlot() counts", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  # bibliometrix refuses repeated SR (row names), so one record per SR.
  U <- M[!duplicated(M$SR), ]
  C <- read_alike(U)
  tol <- sqrt(.Machine$double.eps)
  same <- matched(bibliometrix_links(C, c("AU", "DE", "SO"), c(20, 20, 20), binary = FALSE), suppressMessages(three_fields(C)))
  expect_equal(nrow(same), 451L)
  expect_equal(same$papers, same$bx, tolerance = tol)
  other <- matched(bibliometrix_links(C, c("SO", "ID", "AU"), c(10, 15, 5), binary = FALSE),
                   suppressMessages(three_fields(C, left = "sources", middle = "keywords_plus", right = "authors",
                                                 n_left = 10, n_middle = 15, n_right = 5)))
  expect_equal(other$papers, other$bx, tolerance = tol)
  # On the fixture as it is: equal once bibliometrix counts a paper once for a pair (binary) ...
  raw <- suppressMessages(three_fields(U))
  binary <- matched(bibliometrix_links(U, c("AU", "DE", "SO"), c(20, 20, 20), binary = TRUE), raw)
  expect_equal(binary$papers, binary$bx, tolerance = tol)
  # ... and above it where a paper writes an entry twice, as bibliometrix counts it: 153 of 451 links, by up to 67.
  twice <- matched(bibliometrix_links(U, c("AU", "DE", "SO"), c(20, 20, 20), binary = FALSE), raw)
  expect_equal(sum(twice$bx != twice$papers), 153L)
  expect_equal(max(twice$bx - twice$papers), 67)
  expect_true(all(twice$bx >= twice$papers))
})

test_that("bibliometrix's drawn links equal these when each field has as many entries as asked", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("plotly")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  U <- read_alike(M[!duplicated(M$SR), ])
  drawn <- bibliometrix::threeFieldsPlot(U, fields = c("DE", "SO", "AU"), n = c(10, 10, 10))$x$attrs[[1]]
  label <- toupper(drawn$node$label)
  bx <- data.frame(from = label[drawn$link$source + 1], to = label[drawn$link$target + 1], bx = drawn$link$value)
  ours <- suppressMessages(three_fields(U, left = "keywords", middle = "sources", right = "authors", n_left = 10,
                                        n_middle = 10, n_right = 10))
  # On a copy without repeats, where bibliometrix and this function read every field alike.
  both <- matched(bx, ours)
  expect_equal(nrow(both), nrow(ours$flows))
  expect_equal(both$papers, both$bx, tolerance = sqrt(.Machine$double.eps))
  # With 17 keywords in the data and n = 20, bibliometrix's meltx() pairs the wrong entries: of its 388
  # drawn links, 134 agree with the counts.
  wrong <- bibliometrix::threeFieldsPlot(U, fields = c("AU", "DE", "SO"), n = c(20, 20, 20))$x$attrs[[1]]
  label <- toupper(wrong$node$label)
  bx <- data.frame(from = label[wrong$link$source + 1], to = label[wrong$link$target + 1], bx = wrong$link$value)
  both <- matched(bx, suppressMessages(three_fields(U)))
  expect_equal(nrow(bx), 388L)
  expect_equal(sum(both$bx == both$papers, na.rm = TRUE), 134L)
})

# ---- network_coupling() -----------------------------------------------------------------

coupled <- data.frame(
  SR = c("KIM J, 2020, J A", "LEE A, 2021, J A", "PARK S, 2021, J B", "CHO M, 2022, J B", "HAN Y, 2022, J A",
         "SEO D, 2023, J B"),
  AU = c("KIM J", "LEE A", "PARK S", "CHO M", "HAN Y", "SEO D"),
  SO = c("J A", "J A", "J B", "J B", "J A", "J B"),
  CR = c("R1;R2;R3", "R1;R2;R4", "R2;R3", "R7;R8;R9", "R7;R8", "R8;R9"),
  DE = c("CHATBOTS;FEEDBACK", "CHATBOTS", "FEEDBACK", "MOOCS;DROPOUT", "MOOCS", "DROPOUT"),
  PY = c(2020, 2021, 2021, 2022, 2022, 2023),
  TC = c(10, 4, 2, 8, 1, 3),
  stringsAsFactors = FALSE
)

test_that("network_coupling() finds the clusters, their centrality and impact, by hand", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  x <- network_coupling(coupled, seed = 123)
  expect_s3_class(x, "scientometrics_result")
  expect_named(x, c("coupling_clusters", "documents", "stability"))
  clusters <- x$coupling_clusters
  # Papers 1-3 share R1-R3 and papers 4-6 share R7-R9: two parts, nothing between them.
  expect_equal(clusters$size, c(3L, 3L))
  expect_equal(x$documents$cluster[match(coupled$SR, x$documents$name)], c(1, 1, 1, 2, 2, 2))
  # The two parts are alike, so each holds half of the PageRank: 100 * (1/2) / 3.
  expect_equal(clusters$centrality, c(100 / 6, 100 / 6), tolerance = 1e-9)
  # Scores: 2020 10/10 = 1; 2021 4/3, 2/3 (mean 3); 2022 8/4.5 = 16/9, 1/4.5 = 2/9; 2023 1.
  expect_equal(x$documents$impact[match(coupled$SR, x$documents$name)], c(1, 4 / 3, 2 / 3, 16 / 9, 2 / 9, 1),
               tolerance = 1e-12)
  # Impact: the mean of the scores of 1 or more: (1 + 4/3) / 2 = 7/6 and (16/9 + 1) / 2 = 25/18.
  expect_equal(clusters$impact, c(7 / 6, 25 / 18), tolerance = 1e-12)
  expect_equal(clusters$rank_centrality, c(1.5, 1.5))
  expect_equal(clusters$rank_impact, c(1, 2))
  # Labels: the keywords most papers of the cluster carry, ties in alphabetical order.
  expect_equal(clusters$label, c("CHATBOTS; FEEDBACK", "DROPOUT; MOOCS"))
  every <- network_coupling(coupled, impact_floor = 0, seed = 123)$coupling_clusters
  # Every member counted: (1 + 4/3 + 2/3) / 3 = 1 and (16/9 + 2/9 + 1) / 3 = 1.
  expect_equal(every$impact, c(1, 1), tolerance = 1e-12)
  by_member <- network_coupling(coupled, label_field = NULL, seed = 123)$coupling_clusters
  expect_equal(by_member$label, c("LEE A, 2021, J A", "CHO M, 2022, J B"))
})

test_that("network_coupling() keeps the invariants of its measures", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  x <- suppressMessages(network_coupling(M, minfreq = 0, seed = 123))
  clusters <- x$coupling_clusters
  # PageRank adds to 1 over the network: the sizes times the mean centrality add to 100.
  expect_equal(sum(clusters$size * clusters$centrality), 100, tolerance = 1e-9)
  expect_equal(sum(clusters$size), nrow(x$documents))
  expect_equal(sort(clusters$rank_impact), sort(rank(clusters$impact)))
  expect_true(all(clusters$impact >= 1 | clusters$impact == 0))
  # minfreq = 5 per thousand of 401 papers is 2 members: smaller clusters are kept but not shown.
  shown <- suppressMessages(network_coupling(M, seed = 123))$coupling_clusters
  expect_equal(shown$shown, shown$size >= 2L)
})

test_that("network_coupling() runs a random algorithm from several seeds and puts the random state back", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  set.seed(42)
  expected <- stats::runif(1)
  set.seed(42)
  x <- suppressMessages(network_coupling(M, cluster = "louvain", runs = 4, seed = 7))
  expect_equal(stats::runif(1), expected)
  expect_equal(x$stability$seed, 7:10)
  expect_equal(sum(x$stability$kept), 1L)
  expect_equal(x$stability$modularity[x$stability$kept], max(x$stability$modularity))
  expect_equal(x$stability$nmi[x$stability$kept], 1)
  again <- suppressMessages(network_coupling(M, cluster = "louvain", runs = 4, seed = 7))
  expect_identical(again$coupling_clusters, x$coupling_clusters)
  expect_message(network_coupling(M, cluster = "louvain", runs = 2, seed = 123), "seeds")
  # A deterministic algorithm runs once.
  expect_equal(nrow(suppressMessages(network_coupling(M, seed = 123))$stability), 1L)
})

test_that("network_coupling() couples authors and sources, and finds local citations by identifier", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  sources <- network_coupling(coupled, analysis = "sources", minfreq = 0, seed = 123)
  # J A cites R1-R4, R7, R8; J B cites R2, R3, R7-R9: one link, one cluster of two.
  expect_equal(sources$coupling_clusters$size, 2L)
  expect_setequal(sources$sources$name, c("J A", "J B"))
  # J A holds papers 1, 2, 5 (scores 1, 4/3, 2/9); its impact is their mean.
  expect_equal(sources$sources$impact[sources$sources$name == "J A"], (1 + 4 / 3 + 2 / 9) / 3, tolerance = 1e-12)
  authors <- network_coupling(coupled, analysis = "authors", minfreq = 0, seed = 123)
  expect_equal(sum(authors$coupling_clusters$size), 6L)
  local <- data.frame(id = c("P1", "P2", "P3", "P4"), CR = c("X1;X2", "P1;X1", "P1;P2;X2", "P2;X1"),
                      PY = c(2020, 2021, 2021, 2021), DE = c("A", "A", "B", "B"), stringsAsFactors = FALSE)
  x <- network_coupling(local, impact = "local", minfreq = 0, seed = 123)
  # P1 is cited by P2 and P3 (2), P2 by P3 and P4 (2), P3 and P4 by none (counted once).
  # 2020: P1 alone, 2/2 = 1; 2021: 2, 1, 1 over their mean 4/3: 1.5, 0.75, 0.75.
  expect_equal(x$documents$impact[match(local$id, x$documents$name)], c(1, 1.5, 0.75, 0.75), tolerance = 1e-12)
  expect_warning(network_coupling(coupled, impact = "local", minfreq = 0, seed = 123), class = "scientometrics_no_local_citations")
})

test_that("network_coupling() refuses bad arguments with a classed error", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  expect_error(network_coupling(coupled, analysis = "authors", field = "keywords", seed = 123), class = "scientometrics_bad_input")
  expect_error(network_coupling(coupled, n = 0, seed = 123), class = "scientometrics_bad_input")
  expect_error(network_coupling(coupled, runs = 0, seed = 123), class = "scientometrics_bad_input")
  expect_error(network_coupling(coupled, label_field = "titles", seed = 123), class = "scientometrics_bad_input")
  expect_error(network_coupling(coupled, minfreq = -1, seed = 123), class = "scientometrics_bad_input")
  alone <- coupled
  alone$CR <- c("R1", "R2", "R3", "R4", "R5", "R6")
  expect_error(network_coupling(alone, seed = 123), class = "scientometrics_bad_input")
  expect_error(network_coupling(coupled[c("SR", "PY", "TC")], seed = 123), class = "scientometrics_bad_input")
})

test_that("network_coupling() draws the network with cograph, and the map when asked", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  skip_if_not_installed("cograph")
  result <- suppressMessages(network_coupling(coupled, seed = 123))
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  drawn <- plot(result)
  expect_s3_class(drawn, "cograph_network")
  # Every document of this small network is a node.
  expect_identical(cograph::n_nodes(drawn), nrow(get_results(result, "documents")))
  map <- plot(result, type = "map")
  expect_no_error(ggplot2::ggplot_build(map))
  expect_identical(map$labels$y, "Impact (rank)")
  expect_error(plot(result, type = "rose"), class = "scientometrics_bad_input")
})

test_that("the coupling network drawn holds each cluster in proportion to its size", {
  skip_if_not_installed("bibnets")
  # Every pair of nine linked; clusters of six and of three.
  pairs <- utils::combn(letters[1:9], 2)
  links <- data.frame(from = pairs[1, ], to = pairs[2, ], weight = 1)
  members <- data.frame(name = letters[1:9], cluster = rep(1:2, c(6, 3)), pagerank = 9:1 / 45)
  drawn <- .ff_drawn(links, letters[1:9], members, most = 3L)
  # Two of the six and one of the three, the first of each.
  expect_setequal(drawn$nodes$id, c("a", "b", "g"))
  expect_setequal(paste(drawn$links$from, drawn$links$to), c("a b", "a g", "b g"))
})

# bibliometrix's couplingMap() run on the network bibnets builds: its internal network() is
# given bibnets' matrix, so that only what follows the network is compared.
bibliometrix_map <- function(M, analysis, cluster) {
  d <- .bb_check(M)
  d$row_id <- as.character(seq_len(nrow(d)))
  d$references <- d$CR
  net <- switch(analysis,
                documents = bibnets::document_network(d, type = "coupling", references = "CR", id = "row_id"),
                authors = bibnets::author_network(d, type = "coupling", authors = "AU", id = "row_id"))
  nodes <- if (analysis == "documents") d$row_id else sort(unique(c(net$from, net$to)), method = "radix")
  A <- matrix(0, length(nodes), length(nodes), dimnames = list(nodes, nodes))
  A[cbind(net$from, net$to)] <- net$count
  A[cbind(net$to, net$from)] <- net$count
  if (analysis == "documents") dimnames(A) <- list(M$SR, M$SR)
  original <- get("network", asNamespace("bibliometrix"))
  on.exit(utils::assignInNamespace("network", original, "bibliometrix"), add = TRUE)
  utils::assignInNamespace("network", function(M, analysis, field, stemming, n, cluster, community.repulsion) {
    bibliometrix::networkPlot(A, normalize = "salton", n = n, Title = "", type = "circle", labelsize = 2, halo = FALSE,
                              cluster = cluster, remove.isolates = TRUE, community.repulsion = community.repulsion,
                              remove.multiple = FALSE, noloops = TRUE, weighted = TRUE, label.cex = TRUE, edgesize = 5,
                              size = 1, edges.min = 1, label.n = n, verbose = FALSE)
  }, "bibliometrix")
  map <- bibliometrix::couplingMap(M, analysis = analysis, field = "CR", n = 500, impact.measure = "global", minfreq = 0,
                                   label.term = "DE", n.labels = 3, cluster = cluster)$clusters
  map[order(map$group), ]
}

test_that("network_coupling() equals bibliometrix's couplingMap() on the same network", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  # One record per SR (bibliometrix refuses repeats) and a year for every paper (bibliometrix scores the
  # papers without one among themselves, this function gives them none).
  U <- M[!duplicated(M$SR) & !is.na(M$PY), ]
  tol <- sqrt(.Machine$double.eps)
  lapply(c("walktrap", "louvain", "fast_greedy"), \(algorithm) {
    bx <- bibliometrix_map(U, "documents", algorithm)
    ours <- suppressMessages(network_coupling(U, minfreq = 0, cluster = algorithm, seed = 123))$coupling_clusters
    expect_equal(ours$size, bx$freq)
    expect_equal(ours$centrality, bx$centrality, tolerance = tol)
    expect_equal(ours$impact, bx$impact, tolerance = tol)
    expect_equal(ours$rank_centrality, bx$rcentrality)
    expect_equal(ours$rank_impact, bx$rimpact)
  })
  bx <- bibliometrix_map(U, "authors", "walktrap")
  ours <- suppressMessages(network_coupling(U, analysis = "authors", minfreq = 0, seed = 123))$coupling_clusters
  expect_equal(ours$size, bx$freq)
  expect_equal(ours$centrality, bx$centrality, tolerance = tol)
  expect_equal(ours$impact, bx$impact, tolerance = tol)
  # Labels: 6 of the 8 walktrap clusters alike; the other two differ in their third keyword, two keywords of
  # equal frequency in the cluster that bibliometrix's rounded relevance puts in another order.
  bx <- bibliometrix_map(U, "documents", "walktrap")
  ours <- suppressMessages(network_coupling(U, minfreq = 0, seed = 123))$coupling_clusters
  written <- gsub("\n", "; ", toupper(gsub(" - conf [0-9.]+%", "", bx$label)), fixed = TRUE)
  expect_equal(sum(written == ours$label), 6L)
  first_two <- \(label) sub("^([^;]*;[^;]*).*$", "\\1", label)
  expect_equal(first_two(written), first_two(ours$label))
})

# ---- added: the sums of the flows, and the order of the rows -----------------------------------

test_that("three_fields(): when every entry is followed, the links add up to the pairs of each paper", {
  x <- three_fields(three_papers)
  flows <- get_results(x, "flows")
  # Authors x keywords per paper: 2 x 2 + 1 x 1 + 2 x 2 + 2 x 1 = 11; keywords x sources: 2 + 1 + 2 + 1 = 6.
  expect_equal(sum(subset(flows, from_field == "authors")$papers), 11)
  expect_equal(sum(subset(flows, from_field == "keywords")$papers), 6)
  expect_equal(as.data.frame(x), flows, ignore_attr = "class")
  # Without a keyword there is no link at all.
  bare <- three_papers
  bare$DE <- NA_character_
  expect_error(three_fields(bare), class = "scientometrics_bad_input")
  expect_error(three_fields(three_papers, n_middle = 1.5), class = "scientometrics_bad_input")
})

test_that("three_fields() gives the same flows whatever the order of the rows", {
  sorted <- \(table) `rownames<-`(table[order(table$from_field, table$from, table$to), ], NULL)
  forward <- get_results(three_fields(three_papers), "flows")
  backward <- get_results(three_fields(three_papers[4:1, ]), "flows")
  expect_identical(sorted(backward), sorted(forward))
})

test_that("network_coupling() finds the same clusters and measures whatever the order of the rows", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  forward <- network_coupling(coupled, minfreq = 0, seed = 123)
  backward <- network_coupling(coupled[6:1, ], minfreq = 0, seed = 123)
  members <- \(x) {
    documents <- get_results(x, "documents")
    sort(vapply(split(documents$name, documents$cluster), \(names) paste(sort(names), collapse = " | "), character(1),
                USE.NAMES = FALSE))
  }
  expect_identical(members(backward), members(forward))
  by_name <- \(x) {
    documents <- get_results(x, "documents")
    documents[order(documents$name), c("name", "pagerank", "impact")]
  }
  expect_equal(by_name(backward), by_name(forward), ignore_attr = TRUE, tolerance = 1e-12)
  expect_equal(sort(get_results(backward, "coupling_clusters")$impact),
               sort(get_results(forward, "coupling_clusters")$impact), tolerance = 1e-12)
  # A deterministic algorithm runs once, and its one run is the kept partition.
  stability <- get_results(forward, "stability")
  expect_identical(c(nrow(stability), stability$kept, stability$nmi), c(1, 1, 1))
  expect_error(network_coupling(coupled, impact_floor = NA, seed = 123), class = "scientometrics_bad_input")
  expect_error(network_coupling(coupled, resolution = 0, seed = 123), class = "scientometrics_bad_input")
})
