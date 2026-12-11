# Institution cleaning for bibliometric data. Each paper's institutions come
# from OpenAlex where it identifies them, else from the address text; the
# names left from address text are cleaned like keywords, and the merges
# that need a judgement go to a sheet checked outside R.

.institutions_clean <- function(data,
                               affiliations = "C1",
                               doi = "DI",
                               level = c("confirmed", "all"),
                               decisions = NULL,
                               min_papers = 5,
                               replace = NULL,
                               openalex = FALSE,
                               cache = .in_default_cache(),
                               mailto = NULL,
                               output = c("all", "minimal"),
                               include = "conservative",
                               progress = .bb_progress("institution_clean", FALSE)) {
  level <- .bb_arg(level)
  output <- .bb_arg(output)
  before <- .kw_state$same
  .kw_state$same <- .in_include(include)
  on.exit(.kw_state$same <- before, add = TRUE, after = FALSE)
  .in_check(data, affiliations, doi, openalex, cache, mailto)
  if (!(is.numeric(min_papers) && length(min_papers) == 1L && is.finite(min_papers) && min_papers >= 1)) {
    .bad_input("`min_papers` must be one number, 1 or more")
  }
  if (level == "confirmed" && !is.null(decisions)) {
    .bad_input("`decisions` is written only with `level = \"all\"`")
  }
  if (level == "all") {
    if (!(is.character(decisions) && length(decisions) == 1L && grepl("\\.(csv|xlsx)$", decisions, ignore.case = TRUE))) {
      .bad_input("`level = \"all\"` needs `decisions`, a new path ending in .csv or .xlsx")
    }
    .kr_sheet_file(decisions)
  }
  maps <- .kw_replacements(replace)
  run <- .in_run(data, affiliations, doi, openalex, cache, mailto, maps, .in_no_map(), character(), progress)
  if (level == "all") {
    .in_write_sheet(run, min_papers, decisions)
    return(invisible(data))
  }
  .in_output(data, run, output)
}

.institutions_merge <- function(data, decisions, by = c("merge", "edit"), affiliations = "C1", doi = "DI",
                               replace = NULL, openalex = FALSE, cache = .in_default_cache(), mailto = NULL,
                               output = c("all", "minimal"), merge_column = "merge", include = "conservative",
                               verbose = FALSE) {
  progress <- .bb_progress("institution_merge", verbose)
  by <- .bb_arg(by)
  output <- .bb_arg(output)
  before <- .kw_state$same
  .kw_state$same <- .in_include(include)
  on.exit(.kw_state$same <- before, add = TRUE, after = FALSE)
  .in_check(data, affiliations, doi, openalex, cache, mailto)
  given <- .kw_decisions(decisions, "institutions_clean")
  sheet <- if (by == "merge") .kw_read_sheet(given$table, term = "institution", by_status = TRUE,
                                             merge_column = merge_column) else
    .kw_read_edits(given$table, term = "institution")
  maps <- c(.kw_replacements(replace), if (length(sheet$moved) > 0L) list(sheet$moved))
  run <- .in_run(data, affiliations, doi, openalex, cache, mailto, maps, sheet$merge, sheet$apart, progress)
  confirmed <- sheet$confirmed %||% 0L
  message(sprintf("institution_merge: %s merged%s, %s unmerged (%s)", .bb_counted(length(sheet$merge) + length(sheet$moved)),
                  if (confirmed > 0L) sprintf(" (%s of them confirmed rows)", .bb_counted(confirmed)) else "",
                  .bb_counted(length(sheet$apart)), given$name))
  .in_unapplied(sheet$merge, run$rows$institution)
  .in_output(data, run, output) |>
    .bb_done(progress)
}

# A merge of the sheet whose spelling is still an institution of the result was
# not applied: said, never passed over.
.in_unapplied <- function(merge, institutions) {
  left <- intersect(names(merge), institutions)
  if (length(left) == 0L) return(invisible(character()))
  warning(warningCondition(
    sprintf("institution_merge: %s of the sheet's merges were not applied, such as %s",
            .bb_counted(length(left)), paste(sprintf("%s -> %s", utils::head(left, 3L), merge[utils::head(left, 3L)]), collapse = "; ")),
    class = "scientometrics_merge_unapplied", call = NULL))
  invisible(left)
}

# ---- the run ------------------------------------------------------------------

.in_no_map <- function() stats::setNames(character(), character())

# What the user chose to include: the kinds of spelling variant of the keyword
# cleaner, and "units": names that are a unit, a title or a place (a department,
# "Associate Professor", a country) or that no word marks as an institution.
.in_include <- function(include) {
  allowed <- c("conservative", .kw_kinds, "units", "all")
  if (!(is.character(include) && length(include) >= 1L && !anyNA(include) && all(include %in% allowed))) {
    .bad_input(sprintf("`include` must be among %s", paste(dQuote(allowed, FALSE), collapse = ", ")))
  }
  if ("all" %in% include) c(.kw_kinds, "units") else setdiff(include, "conservative")
}

.in_check <- function(data, affiliations, doi, openalex, cache, mailto) {
  if (!is.data.frame(data)) .bad_input("`data` must be a data frame")
  if (nrow(data) == 0L) .bad_input("`data` has no papers")
  .kw_check_columns(data, affiliations)
  if (!(isTRUE(openalex) || isFALSE(openalex))) .bad_input("`openalex` must be TRUE or FALSE")
  # The DOI is what OpenAlex is asked by: without OpenAlex it is not needed.
  if (!(is.character(doi) && length(doi) == 1L && !is.na(doi))) .bad_input("`doi` must name one column")
  if (openalex && !doi %in% names(data)) {
    .bad_input(sprintf("`openalex = TRUE` needs the DOI column; there is no column %s", doi))
  }
  if (!is.null(cache) && !(is.character(cache) && length(cache) == 1L && !is.na(cache) && nzchar(cache))) {
    .bad_input("`cache` must be one folder path, or NULL")
  }
  if (!is.null(mailto) && !(is.character(mailto) && length(mailto) == 1L && grepl("@", mailto))) {
    .bad_input("`mailto` must be one e-mail address")
  }
  if (openalex) .kr_need("httr2")
  invisible(TRUE)
}

# One row per paper and institution: `paper`, `address` (NA when OpenAlex
# named it directly), `stage` (the cleaned institution part of the address),
# `institution`, `openalex_id`, `source`, and `mapped` (`stage` after the
# replace tables). `merge` (stage -> name, from a sheet) is applied after the
# spelling merge; stages in `apart` keep their own name.
.in_run <- function(data, affiliations, doi, openalex, cache, mailto, maps, merge, apart,
                    progress = .bb_progress("institutions", FALSE)) {
  dois <- if (doi %in% names(data)) tolower(trimws(as.character(data[[doi]]))) else rep(NA_character_, nrow(data))
  dois[!is.na(dois) & !nzchar(dois)] <- NA_character_
  asked <- unique(dois[!is.na(dois)])
  tables <- if (openalex && length(asked) > 0L) .in_fetch(asked, mailto, cache, progress) else .in_no_tables()
  progress$stage("the institutions read from the addresses")
  built <- .in_build(data[[affiliations]], dois, tables)
  rows <- built$rows
  known <- built$known

  # A confirmed match by address or name marked no keeps the address's name.
  undone <- rows$stage %in% apart & rows$source %in% c("openalex address", "openalex name")
  rows$openalex_id[undone] <- NA_character_
  rows$source[undone] <- "address"

  text <- is.na(rows$openalex_id)
  stage <- rows$stage[text]
  distinct <- unique(stage)
  at <- match(stage, distinct)
  once <- !duplicated(paste(rows$paper[text], at))
  counts <- tabulate(at[once], nbins = length(distinct))
  article <- .in_article_pass(distinct, counts, at, rows$address[text])
  mapped <- .kw_apply_maps(article$form, maps)
  merged <- .kw_merge_by_key(mapped, counts, .kw_targets(maps))
  if (length(merge) > 0L) {
    merged$form <- .kw_apply_maps(merged$form, list(merge))
    merged <- .kw_merge_by_key(merged$form, counts, unique(c(unname(merge), known$institution)))
  }
  final <- merged$form
  held <- distinct %in% apart
  final[held] <- distinct[held]
  # A name from address text that is an identified institution's name, but
  # for case, punctuation or accents, joins that institution.
  by_key <- .in_unique_lookup(.in_key(known$institution), known$openalex_id)
  joined <- unname(by_key[.in_key(final)])
  final[!is.na(joined)] <- known$institution[match(joined[!is.na(joined)], known$openalex_id)]

  rows$mapped <- rows$stage
  rows$mapped[text] <- mapped[at]
  rows$institution <- known$institution[match(rows$openalex_id, known$openalex_id)]
  rows$institution[text] <- final[at]
  rows$openalex_id[text] <- joined[at]
  reviewed <- text & (rows$mapped != rows$stage | (length(merge) > 0L & rows$stage %in% names(merge)))
  rows$source[reviewed] <- "review"
  rows <- rows[!is.na(rows$institution) & !duplicated(rows[c("paper", "institution")]), ]
  rownames(rows) <- NULL
  # The institution of any address, named as in `rows`: how the institutions of each author are read.
  institution_of <- \(addresses) {
    resolved <- .in_resolve(addresses, built$by_address, built$by_name)
    resolved$openalex_id[resolved$stage %in% apart] <- NA_character_
    ifelse(is.na(resolved$openalex_id), final[match(resolved$stage, distinct)],
           known$institution[match(resolved$openalex_id, known$openalex_id)])
  }
  list(rows = rows, known = known, papers = nrow(data), left_out = built$left_out, article = article$joined,
       institution_of = institution_of)
}

# The second pass. "The University of Oulu" and "University of Oulu" are one name
# when both are in the data and both are written from one country at least: the
# form in more papers is kept for both. Two names alike but for the article and
# written from different countries (a British University in two countries) stay
# two. A name never written without its article keeps it.
.in_article_pass <- function(distinct, counts, at, addresses) {
  form <- distinct
  bare <- sub("^THE[[:space:]]+", "", distinct)
  partner <- match(bare, distinct)
  candidate <- which(bare != distinct & !is.na(partner))
  if (length(candidate) == 0L) return(list(form = form, joined = 0L))
  ending <- .sc_last_part(addresses)
  country <- ifelse(toupper(ending) %in% toupper(.sc_countries), toupper(ending), NA_character_)
  written_from <- split(country, factor(at, levels = seq_along(distinct)))
  same_country <- vapply(candidate, \(i) {
    length(intersect(stats::na.omit(written_from[[i]]), stats::na.omit(written_from[[partner[i]]]))) > 0L
  }, logical(1))
  joined <- candidate[same_country]
  # The form in more papers; the one without the article among equals.
  keep_article <- counts[joined] > counts[partner[joined]]
  form[joined[!keep_article]] <- distinct[partner[joined[!keep_article]]]
  form[partner[joined[keep_article]]] <- distinct[joined[keep_article]]
  list(form = form, joined = length(joined))
}

# `data` with AU_UN (and, with output = "all", AU_UN_ID, AU_UN_ORIGINAL), and with author_institutions where the
# data states which author is at which address.
.in_output <- function(data, run, output) {
  rows <- run$rows
  holder <- factor(rows$paper, levels = seq_len(nrow(data)))
  join <- \(x) vapply(split(x, holder), \(v) if (length(v) == 0L) NA_character_ else paste(v, collapse = "; "),
                      character(1), USE.NAMES = FALSE)
  cleaned <- data
  if (output == "all" && "AU_UN" %in% names(data) && !"AU_UN_ORIGINAL" %in% names(data)) {
    cleaned$AU_UN_ORIGINAL <- data$AU_UN
  }
  cleaned$AU_UN <- join(rows$institution)
  if (output == "all") {
    ids <- rows$openalex_id
    ids[is.na(ids)] <- "NA"
    cleaned$AU_UN_ID <- join(ids)
  }
  .in_report(run)
  if (all(c("authors_with_addresses", "authors_short") %in% names(data)) && any(!is.na(data$authors_with_addresses))) {
    placed <- .sc_by_author(data, \(addresses) gsub("[;|]", ",", run$institution_of(addresses)), namesakes = FALSE)
    # A paper whose addresses name no author keeps what the data held (the records of the OpenAlex API state it).
    held <- if ("author_institutions" %in% names(data)) as.character(data$author_institutions) else rep(NA_character_, nrow(data))
    cleaned$author_institutions <- ifelse(is.na(placed$values), held, placed$values)
    message(sprintf("institutions: `author_institutions` names the institution of %s of %s authorships, one entry per author",
                    .bb_counted(placed$placed), .bb_counted(placed$authors)))
  }
  cleaned
}

.in_report <- function(run) {
  rows <- run$rows
  sources <- c("openalex", "openalex address", "openalex name", "address", "review")
  links <- vapply(sources, \(s) sum(rows$source == s), integer(1))
  with <- length(unique(rows$paper))
  message(sprintf("institutions: %s institutions in %s of %s papers (%s)", .bb_counted(length(unique(rows$institution))),
                  .bb_counted(with), .bb_counted(run$papers), if (run$papers > 0) sprintf("%.1f%%", 100 * with / run$papers) else "-"))
  # What OpenAlex linked is said when it linked anything; the rest is read from the text of the addresses.
  if (sum(links[1:3]) > 0L) {
    message(sprintf("institutions: linked by OpenAlex ID %s, by an address it linked %s, by its name %s",
                    .bb_counted(links[[1]]), .bb_counted(links[[2]]), .bb_counted(links[[3]])))
  }
  aside <- c(if (isTRUE(run$left_out > 0L)) sprintf("%s addresses without an institution left out", .bb_counted(run$left_out)),
             if (isTRUE(run$article > 0L)) sprintf("%s names made one across a leading \"The\"", .bb_counted(run$article)))
  if (length(aside) > 0L) message(paste0("institutions: ", paste(aside, collapse = "; ")))
}

# ---- OpenAlex -----------------------------------------------------------------

.in_batch_size <- 100L
.in_round_size <- 100L

.in_default_cache <- function() file.path(tools::R_user_dir("scientometrics", "cache"), "openalex_institutions")

.in_no_tables <- function() {
  list(asked = character(),
       direct = data.frame(doi = character(), openalex_id = character()),
       loose = data.frame(doi = character(), raw = character()),
       linked = data.frame(doi = character(), address = character(), openalex_id = character()),
       known = data.frame(openalex_id = character(), display = character(), ror = character(),
                          country = character(), type = character()))
}

.in_bind_tables <- function(parts) {
  empty <- .in_no_tables()
  stats::setNames(lapply(names(empty), \(n) {
    pieces <- c(list(empty[[n]]), lapply(parts, `[[`, n))
    if (n == "asked") unique(unlist(pieces)) else {
      out <- do.call(rbind, pieces)
      rownames(out) <- NULL
      out
    }
  }), names(empty))
}

# One file of the cache, or the condition that kept it from being read: a
# file cut short, one that is not R data, or one that does not hold the tables
# of .in_no_tables().
.in_cache_shard <- function(file) {
  part <- tryCatch(readRDS(file), error = \(e) e, warning = \(w) w)
  if (inherits(part, "condition")) return(simpleError(conditionMessage(part)))
  empty <- .in_no_tables()
  tables <- setdiff(names(empty), "asked")
  whole <- is.list(part) && all(names(empty) %in% names(part)) && is.character(part$asked) &&
    all(vapply(tables, \(n) is.data.frame(part[[n]]) && all(names(empty[[n]]) %in% names(part[[n]])), logical(1)))
  if (whole) part else simpleError("it does not hold the tables of OpenAlex's answers")
}

# The answers the cache holds, file by file in the order of their names. A
# file that cannot be read is passed over with a warning that names it, and
# its papers are asked for again; the other files are read. Two runs at the
# same time may both have asked about a paper: its rows are read from the
# first file that has it, so that no institution is counted twice.
.in_cache_read <- function(cache) {
  if (is.null(cache) || !dir.exists(cache)) return(list())
  files <- sort(list.files(cache, pattern = "^round-.*\\.rds$", full.names = TRUE))
  shards <- lapply(files, .in_cache_shard)
  bad <- vapply(shards, inherits, logical(1), what = "error")
  if (any(bad)) {
    warning(warningCondition(
      sprintf("%d file(s) of the OpenAlex cache could not be read and are passed over; their papers are asked for again: %s",
              sum(bad), paste(sprintf("%s (%s)", files[bad], vapply(shards[bad], conditionMessage, character(1))),
                              collapse = "; ")),
      class = "scientometrics_cache_unreadable", files = files[bad], call = NULL))
  }
  Reduce(\(read, part) {
    seen <- unlist(lapply(read, `[[`, "asked"), use.names = FALSE)
    fresh <- \(table) table[!table$doi %in% seen, , drop = FALSE]
    c(read, list(list(asked = setdiff(part$asked, seen), direct = fresh(part$direct), loose = fresh(part$loose),
                      linked = fresh(part$linked), known = part$known)))
  }, shards[!bad], list())
}

# One round of answers, kept as a file of its own: the name carries the time,
# the round, the process and a random part, so that two runs never choose the
# same one, and the file appears whole or not at all (.rds_publish()). A round
# that cannot be kept is said and asked for again next time; the run goes on
# with the answers it has.
.in_cache_write <- function(part, cache, stamp, round) {
  file <- tempfile(sprintf("round-%s-%05d-%d-", stamp, round, Sys.getpid()), tmpdir = cache, fileext = ".rds")
  tryCatch(.rds_publish(part, file), scientometrics_not_written = \(e) {
    warning(warningCondition(
      sprintf("OpenAlex's answers about %d paper(s) are not kept in the cache and will be asked for again: %s",
              length(part$asked), conditionMessage(e)),
      class = "scientometrics_cache_not_written", call = NULL))
  })
  invisible(file)
}

# What OpenAlex says about `dois`: from the cache, and asked for those not in
# it. Each round of requests is saved to the cache as one file before the
# next starts, so an interrupted run keeps what it fetched.
.in_fetch <- function(dois, mailto, cache, progress = .bb_progress("institutions", FALSE)) {
  store <- .in_bind_tables(.in_cache_read(cache))
  wanted <- setdiff(dois, store$asked)
  if (length(wanted) > 0L) {
    plain <- wanted[!grepl("[,|]", wanted)]
    batches <- c(split(plain, ceiling(seq_along(plain) / .in_batch_size)), as.list(setdiff(wanted, plain)))
    rounds <- split(seq_along(batches), ceiling(seq_along(batches) / .in_round_size))
    if (!is.null(cache)) dir.create(cache, recursive = TRUE, showWarnings = FALSE)
    stamp <- format(Sys.time(), "%Y%m%d-%H%M%S")
    done <- cumsum(vapply(rounds, \(round) length(unlist(batches[round])), integer(1)))
    progress$stage("OpenAlex asked", total = length(wanted), unit = "papers")
    # The rounds run one after another, and each is written to the cache before
    # the next is asked, so an interrupted run loses at most one round.
    parts <- lapply(seq_along(rounds), \(k) {
      round <- rounds[[k]]
      replies <- .in_ask_openalex(batches[round], mailto)
      bad <- vapply(replies, inherits, logical(1), what = "error")
      works <- unlist(lapply(replies[!bad], \(r) if (is.null(r)) list() else r$results %||% list(r)),
                      recursive = FALSE)
      part <- .in_tables(works)
      part$asked <- unlist(batches[round][!bad], use.names = FALSE)
      if (!is.null(cache) && length(part$asked) > 0L) .in_cache_write(part, cache, stamp, k)
      progress$tick(done[[k]])
      list(part = part, failed = sum(bad), reasons = vapply(replies[bad], conditionMessage, character(1)))
    })
    store <- .in_bind_tables(c(list(store), lapply(parts, `[[`, "part")))
    failed <- sum(vapply(parts, `[[`, integer(1), "failed"))
    reasons <- unique(unlist(lapply(parts, `[[`, "reasons"), use.names = FALSE))
    if (failed > 0L) {
      warning(warningCondition(
        sprintf("%d of %d OpenAlex request(s) failed (%s); those papers fall back to their addresses",
                failed, length(batches), paste(reasons, collapse = "; ")),
        class = "scientometrics_openalex_failed", call = NULL))
    }
  }
  keep <- \(t) t[t$doi %in% dois, , drop = FALSE]
  tables <- list(asked = intersect(store$asked, dois), direct = keep(store$direct), loose = keep(store$loose),
                 linked = keep(store$linked))
  tables$known <- store$known[store$known$openalex_id %in% c(tables$direct$openalex_id, tables$linked$openalex_id), ]
  tables$known <- tables$known[!duplicated(tables$known$openalex_id), ]
  tables
}

# Asks OpenAlex about each batch of DOIs, ten requests at a time and at most
# ten a second. Each reply is the parsed JSON, NULL (not found) or an error.
.in_ask_openalex <- function(batches, mailto) {
  polite <- if (is.null(mailto)) list() else list(mailto = mailto)
  requests <- lapply(batches, \(batch) {
    if (length(batch) == 1L && grepl("[,|]", batch)) {
      .in_request(sprintf("https://api.openalex.org/works/doi:%s", utils::URLencode(batch, reserved = TRUE)),
                  c(list(select = "doi,authorships"), polite))
    } else {
      .in_request("https://api.openalex.org/works", c(list(
        filter = paste0("doi:", paste(batch, collapse = "|")),
        select = "doi,authorships", `per-page` = .in_batch_size), polite))
    }
  })
  responses <- httr2::req_perform_parallel(requests, on_error = "continue", progress = FALSE, max_active = 10L)
  lapply(responses, .in_reply)
}

.in_request <- function(url, query) {
  do.call(httr2::req_url_query, c(list(httr2::request(url)), query)) |>
    httr2::req_user_agent("scientometrics (https://github.com/mohsaqr/scientometrics)") |>
    httr2::req_timeout(.au_timeout) |>
    httr2::req_throttle(capacity = 10, fill_time_s = 1, realm = "api.openalex.org") |>
    httr2::req_retry(max_tries = 3, retry_on_failure = TRUE,
                     is_transient = \(resp) httr2::resp_status(resp) %in% c(500L, 502L, 503L, 504L) ||
                       (httr2::resp_status(resp) == 429L && .au_wait(resp) <= .au_timeout)) |>
    httr2::req_error(is_error = \(resp) FALSE)
}

.in_reply <- function(resp) {
  if (inherits(resp, "error")) return(resp)
  status <- httr2::resp_status(resp)
  if (status == 404L) return(NULL)
  if (status == 429L) {
    return(simpleError(sprintf("OpenAlex request limit reached, try again in %.1f hours", .au_wait(resp) / 3600)))
  }
  if (status != 200L) return(simpleError(sprintf("HTTP %d", status)))
  httr2::resp_body_json(resp, simplifyVector = FALSE)
}

# OpenAlex works as tables: `direct` (each institution named on a work, in
# author order), `loose` (the addresses of authors it names no institution
# for), `linked` (addresses it linked to exactly one institution) and
# `known` (the institutions).
.in_tables <- function(works) {
  out <- .in_no_tables()
  if (length(works) == 0L) return(out)
  doi <- tolower(sub("^https://doi.org/", "", vapply(works, \(w) w$doi %||% NA_character_, character(1))))
  works <- works[!is.na(doi)]
  doi <- doi[!is.na(doi)]
  field <- \(items, name, strip = "") {
    vapply(items, \(i) sub(strip, "", i[[name]] %||% NA_character_), character(1), USE.NAMES = FALSE)
  }
  authorships <- unlist(lapply(works, `[[`, "authorships"), recursive = FALSE)
  owner <- rep(doi, vapply(works, \(w) length(w$authorships), integer(1)))

  institutions <- lapply(authorships, `[[`, "institutions")
  flat <- unlist(institutions, recursive = FALSE)
  id <- field(flat, "id", "^https://openalex.org/")
  named <- !is.na(id)
  out$direct <- data.frame(doi = rep(owner, lengths(institutions))[named], openalex_id = id[named])
  out$known <- unique(data.frame(openalex_id = id[named], display = field(flat, "display_name")[named],
                                 ror = field(flat, "ror", "^https://ror.org/")[named],
                                 country = field(flat, "country_code")[named], type = field(flat, "type")[named]))

  bare <- lengths(institutions) == 0L
  raw <- lapply(authorships[bare], \(a) as.character(unlist(a$raw_affiliation_strings)))
  out$loose <- data.frame(doi = rep(owner[bare], lengths(raw)), raw = as.character(unlist(raw)))

  affiliations <- lapply(authorships, `[[`, "affiliations")
  flat_aff <- unlist(affiliations, recursive = FALSE)
  ids <- lapply(flat_aff, \(f) as.character(unlist(f$institution_ids)))
  one <- lengths(ids) == 1L
  out$linked <- data.frame(doi = rep(owner, lengths(affiliations))[one],
                           address = field(flat_aff[one], "raw_affiliation_string"),
                           openalex_id = sub("^https://openalex.org/", "", as.character(unlist(ids[one]))))
  out
}

# ---- from tables and addresses to rows -------------------------------------

# One row per paper and institution, from OpenAlex where it names
# institutions, else from the addresses; `known` names the institutions.
.in_build <- function(address_column, dois, tables) {
  known <- tables$known
  # OpenAlex's own disambiguation, "Amazon (United States)", goes; homonyms
  # get a country code instead, and those still alike a number, so that two
  # IDs never share a name.
  known$institution <- .in_name(sub("\\s*\\([^)]*\\)$", "", known$display))
  twin <- known$institution %in% known$institution[duplicated(known$institution)] & !is.na(known$country)
  known$institution[twin] <- paste0(known$institution[twin], ", ", known$country[twin])
  known <- known[order(known$openalex_id, method = "radix"), ]
  rank <- stats::ave(seq_along(known$institution), known$institution, FUN = seq_along)
  known$institution[rank > 1L] <- sprintf("%s (%d)", known$institution[rank > 1L], rank[rank > 1L])

  by_address <- .in_unique_lookup(.in_key(tables$linked$address), tables$linked$openalex_id)
  # Names learned from OpenAlex's linked addresses count only when the part
  # names a university: a faculty or institute name ("COLLEGE OF SOFTWARE")
  # recurs across universities.
  parsed <- .in_extract(tables$linked$address, tier = TRUE)
  learned <- parsed$tier == 1L
  by_name <- .in_unique_lookup(
    c(.in_key(known$display), .in_key(known$display, mangled = TRUE), .in_key(parsed$part[learned])),
    c(known$openalex_id, known$openalex_id, tables$linked$openalex_id[learned]))

  papers <- data.frame(paper = seq_along(dois), doi = dois)[!is.na(dois), ]
  direct <- tables$direct
  direct$order <- seq_len(nrow(direct))
  direct <- merge(papers, direct, by = "doi")
  covered <- unique(direct$paper)
  loose <- tables$loose
  loose$order <- seq_len(nrow(loose))
  loose <- merge(papers[papers$paper %in% covered, ], loose, by = "doi")
  loose <- loose[order(loose$paper, loose$order), ]
  # Web of Science writes the authors before each address, "[KIM, J; LEE, A]
  # UNIV OULU": the list goes before splitting, its ";" would split the address.
  split_addresses <- .kw_split(gsub("\\[[^]]*\\]\\s*", "", as.character(address_column)))
  uncovered <- setdiff(seq_along(split_addresses), covered)
  text <- data.frame(paper = c(loose$paper, rep(uncovered, lengths(split_addresses[uncovered]))),
                     address = c(loose$raw, as.character(unlist(split_addresses[uncovered]))))
  resolved <- .in_resolve(text$address, by_address, by_name)
  left_out <- sum(is.na(resolved$stage) & is.na(resolved$openalex_id) & !is.na(text$address))

  rows <- rbind(
    data.frame(paper = direct$paper, address = rep(NA_character_, nrow(direct)),
               stage = rep(NA_character_, nrow(direct)), openalex_id = direct$openalex_id,
               source = rep("openalex", nrow(direct)), kind = rep(1L, nrow(direct)), order = direct$order),
    data.frame(paper = text$paper, address = text$address, stage = resolved$stage,
               openalex_id = resolved$openalex_id, source = resolved$source,
               kind = rep(2L, nrow(text)), order = seq_len(nrow(text))))
  rows <- rows[!is.na(rows$openalex_id) | (!is.na(rows$stage) & nzchar(rows$stage)), ]
  rows <- rows[order(rows$paper, rows$kind, rows$order, method = "radix"),
               c("paper", "address", "stage", "openalex_id", "source")]
  list(rows = rows, known = known, left_out = left_out, by_address = by_address, by_name = by_name)
}

# Each address resolved once, however often it is written.
# The conservative reading of an address. The part that names a university is
# taken; failing that the part a weaker word marks (a hospital, an institute);
# failing that the first part, as written. One thing only is refused: a part
# that is plainly not an institution (a department or faculty, a job title, a
# place, the bare word "University"), because as a name it would join the
# papers of many institutions. Such an address gives no institution, and is
# listed. Nothing is rewritten and nothing is guessed.
.in_unit <- paste0("^(DEPARTMENT|DEPT|DEPARTAMENTO|FACULTY|FACULTAD|FACULDADE|(GRADUATE )?SCHOOL OF|DIVISION|SECTION|",
                   "UNIT|PROGRAM|PROGRAMME|CHAIR|GROUP|LABORATORY|LAB|CENT(ER|RE|RO) (FOR|OF)|INSTITUTE (FOR|OF)|",
                   "COLLEGE OF|PROFESSOR|ASSOCIATE|ASSISTANT|LECTURER|SENIOR|INDEPENDENT|RESEARCHER|STUDENT)\\b")
.in_bare <- "^(THE )?(UNIVERSITY|UNIVERSIDAD|UNIVERSITE|UNIVERSITAT|COLLEGE|INSTITUTE|HOSPITAL|UNIVERSITY HOSPITAL|ACADEMY)$"

# Why a picked part is not taken as an institution, or NA when it is. A part
# that names a university is never a unit, whatever word it begins with (LAB
# University of Applied Sciences).
.in_refusal <- function(part, tier) {
  ifelse(is.na(part), NA_character_,
  ifelse(toupper(part) %in% toupper(.sc_countries), "a place",
  ifelse(grepl(.in_bare, part, perl = TRUE), "the bare word",
  ifelse(tier != 1L & grepl(.in_unit, part, perl = TRUE), "a unit or a title", NA_character_))))
}

.in_resolve <- function(addresses, by_address, by_name) {
  distinct <- unique(addresses)
  picked <- .in_extract(distinct, tier = TRUE)
  part <- picked$part
  # Left out unless the user includes units: such a name would join institutions.
  if (!"units" %in% .kw_state$same) part[!is.na(.in_refusal(part, picked$tier))] <- NA_character_
  via_address <- unname(by_address[.in_key(distinct)])
  via_name <- unname(by_name[.in_key(part)])
  id <- ifelse(!is.na(via_address), via_address, via_name)
  source <- ifelse(!is.na(via_address), "openalex address", ifelse(!is.na(via_name), "openalex name", "address"))
  at <- match(addresses, distinct)
  data.frame(stage = .in_name(part)[at], openalex_id = id[at], source = source[at])
}

# ---- the sheet ----------------------------------------------------------------

# Writes the sheet for institutions in `min_papers` or more papers: their
# confirmed merges and candidates, none applied, and the prompt beside it.
.in_write_sheet <- function(run, min_papers, path) {
  rows <- run$rows
  terms <- unique(rows$institution)
  at <- match(rows$institution, terms)
  once <- !duplicated(paste(rows$paper, at))
  papers <- tabulate(at[once], nbins = length(terms))
  id_of <- rows$openalex_id[match(terms, rows$institution)]

  eligible <- which(papers >= min_papers)
  candidates <- terms[eligible]
  none <- data.frame(a = integer(), b = integer(), source = character())
  found <- .kw_candidates(candidates, papers[eligible], none, fixed = !is.na(id_of[eligible]))
  member <- which(found$group %in% found$group[duplicated(found$group)] & found$group != seq_along(candidates))
  proposed <- data.frame(institution = candidates[member], name = candidates[found$group[member]],
                         status = rep("needs_revision", length(member)), papers = papers[eligible][member],
                         source = found$source[member], stringsAsFactors = FALSE)

  # Confirmed: each name from address text that a confirmed step gave
  # another name.
  moved <- !is.na(rows$stage) & rows$stage != rows$institution
  pair <- paste(rows$stage, rows$institution, sep = "\r")[moved]
  first <- !duplicated(pair)
  pair_papers <- tapply(rows$paper[moved], factor(pair, levels = unique(pair)), \(p) length(unique(p)))
  how <- ifelse(rows$source %in% c("openalex address", "openalex name"), rows$source,
                ifelse(rows$mapped != rows$stage, "your table", "same spelling"))
  done <- data.frame(institution = rows$stage[moved][first], name = rows$institution[moved][first],
                     status = rep("confirmed", sum(first)), papers = as.integer(pair_papers),
                     source = how[moved][first], stringsAsFactors = FALSE)
  done <- done[papers[match(done$name, terms)] >= min_papers, ]

  alone <- setdiff(candidates, c(proposed$institution, proposed$name, done$name, done$institution))
  single <- data.frame(institution = alone, name = alone, status = rep("single", length(alone)),
                       papers = papers[match(alone, terms)], source = rep(NA_character_, length(alone)),
                       stringsAsFactors = FALSE)
  sheet <- rbind(proposed, done, single)
  rank <- match(sheet$status, c("single", "confirmed", "needs_revision"))
  name_papers <- papers[match(sheet$name, terms)]
  sheet <- sheet[order(-name_papers, sheet$name, rank, -sheet$papers, sheet$institution, method = "radix"), ]
  example <- ifelse(sheet$status == "confirmed",
                    .kr_clip(rows$address[match(sheet$institution, rows$stage)], 150L),
                    .kr_clip(rows$address[match(sheet$institution, ifelse(is.na(rows$address), NA, rows$institution))],
                             150L))
  sheet <- data.frame(group = match(sheet$name, unique(sheet$name)), name = sheet$name,
                      institution = sheet$institution, institution_backup = sheet$institution,
                      status = sheet$status, merge = rep("", nrow(sheet)), papers = sheet$papers,
                      openalex_id = id_of[match(sheet$institution, terms)], source = sheet$source,
                      example = example, stringsAsFactors = FALSE)
  rownames(sheet) <- NULL

  prompt <- .in_prompt()
  prompt_file <- sub("\\.(csv|xlsx)$", "_prompt.txt", path, ignore.case = TRUE)
  writeLines(enc2utf8(prompt), prompt_file, useBytes = TRUE)
  if (grepl("\\.csv$", path, ignore.case = TRUE)) {
    .kr_write_csv(sheet, path)
  } else {
    writexl::write_xlsx(list(decisions = sheet, prompt = data.frame(prompt = strsplit(prompt, "\n")[[1L]])), path)
  }
  message(sprintf(paste0("%s: %d groups and single institutions, %d confirmed merges and %d to check, ",
                         "institutions in %s or more papers. Nothing is merged yet: write yes or no in the column `merge`",
                         ", then institution_merge(data, decisions = \"%s\"). A prompt for a model is in %s."),
                  basename(path), length(unique(sheet$group)), sum(sheet$status == "confirmed"),
                  sum(sheet$status == "needs_revision"), format(min_papers), basename(path), basename(prompt_file)))
}

# The instructions for a model (or a person) checking the sheet.
.in_prompt <- function() {
  paste(
    "Review institution merges for a bibliometric study.",
    "",
    "Each row proposes merging `institution` into `name`. `example` is an author address naming `institution`.",
    "",
    "In the column `merge`, write yes or no on every row:",
    "- yes: the same organisation (spelling variant, abbreviation, acronym, translation, or former name).",
    "- no: a different organisation, a part of it (department, faculty, school or hospital), a parent or",
    "  sister organisation, or uncertain.",
    "",
    "By `status`:",
    "- needs_revision: yes or no.",
    "- confirmed: yes, unless the merge is incorrect (no).",
    "- single: no (nothing to merge).",
    "",
    "Change no other column.",
    sep = "\n")
}

# ---- address helpers ----------------------------------------------------------

# Address parts naming an institution, strongest first: a university, then a
# college, academy or hospital (a "COLLEGE OF ..." is often a faculty inside a
# university), then an institute, centre, lab or company.
.in_university <- "UNIV|POLITEC|POLYTECH|HOCHSCHULE|ECOLE|ESCUELA|INSTITUTE OF TECHNOLOGY"
.in_college <- "COLL|ACAD|HOSP|SCUOLA"
.in_secondary <- paste0("INST|CENT(ER|RE|RO)\\b|\\bCTR\\b|\\bLAB|RESEARCH|FOUNDATION|COUNCIL|ASSOCIATION|",
                        "ORGANI[SZ]ATION|AGENCY|MINISTRY|CORPORATION|COMPANY|\\bINC\\b|\\bLTD\\b|",
                        "GMBH|AUTHORITY|MUSEUM|LIBRAR|CLINIC")

# The institution part of each address (after Aria & Cuccurullo's
# bibliometrix, as in carm-biblio): the first comma-separated part of the
# strongest kind above, else the first part longer than three letters. Parts
# starting with a digit (postcodes) or holding only a legal form (INC, LTD)
# are skipped. `tier` says which kind matched: 1 university, 2 college, 3
# institute, 4 none.
.in_extract <- function(addresses, tier = FALSE) {
  # Every part of every address in one vector, so that each pattern is looked for once over all of them.
  pieces <- strsplit(toupper(addresses), ",", fixed = TRUE)
  owner <- rep.int(seq_along(pieces), lengths(pieces))
  parts <- trimws(gsub("\\s+", " ", unlist(pieces, use.names = FALSE)))
  usable <- nzchar(parts) & !grepl("^[0-9]", parts) & !grepl("^(INC|LTD|LLC|GMBH|CORP|CO|PLC|SA|AG|BV)\\.?$", parts)
  owner <- owner[usable]
  parts <- parts[usable]
  # The words are looked for without their accents: POLITÉCNICA is POLITECNICA.
  plain <- .bb_on_unique(parts, \(written) {
    turned <- .bb_translit(written)
    ifelse(is.na(turned), written, gsub("[\"'^~`]", "", turned))
  })
  # The level of each part: 1 a university, 2 a college or hospital, 3 another body, 4 none of these.
  # The three patterns from the most specific; each is looked for only in the parts no earlier one named.
  for_level <- list(.in_university, .in_college, .in_secondary)
  level <- Reduce(\(level, i) {
    open <- which(level == 4L)
    level[open[grepl(for_level[[i]], plain[open], perl = TRUE)]] <- i
    level
  }, seq_along(for_level), rep(4L, length(parts)))
  n <- length(addresses)
  # Of each address the first part at its best level; with no level, the first part longer than three letters, else the first.
  best <- tapply(level, owner, min)
  best_level <- rep(4L, n)
  best_level[as.integer(names(best))] <- as.integer(best)
  at_best <- level == best_level[owner]
  long <- nchar(parts) > 3L
  first_of <- \(which) {
    found <- rep(NA_integer_, n)
    rows <- which(which)
    taken <- rows[!duplicated(owner[rows])]
    found[owner[taken]] <- taken
    found
  }
  chosen <- first_of(at_best & level < 4L)
  fallback <- first_of(long)
  fallback[is.na(fallback)] <- first_of(rep(TRUE, length(parts)))[is.na(fallback)]
  pick <- ifelse(is.na(chosen), fallback, chosen)
  part <- ifelse(is.na(pick), NA_character_, parts[pick])
  if (!tier) return(part)
  list(part = part, tier = ifelse(is.na(chosen), 4L, best_level))
}

# A name as the keyword cleaner writes it, so that replacement tables and
# review sheets match: upper case, entities and dashes fixed, brackets out.
.in_name <- function(x) .kw_brackets(.kw_normalise(x))$term

# The matching key of a name or address: brackets dropped, then the keyword
# key (punctuation, spaces and accents gone). `mangled` instead deletes
# accented letters, as bibliometrix does to Scopus addresses
# (UNIVERSITAT -> UNIVERSITT), so that such addresses still find the name.
.in_key <- function(x, mangled = FALSE) {
  x <- gsub("\\s*\\([^)]*\\)", "", x)
  if (mangled) x <- iconv(x, "UTF-8", "ASCII", sub = "")
  .kw_key(x)
}

# Keys that point to one value only; a key seen with two values is dropped.
.in_unique_lookup <- function(keys, values) {
  ok <- !is.na(keys) & nzchar(keys) & !is.na(values)
  pairs <- unique(data.frame(key = keys[ok], value = values[ok]))
  pairs <- pairs[!pairs$key %in% pairs$key[duplicated(pairs$key)], ]
  stats::setNames(pairs$value, pairs$key)
}

#' Clean institution names
#'
#' @description
#' Gives each institution one name in `AU_UN` and returns the data frame,
#' ready for bibliometrix. Institutions are identified by their OpenAlex
#' institution ID: for every paper with a DOI, OpenAlex says which
#' institutions its authors belong to.
#'
#' The confirmed steps, applied with no review:
#' 1. **OpenAlex ID**: the institutions OpenAlex links to a paper's authors,
#'    under OpenAlex's name. Two institutions OpenAlex keeps apart that share
#'    a name get their country code (`NORTHEASTERN UNIVERSITY, US`,
#'    `NORTHEASTERN UNIVERSITY, CN`).
#' 2. **Address OpenAlex linked**: an address OpenAlex linked to one
#'    institution on any paper gets that institution on every paper
#'    (`source` `openalex address`).
#' 3. **OpenAlex name**: otherwise the institution part of the address is
#'    taken (the part naming a university, college, academy or hospital, else
#'    an institute, centre, lab or company, else the first part); if it is
#'    the name of one institution OpenAlex knows, accents lost or not, it is
#'    that institution (`openalex name`).
#' 4. **Address**: otherwise that part is kept as written, cleaned as
#'    [keyword_clean()] cleans keywords, your `replace` tables applied, and
#'    names written differently (case, punctuation, accents, spaces, plural)
#'    made one. A name that becomes an identified institution's name joins
#'    it.
#'
#' Papers OpenAlex does not cover, and authors it gives only an address for,
#' go through steps 2 to 4. Two institutions OpenAlex identified are never
#' merged.
#'
#' OpenAlex's answers are kept in `cache`, so a second run, or a run that
#' stopped, asks only for the papers not asked yet. Requests run ten at a
#' time, at most ten a second (OpenAlex's limit), 100 DOIs each. Each round
#' of answers is one file of the cache, written whole or not at all under a
#' name no other run chooses, so that runs at the same time lose nothing; a
#' paper two runs both asked about is read once.
#'
#' `level = "all"` merges nothing: it returns `data` unchanged and writes
#' every merge to the `decisions` sheet, for a person or a model to check
#' outside R, with a short prompt beside it, as [keyword_clean()] does. The
#' sheet has one group per `name` (the institution the group becomes): its
#' `confirmed` merges (steps 2 to 4) and its `needs_revision` candidates,
#' found as [keyword_clean()] finds them (`source`: `spelling`,
#' `word order`, `ngram`, `stem`, `initials`). An identified institution is
#' always the `name` of its group. Only institutions in at least `min_papers`
#' papers go to the sheet, each of them, grouped or alone (`single`). Bring
#' it back with [institution_merge()].
#'
#' @param data A data frame with one row per paper, such as a bibliometrix
#'   data frame.
#' @param affiliations The column of author addresses, `;`-separated.
#'   Default `"C1"`.
#' @param doi The DOI column. Default `"DI"`.
#' @param level `"confirmed"` (default) or `"all"`; see above.
#' @param decisions With `level = "all"`: the sheet to write, a new path
#'   ending in `.xlsx` or `.csv` (an existing file is never replaced). Its
#'   columns: `group`, `name`, `institution`, `institution_backup` (a copy of
#'   `institution` that [institution_merge()] matches on), `status`
#'   (`single`, `confirmed`, `needs_revision`), `papers`, `openalex_id`,
#'   `source` and `example` (an address naming the institution). The model
#'   or person checking it adds a column `merge`. The prompt goes to
#'   `<sheet>_prompt.txt` and, in an `.xlsx`, to a second tab `prompt`.
#' @param min_papers Only institutions in at least this many papers go into
#'   the sheet. Default 5.
#' @param replace Your replacement table for names from address text: a data
#'   frame with columns `OLD` and `NEW`, or the path to a `.csv`, `.xlsx` or
#'   `.xls` file holding one, as in [keyword_clean()]. It never renames an
#'   identified institution; a name renamed to an identified institution's
#'   name joins it.
#' @param include A name written with and without a leading `The` is one
#'   name when both are in the data and written from the same country; the
#'   message counts them. Beyond that:
#'   what is taken as the same institution, or as an institution
#'   at all, beyond the conservative default (capitals and spacing only; a
#'   part that is plainly a unit, a title or a place is left out and
#'   counted). The kinds of [keyword_clean()]
#'   (`"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"`, `"brackets"`),
#'   `"units"` (keep those parts as names), or `"all"`. [institution_list()]
#'   shows what each address became and why.
#' @param openalex Ask OpenAlex (`TRUE`)? Default `FALSE`: nothing is sent
#'   anywhere unless asked. With `FALSE` every
#'   institution comes from the address text.
#' @param cache A folder for OpenAlex's answers, or `NULL` to keep none.
#'   Default: a folder in [tools::R_user_dir()]. Delete it to ask again.
#' @param mailto An e-mail address for OpenAlex's polite pool (faster, more
#'   reliable). Sent only to OpenAlex, and only when you give it.
#' @param output `"minimal"` returns `data` with `AU_UN` written
#'   and nothing else added. `"all"` (default) also adds `AU_UN_ID` (the OpenAlex IDs
#'   of each paper's institutions, `;`-separated, `NA` where none) and, when
#'   `data` has an `AU_UN` already, `AU_UN_ORIGINAL`.
#'
#' @return With `level = "confirmed"`: `data`, same class and rows, with
#'   `AU_UN` (each paper's institutions, `"; "`-separated, in author order,
#'   `NA` where none) added or replaced; with `output = "all"`, plus the
#'   columns above. With `level = "all"`: `data` unchanged, invisibly (the sheet is the
#'   result). A message counts the institutions found each way.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a missing or non-character column, a bad
#' `openalex`, `mailto`, `cache` or `min_papers`, `decisions` given with
#' `level = "confirmed"` or missing or existing with `"all"`, and the
#' `replace` errors of [keyword_clean()]; `scientometrics_missing_package` when
#' `openalex = TRUE` without httr2, or for `.xlsx` without readxl / writexl.
#' Failed OpenAlex requests warn `scientometrics_openalex_failed`; those papers
#' fall back to their addresses and are asked again on the next run. A file
#' of the cache that cannot be read warns `scientometrics_cache_unreadable`,
#' naming it: it is passed over, its papers are asked for again and the other
#' files are read. Answers that cannot be written to the cache warn
#' `scientometrics_cache_not_written` and are used for this run.
#'
#' @references
#' Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index of
#' scholarly works, authors, venues, institutions, and concepts.
#' *arXiv*. \doi{10.48550/arXiv.2205.01833}
#'
#' @examples
#' papers <- data.frame(
#'   TI = c("Paper one", "Paper two", "Paper three"),
#'   DI = NA_character_,
#'   C1 = c("DEPARTMENT OF COMPUTING, UNIVERSITY OF TURKU, TURKU, FINLAND",
#'          "SCHOOL OF EDUCATION, UNIVERSITY OF EASTERN FINLAND, JOENSUU, FINLAND",
#'          "UNIVERSITY-OF-TURKU, FINLAND; UNIV EASTERN FINLAND, FINLAND")
#' )
#' institutions_clean(papers, openalex = FALSE)
#'
#' # Every merge to a sheet, for a person or a model to check.
#' sheet <- tempfile(fileext = ".csv")
#' unchanged <- institutions_clean(papers, level = "all", decisions = sheet, min_papers = 1,
#'                                 openalex = FALSE)
#' utils::read.csv(sheet)
#'
#' @seealso [institution_merge()], [author_clean()], [keyword_clean()]
#' @noRd
.in_verb <- .bb_tidy_verb(.institutions_clean)

#' Apply a checked sheet of institution names
#'
#' `institution_merge()` reads institutions from the addresses as
#' [institution_clean()] does, then applies a sheet of merges that a person,
#' a language model or a tool such as OpenRefine has checked. The sheet
#' has the columns `name`, `institution`, `institution_backup`, `status` and
#' `merge`. A sheet written by [institution_clean()], with `from`, `to` and
#' `merge`, is applied by [data_replace()].
#'
#' A sheet is read one of two ways. With `by = "merge"`, each row answers
#' `yes` or `no` in `merge_column`: a `needs_revision` row marked `yes`
#' becomes its `name` (and joins it when the name is an institution OpenAlex
#' identified); a `confirmed` row becomes its `name` unless marked `no`, read
#' from the sheet, so that the merges OpenAlex found when the sheet was written
#' hold also with `openalex = FALSE`; a `confirmed` row marked `no` keeps its
#' own name, also when it came to an identified institution by its address or
#' name; a `needs_revision` row not marked `yes` is not merged. A merge of the
#' sheet whose spelling is still an institution of the result raises a warning
#' of class `scientometrics_merge_unapplied`. The sheet decides nothing it
#' leaves open: a spelling it gives two names (one spelling in two groups) is
#' merged only when both end at one name through the rest of the sheet, and
#' otherwise keeps its own, named by a warning of class
#' `scientometrics_replace_conflict`. With `by = "edit"`, every row whose
#' `institution` no longer equals its untouched `institution_backup` becomes
#' the new text; an edited `confirmed` row moves only that spelling, and the
#' names of identified institutions never change. Pass the same arguments as
#' to [institution_clean()], so that the same names are read.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper.
#' @param decisions The checked sheet: a data frame, or the path of the
#'   `.csv`, `.xlsx` or `.xls` file.
#' @param by `"merge"` (the default) reads the answers in `merge_column`;
#'   `"edit"` reads the edits of `institution` against `institution_backup`.
#' @param affiliations The column of addresses. Default `"C1"`, the
#'   bibliometrix tag of the tidy column `addresses`.
#' @param doi The column of DOIs, read only with `openalex = TRUE`. Default
#'   `"DI"`, the tag of the tidy column `doi`.
#' @param replace A table of replacements for the names read from the
#'   addresses, as in [institution_clean()]. Default `NULL`.
#' @param openalex `TRUE` asks OpenAlex, as in [institution_clean()]; its
#'   answers come from the cache when it holds them. Default `FALSE`: nothing
#'   leaves the computer.
#' @param cache With `openalex = TRUE`, the folder where OpenAlex's answers
#'   are kept, or `NULL` to keep none. Default: a folder under
#'   [tools::R_user_dir()].
#' @param mailto With `openalex = TRUE`, an e-mail address for OpenAlex's
#'   polite pool. Default `NULL`.
#' @param output `"all"` (the default) adds `institutions_id` and, when the
#'   data has `institutions` already, `institutions_original`; `"minimal"`
#'   writes `institutions` and adds nothing else.
#' @param merge_column With `by = "merge"`, the column of `yes` and `no`
#'   answers. Default `"merge"`. Several columns, such as
#'   `c("merge_KB", "merge_LLM")`, are read in order: on each row the first
#'   with an answer decides. Not read with `by = "edit"`.
#' @param include The kinds of difference merged without asking, as in
#'   [institution_clean()]. Default `"conservative"`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `data.frame`, the bibliography in tidy columns, one row per
#'   paper and in the same order, with `institutions` (the institutions of
#'   the paper, joined by `"; "`, `NA` for a paper without one) and, with
#'   `output = "all"`, `institutions_id` (the OpenAlex ID of each, the text
#'   `NA` for one not identified) and `institutions_original`, as from
#'   [institution_clean()]. A message counts the merges applied and the
#'   confirmed merges undone.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   papers, when `affiliations` is not in it, when `decisions` is missing or
#'   is not a data frame or the path of a file that exists; with
#'   `by = "merge"`, for a sheet without `name`, `status`, every column of
#'   `merge_column` and `institution_backup` (or `institution`), for an
#'   answer other than empty, `yes` or `no`, and for a `merge_column` that is
#'   not distinct column names; with `by = "edit"`, for a sheet without
#'   `institution` and `institution_backup`; and for the arguments
#'   [institution_clean()] refuses. Raises `scientometrics_missing_package`
#'   for `openalex = TRUE` without httr2 and for an `.xlsx` file without
#'   readxl.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   addresses = c("UNIVERSITY OF TURKU, FINLAND", "TURKU UNIVERSITY, FINLAND",
#'                 "UNIVERSITY OF OULU, FINLAND"),
#'   year = 2020:2022
#' ))
#' # A checked sheet: TURKU UNIVERSITY is to become
#' # UNIVERSITY OF TURKU.
#' checked <- data.frame(name = "UNIVERSITY OF TURKU", institution = "TURKU UNIVERSITY",
#'                       institution_backup = "TURKU UNIVERSITY", status = "needs_revision",
#'                       merge = "yes")
#' institution_merge(papers, decisions = checked)
#'
#' # The same merge, as OpenRefine writes it: `institution` edited,
#' # `institution_backup` untouched.
#' edited <- data.frame(institution = "UNIVERSITY OF TURKU",
#'                      institution_backup = "TURKU UNIVERSITY")
#' institution_merge(papers, decisions = edited, by = "edit")
#' @seealso [institution_clean()] and [data_replace()] for sheets with `from`
#'   and `to`; [keyword_merge()], its counterpart for keywords.
#' @export
institution_merge <- .bb_tidy_verb(.institutions_merge)


#' List what each address became when its institution was read
#'
#' `institution_list()` is the record of how [institution_clean()] reads
#' institutions from address text: one row per distinct address, the part
#' taken as its institution, the rule that picked it, and whether and why the
#' part is left out. It answers the questions a reader of the cleaned
#' institutions asks: where did this name come from, and which addresses gave
#' none? Nothing in the data is changed.
#'
#' The part taken is the first part of the address of the strongest kind: a
#' university, then a college, academy or hospital, then an institute or
#' another organisation; with none of these, the first part longer than three
#' letters (rule `"first part"`). A part is left out when it is a place, a
#' bare word such as `UNIVERSITY`, or, unless a word marks it as a
#' university, a unit or a title (`Department of Medicine`). The country of
#' an address is its last part when that is a country. An institution name
#' written in addresses from more than one country is flagged: one name may
#' be two institutions (`Queen's University` in Canada and in the United
#' Kingdom). A Web of Science list of authors in square brackets before an
#' address is dropped first.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a
#'   bibliometrix data frame, one row per paper.
#' @param affiliations The column of addresses. Default `"addresses"`; the
#'   bibliometrix tag `"C1"` is read too.
#' @param sep The separator of the addresses of a paper. Default `";"`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `data.frame` with one row per distinct address (as written,
#'   trimmed), the addresses in most papers first, then in the order of the
#'   alphabet: `address`; `institution`, the part taken, in capitals;
#'   `rule`, the kind that picked it (`"university"`, `"college, academy or
#'   hospital"`, `"institute or organisation"` or `"first part"`); `kept`,
#'   `FALSE` when the default of [institution_clean()] leaves the part out;
#'   `reason`, why it is left out (`"a place"`, `"the bare word"`, `"a unit
#'   or a title"`), else `NA`; `papers`, the papers with the address;
#'   `country`, the last part of the address when it is a country, else `NA`;
#'   and `several_countries`, `TRUE` when addresses in more than one country
#'   give this institution.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   papers, when `affiliations` is not in it, and for an `affiliations` or
#'   `sep` that is not one non-empty string.
#'
#' @examples
#' papers <- data_tidy(data.frame(addresses = c(
#'   paste("Department of Physics, Queen's University, Kingston, Canada",
#'         "Queen's University, Belfast, United Kingdom", sep = "; "),
#'   "Department of Medicine, Springfield, United States",
#'   "Queen's University, Belfast, United Kingdom")))
#' found <- institution_list(papers)
#' found
#' # The addresses that give no institution, and why.
#' subset(found, !kept)
#' @seealso [institution_clean()], which takes the institutions;
#'   [country_extract()] for the countries of the addresses.
#' @export
institution_list <- function(data, affiliations = "addresses", sep = ";") {
  papers <- data_tidy(data)
  .bb_one_string(affiliations, "affiliations")
  .bb_one_string(sep, "sep")
  column <- if (affiliations %in% names(papers)) affiliations else .bb_tidy_names(affiliations)
  .bb_needs(papers, column)
  pieces <- strsplit(gsub("\\[[^]]*\\]\\s*", "", as.character(papers[[column]])), sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  address <- trimws(unlist(pieces, use.names = FALSE))
  keep <- !is.na(address) & nzchar(address)
  paper <- paper[keep]
  address <- address[keep]
  distinct <- unique(address)
  code <- match(address, distinct)
  once <- !duplicated(paste(paper, code))
  picked <- .in_extract(distinct, tier = TRUE)
  reason <- .in_refusal(picked$part, picked$tier)
  ending <- .sc_last_part(distinct)
  country <- ifelse(toupper(ending) %in% toupper(.sc_countries), ending, NA_character_)
  spread <- tapply(toupper(country), picked$part, \(names) length(unique(names[!is.na(names)])))
  table <- data.frame(address = distinct, institution = picked$part,
                      rule = c("university", "college, academy or hospital", "institute or organisation",
                               "first part")[picked$tier],
                      kept = is.na(reason) & !is.na(picked$part), reason = reason,
                      papers = tabulate(code[once], nbins = length(distinct)), country = country,
                      several_countries = unname(spread[picked$part] > 1L), stringsAsFactors = FALSE)
  table <- table[order(-table$papers, table$address), ]
  rownames(table) <- NULL
  table
}
