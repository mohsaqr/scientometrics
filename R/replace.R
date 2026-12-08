# Replacing values by a table, for any field; and, for authors, a sheet of
# spellings that may be one person, decided by a person and applied by the same
# replacement.

# Two values written alike but for capitals and spacing are one value.
.rp_key <- function(value) toupper(trimws(gsub("[[:space:]]+", " ", .bb_marked(value))))

.rp_table <- function(replace, from, to, merge) {
  if (is.character(replace) && length(replace) == 1L) replace <- .rf_read_sheet(replace)
  if (!is.data.frame(replace)) .bad_input("`replace` must be a data frame or the path of an .xlsx or .csv file")
  .bb_one_string(from, "from")
  .bb_one_string(to, "to")
  if (!all(c(from, to) %in% names(replace))) {
    .bad_input(sprintf("`replace` needs the columns `%s` and `%s`", from, to))
  }
  # A table with answers (a review sheet): only the rows answered yes are applied.
  if (!(is.character(merge) && length(merge) >= 1L && !anyNA(merge))) .bad_input("`merge` must name columns of answers")
  answered <- intersect(merge, names(replace))
  open <- 0L
  if (length(answered) > 0L) {
    answers <- lapply(replace[answered], \(answer) {
      value <- tolower(trimws(as.character(answer)))
      value[is.na(value)] <- ""
      value
    })
    # Several columns of answers: the first with an answer decides.
    answer <- Reduce(\(decided, value) ifelse(nzchar(decided), decided, value), answers)
    if (!all(answer %in% c("yes", "no", ""))) {
      .bad_input(sprintf("an answer must be yes, no or empty; found: %s",
                         paste(utils::head(unique(answer[!answer %in% c("yes", "no", "")]), 5L), collapse = ", ")))
    }
    message(sprintf("data_replace: %d rows answered yes, %d no, %d left open: the rows answered yes are applied",
                    sum(answer == "yes"), sum(answer == "no"), sum(answer == "")))
    replace <- replace[answer == "yes", , drop = FALSE]
  }
  table <- data.frame(from = .bb_marked(trimws(as.character(replace[[from]]))),
                      to = .bb_marked(trimws(as.character(replace[[to]]))),
                      stringsAsFactors = FALSE)
  empty <- is.na(table$from) | !nzchar(table$from) | is.na(table$to) | !nzchar(table$to)
  # A row that writes a value as it already is does nothing; one that changes only its
  # capitals or spacing is a wish to write it so, and is kept.
  table <- table[!empty & table$from != table$to, ]
  table <- table[!duplicated(paste(.rp_key(table$from), table$to)), ]
  twice <- unique(table$from[duplicated(.rp_key(table$from))])
  if (length(twice) > 0L) {
    .bad_input(sprintf("%d values of `%s` are given two different replacements, such as: %s", length(twice), from,
                       paste(utils::head(twice, 3L), collapse = " | ")))
  }
  list(table = table, skipped = sum(empty))
}

# A column about to be rewritten, as text. A factor holds only its levels: a value written into it that is
# not one of them would be NA, with a warning. The column as it was is kept beside it by the caller.
.rp_text <- function(papers, column) {
  if (is.factor(papers[[column]])) papers[[column]] <- as.character(papers[[column]])
  papers
}

# The ids once `id` itself was rewritten: every paper still has one, and no two papers share one, or the
# result could not be read by any verb (data_tidy() refuses it).
.rp_ids_kept <- function(papers, column, caller) {
  if (!identical(column, "id")) return(invisible(papers))
  missing <- sum(is.na(papers$id) | !nzchar(trimws(as.character(papers$id))))
  repeated <- unique(papers$id[duplicated(papers$id) & !is.na(papers$id)])
  if (missing > 0L || length(repeated) > 0L) {
    .bad_input(sprintf(paste0("%s: `id` tells the papers apart, and this would leave %d papers without one and %d ids ",
                              "held by several papers%s; nothing is changed"), caller, missing, length(repeated),
                       if (length(repeated) > 0L) sprintf(" (such as %s)", paste(utils::head(repeated, 3L), collapse = ", ")) else ""))
  }
  invisible(papers)
}

#' Replace the values of a column by a table of old and new values
#'
#' @description
#' `data_replace()` replaces values of one column of a bibliography by a
#' table of `from` and `to`: author names, keywords, institutions,
#' countries, journals, any column. It is how the decisions of a review
#' sheet of [author_clean()], [keyword_clean()], [institution_clean()]
#' or [reference_clean()] are applied, and how a person's own list of
#' spellings is. The column as it was is kept, and a message counts what was
#' replaced and what was not found.
#'
#' @details
#' Each cell is cut at `sep` into its values, and each value is matched
#' whole, never a part of it: `"Saqr"` does not match `"Saqr, Mohammed"`.
#' Only capitals and runs of white space are overlooked in the match. A row
#' of the table that writes a value as it already is does nothing; a row
#' that changes only its capitals or spacing is applied. Rows with an empty
#' or missing `from` or `to` are left out and counted. A value replaced by
#' one that is itself replaced goes to the last of the chain: with A to B and
#' B to C, A becomes C (ten steps at most; a circle, A to B and B to A, is
#' a swap). Cited references are cut where a reference begins, as the
#' reference cleaner cuts them, and two references of one paper that are one
#' reference once replaced are written once.
#'
#' Only the papers in which a value is replaced are rewritten, their values
#' joined with `sep` and a space; every other paper keeps its text exactly.
#' A column that is a factor is returned as text (a factor cannot hold a
#' value that is not one of its levels); `<column>_original` keeps the
#' factor. `id` tells the papers apart: a replacement in `id` that would
#' leave two papers with one id, or a paper without one, is refused.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a
#'   bibliometrix data frame.
#' @param column The column to replace in, one string, under its tidy name
#'   (`"authors"`, `"keywords"`, `"institutions"`, `"country"`,
#'   `"journal"`, ...) or its bibliometrix tag (`"DE"`).
#' @param replace The table, one row per value to replace: a data frame, or
#'   the path of an `.xlsx` or `.csv` file.
#' @param from,to The columns of `replace` that hold the value as written
#'   and the value to write, one string each. Default `"from"` and `"to"`.
#' @param merge The column, or columns, of `replace` that hold answers, when
#'   it is a review sheet: only the rows answered `yes` are applied (in any
#'   capitals, with white space trimmed), and a message counts the yes, the
#'   no and the unanswered. With several columns, the first with an answer
#'   decides. A table without such a column is applied whole. Default
#'   `"merge"`.
#' @param sep The separator of the values of a cell, one string. Default
#'   `";"`. `NULL` takes each cell as one value (a column such as
#'   `journal`).
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return The bibliography, tidy (a base `data.frame`, one row per paper),
#'   with `column` replaced and, when a value was replaced and it is not
#'   already there, the column as it was in `<column>_original`. A value
#'   written twice in a cell after replacement is written twice (cited
#'   references apart): nothing else is dropped. Raises
#'   `scientometrics_bad_input` for a bad `data`, `column`, `replace`,
#'   `from`, `to`, `merge` or `sep`, a file that is not there, an answer that
#'   is not `yes`, `no` or empty, one value given two different
#'   replacements, and a replacement in `id` after which the ids would no
#'   longer be present and different for every paper.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   authors = c("Gasevic, Dragan; Saqr, Mohammed", "Ga\u0161evi\u0107, Dragan"),
#'   year = c(2022, 2023)
#' ))
#' data_replace(papers, "authors",
#'                data.frame(from = "Gasevic, Dragan", to = "Ga\u0161evi\u0107, Dragan"))
#' # A review sheet: only the rows answered yes are applied.
#' sheet <- data.frame(from = c("Gasevic, Dragan", "Saqr, Mohammed"),
#'                     to = c("Ga\u0161evi\u0107, Dragan", "Saqr, M."), merge = c("yes", "no"))
#' data_replace(papers, "authors", sheet)
#' @seealso [author_clean()], [keyword_clean()], [institution_clean()] and
#'   [reference_clean()], which write review sheets; [data_long()] to edit a
#'   field by hand.
#' @export
data_replace <- function(data, column, replace, from = "from", to = "to", merge = "merge", sep = ";") {
  papers <- data_tidy(data)
  .bb_one_string(column, "column")
  if (!column %in% names(papers)) column <- .bb_tidy_names(column)
  .bb_needs(papers, column)
  if (!is.null(sep)) .bb_one_string(sep, "sep")
  given <- .rp_table(replace, from, to, merge)
  table <- given$table
  # A value replaced by one that is itself replaced goes to the last of the chain
  # (A to B and B to C: A becomes C). Ten steps at most; a circle is not followed.
  table$to <- Reduce(\(to, step) {
    following <- match(.rp_key(to), .rp_key(table$from))
    follow <- !is.na(following) & .rp_key(table$to[following]) != .rp_key(table$from)
    to[follow] <- table$to[following[follow]]
    to
  }, seq_len(10L), table$to)
  cells <- as.character(papers[[column]])
  # A cited reference may hold the separator in its title: references are split as
  # the reference cleaner splits them.
  whole <- column == "references" && !is.null(sep)
  if (whole) {
    cited <- .rf_split(cells, sep)
    paper <- cited$paper
    value <- cited$reference
  } else {
    pieces <- if (is.null(sep)) as.list(cells) else strsplit(cells, sep, fixed = TRUE)
    paper <- rep.int(seq_along(pieces), lengths(pieces))
    value <- trimws(unlist(pieces, use.names = FALSE))
  }
  hit <- match(.rp_key(value), .rp_key(table$from))
  replaced <- !is.na(hit)
  # A value already written as its replacement is found, not replaced.
  replaced[replaced] <- value[replaced] != table$to[hit[replaced]]
  value[replaced] <- table$to[hit[replaced]]
  changed <- unique(paper[replaced])
  # Two spellings of one work in one paper are one reference once they are merged.
  twice <- whole & paper %in% changed & duplicated(paste(paper, .rp_key(value)))
  paper <- paper[!twice]
  value <- value[!twice]
  if (length(changed) > 0L) {
    original <- paste0(column, "_original")
    if (!original %in% names(papers)) papers[[original]] <- papers[[column]]
    rewritten <- vapply(split(value[paper %in% changed], paper[paper %in% changed]), paste, character(1),
                        collapse = if (is.null(sep)) "" else paste0(sep, " "))
    papers <- .rp_text(papers, column)
    papers[[column]][as.integer(names(rewritten))] <- rewritten
    # The institutions of each author are the same names: a merge is made there too, or it would look like a move.
    if (column == "institutions" && "author_institutions" %in% names(papers)) {
      papers$author_institutions <- .rp_by_author(papers$author_institutions, table)
    }
    .rp_ids_kept(papers, column, "data_replace")
  }
  found <- seq_len(nrow(table)) %in% hit
  message(sprintf("data_replace: %s: %d of %d values found; %s entries replaced in %s papers%s", column,
                  sum(found), nrow(table), format(sum(replaced), big.mark = ","),
                  format(length(changed), big.mark = ","),
                  if (given$skipped > 0L) sprintf("; %d rows without a `%s` or a `%s` left out", given$skipped, from, to) else ""))
  if (any(!found)) {
    message(sprintf("data_replace: not in the data: %s%s", paste(utils::head(table$from[!found], 5L), collapse = " | "),
                    if (sum(!found) > 5L) sprintf(" and %d more", sum(!found) - 5L) else ""))
  }
  papers
}

# The names of `author_institutions` ("A | B; C": the institutions of each author) replaced by a table of `from`
# and `to`; the authors keep their places, and two names of one author that become one are written once.
.rp_by_author <- function(cells, table) {
  slots <- .oa_slots(cells)
  entry <- unlist(slots, use.names = FALSE)
  names_of <- strsplit(entry, "|", fixed = TRUE)
  name <- trimws(unlist(names_of, use.names = FALSE))
  hit <- match(.rp_key(name), .rp_key(table$from))
  name[!is.na(hit)] <- table$to[hit[!is.na(hit)]]
  at <- factor(rep.int(seq_along(entry), lengths(names_of)), levels = seq_along(entry))
  entry <- vapply(split(name, at), \(one) paste(unique(one), collapse = " | "), character(1), USE.NAMES = FALSE)
  paper <- factor(rep.int(seq_along(slots), lengths(slots)), levels = seq_along(slots))
  joined <- vapply(split(entry, paper), paste, character(1), collapse = "; ", USE.NAMES = FALSE)
  ifelse(is.na(cells), NA_character_, joined)
}

# ---- removing values --------------------------------------------------------------------

# The values to remove as one character vector: given as such, or the first
# column of a data frame or of an .xlsx or .csv file.
.rp_remove_list <- function(remove) {
  if (is.character(remove) && length(remove) == 1L && grepl("\\.(csv|xlsx)$", remove, ignore.case = TRUE)) {
    remove <- .rf_read_sheet(remove)
  }
  if (is.data.frame(remove)) {
    if (ncol(remove) == 0L) .bad_input("`remove` has no column")
    remove <- remove[[1L]]
  }
  if (!is.character(remove)) {
    .bad_input("`remove` must be a character vector, a data frame or the path of an .xlsx or .csv file")
  }
  words <- trimws(remove)
  words <- words[!is.na(words) & nzchar(words)]
  if (length(words) == 0L) .bad_input("`remove` holds no value")
  words[!duplicated(.rp_key(words))]
}

# `column` without the values listed. Only a whole value goes, never part of one;
# capitals and spacing are overlooked. A paper left with no value gets NA, the
# column as it was is kept, and a message counts what went and what was not found.
.rp_remove <- function(papers, column, words, sep, caller, keep_original = TRUE) {
  spelled <- .cd_values(papers[[column]], sep)
  hit <- match(.rp_key(spelled$written), .rp_key(words))
  gone <- !is.na(hit)
  changed <- unique(spelled$paper[gone])
  if (length(changed) > 0L) {
    original <- paste0(column, "_original")
    if (keep_original && !original %in% names(papers)) papers[[original]] <- papers[[column]]
    kept <- !gone & spelled$paper %in% changed
    joined <- vapply(split(spelled$written[kept], spelled$paper[kept]), paste, character(1), collapse = paste0(sep, " "))
    papers <- .rp_text(papers, column)
    papers[[column]][changed] <- NA_character_
    papers[[column]][as.integer(names(joined))] <- joined
    .rp_ids_kept(papers, column, caller)
  }
  found <- seq_along(words) %in% hit
  message(sprintf("%s: remove: %s: %d of %d values found; %s entries removed from %s papers; %s papers left with none",
                  caller, .bb_tidy_names(column), sum(found), length(words), format(sum(gone), big.mark = ","),
                  format(length(changed), big.mark = ","), format(sum(is.na(papers[[column]][changed])), big.mark = ",")))
  if (any(!found)) {
    message(sprintf("%s: remove: not in %s: %s%s", caller, column, paste(utils::head(words[!found], 5L), collapse = " | "),
                    if (sum(!found) > 5L) sprintf(" and %d more", sum(!found) - 5L) else ""))
  }
  papers
}
