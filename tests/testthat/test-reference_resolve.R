# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

quietly <- suppressMessages
cited_works <- function() {
  data.frame(id = c("W1", "W2", "W3"), doi = c("https://doi.org/10.1145/1118178.1118215", NA, "https://doi.org/10.1/x"),
             year = c("2006", "1980", NA), author = c("Jeannette M. Wing", "Seymour Papert", NA),
             source = c("Communications of the ACM", NA, "A source; with, signs"), volume = c("49", NA, NA),
             page = c("33", NA, NA), stringsAsFactors = FALSE)
}
openalex_papers <- function() {
  data.frame(title = c("One", "Two", "Three"), year = 2020:2022,
             references = c("W1; W2", "https://openalex.org/W1; W9", NA), stringsAsFactors = FALSE)
}

# OpenAlex, for the tests: no request leaves this machine. `works` is what OpenAlex holds, as cited_works()
# writes it; `answer(held, asked, page)` says which of the works asked for one request sends back (all of them
# unless a test says otherwise) and how many it says there are. Every request is written to `log`.
openalex_work <- function(row) {
  list(id = paste0("https://openalex.org/", row$id), doi = if (is.na(row$doi)) NULL else row$doi,
       publication_year = if (is.na(row$year)) NULL else as.integer(row$year),
       authorships = if (is.na(row$author)) list() else list(list(author = list(display_name = row$author))),
       primary_location = list(source = if (is.na(row$source)) NULL else list(display_name = row$source)),
       biblio = list(volume = if (is.na(row$volume)) NULL else row$volume, first_page = if (is.na(row$page)) NULL else row$page))
}
openalex_mock <- function(works, log = new.env(), answer = function(held, asked, page) list(send = held, count = length(held))) {
  log$filters <- character()
  log$pages <- integer()
  log$keys <- character()
  function(req) {
    query <- httr2::url_parse(req$url)$query
    asked <- strsplit(sub("^openalex:", "", query$filter), "|", fixed = TRUE)[[1L]]
    page <- as.integer(query$page)
    log$filters <- c(log$filters, query$filter)
    log$pages <- c(log$pages, page)
    log$keys <- c(log$keys, query$api_key %||% NA_character_)
    said <- answer(intersect(asked, works$id), asked, page)
    sent <- lapply(match(said$send, works$id), function(at) openalex_work(works[at, ]))
    httr2::response_json(body = list(meta = list(count = said$count), results = sent))
  }
}
# A hundred cited works, W1 to W100, each with an author, a year and a source.
hundred_works <- function() {
  data.frame(id = paste0("W", 1:100), doi = NA_character_, year = as.character(1900 + 1:100), author = paste("Ada", LETTERS[1 + (1:100) %% 26]),
             source = "A journal", volume = NA_character_, page = NA_character_, stringsAsFactors = FALSE)
}
by_id <- function(found) found[order(found$id), c("id", "year")]

test_that("reference_resolve() writes each identifier as a reference and keeps the identifiers", {
  skip_if_not_installed("httr2")
  log <- new.env()
  httr2::local_mocked_responses(openalex_mock(cited_works(), log))
  # The key is given: no stored key is looked for, and it goes with every request.
  local_mocked_bindings(key_get = function(...) stop("a stored key was looked for"))
  expect_message(resolved <- reference_resolve(openalex_papers(), key = "a-key-for-the-tests"), "2 of 3 cited works found")
  expect_true(all(log$keys == "a-key-for-the-tests"))
  # W9 is not on OpenAlex: it is asked for with the others, then alone, and is listed as not found.
  expect_identical(attr(resolved, "not_found")$id, "W9")
  expect_true("openalex:W9" %in% log$filters)
  expect_identical(nrow(attr(resolved, "not_described")), 0L)
  # First author in initials, year, source, volume, page and DOI, those the work has.
  expect_identical(resolved$references[1],
                   "Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215; Papert S, 1980")
  # An identifier written as an address is read; one OpenAlex does not hold stays as it is.
  expect_identical(resolved$references[2], "Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215; W9")
  expect_true(is.na(resolved$references[3]))
  expect_identical(resolved$references_raw, openalex_papers()$references)
  # The same number of references before and after, paper by paper.
  count <- function(cells) lengths(strsplit(cells[!is.na(cells)], ";", fixed = TRUE))
  expect_identical(count(resolved$references), count(resolved$references_raw))
  # Run again on its own result, it changes nothing: the one identifier left is still not found.
  expect_identical(quietly(reference_resolve(resolved, key = "a-key-for-the-tests"))$references, resolved$references)
})

test_that(".rr_fetch() asks again for what a short answer left out", {
  skip_if_not_installed("httr2")
  works <- hundred_works()
  log <- new.env()
  # The request of a hundred says there are a hundred works and sends one; smaller requests are answered whole.
  httr2::local_mocked_responses(openalex_mock(works, log, function(held, asked, page) {
    if (length(asked) == 100L) return(list(send = if (page == 1L) "W1" else character(), count = 100L))
    list(send = held, count = length(held))
  }))
  found <- .rr_fetch(works$id, key = "a-key-for-the-tests")
  expect_identical(by_id(found), by_id(works), ignore_attr = TRUE)
  expect_identical(nrow(attr(found, "not_found")), 0L)
  # Page 1 and the empty page 2 of the hundred, then the 99 left in two batches of fifty or fewer.
  expect_identical(attr(found, "requests"), 4L)
  expect_identical(attr(found, "requests"), length(log$filters))
  # Asked for in another order, the same works come back.
  httr2::local_mocked_responses(openalex_mock(works, new.env(), function(held, asked, page) {
    if (length(asked) == 100L) return(list(send = if (page == 1L) asked[1L] else character(), count = 100L))
    list(send = held, count = length(held))
  }))
  expect_identical(by_id(.rr_fetch(rev(works$id), key = "a-key-for-the-tests")), by_id(works), ignore_attr = TRUE)
})

test_that(".rr_fetch() reads an answer in several pages to its last page", {
  skip_if_not_installed("httr2")
  works <- hundred_works()
  log <- new.env()
  httr2::local_mocked_responses(openalex_mock(works, log, function(held, asked, page) {
    list(send = if (page == 1L) held[seq_len(60L)] else if (page == 2L) held[-seq_len(60L)] else character(), count = length(held))
  }))
  found <- .rr_fetch(works$id, key = "a-key-for-the-tests")
  expect_identical(by_id(found), by_id(works), ignore_attr = TRUE)
  expect_identical(log$pages, 1:2)
  expect_identical(attr(found, "requests"), 2L)
})

test_that(".rr_fetch() finds the works of a batch that is only answered when it is split", {
  skip_if_not_installed("httr2")
  works <- hundred_works()
  log <- new.env()
  # A request of more than thirty identifiers comes back empty.
  httr2::local_mocked_responses(openalex_mock(works, log, function(held, asked, page) {
    if (length(asked) > 30L) list(send = character(), count = 0L) else list(send = held, count = length(held))
  }))
  found <- .rr_fetch(works$id, key = "a-key-for-the-tests")
  expect_identical(by_id(found), by_id(works), ignore_attr = TRUE)
  expect_identical(nrow(attr(found, "not_found")), 0L)
  # One request of a hundred, two of fifty, four of twenty-five.
  expect_identical(lengths(strsplit(log$filters, "|", fixed = TRUE)), c(100L, 50L, 50L, 25L, 25L, 25L, 25L))
})

test_that(".rr_fetch() reports an identifier that never comes back, after asking for it alone", {
  skip_if_not_installed("httr2")
  works <- hundred_works()
  log <- new.env()
  httr2::local_mocked_responses(openalex_mock(subset(works, id != "W37"), log))
  found <- .rr_fetch(works$id, key = "a-key-for-the-tests")
  expect_identical(attr(found, "not_found"), data.frame(id = "W37", stringsAsFactors = FALSE))
  expect_setequal(found$id, setdiff(works$id, "W37"))
  # The rounds are bounded: a hundred, then W37 alone in each of the six smaller rounds.
  expect_identical(attr(found, "requests"), 7L)
  expect_identical(log$filters[-1L], rep("openalex:W37", 6L))
  # Through the entry point the identifier stays in the references and is counted as not found.
  papers <- data.frame(title = "One", year = 2020, references = "W36; W37; W38", stringsAsFactors = FALSE)
  expect_message(resolved <- reference_resolve(papers, key = "a-key-for-the-tests"), "2 of 3 cited works found.*1 not found")
  expect_identical(resolved$references, "K A, 1936, A journal; W37; M A, 1938, A journal")
  expect_identical(attr(resolved, "not_found")$id, "W37")
})

test_that("a request OpenAlex refuses is an error, never a part of the answers", {
  skip_if_not_installed("httr2")
  works <- hundred_works()
  # The first request is answered, the second is refused.
  calls <- new.env()
  calls$made <- 0L
  whole <- openalex_mock(works)
  httr2::local_mocked_responses(function(req) {
    calls$made <- calls$made + 1L
    if (calls$made == 1L) whole(req) else httr2::response(status_code = 500)
  })
  expect_error(.rr_fetch(c(works$id, paste0("W", 101:150)), key = "a-key-for-the-tests"), class = "httr2_http_500")
  papers <- data.frame(title = "One", year = 2020, references = paste(c(works$id, "W101"), collapse = "; "), stringsAsFactors = FALSE)
  calls$made <- 0L
  expect_error(quietly(reference_resolve(papers, key = "a-key-for-the-tests")), class = "httr2_http_500")
})

test_that("a work found with no author, year or source keeps its identifier and is counted apart", {
  skip_if_not_installed("httr2")
  bare <- rbind(cited_works(), data.frame(id = c("W4", "W5"), doi = c(NA, "https://doi.org/10.5/only-a-doi"), year = NA, author = NA,
                                          source = NA, volume = c(NA, "3"), page = NA, stringsAsFactors = FALSE))
  expect_true(all(is.na(.rr_written(bare)[c("W4", "W5")])))
  expect_false(anyNA(.rr_written(bare)[c("W1", "W2", "W3")]))
  httr2::local_mocked_responses(openalex_mock(bare))
  papers <- data.frame(title = "One", year = 2020, references = "W4; W2; W5", stringsAsFactors = FALSE)
  expect_message(resolved <- reference_resolve(papers, key = "a-key-for-the-tests"),
                 "1 of 3 cited works found.*2 found without a usable description")
  # Not an empty reference: the identifier, where it was.
  expect_identical(resolved$references, "W4; Papert S, 1980; W5")
  expect_setequal(attr(resolved, "not_described")$id, c("W4", "W5"))
  expect_identical(nrow(attr(resolved, "not_found")), 0L)
})

test_that("a DOI is written whole: its ';' and ',' as their codes, nothing left out", {
  wiley <- data.frame(id = c("W1", "W2"), doi = c("https://doi.org/10.1234/a;b", "https://doi.org/10.1002/(SICI)1097-4571(199706)48:6<564::AID-ASI8>3.0.CO;2-S,x"),
                      year = "2000", author = "Pat Lee", source = "Journal", volume = "1", page = "1", stringsAsFactors = FALSE)
  written <- .rr_written(wiley)
  expect_identical(written[["W1"]], "Lee P, 2000, Journal, V1, P1, DOI 10.1234/a%3Bb")
  # The DOI is one piece of the reference, and reading the codes back gives the DOI as OpenAlex wrote it.
  token <- sub("^.*DOI ", "", written)
  expect_false(any(grepl("[;, ]", token)))
  expect_identical(unname(utils::URLdecode(token[1L])), "10.1234/a;b")
  expect_identical(unname(utils::URLdecode(token[2L])), "10.1002/(SICI)1097-4571(199706)48:6<564::AID-ASI8>3.0.CO;2-S,x")
  # The reference is still one reference of a list parted by ";".
  expect_identical(lengths(strsplit(written, ";", fixed = TRUE)), c(W1 = 1L, W2 = 1L))
})

test_that("a sign that parts references is not written into a reference", {
  expect_identical(unname(.rr_written(cited_works())[["W3"]]), "A source  with  signs, DOI 10.1/x")
  expect_false(any(grepl(";", .rr_written(cited_works()), fixed = TRUE)))
})

test_that("reference_resolve() refuses bad input by class", {
  skip_if_not_installed("httr2")
  # Nothing is asked of OpenAlex, and no stored key is looked for, before the input is refused.
  httr2::local_mocked_responses(function(req) stop("a request was made"))
  expect_error(reference_resolve(openalex_papers()["title"], key = "a-key-for-the-tests"), class = "scientometrics_bad_input")
  expect_error(reference_resolve(transform(openalex_papers(), references = "Smith J, 2010, A journal"), key = "a-key-for-the-tests"),
               class = "scientometrics_bad_input")
  expect_error(reference_resolve(openalex_papers(), key = 3), class = "scientometrics_bad_input")
  expect_error(reference_resolve(openalex_papers(), key = c("a", "b")), class = "scientometrics_bad_input")
})

test_that("computational_thinking is a bibliography every subject runs on", {
  skip_on_cran()
  expect_s3_class(computational_thinking, "data.frame")
  expect_identical(nrow(computational_thinking), 760L)
  expect_true(all(c("title", "year", "authors", "author_ids", "country", "corresponding_country", "keywords", "references",
                    "references_raw", "cited_by_count", "doi") %in% names(computational_thinking)))
  expect_setequal(unique(computational_thinking$type), c("article", "conference-paper", "review"))
  expect_false(anyDuplicated(computational_thinking$source_id) > 0L)
  expect_true(all(computational_thinking$year >= 2007 & computational_thinking$year <= 2026))
  # The references are written out: those of a paper are as many as its identifiers.
  both <- !is.na(computational_thinking$references)
  expect_identical(lengths(strsplit(computational_thinking$references[both], ";", fixed = TRUE)),
                   lengths(strsplit(computational_thinking$references_raw[both], ";", fixed = TRUE)))
  ran <- function(subject) suppressWarnings(quietly(subject(computational_thinking)))
  expect_s3_class(ran(field), "scientometrics_bundle")
  expect_s3_class(ran(authors), "scientometrics_bundle")
  expect_s3_class(ran(sources), "scientometrics_bundle")
  expect_s3_class(ran(countries), "scientometrics_bundle")
  expect_s3_class(ran(references), "scientometrics_bundle")
  expect_s3_class(ran(citations), "scientometrics_bundle")
  # The work the field cites most is Wing (2006).
  most <- get_results(suppressWarnings(quietly(references(computational_thinking, analysis = "ranking", n = 1))))
  expect_match(most$reference, "^Wing JM, 2006")
})

test_that("a DOI written with the codes of ';' and ',' is read back as the DOI", {
  parsed <- .rf_parse("Lee P, 2000, Journal, V1, P1, DOI 10.1234/a%3Bb%2Cc")
  expect_identical(parsed$doi, "10.1234/A;B,C")
  expect_identical(.ct_doi("10.1234/a%3bb"), "10.1234/A;B")
  expect_identical(.ct_doi("10.1234/plain"), "10.1234/PLAIN")
})

test_that("a cited author is written without the marks of direction of OpenAlex", {
  # The marks are built from their code points: R does not read them written in a string.
  marked <- paste0("Marcos Rom\u00e1n-Gonz\u00e1lez", intToUtf8(0x202C), " ", intToUtf8(0x202A))
  found <- data.frame(id = "W1", doi = NA_character_, year = "2016", author = marked,
                      source = "Computers in Human Behavior", volume = NA_character_, page = NA_character_,
                      stringsAsFactors = FALSE)
  written <- .rr_written(found)
  expect_false(grepl(.oa_marks, written, perl = TRUE))
  expect_match(written, "^Rom\u00e1n-Gonz\u00e1lez M, 2016")
})

test_that("reference_resolve() of the table of references is the table of the resolved papers", {
  skip_if_not_installed("httr2")
  httr2::local_mocked_responses(openalex_mock(cited_works()))
  papers <- cbind(id = c("a", "b", "c"), openalex_papers())
  table <- quietly(reference_extract(papers, identity = "text", id = "id"))
  resolved <- quietly(reference_resolve(table, key = "a-key-for-the-tests"))
  of_papers <- quietly(reference_extract(quietly(reference_resolve(papers, key = "a-key-for-the-tests")), identity = "text", id = "id"))
  expect_equal(resolved, of_papers, ignore_attr = TRUE)
  expect_identical(attr(resolved, "not_found")$id, "W9")
  expect_identical(get_results(resolved)$reference,
                   c("Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215", "Papert S, 1980",
                     "Wing JM, 2006, Communications of the ACM, V49, P33, DOI 10.1145/1118178.1118215", "W9"))
  expect_message(reference_resolve(table, key = "a-key-for-the-tests"), "2 of 3 cited works found")
  expect_error(reference_resolve(table, key = 1), class = "scientometrics_bad_input")
})

test_that("reference_resolve() counts its batches only when asked, and resolves the same either way", {
  skip_if_not_installed("httr2")
  httr2::local_mocked_responses(openalex_mock(cited_works()))
  local_mocked_bindings(key_get = function(...) NULL)
  progress_of <- \(verbose) {
    said <- character()
    value <- withCallingHandlers(reference_resolve(openalex_papers(), verbose = verbose),
                                 scientometrics_progress = \(m) {
                                   said <<- c(said, conditionMessage(m))
                                   invokeRestart("muffleMessage")
                                 }, message = \(m) invokeRestart("muffleMessage"))
    list(value = value, said = said)
  }
  quiet <- progress_of(FALSE)
  loud <- progress_of(TRUE)
  expect_identical(loud$value, quiet$value)
  expect_length(quiet$said, 0L)
  expect_match(loud$said[length(loud$said)], "^reference_resolve: done in [0-9.]+ s\n$")
  expect_error(reference_resolve(openalex_papers(), verbose = "yes"), class = "scientometrics_bad_input")
})
