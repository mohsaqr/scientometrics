# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Which records are one paper, and where each came from.

hush <- suppressMessages
kept_titles <- function(papers, ...) hush(data_deduplicate(papers, ..., output = "data"))$title
# The pairs of a review table as sets of titles, whatever the order of the two sides and of the rows.
review_pairs <- function(result) {
  review <- get_results(result, "review")
  sort(vapply(seq_len(nrow(review)), \(i) {
    paste(sort(c(review$title[i], review$other_title[i]), na.last = TRUE), collapse = " ~ ")
  }, character(1)))
}
all_orders <- list(c(1L, 2L, 3L), c(1L, 3L, 2L), c(2L, 1L, 3L), c(2L, 3L, 1L), c(3L, 1L, 2L), c(3L, 2L, 1L))

# ---- the id of a source counts in its own database ---------------------------------------------

test_that("the same source id in two databases is two papers, by both entry points and in both orders", {
  mixed <- data.frame(database = c("A", "B"), source_id = "17", title = c("Cells", "Rocks"))
  expect_identical(hush(data_clean(mixed))$title, c("Cells", "Rocks"))
  expect_identical(hush(data_clean(mixed[2:1, ]))$title, c("Rocks", "Cells"))
  expect_identical(kept_titles(mixed, rules = "id"), c("Cells", "Rocks"))
  expect_identical(kept_titles(mixed[2:1, ], rules = "id"), c("Rocks", "Cells"))
  result <- hush(data_deduplicate(mixed, rules = "id"))
  expect_equal(nrow(get_results(result, "removed")), 0L)
  # Two known databases are two numberings: there is nothing to check either.
  expect_equal(nrow(get_results(result, "review")), 0L)
})

test_that("a record exported twice by one database is still removed", {
  twice <- data.frame(database = c("Scopus", "SCOPUS ", "Scopus"), source_id = c("2-s2.0-1", "2-s2.0-1", "2-s2.0-2"),
                      title = c("Cells", "Cells", "Rocks"))
  result <- hush(data_deduplicate(twice, rules = "id"))
  expect_identical(get_results(result, "removed")$id, "P00002")
  expect_identical(get_results(result, "removed")$rule, "id")
  expect_equal(nrow(hush(data_clean(twice))), 2L)
  # Data with no database and no origin is one source, as before.
  bare <- data.frame(source_id = c("s1", "s1", "s3"), title = c("One", "One", "Three"))
  expect_identical(kept_titles(bare, rules = "id"), c("One", "Three"))
  # Yearly exports of one database, merged under two names, still collapse.
  y1 <- data.frame(database = "Scopus", source_id = c("e1", "e2"), title = c("One", "Two"))
  y2 <- data.frame(database = "Scopus", source_id = c("e2", "e3"), title = c("Two", "Three"))
  merged <- hush(data_merge(y2020 = y1, y2021 = y2))
  expect_identical(kept_titles(merged, rules = "id"), c("One", "Two", "Three"))
})

test_that("the same id where a database is not stated is put in review, not removed", {
  a <- data.frame(source_id = "17", title = "Cells")
  b <- data.frame(source_id = "17", title = "Rocks")
  merged <- hush(data_merge(a = a, b = b))
  result <- hush(data_deduplicate(merged, rules = "id"))
  expect_equal(nrow(get_results(result, "papers")), 2L)
  review <- get_results(result, "review")
  expect_identical(review$reason, "same record id, the database of a record not stated")
  expect_identical(c(review$id, review$other_id), c("P00001", "P00002"))
  expect_identical(as.data.frame(result)$review, 1L)
  # Within one such source the id repeats the record.
  expect_equal(nrow(hush(data_deduplicate(hush(data_merge(a = rbind(a, a), b = b)), rules = "id", output = "data"))), 2L)
  # A database on one side only is not settled either.
  half <- data.frame(database = c("A", NA), source_id = "17", title = c("Cells", "Rocks"))
  half_result <- hush(data_deduplicate(half, rules = "id"))
  expect_equal(nrow(get_results(half_result, "papers")), 2L)
  expect_equal(nrow(get_results(half_result, "review")), 1L)
  # A person who has checked the pair removes it.
  checked <- hush(data_deduplicate(merged, rules = "id", confirmed = data.frame(id = "P00002", other_id = "P00001")))
  expect_identical(get_results(checked, "removed")$rule, "confirmed")
})

test_that("a blank id is no id", {
  blank <- data.frame(source_id = c("  ", "  ", "", "", NA, NA, "x"), title = sprintf("Paper %d", 1:7),
                      stringsAsFactors = FALSE)
  expect_equal(nrow(hush(data_deduplicate(blank, rules = "id", output = "data"))), 7L)
  spaced <- data.frame(source_id = c("x", " x "), title = c("One", "Two"), stringsAsFactors = FALSE)
  expect_equal(nrow(hush(data_deduplicate(spaced, rules = "id", output = "data"))), 1L)
  expect_error(data_deduplicate(data.frame(title = "One"), rules = "id"), class = "scientometrics_bad_input")
})

# ---- a record without a title does not join two titles of one DOI ------------------------------

test_that("a missing title leaves two chapters of one DOI apart, in all six orders", {
  chapters <- data.frame(doi = "10.1234/chap", title = c(NA, "Chapter A", "Chapter B"))
  results <- lapply(all_orders, \(order) hush(data_deduplicate(chapters[order, ], rules = "doi")))
  kept <- lapply(results, \(result) sort(get_results(result, "papers")$title, na.last = TRUE))
  expect_true(all(vapply(kept, identical, logical(1), c("Chapter A", "Chapter B", NA))))
  reviews <- lapply(results, review_pairs)
  expect_identical(reviews[[1L]], c("Chapter A ~ Chapter B", "Chapter A ~ NA", "Chapter B ~ NA"))
  expect_true(all(vapply(reviews, identical, logical(1), reviews[[1L]])))
  reasons <- lapply(results, \(result) sort(get_results(result, "review")$reason))
  expect_true(all(vapply(reasons, identical, logical(1),
                         c("same DOI, different titles", rep("same DOI, no title beside different titles", 2L)))))
  expect_true(all(vapply(results, \(result) nrow(get_results(result, "removed")), integer(1)) == 0L))
  # The pairs listed are the same pairs of records in every order.
  listed <- lapply(all_orders, \(order) {
    pairs <- data_duplicates(chapters[order, ])
    sort(vapply(seq_len(nrow(pairs)), \(i) {
      paste(sort(c(pairs$title[i], pairs$other_title[i]), na.last = TRUE), collapse = " ~ ")
    }, character(1)))
  })
  expect_true(all(vapply(listed, identical, logical(1), listed[[1L]])))
  expect_identical(data_duplicates(chapters)$same_title, c(NA, NA, FALSE))
})

test_that("the permissive DOI rule still joins every record of the DOI, in all six orders", {
  chapters <- data.frame(doi = "10.1234/chap", title = c(NA, "Chapter A", "Chapter B"))
  rows <- vapply(all_orders, \(order) {
    nrow(hush(data_deduplicate(chapters[order, ], rules = c("doi", "doi_any_title"), output = "data")))
  }, integer(1))
  expect_identical(rows, rep(1L, 6L))
  anyway <- hush(data_deduplicate(chapters, rules = c("doi", "doi_any_title")))
  expect_identical(get_results(anyway, "removed")$rule, c("doi_any_title", "doi_any_title"))
  expect_equal(nrow(get_results(anyway, "review")), 0L)
})

test_that("a missing title takes the one title of its DOI, in all six orders", {
  one_title <- data.frame(doi = "10.1/one", title = c(NA, "Chapter A", "chapter a!"))
  rows <- vapply(all_orders, \(order) nrow(hush(data_deduplicate(one_title[order, ], rules = "doi", output = "data"))),
                 integer(1))
  expect_identical(rows, rep(1L, 6L))
  # No title at all: one DOI, nothing against it.
  expect_equal(nrow(hush(data_deduplicate(data.frame(doi = "10.1/none", title = c(NA, NA, "?")), rules = "doi",
                                          output = "data"))), 1L)
  # Two records per chapter and one without a title: two chapters and the open record remain.
  book <- data.frame(doi = "10.1/book", title = c("Chapter A", NA, "Chapter B", "CHAPTER A", "Chapter B"))
  result <- hush(data_deduplicate(book, rules = "doi", keep = "first"))
  expect_identical(get_results(result, "papers")$title, c("Chapter A", NA, "Chapter B"))
  expect_identical(get_results(result, "removed")$duplicate_of, c("P00001", "P00003"))
})

# ---- every rule a pair satisfies, and no agreement between empty keys --------------------------

test_that("a pair with one DOI and one title and year is found by either rule", {
  both <- data.frame(title = c("Same title", "Same title"), year = 2020, doi = "10.1/x")
  by_title <- hush(data_deduplicate(both, rules = "title_year"))
  expect_identical(get_results(by_title, "removed")$rule, "title_year")
  by_doi <- hush(data_deduplicate(both, rules = "doi"))
  expect_identical(get_results(by_doi, "removed")$rule, "doi")
  default <- hush(data_deduplicate(both))
  expect_identical(get_results(default, "removed")$rule, "doi")
  expect_identical(as.data.frame(default)$removed, c(1L, 0L))
  # The public list still has the pair once, under the DOI.
  listed <- data_duplicates(both)
  expect_equal(nrow(listed), 1L)
  expect_identical(listed$by, "doi")
})

test_that("titles without a letter or a digit agree with nothing", {
  signs <- data.frame(title = c("\u2014", "!!!"), year = 2020)
  expect_equal(nrow(data_duplicates(signs)), 0L)
  expect_equal(nrow(hush(data_deduplicate(signs, output = "data"))), 2L)
  half <- data.frame(title = c("\u2014", "A real title"), year = 2020)
  expect_equal(nrow(hush(data_deduplicate(half, output = "data"))), 2L)
  # Under one DOI their comparison is unknown, not TRUE.
  shared <- data.frame(title = c("\u2014", "!!!"), year = 2020, doi = "10.1/s")
  expect_identical(data_duplicates(shared)$same_title, NA)
  # A year is needed, and a blank one is none.
  no_year <- data.frame(title = c("Same", "Same", "Same"), year = c(NA, NA, 2020))
  expect_equal(nrow(hush(data_deduplicate(no_year, rules = "title_year", output = "data"))), 3L)
  expect_error(data_duplicates(data.frame(year = 2020)), class = "scientometrics_bad_input")
})

test_that("kept and removed records are the records given, each once, whatever the order", {
  papers <- data.frame(
    title = c("Alpha", "ALPHA", "Beta", NA, "Gamma", "Delta", "--", "Alpha"),
    year = c(2020, 2020, 2021, 2021, 2022, 2022, 2022, 2020),
    doi = c("10.1/a", "10.1/A", "10.1/b", "10.1/b", "10.1/c", "10.1/c", NA, NA),
    source_id = c("s1", "s2", "s3", "s3", "", "s6", "s7", "s8"), stringsAsFactors = FALSE)
  rules <- c("id", "doi", "title_year")
  forward <- hush(data_deduplicate(papers, rules = rules))
  backward <- hush(data_deduplicate(papers[rev(seq_len(nrow(papers))), ], rules = rules))
  count <- \(result) c(nrow(get_results(result, "papers")), nrow(get_results(result, "removed")))
  expect_identical(count(forward), c(5L, 3L))
  expect_identical(count(backward), count(forward))
  expect_length(intersect(get_results(forward, "papers")$id, get_results(forward, "removed")$id), 0L)
  expect_true(all(get_results(forward, "removed")$kept %in% get_results(forward, "papers")$id))
  expect_identical(review_pairs(backward), review_pairs(forward))
})

# ---- a bibliography merged twice keeps its first source ----------------------------------------

test_that("a merged bibliography merged again keeps the first source and id of each record", {
  a <- data.frame(title = "Paper A", year = 2020, doi = "10.1/a")
  b <- data.frame(title = "Paper B", year = 2021, doi = "10.1/b")
  third <- data.frame(title = c("Paper C", "PAPER A"), year = c(2022, 2020), doi = c("10.1/c", "10.1/A"))
  # A first merge is as it was: no column for the call.
  first <- hush(data_merge(a = a, b = b))
  expect_identical(first$origin, c("a", "b"))
  expect_identical(first$origin_id, c("P00001", "P00001"))
  expect_false("origin_merge" %in% names(first))
  again <- hush(data_merge(first = first, c = third))
  expect_identical(again$origin, c("a", "b", "c", "c"))
  expect_identical(again$origin_id, c("P00001", "P00001", "P00001", "P00002"))
  expect_identical(again$origin_merge, c("first", "first", "c", "c"))
  expect_identical(again$id, sprintf("P%05d", 1:4))
  expect_identical(tail(names(again), 3L), c("origin_merge", "origin", "origin_id"))
  expect_false(anyDuplicated(names(again)) > 0L)
  expect_message(data_merge(first = first, c = third), "`origin` and `origin_id` are kept as stated")
  # A third level names the bibliography of the last call, and still the first source.
  deeper <- hush(data_merge(old = again, d = data.frame(title = "Paper D", year = 2023)))
  expect_identical(deeper$origin, c("a", "b", "c", "c", "d"))
  expect_identical(deeper$origin_merge, c(rep("old", 4L), "d"))
  expect_equal(nrow(deeper), nrow(again) + 1L)
  # The first sources can be preferred when the repeats are removed.
  preferred <- hush(data_deduplicate(again, prefer = "c"))
  expect_identical(get_results(preferred, "removed")$origin, "a")
  other <- hush(data_deduplicate(again, prefer = "a"))
  expect_identical(get_results(other, "removed")$origin, "c")
  expect_error(data_deduplicate(again, prefer = "first"), class = "scientometrics_bad_input")
})

test_that("provenance a bibliography states is kept, and what it lacks is filled", {
  labelled <- data.frame(title = c("One", "Two", "Three"), origin = c("search 1", NA, " "),
                         origin_id = c("rec-9", "rec-8", NA), stringsAsFactors = FALSE)
  fresh <- data.frame(title = "Four")
  merged <- hush(data_merge(mine = labelled, new = fresh))
  expect_identical(merged$origin, c("search 1", "mine", "mine", "new"))
  expect_identical(merged$origin_id, c("rec-9", "rec-8", "P00003", "P00001"))
  expect_identical(merged$origin_merge, c("mine", "mine", "mine", "new"))
  expect_false(anyNA(merged$origin))
  # A bibliography cannot be named as a source another one already holds.
  first <- hush(data_merge(a = data.frame(title = "A"), b = data.frame(title = "B")))
  expect_error(data_merge(first = first, a = fresh), class = "scientometrics_bad_input")
  expect_error(data_merge(a = fresh, first = first), class = "scientometrics_bad_input")
})
