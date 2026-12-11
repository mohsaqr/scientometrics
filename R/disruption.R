# ---- disruption: do later papers cite a paper in place of its references? ----------

# The citers of one focal paper and of its references, counted by type. `works_of`: the cited nodes of each
# paper (papers of the data and works outside it); `citers_of`: the papers citing each node;
# `citers_of_paper`: the papers of the data matched as citing each paper. A citer is a paper of a later year,
# at most `window` years after.
.dr_one <- function(focal, works_of, citers_of, citers_of_paper, year, window, shared) {
  start <- year[focal]
  in_window <- \(papers) papers[!is.na(year[papers]) & year[papers] > start & year[papers] <= start + window]
  # Every paper citing a reference of the focal paper, once per reference it shares with the focal paper.
  coupled <- in_window(as.integer(unlist(citers_of[works_of[[focal]]], use.names = FALSE)))
  coupled <- rle(sort.int(coupled[coupled != focal], method = "radix"))
  citing <- unique(in_window(citers_of_paper[[focal]]))
  # How many references of the focal paper each of its citers also cites (0 for none).
  shares <- coupled$lengths[match(citing, coupled$values)]
  shares[is.na(shares)] <- 0L
  # Citers of the references only (type k), with the references each shares.
  only_references <- coupled$lengths[!(coupled$values %in% citing)]
  c(citations = length(citing), n_i = sum(shares == 0L), n_j = sum(shares >= 1L),
    n_k = length(only_references), shared_i = sum(shares < shared), shared_j = sum(shares >= shared),
    shared_k = sum(only_references >= shared))
}

# The citation graph the index is counted on, from the papers of the data and the references they hold:
# `paper_edges` (`citing`, `cited`: rows of the data) and `work_edges` (`paper`, `code`: a work outside the
# data, numbered 1 to `works`). A reference is one of three things:
#   - a citation of a paper of the data: matched to it by reference_match(), or written in another spelling of
#     a work (the same key, `identity`) that is matched to that paper and to no other, so that which spelling a
#     paper wrote first cannot change its graph (a spelling stating a DOI other than the paper's excepted);
#   - a reference of a paper to itself (a data error): matched to the paper that holds it, or another spelling
#     of a work matched to it; left out of the graph, however it is spelled and wherever else it is written;
#   - a work outside the data, known by its key. A key whose spellings are matched to several papers is placed
#     only where a paper's own spelling is matched; elsewhere it stays a work outside the data.
.dr_graph <- function(data, by, identity, sep, ids, cores) {
  matched <- .ct_match(data, by, sep, TRUE, ids, "disruption_index")
  # A reference that matches several papers whose titles are equally good names one of them, not both: it is
  # left out of the citation graph's links and read as a work outside the data.
  links <- matched$links[matched$links$candidates == 1L, , drop = FALSE]
  tied <- unique(matched$links[matched$links$candidates > 1L, c("citing", "reference"), drop = FALSE])
  if (nrow(tied) > 0L) {
    message(sprintf(paste0("citation_disruption: %s references that match several papers equally well are read as works ",
                           "outside the data, not as citations of each"), format(nrow(tied), big.mark = ",")))
  }
  itself <- matched$itself
  pieces <- .ct_split(data$CR, sep, strip_quotes = TRUE)
  texts <- unique(pieces$reference)
  # Each distinct reference is read once, in parts of about equal size, one part per process; the keys are made
  # from all of them together (.rf_work() compares the volumes of a key across references).
  chunks <- split(seq_along(texts), ceiling(seq_along(texts) / ceiling(length(texts) / cores)))
  parsed <- do.call(rbind, .bb_parallel(chunks, \(rows) {
    .rf_parse(texts[rows])[c("reference", "family", "year", "page", "volume", "title_start", "doi")]
  }, min(cores, length(chunks)), each = 8 * as.numeric(utils::object.size(texts)) / length(chunks),
  caller = "citation_disruption"))
  work <- .rf_work(parsed, identity)
  works <- unique(work[!is.na(work)])
  code_of <- \(text) match(work, works)[match(text, texts)]
  pieces$code <- code_of(pieces$reference)
  pieces <- pieces[!is.na(pieces$code), , drop = FALSE]
  # A reference without a key ("10.1234/123", a DOI alone) is still a citation when it is matched to a paper.
  if (nrow(pieces) == 0L && nrow(links) == 0L) .bad_input("no reference names a cited work (each is a year alone or has no year)")
  link_code <- code_of(links$reference)
  self_code <- code_of(itself$reference)
  # The papers each work is matched to, by any of its spellings, in any paper.
  alias_code <- c(link_code, self_code)
  alias_node <- c(links$cited, itself$citing)
  once <- .bb_first_of(alias_code, alias_node) & !is.na(alias_code)
  alias <- data.frame(code = alias_code[once], node = alias_node[once])
  targets <- tabulate(alias$code, nbins = length(works))
  target <- rep(NA_integer_, length(works))
  one <- alias[targets[alias$code] == 1L, , drop = FALSE]
  target[one$code] <- one$node
  to <- target[pieces$code]
  # A spelling that states a DOI other than the paper's is another work, as in the matching: not an alias.
  piece_doi <- .ct_doi(parsed$doi)[match(pieces$reference, texts)]
  paper_doi <- .ct_doi(if ("DI" %in% names(data)) data$DI else rep(NA_character_, nrow(data)))
  differs <- !is.na(to) & .ct_doi_conflict(piece_doi, paper_doi[to])
  to[differs] <- NA_integer_
  # Coverage is read occurrence by occurrence: a spelling matched to a paper, or to the paper that holds it, is
  # that citation; another spelling with the same key is not covered by it (it may state another DOI).
  # Each pair of paper and reference as one number, keyed together so that the three sets can be matched.
  keyed <- .bb_pair_key(c(pieces$paper, itself$citing, links$citing), c(pieces$reference, itself$reference, links$reference))
  occurrence <- keyed[seq_len(nrow(pieces))]
  in_itself <- keyed[nrow(pieces) + seq_len(nrow(itself))]
  in_links <- keyed[nrow(pieces) + nrow(itself) + seq_len(nrow(links))]
  self <- (!is.na(to) & to == pieces$paper) | occurrence %in% in_itself
  aliased <- !self & !is.na(to)
  covered <- !self & is.na(to) & occurrence %in% in_links
  outside <- !self & !aliased & !covered
  explicit <- sum(.bb_first_of(links$citing, links$cited))
  citing <- c(links$citing, pieces$paper[aliased])
  cited <- c(links$cited, to[aliased])
  once <- .bb_first_of(citing, cited)
  paper_edges <- data.frame(citing = citing[once], cited = cited[once])
  paper <- pieces$paper[outside]
  code <- pieces$code[outside]
  once <- .bb_first_of(paper, code)
  work_edges <- data.frame(paper = paper[once], code = code[once])
  list(paper_edges = paper_edges, work_edges = work_edges, works = length(works),
       self = length(unique(occurrence[self])), aliased = nrow(paper_edges) - explicit)
}

# (n_i - n_j) / (n_i + n_j + n_k), NA where the denominator is 0.
.dr_ratio <- function(n_i, n_j, n_k) {
  total <- n_i + n_j + n_k
  ifelse(total > 0, (n_i - n_j) / pmax(total, 1), NA_real_)
}

# The columns citation_disruption() reads, refused under the names the user knows (`references`, `year`), before
# any matching starts.
.dr_check_data <- function(data, sep) {
  absent <- setdiff(c("CR", "PY"), names(data))
  if (length(absent) > 0L) {
    .bad_input(sprintf("`data` has no column %s", paste0("`", .bb_tidy_names(absent), "`", collapse = " or ")))
  }
  .bb_one_string(sep, "sep")
  year <- .bb_years(data$PY, .bb_tidy_names("PY"))
  references <- as.character(.bb_flat(data$CR))
  usable <- !is.na(year) & !is.na(references) & nzchar(trimws(gsub(sep, "", references, fixed = TRUE)))
  if (!any(usable)) .bad_input("no paper has both a `year` and `references`")
  invisible(data)
}

#' Estimate the disruption index of papers
#'
#' @description
#' Disruption is the degree to which later papers cite a paper without the
#' works it cites. `citation_disruption()` estimates the CD index with unit weights, \eqn{D}, for
#' each paper of a corpus, with two variants and a summary by year. Citing
#' papers are the papers of the corpus.
#'
#' @section Estimator:
#' For a focal paper of year \eqn{t}, the citing papers are the papers of the
#' corpus of years \eqn{t + 1} to \eqn{t + w}, with \eqn{w} the `window`. Of
#' these, \eqn{n_i}{n_i} cite the focal paper and none of its references,
#' \eqn{n_j}{n_j} cite the focal paper and at least one of its references, and
#' \eqn{n_k}{n_k} cite at least one of its references without the focal paper:
#' \deqn{D = \frac{n_i - n_j}{n_i + n_j + n_k}.}{D = (n_i - n_j) / (n_i + n_j +
#' n_k).}
#'
#' The column `disruption_nok` is the variant without \eqn{n_k}{n_k},
#' \eqn{(n_i - n_j) / (n_i + n_j)}{(n_i - n_j) / (n_i + n_j)}.
#'
#' The column `disruption_shared` requires at least \eqn{l} common references
#' (`shared`), in one of two variants (`shared_variant`):
#' * `"threshold"`: the threshold applies to all three counts. Papers that cite
#'   the focal paper and fewer than \eqn{l} of its references count in
#'   \eqn{n_i}{n_i}; papers that cite only references count in \eqn{n_k}{n_k}
#'   with at least \eqn{l} of them. This variant differs from the published
#'   DI5.
#' * `"crossdi"`: the published index. The
#'   threshold applies to \eqn{n_j}{n_j} only. Papers that cite the focal paper
#'   and 1 to \eqn{l - 1}{l - 1} of its references are excluded.
#'
#' Both variants equal \eqn{D} for `shared = 1`.
#'
#' @section Interpretation:
#' \eqn{D} ranges from -1 to 1. Positive values indicate displacement of the
#' cited works (disruption), negative values citation together with them
#' (consolidation). A large \eqn{n_k}{n_k} gives values near 0 for most papers;
#' `disruption_nok` is unaffected.
#'
#' Values based on few citing papers or references are unreliable. Recent
#' studies require at least 10 of each;
#' `min_citations` and `min_references` set these minima.
#'
#' @section Assumptions:
#' * The values are not comparable with indices computed from a whole citation
#'   database, because only citing papers of the corpus are counted.
#'
#' @section Citation links:
#' * A reference matched to one paper of the corpus by [reference_match()] is a
#'   citation of that paper. Other references are works outside the corpus,
#'   identified by `identity`.
#' * A reference with equally good matches to several papers counts as a work
#'   outside the corpus.
#' * An unmatched variant of a matched reference, with the same key, counts as
#'   a citation of the same paper, unless it states a different DOI or the key
#'   is matched to several papers. A paper cited only in unmatched variants
#'   counts as a work outside the corpus in these references.
#' * A reference of a paper to itself is a data error and is excluded.
#' * Errors in the separation of reference lists affect the links; see
#'   [reference_ranking()].
#'
#' @inheritParams reference_match
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with cited references (`CR`) and a year
#'   (`PY`). Authors (`AU`), titles (`TI`) and DOIs (`DI`) are used to match
#'   references to papers.
#' @param window Number of years after publication in which citing papers are
#'   counted; a positive integer. Default 5.
#' @param shared Minimum number of common references \eqn{l} for
#'   `disruption_shared`; a positive integer. Default 5.
#' @param min_citations Minimum number of papers in the window that cite the
#'   focal paper; a non-negative integer. Default 1. With 0, an uncited paper
#'   with cited references has an index of 0.
#' @param min_references Minimum number of distinct works cited by the focal
#'   paper; a positive integer. Default 1.
#' @param identity Identification of cited works outside the corpus: `"work"`
#'   (default), by first author, year and first page, or `"text"`, by the full
#'   reference; see [reference_extract()].
#' @param cores Number of parallel processes; a positive integer. Default 1. The
#'   result does not depend on `cores`.
#' @param shared_variant Variant of `disruption_shared`: `"threshold"` (default)
#'   or `"crossdi"`; see Estimator.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#' @param cited Table of [reference_read()] or [reference_extract()] with an
#'   `id`, for papers read without references; matched to `data` by `id`.
#'   Default `NULL`, the references in `data`.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the mean
#'   and median index by year, for years with a complete window.
#'
#'   `get_results(x, "disruption")`, one row per paper with a year:
#'   * `paper`, `year`: identifier and year;
#'   * `references`: number of distinct works cited;
#'   * `citations`: number of citing papers in the window,
#'     \eqn{n_i + n_j}{n_i + n_j};
#'   * `n_i`, `n_j`, `n_k`: counts defined above;
#'   * `disruption`, `disruption_nok`, `disruption_shared`: the index and its
#'     variants; `NA` below `min_citations` or `min_references`, or with a
#'     denominator of 0;
#'   * `window_complete`: whether all years of the window are in the corpus and
#'     contain papers with references.
#'
#'   `get_results(x, "years")`, one row per year with papers:
#'   * `year`, `papers`, `with_references`: year, number of papers and of
#'     papers with references;
#'   * `scored`: number of papers with a `disruption`;
#'   * `mean_disruption`, `median_disruption`, `mean_disruption_nok`: means and
#'     median; `NA` without values;
#'   * `percent_disruptive`, `percent_consolidating`: percentages of `scored`
#'     with an index above and below 0;
#'   * `window_complete`: whether the window is complete for the year.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no references or years
#'   in the data; no paper with both; an infinite or fractional year; no
#'   reference that identifies a work; missing or repeated identifiers.
#' * Message: numbers of papers with references, with an index and with a
#'   complete window; years without references; numbers of references with
#'   several matches, of references of a paper to itself, and of citations
#'   added from variants.
#'
#' @examples
#' # Paper F (2000) cites A. Two later papers cite F alone (n_i = 2), one
#' # cites F and A (n_j = 1), one cites A alone (n_k = 1): D = (2 - 1) / 4.
#' f_ref <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
#' a_ref <- "Smith A., Old work, J X, 1, pp. 1-9, (1990)"
#' papers <- data.frame(
#'   id = c("F", "P1", "P2", "P3", "P4"),
#'   authors = c("Focal A.", "One B.", "Two C.", "Three D.", "Four E."),
#'   title = c("A focal study", "One", "Two", "Three", "Four"),
#'   year = c(2000, 2001, 2002, 2003, 2004),
#'   references = c(a_ref, f_ref, f_ref, paste(f_ref, a_ref, sep = "; "), a_ref)
#' )
#' result <- citation_disruption(papers, shared = 1)
#' get_results(result, "disruption")
#' get_results(result, "years")
#' @seealso [paper_novelty()] for unusual combinations of cited sources;
#'   [reference_match()] and [reference_extract()] for the citation graph.
#' @export
citation_disruption <- function(data, window = 5, shared = 5, min_citations = 1, by = c("doi", "title"),
                             identity = c("work", "text"), id = NULL, sep = ";", span = NULL, cores = 1,
                             min_references = 1, shared_variant = c("threshold", "crossdi"), cited = NULL, verbose = FALSE) {
  progress <- .bb_progress("citation_disruption", verbose)
  # Every argument is checked before the data is read, each refusal classed.
  .bb_whole(window, "window")
  .bb_whole(shared, "shared")
  .bb_whole(min_citations, "min_citations", least = 0)
  .bb_whole(min_references, "min_references")
  .bb_whole(cores, "cores")
  finite <- c(window = window, shared = shared, min_citations = min_citations, min_references = min_references,
              cores = cores)
  if (!all(is.finite(finite))) {
    .bad_input(sprintf("`%s` must be a finite whole number", names(finite)[!is.finite(finite)][1L]))
  }
  by <- .ct_by(by)
  shared_variant <- .nv_one_of(shared_variant, c("threshold", "crossdi"), "shared_variant")
  if (identical(identity, c("work", "text"))) identity <- "work"
  identity <- .rf_identity(identity)
  data <- .bb_cited(.bb_check(data), cited, "citation_disruption", span)
  .dr_check_data(data, sep)
  ids <- .ct_ids(data, id, "disruption_index")
  year <- .bb_years(data$PY, .bb_tidy_names("PY"))
  progress$stage("the references matched to the papers")
  graph <- .dr_graph(data, by, identity, sep, ids, cores)
  links <- graph$paper_edges
  outside <- graph$work_edges
  n <- nrow(data)
  # Cited nodes: paper g of the data is node g; work w outside it, node n + w.
  works_of <- split(c(links$cited, n + outside$code), factor(c(links$citing, outside$paper), levels = seq_len(n)))
  citers_of_paper <- split(links$citing, factor(links$cited, levels = seq_len(n)))
  citers_of <- c(citers_of_paper, split(outside$paper, factor(outside$code, levels = seq_len(graph$works))))
  dated <- which(!is.na(year))
  with_references <- lengths(works_of[dated]) > 0L
  if (!any(with_references)) .bad_input("no paper with a `year` has a reference that names a work")
  # The counts of every dated paper, in parts of about equal size, one part per process; on one process, a
  # hundred parts, so that the part done can be said. The rows are stacked in the order of the papers either way.
  parts <- if (cores == 1) 100 else cores
  chunks <- split(dated, ceiling(seq_along(dated) / ceiling(length(dated) / parts)))
  counts <- do.call(rbind, .bb_parallel(chunks, \(rows) {
    t(vapply(rows, .dr_one, numeric(7), works_of = works_of, citers_of = citers_of,
             citers_of_paper = citers_of_paper, year = year, window = window, shared = shared))
  }, min(cores, length(chunks)), progress = progress, unit = "parts of the papers", name = "the indices"))
  # The window of a paper can be seen whole when it ends by the last year and holds no year without a paper
  # holding references: a year whose papers hold none, or a year with no paper in the data at all (such a year
  # hides its papers as citers, if it has any).
  blind <- setdiff(seq(min(year[dated]), max(year[dated])), unique(year[dated][with_references]))
  absent <- setdiff(blind, year[dated])
  last <- max(year[dated])
  seen <- vapply(year[dated], \(start) start + window <= last && !any(blind > start & blind <= start + window),
                 logical(1))
  references <- lengths(works_of[dated])
  scored <- references >= min_references & counts[, "citations"] >= min_citations
  keep <- \(value) ifelse(scored, value, NA_real_)
  # DIl: the citers of the focal paper sharing fewer than `shared` references go to n_i ("threshold"), or are
  # left out of every term, n_i and n_k as in D ("crossdi").
  shared_value <- if (identical(shared_variant, "threshold")) {
    .dr_ratio(counts[, "shared_i"], counts[, "shared_j"], counts[, "shared_k"])
  } else {
    .dr_ratio(counts[, "n_i"], counts[, "shared_j"], counts[, "n_k"])
  }
  table <- data.frame(paper = ids[dated], year = year[dated], references = references,
                      citations = counts[, "citations"], n_i = counts[, "n_i"], n_j = counts[, "n_j"],
                      n_k = counts[, "n_k"],
                      disruption = keep(.dr_ratio(counts[, "n_i"], counts[, "n_j"], counts[, "n_k"])),
                      disruption_nok = keep(.dr_ratio(counts[, "n_i"], counts[, "n_j"], 0)),
                      disruption_shared = keep(shared_value),
                      window_complete = seen, stringsAsFactors = FALSE)
  rownames(table) <- NULL
  if (graph$self > 0L) {
    message(sprintf("citation_disruption: %s references of a paper to itself are not counted as references",
                    format(graph$self, big.mark = ",")))
  }
  if (graph$aliased > 0L) {
    message(sprintf(paste0("citation_disruption: %s citations between papers come from a spelling the matching missed ",
                           "of a work matched to that paper elsewhere (same key, `identity = \"%s\"`)"),
                    format(graph$aliased, big.mark = ","), identity))
  }
  # A year whose papers hold no references hides its papers as citers: the papers of the years before it
  # have fewer citers in view. Said, not corrected.
  if (length(blind)) {
    message(sprintf(paste0("citation_disruption: no paper of %s holds references%s; papers of the years before have ",
                           "fewer citers in view and their windows are not complete"), .dr_runs(blind),
                    if (length(absent)) sprintf(" (%s: no paper in the data)", .dr_runs(absent)) else ""))
  }
  message(sprintf(paste0("citation_disruption: %s papers with a year, %s with references, %s with a disruption ",
                         "(at least %s references and %s citations in %s years); %s of them with a complete window ",
                         "(up to %s)"),
                  format(length(dated), big.mark = ","), format(sum(with_references), big.mark = ","),
                  format(sum(!is.na(table$disruption)), big.mark = ","), format(min_references),
                  format(min_citations), format(window), format(sum(!is.na(table$disruption) & seen), big.mark = ","),
                  format(last - window)))
  .bb_result(table, "disruption", "papers", sprintf("Disruption, %s-year window", format(window)),
             list(tables = list(years = .dr_years(table)))) |>
    .bb_done(progress)
}

# Years written as runs: 1967-1974, 1984-1989.
.dr_runs <- function(years) {
  breaks <- cumsum(c(TRUE, diff(years) != 1))
  paste(vapply(split(years, breaks), \(run) if (length(run) == 1L) format(run) else paste(range(run), collapse = "-"),
               character(1)), collapse = ", ")
}

# The disruption of each year: its papers, how many are scored, the mean and median and the shares.
.dr_years <- function(table) {
  rows <- split(seq_len(nrow(table)), table$year)
  do.call(rbind, lapply(names(rows), \(year) {
    one <- table[rows[[year]], , drop = FALSE]
    score <- one$disruption[!is.na(one$disruption)]
    nok <- one$disruption_nok[!is.na(one$disruption_nok)]
    scored <- length(score) > 0L
    data.frame(year = as.numeric(year), papers = nrow(one), with_references = sum(one$references > 0),
               scored = length(score),
               mean_disruption = if (scored) mean(score) else NA_real_,
               median_disruption = if (scored) stats::median(score) else NA_real_,
               percent_disruptive = if (scored) 100 * mean(score > 0) else NA_real_,
               percent_consolidating = if (scored) 100 * mean(score < 0) else NA_real_,
               mean_disruption_nok = if (length(nok)) mean(nok) else NA_real_,
               window_complete = all(one$window_complete), stringsAsFactors = FALSE)
  }))
}

# The mean and the median by year, for the years whose window is complete.
.bb_plot_disruption <- function(table, about) {
  years <- about$tables$years
  shown <- years[years$window_complete & years$scored > 0, , drop = FALSE]
  if (nrow(shown) == 0L) .bad_input("no year has a complete window and a scored paper to draw")
  # Consecutive years are joined; a gap breaks the lines.
  run <- cumsum(c(TRUE, diff(shown$year) != 1))
  long <- data.frame(year = rep(shown$year, 2L), value = c(shown$mean_disruption, shown$median_disruption),
                     measure = factor(rep(c("Mean", "Median"), each = nrow(shown)), levels = c("Mean", "Median")),
                     run = rep(run, 2L))
  long$line <- interaction(long$measure, long$run)
  ggplot2::ggplot(long, ggplot2::aes(.data$year, .data$value, colour = .data$measure, shape = .data$measure,
                                     linetype = .data$measure, group = .data$line)) +
    ggplot2::geom_hline(yintercept = 0, colour = "grey70") +
    ggplot2::geom_line(linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(size = 2) +
    ggplot2::scale_colour_manual(values = .bb_palette[c(5L, 1L)], name = NULL) +
    ggplot2::scale_shape_manual(values = c(16, 17), name = NULL) +
    ggplot2::scale_linetype_manual(values = c("solid", "dashed"), name = NULL) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::labs(x = "Year", y = "Disruption") +
    .bb_theme() +
    .bb_legend_top()
}
