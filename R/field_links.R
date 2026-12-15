# One distinct edge per paper and cited work. Keep unidentified destinations
# for coupling and coverage. Only links to identified local papers can accrue
# incoming citations. The exact-ID path avoids parsing formatted references.
.fl_key <- function(x) sub("^https?://openalex.org/", "", trimws(as.character(x)), ignore.case = TRUE)

.fl_graph <- function(data, id, column, match_by, identity, sep, span, cited, drop, burn_in) {
  if (!is.null(cited)) {
    if (!is.null(column)) .bad_input("supply either `column` for work IDs or `cited` for parsed references")
    data <- .bb_cited(.bb_check(data), cited, "field", span)
  }
  d <- .fc_data(data, span, drop)
  burn <- .field_burn(d$PY, burn_in, drop)
  .bb_one_string(sep, "sep")
  # Dimensions and some other exports store the unparsed text here too.
  # Prefer formatted references in mixed exports unless the IDs are clear.
  if (is.null(cited) && is.null(column) && "references_raw" %in% names(d)) {
    raw <- d$references_raw
    raw <- raw[!is.na(raw) & nzchar(trimws(raw))]
    if (length(raw) && (!"CR" %in% names(d) ||
        all(grepl("^W[0-9]+$", .fl_key(.fc_tokens(raw, sep)$key))))) column <- "references_raw"
  }
  if (is.null(id)) {
    if (!is.null(column) && "UT" %in% names(d) && any(grepl("^W[0-9]+$", .fl_key(d$UT)))) {
      id <- "source_id"
    } else if ("id" %in% names(d)) id <- "id"
  }
  ids <- if (!is.null(id)) .fl_key(.fc_col(d, id)) else as.character(seq_len(nrow(d)))
  if (anyNA(ids) || any(!nzchar(ids)) || anyDuplicated(ids))
    .bad_input("paper identifiers must be unique and non-empty")
  if (!is.null(column)) {
    if (!identical(match_by, c("doi", "title")) || !identical(identity, c("work", "text")))
      .bad_input("`match_by` and `identity` apply only to formatted references")
    raw <- .fc_tokens(.fc_col(d, column), sep)
    from <- raw$paper
    key <- .fl_key(raw$key)
    # Row positions are never assumed to identify a cited work.
    to <- if (is.null(id)) rep(NA_integer_, length(key)) else match(key, ids)
    keep <- nzchar(key) & (is.na(to) | from != to) & .bb_first_of(from, key)
    links <- data.frame(from = from[keep], to = to[keep], key = key[keep])
    method <- paste("Identifiers in", column)
  } else {
    .bb_needs(d, "CR")
    match_by <- .ct_by(match_by)
    if (identical(identity, c("work", "text"))) identity <- "work"
    identity <- .rf_identity(identity)
    graph <- .dr_graph(d, match_by, identity, sep, ids, 1L)
    p <- graph$paper_edges
    w <- graph$work_edges
    other <- if (nrow(w)) paste0("unmatched:", w$code) else character()
    if (any(other %in% ids)) .bad_input("paper IDs conflict with the unmatched work codes")
    links <- data.frame(from = c(p$citing, w$paper), to = c(p$cited, rep(NA_integer_, nrow(w))),
                        key = c(ids[p$cited], other))
    method <- paste("Formatted references", paste(match_by, collapse = ", "), identity, sep = " / ")
  }
  if (!nrow(links)) .bad_input("no usable references")
  list(data = d, ids = ids, links = links, years = sort(unique(d$PY)), local_ids = !is.null(id) || is.null(column),
       size = tabulate(links$from, nbins = nrow(d)), method = method, burn = burn)
}

# Only report retained cohorts. Exchange is already pooled over the retained
# citing years in .fl_categories(), where all cited works remain available.
.fl_result <- function(g, main, kind, title, tables) {
  if (!is.null(g$burn)) {
    if ("year" %in% names(main)) main <- .burn_rows(main, g$burn)
    tables <- lapply(tables, .burn_rows, burn = g$burn)
    tables$burn_in <- g$burn
  }
  # Summarise after applying the reporting window. Unfinished cohorts
  # contribute neither entrants nor papers to the overall entry rate.
  if (kind == "canon") {
    complete <- main[main$window_complete, , drop = FALSE]
    papers <- sum(complete$papers)
    entered <- sum(complete$entered)
    tables$summary <- data.frame(cohorts = nrow(complete), papers, entered,
                                 percent_entered = if (papers > 0) 100 * entered / papers else NA_real_)
  }
  if (kind == "exchange") {
    links <- sum(tables$coverage$links)
    classified <- sum(tables$coverage$both)
    tables$summary <- data.frame(links, classified, percent_classified = 100 * classified / links)
  }
  .bb_result(main, kind, "documents", title, list(tables = tables))
}

.fl_coverage <- function(g) {
  counts <- function(y) tabulate(match(y, g$years), nbins = length(g$years))
  y <- g$data$PY
  data.frame(year = g$years, papers = counts(y), with_references = counts(y[g$size > 0]),
             links = counts(y[g$links$from]), local = counts(y[g$links$from[!is.na(g$links$to)]]),
             matching = g$method)
}

#' Measure the knowledge base shared by papers published in the same year
#'
#' @inheritParams field_periods
#' @param id Unique paper identifier column. By default use OpenAlex work
#'   identifiers in `source_id` for OpenAlex lists, otherwise `id`. For
#'   formatted references without IDs, row numbers label papers.
#' @param column Column containing separated work identifiers, in the same
#'   namespace as `id`. Use `references_raw` by default for OpenAlex IDs or
#'   when the bibliography has no formatted references. Otherwise
#'   parse `references` or `CR` with the graph rules of [citation_disruption()].
#'   OpenAlex work URLs and short IDs are equivalent. Duplicate and self
#'   links are removed. A missing paper ID column prevents local ID matching.
#' @param sep Separator between works or categories, normally a semicolon.
#' @param cited References from [reference_extract()] or [reference_read()] with
#'   an `id` for matching papers. Supply this instead of an ID-list `column`.
#' @param match_by Matching rules for formatted references, as in [networks()].
#' @param identity Identify unmatched formatted references by work or exact text,
#'   as in [citation_disruption()].
#' @details The cosine for a pair of papers is their number of shared works
#'   divided by the geometric mean of their list sizes. Average over all pairs
#'   with nonempty lists, including those sharing nothing. For each cited
#'   work, sum the weights `1/sqrt(list size)` over its citing papers. Its
#'   contribution is the square of that sum minus the sum of squared weights,
#'   divided by `m * (m - 1)` for m eligible papers. This avoids creating
#'   the pair matrix. The remainder excludes the leading contribution while
#'   keeping list sizes fixed. Formatted unmatched codes are local to the fit.
#' @return A `scientometrics_result` with `cohesion` (annual mean cosine,
#'   leading work, contribution and remainder), `contributions` by shared
#'   work and year, and `coverage` including matching method. Fewer than two
#'   eligible papers gives no estimate. `plot()` draws the annual cosine.
#' @references Kessler (1963), \doi{10.1002/asi.5090140103}.
#' @examples
#' field_cohesion(learning_analytics, span = c(2021, 2025))
#' @export
field_cohesion <- function(data, id = NULL, column = NULL,
                           match_by = c("doi", "title"), identity = c("work", "text"),
                           sep = ";", span = NULL, cited = NULL, drop = NULL, burn_in = 0) {
  g <- .fl_graph(data, id, column, match_by, identity, sep, span, cited, drop, burn_in)
  coverage <- .fl_coverage(g)
  e <- g$links
  year <- g$data$PY[e$from]
  w <- 1 / sqrt(g$size[e$from])
  key <- .bb_pair_key(year, e$key)
  first <- !duplicated(key)
  sums <- rowsum(cbind(w, w^2, 1), key, reorder = FALSE)
  eligible <- coverage$with_references
  m <- as.numeric(eligible[match(year[first], g$years)])
  parts <- data.frame(year = year[first], work = e$key[first], papers = sums[, 3L],
                      contribution = (sums[, 1L]^2 - sums[, 2L]) / (m * (m - 1)), row.names = NULL)
  parts <- parts[parts$papers > 1, ]
  parts <- parts[order(parts$year, -parts$contribution, parts$work, method = "radix"), ]
  first <- match(g$years, parts$year)
  cosine <- numeric(length(g$years))
  if (nrow(parts)) {
    total <- rowsum(parts$contribution, parts$year)
    cosine[match(rownames(total), as.character(g$years))] <- total[, 1L]
  }
  cosine[eligible < 2] <- NA_real_
  top <- ifelse(is.na(first), 0, parts$contribution[first])
  top[eligible < 2] <- NA_real_
  main <- data.frame(year = g$years, eligible, cosine, leading_work = parts$work[first],
                     leading_contribution = top, remainder = cosine - top)
  .fl_result(g, main, "cohesion", "Shared references within each year",
             list(contributions = parts, coverage = coverage))
}

.bb_plot_cohesion <- function(table, about) .fc_series(table$year, table$cosine, about$title, "Mean cosine")

# Only later papers can contribute to uptake. A missed intermediate year,
# even one deliberately left out, invalidates the entire follow-up window.
.fl_cohorts <- function(g, window, top = NULL) {
  .bb_whole(window, "window")
  e <- g$links
  y <- g$data$PY
  age <- y[e$from] - y[e$to]
  if (all(is.na(age))) .bad_input("no local citation links found. Check the paper IDs and reference lists")
  later <- which(!is.na(age) & age > 0)
  counts <- tabulate(e$to[later[age[later] <= window]], nbins = length(y))
  coverage <- .fl_coverage(g)
  years <- g$years
  follow <- lapply(years, function(yr) which(years > yr & years <= yr + window))
  complete <- vapply(follow, function(i) length(i) == window && all(coverage$with_references[i] > 0), TRUE)
  cohorts <- split(seq_along(y), factor(y, levels = years))
  totals <- function(v) unname(vapply(cohorts, function(i) sum(v[i]), 0))
  observed <- complete[match(y, years)]
  details <- data.frame(paper = g$ids, year = y, window_complete = observed,
                        citations = ifelse(observed, counts, NA_integer_))
  main <- data.frame(year = years, papers = lengths(cohorts), window_complete = complete,
                     row.names = NULL)
  extra <- NULL
  if (is.null(top)) {
    main$reached <- totals(details$citations > 0)
    main$percent_reached <- 100 * main$reached / main$papers
    main$citations <- totals(details$citations)
    main$citing_pool <- vapply(follow, function(i) sum(coverage$papers[i]), 0)
    main$citing_pool[!complete] <- NA_real_
    kind <- "uptake"
    title <- sprintf("Local citations within %d years", window)
  } else {
    entered <- rep(NA_real_, length(y))
    # Rank all earlier papers, even those older than the cohort horizon.
    # Only papers receiving a citation can enter, including all positive ties.
    indices <- split(e$to[later], factor(y[e$from[later]], levels = years))
    extra <- vector("list", length(years))
    for (i in seq_along(years)) {
      yr <- years[i]
      pool <- sum(y < yr)
      slots <- ceiling(pool * top)
      score <- tabulate(indices[[i]], nbins = length(y))
      positive <- which(score > 0)
      cut <- if (length(positive)) sort(score[positive], decreasing = TRUE)[min(slots, length(positive))] else NA_real_
      winners <- which(score >= cut)
      new <- winners[is.na(entered[winners]) & yr - y[winners] <= window]
      entered[new] <- yr
      extra[[i]] <- data.frame(year = yr, pool, slots, minimum_citations = cut, selected = length(winners))
    }
    extra <- do.call(rbind, extra)
    details$first_entry <- ifelse(observed, entered, NA_real_)
    main$entered <- ifelse(complete, totals(!is.na(entered)), NA_real_)
    main$percent_entered <- 100 * main$entered / main$papers
    kind <- "canon"
    title <- sprintf("Entry into the top %g%% within %d years", 100 * top, window)
  }
  .fl_result(g, main, kind, title,
             list(papers = details, coverage = coverage, cutoffs = extra))
}

#' Measure early local citation uptake by publication cohort
#'
#' @inheritParams field_cohesion
#' @param window Number of complete calendar years following publication.
#'   Same-year citations are excluded. Both the citing and cited papers
#'   must be in the retained data. Each follow-up year must have papers with
#'   references. Missing coverage makes the cohort estimate unavailable.
#' @return A `scientometrics_result`. `uptake` gives annual cohorts, the number
#'   and percentage of all papers cited at least once, local citation counts
#'   and the potential citing pool. `papers` gives individual counts and
#'   `coverage` gives annual denominators. `plot()` draws percentages.
#' @references Nicolaisen and Frandsen (2019), \doi{10.1007/s11192-019-03064-5}.
#' @examples
#' field_uptake(learning_analytics, span = c(2017, 2025))
#' @export
field_uptake <- function(data, window = 3, id = NULL, column = NULL,
                         match_by = c("doi", "title"), identity = c("work", "text"),
                         sep = ";", span = NULL, cited = NULL, drop = NULL, burn_in = 0) {
  .fl_cohorts(.fl_graph(data, id, column, match_by, identity, sep, span, cited, drop, burn_in), window)
}

#' Estimate entry into the most cited group by publication cohort
#'
#' @inheritParams field_uptake
#' @param share Fraction of all earlier papers to select each citing year.
#'   Round the number of places up, include ties at the cutoff and require
#'   at least one local citation in the citing year.
#' @details Rank papers by citations received in each calendar year, not
#'   cumulative citations. The pool includes all earlier retained papers.
#'   A paper qualifies if it enters at least once in its follow-up window.
#'   Shortening the historical span changes the pool. Small cohorts and ties
#'   can produce entry rates far above the nominal share.
#' @return A `scientometrics_result` with `canon` (cohort size, window
#'   completeness, number and percentage entering), `cutoffs` (annual
#'   pool, places, threshold and number selected), `papers` (year of first
#'   entry, missing for non-entry or incomplete follow-up), `coverage`
#'   and `summary` (entry among papers with complete follow-up).
#'   `plot()` draws the percentage of each complete cohort entering.
#' @references Adapted from Chu and Evans (2021), \doi{10.1073/pnas.2021636118}.
#' @examples
#' field_canon(learning_analytics, share = 0.05, window = 3)
#' @export
field_canon <- function(data, share = 0.01, window = 5, id = NULL, column = NULL,
                        match_by = c("doi", "title"), identity = c("work", "text"),
                        sep = ";", span = NULL, cited = NULL, drop = NULL, burn_in = 0) {
  if (!(is.numeric(share) && length(share) == 1 && is.finite(share) && share > 0 && share <= 1))
    .bad_input("share must be above zero and at most one")
  .fl_cohorts(.fl_graph(data, id, column, match_by, identity, sep, span, cited, drop, burn_in), window, share)
}

.bb_plot_uptake <- function(table, about) .fc_series(table$year, table$percent_reached, about$title, "Cited (%)")
.bb_plot_canon <- function(table, about) .fc_series(table$year, table$percent_entered, about$title, "Entered (%)")
