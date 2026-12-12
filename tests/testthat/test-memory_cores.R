# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Memory and cores: the reading path and the draws of a bootstrap.

test_that("a bootstrap of one draw makes one draw, the same on one process or two", {
  one <- \() stats::runif(1)
  single <- .bb_boot(1L, one, 1, 7)
  expect_length(single, 1L)
  three <- .bb_boot(3L, one, 1, 7)
  expect_length(three, 3L)
  # The first stream is that of the seed, however many draws follow.
  expect_identical(single[[1L]], three[[1L]])
  skip_on_os("windows")
  expect_identical(.bb_boot(1L, one, 2, 7), single)
  expect_identical(.bb_boot(3L, one, 2, 7), three)
})

test_that("the memory a control group leaves is the least of its limit and of those above it", {
  root <- tempfile("cgroup")
  inner <- file.path(root, "outer", "inner")
  dir.create(inner, recursive = TRUE)
  on.exit(unlink(root, recursive = TRUE), add = TRUE, after = FALSE)
  writeLines("max", file.path(root, "memory.max"))
  writeLines("5", file.path(root, "memory.current"))
  writeLines("1000", file.path(root, "outer", "memory.max"))
  writeLines("400", file.path(root, "outer", "memory.current"))
  writeLines("5000", file.path(inner, "memory.max"))
  writeLines("100", file.path(inner, "memory.current"))
  # outer leaves 600, inner 4900, the top states no limit.
  expect_identical(.rd_memory_group("0::/outer/inner", root), 600)
  writeLines("300", file.path(inner, "memory.max"))
  expect_identical(.rd_memory_group("0::/outer/inner", root), 200)
  # More used than allowed is nothing left, never less.
  writeLines("50", file.path(inner, "memory.max"))
  expect_identical(.rd_memory_group("0::/outer/inner", root), 0)
  # No limit anywhere, no group, or no files: not known.
  expect_identical(.rd_memory_group("0::/", root), NA_real_)
  expect_identical(.rd_memory_group(character(), root), NA_real_)
  expect_identical(.rd_memory_group("0::/elsewhere", tempfile("none")), NA_real_)
})

test_that("a control group of the first kind is read from its own files, and its number for no limit is none", {
  root <- tempfile("cgroup")
  job <- file.path(root, "memory", "job")
  dir.create(job, recursive = TRUE)
  on.exit(unlink(root, recursive = TRUE), add = TRUE, after = FALSE)
  writeLines("9223372036854771712", file.path(root, "memory", "memory.limit_in_bytes"))
  writeLines("10", file.path(root, "memory", "memory.usage_in_bytes"))
  writeLines("2048", file.path(job, "memory.limit_in_bytes"))
  writeLines("1024", file.path(job, "memory.usage_in_bytes"))
  lines <- c("12:cpu,cpuacct:/job", "7:memory:/job")
  expect_identical(.rd_memory_group(lines, root), 1024)
  expect_identical(.rd_memory_group("7:memory:/", root), NA_real_)
})

test_that("the free memory is a number that is not negative, or not known", {
  free <- .rd_memory_free()
  expect_true(is.na(free) || free >= 0)
  expect_gt(.rd_memory_counted(), 0)
})

test_that("frames stacked while they are let go are the frames stacked, and are gone afterwards", {
  frames <- list(data.frame(a = 1:2, b = c("x", "y")), data.frame(b = "z", c = 2.5), data.frame(a = 9L, b = NA_character_))
  holder <- new.env(parent = emptyenv())
  holder$frames <- frames
  stacked <- .bb_stack_released(holder)
  expect_identical(stacked, .bb_stack_frames(frames))
  expect_identical(stacked$a, c(1L, 2L, NA, 9L))
  expect_identical(stacked$c, c(NA, NA, 2.5, NA))
  expect_null(holder$frames)
  holder$frames <- frames[1L]
  expect_identical(.bb_stack_released(holder), frames[[1L]])
  expect_null(holder$frames)
})

test_that("the keys stated with more than one value are found without regard to order", {
  key <- c("k1", "k1", "k2", "k2", "k3", "k3", "k4")
  value <- c("a", "b", "a", "a", NA, "c", "a")
  expect_identical(.rf_several(key, value), "k1")
  shuffled <- c(7L, 3L, 1L, 6L, 2L, 5L, 4L)
  expect_identical(.rf_several(key[shuffled], value[shuffled]), "k1")
  expect_identical(.rf_several(character(), character()), character())
})

test_that("the author IDs of an export are read from its three columns, whatever else it holds", {
  file <- tempfile(fileext = ".csv")
  on.exit(unlink(file), add = TRUE, after = FALSE)
  utils::write.csv(data.frame(Authors = c("Saqr M.; Lopez S.", "Lopez S."), `Author(s) ID` = c("57190000001; 57190000002", "57190000002"),
                              Title = c("One", "Two"), References = c("A; B", "C"), EID = c("2-s2.0-1", "2-s2.0-2"),
                              check.names = FALSE), file, row.names = FALSE)
  read <- .au_read_ids(file)
  expect_identical(names(read), c("EID", "author_ids", "Authors"))
  expect_identical(read$EID, c("2-s2.0-1", "2-s2.0-2"))
  expect_identical(read$author_ids, c("57190000001; 57190000002", "57190000002"))
  lacking <- tempfile(fileext = ".csv")
  on.exit(unlink(lacking), add = TRUE, after = FALSE)
  utils::write.csv(data.frame(Title = "One", EID = "2-s2.0-1"), lacking, row.names = FALSE)
  expect_error(.au_read_ids(lacking), class = "scientometrics_bad_input")
})

test_that("references cut some papers at a time are the references cut all at once", {
  cells <- c("Saqr M., Lopez S., A title; with a rest, (2020); Other A., Another title, (2019)",
             NA, "", "Smith J.; Jones K.; Lee A., Joint work, (2018); Brown T., Solo, (2017)",
             "Doe J. A paper. Lancet. 2019;12(3):45-50; Roe R. Other. BMJ. 2020;1:2",
             "Plain one, (2001)", "Global guidance (2020); Kim S., Next, (2021)")
  whole <- .ct_split(cells, ";")
  expect_identical(.ct_split(cells, ";", block = 2L), whole)
  expect_identical(.ct_split(cells, ";", block = 1L), whole)
  expect_identical(.ct_split(cells, ";", TRUE, block = 3L), .ct_split(cells, ";", TRUE))
  # The joins are made: the authors alone go to their reference, the rest of a title to its start.
  expect_true("Smith J., Jones K., Lee A., Joint work, (2018)" %in% whole$reference)
  expect_true(all(whole$paper %in% c(1L, 4L, 5L, 6L, 7L)))
  expect_identical(.ct_split(cells, "|", block = 2L), .ct_split(cells, "|"))
})

test_that("the processes that work side by side are no more than the free memory holds", {
  expect_identical(.bb_cores_held(4, each = 10, free = 100), 4)
  expect_message(fit <- .bb_cores_held(4, each = 10, free = 25, caller = "verb"), "2 of the 4 processes")
  expect_identical(fit, 2)
  # At least one process, however little is free.
  expect_identical(suppressMessages(.bb_cores_held(4, each = 10, free = 1)), 1)
  # Nothing is known: what was asked for stands.
  expect_identical(.bb_cores_held(4, each = NULL, free = 25), 4)
  expect_identical(.bb_cores_held(4, each = 10, free = NA_real_), 4)
  expect_identical(.bb_cores_held(1, each = 10, free = 1), 1)
  # The work is the same on fewer processes.
  skip_on_os("windows")
  local_mocked_bindings(.rd_memory_free = function(...) 25)
  expect_identical(suppressMessages(.bb_parallel(1:4, \(i) i^2, 4, each = 10)), lapply(1:4, \(i) i^2))
})

test_that("similar titles are the same pairs however the titles are taken in parts", {
  titles <- c("deep learning for education", "deep learning for educations", "deep learning in education",
              "a study of feedback", "a study of feedbacks", "networks of authors", "network of authors", "unrelated work here")
  year <- rep(2020, length(titles))
  whole <- .so_similar(titles, year, 0.9, TRUE)
  expect_gt(nrow(whole), 2L)
  local_mocked_bindings(.so_similar_tile = 2L)
  in_parts <- .so_similar(titles, year, 0.9, TRUE)
  rownames(whole) <- rownames(in_parts) <- NULL
  expect_equal(in_parts, whole)
})

test_that("a DOI of many titles and many records without one does not give a pair for each with each", {
  papers <- data.frame(doi = rep("10.1/x", 5), title = c("First title", "Second title", "Third title", NA, NA),
                       year = 2020, stringsAsFactors = FALSE)
  crossed <- .sc_duplicate_pairs(papers)
  # Two records without a title, each beside each of the three titles: six pairs left open.
  expect_identical(sum(crossed$undecided), 6L)
  local_mocked_bindings(.sc_crossed_most = 1)
  expect_message(bounded <- .sc_duplicate_pairs(papers), "first title of its DOI alone")
  expect_identical(sum(bounded$undecided), 2L)
  expect_true(all(bounded$from[bounded$undecided] == 1L))
})

test_that("novelty refuses a year whose pairs of sources do not fit the memory, before making them", {
  # Paper 1 has three sources (six pairs with itself), paper 2 two (three pairs): nine pairs in the year.
  paper <- c(1L, 1L, 1L, 2L, 2L)
  by_year <- list(`2020` = 1:5)
  expect_identical(.nv_fits(paper, by_year, free = 1e9), 9 * .nv_pair_bytes)
  expect_identical(.nv_fits(paper, by_year, free = NA_real_), 9 * .nv_pair_bytes)
  expect_error(.nv_fits(paper, by_year, free = 100), class = "scientometrics_too_large")
  expect_error(.nv_fits(paper, by_year, free = 100), "2020")
  # The year with most pairs decides.
  two <- list(`2019` = 4:5, `2020` = 1:3)
  expect_identical(.nv_fits(paper, two, free = 1e9), 6 * .nv_pair_bytes)
})
