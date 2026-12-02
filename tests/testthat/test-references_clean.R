gab <- "GABADINHO A., RITSCHARD G., STUDER M., ANALYZING AND VISUALIZING STATE SEQUENCES IN R WITH TRAMINER"
papers <- data.frame(
  CR = c(
    paste0(gab, ", J STAT SOFTW, 40, PP. 1-37, (2011); TEDRE M., COMPUTING EDUCATION RESEARCH, ACM INROADS, PP. 1-9, (2020)"),
    paste0(gab, ", J. STAT. SOFTW., 40, PP. 1-37, (2011)"),
    paste0(gab, ", JOURNAL OF STATISTICAL SOFTWARE, 40, 4, PP. 1-37, (2011); ",
           "TEDRE M., COMPUTING EDUCATION RESEARCH; A HISTORY, ACM INROADS, PP. 40-48, (2020)"),
    NA),
  PY = c(2021, 2022, 2023, 2024), stringsAsFactors = FALSE
)

test_that("a reference is read: first author, year, first page, DOI", {
  parsed <- .rf_parse(c("SAQR M., LOPEZ-PERNAS S., THE TITLE, COMPUTERS & EDUCATION, 175, PP. 104-120, (2021)",
                        "VAN DER AALST W., PROCESS MINING, SPRINGER, (2016), DOI 10.1007/978-3-662-49851-4",
                        "AHN, I., PATRICK, H., MEASURING TEACHER PRACTICES (2018) JOURNAL, 4, PP. 7-9",
                        "ANONYMOUS REPORT WITHOUT A YEAR"))
  expect_identical(parsed$first_author, c("SAQR M.", "VAN DER AALST W.", "AHN, I.", "ANONYMOUS REPORT WITHOUT A YEAR"))
  expect_identical(parsed$family[1:3], c("SAQR", "VANDERAALST", "AHN"))
  expect_identical(parsed$year, c(2021L, 2016L, 2018L, NA))
  expect_identical(parsed$page, c("104", NA, "7", NA))
  expect_identical(parsed$doi, c(NA, "10.1007/978-3-662-49851-4", NA, NA))
  expect_identical(parsed$title_start[1], substr("THETITLECOMPUTERSEDUCATION175PP104120", 1, 40))
})

test_that("a title holding the separator is put back together", {
  split <- .rf_split(papers$CR)
  # Hand-counted: 2 references in paper 1, 1 in paper 2, 2 in paper 3, none in paper 4.
  expect_identical(split$paper, c(1L, 1L, 2L, 3L, 3L))
  expect_match(split$reference[5], "COMPUTING EDUCATION RESEARCH; A HISTORY", fixed = TRUE)
})

test_that("a piece is joined to the one before only as the rest of an unfinished reference", {
  cr <- c(
    # Joined: TEDRE opens with an author and has no year; the rest has a year and no author.
    # Apart: "(2020)" follows a reference with its year; the WHO report follows "(2020)", which has no author.
    "TEDRE M., COMPUTING EDUCATION RESEARCH; A HISTORY, ACM INROADS, PP. 40-48, (2020); (2020); WORLD HEALTH ORGANIZATION, COVID-19 PLAN, (2020)",
    # Dotless initials open a reference; a piece with no year ("GOOGLE DOCS") is never the rest of one.
    "MCLEOD P, STEINERT Y, FACULTY DEVELOPMENT, MED TEACH, 30, (2008); SMITH J., A REPORT ON THE WEB; GOOGLE DOCS; HU J, ZOU H, ORAL HEALTH, (2020)",
    "SKINNER E.A., ENGAGEMENT, HANDBOOK OF MOTIVATION AT SCHOOL; EDUCATIONAL PSYCHOLOGY HANDBOOK SERIES, PP. 223-245, (2009)")
  split <- .rf_split(cr)
  # Hand-counted: 3 references in paper 1, 4 in paper 2, 1 in paper 3.
  expect_identical(split$paper, c(1L, 1L, 1L, 2L, 2L, 2L, 2L, 3L))
  expect_identical(split$reference[c(2L, 3L, 6L)], c("(2020)", "WORLD HEALTH ORGANIZATION, COVID-19 PLAN, (2020)", "GOOGLE DOCS"))
  expect_match(split$reference[1L], "RESEARCH; A HISTORY", fixed = TRUE)
  expect_match(split$reference[8L], "SCHOOL; EDUCATIONAL PSYCHOLOGY", fixed = TRUE)
  expect_identical(split$reference[4L], "MCLEOD P, STEINERT Y, FACULTY DEVELOPMENT, MED TEACH, 30, (2008)")
  # Property: references that each end with their year are never joined, in any order,
  # and nothing of the text is lost.
  pool <- c("SAQR M., NETWORKS, PLOS ONE, 5, (2019)", "(2020)", "UNESCO, EDUCATION: FROM DISRUPTION TO RECOVERY, (2020)",
            "MCLEOD P, STEINERT Y, FACULTY DEVELOPMENT, MED TEACH, 30, (2008)", "DIGITAL IN 2019, (2020)",
            "Singh G, Hardaker G., Barriers and enablers to adoption of eLearning, Education and Training, 56, (2014)")
  set.seed(5)
  drawn <- replicate(60L, sample(pool, sample.int(5L, 1L), replace = TRUE), simplify = FALSE)
  random <- .rf_split(vapply(drawn, paste, character(1), collapse = "; "))
  expect_identical(random$reference, unlist(drawn))
  expect_identical(random$paper, rep.int(seq_along(drawn), lengths(drawn)))
})

test_that("bibliometrix references are one reference per piece", {
  skip_if_not(file.exists(test_path("fixtures", "bibliometrix_reference.rds")))
  cr <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M$CR
  pieces <- trimws(unlist(strsplit(cr, ";", fixed = TRUE)))
  # bibliometrix writes "FAMILY I, TITLE, ..." with no dots and no ";" inside a reference:
  # the 401 papers have 2,327 pieces and as many references (all were once glued into 401).
  expect_equal(nrow(.rf_split(cr)), sum(!is.na(pieces) & nzchar(pieces)))
  expect_equal(nrow(.rf_split(cr)), 2327L)
})

test_that("a first author with initials and no dots keeps the family name alone", {
  parsed <- .rf_parse(c("MCLEOD P, STEINERT Y, FACULTY DEVELOPMENT, MED TEACH, 30, (2008)",
                        "Singh GK, Hardaker G., Barriers to eLearning, Education and Training, 56, (2014)",
                        "MCLEOD P., STEINERT Y., FACULTY DEVELOPMENT, MED TEACH, 30, (2008)"))
  expect_identical(parsed$first_author, c("MCLEOD P", "Singh GK", "MCLEOD P."))
  expect_identical(parsed$family, c("MCLEOD", "SINGH", "MCLEOD"))
})

test_that("clean_references() brings the spellings of one work to one form", {
  cleaned <- suppressMessages(clean_references(papers, include = "all"))
  expect_identical(class(cleaned), "data.frame")
  expect_identical(cleaned$references_original, papers$CR)
  long <- to_long(cleaned, what = "references")
  # The three spellings of the Gabadinho paper are one reference, cited by three papers.
  gabadinho <- unique(long$reference[grepl("GABADINHO", long$reference)])
  expect_length(gabadinho, 1L)
  expect_equal(sum(long$reference == gabadinho), 3L)
  # Two papers by one author in one year with pages that differ stay two works.
  expect_length(unique(long$reference[grepl("TEDRE", long$reference)]), 2L)
  expect_true(is.na(cleaned$references[4]))
  expect_message(clean_references(papers, include = "all"), "4 spellings are 3 works|5 spellings are 3 works")
})

test_that("cleaning twice changes nothing, and the order of the papers does not matter", {
  once <- suppressMessages(clean_references(papers, include = "all"))
  twice <- suppressMessages(clean_references(once, include = "all"))
  expect_identical(twice$references, once$references)
  count <- \(data) sort(table(to_long(data, what = "references")$reference))
  reversed <- suppressMessages(clean_references(papers[4:1, ], include = "all"))
  expect_identical(unname(c(count(reversed))), unname(c(count(once))))
})

test_that("the rules: DOI, title, page and likeness", {
  parsed <- .rf_parse(c(
    "SAQR M., A STUDY OF NETWORKS IN EDUCATION, PLOS ONE, 5, (2019), 10.1371/JOURNAL.PONE.1",
    "SAQR M., NETWORKS, STUDY, (2019), 10.1371/JOURNAL.PONE.1",
    "LIAO H., MEDO M., RANKING IN EVOLVING COMPLEX NETWORKS, PHYS. REP., 689, PP. 1-54, (2017)",
    "LIAO H., MEDO M., RANKING IN EVOLVING COMPLEX NETWORKS, PHYSICS REPORTS VOLUME, 689, PP. 1-54, (2017)",
    "LIAO H., MEDO M., RANKING IN EVOLVING COMPLEX NETWORKS, PHYS. REP., 689, PP. 99-120, (2017)"))
  pairs <- .rf_pairs(parsed, 0.9, 500)
  expect_identical(c(pairs$doi$from, pairs$doi$to), c(1L, 2L))
  sure <- pairs$similar[pairs$similar$same_page, ]
  # The two with page 1 are one work; the one with page 99 is another, however alike its text.
  expect_true(any(sure$from == 3L & sure$to == 4L))
  expect_false(any(sure$to == 5L))
  expect_true(any(pairs$similar$pages_differ & pairs$similar$to == 5L))
  expect_identical(.rf_groups(5L, c(1L, 3L), c(2L, 4L)), c(1L, 1L, 3L, 3L, 5L))
  # A chain a-b, b-c is one group.
  expect_identical(.rf_groups(4L, c(1L, 2L), c(2L, 3L)), c(1L, 1L, 1L, 4L))
  # A long chain met in random order is one group (labels moved one link a round took a round per link).
  set.seed(12)
  met <- sample.int(5000L)
  expect_identical(.rf_groups(5000L, met[-5000L], met[-1L]), rep(1L, 5000L))
  # Property: on random pairs, the two ends of every pair share a group, the label is the
  # smallest index of the group, and the groups are those of a plain search from each member.
  set.seed(11)
  n <- 400L
  from <- sample.int(n, 500L, replace = TRUE)
  to <- sample.int(n, 500L, replace = TRUE)
  group <- .rf_groups(n, from, to)
  expect_true(all(group[from] == group[to]))
  expect_identical(group, as.integer(stats::ave(seq_len(n), group, FUN = min)))
  reach <- \(start) {
    seen <- start
    repeat {
      more <- unique(c(to[from %in% seen], from[to %in% seen]))
      if (all(more %in% seen)) return(sort(seen))
      seen <- union(seen, more)
    }
  }
  expect_identical(which(group == group[7L]), reach(7L))
  expect_identical(which(group == group[250L]), reach(250L))
})

test_that("clean_references() merges capitals by default and proposes the rest", {
  doubtful <- data.frame(
    CR = c("SAQR M., LEARNING ANALYTICS AND MEDICAL EDUCATION, INT. J. HEALTH SCI. (QASSIM)., 9, (2015)",
           paste0("SAQR M., LEARNING ANALYTIC AND MEDICAL EDUCATION, INT. J. HEALTH SCI. (QASSIM), 9, 4, PP. V-VI, (2015); ",
                  "Saqr M., Learning analytics and medical education, Int. J. Health Sci. (Qassim)., 9, (2015)")),
    PY = c(2020, 2021), stringsAsFactors = FALSE)
  path <- tempfile(fileext = ".csv")
  expect_message(cleaned <- clean_references(doubtful, decisions = path), "3 spellings are 2 works")
  works <- \(data) unique(to_long(data, "references")$reference)
  # The two spellings that differ by capitals alone are one; the third is left for a person.
  expect_length(works(cleaned), 2L)
  expect_identical(cleaned$references_original, doubtful$CR)
  # `merge` is read as text: an all-empty column would otherwise come back as logical NA.
  sheet <- utils::read.csv(path, stringsAsFactors = FALSE, na.strings = character(),
                           colClasses = c(merge = "character"))
  expect_identical(names(sheet), c("from", "to", "kind", "similarity", "papers", "papers_to", "pages", "merge"))
  expect_equal(nrow(sheet), 1L)
  expect_identical(c(sheet$kind, sheet$pages, sheet$merge), c("edit", "unknown", ""))
  expect_equal(c(sheet$papers, sheet$papers_to), c(1L, 2L))
  expect_true(sheet$similarity >= 0.75 && sheet$similarity < 0.9)
  expect_length(works(suppressMessages(replace_data(cleaned, "references", sheet))), 2L)
  sheet$merge <- "yes"
  merged <- suppressMessages(replace_data(cleaned, "references", sheet))
  expect_length(works(merged), 1L)
  # Two spellings of one work in one paper are one reference once merged.
  expect_false(grepl(";", merged$references[2], fixed = TRUE))
  # A stricter threshold proposes nothing; no finder and every kind included, nothing either.
  strict <- tempfile(fileext = ".csv")
  suppressMessages(clean_references(doubtful, decisions = strict, threshold = 0.99))
  expect_equal(nrow(utils::read.csv(strict)), 0L)
})

test_that("a kind of evidence merges references only when it is included", {
  works <- \(...) length(unique(to_long(suppressMessages(clean_references(papers, ...)), "references")$reference))
  # Hand-counted: 5 spellings; by title the three Gabadinho spellings are one work.
  expect_equal(works(), 5L)
  expect_equal(works(include = "title"), 3L)
  expect_equal(works(include = "doi"), 5L)
})

test_that("list_references() counts the papers citing each reference", {
  table <- as.data.frame(list_references(suppressMessages(clean_references(papers, include = "all"))))
  expect_identical(names(table), c("rank", "name", "first_author", "year", "page", "doi", "papers", "percent_papers"))
  expect_equal(table$papers, c(3L, 1L, 1L))
  expect_equal(table$percent_papers[1], 100)
  expect_identical(table$first_author[1], "GABADINHO A.")
  expect_equal(nrow(as.data.frame(list_references(papers, n = 2))), 2L)
})

test_that("the reference verbs refuse bad input by class", {
  expect_error(clean_references(data.frame(PY = 2020)), class = "scientometrics_bad_input")
  expect_error(clean_references(papers, threshold = 0), class = "scientometrics_bad_input")
  expect_error(clean_references(papers, threshold = 1.2), class = "scientometrics_bad_input")
  expect_error(clean_references(papers, include = "likeness"), class = "scientometrics_bad_input")
  expect_error(clean_references(papers, find = "spelling"), class = "scientometrics_bad_input")
  expect_error(clean_references(papers, block_limit = 1), class = "scientometrics_bad_input")
  expect_error(clean_references(data.frame(CR = NA_character_, PY = 2020)), class = "scientometrics_bad_input")
})

test_that("references whose authors are separated by \";\" are cut at their years", {
  new_form <- paste("Alexander K.L.; Entwisle D.R.; Kabbani N.S., The dropout process, Teachers College Record, 103, 5, pp. 760-822, (2001);",
                    "Diagnostic and statistical manual of mental disorders: DSM-5, (2013);",
                    "Baeten M.; Dochy F., The effects of learning environments; a study, British Journal, 83, pp. 484-501, (2013)")
  old_form <- "SMITH, J., JONES, A., A TITLE (2001) J X, 12, PP. 1-10; LEE, K., ANOTHER TITLE (2003) J Y, 4, PP. 5-9"
  single <- "Smith J., A title, J X, 1, pp. 1-9, (2001); Lee K., Another title, J Y, 2, pp. 3-4, (2002)"
  fixed <- .rf_scopus_repair(c(new_form, old_form, single, NA))
  expect_equal(fixed$repaired, 1L)
  refs <- strsplit(fixed$references[1], "; ", fixed = TRUE)[[1]]
  # Three references, hand-read: the authors joined by ",", the ";" inside a title written ",".
  expect_length(refs, 3L)
  expect_identical(refs[1], "Alexander K.L., Entwisle D.R., Kabbani N.S., The dropout process, Teachers College Record, 103, 5, pp. 760-822, (2001)")
  expect_identical(refs[2], "Diagnostic and statistical manual of mental disorders: DSM-5, (2013)")
  expect_match(refs[3], "^Baeten M., Dochy F., The effects of learning environments, a study")
  # The older form, a list whose references each have one author, and a missing list are left as they are.
  expect_identical(fixed$references[2:4], c(old_form, single, NA))
  # Authors written in full, without initials, are authors alone too.
  full_names <- "Baer Brian James; Chaisiri Sutthida, A title, J X, 1, pp. 1-9, (2017); Lee K., Another title, (2018)"
  expect_identical(.rf_scopus_repair(full_names)$references,
                   "Baer Brian James, Chaisiri Sutthida, A title, J X, 1, pp. 1-9, (2017); Lee K., Another title, (2018)")
  # An older list with a name alone but its years in the middle of each reference is not touched.
  old_with_name <- "WORLD HEALTH ORGANIZATION; SMITH, J., A TITLE (2001) J X, 12, PP. 1-10; LEE, K., B (2003) J Y, 4"
  expect_identical(.rf_scopus_repair(old_with_name)$references, old_with_name)
  # The repair does not change a list twice.
  expect_identical(.rf_scopus_repair(fixed$references)$references, fixed$references)
  expect_equal(.rf_scopus_repair(fixed$references)$repaired, 0L)
})


# ---- the Web of Science, APA and Vancouver forms ------------------------------------------

test_that("a Web of Science reference is read: author, year, source, volume, page, DOI", {
  parsed <- .rf_parse(c("Brown T, 2018, J EDUC RES, V10, P55, DOI 10.1080/00220671.2018.1234",
                        "Bandura A., 1997, SELF EFFICACY EXERCI",
                        "[Anonymous], 2019, WORLD DEV REP",
                        "Lee K, 2020, SCI REP-UK, V10, DOI [10.1038/s41598-020-1234-5, 10.1038/s41598-020-9999]",
                        "2002, The Physics Teacher, V40, P206, DOI 10.1119/1.1474140",
                        "Siadaty M, 2016, COMPUT HUM BEHAV, V59, PE469"))
  # Hand-read from the six references.
  expect_identical(parsed$year, c(2018L, 1997L, 2019L, 2020L, 2002L, 2016L))
  expect_identical(parsed$first_author, c("Brown T", "Bandura A.", "[Anonymous]", "Lee K", "", "Siadaty M"))
  expect_identical(parsed$family, c("BROWN", "BANDURA", "ANONYMOUS", "LEE", "", "SIADATY"))
  expect_identical(parsed$volume, c("10", NA, NA, "10", "40", "59"))
  expect_identical(parsed$page, c("55", NA, NA, NA, "206", "E469"))
  expect_identical(parsed$doi, c("10.1080/00220671.2018.1234", NA, NA, "10.1038/S41598-020-1234-5", "10.1119/1.1474140", NA))
  # The text compared is what follows the year: source, volume, page.
  expect_identical(parsed$title_start[1], "JEDUCRESV10P55DOI1010800022067120181234")
  expect_identical(.rf_source(c("Brown T, 2018, J EDUC RES, V10, P55", "2002, The Physics Teacher, V40, P206")),
                   c("J EDUC RES", "THE PHYSICS TEACHER"))
})

test_that("APA and Vancouver references are read; the Scopus forms read as before", {
  parsed <- .rf_parse(c(
    "Ajzen I. The theory of planned behavior. Organ Behav Hum Decis Process. 1991;50(2):179-211. doi: 10.1016/0749-5978(91)90020-T.",
    "Wu Z, Kosir A. Molecular footprints. Urol Oncol. 2019,37(11):818-825.",
    "Smith, J., & Jones, K. (2001). A title. Journal of Things, 12(3), 1-9.",
    "SMITH J, A TITLE (2001) JOURNAL, 12 (3), PP. 1-9",
    "SAQR M., LOPEZ-PERNAS S., THE TITLE, COMPUTERS & EDUCATION, 175, PP. 104-120, (2021)"))
  expect_identical(parsed$year, c(1991L, 2019L, 2001L, 2001L, 2021L))
  expect_identical(parsed$first_author, c("Ajzen I", "Wu Z", "Smith, J.", "SMITH J", "SAQR M."))
  # The APA page is read after the volume and issue (2026-11-30, Codex review A): "12(3), 1-9." starts at 1.
  expect_identical(parsed$page, c("179", "818", "1", "1", "104"))
  expect_identical(parsed$doi[1], "10.1016/0749-5978(91)90020-T")
  expect_identical(.rf_source(parsed$reference[1:2]), c("ORGAN BEHAV HUM DECIS PROCESS", "UROL ONCOL"))
})

test_that("reading a reference does not depend on the others read with it", {
  references <- c("Brown T, 2018, J EDUC RES, V10, P55", "Ajzen I. Title. Organ Behav. 1991;50(2):179-211.",
                  "SAQR M., THE TITLE, COMPUTERS & EDUCATION, 175, PP. 104-120, (2021)", "(2019)", "ANONYMOUS")
  together <- .rf_parse(references)
  one_by_one <- do.call(rbind, lapply(references, .rf_parse))
  rownames(one_by_one) <- NULL
  expect_identical(together, one_by_one)
  reversed <- .rf_parse(rev(references))
  expect_identical(reversed[rev(seq_along(references)), ], `rownames<-`(together, rev(seq_along(references))))
})

# ---- matching references without a title ------------------------------------------------

test_that("identifiers are read in one form for references and papers", {
  expect_identical(.ct_identifier(c("W2290000001", "https://openalex.org/W2290000001", "010-111-222-333-001",
                                    "pub.1036213147", "Wu Z. Title. 2019. PMID 30446446", "PMID:123", "Brown T, 2018, X", NA)),
                   c("W2290000001", "W2290000001", "010-111-222-333-001", "pub.1036213147", "PMID30446446", "PMID123",
                     NA, NA))
})

test_that("two source names are one source when equal, cut, or abbreviated word by word", {
  key <- .ct_source_key
  words <- .ct_source_words
  a <- c("COMPUT HUM BEHAV", "Internet High. Educ.", "SELF EFFICACY EXERCI", "J EDUC RES", "J EDUC")
  b <- c("Computers in Human Behavior", "The Internet and Higher Education", "SELF EFFICACY EXERCISE CONTROL",
         "Journal of Educational Psychology", "Journal of Educational Research")
  expect_identical(.ct_same_source(key(a), key(b), words(a), words(b)), c(TRUE, TRUE, TRUE, FALSE, FALSE))
  # Symmetric.
  expect_identical(.ct_same_source(key(b), key(a), words(b), words(a)), c(TRUE, TRUE, TRUE, FALSE, FALSE))
})

test_that("match_references() matches Web of Science references by author, year, source, volume and page", {
  papers <- as_tidy(data.frame(
    title = c("Measuring scaffolding", "Learning strategies", "Trajectories", "Another work in the same issue"),
    year = c(2016, 2017, 2021, 2017),
    authors = c("Melody Siadaty", "Jelena Jovanovic", "Mohammed Saqr", "Shane Dawson"),
    journal = c("COMPUTERS IN HUMAN BEHAVIOR", "INTERNET AND HIGHER EDUCATION", "COMPUTERS & EDUCATION",
                "INTERNET AND HIGHER EDUCATION"),
    journal_j9 = c("COMPUT HUM BEHAV", "INTERNET HIGH EDUC", "COMPUT EDUC", "INTERNET HIGH EDUC"),
    volume = c("59", "33", "175", "33"), page_start = c("469", "74", NA, "86"),
    doi = c("10.1016/j.chb.2016.02.025", NA, "10.1016/j.compedu.2021.104325", "10.1016/j.iheduc.2017.02.002"),
    references = c(NA,
                   "Siadaty M, 2016, COMPUT HUM BEHAV, V59, P469",
                   paste("Jovanovic J, 2017, INTERNET HIGH EDUC, V33, P74;",
                         "Jovanovic J, 2017, INTERNET HIGH EDUC, V34, P74;",
                         "2017, INTERNET HIGH EDUC, V33;",
                         "Dawson S, 2017, INTERNET HIGH EDUC, V33, P86, DOI 10.1016/j.iheduc.2017.09.009"),
                   NA)))
  found <- suppressMessages(match_references(papers))
  # Hand-checked: the first two references point to papers 1 and 2; the volume 34 reference is another work;
  # an issue without author and page names no paper; a DOI that differs from the paper's is another work.
  expect_identical(paste(found$matches$citing, found$matches$cited, found$matches$rule),
                   c("P00002 P00001 title", "P00003 P00002 title"))
  expect_identical(found$matching$references, c(0L, 2L, 3L))
})

test_that("a DOI of the old Wiley form matches though its \";\" is written \",\"", {
  papers <- as_tidy(data.frame(
    title = c("Old work", "New work"), year = c(1997, 2020), authors = c("M Ainley", "A Brown"),
    doi = c("10.1002/(SICI)1097-4571(199708)48:8<693::AID-ASI4>3.0.CO;2-O", NA),
    references = c(NA, "Ainley M, 1997, J AM SOC INFORM SCI, V48, P693, DOI 10.1002/(SICI)1097-4571(199708)48:8<693::AID-ASI4>3.0.CO,2-O")))
  found <- suppressMessages(match_references(papers))
  expect_identical(found$matches$rule, "doi")
})

# ---- Codex review of 2026-11-30 (review A, reference_table): what each form gives ----------------

test_that("Web of Science tags are read in any case, APA and Vancouver authors are not part of the title", {
  parsed <- .rf_parse(c("smith j, 2000, journal, v2, p1",
                        "Smith, J., & Jones, K. (2001). A title. Journal of Things, 12(3), 1-9.",
                        "Lee, A. (2001). Title here. J, 12, 1-9.",
                        "Lee A, Kim B. Title of it. J Med. 2019;12(3):1-9."))
  # Hand-read: the lower-case tags give volume 2 and page 1 (before, the reference fell back to a title key); APA
  # pages after volume and issue; the title starts after the APA year and after the Vancouver authors' stop.
  expect_identical(parsed$volume, c("2", NA, NA, NA))
  expect_identical(parsed$page, c("1", "1", "1", "1"))
  expect_identical(parsed$family, c("SMITH", "SMITH", "LEE", "LEE"))
  expect_identical(parsed$title_start, c("JOURNALV2P1", "ATITLEJOURNALOFTHINGS12319", "TITLEHEREJ1219",
                                         "TITLEOFITJMED201912319"))
  # One work in two cases has one key.
  upper <- .rf_parse("SMITH J, 2000, JOURNAL, V2, P1")
  expect_identical(.rf_work(rbind(parsed[1, ], upper), "work")[1], .rf_work(rbind(parsed[1, ], upper), "work")[2])
})

test_that("the end of a DOI: signs after it and an unopened bracket are not part of it", {
  expect_identical(.rf_doi_end(c("10.1234/foo(bar)", "10.1234/foo(bar)).", "10.1234/x).", "10.1/a]", "10.1/b,")),
                   c("10.1234/foo(bar)", "10.1234/foo(bar)", "10.1234/x", "10.1/a", "10.1/b"))
})


test_that("a Web of Science first author in mixed case reads as in capitals (Codex A-4 re-review)", {
  parsed <- .rf_parse(c("LEE A, 2001, J, V2, P1", "Lee a, 2001, J, v2, p1", "lee a, 2001, j, v2, p1"))
  expect_identical(parsed$family, c("LEE", "LEE", "LEE"))
  expect_identical(unique(.rf_work(parsed, "work")), "LEE|2001|P1")
})

test_that("a DOI keeps a ';' inside it and loses one at its end (N8 of review A)", {
  expect_identical(.rf_parse(c("LEE A, 2001, J, V1, P1, DOI 10.1234/j;alpha", "LEE A, 2001, J, V1, P1, DOI 10.1234/j;"))$doi,
                   c("10.1234/J;ALPHA", "10.1234/J"))
})

test_that("list_references() counts by hand, shares ties, and does not depend on the order of the papers", {
  cited_twice <- as_tidy(data.frame(
    references = c("TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)",
                   paste("TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020);",
                         "SAQR M., NETWORKS, PLOS ONE, 5, (2019), 10.1371/journal.pone.0001"),
                   paste("SAQR M., NETWORKS, PLOS ONE, 5, (2019), 10.1371/journal.pone.0001;",
                         "KIM J., A STUDY, NATURE, 1, PP. 5-6, (2018)"),
                   NA),
    year = 2021:2024, stringsAsFactors = FALSE))
  table <- get_results(list_references(cited_twice), "frequencies")
  # Hand-counted: three papers have references. Saqr is cited by papers 2 and 3, Tedre by 1 and 2, Kim by 3.
  expect_identical(table$first_author, c("SAQR M.", "TEDRE M.", "KIM J."))
  expect_equal(table$papers, c(2, 2, 1))
  expect_equal(table$percent_papers, c(200 / 3, 200 / 3, 100 / 3))
  # Tied references share the lowest rank; the next rank skips.
  expect_equal(table$rank, c(1, 1, 3))
  expect_identical(table$year, c(2019L, 2020L, 2018L))
  expect_identical(table$page, c(NA, "1", "5"))
  expect_identical(table$doi, c("10.1371/JOURNAL.PONE.0001", NA, NA))
  # Invariants: the citations add to the five references of the lists, and the order of the papers changes nothing.
  expect_equal(sum(table$papers), 5)
  expect_identical(get_results(list_references(cited_twice[4:1, ]), "frequencies"), table)
  expect_error(list_references(cited_twice, n = 0), class = "scientometrics_bad_input")
  expect_error(list_references(cited_twice, sep = ""), class = "scientometrics_bad_input")
})
