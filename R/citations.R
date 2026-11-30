# ---- citations: authors over time, cited references, local citations, RPYS -----
#
# Six verbs on the cited references (CR) and the papers of a bibliography:
#   author_production()   the papers and citations of the top authors by year
#   cited_references()    the references and the cited authors most cited
#   reference_years()     reference publication year spectroscopy
#   match_references()    which references point to a paper of the data
#   local_citations_of()  local citation scores, through bibnets
#   historiograph_of()    the historiograph, through bibnets
#
# The references are split on `sep` and nothing else: a reference is one piece
# of the cell, as bibliometrix reads it. What identifies a reference (its year,
# its DOI) is read by .rf_parse() of R/references_clean.R.

# ---- reading the references -------------------------------------------------------

# The quote characters bibnets strips from the ends of a reference (strip_quotes).
.ct_quotes <- "^[\"'\u2018\u2019\u201c\u201d`]+|[\"'\u2018\u2019\u201c\u201d`]+$"

# The references of every paper, one row each: `paper` (the row of the data) and
# `reference` (the text, both ends trimmed). Empty pieces are not references.
.ct_split <- function(references, sep, strip_quotes = FALSE) {
  pieces <- strsplit(as.character(references), sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  text <- trimws(unlist(pieces, use.names = FALSE))
  if (isTRUE(strip_quotes)) text <- trimws(gsub(.ct_quotes, "", text, perl = TRUE))
  keep <- !is.na(text) & nzchar(text)
  data.frame(paper = paper[keep], reference = text[keep], stringsAsFactors = FALSE)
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

# A name of a cited author as Scopus writes it: family name(s), then initials,
# with or without stops ("HODGES C.", "DE MIRANDA D.M.", "MCLEOD P").
.ct_name_piece <- "^[\\p{L}][\\p{L}'\u2019 .-]*? (?:(?:\\p{Lu}\\.[ -]?)+|\\p{Lu}{1,2}\\.?)$"

# The authors of each reference: the pieces between commas at its start that
# are names, up to the first that is not (the title). "ET AL." is not a name.
# One row per author of a reference: `reference` (its index) and `author`.
.ct_reference_authors <- function(reference) {
  pieces <- strsplit(reference, ",", fixed = TRUE)
  index <- rep.int(seq_along(pieces), lengths(pieces))
  piece <- trimws(unlist(pieces, use.names = FALSE))
  named <- grepl(.ct_name_piece, piece, perl = TRUE) & !grepl("^ET AL\\.?$", piece, ignore.case = TRUE)
  # A piece is an author while no piece before it in its reference failed to be one.
  failed <- cumsum(!named)
  start <- !duplicated(index)
  before <- (failed - !named)[start][match(index, index[start])]
  leading <- named & failed - before == 0L
  data.frame(reference = index[leading], author = .ct_name(piece[leading]), stringsAsFactors = FALSE)
}

# A name for counting: capitals, signs as spaces, single spaces ("LOPEZ PERNAS S").
.ct_name <- function(name) trimws(gsub("[[:space:]]+", " ", gsub("[[:punct:]]", " ", toupper(name))))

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
  doi <- toupper(trimws(as.character(doi)))
  doi <- sub("^HTTPS?://(DX\\.)?DOI\\.ORG/", "", doi)
  doi <- sub("^DOI:? *", "", doi)
  doi[!is.na(doi) & !grepl("^10\\.", doi)] <- NA_character_
  doi
}

# ---- author_production --------------------------------------------------------------

#' The production of the top authors over time
#'
#' @description
#' For the authors with most papers: their papers and the citations of
#' those papers in each year. The table `bibliometrix::authorProdOverTime()`
#' returns as `dfAU`, with the papers behind it as `dfPapersAU`.
#'
#' @details
#' The authors are ranked by their papers in the data (ties by name), and
#' the `n` first are followed. For each author and year: `papers`,
#' `citations` (the sum of the papers' `TC`, the citations the database
#' gives at the time of the export) and `citations_per_year` (the sum over
#' the papers of `TC / (current_year - year + 1)`).
#'
#' A name written twice on one paper is one author of it, with a message;
#' bibliometrix counts it twice. A paper without a year is left out, with a
#' message, as bibliometrix leaves it out. A paper without `TC` makes its
#' cells `NA`. The papers are those of the data: on an export about one
#' topic they are the author's papers on that topic, not the author's work.
#'
#' @inheritParams frequencies
#' @param n How many authors to follow, those with most papers first.
#'   Default 10, as in bibliometrix.
#' @param current_year The year citations per year are counted to. Default:
#'   this year, as bibliometrix does.
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$production` has one row per author and year with a paper: `author`,
#'   `rank` (of the author by papers), `year`, `papers`, `citations` and
#'   `citations_per_year`, by rank then year. `x$papers` has one row per
#'   paper of a followed author: `author`, `year`, `paper` (`SR`, the label
#'   of the paper), `title`, `source`, `doi`, `citations` and
#'   `citations_per_year`, by rank then latest year first. `plot(x)` draws
#'   the years of each author, the point sized by papers and shaded by
#'   citations per year.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `n`, `current_year`
#' or `sep`, when `AU` or `PY` is absent, or when no paper has an author and
#' a year.
#'
#' @references
#' Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
#' comprehensive science mapping analysis. *Journal of Informetrics*, 11(4),
#' 959-975. \doi{10.1016/j.joi.2017.08.007}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M;KIM J"),
#'   PY = c(2020, 2021, 2021, 2022),
#'   TC = c(10, 4, 6, 0)
#' )
#' production <- author_production(papers, n = 2, current_year = 2025)
#' production
#' production$papers
#' @seealso [author_positions()], [hindex()]
#' @export
author_production <- function(data, n = 10, current_year = as.numeric(format(Sys.Date(), "%Y")), sep = ";",
                              span = NULL, remove = NULL) {
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  .bb_whole(n, "n")
  .bb_whole(current_year, "current_year")
  long <- .ay_long(data, sep, "author_production")
  if (!is.null(remove)) {
    long <- long[!.bb_removed(long$author, remove, "plain", "authors", "author_production"), , drop = FALSE]
    if (nrow(long) == 0L) .bad_input("no author is left after `remove`")
  }
  authors <- unique(long$author)
  papers_of <- tabulate(match(long$author, authors), nbins = length(authors))
  ranked <- authors[order(-papers_of, authors, method = "radix")]
  followed <- utils::head(ranked, n)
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

#' The most cited references and the most cited authors of references
#'
#' @description
#' Counts the cited references of the papers: which references are cited
#' most (`field = "article"`), or which authors of references
#' (`field = "author"`). What `bibliometrix::citations()` returns.
#'
#' @details
#' A reference is one piece of `CR` split on `sep`, both ends trimmed. Two
#' spellings of one work are two references: [clean_references()] comes
#' first when that matters. `citations` counts appearances, as bibliometrix
#' does: a paper that lists a reference twice counts twice. `papers` counts
#' the citing papers.
#'
#' The authors of a reference are the names at its start, each between
#' commas, written as Scopus writes them: family name, then initials with
#' or without stops (`HODGES C.`, `DE MIRANDA D.M.`, `MCLEOD P`). The first
#' piece that is not such a name ends them; `ET AL.` is not a name. A
#' reference without authors (an organisation, a report) names none. A
#' name is counted in capitals with its signs as spaces (`LOPEZ PERNAS S`),
#' as bibliometrix writes it. Initials are what tell two authors of one
#' family name apart: two authors with the same family name and initials
#' are one name, and a name written twice in one reference (two such
#' authors) counts twice, as in bibliometrix.
#'
#' `authors = "all"` (default) counts every author of a reference, which is
#' what bibliometrix counts for Scopus data; `"first"` counts the first
#' author alone, which is what bibliometrix counts for Web of Science data,
#' whose references name only the first author.
#'
#' The year and the DOI of a reference are read from its text: the year is
#' the last four-digit year in brackets, as Scopus writes it.
#'
#' @inheritParams frequencies
#' @param field `"article"` (default): the references. `"author"`: the
#'   authors of the references. `"source"`: the sources the references cite
#'   (journals, mostly), read from each reference: in the current Scopus form
#'   the part before the volume or the pages; a reference that names no
#'   readable source (a book, a report) is left out and counted.
#' @param n How many rows to return, most cited first. Default 20; `Inf` for
#'   all.
#' @param authors With `field = "author"`: `"all"` (default) or `"first"`,
#'   the authors of a reference that are counted.
#' @param remove Values left out of the count: references or names of
#'   authors, by `field`. A character vector, or a data frame or file whose
#'   first column holds them. Only a whole value is left out; capitals and
#'   spacing are overlooked. A message counts what was left out. Default
#'   `NULL`: nothing.
#'
#' @return A `scientometrics_result`, a list of data frames. For
#'   `field = "article"`, `x$cited_references` has one row per reference:
#'   `rank`, `reference`, `first_author`, `year`, `doi`, `citations`
#'   (appearances), `papers` (citing papers) and `percent_papers` (of the
#'   papers with references). For `field = "author"`, one row per author:
#'   `rank`, `author`, `citations` (appearances of references naming the
#'   author), `references` (distinct references naming the author),
#'   `papers` and `percent_papers`. For `field = "source"`, the same columns
#'   with `source` in place of `author`. Most citations first, then most papers,
#'   then by name. `plot(x)` draws the first 30 as bars.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `n` or `sep`, when
#' `CR` is absent or holds no reference, or when no reference names an
#' author.
#'
#' @references
#' Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
#' comprehensive science mapping analysis. *Journal of Informetrics*, 11(4),
#' 959-975. \doi{10.1016/j.joi.2017.08.007}
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("TEDRE M., SAQR M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020)",
#'          "TEDRE M., SAQR M., COMPUTING EDUCATION, ACM, PP. 1-9, (2020); SAQR M., NETWORKS, PLOS ONE, 5, (2019)"),
#'   PY = c(2022, 2023)
#' )
#' cited_references(papers)
#' cited_references(papers, field = "author")
#' cited_references(papers, field = "author", authors = "first")
#' @seealso [list_references()], [clean_references()], [reference_years()]
#' @export
cited_references <- function(data, field = c("article", "author", "source"), n = 20, authors = c("all", "first"), sep = ";",
                             span = NULL, remove = NULL) {
  field <- match.arg(field)
  authors <- match.arg(authors)
  remove <- .bb_remove_list(remove)
  data <- .bb_span(.bb_check(data), span)
  .bb_whole(n, "n")
  cited <- .ct_references(data, "CR", sep, "cited_references")
  citing <- length(unique(cited$paper))
  spellings <- unique(cited$reference)
  code <- match(cited$reference, spellings)
  if (field == "article") {
    named <- .ct_reference_authors(spellings)
    first <- named$author[match(seq_along(spellings), named$reference)]
    parsed <- .rf_parse(spellings)
    once <- !duplicated(paste(cited$paper, code))
    table <- data.frame(reference = spellings, first_author = first, year = parsed$year, doi = parsed$doi,
                        citations = tabulate(code, nbins = length(spellings)),
                        papers = tabulate(code[once], nbins = length(spellings)), stringsAsFactors = FALSE)
    if (!is.null(remove)) {
      table <- table[!.bb_removed(table$reference, remove, "plain", "references", "cited_references"), , drop = FALSE]
    }
    key <- table$reference
  } else if (field == "source") {
    # Each paper cites a source once however many of its works it cites; `citations` counts every reference.
    source_of <- .rf_source(spellings)
    unread <- sum(is.na(source_of))
    if (unread > 0L) {
      message(sprintf("cited_references: %s of %s distinct references name no source that can be read (books, reports, other forms)",
                      format(unread, big.mark = ","), format(length(spellings), big.mark = ",")))
    }
    cited_source <- source_of[code]
    read <- !is.na(cited_source)
    if (!any(read)) .bad_input("no reference names a source that can be read")
    names_of <- unique(cited_source[read])
    who <- match(cited_source[read], names_of)
    once <- !duplicated(paste(cited$paper[read], who))
    table <- data.frame(source = names_of, citations = tabulate(who, nbins = length(names_of)),
                        # The distinct references of each source: every spelling is one.
                        references = tabulate(match(source_of[!is.na(source_of)], names_of), nbins = length(names_of)),
                        papers = tabulate(who[once], nbins = length(names_of)), stringsAsFactors = FALSE)
    if (!is.null(remove)) {
      table <- table[!.bb_removed(table$source, remove, "plain", "cited sources", "cited_references"), , drop = FALSE]
    }
    key <- table$source
  } else {
    named <- .ct_reference_authors(spellings)
    # A name written twice in one reference counts twice, as in bibliometrix: two
    # authors of one family name and initials are written alike.
    if (authors == "first") named <- named[!duplicated(named$reference), , drop = FALSE]
    if (nrow(named) == 0L) .bad_input("no reference names an author")
    unnamed <- length(spellings) - length(unique(named$reference))
    if (unnamed > 0L) {
      message(sprintf("cited_references: %s of %s distinct references name no author (organisations, reports, other forms)",
                      format(unnamed, big.mark = ","), format(length(spellings), big.mark = ",")))
    }
    names_of <- unique(named$author)
    distinct_named <- !duplicated(paste(named$reference, named$author, sep = "\r"))
    # Every appearance of a reference counts once for each of its authors.
    by_reference <- split(match(named$author, names_of), named$reference)
    hits <- by_reference[as.character(code)]
    who <- unlist(hits, use.names = FALSE)
    paper <- rep.int(cited$paper, lengths(hits))
    once <- !duplicated(paste(paper, who))
    table <- data.frame(author = names_of, citations = tabulate(who, nbins = length(names_of)),
                        references = tabulate(match(named$author[distinct_named], names_of), nbins = length(names_of)),
                        papers = tabulate(who[once], nbins = length(names_of)), stringsAsFactors = FALSE)
    if (!is.null(remove)) {
      table <- table[!.bb_removed(table$author, remove, "plain", "cited authors", "cited_references"), , drop = FALSE]
    }
    key <- table$author
  }
  if (nrow(table) == 0L) .bad_input("nothing is left after `remove`")
  table$percent_papers <- 100 * table$papers / citing
  table <- table[order(-table$citations, -table$papers, key, method = "radix"), , drop = FALSE]
  table <- data.frame(rank = rank(-table$citations, ties.method = "min"), table, stringsAsFactors = FALSE)
  shown <- utils::head(table, n)
  what <- if (field == "article") "references" else if (field == "source") "sources of references" else if (authors == "all") {
    "authors of references"
  } else {
    "first authors of references"
  }
  .bb_result(shown, "cited_references", what,
             sprintf("Most cited %s: %s of %s, in the references of %s papers", what,
                     format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ","),
                     format(citing, big.mark = ",")))
}

.bb_plot_cited_references <- function(table, about) {
  shown <- .bb_plotted(table)
  shown$name <- make.unique(if ("reference" %in% names(shown)) shown$reference else shown$author)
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

#' Reference publication year spectroscopy
#'
#' @description
#' The cited references counted by the year they were published, and each
#' year's deviation from the median of the five years around it: the peaks
#' are the years whose works the field goes back to (Marx, Bornmann, Barth
#' and Leydesdorff, 2014). What `bibliometrix::rpys()` returns as
#' `rpysTable`, with the references of each year.
#'
#' @details
#' A reference is one piece of `CR` split on `sep`; its year is the last
#' four-digit year in brackets in its text, as Scopus writes it (1500 to
#' 2099). A reference without one is left out, with a message. Every
#' appearance counts: a work cited by ten papers counts ten in its year.
#' Every year from the first to the last is a row, with 0 for a year
#' without references.
#'
#' `median_window = "centered"` (default) takes the median of the year, the
#' two before and the two after, as Marx et al. (2014) do and as
#' bibliometrix does by default (`stats::runmed()` with Tukey's end rule at
#' the two ends). `"backward"` takes the year and the four before it (the
#' first year standing in for the years before the data), as bibliometrix
#' does with `median.window = "backward"`. `deviation` is `references`
#' minus that median; `peak` marks a year whose deviation is above that of
#' the year before and of the year after.
#'
#' `cited_span` keeps the rows of those years after the medians are taken,
#' so the medians at its ends still see the years outside it. bibliometrix
#' keeps by default the years from 100 to 3 before the latest paper; here
#' the default keeps every year, and that window is one call away:
#' `cited_span = c(latest - 100, latest - 3)`.
#'
#' @inheritParams frequencies
#' @param cited_span Two years, the first and the last cited year to keep;
#'   `NA` leaves an end open. Default `NULL`: every year.
#' @param median_window `"centered"` (default) or `"backward"`.
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$reference_years` has one row per cited year: `year`, `references`
#'   (appearances of references of that year), `median`, `deviation` and
#'   `peak`. `x$references` has one row per reference with a year in
#'   `cited_span`: `year`, `reference`, `citations` (appearances) and
#'   `papers` (citing papers), by year, then most cited. `plot(x)` draws
#'   the references and the deviation by year, with the five highest peaks
#'   named by their year.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `sep` or
#' `cited_span`, when `CR` is absent or holds no reference, or when no
#' reference has a year.
#'
#' @references
#' Marx, W., Bornmann, L., Barth, A., & Leydesdorff, L. (2014). Detecting
#' the historical roots of research fields by reference publication year
#' spectroscopy (RPYS). *Journal of the Association for Information Science
#' and Technology*, 65(4), 751-764. \doi{10.1002/asi.23089}
#'
#' Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
#' comprehensive science mapping analysis. *Journal of Informetrics*, 11(4),
#' 959-975. \doi{10.1016/j.joi.2017.08.007}
#'
#' @examples
#' papers <- data.frame(
#'   CR = c("TEDRE M., COMPUTING EDUCATION, ACM, (2010); SAQR M., NETWORKS, PLOS ONE, (2012)",
#'          "TEDRE M., COMPUTING EDUCATION, ACM, (2010); KIM J., MODELS, (2011); LEE A., MAPS, (2014)"),
#'   PY = c(2020, 2021)
#' )
#' spectrum <- reference_years(papers)
#' spectrum
#' spectrum$references
#' @seealso [cited_references()], [list_references()]
#' @export
reference_years <- function(data, cited_span = NULL, median_window = c("centered", "backward"), sep = ";",
                            span = NULL) {
  median_window <- match.arg(median_window)
  data <- .bb_span(.bb_check(data), span)
  if (!is.null(cited_span)) {
    ok <- (is.numeric(cited_span) || all(is.na(cited_span))) && length(cited_span) == 2L &&
      !any(is.nan(cited_span)) && (anyNA(cited_span) || cited_span[1L] <= cited_span[2L])
    if (!ok) .bad_input("`cited_span` must be two years, the first and the last, such as c(1900, 2020); NA leaves an end open")
  }
  cited <- .ct_references(data, "CR", sep, "reference_years")
  spellings <- unique(cited$reference)
  code <- match(cited$reference, spellings)
  year_of <- .rf_parse(spellings)$year
  year <- year_of[code]
  undated <- is.na(year)
  if (all(undated)) .bad_input("no reference has a year in brackets, such as (2010)")
  if (any(undated)) {
    message(sprintf("reference_years: %s of %s references have no year and are left out",
                    format(sum(undated), big.mark = ","), format(length(year), big.mark = ",")))
  }
  years <- seq(min(year, na.rm = TRUE), max(year, na.rm = TRUE))
  counts <- tabulate(match(year[!undated], years), nbins = length(years))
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
  once <- !duplicated(paste(cited$paper, code))
  works <- data.frame(year = year_of, reference = spellings, citations = tabulate(code, nbins = length(spellings)),
                      papers = tabulate(code[once], nbins = length(spellings)), stringsAsFactors = FALSE)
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
  # Each rule gives pairs of a distinct reference and a paper of the data.
  pairs_by <- list(
    doi = \(open) {
      paper_doi <- .ct_doi(column("DI"))
      # Only a reference with "10." in it can hold a DOI: the others are not parsed.
      open <- open[grepl("10.", spellings[open], fixed = TRUE)]
      reference_doi <- .ct_doi(.rf_parse(spellings[open])$doi)
      papers_of <- split(seq_along(paper_doi), paper_doi)
      hits <- papers_of[reference_doi]
      hits[is.na(reference_doi)] <- list(NULL)
      data.frame(spelling = rep.int(open, lengths(hits)), paper = as.integer(unlist(hits, use.names = FALSE)))
    },
    title = \(open) {
      if (!"TI" %in% names(data)) {
        message(sprintf("%s: `data` has no titles (TI); the rule \"title\" matches nothing", caller))
        return(data.frame(spelling = integer(), paper = integer()))
      }
      first <- vapply(strsplit(column("AU"), sep, fixed = TRUE), \(names) trimws(names[1L]), character(1))
      paper_title <- .ct_key(column("TI"))
      paper_year <- .bb_number(data$PY)
      usable <- nzchar(paper_title) & !is.na(paper_year) & nzchar(.ct_family(first))
      paper_key <- ifelse(usable, paste(.ct_family(first), paper_year), NA_character_)
      text <- spellings[open]
      reference_key <- paste(.ct_reference_family(text), .rf_parse(text)$year)
      papers_of <- split(seq_along(paper_key), paper_key)
      hits <- papers_of[reference_key]
      candidate <- data.frame(spelling = rep.int(open, lengths(hits)), paper = as.integer(unlist(hits, use.names = FALSE)))
      if (nrow(candidate) == 0L) return(candidate)
      # The whole title of the paper, as words, inside the text of the reference.
      reference_text <- paste0(" ", .ct_key(spellings[candidate$spelling]), " ")
      title <- paste0(" ", paper_title[candidate$paper], " ")
      inside <- vapply(seq_len(nrow(candidate)), \(i) grepl(title[i], reference_text[i], fixed = TRUE), logical(1))
      candidate[inside, , drop = FALSE]
    })
  # Rule after rule, on the references no rule before has matched.
  found <- Reduce(\(done, rule) {
    open <- setdiff(seq_along(spellings), done$spelling)
    pairs <- pairs_by[[rule]](open)
    rbind(done, data.frame(pairs, rule = rep(rule, nrow(pairs)), stringsAsFactors = FALSE))
  }, by, data.frame(spelling = integer(), paper = integer(), rule = character(), stringsAsFactors = FALSE))
  found$candidates <- tabulate(found$spelling, nbins = length(spellings))[found$spelling]
  # Every appearance of a matched reference, with the paper it points to.
  hits <- split(seq_len(nrow(found)), found$spelling)[as.character(code)]
  row <- as.integer(unlist(hits, use.names = FALSE))
  occurrence <- rep.int(seq_len(nrow(cited)), lengths(hits))
  links <- data.frame(citing = cited$paper[occurrence], reference = cited$reference[occurrence],
                      cited = found$paper[row], rule = found$rule[row], candidates = found$candidates[row],
                      stringsAsFactors = FALSE)
  own <- links$citing == links$cited
  matched_rule <- found$rule[match(code, found$spelling)]
  # A reference that points only to its own paper is not a citation of another paper.
  own_reference <- tabulate(occurrence[own], nbins = nrow(cited)) > 0L &
    tabulate(occurrence[!own], nbins = nrow(cited)) == 0L
  links <- links[!own, , drop = FALSE]
  rules <- c(by, "none")
  rule_of <- ifelse(is.na(matched_rule), "none", matched_rule)
  ambiguous <- found$candidates[match(code, found$spelling)] > 1L
  summary <- data.frame(rule = rules,
                        references = vapply(rules, \(r) sum(rule_of == r), integer(1)),
                        percent_references = vapply(rules, \(r) 100 * mean(rule_of == r), numeric(1)),
                        own_paper = vapply(rules, \(r) sum(rule_of == r & own_reference), integer(1)),
                        several_papers = vapply(rules, \(r) sum(rule_of == r & ambiguous %in% TRUE), integer(1)),
                        stringsAsFactors = FALSE)
  rownames(summary) <- NULL
  distinct <- !duplicated(paste(links$citing, links$cited))
  message(sprintf(paste0("%s: %s of %s references (%.1f%%) point to a paper of the data: %s; ",
                         "%s point only to their own paper and are left out; %s point to several papers (each kept); ",
                         "%s citations between papers"),
                  caller, format(sum(rule_of != "none"), big.mark = ","), format(nrow(cited), big.mark = ","),
                  100 * mean(rule_of != "none"),
                  paste(sprintf("%s by %s", format(summary$references[summary$rule != "none"], big.mark = ",", trim = TRUE),
                                summary$rule[summary$rule != "none"]), collapse = ", "),
                  format(sum(own_reference), big.mark = ","), format(sum(ambiguous %in% TRUE), big.mark = ","),
                  format(sum(distinct), big.mark = ",")))
  list(links = links, summary = summary, cited = cited)
}

.ct_by <- function(by) {
  if (!(is.character(by) && length(by) >= 1L && !anyNA(by) && all(by %in% c("doi", "title")) && !anyDuplicated(by))) {
    .bad_input("`by` must be \"doi\", \"title\" or both, in the order they are tried")
  }
  by
}

#' Which references point to a paper of the data
#'
#' @description
#' Matches each cited reference to the paper of the data it cites, if any.
#' Scopus writes a reference as text, so the link from a reference to a
#' paper is found by matching: by DOI, then by first author, year and
#' title. The links are the local citations: [local_citations_of()] and
#' [historiograph_of()] are built on them.
#'
#' @details
#' The rules are tried in the order of `by`; a reference matched by one rule
#' is not tried by the next.
#'
#' * `"doi"`: the DOI written in the reference is the DOI of the paper
#'   (capitals, `https://doi.org/` and `doi:` overlooked). Scopus writes a
#'   DOI in few references, but where it is written it identifies the work.
#' * `"title"`: the rule of bibliometrix (`histNetwork()`): the first
#'   author of the reference has the family name of the first author of
#'   the paper, the year in brackets is the paper's year, and the whole
#'   title of the paper is in the text of the reference. A family name is
#'   compared by its first word, as bibliometrix compares it (`VAN DER BERG`
#'   is `VAN`), read from the name as it is written: the first piece of the
#'   reference before a comma; on the paper, `Family, Given`, `Given
#'   Family`, or a name in capitals with up to four initials at its end
#'   (`JOAQUIN JJB`, as bibliometrix writes it), a `JR` at the end set
#'   aside. A short, common title (`Editorial`) can match a reference to
#'   another work of the same author and year.
#'
#' Three choices differ from bibliometrix, each toward a match that is
#' right: accents are folded (`KONIG J.` is `KONIG J` with its accent, which bibliometrix
#' misses), a hyphen also ends the first word of a family name
#' (`DE-BOER H.` is `DE BOER H`), and the title must be in the reference
#' as whole words (bibliometrix accepts `PANDEMIC` inside `PANDEMICPROSPECTS`
#' and `PERSPECTIVE` inside `PERSPECTIVES`). Text is compared in capitals,
#' every sign a space.
#'
#' A reference that matches several papers points to each of them, as in
#' bibliometrix, and is counted in `several_papers`; a reference that
#' matches only its own paper is left out and counted in `own_paper`.
#' Nothing else is left out, and nothing is merged: run
#' [clean_references()] first to make the spellings of a work one.
#'
#' @inheritParams frequencies
#' @param by The rules, in the order they are tried: `"doi"`, `"title"` or
#'   both. Default `c("doi", "title")`. `by = "title"` is the rule of
#'   bibliometrix alone, with the three differences of the details.
#' @param id The column that identifies the papers. Default `NULL`: the
#'   column `id` when the data has one, else `SR` (a bibliometrix data
#'   frame), else the row number.
#' @param strip_quotes Remove quote characters at the two ends of each
#'   reference, as bibnets does? Default `TRUE`.
#'
#' @return A `scientometrics_result`, a list of data frames. `x$matches` has
#'   one row per appearance of a reference that points to another paper of
#'   the data: `citing` and `cited` (the identifiers of the two papers),
#'   `reference` (the text), `rule` (`"doi"` or `"title"`) and `candidates`
#'   (the papers the reference matched). `x$matching` has one row per rule
#'   and one for the references matched by none (`"none"`): `rule`,
#'   `references` (appearances), `percent_references`, `own_paper` (of
#'   them, those pointing only to their own paper) and `several_papers`
#'   (those matching more than one paper).
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `by`, `id` or `sep`,
#' when `CR` is absent or holds no reference, or when the identifiers are
#' missing or repeated.
#'
#' @references
#' Garfield, E. (2004). Historiographic mapping of knowledge domains
#' literature. *Journal of Information Science*, 30(2), 119-145.
#' \doi{10.1177/0165551504042802}
#'
#' Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
#' comprehensive science mapping analysis. *Journal of Informetrics*, 11(4),
#' 959-975. \doi{10.1016/j.joi.2017.08.007}
#'
#' Olensky, M., Schmidt, M., & van Eck, N. J. (2016). Evaluation of the
#' citation matching algorithms of CWTS and iFQ in comparison to the Web of
#' Science. *Journal of the Association for Information Science and
#' Technology*, 67(10), 2550-2564. \doi{10.1002/asi.23590}
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
#'   AU = c("KIM J", "LEE A;KIM J", "CHO M"),
#'   TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
#'   PY = c(2018, 2020, 2021),
#'   DI = c("10.1/a", "10.1/b", NA),
#'   CR = c("SMITH J., OLD WORK, (2001)",
#'          "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
#'          "KIM J., LEARNING NETWORKS, J A, (2018); LEE A., KIM J., MAPS, DOI 10.1/B, (2020)")
#' )
#' links <- match_references(papers)
#' links
#' links$matching
#' @seealso [local_citations_of()], [historiograph_of()], [clean_references()]
#' @export
match_references <- function(data, by = c("doi", "title"), id = NULL, strip_quotes = TRUE, sep = ";", span = NULL) {
  by <- .ct_by(by)
  if (!(isTRUE(strip_quotes) || isFALSE(strip_quotes))) .bad_input("`strip_quotes` must be TRUE or FALSE")
  data <- .bb_span(.bb_check(data), span)
  ids <- .ct_ids(data, id, "match_references")
  found <- .ct_match(data, by, sep, strip_quotes, ids, "match_references")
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
  links <- found$links[!duplicated(paste(found$links$citing, found$links$cited)), , drop = FALSE]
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
  list(papers = papers, matching = found$summary, label = stats::setNames(label, ids))
}

#' Local citation scores of the papers and of their authors
#'
#' @description
#' How often each paper of the data is cited by the other papers of the
#' data, its local citation score (LCS), beside its global citations: what
#' `bibliometrix::localCitations()` returns, per paper and per author. The
#' scores are computed by [bibnets::local_citations()], on the links that
#' [match_references()] finds.
#'
#' @details
#' bibnets needs references that use the identifiers of the papers. Scopus
#' writes them as text, so each reference is first matched to the paper it
#' cites by the rules of `by` (see [match_references()]); the papers are
#' then handed to bibnets with, as references, the identifiers of the
#' papers they cite, each once: a paper citing a work in two spellings
#' cites it once, and a paper does not cite itself. `references`, `sep`,
#' `strip_quotes` and `id` are the arguments of bibnets, with its names and
#' defaults, and say how the data is read.
#'
#' The LCS of an author is the sum of the LCS of the author's papers, as in
#' bibliometrix: a paper with three authors adds its score to each.
#'
#' @inheritParams match_references
#' @param references The column of the cited references. Default
#'   `"references"` (`CR` in a bibliometrix data frame).
#'
#' @return A `scientometrics_result`, a list of data frames.
#'   `x$local_citations` is the table of [bibnets::local_citations()] as it
#'   is returned, one row per paper, most locally cited first: `id`, `lcs`,
#'   `gcs` (the `TC` of the data, when present), `year`, `title`, `journal`
#'   and `doi`. `x$authors` has one row per author: `author`, `papers` and
#'   `local_citations` (the sum of the LCS of the papers), most first.
#'   `x$matching` counts the references by matching rule, as in
#'   [match_references()]. `plot(x)` draws the 30 most locally cited
#'   papers.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `by`, `id`,
#' `references` or `sep`, and `scientometrics_missing_package` without
#' bibnets.
#'
#' @references
#' Garfield, E. (2004). Historiographic mapping of knowledge domains
#' literature. *Journal of Information Science*, 30(2), 119-145.
#' \doi{10.1177/0165551504042802}
#'
#' Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
#' comprehensive science mapping analysis. *Journal of Informetrics*, 11(4),
#' 959-975. \doi{10.1016/j.joi.2017.08.007}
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
#' if (requireNamespace("bibnets", quietly = TRUE)) {
#'   scores <- local_citations_of(papers)
#'   scores
#'   scores$authors
#' }
#' @seealso [historiograph_of()], [match_references()], [bibnets::local_citations()]
#' @export
local_citations_of <- function(data, references = "references", sep = ";", strip_quotes = TRUE, id = NULL,
                               by = c("doi", "title"), span = NULL) {
  by <- .ct_by(by)
  if (!(isTRUE(strip_quotes) || isFALSE(strip_quotes))) .bad_input("`strip_quotes` must be TRUE or FALSE")
  data <- .bb_check(data)
  .bb_needs_package("bibnets", "local_citations_of()")
  data <- .bb_span(data, span)
  handed <- .ct_bibnets_data(data, references, by, sep, strip_quotes, id, "local_citations_of")
  scores <- bibnets::local_citations(handed$papers, references = "references", sep = sep,
                                     strip_quotes = strip_quotes, id = "id")
  # The score of each paper given to each of its authors.
  long <- .ay_long(data, sep, "local_citations_of", years = FALSE)
  lcs <- scores$lcs[match(names(handed$label), scores$id)][long$paper]
  authors <- unique(long$author)
  code <- match(long$author, authors)
  per_author <- data.frame(author = authors, papers = tabulate(code, nbins = length(authors)),
                           local_citations = as.vector(rowsum(lcs, code, reorder = TRUE)), stringsAsFactors = FALSE)
  per_author <- per_author[order(-per_author$local_citations, -per_author$papers, per_author$author,
                                 method = "radix"), , drop = FALSE]
  rownames(per_author) <- NULL
  .bb_result(scores, "local_citations", "papers",
             sprintf("Local citations: %s of %s papers are cited by another paper of the data",
                     format(sum(scores$lcs > 0L), big.mark = ","), format(nrow(scores), big.mark = ",")),
             list(tables = list(authors = per_author, matching = handed$matching), labels = handed$label))
}

.bb_plot_local_citations <- function(table, about) {
  shown <- utils::head(table[table$lcs > 0L, , drop = FALSE], 30L)
  if (nrow(shown) == 0L) .bad_input("no paper is cited by another paper of the data")
  shown$name <- make.unique(unname(about$labels[shown$id]))
  shown$value <- shown$lcs
  .bb_bars(shown, format(shown$lcs, big.mark = ",", trim = TRUE), NULL, "Local citations")
}

#' The historiograph: the most locally cited papers and the citations among them
#'
#' @description
#' The `n` papers of the data most cited by the other papers of the data,
#' and the citations they receive, each with the years of its two ends, to
#' be laid out in time (Garfield, 2004): what `bibliometrix::histNetwork()`
#' and `histPlot()` show. Built by [bibnets::historiograph()], on the links
#' that [match_references()] finds.
#'
#' @details
#' The references are matched to the papers as in [local_citations_of()],
#' and the papers are handed to bibnets with, as references, the
#' identifiers of the papers they cite. `n`, `min_lcs`, `references`,
#' `sep`, `strip_quotes` and `id` are the arguments of bibnets, with its
#' names, defaults and meaning. As in bibnets, the citing paper of a link
#' may be any paper of the data; the figure draws the links between the
#' papers kept.
#'
#' @inheritParams local_citations_of
#' @param n The number of most locally cited papers. Default 30.
#' @param min_lcs The smallest local citation score of a paper kept.
#'   Default 1.
#'
#' @return A `scientometrics_result`, a list of data frames: the two tables
#'   of [bibnets::historiograph()] as they are returned.
#'   `x$historiograph` (bibnets' `nodes`) has one row per paper kept, most
#'   locally cited first: `id`, `lcs`, `gcs` (when `TC` is present),
#'   `year`, `title`, `journal`, `doi`. `x$edges` has one row per citation
#'   of a paper kept: `from` (citing), `to` (cited), `year_from`,
#'   `year_to`. `x$matching` counts the references by matching rule.
#'   `plot(x)` draws the papers by year and the citations among them.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `by`, `id`,
#' `references` or `sep`, and `scientometrics_missing_package` without
#' bibnets. An `n` or `min_lcs` bibnets refuses is refused by bibnets.
#'
#' @references
#' Garfield, E. (2004). Historiographic mapping of knowledge domains
#' literature. *Journal of Information Science*, 30(2), 119-145.
#' \doi{10.1177/0165551504042802}
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"),
#'   AU = c("KIM J", "LEE A;KIM J", "CHO M"),
#'   TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"),
#'   PY = c(2018, 2020, 2021),
#'   CR = c("SMITH J., OLD WORK, (2001)",
#'          "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
#'          "KIM J., LEARNING NETWORKS, J A, (2018); LEE A., KIM J., MAPS OF SCIENCE, J B, (2020)")
#' )
#' if (requireNamespace("bibnets", quietly = TRUE)) {
#'   history <- historiograph_of(papers, n = 5)
#'   history
#'   history$edges
#' }
#' @seealso [local_citations_of()], [match_references()], [bibnets::historiograph()]
#' @export
historiograph_of <- function(data, n = 30, min_lcs = 1, references = "references", sep = ";", strip_quotes = TRUE,
                             id = NULL, by = c("doi", "title"), span = NULL) {
  by <- .ct_by(by)
  if (!(isTRUE(strip_quotes) || isFALSE(strip_quotes))) .bad_input("`strip_quotes` must be TRUE or FALSE")
  data <- .bb_check(data)
  .bb_needs_package("bibnets", "historiograph_of()")
  data <- .bb_span(data, span)
  .bb_needs(data, "PY")
  handed <- .ct_bibnets_data(data, references, by, sep, strip_quotes, id, "historiograph_of")
  history <- bibnets::historiograph(handed$papers, n = n, min_lcs = min_lcs, references = "references", sep = sep,
                                    strip_quotes = strip_quotes, id = "id")
  .bb_result(history$nodes, "historiograph", "papers",
             sprintf("Historiograph: %s papers with %s local citations or more, %s citations",
                     format(nrow(history$nodes), big.mark = ","), format(min_lcs),
                     format(nrow(history$edges), big.mark = ",")),
             list(tables = list(edges = history$edges, matching = handed$matching), labels = handed$label))
}

# The papers by year from left to right, those of one year one above the other;
# a curve for each citation between two papers kept, from the citing paper.
.bb_plot_historiograph <- function(table, about) {
  table <- table[!is.na(table$year), , drop = FALSE]
  if (nrow(table) == 0L) .bad_input("no paper is kept in the historiograph")
  table <- table[order(table$year, -table$lcs, table$id, method = "radix"), , drop = FALSE]
  table$place <- stats::ave(seq_len(nrow(table)), table$year, FUN = seq_along)
  table$label <- .bb_short(unname(about$labels[table$id]), 24L)
  edges <- about$tables$edges
  edges <- edges[edges$from %in% table$id & edges$to %in% table$id, , drop = FALSE]
  edges$x <- table$year[match(edges$from, table$id)]
  edges$y <- table$place[match(edges$from, table$id)]
  edges$xend <- table$year[match(edges$to, table$id)]
  edges$yend <- table$place[match(edges$to, table$id)]
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$place)) +
    ggplot2::geom_curve(data = edges, ggplot2::aes(x = .data$x, y = .data$y, xend = .data$xend, yend = .data$yend),
                        inherit.aes = FALSE, curvature = 0.2, colour = .bb_palette[8L], linewidth = .bb_lw(0.3),
                        arrow = ggplot2::arrow(length = ggplot2::unit(1.5, "mm"))) +
    ggplot2::geom_point(ggplot2::aes(size = .data$lcs), colour = .bb_palette[1L]) +
    # Each name to the right of its paper, on its line, so that the papers of one year do not cover each other.
    ggplot2::geom_text(ggplot2::aes(label = .data$label), hjust = 0, nudge_x = 0.06, size = .bb_label_size * 0.8) +
    ggplot2::scale_size_area(max_size = 5, name = "Local citations") +
    # Room on the right for the names of the latest papers: a name is about a third of the width.
    ggplot2::scale_x_continuous(breaks = .bb_whole_breaks(8L), expand = ggplot2::expansion(mult = c(0.05, 0.45))) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::scale_y_continuous(breaks = NULL, expand = ggplot2::expansion(mult = c(0.05, 0.15))) +
    ggplot2::labs(x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top")
}
