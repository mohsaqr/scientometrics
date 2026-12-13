# reference_resolve(): the references of OpenAlex data, written as references.
#
# OpenAlex gives the references of a work as the identifiers of the cited works ("W2130736456"). The analyses of
# references read a first author, a year and a source, so the identifiers are looked up on OpenAlex, a hundred
# at a time, and written in the form the other readers write ("Sweller J, 1988, Cognitive Science, V12, P257,
# DOI 10.1207/s15516709cog1202_4").

# One page of the cited works of `batch` (a hundred identifiers at most, the most OpenAlex takes in one
# filter), as OpenAlex answers: `results` and `meta`. A request that fails is an error of httr2, after it was
# tried again where trying again can help.
.rr_ask <- function(batch, key, page = 1L) {
  request <- httr2::request("https://api.openalex.org/works")
  request <- httr2::req_url_query(request, filter = paste0("openalex:", paste(batch, collapse = "|")), `per-page` = 100,
                                  page = page, select = "id,doi,publication_year,authorships,primary_location,biblio",
                                  api_key = key)
  request <- httr2::req_user_agent(request, "scientometrics (R package)")
  request <- httr2::req_retry(request, max_tries = 5, backoff = \(attempt) 2 * attempt)
  request <- httr2::req_throttle(request, capacity = 8, fill_time_s = 1, realm = "api.openalex.org")
  httr2::resp_body_json(httr2::req_perform(request))
}

# Every work OpenAlex has for one batch: when it says it holds more works than the page it sent (`meta$count`),
# the next pages are asked for, ten at most, until they are all there or a page comes back empty. `requests`
# counts the requests made.
.rr_batch <- function(batch, key, pages = 10L) {
  Reduce(\(state, page) {
    if (state$done) return(state)
    answer <- .rr_ask(batch, key, page)
    works <- answer$results %||% list()
    held <- c(state$works, works)
    count <- answer$meta$count
    total <- if (is.numeric(count) && length(count) == 1L && !is.na(count)) count else length(held)
    list(works = held, requests = state$requests + 1L, done = length(works) == 0L || length(held) >= total)
  }, seq_len(pages), list(works = list(), requests = 0L, done = FALSE))
}

# The works OpenAlex sent as a table: one row per work, with the fields of a reference.
.rr_table <- function(works) {
  # A field OpenAlex leaves empty (null, or a list of nothing) is missing.
  text <- \(value) {
    value <- unlist(value, use.names = FALSE)
    if (length(value) == 0L) NA_character_ else as.character(value[1L])
  }
  if (length(works) == 0L) {
    return(data.frame(id = character(), doi = character(), year = character(), author = character(), source = character(),
                      volume = character(), page = character(), stringsAsFactors = FALSE))
  }
  do.call(rbind, lapply(works, \(work) {
    data.frame(id = sub("^.*/", "", text(work$id)), doi = text(work$doi), year = text(work$publication_year),
               author = if (length(work$authorships)) text(work$authorships[[1L]]$author$display_name) else NA_character_,
               source = text(work$primary_location$source$display_name), volume = text(work$biblio$volume),
               page = text(work$biblio$first_page), stringsAsFactors = FALSE)
  }))
}

# The sizes of the batches, round after round: a hundred identifiers at a time, and then those that did not
# come back again in batches of half the size, down to one at a time.
.rr_sizes <- c(100L, 50L, 25L, 12L, 6L, 3L, 1L)

# The cited works of `ids` from OpenAlex: one row per work found, with the fields of a reference.
#
# What comes back is checked against what was asked. An answer can be short of its batch: OpenAlex sends a
# page and says there are more, or a long request loses some of its works. So each batch is read to its last
# page, and the identifiers that still did not come back are asked for again in smaller batches (.rr_sizes),
# seven rounds at most, the last one identifier by identifier. An identifier that is still not there after that
# is not on OpenAlex under that identifier (a work taken out, or joined to another): it is in the attribute
# `not_found`, one row per identifier. The attribute `requests` counts the requests. A request that fails
# stops everything with the error of httr2: there is no result made of a part of the answers.
.rr_fetch <- function(ids, key, progress = .bb_progress("reference_resolve", FALSE)) {
  .bb_needs_package("httr2", "looking up the cited works on OpenAlex")
  ids <- unique(ids)
  read <- Reduce(\(state, size) {
    missing <- setdiff(ids, state$found$id)
    if (length(missing) == 0L) return(state)
    # The works not found in a batch are asked again in smaller ones: each round is a stage of its own.
    answered <- .bb_each(unname(split(missing, ceiling(seq_along(missing) / size))), \(batch) .rr_batch(batch, key = key),
                         progress, unit = "batches", name = sprintf("OpenAlex asked, %d works a batch", size))
    works <- .rr_table(unlist(lapply(answered, `[[`, "works"), recursive = FALSE))
    found <- rbind(state$found, works[works$id %in% missing, , drop = FALSE])
    list(found = found[!duplicated(found$id), , drop = FALSE],
         requests = state$requests + sum(vapply(answered, \(batch) batch$requests, integer(1))))
  }, .rr_sizes, list(found = .rr_table(list()), requests = 0L))
  found <- read$found
  rownames(found) <- NULL
  attr(found, "not_found") <- data.frame(id = setdiff(ids, found$id), stringsAsFactors = FALSE)
  attr(found, "requests") <- read$requests
  found
}

# Whether a cited work can be written as a reference: it has a first author, a year or a source. A work with
# none of the three has nothing the analyses of references read, and its identifier says more than what is left.
.rr_usable <- function(found) {
  has <- \(value) !is.na(value) & nzchar(trimws(as.character(value)))
  has(found$author) | has(found$year) | has(found$source)
}

# A DOI as it is written in a reference. A DOI is never changed, and a few hold the signs that part references
# and their fields ("10.1002/(SICI)...3.0.CO;2-S"): these two signs are written as their codes, "%3B" for ";"
# and "%2C" for ",", as an address writes them, so that the DOI stays one piece and can be read back whole.
.rr_doi <- function(doi) {
  doi <- sub("^https?://(?:dx\\.)?doi\\.org/", "", trimws(ifelse(is.na(doi), "", as.character(doi))), perl = TRUE)
  gsub(",", "%2C", gsub(";", "%3B", doi, fixed = TRUE), fixed = TRUE)
}

# A cited work as a reference: first author in initials, year, source, volume, page and DOI, those it has. The
# signs that part references and their fields (";" and ",") are left out of a name or a source, and written as
# their codes in a DOI (.rr_doi). A work that cannot be written (.rr_usable) is NA.
.rr_written <- function(found) {
  plain <- \(value) trimws(gsub("[;,]", " ", ifelse(is.na(value), "", as.character(value))))
  tag <- \(prefix, value) ifelse(nzchar(value), paste0(", ", prefix, value), "")
  # The marks of direction OpenAlex leaves in some names are no part of a name.
  author <- ifelse(is.na(found$author), "", .rd_short_name(trimws(.oa_unmarked(as.character(found$author)))))
  written <- paste0(plain(author), ifelse(nzchar(plain(author)) & nzchar(plain(found$year)), ", ", ""), plain(found$year),
                    ifelse(nzchar(plain(found$source)), paste0(", ", plain(found$source)), ""), tag("V", plain(found$volume)),
                    tag("P", plain(found$page)), tag("DOI ", .rr_doi(found$doi)))
  written <- sub("^, ", "", written)
  written[!.rr_usable(found)] <- NA_character_
  stats::setNames(written, found$id)
}

#' Write the references of OpenAlex data as references
#'
#' @description
#' OpenAlex gives the references of a paper as the identifiers of the cited
#' works (`"W2130736456"`), which the analyses of references cannot read:
#' they need a first author, a year and a source. `reference_resolve()` looks
#' the cited works up on OpenAlex and writes each identifier as a reference
#' in the form the other readers write, `"Sweller J, 1988, Cognitive
#' Science, V12, P257, DOI 10.1207/s15516709cog1202_4"`. After it,
#' [references()], [reference_years()], [citation_local()] and the networks
#' of cited works run on the data.
#'
#' The works are asked for a hundred at a time; some 80,000 cited works take
#' a few minutes. What OpenAlex sends is checked against what was asked: an
#' answer in several pages is read to its last page, and the identifiers that
#' did not come back are asked for again in smaller batches, down to one at
#' a time, which takes about two more requests for each such identifier.
#'
#' Three things can happen to an identifier, and the message counts each:
#'
#' * the work is **found** and written as a reference;
#' * the work is **found without a usable description**: OpenAlex holds it
#'   with no author, no year and no source, so there is nothing to write, and
#'   the identifier stays as it is;
#' * the work is **not found**, after being asked for alone: OpenAlex no
#'   longer holds it under that identifier, and the identifier stays as it is.
#'
#' The identifiers as exported are kept in `references_raw`. A DOI is written
#' as OpenAlex gives it, except that a `;` or a `,` inside it, which would
#' part the reference, is written as its code (`%3B`, `%2C`).
#'
#' @param data A bibliography read from OpenAlex by [data_read()], with the
#'   identifiers of the cited works in `references`.
#'   Or the table of [reference_read()] or [reference_extract()] of such a
#'   bibliography: the table is returned with each identifier written as a
#'   reference and the keys made again; it has no `references_raw`.
#' @param key An OpenAlex API key. Default `NULL`: the key stored by
#'   [key_set()] when there is one, and none otherwise; OpenAlex answers
#'   these requests without a key, more slowly.
#' @param verbose `TRUE` or `FALSE`: report the progress of the work, at most
#'   once a tenth, with the time left. Default `FALSE`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return `data` as a tidy bibliography, with `references` rewritten and the
#'   identifiers as exported in `references_raw`. A message counts the cited
#'   works found, those found without a usable description and those not
#'   found, and the requests made. The result has two attributes, each a
#'   data frame with one row per identifier in the column `id`: `not_found`,
#'   the identifiers OpenAlex did not return, and `not_described`, those it
#'   returned with no author, year or source. Raises
#'   `scientometrics_bad_input` when `data` has no column `references` or it
#'   holds no OpenAlex identifier; an error of httr2 when OpenAlex cannot be
#'   reached or refuses a request, in which case nothing is returned: there
#'   is never a result made of a part of the answers.
#'
#' @examples
#' # 40 works from OpenAlex, whose data is in the public domain (CC0)
#' if (requireNamespace("jsonlite", quietly = TRUE)) {
#'   works <- data_read(system.file("extdata", "openalex_works.jsonl", package = "scientometrics"))
#' }
#' \donttest{
#' # Asks the OpenAlex API about the works the papers cite: run it yourself, online.
#' if (interactive()) {
#' works <- reference_resolve(works)
#' cited <- references(works)
#' }
#' }
#' @seealso [data_read()] for reading OpenAlex data; [reference_clean()] and
#'   [reference_match()] for the references of other databases.
#' @export
reference_resolve <- function(data, key = NULL, verbose = FALSE) {
  progress <- .bb_progress("reference_resolve", verbose)
  from_table <- .rf_is_table(data)
  papers <- if (from_table) data else data_tidy(data)
  if (!from_table) .bb_needs(papers, "references")
  if (!(is.null(key) || (is.character(key) && length(key) == 1L && !is.na(key) && nzchar(key)))) {
    .bad_input("`key` must be one OpenAlex API key, or NULL")
  }
  bare <- \(cited) sub("^https?://openalex\\.org/", "", trimws(cited))
  # A table holds one reference a row; the papers hold those of a paper in one cell.
  pieces <- if (from_table) as.list(bare(unclass(papers)$references$reference))
            else lapply(strsplit(as.character(papers$references), ";", fixed = TRUE), bare)
  if (!from_table) pieces[is.na(papers$references)] <- list(character())
  ids <- unique(unlist(pieces, use.names = FALSE))
  ids <- ids[grepl("^W[0-9]+$", ids)]
  if (length(ids) == 0L) {
    .bad_input("`references` holds no OpenAlex identifier of a cited work, such as \"W2130736456\"")
  }
  # The key stored for OpenAlex, when there is one: the requests are answered without one too.
  if (is.null(key)) key <- tryCatch(key_get(provider = "openalex", ask = FALSE), scientometrics_no_key = \(none) NULL)
  found <- .rr_fetch(ids, key, progress)
  found <- found[found$id %in% ids, , drop = FALSE]
  every <- .rr_written(found)
  # A work with no author, year or source has no reference to write: its identifier stays.
  written <- every[!is.na(every)]
  not_described <- names(every)[is.na(every)]
  not_found <- setdiff(ids, found$id)
  resolved <- vapply(pieces, \(cited) {
    cited <- cited[nzchar(cited)]
    if (length(cited) == 0L) return(NA_character_)
    paste(ifelse(cited %in% names(written), written[cited], cited), collapse = "; ")
  }, character(1))
  if (from_table) {
    before <- unclass(papers)$references
    changed <- length(unique(before$paper[resolved != before$reference]))
    papers <- .rf_rewritten(papers, resolved, "reference_resolve")
  } else {
    if (!"references_raw" %in% names(papers)) papers$references_raw <- papers$references
    changed <- sum(!is.na(resolved) & resolved != ifelse(is.na(papers$references), "", papers$references))
    papers$references <- resolved
  }
  count <- \(value) format(value, big.mark = ",", trim = TRUE)
  requests <- attr(found, "requests")
  message(sprintf("reference_resolve: %s of %s cited works found on OpenAlex and written as references, in %s papers%s%s%s%s",
                  count(length(written)), count(length(ids)), count(changed),
                  if (length(not_described) > 0L) {
                    sprintf("; %s found without a usable description (no author, year or source: the identifier is kept; listed in the attribute `not_described`)",
                            count(length(not_described)))
                  } else "",
                  if (length(not_found) > 0L) {
                    sprintf("; %s not found, also when asked for alone (the identifier is kept; listed in the attribute `not_found`)",
                            count(length(not_found)))
                  } else "",
                  if (is.null(requests)) "" else sprintf("; %s requests", count(requests)),
                  if (from_table) "" else "; the identifiers as exported are in `references_raw`"))
  attr(papers, "not_found") <- data.frame(id = not_found, stringsAsFactors = FALSE)
  attr(papers, "not_described") <- data.frame(id = not_described, stringsAsFactors = FALSE)
  progress$done()
  papers
}
