# ---- the gender of authors, read from their given names ---------------------------
#
# What is read is how a given name is usually registered, not who the person
# is: a binary ascription by name, right for most names and wrong for some,
# and wrong more often for names from some parts of the world than others. It
# is for shares over many authors, with the share left unassigned beside them.

# The first given name of each author as it is written, and whether it is a
# name or only initials.
.gd_given <- function(authors) {
  given <- sub("[[:space:]].*$", "", trimws(.au_given(authors)))
  letters_only <- gsub("[^[:alpha:]]", "", given)
  initials <- nchar(letters_only) <= 1L | grepl(".", given, fixed = TRUE)
  list(name = gsub("[^[:alpha:]-]", "", given), full = !initials)
}

# Given names looked up in the United States Social Security records of
# 1932 to 2012 (the gender package): `name`, `gender` (the more frequent),
# `probability` (its share of the registrations). A name not in the records
# has no row.
.gd_names <- function(names) {
  .bb_needs_package("gender", "method = \"names\"")
  if (!requireNamespace("genderdata", quietly = TRUE)) {
    stop(errorCondition(paste("method = \"names\" needs the genderdata package, which is not on CRAN:",
                              "remotes::install_github(\"lmullen/genderdata\")"),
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

.gd_cache_read <- function() {
  file <- .gd_cache_file()
  if (file.exists(file)) return(readRDS(file))
  data.frame(model = character(), author = character(), gender = character(), probability = numeric(),
             stringsAsFactors = FALSE)
}

# The authors a model is asked about: `author`, `gender` ("female", "male" or
# "unknown") and `probability`. An answer is kept in the cache of the package,
# by model and name, and not asked for twice.
.gd_ai <- function(authors, model, key, url, provider, cache) {
  route <- .ai_route(model, key, url, provider)
  asked_key <- .rp_key(authors)
  kept <- if (cache) .gd_cache_read() else .gd_cache_read()[0L, ]
  known <- kept[kept$model == route$model & kept$author %in% asked_key, , drop = FALSE]
  todo <- which(!asked_key %in% known$author)
  if (length(known$author) > 0L) {
    message(sprintf("author_gender: %s of %s names were answered by %s before and are read from the cache",
                    format(sum(asked_key %in% known$author), big.mark = ","), format(length(authors), big.mark = ","),
                    route$model))
  }
  answers <- list()
  if (length(todo) > 0L) {
    batches <- split(todo, ceiling(seq_along(todo) / if (route$local) 10L else 50L))
    message(sprintf("author_gender: the names of %s authors go to %s (%s): %d request(s)",
                    format(length(todo), big.mark = ","), .ai_host(route$url), route$model, length(batches)))
    if (interactive() && !isTRUE(utils::askYesNo("Send?"))) {
      message("author_gender: nothing was sent")
      batches <- list()
    }
    # Answers are kept as they arrive, so that a failed request loses nothing answered before it.
    state <- new.env()
    state$answers <- list()
    state$error <- NULL
    one <- \(i) {
      if (!is.null(state$error)) return(invisible(NULL))
      rows <- batches[[i]]
      tryCatch({
        text <- .ai_ask(.gd_system_prompt, .gd_user_prompt(rows, authors[rows]), route$model, route$url, route$key,
                        route$api, length(rows), route$extras)
        state$answers[[length(state$answers) + 1L]] <- .gd_parse(text, rows)
      }, httr2_error = \(e) state$error <- e)
      invisible(NULL)
    }
    lapply(seq_along(batches), one)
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
    dir.create(dirname(.gd_cache_file()), recursive = TRUE, showWarnings = FALSE)
    saveRDS(rbind(kept[!(kept$model == route$model & kept$author %in% new$author), , drop = FALSE], new), .gd_cache_file())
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
# infer_gender() adds: one entry per author, in the order of the authors.
# A named vector, by the name of the author as .rp_key() writes it.
.gd_map <- function(data, sep) {
  .gd_sep(sep)
  if (!"gender" %in% names(data)) .bad_input("the data has no `gender`: infer_gender() adds it")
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
  # infer_gender() writes one gender per author everywhere; a hand-edited column can give one author two.
  pairs <- unique(data.frame(author = author, gender = gender, stringsAsFactors = FALSE))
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

#' Read the gender of the authors from their given names
#'
#' @description
#' Assigns a gender to each author from the given name and adds it to the
#' bibliography as `gender`, one entry per author in the order of the
#' authors, as [extract_countries()] adds `country`. The verbs about
#' authors then take `gender = "female"`, `"male"` or `"compared"`, and
#' [author_gender()] gives the share of women.
#'
#' @details
#' **What is measured.** A given name is looked up and assigned the gender
#' it is usually registered with. That is an ascription by name on a
#' binary: it says nothing about how a person identifies, it is wrong for
#' some people, and it is wrong more often for names from East and South
#' Asia than for European ones (Santamaria and Mihaljevic, 2018). The
#' authors left unassigned are not a random part of the field, so the
#' share of women is a share among the assigned. Read it with
#' `percent_assigned` beside it, over many authors, and not for one person.
#'
#' **How a name is assigned.** `method` names the sources, in order; each
#' is asked only about the authors the earlier ones left unassigned.
#'
#' * `"names"` (default) looks the first given name up in the records of the
#'   United States Social Security Administration, 1932 to 2012, through
#'   the gender package: the gender the name was registered with more
#'   often, and the share of the registrations that had it. It is a list
#'   of names given in one country.
#' * `"ai"` asks a language model, which is given the whole name so that it
#'   can judge where the name comes from, and answers female, male or
#'   unknown with a confidence. This is the less settled method: published
#'   comparisons find it about as accurate as the commercial name services
#'   and no better on East Asian names, and its confidence is not a
#'   measured probability. The names of the authors are sent to the server
#'   of the model; an interactive session asks first. Answers are kept in
#'   the cache of the package by model and name and not asked for again.
#'   `model`, `provider`, `key` and `url` are those of [ask_ai()]; see
#'   [set_key()].
#'
#' An author is assigned only at `threshold` or above: 0.95 by default, the
#' strictest of the values in use (West and colleagues, 2013; Holman and
#' colleagues, 2018); 0.70 and 0.90 are also used and there is no agreed
#' value, so the result should be checked under another. An author with
#' only initials is never assigned. `known` overrules everything: a table
#' of authors whose gender you have settled yourself.
#'
#' @param data A bibliography ([as_tidy()], [read_data()]) or a bibliometrix
#'   data frame.
#' @param sep The separator of the authors. Default `";"`. `gender` is
#'   written with it, so it must not occur inside a gender label
#'   (`"female"`, `"male"`, `"unassigned"`; a separator such as `"a"` is
#'   refused), nor inside an author's name, which it would split.
#' @param method The sources of the assignment, in order: `"names"`,
#'   `"ai"`, or both. Default `"names"`. `NULL` uses `known` alone.
#' @param threshold The least probability at which an author is assigned.
#'   Default 0.95.
#' @param known A data frame with the columns `author` and `gender`
#'   (`"female"` or `"male"`): the authors whose gender you have settled.
#'   Default `NULL`.
#' @param model,provider,key,url For `method = "ai"`: the model, and where
#'   it is reached, as in [ask_ai()].
#' @param cache Keep the answers of the model, and read those kept before?
#'   Default `TRUE`.
#' @param output `"data"` (default): the bibliography with `gender` added.
#'   `"authors"`: one row per author, to check the assignment and to
#'   correct it through `known`.
#'
#' @return The bibliography with `gender` added (replaced if present):
#'   `"female"`, `"male"` or `"unassigned"` for each author, separated as
#'   the authors are (by `sep`; with the default `";"`, as `"; "`), so the
#'   verbs given the same `sep` read one gender per author. With `output = "authors"`, a data frame with one row
#'   per author: `author`, `papers`, `given`, `gender`, `probability`,
#'   `source` (`"names"`, `"ai"` or `"known"`) and, for an author left
#'   unassigned, `reason`. A message gives the coverage.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `method`,
#' `threshold`, `known`, `cache`, `output` or `sep`; `scientometrics_missing_package`
#' without the gender and genderdata packages (`"names"`) or httr2 and
#' jsonlite (`"ai"`); `scientometrics_no_key` when the model needs a key
#' and none is found. Warns `scientometrics_ai_failed` when a request
#' fails; the names not answered stay unassigned.
#'
#' @references
#' Holman, L., Stuart-Fox, D., & Hauser, C. E. (2018). The gender gap in
#' science: How long until women are equally represented? *PLOS Biology*,
#' 16(4), e2004956. \doi{10.1371/journal.pbio.2004956}
#'
#' Lariviere, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R. (2013).
#' Bibliometrics: Global gender disparities in science. *Nature*, 504,
#' 211-213. \doi{10.1038/504211a}
#'
#' Santamaria, L., & Mihaljevic, H. (2018). Comparison and benchmark of
#' name-to-gender inference services. *PeerJ Computer Science*, 4, e156.
#' \doi{10.7717/peerj-cs.156}
#'
#' West, J. D., Jacquet, J., King, M. M., Correll, S. J., & Bergstrom, C. T.
#' (2013). The role of gender in scholarly authorship. *PLOS ONE*, 8(7),
#' e66212. \doi{10.1371/journal.pone.0066212}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; J. Doe"),
#'   PY = c(2020, 2021, 2022)
#' )
#' settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg"),
#'                       gender = c("female", "male", "female"))
#' papers <- infer_gender(papers, method = NULL, known = settled)
#' papers$gender
#' author_positions(papers, gender = "compared")$gender
#' \dontrun{
#' papers <- infer_gender(papers)
#' infer_gender(papers, output = "authors")
#' infer_gender(papers, method = c("names", "ai"), model = "gpt-5-mini")
#' }
#' @seealso [author_gender()], [extract_countries()], [set_key()]
#' @export
infer_gender <- function(data, method = "names", threshold = 0.95, known = NULL, model = NULL, provider = NULL,
                           key = NULL, url = NULL, cache = TRUE, output = c("data", "authors"), sep = ";") {
  output <- match.arg(output)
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
  papers <- as_tidy(data)
  .bb_needs(papers, "authors")
  long <- .ay_long(.bb_check(papers), sep, "infer_gender", years = FALSE)
  authors <- unique(long$author)
  given <- .gd_given(authors)
  table <- data.frame(author = authors, papers = tabulate(match(long$author, authors), nbins = length(authors)),
                      given = given$name, gender = NA_character_, probability = NA_real_, source = NA_character_,
                      reason = ifelse(given$full, "not looked up", "initials only"), stringsAsFactors = FALSE)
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
      found <- .gd_names(unique(table$given[rows]))
      at <- match(toupper(table$given[rows]), found$name)
      return(assign_from(table, rows, found$gender[at], found$probability[at], "names"))
    }
    answer <- .gd_ai(table$author[rows], model, key, url, provider, cache)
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
    if (absent > 0L) message(sprintf("infer_gender: %d authors of `known` are not in the data", absent))
  }
  table <- Reduce(for_method, method %||% character(), table)
  table <- table[order(-table$papers, table$author, method = "radix"), ]
  rownames(table) <- NULL
  done <- !is.na(table$gender)
  authorships <- table$papers
  message(sprintf("infer_gender: %s of %s authors assigned (%.1f%%), %s of %s authorships (%.1f%%); threshold %s; not assigned: %s",
                  format(sum(done), big.mark = ","), format(nrow(table), big.mark = ","), 100 * mean(done),
                  format(sum(authorships[done]), big.mark = ","), format(sum(authorships), big.mark = ","),
                  100 * sum(authorships[done]) / sum(authorships), format(threshold),
                  if (all(done)) "none" else paste(sprintf("%s %s", format(table(table$reason[!done]), big.mark = ","),
                                                           names(table(table$reason[!done]))), collapse = ", ")))
  if (output == "authors") return(table)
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
  message("infer_gender: `gender` has one entry per author, in the order of the authors")
  papers
}

#' The share of women among the authorships
#'
#' @description
#' The share of women among the authorships of a bibliography whose authors
#' have a gender ([infer_gender()] adds it): over all, among first, last,
#' middle and sole authors, and by year. The authorships left unassigned
#' are counted beside every share.
#'
#' @details
#' `percent_women` is the women among the assigned authorships. First, last
#' and middle authors are read on papers with two authors or more, sole
#' authors apart. `percent_women_fractional`, for all authorships, gives
#' each paper the same weight: each assigned authorship counts `1/m` on a
#' paper with `m` assigned authors (Lariviere and colleagues, 2013).
#'
#' The authors left unassigned are not a random part of the field, so the
#' share of women is a share among the assigned: read it with
#' `percent_assigned` beside it. See [infer_gender()] for what a gender
#' read from a name is and is not.
#'
#' @inheritParams frequencies
#'
#' @return A `scientometrics_result`, a list of data frames. `positions`: one
#'   row per place on the byline (`all`, `first`, `last`, `middle`, `sole`)
#'   with `position`, `authorships`, `assigned`, `percent_assigned`, `women`,
#'   `men`, `percent_women` and `percent_women_fractional` (for `all`).
#'   `years`: the same counts by year. `authors`: one row per author with
#'   `author`, `papers` and `gender`.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data` or `sep`, and when the
#' data has no `gender`.
#'
#' @references
#' Lariviere, V., Ni, C., Gingras, Y., Cronin, B., & Sugimoto, C. R. (2013).
#' Bibliometrics: Global gender disparities in science. *Nature*, 504,
#' 211-213. \doi{10.1038/504211a}
#'
#' @examples
#' papers <- data.frame(
#'   authors = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; J. Doe"),
#'   year = c(2020, 2021, 2022)
#' )
#' settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg"),
#'                       gender = c("female", "male", "female"))
#' papers <- infer_gender(papers, method = NULL, known = settled)
#' women <- author_gender(papers)
#' women$positions
#' women$years
#' @seealso [infer_gender()], [author_positions()], [author_survival()]
#' @export
author_gender <- function(data, sep = ";", span = NULL) {
  data <- .bb_span(.bb_check(data), span)
  map <- .gd_map(data, sep)
  long <- .ay_long(data, sep, "author_gender", years = FALSE)
  groups <- .gd_groups(map, long$author)
  long$gender <- ifelse(groups == "unassigned", NA_character_, groups)
  counts <- \(label, inside) {
    assigned <- inside & !is.na(long$gender)
    women <- sum(long$gender[assigned] == "female")
    data.frame(position = label, authorships = sum(inside), assigned = sum(assigned),
               percent_assigned = 100 * sum(assigned) / sum(inside), women = women, men = sum(assigned) - women,
               percent_women = if (any(assigned)) 100 * women / sum(assigned) else NA_real_, stringsAsFactors = FALSE)
  }
  multi <- long$size > 1L
  places <- list(all = rep(TRUE, nrow(long)), first = multi & long$position == 1L, last = multi & long$position == long$size,
                 middle = multi & long$position > 1L & long$position < long$size, sole = !multi)
  shares <- do.call(rbind, lapply(names(places), \(label) counts(label, places[[label]])))
  # Each paper the same weight: its women among its assigned authors, averaged over the papers with any.
  assigned <- !is.na(long$gender)
  per_paper <- rowsum(cbind(women = as.numeric(long$gender[assigned] == "female"), assigned = 1), long$paper[assigned])
  shares$percent_women_fractional <- c(if (nrow(per_paper) > 0L) 100 * mean(per_paper[, "women"] / per_paper[, "assigned"]) else NA_real_,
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
    ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_x", nrow = 1L) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, 0.28))) +
    ggplot2::labs(x = x_title, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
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
         .bad_input("this result has no figure by gender"))
}

