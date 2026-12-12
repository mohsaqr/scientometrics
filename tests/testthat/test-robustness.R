# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# What a sweep of every verb over awkward data found (no years, one row, a subject's result taken as a table, a
# result without a figure): each is now refused by class or answered, never failed on with an error of R.

test_that("networks() of papers without years says no years, not Inf to -Inf, and warns nothing of R", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  undated <- within(computational_thinking[seq_len(60), ], year <- NA_real_)
  built <- expect_no_warning(suppressMessages(networks(undated)))
  record <- as.data.frame(built, table = "construction")
  said <- record$meaning[record$step == "papers"]
  expect_identical(said, "the papers the network is built from")
  expect_false(any(grepl("Inf", record$meaning, fixed = TRUE)))
  # With years, the first and the last are said.
  dated <- suppressMessages(networks(computational_thinking[seq_len(60), ]))
  dated_record <- as.data.frame(dated, table = "construction")
  years <- range(computational_thinking$year[seq_len(60)])
  expect_identical(dated_record$meaning[dated_record$step == "papers"],
                   sprintf("the papers the network is built from, %s to %s", years[1L], years[2L]))
})

test_that("as.data.frame() of a network hands over its tables by name, and is cograph's without one", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  built <- suppressMessages(networks(computational_thinking[seq_len(60), ]))
  invisible(lapply(c("nodes", "edges", "measures", "properties", "construction"), \(table) {
    expect_identical(as.data.frame(built, table = table), get_results(built, table), info = table)
  }))
  expect_identical(names(as.data.frame(built)), c("from", "to", "weight", "count"))
  expect_error(as.data.frame(built, table = "nothing"), class = "scientometrics_bad_input")
  expect_error(as.data.frame(built, table = c("nodes", "edges")), class = "scientometrics_bad_input")
})

test_that("as.data.frame() of a subject's result lists its analyses, or hands over one of them", {
  three <- computational_thinking[seq_len(3), ]
  made <- suppressMessages(field(three))
  listed <- as.data.frame(made)
  expect_s3_class(listed, "data.frame")
  expect_identical(names(listed), c("analysis", "rows", "reason"))
  # One row per analysis asked for: those run with their rows, those left out with their reason.
  expect_identical(nrow(listed), length(made) + nrow(attr(made, "skipped")))
  run <- listed[is.na(listed$reason), ]
  expect_identical(run$analysis, names(made))
  expect_identical(run$rows, vapply(names(made), \(a) nrow(get_results(made, analysis = a)), integer(1), USE.NAMES = FALSE))
  expect_identical(listed$reason[!is.na(listed$reason)], attr(made, "skipped")$reason)
  # With `analysis`, the same table get_results() hands over.
  expect_identical(as.data.frame(made, analysis = "descriptives"), get_results(made, analysis = "descriptives"))
})

test_that("as.data.frame() of a subject's result refuses a bad analysis or a table without one, by class", {
  made <- suppressMessages(authors(computational_thinking))
  expect_error(as.data.frame(made, analysis = "nothing"), class = "scientometrics_bad_input")
  expect_error(as.data.frame(made, table = "fit"), class = "scientometrics_bad_input")
  expect_error(as.data.frame(made, analysis = c("trends", "hindex")), class = "scientometrics_bad_input")
})

test_that("suggested merges and a review of them refuse plot() with the class of a result without a figure", {
  papers <- data.frame(DE = c("MOOC; LEARNING ANALYTICS", "MOOCS; LEARNING ANALYTIC", "MOOC"), stringsAsFactors = FALSE)
  suggested <- suppressMessages(review_suggest(papers, meaning = FALSE))
  expect_error(plot(suggested), class = "scientometrics_no_figure")
  reviewed <- structure(list(), class = "scientometrics_review")
  expect_error(plot(reviewed), class = "scientometrics_no_figure")
})

test_that("meaning = TRUE without the sbert model is refused by class before any work", {
  skip_if_not_installed("sbert")
  local_mocked_bindings(.kr_has_model = function() FALSE)
  papers <- data.frame(DE = c("MOOC; LEARNING ANALYTICS", "MOOCS; LEARNING ANALYTIC"), stringsAsFactors = FALSE)
  expect_error(review_suggest(papers, meaning = TRUE), class = "scientometrics_missing_package")
  expect_error(review_suggest(papers, meaning = TRUE), "sbert::model_download", fixed = TRUE)
})

test_that("the cleaners' refusals name the functions by their exported names", {
  papers <- computational_thinking[seq_len(20), ]
  said <- \(expr) tryCatch(expr, scientometrics_bad_input = conditionMessage)
  keyword <- said(keyword_merge(papers, decisions = 1))
  institution <- said(institution_merge(papers, decisions = 1))
  expect_match(keyword, "keyword_clean(", fixed = TRUE)
  expect_match(institution, "institution_clean(", fixed = TRUE)
  invisible(lapply(c(keyword, institution), \(message) expect_false(grepl("(keywords|institutions)_clean", message))))
  exported <- getNamespaceExports("scientometrics")
  expect_true(all(c("keyword_clean", "institution_clean", "author_clean") %in% exported))
})

test_that("a citation network is built without igraph's warning on acyclic graphs; its other warnings pass", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  papers <- data.frame(
    SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "KOENIG J, 2021, J C", "CHO M, 2022, J D"),
    AU = c("KIM J;LEE A", "LEE A;KIM J", "KOENIG J", "CHO M"),
    TI = c("LEARNING NETWORKS IN SCHOOLS", "MAPS OF SCIENCE", "TEACHING ONLINE", "A STUDY"),
    SO = c("J A", "J B", "J C", "J D"), PY = c(2018, 2020, 2021, 2022), DI = c("10.1000/a1", "10.1000/b2", NA, NA),
    CR = c("SMITH J., OLD WORK, J X, 4, 2, PP. 1-9, (2001)",
           "KIM J., LEE A., LEARNING NETWORKS IN SCHOOLS, J A, 3, (2018)",
           "KIM J., LEARNING NETWORKS IN SCHOOLS, J. A, (2018); LEE A., KIM J., MAPS, DOI 10.1000/B2, (2020)",
           "KOENIG J., TEACHING ONLINE, J C, (2021)"),
    stringsAsFactors = FALSE)
  cited <- expect_no_warning(suppressMessages(networks(papers, network = "documents", type = "citation")))
  expect_true(isTRUE(cited$directed))
  expect_identical(nrow(get_results(cited, "properties")), 1L)
  # Only that one diagnosed warning is held back: any other warning of the summary reaches the caller.
  local_mocked_bindings(network_summary = \(network) { warning("another warning of igraph"); list() }, .package = "cograph")
  expect_warning(scientometrics:::.an_summary(NULL), "another warning of igraph", fixed = TRUE)
})

test_that("papers without authors: collaboration and three fields refuse by class; thresholds give NA, not NaN", {
  authorless <- within(computational_thinking[seq_len(60), ], { authors <- NA_character_; authors_raw <- NA_character_ })
  expect_error(authorship_collaboration(authorless), "no paper has an author", class = "scientometrics_bad_input")
  expect_error(three_fields(authorless), "`left` (authors)", fixed = TRUE, class = "scientometrics_bad_input")
  thresholds <- as.data.frame(suppressMessages(author_thresholds(authorless)))
  expect_true(all(thresholds$entries == 0L))
  expect_true(all(is.na(thresholds$percent_entries) & !is.nan(thresholds$percent_entries)))
  expect_true(all(is.na(thresholds$percent_total) & !is.nan(thresholds$percent_total)))
  # With authors the percentages are those counted by hand: entries with at least one paper are all of them.
  with_authors <- as.data.frame(suppressMessages(author_thresholds(computational_thinking)))
  expect_identical(with_authors$percent_entries[with_authors$min_papers == 1], 100)
  expect_identical(with_authors$percent_total[with_authors$min_papers == 1], 100)
  # A field emptied by its keywords is named as the middle one.
  keywordless <- within(computational_thinking[seq_len(60), ], keywords <- NA_character_)
  expect_error(three_fields(keywordless), "`middle` (keywords)", fixed = TRUE, class = "scientometrics_bad_input")
})

test_that("as.data.frame() of a compared subject takes `analysis`, as that of one subject does", {
  halves <- within(computational_thinking, half <- ifelse(year < 2018, "early", "late"))
  compared <- suppressMessages(authors(halves, compare = "half"))
  taken <- as.data.frame(compared, analysis = "descriptives")
  expect_identical(class(taken), "data.frame")
  expect_identical(names(taken)[1L], "group")
  expect_equal(taken, get_results(compared, analysis = "descriptives"), ignore_attr = "class")
  expect_setequal(unique(taken$group), c("early", "late"))
  expect_error(as.data.frame(compared), "as.data.frame(x, analysis = ", fixed = TRUE, class = "scientometrics_bad_input")
  expect_error(as.data.frame(compared, analysis = "nothing"), class = "scientometrics_bad_input")
  # A subject asked for one analysis needs no `analysis` to hand it over.
  one <- suppressMessages(authors(halves, analysis = "descriptives", compare = "half"))
  expect_identical(as.data.frame(one), taken)
})
