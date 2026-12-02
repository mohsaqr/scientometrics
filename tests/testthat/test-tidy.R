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

# ---- added: as_tidy(), as_bibliometrix(), to_long(), to_wide(), filter_years() ------------------

test_that("as_tidy() renames by the table, joins list-columns and numbers the rows, by hand", {
  data <- data.frame(PY = c(2021, 2020), AU_ORIGINAL = c("X", "Y"), year = c(1, 2))
  data$DE <- list(c("b", NA, "a"), character(0))
  papers <- as_tidy(data)
  # PY is `year`; the column already called year is the second `year`, so it is `year.1`.
  expect_identical(names(papers), c("id", "year", "authors_original", "year.1", "keywords"))
  expect_identical(papers$id, c("P00001", "P00002"))
  # A list-column is joined with "; ", its missing values dropped; an empty cell is NA.
  expect_identical(papers$keywords, c("b; a", NA))
  # The id is wide enough for every row: 100,000 rows give six digits.
  expect_identical(as_tidy(data.frame(x = seq_len(100000)))$id[100000], "P100000")
})

test_that("as_tidy() keeps every paper's values with its paper whatever the order of the rows", {
  forward <- as_tidy(M)
  backward <- as_tidy(M[3:1, ])
  # The ids follow the rows; the values of each paper do not change.
  expect_identical(backward$id, c("P00001", "P00002", "P00003"))
  expect_identical(backward[setdiff(names(backward), "id")],
                   `rownames<-`(forward[3:1, setdiff(names(forward), "id")], NULL))
  expect_error(as_tidy(data.frame(id = c("a", NA), year = 1:2)), class = "scientometrics_bad_input")
})

test_that("as_bibliometrix() writes the fields in capitals with \";\" and goes back to the same paper", {
  papers <- as_tidy(data.frame(authors = c("Saqr M; Lopez-Pernas S", "Tedre M"), keywords = c("learning analytics; MOOCs", NA),
                               year = c(2023, 2024), stringsAsFactors = FALSE))
  back <- as_bibliometrix(papers)
  expect_identical(back$AU, c("SAQR M;LOPEZ-PERNAS S", "TEDRE M"))
  expect_identical(back$DE, c("LEARNING ANALYTICS;MOOCS", NA))
  # No label in the data: `SR` is the id, and the row names are `SR`.
  expect_identical(back$SR, c("P00001", "P00002"))
  expect_identical(rownames(back), c("P00001", "P00002"))
  # There and back again: the same papers, in bibliometrix's capitals.
  again <- as_tidy(back)
  expect_identical(again$id, papers$id)
  expect_identical(again$year, papers$year)
  expect_identical(as_bibliometrix(again)$AU, back$AU)
  expect_error(as_bibliometrix(data.frame()), class = "scientometrics_bad_input")
  expect_error(as_bibliometrix(list(AU = "A")), class = "scientometrics_bad_input")
})

test_that("to_long() drops empty pieces and numbers the values that remain, by hand", {
  papers <- as_tidy(data.frame(authors = c("A; ;B", NA, " C "), year = 1:3, stringsAsFactors = FALSE))
  expect_identical(to_long(papers, what = "authors"),
                   data.frame(id = c("P00001", "P00001", "P00003"), author = c("A", "B", "C"), position = c(1L, 2L, 1L)))
  # Another separator.
  piped <- as_tidy(data.frame(keywords = "x|y|z", year = 1, stringsAsFactors = FALSE))
  expect_identical(to_long(piped, what = "keywords", sep = "|")$keyword, c("x", "y", "z"))
})

test_that("to_long() gives one row per value, and to_wide() of it changes nothing more", {
  papers <- as_tidy(M)
  long <- to_long(papers, what = "authors")
  pieces <- strsplit(papers$authors, ";", fixed = TRUE)
  expect_equal(nrow(long), sum(lengths(pieces)))
  wide <- to_wide(papers, long, what = "authors")
  expect_identical(to_wide(wide, to_long(wide, what = "authors"), what = "authors"), wide)
  # The order of the rows of `long` does not matter: `position` orders the values.
  expect_identical(to_wide(papers, long[rev(seq_len(nrow(long))), ], what = "authors"), wide)
  # `position` decides the order within a paper.
  swapped <- data.frame(id = c("P00001", "P00001"), author = c("X", "Y"), position = c(2L, 1L))
  expect_identical(to_wide(papers, swapped, what = "authors")$authors, c("Y; X", NA, NA))
  expect_error(to_wide(papers, "not a table", what = "authors"), class = "scientometrics_bad_input")
  expect_error(to_long(papers, what = "authors", sep = NA_character_), class = "scientometrics_bad_input")
})

test_that("filter_years() reads years written as text, and leaves out a year in both lists", {
  papers <- as_tidy(data.frame(journal = c("A", "B", "C"), year = c("2024", "2025", NA), stringsAsFactors = FALSE))
  expect_identical(suppressMessages(filter_years(papers, include = 2024))$journal, "A")
  expect_identical(suppressMessages(filter_years(papers, include = 2024:2025, exclude = 2025))$journal, "A")
  expect_message(filter_years(papers, exclude = 2025), "2 of 3 papers kept \\(66.7%\\), 2024-2024; left out: 2025 \\(1\\)")
  expect_error(filter_years(papers, include = 2024.5), class = "scientometrics_bad_input")
  expect_error(filter_years(papers, exclude = NA_real_), class = "scientometrics_bad_input")
})

test_that("filter_years(): the papers of `include = y` and of `exclude = y` are all the papers, once", {
  papers <- as_tidy(data.frame(journal = c("A", "B", "A", "A", "C"), year = c(2024, 2025, 2026, NA, 2024)))
  kept <- suppressMessages(filter_years(papers, include = 2024:2025))
  left <- suppressMessages(filter_years(papers, exclude = 2024:2025))
  expect_identical(sort(c(kept$id, left$id)), papers$id)
  # The ids are those of the data, not new ones.
  expect_identical(kept$id, c("P00001", "P00002", "P00005"))
})
