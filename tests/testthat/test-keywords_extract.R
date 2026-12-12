# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Three abstracts and a paper without one. The third ends with a copyright line.
texts <- c("Learning analytics supports feedback in online learning. Feedback matters for online learning.",
           "We study feedback and learning analytics in higher education.",
           "Online learning in higher education needs timely feedback; learning analytics helps. © 2020 Elsevier Ltd",
           NA)
papers <- data_tidy(data.frame(abstract = texts, year = 2020:2023, stringsAsFactors = FALSE))
tokens <- .kx_tokens(texts, .kx_stop_words)
quiet <- suppressMessages

test_that("a text is cut into candidate phrases at stop words and punctuation", {
  # Hand-read, text 1: "learning analytics supports feedback" | "online learning" | "feedback matters" | "online learning".
  first <- tokens[tokens$doc == 1, ]
  expect_identical(first$word, c("learning", "analytics", "supports", "feedback", "online", "learning", "feedback", "matters",
                                 "online", "learning"))
  expect_identical(first$run, c(1L, 1L, 1L, 1L, 2L, 2L, 3L, 3L, 4L, 4L))
  # The copyright line of a Scopus abstract is no part of the text, and a number ends a phrase.
  expect_false(any(c("elsevier", "ltd", "2020") %in% tokens$word))
  expect_identical(.kx_tokens("in 2020 the model", .kx_stop_words)$word, "model")
  # A hyphenated word is one word; a text with no word gives no row.
  expect_identical(.kx_tokens("self-regulated learning", .kx_stop_words)$word, c("self-regulated", "learning"))
  expect_equal(nrow(.kx_tokens(c(NA, "of the"), .kx_stop_words)), 0L)
})

test_that("RAKE scores a phrase by the degree over the frequency of its words", {
  ranked <- .kx_rake(tokens, 4)
  first <- ranked[ranked$doc == 1, ]
  # Hand-computed for text 1. Frequency and degree: learning 3 and 8, analytics 1 and 4, supports 1 and 4,
  # feedback 2 and 6, online 2 and 4, matters 1 and 2.
  expect_identical(first$phrase, c("learning analytics supports feedback", "online learning", "feedback matters", "online learning"))
  expect_equal(first$score, c(8 / 3 + 4 + 4 + 6 / 2, 4 / 2 + 8 / 3, 6 / 2 + 2, 4 / 2 + 8 / 3))
  # A phrase longer than `ngrams` is no candidate, and its words no longer count for the others.
  short <- .kx_rake(tokens, 2)
  expect_false(any(short$phrase == "learning analytics supports feedback"))
  expect_equal(short$score[short$doc == 1 & short$phrase == "online learning"][1], 4 / 2 + 4 / 2)
})

test_that("TF-IDF is the count in the text times the logarithm of the texts over the texts that have it", {
  scored <- .kx_tfidf(tokens, 2, 3)
  of <- \(doc, phrase) scored$score[scored$doc == doc & scored$phrase == phrase]
  # Hand-computed. "online" is written twice in text 1 and is in texts 1 and 3: 2 * log(3 / 2).
  expect_equal(of(1, "online"), 2 * log(3 / 2))
  # "feedback" is in all three texts: nothing sets a text apart by it.
  expect_equal(of(1, "feedback"), 0)
  # "matters" is in text 1 alone: 1 * log(3).
  expect_equal(of(1, "matters"), log(3))
  expect_equal(of(1, "online learning"), 2 * log(3 / 2))
  # A phrase does not run over a stop word: "feedback online" is never a candidate.
  expect_false("feedback online" %in% scored$phrase)
})

test_that("TextRank gives each word its PageRank in the graph of its own text", {
  ranked <- .kx_pagerank(tokens, 2)
  score <- ranked$score[ranked$node]
  # Invariant: the scores of the words of a text add to 1, and all are positive.
  expect_equal(as.numeric(tapply(ranked$score, tokens$doc[!duplicated(paste(tokens$doc, tokens$word))], sum)), c(1, 1, 1))
  expect_true(all(ranked$score > 0))
  # All texts at once give what each text gives alone.
  alone <- .kx_pagerank(tokens[tokens$doc == 1, ], 2)
  expect_equal(score[tokens$doc == 1], alone$score[alone$node])
  # By hand, a chain a - b - c: the middle word has the most, the two ends the same.
  chain <- .kx_pagerank(data.frame(doc = 1L, run = 1L, word = c("a", "b", "c")), 2)
  expect_equal(chain$score[1], chain$score[3])
  expect_true(chain$score[2] > chain$score[1])
  # The fixed point of the chain: s_end = 0.05 + 0.85 * s_mid / 2 and s_mid = 0.05 + 0.85 * 2 * s_end.
  expect_equal(chain$score[2], (0.05 + 0.85 * 0.1) / (1 - 0.85^2), tolerance = 1e-6)
  # Stopped before it settles, it warns, by class, and gives the scores of its last pass.
  expect_warning(capped <- .kx_pagerank(tokens, 2, most = 2L), class = "scientometrics_no_converge")
  expect_length(capped$score, length(ranked$score))
  expect_false(isTRUE(all.equal(capped$score, ranked$score)))
})

test_that("the PageRank is that of igraph", {
  skip_if_not_installed("igraph")
  one <- tokens[tokens$doc == 1, ]
  ours <- stats::setNames(.kx_pagerank(one, 2)$score, unique(one$word))
  size <- nrow(one)
  joined <- one$run[-size] == one$run[-1]
  edges <- data.frame(from = one$word[-size][joined], to = one$word[-1][joined])
  edges$weight <- 1
  graph <- igraph::simplify(igraph::graph_from_data_frame(edges, directed = FALSE, vertices = unique(one$word)),
                            edge.attr.comb = "sum")
  theirs <- igraph::page_rank(graph, damping = 0.85)$vector
  # The iteration stops at a change of 1e-8, so the two agree to that order.
  expect_equal(unname(ours[names(theirs)]), unname(theirs), tolerance = 1e-6)
})

test_that("keyword_extract() writes the keywords of each paper to a new column", {
  expect_message(with <- keyword_extract(papers), "rake: 3 of 4 papers have text")
  expect_identical(class(with), "data.frame")
  expect_true("keywords_rake" %in% names(with))
  # The paper without an abstract has none; the abstracts are not changed.
  expect_true(is.na(with$keywords_rake[4]))
  expect_identical(with$abstract, papers$abstract)
  # A phrase is kept when two texts have it: "online learning" is in texts 1 and 3.
  expect_identical(with$keywords_rake[c(1, 3)], c("online learning", "online learning"))
  # With `min_papers = 1` every candidate is kept, best first, `n` at most.
  every <- quiet(keyword_extract(papers, min_papers = 1, n = 2, scores = TRUE))
  expect_named(every, c("id", "rank", "keyword", "score"))
  expect_true(all(every$rank <= 2L))
  expect_true(all(diff(every$score[every$id == every$id[1]]) <= 0))
  # Each method writes to a column of its own, so they sit side by side.
  all_three <- quiet(keyword_extract(quiet(keyword_extract(with, method = "tfidf")), method = "textrank"))
  expect_true(all(c("keywords_rake", "keywords_tfidf", "keywords_textrank") %in% names(all_three)))
  # A word given as a stop word is in no keyword.
  stopped <- quiet(keyword_extract(papers, method = "tfidf", stop_words = "Online", scores = TRUE))
  expect_false(any(grepl("online", stopped$keyword)))
  # The order of the papers does not change the keywords of a paper.
  turned <- quiet(keyword_extract(papers[4:1, ]))
  expect_identical(turned$keywords_rake, rev(with$keywords_rake))
})

test_that("keyword_extract() refuses bad input by class", {
  expect_error(keyword_extract(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(keyword_extract(papers, window = 1), class = "scientometrics_bad_input")
  expect_error(keyword_extract(papers, column = "nothing"), class = "scientometrics_bad_input")
  expect_error(keyword_extract(papers, stop_words = 1), class = "scientometrics_bad_input")
  expect_error(keyword_extract(data_tidy(data.frame(abstract = NA_character_, year = 2020))), class = "scientometrics_bad_input")
  # A column that exists is never written over.
  expect_error(keyword_extract(quiet(keyword_extract(papers))), class = "scientometrics_bad_input")
})

test_that("the four headings of an abstract end a phrase only when asked", {
  built <- data_tidy(data.frame(abstract = c("This paper presents a learning dashboard. Results show improved engagement.",
                                           "The paper presents a learning dashboard for teachers."),
                              year = 2021:2022, stringsAsFactors = FALSE))
  # By default no word is set aside but the stop words: "paper presents" is a candidate like any other.
  expect_false(formals(keyword_extract)$boilerplate)
  kept <- quiet(keyword_extract(built, min_papers = 1, n = 10, scores = TRUE))$keyword
  expect_true("paper presents" %in% kept)
  # With `boilerplate = TRUE`, "paper" and "results" end a phrase; "presents" and "show" are words like any other.
  expect_identical(.kx_boilerplate, c("paper", "results", "methods", "discussion"))
  clean <- quiet(keyword_extract(built, min_papers = 1, n = 10, boilerplate = TRUE, scores = TRUE))$keyword
  expect_false(any(grepl("paper|results", clean)))
  expect_true(all(c("presents", "show improved engagement") %in% clean))
  expect_error(keyword_extract(built, boilerplate = NA), class = "scientometrics_bad_input")
})

test_that("`ngrams` gives every term of that length, counted, never across a stop word or a full stop", {
  pairs <- quiet(keyword_extract(papers, method = "ngrams", ngrams = 2, min_papers = 1, scores = TRUE))
  first <- pairs[pairs$id == pairs$id[1], ]
  # Hand-read, text 1: "online learning" twice; "learning analytics", "analytics supports", "supports feedback",
  # "feedback matters" once. "feedback online" would join two sentences, and is not there.
  expect_identical(first$keyword[1], "online learning")
  expect_equal(first$score[1], 2)
  expect_setequal(first$keyword, c("online learning", "learning analytics", "analytics supports", "supports feedback",
                                   "feedback matters"))
  # All are kept unless `n` is given.
  expect_equal(nrow(quiet(keyword_extract(papers, method = "ngrams", ngrams = 2, min_papers = 1, n = 1, scores = TRUE))), 3L)
  # Single words: each kept word of the text, with its count.
  words <- quiet(keyword_extract(papers, method = "ngrams", ngrams = 1, min_papers = 1, scores = TRUE))
  expect_equal(words$score[words$id == words$id[1] & words$keyword == "learning"], 3)
})

test_that("keyword_extract() gives the TF-IDF worked by hand, and its ranks do not depend on the order of the papers", {
  scored <- quiet(keyword_extract(papers, method = "tfidf", ngrams = 1, min_papers = 1, n = 50, scores = TRUE))
  of <- \(table, id, word) table$score[table$id == id & table$keyword == word]
  # Three texts hold words (the fourth paper has none). In text 1: "supports" is written once and in one text,
  # log(3); "online" twice and in texts 1 and 3, 2 * log(3 / 2); "learning" is in all three, 0.
  expect_equal(of(scored, "P00001", "supports"), log(3))
  expect_equal(of(scored, "P00001", "online"), 2 * log(3 / 2))
  expect_equal(of(scored, "P00001", "learning"), 0)
  # Invariants: the ranks of a paper run 1, 2, 3, ...; the scores of TextRank fall with the rank; and the papers
  # in reverse order get the same keywords and scores.
  expect_true(all(tapply(scored$rank, scored$id, \(r) identical(r, seq_along(r)))))
  ranked <- quiet(keyword_extract(papers, method = "textrank", min_papers = 1, n = 50, scores = TRUE))
  expect_true(all(tapply(ranked$score, ranked$id, \(x) all(diff(x) <= 0))))
  turned <- quiet(keyword_extract(papers[4:1, ], method = "tfidf", ngrams = 1, min_papers = 1, n = 50, scores = TRUE))
  sorted <- \(table) unname(as.list(table[order(table$id, table$rank), ]))
  expect_identical(sorted(turned), sorted(scored))
  # `to` names the new column; a column the data has is refused, as are bad numbers and flags.
  expect_true("my_terms" %in% names(quiet(keyword_extract(papers, to = "my_terms"))))
  expect_error(keyword_extract(papers, to = "abstract"), class = "scientometrics_bad_input")
  expect_error(keyword_extract(papers, ngrams = 0), class = "scientometrics_bad_input")
  expect_error(keyword_extract(papers, min_papers = 1.5), class = "scientometrics_bad_input")
  expect_error(keyword_extract(papers, scores = NA), class = "scientometrics_bad_input")
})
