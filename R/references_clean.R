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
.rf_opens <- "^[\\p{L}][\\p{L}'\u2019 .-]*?,? (?:\\p{Lu}\\.[ -]?)+,"
.rf_opens_dotless <- "^[\\p{L}][\\p{L}'\u2019 .-]*? \\p{Lu}{1,3},"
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
# It rewrites a whole cell, so it runs where the format is known: in the readers of Scopus exports. .ct_split()
# joins an author alone to its reference on local evidence only.
.rf_scopus_repair <- function(references) {
  cells <- as.character(references)
  # An author alone between two ";": a name of one to five words with no comma, digit or bracket, such as
  # "Lee A.", "Beck AT." or "Baer Brian James". The older form writes "," between authors and never has one.
  lone_author <- "(?:^|;)\\s*[^,;()0-9]{1,80}\\s*;"
  # And the references of the cell end at their years: a year in brackets is followed by ";" at least as
  # often as by anything else (the last reference ends the cell). The older form puts the year in the middle.
  # Count years only in possible new-style cells. Keep match lists bounded
  # even when every record holds dozens of references.
  possible <- which(grepl(lone_author, cells, perl = TRUE))
  new_form <- logical(length(cells))
  if (length(possible)) {
    for (i in seq.int(1L, length(possible), by = 10000L)) {
      at <- possible[i:min(i + 9999L, length(possible))]
      count <- \(pattern) {
        hits <- gregexpr(pattern, cells[at], perl = TRUE)
        lengths(hits) - (vapply(hits, '[', integer(1), 1L) < 0L)
      }
      years <- count("\\(\\d{4}\\)")
      ends <- count("\\(\\d{4}\\)\\s*;")
      new_form[at] <- years > 0L & ends >= (years - 1L) / 2
    }
  }
  if (any(new_form)) {
    marked <- gsub("\\((\\d{4})\\)\\s*;\\s*", "(\\1)\r", cells[new_form], perl = TRUE)
    marked <- gsub("\\s*;\\s*", ", ", marked, perl = TRUE)
    cells[new_form] <- gsub("\r", "; ", marked, fixed = TRUE)
  }
  list(references = cells, repaired = sum(new_form))
}

# The references of every paper: `paper` (row) and `reference` (text), in order. Read as .ct_split() reads
# them, with its two repairs of a ";" inside a reference (a title holding the separator, a Vancouver year and
# volume), so that every verb cuts a list the same way.
.rf_split <- function(references, sep = ";") .ct_split(references, sep)

.rf_letters <- function(text) toupper(gsub("[^\\p{L}\\p{N}]", "", text, perl = TRUE))

# The source a reference cites (a journal, mostly), in capitals, or NA when the
# reference names none that can be read (a book, a report). Three forms:
# Web of Science "SMITH J, 2001, J APPL PSYCHOL, V12, P1": the part after the year;
# older Scopus "SMITH, J., A TITLE (2001) JOURNAL, 12, PP. 1-10": the part after
# the year in brackets; current Scopus "Smith J., A title, Journal, 12, 3, pp.
# 1-10, (2001)": the part before the first number (the volume) or the pages ("pp."
# or "PP.", any case), after the authors and the title. A title that holds ", "
# followed by a number can be taken for the end of a title; the source is then the
# wrong part. A current Scopus reference with no number names no source that can be
# read with certainty: "Smith J., A title, Journal of Learning Analytics, (2025)"
# does, "Bransford J., How people learn: Brain, mind, experience, and school,
# (1999)" does not. With `unnumbered = TRUE`, the part before the year that ends
# such a reference is returned for it, as a candidate, when the reference is exactly
# title, source and year after its authors: .ct_sources() takes it when it is a source
# other references name with their numbers.
.rf_source <- function(reference, unnumbered = FALSE) {
  text <- trimws(as.character(reference))
  source <- rep(NA_character_, length(text))
  # The Web of Science form, also with no author ("2019, NATURE, V1, P5").
  wos <- grepl("^(?:[^,]+, )?(1[5-9]|20)[0-9]{2}, [^,]+", text, perl = TRUE)
  source[wos] <- sub("^(?:[^,]+, )?(?:1[5-9]|20)[0-9]{2}, ([^,]+).*$", "\\1", text[wos], perl = TRUE)
  classic <- !wos & grepl("\\((1[5-9]|20)[0-9]{2}\\) [^,(]+,", text, perl = TRUE)
  source[classic] <- sub("^.*?\\((?:1[5-9]|20)[0-9]{2}\\) ([^,(]+),.*$", "\\1", text[classic], perl = TRUE)
  # Vancouver: "Title. Urol Oncol. 2019;37(11):818-825.": the part before the year, after the title.
  vancouver <- !wos & !classic & grepl("[.] [^.]+[.] (?:1[5-9]|20)[0-9]{2}(?: [A-Z][a-z]{2}[^;,:]*)?[;,:]", text, perl = TRUE)
  source[vancouver] <- sub("^.*?[.] ([^.]+)[.] (?:1[5-9]|20)[0-9]{2}(?: [A-Z][a-z]{2}[^;,:]*)?[;,:].*$", "\\1", text[vancouver],
                           perl = TRUE)
  current <- !wos & !classic & !vancouver
  # After the authors ("Family I.," each), the parts between ", ": the title, then the source, then the numbers.
  rest <- sub("^(?:[\\p{L}][\\p{L}'\u2019 .-]*?,? (?:\\p{Lu}\\.[ -]?)+, ?)+", "", text[current], perl = TRUE)
  parts <- strsplit(rest, ", ", fixed = TRUE)
  source[current] <- vapply(parts, \(piece) {
    numbered <- which(grepl("^(?:[0-9]+[A-Z]?|(?i:pp?)\\. ?.*|(?i:suppl).*|e[0-9]+)$", piece, perl = TRUE))[1L]
    # No volume and no pages: the part before a year in brackets that ends the reference, a candidate only.
    # Only as title, source and year, nothing more: "Jones A., Handbook, lessons from, Journal X, (2001)" (a book
    # whose title holds a comma) names no source this way.
    if (unnumbered && is.na(numbered) && length(piece) == 3L && grepl("^\\((?:1[5-9]|20)[0-9]{2}\\)$", piece[length(piece)], perl = TRUE)) {
      numbered <- length(piece)
    }
    if (is.na(numbered) || numbered < 3L) NA_character_ else piece[numbered - 1L]
  }, character(1))
  source <- toupper(trimws(gsub("[[:space:]]+", " ", source)))
  source[!is.na(source) & !nzchar(source)] <- NA_character_
  source
}

# The sources of references as reference_ranking(field = "source") and paper_novelty() read them, one per
# reference, in capitals, NA when none can be read: .rf_source(), a source read with no letter ("123", "(")
# taken as no source, and a reference with no volume and no pages ("Smith J., A title, Journal of Learning
# Analytics, (2025)") given the part before its year when that part is, by .cr_source_key(), a source that
# a reference with its numbers names. A source is compared by .cr_source_key().
.ct_sources <- function(reference) {
  source <- .rf_source(reference)
  key <- .cr_source_key(source)
  source[is.na(source) | !nzchar(key)] <- NA_character_
  open <- which(is.na(source))
  guess <- .rf_source(reference[open], unnumbered = TRUE)
  known <- !is.na(guess) & .cr_source_key(guess) %in% key[!is.na(source)]
  source[open[known]] <- guess[known]
  source
}

# The date detail a Vancouver year may carry: a month (or two) and a day, in any case.
.rf_vancouver_date <- "(?: [A-Za-z]{3}(?:-[A-Za-z]{3})?(?: [0-9]{1,2})?)?"

# The Web of Science form of a reference: "BROWN T, 2018, J EDUC RES, V10, P55, DOI 10.1/X". The year is
# the second piece between commas, or the first when the reference names no author ("2019, NATURE, V1").
# The readers of this package write references from Dimensions and Crossref in the same form.
.rf_wos_form <- "^(?:[^,()]*, )?(?:1[5-9]|20)[0-9]{2}(?:,|$)"

# What identifies a reference, read from its text. Four forms are read: Scopus (the year in brackets at the
# end, "Lee A., Title, J, 1, pp. 1-9, (2001)", or in the middle in older exports), Web of Science
# ("LEE A, 2001, J, V1, P1, DOI 10.1/X"), and, for references a database gives as free text, APA
# ("Lee, A. (2001). Title. J, 1(2), 1-9.") and Vancouver ("Lee A. Title. J. 2001;1(2):1-9."). What each
# form gives:
#   year:   all four.
#   page:   Scopus ("pp. 1-9", any case), Web of Science ("P1", "p1"), APA (after volume and issue), Vancouver
#           (after the ":").
#   volume: Web of Science only ("V1", "v1"), the one form that marks it as a volume.
#   first author and family: Scopus and Web of Science (up to the first comma), APA ("Lee, A."), Vancouver
#           ("Lee A").
#   title_start and body: the text after the authors (after the year in APA, after the authors' stop in
#           Vancouver), without a final year in brackets; after the year in Web of Science (source, volume,
#           page). Letters and digits only, capitals.
#   doi:    any form that writes one; signs after it and an unopened ")" are not part of it.
.rf_dates <- function(reference) {
  # The patterns are matched without case, not on a copy of every reference in capitals: a reference is long,
  # and only the short pieces read from it are put in capitals.
  year <- rep(NA_integer_, length(reference))
  wos <- grepl(.rf_wos_form, reference, perl = TRUE)
  year[wos] <- as.integer(sub("^(?:[^,()]*, )?((?:1[5-9]|20)[0-9]{2})(?:,.*)?$", "\\1", reference[wos], perl = TRUE))
  if (all(wos)) return(list(year = year, wos = wos, vancouver = rep(FALSE, length(year))))
  # Scopus: the last year in brackets with no bracket after it.
  dated <- !wos & grepl("\\((?:1[5-9]|20)[0-9]{2}\\)[^(]*$", reference, perl = TRUE)
  year[dated] <- as.integer(sub("^.*\\(((?:1[5-9]|20)[0-9]{2})\\)[^(]*$", "\\1", reference[dated], perl = TRUE))
  # APA, and Scopus with a bracket after the year ("J, 12 (3), pp."): the first year in brackets.
  apa <- is.na(year) & grepl("\\((?:1[5-9]|20)[0-9]{2}[a-z]?\\)", reference, perl = TRUE)
  year[apa] <- as.integer(sub("^.*?\\(((?:1[5-9]|20)[0-9]{2})[a-z]?\\).*$", "\\1", reference[apa], perl = TRUE))
  # Vancouver: the year after a full stop, before the volume (";"), the pages (":") or the end (".").
  # A list of references cannot hold ";", so the readers write it ","  ("2001,12(3):1-9") in a reference.
  # The date may hold a month and a day, in any case ("2001 Jan", "2001 JAN 5", "2001 Jan-Feb").
  vancouver_year <- paste0("(?:^|[.;:] )((?:1[5-9]|20)[0-9]{2})", .rf_vancouver_date, "[;,:.]")
  vancouver <- is.na(year) & grepl(vancouver_year, reference, perl = TRUE)
  year[vancouver] <- as.integer(sub(paste0("^.*?", vancouver_year, ".*$"), "\\1", reference[vancouver], perl = TRUE))
  list(year = year, wos = wos, vancouver = vancouver)
}

.rf_dois <- function(reference) {
  has_doi <- grepl("10\\.[0-9]{4,9}/", reference, perl = TRUE)
  doi <- rep(NA_character_, length(reference))
  # Web of Science writes two DOIs of one work in brackets ("DOI [10.1/A, 10.2/B]"): the first is read.
  # The DOI token runs to a space or a comma: a ";" inside it ("...3.0.CO;2-O") is kept, one at its end is not.
  doi[has_doi] <- toupper(.rf_doi_signs(.rf_doi_end(sub("^.*?(10\\.[0-9]{4,9}/[^\\s,]+).*$", "\\1", reference[has_doi], perl = TRUE))))
  doi
}

.rf_parse <- function(reference) {
  if (length(reference) > .rr_lot) {
    parts <- lapply(seq.int(1L, length(reference), by = .rr_lot), \(i) {
      .rf_parse(reference[i:min(i + .rr_lot - 1L, length(reference))])
    })
    return(.bb_stack_frames(parts))
  }
  dates <- .rf_dates(reference)
  year <- dates$year
  wos <- dates$wos
  vancouver <- dates$vancouver
  doi <- .rf_dois(reference)
  paged <- !wos & grepl("(?i)PP?\\. ?[A-Z]?[0-9]+", reference, perl = TRUE)
  page <- rep(NA_character_, length(reference))
  page[paged] <- toupper(sub("(?i)^.*PP?\\. ?([A-Z]?[0-9]+).*$", "\\1", reference[paged], perl = TRUE))
  # Web of Science: the page is a piece "P55" (or "PE1234", an electronic page), the volume a piece "V10"; the
  # tags are read in any case ("v10, p55").
  wos_page <- wos & grepl("(?i), P[A-Z]?[0-9][A-Z0-9]*(?:,|$)", reference, perl = TRUE)
  page[wos_page] <- toupper(sub("(?i)^.*?, P([A-Z]?[0-9][A-Z0-9]*)(?:,.*)?$", "\\1", reference[wos_page], perl = TRUE))
  # Vancouver: the first page after the volume ("2001;12(3):179-211").
  # Vancouver: the first page after the date and the volume, or after the date alone ("2001;12(3):179-211",
  # "2001 Jan 5;1(2):1-9", "2001:1-9").
  vancouver_page_form <- paste0("^.*?(?:1[5-9]|20)[0-9]{2}", .rf_vancouver_date, "(?:[;,][^;,:]*)?: ?([A-Za-z]?[0-9]+).*$")
  vancouver_page <- vancouver & is.na(page) & grepl(vancouver_page_form, reference, perl = TRUE)
  page[vancouver_page] <- toupper(sub(vancouver_page_form, "\\1", reference[vancouver_page],
                                      perl = TRUE))
  # APA: the first page after the volume and issue, after the year in brackets ("(2001). Title. J, 12(3), 1-9.").
  apa_page_form <- "^.*?\\((?:1[5-9]|20)[0-9]{2}[a-z]?\\)\\..*?, [0-9]+[A-Za-z]?(?: ?\\([^)]*\\))?, ([A-Za-z]?[0-9]+)(?:[-\u2013][A-Za-z]?[0-9]+)?\\.?(?: .*)?$"
  # The APA form: authors, then the year in brackets and a stop ("Lee, A. (2001). ").
  apa_form <- !wos & grepl("^[^()]*\\((?:1[5-9]|20)[0-9]{2}[a-z]?\\)\\. ", reference, perl = TRUE)
  apa_page <- apa_form & is.na(page) & grepl(apa_page_form, reference, perl = TRUE)
  page[apa_page] <- toupper(sub(apa_page_form, "\\1", reference[apa_page], perl = TRUE))
  # The volume is read only where the reference marks it as one, as Web of Science does ("V10"): the other forms
  # write it as a bare number that cannot always be told from an issue or an article number.
  volume <- rep(NA_character_, length(reference))
  wos_volume <- wos & grepl("(?i), V[0-9][A-Za-z0-9-]*(?:,|$)", reference, perl = TRUE)
  volume[wos_volume] <- toupper(sub("(?i)^.*?, V([0-9][A-Za-z0-9-]*)(?:,.*)?$", "\\1", reference[wos_volume], perl = TRUE))
  # The authors lead the reference, each "Family I.,"; the first is the key.
  author_end <- regexpr("^(?:[\\p{L}][\\p{L}'\u2019 .-]*?,? (?:\\p{Lu}\\.[ -]?)+, ?)+", reference, perl = TRUE)
  authors <- regmatches(reference, author_end)
  led <- !is.na(author_end) & author_end > 0L
  block <- rep("", length(reference))
  block[led] <- authors
  # "Family I." or, in older exports, "Family, I.": up to the comma after the initials.
  first_author <- trimws(ifelse(led, sub("^(.*? (?:\\p{Lu}\\.[ -]?)+),.*$", "\\1", block, perl = TRUE),
                                sub(",.*$", "", reference)))
  # A Web of Science reference that opens with its year names no author.
  year_first <- wos & grepl("^(?:1[5-9]|20)[0-9]{2}(?:,|$)", reference, perl = TRUE)
  first_author[year_first] <- ""
  # Vancouver: "Ajzen I, Fishbein M. Title." or "Ajzen I. Title.": the name before the first "," or ".".
  vancouver_author <- vancouver & !led & grepl("^\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3}[.,]", reference, perl = TRUE)
  first_author[vancouver_author] <- sub("^(\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3})[.,].*$", "\\1", reference[vancouver_author],
                                        perl = TRUE)
  # The family name without its initials, dotted ("MCLEOD P.") or not ("MCLEOD P").
  # A Web of Science reference written in lower case ("smith j, 2000, journal, v2, p1") has its initials in lower
  # case too: the last word of one to three letters.
  # A Web of Science reference with its initials in lower case ("smith j", "Lee a, 2001, ..."): the last word of one
  # to three lower-case letters is the initials, whatever the case of the family name.
  lower_wos <- wos & grepl("\\S\\s+\\p{Ll}{1,3}\\.?$", first_author, perl = TRUE)
  first_author[lower_wos] <- sub("^(.*\\S)\\s+(\\p{Ll}{1,3})\\.?$", "\\1 \\U\\2", first_author[lower_wos], perl = TRUE)
  family <- .rf_letters(sub(",? (?:(?:\\p{Lu}\\.[ -]?)+|\\p{Lu}{1,3})$", "", first_author, perl = TRUE))
  # APA and Vancouver authors end otherwise: APA at the year in brackets and its stop ("Lee, A., & Kim, B.
  # (2001). "), Vancouver at the first stop after the names ("Lee A, Kim B. "). What follows is the title.
  apa_authors <- apa_form
  block[apa_authors] <- sub("^([^()]*\\((?:1[5-9]|20)[0-9]{2}[a-z]?\\)\\. ).*$", "\\1", reference[apa_authors], perl = TRUE)
  vancouver_names <- "^((?:\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3}, )*\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3}(?:,? et al)?\\. ).*$"
  vancouver_authors <- vancouver_author & grepl(vancouver_names, reference, perl = TRUE)
  block[vancouver_authors] <- sub(vancouver_names, "\\1", reference[vancouver_authors], perl = TRUE)
  rest <- trimws(substr(reference, nchar(block) + 1L, nchar(reference)))
  # The text after the authors, without the year: title, source and numbers. In the Web of Science form, the
  # text after the year: source, volume, page.
  rest[wos] <- sub("^(?:[^,()]*, )?(?:1[5-9]|20)[0-9]{2},? ?", "", reference[wos], perl = TRUE)
  # Only the start of the text is ever compared (its first 40 and 90 letters): 300 characters are read.
  body <- substr(.rf_letters(substr(sub("\\((?:1[5-9]|20)[0-9]{2}\\)[^(]*$", "", rest, perl = TRUE), 1L, 300L)), 1L, 200L)
  data.frame(reference = reference, first_author = first_author, family = family, year = year, page = page,
             volume = volume, doi = doi, title_start = substr(body, 1L, 40L), body = body, stringsAsFactors = FALSE)
}

# The end of a DOI read from a reference: the signs that follow it in the text (a full stop, a comma, the "]"
# of a Web of Science list) are not part of it, nor is a ")" that closes a bracket the DOI did not open;
# a balanced one is ("10.1016/0749-5978(91)90020-T", "10.1234/foo(bar)").
# A DOI as written in a reference by reference_resolve(): the signs that part references and their fields are
# written as their codes ("%3B" for ";", "%2C" for ","), and read back here as the signs.
.rf_doi_signs <- function(doi) {
  gsub("%2C", ",", gsub("%3B", ";", doi, ignore.case = TRUE), ignore.case = TRUE)
}

# One reference as a list of references can hold it: a ";" would part it in two, so it is written ",". Inside a DOI
# (the old Wiley form, "...3.0.CO;2-O") it is written "%3B", from which .rf_doi_signs() reads the DOI back whole.
.rf_whole <- function(reference) {
  inside <- !is.na(reference) & grepl(";", reference, fixed = TRUE)
  if (!any(inside)) return(reference)
  # The DOI runs to a space or a comma, as .rf_parse() reads it; a ";" that ends it is not part of it.
  in_doi <- gregexpr("10\\.[0-9]{4,9}/[^\\s,]*[^\\s,;]", reference[inside], perl = TRUE)
  regmatches(reference[inside], in_doi) <- lapply(regmatches(reference[inside], in_doi), gsub, pattern = ";",
                                                  replacement = "%3B", fixed = TRUE)
  reference[inside] <- gsub(";", ",", reference[inside], fixed = TRUE)
  reference
}

.rf_doi_end <- function(doi) {
  trim <- \(d) {
    d <- sub("[].,;]+$", "", d, perl = TRUE)
    opened <- lengths(regmatches(d, gregexpr("(", d, fixed = TRUE)))
    closed <- lengths(regmatches(d, gregexpr(")", d, fixed = TRUE)))
    open_end <- endsWith(d, ")") & closed > opened
    d[open_end] <- sub("\\)$", "", d[open_end], perl = TRUE)
    d
  }
  # Three rounds take off a sign, a bracket, and a sign before it (".)." at most) without a loop.
  Reduce(\(d, round) trim(d), seq_len(3L), as.character(doi))
}

# ---- references that point to a paper of the data, without a title -------------------

# The identifier a reference is, or states, in one form for both sides: an OpenAlex work ("W2162700863", also as
# its address), a Lens ID ("000-111-222-333-444"), a Dimensions publication ID ("pub.1036213147"), or a PubMed ID
# stated in it ("PMID 31542275", "PMID:31542275", "pmid 31542275"). NA for any other text, a bare number
# included: it cannot be told from a page or a year.
.ct_identifier <- function(text) {
  text <- trimws(as.character(text))
  id <- rep(NA_character_, length(text))
  openalex <- !is.na(text) & grepl("^(?:https?://(?:www\\.)?openalex\\.org/)?W[0-9]{4,}$", text, perl = TRUE, ignore.case = TRUE)
  id[openalex] <- toupper(sub("^.*/", "", text[openalex]))
  own_form <- !is.na(text) & (grepl("^[0-9]{3}-[0-9]{3}-[0-9]{3}-[0-9]{3}-[0-9]{3}$", text) | grepl("^pub\\.[0-9]+$", text))
  id[own_form] <- text[own_form]
  pmid <- is.na(id) & !is.na(text) & grepl("(?i)\\bPMID:? ?[0-9]+", text, perl = TRUE)
  id[pmid] <- paste0("PMID", sub("(?i)^.*?\\bPMID:? ?([0-9]+).*$", "\\1", text[pmid], perl = TRUE))
  id
}

# A source name for comparing: letters and digits in capitals, without a leading "The".
.ct_source_key <- function(name) .rf_letters(sub("^the[[:space:]]+", "", ifelse(is.na(name), "", name), ignore.case = TRUE))

# The words of a source name that an abbreviation keeps: capitals, accents folded, without "and", "of", "the",
# "in", "for", "on", "&" ("Computers in Human Behavior" is COMPUTERS HUMAN BEHAVIOR).
.ct_source_words <- function(name) {
  words <- strsplit(.ct_key(name), " ", fixed = TRUE)
  lapply(words, \(w) w[nzchar(w) & !w %in% c("AND", "OF", "THE", "IN", "FOR", "ON", "A", "AN", "DE", "LA", "DES", "UND")])
}

# Two source names that are one source: the same letters; one the start of the other when the shorter has 12
# letters or more (Web of Science cuts the source of a reference at 20 characters: "SELF EFFICACY EXERCI"); or
# one the abbreviation of the other, word by word ("COMPUT HUM BEHAV", "Internet High. Educ." for "The Internet
# and Higher Education"): as many words, each the start of the other's word at its place.
.ct_same_source <- function(a, b, a_words = NULL, b_words = NULL) {
  usable <- nzchar(a) & nzchar(b)
  shorter <- pmin(nchar(a), nchar(b))
  same <- usable & (a == b | (shorter >= 12L & (startsWith(a, b) | startsWith(b, a))))
  if (is.null(a_words) || is.null(b_words)) return(same)
  abbreviated <- usable & !same & lengths(a_words) == lengths(b_words) & lengths(a_words) >= 2L
  tried <- which(abbreviated)
  abbreviated[tried] <- vapply(tried, \(i) all(startsWith(a_words[[i]], b_words[[i]]) | startsWith(b_words[[i]], a_words[[i]])),
                               logical(1))
  same | abbreviated
}

# References written without a title ("BROWN T, 2018, J EDUC RES, V10, P55") matched to the papers of the data:
# the same year and the same first page (or, when the reference states no page, the same volume), then the same
# source, the volume and the page that both state equal, and the same first author when the reference names one.
# A reference that names no author is matched only by its page; a reference and a paper whose DOIs differ are not
# matched.
# The source of a paper is compared under each name the data gives it: the journal, its ISO abbreviation and its
# Web of Science abbreviation. Returns pairs of a distinct reference (`spelling`) and a paper (`paper`).
.ct_by_source <- function(open, spellings, data, first_of, paper_family, paper_year, pairs_of) {
  if (length(open) == 0L) return(data.frame(spelling = integer(), paper = integer()))
  text <- spellings[open]
  parsed <- .rf_parse(text)
  page_of <- \(value) toupper(sub("^[[:space:]]*[Pp]?([A-Za-z]?[0-9]+).*$", "\\1", value))
  paper_page <- first_of(c("page_start", "BP"))
  from_pages <- is.na(paper_page) | !nzchar(paper_page)
  paper_page[from_pages] <- first_of(c("pages", "PP"))[from_pages]
  paper_page <- ifelse(grepl("[0-9]", paper_page), page_of(paper_page), NA_character_)
  paper_number <- first_of(c("article_number", "AR"))
  paper_number <- ifelse(grepl("[0-9]", paper_number), page_of(paper_number), NA_character_)
  paper_volume <- toupper(trimws(first_of(c("volume", "VL"))))
  year_key <- \(year, kind, value) ifelse(is.na(year) | is.na(value) | !nzchar(value), NA_character_, paste(year, kind, value))
  paged <- !is.na(parsed$page)
  candidate <- rbind(
    pairs_of(open, year_key(parsed$year, "P", parsed$page), year_key(paper_year, "P", paper_page)),
    pairs_of(open, year_key(parsed$year, "P", parsed$page), year_key(paper_year, "P", paper_number)),
    pairs_of(open[!paged], year_key(parsed$year[!paged], "V", parsed$volume[!paged]), year_key(paper_year, "V", paper_volume)))
  candidate <- candidate[.bb_first_pairs(candidate$spelling, candidate$paper, nrow(data)), , drop = FALSE]
  if (nrow(candidate) == 0L) return(candidate)
  at <- match(candidate$spelling, open)
  source_text <- .rf_source(text)[at]
  reference_source <- .ct_source_key(source_text)
  reference_words <- .ct_source_words(source_text)
  same_source <- Reduce(`|`, lapply(list(c("journal", "SO"), c("journal_short", "JI"), c("journal_j9", "J9")), \(tags) {
    name <- first_of(tags)[candidate$paper]
    .ct_same_source(reference_source, .ct_source_key(name), reference_words, .ct_source_words(name))
  }))
  differ <- \(a, b) !is.na(a) & !is.na(b) & nzchar(a) & nzchar(b) & a != b
  volume_agrees <- !differ(parsed$volume[at], paper_volume[candidate$paper])
  page_agrees <- !(differ(parsed$page[at], paper_page[candidate$paper]) & differ(parsed$page[at], paper_number[candidate$paper]))
  # The author is compared when the reference names one ("[Anonymous]" names none).
  named <- nzchar(parsed$family[at]) & parsed$family[at] != "ANONYMOUS"
  author_agrees <- !named | .ct_reference_family(text[at]) == paper_family[candidate$paper]
  # A reference with neither an author nor a page names an issue, not a paper: it is not matched.
  enough <- named | !is.na(parsed$page[at])
  # Two DOIs that differ are two works, whatever else agrees.
  doi_agrees <- !.ct_doi_conflict(.ct_doi(parsed$doi[at]), .ct_doi(first_of(c("doi", "DI")))[candidate$paper])
  candidate[same_source & volume_agrees & page_agrees & author_agrees & enough & doi_agrees, , drop = FALSE]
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
.rf_similar <- function(parsed, least, block_limit, progress = .bb_progress("reference_clean", FALSE)) {
  block <- ifelse(nzchar(parsed$family) & !is.na(parsed$year),
                  paste(substr(parsed$family, 1L, 5L), parsed$year), NA_character_)
  members <- split(which(!is.na(block)), block[!is.na(block)])
  members <- members[lengths(members) >= 2L]
  skipped <- sum(lengths(members) > block_limit)
  members <- members[lengths(members) <= block_limit]
  pairs <- .bb_each(members, \(rows) {
    text <- substr(parsed$body[rows], 1L, 90L)
    distance <- utils::adist(text)
    longer <- outer(nchar(text), nchar(text), pmax)
    similarity <- 1 - distance / pmax(longer, 1L)
    close <- which(similarity >= least & upper.tri(similarity), arr.ind = TRUE)
    data.frame(from = rows[close[, 1L]], to = rows[close[, 2L]], similarity = similarity[close])
  }, progress, unit = "groups of one author and year", name = "similar spellings")
  found <- if (length(pairs)) do.call(rbind, pairs) else data.frame(from = integer(), to = integer(), similarity = numeric())
  rownames(found) <- NULL
  attr(found, "skipped") <- skipped
  found
}

# Every pair of distinct spellings with the evidence that they are one work.
# With the same first author, year and first page, two texts this alike are one
# work: the page is evidence of its own, so the texts need not match closely.
.rf_page_floor <- 0.7

.rf_pairs <- function(parsed, least, block_limit, progress = .bb_progress("reference_clean", FALSE)) {
  by_doi <- .rf_same_key(parsed$doi)
  titled <- nzchar(parsed$family) & !is.na(parsed$year) & nchar(parsed$title_start) >= 12L
  by_title <- .rf_same_key(ifelse(titled, paste(parsed$family, parsed$year, parsed$title_start), NA_character_))
  similar <- .rf_similar(parsed, min(least, .rf_page_floor), block_limit, progress)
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
  papers <- data_tidy(data)
  .bb_needs(papers, "references")
  papers
}

# The distinct spellings of a bibliography, parsed, with their number of citing papers.
.rf_distinct <- function(papers, sep) {
  # From a table of references (reference_read(), reference_extract()) the pairs of paper and reference are there.
  cited <- if (.rf_is_table(papers)) unclass(papers)$references[c("paper", "reference")] else .rf_split(papers$references, sep)
  if (nrow(cited) == 0L) .bad_input("`references` holds no reference")
  spellings <- unique(cited$reference)
  parsed <- .rf_parse(spellings)
  code <- match(cited$reference, spellings)
  parsed$papers <- tabulate(code[.bb_first_pairs(cited$paper, code, length(spellings))], nbins = length(spellings))
  list(cited = cited, parsed = parsed, code = code)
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
  said <- \() {
    message(sprintf("references: %s spellings are %s works (%s merged: %s)",
                    format(nrow(parsed), big.mark = ","), format(length(form), big.mark = ","),
                    format(nrow(parsed) - length(form), big.mark = ","), counted))
    if (isTRUE(skipped > 0L)) {
      message(sprintf("references: %d groups by one first author and year were too large to compare", skipped))
    }
  }
  # A table: each row takes the form of its work, and the keys are made again from the forms.
  if (.rf_is_table(papers)) {
    said()
    return(.rf_rewritten(papers, cleaned, "reference_clean"))
  }
  once <- .bb_first_pairs(distinct$cited$paper, match(kept, form)[distinct$code], length(form))
  if (!"references_original" %in% names(papers)) papers$references_original <- papers$references
  papers$references <- .rd_collect(distinct$cited$paper[once], cleaned[once], nrow(papers), paste0(sep, " "))
  said()
  papers
}

#' List the cited references of a bibliography with the papers citing each
#'
#' `reference_list()` lists every distinct cited reference of the
#' bibliography, what identifies it (first author, year, first page, DOI),
#' and the number of papers that cite it: its local citations. It answers
#' which works the field cites most, and shows how each reference was read.
#' Each spelling is a row, so a work cited in several spellings is several
#' rows until [reference_clean()] has given it one form.
#'
#' A reference is read as [reference_clean()] reads it, and a paper that
#' cites one spelling twice counts once. The share of a reference is its
#' papers over the papers that have references, times 100.
#'
#' @inheritParams reference_clean
#' @param data A bibliography ([data_tidy()], [data_read()]) or a
#'   bibliometrix data frame, one row per paper. Or the table of
#'   [reference_read()] or [reference_extract()], for a corpus read without
#'   its references: the same list, with a work cited twice in one paper
#'   counted once.
#' @param n How many references to return, the most cited first: a whole number
#'   of 1 or more, or `Inf` or `"all"` for every one. Default 20.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `scientometrics_result` holding one table,
#'   `get_results(x, "frequencies")`, with one row per distinct spelling of a
#'   reference, the most cited first (then in the order of the alphabet):
#'   `rank` (1 for the most cited; tied references share the lowest rank),
#'   `name` (the reference as written), `first_author` (as written, such as
#'   `TEDRE M.`), `year`, `page` (the first page, `NA` when not written),
#'   `doi` (in capitals, `NA` when not written), `papers` (the papers citing
#'   it) and `percent_papers` (of the papers with references). The printed
#'   title counts the references shown, all of them and the citing papers.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   papers, when it has no `references` column or no reference in it, for
#'   an `n` that is not a whole number of at least 1, and for a `sep` that is
#'   not one non-empty string.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   references = c("TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)",
#'                  paste("TEDRE M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020);",
#'                        "SAQR M., NETWORKS, PLOS ONE, 5, (2019), 10.1371/journal.pone.0001"),
#'                  NA),
#'   year = c(2022, 2023, 2024)
#' ))
#' # Two papers have references: Tedre is cited by both (100%), Saqr by one.
#' cited <- reference_list(papers)
#' cited
#' get_results(cited, "frequencies")
#' reference_list(papers, n = 1)
#' @seealso [reference_clean()] to give each work one form; [citation_ranking()].
#' @export
reference_list <- function(data, n = 20, sep = ";") {
  from_table <- .rf_is_table(data)
  if (from_table) .bb_one_string(sep, "sep")
  papers <- if (from_table) data else .rf_check(data, 1, 1, sep)
  n <- .bb_n(n %||% Inf)
  if (from_table) {
    long <- unclass(data)$references
    spellings <- unique(long$reference)
    code <- match(long$reference, spellings)
    once <- .bb_first_pairs(long$paper, code, length(spellings))
    frequency <- tabulate(code[once], nbins = length(spellings))
    citing <- length(unique(long$paper))
  } else {
    counts <- .ct_counts(papers$references, sep)
    spellings <- counts$reference
    frequency <- counts$papers
    citing <- counts$citing
  }
  # The parser is needed for the displayed spellings alone.
  # Locale collation is needed only within the retained frequency levels.
  candidates <- seq_along(frequency)
  if (n < length(frequency)) {
    threshold <- -sort.int(-frequency, partial = n)[n]
    candidates <- which(frequency >= threshold)
  }
  take <- candidates[.bb_head(order(-frequency[candidates], spellings[candidates]), n)]
  parsed <- .rf_parse(spellings[take])
  parsed$papers <- frequency[take]
  table <- data.frame(rank = rank(-parsed$papers, ties.method = "min"), name = parsed$reference,
                      first_author = parsed$first_author, year = parsed$year, page = parsed$page, doi = parsed$doi,
                      papers = parsed$papers, percent_papers = 100 * parsed$papers / citing, stringsAsFactors = FALSE)
  shown <- .bb_head(table, n)
  .bb_result(shown, "top", "references",
             sprintf("Cited references: %s of %s, cited by %s papers", format(nrow(shown), big.mark = ","),
                     format(length(spellings), big.mark = ","), format(citing, big.mark = ",")), ranking = TRUE)
}

.rf_read_sheet <- function(path) {
  if (!file.exists(path)) .bad_input(sprintf("no file at %s", path))
  if (grepl("\\.csv$", path, ignore.case = TRUE)) return(.kr_read_csv(path))
  if (!grepl("\\.xlsx$", path, ignore.case = TRUE)) .bad_input("`decisions` must be an .xlsx or .csv file")
  .bb_needs_package("readxl", "reading an .xlsx sheet")
  as.data.frame(readxl::read_excel(path, col_types = "text"))
}
