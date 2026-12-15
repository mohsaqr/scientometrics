# Classification of cited works. A link has unit mass even when a work has
# several categories. Rows without a classification stay in coverage counts.
.fl_categories <- function(g, by, classification, sep) {
  if (is.null(classification)) {
    if (is.null(by)) .bad_input("provide a category column in by or a work classification")
    if (!g$local_ids) .bad_input("supply paper IDs for matching or a work classification")
    labels <- .fc_tokens(.fc_col(g$data, by), sep)
    lookup <- data.frame(work = g$ids[labels$paper], category = labels$key)
  } else {
    if (!is.data.frame(classification) || !all(c("work", "category") %in% names(classification)))
      .bad_input("classification must have work and category columns")
    lookup <- unique(data.frame(work = .fl_key(classification$work),
                                category = trimws(as.character(classification$category))))
    if (anyNA(lookup) || any(!nzchar(lookup$work)) || any(!nzchar(lookup$category)))
      .bad_input("classification needs non-empty identifiers and categories")
  }
  e <- .burn_rows(g$links, g$burn, g$data$PY[g$links$from])
  hit <- .ct_join_keys(e$key, lookup$work)
  if (!length(hit$left)) .bad_input("no cited works have matching categories")
  size <- tabulate(hit$left, nbins = nrow(e))
  links <- data.frame(edge = hit$left, paper = e$from[hit$left], category = lookup$category[hit$right],
                      weight = 1 / size[hit$left])
  coverage <- .fl_coverage(g)
  coverage$classified <- tabulate(match(g$data$PY[e$from[size > 0]], g$years), nbins = length(g$years))
  list(links = links, coverage = coverage)
}

# Q(p) is concave on the simplex when D is squared Euclidean.
.fl_distance <- function(distance, categories) {
  if (is.null(distance)) return(NULL)
  d <- distance
  if (!is.matrix(d) || !is.numeric(d) || !all(is.finite(d)) || any(d < 0) ||
      !all(categories %in% rownames(d)) || !all(categories %in% colnames(d)) ||
      anyDuplicated(rownames(d)) || anyDuplicated(colnames(d)))
    .bad_input("distance must be a non-negative finite matrix named for all cited categories")
  d <- d[categories, categories, drop = FALSE]
  if (!isSymmetric(d) || any(diag(d) != 0)) .bad_input("distance must be symmetric with zero diagonal")
  centered <- d - rowMeans(d) - rep(colMeans(d), each = nrow(d)) + mean(d)
  if (max(eigen(centered, symmetric = TRUE, only.values = TRUE)$values) > 1e-8 * max(1, d))
    .bad_input("distance must be squared Euclidean for the between-paper decomposition")
  d
}

#' Decompose the diversity of cited categories within and between papers
#'
#' @inheritParams field_cohesion
#' @param by Paper column giving categories, separated by `sep` when
#'   multiple. With no `classification`, cited papers take their categories
#'   from this column and unmatched works are unclassified.
#' @param classification Optional data frame with `work` (cited ID) and
#'   `category`, one row per assignment. Replaces the cited-side lookup.
#'   For integration supply either `classification` or `by`. Exchange always
#'   uses `by` for the citing side.
#'   Use stable work IDs in `column` for external classifications. Each cited
#'   work contributes equally, divided over its distinct categories.
#' @param distance Named matrix of squared Euclidean dissimilarities between
#'   categories. The default assigns one to different categories, zero to
#'   identical categories. This measures diversity of labels alone.
#' @param min_references Minimum number of classified works on a paper.
#' @details For category shares p, diversity is the quadratic form p' D p.
#'   Each eligible paper has equal weight. Total diversity uses the mean
#'   share vector. Within-paper diversity averages the individual diversities.
#'   The difference measures separation across papers. Interpret as
#'   disciplinary integration only with a suitable disciplinary classification.
#' @return A `scientometrics_result` with `integration` (annual total, within
#'   and between), `papers` (classified counts and individual diversities)
#'   and `coverage` (link counts before the eligibility threshold).
#'   `plot()` draws the within-paper component.
#' @references Cassi et al. (2017), \doi{10.1371/journal.pone.0170296}.
#' @examples
#' field_integration(learning_analytics, by = "type", span = c(2020, 2025))
#' @export
field_integration <- function(data, by = NULL, classification = NULL, distance = NULL, min_references = 1,
                              id = NULL, column = NULL,
                              match_by = c("doi", "title"), identity = c("work", "text"),
                              sep = ";", span = NULL, cited = NULL, drop = NULL, burn_in = 0) {
  if (!is.null(by) && !is.null(classification)) .bad_input("supply either `by` or `classification` for cited categories")
  .bb_whole(min_references, "min_references")
  g <- .fl_graph(data, id, column, match_by, identity, sep, span, cited, drop, burn_in)
  mapped <- .fl_categories(g, by, classification, sep)
  a <- mapped$links
  k <- tabulate(a$paper[!duplicated(a$edge)], nbins = nrow(g$data))
  eligible <- k >= min_references
  if (!any(eligible)) .bad_input("no papers have enough classified references")
  a <- a[eligible[a$paper], ]
  categories <- sort(unique(a$category))
  D <- .fl_distance(distance, categories)
  # Accumulate category probabilities sparsely for the default distance.
  weights <- a$weight / k[a$paper]
  code <- match(a$category, categories)
  diversity <- function(group, mass, n) {
    key <- .bb_pair_key(group, code)
    first <- !duplicated(key)
    prob <- rowsum(mass, key, reorder = FALSE)[, 1L]
    i <- group[first]
    j <- code[first]
    if (is.null(D)) {
      contribution <- prob * (1 - prob)
    } else {
      by_group <- split(seq_along(i), i)
      contribution <- numeric(length(i))
      for (idx in by_group) {
        v <- prob[idx]
        contribution[idx] <- v * as.numeric(D[j[idx], j[idx], drop = FALSE] %*% v)
      }
    }
    value <- rowsum(contribution, i)
    ans <- rep(NA_real_, n)
    ans[as.integer(rownames(value))] <- value[, 1L]
    ans
  }
  yr <- match(g$data$PY, g$years)
  count <- tabulate(yr[eligible], nbins = length(g$years))
  q <- diversity(a$paper, weights, length(k))
  year <- yr[a$paper]
  total <- diversity(year, weights / count[year], length(count))
  within <- as.numeric(tapply(q, factor(yr, levels = seq_along(count)), mean, na.rm = TRUE))
  within[count == 0] <- NA_real_
  main <- data.frame(year = g$years, eligible = count, total, within, between = pmax(0, total - within))
  papers <- data.frame(paper = g$ids, year = g$data$PY, classified = k, diversity = q)
  .fl_result(g, main, "integration", "Diversity within papers",
             list(papers = papers, coverage = mapped$coverage))
}

.bb_plot_integration <- function(table, about) .fc_series(table$year, table$within, about$title, "Mean diversity")

#' Trace citations from citing categories to cited categories
#'
#' @inheritParams field_integration
#' @param by Column giving the categories of the citing papers, also used
#'   for the cited papers when `classification` is absent. Separate multiple
#'   categories with `sep`. Each link has unit weight divided over the
#'   combinations of citing and cited categories.
#' @details The first category cites the second. The row percentage is
#'   conditional on both ends being classified. Links include same-year
#'   citations. A local bibliography alone cannot measure incoming citations
#'   from outside that bibliography. Unmatched works remain unclassified
#'   unless their categories are supplied.
#' @return A `scientometrics_result` with `exchange` (observed category
#'   pairs, fractional links and percentages within each citing category),
#'   `years` by citing year and `coverage` including counts classified at
#'   the cited end and at both ends. `summary` gives total links, links with
#'   both ends classified and their percentage. `plot()` draws the percentage matrix.
#' @references Yan et al. (2013), \doi{10.1016/j.joi.2012.11.008}.
#' @examples
#' field_exchange(learning_analytics, by = "type")
#' @export
field_exchange <- function(data, by, classification = NULL, id = NULL, column = NULL,
                           match_by = c("doi", "title"), identity = c("work", "text"),
                           sep = ";", span = NULL, cited = NULL, drop = NULL, burn_in = 0) {
  if (missing(by)) .bad_input("supply the category column in by")
  g <- .fl_graph(data, id, column, match_by, identity, sep, span, cited, drop, burn_in)
  mapped <- .fl_categories(g, by, classification, sep)
  a <- mapped$links
  b <- .fc_tokens(.fc_col(g$data, by), sep)
  hit <- .ct_join_keys(a$paper, b$paper)
  if (!length(hit$left)) .bad_input("no citations have categories at both ends")
  i <- hit$left
  paper <- a$paper[i]
  weight <- a$weight[i] / tabulate(b$paper, nbins = nrow(g$data))[paper]
  pairs <- data.frame(citing = b$key[hit$right], cited = a$category[i])
  year <- g$data$PY[paper]
  summarise <- function(group, margin) {
    out <- stats::aggregate(list(links = weight), group, sum)
    out$percent <- 100 * out$links / stats::ave(out$links, margin(out), FUN = sum)
    out
  }
  main <- summarise(pairs, function(x) x$citing)
  years <- summarise(data.frame(year, pairs), function(x) .bb_pair_key(x$year, x$citing))
  coverage <- mapped$coverage
  coverage$both <- tabulate(match(year[!duplicated(a$edge[i])], g$years), nbins = nrow(coverage))
  .fl_result(g, main, "exchange", "Citations by category",
             list(years = years, coverage = coverage))
}

.bb_plot_exchange <- function(table, about) {
  p <- ggplot2::ggplot(table, ggplot2::aes(x = .data$cited, y = .data$citing, fill = .data$percent)) +
    ggplot2::geom_tile(colour = "white") +
    ggplot2::scale_fill_gradient(low = "#eff6ff", high = "#005484", limits = c(0, 100)) +
    ggplot2::labs(x = "Cited", y = "Citing", fill = "Row %", title = about$title) + .bb_theme() +
    ggplot2::theme(legend.position = "right", axis.text.x = ggplot2::element_text(angle = 35, hjust = 1))
  if (length(unique(table$cited)) <= 8 && length(unique(table$citing)) <= 10) {
    p <- p + ggplot2::geom_text(ggplot2::aes(label = sprintf("%.1f%%", .data$percent),
                                            colour = .data$percent >= 60)) +
      ggplot2::scale_colour_manual(values = c("TRUE" = "white", "FALSE" = "black"), guide = "none")
  }
  p
}
