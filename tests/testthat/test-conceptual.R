# Four papers, three keywords: small enough to work by hand.
#   P1: A, B   P2: B, C   P3: A, C   P4: A
tiny <- data.frame(DE = c("A; B", "B; C", "A; C", "A"), TC = c(5, 1, 3, 2), PY = 2020:2023,
                   SR = c("P1", "P2", "P3", "P4"))

eight <- data.frame(
  DE = c("MOOCS; DROPOUT; LEARNING ANALYTICS", "MOOCS; DROPOUT", "MOOCS; ENGAGEMENT; DROPOUT",
         "FEEDBACK; ASSESSMENT; WRITING", "FEEDBACK; ASSESSMENT; MOOCS", "FEEDBACK; WRITING; LEARNING ANALYTICS",
         "ENGAGEMENT; LEARNING ANALYTICS; MOOCS", "ASSESSMENT; WRITING; ENGAGEMENT"),
  TC = c(10, 4, 7, 12, 1, 3, 9, 2), PY = 2017:2024, SR = sprintf("P%d", 1:8)
)

# The sign of a dimension is arbitrary: align `a` to `b`, column by column.
aligned <- function(a, b) sweep(a, 2L, sign(colSums(a * b)), "*")

test_that("CA: the total inertia is chi-square over n, worked by hand", {
  # Table (rows P1..P4, columns A B C): 1 1 0 / 0 1 1 / 1 0 1 / 1 0 0; n = 7.
  # Row chi-square parts: P1 77/84, P2 126/84, P3 77/84, P4 112/84; chi-square = 392/84 = 14/3.
  # Inertia = (14/3) / 7 = 2/3, shared by min(4, 3) - 1 = 2 dimensions.
  x <- suppressMessages(conceptual_structure(tiny, method = "CA", clusters = 2))
  expect_equal(sum(x$dimensions$eigenvalue), 2 / 3)
  expect_equal(nrow(x$dimensions), 2L)
  expect_equal(x$dimensions$cumulative_percent[2], 100)
  expect_identical(x$term_map$term, c("A", "B", "C"))
  expect_identical(x$term_map$papers, c(3L, 2L, 2L))
  # Each dimension's contributions add to 1, so over two dimensions to 2.
  expect_equal(sum(x$term_map$contribution), 2)
  expect_equal(sum(x$documents$contribution), 2)
})

test_that("MCA: eigenvalues of binary terms add to 1; contributions to 2", {
  # With Q terms of two categories, the indicator matrix has J = 2Q columns, and its
  # inertia (J - Q) / Q = 1 is shared by Q dimensions.
  x <- suppressMessages(conceptual_structure(eight, method = "MCA", clusters = 2))
  expect_equal(sum(x$dimensions$eigenvalue), 1)
  # Seven terms, seven dimensions.
  expect_equal(nrow(x$dimensions), 7L)
  expect_equal(sum(x$documents$contribution), 2)
  # A term's contribution is that of its category "present"; "absent" holds the rest.
  expect_lt(sum(x$term_map$contribution), 2)
  expect_equal(sum(x$dimensions$benzecri_percent), 100)
})

test_that("MDS: association distances and average linkage, worked by hand", {
  # Papers: A 3, B 2, C 2. Shared: A-B 1, A-C 1, B-C 1.
  # Association = shared / (papers * papers): A-B 1/6, A-C 1/6, B-C 1/4.
  # Distance 1 - association: A-B 5/6, A-C 5/6, B-C 3/4; three points are drawn exactly in two dimensions.
  # Average linkage: B and C merge at 3/4, then A at (5/6 + 5/6) / 2 = 5/6.
  x <- suppressMessages(conceptual_structure(tiny, method = "MDS", binary = TRUE, clusters = 2))
  expect_equal(x$dendrogram$height, c(3 / 4, 5 / 6))
  expect_setequal(c(x$dendrogram$left[1], x$dendrogram$right[1]), c("B", "C"))
  expect_identical(x$dendrogram$clusters, c(2L, 1L))
  expect_equal(as.numeric(stats::dist(as.matrix(x$term_map[c("dim1", "dim2")]))), c(5 / 6, 5 / 6, 3 / 4))
  expect_identical(x$term_map$cluster, c(1L, 2L, 2L))
  expect_null(x$documents)
})

test_that("the automatic number of clusters is bibliometrix's rule", {
  # Heights 1, 2, 10, 11: the jumps are 1, 8, 1, largest after the 2nd merge: 4 - 2 + 1 = 3 clusters.
  expect_identical(.cs_auto_clusters(c(1, 2, 10, 11), k_max = 5), 3L)
  expect_identical(.cs_auto_clusters(c(1, 2, 10, 11), k_max = 2), 2L)
})

test_that("min_degree, binary and the papers left out", {
  doubled <- data.frame(DE = c("A; A; B", "B; C", "A; C", "D"), PY = 2020:2023)
  # Appearances: A 3, B 2, C 2, D 1. With min_degree = 2, D goes and so does the paper with only D.
  expect_message(x <- conceptual_structure(doubled, method = "CA", clusters = 1), "3 author keywords of 4 kept")
  expect_identical(x$term_map$occurrences, c(3L, 2L, 2L))
  expect_identical(x$term_map$papers, c(2L, 2L, 2L))
  expect_identical(x$documents$row, 1:3)
  # Counted once a paper, A has 2 papers: the same terms are kept, from another table.
  y <- suppressMessages(conceptual_structure(doubled, method = "CA", binary = TRUE, clusters = 1))
  expect_false(isTRUE(all.equal(x$dimensions$eigenvalue, y$dimensions$eigenvalue)))
  # With min_degree = 3, only A is left: no map.
  expect_error(conceptual_structure(doubled, method = "CA", min_degree = 3, clusters = 1), class = "scientometrics_bad_input")
})

test_that("invariants: the order of the papers and the scaling of the coordinates", {
  x <- suppressMessages(conceptual_structure(eight, method = "CA", clusters = 2))
  y <- suppressMessages(conceptual_structure(eight[c(8, 3, 5, 1, 7, 2, 6, 4), ], method = "CA", clusters = 2))
  a <- as.matrix(x$term_map[c("dim1", "dim2")])
  b <- as.matrix(y$term_map[match(x$term_map$term, y$term_map$term), c("dim1", "dim2")])
  expect_equal(unname(aligned(a, b)), unname(b))
  p <- suppressMessages(conceptual_structure(eight, method = "CA", clusters = 2, coordinates = "principal"))
  singular <- sqrt(x$dimensions$eigenvalue[1:2])
  expect_equal(unname(as.matrix(p$term_map[c("dim1", "dim2")])), unname(a %*% diag(singular)))
  # The contributions do not depend on the scaling.
  expect_equal(p$term_map$contribution, x$term_map$contribution)
})

test_that("the papers named for each cluster", {
  x <- suppressMessages(conceptual_structure(eight, method = "CA", clusters = 2, top_documents = 1))
  expect_identical(x$contributing$rank, c(1L, 1L))
  expect_identical(x$contributing$cluster, 1:2)
  best <- vapply(1:2, \(k) max(x$documents$contribution[x$documents$cluster == k]), numeric(1))
  expect_equal(x$contributing$contribution, best)
  most <- vapply(1:2, \(k) max(x$documents$cited[x$documents$cluster == k]), numeric(1))
  expect_equal(x$cited$cited, most)
  # Each paper is in the cluster with the nearest centre.
  centres <- as.matrix(x$clusters[c("dim1", "dim2")])
  d <- as.matrix(x$documents[c("dim1", "dim2")])
  nearest <- apply(d, 1L, \(p) which.min(colSums((t(centres) - p)^2)))
  expect_identical(x$documents$cluster, unname(nearest))
  expect_identical(x$clusters$terms, as.integer(table(x$term_map$cluster)))
})

test_that("the base-R correspondence analysis equals ca and FactoMineR", {
  skip_if_not_installed("ca")
  x <- suppressMessages(conceptual_structure(eight, method = "CA", clusters = 2))
  counts <- t(vapply(strsplit(eight$DE, "; ", fixed = TRUE), \(k) as.numeric(x$term_map$term %in% k), numeric(nrow(x$term_map))))
  reference <- ca::ca(counts, nd = 2)
  tol <- sqrt(.Machine$double.eps)
  expect_equal(x$dimensions$eigenvalue, reference$sv^2, tolerance = tol)
  mine <- as.matrix(x$term_map[c("dim1", "dim2")])
  expect_equal(unname(aligned(mine, reference$colcoord)), unname(reference$colcoord), tolerance = tol)
  rows <- as.matrix(x$documents[c("dim1", "dim2")])
  expect_equal(unname(aligned(rows, reference$rowcoord)), unname(reference$rowcoord), tolerance = tol)
  skip_if_not_installed("FactoMineR")
  # With few dimensions asked for, FactoMineR takes a partial decomposition from a random start (irlba),
  # good to about 1e-7; with half the dimensions or more, the full one.
  fm <- FactoMineR::CA(as.data.frame(counts), graph = FALSE, ncp = 5)
  p <- suppressMessages(conceptual_structure(eight, method = "CA", clusters = 2, coordinates = "principal"))
  principal <- as.matrix(p$term_map[c("dim1", "dim2")])
  expect_equal(unname(aligned(principal, fm$col$coord[, 1:2])), unname(fm$col$coord[, 1:2]), tolerance = tol)
  expect_equal(p$term_map$contribution, unname(rowSums(fm$col$contrib[, 1:2])) / 100, tolerance = tol)
})

test_that("the base-R multiple correspondence analysis equals ca::mjca and FactoMineR::MCA", {
  skip_if_not_installed("ca")
  x <- suppressMessages(conceptual_structure(eight, method = "MCA", clusters = 2))
  present <- t(vapply(strsplit(eight$DE, "; ", fixed = TRUE), \(k) as.numeric(x$term_map$term %in% k), numeric(nrow(x$term_map))))
  as_factors <- data.frame(lapply(as.data.frame(present), \(v) factor(v, levels = c(0, 1))))
  reference <- ca::mjca(as_factors, nd = 2, lambda = "indicator", ps = "_")
  tol <- sqrt(.Machine$double.eps)
  expect_equal(x$dimensions$eigenvalue, reference$sv^2, tolerance = tol)
  ones <- seq(2L, 2L * ncol(present), by = 2L)
  principal <- reference$colcoord[ones, 1:2] * rep(reference$sv[1:2], each = length(ones))
  mine <- as.matrix(x$term_map[c("dim1", "dim2")])
  expect_equal(unname(aligned(mine, principal)), unname(principal), tolerance = tol)
  skip_if_not_installed("FactoMineR")
  fm <- FactoMineR::MCA(as_factors, graph = FALSE, ncp = ncol(present))
  expect_equal(x$dimensions$eigenvalue[1:2], unname(fm$eig[1:2, 1]), tolerance = tol)
  expect_equal(unname(aligned(mine, fm$var$coord[ones, 1:2])), unname(fm$var$coord[ones, 1:2]), tolerance = tol)
  expect_equal(x$term_map$contribution, unname(rowSums(fm$var$contrib[ones, 1:2])) / 100, tolerance = tol)
})

test_that("titles: n-grams, stop words and stems", {
  skip_if_not_installed("SnowballC")
  titled <- data.frame(TI = c("Learning analytics of MOOCs", "MOOC dropout and learning", "Dropout in learning analytics",
                              "Analytics of dropout"), PY = 2020:2023)
  x <- suppressMessages(conceptual_structure(titled, field = "titles", method = "CA", clusters = 1))
  # Words: learning 3, analytics 3, dropout 3, moocs 1, mooc 1 ("of", "and", "in" are stop words).
  expect_identical(x$term_map$term, c("ANALYTICS", "DROPOUT", "LEARNING"))
  y <- suppressMessages(conceptual_structure(titled, field = "titles", method = "CA", clusters = 1, stemming = TRUE))
  # Stemmed, MOOCS and MOOC are one word, MOOC, written twice.
  expect_true("MOOC" %in% y$term_map$term)
  expect_error(conceptual_structure(titled, field = "titles", method = "CA", ngrams = 2), class = "scientometrics_bad_input")
})

test_that("remove leaves terms out, and says so", {
  expect_message(x <- conceptual_structure(eight, method = "CA", clusters = 2, remove = "learning analytics"),
                 "1 of 1 values found")
  expect_false("LEARNING ANALYTICS" %in% x$term_map$term)
})

test_that("bad input is refused by class", {
  expect_error(conceptual_structure(eight, method = "PCA"), class = "error")
  expect_error(conceptual_structure(eight, stemming = TRUE), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, ngrams = 2), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, clusters = 0), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, clusters = "two"), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, clusters = 50), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, coordinates = "rows"), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, linkage = "nearest"), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, field = "keywords_plus"), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, min_degree = 50), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(data.frame()), class = "scientometrics_bad_input")
})

test_that("the figures are built", {
  x <- suppressMessages(conceptual_structure(eight, method = "CA", clusters = 2))
  expect_s3_class(plot(x), "ggplot")
  about <- attr(x, "describe")
  about$tables <- .bb_further(x)
  expect_s3_class(.bb_plot_term_map(x$term_map, about, type = "dendrogram"), "ggplot")
  expect_error(.bb_plot_term_map(x$term_map, about, type = "pie"), class = "scientometrics_bad_input")
  m <- suppressMessages(conceptual_structure(eight, method = "MDS", clusters = 2))
  expect_s3_class(plot(m), "ggplot")
  expect_identical(names(x), c("term_map", "dimensions", "clusters", "documents", "contributing", "cited", "dendrogram"))
})

test_that("conceptual_structure() equals bibliometrix::conceptualStructure() on the reference data", {
  skip_if_not_installed("bibliometrix")
  skip_if_not_installed("ca")
  M <- readRDS(test_path("fixtures", "bibliometrix_reference.rds"))$M
  # bibliometrix needs one SR a paper, and the SR as row names to find the citations.
  M$SR <- make.unique(M$SR, sep = "-")
  rownames(M) <- M$SR
  tol <- sqrt(.Machine$double.eps)
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  cases <- expand.grid(field = c("DE", "ID"), method = c("CA", "MCA", "MDS"), stringsAsFactors = FALSE)
  lapply(seq_len(nrow(cases)), \(i) {
    field <- cases$field[i]
    method <- cases$method[i]
    theirs <- bibliometrix::conceptualStructure(M, field = field, method = method, minDegree = 2, graph = FALSE)
    mine <- suppressMessages(conceptual_structure(M, field = if (field == "DE") "keywords" else "keywords_plus",
                                                  method = method, min_degree = 2))
    reference <- as.matrix(theirs$km.res$data[, 1:2])
    expect_identical(tolower(mine$term_map$term), rownames(reference))
    coords <- as.matrix(mine$term_map[c("dim1", "dim2")])
    expect_equal(unname(aligned(coords, reference)), unname(reference), tolerance = tol)
    expect_identical(unname(mine$term_map$cluster), unname(theirs$km.res$cluster))
    expect_equal(mine$dendrogram$height, theirs$km.res$height, tolerance = tol)
    if (method != "MDS") {
      expect_equal(mine$dimensions$eigenvalue, theirs$res$eigCorr$eig, tolerance = tol)
      expect_equal(mine$dimensions$benzecri_percent, theirs$res$eigCorr$perc, tolerance = tol)
    }
    if (method == "CA") {
      at <- match(rownames(theirs$docCoord), tolower(mine$documents$paper))
      expect_equal(mine$documents$contribution[at], theirs$docCoord$contrib, tolerance = tol)
      expect_identical(mine$documents$cluster[at], unname(theirs$docCoord$Cluster))
    }
    if (method == "MCA") {
      # bibliometrix places a paper at (dim1, dim1) and divides by the singular values recycled
      # down the rows; rebuilt from these coordinates, its numbers come back exactly.
      at <- match(rownames(theirs$docCoord), tolower(mine$documents$paper))
      d1 <- mine$documents$dim1[at]
      expect_equal(abs(theirs$docCoord$dim1), abs(d1), tolerance = tol)
      expect_equal(theirs$docCoord$dim2, theirs$docCoord$dim1)
      rows <- nrow(mine$documents)
      principal <- as.matrix(mine$documents[c("dim1", "dim2")])
      sv <- sqrt(mine$dimensions$eigenvalue[1:2])
      recycled <- matrix(rep_len(sv, rows * 2L), rows, 2L)
      buggy <- rowSums(principal^2 * (1 / rows) / recycled)
      expect_equal(buggy[at], theirs$docCoord$contrib, tolerance = tol)
    }
    invisible(NULL)
  })
})

# ---- Benzecri's correction, invariants and refusals (2026-12-01) -------------------------------------

test_that("Benzecri's correction, worked by hand and on a map", {
  # Q = 3 dimensions, 1 / Q = 1/3: 0.5 becomes (3/2)^2 (0.5 - 1/3)^2 = 1/16; 0.3 and 0.2 are below 1/3 and become 0.
  expect_equal(.cs_benzecri(c(0.5, 0.3, 0.2)), c(1 / 16, 0, 0))
  x <- suppressMessages(conceptual_structure(eight, method = "MCA", clusters = 2))
  dims <- get_results(x, "dimensions")
  q <- nrow(dims)
  above <- dims$eigenvalue > 1 / q
  expect_equal(dims$benzecri_eigenvalue[above], (q / (q - 1))^2 * (dims$eigenvalue[above] - 1 / q)^2)
  expect_equal(dims$benzecri_eigenvalue[!above], rep(0, sum(!above)))
  expect_equal(dims$benzecri_percent, 100 * dims$benzecri_eigenvalue / sum(dims$benzecri_eigenvalue))
  expect_equal(sum(dims$percent), 100)
  expect_equal(dims$cumulative_percent[q], 100)
})

test_that("MCA does not depend on the order of the papers", {
  x <- suppressMessages(conceptual_structure(eight, method = "MCA", clusters = 2))
  y <- suppressMessages(conceptual_structure(eight[c(8, 3, 5, 1, 7, 2, 6, 4), ], method = "MCA", clusters = 2))
  expect_equal(get_results(y, "dimensions"), get_results(x, "dimensions"))
  a <- as.matrix(get_results(x, "term_map")[c("dim1", "dim2")])
  b <- as.matrix(get_results(y, "term_map")[match(get_results(x, "term_map")$term, get_results(y, "term_map")$term),
                                             c("dim1", "dim2")])
  expect_equal(unname(aligned(a, b)), unname(b))
  # The contributions of the papers add to 2 whatever their order.
  expect_equal(sum(get_results(y, "documents")$contribution), 2)
})

test_that("more bad arguments are refused by class", {
  expect_error(conceptual_structure(eight, top_documents = 0), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, k_max = 0), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, binary = NA), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, field = "titles", stop_words = NA), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, field = "titles"), class = "scientometrics_bad_input")
  expect_error(conceptual_structure(eight, column = "no_such_column"), class = "scientometrics_bad_input")
})
