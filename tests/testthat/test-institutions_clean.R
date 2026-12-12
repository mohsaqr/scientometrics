# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# These tests were written when every kind of variant was merged and every address
# part was a name: they call the cores with `include = "all"`. The conservative
# default has its own tests at the end of this file.
.institutions_clean <- function(...) scientometrics:::.institutions_clean(..., include = "all")
.institutions_merge <- function(...) scientometrics:::.institutions_merge(..., include = "all")

ic <- function(...) suppressMessages(.institutions_clean(...))

# A fake OpenAlex: one work naming Göttingen (twice, through two authors) and
# two Northeastern Universities that OpenAlex keeps apart.
fake_institution <- function(id, name, country) {
  list(id = paste0("https://openalex.org/", id), display_name = name,
       ror = paste0("https://ror.org/r", id), country_code = country, type = "education")
}
fake_works <- function() {
  gottingen <- fake_institution("I1", "Universität Göttingen", "DE")
  ne_us <- fake_institution("I2", "Northeastern University", "US")
  ne_cn <- fake_institution("I3", "Northeastern University", "CN")
  list(
    list(doi = "https://doi.org/10.1/a", authorships = list(
      list(institutions = list(gottingen),
           affiliations = list(list(raw_affiliation_string = "Institute of Informatics, University of Gottingen, Germany",
                                    institution_ids = list(gottingen$id))),
           raw_affiliation_strings = list("Institute of Informatics, University of Gottingen, Germany")),
      list(institutions = list(ne_us), affiliations = list(), raw_affiliation_strings = list()),
      # An author OpenAlex gives only an address for.
      list(institutions = list(), affiliations = list(),
           raw_affiliation_strings = list("Lab of Things, Acme Robotics, Inc, Boston, USA")))),
    list(doi = "https://doi.org/10.1/b", authorships = list(
      list(institutions = list(ne_cn), affiliations = list(), raw_affiliation_strings = list())))
  )
}
institution_papers <- function() {
  data.frame(
    TI = c("Paper A", "Paper B", "Paper C", "Paper D", "Paper E"),
    DI = c("10.1/A", "10.1/b", NA, NA, ""),
    C1 = c("IGNORED, BECAUSE OPENALEX COVERS THIS PAPER",
           "IGNORED TOO",
           # Accents lost, as bibliometrix writes Scopus addresses.
           "DEPARTMENT OF PHYSICS, UNIVERSITT GTTINGEN, GERMANY",
           "INSTITUTE OF INFORMATICS, UNIVERSITY OF GOTTINGEN, GERMANY",
           "COLLEGE OF SOFTWARE, NANKAI UNIVERSITY, TIANJIN, CHINA; ACME, LTD, 12345 BERLIN, GERMANY"),
    stringsAsFactors = FALSE
  )
}
# OpenAlex replaced by the fake works; counts the requests made.
local_fake_openalex <- function(works = fake_works(), env = parent.frame()) {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  asked <- new.env()
  asked$batches <- 0L
  local_mocked_bindings(.in_ask_openalex = function(batches, mailto) {
    asked$batches <- asked$batches + length(batches)
    lapply(batches, \(b) list(results = Filter(\(w) sub("^https://doi.org/", "", w$doi) %in% b, works)))
  }, .env = env)
  asked
}

test_that("the institution part of an address is the strongest kind", {
  expect_identical(
    .in_extract(c("COLLEGE OF SOFTWARE, NANKAI UNIVERSITY, TIANJIN, CHINA",
                  "MICROSOFT, INC, REDMOND, WA, UNITED STATES",
                  "DEPT OF X, FRAUNHOFER INSTITUTE, 12345 MUNICH, GERMANY",
                  "TRINITY COLLEGE DUBLIN, IRELAND",
                  "12345, BERLIN")),
    c("NANKAI UNIVERSITY", "MICROSOFT", "FRAUNHOFER INSTITUTE", "TRINITY COLLEGE DUBLIN", "BERLIN"))
  expect_identical(.in_extract("A, UNIVERSITY OF B", tier = TRUE)$tier, 1L)
  # Lost accents still find the name.
  expect_identical(.in_key("Universität Göttingen", mangled = TRUE), .in_key("UNIVERSITT GTTINGEN"))
})

test_that("the result is the data with AU_UN; without OpenAlex every institution comes from the address", {
  papers <- institution_papers()
  out <- ic(papers, openalex = FALSE, output = "minimal")
  expect_identical(names(out), c(names(papers), "AU_UN"))
  # The default is output = "all".
  expect_identical(ic(papers, openalex = FALSE), ic(papers, openalex = FALSE, output = "all"))
  expect_identical(ic(papers, openalex = FALSE)[names(out)], out)
  expect_identical(out[names(papers)], papers)
  expect_identical(out$AU_UN[5], "NANKAI UNIVERSITY; ACME")
  all <- ic(papers, openalex = FALSE, output = "all")
  expect_identical(all$AU_UN_ID[5], "NA; NA")
  expect_message(.institutions_clean(papers, openalex = FALSE), "institutions: [0-9,]+ institutions in [0-9,]+ of [0-9,]+ papers \\([0-9.]+%\\)")
  # Nothing is said of OpenAlex where it linked nothing.
  said <- testthat::capture_messages(.institutions_clean(papers, openalex = FALSE))
  expect_false(any(grepl("OpenAlex", said)))
})

test_that("OpenAlex identifies institutions and teaches the addresses", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  local_fake_openalex()
  out <- ic(institution_papers(), openalex = TRUE, cache = NULL, output = "all")
  # Paper A: OpenAlex directly, plus the author with only an address.
  expect_identical(out$AU_UN[1], "UNIVERSITÄT GÖTTINGEN; NORTHEASTERN UNIVERSITY, US; LAB OF THINGS")
  expect_identical(out$AU_UN_ID[1], "I1; I2; NA")
  expect_identical(out$AU_UN[2], "NORTHEASTERN UNIVERSITY, CN")
  # Paper C by name (accents lost), paper D by the address OpenAlex linked.
  expect_identical(out$AU_UN_ID[3:4], c("I1", "I1"))
  expect_message(.institutions_clean(institution_papers(), openalex = TRUE, cache = NULL),
                 "linked by OpenAlex ID 3, by an address it linked 1, by its name 1")
})

test_that("the cache keeps OpenAlex's answers, so a second run asks nothing", {
  asked <- local_fake_openalex()
  cache <- file.path(tempdir(), sprintf("oa-cache-%d", sample.int(1e6, 1L)))
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  first <- ic(institution_papers(), openalex = TRUE, cache = cache)
  expect_identical(asked$batches, 1L)
  expect_identical(length(list.files(cache)), 1L)
  second <- ic(institution_papers(), openalex = TRUE, cache = cache)
  expect_identical(asked$batches, 1L)
  expect_identical(second, first)
  # A paper not asked yet is the only one asked.
  more <- rbind(institution_papers(), data.frame(TI = "Paper F", DI = "10.1/new", C1 = "UNIVERSITY OF OULU, FINLAND"))
  ic(more, openalex = TRUE, cache = cache)
  expect_identical(asked$batches, 2L)
})

test_that("failed requests warn, fall back to addresses and are asked again later", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  local_mocked_bindings(.in_ask_openalex = function(batches, mailto) lapply(batches, \(b) simpleError("HTTP 503")))
  cache <- file.path(tempdir(), sprintf("oa-fail-%d", sample.int(1e6, 1L)))
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  expect_warning(out <- ic(institution_papers(), openalex = TRUE, cache = cache), class = "scientometrics_openalex_failed")
  expect_identical(out$AU_UN[1], "IGNORED")
  expect_identical(length(list.files(cache)), 0L)
})

test_that("OpenAlex works become tables, in author order", {
  tables <- .in_tables(fake_works())
  expect_identical(tables$direct$openalex_id, c("I1", "I2", "I3"))
  expect_identical(tables$loose$raw, "Lab of Things, Acme Robotics, Inc, Boston, USA")
  expect_identical(tables$linked$openalex_id, "I1")
  expect_identical(nrow(tables$known), 3L)
  expect_identical(.in_tables(list()), .in_no_tables())
})

test_that("the row order of the papers does not change any paper's institutions", {
  local_fake_openalex()
  papers <- institution_papers()
  shuffled <- papers[c(5, 3, 1, 4, 2), ]
  a <- ic(papers, openalex = TRUE, cache = NULL)
  b <- ic(shuffled, openalex = TRUE, cache = NULL)
  expect_identical(b$AU_UN[match(a$TI, b$TI)], a$AU_UN)
})

test_that("replace renames only address names, and joins them to identified institutions", {
  local_fake_openalex()
  papers <- institution_papers()
  papers$C1[4] <- "NORTHEASTERN UNIVERSITY, BOSTON, USA"
  table <- data.frame(OLD = c("NORTHEASTERN UNIVERSITY", "UNIVERSITÄT GÖTTINGEN", "ACME"),
                      NEW = c("NORTHEASTERN UNIVERSITY, US", "GOTTINGEN RENAMED", "ACME CORP"))
  out <- ic(papers, openalex = TRUE, cache = NULL, replace = table, output = "all")
  expect_identical(out$AU_UN_ID[4], "I2")
  expect_false(any(grepl("GOTTINGEN RENAMED", out$AU_UN)))
  expect_identical(out$AU_UN[5], "NANKAI UNIVERSITY; ACME CORP")
})

test_that("names written differently become one; two OpenAlex IDs never share a name", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  papers <- data.frame(DI = NA_character_, C1 = c("NANKAI-UNIVERSITY, CHINA", "NANKAI UNIVERSITY, CHINA",
                                                  "NANKAI UNIVERSITY, TIANJIN, CHINA"))
  expect_identical(ic(papers, openalex = FALSE)$AU_UN, rep("NANKAI UNIVERSITY", 3L))
  works <- fake_works()
  works[[2]]$authorships[[1]]$institutions <- list(fake_institution("I9", "Northeastern University", "US"))
  local_fake_openalex(works)
  out <- ic(institution_papers()[1:2, ], openalex = TRUE, cache = NULL, output = "all")
  expect_identical(out$AU_UN, c("UNIVERSITÄT GÖTTINGEN; NORTHEASTERN UNIVERSITY, US; LAB OF THINGS",
                                "NORTHEASTERN UNIVERSITY, US (2)"))
})

test_that("level = 'all' merges nothing and writes the sheet; identified institutions lead their groups", {
  local_fake_openalex()
  papers <- rbind(institution_papers(),
                  data.frame(TI = c("F", "G"), DI = NA, C1 = c("NORTHEASTERN UNIVERSITI, BOSTON", "NANKAI UNIVERSITY, CHINA")))
  sheet <- tempfile(fileext = ".csv")
  out <- ic(papers, openalex = TRUE, cache = NULL, level = "all", decisions = sheet, min_papers = 1)
  expect_identical(out, papers)
  written <- .kr_read_csv(sheet)
  expect_named(written, c("group", "name", "institution", "institution_backup", "status", "merge", "papers", "openalex_id",
                          "source", "example"))
  expect_false("name" %in% written$status)
  expect_identical(subset(written, institution == "UNIVERSITT GTTINGEN")$status, "confirmed")
  expect_identical(subset(written, institution == "UNIVERSITT GTTINGEN")$source, "openalex name")
  asked <- subset(written, status == "needs_revision")
  expect_true("NORTHEASTERN UNIVERSITI" %in% asked$institution)
  expect_true(all(subset(asked, institution == "NORTHEASTERN UNIVERSITI")$name %in%
                    c("NORTHEASTERN UNIVERSITY, US", "NORTHEASTERN UNIVERSITY, CN")))
  # Two identified institutions are never paired.
  expect_false(any(!is.na(asked$openalex_id) & asked$name %in% c("NORTHEASTERN UNIVERSITY, US",
                                                                  "NORTHEASTERN UNIVERSITY, CN")))
  expect_true(any(grepl("institution", readLines(sub("\\.csv$", "_prompt.txt", sheet)))))
  expect_error(ic(papers, openalex = TRUE, cache = NULL, level = "all", decisions = sheet), class = "scientometrics_bad_input")
})

test_that("institutions_merge applies yes, and undoes a confirmed match marked no", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  local_fake_openalex()
  papers <- rbind(institution_papers(),
                  data.frame(TI = "F", DI = NA, C1 = "NORTHEASTERN UNIVERSITI, BOSTON"))
  sheet <- tempfile(fileext = ".csv")
  ic(papers, openalex = TRUE, cache = NULL, level = "all", decisions = sheet, min_papers = 1)
  checked <- .kr_read_csv(sheet)
  checked$merge <- ifelse(checked$institution == "NORTHEASTERN UNIVERSITI", "yes",
                          ifelse(checked$institution == "UNIVERSITT GTTINGEN", "no", NA))
  target <- subset(checked, institution == "NORTHEASTERN UNIVERSITI")$name
  unlink(sheet)
  .kr_write_csv(checked, sheet)
  out <- suppressMessages(.institutions_merge(papers, decisions = sheet, openalex = TRUE, cache = NULL, output = "all"))
  expect_identical(out$AU_UN[6], target)
  expect_false(is.na(out$AU_UN_ID[6]))
  expect_identical(out$AU_UN[3], "UNIVERSITT GTTINGEN")
  expect_identical(out$AU_UN_ID[3], "NA")
  expect_message(.institutions_merge(papers, decisions = sheet, openalex = TRUE, cache = NULL),
                 "institution_merge: 2 merged \\(1 of them confirmed rows\\), 1 unmerged")
  # The answers under another column name give the same result.
  renamed <- transform(checked, merge_KB = merge, merge = NULL)
  expect_identical(suppressMessages(.institutions_merge(papers, decisions = renamed, openalex = TRUE, cache = NULL, output = "all",
                                                       merge_column = "merge_KB")), out)
  expect_error(.institutions_merge(papers, decisions = renamed, openalex = TRUE, cache = NULL), class = "scientometrics_bad_input")
})

test_that("confirmed rows are applied from the sheet, also with openalex = FALSE", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  local_fake_openalex()
  papers <- rbind(institution_papers(), data.frame(TI = "F", DI = NA, C1 = "NORTHEASTERN UNIVERSITI, BOSTON"))
  sheet <- tempfile(fileext = ".csv")
  on.exit(unlink(sheet), add = TRUE, after = FALSE)
  ic(papers, openalex = TRUE, cache = NULL, level = "all", decisions = sheet, min_papers = 1)
  checked <- .kr_read_csv(sheet)
  # The sheet's two confirmed rows came from OpenAlex; the run that applies the sheet does not ask it.
  expect_setequal(subset(checked, status == "confirmed")$source, c("openalex name", "openalex address"))
  without <- ic(papers, openalex = FALSE, output = "all")$AU_UN[3:4]
  expect_identical(without, c("UNIVERSITT GTTINGEN", "UNIVERSITY OF GOTTINGEN"))
  off <- suppressMessages(.institutions_merge(papers, decisions = checked, openalex = FALSE, output = "all"))
  on <- suppressMessages(.institutions_merge(papers, decisions = checked, openalex = TRUE, cache = NULL, output = "all"))
  expect_identical(off$AU_UN[3:4], rep("UNIVERSITÄT GÖTTINGEN", 2L))
  expect_identical(off$AU_UN[3:4], on$AU_UN[3:4])
  expect_message(.institutions_merge(papers, decisions = checked, openalex = FALSE),
                 "2 merged \\(2 of them confirmed rows\\), 0 unmerged")
  # A confirmed row marked no is not merged, with or without OpenAlex.
  checked$merge <- ifelse(checked$institution == "UNIVERSITY OF GOTTINGEN", "no", NA)
  held <- suppressMessages(.institutions_merge(papers, decisions = checked, openalex = FALSE, output = "all"))
  expect_identical(held$AU_UN[3:4], c("UNIVERSITÄT GÖTTINGEN", "UNIVERSITY OF GOTTINGEN"))
  # A needs_revision row is merged only when marked yes.
  expect_identical(held$AU_UN[6], "NORTHEASTERN UNIVERSITI")
})

test_that("a merge of the sheet that is not applied raises a classed warning", {
  expect_warning(.in_unapplied(c(`OLD NAME` = "NEW NAME", OTHER = "ELSE"), c("OLD NAME", "NEW NAME")),
                 class = "scientometrics_merge_unapplied")
  expect_warning(.in_unapplied(c(`OLD NAME` = "NEW NAME"), c("OLD NAME")), "1 of the sheet's merges were not applied, such as OLD NAME -> NEW NAME")
  expect_no_warning(.in_unapplied(c(`OLD NAME` = "NEW NAME"), c("NEW NAME")))
  expect_no_warning(.in_unapplied(character(), c("ANY")))
})

test_that(".institutions_merge(by = 'edit') applies edited names, never to identified institutions", {
  papers <- data.frame(DI = NA_character_, C1 = c("UNIVERSITY OF TURKU, FINLAND", "TURKU UNIVERSITY, FINLAND",
                                                  "ABO AKADEMI, TURKU, FINLAND"))
  sheet <- tempfile(fileext = ".csv")
  ic(papers, openalex = FALSE, level = "all", decisions = sheet, min_papers = 1)
  edited <- .kr_read_csv(sheet)
  edited$institution[edited$institution_backup == "TURKU UNIVERSITY"] <- "UNIVERSITY OF TURKU"
  unlink(sheet)
  .kr_write_csv(edited, sheet)
  out <- suppressMessages(.institutions_merge(papers, decisions = sheet, by = "edit", openalex = FALSE))
  expect_identical(out$AU_UN, c("UNIVERSITY OF TURKU", "UNIVERSITY OF TURKU", "ABO AKADEMI"))
})

test_that("bad arguments are refused", {
  expect_error(.institutions_clean("x"), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers()[0, ]), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), affiliations = "AD"), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), doi = "DOI", openalex = TRUE), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), openalex = NA), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), mailto = "nobody"), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), cache = 1), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), min_papers = 0), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), decisions = "x.csv"), class = "scientometrics_bad_input")
  expect_error(.institutions_clean(institution_papers(), level = "all"), class = "scientometrics_bad_input")
  expect_error(.institutions_merge(institution_papers(), openalex = FALSE), class = "scientometrics_bad_input")
})

test_that("Web of Science author lists before an address are dropped, semicolons and all", {
  papers <- data.frame(DI = NA_character_, C1 = "[KIM, J; LEE, A] UNIV OULU, FINLAND; [PARK, S] UNIV TURKU, FINLAND")
  expect_identical(ic(papers, openalex = FALSE)$AU_UN, "UNIV OULU; UNIV TURKU")
})


addressed <- data_tidy(data.frame(addresses = c(
  "Department of Physics, Queen's University, Kingston, Canada; Queen's University, Belfast, United Kingdom",
  "Department of Medicine, Springfield, United States; Associate Professor, Poland",
  "School of Computing, UNIVERSITY OF OULU, Oulu, Finland; university of  oulu, Oulu, Finland",
  "Escuela Superior Polit\u00e9cnica del Litoral, Guayaquil, Ecuador; EPFL, Lausanne, Switzerland"),
  stringsAsFactors = FALSE))

test_that("by default nothing is sent anywhere and only what names an institution is taken", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  expect_false(formals(institution_clean)$openalex)
  expect_false(formals(institution_merge)$openalex)
  expect_message(cleaned <- institution_clean(addressed), "2 addresses without an institution left out")
  # Hand-read: Queen's University once (two addresses, one name), nothing for the department and the
  # title, Oulu once whatever its capitals and spacing, the Escuela by its word with an accent, and
  # EPFL, which no word marks, by its first part as written.
  expect_identical(cleaned$institutions, c("QUEEN'S UNIVERSITY", NA, "UNIVERSITY OF OULU",
                                           "ESCUELA SUPERIOR POLIT\u00c9CNICA DEL LITORAL; EPFL"))
  # No DOI column is needed when OpenAlex is not asked.
  expect_false("doi" %in% names(addressed))
})

test_that("include = \"units\" keeps the parts the default leaves out", {
  kept <- suppressMessages(institution_clean(addressed, include = "units"))
  expect_identical(kept$institutions[2], "DEPARTMENT OF MEDICINE; ASSOCIATE PROFESSOR")
  expect_match(kept$institutions[4], "EPFL", fixed = TRUE)
  expect_error(institution_clean(addressed, include = "everything"), class = "scientometrics_bad_input")
  expect_error(institution_clean(addressed, openalex = TRUE), class = "scientometrics_bad_input")
})

test_that("institution_list() records what each address became and why", {
  table <- institution_list(addressed)
  expect_identical(names(table), c("address", "institution", "rule", "kept", "reason", "papers", "country",
                                   "several_countries"))
  expect_equal(nrow(table), 8L)
  row <- \(start) table[startsWith(table$address, start), ]
  expect_identical(row("Department of Medicine")$reason, "a unit or a title")
  expect_false(row("Department of Medicine")$kept)
  expect_identical(row("Associate Professor")$reason, "a unit or a title")
  expect_true(row("EPFL")$kept)
  expect_identical(row("EPFL")$rule, "first part")
  # A name that begins like a unit but names a university is a university.
  lab <- institution_list(data_tidy(data.frame(addresses = "LAB University of Applied Sciences, Lahti, Finland")))
  expect_true(lab$kept)
  expect_identical(row("Escuela")$rule, "university")
  expect_true(row("Escuela")$kept)
  # Queen's University is written from Canada and from the United Kingdom: flagged, not split.
  queens <- table[table$institution %in% "QUEEN'S UNIVERSITY", ]
  expect_equal(nrow(queens), 2L)
  expect_true(all(queens$several_countries))
  expect_identical(sort(queens$country), c("Canada", "United Kingdom"))
  expect_false(any(table$several_countries[table$institution %in% "UNIVERSITY OF OULU"]))
  expect_error(institution_list(data.frame(year = 2020)), class = "scientometrics_bad_input")
})


test_that("a name with and without a leading The is one name when both are written from the same country", {
  articled <- data_tidy(data.frame(addresses = c(
    "University of Oulu, Oulu, Finland", "University of Oulu, Oulu, Finland", "The University of Oulu, Oulu, Finland",
    "The Open University, Milton Keynes, United Kingdom",
    "The British University, Dubai, United Arab Emirates", "British University, Hanoi, Viet Nam"),
    stringsAsFactors = FALSE))
  expect_message(cleaned <- institution_clean(articled), "1 names made one across a leading \"The\"")
  # Oulu is written without the article in most papers: that form is kept for all three.
  expect_identical(cleaned$institutions[1:3], rep("UNIVERSITY OF OULU", 3L))
  # The Open University is never written without its article here: it keeps it.
  expect_identical(cleaned$institutions[4], "THE OPEN UNIVERSITY")
  # Alike but for the article, and in two countries: two institutions, left as two names.
  expect_identical(cleaned$institutions[5:6], c("THE BRITISH UNIVERSITY", "BRITISH UNIVERSITY"))
  # The form in more papers wins, whichever carries the article.
  more <- data_tidy(data.frame(addresses = c("The University of Sydney, Sydney, Australia",
                                             "The University of Sydney, NSW, Australia",
                                             "University of Sydney, Sydney, Australia"), stringsAsFactors = FALSE))
  expect_identical(suppressMessages(institution_clean(more))$institutions, rep("THE UNIVERSITY OF SYDNEY", 3L))
  # The pass belongs to institutions: the keyword cleaner does not drop an article.
  keywords <- data_tidy(data.frame(DE = c("The Matrix;Matrix", "Matrix"), PY = c(2020, 2021)))
  expect_identical(suppressMessages(keyword_clean(keywords))$keywords, c("THE MATRIX; MATRIX", "MATRIX"))
})

test_that("institution_list() counts by hand and does not depend on the order of the papers", {
  queens <- data_tidy(data.frame(addresses = c(
    "Department of Physics, Queen's University, Kingston, Canada; Queen's University, Belfast, United Kingdom",
    "Department of Medicine, Springfield, United States",
    "Queen's University, Belfast, United Kingdom", NA), stringsAsFactors = FALSE))
  table <- institution_list(queens)
  # Hand-read: three distinct addresses; the Belfast one in papers 1 and 3, the others in one paper each.
  expect_identical(table$address[1], "Queen's University, Belfast, United Kingdom")
  expect_equal(table$papers, c(2, 1, 1))
  expect_identical(table$kept, c(TRUE, FALSE, TRUE))
  expect_identical(table$reason, c(NA, "a unit or a title", NA))
  # Invariants: the papers add to the four (paper, address) pairs, and the order of the papers changes nothing.
  expect_equal(sum(table$papers), 4)
  expect_identical(institution_list(queens[4:1, ]), table)
  expect_error(institution_list(queens, sep = ""), class = "scientometrics_bad_input")
})

test_that("institution_merge() applies a sheet of the earlier format to tidy data", {
  turku <- data_tidy(data.frame(
    addresses = c("UNIVERSITY OF TURKU, FINLAND", "TURKU UNIVERSITY, FINLAND", "UNIVERSITY OF OULU, FINLAND"),
    year = 2020:2022, stringsAsFactors = FALSE))
  checked <- data.frame(name = "UNIVERSITY OF TURKU", institution = "TURKU UNIVERSITY",
                        institution_backup = "TURKU UNIVERSITY", status = "needs_revision", merge = "yes")
  expect_message(merged <- institution_merge(turku, decisions = checked), "institution_merge: 1 merged, 0 unmerged")
  # Hand-read: yes moves TURKU UNIVERSITY to its name; no leaves the names as institution_clean() reads them.
  expect_identical(merged$institutions, c("UNIVERSITY OF TURKU", "UNIVERSITY OF TURKU", "UNIVERSITY OF OULU"))
  kept <- suppressMessages(institution_merge(turku, decisions = transform(checked, merge = "no")))
  expect_identical(kept$institutions, suppressMessages(institution_clean(turku))$institutions)
  # Invariant: the papers in another order get the same institutions.
  expect_identical(suppressMessages(institution_merge(turku[3:1, ], decisions = checked))$institutions,
                   rev(merged$institutions))
  expect_error(institution_merge(turku, decisions = checked["name"]), class = "scientometrics_bad_input")
  expect_error(institution_merge(turku, decisions = transform(checked, merge = "perhaps")),
               class = "scientometrics_bad_input")
})

test_that("the answers are in `merge` or in the column named: a sheet with neither is refused, an empty `merge` is said", {
  turku <- data_tidy(data.frame(
    addresses = c("UNIVERSITY OF TURKU, FINLAND", "TURKU UNIVERSITY, FINLAND", "UNIVERSITY OF OULU, FINLAND"),
    year = 2020:2022, stringsAsFactors = FALSE))
  without <- data.frame(name = "UNIVERSITY OF TURKU", institution = "TURKU UNIVERSITY",
                        institution_backup = "TURKU UNIVERSITY", status = "needs_revision")
  # No column `merge` and none named: refused, and the message says both ways out.
  refused <- tryCatch(institution_merge(turku, decisions = without), error = \(e) e)
  expect_s3_class(refused, "scientometrics_bad_input")
  expect_match(conditionMessage(refused), "add it, or name the column of the answers in `merge_column`", fixed = TRUE)
  # The sheet as it is written: `merge` is there and empty. It is read, and what that does is said.
  written <- transform(without, merge = "")
  expect_message(merged <- institution_merge(turku, decisions = written), "the column `merge` of the sheet holds no answer")
  # By hand: the one row needs revision and has no answer, so the names stay as institution_clean() reads them.
  expect_identical(merged$institutions, suppressMessages(institution_clean(turku))$institutions)
  # Answers under another name are not passed over: they must be named, with or without an empty `merge`.
  refused <- tryCatch(institution_merge(turku, decisions = transform(without, merge_KB = "yes")), error = \(e) e)
  expect_s3_class(refused, "scientometrics_bad_input")
  expect_match(conditionMessage(refused), "merge_KB", fixed = TRUE)
  expect_error(institution_merge(turku, decisions = transform(written, merge_KB = "yes")), class = "scientometrics_bad_input")
  named <- suppressMessages(institution_merge(turku, decisions = transform(without, merge_KB = "yes"), merge_column = "merge_KB"))
  expect_identical(named$institutions, c("UNIVERSITY OF TURKU", "UNIVERSITY OF TURKU", "UNIVERSITY OF OULU"))
  expect_error(institution_merge(turku, decisions = without, merge_column = "merge_XX"), class = "scientometrics_bad_input")
})
