# data_bibnets(), data_merge(), data_deduplicate(), data_completeness().

quiet <- function(expr) suppressMessages(expr)

# A result of a bibnets reader, written by hand: list-columns, the reader's `id`.
bibnets_shaped <- function() {
  records <- data.frame(id = c("WOS:1", "WOS:2", "WOS:3"), title = c("A study", "Another", "Third"),
                        year = c(2021L, 2022L, 2022L), journal = c("J ONE", "J TWO", "J ONE"),
                        doi = c("10.1/a", NA, "10.1/c"), cited_by_count = c(4L, 0L, 1L), stringsAsFactors = FALSE)
  records$authors <- list(c("SMITH, J", "JONES, A"), "LEE, K", character(0))
  records$keywords <- list(c("networks", "education"), character(0), "networks")
  records$index_keywords <- list("SCIENTOMETRICS", character(0), character(0))
  records$affiliations <- list(c("Univ A", "Univ B"), "Univ A", character(0))
  records$countries <- list(c("Finland", "Spain"), "Finland", character(0))
  records
}

# Two small exports of the same field, with records that repeat.
two_sources <- function() {
  scopus <- data_tidy(data.frame(
    title = c("Learning analytics today", "Networks of keywords", "A review of reviews", "Sequence mining"),
    year = c(2020, 2021, 2022, 2023),
    doi = c("10.1/la", NA, "10.1/rr", "10.1/sm"),
    journal = c("Computers & Education", "Scientometrics", "J Reviews", "J Seq"),
    abstract = c("Text", NA, "Text", "Text"),
    stringsAsFactors = FALSE))
  wos <- data_tidy(data.frame(
    title = c("LEARNING ANALYTICS TODAY", "Networks of keywords!", "Sequence mining, part two", "Another paper"),
    year = c(2020, 2021, 2023, 2024),
    doi = c("https://doi.org/10.1/LA", NA, NA, "10.1/ap"),
    journal = c("COMPUTERS AND EDUCATION", "SCIENTOMETRICS", "J SEQ", "J OTHER"),
    abstract = c(NA, "Text", "Text", "Text"),
    stringsAsFactors = FALSE))
  list(scopus = scopus, wos = wos)
}

# ---- from_bibnets ------------------------------------------------------------------

test_that("data_bibnets() writes a bibnets result in the tidy shape", {
  papers <- quiet(data_bibnets(bibnets_shaped(), database = "Web of Science"))
  expect_identical(papers$id, c("P00001", "P00002", "P00003"))
  expect_identical(papers$source_id, c("WOS:1", "WOS:2", "WOS:3"))
  # "SMITH, J" is the family name, then the given name: J SMITH.
  expect_identical(papers$authors, c("J SMITH; A JONES", "K LEE", NA))
  expect_identical(papers$authors_raw, c("SMITH, J; JONES, A", "LEE, K", NA))
  # An empty list is no value.
  expect_identical(papers$keywords, c("networks; education", NA, "networks"))
  expect_identical(papers$keywords_plus, c("SCIENTOMETRICS", NA, NA))
  expect_identical(papers$institutions, c("Univ A; Univ B", "Univ A", NA))
  expect_identical(papers$country, c("Finland; Spain", "Finland", NA))
  expect_identical(papers$database, rep("Web of Science", 3L))
  expect_false(any(vapply(papers, is.list, logical(1))))
  expect_false(any(c("affiliations", "countries", "index_keywords") %in% names(papers)))
  # Affiliations given as text (the Scopus reader) are the addresses.
  scopus <- data.frame(id = "2-s2.0-1", title = "A", affiliations = "Univ A, Joensuu, Finland")
  scopus$authors <- list("SMITH J")
  expect_identical(quiet(data_bibnets(scopus))$addresses, "Univ A, Joensuu, Finland")
  expect_message(data_bibnets(bibnets_shaped()), "one per affiliation, not one per author")
})

test_that("data_bibnets() refuses what is not a bibnets result", {
  expect_error(data_bibnets(data.frame()), class = "scientometrics_bad_input")
  expect_error(data_bibnets("file.txt"), class = "scientometrics_bad_input")
  expect_error(data_bibnets(bibnets_shaped(), database = c("a", "b")), class = "scientometrics_bad_input")
})

test_that("every file bibnets ships is read, made tidy and described", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  skip_if_not_installed("bibnets")
  files <- list.files(system.file("extdata", package = "bibnets"), full.names = TRUE)
  expect_true(length(files) >= 5L)
  read <- lapply(files, \(file) quiet(data_bibnets(bibnets::read_biblio(file))))
  expect_true(all(vapply(read, \(papers) !anyDuplicated(papers$id) && !any(vapply(papers, is.list, logical(1))), logical(1))))
  expect_true(all(vapply(read, \(papers) all(c("id", "title", "year", "journal", "authors", "source_id") %in% names(papers)),
                         logical(1))))
  described <- lapply(read, \(papers) quiet(.describe(papers, current_year = 2026)))
  expect_true(all(vapply(described, \(x) inherits(x, "scientometrics_result"), logical(1))))
  # OpenAlex: 30 works; the authors as OpenAlex writes them, without special characters.
  openalex <- quiet(data_bibnets(bibnets::read_biblio(system.file("extdata", "openalex_works.csv", package = "bibnets"))))
  expect_equal(nrow(openalex), 30L)
  expect_identical(openalex$authors[1L], "Jakub Kuzilek; Martin Hlosta; Zdenek Zdrahal")
  counted <- quiet(.frequencies(openalex, what = "authors", n = Inf))
  expect_equal(sum(counted$frequencies$papers), length(unlist(strsplit(openalex$authors, ";", fixed = TRUE))))
  expect_s3_class(quiet(.frequencies(openalex, what = "institutions")), "scientometrics_result")
  expect_s3_class(quiet(.trends(openalex, what = "keywords")), "scientometrics_result")
})

# ---- stack_sources -----------------------------------------------------------------

test_that("data_merge() stacks the exports and keeps where each record came from", {
  sources <- two_sources()
  stacked <- quiet(data_merge(scopus = sources$scopus, wos = sources$wos))
  expect_equal(nrow(stacked), nrow(sources$scopus) + nrow(sources$wos))
  expect_identical(stacked$origin, rep(c("scopus", "wos"), each = 4L))
  expect_identical(stacked$origin_id, rep(sprintf("P%05d", 1:4), 2L))
  expect_identical(stacked$id, sprintf("P%05d", 1:8))
  expect_identical(tail(names(stacked), 2L), c("origin", "origin_id"))
  # A field one export lacks is empty for its records.
  only_wos <- transform(sources$wos, pages = "1-9")
  wider <- quiet(data_merge(scopus = sources$scopus, wos = only_wos))
  expect_identical(wider$pages, c(rep(NA, 4L), rep("1-9", 4L)))
  expect_message(data_merge(scopus = sources$scopus, wos = only_wos), "scopus has no pages")
  # A bibnets result is made tidy first; an unnamed export is named by its single database.
  mixed <- quiet(data_merge(transform(sources$scopus, database = "Scopus"), wos = bibnets_shaped()))
  expect_identical(unique(mixed$origin), c("Scopus", "wos"))
  expect_identical(mixed$authors[5:7], c("J SMITH; A JONES", "K LEE", NA))
})

test_that("data_merge() refuses what it cannot name or stack", {
  sources <- two_sources()
  expect_error(data_merge(scopus = sources$scopus), class = "scientometrics_bad_input")
  expect_error(data_merge(sources$scopus, sources$wos), class = "scientometrics_bad_input")
  expect_error(data_merge(a = sources$scopus, a = sources$wos), class = "scientometrics_bad_input")
  expect_error(data_merge(a = sources$scopus, b = data.frame()), class = "scientometrics_bad_input")
})

# ---- remove_duplicates -------------------------------------------------------------

test_that("data_deduplicate() removes by named rules and says which record stands for each", {
  sources <- two_sources()
  stacked <- quiet(data_merge(scopus = sources$scopus, wos = sources$wos))
  result <- quiet(data_deduplicate(stacked))
  expect_named(result, c("rules", "papers", "removed", "review"))
  # P1 and P5 share a DOI (one behind a resolver, in other capitals); P2 and P6 share
  # a title (letters and digits) and a year. P1 has 5 fields filled (title, year, doi,
  # journal, abstract), P5 4 (no abstract): P1 is kept. P2 has 3 (no doi, no abstract),
  # P6 4 (an abstract): P6 is kept.
  expect_identical(result$removed$id, c("P00002", "P00005"))
  expect_identical(result$removed$rule, c("title_year", "doi"))
  expect_identical(result$removed$duplicate_of, c("P00006", "P00001"))
  expect_identical(result$removed$kept, c("P00006", "P00001"))
  expect_identical(result$removed$origin, c("scopus", "wos"))
  expect_identical(result$papers$id, c("P00001", "P00003", "P00004", "P00006", "P00007", "P00008"))
  expect_identical(result$rules$rule, c("doi", "title_year"))
  expect_identical(result$rules$removed, c(1L, 1L))
  # Kept and removed are all the records, once.
  expect_equal(nrow(result$papers) + nrow(result$removed), nrow(stacked))
  expect_length(intersect(result$papers$id, result$removed$id), 0L)
  expect_true(all(result$removed$kept %in% result$papers$id))
  # "first" keeps the record that comes first; `prefer` puts a source first.
  first <- quiet(data_deduplicate(stacked, keep = "first"))
  expect_identical(first$removed$id, c("P00005", "P00006"))
  preferred <- quiet(data_deduplicate(stacked, prefer = "wos"))
  expect_identical(sort(preferred$removed$id), c("P00001", "P00002"))
  expect_identical(preferred$removed$origin, c("scopus", "scopus"))
  # One rule only.
  by_doi <- quiet(data_deduplicate(stacked, rules = "doi"))
  expect_identical(by_doi$removed$id, "P00005")
  expect_identical(by_doi$rules$rule, "doi")
  expect_message(data_deduplicate(stacked), "2 of 8 records removed \\(25.0%; doi: 1, title_year: 1\\); 6 papers remain")
  # output = "data": the papers kept, the same as the result's `papers`, and nothing else.
  kept <- suppressMessages(data_deduplicate(stacked, output = "data"))
  expect_identical(kept, suppressMessages(data_deduplicate(stacked))$papers)
  expect_error(data_deduplicate(stacked, output = "papers"), class = "scientometrics_bad_input")
})

test_that("pairs a rule does not settle are put in review, and removed only when confirmed", {
  # The chapters of a book carry the book's DOI; one source lists reviews of one book in two journals.
  papers <- data_tidy(data.frame(
    title = c("Chapter one", "Chapter two", "Book review", "Book review", "Sequence mining", "Sequence mining part two"),
    year = c(2020, 2020, 2021, 2021, 2022, 2022),
    doi = c("10.1/book", "10.1/book", NA, NA, NA, NA),
    journal = c("Book", "Book", "J One", "J Two", "J Seq", "J Seq")))
  result <- quiet(data_deduplicate(papers, tolerance = 0.6))
  expect_equal(nrow(result$removed), 0L)
  expect_identical(result$review$reason, c("same DOI, different titles", "same title and year, different journals in one source",
                                           "similar titles"))
  expect_identical(result$review$id, c("P00001", "P00003", "P00005"))
  expect_identical(result$review$other_id, c("P00002", "P00004", "P00006"))
  # "SEQUENCE MINING" (15) and "SEQUENCE MINING PART TWO" (24): 9 insertions, 1 - 9/24.
  expect_equal(result$review$similarity[3L], 1 - 9 / 24)
  expect_identical(result$rules$review, c(1L, 1L, 1L))
  # The pairs found similar are below a higher tolerance.
  expect_equal(nrow(quiet(data_deduplicate(papers, tolerance = 0.7))$review), 2L)
  # A pair checked by a person is removed under its own rule.
  checked <- quiet(data_deduplicate(papers, tolerance = 0.6, confirmed = data.frame(id = "P00006", other_id = "P00005")))
  expect_identical(checked$removed$id, "P00006")
  expect_identical(checked$removed$rule, "confirmed")
  expect_identical(checked$rules$removed, c(0L, 0L, 1L, 0L))
  expect_false("similar titles" %in% checked$review$reason)
  # A rule of its own removes a DOI shared by different titles.
  anyway <- quiet(data_deduplicate(papers, rules = c("doi", "doi_any_title", "title_year")))
  expect_identical(anyway$removed$id, "P00002")
  expect_identical(anyway$removed$rule, "doi_any_title")
  expect_identical(anyway$rules$removed, c(0L, 1L, 0L))
  expect_false("same DOI, different titles" %in% anyway$review$reason)
  # Across two sources, the same title and year under two spellings of a journal is one paper.
  across <- quiet(data_merge(a = papers[3L, ], b = papers[4L, ]))
  expect_identical(quiet(data_deduplicate(across))$removed$rule, "title_year")
})

test_that("records joined through another record are one group", {
  # P1-P2 share a DOI, P2-P3 a title and year: one group, one record kept.
  papers <- data_tidy(data.frame(title = c("Alpha", "Beta", "BETA"), year = c(2020, 2021, 2021),
                               doi = c("10.1/x", "10.1/X", NA), journal = c("J", "J", "J")))
  result <- quiet(data_deduplicate(papers, rules = c("doi", "title_year"), keep = "first"))
  # The DOI pair has different titles: it is for review, so only P2 and P3 are joined.
  expect_identical(result$removed$id, "P00003")
  papers$title[2:3] <- c("Alpha", "ALPHA")
  joined <- quiet(data_deduplicate(papers, keep = "first"))
  expect_identical(joined$removed$id, c("P00002", "P00003"))
  expect_identical(joined$removed$kept, c("P00001", "P00001"))
  # P3 is joined to the group through P2, by its title.
  expect_identical(joined$removed$duplicate_of, c("P00001", "P00002"))
  expect_identical(joined$removed$rule, c("doi", "title_year"))
})

test_that("the records kept do not depend on the order of the data", {
  sources <- two_sources()
  stacked <- quiet(data_merge(scopus = sources$scopus, wos = sources$wos))
  kept <- quiet(data_deduplicate(stacked))$papers
  shuffled <- stacked[c(8, 3, 6, 1, 5, 2, 7, 4), ]
  rownames(shuffled) <- NULL
  kept_again <- quiet(data_deduplicate(shuffled))$papers
  expect_setequal(kept$id, kept_again$id)
})

test_that("data_deduplicate() refuses bad arguments", {
  stacked <- quiet(data_merge(scopus = two_sources()$scopus, wos = two_sources()$wos))
  expect_error(data_deduplicate(stacked, rules = "fuzzy"), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, rules = character()), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, prefer = "pubmed"), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(two_sources()$scopus, prefer = "scopus"), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, tolerance = 1.5), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, within_year = NA), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, confirmed = data.frame(id = "P09999", other_id = "P00001")),
               class = "scientometrics_bad_input")
  expect_error(data_deduplicate(data.frame(year = 2020)), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, keep = "best"))
})

test_that("data_deduplicate() matches bibliometrix on planted duplicates of the fixture", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  # Planted: rows 1-3 copied as they are; rows 4-5 copied with the DOI behind a resolver.
  # The fixture already holds one DOI twice.
  copies <- M[1:5, ]
  copies$DI[4:5] <- paste0("https://doi.org/", tolower(copies$DI[4:5]))
  planted <- rbind(M, copies)
  rownames(planted) <- NULL
  # bibliometrix writes its own SR: the records are followed by their row.
  planted$ROW <- seq_len(nrow(planted))
  ours <- quiet(data_deduplicate(planted, keep = "first"))
  expect_equal(nrow(ours$removed), 6L)
  expect_identical(ours$removed$rule, rep("doi", 6L))
  invisible(utils::capture.output(merged <- bibliometrix::mergeDbSources(planted, verbose = FALSE)))
  # bibliometrix compares the DOI as written: the three plain copies and the fixture's own.
  removed_there <- setdiff(planted$ROW, merged$ROW)
  expect_length(removed_there, 4L)
  removed_here <- ours$removed$ROW
  expect_true(all(removed_there %in% removed_here))
  # The two removed here only are the copies behind a resolver, rows 405 and 406.
  expect_setequal(setdiff(removed_here, removed_there), c(405L, 406L))
  # Both keep the first record of each pair.
  expect_true(all(removed_there > 1L))
})

test_that("data_deduplicate() and bibliometrix on a Web of Science and a Scopus export", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("bibliometrixData")
  env <- new.env()
  utils::data("scopusCollection", "isiCollection", package = "bibliometrixData", envir = env)
  # Each record followed by its row, which both functions carry along.
  wos <- transform(env$isiCollection, ROW = seq_len(nrow(env$isiCollection)))
  scopus <- transform(env$scopusCollection, ROW = nrow(wos) + seq_len(nrow(env$scopusCollection)))
  stacked <- quiet(data_merge(wos = wos, scopus = scopus))
  ours <- quiet(data_deduplicate(stacked, keep = "first"))
  invisible(utils::capture.output(merged <- bibliometrix::mergeDbSources(wos, scopus)))
  removed_here <- ours$removed$ROW
  removed_there <- setdiff(stacked$ROW, merged$ROW)
  letters_only <- \(text) gsub("[^A-Z0-9]", "", toupper(text))
  expect_equal(nrow(stacked), 816L)
  expect_equal(nrow(ours$papers), 598L)
  expect_equal(nrow(merged), 596L)
  # Which copy of a pair goes is each function's own choice, and the two choose differently: of the same
  # paper of 2016, bibliometrix drops row 2 where this drops row 337. Counted row by row that is two
  # disagreements and not none, which puts 41 and 43 rows apart where 9 and 8 duplicates are. The
  # duplicates found are compared instead, by the title and year their copies share.
  group <- paste(letters_only(stacked$title), stacked$year)
  groups_here <- unique(group[match(removed_here, stacked$ROW)])
  groups_there <- unique(group[match(removed_there, stacked$ROW)])
  expect_length(intersect(groups_here, groups_there), 206L)
  only_here <- setdiff(groups_here, groups_there)
  only_there <- setdiff(groups_there, groups_here)
  expect_length(only_here, 9L)
  expect_length(only_there, 8L)
  # Found here only: the copies differ in punctuation, which bibliometrix reads as two titles
  # ("BIBLIOMETRICS/THEORY" against "BIBLIOMETRICS THEORY"), so it keeps them both.
  punctuation <- vapply(only_here, \(k) {
    titles <- stacked$title[group == k]
    length(unique(titles)) > 1L && length(unique(letters_only(titles))) == 1L
  }, logical(1))
  expect_true(all(punctuation))
  # Found there only: seven are a title and year shared by two or three journals, which this puts in
  # `review` instead of removing; the eighth is Barre's paper, dated 1994 by one database and 1995 by the
  # other, which no rule here joins across years (below).
  reviewed <- vapply(only_there, \(k) any(stacked$id[group == k] %in% c(ours$review$id, ours$review$other_id)),
                     logical(1))
  expect_equal(sum(reviewed), 7L)
  expect_equal(sum(!reviewed), 1L)
  # duplicatedMatching(tol = 0.95) removes no more than its exact matching: rows of the
  # whole matrix of similarities must be equal for a record to go.
  M <- data_bibliometrix(stacked)
  expect_equal(nrow(bibliometrix::duplicatedMatching(M, Field = "TI", tol = 0.95)),
               nrow(bibliometrix::duplicatedMatching(M, Field = "TI", exact = TRUE)))
  similar <- quiet(data_deduplicate(stacked, tolerance = 0.95))
  expect_true(all(similar$review$similarity[similar$review$reason == "similar titles"] >= 0.95))
  # A copy of one paper dated by two databases a year apart (Barre, Scientometrics 1994 and 1995, rows 272
  # and 766) is put in `review` and not removed: no rule here tolerates a year of difference, where
  # bibliometrix 5.6.0 joins such a pair itself when the title is unique and long, the first author shares a
  # word and the source is the same. `confirmed` removes it once a person has checked it.
  barre <- stacked$id[stacked$ROW %in% c(272L, 766L)]
  expect_length(barre, 2L)
  loose <- quiet(data_deduplicate(stacked, keep = "first", within_year = FALSE, tolerance = 0.95))
  expect_false(any(loose$removed$ROW %in% c(272L, 766L)))
  expect_true(any(loose$review$id %in% barre & loose$review$other_id %in% barre))
  decided <- quiet(data_deduplicate(stacked, keep = "first",
                                    confirmed = data.frame(id = barre[2L], other_id = barre[1L])))
  expect_true(any(decided$removed$ROW == 766L))
})

test_that("a deduplication is drawn, without a title", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  skip_if_not_installed("ggplot2")
  stacked <- quiet(data_merge(scopus = two_sources()$scopus, wos = two_sources()$wos))
  figure <- plot(quiet(data_deduplicate(stacked)))
  expect_s3_class(figure, "ggplot")
  expect_null(figure$labels$title)
  expect_s3_class(ggplot2::ggplot_build(figure), "ggplot_built")
})

# ---- completeness ------------------------------------------------------------------

test_that("data_completeness() counts what is missing in every field", {
  papers <- data_tidy(data.frame(title = c("A", "B", "C", "D"), year = c(2020, 2021, NA, 2022),
                               doi = c("10.1/a", "", NA, "none"), cited_by_count = c(3, 0, 1, 2),
                               stringsAsFactors = FALSE))
  result <- quiet(data_completeness(papers))
  table <- result$completeness
  expect_named(table, c("field", "tag", "papers", "missing", "percent_missing", "rating"))
  at <- \(field) table[table$field == field, ]
  # doi: "", NA and "none" are missing, 3 of 4; year 1 of 4.
  expect_equal(at("doi")$missing, 3L)
  expect_equal(at("doi")$percent_missing, 75)
  expect_identical(at("doi")$rating, "Critical")
  expect_equal(at("year")$percent_missing, 25)
  expect_identical(at("year")$rating, "Poor")
  expect_identical(at("title")$rating, "Excellent")
  expect_identical(at("id")$tag, NA_character_)
  expect_identical(at("doi")$tag, "DI")
  expect_true(all(diff(table$percent_missing) >= 0))
  key <- result$key_fields
  expect_equal(nrow(key), 15L)
  expect_identical(key$rating[key$tag == "AB"], "Completely missing")
  expect_equal(key$missing[key$tag == "AB"], 4)
  # Every count 0: the counts are taken to be absent, unless asked otherwise.
  uncounted <- transform(papers, cited_by_count = 0)
  counted <- quiet(data_completeness(uncounted))$completeness
  expect_equal(counted$missing[counted$field == "cited_by_count"], 4)
  kept <- quiet(data_completeness(uncounted, zero_citations = FALSE))$completeness
  expect_equal(kept$missing[kept$field == "cited_by_count"], 0)
  # Only the texts named are missing.
  strict <- quiet(data_completeness(papers, missing_values = ""))$completeness
  expect_equal(strict$missing[strict$field == "doi"], 2L)
  # A span counts its papers only.
  recent <- quiet(data_completeness(papers, span = c(2021, 2022)))$completeness
  expect_equal(unique(recent$papers), 2L)
})

test_that("the ratings follow bibliometrix's cuts", {
  expect_identical(.so_rating(c(0, 0.01, 10, 10.01, 20, 20.01, 50, 50.01, 99.99, 100, NA)),
                   c("Excellent", "Good", "Good", "Acceptable", "Acceptable", "Poor", "Poor", "Critical", "Critical",
                     "Completely missing", "Completely missing"))
})

test_that("data_completeness() refuses bad arguments", {
  papers <- data_tidy(data.frame(title = "A", year = 2020))
  expect_error(data_completeness(data.frame()), class = "scientometrics_bad_input")
  expect_error(data_completeness(papers, missing_values = NA_character_), class = "scientometrics_bad_input")
  expect_error(data_completeness(papers, zero_citations = "yes"), class = "scientometrics_bad_input")
  expect_error(data_completeness(papers, span = c(2030, 2031)), class = "scientometrics_bad_input")
})

test_that("data_completeness() equals bibliometrix's missingData()", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("bibliometrixData")
  env <- new.env()
  utils::data("scopusCollection", "isiCollection", package = "bibliometrixData", envir = env)
  sets <- list(readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M, env$scopusCollection, env$isiCollection)
  agree <- vapply(sets, \(M) {
    theirs <- bibliometrix::missingData(M)
    ours <- quiet(data_completeness(M))
    all_tags <- ours$completeness[match(theirs$allTags$cols, .bb_tag_names(ours$completeness$field)), ]
    key <- ours$key_fields
    identical(as.integer(theirs$allTags$missing_counts), all_tags$missing) &&
      isTRUE(all.equal(theirs$allTags$missing_pct, round(all_tags$percent_missing, 2), tolerance = sqrt(.Machine$double.eps))) &&
      identical(theirs$allTags$status, all_tags$rating) &&
      identical(theirs$mandatoryTags$tag, key$tag) &&
      identical(as.numeric(theirs$mandatoryTags$missing_counts), as.numeric(key$missing)) &&
      isTRUE(all.equal(theirs$mandatoryTags$missing_pct, round(key$percent_missing, 2), tolerance = sqrt(.Machine$double.eps))) &&
      identical(theirs$mandatoryTags$status, key$rating)
  }, logical(1))
  expect_true(all(agree))
})

test_that("completeness is drawn, without a title", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  skip_if_not_installed("ggplot2")
  figure <- plot(quiet(data_completeness(data_tidy(data.frame(title = c("A", NA), year = c(2020, 2021))))))
  expect_s3_class(figure, "ggplot")
  expect_null(figure$labels$title)
  expect_s3_class(ggplot2::ggplot_build(figure), "ggplot_built")
})

test_that("the rule \"id\" removes a record exported twice, and nothing that only looks alike", {
  # Records 1 and 3 are one record of the source; records 4 and 5 are two papers with one title, year and author.
  papers <- data_tidy(data.frame(
    title = c("A study", "Another study", "A study", "The sleep of school children", "The sleep of school children"),
    year = c(2020, 2021, 2020, 1913, 1913), authors = c("A One", "B Two", "A One", "L Terman", "L Terman"),
    doi = c("10.1/a", "10.1/b", "10.1/a", "10.1/p1", "10.1/p2"),
    source_id = c("2-s2.0-1", "2-s2.0-2", "2-s2.0-1", "2-s2.0-4", "2-s2.0-5"), stringsAsFactors = FALSE))
  result <- quiet(data_deduplicate(papers, rules = "id"))
  expect_identical(result$papers$id, c("P00001", "P00002", "P00004", "P00005"))
  expect_identical(c(result$removed$id, result$removed$rule, result$removed$kept), c("P00003", "id", "P00001"))
  expect_equal(c(result$rules$removed, nrow(result$review)), c(1, 0))
  # The likeness of titles, asked for, does remove the second part: the reason it is not the rule used for cleaning.
  expect_equal(nrow(quiet(data_deduplicate(papers, rules = c("id", "title_year")))$papers), 3L)
  # A record without an id is never taken for another.
  blank <- transform(papers, source_id = c(NA, NA, "", "", "x"))
  expect_equal(nrow(quiet(data_deduplicate(blank, rules = "id"))$papers), 5L)
  expect_error(data_deduplicate(papers[setdiff(names(papers), "source_id")], rules = "id"), class = "scientometrics_bad_input")
  # With this rule alone no title or DOI is needed.
  expect_equal(nrow(quiet(data_deduplicate(papers[c("id", "source_id")], rules = "id"))$papers), 4L)
})


# ---- shares by hand, invariants and refusals -------------------------------------------

test_that("data_completeness() gives each field its share missing by hand, whatever the order of the papers", {
  papers <- data_tidy(data.frame(title = c("A", "B", "C", "D"), year = c(2020, 2021, NA, 2022),
                               doi = c("10.1/a", "", NA, "10.1/d"), cited_by_count = c(3, 0, 1, 2),
                               stringsAsFactors = FALSE))
  table <- get_results(quiet(data_completeness(papers)), "completeness")
  # doi: "" and NA, 2 of 4 papers (50%, Poor); year: NA, 1 of 4 (25%, Poor).
  expect_equal(table$missing[table$field == "doi"], 2L)
  expect_equal(table$percent_missing[table$field == "doi"], 50)
  expect_equal(table$percent_missing, 100 * table$missing / table$papers)
  # With no text counted as missing, only the NA of doi is.
  strict <- get_results(quiet(data_completeness(papers, missing_values = character(0))), "completeness")
  expect_equal(strict$missing[strict$field == "doi"], 1L)
  reversed <- get_results(quiet(data_completeness(papers[4:1, ])), "completeness")
  expect_equal(reversed, table)
  expect_equal(as.data.frame(quiet(data_completeness(papers))), table, ignore_attr = c("class", "asked"))
})

test_that("data_merge() keeps every record once, with its origin, for three sources", {
  sources <- two_sources()
  stacked <- quiet(data_merge(scopus = sources$scopus, wos = sources$wos, again = sources$scopus[1:2, ]))
  expect_equal(nrow(stacked), 4L + 4L + 2L)
  expect_identical(as.vector(table(stacked$origin)[c("scopus", "wos", "again")]), c(4L, 4L, 2L))
  expect_identical(stacked$origin_id[stacked$origin == "again"], c("P00001", "P00002"))
  expect_false(anyDuplicated(stacked$id) > 0L)
  expect_error(data_merge(scopus = sources$scopus, wos = "file.txt"), class = "scientometrics_bad_input")
  expect_error(data_merge(), class = "scientometrics_bad_input")
})

test_that("data_bibnets() keeps the records in their order and makes every list a text", {
  records <- bibnets_shaped()
  forward <- quiet(data_bibnets(records))
  backward <- quiet(data_bibnets(records[3:1, ]))
  expect_identical(backward$source_id, rev(forward$source_id))
  expect_identical(backward$authors, rev(forward$authors))
  expect_identical(backward$id, forward$id)
  # A name with more than one given name: "DOE, JANE A" is JANE A DOE.
  named <- data.frame(id = "W1", title = "x")
  named$authors <- list(c("SMITH, J", "DOE, JANE A"))
  expect_identical(quiet(data_bibnets(named))$authors, "J SMITH; JANE A DOE")
  expect_error(data_bibnets(bibnets_shaped(), database = ""), class = "scientometrics_bad_input")
})

test_that("data_deduplicate() keeps and removes every record once, whatever the source preferred", {
  sources <- two_sources()
  stacked <- quiet(data_merge(scopus = sources$scopus, wos = sources$wos))
  invisible(lapply(list(NULL, "wos", "scopus"), \(preferred) {
    result <- quiet(data_deduplicate(stacked, prefer = preferred))
    kept <- get_results(result, "papers")
    removed <- get_results(result, "removed")
    expect_setequal(c(kept$id, removed$id), stacked$id)
    expect_equal(sum(get_results(result, "rules")$removed), nrow(removed))
  }))
  expect_error(data_deduplicate(stacked, rules = c("doi", "doi")), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, rules = "abstract"), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, prefer = NA_character_), class = "scientometrics_bad_input")
  expect_error(data_deduplicate(stacked, confirmed = data.frame(id = "P00001")), class = "scientometrics_bad_input")
})
