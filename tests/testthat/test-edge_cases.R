# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Edge cases, each with the smallest data that shows it.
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

test_that("a query needs only the fields it names, and a long chain of AND or OR is read", {
  expect_identical(nrow(quietly(data_subset(data.frame(journal = "Journal A"), query = "SRCTITLE(journal)"))), 1L)
  expect_identical(nrow(quietly(data_subset(data.frame(year = 2020L), query = "PUBYEAR = 2020"))), 1L)
  two <- data.frame(TI = c("alpha beta", "gamma"), PY = 2020:2021)
  many_or <- paste(c(rep("TITLE(missing)", 4000), "TITLE(alpha)"), collapse = " OR ")
  expect_identical(nrow(quietly(data_subset(two, query = many_or))), 1L)
  expect_identical(nrow(quietly(data_subset(two, query = paste(rep("alpha", 3000), collapse = " AND ")))), 1L)
  # The plain terms still need a field of text.
  expect_error(quietly(data_subset(data.frame(journal = "Journal A"), "journal")), class = "scientometrics_bad_input")
})

test_that("`sep` is the separator as written, in every analysis", {
  piped <- data.frame(keywords = "one|two", authors = "Aster A|Birch B", cited_by_count = 3, year = 2020, stringsAsFactors = FALSE)
  expect_setequal(get_results(quietly(keyword_trends(piped, sep = "|")), "trends")$name, c("one", "two"))
  expect_setequal(get_results(quietly(author_hindex(piped, sep = "|", current_year = 2022)))$name, c("Aster A", "Birch B"))
})

test_that("the default shown by a function of a subject is the default it runs with", {
  placed <- data.frame(keywords = c("a; b", "b; c", "c; a"), country = c("Finland", "Norway", "Finland"),
                       corresponding_country = c("Finland", "Norway", "Finland"), year = 2020:2022, stringsAsFactors = FALSE)
  expect_identical(get_results(quietly(country_cooccurrence(placed))),
                   get_results(quietly(country_cooccurrence(placed, by = "keywords"))))
})

test_that("an author written under two tags of a RIS record is one author", {
  export <- tempfile(fileext = ".ris")
  writeLines(c("TY  - JOUR", "TI  - A title", "AU  - Aster, Ada", "A1  - Aster, Ada", "A1  - Synthetic Consortium",
               "PY  - 2020", "ER  -"), export)
  expect_identical(quietly(data_read(export))$authors_raw, "Aster, Ada; Synthetic Consortium")
})

test_that("the fractional credits of a paper add to one when an author is written twice on its byline", {
  cited <- data.frame(authors = c("Aster A; Aster A; Birch B", "Birch B", "Birch B", "Birch B"), cited_by_count = c(4, 2, 2, 2),
                      year = 2020, label = paste("L", 1:4), stringsAsFactors = FALSE)
  credited <- get_results(quietly(citation_normalised(cited, by = "authors", counting = "fractional")), "normalized_citations")
  expect_equal(sum(credited$credit), 4)
  expect_equal(subset(credited, name == "Aster A")$credit, 0.5)
})

test_that("a year that is none is not counted, and an index is not given before a first paper", {
  expect_message(field_growth(data.frame(year = c(2019, 2020, 2021.5, 2023, 2022))), "1 papers whose year is not a whole number")
  expect_error(quietly(field_growth(data.frame(year = c(2020, 2020, 2024)), drop_last = TRUE)), class = "scientometrics_bad_input")
  early <- data.frame(authors = c("A", "A"), cited_by_count = c(5, 3), year = c(2020, 2021), stringsAsFactors = FALSE)
  expect_true(is.na(get_results(quietly(author_hindex(early, current_year = 2018)))$m_index))
  expect_identical(.rd_year(c("2022 Jun", "2020", "unavailable", NA)), c(2022L, 2020L, NA, NA))
  expect_identical(as.character(.rd_repair("a&#9;b &#65;")), "a b A")
})

test_that("the running share of a ranking follows its rows, and stated countries are kept", {
  placed <- data.frame(authors = c("A; B", "A; C", "B", "C; D; E"), country = c("Finland; Norway", "Finland; Spain", "Norway", "Spain; Chile; Chile"),
                       corresponding_country = c("Finland", "Finland", "Norway", "Spain"), year = 2020:2023, stringsAsFactors = FALSE)
  ranked <- get_results(quietly(country_descriptives(placed, counting = "fractional")))
  expect_false(is.unsorted(ranked$cumulative_percent))
  expect_equal(utils::tail(ranked$cumulative_percent, 1L), 100)
  stated <- data.frame(authors = "A; B", addresses = "Somewhere unknown", country = "Finland; Norway", year = 2020, stringsAsFactors = FALSE)
  expect_identical(quietly(country_extract(stated))$country, "Finland; Norway")
  bare <- tempfile(fileext = ".csv")
  utils::write.csv(data.frame(id = "https://openalex.org/W1", display_name = "A title", publication_year = "2020"), bare, row.names = FALSE)
  expect_identical(nrow(quietly(data_read(bare, format = "openalex_csv"))), 1L)
})

test_that("`plot = TRUE` on a result with nothing to draw returns the result, with a warning", {
  still <- data.frame(authors = c("A", "A"), country = c("Peru", "Peru"), year = 2019:2020, stringsAsFactors = FALSE)
  expect_warning(kept <- quietly(author_mobility(still, plot = TRUE)), class = "scientometrics_no_figure")
  expect_s3_class(kept, "scientometrics_result")
})

# The fit table of Lotka's law; summary.lm() warns of a perfect fit on the two or three points of these small cases.
lotka_fit <- function(...) {
  withCallingHandlers(get_results(quietly(authorship_lotka(...)), "fit"),
                      warning = \(w) if (grepl("perfect fit", conditionMessage(w), fixed = TRUE)) invokeRestart("muffleWarning"))
}

test_that("the tests of fit of Lotka's law measure the distance from the law, with p-values by simulation", {
  skip_on_cran()
  # Three authors with one paper and one with three: the shares with k papers or fewer are 0.75, 0.75, 1; the
  # inverse-square law gives 1, 1 + 1/4 and 1 + 1/4 + 1/9 over zeta(2) = pi^2 / 6. The largest gap is the last.
  few <- data.frame(authors = c("a", "b", "c", "d", "d", "d"), year = 2020, stringsAsFactors = FALSE)
  by_hand <- max(abs(c(0.75, 0.75, 1) - cumsum(c(1, 1 / 4, 1 / 9)) / (pi^2 / 6)))
  fit <- lotka_fit(few, boot = 0, seed = 1)
  value <- stats::setNames(fit$value, fit$measure)
  expect_equal(value[["ks_beta2_statistic"]], by_hand, tolerance = 1e-6)
  expect_true(is.na(value[["ks_beta2_p_value"]]) && is.na(value[["ks_fitted_p_value"]]))
  # Authors drawn from the inverse-square law are not found far from it; authors with one paper each of
  # 1 to 30 papers are.
  steps <- cumsum(seq_len(1e5)^-2) / (pi^2 / 6)
  papers_each <- findInterval(stats::qunif(seq(0.0005, 0.9995, length.out = 1000)), steps) + 1L
  lawful <- data.frame(authors = rep(paste0("A", seq_along(papers_each)), papers_each), year = 2020, stringsAsFactors = FALSE)
  of_law <- lotka_fit(lawful, boot = 200, seed = 1)
  expect_gt(of_law$value[of_law$measure == "ks_beta2_p_value"], 0.2)
  flat <- data.frame(authors = rep(paste0("A", 1:300), rep(1:30, 10)), year = 2020, stringsAsFactors = FALSE)
  off_law <- lotka_fit(flat, boot = 200, seed = 1)
  expect_lt(off_law$value[off_law$measure == "ks_beta2_p_value"], 0.01)
  expect_lt(off_law$value[off_law$measure == "ks_fitted_p_value"], 0.01)
  # The same seed gives the same p-values, and the random numbers of the session are left as they were.
  set.seed(5)
  before <- .Random.seed
  again <- lotka_fit(flat, boot = 200, seed = 1)
  expect_identical(again, off_law)
  expect_identical(.Random.seed, before)
  expect_error(authorship_lotka(few, boot = -1, seed = 1), class = "scientometrics_bad_input")
  expect_error(authorship_lotka(few, seed = 1.5), class = "scientometrics_bad_input")
})

test_that("the exponent of Lotka's law keeps its sign, and Bradford's fit gives a distance and no p-value", {
  # One author with one paper, two with two, three with three: the proportion rises with the papers.
  rising <- data.frame(authors = c("a", "b", "b", "c", "c", "d", "d", "d", "e", "e", "e", "f", "f", "f"), year = 2020,
                       stringsAsFactors = FALSE)
  fit <- lotka_fit(rising, boot = 0, seed = 1)
  expect_equal(fit$value[fit$measure == "beta"], -1)
  sources <- data.frame(journal = rep(c("A", "B", "C", "D"), c(8, 4, 2, 1)), year = 2020, stringsAsFactors = FALSE)
  law <- quietly(source_bradford(sources))
  fitted <- get_results(law, "fit")
  expect_false(any(grepl("p_value", fitted$measure)))
  held <- cumsum(c(8, 4, 2, 1))
  line <- stats::lm(held ~ log(1:4))
  expect_equal(fitted$value[fitted$measure == "max_distance"], max(abs(held / 15 - pmin(pmax(stats::fitted(line) / 15, 0), 1))))
})

test_that("the lengths of the ways through a network read a stronger tie as a shorter way", {
  skip_if_not_installed("cograph")
  skip_if_not_installed("bibnets")
  written <- data.frame(authors = c(rep("A; B", 5), rep("B; C", 5), "A; C"), year = 2020, stringsAsFactors = FALSE)
  properties <- get_results(quietly(networks(written, network = "authors")), "properties")
  # From A to C through B: 1/5 + 1/5 = 0.4, shorter than the tie of weight 1 between them.
  expect_equal(properties$diameter, 0.4)
  expect_equal(properties$mean_distance, (0.2 + 0.2 + 0.4) / 3, tolerance = 0.01)
})
