# Defects found by an outside review of 0.2.2, each with the smallest data that shows it.
quietly <- suppressMessages

test_that("a keyword written several times on one paper is one paper of the keyword", {
  repeated <- data.frame(keywords = c("alpha; alpha; alpha; beta", "gamma"), year = c(2020, 2021), stringsAsFactors = FALSE)
  yearly <- get_results(quietly(keyword_trends(repeated)), "trends")
  first <- subset(yearly, name == "alpha" & year == 2020)
  expect_identical(first$papers, 1L)
  expect_identical(first$percent, 100)
  # No share of the papers of a year passes 100.
  expect_true(all(yearly$percent <= 100))
})

test_that("papers without a label are not taken for repeats of one another", {
  unlabelled <- data.frame(DE = c("ALPHA", "BETA"), PY = c(2020, 2021), SR = NA_character_, stringsAsFactors = FALSE)
  expect_setequal(get_results(quietly(keyword_descriptives(unlabelled)))$name, c("ALPHA", "BETA"))
  empty <- transform(unlabelled, SR = "")
  expect_setequal(get_results(quietly(keyword_descriptives(empty)))$name, c("ALPHA", "BETA"))
  # A label that two records share still marks the second as a repeat, as bibliometrix reads it.
  shared <- transform(unlabelled, SR = "SAME 2020")
  expect_identical(get_results(quietly(keyword_descriptives(shared)))$name, "ALPHA")
})

test_that("an author written twice on one byline has that paper once in the h-index", {
  twice <- data.frame(authors = "Aster A; Aster A", cited_by_count = 12, year = 2020, stringsAsFactors = FALSE)
  indices <- get_results(quietly(author_hindex(twice, current_year = 2023)))
  expect_identical(indices$papers, 1L)
  expect_equal(indices$citations, 12)
  expect_equal(indices$h_index, 1)
  expect_equal(indices$g_index, 1)
})

test_that("an author with institutions in two countries gives each country the paper", {
  dual <- data.frame(authors = c("Aster A; Birch B", "Cedar C"), country = c("United Kingdom | Finland; United States", "Finland"),
                     cited_by_count = c(2, 4), year = c(2020, 2020), label = c("ASTER A, 2020, J", "CEDAR C, 2020, J"),
                     stringsAsFactors = FALSE)
  by_country <- get_results(quietly(citation_normalised(dual, by = "countries")), "normalized_citations")
  expect_setequal(by_country$name, c("Finland", "United Kingdom", "United States"))
  expect_identical(subset(by_country, name == "Finland")$papers, 2L)
})

test_that("in networks() a stronger tie is a shorter way, as in network_measures()", {
  skip_if_not_installed("cograph")
  skip_if_not_installed("bibnets")
  # A and B, and B and C, write five papers together; A and C one: the short way from A to C is through B.
  written <- data.frame(authors = c(rep("A; B", 5), rep("B; C", 5), "A; C"), year = 2020, stringsAsFactors = FALSE)
  network <- quietly(networks(written, network = "authors", measures = "betweenness"))
  measured <- get_results(network, "measures")
  expect_identical(measured$node[which.max(measured$betweenness)], "B")
  expect_equal(max(measured$betweenness), 1)
  expect_equal(sort(measured$betweenness)[1:2], c(0, 0))
})

test_that("the readers keep a reference after '; ' and do not make a list of a field that holds one value", {
  reference <- "[Aster, Ada]|[]|Source Left | Source Right|2012|3|4|8-10||pub.123|4"
  read <- .dim_references(c(paste0(reference, ";pub.456"), paste0(reference, "; pub.456"),
                            paste0(reference, "; p|u|b|.|4|5|6")))
  expect_identical(read[2], read[1])
  expect_identical(read[3], read[1])
  expect_match(read[1], "; pub\\.456$")
  # A sign that parts the values of a cell is not written out from its code; a quotation mark is.
  expect_identical(as.character(.rd_repair(c("Smith &#59; Jones", "a &#124; b", "say &#34;hi&#34;"))),
                   c("Smith , Jones", "a / b", "say \"hi\""))
  export <- tempfile(fileext = ".csv")
  utils::write.csv(data.frame(id = c("https://openalex.org/W1", "https://openalex.org/W2"), display_name = c("One", "Two"),
                              publication_year = c("2020", "2021"),
                              authorships.author.display_name = c("Aster A|Birch B", "Cedar C"),
                              doi = c("10.1234/one;two|three", "10.1234/foo;bar"), check.names = FALSE),
                   export, row.names = FALSE)
  works <- quietly(data_read(export, format = "openalex_csv"))
  expect_identical(works$doi, c("10.1234/one;two|three", "10.1234/foo;bar"))
  expect_identical(works$authors[1], "Aster A; Birch B")
  skip_if_not_installed("jsonlite")
  page <- tempfile(fileext = ".json")
  writeLines('{"results": [{"id": "https://openalex.org/W1", "display_name": "Literal &#34; in a title", "publication_year": 2020}]}', page)
  expect_identical(quietly(data_read(page, format = "openalex_json"))$title, "Literal \" in a title")
})
