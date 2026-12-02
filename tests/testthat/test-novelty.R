quiet <- function(expr) suppressMessages(expr)

ref <- function(journal) sprintf("Lee A., T, %s, 1, pp. 1-9, (2001)", journal)
# Year 2020: P1 cites A, B, C (pairs AB, AC, BC); P2 cites A, B (AB); P3 cites A, D (AD); P4 cites only A.
papers <- data.frame(
  id = c("P1", "P2", "P3", "P4"),
  PY = 2020,
  CR = c(paste(ref("J A"), ref("J B"), ref("J C"), sep = "; "), paste(ref("J A"), ref("J B"), sep = "; "),
         paste(ref("J A"), ref("J D"), sep = "; "), ref("J A")),
  stringsAsFactors = FALSE
)

test_that("commonness is observed over expected pairs, by hand", {
  # N = 5 pairs; N_A = 4, N_B = 3, N_C = 2, N_D = 1; N_AB = 2.
  ab <- 2 * 5 / (4 * 3)
  ac <- 1 * 5 / (4 * 2)
  bc <- 1 * 5 / (3 * 2)
  ad <- 1 * 5 / (4 * 1)
  table <- quiet(paper_novelty(papers))$novelty
  expect_named(table, c("paper", "year", "sources", "pairs", "commonness", "novelty"))
  expect_equal(table$sources, c(3, 2, 2, 1))
  expect_equal(table$pairs, c(3, 1, 1, 0))
  # The 10th percentile of P1's three values, type 7: the lowest plus a fifth of the gap to the next.
  p1 <- ac + 0.2 * (min(ab, bc) - ac)
  expect_equal(table$commonness, c(p1, ab, ad, NA))
  expect_equal(table$novelty, -log(c(p1, ab, ad, NA)))
  # The median instead of the 10th percentile.
  expect_equal(quiet(paper_novelty(papers, percentile = 0.5))$novelty$commonness[1], bc)
})

test_that("each year is its own universe of pairs", {
  other <- papers
  other$PY <- c(2020, 2020, 2021, 2021)
  table <- quiet(paper_novelty(other))$novelty
  # 2021: only P3's pair AD, so its commonness is 1 * 1 / (1 * 1).
  expect_equal(table$commonness[3], 1)
  # 2020: AB twice of 4 pairs (AB, AC, BC, AB): N_A = 3, N_B = 3.
  expect_equal(table$commonness[2], 2 * 4 / (3 * 3))
  years <- quiet(paper_novelty(other))$years
  expect_equal(years$scored, c(2, 1))
})

test_that("novelty does not depend on the order of the papers or of the references", {
  set.seed(4)
  shuffled <- papers[sample(nrow(papers)), ]
  shuffled$CR <- vapply(strsplit(shuffled$CR, "; ", fixed = TRUE), \(r) paste(rev(r), collapse = "; "), character(1))
  one <- quiet(paper_novelty(papers))$novelty
  two <- quiet(paper_novelty(shuffled))$novelty
  two <- two[match(one$paper, two$paper), ]
  rownames(two) <- NULL
  expect_equal(one, two)
})

test_that("the pairs of a group are every pair once", {
  pairs <- .nv_pairs(c(1, 1, 1, 2, 2, 3))
  expect_equal(pairs$first, c(1, 1, 2, 4))
  expect_equal(pairs$second, c(2, 3, 3, 5))
})

test_that("paper_novelty() refuses bad arguments by class", {
  expect_error(paper_novelty(papers, percentile = 2), class = "scientometrics_bad_input")
  # match.arg() raised an unclassed error for an unknown method; now refused by class.
  expect_error(paper_novelty(papers, method = "uzzi"), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, pairs = "journals"), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, pairs = c("sources", "references", "x")), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, percentile = NA_real_), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, percentile = c(0.1, 0.5)), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, sep = ""), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, id = "nope"), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, span = c(2030, 2040)), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers[0, ]), class = "scientometrics_bad_input")
  expect_error(paper_novelty(data.frame(PY = 2020, CR = "A manual, (2013)")), class = "scientometrics_bad_input")
  expect_s3_class(plot(quiet(paper_novelty(papers))), "ggplot")
})

test_that("papers without a year are refused by class, and single-source papers have no novelty", {
  # Review 2026-11-30: with every year missing the verb failed in -log(NULL), unclassed.
  expect_error(quiet(paper_novelty(transform(papers, PY = NA))), class = "scientometrics_bad_input")
  one_source <- data.frame(PY = 2020, CR = c(ref("J A"), paste(ref("J A"), ref("J A"), sep = "; ")))
  scored <- quiet(paper_novelty(one_source))$novelty
  expect_equal(scored$pairs, c(0, 0))
  expect_true(all(is.na(scored$novelty)))
})

test_that("a missing column is named as the user names it, not by its bibliometrix tag", {
  # Review 2026-11-30 (function pages): the refusal said "no column(s) CR".
  no_references <- data.frame(id = "P1", year = 2020)
  expect_error(paper_novelty(no_references), class = "scientometrics_bad_input")
  expect_error(paper_novelty(no_references), "`references`")
  no_year <- data.frame(id = "P1", references = ref("J A"))
  expect_error(paper_novelty(no_year), "`year`")
  expect_error(quiet(paper_novelty(data.frame(year = 2020, references = NA_character_))),
               class = "scientometrics_bad_input")
})

test_that("tidy column names give the same result as bibliometrix tags", {
  tidy <- data.frame(id = papers$id, year = papers$PY, references = papers$CR)
  expect_equal(quiet(paper_novelty(tidy))$novelty, quiet(paper_novelty(papers))$novelty)
})

# A corpus built from known sources: one reference per (paper, journal, work).
corpus <- function(cited, year = 2020) {
  data.frame(id = names(cited), PY = year,
             CR = vapply(cited, \(journals) paste(sprintf("Au%d B., Work %d, J %s, 1, pp. 1-9, (1999)",
                                                           seq_along(journals), seq_along(journals), journals),
                                                   collapse = "; "), character(1)),
             stringsAsFactors = FALSE)
}

# Explicit oracle written from Lee et al.'s procedure: every pair listed by combn(), counted with table().
oracle <- function(cited, percentile, pairs) {
  listed <- do.call(rbind, lapply(names(cited), \(paper) {
    labels <- if (pairs == "sources") sort(unique(cited[[paper]])) else cited[[paper]]
    if (length(labels) < 2L) return(NULL)
    chosen <- utils::combn(length(labels), 2L)
    one <- labels[chosen[1L, ]]
    two <- labels[chosen[2L, ]]
    data.frame(paper = paper, i = pmin(one, two), j = pmax(one, two))
  }))
  key <- paste(listed$i, listed$j)
  n_ij <- table(key)
  n_s <- table(c(listed$i, listed$j[listed$i != listed$j]))
  value <- as.numeric(n_ij[key]) * nrow(listed) / (as.numeric(n_s[listed$i]) * as.numeric(n_s[listed$j]))
  vapply(split(value, factor(listed$paper, levels = unique(listed$paper))),
         \(v) unname(stats::quantile(v, percentile, type = 7)), numeric(1))
}

test_that("commonness equals an explicit pair-by-pair oracle on random corpora, both kinds of pairs", {
  set.seed(11)
  checks <- expand.grid(run = 1:6, percentile = c(0, 0.1, 0.5, 1), pairs = c("sources", "references"),
                        stringsAsFactors = FALSE)
  agree <- unlist(Map(\(run, percentile, pairs) {
    n_papers <- sample(3:25, 1L)
    cited <- stats::setNames(lapply(seq_len(n_papers), \(p) sample(LETTERS[1:8], sample(1:9, 1L), replace = TRUE,
                                                                     prob = 1 / (1:8))),
                             sprintf("P%02d", seq_len(n_papers)))
    table <- quiet(paper_novelty(corpus(cited), percentile = percentile, pairs = pairs))$novelty
    truth <- oracle(cited, percentile, pairs)
    scored <- table[!is.na(table$commonness), ]
    isTRUE(all.equal(stats::setNames(scored$commonness, scored$paper), truth[scored$paper])) &&
      setequal(scored$paper, names(truth))
  }, checks$run, checks$percentile, checks$pairs))
  expect_true(all(agree))
})

test_that("pairs = 'references' counts every pair of references, as Lee et al.", {
  # P1 cites A twice (two works) and B once: reference pairs AA, AB, AB. P2 cites A and B once: AB.
  cited <- list(P1 = c("A", "A", "B"), P2 = c("A", "B"))
  table <- quiet(paper_novelty(corpus(cited), pairs = "references", percentile = 0))$novelty
  # N = 4; N_AA = 1, N_AB = 3; N_A = 4 (AA counts once), N_B = 3.
  expect_equal(table$pairs, c(3, 1))
  expect_equal(table$commonness, c(min(1 * 4 / (4 * 4), 3 * 4 / (4 * 3)), 3 * 4 / (4 * 3)))
  # With one reference per source in every paper, both kinds of pairs are the same pairs.
  single <- list(P1 = c("A", "B", "C"), P2 = c("A", "B"), P3 = c("A", "D"))
  expect_equal(quiet(paper_novelty(corpus(single), pairs = "references"))$novelty,
               quiet(paper_novelty(corpus(single), pairs = "sources"))$novelty)
  # One source cited by two works: no pair of sources, but one pair of references.
  alone <- quiet(paper_novelty(corpus(list(P1 = c("A", "A"))), pairs = "references"))$novelty
  expect_equal(c(alone$pairs, alone$commonness, alone$novelty), c(1, 1, 0))
  # A commonness of exactly 1 gives novelty 0, not -0 (printed "-0.000" on the function page).
  expect_identical(1 / alone$novelty, Inf)
})

test_that("invariants: relabelling sources, duplicating a year, one paper alone, a rare pair", {
  cited <- list(P1 = c("A", "B", "C", "A"), P2 = c("A", "B"), P3 = c("A", "D"), P4 = c("B", "C", "D", "E"))
  base <- quiet(paper_novelty(corpus(cited)))$novelty
  # Renaming the journals changes nothing.
  renamed <- lapply(cited, \(j) c(A = "Q", B = "R", C = "S", D = "T", E = "U")[j])
  expect_equal(quiet(paper_novelty(corpus(renamed)))$novelty, base)
  # Every paper of the year twice (under new identifiers): N_ij, N_i and N all double, commonness unchanged.
  doubled <- c(cited, stats::setNames(cited, paste0(names(cited), "b")))
  both <- lapply(c("sources", "references"), \(kind) {
    one <- quiet(paper_novelty(corpus(cited), pairs = kind))$novelty
    two <- quiet(paper_novelty(corpus(doubled), pairs = kind))$novelty
    expect_equal(two$commonness, rep(one$commonness, 2))
  })
  # One paper alone in its year with k sources: N_ij = 1, N_i = k - 1, N = k (k - 1) / 2.
  k <- 5
  alone <- quiet(paper_novelty(corpus(list(P1 = LETTERS[seq_len(k)]))))$novelty
  expect_equal(alone$commonness, k / (2 * (k - 1)))
  # A paper citing two sources nobody else cites: commonness N (all pairs of the year), novelty -log(N).
  rare <- quiet(paper_novelty(corpus(c(cited, list(P5 = c("Y", "Z"))))))$novelty
  n_pairs <- sum(rare$pairs)
  expect_equal(rare$commonness[5], n_pairs)
  expect_equal(rare$novelty[5], -log(n_pairs))
  # A higher percentile never gives a lower commonness.
  low <- quiet(paper_novelty(corpus(cited), percentile = 0.1))$novelty$commonness
  high <- quiet(paper_novelty(corpus(cited), percentile = 0.9))$novelty$commonness
  expect_true(all(high >= low, na.rm = TRUE))
})

test_that("the weighted percentile equals stats::quantile on the repeated values", {
  set.seed(3)
  owner <- rep(1:30, sample(1:12, 30, replace = TRUE))
  value <- stats::rexp(length(owner))
  weight <- sample(1:5, length(owner), replace = TRUE)
  got <- .nv_percentile(owner, value, weight, 0.1)
  expected <- vapply(split(rep(value, weight), rep(owner, weight)), \(v) unname(stats::quantile(v, 0.1)), numeric(1))
  expect_equal(got$commonness, unname(expected))
  expect_equal(got$pairs, as.vector(tapply(weight, owner, sum)))
})

# ---- Codex review of 2026-11-30 ----------------------------------------------------------------

test_that("sources are known as reference_ranking() knows them; letterless sources are none (Codex N1)", {
  nv <- data.frame(id = c("P", "Q"), year = 2020,
                   references = c(paste("Lee A., T1, The Journal A, 1, pp. 1-9, (2001)", "Kim B., T2, Journal A., 2, pp. 3-4, (2005)",
                                        "Ko C., T3, 123, 4, pp. 1, (2003)", sep = "; "),
                                  "Lee A., T1, Journal A, 1, pp. 1-9, (2001); Park D., T4, Journal B, 2, pp. 5-6, (2004)"))
  table <- quiet(paper_novelty(nv))$novelty
  # Hand-read: P cites one source (Journal A, two spellings) and no pair; before the fix "The Journal A",
  # "Journal A." and "123" were three sources and three pairs.
  expect_equal(c(table$sources, table$pairs), c(1, 2, 0, 1))
  sources <- as.data.frame(quiet(reference_ranking(nv, field = "source", n = Inf)))
  # The same two sources there: three spellings of Journal A are one source, shown as the first in code-point
  # order of its forms (each written once).
  expect_identical(sources$source, c("JOURNAL A", "JOURNAL B"))
})

test_that("pair weights are doubles: no integer overflow (Codex N2)", {
  # Two sources each cited by 50,000 references of one paper: 50,000^2 pairs between them, 2 x 50,000 x 49,999 / 2
  # pairs within; before the fix the product overflowed the integers and findInterval() failed.
  scored <- .nv_commonness(c(1L, 1L), c(1L, 2L), c(50000L, 50000L), 0.1, "references")
  expect_equal(scored$pairs, 50000^2 + 2 * 50000 * 49999 / 2)
  expect_true(is.finite(scored$commonness))
})

test_that("a reference repeated in other capitals counts once (Codex N3)", {
  same <- data.frame(id = "P", year = 2020,
                     references = "Lee A., T1, Journal A, 1, pp. 1-9, (2001); LEE A., T1, JOURNAL A, 1, PP. 1-9, (2001)")
  table <- quiet(paper_novelty(same, pairs = "references"))$novelty
  # One reference to one source: no pair of references (before: two references, one pair of A with itself).
  expect_equal(c(table$sources, table$pairs), c(1, 0))
  expect_error(quiet(paper_novelty(transform(same, year = Inf))), class = "scientometrics_bad_input")
  expect_error(quiet(paper_novelty(transform(same, year = 2020.5))), class = "scientometrics_bad_input")
})

# ---- Added in the documentation review --------------------------------------------------------

test_that("the years table holds the mean and the median of the scored papers, by hand", {
  # The papers of the file: P1 -log(ac + 0.2 (ab - ac)), P2 -log(ab), P3 -log(ad), P4 no pair.
  ab <- 2 * 5 / (4 * 3)
  ac <- 1 * 5 / (4 * 2)
  ad <- 1 * 5 / (4 * 1)
  novelty <- -log(c(ac + 0.2 * (ab - ac), ab, ad))
  years <- get_results(quiet(paper_novelty(papers)), "years")
  expect_equal(c(years$papers, years$scored), c(4, 3))
  expect_equal(years$mean_novelty, mean(novelty))
  expect_equal(years$median_novelty, -log(ab))
})

test_that("paper_novelty() refuses an unknown method, a percentile above 1 and an unknown pair by class", {
  expect_error(paper_novelty(papers, method = "uzzi"), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, percentile = 1.5), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, percentile = c(0.1, 0.5)), class = "scientometrics_bad_input")
  expect_error(paper_novelty(papers, pairs = "journals"), class = "scientometrics_bad_input")
})

test_that("a higher percentile never gives a higher novelty", {
  # The commonness of a paper is a quantile of its pairs' values, which does not fall as the percentile rises.
  novelty_at <- \(p) get_results(quiet(paper_novelty(papers, percentile = p)), "novelty")$novelty
  rarest <- novelty_at(0)
  tenth <- novelty_at(0.1)
  median <- novelty_at(0.5)
  scored <- !is.na(rarest)
  expect_true(all(rarest[scored] >= tenth[scored] & tenth[scored] >= median[scored]))
  expect_identical(is.na(tenth), !scored)
})
