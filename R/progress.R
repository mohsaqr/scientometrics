# ---- the progress of a long job, said only when asked: verbose = TRUE ------------------------------------------
#
# One way for every function. Each line is a message of class `scientometrics_progress` (suppressMessages() hides
# it), and a job says little: a part of the work is said at each tenth of it, never in its first two seconds, with
# what is done, of how many, and about how long is left; the job ends with one line of how long it took. A job of
# a second or two says only that line.
#
#   progress <- .bb_progress("data_clean", verbose)
#   progress$stage("the references", total = nrow(data), unit = "papers")
#   ... progress$tick(done) after each block ...
#   progress$done()
#
# A function whose work is one vectorised call has no parts to count: it says its stages (each said only once the
# job has run two seconds) and the end.

.bb_check_verbose <- function(verbose) {
  if (!(isTRUE(verbose) || isFALSE(verbose))) .bad_input("`verbose` must be TRUE or FALSE")
  invisible(verbose)
}

.bb_say <- function(text) {
  message(structure(class = c("scientometrics_progress", "message", "condition"),
                    list(message = paste0(text, "\n"), call = NULL)))
}

# A count as it is read: 200,000, never 2e+05.
.bb_whole_number <- function(x) format(round(x), big.mark = ",", scientific = FALSE, trim = TRUE)

# A length of time as it is read: seconds under a minute, minutes under an hour, then hours.
.bb_duration <- function(seconds) {
  if (seconds < 59.5) return(sprintf("%.0f s", seconds))
  if (seconds < 3570) return(sprintf("%.1f min", seconds / 60))
  sprintf("%.1f h", seconds / 3600)
}

.bb_progress <- function(caller, verbose, quiet_for = 2) {
  .bb_check_verbose(verbose)
  clock <- \() proc.time()[["elapsed"]]
  started <- clock()
  state <- new.env(parent = emptyenv())
  state$name <- NULL
  state$total <- 0
  state$unit <- ""
  state$began <- started
  state$shown <- 0L
  stage <- \(name = NULL, total = NULL, unit = "records") {
    state$name <- name
    state$total <- if (is.null(total)) 0 else as.numeric(total)
    state$unit <- unit
    state$began <- clock()
    state$shown <- 0L
    # A stage with no parts to count is said once the job has run long enough to be worth saying.
    if (verbose && state$total == 0 && !is.null(name) && state$began - started >= quiet_for) {
      .bb_say(sprintf("%s: %s (%s so far)", caller, name, .bb_duration(state$began - started)))
    }
    invisible(NULL)
  }
  tick <- \(done) {
    if (!verbose || state$total <= 0) return(invisible(NULL))
    tenth <- floor(10 * done / state$total)
    spent <- clock() - state$began
    # A tenth is said once, the last (all done) is left to done(), and nothing in the first seconds.
    if (tenth <= state$shown || tenth >= 10L || spent < quiet_for || done <= 0) return(invisible(NULL))
    state$shown <- tenth
    left <- spent / done * (state$total - done)
    .bb_say(sprintf("%s: %s%.0f%% (%s of %s %s), about %s left", caller,
                    if (is.null(state$name)) "" else paste0(state$name, ", "), 100 * done / state$total,
                    .bb_whole_number(done), .bb_whole_number(state$total), state$unit, .bb_duration(left)))
    invisible(NULL)
  }
  done <- \() {
    if (verbose) .bb_say(sprintf("%s: done in %s", caller, .bb_duration(clock() - started)))
    invisible(NULL)
  }
  list(stage = stage, tick = tick, done = done)
}

# lapply() over `items`, saying the part done after each, with the names lapply() keeps. `unit` names what is
# counted.
.bb_each <- function(items, work, progress, unit = "parts", name = NULL) {
  progress$stage(name, total = length(items), unit = unit)
  done <- lapply(seq_along(items), \(at) {
    result <- work(items[[at]])
    progress$tick(at)
    result
  })
  names(done) <- names(items)
  done
}

# `value`, once the end of the job is said: the last step of a function, `result |> .bb_done(progress)`. Said
# only when the work has come this far, so a job that fails says no end.
.bb_done <- function(value, progress) {
  progress$done()
  value
}

# The name of the function of one subject that an engine shared by the subjects runs as, for what it says:
# "author_concentration" for the authors. Without a field, the word alone.
.bb_verb_of <- function(what, word) {
  prefixes <- c(keywords = "keyword", keywords_plus = "keyword", authors = "author", sources = "source",
                countries = "country", institutions = "institution", document_types = "type")
  if (is.character(what) && length(what) == 1L && what %in% names(prefixes)) paste0(prefixes[[what]], "_", word) else word
}
