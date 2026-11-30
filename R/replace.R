# Replacing values by a table, for any field; and, for authors, a sheet of
# spellings that may be one person, decided by a person and applied by the same
# replacement.

# Two values written alike but for capitals and spacing are one value.
.rp_key <- function(value) toupper(trimws(gsub("[[:space:]]+", " ", value)))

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
    message(sprintf("replace_data: %d rows answered yes, %d no, %d left open: the rows answered yes are applied",
                    sum(answer == "yes"), sum(answer == "no"), sum(answer == "")))
    replace <- replace[answer == "yes", , drop = FALSE]
  }
  table <- data.frame(from = trimws(as.character(replace[[from]])), to = trimws(as.character(replace[[to]])),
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

#' Replace values by a table
#'
#' @description
#' Replaces values of one column of a bibliography by a table of `from` and
#' `to`: author names, keywords, institutions, countries, journals, any
#' column. Each value is matched whole, never a part of it, and only capitals
#' and spacing are overlooked. The column as it was is kept, and a message
#' counts what was replaced and what was not found.
#'
#' @param data A bibliography ([as_tidy()], [read_data()]) or a
#'   bibliometrix data frame.
#' @param column The column to replace in, under its tidy name (`"authors"`,
#'   `"keywords"`, `"institutions"`, `"country"`, `"journal"`, ...).
#' @param replace The table: a data frame, or the path of an `.xlsx` or
#'   `.csv` file. One row per value to replace.
#' A value replaced by one that is itself replaced goes to the last of the
#' chain: with A to B and B to C, A becomes C.
#'
#' @param from,to The columns of `replace` that hold the value as written and
#'   the value to write. Default `"from"` and `"to"`.
#' @param merge The column of `replace` that holds answers, when it is a
#'   review sheet such as [clean_authors()] writes: only the rows answered
#'   `yes` are applied, and a message counts the yes, the no and the
#'   unanswered. Several names are read in order of precedence. A table
#'   without such a column is applied whole. Default `"merge"`.
#' @param sep The separator of the values of a cell. Default `";"`. `NULL`
#'   takes each cell as one value (a column such as `journal`).
#'
#' @return The bibliography, tidy, with `column` replaced and, when not
#'   already there, the column as it was in `<column>_original`. A paper in
#'   which nothing is replaced keeps its text exactly. A value written twice
#'   in a cell after replacement is written twice: nothing is dropped.
#'
#' @section Errors:
#' Raises `scientometrics_bad_input` for a bad `data`, `column`, `replace`,
#' `from`, `to`, `merge` or `sep`, for an answer that is not `yes`, `no` or
#' empty, and when one value is given two different replacements.
#'
#' @examples
#' papers <- as_tidy(data.frame(
#'   authors = c("Gasevic, Dragan; Saqr, Mohammed", "Gašević, Dragan"),
#'   year = c(2022, 2023)
#' ))
#' replace_data(papers, "authors",
#'                data.frame(from = "Gasevic, Dragan", to = "Gašević, Dragan"))
#' @seealso [clean_authors()], [clean_keywords()], [clean_institutions()], [clean_references()]
#' @export
replace_data <- function(data, column, replace, from = "from", to = "to", merge = "merge", sep = ";") {
  papers <- as_tidy(data)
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
    papers[[column]][as.integer(names(rewritten))] <- rewritten
  }
  found <- seq_len(nrow(table)) %in% hit
  message(sprintf("replace_data: %s: %d of %d values found; %s entries replaced in %s papers%s", column,
                  sum(found), nrow(table), format(sum(replaced), big.mark = ","),
                  format(length(changed), big.mark = ","),
                  if (given$skipped > 0L) sprintf("; %d rows without a `%s` or a `%s` left out", given$skipped, from, to) else ""))
  if (any(!found)) {
    message(sprintf("replace_data: not in the data: %s%s", paste(utils::head(table$from[!found], 5L), collapse = " | "),
                    if (sum(!found) > 5L) sprintf(" and %d more", sum(!found) - 5L) else ""))
  }
  papers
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
    papers[[column]][changed] <- NA_character_
    papers[[column]][as.integer(names(joined))] <- joined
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
