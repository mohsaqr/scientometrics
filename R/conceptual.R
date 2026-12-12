# ---- the conceptual structure of a field -----------------------------------------
#
# The terms of a field (keywords, keywords plus, or the words of titles or
# abstracts) in a table of papers by terms, reduced to a plane by
# correspondence analysis, multiple correspondence analysis or metric
# multidimensional scaling, and the terms of the plane clustered.
# Correspondence analysis is the singular value decomposition of the
# standardised residuals of the table (Greenacre, 2017), and a multiple
# correspondence analysis of terms that are present or absent is the eigen
# decomposition of their correlations (Le Roux and Rouanet, 2010).

.cs_fields <- c(keywords = "DE", keywords_plus = "ID", titles = "TI", abstracts = "AB")

# The terms of each paper, one element per appearance: `row` (the row of the
# paper in `data`) and `term`. Keywords are split on `sep` and trimmed; the
# words of a text are read as keyword_extract(method = "ngrams") reads them.
.cs_terms <- function(data, field, column, sep, ngrams, stemming, stop_words, remove, caller) {
  values <- as.character(data[[column]])
  if (field %in% c("keywords", "keywords_plus") || !identical(column, .cs_fields[[field]])) {
    parts <- .bb_split_values(values, sep)
    row <- rep.int(seq_along(values), parts$size)
    term <- .bb_on_unique(parts$term, trimws)
    rm(parts)
    kept <- !is.na(term) & nzchar(term)
    written_na <- kept & term == "NA"
    if (any(written_na)) {
      message(sprintf("%s: %s terms written \"NA\" are left out", caller, format(sum(written_na), big.mark = ",")))
    }
    kept <- kept & !written_na
    row <- row[kept]
    # Spellings that differ only in capitals are one term, written as most papers write it,
    # as keyword_descriptives() counts them; data all in capitals (bibliometrix) is read as it is.
    term <- .bb_one_spelling(term[kept])
  } else {
    tokens <- .kx_tokens(values, unique(c(.kx_stop_words, tolower(stop_words))))
    if (stemming) {
      .bb_needs_package("SnowballC", "stemming = TRUE")
      tokens$word <- SnowballC::wordStem(tokens$word, language = "english")
    }
    grams <- .kx_ngrams(tokens, ngrams)
    row <- rep.int(grams$doc, grams$score)
    term <- toupper(rep.int(grams$phrase, grams$score))
  }
  if (!is.null(remove)) {
    gone <- .bb_removed(term, remove, "plain", field, caller)
    row <- row[!gone]
    term <- term[!gone]
  }
  list(row = row, term = term)
}

# The terms that tell papers apart: a term in every paper is left out, and with it the papers that had no other
# term, after which another term can be in every paper left; so the rule is applied until no term is.
.cs_separating <- function(terms, papers_of, code, row) {
  papers <- length(unique(row[code %in% terms]))
  everywhere <- papers_of[terms] == papers
  if (any(everywhere)) .cs_separating(terms[!everywhere], papers_of, code, row) else terms
}

# A plane needs two dimensions with inertia: coordinates are divided by the singular value, and one that is zero
# up to rounding would place the terms by noise.
.cs_plane_exists <- function(eigenvalues, keep) {
  if (any(eigenvalues[seq_len(keep)] < 1e-12)) {
    .bad_input("the papers have too few different sets of terms for a map of two dimensions; lower `min_degree`")
  }
}

# The sign of a dimension is arbitrary, and the order of the papers would set it: the term farthest out on each
# column of `x` is put on the positive side (the first of those equally far).
.cs_sign <- function(x) {
  apply(x, 2L, \(v) if (v[which(abs(v) >= max(abs(v)) * (1 - 1e-6))[1L]] < 0) -1 else 1)
}

# Correspondence analysis of a table `x` with no empty row or column, in base
# R: the singular value decomposition of the standardised residuals. Returns
# the singular values of the `dims` non-trivial dimensions and the standard
# coordinates of rows and columns on the first `keep` of them. The
# decomposition is taken on the smaller side of the table.
.cs_ca <- function(x, keep = 2L) {
  total <- sum(x)
  row_mass <- rowSums(x) / total
  col_mass <- colSums(x) / total
  residuals <- (x / total - outer(row_mass, col_mass)) / sqrt(outer(row_mass, col_mass))
  dims <- min(dim(x)) - 1L
  if (ncol(x) <= nrow(x)) {
    eig <- eigen(crossprod(residuals), symmetric = TRUE)
    .cs_plane_exists(eig$values, keep)
    values <- sqrt(pmax(eig$values[seq_len(dims)], 0))
    right <- eig$vectors[, seq_len(keep), drop = FALSE]
    left <- (residuals %*% right) / rep(values[seq_len(keep)], each = nrow(x))
  } else {
    eig <- eigen(tcrossprod(residuals), symmetric = TRUE)
    .cs_plane_exists(eig$values, keep)
    values <- sqrt(pmax(eig$values[seq_len(dims)], 0))
    left <- eig$vectors[, seq_len(keep), drop = FALSE]
    right <- crossprod(residuals, left) / rep(values[seq_len(keep)], each = ncol(x))
  }
  list(values = values, row_standard = left / sqrt(row_mass), col_standard = right / sqrt(col_mass),
       row_mass = row_mass, col_mass = col_mass)
}

# Sparse CA for many more papers than terms. Center the small Gram matrix
# and the two projected coordinates, never the full paper-by-term matrix.
.cs_sparse_ca <- function(x, keep = 2L) {
  total <- sum(x)
  row_mass <- Matrix::rowSums(x) / total
  col_mass <- Matrix::colSums(x) / total
  row_root <- sqrt(row_mass)
  col_root <- sqrt(col_mass)
  scaled <- Matrix::Diagonal(x = 1 / row_root) %*% x %*% Matrix::Diagonal(x = 1 / col_root / total)
  gram <- as.matrix(Matrix::crossprod(scaled)) - tcrossprod(col_root)
  eig <- eigen(gram, symmetric = TRUE)
  .cs_plane_exists(eig$values, keep)
  values <- sqrt(pmax(eig$values[seq_len(ncol(x) - 1L)], 0))
  right <- eig$vectors[, seq_len(keep), drop = FALSE]
  left <- as.matrix(scaled %*% right) - row_root %o% as.vector(crossprod(col_root, right))
  left <- left / rep(values[seq_len(keep)], each = nrow(x))
  list(values = values, row_standard = left / row_root, col_standard = right / col_root,
       row_mass = row_mass, col_mass = col_mass)
}

# Multiple correspondence analysis of terms that are present (1) or absent
# (0), the indicator matrix holding both categories of every term. With two
# categories a variable, its eigenvalues are those of the correlation matrix
# of the terms over their number, and the coordinates follow from the
# eigenvectors; the same numbers as the correspondence analysis of the
# indicator matrix (ca::mjca(lambda = "indicator")), without building it.
# Returns what .cs_ca() returns, for the papers and the category "present".
.cs_mca <- function(x, keep = 2L) {
  papers <- nrow(x)
  terms <- ncol(x)
  sparse <- inherits(x, "sparseMatrix")
  if (sparse) {
    share <- Matrix::colSums(x) / papers
    scale <- sqrt(share * (1 - share))
    gram <- (as.matrix(Matrix::crossprod(x)) / papers - tcrossprod(share)) / tcrossprod(scale)
  } else {
    share <- colMeans(x)
    scaled <- sweep(sweep(x, 2L, share), 2L, sqrt(share * (1 - share)), "/")
    gram <- crossprod(scaled) / papers
  }
  eig <- eigen(gram, symmetric = TRUE)
  .cs_plane_exists(eig$values, keep)
  values <- sqrt(pmax(eig$values, 0) / terms)
  vectors <- eig$vectors[, seq_len(keep), drop = FALSE]
  projected <- if (sparse) {
    weights <- vectors / scale
    sweep(as.matrix(x %*% weights), 2L, as.vector(crossprod(share, weights)), "-")
  } else scaled %*% vectors
  row_standard <- projected / rep(sqrt(eig$values[seq_len(keep)]), each = papers)
  col_standard <- vectors * sqrt(terms * (1 - share) / share)
  list(values = values, row_standard = row_standard, col_standard = col_standard,
       row_mass = rep(1 / papers, papers), col_mass = share / terms)
}

# Benzecri's correction of the eigenvalues of a multiple correspondence
# analysis: (n / (n - 1))^2 (e - 1 / n)^2 for an eigenvalue e above 1 / n, 0
# below, with n the number of dimensions, as bibliometrix computes it.
.cs_benzecri <- function(eigenvalue) {
  n <- length(eigenvalue)
  corrected <- (n / (n - 1)) ^ 2 * (eigenvalue - 1 / n) ^ 2
  corrected[eigenvalue < 1 / n] <- 0
  corrected
}

# The number of clusters bibliometrix calls "auto": cut the tree below the
# merge after which the heights jump the most, at most `k_max` clusters.
.cs_auto_clusters <- function(heights, k_max) {
  if (length(heights) < 2L) return(1L)
  as.integer(min(length(heights) - which.max(diff(heights)) + 1L, k_max))
}

# The most cells of a dense table the analysis takes on: 2e8 (1.6 GB a table of doubles, and the analysis
# holds a few of them at once), or the option `scientometrics.dense_cells`.
.cs_cells_max <- function() {
  most <- getOption("scientometrics.dense_cells", 2e8)
  if (!(is.numeric(most) && length(most) == 1L && !is.na(most) && most >= 1)) {
    .bad_input("the option `scientometrics.dense_cells` must be one number, 1 or more")
  }
  most
}

# Refuses a table of `papers` by `terms` that the dense analysis cannot take on, before anything of that size
# is made. The largest table of the analysis is the papers by the terms, or the square the decomposition is
# taken on: the terms by the terms (MCA, MDS), or the smaller side by itself (CA).
.cs_fits <- function(papers, terms, method, most = .cs_cells_max(), sparse = FALSE) {
  side <- if (method == "CA") min(papers, terms) else terms
  cells <- max(as.numeric(papers) * (if (sparse) 2 else terms), as.numeric(side) ^ 2)
  if (cells > most) {
    stop(errorCondition(
      sprintf(paste0("%s papers and %s terms are kept: the analysis needs a table of %s cells, more than the %s it takes on; ",
                     "raise `min_degree` to keep fewer terms (or set options(scientometrics.dense_cells = ) when the memory is there)"),
              format(papers, big.mark = ","), format(terms, big.mark = ","), format(cells, big.mark = ",", scientific = FALSE),
              format(most, big.mark = ",", scientific = FALSE)),
      class = c("scientometrics_too_large", "scientometrics_bad_input"), papers = papers, terms = terms, cells = cells,
      call = NULL))
  }
  invisible(cells)
}

# The table of papers by terms, only the papers `kept_rows` and the terms `kept_terms` (codes of terms), from
# the appearances kept: `row` the paper and `code` the term of each. Appearances add up in their cell; with
# `binary`, a term counts once in a paper. The cells are counted on the long form and written by row and
# column, so that no index is the product of the two sides.
.cs_table <- function(row, code, kept_rows, kept_terms, binary) {
  at_row <- match(row, kept_rows)
  at_column <- match(code, kept_terms)
  cell <- (at_column - 1) * length(kept_rows) + at_row
  filled <- unique(cell)
  times <- if (binary) rep(1, length(filled)) else tabulate(match(cell, filled), nbins = length(filled))
  first <- match(filled, cell)
  counts <- matrix(0, length(kept_rows), length(kept_terms))
  counts[cbind(at_row[first], at_column[first])] <- times
  counts
}

#' Map the conceptual structure of a field by factorial analysis
#'
#' @description
#' The conceptual structure of a field is the set of its topics and the relations
#' among them. `theme_structure()` places the terms of a corpus (keywords, or
#' words of titles or abstracts) on a plane by multiple correspondence analysis,
#' correspondence analysis or metric multidimensional scaling, and groups the
#' terms by hierarchical clustering of the coordinates.
#' Papers are placed on the same plane by the first two methods.
#'
#' @section Method:
#' Let \eqn{n_{ij}}{n_ij} be the number of times term \eqn{j} occurs on paper
#' \eqn{i}. A term is retained when its column total is at least `min_degree`.
#' Papers without a retained term are excluded.
#'
#' **Correspondence analysis** (`"CA"`) is the singular value decomposition of the
#' standardised residuals,
#' \deqn{s_{ij} = \frac{p_{ij} - r_i c_j}{\sqrt{r_i c_j}},}{s_ij = (p_ij - r_i c_j)
#' / sqrt(r_i c_j),}
#' where \eqn{p_{ij}}{p_ij} is \eqn{n_{ij}}{n_ij} divided by the total of the table,
#' and \eqn{r_i} and \eqn{c_j} are the row and column sums of \eqn{p_{ij}}{p_ij}, the
#' masses. The eigenvalues \eqn{\lambda_k}{lambda_k} are the squared singular
#' values. Their sum is the total inertia, the chi-square statistic of the table
#' divided by its total.
#'
#' **Multiple correspondence analysis** (`"MCA"`) treats each of the \eqn{Q} terms
#' as a variable with two categories, present and absent, and places the term at
#' the category present. The eigenvalues are those of the
#' correlation matrix of the terms divided by \eqn{Q}, with sum 1. This coding
#' inflates the total inertia, and the eigenvalues are corrected with the Benzecri formula,
#' \deqn{\tilde\lambda_k = \left(\frac{Q}{Q - 1}\right)^2 \left(\lambda_k -
#' \frac{1}{Q}\right)^2}{(Q / (Q - 1))^2 (lambda_k - 1/Q)^2}
#' for \eqn{\lambda_k > 1/Q}{lambda_k > 1/Q}, and 0 otherwise.
#'
#' **Metric multidimensional scaling** (`"MDS"`; [stats::cmdscale()]) uses the
#' distance \eqn{1 - a_{jl}}{1 - a_jl} between terms \eqn{j} and \eqn{l}, where
#' \deqn{a_{jl} = \frac{c_{jl}}{c_{jj} c_{ll}}, \qquad c_{jl} = \sum_i n_{ij}
#' n_{il},}{a_jl = c_jl / (c_jj c_ll), c_jl = sum over i of n_ij n_il.}
#' With `binary = TRUE`, \eqn{c_{jl}}{c_jl} is the number of papers with both terms
#' and \eqn{a_{jl}}{a_jl} the association strength.
#'
#' @section Coordinates:
#' Standard coordinates are the singular vectors divided by the square roots of
#' the masses. Principal coordinates are the standard coordinates multiplied by
#' the singular value of the dimension. The sign of a dimension is arbitrary; the
#' term farthest from the origin is placed on the positive side.
#'
#' @section Clustering:
#' The terms are clustered on the Euclidean distances between their two
#' coordinates ([stats::hclust()]). With `clusters = "auto"`, the tree is cut at the
#' largest increase between consecutive merge heights, into at most `k_max`
#' clusters. Each paper is assigned to the cluster with the nearest centroid. The
#' contribution of a paper or term is its mass multiplied by its squared standard
#' coordinate, summed over the two dimensions; the contributions of all papers sum
#' to 2.
#'
#' @section Interpretation:
#' Terms close together on the plane tend to occur on the same papers. The plane
#' represents two dimensions, whose proportion of the inertia may be small; the
#' table `"dimensions"` reports it. For `"MCA"`, the figure gives the corrected
#' percentages; for `"CA"`, the uncorrected ones. Standard coordinates place rare
#' terms far from the origin.
#'
#' @section Assumptions:
#' * Terms of titles and abstracts are sequences of `ngrams` words without an
#'   intervening stop word, number or punctuation mark.
#' * For `"MCA"`, a term that occurs on every paper is excluded, with a message.
#' * With Matrix installed, large sparse paper-by-term tables with at least
#'   as many papers as terms use sparse storage. The term-by-term
#'   decomposition and clustering still require dense storage.
#'   Dense tables are limited to 200 million cells;
#'   `options(scientometrics.dense_cells = )` sets another limit.
#'
#' @inheritParams keyword_descriptives
#' @param field Source of the terms:
#'   * `"keywords"` (default): author keywords, `DE`;
#'   * `"keywords_plus"`: Keywords Plus, `ID`;
#'   * `"titles"`: words of the titles, `TI`;
#'   * `"abstracts"`: words of the abstracts, `AB`.
#' @param method Method of the analysis: `"MCA"` (default), `"CA"` or `"MDS"`.
#' @param min_degree Minimum column total of a retained term; a positive integer.
#'   The total is the number of papers for `"MCA"` or `binary = TRUE`, and the
#'   number of occurrences otherwise. Default 2.
#' @param clusters Number of clusters; a positive integer up to the number of
#'   retained terms, or `"auto"` (default).
#' @param k_max Maximum number of clusters with `clusters = "auto"`; a positive
#'   integer. Default 5.
#' @param linkage Linkage of the clustering, a method of [stats::hclust()]:
#'   `"average"` (default), `"ward.D"`, `"ward.D2"`, `"single"`, `"complete"`,
#'   `"mcquitty"`, `"median"` or `"centroid"`.
#' @param coordinates Coordinates of terms and papers: `"principal"`, `"standard"`
#'   or `NULL` (default), which gives standard coordinates for `"CA"` and
#'   principal coordinates for `"MCA"`. Not used by `"MDS"`.
#' @param binary Whether a term repeated on one paper counts once, for `"CA"` and
#'   `"MDS"`. Default `FALSE`. For `"MCA"`, a term always counts once per paper.
#' @param top_documents Number of papers listed per cluster in the tables
#'   `"contributing"` and `"cited"`; a positive integer. Default 2.
#' @param ngrams Number of words per term, for titles and abstracts; a positive
#'   integer. Default 1.
#' @param stemming Whether words of titles and abstracts are reduced to their
#'   Porter stems (package SnowballC). Default `FALSE`.
#' @param stop_words Additional stop words for titles and abstracts; a character
#'   vector. Default `NULL`, the English stop words alone.
#' @param column Column of terms separated by `sep`, in place of the column of
#'   `field`, such as a column added by [keyword_extract()]. Default `NULL`.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers without
#'   a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an incomplete
#'   year. Default `NULL`.
#' @param remove Terms excluded from the analysis, such as the search terms of the
#'   study; a character vector, or a data frame or file whose first column contains
#'   them. Whole terms are matched, regardless of capitals and spacing. Default
#'   `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or the
#'   type of figure, `"map"` or `"dendrogram"`.
#'
#' @return A `scientometrics_result` with seven tables, or four for `"MDS"`, which
#'   places no papers. `plot(x)` draws the map and `plot(x, type = "dendrogram")`
#'   the tree. A map of more than 30 terms labels the 30 terms with most papers and
#'   the first three of each cluster; a tree of more than 100 terms has no labels.
#'
#'   `get_results(x, "term_map")`, one row per retained term, most occurrences
#'   first:
#'   * `term`, `papers`, `occurrences`: the term, its number of papers and its
#'     number of occurrences;
#'   * `dim1`, `dim2`: coordinates;
#'   * `contribution`: contribution to the two dimensions; `NA` for `"MDS"`;
#'   * `cluster`: number of the cluster.
#'
#'   `get_results(x, "dimensions")`, one row per dimension:
#'   * `dimension`, `eigenvalue`: number and eigenvalue; for `"MDS"`, positive
#'     eigenvalues only;
#'   * `percent`, `cumulative_percent`: percentage of the sum of the eigenvalues;
#'   * `benzecri_eigenvalue`, `benzecri_percent`: corrected values, for `"MCA"`.
#'     The columns are also present for `"CA"`, to which the correction does not
#'     apply, and absent for `"MDS"`.
#'
#'   `get_results(x, "clusters")`, one row per cluster:
#'   * `cluster`, `terms`: number of the cluster and number of terms;
#'   * `dim1`, `dim2`: centroid;
#'   * `top_terms`: the three terms with most papers.
#'
#'   `get_results(x, "documents")`, one row per paper on the plane, not for `"MDS"`:
#'   * `paper`: the label `SR`, or the row number;
#'   * `row`: row among the papers analysed, after `span` and `drop`;
#'   * `dim1`, `dim2`, `contribution`, `cluster`: as for the terms;
#'   * `cited`: citations, `TC`; `NA` without a citation count.
#'
#'   `get_results(x, "contributing")` and `get_results(x, "cited")`, the
#'   `top_documents` papers of each cluster with the largest contribution and with
#'   most citations: `cluster`, `rank` and the columns of `"documents"`. Not for
#'   `"MDS"`; `"cited"` requires citation counts.
#'
#'   `get_results(x, "dendrogram")`, one row per merge:
#'   * `step`: number of the merge;
#'   * `left`, `right`: the groups merged, each a term or `"step k"` for the group
#'     formed at step k;
#'   * `height`: height of the merge;
#'   * `clusters`: number of clusters after the merge.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid data or argument; missing column;
#'   `ngrams`, `stemming` or `stop_words` with keywords; more clusters than terms;
#'   fewer than three terms or three papers retained; too few distinct sets of
#'   terms for two dimensions.
#' * Error `scientometrics_too_large` (also `scientometrics_bad_input`): a table
#'   larger than the limit of cells; a higher `min_degree` reduces it.
#' * Error `scientometrics_missing_package`: `stemming = TRUE` without SnowballC.
#' * Messages report the numbers of terms and papers retained, the method and the
#'   number of clusters.
#'
#' @examples
#' papers <- data.frame(
#'   DE = c("MOOCS; DROPOUT; LEARNING ANALYTICS", "MOOCS; DROPOUT", "MOOCS; ENGAGEMENT; DROPOUT",
#'          "FEEDBACK; ASSESSMENT; WRITING", "FEEDBACK; ASSESSMENT; MOOCS",
#'          "FEEDBACK; WRITING; LEARNING ANALYTICS",
#'          "ENGAGEMENT; LEARNING ANALYTICS; MOOCS", "ASSESSMENT; WRITING; ENGAGEMENT"),
#'   TC = c(10, 4, 7, 12, 1, 3, 9, 2),
#'   PY = 2017:2024
#' )
#' map <- theme_structure(papers, method = "CA", clusters = 2)
#' map
#' get_results(map, "dimensions")
#' get_results(map, "contributing")
#' plot(map)
#' plot(map, type = "dendrogram")
#' theme_structure(papers, method = "MCA", clusters = 2)
#' @seealso [theme_map()] for themes from the keyword network,
#'   [keyword_extract()] for terms of titles and abstracts, [network_of()],
#'   [keyword_clean()].
#' @export
theme_structure <- function(data, field = c("keywords", "keywords_plus", "titles", "abstracts"),
                                 method = c("MCA", "CA", "MDS"), min_degree = 2, clusters = "auto", k_max = 5,
                                 linkage = "average", coordinates = NULL, binary = FALSE, top_documents = 2,
                                 ngrams = 1, stemming = FALSE, stop_words = NULL, column = NULL, sep = ";",
                                 span = NULL, remove = NULL, verbose = FALSE) {
  progress <- .bb_progress("theme_structure", verbose)
  caller <- "conceptual_structure"
  field <- .bb_arg(field)
  method <- .bb_arg(method)
  remove <- .bb_remove_list(remove)
  .bb_whole(min_degree, "min_degree")
  .bb_whole(k_max, "k_max")
  .bb_whole(top_documents, "top_documents")
  .bb_whole(ngrams, "ngrams")
  .bb_one_string(sep, "sep")
  .bb_one_string(linkage, "linkage")
  linkages <- c("ward.D", "ward.D2", "single", "complete", "average", "mcquitty", "median", "centroid")
  if (!linkage %in% linkages) .bad_input(sprintf("`linkage` must be one of %s", paste(dQuote(linkages, FALSE), collapse = ", ")))
  if (!(identical(clusters, "auto") || (is.numeric(clusters) && length(clusters) == 1L && !is.na(clusters) &&
                                        is.finite(clusters) && clusters >= 1 && isTRUE(all.equal(clusters, round(clusters)))))) {
    .bad_input("`clusters` must be \"auto\" or one whole number, 1 or more")
  }
  if (!(is.null(coordinates) || (is.character(coordinates) && length(coordinates) == 1L &&
                                 coordinates %in% c("principal", "standard")))) {
    .bad_input("`coordinates` must be NULL, \"principal\" or \"standard\"")
  }
  if (!(isTRUE(binary) || isFALSE(binary))) .bad_input("`binary` must be TRUE or FALSE")
  if (!(isTRUE(stemming) || isFALSE(stemming))) .bad_input("`stemming` must be TRUE or FALSE")
  if (!(is.null(stop_words) || (is.character(stop_words) && !anyNA(stop_words)))) {
    .bad_input("`stop_words` must be NULL or a character vector")
  }
  text <- field %in% c("titles", "abstracts") && is.null(column)
  if (!text && (stemming || ngrams != 1 || !is.null(stop_words))) {
    .bad_input("`ngrams`, `stemming` and `stop_words` are for the words of titles and abstracts, not for keywords")
  }
  data <- .bb_span(.bb_check(data), span)
  if (!is.null(column)) .bb_one_string(column, "column")
  column <- column %||% .cs_fields[[field]]
  .bb_needs(data, column)
  coordinates <- coordinates %||% if (method == "CA") "standard" else "principal"

  # The terms in order of their appearances (then by name), counted on the long form, one element per
  # appearance: which terms and which papers are kept is settled before any table of papers by terms is made.
  progress$stage("the terms of the papers read")
  found <- .cs_terms(data, field, column, sep, ngrams, stemming, stop_words, remove, caller)
  names_all <- unique(found$term)
  appearances <- tabulate(match(found$term, names_all), nbins = length(names_all))
  names_all <- names_all[order(-appearances, names_all, method = "radix")]
  code <- match(found$term, names_all)
  # The cell of an appearance, as a double: papers times terms can be more than an integer holds.
  cell <- (code - 1) * nrow(data) + found$row
  once <- !duplicated(cell)
  binary_table <- method == "MCA" || binary
  papers_of <- tabulate(code[once], nbins = length(names_all))
  occurrences_of <- tabulate(code, nbins = length(names_all))
  # What the column of a term adds to: with `once`, a term counts once in a paper.
  degree <- if (binary_table) papers_of else occurrences_of
  kept_terms <- which(degree >= min_degree)
  in_table <- code %in% kept_terms
  kept_rows <- sort(unique(found$row[in_table]))
  terms <- names_all[kept_terms]
  if (method == "MCA" && length(kept_rows) > 0L) {
    separating <- .cs_separating(kept_terms, papers_of, code, found$row)
    everywhere <- !(kept_terms %in% separating)
    if (any(everywhere)) {
      message(sprintf("%s: %d terms are in every paper kept and separate none (%s); left out", caller, sum(everywhere),
                      paste(utils::head(terms[everywhere], 5L), collapse = " | ")))
      kept_terms <- separating
      terms <- names_all[kept_terms]
      in_table <- code %in% kept_terms
      kept_rows <- sort(unique(found$row[in_table]))
    }
  }
  label <- switch(field, keywords = "author keywords", keywords_plus = "keywords plus", titles = "terms of titles",
                  abstracts = "terms of abstracts")
  if (!identical(column, .cs_fields[[field]])) label <- sprintf("terms of `%s`", column)
  message(sprintf("%s: %s %s of %s kept, at least %s %s each; %s of %s papers have a kept term, the others are left out",
                  caller, format(length(terms), big.mark = ","), label, format(length(names_all), big.mark = ","),
                  format(min_degree), if (binary_table) "papers" else "appearances",
                  format(length(kept_rows), big.mark = ","), format(nrow(data), big.mark = ",")))
  if (length(terms) < 3L || length(kept_rows) < 3L) {
    .bad_input(sprintf("%d terms and %d papers are left: a map needs three of each; lower `min_degree`",
                       length(terms), length(kept_rows)))
  }

  if (!identical(clusters, "auto") && clusters > length(terms)) {
    .bad_input(sprintf("`clusters` is %d, but only %d terms are kept", clusters, length(terms)))
  }
  cells <- as.numeric(length(kept_rows)) * length(terms)
  sparse <- cells >= 1e6 && length(kept_rows) >= length(terms) && sum(in_table) < cells / 4 &&
    requireNamespace("Matrix", quietly = TRUE)
  .cs_fits(length(kept_rows), length(terms), method, sparse = sparse)
  progress$stage("the table of papers by terms")
  # The table of the papers and terms kept, and no other: appearances add up in their cell.
  counts <- if (sparse) {
    if (binary_table) in_table <- in_table & once
    Matrix::sparseMatrix(i = match(found$row[in_table], kept_rows), j = match(code[in_table], kept_terms),
                         x = 1, dims = c(length(kept_rows), length(terms)))
  } else .cs_table(found$row[in_table], code[in_table], kept_rows, kept_terms, binary_table)
  rm(cell, once, in_table, code, found)

  progress$stage(sprintf("the plane (%s)", method))
  # The plane.
  if (method == "MDS") {
    shared <- if (sparse) as.matrix(Matrix::crossprod(counts)) else crossprod(counts)
    association <- shared / outer(diag(shared), diag(shared))
    association[is.nan(association)] <- 0
    distance <- 1 - association
    diag(distance) <- 0
    scaled <- stats::cmdscale(distance, k = 2L, eig = TRUE)
    plane <- unname(scaled$points)
    plane <- plane * rep(.cs_sign(plane), each = nrow(plane))
    positive <- scaled$eig[scaled$eig > 0]
    dimensions <- data.frame(dimension = seq_along(positive), eigenvalue = positive,
                             percent = 100 * positive / sum(positive), cumulative_percent = 100 * cumsum(positive) / sum(positive))
    term_contribution <- rep(NA_real_, length(terms))
  } else {
    fit <- if (method == "MCA") .cs_mca(counts) else if (sparse) .cs_sparse_ca(counts) else .cs_ca(counts)
    sign_of <- .cs_sign(fit$col_standard[, 1:2, drop = FALSE])
    eigenvalue <- fit$values ^ 2
    benzecri <- .cs_benzecri(eigenvalue)
    dimensions <- data.frame(dimension = seq_along(eigenvalue), eigenvalue = eigenvalue,
                             percent = 100 * eigenvalue / sum(eigenvalue),
                             cumulative_percent = 100 * cumsum(eigenvalue) / sum(eigenvalue),
                             benzecri_eigenvalue = benzecri, benzecri_percent = 100 * benzecri / sum(benzecri))
    scale_by <- sign_of * (if (coordinates == "principal") fit$values[1:2] else c(1, 1))
    plane <- fit$col_standard[, 1:2, drop = FALSE] * rep(scale_by, each = length(terms))
    paper_plane <- fit$row_standard[, 1:2, drop = FALSE] * rep(scale_by, each = length(kept_rows))
    # The share of the inertia of a dimension that a row or column accounts for: mass times squared standard coordinate.
    term_contribution <- rowSums(fit$col_mass * fit$col_standard[, 1:2, drop = FALSE] ^ 2)
    paper_contribution <- rowSums(fit$row_mass * fit$row_standard[, 1:2, drop = FALSE] ^ 2)
  }

  progress$stage("the clusters")
  # The clusters of the terms on the plane.
  tree <- stats::hclust(stats::dist(plane), method = linkage)
  chosen <- if (identical(clusters, "auto")) .cs_auto_clusters(tree$height, k_max) else as.integer(clusters)
  cluster <- stats::cutree(tree, k = chosen)
  term_map <- data.frame(term = terms, papers = papers_of[kept_terms], occurrences = occurrences_of[kept_terms],
                         dim1 = plane[, 1L], dim2 = plane[, 2L], contribution = term_contribution,
                         cluster = as.integer(cluster), stringsAsFactors = FALSE)
  centre_1 <- as.numeric(tapply(term_map$dim1, term_map$cluster, mean))
  centre_2 <- as.numeric(tapply(term_map$dim2, term_map$cluster, mean))
  by_papers <- term_map[order(term_map$cluster, -term_map$papers, term_map$term, method = "radix"), ]
  cluster_table <- data.frame(cluster = seq_len(chosen), terms = tabulate(term_map$cluster, nbins = chosen),
                              dim1 = centre_1, dim2 = centre_2,
                              top_terms = vapply(seq_len(chosen), \(k) paste(utils::head(by_papers$term[by_papers$cluster == k], 3L),
                                                                             collapse = "; "), character(1)),
                              stringsAsFactors = FALSE)
  leaf <- \(index) ifelse(index < 0L, terms[pmax(-index, 1L)], sprintf("step %d", pmax(index, 1L)))
  dendrogram <- data.frame(step = seq_along(tree$height), left = leaf(tree$merge[, 1L]), right = leaf(tree$merge[, 2L]),
                           height = tree$height, clusters = length(terms) - seq_along(tree$height),
                           stringsAsFactors = FALSE)

  # The papers on the plane, each in the cluster with the nearest centre.
  documents <- contributing <- cited_table <- NULL
  if (method != "MDS") {
    nearest <- integer(nrow(paper_plane))
    width <- max(1L, floor(1e6 / chosen))
    for (i in seq.int(1L, nrow(paper_plane), by = width)) {
      at <- i:min(i + width - 1L, nrow(paper_plane))
      nearest[at] <- max.col(-(outer(paper_plane[at, 1L], centre_1, "-") ^ 2 +
                               outer(paper_plane[at, 2L], centre_2, "-") ^ 2), ties.method = "first")
    }
    paper_id <- if ("SR" %in% names(data)) as.character(data$SR)[kept_rows] else as.character(kept_rows)
    cited <- if ("TC" %in% names(data)) .bb_number(data$TC)[kept_rows] else rep(NA_real_, length(kept_rows))
    documents <- data.frame(paper = paper_id, row = kept_rows, dim1 = paper_plane[, 1L], dim2 = paper_plane[, 2L],
                            contribution = paper_contribution, cited = cited, cluster = as.integer(nearest),
                            stringsAsFactors = FALSE)
    # The `top_documents` papers of each cluster with the largest `value`; ties go to the earlier row.
    top_by <- \(table, value) {
      by_cluster <- order(table$cluster, -value, table$row, method = "radix")
      rank <- sequence(tabulate(table$cluster, nbins = chosen))
      take <- which(rank <= top_documents)
      ordered <- table[by_cluster[take], , drop = FALSE]
      ordered$rank <- rank[take]
      ordered[c("cluster", "rank", setdiff(names(table), "cluster"))]
    }
    empty <- setdiff(seq_len(chosen), documents$cluster)
    if (length(empty) > 0L) {
      message(sprintf("%s: no paper is nearest the centre of cluster %s: it has no paper named", caller,
                      paste(empty, collapse = ", ")))
    }
    contributing <- top_by(documents, documents$contribution)
    if ("TC" %in% names(data)) {
      uncounted <- is.na(cited)
      if (any(uncounted)) message(sprintf("%s: %d papers without a citation count are not ranked as cited", caller, sum(uncounted)))
      if (!all(uncounted)) cited_table <- top_by(documents[!uncounted, , drop = FALSE], cited[!uncounted])
    } else {
      message(sprintf("%s: `data` has no column TC: no paper is ranked as cited", caller))
    }
  }
  rule <- if (identical(clusters, "auto")) sprintf("chosen by the largest jump in merge heights, at most %d", k_max) else "as given"
  message(sprintf("%s: %s, %s coordinates; %d clusters (%s), %s linkage", caller, method,
                  if (method == "MDS") "metric scaling" else coordinates, chosen, rule, linkage))
  .bb_result(term_map, "term_map", field,
             sprintf("Conceptual structure of the %s (%s): %d terms in %d clusters", label, method, length(terms), chosen),
             list(tables = list(dimensions = dimensions, clusters = cluster_table, documents = documents,
                                contributing = contributing, cited = cited_table, dendrogram = dendrogram),
                  method = method, coordinates = coordinates, chosen = chosen, leaf_order = tree$order, merge = tree$merge)) |>
    .bb_done(progress)
}

# ---- figures --------------------------------------------------------------------

# The terms named on a map, the first of the table (most papers first) and the first three of each cluster, and
# the most leaves a tree names.
.cs_named_terms <- function(table, n = 30L) {
  order_in <- order(-table$papers, table$term, method = "radix")
  in_cluster <- stats::ave(seq_along(order_in), table$cluster[order_in], FUN = seq_along)
  seq_len(nrow(table)) %in% order_in[seq_along(order_in) <= n | in_cluster <= 3L]
}
.cs_named_leaves <- 100L

.cs_shapes <- c(16, 17, 15, 18, 3, 4, 8, 1, 2, 0)

# The axis title of a dimension, with its share of the inertia: the corrected share for MCA.
.cs_axis <- function(about, k) {
  dims <- about$tables$dimensions
  if (is.null(dims) || nrow(dims) < k) return(sprintf("Dimension %d", k))
  share <- if (identical(about$method, "MCA")) dims$benzecri_percent[k] else dims$percent[k]
  sprintf("Dimension %d (%.1f%%)", k, share)
}

# The terms on the plane: a point per term, named beside it, each cluster with
# its own shape and colour and its hull lightly shaded.
.cs_map <- function(table, about) {
  table$group <- factor(sprintf("Cluster %d", table$cluster), levels = sprintf("Cluster %d", sort(unique(table$cluster))))
  hulls <- do.call(rbind, lapply(split(table, table$cluster), \(part) if (nrow(part) >= 3L) part[grDevices::chull(part$dim1, part$dim2), ]))
  named <- table[.cs_named_terms(table), , drop = FALSE]
  groups <- levels(table$group)
  colours <- rep_len(.bb_palette, length(groups))
  shapes <- rep_len(.cs_shapes, length(groups))
  figure <- ggplot2::ggplot(table, ggplot2::aes(x = .data$dim1, y = .data$dim2)) +
    ggplot2::geom_hline(yintercept = 0, linetype = "dashed", colour = "#999999", linewidth = .bb_lw(0.3)) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed", colour = "#999999", linewidth = .bb_lw(0.3))
  if (!is.null(hulls)) {
    figure <- figure + ggplot2::geom_polygon(data = hulls, ggplot2::aes(fill = .data$group, group = .data$group),
                                             alpha = 0.12, show.legend = FALSE) +
      ggplot2::scale_fill_manual(values = stats::setNames(colours, groups))
  }
  figure +
    ggplot2::geom_point(ggplot2::aes(colour = .data$group, shape = .data$group), size = .bb_lw(2.2)) +
    (if (requireNamespace("ggrepel", quietly = TRUE)) {
      # The names are kept apart, so that a crowded map can still be read.
      ggrepel::geom_text_repel(data = named, ggplot2::aes(label = .data$term, colour = .data$group), size = 2.8, seed = 1L,
                               max.overlaps = Inf, min.segment.length = 0.3, segment.size = 0.2, show.legend = FALSE)
    } else {
      ggplot2::geom_text(data = named, ggplot2::aes(label = .data$term, colour = .data$group), vjust = -0.7, size = 2.8,
                       show.legend = FALSE)
    }) +
    ggplot2::scale_colour_manual(values = stats::setNames(colours, groups)) +
    ggplot2::scale_shape_manual(values = stats::setNames(shapes, groups)) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = 0.12)) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = 0.08)) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(x = .cs_axis(about, 1L), y = .cs_axis(about, 2L),
                  caption = if (nrow(named) < nrow(table)) {
                    sprintf("Named: %s of %s terms, those in most papers", format(nrow(named), big.mark = ","),
                            format(nrow(table), big.mark = ","))
                  }) +
    .bb_theme() +
    .bb_legend_top()
}

# The tree of the clusters, drawn from its merges: each leaf a term, marked
# with the shape and colour of its cluster, and a dashed line where it is cut.
.cs_dendrogram <- function(table, about) {
  merges <- about$tables$dendrogram
  terms <- table$term
  steps <- nrow(merges)
  leaves_named <- length(terms) <= .cs_named_leaves
  # hclust's own merges: a negative number is a leaf (the term of that row), a positive one an earlier step.
  left <- -about$merge[, 1L]
  right <- -about$merge[, 2L]
  # The left-to-right order of the leaves is the order hclust gives them.
  leaves <- about$leaf_order
  leaf_x <- numeric(length(terms))
  leaf_x[leaves] <- seq_along(leaves)
  # The place and height of each node, step by step: a step needs the steps before it.
  node_x <- Reduce(\(xs, k) {
    at <- \(i) if (i > 0L) leaf_x[i] else xs[-i]
    xs[k] <- (at(left[k]) + at(right[k])) / 2
    xs
  }, seq_len(steps), numeric(steps))
  x_of <- \(i) ifelse(i > 0L, leaf_x[pmax(i, 1L)], node_x[pmax(-i, 1L)])
  y_of <- \(i) ifelse(i > 0L, 0, merges$height[pmax(-i, 1L)])
  segments <- rbind(
    data.frame(x = x_of(left), xend = x_of(left), y = y_of(left), yend = merges$height),
    data.frame(x = x_of(right), xend = x_of(right), y = y_of(right), yend = merges$height),
    data.frame(x = x_of(left), xend = x_of(right), y = merges$height, yend = merges$height))
  chosen <- about$chosen %||% length(unique(table$cluster))
  cut <- if (chosen > 1L) mean(c(0, merges$height)[c(steps - chosen + 2L, steps - chosen + 3L)]) else NA_real_
  ends <- data.frame(x = leaf_x, term = terms, group = factor(sprintf("Cluster %d", table$cluster),
                                                              levels = sprintf("Cluster %d", sort(unique(table$cluster)))))
  groups <- levels(ends$group)
  colours <- rep_len(.bb_palette, length(groups))
  shapes <- rep_len(.cs_shapes, length(groups))
  figure <- ggplot2::ggplot() +
    ggplot2::geom_segment(data = segments, ggplot2::aes(x = .data$x, xend = .data$xend, y = .data$y, yend = .data$yend),
                          linewidth = .bb_lw(0.4), colour = "#000000") +
    ggplot2::geom_point(data = ends, ggplot2::aes(x = .data$x, y = 0, colour = .data$group, shape = .data$group),
                        size = .bb_lw(2)) +
    ggplot2::scale_colour_manual(values = stats::setNames(colours, groups)) +
    ggplot2::scale_shape_manual(values = stats::setNames(shapes, groups)) +
    # The terms are the labels of the axis, under their leaves: the axis makes room for them.
    ggplot2::scale_x_continuous(breaks = if (leaves_named) leaf_x[leaves], labels = if (leaves_named) terms[leaves],
                                expand = ggplot2::expansion(add = 0.6)) +
    ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(mult = c(0.02, 0.03))) +
    ggplot2::labs(x = if (!leaves_named) sprintf("%s terms", format(length(terms), big.mark = ",")),
                  y = "Height") +
    .bb_theme() +
    .bb_legend_top() +
    ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(),
                   axis.text.x = ggplot2::element_text(angle = 90, hjust = 1, vjust = 0.5)) +
    ggplot2::coord_cartesian(clip = "off")
  if (!is.na(cut)) {
    figure <- figure + ggplot2::geom_hline(yintercept = cut, linetype = "dashed", colour = "#999999", linewidth = .bb_lw(0.4))
  }
  figure
}

# plot(x) draws the map of the terms; type = "dendrogram" the tree.
.bb_plot_term_map <- function(table, about, type = NULL) {
  type <- type %||% "map"
  switch(type, map = .cs_map(table, about), dendrogram = .cs_dendrogram(table, about),
         .bad_input("`type` must be \"map\" or \"dendrogram\""))
}
