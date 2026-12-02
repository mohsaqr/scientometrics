quiet <- function(expr) suppressMessages(expr)

# The focal paper F (2000) cites A and B. Citers in 2001-2005: P1 and P6 cite F only (type i); P2 cites F and
# A (type j); P3 cites A only and P5 cites A and B (type k). P4 cites F in 2010, after the window.
focal_ref <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
a_ref <- "Smith A., Old work, J X, 1, pp. 1-9, (1990)"
b_ref <- "Jones B., Older work, J Y, 2, pp. 3-4, (1991)"
papers <- data.frame(
  id = c("F", "P1", "P2", "P3", "P4", "P5", "P6"),
  AU = c("Focal A.", "One B.", "Two C.", "Three D.", "Four E.", "Five F.", "Six G."),
  TI = c("A FOCAL STUDY", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX"),
  PY = c(2000, 2002, 2003, 2004, 2010, 2001, 2002),
  CR = c(paste(a_ref, b_ref, sep = "; "), focal_ref, paste(focal_ref, a_ref, sep = "; "), a_ref, focal_ref,
         paste(b_ref, a_ref, sep = "; "), focal_ref),
  stringsAsFactors = FALSE
)

# The fixture with one paper in each of 2005-2009 citing an unrelated work: every year from 2000 to 2010 holds
# a paper with references, and F's counts are unchanged (the filler cites none of F, A or B).
filled_papers <- function() {
  filler <- data.frame(id = paste0("Z", 2005:2009), AU = paste0("Filler", LETTERS[1:5], " Z."),
                       TI = paste("FILLER", LETTERS[1:5]), PY = 2005:2009,
                       CR = "Zed Z., Unrelated work, J Z, 9, pp. 70-79, (1980)", stringsAsFactors = FALSE)
  rbind(papers, filler)
}

# A bibliography from a citation graph: `nodes` (name, year) are papers of the corpus, `outside` names works
# outside it; `edges` (from, to) are citations. Each paper gets a distinct letter-only author and title, and is
# cited by a Scopus-style reference that the title rule matches.
bibliography_of <- function(nodes, edges, outside = character()) {
  family <- vapply(seq_along(nodes$name), \(i) paste(rev(LETTERS[c(i %% 26 + 1, i %/% 26 + 1)]), collapse = ""),
                   character(1))
  family <- paste0("Q", family)
  reference <- c(
    stats::setNames(sprintf("%s A., Topic %s findings, J Corpus, 1, pp. %d-%d, (%d)", family, family,
                            100 + 10 * seq_along(family), 105 + 10 * seq_along(family), nodes$year), nodes$name),
    stats::setNames(sprintf("Old%s B., Old work %s, J Old, 1, pp. %d-%d, (1950)",
                            vapply(seq_along(outside), \(i) paste(LETTERS[c(i %/% 26 + 1, i %% 26 + 1)], collapse = ""),
                                   character(1)), outside,
                            5000 + 10 * seq_along(outside), 5005 + 10 * seq_along(outside)), outside))
  references <- vapply(nodes$name, \(name) {
    to <- edges$to[edges$from == name]
    if (length(to) == 0L) NA_character_ else paste(reference[to], collapse = "; ")
  }, character(1))
  data.frame(id = nodes$name, AU = paste0(family, " A."), TI = paste("TOPIC", family, "FINDINGS"),
             PY = nodes$year, CR = unname(references), stringsAsFactors = FALSE)
}

# D written from the formula on the graph itself, by matrix algebra: A[v, u] = 1 when v cites u, and the
# coupling A A' counts the references two papers share. Independent of the package's code.
formula_disruption <- function(nodes, edges, window) {
  names <- union(nodes$name, union(edges$from, edges$to))
  A <- matrix(0, length(names), length(names), dimnames = list(names, names))
  A[cbind(edges$from, edges$to)] <- 1
  coupling <- tcrossprod(A)
  year <- stats::setNames(nodes$year, nodes$name)[names]
  vapply(nodes$name, \(f) {
    later <- !is.na(year) & year > year[[f]] & year <= year[[f]] + window
    cites_f <- A[, f] == 1 & later
    shares <- coupling[, f] > 0 & later
    total <- sum(cites_f | shares)
    if (total == 0 || sum(A[f, ]) == 0) NA_real_ else (sum(cites_f & !shares) - sum(cites_f & shares)) / total
  }, numeric(1))
}

test_that("citation_disruption() counts the three kinds of citers by hand", {
  result <- quiet(citation_disruption(papers, shared = 2))
  table <- result$disruption
  expect_named(table, c("paper", "year", "references", "citations", "n_i", "n_j", "n_k", "disruption",
                        "disruption_nok", "disruption_shared", "window_complete"))
  focal <- subset(table, paper == "F")
  # i = P1, P6; j = P2; k = P3, P5; P4 is outside the window.
  expect_equal(c(focal$references, focal$citations, focal$n_i, focal$n_j, focal$n_k), c(2, 3, 2, 1, 2))
  expect_equal(focal$disruption, (2 - 1) / 5)
  expect_equal(focal$disruption_nok, (2 - 1) / 3)
  # Sharing at least 2 references: P2 shares only A, so it counts as i; of the k, only P5 shares both.
  expect_equal(focal$disruption_shared, (3 - 0) / 4)
  # The window 2001-2005 holds 2005, a year with no paper in the data: it is not seen whole (Codex D5; before,
  # only years with papers but no references counted).
  expect_false(focal$window_complete)
})

test_that("a pure disruptor scores 1 and a pure consolidator -1", {
  nodes <- data.frame(name = c("F", "C1", "C2", "C3"), year = c(2000, 2001, 2002, 2003))
  # Disruptor: every citer cites F and none of F's references (R1, R2), and nobody else cites them.
  disruptor <- bibliography_of(nodes, data.frame(from = c("F", "F", "C1", "C2", "C3"),
                                                 to = c("R1", "R2", "F", "F", "F")), outside = c("R1", "R2"))
  focal <- subset(quiet(citation_disruption(disruptor, by = "title"))$disruption, paper == "F")
  expect_equal(c(focal$n_i, focal$n_j, focal$n_k, focal$disruption, focal$disruption_nok), c(3, 0, 0, 1, 1))
  # Consolidator: every citer cites F together with one of its references.
  consolidator <- bibliography_of(nodes, data.frame(from = c("F", "F", "C1", "C1", "C2", "C2", "C3", "C3"),
                                                    to = c("R1", "R2", "F", "R1", "F", "R2", "F", "R1")),
                                  outside = c("R1", "R2"))
  focal <- subset(quiet(citation_disruption(consolidator, by = "title"))$disruption, paper == "F")
  expect_equal(c(focal$n_i, focal$n_j, focal$n_k, focal$disruption, focal$disruption_nok), c(0, 3, 0, -1, -1))
})

test_that("the example of Funk's cdindex gives its published value 1/6", {
  # The graph of the cdindex README (Funk 2017): 4Z (1995) cites 0Z-3Z. cdindex 1.0.20 gives 0.1667 for 4Z
  # with a delta of 5 years and 0.5 with 2 years.
  nodes <- data.frame(name = c("0Z", "1Z", "2Z", "3Z", "4Z", "5Z", "6Z", "7Z", "8Z", "9Z", "10Z"),
                      year = c(1992, 1992, 1993, 1993, 1995, 1997, 1998, 1999, 1999, 1998, 1997))
  edges <- data.frame(from = c("4Z", "4Z", "4Z", "4Z", "5Z", "6Z", "6Z", "7Z", "8Z", "9Z", "9Z", "9Z", "10Z"),
                      to = c("2Z", "0Z", "1Z", "3Z", "2Z", "2Z", "4Z", "4Z", "4Z", "4Z", "1Z", "3Z", "4Z"))
  bib <- bibliography_of(nodes, edges)
  five <- subset(quiet(citation_disruption(bib, by = "title"))$disruption, paper == "4Z")
  expect_equal(c(five$n_i, five$n_j, five$n_k), c(3, 2, 1))
  expect_equal(five$disruption, 1 / 6)
  expect_equal(subset(quiet(citation_disruption(bib, window = 2, by = "title"))$disruption, paper == "4Z")$disruption,
               0.5)
})

test_that("citation_disruption() agrees with the formula on random networks", {
  checks <- vapply(seq_len(5), \(seed) {
    set.seed(seed)
    nodes <- data.frame(name = sprintf("P%02d", seq_len(40)), year = sort(sample(2000:2008, 40, replace = TRUE)))
    outside <- sprintf("W%02d", seq_len(15))
    edges <- unique(do.call(rbind, lapply(seq(2, 40), \(p) {
      earlier <- nodes$name[nodes$year <= nodes$year[p] & seq_len(40) != p]
      to <- c(sample(earlier, min(length(earlier), rpois(1, 2))), sample(outside, rpois(1, 2) + 1))
      data.frame(from = rep(nodes$name[p], length(to)), to = to)
    })))
    table <- quiet(citation_disruption(bibliography_of(nodes, edges, outside), by = "title", min_citations = 0))$disruption
    expected <- formula_disruption(nodes, edges, window = 5)
    isTRUE(all.equal(table$disruption, unname(expected[table$paper])))
  }, logical(1))
  expect_true(all(checks))
})

test_that("disruption is NA without references or without citers, never 0 or 1", {
  table <- quiet(citation_disruption(papers))$disruption
  # P1 cites only F and is cited by nobody: no disruption.
  expect_true(is.na(subset(table, paper == "P1")$disruption))
  # A paper without references is given none, though its citations are still counted.
  no_refs <- papers
  no_refs$CR[no_refs$id == "F"] <- NA
  focal <- subset(quiet(citation_disruption(no_refs))$disruption, paper == "F")
  expect_equal(c(focal$references, focal$citations, focal$n_i), c(0, 3, 3))
  expect_true(is.na(focal$disruption))
  # min_citations = 0 gives the formula's 0 for an uncited paper whose references have citers: P5 (2001) cites
  # A and B, which P2 (2003) and P3 (2004) cite; nobody cites P5.
  zero <- subset(quiet(citation_disruption(papers, min_citations = 0))$disruption, paper == "P5")
  expect_equal(c(zero$citations, zero$n_k, zero$disruption), c(0, 2, 0))
})

test_that("min_references and min_citations leave papers below them without a disruption", {
  focal <- \(...) subset(quiet(citation_disruption(papers, ...))$disruption, paper == "F")
  expect_equal(focal(min_references = 2)$disruption, 0.2)
  expect_true(is.na(focal(min_references = 3)$disruption))
  expect_equal(focal(min_references = 3)$n_i, 2)
  expect_true(is.na(focal(min_citations = 4)$disruption))
  expect_equal(subset(quiet(citation_disruption(papers, min_references = 3))$years, year == 2000)$scored, 0)
})

test_that("a paper's reference to itself is not one of its references", {
  # Regression: F citing itself made every citer of F a citer of one of its references, so F scored -1.
  self <- papers
  self$CR[self$id == "F"] <- paste(a_ref, b_ref, focal_ref, sep = "; ")
  expect_message(table <- citation_disruption(self, shared = 2)$disruption, "to itself are not counted")
  expect_equal(subset(table, paper == "F"), subset(quiet(citation_disruption(papers, shared = 2))$disruption, paper == "F"))
})

test_that("a cited paper of the data is one work, whatever the spelling of its references", {
  # Regression: G was known by title matching as a cited paper and by its key as a reference. F cites G without
  # pages (key from the title), C cites F and G with pages (key from the first page): both references match G
  # by title, so C cites a reference of F and is of type j. Before, the two keys differed and C counted as i.
  g_bare <- "Gee A., The g study, J G, 3, (1995)"
  g_paged <- "Gee A., The g study, J G, 3, pp. 30-40, (1995)"
  f_paged <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
  two_spellings <- data.frame(id = c("G", "F", "C"), AU = c("Gee A.", "Focal A.", "Cee C."),
                              TI = c("THE G STUDY", "A FOCAL STUDY", "C"), PY = c(1995, 2000, 2002),
                              CR = c(a_ref, paste(g_bare, b_ref, sep = "; "), paste(f_paged, g_paged, sep = "; ")))
  focal <- subset(quiet(citation_disruption(two_spellings, by = "title"))$disruption, paper == "F")
  expect_equal(c(focal$n_i, focal$n_j, focal$n_k, focal$disruption), c(0, 1, 0, -1))
})

test_that("the window and the years table follow from the data", {
  short <- quiet(citation_disruption(papers, window = 2))$disruption
  # In 2001-2002: P1 and P6 (i) and P5 (k); P2 (2003) is outside.
  expect_equal(unlist(subset(short, paper == "F")[c("n_i", "n_j", "n_k")]), c(n_i = 2, n_j = 0, n_k = 1))
  years <- quiet(citation_disruption(papers))$years
  expect_equal(years$year, sort(unique(papers$PY)))
  expect_equal(sum(years$papers), nrow(papers))
  expect_equal(subset(years, year == 2000)$mean_disruption, 0.2)
  expect_false(subset(years, year == 2010)$window_complete)
})

test_that("invariants: order, relabelling, an isolated paper, bounds", {
  one <- quiet(citation_disruption(papers))$disruption
  set.seed(3)
  shuffled <- papers[sample(nrow(papers)), ]
  two <- quiet(citation_disruption(shuffled))$disruption
  two <- two[match(one$paper, two$paper), ]
  rownames(two) <- NULL
  expect_equal(one, two)
  # New identifiers change nothing but the identifiers.
  relabelled <- transform(papers, id = paste0("new_", id))
  three <- quiet(citation_disruption(relabelled))$disruption
  expect_equal(three[names(three) != "paper"], one[names(one) != "paper"])
  # A paper that cites nothing and that nobody cites changes no other paper.
  isolated <- rbind(papers, data.frame(id = "Z", AU = "Zed Z.", TI = "ALONE", PY = 2002, CR = NA))
  four <- quiet(citation_disruption(isolated))$disruption
  expect_equal(subset(four, paper != "Z"), one, ignore_attr = TRUE)
  # Bounds: D and D without k lie in [-1, 1], |D| <= |D_nok|, citations = n_i + n_j.
  every <- quiet(citation_disruption(papers, min_citations = 0))$disruption
  scored <- subset(every, !is.na(disruption) & citations > 0)
  expect_true(all(abs(scored$disruption) <= 1 & abs(scored$disruption_nok) <= 1))
  expect_true(all(abs(scored$disruption) <= abs(scored$disruption_nok)))
  expect_equal(every$citations, every$n_i + every$n_j)
})

test_that("two cores give the same counts as one", {
  skip_on_os("windows")
  expect_equal(quiet(citation_disruption(papers, cores = 2)), quiet(citation_disruption(papers)))
})

test_that("citation_disruption() refuses bad arguments by class", {
  bad <- \(...) expect_error(quiet(citation_disruption(...)), class = "scientometrics_bad_input")
  bad(papers, window = 0)
  bad(papers, window = Inf)
  bad(papers, shared = 0.5)
  bad(papers, min_citations = -1)
  bad(papers, min_citations = 1.5)
  bad(papers, min_references = 0)
  bad(papers, cores = Inf)
  bad(papers, identity = NULL)
  bad(papers, identity = "title")
  bad(papers, by = "author")
  bad(papers, sep = NA)
  bad(papers[0, ])
  bad(papers, shared_variant = "symmetric")
  bad(transform(papers, PY = replace(PY, 2, Inf)))
  bad(transform(papers, PY = replace(PY, 2, 2002.5)))
  # The fixture has no paper in 2005-2009, so no window is complete; a paper citing an unrelated work in each of
  # those years completes the windows that end by 2010, and the figure has years to draw.
  expect_s3_class(plot(quiet(citation_disruption(filled_papers()))), "ggplot")
})

test_that("missing columns are named as the user knows them", {
  tidy <- data.frame(id = papers$id, authors = papers$AU, title = papers$TI, year = papers$PY)
  expect_error(citation_disruption(tidy), class = "scientometrics_bad_input")
  expect_error(citation_disruption(tidy), "`references`")
  expect_error(citation_disruption(papers[c("id", "CR")]), "`year`")
  expect_error(quiet(citation_disruption(transform(papers, CR = NA))), "both a `year` and `references`")
})

test_that("years whose papers hold no references are counted and named", {
  gap <- papers
  gap$CR[gap$PY %in% c(2003, 2004)] <- NA
  # 2003-2004 have papers without references; 2005-2009 have no paper at all (Codex D5: both hide citers).
  expect_message(citation_disruption(gap), "no paper of 2003-2009 holds references \\(2005-2009: no paper in the data\\)")
  years <- quiet(citation_disruption(gap))$years
  expect_equal(subset(years, year %in% c(2003, 2004))$with_references, c(0, 0))
  expect_equal(.dr_runs(c(1967, 1968, 1969, 1984, 1990)), "1967-1969, 1984, 1990")
})

test_that("a window holding a year without references is not complete", {
  gap <- filled_papers()
  gap$CR[gap$PY == 2003] <- NA
  table <- quiet(citation_disruption(gap))$disruption
  # F (2000) has 2003 in its window; P6 (2002) too; P3 (2004) has 2005-2009, each with a paper holding a
  # reference, and ends by 2010, the last year.
  expect_false(subset(table, paper == "F")$window_complete)
  expect_false(subset(table, paper == "P6")$window_complete)
  expect_true(subset(table, paper == "P3")$window_complete)
})

test_that("a window holding a year with no paper at all is not complete (Codex D5)", {
  # Codex's case: a focal paper of 2000, a citer of 2002, no paper of 2001; window 2. Before the fix the window
  # was complete because a year absent from the data was not looked for.
  two <- data.frame(id = c("F", "C"), AU = c("Focal A.", "Cite C."), TI = c("A FOCAL STUDY", "C"), PY = c(2000, 2002),
                    CR = c(a_ref, paste(focal_ref, a_ref, sep = "; ")))
  expect_message(table <- citation_disruption(two, window = 2)$disruption, "2001: no paper in the data")
  expect_identical(table$window_complete, c(FALSE, FALSE))
  # With a paper of 2001 holding a reference the window of F is whole.
  three <- rbind(two, data.frame(id = "M", AU = "Mid M.", TI = "M", PY = 2001, CR = b_ref))
  expect_true(subset(quiet(citation_disruption(three, window = 2))$disruption, paper == "F")$window_complete)
  # The window ending exactly at the last year is whole; one running past it is not.
  expect_identical(subset(quiet(citation_disruption(three, window = 2))$disruption, paper == "M")$window_complete, FALSE)
})

test_that("data with no dated paper holding a reference is refused by class, not by a parallel error", {
  # Review 2026-11-30: with every year missing, the empty set of focal papers reached mclapply(mc.cores = 0).
  undated <- transform(papers, PY = NA)
  expect_error(quiet(citation_disruption(undated)), class = "scientometrics_bad_input")
  only_years <- transform(papers, CR = "(1999)")
  expect_error(quiet(citation_disruption(only_years)), class = "scientometrics_bad_input")
})

# ---- Codex review of 2026-11-30 ----------------------------------------------------------------

test_that("a reference of a paper to itself written by that paper alone is not a reference (Codex D2)", {
  # F cites itself and A; Q (2001) cites A only. Before the fix the matcher dropped F's self-reference from the
  # links and F kept it as a work outside the data: references = 2.
  two <- data.frame(id = c("F", "Q"), AU = c("Focal A.", "Q B."), TI = c("A FOCAL STUDY", "Q"), PY = c(2000, 2001),
                    CR = c(paste(focal_ref, a_ref, sep = "; "), a_ref))
  expect_message(table <- citation_disruption(two)$disruption, "1 references of a paper to itself")
  expect_equal(subset(table, paper == "F")$references, 1)
  expect_equal(c(subset(table, paper == "F")$n_k, subset(table, paper == "F")$citations), c(1, 0))
})

test_that("the order of two spellings of one work changes nothing (Codex D3)", {
  # F cites S in two spellings with one key (SMITH|1995|P5); only the first is matched to S by its title.
  s1 <- "Smith J., Old work revisited, Journal X, 3, pp. 5-9, (1995)"
  s2 <- "Smith J., Old wrk revisited, J. X, 3, pp. 5-9, (1995)"
  corpus <- \(cell) data.frame(id = c("S", "F", "C1", "C2"), AU = c("Smith J.", "Focal A.", "C B.", "D B."),
                               TI = c("OLD WORK REVISITED", "FOCAL", "C", "D"), PY = c(1995, 2000, 2001, 2002),
                               CR = c(NA, cell, "Focal A., Focal, J F, 1, pp. 1-2, (2000)", s1))
  one_way <- quiet(citation_disruption(corpus(paste(s2, s1, sep = "; "))))$disruption
  other_way <- quiet(citation_disruption(corpus(paste(s1, s2, sep = "; "))))$disruption
  expect_identical(one_way, other_way)
  # Hand-counted: F's one reference is S; C1 cites F alone (i), C2 cites S alone (k): D = (1 - 0) / 2.
  focal <- subset(one_way, paper == "F")
  expect_equal(c(focal$references, focal$n_i, focal$n_j, focal$n_k, focal$disruption), c(1, 1, 0, 1, 0.5))
  # A spelling the matching missed, cited by a later paper, is a citation of S too.
  aliased <- corpus(s1)
  aliased$CR[4] <- s2
  expect_message(citation_disruption(aliased), "1 citations between papers come from a spelling the matching missed")
  # Not when that spelling states a DOI other than S's: it is another work, as in the matching.
  stated <- aliased
  stated$DI <- c("10.1234/s", NA, NA, NA)
  stated$CR[4] <- paste0(s2, ", DOI 10.1234/other")
  graph <- quiet(.dr_graph(.bb_check(stated), c("doi", "title"), "work", ";", stated$id, 1))
  expect_equal(graph$aliased, 0)
  expect_false(any(graph$paper_edges$citing == 4L))
})

test_that("DIl: the threshold variant and the CrossDI variant, by hand (Codex D1)", {
  # F (2000) cites A and B. In 2001-2002: I cites F; J1 cites F, A; J2 cites F, A, B; K1 cites A; K2 cites A, B.
  b_paper <- "Jones B., Older work, J Y, 2, pp. 3-4, (1991)"
  hand <- data.frame(id = c("F", "I", "J1", "J2", "K1", "K2"), AU = c("Focal A.", "I A.", "J A.", "J B.", "K A.", "K B."),
                     TI = c("A FOCAL STUDY", "I", "J1", "J2", "K1", "K2"), PY = c(2000, 2001, 2001, 2002, 2002, 2002),
                     CR = c(paste(a_ref, b_paper, sep = "; "), focal_ref, paste(focal_ref, a_ref, sep = "; "),
                            paste(focal_ref, a_ref, b_paper, sep = "; "), a_ref, paste(a_ref, b_paper, sep = "; ")))
  value <- \(variant, l) subset(quiet(citation_disruption(hand, window = 2, shared = l, shared_variant = variant))$disruption,
                                paper == "F")$disruption_shared
  # D = (1 - 2) / 5. Threshold, l = 2: i = I, J1; j = J2; k = K2: (2 - 1) / 4. CrossDI, l = 2: (N_F - N_B) /
  # (N_F + N_B + N_R) = (1 - 1) / (1 + 1 + 2). l = 1: both are D.
  expect_equal(value("threshold", 2), 0.25)
  expect_equal(value("crossdi", 2), 0)
  expect_equal(c(value("threshold", 1), value("crossdi", 1)), c(-0.2, -0.2))
  # l = 3: threshold (3 - 0) / 3; CrossDI (1 - 0) / (1 + 0 + 2).
  expect_equal(c(value("threshold", 3), value("crossdi", 3)), c(1, 1 / 3))
})

test_that("each ratio is NA on its own zero denominator (Codex D6)", {
  # F has no citer in the window, but K2 cites its references: n_k = 1, D = 0, no-k and DIl (l = 5) undefined.
  k_only <- data.frame(id = c("F", "K"), AU = c("Focal A.", "K B."), TI = c("A FOCAL STUDY", "K"), PY = c(2000, 2001),
                       CR = c(paste(a_ref, b_ref, sep = "; "), paste(a_ref, b_ref, sep = "; ")))
  focal <- subset(quiet(citation_disruption(k_only, min_citations = 0))$disruption, paper == "F")
  expect_equal(c(focal$n_i, focal$n_j, focal$n_k, focal$disruption), c(0, 0, 1, 0))
  expect_true(is.na(focal$disruption_nok) && is.na(focal$disruption_shared))
})

test_that("a reference stating another DOI stays an outside work on the paper that cites both (Codex X6)", {
  a_doi <- "Smith J., Old work revisited, Journal X, 3, pp. 5-9, (1995), DOI 10.1234/a"
  b_doi <- "Smith J., Unrelated work, Journal Y, 3, pp. 5-9, (1995), DOI 10.1234/b"
  case <- \(cell) data.frame(id = c("S", "F", "C1", "C2"), AU = c("Smith J.", "Focal A.", "C B.", "D B."),
                             TI = c("OLD WORK REVISITED", "FOCAL", "C", "D"), PY = c(1995, 2000, 2001, 2002),
                             DI = c("10.1234/a", NA, NA, NA),
                             CR = c(NA, cell, paste("Focal A., Focal, J F, 1, pp. 1-2, (2000)", a_doi, sep = "; "), b_doi))
  # Hand-counted: F cites S and the other work (same key, other DOI); C1 cites F and S (j), C2 the other work (k).
  for_order <- \(cell) subset(quiet(citation_disruption(case(cell)))$disruption, paper == "F")
  one <- for_order(paste(a_doi, b_doi, sep = "; "))
  other <- for_order(paste(b_doi, a_doi, sep = "; "))
  expect_equal(c(one$references, one$n_i, one$n_j, one$n_k, one$disruption), c(2, 0, 1, 1, -0.5))
  expect_identical(one, other)
  # A paper citing itself and that other work keeps the other work, and its citer counts as k.
  self <- data.frame(id = c("F", "Q"), AU = c("Smith J.", "Q B."), TI = c("OLD WORK REVISITED", "Q"),
                     PY = c(1995, 2000), DI = c("10.1234/a", NA),
                     CR = c(paste(a_doi, b_doi, sep = "; "), paste(b_doi, b_ref, sep = "; ")))
  focal <- subset(quiet(citation_disruption(self, min_citations = 0, by = "doi"))$disruption, paper == "F")
  expect_equal(c(focal$references, focal$n_k, focal$disruption), c(1, 1, 0))
})

test_that("a reference matching papers with equal titles is left out of the citation graph (Codex X5)", {
  tie <- data.frame(id = c("A", "B", "F"), AU = c("Smith J.", "Smith J.", "Focal A."),
                    TI = c("ATTENTION", "ATTENTION", "FOCAL"), PY = c(2001, 2001, 2005),
                    CR = c(NA, NA, "Smith J., Attention, J X, 1, (2001)"))
  graph <- quiet(.dr_graph(.bb_check(tie), c("doi", "title"), "work", ";", tie$id, 1))
  # The reference names A or B, not both: neither gets a citation; F keeps it as a work outside the data.
  expect_equal(nrow(graph$paper_edges), 0L)
  expect_equal(nrow(graph$work_edges), 1L)
})

# ---- Added in the documentation review: the example of the help page, worked by hand ------------

# F (2000) cites A. P1 (2001) and P2 (2002) cite F alone, P3 (2003) cites F and A, P4 (2004) cites A alone.
help_papers <- function() {
  f_ref <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
  a_ref <- "Smith A., Old work, J X, 1, pp. 1-9, (1990)"
  data.frame(id = c("F", "P1", "P2", "P3", "P4"), authors = c("Focal A.", "One B.", "Two C.", "Three D.", "Four E."),
             title = c("A focal study", "One", "Two", "Three", "Four"), year = 2000:2004,
             references = c(a_ref, f_ref, f_ref, paste(f_ref, a_ref, sep = "; "), a_ref))
}

test_that("the example of the help page gives D = (2 - 1) / 4, and the counts of every paper, by hand", {
  result <- quiet(citation_disruption(help_papers(), shared = 1))
  table <- get_results(result, "disruption")
  # F: i = P1, P2; j = P3; k = P4. D = 1 / 4; without k, 1 / 3.
  focal <- subset(table, paper == "F")
  expect_equal(c(focal$citations, focal$n_i, focal$n_j, focal$n_k), c(3, 2, 1, 1))
  expect_equal(c(focal$disruption, focal$disruption_nok, focal$disruption_shared), c(1 / 4, 1 / 3, 1 / 4))
  # P1 cites F: in 2002-2006, P2 and P3 cite F and not P1 (k = 2), and nobody cites P1, so it has no score.
  expect_equal(table$n_k, c(1, 2, 1, 1, 0))
  expect_equal(table$citations, c(3, 0, 0, 0, 0))
  expect_true(all(is.na(table$disruption[-1L])))
  # 2004 + 5 runs past the last year, 2004: no window is complete.
  expect_false(any(table$window_complete))
  years <- get_results(result, "years")
  expect_equal(years$scored, c(1, 0, 0, 0, 0))
  expect_equal(years$percent_disruptive[1L], 100)
})

test_that("citation_disruption() refuses a window of 0, a fractional window and an unknown variant by class", {
  expect_error(citation_disruption(help_papers(), window = 0), class = "scientometrics_bad_input")
  expect_error(citation_disruption(help_papers(), window = 1.5), class = "scientometrics_bad_input")
  expect_error(citation_disruption(help_papers(), min_citations = -1), class = "scientometrics_bad_input")
  expect_error(citation_disruption(help_papers(), shared_variant = "di5"), class = "scientometrics_bad_input")
})

test_that("the counts of each paper do not depend on the order of the rows", {
  forward <- get_results(quiet(citation_disruption(help_papers(), shared = 1)), "disruption")
  backward <- get_results(quiet(citation_disruption(help_papers()[5:1, ], shared = 1)), "disruption")
  backward <- backward[match(forward$paper, backward$paper), ]
  rownames(backward) <- NULL
  expect_equal(backward, forward)
})
