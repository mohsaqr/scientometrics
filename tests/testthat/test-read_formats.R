# read_data() on every export of every database: detection, the fields read, the same records across the
# formats of one database, the verbs that follow, parity with bibliometrix, and the errors.

fixture <- \(name) test_path("fixtures", "formats", name)
read_quietly <- \(...) suppressMessages(read_data(...))
main_table <- \(result) result[[1L]]
fixtures <- c(cochrane.txt = "cochrane", crossref.json = "crossref_json", dimensions_full.csv = "dimensions_csv",
              dimensions_full.xlsx = "dimensions_excel", dimensions_mapping.csv = "dimensions_csv",
              eric.nbib = "pubmed_medline", generic.bib = "bibtex", generic.ris = "ris", lens.bib = "lens_bibtex",
              lens.csv = "lens_csv", lens.ris = "lens_ris", openalex.csv = "openalex_csv",
              openalex_api.json = "openalex_json", pubmed.nbib = "pubmed_medline", pubmed.xml = "pubmed_xml",
              scopus_bibtex.bib = "scopus_bibtex", scopus_csv.csv = "scopus_csv", scopus_ris.ris = "scopus_ris",
              wos_bibtex.bib = "wos_bibtex", wos_excel.xlsx = "wos_excel", wos_plaintext.txt = "wos_plaintext",
              wos_ris.ris = "wos_ris", wos_tab_utf16.txt = "wos_tab", wos_tab_utf8.txt = "wos_tab")

# The three papers several databases hold, in their order in the fixtures.
titles <- c("Measuring the impact of technological scaffolding interventions on micro-level processes of self-regulated workplace learning",
            "Learning analytics to unveil learning strategies in a flipped classroom",
            "The longitudinal trajectories of online engagement over a full program")
dois <- c("10.1016/j.chb.2016.02.025", "10.1016/j.iheduc.2017.02.001", "10.1016/j.compedu.2021.104325")

# ---- detection ------------------------------------------------------------------------

test_that("every fixture is told apart by its first lines", {
  skip_if_not_installed("readxl")
  detected <- vapply(names(fixtures), \(name) .rd_detect(fixture(name)), character(1))
  expect_identical(detected, fixtures)
  expect_setequal(list.files(test_path("fixtures", "formats")), names(fixtures))
})

test_that("read_formats() lists every format read_data() takes", {
  formats <- read_formats()
  expect_s3_class(formats, "data.frame")
  expect_identical(names(formats), c("format", "database", "export", "references"))
  expect_false(anyDuplicated(formats$format) > 0L)
  expect_true(all(fixtures %in% formats$format))
  # Every format has a reader: a format the dispatch does not know is refused by its own message.
  expect_error(.rd_read(fixture("generic.ris"), "no_such_format"), class = "scientometrics_bad_input")
})

test_that("a folder of several databases is read whole; what is no export is passed over and named", {
  skip_if_not_installed("readxl")
  folder <- tempfile("exports")
  dir.create(folder)
  file.copy(fixture(c("wos_plaintext.txt", "scopus_csv.csv", "lens.csv", "pubmed.nbib")), folder)
  writeLines("notes about the search", file.path(folder, "README.txt"))
  writeBin(as.raw(c(0x50, 0x4b, 0x03, 0x04)), file.path(folder, "export.zip"))
  expect_message(papers <- read_data(folder), "2 files in the folder are no export read here and are passed over: README.txt, export.zip")
  expect_identical(nrow(papers), 4L + 3L + 3L + 2L)
  expect_identical(papers$id, sprintf("P%05d", seq_len(12L)))
  expect_setequal(unique(papers$database), c("Web of Science", "Scopus", "Lens", "PubMed"))
  # A field one file lacks is NA for its records.
  expect_true(all(is.na(papers$journal_j9[papers$database == "Lens"])))
})

test_that("errors are raised by class", {
  junk <- tempfile(fileext = ".txt")
  writeLines("nothing bibliographic here", junk)
  expect_error(read_data(junk), class = "scientometrics_bad_input")
  expect_error(read_data(fixture("generic.ris"), format = "endnote"), class = "scientometrics_bad_input")
  expect_error(read_data(tempfile()), class = "scientometrics_bad_input")
  expect_error(read_data(NA_character_), class = "scientometrics_bad_input")
  empty <- tempfile(fileext = ".ris")
  writeLines("", empty)
  expect_error(read_data(empty, format = "ris"), class = "scientometrics_bad_input")
  expect_error(read_data(empty, format = "bibtex"), class = "scientometrics_bad_input")
  expect_error(read_data(empty, format = "pubmed_medline"), class = "scientometrics_bad_input")
  expect_error(read_data(empty, format = "cochrane"), class = "scientometrics_bad_input")
  folder <- tempfile("nothing")
  dir.create(folder)
  writeLines("a note", file.path(folder, "note.txt"))
  expect_error(suppressMessages(read_data(folder)), class = "scientometrics_bad_input")
})

test_that("the names bibnets gives formats are read as the formats of those names", {
  expect_identical(read_quietly(fixture("wos_plaintext.txt"), format = "wos")$source_id,
                   read_quietly(fixture("wos_plaintext.txt"))$source_id)
  expect_identical(nrow(read_quietly(fixture("lens.csv"), format = "lens")), 3L)
})

# ---- Scopus ---------------------------------------------------------------------------

test_that("Scopus CSV, BibTeX and RIS give the same records", {
  csv <- read_quietly(fixture("scopus_csv.csv"))
  bib <- read_quietly(fixture("scopus_bibtex.bib"))
  ris <- read_quietly(fixture("scopus_ris.ris"))
  invisible(lapply(list(csv, bib, ris), \(papers) {
    expect_identical(papers$title, titles)
    expect_identical(papers$year, c(2016L, 2017L, 2021L))
    expect_identical(papers$doi, dois)
    expect_identical(papers$cited_by_count, c(58L, 210L, 31L))
    expect_identical(papers$journal, c("Computers in Human Behavior", "Internet and Higher Education", "Computers and Education"))
  }))
  # The references, the correspondence address and the keywords are the same in the three.
  expect_identical(ris$references, csv$references)
  expect_identical(bib$references, csv$references)
  expect_identical(ris$correspondence, csv$correspondence)
  expect_identical(ris$keywords, csv$keywords)
  expect_identical(ris$addresses, csv$addresses)
  # RIS: the names with initials as Scopus writes them, without the comma.
  expect_identical(ris$authors_short[3], "Saqr M.; López-Pernas S.")
  expect_identical(ris$funding_details[3], "Academy of Finland, (350560)")
  expect_identical(ris$export_date[1], "15 April 2026")
  expect_identical(ris$database, rep("Scopus", 3))
})

# ---- Dimensions -----------------------------------------------------------------------

test_that("Dimensions: the bibliometric mapping CSV and the full export, CSV and Excel", {
  skip_if_not_installed("readxl")
  mapping <- read_quietly(fixture("dimensions_mapping.csv"))
  full <- read_quietly(fixture("dimensions_full.csv"))
  excel <- read_quietly(fixture("dimensions_full.xlsx"))
  expect_identical(nrow(mapping), 4L)
  expect_identical(mapping$title[1:3], titles)
  expect_identical(mapping$doi, c(dois, NA))
  expect_identical(mapping$source_id, sprintf("pub.100%d", 1:4))
  expect_identical(mapping$authors[3], "Mohammed Saqr; Sonsoles Lopez-Pernas")
  expect_identical(mapping$cited_by_count, c(61L, 230L, 35L, 0L))
  expect_identical(mapping$pages[1], "469-482")
  expect_identical(mapping$page_start[1:3], c("469", "74", "104325"))
  expect_identical(mapping$country[2], "Serbia; United Kingdom; Australia; United States")
  # The references in the Web of Science form, hand-written from the fixture: the first author only, as Web of
  # Science writes it; a reference with no author opens with its year; the ";" in a source name is a ",".
  expect_identical(mapping$references[2], paste(
    "Siadaty M, 2016, Computers in Human Behavior, V59, P469, DOI 10.1016/j.chb.2016.02.025;",
    "2011, Journal of Statistical Software Special Issue, V40, P1, DOI 10.18637/jss.v040.i04"))
  expect_match(mapping$references_raw[2], "^\\[Siadaty, Melody; Gašević, Dragan; Hatala, Marek\\]\\|")
  expect_true(is.na(mapping$references[4]))
  # The full export, as CSV and as Excel, gives the same records; it states who is at which address.
  invisible(lapply(c("title", "year", "doi", "authors", "references", "authors_with_addresses", "addresses"), \(column) {
    expect_identical(excel[[column]], full[[column]], info = column)
  }))
  expect_identical(full$authors_with_addresses[1], paste(
    "Siadaty M, Simon Fraser University, Surrey, BC, Canada;",
    "Gašević D, Moray House School of Education, University of Edinburgh, Edinburgh, United Kingdom;",
    "Gašević D, School of Informatics (ILCC), University of Edinburgh, Edinburgh, United Kingdom;",
    "Hatala M, Simon Fraser University, Surrey, BC, Canada"))
  located <- suppressMessages(extract_countries(full))
  expect_identical(located$country[1], "Canada; United Kingdom; Canada")
  expect_identical(full$type[1], "Article")
})

# ---- Lens -----------------------------------------------------------------------------

test_that("Lens CSV, RIS and BibTeX give the same records; the CSV's references are Lens IDs", {
  csv <- read_quietly(fixture("lens.csv"))
  ris <- read_quietly(fixture("lens.ris"))
  bib <- read_quietly(fixture("lens.bib"))
  invisible(lapply(list(csv, ris, bib), \(papers) {
    expect_identical(papers$title, titles)
    expect_identical(papers$year, c(2016L, 2017L, 2021L))
    expect_identical(papers$doi, dois)
    expect_identical(papers$source_id, c("010-111-222-333-001", "020-222-333-444-002", "030-333-444-555-003"))
    expect_identical(papers$authors[2], "Jelena Jovanovic; Dragan Gasevic; Shane Dawson; Abelardo Pardo; Negin Mirriahi")
    expect_identical(papers$database, rep("Lens", 3))
  }))
  expect_identical(csv$references[3], "010-111-222-333-001; 020-222-333-444-002; 090-999-888-777-009")
  expect_identical(csv$cited_by_count, c(60L, 220L, 33L))
  expect_identical(csv$journal, ris$journal)
  expect_identical(bib$journal[3], "Computers & Education")
  expect_identical(ris$authors_short[3], "Saqr M; López-Pernas S")
  # The Lens IDs are matched to the papers they are.
  links <- suppressMessages(match_references(csv))$matches
  expect_identical(paste(links$citing, links$cited), c("P00002 P00001", "P00003 P00001", "P00003 P00002"))
})

# ---- OpenAlex -------------------------------------------------------------------------

test_that("OpenAlex: the web CSV and a page of the API", {
  skip_if_not_installed("jsonlite")
  csv <- read_quietly(fixture("openalex.csv"))
  api <- read_quietly(fixture("openalex_api.json"))
  invisible(lapply(list(csv, api), \(papers) {
    expect_identical(papers$title, titles)
    expect_identical(papers$year, c(2016L, 2017L, 2021L))
    expect_identical(papers$doi, dois)
    expect_identical(papers$cited_by_count, c(66L, 240L, 40L))
    expect_identical(papers$source_id, c("https://openalex.org/W2290000001", "https://openalex.org/W2590000002",
                                         "https://openalex.org/W3190000003"))
  }))
  # The CSV writes several values with "|": one place per author, an empty place where an author has none.
  expect_identical(csv$orcids[1], "; https://orcid.org/0000-0001-9265-1908; https://orcid.org/0000-0001-7418-9529")
  expect_identical(csv$country[1], "CA; GB; CA")
  expect_identical(csv$authors_raw[3], "Mohammed Saqr; Sonsoles López-Pernas")
  # The API: the countries of each author, the references as OpenAlex IDs, the abstract written out again.
  expect_identical(api$country[1], "CA; GB | AU; CA")
  expect_identical(api$references[2], "W2290000001; W1500000011")
  expect_identical(api$abstract[1], "This paper reports on the findings.")
  expect_identical(api$volume, c("59", "33", "175"))
  expect_identical(api$addresses[3], "University of Eastern Finland, Joensuu, Finland; Universidad Politécnica de Madrid, Madrid, Spain")
  links <- suppressMessages(match_references(api))$matches
  expect_identical(paste(links$citing, links$cited), c("P00002 P00001", "P00003 P00001", "P00003 P00002"))
})

# ---- Crossref -------------------------------------------------------------------------

test_that("Crossref: the works of the API, references written in the Web of Science form", {
  skip_if_not_installed("jsonlite")
  papers <- read_quietly(fixture("crossref.json"))
  expect_identical(papers$title, titles[2:3])
  expect_identical(papers$year, c(2017L, 2021L))
  expect_identical(papers$doi, dois[2:3])
  expect_identical(papers$cited_by_count, c(250L, 41L))
  expect_identical(papers$authors[1], "Jelena Jovanovic; Dragan Gasevic")
  expect_identical(papers$page_start, c("74", "104325"))
  expect_identical(papers$abstract[1], "This study examined learning strategies in a flipped classroom.")
  expect_identical(papers$authors_with_addresses[1], "Jovanović J, University of Belgrade, Serbia; Gašević D, University of Edinburgh, UK")
  expect_identical(papers$references[1], paste(
    "Siadaty, 2016, Computers in Human Behavior, V59, P469, DOI 10.1016/j.chb.2016.02.025;",
    "Winne, P. H., & Hadwin, A. F. (1998). Studying as self-regulated learning. In Metacognition in educational",
    "theory and practice (pp. 277-304). Erlbaum.; DOI 10.18637/jss.v040.i04"))
  # A reference without a DOI is matched by author, year, source and page, the source abbreviated.
  links <- suppressMessages(match_references(papers))$matches
  expect_identical(links$reference, "Jovanović, 2017, Internet High. Educ., V33, P74")
  expect_identical(links$rule, "title")
})

# ---- PubMed, ERIC, Cochrane -------------------------------------------------------------

test_that("PubMed: the MEDLINE format and XML give the same records; authors at their addresses", {
  skip_if_not_installed("xml2")
  medline <- read_quietly(fixture("pubmed.nbib"))
  xml <- read_quietly(fixture("pubmed.xml"))
  invisible(lapply(list(medline, xml), \(papers) {
    expect_identical(papers$pmid, c("31542275", "30446446"))
    expect_identical(papers$year, c(2019L, 2019L))
    expect_identical(papers$doi, c("10.1016/j.jvir.2019.05.032", "10.1016/j.urolonc.2018.09.017"))
    expect_identical(papers$journal, c("Journal of vascular and interventional radiology : JVIR", "Urologic oncology"))
    expect_identical(papers$volume, c("30", "37"))
    expect_identical(papers$keywords[1], "balloon guide catheter; thrombectomy")
    expect_identical(papers$database, rep("PubMed", 2))
  }))
  expect_identical(medline$title[1], "Balloon Guide Catheter in Endovascular Treatment for Acute Ischemic Stroke: Results from the MR CLEAN Registry.")
  expect_identical(medline$authors[1], "Robert-Jan B Goldhoorn; Nele Duijsters; Jurgen Muller")
  expect_identical(medline$authors_short[1], "Goldhoorn RB; Duijsters N; Müller J")
  # The AD lines after an author are that author's; the e-mail address goes.
  expect_identical(medline$authors_with_addresses[1], paste(
    "Goldhoorn RB, Department of Neurology, Maastricht University Medical Center, Maastricht, The Netherlands;",
    "Duijsters N, Department of Neurology, Maastricht University Medical Center, Maastricht, The Netherlands;",
    "Müller J, Department of Radiology, Erasmus University Medical Center, Rotterdam, The Netherlands;",
    "Müller J, Department of Radiology, Charité, Berlin, Germany"))
  expect_identical(medline$keywords_plus[1], "Aged; Brain Ischemia; Humans; Stroke")
  expect_identical(medline$mesh_terms[1], "Aged; *Brain Ischemia/diagnostic imaging/therapy; Humans; Stroke/*therapy")
  # A text keeps its ";".
  expect_match(medline$abstract[1], "balloon guide catheter (BGC); in clinical practice", fixed = TRUE)
  located <- suppressMessages(extract_countries(medline))
  expect_identical(located$country[1], "The Netherlands; The Netherlands; The Netherlands | Germany")
  # XML: the abstract with its labels, the references with the PubMed IDs they state.
  expect_identical(xml$abstract[1], "PURPOSE: To compare outcomes after endovascular treatment. CONCLUSIONS: No positive effect on long-term outcome.")
  expect_identical(xml$authors_raw[1], "Goldhoorn, Robert-Jan B; Müller, Jürgen; MR CLEAN Registry Investigators")
  cited <- to_long(xml, what = "references")
  expect_identical(nrow(cited), 2L)
  parsed <- .rf_parse(cited$reference)
  expect_identical(parsed$year, c(2019L, 2015L))
  expect_identical(parsed$page, c("818", "11"))
  links <- suppressMessages(match_references(xml))$matches
  expect_identical(paste(links$citing, links$cited, links$rule), "P00001 P00002 doi")
})

test_that("ERIC's export in the MEDLINE format", {
  papers <- read_quietly(fixture("eric.nbib"))
  expect_identical(papers$source_id, c("EJ1360016", "ED620000"))
  expect_identical(papers$database, c("ERIC", "ERIC"))
  expect_identical(papers$year, c(2022L, 2021L))
  expect_identical(papers$doi, c("10.1108/ILS-08-2020-0182", NA))
  expect_identical(papers$authors[1], "Edwin Chng; Mohamed Raouf Seyam; Bertrand Schneider")
  expect_identical(papers$keywords[2], "Learning Analytics; Decision Making")
  expect_identical(papers$type[1], "Journal Articles; Reports - Research")
})

test_that("Cochrane CENTRAL: records after the search header, keywords without their notes", {
  papers <- read_quietly(fixture("cochrane.txt"))
  expect_identical(papers$source_id, c("CN-02012345", "CN-01998877"))
  expect_identical(papers$year, c(2023L, 2019L))
  expect_identical(papers$doi, c("10.1016/j.compedu.2022.104720", NA))
  expect_identical(papers$pmid, c("36700000", NA))
  expect_identical(papers$keywords[1], "Adult; Female; Humans; Learning; Students")
  expect_identical(papers$keywords_raw[1], "Adult; Female; Humans [checkword]; Learning; Students")
  expect_identical(papers$type[1], "Journal Article; Randomized Controlled Trial")
  expect_identical(papers$abstract[1], "Background: Feedback dashboards are used widely. Methods: A randomized trial; 300 students.")
  expect_identical(papers$authors_raw[1], "Saqr M; López-Pernas S")
  expect_identical(papers$database, rep("Cochrane Library", 2))
})

# ---- any other RIS and BibTeX --------------------------------------------------------

test_that("a RIS and a BibTeX file of a reference manager", {
  ris <- read_quietly(fixture("generic.ris"))
  bib <- read_quietly(fixture("generic.bib"))
  expect_identical(ris$title, c(titles[3], "Sequence analysis in R"))
  expect_identical(bib$title, ris$title)
  expect_identical(ris$year, c(2021L, 2011L))
  expect_identical(bib$year, c(2021L, 2011L))
  # A date as the year: kept as written beside it.
  expect_identical(ris$year_raw[1], "2021/12/01/")
  expect_identical(ris$doi[1], "10.1016/j.compedu.2021.104325")
  expect_identical(bib$doi[1], "10.1016/j.compedu.2021.104325")
  # A field over two lines is one value.
  expect_identical(ris$abstract[1], "We studied the full program of four years.")
  # LaTeX accents and escaped signs become the letters and signs.
  expect_identical(bib$authors_raw[1], "Saqr, Mohammed; López-Pernas, Sonsoles")
  expect_identical(bib$journal[1], "Computers & Education")
  expect_identical(bib$source_id, c("saqr2021", "gabadinho2011"))
  expect_identical(bib$entry_type, c("article", "book"))
  expect_identical(ris$entry_type, c("JOUR", "BOOK"))
})

test_that("LaTeX in a BibTeX value is written as text", {
  expect_identical(.bib_clean(c("{\\'a}{\\\"o}\\v{s}\\c{c}", "{Learning {\\&} Instruction}", "\\o{} and {\\ss}", "{{Title}}")),
                   c("áöšç", "Learning & Instruction", "ø and ß", "Title"))
})

# ---- the same papers across databases ----------------------------------------------------

test_that("one paper is the same paper in every database that holds it", {
  skip_if_not_installed("readxl")
  skip_if_not_installed("jsonlite")
  files <- c("wos_plaintext.txt", "wos_excel.xlsx", "scopus_csv.csv", "scopus_ris.ris", "dimensions_mapping.csv",
             "lens.csv", "openalex.csv", "openalex_api.json")
  invisible(lapply(files, \(name) {
    papers <- read_quietly(fixture(name))
    expect_identical(toupper(papers$title[1:3]), toupper(titles), info = name)
    expect_identical(papers$doi[1:3], dois, info = name)
    expect_identical(papers$year[1:3], c(2016L, 2017L, 2021L), info = name)
    expect_identical(lengths(strsplit(papers$authors[1:3], ";", fixed = TRUE)), c(3L, 5L, 2L), info = name)
  }))
})

# ---- downstream verbs ---------------------------------------------------------------------

test_that("the verbs run on each format that holds references, and find the citations among the papers", {
  skip_if_not_installed("readxl")
  skip_if_not_installed("jsonlite")
  skip_if_not_installed("xml2")
  # The citations among the papers of each fixture, hand-read from the files.
  expected <- list(scopus_csv.csv = c("P00002 P00001", "P00003 P00001", "P00003 P00002"),
                   scopus_ris.ris = c("P00002 P00001", "P00003 P00001", "P00003 P00002"),
                   scopus_bibtex.bib = c("P00002 P00001", "P00003 P00001", "P00003 P00002"),
                   wos_bibtex.bib = c("P00002 P00001", "P00003 P00001", "P00003 P00002"),
                   wos_tab_utf8.txt = c("P00002 P00001", "P00003 P00001", "P00003 P00002"),
                   dimensions_full.xlsx = c("P00002 P00001", "P00003 P00001", "P00003 P00002"),
                   dimensions_mapping.csv = c("P00002 P00001", "P00003 P00001", "P00003 P00002"),
                   crossref.json = "P00002 P00001", pubmed.xml = "P00001 P00002")
  invisible(lapply(names(expected), \(name) {
    papers <- read_quietly(fixture(name))
    links <- suppressMessages(match_references(papers))$matches
    expect_identical(paste(links$citing, links$cited), expected[[name]], info = name)
    cited <- suppressMessages(reference_table(papers))$references
    # Every reference has its year but one of Crossref, which states a DOI alone.
    expect_identical(sum(is.na(cited$cited_year)), if (name == "crossref.json") 1L else 0L, info = name)
    expect_gt(nrow(main_table(suppressMessages(reference_age(papers)))), 0L)
    expect_gt(nrow(main_table(suppressMessages(reference_years(papers)))), 0L)
    expect_gt(nrow(main_table(suppressMessages(cited_references(papers)))), 0L)
    expect_gt(nrow(main_table(suppressMessages(cited_references(papers, field = "source")))), 0L)
    expect_gt(nrow(main_table(suppressMessages(frequencies(papers, what = "authors")))), 0L)
    expect_identical(nrow(main_table(suppressMessages(local_citations_of(papers)))), nrow(papers))
  }))
})

test_that("references given as identifiers hold no year: the year verbs say so, matching still works", {
  skip_if_not_installed("jsonlite")
  papers <- read_quietly(fixture("openalex_api.json"))
  expect_error(suppressMessages(reference_years(papers)), class = "scientometrics_bad_input")
  expect_identical(nrow(suppressMessages(match_references(papers))$matches), 3L)
})

# ---- parity with bibliometrix -----------------------------------------------------------

test_that("the fields bibliometrix::convert2df() also reads agree", {
  skip_on_cran()
  skip_if_not_installed("bibliometrix")
  fold <- \(x) toupper(trimws(gsub("[[:space:]]+", " ", gsub("[[:punct:]]", " ", .bb_plain_names(as.character(x))))))
  count <- \(x) ifelse(is.na(x) | x %in% c("", "NA", "none"), 0L, lengths(strsplit(as.character(x), ";", fixed = TRUE)))
  theirs_of <- \(name, dbsource, format) {
    utils::capture.output(m <- suppressWarnings(suppressMessages(
      bibliometrix::convert2df(fixture(name), dbsource = dbsource, format = format))))
    m
  }
  cases <- list(list("wos_plaintext.txt", "wos", "plaintext"), list("scopus_csv.csv", "scopus", "csv"),
                list("scopus_bibtex.bib", "scopus", "bibtex"), list("lens.csv", "lens", "csv"),
                list("openalex.csv", "openalex", "csv"), list("pubmed.nbib", "pubmed", "pubmed"))
  invisible(lapply(cases, \(case) {
    ours <- read_quietly(fixture(case[[1L]]))
    theirs <- theirs_of(case[[1L]], case[[2L]], case[[3L]])
    at <- match(fold(ours$title), fold(theirs$TI))
    expect_false(anyNA(at), info = case[[1L]])
    expect_identical(ours$year, as.integer(theirs$PY[at]), info = case[[1L]])
    expect_identical(fold(ours$journal), fold(theirs$SO[at]), info = case[[1L]])
    expect_identical(count(ours$authors), count(theirs$AU[at]), info = case[[1L]])
  }))
  # Where they differ, bibliometrix is wrong: it cuts a reference at the ";" of an old Wiley DOI (one reference
  # more), and reads the PII as the DOI of a PubMed record.
  wos <- read_quietly(fixture("wos_plaintext.txt"))
  theirs <- theirs_of("wos_plaintext.txt", "wos", "plaintext")
  at <- match(fold(wos$title), fold(theirs$TI))
  expect_identical(count(theirs$CR[at]) - count(wos$references), c(0L, 0L, 1L, 0L))
})

# ---- real exports, when they are on this machine -----------------------------------------

test_that("real exports of Dimensions, OpenAlex, ERIC and Scopus are read", {
  base <- file.path(Sys.getenv("HOME"), "Github", "bibnets", "LA_bibliometric_data")
  skip_if_not(dir.exists(base), "no real exports here")
  dimensions <- read_quietly(file.path(base, "Dimensions", "Dimensions-Publication-2026-04-15_13-08-55.csv"))
  expect_gt(nrow(dimensions), 1000L)
  cited <- suppressMessages(reference_table(dimensions))$references
  expect_gt(mean(!is.na(cited$cited_year)), 0.99)
  # Matched by DOI only: a reference whose DOI differs from the paper's is not matched by its source.
  matching <- suppressMessages(match_references(dimensions))$matching
  expect_gt(matching$references[matching$rule == "doi"], 1000L)
  openalex <- read_quietly(list.files(file.path(base, "OpenAlex"), full.names = TRUE)[1])
  expect_gt(nrow(openalex), 10000L)
  eric <- read_quietly(file.path(base, "ERIC"))
  expect_true(all(eric$database == "ERIC"))
  expect_gt(mean(!is.na(eric$year)), 0.99)
})

test_that("real Scopus CSV exports are read", {
  folder <- file.path(Sys.getenv("HOME"), "Documents", "Mapping", "mapdata")
  skip_if_not(dir.exists(folder), "no real Scopus exports here")
  file <- list.files(folder, pattern = "\\.csv$", full.names = TRUE)[1]
  papers <- read_quietly(file)
  expect_gt(nrow(papers), 100L)
  expect_true(all(papers$database == "Scopus"))
  expect_false(anyNA(papers$year))
})

test_that("a citation count or a year that is not a number is missing, counted and kept as written", {
  file <- tempfile(fileext = ".csv")
  writeLines(c("Lens ID,Title,Publication Year,Citing Works Count", "1,A,2020,12", "2,B,in press,n/a"), file)
  expect_message(papers <- read_data(file), "1 years not a number, kept in year_raw; 1 citation counts not a whole number")
  expect_identical(papers$cited_by_count, c(12L, NA))
  expect_identical(papers$cited_by_count_raw, c("12", "n/a"))
  expect_identical(papers$year, c(2020L, NA))
  expect_identical(papers$year_raw, c("2020", "in press"))
})

# ---- added: read_formats() and read_data() ------------------------------------------------

test_that("read_formats(): every alias names a listed format, and the Scopus rows are as written", {
  formats <- read_formats()
  expect_true(all(.rd_aliases %in% formats$format))
  expect_identical(subset(formats, database == "Scopus")$format, c("scopus_csv", "scopus_bibtex", "scopus_ris"))
  expect_identical(subset(formats, database == "Scopus")$references, c("text", "text", "text"))
  expect_true(all(formats$references %in% c("text", "text, rewritten", "identifiers", "identifiers when exported",
                                             "none", "as written")))
})

test_that("read_data() reads the example export: four records, one id each, by hand", {
  records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
  papers <- read_quietly(records)
  # The file holds four records (four "ER" lines), of 2016, 2017, 2021 and 2022.
  expect_identical(nrow(papers), 4L)
  expect_identical(papers$year, c(2016L, 2017L, 2021L, 2022L))
  expect_identical(papers$id, sprintf("P%05d", 1:4))
  expect_identical(names(papers)[1:4], c("id", "title", "year", "journal"))
})

test_that("read_data(): a file read twice is its records twice, and `drop` takes only what it names", {
  records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
  once <- read_quietly(records)
  twice <- read_quietly(c(records, records))
  expect_identical(twice$id, sprintf("P%05d", 1:8))
  expect_identical(twice[5:8, setdiff(names(twice), "id")], `rownames<-`(twice[1:4, setdiff(names(twice), "id")], 5:8))
  expect_identical(twice[1:4, ], once)
  # A name the data does not have is passed over; a name it has goes, and nothing else.
  expect_identical(read_quietly(records, drop = "no_such_column"), once)
  dropped <- read_quietly(records, drop = "references")
  expect_identical(names(dropped), setdiff(names(once), "references"))
  expect_error(read_data(records, cores = 0), class = "scientometrics_bad_input")
  expect_error(read_data(records, drop = 1), class = "scientometrics_bad_input")
  expect_error(read_data(records, format = c("wos", "scopus")), class = "scientometrics_bad_input")
})
