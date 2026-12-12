# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

test_that("a projected CSV skips byline conversion and preserves derived columns", {
  file <- tempfile(fileext = ".csv")
  on.exit(unlink(file), add = TRUE)
  x <- data.frame(Authors = c("Berg A.; Li B.", "West T."), Year = c(2020, 2021),
                  References = c("T J, 2019, J, P2", NA), EID = 1:2, check.names = FALSE)
  utils::write.csv(x, file, row.names = FALSE)
  for (fast in c(FALSE, if (requireNamespace("data.table", quietly = TRUE)) TRUE)) {
    read <- function(only = NULL) suppressMessages(.sc_csv_tidy(file, fast = fast, only = only))
    full <- read()
    expect_identical(read("authors_raw"), full["authors_raw"])
    expect_identical(read("authors"), full["authors"])
    expect_identical(read(c("year", "references")), full[c("year", "references")])
  }
  local_mocked_bindings(.bb_full_names = function(...) stop("unexpected byline conversion"))
  expect_identical(suppressMessages(.sc_csv_tidy(file, only = "year")), full["year"])
})

test_that("CSV estimates reflect projected string lengths and retain the full budget on short files", {
  file <- tempfile(fileext = ".csv")
  on.exit(unlink(file), add = TRUE)
  x <- data.frame(Year = 1:128, Abstract = strrep("a", 6000), EID = 1:128)
  utils::write.csv(x, file, row.names = FALSE)
  bytes <- 2^30
  expect_lt(.rd_csv_peak(file, bytes, "year", NULL, "source_id"), bytes)
  expect_equal(.rd_csv_peak(file, bytes, NULL, NULL, "source_id"), bytes * .rd_memory_file)
  x$Authors <- strrep("Berg A.; Li B.; ", 200)
  utils::write.csv(x, file, row.names = FALSE)
  expect_equal(.rd_csv_peak(file, bytes, "authors_raw", NULL, "source_id"),
               .rd_csv_peak(file, bytes, "authors", NULL, "source_id"))
  utils::write.csv(x[1:3, ], file, row.names = FALSE)
  expect_equal(.rd_csv_peak(file, bytes, "year", NULL, "source_id"), bytes * .rd_memory_file)
})

test_that("large lists retain slots and repair Scopus authors only in eligible records", {
  cells <- rep(c("Lee, Kim; ; Li, Ben", "Smith, Jay, Jr.", NA_character_), 17000L)
  expect_identical(.bb_full_names(cells), rep(c("Kim Lee; ; Ben Li", "Jay Smith Jr.", NA_character_), 17000L))
  old <- "Kim J., Title (2001) Journal; Roe K., Work (2012) Journal"
  new <- "A K.; B J., Title, (2020); Lee M., Journal, (2021)"
  x <- rep(c(old, new, NA_character_, "A K.; No year"), 10001L)
  fixed <- .rf_scopus_repair(x)
  expect_equal(fixed$repaired, 10001)
  expect_identical(fixed$references, rep(c(old, sub(";", ",", new, fixed = TRUE), NA_character_, "A K.; No year"), 10001L))
})

test_that("spelling counts add across paper batches with repeated, blank and repaired lists", {
  cells <- rep(c(NA_character_, "", "Kim J.; Doe A., T, (2009); A, 2001; A, 2001",
                 "Lee A. Title. J. 2001;1(2):1-9.; A, 2001"), 501L)
  expect_identical(.ct_split(cells, ";"), .ct_split(cells, ";", block = 99L))
  counts <- .ct_counts(cells, ";", block = 11L)
  expect_identical(counts, .ct_counts(cells, ";"))
  expect_identical(counts$citations[counts$reference == "A, 2001"], 1503L)
  expect_identical(counts$papers[counts$reference == "A, 2001"], 1002L)
  expect_identical(.bb_split_values(cells, ";", block = 7L), .bb_split_values(cells, ";"))
})

test_that("paper boundaries preserve deduplication and exact pooled age statistics", {
  paper <- rep(c(2L, 7L, 8L, 11L, 20L), c(2, 9, 3, 5, 2))
  work <- rep(c("A", "B", NA_character_), length.out = length(paper))
  year <- ifelse(paper < 10, 2019, 2020)
  age <- c(NA, NA, 1:9, 4, 5, 4, 2, 3, 1000, -1, 0, NA, NA)
  long <- data.frame(paper = paper, citing_year = year, cited_year = year - age, id = paste0("P", paper))
  expect_identical(.rf_repeats(paper, work, 2L), duplicated(data.frame(paper, work)) & !is.na(work))
  single <- .rf_ages(long, 3, 5, 100)
  expect_identical(.rf_ages(long, 3, 5, 100, block = 2L), single)
  expect_identical(.rf_ages(long[nrow(long):1L, ], 3, 5, 100, block = 4L), single)
  expect_equal(single$ages$median_age, c(stats::median(c(1:9, 4, 5, 4)), 2))
  expect_equal(single$papers$sd_age, c(stats::sd(1:9), stats::sd(c(4, 5, 4)), stats::sd(c(2, 3, 0))))
  expect_identical(single$papers$id, c("P7", "P8", "P11"))
  expect_equal(single$outside, 2)
})

test_that("batched parsing resolves conflicts across batches", {
  texts <- c("Lee A, 2000, J, V1, P1, DOI 10.1234/one", "Smith B, 1990, J, V1, P2",
             "Lee A, 2000, J, V2, P1", "Lee A, 2000, J, V1, P1, DOI 10.1234/two")
  d <- data.frame(year = 2020L, references = texts)
  expected <- suppressMessages(reference_extract(d))
  local_mocked_bindings(.rr_lot = 2L)
  expect_identical(suppressMessages(reference_extract(d)), expected)
  expect_length(unique(expected$references$work), 4L)
})

test_that("candidate expansion keeps distinct targets and ignores redundant identifier lookups", {
  expect_identical(.ct_join_keys(c("a", NA, "b", "a"), c("b", "a", NA, "a")),
                   list(left = c(1L, 1L, 3L, 4L, 4L), right = c(2L, 4L, 1L, 2L, 4L)))
  d <- data.frame(source_id = c("PMID: 12345", "PMID: 67891"), pmid = c("12345", "67891"),
                  references = c(NA_character_, "Smith J, Original study, 2020, Journal X PMID: 12345"))
  expect_identical(suppressMessages(reference_match(d, by = "doi"))$matches$candidates, 1L)
  expect_identical(suppressMessages(reference_match(rbind(d, d[1, ]), by = "doi"))$matches$candidates, c(2L, 2L))
})

test_that("sparse factorial projections agree with dense ones up to axis signs", {
  skip_if_not_installed("Matrix")
  set.seed(42)
  x <- matrix(sample(0:2, 1000, replace = TRUE), ncol = 10L)
  for (method in c("CA", "MCA")) {
    if (method == "MCA") x <- 1 * (x > 0)
    sparse <- Matrix::Matrix(x, sparse = TRUE)
    fit <- if (method == "CA") .cs_sparse_ca(sparse) else .cs_mca(sparse)
    expected <- if (method == "CA") .cs_ca(x) else .cs_mca(x)
    flip <- sign(colSums(fit$col_standard * expected$col_standard))
    expect_equal(fit$values, expected$values, tolerance = 1e-10)
    expect_equal(sweep(fit$row_standard, 2L, flip, "*"), expected$row_standard, tolerance = 1e-9)
    expect_equal(sweep(fit$col_standard, 2L, flip, "*"), expected$col_standard, tolerance = 1e-9)
  }
  expect_error(.cs_fits(4e6, 20000, "CA", sparse = TRUE), class = "scientometrics_too_large")
})

test_that("a modern Scopus byline does not suppress legacy conversion on other rows", {
  x <- data.frame(authors_short = c("Doe J., Roe R.", "Doe J.; Roe R.", "Berg C., II"),
                  author_ids = c("1;2;", "1; 2", "3;"))
  converted <- .sc_names_with_initials(x)
  expect_identical(converted$authors_raw, x$authors_short)
  expect_identical(converted$authors_short, c("Doe J.; Roe R.", "Doe J.; Roe R.", "Berg C., II"))
})

test_that("large year vectors retain rounding and input diagnostics across boundaries", {
  year <- rep(2001, 500003L)
  year[500001L] <- 2001 + 1e-10
  expect_identical(.bb_years(year), round(year))
  year[c(1L, 500003L)] <- c(2000.5, Inf)
  expect_error(.bb_years(year), "2 values are not")
})

test_that("large Lotka tail batches preserve draws and caller RNG state", {
  set.seed(522)
  expected <- .lk_draws(25000L, 1.15, 100L, reach = 500L, head = 10L)
  next_draw <- stats::runif(1)
  set.seed(522)
  total <- .lk_draws(25000L, 1.15, 100L, reach = 500L, head = 10L,
                     evaluate = function(x) sum(x$tail_level))
  expect_equal(total, sum(expected$tail_level))
  expect_identical(stats::runif(1), next_draw)
})
