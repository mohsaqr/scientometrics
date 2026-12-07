# Defects found by the review of 0.4.6 in the readers, the cleaners, the search and the terms of gender.
quiet <- suppressMessages
bad <- "scientometrics_bad_input"
fixture <- \(name) test_path("fixtures", "formats", name)
# A file written in UTF-8 whatever the locale, and read.
read_text <- function(lines, extension) {
  file <- tempfile(fileext = extension)
  on.exit(unlink(file), add = TRUE)
  writeLines(enc2utf8(lines), file, useBytes = TRUE)
  quiet(data_read(file, check_memory = FALSE))
}
# Text of given bytes that does not say its encoding, as typed or read in the C locale.
of_bytes <- \(...) rawToChar(as.raw(c(...)))

test_that("the order of the papers does not decide which of them are duplicates", {
  papers <- data.frame(id = 1:3, title = "Editorial", year = 2020, journal = c("Journal A", "Journal B", "Journal B"))
  kept <- \(data) quiet(data_deduplicate(data, rules = "title_year", output = "data"))$journal
  # One editorial of each journal: the two of Journal B are one paper.
  expect_setequal(kept(papers), c("Journal A", "Journal B"))
  expect_length(kept(papers), 2L)
  expect_setequal(kept(papers[c(2, 1, 3), ]), c("Journal A", "Journal B"))
  expect_length(kept(papers[3:1, ]), 2L)
})

test_that("authors in a list-column are counted one by one, under the tag and under the tidy name", {
  papers <- data.frame(PY = 2020:2021, gender = c("female; male", "female"))
  papers$AU <- list(c("Ada Smith", "John Brown"), "Ada Smith")
  positions <- \(data) as.data.frame(get_results(quiet(gender_authorship(data)), "positions"))
  tagged <- subset(positions(papers), position == "all")
  # Three authorships, two of them of women; by paper, (1/2 + 1) / 2.
  expect_equal(c(tagged$authorships, tagged$assigned, tagged$women, tagged$men), c(3, 3, 2, 1))
  expect_equal(tagged$percent_women, 200 / 3)
  expect_equal(tagged$percent_women_fractional, 75)
  expect_equal(positions(data_tidy(papers)), positions(papers))
})

test_that("a ';' inside one reference of a list-column does not make two of it", {
  papers <- data.frame(year = 2020:2021)
  papers$references <- list("Smith J, (2018), J A, V1, P1; appendix", "Jones R, (2019), J B, V1, P2")
  tagged <- stats::setNames(papers, c("year", "CR"))
  expect_equal(nrow(as.data.frame(quiet(reference_extract(papers)))), 2L)
  expect_equal(nrow(as.data.frame(quiet(reference_extract(tagged)))), 2L)
  # The data a verb has read can be read again.
  expect_identical(data_tidy(.bb_internal(papers["references"]))$references[2], "Jones R, (2019), J B, V1, P2")
})

test_that("the DOI of a reference in PubMed XML is not the DOI of the paper", {
  skip_if_not_installed("xml2")
  papers <- read_text(c(
    "<PubmedArticleSet><PubmedArticle>",
    "<MedlineCitation><PMID>1</PMID><Article><ArticleTitle>Citing work</ArticleTitle></Article></MedlineCitation>",
    "<PubmedData><ArticleIdList><ArticleId IdType='pubmed'>1</ArticleId></ArticleIdList>",
    "<ReferenceList><Reference><Citation>Cited work</Citation><ArticleIdList>",
    "<ArticleId IdType='doi'>10.1234/cited</ArticleId></ArticleIdList></Reference></ReferenceList>",
    "</PubmedData></PubmedArticle></PubmedArticleSet>"), ".xml")
  expect_true(is.na(papers$doi))
  expect_match(papers$references, "10.1234/cited", fixed = TRUE)
})

test_that("a DOI with ';' inside a reference is read whole", {
  doi <- "10.1002/(SICI)1234-5678(1999)10:1<4::AID-A>3.0.CO;2-X"
  papers <- read_text(c("PT J", "TI Citing paper", "PY 2020", paste0("CR LEE A, 1999, JOURNAL, V10, P4, DOI ", doi), "ER"),
                      ".txt")
  expect_equal(nrow(data_long(papers, field = "references")), 1L)
  expect_identical(tolower(get_results(quiet(reference_list(papers)), "frequencies")$doi), tolower(doi))
})

test_that("keep = 'id' keeps every paper", {
  whole <- quiet(data_read(fixture("scopus_csv.csv"), check_memory = FALSE))
  ids <- quiet(data_read(fixture("scopus_csv.csv"), keep = "id", check_memory = FALSE))
  expect_identical(ids$id, whole$id)
})

test_that("a column that only a later file has can be kept, and one that no file has is refused", {
  files <- c(fixture("generic.ris"), fixture("openalex.csv"))
  kept <- \(files, keep) quiet(data_read(files, keep = keep, check_memory = FALSE))
  expect_named(kept(files, "country_codes"), c("id", "country_codes"))
  expect_named(kept(rev(files), "country_codes"), c("id", "country_codes"))
  expect_error(kept(files, "no_such_column"), class = bad)
})

test_that("a cell of references without one is no paper with references", {
  papers <- data.frame(references = c("Smith J, 2010, J X, V1, P1", " ; ", NA))
  cited <- get_results(quiet(reference_list(papers)), "frequencies")
  expect_equal(c(cited$papers, cited$percent_papers), c(1, 100))
})

test_that("two spellings of one work in one paper are one paper for min_papers", {
  work <- "Smith J, 2010, Journal X, V1, P1"
  other <- "Smith J, 2010, Journal X, V1, P2"
  papers <- data.frame(references = c(paste(work, toupper(work), sep = "; "), other, other))
  sheet <- tempfile(fileext = ".csv")
  quiet(reference_clean(papers, decisions = sheet, min_papers = 2))
  # The first work is in one paper, so no pair has two works of two papers.
  expect_equal(nrow(.kr_read_csv(sheet)), 0L)
})

test_that("phrases of equal score are in the order written", {
  # "beta gamma" and "gamma omega" are not told apart by their score, log(2).
  papers <- data.frame(abstract = c("Beta gamma and omega.", "Beta and gamma."))
  found <- quiet(keyword_extract(papers, method = "tfidf", ngrams = 2, n = 1, min_papers = 1, scores = TRUE))
  expect_identical(found$keyword[1], "beta gamma")
  expect_equal(found$score[1], log(2))
})

test_that("a text without a phrase gives an empty table", {
  found <- quiet(keyword_extract(data.frame(abstract = "Beta and gamma"), method = "ngrams", ngrams = 2, scores = TRUE))
  expect_equal(nrow(found), 0L)
  expect_named(found, c("id", "rank", "keyword", "score"))
})

test_that("authors in a list-column alone do not make data of bibnets", {
  listed <- data.frame(id = 8)
  listed$authors <- list(c("Smith, Robin", "Lee, Pat"))
  merged <- quiet(data_merge(a = listed, b = data.frame(id = 9, authors = "Smith, Robin; Lee, Pat")))
  expect_identical(merged$authors, rep("Smith, Robin; Lee, Pat", 2))
  expect_equal(as.numeric(merged$origin_id), c(8, 9))
})

test_that("BibTeX is read whatever the lines its fields are on", {
  one_line <- read_text("@article{x, author={Smith, Jane}, title={A result}, year={2020}}", ".bib")
  expect_identical(c(one_line$authors, one_line$title), c("Jane Smith", "A result"))
  expect_equal(as.numeric(one_line$year), 2020)
  # Two fields on a line; a comma and "=" inside a value, in braces and in quotation marks, are text.
  two <- read_text(c("@article{x,", "author = {X, A}, title = {Y, b = c},", "year=2020, journal = \"J, k = 2\"", "}"), ".bib")
  expect_identical(c(two$authors, two$title, two$journal), c("A X", "Y, b = c", "J, k = 2"))
  # As doi.org writes it: a space first, everything on one line.
  doi_org <- read_text(paste(
    " @article{Doe_2021, title={People, Ideas}, volume={21}, DOI={10.1234/abc}, journal={Journal X},",
    "author={Doe, Jane and Roe, Richard}, year={2021}, month=sep, pages={1–17} }"), ".bib")
  expect_identical(c(doi_org$title, doi_org$authors, doi_org$doi), c("People, Ideas", "Jane Doe; Richard Roe", "10.1234/abc"))
  # Two records on a line.
  records <- read_text("@article{a, title={One}, year=2020}@book{b, title=\"Two, year = 1999\", year = 2021}", ".bib")
  expect_identical(records$title, c("One", "Two, year = 1999"))
  expect_equal(as.numeric(records$year), c(2020, 2021))
  # A value in quotation marks that runs over lines is one value.
  over <- read_text(c("@article{a,", "  abstract = \"first line", "  goes on, year = 1900, more\", title = {Real},",
                      "  year = {2020}", "}"), ".bib")
  expect_identical(c(over$abstract, over$title), c("first line goes on, year = 1900, more", "Real"))
  expect_equal(as.numeric(over$year), 2020)
})

test_that("a MEDLINE record without full names keeps its authors and addresses", {
  papers <- read_text(c("PMID- 1", "TI  - Recent", "FAU - One, Ana", "AU  - One A", "",
                        "PMID- 2", "TI  - Older", "AU  - Two B", "AD  - B University, Sweden"), ".nbib")
  expect_identical(papers$authors, c("Ana One", "Two B"))
  expect_identical(papers$addresses, c(NA, "B University, Sweden"))
})

test_that("a citation count of Scopus BibTeX that is no whole number is missing", {
  papers <- read_text(c("@article{a,", "  title = {Title},", "  year = {2021},", "  source = {Scopus},",
                        "  note = {Cited by: 1.9}", "}"), ".bib")
  expect_true(is.na(papers$cited_by_count))
  expect_match(papers$cited_by_count_raw, "1.9", fixed = TRUE)
})

test_that("a search finds -sis and -ses, each from the other", {
  papers <- data.frame(id = 1:3, title = c("Clinical diagnosis", "Clinical diagnoses", "Clinical cases"))
  found <- \(term) quiet(data_subset(papers, term))$id
  expect_equal(as.numeric(found("diagnosis")), 1:2)
  expect_equal(as.numeric(found("diagnoses")), 1:2)
  expect_equal(as.numeric(found("cases")), 3)
})

test_that("PUBYEAR reads a year within rounding of a whole year as that year", {
  papers <- data.frame(id = c("x", "y", "z"), title = "Some paper", year = c(2020 + 1e-9, 2020, 2021))
  expect_identical(quiet(data_subset(papers, query = "PUBYEAR = 2020"))$id, c("x", "y"))
})

test_that("a second search for the terms of gender replaces the columns of the first", {
  papers <- quiet(data_subset(data.frame(title = "Gender bias"), gender_terms = TRUE))
  again <- quiet(data_subset(papers, gender_terms = gender_terms(remove = "gender*", include = "bias")))
  expect_equal(anyDuplicated(names(again)), 0L)
  expect_setequal(names(again), names(papers))
  expect_identical(again$gender_terms, "bias")
})

test_that("a term of gender given twice, in capitals or not, is refused", {
  expect_error(gender_terms(include = c("Cohort", "cohort")), class = bad)
})

test_that("no figure is drawn when no author is assigned a gender", {
  papers <- data.frame(authors = "Ada Smith", gender = NA_character_)
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  expect_warning(quiet(print(gender_authorship(papers, plot = TRUE))), "no figure is drawn") |> utils::capture.output()
})

test_that("a seed that cannot be set leaves no second warning", {
  seeded <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  before <- if (seeded) get(".Random.seed", envir = globalenv())
  if (seeded) rm(".Random.seed", envir = globalenv())
  on.exit(if (seeded) assign(".Random.seed", before, envir = globalenv()), add = TRUE)
  expect_no_warning(try(.kr_with_seed(1, stop("stopped before a number is drawn")), silent = TRUE))
  expect_no_warning(.kr_with_seed(1, rm(".Random.seed", envir = globalenv())))
})

test_that("text that does not say its encoding is searched, compared and written in the C locale", {
  locale <- Sys.getlocale("LC_CTYPE")
  on.exit(Sys.setlocale("LC_CTYPE", locale), add = TRUE)
  Sys.setlocale("LC_CTYPE", "C")
  # "Gasevic" with its two accents, in the bytes of UTF-8; "caf" and e acute in Latin-1.
  accented <- of_bytes(0x47, 0x61, 0xc5, 0xa1, 0x65, 0x76, 0x69, 0xc4, 0x87)
  latin <- of_bytes(0x63, 0x61, 0x66, 0xe9)
  papers <- data.frame(id = 1:3, title = c(accented, "alpha", latin))
  expect_equal(as.numeric(quiet(data_subset(papers, "gasevic"))$id), 1)
  expect_equal(as.numeric(quiet(data_subset(papers, "cafe"))$id), 3)
  # One pair to decide, its sheet read back with the names of its columns and the letters it was written with.
  named <- data.frame(authors = c(paste0(accented, ", Dragan; Saqr, Mohammed"), "Gasevic, Dragan; Saqr, Mohammed"),
                      year = 2020:2021)
  sheet <- tempfile(fileext = ".csv")
  quiet(author_clean(named, include = "conservative", decisions = sheet))
  pairs <- .kr_read_csv(sheet)
  expect_equal(nrow(pairs), 1L)
  expect_identical(names(pairs)[1:2], c("from", "to"))
  expect_identical(utf8ToInt(pairs$from), utf8ToInt("Gašević, Dragan"))
  expect_identical(pairs$to, "Gasevic, Dragan")
})

test_that("the table of accents turns each letter into its own, and a dash into a dash", {
  expect_identical(nchar(.ds_accented), nchar(.ds_unaccented))
  expect_false(grepl("-", .ds_unaccented, fixed = TRUE))
  expect_identical(.bb_translit("\u00c9ric \u010cech \u017dan \u00e9\u0161\u0107 a-b"), "Eric Cech Zan esc a-b")
  expect_identical(.ds_fold("\u00c9RIC \u2013 \u0160a\u2014b"), "eric - sa-b")
})
