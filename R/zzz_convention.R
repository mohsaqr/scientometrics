# The naming convention of the package (2 December 2026), in one place.
#   subject()        the analyses of a subject: authors(), authorship(), keywords() ...
#   subject_word()   one operation: author_clean(), keyword_trends(), figure_bands(), get_results().
# The second word is a verb when the function changes or loads data, a noun naming the result when it
# analyses. This file is collated last: it builds the functions that exist once per subject, gives every
# analysis its `plot` argument, and keeps the earlier names for one version.

# ---- forwarding ----------------------------------------------------------------------------

# The call of a wrapper passed on to `engine`, in the frame of the caller: an argument the caller left out
# stays left out, so the engine sees what the user wrote and nothing more. The engine is the head of the call
# as the function itself, not under a name: a name would have to be bound where the arguments are evaluated,
# and would hide a variable of the caller with that name. The arguments are evaluated in the caller's frame
# and nowhere else.
.forward <- function(call, engine, frame, ...) {
  call[[1L]] <- engine
  set <- list(...)
  call[names(set)] <- set
  eval(call, frame)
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
    # A default shown here that is not the default of the engine is given to it when the caller gives none.
    unset <- setdiff(names(defaults), names(call))
    call[unset] <- defaults[unset]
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
  shares <- c("counting", "first_last_weight", "position_weights")
  key <- \(table) paste(if ("period" %in% names(table)) table$period else "", table$name, sep = "\r")
  on_papers <- !is.null(what) && !inherits(data, "scientometrics_analysis")
  if (on_papers && !identical(.bb_arg(counting), "corresponding")) {
    # A paper is shared among the countries of its authors; no other field has a share to give here, and
    # an argument that would change nothing is refused, not passed over.
    if (!(identical(what, "countries") && is.null(column))) {
      .bad_input(paste0("`counting` shares a paper among the countries of its authors: it is for ",
                        "country_descriptives() without `column`; author_positions() gives the credit of authors"))
    }
    # The ranking, `papers` and its percentages are those of the counting asked for. The other measures
    # cannot be shared: they are those of every paper with an author in the country (`papers_whole`).
    counted <- .forward(call[!(names(call) %in% c("current_year", "references"))], .frequencies, frame)
    whole <- .forward(call[!(names(call) %in% shares)], .describe, frame, column = "AU_CO", n = Inf,
                      remove = .bb_remove_quiet(.bb_remove_list(remove)))
    ranked <- .bb_with_main(whole, \(main) {
      counts <- as.data.frame(counted)
      at <- match(key(counts), key(main))
      measured <- setdiff(names(main), c(names(counts), "rank", "papers", "percent_papers"))
      shared <- counts[setdiff(names(counts), "cumulative_percent")]
      shared$papers_whole <- main$papers[at]
      shared[measured] <- main[at, measured, drop = FALSE]
      shared$cumulative_percent <- counts$cumulative_percent
      shared
    })
    about <- attr(ranked, "describe")
    about[c("title", "asked")] <- attr(counted, "describe")[c("title", "asked")]
    attr(ranked, "describe") <- about
    return(ranked)
  }
  described <- .forward(call[!(names(call) %in% shares)], .describe, frame)
  if (!on_papers) return(described)
  # The values left out were named by the description above: the count says nothing again.
  counted <- .forward(call[!(names(call) %in% c("current_year", "references"))], .frequencies, frame, n = Inf,
                      remove = .bb_remove_quiet(.bb_remove_list(remove)))
  counts <- as.data.frame(counted)
  .bb_with_main(described, \(main) {
    further <- setdiff(names(counts), names(main))
    main[further] <- counts[match(key(main), key(counts)), further, drop = FALSE]
    # The running share is that of the rows as they stand here, not as the counting ordered them.
    shares <- grep("^percent", names(counts), value = TRUE)
    summed <- Filter(\(share) isTRUE(all.equal(cumsum(counts[[share]]), counts$cumulative_percent)), shares)
    if ("cumulative_percent" %in% further && length(summed) > 0L && !("period" %in% names(main))) {
      main$cumulative_percent <- cumsum(main[[summed[1L]]])
    }
    main
  })
}

#' @rdname keyword_descriptives
#' @param plus For keywords only: `TRUE` counts the Keywords Plus of the database in place of the
#'   authors' keywords. Default `FALSE`.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @param counting How a paper is counted for its countries, for [country_descriptives()]:
#'   `"corresponding"` (the default) counts it once, for its corresponding author's country;
#'   `"fractional"`, `"harmonic"`, `"arithmetic"`, `"first_last"`, `"geometric"` or
#'   `"position_weighted"` share it among the countries of all its authors, and the ranking,
#'   `papers` and its percentages follow. Refused for the other fields.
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
  if (isTRUE(plot)) {
    # A result that holds nothing to draw (no burst, no flow) is still the result: it is returned, with a warning.
    tryCatch(.figure_shown(result, plot), scientometrics_bad_input = \(refusal) {
      warning(warningCondition(sprintf("no figure is drawn: %s", conditionMessage(refusal)),
                               class = "scientometrics_no_figure", call = NULL))
    })
  } else {
    .figure_shown(result, plot)
  }
  result
}

# The figure `plot` asks for (TRUE: the default figure; a word: that kind), drawn on the device. Every refusal
# and every error of the figure comes out of here as it is: the caller decides what a refusal means.
.figure_shown <- function(result, plot) {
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
  invisible(figure)
}

# "This result has no figure": what a plot method says of a result there is nothing to draw of. It is a refusal
# like any other (scientometrics_bad_input) with a class of its own, so that the figures of several analyses
# can pass over the analyses that have none and over nothing else.
.no_figure <- function(message) {
  stop(errorCondition(message, class = c("scientometrics_no_figure", "scientometrics_bad_input"), call = NULL))
}

# The figure of each analysis of a subject, made by `draw`, as a list named by analysis. An analysis that has
# no figure is passed over. A figure that refuses these data (nothing to draw in them) is left out with a
# warning that names the analysis and gives the reason. Any other error stops, naming the analysis: an error
# of a figure is never passed over because another figure could be drawn.
.bundle_figures <- function(parts, draw) {
  Filter(\(figure) inherits(figure, c("ggplot", "scientometrics_figures")), .bundle_figures_kept(parts, draw))
}

# One entry for each of `parts`: its figure, or NULL where it has none.
.bundle_figures_kept <- function(parts, draw) {
  Map(\(part, name) {
    if (!inherits(part, "scientometrics_result")) return(NULL)
    tryCatch(draw(part),
             scientometrics_no_figure = \(none) NULL,
             scientometrics_bad_input = \(refusal) {
               warning(warningCondition(sprintf("no figure is drawn for the analysis \"%s\": %s", name,
                                                conditionMessage(refusal)),
                                        class = "scientometrics_no_figure", call = NULL))
               NULL
             },
             error = \(failure) {
               stop(errorCondition(sprintf("the figure of the analysis \"%s\" failed: %s", name, conditionMessage(failure)),
                                   class = "scientometrics_figure_failed", analysis = name, parent = failure,
                                   call = conditionCall(failure)))
             })
  }, parts, names(parts))
}

# The figures of `parts` drawn with the arguments `given`: each argument goes to the figures that take it, as an
# argument of a subject goes to the analyses that have it. A figure that refuses one argument (`combined = FALSE`
# on a figure of one panel, `measure` on a figure that has none) is drawn with the others, never without them:
# the years left out by `span` or `drop` stay out of every figure that is by year. An argument that no figure
# takes is refused, and so is a value that is wrong for every figure.
.bundle_figures_given <- function(parts, given) {
  if (is.null(names(given)) || !all(nzchar(names(given)))) .bad_input("every argument of plot() after `analysis` must be named")
  .bundle_given_checked(given)
  parts <- Filter(\(part) inherits(part, "scientometrics_result"), parts)
  attempt <- \(part, arguments) {
    tryCatch(do.call(graphics::plot, c(list(part), arguments)),
             scientometrics_no_figure = \(none) NULL,
             scientometrics_bad_input = \(refusal) refusal)
  }
  refuses <- \(drawn) inherits(drawn, "condition")
  tried <- lapply(parts, \(part) {
    whole <- attempt(part, given)
    if (!refuses(whole)) return(list(figure = whole, taken = names(given)))
    # Which of the arguments this figure takes: each is tried alone, and the figure is drawn with those it takes.
    alone <- !vapply(seq_along(given), \(at) refuses(attempt(part, given[at])), logical(1))
    some <- if (any(alone) && !all(alone)) attempt(part, given[alone]) else whole
    if (refuses(some)) return(list(figure = attempt(part, list()), taken = character(), reason = conditionMessage(whole)))
    list(figure = some, taken = names(given)[alone], reason = conditionMessage(whole))
  })
  drawn <- !vapply(tried, \(one) is.null(one$figure) || refuses(one$figure), logical(1))
  invisible(lapply(names(given), \(argument) {
    with <- names(tried)[drawn & vapply(tried, \(one) argument %in% one$taken, logical(1))]
    without <- setdiff(names(tried)[drawn], with)
    if (length(with) == 0L) {
      reasons <- unlist(lapply(tried, \(one) one$reason), use.names = FALSE)
      .bad_input(sprintf("no figure of this result takes `%s`%s", argument,
                         if (length(reasons) > 0L) paste0(": ", reasons[[1L]]) else ""))
    }
    if (length(without) > 0L) {
      message(sprintf("plot(): `%s` is given to the figure of %s; not to %s, drawn without it", argument,
                      paste(with, collapse = ", "), paste(without, collapse = ", ")))
    }
  }))
  Filter(\(figure) inherits(figure, c("ggplot", "scientometrics_figures")), lapply(tried, \(one) one$figure))
}

# The arguments every figure reads alike are checked once, before any figure is drawn: a wrong value of one is an
# error of the call, and is not read as "this figure does not take it".
.bundle_given_checked <- function(given) {
  if ("combined" %in% names(given) && !(isTRUE(given$combined) || isFALSE(given$combined))) {
    .bad_input("`combined` must be TRUE or FALSE")
  }
  if ("n" %in% names(given) && !is.null(given$n)) .bb_n(given$n)
  if ("span" %in% names(given)) .rf_check_span(given$span)
  .bb_check_ticks(given$ticks, given$rolling)
  drop <- given$drop
  if (!is.null(drop) && !(is.numeric(drop) && length(drop) >= 1L && all(is.finite(drop)) && all(drop == round(drop)))) {
    .bad_input("`drop` must be years, such as 2026 or c(2020, 2021)")
  }
  invisible(given)
}

# An analysis with the two arguments every analysis has: `plot`, and `n` when the function has none of its
# own. Such a function returns no ranking of entries, so its `n` is what `n` is for any table that is not a
# ranking: how many rows of its tables are shown (.bb_rows_of()). It is checked before anything is computed and
# kept on the result. Every other argument goes to the function as the user wrote it.
.with_plot <- function(inner) {
  adds_n <- !("n" %in% names(formals(inner)))
  outer <- function() {
    frame <- parent.frame()
    call <- match.call()
    call$plot <- NULL
    if (adds_n) {
      call$n <- NULL
      # `n` is a formal given to this function below.
      rows <- .bb_n(get("n", inherits = FALSE))
    }
    result <- .forward(call, inner, frame)
    if (adds_n) result <- .bb_asked(result, rows)
    .drawn(result, plot)
  }
  formals(outer) <- c(formals(inner), if (adds_n) alist(n = 20), alist(plot = FALSE))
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
#' @param n Draw only the first `n` entries of the result: a whole number of
#'   1 or more. Default `NULL`: every entry the result holds, the same set in
#'   every kind of figure. `figure_distribution()` gives each of up to nine
#'   entries a band; past nine, the eight most frequent a band each and the
#'   others one band together, "Other".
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
figure_lines <- function(x, n = NULL, ...) .bb_plot_kind(x, "lines", n = n, ...)

#' @rdname figure_lines
#' @export
figure_highlight <- function(x, n = NULL, ...) .bb_plot_kind(x, "highlight", n = n, ...)

#' @rdname figure_lines
#' @export
figure_panels <- function(x, n = NULL, ...) .bb_plot_kind(x, "panels", n = n, ...)

#' @rdname figure_lines
#' @export
figure_bubble <- function(x, n = NULL, ...) .bb_plot_kind(x, "bubble", n = n, ...)

#' @rdname figure_lines
#' @export
figure_index <- function(x, n = NULL, ...) .bb_plot_kind(x, "index", n = n, ...)

#' @rdname figure_lines
#' @export
figure_distribution <- function(x, n = NULL, ...) .bb_plot_kind(x, "distribution", n = n, ...)

#' @rdname figure_lines
#' @export
figure_citations <- function(x, n = NULL, ...) .bb_plot_kind(x, "citations", n = n, ...)

#' @rdname figure_lines
#' @export
figure_matrix <- function(x, n = NULL, ...) .bb_plot_kind(x, "matrix", n = n, ...)

#' @rdname figure_lines
#' @export
figure_heatmap <- function(x, n = NULL, ...) .bb_plot_kind(x, "heatmap", n = n, ...)

#' @rdname figure_lines
#' @export
figure_stacked <- function(x, n = NULL, ...) .bb_plot_kind(x, "stacked", n = n, ...)

#' @rdname figure_lines
#' @export
figure_contrast <- function(x, n = NULL, ...) .bb_plot_kind(x, "contrast", n = n, ...)

#' @rdname figure_lines
#' @export
figure_rose <- function(x, n = NULL, ...) .bb_plot_kind(x, "rose", n = n, ...)

# ---- subjects ----------------------------------------------------------------------------------

# The analyses of each subject: the second word of the function that runs each. `core` is what the
# subject gives when nothing is asked; `more` is added by analysis = "all".
.subjects <- list(
  authors = list(prefix = "author", core = c("descriptives", "trends", "production", "hindex"),
                 more = c("positions", "dominance", "distribution", "concentration", "thresholds", "combinations",
                          "timing", "mobility")),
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
                   more = c("percentiles", "normalised", "disruption", "local")),
  sources = list(prefix = "source", core = c("descriptives", "trends", "bradford"),
                 more = c("hindex", "distribution", "concentration", "thresholds", "timing")),
  countries = list(prefix = "country", core = c("descriptives", "trends", "collaboration"),
                   more = c("distribution", "concentration", "thresholds", "combinations", "timing")),
  institutions = list(prefix = "institution", core = c("descriptives", "trends"),
                      more = c("distribution", "concentration", "thresholds", "combinations", "timing")),
  field = list(prefix = "field", core = c("descriptives", "production", "growth", "trends"), more = "lifecycle"))

.subject <- function(subject, data, analysis, plot, span = NULL, drop = NULL, ...) {
  entry <- .subjects[[subject]]
  # The years asked for go on with the other arguments, as if written among them; left open, they are not given.
  years <- c(if (!is.null(span)) list(span = span), if (!is.null(drop)) list(drop = drop))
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
  # One analysis asked for by name is the call of its own function, with its own arguments. Every analysis
  # takes `n`: how many entries it returns or, when it returns no ranking, how many rows of its tables are shown.
  if (length(chosen) == 1L && !(analysis[1L] %in% c("core", "all"))) {
    return(do.call(run(chosen), c(list(data), years, list(...), list(plot = plot))))
  }
  # Several analyses: an argument goes to every analysis asked for that has it (`n`, which they all have, and
  # the filters they share, such as `span` and `remove`). One that none of them has is refused by name.
  given <- c(years, list(...))
  if (length(given) > 0L && (is.null(names(given)) || !all(nzchar(names(given))))) {
    .bad_input(sprintf("every argument of %s() after `drop` must be named", subject))
  }
  if ("n" %in% names(given)) given$n <- .bb_n(given$n)
  taken <- lapply(stats::setNames(nm = chosen), \(name) setdiff(names(formals(run(name))), c("data", "plot", "...")))
  unknown <- setdiff(names(given), unlist(taken, use.names = FALSE))
  if (length(unknown) > 0L) {
    .bad_input(sprintf("%s is an argument of none of the analyses asked for (%s): name the analysis it belongs to in `analysis`",
                       paste(sprintf("`%s`", unknown), collapse = ", "), paste(dQuote(chosen, FALSE), collapse = ", ")))
  }
  # An argument that only some of the analyses have is said: the others are run on the data as they are.
  invisible(lapply(names(given), \(argument) {
    without <- chosen[!vapply(taken, \(formals_of) argument %in% formals_of, logical(1))]
    if (length(without) > 0L) {
      message(sprintf("%s(): `%s` is given to %s; not to %s, which %s no such argument", subject, argument,
                      paste(setdiff(chosen, without), collapse = ", "), paste(without, collapse = ", "),
                      if (length(without) == 1L) "has" else "have"))
    }
  }))
  # In these analyses `n` is part of an indicator: the `n` of the subject is the rows of their tables shown.
  apart <- \(name) "n" %in% names(given) && paste0(entry$prefix, "_", name) %in% .subject_n_apart
  # An analysis the data cannot support is left out and named with its reason; any other error stops.
  # One that needs an argument of its own that was not given is named with the argument it needs.
  made <- lapply(chosen, \(name) {
    if (name %in% names(entry$needs) && !(entry$needs[[name]] %in% names(given))) {
      return(simpleCondition(sprintf("needs `%s`: call %s_%s()", entry$needs[[name]], entry$prefix, name)))
    }
    passed <- given[names(given) %in% taken[[name]] & !(names(given) == "n" & apart(name))]
    tryCatch({
      result <- do.call(run(name), c(list(data), passed))
      if (apart(name)) .bb_asked(result, given$n) else result
    }, scientometrics_bad_input = \(refusal) refusal)
  })
  names(made) <- chosen
  refused <- vapply(made, inherits, logical(1), what = "condition")
  skipped <- data.frame(analysis = chosen[refused],
                        reason = vapply(made[refused], conditionMessage, character(1), USE.NAMES = FALSE),
                        stringsAsFactors = FALSE)
  if (all(refused)) .bad_input(sprintf("no analysis of %s() could be run: %s", subject, skipped$reason[1L]))
  results <- structure(made[!refused], class = "scientometrics_bundle", subject = subject, skipped = skipped)
  if (!isFALSE(plot)) {
    if (!(isTRUE(plot) || (is.character(plot) && length(plot) == 1L && !is.na(plot)))) {
      .bad_input("`plot` must be TRUE, FALSE or the kind of a figure, such as \"bar\"")
    }
    .bundle_figures(made[!refused], \(part) .figure_shown(part, plot))
  }
  results
}

# The analyses whose `n` is part of the definition of an indicator (the works compared from year to year, the
# peaks marked), not the number of entries returned: the `n` of a subject is not given to them as that number,
# and is the rows of their tables that are shown.
.subject_n_apart <- c("reference_turnover", "reference_periods")

# Whether a result has a default figure: a plot method that refuses it (scientometrics_bad_input) says it has
# none. Any other error of the figure is an error, and is not read as "no figure".
.has_figure <- function(result) {
  inherits(result, "scientometrics_result") &&
    !is.null(tryCatch(graphics::plot(result), scientometrics_bad_input = \(refusal) NULL))
}

# ---- the help page of each subject, written from the list of its analyses ----------------------

.subject_about <- c(
  authors = "the individual authors of a field: who writes most, how their output changes over the years, and how they are cited",
  authorship = "the way a field authors its papers: the size of its community, how its authors work together, who joins, who stays and who leaves",
  keywords = "the individual keywords of a field: which are used most and how the use of each changes over the years",
  vocabulary = "the keywords of a field as a whole: how large the vocabulary is, how fast it renews itself and how concentrated it is",
  themes = "the themes of a field: the groups of keywords used together, how central and how developed each is, and how they follow one another",
  references = "the cited references of a field, its knowledge base: which are cited most, how old they are and how the references change",
  citations = "the citations the papers of a field receive: the most cited papers and how citations are spread among the papers",
  sources = "the journals and proceedings of a field: where it is published, how each venue changes, and how concentrated the field is in a few of them",
  countries = "the countries of a field: where its papers come from, how each country changes, and how countries work together",
  institutions = "the institutions of a field: which publish most and how the output of each changes over the years",
  field = "a field as a whole: its size, its yearly production, how fast it grows and how it changes")

.subject_words <- c(
  descriptives = "One row per entry: papers, years of activity, citations and shares.",
  trends = "The use of each entry year by year, with tests of trend.",
  production = "The papers and citations of the leading entries in each year.",
  hindex = "The h-index and the indices built on it.",
  mobility = "The authors who move between countries: migrants and travellers, with the flows.", positions = "The places of each author on the byline.",
  dominance = "The dominance factor: how often an author leads the papers written with others.",
  distribution = "How many entries have one paper, two papers and so on.",
  concentration = "How unequally the papers are shared among the entries.",
  thresholds = "How many entries have at least a given number of papers.",
  combinations = "The papers that carry each combination of the most frequent entries.",
  timing = "The years in which each entry is used.",
  collaboration = "Papers by one author and by several, and authors per paper.",
  turnover = "The authors who join, stay, return and leave in each year.",
  lotka = "The fit of Lotka's law to the papers per author.", survival = "How long authors keep publishing after their first paper.",
  joiners = "The newcomers and the freshness of the teams of each year.", order = "Bylines in alphabetical order against those expected by chance.",
  map = "The thematic map: the themes by centrality and density.", structure = "The terms mapped on a plane and clustered.",
  evolution = "The themes of successive periods and the links between them.",
  ranking = "The most cited, in order.", age = "How old the references are, year by year.",
  years = "The years of the cited references, with the peaks that mark historical roots.",
  bursts = "The references cited in sudden bursts.", trajectories = "The yearly citations of the most cited works, with the type of each path.",
  periods = "The cited years the field keeps citing, period by period.", percentiles = "The percentile of each paper among the papers of its year.",
  normalised = "Citations over the mean of the year.", disruption = "The disruption index of each paper.",
  local = "How often each paper and author is cited by the other papers of the data.",
  bradford = "The zones of Bradford's law.", growth = "The annual growth rate and the doubling time.",
  lifecycle = "The stage of the field on a logistic curve of growth.")
.subject_words_own <- c(
  authorship_trends = "The community year by year: its size, productivity, concentration and collaboration, with tests of trend.",
  field_trends = "The field year by year: its size, impact, collaboration and breadth, with tests of trend.",
  field_descriptives = "The corpus in one table: size, years, growth, authors, citations and completeness.",
  field_production = "The papers of each year.", vocabulary_trends = "The vocabulary year by year: size, renewal and concentration, with tests of trend.",
  citation_distribution = "How many papers have no citation, one citation and so on.",
  country_collaboration = "Papers of one country and of several, by the country of the corresponding author.",
  reference_concentration = "How unequally the citations are shared among the references.",
  reference_survival = "How long references keep being cited.", reference_turnover = "The references that enter and leave the knowledge base in each year.")

# The roxygen of the help page of one subject.
.subject_help <- function(subject) {
  entry <- .subjects[[subject]]
  row <- \(word, set) {
    name <- paste0(entry$prefix, "_", word)
    said <- if (name %in% names(.subject_words_own)) .subject_words_own[[name]] else .subject_words[[word]]
    sprintf("#' | `\"%s\"` | %s | [%s()] | %s |", word, set, name, said)
  }
  first <- entry$core[1L]
  lines <- c(sprintf("#' %s(): the analyses of %s", subject, sub(":.*$", "", .subject_about[[subject]])),
    "#'", "#' @description",
    sprintf("#' `%s()` runs the analyses of %s.", subject, .subject_about[[subject]]),
    "#' Called with the data alone it runs the core analyses and returns them together;",
    "#' `analysis = \"all\"` runs every one, and the name of one analysis runs that one",
    "#' with its own arguments.", "#'",
    sprintf("#' Every analysis is also a function of its own: `%s(data, analysis = \"%s\")`", subject, first),
    sprintf("#' is `%s_%s(data)`.", entry$prefix, first), "#'",
    "#' | `analysis` | Run by | Its function | What it gives |", "#' |---|---|---|---|",
    vapply(entry$core, row, character(1), set = "`\"core\"`, `\"all\"`"),
    vapply(entry$more, row, character(1), set = "`\"all\"`"), "#'",
    "#' @param data A bibliography, one row per paper, as [data_read()] returns it.",
    "#' @param analysis Which analyses to run: `\"core\"` (the default), `\"all\"`, or",
    "#'   the names in the first column of the table above.",
    "#' @param plot Whether to draw as well: `FALSE` (the default), `TRUE` for",
    "#'   the default figure of each analysis that has one, or the kind of a",
    "#'   figure (such as `\"bands\"`) when one analysis is named.",
    "#' @param span The years to describe: the first and the last, such as",
    "#'   `c(1980, 2025)`, both included; `NA` leaves an end open. Given to every",
    "#'   analysis asked for that has it; a message names those that have not.",
    "#'   Default `NULL`: every paper.",
    "#' @param drop Years left out, such as `2026` for a year still under way or",
    "#'   `c(2020, 2021)`: their papers are taken out before anything is counted.",
    "#'   Given as `span` is. Default `NULL`: none.",
    "#' @param ... With one analysis named: the arguments of its function. With",
    "#'   several: arguments they share, each given to every analysis asked for",
    "#'   that has it. `n` goes to all of them: how many entries an analysis",
    "#'   returns or follows and, for one that returns no ranking, how many rows",
    "#'   of its tables are shown (a whole number of 1 or more, or `Inf` or",
    "#'   `\"all\"`). A filter such as `span` or `remove` goes to the analyses",
    "#'   that have it, and a message names those that have not.", "#'",
    "#' @return With one analysis named: the result of its function. Otherwise a",
    "#'   `scientometrics_bundle`, a list of results named by their analysis.",
    "#'   Printing it lists the analyses and their rows.",
    sprintf("#'   `get_results(x, analysis = \"%s\")` takes the main table of one; with", first),
    "#'   `table`, another of its tables. An analysis the data cannot support is",
    "#'   left out, and printing the bundle names it with the reason.", "#'",
    "#'   Raises `scientometrics_bad_input` when `analysis` names no analysis of",
    "#'   the subject, when an argument is one of none of the analyses asked for",
    "#'   (the message names it), or when no analysis could be run. With",
    "#'   `plot = TRUE`, an analysis without a figure is passed over; an error in",
    "#'   drawing a figure stops with `scientometrics_figure_failed`, naming the",
    "#'   analysis.", "#'",
    "#' @examples",
    "#' siemens <- \"SIEMENS G, 2013, AM BEHAV SCI, V57, P1380\"",
    "#' ferguson <- \"FERGUSON R, 2012, INT J TECHNOL ENHAN, V4, P304\"",
    "#' gasevic <- \"GASEVIC D, 2015, TECHTRENDS, V59, P64\"",
    "#' first_two <- paste(siemens, ferguson, sep = \"; \")",
    "#' last_two <- paste(ferguson, gasevic, sep = \"; \")",
    "#' papers <- data.frame(",
    "#'   PY = rep(2018:2022, each = 4),",
    "#'   AU = rep(c(\"KIM J; LEE A\", \"LEE A\", \"CHO M; KIM J\", \"PARK S\"), 5),",
    "#'   DE = c(\"MOOC\", \"MOOC\", \"MOOC\", \"MOOC\", \"AI; MOOC\", \"MOOC\", \"MOOC\", \"LMS\",",
    "#'          \"AI; MOOC\", \"AI\", \"MOOC\", \"LMS\", \"AI\", \"AI; MOOC\", \"AI\", \"LMS\",",
    "#'          \"AI\", \"AI\", \"AI\", \"AI; LMS\"),",
    "#'   SO = rep(c(\"JOURNAL A\", \"JOURNAL A\", \"JOURNAL B\", \"JOURNAL C\"), 5),",
    "#'   TC = c(12, 3, 0, 7, 9, 1, 4, 0, 6, 2, 8, 1, 5, 0, 3, 2, 1, 0, 2, 0),",
    "#'   AU_UN = rep(c(\"UNIV SEOUL; UNIV OSLO\", \"UNIV OSLO\", \"UNIV SEOUL\", \"UNIV TURKU\"), 5),",
    "#'   AU_CO = rep(c(\"KOREA; NORWAY\", \"NORWAY\", \"KOREA\", \"FINLAND\"), 5),",
    "#'   AU1_CO = rep(c(\"KOREA\", \"NORWAY\", \"KOREA\", \"FINLAND\"), 5),",
    "#'   CR = rep(c(first_two, siemens, last_two, gasevic), 5)",
    "#' )",
    sprintf("#' found <- %s(papers)", subject), "#' found",
    sprintf("#' get_results(found, analysis = \"%s\")", names(.subject_example(subject))),
    "#' # One analysis, with its figure",
    sprintf("#' %s(papers, analysis = \"%s\", plot = TRUE)", subject, names(.subject_example(subject))),
    "#' # Every core analysis, each with its figure",
    sprintf("#' %s(papers, plot = TRUE)", subject),
    sprintf("#' @seealso [get_results()] for the tables of the result; %s for the other subjects.",
            paste(sprintf("[%s()]", setdiff(names(.subjects), subject)), collapse = ", ")),
    "#' @family subjects", "#' @export")
  sub("^#' ?", "", lines)
}
# The analysis shown in the example of a subject: its first core analysis, or the one the small example supports.
.subject_example <- function(subject) {
  shown <- c(citations = "distribution")
  word <- if (subject %in% names(shown)) shown[[subject]] else .subjects[[subject]]$core[1L]
  stats::setNames(subject, word)
}

#' @eval .subject_help("authors")
authors <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("authors", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("authorship")
authorship <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("authorship", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("keywords")
keywords <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("keywords", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("vocabulary")
vocabulary <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("vocabulary", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("themes")
themes <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("themes", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("references")
references <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("references", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("citations")
citations <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("citations", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("sources")
sources <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("sources", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("countries")
countries <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("countries", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("institutions")
institutions <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("institutions", data, analysis, plot, span, drop, ...)
}

#' @eval .subject_help("field")
field <- function(data, analysis = "core", plot = FALSE, span = NULL, drop = NULL, ...) {
  .subject("field", data, analysis, plot, span, drop, ...)
}

#' Print the result of a subject
#'
#' @param x A `scientometrics_bundle`, the result of a subject such as [authors()].
#' @param ... Unused.
#' @return `x`, invisibly, after printing its analyses, the rows of each and the analyses left out.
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
  cat(sprintf("Take a table with get_results(x, analysis = \"%s\")\n", names(x)[1L]))
  invisible(x)
}

#' Draw the figures of the result of a subject
#'
#' `plot()` of the result of a subject, such as `field(data)`, draws the
#' figure of every analysis it holds, or of the one named in `analysis`.
#'
#' @param x A `scientometrics_bundle`, the result of a subject such as [field()] or [authors()].
#' @param analysis The analysis whose figure is wanted, one of the names the
#'   result prints. Default `NULL`: the figure of every analysis that has one.
#' @param ... Named arguments of the figures: for instance `measure` for the
#'   indicators of `field(data, analysis = "trends")`, `combined`, or `n`.
#'   With `analysis` they go to that figure. Without it each figure that
#'   takes them is drawn with them; a figure that refuses them is drawn
#'   without, and a message names it. When no figure takes them, a
#'   `scientometrics_bad_input` says why.
#' @return With `analysis`, the `ggplot` of that analysis. Without it, a
#'   `scientometrics_figures`, a list of the figures named by their analysis,
#'   which prints each in turn. An analysis that has no figure is passed
#'   over; one whose figure refuses these data (nothing to draw in them) is
#'   left out with a warning of class `scientometrics_no_figure` that names
#'   it. Raises `scientometrics_bad_input` when `analysis` names no analysis
#'   of the result or no analysis has a figure, and
#'   `scientometrics_figure_failed`, naming the analysis, when drawing a
#'   figure fails for any other reason: such an error is never passed over.
#' @examples
#' papers <- data.frame(
#'   PY = rep(2018:2022, each = 4),
#'   DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
#'          "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
#'          "AI", "AI", "AI", "AI; LMS")
#' )
#' topics <- keywords(papers)
#' plot(topics)
#' plot(topics, analysis = "trends")
#' @seealso [get_results()] for the tables.
#' @export
plot.scientometrics_bundle <- function(x, analysis = NULL, ...) {
  parts <- unclass(x)
  attributes(parts) <- list(names = names(x))
  if (!is.null(analysis)) {
    .bb_one_string(analysis, "analysis")
    if (!analysis %in% names(parts)) {
      .bad_input(sprintf("there is no analysis \"%s\"; there are %s", analysis, paste(dQuote(names(parts), FALSE), collapse = ", ")))
    }
    return(graphics::plot(parts[[analysis]], ...))
  }
  drawn <- if (...length() == 0L) .bundle_figures(parts, graphics::plot) else .bundle_figures_given(parts, list(...))
  if (length(drawn) == 0L) .bad_input("no analysis of this result has a figure")
  structure(drawn, class = "scientometrics_figures")
}

# ---- every analysis takes `n` -----------------------------------------------------------------

# An analysis that returns no ranking of entries is given its `n` below, with its `plot`: the rows of its
# tables that are shown. The help of each such function says so, from here: one text for all of them.
.shown_n_help <- function() {
  c("@param n How many rows of each table are shown when the result is printed or",
    "  shown in a document: a whole number of 1 or more, or `Inf` or `\"all\"` for",
    "  every row. Default 20. The analysis returns no ranking of entries, so `n`",
    "  changes nothing in what is computed or returned: a table of at most 50 rows",
    "  (or `n`, when that is more) is shown whole, a longer one to its first 20",
    "  rows (or `n`).")
}

#' @name authorship_collaboration
#' @rdname authorship_collaboration
#' @eval .shown_n_help()
NULL

#' @name authorship_joiners
#' @rdname authorship_joiners
#' @eval .shown_n_help()
NULL

#' @name authorship_lotka
#' @rdname authorship_lotka
#' @eval .shown_n_help()
NULL

#' @name authorship_order
#' @rdname authorship_order
#' @eval .shown_n_help()
NULL

#' @name authorship_survival
#' @rdname authorship_survival
#' @eval .shown_n_help()
NULL

#' @name authorship_turnover
#' @rdname authorship_turnover
#' @eval .shown_n_help()
NULL

#' @name citation_disruption
#' @rdname citation_disruption
#' @eval .shown_n_help()
NULL

#' @name citation_local
#' @rdname citation_local
#' @eval .shown_n_help()
NULL

#' @name citation_percentiles
#' @rdname citation_percentiles
#' @eval .shown_n_help()
NULL

#' @name data_completeness
#' @rdname data_completeness
#' @eval .shown_n_help()
NULL

#' @name field_growth
#' @rdname field_growth
#' @eval .shown_n_help()
NULL

#' @name field_lifecycle
#' @rdname field_lifecycle
#' @eval .shown_n_help()
NULL

#' @name field_trends
#' @rdname field_trends
#' @eval .shown_n_help()
NULL

#' @name gender_authorship
#' @rdname gender_authorship
#' @eval .shown_n_help()
NULL

#' @name gender_homophily
#' @rdname gender_homophily
#' @eval .shown_n_help()
NULL

#' @name keyword_concentration
#' @rdname keyword_concentration
#' @eval .shown_n_help()
NULL

#' @name keyword_distribution
#' @rdname keyword_distribution
#' @eval .shown_n_help()
NULL

#' @name keyword_thresholds
#' @rdname keyword_thresholds
#' @eval .shown_n_help()
NULL

#' @name paper_novelty
#' @rdname paper_novelty
#' @eval .shown_n_help()
NULL

#' @name reference_age
#' @rdname reference_age
#' @eval .shown_n_help()
NULL

#' @name reference_concentration
#' @rdname reference_concentration
#' @eval .shown_n_help()
NULL

#' @name reference_survival
#' @rdname reference_survival
#' @eval .shown_n_help()
NULL

#' @name reference_years
#' @rdname reference_years
#' @eval .shown_n_help()
NULL

#' @name team_impact
#' @rdname team_impact
#' @eval .shown_n_help()
NULL

#' @name theme_structure
#' @rdname theme_structure
#' @eval .shown_n_help()
NULL

# ---- the years: `drop` wherever `span` is, and both on the verbs that clean or reshape the papers -----------

# `data` without the papers of the years `drop`: a bibliography by its `year` (or `PY`), the table of
# reference_read() by the year of the citing paper. A paper without a year is kept: it is of none of the years.
.bb_drop <- function(data, drop, year = NULL) {
  if (is.null(drop)) return(data)
  # Whole, finite years, as the years of the papers are: an infinite or fractional year is the year of no paper.
  if (!(is.numeric(drop) && length(drop) >= 1L && all(is.finite(drop)) && all(drop == round(drop)))) {
    .bad_input("`drop` must be years, such as 2026 or c(2020, 2021)")
  }
  table <- if (.rf_is_table(data)) .bb_main(data) else data
  if (!is.data.frame(table)) .bad_input("`drop` needs the papers as a data frame, or the table of reference_read()")
  column <- .bb_drop_column(table, .rf_is_table(data), year)
  kept <- !(.bb_number(table[[column]]) %in% drop)
  if (!any(kept)) .bad_input(sprintf("no paper is left once %s is dropped", paste(drop, collapse = ", ")))
  if (all(kept)) return(data)
  if (.rf_is_table(data)) return(.bb_with_main(data, \(rows) rows[kept, , drop = FALSE]))
  data[kept, , drop = FALSE]
}

# The column the years of `drop` are read in: the year of the citing paper in a table of references; in the
# papers, the column the verb reads its years in (`year`, when the verb has that argument), so that `drop` and
# `span` choose among the same years. `"PY"` and `"year"` are one column under its two names.
.bb_drop_column <- function(table, references, year = NULL) {
  if (references) return("citing_year")
  named <- !is.null(year) && is.character(year) && length(year) == 1L && !is.na(year)
  if (named && year %in% names(table)) return(year)
  if (named && !(year %in% c("PY", "year"))) .bad_input(sprintf("`drop` needs the years of the papers, and the data has no `%s`", year))
  column <- intersect(c("year", "PY"), names(table))
  if (length(column) == 0L) .bad_input("`drop` needs the year of the papers, and the data has no `year`")
  column[[1L]]
}

# `data` with the papers of `span` alone, for a verb that has no `span` of its own.
.bb_span_first <- function(data, span) {
  if (is.null(span)) return(data)
  if (.rf_is_table(data)) return(.bb_with_main(data, \(rows) .bb_span(rows, span, year = "citing_year")))
  if (!is.data.frame(data)) .bad_input("`span` needs the papers as a data frame, or the table of reference_read()")
  .bb_span(data, span, year = if ("year" %in% names(data)) "year" else "PY")
}

# A verb with `drop`, and with `span` when it has none (`adds_span`): the papers of those years are taken out of
# `data` (and of `cited`, the references read apart) before the verb sees them, so the result is that of the same
# call on the papers left. Every other argument goes to the verb as the user wrote it.
.with_years <- function(inner, adds_span = FALSE) {
  has_cited <- "cited" %in% names(formals(inner))
  has_year <- "year" %in% names(formals(inner))
  outer <- function() {
    frame <- parent.frame()
    call <- match.call()
    # `data`, `drop` and `span` are formals given to this function below.
    years <- get("drop", inherits = FALSE)
    span_first <- if (adds_span) get("span", inherits = FALSE)
    if (is.null(years) && is.null(span_first)) {
      call$drop <- NULL
      if (adds_span) call$span <- NULL
      return(.forward(call, inner, frame))
    }
    papers <- .bb_drop(.bb_span_first(get("data", inherits = FALSE), span_first), years,
                       if (has_year) get("year", inherits = FALSE))
    call$drop <- NULL
    if (adds_span) call$span <- NULL
    if (has_cited && !is.null(get("cited", inherits = FALSE))) {
      call$cited <- .bb_drop(.bb_span_first(get("cited", inherits = FALSE), span_first), years)
    }
    .forward(call, inner, frame, data = papers)
  }
  given <- formals(inner)
  added <- c(if (adds_span) alist(span = NULL), alist(drop = NULL))
  # Last, after any `...`: they are given by name, and what a call gives by position goes where it went.
  formals(outer) <- c(given, added)
  outer
}

# Every verb of the package that reads `data` and has `span` takes `drop` beside it.
.spanned <- Filter(\(name) {
  held <- get(name, envir = environment(.subject))
  is.function(held) && !startsWith(name, ".") && identical(names(formals(held))[1L], "data") &&
    "span" %in% names(formals(held)) && !("drop" %in% names(formals(held)))
}, setdiff(ls(environment(.subject)), names(.subjects)))
list2env(stats::setNames(lapply(.spanned, \(name) .with_years(get(name, envir = environment(.subject)))), .spanned),
         envir = environment(.subject))

# The verbs that clean, list or reshape the papers take both: they work on the papers of the years asked for.
.cleaners <- c("author_clean", "country_extract", "data_clean", "data_deduplicate", "data_duplicates", "data_long",
               "data_replace", "data_bibliometrix", "data_bibnets", "gender_infer", "institution_clean",
               "institution_list", "institution_merge", "keyword_clean", "keyword_extract", "keyword_merge",
               "reference_clean", "reference_list", "reference_resolve", "review_suggest")
list2env(stats::setNames(lapply(.cleaners, \(name) .with_years(get(name, envir = environment(.subject)), adds_span = TRUE)),
                         .cleaners), envir = environment(.subject))

# ---- every analysis takes `plot` and `n` -----------------------------------------------------

.analyses <- unique(c(
  unlist(lapply(.subjects, \(entry) paste0(entry$prefix, "_", c(entry$core, entry$more))), use.names = FALSE),
  "type_descriptives", "type_trends", "type_distribution", "type_concentration", "type_thresholds", "type_timing",
  "keyword_cooccurrence", "author_cooccurrence", "source_cooccurrence", "country_cooccurrence",
  "institution_cooccurrence", "type_cooccurrence", "team_impact", "paper_novelty", "gender_authorship", "gender_descriptives",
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
  data_search = "data_subset",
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
  result_get = "get_results", export_table = "result_format", get_key = "key_get", set_key = "key_set",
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
# The arguments of an earlier name that have a new name under the present one.
.earlier_moved <- list(data_search = c(terms = "search", all = "include", exclude = "remove"))
.earlier <- function(old, new) {
  force(old)
  force(new)
  said <- if (new %in% names(.earlier_shared)) .earlier_shared[[new]] else paste0(new, "()")
  function(...) {
    now <- get(new, envir = environment(.renamed), mode = "function")
    if (old %in% names(.earlier_moved)) {
      # An argument that has a new name too goes on under it.
      given <- list(...)
      moved <- .earlier_moved[[old]]
      names(given)[names(given) %in% names(moved)] <- moved[names(given)[names(given) %in% names(moved)]]
      .renamed(old, said)
      return(do.call(now, given))
    }
    translated <- new %in% names(.earlier_what) && "what" %in% ...names()
    # An earlier `what` is checked before anything else: a call that is refused is not a call to move.
    given <- if (translated) .earlier_given(list(...), .earlier_what[[new]], old)
    .renamed(old, said)
    if (translated) do.call(now, given) else now(...)
  }
}

# The argument that took the place of `what` in a function that had it, so that a call by the earlier name still runs.
.earlier_what <- c(theme_map = "plus", theme_evolution = "plus", vocabulary_trends = "plus", citation_normalised = "by",
                   figure_network = "network", data_long = "field", data_wide = "field", data_descriptives = "fields")

# The two vocabularies the earlier `what` of a function chose between, where `plus` now does.
.earlier_vocabularies <- c("keywords", "keywords_plus")

# The arguments of a call by an earlier name, its `what` under the present name `now`. `what` beside the present
# name, or given twice, is refused. Where `plus` took its place, `what` must be one of the two vocabularies it
# chose between, read as match.arg() read it (the start of a name is enough when it is the start of one only):
# any other value is refused, not read as the author keywords. Elsewhere the value goes on as it is, and the
# function checks it as its own argument.
.earlier_given <- function(given, now, old = NULL) {
  named <- names(given) == "what"
  of <- if (is.null(old)) "" else sprintf(" of %s()", old)
  if (sum(named) > 1L) .bad_input(sprintf("`what`%s is given more than once", of))
  if (now %in% names(given)) {
    .bad_input(sprintf("`what`%s is the earlier name of `%s`: give `%s` alone", of, now, now))
  }
  if (identical(now, "plus")) {
    value <- given[[which(named)]]
    choice <- if (is.character(value) && length(value) == 1L && !is.na(value)) pmatch(value, .earlier_vocabularies) else NA_integer_
    if (is.na(choice)) {
      shown <- if (is.character(value) && length(value) == 1L && !is.na(value)) sprintf(", not \"%s\"", value) else ""
      .bad_input(sprintf("`what`%s must be \"keywords\" or \"keywords_plus\"%s; it is now `plus`: FALSE for the author keywords, TRUE for keywords plus",
                         of, shown))
    }
    given[named] <- list(identical(.earlier_vocabularies[[choice]], "keywords_plus"))
  }
  names(given)[named] <- now
  given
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
#' | `data_search()` (to 0.4.2) | [data_subset()] |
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
#' | `save_figures()`, `export_table()` | [figure_save()], [result_format()] |
#' | `result_get()` (version 0.1.7 only) | [get_results()] |
#' | `get_key()`, `set_key()`, `remove_key()`, `keys()` | [key_get()], [key_set()], [key_remove()], [key_list()] |
#'
#' The earlier `countries()` has no alias: `countries()` is now the subject
#' that runs the analyses of countries, and what it gave is
#' [country_collaboration()].
#'
#' @param ... The arguments of the function under its present name. The
#'   earlier `what` of a function that had it is still read, as the argument
#'   that took its place: for `keyword_status()`, `thematic_map()` and
#'   `thematic_evolution()` it must be `"keywords"` or `"keywords_plus"`.
#' @return What the function under its present name returns.
#'
#'   Raises `scientometrics_bad_input` for an earlier `what` that is not one
#'   of its choices, and for `what` given beside the argument that took its
#'   place.
#' @name renamed
#' @aliases read_data read_formats data_search clean_data stack_sources filter_years replace_data duplicates remove_duplicates as_tidy as_bibliometrix from_bibnets to_long to_wide completeness analysis clean_authors dominance_factor author_status collaboration fit_lotka author_turnover author_survival author_joiners author_order infer_gender author_gender clean_keywords extract_keywords keywords_merge keyword_status thematic_map thematic_evolution conceptual_structure suggest_merges review_sheet review_report ask_ai clean_references reference_table list_references match_references cited_references reference_years_by_period cited normalized_citations disruption_index local_citations_of historiograph_of novelty_index fit_bradford extract_countries clean_institutions institutions_merge list_institutions field_status growth life_cycle coupling_map analyse_networks plot_bands plot_bar plot_map plot_network plot_alluvial plot_treemap plot_marimekko plot_waffle save_figures result_get export_table get_key set_key remove_key keys describe frequencies trends distribution concentration thresholds combinations cooccurrence trend_topics hindex
#' @rawNamespace export(read_data, read_formats, clean_data, stack_sources, filter_years, replace_data, duplicates)
#' @rawNamespace export(data_search)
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
#' @rawNamespace export(plot_treemap, plot_marimekko, plot_waffle, save_figures, result_get, export_table)
#' @rawNamespace export(get_key, set_key, remove_key, keys, describe, frequencies, trends, distribution)
#' @rawNamespace export(concentration, thresholds, combinations, cooccurrence, trend_topics, hindex)
NULL

# The tables of a result of several analyses: the main table of each; of one, its main table or another.
.bundle_get <- function(x, analysis, measure, table) {
  held <- unclass(x)
  attributes(held) <- list(names = names(x))
  main <- \(one) if (inherits(one, "scientometrics_result")) .bb_tables(one)[[1L]] else .bb_as_table(one)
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
  get_results(one, analysis = table %||% names(.bb_tables(one))[1L], measure = measure)
}

# ---- fun(): what can be done with a result (a helper for the time being) ------------------------

# The calls that take the tables and draw the figures of one result, as rows `does` and `call`.
.fun_result <- function(x, name, within = NULL) {
  taken <- \(...) {
    given <- c(...)
    sprintf("get_results(%s)", paste(c(name, sprintf("%s = \"%s\"", names(given), given)), collapse = ", "))
  }
  tables <- .bb_tables(x)
  held <- names(tables)
  chosen <- \(table) if (is.null(within)) c(analysis = table) else c(analysis = within, table = table)
  first <- if (is.null(within)) taken() else taken(analysis = within)
  rows <- data.frame(does = sprintf("table \"%s\"", held),
                     call = c(first, vapply(held[-1L], \(table) taken(chosen(table)), character(1), USE.NAMES = FALSE)),
                     stringsAsFactors = FALSE)
  indicators <- unique(unlist(lapply(tables, \(table) if ("indicator" %in% names(table)) as.character(table$indicator))))
  if (length(indicators) > 0L && is.null(within)) {
    rows <- rbind(rows, data.frame(does = sprintf("one of its %d indicators", length(indicators)),
                                   call = taken(analysis = held[1L], measure = indicators[1L]), stringsAsFactors = FALSE))
  }
  # Figures are drawn from the result itself: for one analysis of several, its own function gives that result.
  if (!is.null(within) || !inherits(x, "scientometrics_result")) return(rows)
  figures <- c(if (.has_figure(x)) sprintf("plot(%s)", name), sprintf("figure_%s(%s)", .figures_of(x), name))
  if (length(figures) == 0L) return(rows)
  rbind(rows, data.frame(does = c(if (.has_figure(x)) "its figure", sprintf("figure: %s", .figures_of(x))),
                         call = figures, stringsAsFactors = FALSE))
}

#' fun(): what can be done with a result
#'
#' @description
#' A helper for the time being, which will be removed in a later version.
#' `fun(x)` prints, for any result of the package, the tables it holds and
#' the figures that apply to it, each with the call that gives it, written
#' with the name of your object so that it can be copied and run. `fun()`
#' alone lists the subjects and their analyses.
#'
#' @param x A result of the package: of a subject such as [authors()], of an
#'   analysis such as [keyword_trends()], or of [networks()]. Without it, the
#'   subjects are listed.
#'
#' @return A data frame, invisibly, with one row per thing that can be done:
#'   `does` (a table, an indicator or a figure) and `call` (the call that
#'   gives it). Without `x`: `subject`, `analysis`, `run_by` and `call`.
#'   Raises `scientometrics_bad_input` when `x` is not a result of the package.
#'
#' @examples
#' papers <- data.frame(
#'   PY = rep(2018:2022, each = 4),
#'   AU = rep(c("KIM J; LEE A", "LEE A", "CHO M; KIM J", "PARK S"), 5),
#'   DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
#'          "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
#'          "AI", "AI", "AI", "AI; LMS")
#' )
#' topics <- keyword_trends(papers, n = 3)
#' fun(topics)
#' found <- keywords(papers)
#' fun(found)
#' fun()
#' @seealso [get_results()] for the tables.
#' @export
fun <- function(x) {
  if (missing(x)) {
    listed <- do.call(rbind, lapply(names(.subjects), \(subject) {
      entry <- .subjects[[subject]]
      words <- c(entry$core, entry$more)
      data.frame(subject = subject, analysis = words,
                 run_by = rep(c("core", "all"), c(length(entry$core), length(entry$more))),
                 call = sprintf("%s_%s(data)", entry$prefix, words), stringsAsFactors = FALSE)
    }))
    invisible(lapply(names(.subjects), \(subject) {
      entry <- .subjects[[subject]]
      cat(sprintf("%s(data)\n  core: %s\n", subject, paste(entry$core, collapse = ", ")))
      if (length(entry$more) > 0L) cat(sprintf("  all adds: %s\n", paste(entry$more, collapse = ", ")))
    }))
    cat("\nOne analysis: authors(data, analysis = \"trends\") or author_trends(data). Figures: plot = TRUE.\n")
    return(invisible(listed))
  }
  asked <- substitute(x)
  name <- if (is.symbol(asked)) as.character(asked) else "x"
  rows <- if (inherits(x, "scientometrics_bundle")) {
    parts <- unclass(x)
    attributes(parts) <- list(names = names(x))
    do.call(rbind, c(Map(\(part, analysis) {
      inside <- if (inherits(part, c("scientometrics_result", "scientometrics_network", "scientometrics_tables"))) {
        .fun_result(part, name, within = analysis)
      } else {
        data.frame(does = "table", call = sprintf("get_results(%s, analysis = \"%s\")", name, analysis),
                   stringsAsFactors = FALSE)
      }
      inside$does <- sprintf("%s: %s", analysis, inside$does)
      inside
    }, parts, names(parts)), list(make.row.names = FALSE)))
  } else {
    .fun_result(x, name)
  }
  cat(sprintf("%-*s  %s\n", max(nchar(rows$does)), rows$does, rows$call), sep = "")
  if (inherits(x, "scientometrics_bundle")) {
    cat(sprintf("Figures: %s(data, plot = TRUE), or the function of one analysis and fun() of its result\n",
                attr(x, "subject")))
  }
  invisible(rows)
}
