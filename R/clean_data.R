# ---- the basic cleaning of a bibliography, in one call -----------------------------

# The steps, in the order they run: what each needs in the data, what it does, and how
# what it changed is counted. Each runs its verb at the verb's own conservative default,
# and looks for no further pairs to propose (`find = "none"`): that is the work of the
# verb itself, with a decisions sheet.
.cl_steps <- list(
  duplicates = list(needs = character(), run = \(papers, verbose) .cl_duplicates(papers, verbose),
                    changed = \(before, after) nrow(before) - nrow(after), unit = "records removed",
                    says = "duplicates removed: %s"),
  countries = list(needs = "addresses", run = \(papers, verbose) country_extract(papers, verbose = verbose),
                   changed = \(before, after) sum(!is.na(after$country)), unit = "papers given a country",
                   says = "countries found in %s"),
  authors = list(needs = "authors", run = \(papers, verbose) author_clean(papers, find = "none", verbose = verbose),
                 changed = \(before, after) .cl_differ(before$authors, after$authors), unit = "papers with a name rewritten",
                 says = "author names unified in %s"),
  keywords = list(needs = "keywords", run = \(papers, verbose) keyword_clean(papers, find = "none", verbose = verbose),
                  changed = \(before, after) .cl_differ(before$keywords, after$keywords),
                  unit = "papers with a keyword rewritten", says = "keywords unified in %s"),
  institutions = list(needs = "addresses", run = \(papers, verbose) institution_clean(papers, find = "none", verbose = verbose),
                      changed = \(before, after) sum(!is.na(after$institutions)), unit = "papers given an institution",
                      says = "institutions found in %s"),
  references = list(needs = "references", run = \(papers, verbose) reference_clean(papers, find = "none", verbose = verbose),
                    changed = \(before, after) .cl_differ(before$references, after$references),
                    unit = "papers with a reference rewritten", says = "references unified in %s")
)

# The repeated records, in three passes, each only where the data has what it needs: the id of the source,
# which data_deduplicate() reads within the database of the record, never across two databases;
# then the same DOI with a title that is not different; then the same title, year, first author and first
# 50 words of the abstract. A pass says how many records it removed.
.cl_duplicates <- function(papers, verbose = FALSE) {
  rules <- c(if ("source_id" %in% names(papers)) "id", if (all(c("doi", "title") %in% names(papers))) "doi",
             if (all(c("title", "year", "authors", "abstract") %in% names(papers))) "abstract")
  if (length(rules) == 0L) {
    message("no pass could run: the data has no `source_id`, no `doi` with `title`, and no `abstract`")
    return(papers)
  }
  data_deduplicate(papers, rules = rules, output = "data", verbose = verbose)
}

# How many cells of a column are not what they were (a value where there was none counts, and the reverse).
.cl_differ <- function(before, after) {
  sum(is.na(before) != is.na(after) | (!is.na(before) & !is.na(after) & before != after))
}

#' Run the safe cleaning steps of a bibliography in one call
#'
#' @description
#' `data_clean()` runs the cleaning steps that are safe to run without
#' looking, in order, each at its conservative default, and says what each
#' one did: repeated records removed, the country of each author read from
#' the addresses, and the names of authors, the keywords and the
#' institutions written one way where they differ only in how they are
#' typed. It is the first step after [data_read()]; the merges that need a
#' judgement are left to the cleaning verbs run one by one.
#'
#' @details
#' Each step is a verb of the package, run as that verb runs by default,
#' and can be switched off:
#'
#' * `duplicates`: [data_deduplicate()], in three passes. A record is
#'   removed when it has the id the source gave to another record of the
#'   same database (`source_id`: the EID of Scopus), which is that record
#'   exported twice; the same id in two databases is two records. Then when it has the DOI of another whose title is not different; then
#'   when it has the title, the year, the first author and the first 50
#'   words of the abstract of another. Of each group the record with most
#'   fields filled is kept. A title and a year alone remove nothing: a
#'   paper published in parts, and every "Editorial", share them.
#' * `countries`: [country_extract()]. Adds `country`, one entry per
#'   author, and `corresponding_country`, read from the addresses. The
#'   countries a database states author by author are kept: a record of
#'   the OpenAlex API names the countries of each author and flags the
#'   corresponding author, and the addresses are read only for its papers
#'   without a country.
#'   `country_source` and `corresponding_country_inferred` say, paper by
#'   paper, where each comes from. To read every paper's addresses instead,
#'   run `country_extract(replace = TRUE)` yourself.
#' * `authors`: [author_clean()]. Names that differ only by capitals,
#'   spacing or accents are one name.
#' * `keywords`: [keyword_clean()]. Keywords that differ only by capitals
#'   or spacing are one keyword, written in capitals.
#' * `institutions`: [institution_clean()]. Adds `institutions`, read
#'   from the addresses.
#' * `references`: [reference_clean()]. Off by default: it is slow on a
#'   large corpus.
#'
#' Nothing beyond that is merged. Spellings, word order, plurals, initials
#' and anything else that needs a judgement are not touched here: each of
#' those verbs proposes them in a decisions sheet when it is run by
#' itself. A step whose column the data does not have is left out, and
#' said. The columns a step rewrites keep what they held under a name
#' ending in `_original`, as the verbs do. The gender of authors is an
#' inference and not a cleaning: see [gender_infer()].
#'
#' The steps run in the order of the list above; each takes the papers the
#' step before it left. The verbs' own messages are kept in the report
#' (`said`), and one message at the end says what each step did, each count
#' with its share of the papers the step was given.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a
#'   bibliometrix data frame.
#' @param duplicates,countries,authors,keywords,institutions,references
#'   `TRUE` or `FALSE`: run the step. Default `TRUE` for all but
#'   `references`.
#' @param output `"data"` (default): the cleaned bibliography. `"report"`:
#'   the table of what each step did, without the data.
#' @param verbose `TRUE` or `FALSE`: report the progress of the work, at most
#'   once a tenth, with the time left; each step reports its own. Default
#'   `FALSE`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return With `output = "data"`, the cleaned bibliography: a base
#'   `data.frame` as [data_tidy()] returns it, one row per paper that remains,
#'   with the columns the steps added. With `output = "report"`, a base
#'   `data.frame` with one row per step, in the order they run: `step`,
#'   `run` (`FALSE` for a step switched off or left out), `papers_before`,
#'   `papers_after`, `changed` (records removed, papers given a country or
#'   an institution, or papers with a value rewritten; `NA` for a step that
#'   did not run), `unit` (what `changed` counts), `seconds` (the time the
#'   step took) and `said` (what the step said, or why it was left out).
#'   Raises `scientometrics_bad_input` for a bad `data` or a switch that is
#'   not `TRUE` or `FALSE`; an `output` outside the two is refused with
#'   `scientometrics_bad_input`. An error in a step is
#'   the error of its verb.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   authors = c("Maria Silva; John Smith", "MARIA SILVA", "Maria Silva; John Smith"),
#'   keywords = c("Learning analytics; MOOC", "learning  analytics", "Learning analytics; MOOC"),
#'   title = c("A study", "Another study", "A study"), year = c(2020, 2021, 2020),
#'   doi = c("10.1/a", "10.1/b", "10.1/a")
#' ))
#' data_clean(papers)
#' data_clean(papers, output = "report")
#' @seealso [author_clean()], [keyword_clean()], [institution_clean()],
#'   [reference_clean()], [data_deduplicate()] and [country_extract()],
#'   the steps; [data_duplicates()] to see repeated records before removing them;
#'   [data_replace()] to apply a review sheet.
#' @export
data_clean <- function(data, duplicates = TRUE, countries = TRUE, authors = TRUE, keywords = TRUE, institutions = TRUE,
                       references = FALSE, output = c("data", "report"), verbose = FALSE) {
  progress <- .bb_progress("data_clean", verbose)
  output <- .bb_arg(output)
  asked <- list(duplicates = duplicates, countries = countries, authors = authors, keywords = keywords,
                institutions = institutions, references = references)
  switches <- vapply(asked, \(value) isTRUE(value) || isFALSE(value), logical(1))
  if (!all(switches)) {
    .bad_input(sprintf("%s must be TRUE or FALSE", paste(sprintf("`%s`", names(asked)[!switches]), collapse = ", ")))
  }
  papers <- data_tidy(data)
  # One step: the papers as they are now go in, the papers as it leaves them and its line of the report come out.
  one <- \(state, step) {
    about <- .cl_steps[[step]]
    before <- state$papers
    absent <- setdiff(about$needs, names(before))
    left_out <- if (!asked[[step]]) "switched off" else if (length(absent)) sprintf("left out: the data has no `%s`", absent[[1L]])
    line <- \(run, after, changed, seconds, said) {
      data.frame(step = step, run = run, papers_before = nrow(before), papers_after = nrow(after), changed = changed,
                 unit = about$unit, seconds = seconds, said = said, stringsAsFactors = FALSE)
    }
    if (!is.null(left_out)) {
      if (asked[[step]]) message(sprintf("data_clean: %s: %s", step, left_out))
      return(list(papers = before, report = rbind(state$report, line(FALSE, before, NA_real_, NA_real_, left_out))))
    }
    said <- character()
    # What a step says of its result goes in the report; the progress of its work, asked for, is said as it comes.
    seconds <- system.time(after <- withCallingHandlers(about$run(before, verbose), message = \(m) {
      if (inherits(m, "scientometrics_progress")) return(invisible(NULL))
      said <<- c(said, sub("\n$", "", conditionMessage(m)))
      invokeRestart("muffleMessage")
    }))[["elapsed"]]
    changed <- about$changed(before, after)
    list(papers = after, report = rbind(state$report, line(TRUE, after, changed, seconds, paste(said, collapse = " | "))))
  }
  done <- Reduce(one, names(.cl_steps), list(papers = papers, report = NULL))
  rownames(done$report) <- NULL
  # One message, a line for every step that ran: what it did.
  ran <- done$report[done$report$run, , drop = FALSE]
  if (nrow(ran) > 0L) {
    # Each count with its share of the papers the step was given.
    did <- vapply(seq_len(nrow(ran)), \(i) sprintf(.cl_steps[[ran$step[i]]]$says,
                                                   .bb_count_share(ran$changed[i], ran$papers_before[i])), character(1))
    message(sprintf("data_clean: %s papers\n%s", .bb_counted(nrow(done$papers)), paste0("  ", did, collapse = "\n")))
  }
  progress$done()
  if (output == "report") return(done$report)
  done$papers
}
