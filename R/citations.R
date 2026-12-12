# ---- citations: authors over time, cited references, local citations, RPYS -----
#
# Six verbs on the cited references (CR) and the papers of a bibliography:
#   author_production()   the papers and citations of the top authors by year
#   reference_ranking()    the references and the cited authors most cited
#   reference_years()     reference publication year spectroscopy
#   reference_match()    which references point to a paper of the data
#   citation_local()  local citation scores, through bibnets
#   citation_historiograph()    the historiograph, through bibnets
#
# The references are split on `sep`: a reference is one piece of the cell, as
# bibliometrix reads it, with the two exceptions .ct_split() states (a ";" inside a
# Vancouver reference or a title). What identifies a reference (its year, its DOI)
# is read by .rf_parse() of R/references_clean.R.

# ---- reading the references -------------------------------------------------------

# The quote characters bibnets strips from the ends of a reference (strip_quotes).
.ct_quotes <- "^[\"'\u2018\u2019\u201c\u201d`]+|[\"'\u2018\u2019\u201c\u201d`]+$"

# The references of every paper, one row each: `paper` (the row of the data) and
# `reference` (the text, both ends trimmed). Empty pieces are not references.
#
# A cell is cut at every `sep`. A format is repaired where it is known: the readers of this package write a ";"
# inside a reference as "," and repair Scopus's newer author separator cell by cell (.rf_scopus_repair()), as
# bibliometrix does on import. Here, for lists made elsewhere and with `sep = ";"` only, a piece is joined to a
# neighbour on local evidence alone, never by rewriting a cell:
#   - An author alone ("Kim J.", "van der Berg A.", "J. K.", "van der Berg AB."), or a run of them, is joined with
#     ", " to the reference after it when that one ends as a Scopus reference ends (", (2001)"): Scopus's newer
#     form writes "; " between the authors of a reference. An author alone with nothing dated after it stays.
#   - Vancouver: "Lee A. Title. J. 2001;1(2):1-9." cut at its ";" leaves "1(2):1-9.". A piece that is a volume or
#     issue with its pages after a colon ("12(3):1-9", "12:45-50", "(3):1-9", "Suppl 1:S1") after a piece that
#     ends with a year after a stop (". 2001", ". 2001 Jan", ". 2001 JAN 5") is the rest of that reference. A
#     year or a number alone ("1984.") or a colon followed by words is not.
#   - A title holding ";": "Smith J., Research; a history, J X, 1, (2020)". A piece that ends as a Scopus reference
#     ends (", (2020)") and does not open with authors (with stops, "Lee A.,", or in the Vancouver form, "Lee A.
#     "), after a piece that opens with authors with stops and does not end so, is the rest of that reference.
#     A first piece written with stops tells the form: a following "Phase I, J X, ..." is no author. When the
#     piece before holds a year in brackets ("Research (phase 1) (2018)", or a reference written "Title (2013)"),
#     only a rest opening in lower case ("a history, ...") is joined. A reference without a final ", (year)"
#     ("Global guidance (2020)") is never such a rest, nor a year alone.
# Every other piece is a reference. Another `sep` is cut as written.
# The papers are cut `block` at a time: what the cutting and the joins need beside the pieces (some twenty vectors
# as long as the pieces) is then held for one block, never for the corpus. A join never crosses two papers, so
# the blocks give what the whole gives.
.ct_split <- function(references, sep, strip_quotes = FALSE, block = .ct_block) {
  if (length(references) > block) {
    parts <- lapply(seq.int(1L, length(references), by = block), \(i) {
      rows <- i:min(i + block - 1L, length(references))
      one <- .ct_split(references[rows], sep, strip_quotes, block)
      one$paper <- rows[one$paper]
      one
    })
    return(data.frame(paper = unlist(lapply(parts, `[[`, "paper"), use.names = FALSE),
                      reference = unlist(lapply(parts, `[[`, "reference"), use.names = FALSE), stringsAsFactors = FALSE))
  }
  # A column of lists holds the references of each paper already apart (.bb_cited()): nothing is split or joined.
  if (is.list(references)) {
    paper <- rep.int(seq_along(references), lengths(references))
    text <- as.character(unlist(references, use.names = FALSE))
    if (isTRUE(strip_quotes)) text <- trimws(gsub(.ct_quotes, "", text, perl = TRUE))
    keep <- !is.na(text) & nzchar(text)
    return(data.frame(paper = paper[keep], reference = text[keep], stringsAsFactors = FALSE))
  }
  # A repeated reference list has exactly the same local joins on every paper.
  # Expand the finished pieces in original paper order, including empty cells.
  if (length(references) >= 1000L) {
    distinct <- unique(references)
    if (length(distinct) <= length(references) / 2) {
      one <- .ct_split(distinct, sep, strip_quotes, block)
      size <- tabulate(one$paper, nbins = length(distinct))
      code <- match(references, distinct)
      times <- size[code]
      at <- rep.int((cumsum(size) - size)[code], times) + sequence(times)
      return(data.frame(paper = rep.int(seq_along(references), times), reference = one$reference[at]))
    }
  }
  pieces <- strsplit(as.character(references), sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  text <- trimws(unlist(pieces, use.names = FALSE))
  keep <- !is.na(text) & nzchar(text)
  paper <- paper[keep]
  text <- text[keep]
  if (identical(sep, ";") && length(text) > 1L) {
    joined <- .ct_join_pieces(paper, text)
    paper <- joined$paper
    text <- joined$text
  }
  if (isTRUE(strip_quotes)) {
    text <- trimws(gsub(.ct_quotes, "", text, perl = TRUE))
    keep <- !is.na(text) & nzchar(text)
    paper <- paper[keep]
    text <- text[keep]
  }
  data.frame(paper = paper, reference = text, stringsAsFactors = FALSE)
}

# How many papers .ct_split() cuts at a time.
.ct_block <- 50000L

# An author alone between two ";": a family name of up to 60 letters (particles in any case) and initials with
# stops, also in lower case or run together before one stop ("van der berg a.", "Van der Berg AB."), or initials
# alone ("J. K.").
.ct_lone_author <- paste0("^(?:\\p{L}[\\p{L}'\u2019 -]{0,60}?\\s(?:(?:\\p{L}\\.[ -]?)+|\\p{Lu}{1,3}\\.)|",
                          "(?:\\p{Lu}\\.\\s?)+)$")
# The end of a Scopus reference: ", (2001)".
.ct_scopus_end <- ",\\s*\\((?:1[5-9]|20)[0-9]{2}\\)$"

# The three local joins of .ct_split(), on the pieces of a list cut at ";" (`paper` and `text`, in order).
.ct_join_pieces <- function(paper, text) {
  n <- length(text)
  same_as_next <- c(paper[-1L] == paper[-n], FALSE)
  same_as_before <- c(FALSE, paper[-1L] == paper[-n])
  before <- \(flag) c(FALSE, flag[-n])
  scopus_end <- grepl(.ct_scopus_end, text, perl = TRUE)
  if (all(scopus_end)) return(list(paper = paper, text = text))
  year_end <- grepl("[.] (?:1[5-9]|20)[0-9]{2}(?: [A-Za-z]{3}(?:-[A-Za-z]{3})?(?: [0-9]{1,2})?)?$", text, perl = TRUE)
  if (!any(scopus_end & same_as_before) && !any(year_end & same_as_next)) {
    return(list(paper = paper, text = text))
  }
  upper <- toupper(text)
  # Authors alone, joined forward to the first piece after their run, when that piece ends as Scopus ends.
  lone <- grepl(.ct_lone_author, text, perl = TRUE)
  run <- cumsum(!lone | !same_as_before)
  # The piece that ends each run of authors alone: the next piece, in the same paper.
  run_end <- lone & !(c(lone[-1L], FALSE) & same_as_next)
  joins_target <- run_end & same_as_next & !c(lone[-1L], FALSE) & c(scopus_end[-1L], FALSE)
  # A run of authors alone is joined when its last piece is: told by the number of the run, not by a group per
  # run (a list of ordinary references is one run per piece).
  joined_run <- lone & run %in% run[joins_target]
  receives <- c(FALSE, joins_target[-n])
  # Vancouver volume and pages after a year.
  volume_pages <- grepl("^(?:[0-9]+[A-Za-z]?(?: ?\\([^)]*\\))?|\\([^)]*\\)|(?i:suppl)[^:]*)? ?: ?[A-Za-z]?[0-9]+(?:[-\u2013][A-Za-z]?[0-9]+)?\\.?(?:\\s.*)?$",
                        text, perl = TRUE)
  vancouver_rest <- same_as_before & volume_pages & before(year_end)
  # The rest of a title holding ";".
  stopped_authors <- grepl(.rf_opens, upper, perl = TRUE)
  vancouver_authors <- grepl("^\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3}\\. ", text, perl = TRUE)
  unfinished <- stopped_authors & !scopus_end & !grepl(.rf_wos_form, text, perl = TRUE)
  # A piece before that holds a year in brackets ("Research (phase 1) (2018)", or a whole reference written
  # "Title (2013)") is the start of a title only for a rest that opens in lower case ("a history, ...").
  dated <- grepl(.rf_dated, text, perl = TRUE)
  lower_start <- grepl("^\\p{Ll}", text, perl = TRUE)
  title_rest <- same_as_before & !vancouver_rest & !receives & scopus_end & !stopped_authors & !vancouver_authors &
    grepl("\\p{L}\\p{L}", text, perl = TRUE) & before(unfinished & !joined_run) & (lower_start | !before(dated))
  # Glue: a run of authors alone goes before its target; a rest goes after the piece before it.
  starts <- !(vancouver_rest | title_rest) & !c(FALSE, joined_run[-n] & same_as_before[-1L])
  if (all(starts)) return(list(paper = paper, text = text))
  group <- cumsum(starts)
  glue <- ifelse(vancouver_rest, ";", ifelse(title_rest, "; ", ifelse(before(joined_run), ", ", "")))
  glued <- paste0(ifelse(starts, "", glue), text)
  several <- group %in% group[!starts]
  merged <- vapply(split(glued[several], group[several]), paste, character(1), collapse = "")
  out <- text[starts]
  out[group[starts] %in% group[!starts]] <- unname(merged)
  list(paper = paper[starts], text = out)
}

# The references of the data, with a message for the papers that have none.
.ct_references <- function(data, column, sep, caller, strip_quotes = FALSE) {
  .bb_one_string(sep, "sep")
  .bb_needs(data, column)
  cited <- .ct_split(data[[column]], sep, strip_quotes)
  if (nrow(cited) == 0L) .bad_input(sprintf("`%s` holds no reference", column))
  without <- nrow(data) - length(unique(cited$paper))
  if (without > 0L) {
    message(sprintf("%s: %s of %s papers have no references", caller, format(without, big.mark = ","),
                    format(nrow(data), big.mark = ",")))
  }
  cited
}

# Per-spelling counts for summaries. A paper belongs to exactly one block,
# so both occurrence and distinct-paper counts are additive. Pairwise merges
# avoid retaining all block tables or rehashing a growing total at each step.
.ct_counts <- function(cells, sep, block = .ct_block) {
  count <- \(first, last) {
    if (last - first + 1L > block) {
      mid <- first + (last - first) %/% 2L
      left <- count(first, mid)
      right <- count(mid + 1L, last)
      text <- c(left$reference, right$reference)
      distinct <- unique(text)
      code <- match(text, distinct)
      add <- \(a, b) as.vector(rowsum(c(a, b), code, reorder = FALSE))
      if (!length(text)) return(left)
      return(list(reference = distinct, citations = add(left$citations, right$citations),
                  papers = add(left$papers, right$papers), citing = left$citing + right$citing))
    }
    cited <- .ct_split(cells[first:last], sep)
    spellings <- unique(cited$reference)
    code <- match(cited$reference, spellings)
    once <- .bb_first_pairs(cited$paper, code, length(spellings))
    list(reference = spellings, citations = tabulate(code, nbins = length(spellings)),
         papers = tabulate(code[once], nbins = length(spellings)), citing = length(unique(cited$paper)))
  }
  result <- count(1L, length(cells))
  if (!result$citing) .bad_input("`references` holds no reference")
  result
}

# Initials, with stops ("C.", "D.M.", "J.-L.", "A.L") or without ("P", "RJW", "A-W").
.ct_initials_part <- "(?:(?:\\p{Lu}\\.[ -]?)+\\p{Lu}?|\\p{Lu}{1,3}(?:-\\p{Lu}{1,2})?\\.?)"
# A name of a cited author as Scopus and Web of Science write it: family name(s),
# then initials ("HODGES C.", "DE MIRANDA D.M.", "MCLEOD P", "TIJSSEN RJW").
.ct_name_piece <- paste0("^[\\p{L}][\\p{L}'\u2019 .-]*? ", .ct_initials_part, "$")
# The trailing initials of such a name, and initials standing alone ("A.", "J.-L.").
.ct_initials <- paste0(" ", .ct_initials_part, "$")
.ct_initials_alone <- "^(?:\\p{Lu}\\.[ -]?)+$"
# The start of a reference that can hold its authors: name-shaped pieces, each followed
# by a comma or the end. The older Scopus form "VAN ECK, N.J." is tried first, so that
# "VAN ECK" is not read as a family name "VAN" with initials "ECK". Only this part of a
# reference is split and read.
.ct_author_block <- paste0("^(?:\\s*(?:[\\p{L}][\\p{L}'\u2019 -]*, ?(?:\\p{Lu}\\.[ -]?)+|",
                           "[\\p{L}][\\p{L}'\u2019 .-]*? ", .ct_initials_part, ")\\s*(?:,|$))+")
# The words a family name may hold in lower case ("de Jong P.F.", "van der Kolk B.A.").
.ct_particles <- c("a", "al", "auf", "bin", "da", "das", "de", "del", "della", "den", "der", "des", "di", "do", "dos",
                   "du", "e", "el", "la", "le", "st", "ten", "ter", "van", "von", "y", "zu")

# Whether the family part of a name-shaped piece reads as a family name: four
# words at most, every word opening with a capital or a particle. A title that
# ends in a short word in capitals ("Risk among adults with LD", "Health in the
# UK") is shaped like a name and is told apart this way; in a reference written in
# capitals only, where no word opens in lower case, the four words do.
.ct_family_like <- function(piece) {
  family <- sub(.ct_initials, "", piece, perl = TRUE)
  words <- strsplit(family, "[[:space:]-]+", perl = TRUE)
  word <- unlist(words, use.names = FALSE)
  owner <- rep.int(seq_along(words), lengths(words))
  odd <- grepl("^\\p{Ll}", word, perl = TRUE) & !word %in% .ct_particles &
    !grepl("^[a-z]['\u2019]\\p{Lu}", word, perl = TRUE)
  lengths(strsplit(family, "[[:space:]]+", perl = TRUE)) <= 4L & tabulate(owner[odd], nbins = length(piece)) == 0L
}

# The authors of each reference: the pieces between commas at its start that
# are names, up to the first that is not (the title). "ET AL." is not a name.
# The older Scopus form "ABBASI, A., ALTMANN, J., TITLE" puts the initials in a
# piece of their own: they are joined to the family name before them first.
# One row per author of a reference, in the order written: `reference` (its
# index) and `author`. A name recurs across references: each distinct piece is
# read once.
.ct_reference_authors <- function(reference) {
  none <- data.frame(reference = integer(), author = character(), stringsAsFactors = FALSE)
  found <- regexpr(.ct_author_block, reference, perl = TRUE)
  block <- trimws(substr(reference, 1L, pmax(attr(found, "match.length"), 0L)))
  # A Vancouver reference writes its authors before the first stop, initials without stops: "Ajzen I, Fishbein
  # M. Title." (the block above needs a comma after each name, so it ends at the first name or finds none).
  vancouver <- grepl(.ct_vancouver_authors, reference, perl = TRUE)
  names_before_stop <- sub(.ct_vancouver_authors, "\\1", reference[vancouver], perl = TRUE)
  longer <- nchar(names_before_stop) > nchar(block[vancouver])
  block[vancouver][longer] <- names_before_stop[longer]
  # How many pieces the authors can take when they run up to the first number (see .ct_author_room()).
  room <- .ct_author_room(reference)
  room$room[which(vancouver)[longer]] <- Inf
  pieces <- strsplit(block, "[[:space:]]*,[[:space:]]*", perl = TRUE)
  index <- rep.int(seq_along(pieces), lengths(pieces))
  piece <- unlist(pieces, use.names = FALSE)
  if (length(piece) == 0L) return(none)
  bare_family <- grepl("^[\\p{L}][\\p{L}'\u2019 -]*$", piece, perl = TRUE)
  same_reference <- c(FALSE, index[-1L] == index[-length(index)])
  joined <- grepl(.ct_initials_alone, piece, perl = TRUE) & same_reference & c(FALSE, bare_family[-length(piece)])
  family_of <- which(joined) - 1L
  piece[family_of] <- paste(piece[family_of], piece[joined])
  piece <- piece[!joined]
  index <- index[!joined]
  distinct <- unique(piece)
  is_name <- grepl(.ct_name_piece, distinct, perl = TRUE) & !grepl("^ET AL\\.?$", distinct, ignore.case = TRUE)
  is_name[is_name] <- .ct_family_like(distinct[is_name])
  which_piece <- match(piece, distinct)
  start <- !duplicated(index)
  named <- is_name[which_piece]
  # A piece is an author while no piece before it in its reference failed to be one:
  # the failures counted up to each piece, less those counted before its reference began.
  failed <- cumsum(!named)
  before <- (failed - !named)[start][match(index, index[start])]
  leading <- named & failed - before == 0L
  # Names that run up to the first number leave no title or source: the reference's title and source were read
  # as names ("Smith AB, Health Education UK, Journal A, 1, (2001)"). The pieces past the room the reference
  # leaves are then not authors, unless their initials have stops ("Dawson S., Siemens G., (2019)" names two).
  # Names that end before a piece that is no name (the title) are all kept.
  place <- sequence(tabulate(index, nbins = length(reference)))
  leaders <- tabulate(index[leading], nbins = length(reference))
  crowded <- leaders >= room$first - 1
  stopped <- grepl("\\p{L}\\.", sub("^.*? (?=\\S+$)", "", piece, perl = TRUE), perl = TRUE)
  leading <- leading & (!crowded[index] | place <= room$room[index] | stopped)
  author <- rep(NA_character_, length(distinct))
  author[is_name] <- .ct_author_key(distinct[is_name])
  data.frame(reference = index[leading], author = author[which_piece[leading]], stringsAsFactors = FALSE)
}

# A name for counting: capitals, signs as spaces, single spaces ("LOPEZ PERNAS S").
.ct_name <- function(name) trimws(gsub("[[:space:]]+", " ", gsub("[[:punct:]]", " ", toupper(name))))

# Where the first number of each reference is and how many pieces before it can be authors: `first` (the place
# of the first piece that is a volume, an issue, pages or a year, among the pieces between commas, an initial
# written apart, "ABBASI, A.", being part of its name; Inf when there is none) and `room`. A numbered reference
# has its title and its source before its numbers, so its authors end at least three pieces before the first
# number ("Smith AB, Health Education UK, Journal A, 1, (2001)" has room for one author), two before a year in
# brackets (a book: "Author, Title, (2010)") or before the number after an older Scopus "TITLE (2011) JOURNAL",
# and one before a bare year (Web of Science: "SMITH J, 2001, J X"); at least one.
.ct_author_room <- function(reference) {
  reference <- as.character(reference)
  reference[is.na(reference)] <- ""
  parts <- strsplit(reference, "[[:space:]]*,[[:space:]]*", perl = TRUE)
  owner <- rep.int(seq_along(parts), lengths(parts))
  part <- unlist(parts, use.names = FALSE)
  room <- data.frame(first = rep(Inf, length(reference)), room = rep(Inf, length(reference)))
  if (length(part) == 0L) return(room)
  bare <- grepl("^[\\p{L}][\\p{L}'\u2019 -]*$", part, perl = TRUE)
  same <- c(FALSE, owner[-1L] == owner[-length(owner)])
  apart <- grepl(.ct_initials_alone, part, perl = TRUE) & same & c(FALSE, bare[-length(part)])
  part <- part[!apart]
  owner <- owner[!apart]
  place <- sequence(tabulate(owner, nbins = length(reference)))
  bare_year <- grepl("^(?:1[5-9]|20)[0-9]{2}$", part, perl = TRUE)
  bracket_year <- grepl("^\\((?:1[5-9]|20)[0-9]{2}\\)$", part, perl = TRUE)
  numbered <- grepl("^(?:[0-9]+[A-Za-z]?(?: ?\\([^)]*\\))?|(?i:pp?)\\..*|(?i:suppl).*|[eE][0-9]+)$", part, perl = TRUE)
  older <- grepl("\\((?:1[5-9]|20)[0-9]{2}\\) \\S", part, perl = TRUE)
  marked <- bare_year | bracket_year | numbered
  first <- marked & !duplicated(ifelse(marked, owner, NA_integer_), incomparables = NA)
  # The piece before a number holds an older "TITLE (2011) JOURNAL": title and source in one piece.
  older_before <- c(FALSE, older[-length(older)])
  leave <- ifelse(bare_year, 1, ifelse(bracket_year | older_before, 2, 3))
  room$first[owner[first]] <- place[first]
  room$room[owner[first]] <- pmax(1, place[first] - leave[first])
  room
}

# The Vancouver authors at the start of a reference with their stop and the space after it.
.ct_vancouver_prefix <- paste0("^(?:\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3}, )*\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3}",
                               "(?:,? et al)?\\. ")

# The Vancouver authors at the start of a reference, up to their stop: "Ajzen I, Fishbein M. " (also "et al").
.ct_vancouver_authors <- paste0("^((?:\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3}, )*\\p{L}[\\p{L}'\u2019 -]*? \\p{Lu}{1,3})",
                                "(?:,? et al)?\\. .*$")

# An author's name for counting: the family name as .ct_name() writes it, then each initial a letter of its own,
# with or without stops ("Smith A.B.", "SMITH A. B." and "Smith AB" are all SMITH A B, as bibliometrix writes
# "SMITH A.B."; "Lopez-Pernas S." is LOPEZ PERNAS S; "J.-L." is J L). A text not shaped as a name and initials is
# read by .ct_name().
.ct_author_key <- function(name) {
  name <- trimws(as.character(name))
  shaped <- !is.na(name) & grepl(.ct_name_piece, name, perl = TRUE)
  key <- .ct_name(name)
  initials <- regmatches(name[shaped], regexpr(.ct_initials, name[shaped], perl = TRUE))
  family <- sub(.ct_initials, "", name[shaped], perl = TRUE)
  letters <- gsub("[^\\p{L}]", "", toupper(initials), perl = TRUE)
  key[shaped] <- paste(.ct_name(family), gsub("(?<=\\p{L})(?=\\p{L})", " ", letters, perl = TRUE))
  key
}

# Text for comparing: accents folded, capitals, every sign a space, single spaces.
.ct_key <- function(text) {
  # Signs go first: folding drops an apostrophe that a plain ASCII text keeps.
  text <- gsub("[[:punct:]\u2018\u2019\u201c\u201d]", " ", ifelse(is.na(text), "", as.character(text)))
  folded <- .au_variant_key(text, "accents")
  trimws(gsub("[[:space:]]+", " ", gsub("[^A-Z0-9]+", " ", folded)))
}

# Names are compared by the first word of the family name, as bibliometrix
# compares them, a hyphen also ending a word: "LOPEZ-PERNAS S." and "LOPEZ PERNAS
# S." are both LOPEZ, "VAN DER BERG J." is VAN. Letters and digits, accents folded.
.ct_first_word <- function(family) {
  word <- sub("[[:space:]-].*$", "", trimws(.au_variant_key(family, "accents")))
  gsub("[^A-Z0-9]", "", word)
}

# The family name of an author of a paper. A name in capitals that ends in four
# capitals or fewer is a family name and initials, as bibliometrix writes it
# ("JOAQUIN JJB"); any other name is read by .au_family() ("Family, Given",
# "Given Family", "Family G."). A JR, SR, II or III at the end is not a name.
.ct_family <- function(name) {
  name <- trimws(ifelse(is.na(name), "", name))
  name <- sub("[[:space:],]+(JR|SR|II|III|IV)\\.?$", "", name, ignore.case = TRUE)
  initials <- !grepl(",", name, fixed = TRUE) & name == toupper(name) &
    grepl("[^[:space:]][[:space:]]+[A-Z-]{1,4}\\.?$", name)
  .ct_first_word(ifelse(initials, sub("[[:space:]]+[A-Z-]{1,4}\\.?$", "", name), .au_family(name)))
}

# The family name of the first author of a reference: its first piece before a
# comma ("CHICK R. C.", "WILCHA R. -J.", "BARROT JESSIE S.").
.ct_reference_family <- function(reference) .ct_first_word(sub(",.*$", "", reference))

# A DOI as both sides write it: capitals, no resolver or "doi:" in front.
.ct_doi <- function(doi) {
  doi <- toupper(trimws(.rf_doi_signs(as.character(doi))))
  doi <- sub("^HTTPS?://(DX\\.)?DOI\\.ORG/", "", doi)
  doi <- sub("^DOI:? *", "", doi)
  doi[!is.na(doi) & !grepl("^10\\.", doi)] <- NA_character_
  doi
}

# ---- author_production --------------------------------------------------------------

#' Describe the production of authors over time
#'
#' @description
#' The production of an author is the number of papers and citations of each
#' publication year. `author_production()` gives the production of the authors
#' with the most papers. The tables correspond to `dfAU` and `dfPapersAU` of
#' `bibliometrix::authorProdOverTime()`.
#'
#' @section Estimator:
#' For the set \eqn{P_{a,t}}{P(a,t)} of papers of author \eqn{a} in year
#' \eqn{t}, with \eqn{c_p} citations of paper \eqn{p} in the database and
#' \eqn{Y} the `current_year`, the citations per year are
#' \deqn{\sum_{p \in P_{a,t}} \frac{c_p}{Y - t + 1}.}{sum over p in P(a,t) of
#' c_p / (Y - t + 1).}
#' The year of publication counts as the first year.
#'
#' Authors are ranked by number of papers, with full counting. Ties are resolved
#' by name in alphabetical order.
#'
#' @section Assumptions:
#' * Names that differ only in capitals or spacing are one author. A name
#'   repeated on one paper counts once.
#' @inheritParams keyword_descriptives
#' @param n Number of authors, those with the most papers first; a positive
#'   integer, or `Inf` or `"all"` for all authors. Default 20.
#' @param current_year Last year \eqn{Y} of the citation period; a positive
#'   integer. Default: the current calendar year. A fixed year gives
#'   reproducible results.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param remove Authors excluded before the ranking: a character vector, or a
#'   data frame or file with the names in the first column. Whole names are
#'   compared, without regard to capitals and spacing. Default `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or
#'   the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the years of
#'   each author, with points sized by papers and shaded by citations per year.
#'
#'   `get_results(x, "production")`, one row per author and year with a paper:
#'   * `author`, `rank`: author and rank by number of papers;
#'   * `year`: publication year;
#'   * `papers`: number of papers;
#'   * `citations`: number of citations;
#'   * `citations_per_year`: citations per year.
#'
#'   `get_results(x, "papers")`, one row per author and paper, the most recent
#'   first:
#'   * `author`, `year`: author and publication year;
#'   * `paper`, `title`, `source`, `doi`: label (`SR`), title, source and DOI of
#'     the paper, `NA` when absent from the data;
#'   * `citations`, `citations_per_year`: citations and citations per year.
#'
#'   The citations are `NA` when the number of citations of a paper is missing.
#'   `citations_per_year` is also `NA` for a paper dated after `current_year`.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of authors or
#'   years; no paper with an author and a year; no author left after `remove`.
#' * Message: numbers of repeated names, of papers without authors or a year, of
#'   papers dated after `current_year`, and of authors excluded by `remove`.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M;KIM J"),
#'   PY = c(2020, 2021, 2021, 2022),
#'   TC = c(10, 4, 6, 0)
#' )
#' # KIM J has four papers and LEE A two: in 2021 KIM J has two papers,
#' # 4 + 6 = 10 citations, and 4 / 5 + 6 / 5 = 2 citations per year.
#' production <- author_production(papers, n = 2, current_year = 2025)
#' production
#' get_results(production, "papers")
#' @seealso [author_positions()] for the places of the authors on their
#'   papers, [author_hindex()] for their h-index, [keyword_descriptives()] for the counts of
#'   papers alone.
#' @export
author_production <- function(data, n = 20, current_year = as.numeric(format(Sys.Date(), "%Y")), sep = ";",
                              span = NULL, remove = NULL) {
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  n <- .bb_n(n)
  .bb_whole(current_year, "current_year")
  long <- .ay_long(data, sep, "author_production")
  if (!is.null(remove)) {
    long <- long[!.bb_removed(long$author, remove, "plain", "authors", "author_production"), , drop = FALSE]
    if (nrow(long) == 0L) .bad_input("no author is left after `remove`")
  }
  authors <- unique(long$author)
  papers_of <- tabulate(match(long$author, authors), nbins = length(authors))
  ranked <- authors[order(-papers_of, authors, method = "radix")]
  followed <- .bb_head(ranked, n)
  long <- long[long$author %in% followed, , drop = FALSE]
  column <- \(tag) if (tag %in% names(data)) as.character(data[[tag]])[long$paper] else rep(NA_character_, nrow(long))
  citations <- if ("TC" %in% names(data)) .bb_number(data$TC)[long$paper] else rep(NA_real_, nrow(long))
  per_year <- citations / .bb_age(long$year, current_year, "author_production")
  rank <- match(long$author, followed)
  listed <- data.frame(author = long$author, year = long$year, paper = column("SR"), title = column("TI"),
                       source = column("SO"), doi = column("DI"), citations = citations,
                       citations_per_year = per_year, stringsAsFactors = FALSE)
  listed <- listed[order(rank, -listed$year, method = "radix"), , drop = FALSE]
  cell <- paste(match(long$author, followed), long$year, sep = "\r")
  cells <- unique(cell)
  first <- match(cells, cell)
  table <- data.frame(author = long$author[first], rank = rank[first], year = long$year[first],
                      papers = tabulate(match(cell, cells), nbins = length(cells)),
                      citations = as.vector(rowsum(citations, factor(cell, levels = cells), reorder = FALSE)),
                      citations_per_year = as.vector(rowsum(per_year, factor(cell, levels = cells), reorder = FALSE)),
                      stringsAsFactors = FALSE)
  table <- table[order(table$rank, table$year, method = "radix"), , drop = FALSE]
  .bb_result(table, "production", "authors",
             sprintf("Production over time of the %s authors with most papers, %s to %s", format(length(followed)),
                     format(min(table$year)), format(max(table$year))),
             list(tables = list(papers = listed)))
}

# Each author a row, the years along it: a point per year sized by the papers and
# shaded by the citations per year, a line from the first year to the last.
.bb_plot_production <- function(table, about) {
  order_of <- unique(table$author[order(table$rank)])
  table$author <- factor(table$author, levels = rev(order_of))
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$author)) +
    ggplot2::geom_line(ggplot2::aes(group = .data$author), colour = .bb_palette[8L], linewidth = .bb_lw(0.6)) +
    ggplot2::geom_point(ggplot2::aes(size = .data$papers, alpha = .data$citations_per_year),
                        colour = .bb_palette[1L]) +
    ggplot2::scale_size_area(max_size = 6, breaks = .bb_whole_breaks(3L), name = "Papers") +
    ggplot2::scale_alpha_continuous(range = c(0.3, 1), name = "Citations per year") +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(6L)) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 30L)) +
    ggplot2::labs(x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top", panel.grid.major.y = ggplot2::element_blank())
}

# ---- cited_references ---------------------------------------------------------------

#' Rank cited works, cited authors and cited sources
#'
#' @description
#' `reference_ranking()` ranks the works, authors or sources in the reference
#' lists of a corpus by number of citations, and gives the number and percentage
#' of citing papers. Rankings of cited works and journals belong to citation
#' analysis.
#'
#' The numbers of citations of works and authors correspond to
#' `bibliometrix::citations()`.
#'
#' @section Counting:
#' * `citations` is the number of appearances in the reference lists. A work
#'   listed twice in one paper counts twice.
#' * `papers` is the number of citing papers.
#' * `percent_papers` is `papers` as a percentage of the papers with at least one
#'   entry in the reference list.
#' * With `authors = "all"`, every author of a cited work receives a citation;
#'   with `authors = "first"`, only the first author. The two methods can rank
#'   authors differently. References of Web of
#'   Science name the first author only.
#'
#' Rows are sorted by `citations`, `papers` and name. Ties in `citations` share
#' the lowest rank (1, 1, 3).
#'
#' @section Identification of works, authors and sources:
#' * **Works**: references that differ only in capitals, spacing, or the
#'   typography of quotation marks and dashes are one work. Other variants are
#'   separate works; [reference_clean()] unifies them. A reference that consists
#'   of an identifier (OpenAlex, Lens, Dimensions, PubMed) is identified by it.
#' * **Authors**: the names at the start of a reference, each a family name with
#'   initials, up to the title. `Smith A.B.`, `SMITH A. B.` and `Smith AB` are
#'   one author, `SMITH A B`. Authors with the same family name and initials are
#'   not distinguished.
#' * **Sources**: the text before the volume or pages (Scopus), after the year
#'   (older Scopus, Web of Science) or before the year (Vancouver). Names with
#'   equal letters and digits are one source, with `&` equal to `and` and without
#'   an initial `The`. A reference without volume and pages has a source only
#'   when another reference with a volume or pages has the same source.
#'
#' Entries of the reference lists that identify no work, such as "(2017)", are
#' excluded, with a message. These are entries without letters, and entries
#' without a comma that are neither a dated free-text reference (APA, Vancouver)
#' nor an identifier.
#'
#' @section Assumptions:
#' * With `sep = ";"`, a reference that contains ";" can be divided, and two
#'   references can be joined when the first resembles an author (`Plan A.`) or
#'   an incomplete title.
#' * Titles and sources that resemble names are read as authors:
#'   `Smith J., Plan A., Journal B., 1, (2001)` has three authors.
#' * In a reference without a title, authors with initials without full stops
#'   can be lost: `Smith J, Lee K, 1, (2001)` has one author.
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with the cited references in
#'   the column `references` or `CR`.
#' @param field Unit of the ranking:
#'   * `"article"` (default): cited works;
#'   * `"author"`: authors of the cited works;
#'   * `"source"`: journals and other sources of the cited works.
#' @param n Number of rows, the most cited first; a positive integer, or `Inf` or
#'   `"all"` for all rows. Default 20.
#' @param authors Counting of authors with `field = "author"`: `"all"` (default)
#'   authors of a cited work, or the `"first"` author. `"first"` is an error for
#'   other fields.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param remove Works, authors or sources excluded from the ranking: a character
#'   vector, or a data frame or file with the values in the first column. Whole
#'   values are compared, without regard to capitals and spacing. Default
#'   `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or
#'   the type of figure, such as `"bar"`.
#' @param cited Cited references stored apart from the papers: a table of
#'   [reference_read()] or [reference_extract()] created with `id` and matched to
#'   the column `id` of `data`, which then contains no references. The table
#'   excludes papers without a year and contains a work repeated in one paper
#'   once. Default `NULL`.
#'
#' @return A `scientometrics_result` with one table. `plot()` draws the citations
#'   as bars.
#'
#'   `get_results(x, "cited_references")`, one row per work, author or source:
#'   * `rank`: rank by `citations`;
#'   * `reference`, `author` or `source`: the work in the most frequent spelling,
#'     the author, or the source;
#'   * `first_author`, `year`, `doi`: for works, the first author, publication
#'     year and DOI, `NA` when unreadable;
#'   * `citations`: number of appearances in the reference lists;
#'   * `references`: for authors and sources, the number of distinct works;
#'   * `papers`, `percent_papers`: number and percentage of citing papers.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; `authors = "first"` with
#'   a field other than `"author"`; no column of references; no reference that
#'   identifies a work; no readable author or source; no row left after
#'   `remove`.
#' * Message: numbers of papers without references, of excluded entries, and of
#'   references without a readable author or source.
#'
#' @examples
#' # The second paper writes the first work in capitals: it is still one work.
#' papers <- data.frame(
#'   year = c(2022, 2023, 2024),
#'   references = c(
#'     "Tedre M., Saqr M., Computing education, Computers & Education, 12, pp. 1-9, (2020)",
#'     paste("TEDRE M., SAQR M., COMPUTING EDUCATION, COMPUTERS & EDUCATION, 12, PP. 1-9, (2020)",
#'           "Saqr M., Networks, PLOS ONE, 5, (2019)", sep = "; "),
#'     paste("Tedre M., Saqr M., Computing education, Computers & Education, 12, pp. 1-9, (2020)",
#'           "Saqr M., Networks, PLOS ONE, 5, (2019)", sep = "; ")
#'   )
#' )
#' reference_ranking(papers)
#' reference_ranking(papers, field = "author")
#' reference_ranking(papers, field = "author", authors = "first")
#' reference_ranking(papers, field = "source")
#' @seealso [reference_list()] for every reference as written,
#'   [reference_clean()] to make the spellings of a work one,
#'   [reference_years()] for the cited works by year, [reference_match()]
#'   for the references that cite a paper of the data.
#' @export
reference_ranking <- function(data, field = c("article", "author", "source"), n = 20, authors = c("all", "first"), sep = ";",
                             span = NULL, remove = NULL, cited = NULL) {
  field <- .cr_one_of(field, c("article", "author", "source"), "field")
  authors <- .cr_one_of(authors, c("all", "first"), "authors")
  if (authors == "first" && field != "author") {
    .bad_input("`authors = \"first\"` applies to `field = \"author\"` only")
  }
  n <- .bb_n(n)
  .bb_one_string(sep, "sep")
  remove <- .bb_remove_list(remove)
  # The user's name for the column: tidy data calls it `references`, bibliometrix `CR`.
  column <- if (is.data.frame(data) && "CR" %in% names(data) && !"references" %in% names(data)) "CR" else "references"
  data <- .bb_cited(.bb_check(data), cited, "reference_ranking", span)
  if (!"CR" %in% names(data)) {
    .bad_input("`data` has no column `references`, the cited references of each paper separated by `sep`")
  }
  # References given apart (`cited`) are a list of them for each paper; a cell of text is looked into.
  cells <- if (is.list(data$CR)) NULL else as.character(data$CR)
  none <- if (is.null(cells)) !any(lengths(data$CR) > 0L)
          else !any(!is.na(cells) & grepl("[^[:space:]]", gsub(sep, "", cells, fixed = TRUE), perl = TRUE))
  if (none) {
    .bad_input(sprintf("`%s` holds no reference%s", column, if (is.null(span)) "" else " in `span`"))
  }
  cited <- .ct_references(data, "CR", sep, "reference_ranking")
  citing <- length(unique(cited$paper))
  # A piece that names no work is left out: see .cr_fragments(). One work however its capitals and spacing are written.
  spellings <- unique(cited$reference)
  fragment <- .cr_fragments(spellings)
  if (any(fragment)) {
    dropped <- fragment[match(cited$reference, spellings)]
    if (all(dropped)) .bad_input(sprintf("`%s` holds no reference that names a work", column))
    message(sprintf("reference_ranking: %s pieces name no work (no comma or no word), such as \"%s\" (%s appearances), left out",
                    format(sum(fragment), big.mark = ","), spellings[which(fragment)[1L]],
                    format(sum(dropped), big.mark = ",")))
    cited <- cited[!dropped, , drop = FALSE]
    spellings <- spellings[!fragment]
  }
  spelling <- match(cited$reference, spellings)
  keys <- .cr_key(spellings)
  works <- unique(keys)
  work_of <- match(keys, works)
  work <- work_of[spelling]
  shown_as <- .cr_spellings(spellings, spelling, work_of, length(works))
  counted <- switch(field,
                    article = .cr_count(cited$paper, work, data.frame(reference = shown_as, stringsAsFactors = FALSE)),
                    source = .cr_by_source(cited$paper, work, shown_as),
                    author = .cr_by_author(cited$paper, work, shown_as, authors))
  label <- names(counted)[1L]
  if (!is.null(remove)) {
    # Each value is read as the field reads it: a name as the table writes names, a source by its key.
    read_as <- switch(field, article = .cr_key, author = .ct_author_key, source = .cr_source_key)
    gone <- .bb_removed(read_as(counted[[label]]), read_as(remove), "plain",
                        switch(field, article = "references", source = "cited sources", author = "cited authors"),
                        "reference_ranking")
    counted <- counted[!gone, , drop = FALSE]
    if (nrow(counted) == 0L) .bad_input("nothing is left after `remove`")
  }
  take <- .bb_head(order(-counted$citations, -counted$papers, counted[[label]], method = "radix"), n)
  shown <- counted[take, , drop = FALSE]
  shown$percent_papers <- 100 * shown$papers / citing
  shown <- data.frame(rank = as.integer(rank(-shown$citations, ties.method = "min")), shown, stringsAsFactors = FALSE)
  # The first author, year and DOI of a work are read for the rows shown only: reading every work is slow.
  if (field == "article") shown <- .cr_describe_works(shown)
  stopifnot("each row is cited at least once by at most every paper" =
              all(shown$citations >= shown$papers & shown$papers >= 1L & shown$percent_papers <= 100))
  what <- switch(field, article = "references", source = "sources of references",
                 author = if (authors == "all") "authors of references" else "first authors of references")
  .bb_result(shown, "cited_references", what,
             sprintf("Most cited %s: %s of %s, in the references of %s papers", what,
                     format(nrow(shown), big.mark = ","), format(nrow(counted), big.mark = ","),
                     format(citing, big.mark = ",")), ranking = TRUE)
}

# One of a few choices, by its whole name, or a classed refusal naming them.
.cr_one_of <- function(value, choices, argument) {
  if (identical(value, choices)) return(choices[[1L]])
  if (!(is.character(value) && length(value) == 1L && !is.na(value) && value %in% choices)) {
    .bad_input(sprintf("`%s` must be one of %s", argument, paste(dQuote(choices, FALSE), collapse = ", ")))
  }
  value
}

# The pieces of a reference list that name no work. Every database writes a reference
# as parts between commas (authors, year, title, source), so a piece without a comma
# is a fragment: a year alone ("(2017)", which Scopus writes for a reference it could
# not read), the end of a DOI cut at its ";" ("2-Q"), "NO TITLE CAPTURED". A piece
# with no letter names no work either. bibliometrix drops the pieces without a comma
# too. Two kinds of piece without a comma are references all the same: a reference
# in the Vancouver or APA form ("Lee A. Title. J. 2001;1(2):1-9."), known by a year
# the reference parser reads and a word of three letters, and a work identifier
# (OpenAlex "W2162700863" or its address, Lens, Dimensions, "PMID 123", "pmid:123").
# A bare number ("12345") is a fragment: it cannot be told from a page or a PubMed ID.
.cr_fragments <- function(spellings) {
  lettered <- grepl("\\p{L}", spellings, perl = TRUE)
  comma <- grepl(",", spellings, fixed = TRUE)
  free_text <- lettered & !comma & grepl("\\p{L}{3}", spellings, perl = TRUE)
  dated <- rep(FALSE, length(spellings))
  dated[free_text] <- !is.na(.rf_dates(spellings[free_text])$year)
  !(lettered & (comma | dated)) & is.na(.ct_identifier(spellings))
}

# The key a work is known by: its text in capitals, spaces squashed (as `remove` reads it),
# and the typographic forms of one sign made one: curly quotes and apostrophes are
# straight ones, en and em dashes hyphens ("Let\u2019s" and "Let's" are one work). A
# reference that is a work identifier alone is known by the identifier
# ("https://openalex.org/W1234" and "W1234" are one work, "pmid 12" and "PMID: 12" too).
.cr_key <- function(text) {
  text <- gsub("[\u2013\u2014]", "-", chartr("\u2018\u2019\u201a\u201b\u201c\u201d\u201e", "''''\"\"\"", text), perl = TRUE)
  key <- toupper(gsub("[[:space:]]+", " ", text, perl = TRUE))
  id <- .ct_identifier(text)
  alone <- !is.na(id) & (!startsWith(id, "PMID") | grepl("^PMID:? ?[0-9]+$", trimws(key), perl = TRUE))
  key[alone] <- id[alone]
  key
}

# The key a source is known by: its letters and digits in capitals, "&" read as "and",
# without a leading "The" ("COMPUT. EDUC." and "COMPUT. EDUC", "THE INTERNET AND HIGHER
# EDUCATION" and "INTERNET AND HIGHER EDUCATION" are one source). "" when it has no letter.
.cr_source_key <- function(source) {
  key <- .ct_source_key(gsub("&", " and ", source, fixed = TRUE))
  key[!grepl("\\p{L}", key, perl = TRUE)] <- ""
  key
}

# The spelling each work is shown under: the one written most often, the first in
# code-point order on a tie, so the order of the papers does not change it.
# `spelling` is the spelling of each appearance, `work_of` the work of each spelling.
.cr_spellings <- function(spellings, spelling, work_of, n_works) {
  uses <- tabulate(spelling, nbins = length(spellings))
  best <- order(work_of, -uses, spellings, method = "radix")
  chosen <- best[!duplicated(work_of[best])]
  stopifnot("every work has one spelling" = length(chosen) == n_works)
  spellings[chosen]
}

# The counts of each item cited: `citations` (appearances), `references` (distinct
# works naming it, when `item_work` is given: an author or a source) and `papers`
# (citing papers). `paper` and `item` are one element per appearance, `item_work`
# the work of each. `table` holds the item's name, one row per item code.
.cr_count <- function(paper, item, table, item_work = NULL) {
  items <- nrow(table)
  # A paper cites an item once however often it lists it: (paper, item) pairs, as numbers.
  once <- !duplicated(as.numeric(paper) * (items + 1) + item)
  table$citations <- tabulate(item, nbins = items)
  if (!is.null(item_work)) {
    table$references <- tabulate(item[!duplicated(as.numeric(item_work) * (items + 1) + item)], nbins = items)
  }
  table$papers <- tabulate(item[once], nbins = items)
  table[table$citations > 0L, , drop = FALSE]
}

# The sources cited: one source per work, read from the spelling it is shown under.
.cr_by_source <- function(paper, work, spelling) {
  # A source read with no letter ("(", "-1", "12(") is a misreading: no source (.ct_sources()).
  source_of <- .ct_sources(spelling)
  unread <- sum(is.na(source_of))
  if (unread > 0L) {
    message(sprintf("reference_ranking: %s of %s distinct references name no source that can be read (books, reports, other forms)",
                    format(unread, big.mark = ","), format(length(spelling), big.mark = ",")))
  }
  if (unread == length(spelling)) .bad_input("no reference names a source that can be read")
  # One source however its signs are written, shown as its works write it most often.
  read <- !is.na(source_of[work])
  written <- source_of[work][read]
  forms <- unique(written)
  form_key <- .cr_source_key(forms)
  sources <- unique(form_key)
  source_form <- .cr_spellings(forms, match(written, forms), match(form_key, sources), length(sources))
  item <- match(form_key, sources)[match(written, forms)]
  .cr_count(paper[read], item, data.frame(source = source_form, stringsAsFactors = FALSE), item_work = work[read])
}

# The authors cited: every appearance of a work counts once for each of its authors
# (each naming, so a name written twice in one reference counts twice), or once for
# its first author.
.cr_by_author <- function(paper, work, spelling, authors) {
  named <- .ct_reference_authors(spelling)
  if (authors == "first") named <- named[!duplicated(named$reference), , drop = FALSE]
  if (nrow(named) == 0L) .bad_input("no reference names an author")
  unnamed <- length(spelling) - length(unique(named$reference))
  if (unnamed > 0L) {
    message(sprintf("reference_ranking: %s of %s distinct references name no author (organisations, reports, other forms)",
                    format(unnamed, big.mark = ","), format(length(spelling), big.mark = ",")))
  }
  names_of <- unique(named$author)
  # The namings of a work are rows next to each other in `named`, which is in the order of the
  # works: an appearance of work w takes `per_work[w]` rows from row `first_row[w]`.
  per_work <- tabulate(named$reference, nbins = length(spelling))
  first_row <- match(seq_along(spelling), named$reference)
  appearances <- per_work[work]
  named_at <- appearances > 0L
  rows <- sequence(appearances[named_at], from = first_row[work[named_at]])
  .cr_count(rep.int(paper[named_at], appearances[named_at]), match(named$author, names_of)[rows],
            data.frame(author = names_of, stringsAsFactors = FALSE), item_work = rep.int(work[named_at], appearances[named_at]))
}

# The first author, year and DOI of the works in `table`, read from their text, in
# the columns' places after `reference`.
.cr_describe_works <- function(table) {
  named <- .ct_reference_authors(table$reference)
  parsed <- .rf_parse(table$reference)
  data.frame(rank = table$rank, reference = table$reference,
             first_author = named$author[match(seq_len(nrow(table)), named$reference)],
             year = parsed$year, doi = parsed$doi, citations = table$citations, papers = table$papers,
             percent_papers = table$percent_papers, stringsAsFactors = FALSE)
}

.bb_plot_cited_references <- function(table, about) {
  shown <- .bb_plotted(table)
  shown$name <- shown[[intersect(c("reference", "author", "source"), names(shown))[1L]]]
  shown$value <- shown$citations
  .bb_bars(shown, format(shown$citations, big.mark = ",", trim = TRUE), NULL, "Citations")
}

# ---- reference_years ----------------------------------------------------------------

# The median of each year's window: `centered` takes two years on each side
# (runmed with Tukey's end rule, as bibliometrix), `backward` the year and the
# four before it, the first year standing in for the years before the data.
.ct_medians <- function(counts, window) {
  years <- length(counts)
  if (window == "centered") {
    if (years >= 5L) return(as.numeric(stats::runmed(counts, k = 5L, endrule = "median")))
    return(vapply(seq_len(years), \(i) stats::median(counts[max(1L, i - 2L):min(years, i + 2L)]), numeric(1)))
  }
  if (years >= 5L) {
    padded <- c(rep(counts[1L], 4L), counts)
    return(vapply(seq_len(years), \(i) stats::median(padded[i:(i + 4L)]), numeric(1)))
  }
  vapply(seq_len(years), \(i) stats::median(counts[max(1L, i - 4L):i]), numeric(1))
}

#' Detect the historical roots of a field (RPYS)
#'
#' @description
#' Reference publication year spectroscopy (RPYS) identifies
#' the historical roots of a field from the publication years of the cited
#' references. `reference_years()` counts the references to works of each year
#' and estimates the deviation of each year from the five-year median. The main
#' table corresponds to `rpysTable` of `bibliometrix::rpys()`.
#'
#' @section Estimator:
#' For \eqn{n_t} references to works of year \eqn{t}, the deviation is
#' \deqn{d_t = n_t - \mathrm{median}(n_{t-2}, n_{t-1}, n_t, n_{t+1},
#' n_{t+2}).}{d_t = n_t - median(n_(t-2), n_(t-1), n_t, n_(t+1), n_(t+2)).}
#' The first and last years follow the end rule of Tukey ([stats::runmed()] with
#' `endrule = "median"`), as in bibliometrix. With
#' `median_window = "backward"`, the median covers the year and the four years
#' before, \eqn{n_{t-4}, \dots, n_t}{n_(t-4), ..., n_t}; the value of the first
#' year replaces the years before the data. With fewer than five years, the
#' median covers the available years of the window.
#'
#' A peak is a year with a larger deviation than the years before and after.
#' The first and the last year are never peaks.
#'
#' @section Interpretation:
#' A positive deviation indicates more references than in the neighbouring
#' years. A large peak indicates one or several highly cited works, listed in
#' the table `references`. A peak is defined relative to the adjacent years only,
#' and the deviation of a peak can be 0 or negative.
#'
#' @section Assumptions:
#' * The medians are estimated before `cited_span` is applied.
#' * Variants of one work are separate rows of the table `references`;
#'   [reference_clean()] unifies them.
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with the cited references in
#'   the column `references` or `CR`.
#' @param cited_span First and last cited year in both tables, such as
#'   `c(1950, 2000)`, both included; `NA` leaves an end open. Default `NULL`, all
#'   cited years.
#' @param median_window Window of the median: `"centered"` (default), two years
#'   on each side, or `"backward"`, the four years before.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or
#'   the type of figure, such as `"bar"`.
#' @param cited Cited references stored apart from the papers: a table of
#'   [reference_read()] or [reference_extract()] created with `id` and matched to
#'   the column `id` of `data`, which then contains no references. The table
#'   excludes papers without a year and contains a work repeated in one paper
#'   once. Default `NULL`.
#'
#' @return A `scientometrics_result` with two tables. `plot()` draws the
#'   references and the deviation by cited year, with labels for up to five of
#'   the largest peaks.
#'
#'   `get_results(x, "reference_years")`, one row per cited year, including years
#'   without references:
#'   * `year`: cited year;
#'   * `references`: number of references, \eqn{n_t};
#'   * `median`, `deviation`: five-year median and deviation \eqn{d_t};
#'   * `peak`: whether the year is a peak.
#'
#'   `get_results(x, "references")`, one row per distinct reference, by year and
#'   in descending order of citations:
#'   * `year`, `reference`: cited year and text of the reference;
#'   * `citations`: number of appearances;
#'   * `papers`: number of citing papers.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references;
#'   no reference; no reference with a readable year, or none within
#'   `cited_span`.
#' * Message: numbers of papers without references and of references without a
#'   year.
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("TEDRE M., COMPUTING EDUCATION, ACM, (2010); SAQR M., NETWORKS, PLOS ONE, (2012)",
#'          paste("TEDRE M., COMPUTING EDUCATION, ACM, (2010); KIM J., MODELS, (2011)",
#'                "LEE A., MAPS, (2014)", sep = "; ")),
#'   PY = c(2020, 2021)
#' )
#' # 2010 is cited twice, 2011, 2012 and 2014 once each, 2013 never.
#' spectrum <- reference_years(papers)
#' spectrum
#' get_results(spectrum, "references")
#' reference_years(papers, median_window = "backward", cited_span = c(2011, NA))
#' @seealso [reference_ranking()] for the most cited works,
#'   [reference_periods()] for the spectrum of each period of the
#'   citing papers, [reference_list()] for every reference as written.
#' @export
reference_years <- function(data, cited_span = NULL, median_window = c("centered", "backward"), sep = ";",
                            span = NULL, cited = NULL) {
  median_window <- .bb_arg(median_window)
  data <- .bb_cited(.bb_check(data), cited, "reference_years", span)
  if (!is.null(cited_span)) {
    ok <- (is.numeric(cited_span) || all(is.na(cited_span))) && length(cited_span) == 2L &&
      !any(is.nan(cited_span)) && (anyNA(cited_span) || cited_span[1L] <= cited_span[2L])
    if (!ok) .bad_input("`cited_span` must be two years, the first and the last, such as c(1900, 2020); NA leaves an end open")
  }
  .bb_one_string(sep, "sep")
  .bb_needs(data, "CR")
  cited <- .ct_counts(data$CR, sep)
  without <- nrow(data) - cited$citing
  if (without > 0L) {
    message(sprintf("reference_years: %s of %s papers have no references", format(without, big.mark = ","),
                    format(nrow(data), big.mark = ",")))
  }
  year <- .rf_dates(cited$reference)$year
  undated <- is.na(year)
  if (all(undated)) .bad_input("no reference has a year in brackets, such as (2010)")
  if (any(undated)) {
    message(sprintf("reference_years: %s of %s references have no year and are left out",
                    format(sum(cited$citations[undated]), big.mark = ","), format(sum(cited$citations), big.mark = ",")))
  }
  years <- seq(min(year, na.rm = TRUE), max(year, na.rm = TRUE))
  counts <- as.integer(.bb_sum_by(cited$citations[!undated], match(year[!undated], years), length(years)))
  medians <- .ct_medians(counts, median_window)
  deviation <- counts - medians
  rising <- c(FALSE, deviation[-1L] > deviation[-length(deviation)])
  falling <- c(deviation[-length(deviation)] > deviation[-1L], FALSE)
  table <- data.frame(year = years, references = counts, median = medians, deviation = deviation,
                      peak = rising & falling, stringsAsFactors = FALSE)
  from <- if (is.null(cited_span) || is.na(cited_span[1L])) -Inf else cited_span[1L]
  to <- if (is.null(cited_span) || is.na(cited_span[2L])) Inf else cited_span[2L]
  table <- table[table$year >= from & table$year <= to, , drop = FALSE]
  if (nrow(table) == 0L) .bad_input(sprintf("no reference has a year from %s to %s", format(from), format(to)))
  works <- data.frame(year = year, reference = cited$reference, citations = cited$citations,
                      papers = cited$papers, stringsAsFactors = FALSE)
  works <- works[!is.na(works$year) & works$year >= from & works$year <= to, , drop = FALSE]
  works <- works[order(works$year, -works$citations, works$reference, method = "radix"), , drop = FALSE]
  rownames(works) <- NULL
  .bb_result(table, "reference_years", "references",
             sprintf("Reference publication year spectroscopy, %s to %s: %s references, %s median",
                     format(min(table$year)), format(max(table$year)), format(sum(table$references), big.mark = ","),
                     median_window),
             list(tables = list(references = works), median_window = median_window))
}

.bb_plot_reference_years <- function(table, about) {
  series <- c("Cited references", "Deviation from the 5-year median")
  long <- rbind(data.frame(year = table$year, series = series[1L], value = table$references),
                data.frame(year = table$year, series = series[2L], value = table$deviation))
  long$series <- factor(long$series, levels = series)
  # The five highest peaks are named, each at least a 25th of the years shown from a higher one,
  # so that no two years are written on top of each other.
  peaks <- table[table$peak, , drop = FALSE]
  peaks <- peaks[order(-peaks$deviation, peaks$year, method = "radix"), , drop = FALSE]
  apart <- max(1, diff(range(table$year)) / 25)
  named <- Reduce(\(kept, i) if (length(kept) < 5L && all(abs(peaks$year[i] - peaks$year[kept]) >= apart)) c(kept, i) else kept,
                  seq_len(nrow(peaks)), integer())
  peaks <- peaks[named, , drop = FALSE]
  ggplot2::ggplot(long, ggplot2::aes(x = .data$year, y = .data$value, colour = .data$series,
                                     linetype = .data$series)) +
    ggplot2::geom_hline(yintercept = 0, colour = .bb_palette[8L], linewidth = .bb_lw(0.3)) +
    ggplot2::geom_line(linewidth = .bb_lw(0.6)) +
    ggplot2::geom_point(data = peaks, ggplot2::aes(x = .data$year, y = .data$deviation), inherit.aes = FALSE,
                        colour = .bb_palette[4L], size = .bb_lw(1.8)) +
    ggplot2::geom_text(data = peaks, ggplot2::aes(x = .data$year, y = .data$deviation, label = .data$year),
                       inherit.aes = FALSE, vjust = -0.8, size = .bb_label_size, colour = .bb_palette[4L]) +
    ggplot2::scale_colour_manual(values = c(.bb_palette[9L], .bb_palette[4L])) +
    ggplot2::scale_linetype_manual(values = c("solid", "dashed")) +
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(8L)) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0.02, 0.08)), labels = \(v) format(v, big.mark = ",", scientific = FALSE, trim = TRUE)) +
    ggplot2::labs(x = "Year of the cited reference", y = "References") +
    .bb_theme() +
    .bb_legend_top()
}

# ---- matching references to the papers of the data ------------------------------------

# The identifier of each paper: the column `id` names, else an `id` column, else
# `SR` (a bibliometrix data frame), else the row number. They must differ.
.ct_ids <- function(data, id, caller) {
  if (!is.null(id)) {
    .bb_one_string(id, "id")
    column <- .bb_tag_names(id)
    if (!column %in% names(data)) .bad_input(sprintf("`data` has no column `%s` for `id`", id))
  } else {
    column <- if ("id" %in% names(data)) "id" else if ("SR" %in% names(data)) "SR" else NULL
  }
  ids <- if (is.null(column)) as.character(seq_len(nrow(data))) else as.character(data[[column]])
  if (anyNA(ids) || anyDuplicated(ids)) {
    .bad_input(sprintf("the identifiers of the papers (`%s`) must be present and differ from paper to paper",
                       column %||% "row number"))
  }
  ids
}

# Positions of matching nonmissing keys, in left order then right order.
# Expand only hits, using offsets instead of one list per key or occurrence.
.ct_join_keys <- function(left, right) {
  rows <- which(!is.na(right))
  keys <- unique(right[rows])
  code <- match(right[rows], keys)
  size <- tabulate(code, nbins = length(keys))
  group <- match(left, keys)
  hit <- which(!is.na(group))
  group <- group[hit]
  if (!any(size > 1L)) return(list(left = hit, right = rows[group]))
  n <- size[group]
  start <- cumsum(size) - size
  at <- rep.int(start[group], n) + sequence(n)
  list(left = rep.int(hit, n), right = rows[order(code, method = "radix")[at]])
}

# Which references of the data point to which papers of the data, under the
# rules of `by`, in that order: a reference matched by one rule is not tried
# by the next. Returns the matched references (one row per reference and paper
# it points to, the paper's own references left out) and the count by rule.
.ct_match <- function(data, by, sep, strip_quotes, ids, caller) {
  .bb_needs(data, "CR")
  cited <- .ct_references(data, "CR", sep, caller, strip_quotes)
  spellings <- unique(cited$reference)
  code <- match(cited$reference, spellings)
  column <- \(tag) if (tag %in% names(data)) as.character(data[[tag]]) else rep(NA_character_, nrow(data))
  # The first of several columns the data has: tidy names and bibliometrix tags.
  first_of <- \(tags) {
    present <- intersect(tags, names(data))
    if (length(present)) as.character(data[[present[1L]]]) else rep(NA_character_, nrow(data))
  }
  no_pairs <- data.frame(spelling = integer(), paper = integer())
  # Pairs of references and papers that share a key.
  pairs_of <- \(open, reference_key, paper_key) {
    paper_key[!is.na(paper_key) & !nzchar(paper_key)] <- NA_character_
    if (!length(open) || all(is.na(paper_key)) || all(is.na(reference_key))) return(no_pairs)
    hits <- .ct_join_keys(reference_key, paper_key)
    data.frame(spelling = open[hits$left], paper = hits$right)
  }
  if ("title" %in% by) {
    first <- .bb_on_unique(column("AU"), \(x) {
      at <- regexpr(sep, x, fixed = TRUE)
      cut <- which(at > 0L)
      x[cut] <- substr(x[cut], 1L, at[cut] - 1L)
      trimws(x)
    })
    paper_family <- .ct_family(first)
    paper_year <- .bb_number(data$PY)
  }
  # Each rule gives pairs of a distinct reference and a paper of the data.
  pairs_by <- list(
    doi = \(open) {
      # DOIs are compared as whole tokens, a ";" inside one included ("10.1234/j;alpha").
      paper_doi <- .ct_doi(column("DI"))
      # Only a reference with "10." in it can hold a DOI: the others are not parsed.
      with_doi <- open[grepl("10.", spellings[open], fixed = TRUE)]
      reference_doi <- .ct_doi(.rf_dois(spellings[with_doi]))
      by_doi <- pairs_of(with_doi, reference_doi, paper_doi)
      # A DOI of the old Wiley form holds ";" ("...3.0.CO;2-O"), which a list cut at ";" cannot keep: a reference
      # DOI with no ";" that a paper's DOI continues after a ";" names that paper, when exactly one paper's does.
      cut <- !(with_doi %in% by_doi$spelling) & !is.na(reference_doi) & !grepl(";", reference_doi, fixed = TRUE)
      paper_cut <- ifelse(grepl(";", paper_doi, fixed = TRUE), sub(";.*$", "", paper_doi), NA_character_)
      legacy <- pairs_of(with_doi[cut], reference_doi[cut], paper_cut)
      legacy <- legacy[tabulate(legacy$spelling, nbins = length(spellings))[legacy$spelling] == 1L, , drop = FALSE]
      by_doi <- rbind(by_doi, legacy)
      # A reference that is the identifier of a paper (OpenAlex, Lens) or states its PubMed ID.
      rest <- setdiff(open, by_doi$spelling)
      paper_id <- .ct_identifier(column("UT"))
      paper_pmid <- first_of(c("pmid", "PM"))
      paper_pmid <- ifelse(grepl("^[0-9]+$", trimws(paper_pmid)), paste0("PMID", trimws(paper_pmid)), NA_character_)
      reference_id <- .ct_identifier(spellings[rest])
      rbind(by_doi, pairs_of(rest, reference_id, paper_id), pairs_of(rest, reference_id, paper_pmid))
    },
    title = \(open) {
      # A reference written without a title (the Web of Science form) is matched by its source, volume and page.
      untitled <- grepl(.rf_wos_form, spellings[open], perl = TRUE)
      titled <- open[!untitled]
      by_title <- if (length(titled) == 0L) no_pairs else if (!"TI" %in% names(data)) {
        message(sprintf("%s: `data` has no titles (TI); the rule \"title\" matches no reference that has a title", caller))
        no_pairs
      } else {
        paper_title <- .ct_key(column("TI"))
        usable <- nzchar(paper_title) & !is.na(paper_year) & nzchar(paper_family)
        paper_key <- ifelse(usable, paste(paper_family, paper_year), NA_character_)
        text <- spellings[titled]
        candidate <- pairs_of(titled, paste(.ct_reference_family(text), .rf_dates(text)$year), paper_key)
        if (nrow(candidate) == 0L) no_pairs else {
          at <- match(candidate$spelling, titled)
          # The whole title of the paper, as words, in the title part of the reference (.ct_title_region(): after
          # the authors, before the numbers), and at least half of the words of the piece of that
          # part it lies in (pieces end at , . ( ) [ ]), at one of its places: the paper's title is the title of the
          # reference, not a phrase inside a longer one, nor the cited author's name or the source. "Attention" is
          # not the title of "Smith J., Attention in classrooms, J X" (1 word of 3), nor "Learning analytics" of
          # "Social learning analytics: Navigating the changing settings of higher education" (2 of 10);
          # bibliometrix takes both. The title is read as written first; for a reference that then matches no
          # paper, again without the words a database writes around a title (a year before it, "Conference
          # Paper", "Conference or Workshop Item", "Journal Article", "Book Chapter", "Authors" after it).
          words <- strsplit(paper_title[candidate$paper], " ", fixed = TRUE)
          distinct <- unique(candidate$spelling)
          region <- .ct_title_region(spellings[distinct])[match(candidate$spelling, distinct)]
          # A reference that states a DOI other than the paper's is another work, whatever its title says.
          doi_differs <- .ct_doi_conflict(.ct_doi(.rf_dois(text[at])), .ct_doi(column("DI"))[candidate$paper])
          share_of <- \(rows, strip) {
            # The title as words in the part first (fast), where it lies only then.
            plain <- paste0(" ", gsub(" | ", " ", .ct_parts_key(region[rows], strip), fixed = TRUE), " ")
            title <- paste0(" ", paper_title[candidate$paper[rows]], " ")
            present <- vapply(seq_along(rows), \(i) grepl(title[i], plain[i], fixed = TRUE), logical(1))
            hits <- data.frame(share = rep(0, length(rows)), part = rep(NA_real_, length(rows)))
            hits[present, ] <- .ct_title_hits(region[rows][present], words[rows][present], strip)
            hits
          }
          hits <- share_of(seq_len(nrow(candidate)), FALSE)
          matched <- candidate$spelling[hits$share >= 0.5 & !doi_differs]
          again <- which(!candidate$spelling %in% matched)
          hits[again, ] <- share_of(again, TRUE)
          keep <- hits$share >= 0.5 & !doi_differs
          kept <- candidate[keep, , drop = FALSE]
          # Of several papers a reference matches, one whose title is a whole piece of the title part (all its
          # words) comes first; then the one that lies first (a title comes before a source: "Smith J., Attention,
          # Journal Studies, 1, (2001)" is "Attention"); then the title with most words: a reference to "Learning
          # analytics dashboards in schools" holds "Learning analytics dashboards" too. Papers left level (two
          # records of one work, two works with one title) are all kept and counted in `several_papers`;
          # citation_disruption() leaves such a reference out of its citation graph.
          exact <- abs(hits$share[keep] - 1) < sqrt(.Machine$double.eps)
          rank <- ifelse(exact, 0, 1e6) + hits$part[keep] * 1e3 - lengths(words)[keep]
          spelling <- match(kept$spelling, unique(kept$spelling))
          best <- if (nrow(kept) > 0L) .bb_extreme_by(rank, spelling, max(spelling))[spelling] else rank
          kept[rank == best, , drop = FALSE]
        }
      }
      rbind(by_title, .ct_by_source(open[untitled], spellings, data, first_of, paper_family, paper_year, pairs_of))
    })
  # Rule after rule, on the references no rule before has matched.
  found <- Reduce(\(done, rule) {
    open <- setdiff(seq_along(spellings), done$spelling)
    pairs <- pairs_by[[rule]](open)
    rbind(done, data.frame(pairs, rule = rep(rule, nrow(pairs)), stringsAsFactors = FALSE))
  }, by, data.frame(spelling = integer(), paper = integer(), rule = character(), stringsAsFactors = FALSE))
  # The same target can be indexed by both UT and PMID.
  if (nrow(found)) found <- found[.bb_first_pairs(found$spelling, found$paper, nrow(data)), , drop = FALSE]
  found$candidates <- tabulate(found$spelling, nbins = length(spellings))[found$spelling]
  # Every appearance of a matched reference, with the paper it points to.
  hits <- .ct_join_keys(code, found$spelling)
  row <- hits$right
  occurrence <- hits$left
  links <- data.frame(citing = cited$paper[occurrence], reference = cited$reference[occurrence],
                      cited = found$paper[row], rule = found$rule[row], candidates = found$candidates[row],
                      stringsAsFactors = FALSE)
  own <- links$citing == links$cited
  matched <- match(code, found$spelling)
  matched_rule <- found$rule[matched]
  # A reference that points only to its own paper is not a citation of another paper.
  own_reference <- tabulate(occurrence[own], nbins = nrow(cited)) > 0L &
    tabulate(occurrence[!own], nbins = nrow(cited)) == 0L
  # The references matched to the paper that holds them, kept apart: citation_disruption() leaves them out of
  # that paper's references however they are spelled.
  itself <- links[own, c("citing", "reference"), drop = FALSE]
  links <- links[!own, , drop = FALSE]
  rules <- c(by, "none")
  rule_of <- ifelse(is.na(matched_rule), "none", matched_rule)
  ambiguous <- found$candidates[matched] > 1L
  summary <- data.frame(rule = rules,
                        references = vapply(rules, \(r) sum(rule_of == r), integer(1)),
                        percent_references = vapply(rules, \(r) 100 * mean(rule_of == r), numeric(1)),
                        own_paper = vapply(rules, \(r) sum(rule_of == r & own_reference), integer(1)),
                        several_papers = vapply(rules, \(r) sum(rule_of == r & ambiguous %in% TRUE), integer(1)),
                        stringsAsFactors = FALSE)
  rownames(summary) <- NULL
  distinct <- .bb_first_pairs(links$citing, links$cited, nrow(data))
  message(sprintf(paste0("%s: %s of %s references (%.1f%%) point to a paper of the data: %s; ",
                         "%s point only to their own paper and are left out; %s point to several papers whose titles ",
                         "match equally well (each kept, see `several_papers`); ",
                         "%s citations between papers"),
                  caller, format(sum(rule_of != "none"), big.mark = ","), format(nrow(cited), big.mark = ","),
                  100 * mean(rule_of != "none"),
                  paste(sprintf("%s by %s", format(summary$references[summary$rule != "none"], big.mark = ",", trim = TRUE),
                                summary$rule[summary$rule != "none"]), collapse = ", "),
                  format(sum(own_reference), big.mark = ","), format(sum(ambiguous %in% TRUE), big.mark = ","),
                  format(sum(distinct), big.mark = ",")))
  list(links = links, summary = summary, cited = cited, itself = itself)
}

# Text for finding a title in a reference: .ct_key() of each part of the reference, the parts joined by " | ".
# A part ends at a comma, a stop, a bracket (, . ( ) [ ]), not at a colon, a question mark or a semicolon,
# which a title holds ("Attention: a review"). With `strip = TRUE`, the words a database writes around a title are
# left out of a part: a year before it ("2017 Give me a dashboard") and, after it, "Conference Paper", "Conference
# or Workshop Item", "Journal Article", "Book Chapter" or "Authors" (a fallback: "Supporting Authors" is a title).
.ct_parts_key <- function(text, strip = FALSE) {
  if (length(text) == 0L) return(character())
  parts <- strsplit(ifelse(is.na(text), "", as.character(text)), "[,.()\\[\\]]+", perl = TRUE)
  owner <- rep.int(seq_along(parts), lengths(parts))
  keyed <- .ct_key(unlist(parts, use.names = FALSE))
  if (isTRUE(strip)) {
    keyed <- sub("^(?:1[5-9]|20)[0-9]{2} (?=[A-Z])", "", keyed, perl = TRUE)
    keyed <- sub(" (?:CONFERENCE PAPER|CONFERENCE OR WORKSHOP ITEM|JOURNAL ARTICLE|BOOK CHAPTER|AUTHORS)$", "", keyed,
                 perl = TRUE)
  }
  kept <- nzchar(keyed)
  joined <- vapply(split(keyed[kept], factor(owner[kept], levels = seq_along(parts))), paste, character(1),
                   collapse = " | ")
  unname(joined)
}

# Where a title lies in a reference: one row per reference, `share` (the title's words over the words of the
# parts a place of the title spans, from the part boundary before it to the one after it; the best of its
# places; 0 when the title's words, `words` as .ct_key() writes them, are nowhere in the reference one after the
# other) and `part` (the first part where it lies at a share of 1/2 or more, else where its best share lies).
.ct_title_hits <- function(reference, words, strip = FALSE) {
  text <- .ct_parts_key(reference, strip)
  pattern <- vapply(words, \(w) paste0("(?:^| )", paste(w, collapse = " (?:\\| )?"), "(?= |$)"), character(1))
  found <- lapply(seq_along(text), \(i) {
    hit <- gregexpr(pattern[i], text[i], perl = TRUE)[[1L]]
    if (hit[1L] < 0L) return(c(share = 0, part = NA_real_))
    end <- hit + attr(hit, "match.length")
    share <- vapply(seq_along(hit), \(h) {
      span <- paste(sub("^.*\\|", "", substr(text[i], 1L, hit[h] - 1L)), substr(text[i], hit[h], end[h] - 1L),
                    sub("\\|.*$", "", substr(text[i], end[h], nchar(text[i]))))
      spanned <- strsplit(trimws(span), "[[:space:]]+")[[1L]]
      length(words[[i]]) / sum(spanned != "|")
    }, numeric(1))
    part <- 1 + lengths(regmatches(substr(rep(text[i], length(hit)), 1L, hit - 1L),
                                   gregexpr("|", substr(rep(text[i], length(hit)), 1L, hit - 1L), fixed = TRUE)))
    best <- if (any(share >= 0.5)) which(share >= 0.5)[1L] else which.max(share)
    c(share = max(share), part = part[best])
  })
  data.frame(share = vapply(found, \(f) f[["share"]], numeric(1)), part = vapply(found, \(f) f[["part"]], numeric(1)))
}

# The share of each reference's title part that a title covers, as written (see .ct_title_hits()).
.ct_title_share <- function(reference, words) .ct_title_hits(.ct_title_region(reference), words)$share

# The title part of each reference: the pieces between ", " after its authors (as .ct_reference_authors() reads
# them; an initial written apart, "ABBASI, A.", is part of its name) and before its first number (a volume, pages,
# a year): its title and, when it names one, its source ("Smith J., Attention, Journal Studies, 1, (2001)" gives
# "Attention, Journal Studies"). A Vancouver reference gives the text after its authors' stop. The authors' names
# are never in it, so a paper whose title is the cited author's name is not matched by it.
.ct_title_region <- function(reference) {
  reference <- as.character(reference)
  reference[is.na(reference)] <- ""
  if (length(reference) == 0L) return(character())
  named <- tabulate(.ct_reference_authors(reference)$reference, nbins = length(reference))
  # The Vancouver names, when they are what .ct_reference_authors() read (longer than a comma block).
  found <- regexpr(.ct_author_block, reference, perl = TRUE)
  vancouver <- grepl(.ct_vancouver_prefix, reference, perl = TRUE)
  vancouver[vancouver] <- attr(regexpr(.ct_vancouver_prefix, reference[vancouver], perl = TRUE), "match.length") >
    pmax(attr(found, "match.length")[vancouver], 0L)
  text <- reference
  text[vancouver] <- sub(.ct_vancouver_prefix, "", reference[vancouver], perl = TRUE)
  named[vancouver] <- 0L
  parts <- strsplit(text, "[[:space:]]*,[[:space:]]*", perl = TRUE)
  owner <- rep.int(seq_along(parts), lengths(parts))
  part <- unlist(parts, use.names = FALSE)
  if (length(part) == 0L) return(rep("", length(reference)))
  bare <- grepl("^[\\p{L}][\\p{L}'\u2019 -]*$", part, perl = TRUE)
  same <- c(FALSE, owner[-1L] == owner[-length(owner)])
  apart <- grepl(.ct_initials_alone, part, perl = TRUE) & same & c(FALSE, bare[-length(part)])
  part <- part[!apart]
  owner <- owner[!apart]
  place <- sequence(tabulate(owner, nbins = length(reference)))
  after_authors <- place > named[owner]
  numbered <- grepl("^(?:[0-9]+[A-Za-z]?(?: ?\\([^)]*\\))?|(?i:pp?)\\..*|(?i:suppl).*|[eE][0-9]+|\\(?(?:1[5-9]|20)[0-9]{2}\\)?)$",
                    part, perl = TRUE) & after_authors
  first <- rep(Inf, length(reference))
  marked <- which(numbered & !duplicated(ifelse(numbered, owner, NA_integer_), incomparables = NA))
  first[owner[marked]] <- place[marked]
  inside <- after_authors & place < first[owner]
  region <- vapply(split(part[inside], factor(owner[inside], levels = seq_along(reference))), paste, character(1),
                   collapse = ", ")
  unname(region)
}

# Two DOIs that name different works: both known and neither the other, nor the other cut at a ";" it holds (the
# old Wiley form "...3.0.CO;2-O" written in a list cut at ";").
.ct_doi_conflict <- function(a, b) {
  known <- !is.na(a) & !is.na(b)
  same <- a == b | (!grepl(";", a, fixed = TRUE) & startsWith(b, paste0(a, ";"))) |
    (!grepl(";", b, fixed = TRUE) & startsWith(a, paste0(b, ";")))
  known & !(same %in% TRUE)
}

.ct_by <- function(by) {
  if (!(is.character(by) && length(by) >= 1L && !anyNA(by) && all(by %in% c("doi", "title")) && !anyDuplicated(by))) {
    .bad_input("`by` must be \"doi\", \"title\" or both, in the order they are tried")
  }
  by
}

#' Match cited references to the papers of a corpus
#'
#' @description
#' `reference_match()` identifies the cited references that refer to papers of
#' the corpus, by DOI and by first author, year and title. The matches are the
#' citations within the corpus used by [citation_local()],
#' [citation_historiograph()] and [citation_disruption()].
#'
#' The matching of references to records contains errors in all databases. The table `matching` gives the number of references
#' matched by each rule.
#'
#' @section Matching rules:
#' The rules are applied in the order of `by`. A reference matched by one rule is
#' not compared by the next.
#' * `"doi"`: the DOI in the reference equals the DOI of the paper. A reference
#'   that consists of an OpenAlex, Lens or Dimensions identifier, or states a
#'   PubMed ID, is matched by that identifier.
#' * `"title"`: the first author, the year and the title agree. Family names are
#'   compared by their first word, without accents. The title of the paper must
#'   occur as whole words between the authors and the first number of the
#'   reference, with at least half of the words of the part of the text that
#'   contains it. Parts end at commas, full stops and brackets. `Attention` is
#'   therefore not the title of `Smith J., Attention in classrooms, J X, (2001)`.
#' * References without a title (Web of Science) are matched under `"title"` by
#'   year, source, first page or article number, and first author. The volume
#'   replaces a missing page. A conflicting volume or page excludes the match.
#'
#' A reference with a DOI different from that of the paper is never matched by
#' title. The title rule follows `bibliometrix::histNetwork()`, which
#' distinguishes accented letters, accepts a title inside a word or a longer
#' title, and does not compare DOIs.
#'
#' @section Ties:
#' When the titles of several papers occur in a reference, a title that is a
#' complete part of the text has priority, followed by the first title in the
#' text and the title with the most words. Papers that remain tied, such as two
#' records of one work, all receive the reference. `candidates` and
#' `several_papers` report these references, and [citation_disruption()]
#' excludes them.
#'
#' @section Assumptions:
#' * With `sep = ";"`, a DOI that contains ";" is truncated and matched to the
#'   only paper whose DOI continues it, which can be the wrong paper.
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with the cited references
#'   (`references` or `CR`) and the fields compared: DOI (`DI`), first author
#'   (`AU`), year (`PY`) and title (`TI`); for references without a title also
#'   source, volume and pages. A rule without its fields matches no reference.
#' @param by Matching rules in the order of application: `"doi"`, `"title"` or
#'   both. Default `c("doi", "title")`.
#' @param id Column of paper identifiers in the result, with unique values.
#'   Default `NULL`: `id`, `SR` or the row number, the first available.
#' @param strip_quotes Whether to remove quotation marks at both ends of a
#'   reference. Default `TRUE`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param cited Cited references stored apart from the papers: a table of
#'   [reference_read()] or [reference_extract()] created with `id` and matched to
#'   the column `id` of `data`, which then contains no references. The table
#'   excludes papers without a year and contains a work repeated in one paper
#'   once. Default `NULL`.
#'
#' @return A `scientometrics_result` with two tables.
#'
#'   `get_results(x, "matches")`, one row per reference and matched paper:
#'   * `citing`, `cited`: identifiers of the citing and the cited paper;
#'   * `reference`: text of the reference;
#'   * `rule`: `"doi"` or `"title"`;
#'   * `candidates`: number of papers matched by the reference.
#'
#'   `get_results(x, "matching")`, one row per rule, and `"none"` for references
#'   without a match:
#'   * `rule`: matching rule;
#'   * `references`, `percent_references`: number and percentage of references;
#'   * `own_paper`: number of references that match only the citing paper;
#'   * `several_papers`: number of references that match several papers.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references;
#'   no reference; missing or repeated identifiers.
#' * Message: numbers of references by rule.
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
#'   AU = c("KIM J", "LEE A;KIM J", "CHO M"),
#'   TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
#'   PY = c(2018, 2020, 2021),
#'   DI = c("10.1000/a1", "10.1000/b2", NA),
#'   CR = c("SMITH J., OLD WORK, (2001)",
#'          "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
#'          paste("KIM J., LEARNING NETWORKS, J A, (2018)",
#'                "LEE A., KIM J., MAPS, DOI 10.1000/B2, (2020)", sep = "; "))
#' )
#' # Papers 2 and 3 cite paper 1 by its title; paper 3 cites paper 2 by its DOI.
#' links <- reference_match(papers)
#' links
#' get_results(links, "matching")
#' # Without the DOI rule, paper 3's citation of paper 2 is lost.
#' reference_match(papers, by = "title")
#' @seealso [citation_local()] and [citation_historiograph()], built on these
#'   links; [citation_disruption()]; [reference_clean()] to make the spellings
#'   of a work one first.
#' @export
reference_match <- function(data, by = c("doi", "title"), id = NULL, strip_quotes = TRUE, sep = ";", span = NULL, cited = NULL) {
  by <- .ct_by(by)
  if (!(isTRUE(strip_quotes) || isFALSE(strip_quotes))) .bad_input("`strip_quotes` must be TRUE or FALSE")
  data <- .bb_cited(.bb_check(data), cited, "reference_match", span)
  ids <- .ct_ids(data, id, "reference_match")
  found <- .ct_match(data, by, sep, strip_quotes, ids, "reference_match")
  links <- found$links
  table <- data.frame(citing = ids[links$citing], cited = ids[links$cited], reference = links$reference,
                      rule = links$rule, candidates = links$candidates, stringsAsFactors = FALSE)
  .bb_result(table, "matches", "references",
             sprintf("References that point to a paper of the data: %s of %s", format(nrow(table), big.mark = ","),
                     format(nrow(found$cited), big.mark = ",")),
             list(tables = list(matching = found$summary)))
}

# ---- local citations and the historiograph, through bibnets -------------------------

# The papers as bibnets reads them: `id`, the references as the identifiers of
# the papers they point to (each once), and the columns bibnets carries along.
.ct_bibnets_data <- function(data, references, by, sep, strip_quotes, id, caller) {
  .bb_one_string(references, "references")
  column <- .bb_tag_names(references)
  if (!identical(column, "CR")) {
    .bb_needs(data, column)
    data$CR <- data[[column]]
  }
  ids <- .ct_ids(data, id, caller)
  found <- .ct_match(data, by, sep, strip_quotes, ids, caller)
  links <- found$links[.bb_first_pairs(found$links$citing, found$links$cited, nrow(data)), , drop = FALSE]
  pointed <- split(ids[links$cited], factor(links$citing, levels = seq_len(nrow(data))))
  have <- \(tag) tag %in% names(data)
  papers <- data.frame(id = ids, stringsAsFactors = FALSE)
  papers$references <- unname(pointed)
  if (have("PY")) papers$year <- as.integer(.bb_number(data$PY))
  if (have("TI")) papers$title <- as.character(data$TI)
  if (have("SO")) papers$journal <- as.character(data$SO)
  if (have("DI")) papers$doi <- as.character(data$DI)
  if (have("TC")) papers$cited_by_count <- .bb_number(data$TC)
  label <- if (have("SR")) as.character(data$SR) else ids
  list(papers = papers, matching = found$summary, label = stats::setNames(label, ids), found = found, ids = ids)
}

#' Estimate local citation scores of papers and authors
#'
#' @description
#' The local citation score (LCS) of a paper is the number of papers of the
#' corpus that cite the paper. `citation_local()` gives the LCS
#' of papers and authors and the global citation score (GCS), the number of
#' citations in the database. The scores are computed by
#' [bibnets::local_citations()] from the matches of [reference_match()].
#'
#' @section Estimator:
#' The LCS of paper \eqn{i} is the number of distinct papers
#' \eqn{j \ne i}{j, j not equal to i,} with a reference matched to \eqn{i}. The
#' LCS of an author is the sum over the papers of the author, with full counting:
#' every author of a paper receives the whole score.
#'
#' @section Interpretation:
#' The LCS measures citation within the corpus and the GCS citation in the whole
#' database. A paper with a high GCS and a low LCS is cited mainly from outside
#' the corpus.
#'
#' @section Assumptions:
#' * Names that differ only in capitals or spacing are one author.
#' @inheritParams reference_match
#' @param references Column of the cited references. Default `"references"`,
#'   which also finds the column `CR`.
#' @param n Number of papers returned and drawn, the most locally cited first; a
#'   positive integer, or `Inf` or `"all"` for all papers. Default 20. The scores
#'   of authors include all papers for every `n`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or
#'   the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with three tables. `plot()` draws the local
#'   citation scores as bars.
#'
#'   `get_results(x, "local_citations")`, one row for each of the `n` papers with
#'   the highest LCS, with ties in the order of the data:
#'   * `id`: identifier of the paper;
#'   * `lcs`, `gcs`: local and global citation score;
#'   * `year`, `title`, `journal`, `doi`: year, title, source and DOI.
#'
#'   Columns absent from the data are omitted.
#'
#'   `get_results(x, "authors")`, one row per author, in descending order of LCS:
#'   * `author`: author;
#'   * `papers`: number of papers in the corpus;
#'   * `local_citations`: LCS of the author.
#'
#'   `get_results(x, "matching")`, one row per matching rule, as in
#'   [reference_match()].
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or authors; no reference; missing or repeated identifiers; `plot()` of a
#'   corpus without local citations.
#' * Error `scientometrics_missing_package`: package bibnets not installed.
#' * Warning `scientometrics_no_figure`: `plot = TRUE` for a corpus without local
#'   citations.
#' * Message: numbers of references by matching rule.
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
#'   AU = c("KIM J", "LEE A;KIM J", "CHO M"),
#'   TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
#'   PY = c(2018, 2020, 2021),
#'   TC = c(12, 5, 0),
#'   CR = c("SMITH J., OLD WORK, (2001)",
#'          "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
#'          "KIM J., LEARNING NETWORKS, J A, (2018); LEE A., KIM J., MAPS OF SCIENCE, J B, (2020)")
#' )
#' # Paper 1 is cited by papers 2 and 3 (LCS 2), paper 2 by paper 3 (LCS 1).
#' if (requireNamespace("bibnets", quietly = TRUE)) {
#'   scores <- citation_local(papers)
#'   print(scores)
#'   authors <- get_results(scores, "authors")
#'   print(authors)
#' }
#' @seealso [citation_historiograph()] for the citations among the most locally
#'   cited papers, [reference_match()] for the links themselves,
#'   [bibnets::local_citations()].
#' @export
citation_local <- function(data, references = "references", sep = ";", strip_quotes = TRUE, id = NULL,
                               by = c("doi", "title"), span = NULL, n = 20, cited = NULL, verbose = FALSE) {
  progress <- .bb_progress("citation_local", verbose)
  by <- .ct_by(by)
  n <- .bb_n(n)
  if (!(isTRUE(strip_quotes) || isFALSE(strip_quotes))) .bad_input("`strip_quotes` must be TRUE or FALSE")
  data <- .bb_cited(.bb_check(data), cited, "citation_local")
  .bb_needs_package("bibnets", "citation_local()")
  data <- .bb_span(data, span)
  progress$stage("the references matched to the papers")
  handed <- .ct_bibnets_data(data, references, by, sep, strip_quotes, id, "citation_local")
  progress$stage("the local citations counted")
  scores <- bibnets::local_citations(handed$papers, references = "references", sep = sep,
                                     strip_quotes = strip_quotes, id = "id")
  # The score of each paper given to each of its authors.
  long <- .ay_long(data, sep, "citation_local", years = FALSE)
  lcs <- scores$lcs[match(names(handed$label), scores$id)][long$paper]
  authors <- unique(long$author)
  code <- match(long$author, authors)
  per_author <- data.frame(author = authors, papers = tabulate(code, nbins = length(authors)),
                           local_citations = as.vector(rowsum(lcs, code, reorder = TRUE)), stringsAsFactors = FALSE)
  per_author <- per_author[order(-per_author$local_citations, -per_author$papers, per_author$author,
                                 method = "radix"), , drop = FALSE]
  rownames(per_author) <- NULL
  # The `n` papers most cited are the table: the papers asked for are the papers printed and drawn.
  .bb_result(.bb_head(scores, n), "local_citations", "papers",
             sprintf("Local citations: %s of %s papers are cited by another paper of the data",
                     format(sum(scores$lcs > 0L), big.mark = ","), format(nrow(scores), big.mark = ",")),
             list(tables = list(authors = per_author, matching = handed$matching), labels = handed$label),
             ranking = TRUE) |>
    .bb_done(progress)
}

# One bar for each paper of the table: the papers asked for with `n`, those no paper cites included (a bar of
# no length, with its 0). A table in which no paper is cited has nothing to show.
.bb_plot_local_citations <- function(table, about) {
  if (!any(table$lcs > 0L)) .bad_input("no paper is cited by another paper of the data")
  shown <- table
  shown$name <- make.unique(unname(about$labels[shown$id]))
  shown$value <- shown$lcs
  .bb_bars(shown, format(shown$lcs, big.mark = ",", trim = TRUE), NULL, "Local citations")
}

#' Construct the historiograph of a field
#'
#' @description
#' A historiograph shows the works most cited by a corpus in order of
#' publication year, with the citations among the works. `citation_historiograph()` selects the works with the
#' highest local citation score (LCS), the number of papers of the corpus that
#' cite the work. The tables are constructed by [bibnets::historiograph()] from
#' the matches of [reference_match()].
#'
#' By default, works outside the corpus are included. `outside = FALSE`
#' restricts the historiograph to the papers of the corpus.
#'
#' @section Identification of works:
#' A reference matched to a paper of the corpus is that paper. A reference that
#' matches several papers is assigned to the paper with the first identifier in
#' alphabetical order. A work outside the corpus is identified by the first
#' available of:
#' 1. the DOI;
#' 2. the identifier that forms the reference, such as an OpenAlex code;
#' 3. the first author, year and first page, or the start of the title, as in
#'    [reference_extract()].
#'
#' A reference without a DOI belongs to the work with a DOI when the references
#' with the same author, year and page state a single DOI. An unmatched
#' reference to the same work as references matched to one paper is also
#' assigned to that paper. When `by` excludes `"doi"`, unmatched references with
#' the DOI or identifier of a paper of the corpus are excluded, with a message.
#'
#' @section Selection of works:
#' Works with an LCS of at least `min_lcs` are ranked by LCS. Ties are resolved
#' by the order of the first citation in the data, or by the order of the papers
#' with `outside = FALSE`. The order of the rows can therefore change the works
#' selected at the last rank.
#'
#' Works without a year appear in the table and are omitted from the figure. The
#' table contains the ranking up to the `n`-th work with a year, and can
#' therefore exceed `n` rows. With fewer than `n` dated works, the table contains
#' the first `n` works and all dated works.
#'
#' @section Assumptions:
#' * Without `fetch = TRUE`, citations by works outside the corpus are absent.
#' @inheritParams citation_local
#' @param data A bibliography, one row per paper, with the cited references and
#'   the year (`PY`), and for the matching the first author (`AU`), title (`TI`)
#'   and DOI (`DI`).
#' @param n Number of works with a year, the most locally cited first; a positive
#'   integer, or `Inf` or `"all"` for all works. Default 20.
#' @param min_lcs Minimum LCS; a non-negative integer. Default 1. The value 0
#'   includes the papers of the corpus without local citations.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#' @param outside Whether to include works outside the corpus. Default `TRUE`.
#' @param cited_span With `outside = TRUE`, first and last publication year of the
#'   works outside the corpus, such as `c(2000, 2026)`; `NA` leaves an end open.
#'   Works outside the corpus without a year are then excluded. Papers of the
#'   corpus are always included. Default `NULL`, all years.
#' @param fetch With `outside = TRUE`, whether to retrieve the references of the
#'   selected works outside the corpus from OpenAlex. Requires data read from
#'   OpenAlex, with the identifiers of the cited works in `references_raw`; see
#'   [reference_resolve()]. Failed requests are repeated, with at most five
#'   attempts. Default `FALSE`.
#' @param key OpenAlex API key for `fetch = TRUE`. Default `NULL`, the key stored
#'   by [key_set()], if any.
#'
#' @return A `scientometrics_result` with three tables. `plot()` draws the works
#'   by year and the citations among them.
#'
#'   `get_results(x, "historiograph")`, one row per work, in descending order of
#'   LCS:
#'   * `id`: identifier of a paper of the corpus, or the identity of a work
#'     outside the corpus with the prefix `doi:`, `id:` or `work:`;
#'   * `lcs`: local citation score;
#'   * `in_data`: whether the work is a paper of the corpus;
#'   * `gcs`, `year`, `title`, `journal`, `doi`: citations in the database, year,
#'     title, source and DOI, for columns present in the data; `NA` when unknown;
#'   * `references_read`: with `fetch = TRUE`, whether the references of the work
#'     are known.
#'
#'   `get_results(x, "edges")`, one row per citation of a selected work:
#'   * `from`, `to`: citing and cited work; the citing work can be any paper of
#'     the corpus;
#'   * `year_from`, `year_to`: publication years of the two works.
#'
#'   `get_results(x, "matching")`, one row per matching rule, as in
#'   [reference_match()].
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column of references
#'   or years; no reference; missing or repeated identifiers; `outside = TRUE`
#'   with a version of bibnets without this option; `fetch = TRUE` without
#'   OpenAlex identifiers; `plot()` without a dated work.
#' * Error `scientometrics_missing_package`: package bibnets not installed, or
#'   httr2 with `fetch = TRUE`.
#' * Warning `scientometrics_openalex_failed`: references of a work not retrieved
#'   from OpenAlex. The work has `references_read` `FALSE`.
#' * Warning `scientometrics_no_figure`: `plot = TRUE` without a dated work.
#' * Message: numbers of matched references, of works outside the corpus and of
#'   works without a year.
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
#'   AU = c("KIM J", "LEE A;KIM J", "CHO M"),
#'   TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
#'   PY = c(2018, 2020, 2021),
#'   CR = c("SMITH J., OLD WORK, (2001)",
#'          "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
#'          paste("KIM J., LEARNING NETWORKS, J A, (2018)",
#'                "LEE A., KIM J., MAPS OF SCIENCE, J B, (2020)", sep = "; "))
#' )
#' # Papers 1 and 2 are cited; paper 3 cites both and is kept only as a citer.
#' # The works outside the data need a bibnets that reads them.
#' if (requireNamespace("bibnets", quietly = TRUE) &&
#'     "outside" %in% names(formals(bibnets::historiograph))) {
#'   history <- citation_historiograph(papers, n = 5)
#'   print(history)
#'   edges <- get_results(history, "edges")
#'   print(edges)
#' }
#' @seealso [citation_local()] for the scores of every paper and author,
#'   [reference_match()] for the links, [bibnets::historiograph()].
#' @export
citation_historiograph <- function(data, n = 20, min_lcs = 1, references = "references", sep = ";", strip_quotes = TRUE,
                                   id = NULL, by = c("doi", "title"), span = NULL, outside = TRUE, cited_span = NULL,
                                   fetch = FALSE, key = NULL, plot = FALSE, cited = NULL) {
  by <- .ct_by(by)
  n <- .bb_n(n)
  min_lcs <- .ch_min_lcs(min_lcs)
  if (!(isTRUE(strip_quotes) || isFALSE(strip_quotes))) .bad_input("`strip_quotes` must be TRUE or FALSE")
  if (!(isTRUE(outside) || isFALSE(outside))) .bad_input("`outside` must be TRUE or FALSE")
  if (!(isTRUE(fetch) || isFALSE(fetch))) .bad_input("`fetch` must be TRUE or FALSE")
  data <- .bb_cited(.bb_check(data), cited, "citation_historiograph")
  .bb_needs_package("bibnets", "citation_historiograph()")
  data <- .bb_span(data, span)
  .bb_needs(data, "PY")
  # The column of the references is read once, here: the matching, the works outside the data and what is
  # asked of OpenAlex all read `CR` from now on, whatever the column is called.
  .bb_one_string(references, "references")
  column <- .bb_tag_names(references)
  .bb_needs(data, column)
  data$CR <- data[[column]]
  handed <- .ct_bibnets_data(data, "CR", by, sep, strip_quotes, id, "citation_historiograph")
  # bibnets is asked for every work, in its order; how many of them are kept is decided here, once the years
  # are known (.ch_keep()).
  every <- .Machine$integer.max
  if (!outside) {
    history <- bibnets::historiograph(handed$papers, n = every, min_lcs = min_lcs, references = "references",
                                      sep = sep, strip_quotes = strip_quotes, id = "id")
    history$nodes$in_data <- rep(TRUE, nrow(history$nodes))
    history <- .ch_keep(history, n)
    labels <- .ch_labels(history$nodes$id, handed$label[history$nodes$id], history$nodes$year)
    return(.drawn(.ch_result(history, handed$matching, labels, min_lcs, n), plot))
  }
  if (!"outside" %in% names(formals(bibnets::historiograph))) {
    .bad_input("the works outside the data need bibnets 0.7.1 or later; `outside = FALSE` reads the papers of the data alone")
  }
  if (!is.null(cited_span)) .rf_check_span(cited_span)
  cited <- .ch_cited(data, handed, cited_span)
  ranked <- \(works) {
    history <- bibnets::historiograph(cited$papers, n = every, min_lcs = min_lcs, references = "references", id = "id",
                                      strip_quotes = FALSE, outside = TRUE, works = works)
    .ch_keep(.ch_dated(.ch_uncited(history, handed$papers, min_lcs), cited), n)
  }
  history <- ranked(cited$works)
  fetched <- NULL
  if (fetch) {
    fetched <- .ch_fetch(data, cited, history$nodes$id[!history$nodes$in_data], key, sep, strip_quotes)
    known <- cited$works
    known$references <- rep(list(character()), nrow(known))
    known$references[match(fetched$id, known$id)] <- fetched$references
    history <- ranked(known)
    history$nodes$references_read <- history$nodes$in_data | history$nodes$id %in% fetched$id[fetched$read]
  }
  written <- ifelse(history$nodes$in_data, handed$label[history$nodes$id], cited$written[history$nodes$id])
  labels <- .ch_labels(history$nodes$id, written, history$nodes$year)
  among <- sum(history$edges$from %in% history$nodes$id)
  message(sprintf("citation_historiograph: %s of the %s works kept are outside the data; %s citations join two of the works kept%s",
                  format(sum(!history$nodes$in_data)), format(nrow(history$nodes)), format(among, big.mark = ","),
                  if (fetch) {
                    sprintf(", %s of them read from the reference lists OpenAlex holds of %s works outside the data",
                            format(sum(history$edges$from %in% history$nodes$id[!history$nodes$in_data]), big.mark = ","),
                            format(sum(fetched$read)))
                  } else if (any(!history$nodes$in_data)) {
                    "; what a work outside the data cites is not known without `fetch = TRUE`"
                  } else ""))
  .drawn(.ch_result(history, handed$matching, labels, min_lcs, n), plot)
}

# `min_lcs` as the historiograph takes it: one whole number of 0 or more.
.ch_min_lcs <- function(min_lcs) {
  ok <- is.numeric(min_lcs) && length(min_lcs) == 1L && is.finite(min_lcs) && min_lcs >= 0 &&
    isTRUE(all.equal(min_lcs, round(min_lcs)))
  if (!ok) .bad_input("`min_lcs` must be one whole number, 0 or more")
  min_lcs
}

# The result of the historiograph: the works kept, the citations of them, and how the references were matched.
# The works without a year, and the citations between two works kept that cannot be drawn for it, are counted
# in a message and kept with the result (`unplaced`).
.ch_result <- function(history, matching, labels, min_lcs, n) {
  unplaced <- .ch_unplaced(history$nodes, history$edges)
  if (unplaced[["works"]] > 0L) {
    message(sprintf(paste0("citation_historiograph: %s of the %s works kept %s no year: %s in the table with `year = NA` ",
                           "and cannot be set on the axis of the years; %s between two works kept %s not drawn for it"),
                    format(unplaced[["works"]]), format(nrow(history$nodes)), if (unplaced[["works"]] == 1L) "has" else "have",
                    if (unplaced[["works"]] == 1L) "it stays" else "they stay",
                    .ch_count(unplaced[["links"]], "citation"), if (unplaced[["links"]] == 1L) "is" else "are"))
  }
  .bb_result(history$nodes, "historiograph", "papers",
             sprintf("Historiograph: %s works cited by %s of the data or more, %s citations of them",
                     format(nrow(history$nodes), big.mark = ","),
                     if (min_lcs == 1) "1 paper" else paste(format(min_lcs), "papers"),
                     format(nrow(history$edges), big.mark = ",")),
             list(tables = list(edges = history$edges, matching = matching), labels = labels, asked = n,
                  unplaced = unplaced),
             ranking = TRUE)
}

# A count with its noun: "1 citation", "2 citations".
.ch_count <- function(count, noun) sprintf("%s %s%s", format(count, big.mark = ","), noun, if (count == 1L) "" else "s")

# What cannot be set on the axis of the years: the `works` of the table without a year, and the `links` between
# two works of the table of which one has no year.
.ch_unplaced <- function(nodes, edges) {
  undated <- nodes$id[is.na(nodes$year)]
  between <- edges$from %in% nodes$id & edges$to %in% nodes$id
  c(works = length(undated), links = sum(between & (edges$from %in% undated | edges$to %in% undated)))
}

# The works kept, of a ranking of every work: the ranking down to the `n`-th work with a year, so that a work
# without a year, which cannot be drawn, does not take the place of one that can. When fewer than `n` works
# have a year: the first `n` works and every work with a year. The citations kept are those of the works kept.
.ch_keep <- function(history, n) {
  dated <- which(!is.na(history$nodes$year))
  count <- nrow(history$nodes)
  rows <- if (is.infinite(n)) count else if (length(dated) >= n) dated[n] else min(count, max(n, dated))
  nodes <- history$nodes[seq_len(rows), , drop = FALSE]
  edges <- history$edges[history$edges$to %in% nodes$id, , drop = FALSE]
  rownames(nodes) <- NULL
  rownames(edges) <- NULL
  list(nodes = nodes, edges = edges)
}

# `min_lcs = 0` keeps the papers of the data that nobody cites, as it does for the papers of the data alone:
# bibnets ranks the works that are cited, and the uncited papers follow them here, in the order of the data.
.ch_uncited <- function(history, papers, min_lcs) {
  uncited <- papers[!papers$id %in% history$nodes$id, , drop = FALSE]
  if (min_lcs > 0 || nrow(uncited) == 0L) return(history)
  held <- c(id = "id", gcs = "cited_by_count", year = "year", title = "title", journal = "journal", doi = "doi")
  rows <- data.frame(id = uncited$id, lcs = rep(0L, nrow(uncited)), in_data = rep(TRUE, nrow(uncited)),
                     stringsAsFactors = FALSE)
  filled <- lapply(stats::setNames(nm = setdiff(names(history$nodes), names(rows))), \(column) {
    value <- uncited[[held[[column]]]]
    if (column %in% c("gcs", "year")) as.integer(value) else as.character(value)
  })
  history$nodes <- rbind(history$nodes, data.frame(rows, filled, stringsAsFactors = FALSE)[names(history$nodes)])
  history
}

# The years of the works as they are known here. bibnets reads the year of a work it was given none for out of
# its identifier, which is right for a key ("WING|2006|P33") and wrong for a DOI that holds four digits.
.ch_dated <- function(history, cited) {
  year_of <- c(stats::setNames(cited$papers$year, cited$papers$id), stats::setNames(cited$works$year, cited$works$id))
  history$nodes$year <- as.integer(unname(year_of[history$nodes$id]))
  history$edges$year_from <- as.integer(unname(year_of[history$edges$from]))
  history$edges$year_to <- as.integer(unname(year_of[history$edges$to]))
  history$edges <- history$edges[order(history$edges$year_from, history$edges$year_to, history$edges$from,
                                       history$edges$to, method = "radix"), , drop = FALSE]
  history
}

# The name a work has in the figure: the family name of its first author and its year, "Wing, 2006". `written`
# is the label of a paper of the data ("WING JM, 2006, COMMUN ACM") or a reference as written.
.ch_labels <- function(ids, written, years) {
  # Signs that are not of a name are left out first: OpenAlex writes some names with invisible marks of direction.
  author <- trimws(gsub("[^[:alnum:][:space:]'.-]", "", sub(",.*$", "", as.character(written))))
  # A name written in full ends with the family name; one written with initials begins with it. An identifier
  # that was never written as a reference ("W7097357612") stays as it is.
  initials <- grepl(" ([[:upper:]]\\.?-?){1,3}$", author)
  family <- ifelse(initials, sub(" ([[:upper:]]\\.?-?){1,3}$", "", author), sub("^.* ", "", author))
  family <- ifelse(family == toupper(family), .bb_title_case(tolower(family)), family)
  stats::setNames(ifelse(is.na(years), family, sprintf("%s, %s", family, years)), ids)
}

# A DOI as the identity of a work: lower case, no resolver in front.
.ch_doi <- function(doi) tolower(.ct_doi(doi))

# Which work each distinct reference is, apart from the matching: `doi`, `token` (the identity of the work:
# "doi:" and its DOI, else "id:" and the identifier the reference is, else "work:" and the key of
# `references()`; NA when the reference names no work) and `year`. A reference without a DOI is the work of the
# one DOI the references of its key state, when they state one and only one: under a key with two DOIs it
# cannot be placed and keeps the key. The key is made without the DOIs, which are an identity of their own here.
.ch_identity <- function(spellings) {
  parsed <- .rf_parse(spellings)
  doi <- .ch_doi(parsed$doi)
  identifier <- .ct_identifier(spellings)
  parsed$doi <- rep(NA_character_, nrow(parsed))
  key <- as.vector(.rf_work(parsed, "work"))
  token <- ifelse(!is.na(doi), paste0("doi:", doi),
                  ifelse(!is.na(identifier), paste0("id:", identifier),
                         ifelse(is.na(key), NA_character_, paste0("work:", key))))
  stated <- !is.na(doi) & !is.na(key)
  one_doi <- vapply(split(token[stated], key[stated]), \(tokens) {
    if (length(unique(tokens)) == 1L) tokens[1L] else NA_character_
  }, character(1))
  bare <- which(is.na(doi) & is.na(identifier) & !is.na(key))
  joined <- unname(one_doi[key[bare]])
  token[bare[!is.na(joined)]] <- joined[!is.na(joined)]
  data.frame(doi = doi, token = token, year = parsed$year, stringsAsFactors = FALSE)
}

# The papers with every work they cite, in the data or not, from the one matching of the call (`handed$found`,
# made under the caller's `by` and `strip_quotes`). See "Which work a reference is" in citation_historiograph().
.ch_cited <- function(data, handed, cited_span = NULL) {
  ids <- handed$ids
  found <- handed$found
  long <- found$cited
  spellings <- unique(long$reference)
  # Every paper a reference fits, the paper that holds it included. Of several, the one whose identifier comes
  # first in sorted order is the paper cited: the order of the rows decides nothing.
  fits <- unique(rbind(found$links[c("reference", "cited")],
                       data.frame(reference = found$itself$reference, cited = found$itself$citing,
                                  stringsAsFactors = FALSE)))
  fits <- fits[order(fits$reference, ids[fits$cited], method = "radix"), , drop = FALSE]
  several <- unique(fits$reference[duplicated(fits$reference)])
  fits <- fits[!duplicated(fits$reference), , drop = FALSE]
  paper <- fits$cited[match(spellings, fits$reference)]
  identity <- .ch_identity(spellings)
  # A reference that was not matched is the paper of the data when it is the same work as references matched
  # to one paper, and only one.
  matched <- !is.na(paper) & !is.na(identity$token)
  one_paper <- vapply(split(paper[matched], identity$token[matched]), \(papers) {
    if (length(unique(papers)) == 1L) papers[1L] else NA_integer_
  }, integer(1))
  open <- which(is.na(paper) & !is.na(identity$token))
  paper[open] <- unname(one_paper[identity$token[open]])
  # A reference that states the DOI or the identifier of a paper of the data, and that the rules asked for do
  # not make that paper, is neither that paper nor another work.
  column <- \(tag) if (tag %in% names(data)) as.character(data[[tag]]) else character()
  of_papers <- c(paste0("doi:", stats::na.omit(.ch_doi(column("DI")))),
                 paste0("id:", stats::na.omit(.ct_identifier(column("UT")))))
  unmatched <- is.na(paper) & identity$token %in% of_papers
  at <- match(long$reference, spellings)
  long$cited_year <- identity$year[at]
  long$work <- ifelse(is.na(paper[at]), identity$token[at], ids[paper[at]])
  long$in_data <- !is.na(paper[at])
  if (length(several) > 0L) {
    message(sprintf(paste0("citation_historiograph: %s fit two papers of the data or more; each is read as the paper ",
                           "whose identifier comes first in sorted order"),
                    .ch_count(sum(long$reference %in% several), "reference")))
  }
  if (any(unmatched[at])) {
    message(sprintf(paste0("citation_historiograph: %s the DOI or the identifier of a paper of the data that `by` does not ",
                           "match %s to; left out"),
                    sub("s$", "s state", sub("e$", "e states", .ch_count(sum(unmatched[at]), "reference"))),
                    if (sum(unmatched[at]) == 1L) "it" else "them"))
  }
  # Every appearance with the work it is, kept for what is asked of OpenAlex.
  appearances <- long[!is.na(long$work) & !unmatched[at], , drop = FALSE]
  # A paper does not cite itself, and cites a work once.
  long <- appearances[!(appearances$in_data & appearances$work == ids[appearances$paper]), , drop = FALSE]
  long <- long[!duplicated(long[c("paper", "work")]), , drop = FALSE]
  outside <- long[!long$in_data, , drop = FALSE]
  # The year of a work outside the data: the year its references give most often, the earliest of those level.
  year_of <- vapply(split(outside$cited_year, outside$work), \(year) {
    year <- year[!is.na(year)]
    if (length(year)) as.integer(names(which.max(table(year)))) else NA_integer_
  }, integer(1))
  # A work outside the data published before or after `cited_span` is left out; a paper of the data never is.
  # An open end (NA) is no bound; a work without a year lies in no span.
  if (!is.null(cited_span)) {
    year <- unname(year_of[long$work])
    within <- !is.na(year) & (is.na(cited_span[1L]) | year >= cited_span[1L]) &
      (is.na(cited_span[2L]) | year <= cited_span[2L])
    long <- long[long$in_data | within, , drop = FALSE]
    outside <- long[!long$in_data, , drop = FALSE]
  }
  papers <- handed$papers
  papers$references <- unname(split(long$work, factor(long$paper, levels = seq_len(nrow(papers)))))
  works <- data.frame(id = unique(outside$work), stringsAsFactors = FALSE)
  works$year <- as.integer(unname(year_of[works$id]))
  # A work is shown under the reference written most often, the first in code-point order of those level.
  key <- .bb_pair_key(outside$work, outside$reference)
  once <- !duplicated(key)
  uses <- outside[once, c("work", "reference")]
  uses$times <- tabulate(match(key, key[once]), nbins = sum(once))
  uses <- uses[order(uses$work, -uses$times, uses$reference, method = "radix"), , drop = FALSE]
  uses <- uses[!duplicated(uses$work), , drop = FALSE]
  list(papers = papers, works = works, written = stats::setNames(uses$reference, uses$work), appearances = appearances)
}

# What the works outside the data cite, from OpenAlex: for data whose references were OpenAlex identifiers
# (`references_raw`), the reference lists of `wanted` are asked for and written with the names of the works here.
# One row per work of `wanted`: `id`, `references` (a list of the works it cites, as they are named here) and
# `read` (whether OpenAlex gave its list). A work whose request failed, or that the data holds no OpenAlex
# identifier for, is not read: its list is empty and `read` is FALSE, which is not a work that cites nothing.
.ch_fetch <- function(data, cited, wanted, key, sep = ";", strip_quotes = TRUE) {
  .bb_needs_package("httr2", "reading from OpenAlex what the works outside the data cite")
  raw <- if ("references_raw" %in% names(data)) as.character(data$references_raw) else NULL
  own <- if ("source_id" %in% names(data)) sub("^.*/", "", as.character(data$source_id)) else NULL
  if (is.null(raw) || !any(grepl("W[0-9]+", raw))) {
    .bad_input("`fetch = TRUE` needs data read from OpenAlex, with the identifiers of the cited works in `references_raw`")
  }
  cut <- \(cells, at) lapply(strsplit(cells, at, fixed = TRUE), \(piece) sub("^https?://openalex\\.org/", "", trimws(piece)))
  identifiers <- cut(raw, ";")
  as_written <- cut(as.character(data$CR), sep)
  if (isTRUE(strip_quotes)) as_written <- lapply(as_written, \(piece) trimws(gsub(.ct_quotes, "", piece, perl = TRUE)))
  lined <- !is.na(raw) & lengths(identifiers) == lengths(as_written)
  # Each identifier and the work it is here: by the reference it was written as, in the same place of the list.
  pairs <- data.frame(paper = rep.int(which(lined), lengths(identifiers[lined])), openalex = unlist(identifiers[lined]),
                      reference = unlist(as_written[lined]), stringsAsFactors = FALSE)
  keyed <- .bb_pair_key(c(pairs$paper, cited$appearances$paper), c(pairs$reference, cited$appearances$reference))
  at <- match(keyed[seq_len(nrow(pairs))], keyed[nrow(pairs) + seq_len(nrow(cited$appearances))])
  pairs$work <- cited$appearances$work[at]
  pairs <- pairs[!is.na(pairs$work), , drop = FALSE]
  pairs <- pairs[order(pairs$openalex, pairs$work, method = "radix"), , drop = FALSE]
  pairs <- pairs[!duplicated(pairs$openalex), , drop = FALSE]
  here <- c(stats::setNames(pairs$work, pairs$openalex), if (!is.null(own)) stats::setNames(cited$papers$id, own))
  asked <- pairs[pairs$work %in% wanted & grepl("^W[0-9]+$", pairs$openalex), , drop = FALSE]
  asked <- asked[!duplicated(asked$work), , drop = FALSE]
  if (is.null(key)) key <- tryCatch(key_get(provider = "openalex", ask = FALSE), scientometrics_no_key = \(none) NULL)
  answers <- .ch_reference_lists(asked$openalex, key)
  failed <- answers$status[is.na(answers$status) | answers$status != 200L]
  unknown <- setdiff(wanted, asked$work)
  if (length(failed) > 0L) {
    reasons <- table(ifelse(is.na(failed), "no answer", sprintf("HTTP %d", failed)))
    warning(warningCondition(
      sprintf(paste0("citation_historiograph: the reference lists of %d of %d works could not be read from OpenAlex (%s); ",
                     "they are marked as not read (`references_read`): what they cite is not known, which is not ",
                     "the same as citing nothing"),
              length(failed), nrow(asked), paste(sprintf("%s: %d", names(reasons), as.integer(reasons)), collapse = ", ")),
      class = "scientometrics_openalex_failed", call = NULL))
  }
  if (length(unknown) > 0L) {
    message(sprintf("citation_historiograph: the data holds no OpenAlex identifier for %d of the works outside it; their reference lists are not read",
                    length(unknown)))
  }
  listed <- lapply(answers$lists, \(openalex) unname(stats::na.omit(unique(here[openalex]))))
  at <- match(wanted, asked$work)
  references <- rep(list(character()), length(wanted))
  references[!is.na(at)] <- unname(listed[at[!is.na(at)]])
  data.frame(id = wanted, read = !is.na(at) & unname(answers$status[at]) %in% 200L, stringsAsFactors = FALSE) |>
    within(references <- references)
}

# The seconds waited before a request to OpenAlex that failed for a time is made again.
.ch_backoff <- function(attempt) 2 * attempt

# The reference lists OpenAlex holds of the works `ids`, each asked for by itself, since the list of works
# leaves some out: `lists` (named by identifier: the identifiers a work cites, character(0) for a work that
# cites nothing, NULL for a work that could not be read) and `status` (the HTTP status of the last answer, NA
# when there was none). A request that fails for a time (429 with a short wait asked for, 5xx, a dropped
# connection) is made again, five times at most; a failure is never an empty list.
.ch_reference_lists <- function(ids, key) {
  answers <- lapply(ids, \(id) {
    request <- httr2::request(paste0("https://api.openalex.org/works/", id))
    request <- httr2::req_url_query(request, select = "id,referenced_works", api_key = key)
    request <- httr2::req_user_agent(request, "scientometrics (R package)")
    request <- httr2::req_timeout(request, .au_timeout)
    request <- httr2::req_retry(request, max_tries = 5, retry_on_failure = TRUE, backoff = .ch_backoff,
                                is_transient = \(response) {
                                  status <- httr2::resp_status(response)
                                  status >= 500L || (status == 429L && .au_wait(response) <= .au_timeout)
                                })
    request <- httr2::req_throttle(request, capacity = 8, fill_time_s = 1, realm = "api.openalex.org")
    request <- httr2::req_error(request, is_error = \(response) FALSE)
    # A connection that fails every time gives no answer: it is recorded as such, with the works not read.
    response <- tryCatch(httr2::req_perform(request), httr2_failure = \(failure) NULL)
    if (is.null(response)) return(list(status = NA_integer_, listed = NULL))
    status <- httr2::resp_status(response)
    if (status != 200L) return(list(status = status, listed = NULL))
    cited <- unlist(httr2::resp_body_json(response)$referenced_works, use.names = FALSE)
    list(status = status, listed = sub("^.*/", "", as.character(cited %||% character())))
  })
  list(lists = stats::setNames(lapply(answers, \(answer) answer$listed), ids),
       status = stats::setNames(vapply(answers, \(answer) as.integer(answer$status), integer(1)), ids))
}

# The level of each work in the figure, 1 to the number of works: each has a level of its own, so that the
# height is used evenly, and works that cite each other are set near. Begun from the most cited in the middle,
# each work is moved toward the mean level of the works it is joined to, and the levels are ranked again.
# The works are taken in the order of their identifiers, whatever their number, so that the levels do not
# depend on the order given.
.ch_levels <- function(ids, from, to, cited) {
  count <- length(ids)
  if (count == 0L) return(integer())
  given <- ids
  sorted <- order(ids, method = "radix")
  ids <- ids[sorted]
  cited <- cited[sorted]
  # The most cited in the middle, the next above and below it in turn.
  by_cited <- order(-cited, ids, method = "radix")
  side <- rep_len(c(1, -1), count) * ceiling((seq_len(count) - 1) / 2)
  level <- numeric(count)
  level[by_cited] <- rank(side, ties.method = "first")
  a <- match(from, ids)
  b <- match(to, ids)
  joined <- lapply(seq_len(count), \(i) c(b[a == i], a[b == i]))
  settled <- Reduce(\(level, pass) {
    toward <- vapply(seq_len(count), \(i) if (length(joined[[i]])) mean(level[joined[[i]]]) else level[i], numeric(1))
    rank(0.5 * level + 0.5 * toward, ties.method = "first")
  }, seq_len(30L), level)
  as.integer(settled[match(given, ids)])
}

# The historiograph: the years from left to right, each work on a level of its own with its name on it, and a
# curve for each citation between two works kept. A work of the data has a dark rim; one outside it has none.
# A work without a year cannot be set on the axis: it is not drawn, and a note under the figure counts these
# works and the citations between two works kept that are not drawn for it.
.bb_plot_historiograph <- function(table, about) {
  unplaced <- .ch_unplaced(table, about$tables$edges)
  table <- table[!is.na(table$year), , drop = FALSE]
  if (nrow(table) == 0L) .bad_input("no work with a year is kept in the historiograph")
  note <- if (unplaced[["works"]] > 0L) {
    sprintf("Not drawn: %s without a year, and %s between two works kept.", .ch_count(unplaced[["works"]], "work"),
            .ch_count(unplaced[["links"]], "citation"))
  }
  edges <- about$tables$edges
  edges <- edges[edges$from %in% table$id & edges$to %in% table$id, , drop = FALSE]
  table$level <- .ch_levels(table$id, edges$from, edges$to, table$lcs)
  table$label <- unname(about$labels[table$id])
  table$where <- factor(ifelse(table$in_data %||% TRUE, "In the data", "Outside the data"),
                        levels = c("In the data", "Outside the data"))
  edges$x <- table$year[match(edges$to, table$id)]
  edges$y <- table$level[match(edges$to, table$id)]
  edges$xend <- table$year[match(edges$from, table$id)]
  edges$yend <- table$level[match(edges$from, table$id)]
  # A citation within one year and one level has no length to draw.
  edges <- edges[edges$x != edges$xend | edges$y != edges$yend, , drop = FALSE]
  years <- seq(min(table$year), max(table$year))
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$level)) +
    ggplot2::geom_curve(data = edges, ggplot2::aes(x = .data$x, y = .data$y, xend = .data$xend, yend = .data$yend),
                        inherit.aes = FALSE, curvature = 0.12, colour = "#B5B5B5", linewidth = .bb_lw(0.5)) +
    ggplot2::geom_point(ggplot2::aes(colour = .data$where), shape = 21, size = 10, fill = "#56B4E9",
                        stroke = .bb_lw(1.1)) +
    ggplot2::scale_colour_manual(values = c("In the data" = "#000000", "Outside the data" = "#56B4E9"),
                                 name = NULL, drop = FALSE) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label), size = .bb_label_size, colour = "#D55E00",
                       fontface = "bold") +
    ggplot2::scale_x_continuous(breaks = if (length(years) <= 20L) years else .bb_whole_breaks(10L),
                                expand = ggplot2::expansion(mult = 0.08)) +
    ggplot2::scale_y_continuous(breaks = NULL, expand = ggplot2::expansion(mult = 0.08)) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(x = NULL, y = NULL, caption = note) +
    .bb_theme() +
    ggplot2::theme(legend.position = if (all(table$in_data %||% TRUE)) "none" else "top",
                   panel.grid.major.y = ggplot2::element_blank(),
                   panel.background = ggplot2::element_rect(fill = "#F4F5F7", colour = NA),
                   axis.text.x = ggplot2::element_text(face = "bold"),
                   axis.line.x = ggplot2::element_line(colour = "#B5B5B5", linewidth = .bb_lw(2)))
}
