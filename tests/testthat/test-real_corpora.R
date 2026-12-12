# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Whole exports of two fields, read and analysed end to end: learning analytics (Scopus CSV and BibTeX, Web of
# Science, OpenAlex, Dimensions, ERIC, Lens, RIS, Paperpile) and computing education (OpenAlex JSON lines). The
# files are the owner's and are not shipped. To run these tests, set SCIENTOMETRICS_REAL_DATA to a folder with
# one subfolder per export, named as in `real_papers`; an export whose folder is missing is skipped. Every
# analysis is run on every export, so a full run takes about an hour.

real_papers <- c(la_scopus_refs = 12206L, la_scopus = 11037L, la_scopus_bib = 12569L, la_openalex = 14612L,
                 la_wos = 4264L, la_dimensions = 13222L, la_eric = 2815L, lens = 2498L, ris_a = 623L, ris_b = 370L,
                 paperpile_a = 11485L, paperpile_b = 1944L, ce_openalex = 6645L)

real_read <- local({
  read <- new.env(parent = emptyenv())
  \(name) {
    root <- Sys.getenv("SCIENTOMETRICS_REAL_DATA")
    skip_if(!nzchar(root), "SCIENTOMETRICS_REAL_DATA is not set")
    folder <- file.path(root, name)
    skip_if_not(dir.exists(folder), sprintf("no export %s", name))
    if (is.null(read[[name]])) read[[name]] <- suppressMessages(data_read(folder))
    read[[name]]
  }
})

# Every analysis of every subject, every network, and the verbs that read the whole corpus.
real_calls <- function(papers) {
  subjects <- scientometrics:::.subjects
  analyses <- unlist(lapply(names(subjects), \(subject) {
    chosen <- c(subjects[[subject]]$core, subjects[[subject]]$more)
    stats::setNames(lapply(chosen, \(analysis) \() getExportedValue("scientometrics", subject)(papers, analysis = analysis)),
                    paste(subject, chosen, sep = ":"))
  }), recursive = FALSE)
  analyses[["themes:evolution"]] <- \() {
    years <- unique(round(stats::quantile(papers$year, c(0.4, 0.75), na.rm = TRUE, names = FALSE)))
    themes(papers, analysis = "evolution", years = years, seed = 1234)
  }
  kinds <- c("authors", "keywords", "countries", "institutions", "sources", "references", "documents")
  networks_made <- stats::setNames(lapply(kinds, \(kind) \() networks(papers, network = kind)), paste0("networks:", kinds))
  c(analyses, networks_made, list(
    data_clean = \() data_clean(papers, references = TRUE),
    reference_clean = \() reference_clean(papers, decisions = tempfile(fileext = ".csv")),
    author_clean = \() author_clean(papers, decisions = tempfile(fileext = ".csv")),
    data_deduplicate = \() data_deduplicate(papers),
    data_descriptives = \() data_descriptives(papers, current_year = 2026, seed = 1),
    citation_disruption = \() citation_disruption(papers)))
}

# What a call ends in: "ok", "refused" (the package's own error: a column or a year the export lacks), or the
# message of any other error.
real_outcome <- function(call) {
  tryCatch({
    suppressWarnings(suppressMessages(call()))
    "ok"
  }, scientometrics_bad_input = \(e) "refused", error = \(e) conditionMessage(e))
}

for (name in names(real_papers)) {
  test_that(sprintf("the export %s is read whole, one row per record", name), {
    skip_on_cran()
    papers <- real_read(name)
    expect_identical(nrow(papers), real_papers[[name]])
    expect_false(anyDuplicated(papers$id) > 0L)
    dated <- papers$year[!is.na(papers$year)]
    expect_true(all(dated >= 1800 & dated <= 2030))
    expect_true(length(dated) > nrow(papers) / 2)
  })

  test_that(sprintf("every analysis of %s runs, or refuses with the package's own error", name), {
    skip_on_cran()
    papers <- real_read(name)
    outcomes <- vapply(real_calls(papers), real_outcome, character(1))
    expect_identical(outcomes[!outcomes %in% c("ok", "refused")], stats::setNames(character(), character()))
    expect_true(sum(outcomes == "ok") >= 40L)
  })

  test_that(sprintf("the descriptives of %s do not depend on the order of the papers", name), {
    skip_on_cran()
    papers <- real_read(name)
    turned <- papers[rev(seq_len(nrow(papers))), ]
    keep_order <- \(x) suppressWarnings(suppressMessages(as.data.frame(authors(x, analysis = "descriptives", n = Inf))))
    by_author <- \(table) table[order(table[[1L]]), , drop = FALSE]
    expect_equal(by_author(keep_order(turned)), by_author(keep_order(papers)), ignore_attr = TRUE)
  })
}

test_that("the papers of learning analytics cite each other, and the citations are found", {
  skip_on_cran()
  papers <- real_read("la_scopus_refs")
  local <- suppressMessages(as.data.frame(citations(papers, analysis = "local", n = Inf)))
  expect_identical(nrow(local), 12206L)
  # Measured 2026-12-11: 51,860 citations among the papers, 566 to Siemens and Long's "Learning Analytics: The
  # Emergence of a Discipline".
  expect_true(sum(local$lcs) > 40000L)
  expect_identical(local$title[which.max(local$lcs)], "Learning Analytics: The Emergence of a Discipline")
  # A paper cited more often in the corpus than Scopus counts is a reference matched by its title to a work of the
  # same title (a chapter, a preprint): 153 papers, 360 citations, on 2026-12-11. It stays rare.
  expect_true(mean(local$lcs > local$gcs, na.rm = TRUE) < 0.02)
})

test_that("computing education from OpenAlex has its references, countries and authors", {
  skip_on_cran()
  papers <- real_read("ce_openalex")
  expect_true(mean(!is.na(papers$references)) > 0.5)
  expect_true(mean(!is.na(papers$country)) > 0.3)
  links <- suppressMessages(as.data.frame(networks(papers, network = "authors")))
  expect_true(nrow(links) >= 20L)
  expect_true(all(links$count >= 1L & links$from != links$to))
})
