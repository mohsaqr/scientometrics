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
  alias <- unique(data.frame(code = c(link_code, self_code), node = c(links$cited, itself$citing)))
  alias <- alias[!is.na(alias$code), , drop = FALSE]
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
  occurrence <- paste(pieces$paper, pieces$reference, sep = "\r")
  self <- (!is.na(to) & to == pieces$paper) | occurrence %in% paste(itself$citing, itself$reference, sep = "\r")
  aliased <- !self & !is.na(to)
  covered <- !self & is.na(to) & occurrence %in% paste(links$citing, links$reference, sep = "\r")
  outside <- !self & !aliased & !covered
  explicit <- unique(data.frame(citing = links$citing, cited = links$cited))
  added <- data.frame(citing = pieces$paper[aliased], cited = to[aliased])
  paper_edges <- unique(rbind(explicit, added))
  rownames(paper_edges) <- NULL
  work_edges <- unique(pieces[outside, c("paper", "code"), drop = FALSE])
  rownames(work_edges) <- NULL
  list(paper_edges = paper_edges, work_edges = work_edges, works = length(works),
       self = length(unique(occurrence[self])), aliased = nrow(paper_edges) - nrow(explicit))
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

#' Measure whether later papers cite a paper in place of the works it cites
#'
#' @description
#' `citation_disruption()` gives each paper of a corpus a disruption score from
#' -1 to 1. It asks whether the papers that later cite a paper cite it in
#' place of the works it cites (the paper disrupted them: near 1) or
#' together with them (it consolidated them: near -1). The citers, the paper
#' and its references are all read from the corpus, so the score is local
#' to the corpus. A table by year gives the mean and median score of each
#' year.
#'
#' @details
#' The score is the CD index of Funk and Owen-Smith (2017) with unit
#' weights, which Wu, Wang and Evans (2019) called D. For a focal paper of
#' year `t`, the citers are the papers of the corpus of years `t + 1` to
#' `t + window`. Of them, `n_i` cite the focal paper and none of its
#' references, `n_j` cite the focal paper and at least one of its
#' references, and `n_k` cite at least one of its references and not the
#' focal paper.
#'
#' * `disruption` = `(n_i - n_j) / (n_i + n_j + n_k)`, the CD index (DI1).
#' * `disruption_nok` = `(n_i - n_j) / (n_i + n_j)`: the variant without
#'   `n_k` (Wu & Yan, 2019; DI1nok in Bornmann et al., 2020). `n_k` is often
#'   so large that `disruption` is near 0 for most papers.
#' * `disruption_shared`: a threshold variant of D, where a citer counts as
#'   citing the focal paper's references only when it cites at least
#'   `shared` of them, in one of two readings (`shared_variant`):
#'   - `"threshold"` (default, kept for compatibility): a local, symmetric
#'     measure that applies the threshold to every term alike. A citer of the
#'     focal paper sharing fewer than `shared` references counts in `n_i`; a
#'     citer of the references only counts in `n_k` when it shares at least
#'     `shared` of them. It is not DI5 as published.
#'   - `"crossdi"`: DIl as the sources describe it (Bornmann et al., 2020,
#'     published text and Fig. 1 of the author version, consider the focal
#'     citers that meet the coupling threshold; Leibel & Bornmann, 2024,
#'     describe the weakly coupled ones as excluded):
#'     \eqn{(N_F - N_B^{(l)}) / (N_F + N_B^{(l)} + N_R)}, as the CrossDI
#'     data set writes DI5 (Xu et al., 2025, equation 3): `n_i` and `n_k` as
#'     in `disruption`, `n_j` only the citers sharing at least `shared`
#'     references; a citer of the focal paper sharing from 1 to
#'     `shared - 1` references is left out of every term.
#'
#'   With `shared = 1` both are `disruption`. On a paper F (2000) with citers
#'   I (cites F alone), J1 (F and A) and J2 (F, A and B), and K1 (A) and K2
#'   (A and B), `shared = 2` gives 0.25 under `"threshold"`,
#'   `(2 - 1) / (2 + 1 + 1)`, and 0 under `"crossdi"`, `(1 - 1) / (1 + 1 + 2)`.
#'
#' Each ratio is `NA` when its own denominator is 0: a paper with no citer
#' of either kind (`n_i + n_j + n_k = 0`) has no `disruption`, a paper with
#' no citer of its own (`n_i + n_j = 0`) no `disruption_nok`, even when
#' citers of its references (`n_k > 0`) give it a `disruption` of 0; and
#' `disruption_shared` is `NA` when none of its terms has a citer. All three
#' are `NA` for a paper under the `min_references` or `min_citations` floor
#' (below).
#'
#' The citation graph is that of Funk and Owen-Smith: a reference that
#' [reference_match()] matches to one paper of the data (`by`) is a
#' citation of that paper, whether the paper is the focal paper or one of
#' its references. A reference matching several papers equally well names
#' one of them, not all: it is read as a work outside the data. Any other
#' reference is a citation of a work outside the data, known by its key
#' ([reference_extract()], `identity`). A reference in another spelling of a
#' work that is matched to one paper (the same key) is a citation of that
#' paper too, so the graph does not depend on which spelling a paper wrote
#' first; a spelling that states a DOI other than the paper's stays a work
#' outside the data, even in a paper whose other spelling of that key is
#' matched; a key whose spellings are matched to several papers is a
#' citation of a paper only where the reference itself is matched. A paper
#' of the data cited only in spellings the matching misses is counted apart
#' from it. A citer of the same year as the focal paper is not counted: with
#' years alone, which came first cannot be told. Funk's `cdindex` does the
#' same when its times are years (it counts only citers stamped later than
#' the focal paper). Years must be whole numbers; an infinite or fractional
#' year is refused.
#'
#' Choices that change the values, stated rather than hidden:
#' * A paper without references has no `disruption` (`NA`), not 1: Holst
#'   et al. (2026) show that such papers produce most of the values of 1.
#'   Its `citations` are still counted.
#' * A paper's reference to itself (a data error: a reference that
#'   [reference_match()] matches to the paper that holds it, in any
#'   spelling, written by that paper alone or by others too) is not one of
#'   its references. Kept, it would make every citer of the paper cite one
#'   of its references, and the paper a consolidator.
#' * A paper cited by fewer than `min_citations` papers in the window, or
#'   holding fewer than `min_references` cited works, has no `disruption`:
#'   with no citer of the paper the formula gives 0 when its references have
#'   citers, which says nothing. Leibel and Bornmann (2024) report that
#'   studies now use at least 10 citations and 10 references.
#' * Only citers inside the corpus are seen. A corpus of a few journals sees
#'   only the citers published in them: citers in other journals are missing
#'   from all three counts, and the direction of the bias is not known.
#'   Whole-science values for the same papers (SciSciNet, OpenAlex) can be
#'   joined by DOI to measure it.
#' * A year between the first and the last of the data that has no paper
#'   holding references (Scopus has such gaps), or no paper at all, gives no
#'   citers: the papers of the years before it have fewer citers in view.
#'   Such years are named in a message, and the `years` table shows
#'   `with_references` for every year with papers. A year with no paper is
#'   read as a gap in the data, not as a year in which the field published
#'   nothing.
#' * `window_complete` is `FALSE` for a paper whose window runs past the
#'   last year of the corpus or holds such a year: fewer citers can be seen.
#'   The figure leaves such years out.
#'
#' @inheritParams reference_match
#' @param window How many years after a paper its citers are counted: one
#'   whole number, 1 or more. Default 5 (CD5, as Park et al., 2023). A
#'   longer window sees more citers and leaves fewer recent papers with a
#'   complete window.
#' @param shared The fewest references of the focal paper a citer must also
#'   cite to count as citing them, for `disruption_shared`: one whole
#'   number, 1 or more. Default 5 (DI5 with `shared_variant = "crossdi"`).
#'   It changes only `disruption_shared`.
#' @param min_citations The fewest papers citing a paper in the window for
#'   it to be given a disruption: one whole number, 0 or more. Default 1.
#' @param min_references The fewest distinct works a paper must cite for it
#'   to be given a disruption: one whole number, 1 or more. Default 1.
#' @param identity How a cited work outside the data is known: `"work"`
#'   (default), a key of its first author, year and first page, or
#'   `"text"`, the whole reference; see [reference_extract()].
#' @param cores How many processes read the references and count the papers:
#'   one whole number. Default 1. The result does not depend on it.
#' @param shared_variant Which DIl `disruption_shared` is: `"threshold"`
#'   (default), the threshold applied to every term, or `"crossdi"`, the
#'   CrossDI formula. See Details.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @param cited The references of the papers, for papers read without them:
#'   the table of [reference_read()] (or [reference_extract()]) read with
#'   `id`, matched to `data` by `id` (see [reference_read()]). The
#'   references of a paper without a year are not in the table. Default
#'   `NULL`: the references are in `data`.
#' @return A `scientometrics_result` with two tables, each read with
#'   [get_results()]:
#'
#'   * `get_results(x, "disruption")` (the main table): one row per paper
#'     with a year, in the order of the data. `paper` (its identifier, see
#'     `id`), `year`, `references` (the distinct works it cites, a reference
#'     to itself left out), `citations` (the papers of the corpus citing it
#'     in the window, `n_i + n_j`), `n_i` (citers of the paper that cite none
#'     of its references), `n_j` (citers of the paper that cite at least one
#'     of its references), `n_k` (papers of the window that cite at least one
#'     of its references and not the paper), `disruption`
#'     (`(n_i - n_j) / (n_i + n_j + n_k)`, from -1 to 1), `disruption_nok`
#'     (`(n_i - n_j) / (n_i + n_j)`, from -1 to 1), `disruption_shared` (DIl,
#'     see `shared_variant`) and `window_complete` (`TRUE` when every year of
#'     the window is in the data and holds papers with references). The three
#'     scores are `NA` under the floors `min_references` and `min_citations`
#'     and when their own denominator is 0.
#'   * `get_results(x, "years")`: one row per year with papers. `year`,
#'     `papers`, `with_references` (of them, papers holding references),
#'     `scored` (papers with a `disruption`), `mean_disruption` and
#'     `median_disruption` (of the scored papers), `percent_disruptive` and
#'     `percent_consolidating` (percent of the scored papers with
#'     `disruption` above 0 and below 0), `mean_disruption_nok` and
#'     `window_complete` (`TRUE` when every paper of the year has a complete
#'     window).
#'
#'   `plot(x)` draws the mean and the median by year, for the years whose
#'   window is complete.
#'
#'   Raises `scientometrics_bad_input` for a bad argument (`window`,
#'   `shared`, `min_citations`, `min_references`, `cores`, `by`, `identity`,
#'   `shared_variant`, `sep`, `span`); when the data has no `references` or
#'   `year` column; when a year is not a whole number (infinite or
#'   fractional); when no paper has both; when no reference names a cited
#'   work; or when the identifiers of the papers are missing or repeated.
#'
#' @section Known limits:
#' The graph inherits the limits of [reference_match()] and of the reading
#' of references ([reference_ranking()], "Known limits"): a reference matching
#' two papers with one title (`Smith J., Attention, J X, 1, (2001)` for two
#' papers titled `Attention`) is read as a work outside the data, so neither
#' paper is cited by it; a reference glued by the database to the one before
#' it is matched only by the title of the first; and an author-shaped title
#' alone before a reference (`Plan A.; Lee A., Work, J, 1, (2001)`) is joined
#' to it, which changes the key of that work.
#'
#' @references
#' Bornmann, L., Devarakonda, S., Tekles, A., & Chacko, G. (2020). Are
#' disruption index indicators convergently valid? The comparison of
#' several indicator variants with assessments by peers. *Quantitative
#' Science Studies*, 1(3), 1242-1259. \doi{10.1162/qss_a_00068}
#'
#' Funk, R. J., & Owen-Smith, J. (2017). A dynamic network measure of
#' technological change. *Management Science*, 63(3), 791-817.
#' \doi{10.1287/mnsc.2015.2366}
#'
#' Holst, V., Algaba, A., Tori, F., Wenmackers, S., & Ginis, V. (2026).
#' Dataset artefacts can partially drive the measured decline in
#' disruption. *Nature*, 656(8127), E7-E13. \doi{10.1038/s41586-026-10787-y}
#'
#' Leibel, C., & Bornmann, L. (2024). What do we know about the disruption
#' index in scientometrics? An overview of the literature. *Scientometrics*,
#' 129(1), 601-639. \doi{10.1007/s11192-023-04873-5}
#'
#' Park, M., Leahey, E., & Funk, R. J. (2023). Papers and patents are
#' becoming less disruptive over time. *Nature*, 613(7942), 138-144.
#' \doi{10.1038/s41586-022-05543-x}
#'
#' Wu, L., Wang, D., & Evans, J. A. (2019). Large teams develop and small
#' teams disrupt science and technology. *Nature*, 566(7744), 378-382.
#' \doi{10.1038/s41586-019-0941-9}
#'
#' Wu, Q., & Yan, Z. (2019). Solo citations, duet citations, and prelude
#' citations: New measures of the disruption of academic papers. *arXiv*.
#' \doi{10.48550/arXiv.1905.03461}
#'
#' Xu, S., Wang, C., An, X., & Liu, J. (2025). CrossDI: A comprehensive
#' dataset crossing three databases for calculating disruption index.
#' *Scientific Data*, 12, 1974. \doi{10.1038/s41597-025-06232-w}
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
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
citation_disruption <- function(data, window = 5, shared = 5, min_citations = 1, by = c("doi", "title"),
                             identity = c("work", "text"), id = NULL, sep = ";", span = NULL, cores = 1,
                             min_references = 1, shared_variant = c("threshold", "crossdi"), cited = NULL) {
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
  # The counts of every dated paper, in parts of about equal size, one part per process.
  chunks <- split(dated, ceiling(seq_along(dated) / ceiling(length(dated) / cores)))
  counts <- do.call(rbind, .bb_parallel(chunks, \(rows) {
    t(vapply(rows, .dr_one, numeric(7), works_of = works_of, citers_of = citers_of,
             citers_of_paper = citers_of_paper, year = year, window = window, shared = shared))
  }, min(cores, length(chunks))))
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
             list(tables = list(years = .dr_years(table))))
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
