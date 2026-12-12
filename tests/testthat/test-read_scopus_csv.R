# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

write_csv <- function() {
  file <- tempfile(fileext = ".csv")
  rows <- data.frame(
    Authors = c("Saqr M.; López-Pernas S.; Tedre M.", "Tedre M.", "Saqr M."),
    `Author full names` = c("Saqr, Mohammed (111); López-Pernas, Sonsoles (222); Tedre, Matti (333)",
                            "Tedre, Matti (333)", "Saqr, Mohammed (111)"),
    `Author(s) ID` = c("111; 222; 333", "333", "111"),
    Title = c("A study", "Computing education", "A study"), Year = c("2023", "2024", "2023"),
    `Source title` = c("Computers and Education", "ACM Proceedings", "Computers and Education"),
    `Cited by` = c("41", "", "2"), DOI = c("10.1/abc", "", "10.1/abc"),
    Affiliations = c("University of Eastern Finland, Joensuu, Finland; Universidad Politécnica de Madrid, Madrid, Spain",
                     "Stockholm University, Stockholm, Sweden", ""),
    `Authors with affiliations` = c(paste("Saqr M., University of Eastern Finland, Joensuu, Finland;",
                                          "López-Pernas S., Universidad Politécnica de Madrid, Madrid, Spain;",
                                          "Tedre M., University of Eastern Finland, Joensuu, Finland"),
                                    "Tedre M., Stockholm University, Stockholm, Sweden", ""),
    `Author Keywords` = c("Learning analytics; MOOCs", "", ""), References = c("REF A, (2020); REF B, (2021)", "", ""),
    `Correspondence Address` = c("M. Saqr; University of Eastern Finland, Joensuu, Finland; email: m@example.org", "", ""),
    `Funding Details` = c("Academy of Finland", "", ""), `Document Type` = c("Article", "Conference paper", "Article"),
    Source = "Scopus", EID = c("2-s2.0-1", "2-s2.0-2", "2-s2.0-1"), check.names = FALSE, stringsAsFactors = FALSE)
  # In UTF-8 whatever the locale, and without the byte-order mark of .kr_write_csv().
  .kr_write_csv(rows, file)
  writeBin(readBin(file, "raw", n = file.size(file))[-(1:3)], file)
  file
}
read_quietly <- \(...) suppressMessages(data_read(...))

test_that("data_read() reads a Scopus CSV export, keeps every column and derives nothing", {
  papers <- read_quietly(write_csv())
  expect_equal(nrow(papers), 3L)
  expect_identical(papers$id, c("P00001", "P00002", "P00003"))
  expect_false(any(vapply(papers, is.list, logical(1))))
  # Hand-read from the file above: the full names without the identifiers, the identifiers beside them.
  expect_identical(papers$authors[1], "Mohammed Saqr; Sonsoles Lopez-Pernas; Matti Tedre")
  expect_identical(papers$authors_short[1], "Saqr M.; López-Pernas S.; Tedre M.")
  expect_identical(papers$author_ids[1], "111; 222; 333")
  expect_identical(papers$authors_raw[2], "Tedre, Matti (333)")
  expect_identical(papers$year, c(2023L, 2024L, 2023L))
  expect_identical(papers$journal[2], "ACM Proceedings")
  expect_identical(papers$type, c("Article", "Conference paper", "Article"))
  expect_identical(papers$source_id, c("2-s2.0-1", "2-s2.0-2", "2-s2.0-1"))
  expect_identical(papers$funding_details[1], "Academy of Finland")
  expect_identical(papers$references[1], "REF A, (2020); REF B, (2021)")
  # An empty cell is missing, not zero and not an empty text.
  expect_identical(papers$cited_by_count, c(41L, NA, 2L))
  expect_true(is.na(papers$doi[2]) && is.na(papers$addresses[3]))
  expect_length(intersect(names(papers), c("country", "author_country", "institutions", "label", "duplicate_of")), 0L)
})

test_that("a repeated record is kept, said, and listed on request", {
  expect_message(papers <- data_read(write_csv()), "3 records \\([0-9]{4}-[0-9]{4}\\), 17 columns, [0-9]+ \\([0-9.]+%\\) with references; 1 records repeat the record ID of another")
  pairs <- data_duplicates(papers)
  expect_identical(c(pairs$id, pairs$other_id), c("P00001", "P00003"))
})

test_that("country names a country for each author, and a paper is shared among them", {
  read <- read_quietly(write_csv())
  papers <- suppressMessages(country_extract(read))
  # With each of the two, where it comes from.
  expect_identical(setdiff(names(papers), names(read)),
                   c("country", "country_source", "corresponding_country", "corresponding_country_inferred"))
  # One entry per author, in the order of the authors: Finland twice on the first paper.
  expect_identical(papers$country, c("Finland; Spain; Finland", "Sweden", NA))
  expect_identical(papers$corresponding_country, c("Finland", "Sweden", NA))
  corresponding <- as.data.frame(.frequencies(papers, what = "countries"))
  fractional <- as.data.frame(.frequencies(papers, what = "countries", counting = "fractional"))
  # Hand-computed: paper 1 is Finland 2/3 and Spain 1/3; paper 2 is Sweden 1.
  expect_equal(corresponding$papers[corresponding$name == "Finland"], 1)
  expect_equal(fractional$papers[fractional$name == "Finland"], 2 / 3)
  expect_equal(fractional$papers[fractional$name == "Spain"], 1 / 3)
  expect_equal(sum(fractional$papers), 2)
  expect_message(country_extract(read), "one entry per author, in the order of the authors: the country of 4 of 5 authorships")
  expect_identical(setdiff(names(suppressMessages(country_extract(read, corresponding = FALSE))), names(read)),
                   c("country", "country_source"))
})

test_that("without the field that ties authors to addresses the entries are per address, and a message says so", {
  plain <- data_tidy(data.frame(addresses = "University of Oulu, Oulu, Finland", authors = "A, B; C, D"))
  expect_message(read <- country_extract(plain), "one entry per address, not per author")
  expect_identical(read$country, "Finland")
})

# A file with what a parser gets wrong: a quotation mark, a comma and a line break inside a cell,
# a cell of white space alone, an empty cell, "& amp;", and a byte order mark at the top.
write_awkward <- function() {
  file <- tempfile(fileext = ".csv")
  rows <- data.frame(
    Authors = c("Saqr M.; Tedre M.", "Tedre M."),
    `Author full names` = c("Saqr, Mohammed (111); Tedre, Matti (333)", "Tedre, Matti (333)"),
    `Author(s) ID` = c("111; 333", "333"),
    Title = c("The \"Stela Effect\", revisited", "Research & amp; development\nin two lines"),
    Year = c("2023", "2024"), `Source title` = c("Journal A", "   "), `Cited by` = c("41", ""),
    Abstract = c("  starts with spaces", ""), References = c("REF A, (2020); REF B, (2021)", "REF C, (2019)"),
    `Document Type` = c("Article", "Review"), Source = "Scopus", EID = c("2-s2.0-1", "2-s2.0-2"),
    check.names = FALSE, stringsAsFactors = FALSE)
  connection <- file(file, open = "wb")
  on.exit(close(connection))
  writeBin(as.raw(c(0xef, 0xbb, 0xbf)), connection)
  utils::write.csv(rows, connection, row.names = FALSE, fileEncoding = "UTF-8")
  file
}

test_that("the fast parser and the base parser read the same table", {
  skip_if_not_installed("data.table")
  file <- write_awkward()
  fast <- .sc_csv_raw(file)
  base <- utils::read.csv(file, stringsAsFactors = FALSE, check.names = FALSE, colClasses = "character",
                          encoding = "UTF-8", fileEncoding = "UTF-8-BOM", na.strings = character())
  expect_identical(fast, base)
  # Hand-read: one quotation mark where the file has two, the line break kept, the first name without the mark.
  expect_identical(fast$Title[1], "The \"Stela Effect\", revisited")
  expect_match(fast$Title[2], "development\nin two lines", fixed = TRUE)
  expect_identical(names(fast)[1], "Authors")
  expect_identical(.sc_csv_raw(write_csv()), utils::read.csv(write_csv(), stringsAsFactors = FALSE, check.names = FALSE,
                                                               colClasses = "character", encoding = "UTF-8",
                                                               na.strings = character()))
})

test_that("a cell of white space is missing, a cell that only starts with it is not", {
  papers <- read_quietly(write_awkward())
  expect_true(is.na(papers$journal[2]))
  expect_true(is.na(papers$abstract[2]))
  expect_identical(papers$abstract[1], "  starts with spaces")
  expect_identical(papers$title[2], "Research & development\nin two lines")
  expect_equal(.sc_blank_to_na(c("a", "", " ", "\t\n", " b", NA_character_)), c("a", NA, NA, NA, " b", NA))
  # The quick way of finding empty cells gives what trimming every cell gives.
  cells <- c("x", "", "  ", " y ", "\tz", "\r\n", "0", "a b")
  expect_identical(is.na(.sc_blank_to_na(cells)), !nzchar(trimws(cells)))
})

test_that("files are read alike one at a time and side by side, and say what they said", {
  skip_on_cran()
  files <- c(write_csv(), write_awkward(), write_csv())
  alone <- read_quietly(files)
  expect_equal(nrow(alone), 8L)
  expect_identical(alone$id, sprintf("P%05d", 1:8))
  skip_on_os("windows")
  expect_identical(read_quietly(files, cores = 2), alone)
  said <- testthat::capture_messages(data_read(files, cores = 2))
  # One line for each file: records, years, columns and references.
  expect_equal(sum(grepl("records \\([0-9]{4}-[0-9]{4}\\), [0-9]+ columns, [0-9,]+ \\([0-9.]+%\\) with references", said)), 3L)
  expect_equal(sum(grepl("every author is written under the full name", said)), 0L)
  expect_error(data_read(files, cores = 0), class = "scientometrics_bad_input")
})

test_that("drop leaves columns out, and a folder gives its files but not its folders", {
  skip_on_cran()
  file <- write_csv()
  whole <- read_quietly(file)
  papers <- read_quietly(file, drop = "references")
  expect_false("references" %in% names(papers))
  # Leaving a column out changes nothing else.
  expect_identical(papers, whole[names(papers)])
  # A column the reading needs can be left out too: the authors are still made from it.
  bare <- read_quietly(file, drop = c("authors_raw", "source_id", "references"))
  expect_false(any(c("authors_raw", "source_id") %in% names(bare)))
  expect_identical(bare$authors, whole$authors)
  expect_error(data_read(write_csv(), drop = 1), class = "scientometrics_bad_input")
  folder <- tempfile("exports")
  dir.create(file.path(folder, "older"), recursive = TRUE)
  file.copy(write_csv(), file.path(folder, "a.csv"))
  file.copy(write_csv(), file.path(folder, "b.csv"))
  expect_equal(nrow(read_quietly(folder)), 6L)
})

