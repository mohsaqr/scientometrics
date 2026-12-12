# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

papers <- data.frame(
  AU = c("SAQR M;LOPEZ-PERNAS S", "SAQR M;TEDRE M", "LOPEZ-PERNAS S;TEDRE M;SAQR M", "TEDRE M"),
  DE = c("LEARNING ANALYTICS;MOOCS", "LEARNING ANALYTICS", "MOOCS", "LEARNING ANALYTICS;MOOCS"),
  AU1_CO = c("FINLAND", "SPAIN", "FINLAND", "UNITED KINGDOM"),
  AU_CO = c("FINLAND;SPAIN", "SPAIN", "FINLAND", "UNITED KINGDOM"),
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
  SR = c("A, 2020", "B, 2021", "C, 2021", "D, 2022"),
  PY = c(2020, 2021, 2021, 2022), TC = c(4, 2, 1, 0), stringsAsFactors = FALSE
)

test_that(".cooccurrence() counts the papers that carry both entries", {
  pairs <- as.data.frame(.cooccurrence(papers, what = "keywords", by = "countries"))
  expect_identical(names(pairs), c("name", "by", "papers", "percent_name", "percent_by", "expected", "residual"))
  # Hand-counted: Learning Analytics is in papers 1 (Finland), 2 (Spain), 4 (United Kingdom);
  # MOOCs in 1 (Finland), 3 (Finland), 4 (United Kingdom).
  count <- \(keyword, country) pairs$papers[pairs$name == keyword & pairs$by == country]
  expect_equal(count("LEARNING ANALYTICS", "FINLAND"), 1L)
  expect_equal(count("MOOCS", "FINLAND"), 2L)
  expect_equal(count("LEARNING ANALYTICS", "SPAIN"), 1L)
  expect_length(count("MOOCS", "SPAIN"), 0L)
  # Shares of a keyword over its pairs add to 100.
  expect_equal(unname(c(tapply(pairs$percent_name, pairs$name, sum))), c(100, 100))
  expect_equal(pairs$papers, sort(pairs$papers, decreasing = TRUE))
})

test_that(".cooccurrence() is the same with the two fields swapped", {
  one <- as.data.frame(.cooccurrence(papers, what = "keywords", by = "countries"))
  two <- as.data.frame(.cooccurrence(papers, what = "countries", by = "keywords"))
  key <- \(a, b, n) sort(paste(a, b, n))
  expect_identical(key(one$name, one$by, one$papers), key(two$by, two$name, two$papers))
  expect_s3_class(plot(.cooccurrence(papers)), "ggplot")
})

test_that(".cooccurrence() refuses bad input by class", {
  expect_error(.cooccurrence(papers, what = "keywords", by = "keywords"), class = "scientometrics_bad_input")
  expect_error(.cooccurrence(papers, what = "titles"), class = "scientometrics_bad_input")
  expect_error(.cooccurrence(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(.cooccurrence(1), class = "scientometrics_bad_input")
})

test_that("network_of() gives the collaboration links bibnets counts", {
  skip_if_not_installed("bibnets")
  links <- network_of(papers, network = "authors")
  expect_s3_class(links, "bibnets_network")
  # Hand-counted: Saqr and Lopez-Pernas share papers 1 and 3; Saqr and Tedre 2 and 3.
  weight <- \(a, b) links$count[(links$from == a & links$to == b) | (links$from == b & links$to == a)]
  expect_equal(weight("SAQR M", "LOPEZ-PERNAS S"), 2)
  expect_equal(weight("SAQR M", "TEDRE M"), 2)
  expect_equal(weight("LOPEZ-PERNAS S", "TEDRE M"), 1)
  expect_equal(nrow(network_of(papers, network = "keywords")), 1L)
  # The span is applied before the network is built: 2020 alone has one link.
  expect_equal(nrow(network_of(papers, network = "authors", span = c(2020, 2020))), 1L)
  expect_error(network_of(papers, network = "references"), class = "scientometrics_bad_input")
})

test_that("plot(type =) draws a ranking as a map or an alluvial, and refuses what it cannot", {
  skip_if_not_installed("ggalluvial")
  top <- .frequencies(papers, what = "countries")
  expect_error(plot(top, type = "pie"), class = "scientometrics_bad_input")
  expect_error(plot(.frequencies(papers, what = "sources"), type = "map"), class = "scientometrics_bad_input")
  expect_error(plot(top, type = "alluvial"), class = "scientometrics_bad_input")
  expect_error(plot(top, type = "bars", measure = "rank"), class = "scientometrics_bad_input")
  expect_s3_class(plot(top, type = "bars"), "ggplot")
  skip_if_not_installed("maps")
  map <- plot(top, type = "map")
  expect_s3_class(map, "ggplot")
  # Hand-counted: Finland has 2 papers; United Kingdom is the map's "UK" with 1.
  on_map <- unique(map$data[!is.na(map$data$papers), c("region", "papers")])
  expect_equal(on_map$papers[on_map$region == "Finland"], 2)
  expect_equal(on_map$papers[on_map$region == "UK"], 1)
  odd <- data.frame(AU1_CO = c("FINLAND", "ATLANTIS"), SR = c("A", "B"), stringsAsFactors = FALSE)
  expect_warning(plot(.frequencies(odd, what = "countries"), type = "map"), class = "scientometrics_map_unmatched")
  skip_if_not_installed("ggalluvial")
  expect_s3_class(plot(.frequencies(papers, what = "keywords", every = 1), type = "alluvial"), "ggplot")
})

test_that("result_format() formats a result as gt or LaTeX", {
  skip_if_not_installed("gt")
  top <- .frequencies(papers, what = "sources")
  expect_s3_class(result_format(top), "gt_tbl")
  latex <- result_format(top, n = 1, format = "latex")
  expect_type(latex, "character")
  expect_match(latex, "Journal A", fixed = TRUE)
  expect_false(grepl("Journal B", latex, fixed = TRUE))
  expect_match(result_format(top, format = "latex", case = "asis"), "JOURNAL A", fixed = TRUE)
  expect_identical(.bb_heading(c("percent_papers", "name", "citations_per_paper")),
                   c("% papers", "Name", "Citations per paper"))
  expect_error(result_format(papers), class = "scientometrics_bad_input")
  expect_error(result_format(top, n = 0), class = "scientometrics_bad_input")
})

# ---- hand counts, errors by class and invariants ------------------------------------

two_fields <- function() {
  data.frame(DE = c("LEARNING ANALYTICS;MOOCS", "LEARNING ANALYTICS", "MOOCS"),
             AU1_CO = c("FINLAND", "SPAIN", "FINLAND"),
             SR = c("A, 2020", "B, 2021", "C, 2021"), stringsAsFactors = FALSE)
}

test_that(".cooccurrence() gives the expected counts and Pearson residuals of a hand count", {
  pairs <- get_results(.cooccurrence(two_fields(), what = "keywords", by = "countries"), "cooccurrence")
  # MOOCS-FINLAND 2 papers, LEARNING ANALYTICS-FINLAND 1, LEARNING ANALYTICS-SPAIN 1 (MOOCS-SPAIN 0, dropped).
  # Row sums 2 and 2, column sums 3 (FINLAND) and 1 (SPAIN), table sum 4.
  expect_identical(pairs$name, c("MOOCS", "LEARNING ANALYTICS", "LEARNING ANALYTICS"))
  expect_identical(pairs$by, c("FINLAND", "FINLAND", "SPAIN"))
  expect_equal(pairs$expected, c(2 * 3 / 4, 2 * 3 / 4, 2 * 1 / 4))
  expect_equal(pairs$residual, c((2 - 1.5) / sqrt(1.5), (1 - 1.5) / sqrt(1.5), (1 - 0.5) / sqrt(0.5)))
  expect_equal(pairs$percent_by, c(200 / 3, 100 / 3, 100))
  # Following only the most frequent country leaves FINLAND, and each keyword is all of its row.
  one <- get_results(.cooccurrence(two_fields(), what = "keywords", by = "countries", by_n = 1), "cooccurrence")
  expect_identical(one$by, c("FINLAND", "FINLAND"))
  expect_equal(one$percent_name, c(100, 100))
})

test_that(".cooccurrence() refuses more bad input by class", {
  expect_error(.cooccurrence(two_fields(), by_n = 0), class = "scientometrics_bad_input")
  expect_error(.cooccurrence(two_fields(), what = "keywords", by = "countries", by_column = "XX"),
               class = "scientometrics_bad_input")
  expect_error(.cooccurrence(two_fields(), sep = 1), class = "scientometrics_bad_input")
})

test_that(".cooccurrence() does not depend on the order of the papers, and each column's shares add to 100", {
  papers <- two_fields()
  pairs <- get_results(.cooccurrence(papers, what = "keywords", by = "countries"), "cooccurrence")
  backward <- get_results(.cooccurrence(papers[rev(seq_len(nrow(papers))), ], what = "keywords", by = "countries"),
                          "cooccurrence")
  expect_identical(pairs, backward)
  expect_equal(unname(c(tapply(pairs$percent_by, pairs$by, sum))), c(100, 100))
})

test_that("network_of() refuses bad input by class and does not depend on the order of the papers", {
  skip_if_not_installed("bibnets")
  expect_error(network_of("papers"), class = "scientometrics_bad_input")
  expect_error(network_of(papers, sep = c(";", ",")), class = "scientometrics_bad_input")
  expect_identical(as.data.frame(network_of(papers, network = "authors")),
                   as.data.frame(network_of(papers[rev(seq_len(nrow(papers))), ], network = "authors")))
  # 2021 and 2022 alone (papers 2 to 4): SAQR M and TEDRE M share papers 2 and 3;
  # paper 3 also links LOPEZ-PERNAS S to each of them once.
  links <- as.data.frame(network_of(papers, network = "authors", span = c(2021, 2022)))
  expect_equal(sum(links$count), 4)
  expect_equal(links$count[links$from == "SAQR M" & links$to == "TEDRE M"], 2)
})

test_that("result_format() writes the title, headings and one-decimal shares, and refuses bad input by class", {
  skip_if_not_installed("gt")
  top <- .frequencies(data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B"), PY = c(2020, 2020, 2021)),
                     what = "sources")
  latex <- result_format(top, format = "latex", title = TRUE)
  # JOURNAL A has 2 of 3 papers: 66.7%.
  expect_match(latex, "Top sources: 2 of 2", fixed = TRUE)
  expect_match(latex, "Journal A & 2 & 66.7", fixed = TRUE)
  expect_false(grepl("Top sources", result_format(top, format = "latex"), fixed = TRUE))
  expect_identical(.bb_heading(c("percent", "cumulative_percent", "year")), c("%", "Cumulative percent", "Year"))
  expect_error(result_format(top, title = NA), class = "scientometrics_bad_input")
  expect_error(result_format(top, n = 1.5), class = "scientometrics_bad_input")
})
