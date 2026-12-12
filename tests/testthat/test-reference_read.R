# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# reference_read(): the table of reference_extract(), made from the files one at a time.

quietly <- function(code) suppressMessages(code)
tables <- function(x) unclass(x)$references

# Three Scopus CSV exports whose references need the whole corpus to be told apart: one first author, year and
# page in two volumes (files 1 and 2) and with two DOIs (files 1 and 3); a work cited twice in one paper; a paper
# without a year; references that name no work.
cited_folder <- function(order = 1:3) {
  folder <- tempfile("cited")
  dir.create(folder)
  references <- list(
    c("SMITH J, 2001, J APPL, V12, P1; SMITH J, 2001, J APPL, V12, P1; DOE A, 1999, BOOK TITLE HERE; (2019)",
      "Roe K., A title of a work, (2012) Journal, 2, pp. 3-4; SMITH J, 2001, P1",
      "LEE B, 2005, J X, V3, P9, DOI 10.1000/aaa"),
    c("SMITH J, 2001, J OTHER, V13, P1; Roe K., A title of a work, (2012) Journal, 2, pp. 3-4",
      "KIM C, 2010, J Z, V1, P5",
      ""),
    c("DOE A, 1999, BOOK TITLE HERE; Smith J., Another work entirely, (2015) Journal, 5, pp. 10-20",
      "LEE B, 2005, J Y, V3, P9, DOI 10.1000/bbb; LEE B, 2005, P9",
      "n.d."))
  years <- list(c("2020", "2021", "2022"), c("2020", "", "2023"), c("2019", "2024", "2024"))
  invisible(lapply(seq_along(order), \(place) {
    k <- order[place]
    table <- data.frame(Authors = "Berg A.", `Author full names` = "Berg, Anna (1)", Title = sprintf("Title %d%d", k, 1:3),
                        Year = years[[k]], `Source title` = "Journal", `Cited by` = "1", References = references[[k]],
                        EID = sprintf("2-s2.0-%d%d", k, 1:3), check.names = FALSE)
    utils::write.csv(table, file.path(folder, sprintf("export%d.csv", place)), row.names = FALSE)
  }))
  folder
}

test_that("the table is the one reference_extract() makes of the files read together, keys split across files included", {
  skip_on_cran()
  folder <- cited_folder()
  whole <- quietly(data_read(folder))
  together <- quietly(reference_extract(whole))
  apart <- quietly(reference_read(folder))
  expect_identical(tables(apart), tables(together))
  expect_identical(attr(apart, "describe")$identity, "work")
  expect_equal(apart, together)
  works <- tables(apart)$work
  # By hand: the two volumes of SMITH 2001 P1 are two works, and the reference without a volume a third key.
  expect_true(all(c("SMITH|2001|P1|V12", "SMITH|2001|P1|V13", "SMITH|2001|P1") %in% works))
  # The two DOIs of LEE 2005 P9 are two works; the reference without a DOI keeps the key without one.
  expect_identical(sum(grepl("^LEE\\|2005\\|P9\\|D", works)), 2L)
  expect_true("LEE|2005|P9" %in% works)
  # Six of nine papers have a dated reference; the paper without a year (row 5) gives none.
  expect_false(5L %in% tables(apart)$paper)
})

test_that("identity, span, id and cores give the table of reference_extract()", {
  skip_on_cran()
  skip_on_os("windows")
  folder <- cited_folder()
  whole <- quietly(data_read(folder))
  cases <- expand.grid(identity = c("work", "text"), cores = 1:2, stringsAsFactors = FALSE)
  same <- mapply(\(identity, cores) {
    together <- quietly(reference_extract(whole, identity = identity, id = "source_id", span = c(2020, 2023)))
    apart <- quietly(reference_read(folder, identity = identity, id = "source_id", span = c(2020, 2023), cores = cores))
    identical(tables(apart), tables(together))
  }, cases$identity, cases$cores)
  expect_true(all(same))
  expect_identical(tables(quietly(reference_read(folder, id = "id"))), tables(quietly(reference_extract(whole, id = "id"))))
  expect_identical(tables(quietly(reference_read(folder, sep = ";"))), tables(quietly(reference_extract(whole, sep = ";"))))
})

test_that("invariant: whatever the order of the files, the papers have the same works", {
  skip_on_cran()
  orders <- list(1:3, c(1, 3, 2), c(2, 1, 3), c(2, 3, 1), c(3, 1, 2), 3:1)
  works_by_title <- \(order) {
    folder <- cited_folder(order)
    titles <- quietly(data_read(folder, keep = "title"))$title
    table <- tables(quietly(reference_read(folder)))
    sort(paste(titles[table$paper], table$work, table$cited_year))
  }
  found <- lapply(orders, works_by_title)
  expect_true(all(vapply(found, identical, logical(1), found[[1L]])))
})

test_that("`spellings = \"one\"` changes the text alone, and every analysis counts the same", {
  skip_on_cran()
  folder <- cited_folder()
  all_of <- quietly(reference_read(folder))
  one <- quietly(reference_read(folder, spellings = "one"))
  expect_identical(tables(one)[setdiff(names(tables(one)), "reference")],
                   tables(all_of)[setdiff(names(tables(all_of)), "reference")])
  # One spelling for each work, and it is a spelling of that work.
  named <- !is.na(tables(one)$work)
  expect_true(all(tapply(tables(one)$reference[named], tables(one)$work[named], \(text) length(unique(text))) == 1L))
  expect_true(all(tables(one)$reference %in% tables(all_of)$reference))
  expect_identical(quietly(reference_age(one)), quietly(reference_age(all_of)))
  expect_identical(get_results(quietly(reference_concentration(one)), "concentration"),
                   get_results(quietly(reference_concentration(all_of)), "concentration"))
})

test_that("the table goes with the papers read without their references", {
  skip_on_cran()
  folder <- cited_folder()
  papers <- quietly(data_read(folder, drop = "references"))
  cited <- tables(quietly(reference_read(folder, id = "id")))
  expect_false("references" %in% names(papers))
  expect_identical(cited$id, papers$id[cited$paper])
  # The same years: whole numbers in the papers, numbers in the table, as reference_extract() gives them.
  expect_equal(cited$citing_year, papers$year[cited$paper])
})

test_that("what is read is kept in `cache`: a second call reads no export, and the files of data_read() are used", {
  skip_on_cran()
  folder <- cited_folder()
  cache <- tempfile("cache")
  first <- quietly(reference_read(folder, cache = cache))
  expect_length(list.files(cache, pattern = "-references\\.rds$"), 3L)
  local_mocked_bindings(.sc_csv_tidy = function(...) stop("an export was read"), .rf_parse = function(...) stop("a reference was read"))
  expect_identical(quietly(reference_read(folder, cache = cache)), first)
  expect_identical(tables(quietly(reference_read(folder, cache = cache, spellings = "one")))$work, tables(first)$work)
})

test_that("the papers data_read() kept in the folder are read from there", {
  skip_on_cran()
  folder <- cited_folder()
  cache <- tempfile("cache")
  quietly(data_read(folder, cache = cache))
  expected <- quietly(reference_read(folder))
  local_mocked_bindings(.sc_csv_tidy = function(...) stop("an export was read"))
  expect_identical(tables(quietly(reference_read(folder, cache = cache))), tables(expected))
})

test_that("a format that is parsed whole is read as well", {
  records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
  expect_identical(tables(quietly(reference_read(records))), tables(quietly(reference_extract(quietly(data_read(records))))))
})

test_that("bad arguments, files without references and a bad `id` are refused by class", {
  skip_on_cran()
  folder <- cited_folder()
  expect_error(reference_read(folder, spellings = "some"), class = "scientometrics_bad_input")
  expect_error(reference_read(folder, identity = "doi"), class = "scientometrics_bad_input")
  expect_error(reference_read(folder, span = c(2025, 2020)), class = "scientometrics_bad_input")
  expect_error(reference_read(folder, cache = NA_character_), class = "scientometrics_bad_input")
  expect_error(reference_read(folder, check_memory = "yes"), class = "scientometrics_bad_input")
  expect_error(reference_read(tempfile("nothing")), class = "scientometrics_bad_input")
  expect_error(quietly(reference_read(folder, id = "no_such_column")), class = "scientometrics_bad_input")
  # `title` repeats nowhere here, `journal` in every paper.
  expect_no_error(quietly(reference_read(folder, id = "title")))
  expect_error(quietly(reference_read(folder, id = "journal")), class = "scientometrics_bad_input")
  bare <- tempfile("bare")
  dir.create(bare)
  utils::write.csv(data.frame(Authors = "Berg A.", `Author full names` = "Berg, Anna (1)", Title = "T", Year = "2020",
                              EID = "2-s2.0-1", check.names = FALSE), file.path(bare, "export.csv"), row.names = FALSE)
  expect_error(quietly(reference_read(bare)), class = "scientometrics_bad_input")
})

test_that("the reading stops between two files when the table would not fit, by class, and the cache keeps the files", {
  folder <- cited_folder()
  cache <- tempfile("cache")
  asked <- 0L
  # A gigabyte is free while the 3 files are read into the cache (asked before them and between each two), and one
  # byte once the table is made of the first.
  local_mocked_bindings(.rd_memory_free = function() {
    asked <<- asked + 1L
    if (asked <= 3L) 2^30 else 1
  })
  refused <- expect_error(quietly(reference_read(folder, cache = cache)), class = "scientometrics_too_large")
  expect_match(conditionMessage(refused), "^reference_read: 1 of 3 files are read")
  expect_match(conditionMessage(refused), "spellings = \"one\"", fixed = TRUE)
  expect_length(list.files(cache, pattern = "-references\\.rds$"), 3L)
  expect_identical(nrow(tables(quietly(reference_read(folder, cache = cache, check_memory = FALSE)))), 13L)
})

test_that("the keys of a corpus are those of its parts put together (.rf_work() against its parts)", {
  texts <- c("SMITH J, 2001, J APPL, V12, P1", "SMITH J, 2001, J OTHER, V13, P1", "SMITH J, 2001, P1",
             "LEE B, 2005, J X, V3, P9, DOI 10.1000/aaa", "LEE B, 2005, J Y, V3, P9, DOI 10.1000/bbb", "(2019)",
             "Roe K., A title of a work, (2012) Journal, 2, pp. 3-4", "no year at all")
  parsed <- .rf_parse(texts)
  whole <- .rf_work(parsed, "work")
  halves <- list(1:4, 5:8)
  parts <- lapply(halves, \(rows) .rf_work_parts(parsed[rows, ], "work"))
  key <- unlist(lapply(parts, `[[`, "key"))
  volume <- unlist(lapply(parts, `[[`, "volume"))
  doi <- unlist(lapply(parts, `[[`, "doi"))
  ambiguous <- .rf_several(key, volume)
  conflicting <- .rf_several(.rf_work_volumes(key, volume, ambiguous), doi)
  apart <- unlist(lapply(parts, \(part) as.vector(.rf_work_keys(part, ambiguous, conflicting))))
  expect_identical(apart, as.vector(whole))
  expect_identical(.rf_several(c("a", "a", "b", "b", "c"), c("1", "2", "1", "1", NA)), "a")
})
