# data_subset(): the papers whose title, abstract or keywords hold given terms.
#
# Each field is prepared once (lower case, accents folded) and searched with one regular expression that holds every
# term, so a search for twenty terms reads each field once, not twenty times. Terms that all have to be present are
# searched one after the other on the papers still standing. The terms are read by the conventions of a Scopus
# search, and `query` reads a whole Scopus search.

.ds_fields <- c("title", "abstract", "keywords", "keywords_plus")
# Every field that can be searched, with the columns that hold it.
.ds_columns <- list(title = "title", abstract = "abstract", keywords = "keywords", keywords_plus = "keywords_plus",
                    source = "journal", authors = c("authors", "authors_full"),
                    affiliation = c("addresses", "institutions"), country = c("country", "corresponding_country"))

.ds_letter <- "[\\p{L}\\p{N}]"
.ds_gap <- "[^\\p{L}\\p{N}]+"
# The longest regular expression sent to the engine in one piece, in characters, and the widest proximity.
.ds_longest <- 12000L
.ds_widest <- 255L

# The letters with an accent and what they are read as; curly quotes are read as the plain ones. The dashes are not
# here: chartr() reads "-" as a range of letters.
.ds_accented <- paste0("\u00e0\u00e1\u00e2\u00e3\u00e4\u00e5\u0101\u0103\u0105\u00e7\u0107\u0109\u010b\u010d\u010f\u0111\u00e8\u00e9\u00ea\u00eb\u0113\u0115\u0117\u0119\u011b\u011d\u011f\u0121\u0123\u0125\u0127\u00ec\u00ed\u00ee\u00ef\u0129\u012b\u012d\u012f\u0131\u0135\u0137\u013a\u013c\u013e\u0140\u0142\u00f1\u0144\u0146",
                       "\u0148\u0149\u00f2\u00f3\u00f4\u00f5\u00f6\u00f8\u014d\u014f\u0151\u0155\u0157\u0159\u015b\u015d\u015f\u0161\u0219\u0163\u0165\u0167\u021b\u00f9\u00fa\u00fb\u00fc\u0169\u016b\u016d\u016f\u0171\u0173\u0175\u00fd\u00ff\u0177\u017a\u017c\u017e\u2018\u2019\u201b\u02bc\u201c\u201d")
.ds_unaccented <- paste0("aaaaaaaaacccccddeeeeeeeeegggghhiiiiiiiiijklllllnnn",
                         "nnooooooooorrrsssssttttuuuuuuuuuuwyyyzzz''''\"\"")
# Their capitals: 32 code points before the letter in Latin-1, the one before it in the pairs of Latin Extended.
# The dotless i, the kra and the n after an apostrophe have none in the table.
.ds_paired <- local({
  points <- utf8ToInt(.ds_accented)
  latin <- points >= 0xe0 & points <= 0xfe
  extended <- points >= 0x101 & points <= 0x21b & !points %in% c(0x131, 0x138, 0x149)
  list(at = which(latin | extended), capital = (points - ifelse(latin, 32L, 1L))[latin | extended])
})
.ds_capitals <- paste0(intToUtf8(.ds_paired$capital), "\u00c6\u0152")
.ds_uncapped <- paste0(intToUtf8(utf8ToInt(.ds_unaccented)[.ds_paired$at]), "\u00e6\u0153")
# The columns of the fields asked for, a list named by field.
.ds_asked <- function(fields) {
  if (!(is.character(fields) && length(fields) >= 1L && all(fields %in% names(.ds_columns)))) {
    .bad_input(sprintf("`fields` must be among %s", paste(sprintf("\"%s\"", names(.ds_columns)), collapse = ", ")))
  }
  .ds_columns[unique(fields)]
}

# Text as valid UTF-8. A value of the data that is not valid UTF-8 is read as Latin-1, which is what such a value
# almost always is; a term that is not valid is refused.
.ds_valid <- function(text, name = NULL) {
  text <- .bb_marked(as.character(text))
  # In the C locale enc2utf8() writes a byte it does not know as "<e9>", which is valid and wrong: such text is left
  # as it is for the test below.
  known <- if (.bb_c_locale()) which(Encoding(text) != "unknown" | validUTF8(text)) else seq_along(text)
  text[known] <- enc2utf8(text[known])
  broken <- !is.na(text) & !validUTF8(text)
  if (!any(broken)) return(text)
  if (!is.null(name)) .bad_input(sprintf("`%s` holds text that is not valid UTF-8", name))
  text[broken] <- iconv(text[broken], "latin1", "UTF-8", sub = "")
  text
}

# Text to search in: lower case, accents folded letter by letter (so that "gasevic" finds "Gašević" and
# the reverse, whatever else the text holds), NA as "".
.ds_fold <- function(text) {
  # The capitals with an accent are folded by the table: tolower() leaves them in the C locale of some systems.
  text <- tolower(.ds_valid(text))
  text[is.na(text)] <- ""
  odd <- which(grepl(.ds_to_fold, text, perl = TRUE))
  if (length(odd) == 0L) return(text)
  plain <- gsub("[\u0300-\u036f]+", "", chartr(paste0(.ds_accented, .ds_capitals), paste0(.ds_unaccented, .ds_uncapped), text[odd]), perl = TRUE)
  plain <- gsub("[\u2010-\u2014]", "-", plain, perl = TRUE)
  plain <- gsub("\u00df", "ss", gsub("\u00e6", "ae", gsub("\u0153", "oe", plain, fixed = TRUE), fixed = TRUE), fixed = TRUE)
  text[odd] <- plain
  text
}
# The values that hold something to fold: a combining accent, a letter with an accent, a ligature.
.ds_to_fold <- paste0("[\u0300-\u036f\u2010-\u2014", .ds_accented, .ds_capitals, "\u00df\u00e6\u0153]")

# ---- the forms of a word --------------------------------------------------------------------------

# Words with one form, and words whose other form no rule gives.
.ds_one_form <- c("series", "species", "news", "means", "physics", "mathematics", "analytics", "statistics", "economics",
                  "ethics", "politics", "linguistics", "informatics", "data", "media", "research", "feedback",
                  "software", "information", "knowledge", "always", "perhaps", "across", "its", "this", "thus", "plus",
                  "versus", "is", "was", "has", "as", "us")
.ds_two_forms <- c(woman = "women", man = "men", child = "children", person = "people", criterion = "criteria",
                   phenomenon = "phenomena", curriculum = "curricula", index = "indices", matrix = "matrices",
                   appendix = "appendices", mouse = "mice", foot = "feet", tooth = "teeth", ox = "oxen",
                   bus = "buses", campus = "campuses", virus = "viruses", status = "statuses", focus = "focuses",
                   corpus = "corpora", bonus = "bonuses", census = "censuses", consensus = "consensuses",
                   syllabus = "syllabuses", lens = "lenses", gas = "gases", bias = "biases", atlas = "atlases",
                   canvas = "canvases", axis = "axes")

# The singular and the plural of a word, as a Scopus search reads a word.
# A form that is a word of its own ("news" beside "new") is not a form of the word.
.ds_forms <- function(word) {
  if (word %in% .ds_one_form) return(word)
  forms <- .ds_inflected(word)
  forms[forms == word | !forms %in% .ds_one_form]
}

.ds_inflected <- function(word) {
  if (word %in% names(.ds_two_forms)) return(c(word, .ds_two_forms[[word]]))
  if (word %in% .ds_two_forms) return(c(names(.ds_two_forms)[match(word, .ds_two_forms)], word))
  ends <- \(pattern) grepl(pattern, word, perl = TRUE)
  cut <- \(pattern, with) sub(pattern, with, word, perl = TRUE)
  if (!ends("^\\p{L}+$")) return(word)
  if (nchar(word) < 3L) return(if (ends("s$")) word else c(word, paste0(word, "s")))
  if (ends("sis$")) return(c(word, cut("sis$", "ses")))
  if (ends("(ly|e)ses$")) return(c(cut("ses$", "sis"), word))
  if (ends("ies$") && nchar(word) > 4L) return(c(cut("ies$", "y"), word))
  if (ends("[^aeiou]y$")) return(c(word, cut("y$", "ies")))
  if (ends("(ss|sh|ch|x|z)es$")) return(c(cut("es$", ""), word))
  if (ends("(ss|sh|ch|x|z)$")) return(c(word, paste0(word, "es")))
  # "diagnoses" and "crises" are written as "courses" is: the singular in -sis is looked for beside the one in -se,
  # since one of the two is no word.
  if (ends("ses$")) return(c(cut("ses$", "sis"), cut("s$", ""), word))
  if (ends("(us|is)$")) return(word)
  if (ends("s$")) return(c(cut("s$", ""), word))
  c(word, paste0(word, "s"))
}

# ---- one term as a regular expression ---------------------------------------------------------------

# One word of a loose term: `*` any run of letters and digits, `?` one letter; without either, its forms.
.ds_word <- function(word) {
  if (!grepl("[*?]", word)) {
    forms <- .ds_forms(word)
    return(if (length(forms) == 1L) forms else sprintf("(?:%s)", paste(forms, collapse = "|")))
  }
  if (!grepl("[^*?]", word)) .bad_input(sprintf("a term needs a letter or a digit beside its wildcards: %s", word))
  gsub("?", "\\p{L}", gsub("*", paste0(.ds_letter, "*"), word, fixed = TRUE), fixed = TRUE)
}

# The body of the regular expression of a term. A loose term (a word or a phrase) overlooks the punctuation
# between its words; an exact one (written in braces) is matched as written.
.ds_body <- function(text, exact) {
  text <- .ds_fold(text)
  if (exact) {
    if (!nzchar(trimws(text))) .bad_input("an exact phrase in braces is empty")
    return(gsub("([][.\\\\|(){}^$+?*])", "\\\\\\1", text, perl = TRUE))
  }
  words <- strsplit(text, "[^\\p{L}\\p{N}*?]+", perl = TRUE)[[1L]]
  words <- words[nzchar(words)]
  if (length(words) == 0L) .bad_input(sprintf("a term needs a letter or a digit: %s", text))
  paste(vapply(words, .ds_word, character(1)), collapse = .ds_gap)
}

# Two bodies within `width` words of each other: in the order written, or in either order.
.ds_near <- function(left, right, width, ordered) {
  if (width > .ds_widest) .bad_input(sprintf("W/n and PRE/n take a number up to %d", .ds_widest))
  between <- sprintf("(?:%s%s+){0,%d}%s", .ds_gap, .ds_letter, width, .ds_gap)
  ahead <- sprintf("(?:%s)%s(?:%s)", left, between, right)
  body <- if (ordered) ahead else paste(ahead, sprintf("(?:%s)%s(?:%s)", right, between, left), sep = "|")
  if (nchar(body) > .ds_longest) .bad_input("the terms joined by W/n or PRE/n are too long: join fewer at a time")
  body
}

# The regular expressions of a set of bodies, any of them: as few as hold them within the length the engine takes.
.ds_patterns <- function(bodies, whole = TRUE) {
  bodies <- unique(bodies)
  if (any(nchar(bodies) > .ds_longest)) .bad_input("a term of the search is too long")
  piece <- cumsum(nchar(bodies) + 5L) %/% .ds_longest
  vapply(split(bodies, piece), \(some) {
    body <- paste(sprintf("(?:%s)", some), collapse = "|")
    if (whole) sprintf("(?<!%s)(?:%s)(?!%s)", .ds_letter, body, .ds_letter) else body
  }, character(1), USE.NAMES = FALSE)
}

# Whether each row holds any of the patterns in any of the texts. The engine's own refusal of a pattern (too
# large) is raised as bad input, since it is the search that is too large.
.ds_found <- function(texts, patterns, rows = NULL) {
  size <- if (is.null(rows)) length(texts[[1L]]) else length(rows)
  held <- rep(FALSE, size)
  if (length(texts) == 0L || size == 0L) return(held)
  too_large <- \(condition) .bad_input("the search is too large to run in one go: give fewer or shorter terms")
  scans <- expand.grid(text = seq_along(texts), pattern = seq_along(patterns))
  Reduce(\(so_far, scan) {
    left <- which(!so_far)
    if (length(left) == 0L) return(so_far)
    text <- texts[[scans$text[scan]]]
    part <- if (is.null(rows)) text[left] else text[rows[left]]
    so_far[left] <- tryCatch(grepl(patterns[scans$pattern[scan]], part, perl = TRUE), warning = too_large, error = too_large)
    so_far
  }, seq_len(nrow(scans)), held)
}

# ---- the terms of the plain arguments ---------------------------------------------------------------

.ds_terms <- function(terms, name) {
  if (is.null(terms)) return(NULL)
  if (!(is.character(terms) && length(terms) >= 1L && !anyNA(terms))) {
    .bad_input(sprintf("`%s` must be words or phrases, such as c(\"dropout\", \"learning analytics\")", name))
  }
  terms <- trimws(.ds_valid(terms, name))
  if (!all(nzchar(terms))) .bad_input(sprintf("`%s` holds an empty term", name))
  unique(terms)
}

# A word, a phrase, "a phrase in quotes" or {an exact phrase}, as a body.
.ds_piece <- function(piece) {
  piece <- trimws(piece)
  braces <- c(startsWith(piece, "{"), endsWith(piece, "}"))
  quotes <- lengths(regmatches(piece, gregexpr("\"", piece, fixed = TRUE)))
  if (any(braces)) {
    if (!all(braces) || grepl("[{}]", substr(piece, 2L, nchar(piece) - 1L))) {
      .bad_input(sprintf("a term has a brace that is not opened or closed: %s", piece))
    }
    return(.ds_body(substr(piece, 2L, nchar(piece) - 1L), exact = TRUE))
  }
  if (grepl("[{}]", piece)) .bad_input(sprintf("a term has a brace that is not opened or closed: %s", piece))
  if (quotes %% 2L != 0L) .bad_input(sprintf("a term has a quotation mark that is not closed: %s", piece))
  .ds_body(gsub("\"", " ", piece, fixed = TRUE), exact = FALSE)
}

# The body of one term of `terms`, `all` or `exclude`: a piece, or two pieces joined by W/n or PRE/n.
.ds_term <- function(term) {
  joined <- regmatches(term, regexec("^(.*\\S)\\s+(W|PRE)/(\\d+)\\s+(\\S.*)$", term, ignore.case = TRUE, perl = TRUE))[[1L]]
  # A term that is one exact phrase or one phrase in quotes is that phrase, whatever it holds.
  enclosed <- grepl("^\\{[^{}]*\\}$|^\"[^\"]*\"$", term, perl = TRUE)
  if (length(joined) == 0L || enclosed) return(.ds_piece(term))
  sides <- joined[c(2L, 5L)]
  if (any(grepl("(^|\\s)(W|PRE)/\\d+(\\s|$)", sides, ignore.case = TRUE, perl = TRUE))) {
    .bad_input(sprintf("a term takes one W/n or PRE/n; use `query` for more: %s", term))
  }
  .ds_near(.ds_piece(sides[1L]), .ds_piece(sides[2L]), as.numeric(joined[4L]), toupper(joined[3L]) == "PRE")
}

# ---- queries written as in Scopus ---------------------------------------------------------------
#
# TITLE-ABS-KEY("learning analytics" AND dropout*) AND NOT TITLE(mooc) AND PUBYEAR > 2015
#
# The query is cut into tokens, read into a tree by the precedence of Scopus (OR, then AND, then AND NOT) and
# evaluated on the rows still standing: the right side of an AND is searched only where the left side held.
# Terms joined by OR in the same fields become one set of alternatives, read in one pass.

# The fields of each field code. `ALL` is every text column.
.dq_codes <- list(
  "TITLE-ABS-KEY" = c("title", "abstract", "keywords", "keywords_plus"), "TITLE-ABS" = c("title", "abstract"),
  "TITLE" = "title", "ABS" = "abstract", "KEY" = c("keywords", "keywords_plus"), "AUTHKEY" = "keywords",
  "INDEXTERMS" = "keywords_plus", "AUTH" = c("authors", "authors_full"), "AUTHOR-NAME" = c("authors", "authors_full"),
  "SRCTITLE" = "journal", "AFFIL" = c("addresses", "institutions"),
  "AFFILCOUNTRY" = c("country", "corresponding_country"), "DOCTYPE" = "type", "LANGUAGE" = "language",
  "REF" = "references", "DOI" = "doi", "ALL" = NA_character_)
# The deepest nesting of brackets that is read.
.dq_deepest <- 50L

# The tokens of a query, each with its kind and whether the next token follows it with no space.
.dq_tokens <- function(query) {
  pattern <- paste0("\"[^\"]*\"|\\{[^{}]*\\}|\\(|\\)|(?i:AND\\s+NOT)(?![^\\s(])|(?i:W|PRE)/\\d+(?![^\\s()])|",
                    "[<>=]|[^\\s()\"{}<>=]+")
  left_over <- gsub(pattern, "", query, perl = TRUE)
  if (grepl("\\S", left_over)) {
    .bad_input(sprintf("the query has a %s that is not opened or closed", substr(trimws(left_over), 1L, 1L)))
  }
  places <- gregexpr(pattern, query, perl = TRUE)[[1L]]
  found <- regmatches(query, list(places))[[1L]]
  upper <- toupper(found)
  kind <- ifelse(found %in% c("(", ")"), found,
          ifelse(startsWith(found, "\""), "phrase",
          ifelse(startsWith(found, "{"), "exact",
          ifelse(grepl("^AND\\s+NOT$", upper) | upper == "NOT", "ANDNOT",
          ifelse(upper %in% c("AND", "OR"), upper,
          ifelse(grepl("^(W|PRE)/\\d+$", upper), "near",
          ifelse(found %in% c("<", ">", "="), "compare", "word")))))))
  depth <- cumsum((kind == "(") - (kind == ")"))
  if (any(depth < 0L) || utils::tail(depth, 1L) != 0L) .bad_input("the query has a bracket that is not opened or closed")
  if (max(depth) > .dq_deepest) .bad_input(sprintf("the query nests brackets more than %d deep", .dq_deepest))
  ends <- as.integer(places) + attr(places, "match.length")
  data.frame(text = found, kind = kind, touches = c(ends[-length(ends)] == as.integer(places)[-1L], FALSE),
             stringsAsFactors = FALSE)
}

# Reads the tokens into a tree. `fields` are the columns a bare term is searched in.
.dq_parse <- function(tokens, fields) {
  at <- 1L
  kind <- \() if (at > nrow(tokens)) "end" else tokens$kind[at]
  text <- \() tokens$text[at]
  step <- \() at <<- at + 1L
  expected <- \(what) .bad_input(sprintf("the query cannot be read: %s expected after \"%s\"", what,
                                         paste(tokens$text[seq_len(min(at - 1L, nrow(tokens)))], collapse = " ")))
  opens_group <- \() kind() == "word" && at < nrow(tokens) && tokens$kind[at + 1L] == "(" && tokens$touches[at]
  starts_unit <- \() kind() %in% c("word", "phrase", "exact", "(")
  term <- \(inside) {
    exact <- kind() == "exact"
    written <- if (kind() == "word") text() else substr(text(), 2L, nchar(text()) - 1L)
    step()
    list(type = "term", bodies = .ds_body(written, exact), fields = inside)
  }
  year <- \() {
    step()
    how <- toupper(text())
    signs <- c(AFT = ">", BEF = "<", IS = "=", ">" = ">", "<" = "<", "=" = "=")
    if (!(kind() %in% c("compare", "word") && how %in% names(signs))) expected("one of > < = AFT BEF")
    step()
    if (!(kind() == "word" && grepl("^\\d{1,4}$", text()))) expected("a year")
    value <- as.numeric(text())
    step()
    list(type = "year", how = signs[[how]], value = value)
  }
  unit <- \(inside) {
    if (opens_group()) {
      code <- toupper(text())
      if (!code %in% names(.dq_codes)) {
        .bad_input(sprintf("the query has a field code that is not read: %s(); the codes are %s", text(),
                           paste(names(.dq_codes), collapse = ", ")))
      }
      step()
      step()
      within <- expression_of(.dq_codes[[code]])
      if (kind() != ")") expected("a closing bracket")
      step()
      return(within)
    }
    if (kind() == "word" && toupper(text()) == "PUBYEAR") return(year())
    if (kind() == "(") {
      step()
      within <- expression_of(inside)
      if (kind() != ")") expected("a closing bracket")
      step()
      return(within)
    }
    if (kind() %in% c("word", "phrase", "exact")) return(term(inside))
    expected("a term")
  }
  # The four below read on from what stands to their left, as long as their operator follows. They loop where a
  # function that called itself would run out of stack on a search of some thousand terms.
  near <- \(left, inside) {
    force(left)
    while (kind() == "near") {
      how <- toupper(text())
      step()
      right <- unit(inside)
      if (!(left$type == "term" && right$type == "term")) {
        .bad_input("W/n and PRE/n join two terms, or two groups of terms joined by OR")
      }
      if (!identical(left$fields, right$fields)) .bad_input("W/n and PRE/n join two terms of the same field")
      whole <- \(bodies) paste(sprintf("(?:%s)", bodies), collapse = "|")
      body <- .ds_near(whole(left$bodies), whole(right$bodies), as.numeric(sub("^.*/", "", how)), startsWith(how, "PRE"))
      left <- list(type = "term", bodies = body, fields = left$fields)
    }
    left
  }
  any_of <- \(left, inside) {
    # Terms joined by OR are gathered in a list and joined once at the end: joining one by one copies the list
    # of alternatives at every term.
    force(left)
    gathered <- list(left)
    while (kind() == "OR") {
      step()
      gathered[[length(gathered) + 1L]] <- near(unit(inside), inside)
    }
    if (length(gathered) == 1L) return(left)
    terms <- vapply(gathered, \(node) node$type == "term" && identical(node$fields, gathered[[1L]]$fields), logical(1))
    joined <- if (any(terms)) {
      list(list(type = "term", bodies = unlist(lapply(gathered[terms], `[[`, "bodies"), use.names = FALSE),
                fields = gathered[[1L]]$fields))
    }
    parts <- c(joined, gathered[!terms])
    if (length(parts) == 1L) parts[[1L]] else list(type = "or", parts = parts)
  }
  every <- \(left, inside) {
    force(left)
    parts <- list(left)
    while (kind() == "AND" || starts_unit()) {
      if (kind() == "AND") step()
      parts[[length(parts) + 1L]] <- any_of(near(unit(inside), inside), inside)
    }
    if (length(parts) == 1L) left else list(type = "and", parts = parts)
  }
  without <- \(left, inside) {
    force(left)
    while (kind() == "ANDNOT") {
      step()
      first <- any_of(near(unit(inside), inside), inside)
      left <- list(type = "not", left = left, right = every(first, inside))
    }
    left
  }
  expression_of <- \(inside) {
    first <- any_of(near(unit(inside), inside), inside)
    without(every(first, inside), inside)
  }
  tree <- expression_of(fields)
  if (kind() != "end") expected("AND, OR or AND NOT")
  tree
}

# Whether each of the rows `rows` of `papers` satisfies the tree. `text_of()` gives a column prepared for the
# search and `years` the year of each paper.
.dq_holds <- function(tree, rows, papers, text_of, years) {
  if (length(rows) == 0L) return(logical(0))
  switch(tree$type,
    term = {
      textual <- names(papers)[vapply(papers, \(column) is.character(column) || is.factor(column), logical(1))]
      columns <- if (anyNA(tree$fields)) textual else intersect(tree$fields, names(papers))
      .ds_found(lapply(columns, text_of), .ds_patterns(tree$bodies), rows)
    },
    year = {
      held <- switch(tree$how, ">" = years[rows] > tree$value, "<" = years[rows] < tree$value, years[rows] == tree$value)
      !is.na(held) & held
    },
    and = Reduce(\(held, part) {
      held[held] <- .dq_holds(part, rows[held], papers, text_of, years)
      held
    }, tree$parts, rep(TRUE, length(rows))),
    or = Reduce(\(held, part) {
      held[!held] <- .dq_holds(part, rows[!held], papers, text_of, years)
      held
    }, tree$parts, rep(FALSE, length(rows))),
    not = {
      held <- .dq_holds(tree$left, rows, papers, text_of, years)
      held[held] <- !.dq_holds(tree$right, rows[held], papers, text_of, years)
      held
    })
}

# The rows of `papers` that a Scopus query keeps. `fields` are the columns a bare term is searched in.
.dq_search <- function(papers, query, fields) {
  if (!(is.character(query) && length(query) == 1L && !is.na(query))) {
    .bad_input("`query` must be one string, such as 'TITLE-ABS-KEY(dropout AND predict*)'")
  }
  query <- .ds_valid(query, "query")
  if (!nzchar(trimws(query))) .bad_input("`query` holds no term")
  tree <- .dq_parse(.dq_tokens(query), fields)
  prepared <- new.env(parent = emptyenv())
  text_of <- \(column) {
    if (is.null(prepared[[column]])) prepared[[column]] <- .ds_fold(papers[[column]])
    prepared[[column]]
  }
  # The year of each paper, read once: a value that is not a year of four digits is no year. A year within rounding
  # of a whole year is that year, as `span` reads it (.bb_span_inside()).
  written <- trimws(as.character(papers[["year"]]))
  years <- rep(NA_real_, nrow(papers))
  dated <- which(grepl("^\\d{4}(?:\\.\\d+)?$", written, perl = TRUE))
  years[dated] <- as.numeric(written[dated])
  years[which(abs(years - round(years)) > sqrt(.Machine$double.eps))] <- NA_real_
  years <- round(years)
  which(.dq_holds(tree, seq_len(nrow(papers)), papers, text_of, years))
}

#' Subset a bibliography: by years, by words, by the terms of gender
#'
#' @description
#' `data_subset()` is the one verb that gives fewer papers. It keeps the
#' papers of some years (`span`, `drop`), the papers that hold given words
#' or phrases in their title, abstract or keywords (`search`, `include`,
#' `remove`, or a `query` written as in Scopus), and the papers about
#' the terms of gender (`gender_terms`). Given together, the conditions all hold: the papers
#' of the years, among them those that hold the words, among them those
#' about gender. It answers "which papers of this collection are about
#' dropout?" and makes a subset to analyse on its own.
#'
#' * `data_subset(data, "dropout")` keeps the papers that hold the word.
#' * Several terms keep the papers that hold **any** of them:
#'   `data_subset(data, c("dropout", "retention"))`.
#' * `include` keeps the papers that hold **every** one of its terms, and
#'   `remove` leaves out the papers that hold any of its terms.
#'
#' Terms are written with the shortcuts of a Scopus search:
#'
#' | Written | Finds |
#' |---|---|
#' | `"dropout"` | the word, singular or plural: dropout, dropouts; analysis, analyses |
#' | `"learning analytics"` | the phrase; punctuation is overlooked, so `"self regulated"` finds "self-regulated" |
#' | `"predict*"` | any ending: predict, predicts, prediction, predictive |
#' | `"wom?n"` | one letter in that place: woman, women |
#' | `"{learning analytics}"` | the phrase exactly as written |
#' | `"dropout W/3 predict*"` | the two within three words of each other, in any order |
#' | `"predict* PRE/2 dropout"` | the first before the second, within two words |
#'
#' Capitals and accents are overlooked (`"gasevic"` finds the name written
#' with its accents, and the reverse). A term is matched as whole words, so `"art"`
#' does not find "article"; `whole = FALSE` finds it anywhere.
#'
#' @section A query written as in Scopus:
#' `query` takes the advanced search of Scopus, so a search string can be
#' pasted from Scopus and run on the data:
#'
#' `data_subset(data, query = 'TITLE-ABS-KEY("learning analytics" AND dropout*) AND NOT TITLE(mooc)')`
#'
#' * **Operators** `AND`, `OR` and `AND NOT` (or `NOT`), read in the order of Scopus:
#'   `OR` first, then `AND`, then `AND NOT`. Brackets group. Two terms side
#'   by side are joined by `AND`.
#' * **Terms.** A word finds its singular and its plural. Words in double
#'   quotes are a phrase in which punctuation is overlooked (`"self
#'   regulated"` finds "self-regulated"). Braces take a phrase exactly as
#'   written: `{learning analytics}`. `*` stands for any run of letters and
#'   `?` for one letter.
#' * **Proximity.** `dropout W/3 predict*` asks for the two within three
#'   words of each other, in any order; `PRE/3` asks for the first before
#'   the second.
#' * **Field codes.** `TITLE-ABS-KEY()`, `TITLE-ABS()`, `TITLE()`, `ABS()`,
#'   `KEY()`, `AUTHKEY()`, `INDEXTERMS()`, `AUTH()`, `SRCTITLE()`, `AFFIL()`,
#'   `AFFILCOUNTRY()`, `DOCTYPE()`, `LANGUAGE()`, `REF()`, `DOI()` and
#'   `ALL()` (every text column). A term outside a field code is searched
#'   in `fields`. Another code is refused.
#' * **Limits.** Brackets nest up to 50 deep, `W/n` and `PRE/n` take a number
#'   up to 255 and join terms of the same field, and a search too large for
#'   the engine is refused rather than cut.
#' * **Years.** `PUBYEAR > 2015`, `PUBYEAR < 2020`, `PUBYEAR = 2021`, and
#'   `PUBYEAR AFT 2015`, `PUBYEAR BEF 2020`.
#'
#' The data is searched as it is: a field the data does not have finds
#' nothing, and `DOCTYPE()` reads the document type as the data writes it
#' (`DOCTYPE(article)`), not the two-letter codes of Scopus.
#'
#' @param data A bibliography, one row per paper, as [data_read()] returns it.
#' @param search Words or phrases: a paper is kept when it holds any of them.
#'   Default `NULL`: no such condition.
#' @param include Words or phrases that a paper must hold, every one of them
#'   (each in any of the fields). Default `NULL`.
#' @param remove Words or phrases: a paper that holds any of them is left
#'   out. Default `NULL`.
#' @param query A search written as in Scopus, one string; see the section
#'   below. Given in place of `search`, `include` and `remove`. Default `NULL`.
#' @param gender_terms The papers that hold the terms of gender: which of
#'   the three lists of [gender_terms()] keep a paper, one or more of
#'   `"subject"` (gender as a subject: `gender*`, `woman`, `sexism`),
#'   `"variable"` (the sex of a sample: `female`, `male`) and `"equality"`
#'   (`equity`, `bias*`, `fairness`). `TRUE` is `"subject"`. A table of
#'   terms, as [gender_terms()] gives it, uses the lists it holds in place
#'   of the package's. Four columns are added: `gender_level` (the first
#'   of the three lists the paper holds a term of), `gender_terms` (its
#'   terms of the subject and the variable), `gender_fields` (where they
#'   are) and `gender_equality` (its words of equality). The terms are
#'   looked for in the text of the paper: this is not the gender of its
#'   authors. Default `NULL`: no such condition.
#' @param fields The fields searched, among `"title"`, `"abstract"`,
#'   `"keywords"` (the authors' keywords), `"keywords_plus"` (the indexed
#'   keywords of the database), `"source"` (the journal or proceedings),
#'   `"authors"`, `"affiliation"` (the addresses and institutions) and
#'   `"country"`. Default: the first four, those the data has.
#' @param whole Whether a term is matched as a whole word. Default `TRUE`.
#'   Not used with `query`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return The rows of `data` that are kept, as a tidy bibliography (the
#'   columns of [data_tidy()]), in their order. A message counts the papers
#'   kept; for `search` and `include` it also counts, for each term (up to twenty),
#'   the papers kept that hold it, and the papers left out by `remove`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a bibliography, no
#'   condition is given, `gender_terms` is not as described, a term is not a non-empty string, `fields` names a field
#'   that is not searched or that `data` does not have, `whole` is not `TRUE`
#'   or `FALSE`, `query` is given with `search`, `include` or `remove` or cannot
#'   be read, or no paper is kept.
#'
#' @examples
#' papers <- data.frame(
#'   TI = c("Predicting dropout in MOOCs", "Dashboards for teachers",
#'          "Retention and learning analytics", "Predictive models of grades"),
#'   AB = c("We predict who leaves a course.", "A dashboard study.",
#'          "Students who stay.", "Grades from clickstream data."),
#'   DE = c("DROPOUT; MOOC", "DASHBOARD", "RETENTION", "PREDICTION"),
#'   PY = c(2019, 2020, 2021, 2022)
#' )
#' data_subset(papers, "dropout")
#' data_subset(papers, c("dropout", "retention"))
#' data_subset(papers, "predict*", remove = "MOOC*")
#' data_subset(papers, include = c("predict*", "dropout"))
#' data_subset(papers, "dashboard", fields = "title")
#' # In the names of the sources too
#' papers$SO <- c("Computers and Education", "Journal of Learning Analytics",
#'                "Internet and Higher Education", "Computers in Human Behavior")
#' data_subset(papers, "computers", fields = c("title", "abstract", "keywords", "source"))
#' # By years alone, and by years and words together
#' data_subset(papers, span = c(2020, 2022))
#' data_subset(papers, "predict*", drop = 2022)
#' # The papers about gender
#' studies <- data.frame(
#'   title = c("Gender differences in help seeking", "Predicting dropout", "Fairness of models"),
#'   abstract = c("Women asked more often.", "We had 40 male and 32 female students.",
#'                "Bias is measured.")
#' )
#' data_subset(studies, gender_terms = TRUE)
#' data_subset(studies, gender_terms = c("subject", "variable"))
#' # The same kind of search, written as in Scopus
#' data_subset(papers, query = "TITLE-ABS-KEY(predict* AND (dropout OR grade)) AND NOT KEY(mooc)")
#' data_subset(papers, query = "TITLE(dashboard) OR (retention AND PUBYEAR > 2020)")
#' @seealso [gender_terms()] for the terms of gender and how to edit them;
#'   [keyword_descriptives()]
#'   for the keywords of the papers kept.
#' @export
data_subset <- function(data, search = NULL, include = NULL, remove = NULL, span = NULL, drop = NULL,
                        gender_terms = NULL, query = NULL, fields = .ds_fields, whole = TRUE) {
  named <- !missing(fields)
  by_years <- !(is.null(span) && is.null(drop))
  by_words <- !(is.null(search) && is.null(include) && is.null(remove))
  if (!(by_years || by_words || !is.null(query) || !is.null(gender_terms))) {
    .bad_input("say which papers: `span` or `drop` (years), `search`, `include` or `query` (words), or `gender_terms`")
  }
  if (!is.null(query) && by_words) .bad_input("`query` is a whole search: give it without `search`, `include` or `remove`")
  if (by_words && is.null(search) && is.null(include)) .bad_input("`remove` leaves papers out of a search: give `search` or `include` with it")
  if (!(isTRUE(whole) || isFALSE(whole))) .bad_input("`whole` must be TRUE or FALSE")
  listed <- .gt_asked(gender_terms)
  papers <- data_tidy(.bb_drop(.bb_span_first(data, span), drop))
  # The share kept is of the papers given, whatever the years took out.
  total <- NROW(data)
  asked <- lapply(.ds_asked(fields), intersect, y = names(papers))
  held <- names(asked)[lengths(asked) > 0L]
  reads_fields <- by_words || !is.null(gender_terms)
  # The four fields are searched when the data has them; a field asked for by name has to be there. A query
  # names its own fields, so it needs none of the four.
  if ((named && length(held) < length(asked)) || (reads_fields && length(held) == 0L)) {
    .bad_input(sprintf("`data` has no %s", paste(sprintf("`%s`", setdiff(names(asked), held)), collapse = ", ")))
  }
  columns <- unlist(asked, use.names = FALSE)
  said <- character(0)
  kept <- rep(TRUE, nrow(papers))
  if (by_years) said <- "of the years asked for"
  if (!is.null(query)) {
    kept[] <- FALSE
    kept[.dq_search(papers, query, columns)] <- TRUE
    if (!any(kept)) .bad_input("no paper satisfies the query")
    said <- c(said, "by the query")
  }
  texts <- if (reads_fields) lapply(papers[columns], .ds_fold)
  if (by_words) {
    search <- .ds_terms(search, "search")
    include <- .ds_terms(include, "include")
    remove <- .ds_terms(remove, "remove")
    patterns_of <- \(some) .ds_patterns(vapply(some, .ds_term, character(1), USE.NAMES = FALSE), whole)
    if (!is.null(search)) kept <- .ds_found(texts, patterns_of(search))
    # Each term of `include` is searched only on the papers still standing.
    kept <- Reduce(\(standing, term) {
      rows <- which(standing)
      standing[rows] <- .ds_found(texts, patterns_of(term), rows)
      standing
    }, include, kept)
    before <- sum(kept)
    if (!is.null(remove)) {
      rows <- which(kept)
      kept[rows] <- !.ds_found(texts, patterns_of(remove), rows)
    }
    if (!any(kept)) .bad_input("no paper holds the terms")
    rows <- which(kept)
    # Each term is counted on the papers kept; a long list of terms is not counted one by one.
    searched <- unique(c(search, include))
    counted <- if (length(searched) > 20L) sprintf("%d terms", length(searched)) else {
      counts <- vapply(searched, \(term) sum(.ds_found(texts, patterns_of(term), rows)), numeric(1))
      paste(sprintf("\"%s\" %s", searched, format(counts, big.mark = ",", trim = TRUE)), collapse = ", ")
    }
    left_out <- if (is.null(remove)) "" else sprintf("; %s left out by `remove`", format(before - sum(kept), big.mark = ","))
    said <- c(said, sprintf("in %s: %s%s", paste(held, collapse = ", "), counted, left_out))
  }
  found <- papers[kept, , drop = FALSE]
  if (!is.null(listed)) {
    of_field <- rep(held, lengths(asked[held]))
    marked <- .gt_marked(lapply(texts, `[`, kept), of_field, listed$table, listed$groups)
    if (!any(marked$kept)) .bad_input("no paper holds a term of gender")
    # The columns of an earlier search of this kind are replaced, so that each name is held once.
    found <- cbind(found[marked$kept, setdiff(names(found), names(marked$columns)), drop = FALSE], marked$columns[marked$kept, , drop = FALSE])
    said <- c(said, marked$said)
  }
  rownames(found) <- NULL
  message(sprintf("data_subset: %s of %s papers kept (%.1f%%)%s", format(nrow(found), big.mark = ","),
                  format(total, big.mark = ","), 100 * nrow(found) / total,
                  if (length(said)) paste0(": ", paste(said, collapse = "; ")) else ""))
  found
}
