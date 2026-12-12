# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# The helpers that count on whole numbers instead of data frames of text: each against the base R it replaces.

test_that("distinct pairs are those of unique() on a data frame, in both of their ways", {
  first <- c(3L, 1L, 3L, 2L, 1L, 3L, 2L)
  second <- c(2L, 1L, 2L, 5L, 1L, 4L, 5L)
  expected <- !duplicated(data.frame(first, second))
  expect_identical(scientometrics:::.bb_first_pairs(first, second, 5L), expected)
  # A bound past the exact range of one number takes the sorted way: the same pairs.
  expect_identical(scientometrics:::.bb_first_pairs(first, second, 2^52), expected)
  expect_identical(scientometrics:::.bb_first_pairs(integer(), integer(), 1L), logical())
  expect_error(scientometrics:::.bb_first_pairs(first, second, 4L), "at most")
})

test_that("pairs of any type are keyed as their pasted text would be", {
  first <- c("A", "B", NA, "A", "B", NA)
  second <- c(1, 2, 3, 1, 3, 3)
  key <- scientometrics:::.bb_pair_key(first, second)
  text <- paste(first, second, sep = "\r")
  expect_identical(match(key, unique(key)), match(text, unique(text)))
  expect_identical(scientometrics:::.bb_first_of(first, second), !duplicated(text))
  # Two sets keyed together match as their texts do.
  keyed <- scientometrics:::.bb_pair_key(c(first, "B"), c(second, 2))
  expect_identical(keyed[7L] %in% keyed[1:6], "B\r2" %in% text)
})

test_that("places, running sums and extremes in groups are those of ave() and tapply()", {
  group <- c("b", "a", "b", "c", "a", "b")
  x <- c(2L, 5L, 1L, 4L, 0L, 3L)
  expect_identical(scientometrics:::.bb_occurrence(group), stats::ave(seq_along(group), group, FUN = seq_along))
  expect_identical(scientometrics:::.bb_cumsum_by(x, group), stats::ave(x, group, FUN = cumsum))
  expect_equal(scientometrics:::.bb_cumsum_by(x / 2, group), stats::ave(x / 2, group, FUN = cumsum))
  code <- match(group, unique(group))
  expect_equal(scientometrics:::.bb_extreme_by(as.numeric(x), code, 4L), c(as.vector(tapply(x, code, min)), NA))
  expect_equal(scientometrics:::.bb_extreme_by(as.numeric(x), code, 3L, largest = TRUE), as.vector(tapply(x, code, max)))
})

test_that("each paper's values joined by row are those of merge()", {
  held_row <- c(1L, 1L, 2L, 4L)
  held_code <- c(1L, 2L, 1L, 3L)
  at <- c(2L, 1L, 1L, 4L, 4L, 3L)
  values <- c(10L, 11L, 12L, 13L, 14L, 15L)
  spread <- scientometrics:::.bb_spread_by_row(held_row, held_code, at, values, 4L)
  joined <- merge(data.frame(row = held_row, code = held_code), data.frame(row = at, value = values), by = "row")
  expect_identical(sort(paste(spread$code, spread$value)), sort(paste(joined$code, joined$value)))
})

test_that("the countries of each paper are read as one split of the column", {
  cells <- c("Finland; Sweden | Finland;FINLAND", NA, " ;", "USA;United States;Spain", "Spain")
  made <- scientometrics:::.bb_paper_countries(data.frame(AU_CO = cells))
  # As it was read: paper by paper.
  expected <- lapply(strsplit(cells, ";", fixed = TRUE), \(co) {
    co <- trimws(unlist(strsplit(co[!is.na(co)], "|", fixed = TRUE)))
    unique(scientometrics:::.bb_country_key(co[nzchar(co)]))
  })
  # Long: each paper's countries in the order written, as the list per paper was.
  as_list <- unname(split(made$name, factor(made$paper, levels = seq_along(cells))))
  expect_identical(as_list, lapply(expected, as.character))
  expect_identical(made$count, c(2L, 0L, 0L, 2L, 1L))
})

test_that("the pairs of authors of a byline are those of utils::combn()", {
  paper <- rep(c(1L, 2L, 3L), c(4L, 2L, 5L))
  code <- c(4L, 1L, 3L, 2L, 7L, 5L, 9L, 8L, 6L, 2L, 1L)
  size <- rep(c(4L, 2L, 5L), c(4L, 2L, 5L))
  made <- scientometrics:::.ay_pairs(paper, code, size)
  expected <- do.call(rbind, lapply(split(code, paper), \(members) {
    index <- utils::combn(length(members), 2L)
    data.frame(low = pmin(members[index[1L, ]], members[index[2L, ]]), high = pmax(members[index[1L, ]], members[index[2L, ]]))
  }))
  # The pairs come by size of byline; within a paper, in the order of combn().
  in_paper_order <- order(made$paper, method = "radix")
  expect_identical(paste(made$low, made$high)[in_paper_order], paste(expected$low, expected$high))
  expect_identical(nrow(made), 6L + 1L + 10L)
})

test_that("combinations are counted alike as numbers and as texts", {
  row <- c(1L, 1L, 2L, 3L, 3L, 3L, 5L, 5L, 6L)
  code <- c(1L, 3L, 1L, 2L, 1L, 3L, 1L, 3L, 2L)
  as_numbers <- scientometrics:::.bb_combination_tally(row, code, 3L, 6L)
  as_texts <- table(vapply(split(code, row), \(codes) paste(sort(codes), collapse = " "), character(1)))
  expect_identical(as.integer(as_numbers[order(names(as_numbers))]), as.integer(as_texts[order(names(as_texts))]))
  expect_identical(sort(names(as_numbers)), sort(names(as_texts)))
  # Past 52 followed entries the texts are made: the same counts.
  many <- scientometrics:::.bb_combination_tally(row, code, 60L, 6L)
  expect_identical(as.integer(many[order(names(many))]), as.integer(as_texts[order(names(as_texts))]))
})
