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
  ignore_names <- setdiff(names(get_results(x)), c("nodes", "teams", "cooccurrence", "clusters", "cluster_sets", "ties"))
  expect_identical(get_results(z, "cooccurrence")$members, "MU; ZED")
  expect_equal(get_results(z)[ignore_names], get_results(x)[ignore_names])
  # The teams are the same teams, under the other names.
  expect_identical(get_results(z, "teams")$members, c("MU; ZED", "BETA; OMEGA; YOTA", "ALPHA; KAPPA"))
  expect_equal(get_results(z, "teams")[c("size", "papers", "alone", "first_year", "last_year")],
               get_results(x, "teams")[c("size", "papers", "alone", "first_year", "last_year")])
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
  clustered <- if (requireNamespace("igraph", quietly = TRUE)) c("clusters", "cluster_sets", "ties", "cluster_fit")
  expect_identical(summary(x)$table, c("sizes", "sizes_by_year", "size_classes", "nodes", "teams", "cooccurrence",
                                       clustered, "repetition", "nesting", "encapsulation"))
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

test_that("the teams of each size, and the papers that hold each team, alone or with others, by hand", {
  x <- quiet(network_hypergraph(toy))
  sizes <- get_results(x, "sizes")
  # Teams. Size 1: {A}. Size 2: {A,B} (P2, P3), {C,D}, {D,E}, {A,D}. Size 3: {A,B,C}, {B,C,D}, {E,F,G}.
  # Size 4: {E,F,G,H}. Papers holding all of a team: {A} P1-P4, P10 (5); {A,B} P2, P3, P4 (3); {C,D} P5, P6 (2);
  # {E,F,G} P8, P9 (2); every other team its own paper (1).
  expect_identical(sizes$teams, c(1L, 4L, 3L, 1L))
  expect_identical(sizes$repeated, c(1L, 2L, 1L, 0L))
  expect_identical(sizes$most, c(5L, 3L, 2L, 1L))
  teams <- get_results(x, "teams")
  # The table's class and the `n` it was asked for aside, its columns exactly.
  expect_equal(teams, data.frame(size = c(2L, 3L, 2L), papers = c(3L, 2L, 2L), alone = c(2L, 1L, 1L),
                                 with_others = c(1L, 1L, 1L), first_year = c(2020L, 2023L, 2021L),
                                 last_year = c(2021L, 2023L, 2022L), members = c("A; B", "E; F; G", "C; D")),
               ignore_attr = TRUE)
  expect_identical(vapply(teams, typeof, character(1)),
                   c(size = "integer", papers = "integer", alone = "integer", with_others = "integer",
                     first_year = "integer", last_year = "integer", members = "character"))
  # Invariant: a team is on at least the papers of exactly itself.
  expect_true(all(teams$papers >= teams$alone & teams$alone >= 1L))
})

test_that("a large team is matched whole, above max_size too, and teams are ordered by papers, then size", {
  consortium <- "A;B;C;D;E;F;G;H;I;J;K;L"
  more <- rbind(toy, data.frame(AU = c(consortium, consortium, consortium, "L;K;J;I;H;G;F;E;D;C;B;A", "C;D"),
                                PY = c(2020, 2022, 2024, 2024, 2024)))
  x <- quiet(network_hypergraph(more, max_size = 4))
  teams <- get_results(x, "teams")
  # The consortium, written in another order once, is one team on four papers, and holds every other team of
  # A to H, so each of them gains its four papers: {A,B} 3 + 4, {C,D} 3 + 4, {E,F,G} 2 + 4, the rest 1 + 4.
  expect_identical(teams$members, c("A; B", "C; D", "E; F; G", "E; F; G; H", "A; B; C", "B; C; D", "A; D", "D; E",
                                    "A; B; C; D; E; F; G; H; I; J; K; L"))
  expect_identical(teams$papers, c(7L, 7L, 6L, 5L, 5L, 5L, 5L, 5L, 4L))
  expect_identical(teams$alone, c(2L, 2L, 1L, 1L, 1L, 1L, 1L, 1L, 4L))
  expect_identical(teams$with_others, teams$papers - teams$alone)
  expect_identical(teams$first_year, c(2020L, 2020L, 2020L, 2020L, 2020L, 2020L, 2020L, 2020L, 2020L))
  expect_identical(teams$last_year, rep(2024L, 9L))
  sizes <- get_results(x, "sizes")
  expect_identical(sizes$most[sizes$size == 12L], 4L)
  expect_identical(sizes$most[sizes$size == 1L], 9L)
  expect_identical(sizes$repeated[sizes$size == 2L], 4L)
  # Invariant: the teams do not depend on the order of the papers, nor on max_size.
  shuffled <- quiet(network_hypergraph(more[rev(seq_len(nrow(more))), ], max_size = 4))
  expect_identical(get_results(shuffled, "teams"), teams)
  expect_identical(get_results(quiet(network_hypergraph(more, max_size = Inf)), "teams"), teams)
  # Without years the teams are counted, their years are NA.
  static <- get_results(quiet(network_hypergraph(data.frame(AU = more$AU), max_size = 4)), "teams")
  expect_identical(static$papers, teams$papers)
  expect_true(all(is.na(static$first_year)))
})

test_that("the papers of a team equal a count by brute force on random papers", {
  set.seed(7)
  pool <- LETTERS[1:8]
  cells <- vapply(seq_len(300), \(i) paste(sample(pool, sample(1:5, 1)), collapse = ";"), character(1))
  random <- data.frame(AU = cells, PY = sample(2000:2010, 300, replace = TRUE), stringsAsFactors = FALSE)
  teams <- get_results(quiet(network_hypergraph(random, n = Inf)), "teams")
  sets <- lapply(strsplit(cells, ";"), unique)
  members <- strsplit(teams$members, "; ")
  by_hand <- vapply(members, \(team) sum(vapply(sets, \(set) all(team %in% set), logical(1))), integer(1))
  alone_by_hand <- vapply(members, \(team) sum(vapply(sets, \(set) setequal(team, set), logical(1))), integer(1))
  expect_identical(teams$papers, by_hand)
  expect_identical(teams$alone, alone_by_hand)
})

test_that("the groups together on min_papers papers or more, by hand", {
  x <- quiet(network_hypergraph(toy, min_papers = 2))
  together <- get_results(x, "cooccurrence")
  # Papers of 2 or more: P2 AB, P3 AB, P4 ABC, P5 CD, P6 BCD, P7 DE, P8 EFG, P9 EFGH, P10 AD. On two papers or more:
  # AB (P2-P4; A on 5 papers, B on 4), BC (P4, P6), CD (P5, P6), EF, EG, FG (P8, P9) and the triad EFG (P8, P9).
  expect_equal(together, data.frame(
    size = c(2L, 3L, 2L, 2L, 2L, 2L, 2L), papers = c(3L, 2L, 2L, 2L, 2L, 2L, 2L),
    alone = c(2L, 1L, 0L, 1L, 0L, 0L, 0L), with_others = c(1L, 1L, 2L, 1L, 2L, 2L, 2L),
    overlap = c(3 / 4, 1, 2 / 3, 2 / 3, 1, 1, 1),
    # Papers of the busiest member: A 5, B 4, D 4, E 3, F 2, G 2.
    cohesion = c(3 / 5, 2 / 3, 2 / 4, 2 / 4, 2 / 3, 2 / 3, 1),
    first_year = c(2020L, 2023L, 2021L, 2021L, 2023L, 2023L, 2023L),
    last_year = c(2021L, 2023L, 2022L, 2022L, 2023L, 2023L, 2023L),
    members = c("A; B", "E; F; G", "B; C", "C; D", "E; F", "E; G", "F; G")), ignore_attr = TRUE)
  # Pairs only, and the default of three papers, which only A; B reaches.
  expect_identical(get_results(quiet(network_hypergraph(toy, min_papers = 2, group_size = 2)), "cooccurrence")$members,
                   c("A; B", "B; C", "C; D", "E; F", "E; G", "F; G"))
  expect_identical(get_results(quiet(network_hypergraph(toy)), "cooccurrence")$members, "A; B")
  expect_named(get_results(quiet(network_hypergraph(toy)), "cooccurrence"),
               c("size", "papers", "alone", "with_others", "overlap", "cohesion", "first_year", "last_year", "members"))
  expect_error(network_hypergraph(toy, min_papers = 1), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, group_size = 1), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, group_size = 5, max_size = 4), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, min_papers = 3, output = "hypergraph"), class = "scientometrics_bad_input")
})

test_that("the groups together equal a count by brute force, and do not depend on the order of the papers", {
  set.seed(11)
  pool <- LETTERS[1:9]
  cells <- vapply(seq_len(400), \(i) paste(sample(pool, sample(1:6, 1)), collapse = ";"), character(1))
  random <- data.frame(AU = cells, PY = sample(2000:2010, 400, replace = TRUE), stringsAsFactors = FALSE)
  together <- get_results(quiet(network_hypergraph(random, group_size = 4, min_papers = 3, n = Inf)), "cooccurrence")
  sets <- lapply(strsplit(cells, ";"), unique)
  counted <- sets[lengths(sets) >= 2L]
  # Every group of 2 to 4 of the nine entries, counted over the papers of two entries or more.
  groups <- unlist(lapply(2:4, \(k) utils::combn(pool, k, simplify = FALSE)), recursive = FALSE)
  holds <- vapply(groups, \(group) sum(vapply(counted, \(set) all(group %in% set), logical(1))), integer(1))
  alone <- vapply(groups, \(group) sum(vapply(counted, \(set) setequal(group, set), logical(1))), integer(1))
  frequent <- holds >= 3L
  by_hand <- data.frame(members = vapply(groups[frequent], paste, character(1), collapse = "; "),
                        papers = holds[frequent], alone = alone[frequent], stringsAsFactors = FALSE)
  by_hand <- by_hand[order(by_hand$members), ]
  found <- together[order(together$members), c("members", "papers", "alone")]
  expect_identical(found$members, by_hand$members)
  expect_identical(found$papers, by_hand$papers)
  expect_identical(found$alone, by_hand$alone)
  expect_true(all(together$overlap > 0 & together$overlap <= 1))
  # The cohesion by brute force: the papers over those of the member on most papers, all papers counted.
  degree <- table(unlist(sets))
  cohesion <- holds / vapply(groups, \(group) max(degree[group]), numeric(1))
  by_name <- vapply(groups[frequent], paste, character(1), collapse = "; ")
  expect_equal(together$cohesion[order(together$members)], unname(cohesion[frequent][order(by_name)]))
  shuffled <- random[rev(seq_len(nrow(random))), ]
  expect_identical(get_results(quiet(network_hypergraph(shuffled, group_size = 4, min_papers = 3, n = Inf)),
                               "cooccurrence"), together)
})

test_that("the clusters of the ties, by hand: fractional weights, the entries with min_degree ties, Louvain", {
  skip_if_not_installed("igraph")
  x <- quiet(network_hypergraph(toy, min_papers = 2, min_degree = 1))
  # Ties on two papers or more, each paper adding 1 / (authors - 1): A-B on P2, P3 (1 each) and P4 (1/2); C-D on P5
  # (1) and P6 (1/2); B-C on P4 and P6 (1/2 each); E-F, E-G, F-G on P8 (1/2) and P9 (1/3).
  expect_equal(get_results(x, "ties"), data.frame(
    from = c("A", "C", "B", "E", "E", "F"), to = c("B", "D", "C", "F", "G", "G"), papers = c(3L, 2L, 2L, 2L, 2L, 2L),
    weight = c(2.5, 1.5, 1, 5 / 6, 5 / 6, 5 / 6), cluster = c(2L, 3L, NA, 1L, 1L, 1L)), ignore_attr = TRUE)
  # Modularity with m = 7.5 and the strengths A 2.5, B 3.5, C 2.5, D 1.5, E, F, G 5/3: E; F; G gives
  # 2.5 / 7.5 - (5 / 15)^2, A; B 2.5 / 7.5 - (6 / 15)^2, C; D 1.5 / 7.5 - (4 / 15)^2; A, B, C, D together would give
  # less (5 / 7.5 - (10 / 15)^2 for them).
  by_hand <- (2.5 / 7.5 - (5 / 15)^2) + (2.5 / 7.5 - (6 / 15)^2) + (1.5 / 7.5 - (4 / 15)^2)
  expect_gt(by_hand, (2.5 / 7.5 - (5 / 15)^2) + (5 / 7.5 - (10 / 15)^2))
  expect_equal(get_results(x, "clusters"), data.frame(
    cluster = 1:3, size = c(3L, 2L, 2L), ties = c(3L, 1L, 1L), papers = c(2L, 3L, 2L),
    first_year = c(2023L, 2020L, 2021L), last_year = c(2023L, 2021L, 2022L),
    members = c("E; F; G", "A; B", "C; D")), ignore_attr = TRUE)
  # The sets of each cluster: P2, P3 and P4 give A; B (C is in another cluster), P5 and P6 give C; D, P8 and P9
  # give E; F; G (H has no tie); P10 (A and D) has one entry in each of two clusters and gives none.
  expect_equal(get_results(x, "cluster_sets"), data.frame(
    cluster = 1:3, size = c(3L, 2L, 2L), papers = c(2L, 3L, 2L), members = c("E; F; G", "A; B", "C; D")),
    ignore_attr = TRUE)
  fit <- get_results(x, "cluster_fit")
  expect_equal(fit$modularity, by_hand)
  expect_identical(c(fit$entries, fit$ties, fit$clusters, fit$runs, fit$partitions), c(7L, 6L, 3L, 10L, 1L))
  expect_equal(fit$agreement, 1)
  # Two ties or more keeps B, C, E, F and G (A and D have one); three, as in the default, keeps none.
  expect_identical(get_results(quiet(network_hypergraph(toy, min_papers = 2, min_degree = 2)), "clusters")$members,
                   c("E; F; G", "B; C"))
  none <- quiet(network_hypergraph(toy, min_papers = 2))
  expect_identical(nrow(get_results(none, "clusters")), 0L)
  expect_identical(get_results(none, "cluster_fit")$entries, 0L)
  expect_error(network_hypergraph(toy, min_degree = 0), class = "scientometrics_bad_input")
  expect_error(network_hypergraph(toy, min_degree = 2, output = "hypergraph"), class = "scientometrics_bad_input")
})

test_that("the clusters do not depend on the order of the papers, and leave the random state of the session", {
  skip_if_not_installed("igraph")
  set.seed(5)
  pool <- sprintf("author%02d", 1:30)
  # Three teams of ten that write mostly within themselves.
  cells <- vapply(seq_len(600), \(i) {
    team <- pool[(sample(0:2, 1) * 10) + seq_len(10)]
    paste(sample(c(team, sample(pool, 1)), sample(2:4, 1)), collapse = ";")
  }, character(1))
  random <- data.frame(AU = cells, PY = sample(2000:2010, 600, replace = TRUE), stringsAsFactors = FALSE)
  set.seed(99)
  before <- stats::runif(1)
  set.seed(99)
  x <- quiet(network_hypergraph(random, min_papers = 3))
  expect_identical(stats::runif(1), before)
  shuffled <- quiet(network_hypergraph(random[rev(seq_len(nrow(random))), ], min_papers = 3))
  expect_identical(get_results(shuffled, "clusters"), get_results(x, "clusters"))
  expect_identical(get_results(shuffled, "ties"), get_results(x, "ties"))
  # The three teams come back as the three clusters.
  members <- strsplit(get_results(x, "clusters")$members, "; ", fixed = TRUE)
  expect_length(members, 3L)
  expect_true(all(vapply(members, \(m) length(unique((as.integer(substr(m, 7, 8)) - 1) %/% 10)), integer(1)) == 1L))
})

test_that("the clusters are drawn as a network", {
  skip_if_not_installed("igraph")
  skip_if_not_installed("cograph")
  skip_if_not_installed("bibnets")
  x <- quiet(network_hypergraph(toy, min_papers = 2, min_degree = 1))
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  expect_s3_class(plot(x, type = "clusters"), "cograph_network")
  # The two largest clusters only: E; F; G and A; B, and the tie between them none.
  two <- plot(x, type = "clusters", n = 2)
  expect_setequal(cograph::get_nodes(two)$label, c("A", "B", "E", "F", "G"))
  expect_output(print(x), "the network of ties, by cluster")
  skip_if_not_installed("hypergraphs")
  expect_s3_class(plot(x, type = "hypergraph", n = 1), "ggplot")
  every <- plot(x, type = "hypergraph", n = "all")
  expect_s3_class(every, "scientometrics_figures")
  expect_named(every, c("Cluster 1", "Cluster 2", "Cluster 3"))
  expect_error(plot(x, type = "hypergraph", measure = "papers"), class = "scientometrics_bad_input")
  expect_error(plot(quiet(network_hypergraph(toy, min_papers = 2)), type = "clusters"), class = "scientometrics_bad_input")
})
