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

