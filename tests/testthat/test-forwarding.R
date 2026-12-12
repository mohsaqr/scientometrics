# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# How the functions of a subject forward their arguments, and the table of theme_structure().

quietly <- function(expr) suppressMessages(expr)
main_of <- function(result) as.data.frame(result)

# ---- a variable of the caller named as the wrappers name theirs --------------------------------

yearly_papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS", "AI; MOOC", "AI", "MOOC", "LMS",
         "AI", "AI; MOOC", "AI", "LMS", "AI", "AI", "AI", "AI; LMS"),
  TC = seq_len(20), stringsAsFactors = FALSE)

test_that("a bibliography named `engine_` runs through a generated subject function and a decorated analysis", {
  engine_ <- yearly_papers
  expected <- main_of(quietly(keyword_trends(yearly_papers, n = 3)))
  # The counterexample of the review: the wrapper refused the data.
  expect_identical(main_of(quietly(keyword_trends(engine_, n = 3))), expected)
  # An expression that refers to the name.
  expect_identical(main_of(quietly(keyword_trends(engine_[seq_len(nrow(engine_)), ], n = 3))), expected)
  expect_identical(main_of(quietly(keyword_trends(rbind(engine_), n = 3))), expected)
  # A function that forwards its own call, and an analysis given its `plot` by .with_plot().
  expect_identical(main_of(quietly(field_descriptives(engine_, current_year = 2026))),
                   main_of(quietly(field_descriptives(yearly_papers, current_year = 2026))))
  expect_true("plot" %in% names(formals(vocabulary_trends)))
  expect_identical(main_of(quietly(vocabulary_trends(engine_))), main_of(quietly(vocabulary_trends(yearly_papers))))
  # Two wrappers deep: the descriptives of a subject forward to two engines.
  expect_identical(main_of(quietly(keyword_descriptives(engine_, current_year = 2026))),
                   main_of(quietly(keyword_descriptives(yearly_papers, current_year = 2026))))
})

test_that("the name of the caller's variable never changes the result (invariant)", {
  expected <- main_of(quietly(keyword_trends(yearly_papers, n = 2)))
  # Every name the wrappers use for something of their own.
  names_used <- c("engine_", "engine", "call", "frame", "set", "inner", "outer", "wrapper", "field", "what", "defaults",
                  "with_plus", "adds_n", "rows", "result", "n", "plot", "data")
  same <- vapply(names_used, \(name) {
    here <- new.env()
    assign(name, yearly_papers, envir = here)
    got <- eval(substitute(quietly(keyword_trends(VARIABLE, n = 2)), list(VARIABLE = as.name(name))), here)
    identical(main_of(got), expected)
  }, logical(1))
  expect_identical(unname(same), rep(TRUE, length(names_used)))
})

test_that(".forward() calls the engine in the caller's frame, leaves out what was left out, and stays lazy", {
  engine <- function(data, k = nrow(data) * 2, extra, unused) {
    list(missing_k = missing(k), k = k, missing_extra = missing(extra), frame = parent.frame())
  }
  wrapper <- function(data, k = nrow(data) * 2, extra, unused) .forward(match.call(), engine, parent.frame())
  engine_ <- yearly_papers
  here <- environment()
  left_out <- wrapper(engine_)
  expect_true(left_out$missing_k)
  expect_true(left_out$missing_extra)
  # A default that reads another argument is worked out in the engine.
  expect_identical(left_out$k, 40)
  expect_identical(left_out$frame, here)
  # An argument the engine never reads is never evaluated.
  given <- wrapper(engine_, k = nrow(engine_) + 1L, extra = 1, unused = stop("never read"))
  expect_false(given$missing_k)
  expect_identical(given$k, 21L)
  expect_false(given$missing_extra)
  # An argument set by the wrapper takes the place of the caller's.
  setter <- function(data, k = 1) .forward(match.call(), engine, parent.frame(), k = 7)
  expect_identical(setter(engine_, k = 2)$k, 7)
})

test_that("an input that is not a bibliography is still refused by class through the wrappers", {
  engine_ <- "not a data frame"
  expect_error(keyword_trends(engine_), class = "scientometrics_bad_input")
})

# ---- the table of theme_structure() is made of what is kept, and of nothing else ---------------

# Terms written twice in a paper, a term in two cases, a term in every paper with a term kept, an empty paper,
# a missing one, and a paper of terms no other paper has.
repeated_terms <- data.frame(
  DE = c("MOOCS; DROPOUT; LEARNING ANALYTICS; MOOCS; CORE", "MOOCS; DROPOUT; CORE; DROPOUT; DROPOUT",
         "MOOCS; ENGAGEMENT; DROPOUT; CORE", "FEEDBACK; ASSESSMENT; WRITING; CORE; FEEDBACK",
         "FEEDBACK; ASSESSMENT; MOOCS; CORE", "FEEDBACK; WRITING; LEARNING ANALYTICS; CORE",
         "ENGAGEMENT; LEARNING ANALYTICS; MOOCS; CORE; engagement", "ASSESSMENT; WRITING; ENGAGEMENT; CORE",
         "", "ONLY HERE; ALSO ONLY HERE", NA, "WRITING; WRITING; ASSESSMENT; CORE; SINGLETON",
         "DROPOUT; ENGAGEMENT; FEEDBACK; CORE", "LEARNING ANALYTICS; ASSESSMENT; DROPOUT; CORE; MOOCS; MOOCS"),
  TC = c(10, 4, 7, 12, 1, 3, 9, 2, 0, 5, NA, 6, 8, 11), PY = 2011:2024, SR = sprintf("PAPER %02d", 1:14),
  stringsAsFactors = FALSE)

# The table in its dense form: every paper by every term, then the columns and rows kept.
dense_table <- function(data, min_degree, binary) {
  parts <- strsplit(data$DE, ";", fixed = TRUE)
  long <- data.frame(row = rep.int(seq_along(parts), lengths(parts)), term = toupper(trimws(unlist(parts))))
  long <- long[!is.na(long$term) & nzchar(long$term), ]
  full <- unclass(table(factor(long$row, levels = seq_len(nrow(data))), long$term))
  if (binary) full <- (full > 0) * 1
  full <- full[, colSums(full) >= min_degree, drop = FALSE]
  full[rowSums(full) > 0, , drop = FALSE]
}
with_cells <- function(most, code) {
  old <- options(scientometrics.dense_cells = most)
  on.exit(options(old), add = TRUE, after = FALSE)
  code
}

test_that("CA of the terms kept gives the numbers of the dense table, terms written twice counted twice", {
  map <- quietly(theme_structure(repeated_terms, method = "CA"))
  terms <- main_of(map)
  # The values of the unchanged code (git archive of f88b83b), on this fixture.
  expect_identical(terms$term, c("CORE", "MOOCS", "DROPOUT", "ASSESSMENT", "ENGAGEMENT", "FEEDBACK", "WRITING",
                                 "LEARNING ANALYTICS"))
  expect_identical(terms$papers, c(11L, 6L, 5L, 5L, 4L, 4L, 4L, 4L))
  expect_identical(terms$occurrences, c(11L, 8L, 7L, 5L, 5L, 5L, 5L, 4L))
  expect_equal(get_results(map, "dimensions")$eigenvalue,
               c(0.52060829693872701, 0.25602159949321757, 0.19768174382654008, 0.18804049674392906,
                 0.11026636844061673, 0.013535770688658912, 0.0023738623964479517), tolerance = 1e-12)
  expect_equal(abs(terms$dim1),
               c(0.085596832690837302, 0.97448427147007777, 1.3430372703218012, 1.0611277960369374,
                 0.37162682914665374, 1.1174958100706363, 1.8062236695297083, 0.45263308200977903), tolerance = 1e-10)
  # And of the table made the earlier way, every paper by every term first.
  full <- dense_table(repeated_terms, 2, binary = FALSE)
  full <- full[, terms$term, drop = FALSE]
  expect_identical(unname(colSums(full)), as.numeric(terms$occurrences))
  expect_equal(get_results(map, "dimensions")$eigenvalue, .cs_ca(unname(full))$values ^ 2, tolerance = 1e-12)
  expect_identical(get_results(map, "documents")$row, as.integer(rownames(full)))
})

test_that("MCA of the terms kept gives the numbers of the dense table, the term in every paper left out", {
  said <- testthat::capture_messages(map <- theme_structure(repeated_terms, method = "MCA"))
  expect_true(any(grepl("1 terms are in every paper kept and separate none (CORE)", said, fixed = TRUE)))
  expect_true(any(grepl("7 author keywords of 11 kept, at least 2 papers each; 11 of 14 papers", said, fixed = TRUE)))
  terms <- main_of(map)
  expect_identical(terms$term, c("MOOCS", "DROPOUT", "ASSESSMENT", "ENGAGEMENT", "FEEDBACK", "WRITING",
                                 "LEARNING ANALYTICS"))
  expect_equal(get_results(map, "dimensions")$eigenvalue,
               c(0.41668215372735956, 0.18032378766117677, 0.14371226215906496, 0.13165806905850058,
                 0.079593021642179976, 0.042350554286522395, 0.0056801514651943176), tolerance = 1e-12)
  expect_equal(abs(terms$dim1),
               c(0.76057532252168714, 0.85244747988369174, 0.68462776536831282, 0.25651041802674796,
                 0.65702755653936484, 1.1839056508656522, 0.49717061223571907), tolerance = 1e-10)
  full <- dense_table(repeated_terms, 2, binary = TRUE)
  full <- full[, terms$term, drop = FALSE]
  expect_identical(nrow(get_results(map, "documents")), nrow(full))
  expect_equal(get_results(map, "dimensions")$eigenvalue, .cs_mca(unname(full))$values ^ 2, tolerance = 1e-12)
})

test_that(".cs_table() is the table of every paper by every term, cut to what is kept", {
  parts <- strsplit(repeated_terms$DE, ";", fixed = TRUE)
  row <- rep.int(seq_along(parts), lengths(parts))
  term <- toupper(trimws(unlist(parts)))
  here <- !is.na(term) & nzchar(term)
  row <- row[here]
  term <- term[here]
  vocabulary <- sort(unique(term))
  code <- match(term, vocabulary)
  checked <- vapply(c(FALSE, TRUE), \(binary) {
    full <- dense_table(repeated_terms, 2, binary)
    kept_terms <- match(colnames(full), vocabulary)
    kept_rows <- as.integer(rownames(full))
    kept <- code %in% kept_terms
    made <- .cs_table(row[kept], code[kept], kept_rows, kept_terms, binary)
    # Any order of the appearances gives the same table (invariant).
    shuffled <- rev(which(kept))
    again <- .cs_table(row[shuffled], code[shuffled], kept_rows, kept_terms, binary)
    is.double(made) && identical(made, unname(full) + 0) && identical(made, again)
  }, logical(1))
  expect_identical(checked, c(TRUE, TRUE))
  # A term written twice in a paper is 2 in its cell, and 1 when counted once.
  expect_identical(.cs_table(c(1L, 1L, 2L), c(1L, 1L, 1L), 1:2, 1L, binary = FALSE), matrix(c(2, 1), 2L, 1L))
  expect_identical(.cs_table(c(1L, 1L, 2L), c(1L, 1L, 1L), 1:2, 1L, binary = TRUE), matrix(c(1, 1), 2L, 1L))
})

test_that("the order of the papers changes nothing in the terms and the dimensions (invariant)", {
  base <- quietly(theme_structure(repeated_terms, method = "CA"))
  orders <- list(rev(seq_len(14L)), c(8:14, 1:7), c(seq(2L, 14L, 2L), seq(1L, 13L, 2L)))
  same <- vapply(orders, \(order) {
    moved <- quietly(theme_structure(repeated_terms[order, ], method = "CA"))
    identical(main_of(moved)[c("term", "papers", "occurrences")], main_of(base)[c("term", "papers", "occurrences")]) &&
      isTRUE(all.equal(get_results(moved, "dimensions")$eigenvalue, get_results(base, "dimensions")$eigenvalue,
                       tolerance = 1e-10)) &&
      isTRUE(all.equal(abs(main_of(moved)$dim1), abs(main_of(base)$dim1), tolerance = 1e-8))
  }, logical(1))
  expect_identical(same, c(TRUE, TRUE, TRUE))
})

test_that("the size of the table is that of the terms kept, and a table too large is refused by class", {
  # 60 papers, each with two terms of its own: 126 terms, of which `min_degree` keeps 6.
  common <- c("A", "B", "C", "D", "E", "F")
  rare <- data.frame(DE = vapply(seq_len(60L), \(i) paste(c(common[(i + 0:2) %% 6L + 1L], sprintf("R%dA", i), sprintf("R%dB", i)),
                                                           collapse = "; "), character(1)),
                     stringsAsFactors = FALSE)
  # 60 x 6 cells are allowed and 60 x 126 are not: the terms left out take no room.
  map <- with_cells(360, quietly(theme_structure(rare, method = "CA", min_degree = 2, clusters = 2)))
  expect_identical(nrow(main_of(map)), 6L)
  failure <- tryCatch(with_cells(359, quietly(theme_structure(rare, method = "CA", min_degree = 2, clusters = 2))),
                      error = identity)
  expect_s3_class(failure, "scientometrics_too_large")
  expect_s3_class(failure, "scientometrics_bad_input")
  expect_identical(c(failure$papers, failure$terms), c(60L, 6L))
  expect_match(conditionMessage(failure), "min_degree", fixed = TRUE)
  expect_error(with_cells(359, quietly(theme_structure(rare, method = "MCA", min_degree = 2, clusters = 2))),
               class = "scientometrics_too_large")
  expect_error(with_cells(359, quietly(theme_structure(rare, method = "MDS", min_degree = 2, clusters = 2))),
               class = "scientometrics_too_large")
  expect_error(with_cells("many", quietly(theme_structure(rare, method = "CA"))), class = "scientometrics_bad_input")
})

test_that("the size is worked out in doubles: no integer overflows before the refusal", {
  # 50,000 papers by 50,000 terms: a linear index is NA in integers.
  expect_no_warning(failure <- tryCatch(.cs_fits(50000L, 50000L, "CA", most = 2e8), error = identity))
  expect_s3_class(failure, "scientometrics_too_large")
  expect_identical(failure$cells, 2.5e9)
  # The square of the terms counts when it is the larger: MCA and MDS decompose the terms by the terms.
  expect_error(.cs_fits(10L, 100L, "MCA", most = 5000), class = "scientometrics_too_large")
  expect_identical(.cs_fits(10L, 100L, "CA", most = 5000), 1000)
  expect_identical(.cs_fits(100L, 10L, "MCA", most = 5000), 1000)
})
