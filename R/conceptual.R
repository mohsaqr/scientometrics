# ---- the conceptual structure of a field -----------------------------------------
#
# The terms of a field (keywords, keywords plus, or the words of titles or
# abstracts) in a table of papers by terms, reduced to a plane by
# correspondence analysis, multiple correspondence analysis or metric
# multidimensional scaling, and the terms of the plane clustered. All of it in
# base R: correspondence analysis is the singular value decomposition of the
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
    parts <- strsplit(values, sep, fixed = TRUE)
    row <- rep.int(seq_along(parts), lengths(parts))
    term <- trimws(unlist(parts, use.names = FALSE) %||% character())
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
  share <- colMeans(x)
  scaled <- sweep(sweep(x, 2L, share), 2L, sqrt(share * (1 - share)), "/")
  eig <- eigen(crossprod(scaled) / papers, symmetric = TRUE)
  .cs_plane_exists(eig$values, keep)
  values <- sqrt(pmax(eig$values, 0) / terms)
  vectors <- eig$vectors[, seq_len(keep), drop = FALSE]
  row_standard <- (scaled %*% vectors) / rep(sqrt(eig$values[seq_len(keep)]), each = papers)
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
.cs_fits <- function(papers, terms, method, most = .cs_cells_max()) {
  side <- if (method == "CA") min(papers, terms) else terms
  cells <- max(as.numeric(papers) * terms, as.numeric(side) ^ 2)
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

#' Map the terms of a field on a plane and cluster them: its conceptual structure
#'
#' @description
#' `theme_structure()` places the terms of a field (keywords, keywords
#' plus, or the words of titles or abstracts) on a plane, so that terms
#' written in the same papers stand together and terms rarely written
#' together stand apart, and groups the terms of the plane into clusters. It
#' answers which groups of concepts make up a field. This is the conceptual
#' structure map of `bibliometrix::conceptualStructure()` (Cuccurullo et al., 2016). The papers are placed on the
#' same plane, and for each cluster the papers that do most to set its
#' dimensions, and the most cited, are named.
#'
#' @details
#' **The table.** Each paper is a row and each term a column. A term is
#' kept when its column adds to at least `min_degree`: for `"MCA"`, or with
#' `binary = TRUE`, the papers that have it; otherwise the times it is
#' written, a term written twice in one paper counting twice (as in
#' bibliometrix). Papers without a kept term are left out, and the message
#' says how many. For `"MCA"`, a term in every paper kept separates none and
#' is left out too.
#'
#' **The plane.**
#' * `"CA"`, correspondence analysis of the table of papers by terms: the
#'   singular value decomposition of its standardised residuals,
#'   `(p_ij - r_i c_j) / sqrt(r_i c_j)`, with `p_ij` the share of the table in
#'   a cell and `r_i`, `c_j` the shares of its row and column (Greenacre,
#'   2017). The eigenvalues add to the total inertia, the chi-square of the
#'   table over its total. The coordinates are the same as those of
#'   `ca::ca()` and `FactoMineR::CA()` up to the sign of a dimension.
#' * `"MCA"` (default, as in bibliometrix), multiple correspondence analysis:
#'   each term a variable with two categories, present and absent, and the
#'   term placed at its category "present" (Le Roux & Rouanet, 2010). The
#'   eigenvalues add to 1. The same numbers as
#'   `ca::mjca(lambda = "indicator")`, which bibliometrix uses.
#' * `"MDS"`, metric multidimensional scaling ([stats::cmdscale()]) of one
#'   minus the association strength of each pair of terms (van Eck & Waltman,
#'   2009). With `binary = TRUE` the strength is the papers they share over
#'   the product of their papers. With `binary = FALSE` the times a term is
#'   written take the place of the papers, as in bibliometrix: the sum of
#'   their products for a pair, and the sum of the squares for each term.
#'   No paper is placed and no paper table is made.
#'
#' `coordinates` says how the terms and papers are scaled. bibliometrix
#' draws `"CA"` in standard coordinates, which spread the rare terms far
#' from the centre, and `"MCA"` in principal coordinates (standard ones
#' times the singular value of the dimension), the distances of the
#' analysis; `NULL` (default) does the same. Give `"principal"` or
#' `"standard"` to choose. The variance of a dimension is its share of the
#' inertia (`percent`); for `"MCA"` the shares understate the dimensions,
#' and Benzecri's correction is the one commonly read (Benzecri, 1979): with
#' `Q` the number of dimensions, an eigenvalue `e` above `1 / Q` becomes
#' `(Q / (Q - 1))^2 (e - 1 / Q)^2`, and one below becomes 0
#' (`benzecri_eigenvalue`, `benzecri_percent`). bibliometrix labels the axes
#' of `"CA"` with the corrected shares too, a correction meant for `"MCA"`:
#' here the map of `"CA"` is labelled with `percent`.
#'
#' The sign of a dimension has no meaning; the term farthest from the centre
#' is put on the positive side.
#'
#' **The clusters.** The terms are clustered on their two coordinates by
#' hierarchical clustering ([stats::hclust()], `linkage = "average"` as in
#' bibliometrix). With `clusters = "auto"` the tree is cut below the merge
#' after which the merge heights jump the most, into at most `k_max`
#' clusters: bibliometrix's rule. A number gives that many clusters
#' (bibliometrix caps it at `k_max` without saying so; here it is used as
#' given). The tree is in the table `"dendrogram"`.
#'
#' **The papers.** A paper's contribution is the share of the inertia of the
#' first two dimensions it accounts for, its mass times its squared standard
#' coordinate summed over the two (each dimension adds to 1, so the
#' contributions of all the papers add to 2). A paper belongs to the cluster
#' with the nearest centre on the plane. For each cluster, the
#' `top_documents` papers with the largest contribution and the most cited
#' are named.
#'
#' **Titles and abstracts.** Their terms are every stretch of exactly
#' `ngrams` words, read as [keyword_extract()] reads them with
#' `method = "ngrams"`: English stop words, numbers and punctuation end a
#' stretch. bibliometrix uses the stop words of the tidytext package and
#' lets a stretch run over punctuation, so its terms of titles and abstracts
#' are not the same. `stemming = TRUE` writes every word as its Porter stem
#' (SnowballC).
#'
#' **Limits.** The map shows two dimensions, which often hold a small part
#' of the inertia; read the table `"dimensions"` with it. The clusters
#' depend on the rule that cuts the tree, and on the terms kept: try another
#' `min_degree`. A keyword is read as it is written, except that spellings
#' differing only in capitals are one keyword, shown as most papers write it
#' (as [keyword_descriptives()] counts them; data all in capitals is read as it is).
#' Clean the keywords first ([keyword_clean()]).
#'
#' **Size.** The terms and papers kept are settled first, counting on the
#' list of appearances, and only their table is made: memory follows the
#' terms kept by `min_degree`, not the vocabulary. The analysis is dense. A
#' table of more than 200 million cells (the papers kept times the terms
#' kept, or the terms times the terms when that is more) is refused before
#' it is made, with the numbers: raise `min_degree`. Where the memory is
#' there, `options(scientometrics.dense_cells = )` sets another limit.
#'
#' @inheritParams keyword_descriptives
#' @param field The terms: `"keywords"` (default, `DE`), `"keywords_plus"`
#'   (`ID`), `"titles"` (`TI`) or `"abstracts"` (`AB`).
#' @param method `"MCA"` (default), `"CA"` or `"MDS"`.
#' @param min_degree The least that the column of a term adds to for the
#'   term to be kept, one whole number. Default 2.
#' @param clusters `"auto"` (default) or the number of clusters, one whole
#'   number from 1 to the number of terms kept.
#' @param k_max The most clusters `"auto"` gives. Default 5.
#' @param linkage The linkage of [stats::hclust()]: `"average"` (default),
#'   `"ward.D"`, `"ward.D2"`, `"single"`, `"complete"`, `"mcquitty"`,
#'   `"median"` or `"centroid"`.
#' @param coordinates `"principal"`, `"standard"` or `NULL` (default):
#'   standard for `"CA"` and principal for `"MCA"`, as in bibliometrix.
#'   Not used by `"MDS"`.
#' @param binary For `"CA"` and `"MDS"`: count a term once in a paper that
#'   writes it twice? Default `FALSE`, as in bibliometrix. `"MCA"` always
#'   counts it once.
#' @param top_documents The papers named in each cluster. Default 2.
#' @param ngrams For titles and abstracts, the words of a term. Default 1.
#' @param stemming For titles and abstracts, write each word as its stem?
#'   Default `FALSE`.
#' @param stop_words For titles and abstracts, words that end a term, added
#'   to the English stop words. Default `NULL`.
#' @param column A column to read the terms from, split on `sep`, in place
#'   of the column of `field`; for instance one written by
#'   [keyword_extract()]. Default `NULL`.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. [get_results()] gives its tables by
#'   name, each a data frame:
#'   * `get_results(x, "term_map")` (also `as.data.frame(x)`): one row per
#'     term kept, most written first: `term`, `papers` (papers with it),
#'     `occurrences` (times written), `dim1`, `dim2`, `contribution` (its
#'     share of the inertia of the two dimensions; `NA` for `"MDS"`) and
#'     `cluster`.
#'   * `get_results(x, "dimensions")`: one row per dimension: `dimension`,
#'     `eigenvalue`, `percent`, `cumulative_percent` and, for `"CA"` and
#'     `"MCA"`, `benzecri_eigenvalue` and `benzecri_percent`. For `"MDS"`,
#'     the eigenvalues of [stats::cmdscale()] above 0, `percent` their share
#'     of the sum of those.
#'   * `get_results(x, "clusters")`: one row per cluster: `cluster`,
#'     `terms`, `dim1` and `dim2` (the centre) and `top_terms` (the three
#'     terms with most papers).
#'   * `get_results(x, "documents")` (not for `"MDS"`): one row per paper on
#'     the map: `paper` (the `SR` of the paper, or its row), `row`, `dim1`,
#'     `dim2`, `contribution`, `cited` (`TC`, `NA` without it) and
#'     `cluster`.
#'   * `get_results(x, "contributing")` and `get_results(x, "cited")` (not
#'     for `"MDS"`; `"cited"` only with `TC`): the papers named in each
#'     cluster: `cluster`, `rank` and the columns of `"documents"`.
#'   * `get_results(x, "dendrogram")`: one row per merge of the tree: `step`,
#'     `left`, `right` (a term, or `"step k"` for the group made at step k),
#'     `height` and `clusters` (the clusters after the merge).
#'
#'   `plot(x)` draws the map; `plot(x, type = "dendrogram")` the tree. A map
#'   of more than 30 terms names the 30 in most papers and the 3 first terms
#'   of each cluster; a tree of more than 100 terms names none.
#'   Raises `scientometrics_bad_input` for a bad `data` or argument, a
#'   missing column, `ngrams`, `stemming` or `stop_words` given for
#'   keywords, more clusters than terms, and fewer than three terms or three
#'   papers left; `scientometrics_too_large` (also a
#'   `scientometrics_bad_input`) when the table of the papers and terms kept
#'   is larger than the analysis takes on (see Size);
#'   `scientometrics_missing_package` for `stemming = TRUE` without
#'   SnowballC. A `method` or `field` that is not one of the names is
#'   refused with `scientometrics_bad_input`.
#'
#' @references
#' Benzecri, J.-P. (1979). Sur le calcul des taux d'inertie dans l'analyse
#' d'un questionnaire, addendum et erratum a \[BIN. MULT.\]. *Les Cahiers
#' de l'Analyse des Donnees*, 4(3), 377-378.
#' \url{https://www.numdam.org/item/CAD_1979__4_3_377_0/}
#'
#' Cuccurullo, C., Aria, M., & Sarto, F. (2016). Foundations and trends in
#' performance management. A twenty-five years bibliometric analysis in
#' business and public administration domains. *Scientometrics*, 108(2),
#' 595-611. \doi{10.1007/s11192-016-1948-8}
#'
#' Greenacre, M. (2017). *Correspondence analysis in practice* (3rd ed.).
#' Chapman and Hall/CRC. \doi{10.1201/9781315369983}
#'
#' Le Roux, B., & Rouanet, H. (2010). *Multiple correspondence analysis*.
#' SAGE. \doi{10.4135/9781412993906}
#'
#' van Eck, N. J., & Waltman, L. (2009). How to normalize cooccurrence
#' data? An analysis of some well-known similarity measures. *Journal of
#' the American Society for Information Science and Technology*, 60(8),
#' 1635-1651. \doi{10.1002/asi.21075}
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
                                 span = NULL, remove = NULL) {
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

  .cs_fits(length(kept_rows), length(terms), method)
  # The table of the papers and terms kept, and no other: appearances add up in their cell.
  counts <- .cs_table(found$row[in_table], code[in_table], kept_rows, kept_terms, binary_table)

  # The plane.
  if (method == "MDS") {
    shared <- crossprod(counts)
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
    fit <- if (method == "CA") .cs_ca(counts) else .cs_mca(counts)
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

  # The clusters of the terms on the plane.
  tree <- stats::hclust(stats::dist(plane), method = linkage)
  chosen <- if (identical(clusters, "auto")) .cs_auto_clusters(tree$height, k_max) else as.integer(clusters)
  if (chosen > length(terms)) .bad_input(sprintf("`clusters` is %d, but only %d terms are kept", chosen, length(terms)))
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
    nearest <- max.col(-(outer(paper_plane[, 1L], centre_1, "-") ^ 2 + outer(paper_plane[, 2L], centre_2, "-") ^ 2),
                       ties.method = "first")
    paper_id <- if ("SR" %in% names(data)) as.character(data$SR)[kept_rows] else as.character(kept_rows)
    cited <- if ("TC" %in% names(data)) .bb_number(data$TC)[kept_rows] else rep(NA_real_, length(kept_rows))
    documents <- data.frame(paper = paper_id, row = kept_rows, dim1 = paper_plane[, 1L], dim2 = paper_plane[, 2L],
                            contribution = paper_contribution, cited = cited, cluster = as.integer(nearest),
                            stringsAsFactors = FALSE)
    # The `top_documents` papers of each cluster with the largest `value`; ties go to the earlier row.
    top_by <- \(table, value) {
      ordered <- table[order(table$cluster, -value, table$row, method = "radix"), , drop = FALSE]
      ordered$rank <- sequence(tabulate(ordered$cluster, nbins = chosen))
      ordered <- ordered[ordered$rank <= top_documents, , drop = FALSE]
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
                  method = method, coordinates = coordinates, chosen = chosen, leaf_order = tree$order, merge = tree$merge))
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
