# The four cleaners, one design. A way two written values can differ is a
# "kind" (accents, a hyphen, a plural, a shared DOI). A kind named in `include`
# is merged; every other kind, and whatever the finders of `find` turn up, is
# only proposed, in a sheet a person answers and replace_data() applies.
# Nothing is merged that was not asked for, and nothing is passed over in silence.

# ---- arguments ---------------------------------------------------------------------

.cd_include <- function(include, kinds) {
  allowed <- c("conservative", kinds, "all")
  if (!(is.character(include) && length(include) >= 1L && !anyNA(include) && all(include %in% allowed))) {
    .bad_input(sprintf("`include` must be among %s", paste(dQuote(allowed, FALSE), collapse = ", ")))
  }
  if ("all" %in% include) kinds else setdiff(include, "conservative")
}

.cd_find <- function(find, finders) {
  allowed <- c("all", finders, "none")
  if (!(is.character(find) && length(find) >= 1L && !anyNA(find) && all(find %in% allowed))) {
    .bad_input(sprintf("`find` must be among %s", paste(dQuote(allowed, FALSE), collapse = ", ")))
  }
  if ("none" %in% find && length(find) > 1L) .bad_input("`find = \"none\"` cannot be given with other finders")
  if ("all" %in% find) finders else setdiff(find, "none")
}

# How alike two values must be, for each measure. One number sets them all.
.cd_threshold <- function(threshold, defaults = c(spelling = 0.7, edit = 0.9)) {
  if (is.null(threshold)) return(defaults)
  if (!(is.numeric(threshold) && length(threshold) == 1L && is.finite(threshold) && threshold > 0 && threshold <= 1)) {
    .bad_input("`threshold` must be NULL or one number above 0 and at most 1")
  }
  defaults[] <- threshold
  defaults
}

.cd_min_papers <- function(min_papers) {
  if (!(is.numeric(min_papers) && length(min_papers) == 1L && is.finite(min_papers) && min_papers >= 1)) {
    .bad_input("`min_papers` must be one number, 1 or more")
  }
}

# The path of the sheet, checked: a new .xlsx or .csv file, never one that exists.
.cd_decisions <- function(decisions) {
  if (is.null(decisions)) return(NULL)
  if (!(is.character(decisions) && length(decisions) == 1L && !is.na(decisions) &&
        grepl("\\.(csv|xlsx)$", decisions, ignore.case = TRUE))) {
    .bad_input("`decisions` must be NULL or a new path ending in .xlsx or .csv")
  }
  .kr_sheet_file(decisions)
  decisions
}

# ---- the values of a column -----------------------------------------------------------

# Every value of every paper, as written: `paper` (row) and `written`.
.cd_values <- function(cells, sep) {
  pieces <- strsplit(as.character(cells), sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  written <- trimws(unlist(pieces, use.names = FALSE))
  keep <- !is.na(written) & nzchar(written)
  list(paper = paper[keep], written = written[keep])
}

# The distinct values with the number of papers under each.
.cd_distinct <- function(spelled) {
  values <- unique(spelled$written)
  code <- match(spelled$written, values)
  papers <- tabulate(code[!duplicated(paste(spelled$paper, code))], nbins = length(values))
  list(values = values, code = code, papers = papers, paper = spelled$paper)
}

# The cells with each value replaced by `new`; a paper where nothing changes
# keeps its cell exactly as it was written.
.cd_rewrite <- function(cells, spelled, new, sep) {
  cells <- as.character(cells)
  changed <- unique(spelled$paper[new != spelled$written])
  rows <- spelled$paper %in% changed
  if (any(rows)) {
    joined <- vapply(split(new[rows], spelled$paper[rows]), paste, character(1), collapse = paste0(sep, " "))
    cells[as.integer(names(joined))] <- joined
  }
  list(cells = cells, papers = length(changed), entries = sum(new != spelled$written))
}

# ---- finding candidates ------------------------------------------------------------------

# A value for comparing: capitals, accents and every sign set aside.
.cd_fold <- function(x) {
  upper <- toupper(x)
  plain <- iconv(upper, "UTF-8", "ASCII//TRANSLIT")
  ok <- !is.na(plain) & !grepl("?", plain, fixed = TRUE)
  accented <- ok & grepl("[^ -~]", upper)
  plain[accented] <- gsub("[\"'^~`]", "", plain[accented])
  upper[ok] <- toupper(plain[ok])
  trimws(gsub("[[:space:]]+", " ", gsub("[^\\p{L}\\p{N}]", " ", upper, perl = TRUE)))
}

# Edit similarity of two values: 1 minus the Levenshtein distance over the longer length.
.cd_similarity <- function(a, b) {
  if (length(a) == 0L) return(numeric())
  distance <- mapply(\(x, y) utils::adist(x, y)[1L], a, b, USE.NAMES = FALSE)
  1 - distance / pmax(nchar(a), nchar(b), 1L)
}

# Pairs at least `least` alike by edit similarity. Every value is compared with
# the values that start with the same two letters, never with all: a slip in the
# first two letters is the price, and it is in the help. Groups above
# `block_limit` values are not compared, and are counted.
.cd_edit_pairs <- function(folded, least, block_limit = 3000L) {
  block <- substr(folded, 1L, 2L)
  usable <- nchar(folded) >= 2L
  members <- split(which(usable), block[usable])
  members <- members[lengths(members) >= 2L]
  skipped <- sum(lengths(members) > block_limit)
  members <- members[lengths(members) <= block_limit]
  pairs <- lapply(members, \(rows) {
    text <- folded[rows]
    similarity <- 1 - utils::adist(text) / pmax(outer(nchar(text), nchar(text), pmax), 1L)
    close <- which(similarity >= least & upper.tri(similarity), arr.ind = TRUE)
    data.frame(a = rows[close[, 1L]], b = rows[close[, 2L]])
  })
  found <- if (length(pairs) > 0L) do.call(rbind, pairs) else data.frame(a = integer(), b = integer())
  rownames(found) <- NULL
  out <- data.frame(a = found$a, b = found$b, source = rep("edit", nrow(found)), stringsAsFactors = FALSE)
  attr(out, "skipped") <- skipped
  out
}

# The words of a value, sorted; a value with no word has no key.
.cd_word_key <- function(upper) {
  key <- .kw_key_word_set(upper)
  key[!nzchar(key)] <- NA_character_
  key
}

# Every candidate pair: those of the kinds not included (`kind_pairs`: a, b,
# source) and those of the finders, among the values in at least `min_papers`
# papers. One row per pair: `from` (the value in fewer papers), `to`, the kinds
# and finders that found it, and the edit similarity of the two.
.cd_candidates <- function(values, papers, kind_pairs, finders, limits, min_papers, caller,
                           rank = rep(0L, length(values))) {
  eligible <- which(papers >= min_papers)
  upper <- toupper(values[eligible])
  count <- papers[eligible]
  labelled <- \(pairs, label) data.frame(a = pairs$a, b = pairs$b, source = rep(label, nrow(pairs)),
                                         stringsAsFactors = FALSE)
  none <- data.frame(a = integer(), b = integer(), source = character(), stringsAsFactors = FALSE)
  by <- list(
    spelling = \() labelled(.kw_minhash_pairs(upper, threshold = limits[["spelling"]]), "spelling"),
    word_order = \() .kw_key_pairs(.cd_word_key(upper), count, "word_order"),
    fingerprint = \() .kw_key_pairs(.kw_key_bigrams(upper), count, "fingerprint"),
    stem = \() {
      key <- .kw_key_by_word(upper, .kw_stem, "SnowballC")
      if (is.null(key)) none else .kw_key_pairs(key, count, "stem")
    },
    acronym = \() labelled(.kw_initials_pairs(upper, count), "acronym"),
    edit = \() .cd_edit_pairs(.cd_fold(upper), limits[["edit"]])
  )
  found <- if (length(eligible) >= 2L) lapply(by[finders], \(finder) finder()) else list()
  skipped <- sum(vapply(found, \(pairs) attr(pairs, "skipped") %||% 0L, numeric(1)))
  if (skipped > 0L) {
    message(sprintf("%s: %d groups of values with the same first two letters were too large for `edit`", caller, skipped))
  }
  found <- lapply(found, \(pairs) data.frame(a = eligible[pairs$a], b = eligible[pairs$b], source = pairs$source,
                                             stringsAsFactors = FALSE))
  kind_pairs <- kind_pairs[papers[kind_pairs$a] >= min_papers & papers[kind_pairs$b] >= min_papers, ]
  pairs <- do.call(rbind, c(list(kind_pairs[c("a", "b", "source")]), unname(found)))
  pairs <- pairs[pairs$a != pairs$b, ]
  empty <- data.frame(from = integer(), to = integer(), kind = character(), similarity = numeric(),
                      stringsAsFactors = FALSE)
  if (nrow(pairs) == 0L) return(empty)
  low <- pmin(pairs$a, pairs$b)
  high <- pmax(pairs$a, pairs$b)
  pair <- match(paste(low, high), unique(paste(low, high)))
  first <- !duplicated(pair)
  # `combined` (several kinds at once) says nothing where one kind alone found the pair.
  finders_known <- c("spelling", "word_order", "fingerprint", "stem", "acronym", "edit")
  kind <- vapply(split(pairs$source, pair), \(found_by) {
    found_by <- unique(found_by)
    if (any(!found_by %in% c(finders_known, "combined", "ids"))) found_by <- setdiff(found_by, "combined")
    paste(found_by, collapse = ", ")
  }, character(1), USE.NAMES = FALSE)
  low <- low[first]
  high <- high[first]
  # `to` is the value of higher `rank` (for a name, the spelled-out one), then the
  # value in more papers; among equals, the first in the alphabet.
  level <- rank[low] == rank[high]
  swap <- rank[low] > rank[high] | (level & papers[low] > papers[high]) |
    (level & papers[low] == papers[high] & values[low] < values[high])
  from <- ifelse(swap, high, low)
  to <- ifelse(swap, low, high)
  folded <- .cd_fold(values)
  data.frame(from = from, to = to, kind = kind, similarity = .cd_similarity(folded[from], folded[to]),
             stringsAsFactors = FALSE)
}

# The sheet a person answers: one row per pair, `merge` empty.
.cd_sheet <- function(values, papers, candidates, evidence = NULL) {
  sheet <- data.frame(from = values[candidates$from], to = values[candidates$to], kind = candidates$kind,
                      similarity = round(candidates$similarity, 3), papers = papers[candidates$from],
                      papers_to = papers[candidates$to], stringsAsFactors = FALSE)
  if (!is.null(evidence)) sheet <- cbind(sheet, evidence)
  sheet$merge <- rep("", nrow(sheet))
  sheet
}

.cd_write <- function(sheet, path, caller, column) {
  if (grepl("\\.csv$", path, ignore.case = TRUE)) .kr_write_csv(sheet, path) else
    writexl::write_xlsx(list(decisions = sheet), path)
  found_by <- table(unlist(strsplit(sheet$kind, ", ", fixed = TRUE)))
  message(sprintf("%s: %s pairs to decide written to %s%s", caller, format(nrow(sheet), big.mark = ","), path,
                  if (nrow(sheet) > 0L) sprintf(" (%s)", paste(sprintf("%s %s", format(as.integer(found_by), big.mark = ","),
                                                                    names(found_by)), collapse = ", ")) else ""))
  message(sprintf("%s: answer yes or no in `merge`, then replace_data(data, \"%s\", \"%s\")", caller, column, path))
}

# The countries each institution of a pair is written from: the country that
# ends the addresses whose first part is that name.
.in_written_from <- function(papers_data, affiliations, values, candidates) {
  if (!affiliations %in% names(papers_data)) return(NULL)
  address <- .cd_values(papers_data[[affiliations]], ";")$written
  name <- .in_name(trimws(sub(",.*$", "", address)))
  ending <- .sc_last_part(address)
  country <- .sc_countries[match(toupper(ending), toupper(.sc_countries))]
  seen <- split(country, name)
  from <- \(index) vapply(.in_name(values[index]), \(value) {
    paste(sort(unique(stats::na.omit(seen[[value]]))), collapse = "; ")
  }, character(1), USE.NAMES = FALSE)
  data.frame(countries = from(candidates$from), countries_to = from(candidates$to), stringsAsFactors = FALSE)
}

# ---- authors -----------------------------------------------------------------------------

.au_kinds <- c("punctuation", "hyphens", "accents", "initials")
.au_finders <- c("spelling", "word_order", "fingerprint", "edit")

# What two spellings of one name share, for each kind of difference.
.au_variant_key <- function(name, kind) {
  key <- .rp_key(name)
  switch(kind,
         punctuation = trimws(gsub("[[:space:]]+", " ", gsub("[^[:alnum:][:space:]-]", " ", key))),
         hyphens = trimws(gsub("[[:space:]]+", " ", gsub("-", " ", key, fixed = TRUE))),
         accents = {
           plain <- iconv(key, "UTF-8", "ASCII//TRANSLIT")
           folded <- !is.na(plain) & !grepl("?", plain, fixed = TRUE) & grepl("[^ -~]", key)
           key[folded] <- toupper(gsub("[\"'^~`]", "", plain[folded]))
           key
         },
         initials = {
           # The family name and the first letter of each given name, read from the name as written.
           given <- .au_given(name)
           letters_only <- gsub("[^\\p{L}[:space:]-]", " ", given, perl = TRUE)
           spelled <- grepl("\\p{L}{2,}", given, perl = TRUE) & !.au_short_form(name)
           first <- ifelse(spelled, gsub("(\\p{L})\\p{L}*", "\\1", letters_only, perl = TRUE), letters_only)
           ifelse(!grepl("[[:space:],]", key), key, paste(.au_family(name), gsub("[^\\p{L}]", "", first, perl = TRUE)))
         })
}

# A name is read in the three ways it is written: "Family, Given" (the comma
# says which is which); "Family G." or "Family GN", the short form of Scopus, whose
# last word is initials; and "Given Family", the full name, whose last word is the
# family name. A family name of several words is whole only in the first. The short
# form is told from the full name by its capitals ("Saqr M." against "Chen Li"), so
# the name is read as written; in a name all in capitals, a last word of one or two
# letters is taken for initials.
.au_short_form <- function(name) {
  name <- trimws(gsub("[[:space:]]+", " ", name))
  capitals <- name == toupper(name)
  ifelse(capitals, grepl("[[:space:]]\\p{L}\\.?\\p{L}?\\.?$", name, perl = TRUE),
         grepl("[[:space:]](\\p{Lu}\\.?-?){1,4}$", name, perl = TRUE))
}

# The family name and the given names of a name as written, in capitals.
.au_family <- function(name) {
  key <- .rp_key(name)
  comma <- grepl(",", key, fixed = TRUE)
  ifelse(comma, trimws(sub(",.*$", "", key)),
         ifelse(.au_short_form(name), trimws(sub("[[:space:]]+[^[:space:]]+$", "", key)), trimws(sub("^.*[[:space:]]+", "", key))))
}

.au_given <- function(name) {
  key <- .rp_key(name)
  comma <- grepl(",", key, fixed = TRUE)
  ifelse(comma, trimws(sub("^[^,]*,", "", key)),
         ifelse(.au_short_form(name), trimws(sub("^.*[[:space:]]+", "", key)),
                ifelse(grepl("[[:space:]]", key), trimws(sub("[[:space:]]+[^[:space:]]+$", "", key)), "")))
}

# The key of a name under several kinds at once (never `initials`, which reads
# the comma and so comes first: see .au_initials_key()).
.au_name_key <- function(name, kinds) {
  Reduce(\(key, kind) .au_variant_key(key, kind), intersect(c("accents", "punctuation", "hyphens"), kinds), .rp_key(name))
}

.au_initials_key <- function(name, kinds) .au_name_key(.au_variant_key(name, "initials"), kinds)

# The form of every written name once the included kinds are one. With
# `initials`, a name reduced to initials joins a spelled-out name only when one
# spelled-out name alone fits it: "Gasevic, D." is not given to Dragan when the
# data also holds Danijela.
.au_merge_names <- function(spelled, kinds) {
  distinct <- .cd_distinct(spelled)
  plain <- setdiff(kinds, c("initials", "ids"))
  key <- .au_name_key(distinct$values, plain)
  spelled_out <- .au_spelled_out(distinct$values)
  unsure <- 0L
  if ("initials" %in% kinds) {
    short <- .au_initials_key(distinct$values, plain)
    fits <- tapply(key[spelled_out], short[spelled_out], \(full) length(unique(full)))
    several <- short %in% names(fits)[fits > 1L]
    key[!several] <- short[!several]
    unsure <- length(unique(short[several & !spelled_out]))
  }
  # The form kept: a spelled-out name before initials, then the form in most
  # papers; among equals, the one with fewer capital letters.
  capitals <- nchar(gsub("[^\\p{Lu}]", "", distinct$values, perl = TRUE))
  best <- order(key, -spelled_out, -distinct$papers, capitals, distinct$values, method = "radix")
  heads <- best[!duplicated(key[best])]
  form <- distinct$values[heads[match(key, key[heads])]]
  # With `accents`, a name is written without its special characters: Gašević and Gasevic are both Gasevic.
  if ("accents" %in% kinds) form <- .bb_plain_names(form)
  list(new = form[distinct$code], before = length(distinct$values), after = length(heads), unsure = unsure)
}

# A name whose given names are written out, not reduced to initials.
.au_spelled_out <- function(name) grepl("\\p{L}{2,}", .au_given(name), perl = TRUE) & !.au_short_form(name)

# A name in initials with every spelled-out name it fits; names in initials that
# fit no spelled-out name, with the most used of them. Two spelled-out names are
# never paired here: Dragan and Danijela share an initial and nothing else.
.au_initials_pairs <- function(distinct, plain, spelled_out) {
  key <- .au_initials_key(distinct$values, plain)
  short <- which(!spelled_out)
  full <- which(spelled_out)
  fitted <- merge(data.frame(a = short, key = key[short]), data.frame(b = full, key = key[full]), by = "key")
  alone <- short[!key[short] %in% key[full]]
  among <- .kw_key_pairs(.au_name_key(distinct$values[alone], union(plain, c("punctuation", "hyphens", "accents"))),
                         distinct$papers[alone], "initials")
  data.frame(a = c(fitted$a, alone[among$a]), b = c(fitted$b, alone[among$b]),
             source = rep("initials", nrow(fitted) + nrow(among)), stringsAsFactors = FALSE)
}

# Each author of each paper with the Scopus author ID beside it, for the papers
# whose authors and IDs line up one to one.
.au_id_table <- function(papers, column, sep) {
  if (!"author_ids" %in% names(papers)) return(NULL)
  cut <- \(cells, at) lapply(strsplit(as.character(cells), at, fixed = TRUE), trimws)
  names_of <- cut(papers[[column]], sep)
  ids_of <- cut(papers$author_ids, ";")
  stated <- !is.na(papers[[column]]) & !is.na(papers$author_ids)
  aligned <- stated & lengths(names_of) == lengths(ids_of)
  table <- data.frame(paper = rep.int(which(aligned), lengths(names_of[aligned])),
                      name = unlist(names_of[aligned]), id = unlist(ids_of[aligned]), stringsAsFactors = FALSE)
  attr(table, "left_out") <- sum(stated & !aligned)
  table
}

# One Scopus author ID, one name: the name most of its papers use.
.au_merge_ids <- function(papers, ids, column, sep) {
  if (!is.null(ids)) return(.au_verb(papers, ids = ids))
  table <- .au_id_table(papers, column, sep)
  if (is.null(table)) {
    .bad_input("`include = \"ids\"` needs the column `author_ids` (a Scopus CSV export read by read_data()), or `ids`")
  }
  usable <- !is.na(table$id) & nzchar(table$id) & !is.na(table$name) & nzchar(table$name)
  counted <- stats::aggregate(list(n = rep(1L, sum(usable))), list(id = table$id[usable], name = table$name[usable]), sum)
  best <- counted[order(counted$id, -counted$n, counted$name, method = "radix"), ]
  best <- best[!duplicated(best$id), ]
  new <- table$name
  new[usable] <- best$name[match(table$id[usable], best$id)]
  moved <- new != table$name
  changed <- unique(table$paper[moved])
  rows <- table$paper %in% changed
  if (any(rows)) {
    joined <- vapply(split(new[rows], table$paper[rows]), paste, character(1), collapse = paste0(sep, " "))
    papers[[column]][as.integer(names(joined))] <- joined
  }
  message(sprintf("clean_authors: ids: %s Scopus author IDs written in more than one way; %s entries rewritten in %s papers%s",
                  format(sum(table(counted$id) > 1L), big.mark = ","),
                  format(sum(moved), big.mark = ","), format(length(changed), big.mark = ","),
                  if (attr(table, "left_out") > 0L) sprintf("; %s papers left as they are (authors and IDs do not line up)",
                                                            format(attr(table, "left_out"), big.mark = ",")) else ""))
  papers
}

# Co-authors two names have in common: the evidence that they are one person.
.au_shared <- function(distinct, candidates) {
  on_paper <- split(distinct$code, distinct$paper)
  under <- split(distinct$paper, distinct$code)
  involved <- unique(c(candidates$from, candidates$to))
  with <- lapply(involved, \(i) setdiff(unique(unlist(on_paper[as.character(under[[as.character(i)]])], use.names = FALSE)), i))
  names(with) <- involved
  as.integer(mapply(\(a, b) length(setdiff(intersect(with[[as.character(a)]], with[[as.character(b)]]), c(a, b))),
                    candidates$from, candidates$to))
}

.au_candidates <- function(papers, column, sep, kinds, finders, limits, min_papers) {
  distinct <- .cd_distinct(.cd_values(papers[[column]], sep))
  plain <- setdiff(kinds, c("initials", "ids"))
  open <- setdiff(.au_kinds, kinds)
  spelled_out <- .au_spelled_out(distinct$values)
  by_kind <- lapply(open, \(kind) {
    if (kind == "initials") return(.au_initials_pairs(distinct, plain, spelled_out))
    .kw_key_pairs(.au_name_key(distinct$values, c(plain, kind)), distinct$papers, kind)
  })
  together <- setdiff(open, "initials")
  if (length(together) > 1L) {
    by_kind <- c(by_kind, list(.kw_key_pairs(.au_name_key(distinct$values, c(plain, together)), distinct$papers, "combined")))
  }
  table <- if (!"ids" %in% kinds) .au_id_table(papers, column, sep)
  by_id <- if (!is.null(table) && nrow(table) > 0L) {
    seen <- unique(data.frame(name = match(table$name, distinct$values), id = table$id))
    seen <- seen[!is.na(seen$name) & !is.na(seen$id) & nzchar(seen$id), ]
    best <- seen[order(seen$id, -distinct$papers[seen$name], seen$name, method = "radix"), ]
    best <- best[!duplicated(best$id), ]
    head <- best$name[match(seen$id, best$id)]
    data.frame(a = seen$name, b = head, source = rep("ids", nrow(seen)), stringsAsFactors = FALSE)
  }
  kind_pairs <- do.call(rbind, c(by_kind, list(by_id, data.frame(a = integer(), b = integer(), source = character()))))
  candidates <- .cd_candidates(distinct$values, distinct$papers, kind_pairs, finders, limits, min_papers, "clean_authors",
                               rank = as.integer(spelled_out))
  sheet <- .cd_sheet(distinct$values, distinct$papers, candidates,
                     data.frame(shared_coauthors = if (nrow(candidates) > 0L) .au_shared(distinct, candidates) else integer()))
  sheet <- sheet[order(-sheet$shared_coauthors, -sheet$similarity, sheet$from), ]
  rownames(sheet) <- NULL
  sheet
}

#' Clean author names
#'
#' @description
#' Gives each author one written name. By default a name is one whether it
#' is written with its special characters or without, in capitals or not, and
#' it is written without them. Every other way two names can
#' differ is a kind that is merged only when it is named in `include`, and is
#' otherwise proposed: with `decisions`, the pairs that may be one person are
#' written to a sheet for a person to answer, and [replace_data()] applies
#' the answers. Nothing is merged that was not asked for.
#'
#' @details
#' The kinds of `include`:
#' * `"punctuation"`: `Baker, Ryan S.` and `Baker, Ryan S`;
#' * `"hyphens"`: `Delgado-Kloos` and `Delgado Kloos`;
#' * `"accents"`: `Gašević` and `Gasevic`;
#' * `"initials"`: `Saqr, M.` and `Saqr, Mohammed`. A name in initials joins a
#'   spelled-out name only when one spelled-out name alone fits it; the
#'   others are counted in a message and stay as written;
#' * `"ids"`: the names written under one Scopus author ID, read from the
#'   column `author_ids` (a Scopus CSV export read by [read_data()]), or
#'   from `ids`.
#'
#' The form kept is a spelled-out name before initials, then the one in
#' most papers; with `"accents"` it is written without special characters.
#'
#' The finders of `find` look for names that may be one person and merge
#' nothing:
#' * `"spelling"`: three-letter chunks in common (Jaccard, 0.7 or more);
#' * `"word_order"`: the same words in another order, which finds compound
#'   family names written two ways (`Buckingham Shum, Simon` and
#'   `Shum, Simon Buckingham`);
#' * `"fingerprint"`: the same letter pairs, which finds a stray space or
#'   hyphen;
#' * `"edit"`: 1 minus the Levenshtein distance over the longer length, 0.9
#'   or more, on the names without accents and signs. A name is compared
#'   with the names that start with the same two letters.
#'
#' The sheet has one row per pair: `from` (the name in fewer papers; a name
#' in initials before a spelled-out one), `to`, `kind` (the kinds and finders
#' that found the pair; `combined` is several kinds at once, a hyphen and an
#' accent), `similarity` (the edit similarity), `papers`, `papers_to`,
#' `shared_coauthors` and an empty `merge`. Co-authors in common are the evidence that two names are one
#' person, and the pairs with most of them come first; they are not proof.
#' Short names are the weak point of every measure here (`Chen, Li` and
#' `Chen, Xi`).
#'
#' @param data A bibliography ([as_tidy()], [read_data()]) or a
#'   bibliometrix data frame.
#' @param include The kinds of difference merged without asking. Default
#'   `"accents"`: a name written with and without its special characters is
#'   one name, and it is written without them (`Gasevic`, not `Gašević`).
#'   `"conservative"` merges capitals and spacing only and changes no
#'   letter. Any of the kinds in the details, or `"all"` for every one.
#' @param decisions `NULL` (the default), or the path of a new `.xlsx` or
#'   `.csv` file: the pairs left to decide are written there. The data is
#'   cleaned and returned all the same.
#' @param find How pairs are looked for, for the sheet only. Default `"all"`:
#'   every finder in the details. `"none"` leaves the kinds not included as
#'   the only proposals.
#' @param threshold How alike two values must be for the finders that
#'   measure it, from 0 to 1. Default `NULL`: each measure's own, given in
#'   the details. One number sets them all.
#' @param min_papers Only values in at least this many papers go to the
#'   sheet. Default 1.
#' @param ids With `include = "ids"`, the Scopus CSV exports (paths or a data
#'   frame) that hold `EID` and `Author(s) ID`, for data that has no
#'   `author_ids` column. Default `NULL`.
#' @param column The column of author names. Default `"authors"`.
#' @param sep The separator of the values of a paper. Default `";"`.
#'
#' @return The bibliography, tidy, one row per paper, with the cleaned names
#'   in `column` and the names as they were in `<column>_original`. Messages
#'   count the written forms before and after and name what was treated as
#'   one.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument, for a `decisions`
#' file that exists, and for `include = "ids"` without Scopus author IDs.
#'
#' @examples
#' papers <- as_tidy(data.frame(
#'   authors = c("Gašević, Dragan; Saqr, Mohammed", "Gasevic, Dragan; SAQR, Mohammed",
#'               "Gašević, Dragan; Saqr, M."),
#'   year = c(2021, 2022, 2023)
#' ))
#' clean_authors(papers)
#' clean_authors(papers, include = "conservative")
#'
#' # The pairs left to decide go to a sheet; answer yes or no in its `merge`
#' # column, then apply it. Unanswered rows change nothing.
#' sheet <- tempfile(fileext = ".csv")
#' cleaned <- clean_authors(papers, decisions = sheet)
#' utils::read.csv(sheet)
#' replace_data(cleaned, "authors", sheet)
#' @seealso [replace_data()], [clean_keywords()], [clean_institutions()],
#'   [clean_references()]
#' @export
clean_authors <- function(data, include = "accents", decisions = NULL, find = "all", threshold = NULL,
                          min_papers = 1, ids = NULL, column = "authors", sep = ";") {
  papers <- as_tidy(data)
  .bb_one_string(column, "column")
  .bb_one_string(sep, "sep")
  if (!column %in% names(papers)) column <- .bb_tidy_names(column)
  .bb_needs(papers, column)
  kinds <- .cd_include(include, c(.au_kinds, "ids"))
  finders <- .cd_find(find, .au_finders)
  limits <- .cd_threshold(threshold)
  .cd_min_papers(min_papers)
  path <- .cd_decisions(decisions)
  if (!is.null(ids) && !"ids" %in% kinds) .bad_input("`ids` is read only with `include = \"ids\"`")
  as_written <- papers[[column]]
  if ("ids" %in% kinds) papers <- .au_merge_ids(papers, ids, column, sep)
  spelled <- .cd_values(papers[[column]], sep)
  merged <- .au_merge_names(spelled, kinds)
  rewritten <- .cd_rewrite(papers[[column]], spelled, merged$new, sep)
  papers[[column]] <- rewritten$cells
  original <- paste0(column, "_original")
  if (!original %in% names(papers)) papers[[original]] <- as_written
  message(sprintf("clean_authors: %s written forms are %s names; %s papers changed; forms treated as one when they differ only by %s",
                  format(merged$before, big.mark = ","), format(merged$after, big.mark = ","),
                  format(rewritten$papers, big.mark = ","),
                  paste(c("capitals", "spacing", setdiff(kinds, "ids")), collapse = ", ")))
  if (merged$unsure > 0L) {
    message(sprintf("clean_authors: %s names in initials fit more than one spelled-out name and stay as written",
                    format(merged$unsure, big.mark = ",")))
  }
  if (!is.null(path)) {
    .cd_write(.au_candidates(papers, column, sep, kinds, finders, limits, min_papers), path, "clean_authors", column)
  }
  papers
}

# ---- keywords ------------------------------------------------------------------------------

.kw_finders <- c("spelling", "word_order", "fingerprint", "stem", "acronym", "edit")

# The key of each value when `kinds` are one, as the keyword cleaner computes it.
.kw_key_as <- function(values, kinds) {
  before <- .kw_state$same
  .kw_state$same <- kinds
  on.exit(.kw_state$same <- before, add = TRUE, after = FALSE)
  .kw_key(.kw_brackets(.kw_normalise(values))$term)
}

.kw_kind_pairs <- function(distinct, kinds, open) {
  by_kind <- lapply(open, \(kind) .kw_key_pairs(.kw_key_as(distinct$values, c(kinds, kind)), distinct$papers, kind))
  # Two values that differ in more than one kind at once (CHAT-BOTS, CHATBOT).
  together <- if (length(open) > 1L) .kw_key_pairs(.kw_key_as(distinct$values, c(kinds, open)), distinct$papers, "combined")
  do.call(rbind, c(by_kind, list(together, data.frame(a = integer(), b = integer(), source = character()))))
}

#' Clean keywords
#'
#' @description
#' Gives each keyword one written form. By default only what carries no
#' meaning is merged: capitals and spacing. Every other way two keywords can
#' differ is a kind that is merged only when it is named in `include`, and is
#' otherwise proposed: with `decisions`, the pairs that may be one keyword
#' are written to a sheet for a person to answer, and [replace_data()]
#' applies the answers.
#'
#' @details
#' The kinds of `include`: `"punctuation"` (`E-LEARNING.` and `E-LEARNING`),
#' `"hyphens"` (`CHAT-BOT`, `CHAT BOT`, `CHATBOT`), `"accents"`, `"plurals"`
#' (`MOOCS` and `MOOC`) and `"brackets"` (`MOOC (MASSIVE OPEN ONLINE COURSE)`).
#' The form kept is the one in most papers.
#'
#' The finders of `find` look for keywords that may be one and merge
#' nothing: `"spelling"` (three-letter chunks in common, Jaccard 0.7 or
#' more), `"word_order"` (`PSYCHOLOGY, CLINICAL`), `"fingerprint"` (the same
#' letter pairs), `"stem"` (the words share their stems; needs SnowballC),
#' `"acronym"` (`NLP` and `NATURAL LANGUAGE PROCESSING`) and `"edit"` (edit
#' similarity 0.9 or more, among keywords that start with the same two
#' letters). Spelled alike is not the same concept (`JUSTICE`, `INJUSTICE`),
#' which is why these are never merged without an answer.
#'
#' The sheet has one row per pair: `from` (the keyword in fewer papers),
#' `to`, `kind`, `similarity` (the edit similarity), `papers`, `papers_to`
#' and an empty `merge`.
#'
#' @inheritParams clean_authors
#' @param min_papers Only keywords in at least this many papers go to the
#'   sheet. Default 5.
#' @param columns The keyword columns, cleaned together so that they agree on
#'   every spelling. Default `"keywords"`.
#' @param replace A table of replacements applied before anything else: a
#'   data frame with the columns `OLD` and `NEW`, a file holding one, or a
#'   list of them. Default `NULL`.
#' @param remove Keywords to take out after the cleaning: the search terms
#'   of the study (`learning analytics` in a study of learning analytics) or
#'   words too general to say anything. A character vector, or a data frame
#'   or file whose first column holds them. Only a whole keyword is removed,
#'   never part of one (`learning` leaves `machine learning`); capitals and
#'   spacing are overlooked. A message counts what was removed and names the
#'   values the data does not hold. Default `NULL`: nothing.
#'
#' @return The bibliography, tidy, one row per paper, with the cleaned
#'   keywords in `columns` and the keywords as they were in
#'   `<column>_original`. Messages count the written forms before and after
#'   and name what was treated as one.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument and for a `decisions`
#' file that exists.
#'
#' @examples
#' papers <- as_tidy(data.frame(
#'   keywords = c("MOOC; Chat-bots", "moocs; Chatbot", "MOOC", "Moocs; chatbot"),
#'   year = 2020:2023
#' ))
#' clean_keywords(papers)
#' clean_keywords(papers, include = c("plurals", "hyphens"))
#'
#' sheet <- tempfile(fileext = ".csv")
#' cleaned <- clean_keywords(papers, decisions = sheet, min_papers = 1)
#' utils::read.csv(sheet)
#' @seealso [replace_data()], [clean_authors()], [clean_institutions()],
#'   [clean_references()]
#' @export
clean_keywords <- function(data, include = "conservative", decisions = NULL, find = "all", threshold = NULL,
                           min_papers = 5, columns = "keywords", replace = NULL, remove = NULL) {
  kinds <- .kw_include(include)
  finders <- .cd_find(find, .kw_finders)
  limits <- .cd_threshold(threshold)
  .cd_min_papers(min_papers)
  path <- .cd_decisions(decisions)
  words <- if (!is.null(remove)) .rp_remove_list(remove)
  papers <- .kw_verb(data, columns = columns, replace = replace, include = include)
  held <- intersect(c(columns, .bb_tidy_names(columns)), names(papers))
  # After the cleaning, so that each value to remove is met in the one form its keyword now has.
  if (!is.null(words)) papers <- Reduce(\(cleaned, column) .rp_remove(cleaned, column, words, ";", "clean_keywords"), held, papers)
  if (!is.null(path)) {
    pooled <- do.call(paste, c(lapply(held, \(column) ifelse(is.na(papers[[column]]), "", as.character(papers[[column]]))),
                               sep = ";"))
    distinct <- .cd_distinct(.cd_values(pooled, ";"))
    candidates <- .cd_candidates(distinct$values, distinct$papers,
                                 .kw_kind_pairs(distinct, kinds, setdiff(.kw_kinds, kinds)),
                                 finders, limits, min_papers, "clean_keywords")
    sheet <- .cd_sheet(distinct$values, distinct$papers, candidates)
    sheet <- sheet[order(-sheet$similarity, -(sheet$papers + sheet$papers_to), sheet$from), ]
    rownames(sheet) <- NULL
    .cd_write(sheet, path, "clean_keywords", held[1L])
  }
  papers
}

# ---- institutions ----------------------------------------------------------------------------

.in_finders <- c("spelling", "word_order", "fingerprint", "stem", "edit")

#' Clean institution names
#'
#' @description
#' Reads the institution of each address and gives each institution one
#' written name, in `institutions`. By default only what carries no meaning
#' is merged: capitals and spacing, and a leading "The" when both forms are
#' written from one country. Every other difference is a kind that is merged
#' only when named in `include`, and is otherwise proposed: with `decisions`,
#' the pairs that may be one institution are written to a sheet for a person
#' to answer, and [replace_data()] applies the answers.
#'
#' @details
#' The institution of an address is its first part, as written, unless that
#' part is only a place, a unit or a title. The kinds of `include`:
#' `"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"`, `"brackets"`, as
#' for [clean_keywords()], and `"units"`, which also sets aside a first part
#' that no word marks as an institution.
#'
#' The finders of `find` merge nothing: `"spelling"`, `"word_order"`,
#' `"fingerprint"`, `"stem"` and `"edit"`, as for [clean_keywords()]. A
#' leading "The" not joined by the country rule is proposed as the kind
#' `article`.
#'
#' The sheet has one row per pair: `from` (the name in fewer papers), `to`,
#' `kind`, `similarity`, `papers`, `papers_to`, `countries` and
#' `countries_to` (the countries that end the addresses each name is written
#' in) and an empty `merge`. One name in two countries is often two
#' institutions.
#'
#' @inheritParams clean_keywords
#' @param min_papers Only names in at least this many papers go to the
#'   sheet. Default 1.
#' @param affiliations The column of addresses. Default `"addresses"`.
#' @param openalex `TRUE` asks OpenAlex which institutions each paper with a
#'   DOI has, and uses its names where it identifies them. Default `FALSE`:
#'   nothing leaves the computer.
#' @param mailto With `openalex = TRUE`, an e-mail address for OpenAlex's
#'   polite pool. Default `NULL`.
#'
#' @return The bibliography, tidy, one row per paper, with the institutions
#'   in `institutions` and what was there before in `institutions_original`.
#'   Messages count where the names came from and name what was treated as
#'   one.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument and for a `decisions`
#' file that exists.
#'
#' @examples
#' papers <- as_tidy(data.frame(
#'   addresses = c("University of Eastern Finland, Joensuu, Finland",
#'                 "UNIVERSITY OF EASTERN FINLAND, Joensuu, Finland; Univ. of Oulu, Oulu, Finland",
#'                 "University of Oulu, Oulu, Finland"),
#'   year = 2021:2023
#' ))
#' cleaned <- clean_institutions(papers)
#' to_long(cleaned, what = "institutions")
#' @seealso [replace_data()], [list_institutions()], [clean_authors()],
#'   [clean_keywords()], [clean_references()]
#' @export
clean_institutions <- function(data, include = "conservative", decisions = NULL, find = "all", threshold = NULL,
                               min_papers = 1, affiliations = "addresses", replace = NULL, openalex = FALSE,
                               mailto = NULL) {
  kinds <- .in_include(include)
  finders <- .cd_find(find, .in_finders)
  limits <- .cd_threshold(threshold)
  .cd_min_papers(min_papers)
  path <- .cd_decisions(decisions)
  papers <- .in_verb(data, affiliations = affiliations, replace = replace, openalex = openalex, mailto = mailto,
                     include = include)
  if (!is.null(path)) {
    distinct <- .cd_distinct(.cd_values(papers$institutions, ";"))
    spelling <- intersect(kinds, .kw_kinds)
    article <- .kw_key_pairs(sub("^THE[[:space:]]+", "", .kw_key_as(distinct$values, spelling)), distinct$papers, "article")
    kind_pairs <- rbind(.kw_kind_pairs(distinct, spelling, setdiff(.kw_kinds, spelling)), article)
    candidates <- .cd_candidates(distinct$values, distinct$papers, kind_pairs, finders, limits, min_papers,
                                 "clean_institutions")
    sheet <- .cd_sheet(distinct$values, distinct$papers, candidates,
                       .in_written_from(papers, .bb_tidy_names(affiliations), distinct$values, candidates))
    sheet <- sheet[order(-sheet$similarity, -(sheet$papers + sheet$papers_to), sheet$from), ]
    rownames(sheet) <- NULL
    .cd_write(sheet, path, "clean_institutions", "institutions")
  }
  papers
}

# ---- references ------------------------------------------------------------------------------

.rf_kinds <- c("doi", "title", "page")

#' Clean cited references
#'
#' @description
#' Gives each cited work one written form, so that it is one line of a
#' ranking and one node of a co-citation network. By default only what
#' carries no meaning is merged: capitals and spacing. Every other sign that
#' two references are one work is a kind that is merged only when named in
#' `include`, and is otherwise proposed: with `decisions`, the pairs that
#' may be one work are written to a sheet for a person to answer, and
#' [replace_data()] applies the answers.
#'
#' @details
#' The kinds of `include`:
#' * `"doi"`: the same DOI. A book and its chapters can share one;
#' * `"title"`: the same first author, year and start of the title, unless
#'   two pages are written and differ;
#' * `"page"`: the same first author, year and first page, with texts at
#'   least 0.7 alike.
#'
#' The form kept is the spelling most papers use.
#'
#' The one finder of `find` is `"edit"`: for one first author and year, texts
#' at least `threshold` alike (1 minus the Levenshtein distance over the
#' longer length, on the text after the authors; 0.75 unless set). It merges
#' nothing. In a check of 330 such pairs against Crossref, the pairs 0.9 or
#' more alike were all one work, and of those between 0.75 and 0.9, 95 in
#' 100.
#'
#' The sheet has one row per pair: `from` (the reference in fewer papers),
#' `to`, `kind`, `similarity`, `papers`, `papers_to`, `pages` (`same`,
#' `differ` or `unknown`: two pages that differ may be two works) and an
#' empty `merge`.
#'
#' A reference is read as Scopus and bibliometrix write it: the authors
#' first, each as family name and initials, then title, source and numbers,
#' with the year in brackets. A title that holds a `;` is put back together.
#'
#' @inheritParams clean_authors
#' @param min_papers Only references cited by at least this many papers go
#'   to the sheet. Default 1.
#' @param block_limit The largest number of spellings by one first author and
#'   year that are compared with each other. Default 500; larger groups are
#'   counted in a message.
#'
#' @return The bibliography, tidy, one row per paper: `references` holds the
#'   cleaned references and `references_original` the references as they
#'   were. A message counts the spellings before and after and the merges by
#'   kind.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad argument, for a `decisions`
#' file that exists, and when there is no `references` column or it is
#' empty.
#'
#' @references
#' Olensky, M., Schmidt, M., & van Eck, N. J. (2016). Evaluation of the
#' citation matching algorithms of CWTS and iFQ in comparison to the Web of
#' Science. *Journal of the Association for Information Science and
#' Technology, 67*(10), 2550-2564. \doi{10.1002/asi.23590}
#'
#' Thor, A., Marx, W., Leydesdorff, L., & Bornmann, L. (2016). Introducing
#' CitedReferencesExplorer (CRExplorer): a program for reference publication
#' year spectroscopy with cited references standardization. *Journal of
#' Informetrics, 10*(2), 503-515. \doi{10.1016/j.joi.2016.02.005}
#'
#' @examples
#' papers <- data.frame(
#'   CR = c(paste("SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT,",
#'                "COMPUTERS & EDUCATION, 175, (2021)"),
#'          paste("SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT,",
#'                "COMPUT. EDUC., 175, (2021); TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)")),
#'   PY = c(2022, 2023)
#' )
#' clean_references(papers)
#' cleaned <- clean_references(papers, include = "title")
#' to_long(cleaned, what = "references")
#' @seealso [replace_data()], [list_references()], [clean_authors()],
#'   [clean_keywords()], [clean_institutions()]
#' @export
clean_references <- function(data, include = "conservative", decisions = NULL, find = "all", threshold = NULL,
                             min_papers = 1, sep = ";", block_limit = 500) {
  .bb_one_string(sep, "sep")
  papers <- as_tidy(data)
  .bb_needs(papers, "references")
  kinds <- .cd_include(include, .rf_kinds)
  finders <- .cd_find(find, "edit")
  least <- .cd_threshold(threshold, c(edit = 0.75))[["edit"]]
  .cd_min_papers(min_papers)
  path <- .cd_decisions(decisions)
  .bb_whole(block_limit, "block_limit", least = 2)
  distinct <- .rf_distinct(papers, sep)
  parsed <- distinct$parsed
  pairs <- .rf_pairs(parsed, least, block_limit)
  by_kind <- list(doi = pairs$doi[c("from", "to")], title = pairs$title[c("from", "to")],
                  page = pairs$similar[pairs$similar$same_page, c("from", "to")])
  same <- .rf_same_key(.rp_key(parsed$reference))
  applied <- do.call(rbind, c(list(same), unname(by_kind[kinds])))
  group <- .rf_groups(nrow(parsed), applied$from, applied$to)
  counted <- paste0("pairs joined: ", paste(c(sprintf("%s by capitals and spacing", format(nrow(same), big.mark = ",")),
                     vapply(kinds, \(kind) sprintf("%s by %s", format(nrow(by_kind[[kind]]), big.mark = ","), kind),
                            character(1))), collapse = ", "))
  cleaned <- .rf_apply(papers, distinct, group, sep, counted, pairs$skipped)
  if (!is.null(path)) .cd_write(.rf_candidates(parsed, pairs, by_kind, kinds, finders, least, group, min_papers), path,
                                "clean_references", "references")
  cleaned
}

# The pairs no included kind merged: those of the other kinds and, with the
# `edit` finder, the texts alike. Each side is the form its group was given, so
# that the sheet names values the cleaned data holds.
.rf_candidates <- function(parsed, pairs, by_kind, kinds, finders, least, group, min_papers) {
  open <- setdiff(.rf_kinds, kinds)
  alike <- pairs$similar[pairs$similar$similarity >= least, c("from", "to")]
  found <- c(lapply(open, \(kind) cbind(by_kind[[kind]], source = rep(kind, nrow(by_kind[[kind]])))),
             if ("edit" %in% finders) list(cbind(alike, source = rep("edit", nrow(alike)))))
  found <- do.call(rbind, c(found, list(data.frame(from = integer(), to = integer(), source = character()))))
  form <- .rf_forms(parsed, group)
  head_of <- match(form, parsed$reference)
  cited <- as.integer(tapply(parsed$papers, group, sum)[as.character(group)])
  a <- head_of[found$from]
  b <- head_of[found$to]
  keep <- a != b & cited[a] >= min_papers & cited[b] >= min_papers
  empty <- data.frame(from = character(), to = character(), kind = character(), similarity = numeric(),
                      papers = integer(), papers_to = integer(), pages = character(), merge = character(),
                      stringsAsFactors = FALSE)
  if (!any(keep)) return(empty)
  a <- a[keep]
  b <- b[keep]
  low <- pmin(a, b)
  high <- pmax(a, b)
  pair <- match(paste(low, high), unique(paste(low, high)))
  first <- !duplicated(pair)
  kind <- vapply(split(found$source[keep], pair), \(found_by) paste(unique(found_by), collapse = ", "), character(1),
                 USE.NAMES = FALSE)
  low <- low[first]
  high <- high[first]
  swap <- cited[low] > cited[high] | (cited[low] == cited[high] & parsed$reference[low] < parsed$reference[high])
  from <- ifelse(swap, high, low)
  to <- ifelse(swap, low, high)
  text <- substr(parsed$body, 1L, 90L)
  differ <- !is.na(parsed$page[from]) & !is.na(parsed$page[to]) & parsed$page[from] != parsed$page[to]
  known <- !is.na(parsed$page[from]) & !is.na(parsed$page[to])
  sheet <- data.frame(from = parsed$reference[from], to = parsed$reference[to], kind = kind,
                      similarity = round(.cd_similarity(text[from], text[to]), 3), papers = cited[from],
                      papers_to = cited[to], pages = ifelse(differ, "differ", ifelse(known, "same", "unknown")),
                      merge = rep("", length(from)), stringsAsFactors = FALSE)
  sheet <- sheet[order(-sheet$similarity, -(sheet$papers + sheet$papers_to), sheet$from), ]
  rownames(sheet) <- NULL
  sheet
}
