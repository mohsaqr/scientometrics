# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

papers <- data_tidy(data.frame(
  authors = c("Gašević, Dragan; Saqr, Mohammed; Tedre, Matti", "Gasevic, Dragan; Saqr, Mohammed",
              "Gašević, Dragan; López-Pernas, Sonsoles", "Lopez Pernas, Sonsoles; Saqr, M.", "SAQR, MOHAMMED"),
  journal = c("Computers and Education", "computers  and education", "IEEE Access", "IEEE Access", "PLOS ONE"),
  year = 2020:2024, stringsAsFactors = FALSE))

test_that("data_replace() writes `to` for every whole value that is `from`", {
  table <- data.frame(from = c("Gasevic, Dragan", "Nobody, At All"), to = c("Gašević, Dragan", "X"))
  expect_message(replaced <- data_replace(papers, "authors", table), "1 of 2 values found; 1 entries replaced in 1 papers")
  expect_message(data_replace(papers, "authors", table), "not in the data: Nobody, At All")
  expect_identical(replaced$authors[2], "Gašević, Dragan; Saqr, Mohammed")
  # A paper in which nothing is replaced keeps its text exactly; the column as it was is kept.
  expect_identical(replaced$authors[-2], papers$authors[-2])
  expect_identical(replaced$authors_original, papers$authors)
  # Only capitals and spacing are overlooked: "Saqr, M." is not "Saqr, Mohammed".
  capitals <- suppressMessages(data_replace(papers, "authors", data.frame(from = "saqr,  mohammed", to = "Saqr, Mohammed")))
  expect_identical(capitals$authors[5], "Saqr, Mohammed")
  # A row that changes only capitals is applied; a value already written as its replacement
  # (papers 1 and 2) is found but not counted as replaced.
  expect_message(data_replace(papers, "authors", data.frame(from = "saqr,  mohammed", to = "Saqr, Mohammed")),
                 "1 of 1 values found; 1 entries replaced in 1 papers")
  expect_identical(capitals$authors[4], papers$authors[4])
  # A part of a value is never replaced.
  part <- suppressMessages(data_replace(papers, "authors", data.frame(from = "Saqr", to = "X")))
  expect_identical(part$authors, papers$authors)
  expect_false("authors_original" %in% names(part))
})

test_that("data_replace() serves any column, and a column of single values", {
  journals <- suppressMessages(data_replace(papers, "journal", data.frame(from = "Computers and Education", to = "C&E"),
                                             sep = NULL))
  expect_identical(journals$journal, c("C&E", "C&E", "IEEE Access", "IEEE Access", "PLOS ONE"))
  # Its own column names, and a bibliometrix data frame.
  M <- data.frame(DE = c("MOOC;MOOCS", "MOOCS"), PY = c(2020, 2021))
  merged <- suppressMessages(data_replace(M, "keywords", data.frame(old = "MOOCS", new = "MOOC"), from = "old", to = "new"))
  expect_identical(merged$keywords, c("MOOC; MOOC", "MOOC"))
  # Replacing twice changes nothing more.
  again <- suppressMessages(data_replace(merged, "keywords", data.frame(old = "MOOCS", new = "MOOC"), from = "old", to = "new"))
  expect_identical(again$keywords, merged$keywords)
  expect_identical(again$keywords_original, M$DE)
})

test_that("data_replace() refuses bad input by class", {
  table <- data.frame(from = "a", to = "b")
  expect_error(data_replace(papers, "nothing", table), class = "scientometrics_bad_input")
  expect_error(data_replace(papers, "authors", 1), class = "scientometrics_bad_input")
  expect_error(data_replace(papers, "authors", data.frame(x = "a")), class = "scientometrics_bad_input")
  expect_error(data_replace(papers, "authors", data.frame(from = c("a", "A"), to = c("b", "c"))),
               class = "scientometrics_bad_input")
  expect_error(data_replace(papers, "authors", TRUE), class = "scientometrics_bad_input")
})

test_that("the comparison keys of each kind of difference", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  expect_identical(.au_variant_key(c("Saqr, M.", "Saqr, M"), "punctuation"), c("SAQR M", "SAQR M"))
  expect_identical(.au_variant_key(c("Wong, Tak-Ming", "Wong, Tak Ming"), "hyphens"), c("WONG, TAK MING", "WONG, TAK MING"))
  expect_identical(.au_variant_key(c("Gašević, D", "Gasevic, D"), "accents"), c("GASEVIC, D", "GASEVIC, D"))
  expect_identical(.au_variant_key(c("Saqr, Mohammed", "Saqr, M.", "Saqr M.", "García-Peñalvo, Francisco José"),
                                   "initials"), c("SAQR M", "SAQR M", "SAQR M", "GARCÍA-PEÑALVO FJ"))
})

test_that("a sheet with answers is applied by its rows answered yes; a plain table whole", {
  sheet <- data.frame(from = "Gasevic, Dragan", to = "Ga\u0161evi\u0107, Dragan", merge = "", stringsAsFactors = FALSE)
  expect_message(untouched <- data_replace(papers, "authors", sheet), "0 rows answered yes, 0 no, 1 left open")
  expect_identical(untouched$authors, papers$authors)
  sheet$merge <- "no"
  expect_identical(suppressMessages(data_replace(papers, "authors", sheet))$authors, papers$authors)
  sheet$merge <- " YES"
  merged <- suppressMessages(data_replace(papers, "authors", sheet))
  expect_identical(merged$authors[2], "Ga\u0161evi\u0107, Dragan; Saqr, Mohammed")
  expect_identical(merged$authors_original, papers$authors)
  # Several columns of answers: the first with an answer decides.
  sheet$merge <- ""
  sheet$second <- "yes"
  expect_identical(suppressMessages(data_replace(papers, "authors", sheet, merge = c("merge", "second")))$authors,
                   merged$authors)
  sheet$merge <- "maybe"
  expect_error(data_replace(papers, "authors", sheet), class = "scientometrics_bad_input")
  plain <- suppressMessages(data_replace(papers, "authors", data.frame(from = "Gasevic, Dragan", to = "X, Y")))
  expect_identical(plain$authors[2], "X, Y; Saqr, Mohammed")
})

test_that("data_replace() leaves the replace() of base R alone", {
  expect_identical(replace(c(1, 2, 3), 2, 9), c(1, 9, 3))
  expect_false(exists("replace", asNamespace("scientometrics"), inherits = FALSE))
})

# ---- added: chains, circles, tags and the order of the table -------------------------------

test_that("data_replace() follows a chain to its end and swaps a circle, by hand", {
  keywords <- data_tidy(data.frame(keywords = c("MOOC; mooc;  Learning Analytics", "LA", "XAI", NA), year = 2020:2023,
                                 stringsAsFactors = FALSE))
  # LA to Learning Analytics, and Learning Analytics to learning analytics: LA becomes learning analytics.
  chained <- suppressMessages(data_replace(keywords, "keywords", data.frame(from = c("LA", "Learning Analytics"),
                                                                             to = c("Learning Analytics", "learning analytics"))))
  expect_identical(chained$keywords, c("MOOC; mooc; learning analytics", "learning analytics", "XAI", NA))
  expect_identical(chained$keywords_original, keywords$keywords)
  # LA to XAI and XAI to LA: a swap, not a chain.
  swapped <- suppressMessages(data_replace(keywords, "keywords", data.frame(from = c("LA", "XAI"), to = c("XAI", "LA"))))
  expect_identical(swapped$keywords, c("MOOC; mooc;  Learning Analytics", "XAI", "LA", NA))
  # Rows without a `from` or a `to` are left out and counted.
  expect_message(data_replace(keywords, "keywords", data.frame(from = c("XAI", NA, ""), to = c("AI", "x", "y"))),
                 "1 of 1 values found; 1 entries replaced in 1 papers; 2 rows without a `from` or a `to` left out")
})

test_that("data_replace() gives the same result whatever the order of the table's rows", {
  table <- data.frame(from = c("Gasevic, Dragan", "SAQR, MOHAMMED", "Tedre, Matti"),
                      to = c("Gašević, Dragan", "Saqr, Mohammed", "Tedre, M."))
  forward <- suppressMessages(data_replace(papers, "authors", table))
  backward <- suppressMessages(data_replace(papers, "authors", table[3:1, ]))
  expect_identical(backward, forward)
  # A bibliometrix tag names the same column as its tidy name.
  M <- data.frame(DE = c("A;B", "B"), PY = 1:2)
  expect_identical(suppressMessages(data_replace(M, "DE", data.frame(from = "B", to = "C")))$keywords, c("A; C", "C"))
  expect_error(data_replace(papers, "authors", data.frame(from = "a", to = "b"), sep = 1), class = "scientometrics_bad_input")
  expect_error(data_replace(papers, "authors", tempfile(fileext = ".csv")), class = "scientometrics_bad_input")
})
