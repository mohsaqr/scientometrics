# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

write_bib <- function() {
  file <- tempfile(fileext = ".bib")
  writeLines(c(
    "Scopus", "EXPORT DATE: 28 November 2026", "",
    "@ARTICLE{Saqr2023,",
    "\tauthor = {Saqr, Mohammed and López-Pernas, Sonsoles and Tedre},",
    "\ttitle = {A study of",
    "learning analytics},",
    "\tyear = {2023},",
    "\tjournal = {Computers and Education},",
    "\tdoi = {10.1/abc},",
    "\taffiliations = {School of Computing, University of Eastern Finland, Joensuu, 80100, Finland; Universidad Politécnica de Madrid, Madrid, Spain},",
    "\tauthor_keywords = {Learning analytics; MOOCs},",
    "\tkeywords = {human; article},",
    "\tcorrespondence_address = {M. Saqr; University of Eastern Finland, Joensuu, Finland; email: m@example.org},",
    "\ttype = {Article},",
    "\tnote = {Cited by: 41; All Open Access; Gold Open Access},",
    "\tsource = {Scopus}",
    "}", "",
    "@CONFERENCE{Tedre2024,",
    "\tauthor = {Tedre, Matti},",
    "\ttitle = {Computing education},",
    "\tyear = {2024},",
    "\tjournal = {ACM Proceedings},",
    "\taffiliations = {Stockholm University, Stockholm, Sweden},",
    "\tauthor_keywords = {learning analytics},",
    "\ttype = {Conference paper},",
    "\tnote = {},",
    "\tfunding_text 1 = {Funded by ABC},",
    "\tdoi = {10.2/x},",
    "\tdoi = {10.2/y},",
    "\tabstract = {First line",
    "}",
    "second line},",
    "\tsource = {Scopus}",
    "}", "",
    "@ARTICLE{Saqr2023a,",
    "\tauthor = {Saqr, Mohammed},",
    "\ttitle = {A study of learning analytics},",
    "\tyear = {2023},",
    "\tjournal = {Computers and Education},",
    "\tdoi = {10.1/ABC},",
    "\ttype = {Article},",
    "\tnote = {Cited by: 2},",
    "\tsource = {Scopus}",
    "}"), file, useBytes = TRUE)
  file
}

read_quietly <- \(...) suppressMessages(data_read(...))

test_that("data_read() copies every record and field of a Scopus BibTeX export", {
  papers <- read_quietly(write_bib())
  expect_equal(nrow(papers), 3L)
  expect_identical(papers$id, c("P00001", "P00002", "P00003"))
  expect_false(any(vapply(papers, is.list, logical(1))))
  # Hand-read from the file above.
  expect_identical(papers$title[1], "A study of learning analytics")
  expect_identical(papers$year, c(2023L, 2024L, 2023L))
  # Every person under the full name, given names first; a name without a comma stays as written.
  expect_identical(papers$authors[1], "Mohammed Saqr; Sonsoles Lopez-Pernas; Tedre")
  expect_identical(papers$authors_raw[1], "Saqr, Mohammed and L\u00f3pez-Pernas, Sonsoles and Tedre")
  expect_identical(papers$keywords[1], "Learning analytics; MOOCs")
  expect_identical(papers$keywords_plus[1], "human; article")
  expect_identical(papers$type, c("Article", "Conference paper", "Article"))
  expect_identical(papers$entry_type, c("ARTICLE", "CONFERENCE", "ARTICLE"))
  expect_identical(papers$source_id, c("Saqr2023", "Tedre2024", "Saqr2023a"))
  expect_identical(papers$export_date, rep("28 November 2026", 3L))
  expect_true(all(grepl("\\.bib$", papers$file)))
})

test_that("data_read() derives nothing", {
  papers <- read_quietly(write_bib())
  expect_length(intersect(names(papers), c("country", "author_country", "institutions", "institution", "label",
                                           "duplicate_of", "email", "authors_full")), 0L)
  # The fields the read values come from are kept as written.
  expect_identical(papers$note[c(1, 3)], c("Cited by: 41; All Open Access; Gold Open Access", "Cited by: 2"))
  expect_true(grepl("email: m@example.org", papers$correspondence[1], fixed = TRUE))
})

test_that("citations and open access are read from the note, and nothing is assumed", {
  papers <- read_quietly(write_bib())
  # 41 and 2 are written. The second record's note states no count: it stays missing.
  expect_identical(papers$cited_by_count, c(41L, NA, 2L))
  expect_identical(papers$open_access, c("All Open Access; Gold Open Access", NA, NA))
})

test_that("odd records are kept whole: a field name with a digit, a field twice, a brace line in a value", {
  papers <- read_quietly(write_bib())
  expect_identical(papers$funding_text_1[2], "Funded by ABC")
  expect_identical(papers$doi[2], "10.2/x; 10.2/y")
  expect_identical(papers$abstract[2], "First line } second line")
  # The address before the odd fields ends where it should.
  expect_identical(papers$addresses[2], "Stockholm University, Stockholm, Sweden")
  expect_message(data_read(write_bib()), "3 records .*, [0-9]+ fields, .*; 1 fields written twice, both values kept")
})

test_that("a year that is not a number is left missing, said, and kept", {
  file <- tempfile(fileext = ".bib")
  writeLines(c("Scopus", "@ARTICLE{A,", "\ttitle = {T},", "\tyear = {2021a},", "\tsource = {Scopus}", "}"), file)
  expect_message(papers <- data_read(file), "1 years not a number, kept in year_raw")
  expect_true(is.na(papers$year))
  expect_identical(papers$year_raw, "2021a")
})

test_that("several files are read together and say where each record came from", {
  one <- write_bib()
  two <- write_bib()
  both <- read_quietly(c(one, two))
  expect_equal(nrow(both), 6L)
  expect_identical(both$file, rep(basename(c(one, two)), each = 3L))
  expect_equal(anyDuplicated(both$id), 0L)
})

test_that("country_extract() adds one column, and says what it holds", {
  papers <- read_quietly(write_bib())
  read <- suppressMessages(country_extract(papers, corresponding = FALSE))
  expect_identical(setdiff(names(read), names(papers)), c("country", "country_source"))
  # A BibTeX export does not tie authors to addresses: one entry per address, in their order.
  expect_identical(read$country, c("Finland; Spain", "Sweden", NA))
  expect_message(country_extract(papers), "`country` has one entry per address, not per author; 2 of 3 papers have a country")
  expect_true(formals(country_extract)$corresponding)
})

test_that("countries are counted by the corresponding author, or by fractions of a paper", {
  # One paper: two addresses in Finland and one in Sweden, corresponding from Sweden.
  # A second paper: one address in Spain, no correspondence address.
  papers <- data_tidy(data.frame(
    addresses = c("Aalto University, Espoo, Finland; University of Oulu, Oulu, Finland; KTH, Stockholm, Sweden",
                  "UPM, Madrid, Spain"),
    correspondence = c("A. B; KTH, Stockholm, Sweden; email: a@example.org", NA), stringsAsFactors = FALSE))
  read <- suppressMessages(country_extract(papers))
  expect_identical(read$country, c("Finland; Finland; Sweden", "Spain"))
  expect_identical(read$corresponding_country, c("Sweden", "Spain"))
  corresponding <- as.data.frame(.frequencies(read, what = "countries"))
  expect_identical(corresponding$name, c("Spain", "Sweden"))
  expect_equal(corresponding$papers, c(1, 1))
  fractional <- as.data.frame(.frequencies(read, what = "countries", counting = "fractional"))
  # Hand-computed: paper 1 gives Finland 2/3 and Sweden 1/3; paper 2 gives Spain 1.
  expect_identical(fractional$name, c("Spain", "Finland", "Sweden"))
  expect_equal(fractional$papers, c(1, 2 / 3, 1 / 3))
  # Invariant: the fractions add up to the number of papers with a country.
  expect_equal(sum(fractional$papers), 2)
  expect_equal(fractional$percent_papers, 100 * c(1, 2 / 3, 1 / 3) / 2)
  expect_error(.frequencies(read, what = "countries", counting = "full"))
  expect_error(.frequencies(data.frame(SO = "A", PY = 2020), what = "countries", counting = "fractional"),
               class = "scientometrics_bad_input")
})

test_that("the corresponding author's country is the second column, by default", {
  papers <- read_quietly(write_bib())
  read <- suppressMessages(country_extract(papers))
  # With each of the two, where it comes from.
  expect_identical(setdiff(names(read), names(papers)),
                   c("country", "country_source", "corresponding_country", "corresponding_country_inferred"))
  # Record 1 states a correspondence address; record 2 has none and takes its first address; record 3 has no address.
  expect_identical(read$corresponding_country, c("Finland", "Sweden", NA))
  expect_message(country_extract(papers, corresponding = TRUE),
                 "from the correspondence address in 1 papers, inferred from the first address in 1, missing in 1")
  stated <- suppressMessages(country_extract(papers, corresponding = TRUE, infer = FALSE))
  expect_identical(stated$corresponding_country, c("Finland", NA, NA))
  expect_identical(stated$country, read$country)
})

test_that("the first address is not always the corresponding author's", {
  # The first address is in Spain; the correspondence address, in Finland, is what is stated.
  paper <- data_tidy(data.frame(
    addresses = "Universidad Polit\u00e9cnica de Madrid, Madrid, Spain; University of Eastern Finland, Joensuu, Finland",
    correspondence = "M. Saqr; University of Eastern Finland, Joensuu, Finland; email: m@example.org",
    stringsAsFactors = FALSE))
  expect_identical(suppressMessages(country_extract(paper, corresponding = TRUE))$corresponding_country, "Finland")
  without <- paper
  without$correspondence <- NA_character_
  expect_identical(suppressMessages(country_extract(without, corresponding = TRUE))$corresponding_country, "Spain")
  expect_true(is.na(suppressMessages(country_extract(without, corresponding = TRUE, infer = FALSE))$corresponding_country))
})

test_that("an address that does not end in a country gives none, and is reported", {
  odd <- data_tidy(data.frame(addresses = c("Dept of Physics, Harvard Medical School; MIT, Cambridge, United States",
                                            "Sony; Uni, Atlantis; Pago Pago, American Samoa"), stringsAsFactors = FALSE))
  expect_message(read <- country_extract(odd), "3 of 5 addresses do not end in a country and give none")
  # An address without a country keeps its place, empty, so the entries stay in the order of the addresses.
  expect_identical(read$country, c("; United States", "; ; American Samoa"))
  counted <- as.data.frame(.frequencies(read, what = "countries", counting = "fractional"))
  expect_identical(sort(counted$name), c("American Samoa", "United States"))
  expect_identical(suppressMessages(country_extract(odd, known = "Atlantis"))$country,
                   c("; United States", "; Atlantis; American Samoa"))
  expect_error(country_extract(data.frame(year = 2020)), class = "scientometrics_bad_input")
  expect_error(country_extract(odd, known = 1), class = "scientometrics_bad_input")
  expect_error(country_extract(odd, infer = NA), class = "scientometrics_bad_input")
  expect_error(country_extract(odd, corresponding = "yes"), class = "scientometrics_bad_input")
})

test_that("a mangled ampersand does not cut an address in two", {
  file <- tempfile(fileext = ".bib")
  writeLines(c("Scopus", "@ARTICLE{A,", "\ttitle = {T},",
               "\taffiliations = {IMU Centre for Education & amp; Human Biology, IMU University, Kuala Lumpur, Malaysia},",
               "\tsource = {Scopus}", "}"), file)
  papers <- suppressMessages(data_read(file))
  expect_identical(papers$addresses, "IMU Centre for Education & Human Biology, IMU University, Kuala Lumpur, Malaysia")
  expect_identical(suppressMessages(country_extract(papers))$country, "Malaysia")
})

test_that("data_duplicates() lists pairs with their evidence and changes nothing", {
  papers <- read_quietly(write_bib())
  pairs <- data_duplicates(papers)
  # Records 1 and 3 share the title and the year; their DOIs differ only in capitals.
  expect_equal(nrow(pairs), 1L)
  expect_identical(c(pairs$id, pairs$other_id), c("P00001", "P00003"))
  expect_identical(pairs$by, "doi")
  expect_true(pairs$same_title)
  expect_true(pairs$same_journal)
  expect_identical(c(pairs$cited_by_count, pairs$other_cited_by_count), c(41L, 2L))
  # A book's DOI shared by two chapters: listed, with pages that differ.
  chapters <- data_tidy(data.frame(title = c("Chapter one", "Chapter two"), year = c(2020, 2020),
                                   doi = c("10.4324/b", "10.4324/b"), pages = c("511-519", "520-531")))
  shared <- data_duplicates(chapters)
  expect_identical(shared$by, "doi")
  expect_false(shared$same_title)
  expect_false(shared$same_pages)
  expect_equal(nrow(data_duplicates(data_tidy(data.frame(title = c("A", "B"), year = c(1, 2))))), 0L)
  expect_error(data_duplicates(data.frame(year = 2020)), class = "scientometrics_bad_input")
})

test_that("counting takes one spelling for an entry written in several capitalisations", {
  papers <- read_quietly(write_bib())
  keywords <- as.data.frame(.frequencies(papers, what = "keywords"))
  # "Learning analytics" (record 1) and "learning analytics" (record 2) are one keyword.
  expect_equal(keywords$papers[toupper(keywords$name) == "LEARNING ANALYTICS"], 2L)
  expect_equal(sum(toupper(keywords$name) == "LEARNING ANALYTICS"), 1L)
  expect_identical(.bb_one_spelling(c("a b", "A B", "A B", "x")), c("A B", "A B", "A B", "x"))
  expect_identical(.bb_one_spelling(c("ab", "Ab")), c("Ab", "Ab"))
  capitals <- c("B", "A", "B")
  expect_identical(.bb_one_spelling(capitals), capitals)
})

test_that("data_read() refuses a missing file and an empty one by class", {
  expect_error(data_read(tempfile(fileext = ".bib")), class = "scientometrics_bad_input")
  expect_error(data_read(1), class = "scientometrics_bad_input")
  empty <- tempfile(fileext = ".bib")
  writeLines(c("Scopus", "source = {Scopus}"), empty)
  expect_error(data_read(empty, format = "scopus_bibtex"), class = "scientometrics_bad_input")
})

test_that("countries are shared by author position with the schemes of crisstats", {
  # One paper: Switzerland, Germany, Germany in that order. Hand-computed shares of Switzerland:
  # equal 1/3; harmonic 1/(1 + 1/2 + 1/3) = 6/11; arithmetic 3/(3 + 2 + 1) = 1/2;
  # first and last doubled 2/(2 + 1 + 2) = 2/5; geometric 1/(1 + 1/2 + 1/4) = 4/7;
  # position weights 1, 0.8, 0.6 give 1/2.4 = 5/12.
  paper <- data.frame(AU_CO = "Switzerland; Germany; Germany", stringsAsFactors = FALSE)
  swiss <- \(...) { counted <- as.data.frame(.frequencies(paper, what = "countries", ...)); counted$papers[counted$name == "Switzerland"] }
  expect_equal(swiss(counting = "fractional"), 1 / 3)
  expect_equal(swiss(counting = "harmonic"), 6 / 11)
  expect_equal(swiss(counting = "arithmetic"), 1 / 2)
  expect_equal(swiss(counting = "first_last"), 2 / 5)
  expect_equal(swiss(counting = "geometric"), 4 / 7)
  expect_equal(swiss(counting = "position_weighted"), 5 / 12)
  expect_equal(swiss(counting = "first_last", first_last_weight = 1), 1 / 3)
  expect_equal(swiss(counting = "position_weighted", position_weights = c(3, 1)), 3 / 5)
})

test_that("every counting scheme gives each paper exactly one unit, whatever the authors", {
  set.seed(7)
  pool <- c("Finland", "Spain", "Germany", "Sweden", "China")
  entries <- vapply(sample(1:6, 200, replace = TRUE), \(size) paste(sample(pool, size, replace = TRUE), collapse = "; "),
                    character(1))
  # An author without a country takes no share: the paper is still one unit.
  entries[1:20] <- paste0("; ", entries[1:20])
  papers <- data.frame(AU_CO = entries, stringsAsFactors = FALSE)
  schemes <- c("fractional", "harmonic", "arithmetic", "first_last", "geometric", "position_weighted")
  totals <- vapply(schemes, \(scheme) sum(as.data.frame(.frequencies(papers, what = "countries", counting = scheme))$papers),
                   numeric(1))
  expect_equal(unname(totals), rep(200, length(schemes)))
  # A sole author has the whole paper under every scheme.
  alone <- data.frame(AU_CO = "Chile", stringsAsFactors = FALSE)
  expect_equal(vapply(schemes, \(scheme) as.data.frame(.frequencies(alone, what = "countries", counting = scheme))$papers,
                      numeric(1), USE.NAMES = FALSE), rep(1, length(schemes)))
  expect_error(.frequencies(papers, what = "countries", counting = "first_last", first_last_weight = 0),
               class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, what = "countries", counting = "position_weighted", position_weights = c(1, -1)),
               class = "scientometrics_bad_input")
})

# ---- added: country_extract() and data_duplicates() ------------------------------------------

test_that("country_extract() reads the last part of each address, by hand", {
  papers <- data_tidy(data.frame(
    addresses = c("Univ of Eastern Finland, Joensuu, Finland; UPM, Madrid, Spain", "Stanford Univ, Stanford, CA 94305 USA.",
                  "Somewhere, Atlantis", NA),
    correspondence = c("M. Saqr; UPM, Madrid, Spain; email: m@example.org", NA, NA, NA), stringsAsFactors = FALSE))
  read <- suppressMessages(country_extract(papers))
  # A Web of Science address of the United States ends in the state and the postcode: its country is the United States.
  expect_identical(read$country, c("Finland; Spain", "United States", NA, NA))
  # Paper 1 from its correspondence address (Spain, not its first address); paper 2 inferred from its first.
  expect_identical(read$corresponding_country, c("Spain", "United States", NA, NA))
  expect_identical(suppressMessages(country_extract(papers, infer = FALSE))$corresponding_country,
                   c("Spain", NA, NA, NA))
  said <- testthat::capture_messages(country_extract(papers))
  expect_match(said, "from the correspondence address in 1 papers, inferred from the first address in 1, missing in 2",
               all = FALSE)
  expect_error(country_extract(papers, sep = c(";", ",")), class = "scientometrics_bad_input")
})

test_that("country_extract() gives each paper its countries whatever the order of the rows", {
  papers <- data_tidy(data.frame(
    addresses = c("A, Oslo, Norway; B, Lund, Sweden", "C, Paris, France", "D, Nowhere", "E, Rome, Italy; F, Bern, Switzerland"),
    stringsAsFactors = FALSE))
  forward <- suppressMessages(country_extract(papers))
  backward <- suppressMessages(country_extract(papers[4:1, ]))
  expect_identical(backward$country[match(forward$id, backward$id)], forward$country)
  expect_identical(backward$corresponding_country[match(forward$id, backward$id)], forward$corresponding_country)
})

test_that("data_duplicates() pairs each later record with the first that shares its key", {
  papers <- data_tidy(data.frame(title = c("A study", "A study", "Another", "A  STUDY!", "Other"),
                               year = c(2020, 2020, 2021, 2020, 2020),
                               doi = c("10.1/a", "10.1/A", NA, " 10.1/a ", NA), stringsAsFactors = FALSE))
  pairs <- data_duplicates(papers)
  # Three records share the DOI 10.1/a (in capitals, trimmed): records 2 and 4 are each paired with record 1,
  # once, under "doi", although they share the title and the year as well.
  expect_identical(pairs$id, c("P00001", "P00001"))
  expect_identical(pairs$other_id, c("P00002", "P00004"))
  expect_identical(pairs$by, c("doi", "doi"))
  # "A  STUDY!" and "A study" have the same letters.
  expect_identical(pairs$same_title, c(TRUE, TRUE))
  expect_identical(pairs$same_journal, c(NA, NA))
  # Without DOIs, the same pairs are found by title and year.
  by_title <- data_duplicates(papers[c("id", "title", "year")])
  expect_identical(by_title$by, c("title and year", "title and year"))
  expect_identical(by_title$other_id, c("P00002", "P00004"))
})

test_that("data_duplicates() finds the same pairs whatever the order of the rows", {
  papers <- data_tidy(data.frame(title = c("One", "Two", "One", "Three", "Two"), year = c(2020, 2021, 2020, 2022, 2021),
                               stringsAsFactors = FALSE))
  pair_keys <- \(pairs) sort(vapply(seq_len(nrow(pairs)), \(i) paste(sort(c(pairs$id[i], pairs$other_id[i])), collapse = "-"),
                                    character(1)))
  expect_identical(pair_keys(data_duplicates(papers)), c("P00001-P00003", "P00002-P00005"))
  expect_identical(pair_keys(data_duplicates(papers[5:1, ])), pair_keys(data_duplicates(papers)))
  expect_error(data_duplicates("papers"), class = "scientometrics_bad_input")
})
