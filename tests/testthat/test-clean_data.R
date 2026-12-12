# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Four records, counted by hand: record 3 is record 1 again (the same id of the source); "MARIA SILVA" and "learning  analytics"
# differ from the others only in how they are typed.
dirty_papers <- function() {
  data_tidy(data.frame(
    authors = c("Maria Silva; John Smith", "MARIA SILVA", "Maria Silva; John Smith", "Anna Berg"),
    keywords = c("Learning analytics; MOOC", "learning  analytics", "Learning analytics; MOOC", NA),
    title = c("A study", "Another study", "A study", "Third"), year = c(2020, 2021, 2020, 2022),
    doi = c("10.1/a", "10.1/b", "10.1/a", NA), source_id = c("2-s2.0-1", "2-s2.0-2", "2-s2.0-1", "2-s2.0-4"),
    addresses = c("Univ of Oslo, Oslo, Norway; Univ of Lund, Lund, Sweden", "Univ of Oslo, Oslo, Norway",
                  "Univ of Oslo, Oslo, Norway; Univ of Lund, Lund, Sweden", NA), stringsAsFactors = FALSE))
}
hushed <- function(expr) suppressMessages(expr)

test_that("data_clean() runs the safe steps in order and says what each did", {
  said <- testthat::capture_messages(cleaned <- data_clean(dirty_papers()))
  # The repeated record goes; the three others stay, in their order.
  expect_identical(cleaned$id, c("P00001", "P00002", "P00004"))
  # One name for the two ways it was typed, one keyword for the two ways it was typed.
  expect_identical(cleaned$authors, c("Maria Silva; John Smith", "Maria Silva", "Anna Berg"))
  expect_identical(cleaned$keywords[1:2], c("LEARNING ANALYTICS; MOOC", "LEARNING ANALYTICS"))
  expect_true(is.na(cleaned$keywords[3]))
  # A country for each author where an address states one, and the institutions read from the addresses.
  expect_identical(cleaned$country, c("Norway; Sweden", "Norway", NA))
  expect_true(all(c("institutions", "corresponding_country", "authors_original", "keywords_original") %in% names(cleaned)))
  expect_identical(cleaned$authors_original[2], "MARIA SILVA")
  # One message for all the steps, a line for what each did.
  expect_equal(sum(grepl("^data_clean: ", said)), 1L)
  expect_match(said, "^data_clean: 3 papers\n  duplicates removed: 1 \\(25.0%\\)\n  countries found in 2 \\(66.7%\\)\n  author names unified in 1 \\(33.3%\\)\n  keywords unified in 2 \\(66.7%\\)\n  institutions found in 2 \\(66.7%\\)", all = FALSE)
})

test_that("the report has one row for each step, run or not", {
  report <- hushed(data_clean(dirty_papers(), output = "report"))
  expect_named(report, c("step", "run", "papers_before", "papers_after", "changed", "unit", "seconds", "said"))
  expect_identical(report$step, c("duplicates", "countries", "authors", "keywords", "institutions", "references"))
  expect_identical(report$run, c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE))
  # One record removed, then three papers through every later step; two papers with a country, one name and two keywords rewritten.
  expect_equal(report$papers_before, c(4, 3, 3, 3, 3, 3))
  expect_equal(report$changed[1:4], c(1, 2, 1, 2))
  expect_identical(report$said[6], "switched off")
  # Each step feeds the next: the papers a step leaves are those the next one takes.
  expect_equal(report$papers_after[-nrow(report)], report$papers_before[-1])
})

test_that("a step switched off or without its column is left out, and the others run", {
  skip_on_cran()
  kept <- hushed(data_clean(dirty_papers(), duplicates = FALSE, institutions = FALSE))
  expect_equal(nrow(kept), 4L)
  expect_false("institutions" %in% names(kept))
  expect_true("country" %in% names(kept))
  bare <- dirty_papers()[c("id", "authors", "title", "year")]
  expect_message(cleaned <- data_clean(bare), "countries: left out: the data has no `addresses`")
  # With no id of the source, no DOI and no abstract, no pass can run: nothing is removed on a likeness of titles.
  expect_equal(nrow(cleaned), 4L)
  expect_match(hushed(data_clean(bare, output = "report"))$said[1], "no pass could run")
  expect_identical(hushed(data_clean(bare, output = "report"))$run, c(TRUE, FALSE, TRUE, FALSE, FALSE, FALSE))
  # Two papers with one title, year and author, but two ids, both stay.
  parts <- data_tidy(data.frame(authors = "Lewis M. Terman", title = "The sleep of school children", year = 1913,
                              source_id = c("2-s2.0-a", "2-s2.0-b"), stringsAsFactors = FALSE))
  expect_equal(nrow(hushed(data_clean(parts))), 2L)
  # With every step off the data comes back as it went in.
  expect_identical(hushed(data_clean(dirty_papers(), duplicates = FALSE, countries = FALSE, authors = FALSE, keywords = FALSE,
                                     institutions = FALSE)), dirty_papers())
  # Cleaning what is clean changes nothing more.
  once <- hushed(data_clean(dirty_papers()))
  twice <- hushed(data_clean(once))
  expect_identical(twice[c("id", "authors", "keywords", "country")], once[c("id", "authors", "keywords", "country")])
  expect_error(data_clean(dirty_papers(), authors = NA), class = "scientometrics_bad_input")
  expect_error(data_clean(dirty_papers(), keywords = "yes"), class = "scientometrics_bad_input")
  expect_error(data_clean(dirty_papers(), output = "both"))
})

test_that("the repeated records go in three passes: the id of the source, the DOI, the abstract", {
  words <- paste(rep("alpha beta gamma delta epsilon", 12), collapse = " ")
  papers <- data_tidy(data.frame(
    title = c("One", "One", "Two", "Two", "Three", "Three", "Four", "Four"),
    year = 2020, authors = c("A One", "A One", "B Two", "B Two", "C Three", "C Three", "D Four", "D Four"),
    # 1-2 one id of the source; 3-4 one DOI under two ids; 5-6 two ids and two DOIs but one abstract;
    # 7-8 one title, year and author, two ids, two DOIs, two abstracts: two parts of a paper.
    source_id = c("s1", "s1", "s3", "s4", "s5", "s6", "s7", "s8"),
    doi = c("10.1/a", "10.1/a", "10.1/b", "10.1/b", "10.1/c", "10.1/d", "10.1/e", "10.1/f"),
    abstract = c("first", "first", "second", "second", words, words, paste(words, "part one"), paste("part two", words)),
    stringsAsFactors = FALSE))
  said <- testthat::capture_messages(cleaned <- data_clean(papers, countries = FALSE, authors = FALSE, keywords = FALSE,
                                                           institutions = FALSE))
  expect_identical(cleaned$title, c("One", "Two", "Three", "Four", "Four"))
  report <- hushed(data_clean(papers, countries = FALSE, authors = FALSE, keywords = FALSE, institutions = FALSE,
                              output = "report"))
  expect_equal(report$changed[1], 3)
  expect_match(report$said[1], "id: 1, doi: 1, abstract: 1")
  # Each pass by itself removes its own pair and no other.
  alone <- \(rule) hushed(data_deduplicate(papers, rules = rule))$removed$id
  expect_identical(alone("id"), "P00002")
  expect_identical(alone("abstract"), "P00006")
})


# ---- added: the order of the rows, and the report against the data ------------------------

test_that("data_clean() keeps the same papers whatever the order of the rows", {
  skip_on_cran()
  forward <- hushed(data_clean(dirty_papers()))
  backward <- hushed(data_clean(dirty_papers()[4:1, ]))
  # One of the two copies of record 1 goes either way; the others stay, with the same cleaned values.
  expect_equal(nrow(backward), nrow(forward))
  expect_setequal(backward$authors, forward$authors)
  expect_setequal(backward$keywords, forward$keywords)
  # The report agrees with the data it describes.
  report <- hushed(data_clean(dirty_papers(), output = "report"))
  expect_equal(report$changed[report$step == "duplicates"], report$papers_before[1] - report$papers_after[1])
  expect_equal(report$papers_after[nrow(report)], nrow(forward))
  expect_true(all(is.na(report$changed[!report$run])))
})

test_that("data_clean() writes the keywords in capitals, by hand", {
  papers <- data_tidy(data.frame(keywords = c("Deep learning; xai", "Graphs"), year = 1:2, stringsAsFactors = FALSE))
  expect_identical(hushed(data_clean(papers))$keywords, c("DEEP LEARNING; XAI", "GRAPHS"))
  expect_error(data_clean(data.frame()), class = "scientometrics_bad_input")
})
