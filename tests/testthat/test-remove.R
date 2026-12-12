# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Three papers. MOOC is in all three, Chatbot in two, Learning analytics in two
# (once with capitals and spacing of its own). Saqr is on all three papers.
papers <- data_tidy(data.frame(
  authors = c("Saqr, M.; Tedre, M.", "Saqr, M.", "Lopez, S.; Saqr, M."),
  keywords = c("Learning analytics; MOOC", "LEARNING ANALYTICS; MOOC; Chatbot", "MOOC; Chatbot"),
  journal = c("A", "B", "A"), year = c(2020, 2021, 2021), cited_by_count = c(5, 3, 1),
  stringsAsFactors = FALSE))
quiet <- suppressMessages
shown <- \(x) as.data.frame(x)

test_that("`remove` leaves whole values out of a ranking and says how many", {
  expect_message(top <- .frequencies(papers, "keywords", remove = c("mooc", "nothing")),
                 "1 of 2 values found in keywords; 3 entries left out; not found: nothing")
  top <- shown(top)
  # Hand-counted: without MOOC, Chatbot and Learning analytics, 2 papers each of the 3.
  expect_false("MOOC" %in% toupper(top$name))
  expect_equal(top$papers, c(2, 2))
  expect_equal(top$percent_papers, c(200 / 3, 200 / 3))
  # Only a whole value: "learning" leaves "Learning analytics".
  expect_equal(nrow(shown(quiet(.frequencies(papers, "keywords", remove = "learning")))), 3L)
  # The data is not changed, and without `remove` nothing is left out.
  expect_identical(papers$keywords[1], "Learning analytics; MOOC")
  expect_equal(nrow(shown(.frequencies(papers, "keywords"))), 3L)
  expect_null(formals(.frequencies)$remove)
})

test_that("an author left out does not raise the share of the co-authors", {
  with <- shown(.frequencies(papers, "authors"))
  without <- shown(quiet(.frequencies(papers, "authors", remove = "Tedre, M.")))
  expect_false("Tedre, M." %in% without$name)
  # Hand-counted: Saqr 1/2 + 1 + 1/2 = 2, Lopez 1/2, with Tedre or without.
  share <- \(table, name) table$papers_fractional[table$name == name]
  expect_equal(share(without, "Saqr, M."), 2)
  expect_equal(share(without, "Lopez, S."), 0.5)
  expect_equal(share(without, "Saqr, M."), share(with, "Saqr, M."))
})

test_that("`remove` is in every verb that counts entries", {
  verbs <- list(data_descriptives, .frequencies, .thresholds, .concentration, author_dominance, .trends,
                .distribution, .hindex, .cooccurrence, network_of)
  expect_true(all(vapply(verbs, \(verb) "remove" %in% names(formals(verb)), logical(1))))
  # Two entries are left, each in 2 papers: 4 papers of entries in all.
  expect_equal(shown(quiet(.thresholds(papers, "keywords", min_papers = c(1, 2), remove = "mooc")))$entries, c(2, 2))
  dominance <- shown(quiet(.concentration(papers, "keywords", remove = "mooc")))
  expect_equal(dominance$value[dominance$measure == "entries"], 2)
  expect_equal(dominance$value[dominance$measure == "gini"], 0)
  expect_false("MOOC" %in% shown(quiet(.trends(papers, "keywords", remove = "mooc")))$name)
  expect_equal(shown(quiet(.distribution(papers, "keywords", remove = "mooc")))$count, 2)
  expect_false(any(grepl("Saqr", shown(quiet(.hindex(papers, "authors", remove = "Saqr, M.")))$name)))
  expect_false("Tedre, M." %in% shown(quiet(author_dominance(papers, remove = "Tedre, M.")))$author)
  expect_false("MOOC" %in% shown(quiet(.cooccurrence(papers, "keywords", "sources", remove = "mooc")))$name)
  # A source is one value per paper: journal A leaves B alone.
  expect_identical(shown(quiet(.frequencies(papers, "sources", remove = "a")))$name, "B")
  # Each period counts without the value; the message is given once.
  expect_message(by_year <- .frequencies(papers, "keywords", every = 1, remove = "mooc"), "3 entries left out")
  expect_false("MOOC" %in% shown(by_year)$name)
  whole <- quiet(data_descriptives(papers, remove = "mooc", seed = 1))
  expect_false("MOOC" %in% as.data.frame(whole, table = "frequencies_keywords")$name)
})

test_that("a network is built without the values removed", {
  skip_if_not_installed("bibnets")
  edges <- \(...) as.data.frame(quiet(network_of(papers, "keywords", ...)))
  # Hand-counted: three pairs (Learning analytics-MOOC, Learning analytics-Chatbot, MOOC-Chatbot);
  # MOOC is in two of them, so without it one pair is left.
  expect_equal(nrow(edges()), 3L)
  expect_equal(nrow(edges(remove = "mooc")), 1L)
})

test_that("`remove` is refused where it has no meaning or is not a list of values", {
  expect_error(.frequencies(papers, "keywords", remove = 1), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "keywords", remove = character()), class = "scientometrics_bad_input")
  expect_error(.trends(papers, "documents", remove = "mooc"), class = "scientometrics_bad_input")
  expect_error(.distribution(papers, "citations", remove = "mooc"), class = "scientometrics_bad_input")
})

test_that("without a field, every field is counted: a tidy table each", {
  every <- .frequencies(papers)
  expect_s3_class(every, "scientometrics_tables")
  expect_identical(names(every), c("sources", "authors", "keywords"))
  # Each table is the one the function returns for that field alone.
  expect_identical(as.data.frame(every, table = "keywords"), as.data.frame(.frequencies(papers, "keywords")))
  expect_identical(as.data.frame(every, table = "authors"), as.data.frame(.frequencies(papers, "authors")))
  # Printing shows every table.
  expect_output(print(every), "Top sources.*Top authors.*Top keywords")
  # One data frame of all of them on request: the field first; a column one field has not is NA.
  stacked <- as.data.frame(every)
  expect_identical(names(stacked)[1:4], c("what", "rank", "name", "papers"))
  # Hand-counted: 2 sources, 3 authors, 3 keywords.
  expect_equal(c(table(stacked$what)[c("sources", "authors", "keywords")]), c(sources = 2L, authors = 3L, keywords = 3L))
  expect_true(all(is.na(stacked$papers_fractional[stacked$what != "authors"])))
  expect_null(formals(.frequencies)$what)
  expect_identical(names(.thresholds(papers)), c("sources", "authors", "keywords"))
  expect_identical(names(.concentration(papers)), c("sources", "authors", "keywords"))
  expect_identical(names(.distribution(papers)), c("sources", "authors", "keywords"))
  # What `remove` leaves out is said once, for the field that holds it.
  expect_message(.frequencies(papers, remove = "mooc"), "1 of 1 values found in keywords")
  expect_false("MOOC" %in% toupper(as.data.frame(quiet(.frequencies(papers, remove = "mooc")))$name))
  expect_error(as.data.frame(every, table = "nothing"), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "nothing"), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, column = "DE"), class = "scientometrics_bad_input")
})

test_that("an analysis prints one table for each part, and every table when asked", {
  skip_on_cran()
  dated <- papers
  dated$year <- 2020:2022
  all <- quiet(data_descriptives(dated, seed = 1))
  printed <- utils::capture.output(print(all))
  expect_match(printed[1], "Analysis of 3 papers")
  # The corpus, the most cited papers and one table for each field; nothing by year, no law.
  heads <- trimws(sub("  +.*$", "", printed[!grepl("^ |^$", printed)]))
  expect_true(all(c("Most cited papers: 3 of 3", "Sources: 2 of 2", "Authors: 3 of 3", "Keywords: 3 of 3") %in% heads))
  expect_false(any(grepl("by year|Growth of the production|Lotka|Bradford|Top keywords", printed)))
  detailed <- utils::capture.output(print(all, detailed = TRUE))
  expect_true(any(grepl("Top keywords", detailed)) && any(grepl("Growth of the production, 2020 to 2022", detailed)))
  expect_true(length(detailed) > length(printed))
  expect_error(print(all, detailed = NA), class = "scientometrics_bad_input")
  grDevices::pdf(NULL)
  figures <- quiet(plot(all))
  every <- quiet(plot(all, detailed = TRUE))
  grDevices::dev.off()
  # In brief, the papers per year, the most cited papers and the leading entries of every field in one figure;
  # with `detailed`, every figure.
  expect_identical(names(figures), c("production", "citations", "leaders"))
  expect_identical(levels(figures$leaders$data$field), c("Sources", "Authors", "Keywords"))
  expect_true(length(every) > length(figures))
  expect_true(all(vapply(c(unclass(figures), every), inherits, logical(1), "ggplot")))
  expect_s3_class(plot(all, table = "frequencies_keywords"), "ggplot")
})

test_that("an analysis is a list of parts, and a part a list of tables", {
  dated <- papers
  dated$year <- 2020:2022
  all <- quiet(data_descriptives(dated, seed = 1))
  expect_identical(names(all), c("corpus", "citations", "sources", "authors", "keywords"))
  expect_identical(names(all$corpus), c("describe", "production", "growth", "collaboration"))
  expect_identical(names(all$citations), c("cited", "distribution"))
  expect_s3_class(all$authors, "scientometrics_tables")
  expect_identical(names(all$authors)[1:2], c("describe", "frequencies"))
  expect_true(all(c("trends", "hindex", "dominance_factor", "lotka") %in% names(all$authors)))
  expect_true("bradford" %in% names(all$sources))
  # Each table is the one its own function returns.
  expect_identical(as.data.frame(all$authors$frequencies), as.data.frame(.frequencies(dated, "authors")))
  expect_identical(as.data.frame(all$corpus$growth), as.data.frame(field_growth(dated)))
  # summary() gives a part, written with or without quotes; without a part, the list of the tables.
  expect_identical(names(summary(all, "authors")), names(all$authors))
  expect_identical(names(summary(all, authors)), names(all$authors))
  listed <- summary(all)
  expect_named(listed, c("part", "table", "result", "what", "rows", "title"))
  expect_equal(nrow(listed), sum(lengths(unclass(all))))
  # A table is still asked for by its one name.
  expect_identical(as.data.frame(all, table = "frequencies_keywords"), as.data.frame(.frequencies(dated, "keywords")))
  expect_error(summary(all, "nothing"), class = "scientometrics_bad_input")
})

test_that("a function given the analysis returns the table the analysis holds", {
  # Three years, so that the growth can be measured.
  dated <- papers
  dated$year <- 2020:2022
  all <- quiet(data_descriptives(dated, seed = 1))
  same <- \(taken, made) expect_identical(as.data.frame(taken), as.data.frame(made))
  same(.frequencies(all, "keywords"), .frequencies(dated, "keywords"))
  same(.frequencies(all), .frequencies(dated))
  same(.trends(all, "keywords"), .trends(dated, "keywords"))
  same(.trends(all), .trends(dated))
  same(.thresholds(all, "authors"), .thresholds(dated, "authors"))
  same(.concentration(all, "sources"), .concentration(dated, "sources"))
  same(.distribution(all, "citations"), .distribution(dated, "citations"))
  same(.describe(all), .describe(dated))
  same(field_growth(all), field_growth(dated))
  same(authorship_collaboration(all), authorship_collaboration(dated))
  same(.hindex(all, "sources"), .hindex(dated, "sources"))
  same(author_dominance(all), author_dominance(dated))
  # One field stays a result that prints and plots; `n` cuts a ranking.
  expect_s3_class(.frequencies(all, "keywords"), "scientometrics_result")
  expect_equal(nrow(.frequencies(all, "keywords", n = 2)$frequencies), 2L)
  # The analysis is made: an argument that would change the count is refused, not ignored.
  expect_error(.frequencies(all, "keywords", remove = "mooc"), class = "scientometrics_bad_input")
  expect_error(field_growth(all, span = c(2020, 2021)), class = "scientometrics_bad_input")
  expect_error(.frequencies(all, "institutions"), class = "scientometrics_bad_input")
  # Every result is a list of data frames: reached by name, or handed over by get_results(), which gives the
  # data frame itself when the result holds one table.
  one <- .frequencies(all, "keywords", n = 2)
  expect_equal(get_results(one), one$frequencies, ignore_attr = TRUE)
  expect_true(is.data.frame(one$frequencies))
  expect_true(all(vapply(get_results(all), is.data.frame, logical(1))))
  expect_equal(get_results(all, "hindex_authors"), all$authors$hindex$hindex, ignore_attr = "class")
  expect_error(get_results(one, "nothing"), class = "scientometrics_bad_input")
  expect_error(get_results(data.frame()), class = "scientometrics_bad_input")
})
