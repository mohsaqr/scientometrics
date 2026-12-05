# Review of the memory and the cores of 0.2.9: the reading path and the draws of a bootstrap.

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
