# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# `cited`: the references of papers read without them, from the table of reference_read().

quietly <- function(code) suppressMessages(code)

# Three Scopus CSV exports, twenty papers each, six references a paper drawn from thirty cited works.
network_folder <- function() {
  folder <- tempfile("net")
  dir.create(folder)
  pool <- sprintf("Author%02d X., Work number %02d about things, (20%02d) Journal %s, %d, pp. %d-%d", 1:30, 1:30, 1:30 %% 20,
                  LETTERS[1 + (1:30) %% 5], 1:30, 1:30, 1:30 + 9)
  # Drawn by rule, not at random: paper i of file k cites the works i, i + k, i + 2k, ... (six of them).
  invisible(lapply(1:3, \(k) {
    cells <- vapply(1:20, \(i) paste(pool[1 + (i + k * (0:5)) %% 30], collapse = "; "), character(1))
    table <- data.frame(Authors = sprintf("Berg A.; Writer%d B.", 1 + (1:20 + k) %% 8),
                        `Author full names` = sprintf("Berg, Anna (1); Writer%d, Bo (2)", 1 + (1:20 + k) %% 8),
                        Title = sprintf("Title %d %d", k, 1:20), Year = as.character(2018 + (1:20 + k) %% 6),
                        `Source title` = paste("Journal", LETTERS[1 + (1:20) %% 4]), `Cited by` = "1", References = cells,
                        EID = sprintf("2-s2.0-%d%02d", k, 1:20), check.names = FALSE)
    utils::write.csv(table, file.path(folder, sprintf("export%d.csv", k)), row.names = FALSE)
  }))
  folder
}

test_that("the networks of papers read without their references, given `cited`, are those of the papers read whole", {
  skip_on_cran()
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  folder <- network_folder()
  whole <- quietly(data_read(folder))
  papers <- quietly(data_read(folder, drop = "references"))
  cited <- quietly(reference_read(folder, id = "id"))
  expect_false("references" %in% names(papers))
  cases <- list(list(network = "references"), list(network = "documents", type = "coupling"),
                list(network = "authors", type = "coupling"), list(network = "authors", type = "co_citation"),
                list(network = "sources", type = "co_citation"), list(network = "sources", type = "coupling"),
                list(network = "references", window = 3), list(network = "references", span = c(2019, 2022)))
  same <- vapply(cases, \(case) {
    from_text <- quietly(do.call(networks, c(list(whole), case)))
    from_table <- quietly(do.call(networks, c(list(papers, cited = cited), case)))
    isTRUE(all.equal(from_table, from_text))
  }, logical(1))
  expect_true(all(same))
  # By hand: paper 1 of file 1 cites the works 2 to 7, so works 2 and 3 are cited together at least once.
  links <- get_results(quietly(networks(papers, network = "references", cited = cited, n = "all")), "edges")
  expect_true(nrow(links) > 0L)
})

test_that("invariant: papers in another order, or fewer papers, give the network of those papers", {
  skip_on_cran()
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  folder <- network_folder()
  whole <- quietly(data_read(folder))
  papers <- quietly(data_read(folder, drop = "references"))
  cited <- quietly(reference_read(folder, id = "id"))
  sorted_links <- \(x) {
    links <- get_results(x, "edges")
    ends <- t(apply(links[c("from", "to")], 1L, sort))
    sort(paste(ends[, 1L], ends[, 2L], links$weight))
  }
  expected <- sorted_links(quietly(networks(whole, network = "references", n = "all")))
  backwards <- papers[rev(seq_len(nrow(papers))), ]
  expect_identical(sorted_links(quietly(networks(backwards, network = "references", n = "all", cited = cited))), expected)
  # The papers of 2020 to 2022 alone: the references of the others are left out, and it is said.
  some <- quietly(data_filter(papers, include = 2020:2022))
  some_whole <- quietly(data_filter(whole, include = 2020:2022))
  expect_message(networks(some, network = "references", n = "all", cited = cited), "are of papers that are not in `data`")
  expect_identical(sorted_links(quietly(networks(some, network = "references", n = "all", cited = cited))),
                   sorted_links(quietly(networks(some_whole, network = "references", n = "all"))))
})

test_that("a bad `cited` is refused by class", {
  skip_on_cran()
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  folder <- network_folder()
  whole <- quietly(data_read(folder))
  papers <- quietly(data_read(folder, drop = "references"))
  cited <- quietly(reference_read(folder, id = "id"))
  without_id <- quietly(reference_read(folder))
  other_ids <- quietly(reference_read(folder, id = "source_id"))
  expect_error(networks(papers, network = "references", cited = papers), class = "scientometrics_bad_input")
  expect_error(networks(papers, network = "references", cited = without_id), class = "scientometrics_bad_input")
  expect_error(networks(papers, network = "references", cited = other_ids), class = "scientometrics_bad_input")
  expect_error(quietly(networks(whole, network = "references", cited = cited)), class = "scientometrics_bad_input")
  expect_error(quietly(networks(papers, network = "references", cited = cited, remove = "x")), class = "scientometrics_bad_input")
  # Without `cited`, papers without references have none to link.
  expect_error(quietly(networks(papers, network = "references")), class = "scientometrics_bad_input")
})

test_that("references already apart are taken as they are", {
  apart <- list(c("A, 2001", "B, 2002"), character(), c("A, 2001", NA, ""))
  expect_identical(.ct_split(apart, ";"), data.frame(paper = c(1L, 1L, 3L), reference = c("A, 2001", "B, 2002", "A, 2001")))
  expect_identical(.ct_split(c("A, 2001; B, 2002", NA, "A, 2001"), ";"), .ct_split(apart, ";"))
})

# Sixty papers in three files: each cites six works of a pool of thirty and, by DOI, the two papers before it.
citing_folder <- function() {
  folder <- tempfile("citing")
  dir.create(folder)
  pool <- sprintf("Author%02d X., Work number %02d about things, (20%02d) Journal %s, %d, pp. %d-%d", 1:30, 1:30, 1:30 %% 20,
                  LETTERS[1 + (1:30) %% 5], 1:30, 1:30, 1:30 + 9)
  doi <- \(paper) sprintf("10.1000/p%03d", paper)
  invisible(lapply(1:3, \(k) {
    papers <- (k - 1L) * 20L + 1:20
    cells <- vapply(papers, \(i) {
      earlier <- if (i > 2L) sprintf("Berg A., Title %d, (%d) Journal A, 1, pp. 1-2, DOI %s", i - 1:2, 2010 + (i - 1:2) %/% 5, doi(i - 1:2))
      paste(c(pool[1 + (i + k * (0:5)) %% 30], earlier), collapse = "; ")
    }, character(1))
    table <- data.frame(Authors = "Berg A.; Stone B.", `Author full names` = "Berg, Anna (1); Stone, Bo (2)",
                        Title = sprintf("Title %d", papers), Year = as.character(2010 + papers %/% 5),
                        `Source title` = paste("Journal", LETTERS[1 + papers %% 4]), `Cited by` = as.character(papers %% 7),
                        DOI = doi(papers), References = cells, EID = sprintf("2-s2.0-%03d", papers), check.names = FALSE)
    utils::write.csv(table, file.path(folder, sprintf("export%d.csv", k)), row.names = FALSE)
  }))
  folder
}

test_that("every verb that reads the references gives, with `cited`, what it gives of the papers read whole", {
  skip_on_cran()
  skip_if_not_installed("bibnets")
  folder <- citing_folder()
  whole <- quietly(data_read(folder))
  papers <- quietly(data_read(folder, drop = "references"))
  cited <- quietly(reference_read(folder, id = "id"))
  cases <- list(list(reference_ranking), list(reference_ranking, field = "author"), list(reference_ranking, field = "source"),
                list(reference_years), list(reference_match), list(citation_local), list(citation_historiograph),
                list(citation_disruption, min_citations = 1, shared = 1), list(paper_novelty),
                list(paper_novelty, pairs = "references"))
  same <- vapply(cases, \(case) {
    from_text <- quietly(do.call(case[[1L]], c(list(whole), case[-1L])))
    from_table <- quietly(do.call(case[[1L]], c(list(papers, cited = cited), case[-1L])))
    isTRUE(all.equal(from_table, from_text))
  }, logical(1))
  expect_true(all(same))
  # By hand: each paper from the third on cites the two before it (58 papers, 116 links). Paper 3 is cited by
  # papers 4 and 5, paper 59 by paper 60 alone, paper 60 by none.
  expect_identical(nrow(get_results(quietly(reference_match(papers, cited = cited)), "matches")), 116L)
  local <- get_results(quietly(citation_local(papers, cited = cited, n = "all")), "local_citations")
  expect_equal(local$lcs[match(c("P00003", "P00059", "P00060"), local$id)], c(2, 1, 0))
})

test_that("each of those verbs refuses a bad `cited` by class", {
  folder <- citing_folder()
  papers <- quietly(data_read(folder, drop = "references"))
  verbs <- list(reference_ranking, reference_years, reference_match, citation_local, citation_historiograph,
                citation_disruption, paper_novelty)
  refused <- vapply(verbs, \(verb) {
    inherits(tryCatch(quietly(verb(papers, cited = papers)), error = \(e) e), "scientometrics_bad_input")
  }, logical(1))
  expect_true(all(refused))
})

# Four papers: Tedre in two spellings (capitals and spacing), Saqr in two titles under one DOI, Lopez in one.
spelled_papers <- function() {
  data_tidy(data.frame(id = paste0("p", 1:4), year = c(2020, 2021, 2022, 2023), references = c(
    "TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020); SAQR M., NETWORKS, PLOS ONE, 5, (2019), 10.1371/journal.pone.0001",
    "Tedre M., Computing  education, ACM, pp. 1-9, (2020); LOPEZ S., TRANSITIONS, J LEARN ANAL, 3, PP. 4-8, (2018)",
    "TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020); SAQR M., NETWORKS IN LEARNING, PLOS ONE, 5, (2019), 10.1371/JOURNAL.PONE.0001",
    "LOPEZ S., TRANSITIONS, J LEARN ANAL, 3, PP. 4-8, (2018)")))
}

test_that("reference_list() of the table is reference_list() of the papers", {
  papers <- spelled_papers()
  table <- quietly(reference_extract(papers, id = "id"))
  of_table <- quietly(reference_list(table))
  expect_equal(of_table, quietly(reference_list(papers)))
  listed <- get_results(of_table)
  # By hand: Tedre in capitals is cited by papers 1 and 3 of the 4, Lopez by papers 2 and 4.
  expect_identical(listed$papers, c(2L, 2L, 1L, 1L, 1L))
  expect_equal(listed$percent_papers, c(50, 50, 25, 25, 25))
  expect_error(reference_list(table, n = 2.5), class = "scientometrics_bad_input")
})

test_that("reference_clean() of the table is the table of the cleaned papers", {
  papers <- spelled_papers()
  table <- quietly(reference_extract(papers, id = "id"))
  same <- vapply(list("conservative", "doi", c("doi", "title", "page")), \(kinds) {
    of_table <- quietly(reference_clean(table, include = kinds))
    of_papers <- quietly(reference_extract(quietly(reference_clean(papers, include = kinds)), id = "id"))
    isTRUE(all.equal(of_table, of_papers))
  }, logical(1))
  expect_true(all(same))
  # By hand: the two spellings of Tedre become one, so 5 spellings are 4; by DOI the two of Saqr too, 3.
  expect_message(cleaned <- reference_clean(table), "5 spellings are 4 works")
  expect_identical(length(unique(get_results(cleaned)$reference)), 4L)
  by_doi <- quietly(reference_clean(table, include = "doi"))
  expect_identical(length(unique(get_results(by_doi)$reference)), 3L)
  expect_identical(length(unique(get_results(by_doi)$work)), 3L)
  # Invariant: cleaned again, nothing changes; and it is still a table the reference_ verbs take.
  expect_equal(quietly(reference_clean(cleaned)), cleaned)
  expect_no_error(quietly(reference_age(cleaned)))
  expect_error(reference_clean(table, threshold = 2), class = "scientometrics_bad_input")
})

test_that("the coupling, the trends of the field and the descriptives give, with `cited`, what they give of the papers read whole", {
  skip_on_cran()
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  folder <- citing_folder()
  whole <- quietly(data_read(folder))
  papers <- quietly(data_read(folder, drop = "references"))
  cited <- quietly(reference_read(folder, id = "id"))
  cases <- list(list(network_of, network = "references"),
                list(network_coupling, minfreq = 1, runs = 2, label_field = NULL, seed = 1),
                list(network_coupling, analysis = "sources", minfreq = 1, runs = 2, label_field = NULL, seed = 1),
                list(network_coupling, minfreq = 1, runs = 2, label_field = NULL, impact = "local", seed = 1),
                list(field_trends), list(data_descriptives, current_year = 2026, seed = 1))
  same <- vapply(cases, \(case) {
    from_text <- suppressWarnings(quietly(do.call(case[[1L]], c(list(whole), case[-1L]))))
    from_table <- suppressWarnings(quietly(do.call(case[[1L]], c(list(papers, cited = cited), case[-1L]))))
    isTRUE(all.equal(from_table, from_text))
  }, logical(1))
  expect_true(all(same))
  refused <- vapply(list(network_of, network_coupling, field_trends, data_descriptives), \(verb) {
    inherits(tryCatch(quietly(verb(papers, cited = papers)), error = \(e) e), "scientometrics_bad_input")
  }, logical(1))
  expect_true(all(refused))
  expect_error(quietly(network_of(papers, network = "references", cited = cited, remove = "x")), class = "scientometrics_bad_input")
})

test_that("a cell is filled when its text is not blank, or its list of references is not empty", {
  expect_identical(.bb_cell_filled(c("a", "", NA, " ")), c(TRUE, FALSE, FALSE, FALSE))
  expect_identical(.bb_cell_filled(list("a", character(), c("a", "b"))), c(TRUE, FALSE, TRUE))
  # By hand: three distinct references as written, from a list as from cells of text.
  apart <- data.frame(id = 1:2)
  apart$CR <- list(c("A, 2001", "B, 2002"), c("A, 2001", "C, 2003"))
  expect_identical(.bb_references(apart, ";"), 3L)
  expect_identical(.bb_references(data.frame(CR = c("A, 2001; B, 2002", "A, 2001; C, 2003")), ";"), 3L)
})

test_that("a span with `cited` lays out the references of its papers alone, and gives what the papers read whole give", {
  skip_on_cran()
  folder <- network_folder()
  on.exit(unlink(folder, recursive = TRUE), add = TRUE, after = FALSE)
  whole <- quietly(data_read(folder))
  bare <- quietly(data_read(folder, drop = "references"))
  table <- quietly(reference_read(folder, id = "id"))
  span <- c(2019, 2021)
  inside <- sum(whole$year >= 2019 & whole$year <= 2021)
  joined <- .bb_cited(.bb_check(bare), table, "test", span)
  expect_identical(nrow(joined), inside)
  expect_identical(sum(lengths(joined$CR)), 6L * inside)
  # Papers left out by the span are the caller's wish: nothing is said of their references.
  expect_no_message(.bb_cited(.bb_check(bare), table, "test", span))
  expect_message(.bb_cited(.bb_check(bare[1:5, ]), table, "test"), "left out")
  expect_identical(as.data.frame(quietly(reference_ranking(bare, cited = table, span = span))),
                   as.data.frame(quietly(reference_ranking(whole, span = span))))
  # References that are not counted are not laid beside the papers, and the papers are described all the same.
  expect_no_error(quietly(data_descriptives(bare, references = FALSE, cited = table, fields = "sources", seed = 1)))
})
