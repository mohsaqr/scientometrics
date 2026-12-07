# ---- sources: other databases in, several exports together, repeats out ------------
#
# Getting data in and out where bibliometrix does more: the exports of other
# databases (read by bibnets, made tidy here), the exports of several databases
# stacked into one bibliography, the records that repeat removed by named rules,
# and the completeness of every field. Nothing is dropped, renamed or inferred
# without a message that says so.

# ---- the result of a bibnets reader, as a tidy bibliography ------------------------

#' Turn a bibliography read by bibnets into the tidy bibliography of this package
#'
#' @description
#' `data_bibnets()` gives the result of a bibnets reader the tidy shape of
#' [data_tidy()], under the names every verb of this package reads, so that an
#' export of Web of Science, OpenAlex, Dimensions, Lens, or a RIS or BibTeX
#' file is described as a Scopus export is. The readers of bibnets
#' (`bibnets::read_biblio()`, `read_wos()`, `read_openalex_csv()`,
#' `read_dimensions()`, `read_lens()`, `read_ris()`, `read_bibtex()`,
#' `read_crossref()`, `read_openalex()`) return one row per record with
#' list-columns; this makes each a column of text.
#'
#' @details
#' What is done, column by column (each step is said in a message):
#'
#' * The list-columns become text, the values of a record separated by `"; "`.
#'   An empty cell, or an empty text, is `NA`.
#' * `id`, the key the database gave the record, is kept as `source_id`; the
#'   `id` of the bibliography (`P00001`, ...) is made here, in the order of
#'   the records.
#' * `authors`: each person under the full name, given names first, without
#'   special characters, as the readers of this package write them
#'   (`"SMITH, J"` becomes `"J SMITH"`). Most bibnets readers (Web of
#'   Science, Scopus, Dimensions, Lens, RIS, BibTeX) write names in capitals
#'   and without the dots of the initials; the case of the export is lost
#'   there, not here. OpenAlex names are as OpenAlex writes them. The names
#'   as bibnets gave them are kept in `authors_raw`.
#' * `index_keywords` (Scopus) becomes `keywords_plus`, the field of indexed
#'   keywords this package counts beside the authors' keywords.
#' * `affiliations` as a list of institutions (Dimensions, OpenAlex) becomes
#'   `institutions`; as the text of the addresses (Scopus) it becomes
#'   `addresses`.
#' * `countries` (Dimensions, OpenAlex) becomes `country`. It holds the
#'   countries as the database lists them, one entry per affiliation, not
#'   one per author; OpenAlex writes two-letter codes (`"GB"`), which bibnets
#'   keeps (where [data_read()] names the country). No
#'   corresponding author's country is stated by these exports, so the
#'   counts that rest on it ([country_collaboration()], [country_descriptives()]) need `corresponding_country`, which is not made up here.
#' * `database`, when given, names the database of every record.
#'
#' A column is renamed only when the new name is not already taken. The
#' fields bibnets keeps are its standard fields: the identifier, title,
#' year, journal, DOI, citation count, abstract, type, authors, references
#' and keywords, and a few extras. What else the export held is not in its
#' result. Web of Science records without a citation count are given 0 by
#' bibnets, and RIS and BibTeX exports state no count. References are as
#' each database writes them.
#'
#' @param data The result of a bibnets reader: a data frame with one row per
#'   record, with or without list-columns.
#' @param database The name of the database the records come from, such as
#'   `"Web of Science"`, one string written into the column `database`.
#'   Default `NULL`: no such column is added (one already there is kept).
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A base data frame, one row per record in the order given, as
#'   [data_tidy()] returns it: `id` first, then `title`, `year`, `journal`,
#'   `doi`, `cited_by_count`, `abstract`, `type`, `authors`, `authors_raw`,
#'   `references`, `keywords` and, where the reader gives them,
#'   `keywords_plus`, `institutions`, `addresses`, `country`, `language`,
#'   `database`, then `source_id` and any other column under its own name.
#'   No column is a list.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   at least one row, or `database` is not one non-empty string.
#'
#' @examples
#' # Two records as a bibnets reader returns them, authors and keywords as lists.
#' records <- list2DF(list(
#'   id = c("WOS:1", "WOS:2"), title = c("A study", "Another"),
#'   year = c(2021L, 2022L), journal = c("J ONE", "J TWO"),
#'   authors = list(c("SMITH, J", "JONES, A"), "LEE, K"),
#'   keywords = list(c("networks", "education"), character(0))
#' ))
#' data_bibnets(records, database = "Web of Science")
#' if (requireNamespace("bibnets", quietly = TRUE)) {
#'   wos_file <- system.file("extdata", "wos_sample.txt", package = "bibnets")
#'   if (nzchar(wos_file)) {
#'     exported <- bibnets::read_biblio(wos_file)
#'     papers <- data_bibnets(exported)
#'     first_three <- head(papers, n = 3)
#'     print(first_three)
#'   }
#' }
#' @seealso [data_read()] to read an export directly, [data_merge()] to
#'   join several exports, [data_tidy()].
#' @export
data_bibnets <- function(data, database = NULL) {
  if (!(is.data.frame(data) && nrow(data) >= 1L)) .bad_input("`data` must be a data frame with one row per record")
  if (!is.null(database)) .bb_one_string(database, "database")
  records <- as.data.frame(Map(.bb_flat_field, .bb_marked(as.list(data)), names(data)), stringsAsFactors = FALSE,
                           check.names = FALSE)
  # An empty text is no value: the readers of this package write it NA.
  records[] <- lapply(records, \(column) {
    if (is.character(column)) column[!is.na(column) & !nzchar(trimws(column))] <- NA_character_
    column
  })
  done <- character()
  rename <- \(records, from, to) {
    if (!from %in% names(records) || to %in% names(records)) return(records)
    names(records)[names(records) == from] <- to
    done <<- c(done, sprintf("`%s` is `%s`", from, to))
    records
  }
  records <- rename(records, "id", "source_id")
  records <- rename(records, "index_keywords", "keywords_plus")
  if ("affiliations" %in% names(data)) {
    records <- rename(records, "affiliations", if (is.list(data$affiliations)) "institutions" else "addresses")
  }
  records <- rename(records, "countries", "country")
  if ("authors" %in% names(records)) {
    records$authors_raw <- records$authors
    records$authors <- .bb_plain_names(.bb_full_names(records$authors))
    done <- c(done, "`authors` under the full name, given names first, without special characters (as bibnets gave them in `authors_raw`)")
  }
  if (!is.null(database)) records$database <- database
  order <- c("title", "year", "journal", "doi", "cited_by_count", "abstract", "type", "authors", "authors_raw",
             "references", "keywords", "keywords_plus", "institutions", "addresses", "country", "language", "database")
  records <- records[c(intersect(order, names(records)), setdiff(names(records), order))]
  message(sprintf("data_bibnets: %s records, %d fields; %s", format(nrow(records), big.mark = ","), ncol(records),
                  if (length(done)) paste(done, collapse = "; ") else "no field renamed"))
  if ("country" %in% names(records)) {
    message("data_bibnets: `country` lists the countries as the database states them, one per affiliation, not one per author; no `corresponding_country` is made")
  }
  data_tidy(records)
}

# ---- several exports stacked ------------------------------------------------------

#' Stack the exports of several databases or searches into one bibliography
#'
#' @description
#' `data_merge()` stacks the bibliographies of several databases, or of
#' several searches, into one, and keeps where each record came from. It is
#' the first step of a study that searches more than one database. Nothing is
#' removed: the records that repeat across the exports are removed next by
#' [data_deduplicate()], by rules it names.
#'
#' @details
#' Each bibliography is named by its argument name (`data_merge(scopus = a,
#' wos = b)`), written into the column `origin`; an unnamed one is named by
#' its `database` (or `DB`) column when that holds one name. The record's
#' `id` in its own bibliography is kept as `origin_id`, and every record is
#' given a new `id` in the order of the arguments. A field that one export
#' lacks is empty (`NA`) for its records; a message names those fields.
#'
#' A bibliography that was merged before, or that otherwise states where
#' its records came from, keeps what it states: a record with an `origin`
#' keeps it, and one with an `origin_id` keeps it, so that a corpus put
#' together in several steps still names the first source of every record
#' and its `id` there. Only a record without one is given the name of its
#' bibliography, or its `id`. The name such a bibliography has in this call
#' is then written into `origin_merge`, for every record of the call; a
#' message says so. A new bibliography cannot take the name of a source
#' that another one already holds.
#'
#' Two bibliographies of one database given without names are numbered
#' (`"Scopus"`, `"Scopus 2"`).
#'
#' A bibliography read by bibnets is first made tidy with
#' [data_bibnets()]. It is known by the columns every reader of bibnets
#' gives: `id`, `title`, `year`, `journal`, and `authors` and `keywords` or
#' `references` as list-columns. Any other data frame is made tidy with
#' [data_tidy()] and keeps its `id` as `origin_id`.
#'
#' Each database writes authors and references in its own way. bibliometrix
#' (`mergeDbSources()`) empties the cited
#' references of a merged collection for that reason; here they are kept as
#' written, and the message says that a reference, or an author, can then be
#' written two ways across the sources. [author_clean()] and
#' [reference_clean()] can bring them together.
#'
#' @param ... Bibliographies, two or more: tidy ([data_tidy()],
#'   [data_read()]), bibliometrix data frames, or results of a bibnets
#'   reader, preferably named.
#'
#' @return A base data frame, one row per record of every bibliography, in
#'   the order given, so that it has as many rows as the bibliographies
#'   together: `id` (new, `P00001`, ...), the fields of all the
#'   bibliographies, then `origin` (the name of the bibliography the record
#'   first came from) and `origin_id` (its `id` there). When a bibliography
#'   already stated an `origin` or an `origin_id`, `origin_merge` (the name
#'   of the bibliography of this call the record came in with) comes before
#'   the two.
#'
#'   Raises `scientometrics_bad_input` when fewer than two bibliographies are
#'   given, one is not a data frame with rows, one cannot be named (no name
#'   and no single `database`), two have the same name, or one is named as
#'   a source that the records of another already come from.
#'
#' @examples
#' scopus <- data_tidy(data.frame(title = c("A study", "Another"), year = c(2020, 2021),
#'                              doi = c("10.1/a", NA), authors = c("Ann Lee", "Bo Kim")))
#' wos <- data_tidy(data.frame(title = c("A STUDY", "Third"), year = c(2020, 2022),
#'                           doi = c("10.1/A", "10.1/c"), authors = c("A LEE", "C PARK")))
#' stacked <- data_merge(scopus = scopus, wos = wos)
#' stacked
#' # The record of both databases is removed next, by a named rule.
#' data_deduplicate(stacked)
#' @seealso [data_deduplicate()], the next step; [data_bibnets()],
#'   [data_read()].
#' @export
data_merge <- function(...) {
  given <- list(...)
  if (length(given) < 2L) .bad_input("give two bibliographies or more, such as data_merge(scopus = a, wos = b)")
  if (!all(vapply(given, \(one) is.data.frame(one) && nrow(one) >= 1L, logical(1)))) {
    .bad_input("each bibliography must be a data frame with one row per record")
  }
  labels <- names(given) %||% rep("", length(given))
  # An unnamed bibliography is named by its database, when it states one.
  stated <- vapply(given, \(one) {
    column <- intersect(c("database", "DB"), names(one))
    values <- if (length(column)) unique(as.character(one[[column[1L]]])) else character()
    if (length(values) == 1L && !is.na(values)) values else NA_character_
  }, character(1))
  unnamed <- is.na(labels) | !nzchar(labels)
  labels[unnamed] <- stated[unnamed]
  if (anyNA(labels)) {
    .bad_input(sprintf("bibliographies %s have no name and no single `database`: name them, such as data_merge(scopus = a, wos = b)",
                       paste(which(is.na(labels)), collapse = ", ")))
  }
  # Two files of one database, neither named, are told apart by a number: "Scopus" and "Scopus 2".
  numbered <- stats::ave(seq_along(labels), labels, FUN = seq_along)
  again <- unnamed & numbered > 1L
  labels[again] <- paste(labels[again], numbered[again])
  if (anyDuplicated(labels) > 0L) .bad_input(sprintf("two bibliographies are named `%s`", labels[anyDuplicated(labels)]))
  tidied <- Map(\(one, label) {
    papers <- if (.so_from_bibnets(one)) data_bibnets(one) else data_tidy(one)
    # What a record already says of its source stands: the first source and the id there.
    papers$origin <- .so_stated(papers, "origin", label)
    papers$origin_id <- .so_stated(papers, "origin_id", papers$id)
    papers$origin_merge <- label
    papers[setdiff(names(papers), "id")]
  }, given, labels)
  # A bibliography that states a source was merged or labelled before this call.
  lineage <- vapply(given, \(one) any(c("origin", "origin_id") %in% names(one)), logical(1))
  held <- lapply(tidied, \(one) unique(one$origin))
  taken <- vapply(seq_along(labels), \(i) labels[i] %in% unlist(held[-i]), logical(1))
  if (any(taken)) {
    .bad_input(sprintf("the bibliography named `%s` has the name of a source that the records of another already come from: give it another name",
                       labels[taken][1L]))
  }
  if (!any(lineage)) tidied <- lapply(tidied, \(one) one[setdiff(names(one), "origin_merge")])
  columns <- unique(unlist(lapply(tidied, names)))
  lacking <- Filter(length, lapply(stats::setNames(tidied, labels), \(one) setdiff(columns, names(one))))
  tidied <- lapply(tidied, \(one) { one[setdiff(columns, names(one))] <- NA; one[columns] })
  stacked <- do.call(rbind, unname(tidied))
  provenance <- c(if (any(lineage)) "origin_merge", "origin", "origin_id")
  stacked <- stacked[c(setdiff(columns, provenance), provenance)]
  rownames(stacked) <- NULL
  stopifnot("data_merge() must return every record given, each once" = nrow(stacked) == sum(vapply(given, nrow, integer(1))),
            "data_merge() must name the source of every record" = !anyNA(stacked$origin) && !anyNA(stacked$origin_id))
  counts <- vapply(tidied, nrow, integer(1))
  message(sprintf("data_merge: %s records (%s); nothing removed: data_deduplicate() removes the records that repeat",
                  format(nrow(stacked), big.mark = ","),
                  paste(sprintf("%s: %s", labels, format(as.integer(counts), big.mark = ",", trim = TRUE)), collapse = ", ")))
  if (length(lacking)) {
    message(sprintf("data_merge: fields empty for the records of a source that lacks them: %s",
                    paste(vapply(names(lacking), \(label) {
                      shown <- utils::head(lacking[[label]], 8L)
                      sprintf("%s has no %s%s", label, paste(shown, collapse = ", "),
                              if (length(lacking[[label]]) > 8L) sprintf(" and %d more", length(lacking[[label]]) - 8L) else "")
                    }, character(1)), collapse = "; ")))
  }
  if (any(lineage)) {
    message(sprintf("data_merge: %s already stated where its records came from: `origin` and `origin_id` are kept as stated (%s), and `origin_merge` names the bibliography of this call",
                    paste(labels[lineage], collapse = ", "),
                    paste(utils::head(unique(unlist(held[lineage])), 8L), collapse = ", ")))
  }
  # One name for each country, whatever the database wrote: "USA" and "United States" are one country.
  countries <- intersect(c("country", "corresponding_country"), names(stacked))
  stacked[countries] <- lapply(stacked[countries], .sc_one_country_name)
  message("data_merge: authors and references are as each database writes them; the same author or reference can be written two ways across the sources (author_clean(), reference_clean())")
  data_tidy(stacked)
}

# Is this the result of a reader of bibnets? Its readers all give these columns, the fields of several values as
# lists. A list of authors alone is any data frame with a list-column, whose `id` and names are its own.
.so_from_bibnets <- function(data) {
  listed <- names(data)[vapply(data, is.list, logical(1))]
  all(c("id", "title", "year", "journal") %in% names(data)) && "authors" %in% listed &&
    any(c("keywords", "references") %in% listed)
}

# What each record already states in `column`, as text, and `otherwise` where it states nothing
# (no such column, NA or blank).
.so_stated <- function(papers, column, otherwise) {
  otherwise <- rep_len(as.character(otherwise), nrow(papers))
  if (!column %in% names(papers)) return(otherwise)
  stated <- trimws(as.character(papers[[column]]))
  ifelse(is.na(stated) | !nzchar(stated), otherwise, stated)
}

# ---- repeated records, removed by named rules ----------------------------------------

# A DOI as one text for all databases: no resolver in front, capitals.
.so_doi <- function(doi) {
  doi <- toupper(trimws(as.character(doi)))
  doi <- sub("^(HTTPS?://)?(DX\\.)?DOI\\.ORG/", "", doi)
  doi <- sub("^DOI:[[:space:]]*", "", doi)
  doi[!is.na(doi) & !nzchar(doi)] <- NA_character_
  doi
}

# A title for the comparison of similar titles: capitals, letters, digits and single spaces.
.so_title <- function(title) {
  title <- toupper(gsub("[^\\p{L}\\p{N} ]", " ", as.character(title), perl = TRUE))
  trimws(gsub(" +", " ", title))
}

# The group of each record: records joined by a pair, directly or through others,
# are one group, labelled by its first record.
.so_groups <- function(n, from, to) {
  spread <- \(label) {
    low <- pmin(label[from], label[to])
    lowest <- tapply(c(low, low), c(from, to), min)
    at <- as.integer(names(lowest))
    label[at] <- pmin(label[at], as.vector(lowest))
    label <- label[label]
    label
  }
  settle <- \(label) {
    next_label <- spread(label)
    if (identical(next_label, label)) label else settle(next_label)
  }
  if (length(from) == 0L) return(seq_len(n))
  settle(seq_len(n))
}

# Pairs of records with similar titles: 1 - edit distance / longer title, as
# bibliometrix's duplicatedMatching() measures it, at `tolerance` or more. Two
# titles can reach it only when the shorter is `tolerance` of the longer or more,
# so each title is compared with the titles of such lengths only.
.so_similar_tile <- 5000L
.so_similar <- function(title, year, tolerance, within_year, say = \(text, part = FALSE) invisible(NULL)) {
  usable <- which(!is.na(title) & nzchar(title))
  blocks <- if (within_year) split(usable, year[usable]) else list(all = usable)
  blocks <- blocks[lengths(blocks) > 1L]
  found <- Map(\(block, name, at) {
    # Each year is said as its titles are taken up: the largest years take the longest.
    say(sprintf("%s titles of %s, %d of %d", format(length(block), big.mark = ","), if (within_year) name else "every year",
                at, length(blocks)), part = TRUE)
    block <- block[order(nchar(title[block]), block, method = "radix")]
    size <- nchar(title[block])
    # A slice of 200 titles at a time against the titles long enough and short enough for it.
    slices <- split(seq_along(block), ceiling(seq_along(block) / 200))
    do.call(rbind, lapply(slices, \(slice) {
      among <- which(size >= min(size[slice]) & size <= max(size[slice]) / tolerance)
      among <- among[among > min(slice)]
      if (length(among) == 0L) return(NULL)
      # The titles compared with the slice are taken a part at a time too: a year of many titles of like length
      # would otherwise be one table of 200 rows and as many columns as the year has titles.
      do.call(rbind, lapply(split(among, ceiling(seq_along(among) / .so_similar_tile)), \(window) {
        distance <- utils::adist(title[block[slice]], title[block[window]])
        similarity <- 1 - distance / outer(size[slice], size[window], pmax)
        hit <- which(similarity >= tolerance, arr.ind = TRUE)
        # Each pair once: the later title of the two in the order by length.
        hit <- hit[slice[hit[, 1L]] < window[hit[, 2L]], , drop = FALSE]
        data.frame(from = block[slice[hit[, 1L]]], to = block[window[hit[, 2L]]], similarity = similarity[hit])
      }))
    }))
  }, blocks, names(blocks), seq_along(blocks))
  found <- do.call(rbind, c(list(data.frame(from = integer(), to = integer(), similarity = numeric())), unname(found)))
  swap <- found$from > found$to
  found[swap, c("from", "to")] <- found[swap, c("to", "from")]
  found[order(found$from, found$to, method = "radix"), , drop = FALSE]
}

# The fields a record has, for the choice of the record kept.
.so_filled <- function(papers) {
  counted <- setdiff(names(papers), c("id", "origin", "origin_id", "origin_merge", "source_id", "file", "label"))
  if (length(counted) == 0L) return(rep(0L, nrow(papers)))
  as.integer(Reduce(`+`, lapply(papers[counted], \(column) !is.na(column) & nzchar(trimws(as.character(column))))))
}

# What two records must share under the rule "abstract": the title, the year, the first author and the
# first 50 words of the abstract, each in capitals with its letters and digits only. The author is read as the
# first letter and the last word of the name, so that "Ann Lee" is "Ann B. Lee". A record without
# one of them, or with an abstract of fewer than 15 words, has no key and is never taken for another.
.so_abstract_key <- function(papers) {
  plain <- \(text) {
    key <- trimws(gsub("[^A-Z0-9]+", " ", toupper(as.character(text))))
    key[!nzchar(key)] <- NA_character_
    key
  }
  title <- plain(papers$title)
  first_author <- sub("^(.).* ", "\\1 ", plain(sub(";.*$", "", as.character(papers$authors))))
  year <- .bb_number(papers$year)
  head_key <- paste(title, year, first_author, sep = "\r")
  head_key[is.na(title) | is.na(year) | is.na(first_author)] <- NA_character_
  # Only a record whose title, year and first author another record shares can be a repeat:
  # the abstract is read for those alone.
  shared <- !is.na(head_key) & (duplicated(head_key) | duplicated(head_key, fromLast = TRUE))
  key <- rep(NA_character_, nrow(papers))
  if (!any(shared)) return(key)
  abstract <- plain(papers$abstract[shared])
  abstract[grepl("NO ABSTRACT AVAILABLE", abstract, fixed = TRUE)] <- NA_character_
  start <- sub("^((?:[^ ]+ ){49}[^ ]+).*$", "\\1", abstract, perl = TRUE)
  start[!is.na(start) & lengths(strsplit(start, " ", fixed = TRUE)) < 15L] <- NA_character_
  key[shared] <- ifelse(is.na(start), NA_character_, paste(head_key[shared], start, sep = "\r"))
  key
}

# FALSE where a comparison is FALSE; not where it is TRUE or NA (a side without the value).
.so_false <- function(x) !is.na(x) & !x

# The id a source gave a record, with the source it counts in: a database numbers its own records
# only, so "17" of one database is not "17" of another. `key` is the database (capitals) and the id;
# for a record that names no database, the bibliography it came with (`origin`) and the id; without
# either, the id among the other such records. `known` is TRUE where the database is named. A blank
# id is no id (`key` NA).
.so_source_key <- function(papers) {
  written <- \(column) {
    if (!column %in% names(papers)) return(rep(NA_character_, nrow(papers)))
    text <- trimws(as.character(papers[[column]]))
    text[!is.na(text) & !nzchar(text)] <- NA_character_
    text
  }
  local <- written("source_id")
  database <- toupper(written("database"))
  origin <- written("origin")
  space <- ifelse(!is.na(database), paste0("database\r", database),
                  ifelse(!is.na(origin), paste0("origin\r", origin), "unknown"))
  data.frame(local = local, known = !is.na(database), key = ifelse(is.na(local), NA_character_, paste(space, local, sep = "\r")),
             stringsAsFactors = FALSE)
}

.so_rules <- c(id = "same record id in the same database", doi = "same DOI, titles not different",
               abstract = "same title, year, first author and first 50 words of the abstract", doi_any_title = "same DOI, titles different",
               title_year = "same title and year; in one source, journals not different",
               confirmed = "confirmed by hand from the review", similar_title = "similar titles (for review only)")

#' Remove the records that repeat, by named rules
#'
#' @description
#' `data_deduplicate()` removes the records that are one paper twice, as a
#' stack of several exports holds them ([data_merge()]), by rules named in
#' `rules`. It answers which records are the same paper, and which record
#' of each is kept. Every removed record is returned with the rule that
#' removed it and the record kept in its place; looser matches are returned
#' for review, not applied.
#'
#' @details
#' * `"id"`: the same id of the source (`source_id`: the EID of Scopus, the
#'   accession number of another database) in the same database. It is the
#'   record itself exported twice, as happens when yearly exports overlap,
#'   and it is the safest rule: on 198,991 Scopus records it removed 10,162,
#'   and in all 9,029 of those pairs that have two abstracts the abstracts
#'   are the same. A database numbers its own records only, so the id is
#'   read with the `database` of the record (in capitals): the same id in
#'   two databases is two records, and nothing is removed between them. A
#'   record that names no database is read with the bibliography it came
#'   with (`origin`), and data with neither is taken as one source. The
#'   same id under two such sources, or with a database on one side only,
#'   is not removed but put in `review`. A record without an id, or with a
#'   blank one, is never taken for another.
#'
#' * `"abstract"`: the same title, year and first author, and an abstract
#'   that starts with the same 50 words, each read in capitals with its
#'   letters and digits only. The first author is compared by the first
#'   letter and the last word of the name ("Ann Lee" is "Ann B. Lee"). It
#'   finds one paper under two ids or two DOIs.
#'   A record without one of the four, or with an abstract of fewer than 15
#'   words, is never removed by it. On 122,842 articles from 2000 on it
#'   joined 6,453 pairs, none of which could be shown to be two papers; a
#'   title, year and first author alone are not enough, because a paper
#'   published in parts carries one title.
#'
#' The other pairs are those [data_duplicates()] lists, which this function builds
#' on:
#'
#' * `"doi"`: the same DOI, read in capitals and without a resolver in front
#'   (`https://doi.org/`, `doi:`), so that the DOIs of all databases compare.
#'   The chapters of a book can carry the book's DOI: a pair with the same
#'   DOI and different titles is not removed but put in `review`. A record
#'   without a title takes the one title of its DOI; under a DOI with
#'   several different titles it can be any of them, and is put in `review`
#'   with each instead of joining them. Across
#'   databases such a pair is often one paper whose title one database
#'   shortens or translates; `"doi_any_title"` removes these pairs too, under
#'   its own name. On a Scopus and an OpenAlex export of one field (25,649
#'   records) `"doi"` removed 5,602 records and put 642 such pairs in
#'   `review`.
#' * `"title_year"`: the same title, in capitals and with its letters and
#'   digits only, and the same year; a record without a year, or whose
#'   title has no letter or digit, is not matched. A pair that also shares
#'   a DOI is found by this rule too, when it is the only one asked for.
#'   Two records of one source (one `origin`, or data without
#'   `origin`) with the same title and year in two different journals are
#'   not removed but put in `review`: they are most often reviews of one book
#'   in two journals. Across sources the journal is not compared, since
#'   databases write it differently (`"BMJ"` and `"BRITISH MEDICAL
#'   JOURNAL"`), unless one source lists the title and year in two
#'   journals: the records of one journal are then one paper, and a record
#'   of another journal, or without one, is put in `review`.
#'
#' Records joined by pairs, directly or through another record, are one
#' group, and one record of each group is kept: the record of the source
#' first in `prefer`, when it is given; then, with `keep = "filled"`, the
#' record with most fields filled, which loses least; with `keep = "first"`,
#' the record that comes first in the data (the order of the arguments of
#' [data_merge()]). A tie is broken by the order of the data. The fields
#' of the removed records are not copied into the kept one. Kept and removed
#' records together are the records given, each once.
#'
#' `tolerance` looks for similar titles, as bibliometrix's
#' `duplicatedMatching()` does: the similarity of
#' two titles is 1 minus their edit distance (Levenshtein, 1966) over the
#' length of the longer one. It is off by default because a similar title is
#' not the same paper (a paper and its erratum, two parts of a series). The
#' pairs found are put in `review` and removed only when given back in
#' `confirmed`.
#'
#' @param data A bibliography ([data_merge()], [data_read()], [data_tidy()])
#'   or a bibliometrix data frame.
#' @param rules The rules a record is removed by: `"doi"` and `"title_year"`
#'   (default, both), `"id"` (the same id of the source), `"abstract"` (the
#'   same title, year, first author and start of the abstract), and
#'   `"doi_any_title"`, which removes the pairs with the same DOI and
#'   different titles that `"doi"` puts in `review`. Each once.
#' @param keep The record kept of each group: `"filled"` (default, most
#'   fields filled) or `"first"` (first in the data).
#' @param prefer The sources, by their names in `origin`, in order of
#'   preference, such as `c("wos", "scopus")`; applied before `keep`.
#'   Default `NULL`: no preference.
#' @param tolerance A similarity of titles above 0 and at most 1, such as
#'   0.95, at which pairs of similar titles are put in `review`. Default
#'   `NULL`: none looked for.
#' @param within_year With `tolerance`, compare only titles of the same year?
#'   Default `TRUE`. `FALSE` compares every pair of titles, which is slow on
#'   a large corpus.
#' @param confirmed Pairs to remove besides the rules, as a data frame with
#'   `id` (the record removed) and `other_id` (the record it repeats), such
#'   as the rows of `review` a person has checked. Default `NULL`.
#' @param output `"result"` (default): the result described below. `"data"`:
#'   the bibliography without the duplicates, ready for the next step, as
#'   [data_clean()] returns it.
#' @param progress Say each step as it starts, with the seconds so far?
#'   Default `NULL`: for 50,000 records or more, where the steps take time.
#'   `TRUE` or `FALSE` to say them always or never.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return With `output = "data"`, a data frame, one row per record kept, as
#'   it came in. Otherwise a `scientometrics_result`; [get_results()] gives
#'   its tables by name, each a data frame:
#'   * `get_results(x, "rules")` (also `as.data.frame(x)`): one row per rule
#'     used: `rule`, `description`, `removed` (records it removed) and
#'     `review` (pairs it put in review).
#'   * `get_results(x, "papers")`: the bibliography without the removed
#'     records, as it came in otherwise. This is the data to analyse next.
#'   * `get_results(x, "removed")`: one row per removed record: `id`,
#'     `rule`, `duplicate_of` (the record it was paired with by that rule)
#'     and `kept` (the record of its group that is kept), then all its
#'     fields.
#'   * `get_results(x, "review")`: one row per pair not applied: `id`,
#'     `other_id`, `reason`, `similarity` (for similar titles), `title`,
#'     `other_title`, `year`, `other_year`, `doi`, `other_doi` and, with
#'     sources, `origin` and `other_origin`.
#'
#'   `plot(x)` draws the records removed by rule and source. Raises
#'   `scientometrics_bad_input` for a bad `data`, `rules`, `output`,
#'   `prefer` (or `prefer` without `origin`), `tolerance`, `within_year` or
#'   `confirmed` (an `id` not in the data), for the rule `"id"` without
#'   `source_id`, for the rule `"abstract"` without `title`, `year`,
#'   `authors` and `abstract`, and when the data has neither `doi` nor
#'   `title` for the other rules. A `keep` that is not one of the two is
#'   refused with `scientometrics_bad_input`.
#'
#' @references
#' Levenshtein, V. I. (1966). Binary codes capable of correcting deletions,
#' insertions, and reversals. *Soviet Physics Doklady*, 10(8), 707-710.
#'
#' @examples
#' scopus <- data_tidy(data.frame(title = c("A study", "Another"), year = c(2020, 2021),
#'                              doi = c("10.1/a", NA), journal = c("J", NA)))
#' wos <- data_tidy(data.frame(title = c("A STUDY", "Another!", "Third"), year = c(2020, 2021, 2022),
#'                           doi = c("https://doi.org/10.1/A", NA, "10.1/c")))
#' both <- data_merge(scopus = scopus, wos = wos)
#' papers <- data_deduplicate(both, output = "data")
#' papers
#' deduplicated <- data_deduplicate(both)
#' deduplicated
#' get_results(deduplicated, "removed")
#' data_deduplicate(both, prefer = "wos")
#' # Similar titles are put in review, not removed.
#' by_doi <- data_deduplicate(both, rules = "doi", tolerance = 0.8)
#' get_results(by_doi, "review")
#' @seealso [data_duplicates()] for the pairs, [data_merge()] for the step
#'   before, [data_completeness()].
#' @export
data_deduplicate <- function(data, rules = c("doi", "title_year"), keep = c("filled", "first"), prefer = NULL,
                              tolerance = NULL, within_year = TRUE, confirmed = NULL,
                              output = c("result", "data"), progress = NULL) {
  keep <- .bb_arg(keep)
  if (!(is.character(output) && length(output) >= 1L && output[[1L]] %in% c("result", "data"))) {
    .bad_input("`output` must be \"result\" or \"data\"")
  }
  output <- output[[1L]]
  .bb_check(data)
  say <- .bb_steps("data_deduplicate", if (is.null(tolerance)) 4L else 5L, .bb_progress_on(progress, nrow(data)))
  say(sprintf("the %s records are put in tidy form", format(nrow(data), big.mark = ",")))
  papers <- data_tidy(data)
  if (!(is.character(rules) && length(rules) >= 1L && all(rules %in% c("id", "doi", "abstract", "doi_any_title", "title_year")) && !anyDuplicated(rules))) {
    .bad_input("`rules` must be some of \"id\", \"doi\", \"abstract\", \"doi_any_title\" and \"title_year\"")
  }
  if ("abstract" %in% rules && !all(c("title", "year", "authors", "abstract") %in% names(papers))) {
    .bad_input("the rule \"abstract\" needs `title`, `year`, `authors` and `abstract`")
  }
  if ("id" %in% rules && !"source_id" %in% names(papers)) {
    .bad_input("the rule \"id\" needs `source_id`, the id the source gave each record")
  }
  by_content <- any(!rules %in% c("id", "abstract")) || !is.null(tolerance)
  if (by_content && !any(c("doi", "title") %in% names(papers))) .bad_input("`data` needs `doi` or `title` to find repeated records")
  if (!is.null(prefer)) {
    if (!(is.character(prefer) && length(prefer) >= 1L && !anyNA(prefer))) .bad_input("`prefer` must name sources")
    if (!"origin" %in% names(papers)) .bad_input("`prefer` needs the column `origin` that data_merge() adds")
    if (!all(prefer %in% papers$origin)) {
      .bad_input(sprintf("`prefer` names sources that `origin` does not hold: %s", paste(setdiff(prefer, papers$origin), collapse = ", ")))
    }
  }
  if (!is.null(tolerance) && !(is.numeric(tolerance) && length(tolerance) == 1L && !is.na(tolerance) && tolerance > 0 && tolerance <= 1)) {
    .bad_input("`tolerance` must be one number above 0 and at most 1, such as 0.95")
  }
  if (!(isTRUE(within_year) || isFALSE(within_year))) .bad_input("`within_year` must be TRUE or FALSE")
  if (!is.null(confirmed)) {
    if (!(is.data.frame(confirmed) && all(c("id", "other_id") %in% names(confirmed)))) {
      .bad_input("`confirmed` must be a data frame with the columns `id` and `other_id`")
    }
    unknown <- setdiff(c(confirmed$id, confirmed$other_id), papers$id)
    if (length(unknown)) .bad_input(sprintf("`confirmed` names records not in the data: %s", paste(utils::head(unknown, 5L), collapse = ", ")))
  }
  have <- \(column) if (column %in% names(papers)) papers[[column]] else rep(NA, nrow(papers))
  # The pairs data_duplicates() finds, the DOIs first written alike for all databases.
  compared <- papers
  if ("doi" %in% names(compared)) compared$doi <- .so_doi(compared$doi)
  # With the id of the source as the only rule, no title or DOI is compared at all.
  say("the DOIs, titles and years are compared")
  found <- .sc_duplicate_pairs(if (by_content) compared else compared[0L, , drop = FALSE])
  # A pair is kept under every rule it satisfies, so that a pair with one DOI and one title and
  # year is found by whichever of the two rules is asked for.
  # Pairs a rule does not settle, for review: a DOI shared by different titles (a book and its
  # chapters, or a slip), a record without a title under such a DOI (it can be any of them), and
  # one title and year under two journals in one source (reviews of one book in two journals).
  # Across sources a journal is often written two ways, so it is not compared, unless one source
  # lists the title and year under two journals: a record of a third journal, or of none, can then
  # be either paper. Which record comes first decides nothing.
  by_doi <- found[found$by_doi, c("from", "to"), drop = FALSE]
  by_doi$doubt <- ifelse(.so_false(found$same_title[found$by_doi]), "same DOI, different titles",
                         ifelse(found$undecided[found$by_doi], "same DOI, no title beside different titles", NA_character_))
  # A DOI shared by different titles is removed only under its own rule, when asked for.
  by_doi$rule <- ifelse(is.na(by_doi$doubt), "doi", "doi_any_title")
  by_title <- found[found$by_title_year, c("from", "to"), drop = FALSE]
  by_title$doubt <- ifelse(!found$journals_apart[found$by_title_year], NA_character_,
                           ifelse(.so_false(found$same_journal[found$by_title_year]),
                                  "same title and year, different journals in one source",
                                  "same title and year, no journal beside different journals"))
  by_title$rule <- rep("title_year", nrow(by_title))
  pairs <- rbind(by_doi, by_title)
  doubtful <- !is.na(pairs$doubt) & !(pairs$rule == "doi_any_title" & "doi_any_title" %in% rules)
  applied <- pairs[pairs$rule %in% rules & !doubtful, c("from", "to", "rule")]
  # The id the source gave: a record that repeats it in the same database is the same record,
  # exported twice. The same id in two databases is two records. Where a record names no database,
  # the same id under two sources is not settled, and is put in review.
  unsettled <- data.frame(from = integer(), to = integer(), rule = character(), doubt = character(), stringsAsFactors = FALSE)
  if ("id" %in% rules) {
    source <- .so_source_key(papers)
    again <- which(duplicated(source$key) & !is.na(source$key))
    applied <- rbind(data.frame(from = match(source$key[again], source$key), to = again, rule = rep("id", length(again))), applied)
    stands <- which(!is.na(source$key) & !duplicated(source$key))
    first <- stands[match(source$local[stands], source$local[stands])]
    open <- first != stands & !(source$known[first] & source$known[stands])
    unsettled <- data.frame(from = first[open], to = stands[open], rule = rep("id", sum(open)),
                            doubt = rep("same record id, the database of a record not stated", sum(open)), stringsAsFactors = FALSE)
  }
  # The same title, year and first author, and an abstract that starts with the same 50 words.
  if ("abstract" %in% rules) {
    key <- .so_abstract_key(papers)
    again <- which(duplicated(key) & !is.na(key))
    applied <- rbind(applied, data.frame(from = match(key[again], key), to = again, rule = rep("abstract", length(again))))
  }
  if (!is.null(confirmed) && nrow(confirmed) > 0L) {
    applied <- rbind(applied, data.frame(from = match(confirmed$other_id, papers$id), to = match(confirmed$id, papers$id),
                                         rule = "confirmed"))
  }
  say(sprintf("%s pairs are put in groups and the record kept of each is chosen", format(nrow(applied), big.mark = ",")))
  group <- .so_groups(nrow(papers), applied$from, applied$to)
  # The record kept in each group: the preferred source, then the most filled (or the first), then the first.
  preference <- if (is.null(prefer)) rep(0L, nrow(papers)) else {
    rank <- match(papers$origin, prefer)
    ifelse(is.na(rank), length(prefer) + 1L, rank)
  }
  fullness <- if (keep == "filled") -.so_filled(papers) else rep(0L, nrow(papers))
  ranked <- order(group, preference, fullness, seq_len(nrow(papers)), method = "radix")
  keeper <- ranked[!duplicated(group[ranked])]
  kept_row <- keeper[match(group, group[keeper])]
  gone <- which(kept_row != seq_len(nrow(papers)))
  # Each removed record by the pair that joins it to its group: to the kept record if there is one.
  edges <- rbind(applied, data.frame(from = applied$to, to = applied$from, rule = applied$rule))
  edges <- edges[edges$to %in% gone, , drop = FALSE]
  edges <- edges[order(edges$to, edges$from != kept_row[edges$to], match(edges$rule, names(.so_rules)), edges$from,
                       method = "radix"), , drop = FALSE]
  edges <- edges[!duplicated(edges$to), , drop = FALSE]
  removed <- data.frame(id = papers$id[edges$to], rule = edges$rule, duplicate_of = papers$id[edges$from],
                        kept = papers$id[kept_row[edges$to]], stringsAsFactors = FALSE)
  removed <- cbind(removed, papers[edges$to, setdiff(names(papers), "id"), drop = FALSE])
  # Pairs for a person to look at: DOIs shared by different titles, and similar titles.
  doubts <- pairs[doubtful & pairs$rule %in% c(rules, if ("doi" %in% rules) "doi_any_title"), c("from", "to", "rule", "doubt"),
                  drop = FALSE]
  doubts$rule[doubts$rule == "doi_any_title"] <- "doi"
  doubts <- rbind(unsettled, doubts)
  doubts <- doubts[group[doubts$from] != group[doubts$to], , drop = FALSE]
  doubted <- doubts$rule
  doubts <- data.frame(from = doubts$from, to = doubts$to, reason = doubts$doubt, similarity = rep(NA_real_, nrow(doubts)))
  similar <- if (!is.null(tolerance)) {
    say("similar titles are looked for, the slowest step")
    found <- .so_similar(.so_title(have("title")), .bb_number(have("year")), tolerance, within_year, say)
    # A pair already one group by the rules needs no review.
    # A pair is told by its two rows, not by a text pasted of both.
    doubted_already <- duplicated(rbind(doubts[c("from", "to")], found[c("from", "to")]))[nrow(doubts) + seq_len(nrow(found))]
    found <- found[group[found$from] != group[found$to] & !doubted_already, , drop = FALSE]
    data.frame(from = found$from, to = found$to, reason = rep("similar titles", nrow(found)), similarity = found$similarity)
  }
  say("the report is written")
  review <- rbind(doubts, similar)
  review_table <- data.frame(id = papers$id[review$from], other_id = papers$id[review$to], reason = review$reason,
                             similarity = review$similarity, title = have("title")[review$from],
                             other_title = have("title")[review$to], year = have("year")[review$from],
                             other_year = have("year")[review$to], doi = have("doi")[review$from],
                             other_doi = have("doi")[review$to], stringsAsFactors = FALSE)
  if ("origin" %in% names(papers)) {
    review_table$origin <- papers$origin[review$from]
    review_table$other_origin <- papers$origin[review$to]
  }
  used <- c(rules, if (!is.null(confirmed)) "confirmed", if (!is.null(tolerance)) "similar_title")
  rule_table <- data.frame(rule = used, description = unname(.so_rules[used]),
                           removed = vapply(used, \(rule) sum(removed$rule == rule), integer(1), USE.NAMES = FALSE),
                           review = vapply(used, \(rule) if (rule == "similar_title") nrow(review) - nrow(doubts) else sum(doubted == rule),
                                           integer(1), USE.NAMES = FALSE),
                           stringsAsFactors = FALSE)
  kept_papers <- papers[setdiff(seq_len(nrow(papers)), gone), , drop = FALSE]
  rownames(kept_papers) <- NULL
  message(sprintf("data_deduplicate: %s of %s records removed (%s; %s); %s papers remain%s",
                  format(length(gone), big.mark = ","), format(nrow(papers), big.mark = ","),
                  sprintf("%.1f%%", 100 * length(gone) / nrow(papers)),
                  paste(sprintf("%s: %s", rule_table$rule, format(rule_table$removed, big.mark = ",", trim = TRUE)), collapse = ", "),
                  format(nrow(kept_papers), big.mark = ","),
                  if (nrow(review_table) > 0L) {
                    sprintf("; %s possible pairs to check%s", format(nrow(review_table), big.mark = ","),
                            if (output == "data") " (listed by data_deduplicate(papers))" else " in `$review`")
                  } else ""))
  if (output == "data") return(kept_papers)
  # The rules first, a short table that prints and draws at once; the papers kept after it.
  .bb_result(rule_table, "rules", "records",
             sprintf("%s records kept of %s, %s removed", format(nrow(kept_papers), big.mark = ","),
                     format(nrow(papers), big.mark = ","), format(length(gone), big.mark = ",")),
             list(tables = list(papers = kept_papers, removed = removed, review = review_table)))
}

# Removed records by rule and source; a bar per rule in panels, no colour to read.
.bb_plot_rules <- function(table, about) {
  removed <- about$tables$removed
  if (is.null(removed) || nrow(removed) == 0L) .bad_input("no record was removed: there is nothing to plot")
  source <- if ("origin" %in% names(removed)) removed$origin else rep("all", nrow(removed))
  counted <- as.data.frame(table(rule = removed$rule, origin = source), stringsAsFactors = FALSE)
  counted <- counted[counted$Freq > 0L, , drop = FALSE]
  ggplot2::ggplot(counted, ggplot2::aes(x = .data$Freq, y = .data$origin)) +
    ggplot2::geom_col(width = 0.6, fill = .bb_palette[1L]) +
    ggplot2::facet_wrap(ggplot2::vars(.data$rule), ncol = 1L) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, 0.05)), breaks = .bb_whole_breaks(5L)) +
    ggplot2::labs(x = "Records removed", y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
}

# ---- completeness of every field ---------------------------------------------------

# bibliometrix's fields of the main information and what each holds.
.so_key_fields <- c(AB = "Abstract", AU = "Author", C1 = "Affiliation", CR = "Cited References", DE = "Keywords",
                    DI = "DOI", DT = "Document Type", ID = "Keywords Plus", LA = "Language",
                    PY = "Publication Year", RP = "Corresponding Author", SO = "Journal", TC = "Total Citation",
                    TI = "Title", WC = "Science Categories")

# bibliometrix's rating of a percentage missing.
.so_rating <- function(percent) {
  rating <- ifelse(percent <= 0, "Excellent", ifelse(percent <= 10, "Good", ifelse(percent <= 20, "Acceptable",
                   ifelse(percent <= 50, "Poor", "Critical"))))
  rating[is.na(percent) | percent >= 100] <- "Completely missing"
  rating
}

#' Count how complete each field of a bibliography is
#'
#' @description
#' `data_completeness()` counts, for every field of the data, the papers missing
#' it and their share, and gives the rating bibliometrix gives it
#' (`missingData()`). It answers which counts the
#' data can bear: a count that rests on a field is only as good as the field
#' is full. [keyword_descriptives()] shows the papers that have the main fields; this
#' shows every field.
#'
#' @details
#' A value is missing when it is `NA` or, once trimmed, one of
#' `missing_values`; the default is what bibliometrix reads as missing (an
#' empty text, `"NA"`, `"none"` and `"NA,0000,NA"`, its label of a record
#' without author, year and source). The share missing is
#' `100 * missing / papers`. When every citation count is 0, bibliometrix
#' takes the counts to be absent from the export and the field to be missing
#' for every paper; `zero_citations = TRUE` does the same, visibly.
#'
#' The rating (bibliometrix's): `Excellent` with no paper missing, `Good` up
#' to 10\% missing, `Acceptable` up to 20\%, `Poor` up to 50\%, `Critical`
#' above, and `Completely missing` at 100\% or for a field the data does not
#' have. bibliometrix rates the percentage rounded to two decimals, so a
#' field with one paper missing in more than 200,000 is `Excellent` there;
#' here it is rated as it is, `Good`.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame.
#' @param missing_values The texts that count as missing, besides `NA`: a
#'   character vector without `NA`. Default `c("", "NA", "none",
#'   "NA,0000,NA")`.
#' @param zero_citations When every citation count is 0, count the field as
#'   missing for every paper? Default `TRUE`, as bibliometrix does.
#' @param span The first and the last year, such as `c(2015, 2024)`. Default
#'   `NULL`: every paper.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. [get_results()] gives its tables by
#'   name, each a data frame:
#'   * `get_results(x, "completeness")` (also `as.data.frame(x)`): one row
#'     per column of the data, the least missing first (then by name):
#'     `field` (its tidy name), `tag` (bibliometrix's, `NA` for a column it
#'     has no tag for), `papers`, `missing`, `percent_missing` and `rating`.
#'   * `get_results(x, "key_fields")`: one row per field bibliometrix rates
#'     in its main information (`AB`, `AU`, `C1`, `CR`, `DE`, `DI`, `DT`,
#'     `ID`, `LA`, `PY`, `RP`, `SO`, `TC`, `TI`, `WC`), the least missing
#'     first, a field the data lacks counted all missing: `tag`, `field`,
#'     `description`, `missing`, `percent_missing` and `rating`.
#'
#'   `plot(x)` draws the share missing of each field. Raises
#'   `scientometrics_bad_input` for a bad `data`, `missing_values`,
#'   `zero_citations` or `span` (no paper in it).
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("A", "B", "C", "D"), year = c(2020, 2021, NA, 2022),
#'   doi = c("10.1/a", "", NA, "10.1/d"), cited_by_count = c(3, 0, 1, 2)
#' ))
#' # doi: "" and NA are missing, 2 of 4 papers (50%, Poor).
#' complete <- data_completeness(papers)
#' complete
#' get_results(complete, "key_fields")
#' data_completeness(papers, missing_values = character(0))
#' plot(complete)
#' @seealso [keyword_descriptives()] for the main information, [data_deduplicate()].
#' @export
data_completeness <- function(data, missing_values = c("", "NA", "none", "NA,0000,NA"), zero_citations = TRUE,
                         span = NULL) {
  checked <- .bb_check(data)
  if (!(is.character(missing_values) && !anyNA(missing_values))) .bad_input("`missing_values` must be texts, such as \"\"")
  if (!(isTRUE(zero_citations) || isFALSE(zero_citations))) .bad_input("`zero_citations` must be TRUE or FALSE")
  checked$.so_row <- seq_len(nrow(checked))
  rows <- .bb_span(checked, span)$.so_row
  fields <- as.data.frame(lapply(data, .bb_flat), stringsAsFactors = FALSE, check.names = FALSE)[rows, , drop = FALSE]
  papers <- nrow(fields)
  # Each distinct value of a column is looked at once.
  absent <- \(column) is.na(column) | .bb_on_unique(as.character(column), \(written) trimws(written) %in% missing_values)
  missing <- vapply(fields, \(column) sum(absent(column)), integer(1))
  tidy <- .bb_tidy_names(names(fields))
  tag <- .bb_tag_names(tidy)
  tag[tag == tidy & !tag %in% names(.so_key_fields)] <- NA_character_
  citations <- which(tag == "TC")
  if (zero_citations && length(citations)) {
    counts <- .bb_number(fields[[citations[1L]]])
    if (isTRUE(all(counts[!is.na(counts)] == 0))) {
      missing[citations] <- papers
      message("data_completeness: every citation count is 0: counted as missing for every paper (zero_citations = TRUE)")
    }
  }
  percent <- 100 * missing / papers
  table <- data.frame(field = tidy, tag = tag, papers = papers, missing = unname(missing), percent_missing = unname(percent),
                      rating = .so_rating(unname(percent)), stringsAsFactors = FALSE)
  table <- table[order(table$percent_missing, table$field, method = "radix"), , drop = FALSE]
  at <- match(names(.so_key_fields), table$tag)
  key <- data.frame(tag = names(.so_key_fields), field = ifelse(is.na(at), unname(.bb_tidy_names(names(.so_key_fields))), table$field[at]),
                    description = unname(.so_key_fields), missing = ifelse(is.na(at), papers, table$missing[at]),
                    percent_missing = ifelse(is.na(at), 100, table$percent_missing[at]), stringsAsFactors = FALSE)
  key$rating <- .so_rating(key$percent_missing)
  key <- key[order(key$percent_missing, key$description, method = "radix"), , drop = FALSE]
  rownames(key) <- NULL
  message(sprintf("data_completeness: %d fields of %s papers; %d of the %d key fields of bibliometrix are not in the data",
                  nrow(table), format(papers, big.mark = ","), sum(is.na(at)), length(at)))
  .bb_result(table, "completeness", "fields", sprintf("Completeness of %d fields, %s papers", nrow(table), format(papers, big.mark = ",")),
             list(tables = list(key_fields = key)))
}

# The share missing of each field, a bar each, the least complete at the top.
.bb_plot_completeness <- function(table, about) {
  table$field <- factor(table$field, levels = unique(table$field))
  ggplot2::ggplot(table, ggplot2::aes(x = .data$percent_missing, y = .data$field)) +
    ggplot2::geom_col(width = 0.7, fill = .bb_palette[1L]) +
    ggplot2::geom_vline(xintercept = c(10, 20, 50), linetype = "dashed", colour = "grey60", linewidth = .bb_lw(0.4)) +
    ggplot2::scale_x_continuous(limits = c(0, 100), expand = ggplot2::expansion(mult = c(0, 0.02))) +
    ggplot2::labs(x = "Papers missing the field, percent", y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
}
