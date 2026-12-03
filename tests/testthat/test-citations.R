# Four papers in the form Scopus and bibliometrix write them, counted by hand
# in the comments of each test. The third paper's first author has an accent
# that the references citing it leave out.
cites <- function() {
  data.frame(
    SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "KOENIG J, 2021, J C", "CHO M, 2022, J D"),
    AU = c("KIM J;LEE A", "LEE A;KIM J", "K\u00d6NIG J", "CHO M"),
    TI = c("LEARNING NETWORKS IN SCHOOLS", "MAPS OF SCIENCE", "TEACHING ONLINE", "A STUDY"),
    SO = c("J A", "J B", "J C", "J D"),
    PY = c(2018, 2020, 2021, 2022),
    TC = c(10, 4, 0, 1),
    DI = c("10.1000/a1", "10.1000/b2", NA, NA),
    DB = "SCOPUS",
    CR = c("SMITH J., OLD WORK, J X, (2001); BROWN K., METHODS, (2010)",
           paste("KIM J., LEE A., LEARNING NETWORKS IN SCHOOLS, J A, 3, (2018); SMITH J., OLD WORK, J X, (2001);",
                 "SMITH J., OLD WORK, J X, (2001)"),
           paste("KIM J., LEARNING NETWORKS IN SCHOOLS, J. A, (2018); LEE A., KIM J., MAPS, DOI 10.1000/B2, (2020);",
                 "MCLEOD P, BROWN K, METHODS, (2010)"),
           "KONIG J., TEACHING ONLINE, J C, (2021); CHO M., A STUDY, J D, (2022); ORGANISATION FOR SCHOOLS, REPORT, (2010)"),
    stringsAsFactors = FALSE)
}
quietly <- function(expr) suppressMessages(expr)
row_of <- function(table, column, value) table[table[[column]] %in% value, , drop = FALSE]

# ---- author_production -------------------------------------------------------------

test_that("author_production() counts the papers and citations of the top authors by year", {
  made <- quietly(author_production(cites(), n = 2, current_year = 2025))
  expect_s3_class(made, "scientometrics_result")
  expect_named(made, c("production", "papers"))
  production <- made$production
  # KIM J and LEE A have two papers each, KOENIG J and CHO M one: the two first by name.
  expect_identical(unique(production$author), c("KIM J", "LEE A"))
  kim <- row_of(production, "author", "KIM J")
  expect_equal(kim$year, c(2018, 2020))
  expect_equal(kim$papers, c(1, 1))
  expect_equal(kim$citations, c(10, 4))
  # Citations per year to 2025: 10 / (2025 - 2018 + 1) and 4 / (2025 - 2020 + 1).
  expect_equal(kim$citations_per_year, c(10 / 8, 4 / 6))
  # The papers behind the cells: two for each author, the latest first.
  expect_equal(nrow(made$papers), 4)
  expect_equal(row_of(made$papers, "author", "LEE A")$year, c(2020, 2018))
  # Every paper of an author is in one of the author's cells.
  expect_equal(sum(production$papers), nrow(made$papers))
  # The order of the papers in the data changes nothing.
  expect_equal(quietly(author_production(cites()[4:1, ], n = 2, current_year = 2025))$production, production)
  expect_error(author_production(cites(), n = 0), class = "scientometrics_bad_input")
  expect_error(author_production(cites(), current_year = "2025"), class = "scientometrics_bad_input")
  expect_error(author_production(data.frame(AU = "KIM J")), class = "scientometrics_bad_input")
})

test_that("author_production() equals bibliometrix::authorProdOverTime() on the reference data", {
  skip_if_not_installed("bibliometrix")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  # bibliometrix selects the title; the reference data has none.
  M$TI <- NA_character_
  # bibliometrix joins the authors to the papers by SR, so a paper whose SR another paper shares is
  # counted once for each (50 SRs are repeated here), and counts a name written twice on a paper
  # twice. Both are left out of the comparison; on the papers left the two must agree.
  repeated <- M$SR %in% M$SR[duplicated(M$SR)]
  named_twice <- vapply(strsplit(M$AU, ";"), \(names) anyDuplicated(trimws(names)) > 0L, logical(1))
  M <- M[!repeated & !named_twice, ]
  year <- as.numeric(format(Sys.Date(), "%Y"))
  theirs <- bibliometrix::authorProdOverTime(M, k = 10, graph = FALSE)$dfAU
  ours <- quietly(author_production(M, n = 10, current_year = year))$production
  both <- merge(data.frame(author = as.character(theirs$Author), year = theirs$year, freq = theirs$freq,
                           TC = theirs$TC, TCpY = theirs$TCpY),
                ours, by = c("author", "year"), all = TRUE)
  expect_equal(nrow(both), nrow(theirs))
  expect_equal(nrow(both), nrow(ours))
  expect_equal(both$papers, both$freq)
  expect_equal(both$citations, both$TC, tolerance = sqrt(.Machine$double.eps))
  expect_equal(both$citations_per_year, both$TCpY, tolerance = sqrt(.Machine$double.eps))
  expect_identical(unique(ours$author), levels(theirs$Author))
})

# ---- cited_references -----------------------------------------------------------------

test_that("reference_ranking() counts the references and their appearances", {
  cited <- quietly(reference_ranking(cites(), n = Inf))$cited_references
  # Nine distinct references in eleven appearances.
  expect_equal(nrow(cited), 9)
  expect_equal(sum(cited$citations), 11)
  smith <- row_of(cited, "reference", "SMITH J., OLD WORK, J X, (2001)")
  # SMITH J. is listed once by paper 1 and twice by paper 2: three appearances, two papers, 2 of 4 papers.
  expect_equal(c(smith$rank, smith$citations, smith$papers, smith$percent_papers), c(1, 3, 2, 50))
  expect_identical(cited$reference[1], "SMITH J., OLD WORK, J X, (2001)")
  expect_identical(smith$first_author, "SMITH J")
  expect_equal(smith$year, 2001)
  expect_identical(row_of(cited, "first_author", "LEE A")$doi, "10.1000/B2")
  # A reference without authors has no first author.
  expect_true(is.na(row_of(cited, "reference", "ORGANISATION FOR SCHOOLS, REPORT, (2010)")$first_author))
  expect_equal(nrow(quietly(reference_ranking(cites(), n = 3))$cited_references), 3)
  removed <- quietly(reference_ranking(cites(), n = Inf, remove = "SMITH J., OLD WORK, J X, (2001)"))$cited_references
  expect_equal(nrow(removed), 8)
})

test_that("reference_ranking(field = \"author\") counts every author of a reference, or the first", {
  expect_message(named <- reference_ranking(cites(), field = "author", n = Inf), "1 of 9 distinct references name no author")
  named <- named$cited_references
  # KIM J: in "KIM J., LEE A., ...", "KIM J., LEARNING ..." and "LEE A., KIM J., MAPS": 3, in papers 2 and 3.
  # SMITH J: one reference, three appearances, papers 1 and 2. Tied, by name.
  expect_identical(named$author, c("KIM J", "SMITH J", "BROWN K", "LEE A", "CHO M", "KONIG J", "MCLEOD P"))
  expect_equal(named$citations, c(3, 3, 2, 2, 1, 1, 1))
  expect_equal(named$references, c(3, 1, 2, 2, 1, 1, 1))
  expect_equal(named$rank, c(1, 1, 3, 3, 5, 5, 5))
  # Initials without stops are names too: MCLEOD P and BROWN K of paper 3.
  expect_equal(row_of(named, "author", "BROWN K")$papers, 2)
  first <- quietly(reference_ranking(cites(), field = "author", authors = "first", n = Inf))$cited_references
  # As first author KIM J leads two references, LEE A one.
  expect_equal(row_of(first, "author", "KIM J")$citations, 2)
  expect_equal(row_of(first, "author", "LEE A")$citations, 1)
  # Counting the first author alone never counts more.
  expect_true(all(first$citations <= named$citations[match(first$author, named$author)]))
  expect_error(reference_ranking(cites(), field = "authors"), class = "scientometrics_bad_input")
  expect_error(reference_ranking(data.frame(CR = "ORGANISATION, REPORT, (2010)"), field = "author"),
               class = "scientometrics_bad_input")
  expect_error(reference_ranking(data.frame(PY = 2020)), class = "scientometrics_bad_input")
  expect_error(reference_ranking(data.frame(CR = NA_character_)), class = "scientometrics_bad_input")
})

test_that("reference_ranking() equals bibliometrix::citations() on the reference data", {
  skip_if_not_installed("bibliometrix")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  theirs <- bibliometrix::citations(M, field = "article")$Cited
  ours <- quietly(reference_ranking(M, n = Inf))$cited_references
  expect_equal(nrow(ours), length(theirs))
  expect_equal(ours$citations[match(names(theirs), ours$reference)], as.vector(theirs))
  # The inline papers: bibliometrix counts the authors of each reference too.
  M2 <- cites()
  theirs <- bibliometrix::citations(M2, field = "author")$Cited
  ours <- quietly(reference_ranking(M2, field = "author", n = Inf))$cited_references
  # It reads "MCLEOD P, BROWN K, METHODS, 2010" as one name (it splits on "., "); every other name agrees.
  shared <- intersect(names(theirs), ours$author)
  expect_setequal(shared, c("KIM J", "SMITH J", "LEE A", "BROWN K", "CHO M", "KONIG J"))
  expect_equal(ours$citations[match(setdiff(shared, "BROWN K"), ours$author)],
               as.vector(theirs[setdiff(shared, "BROWN K")]))
  # BROWN K: bibliometrix finds 1, here 2 (MCLEOD P and BROWN K are two names).
  expect_equal(c(as.vector(theirs["BROWN K"]), row_of(ours, "author", "BROWN K")$citations), c(1, 2))
})

# A bibliography to count by hand (the one of the function's page). Paper 2 writes the
# "Learning networks" work in capitals, paper 3 lists "Old work" twice and a reference that is
# only a year, paper 4 cites an organisation.
toy_refs <- function() {
  data.frame(
    id = c("P1", "P2", "P3", "P4"),
    year = c(2021, 2022, 2023, 2024),
    references = c(
      "Kim J., Lee A., Learning networks, J Educ, 3, pp. 1-9, (2018); Smith J., Old work, J X, 5, pp. 1-2, (2001)",
      "KIM J., LEE A., LEARNING NETWORKS, J EDUC, 3, PP. 1-9, (2018); Lee A., Kim J., Maps, J X, 7, pp. 3-4, (2020)",
      "Smith J., Old work, J X, 5, pp. 1-2, (2001); Smith J., Old work, J X, 5, pp. 1-2, (2001); (2017)",
      "Kim J., Lee A., Learning networks, J Educ, 3, pp. 1-9, (2018); World Health Organization, Report on health, (2019)"
    ),
    stringsAsFactors = FALSE)
}

test_that("reference_ranking() gives the hand counts of the toy bibliography, for each field", {
  expect_message(works <- as.data.frame(reference_ranking(toy_refs())), "1 pieces name no work")
  # Learning networks: papers 1, 2 (in capitals) and 4; Old work: once in paper 1, twice in paper 3.
  expect_identical(works$reference, c("Kim J., Lee A., Learning networks, J Educ, 3, pp. 1-9, (2018)",
                                      "Smith J., Old work, J X, 5, pp. 1-2, (2001)",
                                      "Lee A., Kim J., Maps, J X, 7, pp. 3-4, (2020)",
                                      "World Health Organization, Report on health, (2019)"))
  expect_equal(works$citations, c(3, 3, 1, 1))
  expect_equal(works$papers, c(3, 2, 1, 1))
  expect_equal(works$rank, c(1, 1, 3, 3))
  expect_equal(works$percent_papers, c(75, 50, 25, 25))
  expect_identical(works$first_author, c("KIM J", "SMITH J", "LEE A", NA))
  expect_equal(works$year, c(2018, 2001, 2020, 2019))
  # Every author of a work counts each appearance: KIM J and LEE A 3 (Learning networks) + 1 (Maps).
  expect_message(named <- as.data.frame(reference_ranking(toy_refs(), field = "author")), "1 of 4 distinct references name no author")
  expect_identical(named$author, c("KIM J", "LEE A", "SMITH J"))
  expect_equal(named$citations, c(4, 4, 3))
  expect_equal(named$references, c(2, 2, 1))
  expect_equal(named$papers, c(3, 3, 2))
  expect_equal(named$rank, c(1, 1, 3))
  # First authors only: KIM J leads Learning networks (3), LEE A leads Maps (1).
  first <- as.data.frame(quietly(reference_ranking(toy_refs(), field = "author", authors = "first")))
  expect_identical(first$author, c("KIM J", "SMITH J", "LEE A"))
  expect_equal(first$citations, c(3, 3, 1))
  expect_equal(first$papers, c(3, 2, 1))
  # Sources: J X holds Old work (3) and Maps (1), in papers 1, 2 and 3; the report names none.
  expect_message(sources <- as.data.frame(reference_ranking(toy_refs(), field = "source")), "1 of 4 distinct references name no source")
  expect_identical(sources$source, c("J X", "J EDUC"))
  expect_equal(sources$citations, c(4, 3))
  expect_equal(sources$references, c(2, 1))
  expect_equal(sources$papers, c(3, 3))
})

test_that("a work written in other capitals or spacing is one work, shown as written most often", {
  papers <- data.frame(references = c("Lee A., Maps, J X, 1, (2020)", "LEE A., MAPS, J X, 1, (2020)",
                                      "Lee  A.,  Maps, J X, 1, (2020)", "Lee A., Maps, J X, 1, (2020)"))
  works <- as.data.frame(quietly(reference_ranking(papers)))
  expect_identical(works$reference, "Lee A., Maps, J X, 1, (2020)")
  expect_equal(c(works$citations, works$papers), c(4, 4))
  # On a tie the first spelling in code-point order is shown, whatever the order of the papers.
  tie <- data.frame(references = c("lee a., maps, (2020)", "LEE A., MAPS, (2020)"))
  expect_identical(as.data.frame(quietly(reference_ranking(tie)))$reference, "LEE A., MAPS, (2020)")
  expect_identical(as.data.frame(quietly(reference_ranking(tie[2:1, , drop = FALSE])))$reference, "LEE A., MAPS, (2020)")
})

test_that("the authors and sources tables always have their columns", {
  # Regression: when each source held one work, in the order of the works, `references` was dropped.
  papers <- data.frame(references = c("Lee A., T1, J One, 1, pp. 1-9, (2001); Kim J., T2, J Two, 2, pp. 3-4, (2005)",
                                      "Lee A., T1, J One, 1, pp. 1-9, (2001)"))
  columns <- c("rank", "citations", "references", "papers", "percent_papers")
  sources <- as.data.frame(quietly(reference_ranking(papers, field = "source")))
  expect_identical(names(sources), append(columns, "source", after = 1L))
  expect_equal(sources$references, c(1, 1))
  named <- as.data.frame(quietly(reference_ranking(papers, field = "author")))
  expect_identical(names(named), append(columns, "author", after = 1L))
  first <- as.data.frame(quietly(reference_ranking(papers, field = "author", authors = "first")))
  expect_identical(names(first), append(columns, "author", after = 1L))
  works <- as.data.frame(quietly(reference_ranking(papers)))
  expect_identical(names(works), c("rank", "reference", "first_author", "year", "doi", "citations", "papers",
                                   "percent_papers"))
})

test_that("typographic forms of one sign do not split a work", {
  # Regression (learning analytics data): "Let\u2019s not forget" and "Let's not forget" were ranked 6th and 10th
  # as two works.
  papers <- data.frame(references = c("Gasevic D., Let\u2019s not forget, TechTrends, 59, pp. 64\u201371, (2015)",
                                      "Gasevic D., Let's not forget, TechTrends, 59, pp. 64-71, (2015)",
                                      "Gasevic D., Let\u2019s not forget, TechTrends, 59, pp. 64\u201371, (2015)"))
  works <- as.data.frame(quietly(reference_ranking(papers)))
  expect_identical(works$reference, "Gasevic D., Let\u2019s not forget, TechTrends, 59, pp. 64\u201371, (2015)")
  expect_equal(works$citations, 3)
})

test_that("a source is one source however its signs are written, and a source needs a letter", {
  # Regression (learning analytics data): "COMPUT. EDUC." and "COMPUT. EDUC", "THE INTERNET AND HIGHER
  # EDUCATION" and "INTERNET AND HIGHER EDUCATION" were counted apart; "-1" and "(" were sources.
  papers <- data.frame(references = c(
    "Lee A., T1, Comput. Educ., 1, pp. 1-9, (2001); Kim J., T2, The Internet and Higher Education, 2, pp. 3-4, (2005)",
    "Lee A., T3, Comput. Educ, 1, pp. 1-9, (2002); Kim J., T4, Internet and Higher Education, 3, pp. 3-4, (2006)",
    "Lee A., T5, Comput. Educ., 2, pp. 1-9, (2003); Park S., T6, Technology & Society, 4, pp. 5-6, (2008)",
    "Park S., T7, Technology and Society, 5, pp. 1-2, (2009); Cho M., T8, -1, 6, pp. 1-2, (2010)"))
  expect_message(sources <- as.data.frame(reference_ranking(papers, field = "source")), "1 of 8 distinct references name no source")
  # Hand count: Comput. Educ 3 works in 3 papers (shown as written twice); the Internet journal 2; Technology 2.
  expect_identical(sources$source, c("COMPUT. EDUC.", "INTERNET AND HIGHER EDUCATION", "TECHNOLOGY & SOCIETY"))
  expect_equal(sources$citations, c(3, 2, 2))
  expect_equal(sources$references, c(3, 2, 2))
  expect_equal(sources$papers, c(3, 2, 2))
  # `remove` reads a source by the same key.
  kept <- as.data.frame(quietly(reference_ranking(papers, field = "source", remove = c("Comput Educ", "the internet & higher education"))))
  expect_identical(kept$source, "TECHNOLOGY & SOCIETY")
})

test_that("a piece with no comma or no word is no work: it is left out and counted", {
  # Regression: "(2017)" alone ranked first in real Scopus data, as one work cited by many papers;
  # "NO TITLE CAPTURED" and DOI ends cut at their ";" ("2-Q") ranked first in Web of Science data.
  papers <- data.frame(references = c("(2017); Lee A., Maps, J X, 1, (2020)", "(2017); (2018)"))
  expect_message(works <- as.data.frame(reference_ranking(papers)),
                 "2 pieces name no work \\(no comma or no word\\), such as \"\\(2017\\)\" \\(3 appearances\\)")
  expect_identical(works$reference, "Lee A., Maps, J X, 1, (2020)")
  # The papers with references are still both papers: the share is of 2.
  expect_equal(works$percent_papers, 50)
  expect_error(quietly(reference_ranking(data.frame(references = "(2017); (2018)"))), class = "scientometrics_bad_input")
  wos <- data.frame(CR = c("NO TITLE CAPTURED;SMALL H, 1973, J AM SOC INFORM SCI, V24, P265, DOI 10.1002/(SICI)1;2-Q",
                           "NO TITLE CAPTURED;SMALL H, 1973, J AM SOC INFORM SCI, V24, P265"))
  expect_identical(as.data.frame(quietly(reference_ranking(wos)))$reference,
                   c("SMALL H, 1973, J AM SOC INFORM SCI, V24, P265",
                     "SMALL H, 1973, J AM SOC INFORM SCI, V24, P265, DOI 10.1002/(SICI)1"))
  # Work identifiers have no comma (and a Lens ID no letter) but are references.
  ids <- data.frame(references = c("W2162700863; 000-111-222-333-444", "W2162700863; pub.1036213147"))
  ided <- as.data.frame(quietly(reference_ranking(ids)))
  expect_identical(ided$reference, c("W2162700863", "000-111-222-333-444", "pub.1036213147"))
  expect_equal(ided$citations, c(2, 1, 1))
})

test_that("the authors of a reference are read in each form, and a title is not taken for a name", {
  refs <- c("ABBASI, A., ALTMANN, J., HOSSAIN, L., IDENTIFYING EFFECTS (2011) JOURNAL OF INFORMETRICS, 5 (4), PP. 594-607",
            "Annau Z., Kamin L., The conditioned emotional response as a function of intensity of the US, J X, 1, (1961)",
            "de Jong P.F., van der Kolk B.A., Trauma, J Y, 2, (2000)",
            "TIJSSEN RJW, 2001, RES POLICY, V1, P1",
            "SMITH J., RISK AND RESILIENCE AMONG ADULTS WITH LD, J Z, 3, (2004)",
            "MCLEOD P, BROWN K, METHODS, (2010)",
            "Kim J., et al., Title, J, 1, (2001)",
            "World Health Organization, Report, (2019)",
            "VAN ECK, N.J., WALTMAN, L., VISUALIZING NETWORKS (2014) SPRINGER, PP. 285-320",
            "HARZING A-W, 2010, PUBLISH PERISH BOOK",
            "PORTER A.L, 2005, RES POLICY, V1, P1")
  read <- .ct_reference_authors(refs)
  # Hand-read: the older Scopus form joins "ABBASI, A."; a title ending in "US" or "LD" is no name;
  # particles in lower case belong to the family name; three Web of Science initials are a name.
  # Regression: "VAN ECK, N.J." was read as VAN with initials ECK, and the names after it were lost;
  # hyphenated initials without stops ("A-W") and a last initial without its stop ("A.L") were no name.
  # Each initial is a letter of its own (2026-11-30, Codex C3: "Smith A.B." and "Smith AB" were two names; the
  # spaced form is bibliometrix's for "SMITH A.B.").
  expect_identical(read$author, c("ABBASI A", "ALTMANN J", "HOSSAIN L", "ANNAU Z", "KAMIN L", "DE JONG P F",
                                  "VAN DER KOLK B A", "TIJSSEN R J W", "SMITH J", "MCLEOD P", "BROWN K", "KIM J",
                                  "VAN ECK N J", "WALTMAN L", "HARZING A W", "PORTER A L"))
  expect_equal(read$reference, c(1, 1, 1, 2, 2, 3, 3, 4, 5, 6, 6, 7, 9, 9, 10, 11))
  # Regression: the older Scopus form named no author at all before.
  named <- as.data.frame(quietly(reference_ranking(data.frame(CR = refs[1]), field = "author")))
  expect_identical(named$author, c("ABBASI A", "ALTMANN J", "HOSSAIN L"))
  expect_identical(nrow(.ct_reference_authors(character())), 0L)
})

test_that("reference_ranking() refuses bad input with one classed error", {
  bad <- \(...) expect_error(reference_ranking(...), class = "scientometrics_bad_input")
  bad(toy_refs(), field = "journal")
  bad(toy_refs(), field = NA_character_)
  bad(toy_refs(), authors = "last")
  # `authors` only means something for the authors.
  bad(toy_refs(), authors = "first")
  bad(toy_refs(), field = "source", authors = "first")
  bad(toy_refs(), n = 0)
  bad(toy_refs(), n = 2.5)
  bad(toy_refs(), sep = "")
  bad(toy_refs(), span = c(2030, 2040))
  bad(toy_refs(), remove = 5)
  bad("not a data frame")
  # The column is named as the user's data names it.
  expect_error(reference_ranking(data.frame(year = 2020)), "`references`", class = "scientometrics_bad_input")
  expect_error(reference_ranking(data.frame(references = c(NA, " ; "))), "`references` holds no reference",
               class = "scientometrics_bad_input")
  expect_error(reference_ranking(data.frame(CR = NA_character_)), "`CR` holds no reference", class = "scientometrics_bad_input")
  expect_error(quietly(reference_ranking(toy_refs(), field = "author", remove = c("Kim J.", "lee a", "SMITH J"))),
               class = "scientometrics_bad_input")
})

test_that("remove reads each value as the field writes it", {
  # "Smith J." is the name SMITH J; a work is matched whatever its capitals.
  named <- as.data.frame(quietly(reference_ranking(toy_refs(), field = "author", remove = "Smith J.")))
  expect_identical(named$author, c("KIM J", "LEE A"))
  works <- as.data.frame(quietly(reference_ranking(toy_refs(), remove = "SMITH J., OLD WORK, J X, 5, PP. 1-2, (2001)")))
  expect_false(any(grepl("Old work", works$reference)))
  expect_equal(nrow(works), 3)
})

test_that("reference_ranking() holds its invariants: order of papers, bounds, first author within all", {
  papers <- toy_refs()
  set.seed(11)
  shuffled <- papers[sample(nrow(papers)), , drop = FALSE]
  invisible(lapply(c("article", "author", "source"), \(field) {
    table <- as.data.frame(quietly(reference_ranking(papers, field = field, n = Inf)))
    expect_identical(as.data.frame(quietly(reference_ranking(shuffled, field = field, n = Inf))), table)
    expect_true(all(table$citations >= table$papers))
    expect_true(all(table$percent_papers <= 100 & table$percent_papers > 0))
    expect_identical(table$rank, sort(table$rank))
  }))
  # Every appearance with a word is counted once among the works: 8 of the 9 pieces.
  expect_equal(sum(as.data.frame(quietly(reference_ranking(papers, n = Inf)))$citations), 8)
  all_authors <- as.data.frame(quietly(reference_ranking(cites(), field = "author", n = Inf)))
  first <- as.data.frame(quietly(reference_ranking(cites(), field = "author", authors = "first", n = Inf)))
  at <- match(first$author, all_authors$author)
  expect_false(anyNA(at))
  expect_true(all(first$citations <= all_authors$citations[at] & first$papers <= all_authors$papers[at]))
  # `n` keeps the first rows of the full table.
  expect_identical(as.data.frame(quietly(reference_ranking(papers, n = 2))),
                   utils::head(as.data.frame(quietly(reference_ranking(papers, n = Inf))), 2L))
})

test_that("reference_ranking() equals bibliometrix::citations() on bibliometrix's own Scopus and WoS data", {
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("bibliometrixData")
  # bibliometrix keeps trailing spaces and runs of spaces: its counts are summed by our key first.
  same_counts <- function(M) {
    theirs <- bibliometrix::citations(M, field = "article")$Cited
    theirs <- tapply(as.vector(theirs), .cr_key(trimws(names(theirs))), sum)
    ours <- as.data.frame(quietly(reference_ranking(M, n = Inf)))
    ours <- stats::setNames(ours$citations, .cr_key(ours$reference))
    shared <- intersect(names(theirs), names(ours))
    # The works only here are references whose title holds ";", which bibliometrix cuts in two, and references
    # without a comma that name a work (a year and a word), which bibliometrix drops (Codex C4).
    only_here <- setdiff(names(ours), shared)
    expect_true(all(grepl(";", only_here, fixed = TRUE) | !grepl(",", only_here, fixed = TRUE)))
    expect_equal(unname(ours[shared]), as.vector(theirs[shared]))
    length(theirs) - length(shared)
  }
  # Scopus: ", 112", a piece with no word, is not counted here, and a Vancouver reference cut at its ";" (two pieces
  # there) is one work here: 3 bibliometrix works not here (run on the Mac with bibliometrix 5.5.0, 2026-11-30).
  expect_equal(same_counts(get(utils::data("scopusCollection", package = "bibliometrixData", envir = environment()))), 3)
  expect_equal(same_counts(get(utils::data("management", package = "bibliometrixData", envir = environment()))), 0)
})

# ---- reference_years ------------------------------------------------------------------

test_that("reference_years() counts the references by year and the deviation from the median", {
  spectrum <- quietly(reference_years(cites()))
  expect_named(spectrum, c("reference_years", "references"))
  years <- spectrum$reference_years
  # Every year from 2001 to 2022, the eleven appearances among them.
  expect_equal(years$year, 2001:2022)
  expect_equal(sum(years$references), 11)
  expect_equal(row_of(years, "year", 2010)$references, 3)
  # 2010: the window 2008-2012 is 0, 0, 3, 0, 0, median 0, deviation 3.
  expect_equal(row_of(years, "year", 2010)$deviation, 3)
  # 2001, first year, Tukey's end rule: median(3, m2, 3 m2 - 2 m3) with m2 = median(3, 0, 0) = 0,
  # m3 = median(3, 0, 0, 0, 0) = 0: median(3, 0, 0) = 0, deviation 3.
  expect_equal(row_of(years, "year", 2001)$deviation, 3)
  # 2021: 2020, 2021, 2022 are 1, 1, 1: median 1, deviation 0.
  expect_equal(row_of(years, "year", 2021)$deviation, 0)
  expect_identical(years$year[years$peak], c(2010L, 2018L))
  # Backward: 2001 pads its window with itself, (3, 3, 3, 3, 3), deviation 0; 2018: 2014-2018 is 0, 0, 0, 0, 2.
  backward <- quietly(reference_years(cites(), median_window = "backward"))$reference_years
  expect_equal(row_of(backward, "year", 2001)$deviation, 0)
  expect_equal(row_of(backward, "year", 2018)$deviation, 2)
  # The medians on a busier series 1, 5, 2, 8, 3, 9, 4: centered, year 3 is median(1, 5, 2, 8, 3) = 3,
  # year 4 median(5, 2, 8, 3, 9) = 5, year 5 median(2, 8, 3, 9, 4) = 4; backward, year 5 is
  # median(1, 5, 2, 8, 3) = 3 and year 2 median(1, 1, 1, 1, 5) = 1, the first year standing in.
  busy <- c(1, 5, 2, 8, 3, 9, 4)
  expect_equal(.ct_medians(busy, "centered")[3:5], c(3, 5, 4))
  expect_equal(.ct_medians(busy, "backward")[c(2, 5)], c(1, 3))
  # The references of each year.
  expect_equal(row_of(spectrum$references, "year", 2001)$citations, 3)
  # A span of cited years keeps those rows and the medians the whole series gave.
  cut <- quietly(reference_years(cites(), cited_span = c(2005, 2019)))$reference_years
  expect_equal(cut$year, 2005:2019)
  expect_equal(cut$deviation, years$deviation[years$year %in% 2005:2019])
  expect_message(reference_years(data.frame(CR = "SMITH J., OLD WORK; KIM J., NEW, (2010)")), "1 of 2 references have no year")
  expect_error(reference_years(cites(), cited_span = c(2020, 2001)), class = "scientometrics_bad_input")
  expect_error(reference_years(data.frame(CR = "SMITH J., OLD WORK")), class = "scientometrics_bad_input")
  expect_error(reference_years(cites(), cited_span = c(1800, 1900)), class = "scientometrics_bad_input")
})

test_that("reference_years() equals bibliometrix::rpys() on the same references", {
  skip_if_not_installed("bibliometrix")
  M <- cites()
  theirs <- bibliometrix::rpys(M, timespan = c(2001, 2022), graph = FALSE)$rpysTable
  centered <- quietly(reference_years(M))$reference_years
  backward <- quietly(reference_years(M, median_window = "backward"))$reference_years
  expect_equal(centered$year, theirs$Year)
  expect_equal(centered$references, theirs$Citations)
  expect_equal(centered$deviation, theirs$diffMedian2, tolerance = sqrt(.Machine$double.eps))
  expect_equal(backward$deviation, theirs$diffMedian5, tolerance = sqrt(.Machine$double.eps))
})

# ---- match_references -------------------------------------------------------------------

test_that("reference_match() links the references to the papers they cite, and says how", {
  expect_message(links <- reference_match(cites()), "5 of 11 references")
  expect_named(links, c("matches", "matching"))
  matched <- links$matches
  # Paper 2 cites paper 1 by title; paper 3 cites paper 1 by title and paper 2 by DOI; paper 4 cites
  # paper 3 by title, its first author's accent folded (KONIG J. is KOENIG J); paper 4's reference to
  # itself is left out.
  expect_identical(paste(matched$citing, "->", matched$cited, matched$rule),
                   c("LEE A, 2020, J B -> KIM J, 2018, J A title",
                     "KOENIG J, 2021, J C -> KIM J, 2018, J A title",
                     "KOENIG J, 2021, J C -> LEE A, 2020, J B doi",
                     "CHO M, 2022, J D -> KOENIG J, 2021, J C title"))
  summary <- links$matching
  # Eleven references: 1 by DOI, 4 by title (one of them only to its own paper), 6 by none.
  expect_identical(summary$rule, c("doi", "title", "none"))
  expect_equal(summary$references, c(1, 4, 6))
  expect_equal(summary$own_paper, c(0, 1, 0))
  expect_equal(sum(summary$percent_references), 100)
  # By title alone the DOI link is lost.
  title_only <- quietly(reference_match(cites(), by = "title"))
  expect_equal(nrow(title_only$matches), 3)
  expect_false(any(title_only$matches$rule == "doi"))
  # The order of the papers changes no link.
  reversed <- quietly(reference_match(cites()[4:1, ]))$matches
  expect_setequal(paste(reversed$citing, reversed$cited), paste(matched$citing, matched$cited))
  expect_error(reference_match(cites(), by = "isbn"), class = "scientometrics_bad_input")
  expect_error(reference_match(cites(), id = "nothing"), class = "scientometrics_bad_input")
  twice <- cites()
  twice$SR[2] <- twice$SR[1]
  expect_error(reference_match(twice), class = "scientometrics_bad_input")
})

test_that("a title is matched as whole words and a reference to several papers points to each", {
  papers <- data.frame(SR = c("A", "B", "C"), AU = c("KIM J", "KIM J", "LEE A"), TI = c("NETWORKS", "NETWORKS", "NET"),
                       PY = c(2018, 2018, 2018),
                       CR = c(NA, NA, "KIM J., NETWORKS, J A, (2018); LEE A., NETWORKS OF NETS, (2018)"))
  expect_message(links <- reference_match(papers), "1 point to several papers")
  # KIM J., NETWORKS (2018) is the title of A and of B; NET is not a word of NETWORKS OF NETS.
  expect_identical(links$matches$cited, c("A", "B"))
  expect_equal(links$matches$candidates, c(2, 2))
  expect_equal(links$matching$several_papers, c(0, 1, 0))
})

# ---- local_citations_of and historiograph_of ---------------------------------------------

test_that("citation_local() returns bibnets' scores, and the scores of the authors", {
  skip_if_not_installed("bibnets")
  scores <- quietly(citation_local(cites()))
  expect_named(scores, c("local_citations", "authors", "matching"))
  lcs <- scores$local_citations
  # Paper 1 is cited by papers 2 and 3, paper 2 by paper 3, paper 3 by paper 4.
  expect_equal(lcs$lcs[match(cites()$SR, lcs$id)], c(2, 1, 1, 0))
  expect_equal(lcs$gcs[match(cites()$SR, lcs$id)], c(10, 4, 0, 1))
  # KIM J and LEE A wrote papers 1 and 2: 2 + 1 each.
  authors <- scores$authors
  expect_equal(row_of(authors, "author", "KIM J")$local_citations, 3)
  expect_equal(row_of(authors, "author", "CHO M")$local_citations, 0)
  # The table is bibnets' own, on the papers with the identifiers of the papers they cite.
  handed <- data.frame(id = cites()$SR, stringsAsFactors = FALSE)
  handed$references <- list(character(), "KIM J, 2018, J A", c("KIM J, 2018, J A", "LEE A, 2020, J B"),
                            "KOENIG J, 2021, J C")
  handed$year <- as.integer(cites()$PY)
  handed$title <- cites()$TI
  handed$journal <- cites()$SO
  handed$doi <- cites()$DI
  handed$cited_by_count <- cites()$TC
  expect_identical(lcs, bibnets::local_citations(handed))
  # A tidy bibliography gives the same scores, by its own identifiers.
  tidy <- quietly(data_tidy(cites()))
  tidy$id <- paste0("P", 1:4)
  expect_equal(quietly(citation_local(tidy))$local_citations$lcs, lcs$lcs)
  expect_error(citation_local(cites(), by = "isbn"), class = "scientometrics_bad_input")
  expect_error(citation_local(cites(), references = "nothing"), class = "scientometrics_bad_input")
})

test_that("citation_local() equals bibliometrix::localCitations() but for the accent bibliometrix misses", {
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("bibnets")
  M <- cites()
  M$SR_FULL <- M$SR
  M$DE <- NA
  M$ID <- NA
  theirs <- bibliometrix::localCitations(M)$Papers
  ours <- quietly(citation_local(M, by = "title"))$local_citations
  # bibliometrix compares KONIG with the accented KONIG letter by letter and misses paper 4's citation of paper 3.
  expect_equal(theirs$LCS[match(M$SR, theirs$Paper)], c(2, 0, 0, 0))
  expect_equal(ours$lcs[match(M$SR, ours$id)], c(2, 0, 1, 0))
})

test_that("citation_historiograph() returns bibnets' nodes and edges", {
  skip_if_not_installed("bibnets")
  history <- quietly(citation_historiograph(cites(), n = 2, outside = FALSE))
  expect_named(history, c("historiograph", "edges", "matching"))
  # The two most locally cited: paper 1 (2), then paper 2 (1, before paper 3 in the data).
  expect_identical(history$historiograph$id, c("KIM J, 2018, J A", "LEE A, 2020, J B"))
  # Three citations reach them: 2 -> 1, 3 -> 1, 3 -> 2.
  expect_equal(nrow(history$edges), 3)
  expect_true(all(history$edges$year_from >= history$edges$year_to))
  # min_lcs = 2 keeps paper 1 alone.
  expect_equal(nrow(quietly(citation_historiograph(cites(), min_lcs = 2, outside = FALSE))$historiograph), 1)
})

# ---- figures ------------------------------------------------------------------------------

test_that("every result of the citations has a figure", {
  built <- \(x) inherits(ggplot2::ggplot_build(plot(x)), "ggplot_built")
  expect_true(built(quietly(author_production(cites(), current_year = 2025))))
  expect_true(built(quietly(reference_ranking(cites()))))
  expect_true(built(quietly(reference_ranking(cites(), field = "author"))))
  # Regression: the figure of the sources looked for a column `author` and failed.
  expect_true(built(quietly(reference_ranking(cites(), field = "source"))))
  expect_true(built(quietly(reference_years(cites()))))
  skip_if_not_installed("bibnets")
  expect_true(built(quietly(citation_local(cites()))))
  expect_true(built(quietly(citation_historiograph(cites(), outside = FALSE))))
})

test_that("the spectrum names at most five peaks, never two years on top of each other", {
  # Peaks every other year from 1950 to 2020: the five highest are named, each a 25th of the
  # 71 years (2.84) or more from a higher one.
  years <- 1950:2020
  counts <- ifelse(years %% 2 == 0, 30 + (years - 1950), 1)
  cr <- unlist(Map(\(year, n) rep(sprintf("SMITH J., WORK, (%d)", year), n), years, counts))
  spectrum <- quietly(reference_years(data.frame(CR = paste(cr, collapse = "; "), PY = 2021)))
  layers <- ggplot2::ggplot_build(plot(spectrum))$data
  named <- layers[[which(vapply(layers, \(layer) "label" %in% names(layer), logical(1)))]]
  expect_lte(nrow(named), 5L)
  expect_gte(min(diff(sort(as.numeric(named$label)))), 71 / 25)
})

test_that("the historiograph sets each work on a level of its own, with its name on it", {
  skip_if_not_installed("bibnets")
  layers <- ggplot2::ggplot_build(plot(quietly(citation_historiograph(cites(), outside = FALSE))))$data
  named <- layers[[which(vapply(layers, \(layer) "label" %in% names(layer), logical(1)))]]
  # Three papers, three levels; each named by the family name of its first author and its year.
  expect_setequal(named$y, 1:3)
  expect_setequal(named$label, c("Kim, 2018", "Lee, 2020", "Koenig, 2021"))
})

test_that("the levels of the historiograph are one each, whatever the order of the works", {
  ids <- c("a", "b", "c", "d", "e")
  level <- .ch_levels(ids, from = c("b", "c", "d", "e"), to = c("a", "a", "b", "b"), cited = c(9, 5, 2, 2, 1))
  expect_setequal(level, 1:5)
  # The same works given in another order have the same levels.
  turned <- .ch_levels(rev(ids), from = c("e", "d", "c", "b"), to = c("b", "b", "a", "a"), cited = rev(c(9, 5, 2, 2, 1)))
  expect_identical(turned, rev(level))
  expect_identical(.ch_levels("a", character(), character(), 1), 1L)
})

test_that("citation_historiograph() keeps the most cited works outside the data by default", {
  skip_if_not_installed("bibnets")
  skip_if(!"outside" %in% names(formals(bibnets::historiograph)), "bibnets without `outside`")
  papers <- data.frame(
    SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
    AU = c("KIM J", "LEE A", "CHO M"), TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
    PY = c(2018, 2020, 2021),
    CR = c("ROOT A., THE FOUNDING WORK, OLD J, 1, pp. 33-35, (2006)",
           "ROOT A., THE FOUNDING WORK, OLD J, 1, pp. 33-35, (2006); KIM J., LEARNING NETWORKS, J A, 3, (2018)",
           "ROOT A., THE FOUNDING WORK, OLD J, 1, pp. 33-35, (2006); KIM J., LEARNING NETWORKS, J A, (2018)"),
    stringsAsFactors = FALSE
  )
  history <- quietly(citation_historiograph(papers))
  nodes <- get_results(history, "historiograph")
  # Hand count: the founding work is cited by all 3 papers and is not in the data; paper 1 by 2.
  expect_equal(nodes$lcs, c(3, 2))
  expect_identical(nodes$in_data, c(FALSE, TRUE))
  expect_equal(nodes$year, c(2006, 2018))
  expect_identical(unname(attr(history, "describe")$labels), c("Root, 2006", "Kim, 2018"))
  # The papers of the data alone: paper 1 only, as before.
  inside <- get_results(quietly(citation_historiograph(papers, outside = FALSE)), "historiograph")
  expect_identical(inside$id, "KIM J, 2018, J A")
  # A work outside the data and outside `cited_span` is left out.
  late <- get_results(quietly(citation_historiograph(papers, cited_span = c(2010, 2026))), "historiograph")
  expect_identical(late$id, "KIM J, 2018, J A")
  expect_true(inherits(ggplot2::ggplot_build(plot(history)), "ggplot_built"))
  bad <- \(...) expect_error(quietly(citation_historiograph(papers, ...)), class = "scientometrics_bad_input")
  bad(outside = NA)
  bad(fetch = "yes")
  bad(cited_span = 2010)
  # Asking OpenAlex needs data that came from OpenAlex.
  bad(fetch = TRUE)
})

test_that("the source of a reference is read from each of its forms", {
  refs <- c("Lee A., Kim J., The dropout process, Teachers College Record, 103, 5, pp. 760-822, (2001)",
            "Baeten M., Effects of learning environments, a study, British Journal of Psychology, 83, pp. 484-501, (2013)",
            "Diagnostic and statistical manual of mental disorders: DSM-5, (2013)",
            "SMITH J, 2001, J APPL PSYCHOL, V12, P1",
            "SMITH, J., A TITLE (2001) JOURNAL OF X, 12, PP. 1-10")
  # Hand-read: the part before the volume; none for a book; the part after the year in the two older forms.
  expect_identical(.rf_source(refs), c("TEACHERS COLLEGE RECORD", "BRITISH JOURNAL OF PSYCHOLOGY", NA,
                                       "J APPL PSYCHOL", "JOURNAL OF X"))
})

test_that("reference_ranking(field = \"source\") counts the sources the references cite", {
  papers <- data.frame(CR = c("Lee A., T1, J One, 1, pp. 1-9, (2001); Kim J., T2, J One, 2, pp. 3-4, (2005)",
                              "Lee A., T1, J One, 1, pp. 1-9, (2001); Park S., T3, J Two, 3, pp. 5-6, (2008)",
                              "A manual, (2013)"),
                       PY = 2010:2012, stringsAsFactors = FALSE)
  expect_message(sources <- reference_ranking(papers, field = "source"), "1 of 4 distinct references name no source")
  table <- sources[[1]]
  # J One: three references in two papers, two distinct references; J Two: one.
  expect_identical(table$source, c("J ONE", "J TWO"))
  expect_equal(table$citations, c(3, 1))
  expect_equal(table$papers, c(2, 1))
  expect_equal(table$references, c(2, 1))
})


# ---- Codex review of 2026-11-30: splitting, authors, sources, identifiers, matching -------------

test_that("a Vancouver reference and a title holding \";\" are not cut (Codex C4, review A)", {
  cells <- c("Lee A. Title one. J Med. 2001;1(2):1-9.; Kim B. Title two. Ann Rev. 2003 Jan;5:7-8.",
             "Smith J., Research; a history, J X, 1, (2020); Smith J., Some report; (2017)",
             "SMITH J, 2001, J X, V1, P2; (2017)")
  split <- .ct_split(cells, ";")
  # Hand-cut: two Vancouver references in paper 1, each with its volume and pages; in paper 2 the title holding
  # ";" is one reference, while "(2017)" after a reference without a year stays a piece of its own (a year
  # alone); in paper 3 a Web of Science reference has its year, so "(2017)" is not its rest.
  expect_identical(split$paper, c(1L, 1L, 2L, 2L, 2L, 3L, 3L))
  expect_identical(split$reference[1:3], c("Lee A. Title one. J Med. 2001;1(2):1-9.",
                                           "Kim B. Title two. Ann Rev. 2003 Jan;5:7-8.",
                                           "Smith J., Research; a history, J X, 1, (2020)"))
  expect_identical(split$reference[5], "(2017)")
  # The Vancouver reference keeps its year and page when read whole (it was two undated pieces before).
  parsed <- .rf_parse(split$reference[1])
  expect_identical(c(parsed$year, as.integer(parsed$page)), c(2001L, 1L))
  # Scopus's newer form (";" between the authors of a reference) is cut at its years, as the readers cut it.
  newer <- .ct_split("Kim J.; Lee A., A title, J X, 1, pp. 1-9, (2001); Park S., B, J Y, 2, (2002)", ";")
  expect_identical(newer$reference, c("Kim J., Lee A., A title, J X, 1, pp. 1-9, (2001)", "Park S., B, J Y, 2, (2002)"))
  # Property: lists of references that each end with their year, or a year alone, are cut at every ";".
  pool <- c("SAQR M., NETWORKS, PLOS ONE, 5, (2019)", "(2020)", "UNESCO, EDUCATION: FROM DISRUPTION TO RECOVERY, (2020)",
            "MCLEOD P, STEINERT Y, FACULTY DEVELOPMENT, MED TEACH, 30, (2008)", "BROWN T, 2018, J EDUC RES, V10, P55",
            "Ajzen I. The theory of planned behavior. Organ Behav. 1991,50(2):179-211.")
  set.seed(11)
  drawn <- replicate(80L, sample(pool, sample.int(6L, 1L), replace = TRUE), simplify = FALSE)
  random <- .ct_split(vapply(drawn, paste, character(1), collapse = "; "), ";")
  expect_identical(random$reference, unlist(drawn))
  # A free-text reference (no comma) names a work: it is counted, not dropped as a fragment.
  vancouver <- data.frame(references = c("Lee A. Title one. J Med. 2001;1(2):1-9.", "Lee A. Title one. J Med. 2001;1(2):1-9."))
  works <- as.data.frame(quietly(reference_ranking(vancouver)))
  expect_identical(c(works$reference, works$first_author), c("Lee A. Title one. J Med. 2001;1(2):1-9.", "LEE A"))
  expect_equal(c(works$year, works$citations, works$papers), c(2001, 2, 2))
})

test_that("a work identifier written two ways is one work; a bare number is a fragment (Codex C1)", {
  ids <- data.frame(references = c("W1234; https://openalex.org/W1234; pmid 123", "PMID: 123; 12345"))
  expect_message(works <- as.data.frame(reference_ranking(ids)), "such as \"12345\"")
  # Hand-counted: W1234 twice in paper 1; PMID 123 once in each paper; 12345 left out.
  expect_equal(nrow(works), 2L)
  expect_equal(works$citations[order(works$reference)], c(2, 2))
  expect_equal(works$papers[order(works$reference)], c(2, 1))
})

test_that("the share of papers counts the papers with a reference piece (Codex C2, stated)", {
  # Paper 1 lists one work three times; paper 2 has only "(2017)"; paper 3 has no references. The papers with
  # references are papers 1 and 2: the work's share is 1 of 2.
  three <- data.frame(references = c("Lee A., Maps, J X, 1, (2020); Lee A., Maps, J X, 1, (2020); LEE A., MAPS, J X, 1, (2020)",
                                     "(2017)", NA))
  works <- as.data.frame(quietly(reference_ranking(three)))
  expect_equal(c(works$citations, works$papers, works$percent_papers), c(3, 1, 50))
})

test_that("a title or source shaped like a name ends the authors, and one name is one name (Codex C3)", {
  refs <- c("Smith A.B., Lee C., Health Education UK, Journal A, 1, (2001)", "Smith AB, Other work, J B, 2, (2002)",
            "SMITH A. B., THIRD WORK, J C, 3, (2003)", "Siemens G, Gasevic D., Guest editorial, J D, 4, (2012)",
            "Ajzen I, Fishbein M. Understanding attitudes. Prentice Hall. 1980.")
  read <- .ct_reference_authors(refs)
  # Hand-read: the first author has stops, so "Health Education UK" (no stops) is no name and ends the authors;
  # a list without stops may end with one ("Gasevic D."); the Vancouver names end at their stop.
  expect_identical(read$author, c("SMITH A B", "LEE C", "SMITH A B", "SMITH A B", "SIEMENS G", "GASEVIC D", "AJZEN I",
                                  "FISHBEIN M"))
  expect_equal(read$reference, c(1, 1, 2, 3, 4, 4, 5, 5))
  authors <- as.data.frame(quietly(reference_ranking(data.frame(references = paste(refs[1:3], collapse = "; ")),
                                                    field = "author", authors = "first")))
  # Three references by SMITH A B, written three ways; no HEALTH EDUCATION UK or JOURNAL A.
  expect_identical(authors$author, "SMITH A B")
  expect_equal(c(authors$citations, authors$references), c(3, 3))
  # `remove` reads a name the same way.
  kept <- as.data.frame(quietly(reference_ranking(data.frame(references = paste(refs[1:3], collapse = "; ")),
                                                 field = "author", remove = "Smith A. B.")))
  expect_identical(kept$author, "LEE C")
  expect_identical(.ct_author_key(c("Smith A.B.", "SMITH AB", "Lopez-Pernas S.", "Dubois J.-L.", "World Health Organization")),
                   c("SMITH A B", "SMITH A B", "LOPEZ PERNAS S", "DUBOIS J L", "WORLD HEALTH ORGANIZATION"))
})

test_that("a DOI ending in a balanced bracket keeps it (Codex C5)", {
  parsed <- .rf_parse(c("SMITH J, 2000, JOURNAL, V1, P1, DOI 10.1234/foo(bar)",
                        "Lee A., T, J, 1, (2001), DOI 10.1234/foo(bar)).",
                        "Ajzen I. Title. J. 1991;50(2):179-211. doi: 10.1016/0749-5978(91)90020-T.",
                        "(see 10.1234/abc)"))
  expect_identical(parsed$doi, c("10.1234/FOO(BAR)", "10.1234/FOO(BAR)", "10.1016/0749-5978(91)90020-T", "10.1234/ABC"))
  works <- as.data.frame(quietly(reference_ranking(data.frame(references = "SMITH J, 2000, JOURNAL, V1, P1, DOI 10.1234/foo(bar)"))))
  expect_identical(works$doi, "10.1234/FOO(BAR)")
})

test_that("sources: pages in any case, a source with no volume when it is a known source (Codex C4, N1)", {
  refs <- c("Smith J., A title, ACM, PP. 1-9, (2020)", "Smith J., A title, ACM, pp. 1-9, (2020)",
            "Kim J., A study, Journal of Learning Analytics, 3, pp. 1-9, (2016)",
            "Lee A., Another study, Journal of Learning Analytics, (2025)",
            "Bransford J., How people learn: Brain, mind, experience, and school, (1999)",
            "Ko C., T3, 123, 4, pp. 1, (2003)")
  # Hand-read: "PP." and "pp." alike; the journal without a volume is a source other references name with their
  # numbers; "and school" is not (the end of a title); "123" has no letter.
  expect_identical(.ct_sources(refs), c("ACM", "ACM", "JOURNAL OF LEARNING ANALYTICS", "JOURNAL OF LEARNING ANALYTICS",
                                        NA, NA))
  expect_identical(.rf_source(refs[4]), NA_character_)
})

test_that("a title is the reference's title, a stated DOI is respected, the longest title wins (Codex D4)", {
  papers <- data.frame(id = c("A", "B", "C", "D"), authors = c("Smith J.", "Smith J.", "Lee K.", "Lee K."),
                       title = c("Attention", "Attention in classrooms", "Citing", "Learning analytics"),
                       year = c(2001, 2001, 2005, 2001), doi = c("10.1234/a", "10.1234/b", NA, NA),
                       references = c(NA, NA, "Smith J., Attention in classrooms, J X, 1, pp. 1-9, (2001), DOI 10.1234/c",
                                      NA))
  # The reproduced case: one reference with a third DOI matched both papers. Now none: "Attention" is one word of
  # three of the part, and "Attention in classrooms" has another DOI.
  expect_equal(nrow(quietly(reference_match(papers))$matches), 0L)
  # Without the DOI the reference points to B alone.
  papers$references[3] <- "Smith J., Attention in classrooms, J X, 1, pp. 1-9, (2001)"
  expect_identical(quietly(reference_match(papers))$matches$cited, "B")
  # A title with a subtitle is longer than "Attention" (1 word of 3 of the part): no match.
  papers$references[3] <- "Smith J., Attention: a review, J X, 1, pp. 1-9, (2001)"
  expect_equal(nrow(quietly(reference_match(papers))$matches), 0L)
  # Two titles over half of the part: the longer one is the reference's.
  two <- data.frame(id = c("S", "L", "C"), authors = c("Kim J.", "Kim J.", "Cho M."),
                    title = c("Learning analytics dashboards", "Learning analytics dashboards in schools", "C"),
                    year = c(2010, 2010, 2012),
                    references = c(NA, NA, "Kim J., Learning analytics dashboards in schools, J Z, 2, (2010)"))
  # 3 of 5 and 5 of 5 words: both over half; the longer title wins, and nothing is ambiguous.
  expect_message(links <- reference_match(two), "0 point to several papers")
  expect_identical(links$matches$cited, "L")
  expect_equal(links$matches$candidates, 1)
  # A short title inside a longer one is not that title (bibliometrix links it).
  papers$references[3] <- "Lee K., Social learning analytics: Navigating the changing settings of higher education, J Y, 9, (2001)"
  expect_equal(nrow(quietly(reference_match(papers))$matches), 0L)
  # Words a database writes around a title do not lose a match while the title is most of its part.
  papers$references[3] <- "Smith J., 2001 Attention in classrooms, J X, 1, pp. 1-9, (2001)"
  expect_identical(quietly(reference_match(papers))$matches$cited, "B")
  expect_equal(.ct_title_share(c("Smith J., Attention in classrooms, J X", "Smith J., Attention: a review, J X", "X"),
                               list("ATTENTION", "ATTENTION", "ATTENTION")), c(1 / 3, 1 / 3, 0))
})

# ---- Codex re-review of 2026-11-30: adversarial fixtures (X1-X10, N1-N2 of review A) ---------------

test_that("splitting joins only on local evidence: no swallowed references (Codex X1, X2, X3, N1, N2)", {
  count <- \(cells, sep = ";") as.vector(table(factor(.ct_split(cells, sep)$paper, levels = seq_along(cells))))
  # X1: a year followed by a bare number or by words after a colon is not a Vancouver volume and pages; a
  # separator other than ";" is cut as written.
  expect_equal(count(c("World Health Organization. Guidance. 2001;1984.",
                       "Committee. Report. 2001;2003: World health report (2003)")), c(2, 2))
  expect_equal(count("Lee A. Title. J. 2001 | 1984.", " | "), 2)
  # X2: a piece is the rest of a title only when it ends as a Scopus reference ends (", (2020)") and the piece
  # before it opens with authors with stops and has not ended so. Expected 2, 2, 1, 1 (Codex).
  expect_equal(count(c("Smith J., Undated report; World Health Organization, Global guidance (2020)",
                       "Smith J., Undated report; Lee A. Independent study. J. (2020)",
                       "Smith J., Research; Phase I, J X, 1, (2020)",
                       "Smith J., Research (phase 1) (2018); a history, J X, 1, (2020)")), c(2, 2, 1, 1))
  # X3: an author alone ("van der Berg A.", "J. K.", "van der berg a.", "Van der Berg AB.") is joined to the dated
  # reference after it; nothing else in the cell is rewritten. Expected 2, 3, 1, 1, 1 (Codex).
  x3 <- c("Kim J., Undated report; van der Berg A.; Lee A., A title, J, 1, (2001)",
          "Kim J.; A.B., A title, J, 1, (2001); Separate undated report; Park S., Other, J, 2, (2002)",
          "van der Berg A.; J. K.; Lee A., A title, J, 1, (2001)",
          "van der berg a.; Lee A., A title, J, 1, (2001)",
          "van der Berg AB.; Lee A., A title, J, 1, (2001)")
  expect_equal(count(x3), c(2, 3, 1, 1, 1))
  # Found on the learning analytics data: a reference written "Title (2013)" before a reference of an author
  # without initials is two references (the rest of a title after a dated piece must open in lower case).
  expect_equal(count(paste("Vate-U-Lan P., Teaching English with Augmented Reality Technology (2013)",
                           "Europarat Ed., Marco Comun Europeo de Referencia para Las Lenguas, (2003)", sep = "; ")), 2)
  expect_identical(.ct_split(x3[1], ";")$reference,
                   c("Kim J., Undated report", "van der Berg A., Lee A., A title, J, 1, (2001)"))
  # N1 (review A): a Web of Science reference before a Scopus author list stays a reference of its own.
  mixed <- .ct_split("LEE A, 2001, J, V1, P1; Kim J.; Lee A., A title, J, 1, pp. 1-9, (2001)", ";")
  expect_identical(mixed$reference, c("LEE A, 2001, J, V1, P1", "Kim J., Lee A., A title, J, 1, pp. 1-9, (2001)"))
  # Two works with two keys (LEE... and KIM...).
  expect_identical(substr(as.vector(.rf_work(.rf_parse(mixed$reference), "work")), 1, 3), c("LEE", "KIM"))
  # N2 (review A): with another separator nothing is joined.
  expect_equal(count("Lee A. Title. J. 2001|1(2):1-9.", "|"), 2)
})

test_that("Vancouver dates with a month or a day keep their year and page (Codex X9, N3 of review A)", {
  refs <- c("Lee A. Title. J. 2001 JAN;1(2):1-9.", "Lee A. Title. J. 2001 Jan 5;1(2):1-9.",
            "Lee A. Title. J. 2001 Feb 3;1(2):1-9.", "Lee A. Title. J. 2001:1-9.", "Lee A. Title. J. 2001;1(2):1-9.")
  expect_equal(nrow(.ct_split(paste(refs, collapse = "; "), ";")), 5L)
  parsed <- .rf_parse(refs)
  expect_identical(parsed$year, rep(2001L, 5))
  expect_identical(parsed$page, rep("1", 5))
  # One work whatever the date detail.
  expect_identical(unique(.rf_work(parsed, "work")), "LEE|2001|P1")
})

test_that("the authors end where the title and the source begin (Codex X7)", {
  read <- .ct_reference_authors(c("Smith A.B., Lee C, A study, Journal A, 1, (2001)",
                                  "Smith AB, Health Education UK, Journal A, 1, (2001)"))
  # Hand-read: a numbered reference has a title and a source before its numbers, so its authors end at least two
  # pieces before the first number: LEE C (no stops) is kept, HEALTH EDUCATION UK and JOURNAL A are not.
  expect_identical(read$author, c("SMITH A B", "LEE C", "SMITH A B"))
  expect_equal(read$reference, c(1, 1, 2))
})

test_that("a journal without numbers is a source only as title, source and year (Codex X8)", {
  online <- "Smith J., A legitimate title, Journal of Learning Analytics, (2025)"
  book <- "Jones A., Handbook, lessons from, Journal of Learning Analytics, (2001)"
  known <- "Lee A., An article, Journal of Learning Analytics, 3, pp. 1-9, (2002)"
  # Expected journal, NA, journal (Codex): the book has two parts between its author and the name.
  expect_identical(.ct_sources(c(online, book, known)),
                   c("JOURNAL OF LEARNING ANALYTICS", NA, "JOURNAL OF LEARNING ANALYTICS"))
  expect_identical(.ct_sources(c(online, book)), c(NA_character_, NA_character_))
})

test_that("title matching: decorations, the title field, ties and no candidate (Codex X4, X5, X10)", {
  case <- \(titles, entry) data.frame(id = c("A", "B", "F"), AU = c("Smith J.", "Smith J.", "Focal A."),
                                      TI = c(titles, "Focal"), PY = c(2001, 2001, 2005), CR = c(NA, NA, entry))
  cited <- \(x) quietly(reference_match(x))$matches$cited
  # X4: a leading year and "Conference Paper" are what a database writes around a title; the title is also read
  # in every place it occurs, not only the first.
  expect_identical(cited(case(c("Attention", "Unrelated"), "Smith J., 2001 Attention Conference Paper, J X, 1, (2001)")), "A")
  expect_identical(cited(case(c("Attention", "Unrelated"), "Smith J. Attention. J X. 2001;1:1-9.")), "A")
  expect_identical(cited(case(c("Attention", "Unrelated"),
                              "Smith J., Proceedings of Attention Conference, Attention, J X, 1, (2001)")), "A")
  expect_identical(cited(case(c("Focus Group", "Unrelated"), "Smith J., 2001 Focus Group Conference Paper, J X, 1, (2001)")), "A")
  # X5: a candidate matched in the title field wins over one matched in the source field; decorations do not
  # make a longer title.
  # Codex final check F6: the literal title is tried first, the decorations are stripped only for a reference that
  # matches no paper as written. "Attention Conference Paper" is written in this reference: B.
  expect_identical(cited(case(c("Attention", "Attention Conference Paper"),
                              "Smith J., 2001 Attention Conference Paper, J X, 1, (2001)")), "B")
  expect_identical(cited(case(c("Attention", "Attention in classrooms"),
                              "Smith J., Attention, Attention in classrooms, 1, (2001)")), "A")
  # X5: equal titles stay a tie, reported in the matches with candidates = 2 (the citation graph of
  # citation_disruption() leaves such a reference out: test-disruption.R).
  tie <- quietly(reference_match(case(c("Attention", "Attention"), "Smith J., Attention, J X, 1, (2001)")))$matches
  expect_equal(tie$candidates, c(2, 2))
  # X10: same author and year, no candidate title in the reference: no link and no error.
  expect_equal(nrow(quietly(reference_match(case(c("Attention", "Attention in classrooms"),
                                                  "Smith J., Completely unrelated work, J X, 1, (2001)")))$matches), 0L)
  expect_identical(.ct_title_share(character(), list()), numeric())
})


# ---- Codex final check of 2026-11-30: F5, F6, F7 ---------------------------------------------------------------

test_that("a title counts only in the title part of the reference (Codex F5)", {
  case <- \(titles, entry, ...) data.frame(id = c("A", "B", "F"), AU = c("Smith J.", "Smith J.", "Focal A."),
                                           TI = c(titles, "Focal"), PY = c(2001, 2001, 2005), CR = c(NA, NA, entry), ...)
  cited <- \(x, ...) quietly(reference_match(x, ...))$matches$cited
  # B's title is the cited author's name, in the author field: not a title hit (before: B).
  expect_identical(cited(case(c("Attention in classrooms", "Smith"), "Smith J., Attention in classrooms, J X, 1, (2001)")), "A")
  # A title that is the whole author piece ("Smith J") is not read there either.
  expect_identical(cited(case(c("Attention in classrooms", "Smith J"), "Smith J., Attention in classrooms, J X, 1, (2001)")), "A")
  # The one-word control.
  expect_identical(cited(case(c("Attention", "Smith"), "Smith J., Attention, J X, 1, (2001)")), "A")
  # B's title is the source of the reference: the title, which comes first, wins.
  expect_identical(cited(case(c("Attention", "Journal Studies"), "Smith J., Attention, Journal Studies, 1, (2001)")), "A")
  expect_identical(.ct_title_region(c("Smith J., Attention, Journal Studies, 1, (2001)",
                                      "Smith J., Proceedings of Attention Conference, Attention, J X, 1, (2001)",
                                      "Cohen J., Statistical power analysis, (1988)")),
                   c("Attention, Journal Studies", "Proceedings of Attention Conference, Attention, J X",
                     "Statistical power analysis"))
})

test_that("decorations are stripped only when the literal title matches nothing (Codex F6)", {
  case <- \(titles, entry, ...) data.frame(id = c("A", "B", "F"), AU = c("Smith J.", "Smith J.", "Focal A."),
                                           TI = c(titles, "Focal"), PY = c(2001, 2001, 2005), CR = c(NA, NA, entry), ...)
  cited <- \(x) quietly(reference_match(x))$matches
  entry <- "Smith J., Supporting Authors, J X, 1, (2001)"
  expect_identical(cited(case(c("Supporting Authors", "Unrelated"), entry))$cited, "A")
  # An exact title ranks before a shorter one that also covers half of the title part.
  expect_identical(cited(case(c("Supporting Authors", "Supporting"), entry))$cited, "A")
  exact_doi <- cited(case(c("Supporting Authors", "Supporting"), paste0(entry, ", DOI 10.1234/sa"), DI = c("10.1234/sa", NA, NA)))
  expect_identical(paste(exact_doi$cited, exact_doi$rule), "A doi")
})

test_that("DOIs are compared as whole tokens; a cut legacy DOI only names a unique paper (Codex F7)", {
  case <- \(titles, entry, dois) data.frame(id = c("A", "B", "F"), AU = c("Smith J.", "Smith J.", "Focal A."),
                                            TI = c(titles, "Focal"), PY = c(2001, 2001, 2005), CR = c(NA, NA, entry),
                                            DI = dois)
  found <- \(x, ...) quietly(reference_match(x, sep = "|", ...))$matches
  # An intact DOI holding ";" matches its paper (before: no match, the paper's DOI was cut at ";").
  hit <- found(case(c("Attention", "Unrelated"), "Smith J., Attention, J X, 1, (2001), DOI 10.1234/j;alpha",
                    c("10.1234/j;alpha", NA, NA)), by = "doi")
  expect_identical(paste(hit$cited, hit$rule), "A doi")
  # An intact DOI that differs after the ";" is another work: no title link either (before: B by title).
  expect_equal(nrow(found(case(c("Attention", "Attention in classrooms"),
                               "Smith J., Attention in classrooms, J X, 1, (2001), DOI 10.1234/j;beta",
                               c(NA, "10.1234/j;alpha", NA)))), 0L)
  # A legacy DOI cut at its ";" names a paper only when one paper's DOI continues it.
  cut <- "Smith J., Attention, J X, 1, (2001), DOI 10.1234/j"
  one <- found(case(c("Unrelated", "Other"), cut, c("10.1234/j;alpha", NA, NA)), by = "doi")
  expect_identical(one$cited, "A")
  expect_equal(nrow(found(case(c("Unrelated", "Other"), cut, c("10.1234/j;alpha", "10.1234/j;beta", NA)), by = "doi")), 0L)
  expect_identical(.ct_doi_conflict(c("10.1/A;B", "10.1/A", "10.1/A;B", NA), c("10.1/A;C", "10.1/A;C", "10.1/A;B", "10.1/X")),
                   c(TRUE, FALSE, FALSE, FALSE))
})

# ---- hand counts, classed errors and invariants for each verb (2026-12-01) -------------------------------------

test_that("author_production() divides each paper's citations by the years it has been out", {
  papers <- data.frame(AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M;KIM J"),
                       PY = c(2020, 2021, 2021, 2022), TC = c(10, 4, 6, 0))
  made <- quietly(author_production(papers, n = Inf, current_year = 2025))
  production <- get_results(made, "production")
  # KIM J signs four papers, LEE A two, CHO M and PARK S one each: ranked by papers, ties by name.
  expect_identical(unique(production$author), c("KIM J", "LEE A", "CHO M", "PARK S"))
  # KIM J in 2021: two papers, cited 4 and 6 times, each out for 2025 - 2021 + 1 = 5 years.
  kim_2021 <- production[production$author == "KIM J" & production$year == 2021, ]
  expect_equal(c(kim_2021$papers, kim_2021$citations, kim_2021$citations_per_year), c(2, 10, 4 / 5 + 6 / 5))
  # Invariants: summed over the years, an author has the papers and the citations of the papers the author signs.
  per_author <- aggregate(cbind(papers, citations) ~ author, data = production, FUN = sum)
  at <- match(c("KIM J", "LEE A", "CHO M", "PARK S"), per_author$author)
  expect_equal(per_author$papers[at], c(4, 2, 1, 1))
  expect_equal(per_author$citations[at], c(20, 16, 0, 6))
  expect_equal(sum(production$papers), nrow(get_results(made, "papers")))
  # The result does not depend on the order of the rows.
  expect_identical(get_results(quietly(author_production(papers[4:1, ], n = Inf, current_year = 2025)), "production"),
                   production)
})

test_that("author_production() counts a name written twice once and leaves NA where it cannot count", {
  twice <- data.frame(AU = c("KIM J;KIM J", "KIM J"), PY = c(2020, 2020), TC = c(3, 5))
  expect_message(made <- author_production(twice, current_year = 2021), "written twice")
  # Two papers of 2020, 3 + 5 citations, each out for 2 years: 4 citations per year.
  production <- as.data.frame(made)
  expect_equal(c(production$papers, production$citations, production$citations_per_year), c(2, 8, 4))
  # Without TC the citations are unknown, not zero.
  expect_true(is.na(as.data.frame(quietly(author_production(twice[, c("AU", "PY")], current_year = 2021)))$citations))
  # A paper dated after `current_year` has no citations per year.
  early <- quietly(author_production(twice, current_year = 2019))
  expect_true(is.na(as.data.frame(early)$citations_per_year))
  # A paper without a year is left out, with a message.
  undated <- data.frame(AU = c("KIM J", "LEE A"), PY = c(2020, NA))
  expect_message(dated <- author_production(undated, current_year = 2021), "without a year")
  expect_identical(as.data.frame(dated)$author, "KIM J")
})

test_that("author_production() refuses bad input with one classed error", {
  papers <- data.frame(AU = c("KIM J", "LEE A"), PY = c(2020, 2021), TC = c(1, 2))
  bad <- \(...) expect_error(quietly(author_production(...)), class = "scientometrics_bad_input")
  bad(papers, n = 1.5)
  bad(papers, n = NA)
  bad(papers, current_year = 2020.5)
  bad(papers, sep = "")
  bad(papers, remove = c("KIM J", "LEE A"))
  bad(papers[, c("AU", "TC")])
  bad(data.frame(AU = c(NA, ""), PY = c(2020, 2021)))
  bad("not a data frame")
})

# Appearances by cited year: 2001 1, 2002 4, 2003 1, 2004 0, 2005 3, 2006 1.
rpys_toy <- function() {
  data.frame(CR = c("A A., W1, J, (2001); B B., W2, J, (2002); B B., W2, J, (2002); C C., W3, J, (2003)",
                    paste("B B., W2, J, (2002); B B., W2, J, (2002); E E., W5, J, (2005); E E., W5, J, (2005);",
                          "E E., W5, J, (2005); F F., W6, J, (2006)")),
             PY = c(2010, 2011), stringsAsFactors = FALSE)
}

test_that("reference_years() gives the deviation from the centred five-year median, counted by hand", {
  spectrum <- reference_years(rpys_toy())
  years <- get_results(spectrum, "reference_years")
  # 2004 is cited by nobody and is a row all the same.
  expect_equal(years$year, 2001:2006)
  expect_equal(years$references, c(1, 4, 1, 0, 3, 1))
  # 2003: median(1, 4, 1, 0, 3) = 1; 2004: median(4, 1, 0, 3, 1) = 1; 2002: median(1, 4, 1) = 1 and
  # 2005: median(0, 3, 1) = 1 near the ends; 2001 and 2006 by Tukey's end rule, median(1, 1, 1) = 1.
  expect_equal(years$median, rep(1, 6))
  expect_equal(years$deviation, c(0, 3, 0, -1, 2, 0))
  # The same as references less stats::runmed() with Tukey's end rule.
  expect_equal(years$deviation, years$references - as.numeric(stats::runmed(years$references, k = 5L,
                                                                             endrule = "median")))
  # A peak is above the year before and the year after.
  expect_identical(years$year[years$peak], c(2002L, 2005L))
  works <- get_results(spectrum, "references")
  expect_equal(row_of(works, "year", 2002)$citations, 4)
  expect_equal(row_of(works, "year", 2002)$papers, 2)
  expect_equal(row_of(works, "year", 2005)$papers, 1)
  # An open end of `cited_span` keeps every year on that side.
  expect_equal(get_results(reference_years(rpys_toy(), cited_span = c(NA, 2003)), "reference_years")$year, 2001:2003)
})

test_that("reference_years() holds its invariants: order of papers, totals, tidy column names", {
  spectrum <- reference_years(rpys_toy())
  expect_identical(get_results(reference_years(rpys_toy()[2:1, , drop = FALSE])), get_results(spectrum))
  # Every dated appearance is counted once in each table.
  expect_equal(sum(get_results(spectrum, "reference_years")$references), 10)
  expect_equal(sum(get_results(spectrum, "references")$citations), 10)
  # A tidy bibliography (`references`, `year`) gives the same tables.
  tidy <- data.frame(references = rpys_toy()$CR, year = rpys_toy()$PY)
  expect_identical(get_results(reference_years(tidy)), get_results(spectrum))
})

test_that("reference_years() refuses bad input with one classed error", {
  bad <- \(...) expect_error(quietly(reference_years(...)), class = "scientometrics_bad_input")
  bad(rpys_toy(), cited_span = c(2001, 2002, 2003))
  bad(rpys_toy(), cited_span = c("2001", "2003"))
  bad(rpys_toy(), cited_span = c(NaN, 2003))
  # No reference is dated in the span asked for.
  bad(rpys_toy(), cited_span = c(2007, 2009))
  bad(rpys_toy(), sep = "")
  bad(data.frame(CR = "A A., W1, J"))
  bad(data.frame(PY = 2020))
  bad("not a data frame")
})

test_that("reference_match() counts every appearance once and never links a paper to itself", {
  links <- quietly(reference_match(cites()))
  # The eleven appearances of the references are split among the rules and "none".
  expect_equal(sum(get_results(links, "matching")$references), 11)
  matches <- get_results(links, "matches")
  expect_false(any(matches$citing == matches$cited))
  # The order of the papers changes no count.
  expect_identical(get_results(quietly(reference_match(cites()[4:1, ])), "matching"), get_results(links, "matching"))
  # The identifiers: the row number without `SR` or `id`, then an `id` column, or the column `id` names.
  numbered <- cites()
  numbered$SR <- NULL
  expect_identical(paste(get_results(quietly(reference_match(numbered)), "matches")$citing, collapse = " "), "2 3 3 4")
  numbered$id <- paste0("P", 1:4)
  expect_identical(get_results(quietly(reference_match(numbered)), "matches")$cited, c("P1", "P1", "P2", "P3"))
  expect_identical(get_results(quietly(reference_match(cites(), id = "TI")), "matches")$citing[1], "MAPS OF SCIENCE")
})

test_that("reference_match() refuses bad input with one classed error", {
  bad <- \(...) expect_error(quietly(reference_match(...)), class = "scientometrics_bad_input")
  bad(cites(), strip_quotes = NA)
  bad(cites(), by = c("title", "title"))
  bad(cites(), by = character())
  # Two papers without a DOI: the identifiers are missing.
  bad(cites(), id = "DI")
  bad(cites(), sep = "")
  bad(data.frame(PY = 2020))
  bad(data.frame(CR = c(NA, " ")))
})

test_that("citation_local() scores are the distinct links, and do not depend on the order of the papers", {
  skip_if_not_installed("bibnets")
  scores <- quietly(citation_local(cites()))
  lcs <- get_results(scores, "local_citations")
  matches <- get_results(quietly(reference_match(cites())), "matches")
  # Each distinct pair of citing and cited paper adds one to the cited paper's score: four pairs.
  expect_equal(sum(lcs$lcs), sum(!duplicated(paste(matches$citing, matches$cited))))
  expect_equal(sum(lcs$lcs), 4)
  # KIM J and LEE A sign papers 1 (LCS 2) and 2 (LCS 1): 3 each.
  authors <- get_results(scores, "authors")
  expect_equal(row_of(authors, "author", c("KIM J", "LEE A"))$local_citations, c(3, 3))
  shuffled <- quietly(citation_local(cites()[c(3, 1, 4, 2), ]))
  expect_identical(get_results(shuffled, "authors"), authors)
  moved <- get_results(shuffled, "local_citations")
  expect_equal(moved$lcs[match(cites()$SR, moved$id)], c(2, 1, 1, 0))
})

test_that("citation_local() refuses bad input with one classed error", {
  skip_if_not_installed("bibnets")
  bad <- \(...) expect_error(quietly(citation_local(...)), class = "scientometrics_bad_input")
  bad(cites(), strip_quotes = "yes")
  bad(cites(), id = "nothing")
  bad(cites(), sep = "")
  bad("not a data frame")
})

test_that("citation_historiograph() keeps the cited end of every link, and each paper's score is its links", {
  skip_if_not_installed("bibnets")
  history <- quietly(citation_historiograph(cites(), outside = FALSE))
  nodes <- get_results(history, "historiograph")
  edges <- get_results(history, "edges")
  # Papers 1, 2 and 3 are cited (LCS 2, 1, 1); paper 4 cites paper 3 and is kept only as a citer.
  expect_identical(nodes$id, c("KIM J, 2018, J A", "LEE A, 2020, J B", "KOENIG J, 2021, J C"))
  expect_true(all(edges$to %in% nodes$id))
  expect_true("CHO M, 2022, J D" %in% edges$from)
  expect_equal(vapply(nodes$id, \(id) sum(edges$to == id), integer(1), USE.NAMES = FALSE), nodes$lcs)
  # n = 1 keeps paper 1 and the two citations it receives.
  one <- quietly(citation_historiograph(cites(), n = 1, outside = FALSE))
  expect_identical(get_results(one, "edges")$from, c("LEE A, 2020, J B", "KOENIG J, 2021, J C"))
  # No paper reaches min_lcs = 3: an empty table, and a classed refusal to draw it.
  empty <- quietly(citation_historiograph(cites(), min_lcs = 3, outside = FALSE))
  expect_equal(nrow(get_results(empty, "historiograph")), 0L)
  expect_error(plot(empty), class = "scientometrics_bad_input")
})

test_that("citation_historiograph() refuses bad input with one classed error", {
  skip_if_not_installed("bibnets")
  bad <- \(...) expect_error(quietly(citation_historiograph(...)), class = "scientometrics_bad_input")
  bad(cites(), by = "isbn")
  bad(cites(), strip_quotes = "yes")
  bad(cites(), id = "nothing")
  bad(cites(), references = "nothing")
  no_years <- cites()
  no_years$PY <- NULL
  bad(no_years)
})

# ---- the historiograph after the review of 0.2.5 (findings 1 to 5, 14, 17, 22, 23, 33) ----------------------

# Papers for the historiograph: `id`, first author, title, year, DOI and the references as given.
history_papers <- function(id, year, references, doi = NA_character_) {
  data.frame(id = id, AU = paste("AUTHOR", id), TI = paste("TITLE OF", id), PY = year, DI = doi, CR = references,
             stringsAsFactors = FALSE)
}
needs_outside <- function() {
  skip_if_not_installed("bibnets")
  skip_if(!"outside" %in% names(formals(bibnets::historiograph)), "bibnets without `outside`")
}
score_of <- function(nodes, id) nodes$lcs[match(id, nodes$id)]

test_that("a paper of the data is one work of the historiograph and does not cite itself (review 1)", {
  needs_outside()
  full <- "SMITH J., ALPHA WORK, J X, 1, pp. 1-9, (2000), DOI 10.1234/abc"
  papers <- history_papers(c("A", "B", "C"), c(2000, 2005, 2006), c(full, full, "SMITH J, 2000, J X, V1, P1"),
                           doi = c("10.1234/abc", NA, NA))
  history <- quietly(citation_historiograph(papers))
  nodes <- get_results(history, "historiograph")
  edges <- get_results(history, "edges")
  # A is cited by B (by DOI) and by C (a shortened reference, the same work): one node, two citations.
  expect_identical(nodes$id, "A")
  expect_equal(score_of(nodes, "A"), 2)
  expect_true(nodes$in_data)
  expect_setequal(paste(edges$from, edges$to), c("B A", "C A"))
  expect_false(any(edges$from == edges$to))
  # The order of the rows changes nothing.
  turned <- quietly(citation_historiograph(papers[c(3, 1, 2), ]))
  expect_identical(get_results(turned, "historiograph"), nodes)
  expect_setequal(paste(get_results(turned, "edges")$from, get_results(turned, "edges")$to), c("B A", "C A"))
})

test_that("a DOI is the identity of a work outside the data, the key only without one (review 2)", {
  needs_outside()
  two <- \(references) get_results(quietly(citation_historiograph(history_papers(c("A", "B"), c(2001, 2002), references))),
                                   "historiograph")
  # One DOI, two pages: one work, cited twice.
  one_doi <- two(c("BLACK J, 1990, J ONE, V1, P1, DOI 10.1234/ex", "BLACK J, 1990, J ONE, V1, P2, DOI https://doi.org/10.1234/EX"))
  expect_identical(one_doi$id, "doi:10.1234/ex")
  expect_equal(one_doi$lcs, 2)
  # One key, two DOIs: two works, each cited once.
  two_dois <- two(c("BLACK J, 1990, J ONE, V1, P1, DOI 10.1234/one", "BLACK J, 1990, J TWO, V1, P1, DOI 10.1234/two"))
  expect_setequal(two_dois$id, c("doi:10.1234/one", "doi:10.1234/two"))
  expect_equal(score_of(two_dois, c("doi:10.1234/one", "doi:10.1234/two")), c(1, 1))
  # No DOI: the key of references(), as before.
  no_doi <- two(c("BLACK J, 1990, J ONE, V1, P1", "BLACK J, 1990, J ONE, V1, P1"))
  expect_identical(no_doi$id, "work:BLACK|1990|P1")
  # A reference without a DOI is the work of the one DOI its key states.
  joined <- two(c("BLACK J, 1990, J ONE, V1, P1, DOI 10.1234/ex", "BLACK J, 1990, J ONE, V1, P1"))
  expect_identical(joined$id, "doi:10.1234/ex")
  expect_equal(joined$lcs, 2)
  # The year of a work is not read out of its DOI.
  undated <- two(c("BLACK J., A TITLE, DOI 10.1234/j.2011.05", "BLACK J., A TITLE, DOI 10.1234/j.2011.05"))
  expect_identical(undated$id, "doi:10.1234/j.2011.05")
  expect_true(is.na(undated$year))
})

test_that("the historiograph follows the rules of `by`, and an ambiguous reference by a rule of its own (review 3)", {
  needs_outside()
  # The only link is by DOI: with `by = "title"` paper A is not cited, and its DOI is no second work.
  papers <- history_papers(c("A", "B"), c(2000, 2005), c(NA, "SOMEONE ELSE, OTHER TITLE, (2000), DOI 10.1234/abc"),
                           doi = c("10.1234/abc", NA))
  expect_message(by_title <- citation_historiograph(papers, by = "title"), "does not match it to")
  expect_equal(nrow(get_results(by_title, "historiograph")), 0L)
  expect_identical(get_results(quietly(citation_historiograph(papers)), "historiograph")$id, "A")
  # Two papers with one DOI: the reference is the paper whose identifier sorts first, in any order of the rows.
  shared <- history_papers(c("B", "A", "C"), c(2000, 2000, 2006), c(NA, NA, "SMITH J., ALPHA, J X, (2000), DOI 10.1234/abc"),
                           doi = c("10.1234/abc", "10.1234/abc", NA))
  expect_message(first <- citation_historiograph(shared), "1 reference fit two papers of the data or more")
  orders <- list(c(1, 2, 3), c(2, 1, 3), c(3, 2, 1), c(3, 1, 2))
  kept <- vapply(orders, \(rows) {
    nodes <- get_results(quietly(citation_historiograph(shared[rows, ])), "historiograph")
    paste(nodes$id, nodes$lcs, collapse = "; ")
  }, character(1))
  expect_identical(kept, rep("A 1", length(orders)))
  # Quotes around a reference are read as the caller asked.
  quoted <- history_papers(c("A", "B"), c(2000, 2005), c(NA, "\"SMITH J., ALPHA, J X, (2000), DOI 10.1234/abc\""),
                           doi = c("10.1234/abc", NA))
  expect_identical(get_results(quietly(citation_historiograph(quoted, strip_quotes = TRUE)), "historiograph")$id, "A")
})

test_that("the scores do not depend on the years, and works without a year are counted, not drawn (review 4)", {
  needs_outside()
  reference <- "SMITH J., ALPHA WORK, J X, (2000), DOI 10.1234/abc"
  dated <- history_papers(c("A", "B"), c(2000, 2005), c(NA, reference), doi = c("10.1234/abc", NA))
  undated <- history_papers(c("A", "B"), c(2000, NA), c(NA, reference), doi = c("10.1234/abc", NA))
  expect_identical(get_results(quietly(citation_historiograph(undated)), "historiograph")[c("id", "lcs")],
                   get_results(quietly(citation_historiograph(dated)), "historiograph")[c("id", "lcs")])
  # A work without a year stays in the table and is not drawn; the dated work is, with a note under the figure.
  papers <- history_papers(c("A", "B", "C"), c(2001, 2002, 2003),
                           c("BLACK J., J X, V1, P1; WHITE K, 1990, J Y, V2, P7", "BLACK J., J X, V1, P1; WHITE K, 1990, J Y, V2, P7",
                             "BLACK J., J X, V1, P1"))
  expect_message(history <- citation_historiograph(papers, n = 1), "1 of the 2 works kept has no year")
  nodes <- get_results(history, "historiograph")
  # n = 1 is one work that can be drawn: the undated work ranks first and does not take its place.
  expect_identical(nodes$id, c("work:BLACKJJXV1P1", "work:WHITE|1990|P7"))
  expect_equal(nodes$lcs, c(3, 2))
  expect_identical(is.na(nodes$year), c(TRUE, FALSE))
  figure <- plot(history)
  expect_identical(figure$data$id, "work:WHITE|1990|P7")
  expect_match(figure$labels$caption, "1 work without a year")
  # Only when no work kept has a year is there nothing to draw.
  none <- quietly(citation_historiograph(papers[3, ], min_lcs = 1))
  expect_identical(get_results(none, "historiograph")$id, "work:BLACKJJXV1P1")
  expect_error(plot(none), class = "scientometrics_bad_input")
})

test_that("any column of references is read in every path, and an open end of `cited_span` is no bound (review 5)", {
  needs_outside()
  full <- "SMITH J., ALPHA WORK, J X, 1, pp. 1-9, (2000), DOI 10.1234/abc"
  papers <- history_papers(c("A", "B", "C"), c(2000, 2005, 2006), c(NA, paste(full, "BLACK J, 1990, J ONE, V1, P1", sep = "; "),
                                                                     "BLACK J, 1990, J ONE, V1, P1"),
                           doi = c("10.1234/abc", NA, NA))
  usual <- get_results(quietly(citation_historiograph(papers)), "historiograph")
  renamed <- papers
  renamed$custom <- renamed$CR
  renamed$CR <- NULL
  expect_identical(get_results(quietly(citation_historiograph(renamed, references = "custom")), "historiograph"), usual)
  expect_identical(get_results(quietly(citation_historiograph(renamed, references = "custom", outside = FALSE)), "historiograph")$id, "A")
  expect_error(quietly(citation_historiograph(renamed)), class = "scientometrics_bad_input")
  kept <- \(span) get_results(quietly(citation_historiograph(papers, cited_span = span)), "historiograph")$id
  expect_setequal(kept(c(NA, 2000)), c("work:BLACK|1990|P1", "A"))
  expect_setequal(kept(c(1980, NA)), c("work:BLACK|1990|P1", "A"))
  expect_setequal(kept(c(NA, NA)), c("work:BLACK|1990|P1", "A"))
  # A paper of the data is never left out; the work of 1990 is, after 1995.
  expect_identical(kept(c(1995, NA)), "A")
})

test_that("a request that fails is not an empty reference list (review 14)", {
  needs_outside()
  skip_if_not_installed("httr2")
  local_mocked_bindings(.ch_backoff = \(attempt) 0)
  asked <- character()
  httr2::local_mocked_responses(\(req) {
    work <- sub("^.*/works/([^?]+).*$", "\\1", req$url)
    asked <<- c(asked, work)
    switch(work,
           W1 = httr2::response_json(200, body = list(id = "W1", referenced_works = list("https://openalex.org/W2"))),
           W2 = httr2::response(429),
           W3 = httr2::response_json(200, body = list(id = "W3", referenced_works = list())),
           httr2::response(404))
  })
  # A dropped connection gives no answer: it is recorded, not read as an empty list.
  no_answer <- with_mocked_bindings(.ch_reference_lists("W9", key = "none"), .package = "httr2",
                                    req_perform = \(...) stop(errorCondition("no connection", class = "httr2_failure")))
  expect_null(no_answer$lists$W9)
  expect_identical(no_answer$status, c(W9 = NA_integer_))
  lists <- .ch_reference_lists(c("W1", "W2", "W3"), key = "none")
  expect_identical(lists$lists$W1, "W2")
  expect_null(lists$lists$W2)
  expect_identical(lists$lists$W3, character())
  expect_identical(lists$status, c(W1 = 200L, W2 = 429L, W3 = 200L))
  # Each work is asked for by itself (httr2 answers a mocked request once: the repeats are not seen here).
  expect_setequal(asked, c("W1", "W2", "W3"))
  references <- "ROOT A, 2006, OLD J, V1, P33; BASE B, 2000, OLD J, V2, P5; LEAF C, 2010, OLD J, V3, P9"
  papers <- history_papers(c("A", "B"), c(2018, 2020), c(references, references))
  papers$references_raw <- "W1; W2; W3"
  expect_warning(history <- quietly(citation_historiograph(papers, fetch = TRUE, key = "none")),
                 class = "scientometrics_openalex_failed")
  nodes <- get_results(history, "historiograph")
  read <- stats::setNames(nodes$references_read, nodes$id)
  expect_identical(read[c("work:ROOT|2006|P33", "work:BASE|2000|P5", "work:LEAF|2010|P9")],
                   c("work:ROOT|2006|P33" = TRUE, "work:BASE|2000|P5" = FALSE, "work:LEAF|2010|P9" = TRUE))
  edges <- get_results(history, "edges")
  expect_true("work:ROOT|2006|P33 work:BASE|2000|P5" %in% paste(edges$from, edges$to))
  expect_warning(quietly(citation_historiograph(papers, fetch = TRUE, key = "none")), "1 of 3 works.*HTTP 429: 1")
})

test_that("min_lcs is checked and means one thing; two works have levels in any order (review 22)", {
  needs_outside()
  papers <- history_papers(c("A", "B"), c(2000, 2005), c(NA, "SMITH J., ALPHA WORK, J X, (2000), DOI 10.1234/abc"),
                           doi = c("10.1234/abc", NA))
  bad <- \(value) expect_error(quietly(citation_historiograph(papers, min_lcs = value)), class = "scientometrics_bad_input")
  bad(NA)
  bad(NA_real_)
  bad(-1)
  bad(1.5)
  bad(c(1, 2))
  bad("1")
  bad(Inf)
  # 0 keeps the paper nobody cites, with the works outside the data as without them.
  inside <- get_results(quietly(citation_historiograph(papers, min_lcs = 0, outside = FALSE)), "historiograph")
  outside <- get_results(quietly(citation_historiograph(papers, min_lcs = 0)), "historiograph")
  expect_identical(outside$id, c("A", "B"))
  expect_identical(outside[c("id", "lcs", "year")], inside[c("id", "lcs", "year")])
  expect_identical(get_results(quietly(citation_historiograph(papers, min_lcs = 1)), "historiograph")$id, "A")
  # The levels belong to the works, whatever the order they are given in, for any number of them.
  levels_of <- \(ids, cited) stats::setNames(.ch_levels(ids, character(), character(), cited), ids)
  expect_identical(levels_of(c("B", "A"), c(1, 1))[c("A", "B")], levels_of(c("A", "B"), c(1, 1)))
  expect_setequal(levels_of(c("B", "A"), c(1, 1)), 1:2)
  expect_identical(levels_of(c("B", "A"), c(1, 3))[c("A", "B")], levels_of(c("A", "B"), c(3, 1)))
  expect_identical(.ch_levels(character(), character(), character(), numeric()), integer())
  three <- c("c", "a", "b")
  turned <- lapply(list(c(1, 2, 3), c(3, 2, 1), c(2, 3, 1)), \(rows) {
    stats::setNames(.ch_levels(three[rows], "b", "a", c(1, 5, 2)[rows]), three[rows])[c("a", "b", "c")]
  })
  expect_true(all(vapply(turned, identical, logical(1), y = turned[[1L]])))
})

test_that("citation_historiograph() takes `plot` as the other analyses do (review 23)", {
  needs_outside()
  papers <- history_papers(c("A", "B"), c(2000, 2005), c(NA, "SMITH J., ALPHA WORK, J X, (2000), DOI 10.1234/abc"),
                           doi = c("10.1234/abc", NA))
  expect_true("plot" %in% names(formals(citation_historiograph)))
  quiet <- quietly(citation_historiograph(papers, plot = FALSE))
  expect_s3_class(quiet, "scientometrics_result")
  path <- tempfile(fileext = ".pdf")
  grDevices::pdf(path)
  drawn <- tryCatch(quietly(citation_historiograph(papers, plot = TRUE)), finally = grDevices::dev.off())
  expect_identical(drawn, quiet)
  expect_gt(file.size(path), 0)
  expect_error(quietly(citation_historiograph(papers, plot = NA)), class = "scientometrics_bad_input")
})

test_that("citation_local() returns, prints and draws the `n` papers asked for (review 17, 33)", {
  skip_if_not_installed("bibnets")
  bars <- \(figure) nrow(ggplot2::ggplot_build(figure)$data[[1L]])
  every <- quietly(citation_local(cites()))
  expect_equal(nrow(get_results(every, "local_citations")), 4L)
  one <- quietly(citation_local(cites(), n = 1))
  expect_identical(get_results(one, "local_citations")$id, "KIM J, 2018, J A")
  expect_equal(bars(plot(one)), 1L)
  expect_equal(bars(plot(every)), 4L)
  expect_equal(bars(plot(every, n = 2)), 2L)
  expect_equal(bars(plot(quietly(citations(cites(), analysis = "local", n = 3)))), 3L)
  # The scores of the authors are counted on every paper, whatever `n`.
  expect_equal(get_results(one, "authors"), get_results(every, "authors"), ignore_attr = "asked")
  expect_error(citation_local(cites(), n = 0), class = "scientometrics_bad_input")
  # The messages name the function as it is called.
  said <- character()
  withCallingHandlers(citation_local(cites()), message = \(m) {
    said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  expect_true(any(grepl("^citation_local:", said)))
  expect_false(any(grepl("local_citations_of", said)))
})
