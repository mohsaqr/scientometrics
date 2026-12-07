# The four cleaners, one design. A way two written values can differ is a
# "kind" (accents, a hyphen, a plural, a shared DOI). A kind named in `include`
# is merged; every other kind, and whatever the finders of `find` turn up, is
# only proposed, in a sheet a person answers and data_replace() applies.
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
  plain <- .bb_translit(upper)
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
    (level & papers[low] == papers[high] & .bb_before(values[low], values[high]))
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
  message(sprintf("%s: answer yes or no in `merge`, then data_replace(data, \"%s\", \"%s\")", caller, column, path))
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
           plain <- .bb_translit(key)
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

# The place of each name in the alphabet, the same on every system: family name, then given name, a letter with an
# accent beside the plain one (Emond with or without its accent comes before Zeta). A name the system cannot write
# in plain letters keeps its own.
.au_alphabet <- function(name) {
  key <- paste(.au_family(name), .au_given(name), sep = "\r")
  plain <- .bb_translit(key)
  key <- ifelse(is.na(plain) | grepl("?", plain, fixed = TRUE), key, toupper(plain))
  match(key, sort(unique(key), method = "radix"))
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
  if (!"author_ids" %in% names(papers) || all(is.na(papers$author_ids))) return(.au_orcid_table(papers, column, sep))
  cut <- \(cells, at) lapply(strsplit(as.character(cells), at, fixed = TRUE), trimws)
  names_of <- cut(papers[[column]], sep)
  ids_of <- cut(papers$author_ids, ";")
  stated <- !is.na(papers[[column]]) & !is.na(papers$author_ids)
  aligned <- stated & lengths(names_of) == lengths(ids_of)
  table <- data.frame(paper = rep.int(which(aligned), lengths(names_of[aligned])), position = sequence(lengths(names_of[aligned])),
                      name = unlist(names_of[aligned]), id = unlist(ids_of[aligned]), stringsAsFactors = FALSE)
  # An identifier is one author within its database: the same number in two databases is two authors.
  if ("database" %in% names(papers)) {
    source <- as.character(papers$database)[table$paper]
    table$id <- ifelse(is.na(table$id) | !nzchar(table$id) | is.na(source), table$id, paste(source, table$id, sep = ":"))
  }
  attr(table, "left_out") <- sum(stated & !aligned)
  attr(table, "label") <- if (any(grepl("https?://", table$id))) "author IDs" else "Scopus author IDs"
  table
}

# The names of the byline that an ORCID stands for, in an export that writes "Family, Given/ORCID" (Web of
# Science). The name there is that of the ORCID record, in an order of its own and sometimes misspelled, so an
# ORCID is given to an author only when its family name is the family name of exactly one author of the paper,
# the given names start with the same letter, and that author gets no other ORCID. On 4,440 real records nine
# ORCIDs in ten find their author this way.
.au_orcid_table <- function(papers, column, sep) {
  if (!"orcids" %in% names(papers) || !any(grepl("/", papers$orcids, fixed = TRUE))) return(NULL)
  cut <- \(cells, at) lapply(strsplit(as.character(cells), at, fixed = TRUE), trimws)
  letters_of <- \(text) gsub("[^A-Z]", "", toupper(.au_variant_key(text, "accents")))
  stated <- which(!is.na(papers[[column]]) & !is.na(papers$orcids))
  names_of <- cut(papers[[column]][stated], sep)
  entries_of <- cut(papers$orcids[stated], ";")
  byline <- data.frame(paper = rep.int(stated, lengths(names_of)), position = sequence(lengths(names_of)),
                       name = unlist(names_of), stringsAsFactors = FALSE)
  # A name of the byline is "Family, Given" or "Given Family": its letters end, or begin, with the family name.
  inverted <- grepl(",", byline$name, fixed = TRUE)
  byline$key <- letters_of(ifelse(inverted, paste(sub("^[^,]*,", "", byline$name), sub(",.*$", "", byline$name)), byline$name))
  entries <- data.frame(paper = rep.int(stated, lengths(entries_of)), entry = unlist(entries_of), stringsAsFactors = FALSE)
  entries <- entries[grepl("/", entries$entry, fixed = TRUE), ]
  entries$id <- sub("^.*/", "", entries$entry)
  written <- sub("/[^/]*$", "", entries$entry)
  entries$family <- letters_of(sub(",.*$", "", written))
  entries$given <- letters_of(ifelse(grepl(",", written, fixed = TRUE), sub("^[^,]*,", "", written), ""))
  entries <- entries[nchar(entries$family) >= 2L & grepl("^[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9X]$", entries$id), ]
  entries$entry_row <- seq_len(nrow(entries))
  paired <- merge(entries, byline, by = "paper")
  fits <- endsWith(paired$key, paired$family) & nchar(paired$key) > nchar(paired$family) &
    (!nzchar(paired$given) | substr(paired$key, 1L, 1L) == substr(paired$given, 1L, 1L))
  paired <- paired[fits, ]
  # One author for the ORCID, and one ORCID for the author, in the paper.
  authors_fit <- table(paired$entry_row)
  paired <- paired[paired$entry_row %in% names(authors_fit)[authors_fit == 1L], ]
  author_of <- paste(paired$paper, paired$position)
  ids_fit <- tapply(paired$id, author_of, \(ids) length(unique(ids)))
  paired <- paired[author_of %in% names(ids_fit)[ids_fit == 1L], ]
  table <- data.frame(paper = paired$paper, position = paired$position, name = paired$name, id = paired$id,
                      stringsAsFactors = FALSE)
  attr(table, "left_out") <- 0L
  attr(table, "unmatched") <- nrow(entries) - nrow(table)
  attr(table, "label") <- "ORCIDs"
  table
}

.au_merge_ids <- function(papers, ids, column, sep, needed = TRUE) {
  if (!is.null(ids)) return(.au_verb(papers, ids = ids))
  table <- .au_id_table(papers, column, sep)
  if (is.null(table)) {
    if (!needed) return(papers)
    .bad_input(paste("`include = \"ids\"` needs the column `author_ids` (a Scopus CSV export read by data_read()),",
                     "ORCIDs written with their names (a Web of Science export), or `ids`"))
  }
  usable <- !is.na(table$id) & nzchar(table$id) & !is.na(table$name) & nzchar(table$name)
  if (!any(usable)) return(papers)
  counted <- stats::aggregate(list(n = rep(1L, sum(usable))), list(id = table$id[usable], name = table$name[usable]), sum)
  best <- counted[order(counted$id, -counted$n, counted$name, method = "radix"), ]
  best <- best[!duplicated(best$id), ]
  new <- table$name
  new[usable] <- best$name[match(table$id[usable], best$id)]
  moved <- new != table$name
  changed <- unique(table$paper[moved])
  if (length(changed) > 0L) {
    # Each name is replaced at its own place on the byline: two authors of one paper may be written alike.
    places <- split(data.frame(position = table$position[moved], new = new[moved], stringsAsFactors = FALSE),
                    table$paper[moved])
    written <- lapply(strsplit(as.character(papers[[column]][changed]), sep, fixed = TRUE), trimws)
    rewritten <- mapply(\(names, at) {
      names[at$position] <- at$new
      paste(names, collapse = paste0(sep, " "))
    }, written, places[as.character(changed)])
    papers[[column]] <- as.character(papers[[column]])
    papers[[column]][changed] <- rewritten
  }
  label <- attr(table, "label")
  unmatched <- attr(table, "unmatched") %||% 0L
  message(sprintf("author_clean: ids: %s %s written in more than one way; %s entries rewritten in %s papers%s%s",
                  format(sum(table(counted$id) > 1L), big.mark = ","), label,
                  format(sum(moved), big.mark = ","), format(length(changed), big.mark = ","),
                  if (attr(table, "left_out") > 0L) sprintf("; %s papers left as they are (authors and IDs do not line up)",
                                                            format(attr(table, "left_out"), big.mark = ",")) else "",
                  if (unmatched > 0L) sprintf("; %s ORCIDs not used (their name fits no one author of the paper)",
                                              format(unmatched, big.mark = ",")) else ""))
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

#' Give each author one written name
#'
#' `author_clean()` rewrites the author names of every paper so that one
#' person is written one way, and keeps the names as they were beside them.
#' It answers the question a count of authors depends on: which written forms
#' are one person? By default a name is one whatever its capitals, its spacing
#' and its special characters, and it is written without them (`Gasevic`, not
#' `Gašević`). Every other way two names can differ is a kind that is merged
#' only when named in `include`. With `decisions`, the pairs that may be one
#' person and were not merged are written to a sheet for a person to answer;
#' [data_replace()] applies the answers. Nothing is merged that was not asked
#' for.
#'
#' A name is read as written: `Family, Given`, the short form of Scopus
#' (`Saqr M.`, whose last word is initials) or the full name (`Mohammed
#' Saqr`). The kinds of `include` are:
#' * `"punctuation"`: `Baker, Ryan S.` and `Baker, Ryan S`;
#' * `"hyphens"`: `Delgado-Kloos` and `Delgado Kloos`;
#' * `"accents"`: `Gašević` and `Gasevic`;
#' * `"initials"`: `Saqr, M.` and `Saqr, Mohammed`. A name in initials joins a
#'   spelled-out name only when one spelled-out name alone fits it
#'   (`Gasevic, D.` stays as written when the data holds both Dragan and
#'   Danijela); the names left as written are counted in a message;
#' * `"ids"`: the names written under one author identifier take the name
#'   most of its papers use. The identifiers are Scopus author IDs (the
#'   column `author_ids` of a Scopus CSV export read by [data_read()], or
#'   `ids`), the author IDs of OpenAlex (the same column, where the
#'   identifiers are one for each author of the paper) or, in a Web of
#'   Science export, ORCIDs. Web of Science writes an
#'   ORCID beside the name of the ORCID record, not in the order of the
#'   byline, so an ORCID is used only where its family name is in the name of
#'   exactly one author of the paper; the others are counted in the message.
#'
#' Identifiers are used whenever the data has them and `include` is left at
#' its default, since they join the spellings of one author without reading
#' the names. Measured on real exports with ORCIDs as the referee, about 1
#' Scopus author ID in 120 holds two people, which agrees with the precision
#' of 98.1% that Scopus reports (Baas et al., 2020). Give `include` without
#' `"ids"` to leave the identifiers unused.
#'
#' Of the forms that are one name, the one kept is a spelled-out name before
#' initials, then the form in most papers, then the form with fewer capital
#' letters, then the first in the alphabet; with `"accents"` it is written
#' without special characters.
#'
#' The finders of `find` only look for pairs for the sheet; they merge
#' nothing. `"spelling"` takes pairs whose three-letter chunks have a Jaccard
#' similarity of at least 0.7, proposed by MinHash (Broder, 1997) so that all
#' pairs are never compared. `"word_order"` takes the same words in another
#' order, which finds a compound family name written two ways
#' (`Buckingham Shum, Simon` and `Shum, Simon Buckingham`). `"fingerprint"`
#' takes the same set of letter pairs, which finds a stray space or hyphen.
#' `"edit"` takes an edit similarity of at least 0.9, \deqn{s = 1 -
#' \frac{d(a, b)}{\max(|a|, |b|)},}{s = 1 - d(a, b) / max(|a|, |b|),} where
#' \eqn{d} is the Levenshtein distance and \eqn{|a|} the number of
#' characters, on the names in capitals without accents and signs; a name is
#' compared only with the names that start with the same two letters, so a
#' slip in the first two letters is not found.
#'
#' The sheet has one row per pair. Co-authors in common are the evidence that
#' two names are one person, and the pairs with most of them come first; they
#' are not proof. Short names are the weak point of every measure here
#' (`Chen, Li` and `Chen, Xi` are 0.86 alike).
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a
#'   bibliometrix data frame, one row per paper.
#' @param include The kinds of difference merged without asking: one or
#'   more of `"punctuation"`, `"hyphens"`, `"accents"`, `"initials"`,
#'   `"ids"`, or `"conservative"` (capitals and spacing only, no letter
#'   changed) or `"all"` (every kind, `"ids"` included, so the data must
#'   hold author identifiers). Default: `"accents"`, and `"ids"` when the
#'   data has identifiers.
#' @param decisions `NULL` (the default) writes no sheet. The path of a new
#'   `.xlsx` or `.csv` file writes the pairs left to decide there; the data is
#'   cleaned and returned all the same. An `.xlsx` sheet needs writexl.
#' @param find The finders that look for pairs for the sheet: one or more of
#'   `"spelling"`, `"word_order"`, `"fingerprint"` and `"edit"`, `"all"`
#'   (the default) or `"none"` (the kinds not included are then the only
#'   pairs). Read only with `decisions`.
#' @param threshold How alike two values must be for `"spelling"` and
#'   `"edit"`: one number above 0 and at most 1, which sets both. Default
#'   `NULL`: 0.7 for `"spelling"`, 0.9 for `"edit"`.
#' @param min_papers Only names in at least this many papers go to the sheet.
#'   Default 1.
#' @param ids With `include = "ids"`, for data that has no `author_ids`
#'   column: the Scopus CSV exports that hold `EID` and `Author(s) ID`, as
#'   paths or as a data frame. Default `NULL`.
#' @param column The column of author names. Default `"authors"`; a
#'   bibliometrix tag such as `"AU"` is read too.
#' @param sep The separator of the names of a paper. Default `";"`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `data.frame`, the bibliography in tidy columns, one row per paper
#'   and in the same order: `column` holds the cleaned names, joined by
#'   `"<sep> "`, and `<column>_original` the names as they were (kept from an
#'   earlier run when the data has it). A paper where nothing changes keeps
#'   its cell exactly as written. Messages count the written forms before and
#'   after, the papers changed, and name what was treated as one.
#'
#'   The sheet written to `decisions` has one row per pair: `from` (the name
#'   in fewer papers, or the name in initials), `to`, `kind` (the kinds and
#'   finders that found the pair, `combined` for several kinds at once such as
#'   a hyphen and an accent), `similarity` (the edit similarity, rounded to
#'   three decimals), `papers` and `papers_to` (the papers under each name),
#'   `shared_coauthors` (the co-authors the two names have in common) and
#'   `merge`, empty, for `yes` or `no`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   papers, when `column` is not in it, for an `include`, `find`,
#'   `threshold`, `min_papers`, `column` or `sep` outside the values above,
#'   for a `decisions` path that does not end in `.xlsx` or `.csv` or that
#'   exists, for `ids` without `include = "ids"`, and for `include = "ids"`
#'   (or `"all"`) on data without author identifiers.
#'
#' @references
#' Baas, J., Schotten, M., Plume, A., C\enc{ô}{o}t\enc{é}{e}, G., & Karimi, R. (2020). Scopus as a
#' curated, high-quality bibliometric data source for academic research in
#' quantitative science studies. *Quantitative Science Studies, 1*(1),
#' 377-386. \doi{10.1162/qss_a_00019}
#'
#' Broder, A. Z. (1997). On the resemblance and containment of documents. In
#' *Proceedings. Compression and Complexity of SEQUENCES 1997* (pp. 21-29).
#' IEEE. \doi{10.1109/SEQUEN.1997.666900}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   authors = c("Gašević, Dragan; Saqr, Mohammed", "Gasevic, Dragan; SAQR, Mohammed",
#'               "Gašević, Dragan; Saqr, M."),
#'   year = c(2021, 2022, 2023)
#' ))
#' # Five written forms, three names: Gašević and Gasevic are one, and so
#' # are Saqr and SAQR.
#' author_clean(papers)
#' author_clean(papers, include = "conservative")
#' author_clean(papers, include = c("accents", "initials"))
#'
#' # The pairs left to decide go to a sheet. Answer yes or no in `merge`,
#' # then apply the answers; a row left empty changes nothing.
#' sheet <- tempfile(fileext = ".csv")
#' cleaned <- author_clean(papers, decisions = sheet)
#' pairs <- utils::read.csv(sheet)
#' answered <- transform(pairs, merge = "yes")
#' answered
#' data_replace(cleaned, "authors", answered)
#' @seealso [data_replace()] to apply the answers of the sheet;
#'   [keyword_clean()], [institution_clean()] and [reference_clean()],
#'   the other cleaners.
#' @export
author_clean <- function(data, include = "accents", decisions = NULL, find = "all", threshold = NULL,
                          min_papers = 1, ids = NULL, column = "authors", sep = ";") {
  unasked <- missing(include)
  papers <- data_tidy(data)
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
  # Identifiers are used whenever the data has them, unless `include` is given without "ids".
  if ("ids" %in% kinds) {
    papers <- .au_merge_ids(papers, ids, column, sep)
  } else if (unasked) {
    papers <- .au_merge_ids(papers, NULL, column, sep, needed = FALSE)
  }
  spelled <- .cd_values(papers[[column]], sep)
  merged <- .au_merge_names(spelled, kinds)
  rewritten <- .cd_rewrite(papers[[column]], spelled, merged$new, sep)
  papers[[column]] <- rewritten$cells
  original <- paste0(column, "_original")
  if (!original %in% names(papers)) papers[[original]] <- as_written
  message(sprintf("author_clean: %s written forms are %s names; %s papers changed; forms treated as one when they differ only by %s",
                  format(merged$before, big.mark = ","), format(merged$after, big.mark = ","),
                  format(rewritten$papers, big.mark = ","),
                  paste(c("capitals", "spacing", setdiff(kinds, "ids")), collapse = ", ")))
  if (merged$unsure > 0L) {
    message(sprintf("author_clean: %s names in initials fit more than one spelled-out name and stay as written",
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

#' Give each keyword one written form
#'
#' `keyword_clean()` rewrites the keywords of every paper so that one keyword
#' is written one way, and keeps the keywords as they were beside them. It
#' answers the question every count of keywords depends on: which written
#' forms are one keyword? By default only what carries no meaning is merged:
#' capitals and spacing, and every keyword is written in capitals. Every other
#' way two keywords can differ is a kind that is merged only when named in
#' `include`. With `decisions`, the pairs that may be one keyword and were not
#' merged are written to a sheet for a person to answer; [data_replace()]
#' applies the answers.
#'
#' The kinds of `include` are `"punctuation"` (`E-LEARNING.` and
#' `E-LEARNING`; a leading `#`, quotes and other signs), `"hyphens"`
#' (`CHAT-BOT`, `CHAT BOT`, `CHATBOT`), `"accents"` (`NAIVE` and `NAÏVE`),
#' `"plurals"` (`MOOCS` and `MOOC`; `CASE STUDIES` and `CASE STUDY`) and
#' `"brackets"` (a plural marker as in `VOICE ASSISTANT(S)`, or an acronym in
#' brackets as in `NATURAL LANGUAGE PROCESSING (NLP)`, is dropped). Of the
#' forms that are one keyword, the one kept is a `NEW` term of `replace` when
#' one is among them, then the form in most papers, then the shorter, then the
#' first in the alphabet. The order of the words is never changed.
#'
#' The finders of `find` only look for pairs for the sheet; they merge
#' nothing. `"spelling"` takes pairs whose three-letter chunks have a Jaccard
#' similarity of at least 0.7, proposed by MinHash (Broder, 1997);
#' `"word_order"` the same words in another order (`PSYCHOLOGY, CLINICAL`);
#' `"fingerprint"` the same set of letter pairs; `"stem"` words with the same
#' stems, by the Snowball English stemmer, a revision of Porter's (Porter,
#' 1980), which needs SnowballC; `"acronym"` a keyword whose letters are the
#' initials of another (`NLP` and `NATURAL LANGUAGE PROCESSING`); and `"edit"`
#' an edit similarity of at least 0.9 (1 minus the Levenshtein distance over
#' the longer length), among keywords that start with the same two letters.
#' Spelled alike is not the same concept (`JUSTICE` and `INJUSTICE`), which is
#' why a pair is never merged without an answer.
#'
#' @inheritParams author_clean
#' @param find The finders that look for pairs for the sheet: one or more of
#'   `"spelling"`, `"word_order"`, `"fingerprint"`, `"stem"`, `"acronym"` and
#'   `"edit"`, `"all"` (the default) or `"none"` (the kinds not included are
#'   then the only pairs). Read only with `decisions`.
#' @param include The kinds of difference merged without asking: one or more
#'   of `"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"` and
#'   `"brackets"`, or `"all"` for every one. Default `"conservative"`:
#'   capitals and spacing only.
#' @param min_papers Only keywords in at least this many papers go to the
#'   sheet. Default 5. It changes nothing in the data.
#' @param columns The keyword columns, cleaned together so that they agree on
#'   every spelling. Default `"keywords"`; bibliometrix tags such as `"DE"`
#'   and `"ID"` are read too.
#' @param replace A table of replacements applied before anything else: a
#'   data frame with the columns `OLD` and `NEW`, the path of a `.csv`,
#'   `.xlsx` or `.xls` file holding one, an [review_ai()] result or a
#'   [review_write()] file (its accepted pairs are applied), or a list of
#'   them, applied in order so that a later table corrects an earlier one.
#'   Default `NULL`: none.
#' @param remove Keywords to take out after the cleaning: the search terms of
#'   the study (`learning analytics` in a study of learning analytics) or
#'   words too general to say anything. A character vector, or a data frame,
#'   `.csv` or `.xlsx` file whose first column holds them. Only a whole
#'   keyword is removed, never part of one (`learning` leaves
#'   `machine learning`); capitals and spacing are overlooked, and a paper
#'   left with no keyword gets `NA`. A message counts what was removed and
#'   names the values the data does not hold. Default `NULL`: nothing.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `data.frame`, the bibliography in tidy columns, one row per
#'   paper and in the same order: each column of `columns` holds the cleaned
#'   keywords in capitals, joined by `"; "`, each keyword once per paper, and
#'   `<column>_original` the keywords as they were (kept from an earlier run
#'   when the data has it). A paper where nothing changes keeps its cell
#'   exactly as written. Messages count the written forms and the keywords
#'   they became, the papers changed, and name what was treated as one.
#'
#'   The sheet written to `decisions` has one row per pair: `from` (the
#'   keyword in fewer papers), `to`, `kind` (the kinds and finders that found
#'   the pair, `combined` for several kinds at once), `similarity` (the edit
#'   similarity, rounded to three decimals), `papers` and `papers_to` (the
#'   papers under each keyword) and `merge`, empty, for `yes` or `no`. The
#'   pairs most alike come first.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, when a
#'   column of `columns` is not in it or holds no text, for an `include`,
#'   `find`, `threshold` or `min_papers` outside the values above, for a
#'   `replace` table without `OLD` and `NEW` or a `replace` file that does
#'   not exist, for a `remove` that holds no value, and for a `decisions`
#'   path that does not end in `.xlsx` or `.csv` or that exists. Raises
#'   `scientometrics_missing_package` for an `.xlsx` file without readxl or
#'   writexl. Warns `scientometrics_replace_conflict` when two rows of
#'   `replace` give one keyword two new forms (the later row wins).
#'
#' @references
#' Broder, A. Z. (1997). On the resemblance and containment of documents. In
#' *Proceedings. Compression and Complexity of SEQUENCES 1997* (pp. 21-29).
#' IEEE. \doi{10.1109/SEQUEN.1997.666900}
#'
#' Porter, M. F. (1980). An algorithm for suffix stripping. *Program, 14*(3),
#' 130-137. \doi{10.1108/eb046814}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   keywords = c("MOOC; Chat-bots; Learning analytics", "moocs; Chatbot", "MOOC; NLP",
#'                "Moocs; chatbot; natural language processing"),
#'   year = 2020:2023
#' ))
#' # Nine written forms, seven keywords: only capitals are set aside.
#' keyword_clean(papers)
#' keyword_clean(papers, include = c("plurals", "hyphens"))
#' keyword_clean(papers, replace = data.frame(OLD = "NLP", NEW = "NATURAL LANGUAGE PROCESSING"))
#' keyword_clean(papers, remove = "learning analytics")
#'
#' # The pairs left to decide, for a person to answer.
#' sheet <- tempfile(fileext = ".csv")
#' cleaned <- keyword_clean(papers, decisions = sheet, min_papers = 1)
#' utils::read.csv(sheet)
#' @seealso [data_replace()] to apply the answers of the sheet;
#'   [review_suggest()] for pairs judged by a language model;
#'   [keyword_extract()]; [author_clean()], [institution_clean()] and
#'   [reference_clean()], the other cleaners.
#' @export
keyword_clean <- function(data, include = "conservative", decisions = NULL, find = "all", threshold = NULL,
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

#' Read the institutions of each paper from its addresses and give each one name
#'
#' `institution_clean()` reads the institution of every address of a paper
#' and writes the institutions of the paper, one name each, to the column
#' `institutions`. It answers the question a count of institutions depends
#' on: which part of an address names the institution, and which written
#' names are one institution? By default only what carries no meaning is
#' merged: capitals and spacing, and a leading "The" when the forms with and
#' without it are both written from one country. Every other difference is a
#' kind that is merged only when named in `include`. With `decisions`, the
#' pairs that may be one institution and were not merged are written to a
#' sheet for a person to answer; [data_replace()] applies the answers.
#'
#' The institution of an address is its first part of the strongest kind, in
#' capitals: a university, then a college, academy or hospital, then an
#' institute or another organisation; with none of these, its first part
#' longer than three letters. A part that is only a unit, a title, a place or
#' a bare word gives no institution (`Department of Medicine, Springfield,
#' United States`), and is counted in a message. [institution_list()] shows
#' what each address became and why. The kinds of `include` are those of
#' [keyword_clean()] (`"punctuation"`, `"hyphens"`, `"accents"`,
#' `"plurals"`, `"brackets"`) and `"units"`, which keeps the parts the default
#' leaves out. Of the forms that are one name, the one in most papers is kept.
#' The finders of `find` are those of [keyword_clean()] but `"acronym"`, and
#' merge nothing; a leading "The" not joined by the country rule is proposed
#' as the kind `article`. One name written from two countries is often two
#' institutions, which is why the sheet gives the countries of each name.
#'
#' With `openalex = TRUE`, OpenAlex (Priem et al., 2022) is asked which
#' institutions each paper with a DOI has. Its names are used where it
#' identifies the institutions, and its answers are kept in a cache folder
#' under [tools::R_user_dir()], so a second run asks nothing again.
#'
#' @inheritParams keyword_clean
#' @param include The kinds of difference merged without asking: one or more
#'   of `"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"`, `"brackets"`
#'   and `"units"`, or `"all"` for every one. Default `"conservative"`:
#'   capitals, spacing and the leading "The" rule only.
#' @param find The finders that look for pairs for the sheet: one or more of
#'   `"spelling"`, `"word_order"`, `"fingerprint"`, `"stem"` and `"edit"`,
#'   `"all"` (the default) or `"none"`. Read only with `decisions`.
#' @param min_papers Only names in at least this many papers go to the
#'   sheet. Default 1. It changes nothing in the data.
#' @param affiliations The column of addresses, `;` between the addresses of
#'   a paper. Default `"addresses"`; the bibliometrix tag `"C1"` is read too.
#'   A Web of Science list of authors in square brackets before an address
#'   is dropped.
#' @param replace A table of replacements for the names read from the
#'   addresses, as in [keyword_clean()]: a data frame with the columns `OLD`
#'   and `NEW`, or the path of a `.csv`, `.xlsx` or `.xls` file holding one.
#'   It never renames an institution OpenAlex identified. Default `NULL`.
#' @param openalex `TRUE` asks OpenAlex, which needs httr2 and the column
#'   `doi`. Default `FALSE`: nothing leaves the computer.
#' @param mailto With `openalex = TRUE`, an e-mail address for OpenAlex's
#'   polite pool, sent only to OpenAlex. Default `NULL`: none.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `data.frame`, the bibliography in tidy columns, one row per
#'   paper and in the same order, with two columns added or replaced:
#'   `institutions` (the institutions of the paper in the order of its
#'   addresses, each once, joined by `"; "`; `NA` for a paper without one)
#'   and `institutions_id` (the OpenAlex ID of each of them in the same
#'   order, the text `NA` for one OpenAlex did not identify). When the data
#'   already has `institutions`, it is kept in `institutions_original`.
#'   Where the data states which author is at which address (the columns
#'   `authors_with_addresses` and `authors_short` that [data_read()] makes
#'   from Scopus CSV, Web of Science, Dimensions and PubMed exports),
#'   `author_institutions` is added: one entry per author in the order of
#'   the authors, `"A | B"` for an author at two institutions, empty for an
#'   author without one and for two authors of a paper written alike.
#'   [author_mobility()] reads it.
#'   Messages count the institutions, where the names came from, the names
#'   joined by the "The" rule and the addresses left out.
#'
#'   The sheet written to `decisions` has one row per pair: `from` (the name
#'   in fewer papers), `to`, `kind`, `similarity` (the edit similarity,
#'   rounded to three decimals), `papers`, `papers_to`, `countries` and
#'   `countries_to` (the countries that end the addresses each name is
#'   written in, `"; "` between them) and `merge`, empty, for `yes` or `no`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   papers, when `affiliations` is not in it or holds no text, for an
#'   `include`, `find`, `threshold`, `min_papers`, `openalex` or `mailto`
#'   outside the values above, for `openalex = TRUE` without a `doi` column,
#'   for a bad `replace`, and for a `decisions` path that does not end in
#'   `.xlsx` or `.csv` or that exists. Raises `scientometrics_missing_package`
#'   for `openalex = TRUE` without httr2 and for an `.xlsx` file without
#'   readxl or writexl. Warns `scientometrics_openalex_failed` when OpenAlex
#'   requests fail; those papers take their institutions from their addresses
#'   and are asked again on the next run.
#'
#' @references
#' Priem, J., Piwowar, H., & Orr, R. (2022). *OpenAlex: A fully-open index of
#' scholarly works, authors, venues, institutions, and concepts* (arXiv
#' 2205.01833). arXiv. \doi{10.48550/arXiv.2205.01833}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   addresses = c("Department of Computing, University of Turku, Turku, Finland",
#'                 "UNIVERSITY OF TURKU, Turku, Finland; Universty of Oulu, Oulu, Finland",
#'                 "The University of Oulu, Oulu, Finland",
#'                 "University of Oulu, Oulu, Finland"),
#'   year = 2020:2023
#' ))
#' # The department is set aside, capitals and the leading "The" are one name.
#' cleaned <- institution_clean(papers)
#' data_long(cleaned, field = "institutions")
#'
#' # The typo in "Universty" is left for a person to decide.
#' sheet <- tempfile(fileext = ".csv")
#' cleaned <- institution_clean(papers, decisions = sheet)
#' utils::read.csv(sheet)
#' @seealso [institution_list()] for what each address became;
#'   [data_replace()] to apply the answers of the sheet;
#'   [institution_merge()] for sheets in the earlier format;
#'   [author_clean()], [keyword_clean()] and [reference_clean()], the
#'   other cleaners.
#' @export
institution_clean <- function(data, include = "conservative", decisions = NULL, find = "all", threshold = NULL,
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

#' Give each cited work one written form
#'
#' `reference_clean()` rewrites the cited references of every paper so that
#' one work is written one way, and keeps the references as they were beside
#' them. A work cited in many spellings (an abbreviated journal, a missing
#' issue, a typo in the title) is otherwise many lines of a ranking and many
#' nodes of a co-citation network. By default only what carries no meaning is
#' merged: capitals and spacing. Every other sign that two references are one
#' work is a kind that is merged only when named in `include`. With
#' `decisions`, the pairs that may be one work and were not merged are written
#' to a sheet for a person to answer; [data_replace()] applies the answers.
#'
#' A reference is read as Scopus, Web of Science and bibliometrix write it:
#' the authors first, then title, source and numbers, with the year; a title
#' that holds the separator is put back together. The rules follow the
#' literature on citation matching (Olensky et al., 2016; Thor et al., 2016):
#' a merge needs evidence that identifies a work, and two pages that are both
#' written and differ keep two references apart under every rule but the DOI.
#' The kinds of `include` are:
#' * `"doi"`: the same DOI. A book and its chapters can share one;
#' * `"title"`: the same family name of the first author, the same year and
#'   the same first 40 characters of the text after the authors;
#' * `"page"`: the same first author and year, the same first page, and texts
#'   at least 0.7 alike (or `threshold`, when that is lower).
#'
#' Of the spellings that are one work, the one kept is the spelling most
#' papers use, then the longest.
#'
#' The one finder of `find` is `"edit"`, which merges nothing. For one first
#' author and year, it takes two references whose first 90 characters after
#' the authors have an edit similarity (1 minus the Levenshtein distance over
#' the longer length) of at least `threshold`, 0.75 unless set. In a check of
#' 330 such pairs against Crossref, the pairs 0.9 or more alike were all one
#' work, and of those between 0.75 and 0.9, 95 in 100.
#'
#' @inheritParams author_clean
#' @param data A bibliography ([data_tidy()], [data_read()]) or a
#'   bibliometrix data frame, one row per paper. Or the table of
#'   [reference_read()] or [reference_extract()], for a corpus read without
#'   its references: the table is returned with each reference in the form
#'   of its work and the keys made again from the forms, as
#'   [reference_extract()] of the cleaned papers gives it.
#' @param include The kinds of evidence merged without asking: one or more of
#'   `"doi"`, `"title"` and `"page"`, or `"all"` for every one. Default
#'   `"conservative"`: capitals and spacing only.
#' @param find `"all"` (the default) or `"edit"` looks for similar references
#'   for the sheet; `"none"` leaves the kinds not included as the only pairs.
#'   Read only with `decisions`.
#' @param threshold How alike two references must be for `"edit"`: one number
#'   above 0 and at most 1. Default `NULL`: 0.75.
#' @param min_papers Only references cited by at least this many papers go
#'   to the sheet. Default 1. It changes nothing in the data.
#' @param sep The separator of the references of a paper. Default `";"`.
#' @param block_limit The largest number of spellings by one first author and
#'   year that are compared with each other, a whole number of at least 2.
#'   Default 500; larger groups are not compared, and are counted in a
#'   message.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `data.frame`, the bibliography in tidy columns, one row per
#'   paper and in the same order: `references` holds the cleaned references,
#'   each work once per paper, joined by `"<sep> "`, and `references_original`
#'   the references as they were (kept from an earlier run when the data has
#'   it). A message counts the spellings, the works they became and the pairs
#'   joined by each rule.
#'
#'   The sheet written to `decisions` has one row per pair: `from` (the
#'   reference cited by fewer papers), `to`, `kind` (the kinds and the finder
#'   that found the pair), `similarity` (the edit similarity of the first 90
#'   characters after the authors, rounded to three decimals), `papers`,
#'   `papers_to`, `pages` (`same`, `differ` or `unknown`; two pages that
#'   differ may be two works) and `merge`, empty, for `yes` or `no`. Each side
#'   is the form the cleaned data holds.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   papers, when it has no `references` column or no reference in it, for an
#'   `include`, `find`, `threshold`, `min_papers`, `sep` or `block_limit`
#'   outside the values above, and for a `decisions` path that does not end
#'   in `.xlsx` or `.csv` or that exists.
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
#' papers <- data_tidy(data.frame(
#'   references = c(
#'     paste("SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT,",
#'           "COMPUTERS & EDUCATION, 175, (2021);",
#'           "TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)"),
#'     paste("SAQR M., LOPEZ-PERNAS S., THE LONGITUDINAL TRAJECTORIES OF ONLINE ENGAGEMENT,",
#'           "COMPUT. EDUC., 175, (2021); Tedre M., Computing education, ACM, pp. 1-9, (2020)")),
#'   year = c(2022, 2023)
#' ))
#' # Four spellings, three works: the two of Tedre differ only by capitals.
#' reference_clean(papers)
#'
#' # By first author, year and title, the two of Saqr are one work too.
#' cleaned <- reference_clean(papers, include = "title")
#' data_long(cleaned, field = "references")
#'
#' # Or the pair is left for a person to decide.
#' sheet <- tempfile(fileext = ".csv")
#' cleaned <- reference_clean(papers, decisions = sheet)
#' utils::read.csv(sheet)
#' @seealso [reference_list()] for the references with their counts;
#'   [data_replace()] to apply the answers of the sheet; [author_clean()],
#'   [keyword_clean()] and [institution_clean()], the other cleaners.
#' @export
reference_clean <- function(data, include = "conservative", decisions = NULL, find = "all", threshold = NULL,
                             min_papers = 1, sep = ";", block_limit = 500) {
  .bb_one_string(sep, "sep")
  papers <- if (.rf_is_table(data)) data else data_tidy(data)
  if (!.rf_is_table(data)) .bb_needs(papers, "references")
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
  if (!is.null(path)) .cd_write(.rf_candidates(distinct, pairs, by_kind, kinds, finders, least, group, min_papers), path,
                                "clean_references", "references")
  cleaned
}

# The pairs no included kind merged: those of the other kinds and, with the
# `edit` finder, the texts alike. Each side is the form its group was given, so
# that the sheet names values the cleaned data holds.
.rf_candidates <- function(distinct, pairs, by_kind, kinds, finders, least, group, min_papers) {
  parsed <- distinct$parsed
  open <- setdiff(.rf_kinds, kinds)
  alike <- pairs$similar[pairs$similar$similarity >= least, c("from", "to")]
  found <- c(lapply(open, \(kind) cbind(by_kind[[kind]], source = rep(kind, nrow(by_kind[[kind]])))),
             if ("edit" %in% finders) list(cbind(alike, source = rep("edit", nrow(alike)))))
  found <- do.call(rbind, c(found, list(data.frame(from = integer(), to = integer(), source = character()))))
  form <- .rf_forms(parsed, group)
  head_of <- match(form, parsed$reference)
  # The papers of a group: one that cites two of its spellings is one paper.
  works <- match(group, unique(group))
  once <- unique(data.frame(paper = distinct$cited$paper, work = works[distinct$code]))
  cited <- tabulate(once$work, nbins = max(works))[works]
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
