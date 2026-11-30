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

test_that("cited_references() counts the references and their appearances", {
  cited <- quietly(cited_references(cites(), n = Inf))$cited_references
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
  expect_equal(nrow(quietly(cited_references(cites(), n = 3))$cited_references), 3)
  removed <- quietly(cited_references(cites(), n = Inf, remove = "SMITH J., OLD WORK, J X, (2001)"))$cited_references
  expect_equal(nrow(removed), 8)
})

test_that("cited_references(field = \"author\") counts every author of a reference, or the first", {
  expect_message(named <- cited_references(cites(), field = "author", n = Inf), "1 of 9 distinct references name no author")
  named <- named$cited_references
  # KIM J: in "KIM J., LEE A., ...", "KIM J., LEARNING ..." and "LEE A., KIM J., MAPS": 3, in papers 2 and 3.
  # SMITH J: one reference, three appearances, papers 1 and 2. Tied, by name.
  expect_identical(named$author, c("KIM J", "SMITH J", "BROWN K", "LEE A", "CHO M", "KONIG J", "MCLEOD P"))
  expect_equal(named$citations, c(3, 3, 2, 2, 1, 1, 1))
  expect_equal(named$references, c(3, 1, 2, 2, 1, 1, 1))
  expect_equal(named$rank, c(1, 1, 3, 3, 5, 5, 5))
  # Initials without stops are names too: MCLEOD P and BROWN K of paper 3.
  expect_equal(row_of(named, "author", "BROWN K")$papers, 2)
  first <- quietly(cited_references(cites(), field = "author", authors = "first", n = Inf))$cited_references
  # As first author KIM J leads two references, LEE A one.
  expect_equal(row_of(first, "author", "KIM J")$citations, 2)
  expect_equal(row_of(first, "author", "LEE A")$citations, 1)
  # Counting the first author alone never counts more.
  expect_true(all(first$citations <= named$citations[match(first$author, named$author)]))
  expect_error(cited_references(cites(), field = "authors"), class = "error")
  expect_error(cited_references(data.frame(CR = "ORGANISATION, REPORT, (2010)"), field = "author"),
               class = "scientometrics_bad_input")
  expect_error(cited_references(data.frame(PY = 2020)), class = "scientometrics_bad_input")
  expect_error(cited_references(data.frame(CR = NA_character_)), class = "scientometrics_bad_input")
})

test_that("cited_references() equals bibliometrix::citations() on the reference data", {
  skip_if_not_installed("bibliometrix")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  theirs <- bibliometrix::citations(M, field = "article")$Cited
  ours <- quietly(cited_references(M, n = Inf))$cited_references
  expect_equal(nrow(ours), length(theirs))
  expect_equal(ours$citations[match(names(theirs), ours$reference)], as.vector(theirs))
  # The inline papers: bibliometrix counts the authors of each reference too.
  M2 <- cites()
  theirs <- bibliometrix::citations(M2, field = "author")$Cited
  ours <- quietly(cited_references(M2, field = "author", n = Inf))$cited_references
  # It reads "MCLEOD P, BROWN K, METHODS, 2010" as one name (it splits on "., "); every other name agrees.
  shared <- intersect(names(theirs), ours$author)
  expect_setequal(shared, c("KIM J", "SMITH J", "LEE A", "BROWN K", "CHO M", "KONIG J"))
  expect_equal(ours$citations[match(setdiff(shared, "BROWN K"), ours$author)],
               as.vector(theirs[setdiff(shared, "BROWN K")]))
  # BROWN K: bibliometrix finds 1, here 2 (MCLEOD P and BROWN K are two names).
  expect_equal(c(as.vector(theirs["BROWN K"]), row_of(ours, "author", "BROWN K")$citations), c(1, 2))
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

test_that("match_references() links the references to the papers they cite, and says how", {
  expect_message(links <- match_references(cites()), "5 of 11 references")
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
  title_only <- quietly(match_references(cites(), by = "title"))
  expect_equal(nrow(title_only$matches), 3)
  expect_false(any(title_only$matches$rule == "doi"))
  # The order of the papers changes no link.
  reversed <- quietly(match_references(cites()[4:1, ]))$matches
  expect_setequal(paste(reversed$citing, reversed$cited), paste(matched$citing, matched$cited))
  expect_error(match_references(cites(), by = "isbn"), class = "scientometrics_bad_input")
  expect_error(match_references(cites(), id = "nothing"), class = "scientometrics_bad_input")
  twice <- cites()
  twice$SR[2] <- twice$SR[1]
  expect_error(match_references(twice), class = "scientometrics_bad_input")
})

test_that("a title is matched as whole words and a reference to several papers points to each", {
  papers <- data.frame(SR = c("A", "B", "C"), AU = c("KIM J", "KIM J", "LEE A"), TI = c("NETWORKS", "NETWORKS", "NET"),
                       PY = c(2018, 2018, 2018),
                       CR = c(NA, NA, "KIM J., NETWORKS, J A, (2018); LEE A., NETWORKS OF NETS, (2018)"))
  expect_message(links <- match_references(papers), "1 point to several papers")
  # KIM J., NETWORKS (2018) is the title of A and of B; NET is not a word of NETWORKS OF NETS.
  expect_identical(links$matches$cited, c("A", "B"))
  expect_equal(links$matches$candidates, c(2, 2))
  expect_equal(links$matching$several_papers, c(0, 1, 0))
})

# ---- local_citations_of and historiograph_of ---------------------------------------------

test_that("local_citations_of() returns bibnets' scores, and the scores of the authors", {
  skip_if_not_installed("bibnets")
  scores <- quietly(local_citations_of(cites()))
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
  tidy <- quietly(as_tidy(cites()))
  tidy$id <- paste0("P", 1:4)
  expect_equal(quietly(local_citations_of(tidy))$local_citations$lcs, lcs$lcs)
  expect_error(local_citations_of(cites(), by = "isbn"), class = "scientometrics_bad_input")
  expect_error(local_citations_of(cites(), references = "nothing"), class = "scientometrics_bad_input")
})

test_that("local_citations_of() equals bibliometrix::localCitations() but for the accent bibliometrix misses", {
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("bibnets")
  M <- cites()
  M$SR_FULL <- M$SR
  M$DE <- NA
  M$ID <- NA
  theirs <- bibliometrix::localCitations(M)$Papers
  ours <- quietly(local_citations_of(M, by = "title"))$local_citations
  # bibliometrix compares KONIG with the accented KONIG letter by letter and misses paper 4's citation of paper 3.
  expect_equal(theirs$LCS[match(M$SR, theirs$Paper)], c(2, 0, 0, 0))
  expect_equal(ours$lcs[match(M$SR, ours$id)], c(2, 0, 1, 0))
})

test_that("historiograph_of() returns bibnets' nodes and edges", {
  skip_if_not_installed("bibnets")
  history <- quietly(historiograph_of(cites(), n = 2))
  expect_named(history, c("historiograph", "edges", "matching"))
  # The two most locally cited: paper 1 (2), then paper 2 (1, before paper 3 in the data).
  expect_identical(history$historiograph$id, c("KIM J, 2018, J A", "LEE A, 2020, J B"))
  # Three citations reach them: 2 -> 1, 3 -> 1, 3 -> 2.
  expect_equal(nrow(history$edges), 3)
  expect_true(all(history$edges$year_from >= history$edges$year_to))
  # min_lcs = 2 keeps paper 1 alone.
  expect_equal(nrow(quietly(historiograph_of(cites(), min_lcs = 2))$historiograph), 1)
})

# ---- figures ------------------------------------------------------------------------------

test_that("every result of the citations has a figure", {
  built <- \(x) inherits(ggplot2::ggplot_build(plot(x)), "ggplot_built")
  expect_true(built(quietly(author_production(cites(), current_year = 2025))))
  expect_true(built(quietly(cited_references(cites()))))
  expect_true(built(quietly(cited_references(cites(), field = "author"))))
  expect_true(built(quietly(reference_years(cites()))))
  skip_if_not_installed("bibnets")
  expect_true(built(quietly(local_citations_of(cites()))))
  expect_true(built(quietly(historiograph_of(cites()))))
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

test_that("the historiograph writes each name to the right of its paper", {
  skip_if_not_installed("bibnets")
  layers <- ggplot2::ggplot_build(plot(quietly(historiograph_of(cites()))))$data
  named <- layers[[which(vapply(layers, \(layer) "label" %in% names(layer), logical(1)))]]
  expect_true(all(named$hjust == 0))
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

test_that("cited_references(field = \"source\") counts the sources the references cite", {
  papers <- data.frame(CR = c("Lee A., T1, J One, 1, pp. 1-9, (2001); Kim J., T2, J One, 2, pp. 3-4, (2005)",
                              "Lee A., T1, J One, 1, pp. 1-9, (2001); Park S., T3, J Two, 3, pp. 5-6, (2008)",
                              "A manual, (2013)"),
                       PY = 2010:2012, stringsAsFactors = FALSE)
  expect_message(sources <- cited_references(papers, field = "source"), "1 of 4 distinct references name no source")
  table <- sources[[1]]
  # J One: three references in two papers, two distinct references; J Two: one.
  expect_identical(table$source, c("J ONE", "J TWO"))
  expect_equal(table$citations, c(3, 1))
  expect_equal(table$papers, c(2, 1))
  expect_equal(table$references, c(2, 1))
})

