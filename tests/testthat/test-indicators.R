# Tests of R/indicators.R: .trend_topics(), citation_normalised(), network_measures(), field_lifecycle().

reference_papers <- function() readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M

# ---- .trend_topics() -------------------------------------------------------------

topic_papers <- data.frame(
  DE = c("MOOC; DASHBOARD", "MOOC", "MOOC; CHATBOT", "CHATBOT; DASHBOARD", "CHATBOT", "CHATBOT"),
  PY = c(2015, 2016, 2017, 2021, 2022, 2023)
)

test_that(".trend_topics() gives the quartiles of the years by hand", {
  topics <- suppressMessages(.trend_topics(topic_papers))
  shown <- topics$trend_topics
  # MOOC: 2015, 2016, 2017 -> q1 2015.5 -> 2016 (a half rounds to even), median 2016, q3 2016.5 -> 2016.
  # DASHBOARD: 2015, 2021 -> q1 2016.5 -> 2016, median 2018, q3 2019.5 -> 2020.
  # CHATBOT: 2017, 2021, 2022, 2023 -> q1 2017 + 0.75 * 4 = 2020, median 2021.5 -> 2022, q3 2022.25 -> 2022.
  expect_identical(shown$term, c("MOOC", "DASHBOARD", "CHATBOT"))
  expect_equal(shown$frequency, c(3, 2, 4))
  expect_equal(shown$year_q1, c(2016, 2016, 2020))
  expect_equal(shown$year_median, c(2016, 2018, 2022))
  expect_equal(shown$year_q3, c(2016, 2020, 2022))
  expect_equal(shown$rank, c(1, 1, 1))
  expect_identical(names(topics), c("trend_topics", "terms"))
  expect_identical(topics$terms$status, rep("shown", 3))
})

test_that(".trend_topics() makes bibliometrix's selection visible", {
  # min_freq = 3 leaves DASHBOARD (2 appearances) out.
  expect_message(topics <- .trend_topics(topic_papers, min_freq = 3), "1 below min_freq = 3")
  expect_identical(topics$trend_topics$term, c("MOOC", "CHATBOT"))
  expect_identical(topics$terms$status[topics$terms$term == "DASHBOARD"], "below_min_freq")
  # Two terms of the same median year: n_per_year = 1 keeps the more frequent one.
  same_year <- data.frame(DE = c("A; B", "A", "A; B"), PY = c(2019, 2020, 2021))
  one <- suppressMessages(.trend_topics(same_year, n_per_year = 1))
  expect_identical(one$trend_topics$term, "A")
  expect_identical(one$terms$status, c("shown", "beyond_n_per_year"))
  expect_equal(one$terms$rank, c(1, 2))
  # median_years leaves CHATBOT (median 2022) out.
  windowed <- suppressMessages(.trend_topics(topic_papers, median_years = c(2010, 2020)))
  expect_identical(windowed$trend_topics$term, c("MOOC", "DASHBOARD"))
  expect_identical(windowed$terms$status[windowed$terms$term == "CHATBOT"], "outside_median_years")
})

test_that(".trend_topics() counts a term written twice twice, and says what it leaves out", {
  twice <- data.frame(DE = c("MOOC; MOOC", "MOOC", "CHATBOT"), PY = c(2020, NA, 2022))
  expect_message(topics <- .trend_topics(twice, min_freq = 1), "1 appearances on 1 papers without a year")
  expect_equal(topics$terms$frequency[topics$terms$term == "MOOC"], 2)
})

test_that(".trend_topics() invariants: ordered quartiles, appearances add up, row order does not matter", {
  papers <- reference_papers()
  # Records repeated under one SR are read once, the first of them: the invariance holds on distinct records.
  papers <- papers[!duplicated(papers$SR), ]
  topics <- suppressMessages(.trend_topics(papers, min_freq = 1))
  terms <- topics$terms
  expect_true(all(terms$year_q1 <= terms$year_median & terms$year_median <= terms$year_q3))
  counted <- .bb_table(papers[!is.na(papers$PY), ], "keywords", NULL, ";")
  expect_equal(sum(terms$frequency), length(counted$term))
  shuffled <- papers[rev(seq_len(nrow(papers))), ]
  again <- suppressMessages(.trend_topics(shuffled, min_freq = 1))
  expect_identical(again$terms, terms)
})

test_that(".trend_topics() refuses bad arguments by class", {
  expect_error(.trend_topics(topic_papers, min_freq = 0), class = "scientometrics_bad_input")
  expect_error(.trend_topics(topic_papers, n_per_year = 1.5), class = "scientometrics_bad_input")
  expect_error(.trend_topics(topic_papers, median_years = 2020), class = "scientometrics_bad_input")
  expect_error(.trend_topics(topic_papers, median_years = c(2022, 2020)), class = "scientometrics_bad_input")
  expect_error(.trend_topics(data.frame(DE = "A", PY = NA_real_)), class = "scientometrics_bad_input")
  expect_error(suppressMessages(.trend_topics(topic_papers, min_freq = 10)), class = "scientometrics_bad_input")
  expect_error(.trend_topics(data.frame(DE = "A")), class = "scientometrics_bad_input")
})

test_that(".trend_topics() equals bibliometrix::fieldByYear() on the fixture", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  papers <- reference_papers()
  # fieldByYear() stops on repeated SR, and counts the terms of undated papers: both are taken away first.
  papers <- papers[!duplicated(papers$SR) & !is.na(papers$PY), ]
  as_here <- \(item) trimws(gsub("\\s+|\\.|\\,", " ", toupper(as.character(item))))
  lapply(c(DE = "keywords", ID = "keywords_plus"), \(what) {
    field <- if (what == "keywords") "DE" else "ID"
    theirs <- suppressMessages(bibliometrix::fieldByYear(papers, field = field, graph = FALSE))
    ours <- suppressMessages(.trend_topics(papers, what = what))
    every <- as.data.frame(theirs$df)
    every <- every[every$freq > 0, ]
    every$term <- as_here(every$item)
    both <- merge(every, ours$terms, by = "term")
    expect_equal(nrow(both), nrow(ours$terms))
    expect_equal(both$freq, both$frequency)
    expect_equal(both$year_q1.x, both$year_q1.y)
    expect_equal(both$year_med, both$year_median)
    expect_equal(both$year_q3.x, both$year_q3.y)
    shown <- as.data.frame(theirs$df_graph)
    expect_identical(as_here(shown$item), ours$trend_topics$term)
    expect_equal(shown$year_med, ours$trend_topics$year_median)
  })
})

test_that(".trend_topics() draws its figure", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  figure <- plot(suppressMessages(.trend_topics(topic_papers)))
  expect_s3_class(figure, "ggplot")
  expect_no_error(ggplot2::ggplot_build(figure))
})

# ---- citation_normalised() -----------------------------------------------------

cited_papers <- data.frame(
  SR = c("KIM J, 2020, J A", "LEE A, 2020, J B", "KIM J, 2021, J A", "CHO M, 2021, J B"),
  AU = c("KIM J;LEE A", "LEE A", "KIM J", "CHO M"),
  SO = c("J A", "J B", "J A", "J B"),
  AU_CO = c("FINLAND;SPAIN", "SPAIN", "FINLAND;FINLAND", "CHINA"),
  PY = c(2020, 2020, 2021, 2021),
  TC = c(30, 10, 4, 12)
)

test_that("citation_normalised() divides by the mean of the year, by hand", {
  scored <- citation_normalised(cited_papers)
  papers <- scored$normalized_citations
  # 2020: mean (30 + 10) / 2 = 20 -> 1.5 and 0.5. 2021: mean (4 + 12) / 2 = 8 -> 0.5 and 1.5.
  expect_identical(papers$paper, c("CHO M, 2021, J B", "KIM J, 2020, J A", "KIM J, 2021, J A", "LEE A, 2020, J B"))
  expect_equal(papers$ncs_within_data, c(1.5, 1.5, 0.5, 0.5))
  expect_equal(papers$year_mean_citations, c(8, 20, 8, 20))
  expect_equal(scored$years$mean_citations, c(20, 8))
  expect_identical(names(scored), c("normalized_citations", "years"))
})

test_that("citation_normalised() gives the mean ratio of authors, sources and countries, by hand", {
  authors <- citation_normalised(cited_papers, by = "authors", order_by = "mean")$normalized_citations
  # CHO M: 1.5. KIM J: (1.5 + 0.5) / 2 = 1, citations 30 + 4. LEE A: (1.5 + 0.5) / 2 = 1, citations 30 + 10.
  expect_identical(authors$name, c("CHO M", "KIM J", "LEE A"))
  expect_equal(authors$mean_ncs_within_data, c(1.5, 1, 1))
  expect_equal(authors$citations, c(12, 34, 40))
  expect_equal(authors$mean_citations, c(12, 17, 20))
  sources <- citation_normalised(cited_papers, by = "sources")$normalized_citations
  expect_equal(sources$mean_ncs_within_data, c(1, 1))
  # FINLAND twice on one paper is that paper once: papers 1 (1.5) and 3 (0.5).
  countries <- citation_normalised(cited_papers, by = "countries")$normalized_citations
  expect_equal(countries$papers[countries$name == "FINLAND"], 2)
  expect_equal(countries$mean_ncs_within_data[countries$name == "FINLAND"], 1)
  expect_equal(countries$mean_ncs_within_data[countries$name == "SPAIN"], 1)
  expect_message(few <- citation_normalised(cited_papers, by = "authors", min_papers = 2), "1 of 3 authors")
  expect_identical(few$normalized_citations$name, c("KIM J", "LEE A"))
})

test_that("citation_normalised() invariants: mean 1 in every year, scale free", {
  papers <- reference_papers()
  scored <- suppressMessages(citation_normalised(papers, n = Inf))$normalized_citations
  by_year <- tapply(scored$ncs_within_data, scored$year, mean)
  expect_equal(as.vector(by_year), rep(1, length(by_year)))
  tripled <- within(papers, TC <- 3 * as.numeric(TC))
  again <- suppressMessages(citation_normalised(tripled, n = Inf))$normalized_citations
  expect_equal(again$ncs_within_data, scored$ncs_within_data)
})

test_that("citation_normalised() says what it leaves out", {
  gaps <- cited_papers
  gaps$PY[1L] <- NA
  gaps$TC[2L] <- NA
  expect_message(citation_normalised(gaps), "1 papers without a year")
  expect_message(citation_normalised(gaps), "1 papers without `TC`")
  uncited <- within(cited_papers, TC <- c(0, 0, 4, 12))
  expect_message(scored <- citation_normalised(uncited, n = Inf), "no paper of 2020 is cited")
  expect_true(all(is.na(scored$normalized_citations$ncs_within_data[scored$normalized_citations$year == 2020])))
  no_source <- within(cited_papers, SO <- c("J A", NA, "J A", "J B"))
  expect_message(citation_normalised(no_source, by = "sources"), "1 papers without an entry of sources")
})

test_that("citation_normalised() refuses bad arguments by class", {
  expect_error(citation_normalised(cited_papers, citations = "LCS"), class = "scientometrics_bad_input")
  expect_error(citation_normalised(cited_papers, n = 0), class = "scientometrics_bad_input")
  expect_error(citation_normalised(cited_papers, min_papers = -1), class = "scientometrics_bad_input")
  expect_error(citation_normalised(within(cited_papers, PY <- NA)), class = "scientometrics_bad_input")
  expect_error(citation_normalised(cited_papers[c("AU", "PY", "TC")]), class = "scientometrics_bad_input")
})

test_that("citation_normalised() equals bibliometrix::normalizeCitationScore() on the fixture", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  papers <- reference_papers()
  # The one paper without a year is left out here; bibliometrix compares it with itself.
  dated <- papers[!is.na(papers$PY), ]
  tolerance <- sqrt(.Machine$double.eps)
  theirs <- bibliometrix::normalizeCitationScore(dated, field = "documents", impact.measure = "global")
  ours <- citation_normalised(dated, n = Inf)$normalized_citations
  theirs <- theirs[order(theirs$documents, theirs$PY, theirs$TC, theirs$MNGCS), ]
  ours <- ours[order(ours$paper, ours$year, ours$citations, ours$ncs_within_data), ]
  expect_equal(nrow(ours), nrow(theirs))
  expect_equal(ours$ncs_within_data, theirs$MNGCS, tolerance = tolerance)
  expect_equal(ours$paper, theirs$documents)
  # Authors: in this data no name is part of another, so bibliometrix's regexpr() finds the same papers.
  theirs <- bibliometrix::normalizeCitationScore(dated, field = "authors", impact.measure = "global")
  ours <- citation_normalised(dated, by = "authors", n = Inf)$normalized_citations
  both <- merge(theirs, ours, by.x = "authors", by.y = "name")
  expect_equal(nrow(both), nrow(theirs))
  expect_equal(both$papers, both$NP)
  expect_equal(both$mean_ncs_within_data, both$MNGCS, tolerance = tolerance)
  expect_equal(both$mean_citations, both$TC, tolerance = tolerance)
  # Sources: bibliometrix keeps the commas and makes a group of the paper without a source.
  theirs <- bibliometrix::normalizeCitationScore(dated, field = "sources", impact.measure = "global")
  theirs <- theirs[!is.na(theirs$sources), ]
  theirs$sources <- gsub(",", "", theirs$sources, fixed = TRUE)
  ours <- suppressMessages(citation_normalised(dated, by = "sources", n = Inf))$normalized_citations
  both <- merge(theirs, ours, by.x = "sources", by.y = "name")
  expect_equal(nrow(both), nrow(theirs))
  expect_equal(both$papers, both$NP)
  expect_equal(both$mean_ncs_within_data, both$MNGCS, tolerance = tolerance)
})

test_that("citation_normalised() reads an author's papers exactly, where bibliometrix matches part of a name", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  overlap <- data.frame(SR = c("a", "b", "c"), AU = c("LI J", "LI JX", "LI J;KIM A"), PY = 2020, TC = c(10, 2, 0))
  ours <- citation_normalised(overlap, by = "authors")$normalized_citations
  theirs <- bibliometrix::normalizeCitationScore(overlap, field = "authors", impact.measure = "global")
  # LI J writes papers a and c; bibliometrix's regexpr("LI J") also takes LI JX's paper b.
  expect_equal(ours$papers[ours$name == "LI J"], 2)
  expect_equal(theirs$NP[theirs$authors == "LI J"], 3)
})

test_that("citation_normalised() draws its figure", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  figure <- plot(citation_normalised(cited_papers, by = "authors"))
  expect_s3_class(figure, "ggplot")
  expect_no_error(ggplot2::ggplot_build(figure))
})

# ---- network_measures() ---------------------------------------------------------

# A triangle A-B-C with D hanging from C.
small_network <- function(weight = c(1, 1, 1, 1)) {
  structure(data.frame(from = c("A", "B", "A", "C"), to = c("B", "C", "C", "D"), weight = weight, count = c(1, 1, 1, 1)),
            class = c("bibnets_network", "data.frame"))
}

test_that("network_measures() gives the measures of a small network, by hand", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  measured <- network_measures(small_network(), seed = 1)
  value <- stats::setNames(measured$network_measures$value, measured$network_measures$measure)
  expect_equal(value[["nodes"]], 4)
  expect_equal(value[["links"]], 4)
  # Density 4 / choose(4, 2). Transitivity 3 x 1 triangle / (1 + 1 + 3 + 0) connected triples = 0.6.
  expect_equal(value[["density"]], 4 / 6)
  expect_equal(value[["transitivity"]], 0.6)
  # Paths: AB 1, AC 1, AD 2, BC 1, BD 2, CD 1 -> diameter 2, mean 8 / 6.
  expect_equal(value[["diameter"]], 2)
  expect_equal(value[["mean_path_length"]], 8 / 6)
  # Degree centralisation: ((3 - 2) + (3 - 2) + (3 - 1)) / ((4 - 1) (4 - 2)) = 4 / 6.
  expect_equal(value[["degree_centralization"]], 4 / 6)
  expect_equal(value[["components"]], 1)
  nodes <- measured$nodes
  expect_identical(nodes$node[1L], "C")
  expect_equal(nodes$degree_centrality[nodes$node == "C"], 1)
  # C lies on the shortest paths A-D and B-D: 2 of choose(3, 2) = 3 pairs.
  expect_equal(nodes$betweenness[nodes$node == "C"], 2 / 3)
  expect_equal(nodes$betweenness[nodes$node == "D"], 0)
  expect_identical(names(measured), c("network_measures", "nodes", "communities", "degree_distribution"))
  expect_equal(measured$degree_distribution$degree, c(1, 2, 3))
  expect_equal(measured$degree_distribution$cumulative, c(1, 3 / 4, 1 / 4))
})

test_that("network_measures() uses the weights only when asked: as strengths, and as lengths 1 / weight", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  heavy <- small_network(weight = c(4, 1, 1, 2))
  plain <- network_measures(heavy, seed = 1)
  weighted <- network_measures(heavy, weighted = TRUE, seed = 1)
  expect_equal(plain$network_measures$value[plain$network_measures$measure == "diameter"], 2)
  # Weighted: the longest shortest path is B-D, 1 / 1 + 1 / 2 = 1.5 (A-D is 1 / 1 + 1 / 2 too).
  expect_equal(weighted$network_measures$value[weighted$network_measures$measure == "diameter"], 1.5)
  expect_equal(weighted$nodes$strength[weighted$nodes$node == "A"], 5)
  expect_equal(plain$nodes$strength, weighted$nodes$strength)
  expect_error(network_measures(small_network(weight = c(1, 0, 1, 1)), weighted = TRUE, seed = 1), class = "scientometrics_bad_input")
})

test_that("network_measures() invariants: PageRank adds to 1, communities cover every node", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  measured <- suppressMessages(network_measures(reference_papers(), network = "authors", seed = 1))
  expect_equal(sum(measured$nodes$pagerank), 1)
  expect_equal(sum(measured$communities$nodes), nrow(measured$nodes))
  expect_equal(sum(measured$degree_distribution$proportion), 1)
  expect_equal(sum(measured$communities$links_within) + sum(measured$communities$links_out) / 2,
               measured$network_measures$value[measured$network_measures$measure == "links"])
})

test_that("network_measures() runs a stochastic algorithm from several seeds and puts the random state back", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  papers <- reference_papers()
  set.seed(3)
  before <- .Random.seed
  first <- suppressMessages(network_measures(papers, communities = "louvain", starts = 5, seed = 1))
  expect_identical(.Random.seed, before)
  again <- suppressMessages(network_measures(papers, communities = "louvain", starts = 5, seed = 1))
  expect_identical(again$nodes, first$nodes)
  value <- stats::setNames(first$network_measures$value, first$network_measures$measure)
  expect_equal(value[["community_runs"]], 5)
  expect_true(value[["community_partitions"]] >= 1 && value[["community_partitions"]] <= 5)
  expect_true(value[["community_agreement"]] <= 1)
  none <- network_measures(small_network(), communities = "none", seed = 1)
  expect_null(none$communities)
  expect_true(all(is.na(none$nodes$community)))
})

test_that("network_measures() leaves out links of a node to itself, with a message", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  looped <- small_network()
  looped <- structure(rbind(as.data.frame(looped), data.frame(from = "A", to = "A", weight = 1, count = 1)),
                      class = c("bibnets_network", "data.frame"))
  expect_message(measured <- network_measures(looped, seed = 1), "1 links of a node to itself")
  expect_equal(measured$network_measures$value[measured$network_measures$measure == "links"], 4)
})

test_that("network_measures() gives no closeness centralisation for a network of several components", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  apart <- structure(data.frame(from = c("A", "C"), to = c("B", "D"), weight = 1, count = 1),
                     class = c("bibnets_network", "data.frame"))
  expect_message(measured <- network_measures(apart, seed = 1), "2 components")
  value <- stats::setNames(measured$network_measures$value, measured$network_measures$measure)
  expect_equal(value[["components"]], 2)
  expect_equal(value[["largest_component"]], 2)
  expect_true(is.na(value[["closeness_centralization"]]))
  # Within each pair, every node reaches the other at distance 1: closeness 1.
  expect_equal(measured$nodes$closeness, rep(1, 4))
})

test_that("network_measures() refuses bad arguments by class", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  expect_error(network_measures(small_network(), weighted = "yes", seed = 1), class = "scientometrics_bad_input")
  expect_error(network_measures(small_network(), starts = 0, seed = 1), class = "scientometrics_bad_input")
  expect_error(network_measures(small_network(), seed = -1), class = "scientometrics_bad_input")
  expect_error(network_measures(small_network(), communities = "spectral", seed = 1), class = "error")
  empty <- structure(data.frame(from = "A", to = "A", weight = 1, count = 1), class = c("bibnets_network", "data.frame"))
  expect_error(suppressMessages(network_measures(empty, seed = 1)), class = "scientometrics_bad_input")
})

test_that("network_measures() equals bibliometrix::networkStat() on the same igraph graph and on its own network", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  tolerance <- sqrt(.Machine$double.eps)
  # biblioNetwork() stops on repeated SR: the fixture is read once per SR by both packages.
  papers <- reference_papers()
  papers <- papers[!duplicated(papers$SR), ]
  compare <- \(theirs, ours) {
    value <- stats::setNames(ours$network_measures$value, ours$network_measures$measure)
    expect_equal(value[["nodes"]], theirs$network$networkSize)
    expect_equal(value[["density"]], theirs$network$networkDensity, tolerance = tolerance)
    expect_equal(value[["transitivity"]], theirs$network$networkTransitivity, tolerance = tolerance)
    expect_equal(value[["diameter"]], theirs$network$networkDiameter)
    expect_equal(value[["mean_path_length"]], theirs$network$NetworkAverPathLeng, tolerance = tolerance)
    expect_equal(ours$degree_distribution$cumulative,
                 theirs$network$networkDegreeDist[ours$degree_distribution$degree + 1], tolerance = tolerance)
    vertex <- theirs$vertex
    both <- merge(vertex, ours$nodes, by.x = "vertexID", by.y = "node")
    expect_equal(nrow(both), nrow(ours$nodes))
    expect_equal(both$degree_centrality, both$vertexCentrDegree, tolerance = tolerance)
    expect_equal(both$closeness, both$vertexCentrCloseness, tolerance = tolerance)
    expect_equal(both$betweenness, both$vertexCentrBetweenness, tolerance = tolerance)
    expect_equal(both$eigenvector, both$vertexCentrEigen, tolerance = tolerance)
    expect_equal(both$pagerank, both$vertexPageRank, tolerance = tolerance)
    expect_equal(both$hub, both$vertexHub, tolerance = tolerance)
    expect_equal(both$authority, both$vertexAuthority, tolerance = tolerance)
  }
  lapply(list(c("collaboration", "authors", "authors"), c("co-occurrences", "author_keywords", "keywords")), \(spec) {
    matrix_of <- bibliometrix::biblioNetwork(papers, analysis = spec[1L], network = spec[2L], sep = ";")
    theirs <- suppressWarnings(bibliometrix::networkStat(matrix_of, stat = "all", type = "all"))
    # Each package's own network from the same papers.
    compare(theirs, suppressMessages(network_measures(papers, network = spec[3L], seed = 1)))
    # bibliometrix's own graph given to network_measures(): the same igraph object.
    links <- igraph::as_data_frame(theirs$graph, what = "edges")
    edges <- structure(data.frame(from = links$from, to = links$to, weight = 1, count = 1),
                       class = c("bibnets_network", "data.frame"))
    ours <- network_measures(edges, seed = 1)
    compare(theirs, ours)
    value <- stats::setNames(ours$network_measures$value, ours$network_measures$measure)
    lapply(c("degree", "closeness", "betweenness", "eigenvector"), \(type) {
      one <- bibliometrix::networkStat(theirs$graph, stat = "network", type = type)$network
      expected <- switch(type, degree = one$networkCentrDegree, closeness = one$networkCentrCloseness,
                         betweenness = one$networkCentrbetweenness, eigenvector = one$networkCentrEigen)
      # Degree: Freeman's maximum (n - 1)(n - 2) here, igraph's default n (n - 1) in bibliometrix.
      nodes <- value[["nodes"]]
      if (type == "degree") expected <- expected * nodes / (nodes - 2)
      expect_equal(value[[paste0(type, "_centralization")]], expected, tolerance = tolerance)
    })
  })
})

test_that("network_measures() draws its figure", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  figure <- plot(network_measures(small_network(), seed = 1))
  expect_s3_class(figure, "ggplot")
  expect_no_error(ggplot2::ggplot_build(figure))
})

# ---- field_lifecycle() ---------------------------------------------------------------

test_that("the life-cycle curve: annual papers are the increase of the cumulative curve, 10% and 90% delta_t apart", {
  # K = 1000, peak at t = 10, delta_t = 8.
  t <- seq(1, 20, by = 0.5)
  step <- 1e-5
  slope <- (.lc_cumulative(t + step, 1000, 10, 8) - .lc_cumulative(t - step, 1000, 10, 8)) / (2 * step)
  expect_equal(.lc_annual(t, 1000, 10, 8), slope, tolerance = 1e-7)
  # At peak -/+ delta_t / 2: 1000 / (1 + exp(+/- log(81) / 2)) = 1000 / (1 + 9) and 1000 / (1 + 1 / 9).
  expect_equal(.lc_cumulative(10 - 4, 1000, 10, 8), 100)
  expect_equal(.lc_cumulative(10 + 4, 1000, 10, 8), 900)
  # Peak papers: K log(81) / (4 delta_t).
  expect_equal(.lc_annual(10, 1000, 10, 8), 1000 * log(81) / 32)
})

test_that("field_lifecycle() finds the parameters of a logistic production", {
  # Papers drawn from K = 1e5, peak in 2012 (t = 13), delta_t = 9; rounding to whole papers is the only noise.
  counts <- round(.lc_annual(1:25, 1e5, 13, 9))
  papers <- data.frame(PY = rep(2000:2024, times = counts))
  cycle <- field_lifecycle(papers)
  estimate <- stats::setNames(cycle$life_cycle$estimate, cycle$life_cycle$parameter)
  expect_equal(estimate[["K"]], 1e5, tolerance = 1e-3)
  expect_equal(estimate[["peak_year"]], 2012, tolerance = 1e-5)
  expect_equal(estimate[["delta_t"]], 9, tolerance = 1e-3)
  expect_equal(estimate[["year_10_percent"]], estimate[["peak_year"]] - estimate[["delta_t"]] / 2)
  expect_equal(estimate[["peak_papers"]], estimate[["K"]] * log(81) / (4 * estimate[["delta_t"]]))
  limits <- cycle$life_cycle[1:3, ]
  expect_true(all(limits$conf_low < limits$estimate & limits$estimate < limits$conf_high))
  expect_equal(cycle$fit$value[cycle$fit$measure == "converged"], 1)
  expect_equal(cycle$fit$value[cycle$fit$measure == "peak_in_data"], 1)
  expect_identical(names(cycle), c("life_cycle", "fit", "fitted"))
  expect_equal(cycle$fitted$papers, counts)
  expect_equal(cycle$fitted$cumulative, cumsum(counts))
})

test_that("field_lifecycle() reports a fit that does not converge, and a peak beyond the data", {
  stuck <- data.frame(PY = rep(2001:2006, times = c(10, 1, 1, 1, 1, 1)))
  expect_warning(cycle <- field_lifecycle(stuck), class = "scientometrics_no_converge")
  expect_equal(cycle$fit$value[cycle$fit$measure == "converged"], 0)
  expect_true(all(is.na(cycle$life_cycle$conf_low)))
  rising <- data.frame(PY = rep(2000:2020, times = round(2 * 1.25^(0:20))))
  expect_message(field_lifecycle(rising), "after the last year of the data")
})

test_that("field_lifecycle() fills the years without papers, forecasts only when asked, and refuses bad arguments", {
  gap <- data.frame(PY = rep(c(2001:2005, 2007:2012), times = c(1, 3, 6, 10, 14, 15, 12, 8, 5, 3, 1)))
  cycle <- suppressWarnings(field_lifecycle(gap))
  expect_equal(cycle$fitted$year, 2001:2012)
  expect_equal(cycle$fitted$papers[cycle$fitted$year == 2006], 0)
  ahead <- suppressWarnings(field_lifecycle(gap, forecast = 3))
  expect_equal(nrow(ahead$fitted), 15)
  expect_true(all(is.na(utils::tail(ahead$fitted$papers, 3))))
  expect_error(field_lifecycle(data.frame(PY = c(2001, 2002, 2003))), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(gap, forecast = -1), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(gap, conf_level = 2), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(gap, drop_last = NA), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(data.frame(AU = "A")), class = "scientometrics_bad_input")
})

test_that("field_lifecycle() reaches bibliometrix::lifeCycle() on the fixture, to its optimiser's tolerance", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  papers <- reference_papers()
  counts <- as.data.frame(table(PY = papers$PY))
  counts <- data.frame(PY = as.numeric(as.character(counts$PY)), n = counts$Freq)
  theirs <- bibliometrix::lifeCycle(counts, plot = FALSE)
  ours <- suppressMessages(field_lifecycle(papers))
  estimate <- stats::setNames(ours$life_cycle$estimate, ours$life_cycle$parameter)
  # The same least-squares fit; bibliometrix stops L-BFGS-B at its default tolerance, nls() goes on to the minimum.
  expect_equal(estimate[["K"]], theirs$parameters_real_years$K, tolerance = 1e-6)
  expect_equal(estimate[["peak_year"]], theirs$parameters_real_years$tm_year, tolerance = 1e-6)
  expect_equal(estimate[["delta_t"]], theirs$parameters_real_years$delta_t, tolerance = 1e-6)
  expect_equal(ours$fit$value[ours$fit$measure == "r_squared"], theirs$metrics$R_squared, tolerance = 1e-6)
  ours_sse <- sum((ours$fitted$papers - ours$fitted$fitted)^2)
  theirs_sse <- sum(theirs$residuals^2)
  expect_true(ours_sse <= theirs_sse * (1 + 1e-9))
})

test_that("field_lifecycle() draws its figure", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(PY = rep(2005:2020, times = c(1, 2, 4, 7, 12, 19, 27, 34, 38, 37, 32, 25, 17, 11, 7, 4)))
  figure <- plot(field_lifecycle(papers, forecast = 3))
  expect_s3_class(figure, "ggplot")
  expect_no_error(ggplot2::ggplot_build(figure))
})

test_that("citation_normalised() adds impact up, and shares a paper among its authors when asked", {
  # Means of the years: 2020 (30 + 10) / 2 = 20; 2021 (4 + 12) / 2 = 8. Ratios of the four papers: 1.5, 0.5, 0.5, 1.5.
  full <- citation_normalised(cited_papers, by = "authors", counting = "full")$normalized_citations
  # By the total, the two authors of two papers come before the author of one, whose mean is the highest.
  expect_identical(full$name, c("KIM J", "LEE A", "CHO M"))
  expect_equal(full$total_ncs_within_data, c(1.5 + 0.5, 1.5 + 0.5, 1.5))
  # With the whole paper to each author, the credit is the papers and the credited citations the citations.
  expect_equal(full$credit, full$papers)
  expect_equal(full$credited_citations, full$citations)
  # Equal shares: KIM J has half of paper 1 and all of paper 3; LEE A the other half of paper 1 and all of paper 2.
  half <- citation_normalised(cited_papers, by = "authors", counting = "fractional")$normalized_citations
  kim <- subset(half, name == "KIM J")
  expect_equal(c(kim$credit, kim$credited_citations, kim$total_ncs_within_data), c(1.5, 30 / 2 + 4, 1.5 / 2 + 0.5))
  lee <- subset(half, name == "LEE A")
  expect_equal(c(lee$credit, lee$credited_citations, lee$total_ncs_within_data), c(1.5, 30 / 2 + 10, 1.5 / 2 + 0.5))
  # Shared, every paper is given away once: the credits add to the papers, the credited citations to the citations.
  expect_equal(sum(half$credit), nrow(cited_papers))
  expect_equal(sum(half$credited_citations), sum(cited_papers$TC))
  expect_equal(sum(citation_normalised(cited_papers, by = "authors", counting = "harmonic")[[1]]$credited_citations),
               sum(cited_papers$TC))
  # The means do not move with the counting.
  expect_equal(half$mean_ncs_within_data[match(full$name, half$name)], full$mean_ncs_within_data)
  # Sources and countries have no byline to share by.
  expect_error(citation_normalised(cited_papers, by = "sources", counting = "fractional"), class = "scientometrics_bad_input")
  expect_error(citation_normalised(cited_papers, by = "authors", order_by = "median"))
})

test_that("citation_normalised() sets the counting asked for beside full and fractional counting", {
  # Three authors on one paper cited 30 in a year whose mean is 20 (ratio 1.5), and a paper of one author (ratio 0.5).
  three <- data.frame(SR = c("A, 2020", "B, 2020"), AU = c("KIM J;LEE A;CHO M", "LEE A"), PY = 2020, TC = c(30, 10))
  scored <- citation_normalised(three, by = "authors")
  expect_named(scored, c("normalized_citations", "years", "credit", "credited_citations"))
  by <- scored$normalized_citations
  # By default the first-last-author-emphasis, normalised: 1, 1/3 and 1/2 of the paper, over their sum 11/6.
  expect_true(all(c("ncs_flae_normalized", "ncs_full", "ncs_fractional") %in% names(by)))
  expect_false(any(c("ncs_harmonic", "ncs_harmonic_parabolic", "ncs_first") %in% names(by)))
  of <- \(name) by[match(name, by$name), ]
  expect_equal(of("KIM J")$ncs_flae_normalized, 1.5 * 1 / (11 / 6))
  expect_equal(of("CHO M")$ncs_flae_normalized, 1.5 * (1 / 2) / (11 / 6))
  expect_equal(of("LEE A")$ncs_flae_normalized, 1.5 * (1 / 3) / (11 / 6) + 0.5)
  expect_equal(by$total_ncs_within_data, by$ncs_flae_normalized)
  expect_equal(c(of("KIM J")$ncs_full, of("KIM J")$ncs_fractional), 1.5 * c(1, 1 / 3))
  expect_equal(c(of("KIM J")$first_author, of("KIM J")$last_author, of("CHO M")$first_author, of("CHO M")$last_author), c(1, 0, 0, 1))
  # LEE A is first on the paper written alone, and last on none (a paper of one author has no last author).
  expect_equal(c(of("LEE A")$first_author, of("LEE A")$last_author), c(1, 0))
  # Every other counting, asked for by name: the share of KIM J, first of three, and of CHO M, last of three.
  share_of <- \(counting, name, ...) {
    table <- citation_normalised(three, by = "authors", counting = counting, ...)$normalized_citations
    table[[paste0("ncs_", counting)]][table$name == name] / 1.5
  }
  others <- c("harmonic_parabolic", "harmonic", "first", "last")
  expect_equal(vapply(others, share_of, numeric(1), name = "KIM J", USE.NAMES = FALSE),
               c(3 / 7, 1 / (1 + 1 / 2 + 1 / 3), 1, 0))
  expect_equal(vapply(others, share_of, numeric(1), name = "CHO M", USE.NAMES = FALSE),
               c(3 / 7, (1 / 3) / (11 / 6), 0, 1))
  # Weights of your own: half, three tenths and a fifth.
  expect_equal(share_of("position_weighted", "CHO M", position_weights = c(0.5, 0.3, 0.2)), 0.2)
  # Under the counting asked for and under fractional counting the papers add to 2 and the citations to 40;
  # full counting gives a paper to each of its authors.
  expect_equal(unname(colSums(scored$credit[c("flae_normalized", "fractional")])), c(2, 2))
  expect_equal(unname(colSums(scored$credited_citations[c("flae_normalized", "fractional")])), c(40, 40))
  expect_equal(sum(scored$credit$full), 4)
  expect_identical(scored$credit$name, by$name)
  # Sources and countries have no byline: no shares, and no counting to ask for.
  expect_false("ncs_full" %in% names(citation_normalised(transform(three, SO = "J"), by = "sources")[[1]]))
  expect_error(citation_normalised(three, by = "authors", counting = "position_weighted"), class = "scientometrics_bad_input")
  expect_error(citation_normalised(three, by = "authors", counting = "flae"), class = "scientometrics_bad_input")
  expect_error(citation_normalised(three, by = "authors", counting = "position_weighted", position_weights = c(1, -1)),
               class = "scientometrics_bad_input")
  expect_error(citation_normalised(transform(three, SO = "J"), by = "sources", position_weights = 1),
               class = "scientometrics_bad_input")
})


test_that(".trend_topics() reads tidy column names as bibliometrix tags", {
  tidy <- data.frame(keywords = topic_papers$DE, year = topic_papers$PY)
  expect_equal(get_results(suppressMessages(.trend_topics(tidy)), "terms"),
               get_results(suppressMessages(.trend_topics(topic_papers)), "terms"))
})

test_that(".trend_topics() refuses a median_years with a missing year by class", {
  expect_error(.trend_topics(topic_papers, median_years = c(NA, 2020)), class = "scientometrics_bad_input")
  expect_error(.trend_topics(topic_papers, sep = c(";", ",")), class = "scientometrics_bad_input")
})

test_that(".trend_topics(): every paper written twice doubles each frequency and keeps each median year", {
  # The median (type 7) of a sample with every value twice is the median of the sample: the middle places of the
  # doubled sample hold the middle values of the original. The quartiles change (MOOC: q1 2015.25 -> 2015).
  # Each copy has its own SR, so the copies are not read as repeated records.
  doubled <- data.frame(DE = rep(topic_papers$DE, 2), PY = rep(topic_papers$PY, 2),
                        SR = paste0("P", seq_len(2 * nrow(topic_papers))))
  once <- get_results(suppressMessages(.trend_topics(topic_papers)), "terms")
  twice <- get_results(suppressMessages(.trend_topics(doubled)), "terms")
  twice <- twice[match(once$term, twice$term), ]
  expect_equal(twice$frequency, 2 * once$frequency)
  expect_equal(twice$year_median, once$year_median)
})

test_that("citation_normalised(): first-last-author-emphasis credit and the total of the ratios, by hand", {
  papers <- data.frame(SR = c("KIM J, 2020, J A", "LEE A, 2020, J B", "KIM J, 2021, J A", "CHO M, 2021, J B"),
                       AU = c("KIM J;LEE A", "LEE A", "KIM J", "CHO M"), PY = c(2020, 2020, 2021, 2021),
                       TC = c(30, 10, 4, 12))
  authors <- get_results(citation_normalised(papers, by = "authors"), "normalized_citations")
  # Paper 1 (ratio 30 / 20 = 1.5) has two authors: weights 1 and 1/2, made to add to 1: 2/3 and 1/3.
  # KIM J: 2/3 of paper 1 and all of paper 3 (4 / 8 = 0.5). LEE A: 1/3 of paper 1 and all of paper 2 (0.5).
  # CHO M: paper 4 (12 / 8 = 1.5). By total, KIM J (1.5, 2 papers) before CHO M (1.5, 1 paper).
  expect_identical(authors$name, c("KIM J", "CHO M", "LEE A"))
  expect_equal(authors$credit, c(2 / 3 + 1, 1, 1 / 3 + 1))
  expect_equal(authors$total_ncs_within_data, c(2 / 3 * 1.5 + 0.5, 1.5, 1 / 3 * 1.5 + 0.5))
  expect_equal(authors$credited_citations, c(2 / 3 * 30 + 4, 12, 1 / 3 * 30 + 10))
  expect_equal(authors$ncs_fractional, c(0.5 * 1.5 + 0.5, 1.5, 0.5 * 1.5 + 0.5))
  expect_equal(authors$ncs_full, c(2, 1.5, 2))
  credit <- get_results(citation_normalised(papers, by = "authors"), "credit")
  expect_identical(names(credit), c("name", "flae_normalized", "full", "fractional"))
  expect_equal(credit$full, c(2, 1, 2))
})

test_that("citation_normalised() refuses an author counting for sources by class", {
  papers <- data.frame(SR = c("A", "B"), SO = c("J A", "J B"), PY = 2020, TC = c(1, 3))
  expect_error(citation_normalised(papers, by = "sources", counting = "fractional"),
               class = "scientometrics_bad_input")
  expect_error(suppressMessages(citation_normalised(papers, by = "sources", min_papers = 5)),
               class = "scientometrics_bad_input")
})

test_that("citation_normalised(): the full credit of every author adds up to the papers times their authors", {
  papers <- data.frame(SR = c("P1", "P2", "P3", "P4"), AU = c("KIM J;LEE A;PARK S", "LEE A", "KIM J;CHO M", "CHO M"),
                       PY = c(2020, 2020, 2021, 2021), TC = c(30, 10, 4, 12))
  authors <- get_results(citation_normalised(papers, by = "authors"), "normalized_citations")
  # A paper is given away once under every sharing but the full one, which gives it to each of its authors.
  expect_equal(sum(authors$credit), 4)
  expect_equal(sum(authors$ncs_fractional), sum(c(1.5, 0.5, 0.5, 1.5)))
  expect_equal(sum(authors$ncs_full), 3 * 1.5 + 0.5 + 2 * 0.5 + 1.5)
  # The order of the rows changes nothing.
  again <- get_results(citation_normalised(papers[4:1, ], by = "authors"), "normalized_citations")
  expect_equal(again, authors)
})

test_that("network_measures() gives closeness and PageRank of the small network, by hand", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  nodes <- get_results(network_measures(small_network(), seed = 1), "nodes")
  # Closeness (n - 1) / sum of distances: C 3 / 3, A and B 3 / (1 + 1 + 2), D 3 / (1 + 2 + 2).
  expect_identical(nodes$node, c("C", "A", "B", "D"))
  expect_equal(nodes$closeness, c(1, 0.75, 0.75, 0.6))
  expect_equal(nodes$degree_centrality, c(3, 2, 2, 1) / 3)
  expect_equal(sum(nodes$pagerank), 1)
  # Undirected: hubs and authorities are the same, scaled to a largest value of 1.
  expect_equal(nodes$hub, nodes$authority)
  expect_equal(max(nodes$eigenvector), 1)
})

test_that("network_measures() refuses an infinite or fractional number of starts and a fractional seed by class", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  expect_error(network_measures(small_network(), starts = Inf, seed = 1), class = "scientometrics_bad_input")
  expect_error(network_measures(small_network(), starts = 2.5, seed = 1), class = "scientometrics_bad_input")
  expect_error(network_measures(small_network(), seed = 1.5), class = "scientometrics_bad_input")
  expect_error(network_measures(data.frame(PY = 2020), seed = 1), class = "scientometrics_bad_input")
})

test_that("network_measures() does not depend on the order or the direction of the links", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("bibnets")
  reversed <- structure(data.frame(from = c("D", "C", "C", "B"), to = c("C", "A", "B", "A"), weight = 1, count = 1),
                        class = c("bibnets_network", "data.frame"))
  forward <- network_measures(small_network(), seed = 1)
  backward <- network_measures(reversed, seed = 1)
  expect_equal(get_results(backward, "network_measures"), get_results(forward, "network_measures"))
  expect_equal(get_results(backward, "nodes"), get_results(forward, "nodes"))
  expect_equal(get_results(backward, "degree_distribution"), get_results(forward, "degree_distribution"))
})

test_that("field_lifecycle(): the derived parameters follow from K, the peak and delta_t", {
  per_year <- c(1, 2, 4, 7, 12, 19, 27, 34, 38, 37, 32, 25, 17, 11, 7, 4)
  cycle <- field_lifecycle(data.frame(year = rep(2005:2020, times = per_year)))
  table <- get_results(cycle, "life_cycle")
  estimate <- stats::setNames(table$estimate, table$parameter)
  k <- estimate[["K"]]
  peak <- estimate[["peak_year"]]
  delta <- estimate[["delta_t"]]
  expect_equal(estimate[["peak_papers"]], k * log(81) / (4 * delta))
  expect_equal(estimate[["year_90_percent"]] - estimate[["year_10_percent"]], delta)
  expect_equal(estimate[["year_99_percent"]], peak + log(99) * delta / log(81))
  # On the log scale, the interval of K is symmetric: estimate^2 = low * high.
  expect_equal(table$conf_low[1L] * table$conf_high[1L], k^2)
  fit <- get_results(cycle, "fit")
  expect_equal(fit$value[fit$measure == "years"], 16)
  fitted <- get_results(cycle, "fitted")
  expect_equal(fitted$cumulative, cumsum(per_year))
  # The sum of squares behind rmse, by hand from the table.
  expect_equal(fit$value[fit$measure == "rmse"], sqrt(mean((fitted$papers - fitted$fitted)^2)))
})

test_that("field_lifecycle() refuses a conf_level of 1, an infinite forecast and a missing year column by class", {
  papers <- data.frame(PY = rep(2001:2006, times = c(1, 3, 6, 6, 3, 1)))
  expect_error(field_lifecycle(papers, conf_level = 1), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(papers, forecast = Inf), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(papers, year = "nope"), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(papers, drop_last = TRUE, span = c(2001, 2003)), class = "scientometrics_bad_input")
})

test_that("field_lifecycle() does not depend on the order of the papers", {
  per_year <- c(1, 2, 4, 7, 12, 19, 27, 34, 38, 37, 32, 25, 17, 11, 7, 4)
  papers <- data.frame(PY = rep(2005:2020, times = per_year))
  forward <- field_lifecycle(papers)
  backward <- field_lifecycle(papers[rev(seq_len(nrow(papers))), , drop = FALSE])
  expect_equal(get_results(backward, "life_cycle"), get_results(forward, "life_cycle"))
  expect_equal(get_results(backward, "fitted"), get_results(forward, "fitted"))
})

test_that("field_lifecycle() leaves a dropped year out of the fit, and keeps a year without papers as 0", {
  years <- 2008:2020
  papers <- data.frame(PY = rep(years, round(60 / (1 + exp(-0.5 * (years - 2014))))))
  dropped <- suppressMessages(field_lifecycle(papers, drop = 2012))
  fitted <- get_results(dropped, "fitted")
  expect_false(2012 %in% fitted$year)
  expect_identical(nrow(fitted), length(years) - 1L)
  # A year with no papers in the data is an observation.
  gap <- suppressMessages(field_lifecycle(papers[papers$PY != 2012, , drop = FALSE]))
  expect_identical(get_results(gap, "fitted")$papers[5], 0L)
  # A dropped last year is the same as data that ends before it.
  expect_equal(get_results(suppressMessages(field_lifecycle(papers, drop = 2020)), "life_cycle"),
               get_results(suppressMessages(field_lifecycle(papers, span = c(2008, 2019))), "life_cycle"))
  expect_error(field_lifecycle(papers, drop = "x"), class = "scientometrics_bad_input")
})
