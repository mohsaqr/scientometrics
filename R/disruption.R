# ---- disruption: do later papers cite a paper in place of its references? ----------

# The citers of one focal paper and of its references, counted by type. `works_of`: the codes of the works
# each paper cites; `citers_of_work`: the papers citing each work; `citers_of_paper`: the papers of the data
# matched as citing each paper. A citer is a paper of a later year, at most `window` years after.
.dr_one <- function(focal, works_of, citers_of_work, citers_of_paper, year, window, shared) {
  start <- year[focal]
  inside <- \(p) p[!is.na(year[p]) & year[p] > start & year[p] <= start + window]
  # Every paper that cites a reference of the focal paper, with how many of its references it shares.
  via_references <- inside(unlist(citers_of_work[works_of[[focal]]], use.names = FALSE))
  via_references <- via_references[via_references != focal]
  sharing <- rle(sort.int(via_references, method = "radix"))
  citing <- unique(inside(citers_of_paper[[focal]]))
  shares <- sharing$lengths[match(citing, sharing$values)]
  shares[is.na(shares)] <- 0L
  only_references <- !(sharing$values %in% citing)
  c(citations = length(citing), n_i = sum(shares == 0L), n_j = sum(shares >= 1L), n_k = sum(only_references),
    shared_i = sum(shares < shared), shared_j = sum(shares >= shared),
    shared_k = sum(only_references & sharing$lengths >= shared))
}

# (n_i - n_j) / (n_i + n_j + n_k), NA where the denominator is 0.
.dr_ratio <- function(n_i, n_j, n_k) {
  total <- n_i + n_j + n_k
  ifelse(total > 0, (n_i - n_j) / pmax(total, 1), NA_real_)
}

#' Disruption of the papers of a corpus
#'
#' @description
#' For each paper, whether the papers that later cite it cite it in place of
#' the works it cites (it disrupted them: `disruption` near 1) or together
#' with them (it consolidated them: near -1). This is the CD index of Funk
#' and Owen-Smith (2017) with unit weights, the D of Wu, Wang and Evans
#' (2019), counted inside the corpus.
#'
#' @details
#' For a focal paper of year `t`, the citers are the papers of the corpus of
#' years `t + 1` to `t + window`. Of them, `n_i` cite the focal paper and
#' none of its references, `n_j` cite the focal paper and at least one of
#' its references, and `n_k` cite at least one of its references and not
#' the focal paper.
#'
#' * `disruption` = `(n_i - n_j) / (n_i + n_j + n_k)`.
#' * `disruption_nok` = `(n_i - n_j) / (n_i + n_j)`: the variant without
#'   `n_k` (Bornmann et al. 2020), whose `n_k` is often so large that
#'   `disruption` is near 0 for most papers.
#' * `disruption_shared`: as `disruption`, with a citer counted as citing
#'   the references only when it cites at least `shared` of them (DI5 for
#'   `shared = 5`, Bornmann et al. 2020).
#'
#' Who cites the focal paper is found by [match_references()] (`by`); who
#' cites its references, by the key of each cited work
#' ([reference_table()], `identity`). Citers of the same year as the focal
#' paper are not counted, as in Funk's `cdindex`: with years alone, which
#' came first cannot be told.
#'
#' Choices that change the values, stated rather than hidden:
#' * A paper without references has no `disruption` (`NA`), not 1: Holst
#'   et al. (2026) show that such papers produce most of the values of 1.
#' * A paper cited by fewer than `min_citations` papers in the window has
#'   no `disruption`: with no citer the formula gives 0, which says nothing.
#'   Leibel and Bornmann (2024) advise at least 10 citations and 10
#'   references.
#' * Only citers inside the corpus are seen. Citers outside it (other
#'   fields, other years) are missing from all three counts, and the
#'   direction of the bias is not known; whole-science values for the same
#'   papers (SciSciNet, OpenAlex) can be joined by DOI to measure it.
#' * A year whose papers hold no references (Scopus has such gaps) gives
#'   no disruption, and its papers are not seen as citers, so the papers of
#'   the years before it have fewer citers in view; such years are named
#'   in a message, and `x$years` shows `with_references` for every year.
#' * `window_complete` is `FALSE` for a paper whose window runs past the
#'   last year of the corpus or holds a year whose papers have no
#'   references: fewer citers can be seen. The figure leaves such years out.
#'
#' @inheritParams match_references
#' @param window How many years after a paper its citers are counted.
#'   Default 5 (CD5, as Park et al. 2023).
#' @param shared The fewest references of the focal paper a citer must also
#'   cite to count as citing them, for `disruption_shared`. Default 5.
#' @param min_citations The fewest papers citing a paper in the window for
#'   it to be given a disruption. Default 1.
#' @param identity How a cited work is known: `"work"` (default) or
#'   `"text"`; see [reference_table()].
#' @param cores How many processes count the papers. Default 1.
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$disruption`: one row per paper with a year, in the order of the
#'   data: `paper` (its identifier), `year`, `references` (the distinct
#'   works it cites), `citations` (papers of the corpus citing it in the
#'   window), `n_i`, `n_j`, `n_k`, `disruption`, `disruption_nok`,
#'   `disruption_shared` and `window_complete`. `x$years`: one row per
#'   year: `year`, `papers`, `with_references` (papers holding references),
#'   `scored` (papers with a `disruption`),
#'   `mean_disruption`, `median_disruption`, `percent_disruptive` (above 0),
#'   `percent_consolidating` (below 0), `mean_disruption_nok` and
#'   `window_complete`. `plot(x)` draws the mean and median by year, for
#'   the years whose window is complete.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument, when the data has
#' no `CR` or `PY`, or when the identifiers of the papers are missing or
#' repeated.
#'
#' @references
#' Funk, R. J., & Owen-Smith, J. (2017). A dynamic network measure of
#' technological change. *Management Science*, 63(3), 791-817.
#' \doi{10.1287/mnsc.2015.2366}
#'
#' Wu, L., Wang, D., & Evans, J. A. (2019). Large teams develop and small
#' teams disrupt science and technology. *Nature*, 566(7744), 378-382.
#' \doi{10.1038/s41586-019-0941-9}
#'
#' Park, M., Leahey, E., & Funk, R. J. (2023). Papers and patents are
#' becoming less disruptive over time. *Nature*, 613(7942), 138-144.
#' \doi{10.1038/s41586-022-05543-x}
#'
#' Bornmann, L., Devarakonda, S., Tekles, A., & Chacko, G. (2020). Are
#' disruption index indicators convergently valid? The comparison of
#' several indicator variants with assessments by peers. *Quantitative
#' Science Studies*, 1(3), 1242-1259. \doi{10.1162/qss_a_00068}
#'
#' Leibel, C., & Bornmann, L. (2024). What do we know about the disruption
#' index in scientometrics? An overview of the literature. *Scientometrics*,
#' 129(1), 601-639. \doi{10.1007/s11192-023-04873-5}
#'
#' Holst, V., Algaba, A., Tori, F., Wenmackers, S., & Ginis, V. (2026).
#' Dataset artefacts can partially drive the measured decline in
#' disruption. *Nature*, 656(8127), E7-E13. \doi{10.1038/s41586-026-10787-y}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("Focal A.", "One B.", "Two C.", "Three D."),
#'   TI = c("A FOCAL STUDY", "ONE", "TWO", "THREE"),
#'   PY = c(2000, 2002, 2003, 2004),
#'   CR = c("Smith A., Old work, J X, 1, pp. 1-9, (1990)",
#'          "Focal A., A focal study, J F, 5, pp. 10-20, (2000)",
#'          "Focal A., A focal study, J F, 5, pp. 10-20, (2000); Smith A., Old work, J X, 1, pp. 1-9, (1990)",
#'          "Smith A., Old work, J X, 1, pp. 1-9, (1990)")
#' )
#' disruption_index(papers, shared = 1)
#' @seealso [match_references()], [reference_table()]
#' @export
disruption_index <- function(data, window = 5, shared = 5, min_citations = 1, by = c("doi", "title"),
                             identity = c("work", "text"), id = NULL, sep = ";", span = NULL, cores = 1) {
  .bb_whole(window, "window")
  .bb_whole(shared, "shared")
  if (!(is.numeric(min_citations) && length(min_citations) == 1L && !is.na(min_citations) && min_citations >= 0 &&
        min_citations == round(min_citations))) {
    .bad_input("`min_citations` must be one whole number, 0 or more")
  }
  .bb_whole(cores, "cores")
  by <- .ct_by(by)
  identity <- .rf_identity(identity[[1L]])
  data <- .bb_span(.bb_check(data), span)
  .bb_needs(data, c("CR", "PY"))
  ids <- .ct_ids(data, id, "disruption_index")
  year <- .bb_number(data$PY)
  # Who cites whom inside the corpus (rows of the data), each pair once.
  links <- .ct_match(data, by, sep, TRUE, ids, "disruption_index")$links
  links <- unique(data.frame(citing = links$citing, cited = links$cited))
  citers_of_paper <- split(links$citing, factor(links$cited, levels = seq_len(nrow(data))))
  # The works each paper cites, and the papers citing each work.
  long <- .rf_named(.rf_long(data, identity, sep, "disruption_index", cores))
  code <- match(long$work, unique(long$work))
  works_of <- split(code, factor(long$paper, levels = seq_len(nrow(data))))
  citers_of_work <- split(long$paper, code)
  dated <- which(!is.na(year))
  focal <- dated[lengths(works_of[dated]) > 0L]
  chunks <- split(focal, ceiling(seq_along(focal) / max(1L, ceiling(length(focal) / cores))))
  counted <- do.call(rbind, .bb_parallel(chunks, \(rows) {
    t(vapply(rows, .dr_one, numeric(7), works_of = works_of, citers_of_work = citers_of_work,
             citers_of_paper = citers_of_paper, year = year, window = window, shared = shared))
  }, min(cores, length(chunks))))
  counts <- matrix(NA_real_, length(dated), 7L, dimnames = list(NULL, colnames(counted)))
  counts[match(focal, dated), ] <- counted
  # The window of a paper can be seen whole when it ends by the last year and holds no year whose papers have
  # no references (such a year hides its papers as citers).
  blind <- setdiff(unique(year[dated]), unique(year[focal]))
  seen <- vapply(year[dated], \(start) start + window <= max(year[dated]) && !any(blind > start & blind <= start + window),
                 logical(1))
  scored <- !is.na(counts[, "citations"]) & counts[, "citations"] >= max(min_citations, 0)
  keep <- \(value) ifelse(scored, value, NA_real_)
  table <- data.frame(paper = ids[dated], year = year[dated], references = lengths(works_of[dated]),
                      citations = counts[, "citations"], n_i = counts[, "n_i"], n_j = counts[, "n_j"],
                      n_k = counts[, "n_k"],
                      disruption = keep(.dr_ratio(counts[, "n_i"], counts[, "n_j"], counts[, "n_k"])),
                      disruption_nok = keep(.dr_ratio(counts[, "n_i"], counts[, "n_j"], 0)),
                      disruption_shared = keep(.dr_ratio(counts[, "shared_i"], counts[, "shared_j"], counts[, "shared_k"])),
                      window_complete = seen, stringsAsFactors = FALSE)
  rownames(table) <- NULL
  years <- .dr_years(table)
  # A year whose papers hold no references hides its papers as citers: the papers of the years before it
  # have fewer citers in view. Said, not corrected.
  if (length(blind)) {
    blind <- sort(blind)
    message(sprintf(paste0("disruption_index: no paper of %s holds references; those papers have no disruption and ",
                           "are not seen as citers, so the papers of the %s years before have fewer citers in view"),
                    .dr_runs(blind), format(window)))
  }
  message(sprintf(paste0("disruption_index: %s papers with a year; %s with references; %s cited by %s papers or more ",
                         "of the corpus in the %s years after (the others have no disruption); %s local citations; ",
                         "the window is complete for papers to %s"),
                  format(length(dated), big.mark = ","), format(length(focal), big.mark = ","),
                  format(sum(scored), big.mark = ","), format(min_citations), format(window),
                  format(nrow(links), big.mark = ","), format(max(year[dated]) - window)))
  .bb_result(table, "disruption", "papers", sprintf("Disruption, %s-year window", format(window)),
             list(tables = list(years = years)))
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
    data.frame(year = as.numeric(year), papers = nrow(one), with_references = sum(one$references > 0),
               scored = length(score),
               mean_disruption = if (length(score)) mean(score) else NA_real_,
               median_disruption = if (length(score)) stats::median(score) else NA_real_,
               percent_disruptive = if (length(score)) 100 * mean(score > 0) else NA_real_,
               percent_consolidating = if (length(score)) 100 * mean(score < 0) else NA_real_,
               mean_disruption_nok = if (any(!is.na(one$disruption_nok))) mean(one$disruption_nok, na.rm = TRUE) else NA_real_,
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
