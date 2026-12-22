# Keyword cleaning for bibliometric data. The work is done on the distinct
# keywords, never paper by paper: each written form gets its final form once,
# and the papers are rewritten by lookup, only where something changes.

# What counts as one keyword written in two ways. Capitals and spacing always
# do: they carry no meaning. Every other kind is a choice the user makes with
# `include`, so that nothing is merged that was not asked for.
.kw_kinds <- c("punctuation", "hyphens", "accents", "plurals", "brackets")
.kw_state <- new.env(parent = emptyenv())
.kw_state$same <- character()

# The kinds chosen: "conservative" is none of them, "all" every one.
.kw_include <- function(include) {
  allowed <- c("conservative", .kw_kinds, "all")
  if (!(is.character(include) && length(include) >= 1L && !anyNA(include) && all(include %in% allowed))) {
    .bad_input(sprintf("`include` must be among %s", paste(dQuote(allowed, FALSE), collapse = ", ")))
  }
  if ("all" %in% include) .kw_kinds else setdiff(include, "conservative")
}

.keywords_clean <- function(data,
                           columns = "DE",
                           level = c("confirmed", "all"),
                           decisions = NULL,
                           min_papers = 5,
                           replace = NULL,
                           titles = "TI",
                           output = c("all", "minimal"),
                           include = "conservative") {
  level <- .bb_arg(level)
  output <- .bb_arg(output)
  before <- .kw_state$same
  .kw_state$same <- .kw_include(include)
  on.exit(.kw_state$same <- before, add = TRUE, after = FALSE)
  .kw_check_columns(data, columns)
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
  if (level == "confirmed") return(.kw_run(data, columns, maps, character(), character(), output)$data)
  # level = "all": the sheet only; nothing is merged until keyword_merge().
  parsed <- lapply(columns, \(f) .kw_parse(data[[f]]))
  vocabulary <- .kw_vocabulary(parsed, maps, character(), character())
  title_text <- if (is.character(titles) && length(titles) == 1L && titles %in% names(data)) {
    as.character(data[[titles]])
  }
  .kw_write_sheet(parsed, vocabulary, title_text, min_papers, decisions)
  invisible(data)
}

.keywords_merge <- function(data, decisions, by = c("merge", "edit"), columns = "DE", replace = NULL,
                           output = c("all", "minimal"), merge_column = "merge", include = "conservative",
                           verbose = FALSE) {
  progress <- .bb_progress("keyword_merge", verbose)
  by <- .bb_arg(by)
  output <- .bb_arg(output)
  before <- .kw_state$same
  .kw_state$same <- .kw_include(include)
  on.exit(.kw_state$same <- before, add = TRUE, after = FALSE)
  .kw_check_columns(data, columns)
  given <- .kw_decisions(decisions, "keyword_clean")
  source_name <- given$name
  sheet <- if (by == "merge") .kw_read_sheet(given$table, merge_column = merge_column) else
    .kw_read_edits(given$table)
  maps <- c(.kw_replacements(replace), if (length(sheet$moved) > 0L) list(sheet$moved))
  progress$stage("the sheet applied")
  run <- .kw_run(data, columns, maps, sheet$merge, sheet$apart, output)
  if (by == "merge") {
    message(sprintf("keyword_merge: %s merged, %s kept apart (%s)", .bb_counted(length(sheet$merge)),
                    .bb_counted(length(sheet$apart)), source_name))
  } else {
    targets <- unique(c(unname(sheet$merge), unname(sheet$moved)))
    message(sprintf("keyword_merge: %s edited keywords applied, %s to a spelling not in the data (%s)",
                    .bb_counted(length(sheet$merge) + length(sheet$moved)),
                    .bb_counted(sum(!targets %in% run$vocabulary$stage)), source_name))
  }
  progress$done()
  run$data
}

# The confirmed steps, then `merge` (keyword -> name, from a sheet) and
# `apart` (forms that keep their own spelling), over all columns at once.
.kw_run <- function(data, columns, maps, merge, apart, output) {
  # One vocabulary for all columns cleaned, so they agree on every spelling.
  parsed <- lapply(columns, \(f) .kw_parse(data[[f]]))
  vocabulary <- .kw_vocabulary(parsed, maps, merge, apart)
  cleaned <- data
  rewritten <- Map(\(f, p) .kw_rewrite(data[[f]], p, vocabulary), columns, parsed)
  cleaned[columns] <- lapply(rewritten, `[[`, "values")
  if (output == "all") {
    originals <- paste0(columns, "_ORIGINAL")
    fresh <- !originals %in% names(cleaned)
    cleaned[originals[fresh]] <- data[columns[fresh]]
  }
  .kw_report(columns, parsed, vocabulary, rewritten)
  list(data = cleaned, parsed = parsed, vocabulary = vocabulary)
}

.kw_report <- function(columns, parsed, vocabulary, rewritten) {
  lines <- vapply(seq_along(columns), \(i) {
    final <- vocabulary$final[match(parsed[[i]]$written, vocabulary$written)]
    # The column is named where several are cleaned.
    sprintf("%s%s keywords from %s written forms, %s papers changed", if (length(columns) > 1L) paste0(columns[i], ": ") else "",
            .bb_counted(length(unique(final))), .bb_counted(length(final)), .bb_counted(rewritten[[i]]$changed))
  }, character(1))
  message(paste0("keywords: ", paste(lines, collapse = "; ")))
  # Forms that differ by capitals or spacing are always one keyword; what else was asked to count as one is said.
  if (length(.kw_state$same) > 0L) {
    message(sprintf("keywords: forms that differ only by %s are one keyword", paste(.kw_state$same, collapse = ", ")))
  }
}

# ---- helpers ----------------------------------------------------------------

.kw_stopwords <- c("OF", "AND", "THE", "FOR", "IN", "ON", "TO", "A", "AN", "WITH", "BY")

.kw_bind <- function(tables) {
  out <- do.call(rbind, tables)
  rownames(out) <- NULL
  out
}

# `what` is what the columns hold, so that the institution cleaner, which checks its affiliations here too,
# does not refuse them as keywords.
.kw_check_columns <- function(data, columns, what = "keyword") {
  if (!is.data.frame(data)) .bad_input("`data` must be a data frame")
  if (!is.character(columns) || length(columns) == 0L || anyNA(columns)) {
    .bad_input(sprintf("`columns` must name one or more %s columns", what))
  }
  absent <- setdiff(columns, names(data))
  if (length(absent) > 0L) {
    .bad_input(sprintf("`data` has no column(s) %s", paste(absent, collapse = ", ")))
  }
  not_text <- columns[!vapply(columns, \(f) is.character(data[[f]]) || all(is.na(data[[f]])), logical(1))]
  if (length(not_text) > 0L) {
    # The column is named as the caller wrote it (`addresses`), with the tag it became (`C1`) beside it.
    tidy <- .bb_tidy_names(not_text)
    .bad_input(sprintf("%s column(s) %s must be character", what,
                       paste(ifelse(tidy == not_text, not_text, sprintf("%s (%s)", tidy, not_text)), collapse = ", ")))
  }
  invisible(TRUE)
}

.kw_split <- function(values) {
  # Not ifelse(): on zero papers it returns logical(0), which strsplit refuses.
  values[is.na(values)] <- ""
  lapply(strsplit(values, ";", fixed = TRUE), \(k) {
    k <- trimws(k)
    k[nzchar(k)]
  })
}

# Text cleanup that never changes what a keyword means.
.kw_normalise <- function(x) {
  punctuation <- "punctuation" %in% .kw_state$same
  x <- x |>
    .au_decode_entities() |>
    # Invisible characters (zero-width spaces and joiners, BOM, soft hyphen)
    # go; other spaces (no-break, thin, ideographic) become a plain space.
    gsub(pattern = "\\p{Cf}", replacement = "", perl = TRUE) |>
    gsub(pattern = "[\u00a0\u2000-\u200a\u202f\u205f\u3000]", replacement = " ") |>
    # One character for each dash and each apostrophe: the same sign, encoded differently.
    gsub(pattern = "[\u2010-\u2015\u2212]", replacement = "-") |>
    gsub(pattern = "[\u2018\u2019]", replacement = "'")
  if (punctuation) {
    x <- x |>
      gsub(pattern = "[\"`\u201c\u201d]", replacement = "") |>
      gsub(pattern = "^\\s*#+", replacement = "") |>
      gsub(pattern = "\\s*&\\s*", replacement = " AND ")
  }
  x <- gsub("\\s+", " ", x)
  if (punctuation) x <- gsub("[.,;:]+$", "", x)
  toupper(trimws(x))
}

# The first letters of the words of a phrase, as an acronym would take them.
.kw_initials <- function(phrase, split_hyphens, drop_stopwords) {
  words <- strsplit(phrase, if (split_hyphens) "[ /-]+" else "[ /]+")[[1]]
  words <- words[nzchar(words)]
  if (drop_stopwords) words <- words[!words %in% .kw_stopwords]
  paste(substr(words, 1L, 1L), collapse = "")
}

# The letters an acronym may spell: as written, or without a plural S (ECAS).
.kw_acronym_letters <- function(short) {
  letters_only <- gsub("[^A-Z0-9]", "", short)
  unique(c(letters_only, if (nchar(letters_only) > 2L) sub("S$", "", letters_only)))
}

# A phrase's initials, with and without hyphenated parts and stop words.
.kw_spellings <- function(phrase) {
  unique(unlist(lapply(c(TRUE, FALSE), \(h) vapply(c(TRUE, FALSE), \(s)
    .kw_initials(phrase, h, s), character(1)))))
}

# Is `short` an acronym of `long`?
.kw_is_acronym <- function(short, long) {
  letters_only <- gsub("[^A-Z0-9]", "", short)
  if (nchar(letters_only) < 2L || nchar(letters_only) >= nchar(gsub("[^A-Z0-9]", "", long))) {
    return(FALSE)
  }
  any(.kw_acronym_letters(short) %in% .kw_spellings(long))
}

# Brackets: "(S)" plural markers go; a trailing "(...)" is kept apart so an
# acronym in either position can be recognised.
.kw_brackets <- function(x) {
  out <- data.frame(term = gsub("\\s+", " ", x), short = rep(NA_character_, length(x)),
                    long = rep(NA_character_, length(x)), stringsAsFactors = FALSE)
  # Brackets are read only when asked: a "(S)" marker, an acronym in brackets.
  if (!"brackets" %in% .kw_state$same) return(out)
  # Only terms with a bracket need the per-term work below.
  hit <- !is.na(x) & grepl("[()]", x)
  if (any(hit)) {
    parts <- .kw_bracket_parts(x[hit])
    out$term[hit] <- parts$term
    out$short[hit] <- parts$short
    out$long[hit] <- parts$long
  }
  out
}

.kw_bracket_parts <- function(x) {
  x <- trimws(gsub("\\s+", " ", gsub("\\(S\\)", "", x)))
  parts <- regmatches(x, regexec("^(.*?)\\s*\\(([^()]+)\\)$", x))
  out <- lapply(seq_along(x), \(i) {
    p <- parts[[i]]
    if (length(p) == 0L || !nzchar(trimws(p[2L]))) {
      return(c(term = trimws(gsub("[()]", " ", x[i])), short = NA, long = NA))
    }
    outer <- trimws(p[2L])
    inner <- trimws(p[3L])
    if (.kw_is_acronym(inner, outer)) return(c(term = outer, short = inner, long = outer))
    if (.kw_is_acronym(outer, inner)) return(c(term = inner, short = outer, long = inner))
    c(term = paste(outer, inner), short = NA, long = NA)
  })
  out <- do.call(rbind, out)
  data.frame(term = gsub("\\s+", " ", out[, "term"]), short = out[, "short"],
             long = out[, "long"], stringsAsFactors = FALSE)
}

# Conservative singular: STUDIES -> STUDY, CLASSES -> CLASS, AGENTS -> AGENT;
# STATUS, ANALYSIS, CLASS and short words stay.
.kw_singular <- function(w) {
  ifelse(nchar(w) > 4L & grepl("IES$", w), sub("IES$", "Y", w),
  ifelse(grepl("(SS|X)ES$", w), sub("ES$", "", w),
  ifelse(nchar(w) > 3L & grepl("S$", w) & !grepl("(SS|US|IS)$", w), sub("S$", "", w), w)))
}

# The comparison key for spelling variants: punctuation and spaces gone, each
# word made singular, Latin accents folded. Digits stay, so WEB 2.0 is not
# WEB 3.0. A word that cannot be transliterated (e.g. Chinese) is kept as it
# is, and a keyword with no letters keys on itself, so neither collapses into
# another keyword.
.kw_key <- function(x) {
  x <- as.character(x)
  same <- .kw_state$same
  upper <- toupper(x)
  # `punctuation`: every sign is ignored but the hyphen and the brackets, which
  # are kinds of their own.
  if ("punctuation" %in% same) upper <- gsub("[^[:alnum:][:space:]()-]", "", upper)
  # With `hyphens`, a hyphen, a space or nothing between two words is the same
  # (CHAT-BOT, CHAT BOT, CHATBOT). Without, words are what spaces separate and
  # a hyphen stays part of its word.
  words <- strsplit(upper, if ("hyphens" %in% same) "[[:space:]-]+" else "[[:space:]]+")
  # Vectorised over every word of every term at once: a loop over a million
  # keywords is slow.
  # as.character(): no keyword at all gives NULL, which nothing below can split.
  flat <- as.character(unlist(words))
  term <- rep(seq_along(words), lengths(words))
  keep <- nzchar(flat)
  flat <- flat[keep]
  term <- term[keep]
  if ("accents" %in% same) {
    folded <- .bb_translit(flat)
    ok <- !is.na(folded) & !grepl("?", folded, fixed = TRUE)
    # Transliteration writes some accents as a sign beside the letter (NA"IVE):
    # in a word that had an accent, those signs go.
    accented <- ok & grepl("[^ -~]", flat)
    folded[accented] <- gsub("[\"'^~`]", "", folded[accented])
    flat[ok] <- toupper(folded[ok])
  }
  if ("plurals" %in% same) flat <- .kw_singular(flat)
  # paste0("\r", character()) would give "\r", one element for none.
  key <- if (length(x) > 0L) paste0("\r", x) else character()
  has_words <- unique(term)
  key[has_words] <- vapply(split(flat, factor(term, levels = has_words)), paste, character(1),
                           collapse = if ("hyphens" %in% same) "" else " ")
  key
}

# The replacement tables as a list of named vectors OLD -> NEW, applied in
# order. Each element of `replace` is a data frame or a file path.
.kw_replacements <- function(replace) {
  if (is.null(replace)) return(list())
  single <- is.data.frame(replace) || inherits(replace, c("scientometrics_review", "scientometrics_suggestions"))
  tables <- if (single) list(replace) else as.list(replace)
  tables <- lapply(tables, \(t) if (is.character(t) && length(t) == 1L) .kw_read_table(t) else t)
  tables <- lapply(tables, .kr_review_as_table)
  if (!all(vapply(tables, \(t) is.data.frame(t) && all(c("OLD", "NEW") %in% names(t)), logical(1)))) {
    .bad_input("`replace` must be tables with columns OLD and NEW, or paths to .csv/.xlsx/.xls files holding them")
  }
  lapply(tables, .kw_table_map)
}

.kw_read_table <- function(path, argument = "replace") {
  if (!file.exists(path)) .bad_input(sprintf("`%s` file not found: %s", argument, path))
  type <- tolower(sub(".*\\.([^.]+)$", "\\1", basename(path)))
  if (identical(type, "csv")) return(.kr_read_csv(path))
  if (!type %in% c("xlsx", "xls")) {
    .bad_input(sprintf("`%s` file must be .csv, .xlsx or .xls: %s", argument, path))
  }
  if (!requireNamespace("readxl", quietly = TRUE)) {
    stop(errorCondition(
      sprintf("reading %s needs the readxl package: install.packages(\"readxl\")", basename(path)),
      class = "scientometrics_missing_package", call = NULL))
  }
  as.data.frame(readxl::read_excel(path, col_types = "text"))
}

.kw_apply_maps <- function(x, maps) {
  Reduce(\(v, m) ifelse(v %in% names(m), m[v], v), maps, x)
}

# One table as a named vector OLD -> NEW, both sides cleaned like the data,
# identity rows dropped and chains resolved (A -> B, B -> C gives A -> C).
# With `conflicts = "later"` (a `replace` table, whose order is the user's) a
# later row overrides an earlier one: the table is read from the bottom, and
# a row is skipped when a later row already set its OLD term or when it would
# close a loop with later rows (A -> B above B -> A). With `conflicts = "apart"`
# (a decisions sheet, whose order is that of its groups) no row is preferred:
# see .kw_table_map_apart().
.kw_table_map <- function(table, conflicts = c("later", "apart")) {
  conflicts <- match.arg(conflicts)
  old <- .kw_brackets(.kw_normalise(as.character(table$OLD)))$term
  new <- .kw_brackets(.kw_normalise(as.character(table$NEW)))$term
  keep <- !is.na(old) & !is.na(new) & nzchar(old) & nzchar(new) & old != new
  old <- old[keep]
  new <- new[keep]
  if (conflicts == "apart") return(.kw_table_map_apart(old, new))

  state <- Reduce(\(acc, i) {
    o <- old[i]
    n <- new[i]
    set_later <- o %in% names(acc$map)
    if (set_later && identical(acc$map[[o]], n)) return(acc)
    if (set_later || identical(.kw_follow(n, acc$map), o)) {
      acc$overridden <- c(acc$overridden, sprintf("%s -> %s", o, n))
      return(acc)
    }
    acc$map <- c(acc$map, stats::setNames(n, o))
    acc
  }, rev(seq_along(old)), list(map = stats::setNames(character(), character()), overridden = character()))

  if (length(state$overridden) > 0L) {
    # Said by their number and three of them: a sheet of thousands of rows can have hundreds. All are kept in the
    # condition, as `rows`.
    overridden <- rev(state$overridden)
    warning(warningCondition(
      sprintf("%d `replace` row(s) contradict a later row and are not used, such as %s%s", length(overridden),
              paste(utils::head(overridden, 3L), collapse = "; "), if (length(overridden) > 3L) "; ..." else ""),
      class = "scientometrics_replace_conflict", rows = overridden, call = NULL))
  }
  map <- state$map
  stats::setNames(vapply(unname(map), .kw_follow, character(1), map = map), names(map))
}

# A decisions sheet as a map, deciding nothing the sheet leaves open. A term the sheet gives one name is merged
# to it, chains resolved and loops broken as with "later". A term it gives several names (one spelling in two
# groups) is merged only when every one of them ends at the same name through the rest of the sheet, which is
# then no choice; otherwise it keeps its own spelling, and the warning names it with the names it was given.
.kw_table_map_apart <- function(old, new) {
  pairs <- unique(data.frame(old = old, new = new))
  named <- tapply(pairs$new, factor(pairs$old, levels = unique(pairs$old)), unique, simplify = FALSE)
  several <- lengths(named) > 1L
  base <- .kw_table_map(data.frame(OLD = rep(names(named)[!several], lengths(named)[!several]),
                                   NEW = unlist(named[!several], use.names = FALSE)), "later")
  ends <- lapply(named[several], \(targets) unique(vapply(targets, .kw_follow, character(1), map = base)))
  agreed <- lengths(ends) == 1L & names(ends) != vapply(ends, `[`, character(1), 1L)
  open <- names(ends)[lengths(ends) > 1L]
  if (length(open) > 0L) {
    said <- vapply(open, \(term) sprintf("%s (%s)", term, paste(named[[term]], collapse = " or ")), character(1),
                   USE.NAMES = FALSE)
    warning(warningCondition(
      sprintf("%d spelling(s) are given different names by the sheet and keep their own, such as %s%s",
              length(open), paste(utils::head(said, 3L), collapse = "; "), if (length(open) > 3L) "; ..." else ""),
      class = "scientometrics_replace_conflict", rows = said, call = NULL))
  }
  # Named also when empty, like every other map.
  stats::setNames(c(unname(base), vapply(ends[agreed], `[`, character(1), 1L, USE.NAMES = FALSE)),
                  c(names(base), names(ends)[agreed]))
}

# Follows a term through the map to its last replacement. The map has no
# loops, so each step reaches a new term.
.kw_follow <- function(term, map) {
  if (!term %in% names(map)) return(term)
  .kw_follow(map[[term]], map)
}

# ---- vocabulary ---------------------------------------------------------------

# One column's keywords: each distinct written form once (`written`, with
# its number of `papers`), and every use as (`paper`, `w` = index into
# `written`).
.kw_parse <- function(values) {
  values <- as.character(values)
  values[is.na(values)] <- ""
  parts <- strsplit(values, ";", fixed = TRUE)
  flat <- trimws(unlist(parts))
  paper <- rep(seq_along(parts), lengths(parts))
  keep <- nzchar(flat)
  flat <- flat[keep]
  paper <- paper[keep]
  written <- unique(flat)
  w <- match(flat, written)
  once <- !duplicated(paper * (length(written) + 1) + w)
  list(written = written, papers = tabulate(w[once], nbins = length(written)), paper = paper, w = w)
}

# The written forms of every column, each with its `final` form. `merge`
# (keyword -> name, from a checked sheet) is applied after the confirmed
# merge, which is then repeated so every spelling of a keyword follows it;
# forms in `apart` keep their own spelling. `stage` (after cleanup and
# brackets) and `mapped` (after `replace`) feed the sheet, the bracket parts
# (`short`, `long`) its acronym candidates.
.kw_vocabulary <- function(parsed, maps, merge, apart) {
  written <- unique(unlist(lapply(parsed, `[[`, "written")))
  papers <- Reduce(`+`, lapply(parsed, \(p) {
    counts <- numeric(length(written))
    counts[match(p$written, written)] <- p$papers
    counts
  }), numeric(length(written)))

  bracketed <- .kw_brackets(.kw_normalise(written))
  stage <- bracketed$term
  mapped <- .kw_apply_maps(stage, maps)
  merged <- .kw_merge_by_key(mapped, papers, .kw_targets(maps))
  if (length(merge) > 0L) {
    merged$form <- .kw_apply_maps(merged$form, list(merge))
    merged <- .kw_merge_by_key(merged$form, papers, unique(unname(merge)))
  }
  form <- merged$form
  held <- stage %in% apart
  form[held] <- stage[held]
  # Nothing is deleted: a form cleanup leaves empty keeps its written text.
  final <- ifelse(nzchar(form), form, written)
  list(written = written, papers = papers, final = final, stage = stage, mapped = mapped,
       short = bracketed$short, long = bracketed$long)
}

# A table's NEW terms, as later tables leave them, are the preferred forms.
.kw_targets <- function(maps) {
  unique(unlist(lapply(seq_along(maps), \(i) .kw_apply_maps(unname(maps[[i]]), maps[-seq_len(i)]))))
}

# Forms with one key become the key's best form: a target, else the form in
# most papers, then the shortest, then the first alphabetically. Returns the
# merged form and the key of each input.
.kw_merge_by_key <- function(forms, papers, targets) {
  distinct <- unique(forms)
  at <- match(forms, distinct)
  table <- data.frame(form = distinct, key = .kw_key(distinct),
                      papers = as.vector(rowsum(papers, at, reorder = TRUE)),
                      target = distinct %in% targets, stringsAsFactors = FALSE)
  best <- table[order(table$key, !table$target, -table$papers, nchar(table$form), table$form,
                      method = "radix"), ]
  best <- best[!duplicated(best$key), ]
  key <- table$key[at]
  list(form = best$form[match(key, best$key)], key = key)
}

# The column with the changed papers rebuilt from their final keywords, each
# once, "; "-separated; papers with nothing to change keep their text.
.kw_rewrite <- function(values, parsed, vocabulary) {
  final_of_written <- vocabulary$final[match(parsed$written, vocabulary$written)]
  final <- final_of_written[parsed$w]
  paper <- parsed$paper
  term_id <- match(final, unique(final))
  repeated <- !is.na(final) & duplicated(ifelse(is.na(final), -seq_along(final),
                                                paper * (length(term_id) + 1) + term_id))
  changed_use <- is.na(final) | final != parsed$written[parsed$w] | repeated
  changed <- unique(paper[changed_use])
  if (length(changed) == 0L) return(list(values = values, changed = 0L))
  keep <- !is.na(final) & !repeated & paper %in% changed
  text <- vapply(split(final[keep], factor(paper[keep], levels = changed)), paste, character(1),
                 collapse = "; ")
  text[!nzchar(text)] <- NA_character_
  values[changed] <- unname(text)
  list(values = values, changed = length(changed))
}

# ---- decisions sheet ----------------------------------------------------------

# `decisions` as a table and a name for messages: a data frame as given, or
# the file at that path.
.kw_decisions <- function(decisions, wrote_by) {
  if (missing(decisions) || !(is.data.frame(decisions) || (is.character(decisions) && length(decisions) == 1L))) {
    .bad_input(sprintf("`decisions` must be the checked sheet: a data frame or the path of the file %s(level = \"all\") wrote",
                       wrote_by))
  }
  if (is.data.frame(decisions)) return(list(table = as.data.frame(decisions), name = "the decisions data frame"))
  list(table = .kw_read_table(decisions, argument = "decisions"), name = basename(decisions))
}

# A checked sheet as `merge` (keyword -> name, rows marked `yes` in
# `merge_column`: of several columns, the first with an answer on the row) and `apart`
# (keywords marked `no`, which keep their own spelling). `status` is not read:
# `yes` on a row cleaning already merged changes nothing, and `no` on a row it
# never merged changes nothing, so `merge`, `keyword` and `name` say it all.
# A tool that overwrites `status` (an LLM run log) therefore loses nothing.
# Institutions need `status` (`by_status = TRUE`): there `no` also undoes an
# OpenAlex match, so only `confirmed` rows may be held apart. A `confirmed`
# row not marked `no` is a merge of the sheet like a `yes`: it was found by a
# step (OpenAlex) that the run applying the sheet may not repeat, so it is
# taken from the sheet, not left to the step. `confirmed` counts those rows.
.kw_read_sheet <- function(sheet, term = "keyword", by_status = FALSE, merge_column = "merge") {
  if (!(is.character(merge_column) && length(merge_column) >= 1L && !anyNA(merge_column) &&
        all(nzchar(merge_column)) && !anyDuplicated(merge_column))) {
    .bad_input("`merge_column` must name one or more columns of the sheet, such as \"merge\", the one that decides first")
  }
  backup <- paste0(term, "_backup")
  matched_on <- if (backup %in% names(sheet)) backup else term
  # The answers are in the column `merge` of the sheet, or in the columns `merge_column` names: a sheet with
  # neither is refused, with the columns that look like answers named.
  default <- identical(merge_column, "merge")
  elsewhere <- setdiff(grep("^merge", names(sheet), value = TRUE), "merge")
  if (default && !"merge" %in% names(sheet)) {
    .bad_input(sprintf("the sheet has no column `merge` for the answers (yes or no): add it, or name the column of the answers in `merge_column`%s",
                       if (length(elsewhere) > 0L) sprintf("; the sheet has %s", paste(sprintf("`%s`", elsewhere), collapse = ", ")) else ""))
  }
  blank <- \(cells) all(is.na(cells) | !nzchar(trimws(as.character(cells))))
  # The column is there and empty, as the sheet is written: answers under another name are not passed over.
  if (default && blank(sheet$merge) && length(elsewhere) > 0L) {
    .bad_input(sprintf("the column `merge` of the sheet holds no answer; its answers are in %s: name them in `merge_column`",
                       paste(sprintf("`%s`", elsewhere), collapse = ", ")))
  }
  if (default && blank(sheet$merge)) {
    message(sprintf("%s_merge: the column `merge` of the sheet holds no answer: %s. Write yes or no in it to decide them",
                    term, if (by_status) "the `confirmed` rows are merged and the `needs_revision` rows are left as they are"
                          else "nothing is merged"))
  }
  absent <- setdiff(c("name", merge_column, matched_on, if (by_status) "status"), names(sheet))
  if (length(absent) > 0L) {
    .bad_input(sprintf("the sheet has no column(s) %s: give the sheet that %s_clean(decisions = ) wrote, with its columns as written",
                       paste(sprintf("`%s`", absent), collapse = ", "), term))
  }
  answers <- lapply(merge_column, \(column) {
    given <- tolower(trimws(as.character(sheet[[column]])))
    given[is.na(given)] <- ""
    odd <- setdiff(given, c("", "yes", "no"))
    if (length(odd) > 0L) {
      .bad_input(sprintf("`%s` must be empty, yes or no, not %s", column,
                         paste(sprintf("\"%s\"", odd), collapse = ", ")))
    }
    given
  })
  # Row by row, the first column with an answer decides.
  answer <- Reduce(\(first, later) ifelse(nzchar(first), first, later), answers)
  keyword <- as.character(sheet[[matched_on]])
  name <- as.character(sheet$name)
  # Rows without both (a prompt pasted under the table) carry no decision.
  proposed <- !is.na(keyword) & !is.na(name) & keyword != name
  status <- if (by_status) tolower(trimws(as.character(sheet$status))) else rep("", nrow(sheet))
  status[is.na(status)] <- ""
  take <- proposed & answer == "yes" & (!by_status | status == "needs_revision")
  confirmed <- by_status & proposed & status == "confirmed" & answer != "no"
  take <- take | confirmed
  if (by_status) take <- take | (proposed & status == "name")
  merge <- if (any(take)) {
    .kw_table_map(data.frame(OLD = keyword[take], NEW = name[take]), "apart")
  } else {
    stats::setNames(character(), character())
  }
  undone <- keyword[proposed & answer == "no" & (!by_status | status == "confirmed")]
  list(merge = merge, apart = unique(.kw_brackets(.kw_normalise(undone))$term), moved = character(),
       confirmed = sum(confirmed))
}

# An edited sheet (keyword rewritten, keyword_backup untouched, as OpenRefine
# leaves it) as maps backup -> keyword: `moved` for confirmed rows, applied
# before the spelling merge so only that spelling moves; `merge` for every
# other row, applied after it so all spellings of the keyword move.
.kw_read_edits <- function(sheet, term = "keyword") {
  backup <- paste0(term, "_backup")
  absent <- setdiff(c(term, backup), names(sheet))
  if (length(absent) > 0L) {
    .bad_input(sprintf("`by = \"edit\"` needs the column(s) %s, as level = \"all\" writes them",
                       paste(absent, collapse = ", ")))
  }
  new <- trimws(as.character(sheet[[term]]))
  old <- trimws(as.character(sheet[[backup]]))
  status <- if ("status" %in% names(sheet)) tolower(trimws(as.character(sheet$status))) else rep("", nrow(sheet))
  status[is.na(status)] <- ""
  edited <- !is.na(new) & !is.na(old) & nzchar(new) & new != old
  as_map <- \(rows) if (any(rows)) .kw_table_map(data.frame(OLD = old[rows], NEW = new[rows]), "apart")
                    else stats::setNames(character(), character())
  list(merge = as_map(edited & status != "confirmed"), moved = as_map(edited & status == "confirmed"),
       apart = character())
}

# Writes every merge to the sheet, one group per name: the name row, its
# confirmed merges and its candidates (status needs_revision), none of them
# applied yet, for keywords in `min_papers` or more papers (counted over all
# columns); and the prompt beside it.
.kw_write_sheet <- function(parsed, vocabulary, titles, min_papers, path) {
  terms <- unique(vocabulary$final)
  term_of_written <- match(vocabulary$final, terms)
  # Integer codes throughout: (paper, term) for every use in every column.
  use_term <- unlist(lapply(parsed, \(p) term_of_written[match(p$written, vocabulary$written)][p$w]))
  use_paper <- unlist(lapply(parsed, `[[`, "paper"))
  once <- !duplicated(use_paper * (length(terms) + 1) + use_term)
  papers <- tabulate(use_term[once], nbins = length(terms))
  first_paper <- use_paper[once][match(seq_along(terms), use_term[once])]

  # Candidates: keywords spelled alike, and acronyms with their long forms.
  eligible <- which(papers >= min_papers)
  candidates <- terms[eligible]
  acronym <- .kw_acronym_pairs(vocabulary, candidates, papers[eligible])
  acronym$source <- rep("acronym", nrow(acronym))
  found <- .kw_candidates(candidates, papers[eligible], acronym)
  group <- found$group
  source <- found$source
  in_group <- group %in% group[duplicated(group)]
  member <- which(in_group)
  proposed <- data.frame(keyword = candidates[member], name = candidates[group[member]],
                         status = ifelse(member == group[member], "name", "needs_revision"),
                         papers = papers[eligible][member],
                         source = ifelse(member == group[member], NA_character_, source[member]),
                         stringsAsFactors = FALSE)

  # Confirmed: each cleaned form that a confirmed step gave another name.
  moved <- vocabulary$stage != vocabulary$final & nzchar(vocabulary$stage)
  pair <- paste(vocabulary$stage, vocabulary$final, sep = "\r")[moved]
  first <- !duplicated(pair)
  done <- data.frame(keyword = vocabulary$stage[moved][first], name = vocabulary$final[moved][first],
                     status = rep("confirmed", sum(first)),
                     papers = as.vector(rowsum(vocabulary$papers[moved], match(pair, unique(pair)), reorder = TRUE)),
                     source = ifelse(vocabulary$mapped[moved][first] != vocabulary$stage[moved][first],
                                     "your table", "same spelling"),
                     stringsAsFactors = FALSE)
  done <- done[papers[match(done$name, terms)] >= min_papers, ]
  heads <- setdiff(unique(done$name), proposed$keyword[proposed$status == "name"])
  named <- data.frame(keyword = heads, name = heads, status = rep("name", length(heads)),
                      papers = papers[match(heads, terms)], source = rep(NA_character_, length(heads)),
                      stringsAsFactors = FALSE)

  # Every other keyword in min_papers or more papers, alone, so a tool such as
  # OpenRefine can cluster the whole vocabulary.
  alone <- setdiff(candidates, c(proposed$keyword, done$name, done$keyword))
  single <- data.frame(keyword = alone, name = alone, status = rep("single", length(alone)),
                       papers = papers[match(alone, terms)], source = rep(NA_character_, length(alone)),
                       stringsAsFactors = FALSE)
  # No `name` rows: the name is in the `name` column of every row of its group.
  rows <- rbind(proposed, done, named, single)
  rows <- rows[rows$status != "name", ]
  rank <- match(rows$status, c("name", "single", "confirmed", "needs_revision"))
  name_papers <- papers[match(rows$name, terms)]
  rows <- rows[order(-name_papers, rows$name, rank, -rows$papers, rows$keyword, method = "radix"), ]
  shown <- rows$status != "confirmed"
  example <- rep(NA_character_, nrow(rows))
  if (!is.null(titles)) example[shown] <- titles[first_paper[match(rows$keyword[shown], terms)]]
  sheet <- data.frame(group = match(rows$name, unique(rows$name)), name = rows$name, keyword = rows$keyword,
                      keyword_backup = rows$keyword, status = rows$status, merge = rep("", nrow(rows)),
                      papers = rows$papers, source = rows$source, example = .kr_clip(example, 150L),
                      stringsAsFactors = FALSE)
  rownames(sheet) <- NULL
  prompt <- .kw_prompt()
  prompt_file <- sub("\\.(csv|xlsx)$", "_prompt.txt", path, ignore.case = TRUE)
  writeLines(enc2utf8(prompt), prompt_file, useBytes = TRUE)
  if (grepl("\\.csv$", path, ignore.case = TRUE)) {
    .kr_write_csv(sheet, path)
  } else {
    writexl::write_xlsx(list(decisions = sheet, prompt = data.frame(prompt = strsplit(prompt, "\n")[[1L]])), path)
  }
  message(sprintf(paste0("%s: %d groups and single keywords, %d confirmed merges and %d to check, keywords in %s or more ",
                         "papers. Nothing is merged yet: write yes or no in the column `merge`, then ",
                         "keyword_merge(data, decisions = \"%s\"). A prompt for a model is in %s."),
                  basename(path), length(unique(sheet$group)), sum(sheet$status == "confirmed"),
                  sum(sheet$status == "needs_revision"), format(min_papers), basename(path), basename(prompt_file)))
}

# The instructions for a model (or a person) checking the sheet.
.kw_prompt <- function() {
  paste(
    "Review keyword merges for a bibliometric study.",
    "",
    "Each row proposes merging `keyword` into `name`. `example` is the title of a paper using `keyword`.",
    "",
    "In the column `merge`, write yes or no on every row:",
    "- yes: same concept (spelling variant, plural, translation, abbreviation, or acronym).",
    "- no: different, broader, narrower, opposite, or uncertain meaning.",
    "",
    "By `status`:",
    "- needs_revision: yes or no.",
    "- confirmed: yes, unless the merge is incorrect (no).",
    "- single: no (nothing to merge).",
    "",
    "Change no other column.",
    sep = "\n")
}

# ---- candidates ---------------------------------------------------------------

# The 60 hash functions h(x) = (a * x + b) mod (2^31 - 1) of the MinHash below: integers drawn once, uniformly from
# 1 to 2^31 - 2, by set.seed(20261114L); sample.int(2147483646L, 60L) for `a` and then for `b` (R 4.5, default
# generator). Written out so that no function sets a seed.
.kw_minhash_params <- list(
  a = c(
    292596857L, 57480704L, 1658781865L, 2048340489L, 1444461944L, 708475994L, 1990800585L, 229881555L,
    564897922L, 2087028433L, 1470869167L, 1712436126L, 996479519L, 1299858516L, 1647865577L, 2068758041L,
    2005620146L, 733617056L, 1383317229L, 1298239937L, 574461021L, 1278212256L, 489320127L, 894699747L,
    1449451184L, 1691706299L, 1610374660L, 955941764L, 1713369631L, 686060851L, 469936084L, 439877413L,
    1511438998L, 739879096L, 1810790452L, 1188369282L, 383428007L, 33873978L, 833931016L, 1316745531L,
    383734780L, 1052759687L, 1138977722L, 63466789L, 276585360L, 214219639L, 1435732148L, 1663816467L,
    1389496735L, 573396021L, 945735835L, 1388772623L, 1548846828L, 283352357L, 1777375290L, 1385963481L,
    254549716L, 1845215444L, 1484427949L, 1776379557L),
  b = c(
    1889602230L, 695998696L, 1787286664L, 1076995711L, 820912343L, 1718220025L, 689705842L, 1881915828L,
    1352491342L, 839860437L, 1452937420L, 301333834L, 837172000L, 2014091757L, 1965182028L, 261039191L,
    1777521501L, 500804712L, 1532346719L, 1860085559L, 249925823L, 480105892L, 165905294L, 2037580266L,
    1978821169L, 317039876L, 1394893680L, 170564947L, 467385480L, 1429457833L, 581083036L, 306644251L,
    1284171408L, 1752697102L, 1552086689L, 621104041L, 416962470L, 955323875L, 1204530935L, 2144180226L,
    136110031L, 246816404L, 2144867166L, 129013351L, 1518349813L, 1576952104L, 561653107L, 1581548221L,
    1827494242L, 303481467L, 924824198L, 1793621117L, 512976274L, 907536336L, 1495970068L, 1600304869L,
    109315768L, 570487005L, 2069985414L, 1042648416L)
)

# Pairs of terms spelled alike: Jaccard similarity of their character
# trigrams at least `threshold`. MinHash with banding (Broder 1997; Leskovec
# et al. 2020, ch. 3) proposes the pairs, so all pairs are never compared;
# each proposed pair is then checked exactly. With 15 bands of 4 rows a pair
# at Jaccard 0.7 is proposed with probability 0.98. The hash functions are
# fixed constants (.kw_minhash_params), so the result is the same on every run
# and no random numbers are drawn.
.kw_minhash_pairs <- function(terms, threshold = 0.7, n_bands = 15L, band_rows = 4L, max_bucket = 50L) {
  none <- data.frame(a = integer(), b = integer(), jaccard = numeric())
  n <- length(terms)
  if (n < 2L) return(none)
  grams <- .kw_trigrams(terms)
  term_of <- grams$term
  code <- grams$code
  sizes <- tabulate(term_of, nbins = n)
  prime <- 2147483647
  n_hash <- n_bands * band_rows
  if (n_hash > length(.kw_minhash_params$a)) stop("more hash functions asked for than .kw_minhash_params holds", call. = FALSE)
  params <- .kw_minhash_params
  signature <- vapply(seq_len(n_hash), \(h) {
    hashed <- (as.numeric(params$a[h]) * code + params$b[h]) %% prime
    by_term <- order(term_of, hashed, method = "radix")
    hashed[by_term][!duplicated(term_of[by_term])]
  }, numeric(n))

  pairs <- do.call(rbind, lapply(seq_len(n_bands), \(band) {
    cols <- (band - 1L) * band_rows + seq_len(band_rows)
    bucket <- do.call(paste, c(lapply(cols, \(j) signature[, j]), sep = ","))
    members <- split(seq_len(n), bucket)
    members <- members[lengths(members) >= 2L & lengths(members) <= max_bucket]
    if (length(members) == 0L) return(NULL)
    do.call(rbind, lapply(members, \(m) t(utils::combn(m, 2L))))
  }))
  if (is.null(pairs)) return(none)
  pairs <- unique(data.frame(a = pmin(pairs[, 1L], pairs[, 2L]), b = pmax(pairs[, 1L], pairs[, 2L])))

  jaccard <- .kw_jaccard(grams, pairs$a, pairs$b)
  kept <- cbind(pairs, jaccard = jaccard)[jaccard >= threshold, ]
  rownames(kept) <- NULL
  kept
}

# Exact Jaccard similarity of the trigrams of terms a and b (indices into the
# terms of `grams`), vectorised: each trigram of a is looked up among b's.
.kw_jaccard <- function(grams, a, b) {
  if (length(a) == 0L) return(numeric())
  term_of <- grams$term
  code <- grams$code
  sizes <- tabulate(term_of, nbins = max(term_of, a, b))
  offset <- c(0L, cumsum(sizes))
  per_pair <- sizes[a]
  pair_of <- rep(seq_along(a), per_pair)
  gram_of_a <- code[rep(offset[a], per_pair) + sequence(per_pair)]
  width <- max(code) + 1
  in_b <- (b[pair_of] * width + gram_of_a) %in% (term_of * width + code)
  shared <- tabulate(pair_of[in_b], nbins = length(a))
  shared / (sizes[a] + sizes[b] - shared)
}

# Each term's distinct character trigrams as integer codes, grouped by term
# in order. A term shorter than three characters is one "trigram" itself.
.kw_trigrams <- function(terms) {
  count <- pmax(nchar(terms) - 2L, 1L)
  term <- rep(seq_along(terms), count)
  start <- sequence(count)
  gram <- substr(rep(terms, count), start, start + 2L)
  code <- match(gram, unique(gram))
  distinct <- !duplicated(term * (max(code) + 1) + code)
  list(term = term[distinct], code = code[distinct])
}

# Candidate groups among `candidates`, from every source: each keyword's
# group root (`group`, an index) and the ways it was paired (`source`).
# `acronym` holds pairs (a acronym, b long form) found beforehand. A `fixed`
# term (an institution OpenAlex identified) is never paired with another
# fixed one, and is always the name of its group.
.kw_candidates <- function(candidates, papers, acronym, fixed = rep(FALSE, length(candidates))) {
  similar <- .kw_similar_pairs(candidates, papers)
  initials <- .kw_initials_pairs(candidates, papers)
  acronym <- rbind(acronym, initials[!paste(initials$a, initials$b) %in% paste(acronym$a, acronym$b), ])
  similar <- similar[!(fixed[similar$a] & fixed[similar$b]), ]
  acronym <- acronym[!fixed[acronym$a], ]
  # Grouping points each term to one in more papers; a fixed term outranks
  # every other, so it is the root.
  rank <- papers + fixed * (max(c(papers, 0)) + 1)
  group <- .kw_groups(similar, acronym, rank)
  links <- rbind(similar[c("a", "b", "source")], acronym[c("a", "b", "source")])
  labels <- strsplit(c(links$source, links$source), "+", fixed = TRUE)
  holder <- rep(c(links$a, links$b), lengths(labels))
  source <- vapply(split(as.character(unlist(labels)), factor(holder, levels = seq_along(candidates))),
                   \(x) paste(sort(unique(x)), collapse = "+"), character(1), USE.NAMES = FALSE)
  list(group = group, source = source)
}

# Every pair of keywords alike in spelling: MinHash on trigrams (`spelling`),
# and keys two keywords share, as OpenRefine clusters (key collision): the
# words in any order (`word order`), the letter pairs (`ngram`) and the
# word stems (`stem`, Porter; needs SnowballC). A key links each keyword to the one with
# most papers sharing it. Returns a, b, the trigram Jaccard and the sources.
.kw_similar_pairs <- function(candidates, papers) {
  spelling <- .kw_minhash_pairs(candidates)
  spelling$source <- rep("spelling", nrow(spelling))
  keys <- list("word order" = .kw_key_word_set(candidates), "ngram" = .kw_key_bigrams(candidates),
               "stem" = .kw_key_by_word(candidates, .kw_stem, "SnowballC"))
  keyed <- do.call(rbind, Map(\(key, label) .kw_key_pairs(key, papers, label), Filter(Negate(is.null), keys),
                              names(Filter(Negate(is.null), keys))))
  pairs <- rbind(spelling[c("a", "b", "source")], keyed)
  if (nrow(pairs) == 0L) return(data.frame(a = integer(), b = integer(), jaccard = numeric(), source = character()))
  low <- pmin(pairs$a, pairs$b)
  high <- pmax(pairs$a, pairs$b)
  pair <- match(paste(low, high), unique(paste(low, high)))
  first <- !duplicated(pair)
  out <- data.frame(a = low[first], b = high[first], stringsAsFactors = FALSE)
  out$source <- vapply(split(pairs$source, factor(pair, levels = seq_len(nrow(out)))),
                       \(x) paste(unique(x), collapse = "+"), character(1), USE.NAMES = FALSE)
  out$jaccard <- .kw_jaccard(.kw_trigrams(candidates), out$a, out$b)
  out
}

# Star pairs from a key: each keyword with the keyword in most papers that
# shares its key. Keywords with no key (NA) are left out.
.kw_key_pairs <- function(key, papers, label) {
  by_key <- order(key, -papers, seq_along(key), method = "radix")
  heads <- by_key[!duplicated(key[by_key])]
  head_of <- heads[match(key, key[heads])]
  member <- which(!is.na(key) & head_of != seq_along(key))
  data.frame(a = member, b = head_of[member], source = rep(label, length(member)), stringsAsFactors = FALSE)
}

.kw_words <- function(terms) {
  lapply(strsplit(terms, "[^\\p{L}\\p{N}]+", perl = TRUE), \(w) w[nzchar(w)])
}

# The distinct words, sorted: PSYCHOLOGY, CLINICAL = CLINICAL PSYCHOLOGY.
.kw_key_word_set <- function(terms) {
  vapply(.kw_words(terms), \(w) paste(sort(unique(w), method = "radix"), collapse = " "), character(1))
}

# The distinct letter pairs, sorted (OpenRefine's 2-gram fingerprint), for
# keywords of five or more letters; shorter ones (acronyms) have no key.
.kw_key_bigrams <- function(terms) {
  letters_only <- gsub("[^\\p{L}\\p{N}]", "", terms, perl = TRUE)
  n <- nchar(letters_only)
  vapply(seq_along(terms), \(i) {
    if (n[i] < 5L) return(NA_character_)
    pairs <- substring(letters_only[i], seq_len(n[i] - 1L), seq_len(n[i] - 1L) + 1L)
    paste(sort(unique(pairs), method = "radix"), collapse = "")
  }, character(1))
}

# Each Latin word of four or more letters replaced by `transform` (a stem), in word order; other words stay as written. NULL, with a message,
# when the package `transform` needs is missing.
.kw_key_by_word <- function(terms, transform, package) {
  if (!requireNamespace(package, quietly = TRUE)) {
    message(sprintf("keywords: the %s package is not installed, so no `stem` candidates; install.packages(\"%s\")",
                    package, package))
    return(NULL)
  }
  words <- .kw_words(terms)
  flat <- unlist(words)
  latin <- grepl("^[A-Z]{4,}$", flat)
  distinct <- unique(flat[latin])
  flat[latin] <- transform(distinct)[match(flat[latin], distinct)]
  holder <- factor(rep(seq_along(terms), lengths(words)), levels = seq_along(terms))
  key <- vapply(split(flat, holder), paste, character(1), collapse = " ", USE.NAMES = FALSE)
  key[!nzchar(key)] <- NA_character_
  key
}

.kw_stem <- function(words) toupper(SnowballC::wordStem(tolower(words), language = "english"))

# Pairs (acronym, long form) by initials: a one-word keyword whose letters
# are the initials of a keyword of several words (NLP, NATURAL LANGUAGE
# PROCESSING), even when no paper writes them together; up to three long
# forms per acronym, most papers first.
.kw_initials_pairs <- function(candidates, papers) {
  none <- data.frame(a = integer(), b = integer(), source = character())
  letters_only <- gsub("[^A-Z0-9]", "", candidates)
  short <- which(!grepl(" ", candidates) & nchar(letters_only) >= 2L & nchar(letters_only) <= 8L &
                   grepl("[A-Z]", letters_only))
  long <- which(grepl(" ", candidates))
  if (length(short) == 0L || length(long) == 0L) return(none)
  spelled <- lapply(candidates[long], .kw_spellings)
  spellings <- data.frame(b = rep(long, lengths(spelled)), spelling = unlist(spelled))
  wanted <- lapply(candidates[short], .kw_acronym_letters)
  acronyms <- data.frame(a = rep(short, lengths(wanted)), spelling = unlist(wanted))
  pairs <- unique(merge(acronyms, spellings, by = "spelling")[c("a", "b")])
  pairs <- pairs[nchar(letters_only[pairs$a]) < nchar(letters_only[pairs$b]), ]
  if (nrow(pairs) == 0L) return(none)
  pairs <- pairs[order(pairs$a, -papers[pairs$b], pairs$b, method = "radix"), ]
  pairs <- pairs[stats::ave(pairs$a, pairs$a, FUN = seq_along) <= 3L, ]
  data.frame(a = pairs$a, b = pairs$b, source = rep("initials", nrow(pairs)))
}

# Pairs (acronym, long form) among the candidates: a keyword that is an
# acronym written in brackets after a long form elsewhere in the data
# (`NATURAL LANGUAGE PROCESSING (NLP)` makes `NLP` a candidate for
# `NATURAL LANGUAGE PROCESSING`), up to three long forms per acronym, most
# papers first.
.kw_acronym_pairs <- function(vocabulary, candidates, papers) {
  none <- data.frame(a = integer(), b = integer())
  at <- which(!is.na(vocabulary$short) & !is.na(vocabulary$final))
  if (length(at) == 0L) return(none)
  defined <- unique(data.frame(short = vocabulary$short[at], long = vocabulary$final[at], stringsAsFactors = FALSE))
  candidate_key <- .kw_key(candidates)
  a <- match(.kw_key(defined$short), candidate_key)
  b <- match(defined$long, candidates)
  pairs <- unique(data.frame(a = a, b = b)[!is.na(a) & !is.na(b) & a != b, ])
  if (nrow(pairs) == 0L) return(none)
  pairs <- pairs[order(pairs$a, -papers[pairs$b], pairs$b, method = "radix"), ]
  pairs <- pairs[stats::ave(pairs$a, pairs$a, FUN = seq_along) <= 3L, ]
  rownames(pairs) <- NULL
  pairs
}

# Groups as small stars around the most used form, never as chains: each
# keyword points to its most similar neighbour in more papers (an acronym to
# its long form, first), and a group is everything that leads to one root.
# Linking all similar pairs instead chains unrelated keywords into one group
# (REPRESENTATION ... SERIAL REACTION TIME TASK on 2 million papers).
.kw_groups <- function(spelling, acronym, papers) {
  n <- length(papers)
  # Spelling links point to a keyword in more papers (ties: the earlier one),
  # never into an acronym; an acronym points to its long form. So no path
  # returns to where it started, and every path ends at a root.
  more <- papers[spelling$b] > papers[spelling$a] |
    (papers[spelling$b] == papers[spelling$a] & spelling$b < spelling$a)
  links <- data.frame(from = c(acronym$a, ifelse(more, spelling$a, spelling$b)),
                      to = c(acronym$b, ifelse(more, spelling$b, spelling$a)),
                      score = c(rep(2, nrow(acronym)), spelling$jaccard))
  links <- links[!(links$score < 2 & links$to %in% acronym$a), ]
  best <- links[order(links$from, -links$score, -papers[links$to], links$to, method = "radix"), ]
  best <- best[!duplicated(best$from), ]
  parent <- seq_len(n)
  parent[best$from] <- best$to
  # Pointer jumping: the path to the root halves each pass, so at most
  # log2(n) + 1 passes are needed.
  .bb_until(parent, \(label) label[label], identical, ceiling(log2(n + 1)) + 1L)$value
}

#' Clean bibliometric keywords
#'
#' @description
#' Gives each concept one spelling in the author keywords (bibliometrix's
#' `DE`) and returns the data frame, ready for bibliometrix. Only papers
#' whose keywords change are rewritten; the others keep their text exactly.
#' Nothing is ever deleted.
#'
#' What is done with no review is conservative: only what carries no
#' meaning is treated as the same keyword.
#' 1. **Capitals and spacing**: `Learning analytics`, `learning  analytics`
#'    and `LEARNING ANALYTICS` are one keyword. The same sign in another
#'    encoding is the same sign (the dashes, the apostrophes, a no-break
#'    space, HTML entities, invisible characters).
#' 2. **Your tables**: the `OLD` to `NEW` rows of `replace`; chains (`A` to
#'    `B`, `B` to `C`) resolve to the last term, and a later row overrides an
#'    earlier one that contradicts it.
#' 3. Each keyword once per paper.
#'
#' Everything else is a choice, made with `include`; nothing of it happens
#' unless asked, and a message names what was treated as one keyword:
#' * `"punctuation"`: quotes, a leading `#`, trailing punctuation and other
#'   signs inside a keyword are ignored, and `&` is `AND`;
#' * `"hyphens"`: a hyphen, a space or nothing between two words is the same
#'   (`CHAT-BOT`, `CHAT BOT`, `CHATBOT`);
#' * `"accents"`: accents are ignored (`NAIVE`, `NA\u00cfVE`);
#' * `"plurals"`: singular and plural are the same (`MOOC`, `MOOCS`;
#'   `CASE STUDY`, `CASE STUDIES`);
#' * `"brackets"`: a plural marker goes (`VOICE ASSISTANT(S)`); an acronym in
#'   brackets goes (`NATURAL LANGUAGE PROCESSING (NLP)`); other brackets lose
#'   only the brackets;
#' * `"all"`: every one of them.
#'
#' Forms that are one keyword are written in word order (`TEXT TO SPEECH` and
#' `SPEECH TO TEXT` stay apart): a `NEW` term of `replace` if one is among
#' them, else the form in most papers.
#'
#' `level = "all"` merges nothing: it returns `data` unchanged and writes
#' every merge to the `decisions` sheet, for a person, a model or a tool such
#' as OpenRefine to check outside R, with a short prompt for a model beside
#' it. The sheet has one group per `name` (the keyword the group becomes): its `confirmed`
#' merges (the steps above) and its `needs_revision` candidates, found in
#' six ways (`source`), none by comparing all pairs:
#' * `spelling`: character trigrams, Jaccard 0.7 or more, by MinHash;
#' * `word order`: the same words in another order (`PSYCHOLOGY, CLINICAL`);
#' * `ngram`: the same letter pairs (OpenRefine's 2-gram fingerprint);
#' * `stem`: the words share their stems (Porter; needs SnowballC);
#' * `acronym`: an acronym whose long form is written in brackets elsewhere
#'   in the data;
#' * `initials`: an acronym spelled by the initials of a keyword
#'   (`NLP`, `NATURAL LANGUAGE PROCESSING`).
#'
#' Most of these propose some wrong pairs (`APPLICATION` /
#' `APPLICABILITY` share a stem), which is why candidates wait for a `yes`. Spelled alike is not the same concept
#' (`JUSTICE` / `INJUSTICE`). Only
#' keywords in at least `min_papers` papers go to the sheet, each of them,
#' grouped or alone (`single`), so a tool such as OpenRefine can also cluster
#' the whole list itself. Bring the checked sheet back with [keyword_merge()]:
#' by its `merge` answers, or by the edits of `keyword` against the untouched
#' `keyword_backup`.
#'
#' @param data A data frame with one row per paper, such as a bibliometrix
#'   data frame. The cleaners chain: `M |> authors_clean(ids = "scopus_exports")
#'   |> keywords_clean()`.
#' @param columns Names of the keyword columns, `;`-separated. Default `"DE"`
#'   (author keywords).
#' @param level `"confirmed"` (default) or `"all"`; see above.
#' @param decisions With `level = "all"`: the sheet to write, a new path
#'   ending in `.xlsx` or `.csv` (an existing file is never replaced). Its
#'   columns: `group`, `name`, `keyword`, `keyword_backup` (a copy of
#'   `keyword` that [keyword_merge()] matches on, so an edit of `keyword`
#'   does no harm), `status` (`single` for a keyword in no group,
#'   `confirmed` or `needs_revision`),
#'   `papers`, `source` (`same spelling`,
#'   `your table`, or the ways a candidate was found, see above) and `example` (the title of a paper
#'   using the keyword). The prompt goes to `<sheet>_prompt.txt` and, in an
#'   `.xlsx`, to a second tab `prompt`.
#' @param min_papers Only keywords in at least this many papers go into the
#'   sheet. Default 5: on a 2-million-paper psychology corpus, the 10\% of
#'   author keywords in 5 or more papers carry 81\% of all keyword uses.
#' @param replace Your replacement table: a data frame with columns `OLD` and
#'   `NEW` (more columns are ignored), or the path to a `.csv`, `.xlsx` or
#'   `.xls` file holding one. A [review_ai()] result or a [review_write()] file
#'   also works (its accepted pairs are applied). Several tables are applied in
#'   order, so a later table corrects an earlier one. Reading `.xlsx`/`.xls`
#'   needs readxl.
#' @param titles Name of the title column, used for the `example` column of
#'   the sheet. Default `"TI"`; skipped when `data` has no such column.
#' @param include What is treated as one keyword with no review, beyond
#'   capitals and spacing. `"conservative"` (default): nothing more. Any of
#'   `"punctuation"`, `"hyphens"`, `"accents"`, `"plurals"`, `"brackets"`,
#'   or `"all"`; see above.
#' @param output `"minimal"` returns `data` with the keyword columns
#'   rewritten and nothing added. `"all"` (default) also adds `<column>_ORIGINAL` for
#'   each column, as it came in (kept when `data` already has it).
#'
#' @return With `level = "confirmed"`: `data`, same class, rows and columns,
#'   with the keyword columns rewritten where they change (`"; "`-separated);
#'   with `output = "all"`, plus the `_ORIGINAL` columns. With
#'   `level = "all"`: `data` unchanged, invisibly (the sheet is the result). A message reports, per column, the written
#'   forms that became one keyword and the papers changed.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a missing or non-character keyword column,
#' a `replace` table without `OLD` and `NEW` or a `replace` file that does not
#' exist or is not `.csv`/`.xlsx`/`.xls`, `decisions` given with
#' `level = "confirmed"`, missing or already existing with `"all"`, and a
#' `min_papers` that is not one positive number; `scientometrics_missing_package`
#' for `.xlsx` without readxl / writexl. Warns `scientometrics_replace_conflict`,
#' naming three of them, when `replace` has rows overridden by a later row.
#'
#' @references
#' Broder, A. Z. (1997). On the resemblance and containment of documents.
#' *Proceedings of Compression and Complexity of Sequences*, 21-29.
#' \doi{10.1109/SEQUEN.1997.666900}
#'
#' Porter, M. F. (1980). An algorithm for suffix stripping. *Program*,
#' 14(3), 130-137. \\doi{10.1108/eb046814}
#'
#' Leskovec, J., Rajaraman, A., & Ullman, J. D. (2020). *Mining of Massive
#' Datasets* (3rd ed.), chapter 3. Cambridge University Press.
#'
#' @seealso [keyword_merge()] to bring the checked sheet back.
#' @examples
#' papers <- data.frame(
#'   TI = c("Paper one", "Paper two", "Paper three"),
#'   DE = c("CHATBOT; NATURAL LANGUAGE PROCESSING (NLP); AI",
#'          "CHAT-BOTS; NLP; ARTIFICIAL INTELLIGENCE",
#'          "CHATBOTS; E-LEARNING; SURVEY")
#' )
#' keywords_clean(papers)
#' keywords_clean(papers, replace = data.frame(OLD = "AI", NEW = "ARTIFICIAL INTELLIGENCE"),
#'                output = "minimal")
#'
#' # Every merge to a sheet, for a person or a model to check.
#' sheet <- tempfile(fileext = ".csv")
#' cleaned <- keywords_clean(papers, level = "all", decisions = sheet, min_papers = 1)
#' utils::read.csv(sheet)
#' @noRd
.kw_verb <- .bb_tidy_verb(.keywords_clean)

#' Apply a checked sheet of keyword names
#'
#' `keyword_merge()` cleans the keywords as [keyword_clean()] does, then
#' applies a sheet of merges that a person, a language model or a tool such
#' as OpenRefine has checked. The sheet has the columns `keyword`,
#' `keyword_backup`, `name` and `merge`. A sheet written by [keyword_clean()],
#' with `from`, `to` and `merge`, is applied by [data_replace()].
#'
#' A sheet is read one of two ways. With `by = "merge"`, each row answers
#' `yes` or `no` in `merge_column`: `yes` gives the keyword its `name`; `no`
#' keeps its own spelling, also where cleaning had merged it; an empty answer
#' leaves what cleaning does. `status` is not read, so a tool that overwrites
#' it changes nothing, and rows without a `keyword` or a `name`, such as a
#' prompt pasted under the table, are skipped. With `by = "edit"`, every
#' keyword whose `keyword` no longer equals its untouched `keyword_backup`
#' becomes the new text: an edited `confirmed` row moves only that spelling,
#' any other edited keyword moves with all its spellings, and an edit of
#' capitals or spacing alone changes nothing. Rows are matched on
#' `keyword_backup` (on `keyword` when a sheet has no backup column). Pass
#' the data as it was before cleaning, with the same `columns` and `replace`
#' as to [keyword_clean()]: a confirmed merge marked `no` can only be undone
#' from there.
#'
#' The sheet decides nothing it leaves open: a keyword it gives two names is
#' merged only when both end at one name through the rest of the sheet, and
#' otherwise keeps its own, named by a warning of class
#' `scientometrics_replace_conflict`. In a `replace` table the later row wins,
#' for its order is the user's.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper.
#' @param decisions The checked sheet: a data frame (as read with
#'   `readxl::read_excel()`), or the path of the `.csv`, `.xlsx` or `.xls`
#'   file.
#' @param by `"merge"` (the default) reads the answers in `merge_column`;
#'   `"edit"` reads the edits of `keyword` against `keyword_backup`.
#' @param columns The keyword columns. Default `"DE"`, the bibliometrix tag of
#'   the tidy column `keywords`; tidy names are read too.
#' @param replace A table of replacements applied first, as in
#'   [keyword_clean()]. Default `NULL`.
#' @param output `"all"` (the default) keeps the keywords as they were in
#'   `<column>_original`; `"minimal"` rewrites the keyword columns and adds
#'   nothing.
#' @param merge_column With `by = "merge"`, the column of `yes` and `no`
#'   answers. Default `"merge"`. Several columns, such as
#'   `c("merge_KB", "merge_LLM")`, are read in order: on each row the first
#'   with an answer decides, and a later column is read only where the
#'   earlier ones are empty. Not read with `by = "edit"`.
#' @param include The kinds of difference merged without asking, as in
#'   [keyword_clean()]. Default `"conservative"`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `data.frame`, the bibliography in tidy columns, one row per
#'   paper and in the same order, with the keyword columns rewritten where
#'   they change (in capitals, joined by `"; "`) and, with `output = "all"`,
#'   the keywords as they were in `<column>_original`. Messages count, per
#'   column, the written forms and the keywords they became, and the rows
#'   applied from the sheet.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, when
#'   a column of `columns` is not in it or holds no text, when `decisions` is
#'   missing or is not a data frame or the path of a file that exists; with
#'   `by = "merge"`, for a sheet without `name`, every column of
#'   `merge_column` and `keyword_backup` (or `keyword`), for an answer other
#'   than empty, `yes` or `no`, and for a `merge_column` that is not distinct
#'   column names; with `by = "edit"`, for a sheet without `keyword` and
#'   `keyword_backup`; and for the arguments [keyword_clean()] refuses.
#'   Raises `scientometrics_missing_package` for an `.xlsx` file without
#'   readxl.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Chatbots in class", "Bots that talk", "Fairness at work"),
#'   keywords = c("CHATBOT; NATURAL LANGUAGE PROCESSING", "CHAT-BOTS; NLP",
#'                "INTERPERSONAL JUSTICE; NLP"),
#'   year = 2020:2022
#' ))
#' # A checked sheet: NLP becomes its long form,
#' # CHAT-BOTS keeps its spelling.
#' checked <- data.frame(keyword = c("NLP", "CHAT-BOTS"),
#'                       keyword_backup = c("NLP", "CHAT-BOTS"),
#'                       name = c("NATURAL LANGUAGE PROCESSING", "CHATBOT"),
#'                       merge = c("yes", "no"))
#' keyword_merge(papers, decisions = checked)
#' @seealso [keyword_clean()] and [data_replace()] for sheets with `from` and
#'   `to`; [institution_merge()], its counterpart for institutions.
#' @export
keyword_merge <- .bb_tidy_verb(.keywords_merge)
