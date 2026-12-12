# The statistics, with values computed by hand.

r46_hush <- function(code) suppressMessages(code)

test_that("country_collaboration() never counts more single-country papers than papers, and joins two spellings", {
  # Two records under one label are one paper of Finland; both are single-country records.
  repeated <- as.data.frame(country_collaboration(data.frame(SR = "same", AU1_CO = c("FINLAND", "FINLAND"),
                                                             AU_CO = "FINLAND", TC = c(2, 8))))
  expect_equal(unlist(repeated[c("papers", "scp", "mcp", "citations", "citations_per_paper")], use.names = FALSE),
               c(1, 1, 0, 10, 5))
  spelled <- as.data.frame(country_collaboration(data.frame(AU1_CO = c("FINLAND", "Finland"), AU_CO = "FINLAND",
                                                            TC = c(2, 8))))
  expect_equal(unlist(spelled[c("papers", "scp", "mcp", "citations")], use.names = FALSE), c(2, 2, 0, 10))
  # A corresponding author in two countries makes no single-country paper.
  two <- as.data.frame(country_collaboration(data.frame(AU1_CO = "Finland | Sweden", AU_CO = NA_character_)))
  expect_equal(two$mcp, c(1, 1))
})

test_that("citation_disruption() reads links matched by DOI whose references have no key of their own", {
  papers <- data.frame(id = c("A", "B", "C"), year = 2019:2021, doi = paste0("10.1234/", 123:125),
                       references = c(NA, "10.1234/123", "10.1234/124"))
  # C cites B and not A, the one reference of B: n_i = 1, so D = 1.
  scored <- subset(as.data.frame(r46_hush(citation_disruption(papers, by = "doi", window = 1))), paper == "B")
  expect_equal(unlist(scored[c("references", "n_i", "n_j", "n_k", "disruption")], use.names = FALSE), c(1, 1, 0, 0, 1))
  unmatched <- transform(papers, references = c(NA, "10.9999/1", "10.9999/2"))
  expect_error(r46_hush(citation_disruption(unmatched, by = "doi", window = 1)), class = "scientometrics_bad_input")
})

test_that("the order of the papers does not say which stratum an author belongs to in gender_homophily()", {
  papers <- data.frame(authors = c("Max One; Ann Two", "Max One; Bob Three"), gender = c("male; female", "male; male"),
                       journal = c("J1", "J2"))
  run <- \(data) r46_hush(gender_homophily(data, within = "journal", shuffle = "authors", permutations = 2, bootstrap = 1,
                                           interval_shuffles = 0, seed = 1))
  # One paper of author 1 in each of strata 1 and 2: the one of lower rank.
  expect_identical(.hm_author_stratum(c(1L, 1L), 1:2, rank = 2:1), 2L)
  expect_identical(.hm_author_stratum(c(1L, 1L), 1:2, rank = 1:2), 1L)
  # The rank the verb gives is of the strata, not of their place in the data: J1 before J2 both ways.
  ranks <- list()
  local_mocked_bindings(.hm_author_stratum = \(who, stratum, rank) {
    ranks[[length(ranks) + 1L]] <<- rank
    rep(1L, max(who))
  })
  run(papers)
  run(papers[2:1, ])
  expect_identical(ranks, list(1:2, 2:1))
})

test_that("gender_homophily() says what a shuffle keeps of a paper alone for the shuffle asked for", {
  papers <- data.frame(authors = c("Ada; Bob", "Ada; Cal", "Ada; Dan"), gender = "female; male",
                       journal = c("A", "B", "B"), year = 2020)
  run <- \(shuffle) gender_homophily(papers, shuffle = shuffle, permutations = 2, bootstrap = 1, interval_shuffles = 0, seed = 1)
  small <- \(code) {
    said <- character()
    withCallingHandlers(code, scientometrics_small_strata = \(m) said <<- c(said, conditionMessage(m)),
                        message = \(m) invokeRestart("muffleMessage"))
    said
  }
  expect_match(small(run("places")), "keeps the mix of men and women of a paper alone")
  expect_match(small(run("authors")), "only through an author who belongs to another stratum")
})

test_that("the byline is its authors, each once: a blank entry or a missing byline is no author", {
  # One author and one citation: the fractional h-index is 1, whether the name is repeated or followed by a blank.
  one <- as.data.frame(author_hindex(data.frame(AU = "Anna Berg; Anna Berg; ", PY = 2020, TC = 1), current_year = 2020))
  expect_equal(unlist(one[c("papers", "h_index", "h_frac")], use.names = FALSE), c(1, 1, 1))
  # `remove` leaves the team as it is: 3 citations among three authors are 1 each.
  left <- as.data.frame(r46_hush(author_hindex(data.frame(AU = "A; B; C", PY = 2020, TC = 3), remove = c("A", "B"),
                                               current_year = 2020)))
  expect_equal(c(nrow(left), left$h_frac), c(1, 1))
  papers <- data.frame(year = 2020:2023, authors = c("Anna Berg; ", rep("Anna Berg", 3)))
  together <- utils::head(as.data.frame(authorship_collaboration(papers)), 1)
  expect_equal(c(together$papers, together$single_authored, together$multi_authored), c(4, 4, 0))
  yearly <- subset(get_results(r46_hush(field_trends(papers)), "years"),
                   year == 2020 & indicator == "degree_of_collaboration")
  expect_equal(c(yearly$value, yearly$count, yearly$out_of), c(0, 0, 1))
  # A blank before the first author does not make the first author missing, and takes no share of the paper.
  led <- .bb_tokens(data.frame(AU = c(" ; A; B", NA, "C")), "authors")
  expect_identical(led$first, c("A", NA, "C"))
  expect_identical(led$per_paper, c(2L, 0L, 1L))
  expect_equal(led$share, c(0.5, 0.5, 1))
})

test_that("a change of spelling is not a move in author_mobility()", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  types_of <- \(country) {
    papers <- data.frame(year = 2019 + seq_along(country), country = country, authors = "Anna Berg")
    get_results(r46_hush(author_mobility(papers)), "types")$authors
  }
  stays <- c(1, 0, 0, 0)
  expect_equal(types_of(c("Finland", "FINLAND")), stays)
  expect_equal(types_of(c("USA", "United States")), stays)
  expect_equal(types_of(c("T\u00fcrkiye", "Turkey")), stays)
  expect_equal(types_of(c("Finland", "Sweden")), c(0, 1, 0, 0))
  # England and Scotland are one country, shown under the name they share.
  moved <- data.frame(year = 2020:2022, country = c("England", "Scotland", "France"), authors = "Anna Berg")
  expect_identical(get_results(r46_hush(author_mobility(moved)), "authors")$origin, "UK")
  # An institution in other capitals is the same institution.
  housed <- data.frame(year = 2020:2021, institutions = c("Univ Eastern Finland", "UNIV EASTERN FINLAND"), authors = "Anna Berg")
  expect_equal(get_results(r46_hush(author_mobility(housed, level = "institution")), "types")$authors, stays)
})

test_that("author_dominance() leaves a removed author out of the first authors", {
  led <- as.data.frame(r46_hush(author_dominance(data.frame(AU = c("A; B", "B; A")), remove = "A")))
  expect_identical(led$author, "B")
  expect_equal(c(led$papers, led$dominance_factor), c(2, 0.5))
  # Two spellings of one first author: first on both papers with co-authors, and alone on a third.
  spelled <- as.data.frame(author_dominance(data.frame(AU = c("Anna; Bo", "ANNA; Bo", "Anna"))))
  expect_equal(c(spelled$papers, spelled$single_authored, spelled$first_authored, spelled$dominance_factor), c(3, 1, 2, 1))
})

test_that("vocabulary_trends() keeps the keywords of data with keywords in fewer than four years", {
  papers <- data.frame(year = 2020:2023, keywords = c("alpha", NA, NA, NA))
  listed <- get_results(r46_hush(vocabulary_trends(papers)), "keywords")
  expect_identical(listed$keyword, "alpha")
  expect_equal(unlist(listed[c("papers", "first_used", "year_q1", "year_median", "year_q3", "year_mean")], use.names = FALSE),
               c(1, rep(2020, 5)))
  expect_true(all(is.na(listed[c("slope", "p_value", "trend")])))
  expect_true("p_adjusted" %in% names(get_results(r46_hush(vocabulary_trends(papers, adjust = "BH")), "keywords")))
})

test_that("field_lifecycle() says a peak before the first year is not in the data", {
  # A logistic curve of 1,000 papers that peaks in 2018, seen from 2020.
  years <- 2020:2027
  rise <- exp(-0.4 * (years - 2018))
  expect_message(cycle <- field_lifecycle(data.frame(year = rep(years, round(1000 * 0.4 * rise / (1 + rise)^2)))),
                 "before the first year of the data \\(2020\\)")
  expect_equal(subset(get_results(cycle, "fit"), measure == "peak_in_data")$value, 0)
})

test_that("a year within rounding of a whole year is that year for the authors", {
  papers <- data.frame(year = c(2020, 2021:2023 + 1e-10), authors = "Anna Berg")
  yearly <- subset(get_results(r46_hush(authorship_trends(papers)), "years"), indicator == "authors")
  expect_equal(yearly$value, rep(1, 4))
  expect_identical(.bb_near_years(c("2020", NA, "2020.5")), c(2020, NA, 2020.5))
  expect_identical(.bb_near_years(c(2021 - 1e-10, Inf)), c(2021, Inf))
})

test_that("field_descriptives() counts no author for a missing byline and no repeat for a missing label", {
  described <- as.data.frame(field_descriptives(data.frame(PY = 2020:2023, AU = c("A; B", NA, "A; B", "A; C"))))
  expect_equal(subset(described, measure == "Single-authored papers")$value, 0)
  expect_equal(subset(described, measure == "Authors per paper, mean")$value, 2)
  unlabelled <- data.frame(SR = c(NA, NA), CR = c("Smith J, 2019, J A, V1, P1", "Jones R, 2019, J B, V1, P2"))
  expect_equal(subset(as.data.frame(field_descriptives(unlabelled)), grepl("distinct", measure))$value, 2)
  # No byline at all: no row on the authors, and no warning.
  expect_no_warning(none <- as.data.frame(field_descriptives(data.frame(PY = 2020:2021, AU = NA_character_))))
  expect_false("Authors" %in% none$section)
})

test_that("the names of the map are UTF-8 whatever the locale the package is loaded in", {
  accented <- grepl("[^ -~]", names(.bb_map_names), useBytes = TRUE)
  expect_identical(sum(accented), 2L)
  expect_identical(Encoding(names(.bb_map_names)[accented]), c("UTF-8", "UTF-8"))
  expect_identical(.bb_country_key(c("T\u00dcRK\u0130YE", "Turkey", "Chile")), c("TURKEY", "TURKEY", "CHILE"))
})

test_that("a field without entries gives empty tables, and the report keeps its other parts", {
  papers <- data.frame(year = 2020:2023, keywords = NA_character_, journal = c("A", "A", "B", "C"),
                       authors = "Anna Berg", cited_by_count = c(1, 2, 3, 4))
  expect_identical(nrow(as.data.frame(keyword_trends(papers))), 0L)
  expect_identical(nrow(as.data.frame(keyword_trends(papers[c("year", "keywords")]))), 0L)
  expect_no_warning(spread <- keyword_distribution(papers))
  expect_identical(nrow(as.data.frame(spread)), 0L)
  expect_true(is.na(subset(get_results(spread, "summary"), measure == "max")$value))
  expect_error(plot(keyword_thresholds(papers)), class = "scientometrics_no_figure")
  report <- suppressWarnings(r46_hush(data_descriptives(papers, seed = 1)), classes = "scientometrics_no_converge")
  expect_true(all(c("corpus", "sources", "keywords") %in% names(report)))
  # Papers without a citation count: no distribution and no figure, and no warning of base R.
  uncounted <- data.frame(SR = c("a", "b"), PY = 2020, TC = NA_real_)
  expect_no_warning(r46_hush(citation_distribution(uncounted)))
  expect_error(plot(citation_ranking(uncounted, current_year = 2021)), class = "scientometrics_no_figure")
})

test_that("an empty or blank cell is no source and no document type", {
  papers <- data.frame(SO = c("J", "", " "), DT = c("", "Article", "Article"), PY = 2020:2022, TC = c(1, 1, 1))
  expect_identical(as.data.frame(source_descriptives(papers))$name, "J")
  types <- as.data.frame(type_descriptives(papers))
  expect_identical(types$name, "Article")
  expect_equal(types$papers, 2)
  expect_identical(as.data.frame(source_hindex(papers, current_year = 2022))$name, "J")
  # Mixed case, where the spellings are joined.
  expect_identical(.bb_one_spelling(c("", "Ab", "AB", "Ab", NA)), c("", "Ab", "Ab", "Ab", NA))
})

test_that("the growth models refuse an infinite year, and the life cycle a fractional one, by class", {
  expect_error(field_growth(data.frame(PY = c(2020, 2021, Inf))), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(data.frame(PY = c(2020, 2021, Inf))), class = "scientometrics_bad_input")
  expect_error(field_lifecycle(data.frame(PY = c(2020:2024, 2021.5))), class = "scientometrics_bad_input")
})

test_that("a fit that does not converge gives its classed warning alone", {
  # One paper of the last of eight years alone: the odds ratio has no finite estimate.
  seen <- list()
  withCallingHandlers(.ft_proportion_trend(1:8, c(rep(0, 7), 1), rep(5, 8), 0.95), warning = \(w) {
    seen[[length(seen) + 1L]] <<- class(w)[1L]
    invokeRestart("muffleWarning")
  })
  expect_identical(seen, list("scientometrics_no_converge"))
})

test_that("the figure of authorship_joiners() for one gender draws the newcomers", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(AU = "Anna Berg", PY = 2020:2021, gender = "female")
  drawn <- plot(r46_hush(authorship_joiners(papers, gender = "female", burn_in = 0)))
  # New in 2020 (100%), known in 2021 (0%).
  expect_equal(ggplot2::layer_data(drawn, 2L)$y, c(100, 0))
})

test_that("gender_descriptives() refuses a seed that set.seed() does not take, without a warning", {
  papers <- data.frame(AU = "Anna Berg", gender = "female", TC = c(0, 2))
  expect_no_warning(expect_error(gender_descriptives(papers, seed = 2147483648), class = "scientometrics_bad_input"))
})

test_that("network_coupling() refuses an `n` that leaves no link", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  papers <- data.frame(id = c("A", "B"), year = 2020:2021, references = "X", cited_by_count = c(1, 2))
  expect_error(r46_hush(network_coupling(papers, label_field = NULL, n = 1, seed = 123)), class = "scientometrics_bad_input")
})

test_that("citation_normalised() finds the citations of tagged data by their tidy name", {
  papers <- data.frame(AU = "Anna Berg", PY = 2020, TC = 2, SR = "a")
  expect_equal(as.data.frame(citation_normalised(papers, citations = "cited_by_count"))$ncs_within_data, 1)
  expect_error(citation_normalised(papers, citations = "absent"), class = "scientometrics_bad_input")
})

test_that("the cited references have a figure, with their share of the papers", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(id = c("P1", "P2"), year = 2022:2023,
                       references = "TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)")
  drawn <- plot(reference_list(papers))
  expect_s3_class(drawn, "ggplot")
  expect_identical(drawn$data$label, "2 (100.0%)")
})

test_that("references kept as a list are counted one by one when they are the column", {
  papers <- data.frame(year = 2020:2021)
  papers$CR <- I(list(c("SMITH J, 2018, J A, V1, P1", "JONES R, 2019, J B, V1, P2"), "SMITH J, 2018, J A, V1, P1"))
  found <- as.data.frame(suppressMessages(keyword_descriptives(papers, column = "CR")))
  expect_equal(found$papers, c(2, 1))
})

test_that("gender_homophily(authors = ) keeps the rows asked for, with the same numbers", {
  papers <- data.frame(authors = c("Ann A; Eve E", "Bob B; Dan D", "Ann A; Bob B", "Eve E; Ida I"),
                       gender = c("female; female", "male; male", "female; male", "female; female"))
  run <- \(...) as.data.frame(suppressMessages(gender_homophily(papers, within = NULL, shuffle = "authors", permutations = 50,
                                                                bootstrap = 5, interval_shuffles = 0, seed = 1, ...)))
  all_rows <- suppressWarnings(run())
  one <- run(authors = "all")
  expect_identical(one$authors, "all")
  expect_equal(one$alpha, all_rows$alpha[1L])
  expect_equal(one$p_value, all_rows$p_value[1L])
  # Men: co-authors 1 and 0 of 1 (two papers with a man); women: 0, 1 and 0 (three papers with a woman).
  expect_equal(one$alpha, 1 / 2 - 1 / 3)
  expect_error(run(authors = "second"), class = "scientometrics_bad_input")
})
