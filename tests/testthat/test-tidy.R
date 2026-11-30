M <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "TEDRE M", "SAQR M"),
  DE = c("LEARNING ANALYTICS;MOOCS", "COMPUTING EDUCATION", NA),
  PY = c(2023, 2024, 2024), SO = c("JOURNAL A", "JOURNAL B", "JOURNAL A"), TC = c(41, 3, 0),
  AU1_CO = c("FINLAND", "FINLAND", "SPAIN"), SR = c("SAQR M, 2023, J A", "TEDRE M, 2024, J B", "SAQR M, 2024, J A"),
  UNKNOWN = c("x", "y", "z"), stringsAsFactors = FALSE
)

test_that("as_tidy() gives plain names, an id of our own and no list-columns", {
  papers <- as_tidy(M)
  expect_identical(names(papers), c("id", "authors", "keywords", "year", "journal", "cited_by_count",
                                    "corresponding_country", "label", "UNKNOWN"))
  expect_identical(papers$id, c("P00001", "P00002", "P00003"))
  expect_identical(papers$authors, M$AU)
  expect_false(any(vapply(papers, is.list, logical(1))))
  # A second pass changes nothing, and an id already there is kept.
  expect_identical(as_tidy(papers), papers)
  listed <- data.frame(year = c(2020, 2021))
  listed$authors <- list(c("Saqr M", "Tedre M"), character(0))
  expect_identical(as_tidy(listed)$authors, c("Saqr M; Tedre M", NA))
})

test_that("as_tidy() refuses bad input and a repeated id by class", {
  expect_error(as_tidy(1), class = "scientometrics_bad_input")
  expect_error(as_tidy(M[0, ]), class = "scientometrics_bad_input")
  expect_error(as_tidy(data.frame(id = c("a", "a"), year = 1:2)), class = "scientometrics_bad_input")
})

test_that("the column names translate both ways, suffixes included", {
  expect_identical(.bb_tidy_names(c("AU", "AU_ORIGINAL", "AU_ID", "AU_UN_ID", "DE_ORIGINAL", "check_authors", "XX")),
                   c("authors", "authors_original", "authors_id", "institutions_id", "keywords_original",
                     "check_authors", "XX"))
  expect_identical(.bb_tag_names(c("keywords", "keywords_plus", "DE", "mine")), c("DE", "ID", "DE", "mine"))
})

test_that("every verb gives the same result on tidy and on bibliometrix data", {
  papers <- as_tidy(M)
  same <- \(verb, ...) expect_equal(as.data.frame(verb(papers, ...)), as.data.frame(verb(M, ...)))
  same(frequencies, what = "authors")
  same(frequencies, what = "keywords")
  same(frequencies, what = "countries")
  same(frequencies, what = "sources", every = 1)
  same(trends, what = "sources")
  same(cited)
  same(hindex)
  same(thresholds, what = "authors")
  same(concentration, what = "sources")
  # Spaces after the separator do not change a count.
  spaced <- papers
  spaced$authors <- gsub(";", "; ", spaced$authors, fixed = TRUE)
  expect_equal(as.data.frame(frequencies(spaced, what = "authors")), as.data.frame(frequencies(M, what = "authors")))
  # A tidy column name works as `column`.
  expect_equal(as.data.frame(frequencies(papers, what = "keywords", column = "keywords"))$papers,
               as.data.frame(frequencies(M, what = "keywords"))$papers)
})

test_that("as_bibliometrix() is the way back", {
  back <- as_bibliometrix(as_tidy(M))
  expect_s3_class(back, "bibliometrixDB")
  expect_identical(back$AU, M$AU)
  expect_identical(back$DE, M$DE)
  expect_identical(back$PY, M$PY)
  expect_identical(rownames(back), M$SR)
  lower <- as_tidy(M)
  lower$authors <- c("Saqr M; Lopez-Pernas S", "Tedre M", "Saqr M")
  expect_identical(as_bibliometrix(lower)$AU, M$AU)
})

test_that("to_long() gives one row per value and to_wide() puts it back", {
  papers <- as_tidy(M)
  long <- to_long(papers, what = "authors")
  # Hand-written: four author rows, in the order of each paper's list.
  expect_identical(long, data.frame(id = c("P00001", "P00001", "P00002", "P00003"),
                                    author = c("SAQR M", "LOPEZ-PERNAS S", "TEDRE M", "SAQR M"),
                                    position = c(1L, 2L, 1L, 1L)))
  keywords <- to_long(papers, what = "keywords")
  expect_identical(keywords$id, c("P00001", "P00001", "P00002"))
  expect_identical(names(keywords), c("id", "keyword", "position"))
  wide <- to_wide(papers, long, what = "authors")
  expect_identical(wide$authors, c("SAQR M; LOPEZ-PERNAS S", "TEDRE M", "SAQR M"))
  # An edit in the long form reaches the bibliography; a paper without rows gets NA.
  long$author[long$author == "TEDRE M"] <- "TEDRE MATTI"
  expect_identical(to_wide(papers, long[long$id != "P00003", ], what = "authors")$authors,
                   c("SAQR M; LOPEZ-PERNAS S", "TEDRE MATTI", NA))
  expect_identical(to_long(M, what = "authors"), to_long(papers, what = "authors"))
})

test_that("the long form refuses bad input by class", {
  papers <- as_tidy(M)
  expect_error(to_long(papers, what = "references"), class = "scientometrics_bad_input")
  expect_error(to_wide(papers, data.frame(id = "P00001")), class = "scientometrics_bad_input")
  expect_error(to_wide(papers, data.frame(id = "P99999", author = "X")), class = "scientometrics_bad_input")
  expect_error(to_long(papers, sep = c(";", ",")), class = "scientometrics_bad_input")
})

test_that("a cleaner takes tidy data and returns tidy data", {
  papers <- as_tidy(data.frame(DE = c("Learning Analytics;MOOCs", "learning analytics", "MOOCS"),
                                 PY = c(2020, 2021, 2022), stringsAsFactors = FALSE))
  cleaned <- suppressMessages(clean_keywords(papers, columns = "keywords"))
  expect_identical(class(cleaned), "data.frame")
  expect_identical(cleaned$id, papers$id)
  expect_true(all(c("keywords", "keywords_original") %in% names(cleaned)))
  expect_length(intersect(names(cleaned), .bb_tags), 0L)
  # The same cleaning as the core does on bibliometrix columns.
  core <- suppressMessages(.keywords_clean(data.frame(DE = papers$keywords, PY = papers$year), columns = "DE"))
  expect_identical(cleaned$keywords, core$DE)
  # An argument left out stays left out: the cleaner's own check speaks.
  expect_error(clean_authors(papers, include = "ids"), class = "scientometrics_bad_input")
})


test_that("a cleaner reads its arguments where the user wrote them", {
  papers <- as_tidy(data.frame(DE = c("Learning Analytics;MOOCs", "learning analytics"), ID = c("A;B", "a"),
                                 PY = c(2020, 2021), stringsAsFactors = FALSE))
  # A variable of the caller that is named like an argument, and one that is not.
  inside <- function(data) {
    columns <- "keywords_plus"
    mine <- "keywords"
    list(plus = suppressMessages(clean_keywords(data, columns = columns)),
         own = suppressMessages(clean_keywords(data, columns = mine)))
  }
  both <- inside(papers)
  expect_true("keywords_plus_original" %in% names(both$plus))
  expect_false("keywords_original" %in% names(both$plus))
  expect_true("keywords_original" %in% names(both$own))
})

test_that("the comparison key of no keyword at all is no key", {
  expect_identical(.kw_key(character()), character())
})
