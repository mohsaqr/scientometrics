# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Web of Science: plain text, tab delimited (UTF-8 and UTF-16), Excel, BibTeX and RIS. The fixtures hold the
# same four records (local_testing_and_equivalence/make_format_fixtures.py makes the others from the plain text).

wos_file <- \(name) test_path("fixtures", "formats", name)
read_quietly <- \(...) suppressMessages(data_read(...))
# The main table of a result (a list of data frames).
main_table <- \(result) result[[1L]]

test_that("the plain-text export is read field by field, values as written", {
  papers <- read_quietly(wos_file("wos_plaintext.txt"))
  expect_identical(nrow(papers), 4L)
  expect_identical(papers$id, sprintf("P%05d", 1:4))
  # A title over two lines is one title.
  expect_identical(papers$title[1], paste("Measuring the impact of technological scaffolding interventions on",
                                          "micro-level processes of self-regulated workplace learning"))
  expect_identical(papers$year, c(2016L, 2017L, 2021L, 2022L))
  expect_identical(papers$journal[3], "COMPUTERS & EDUCATION")
  expect_identical(papers$journal_short[1], "Comput. Hum. Behav.")
  expect_identical(papers$journal_j9[2], "INTERNET HIGH EDUC")
  expect_identical(papers$type, c("Article", "Article", "Article", "Proceedings Paper"))
  expect_identical(papers$publication_type, c("J", "J", "J", "C"))
  expect_identical(papers$authors_raw[1], "Siadaty, Melody; Gasevic, Dragan; Hatala, Marek")
  expect_identical(papers$authors_short[1], "Siadaty M; Gasevic D; Hatala M")
  expect_identical(papers$authors[1], "Melody Siadaty; Dragan Gasevic; Marek Hatala")
  # A name with special characters (AF) is written without them; AU is as Web of Science writes it.
  expect_identical(papers$authors[4], "Sanna Jarvela; Wei Zhang")
  expect_identical(papers$authors_raw[4], "Järvelä, Sanna; Zhang, Wei")
  # Keywords wrapped over two lines are one list.
  expect_identical(papers$keywords[1],
                   "Self-regulated learning; Micro-level processes; Learning scaffolding; Learning analytics; Workplace learning")
  expect_identical(papers$keywords_plus[2], "SELF-REGULATED LEARNING; STUDENTS")
  expect_identical(papers$cited_by_count, c(54L, 120L, 25L, 0L))
  expect_identical(papers$cited_by_count_all, c("62", "131", "27", "0"))
  expect_identical(papers$doi, c("10.1016/j.chb.2016.02.025", "10.1016/j.iheduc.2017.02.001", "10.1016/j.compedu.2021.104325", NA))
  expect_identical(papers$volume, c("59", "33", "175", NA))
  expect_identical(papers$page_start, c("469", "74", NA, "11"))
  expect_identical(papers$article_number, c(NA, NA, "104325", NA))
  expect_identical(papers$source_id, c("WOS:000373748800051", "WOS:000398004000008", "WOS:000701234500001",
                                       "WOS:000812345600002"))
  expect_identical(papers$categories[1], "Psychology, Multidisciplinary; Psychology, Experimental")
  expect_identical(papers$research_areas[3], "Computer Science; Education & Educational Research")
  expect_identical(papers$orcids[1], "Gasevic, Dragan/0000-0001-9265-1908; Hatala, Marek/0000-0001-7418-9529")
  expect_identical(papers$researcher_ids[1], "Gasevic, Dragan/A-1234-2010")
  expect_identical(papers$funding_details[3], "Academy of Finland [350560]")
  expect_identical(papers$emails[3], "mohammed.saqr@uef.fi; sonsoles.lopez@upm.es")
  expect_identical(papers$affiliations[1], "Simon Fraser University; University of Edinburgh; University of Edinburgh")
  expect_identical(papers$conference_location[4], "Hiroshima, JAPAN")
  expect_identical(papers$database, rep("Web of Science", 4))
  expect_identical(papers$file, rep("wos_plaintext.txt", 4))
  # The record with nothing in CR, DI, DE has NA there.
  expect_true(all(is.na(c(papers$references[4], papers$doi[4], papers$keywords[4]))))
  expect_false(any(vapply(papers, is.list, logical(1))))
})

test_that("C1 gives the addresses and which author is at which, RP the reprint addresses", {
  papers <- read_quietly(wos_file("wos_plaintext.txt"))
  # Hand-read: each address once, without the authors in brackets and the final full stop.
  expect_identical(papers$addresses[3], "Univ Eastern Finland, Sch Comp, Joensuu, Finland; Univ Politecn Madrid, Madrid, Spain")
  # An author at two addresses has both; two authors at one address each have it; in the order of the authors.
  expect_identical(papers$authors_with_addresses[1], paste(
    "Siadaty M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada;",
    "Gasevic D, Univ Edinburgh, Moray House Sch Educ, Edinburgh EH8 8AQ, Midlothian, Scotland;",
    "Gasevic D, Univ Edinburgh, Sch Informat, Edinburgh EH8 9LE, Midlothian, Scotland;",
    "Hatala M, Simon Fraser Univ, Sch Interact Arts & Technol, Surrey, BC V3T 0A3, Canada"))
  # A bracketed name with special characters is found through AF and written as AU writes it.
  expect_match(papers$authors_with_addresses[4], "^Jarvela S, Univ Oulu")
  expect_identical(papers$addresses_raw[2], paste(
    "[Jovanovic, Jelena] Univ Belgrade, Fac Org Sci, Belgrade, Serbia.;",
    "[Gasevic, Dragan] Univ Edinburgh, Sch Informat, Edinburgh, Midlothian, Scotland.;",
    "[Dawson, Shane; Pardo, Abelardo] Univ South Australia, Adelaide, SA, Australia.;",
    "[Mirriahi, Negin] Stanford Univ, Grad Sch Educ, Stanford, CA 94305 USA."))
  # Two corresponding authors on one line are two entries; the final full stops go.
  expect_identical(papers$correspondence[3], paste(
    "Saqr, M (corresponding author), Univ Eastern Finland, Sch Comp, Joensuu, Finland;",
    "Lopez-Pernas, S (corresponding author), Univ Politecn Madrid, Madrid, Spain"))
  expect_true(is.na(papers$correspondence[4]))
})

test_that("references are one per line, kept as written; a \";\" inside one is written \",\"", {
  papers <- read_quietly(wos_file("wos_plaintext.txt"))
  long <- data_long(papers, field = "references")
  expect_identical(as.vector(table(factor(long$id, levels = papers$id))), c(3L, 3L, 7L, 0L))
  expect_identical(long$reference[long$id == "P00002"][1],
                   "Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469, DOI 10.1016/j.chb.2016.02.025")
  # The DOI of the old Wiley form keeps its place in one reference, its ";" written "%3B" so that the DOI is whole.
  expect_true(any(long$reference == paste("Ainley M, 1997, J AM SOC INFORM SCI, V48, P693,",
                                          "DOI 10.1002/(SICI)1097-4571(199708)48:8<693::AID-ASI4>3.0.CO%3B2-O")))
  expect_message(data_read(wos_file("wos_plaintext.txt")), "1 references held \";\"")
})

test_that("every Web of Science format gives the same records", {
  skip_on_cran()
  plain <- read_quietly(wos_file("wos_plaintext.txt"))
  formats <- c("wos_tab_utf8.txt", "wos_tab_utf16.txt", "wos_excel.xlsx", "wos_bibtex.bib")
  if (!requireNamespace("readxl", quietly = TRUE)) formats <- setdiff(formats, "wos_excel.xlsx")
  same <- c("title", "year", "journal", "type", "authors", "authors_raw", "keywords", "keywords_plus", "addresses",
            "references", "cited_by_count", "doi", "volume", "page_start", "source_id", "orcids", "categories")
  invisible(lapply(formats, \(name) {
    other <- read_quietly(wos_file(name))
    expect_identical(nrow(other), 4L, info = name)
    lapply(same, \(column) expect_identical(other[[column]], plain[[column]], info = paste(name, column)))
  }))
  # The tab-delimited file and the Excel file hold every field the plain text holds, and C1 the same way.
  tab <- read_quietly(wos_file("wos_tab_utf8.txt"))
  expect_identical(tab$authors_with_addresses, plain$authors_with_addresses)
  expect_identical(tab$correspondence, plain$correspondence)
  expect_identical(tab$authors_short, plain$authors_short)
})

test_that("the BibTeX export: authors at addresses from Affiliation, the reprint address apart", {
  bib <- read_quietly(wos_file("wos_bibtex.bib"))
  plain <- read_quietly(wos_file("wos_plaintext.txt"))
  expect_identical(bib$correspondence[3], paste(
    "Saqr, M (Corresponding Author), Univ Eastern Finland, Sch Comp, Joensuu, Finland;",
    "Lopez-Pernas, S (Corresponding Author), Univ Politecn Madrid, Madrid, Spain"))
  expect_identical(bib$addresses, plain$addresses)
  # Each author at each address; the BibTeX file orders them by address.
  pairs <- \(x) sort(trimws(unlist(strsplit(x, ";", fixed = TRUE))))
  expect_identical(pairs(bib$authors_with_addresses[1]), pairs(plain$authors_with_addresses[1]))
  expect_identical(bib$pages[1], "469-482")
  expect_identical(bib$entry_type, c("article", "article", "article", "inproceedings"))
})

test_that("the RIS export: the fields RIS holds, the same values", {
  ris <- read_quietly(wos_file("wos_ris.ris"))
  plain <- read_quietly(wos_file("wos_plaintext.txt"))
  expect_identical(ris$title, plain$title)
  expect_identical(ris$year, plain$year)
  expect_identical(ris$doi, plain$doi)
  expect_identical(ris$source_id, plain$source_id)
  expect_identical(ris$authors_short, plain$authors_short)
  expect_identical(ris$journal, plain$journal)
  expect_identical(ris$publication_date[1], "JUN")
  expect_identical(ris$issn[1], "0747-5632; 1873-7692")
  expect_identical(ris$database, rep("Web of Science", 4))
})

test_that("countries are read from Web of Science addresses, a US address by its last word", {
  papers <- read_quietly(wos_file("wos_plaintext.txt"))
  located <- suppressMessages(country_extract(papers))
  # One entry per author, in the order of the authors (hand-read from C1).
  expect_identical(located$country[2], "Serbia; United Kingdom; Australia; Australia; United States")
  expect_identical(located$country[1], "Canada; United Kingdom; Canada")
  expect_identical(located$country[4], "Finland; China")
  expect_identical(located$corresponding_country[1:3], c("United Kingdom", "Serbia", "Spain"))
  expect_identical(.sc_last_part(c("Stanford Univ, Stanford, CA 94305 USA.", "Univ X, Boston, MA 02115-6110 USA",
                                   "Univ Y, Lund, Sweden.")), c("USA", "USA", "Sweden"))
})

test_that("downstream verbs run on Web of Science data", {
  skip_if_not_installed("bibnets")
  papers <- read_quietly(wos_file("wos_plaintext.txt"))
  authors <- suppressMessages(.frequencies(papers, what = "authors"))$frequencies
  # Dragan Gasevic is an author of two of the four papers.
  expect_identical(authors$papers[authors$name == "Dragan Gasevic"], 2L)
  cited <- suppressMessages(reference_extract(papers))$references
  # 13 references, 13 works in their papers. Two references of paper 3 (Jovanovic J, 2017, INTERNET HIGH EDUC,
  # V33, P74 and V34, P74) share first author, year and page but name two volumes: the
  # work key adds the volume when one key holds two volumes, so they are two works. Every one has its year (Web of Science writes it after the first author).
  expect_identical(nrow(cited), 13L)
  expect_false(anyNA(cited$cited_year))
  age <- suppressMessages(reference_age(papers))$ages
  # Hand count from the fixture's CR: 2016 three works, 2017 three, 2021 seven (the 2022 paper has none).
  expect_equal(age$references, c(3, 3, 7))
  expect_gt(nrow(main_table(suppressMessages(reference_years(papers)))), 0L)
  expect_gt(nrow(main_table(suppressMessages(reference_turnover(papers)))), 0L)
  expect_gt(nrow(main_table(suppressMessages(reference_survival(papers)))), 0L)
  expect_gt(nrow(main_table(suppressMessages(reference_trajectories(papers, min_citations = 1)))), 0L)
  expect_gt(nrow(main_table(suppressMessages(reference_periods(papers, width = 2)))), 0L)
  expect_gt(nrow(main_table(suppressMessages(reference_ranking(papers, field = "source")))), 0L)
  local <- main_table(suppressMessages(citation_local(papers)))
  # The 2016 paper is cited by the 2017 paper (by DOI) and by the 2021 paper (no DOI: author, year, source, volume, page).
  expect_identical(local$lcs, c(2L, 1L, 0L, 0L))
  expect_gt(nrow(main_table(suppressMessages(citation_historiograph(papers, outside = FALSE)))), 0L)
  expect_identical(nrow(main_table(suppressMessages(citation_disruption(papers)))), 4L)
})

test_that("a Web of Science file without a record is refused by class", {
  empty <- tempfile(fileext = ".txt")
  writeLines(c("FN Clarivate Analytics Web of Science", "VR 1.0", "EF"), empty)
  expect_error(data_read(empty), class = "scientometrics_bad_input")
  expect_error(data_read(empty, format = "wos_tab"), class = "scientometrics_bad_input")
})

test_that("real Web of Science exports are read, when their folder is given", {
  skip_on_cran()
  skip_if_not(nzchar(Sys.getenv("SCIENTOMETRICS_EXPORTS")), "no folder of real exports is given")
  folder <- file.path(Sys.getenv("SCIENTOMETRICS_EXPORTS"), "WoS")
  skip_if_not(length(list.files(folder, pattern = "\\.(txt|xlsx?|bib)$")) > 0L, "no real Web of Science exports here")
  skip_if_not_installed("readxl")
  papers <- read_quietly(folder)
  expect_gt(nrow(papers), 1000L)
  expect_false(anyNA(papers$title))
  expect_true(all(grepl("^WOS:", papers$source_id)))
  expect_gt(mean(!is.na(papers$authors_with_addresses)), 0.9)
})
