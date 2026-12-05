# ---- the cited references of exports, read file by file -------------------------------------------------------
#
# reference_extract() reads the references of a bibliography that is in memory. A corpus whose references do not
# fit there is read here from its files, one at a time: of each file the references are split, read and kept in a
# folder, in the parts a key is made of (.rf_work_parts()); what a key needs of the whole corpus (the keys with
# several volumes or several DOIs) is gathered from every file; then each file gives its rows of the table. The
# table is the one reference_extract() makes of the same files read together.

#' Read the cited references of exports into one table, file by file
#'
#' @description
#' `reference_read()` reads the cited references of a file, several files or
#' a folder of exports into the table every `reference_` verb takes: one row
#' per citing paper and cited work, with the year of each and the key that
#' tells cited works apart. It is [reference_extract()] for a corpus too
#' large to hold with its references: the files are read one at a time, and
#' the text of the references of the whole corpus is never in memory at once.
#'
#' @details
#' The table is the one `reference_extract(data_read(path))` gives with the
#' same `span`: the same rows in the same order, the same keys. `paper` is the row of the paper in
#' `data_read(path)`, so the table goes with the papers read by
#' `data_read(path, drop = "references")`, which fit where the papers with
#' their references do not.
#'
#' Each file is read for its references and years alone, its references
#' split and read (see [reference_extract()] for how), and what was read is
#' kept in `cache`. The key of a cited work depends on the other references
#' of the corpus (one first author, year and page in two volumes, or with
#' two DOIs, are two works), so the keys are made once every file is read,
#' and each file then gives its rows.
#'
#' With `spellings = "all"` each row holds its reference as the paper wrote
#' it, as [reference_extract()] does; the text of every distinct spelling is
#' then in memory. With `spellings = "one"` every row of a cited work holds
#' the first spelling met of that work: the keys, the years and every count
#' are the same, the memory is that of one text per work, and a table that
#' names a work (the most cited works, the trajectories) names it by that
#' spelling, where it would otherwise name it by its most frequent one.
#'
#' The free memory is watched as in [data_read()]: the size is said first,
#' and the reading stops with an error, the session kept, when the files to
#' come would not fit. Measured on Scopus CSV exports of made-up text (4
#' files of 112 MB, 45 references a paper drawn from a pool of cited works,
#' 2,160,000 references to 60,000 works): the table took 0.1 GB, and the
#' session 1.4 GB at its peak, against 2.7 GB for
#' `reference_extract(data_read(path))`; the reading of one file took 0.8
#' GB, about six times its size, which is what the peak is made of.
#'
#' @param path A character vector: a file, several files, or a folder, as
#'   for [data_read()].
#' @param format The format, one string, as for [data_read()]. Default
#'   `"auto"`.
#' @param identity How a cited work is known: `"work"` (default; first author,
#'   year and first page) or `"text"` (the whole reference). See
#'   [reference_extract()].
#' @param cores How many files are read at the same time, a whole number of
#'   1 or more. Default 1. The table is the same whatever the number.
#' @param sep The separator between the references of a paper: one non-empty
#'   string. Default `";"`.
#' @param span The citing years to keep: the first and the last, such as
#'   `c(1990, 2025)`, both included; `NA` leaves an end open. Default `NULL`:
#'   every paper with a year.
#' @param id The identifier of each paper in a column `id` beside `paper`:
#'   `"id"` for the one [data_read()] gives the papers of `path` (`P00001`
#'   onwards), or a column of the exports by its name in the result of
#'   [data_read()], such as `"source_id"`, whose values must be present and
#'   differ from paper to paper. Default `NULL`: no `id` column.
#' @param spellings `"all"` (default): each reference as written. `"one"`:
#'   one spelling for each cited work, which takes far less memory. See
#'   *Details*.
#' @param cache A folder, one string, in which what is read of each file is
#'   kept and from which it is taken at the next call, so that a reading
#'   that stops loses one file. A file [data_read()] kept in the same folder
#'   is read from there. Default `NULL`: a folder of the session, removed
#'   when the table is made.
#' @param check_memory Whether the reading is refused when the files would
#'   not fit in the free memory. Default `TRUE`.
#' @param ... Further arguments of `bibnets::read_biblio()`, for
#'   `format = "generic"`.
#'
#' @return A `scientometrics_result` as [reference_extract()] returns it, with
#'   one table, `get_results(x, "references")`, one row per citing paper and
#'   cited work: `paper`, `id` (when `id` is given), `reference`,
#'   `citing_year`, `cited_year` and `work`. Messages say the size, each file
#'   as it is read, and what the table holds. Raises
#'   `scientometrics_bad_input` for what [data_read()] and
#'   [reference_extract()] refuse, for a bad `spellings`, `cache` or
#'   `check_memory`, when no file holds references or years, and for an `id`
#'   that is absent, blank or repeated; `scientometrics_too_large` (also a
#'   `scientometrics_bad_input`) when the files do not fit in the free
#'   memory; `scientometrics_not_written` when a file of `cache` cannot be
#'   written.
#'
#' @seealso [reference_extract()] for papers in memory; [data_read()] for
#'   the papers; [reference_age()], [reference_turnover()],
#'   [reference_survival()] and the other `reference_` verbs, which take the
#'   table.
#' @examples
#' records <- system.file("extdata", "wos_records.txt", package = "scientometrics")
#' cited <- reference_read(records)
#' cited
#' aged <- reference_age(cited)
#' aged
#' # The papers without their references, and the references, of one folder.
#' papers <- data_read(records, drop = "references")
#' cited <- reference_read(records, id = "id", spellings = "one")
#' @section Status:
#' **Experimental.** Under review: its arguments, columns and results may
#'   change without notice. Do not rely on it in published work yet.
#'
#' @export
reference_read <- function(path, format = "auto", identity = c("work", "text"), cores = 1, sep = ";", span = NULL,
                           id = NULL, spellings = c("all", "one"), cache = NULL, check_memory = TRUE, ...) {
  if (!(is.character(path) && length(path) >= 1L && !anyNA(path))) .bad_input("`path` must name files or a folder")
  .bb_one_string(format, "format")
  identity <- .rf_identity(identity)
  .bb_whole(cores, "cores")
  .bb_one_string(sep, "sep")
  .rf_check_span(span)
  if (!is.null(id)) .bb_one_string(id, "id")
  if (identical(spellings, c("all", "one"))) spellings <- "all"
  if (!(is.character(spellings) && length(spellings) == 1L && spellings %in% c("all", "one"))) {
    .bad_input("`spellings` must be \"all\" or \"one\"")
  }
  if (!is.null(cache)) .bb_one_string(cache, "cache")
  if (!isTRUE(check_memory) && !isFALSE(check_memory)) .bad_input("`check_memory` must be TRUE or FALSE")
  if (format %in% names(.rd_aliases)) format <- .rd_aliases[[format]]
  if (!format %in% c("auto", .rd_formats$format)) {
    .bad_input(sprintf("`format` \"%s\" is not one data_read() reads; data_formats() lists them", format))
  }
  found <- .rd_files(path, format)
  files <- found$file
  formats <- found$format
  further <- list(...)
  sizes <- file.size(files)
  of <- length(files)
  free <- if (check_memory) .rd_memory_free() else NA_real_
  if (of > 1L || sum(sizes) >= 2^30) {
    message(sprintf("reference_read: %s, %s%s", .rd_files_said(of), .rd_bytes_said(sum(sizes)),
                    if (is.na(free)) "" else sprintf("; %s of memory are free", .rd_bytes_said(free))))
    if (check_memory && is.na(free)) {
      message("reference_read: the free memory cannot be told on this system, so the reading is not checked against it")
    }
  }
  .rd_memory_file_fits(files[which.max(sizes)], max(sizes), free, cache, "reference_read", .rd_memory_references)
  width <- .rd_cores_fit(min(cores, of), max(sizes), free, .rd_memory_references)
  own_folder <- is.null(cache)
  folder <- if (own_folder) tempfile("references") else cache
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  if (!dir.exists(folder)) .bad_input(sprintf("the folder `cache` (%s) could not be made", folder))
  if (own_folder) on.exit(unlink(folder, recursive = TRUE), add = TRUE, after = FALSE)
  # What is read of a file, and the papers data_read() may have kept of it in the same folder.
  read_in <- vapply(seq_along(files), \(i) {
    sub("\\.rds$", "-references.rds",
        .rd_cache_file(folder, files[i], formats[i], list(sep = sep, identity = identity, id = id, further = further)))
  }, character(1))
  papers_in <- vapply(seq_along(files), \(i) .rd_cache_file(folder, files[i], formats[i], further), character(1))
  columns <- c("references", "year", if (!is.null(id) && id != "id") id)
  # Whether a citing year is inside `span`, by the rule of every verb.
  in_span <- \(years) .bb_span_inside(years, span)
  # ---- each file: its references, split and read; what the keys need of the whole corpus is handed back --------
  one_file <- \(i) {
    held <- if (file.exists(read_in[i])) .rr_stored(read_in[i])
    if (is.null(held)) {
      held <- .rr_file(.rr_papers(files[i], formats[i], papers_in[i], columns, further), identity, sep, id)
      .rds_publish(held, read_in[i])
    }
    # The works are told apart among the references of the papers of `span` alone, as reference_extract() does.
    used <- if (is.null(span)) seq_along(held$parts$key) else unique(held$at[in_span(held$citing_year)])
    list(rows = held$rows, undated = held$undated, pieces = length(held$paper), stated = held$stated, ids = held$ids,
         volumes = .rr_distinct(data.frame(key = held$parts$key[used], volume = (held$parts$volume %||% NA_character_)[used]),
                                "volume"),
         dois = .rr_distinct(data.frame(key = held$parts$key[used], volume = (held$parts$volume %||% NA_character_)[used],
                                        doi = (held$parts$doi %||% NA_character_)[used]), "doi"))
  }
  groups <- split(seq_along(files), ceiling(seq_along(files) / width))
  seen <- vector("list", of)
  # What is kept of the files is counted as R counts it: the memory a reading took and gave back to R, not yet to
  # the system, is free for the next.
  seen_before <- if (is.na(free)) NA_real_ else .rd_memory_counted()
  # A loop, and not lapply(): each round says what it read and leaves the memory it needed before the next, and
  # the memory is asked for between two rounds, where the reading may stop.
  for (group in groups) {
    seen[group] <- .bb_parallel(group, one_file, min(width, length(group)))
    invisible(lapply(group, \(i) {
      message(sprintf("reference_read: %s: %s records, %s references", basename(files[i]),
                      format(seen[[i]]$rows, big.mark = ","), format(seen[[i]]$pieces, big.mark = ",")))
    }))
    done <- max(group)
    if (!is.na(free) && done < of) {
      left <- seq.int(done + 1L, of)
      # What is kept of each file (the keys of the whole corpus) grows with the files; the reading of the next
      # round needs `.rd_memory_references` per byte, of which .rd_memory_between() counts `.rd_memory_file`.
      .rd_memory_between(.rd_memory_counted() - seen_before, sum(sizes[seq_len(done)]), sum(sizes[left]),
                         max(sizes[left]) * width * .rd_memory_references / .rd_memory_file, done, of,
                         .rd_memory_free(), cache, "reference_read")
    }
  }
  rows <- vapply(seen, `[[`, integer(1), "rows")
  stated <- Reduce(`|`, lapply(seen, `[[`, "stated"))
  absent <- c("references", "year")[!stated]
  if (length(absent) > 0L) {
    .bad_input(sprintf("the files have no column %s: the cited references and the year of each paper are needed",
                       paste0("`", absent, "`", collapse = " or ")))
  }
  if (sum(vapply(seen, `[[`, integer(1), "pieces")) + sum(vapply(seen, `[[`, integer(1), "undated")) == 0L) {
    .bad_input("`references` holds no reference: no paper has a reference")
  }
  ids <- .rr_ids(seen, rows, id)
  # ---- the whole corpus: the keys with several volumes, then with several DOIs ---------------------------------
  ambiguous <- conflicting <- character()
  if (identity == "work") {
    volumes <- do.call(rbind, lapply(seen, `[[`, "volumes"))
    ambiguous <- .rf_several(volumes$key, volumes$volume)
    dois <- do.call(rbind, lapply(seen, `[[`, "dois"))
    conflicting <- .rf_several(.rf_work_volumes(dois$key, dois$volume, ambiguous), dois$doi)
    # Only the two sets of keys go on to the second reading.
    rm(volumes, dois)
  }
  undated <- sum(vapply(seen, `[[`, integer(1), "undated"))
  rm(seen)
  if (undated > 0L) {
    message(sprintf("reference_read: %s references of papers without a year are left out", format(undated, big.mark = ",")))
  }
  # ---- each file again: its rows of the table -------------------------------------------------------------------
  before <- c(0L, cumsum(rows))
  parts <- vector("list", of)
  repeated <- 0
  known <- list(work = character(), text = character())
  # What the table takes is counted from here: the reading of the files above has left its memory.
  used_before <- if (is.na(free)) NA_real_ else .rd_memory_used()
  # A loop, and not lapply(): each file is laid on the ones before it (the spelling a work was first met under),
  # and the memory is asked for between two files, where the reading may stop.
  for (i in seq_along(files)) {
    held <- .rr_stored(read_in[i])
    if (is.null(held)) .bad_input(sprintf("%s could not be kept in %s", basename(files[i]), folder))
    keys <- if (identity == "text") held$parts$key else .rf_work_keys(held$parts, ambiguous, conflicting)
    long <- data.frame(paper = before[i] + held$paper, reference = held$texts[held$at], citing_year = held$citing_year,
                       cited_year = held$cited_year[held$at], work = keys[held$at], stringsAsFactors = FALSE)
    if (!is.null(span)) long <- long[in_span(long$citing_year), , drop = FALSE]
    again <- duplicated(long[c("paper", "work")]) & !is.na(long$work)
    repeated <- repeated + sum(again)
    long <- long[!again, , drop = FALSE]
    if (spellings == "one") {
      new <- !is.na(long$work) & !long$work %in% known$work & !duplicated(long$work)
      known <- list(work = c(known$work, long$work[new]), text = c(known$text, long$reference[new]))
      named <- !is.na(long$work)
      long$reference[named] <- known$text[match(long$work[named], known$work)]
    }
    parts[[i]] <- long
    rm(held, long)
    if (!is.na(free) && i < of) {
      left <- seq.int(i + 1L, of)
      # The next file is held as it was kept and as its rows of the table, both at once.
      .rd_memory_between(.rd_memory_used() - used_before, sum(sizes[seq_len(i)]), sum(sizes[left]),
                         max(sizes[left]) * 2 / .rd_memory_file, i, of, .rd_memory_free(), cache, "reference_read")
    }
  }
  holder <- new.env(parent = emptyenv())
  holder$frames <- parts
  rm(parts, known)
  long <- .bb_stack_released(holder)
  if (nrow(long) == 0L) {
    .bad_input(if (is.null(span)) "no paper with a `year` has a reference" else "no paper of the `span` has a reference")
  }
  rownames(long) <- NULL
  message(sprintf("reference_read: %s references in %s papers; %s distinct cited works (identity \"%s\"); %s references without a year; %s that name no work (no letter but a year or a page)%s%s",
                  format(nrow(long), big.mark = ","), format(length(unique(long$paper)), big.mark = ","),
                  format(length(unique(stats::na.omit(long$work))), big.mark = ","), identity,
                  format(sum(is.na(long$cited_year)), big.mark = ","), format(sum(is.na(long$work)), big.mark = ","),
                  if (repeated > 0) sprintf("; %s repeats of a work in one paper counted once", format(repeated, big.mark = ",")) else "",
                  if (length(conflicting) > 0L) sprintf("; %s keys held references with different DOIs (as parsed) and were split by DOI",
                                                        format(length(conflicting), big.mark = ",")) else ""))
  if (!is.null(ids)) {
    long <- data.frame(long["paper"], id = ids[long$paper], long[setdiff(names(long), "paper")], stringsAsFactors = FALSE)
  }
  # The rows are those of the span already (each file was cut as it was laid): what is kept is said.
  if (!is.null(span)) {
    message(sprintf("reference_read: the citing years %s to %s keep %s references in %s papers",
                    format(min(long$citing_year)), format(max(long$citing_year)), format(nrow(long), big.mark = ","),
                    format(length(unique(long$paper)), big.mark = ",")))
  }
  .bb_result(long, "reference_table", "references",
             sprintf("%s references to %s cited works, identity \"%s\"", format(nrow(long), big.mark = ","),
                     format(length(unique(stats::na.omit(long$work))), big.mark = ","), identity),
             list(identity = identity))
}

# The papers of one file with the columns the references need: from the file data_read() kept in the folder, or
# from the export, of which a Scopus CSV parses those columns alone.
.rr_papers <- function(file, format, kept, columns, further) {
  held <- if (file.exists(kept)) .rd_cache_read(kept)
  papers <- if (!is.null(held)) held$papers else suppressMessages(
    if (format == "scopus_csv") .sc_csv_tidy(file, only = columns) else do.call(.rd_read, c(list(file, format), further)))
  papers[intersect(names(papers), columns)]
}

# What is kept of one file: `rows` (its records), `ids` (the column `id` asks for), `stated` (whether it has the
# references and the years), and its references as .rf_long() reads them: one entry per reference in `paper` (the
# row of the citing paper in the file), `citing_year` and `at` (which of the distinct `texts` it is), with the
# year (`cited_year`) and the parts of the key (`parts`) of each distinct text. References of papers without a
# year are counted (`undated`) and left out.
.rr_file <- function(papers, identity, sep, id) {
  rows <- nrow(papers)
  stated <- c(references = "references" %in% names(papers), year = "year" %in% names(papers))
  ids <- if (is.null(id) || id == "id") NULL else if (id %in% names(papers)) as.character(papers[[id]]) else rep(NA_character_, rows)
  cells <- if (stated[["references"]]) papers$references else rep(NA_character_, rows)
  years <- if (stated[["year"]]) .bb_years(papers$year, "year") else rep(NA_real_, rows)
  pieces <- .ct_split(cells, sep)
  pieces$citing_year <- years[pieces$paper]
  undated <- sum(is.na(pieces$citing_year))
  pieces <- pieces[!is.na(pieces$citing_year), , drop = FALSE]
  texts <- unique(pieces$reference)
  # The distinct texts are read some thousands at a time, and of each lot the year and the parts of the key alone
  # are kept: what the parser makes besides (the title, the body) is never held for the whole file.
  lots <- split(seq_along(texts), ceiling(seq_along(texts) / .rr_lot))
  read <- lapply(lots, \(rows) {
    parsed <- .rf_parse(texts[rows])[c("reference", "family", "year", "page", "volume", "doi", "title_start")]
    c(list(cited_year = parsed$year), .rf_work_parts(parsed, identity))
  })
  joined <- \(name) unlist(lapply(read, `[[`, name), use.names = FALSE)
  named <- if (length(read) > 0L) setdiff(names(read[[1L]]), "cited_year") else character()
  list(rows = rows, ids = ids, stated = stated, undated = undated, paper = pieces$paper, citing_year = pieces$citing_year,
       at = match(pieces$reference, texts), texts = texts, cited_year = joined("cited_year") %||% integer(),
       parts = lapply(stats::setNames(nm = named), joined))
}

# How many distinct references are read at a time.
.rr_lot <- 20000L

# What a file of the folder holds, or NULL when it cannot be read (cut short): the export is then read again.
.rr_stored <- function(file) {
  held <- tryCatch(readRDS(file), error = \(e) e, warning = \(w) w)
  if (is.list(held) && !inherits(held, "condition") && all(c("rows", "paper", "texts", "parts") %in% names(held))) held
}

# The distinct rows of `pairs` that state a value in `column`.
.rr_distinct <- function(pairs, column) {
  stated <- pairs[!is.na(pairs[[column]]), , drop = FALSE]
  stated <- stated[!duplicated(stated), , drop = FALSE]
  rownames(stated) <- NULL
  stated
}

# The identifier of every paper of the files, in their order: the one data_read() gives ("id"), or the column
# asked for, which must be present and differ from paper to paper. NULL without `id`.
.rr_ids <- function(seen, rows, id) {
  if (is.null(id)) return(NULL)
  papers <- sum(rows)
  if (id == "id") return(sprintf("P%0*d", max(5L, nchar(papers)), seq_len(papers)))
  ids <- unlist(lapply(seen, `[[`, "ids"), use.names = FALSE)
  if (all(is.na(ids))) .bad_input(sprintf("the files have no column `%s` for `id`", id))
  blank <- is.na(ids) | !nzchar(trimws(ids))
  if (any(blank) || anyDuplicated(ids) > 0L) {
    .bad_input(sprintf("the identifiers of the papers (`%s`) must be present and differ from paper to paper; %s blank, %s repeated",
                       id, format(sum(blank), big.mark = ","), format(sum(duplicated(ids[!blank])), big.mark = ",")))
  }
  ids
}

# ---- the table of the references given beside papers read without them ----------------------------------------

# The papers with their references from the table `cited` (reference_read(), reference_extract()), each paper's
# apart in a column of lists under the name the verbs read (`CR`): the text of a reference is held once however
# many papers cite it, where a cell of text holds it once for each. The table and the papers are matched by `id`,
# so papers left out since (a span, a filter) take their references with them. `data` is as .bb_check() gives it.
.bb_cited <- function(data, cited, caller, span = NULL) {
  # The papers of `span` are taken first: the references of the others are then never laid out.
  data <- .bb_span(data, span)
  if (is.null(cited)) return(data)
  if (!.rf_is_table(cited)) .bad_input("`cited` must be the table of reference_read() or reference_extract()")
  table <- unclass(cited)$references
  if (!"id" %in% names(table)) {
    .bad_input("`cited` has no `id` to match the papers by: read it with reference_read(id = \"id\") or reference_extract(id = \"id\")")
  }
  if (!"id" %in% names(data)) .bad_input("`data` has no `id` to match `cited` by")
  if ("CR" %in% names(data) && !all(is.na(data$CR))) {
    .bad_input("`data` holds references and `cited` is given: give the papers read without them (data_read(drop = \"references\")), or no `cited`")
  }
  at <- match(table$id, as.character(data$id))
  inside <- !is.na(at)
  if (!any(inside)) .bad_input("no paper of `data` is in `cited`: the `id` of the two do not meet")
  # Papers outside `span` are left out by the caller's own wish: nothing is said of their references. A
  # reference of a paper of the span that is not in `data` (another id, a filter) is said.
  unmet <- !inside & .bb_span_inside(table$citing_year, span)
  if (any(unmet)) {
    message(sprintf("%s: %s references of `cited` are of papers that are not in `data` and are left out", caller,
                    format(sum(unmet), big.mark = ",")))
  }
  # The row of each reference's paper is already the code of a factor: none is made from text.
  rows <- structure(at[inside], levels = as.character(seq_len(nrow(data))), class = "factor")
  data$CR <- unname(split(table$reference[inside], rows))
  data
}

# Which papers hold something in a column: a cell of text that is not blank, or, for references given apart
# (.bb_cited()), a list that is not empty.
.bb_cell_filled <- function(cells) {
  if (is.list(cells)) return(lengths(cells) > 0L)
  !is.na(.sc_blank_to_na(as.character(cells)))
}
