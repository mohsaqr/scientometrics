quiet <- function(expr) suppressMessages(expr)

# Waltman and Schreiber's example: 105 papers, 90 uncited, 10 cited 10 times, 5 cited 20 times.
example <- data.frame(year = 2020, journal = rep(c("J A", "J B", "J C"), each = 35),
                      cited_by_count = c(rep(0, 90), rep(10, 10), rep(20, 5)))

# The worked example of the review page (tmp/functions/citation_percentiles.html): two sets of 2020 with ties
# (10 articles, 5 conference papers) and a 2019 review alone in its set.
tiny <- data.frame(
  id = sprintf("P%02d", 1:16),
  year = c(rep(2020, 15), 2019),
  type = c(rep("Article", 10), rep("Conference paper", 5), "Review"),
  journal = c("Journal X", "Journal Y", "Journal X", "Journal Y", "Journal X", "Journal Y", "Journal Y",
              "Journal X", "Journal X", "Journal Y", rep("Proc Z", 5), "Journal Y"),
  cited_by_count = c(0, 0, 1, 1, 2, 3, 5, 8, 8, 8, 0, 0, 0, 2, 2, 12)
)

# An oracle written from the definition, place by place: place k of n covers [(k - 1) / n, k / n]; its weight in
# the top x is its overlap with [1 - x, 1] times n; tied papers take the mean weight (and mean Hazen percentile
# 100 (k - 0.5) / n) of their places.
oracle_set <- function(counts, x) {
  n <- length(counts)
  k <- seq_len(n)
  block <- factor(sort(counts))
  key <- factor(counts, levels = levels(block))
  list(top = as.numeric(tapply(pmax(0, k / n - pmax((k - 1) / n, 1 - x)) * n, block, mean))[key],
       percentile = as.numeric(tapply(100 * (k - 0.5) / n, block, mean))[key])
}

test_that("the top 10% shares ties so that it holds exactly 10% of the papers", {
  papers <- quiet(citation_percentiles(example))$papers
  expect_named(papers, c("paper", "year", "journal", "citations", "set_size", "percentile", "top_10", "top_1", "class"))
  # Their worked value: each paper cited 10 times counts 0.550.
  expect_equal(unique(subset(papers, citations == 10)$top_10), (100 / 105 - 0.9) / (10 / 105))
  expect_equal(round(unique(subset(papers, citations == 10)$top_10), 3), 0.55)
  expect_equal(unique(subset(papers, citations == 20)$top_10), 1)
  expect_equal(sum(papers$top_10), 0.1 * 105)
  expect_equal(sum(papers$top_1), 0.01 * 105)
  # Percentile: the middle of the span its ties share.
  expect_equal(unique(subset(papers, citations == 0)$percentile), 100 * 45 / 105)
  expect_equal(unique(subset(papers, citations == 20)$percentile), 100 * 102.5 / 105)
})

test_that("the worked example of the page agrees with the values computed by hand", {
  result <- quiet(citation_percentiles(tiny))
  papers <- result$papers
  expect_equal(papers$paper, tiny$id)
  # Articles of 2020 (n = 10): the three papers cited 8 times fill places 8-10; the top 10% is place 10.
  expect_equal(subset(papers, citations == 8)$top_10, rep(1 / 3, 3))
  expect_equal(subset(papers, citations == 8)$top_1, rep(0.1 / 3, 3))
  expect_equal(subset(papers, citations == 8)$percentile, rep(85, 3))
  expect_equal(subset(papers, type == "Article" & citations == 0)$percentile, c(10, 10))
  expect_equal(subset(papers, citations == 5)$top_10, 0)
  # Conference papers (n = 5): the two cited twice fill places 4-5; the top 10% is the last half place.
  expect_equal(subset(papers, type == "Conference paper" & citations == 2)$top_10, c(0.25, 0.25))
  expect_equal(subset(papers, type == "Conference paper" & citations == 2)$percentile, c(80, 80))
  expect_equal(subset(papers, type == "Conference paper" & citations == 0)$percentile, rep(30, 3))
  # The review alone in 2019: the whole scale, a tenth of it in the top; no class.
  expect_equal(subset(papers, type == "Review")$top_10, 0.1)
  expect_equal(subset(papers, type == "Review")$percentile, 50)
  expect_true(is.na(subset(papers, type == "Review")$class))
  expect_equal(sum(papers$top_10), 1.6)
  # Characteristic scores of the articles: b1 = 36 / 10, b2 = mean(5, 8, 8, 8), b3 = 8.
  articles <- subset(result$sets, type == "Article")
  expect_equal(c(articles$b1, articles$b2, articles$b3), c(3.6, 7.25, 8))
  expect_equal(c(articles$percent_poorly, articles$percent_fairly, articles$percent_remarkably,
                 articles$percent_outstandingly), c(60, 10, 0, 30))
  # Units, by hand.
  units <- result$units
  expect_equal(units$journal, c("Journal Y", "Journal X", "Proc Z"))
  expect_equal(units$papers, c(6, 5, 5))
  expect_equal(units$pp_top_10, 100 * c((1 / 3 + 0.1) / 6, (2 / 3) / 5, 0.5 / 5))
  expect_equal(units$mean_percentile, c((10 + 30 + 55 + 65 + 85 + 50) / 6, (10 + 30 + 45 + 85 + 85) / 5, 50))
  # Journal Y's review has no class, so its percent_outstandingly is 1 of its 5 papers with a class.
  expect_equal(units$percent_outstandingly, c(20, 40, 40))
})

test_that("a real set by hand: the 16 book chapters of 2014 of the learning analytics corpus (review page)", {
  # Counts and books of the 2014 book chapters in the Scopus CSV export of 30 Nov 2026; "LA" is the book
  # Learning Analytics: From Research to Practice (five chapters), "CH" the Cambridge Handbook.
  chapters <- data.frame(
    year = 2014, type = "Book chapter",
    journal = c("LA", "LA", "B3", "B4", "B5", "CH", "B7", "LA", "B9", "B10", "LA", "LA", "B13", "B14", "B15", "B16"),
    cited_by_count = c(25, 38, 4, 0, 61, 371, 6, 50, 4, 40, 19, 829, 2, 0, 0, 8)
  )
  result <- quiet(citation_percentiles(chapters))
  papers <- result$papers
  expect_equal(subset(papers, citations == 0)$percentile, rep(100 * 1.5 / 16, 3))
  expect_equal(subset(papers, citations == 4)$percentile, rep(100 * 5 / 16, 2))
  expect_equal(subset(papers, citations == 829)$percentile, 100 * 15.5 / 16)
  # The top 10% is after place 14.4: 829 on place 16 counts 1, 371 on place 15 counts 0.6.
  expect_equal(subset(papers, citations == 371)$top_10, 0.6)
  expect_equal(subset(papers, citations == 829)$top_1, 0.16)
  expect_equal(sum(papers$top_10), 1.6)
  expect_equal(c(result$sets$b1, result$sets$b2, result$sets$b3), c(1457 / 16, 600, 829))
  la <- subset(result$units, journal == "LA")
  expect_equal(c(la$papers, la$pp_top_10, la$pp_top_1, la$percent_outstandingly), c(5, 20, 3.2, 20))
  expect_equal(la$mean_percentile, (53.125 + 59.375 + 65.625 + 78.125 + 96.875) / 5)
  expect_equal(subset(result$units, journal == "CH")$pp_top_10, 60)
})

test_that("characteristic scores are the means of the truncated samples, by hand", {
  # b1 = 200 / 105; b2 = mean of the 15 papers at or above it = 200 / 15; b3 = mean of the 5 at or above it = 20.
  sets <- quiet(citation_percentiles(example))$sets
  expect_equal(c(sets$b1, sets$b2, sets$b3), c(200 / 105, 200 / 15, 20))
  papers <- quiet(citation_percentiles(example))$papers
  expect_equal(as.character(unique(subset(papers, citations == 0)$class)), "poorly")
  expect_equal(as.character(unique(subset(papers, citations == 10)$class)), "fairly")
  expect_equal(as.character(unique(subset(papers, citations == 20)$class)), "outstandingly")
  expect_equal(c(sets$percent_poorly, sets$percent_fairly, sets$percent_remarkably, sets$percent_outstandingly),
               100 * c(90, 10, 0, 5) / 105)
})

test_that("units sum the shares of their papers", {
  units <- quiet(citation_percentiles(example))$units
  # J C holds papers 71-105: 20 uncited, 10 cited 10 times, 5 cited 20 times.
  jc <- subset(units, journal == "J C")
  expect_equal(jc$pp_top_10, 100 * (10 * 0.55 + 5) / 35, tolerance = 1e-3)
  expect_equal(jc$percent_outstandingly, 100 * 5 / 35)
  expect_equal(subset(units, journal == "J A")$pp_top_10, 0)
})

test_that("each year is its own reference set, and a set nobody cites has no classes", {
  two <- data.frame(year = c(2019, 2019, 2020, 2020), journal = "J", cited_by_count = c(5, 1, 0, 0))
  result <- quiet(citation_percentiles(two))
  expect_equal(nrow(result$sets), 2L)
  # 2019: the paper cited 5 times spans [0.5, 1] of its set, a fifth of it in the top 10%; 2020: two ties over [0, 1].
  expect_equal(result$papers$top_10, c(0.2, 0, 0.1, 0.1))
  expect_true(all(is.na(subset(result$papers, year == 2020)$class)))
})

test_that("the shares agree with a place-by-place oracle on random sets with heavy ties", {
  agree <- vapply(c(11, 12, 13), \(seed) {
    set.seed(seed)
    n <- 60
    corpus <- data.frame(year = sample(2019:2020, n, replace = TRUE), type = sample(c("A", "B"), n, replace = TRUE),
                         journal = sample(c("J1", "J2", "J3"), n, replace = TRUE), cited_by_count = rpois(n, 1))
    papers <- quiet(citation_percentiles(corpus))$papers
    set <- paste(corpus$year, corpus$type)
    by_set <- split(corpus$cited_by_count, set)
    expected <- data.frame(top_10 = unsplit(lapply(by_set, \(v) oracle_set(v, 0.10)$top), set),
                           top_1 = unsplit(lapply(by_set, \(v) oracle_set(v, 0.01)$top), set),
                           percentile = unsplit(lapply(by_set, \(v) oracle_set(v, 0.10)$percentile), set))
    isTRUE(all.equal(papers[c("top_10", "top_1", "percentile")], expected, tolerance = 1e-12,
                     check.attributes = FALSE))
  }, logical(1))
  expect_true(all(agree))
})

test_that("invariants: 10% per set, mean percentile 50, order, shifted and scaled counts change nothing", {
  set.seed(21)
  corpus <- data.frame(id = sprintf("P%03d", 1:200), year = sample(2015:2018, 200, replace = TRUE),
                       type = sample(c("Article", "Conference paper"), 200, replace = TRUE),
                       journal = sample(c("J1", "J2", "J3", "J4"), 200, replace = TRUE),
                       cited_by_count = rgeom(200, 0.3))
  result <- quiet(citation_percentiles(corpus))
  papers <- result$papers
  set <- paste(papers$year, papers$type)
  expect_equal(as.numeric(tapply(papers$top_10, set, sum)), 0.1 * as.numeric(table(set)))
  expect_equal(as.numeric(tapply(papers$percentile, set, mean)), rep(50, length(unique(set))))
  expect_equal(sum(papers$top_10), 20)
  # Each set's class shares sum to 100.
  sums <- with(result$sets, percent_poorly + percent_fairly + percent_remarkably + percent_outstandingly)
  expect_equal(sums, rep(100, nrow(result$sets)))
  measures <- c("percentile", "top_10", "top_1", "class")
  shuffled <- quiet(citation_percentiles(corpus[sample(200), ]))$papers
  expect_equal(shuffled[match(papers$paper, shuffled$paper), measures], papers[measures], ignore_attr = TRUE)
  shifted <- quiet(citation_percentiles(transform(corpus, cited_by_count = cited_by_count + 7)))$papers
  expect_equal(shifted[measures], papers[measures])
  scaled <- quiet(citation_percentiles(transform(corpus, cited_by_count = cited_by_count * 3)))$papers
  expect_equal(scaled[measures], papers[measures])
})

test_that("the percentiles do not depend on the order of the papers", {
  set.seed(9)
  shuffled <- example[sample(nrow(example)), ]
  one <- quiet(citation_percentiles(example))$units
  two <- quiet(citation_percentiles(shuffled))$units
  expect_equal(one, two)
})

test_that("citation_percentiles() refuses bad arguments by class", {
  expect_error(citation_percentiles(example, by = "journal"), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(example, by = c("year", "type", "type")), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(example, by = c("year", NA)), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(data.frame(year = 2020, journal = "J")), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(example[0, ]), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(example, span = c(1990, 1995)), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(transform(example, cited_by_count = NA)), class = "scientometrics_bad_input")
  expect_s3_class(plot(quiet(citation_percentiles(example))), "ggplot")
})

test_that("a bad `unit` is refused by class, not by match.arg()", {
  # Review 2026-11-30 (demo): unit = "author" raised match.arg()'s unclassed simpleError.
  expect_error(citation_percentiles(example, unit = "author"), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(example, unit = c("journal", "year")), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(example, unit = NA_character_), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(tiny, unit = "type", by = "year", min_papers = 0),
               class = "scientometrics_bad_input")
  expect_error(citation_percentiles(tiny, min_papers = c(1, 2)), class = "scientometrics_bad_input")
  # Partial matching, as match.arg() allowed it, still works.
  expect_named(quiet(citation_percentiles(tiny, unit = "jour"))$units, c("journal", "papers", "mean_percentile",
                                                                        "pp_top_10", "pp_top_1",
                                                                        "percent_outstandingly"))
})

test_that("a unit that is also in `by` warns by class: its values are fixed by construction", {
  # Review 2026-11-30 (demo): by = journal with unit = journal silently gave 50 / 10% / 1% for every journal.
  expect_warning(result <- quiet(citation_percentiles(tiny, by = c("year", "journal"))),
                 class = "scientometrics_units_are_sets")
  expect_equal(result$units$pp_top_10, rep(10, 3))
  expect_equal(result$units$pp_top_1, rep(1, 3))
  expect_equal(result$units$mean_percentile, rep(50, 3))
  expect_warning(quiet(citation_percentiles(tiny, unit = "type")), class = "scientometrics_units_are_sets")
  expect_warning(quiet(citation_percentiles(tiny, unit = "year")), class = "scientometrics_units_are_sets")
  # A unit outside `by` does not warn, and compares types within a year.
  expect_no_warning(by_type <- quiet(citation_percentiles(tiny, by = "year", unit = "type")))
  # The 2020 set of 15: the three articles cited 8 times fill places 13-15, the top 10% is the last 1.5 places,
  # so each counts 0.5; the articles hold 1.5 of 10 papers in the top, the conference papers none.
  expect_equal(by_type$units$type, c("Article", "Conference paper", "Review"))
  expect_equal(by_type$units$pp_top_10, c(15, 0, 10))
})

test_that("`id` names the papers, so a result links back to them without row numbers", {
  # Review 2026-11-30 (demo): `paper` was the row number.
  expect_equal(quiet(citation_percentiles(tiny))$papers$paper, tiny$id)
  with_doi <- transform(tiny, doi = sprintf("10.1/%d", 1:16))
  expect_equal(quiet(citation_percentiles(with_doi, id = "doi"))$papers$paper, with_doi$doi)
  # Without an id column, the row numbers (as text, as citation_disruption() and paper_novelty() give them).
  expect_equal(quiet(citation_percentiles(example))$papers$paper, as.character(1:105))
  # Papers left out keep their own identifiers.
  holes <- transform(tiny, cited_by_count = replace(cited_by_count, 2, NA))
  expect_message(left <- citation_percentiles(holes), "1 papers without a citation count")
  expect_false("P02" %in% left$papers$paper)
  expect_error(citation_percentiles(tiny, id = "nothing"), class = "scientometrics_bad_input")
  expect_error(citation_percentiles(transform(tiny, id = "P01")), class = "scientometrics_bad_input")
})

test_that("`min_papers` keeps the units with enough papers, and says how many it left out", {
  expect_message(result <- citation_percentiles(tiny, min_papers = 6), "2 journal units with fewer than 6 papers")
  expect_equal(result$units$journal, "Journal Y")
  # The papers and sets are not touched.
  expect_equal(nrow(result$papers), 16L)
  expect_equal(quiet(citation_percentiles(tiny, min_papers = 1))$units, quiet(citation_percentiles(tiny))$units)
})

test_that("negative or infinite counts are refused; papers without a type form their own set and are said", {
  expect_error(citation_percentiles(transform(tiny, cited_by_count = replace(cited_by_count, 1, -1))),
               class = "scientometrics_bad_input")
  expect_error(citation_percentiles(transform(tiny, cited_by_count = replace(cited_by_count, 1, Inf))),
               class = "scientometrics_bad_input")
  untyped <- transform(tiny, type = replace(type, c(1, 2), NA))
  expect_message(result <- citation_percentiles(untyped), "2 papers without a type form a set of their own")
  expect_equal(subset(result$papers, is.na(type))$set_size, c(2L, 2L))
  expect_equal(nrow(result$sets), 4L)
  # A type written "NA" is not taken for a missing one.
  written <- transform(untyped, type = replace(type, 3, "NA"))
  expect_equal(nrow(quiet(citation_percentiles(written))$sets), 5L)
})

test_that("journals that differ only by capitals are one unit", {
  spelled <- example
  spelled$journal[1:5] <- "j a"
  units <- quiet(citation_percentiles(spelled))$units
  expect_equal(units$journal, c("J A", "J B", "J C"))
  expect_equal(units$papers, c(35, 35, 35))
})

test_that("a set whose papers all have one count has no classes, and papers without a unit are said", {
  # Review 2026-11-30: a single paper, or a set of equal counts, was put in the top class ("outstandingly"),
  # since b1 = b2 = b3 is its own count.
  single <- quiet(citation_percentiles(data.frame(year = 2020, journal = "J", cited_by_count = 3)))
  expect_true(is.na(single$papers$class))
  expect_true(is.na(single$sets$percent_outstandingly))
  # A unit whose papers have no class has no percent_outstandingly (it was 0).
  expect_true(is.na(single$units$percent_outstandingly))
  level <- quiet(citation_percentiles(data.frame(year = 2020, journal = "J", cited_by_count = c(3, 3, 3))))
  expect_true(all(is.na(level$papers$class)))
  expect_equal(level$papers$percentile, rep(50, 3))
  # A set with spread keeps its classes; the shares of the classes sum to 100.
  spread <- quiet(citation_percentiles(example))
  expect_equal(sum(unlist(spread$sets[c("percent_poorly", "percent_fairly", "percent_remarkably",
                                         "percent_outstandingly")])), 100)
  missing_unit <- data.frame(year = 2020, journal = c("J", NA), cited_by_count = c(3, 5))
  expect_message(citation_percentiles(missing_unit), "1 papers without a journal")
})

# ---- Codex review 2026-11-30 ------------------------------------------------------------------------------------

test_that("labels holding the old separator do not merge two reference sets", {
  # Codex review: the set key was paste(..., sep = "\r"), so ("x\ry", "z") and ("x", "y\rz") were one set of two.
  odd <- data.frame(id = c("a", "b"), year = 2020, type = c("x\ry", "x"), journal = c("z", "y\rz"),
                    cited_by_count = c(1, 2))
  expect_warning(result <- quiet(citation_percentiles(odd, by = c("year", "type", "journal"))),
                 class = "scientometrics_units_are_sets")
  expect_equal(nrow(result$sets), 2L)
  expect_equal(result$papers$set_size, c(1L, 1L))
  expect_equal(result$papers$percentile, c(50, 50))
})

test_that("an empty or blank type is a missing type; a missing type is never the text \"NA\"", {
  blank <- transform(tiny, type = replace(type, c(1, 2, 3), c(NA, "", "  ")))
  expect_message(result <- citation_percentiles(blank), "3 papers without a type form a set of their own")
  expect_equal(subset(result$papers, is.na(type))$set_size, c(3L, 3L, 3L))
  written <- transform(blank, type = replace(type, 4, "NA"))
  expect_equal(nrow(quiet(citation_percentiles(written))$sets), 5L)
})

test_that("unit = \"journal\" written out needs a journal; the default falls back to the years", {
  no_journal <- example[c("year", "cited_by_count")]
  expect_warning(expect_message(fallback <- citation_percentiles(no_journal),
                                "no journal in the data; the units are the years"),
                 class = "scientometrics_units_are_sets")
  expect_named(fallback$units, c("year", "papers", "mean_percentile", "pp_top_10", "pp_top_1",
                                 "percent_outstandingly"))
  expect_error(quiet(citation_percentiles(no_journal, unit = "journal")), class = "scientometrics_bad_input")
})

test_that("a paper named by its row keeps its row number in `data` through `span`", {
  # Codex review: the row numbers were counted after `span`, so the 2020 papers of 2019/2020/2020 were "1", "2".
  rows <- data.frame(year = c(2019, 2020, 2020), journal = "J", cited_by_count = c(1, 2, 3))
  expect_equal(quiet(citation_percentiles(rows, span = c(2020, 2020)))$papers$paper, c("2", "3"))
  expect_equal(quiet(citation_percentiles(rows))$papers$paper, c("1", "2", "3"))
})

test_that("a fractional min_papers, or a fractional or infinite year, is refused", {
  expect_error(citation_percentiles(tiny, min_papers = 2.5), class = "scientometrics_bad_input")
  # Codex re-review: the tolerant whole check let 1e8 + 0.5 through.
  expect_error(citation_percentiles(tiny, min_papers = 1e8 + 0.5), class = "scientometrics_bad_input")
  expect_error(.pc_count(2^53, "n"), class = "scientometrics_bad_input")
  expect_identical(.pc_count(5L, "n"), 5L)
  expect_error(citation_percentiles(transform(tiny, year = replace(year, 1, 2020.5))),
               class = "scientometrics_bad_input")
  expect_error(citation_percentiles(transform(tiny, year = replace(year, 1, Inf))),
               class = "scientometrics_bad_input")
})

test_that(".pc_group_codes() gives one code per distinct combination, NA a value of its own", {
  codes <- .pc_group_codes(list(c("a", "a", NA, "NA", "a"), c(1, 1, 1, 1, 2)))
  expect_equal(codes, c(1L, 1L, 2L, 3L, 4L))
  # Invariant: the codes partition the rows exactly as the distinct rows of the columns do.
  set.seed(3)
  columns <- list(sample(c("x", "y", NA), 200, TRUE), sample(c("1", "1\r", NA), 200, TRUE), sample(1:3, 200, TRUE))
  distinct_rows <- nrow(unique(as.data.frame(columns, col.names = c("a", "b", "c"))))
  expect_equal(max(.pc_group_codes(columns)), distinct_rows)
})

# ---- Added in the documentation review: a set of three papers worked by hand -------------------

three <- data.frame(id = c("a", "b", "c"), year = 2020, journal = "J", cited_by_count = c(0, 2, 4))

test_that("three papers cited 0, 2 and 4 times: percentiles, top shares and classes by hand", {
  shares <- quiet(citation_percentiles(three))
  papers <- get_results(shares, "papers")
  # Hazen: 100 (below + equal / 2) / n = 100 * 0.5 / 3, 100 * 1.5 / 3, 100 * 2.5 / 3.
  expect_equal(papers$percentile, c(50 / 3, 50, 250 / 3))
  # The top 10% of 3 places is the last 0.3 of a place, all of it the most cited paper's; the top 1% is 0.03.
  expect_equal(papers$top_10, c(0, 0, 0.3))
  expect_equal(papers$top_1, c(0, 0, 0.03))
  # b1 = mean(0, 2, 4) = 2; b2 = mean(2, 4) = 3; b3 = mean(4) = 4: 0 poorly, 2 fairly, 4 outstandingly.
  expect_identical(as.character(papers$class), c("poorly", "fairly", "outstandingly"))
  sets <- get_results(shares, "sets")
  expect_equal(c(sets$b1, sets$b2, sets$b3), c(2, 3, 4))
  expect_equal(c(sets$percent_poorly, sets$percent_fairly, sets$percent_remarkably, sets$percent_outstandingly),
               c(100, 100, 0, 100) / 3)
  # The journal holds the whole set: 10% in the top 10%, mean percentile 50, one paper in three outstanding.
  units <- get_results(shares, "units")
  expect_equal(c(units$pp_top_10, units$pp_top_1, units$mean_percentile, units$percent_outstandingly),
               c(10, 1, 50, 100 / 3))
})

test_that("citation_percentiles() refuses a min_papers below 1 and an empty `by` by class", {
  expect_error(quiet(citation_percentiles(three, min_papers = 0)), class = "scientometrics_bad_input")
  expect_error(quiet(citation_percentiles(three, by = character())), class = "scientometrics_bad_input")
})

test_that("every paper counted twice changes no percentile, share or class", {
  # Each count twice: a paper with `below` papers under it and `equal` level with it now has 2 below and 2 equal
  # in a set of 2 n, so 100 (below + equal / 2) / n and its top share are the same, and so are the means.
  doubled <- rbind(three, transform(three, id = paste0(id, "2")))
  once <- get_results(quiet(citation_percentiles(three)), "papers")
  twice <- get_results(quiet(citation_percentiles(doubled)), "papers")
  expect_equal(twice$percentile, rep(once$percentile, 2))
  expect_equal(twice$top_10, rep(once$top_10, 2))
  expect_identical(twice$class, rep(once$class, 2))
})
