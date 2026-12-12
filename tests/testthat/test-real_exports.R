# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# What real exports showed. The records are made up in the form the databases write them.

old_scopus <- function() {
  file <- tempfile(fileext = ".csv")
  rows <- data.frame(
    Authors = c("Vale V., de Rios C., Jones L., II, Nila", "Cole R.A., Jr.", "[No author name available]"),
    `Author(s) ID` = c("11;22;33;44;", "55;", "[No author id available]"),
    Title = c("One", "Two", "Three"), Year = c("2019", "2020", "2021"), `Source title` = "J",
    `Authors with affiliations` = c(paste0("Vale, V., School of Health, Lund University, Lund, Sweden; de Rios, C., New York University, ",
                                           "New York, NY, United States; Jones, L., II, Yale University, New Haven, United States; Nila, Delhi University, Delhi, India"),
                                    "Cole, R.A., Jr., Yale University, New Haven, United States", ""),
    Affiliations = c(paste0("School of Health, Lund University, Lund, Sweden; New York University, New York, NY, United States; ",
                            "Yale University, New Haven, United States; Delhi University, Delhi, India"),
                     "Yale University, New Haven, United States", ""),
    Abstract = c("Text of the first.", "[No abstract available]", "Text of the third."),
    Source = "Scopus", EID = c("2-s2.0-1", "2-s2.0-2", "2-s2.0-3"), check.names = FALSE)
  .kr_write_csv(rows, file)
  file
}

test_that("a Scopus CSV without the full names has its authors, from the names with initials", {
  papers <- suppressMessages(data_read(old_scopus()))
  expect_identical(papers$authors, c("V. Vale; C. de Rios; L. Jones II; Nila", "R.A. Cole Jr.", NA))
  expect_identical(papers$authors_short[1:2], c("Vale V.; de Rios C.; Jones L., II; Nila", "Cole R.A., Jr."))
  expect_identical(papers$author_ids[1:2], c("11; 22; 33; 44", "55"))
  expect_identical(papers$authors_raw[1], "Vale V., de Rios C., Jones L., II, Nila")
  # The addresses are read by the author.
  placed <- suppressMessages(country_extract(papers))
  expect_identical(placed$country[1:2], c("Sweden; United States; United States; India", "United States"))
  # A column left out is not needed by the caller, and the authors are the same.
  expect_identical(suppressMessages(data_read(old_scopus(), keep = "authors"))$authors, papers$authors)
})

test_that("\"[No abstract available]\" is no abstract", {
  expect_identical(is.na(suppressMessages(data_read(old_scopus()))$abstract), c(FALSE, TRUE, FALSE))
  expect_identical(data_tidy(data.frame(AB = c("[NO ABSTRACT AVAILABLE]", "TEXT"), TI = c("A", "B"), PY = 2020))$abstract, c(NA, "TEXT"))
})

test_that("two files of one database are merged without names", {
  one <- suppressMessages(data_read(old_scopus()))
  merged <- suppressMessages(data_merge(one, one))
  expect_identical(nrow(merged), 6L)
  expect_length(unique(merged$origin), 2L)
  expect_identical(nrow(suppressMessages(data_deduplicate(merged, rules = "id", output = "data"))), 3L)
  expect_error(data_merge(a = one, a = one), class = "scientometrics_bad_input")
})

test_that("the first author with and without a middle initial is one author for the rule \"abstract\"", {
  words <- paste(sprintf("word%d", 1:60), collapse = " ")
  papers <- data_tidy(data.frame(title = "A framework", year = 2022, authors = c("Ann Lee; Bo Ek", "Ann B. Lee; Bo Ek", "Cy Lee; Bo Ek"),
                                 abstract = words, doi = c("10.1/a", "10.1/b", "10.1/c")))
  expect_identical(suppressMessages(data_deduplicate(papers, rules = "abstract", output = "data"))$authors,
                   c("Ann Lee; Bo Ek", "Cy Lee; Bo Ek"))
})

test_that("plot_bands() of a result without rows says so", {
  none <- computational_thinking
  none$authors <- NA_character_
  expect_error(plot_bands(suppressWarnings(author_trends(none)), seed = 1), class = "scientometrics_no_figure")
})

test_that("a country has one name whatever the database writes", {
  expect_identical(.sc_one_country_name(c("USA; England | Scotland; ", "; The Netherlands", NA, "Finland; Sweden", "PEOPLES R CHINA")),
                   c("United States; United Kingdom; ", "; Netherlands", NA, "Finland; Sweden", "China"))
  papers <- data_tidy(data.frame(title = c("A", "B", "C"), year = 2020,
                                 addresses = c("MIT, Cambridge, MA 02139 USA", "MIT, Cambridge, MA, United States", "Univ Leeds, Leeds, England")))
  expect_identical(suppressMessages(country_extract(papers))$country, c("United States", "United States", "United Kingdom"))
  one <- data_tidy(data.frame(title = "A", year = 2020, country = "USA; Finland"))
  two <- data_tidy(data.frame(title = "B", year = 2020, country = "United States"))
  expect_identical(suppressMessages(data_merge(wos = one, scopus = two))$country, c("United States; Finland", "United States"))
})

test_that("country_extract() keeps the countries stated for each author, also without `country_source`", {
  ct <- computational_thinking
  once <- suppressMessages(country_extract(ct))
  stated <- !is.na(ct$country)
  expect_identical(once$country[stated], ct$country[stated])
  expect_identical(once$corresponding_country[stated], ct$corresponding_country[stated])
  expect_identical(suppressMessages(country_extract(once))$country, once$country)
})

test_that("text in UTF-8 that does not say so is read as UTF-8", {
  skip_if_not(isTRUE(l10n_info()[["UTF-8"]]))
  unmarked <- "Ana Sol\u00e0"
  Encoding(unmarked) <- "unknown"
  papers <- data.frame(title = c("A", "B", "C"), year = 2019, journal = "J", authors = c(unmarked, "Ana Sol\u00e0", "Ann Lee"),
                       keywords = c("x", "x", "y"))
  expect_identical(unique(Encoding(data_tidy(papers)$authors[1:2])), "UTF-8")
  expect_identical(as.data.frame(suppressMessages(author_descriptives(papers)))$papers, c(2L, 1L))
  # No paper is taken for a repeat of the other.
  expect_identical(as.data.frame(suppressMessages(keyword_descriptives(papers)))$papers, c(2L, 1L))
})

test_that("theme_map() takes keywords with a quotation mark at one end", {
  skip_if_not_installed("bibnets")
  papers <- data_tidy(data.frame(title = letters[1:6], year = 2020,
                                 keywords = rep(c("teachers'; bebras” contest”; 'big' data", "teachers'; \"learning\"; 'big' data"), 3)))
  expect_s3_class(suppressMessages(theme_map(papers, min_freq = 1, seed = 1234)), "scientometrics_result")
})

test_that("a map with links between England and Scotland is drawn, and an empty column is no comparison", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("maps")
  papers <- data_tidy(data.frame(title = c("A", "B"), year = 2020, authors = c("Ann Lee; Bo Ek", "Ann Lee; Cy Oh"), country = c("England; Scotland", "England; France"),
                                 corresponding_country = "England"))
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  expect_no_error(print(suppressMessages(plot_map(papers, links = TRUE))))
  papers$open_access <- NA_character_
  expect_error(authors(papers, compare = "open_access"), class = "scientometrics_bad_input")
})

test_that("reference_clean() takes the references of a single paper", {
  one <- data_tidy(data.frame(title = "A", year = 2021, references = "Lee A., A title of a work, Journal, 1, pp. 1-9, (2020); Ek B., Another work, Press, (2019)"))
  expect_identical(nrow(suppressMessages(reference_clean(one))), 1L)
})

test_that("capitals do not make another source or author for the h-index", {
  papers <- data_tidy(data.frame(title = letters[1:4], year = 2016:2019, cited_by_count = c(9, 8, 7, 1), journal = c("Motor Skills", "Motor Skills", "Motor skills", "Other"),
                                 authors = c("Ann Lee", "Ann Lee", "ANN LEE", "Bo Ek")))
  # Hand count: three papers with 9, 8 and 7 citations have h = 3.
  sources <- as.data.frame(source_hindex(papers))
  expect_identical(sources$name, c("Motor Skills", "Other"))
  expect_equal(sources$h_index, c(3, 1))
  expect_equal(as.data.frame(author_hindex(papers))$h_index, c(3, 1))
})

test_that("theme_structure() is the same plane for shuffled papers, and a large map names some terms only", {
  ct <- computational_thinking
  first <- suppressMessages(theme_structure(ct))
  shuffled <- suppressMessages(theme_structure(ct[rev(seq_len(nrow(ct))), ]))
  expect_equal(as.data.frame(first), as.data.frame(shuffled), tolerance = 1e-6)
  table <- as.data.frame(first)
  named <- .cs_named_terms(table)
  expect_true(sum(named) >= 30L && sum(named) <= 30L + 3L * max(table$cluster))
  expect_true(all(table(table$cluster[named]) >= pmin(3L, table(table$cluster))))
  # The farthest term of each dimension is on the positive side.
  expect_equal(.cs_sign(cbind(c(1, -2), c(3, -2), c(-1, 1))), c(-1, 1, -1))
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  expect_no_error(print(plot(first)))
  expect_no_error(print(plot(first, type = "dendrogram")))
})

test_that("a space too many does not make another journal", {
  raw <- data.frame(title = letters[1:3], year = 2020, journal = c("J One", "J One ", "J  One"), authors = "Ann Lee")
  expect_identical(unique(data_tidy(raw)$journal), "J One")
  expect_identical(as.data.frame(source_descriptives(raw))$papers, 3L)
})
