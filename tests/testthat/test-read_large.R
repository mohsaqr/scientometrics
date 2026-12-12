# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# data_read() on a corpus that may not fit in memory: `keep`, `cache`, and the refusals for lack of memory.

quietly <- function(code) suppressMessages(code)

# Three small Scopus CSV exports in a new folder; file k holds the records k1, k2, k3.
scopus_folder <- function(files = 3L) {
  folder <- tempfile("scopus")
  dir.create(folder)
  written <- vapply(seq_len(files), \(k) {
    table <- data.frame(Authors = "Berg A.; Smith J.", `Author full names` = "Berg, Anna (1); Smith, John (2)",
                        Title = sprintf("Title %d%d", k, 1:3), Year = as.character(2019 + k), `Source title` = "Journal",
                        `Cited by` = as.character(1:3), Abstract = sprintf("Abstract %d%d", k, 1:3),
                        References = "Doe J., A work, (2010) Journal, 1, pp. 1-2; Roe K., Another, (2012) Journal, 2, pp. 3-4",
                        EID = sprintf("2-s2.0-%d%d", k, 1:3), check.names = FALSE)
    file <- file.path(folder, sprintf("export%d.csv", k))
    utils::write.csv(table, file, row.names = FALSE)
    file
  }, character(1))
  folder
}

# ---- keep -------------------------------------------------------------------------------------------------------

test_that("`keep` gives the columns named and `id`, equal to those columns of the whole reading", {
  skip_on_cran()
  folder <- scopus_folder()
  whole <- quietly(data_read(folder))
  few <- quietly(data_read(folder, keep = c("year", "title", "authors", "keywords_plus_raw")))
  # A name of the package that these exports do not have is passed over.
  expect_setequal(names(few), c("id", "title", "year", "authors"))
  expect_identical(few, whole[names(few)])
  # A column the reading needs but that is not asked for is not in the result.
  expect_false(any(c("source_id", "file", "authors_raw", "cited_by_count") %in% names(few)))
  one <- quietly(data_read(file.path(folder, "export1.csv"), keep = "source_id"))
  expect_identical(names(one), c("id", "source_id"))
})

test_that("`keep` is the complement of `drop`, and reads a format that is parsed whole as well", {
  skip_on_cran()
  folder <- scopus_folder()
  whole <- quietly(data_read(folder))
  expect_identical(quietly(data_read(folder, keep = setdiff(names(whole), "references"))),
                   quietly(data_read(folder, drop = "references")))
  records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
  wos <- quietly(data_read(records))
  expect_identical(quietly(data_read(records, keep = c("title", "year"))), wos[c("id", "title", "year")])
})

test_that("a bad `keep`, `keep` beside `drop`, a bad `cache` and a bad `check_memory` are refused by class", {
  folder <- scopus_folder(1L)
  expect_error(data_read(folder, keep = "title", drop = "references"), class = "scientometrics_bad_input")
  expect_error(data_read(folder, keep = character()), class = "scientometrics_bad_input")
  expect_error(data_read(folder, keep = NA_character_), class = "scientometrics_bad_input")
  expect_error(data_read(folder, keep = 1), class = "scientometrics_bad_input")
  expect_error(data_read(folder, cache = c("a", "b")), class = "scientometrics_bad_input")
  expect_error(data_read(folder, cache = ""), class = "scientometrics_bad_input")
  expect_error(data_read(folder, check_memory = NA), class = "scientometrics_bad_input")
})

# ---- cache ------------------------------------------------------------------------------------------------------

test_that("a reading through `cache` is the reading without, and the second call reads no export", {
  skip_on_cran()
  folder <- scopus_folder()
  cache <- tempfile("cache")
  whole <- quietly(data_read(folder))
  expect_identical(quietly(data_read(folder, cache = cache)), whole)
  expect_length(list.files(cache, all.files = TRUE, no.. = TRUE), 3L)
  local_mocked_bindings(.sc_csv_tidy = function(...) stop("an export was read"))
  expect_identical(quietly(data_read(folder, cache = cache)), whole)
  expect_message(data_read(folder, cache = cache), "3 of 3 files are in the cache")
  # Another choice of columns is taken from the same files.
  expect_identical(quietly(data_read(folder, cache = cache, drop = "references")), whole[setdiff(names(whole), "references")])
  expect_identical(quietly(data_read(folder, cache = cache, keep = c("title", "year"))), whole[c("id", "title", "year")])
})

test_that("the cache says again what the reading of each file said", {
  folder <- scopus_folder(2L)
  cache <- tempfile("cache")
  said <- function(code) {
    heard <- character()
    withCallingHandlers(code, message = \(m) {
      heard <<- c(heard, conditionMessage(m))
      invokeRestart("muffleMessage")
    })
    grep("export[0-9]\\.csv: ", heard, value = TRUE)
  }
  first <- said(data_read(folder, cache = cache))
  expect_length(first, 2L)
  expect_identical(said(data_read(folder, cache = cache)), first)
})

test_that("a reading that stopped is taken up where it stopped: only the files not yet kept are read", {
  skip_on_cran()
  folder <- scopus_folder()
  cache <- tempfile("cache")
  whole <- quietly(data_read(folder))
  quietly(data_read(file.path(folder, c("export1.csv", "export2.csv")), cache = cache))
  read <- character()
  parser <- .sc_csv_tidy
  local_mocked_bindings(.sc_csv_tidy = function(file, ...) {
    read <<- c(read, basename(file))
    parser(file, ...)
  })
  expect_identical(quietly(data_read(folder, cache = cache)), whole)
  expect_identical(read, "export3.csv")
})

test_that("an export that changed is read again, and a file of the cache that cannot be read too, with a classed warning", {
  skip_on_cran()
  folder <- scopus_folder(2L)
  cache <- tempfile("cache")
  quietly(data_read(folder, cache = cache))
  changed <- file.path(folder, "export2.csv")
  lines <- readLines(changed)
  writeLines(sub("Title 21", "Another title", lines), changed)
  again <- quietly(data_read(folder, cache = cache))
  expect_true("Another title" %in% again$title)
  expect_length(list.files(cache), 3L)
  # A file of the cache cut short.
  kept <- .rd_cache_file(cache, file.path(folder, "export1.csv"), "scopus_csv", list())
  expect_true(file.exists(kept))
  writeLines("cut short", kept)
  expect_warning(healed <- quietly(data_read(folder, cache = cache)), class = "scientometrics_cache_unreadable")
  expect_identical(healed, again)
  expect_no_warning(quietly(data_read(folder, cache = cache)))
})

test_that("invariant: one result whatever the cores and whatever part of the files the cache already holds", {
  skip_on_cran()
  skip_on_os("windows")
  folder <- scopus_folder()
  whole <- quietly(data_read(folder))
  expect_identical(quietly(data_read(folder, cores = 2)), whole)
  held <- list(integer(), 1L, 2:3, 1:3)
  same <- vapply(held, \(already) {
    cache <- tempfile("cache")
    if (length(already) > 0L) quietly(data_read(file.path(folder, sprintf("export%d.csv", already)), cache = cache))
    identical(quietly(data_read(folder, cache = cache, cores = 2)), whole)
  }, logical(1))
  expect_true(all(same))
})

# ---- memory -----------------------------------------------------------------------------------------------------

test_that("the size is said first for several files, and not for one small file", {
  folder <- scopus_folder(2L)
  local_mocked_bindings(.rd_memory_free = function() 8 * 2^30)
  expect_message(data_read(folder), "data_read: 2 files, 0 MB; 8.0 GB of memory are free", fixed = TRUE)
  heard <- character()
  withCallingHandlers(data_read(file.path(folder, "export1.csv")), message = \(m) {
    heard <<- c(heard, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  expect_false(any(grepl("of memory are free", heard)))
})

test_that("every column of files larger than the free memory is refused before anything is read", {
  folder <- scopus_folder()
  local_mocked_bindings(.rd_memory_free = function() 10, .sc_csv_tidy = function(...) stop("an export was read"))
  refused <- expect_error(quietly(data_read(folder)), class = "scientometrics_too_large")
  expect_s3_class(refused, "scientometrics_bad_input")
  expect_identical(refused$free, 10)
  expect_identical(refused$needed, sum(file.size(list.files(folder, full.names = TRUE))) * .rd_memory_least)
  expect_match(conditionMessage(refused), "nothing was read")
  expect_match(conditionMessage(refused), "drop = \"references\"", fixed = TRUE)
})

test_that("the reading stops between two files when the next would not fit, and the cache keeps what was read", {
  folder <- scopus_folder()
  cache <- tempfile("cache")
  whole <- quietly(data_read(folder, check_memory = FALSE))
  # A gigabyte is free before the reading, and one byte once the first file is read.
  asked <- 0L
  local_mocked_bindings(.rd_memory_free = function() {
    asked <<- asked + 1L
    if (asked == 1L) 2^30 else 1
  })
  refused <- expect_error(quietly(data_read(folder, drop = "references", cache = cache)), class = "scientometrics_too_large")
  expect_match(conditionMessage(refused), "1 of 3 files are read")
  expect_match(conditionMessage(refused), "are in `cache`", fixed = TRUE)
  expect_gt(refused$needed, refused$free)
  expect_length(list.files(cache), 1L)
  # Without the check the same call reads, and takes the first file from the cache.
  expect_identical(quietly(data_read(folder, drop = "references", cache = cache, check_memory = FALSE)),
                   whole[setdiff(names(whole), "references")])
})

test_that("where the free memory cannot be told, nothing is checked", {
  folder <- scopus_folder()
  local_mocked_bindings(.rd_memory_free = function() NA_real_, .rd_memory_used = function() stop("the memory was asked for"))
  expect_identical(nrow(quietly(data_read(folder))), 9L)
})

test_that("the room between two files is the reading of the next, at its peak, in the memory free now", {
  # The next file, of 30 bytes, needs three times that at its peak.
  expect_identical(.rd_memory_between(100, 30, 1L, 3L, 90, NULL), 90)
  refused <- expect_error(.rd_memory_between(100, 30, 1L, 3L, 89, NULL), class = "scientometrics_too_large")
  expect_identical(refused$needed, 90)
  expect_match(conditionMessage(refused), "1 of 3 files are read and hold 0 MB; the reading of the next needs about 0 MB")
  expect_identical(.rd_memory_between(100, 30, 1L, 3L, 60, NULL, by = 2), 60)
  # Nothing to come is nothing needed; memory given back is not said as a negative amount.
  expect_identical(.rd_memory_between(100, 0, 3L, 3L, 0, NULL), 0)
  expect_no_match(tryCatch(.rd_memory_between(-2^30, 30, 1L, 3L, 1, NULL), error = conditionMessage), "-")
  # Invariant: what the files read so far hold does not change the need, and a larger next file never needs less.
  expect_identical(.rd_memory_between(10, 30, 1L, 3L, Inf, NULL), .rd_memory_between(10^12, 30, 1L, 3L, Inf, NULL))
  needs <- vapply(c(10, 100, 1000), \(bytes) .rd_memory_between(100, bytes, 1L, 3L, Inf, NULL), numeric(1))
  expect_false(is.unsorted(needs, strictly = TRUE))
})

test_that("first files that take much memory per byte do not refuse the files to come", {
  # The case of an export by year read with drop = "references": the first file took ten times its size, which
  # at that rate would refuse the rest; the next file's reading fits, and every file is read.
  folder <- scopus_folder()
  sizes <- file.size(list.files(folder, full.names = TRUE))
  used <- 0
  local_mocked_bindings(.rd_memory_free = function() max(sizes) * .rd_memory_file, .rd_memory_used = function() {
    used <<- used + 10 * max(sizes)
    used
  })
  read <- quietly(data_read(folder, drop = "references"))
  expect_identical(read, quietly(data_read(folder, drop = "references", check_memory = FALSE)))
})

test_that("no more files are read side by side than the free memory holds at their peak", {
  expect_identical(.rd_cores_fit(4, 100, 100 * .rd_memory_file * 2.5), 2)
  expect_identical(.rd_cores_fit(4, 100, 1), 1)
  expect_identical(.rd_cores_fit(4, 100, NA_real_), 4)
  expect_identical(.rd_cores_fit(1, 100, 1), 1)
  skip_on_cran()
  skip_on_os("windows")
  folder <- scopus_folder()
  largest <- max(file.size(list.files(folder, full.names = TRUE)))
  # Room for the reading of one file and a half; the rest of the check is left aside.
  local_mocked_bindings(.rd_memory_free = function() largest * .rd_memory_file * 1.5, .rd_memory_used = function() 0)
  expect_message(data_read(folder, cores = 3, drop = "references"), "the files are read 1 at a time, not 3")
})

test_that("the free memory is read from what Linux and macOS say, and is NA when they say nothing", {
  linux <- c("MemTotal:       32000000 kB", "MemFree:         1000000 kB", "MemAvailable:   20000000 kB")
  expect_identical(.rd_memory_linux(linux), 20000000 * 1024)
  expect_identical(.rd_memory_linux(linux[1:2]), NA_real_)
  mac <- c("Mach Virtual Memory Statistics: (page size of 16384 bytes)", "Pages free:                               1000.",
           "Pages active:                             5000.", "Pages inactive:                           2000.",
           "Pages speculative:                         300.", "Pages purgeable:                            40.")
  expect_identical(.rd_memory_mac(mac), (1000 + 2000 + 300 + 40) * 16384)
  expect_identical(.rd_memory_mac(character()), NA_real_)
  expect_identical(.rd_bytes_said(21.9 * 2^30), "21.9 GB")
  expect_identical(.rd_bytes_said(154 * 2^20), "154 MB")
  free <- .rd_memory_free()
  expect_true(is.na(free) || (is.finite(free) && free >= 0))
})

test_that("a name in `drop` or `keep` that no file has is refused before the reading, with the nearest name", {
  skip_on_cran()
  folder <- scopus_folder()
  refused <- tryCatch(data_read(folder, drop = "refernces"), error = \(e) e)
  expect_s3_class(refused, "scientometrics_unknown_column")
  expect_s3_class(refused, "scientometrics_bad_input")
  expect_identical(refused$unknown, "refernces")
  expect_match(conditionMessage(refused), "did you mean \"references\"", fixed = TRUE)
  # Before the reading: nothing is said of the files, and nothing is put in a cache.
  cache <- tempfile("cache")
  expect_no_message(expect_error(data_read(folder, keep = c("title", "yaer"), cache = cache), class = "scientometrics_unknown_column"))
  expect_false(dir.exists(cache))
  expect_error(quietly(data_read(folder, cache = tempfile("cache"), drop = "refernces")), class = "scientometrics_unknown_column")
  # Invariant: the names of the package and the columns of the files are taken, in any order.
  expect_identical(.rd_columns_known(c("references", "eid_like"), "eid_like"), c("references", "eid_like"))
  expect_error(.rd_columns_known(c("references", "eid_like"), character()), class = "scientometrics_unknown_column")
  expect_identical(names(quietly(data_read(folder, drop = c("references", "abstract")))),
                   setdiff(names(quietly(data_read(folder))), c("references", "abstract")))
})
