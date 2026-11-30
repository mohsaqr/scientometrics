# Cleaning cited references. The same work is cited in many spellings: a missing
# issue, an abbreviated journal, a typo in the title. Left alone, each spelling is
# a different node of a co-citation network and a different line of a ranking.
#
# What is done here follows what the literature on citation matching has
# settled (Olensky, Schmidt & van Eck, 2016; Thor, Marx, Leydesdorff &
# Bornmann, 2016) and the rules this package keeps everywhere:
#   - precision first: a merge is made only on evidence that identifies a work
#     (a DOI; first author, year and first page; first author, year and title);
#   - spellings that are only similar are merged above a strict threshold and
#     never when their pages disagree; the doubtful ones go to a person;
#   - nothing is dropped and nothing is overwritten: the references as written
#     stay in `references_original`.

# ---- reading the references of a paper ------------------------------------------

# A piece opens with an author when it starts "Family I.," or, without dots,
# "Family I," / "Family IJ,".
.rf_opens <- "^[\\p{L}][\\p{L}'’ .-]*?,? (?:\\p{Lu}\\.[ -]?)+,"
.rf_opens_dotless <- "^[\\p{L}][\\p{L}'’ .-]*? \\p{Lu}{1,3},"
.rf_dated <- "\\((?:1[5-9]|20)[0-9]{2}\\)"

# Scopus now writes the authors inside a reference with "; " between them, the
# same sign as between references: "Kim J.; Lee A., A title, J X, 1, pp. 1-9,
# (2001); Park S., ...". Read with ";" as the separator, every author becomes a
# reference. A reference of this form ends with its year in brackets, so a
# reference ends at "(yyyy);"; the ";" left inside a reference are written ",",
# as bibliometrix does on import (fix_scopus_author_separator()). The form is
# known by a piece between two ";" that is an author alone ("Lee A."), which the
# older form, with "," between authors, never has, and by references that end
# at their years. A cell of the older form, or
# a cell whose references each have one author, is left as it is. A reference
# without a year in brackets stays joined to the one after it: the form gives
# nothing else to end it by. Returns the cells, and how many were repaired.
.rf_scopus_repair <- function(references) {
  cells <- as.character(references)
  # An author alone between two ";": a name of one to five words with no comma, digit or bracket, such as
  # "Lee A.", "Beck AT." or "Baer Brian James". The older form writes "," between authors and never has one.
  lone_author <- "(?:^|;)\\s*[^,;()0-9]{1,80}\\s*;"
  # And the references of the cell end at their years: a year in brackets is followed by ";" at least as
  # often as by anything else (the last reference ends the cell). The older form puts the year in the middle.
  years <- lengths(regmatches(cells, gregexpr("\\(\\d{4}\\)", cells, perl = TRUE)))
  ends <- lengths(regmatches(cells, gregexpr("\\(\\d{4}\\)\\s*;", cells, perl = TRUE)))
  new_form <- !is.na(cells) & years > 0L & ends >= (years - 1L) / 2 & grepl(lone_author, cells, perl = TRUE)
  if (any(new_form)) {
    marked <- gsub("\\((\\d{4})\\)\\s*;\\s*", "(\\1)\r", cells[new_form], perl = TRUE)
    marked <- gsub("\\s*;\\s*", ", ", marked, perl = TRUE)
    cells[new_form] <- gsub("\r", "; ", marked, fixed = TRUE)
  }
  list(references = cells, repaired = sum(new_form))
}

# The references of every paper: `paper` (row) and `reference` (text), in order.
# A title can hold the separator ("Research; a history"), so a piece is joined
# to the one before it, and only then, when the one before opens with an
# author and has no year yet, and the piece itself has a year and opens with
# no author: the rest of an unfinished reference. Every other piece is a
# reference of its own, also one with no author ("(2020)", a web page): joining
# those onto their neighbour made one reference of two.
.rf_split <- function(references, sep = ";") {
  pieces <- strsplit(as.character(references), sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  text <- trimws(unlist(pieces, use.names = FALSE))
  keep <- !is.na(text) & nzchar(text)
  paper <- paper[keep]
  text <- text[keep]
  if (length(text) == 0L) return(data.frame(paper = integer(), reference = character()))
  author <- grepl(.rf_opens, text, perl = TRUE) | grepl(.rf_opens_dotless, text, perl = TRUE)
  dated <- grepl(.rf_dated, text, perl = TRUE)
  unfinished_before <- c(FALSE, (author & !dated)[-length(text)])
  rest <- duplicated(paper) & !author & dated & unfinished_before
  starts <- !rest
  group <- cumsum(starts)
  joined <- vapply(split(text, group), paste, character(1), collapse = "; ")
  data.frame(paper = paper[starts], reference = unname(joined), stringsAsFactors = FALSE)
}

.rf_letters <- function(text) toupper(gsub("[^\\p{L}\\p{N}]", "", text, perl = TRUE))

# The source a reference cites (a journal, mostly), in capitals, or NA when the
# reference names none that can be read (a book, a report). Three forms:
# Web of Science "SMITH J, 2001, J APPL PSYCHOL, V12, P1": the part after the year;
# older Scopus "SMITH, J., A TITLE (2001) JOURNAL, 12, PP. 1-10": the part after
# the year in brackets; current Scopus "Smith J., A title, Journal, 12, 3, pp.
# 1-10, (2001)": the part before the first number (the volume) or the pages,
# after the authors and the title. A title that holds ", " followed by a number
# can be taken for the end of a title; the source is then the wrong part.
.rf_source <- function(reference) {
  text <- trimws(as.character(reference))
  source <- rep(NA_character_, length(text))
  wos <- grepl("^[^,]+, (1[5-9]|20)[0-9]{2}, [^,]+", text, perl = TRUE)
  source[wos] <- sub("^[^,]+, (?:1[5-9]|20)[0-9]{2}, ([^,]+).*$", "\\1", text[wos], perl = TRUE)
  classic <- !wos & grepl("\\((1[5-9]|20)[0-9]{2}\\) [^,(]+,", text, perl = TRUE)
  source[classic] <- sub("^.*?\\((?:1[5-9]|20)[0-9]{2}\\) ([^,(]+),.*$", "\\1", text[classic], perl = TRUE)
  current <- !wos & !classic
  # After the authors ("Family I.," each), the parts between ", ": the title, then the source, then the numbers.
  rest <- sub("^(?:[\\p{L}][\\p{L}'’ .-]*?,? (?:\\p{Lu}\\.[ -]?)+, ?)+", "", text[current], perl = TRUE)
  parts <- strsplit(rest, ", ", fixed = TRUE)
  source[current] <- vapply(parts, \(piece) {
    numbered <- which(grepl("^(?:[0-9]+[A-Z]?|pp?\\. ?.*|Suppl.*|e[0-9]+)$", piece, perl = TRUE))[1L]
    if (is.na(numbered) || numbered < 3L) NA_character_ else piece[numbered - 1L]
  }, character(1))
  source <- toupper(trimws(gsub("[[:space:]]+", " ", source)))
  source[!is.na(source) & !nzchar(source)] <- NA_character_
  source
}

# What identifies a reference, read from its text.
.rf_parse <- function(reference) {
  # The patterns are matched without case, not on a copy of every reference in capitals: a reference is long,
  # and only the short pieces read from it are put in capitals.
  # The year is the last year in brackets with no bracket after it; a reference without one has none.
  dated <- grepl("\\((?:1[5-9]|20)[0-9]{2}\\)[^(]*$", reference, perl = TRUE)
  year <- rep(NA_integer_, length(reference))
  year[dated] <- as.integer(sub("^.*\\(((?:1[5-9]|20)[0-9]{2})\\)[^(]*$", "\\1", reference[dated], perl = TRUE))
  has_doi <- grepl("10\\.[0-9]{4,9}/", reference, perl = TRUE)
  doi <- rep(NA_character_, length(reference))
  doi[has_doi] <- toupper(sub("[.,;)]+$", "", sub("^.*?(10\\.[0-9]{4,9}/[^ ,;]+).*$", "\\1", reference[has_doi], perl = TRUE),
                              perl = TRUE))
  paged <- grepl("(?i)PP?\\. ?[A-Z]?[0-9]+", reference, perl = TRUE)
  page <- rep(NA_character_, length(reference))
  page[paged] <- toupper(sub("(?i)^.*PP?\\. ?([A-Z]?[0-9]+).*$", "\\1", reference[paged], perl = TRUE))
  # The authors lead the reference, each "Family I.,"; the first is the key.
  authors <- regmatches(reference, regexpr("^(?:[\\p{L}][\\p{L}'’ .-]*?,? (?:\\p{Lu}\\.[ -]?)+, ?)+", reference,
                                           perl = TRUE))
  led <- grepl("^(?:[\\p{L}][\\p{L}'’ .-]*?,? (?:\\p{Lu}\\.[ -]?)+, ?)+", reference, perl = TRUE)
  block <- rep("", length(reference))
  block[led] <- authors
  # "Family I." or, in older exports, "Family, I.": up to the comma after the initials.
  first_author <- trimws(ifelse(led, sub("^(.*? (?:\\p{Lu}\\.[ -]?)+),.*$", "\\1", block, perl = TRUE),
                                sub(",.*$", "", reference)))
  # The family name without its initials, dotted ("MCLEOD P.") or not ("MCLEOD P").
  family <- .rf_letters(sub(",? (?:(?:\\p{Lu}\\.[ -]?)+|\\p{Lu}{1,3})$", "", first_author, perl = TRUE))
  rest <- trimws(substr(reference, nchar(block) + 1L, nchar(reference)))
  # The text after the authors, without the year: title, source and numbers.
  # Only the start of the text is ever compared (its first 40 and 90 letters): 300 characters are read.
  body <- substr(.rf_letters(substr(sub("\\((?:1[5-9]|20)[0-9]{2}\\)[^(]*$", "", rest, perl = TRUE), 1L, 300L)), 1L, 200L)
  data.frame(reference = reference, first_author = first_author, family = family, year = year, page = page,
             doi = doi, title_start = substr(body, 1L, 40L), body = body, stringsAsFactors = FALSE)
}

# ---- which spellings are one work -------------------------------------------------

# Pairs joined into groups: every member takes the smallest index of its group.
.rf_groups <- function(n, from, to) {
  group <- seq_len(n)
  if (length(from) == 0L) return(group)
  # A label only ever points to a smaller index, so the labels form trees whose roots are the smallest
  # index of each group; jumping to the label of the label halves every path, log2(n) + 1 times at most.
  jumps <- ceiling(log2(n + 1)) + 1L
  # Each round every root takes the smallest root it is paired with (pairs written largest first, so the
  # smallest is written last and stays), then every label jumps to its root. A long chain needs about
  # log2(n) rounds: moving labels one pair at a time took a round per link (2,000 rounds for 10,000).
  hook <- \(group) {
    low <- pmin(group[from], group[to])
    high <- pmax(group[from], group[to])
    last <- order(low, decreasing = TRUE)
    group[high[last]] <- low[last]
    .bb_until(group, \(label) label[label], identical, jumps)$value
  }
  joined <- .bb_until(group, hook, \(before, after) all(after[from] == after[to]), 4L * jumps)
  if (!joined$settled) stop(sprintf("the groups of references did not settle in %d rounds", joined$passes), call. = FALSE)
  joined$value
}

# Pairs that share a key (first with every later one of the same key).
.rf_same_key <- function(key) {
  usable <- !is.na(key)
  first <- match(key, key)
  later <- which(usable & first != seq_along(key))
  data.frame(from = first[later], to = later)
}

# Similarity of every pair inside a block of references by one family name and
# year: 1 minus the Levenshtein distance over the longer length.
.rf_similar <- function(parsed, least, block_limit) {
  block <- ifelse(nzchar(parsed$family) & !is.na(parsed$year),
                  paste(substr(parsed$family, 1L, 5L), parsed$year), NA_character_)
  members <- split(which(!is.na(block)), block[!is.na(block)])
  members <- members[lengths(members) >= 2L]
  skipped <- sum(lengths(members) > block_limit)
  members <- members[lengths(members) <= block_limit]
  pairs <- lapply(members, \(rows) {
    text <- substr(parsed$body[rows], 1L, 90L)
    distance <- utils::adist(text)
    longer <- outer(nchar(text), nchar(text), pmax)
    similarity <- 1 - distance / pmax(longer, 1L)
    close <- which(similarity >= least & upper.tri(similarity), arr.ind = TRUE)
    data.frame(from = rows[close[, 1L]], to = rows[close[, 2L]], similarity = similarity[close])
  })
  found <- if (length(pairs)) do.call(rbind, pairs) else data.frame(from = integer(), to = integer(), similarity = numeric())
  rownames(found) <- NULL
  attr(found, "skipped") <- skipped
  found
}

# Every pair of distinct spellings with the evidence that they are one work.
# With the same first author, year and first page, two texts this alike are one
# work: the page is evidence of its own, so the texts need not match closely.
.rf_page_floor <- 0.7

.rf_pairs <- function(parsed, least, block_limit) {
  by_doi <- .rf_same_key(parsed$doi)
  titled <- nzchar(parsed$family) & !is.na(parsed$year) & nchar(parsed$title_start) >= 12L
  by_title <- .rf_same_key(ifelse(titled, paste(parsed$family, parsed$year, parsed$title_start), NA_character_))
  similar <- .rf_similar(parsed, min(least, .rf_page_floor), block_limit)
  # Two pages that are both written and differ may be two works, however alike
  # the titles (parts one and two, a paper and its erratum): that pair is not
  # merged by any rule but the DOI, and is left for a person.
  differ <- \(from, to) !is.na(parsed$page[from]) & !is.na(parsed$page[to]) & parsed$page[from] != parsed$page[to]
  title_conflict <- differ(by_title$from, by_title$to)
  conflicts <- by_title[title_conflict, ]
  by_title <- by_title[!title_conflict, ]
  similar <- rbind(similar, data.frame(from = conflicts$from, to = conflicts$to, similarity = rep(1, nrow(conflicts))))
  similar <- similar[!duplicated(paste(similar$from, similar$to)), ]
  pages_differ <- differ(similar$from, similar$to)
  similar$same_page <- !is.na(parsed$page[similar$from]) & !is.na(parsed$page[similar$to]) & !pages_differ
  similar$pages_differ <- pages_differ
  similar <- similar[similar$similarity >= least | similar$same_page, ]
  list(doi = by_doi, title = by_title, similar = similar, skipped = attr(similar, "skipped"))
}

.rf_check <- function(data, threshold, review, sep) {
  .bb_one_string(sep, "sep")
  one_share <- \(value) is.numeric(value) && length(value) == 1L && is.finite(value) && value > 0 && value <= 1
  if (!one_share(threshold)) .bad_input("`threshold` must be one number above 0 and at most 1")
  if (!one_share(review) || review > threshold) .bad_input("`review` must be one number above 0 and at most `threshold`")
  papers <- as_tidy(data)
  .bb_needs(papers, "references")
  papers
}

# The distinct spellings of a bibliography, parsed, with their number of citing papers.
.rf_distinct <- function(papers, sep) {
  cited <- .rf_split(papers$references, sep)
  if (nrow(cited) == 0L) .bad_input("`references` holds no reference")
  spellings <- unique(cited$reference)
  parsed <- .rf_parse(spellings)
  once <- unique(data.frame(paper = cited$paper, code = match(cited$reference, spellings)))
  parsed$papers <- tabulate(once$code, nbins = length(spellings))
  list(cited = cited, parsed = parsed, code = match(cited$reference, spellings))
}

# The form of every spelling: the spelling of its group that most papers use; the
# longest among equals.
.rf_forms <- function(parsed, group) {
  best <- order(group, -parsed$papers, -nchar(parsed$reference), parsed$reference)
  heads <- best[!duplicated(group[best])]
  parsed$reference[heads[match(group, group[heads])]]
}

# The papers with every spelling replaced by the form of its group.
.rf_apply <- function(papers, distinct, group, sep, counted, skipped = 0L) {
  parsed <- distinct$parsed
  kept <- .rf_forms(parsed, group)
  form <- unique(kept)
  cleaned <- kept[distinct$code]
  once <- !duplicated(paste(distinct$cited$paper, cleaned))
  joined <- vapply(split(cleaned[once], distinct$cited$paper[once]), paste, character(1), collapse = paste0(sep, " "))
  if (!"references_original" %in% names(papers)) papers$references_original <- papers$references
  papers$references <- NA_character_
  papers$references[as.integer(names(joined))] <- joined
  message(sprintf("references: %s spellings are %s works (%s merged: %s)",
                  format(nrow(parsed), big.mark = ","), format(length(form), big.mark = ","),
                  format(nrow(parsed) - length(form), big.mark = ","), counted))
  if (skipped > 0L) {
    message(sprintf("references: %d groups by one first author and year were too large to compare", skipped))
  }
  papers
}

#' The cited references of a bibliography, one row each
#'
#' @description
#' Lists every distinct cited reference with what identifies it, read from
#' its text, and the number of papers that cite it: the local citations.
#' After [clean_references()] a work is one row.
#'
#' @inheritParams clean_references
#' @param n Rows to return, most cited first. Default `NULL`, all of them.
#'
#' @return A `scientometrics_result`: a list holding one table, `x$frequencies`
#'   (also `get_results(x)`), one row per distinct reference:
#'   `rank`, `name` (the reference), `first_author`, `year`, `page`, `doi`,
#'   `papers` (papers citing it) and `percent_papers` (of the papers with
#'   references).
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `n` or `sep`, and when
#' there is no `references` column or it is empty.
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)",
#'          "TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020); SAQR M., NETWORKS, PLOS ONE, 5, (2019)"),
#'   PY = c(2022, 2023)
#' )
#' list_references(papers)
#' @seealso [clean_references()], [cited()]
#' @export
list_references <- function(data, n = NULL, sep = ";") {
  papers <- .rf_check(data, 1, 1, sep)
  if (!is.null(n)) .bb_whole(n, "n")
  parsed <- .rf_distinct(papers, sep)$parsed
  citing <- sum(!is.na(papers$references) & nzchar(papers$references))
  parsed <- parsed[order(-parsed$papers, parsed$reference), ]
  table <- data.frame(rank = rank(-parsed$papers, ties.method = "min"), name = parsed$reference,
                      first_author = parsed$first_author, year = parsed$year, page = parsed$page, doi = parsed$doi,
                      papers = parsed$papers, percent_papers = 100 * parsed$papers / citing, stringsAsFactors = FALSE)
  shown <- if (is.null(n)) table else utils::head(table, n)
  .bb_result(shown, "top", "references",
             sprintf("Cited references: %s of %s, cited by %s papers", format(nrow(shown), big.mark = ","),
                     format(nrow(table), big.mark = ","), format(citing, big.mark = ",")))
}

.rf_read_sheet <- function(path) {
  if (!file.exists(path)) .bad_input(sprintf("no file at %s", path))
  if (grepl("\\.csv$", path, ignore.case = TRUE)) return(utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE))
  if (!grepl("\\.xlsx$", path, ignore.case = TRUE)) .bad_input("`decisions` must be an .xlsx or .csv file")
  .bb_needs_package("readxl", "reading an .xlsx sheet")
  as.data.frame(readxl::read_excel(path, col_types = "text"))
}
