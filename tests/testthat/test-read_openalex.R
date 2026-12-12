# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

quietly <- suppressMessages

# One authorship as the OpenAlex API writes it; `name = NULL` is an author OpenAlex gives no name.
authorship <- function(id, name, country, corresponding = FALSE) {
  list(author = c(list(id = paste0("https://openalex.org/", id)), if (!is.null(name)) list(display_name = name)),
       countries = as.list(country), is_corresponding = corresponding)
}
work <- function(id, year, authorships) {
  list(id = paste0("https://openalex.org/", id), title = paste("Title of", id), publication_year = year, authorships = authorships)
}
# The works written to a file of JSON and read.
read_works <- function(works) {
  file <- tempfile(fileext = ".json")
  on.exit(unlink(file), add = TRUE)
  writeLines(jsonlite::toJSON(works, auto_unbox = TRUE, null = "null"), file, useBytes = TRUE)
  data_read(file, format = "openalex_json")
}
# The entries of a cell, the empty ones counted, the last one too.
entries <- function(cell) lengths(strsplit(paste0(cell, ";"), ";", fixed = TRUE))
unnamed_works <- function() {
  list(
    # The corresponding author, in Finland, has no name: the second of two.
    work("W1", 2020, list(authorship("A1", "One Able", "US"), authorship("A2", NULL, "FI", corresponding = TRUE))),
    # The author with no name is in the middle; the corresponding author is the third.
    work("W2", 2021, list(authorship("A1", "One Able", "US"), authorship("A3", NULL, "SE"),
                          authorship("A4", "Four Dahl", "NO", corresponding = TRUE))),
    # No author is flagged: the country is that of the first author who has one.
    work("W3", 2022, list(authorship("A5", "Five Elm", "CL"), authorship("A4", "Four Dahl", "NO"))))
}

test_that("the corresponding country is that of the flagged author, named or not", {
  skip_if_not_installed("jsonlite")
  expect_message(papers <- read_works(unnamed_works()),
                 "of the author flagged as corresponding in 2 papers, of the first author with a country in 1")
  country_of <- function(work_id) subset(papers, source_id == paste0("https://openalex.org/", work_id))$corresponding_country
  # It was "United States", the country of the first author who has a name.
  expect_identical(country_of("W1"), "Finland")
  expect_identical(country_of("W2"), "Norway")
  expect_identical(country_of("W3"), "Chile")
  # A flagged author with no name has no name to give.
  named <- function(work_id) subset(papers, source_id == paste0("https://openalex.org/", work_id))$corresponding_authors
  expect_true(is.na(named("W1")))
  expect_identical(named("W2"), "Four Dahl")
  # The order of the works in the file does not change what is read of each.
  reversed <- quietly(read_works(rev(unnamed_works())))
  columns <- c("source_id", "authors", "author_ids", "country", "corresponding_country", "corresponding_authors")
  expect_equal(reversed[order(reversed$source_id), columns], papers[order(papers$source_id), columns], ignore_attr = TRUE)
})

test_that("an author with no name keeps the place, so names, identifiers and countries line up", {
  skip_if_not_installed("jsonlite")
  papers <- quietly(read_works(unnamed_works()))
  expect_identical(entries(papers$authors), entries(papers$author_ids))
  expect_identical(entries(papers$authors), entries(papers$country))
  expect_identical(entries(papers$authors_raw), entries(papers$author_ids))
  one <- subset(papers, source_id == "https://openalex.org/W2")
  # The second of three is empty: the third name is still beside the third identifier and country.
  expect_identical(trimws(strsplit(one$authors, ";", fixed = TRUE)[[1L]]), c("One Able", "", "Four Dahl"))
  expect_identical(trimws(strsplit(one$country, ";", fixed = TRUE)[[1L]]), c("United States", "Sweden", "Norway"))
  # The papers are read by author_mobility(): none is left out as not lining up.
  read <- .mo_authorships(.bb_check(papers), "AU_CO", ";")
  expect_identical(attr(read, "left_out"), 0L)
  expect_identical(sort(unique(subset(read, name == "Four Dahl")$place)), "Norway")
  expect_false(any(read$place[read$name == "One Able"] != "United States"))
})

test_that("the CSV of OpenAlex reads a flag beside an author with no name as that author's", {
  file <- tempfile(fileext = ".csv")
  on.exit(unlink(file), add = TRUE)
  utils::write.csv(data.frame(
    id = c("https://openalex.org/W1", "https://openalex.org/W2"), display_name = c("First title", "Second title"),
    publication_year = c(2020, 2021),
    authorships.author.display_name = c("One Able|", "One Able||Four Dahl"),
    authorships.author.id = c("A1|A2", "A1|A3|A4"),
    authorships.countries = c("US|FI", "US|SE|NO"),
    authorships.is_corresponding = c("false|true", "false|false|true"), check.names = FALSE), file, row.names = FALSE)
  papers <- quietly(data_read(file, format = "openalex_csv"))
  flagged <- function(work_id) subset(papers, source_id == paste0("https://openalex.org/", work_id))$corresponding_authors
  # The flagged author of W1 has no name: no name is given, and it is not the first author's.
  expect_true(is.na(flagged("W1")))
  expect_identical(flagged("W2"), "Four Dahl")
  expect_identical(entries(papers$authors), entries(papers$author_ids))
  expect_identical(entries(papers$authors), entries(papers$country))
  expect_identical(.oa_flagged(c("One; ", "One; Two", "One"), c("false; true", "true; true", "true; false")),
                   c(NA, "One; Two", NA))
})

test_that("the marks of Unicode that are not seen are left out of the names", {
  skip_if_not_installed("jsonlite")
  # "Pat", LEFT-TO-RIGHT EMBEDDING, " Lee", POP DIRECTIONAL FORMATTING: written by number, so that this file holds no mark.
  marked <- intToUtf8(c(80, 97, 116, 8234, 32, 76, 101, 101, 8236))
  cleaned <- .oa_authors(marked)
  expect_identical(cleaned$authors, "Pat Lee")
  expect_match(cleaned$note, "^1 author names")
  # Every mark: of direction (U+200E, U+200F, U+202A to U+202E, U+2066 to U+2069) and of no width (U+200B to U+200D, U+FEFF).
  marks <- c(8203:8207, 8234:8238, 8294:8297, 65279)
  each <- vapply(marks, function(mark) .oa_unmarked(intToUtf8(c(65, mark, 66))), character(1))
  expect_identical(each, rep("AB", length(marks)))
  # Letters with accents, other signs and a name without marks stay as they are; a missing name stays missing.
  accented <- intToUtf8(c(74, 111, 115, 233, 32, 8211, 32, 21335))
  expect_identical(.oa_unmarked(c("Plain Name", accented, NA)), c("Plain Name", accented, NA))
  expect_identical(.oa_unmarked(character()), character())
  # Through the reader: `authors` has no mark, `authors_raw` is as exported, and the other names are cleaned too.
  papers <- quietly(read_works(list(
    c(work("W1", 2020, list(authorship("A1", marked, "US", corresponding = TRUE), authorship("A2", "Two Birch", "FI"))),
      list(primary_location = list(source = list(display_name = intToUtf8(c(8207, 74, 111, 117, 114, 110, 97, 108)))))))))
  expect_identical(papers$authors, "Pat Lee; Two Birch")
  expect_identical(papers$corresponding_authors, "Pat Lee")
  expect_identical(papers$journal, "Journal")
  expect_true(all(c(8234L, 8236L) %in% utf8ToInt(papers$authors_raw)))
})

test_that("the analyses of authors run on data with an author who has no name", {
  skip_if_not_installed("jsonlite")
  papers <- quietly(read_works(unnamed_works()))
  # The author with no name is no entry of a ranking: three named authors.
  ranked <- get_results(quietly(author_descriptives(papers)))
  expect_setequal(ranked$name, c("One Able", "Four Dahl", "Five Elm"))
})

# ---- the CSV of the works page of openalex.org (2026) ---------------------------------

web_csv <- function() {
  file <- tempfile(fileext = ".csv")
  writeLines(c(
    "﻿Title,Author,Year,Citation count,Keyword,Source,Author IDs,Institution,Country,Cites,DOI,Abstract,Type,Work ID",
    "\"Gender, care and work\",Anna Berg|Olof Lind,2015,12,gender equality|care,Acta Sociologica,A1|A2,Uppsala University|,SE|,W9|W8,https://doi.org/10.1/abc,Care is shared.,article,W1",
    "Fathers on leave,Kari Holm,2020,3,parental leave,,A3,University of Oslo,NO,,,,book-chapter,W2"),
    file, useBytes = TRUE)
  file
}

test_that("the CSV of the works page is told apart and read, one value per author kept in place", {
  file <- web_csv()
  expect_identical(.rd_detect(file), "openalex_csv")
  papers <- suppressMessages(data_read(file))
  expect_identical(nrow(papers), 2L)
  expect_identical(papers$authors, c("Anna Berg; Olof Lind", "Kari Holm"))
  expect_identical(papers$title, c("Gender, care and work", "Fathers on leave"))
  expect_equal(papers$year, c(2015, 2020))
  expect_equal(papers$cited_by_count, c(12, 3))
  expect_identical(papers$keywords, c("gender equality; care", "parental leave"))
  expect_identical(papers$journal, c("Acta Sociologica", NA))
  expect_identical(papers$doi, c("10.1/abc", NA))
  # The second author has no institution and no country: the place is kept, empty.
  expect_identical(papers$country, c("Sweden; ", "Norway"))
  expect_identical(papers$references, c("W9; W8", NA))
  # Invariant: the order of the rows changes nothing but the order.
  lines <- readLines(file)
  flipped <- tempfile(fileext = ".csv")
  writeLines(lines[c(1L, 3L, 2L)], flipped, useBytes = TRUE)
  expect_identical(suppressMessages(data_read(flipped))$authors, rev(papers$authors))
})

test_that("the bundled works on gender equality hold what their help says", {
  papers <- gendernordics
  expect_identical(nrow(papers), 3410L)
  # Only the columns the analyses of gender read, as the help lists them.
  expect_identical(names(papers), c("id", "source_id", "title", "year", "journal", "type", "authors", "country",
                                    "keywords", "cited_by_count"))
  expect_false(anyNA(papers$authors))
  expect_identical(anyDuplicated(papers$source_id), 0L)
  nordic <- c("Denmark", "Finland", "Iceland", "Norway", "Sweden")
  in_nordic <- vapply(strsplit(ifelse(is.na(papers$country), "", papers$country), ";"),
                      \(countries) any(trimws(countries) %in% nordic), logical(1))
  expect_true(all(in_nordic))
})
