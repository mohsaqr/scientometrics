# The tidy vocabulary. A bibliography is a data frame with one row per paper and
# plain columns under plain names; several values of one paper share a cell,
# separated by ";". The code that counts was written on bibliometrix's tags and
# still works on them: every verb passes its data through .bb_internal() first.

# Tidy name -> bibliometrix tag.
.bb_tags <- c(authors = "AU", authors_full = "AF", keywords = "DE", keywords_plus = "ID",
              institutions = "AU_UN", institution = "AU1_UN", country = "AU_CO",
              corresponding_country = "AU1_CO",
              year = "PY", journal = "SO", journal_short = "JI", type = "DT", cited_by_count = "TC",
              references = "CR", title = "TI", abstract = "AB", doi = "DI", label = "SR",
              addresses = "C1", correspondence = "RP", language = "LA", database = "DB",
              source_id = "UT")

# The tidy names of a set of column names: tags by the table, a tag with
# "_ORIGINAL" or "_ID" by the same rule, every other name as it is.
.bb_tidy_names <- function(columns) {
  tidy <- stats::setNames(names(.bb_tags), .bb_tags)
  known <- columns %in% names(tidy)
  renamed <- columns
  renamed[known] <- tidy[columns[known]]
  stem <- sub("_(ORIGINAL|ID)$", "", columns)
  suffixed <- !known & stem != columns & stem %in% names(tidy)
  renamed[suffixed] <- paste0(tidy[stem[suffixed]], tolower(sub("^.*(_ORIGINAL|_ID)$", "\\1", columns[suffixed])))
  renamed
}

# The tags of a set of names an argument gave: tidy names become tags, the rest stay.
.bb_tag_names <- function(columns) {
  known <- columns %in% names(.bb_tags)
  columns[known] <- .bb_tags[columns[known]]
  unname(columns)
}

# The way back for the names a cleaner writes beside a field: `authors_original` is `AU_ORIGINAL` and
# `authors_id` is `AU_ID`, every other name as it is. A cleaner looks for the tag: handed the tidy name, it
# would not see the column it wrote the last time and would write a second one.
.bb_tagged_names <- function(columns) {
  stem <- sub("_(original|id)$", "", columns)
  suffixed <- stem != columns & stem %in% names(.bb_tags)
  columns[suffixed] <- paste0(.bb_tags[stem[suffixed]], toupper(sub("^.*(_original|_id)$", "\\1", columns[suffixed])))
  columns
}

# A cell with several values, as text: a list-column is pasted with "; ".
.bb_flat <- function(column) {
  if (!is.list(column)) return(column)
  vapply(column, \(values) {
    values <- as.character(values[!is.na(values)])
    if (length(values) == 0L) NA_character_ else paste(values, collapse = "; ")
  }, character(1))
}

# Whether two columns hold the same values: the same object, or the same text once a list-column is
# flattened and a number is written out (`year` 2020 and `PY` "2020").
.bb_same_values <- function(first, second) {
  identical(first, second) || identical(as.character(.bb_flat(first)), as.character(.bb_flat(second)))
}

# One field under two names (`authors` and `AU`, `authors_original` and `AU_ORIGINAL`). The one rule for
# every entry (the verbs, the cleaners and data_tidy()): two such columns that hold the same values are
# one column, and the places of those that say again what an earlier column says are returned; two that
# differ are refused, since nothing says which of them is the field. Two columns under one and the same
# name are not looked at here (data_tidy() numbers them). `own = TRUE` is for data this package has
# aliased itself (.bb_internal()): there the tag is the working copy a verb may have written since, so
# where the two differ the tag is the field and the place of the tidy column is returned.
.bb_twice <- function(data, own = FALSE) {
  columns <- names(data)
  tidy <- .bb_tidy_names(columns)
  if (anyDuplicated(tidy) == 0L) return(integer())
  first <- match(tidy, tidy)
  again <- which(first != seq_along(tidy) & columns != columns[first])
  same <- vapply(again, \(place) .bb_same_values(data[[first[place]]], data[[place]]), logical(1))
  if (own) {
    tag_later <- columns[again] != tidy[again]
    return(ifelse(!same & tag_later, first[again], again))
  }
  if (!all(same)) {
    place <- again[!same][1L]
    one <- as.character(.bb_flat(data[[first[place]]]))
    other <- as.character(.bb_flat(data[[place]]))
    differ <- sum(xor(is.na(one), is.na(other)) | (!is.na(one) & !is.na(other) & one != other))
    stop(errorCondition(
      sprintf(paste0("`%s` and `%s` are one field under two names and differ in %s of %s papers: ",
                     "keep the column that holds the field and remove the other"),
              columns[first[place]], columns[place], format(differ, big.mark = ","), format(nrow(data), big.mark = ",")),
      class = c("scientometrics_column_conflict", "scientometrics_bad_input"), call = NULL))
  }
  again
}

# The data as the counting code reads it. `alias = TRUE` (the verbs, which only
# read) adds each tag beside its tidy column, sharing the same vector, so both
# names work as `column`. `alias = FALSE` (the cleaners, which write) renames.
# Data that holds a field under both names goes through .bb_twice() first: the
# same values are one field (a cleaner is handed one column of it, so that it
# does not write one and leave the other), different values are refused. The
# tags added here are marked as this package's own and are not checked again.
.bb_internal <- function(data, alias = TRUE) {
  if (!is.data.frame(data)) return(data)
  if (!isTRUE(attr(data, "scientometrics_aliased"))) {
    again <- .bb_twice(data)
    if (!alias && length(again) > 0L) data <- data[-again]
  }
  if (!alias) {
    # What a cleaner wrote beside a field the last time is under the name it looks for.
    tagged <- .bb_tagged_names(names(data))
    back <- tagged != names(data) & !tagged %in% names(data)
    names(data)[back] <- tagged[back]
  }
  tidy <- intersect(names(.bb_tags), names(data))
  tidy <- tidy[!.bb_tags[tidy] %in% names(data)]
  if (length(tidy) == 0L) return(data)
  if (alias) {
    data[.bb_tags[tidy]] <- lapply(data[tidy], .bb_flat)
    # A paper is told apart by its id; what a table shows for it is a label made
    # here from what the record states (first author, year, journal), for display only.
    if (!"SR" %in% names(data) && "id" %in% names(data)) data$SR <- .bb_display_label(data)
    attr(data, "scientometrics_aliased") <- TRUE
    return(data)
  }
  data[tidy] <- lapply(data[tidy], .bb_flat)
  names(data)[match(tidy, names(data))] <- .bb_tags[tidy]
  data
}

# A cleaner under tidy names: tidy (or bibliometrix) data in, tidy data out. The
# arguments that name columns take tidy names too. Arguments left out stay left
# out, so the cleaner's own defaults and checks apply.
.bb_column_arguments <- c("columns", "authors", "full_names", "year", "affiliations", "doi", "record_id", "titles")
.bb_tidy_verb <- function(core) {
  # `data` is declared here so the body is read with it; the formals are then set to the core's, which hold it.
  wrapper <- function(data) {
    # Where the user wrote the call: their arguments are read there, not here.
    caller <- parent.frame()
    call <- match.call()
    call[[1L]] <- core
    call$data <- .bb_internal(data, alias = FALSE)
    named <- intersect(names(call), .bb_column_arguments)
    call[named] <- lapply(named, \(argument) {
      value <- eval(call[[argument]], caller)
      if (is.character(value)) .bb_tag_names(value) else value
    })
    result <- eval(call, caller)
    # A review sheet or a set of proposals is returned as it is; papers come back tidy.
    if (is.data.frame(result) && identical(class(result), "data.frame") && is.data.frame(data) &&
        nrow(result) == nrow(data)) {
      data_tidy(result)
    } else {
      result
    }
  }
  formals(wrapper) <- formals(core)
  wrapper
}

# "First author, year, journal" for the tables that list papers; papers that would
# share one are told apart, so no two papers are taken for one.
.bb_display_label <- function(data) {
  have <- \(column) if (column %in% names(data)) as.character(data[[column]]) else rep(NA_character_, nrow(data))
  author <- trimws(sub(";.*$", "", have("authors")))
  author[is.na(author) | !nzchar(author)] <- "[no author]"
  journal <- ifelse(is.na(have("journal_short")), have("journal"), have("journal_short"))
  # The parts that are there, with ", " between them; the author is always there. All papers at once, not one by one.
  then <- \(part) ifelse(is.na(part) | !nzchar(part), "", paste0(", ", part))
  label <- paste0(author, then(have("year")), then(journal))
  if (all(c("authors", "year", "journal") %in% names(data)) || any(nzchar(label) & label != "[no author]")) {
    make.unique(label, sep = " #")
  } else {
    as.character(data$id)
  }
}
