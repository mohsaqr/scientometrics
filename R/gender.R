# ---- the gender of authors, read from their given names ---------------------------
#
# What is read is how a given name is usually registered, not who the person
# is: a binary ascription by name, right for most names and wrong for some,
# and wrong more often for names from some parts of the world than others. It
# is for shares over many authors, with the share left unassigned beside them.

# The first given name of each author as it is written, and whether it is a
# name or only initials. The given names are found as .au_given() finds them,
# in the letters as written: "Smith, JM" and "Smith, AL" (the short form of
# the Web of Science, initials without stops) are initials, which a name in
# capitals throughout ("SMITH, AL") cannot be told to be.
.gd_given <- function(authors) {
  raw <- trimws(gsub("[[:space:]]+", " ", as.character(authors)))
  part <- ifelse(grepl(",", raw, fixed = TRUE), trimws(sub("^[^,]*,", "", raw)),
                 ifelse(.au_short_form(raw), trimws(sub("^.*[[:space:]]+", "", raw)),
                        ifelse(grepl("[[:space:]]", raw), trimws(sub("[[:space:]]+[^[:space:]]+$", "", raw)), "")))
  given <- sub("[[:space:]].*$", "", part)
  letters_only <- gsub("[^[:alpha:]]", "", given)
  run_of_capitals <- raw != toupper(raw) & given == toupper(given) & nchar(letters_only) <= 3L
  initials <- nchar(letters_only) <= 1L | grepl(".", given, fixed = TRUE) | run_of_capitals
  list(name = toupper(gsub("[^[:alpha:]-]", "", given)), full = !initials)
}

# Whether an author is a group, not a person: "The EUGenMed", "Cardiovascular Clinical Study Group", "PISA
# Consortium". A group has no given name to read; read as one, "The" would be a man.
.gd_group_words <- paste0("\\b(group|groups|consortium|consortia|collaboration|collaborative|collaborators|team|network|",
                          "committee|investigators|society|association|initiative|council|alliance|project|institute|",
                          "organi[sz]ation|study|studies|working party|task force)\\b")
.gd_is_group <- function(authors) {
  written <- trimws(as.character(authors))
  !is.na(written) & (grepl(.gd_group_words, written, ignore.case = TRUE, perl = TRUE) | grepl("^the[[:space:]]", written, ignore.case = TRUE))
}

# Given names looked up in the United States Social Security records of
# 1932 to 2012 (the gender package): `name`, `gender` (the more frequent),
# `probability` (its share of the registrations). A name not in the records
# has no row.
.gd_names <- function(names) {
  .bb_needs_package("gender", "method = \"names\"")
  if (!requireNamespace("genderdata", quietly = TRUE)) {
    stop(errorCondition(paste("method = \"names\" needs the genderdata package, which is not on CRAN:",
                              "install.packages(\"genderdata\", repos = \"https://mohsaqr.r-universe.dev\")"),
                        class = "scientometrics_missing_package", call = NULL))
  }
  if (length(names) == 0L) return(data.frame(name = character(), gender = character(), probability = numeric()))
  found <- as.data.frame(gender::gender(tolower(names), method = "ssa"))
  data.frame(name = toupper(found$name), gender = ifelse(found$proportion_female >= found$proportion_male, "female", "male"),
             probability = pmax(found$proportion_female, found$proportion_male), stringsAsFactors = FALSE)
}

.gd_system_prompt <- paste0(
  "You are given the names of authors of research papers, one per line, each with an id. ",
  "For each, say which gender the given name most likely indicates: \"female\" or \"male\". ",
  "Use the family name to judge the language or country the name comes from ",
  "(Andrea is a man's name in Italy and a woman's in Germany). ",
  "Answer \"unknown\" when the name is used for both, when only initials are given, or when you cannot tell; ",
  "do not guess. Give `confidence` from 0 to 1: the probability that your answer is right. ",
  "Reply with a JSON array and nothing else, one object per name: ",
  "[{\"id\": 1, \"gender\": \"female\", \"confidence\": 0.97}]")

.gd_user_prompt <- function(ids, authors) paste(sprintf("id %d: %s", ids, authors), collapse = "\n")

# The model's answer for a batch: `id`, `gender`, `probability`; an id without a readable answer has no row.
.gd_parse <- function(text, ids) {
  none <- data.frame(id = integer(), gender = character(), probability = numeric(), stringsAsFactors = FALSE)
  json <- regmatches(text, regexpr("(?s)\\[.*\\]", text, perl = TRUE))
  if (length(json) == 0L) return(none)
  # A reply that is not the JSON asked for is an expected failure of a model: its names stay unanswered, and are counted.
  parsed <- tryCatch(jsonlite::fromJSON(json, simplifyVector = TRUE), error = \(e) NULL)
  if (!is.data.frame(parsed) || !all(c("id", "gender") %in% names(parsed))) return(none)
  id <- as.integer(.kr_as_number(parsed$id))
  gender <- tolower(trimws(as.character(parsed$gender)))
  confidence <- if ("confidence" %in% names(parsed)) .kr_as_number(parsed$confidence) else rep(NA_real_, length(id))
  confidence[!is.na(confidence) & (confidence < 0 | confidence > 1)] <- NA_real_
  ok <- id %in% ids & !duplicated(id) & gender %in% c("female", "male", "unknown")
  data.frame(id = id[ok], gender = gender[ok], probability = confidence[ok], stringsAsFactors = FALSE)
}

.gd_cache_file <- function() file.path(tools::R_user_dir("scientometrics", "cache"), "author_gender_ai.rds")

.gd_cache_columns <- c("model", "author", "gender", "probability")

.gd_cache_empty <- function() {
  data.frame(model = character(), author = character(), gender = character(), probability = numeric(),
             stringsAsFactors = FALSE)
}

# The answers kept so far. A file that cannot be read, or that does not hold the table of answers, is
# passed over with a warning that names it: its authors are asked about again and the next answers
# replace it.
.gd_cache_read <- function() {
  file <- .gd_cache_file()
  if (!file.exists(file)) return(.gd_cache_empty())
  kept <- tryCatch(readRDS(file), error = \(e) e, warning = \(w) w)
  reason <- if (inherits(kept, "condition")) conditionMessage(kept)
            else if (!is.data.frame(kept) || !all(.gd_cache_columns %in% names(kept))) "it does not hold the table of answers"
  if (is.null(reason)) return(kept)
  warning(warningCondition(
    sprintf("the cache of gender answers %s could not be read (%s) and is passed over; its authors are asked about again",
            file, reason),
    class = "scientometrics_cache_unreadable", call = NULL))
  .gd_cache_empty()
}

# The authors a model is asked about: `author`, `gender` ("female", "male" or
# "unknown") and `probability`. An answer is kept in the cache of the package,
# by model and name, and not asked for twice.
.gd_ai <- function(authors, model, key, url, provider, cache, requests = 1,
                   progress = .bb_progress("gender_infer", FALSE)) {
  asked_key <- .rp_key(authors)
  kept <- if (cache) .gd_cache_read() else .gd_cache_empty()
  # A model named, whose answers are all kept, needs no server: nothing is sent. Answers made where the package
  # cannot send a request (a model in the browser, such as Chrome's Gemini Nano) are read this way.
  whole <- !is.null(model) && is.character(model) && length(model) == 1L &&
    all(asked_key %in% kept$author[kept$model == model])
  route <- if (whole) list(model = model) else .ai_route(model, key, url, provider)
  known <- kept[kept$model == route$model & kept$author %in% asked_key, , drop = FALSE]
  todo <- which(!asked_key %in% known$author)
  if (length(known$author) > 0L) {
    message(sprintf("gender_infer: %s of %s names were answered by %s before and are read from the cache",
                    format(sum(asked_key %in% known$author), big.mark = ","), format(length(authors), big.mark = ","),
                    route$model))
  }
  answers <- list()
  if (length(todo) > 0L) {
    batches <- split(todo, ceiling(seq_along(todo) / if (route$local) 10L else 50L))
    message(sprintf("gender_infer: the names of %s authors go to %s (%s): %d request(s)",
                    format(length(todo), big.mark = ","), .ai_host(route$url), route$model, length(batches)))
    if (interactive() && !isTRUE(utils::askYesNo("Send?"))) {
      message("gender_infer: nothing was sent")
      batches <- list()
    }
    # Answers are kept as they arrive, so that a failed request loses nothing answered before it.
    state <- new.env()
    state$answers <- list()
    state$error <- NULL
    asked <- \(rows) {
      tryCatch(.gd_parse(.ai_ask(.gd_system_prompt, .gd_user_prompt(rows, authors[rows]), route$model, route$url,
                                 route$key, route$api, length(rows), route$extras), rows),
               httr2_error = \(e) e)
    }
    if (requests > 1 && length(batches) > 1L) {
      progress$stage("the model asked, several requests at once")
      # Several requests on the way at once; one that fails leaves the others their answers.
      texts <- .ai_ask_many(.gd_system_prompt, lapply(batches, \(rows) .gd_user_prompt(rows, authors[rows])),
                            route$model, route$url, route$key, route$api, lengths(batches), route$extras, requests)
      failed <- !vapply(texts, is.character, logical(1))
      state$answers <- Map(.gd_parse, texts[!failed], batches[!failed]) |> unname()
      if (any(failed)) {
        state$error <- simpleCondition(sprintf("%d of %d requests; the first: %s", sum(failed), length(texts),
                                               conditionMessage(texts[[which(failed)[1L]]])))
      }
    } else {
      # One at a time: after a request that fails no other is sent.
      .bb_each(batches, \(rows) {
        if (!is.null(state$error)) return(invisible(NULL))
        answer <- asked(rows)
        if (is.data.frame(answer)) state$answers[[length(state$answers) + 1L]] <- answer else state$error <- answer
        invisible(NULL)
      }, progress, unit = "requests", name = "the model asked")
    }
    answers <- state$answers
    if (!is.null(state$error)) {
      warning(warningCondition(sprintf("a request to %s failed (%s); the names not answered stay unassigned",
                                       .ai_host(route$url), conditionMessage(state$error)),
                               class = "scientometrics_ai_failed", call = NULL))
    }
  }
  fresh <- do.call(rbind, answers)
  new <- if (is.null(fresh) || nrow(fresh) == 0L) known[0L, ] else {
    data.frame(model = route$model, author = asked_key[fresh$id], gender = fresh$gender, probability = fresh$probability,
               stringsAsFactors = FALSE)
  }
  if (cache && nrow(new) > 0L) {
    # Written beside the file and put in its place by rename: an interrupted write leaves the earlier answers.
    .rds_publish(rbind(kept[!(kept$model == route$model & kept$author %in% new$author), , drop = FALSE], new),
                 .gd_cache_file())
  }
  all <- rbind(known, new)
  at <- match(asked_key, all$author)
  data.frame(author = authors, gender = all$gender[at], probability = all$probability[at], stringsAsFactors = FALSE)
}

# The genders someone has decided: `author` and `gender`, read whole.
.gd_known <- function(known) {
  if (is.null(known)) return(NULL)
  ok <- is.data.frame(known) && all(c("author", "gender") %in% names(known))
  if (!ok) .bad_input("`known` must be a data frame with the columns `author` and `gender`")
  gender <- tolower(trimws(as.character(known$gender)))
  if (!all(gender %in% c("female", "male") | is.na(gender))) {
    .bad_input("`gender` in `known` must be \"female\" or \"male\" (or empty)")
  }
  key <- .rp_key(as.character(known$author))
  if (anyDuplicated(key[!is.na(gender)]) > 0L) .bad_input("`known` names an author twice")
  data.frame(author = key, gender = gender, stringsAsFactors = FALSE)[!is.na(gender), , drop = FALSE]
}

# ---- comparing by gender in the other author verbs -------------------------------

.gd_levels <- c("female", "male", "unassigned")

# What a verb is asked about gender: nothing, the women alone, the men alone, or the two compared.
.gd_arg <- function(gender) {
  if (is.null(gender)) return(NULL)
  if (!(is.character(gender) && length(gender) == 1L && gender %in% c("female", "male", "compared"))) {
    .bad_input("`gender` must be \"female\", \"male\" or \"compared\"")
  }
  gender
}

# Is the result asked for one gender alone?
.gd_one <- function(gender) !is.null(gender) && gender %in% c("female", "male")

# The `gender` column is written and read with the separator of the authors, so that separator must not occur inside
# a gender label: with sep = "a", "female" would split into "fem", "le". (A separator that occurs inside an author's
# name splits that name too, which no check can tell from two authors; the documentation says so.)
.gd_sep <- function(sep) {
  .bb_one_string(sep, "sep")
  inside <- .gd_levels[grepl(sep, .gd_levels, fixed = TRUE)]
  if (length(inside) > 0L) {
    .bad_input(sprintf("`sep` (\"%s\") occurs inside the gender label \"%s\", so the `gender` column could not be read back; choose another separator",
                       sep, inside[1L]))
  }
  invisible(sep)
}

# The gender of each author, read from the `gender` column of the data, which
# gender_infer() adds: one entry per author, in the order of the authors.
# A named vector, by the name of the author as .rp_key() writes it.
.gd_map <- function(data, sep) {
  .gd_sep(sep)
  if (!"gender" %in% names(data)) .bad_input("the data has no `gender`: gender_infer() adds it")
  names_of <- strsplit(as.character(data$AU), sep, fixed = TRUE)
  genders_of <- strsplit(as.character(data$gender), sep, fixed = TRUE)
  aligned <- lengths(names_of) == lengths(genders_of) & !is.na(data$AU) & !is.na(data$gender)
  unread <- sum(!aligned & !is.na(data$AU))
  if (unread > 0L) {
    message(sprintf("gender: %s papers do not have one gender per author; their authors are read from the other papers, or are unassigned",
                    format(unread, big.mark = ",")))
  }
  author <- .rp_key(unlist(names_of[aligned], use.names = FALSE))
  gender <- tolower(trimws(unlist(genders_of[aligned], use.names = FALSE)))
  # A gender read anywhere stands before "unassigned", whatever the order of the papers.
  assigned_first <- order(!gender %in% c("female", "male"), method = "radix")
  author <- author[assigned_first]
  gender <- gender[assigned_first]
  # gender_infer() writes one gender per author everywhere; a hand-edited column can give one author two.
  given <- gender %in% c("female", "male")
  pairs <- unique(data.frame(author = author[given], gender = gender[given], stringsAsFactors = FALSE))
  conflicted <- unique(pairs$author[duplicated(pairs$author)])
  if (length(conflicted) > 0L) {
    message(sprintf("gender: %s author%s different genders on different papers (first: %s); the first one read is used",
                    format(length(conflicted), big.mark = ","), if (length(conflicted) == 1L) " has" else "s have",
                    conflicted[1L]))
  }
  first <- !duplicated(author)
  stats::setNames(gender[first], author[first])
}

# The gender of each of `authors` from that map; an author without one is
# "unassigned" and is counted as such.
.gd_groups <- function(map, authors) {
  found <- unname(map[.rp_key(authors)])
  found[is.na(found) | !found %in% c("female", "male")] <- "unassigned"
  found
}

# One table per gender that has an author, stacked under a first column `gender`.
.gd_by <- function(groups, one) {
  present <- .gd_levels[.gd_levels %in% groups]
  stacked <- do.call(rbind, lapply(present, \(level) {
    table <- one(groups == level)
    cbind(gender = rep(level, nrow(table)), table, stringsAsFactors = FALSE)
  }))
  rownames(stacked) <- NULL
  stacked
}

#' Infer the gender of authors from given names
#'
#' @description
#' `gender_infer()` assigns a gender to each author from the given name and
#' adds the column `gender` to the bibliography, one entry per author in
#' byline order. The assignment uses name registrations of the United States
#' Social Security Administration, a language model, or known genders. The
#' column is required by [gender_authorship()], [gender_descriptives()],
#' [gender_homophily()] and the argument `gender` of the author analyses.
#'
#' @section Method:
#' The given name is the text after the comma in `Family, Given`, and the text
#' before the last word otherwise. The first word of the given name is used.
#' The sources in `method` are applied in order, each to the authors still
#' unassigned.
#' * `"names"`: the registrations of 1932 to 2012, from the packages gender and
#'   genderdata. The gender is the more frequent one among the registrations
#'   of the name, and the probability is its proportion. Accents are ignored.
#'   The comparison runs locally.
#' * `"ai"`: a language model receives the full name, including the family
#'   name as an indication of the language of origin, and returns female, male
#'   or unknown with a confidence value. The names are sent to the server of
#'   the model, after confirmation in an interactive session.
#'
#' An author is assigned if the probability or confidence is at least
#' `threshold`. The default is 0.95. Thresholds down to 0.70 are in use and no value is
#' established; results under another threshold show the sensitivity.
#'
#' Genders in `known` take precedence. These authors are neither looked up nor
#' sent to a model.
#'
#' @section Limits:
#' * Inferred gender is a binary attribution from a name. Proportions are
#'   interpretable for groups of authors only.
#' * Errors are more frequent for names from East and South Asia than for
#'   European names, and are absent from all confidence intervals.
#' * Unassigned authors are not a random sample of the authors.
#'
#' @section Names without assignment:
#' The following authors remain unassigned unless listed in `known`:
#' * Initials: a single letter, an entry with a full stop, or up to three
#'   capitals in a name that is not entirely in capitals (`Smith, JM`).
#' * Groups: names with a word such as `Group`, `Consortium`, `Collaboration`,
#'   `Team`, `Network`, `Committee`, `Investigators`, `Society`, `Initiative`
#'   or `Study`, and names that begin with `The`.
#' * Names without an answer from the sources in `method`, or below `threshold`.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors.
#' @param method Sources of the assignment, in order of application: `"names"`
#'   (default), `"ai"` or both, such as `c("names", "ai")`; `NULL` uses `known`
#'   only.
#' @param threshold Minimum probability or confidence of an assignment, above
#'   0.5 and at most 1. Default 0.95.
#' @param known Data frame with the columns `author` and `gender` (`"female"`
#'   or `"male"`; missing values are ignored) for authors with a known gender,
#'   one row per author. Names are matched without regard to capitals and
#'   spacing. Default `NULL`.
#' @param model,provider,key,url For `method = "ai"`: name of the language model,
#'   such as `"gpt-5-mini"`; provider set up with [key_set()]; API key; and
#'   address of the server, such as `"http://localhost:11434/v1"`. Default
#'   `NULL`: the settings of the provider, or the service of the model.
#' @param cache Whether to store the answers of the model by model and name,
#'   and to use stored answers; `TRUE` or `FALSE`. Default `FALSE`: nothing
#'   is written. With `TRUE` the answers are kept in one file under
#'   `tools::R_user_dir("scientometrics", "cache")`; delete that file to
#'   forget them.
#' @param requests Number of simultaneous requests to the model; a positive
#'   integer. Default 1. A request contains up to 50 names, or 10 for a local
#'   model.
#' @param verbose `TRUE` or `FALSE`: report the progress of the work, at most
#'   once a tenth, with the time left. Default `FALSE`.
#' @param output Form of the result: `"data"` (default), the bibliography with
#'   the column `gender`; `"authors"`, one row per author.
#' @param sep Separator between the values of one cell. Default `";"`. The
#'   column `gender` uses the same separator, which must not occur in the
#'   labels `"female"`, `"male"` and `"unassigned"` or in the names of authors.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`,
#'   both included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#'
#' @return With `output = "data"`, the bibliography in the format of
#'   [data_tidy()] with the column `gender`: `"female"`, `"male"` or
#'   `"unassigned"` for each author, in byline order. An existing column is
#'   replaced. The value is `NA` for papers without authors.
#'
#'   With `output = "authors"`, a data frame with one row per author, ordered by
#'   number of papers:
#'   * `author`, `papers`: name and number of papers;
#'   * `given`: given name used; `NA` for groups;
#'   * `gender`: `"female"` or `"male"`; `NA` if unassigned;
#'   * `probability`: proportion of registrations or confidence of the model;
#'     `NA` for known genders and names without an answer;
#'   * `source`: `"names"`, `"ai"` or `"known"`; `NA` if unassigned;
#'   * `reason`: reason for a missing assignment: `"initials only"`, `"a group,
#'     not a person"`, `"not in the name list"`, `"below the threshold"`, `"not
#'     assigned by the model"` or `"not looked up"`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors in the
#'   data; `method = NULL` without `known`.
#' * Error `scientometrics_missing_package`: gender or genderdata not installed
#'   (`"names"`); httr2 or jsonlite not installed (`"ai"`).
#' * Error `scientometrics_no_key`: no key for a model that requires one.
#' * Warning `scientometrics_ai_failed`: failed request to the model; the
#'   names without an answer remain unassigned.
#' * Warning `scientometrics_cache_unreadable`: stored answers that cannot be
#'   read; the model is queried again.
#' * Message: numbers and percentages of authors and authorships assigned, and
#'   the reasons for missing assignments.
#'
#' @seealso [gender_authorship()] for the share of women, [gender_homophily()],
#'   [author_positions()], [authorship_turnover()], [authorship_joiners()] and
#'   [authorship_survival()] for the comparison by gender; [key_set()].
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("Silva, Maria; Smith, John", "Smith, John", "Berg, Anna; Silva, Maria; Doe, J."),
#'   PY = c(2020, 2021, 2022)
#' )
#' settled <- data.frame(author = c("Silva, Maria", "Smith, John", "Berg, Anna"),
#'                       gender = c("female", "male", "female"))
#' with_gender <- gender_infer(papers, method = NULL, known = settled)
#' subset(with_gender, select = c(authors, gender))
#' positions <- author_positions(with_gender, gender = "compared")
#' get_results(positions, "gender")
#' # The name list is read on the computer; it needs gender and genderdata.
#' if (requireNamespace("gender", quietly = TRUE) &&
#'     requireNamespace("genderdata", quietly = TRUE)) {
#'   gender_infer(papers, output = "authors")
#' }
#' \donttest{
#' # Unassigned names are sent to a language model; requires a key (key_set()).
#' if (interactive()) {
#' gender_infer(papers, method = c("names", "ai"), model = "gpt-5-mini")
#' }
#' }
#' @export
gender_infer <- function(data, method = "names", threshold = 0.95, known = NULL, model = NULL, provider = NULL,
                           key = NULL, url = NULL, cache = FALSE, output = c("data", "authors"), sep = ";",
                           requests = 1, verbose = FALSE) {
  progress <- .bb_progress("gender_infer", verbose)
  .pc_count(requests, "requests")
  output <- .bb_arg(output)
  methods <- c("names", "ai")
  if (!(is.null(method) || (is.character(method) && length(method) >= 1L && !anyDuplicated(method) &&
                            all(method %in% methods)))) {
    .bad_input("`method` must be \"names\", \"ai\", both in the order they are to be asked, or NULL for `known` alone")
  }
  if (!(is.numeric(threshold) && length(threshold) == 1L && !is.na(threshold) && threshold > 0.5 && threshold <= 1)) {
    .bad_input("`threshold` must be one number above 0.5 and at most 1")
  }
  if (!(isTRUE(cache) || isFALSE(cache))) .bad_input("`cache` must be TRUE or FALSE")
  .gd_sep(sep)
  known <- .gd_known(known)
  if (is.null(method) && is.null(known)) .bad_input("without a `method`, `known` must give the genders")
  progress$stage("the authors listed")
  papers <- data_tidy(data)
  .bb_needs(papers, "authors")
  long <- .ay_long(.bb_check(papers), sep, "gender_infer", years = FALSE)
  authors <- unique(long$author)
  given <- .gd_given(authors)
  # A group is no person: it has no gender, and is not looked up.
  group <- .gd_is_group(authors)
  given$full <- given$full & !group
  table <- data.frame(author = authors, papers = tabulate(match(long$author, authors), nbins = length(authors)),
                      given = ifelse(group, NA_character_, given$name), gender = NA_character_, probability = NA_real_,
                      source = NA_character_,
                      reason = ifelse(group, "a group, not a person", ifelse(given$full, "not looked up", "initials only")),
                      stringsAsFactors = FALSE)
  # One source at a time, each on the authors still open, with a name to read.
  assign_from <- \(table, rows, gender, probability, source) {
    answered <- !is.na(gender) & gender %in% c("female", "male")
    sure <- answered & !is.na(probability) & probability >= threshold
    table$probability[rows] <- ifelse(answered, probability, table$probability[rows])
    table$gender[rows[sure]] <- gender[sure]
    table$source[rows[sure]] <- source
    table$reason[rows] <- ifelse(sure, NA_character_,
                                 ifelse(answered, "below the threshold",
                                        if (source == "names") "not in the name list" else "not assigned by the model"))
    table
  }
  for_method <- \(table, one) {
    rows <- which(is.na(table$gender) & given$full)
    if (length(rows) == 0L) return(table)
    if (one == "names") {
      progress$stage("the given names looked up")
      # The list is written without accents: "Jos\u00e9" is looked up as "Jose".
      plain <- toupper(.bb_plain_names(table$given[rows]))
      found <- .gd_names(unique(plain))
      at <- match(plain, found$name)
      return(assign_from(table, rows, found$gender[at], found$probability[at], "names"))
    }
    answer <- .gd_ai(table$author[rows], model, key, url, provider, cache, requests, progress)
    assign_from(table, rows, answer$gender, answer$probability, "ai")
  }
  # What is settled comes first: those authors are not looked up, and not sent to a model.
  if (!is.null(known)) {
    at <- match(.rp_key(table$author), known$author)
    settled <- !is.na(at)
    table$gender[settled] <- known$gender[at[settled]]
    table$probability[settled] <- NA_real_
    table$source[settled] <- "known"
    table$reason[settled] <- NA_character_
    absent <- sum(!known$author %in% .rp_key(table$author))
    if (absent > 0L) message(sprintf("gender_infer: %d authors of `known` are not in the data", absent))
  }
  table <- Reduce(for_method, method %||% character(), table)
  table <- table[order(-table$papers, table$author, method = "radix"), ]
  rownames(table) <- NULL
  done <- !is.na(table$gender)
  authorships <- table$papers
  message(sprintf("gender_infer: %s of %s authors assigned (%.1f%%), %s of %s authorships (%.1f%%); threshold %s; not assigned: %s",
                  format(sum(done), big.mark = ","), format(nrow(table), big.mark = ","), 100 * mean(done),
                  format(sum(authorships[done]), big.mark = ","), format(sum(authorships), big.mark = ","),
                  100 * sum(authorships[done]) / sum(authorships), format(threshold),
                  if (all(done)) "none" else paste(sprintf("%s %s", format(table(table$reason[!done]), big.mark = ","),
                                                           names(table(table$reason[!done]))), collapse = ", ")))
  if (output == "authors") return(.bb_done(table, progress))
  progress$stage("the genders written on the papers")
  # One entry per author, in the order of the authors, as `country` has: "female", "male" or "unassigned".
  written <- strsplit(as.character(papers$authors), sep, fixed = TRUE)
  paper <- rep.int(seq_along(written), lengths(written))
  found <- table$gender[match(.rp_key(unlist(written, use.names = FALSE)), .rp_key(table$author))]
  found[is.na(found)] <- "unassigned"
  papers$gender <- NA_character_
  # Written with the separator of the authors, so the verbs that read it with `sep` find one gender per author: the
  # package's own ";" lists as "; ", any other separator as given (a space added to "|" would be read back fine, but
  # one added to " " would not).
  joined <- vapply(split(found, paper), paste, character(1), collapse = if (identical(sep, ";")) "; " else sep)
  papers$gender[as.integer(names(joined))] <- joined
  papers$gender[is.na(papers$authors)] <- NA_character_
  message("gender_infer: `gender` has one entry per author, in the order of the authors")
  progress$done()
  papers
}

#' Estimate the share of women among authorships
#'
#' @description
#' An authorship is one author on one paper. `gender_authorship()` estimates the
#' percentage of women among the authorships of a bibliography, overall, by
#' byline position and by year, with whole and fractional counting. Genders are those of [gender_infer()].
#'
#' @section Estimator:
#' With \eqn{W} authorships of women and \eqn{M} of men, the percentage of
#' women is
#' \deqn{100 \, \frac{W}{W + M}.}{100 W / (W + M).}
#' The fractional percentage gives each paper equal weight,
#' \deqn{\frac{100}{|P|} \sum_{i \in P} \frac{W_i}{W_i + M_i},}{100 times the
#' mean of W_i / (W_i + M_i) over the papers in P,}
#' where \eqn{P} is the set of papers with at least one assigned author, and
#' \eqn{W_i}{W_i} and \eqn{M_i}{M_i} are the numbers of women and men among the
#' authors of paper \eqn{i}.
#'
#' First, last and middle authors are those of papers with at least two
#' authors. Sole authors are counted separately.
#'
#' @section Interpretation:
#' Every percentage of women refers to the assigned authorships.
#' `percent_assigned` gives their proportion. With \eqn{U} unassigned
#' authorships, the percentage among all authorships lies between
#' \eqn{100 W / (W + M + U)}{100 W / (W + M + U)}, if all unassigned authors are
#' men, and \eqn{100 (W + U) / (W + M + U)}{100 (W + U) / (W + M + U)}, if all
#' are women.
#'
#' @section Assumptions:
#' * Names that differ only in capitals or spacing are one author, with one
#'   gender on all papers.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with authors (`AU`) and the `gender`
#'   column that [gender_infer()] adds. A year (`PY`) is required for the
#'   percentages by year.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`,
#'   both included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with three tables. `plot()` draws the
#'   percentage of women by byline position.
#'
#'   `get_results(x, "positions")`, one row per position:
#'   * `position`: `"all"`, `"first"`, `"last"`, `"middle"` or `"sole"`;
#'   * `authorships`: number of authorships;
#'   * `assigned`, `percent_assigned`: authorships with an assigned gender,
#'     number and percentage;
#'   * `women`, `men`: numbers of authorships;
#'   * `percent_women`: percentage of `assigned`; `NA` without assigned
#'     authorships;
#'   * `percent_women_fractional`: fractional percentage, for `"all"` only.
#'
#'   `get_results(x, "years")`, one row per year: `year` and the columns from
#'   `authorships` to `percent_women`. The table is absent without years.
#'
#'   `get_results(x, "authors")`, one row per author, ordered by papers:
#'   `author`, `papers` and `gender` (`"female"`, `"male"` or `"unassigned"`).
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no authors or no
#'   `gender` column in the data; a separator that occurs in a gender label.
#' * Message: number of papers without one gender per author; number of authors
#'   with different genders on different papers, of which the first is used;
#'   number of names repeated on a paper; number of papers without authors.
#'
#' @seealso [gender_infer()] to add the genders, [gender_homophily()],
#'   [authorship_trends()], whose detailed indicators follow the share of women
#'   year by year, and the `gender` argument of [author_positions()],
#'   [authorship_turnover()], [authorship_joiners()] and [authorship_survival()].
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; J. Doe"),
#'   PY = c(2020, 2021, 2022)
#' )
#' settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg"),
#'                       gender = c("female", "male", "female"))
#' with_gender <- gender_infer(papers, method = NULL, known = settled)
#' women <- gender_authorship(with_gender)
#' women
#' @export
gender_authorship <- function(data, sep = ";", span = NULL) {
  data <- .bb_span(.bb_check(data), span)
  map <- .gd_map(data, sep)
  long <- .ay_long(data, sep, "gender_authorship", years = FALSE)
  groups <- .gd_groups(map, long$author)
  long$gender <- ifelse(groups == "unassigned", NA_character_, groups)
  counts <- \(label, inside) {
    assigned <- inside & !is.na(long$gender)
    women <- sum(long$gender[assigned] == "female")
    data.frame(position = label, authorships = sum(inside), assigned = sum(assigned),
               percent_assigned = if (any(inside)) 100 * sum(assigned) / sum(inside) else NA_real_, women = women,
               men = sum(assigned) - women,
               percent_women = if (any(assigned)) 100 * women / sum(assigned) else NA_real_, stringsAsFactors = FALSE)
  }
  multi <- long$size > 1L
  places <- list(all = rep(TRUE, nrow(long)), first = multi & long$position == 1L, last = multi & long$position == long$size,
                 middle = multi & long$position > 1L & long$position < long$size, sole = !multi)
  shares <- do.call(rbind, lapply(names(places), \(label) counts(label, places[[label]])))
  # Each paper the same weight: its women among its assigned authors, averaged over the papers with any.
  assigned <- !is.na(long$gender)
  per_paper <- if (any(assigned)) {
    rowsum(cbind(women = as.numeric(long$gender[assigned] == "female"), assigned = rep(1, sum(assigned))), long$paper[assigned])
  }
  shares$percent_women_fractional <- c(if (is.null(per_paper)) NA_real_ else 100 * mean(per_paper[, "women"] / per_paper[, "assigned"]),
                                       rep(NA_real_, nrow(shares) - 1L))
  years <- if ("PY" %in% names(data)) .bb_number(data$PY)[long$paper] else rep(NA_real_, nrow(long))
  by_year <- do.call(rbind, lapply(sort(unique(years[!is.na(years)])), \(y) {
    row <- counts(format(y), !is.na(years) & years == y)
    names(row)[1L] <- "year"
    row$year <- y
    row
  }))
  authors <- unique(long$author)
  table <- data.frame(author = authors, papers = tabulate(match(long$author, authors), nbins = length(authors)),
                      gender = .gd_groups(map, authors), stringsAsFactors = FALSE)
  table <- table[order(-table$papers, table$author, method = "radix"), ]
  rownames(table) <- NULL
  .bb_result(shares, "gender", "authors",
             sprintf("Women among authorships: %.1f%% of the %.1f%% assigned a gender by name", shares$percent_women[1L],
                     shares$percent_assigned[1L]),
             list(tables = list(years = by_year, authors = table)))
}

.bb_plot_gender <- function(table, about) {
  shown <- table[!is.na(table$percent_women), , drop = FALSE]
  if (nrow(shown) == 0L) .no_figure("no author is assigned a gender: there is no share of women to draw")
  shown$name <- shown$position
  shown$value <- shown$percent_women
  .bb_bars(shown, sprintf("%.1f%% (%.0f%% assigned)", shown$percent_women, shown$percent_assigned), NULL,
           "% women among the authorships assigned a gender")
}

# ---- figures of the comparison by gender ------------------------------------------

.gd_labels <- c(female = "Women", male = "Men", unassigned = "Unassigned")

# Several measures of a table with one row per gender, each in a panel of its
# own: a bar per gender, named on the axis, so that no colour has to be read.
.gd_bars <- function(table, columns, x_title, digits = 1) {
  long <- do.call(rbind, lapply(names(columns), \(label) {
    data.frame(panel = label, gender = .gd_labels[table$gender], value = table[[columns[[label]]]], stringsAsFactors = FALSE)
  }))
  long$panel <- factor(long$panel, levels = names(columns))
  long$gender <- factor(long$gender, levels = rev(.gd_labels))
  long$label <- formatC(long$value, format = "f", digits = digits)
  ggplot2::ggplot(long, ggplot2::aes(x = .data$value, y = .data$gender)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.65) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label), hjust = -0.15, size = 3) +
    # Four panels side by side leave each axis too short for its numbers, which run into the next panel's: more
    # than two panels go on two rows, with three numbers on each axis and room between the panels.
    ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_x", ncol = if (length(columns) > 2L) 2L else length(columns)) +
    ggplot2::scale_x_continuous(breaks = \(limits) pretty(limits, n = 3),
                                expand = ggplot2::expansion(mult = c(0, 0.28))) +
    ggplot2::labs(x = x_title, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), panel.spacing.x = ggplot2::unit(8, "mm"))
}

# The comparison by gender of a result, drawn: plot(x, type = "gender").
.gd_plot <- function(about) {
  by <- about$tables$gender
  if (is.null(by)) .bad_input("this result has no comparison by gender: give `gender = \"compared\"` to the function that made it")
  series <- \(table, x, value, scale = 1) {
    data.frame(x = table[[x]], series = unname(.gd_labels[table$gender]), value = scale * table[[value]], stringsAsFactors = FALSE)
  }
  switch(about$kind,
         positions = .gd_bars(by, c(Sole = "percent_sole", First = "percent_first", Middle = "percent_middle",
                                    Last = "percent_last"), "% of the authorships of each"),
         hindex = .gd_bars(by, c("Papers per author" = "papers_per_author", "Citations per paper" = "citations_per_paper",
                                 "Mean h-index" = "mean_h_index", "Mean h-frac" = "mean_h_frac"), NULL, digits = 2),
         cohorts = .ay_lines(series(about$tables$gender_survival, "years", "survival", 100), "% still publishing",
                             "Years since the first paper"),
         teams = .ay_lines(series(by, "year", "percent_newcomers"), "% newcomers among the authorships"),
         turnover = {
           classes <- c(Newcomers = "percent_newcomers", Transients = "percent_transients",
                        Terminators = "percent_terminators", Continuants = "percent_continuants")
           long <- do.call(rbind, lapply(names(classes), \(label) cbind(series(by, "year", classes[[label]]), panel = label)))
           long$panel <- factor(long$panel, levels = names(classes))
           .ay_lines(long, "% of the authors of the year") + ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_y")
         },
         .no_figure("this result has no figure by gender"))
}

