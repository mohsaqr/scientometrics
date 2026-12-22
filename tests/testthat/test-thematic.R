# Six papers in two themes, measured by hand in the comments of each test.
theme_papers <- function() {
  data.frame(DE = c("MOOC;DROPOUT;PREDICTION", "MOOC;DROPOUT", "MOOC;PREDICTION;DROPOUT",
                    "FEEDBACK;ASSESSMENT;WRITING", "FEEDBACK;ASSESSMENT", "WRITING;FEEDBACK;MOOC"),
             PY = c(2020, 2021, 2021, 2022, 2022, 2023), TC = c(5, 3, 0, 8, 1, 2), stringsAsFactors = FALSE)
}
# Eight papers in two periods, 2018-2019 and 2022-2023.
period_papers <- function() {
  data.frame(DE = c("MOOC;DROPOUT;PREDICTION", "MOOC;DROPOUT", "FEEDBACK;ASSESSMENT", "FEEDBACK;ASSESSMENT;MOOC",
                    "MOOC;DROPOUT;FEEDBACK", "MOOC;PREDICTION", "ASSESSMENT;FEEDBACK;WRITING", "WRITING;FEEDBACK"),
             PY = c(2018, 2018, 2019, 2019, 2022, 2022, 2023, 2023), stringsAsFactors = FALSE)
}
quietly <- function(expr) suppressMessages(expr)
needs_network <- function() {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
}
small_map <- function(...) quietly(theme_map(theme_papers(), min_freq = 1, per_thousand = FALSE, ...))

test_that("theme_map() finds the two themes and measures them by hand", {
  needs_network()
  x <- small_map()
  themes <- x$themes
  expect_identical(names(x), c("themes", "words", "links", "papers", "shares", "stability"))
  # Papers: MOOC 4, DROPOUT 3, PREDICTION 2 (9); FEEDBACK 3, WRITING 2, ASSESSMENT 2 (7).
  expect_identical(themes$name, c("MOOC", "FEEDBACK"))
  expect_equal(themes$frequency, c(9, 7))
  # Association c_ij / (c_i c_j). Between the themes: MOOC-FEEDBACK 1/(4*3), MOOC-WRITING 1/(4*2);
  # both themes take both links.
  expect_equal(themes$centrality, rep(1 / 12 + 1 / 8, 2))
  # Inside MOOC: MOOC-DROPOUT 3/(4*3), MOOC-PREDICTION 2/(4*2), DROPOUT-PREDICTION 2/(3*2); 100 * sum / 3 words.
  expect_equal(themes$density[1], 100 * (3 / 12 + 2 / 8 + 2 / 6) / 3)
  # Inside FEEDBACK: FEEDBACK-ASSESSMENT 2/(3*2), FEEDBACK-WRITING 2/(3*2), ASSESSMENT-WRITING 1/(2*2).
  expect_equal(themes$density[2], 100 * (2 / 6 + 2 / 6 + 1 / 4) / 3)
  # Equal centrality: both at the mean rank, which counts as below it.
  expect_identical(themes$quadrant, c("emerging or declining", "niche"))
  words <- x$words
  # The share of MOOC in its theme: 4 of 9 papers; the score mixes it half and half with PageRank.
  mooc <- words[words$word == "MOOC", ]
  expect_equal(mooc$share_of_cluster, 4 / 9)
  expect_equal(mooc$score, 100 * (0.5 * 4 / 9 + 0.5 * mooc$pagerank))
  expect_equal(sum(words$pagerank), 1)
})

test_that("papers go to the theme with the larger share of PageRank over papers", {
  needs_network()
  x <- small_map()
  words <- x$words
  weight <- stats::setNames(words$pagerank / words$papers, words$word)
  # Paper 6, WRITING;FEEDBACK;MOOC: theme FEEDBACK has WRITING and FEEDBACK, theme MOOC has MOOC.
  feedback <- weight[["WRITING"]] + weight[["FEEDBACK"]]
  expect_equal(x$papers$share[6], feedback / (feedback + weight[["MOOC"]]))
  expect_identical(x$papers$name, c("MOOC", "MOOC", "MOOC", "FEEDBACK", "FEEDBACK", "FEEDBACK"))
  expect_equal(x$papers$terms, c(3, 2, 3, 3, 2, 3))
  # Shares of a paper add to 1.
  expect_equal(as.vector(rowsum(x$shares$share, x$shares$paper)), rep(1, 6))
  # Above the share of paper 6, it is left unassigned.
  higher <- small_map(assign_threshold = 0.95)
  expect_true(is.na(higher$papers$cluster[6]))
  expect_equal(higher$papers$cluster[1:5], c(1, 1, 1, 2, 2))
})

test_that("the measures follow min_freq, read per thousand papers or as papers", {
  needs_network()
  # Per thousand: max(2, floor(5 * 6 / 1000)) = 2 papers. PREDICTION, WRITING and ASSESSMENT have 2 and stay.
  per <- quietly(theme_map(theme_papers(), seed = 1234))
  expect_true(all(per$words$kept))
  expect_message(theme_map(theme_papers(), seed = 1234), "fewer than 2 papers")
  # As papers: 3 or more keeps MOOC, DROPOUT and FEEDBACK only.
  three <- quietly(theme_map(theme_papers(), min_freq = 3, per_thousand = FALSE, seed = 1234))
  expect_setequal(three$words$word[three$words$kept], c("MOOC", "DROPOUT", "FEEDBACK"))
  # FEEDBACK is alone in its theme: no link inside, density 0.
  expect_equal(three$themes$density[three$themes$name == "FEEDBACK"], 0)
  expect_equal(three$themes$words, c(2, 1))
})

test_that("the centralities add to twice the links between themes, and the map ignores the order of the papers", {
  needs_network()
  x <- small_map()
  between <- x$links[x$links$kept & !x$links$within, ]
  expect_equal(sum(x$themes$centrality), 2 * sum(between$weight))
  shuffled <- quietly(theme_map(theme_papers()[c(6, 3, 1, 5, 2, 4), ], min_freq = 1, per_thousand = FALSE, seed = 1234))
  expect_equal(shuffled$themes, x$themes)
  expect_equal(shuffled$words, x$words)
})

test_that("the seeds are scoped, reported, and the random state is restored", {
  needs_network()
  set.seed(99)
  before <- .Random.seed
  x <- small_map(runs = 4, seed = 7)
  expect_identical(.Random.seed, before)
  expect_identical(x$stability$seed, 7:10)
  expect_identical(sum(x$stability$kept), 1L)
  expect_equal(x$stability$adjusted_rand[x$stability$kept], 1)
  # A deterministic algorithm is run once.
  walk <- small_map(cluster = "walktrap")
  expect_identical(nrow(walk$stability), 1L)
  expect_identical(walk$themes$name, c("MOOC", "FEEDBACK"))
  one <- small_map(cluster = "none")
  expect_identical(nrow(one$themes), 1L)
  expect_equal(one$themes$centrality, 0)
})

test_that("synonyms and remove act before the network is built", {
  needs_network()
  # WRITING written as FEEDBACK: paper 4 holds FEEDBACK once, paper 6 too.
  merged <- small_map(synonyms = "FEEDBACK;WRITING")
  expect_false("WRITING" %in% merged$words$word)
  expect_equal(merged$words$papers[merged$words$word == "FEEDBACK"], 3)
  same <- small_map(synonyms = data.frame(from = "writing", to = "FEEDBACK"))
  expect_equal(same$themes, merged$themes)
  expect_message(theme_map(theme_papers(), min_freq = 1, per_thousand = FALSE, synonyms = "FEEDBACK;WRITING", seed = 1234),
                 "1 of 1 synonyms found")
  dropped <- small_map(remove = "mooc")
  expect_false("MOOC" %in% dropped$words$word)
})

test_that("bad arguments are refused by class", {
  needs_network()
  expect_error(theme_map(theme_papers(), min_freq = -1, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), runs = 0, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), label_weight = 2, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), assign_threshold = 0, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), plus = TRUE, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(data.frame(DE = c("A", "B"), PY = 2020:2021), seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), min_freq = 9, per_thousand = FALSE, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), synonyms = "ONLYONE", seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_evolution(period_papers(), years = 2030, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_evolution(period_papers(), years = c(2021, 2020), seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_evolution(period_papers(), years = 2020, lineage_weight = -1, seed = 1234),
               class = "scientometrics_bad_input")
})

test_that("theme_evolution() links the themes of two periods by hand", {
  needs_network()
  x <- quietly(theme_evolution(period_papers(), years = 2020, min_freq = 1, per_thousand = FALSE, seed = 1234))
  expect_identical(names(x), c("evolution", "periods", "themes", "words", "papers", "stability", "overlap"))
  expect_identical(x$periods$period, c("2018-2019", "2022-2023"))
  expect_equal(x$periods$papers, c(4, 4))
  link <- x$evolution[x$evolution$from_name == "MOOC", ]
  expect_identical(link$to_name, "MOOC")
  # MOOC, DROPOUT, PREDICTION in both periods. Papers 2018-2019: 3, 2, 1 (6); 2022-2023: 2, 1, 1 (4).
  expect_equal(link$shared, 3)
  expect_equal(link$inclusion, 3 / min(3, 3))
  expect_equal(link$stability, 3 / (3 + 3 - 3))
  # Sum of the smaller papers: min(3, 2) + min(2, 1) + min(1, 1) = 4; over min(6, 4).
  expect_equal(link$inc_weighted, 4 / 4)
  # By default both indexes are on the PageRank over the whole network, and `inc_weighted` on the shared
  # occurrences over the smaller theme; `pagerank = "cluster"` reads them within each theme instead.
  words <- x$words
  pr <- \(period, word) words$pagerank[words$period == period & words$word == word]
  shared <- c("MOOC", "DROPOUT", "PREDICTION")
  top <- sum(vapply(shared, \(w) pr("2018-2019", w) * pr("2022-2023", w), numeric(1)))
  total <- \(period) sum(words$pagerank[words$period == period & words$name == "MOOC"])
  expect_equal(link$pagerank_index, sqrt(top / (total("2018-2019") * total("2022-2023"))))
  expect_equal(link$lineage_strength, 0.5 * link$inc_weighted + 0.5 * link$pagerank_index)
  # Each period's map is theme_map() on its own papers.
  alone <- quietly(theme_map(period_papers()[1:4, ], min_freq = 1, per_thousand = FALSE, seed = 1234))
  expect_equal(x$themes[x$themes$period == "2018-2019", names(alone$themes)], alone$themes, ignore_attr = TRUE)
})

test_that("both figures are built", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  needs_network()
  map <- plot(small_map())
  expect_s3_class(map, "ggplot")
  expect_no_error(ggplot2::ggplot_build(map))
  expect_null(map$labels$title)
  flows <- plot(quietly(theme_evolution(period_papers(), years = 2020, min_freq = 1, per_thousand = FALSE, seed = 1234)))
  expect_s3_class(flows, "ggplot")
  expect_no_error(ggplot2::ggplot_build(flows))
})

# ---- parity with bibliometrix ------------------------------------------------------

reference_papers <- function() {
  papers <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  # bibliometrix needs unique labels and a title column; both are only labels.
  papers$SR <- make.unique(papers$SR, sep = " #")
  papers$TI <- paste("TITLE", seq_len(nrow(papers)))
  papers
}

test_that("theme_map() equals bibliometrix::thematicMap() on the same network and clusters", {
  needs_network()
  skip_if_not_installed("bibliometrix")
  skip_on_cran()
  papers <- reference_papers()
  reference <- suppressWarnings(bibliometrix::thematicMap(papers, field = "DE", n = 250, minfreq = 5))
  x <- quietly(theme_map(papers, seed = 1234, cluster_on = "weight", pagerank = "cluster"))
  tolerance <- sqrt(.Machine$double.eps)
  # The words, their papers, PageRank, score and clusters.
  words <- x$words[x$words$kept, ]
  theirs <- reference$words[match(tolower(words$word), reference$words$Words), ]
  expect_false(anyNA(theirs$Words))
  expect_identical(nrow(words), nrow(reference$words))
  expect_equal(words$papers, theirs$Occurrences, tolerance = tolerance)
  expect_equal(words$pagerank, theirs$pagerank_centrality, tolerance = tolerance)
  expect_equal(words$score, theirs$Score, tolerance = tolerance)
  expect_identical(tolower(words$name), theirs$Cluster_Label)
  # bibnets' association is bibliometrix's normalised matrix, link by link.
  similarity <- as.matrix(reference$net$S)
  links <- x$links
  expect_equal(links$weight, similarity[cbind(tolower(links$from), tolower(links$to))], tolerance = tolerance)
  # bibliometrix's two steps made alike: each link between themes to the theme of
  # its first word in bibliometrix's order, and 1/c_i of each word in the density.
  order_of <- rownames(similarity)
  kept <- links[links$kept, ]
  first <- ifelse(match(tolower(kept$from), order_of) < match(tolower(kept$to), order_of), kept$from_cluster,
                  kept$to_cluster)
  themes <- x$themes
  theirs <- as.data.frame(reference$clusters)[match(tolower(themes$name), reference$clusters$name), ]
  their_centrality <- vapply(themes$cluster, \(k) sum(kept$weight[!kept$within & first == k]), numeric(1))
  their_density <- vapply(themes$cluster, \(k) {
    100 * (sum(kept$weight[kept$within & kept$from_cluster == k]) + sum(1 / words$papers[words$cluster == k])) /
      sum(words$cluster == k)
  }, numeric(1))
  expect_equal(their_centrality, theirs$centrality, tolerance = tolerance)
  expect_equal(their_density, theirs$density, tolerance = tolerance)
  expect_equal(themes$frequency, theirs$freq)
  expect_equal(themes$words, theirs$n)
  # Callon's centrality takes each link for both themes: the total is twice bibliometrix's.
  expect_equal(sum(themes$centrality), 2 * sum(reference$clusters$centrality), tolerance = tolerance)
  # Papers: the same shares, for the papers that write no keyword twice (bibliometrix counts a repeat twice).
  assigned <- as.data.frame(reference$documentToClusters)
  at <- match(x$papers$label, assigned$SR)
  repeated <- vapply(strsplit(papers$DE, ";"), \(v) anyDuplicated(toupper(trimws(v))) > 0, logical(1))
  shares <- x$shares[!repeated[x$shares$paper], ]
  their_share <- as.matrix(assigned[at[shares$paper], unique(reference$clusters$name)])[
    cbind(seq_len(nrow(shares)), match(tolower(shares$name), unique(reference$clusters$name)))]
  expect_equal(shares$share, their_share, tolerance = tolerance)
  single <- !repeated
  expect_identical(ifelse(is.na(x$papers$name[single]), "n.a.", tolower(x$papers$name[single])),
                   assigned$Assigned_cluster[at[single]])
})

test_that("theme_evolution() equals bibliometrix::thematicEvolution() where bibliometrix counts the shared words", {
  needs_network()
  skip_if_not_installed("bibliometrix")
  skip_on_cran()
  papers <- reference_papers()
  reference <- suppressWarnings(bibliometrix::thematicEvolution(papers, field = "DE", years = c(2017, 2021), n = 250,
                                                                minFreq = 2))
  # The themes, and so the lineages between them, are bibliometrix's when they are found on the network
  # normalised by association strength, as Aria et al. (2026) have it: `cluster_on = "weight"`.
  x <- quietly(theme_evolution(papers, years = c(2017, 2021), seed = 1234, cluster_on = "weight",
                               pagerank = "cluster"))
  tolerance <- sqrt(.Machine$double.eps)
  links <- x$evolution
  theirs <- reference$Data[match(tolower(paste0(links$from_name, "--", links$period_from, " ", links$to_name, "--",
                                                 links$period_to)),
                                 tolower(paste(reference$Data$CL1, reference$Data$CL2))), ]
  expect_identical(nrow(links), nrow(reference$Data))
  expect_false(anyNA(theirs$CL1))
  expect_equal(links$inc_weighted, theirs$Inc_Weighted, tolerance = tolerance)
  expect_equal(links$pagerank_index, theirs$PageRankIndex, tolerance = tolerance)
  # bibliometrix 5.5.0 counted one shared word in its inclusion and stability indexes whatever their
  # number (it measured the length of the words once they were pasted into one string); 5.6.0 counts them
  # all, and both indexes are these.
  size <- \(period, cluster) x$themes$words[match(paste(period, cluster), paste(x$themes$period, x$themes$cluster))]
  before <- size(links$period_from, links$from)
  after <- size(links$period_to, links$to)
  expect_equal(theirs$Inc_index, links$shared / pmin(before, after), tolerance = tolerance)
  expect_equal(theirs$Stability, links$shared / (before + after - links$shared), tolerance = tolerance)
  expect_equal(links$inclusion, links$shared / pmin(before, after), tolerance = tolerance)
  expect_true(any(links$shared > 1))
  # Each period's themes are bibliometrix's.
  invisible(Map(\(map, period) {
    mine <- x$themes[x$themes$period == period, ]
    expect_equal(mine$frequency, map$clusters$freq[match(tolower(mine$name), map$clusters$name)])
  }, reference$TM, x$periods$period))
})

# ---- the keywords of consecutive periods, and the themes of each ------

test_that("theme_evolution() sets the keywords of consecutive periods side by side: by hand", {
  needs_network()
  x <- quietly(theme_evolution(period_papers(), years = 2020, min_freq = 1, per_thousand = FALSE, seed = 1234))
  overlap <- get_results(x, "overlap")
  # 2018-2019: MOOC, DROPOUT, PREDICTION, FEEDBACK, ASSESSMENT. 2022-2023: the same five and WRITING.
  expect_identical(c(overlap$period_from, overlap$period_to), c("2018-2019", "2022-2023"))
  expect_equal(c(overlap$keywords_from, overlap$keywords_to, overlap$shared, overlap$discontinued, overlap$new),
               c(5, 6, 5, 0, 1))
  # Stability index (Small, 1977): shared / (from + to - shared).
  expect_equal(overlap$stability, 5 / 6)
  expect_equal(overlap$percent_new, 100 / 6)
  periods <- get_results(x, "periods")
  expect_equal(periods$keywords, c(5, 6))
  # The themes of a period, and of each kind, are those of its map.
  themes <- get_results(x, "themes")
  expect_equal(periods$themes, as.numeric(table(factor(themes$period, levels = periods$period))))
  expect_equal(periods$motor + periods$niche + periods$emerging_or_declining + periods$basic, periods$themes)
  expect_equal(periods$motor, as.numeric(table(factor(themes$period[themes$quadrant == "motor"], levels = periods$period))))
})

test_that("the overlap of the keywords does not depend on capitals, spaces or the order of the papers", {
  needs_network()
  papers <- period_papers()
  straight <- get_results(quietly(theme_evolution(papers, years = 2020, min_freq = 1, per_thousand = FALSE, seed = 1234)), "overlap")
  loose <- transform(papers, DE = gsub(";", "; ", tolower(DE), fixed = TRUE))
  expect_equal(get_results(quietly(theme_evolution(loose, years = 2020, min_freq = 1, per_thousand = FALSE, seed = 1234)), "overlap"),
               straight)
  expect_equal(get_results(quietly(theme_evolution(papers[rev(seq_len(nrow(papers))), ], years = 2020, min_freq = 1,
                                                      per_thousand = FALSE, seed = 1234)), "overlap"), straight)
  expect_identical(.tm_vocabulary(c("a; B ;a", NA, "", "b;c"), ";"), c("A", "B", "C"))
})

# ---- Callon's measures on raw counts, three themes by hand ------------------------------

# Three pairs of words, each pair on two papers of its own, and four papers that bridge them.
three_themes <- function() {
  data.frame(DE = c("A;B", "A;B", "C;D", "C;D", "E;F", "E;F", "A;C", "B;C", "D;E", "E;F"), PY = 2011:2020,
             stringsAsFactors = FALSE)
}

test_that("centrality and density are Callon's sums of the link counts, worked by hand", {
  needs_network()
  x <- quietly(theme_map(three_themes(), min_freq = 1, per_thousand = FALSE, similarity = "none", seed = 1234))
  themes <- get_results(x, "themes")
  # Papers: A 3, B 3 (theme A: 6); C 4, D 3 (theme C: 7); E 4, F 3 (theme E: 7). Largest first, then by name.
  expect_identical(themes$name, c("C", "E", "A"))
  expect_equal(themes$frequency, c(7, 7, 6))
  # Links (counts): A-B 2, C-D 2, E-F 3 inside; A-C 1, B-C 1, D-E 1 between.
  # Centrality: C takes A-C, B-C and D-E (3); E takes D-E (1); A takes A-C and B-C (2).
  expect_equal(themes$centrality, c(3, 1, 2))
  # Density: 100 * inside / words: C 100 * 2 / 2, E 100 * 3 / 2, A 100 * 2 / 2.
  expect_equal(themes$density, c(100, 150, 100))
  # Ranks against their mean (2): C central, not dense: basic; E dense, not central: niche; A on the mean of
  # centrality and below in density: emerging or declining.
  expect_equal(themes$rank_density, c(1.5, 3, 1.5))
  expect_identical(themes$quadrant, c("basic", "niche", "emerging or declining"))
  # The score of C: half its share of the papers of its theme (4 / 7), half its PageRank.
  words <- get_results(x, "words")
  expect_equal(words$score[words$word == "C"], 100 * (0.5 * 4 / 7 + 0.5 * words$pagerank[words$word == "C"]))
  # Invariant: each link between themes is counted for both its themes.
  links <- get_results(x, "links")
  expect_equal(sum(themes$centrality), 2 * sum(links$weight[!links$within]))
  # Invariant: the order of the papers does not matter.
  shuffled <- quietly(theme_map(three_themes()[c(10, 3, 7, 1, 9, 5, 2, 8, 4, 6), ], min_freq = 1,
                                   per_thousand = FALSE, similarity = "none", seed = 1234))
  expect_equal(get_results(shuffled, "themes"), themes)
})

test_that("a deterministic algorithm gives its own partition, measured the same way", {
  needs_network()
  # Walktrap joins A, B, C and D: inside A-B 2, C-D 2, A-C 1, B-C 1 over 4 words; D-E is the one link out.
  walk <- get_results(quietly(theme_map(three_themes(), min_freq = 1, per_thousand = FALSE, similarity = "none",
                                            cluster = "walktrap", seed = 1234)), "themes")
  expect_equal(walk$words, c(4, 2))
  expect_equal(walk$density, c(100 * 6 / 4, 100 * 3 / 2))
  expect_equal(walk$centrality, c(1, 1))
})

test_that("more bad arguments of the thematic verbs are refused by class", {
  needs_network()
  expect_error(theme_map(theme_papers(), seed = 1.5), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), size = 0, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), resolution = -1, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(theme_papers(), per_thousand = NA, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_map(data.frame(), seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_evolution(period_papers(), years = 2020, min_flow = -1, seed = 1234), class = "scientometrics_bad_input")
  expect_error(theme_evolution(subset(period_papers(), select = DE), years = 2020, seed = 1234),
               class = "scientometrics_bad_input")
})

# ---- `n` is the rows shown, `terms` the size of the network ------------------------------------

test_that("n is the rows shown and never the size of the network: themes(n = 1) runs and holds every theme", {
  needs_network()
  skip_on_cran()
  # Both from the same session seed: the seed each draws is then the same.
  set.seed(1)
  one <- quietly(themes(computational_thinking, n = 1, seed = 1234))
  set.seed(1)
  default <- quietly(theme_map(computational_thinking, seed = 1234))
  expect_named(one, "map")
  expect_identical(attr(one$map, "describe")$asked, 1)
  expect_identical(attr(default, "describe")$asked, 20)
  # The same map, theme by theme and word by word, whatever `n`.
  by_name <- \(result) {
    table <- as.data.frame(result)
    table[order(table$name), ]
  }
  expect_equal(by_name(one$map), by_name(default), ignore_attr = TRUE)
  expect_equal(get_results(one$map, "words"), get_results(default, "words"), ignore_attr = TRUE)
  expect_gt(nrow(as.data.frame(one$map)), 1L)
})

test_that("terms is the size of the network: the terms with most papers, two at the least", {
  needs_network()
  expect_identical(formals(theme_map)$terms, 250)
  expect_identical(formals(theme_evolution)$terms, 250)
  expect_identical(formals(theme_map)$n, 20)
  expect_identical(formals(theme_evolution)$n, 20)
  # MOOC is in 4 papers, DROPOUT and FEEDBACK in 3: the three terms with most papers are the network.
  three <- small_map(terms = 3)
  expect_setequal(get_results(three, "words")$word, c("MOOC", "DROPOUT", "FEEDBACK"))
  expect_setequal(get_results(small_map(), "words")$word,
                  c("MOOC", "DROPOUT", "PREDICTION", "FEEDBACK", "ASSESSMENT", "WRITING"))
  # Every term: NULL, Inf and "all" are the default here, where six terms are fewer than 250.
  expect_equal(get_results(small_map(terms = "all"), "words"), get_results(small_map(), "words"))
  expect_equal(get_results(small_map(terms = Inf), "words"), get_results(small_map(), "words"))
  expect_equal(get_results(small_map(terms = NULL), "words"), get_results(small_map(), "words"))
  # `n` changes nothing in the map; the order of the papers neither.
  expect_equal(as.data.frame(small_map(n = 1)), as.data.frame(small_map(n = "all")), ignore_attr = TRUE)
  expect_equal(get_results(quietly(theme_map(theme_papers()[6:1, ], min_freq = 1, per_thousand = FALSE, terms = 3, seed = 1234)), "words")$word |> sort(),
               sort(get_results(three, "words")$word))
  # Refused by class: fewer than two terms, a part of a term, a word that is not "all".
  expect_error(small_map(terms = 1), class = "scientometrics_bad_input")
  expect_error(small_map(terms = 0), class = "scientometrics_bad_input")
  expect_error(small_map(terms = 2.5), class = "scientometrics_bad_input")
  expect_error(small_map(terms = "many"), class = "scientometrics_bad_input")
  expect_error(small_map(n = 0), class = "scientometrics_bad_input")
  expect_error(quietly(theme_evolution(period_papers(), years = 2020, min_freq = 1, per_thousand = FALSE, terms = 1, seed = 1234)),
               class = "scientometrics_bad_input")
})

test_that("a network of fewer than two terms is refused by class, in the name of the function called", {
  needs_network()
  # Only MOOC is in four papers: one term is no network.
  alone <- expect_error(small_map(min_occur = 4), class = "scientometrics_bad_input")
  expect_match(conditionMessage(alone), "^theme_map: the network would have 1 term and a network needs two")
  none <- expect_error(small_map(min_occur = 50), class = "scientometrics_bad_input")
  expect_match(conditionMessage(none), "^theme_map: the network would have 0 terms")
  # The diagnostics name the function as it is exported.
  expect_message(theme_map(theme_papers(), min_freq = 1, per_thousand = FALSE, seed = 1234), "^theme_map: 6 words in 2 clusters")
  expect_message(theme_evolution(period_papers(), years = 2020, min_freq = 1, per_thousand = FALSE, seed = 1234),
                 "^theme_evolution, 2018-2019: ")
  unlinked <- expect_error(theme_map(data.frame(DE = c("A", "B"), PY = 2020:2021), seed = 1234), class = "scientometrics_bad_input")
  expect_match(conditionMessage(unlinked), "^theme_map: ")
  period <- expect_error(quietly(theme_evolution(period_papers(), years = 2020, min_freq = 1, per_thousand = FALSE, min_occur = 4, seed = 1234)),
                         class = "scientometrics_bad_input")
  expect_match(conditionMessage(period), "^theme_evolution, 20[0-9]{2}-20[0-9]{2}: the network would have")
  expect_false(any(grepl("thematic_", c(conditionMessage(alone), conditionMessage(unlinked), conditionMessage(period)))))
})
