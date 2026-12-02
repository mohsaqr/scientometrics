# The naming convention of the package (2 December 2026), in one place.
#   subject()        the analyses of a subject: authors(), authorship(), keywords() ...
#   subject_word()   one operation: author_clean(), keyword_trends(), figure_bands(), result_get().
# The second word is a verb when the function changes or loads data, a noun naming the result when it
# analyses. This file is collated last: it builds the functions that exist once per subject, gives every
# analysis its `plot` argument, and keeps the earlier names for one version.

# ---- forwarding ----------------------------------------------------------------------------

# The call of a wrapper passed on to `engine`, in the frame of the caller: an argument the caller left out
# stays left out, so the engine sees what the user wrote and nothing more.
.forward <- function(call, engine, frame, ...) {
  call[[1L]] <- as.name("engine_")
  set <- list(...)
  call[names(set)] <- set
  eval(call, list2env(list(engine_ = engine), parent = frame))
}

# The engine of a shared analysis for one subject: the same arguments without the field, which the name
# of the function now carries.
.for_subject <- function(engine, what, with_plus = FALSE, defaults = list()) {
  wrapper <- function() {
    frame <- parent.frame()
    call <- match.call()
    field <- what
    if (with_plus) {
      indexed <- get("plus")
      if (!(isTRUE(indexed) || isFALSE(indexed))) .bad_input("`plus` must be TRUE or FALSE")
      if (indexed) field <- "keywords_plus"
      call$plus <- NULL
    }
    .forward(call, engine, frame, what = field)
  }
  shown <- formals(engine)
  shown$what <- NULL
  shown[names(defaults)] <- defaults
  formals(wrapper) <- if (with_plus) c(shown, alist(plus = FALSE)) else shown
  wrapper
}

# ---- descriptives: the entries of a field, with their frequencies -----------------------------

# One row per entry: what describe() gave (papers, years, citations, h-index) with the shares and the
# counting of frequencies() beside it. Without a field: the description of the corpus.
.descriptives <- function(data, what = NULL, n = 20, column = NULL, sep = ";",
                          current_year = as.numeric(format(Sys.Date(), "%Y")), references = TRUE, span = NULL,
                          every = NULL, remove = NULL,
                          counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
                                       "geometric", "position_weighted"),
                          first_last_weight = 2, position_weights = c(1, 0.8, 0.6, 0.4)) {
  frame <- parent.frame()
  call <- match.call()
  described <- .forward(call[!(names(call) %in% c("counting", "first_last_weight", "position_weights"))],
                        .describe, frame)
  if (is.null(what) || inherits(data, "scientometrics_analysis")) return(described)
  counted <- .forward(call[!(names(call) %in% c("current_year", "references"))], .frequencies, frame, n = Inf)
  counts <- as.data.frame(counted)
  key <- \(table) paste(if ("period" %in% names(table)) table$period else "", table$name, sep = "\r")
  .bb_with_main(described, \(main) {
    further <- setdiff(names(counts), names(main))
    main[further] <- counts[match(key(main), key(counts)), further, drop = FALSE]
    main
  })
}

#' @rdname keyword_descriptives
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @param counting How the papers of an author are counted in the column `papers_fractional`:
#'   `"corresponding"`, `"fractional"`, `"harmonic"`, `"arithmetic"`, `"first_last"`,
#'   `"geometric"` or `"position_weighted"`. Used for authors and countries.
#' @param first_last_weight The weight of the first and the last author with
#'   `counting = "first_last"`. Default 2.
#' @param position_weights The weights of the places on the byline with
#'   `counting = "position_weighted"`.
#' @export
keyword_descriptives <- .for_subject(.descriptives, "keywords", with_plus = TRUE)

#' @rdname keyword_descriptives
#' @export
author_descriptives <- .for_subject(.descriptives, "authors")

#' @rdname keyword_descriptives
#' @export
source_descriptives <- .for_subject(.descriptives, "sources")

#' @rdname keyword_descriptives
#' @export
country_descriptives <- .for_subject(.descriptives, "countries")

#' @rdname keyword_descriptives
#' @export
institution_descriptives <- .for_subject(.descriptives, "institutions")

#' @rdname keyword_descriptives
#' @export
type_descriptives <- .for_subject(.descriptives, "document_types")

#' @rdname keyword_trends
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
keyword_trends <- .for_subject(.trends, "keywords", with_plus = TRUE)

#' @rdname keyword_trends
#' @export
author_trends <- .for_subject(.trends, "authors")

#' @rdname keyword_trends
#' @export
source_trends <- .for_subject(.trends, "sources")

#' @rdname keyword_trends
#' @export
country_trends <- .for_subject(.trends, "countries")

#' @rdname keyword_trends
#' @export
institution_trends <- .for_subject(.trends, "institutions")

#' @rdname keyword_trends
#' @export
type_trends <- .for_subject(.trends, "document_types")

#' @rdname keyword_distribution
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
keyword_distribution <- .for_subject(.distribution, "keywords", with_plus = TRUE)

#' @rdname keyword_distribution
#' @export
author_distribution <- .for_subject(.distribution, "authors")

#' @rdname keyword_distribution
#' @export
source_distribution <- .for_subject(.distribution, "sources")

#' @rdname keyword_distribution
#' @export
country_distribution <- .for_subject(.distribution, "countries")

#' @rdname keyword_distribution
#' @export
institution_distribution <- .for_subject(.distribution, "institutions")

#' @rdname keyword_distribution
#' @export
type_distribution <- .for_subject(.distribution, "document_types")

#' @rdname keyword_concentration
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
keyword_concentration <- .for_subject(.concentration, "keywords", with_plus = TRUE)

#' @rdname keyword_concentration
#' @export
author_concentration <- .for_subject(.concentration, "authors")

#' @rdname keyword_concentration
#' @export
source_concentration <- .for_subject(.concentration, "sources")

#' @rdname keyword_concentration
#' @export
country_concentration <- .for_subject(.concentration, "countries")

#' @rdname keyword_concentration
#' @export
institution_concentration <- .for_subject(.concentration, "institutions")

#' @rdname keyword_concentration
#' @export
type_concentration <- .for_subject(.concentration, "document_types")

#' @rdname keyword_thresholds
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
keyword_thresholds <- .for_subject(.thresholds, "keywords", with_plus = TRUE)

#' @rdname keyword_thresholds
#' @export
author_thresholds <- .for_subject(.thresholds, "authors")

#' @rdname keyword_thresholds
#' @export
source_thresholds <- .for_subject(.thresholds, "sources")

#' @rdname keyword_thresholds
#' @export
country_thresholds <- .for_subject(.thresholds, "countries")

#' @rdname keyword_thresholds
#' @export
institution_thresholds <- .for_subject(.thresholds, "institutions")

#' @rdname keyword_thresholds
#' @export
type_thresholds <- .for_subject(.thresholds, "document_types")

#' @rdname keyword_combinations
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
keyword_combinations <- .for_subject(.combinations, "keywords", with_plus = TRUE)

#' @rdname keyword_combinations
#' @export
author_combinations <- .for_subject(.combinations, "authors")

#' @rdname keyword_combinations
#' @export
country_combinations <- .for_subject(.combinations, "countries")

#' @rdname keyword_combinations
#' @export
institution_combinations <- .for_subject(.combinations, "institutions")

#' @rdname keyword_cooccurrence
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
keyword_cooccurrence <- .for_subject(.cooccurrence, "keywords", with_plus = TRUE)

#' @rdname keyword_cooccurrence
#' @export
author_cooccurrence <- .for_subject(.cooccurrence, "authors")

#' @rdname keyword_cooccurrence
#' @export
source_cooccurrence <- .for_subject(.cooccurrence, "sources")

#' @rdname keyword_cooccurrence
#' @export
country_cooccurrence <- .for_subject(.cooccurrence, "countries", defaults = list(by = "keywords"))

#' @rdname keyword_cooccurrence
#' @export
institution_cooccurrence <- .for_subject(.cooccurrence, "institutions")

#' @rdname keyword_cooccurrence
#' @export
type_cooccurrence <- .for_subject(.cooccurrence, "document_types")

#' @rdname keyword_timing
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
keyword_timing <- .for_subject(.trend_topics, "keywords", with_plus = TRUE)

#' @rdname keyword_timing
#' @export
author_timing <- .for_subject(.trend_topics, "authors")

#' @rdname keyword_timing
#' @export
source_timing <- .for_subject(.trend_topics, "sources")

#' @rdname keyword_timing
#' @export
country_timing <- .for_subject(.trend_topics, "countries")

#' @rdname keyword_timing
#' @export
institution_timing <- .for_subject(.trend_topics, "institutions")

#' @rdname keyword_timing
#' @export
type_timing <- .for_subject(.trend_topics, "document_types")
#' @rdname keyword_descriptives
#' @export
field_descriptives <- function(data, column = NULL, sep = ";", current_year = as.numeric(format(Sys.Date(), "%Y")),
                               references = TRUE, span = NULL, every = NULL, remove = NULL) {
  frame <- parent.frame()
  .forward(match.call(), .describe, frame)
}

#' @rdname keyword_trends
#' @export
field_production <- .for_subject(.trends, "documents")

#' @rdname keyword_distribution
#' @export
citation_distribution <- .for_subject(.distribution, "citations")

#' @rdname author_hindex
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @export
author_hindex <- .for_subject(.hindex, "authors")

#' @rdname author_hindex
#' @export
source_hindex <- .for_subject(.hindex, "sources")

# ---- figures ---------------------------------------------------------------------------------

# The kinds of figure a result can be drawn as, the default first.
.figures_of <- function(x) {
  about <- attr(x, "describe")
  kind <- about$kind %||% ""
  if (kind %in% c("top", "countries", "entries")) {
    return(c("bar", "treemap", "marimekko", "waffle", if ("period" %in% names(as.data.frame(x))) "alluvial"))
  }
  if (kind == "trend" && !identical(about$what, "documents")) {
    return(c("lines", "bands", "highlight", "panels", "bubble", "index", "distribution", "citations"))
  }
  if (kind == "cooccurrence") return(c("matrix", "heatmap", "stacked", "contrast", "rose", "marimekko"))
  character()
}

# `plot = TRUE` or a kind of figure: the figure is drawn once, here, and the result goes back as it is.
.drawn <- function(result, plot) {
  if (isFALSE(plot)) return(result)
  if (!(isTRUE(plot) || (is.character(plot) && length(plot) == 1L && !is.na(plot)))) {
    .bad_input("`plot` must be TRUE, FALSE or the kind of a figure, such as \"bar\"")
  }
  figure <- if (isTRUE(plot)) {
    graphics::plot(result)
  } else {
    draw <- get0(paste0("figure_", plot), envir = environment(.drawn), mode = "function")
    kinds <- if (inherits(result, "scientometrics_result")) .figures_of(result) else character()
    if (is.null(draw) || (length(kinds) > 0L && !(plot %in% kinds))) {
      .bad_input(sprintf("there is no figure \"%s\" for this result%s", plot,
                         if (length(kinds) > 0L) sprintf("; there are %s", paste(dQuote(kinds, FALSE), collapse = ", ")) else ""))
    }
    draw(result)
  }
  if (inherits(figure, c("ggplot", "scientometrics_figures"))) print(figure)
  result
}

# A function with a further argument `plot`; every other argument goes to the function as the user wrote it.
.with_plot <- function(inner) {
  outer <- function() {
    frame <- parent.frame()
    call <- match.call()
    call$plot <- NULL
    .drawn(.forward(call, inner, frame), plot)
  }
  formals(outer) <- c(formals(inner), alist(plot = FALSE))
  outer
}

#' Draw a result as one kind of figure
#'
#' @description
#' Each `figure_` function draws a result in one form. `plot(x)`, or
#' `plot = TRUE` in the call that made the result, draws its default figure;
#' these functions choose another. Printing a result names the figures that
#' apply to it.
#'
#' For a result of entries by year (`keyword_trends()` and the like):
#' `figure_lines()`, `figure_highlight()` (each entry over the others in
#' grey), `figure_panels()` (a panel per entry), `figure_bubble()`,
#' `figure_index()` (each entry against its first year),
#' `figure_distribution()` (the shares of each year), `figure_citations()`
#' (with the citations per paper) and [figure_bands()].
#'
#' For a result of two fields crossed (`keyword_cooccurrence()` and the
#' like): `figure_matrix()`, `figure_heatmap()`, `figure_stacked()`,
#' `figure_contrast()`, `figure_rose()` and [figure_marimekko()].
#'
#' For a ranking of entries see [figure_bar()].
#'
#' @param x A result of the package that the figure applies to.
#' @param ... Further arguments of [plot()], such as `measure` or `case`.
#'
#' @return A `ggplot`.
#'
#'   Raises `scientometrics_bad_input` when `x` is not a result of the
#'   package or the figure does not apply to it.
#'
#' @examples
#' papers <- data.frame(
#'   PY = rep(2018:2022, each = 4),
#'   DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
#'          "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
#'          "AI", "AI", "AI", "AI; LMS")
#' )
#' topics <- keyword_trends(papers, n = 3)
#' figure_lines(topics)
#' figure_panels(topics)
#' @seealso [figure_bar()], [figure_bands()], [figure_save()]
#' @export
figure_lines <- function(x, ...) .bb_plot_kind(x, "lines", ...)

#' @rdname figure_lines
#' @export
figure_highlight <- function(x, ...) .bb_plot_kind(x, "highlight", ...)

#' @rdname figure_lines
#' @export
figure_panels <- function(x, ...) .bb_plot_kind(x, "panels", ...)

#' @rdname figure_lines
#' @export
figure_bubble <- function(x, ...) .bb_plot_kind(x, "bubble", ...)

#' @rdname figure_lines
#' @export
figure_index <- function(x, ...) .bb_plot_kind(x, "index", ...)

#' @rdname figure_lines
#' @export
figure_distribution <- function(x, ...) .bb_plot_kind(x, "distribution", ...)

#' @rdname figure_lines
#' @export
figure_citations <- function(x, ...) .bb_plot_kind(x, "citations", ...)

#' @rdname figure_lines
#' @export
figure_matrix <- function(x, ...) .bb_plot_kind(x, "matrix", ...)

#' @rdname figure_lines
#' @export
figure_heatmap <- function(x, ...) .bb_plot_kind(x, "heatmap", ...)

#' @rdname figure_lines
#' @export
figure_stacked <- function(x, ...) .bb_plot_kind(x, "stacked", ...)

#' @rdname figure_lines
#' @export
figure_contrast <- function(x, ...) .bb_plot_kind(x, "contrast", ...)

#' @rdname figure_lines
#' @export
figure_rose <- function(x, ...) .bb_plot_kind(x, "rose", ...)

# ---- subjects ----------------------------------------------------------------------------------

# The analyses of each subject: the second word of the function that runs each. `core` is what the
# subject gives when nothing is asked; `more` is added by analysis = "all".
.subjects <- list(
  authors = list(prefix = "author", core = c("descriptives", "trends", "production", "hindex"),
                 more = c("positions", "dominance", "distribution", "concentration", "thresholds", "combinations",
                          "timing")),
  authorship = list(prefix = "authorship", core = c("trends", "collaboration", "turnover"),
                    more = c("lotka", "survival", "joiners", "order")),
  keywords = list(prefix = "keyword", core = c("descriptives", "trends"),
                  more = c("distribution", "concentration", "thresholds", "combinations", "timing")),
  vocabulary = list(prefix = "vocabulary", core = "trends", more = character()),
  themes = list(prefix = "theme", core = "map", more = c("structure", "evolution"),
                needs = c(evolution = "years")),
  references = list(prefix = "reference", core = c("ranking", "age", "years"),
                    more = c("bursts", "concentration", "survival", "trajectories", "turnover", "periods")),
  citations = list(prefix = "citation", core = c("ranking", "distribution"),
                   more = c("percentiles", "normalised", "disruption", "local", "historiograph")),
  sources = list(prefix = "source", core = c("descriptives", "trends", "bradford"),
                 more = c("hindex", "distribution", "concentration", "thresholds", "timing")),
  countries = list(prefix = "country", core = c("descriptives", "trends", "collaboration"),
                   more = c("distribution", "concentration", "thresholds", "combinations", "timing")),
  institutions = list(prefix = "institution", core = c("descriptives", "trends"),
                      more = c("distribution", "concentration", "thresholds", "combinations", "timing")),
  field = list(prefix = "field", core = c("descriptives", "production", "growth", "trends"), more = "lifecycle"))

.subject <- function(subject, data, analysis, plot, ...) {
  entry <- .subjects[[subject]]
  every <- c(entry$core, entry$more)
  if (!(is.character(analysis) && length(analysis) >= 1L && !anyNA(analysis))) {
    .bad_input("`analysis` must be \"core\", \"all\" or the names of analyses")
  }
  chosen <- if (identical(analysis, "core")) entry$core else if (identical(analysis, "all")) every else analysis
  if (!all(chosen %in% every)) {
    .bad_input(sprintf("%s() has no analysis %s; there are %s", subject,
                       paste(dQuote(setdiff(chosen, every), FALSE), collapse = ", "),
                       paste(dQuote(every, FALSE), collapse = ", ")))
  }
  run <- \(name) get(paste0(entry$prefix, "_", name), envir = environment(.subject), mode = "function")
  # One analysis asked for by name is the call of its own function, with its own arguments.
  if (length(chosen) == 1L && !(analysis[1L] %in% c("core", "all"))) return(run(chosen)(data, ..., plot = plot))
  if (...length() > 0L) .bad_input("further arguments belong to one analysis: name it in `analysis`")
  # An analysis the data cannot support is left out and named with its reason; any other error stops.
  # One that needs an argument of its own cannot be run here: it is named with the argument it needs.
  made <- lapply(chosen, \(name) {
    if (name %in% names(entry$needs)) {
      return(simpleCondition(sprintf("needs `%s`: call %s_%s()", entry$needs[[name]], entry$prefix, name)))
    }
    tryCatch(run(name)(data), scientometrics_bad_input = \(refusal) refusal)
  })
  names(made) <- chosen
  refused <- vapply(made, inherits, logical(1), what = "condition")
  skipped <- data.frame(analysis = chosen[refused],
                        reason = vapply(made[refused], conditionMessage, character(1), USE.NAMES = FALSE),
                        stringsAsFactors = FALSE)
  if (all(refused)) .bad_input(sprintf("no analysis of %s() could be run: %s", subject, skipped$reason[1L]))
  results <- structure(made[!refused], class = "scientometrics_bundle", subject = subject, skipped = skipped)
  if (!isFALSE(plot)) lapply(unclass(results)[vapply(unclass(results), .has_figure, logical(1))], .drawn, plot = plot)
  results
}

.has_figure <- function(result) {
  inherits(result, "scientometrics_result") &&
    !inherits(try(graphics::plot(result), silent = TRUE), "try-error")
}

#' Run the analyses of a subject in one call
#'
#' @description
#' The name of a subject alone runs its analyses: `authors()` describes the
#' individual authors, `authorship()` the way the field authors its papers,
#' `keywords()` the individual keywords, `vocabulary()` the keywords as a
#' whole, and so on for `themes()`, `references()`, `citations()`,
#' `sources()`, `countries()`, `institutions()` and the `field()` itself.
#'
#' Every analysis is also a function of its own, named by the subject and
#' the analysis: `authorship(data, analysis = "survival")` is
#' `authorship_survival(data)`. The function of its own takes the arguments
#' of that analysis; the subject runs each analysis as it is by default.
#'
#' | Subject | Core analyses | Added by `"all"` |
#' |---|---|---|
#' | `authors()` | descriptives, trends, production, hindex | positions, dominance, distribution, concentration, thresholds, combinations, timing |
#' | `authorship()` | trends, collaboration, turnover | lotka, survival, joiners, order |
#' | `keywords()` | descriptives, trends | distribution, concentration, thresholds, combinations, timing |
#' | `vocabulary()` | trends | |
#' | `themes()` | map | structure, evolution |
#' | `references()` | ranking, age, years | bursts, concentration, survival, trajectories, turnover, periods |
#' | `citations()` | ranking, distribution | percentiles, normalised, disruption, local, historiograph |
#' | `sources()` | descriptives, trends, bradford | hindex, distribution, concentration, thresholds, timing |
#' | `countries()` | descriptives, trends, collaboration | distribution, concentration, thresholds, combinations, timing |
#' | `institutions()` | descriptives, trends | distribution, concentration, thresholds, combinations, timing |
#' | `field()` | descriptives, production, growth, trends | lifecycle |
#'
#' @param data A bibliography, one row per paper.
#' @param analysis Which analyses to run: `"core"` (the default), `"all"`, or
#'   the names of analyses of the subject, as in the table above.
#' @param plot Whether to draw as well: `FALSE` (the default), `TRUE` for
#'   the default figure of each analysis that has one, or the kind of a
#'   figure when one analysis is named.
#' @param ... With one analysis named: the arguments of that analysis.
#'
#' @return With one analysis named: the result of its function. Otherwise a
#'   `scientometrics_bundle`, a list of results named by their analysis.
#'   `result_get(x, analysis = "trends")` takes the main table of one; with
#'   `table`, another of its tables. An analysis the data cannot support
#'   (no references, no gender, too few years) is left out; printing the
#'   bundle names it with the reason.
#'
#'   Raises `scientometrics_bad_input` when `analysis` names no analysis of
#'   the subject, when further arguments are given without one analysis
#'   named, or when no analysis could be run.
#'
#' @examples
#' papers <- data.frame(
#'   PY = rep(2018:2022, each = 4),
#'   AU = rep(c("KIM J; LEE A", "LEE A", "CHO M; KIM J", "PARK S"), 5),
#'   DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
#'          "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
#'          "AI", "AI", "AI", "AI; LMS")
#' )
#' topics <- keywords(papers)
#' topics
#' result_get(topics, analysis = "descriptives")
#' keywords(papers, analysis = "trends", n = 3)
#' @seealso [result_get()] for the tables; [figure_lines()] and
#'   [figure_bar()] for the figures.
#' @export
authors <- function(data, analysis = "core", plot = FALSE, ...) .subject("authors", data, analysis, plot, ...)

#' @rdname authors
#' @export
authorship <- function(data, analysis = "core", plot = FALSE, ...) .subject("authorship", data, analysis, plot, ...)

#' @rdname authors
#' @export
keywords <- function(data, analysis = "core", plot = FALSE, ...) .subject("keywords", data, analysis, plot, ...)

#' @rdname authors
#' @export
vocabulary <- function(data, analysis = "core", plot = FALSE, ...) .subject("vocabulary", data, analysis, plot, ...)

#' @rdname authors
#' @export
themes <- function(data, analysis = "core", plot = FALSE, ...) .subject("themes", data, analysis, plot, ...)

#' @rdname authors
#' @export
references <- function(data, analysis = "core", plot = FALSE, ...) .subject("references", data, analysis, plot, ...)

#' @rdname authors
#' @export
citations <- function(data, analysis = "core", plot = FALSE, ...) .subject("citations", data, analysis, plot, ...)

#' @rdname authors
#' @export
sources <- function(data, analysis = "core", plot = FALSE, ...) .subject("sources", data, analysis, plot, ...)

#' @rdname authors
#' @export
countries <- function(data, analysis = "core", plot = FALSE, ...) .subject("countries", data, analysis, plot, ...)

#' @rdname authors
#' @export
institutions <- function(data, analysis = "core", plot = FALSE, ...) .subject("institutions", data, analysis, plot, ...)

#' @rdname authors
#' @export
field <- function(data, analysis = "core", plot = FALSE, ...) .subject("field", data, analysis, plot, ...)

#' @rdname authors
#' @param x A `scientometrics_bundle`.
#' @export
print.scientometrics_bundle <- function(x, ...) {
  subject <- attr(x, "subject")
  skipped <- attr(x, "skipped")
  cat(sprintf("%s(): %d analys%s\n", subject, length(x), if (length(x) == 1L) "is" else "es"))
  rows <- vapply(unclass(x), \(one) {
    table <- if (inherits(one, "scientometrics_result")) as.data.frame(one) else one
    if (is.data.frame(table)) sprintf("%s rows", format(nrow(table), big.mark = ",")) else class(one)[1L]
  }, character(1))
  cat(sprintf("  %-14s %s\n", names(x), rows), sep = "")
  if (nrow(skipped) > 0L) {
    cat("Left out:\n")
    cat(sprintf("  %-14s %s\n", skipped$analysis, skipped$reason), sep = "")
  }
  cat(sprintf("Take a table with result_get(x, analysis = \"%s\")\n", names(x)[1L]))
  invisible(x)
}

# ---- every analysis takes `plot` -------------------------------------------------------------

.analyses <- unique(c(
  unlist(lapply(.subjects, \(entry) paste0(entry$prefix, "_", c(entry$core, entry$more))), use.names = FALSE),
  "type_descriptives", "type_trends", "type_distribution", "type_concentration", "type_thresholds", "type_timing",
  "keyword_cooccurrence", "author_cooccurrence", "source_cooccurrence", "country_cooccurrence",
  "institution_cooccurrence", "type_cooccurrence", "team_impact", "paper_novelty", "gender_authorship",
  "gender_homophily", "network_coupling", "data_completeness", "data_descriptives"))
.analyses <- .analyses[vapply(.analyses, \(name) {
  held <- get0(name, envir = environment(.subject), mode = "function")
  !is.null(held) && !("plot" %in% names(formals(held)))
}, logical(1))]
list2env(stats::setNames(lapply(.analyses, \(name) .with_plot(get(name, envir = environment(.subject)))), .analyses),
         envir = environment(.subject))

# ---- the earlier names, for one version --------------------------------------------------------

.renamed_seen <- new.env(parent = emptyenv())
# A warning, once in a session for each name, that a function has a new name.
.renamed <- function(old, new) {
  if (!is.null(.renamed_seen[[old]])) return(invisible())
  .renamed_seen[[old]] <- TRUE
  warning(warningCondition(sprintf("%s() is now %s; the earlier name goes in the next version", old, new),
                           class = "scientometrics_renamed", call = NULL))
}

.earlier_names <- c(
  read_data = "data_read", read_formats = "data_formats", clean_data = "data_clean", stack_sources = "data_merge",
  filter_years = "data_filter", replace_data = "data_replace", duplicates = "data_duplicates",
  remove_duplicates = "data_deduplicate", as_tidy = "data_tidy", as_bibliometrix = "data_bibliometrix",
  from_bibnets = "data_bibnets", to_long = "data_long", to_wide = "data_wide", completeness = "data_completeness",
  analysis = "data_descriptives", clean_authors = "author_clean", dominance_factor = "author_dominance",
  author_status = "authorship_trends", collaboration = "authorship_collaboration", fit_lotka = "authorship_lotka",
  author_turnover = "authorship_turnover", author_survival = "authorship_survival",
  author_joiners = "authorship_joiners", author_order = "authorship_order", infer_gender = "gender_infer",
  author_gender = "gender_authorship", clean_keywords = "keyword_clean", extract_keywords = "keyword_extract",
  keywords_merge = "keyword_merge", keyword_status = "vocabulary_trends", thematic_map = "theme_map",
  thematic_evolution = "theme_evolution", conceptual_structure = "theme_structure",
  suggest_merges = "review_suggest", review_sheet = "review_write", review_report = "review_read",
  ask_ai = "review_ai", clean_references = "reference_clean", reference_table = "reference_extract",
  list_references = "reference_list", match_references = "reference_match", cited_references = "reference_ranking",
  reference_years_by_period = "reference_periods", cited = "citation_ranking",
  normalized_citations = "citation_normalised", disruption_index = "citation_disruption",
  local_citations_of = "citation_local", historiograph_of = "citation_historiograph",
  novelty_index = "paper_novelty", fit_bradford = "source_bradford", extract_countries = "country_extract",
  clean_institutions = "institution_clean", institutions_merge = "institution_merge",
  list_institutions = "institution_list", field_status = "field_trends", growth = "field_growth",
  life_cycle = "field_lifecycle", coupling_map = "network_coupling", analyse_networks = "networks",
  plot_bands = "figure_bands", plot_bar = "figure_bar", plot_map = "figure_map", plot_network = "figure_network",
  plot_alluvial = "figure_alluvial", plot_treemap = "figure_treemap",
  plot_marimekko = "figure_marimekko", plot_waffle = "figure_waffle", save_figures = "figure_save",
  get_results = "result_get", export_table = "result_format", get_key = "key_get", set_key = "key_set",
  remove_key = "key_remove", keys = "key_list",
  describe = ".describe", frequencies = ".frequencies", trends = ".trends", distribution = ".distribution",
  concentration = ".concentration", thresholds = ".thresholds", combinations = ".combinations",
  cooccurrence = ".cooccurrence", trend_topics = ".trend_topics", hindex = ".hindex")
# What the warning names for a function that now exists once per subject.
.earlier_shared <- c(.describe = "keyword_descriptives(), author_descriptives() and the like, or field_descriptives()",
                     .frequencies = "keyword_descriptives(), author_descriptives() and the like",
                     .trends = "keyword_trends(), author_trends() and the like, or field_production()",
                     .distribution = "keyword_distribution(), author_distribution() and the like",
                     .concentration = "keyword_concentration(), author_concentration() and the like",
                     .thresholds = "keyword_thresholds(), author_thresholds() and the like",
                     .combinations = "keyword_combinations(), author_combinations() and the like",
                     .cooccurrence = "keyword_cooccurrence(), author_cooccurrence() and the like",
                     .trend_topics = "keyword_timing(), author_timing() and the like",
                     .hindex = "author_hindex() and source_hindex()")
.earlier <- function(old, new) {
  force(old)
  force(new)
  said <- if (new %in% names(.earlier_shared)) .earlier_shared[[new]] else paste0(new, "()")
  function(...) {
    .renamed(old, said)
    get(new, envir = environment(.renamed), mode = "function")(...)
  }
}
list2env(Map(.earlier, names(.earlier_names), .earlier_names), envir = environment(.renamed))

#' The earlier names of the functions
#'
#' @description
#' From version 0.1.7 every function is named by its subject first:
#' `subject()` runs the analyses of a subject and `subject_word()` is one
#' operation. The earlier names below still work in this version, with a
#' warning of class `scientometrics_renamed` once in a session, and go in the
#' next.
#'
#' | Earlier | Now |
#' |---|---|
#' | `read_data()`, `read_formats()` | [data_read()], [data_formats()] |
#' | `clean_data()`, `stack_sources()` | [data_clean()], [data_merge()] |
#' | `filter_years()`, `replace_data()` | [data_filter()], [data_replace()] |
#' | `duplicates()`, `remove_duplicates()` | [data_duplicates()], [data_deduplicate()] |
#' | `as_tidy()`, `as_bibliometrix()`, `from_bibnets()` | [data_tidy()], [data_bibliometrix()], [data_bibnets()] |
#' | `to_long()`, `to_wide()` | [data_long()], [data_wide()] |
#' | `completeness()`, `analysis()` | [data_completeness()], [data_descriptives()] |
#' | `describe()`, `frequencies()` | [keyword_descriptives()] and the like; [field_descriptives()] |
#' | `trends()` | [keyword_trends()] and the like; [field_production()] |
#' | `distribution()`, `concentration()`, `thresholds()` | [keyword_distribution()], [keyword_concentration()], [keyword_thresholds()] and the like |
#' | `combinations()`, `cooccurrence()`, `trend_topics()` | [keyword_combinations()], [keyword_cooccurrence()], [keyword_timing()] and the like |
#' | `hindex()` | [author_hindex()], [source_hindex()] |
#' | `clean_authors()`, `dominance_factor()` | [author_clean()], [author_dominance()] |
#' | `author_status()`, `collaboration()`, `fit_lotka()` | [authorship_trends()], [authorship_collaboration()], [authorship_lotka()] |
#' | `author_turnover()`, `author_survival()`, `author_joiners()`, `author_order()` | [authorship_turnover()], [authorship_survival()], [authorship_joiners()], [authorship_order()] |
#' | `infer_gender()`, `author_gender()` | [gender_infer()], [gender_authorship()] |
#' | `clean_keywords()`, `extract_keywords()`, `keywords_merge()` | [keyword_clean()], [keyword_extract()], [keyword_merge()] |
#' | `keyword_status()` | [vocabulary_trends()] |
#' | `thematic_map()`, `thematic_evolution()`, `conceptual_structure()` | [theme_map()], [theme_evolution()], [theme_structure()] |
#' | `suggest_merges()`, `review_sheet()`, `review_report()`, `ask_ai()` | [review_suggest()], [review_write()], [review_read()], [review_ai()] |
#' | `clean_references()`, `reference_table()`, `list_references()`, `match_references()` | [reference_clean()], [reference_extract()], [reference_list()], [reference_match()] |
#' | `cited_references()`, `reference_years_by_period()` | [reference_ranking()], [reference_periods()] |
#' | `cited()`, `normalized_citations()` | [citation_ranking()], [citation_normalised()] |
#' | `disruption_index()`, `local_citations_of()`, `historiograph_of()` | [citation_disruption()], [citation_local()], [citation_historiograph()] |
#' | `novelty_index()` | [paper_novelty()] |
#' | `fit_bradford()`, `extract_countries()` | [source_bradford()], [country_extract()] |
#' | `clean_institutions()`, `institutions_merge()`, `list_institutions()` | [institution_clean()], [institution_merge()], [institution_list()] |
#' | `field_status()`, `growth()`, `life_cycle()` | [field_trends()], [field_growth()], [field_lifecycle()] |
#' | `coupling_map()`, `analyse_networks()` | [network_coupling()], [networks()] |
#' | `plot_bands()`, `plot_bar()`, `plot_map()`, `plot_network()` | [figure_bands()], [figure_bar()], [figure_map()], [figure_network()] |
#' | `plot_alluvial()`, `plot_alluvials()`, `plot_treemap()`, `plot_marimekko()`, `plot_waffle()` | [figure_alluvial()], [figure_treemap()], [figure_marimekko()], [figure_waffle()] |
#' | `save_figures()`, `get_results()`, `export_table()` | [figure_save()], [result_get()], [result_format()] |
#' | `get_key()`, `set_key()`, `remove_key()`, `keys()` | [key_get()], [key_set()], [key_remove()], [key_list()] |
#'
#' The earlier `countries()` has no alias: `countries()` is now the subject
#' that runs the analyses of countries, and what it gave is
#' [country_collaboration()].
#'
#' @param ... The arguments of the function under its present name.
#' @return What the function under its present name returns.
#' @name renamed
#' @aliases read_data read_formats clean_data stack_sources filter_years replace_data duplicates remove_duplicates as_tidy as_bibliometrix from_bibnets to_long to_wide completeness analysis clean_authors dominance_factor author_status collaboration fit_lotka author_turnover author_survival author_joiners author_order infer_gender author_gender clean_keywords extract_keywords keywords_merge keyword_status thematic_map thematic_evolution conceptual_structure suggest_merges review_sheet review_report ask_ai clean_references reference_table list_references match_references cited_references reference_years_by_period cited normalized_citations disruption_index local_citations_of historiograph_of novelty_index fit_bradford extract_countries clean_institutions institutions_merge list_institutions field_status growth life_cycle coupling_map analyse_networks plot_bands plot_bar plot_map plot_network plot_alluvial plot_treemap plot_marimekko plot_waffle save_figures get_results export_table get_key set_key remove_key keys describe frequencies trends distribution concentration thresholds combinations cooccurrence trend_topics hindex
#' @rawNamespace export(read_data, read_formats, clean_data, stack_sources, filter_years, replace_data, duplicates)
#' @rawNamespace export(remove_duplicates, as_tidy, as_bibliometrix, from_bibnets, to_long, to_wide, completeness)
#' @rawNamespace export(analysis, clean_authors, dominance_factor, author_status, collaboration, fit_lotka)
#' @rawNamespace export(author_turnover, author_survival, author_joiners, author_order, infer_gender, author_gender)
#' @rawNamespace export(clean_keywords, extract_keywords, keywords_merge, keyword_status, thematic_map)
#' @rawNamespace export(thematic_evolution, conceptual_structure, suggest_merges, review_sheet, review_report, ask_ai)
#' @rawNamespace export(clean_references, reference_table, list_references, match_references, cited_references)
#' @rawNamespace export(reference_years_by_period, cited, normalized_citations, disruption_index, local_citations_of)
#' @rawNamespace export(historiograph_of, novelty_index, fit_bradford, extract_countries, clean_institutions)
#' @rawNamespace export(institutions_merge, list_institutions, field_status, growth, life_cycle, coupling_map)
#' @rawNamespace export(analyse_networks, plot_bands, plot_bar, plot_map, plot_network, plot_alluvial)
#' @rawNamespace export(plot_treemap, plot_marimekko, plot_waffle, save_figures, get_results, export_table)
#' @rawNamespace export(get_key, set_key, remove_key, keys, describe, frequencies, trends, distribution)
#' @rawNamespace export(concentration, thresholds, combinations, cooccurrence, trend_topics, hindex)
NULL

# The tables of a result of several analyses: the main table of each; of one, its main table or another.
.bundle_get <- function(x, analysis, measure, table) {
  held <- unclass(x)
  attributes(held) <- list(names = names(x))
  main <- \(one) if (inherits(one, "scientometrics_result")) result_get(one)[[1L]] else .bb_as_table(one)
  if (is.null(analysis)) {
    if (!(is.null(measure) && is.null(table))) .bad_input("`measure` and `table` choose within one analysis: name it in `analysis`")
    return(lapply(held, main))
  }
  .bb_one_string(analysis, "analysis")
  if (!analysis %in% names(held)) {
    .bad_input(sprintf("there is no analysis \"%s\"; there are %s", analysis, paste(dQuote(names(held), FALSE), collapse = ", ")))
  }
  one <- held[[analysis]]
  if (!inherits(one, c("scientometrics_result", "scientometrics_network", "scientometrics_tables"))) {
    if (!(is.null(measure) && is.null(table))) .bad_input(sprintf("the analysis \"%s\" is one table", analysis))
    return(.bb_as_table(one))
  }
  result_get(one, analysis = table %||% names(result_get(one))[1L], measure = measure)
}
