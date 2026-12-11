quiet <- suppressMessages

# Ten papers, every number of every table worked out by hand below.
#   P1  A          2019   one author
#   P2  A;B        2020
#   P3  A;B        2021   the team of P2 again
#   P4  A;B;C      2021   holds P2 (and A of P1)
#   P5  C;D        2021
#   P6  B;C;D      2022   holds P5
#   P7  D;E        2022
#   P8  E;F;G      2023
#   P9  E;F;G;H    2023   holds P8, of the same year
#   P10 A;D        2024   closes no triangle: A-B-D and A-C-D are open
toy <- data.frame(
  AU = c("A", "A;B", "A;B", "A;B;C", "C;D", "B;C;D", "D;E", "E;F;G", "E;F;G;H", "A;D"),
  PY = c(2019, 2020, 2021, 2021, 2021, 2022, 2022, 2023, 2023, 2024),
  stringsAsFactors = FALSE
)
tables_of <- \(x) get_results(x)

test_that("the sizes of the papers, by hand", {
  x <- quiet(network_hypergraph(toy))
  sizes <- get_results(x, "sizes")
  expect_identical(sizes$size, 1:4)
  expect_identical(sizes$papers, c(1L, 5L, 3L, 1L))
  expect_equal(sizes$share, c(1, 5, 3, 1) / 10)
  yearly <- get_results(x, "sizes_by_year")
  expect_equal(yearly$year, 2019:2024)
  expect_identical(yearly$papers, c(1L, 1L, 3L, 2L, 2L, 1L))
  expect_equal(yearly$mean_size, c(1, 2, 7 / 3, 2.5, 3.5, 2))
  expect_equal(yearly$median_size, c(1, 2, 2, 2.5, 3.5, 2))
  expect_equal(yearly$share_single, c(1, 0, 0, 0, 0, 0))
  expect_equal(yearly$share_above, rep(0, 6))
  classes <- get_results(x, "size_classes")
  expect_identical(levels(classes$class), c("1", "2", "3", "4-5", "6-10", "11-25", "over 25"))
  in_2023 <- subset(classes, year == 2023 & papers > 0)
  expect_identical(as.character(in_2023$class), c("3", "4-5"))
  expect_equal(in_2023$share, c(0.5, 0.5))
  # The shares of each year add to 1.
  expect_equal(as.vector(tapply(classes$share, classes$year, sum)), rep(1, 6))
})

test_that("the entries: papers, co-members, Newman's strength, by hand", {
  nodes <- get_results(quiet(network_hypergraph(toy)), "nodes")
  expect_identical(nodes$name, c("A", "B", "D", "C", "E", "F", "G", "H"))
  expect_identical(nodes$papers, c(5L, 4L, 4L, 3L, 3L, 2L, 2L, 1L))
  # A: B, C, D. D: A, B, C, E. E: D, F, G, H.
  expect_identical(nodes$co_members, c(3L, 3L, 4L, 3L, 4L, 3L, 3L, 3L))
  # Newman's weights of A: AB = 1 + 1 + 1/2, AC = 1/2, AD = 1; their sum, 4, is its papers with others.
  expect_identical(nodes$strength, c(4L, 4L, 4L, 3L, 3L, 2L, 2L, 1L))
  newman_a <- (1 + 1 + 1 / 2) + 1 / 2 + 1
  expect_equal(nodes$strength[1L], newman_a)
})

test_that("the repeat and the freshness of teams, by hand", {
  repetition <- get_results(quiet(network_hypergraph(toy)), "repetition")
  expect_equal(repetition$year, 2020:2024)
  expect_identical(repetition$papers, c(1L, 3L, 2L, 2L, 1L))
  # 2021: P3 repeats P2.
  expect_equal(repetition$share_repeat, c(0, 1 / 3, 0, 0, 0))
  # 2021: P3 0, P4 1/3 (C new), P5 1. 2022: P6 0, P7 1. 2023: the pairs of P8 are of the same year, not earlier.
  expect_equal(repetition$node_freshness, c(1, 4 / 9, 1 / 2, 1, 1))
  # 2021: P3 0, P4 2/3, P5 1. 2022: P6 1/3 (BD new), P7 1.
  expect_equal(repetition$link_freshness, c(1, 5 / 9, 2 / 3, 1, 1))
})

test_that("the encapsulation, the triangles and the edge density, by hand", {
  x <- quiet(network_hypergraph(toy, closure = TRUE))
  nesting <- get_results(x, "nesting")
  expect_identical(nesting$measure, c("encapsulation", "triangles_open", "edge_density"))
  # Encapsulating: P2, P3, P4, P10 (A alone), P6 (C;D), P9 (E;F;G, same year): 6 of the 9 papers of 2 or more.
  expect_equal(nesting$value, c(6 / 9, 2 / 8, 13 / 28))
  expect_equal(nesting$count, c(6, 2, 13))
  expect_equal(nesting$of, c(9, 8, 28))
  encapsulation <- get_results(x, "encapsulation")
  expect_identical(encapsulation$size, 2:4)
  expect_identical(encapsulation$papers, c(5L, 3L, 1L))
  expect_identical(encapsulation$encapsulating, c(3L, 2L, 1L))
  expect_equal(encapsulation$share, c(3 / 5, 2 / 3, 1))
  # Without the triangles (the default), the other measures are the same.
  plain <- get_results(quiet(network_hypergraph(toy)), "nesting")
  expect_identical(plain$measure, c("encapsulation", "edge_density"))
  expect_equal(plain$value, c(6 / 9, 13 / 28))
})

test_that("earlier means an earlier year; without years every other paper counts", {
  later_alone <- data.frame(AU = c("X;Y", "X"), PY = c(2020, 2021))
  dated <- quiet(network_hypergraph(later_alone))
  expect_equal(get_results(dated, "nesting")$value[1L], 0)
  undated <- data.frame(AU = later_alone$AU)
  expect_message(static <- network_hypergraph(undated), "table\\(s\\) left out: sizes_by_year and size_classes")
  expect_equal(get_results(static, "nesting")$value[1L], 1)
  expect_false("repetition" %in% names(get_results(static)))
  expect_false("sizes_by_year" %in% names(get_results(static)))
})

test_that("no table depends on the order of the papers or on the names of the entries", {
  x <- quiet(network_hypergraph(toy))
  # A fixed reordering of the rows, so that no seed is needed.
  shuffled <- toy[c(7, 2, 10, 4, 9, 1, 5, 3, 8, 6), ]
  y <- quiet(network_hypergraph(shuffled))
  expect_equal(get_results(y), get_results(x))
  # Other names, in another alphabetical order: every count is the same, entry by entry.
  renamed <- c(A = "ZED", B = "MU", C = "ALPHA", D = "KAPPA", E = "BETA", F = "YOTA", G = "OMEGA", H = "CHI")
  others <- toy
  others$AU <- vapply(strsplit(toy$AU, ";"), \(parts) paste(renamed[parts], collapse = ";"), character(1))
  z <- quiet(network_hypergraph(others))
  ignore_names <- setdiff(names(get_results(x)), c("nodes", "teams"))
  expect_equal(get_results(z)[ignore_names], get_results(x)[ignore_names])
  # The teams are the same teams, under the other names.
  expect_identical(get_results(z, "teams")$members, "MU; ZED")
  expect_equal(get_results(z, "teams")[c("size", "papers", "first_year", "last_year")],
               get_results(x, "teams")[c("size", "papers", "first_year", "last_year")])
  original <- get_results(x, "nodes")
  moved <- get_results(z, "nodes")
  at <- match(renamed[original$name], moved$name)
  expect_identical(moved$papers[at], original$papers)
  expect_identical(moved$co_members[at], original$co_members)
  expect_identical(moved$strength[at], original$strength)
})

test_that("a max_size above the largest paper is max_size = Inf", {
  four <- quiet(network_hypergraph(toy, max_size = 4))
  every <- quiet(network_hypergraph(toy, max_size = Inf))
  compared <- setdiff(names(get_results(every)), "size_classes")
  expect_equal(get_results(four)[compared], get_results(every)[compared])
  expect_identical(levels(get_results(every, "size_classes")$class), c("1", "2", "3", "4-5", "6-10", "11 or more"))
})

test_that("a paper above max_size is in the sizes and the papers of its entries, and in no measure of pairs", {
  large <- rbind(toy, data.frame(AU = "A;B;C;D;E", PY = 2024))
  expect_message(x <- network_hypergraph(large, max_size = 4),
                 "1 paper has more than 4 authors \\(max_size\\); they count in `sizes`")
  expect_identical(get_results(x, "sizes")$size, 1:5)
  expect_equal(get_results(x, "sizes_by_year")$share_above, c(0, 0, 0, 0, 0, 0.5))
  nodes <- get_results(x, "nodes")
  # A is on six papers now, and still shares papers with B, C and D only; its strength is unchanged.
  expect_identical(nodes$papers[nodes$name == "A"], 6L)
  expect_identical(nodes$co_members[nodes$name == "A"], 3L)
  expect_identical(nodes$strength[nodes$name == "A"], 4L)
  base <- quiet(network_hypergraph(toy, max_size = 4))
  expect_equal(get_results(x, "repetition"), get_results(base, "repetition"))
  expect_equal(get_results(x, "nesting"), get_results(base, "nesting"))
  expect_equal(get_results(x, "encapsulation"), get_results(base, "encapsulation"))
})

test_that("an entry twice on a paper counts once, and empty papers, \"NA\" and spellings are said", {
  twice <- toy
  twice$AU[4] <- "A;B;C;a "
  expect_message(x <- network_hypergraph(twice), "1 entries written twice or more on one paper are counted once there")
  expect_equal(get_results(x), get_results(quiet(network_hypergraph(toy))))
  empty <- rbind(toy, data.frame(AU = c(NA, "", "NA"), PY = 2024))
  expect_message(network_hypergraph(empty), "3 papers without authors are left out")
  expect_message(network_hypergraph(empty), "1 entries written \"NA\" are left out")
  undated <- toy
  undated$PY[2] <- NA
  expect_message(network_hypergraph(undated), "1 paper without a year is left out of the tables by year")
})

test_that("bad input is refused by class", {
  expect_error(network_hypergraph(toy, network = "sources"), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, max_size = 1), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, max_size = 2.5), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, max_size = NA), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, max_size = c(5, 6)), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, network = "keywords"), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, closure = NA), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, n = 0), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(data.frame(AU = c(NA, ""))), class = "scientometrics_bad_input")
  expect_error(network_hypergraph("papers"), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, output = "hypergraph", max_size = 5), class = "scientometrics_bad_input")
})

test_that("without the hypergraphs package the hypergraph is refused and the PageRank left out", {
  local_mocked_bindings(.hy_installed = function() FALSE)
  expect_error(network_hypergraph(toy, output = "hypergraph"), "hypergraphs package",
               class = "scientometrics_missing_package")
  expect_error(network_hypergraph(toy, communities = TRUE), class = "scientometrics_missing_package")
  expect_message(x <- network_hypergraph(toy), "the PageRank of the entries is left out")
  expect_false("pagerank" %in% names(get_results(x, "nodes")))
})

test_that("verbose = TRUE gives the same result and says its end", {
  plain <- quiet(network_hypergraph(toy))
  said <- character()
  told <- withCallingHandlers(network_hypergraph(toy, verbose = TRUE), message = \(m) {
    if (inherits(m, "scientometrics_progress")) said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  expect_identical(told, plain)
  expect_match(said[length(said)], "^network_hypergraph: done in")
  expect_error(network_hypergraph(toy, verbose = "yes"), class = "scientometrics_bad_input")
})

test_that("the result prints its tables and names its figures, which are drawn", {
  x <- quiet(network_hypergraph(toy))
  expect_output(print(x), "Hypergraph of authors: 10 papers, 8 authors")
  expect_output(print(x), "Figures: plot\\(x\\) draws the papers of each size by year")
  expect_s3_class(plot(x), "ggplot")
  expect_s3_class(plot(x, type = "repetition"), "ggplot")
  expect_s3_class(plot(x, type = "nodes"), "ggplot")
  expect_error(plot(x, type = "bogus"), class = "scientometrics_bad_input")
  expect_identical(summary(x)$table, c("sizes", "sizes_by_year", "size_classes", "nodes", "teams", "repetition",
                                       "nesting", "encapsulation"))
  expect_named(as.data.frame(x), c("size", "papers", "share", "teams", "repeated", "most"))
  static <- quiet(network_hypergraph(data.frame(AU = toy$AU)))
  expect_s3_class(plot(static), "ggplot")
  expect_error(plot(static, type = "repetition"), class = "scientometrics_bad_input")
})

test_that("keywords and references are hyperedges too, and `remove` takes entries out", {
  papers <- data.frame(DE = c("MOOC; AI", "AI; MOOC; LMS", "LMS"), CR = c("R1;R2", "R1;R2;R3", "R3"),
                       PY = c(2020, 2021, 2022))
  words <- quiet(network_hypergraph(papers, network = "keywords"))
  expect_identical(get_results(words, "nodes")$name, c("AI", "LMS", "MOOC"))
  # AI;LMS;MOOC holds AI;MOOC of the year before; AI;MOOC holds no paper.
  expect_equal(get_results(words, "nesting")$value[1L], 0.5)
  cited <- quiet(network_hypergraph(papers, network = "references"))
  expect_identical(get_results(cited, "sizes")$size, 1:3)
  removed <- quiet(network_hypergraph(papers, network = "keywords", remove = "lms"))
  expect_identical(get_results(removed, "nodes")$name, c("AI", "MOOC"))
})

test_that("the hypergraph of the hypergraphs package has one hyperedge per paper, and gives the PageRank", {
  skip_if_not_installed("hypergraphs")
  papers <- toy
  papers$id <- sprintf("W%02d", seq_len(nrow(toy)))
  hg <- quiet(network_hypergraph(papers, output = "hypergraph"))
  expect_s3_class(hg, "net_hg")
  expect_identical(sort(colnames(hg$incidence)), papers$id)
  members <- lapply(papers$id, \(id) sort(rownames(hg$incidence)[hg$incidence[, id] > 0]))
  expect_identical(members, lapply(strsplit(papers$AU, ";"), sort))
  ranked <- hypergraphs::hg_pagerank(hg)
  nodes <- get_results(quiet(network_hypergraph(papers)), "nodes")
  expect_equal(nodes$pagerank, ranked$pagerank[match(nodes$name, ranked$node)])
  expect_equal(sum(nodes$pagerank), 1)
})

test_that("the communities name each entry's community and sum up each", {
  skip_if_not_installed("hypergraphs")
  skip_if_not_installed("igraph")
  x <- quiet(network_hypergraph(toy, communities = TRUE, runs = 2))
  found <- get_results(x, "communities")
  summed <- get_results(x, "community_summary")
  expect_identical(found$name, LETTERS[1:8])
  expect_identical(sum(summed$size), 8L)
  expect_identical(summed$community, seq_len(nrow(summed)))
  expect_true(all(diff(summed$size) <= 0))
  expect_true(all(summed$papers_within <= summed$papers))
  # Past 5,000 entries the dense matrix of the hypergraphs package is refused before it is built.
  many <- data.frame(AU = sprintf("X%05d", seq_len(5001L)))
  expect_error(quiet(network_hypergraph(many, communities = TRUE)), "at most 5,000 entries",
               class = "scientometrics_bad_input")
  # Seeded: the same communities again.
  expect_identical(get_results(quiet(network_hypergraph(toy, communities = TRUE, runs = 2)), "communities"), found)
})

test_that("the teams of each size and the teams on more than one paper, by hand", {
  x <- quiet(network_hypergraph(toy))
  sizes <- get_results(x, "sizes")
  # Size 1: {A}. Size 2: {A,B} twice, {C,D}, {D,E}, {A,D}. Size 3: {A,B,C}, {B,C,D}, {E,F,G}. Size 4: {E,F,G,H}.
  expect_identical(sizes$teams, c(1L, 4L, 3L, 1L))
  expect_identical(sizes$repeated, c(0L, 1L, 0L, 0L))
  expect_identical(sizes$most, c(1L, 2L, 1L, 1L))
  teams <- get_results(x, "teams")
  # The table's class and the `n` it was asked for aside, its columns exactly.
  expect_equal(teams, data.frame(size = 2L, papers = 2L, first_year = 2020L, last_year = 2021L, members = "A; B"),
               ignore_attr = TRUE)
  expect_identical(vapply(teams, typeof, character(1)),
                   c(size = "integer", papers = "integer", first_year = "integer", last_year = "integer",
                     members = "character"))
})

test_that("a large team is matched whole, above max_size too, and teams are ordered by papers, then size", {
  consortium <- "A;B;C;D;E;F;G;H;I;J;K;L"
  more <- rbind(toy, data.frame(AU = c(consortium, consortium, consortium, "L;K;J;I;H;G;F;E;D;C;B;A", "C;D"),
                                PY = c(2020, 2022, 2024, 2024, 2024)))
  x <- quiet(network_hypergraph(more, max_size = 4))
  teams <- get_results(x, "teams")
  # The consortium, written in another order once, is one team of four papers; {C,D} is now on two; then {A,B}.
  expect_identical(teams$size, c(12L, 2L, 2L))
  expect_identical(teams$papers, c(4L, 2L, 2L))
  expect_identical(teams$first_year, c(2020L, 2020L, 2021L))
  expect_identical(teams$last_year, c(2024L, 2021L, 2024L))
  expect_identical(teams$members[1L], "A; B; C; D; E; F; G; H; I; J; K; L")
  sizes <- get_results(x, "sizes")
  expect_identical(sizes$most[sizes$size == 12L], 4L)
  expect_identical(sizes$repeated[sizes$size == 2L], 2L)
  # Invariant: the teams do not depend on the order of the papers, nor on max_size.
  shuffled <- quiet(network_hypergraph(more[rev(seq_len(nrow(more))), ], max_size = 4))
  expect_identical(get_results(shuffled, "teams"), teams)
  expect_identical(get_results(quiet(network_hypergraph(more, max_size = Inf)), "teams"), teams)
  # Without years the teams are counted, their years are NA.
  static <- get_results(quiet(network_hypergraph(data.frame(AU = more$AU), max_size = 4)), "teams")
  expect_identical(static$papers, teams$papers)
  expect_true(all(is.na(static$first_year)))
})
