# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Names and identifiers that stay at their place, replacement that keeps values and ids, missing values in the long
# form, one field under two names, and years.

# Every order of a short vector, as rows of positions.
orders_of <- function(n) {
  if (n == 1L) return(matrix(1L, 1L, 1L))
  shorter <- orders_of(n - 1L)
  do.call(rbind, lapply(seq_len(n), \(place) cbind(place, matrix(seq_len(n)[-place][shorter], nrow(shorter)))))
}

# ---- 5: a name left with no letter keeps its place -------------------------------------

test_that("a name that is only a soft hyphen is empty at its place, never another name", {
  # The counterexample of the review: this was c("Eric", "Eric").
  expect_identical(.bb_plain_names(c("\u00c9ric", "\u00ad")), c("Eric", ""))
  # Before, between and after genuine names, with no warning of recycling.
  expect_no_warning(plain <- .bb_plain_names(c("\u00ad", "\u00c9ric", "\u00ad", "Zo\u00eb", "\u00ad", NA, "Plain")))
  expect_identical(plain, c("", "Eric", "", "Zoe", "", NA, "Plain"))
  # Only such names: none is made.
  expect_identical(.bb_plain_names(c("\u00ad", "\u00ad\u00ad")), c("", ""))
  expect_identical(.bb_plain_names(plain), plain)
})

test_that("plain names: every name stays at its place whatever the order", {
  names_in <- c("\u00c9ric", "\u00ad", "Zo\u00eb", "Ga\u0161evi\u0107")
  plain <- c("Eric", "", "Zoe", "Gasevic")
  orders <- orders_of(length(names_in))
  expect_identical(nrow(orders), 24L)
  invisible(apply(orders, 1L, \(order) expect_identical(.bb_plain_names(names_in[order]), plain[order])))
})

test_that("a cell of names keeps the place of a name with no letter, and its later names", {
  full <- .bb_full_names("Dupont, \u00c9ric; \u00ad; Kov\u00e1cs, Zo\u00eb")
  expect_identical(.bb_plain_names(full), "Eric Dupont; ; Zoe Kovacs")
})

# ---- 6: names and identifiers of one author at one place ---------------------------------

test_that("full names keep the place of a person with no name", {
  expect_identical(.bb_full_names("One, Ana; ; Two, Ben"), "Ana One; ; Ben Two")
  expect_identical(.bb_full_names("; One, Ana; Two, Ben"), "; Ana One; Ben Two")
  # The last place too, as the identifiers keep it.
  expect_identical(.bb_full_names("One, Ana; Two, Ben; "), "Ana One; Ben Two; ")
  # No name at all is no author, and a missing cell stays missing.
  expect_identical(.bb_full_names(c(" ; ; ", "", NA, ";")), rep(NA_character_, 4L))
  # Writing a full name again changes nothing, with an empty place or without.
  again <- .bb_full_names(c("One, Ana; ; Two, Ben", "One, Ana; Two, Ben"))
  expect_identical(.bb_full_names(again), again)
  expect_identical(.rd_positional(c("a", NA, " ", "b;c")), "a; ; ; b,c")
  expect_identical(.rd_positional(c(NA, " ")), NA_character_)
})

crossref_file <- function() {
  author <- \(given = NULL, family = NULL, orcid = NULL, name = NULL, address = NULL) {
    Filter(Negate(is.null), list(given = given, family = family, ORCID = orcid, name = name,
                                 affiliation = if (!is.null(address)) list(list(name = address))))
  }
  work <- \(doi, authors) list(DOI = doi, title = list(paste("Title", doi)), author = authors)
  works <- list(
    work("10.1/first", list(author(address = "U0"), author("Ana", "One", "o1"), author("Ben", "Two", "o2"))),
    work("10.1/middle", list(author("Ana", "One"), author(), author("Ben", "Two", "orcid-last", address = "U2"))),
    work("10.1/last", list(author("Ana", "One", "o1"), author("Ben", "Two", "o2"), author(orcid = "o3"))),
    work("10.1/group", list(author(name = "The Consortium"), author("\u00c9ric", "Dup\u00adont", "o2"))),
    work("10.1/none", list(author(), author())))
  file <- tempfile(fileext = ".json")
  writeLines(jsonlite::toJSON(list(status = "ok", `message-type` = "work-list", message = list(items = works)),
                              auto_unbox = TRUE), file)
  file
}
places <- \(cells) lengths(strsplit(paste0(cells, ";"), ";", fixed = TRUE))

test_that("Crossref: an author with no name keeps the place in the names as in the ORCIDs", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  skip_if_not_installed("jsonlite")
  file <- crossref_file()
  on.exit(unlink(file), add = TRUE)
  papers <- suppressMessages(data_read(file))
  # The counterexample of the review: this was "Ana One; Ben Two" beside "; ; orcid-last".
  expect_identical(papers$authors[2], "Ana One; ; Ben Two")
  expect_identical(papers$orcids[2], "; ; orcid-last")
  # No name first, in the middle, last; a group; no name at all.
  expect_identical(papers$authors, c("; Ana One; Ben Two", "Ana One; ; Ben Two", "Ana One; Ben Two; ",
                                     "The Consortium; Eric Dupont", NA))
  expect_identical(papers$authors_raw[1:3], c("; One, Ana; Two, Ben", "One, Ana; ; Two, Ben", "One, Ana; Two, Ben; "))
  expect_identical(papers$orcids, c("; o1; o2", "; ; orcid-last", "o1; o2; o3", "; o2", NA))
  stated <- !is.na(papers$authors)
  expect_identical(places(papers$authors[stated]), places(papers$orcids[stated]))
  expect_identical(places(papers$authors_raw[stated]), places(papers$orcids[stated]))
  # An address is paired with a name; the address of an author with no name is never paired with "NA".
  expect_identical(papers$authors_with_addresses, c(NA, "Two B, U2", NA, NA, NA))
  expect_identical(papers$addresses[1:2], c("U0", "U2"))
  expect_false(any(grepl("NA", papers$authors_with_addresses, fixed = TRUE)))
})

test_that("Crossref: the ORCID of every named author is at the author's place after a read and a clean", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  skip_if_not_installed("jsonlite")
  file <- crossref_file()
  on.exit(unlink(file), add = TRUE)
  papers <- suppressMessages(data_read(file))
  cleaned <- suppressMessages(data_clean(papers))
  pairs <- \(data) {
    stated <- which(!is.na(data$authors))
    name <- lapply(strsplit(paste0(data$authors[stated], ";"), ";", fixed = TRUE), trimws)
    orcid <- lapply(strsplit(paste0(data$orcids[stated], ";"), ";", fixed = TRUE), trimws)
    expect_identical(lengths(name), lengths(orcid))
    pair <- paste(unlist(name), unlist(orcid))[nzchar(unlist(name)) & nzchar(unlist(orcid))]
    sort(unique(pair))
  }
  expected <- c("Ana One o1", "Ben Two o2", "Ben Two orcid-last", "Eric Dupont o2")
  expect_identical(pairs(papers), expected)
  expect_identical(pairs(cleaned), expected)
  # The places are no authors: four people in all, none of them empty.
  expect_identical(sort(unique(suppressMessages(data_long(papers, "authors"))$author)),
                   c("Ana One", "Ben Two", "Eric Dupont", "The Consortium"))
})

# ---- 7: replacement keeps the values and the ids ----------------------------------------------

test_that("data_replace() writes a new value into a column that is a factor", {
  journals <- data_tidy(data.frame(journal = factor(c("Old", "Other", "Old")), year = 2020:2022))
  # The counterexample of the review: this was NA with a warning of an invalid factor level.
  expect_no_warning(replaced <- suppressMessages(
    data_replace(journals, "journal", data.frame(from = "Old", to = "New"), sep = NULL)))
  expect_identical(replaced$journal, c("New", "Other", "New"))
  expect_identical(replaced$journal_original, journals$journal)
  expect_false(anyNA(replaced$journal))
  # The result is read by a verb as any bibliography is.
  expect_identical(suppressMessages(data_filter(replaced, include = 2020))$journal, "New")
  # Removing values from a factor leaves the values that stay.
  keywords <- data_tidy(data.frame(keywords = factor(c("a; b", "b", "c")), year = 2020:2022))
  expect_no_warning(left <- suppressMessages(.rp_remove(keywords, "keywords", "b", ";", "test")))
  expect_identical(left$keywords, c("a", NA, "c"))
})

test_that("data_replace() refuses to leave two papers with one id, and keeps a valid change of id", {
  papers <- data.frame(id = c("A", "B", "C"), year = 2020:2022)
  # The counterexample of the review: this returned two papers with the id B.
  expect_error(suppressMessages(data_replace(papers, "id", data.frame(from = "A", to = "B"), sep = NULL)),
               class = "scientometrics_bad_input")
  renamed <- suppressMessages(data_replace(papers, "id", data.frame(from = "A", to = "Z"), sep = NULL))
  expect_identical(renamed$id, c("Z", "B", "C"))
  expect_identical(renamed$id_original, papers$id)
  expect_identical(anyDuplicated(renamed$id), 0L)
  expect_identical(data_tidy(renamed), renamed)
  # A swap leaves every paper with an id of its own, in every order of the papers.
  swap <- data.frame(from = c("A", "B"), to = c("B", "A"))
  invisible(apply(orders_of(3L), 1L, \(order) {
    swapped <- suppressMessages(data_replace(papers[order, ], "id", swap, sep = NULL))
    expect_identical(swapped$id, unname(c(A = "B", B = "A", C = "C")[papers$id[order]]))
    expect_identical(anyDuplicated(swapped$id), 0L)
  }))
})

# ---- 11: a missing value in the long form is no value ----------------------------------------

test_that("data_wide() leaves out a missing or blank value and keeps the text \"NA\"", {
  papers <- data_tidy(data.frame(authors = c("A; B", "C; D", "E"), keywords = c("k1; k2", "k3", NA), year = 2020:2022))
  long <- data_long(papers, field = "authors")
  # The counterexample of the review: this was "A; NA", read back as two authors.
  long$author[long$author == "B"] <- NA_character_
  expect_message(wide <- data_wide(papers, long, field = "authors"), "1 rows of `long` have no author")
  expect_identical(wide$authors, c("A", "C; D", "E"))
  expect_identical(nrow(data_long(wide, field = "authors")), 4L)
  # A mixed group, a group that is all missing or blank, and a paper with no row.
  mixed <- data.frame(id = c("P00001", "P00001", "P00001", "P00002", "P00002"),
                      author = c("A", NA, "  ", NA, ""), position = c(1L, 2L, 3L, 1L, 2L))
  expect_identical(suppressMessages(data_wide(papers, mixed, field = "authors"))$authors, c("A", NA, NA))
  # The text "NA" is a value: a keyword, or an author so named.
  named <- data.frame(id = c("P00001", "P00001", "P00002"), keyword = c("NA", "sodium", NA))
  expect_identical(suppressMessages(data_wide(papers, named, field = "keywords"))$keywords, c("NA; sodium", NA, NA))
  expect_identical(data_long(data_tidy(data.frame(authors = "A; NA")), "authors")$author, c("A", "NA"))
  # Nothing missing: nothing is said, and the round trip changes nothing.
  whole <- data_long(papers, field = "keywords")
  expect_no_message(back <- data_wide(papers, whole, field = "keywords"))
  expect_identical(back, papers)
  expect_error(data_wide(papers, data.frame(id = NA, author = "X"), field = "authors"), class = "scientometrics_bad_input")
})

test_that("data_wide(): the rows of `long` in any order give the same papers", {
  papers <- data_tidy(data.frame(authors = c("A; B", "C"), year = 2020:2021))
  long <- data.frame(id = c("P00001", "P00001", "P00002", "P00002"), author = c("A", NA, "NA", "C"),
                     position = c(1L, 2L, 1L, 2L))
  expected <- c("A", "NA; C")
  orders <- orders_of(nrow(long))
  invisible(apply(orders, 1L, \(order) {
    expect_identical(suppressMessages(data_wide(papers, long[order, ], field = "authors"))$authors, expected)
  }))
})

# ---- 12: one field under two names ------------------------------------------------------------

test_that("a field under both names with different values is refused by every route, in both orders", {
  mixed <- data.frame(authors = "Tidy", AU = "Tagged", year = 2020)
  turned <- mixed[c("AU", "authors", "year")]
  routes <- list(tidy = data_tidy, direct = author_positions, cleaner = \(data) suppressMessages(author_clean(data)),
                 filter = \(data) data_filter(data, include = 2020), tags = data_bibliometrix)
  invisible(lapply(names(routes), \(route) {
    expect_error(routes[[route]](mixed), class = "scientometrics_column_conflict", info = route)
    expect_error(routes[[route]](turned), class = "scientometrics_column_conflict", info = route)
    expect_error(routes[[route]](mixed), class = "scientometrics_bad_input", info = route)
  }))
  # The message names both columns and counts the papers.
  expect_error(data_tidy(mixed), "`authors` and `AU` .* differ in 1 of 1 papers")
  # A tag with a suffix is the same field too; a missing value against a value is a difference.
  expect_error(data_tidy(data.frame(authors_original = c("X", NA), AU_ORIGINAL = c("X", "Y"))),
               class = "scientometrics_column_conflict")
  expect_error(data_tidy(data.frame(PY = c(2021, 2020), year = c(1, 2))), class = "scientometrics_column_conflict")
})

test_that("a field under both names with the same values is one column, by every route and in both orders", {
  single <- data.frame(authors = c("B, A; D, C", "D, C", "F, E; B, A"), year = c(2020, 2021, 2021))
  both <- data.frame(authors = single$authors, AU = single$authors, year = single$year,
                     PY = as.character(single$year))
  turned <- both[c("PY", "AU", "year", "authors")]
  tidy <- data_tidy(both)
  expect_identical(tidy, data_tidy(single))
  expect_identical(names(data_tidy(turned)), c("id", "year", "authors"))
  expect_identical(data_tidy(turned)$authors, single$authors)
  expect_identical(.bb_number(data_tidy(turned)$year), single$year)
  # Direct analysis.
  positions <- as.data.frame(author_positions(single))
  expect_identical(as.data.frame(author_positions(both)), positions)
  expect_identical(as.data.frame(author_positions(turned)), positions)
  expect_identical(as.data.frame(author_positions(tidy)), positions)
  # A cleaner writes the one column: no second copy is left as it was.
  cleaned <- suppressMessages(author_clean(single))
  expect_identical(suppressMessages(author_clean(both)), cleaned)
  expect_identical(suppressMessages(author_clean(turned))$authors, cleaned$authors)
  expect_false(any(grepl("\\.1$", names(suppressMessages(author_clean(turned))))))
  # A list-column and the same values as text are the same.
  listed <- data.frame(year = 2020:2021)
  listed$keywords <- list(c("a", "b"), character(0))
  listed$DE <- c("a; b", NA)
  expect_identical(data_tidy(listed)$keywords, c("a; b", NA))
  # Two columns under one and the same name are numbered, as before.
  twice <- data.frame(x = 1:2, x = 3:4, check.names = FALSE)
  expect_identical(names(data_tidy(twice)), c("id", "x", "x.1"))
})

test_that("the tags this package adds beside the tidy columns are its own, and are not refused later", {
  papers <- data_tidy(data.frame(keywords = c("a; b", "b"), year = 2020:2021))
  aliased <- .bb_check(papers)
  expect_identical(aliased$DE, papers$keywords)
  expect_identical(.bb_check(aliased), aliased)
  # A verb that writes its working copy (the tag) is read by that copy afterwards.
  aliased$DE <- c("a", "b")
  expect_identical(.bb_check(aliased)$DE, c("a", "b"))
  expect_identical(data_tidy(aliased)$keywords, c("a", "b"))
})

# ---- 16: years --------------------------------------------------------------------------------------

test_that("data_filter(): Inf is no year, and papers without a year are said to be undated", {
  undated <- data.frame(year = NA_real_)
  # The counterexample of the review: this was accepted, with two warnings and the years "Inf--Inf".
  expect_error(data_filter(undated, exclude = Inf), class = "scientometrics_bad_input")
  expect_error(data_filter(undated, include = c(2020, -Inf)), class = "scientometrics_bad_input")
  expect_error(data_filter(undated, exclude = NaN), class = "scientometrics_bad_input")
  papers <- data.frame(year = c(NA, 2020, NA, 2021), journal = c("A", "B", "C", "D"))
  expect_no_warning(expect_message(left <- data_filter(papers, exclude = 2020:2021),
                                   "2 of 4 papers kept \\(50.0%\\), no dated papers; left out: 2020 \\(1\\), 2021 \\(1\\)"))
  expect_identical(left$journal, c("A", "C"))
  expect_no_warning(expect_message(data_filter(undated, exclude = 2020), "1 of 1 papers kept \\(100.0%\\), no dated papers"))
  # With a dated paper kept, the years are those of the dated papers.
  expect_message(data_filter(papers, exclude = 2020), "3 of 4 papers kept \\(75.0%\\), 2021-2021; left out: 2020 \\(1\\)")
})

test_that("a cleaner run twice keeps the one column of the values as they first were", {
  skip_on_cran()
  papers <- data_tidy(data.frame(keywords = c("MOOCs; mooc", "Learning-analytics; learning analytics", "x"),
                                 authors = c("Saqr, M.; Saqr, Mohammed", "Saqr, Mohammed", "B, C"), year = 2020:2022))
  expect_identical(.bb_tagged_names(c("authors_original", "authors_id", "author_ids", "x_original")),
                   c("AU_ORIGINAL", "AU_ID", "author_ids", "x_original"))
  # A second run wrote `keywords_original` again beside the first, which data_tidy() numbered `.1`.
  once <- suppressMessages(keyword_clean(papers))
  twice <- suppressMessages(keyword_clean(once))
  expect_identical(twice, once)
  expect_identical(twice$keywords_original, papers$keywords)
  named_once <- suppressMessages(author_clean(papers))
  named_twice <- suppressMessages(author_clean(named_once))
  expect_identical(names(named_twice), names(named_once))
  expect_identical(named_twice$authors_original, papers$authors)
  whole <- suppressMessages(data_clean(suppressMessages(data_clean(papers))))
  expect_false(any(grepl("\\.[0-9]+$", names(whole))))
})
