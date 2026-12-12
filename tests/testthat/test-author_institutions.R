# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

quietly <- suppressMessages
read_fixture <- \(file) quietly(institution_clean(data_read(test_path("fixtures", "formats", file))))

test_that("institution_clean() names the institution of each author of Scopus and Web of Science records", {
  scopus <- read_fixture("scopus_csv.csv")
  expect_identical(toupper(scopus$author_institutions[1L]),
                   "SIMON FRASER UNIVERSITY; UNIVERSITY OF EDINBURGH; SIMON FRASER UNIVERSITY")
  wos <- read_fixture("wos_plaintext.txt")
  # Two schools of one university are one institution, and the paper lists each institution once.
  expect_identical(toupper(wos$author_institutions[1L]), "SIMON FRASER UNIV; UNIV EDINBURGH; SIMON FRASER UNIV")
  expect_identical(toupper(wos$institutions[1L]), "SIMON FRASER UNIV; UNIV EDINBURGH")
  # The tab-delimited and the BibTeX export of the same records say the same.
  expect_identical(read_fixture("wos_tab_utf8.txt")$author_institutions, wos$author_institutions)
  expect_identical(read_fixture("wos_bibtex.bib")$author_institutions[1L], wos$author_institutions[1L])
  # Every entry is the place of one author, and every name is one of the paper's institutions.
  listed <- lapply(strsplit(wos$author_institutions, "[;|]"), trimws)
  of_paper <- lapply(strsplit(wos$institutions, ";"), trimws)
  expect_true(all(mapply(\(ours, all) all(is.na(ours) | !nzchar(ours) | ours %in% all), listed, of_paper)))
})

stated <- data.frame(
  authors = c("Ann Li; Al Li; Bo Ek", "Bo Ek; Cy Roe", "Bo Ek"), authors_short = c("Li A.; Li A.; Ek B.", "Ek B.; Roe C.", "Ek B."),
  authors_with_addresses = c("Li A., University of Oulu, Oulu, Finland; Li A., University of Turku, Turku, Finland; Ek B., University of Oulu, Oulu, Finland",
                             "Ek B., University of Oulu, Oulu, Finland; Ek B., Aalto University, Espoo, Finland; Roe C.",
                             "Ek B., Alto University, Espoo, Finland"),
  addresses = c("University of Oulu, Oulu, Finland; University of Turku, Turku, Finland",
                "University of Oulu, Oulu, Finland; Aalto University, Espoo, Finland", "Alto University, Espoo, Finland"),
  year = c(2018, 2019, 2021), stringsAsFactors = FALSE)

test_that("an author at two institutions has both, and two authors written alike have none", {
  cleaned <- quietly(institution_clean(stated))
  expect_identical(toupper(cleaned$author_institutions),
                   c("; ; UNIVERSITY OF OULU", "UNIVERSITY OF OULU | AALTO UNIVERSITY; ", "ALTO UNIVERSITY"))
  # A second run gives the same.
  expect_identical(quietly(institution_clean(cleaned))$author_institutions, cleaned$author_institutions)
  # The move is read from it.
  moved <- as.data.frame(quietly(author_mobility(cleaned, level = "institution")))
  expect_identical(moved$name, "Bo Ek")
  expect_identical(moved$type, "migrant")
})

test_that("author_mobility() reads the institutions from the addresses itself", {
  asked <- quietly(author_mobility(stated, level = "institution"))
  cleaned <- quietly(author_mobility(institution_clean(stated), level = "institution"))
  expect_equal(as.data.frame(asked), as.data.frame(cleaned))
})

test_that("data_replace() on institutions also replaces them in author_institutions", {
  cleaned <- quietly(institution_clean(stated))
  merged <- quietly(data_replace(cleaned, column = "institutions",
                                 replace = data.frame(from = "ALTO UNIVERSITY", to = "AALTO UNIVERSITY")))
  expect_identical(toupper(merged$author_institutions),
                   c("; ; UNIVERSITY OF OULU", "UNIVERSITY OF OULU | AALTO UNIVERSITY; ", "AALTO UNIVERSITY"))
  # Two names of one author that become one are written once; an empty place and a missing cell stay.
  swap <- data.frame(from = "B", to = "A")
  expect_identical(.rp_by_author(c("A | B; ; C", NA, "B"), swap), c("A; ; C", NA, "A"))
})

test_that("records that state the institutions author by author keep them", {
  papers <- quietly(data_read(test_path("fixtures", "formats", "openalex_api.json")))
  expect_identical(quietly(institution_clean(papers))$author_institutions, papers$author_institutions)
})
