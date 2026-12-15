# A corpus small enough to count by hand.
#   authors: KIM J on papers 1, 2, 3; LEE A on 1, 3; PARK S on 3; CHO M on 4  -> 7 appearances
#   sources: JOURNAL A on 1, 2, 4; JOURNAL B on 3
hand_papers <- function() {
  data.frame(
    SR = c("KIM J, 2020, A", "KIM J, 2020, A2", "LEE A, 2021, B", "CHO M, 2022, A"),
    AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
    SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
    PY = c(2020, 2020, 2021, 2022),
    TC = c(30, 10, 4, 0),
    DE = c("CHATBOT; LEARNING", "CHATBOT", NA, "LEARNING; TUTORING"),
    DT = c("ARTICLE", "ARTICLE", "REVIEW", "ARTICLE"),
    AU_CO = c("FINLAND;SPAIN", "FINLAND", "SPAIN;SPAIN", "FINLAND"),
    AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND"),
    stringsAsFactors = FALSE
  )
}
plain <- function(x) as.data.frame(x)
fixture <- function() readRDS(test_path("fixtures", "bibliometrix_reference.rds"))

# ---- hand-computed values ------------------------------------------------------

test_that("frequencies counts appearances and gives the shares", {
  top <- plain(.frequencies(hand_papers(), what = "authors"))
  expect_named(top, c("rank", "name", "papers", "percent_papers", "percent_total", "cumulative_percent",
                      "papers_fractional"))
  expect_identical(top$name[1:2], c("KIM J", "LEE A"))
  expect_setequal(top$name[3:4], c("CHO M", "PARK S"))
  expect_identical(top$papers, c(3L, 2L, 1L, 1L))
  expect_identical(top$rank, c(1L, 2L, 3L, 3L))
  expect_equal(top$percent_papers, 100 * c(3, 2, 1, 1) / 4)
  expect_equal(top$percent_total, 100 * c(3, 2, 1, 1) / 7)
  expect_equal(top$cumulative_percent, 100 * c(3, 5, 6, 7) / 7)
  # KIM J: 1/2 + 1 + 1/3; LEE A: 1/2 + 1/3.
  expect_equal(top$papers_fractional[1:2], c(1 / 2 + 1 + 1 / 3, 1 / 2 + 1 / 3))
  sources <- plain(.frequencies(hand_papers(), "sources"))
  expect_identical(sources$name, c("JOURNAL A", "JOURNAL B"))
  expect_identical(sources$papers, c(3L, 1L))
  expect_identical(nrow(plain(.frequencies(hand_papers(), what = "authors", n = 2))), 2L)
  expect_identical(nrow(plain(.frequencies(hand_papers(), what = "authors", n = Inf))), 4L)
})

test_that("thresholds counts the entries at or above each threshold", {
  held <- plain(.thresholds(hand_papers(), what = "authors", min_papers = c(3, 1, 2, 4)))
  expect_identical(held$min_papers, c(1, 2, 3, 4))
  expect_identical(held$entries, c(4L, 2L, 1L, 0L))
  expect_equal(held$percent_entries, c(100, 50, 25, 0))
  expect_identical(held$papers, c(7, 5, 3, 0))
  expect_equal(held$percent_total, 100 * c(7, 5, 3, 0) / 7)
})

test_that("concentration gives the Gini, the Herfindahl index and the top shares", {
  # Sources 3 and 1: Gini = (2 * (1 * 1 + 2 * 3)) / (2 * 4) - 3 / 2 = 0.25; HHI = 0.75^2 + 0.25^2.
  measures <- plain(.concentration(hand_papers(), "sources", share = c(0.5, 1)))
  value <- stats::setNames(measures$value, measures$measure)
  expect_identical(measures$measure, c("entries", "papers", "gini", "hhi", "effective_entries",
                                       "top_50_percent_share", "top_100_percent_share", "entries_for_half",
                                       "percent_entries_for_half"))
  expect_equal(value[["gini"]], 0.25)
  expect_equal(value[["hhi"]], 0.625)
  expect_equal(value[["effective_entries"]], 1.6)
  expect_equal(value[["top_50_percent_share"]], 75)
  expect_equal(value[["top_100_percent_share"]], 100)
  expect_equal(value[["entries_for_half"]], 1)
  expect_true(all(is.na(measures$conf_low)))
  # Equal counts: no concentration.
  even <- data.frame(SO = c("A", "B", "C", "D"))
  flat <- plain(.concentration(even, "sources"))
  expect_equal(flat$value[flat$measure == "gini"], 0)
  expect_equal(flat$value[flat$measure == "hhi"], 0.25)
})

test_that("a field without entries has counts of 0 and no concentration", {
  empty <- .bb_concentration(integer(), top = 0.1)
  expect_identical(unname(empty[c("entries", "papers")]), c(0, 0))
  expect_true(all(is.na(empty[setdiff(names(empty), c("entries", "papers"))])))
  measures <- plain(.concentration(data.frame(DE = c(NA_character_, NA)), what = "keywords"))
  expect_true(all(is.na(subset(measures, !measure %in% c("entries", "papers"))$value)))
  expect_identical(nrow(plain(.frequencies(data.frame(DE = c(NA_character_, NA)), what = "keywords"))), 0L)
})

test_that("bootstrap draws without an entry are named and left out; a repeated record is not a second paper", {
  sparse <- data.frame(DE = c("A", NA))
  # One paper names an entry: no pair of papers to compare, so no interval, and the table says why.
  ranged <- plain(.concentration(sparse, what = "keywords", boot = 30, seed = 5))
  expect_true(is.na(subset(ranged, measure == "hhi")$conf_low))
  papers <- data.frame(SR = c("p", "q", "r", "s"), DE = c("A; B", "A", "B; C", "A"))
  repeated <- rbind(papers, papers[1, ])
  expect_identical(plain(.concentration(repeated, what = "keywords", boot = 40, seed = 3)),
                   plain(.concentration(papers, what = "keywords", boot = 40, seed = 3)))
})

test_that("counts beyond the integer range do not overflow", {
  measured <- .bb_concentration(c(2000000000L, 2000000000L, 1L), top = 0.5)
  expect_false(anyNA(measured))
  expect_equal(measured[["papers"]], 4000000001)
})

test_that("dominance_factor follows Kumar and Kumar", {
  # KIM J leads paper 1 of his multi-authored papers 1 and 3; LEE A leads paper 3 of 1 and 3.
  factor <- plain(author_dominance(hand_papers()))
  expect_named(factor, c("author", "dominance_factor", "papers", "single_authored", "multi_authored",
                         "first_authored", "rank_papers", "rank_dominance"))
  expect_setequal(factor$author, c("KIM J", "LEE A"))
  kim <- subset(factor, author == "KIM J")
  expect_identical(c(kim$papers, kim$single_authored, kim$multi_authored, kim$first_authored), c(3L, 1L, 2L, 1L))
  expect_equal(kim$dominance_factor, 0.5)
  expect_equal(subset(factor, author == "LEE A")$dominance_factor, 0.5)
})

test_that("trends gives the annual production and the entries by year", {
  production <- plain(.trends(hand_papers()))
  expect_identical(production$year, c(2020L, 2021L, 2022L))
  expect_identical(production$papers, c(2L, 1L, 1L))
  expect_equal(production$percent, c(50, 25, 25))
  by_source <- plain(.trends(hand_papers(), what = "sources", n = 1))
  expect_identical(by_source$name, rep("JOURNAL A", 3L))
  expect_identical(by_source$papers, c(2L, 0L, 1L))
  expect_equal(by_source$percent, c(100, 0, 100))
  undated <- transform(hand_papers(), PY = c(2020, NA, 2021, 2022))
  expect_message(.trends(undated), "1 papers without a year")
  # More rows than can be made are refused, not attempted.
  wide <- data.frame(PY = c(1, 1e9), SO = c("A", "B"))
  expect_error(.trends(wide, what = "sources", n = Inf), class = "scientometrics_bad_input")
  expect_error(.trends(wide), class = "scientometrics_bad_input")
})

test_that("years and citations stored as factors are read by their labels", {
  papers <- transform(hand_papers(), PY = factor(PY), TC = factor(TC))
  expect_identical(plain(suppressMessages(.trends(papers))), plain(.trends(hand_papers())))
  expect_identical(plain(citation_ranking(papers, current_year = 2026)), plain(citation_ranking(hand_papers(), current_year = 2026)))
  expect_identical(plain(.frequencies(papers, "sources", span = c(2021, 2022))), plain(.frequencies(hand_papers(), "sources", span = c(2021, 2022))))
  expect_identical(plain(.frequencies(papers, "sources", every = 10)), plain(.frequencies(hand_papers(), "sources", every = 10)))
})

test_that("cited orders by citations and normalises by the year", {
  cited <- plain(citation_ranking(hand_papers(), current_year = 2026))
  expect_identical(cited$citations, c(30, 10, 4, 0))
  expect_equal(cited$citations_per_year, c(30 / 7, 10 / 7, 4 / 6, 0))
  # 2020 has 30 and 10: mean 20.
  expect_equal(cited$normalized_citations[1:3], c(1.5, 0.5, 1))
})

test_that("countries splits single- and multiple-country papers", {
  countries <- plain(country_collaboration(hand_papers()))
  finland <- subset(countries, country == "FINLAND")
  # Finland leads papers 1, 2, 4; paper 1 has two countries.
  expect_identical(c(finland$papers, finland$scp, finland$mcp), c(3L, 2L, 1L))
  expect_equal(finland$mcp_ratio, 1 / 3)
  expect_equal(finland$citations, 40)
  expect_equal(finland$citations_per_paper, 40 / 3)
  # Paper 3 names Spain twice: one country.
  expect_identical(subset(countries, country == "SPAIN")$scp, 1L)
  expect_equal(sum(countries$share), 1)
})

test_that(".describe() summarises the corpus, a section at a time", {
  described <- plain(.describe(hand_papers(), current_year = 2026))
  expect_named(described, c("section", "measure", "value", "percent"))
  expect_identical(unique(described$section),
                   c("Corpus", "Growth", "Authors", "Collaboration", "Content", "Citations", "Completeness"))
  value <- stats::setNames(described$value, described$measure)
  percent <- stats::setNames(described$percent, described$measure)
  # Hand-counted from the four papers: 2020, 2020, 2021, 2022.
  expect_equal(unname(value[c("Papers", "First year", "Last year", "Years with papers", "Median year", "Peak year")]),
               c(4, 2020, 2022, 3, 2020.5, 2020))
  expect_equal(c(value[["Papers in the peak year"]], percent[["Papers in the peak year"]]), c(2, 50))
  expect_equal(value[["Sources"]], 2)
  expect_equal(c(value[["Type: Article"]], percent[["Type: Article"]], percent[["Type: Review"]]), c(3, 75, 25))
  # Papers per year 2, 1, 1: median 1, mean 4/3 written as whole papers.
  expect_equal(unname(value[c("Papers per year, median", "Papers per year, mean")]), c(1, 1))
  # KIM J on three papers, LEE A on two, PARK S and CHO M on one; teams of 2, 1, 3 and 1.
  expect_equal(unname(value[c("Authors", "Authors per paper, mean", "Authors per paper, median", "Largest team")]),
               c(4, 7 / 4, 1.5, 3))
  expect_equal(c(value[["Single-authored papers"]], percent[["Single-authored papers"]]), c(2, 50))
  expect_equal(c(value[["Authors with one paper"]], percent[["Authors with one paper"]]), c(2, 50))
  # One paper of four has authors in two countries.
  expect_equal(unname(value[c("Countries (of all authors)", "Papers with a country",
                              "Papers with authors in several countries")]), c(2, 4, 1))
  expect_equal(percent[["Papers with authors in several countries"]], 25)
  # Three keywords, written five times on the three papers that have any.
  expect_equal(unname(value[c("Author keywords", "Author keywords per paper that has them, mean",
                              "Papers without author keywords")]),
               c(3, 5 / 3, 1))
  # Citations 30, 10, 4 and 0, at ages 7, 7, 6 and 5 in 2026.
  expect_equal(unname(value[c("Citations", "Citations per paper, mean", "Citations per paper, median")]), c(44, 11, 7))
  expect_equal(value[["Citations per paper per year since publication, mean"]], mean(c(30 / 7, 10 / 7, 4 / 6, 0)))
  expect_equal(c(value[["Uncited papers"]], percent[["Uncited papers"]]), c(1, 25))
  # Three papers with three citations or more each.
  expect_equal(value[["h-index of the corpus"]], 3)
  # The most cited tenth is one paper, with 30 of the 44 citations.
  expect_equal(c(value[["Citations of the most cited 10% of papers"]], percent[["Citations of the most cited 10% of papers"]]),
               c(30, 100 * 30 / 44))
  expect_equal(c(value[["Papers with author keywords"]], percent[["Papers with author keywords"]]), c(3, 75))
  # Invariant: a share is never above a hundred, and a count of papers never above the papers.
  expect_true(all(described$percent <= 100, na.rm = TRUE))
  counted <- startsWith(described$measure, "Papers with") | described$section == "Completeness"
  expect_true(all(described$value[counted] <= 4))
  # A field the data does not have has no rows, and no section of its own.
  bare <- plain(.describe(data.frame(SO = "A")))
  expect_false("Authors" %in% bare$section)
  expect_equal(bare$value[bare$measure == "Papers"], 1)
})

test_that("a paper dated after the current year has no citations per year, and is counted", {
  ahead <- hand_papers()
  ahead$PY[4] <- 2030
  expect_message(described <- .describe(ahead, current_year = 2026), "1 papers are dated after 2026")
  value <- stats::setNames(plain(described)$value, plain(described)$measure)
  expect_true(is.finite(value[["Citations per paper per year since publication, mean"]]))
  expect_equal(value[["Citations per paper per year since publication, mean"]], mean(c(30 / 7, 10 / 7, 4 / 6)))
})

# ---- equivalence with bibliometrix ---------------------------------------------

test_that("the counts are those of bibliometrix::biblioAnalysis()", {
  reference <- fixture()
  fields <- c("sources", "authors", "institutions", "keywords", "keywords_plus", "countries", "document_types")
  for_field <- function(what) {
    ours <- plain(.frequencies(reference$M, what = what, n = Inf))
    theirs <- reference$expected[[what]]
    expect_setequal(ours$name, theirs$name)
    expect_identical(ours$papers[match(theirs$name, ours$name)], theirs$papers)
    expect_false(is.unsorted(rev(ours$papers)))
  }
  invisible(lapply(fields, for_field))
  authors <- plain(.frequencies(reference$M, what = "authors", n = Inf))
  fractional <- reference$expected$authors_fractional
  expect_equal(authors$papers_fractional[match(fractional$name, authors$name)], fractional$papers_fractional,
               tolerance = 1e-12)
})

test_that("the main information is that of bibliometrix's summary()", {
  reference <- fixture()
  described <- plain(suppressMessages(.describe(reference$M, current_year = reference$current_year)))
  value <- stats::setNames(described$value, described$measure)
  main <- reference$expected$main
  # The measures the two summaries share, under the name each gives them.
  shared <- c(documents = "Papers", timespan_start = "First year", timespan_end = "Last year", sources = "Sources",
              authors = "Authors", single_authored_documents = "Single-authored papers",
              coauthors_per_document = "Authors per paper, mean", citations_per_document = "Citations per paper, mean",
              author_keywords = "Author keywords", keywords_plus = "Keywords Plus")
  expect_equal(unname(value[shared]), unname(main[names(shared)]), tolerance = 1e-12)
  types <- reference$expected$document_types
  expect_equal(unname(value[sprintf("Type: %s", .bb_sentence(tolower(types$name)))]), as.numeric(types$papers))
  production <- plain(.trends(reference$M))
  expect_equal(production[c("year", "papers")], reference$expected$production, ignore_attr = TRUE)
})

test_that("the cited papers, countries and dominance factors are those of bibliometrix", {
  reference <- fixture()
  cited <- plain(citation_ranking(reference$M, n = Inf, current_year = reference$current_year))
  expect_identical(cited$citations, reference$expected$cited$citations)
  theirs <- reference$expected$cited
  expect_equal(cited$normalized_citations[match(theirs$doi, cited$doi)],
               theirs$normalized_citations[match(theirs$doi, theirs$doi)], tolerance = 1e-12)
  countries <- plain(country_collaboration(reference$M, n = Inf))
  country <- reference$expected$country
  shared <- c("papers", "share", "scp", "mcp", "mcp_ratio", "citations", "citations_per_paper")
  expect_setequal(countries$country, country$country)
  expect_equal(countries[match(country$country, countries$country), shared], country[shared],
               tolerance = 1e-12, ignore_attr = TRUE)
  theirs <- reference$expected$dominance
  ours <- plain(author_dominance(reference$M, n = nrow(theirs)))
  expect_setequal(ours$author, theirs$author)
  expect_equal(ours[match(theirs$author, ours$author), names(theirs)], theirs, tolerance = 1e-12, ignore_attr = TRUE)
})

test_that("in one session the tables are bibliometrix's, order included", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  reference <- fixture()
  analysed <- bibliometrix::biblioAnalysis(reference$M)
  same_table <- function(what, theirs) {
    ours <- plain(.frequencies(reference$M, what = what, n = Inf))
    expect_identical(ours$name, names(theirs))
    expect_identical(ours$papers, as.vector(unclass(theirs)))
  }
  same_table("sources", analysed$Sources)
  same_table("authors", analysed$Authors)
  same_table("institutions", analysed$Affiliations)
  same_table("keywords", analysed$DE)
  same_table("countries", analysed$Countries)
})

# ---- laws, indices, collaboration, growth --------------------------------------

test_that("distribution gives the frequency of each count and its summary", {
  # Authors with 3, 2, 1, 1 papers.
  spread <- .distribution(hand_papers(), "authors")
  expect_identical(plain(spread)$value, c(1L, 2L, 3L))
  expect_identical(plain(spread)$count, c(2L, 1L, 1L))
  expect_equal(plain(spread)$percent, c(50, 25, 25))
  expect_equal(plain(spread)$cumulative_percent, c(50, 75, 100))
  statistics <- as.data.frame(spread, table = "summary")
  value <- stats::setNames(statistics$value, statistics$measure)
  expect_equal(value[c("n", "mean", "median", "max")], c(n = 4, mean = 7 / 4, median = 1.5, max = 3))
  cited <- plain(.distribution(hand_papers(), what = "citations"))
  expect_identical(cited$value, c(0, 4, 10, 30))
  expect_message(.distribution(transform(hand_papers(), TC = c(1, NA, 2, 3)), what = "citations"),
                 "1 papers without a citation count")
  expect_error(as.data.frame(spread, table = "nothing"), class = "scientometrics_bad_input")
})

test_that("hindex follows Hirsch and Egghe", {
  # KIM J: 30, 10, 4 -> h = 3 (three papers with at least 3), g = 3 (44 >= 9, and only 3 papers).
  # LEE A: 30, 4 -> h = 2, g = 2.
  indices <- plain(.hindex(hand_papers(), current_year = 2026))
  kim <- subset(indices, name == "KIM J")
  expect_identical(c(kim$h_index, kim$g_index), c(3L, 3L))
  expect_equal(c(kim$citations, kim$papers, kim$first_year), c(44, 3, 2020))
  expect_equal(kim$m_index, 3 / 7)
  lee <- subset(indices, name == "LEE A")
  expect_identical(c(lee$h_index, lee$g_index), c(2L, 2L))
  # CHO M has one uncited paper: kept, with index 0.
  expect_identical(subset(indices, name == "CHO M")$h_index, 0L)
  expect_identical(indices$name[1], "KIM J")
  sources <- plain(.hindex(hand_papers(), what = "sources", current_year = 2026))
  # JOURNAL A: 30, 10, 0 -> h = 2.
  expect_identical(subset(sources, name == "JOURNAL A")$h_index, 2L)
})

test_that("the power-law exponent is found by maximum likelihood", {
  expect_equal(.bb_zeta(2), pi^2 / 6, tolerance = 1e-10)
  expect_equal(.bb_zeta(4), pi^4 / 90, tolerance = 1e-10)
  # Counts drawn from a discrete power law with exponent 2.5.
  set.seed(42)
  support <- seq_len(5000)
  drawn <- sample(support, 20000, replace = TRUE, prob = support^-2.5)
  fitted <- .bb_power_law(drawn, 0.95)
  expect_equal(fitted[["estimate"]], 2.5, tolerance = 0.02)
  expect_lt(fitted[["low"]], 2.5)
  expect_gt(fitted[["high"]], 2.5)
  # Invariant: the order of the counts does not matter.
  expect_equal(.bb_power_law(rev(drawn), 0.95), fitted)
  # Nearly every author with one paper: the exponent passes 20 and is still found.
  # One author with two papers among n: the maximum is near log2(n).
  steep <- .bb_power_law(c(2L, rep(1L, 2^22 - 1L)), 0.95)
  expect_equal(steep[["estimate"]], 22, tolerance = 0.01)
  expect_false(is.na(steep[["low"]]))
})

test_that("fit_lotka gives the productivity table and both exponents", {
  law <- authorship_lotka(hand_papers(), seed = 1)
  main <- plain(law)
  expect_identical(main$papers_written, c(1L, 2L, 3L))
  expect_identical(main$authors, c(2L, 1L, 1L))
  expect_equal(sum(main$theoretical), 1)
  expect_equal(sum(main$fitted), 1)
  fit <- as.data.frame(law, table = "fit")
  # One row per statistic, the interval of the maximum-likelihood exponent in two rows after it.
  expect_named(fit, c("measure", "value"))
  expect_identical(tail(fit$measure, 3L), c("beta_mle", "beta_mle_low", "beta_mle_high"))
  expect_false(anyNA(tail(fit$value, 3L)))
  expect_error(authorship_lotka(data.frame(AU = c("A", "B")), seed = 1), class = "scientometrics_bad_input")
})

test_that("fit_bradford cuts the sources into three zones", {
  papers <- data.frame(SO = c(rep("A", 6), rep("B", 3), "C", "D", "E"))
  core <- source_bradford(papers)
  main <- plain(core)
  expect_identical(main$papers, c(6, 3, 1, 1, 1))
  expect_identical(main$cumulative_papers, c(6, 9, 10, 11, 12))
  # A third of 12 papers is 4: no source stays under it, so the first alone is the core;
  # two thirds is 8: one source stays under it, so zone 2 ends at the second.
  expect_identical(main$zone, c("Zone 1", "Zone 2", "Zone 3", "Zone 3", "Zone 3"))
  zones <- as.data.frame(core, table = "zones")
  expect_identical(zones$sources, c(1L, 1L, 3L))
  expect_equal(zones$percent_papers, 100 * c(6, 3, 3) / 12)
  fit <- as.data.frame(core, table = "fit")
  expect_equal(subset(fit, measure == "multiplier")$value, (1 / 1 + 3 / 1) / 2)
  # A core that already holds two thirds of the papers stays the core.
  expect_identical(plain(source_bradford(data.frame(SO = c("A", "A", "A", "B"))))$zone, c("Zone 1", "Zone 3"))
  expect_error(source_bradford(data.frame(SO = "A")), class = "scientometrics_bad_input")
})

test_that("collaboration gives the indicators in all and by year", {
  shared <- plain(authorship_collaboration(hand_papers()))
  all_years <- subset(shared, period == "all")
  # Papers with 2, 1, 3, 1 authors.
  expect_identical(c(all_years$papers, all_years$single_authored, all_years$multi_authored), c(4L, 2L, 2L))
  expect_equal(all_years$authors_per_paper, 7 / 4)
  expect_equal(all_years$degree_of_collaboration, 0.5)
  expect_equal(all_years$collaboration_coefficient, 1 - (1 / 2 + 1 + 1 / 3 + 1) / 4)
  # Four distinct authors: the coefficient times 4 / (4 - 1).
  expect_equal(all_years$modified_coefficient, (1 - (1 / 2 + 1 + 1 / 3 + 1) / 4) * 4 / 3)
  # Every author on every paper is full collaboration: the modified coefficient is 1.
  together <- plain(authorship_collaboration(data.frame(AU = rep("A;B;C", 2))))
  expect_equal(together$collaboration_coefficient, 2 / 3)
  expect_equal(together$modified_coefficient, 1)
  expect_true(is.na(plain(authorship_collaboration(data.frame(AU = c("A", "A"))))$modified_coefficient))
  # A missing author list is no author: left out, never a single-authored paper.
  expect_message(gapped <- plain(authorship_collaboration(data.frame(AU = c("A;B", "A", "B", NA)))), "1 papers without authors")
  expect_identical(c(gapped$papers, gapped$single_authored, gapped$multi_authored), c(3L, 2L, 1L))
  expect_gte(gapped$collaboration_index, 0)
  # Four authors, two of them lead the single-authored papers.
  expect_equal(all_years$collaboration_index, (4 - 2) / 2)
  expect_identical(shared$period, c("all", "2020", "2021", "2022"))
  expect_true(is.na(subset(shared, period == "2022")$collaboration_index))
  expect_identical(nrow(plain(authorship_collaboration(hand_papers(), year = NULL))), 1L)
})

test_that("the average annual growth rate is the mean of the yearly changes", {
  # 2, 4, 3, 6 papers: +100%, -25%, +100% -> mean 58.33.
  papers <- data.frame(PY = rep(2020:2023, times = c(2, 4, 3, 6)))
  average <- .bb_average_growth(.bb_per_year(papers$PY))
  expect_equal(average[["value"]], (100 - 25 + 100) / 3)
  expect_equal(average[["changes"]], 3)
  spread <- stats::qt(0.975, 2) * stats::sd(c(100, -25, 100)) / sqrt(3)
  expect_equal(c(average[["low"]], average[["high"]]), (100 - 25 + 100) / 3 + c(-spread, spread))
  measures <- plain(field_growth(papers))
  expect_equal(subset(measures, measure == "average_growth_percent")$value, (100 - 25 + 100) / 3)
  # A year without papers: the change out of it has no percentage and is left out.
  gapped <- .bb_average_growth(.bb_per_year(rep(c(2020, 2021, 2023, 2024), times = c(2, 4, 3, 6))))
  # 2 -> 4 (+100), 4 -> 0 (-100), 0 -> 3 (left out), 3 -> 6 (+100).
  expect_equal(gapped[["value"]], 100 / 3)
  expect_equal(gapped[["changes"]], 3)
  # Constant growth of 20% a year gives 20, whatever the level.
  steady <- rep(2010:2016, times = 1000 * 1.2^(0:6))
  expect_equal(.bb_average_growth(.bb_per_year(steady))[["value"]], 20, tolerance = 1e-3)
  expect_true(is.na(.bb_average_growth(.bb_per_year(c(2020, 2020)))[["value"]]))
  expect_identical(.bb_per_year(c(2020, 2022, 2022, NA)), c(1L, 0L, 2L))
})

test_that("growth recovers a known growth rate", {
  # Counts that grow by exactly 20% a year.
  years <- 2010:2024
  counts <- round(50 * 1.2^(years - 2010))
  grown <- field_growth(data.frame(PY = rep(years, times = counts)))
  measures <- plain(grown)
  rate <- subset(measures, measure == "growth_percent_per_year")
  expect_equal(rate$value, 20, tolerance = 0.01)
  expect_lt(rate$conf_low, 20)
  expect_gt(rate$conf_high, 20)
  expect_equal(subset(measures, measure == "doubling_time_years")$value, log(2) / log(1.2), tolerance = 0.01)
  curve <- as.data.frame(grown, table = "fitted")
  expect_identical(curve$papers, as.integer(counts))
  # Without the last year the fit covers one year fewer.
  expect_identical(nrow(as.data.frame(field_growth(data.frame(PY = rep(years, times = counts)), drop_last = TRUE),
                                      table = "fitted")), length(years) - 1L)
  # The average rate is taken over the same years as the fit: 1, 2, 0 papers -> +100% and -100%.
  trimmed <- field_growth(data.frame(PY = c(2020, 2021, 2021, 2023)), drop_last = TRUE)
  expect_identical(as.data.frame(trimmed, table = "fitted")$papers, c(1L, 2L, 0L))
  expect_equal(subset(plain(trimmed), measure == "average_growth_percent")$value, 0)
  # No growth: an interval that reaches no doubling at all.
  flat <- plain(field_growth(data.frame(PY = rep(2010:2019, each = 5))))
  expect_identical(subset(flat, measure == "doubling_time_years")$conf_high, Inf)
  expect_error(field_growth(data.frame(PY = c(2020, 2021))), class = "scientometrics_bad_input")
})

test_that("the laws and indices are those of bibliometrix", {
  skip_on_cran()
  reference <- fixture()
  laws <- reference$expected$laws
  law <- authorship_lotka(reference$M, seed = 1)
  expect_equal(plain(law)[names(laws$lotka)], laws$lotka, tolerance = 1e-12, ignore_attr = TRUE)
  fit <- as.data.frame(law, table = "fit")
  # The regression is that of bibliometrix; its two-sample tests of fit are not reproduced (see ?authorship_lotka).
  regression <- setdiff(names(laws$lotka_fit), grep("^ks_", names(laws$lotka_fit), value = TRUE))
  expect_equal(stats::setNames(fit$value, fit$measure)[regression], laws$lotka_fit[regression], tolerance = 1e-10)
  core <- source_bradford(reference$M)
  main <- plain(core)
  expect_setequal(main$source, laws$bradford$source)
  expect_equal(main$papers[match(laws$bradford$source, main$source)], laws$bradford$papers)
  expect_equal(main$cumulative_papers, laws$bradford$cumulative_papers)
  expect_identical(main$zone, laws$bradford$zone)
  fit <- as.data.frame(core, table = "fit")
  # The line and the multiplier are those of bibliometrix; its two-sample test is not reproduced.
  shared <- intersect(fit$measure, names(laws$bradford_fit))
  expect_setequal(shared, c("intercept", "slope", "r_squared", "multiplier"))
  expect_equal(stats::setNames(fit$value, fit$measure)[shared], laws$bradford_fit[shared], tolerance = 1e-10)
  for_index <- function(what, theirs) {
    ours <- plain(.hindex(reference$M, what = what, n = Inf, current_year = reference$current_year))
    expect_true(all(theirs$name %in% ours$name))
    matched <- ours[match(theirs$name, ours$name), names(theirs)]
    # An author written twice on one byline has that paper once here and twice in bibliometrix: the authors of
    # such bylines are compared apart, and have no more papers here than there.
    bylines <- lapply(strsplit(gsub("\\s+", " ", gsub(",", " ", as.character(reference$M$AU), fixed = TRUE)), ";"), trimws)
    twice <- if (what == "authors") unique(unlist(lapply(bylines, \(names) names[duplicated(names)]))) else character()
    same <- !theirs$name %in% twice
    expect_equal(as.list(matched[same, ]), as.list(theirs[same, ]), tolerance = 1e-12)
    expect_true(all(matched$h_index[!same] <= theirs$h_index[!same]))
    # bibliometrix leaves out the entries without any citation; here they have index 0.
    expect_true(all(subset(ours, !name %in% theirs$name)$h_index == 0L))
  }
  for_index("authors", laws$hindex_authors)
  for_index("sources", laws$hindex_sources)
  shared <- plain(authorship_collaboration(reference$M))
  expect_equal(subset(shared, period == "all")$collaboration_index, laws$collaboration_index, tolerance = 1e-12)
  growth <- plain(field_growth(reference$M))
  expect_equal(subset(growth, measure == "cagr_percent")$value, reference$expected$main[["annual_growth_rate"]])
})

# ---- data_descriptives(): everything at once ----------------------------------------------

test_that("data_descriptives() returns every table, each equal to its own verb", {
  skip_on_cran()
  reference <- fixture()
  expect_message(report <- data_descriptives(subset(hand_papers(), select = -AU_CO), current_year = 2026, seed = 1), "1 table\\(s\\) left out")
  expect_s3_class(report, "scientometrics_analysis")
  full <- suppressMessages(data_descriptives(reference$M, current_year = reference$current_year, seed = 1))
  listed <- summary(full)
  expect_named(listed, c("part", "table", "result", "what", "rows", "title"))
  expect_true(all(c("describe", "production", "growth", "collaboration", "cited", "countries", "lotka", "bradford",
                    "dominance_factor", "hindex_authors", "hindex_sources", "distribution_citations", "frequencies_sources",
                    "thresholds_authors", "concentration_keywords", "distribution_institutions", "trends_countries") %in%
                    listed$table))
  expect_identical(as.data.frame(full),
                   plain(.describe(reference$M, current_year = reference$current_year)))
  expect_identical(as.data.frame(full, table = "frequencies_authors"), plain(.frequencies(reference$M, what = "authors")))
  expect_identical(as.data.frame(full, table = "thresholds_keywords"),
                   plain(.thresholds(reference$M, what = "keywords")))
  expect_identical(as.data.frame(full, table = "concentration_sources"), plain(.concentration(reference$M, "sources")))
  expect_identical(as.data.frame(full, table = "trends_sources"),
                   suppressMessages(plain(.trends(reference$M, what = "sources"))))
  expect_identical(as.data.frame(full, table = "hindex_authors"),
                   plain(.hindex(reference$M, current_year = reference$current_year)))
  only <- suppressMessages(data_descriptives(reference$M, fields = "sources", current_year = reference$current_year, seed = 1))
  expect_false(any(grepl("_authors$", setdiff(summary(only)$table, "hindex_authors"))))
  expect_output(print(full), "Analysis of 401 papers")
  expect_s3_class(plot(full, table = "bradford"), "ggplot")
  expect_error(as.data.frame(full, table = "nothing"), class = "scientometrics_bad_input")
  expect_error(data_descriptives(reference$M, fields = "nothing", seed = 1), class = "scientometrics_bad_input")
  expect_error(data_descriptives(reference$M, cores = 0, seed = 1), class = "scientometrics_bad_input")
  # A bad argument stops the report; it is not a table "left out".
  expect_error(data_descriptives(reference$M, min_papers = 0, seed = 1), class = "scientometrics_bad_input")
  expect_error(data_descriptives(reference$M, share = 2, seed = 1), class = "scientometrics_bad_input")
  expect_error(data_descriptives(reference$M, every = Inf, seed = 1), class = "scientometrics_bad_input")
  expect_error(.bb_delivered(list(1, NULL)), class = "scientometrics_parallel_failed")
  skip_on_os("windows")
  two <- suppressMessages(data_descriptives(reference$M, current_year = reference$current_year, cores = 2, seed = 1))
  expect_identical(lapply(two, as.data.frame), lapply(full, as.data.frame))
})

test_that("trends carry the rank within the year and the citations per paper", {
  followed <- plain(.trends(hand_papers(), what = "authors", n = 2))
  kim <- subset(followed, name == "KIM J")
  # KIM J: 2020 papers 1 and 2 (30 and 10 citations), 2021 paper 3 (4), none in 2022.
  expect_identical(kim$papers, c(2L, 1L, 0L))
  expect_equal(kim$citations_per_paper, c(20, 4, NA))
  expect_identical(kim$rank, c(1L, 1L, NA))
  production <- plain(.trends(hand_papers()))
  expect_equal(production$citations_per_paper, c(20, 4, 0))
})

# ---- span: a range of years -----------------------------------------------------

test_that("span gives the result of the same call on the papers of those years", {
  skip_on_cran()
  reference <- fixture()
  inside <- subset(reference$M, !is.na(PY) & PY >= 2015 & PY <= 2020)
  year_now <- reference$current_year
  expect_identical(plain(.frequencies(reference$M, what = "authors", span = c(2015, 2020))),
                   plain(.frequencies(inside, what = "authors")))
  expect_identical(plain(.describe(reference$M, current_year = year_now, span = c(2015, 2020))),
                   plain(.describe(inside, current_year = year_now)))
  expect_identical(plain(.thresholds(reference$M, "sources", span = c(2015, 2020))), plain(.thresholds(inside, "sources")))
  expect_identical(plain(.concentration(reference$M, "sources", span = c(2015, 2020))), plain(.concentration(inside, "sources")))
  expect_identical(plain(.distribution(reference$M, "authors", span = c(2015, 2020))), plain(.distribution(inside, "authors")))
  expect_identical(plain(author_dominance(reference$M, span = c(2015, 2020))),
                   plain(author_dominance(inside)))
  expect_identical(plain(citation_ranking(reference$M, current_year = year_now, span = c(2015, 2020))),
                   plain(citation_ranking(inside, current_year = year_now)))
  expect_identical(plain(country_collaboration(reference$M, span = c(2015, 2020))), plain(country_collaboration(inside)))
  expect_identical(plain(authorship_lotka(reference$M, span = c(2015, 2020), seed = 1)), plain(authorship_lotka(inside, seed = 1)))
  expect_identical(plain(source_bradford(reference$M, span = c(2015, 2020))), plain(source_bradford(inside)))
  expect_identical(plain(.hindex(reference$M, current_year = year_now, span = c(2015, 2020))),
                   plain(.hindex(inside, current_year = year_now)))
  expect_identical(plain(authorship_collaboration(reference$M, span = c(2015, 2020))), plain(authorship_collaboration(inside)))
  expect_identical(plain(field_growth(reference$M, span = c(2015, 2020))), plain(field_growth(inside)))
  expect_identical(range(plain(.trends(reference$M, span = c(2015, 2020)))$year), c(2015L, 2020L))
  report <- suppressMessages(data_descriptives(reference$M, current_year = year_now, span = c(2015, 2020), seed = 1))
  expect_identical(as.data.frame(report, table = "frequencies_keywords"), plain(.frequencies(inside, what = "keywords")))
  expect_output(print(report), sprintf("%d papers", nrow(inside)))
  # An open end, and the whole range, change nothing they should not.
  expect_identical(range(plain(.trends(reference$M, span = c(2020, NA)))$year), c(2020L, 2025L))
  dated <- subset(reference$M, !is.na(PY))
  expect_identical(plain(.frequencies(reference$M, "sources", span = c(NA, NA))), plain(.frequencies(dated, "sources")))
  expect_error(.frequencies(reference$M, "sources", span = 2015), class = "scientometrics_bad_input")
  expect_error(.frequencies(reference$M, "sources", span = c(2020, 2015)), class = "scientometrics_bad_input")
  expect_error(.frequencies(reference$M, "sources", span = c("2015", "2020")), class = "scientometrics_bad_input")
  expect_error(.frequencies(reference$M, "sources", span = c(1900, 1950)), class = "scientometrics_bad_input")
  expect_error(.frequencies(data.frame(SO = "A"), span = c(2015, 2020)), class = "scientometrics_bad_input")
})

# ---- every: one table per period ------------------------------------------------

test_that("every gives each period the result of the same call on its papers", {
  skip_on_cran()
  reference <- fixture()
  year_now <- reference$current_year
  decade <- subset(reference$M, !is.na(PY) & PY >= 2010 & PY <= 2019)
  of_decade <- function(result) {
    one <- subset(plain(result), period == "2010-2019", select = -period)
    rownames(one) <- NULL
    one
  }
  by_decade <- .frequencies(reference$M, what = "authors", n = 5, every = 10)
  expect_identical(names(plain(by_decade))[1], "period")
  # Decades on the grid, named by the years of the data (2008 to 2025) they hold.
  expect_identical(unique(plain(by_decade)$period), c("2008-2009", "2010-2019", "2020-2025"))
  expect_identical(of_decade(by_decade), plain(.frequencies(decade, what = "authors", n = 5)))
  expect_identical(of_decade(.describe(reference$M, current_year = year_now, every = 10)),
                   plain(.describe(decade, current_year = year_now)))
  expect_identical(of_decade(.thresholds(reference$M, "sources", every = 10)), plain(.thresholds(decade, "sources")))
  expect_identical(of_decade(.concentration(reference$M, "sources", every = 10)), plain(.concentration(decade, "sources")))
  expect_identical(of_decade(.distribution(reference$M, "authors", every = 10)), plain(.distribution(decade, "authors")))
  expect_identical(of_decade(citation_ranking(reference$M, n = 5, current_year = year_now, every = 10)),
                   plain(citation_ranking(decade, n = 5, current_year = year_now)))
  expect_identical(of_decade(country_collaboration(reference$M, n = 5, every = 10)), plain(country_collaboration(decade, n = 5)))
  expect_identical(of_decade(.hindex(reference$M, n = 5, current_year = year_now, every = 10)),
                   plain(.hindex(decade, n = 5, current_year = year_now)))
  expect_identical(of_decade(author_dominance(reference$M, n = 5, every = 10)),
                   plain(author_dominance(decade, n = 5)))
  # The second tables are stacked by period too.
  statistics <- as.data.frame(.distribution(reference$M, "authors", every = 10), table = "summary")
  expect_identical(names(statistics), c("period", "measure", "value"))
  # Periods of 5 years start at multiples of 5; of 1 year they are the years.
  expect_true(all(c("2010-2014", "2015-2019") %in% plain(.frequencies(reference$M, "sources", n = 1, every = 5))$period))
  expect_identical(plain(.frequencies(reference$M, "sources", n = 1, every = 1, span = c(2019, 2020)))$period, c("2019", "2020"))
  # Invariant: the periods together hold every dated paper.
  dated <- sum(!is.na(reference$M$PY))
  documents <- subset(plain(.describe(reference$M, every = 10, references = FALSE)), measure == "Papers")
  expect_equal(sum(documents$value), dated)
  report <- suppressMessages(data_descriptives(reference$M, fields = "sources", current_year = year_now, every = 10, seed = 1))
  expect_true(all(c("periods_describe", "periods_frequencies_sources") %in% summary(report)$table))
  expect_identical(as.data.frame(report, table = "periods_frequencies_sources"),
                   plain(.frequencies(reference$M, what = "sources", every = 10)))
  periodic <- list(by_decade, .describe(reference$M, every = 10, references = FALSE),
                   .thresholds(reference$M, "sources", every = 10), .concentration(reference$M, "sources", every = 10),
                   .distribution(reference$M, "authors", every = 10), country_collaboration(reference$M, n = 3, every = 10),
                   citation_ranking(reference$M, n = 3, every = 10), .hindex(reference$M, n = 3, every = 10))
  invisible(lapply(periodic, function(result) expect_s3_class(plot(result), "ggplot")))
  # Periods in which a table is empty keep its columns.
  none <- author_dominance(data.frame(PY = c(2020, 2021), AU = c("A", "B")), every = 1)
  expect_identical(nrow(plain(none)), 0L)
  expect_identical(names(plain(none))[1:2], c("period", "author"))
  expect_error(plot(none), class = "scientometrics_bad_input")
  expect_error(.frequencies(reference$M, "sources", every = Inf), class = "scientometrics_bad_input")
  expect_error(.frequencies(reference$M, "sources", every = 0), class = "scientometrics_bad_input")
  expect_error(.frequencies(reference$M, "sources", every = 2.5), class = "scientometrics_bad_input")
  expect_error(.frequencies(data.frame(SO = "A"), every = 10), class = "scientometrics_bad_input")
})

# ---- invariants ----------------------------------------------------------------

test_that("the order of the papers changes nothing, and the shares add up", {
  reference <- fixture()
  set.seed(11)
  shuffled <- reference$M[sample(nrow(reference$M)), ]
  # Keywords and countries are counted over distinct SR, and which copy of a
  # repeated record is kept depends on the order: compare the fields that are not.
  for_field <- function(what) {
    expect_identical(plain(.frequencies(shuffled, what = what, n = Inf)),
                     plain(.frequencies(reference$M, what = what, n = Inf)))
  }
  invisible(lapply(c("sources", "institutions", "document_types"), for_field))
  expect_equal(plain(.concentration(shuffled, what = "authors")), plain(.concentration(reference$M, what = "authors")))
  all_authors <- plain(.frequencies(reference$M, what = "authors", n = Inf))
  expect_equal(sum(all_authors$percent_total), 100)
  expect_equal(all_authors$cumulative_percent[nrow(all_authors)], 100)
  expect_equal(sum(all_authors$papers_fractional), nrow(reference$M))
  thresholds <- plain(.thresholds(reference$M, what = "keywords"))
  expect_false(is.unsorted(rev(thresholds$entries)))
  expect_false(is.unsorted(rev(thresholds$papers)))
  expect_equal(thresholds$percent_total[1], 100)
})

test_that("the concentration measures stay in their range and do not depend on the scale", {
  set.seed(3)
  counts <- rgeom(500, 0.05) + 1L
  measured <- .bb_concentration(counts, top = c(0.01, 0.1))
  expect_gte(measured[["gini"]], 0)
  expect_lt(measured[["gini"]], 1)
  expect_gte(measured[["hhi"]], 1 / 500)
  expect_lte(measured[["hhi"]], 1)
  tripled <- .bb_concentration(counts * 3L, top = c(0.01, 0.1))
  expect_equal(tripled[c("gini", "hhi", "top_1_percent_share")], measured[c("gini", "hhi", "top_1_percent_share")])
  expect_equal(.bb_concentration(rev(counts), top = c(0.01, 0.1)), measured)
})

test_that("bootstrap intervals repeat with a seed, on one process or two, and leave the generator alone", {
  reference <- fixture()
  set.seed(99)
  before <- .Random.seed
  once <- plain(.concentration(reference$M, what = "authors", boot = 30, seed = 5))
  expect_identical(.Random.seed, before)
  expect_identical(RNGkind()[1], "Mersenne-Twister")
  expect_identical(plain(.concentration(reference$M, what = "authors", boot = 30, seed = 5)), once)
  expect_false(identical(plain(.concentration(reference$M, what = "authors", boot = 30, seed = 6)), once))
  ranged <- subset(once, !is.na(conf_low))
  expect_setequal(ranged$measure, c("hhi", "effective_entries"))
  expect_true(all(ranged$conf_low <= ranged$conf_high))
  skip_on_os("windows")
  expect_identical(plain(.concentration(reference$M, what = "authors", boot = 30, seed = 5, cores = 2)), once)
})

# ---- result object -------------------------------------------------------------

test_that("the result is a tidy data frame with print, summary and plot", {
  skip_on_cran()
  top <- .frequencies(hand_papers(), what = "authors")
  expect_s3_class(top, "scientometrics_result")
  expect_identical(class(plain(top)), "data.frame")
  expect_null(attr(plain(top), "describe"))
  expect_output(print(top), "Top authors: 4 of 4, 7 appearances in 4 papers")
  expect_output(print(top, n = 2), "2 more rows")
  expect_output(print(.describe(hand_papers(), current_year = 2026)), "4 papers, 2020 to 2022")
  described <- summary(top)
  expect_identical(c(described$result, described$what, as.character(described$rows)), c("top", "authors", "4"))
  results <- list(top, .thresholds(hand_papers(), "sources"), .concentration(hand_papers(), "sources"),
                  author_dominance(hand_papers()), .trends(hand_papers()),
                  .trends(hand_papers(), what = "authors", n = 3), citation_ranking(hand_papers()),
                  country_collaboration(hand_papers()), .describe(hand_papers()),
                  .distribution(hand_papers(), "authors"), .distribution(hand_papers(), what = "citations"),
                  authorship_lotka(hand_papers(), seed = 1), source_bradford(hand_papers()), .hindex(hand_papers()),
                  authorship_collaboration(hand_papers()), field_growth(hand_papers()))
  invisible(lapply(results, function(result) expect_s3_class(plot(result), "ggplot")))
  # Two names that shorten to the same label are still two bars.
  alike <- data.frame(PY = 2020, SO = paste0(strrep("A", 50), c("1", "2")))
  expect_identical(length(unique(plot(.frequencies(alike, "sources"))$data$key)), 2L)
  expect_identical(length(unique(plot(.frequencies(alike, "sources", every = 10))$data$key)), 2L)
  expect_s3_class(plot(.trends(alike, what = "sources")), "ggplot")
})

# ---- errors --------------------------------------------------------------------

test_that("bad input is refused by class", {
  papers <- hand_papers()
  expect_error(.frequencies(list(a = 1)), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers[0, ], "sources"), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, what = "institutions"), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "sources", column = "NOPE"), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "sources", n = 0), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "sources", n = 2.5), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "sources", sep = ""), class = "scientometrics_bad_input")
  expect_error(.thresholds(papers, "sources", min_papers = c(1, 0)), class = "scientometrics_bad_input")
  expect_error(.thresholds(papers, "sources", min_papers = 1.5), class = "scientometrics_bad_input")
  expect_error(.concentration(papers, "sources", share = c(0.1, 1.2)), class = "scientometrics_bad_input")
  expect_error(.concentration(papers, "sources", boot = -1), class = "scientometrics_bad_input")
  expect_error(.concentration(papers, "sources", boot = 5, conf_level = 1), class = "scientometrics_bad_input")
  expect_error(.concentration(papers, "sources", cores = 0), class = "scientometrics_bad_input")
  expect_error(.trends(subset(papers, select = -PY)), class = "scientometrics_bad_input")
  expect_error(.trends(transform(papers, PY = NA)), class = "scientometrics_bad_input")
  expect_error(citation_ranking(subset(papers, select = -SR)), class = "scientometrics_bad_input")
  expect_error(country_collaboration(subset(papers, select = -AU_CO)), class = "scientometrics_bad_input")
  expect_error(.describe(papers, references = NA), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, what = "nothing"))
})


test_that("plot(type =) draws a trend as a sequence index or distribution plot", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND", "SPAIN", "SPAIN", "CHILE"),
                       PY = c(2020, 2020, 2020, 2021, 2021, 2022, 2022), stringsAsFactors = FALSE)
  trend <- .trends(papers, what = "countries", n = 3)
  expect_s3_class(plot(trend, type = "lines"), "ggplot")
  index <- plot(trend, type = "index")
  expect_s3_class(index, "ggplot")
  # One circle per entry and year with papers: Finland 2020 and 2021, Spain all three, Chile 2022.
  expect_equal(nrow(ggplot2::layer_data(index, 1L)), 6L)
  expect_true(all(index$data$papers > 0L))
  distribution <- plot(trend, type = "distribution")
  expect_s3_class(distribution, "ggplot")
  # Hand-computed: 2020 is Finland 2 of 3, Spain 1 of 3; every year adds to 100.
  shares <- distribution$data
  # Figures write names in title case.
  expect_equal(shares$share[shares$year == 2020 & shares$name == "Finland"], 200 / 3)
  expect_equal(unname(c(tapply(shares$share, shares$year, sum))), c(100, 100, 100))
})

test_that("plot(type =) refuses what it cannot draw", {
  papers <- data.frame(SO = sprintf("JOURNAL %02d", rep(1:10, each = 2)), PY = rep(2020:2021, 10),
                       stringsAsFactors = FALSE)
  # Past nine entries a distribution gathers the others as "Other": every entry of the result is drawn.
  many <- plot(.trends(papers, what = "sources", n = 10), type = "distribution")
  expect_identical(nlevels(many$data$name), 9L)
  expect_identical(levels(many$data$name)[9L], "Other: 2 entries")
  expect_error(plot(.trends(papers, what = "sources", n = 3), type = "tiles"), class = "scientometrics_bad_input")
  expect_error(plot(.trends(papers), type = "index"), class = "scientometrics_bad_input")
  expect_error(plot(.frequencies(papers, what = "sources"), type = "index"), class = "scientometrics_bad_input")
  expect_error(plot(.trends(papers, what = "sources", n = 3), type = "index", measure = "rank"),
               class = "scientometrics_bad_input")
  expect_error(plot(.trends(papers, what = "sources", n = 3), measure = "share"), class = "scientometrics_bad_input")
})

test_that("plot(type = \"highlight\" / \"panels\", measure =) put the asked measure on the y axis", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND", "SPAIN", "SPAIN", "CHILE"),
                       PY = c(2020, 2020, 2020, 2021, 2021, 2022, 2022), TC = c(4, 2, 1, 0, 3, 5, 6),
                       stringsAsFactors = FALSE)
  trend <- .trends(papers, what = "countries", n = 3)
  table <- as.data.frame(trend)
  ranked <- plot(trend, type = "highlight")
  expect_s3_class(ranked, "ggplot")
  # A year without a rank (no paper) is not drawn.
  expect_identical(ranked$data$value, table$rank[!is.na(table$rank)])
  # The strong line is each entry in its own panel; behind it, every entry in every panel.
  expect_equal(nrow(ggplot2::layer_data(ranked, 2L)), sum(!is.na(table$rank)))
  expect_equal(nrow(ggplot2::layer_data(ranked, 1L)), 3L * sum(!is.na(table$rank)))
  expect_identical(plot(trend, type = "highlight", measure = "percent")$data$value, table$percent)
  expect_identical(plot(trend, type = "panels")$data$value, table$papers)
  expect_identical(plot(trend, measure = "percent")$data$papers, table$percent)
  untimed <- .trends(papers[c("AU1_CO", "PY")], what = "countries", n = 3)
  expect_s3_class(plot(untimed, type = "highlight"), "ggplot")
  expect_no_warning(print(plot(trend, type = "panels", measure = "rank")))
})


test_that("plot_save() writes a figure sized for print and reports it", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"), PY = c(2020, 2020, 2021, 2022),
                       stringsAsFactors = FALSE)
  file <- tempfile(fileext = ".pdf")
  saved <- plot_save(.frequencies(papers, what = "sources"), file, width = 120)
  expect_identical(names(saved), c("figure", "file", "width_mm", "height_mm", "note"))
  expect_true(file.exists(file) && file.size(file) > 0)
  expect_equal(saved$width_mm, 120)
  expect_equal(saved$height_mm, 120 * 0.62)
  # Several panels make a taller figure.
  paneled <- plot_save(.trends(papers, what = "sources", n = 2), tempfile(fileext = ".pdf"),
                         type = "highlight", measure = "papers")
  expect_equal(paneled$height_mm, 160 * 0.95)
  expect_equal(plot_save(.frequencies(papers, what = "sources"), tempfile(fileext = ".png"), height = 50,
                           dpi = 72)$height_mm, 50)
})

test_that("every figure has no title and one size of text", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B"), PY = c(2020, 2020, 2021),
                       stringsAsFactors = FALSE)
  figure <- plot(.frequencies(papers, what = "sources"))
  expect_null(figure$labels$title)
  expect_null(figure$labels$subtitle)
  expect_equal(figure$theme$text$size, 9)
  expect_equal(figure$theme$axis.text$size, 9)
  # A label in the panel is as large as the text of the axes: 9 points, in ggplot's millimetres.
  expect_equal(figure$layers[[2]]$aes_params$size, 9 / ggplot2::.pt)
  # Hand-computed: at 6 points every text is 6 points.
  printed <- .bb_for_print(figure, 6)
  expect_equal(printed$theme$axis.text$size, 6)
  expect_equal(printed$layers[[2]]$aes_params$size, 6 / ggplot2::.pt)
})

test_that("plot_save() writes every figure of a report into a folder", {
  skip_on_cran()
  papers <- data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
                       AU = c("A X;B Y", "A X", "B Y", "C Z"), PY = c(2020, 2020, 2021, 2022),
                       TC = c(3, 0, 1, 2), stringsAsFactors = FALSE)
  report <- suppressMessages(data_descriptives(papers, references = FALSE, seed = 1))
  folder <- file.path(tempfile(), "figures")
  saved <- plot_save(report, folder)
  # An analysis is a list of parts; one figure per table it lists, under the table's flat name.
  expect_identical(saved$figure, summary(report)$table)
  written <- !is.na(saved$file)
  expect_true(all(file.exists(saved$file[written])))
  expect_true(all(!is.na(saved$note[!written])))
  expect_identical(sort(basename(saved$file[written])), sort(list.files(folder)))
})

test_that("plot_save() refuses bad input by class", {
  papers <- data.frame(SO = c("JOURNAL A", "JOURNAL B"), PY = c(2020, 2021), stringsAsFactors = FALSE)
  top <- .frequencies(papers, what = "sources")
  expect_error(plot_save(top, tempfile(fileext = ".jpg")), class = "scientometrics_bad_input")
  expect_error(plot_save(top, tempfile(fileext = ".pdf"), width = 0), class = "scientometrics_bad_input")
  expect_error(plot_save(top, tempfile(fileext = ".pdf"), height = -1), class = "scientometrics_bad_input")
  expect_error(plot_save(papers, tempfile(fileext = ".pdf")), class = "scientometrics_bad_input")
  expect_error(plot_save(top, tempfile(fileext = ".pdf"), type = "index"), class = "scientometrics_bad_input")
})


test_that("plot(type = \"bubble\") sizes points by papers and colours them by total citations", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"), PY = c(2020, 2020, 2021, 2022),
                       TC = c(4, 2, 1, 7), stringsAsFactors = FALSE)
  bubble <- plot(.trends(papers, what = "sources", n = 2), type = "bubble")
  expect_s3_class(bubble, "ggplot")
  # Hand-computed: one point per source and year with papers; A in 2020 has 2 papers and 6 citations.
  drawn <- bubble$data
  expect_equal(nrow(drawn), 3L)
  expect_equal(drawn$papers[drawn$name == "Journal A" & drawn$year == 2020], 2L)
  expect_equal(drawn$citations[drawn$name == "Journal A" & drawn$year == 2020], 6)
  expect_s3_class(plot(.trends(papers[c("SO", "PY")], what = "sources", n = 2), type = "bubble"), "ggplot")
})


test_that("a name written in small letters takes capitals in figures, and what is not a word stays", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  expect_identical(.bb_title_case(c("introductory computer science", "assessment of computational thinking", "K-12 education",
                                    "STEM education", "self-efficacy", "Scratch", "iPad", "learning with the web")),
                   c("Introductory Computer Science", "Assessment of Computational Thinking", "K-12 Education",
                     "STEM Education", "Self-Efficacy", "Scratch", "iPad", "Learning with the Web"))
})

test_that("names read in title case in figures, and the option keeps them as stored", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  # Hand-written expectations for each rule.
  expect_identical(
    .bb_title_case(c("MACHINE LEARNING", "NLP", "AI", "HUMAN-COMPUTER INTERACTION", "JOURNAL OF THE LEARNING SCIENCES",
                     "IEEE ACCESS", "BICKMORE TW, 2005, ACM TRANS COMPUT -HUM INTERACT", "document type: ARTICLE",
                     "Already Mixed", "THE FIRST WORD", "PROCEEDINGS OF THE 20TH ACM", NA)),
    c("Machine Learning", "NLP", "AI", "Human-Computer Interaction", "Journal of the Learning Sciences",
      "IEEE ACCESS", "Bickmore TW, 2005, ACM Trans Comput -Hum Interact", "Document Type: ARTICLE",
      "Already Mixed", "THE FIRST WORD", "PROCEEDINGS OF THE 20TH ACM", NA))
  # A column all in capitals is re-cased whole, however few of its names are given.
  expect_identical(.bb_title_case(c("IEEE ACCESS", "THE FIRST WORD", "PROCEEDINGS OF THE 20TH ACM")),
                   c("IEEE Access", "The First Word", "Proceedings of the 20th ACM"))
  expect_identical(.bb_title_case("JOURNAL A"), "Journal A")
  expect_identical(.bb_title_case(c("USA", "CHINA")), c("USA", "China"))
  expect_identical(.bb_title_case(c("ICER", "SRI")), c("ICER", "SRI"))
  # Letters with accents are letters: the name is not split at them.
  expect_identical(.bb_title_case(c("GA\u0160EVI\u0106 D", "YA\u011eCI M, 2022, SMART LEARN ENVIRON")),
                   c("Ga\u0161evi\u0107 D", "Ya\u011fci M, 2022, Smart Learn Environ"))
  papers <- data.frame(SO = c("JOURNAL OF TESTING", "JOURNAL OF TESTING", "IEEE ACCESS"), PY = c(2020, 2020, 2021),
                       stringsAsFactors = FALSE)
  top <- .frequencies(papers, what = "sources")
  expect_true("Journal of Testing" %in% plot(top)$data$name)
  expect_true("JOURNAL OF TESTING" %in% plot(top, case = "asis")$data$name)
  # The table itself is never changed.
  expect_identical(as.data.frame(top)$name, c("JOURNAL OF TESTING", "IEEE ACCESS"))
  expect_error(plot(top, case = "lower"))
})


test_that("figures of a single year or a handful of papers keep whole years and counts", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  # Hand-computed: the breaks of a one-year axis and of a 1-to-2 count are whole numbers.
  expect_identical(.bb_whole_breaks()(c(2026.95, 2027.05)), 2027)
  expect_identical(.bb_whole_breaks()(c(1, 2)), c(1, 2))
  # pretty() takes n as a hint: three asked over twenty years gives steps of five.
  expect_identical(.bb_whole_breaks(3L)(c(2000, 2020)), c(2000, 2005, 2010, 2015, 2020))
  papers <- data.frame(AU1_CO = c("FINLAND", "FINLAND", "SPAIN"), PY = 2027, TC = 0, stringsAsFactors = FALSE)
  trend <- .trends(papers, what = "countries", n = 2)
  drawn <- lapply(c("lines", "highlight", "panels", "bubble", "index", "distribution"),
                  \(type) expect_no_warning(ggplot2::ggplot_build(plot(trend, type = type))))
  # An uncited paper still has a visible point.
  sizes <- ggplot2::layer_data(plot(trend, type = "highlight", measure = "papers"), 3L)$size
  expect_true(all(sizes > 0))
})

test_that(".describe() describes the entries of a field: the venues, the types, the authors", {
  sources <- plain(.describe(hand_papers(), "sources"))
  expect_named(sources, c("rank", "name", "papers", "percent_papers", "first_year", "last_year", "active_years", "authors",
                          "citations", "citations_per_paper", "uncited_percent", "h_index"))
  # Hand-counted. JOURNAL A: the papers of 2020, 2020 and 2022, by KIM J, LEE A and CHO M, cited 30, 10 and 0.
  a <- sources[sources$name == "JOURNAL A", ]
  expect_equal(c(a$papers, a$percent_papers, a$first_year, a$last_year, a$active_years, a$authors), c(3, 75, 2020, 2022, 2, 3))
  expect_equal(c(a$citations, a$citations_per_paper, a$uncited_percent, a$h_index), c(40, 40 / 3, 100 / 3, 2))
  # JOURNAL B: one paper of 2021 by three authors, cited 4 times.
  b <- sources[sources$name == "JOURNAL B", ]
  expect_equal(c(b$papers, b$authors, b$citations, b$h_index), c(1, 3, 4, 1))
  # The types of document are described the same way.
  types <- plain(.describe(hand_papers(), "document_types"))
  expect_equal(types$papers[types$name == "ARTICLE"], 3)
  expect_equal(types$citations[types$name == "REVIEW"], 4)
  # An author has no count of authors; KIM J has three papers with three citations or more each.
  authors <- plain(.describe(hand_papers(), "authors"))
  expect_false("authors" %in% names(authors))
  expect_equal(authors$h_index[authors$name == "KIM J"], 3)
  # A keyword written twice on one paper is one paper of that keyword.
  twice <- hand_papers()
  twice$DE[2] <- "CHATBOT; CHATBOT"
  expect_equal(plain(.describe(twice, "keywords"))$papers[1], 2)
  # Invariant: the papers of the sources add to the papers, each paper having one source.
  expect_equal(sum(sources$papers), 4)
  expect_equal(nrow(plain(.describe(hand_papers(), "authors", n = 2))), 2L)
  expect_s3_class(plot(.describe(hand_papers(), "sources")), "ggplot")
  # The h-index of each group, by hand: 30, 10, 4 gives 3; 5 gives 1; 0 gives 0.
  expect_identical(.bb_h_by(c(30, 10, 4, 5, 0), c(1L, 1L, 1L, 2L, 3L), 3L), c(3L, 1L, 0L))
  expect_error(.describe(hand_papers(), "nothing"), class = "scientometrics_bad_input")
  expect_error(.describe(hand_papers(), remove = "x"), class = "scientometrics_bad_input")
})

test_that("data_filter() keeps or leaves out years, and counts what it leaves out", {
  papers <- data_tidy(data.frame(journal = c("A", "B", "A", "A", "B"), year = c(2024, 2025, 2026, NA, 2026)))
  expect_message(without <- data_filter(papers, exclude = 2026), "3 of 5 papers kept \\(60.0%\\), [0-9]{4}-[0-9]{4}; left out: 2026 \\(2\\)")
  # With `exclude` alone a paper without a year stays; with `include` it is in none of the years.
  expect_equal(without$year, c(2024, 2025, NA))
  expect_message(within <- data_filter(papers, include = 2024:2025), "2 of 5 papers kept \\(40.0%\\), 2024-2025; left out:")
  expect_equal(within$year, c(2024, 2025))
  expect_equal(suppressMessages(data_filter(papers, include = 2024:2026, exclude = 2026))$year, c(2024, 2025))
  expect_identical(class(without), "data.frame")
  # Leaving out a year the data does not have changes nothing.
  expect_identical(suppressMessages(data_filter(papers, exclude = 1990))$year, papers$year)
  expect_error(data_filter(papers), class = "scientometrics_bad_input")
  expect_error(data_filter(papers, include = "2024"), class = "scientometrics_bad_input")
  expect_error(data_filter(papers, include = 1990), class = "scientometrics_bad_input")
  expect_error(data_filter(data.frame(journal = "A"), exclude = 2026), class = "scientometrics_bad_input")
})

# ---- countries as country_extract() writes them -------------------

# Countries one entry per author, "; " between them, as country_extract() writes them.
spaced_papers <- function() {
  data.frame(
    id = sprintf("P%d", 1:6),
    year = c(2020, 2020, 2021, 2021, 2022, 2022),
    cited_by_count = c(6, 0, 3, 1, 2, 0),
    # P1 three authors in India; P2 Finland and Sweden; P3 one author at two addresses;
    # P4 one country spelled two ways; P5 one author; P6 no country of the authors.
    country = c("India; India; India", "Finland; Sweden", "Finland | Sweden", "Turkey; Turkiye", "Finland", NA),
    corresponding_country = c("India", "Finland", "Finland", "Turkey", "Finland", "Spain"),
    stringsAsFactors = FALSE
  )
}

test_that("country_collaboration() reads a country once, whatever the spaces, addresses or spellings", {
  counted <- plain(country_collaboration(spaced_papers()))
  of <- \(name, column) counted[[column]][toupper(counted$country) == name]
  # The LA corpus gave the United States 87% multiple-country papers: " India" was not "India".
  expect_identical(c(of("INDIA", "scp"), of("INDIA", "mcp")), c(1L, 0L))
  # Finland leads P2 (two countries), P3 (one author, two countries) and P5 (one country).
  expect_identical(c(of("FINLAND", "papers"), of("FINLAND", "scp"), of("FINLAND", "mcp")), c(3L, 1L, 2L))
  expect_equal(of("FINLAND", "mcp_ratio"), 2 / 3)
  # Turkey and Turkiye are one country.
  expect_identical(c(of("TURKEY", "scp"), of("TURKEY", "mcp")), c(1L, 0L))
  # P6: no country of the authors, so Spain (the corresponding author's) is the one country known.
  expect_identical(c(of("SPAIN", "scp"), of("SPAIN", "mcp")), c(1L, 0L))
  expect_identical(counted$scp + counted$mcp, counted$papers)
})

test_that("country_collaboration() agrees with .describe() on the papers written from several countries", {
  papers <- spaced_papers()
  several <- subset(plain(.describe(papers, current_year = 2026)), measure == "Papers with authors in several countries")
  expect_equal(sum(plain(country_collaboration(papers))$mcp), several$value)
})

test_that("country_collaboration() does not depend on the spaces around a country or the order of the papers", {
  papers <- spaced_papers()
  tight <- transform(papers, country = gsub("; ", ";", country, fixed = TRUE))
  expect_identical(plain(country_collaboration(tight)), plain(country_collaboration(papers)))
  turned <- plain(country_collaboration(papers[rev(seq_len(nrow(papers))), ]))
  straight <- plain(country_collaboration(papers))
  expect_identical(turned[order(turned$country), c("country", "papers", "scp", "mcp")],
                   straight[order(straight$country), c("country", "papers", "scp", "mcp")], ignore_attr = TRUE)
})

test_that("a refusal for missing countries names the columns as the user does, and the verb that adds them", {
  no_countries <- subset(spaced_papers(), select = -c(country, corresponding_country))
  expect_error(country_collaboration(no_countries), class = "scientometrics_bad_input")
  expect_error(country_collaboration(no_countries), "`corresponding_country` \\(AU1_CO\\), `country` \\(AU_CO\\); country_extract\\(\\)")
  expect_error(.frequencies(no_countries, "countries"), "`corresponding_country` \\(AU1_CO\\); country_extract\\(\\)")
})

test_that(".describe() says once that the countries are left out, when addresses could give them", {
  with_addresses <- transform(subset(spaced_papers(), select = -c(country, corresponding_country)),
                              addresses = "University of Somewhere, Finland")
  expect_message(.describe(with_addresses, current_year = 2026), "country_extract\\(\\) adds it")
  said <- character(0)
  withCallingHandlers(.describe(with_addresses, current_year = 2026, every = 1),
                      message = \(m) { said <<- c(said, conditionMessage(m)); invokeRestart("muffleMessage") })
  expect_identical(sum(grepl("country_extract", said, fixed = TRUE)), 1L)
  # No addresses: nothing to read the countries from, nothing to say. With countries: nothing missing.
  expect_no_message(.describe(subset(with_addresses, select = -addresses), current_year = 2026), message = "country_extract")
  expect_no_message(.describe(spaced_papers(), current_year = 2026), message = "country_extract")
})

test_that("a cut table says how to see all of it: print(x, n = \"all\"), and the table by its name", {
  # The line names the call that shows every row and the call that gives the table.
  top <- .frequencies(hand_papers(), what = "authors")
  shown <- capture.output(print(top, n = 2))
  expect_true(any(grepl("2 more rows; print(x, n = \"all\") shows every row, get_results(x, \"frequencies\") is the table",
                        shown, fixed = TRUE)))
  cycle <- suppressMessages(field_lifecycle(data.frame(year = rep(2010:2020, times = 1:11))))
  fitted <- capture.output(print(cycle, n = 3))
  expect_true(any(grepl("get_results(x, \"fitted\") is the table", fitted, fixed = TRUE)))
  # Both calls of the line do what it says.
  expect_false(any(grepl("more rows", capture.output(print(top, n = "all")), fixed = TRUE)))
  expect_identical(nrow(get_results(top, "frequencies")), nrow(as.data.frame(top)))
})

# ---- .trends(): the trend of each entry, tested -----------------------

# Ten papers a year, 2011 to 2016. "rise" is named by 1, 2, ... 6 of them, "flat" by 5 every year,
# "fall" by 6, 5, ... 1.
tested_papers <- function() {
  year <- rep(2011:2016, each = 10)
  place <- rep(1:10, times = 6)
  step <- year - 2010
  words <- paste0(ifelse(place <= step, "rise;", ""), ifelse(place <= 5, "flat;", ""),
                  ifelse(place > 3 + step, "fall;", ""), "every")
  data.frame(year = year, keywords = words, stringsAsFactors = FALSE)
}

test_that(".trends() tests the yearly share of each entry: by hand", {
  followed <- .trends(tested_papers(), "keywords", n = 4)
  expect_named(followed, c("trends", "tests"))
  tests <- get_results(followed, "tests")
  expect_named(tests, c("name", "papers", "first_year", "last_year", "first_percent", "last_percent", "slope",
                        "slope_low", "slope_high", "tau", "p_value", "trend", "serial_p", "holds",
                        "odds_ratio", "or_low", "or_high"))
  of <- \(entry, column) tests[[column]][toupper(tests$name) == entry]
  # 10%, 20%, ... 60%: every pair of years rises by 10 points a year; one of 6! orders in each tail.
  expect_equal(c(of("RISE", "first_percent"), of("RISE", "last_percent")), c(10, 60))
  expect_equal(of("RISE", "slope"), 10)
  expect_equal(of("RISE", "tau"), 1)
  expect_equal(of("RISE", "p_value"), 2 / factorial(6))
  expect_equal(of("FALL", "slope"), -10)
  expect_equal(of("FALL", "p_value"), 2 / factorial(6))
  # The same share every year: no slope, no trend; all the papers: nothing to fit.
  expect_equal(c(of("FLAT", "slope"), of("FLAT", "p_value")), c(0, 1))
  expect_equal(of("FLAT", "odds_ratio"), 1)
  expect_true(is.na(of("EVERY", "odds_ratio")))
  expect_identical(c(of("RISE", "trend"), of("FALL", "trend"), of("FLAT", "trend")), c("rising", "falling", "no trend shown"))
  expect_gt(of("RISE", "odds_ratio"), 1)
  expect_lt(of("FALL", "odds_ratio"), 1)
  # No adjustment unless asked for; listed from the fastest riser to the fastest faller.
  expect_false("p_adjusted" %in% names(tests))
  expect_identical(toupper(tests$name[c(1L, nrow(tests))]), c("RISE", "FALL"))
  expect_false(is.unsorted(rev(tests$slope)))
})

test_that("the tests of .trends() follow their arguments, and not the order of the papers", {
  papers <- tested_papers()
  tests <- get_results(.trends(papers, "keywords", n = 4), "tests")
  set.seed(8)
  expect_equal(get_results(.trends(papers[sample(nrow(papers)), ], "keywords", n = 4), "tests"), tests)
  # Fewer entries followed: the same test of each, fewer to adjust over.
  fewer <- get_results(.trends(papers, "keywords", n = 2), "tests")
  expect_equal(fewer$p_value, tests$p_value[match(fewer$name, tests$name)])
  adjusted <- get_results(.trends(papers, "keywords", n = 4, adjust = "BH"), "tests")
  expect_equal(adjusted$p_adjusted, stats::p.adjust(adjusted$p_value, "BH"))
  expect_equal(adjusted$p_value, tests$p_value)
  expect_identical(setdiff(names(adjusted), names(tests)), "p_adjusted")
  # 2/720 is above 0.001: at that level nothing is called.
  strict <- get_results(.trends(papers, "keywords", n = 4, conf_level = 0.999), "tests")
  expect_true(all(strict$trend == "no trend shown"))
  expect_true(all(is.na(strict$holds)))
  expect_error(.trends(papers, "keywords", conf_level = 0), class = "scientometrics_bad_input")
  expect_error(.trends(papers, "keywords", adjust = "mine"), class = "scientometrics_bad_input")
})

test_that(".trends() has no test with fewer than four years, nor for the production", {
  expect_named(.trends(hand_papers(), what = "authors", n = 2), "trends")
  expect_named(.trends(subset(tested_papers(), year <= 2013), "keywords"), "trends")
  expect_named(.trends(tested_papers()), "trends")
  # A year without papers is no year of the test.
  gapped <- get_results(.trends(subset(tested_papers(), year != 2013), "keywords", n = 4), "tests")
  expect_equal(gapped$slope[toupper(gapped$name) == "RISE"], 10)
  expect_true(all(is.na(gapped$serial_p)))
})

# Added by the examination: first half

# Two papers whose countries are written one entry per author, in byline order:
#   paper 1: Switzerland, Germany, Germany; paper 2: Germany alone.
byline_papers <- function() {
  data.frame(AU_CO = c("SWITZERLAND;GERMANY;GERMANY", "GERMANY"), AU1_CO = c("SWITZERLAND", "GERMANY"),
             stringsAsFactors = FALSE)
}

test_that("the set of tables of every field prints, stacks and draws each field", {
  every_field <- .frequencies(hand_papers())
  expect_s3_class(every_field, "scientometrics_tables")
  expect_identical(names(get_results(every_field)), c("sources", "authors", "countries", "keywords", "document_types"))
  printed <- capture.output(shown <- print(every_field))
  expect_identical(shown, every_field)
  expect_true(any(grepl("Top sources: 2 of 2", printed, fixed = TRUE)))
  expect_true(any(grepl("Top keywords: 3 of 3", printed, fixed = TRUE)))
  # Stacked: 2 sources + 4 authors + 2 countries + 3 keywords + 2 types = 13 rows, the field first.
  stacked <- as.data.frame(every_field)
  expect_identical(names(stacked)[1L], "what")
  expect_identical(nrow(stacked), 13L)
  expect_identical(as.vector(table(stacked$what)[c("sources", "authors", "countries", "keywords", "document_types")]),
                   c(2L, 4L, 2L, 3L, 2L))
  # Only the authors have a fractional count; the other fields have NA there.
  expect_identical(sum(!is.na(stacked$papers_fractional)), 4L)
  # One field is the result of the verb on that field alone.
  expect_identical(as.data.frame(every_field, table = "keywords"), plain(.frequencies(hand_papers(), what = "keywords")))
  expect_error(as.data.frame(every_field, table = "nothing"), class = "scientometrics_bad_input")
  expect_error(as.data.frame(every_field, table = 1), class = "scientometrics_bad_input")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  figures <- plot(every_field)
  expect_identical(names(figures), names(get_results(every_field)))
  expect_true(all(vapply(figures, inherits, logical(1), what = "ggplot")))
})

test_that("get_results() names the tables of a result, a set, an analysis and a network", {
  followed <- .trends(tested_papers(), "keywords", n = 4)
  expect_identical(names(get_results(followed, type = "all")), c("trends", "tests"))
  # Each table by its name is the table as.data.frame() gives by the same name.
  invisible(lapply(c("trends", "tests"), \(name) {
    # get_results() marks its tables for documents (class scientometrics_table); the data are the same.
    expect_equal(get_results(followed, analysis = name), as.data.frame(followed, table = name), ignore_attr = c("class", "asked"))
    expect_s3_class(get_results(followed, analysis = name), c("scientometrics_table", "data.frame"), exact = TRUE)
  }))
  expect_true(all(vapply(get_results(followed, type = "all"), is.data.frame, logical(1))))
  # A set: the main table of each field under the field, a further table under field_table.
  spread <- .distribution(hand_papers())
  expect_true(all(c("authors", "authors_summary", "sources", "sources_summary") %in% names(get_results(spread, type = "all"))))
  report <- suppressMessages(data_descriptives(hand_papers(), references = FALSE, current_year = 2026, seed = 1))
  expect_equal(get_results(report, "frequencies_authors"), plain(.frequencies(hand_papers(), what = "authors")),
               ignore_attr = "class")
  expect_error(get_results(hand_papers()), class = "scientometrics_bad_input")
  expect_error(get_results(followed, analysis = "nothing"), class = "scientometrics_bad_input")
  expect_error(get_results(followed, analysis = c("trends", "tests")), class = "scientometrics_bad_input")
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  network <- networks(hand_papers(), network = "authors")
  expect_identical(names(get_results(network, type = "all")), c("nodes", "edges", "measures", "properties", "construction"))
  expect_error(get_results(network, analysis = "nothing"), class = "scientometrics_bad_input")
})

test_that("head(), tail(), as.data.frame(), print() and summary() of a result follow their arguments", {
  top <- .frequencies(hand_papers(), what = "authors")
  expect_identical(head(top, n = 2)$name, c("KIM J", "LEE A"))
  expect_identical(tail(top, n = 1)$name, "PARK S")
  expect_identical(nrow(head(top)), 4L)
  # Invariant: all the rows of head() are the main table.
  expect_identical(head(top, n = Inf), as.data.frame(top))
  expect_error(as.data.frame(top, table = "tests"), class = "scientometrics_bad_input")
  expect_error(as.data.frame(top, table = NA_character_), class = "scientometrics_bad_input")
  printed <- capture.output(shown <- print(top, n = 3))
  expect_identical(shown, top)
  expect_true(any(grepl("1 more rows", printed, fixed = TRUE)))
  # summary(): one row per table, the rows and columns of each.
  listed <- summary(.trends(tested_papers(), "keywords", n = 4))
  expect_identical(listed$table, c("trends", "tests"))
  expect_identical(listed$rows, c(24L, 4L))
  expect_identical(unique(listed$result), "trend")
  expect_identical(listed$columns[1L], "year, name, papers, percent, rank, citations_per_paper")
})

test_that(".frequencies() shares each paper among the countries of its authors, by hand", {
  share_of <- \(counting, ...) {
    counted <- plain(.frequencies(byline_papers(), "countries", counting = counting, ...))
    stats::setNames(counted$papers, counted$name)[c("SWITZERLAND", "GERMANY")]
  }
  # Paper 1 shares 1 among positions 1, 2, 3 (Switzerland first); paper 2 gives Germany 1.
  expect_equal(unname(share_of("fractional")), c(1 / 3, 2 / 3 + 1))
  expect_equal(unname(share_of("harmonic")), c(6 / 11, 5 / 11 + 1))
  expect_equal(unname(share_of("arithmetic")), c(3 / 6, 3 / 6 + 1))
  expect_equal(unname(share_of("first_last")), c(2 / 5, 3 / 5 + 1))
  expect_equal(unname(share_of("first_last", first_last_weight = 3)), c(3 / 7, 4 / 7 + 1))
  expect_equal(unname(share_of("geometric")), c(4 / 7, 3 / 7 + 1))
  expect_equal(unname(share_of("position_weighted")), c(1 / 2.4, 1.4 / 2.4 + 1))
  expect_equal(unname(share_of("position_weighted", position_weights = c(1, 0.5))), c(0.5, 1.5))
  # An author without a country keeps a place on the byline and takes no share: 1 and 1/3, harmonic.
  gap <- plain(.frequencies(data.frame(AU_CO = "SWITZERLAND;;GERMANY", AU1_CO = "SWITZERLAND"), "countries",
                           counting = "harmonic"))
  expect_equal(gap$papers, c(0.75, 0.25))
  fractional <- plain(.frequencies(byline_papers(), "countries", counting = "fractional"))
  expect_named(fractional, c("rank", "name", "papers", "percent_papers", "cumulative_percent"))
  expect_equal(fractional$percent_papers, 100 * c(5 / 3, 1 / 3) / 2)
})

test_that(".frequencies() keeps the total of the shares, and the order of the papers changes nothing", {
  counts <- c("fractional", "harmonic", "arithmetic", "first_last", "geometric", "position_weighted")
  invisible(lapply(counts, \(counting) {
    counted <- plain(.frequencies(byline_papers(), "countries", counting = counting))
    expect_equal(sum(counted$papers), 2)
    expect_equal(counted$cumulative_percent[nrow(counted)], 100)
    turned <- plain(.frequencies(byline_papers()[2:1, ], "countries", counting = counting))
    expect_equal(turned, counted)
  }))
  expect_identical(plain(.frequencies(hand_papers()[4:1, ], what = "authors")),
                   plain(.frequencies(hand_papers(), what = "authors")))
})

test_that(".frequencies() refuses bad counting weights, by and column by class", {
  papers <- byline_papers()
  expect_error(.frequencies(papers, "countries", counting = "first_last", first_last_weight = -1),
               class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "countries", counting = "first_last", first_last_weight = c(2, 3)),
               class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "countries", counting = "position_weighted", position_weights = c(1, 0)),
               class = "scientometrics_bad_input")
  expect_error(.frequencies(data.frame(AU1_CO = "FINLAND"), "countries", counting = "fractional"),
               class = "scientometrics_bad_input")
  expect_error(.frequencies(hand_papers(), by = "PY"), class = "scientometrics_bad_input")
  expect_error(.frequencies(hand_papers(), "sources", by = "PY", every = 2), class = "scientometrics_bad_input")
  expect_error(.frequencies(hand_papers(), column = "SO"), class = "scientometrics_bad_input")
  expect_error(.frequencies(hand_papers(), "sources", span = c(2030, 2031)), class = "scientometrics_bad_input")
  expect_error(.frequencies(hand_papers(), "sources", every = 0), class = "scientometrics_bad_input")
})

test_that(".frequencies() by a column gives the papers of each entry in each value", {
  # JOURNAL A: two papers of 2020 and one of 2022; JOURNAL B one of 2021.
  crossed <- plain(.frequencies(hand_papers(), "sources", by = "PY"))
  expect_identical(crossed$name, c("JOURNAL A", "JOURNAL A", "JOURNAL B"))
  expect_identical(as.character(crossed$by), c("2020", "2022", "2021"))
  expect_identical(crossed$papers, c(2L, 1L, 1L))
  expect_equal(sum(crossed$papers), 4)
})

test_that(".thresholds() counts the entries and appearances at each threshold, by hand", {
  # Sources A 4, B 2, C 1, D 1: eight appearances over four entries.
  papers <- data.frame(SO = c("A", "A", "A", "A", "B", "B", "C", "D"), PY = 2020:2027)
  held <- plain(.thresholds(papers, "sources", min_papers = c(5, 1, 3, 2, 2)))
  expect_identical(held$min_papers, c(1, 2, 3, 5))
  expect_identical(held$entries, c(4L, 2L, 1L, 0L))
  expect_identical(held$papers, c(8, 6, 4, 0))
  expect_equal(held$percent_total, c(100, 75, 50, 0))
  expect_equal(held$percent_entries, c(100, 50, 25, 0))
  # Invariant: the order of the papers changes nothing.
  expect_identical(plain(.thresholds(papers[8:1, ], "sources", min_papers = c(1, 2, 3, 5))), held)
  expect_error(.thresholds(papers, "sources", min_papers = numeric()), class = "scientometrics_bad_input")
  expect_error(.thresholds(papers, "sources", min_papers = NA), class = "scientometrics_bad_input")
  expect_error(.thresholds(papers, "nothing"), class = "scientometrics_bad_input")
})

test_that(".concentration() gives the Gini, Herfindahl and top shares of uneven counts, by hand", {
  # Counts 4, 2, 1, 1 (eight appearances): Gini = (-3 * 1 - 1 * 1 + 1 * 2 + 3 * 4) / (4 * 8) = 0.3125;
  # HHI = 0.5^2 + 0.25^2 + 2 * 0.125^2 = 0.34375.
  papers <- data.frame(SO = c("A", "A", "A", "A", "B", "B", "C", "D"))
  measured <- plain(.concentration(papers, "sources", share = c(0.25, 0.5)))
  value <- stats::setNames(measured$value, measured$measure)
  expect_equal(value[["gini"]], 0.3125)
  expect_equal(value[["hhi"]], 0.34375)
  expect_equal(value[["effective_entries"]], 1 / 0.34375)
  expect_equal(value[["top_25_percent_share"]], 50)
  expect_equal(value[["top_50_percent_share"]], 75)
  expect_equal(c(value[["entries_for_half"]], value[["percent_entries_for_half"]]), c(1, 25))
  # One entry alone: no inequality, all of it in one.
  alone <- plain(.concentration(data.frame(SO = c("A", "A")), "sources"))
  expect_equal(alone$value[alone$measure %in% c("gini", "hhi", "effective_entries")], c(0, 1, 1))
  # Invariant: the order of the papers changes nothing, and the intervals repeat with a seed.
  expect_identical(plain(.concentration(papers[8:1, , drop = FALSE], "sources", share = c(0.25, 0.5))), measured)
  expect_identical(plain(.concentration(papers, "sources", boot = 40, seed = 3)),
                   plain(.concentration(papers, "sources", boot = 40, seed = 3)))
  expect_error(.concentration(papers, "sources", seed = 1.5), class = "scientometrics_bad_input")
  expect_error(.concentration(papers, "sources", share = 0), class = "scientometrics_bad_input")
  expect_error(.concentration(papers, "sources", conf_level = 0), class = "scientometrics_bad_input")
})

test_that("author_dominance() divides the papers led by the multi-authored papers, by hand", {
  # A: papers 1-4, paper 4 alone, leads papers 1 and 2 of 1-3; B: papers 1, 3, 5, leads 3 and 5; C leads none.
  papers <- data.frame(AU = c("A;B", "A;C", "B;A", "A", "B;C", "C"), PY = c(2020, 2020, 2021, 2021, 2022, 2022))
  factor <- plain(author_dominance(papers))
  expect_identical(factor$author, c("A", "B"))
  expect_identical(factor$papers, c(4L, 3L))
  expect_identical(factor$single_authored, c(1L, 0L))
  expect_identical(factor$multi_authored, c(3L, 3L))
  expect_identical(factor$first_authored, c(2L, 2L))
  expect_equal(factor$dominance_factor, c(2 / 3, 2 / 3))
  expect_identical(factor$rank_dominance, c(1L, 1L))
  expect_identical(plain(author_dominance(papers, n = 1))$author, "A")
  # By period: in 2022, B leads the one multi-authored paper of the period.
  periods <- plain(author_dominance(papers, every = 2))
  expect_equal(subset(periods, period == "2022")$dominance_factor, 1)
  # Invariant: the order of the papers changes nothing.
  expect_identical(plain(author_dominance(papers[6:1, ])), factor)
  expect_error(author_dominance(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(author_dominance(data.frame(SO = "A")), class = "scientometrics_bad_input")
})

test_that(".trends() keeps only years with papers for the production, and its shares add up", {
  papers <- data.frame(DE = c("A", "B", "A", "B"), PY = c(2020, 2020, 2022, 2022), TC = c(4, 2, 6, 8))
  production <- plain(.trends(papers))
  expect_identical(production$year, c(2020L, 2022L))
  expect_equal(production$percent, c(50, 50))
  expect_equal(production$citations_per_paper, c(3, 7))
  # Entries: every year from the first to the last, a year without papers at 0 and without a rank.
  entries <- plain(.trends(papers, "keywords"))
  expect_identical(entries$year, rep(2020:2022, 2L))
  expect_equal(subset(entries, year == 2021)$percent, c(0, 0))
  expect_true(all(is.na(subset(entries, year == 2021)$rank)))
  expect_equal(subset(entries, name == "A")$citations_per_paper, c(4, NA, 6))
  # Invariant: the production's shares add to 100, whatever the order of the papers.
  expect_equal(sum(production$percent), 100)
  expect_identical(plain(.trends(papers[4:1, ])), production)
  expect_error(.trends(papers, remove = "A"), class = "scientometrics_bad_input")
  expect_error(.trends(papers, year = "YEAR"), class = "scientometrics_bad_input")
  expect_error(.trends(papers, "keywords", n = 0), class = "scientometrics_bad_input")
})

test_that("citation_ranking() counts citations per year of age and against the mean of the year, by hand", {
  papers <- data.frame(SR = c("p1", "p2", "p3", "p4"), TC = c(30, 10, 4, 12), PY = c(2020, 2020, 2021, 2021),
                       DI = c("d1", NA, "d3", "d4"), stringsAsFactors = FALSE)
  listed <- plain(citation_ranking(papers, current_year = 2026))
  expect_identical(listed$paper, c("p1", "p4", "p2", "p3"))
  # Ages 7 (2020) and 6 (2021); year means 20 and 8.
  expect_equal(listed$citations_per_year, c(30 / 7, 12 / 6, 10 / 7, 4 / 6))
  expect_equal(listed$normalized_citations, c(1.5, 1.5, 0.5, 0.5))
  expect_identical(listed$doi, c("d1", "d4", NA, "d3"))
  # Papers without a year are compared with each other: 10 and 4 have a mean of 7.
  undated <- plain(citation_ranking(transform(papers, PY = c(2020, NA, NA, 2021)), current_year = 2026))
  expect_equal(undated$normalized_citations[undated$paper %in% c("p2", "p3")], c(10 / 7, 4 / 7))
  # Invariant: the order of the papers changes nothing; the mean normalised value of a year is 1.
  expect_identical(plain(citation_ranking(papers[4:1, ], current_year = 2026)), listed)
  expect_equal(mean(listed$normalized_citations[listed$paper %in% c("p1", "p2")]), 1)
  expect_error(citation_ranking(papers, current_year = 2026.5), class = "scientometrics_bad_input")
  expect_error(citation_ranking(papers, n = 0), class = "scientometrics_bad_input")
})

test_that("country_collaboration() adds single- and multiple-country papers to the papers, by period too", {
  papers <- data.frame(AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND"),
                       AU_CO = c("FINLAND", "FINLAND;SPAIN", "SPAIN", "FINLAND;FINLAND"),
                       TC = c(10, 4, 2, 0), PY = c(2020, 2020, 2021, 2021), stringsAsFactors = FALSE)
  counted <- plain(country_collaboration(papers))
  expect_identical(counted$country, c("FINLAND", "SPAIN"))
  expect_identical(c(counted$scp, counted$mcp), c(2L, 1L, 1L, 0L))
  expect_equal(counted$citations, c(14, 2))
  expect_equal(counted$citations_per_paper, c(14 / 3, 2))
  # Invariant: scp + mcp is the papers, and the shares add to 1 (100 percent).
  expect_identical(counted$scp + counted$mcp, counted$papers)
  expect_equal(c(sum(counted$share), sum(counted$percent)), c(1, 100))
  by_year <- plain(country_collaboration(papers, every = 1))
  expect_identical(by_year$period, c("2020", "2021", "2021"))
  expect_identical(subset(by_year, period == "2020")$mcp, 1L)
  expect_error(country_collaboration(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(country_collaboration(subset(papers, select = -AU1_CO)), class = "scientometrics_bad_input")
})

test_that(".describe() of a field counts each entry's papers, years, authors and citations, by hand", {
  papers <- data.frame(
    AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "CHO M;KIM J"),
    DE = c("MOOC; CHATBOT", "MOOC", "CHATBOT", "MOOC", NA),
    PY = c(2019, 2020, 2020, 2022, NA),
    TC = c(8, 0, 3, NA, 1),
    stringsAsFactors = FALSE
  )
  keywords <- plain(.describe(papers, "keywords"))
  mooc <- subset(keywords, name == "MOOC")
  # MOOC: papers 1, 2, 4 (2019, 2020, 2022), by KIM J, LEE A and CHO M, cited 8, 0 and unknown.
  expect_equal(c(mooc$papers, mooc$percent_papers, mooc$first_year, mooc$last_year, mooc$active_years, mooc$authors),
               c(3, 60, 2019, 2022, 3, 3))
  expect_equal(c(mooc$citations, mooc$citations_per_paper, mooc$uncited_percent, mooc$h_index), c(8, 4, 50, 1))
  chatbot <- subset(keywords, name == "CHATBOT")
  expect_equal(c(chatbot$papers, chatbot$citations, chatbot$citations_per_paper, chatbot$h_index), c(2, 11, 5.5, 2))
  # The corpus, by hand: 9 authors on 5 papers; citations 8, 0, 3, 1 known.
  corpus <- plain(.describe(papers, current_year = 2026, references = FALSE))
  value <- stats::setNames(corpus$value, corpus$measure)
  authored <- c("Authors", "Authors per paper, mean", "Single-authored papers", "Authors with one paper")
  expect_equal(unname(value[authored]), c(4, 9 / 5, 2, 1))
  expect_equal(unname(value[c("Citations", "Citations per paper, mean", "h-index of the corpus")]), c(12, 3, 2))
  expect_equal(value[["Citations per paper per year since publication, mean"]], mean(c(8 / 8, 0 / 7, 3 / 7)))
  # Invariant: the order of the papers changes nothing.
  expect_identical(plain(.describe(papers[5:1, ], "keywords")), keywords)
  expect_error(.describe(papers, column = "DE"), class = "scientometrics_bad_input")
  expect_error(.describe(papers, current_year = NA), class = "scientometrics_bad_input")
  expect_error(.describe(papers, "keywords", n = 0), class = "scientometrics_bad_input")
})

test_that("the table of entries is the data-frame computation, on integer keys", {
  papers <- data.frame(
    AU = c("KIM J;LEE A;KIM J", "KIM J", NA, "CHO M;RAO P", "kim j;PARK S", "LEE A"),
    SO = c("J A", "J A", "J B", NA, "J C", "J B"),
    PY = c(2020, NA, 2021, 2022, 2020, 2023),
    TC = c(10, 0, NA, 2, 1, 7),
    DE = c("CHATBOT;LEARNING;CHATBOT", "CHATBOT", "TUTORING", NA, "LEARNING;TUTORING", "CHATBOT"),
    stringsAsFactors = FALSE)
  data <- scientometrics:::.bb_internal(papers)
  # The computation as it was written with unique(), merge() and tapply().
  reference <- function(what) {
    counted <- scientometrics:::.bb_table(data, what, NULL, ";")
    entries <- length(counted$name)
    held <- unique(data.frame(row = counted$row, code = counted$code))
    year <- as.numeric(data$PY)[held$row]
    dated <- !is.na(year)
    by_code <- \(summary) as.numeric(tapply(year[dated], factor(held$code[dated], levels = seq_len(entries)), summary))
    authors <- scientometrics:::.bb_tokens(data, "authors", NULL, ";")
    written <- unique(merge(held, data.frame(row = authors$row, author = scientometrics:::.bb_one_spelling(authors$term)),
                            by = "row")[c("code", "author")])
    data.frame(name = counted$name, papers = tabulate(held$code, nbins = entries), first_year = by_code(min),
               last_year = by_code(max), active_years = by_code(\(years) length(unique(years))),
               authors = tabulate(written$code, nbins = entries))
  }
  check <- function(what, columns) {
    made <- as.data.frame(scientometrics:::.bb_describe_entries(data, what, 100, NULL, ";", NULL))
    expected <- reference(what)
    expected <- expected[match(made$name, expected$name), columns]
    rownames(expected) <- NULL
    expect_equal(made[columns], expected)
  }
  check("keywords", c("name", "papers", "first_year", "last_year", "active_years", "authors"))
  check("sources", c("name", "papers", "first_year", "last_year", "active_years", "authors"))
  check("authors", c("name", "papers", "first_year", "last_year", "active_years"))
})

test_that("the h-index of each group is the same in any order of the papers", {
  cited <- c(10, 3, 3, 0, 5, NA, 1, 8, 2)
  code <- c(1L, 1L, 1L, 1L, 2L, 2L, 3L, 3L, 3L)
  expect_identical(scientometrics:::.bb_h_by(cited, code, 4L), c(3L, 1L, 2L, 0L))
  orders <- list(9:1, c(5L, 1L, 9L, 2L, 8L, 3L, 7L, 4L, 6L))
  lapply(orders, \(o) expect_identical(scientometrics:::.bb_h_by(cited[o], code[o], 4L), c(3L, 1L, 2L, 0L)))
})
