# Descriptive bibliometrics on a bibliometrix data frame. The counts follow
# bibliometrix's own rules (biblioAnalysis(), summary(), tableTag(),
# dominance()), so every number it reports is reproduced; the verbs add
# percentages, thresholds, concentration and trends on the same counts, and
# stay fast on corpora of millions of papers.

# ---- fields --------------------------------------------------------------------

# What can be counted, the column it lives in, and how bibliometrix reads it.
.bb_fields <- c(sources = "SO", authors = "AU", institutions = "AU_UN", countries = "AU1_CO",
                keywords = "DE", keywords_plus = "ID", document_types = "DT")
.bb_rules <- c(sources = "source", authors = "author", institutions = "affiliation", countries = "tag",
               keywords = "tag", keywords_plus = "tag", document_types = "plain")
.bb_palette <- c("#0072B2", "#E69F00", "#009E73", "#D55E00", "#CC79A7", "#56B4E9", "#F0E442", "#999999",
                 "#000000")

.bb_check <- function(data) {
  if (!(is.data.frame(data) && nrow(data) >= 1L)) {
    .bad_input("`data` must be a data frame with one row per paper: a bibliography or a bibliometrix data frame")
  }
  .bb_internal(data)
}

# The papers published from span[1] to span[2]; all of them without a span.
.bb_span <- function(data, span, year = "PY") {
  if (is.null(span)) return(data)
  # c(NA, NA) is logical, not numeric: an end left open twice is still a span.
  ok <- (is.numeric(span) || all(is.na(span))) && length(span) == 2L && !any(is.nan(span)) &&
    (anyNA(span) || span[1L] <= span[2L])
  if (!ok) {
    .bad_input("`span` must be two years, the first and the last, such as c(1980, 2025); NA leaves an end open")
  }
  column <- if (is.null(year)) "PY" else year
  .bb_one_string(column, "year")
  .bb_needs(data, column)
  inside <- .bb_span_inside(data[[column]], span)
  if (!any(inside)) .bad_input(sprintf("no paper has a year from %s to %s", .bb_span_said(span)[1L], .bb_span_said(span)[2L]))
  data[inside, , drop = FALSE]
}

# Which years are inside `span`, for every verb: both ends included, NA an open end, a paper without a year
# outside. A year within rounding of a whole year is that year, as .bb_years() reads it, so that a paper at an
# end of the span is in or out for every verb alike. Without a span every year is inside.
.bb_span_inside <- function(years, span) {
  years <- .bb_near_years(years)
  if (is.null(span)) return(rep(TRUE, length(years)))
  from <- if (is.na(span[1L])) -Inf else span[1L]
  to <- if (is.na(span[2L])) Inf else span[2L]
  !is.na(years) & years >= from & years <= to
}

# The two ends of a span as a message writes them.
.bb_span_said <- function(span) format(c(if (is.na(span[1L])) -Inf else span[1L], if (is.na(span[2L])) Inf else span[2L]))

# `one()` on the papers of each period of `every` years, the tables stacked
# under a first column `period`. Periods start at multiples of `every`
# (1980-1989 for 10), so they are the same whatever years the data holds.
.bb_every <- function(data, every, one, year = "PY") {
  .bb_whole(every, "every")
  if (!is.finite(every)) .bad_input("`every` must be a number of years, such as 10")
  .bb_needs(data, year)
  # The periods are a grid of whole years: a fractional or infinite year is refused, not put in a period.
  years <- .bb_years(data[[year]], .bb_tidy_names(year))
  dated <- !is.na(years)
  if (!any(dated)) .bad_input(sprintf("`%s` holds no year", year))
  start <- floor(years / every) * every
  starts <- sort(unique(start[dated]))
  # Periods on a grid of `every` years (decades read 2010-2019), each named by the years of the data it
  # holds: the first and last periods end where the data does, not where the grid would.
  low <- pmax(starts, min(years[dated]))
  high <- pmin(starts + every - 1, max(years[dated]))
  label <- ifelse(low == high, format(low), sprintf("%d-%d", low, high))
  # The rows of each period, found in one pass over the papers.
  members <- split(which(dated), factor(start[dated], levels = starts))
  pieces <- lapply(members, \(rows) one(data[rows, , drop = FALSE]))
  # A period without rows still adds its (empty) table, so the columns are never lost.
  stacked <- \(tables) {
    do.call(rbind, unname(Map(\(table, period) {
      data.frame(period = rep(period, nrow(table)), table, check.names = FALSE, stringsAsFactors = FALSE)
    }, tables, label)))
  }
  about <- attr(pieces[[1L]], "describe")
  seconds <- lapply(stats::setNames(nm = names(.bb_further(pieces[[1L]]))), \(name) {
    stacked(lapply(pieces, \(piece) unclass(piece)[[name]]))
  })
  curves <- if (!is.null(about$curve)) stacked(lapply(pieces, \(piece) attr(piece, "describe")$curve))
  extra <- about[setdiff(names(about), c("kind", "what", "title", "tables", "curve", "fitted"))]
  .bb_result(stacked(lapply(pieces, as.data.frame)), about$kind, about$what,
             sprintf("%s, by period of %s: %s to %s", sub(":.*$", "", about$title),
                     if (every == 1) "1 year" else sprintf("%d years", every), label[1L], label[length(label)]),
             extra = c(extra, list(tables = if (length(seconds) > 0L) seconds, curve = curves)))
}

# A column of years or citations as numbers. A factor is read by its labels:
# as.numeric() on a factor gives the level codes, not the years.
.bb_number <- function(values) {
  if (is.factor(values)) values <- as.character(values)
  as.numeric(values)
}

# Years as numbers, a year within rounding of a whole year as that year; any other value stays as it is. For the
# verbs that group papers by year without refusing the rest.
.bb_near_years <- function(values) {
  if (is.integer(values) && !is.factor(values)) return(as.numeric(values))
  years <- .bb_number(values)
  near <- is.finite(years) & abs(years - round(years)) <= sqrt(.Machine$double.eps)
  years[near] <- round(years[near])
  years
}

# Publication years as whole calendar years. Missing years stay NA (the caller decides what to do with
# them); an infinite or fractional year is refused, since every verb counts years on a whole-year grid.
.bb_years <- function(values, column = "year") {
  if (is.integer(values) && !is.factor(values)) return(as.numeric(values))
  years <- .bb_number(values)
  # Stored reference tables repeat the same whole years millions of times.
  # Validate in batches and reuse the original vector if no rounding is needed.
  if (length(years) > 500000L) {
    bad_count <- 0
    needs_rounding <- FALSE
    for (i in seq.int(1L, length(years), by = 500000L)) {
      part <- years[i:min(length(years), i + 499999L)]
      delta <- abs(part - round(part))
      wrong <- !is.na(part) & (!is.finite(part) | delta > sqrt(.Machine$double.eps))
      if (any(wrong) && !bad_count) first <- part[which(wrong)[1L]]
      bad_count <- bad_count + sum(wrong)
      needs_rounding <- needs_rounding || any(delta != 0, na.rm = TRUE)
    }
    if (bad_count) {
      .bad_input(sprintf("`%s` must hold whole years; %d value%s %s not (first: %s)", column, bad_count,
                         if (bad_count == 1L) "" else "s", if (bad_count == 1L) "is" else "are", format(first)))
    }
    return(if (needs_rounding) round(years) else years)
  }
  bad <- !is.na(years) & (!is.finite(years) | abs(years - round(years)) > sqrt(.Machine$double.eps))
  if (any(bad)) {
    .bad_input(sprintf("`%s` must hold whole years; %d value%s %s not (first: %s)", column, sum(bad),
                       if (sum(bad) == 1L) "" else "s", if (sum(bad) == 1L) "is" else "are",
                       format(years[bad][1L])))
  }
  round(years)
}

# A count with its share of a whole: "9,717 (99.4%)".
.bb_count_share <- function(n, of) {
  sprintf("%s (%s)", format(n, big.mark = ","), if (of > 0) sprintf("%.1f%%", 100 * n / of) else "-")
}

# A count as it is written in a message: "1,300".
.bb_counted <- function(n) format(n, big.mark = ",", scientific = FALSE, trim = TRUE)

# A count of papers in words: "1 paper", "1,300 papers".
.bb_papers <- function(n) sprintf("%s paper%s", format(n, big.mark = ","), ifelse(n == 1, "", "s"))

.bb_one_string <- function(value, argument) {
  if (!(is.character(value) && length(value) == 1L && !is.na(value) && nzchar(value))) {
    .bad_input(sprintf("`%s` must be one non-empty string", argument))
  }
  invisible(value)
}

# Whether `value` is one whole number from `least` to `most`. The check is exact (`value == trunc(value)`, on
# purpose: a comparison within a tolerance lets 1e8 + 0.5 pass), and an infinite value is whole only where `most`
# is Inf, that is, where the caller reads Inf as "no limit".
.bb_is_whole <- function(value, least, most) {
  is.numeric(value) && length(value) == 1L && !is.na(value) && value >= least && value <= most &&
    (is.infinite(value) || isTRUE(value == trunc(value)))
}

# A count, a year or a seed: one finite whole number from `least` to `most`. `most` is by default the largest
# integer, since such a value sizes a loop, a sample or a seed and is coerced to an integer further on; a huge
# value is refused by class rather than failing on allocation or in set.seed(). `most = Inf` is for the rare
# argument where Inf means "no limit" (the caller then handles Inf itself).
.bb_whole <- function(value, argument, least = 1, most = .Machine$integer.max) {
  if (!.bb_is_whole(value, least, most)) {
    .bad_input(sprintf("`%s` must be one whole number, %s or more%s", argument, format(least, big.mark = ","),
                       if (is.finite(most)) sprintf(" and at most %s", format(most, big.mark = ",")) else ""))
  }
  invisible(value)
}

# How many entries a ranking returns: a whole number of 1 or more, or every entry, asked for as Inf or "all".
# The one check of every `n` of the package; what comes back is a number, Inf for every entry.
.bb_n <- function(n, argument = "n", least = 1) {
  if (identical(n, "all")) return(Inf)
  if (!.bb_is_whole(n, least, Inf)) {
    .bad_input(sprintf("`%s` must be one whole number, %s or more, or Inf or \"all\" for every entry", argument,
                       format(least)))
  }
  n
}

# The entries a network of bibnets keeps, as bibnets takes them: a whole number, or NULL for every entry,
# which is asked for here as NULL, Inf or "all".
.bb_n_network <- function(n) {
  if (is.null(n)) return(NULL)
  n <- .bb_n(n)
  if (is.finite(n)) n else NULL
}

.bb_column <- function(data, what, column) {
  chosen <- if (is.null(column)) .bb_fields[[what]] else column
  .bb_one_string(chosen, "column")
  if (!chosen %in% names(data)) {
    hint <- if (chosen %in% c("AU_CO", "AU1_CO")) "; country_extract() adds it" else ""
    .bad_input(sprintf("`data` has no column %s%s", .bb_named(chosen), hint))
  }
  chosen
}

.bb_needs <- function(data, columns) {
  absent <- setdiff(columns, names(data))
  if (length(absent) > 0L) {
    hint <- if (any(absent %in% c("AU_CO", "AU1_CO"))) {
      "; country_extract() adds the countries"
    } else if ("SR" %in% absent) {
      "; bibliometrix::metaTagExtraction() adds SR"
    } else {
      ""
    }
    .bad_input(sprintf("`data` has no column(s) %s%s", paste(.bb_named(absent), collapse = ", "), hint))
  }
  invisible(data)
}

# A column as the user names it: the tidy name, with the bibliometrix tag beside it where the two differ.
.bb_named <- function(columns) {
  tidy <- .bb_tidy_names(columns)
  ifelse(tidy == columns, sprintf("`%s`", columns), sprintf("`%s` (%s)", tidy, columns))
}

# The country a name stands for: capitals do not make another country, and one country written two ways (Turkey,
# Tuerkiye; United States, USA) is one, by the names of the map.
.bb_country_key <- function(name) {
  upper <- toupper(name)
  ifelse(upper %in% names(.bb_map_names), toupper(.bb_map_names[upper]), upper)
}

# The distinct countries of each paper, from `country` (AU_CO): one entry per author. An author at addresses in
# two countries is written "Finland | Sweden", and one country written two ways (Turkey, Tuerkiye; United
# States, USA) is one country, by the names of the map. A paper without a country gives none.
# Long, not a list per paper: `paper` and `name`, one element per country of a paper, the papers in order and
# each paper's countries in the order written; `count`, the countries of each paper.
.bb_paper_countries <- function(data, sep = ";") {
  cells <- as.character(data$AU_CO)
  # One split of the whole column, at `sep` and at "|" alike; each distinct name is cleaned once, not once per author.
  # Only the cells that hold a "|" are rewritten, so the column is not copied.
  barred <- which(grepl("|", cells, fixed = TRUE))
  if (length(barred) > 0L) cells[barred] <- gsub("|", sep, cells[barred], fixed = TRUE)
  parts <- strsplit(cells, sep, fixed = TRUE)
  rm(cells)
  paper <- rep.int(seq_along(parts), lengths(parts))
  name <- unlist(parts, use.names = FALSE) %||% character()
  papers <- length(parts)
  rm(parts)
  name <- .bb_on_unique(name, \(written) .bb_country_key(trimws(written)))
  kept <- !is.na(name) & nzchar(name)
  paper <- paper[kept]
  name <- name[kept]
  # A country written twice on a paper is one country of it, in the order of its first appearance.
  once <- .bb_first_pairs(paper, match(name, unique(name)), length(unique(name)))
  list(paper = paper[once], name = name[once], count = tabulate(paper[once], nbins = papers))
}

# ---- tokens --------------------------------------------------------------------

# The records that do not repeat the label (SR) of an earlier one. A label that is missing or empty names no
# record, so it is no repeat of another.
.bb_first_label <- function(label) {
  is.na(label) | !nzchar(as.character(label)) | !duplicated(label)
}

# The terms of one field as bibliometrix reads them: `row` (the paper's row in
# `data`) and `term`, one element per appearance, missing terms dropped.
# Each rule is the code path bibliometrix takes for that field:
#   author       biblioAnalysis(): split on `sep`, both ends trimmed
#   source       biblioAnalysis(): commas deleted, one term per paper
#   affiliation  biblioAnalysis(): fixed split, leading space trimmed, a paper
#                with an empty field counted under "NA"
#   tag          tableTag(): papers with a repeated SR dropped, white space,
#                full stops and commas made one space, empty terms dropped
#   plain        table(): the value as it is
# Flatten batches before combining them. No list with one R object per paper
# is needed for the full input, even with multi-million-row character columns.
.bb_split_values <- function(values, sep, affiliation = FALSE, block = 100000L) {
  one <- \(cells) {
    parts <- strsplit(cells, sep, fixed = TRUE)
    if (affiliation) parts[lengths(parts) == 0L] <- "NA"
    list(size = lengths(parts), term = unlist(parts, use.names = FALSE) %||% character())
  }
  if (length(values) <= block) return(one(values))
  parts <- lapply(seq.int(1L, length(values), by = block), \(i) one(values[i:min(i + block - 1L, length(values))]))
  list(size = unlist(lapply(parts, '[[', "size"), use.names = FALSE),
       term = unlist(lapply(parts, '[[', "term"), use.names = FALSE))
}

.bb_tokens <- function(data, what, column = NULL, sep = ";") {
  field <- .bb_column(data, what, column)
  rule <- if (is.null(column)) .bb_rules[[what]] else "tag"
  # References kept as a list (CR) are joined as the readers join them.
  values <- as.character(.bb_flat_field(data[[field]], field))
  rows <- seq_len(nrow(data))
  if (rule %in% c("source", "plain")) {
    term <- if (rule == "source") gsub(",", "", values, fixed = TRUE) else values
    # An empty or blank cell holds no entry. A source is written on many papers, and is trimmed once.
    keep <- !is.na(term) & nzchar(.bb_on_unique(term, trimws))
    return(list(row = rows[keep], term = term[keep], per_paper = NULL, frame = rows))
  }
  if (rule == "tag" && "SR" %in% names(data)) {
    once <- .bb_first_label(data$SR)
    values <- values[once]
    rows <- rows[once]
  }
  # An author in two countries is written "Finland | Sweden" (the OpenAlex reader): two countries, not one
  # country of that name.
  if (field %in% c("AU_CO", "AU1_CO")) values <- gsub("|", sep, values, fixed = TRUE)
  # `sep` is the separator as written, not a pattern: "|" parts the values at "|".
  parts <- .bb_split_values(values, sep, rule == "affiliation")
  per_paper <- parts$size
  row <- rep.int(rows, per_paper)
  term <- parts$term
  rm(parts)
  term <- .bb_on_unique(term, \(written) {
    switch(rule,
           author = .bb_trim(written, "(^[[:space:]]+|[[:space:]]+$)", global = TRUE),
           affiliation = .bb_trim(written, "^\\s+", global = FALSE),
           tag = trimws(.bb_squash(written)))
  })
  keep <- !is.na(term) & nzchar(term)
  # `frame`: the papers counted, without the repeated records a tag rule drops.
  if (!all(keep)) {
    row <- row[keep]
    term <- term[keep]
  }
  tokens <- list(row = row, term = term, per_paper = per_paper, frame = rows)
  if (rule != "author") return(tokens)
  # The byline is the authors written on it: a blank entry ("Berg A; ") is no author, nor is a missing byline.
  # `per_paper` and `first` have one value for each paper: its authors, and the first of them (NA for none).
  tokens$per_paper <- tabulate(tokens$row, nbins = length(rows))
  tokens$first <- rep(NA_character_, length(rows))
  present <- tokens$per_paper > 0L
  tokens$first[present] <- tokens$term[(cumsum(tokens$per_paper) - tokens$per_paper + 1L)[present]]
  # Each appearance's part of its paper, shared equally among the paper's authors.
  tokens$share <- 1 / tokens$per_paper[tokens$row]
  tokens
}

# Trimming only the terms that carry white space: same result, far fewer
# regular-expression calls on a large corpus.
# A cleaning of terms done once for each distinct term: a keyword or a name is written
# on many papers, and is cleaned once. `clean` must give one value for each value it is given.
.bb_on_unique <- function(term, clean) {
  distinct <- unique(term)
  clean(distinct)[match(term, distinct)]
}

.bb_trim <- function(term, pattern, global) {
  spaced <- !is.na(term) & grepl("^[[:space:]]|[[:space:]]$", term)
  term[spaced] <- if (global) gsub(pattern, "", term[spaced]) else sub(pattern, "", term[spaced])
  term
}

.bb_squash <- function(term) {
  marked <- !is.na(term) & grepl("[[:space:].,]", term)
  term[marked] <- gsub("\\s+|\\.|\\,", " ", term[marked])
  term
}

# The sum of `x` in each of `bins` groups numbered by `code`; 0 for a group without members.
.bb_sum_by <- function(x, code, bins) {
  sums <- numeric(bins)
  if (length(x) == 0L) return(sums)
  grouped <- rowsum(x, code, reorder = TRUE)
  # The rows of rowsum() are the groups in sorted order: read as numbers, not back from the row names.
  sums[sort(unique(code), na.last = TRUE)] <- grouped[, 1L]
  sums
}

# `step` applied to `value` again and again until `settled(before, after)` or `most` passes: a fixed point,
# where each pass needs the one before (each pass is vectorised over everything it moves). Recursion, at most
# `most` deep, so that it stops the pass it settles. Returns the last value, the one before it, the passes
# made and whether it settled; the caller says what an unsettled result means.
.bb_until <- function(value, step, settled, most, passes = 1L) {
  after <- step(value)
  if (isTRUE(settled(value, after))) return(list(value = after, before = value, passes = passes, settled = TRUE))
  if (passes >= most) return(list(value = after, before = value, passes = passes, settled = FALSE))
  .bb_until(after, step, settled, most, passes + 1L)
}

# stats::glm() without its warning that the fit did not converge: the caller reads `converged` and gives that
# warning under its own class. Every other warning is passed on.
.bb_glm <- function(formula, family) {
  said <- gettext("glm.fit: algorithm did not converge", domain = "R-stats")
  withCallingHandlers(stats::glm(formula, family = family),
                      warning = \(w) if (identical(conditionMessage(w), said)) invokeRestart("muffleWarning"))
}

# Kolmogorov-Smirnov comparison of two vectors, as bibliometrix runs it. Its
# one expected warning, that ties make the p-value approximate, is not passed on.
.bb_ks <- function(observed, expected) {
  withCallingHandlers(
    stats::ks.test(observed, expected, exact = FALSE),
    warning = \(w) if (grepl("ties", conditionMessage(w), fixed = TRUE)) invokeRestart("muffleWarning")
  )
}

# Terms counted as sort(table(term), decreasing = TRUE) counts them: one row
# per distinct term, most appearances first, ties in the order of sort().
# One spelling per entry when the data is not all in capitals: "Learning analytics"
# and "learning analytics" are one keyword, shown in its most frequent spelling.
# Data in capitals (bibliometrix) is left exactly as it is.
.bb_one_spelling <- function(term) {
  spellings <- unique(term)
  folded <- toupper(spellings)
  if (identical(spellings, folded) || !anyDuplicated(folded)) return(term)
  code <- match(term, spellings)
  used <- tabulate(code, nbins = length(spellings))
  # The most used spelling of each entry; the first in sort order among equals.
  best <- order(folded, -used, spellings, method = "radix")
  first <- best[!duplicated(folded[best])]
  # By match(), since an empty text names no element of a vector.
  spellings[first][match(folded, folded[first])][code]
}

# sort() of a character vector without names, in the order the locale collates it, without collating every
# comparison where that is not needed. Sorting by collation is the slowest step of counting a field of hundreds
# of thousands of names, while names in capitals mostly collate in the order of their bytes. So an order that a
# radix sort gives at once (by bytes; then by bytes of the names in capitals) is tried first, and taken only when
# the locale confirms that it strictly increases: then it is the one order sort() can give. Else sort() sorts.
.bb_sort_text <- function(text) {
  text <- text[!is.na(text)]
  if (length(text) < 2L) return(text)
  by_bytes <- text[order(text, method = "radix")]
  if (!is.unsorted(by_bytes, strictly = TRUE)) return(by_bytes)
  by_capitals <- text[order(toupper(text), text, method = "radix")]
  if (!is.unsorted(by_capitals, strictly = TRUE)) return(by_capitals)
  sort(text)
}

.bb_count <- function(term) {
  term <- .bb_one_spelling(term)
  levels <- .bb_sort_text(unique(term))
  code <- match(term, levels)
  papers <- tabulate(code, nbins = length(levels))
  by_count <- order(-papers, method = "radix")
  index <- integer(length(levels))
  index[by_count] <- seq_along(by_count)
  list(name = levels[by_count], papers = papers[by_count], code = index[code])
}

# The weight of each position on a paper of `size` authors, before it is made to
# add to 1 over the paper: the schemes of crisstats::compute_fractional_counts().
.bb_position_weight <- function(counting, position, size, first_last_weight, position_weights) {
  switch(counting,
         fractional = rep(1, length(position)),
         harmonic = 1 / position,
         arithmetic = size - position + 1,
         first_last = ifelse(position == 1L | position == size, first_last_weight, 1),
         geometric = 0.5^(position - 1L),
         position_weighted = position_weights[pmin(position, length(position_weights))])
}

# Fractional counting of countries. Every paper counts 1, shared among its authors (the entries of `country`,
# one per author, in their order): equally ("fractional"), or by the author's position. An author in two
# countries ("Finland | Sweden", as the OpenAlex reader writes it) divides that share equally between them;
# a country written twice for one author is one country. A paper by one author in Switzerland and two in
# Germany gives Switzerland 1/3 and Germany 2/3 when shared equally. An author without a country takes no
# share: the paper is shared among the authors who have one, each keeping the weight of its position. The
# papers are those whole counting counts: one for each distinct label (SR).
.bb_fractional_countries <- function(data, n, sep, counting = "fractional", first_last_weight = 2,
                                     position_weights = c(1, 0.8, 0.6, 0.4), remove = NULL) {
  if (!"AU_CO" %in% names(data)) {
    .bad_input("fractional counting needs `country` (AU_CO); country_extract() adds it")
  }
  cells <- as.character(data$AU_CO)
  if ("SR" %in% names(data)) {
    cells <- cells[.bb_first_label(data$SR)]
  }
  authors <- strsplit(cells, sep, fixed = TRUE)
  size <- lengths(authors)
  paper <- rep.int(seq_along(authors), size)
  written <- unlist(authors, use.names = FALSE) %||% character()
  weight <- .bb_position_weight(counting, sequence(size), size[paper], first_last_weight, position_weights)
  # The countries of each author, each once: capitals and spacing do not make a second country.
  held <- strsplit(written, "|", fixed = TRUE)
  author <- rep.int(seq_along(written), lengths(held))
  term <- .bb_on_unique(unlist(held, use.names = FALSE) %||% character(), \(name) trimws(.bb_squash(name)))
  named <- !is.na(term) & nzchar(term)
  named <- named & !duplicated(paste(author, toupper(term), sep = "\r"))
  author <- author[named]
  term <- .bb_one_spelling(term[named])
  countries_of <- tabulate(author, nbins = length(written))
  placed <- countries_of > 0L
  paper_weight <- .bb_sum_by(weight[placed], paper[placed], length(authors))
  share <- (weight / paper_weight[paper] / countries_of)[author]
  papers <- sum(paper_weight > 0)
  # A country left out is left out after the shares are made: the shares of the others do not grow.
  if (!is.null(remove)) {
    gone <- .bb_removed(term, remove, "tag", "countries", "frequencies")
    share <- share[!gone]
    term <- term[!gone]
  }
  entries <- sort(unique(term))
  counted <- .bb_sum_by(share, match(term, entries), length(entries))
  by_share <- order(-counted, entries, method = "radix")
  counted <- counted[by_share]
  table <- data.frame(rank = rank(-round(counted, 8L), ties.method = "min"), name = entries[by_share],
                      papers = counted, percent_papers = 100 * counted / papers,
                      cumulative_percent = 100 * cumsum(counted) / papers, stringsAsFactors = FALSE)
  shown <- .bb_head(table, n)
  .bb_result(shown, "top", "countries",
             sprintf("Top countries, %s counting: %s of %s, in %s papers with a country",
                     gsub("_", "-", counting, fixed = TRUE), format(nrow(shown), big.mark = ","),
                     format(nrow(table), big.mark = ","), format(papers, big.mark = ",")), ranking = TRUE)
}

.bb_table <- function(data, what, column, sep, remove = NULL, caller = NULL, only_found = FALSE) {
  tokens <- .bb_tokens(data, what, column, sep)
  if (!is.null(remove)) {
    gone <- .bb_removed(tokens$term, remove, if (is.null(column)) .bb_rules[[what]] else "tag", what, caller, only_found)
    tokens$row <- tokens$row[!gone]
    tokens$term <- tokens$term[!gone]
    if (!is.null(tokens$share)) tokens$share <- tokens$share[!gone]
  }
  counted <- .bb_count(tokens$term)
  c(tokens, counted)
}

# The indices of each entry from its papers: `row` (the paper), `term` (the
# entry), `team` (the authors of the paper, for authors) for each appearance.
.bb_indices <- function(row, term, team, cited, all_years, current_year, authors) {
  # The papers counted all have a count of citations (the callers take those): the counts below are tallies.
  stopifnot("every paper of `row` must have a count of citations" = !anyNA(cited[row]))
  entries <- unique(term)
  code <- match(term, entries)
  size <- tabulate(code, nbins = length(entries))
  # How many of each entry's appearances meet a condition; every entry has one appearance or more.
  tally <- \(group, met) tabulate(group[met], nbins = length(entries))
  # Each entry's papers, most cited first, and each paper's place among them.
  by_citations <- order(code, -cited[row], method = "radix")
  sorted <- cited[row][by_citations]
  group <- code[by_citations]
  place <- sequence(size)
  running <- cumsum(sorted)
  before <- c(0, running[cumsum(size)])[seq_along(size)]
  together <- running - rep.int(before, size)
  g <- tally(group, together >= place^2)
  rm(by_citations, running, together, before)
  years <- all_years[row]
  by_year <- order(code, years, method = "radix")
  first_year <- years[by_year][cumsum(size) - size + 1L]
  first_year[tally(code, is.na(years)) > 0L] <- NA_real_
  rm(by_year, years)
  h <- tally(group, sorted >= place)
  table <- data.frame(name = entries, h_index = h,
                      g_index = g,
                      # An author whose first paper is after `current_year` has no years of career yet.
                      m_index = ifelse(current_year >= first_year, h / (current_year - first_year + 1), NA_real_),
                      i10_index = tally(group, sorted >= 10),
                      citations = as.vector(rowsum(sorted, group, reorder = TRUE)),
                      papers = size, first_year = first_year, stringsAsFactors = FALSE)
  if (authors) {
    # h-frac: the h-index of the citations of each paper shared among its authors.
    rm(sorted, group)
    shared <- cited[row] / team
    by_share <- order(code, -shared, method = "radix")
    h_frac <- tally(code[by_share], shared[by_share] >= place)
    table <- cbind(table[c("name", "h_index")], h_frac = h_frac, table[setdiff(names(table), c("name", "h_index"))])
  }
  table
}

.bb_position_arg <- function(position, what) {
  if (is.null(position)) return(NULL)
  places <- c("first", "last", "middle", "sole", "lead", "compared")
  if (!(is.character(position) && length(position) == 1L && position %in% places)) {
    .bad_input("`position` must be \"first\", \"last\", \"middle\", \"sole\", \"lead\" or \"compared\"")
  }
  if (what != "authors") .bad_input("`position` is for the authors")
  position
}

# The appearances of authors in one place on the byline. The first and the last
# author are read on papers with two authors or more; `lead` is the first or the only author.
.bb_in_position <- function(which, place, team) {
  switch(which, first = team > 1L & place == 1L, last = team > 1L & place == team,
         middle = team > 1L & place > 1L & place < team, sole = team == 1L, lead = place == 1L)
}

# The h-index of each group: the largest h such that h of its papers have h
# citations or more each (Hirsch, 2005). `code` numbers the group of each paper.
.bb_h_by <- function(cited, code, groups) {
  known <- !is.na(cited)
  by_citations <- order(code[known], -cited[known], method = "radix")
  group <- code[known][by_citations]
  sorted <- cited[known][by_citations]
  # Each paper's place among its group's papers, most cited first: the groups are sorted, so the places run
  # 1, 2, ... within each; one vector, not one per group.
  place <- sequence(tabulate(group, nbins = groups))
  tabulate(group[sorted >= place], nbins = groups)
}

# The first appearance of each distinct pair of two positive whole numbers, `second` at most `of`: one
# number per pair, so no data frame is pasted into text to find the pairs.
.bb_first_pairs <- function(first, second, of) {
  if (length(first) == 0L) return(logical())
  # A bound below a value would make two pairs one number: a fault of the caller, never a result.
  stopifnot("`second` must be at most `of`" = max(second) <= of)
  # One number per pair while the numbers stay exact; past that, the pairs are sorted and compared.
  if (as.numeric(max(first)) * of < 2^52) return(!duplicated((as.numeric(first) - 1) * of + second))
  by_pair <- order(first, second, method = "radix")
  same <- c(FALSE, first[by_pair][-1L] == first[by_pair][-length(first)] &
                   second[by_pair][-1L] == second[by_pair][-length(first)])
  kept <- logical(length(first))
  kept[by_pair] <- !same
  kept
}

# The first appearance of each distinct pair of values of two vectors of any type (NA a value like any other):
# unique() of a data frame of the two, as an index, without pasting the rows into text.
.bb_first_of <- function(first, second) {
  !duplicated(.bb_pair_key(first, second))
}

# One number for each pair of values of two vectors of any type (NA a value like any other): equal pairs, equal
# numbers. To match the pairs of two sets, key them together: .bb_pair_key(c(a1, a2), c(b1, b2)). Used where
# paste(first, second) would make a text for every pair.
.bb_pair_key <- function(first, second) {
  one <- match(first, unique(first))
  other <- match(second, unique(second))
  of <- max(other, 0L)
  if (as.numeric(max(one, 0L)) * of < 2^52) return((as.numeric(one) - 1) * of + other)
  # Past the exact range of one number: the pairs numbered in sorted order.
  by_pair <- order(one, other, method = "radix")
  fresh <- c(TRUE, one[by_pair][-1L] != one[by_pair][-length(one)] | other[by_pair][-1L] != other[by_pair][-length(one)])
  key <- numeric(length(one))
  key[by_pair] <- cumsum(fresh)
  key
}

# The place of each element among the elements of its group, in their order: stats::ave(x, group, FUN =
# seq_along) without a call for each group. NA is a group like any other.
.bb_occurrence <- function(group) {
  code <- match(group, unique(group))
  place <- integer(length(code))
  place[order(code, method = "radix")] <- sequence(tabulate(code, nbins = max(code, 0L)))
  place
}

# The running sum of `x` within each group, in the order of the elements: stats::ave(x, group, FUN = cumsum)
# without a call for each group. Whole numbers stay whole numbers.
.bb_cumsum_by <- function(x, group) {
  code <- match(group, unique(group))
  by_group <- order(code, method = "radix")
  size <- tabulate(code, nbins = max(code, 0L))
  running <- cumsum(as.numeric(x[by_group]))
  ends <- cumsum(size)
  summed <- numeric(length(x))
  summed[by_group] <- running - rep.int(c(0, running[ends])[seq_along(size)], size)
  if (is.integer(x)) as.integer(summed) else summed
}

# The smallest `value` of each of `bins` groups numbered by `code` (the largest, with `largest`); NA for a
# group without a value.
.bb_extreme_by <- function(value, code, bins, largest = FALSE) {
  extreme <- rep(NA_real_, bins)
  by_group <- order(code, if (largest) -value else value, method = "radix")
  first <- !duplicated(code[by_group])
  extreme[code[by_group][first]] <- value[by_group][first]
  extreme
}

# For each pair (`row`, `code`), the values of that row among `values` written per row (`at`): the pairs of
# `code` and value, as integer codes, without a join. `rows` is the number of rows.
.bb_spread_by_row <- function(row, code, at, values, rows) {
  by_row <- order(at, method = "radix")
  sorted <- values[by_row]
  size <- tabulate(at, nbins = rows)
  start <- cumsum(size) - size
  times <- size[row]
  list(code = rep.int(code, times), value = sorted[rep.int(start[row], times) + sequence(times)])
}

# For each code, the number of distinct values among the values of its rows: each pair (`row`, `code`) takes
# the values written for that row (`at`, `values`, as for .bb_spread_by_row()); `rows` is the number of rows,
# `bins` the number of codes and `of` the largest value. The pairs of a large field and its bylines run to tens
# of millions, so they are spread a block of codes at a time, about `block` pairs each (a million: some 30 Mb of
# working memory, as fast as larger blocks), and no block is held with another: a code is never parted between
# two blocks, so the counts of the blocks add up to the whole.
.bb_distinct_spread <- function(row, code, at, values, rows, bins, of, block = 2^20) {
  if (length(row) == 0L) return(integer(bins))
  by_code <- order(code, method = "radix")
  row <- row[by_code]
  code <- code[by_code]
  if (is.unsorted(at)) values <- values[order(at, method = "radix")]
  size <- tabulate(at, nbins = rows)
  start <- cumsum(size) - size
  times <- size[row]
  # Each code goes to the block where its first pair falls, counted in pairs spread.
  first <- which(!duplicated(code))
  before <- cumsum(as.numeric(times)) - times
  part <- floor(before[first] / block)
  boundaries <- c(first[!duplicated(part)], length(row) + 1L)
  result <- integer(bins)
  for (i in seq_len(length(boundaries) - 1L)) {
    inside <- boundaries[i]:(boundaries[i + 1L] - 1L)
    k <- times[inside]
    item <- rep.int(code[inside], k)
    value <- values[rep.int(start[row[inside]], k) + sequence(k)]
    distinct <- item[.bb_first_pairs(item, value, of)]
    low <- code[inside[1L]]
    high <- code[inside[length(inside)]]
    result[low:high] <- tabulate(distinct - low + 1L, nbins = high - low + 1L)
  }
  result
}

# The entries of a field, one row each: their papers and what those papers carry.
# `counted`, the field as .bb_table() counts it, and `authors`, the authors as .bb_table() counts them without
# `remove`, are given by a caller that holds them already (data_descriptives()), so that they are not read again.
.bb_describe_entries <- function(data, what, n, column, sep, remove, counted = NULL, authors = NULL) {
  counted <- counted %||% .bb_table(data, what, column, sep, remove, "describe")
  entries <- length(counted$name)
  # A paper that names an entry twice is one paper of that entry.
  once <- .bb_first_pairs(counted$row, counted$code, entries)
  papers <- tabulate(counted$code[once], nbins = entries)
  total_entries <- entries
  # Only the paper counts and names determine rank. Restrict joins, h-indices
  # and year summaries to the displayed entries after counting distinct papers.
  chosen <- .bb_head(order(-papers, counted$name, method = "radix"), n)
  entries <- length(chosen)
  index <- integer(total_entries)
  index[chosen] <- seq_along(chosen)
  keep <- which(once & index[counted$code] > 0L)
  held <- list(row = counted$row[keep], code = index[counted$code[keep]])
  rm(once, keep, index)
  papers <- papers[chosen]
  table <- data.frame(name = counted$name[chosen], papers = papers, percent_papers = 100 * papers / nrow(data),
                      stringsAsFactors = FALSE)
  if ("PY" %in% names(data)) {
    year <- .bb_number(data$PY)[held$row]
    dated <- !is.na(year)
    year <- year[dated]
    code <- held$code[dated]
    table$first_year <- .bb_extreme_by(year, code, entries)
    table$last_year <- .bb_extreme_by(year, code, entries, largest = TRUE)
    years <- unique(year)
    active <- as.numeric(tabulate(code[.bb_first_pairs(code, match(year, years), length(years))], nbins = entries))
    # An entry without a dated paper has no years, not 0 years.
    active[active == 0] <- NA_real_
    table$active_years <- active
  }
  if ("AU" %in% names(data) && !(what == "authors" && is.null(column))) {
    # One number per author, one spelling each: the code of the counted authors where they are given (one code
    # per spelling, as the spellings themselves), else the place of the spelling among those written.
    author_code <- if (is.null(authors)) .bb_author_codes(data, sep) else {
      list(row = authors$row, code = authors$code, of = length(authors$name))
    }
    # The authors of each entry's papers, as numbers: a field of millions of papers is joined to its bylines
    # without a data frame of the join.
    table$authors <- .bb_distinct_spread(held$row, held$code, author_code$row, author_code$code, nrow(data), entries,
                                         author_code$of)
  }
  if ("TC" %in% names(data)) {
    cited <- .bb_number(data$TC)[held$row]
    known <- !is.na(cited)
    with_count <- tabulate(held$code[known], nbins = entries)
    table$citations <- .bb_sum_by(ifelse(known, cited, 0), held$code, entries)
    table$citations_per_paper <- ifelse(with_count > 0L, table$citations / with_count, NA_real_)
    table$uncited_percent <- ifelse(with_count > 0L, 100 * as.numeric(tabulate(held$code[known & cited == 0], nbins = entries)) / with_count,
                                    NA_real_)
    table$h_index <- .bb_h_by(cited, held$code, entries)
  }
  shown <- cbind(rank = rank(-table$papers, ties.method = "min"), table)
  .bb_result(shown, "entries", what, sprintf("%s: %s of %s", tools::toTitleCase(.bb_label(what, column)),
                                             format(nrow(shown), big.mark = ","), format(total_entries, big.mark = ",")),
             ranking = TRUE)
}

# The authors of each paper as numbers, one per spelling (.bb_one_spelling()): `row` and `code` for each
# appearance, and `of`, the number of codes. The codes are those of the spellings in order of appearance.
.bb_author_codes <- function(data, sep) {
  tokens <- .bb_tokens(data, "authors", NULL, sep)
  spelled <- .bb_one_spelling(tokens$term)
  names_written <- unique(spelled)
  list(row = tokens$row, code = match(spelled, names_written), of = length(names_written))
}

# The age of each paper in years, the year of publication counted as the first.
# A paper dated after `current_year` (an early-access record) has no age yet: it
# gets NA, and is counted in a message, where dividing by its age would give Inf.
.bb_age <- function(years, current_year, caller) {
  age <- current_year - years + 1
  ahead <- !is.na(age) & age < 1
  if (any(ahead)) {
    message(sprintf("%s: %s papers are dated after %s and have no citations per year", caller,
                    format(sum(ahead), big.mark = ","), format(current_year)))
    age[ahead] <- NA_real_
  }
  age
}

# ---- one field, every field, or a table of an analysis --------------------------

# `what` checked: NULL (every field) or one of `choices`.
# The field of the keywords: the authors' keywords, or with `plus = TRUE` the Keywords Plus.
.bb_plus_field <- function(plus) {
  if (!(isTRUE(plus) || isFALSE(plus))) .bad_input("`plus` must be TRUE or FALSE")
  if (plus) "keywords_plus" else "keywords"
}

.bb_what <- function(what, choices) {
  if (is.null(what)) return(NULL)
  if (!(is.character(what) && length(what) == 1L && !is.na(what) && what %in% choices)) {
    .bad_input(sprintf("`what` must be NULL, for every field, or one of %s", paste(dQuote(choices, FALSE), collapse = ", ")))
  }
  what
}

# Tables one under the other, the name of each in a first column `what`; a column
# one table has not is NA for it.
.bb_stack <- function(tables) {
  pieces <- Map(\(table, name) cbind(what = rep(name, nrow(as.data.frame(table))), as.data.frame(table), stringsAsFactors = FALSE),
                tables, names(tables))
  columns <- unique(unlist(lapply(pieces, names)))
  filled <- lapply(pieces, \(piece) {
    piece[setdiff(columns, names(piece))] <- NA
    piece[columns]
  })
  stacked <- do.call(rbind, filled)
  rownames(stacked) <- NULL
  stacked
}

# A verb called without a field: the same verb for every field the data has, one
# table. What `remove` leaves out is said once, for the fields that hold it.
.bb_every_field <- function(data, sep, remove, caller, one) {
  fields <- names(.bb_fields)[.bb_fields %in% names(data)]
  if (length(fields) == 0L) .bad_input("`data` has none of the fields that are counted")
  if (!is.null(remove)) {
    invisible(lapply(fields, \(field) .bb_table(data, field, NULL, sep, remove, caller, only_found = TRUE)))
  }
  .bb_set(stats::setNames(lapply(fields, \(field) one(field, .bb_remove_quiet(remove))), fields))
}

# Several tables of one kind, one per field: each a tidy data frame of its own, as
# bibliometrix::biblioAnalysis() returns its tables side by side.
.bb_set <- function(tables) structure(tables, class = "scientometrics_tables")

#' Print, stack and draw the tables a verb returns for every field
#'
#' @description
#' [keyword_descriptives()], [keyword_thresholds()], [keyword_concentration()] and [keyword_distribution()],
#' called for every field, count every field the data has and return a
#' `scientometrics_tables`: one result per field, named by the field
#' (`"sources"`, `"authors"`, `"institutions"`, `"countries"`, `"keywords"`,
#' `"keywords_plus"`, `"document_types"`), each the result the verb returns
#' for that field alone. These methods print the set, stack it into one data
#' frame, and draw it.
#'
#' `as.data.frame()` puts the main tables one under the other, the field in a
#' first column `what`. A column that one field's table lacks (such as
#' `papers_fractional`, which only the authors have) is `NA` for the other
#' fields. With `table`, it returns the main table of one field. [get_results()]
#' returns a named list of main tables. Use `type = "all"` to include
#' supplementary tables.
#'
#' @param x A `scientometrics_tables`, from one of the verbs above called
#'   for every field.
#' @param table For `as.data.frame()`: the field whose table is wanted, such as
#'   `"keywords"`. Default `NULL`: every table, stacked.
#' @param row.names,optional Unused; present for the generic.
#' @param ... For `print()`, passed to the print method of each result (for
#'   example `n`, the rows shown of each). For `plot()`, passed to the plot
#'   method of each result (for example `type` or `measure`).
#'
#' @return `print()` prints the result of each field, a blank line after each,
#'   and returns `x` invisibly. `as.data.frame()` returns a base data frame:
#'   without `table`, one row per entry of each field, with a first column
#'   `what` (the field) before the columns of the tables; with `table`, the main
#'   table of that field alone. `plot()` prints the figure of each field and
#'   returns the figures invisibly, a list of `ggplot` objects named by field.
#'   Raises `scientometrics_bad_input` when `table` is not one non-empty string
#'   or names a field the set does not hold.
#'
#' @seealso [get_results()] to select tables of the set; [keyword_descriptives()],
#'   [keyword_thresholds()], [keyword_concentration()] and [keyword_distribution()], which make it.
#'
#' @keywords internal
#' @name scientometrics_tables
NULL

#' @rdname scientometrics_tables
#' @export
print.scientometrics_tables <- function(x, ...) {
  invisible(lapply(unclass(x), \(table) {
    print(table, ...)
    cat("\n")
  }))
  invisible(x)
}

#' @rdname scientometrics_tables
#' @export
as.data.frame.scientometrics_tables <- function(x, row.names = NULL, optional = FALSE, ..., table = NULL) {
  tables <- unclass(x)
  if (is.null(table)) return(.bb_stack(tables))
  .bb_one_string(table, "table")
  if (!table %in% names(tables)) {
    .bad_input(sprintf("there is no table of \"%s\"; there are %s", table, paste(dQuote(names(tables), FALSE), collapse = ", ")))
  }
  as.data.frame(tables[[table]])
}

#' @rdname scientometrics_tables
#' @export
plot.scientometrics_tables <- function(x, ...) {
  figures <- lapply(unclass(x), \(table) plot(table, ...))
  invisible(lapply(figures, print))
  invisible(figures)
}

# A table taken from an analysis by the verb that makes it. The analysis is
# already made: an argument that would change the count is refused, not ignored.
.bb_taken <- function(x, kind, what, call, n = NULL, alone = NULL) {
  given <- setdiff(names(call)[-1L], c("", "data", "what", "n"))
  if (length(given) > 0L) {
    .bad_input(sprintf("%s is set in data_descriptives(), not when a table is taken from it",
                       paste(sprintf("`%s`", given), collapse = ", ")))
  }
  tables <- .bb_flat_analysis(x)
  cut <- \(table) {
    if (is.null(n) || !.bb_is_ranking(table) || "period" %in% names(.bb_main(table))) return(table)
    .bb_with_main(table, \(main) .bb_head(main, .bb_n(n)))
  }
  if (is.null(what) && is.null(alone)) {
    held <- names(tables)[startsWith(names(tables), paste0(kind, "_"))]
    if (length(held) == 0L) .bad_input(sprintf("the analysis has no table of %s", kind))
    return(.bb_set(stats::setNames(lapply(tables[held], cut), substring(held, nchar(kind) + 2L))))
  }
  name <- if (is.null(what)) alone else paste0(kind, "_", what)
  if (!name %in% names(tables)) {
    .bad_input(sprintf("the analysis has no %s%s; it was not asked for, or could not be made from the data", kind,
                       if (is.null(what)) "" else sprintf(" of %s", what)))
  }
  cut(tables[[name]])
}

# The values of `remove`, checked, as one character vector; NULL stays NULL. A list
# already checked comes back as it is, with its mark that the message was given.
.bb_remove_list <- function(remove) {
  if (is.null(remove)) return(NULL)
  if (isTRUE(attr(remove, "checked"))) return(remove)
  words <- .rp_remove_list(remove)
  attr(words, "checked") <- TRUE
  words
}

# The same list for the calls a verb makes to itself (one per period): they count
# without saying again what the first message said.
.bb_remove_quiet <- function(remove) {
  if (!is.null(remove)) attr(remove, "quiet") <- TRUE
  remove
}

# Which terms are among the values to leave out: a whole value, capitals and
# spacing overlooked, read by the rule its field is read by. Says how many.
.bb_removed <- function(term, remove, rule, what, caller, only_found = FALSE) {
  as_read <- \(value) .rp_key(switch(rule, tag = trimws(.bb_squash(value)),
                                     source = gsub(",", "", value, fixed = TRUE), value))
  hit <- match(as_read(term), as_read(remove))
  gone <- !is.na(hit)
  # A verb that counts several fields speaks only for those that hold one of the values (`only_found`).
  if (!is.null(caller) && !isTRUE(attr(remove, "quiet")) && !(only_found && !any(gone))) {
    found <- seq_along(remove) %in% hit
    message(sprintf("%s: remove: %d of %d values found in %s; %s entries left out%s", caller, sum(found), length(remove),
                    gsub("_", " ", what, fixed = TRUE), format(sum(gone), big.mark = ","),
                    if (any(!found)) sprintf("; not found: %s%s", paste(utils::head(remove[!found], 5L), collapse = " | "),
                                             if (sum(!found) > 5L) sprintf(" and %d more", sum(!found) - 5L) else "") else ""))
  }
  gone
}

# ---- result object -------------------------------------------------------------

# The name of the main table of each kind of result; a kind not listed is named by itself.
.bb_main_names <- c(growth_periods = "periods", top = "frequencies", threshold = "thresholds", dominance = "concentration", trend = "trends",
                    describe = "description", bradford = "sources", alphabetical = "order", teams = "joiners",
                    gender = "positions", reference_ages = "ages", reference_turnover = "turnover",
                    reference_cohorts = "cohorts", reference_trajectories = "trajectories",
                    reference_concentration = "concentration", reference_table = "references", reference_bursts = "bursts", disruption = "disruption", novelty = "novelty", reference_years_by_period = "periods", citation_percentiles = "papers", gender_homophily = "homophily", team_impact = "teams",
                    field_status = "status", keyword_status = "status", author_status = "status", mobility = "authors")

# A result is a list of data frames: the main table first, under the name of
# what it holds, then the further tables of the result. `result$name` and
# get_results() reach them; what the result is about travels as an attribute.
.bb_result <- function(table, kind, what, title, extra = list(), ranking = FALSE) {
  rownames(table) <- NULL
  # A ranking: the main table holds the `n` entries asked for, and is printed and drawn whole.
  if (ranking) extra$ranking <- TRUE
  # The `n` the verb was called with is kept, so that the tables are printed to as many rows as were asked for.
  verb <- sys.function(sys.parent())
  if (is.null(extra$asked) && is.function(verb) && "n" %in% names(formals(verb))) {
    asked <- get0("n", envir = parent.frame(), inherits = FALSE)
    if (is.numeric(asked) && length(asked) == 1L && !is.na(asked) && asked >= 1) extra$asked <- asked
  }
  main <- if (kind %in% names(.bb_main_names)) .bb_main_names[[kind]] else kind
  further <- Filter(Negate(is.null), extra$tables %||% list())
  if (main %in% names(further)) stop(sprintf("the result of kind '%s' has two tables named '%s'", kind, main), call. = FALSE)
  structure(c(stats::setNames(list(table), main), further),
            describe = c(list(kind = kind, what = what, title = title), extra[setdiff(names(extra), "tables")]),
            class = c("scientometrics_result", "list"))
}

# The main table of a result, and its further tables.
.bb_main <- function(x) unclass(x)[[1L]]
.bb_further <- function(x) {
  tables <- unclass(x)[-1L]
  attributes(tables) <- list(names = names(tables))
  tables
}
# The same result with its main table changed by `change`.
.bb_with_main <- function(x, change) {
  x[[1L]] <- change(.bb_main(x))
  x
}

.bb_label <- function(what, column) if (is.null(column)) gsub("_", " ", what, fixed = TRUE) else column

#' Print, summarise, draw and take the tables of a result
#'
#' @description
#' Every verb of the package returns a `scientometrics_result`: a list of
#' base data frames, each with one row per observation. The main table comes
#' first, under the name of what it holds (`"frequencies"`, `"trends"`,
#' `"concentration"` ...); further tables follow it (`"tests"` for
#' [keyword_trends()], `"summary"` for [keyword_distribution()]). These methods show the
#' result and return its tables. Use [get_results()] for the main table
#' and `get_results(x, type = "all")` for every table.
#'
#' `print()` writes the title of the result, then each table under its name.
#' A ranking of entries is shown whole: the `n` entries asked for when the
#' result was made are the entries the result holds, the entries printed and
#' the entries drawn, so `n = 100` prints 100 rows. Any other table (entries
#' by year, a yearly series, bins) is shown whole when it has at most 50 rows
#' (or `n`, when more were asked for); a longer one shows its first 20 rows
#' (or `n`) and a line that says how many more there are and the call that
#' shows them all. The same rule shows the result in a document, and a table
#' taken with [get_results()]. `print(x, n = )` shows another number of rows
#' of every table, `n = "all"` every row. A long name is cut to 60 characters
#' on the screen only. A table of measures (one with a `measure` column) is
#' shown whole. The
#' corpus of [keyword_descriptives()] is printed by section, and a [field_growth()] result in
#' words. `summary()` lists the tables, their sizes and their columns.
#' `as.data.frame()` returns the main table, or another table by its name;
#' `head()` and `tail()` return the first or last rows of the main table.
#' `plot()` draws the result with ggplot2; the arguments below choose the
#' figure.
#'
#' The result of a subject, such as [authors()] or [field()], is a
#' `scientometrics_bundle` of several results. `print()` lists its analyses,
#' and `plot()` draws the figure of each, or of the one named in `analysis`.
#' Several figures form a `scientometrics_figures`, which `print()` draws one
#' after the other.
#'
#' @param x,object A `scientometrics_result`; for `print()` and `plot()` also the
#'   result of a subject, and for `print()` a set of figures.
#' @param analysis For `plot()` of the result of a subject: name of the analysis
#'   to draw. Default `NULL`, all analyses with a figure.
#' @param n For `print()`: the rows shown of each table, a whole number of 1
#'   or more, or `Inf` or `"all"` for every row. Default `NULL`: every
#'   row of a ranking (the `n` entries asked for when the result was made are the
#'   entries printed) and of a table of at most 50 rows, and the first 20 rows
#'   of a longer one, with a line that says how many more there are (50 and 20
#'   are `n` when the result was made with a larger `n`). For `plot()`: draw only the first `n` entries
#'   of the result; default `NULL`, every entry the result holds. For `head()`
#'   and `tail()`: the rows of the main table, default 6.
#' @param table For `as.data.frame()`: the name of a table of the result, as
#'   `summary()` lists them, such as `"fit"` and `"zones"` for
#'   [source_bradford()], `"fit"` for [authorship_lotka()], `"fit"` and `"fitted"` for
#'   [field_growth()], or `"tests"` for [keyword_trends()]. Default `NULL`: the main table.
#' @param row.names,optional Unused; present for the generic.
#' @param span,drop For a figure by year: the years drawn. `span` is the
#'   first and the last, such as `c(NA, 2025)` (`NA` leaves an end open);
#'   `drop` is years left out, such as `2026`. The rows of those years are
#'   taken from the result as it was computed: nothing is counted again, so
#'   a share stays what it was among all the years. To count without the
#'   years, give `span` or `drop` to the analysis. Default `NULL`: every year.
#' @param ticks For a figure by year: the years between two labelled years
#'   of the axis, such as `10` (2000, 2010, 2020), `5` or `3`; the labels
#'   fall on the multiples of `ticks`. Default `NULL`: a few years, chosen to
#'   fit.
#' @param rolling For a figure of values year by year (the trends of
#'   [field()], [authorship()] and [vocabulary()], the papers of each year,
#'   the trends of the entries of a subject): the years of a rolling mean
#'   drawn over the series, an odd number such as `3` or `5`. The mean of
#'   each year is that of the `rolling` years centred on it; a year without
#'   that many measured years around it has none. The yearly values stay
#'   drawn, faint or as points, and the tables and the tests of the result
#'   are those of the single years. A figure without a yearly series refuses
#'   it. Default `NULL`: no rolling mean.
#' @param combined With `FALSE`, draw each panel separately, including one
#'   figure per indicator for [field_trends()], [vocabulary_trends()] and
#'   [authorship_trends()]. A single panel stays one figure. Subject bundles
#'   default to separate figures. For a single analysis the default is
#'   `TRUE`, which keeps the panels together. For `print()`, `FALSE` shows
#'   each analysis and its sections under separate headings. The default
#'   `TRUE` keeps the compact summary of a bundle.
#' @param label For `type = "marimekko"`, what is written in each tile:
#'   `"percent"` (default: the entry's share of the appearances shown, or of
#'   its column for two things), `"count"` (its papers) or `"none"`.
#' @param type For [field_patterns()], use `"phases"` for shaded local trends,
#'   `"states"` for annual directions,
#'   `"motifs"` for matching intervals or `"regimes"` for fitted periods.
#'   For `plot()` of a [keyword_trends()] result of entries by year,
#'   the figure. `"lines"` (default): a line per entry. `"highlight"`: a
#'   panel per entry, the entry drawn strongly over the others in grey, the
#'   points sized by citations per paper. `"panels"`: a panel per entry on
#'   its own scale, with the fitted straight line. `"bubble"`: a row per
#'   entry and a point per year, sized by the papers and coloured by their
#'   total citations. `"index"`: a row per
#'   entry and a circle per year, whose area and shade are the entry's share
#'   of that year's papers. `"distribution"`: a
#'   stacked bar per year, each entry's share among the entries of the
#'   result (past nine entries, the eight most frequent and the others
#'   together as "Other"). For a [keyword_descriptives()] or [country_collaboration()]
#'   result: `"bars"` (default), `"treemap"` (needs treemapify), `"map"` (a
#'   world map, for countries; needs maps) or, for a table by period
#'   (`every`), `"alluvial"` (the entries' shares flowing across the periods;
#'   needs ggalluvial; past nine entries, the eight that rank highest and the
#'   others together as "Other"); for a result computed with
#'   `gender = "compared"` ([author_positions()], [authorship_survival()],
#'   [authorship_turnover()], [authorship_joiners()], [author_hindex()]), `"gender"`
#'   draws women, men and the unassigned side by side; also `"marimekko"` (tiles whose
#'   areas are the shares of the entries) and `"waffle"` (a hundred squares);
#'   both draw every entry of the result, the eight most frequent each as a
#'   part of its own and the others together as "Other". For a trend, also `"citations"`: a line per entry
#'   with a white bubble on each year, sized by the citations of that year's
#'   papers. For a [keyword_cooccurrence()] result: `"matrix"` (default, bubbles),
#'   `"heatmap"`, `"stacked"` (a bar per entry cut by the eight most frequent groups),
#'   `"marimekko"` (a column per group, as wide as the group's papers, cut
#'   by the six most frequent entries), `"rose"` (a rose for each of the nine most frequent
#'   groups, a wedge for each of the nine most frequent entries, its area
#'   the entry's share of the group's papers) or
#'   `"contrast"` (each cell coloured by its residual: what the entry has
#'   more or less of in a group than the table as a whole gives; with two
#'   groups, a bar to each side). `NULL` for every other result.
#' @param measure For `type` `"lines"`, `"highlight"` and `"panels"`, what
#'   the y axis shows: `"papers"`, `"percent"` (of the year's papers) or
#'   `"rank"` (the place among the entries shown that year, 1 at the top).
#'   Default `"rank"` for `"highlight"`, `"papers"` otherwise. For a ranking
#'   drawn as bars or on a map: `"papers"` (default, the
#'   count) or `"percent"` (the share of the papers).
#'   For a [field_trends()] or [vocabulary_trends()] result: the indicators or
#'   sections to draw, by name (`measure = c("papers", "references")`; a section is one lowercase word);
#'   all of them by default.
#' @param case How names read in a figure. `"title"` (default): a name in
#'   capitals, as bibliographic data stores it, is shown capitalised
#'   ("Machine Learning"); acronyms, initials and words without a vowel stay
#'   in capitals ("NLP", "AI", "IEEE") and small words go to lower case.
#'   `"asis"`: as stored. The tables are never changed.
#' @param ... For `head()` and `tail()`, passed to [utils::head()] and
#'   [utils::tail()]. For `plot()` of the result of a subject, arguments of the
#'   figures, such as `measure`; a figure without the argument is drawn without
#'   it, with a message. Otherwise unused.
#'
#' @return `print()`: `x`, invisibly. `summary()`: a base data frame, one row
#'   per table of the result, with `result` (the kind of result, such as
#'   `"top"` or `"trend"`), `table` (what was counted, such as `"authors"`),
#'   `table` (the name of the table, as [get_results()] and
#'   `as.data.frame(table =)` take it), `rows` and `columns` (the names of its
#'   columns, separated by commas). `head()` and `tail()`: a base data frame,
#'   the first or last `n` rows of the main table. `as.data.frame()`: a base
#'   data frame, the main table or the table named by `table`. `plot()`: a
#'   `ggplot` object; with `combined = FALSE`, a list of them for a multipanel figure, one per panel.
#'   For the result of a subject, `plot()` gives the `ggplot` of `analysis`, or a
#'   `scientometrics_figures`, a list of figures named by analysis. A warning of
#'   class `scientometrics_no_figure` names an analysis whose data cannot be
#'   drawn, and the error `scientometrics_figure_failed` a figure that failed.
#'   `as.data.frame()` raises `scientometrics_bad_input` when `table` is not one
#'   non-empty string or names no table of the result. For the result of a
#'   subject of one analysis, `as.data.frame()` gives its main table, or the one
#'   named by `table`; of several, it raises `scientometrics_bad_input`: take
#'   each table with [get_results()].
#'
#' @seealso [get_results()] to select tables; [plot_save()] to
#'   write the figure to a file.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
#'   PY = c(2020, 2020, 2021, 2022),
#'   TC = c(10, 0, 5, 2)
#' )
#' top <- author_descriptives(papers)
#' top
#' print(top, n = 2)
#' summary(top)
#' head(top, n = 2)
#' as.data.frame(top)
#' # A result with a second table: the distribution and its summary statistics.
#' spread <- citation_distribution(papers)
#' summary(spread)
#' as.data.frame(spread, table = "summary")
#' plot(top)
#' # The result of a subject: every figure, or one.
#' described <- authors(papers, analysis = c("descriptives", "distribution"))
#' described
#' plot(described, analysis = "descriptives")
#' @name scientometrics_result
NULL

#' Take the tables of a result as data frames
#'
#' @description
#' `get_results()` returns the main table of a single result as a data frame.
#' For a subject or a set of results it returns a named list of main tables.
#' Use `type = "detailed"` for supplementary tables or `type = "all"` for
#' every stored table with all its columns.
#'
#' For [field_trends()], [authorship_trends()] and [vocabulary_trends()],
#' the main summary gives each indicator, its slope and confidence limits,
#' the p-value (`p_adjusted` when adjusted, otherwise `p_value`), `serial_p`
#' and the trend. Use `table = "status"` to retrieve all the statistics
#' for these indicators, or `columns` to choose your own.
#'
#' For a subject such as [field()], the main tables keep the analysis names.
#' Supplementary tables have the analysis name followed by an underscore
#' and the table name. For example, `growth` holds the growth estimates and
#' `growth_fitted` holds the observed and fitted counts by year. Only tables
#' already computed are available.
#'
#' For a network, the main tables are `nodes` and `edges`. Supplementary
#' tables describe the network properties and construction, and include
#' node measures when centralities were computed.
#'
#' @param x A result of the package: a `scientometrics_result`, a
#'   `scientometrics_tables`, the result of a subject such as [keywords()], the
#'   result of [data_descriptives()], a network built by [networks()] or a
#'   comparison of groups ([compare]), whose tables have the column `group`; or
#'   the list of tables `get_results()` itself returned, to take one of them
#'   by its name.
#' @param analysis The name of one table, as `summary(x)` lists the tables of
#'   a single result in its column `table`; for the result of a subject, such as [keywords()], the name of one
#'   of its analyses. By default, `type` determines which tables to return.
#' @param table A specific table to return with all its columns. For a
#'   subject, supply `analysis` as well. For a single result, the name
#'   can also be given as the second positional argument.
#' @param measure For a table of indicators ([field_trends()],
#'   [vocabulary_trends()], [authorship_trends()]): the indicators or sections whose
#'   rows are wanted, such as `"concentration"` or
#'   `c("papers", "references")`, as `plot(x, measure = )` reads them. Default
#'   `NULL`: every row. For growth use the names in `measure`. For
#'   pattern tables with named series, use the series names.
#'
#' @param type `"main"` (default) returns the main results. `"detailed"`
#'   returns a named list of supplementary tables, empty if there are none.
#'   `"all"` returns all stored tables, including the complete main table.
#' @param columns For one table, names of columns to return in the order
#'   requested. Overrides the default selection of trend statistics.
#' @param span First and last years to return from a table with `year`,
#'   `citing_year` or `cohort`. Applies to every series before selecting
#'   `columns`. `NA` leaves an end open. Estimates are unchanged.
#' @param combined With `TRUE` (default), return the selected tables unchanged.
#'   With `FALSE`, return a named list of tables, one per section where
#'   available. Section names replace the repeated `section` column. When
#'   several tables are selected, the table name precedes the section name.
#'   The order within each section and the numeric values are preserved.
#'
#' @return Each table is a base data frame that also has the class
#'   `scientometrics_table`, so that a Quarto or R Markdown document shows it
#'   as a table (numbers rounded, long text shortened, a wide table scrolling)
#'   and not as console text; in code it is a data frame like any other. It
#'   holds every row; printed, it is shown as the result itself is: whole up
#'   to 50 rows, a longer one to its first 20 rows (or the `n` asked for) with
#'   the call that shows them all, `print(x, n = "all")`. Selecting a table by
#'   name returns that data frame. For a single result, `type = "all"`
#'   returns a data frame if it holds one table and a named list otherwise.
#'   Comparisons include a column identifying the group.
#'   Raises `scientometrics_bad_input` when `x` is
#'   not a result of the package, when `table` is not one non-empty string,
#'   when `x` has no table of that name (the message lists the names there
#'   are), or when `measure` is given for a table without indicators or names
#'   no indicator or section.
#'
#' @seealso [as.data.frame()] for the main table of one result;
#'   [scientometrics_result] and [scientometrics_tables] for the methods of
#'   the results.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
#'   PY = c(2020, 2020, 2021, 2022),
#'   TC = c(10, 0, 5, 2)
#' )
#' # One table: the data frame itself.
#' top <- author_descriptives(papers)
#' get_results(top)
#' # Several tables: a named list, or one of them by name.
#' spread <- citation_distribution(papers)
#' tables <- get_results(spread, type = "all")
#' names(tables)
#' get_results(spread, analysis = "summary")
#' # All tables, main tables only, and supplementary tables only.
#' results <- field(papers, analysis = c("production", "growth"))
#' all_tables <- get_results(results, type = "all")
#' main_tables <- get_results(results)
#' details <- get_results(results, type = "detailed")
#' names(all_tables)
#' names(main_tables)
#' names(details)
#' get_results(results, analysis = "growth")
#' get_results(results, analysis = "growth", table = "fitted")
#' trends <- field_trends(computational_thinking, drop = 2026, burn_in = 5, adjust = "BH")
#' get_results(trends, measure = c("papers", "first_time_authors"))
#' get_results(trends, table = "status", measure = "papers")
#' @export
get_results <- function(x, analysis = NULL, measure = NULL, table = NULL, combined = TRUE,
                        type = c("main", "detailed", "all"), columns = NULL, span = NULL) {
  .bb_check_combined(combined)
  type <- .bb_arg(type)
  selected <- .bb_select_results(x, analysis, measure, table, type)
  if (!is.null(columns) || !is.null(span)) {
    if (!is.data.frame(selected)) .bad_input("select one table by name before using `columns` or `span`")
    if (!is.null(columns)) {
      if (!is.character(columns) || !length(columns) || anyNA(columns) || anyDuplicated(columns) ||
          !all(columns %in% names(selected))) {
        .bad_input(sprintf("`columns` must name distinct columns from %s", paste(names(selected), collapse = ", ")))
      }
    }
    if (!is.null(span)) {
      .rf_check_span(span)
      year <- intersect(c("year", "citing_year", "cohort"), names(selected))
      if (!length(year)) .bad_input("`span` needs a table with year, citing_year or cohort")
      selected <- selected[.bb_span_inside(selected[[year[1L]]], span), , drop = FALSE]
      rownames(selected) <- NULL
    }
  }
  # Keep the section and comparison keys until the rows have been grouped.
  if (!combined) selected <- .bb_separate_tables(selected)
  subject <- if (inherits(x, "scientometrics_comparison")) x[[1L]] else x
  named_table <- !is.null(table) || (!is.null(analysis) && !inherits(subject, "scientometrics_bundle"))
  if (!is.null(columns)) {
    project <- function(part) .bb_as_table(part[, intersect(columns, names(part)), drop = FALSE])
  } else if (type == "main" && !named_table) {
    project <- .ft_summary_table
  } else {
    return(selected)
  }
  if (is.data.frame(selected)) return(project(selected))
  selected[] <- lapply(selected, project)
  selected
}

# Select complete tables before stacking groups or choosing display columns.
.bb_select_results <- function(x, analysis, measure, table, type) {
  if (inherits(x, "scientometrics_comparison")) return(.cp_get(x, analysis, measure, table, type))
  if (type == "detailed") {
    if (!is.null(table) || !is.null(measure)) .bad_input("select a specific `table` or `measure` without `type = \"detailed\"`")
    if (!is.null(analysis)) {
      .bb_one_string(analysis, "analysis")
      if (!inherits(x, "scientometrics_bundle") || !analysis %in% names(x))
        .bad_input("with `type = \"detailed\"`, `analysis` must name an analysis of a subject")
      x <- x[[analysis]]
      analysis <- NULL
    }
    if (is.data.frame(x) && inherits(x, "scientometrics_table")) return(.bb_table_list(list(), character()))
  }
  if (type == "main" && inherits(x, "scientometrics_result") && is.null(analysis) && is.null(table))
    analysis <- names(x)[1L]
  selected <- .bb_selected_tables(x, analysis, measure, table)
  if (type == "all") return(selected)
  if (is.data.frame(selected)) {
    if (type == "detailed") return(.bb_table_list(list(), character()))
    return(selected)
  }
  primary <- attr(selected, "main")
  keep <- names(selected) %in% primary
  if (type == "detailed") keep <- !keep
  .bb_table_list(unclass(selected)[keep], primary)
}

# Remember which tables are primary when the list is reused, grouped or split.
# Names alone are ambiguous because analysis and table names can contain underscores.
.bb_table_list <- function(tables, primary) {
  primary <- names(tables)[names(tables) %in% primary] %||% character()
  structure(tables, main = primary, class = c("scientometrics_table_list", "list"))
}

.bb_selected_tables <- function(x, analysis, measure, table) {
  if (inherits(x, "scientometrics_bundle")) return(.bundle_get(x, analysis, measure, table))
  if (!is.null(table)) {
    if (!is.null(analysis)) .bad_input("`table` is for a result of several analyses; name the table of this result in `analysis`")
    analysis <- table
  }
  what <- analysis
  tables <- .bb_tables(x)
  if (is.null(what)) {
    if (!is.null(measure)) .bad_input("`measure` chooses rows of one table: name the table in `analysis`")
    # One result with one table is that table: a data frame, used as one. Several tables come as a named list.
    if (inherits(x, "scientometrics_result") && length(tables) == 1L) return(tables[[1L]])
    # A named list that is shown in brief: each table to the rows asked for, never every row of every table.
    primary <- if (inherits(x, "scientometrics_analysis")) names(.bb_flat_analysis(x))
    else if (inherits(x, "scientometrics_tables")) names(x)
    else if (inherits(x, "scientometrics_network")) c("nodes", "edges")
    else if (inherits(x, "scientometrics_table_list")) attr(x, "main")
    else names(tables)[1L]
    return(.bb_table_list(tables, primary))
  }
  .bb_one_string(what, "analysis")
  if (!what %in% names(tables)) {
    .bad_input(sprintf("there is no table \"%s\"; there are %s", what, paste(sprintf("\"%s\"", names(tables)), collapse = ", ")))
  }
  if (is.null(measure)) return(tables[[what]])
  .bb_measured_rows(tables[[what]], tables, measure)
}

.bb_check_combined <- function(combined) {
  if (!(isTRUE(combined) || isFALSE(combined))) .bad_input("`combined` must be TRUE or FALSE")
}

# Split only after selection, so filters and the group column of comparisons survive.
.bb_sections <- function(table) {
  # Growth mixes estimates with counts, CAGR and dispersion. The latter
  # have no confidence limits, even when the fit is complete.
  if (setequal(setdiff(names(table), "group"), c("measure", "value", "conf_low", "conf_high", "note")) &&
      nrow(table) && all(table$measure %in% names(.bb_growth_labels))) {
    parts <- .bb_growth_sections(table$measure)
    summary <- table[parts == "Summary", setdiff(names(table), c("conf_low", "conf_high")), drop = FALSE]
    return(Filter(\(part) nrow(part) > 0L,
                  list(Summary = summary, Estimates = table[parts == "Estimates", , drop = FALSE])))
  }
  section <- table[["section"]]
  if (is.null(section) || !length(section)) return(NULL)
  section <- as.character(section)
  section[is.na(section) | !nzchar(section)] <- "Unspecified"
  rows <- split(seq_along(section), factor(section, levels = unique(section)))
  lapply(rows, \(at) table[at, names(table) != "section", drop = FALSE])
}

.bb_separate_tables <- function(selected) {
  tables <- if (is.data.frame(selected)) list(table = selected) else unclass(selected)
  parts <- Map(\(table, name) {
    sections <- .bb_sections(table)
    if (is.null(sections)) return(stats::setNames(list(table), name))
    if (length(tables) > 1L) names(sections) <- paste(name, names(sections), sep = " / ")
    sections
  }, tables, names(tables))
  primary <- attr(selected, "main") %||% names(tables)
  main_parts <- parts[names(tables) %in% primary]
  .bb_table_list(do.call(c, unname(parts)) %||% list(), unlist(lapply(main_parts, names), use.names = FALSE))
}

# Every table of a result of the package, always as a named list, each as get_results() gives it. The main
# table of a ranking is marked as one, so that a document shows every row of it.
.bb_tables <- function(x) {
  tables <- if (inherits(x, "scientometrics_result")) {
    unclass(x)
  } else if (inherits(x, "scientometrics_analysis")) {
    .bb_every_table(.bb_flat_analysis(x))
  } else if (inherits(x, "scientometrics_tables")) {
    .bb_every_table(unclass(x))
  } else if (inherits(x, "scientometrics_network")) {
    # A network of networks(): its nodes, edges, measures, properties and construction.
    .an_tables(x)
  } else if (inherits(x, "scientometrics_table_list")) {
    # The tables get_results() already gave: one of them is taken by its name as from the result itself.
    unclass(x)
  } else if (is.data.frame(x)) {
    # The papers given where the result of an analysis of them was meant: say which to give.
    .bad_input(paste0("`x` is a data frame of ", format(nrow(x), big.mark = ","), " rows, not a result: get_results() reads ",
                      "what an analysis returns, such as `overview <- data_descriptives(papers)`, then ",
                      "`get_results(overview, table = \"describe\")`"))
  } else {
    .bad_input(sprintf("`x` must be a result of the package, not %s", class(x)[1L]))
  }
  attributes(tables) <- list(names = names(tables))
  tables <- lapply(tables, .bb_as_table)
  if (inherits(x, "scientometrics_result") && .bb_is_ranking(x)) attr(tables[[1L]], "ranking") <- TRUE
  # The `n` the verb was called with goes with each table, so that a document shows as many rows as were asked for.
  asked <- if (inherits(x, "scientometrics_result")) attr(x, "describe")$asked
  if (!is.null(asked)) tables <- lapply(tables, \(table) structure(table, asked = asked))
  tables
}

# How many rows of a table are shown: the one rule of the package, read by print() of a result, of a table of
# get_results() and of the list of them, and by the same three in a document (knit_print). `table` is a table as
# .bb_tables() gives it, which carries the `n` its verb was called with (`asked`) and whether it is a ranking.
#   - a table of measures is shown whole: each row is another measure;
#   - `n` given to print() is the rows shown, Inf or "all" for every row;
#   - a ranking is shown whole: its rows are the `n` entries asked for;
#   - any other table is shown whole up to max(50, asked) rows, and a longer one to its first max(20, asked).
.bb_rows_of <- function(table, n = NULL) {
  if ("measure" %in% names(table)) return(Inf)
  if (!is.null(n)) return(.bb_n(n))
  asked <- attr(table, "asked") %||% 20
  if (isTRUE(attr(table, "ranking")) || nrow(table) <= max(50, asked)) Inf else max(20, asked)
}

# The line under a table that is not shown whole: how many rows are left, and the calls that give them all.
# `name` is the name of the table in its result; a table on its own has none.
.bb_more_rows <- function(held, shown, name = NULL, show = "print(x, n = \"all\")") {
  sprintf("%s more rows; %s shows every row%s", format(held - shown, big.mark = ","), show,
          if (is.null(name)) "" else sprintf(", get_results(x, \"%s\") is the table", name))
}

# One table on the screen, to the rows of the one rule, with the line that says how many more there are. Every
# row that is to be shown is printed, whatever `options(max.print)` says. In the print of a result (`written`)
# a table of measures has each value at its own precision, and `notes_apart` writes its notes under it, one
# line each, in place of a column.
.bb_print_table <- function(table, n = NULL, name = NULL, written = FALSE, notes_apart = FALSE, ...) {
  rows <- .bb_rows_of(table, n)
  held <- nrow(table)
  shown <- .bb_head(table, rows)
  class(shown) <- "data.frame"
  notes <- NULL
  # A note wider than the console otherwise prints in a second block, far
  # below its measure. Keep it with the value and wrap it on the next line.
  if (.bb_is_growth_table(shown)) {
    display <- .bb_growth_display(shown)
    for (i in seq_len(nrow(display))) {
      group <- if ("group" %in% names(shown)) paste0(shown$group[i], " / ") else ""
      .bb_growth_row(display, i, group)
    }
    return(invisible(table))
  }
  if (written && "measure" %in% names(shown)) {
    if (notes_apart && "note" %in% names(shown)) {
      notes <- shown[!is.na(shown$note) & nzchar(shown$note), c("measure", "note")]
      shown$note <- NULL
    }
    shown <- .bb_shown(shown)
  }
  print(.bb_on_screen(shown), row.names = FALSE, max = (nrow(shown) + 1L) * max(1L, ncol(shown)), ...)
  if (!is.null(notes) && nrow(notes) > 0L) {
    cat(sprintf("  %-*s  %s", max(nchar(notes$measure)), notes$measure, notes$note), sep = "\n")
  }
  if (held > rows) cat("... ", .bb_more_rows(held, rows, name), "\n", sep = "")
  invisible(table)
}

# The `n` a result was asked with, kept on it: the rows of its tables that are shown (see .bb_rows_of()).
.bb_asked <- function(result, n) {
  if (inherits(result, "scientometrics_result")) attr(result, "describe")$asked <- n
  result
}

# What a result says beside its tables, in the console and in a document alike: the lines `above` its tables
# and the lines `below` them. A kind of result that has something to say is added here, once, and both show it.
.bb_notes <- function(x) {
  kind <- attr(x, "describe")$kind %||% ""
  if (kind %in% c("field_status", "keyword_status", "author_status") && "trend" %in% names(.bb_main(x))) {
    return(.ft_notes(x))
  }
  # The trends of entries: a trend called whose correction could not be worked out is said, as for a status.
  tables <- unclass(x)
  tests <- if ("tests" %in% names(tables)) tables$tests else NULL
  below <- character()
  if (is.data.frame(tests) && all(c("trend", "serial_p") %in% names(tests))) {
    called <- !is.na(tests$trend) & tests$trend %in% c("rising", "falling")
    if (any(called & is.na(tests$serial_p))) {
      below <- "The correction for serial dependence (Hamed and Rao) was not computed for these trends: a year in the span has no value. `span` over years that all have one gives it."
    }
  }
  list(above = character(), below = below)
}

#' @noRd
#' @export
print.scientometrics_table_list <- function(x, n = NULL, ..., combined = TRUE) {
  .bb_check_combined(combined)
  if (!is.null(n)) n <- .bb_n(n)
  tables <- unclass(if (combined) x else .bb_separate_tables(x))
  invisible(lapply(names(tables), \(name) {
    cat(sprintf("%s: %s rows\n", name, format(nrow(tables[[name]]), big.mark = ",")))
    .bb_print_table(tables[[name]], n, name, ...)
    cat("\n")
  }))
  invisible(x)
}

#' @noRd
#' @export
as.data.frame.scientometrics_table_list <- function(x, row.names = NULL, optional = FALSE, ..., table = NULL) {
  tables <- unclass(x)
  table <- table %||% names(tables)[1L]
  .bb_one_string(table, "table")
  if (!table %in% names(tables)) {
    .bad_input(sprintf("there is no table \"%s\"; there are %s", table, paste(dQuote(names(tables), FALSE), collapse = ", ")))
  }
  # The table as the result holds it: without the `n` its print reads.
  chosen <- tables[[table]]
  attr(chosen, "asked") <- NULL
  as.data.frame(chosen)
}

#' @noRd
#' @export
print.scientometrics_table <- function(x, n = NULL, ..., combined = TRUE) {
  .bb_check_combined(combined)
  if (!combined) {
    print(.bb_separate_tables(x), n = n, ...)
    return(invisible(x))
  }
  if (!is.null(n)) n <- .bb_n(n)
  .bb_print_table(x, n, ...)
  invisible(x)
}

# Whether the main table of a result is a ranking of the `n` entries asked for: it is then printed and drawn
# whole, since what was asked for is what is shown.
.bb_is_ranking <- function(x) isTRUE(attr(x, "describe")$ranking)

# The first `n` rows of a ranking; every row for Inf.
.bb_head <- function(table, n) if (is.finite(n)) utils::head(table, n) else table

# A table as get_results() gives it: a data frame that a document shows as a table (knit_print) and not as
# console text. It is still a data frame: it has no method but knit_print, so everything else treats it as
# one. The class comes first, so that a knit_print method for data frames (rmarkdown's `df_print`, or the
# knitr of another machine) does not take the table before ours.
.bb_as_table <- function(table) {
  if (is.data.frame(table) && !inherits(table, "scientometrics_table")) {
    class(table) <- c("scientometrics_table", class(table))
  }
  table
}

# The rows of a table of indicators that `measure` names, by indicator or by section, as plot(x, measure = )
# reads it. The sections are those of the table itself, or of the first table of the result that has them.
.bb_measured_rows <- function(table, tables, measure) {
  if (!"indicator" %in% names(table)) {
    key <- if ("measure" %in% names(table)) "measure" else if ("patterns" %in% names(tables) && "name" %in% names(table)) "name"
    if (is.null(key)) .bad_input("`measure` needs an indicator, a growth measure or a named pattern series")
    kept <- table[.ft_measured(measure, table[[key]], rep("", nrow(table))), , drop = FALSE]
    rownames(kept) <- NULL
    return(kept)
  }
  with_sections <- Filter(\(one) all(c("indicator", "section") %in% names(one)), tables)
  sections <- if ("section" %in% names(table)) {
    table$section
  } else if (length(with_sections) > 0L) {
    with_sections[[1L]]$section[match(table$indicator, with_sections[[1L]]$indicator)]
  } else {
    rep("", nrow(table))
  }
  kept <- table[.ft_measured(measure, table$indicator, sections), , drop = FALSE]
  rownames(kept) <- NULL
  kept
}

# The data frames of several results, in one list: the main table of each under
# the name of the result, each further table under `result_table`.
.bb_every_table <- function(results) {
  do.call(c, unname(Map(\(result, name) {
    tables <- unclass(result)
    stats::setNames(tables, c(name, if (length(tables) > 1L) paste(name, names(tables)[-1L], sep = "_")))
  }, results, names(results))))
}

#' @rdname scientometrics_result
#' @export
head.scientometrics_result <- function(x, n = 6L, ...) utils::head(.bb_main(x), n, ...)

#' @rdname scientometrics_result
#' @export
tail.scientometrics_result <- function(x, n = 6L, ...) utils::tail(.bb_main(x), n, ...)

#' @rdname scientometrics_result
#' @export
as.data.frame.scientometrics_result <- function(x, row.names = NULL, optional = FALSE, ..., table = NULL) {
  if (is.null(table)) return(.bb_main(x))
  .bb_get_table(x, table)
}

# One table of a result, by its name.
.bb_get_table <- function(x, table) {
  tables <- unclass(x)
  .bb_one_string(table, "table")
  if (!table %in% names(tables)) {
    .bad_input(sprintf("this result has no table \"%s\"; it has %s", table,
                       paste(sprintf("\"%s\"", names(tables)), collapse = ", ")))
  }
  tables[[table]]
}

# The summary of a corpus, a section at a time. A year is written as a year, a
# count as a whole number, anything else to two decimals; a share beside it.
# The values of the corpus summary as written: years plain, counts with thousands separated, others at two decimals.
.bb_corpus_values <- function(table) {
  whole <- !is.na(table$value) & abs(table$value - round(table$value)) < 1e-9
  year <- table$measure %in% c("First year", "Last year", "Median year", "Peak year")
  ifelse(is.na(table$value), "", ifelse(is.infinite(table$value), "none",
         ifelse(year, sprintf(ifelse(whole, "%.0f", "%.1f"), table$value),
                ifelse(whole, formatC(table$value, format = "f", digits = 0, big.mark = ","),
                       formatC(table$value, format = "f", digits = 2, big.mark = ",")))))
}

.bb_print_corpus <- function(x, table) {
  written <- .bb_corpus_values(table)
  share <- ifelse(is.na(table$percent), "", sprintf("%.1f%%", table$percent))
  periods <- if ("period" %in% names(table)) table$period else rep("", nrow(table))
  block <- paste(periods, table$section, sep = "\r")
  # One width for the whole table, so that the sections line up under each other.
  line <- sprintf("  %-*s  %*s  %s", max(nchar(table$measure)), table$measure, max(nchar(written)), written, share)
  invisible(lapply(unique(block), \(one) {
    cat("\n", trimws(sub("\r", " ", one, fixed = TRUE)), "\n", sep = "")
    cat(sub("[[:space:]]+$", "", line[block == one]), sep = "\n")
  }))
  x
}

# The same seven measures in the console, documents and manuscripts. A missing
# interval for an estimate is distinct from a measure that has no interval.
.bb_growth_sections <- function(measure) {
  ifelse(measure %in% c("growth_percent_per_year", "doubling_time_years", "average_growth_percent"),
         "Estimates", "Summary")
}

.bb_growth_labels <- c(years = "Years", papers = "Papers", growth_percent_per_year = "Growth per year (%)",
                       doubling_time_years = "Doubling time (years)", cagr_percent = "Compound annual growth (%)",
                       average_growth_percent = "Mean annual change (%)", dispersion = "Dispersion")

# Only the complete growth table or one of its two sections has this layout.
.bb_is_growth_table <- function(table) {
  columns <- setdiff(names(table), "group")
  measures <- names(.bb_growth_labels)
  summary <- .bb_growth_sections(measures) == "Summary"
  if (setequal(columns, c("measure", "value", "note"))) return(setequal(table$measure, measures[summary]))
  setequal(columns, c("measure", "value", "conf_low", "conf_high", "note")) &&
    (setequal(table$measure, measures) || setequal(table$measure, measures[!summary]))
}

.bb_growth_display <- function(table, level = NULL) {
  counts <- table$measure %in% c("years", "papers")
  number <- function(values) {
    text <- formatC(round(values, 2) + 0, format = "f", digits = 2, big.mark = ",")
    text[counts] <- formatC(values[counts], format = "f", digits = 0, big.mark = ",")
    text[table$measure == "doubling_time_years" & is.finite(values) & values > 1000] <- "over 1,000"
    text[is.infinite(values)] <- "unbounded"
    text[is.na(values)] <- "unavailable"
    trimws(text)
  }
  section <- .bb_growth_sections(table$measure)
  estimate <- section == "Estimates"
  if (!is.null(level)) section[estimate] <- sprintf("Estimates (%g%% CI)", 100 * level)
  value <- number(table$value)
  note <- table$note
  note[table$measure == "papers"] <- "Total over the study period"
  note[table$measure == "growth_percent_per_year"] <- "Quasi-Poisson regression fitted to all years"
  note[table$measure == "doubling_time_years"] <- "Based on the fitted growth rate"
  note[table$measure == "dispersion"] <- "A value above 1 indicates more variation than the Poisson model predicts."
  note <- sub("^first and last year only: ", "First and last years only, ", note)
  note <- sub("^mean of ([0-9]+) year-to-year changes: unstable when a year has few papers$",
              "Based on \\1 changes. Sensitive to years with few papers.", note)
  if (any(estimate)) {
    interval <- paste(number(table$conf_low), "to", number(table$conf_high))
    if (is.null(level)) interval <- paste("CI", interval)
    interval[is.na(table$conf_low) | is.na(table$conf_high)] <- "CI unavailable"
    value[estimate] <- paste0(value[estimate], " (", interval[estimate], ")")
    average <- table$measure == "average_growth_percent"
    note[average & is.na(table$conf_low)] <- "At least two year-to-year changes are needed for an interval"
    note[average & is.na(table$value)] <- "No eligible year-to-year changes"
  }
  data.frame(section = section, measure = unname(.bb_growth_labels[table$measure]), value = value, note = note)
}

# The growth of the production in words: each measure, its value and what it rests on. The data frame
# (as.data.frame(x)) keeps the measure names for code.
# The growth measures in words: one row each, `what`, `value` and `detail`.
.bb_growth_lines <- function(x, table) {
  value <- \(measure, column = "value") table[[column]][table$measure == measure][1L]
  level <- sprintf("%g%% CI", 100 * (attr(x, "describe")$conf_level %||% 0.95))
  # round() then + 0 so that a tiny negative value is written 0.0%, not -0.0%.
  percent <- \(v) if (is.na(v)) "-" else sprintf("%.1f%%", round(v, 1) + 0)
  # A doubling time beyond a thousand years is no doubling in any useful sense.
  years <- \(v) if (is.na(v)) "-" else if (is.infinite(v)) "never" else if (v > 1000) "over 1,000 years" else sprintf("%.1f years", v)
  interval <- \(measure, as) sprintf("%s %s to %s", level, as(value(measure, "conf_low")), as(value(measure, "conf_high")))
  lines <- data.frame(
    what = c("Papers", "Growth per year", "Doubling time", "Compound annual growth (CAGR)", "Mean of yearly changes",
             "Overdispersion"),
    value = c(format(value("papers"), big.mark = ","), percent(value("growth_percent_per_year")),
              years(value("doubling_time_years")), percent(value("cagr_percent")), percent(value("average_growth_percent")),
              sprintf("%.1f", value("dispersion"))),
    detail = c(sprintf("in %d years, %s", value("years"), value("years", "note")),
               sprintf("%s; fitted to every year: the rate to report", interval("growth_percent_per_year", percent)),
               interval("doubling_time_years", years),
               sub("^first and last year only", "from the first and last year only", value("cagr_percent", "note")),
               sprintf("%s; unstable when a year has few papers", interval("average_growth_percent", percent)),
               "1 is Poisson scatter; above 1 the intervals widen"),
    stringsAsFactors = FALSE)
  lines
}

.bb_growth_row <- function(lines, i, group = "") {
  cat(sprintf("  %s%-28s  %s\n", group, lines$measure[i], lines$value[i]))
  cat(strwrap(lines$note[i], indent = 4, exdent = 4), sep = "\n")
}

.bb_print_growth <- function(x, table, combined = TRUE) {
  if (combined) {
    lines <- .bb_growth_lines(x, table)
    cat(sprintf("  %-*s  %*s  %s", max(nchar(lines$what)), lines$what, max(nchar(lines$value)), lines$value, lines$detail),
        sep = "\n")
  } else {
    lines <- .bb_growth_display(table, attr(x, "describe")$conf_level)
    for (heading in unique(lines$section)) {
      cat("\n", heading, "\n", sep = "")
      for (i in which(lines$section == heading)) .bb_growth_row(lines, i)
    }
  }
  fitted <- x$fitted
  if (!is.null(fitted)) {
    cat("\nPapers per year, observed and fitted:\n")
    print(data.frame(year = fitted$year, papers = fitted$papers, fitted = round(fitted$fitted)), row.names = FALSE)
  }
  x
}

# A table as it is printed: a long name is cut to 60 characters so that a row stays
# on one line. The data frame itself keeps every name whole.
.bb_on_screen <- function(table) {
  written <- vapply(table, is.character, logical(1))
  table[written] <- lapply(table[written], .bb_short, 60L)
  table
}

#' @rdname scientometrics_result
#' @export
print.scientometrics_result <- function(x, n = NULL, ..., combined = TRUE) {
  .bb_check_combined(combined)
  if (!is.null(n)) n <- .bb_n(n)
  table <- as.data.frame(x)
  cat(attr(x, "describe")$title, "\n", sep = "")
  if (identical(attr(x, "describe")$kind, "describe") && "section" %in% names(table)) return(invisible(.bb_print_corpus(x, table)))
  if (identical(attr(x, "describe")$kind, "growth") && "measure" %in% names(table)) return(invisible(.bb_print_growth(x, table, combined)))
  if (attr(x, "describe")$kind %in% c("field_status", "keyword_status", "author_status") && "trend" %in% names(table)) return(invisible(.ft_print(x)))
  # Each table to the rows of the one rule of the package (.bb_rows_of()): a ranking whole, any other table
  # whole up to 50 rows, a longer one to its first 20 (or the `n` its verb was called with) and a line that
  # says how many more there are.
  tables <- .bb_tables(x)
  if (!combined) tables <- .bb_separate_tables(tables)
  invisible(lapply(seq_along(tables), \(at) {
    if (at > 1L || !combined) cat(sprintf("\n%s:\n", names(tables)[at]))
    .bb_print_table(tables[[at]], n, names(tables)[at], written = TRUE, notes_apart = at == 1L, digits = 4)
  }))
  # What the result says beside its tables, the same lines a document shows (.bb_notes()).
  below <- .bb_notes(x)$below
  if (length(below) > 0L) cat("\n", paste(strwrap(below, width = 100), collapse = "\n"), "\n", sep = "")
  kinds <- .figures_of(x)
  if (length(kinds) > 0L) cat(sprintf("\nFigures: plot(x), %s\n", paste0("plot_", kinds, "(x)", collapse = ", ")))
  invisible(x)
}

# Whether a measure or a column, by its name, holds a year or a seed: a number that names something, and is
# never written "2,026". The name has the word `year`, `seed` or `cohort` ("start_year", "First year", "seed");
# a rate or a count that only mentions a year ("papers_per_year", "Papers in the peak year") and a number of
# years ("active_years") are numbers like any other. One answer for each name.
.bb_never_separated <- function(name) {
  name <- tolower(as.character(name))
  named <- grepl("(^|[^[:alpha:]])(year|seed|cohort)($|[^[:alpha:]])", name)
  !is.na(name) & named & !grepl("(^|[^[:alpha:]])(per|in)[^[:alpha:]]", name)
}

# Whether a column holds years, by its name and, for a name that could hold anything ("first", "last",
# "start", "end", "first_used", "burst_start"), by its values too: every one a year (1500 to 2100).
.bb_year_column <- function(name, values) {
  if (.bb_never_separated(name)) return(TRUE)
  if (!is.numeric(values)) return(FALSE)
  named <- grepl("^(first|last|start|end|from|to)$|period|(^|_)(used|burst|cited)(_|$)", tolower(name))
  known <- values[is.finite(values)]
  named && length(known) > 0L && all(known >= 1500 & known <= 2100)
}

# The rows of a table of measures (or of the parameters of a fit) that hold a year or a seed.
.bb_year_rows <- function(table) {
  named <- intersect(c("measure", "parameter"), names(table))
  if (length(named) == 0L) return(rep(FALSE, nrow(table)))
  .bb_never_separated(table[[named[1L]]])
}

# Years, counts and ratios share a column: each is shown at its own precision, and a year or a seed without
# the separator of thousands (`plain`: the values that are one).
.bb_shown <- function(table) {
  shown <- \(v, plain) {
    if (!is.numeric(v)) return(ifelse(is.na(v), "", as.character(v)))
    whole <- is.finite(v) & abs(v - round(v)) < 1e-9
    ifelse(is.na(v), "", ifelse(is.infinite(v), ifelse(v > 0, "Inf", "-Inf"),
           ifelse(whole, ifelse(plain, formatC(v, format = "f", digits = 0, big.mark = ""),
                                formatC(v, format = "f", digits = 0, big.mark = ",")),
                  ifelse(abs(v) < 1, formatC(v, format = "fg", digits = 3),
                         # A median year can fall between two years: 2005.5.
                         ifelse(plain, sub("0$", "", formatC(v, format = "f", digits = 2, big.mark = "")),
                                formatC(v, format = "f", digits = 2, big.mark = ","))))))
  }
  measured <- setdiff(names(table), c("measure", "percent"))
  by_measure <- .bb_year_rows(table)
  table[measured] <- Map(\(column, name) shown(column, by_measure | .bb_year_column(name, column)), table[measured],
                         measured)
  if ("percent" %in% names(table)) table$percent <- ifelse(is.na(table$percent), "", sprintf("%.1f", table$percent))
  table
}

#' @rdname scientometrics_result
#' @export
summary.scientometrics_result <- function(object, ...) {
  about <- attr(object, "describe")
  tables <- unclass(object)
  data.frame(result = about$kind, what = about$what, table = names(tables), rows = vapply(tables, nrow, integer(1)),
             columns = vapply(tables, \(table) paste(names(table), collapse = ", "), character(1)),
             stringsAsFactors = FALSE, row.names = NULL)
}

# ---- frequencies ----------------------------------------------------------------

#' Count the sources, authors, institutions, countries or keywords of a corpus
#'
#' @description
#' `keyword_descriptives()` counts the entries of one field of a bibliography (its
#' sources, authors, institutions, countries, keywords or document types) and
#' returns them ranked, most frequent first, with each entry's share of the
#' papers and of all appearances. It answers "who and what dominate this
#' literature?": the leading journals, the most productive authors, the most
#' used keywords.
#'
#' The counts are those of `bibliometrix::biblioAnalysis()` (its `$Sources`, `$Authors`, `$AuthorsFrac`,
#' `$Affiliations`, `$Countries`, `$DE`, `$ID` and `$Documents`), read the
#' same way:
#'
#' * an entry is counted once per appearance (full counting);
#' * author and institution names are trimmed, commas are deleted from source
#'   titles, and in keywords and countries white space, full stops and commas
#'   become one space;
#' * keywords and countries are counted over papers with distinct `label`
#'   (`SR`), since bibliometrix drops repeated records there; data without
#'   that column is counted as it is;
#' * a paper with an empty `institutions` field (`AU_UN`) counts under the
#'   institution `"NA"`;
#' * spellings that differ only in capitals are one entry, shown in its most
#'   frequent spelling;
#' * entries with equal counts keep the order of `sort()`, alphabetical.
#'
#' For authors, `papers_fractional` also shares each paper equally among its
#' authors (fractional counting; Waltman & van Eck, 2015). For countries,
#' `counting` chooses between the corresponding author's country (one country
#' per paper) and a share of each paper among the countries of all its
#' authors. A paper counts 1 in all, divided in proportion to a weight for
#' each author's position on the byline: equal weights (`"fractional"`),
#' `1/i` for the author in place `i` (`"harmonic"`),
#' `N - i + 1` among `N` authors (`"arithmetic"`),
#' `2^(1 - i)` (`"geometric"`), or the weights of
#' `first_last_weight` and `position_weights`. These are the weights of
#' `crisstats::compute_fractional_counts()`. An author without a country
#' keeps a place on the byline but takes no share. An author in two
#' countries (`"Finland | Sweden"`, as the OpenAlex reader writes it)
#' divides the share equally between them, and counts once for each under
#' whole counting. A country left out with `remove` is left out after the
#' shares are made: the shares of the others do not grow.
#'
#' @param data A bibliography, one row per paper: a data frame with the tidy
#'   columns of [data_tidy()] (`authors`, `journal`, `keywords`, `year` ...) or
#'   a bibliometrix data frame (`AU`, `SO`, `DE`, `PY` ...). Several values of
#'   one paper share a cell, separated by `sep`.
#' @param n How many entries to return, most papers first: a whole number of 1
#'   or more, or `Inf` or `"all"` for every one. Default 20. The shares and the
#'   title are those of every entry; `n` only says how many rows the table holds.
#' @param column Another column to count in place of the field's own, read as
#'   bibliometrix's `tableTag()` reads a keyword field: split on `sep`, white
#'   space, full stops and commas made one space. Default `NULL`.
#' @param sep The separator between the values of one cell. Default `";"`.
#' @param span The years to describe: the first and the last, such as
#'   `c(1980, 2025)`, both included; `NA` leaves an end open, as in
#'   `c(2000, NA)`. Papers outside it, and papers without a year, are left
#'   out before anything is counted, so the result is that of the same call
#'   on those papers alone. Default `NULL`: every paper.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#' @param every Describe each period of this many years on its own: `10` for
#'   decades (`1980-1989`, `1990-1999` ...), `5`, or `1` for single years.
#'   Periods start at multiples of `every`, so they do not depend on the
#'   years the data holds. The result is the same table for each period,
#'   stacked under a first column `period`; papers without a year are left
#'   out. Default `NULL`: all years together.
#' @param remove Values left out of the count: the search terms of the study
#'   (`learning analytics` in a study of learning analytics) or words too
#'   general to say anything. A character vector, or a data frame or file
#'   whose first column holds them. Only a whole value is left out, never
#'   part of one; capitals and spacing are overlooked. The data is not
#'   changed, and a message counts what was left out and names the values not
#'   found. Default `NULL`: nothing.
#' @param by A second thing to count within: a field (`"countries"`,
#'   `"keywords"`, ...) or a column of the data by its name (`"year"` in tidy
#'   data, `"PY"` in bibliometrix data). `keyword_descriptives(data, "sources",
#'   by = "year")` gives the papers of each of the `n` most frequent sources
#'   in each year, as [keyword_cooccurrence()] returns them, and
#'   `plot(type = "marimekko")` draws them. A field given as `by` is cut to
#'   its `n` most frequent entries; a column is kept whole. It
#'   is not used with `every`. Default `NULL`: one thing.
#' @param counting How countries are counted, for [country_descriptives()].
#'   `"corresponding"` (default, as bibliometrix): a paper counts once, for its
#'   corresponding author's country. Every other value shares each paper among
#'   the entries of `country` (`AU_CO`, one per author, in byline order), so
#'   `papers` is a sum of shares: `"fractional"` equally (a paper by one author
#'   in Switzerland and two in Germany gives 1/3 and 2/3); `"harmonic"` by
#'   `1/position`; `"arithmetic"` by weights falling linearly with position;
#'   `"first_last"` with `first_last_weight` for the first and the last
#'   author and 1 for the others; `"geometric"` halving with each position;
#'   `"position_weighted"` by `position_weights`.
#' @param first_last_weight The weight of the first and of the last author
#'   under `counting = "first_last"`: one positive number. Default 2.
#' @param position_weights The weights of positions 1, 2, 3, ... under
#'   `counting = "position_weighted"`: positive numbers; the last weight
#'   serves every later position. Default `c(1, 0.8, 0.6, 0.4)`.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @return A `scientometrics_result`. Its table `get_results(x,
#'   "frequencies")` (also `as.data.frame(x)`) has one row per entry, most
#'   appearances first, at most `n` rows: `rank` (ties share the lowest rank),
#'   `name`, `papers` (appearances of the entry), `percent_papers` (`papers`
#'   over all papers in `data`, in percent), `percent_total` (`papers` over all
#'   appearances of the field, in percent) and `cumulative_percent` (the same,
#'   summed down the table, over every entry, not only the `n` shown). For
#'   authors, also `papers_fractional` (each paper shared equally among its
#'   authors). Under a `counting` other than `"corresponding"`, the columns
#'   are `rank`, `name`, `papers` (a sum of shares), `percent_papers` and
#'   `cumulative_percent`, both over the papers with a country. With
#'   `every`, a first column `period`. With `by`, the result of
#'   [keyword_cooccurrence()].
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows; the field's column (or `column`)
#'   is absent; `n` is not a whole number of 1 or more; `sep` is not one
#'   non-empty string; `span` is not two ordered years or holds no paper;
#'   `every` is not a whole number of 1 or more; `first_last_weight` or
#'   `position_weights` is not positive; a counting other than
#'   `"corresponding"` finds no `country` column.
#'
#' @references
#' Egghe, L., Rousseau, R., & Van Hooydonk, G. (2000). Methods for
#' accrediting publications to authors or countries: Consequences for
#' evaluation studies. *Journal of the American Society for Information
#' Science, 51*(2), 145-157.
#' \doi{10.1002/(SICI)1097-4571(2000)51:2<145::AID-ASI6>3.0.CO;2-9}
#'
#' Hagen, N. T. (2008). Harmonic allocation of authorship credit:
#' Source-level correction of bibliometric bias assures accurate publication
#' and citation analysis. *PLoS ONE, 3*(12), e4021.
#' \doi{10.1371/journal.pone.0004021}
#'
#' Van Hooydonk, G. (1997). Fractional counting of multiauthored
#' publications: Consequences for the impact of authors. *Journal of the
#' American Society for Information Science, 48*(10), 944-945.
#' \doi{10.1002/(SICI)1097-4571(199710)48:10<944::AID-ASI8>3.0.CO;2-1}
#'
#' Waltman, L., & van Eck, N. J. (2015). Field-normalized citation impact
#' indicators and the choice of an appropriate counting method. *Journal of
#' Informetrics, 9*(4), 872-894. \doi{10.1016/j.joi.2015.08.001}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
#'   DE = c("CHATBOT; LEARNING", "CHATBOT", NA, "LEARNING; TUTORING"),
#'   PY = c(2020, 2020, 2021, 2022),
#'   AU_CO = c("FINLAND;SPAIN", "FINLAND", "SPAIN;SPAIN;FINLAND", "FINLAND"),
#'   AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND")
#' )
#' author_descriptives(papers)
#' keyword_descriptives(papers, n = 2)
#' # Each paper shared equally among the countries of its authors.
#' country_descriptives(papers, counting = "fractional")
#' source_descriptives(papers, every = 2)
#' source_descriptives(papers, by = "PY")
#' keyword_descriptives(papers)
#' @seealso [keyword_descriptives()] for the papers, years and citations of each entry;
#'   [keyword_thresholds()], [keyword_concentration()], [keyword_distribution()] and [keyword_trends()] on the
#'   same counts; [country_collaboration()] for single- and multiple-country papers.
#' @noRd
.frequencies <- function(data, what = NULL, n = 20, column = NULL, sep = ";", span = NULL, every = NULL,
                       counting = c("corresponding", "fractional", "harmonic", "arithmetic", "first_last",
                                    "geometric", "position_weighted"),
                       first_last_weight = 2, position_weights = c(1, 0.8, 0.6, 0.4), remove = NULL, by = NULL) {
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "frequencies", if (missing(what)) NULL else what, match.call(), if (missing(n)) NULL else n))
  }
  what <- .bb_what(what, names(.bb_fields))
  if (!is.null(by)) {
    # Two things at once: the entries of `what` within each value of `by`.
    .bb_one_string(by, "by")
    if (is.null(what)) .bad_input("`by` needs a `what`: .frequencies(data, \"sources\", by = \"year\")")
    if (!is.null(every)) .bad_input("`every` is not used with `by`; `by = \"year\"` counts each year")
    own <- by %in% names(.bb_fields)
    # A field (countries, keywords) is cut to its `n` most frequent entries; any other
    # column (year, type) is kept whole, since its values are few and all of them matter.
    return(.cooccurrence(data, what = what, by = if (own) by else "document_types", n = n, column = column,
                        by_column = if (own) NULL else by, sep = sep, span = span, remove = remove,
                        by_n = if (own) n else Inf))
  }
  counting <- .bb_arg(counting)
  remove <- .bb_remove_list(remove)
  positive <- \(v) is.numeric(v) && length(v) >= 1L && all(is.finite(v)) && all(v > 0)
  if (!(positive(first_last_weight) && length(first_last_weight) == 1L)) {
    .bad_input("`first_last_weight` must be one positive number")
  }
  if (!positive(position_weights)) .bad_input("`position_weights` must be positive numbers")
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (is.null(what)) {
    if (!is.null(column)) .bad_input("`column` needs a `what`")
    return(.bb_every_field(data, sep, remove, "frequencies", \(field, quiet) {
      # Countries are counted by the method asked for; the other fields have one way of counting here.
      .frequencies(data, what = field, n = n, sep = sep, every = every, remove = quiet,
                  counting = if (field == "countries" && "AU_CO" %in% names(data)) counting else "corresponding",
                  first_last_weight = first_last_weight, position_weights = position_weights)
    }))
  }
  if (!is.null(every)) {
    if (!is.null(remove)) .bb_table(data, what, column, sep, remove, "frequencies")
    return(.bb_every(data, every, \(piece) .frequencies(piece, what = what, n = n, column = column, sep = sep,
                                                      counting = counting, first_last_weight = first_last_weight,
                                                      position_weights = position_weights,
                                                      remove = .bb_remove_quiet(remove))))
  }
  n <- .bb_n(n)
  .bb_one_string(sep, "sep")
  if (what == "countries" && counting != "corresponding" && is.null(column)) {
    return(.bb_fractional_countries(data, n, sep, counting, first_last_weight, position_weights, remove))
  }
  .bb_build_top(.bb_table(data, what, column, sep, remove, "frequencies"), nrow(data), what, column, n)
}

.bb_build_top <- function(counted, n_papers, what, column, n) {
  total <- sum(counted$papers)
  selected <- seq_len(min(n, length(counted$name)))
  papers <- counted$papers[selected]
  shown <- data.frame(rank = rank(-papers, ties.method = "min"), name = counted$name[selected],
                      papers = papers, percent_papers = 100 * papers / n_papers,
                      percent_total = 100 * papers / total, cumulative_percent = 100 * cumsum(papers) / total,
                      stringsAsFactors = FALSE)
  if (what == "authors" && is.null(column)) {
    kept <- which(counted$code <= length(selected))
    shown$papers_fractional <- .bb_sum_by(counted$share[kept], counted$code[kept], length(selected))
  }
  .bb_result(shown, "top", what,
             sprintf("Top %s: %s of %s, %s appearances in %s papers", .bb_label(what, column),
                     format(nrow(shown), big.mark = ","), format(length(counted$name), big.mark = ","),
                     format(total, big.mark = ","), format(n_papers, big.mark = ",")), ranking = TRUE)
}

# ---- thresholds ----------------------------------------------------------

#' Count the entries with at least a given number of papers
#'
#' @description
#' `keyword_thresholds()` gives the number of keywords with at least
#' \eqn{k} papers, for each threshold \eqn{k}, and the percentage of all keyword
#' appearances they account for. The companion functions apply the same counts
#' to authors, sources, countries, institutions and document types. The table
#' supports the choice of a minimum frequency, for example for a keyword map.
#'
#' Entries are counted as in [keyword_descriptives()], by appearances: an entry
#' named twice on one paper has two appearances.
#'
#' @inheritParams keyword_descriptives
#' @param min_papers Thresholds \eqn{k}; positive integers. Default
#'   `c(1, 2, 5, 10, 20, 50, 100)`.
#'
#' @return A `scientometrics_result` with one table.
#'
#'   `get_results(x, "thresholds")`, one row per threshold, in ascending order:
#'   * `period`: the period, with `every`;
#'   * `min_papers`: the threshold;
#'   * `entries`, `percent_entries`: number of entries with at least that many
#'     appearances, and percentage of all entries;
#'   * `papers`, `percent_total`: number of appearances of these entries, and
#'     percentage of all appearances.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the functions return the
#' stored table without computation. Arguments that change the analysis, such as
#' `span` or `remove`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column for the field;
#'   no paper in `span`.
#' * Message: number of entries excluded by `remove`, and the values not found.
#'
#' @examples
#' papers <- data.frame(
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A", "CHO M", "KIM J", "PARK S")
#' )
#' source_thresholds(papers, min_papers = c(1, 2, 3))
#' author_thresholds(papers, min_papers = c(1, 2, 3))
#' @seealso [keyword_descriptives()] for the entries; [keyword_concentration()]
#'   and [keyword_distribution()] for the inequality and the distribution of the
#'   counts.
#' @name keyword_thresholds
#' @usage NULL
.thresholds <- function(data, what = NULL,
                             min_papers = c(1, 2, 5, 10, 20, 50, 100), column = NULL, sep = ";", span = NULL,
                             every = NULL, remove = NULL) {
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "thresholds", if (missing(what)) NULL else what, match.call()))
  }
  what <- .bb_what(what, names(.bb_fields))
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (is.null(what)) {
    if (!is.null(column)) .bad_input("`column` needs a `what`")
    return(.bb_every_field(data, sep, remove, "thresholds", \(field, quiet) {
      .thresholds(data, what = field, min_papers = min_papers, sep = sep, every = every, remove = quiet)
    }))
  }
  if (!is.null(every)) {
    if (!is.null(remove)) .bb_table(data, what, column, sep, remove, "thresholds")
    return(.bb_every(data, every, \(piece) .thresholds(piece, what = what, min_papers = min_papers, column = column,
                                                            sep = sep, remove = .bb_remove_quiet(remove))))
  }
  .bb_one_string(sep, "sep")
  .bb_check_thresholds(min_papers)
  .bb_build_threshold(.bb_table(data, what, column, sep, remove, "thresholds"), what, column, min_papers)
}

.bb_build_threshold <- function(counted, what, column, min_papers) {
  thresholds <- sort(unique(min_papers))
  ascending <- as.numeric(rev(counted$papers))
  below <- findInterval(thresholds - 0.5, ascending)
  held <- sum(ascending) - c(0, cumsum(ascending))[below + 1L]
  table <- data.frame(min_papers = thresholds,
                      entries = length(ascending) - below,
                      percent_entries = .bb_percent_of(length(ascending) - below, length(ascending)),
                      papers = held,
                      percent_total = .bb_percent_of(held, sum(ascending)))
  .bb_result(table, "threshold", what,
             sprintf("%s with at least n papers: %s entries, %s appearances", .bb_sentence(.bb_label(what, column)),
                     format(length(ascending), big.mark = ","), format(sum(ascending), big.mark = ",")))
}

# A percentage of a whole that may be nothing: NA when the whole is 0 (no entry, no paper), never NaN.
.bb_percent_of <- function(part, whole) if (whole > 0) 100 * part / whole else rep(NA_real_, length(part))

.bb_sentence <- function(text) paste0(toupper(substr(text, 1L, 1L)), substr(text, 2L, nchar(text)))

# ---- concentration ----------------------------------------------------------

#' Measure the concentration of papers among the entries of a field
#'
#' @description
#' Concentration is the inequality of the distribution of papers over the
#' entries of a field. `keyword_concentration()` estimates the Gini coefficient,
#' the Herfindahl-Hirschman index (HHI), the effective number of keywords and the
#' share of the most frequent keywords. The companion functions apply the same
#' measures to authors, sources, countries, institutions and document types.
#'
#' @section Estimator:
#' Let \eqn{x_i}{x_i} be the number of appearances of entry \eqn{i}, in ascending
#' order, \eqn{n} the number of entries and \eqn{T} the total number of
#' appearances. Entries are counted as in [keyword_descriptives()].
#' * `gini`, the Gini coefficient, twice the area between the Lorenz
#'   curve and the line of equal shares:
#'   \deqn{G = \frac{\sum_{i=1}^{n} (2i - n - 1) x_i}{n T}.}{G = sum((2i - n - 1) x_i) / (n T).}
#' * `hhi`, the Herfindahl-Hirschman index:
#'   \deqn{H = \sum_{i=1}^{n} (x_i / T)^2.}{H = sum((x_i / T)^2).}
#' * `effective_entries`, the number of entries of equal size with the same
#'   concentration: \eqn{1 / H}.
#' * `top_<p>_percent_share`, for each proportion \eqn{p} in `share`: the
#'   percentage of appearances of the \eqn{\lceil p n \rceil}{ceiling(p n)} most
#'   frequent entries.
#' * `entries_for_half`, the smallest number of entries with half of the
#'   appearances, and `percent_entries_for_half`, the same as a percentage of all
#'   entries.
#'
#' @section Inference:
#' Confidence intervals of `hhi` and `effective_entries` are obtained from `boot`
#' bootstrap samples of papers. They refer to the literature from which the
#' papers are a sample; the values of the corpus itself have no sampling error.
#'
#' The HHI of a sample exceeds the HHI of the sampled literature. Each bootstrap
#' sample is therefore measured with Simpson's unbiased estimate, the
#' probability that two appearances on different papers are of the same entry,
#' \deqn{D = \frac{P}{P - 1} \, \frac{\sum_i x_i^2 - \sum_p \sum_i c_{pi}^2}{T^2},}{D =
#' P / (P - 1) (sum_i x_i^2 - sum_p sum_i c_pi^2) / T^2,}
#' where \eqn{P} is the number of papers and \eqn{c_{pi}}{c_pi} the number of
#' appearances of entry \eqn{i} on paper \eqn{p}. Repeated draws of one paper
#' count as different papers. With one entry per paper,
#' \eqn{D = \sum_i x_i (x_i - 1) / (T (T - 1))}{D = sum(x_i (x_i - 1)) / (T (T -
#' 1))}. The limits are the percentiles of the bootstrap values, shifted by \eqn{D - H} and truncated to the range 0 to 1.
#' The limits of `effective_entries` are the reciprocals of the limits of `hhi`.
#'
#' In simulations with 10 to 760 papers, equal shares (10, 50 or 200 sources) or
#' Zipf shares (500 sources), and 1,000 samples per setting, the 95% interval
#' included the population value in 93.5% to 100% of the samples.
#'
#' The other measures have no interval, because entries with few papers are
#' absent from bootstrap samples.
#'
#' @section Interpretation:
#' The Gini coefficient is 0 when all entries have the same number of
#' appearances, and approaches \eqn{(n - 1) / n} when one entry has nearly all.
#' The HHI ranges from \eqn{1 / n} (equal shares) to 1 (a single entry). An
#' effective number of 5 is the concentration of five entries of equal size.
#'
#' In small samples the interval of `hhi` can lie below `value`, because it refers
#' to \eqn{D}.
#'
#' @inheritParams keyword_descriptives
#' @param share Proportions \eqn{p} of the most frequent entries, above 0 and at
#'   most 1. Default `c(0.01, 0.05, 0.10)`.
#' @param boot Number of bootstrap samples of papers; a non-negative integer.
#'   Default 0, no intervals.
#' @param conf_level Confidence level of the intervals, between 0 and 1. Default
#'   0.95.
#' @param cores Number of parallel processes; a positive integer. Default 1. The
#'   results do not depend on `cores`. On Windows, one process is used.
#' @param seed Seed of the bootstrap samples; a non-negative integer, or `NULL`
#'   for a seed drawn from the random state of the session. Default `NULL`. With
#'   a seed, the random state of the session is unchanged.
#'
#' @return A `scientometrics_result` with one table. `plot()` draws the Lorenz
#'   curve.
#'
#'   `get_results(x, "concentration")`, one row per measure:
#'   * `period`: the period, with `every`;
#'   * `measure`: `entries` (\eqn{n}), `papers` (\eqn{T}) and the measures
#'     under Estimator;
#'   * `value`: the value; `NA` for a field without entries, except the two
#'     counts;
#'   * `conf_low`, `conf_high`: confidence limits, with `boot`; `NA` for measures
#'     without an interval and when fewer than two papers have an entry. The
#'     upper limit of `effective_entries` is `Inf` when the lower limit of `hhi`
#'     is 0;
#'   * `note`: \eqn{D}, or the reason for a missing interval, with `boot`.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the functions return the
#' stored table without computation. Arguments that change the analysis, such as
#' `span` or `remove`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column for the field;
#'   no paper in `span`.
#' * Error `scientometrics_boot_failed` or `scientometrics_parallel_failed`:
#'   failure of a parallel process.
#' * Warning `scientometrics_boot_undefined`: bootstrap samples without an entry,
#'   excluded from the intervals.
#' * Warning `scientometrics_serial`: `cores` above 1 on Windows.
#' * Message: number of entries excluded by `remove`, and the values not found;
#'   fewer processes than `cores`, for lack of memory.
#'
#' @examples
#' papers <- data.frame(
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B")
#' )
#' source_concentration(papers)
#' @seealso [keyword_descriptives()] for the counts; [keyword_thresholds()] and
#'   [keyword_distribution()] for the distribution of the counts.
#' @name keyword_concentration
#' @usage NULL
.concentration <- function(data, what = NULL,
                             share = c(0.01, 0.05, 0.10), boot = 0, conf_level = 0.95, cores = 1, seed = NULL,
                             column = NULL, sep = ";", span = NULL, every = NULL, remove = NULL, verbose = FALSE) {
  progress <- .bb_progress(.bb_verb_of(what, "concentration"), verbose)
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "concentration", if (missing(what)) NULL else what, match.call()))
  }
  what <- .bb_what(what, names(.bb_fields))
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (is.null(what)) {
    if (!is.null(column)) .bad_input("`column` needs a `what`")
    return(.bb_every_field(data, sep, remove, "concentration", \(field, quiet) {
      .concentration(data, what = field, share = share, boot = boot, conf_level = conf_level, cores = cores, seed = seed,
                    sep = sep, every = every, remove = quiet)
    }))
  }
  if (!is.null(every)) {
    if (!is.null(remove)) .bb_table(data, what, column, sep, remove, "concentration")
    return(.bb_every(data, every, \(piece) .concentration(piece, what = what, share = share, boot = boot, conf_level = conf_level,
                                                            cores = cores, seed = seed, column = column, sep = sep,
                                                            remove = .bb_remove_quiet(remove))))
  }
  .bb_one_string(sep, "sep")
  .bb_check_share(share)
  .bb_whole(boot, "boot", least = 0)
  .bb_whole(cores, "cores")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  if (!is.null(seed)) .bb_whole(seed, "seed", least = 0)
  .bb_build_dominance(.bb_table(data, what, column, sep, remove, "concentration"), nrow(data), what, column, share, boot,
                      conf_level, cores, seed, progress) |>
    .bb_done(progress)
}

.bb_build_dominance <- function(counted, n_papers, what, column, top, boot = 0, conf_level = 0.95, cores = 1,
                                seed = NULL, progress = NULL) {
  top <- sort(unique(top))
  value <- .bb_concentration(counted$papers, top)
  # The interval columns are there only when intervals were computed: without `boot` the table is measure and value.
  table <- data.frame(measure = names(value), value = unname(value), stringsAsFactors = FALSE)
  if (boot > 0) {
    table$conf_low <- NA_real_
    table$conf_high <- NA_real_
    table$note <- NA_character_
    # The papers resampled are the papers counted: a repeated record is not a second paper.
    population <- length(counted$frame)
    at <- match(counted$row, counted$frame)
    # A draw of papers repeats papers, and two copies of one paper look like two papers of one entry: the
    # measures of a draw are more concentrated than those of the corpus, whatever the corpus. So the draws are
    # not measured with the HHI itself but with its estimate from pairs of different papers (Simpson, 1949),
    # which a repeated paper does not move, and the limits are those of that estimate.
    pair <- (as.numeric(at) - 1) * length(counted$papers) + counted$code
    once <- !duplicated(pair)
    cell <- list(at = at[once], code = counted$code[once])
    times <- tabulate(match(pair, pair[once]), nbins = sum(once))
    within_paper <- .bb_sum_by(times^2, cell$at, population)
    between_papers <- \(weight) {
      per_entry <- .bb_sum_by(weight[at], counted$code, length(counted$papers))
      if (sum(per_entry) == 0) return(NA_real_)
      population / (population - 1) * (sum(per_entry^2) - sum(weight * within_paper)) / sum(per_entry)^2
    }
    with_entry <- length(unique(at))
    in_half <- table$measure == "entries_for_half"
    table$note[in_half] <- "no interval: a sample misses the entries with few papers, and no bootstrap interval covers the number"
    in_hhi <- table$measure == "hhi"
    in_effective <- table$measure == "effective_entries"
    if (with_entry < 2L) {
      table$note[in_hhi | in_effective] <- "no interval: fewer than two papers name an entry"
    } else {
      draws <- unlist(.bb_boot(boot, \() between_papers(tabulate(sample.int(population, population, replace = TRUE),
                                                                 nbins = population)), cores, seed,
                               # A draw holds a weight for each paper and one for each appearance of an entry.
                               each = 8 * (2 * population + 2 * length(at)), caller = "concentration",
                               progress = progress))
      # A draw of papers that name no entry has no concentration to measure.
      defined <- !is.na(draws)
      if (!all(defined)) {
        warning(warningCondition(sprintf("%d of %d bootstrap draws held no entry and are left out of the intervals",
                                         sum(!defined), boot), class = "scientometrics_boot_undefined", call = NULL))
      }
      if (any(defined)) {
        tail <- (1 - conf_level) / 2
        estimate <- between_papers(rep(1, population))
        # In the draws the corpus is the population, and its HHI is the value they scatter about.
        scatter <- stats::quantile(draws[defined], c(tail, 1 - tail), names = FALSE) - value[["hhi"]]
        limits <- pmin(1, pmax(0, estimate + scatter))
        table$conf_low[in_hhi] <- limits[1L]
        table$conf_high[in_hhi] <- limits[2L]
        table$note[in_hhi] <- sprintf("interval for the literature the papers are a sample of; %s without the bias of a sample",
                                      formatC(estimate, format = "fg", digits = 3))
        table$conf_low[in_effective] <- 1 / limits[2L]
        table$conf_high[in_effective] <- if (limits[1L] > 0) 1 / limits[1L] else Inf
        table$note[in_effective] <- if (limits[1L] > 0) "1 / the limits of hhi" else
          "1 / the limits of hhi; no upper limit: the papers are too few to give one"
      }
    }
  }
  .bb_result(table, "dominance", what,
             sprintf("Concentration of %s: %s entries, %s appearances%s", .bb_label(what, column),
                     format(length(counted$papers), big.mark = ","), format(sum(counted$papers), big.mark = ","),
                     if (boot > 0) sprintf("; %g%% intervals from %d draws", 100 * conf_level, boot) else ""),
             extra = list(curve = .bb_lorenz(counted$papers)))
}

# The concentration measures of a vector of counts.
.bb_concentration <- function(papers, top) {
  # As doubles: entries * papers passes the integer range on a large corpus.
  descending <- as.numeric(sort(papers, decreasing = TRUE))
  entries <- length(descending)
  measures <- c("entries", "papers", "gini", "hhi", "effective_entries",
                # Each share written alone, to 15 significant digits, in fixed notation with a "." whatever
                # options(digits, scipen, OutDec) are: 0.07 is "7", not "7.000000000000001" or "7e+00", and two
                # shares that differ in the 11th digit get two names.
                sprintf("top_%s_percent_share",
                        trimws(formatC(100 * top, digits = 15L, format = "fg", decimal.mark = ".", big.mark = ""))),
                "entries_for_half", "percent_entries_for_half")
  # Without an entry there is nothing to be concentrated: only the two counts are defined.
  if (entries == 0L) {
    return(stats::setNames(c(0, 0, rep(NA_real_, length(measures) - 2L)), measures))
  }
  total <- sum(descending)
  share <- descending / total
  position <- seq_len(entries)
  # Gini from the ordered counts: sum((2i - n - 1) x_i) / (n sum(x)), x ascending.
  gini <- sum((entries + 1 - 2 * position) * descending) / (entries * total)
  hhi <- sum(share^2)
  held <- cumsum(descending)
  # The ceiling of top x entries, with a product that is a whole number up to the rounding of one multiplication
  # taken as that number: 0.07 x 100 is 7.000000000000001 in floating point (one unit in the last place above 7),
  # and is 7 works, not 8. Only a few units in the last place are forgiven: 0.07000000001 x 100 is a larger
  # share and takes 8 works.
  wanted <- top * entries
  snapped <- abs(wanted - round(wanted)) <= 8 * .Machine$double.eps * pmax(1, abs(wanted))
  top_count <- pmax(1, ifelse(snapped, round(wanted), ceiling(wanted)))
  for_half <- which(held >= total / 2)[1L]
  values <- c(entries, total, gini, hhi, 1 / hhi, 100 * held[top_count] / total, for_half, 100 * for_half / entries)
  stats::setNames(values, measures)
}

# The Lorenz curve of the counts, at 200 points at most.
.bb_lorenz <- function(papers) {
  ascending <- as.numeric(sort(papers))
  at <- unique(round(seq(1, length(ascending), length.out = min(length(ascending), 200L))))
  data.frame(entries_share = c(0, 100 * at / length(ascending)),
             papers_share = c(0, 100 * cumsum(ascending)[at] / sum(ascending)))
}

# `one()` run `reps` times, each on its own L'Ecuyer stream, so the draws are
# the same on one process or several. The caller's generator is put back.
# How many processes may work side by side: as many as `cores`, and no more than the free memory holds when each
# needs `each` bytes of its own (what a process writes is its own; what it only reads it shares with the others).
# Fewer than asked for is said, once, with the reason. Without `each`, or where the free memory cannot be told,
# `cores` stands.
.bb_cores_held <- function(cores, each = NULL, caller = NULL, free = .rd_memory_free()) {
  if (cores <= 1 || is.null(each) || is.na(free) || !is.finite(each) || each <= 0) return(cores)
  fit <- max(1, min(cores, floor(free / each)))
  if (fit < cores) {
    message(sprintf("%s%s of the %s processes asked for are used: each may need %s, and %s of memory are free",
                    if (is.null(caller)) "" else paste0(caller, ": "), format(fit), format(cores),
                    .rd_bytes_said(each), .rd_bytes_said(free)))
  }
  fit
}

# With `progress` (.bb_progress()) the draws are counted as they end, on one process; on several the stage alone
# is said.
.bb_boot <- function(reps, one, cores, seed, each = NULL, caller = NULL, progress = NULL) {
  if (is.null(seed)) seed <- sample.int(.Machine$integer.max, 1L)
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  old_seed <- if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE)
  old_kind <- RNGkind()
  on.exit({
    do.call(RNGkind, as.list(old_kind))
    if (had_seed) assign(".Random.seed", old_seed, envir = globalenv()) else rm(".Random.seed", envir = globalenv())
  }, add = TRUE, after = FALSE)
  set.seed(seed, kind = "L'Ecuyer-CMRG")
  first <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
  # One draw has the first stream alone: Reduce() over nothing hands back the stream itself, not a list of one.
  streams <- if (reps == 1L) list(first) else {
    Reduce(\(stream, i) parallel::nextRNGStream(stream), seq_len(reps - 1L), first, accumulate = TRUE)
  }
  run <- \(stream) {
    assign(".Random.seed", stream, envir = globalenv())
    one()
  }
  if (cores > 1 && identical(.Platform$OS.type, "windows")) {
    warning(warningCondition("`cores` above 1 is not available on Windows; the draws run on one process",
                             class = "scientometrics_serial", call = NULL))
    cores <- 1
  }
  cores <- .bb_cores_held(cores, each, caller)
  if (cores == 1) {
    return(if (is.null(progress)) lapply(streams, run) else .bb_each(streams, run, progress, "draws", "the bootstrap draws"))
  }
  if (!is.null(progress)) progress$stage("the bootstrap draws")
  draws <- parallel::mclapply(streams, run, mc.cores = cores, mc.set.seed = FALSE)
  .bb_delivered(draws)
  failed <- vapply(draws, inherits, logical(1), what = "try-error")
  if (any(failed)) {
    stop(errorCondition(sprintf("%d of %d bootstrap draws failed: %s", sum(failed), reps,
                                conditionMessage(attr(draws[[which(failed)[1L]]], "condition"))),
                        class = "scientometrics_boot_failed", call = NULL))
  }
  draws
}

# ---- dominance_factor ---------------------------------------------------

#' Estimate the dominance factor of authors
#'
#' @description
#' The dominance factor of an author is the proportion of multi-authored papers
#' on which the author is the first author.
#' `author_dominance()` computes the factor for the authors with most papers,
#' among those who are first author of at least one multi-authored paper.
#'
#' @section Estimator:
#' \deqn{DF = N_f / N_m,}{DF = N_f / N_m,}
#' where \eqn{N_m}{N_m} is the number of multi-authored papers of the author and
#' \eqn{N_f}{N_f} the number of these papers with the author in first position.
#' Authors are counted as in [keyword_descriptives()]. The table follows
#' `bibliometrix::dominance()`.
#'
#' @section Interpretation:
#' The factor is above 0 and at most 1. A value of 1 is an author in first
#' position on every multi-authored paper. Authors who are never first author of
#' a multi-authored paper are absent from the table.
#'
#' @section Assumptions:
#' * The factor is informative only where authors are ordered by contribution;
#'   [authorship_order()] estimates the prevalence of alphabetical order.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with `authors` (`AU`) in the
#'   order of the byline.
#' @param n Number of authors returned, those with most papers; a positive
#'   integer, `Inf` or `"all"`. Default 20.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return A `scientometrics_result` with one table.
#'
#'   `get_results(x, "dominance_factor")`, one row per author, highest factor
#'   first:
#'   * `period`: the period, with `every`;
#'   * `author`: the author;
#'   * `dominance_factor`: `first_authored / multi_authored`;
#'   * `papers`, `single_authored`, `multi_authored`: number of papers, of
#'     single-authored and of multi-authored papers;
#'   * `first_authored`: number of multi-authored papers as first author;
#'   * `rank_papers`, `rank_dominance`: ranks by `papers` and by
#'     `dominance_factor` among the authors returned; ties share the lowest rank.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the function returns the
#' stored table without computation; `n` shortens the table. Arguments that change the
#' analysis, such as `span` or `remove`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no `authors` column; no
#'   paper in `span`.
#' * Message: number of entries excluded by `remove`, and the values not found.
#'
#' @examples
#' # KIM J leads two of three multi-authored papers, LEE A two of three.
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;CHO M", "LEE A;KIM J", "KIM J", "LEE A;CHO M")
#' )
#' author_dominance(papers)
#' @seealso [author_positions()] for all positions on the byline;
#'   [authorship_collaboration()] for the number of authors per paper.
#' @export
author_dominance <- function(data, n = 20, sep = ";", span = NULL, every = NULL, remove = NULL) {
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "dominance_factor", NULL, match.call(), n = if (!missing(n)) n, alone = "dominance_factor"))
  }
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (!is.null(every)) {
    if (!is.null(remove)) .bb_table(data, "authors", NULL, sep, remove, "dominance_factor")
    return(.bb_every(data, every, \(piece) author_dominance(piece, n = n, sep = sep,
                                                                   remove = .bb_remove_quiet(remove))))
  }
  n <- .bb_n(n)
  .bb_one_string(sep, "sep")
  .bb_dominance_factor(.bb_table(data, "authors", NULL, sep, remove, "dominance_factor"), n)
}

# The table of author_dominance() from the authors as .bb_table() counts them.
.bb_dominance_factor <- function(counted, n) {
  multi <- counted$per_paper > 1L
  # The first author of each paper among the authors counted, whatever the capitals of the name (as .bb_count()
  # joins the spellings). An author left out by `remove` is not among them and leads no row.
  first <- match(toupper(counted$first), toupper(counted$name))
  leads <- tabulate(first[multi], nbins = length(counted$name))
  author <- .bb_sort_text(counted$name[leads > 0L])
  at <- match(author, counted$name)
  first_authored <- leads[at]
  single <- tabulate(first[!multi], nbins = length(counted$name))[at]
  papers <- counted$papers[at]
  table <- data.frame(author = author, dominance_factor = first_authored / (papers - single), papers = papers,
                      single_authored = single, multi_authored = papers - single, first_authored = first_authored,
                      stringsAsFactors = FALSE)
  table <- .bb_head(table[order(-table$papers, method = "radix"), ], n)
  table$rank_papers <- rank(-table$papers, ties.method = "min")
  table <- table[order(-table$dominance_factor, method = "radix"), ]
  table$rank_dominance <- rank(-table$dominance_factor, ties.method = "min")
  .bb_result(table, "dominance_factor", "authors",
             sprintf("Dominance factor of the %d first authors with most papers", nrow(table)), ranking = TRUE)
}

# ---- trends --------------------------------------------------------------

#' Test monotonic trends in the prevalence of keywords, authors, sources, countries and institutions
#'
#' @description
#' `keyword_trends()` estimates the annual prevalence of each keyword and tests
#' for a monotonic trend over time. The prevalence of keyword \eqn{i} in year
#' \eqn{t} is the percentage of papers with the keyword,
#' \deqn{p_{it} = 100 \, x_{it} / N_t,}{p_it = 100 x_it / N_t,}
#' where \eqn{x_{it}}{x_it} is the number of papers with the keyword and
#' \eqn{N_t}{N_t} the number of papers of the year. Division by
#' \eqn{N_t}{N_t} separates change in a topic from growth of the field.
#'
#' The companion functions apply the same estimator to authors, sources,
#' countries, institutions and document types. `field_production()` gives the
#' number of papers per year, without a test; [field_trends()] tests the
#' indicators of a whole field.
#'
#' @section Method:
#' The null hypothesis of no monotonic trend is tested with the Mann-Kendall
#' test, an established test of topic frequencies. The rate of change is Sen's slope, the median of the
#' slopes between all pairs of years, in percentage points per year, with a
#' confidence interval. A quasi-binomial logistic regression of
#' keyword occurrence on year gives the odds ratio per year, with a confidence
#' interval adjusted for overdispersion.
#'
#' @section Assumptions:
#' * The Mann-Kendall test assumes serially independent years. Positive
#'   autocorrelation makes `p_value` too small; `serial_p` is corrected for it.
#'
#' @section Interpretation:
#' A slope of 0.5 is an increase in prevalence of half a percentage point per
#' year. A non-significant test is compatible with a stable, a non-monotonic or
#' an imprecisely estimated series. Incomplete indexing of the most recent
#' years biases the number of papers; `span` and `drop`
#' exclude such years.
#' @inheritParams keyword_descriptives
#' @param n Number of entries analysed, ranked by appearances in the reporting years. A
#'   positive integer, `Inf` or `"all"`. Default 20. For `field_production()`,
#'   the number of rows printed.
#' @param year Column of publication years. Default `"PY"`, which also finds the
#'   column `year`.
#' @param conf_level Confidence level of the intervals, between 0 and 1. Default
#'   0.95. A trend is reported when the p-value is below `1 - conf_level`.
#' @param adjust Adjustment of the p-values for the number of tests; a method of
#'   [stats::p.adjust()] such as `"BH"`. Default `"none"`. With an adjustment,
#'   trends are reported on the adjusted p-values.
#'
#' @return A `scientometrics_result` with annual counts, tests when estimable
#'   and a `burn_in` table for a positive burn-in. `field_production()` reports
#'   counts for years with papers and omits the tests.
#'
#'   `get_results(x, "trends")`, one row per entry and year, from the first to
#'   the last year of the data:
#'   * `year`: publication year;
#'   * `name`: the entry; `"documents"` for `field_production()`;
#'   * `papers`: number of papers with the entry;
#'   * `percent`: prevalence, the percentage of the papers of the year; 0 in a
#'     year without papers. For `field_production()`, the percentage of all
#'     papers with a year;
#'   * `rank`: rank by `papers` in the year, among the entries analysed; ties
#'     share the lowest rank; `NA` without papers;
#'   * `citations_per_paper`: mean citations of the papers; `NA` without papers,
#'     without a citation column, or when a paper has no count.
#'
#'   `get_results(x, "tests")`, one row per entry, largest slope first:
#'   * `name`, `papers`: the entry and the number of papers;
#'   * `first_year`, `last_year`, `first_percent`, `last_percent`: first and last
#'     year of the series, and the prevalence in these years;
#'   * `slope`, `slope_low`, `slope_high`: Sen's slope, in percentage points per
#'     year, and confidence interval;
#'   * `tau`, `p_value`: Kendall's tau and p-value of the Mann-Kendall test;
#'   * `p_adjusted`: adjusted p-value, with `adjust`;
#'   * `trend`: `"rising"`, `"falling"` or `"no trend shown"`;
#'   * `serial_p`: p-value after the correction for autocorrelation; `NA` when
#'     the series has a year without papers;
#'   * `holds`: whether the trend remains significant after this correction; `NA`
#'     without a trend or without `serial_p`;
#'   * `odds_ratio`, `or_low`, `or_high`: odds ratio per year and confidence
#'     interval; `NA` for an entry on every paper or on none.
#'
#'   The table `tests` is absent with fewer than four years with papers.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the functions return the
#' stored tables without computation; `n` has no effect. Arguments that change
#' the analysis, such as `span` or `remove`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column for the field
#'   or the years; years that are missing throughout or are not integers; no
#'   paper in `span`; `remove` in `field_production()`; more than 20 million rows
#'   in the table `trends`.
#' * Warning `scientometrics_no_converge`: no convergence of the logistic
#'   regression of an entry.
#' * Message: number of papers without a year, which are excluded; number of
#'   entries excluded by `remove`, and the values not found.
#'
#' @examples
#' # Four papers a year: AI rises, MOOC falls, LMS stays near one paper a year.
#' papers <- data.frame(
#'   PY = rep(2018:2022, each = 4),
#'   DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
#'          "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
#'          "AI", "AI", "AI", "AI; LMS")
#' )
#' field_production(papers)
#' topics <- keyword_trends(papers, n = 3)
#' topics
#' @seealso [keyword_descriptives()] for the counts over all years;
#'   [field_trends()] for the indicators of a whole field.
#' @param burn_in Initial years omitted before ranking entries, computing shares and testing
#'   trends. Use `5`, `"10%"` or `"mid"` as in [field_periods()]. A positive
#'   burn-in adds a `burn_in` table with the reporting window.
#' @name keyword_trends
#' @usage NULL
.trends <- function(data,
                         what = c("documents", "sources", "authors", "institutions", "countries", "keywords",
                                  "keywords_plus", "document_types"),
                         n = 20, year = "PY", column = NULL, sep = ";", span = NULL, remove = NULL,
                         conf_level = 0.95, adjust = "none", drop = NULL, burn_in = 0) {
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "trends", if (missing(what) || identical(what, "documents")) NULL else what, match.call(),
                     alone = "production"))
  }
  what <- .bb_arg(what)
  remove <- .bb_remove_list(remove)
  if (what == "documents" && !is.null(remove)) .bad_input("`remove` needs a `what` that has entries, such as \"keywords\"")
  data <- .bb_span(.bb_check(.bb_drop(data, drop, year)), span, year)
  n <- .bb_n(n)
  .bb_one_string(sep, "sep")
  .bb_needs(data, year)
  # Whole years only, whatever column holds them: a year off the grid (2020.5) would match no year of it and its
  # paper would be dropped without a word.
  years <- .bb_years(data[[year]], .bb_tidy_names(year))
  if (all(is.na(years))) .bad_input(sprintf("`%s` holds no year", year))
  if (anyNA(years)) message(sprintf("trends: %d papers without a year are left out", sum(is.na(years))))
  .ft_check_test(conf_level, adjust)
  # Rank entries and fit their prevalence using the reporting period only.
  burn <- .field_burn(years, burn_in, drop)
  if (!is.null(burn)) {
    keep <- !is.na(years) & years >= burn$first_year
    data <- data[keep, , drop = FALSE]
    years <- years[keep]
  }
  counted <- if (what == "documents") NULL else .bb_table(data, what, column, sep, remove, "trends")
  .bb_build_trend(counted, years, what, column, n, if ("TC" %in% names(data)) .bb_number(data$TC), conf_level, adjust, burn, drop)
}

.bb_build_trend <- function(counted, years, what, column, n, citations = NULL, conf_level = 0.95, adjust = "none",
                            burn = NULL, drop = NULL) {
  # The grid below is of whole years: checked here too, for every caller of the engine.
  years <- .bb_years(years)
  dated <- !is.na(years)
  # One row per entry and year: sized before anything is made, and as doubles,
  # since the product passes the integer range.
  followed <- if (what == "documents") 1 else min(n, length(counted$name))
  rows <- followed * (max(years[dated]) - min(years[dated]) + 1)
  if (rows > 2e7) {
    .bad_input(sprintf("%s entries over %s years would give %s rows; lower `n` or narrow `span`",
                       format(followed, big.mark = ","),
                       format(max(years[dated]) - min(years[dated]) + 1, big.mark = ","),
                       format(rows, big.mark = ",")))
  }
  span <- setdiff(seq(burn$first_year %||% min(years[dated]), max(years[dated])), drop)
  per_year <- tabulate(match(years[dated], span), nbins = length(span))
  if (what == "documents") {
    cited <- if (is.null(citations)) rep(NA_real_, length(span)) else {
      .bb_sum_by(citations[dated], match(years[dated], span), length(span)) / per_year
    }
    table <- data.frame(year = span, name = "documents", papers = per_year,
                        percent = 100 * per_year / sum(per_year), rank = 1L, citations_per_paper = cited,
                        stringsAsFactors = FALSE)
    # The years with papers only: a year left out by `drop` is not a year of 0 papers. The figure breaks its
    # line at a year missing from the table.
    table <- table[table$papers > 0, ]
    return(.bb_result(table, "trend", what,
                      sprintf("Annual production: %s papers, %d to %d", format(sum(per_year), big.mark = ","),
                              min(span), max(span)), list(tables = list(burn_in = burn))))
  }
  # An entry written twice on one paper is one paper of the entry.
  kept <- which(counted$code <= followed & dated[counted$row])
  kept <- kept[.bb_first_pairs(counted$row[kept], counted$code[kept], followed)]
  cell <- (counted$code[kept] - 1L) * length(span) + match(years[counted$row[kept]], span)
  papers <- tabulate(cell, nbins = followed * length(span))
  table <- data.frame(year = rep(span, times = followed),
                      name = rep(counted$name[seq_len(followed)], each = length(span)),
                      papers = papers,
                      percent = 100 * papers / rep(per_year, times = followed),
                      stringsAsFactors = FALSE)
  table$percent[is.nan(table$percent)] <- 0
  # The place among the followed entries in that year; none for a year without papers.
  table$rank <- as.integer(stats::ave(-table$papers, table$year, FUN = \(v) rank(v, ties.method = "min")))
  table$rank[table$papers == 0L] <- NA_integer_
  table$citations_per_paper <- if (is.null(citations)) rep(NA_real_, nrow(table)) else {
    .bb_sum_by(citations[counted$row[kept]], cell, followed * length(span)) / papers
  }
  table$citations_per_paper[table$papers == 0L] <- NA_real_
  .bb_result(table, "trend", what,
             sprintf("The %d most frequent %s by year, %d to %d", followed, .bb_label(what, column),
                     min(span), max(span)),
             list(empty_years = span[per_year == 0L],
                  tables = list(tests = .ft_entry_tests(table, span, per_year, conf_level, adjust), burn_in = burn)))
}

# ---- cited --------------------------------------------------------------

#' Rank papers by citations
#'
#' @description
#' `citation_ranking()` ranks the papers of a corpus by the number of citations,
#' and gives the citations per year since publication and the citations
#' normalised by publication year. The table follows
#' `bibliometrix::biblioAnalysis()` (`$MostCitedPapers`).
#'
#' @section Estimator:
#' For a paper published in year \eqn{t} with \eqn{c} citations,
#' \deqn{c_{year} = \frac{c}{Y - t + 1}, \qquad c_{norm} = c / \bar{c}_t,}{citations_per_year
#' = c / (Y - t + 1), normalized_citations = c / mean_t,}
#' where \eqn{Y} is `current_year` and \eqn{\bar{c}_t}{mean_t} the mean number of
#' citations of the papers of the corpus published in year \eqn{t}. The year of
#' publication is the first year of the citation period.
#'
#' @section Interpretation:
#' Normalised citations of 1 are the mean of the publication year in this corpus,
#' and 2 are twice the mean. The reference set is the corpus, not all papers of
#' the year.
#'
#' @section Assumptions:
#' * Normalised citations are `NA` for all papers of a year in which one paper
#'   has no citation count, and in a year without citations.
#' * Papers without a year form one reference set.
#' * Papers with equal citations keep the order of the data.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with `label` (`SR`),
#'   `cited_by_count` (`TC`) and `year` (`PY`); `doi` (`DI`) is optional. For
#'   tidy data with an `id` and no `label`, the label is made of the first
#'   author, the year and the journal.
#' @param n Number of papers returned, most cited first; a positive integer,
#'   `Inf` or `"all"`. Default 20.
#' @param current_year Last year of the citation period \eqn{Y}; an integer.
#'   Default: the current calendar year.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return A `scientometrics_result` with one table.
#'
#'   `get_results(x, "cited")`, one row per paper, most cited first, papers
#'   without a count last:
#'   * `period`: the period, with `every`; papers are ranked within periods;
#'   * `paper`: label of the paper;
#'   * `doi`: DOI; empty without a DOI column;
#'   * `citations`: number of citations;
#'   * `citations_per_year`: citations per year; `NA` for a paper without a year
#'     or dated after `current_year`;
#'   * `normalized_citations`: citations divided by the mean of the year.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the function returns the
#' stored table without computation; `n` shortens the table. Arguments that change the
#' analysis, such as `span` or `current_year`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no label, citation or
#'   year column; no paper in `span`.
#' * Message: number of papers dated after `current_year`.
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2020, J A", "LEE A, 2020, J A", "CHO M, 2021, J B", "PARK S, 2021, J B"),
#'   DI = c("10.1/a", NA, "10.1/c", "10.1/d"),
#'   TC = c(30, 10, 4, 12),
#'   PY = c(2020, 2020, 2021, 2021)
#' )
#' citation_ranking(papers, current_year = 2026)
#' @seealso [citation_distribution()] for the distribution of citations;
#'   [citation_percentiles()] for percentiles within years; [author_hindex()] for
#'   authors and sources.
#' @export
citation_ranking <- function(data, n = 20, current_year = as.numeric(format(Sys.Date(), "%Y")), span = NULL,
                         every = NULL) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "cited", NULL, match.call(), n = if (!missing(n)) n, alone = "cited"))
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (!is.null(every)) return(.bb_every(data, every, \(piece) citation_ranking(piece, n = n, current_year = current_year)))
  n <- .bb_n(n)
  .bb_whole(current_year, "current_year")
  .bb_needs(data, c("SR", "TC", "PY"))
  citations <- .bb_number(data$TC)
  years <- .bb_number(data$PY)
  # A paper without a year is compared with the other papers without one.
  selected <- .bb_head(order(-citations, method = "radix"), n)
  group <- match(years, unique(years))
  means <- vapply(split(citations, group), mean, numeric(1), USE.NAMES = FALSE)
  year_mean <- means[group[selected]]
  age <- .bb_age(years, current_year, "citation_ranking")[selected]
  table <- data.frame(paper = as.character(data$SR[selected]),
                      doi = if ("DI" %in% names(data)) as.character(data$DI[selected]) else "",
                      citations = citations[selected], citations_per_year = citations[selected] / age,
                      # A year without a citation has no mean to divide by: NA, not NaN.
                      normalized_citations = ifelse(year_mean > 0, citations[selected] / year_mean, NA_real_),
                      stringsAsFactors = FALSE)
  .bb_result(table, "cited", "papers",
             sprintf("Most cited papers: %s of %s", format(nrow(table), big.mark = ","),
                     format(nrow(data), big.mark = ",")), ranking = TRUE)
}

# ---- countries ----------------------------------------------------------

#' Measure international collaboration by country
#'
#' @description
#' International collaboration is measured by co-authorship between countries.
#' `country_collaboration()` assigns each paper to the country of the
#' corresponding author and divides the papers of a country into single-country
#' papers (`scp`), with all authors in one country, and multiple-country papers
#' (`mcp`), with authors in several countries. The table combines
#' `$MostProdCountries` and `$TCperCountries` of the bibliometrix `summary()`.
#'
#' @section Estimator:
#' The proportion of multiple-country papers of a country is
#' \deqn{\frac{MCP}{SCP + MCP}.}{mcp / (scp + mcp).}
#'
#' @section Classification:
#' * The countries of a paper are the distinct entries of `country` (`AU_CO`).
#'   Both countries of an author with two (`"Finland | Sweden"`) count. Two
#'   spellings of one country (`"Turkey"`, `"Turkiye"`) count as one country here,
#'   and as two rows of the table.
#' * A paper with one country is a single-country paper. A paper without a
#'   country for any author is assigned to the class of the corresponding author
#'   alone.
#' * A paper with a corresponding author in two countries is a multiple-country
#'   paper and counts for both.
#'
#' @section Interpretation:
#' The ratio ranges from 0, no international collaboration, to 1. Papers led from
#' another country are absent from the counts of a country.
#' [country_descriptives()] with `counting` includes all authors.
#'
#' @section Assumptions:
#' * Papers without a corresponding country are excluded.
#' * Records with the same `label` (`SR`) count once in `papers` and separately
#'   in `scp` and the citations, which lowers `mcp`; [data_deduplicate()]
#'   removes repeated records.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with `corresponding_country`
#'   (`AU1_CO`) and `country` (`AU_CO`), one entry per author separated by `;`.
#'   [country_extract()] adds both. `cited_by_count` (`TC`) is optional.
#' @param n Number of countries returned, most papers first; a positive integer,
#'   `Inf` or `"all"`. Default 20.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`,
#'   or the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with one table. `plot(x, type = "map")`
#'   draws the countries on a world map.
#'
#'   `get_results(x, "countries")`, one row per country, most papers first:
#'   * `period`: the period, with `every`;
#'   * `rank`: rank by `papers`; ties share the lowest rank;
#'   * `country`: the country;
#'   * `papers`: number of papers with a corresponding author in the country;
#'   * `share`, `percent`: `papers` as a proportion and as a percentage of the
#'     sum over all countries;
#'   * `scp`, `mcp`: numbers of single-country and multiple-country papers;
#'   * `mcp_ratio`: proportion of multiple-country papers;
#'   * `citations`, `citations_per_paper`: total and mean citations, with a
#'     citation column; `NA` when a paper has no count.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the function returns the
#' stored table without computation; `n` shortens the table. Arguments that change the
#' analysis, such as `span`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no
#'   `corresponding_country` or `country` column; no paper in `span`.
#'
#' @examples
#' # Finland leads three papers, one of them written with Spain.
#' papers <- data.frame(
#'   AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND"),
#'   AU_CO = c("FINLAND", "FINLAND;SPAIN", "SPAIN", "FINLAND;FINLAND"),
#'   TC = c(10, 4, 2, 0)
#' )
#' country_collaboration(papers)
#' @seealso [country_extract()] to extract the countries from addresses;
#'   [country_descriptives()] for fractional counts; [plot_map()] for a map with
#'   the links between countries.
#' @export
country_collaboration <- function(data, n = 20, span = NULL, every = NULL) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "countries", NULL, match.call(), n = if (!missing(n)) n, alone = "countries"))
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (!is.null(every)) return(.bb_every(data, every, \(piece) country_collaboration(piece, n = n)))
  n <- .bb_n(n)
  .bb_needs(data, c("AU1_CO", "AU_CO"))
  counted <- .bb_table(data, "countries", NULL, ";")
  # bibliometrix counts the papers once for each label (SR), and the single-country papers and the citations over
  # every record. The records are read by the rule of the papers, so that the two name a country alike.
  records <- .bb_tokens(data[setdiff(names(data), "SR")], "countries")
  code <- match(toupper(records$term), toupper(counted$name))
  row <- records$row[!is.na(code)]
  code <- code[!is.na(code)]
  # A single-country paper names one country, however many authors, addresses or spellings name it. A paper
  # whose authors have no country is known by its corresponding author's alone: one country, not several, unless
  # that author is in two.
  one_country <- .bb_paper_countries(data)$count <= 1L &
    .bb_paper_countries(data.frame(AU_CO = data$AU1_CO))$count <= 1L
  # A label repeated on single-country records would give a country more of them than it has papers.
  scp <- pmin(tabulate(code[one_country[row]], nbins = length(counted$name)), counted$papers)
  table <- data.frame(rank = rank(-counted$papers, ties.method = "min"),
                      country = counted$name,
                      papers = counted$papers,
                      share = counted$papers / sum(counted$papers),
                      percent = 100 * counted$papers / sum(counted$papers),
                      scp = scp,
                      mcp = counted$papers - scp,
                      mcp_ratio = (counted$papers - scp) / counted$papers,
                      stringsAsFactors = FALSE)
  if ("TC" %in% names(data)) {
    table$citations <- .bb_sum_by(.bb_number(data$TC)[row], code, nrow(table))
    table$citations_per_paper <- table$citations / tabulate(code, nbins = nrow(table))
  }
  shown <- .bb_head(table, n)
  .bb_result(shown, "countries", "countries",
             sprintf("Corresponding authors' countries: %d of %d", nrow(shown), nrow(table)), ranking = TRUE)
}

# ---- overview -----------------------------------------------------------

#' Describe a corpus and the entries of its fields
#'
#' @description
#' `keyword_descriptives()` describes the keywords of a corpus: the number of
#' papers with each keyword, the years of use, and the citations of these
#' papers. The companion functions describe authors, sources, countries,
#' institutions and document types by the same measures.
#'
#' `field_descriptives()` describes the corpus as a whole: size, growth,
#' authorship, collaboration, content, citations and completeness of the data.
#'
#' @section Counting of entries:
#' The papers of an entry are the papers that name it. A paper with several
#' entries counts for each of them, and once for an entry named twice. Spellings
#' that differ only in case are one entry, shown in the most frequent spelling.
#' Values are otherwise read by the rules of `bibliometrix::biblioAnalysis()`:
#' * White space around author names is removed, and commas are deleted from
#'   source titles. In keywords and countries, white space, full stops and
#'   commas are replaced by spaces.
#' * Keywords and countries are counted once per `label` (`SR`): later records
#'   with the same label are excluded. Data without labels are counted in full.
#' * A record with an empty text as `institutions` (`AU_UN`) counts under the
#'   institution `"NA"`; a missing value is excluded.
#'
#' The h-index of an entry is the largest \eqn{h} for which \eqn{h} of its
#' papers have at least \eqn{h} citations each.
#'
#' @section Counting of countries:
#' By default a paper counts once, for the country of the corresponding author.
#' The other methods of `counting` divide each paper among the authors with a
#' country. The share of the author in position \eqn{j} is
#' \deqn{s_j = \frac{w_j}{\sum_{k \in C} w_k},}{s_j = w_j / (sum of w_k over k
#' in C),}
#' where \eqn{C} is the set of authors of the paper with a country. With
#' \eqn{N} authors on the paper, the weights \eqn{w_j}{w_j} are:
#' * `"fractional"`: 1;
#' * `"harmonic"`: \eqn{1 / j};
#' * `"arithmetic"`: \eqn{N - j + 1};
#' * `"geometric"`: \eqn{2^{1 - j}}{2^(1 - j)};
#' * `"first_last"`: `first_last_weight` for the first and the last author, 1
#'   for the others;
#' * `"position_weighted"`: element \eqn{j} of `position_weights`; the last
#'   element applies to all later positions.
#'
#' The share of an author with two countries (`"Finland | Sweden"`) is divided
#' equally between them. The shares of a paper sum to 1. Countries in `remove`
#' are excluded after the shares are computed.
#'
#' @section Measures of the corpus:
#' `field_descriptives()` gives the following measures, for the columns present
#' in the data:
#' * Corpus: papers; first, last, median and peak year; years with papers;
#'   papers in the peak year; distinct sources; papers of each document type.
#' * Growth, for at least three publication years: median and mean number of
#'   papers per calendar year, including years without papers (the mean is
#'   rounded to whole papers); growth rate and doubling time of
#'   [field_growth()], with 95% confidence intervals in the label.
#' * Authors: distinct authors; mean, median and maximum number of authors per
#'   paper; single-authored papers; authors with one paper.
#' * Collaboration: distinct countries of all authors; papers with a country;
#'   papers with authors in several countries; distinct institutions.
#' * Content, for author keywords and Keywords Plus: distinct keywords; mean
#'   number per paper with keywords; papers without keywords.
#' * Citations: total, mean and median per paper; mean citations per year since
#'   publication, with the year of publication as the first year; uncited
#'   papers; h-index of the corpus; citations of the most cited 10% of papers.
#' * References: distinct cited references, as written; papers without
#'   references.
#' * Completeness: papers with each field.
#'
#' @param data A bibliography, one row per paper, with the columns of
#'   [data_read()] and [data_tidy()] (`authors`, `journal`, `keywords`, `year`
#'   ...), or a bibliometrix data frame (`AU`, `SO`, `DE`, `PY` ...). Several
#'   values in one cell are separated by `sep`.
#' @param n Number of entries returned, most papers first; a positive integer,
#'   `Inf` or `"all"`. Default 20. Percentages are computed over all entries.
#'   For `field_descriptives()`, the number of rows printed.
#' @param column Column analysed in place of the column of the field. The values
#'   are split at `sep`, and white space, full stops and commas are replaced by
#'   spaces. Default `NULL`.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param current_year Last year of the citation period, for the citations per
#'   year of `field_descriptives()`; an integer. Default: the current calendar
#'   year.
#' @param references Whether `field_descriptives()` counts the cited references,
#'   the slowest measure in a large corpus. Default `TRUE`.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`,
#'   both included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all
#'   papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param every Length in years of periods analysed separately, such as `10` for
#'   decades; a positive integer. Periods start at multiples of `every`
#'   (`1980-1989`, `1990-1999`); the first and the last are labelled with the
#'   first and the last year of the data. The tables have a first column
#'   `period`. Papers without a year are excluded. Default `NULL`, all years
#'   together.
#' @param remove Values excluded from the counts, such as the search terms of
#'   the study: a character vector, or a data frame, .xlsx or .csv file with the
#'   values in the first column. Whole values are matched, ignoring case and
#'   repeated spaces. Default `NULL`.
#'
#' @return A `scientometrics_result` with one table.
#'
#'   `get_results(x, "entries")`, for the entries of a field, one row per entry,
#'   most papers first, ties in alphabetical order:
#'   * `period`: the period, with `every`;
#'   * `rank`: rank by `papers`; ties share the lowest rank;
#'   * `name`: the entry;
#'   * `papers`, `percent_papers`: number of papers, and percentage of all papers
#'     in the data;
#'   * `first_year`, `last_year`, `active_years`: first and last year, and number
#'     of years with a paper; with a year column;
#'   * `authors`: number of distinct authors of the papers; absent for authors;
#'   * `citations`: total citations, with missing counts as 0; with a citation
#'     column, as are the next three;
#'   * `citations_per_paper`, `uncited_percent`: mean citations and percentage of
#'     uncited papers, over the papers with a count; `NA` without any;
#'   * `h_index`: h-index;
#'   * `percent_total`: percentage of all appearances of entries; an entry named
#'     twice on a paper has two appearances;
#'   * `cumulative_percent`: cumulative sum of `percent_total`;
#'   * `papers_fractional`: sum over papers of 1 / number of authors; for authors
#'     only.
#'
#'   For `country_descriptives()` with `counting` other than `"corresponding"`,
#'   `papers` is the sum of the shares of the country, `percent_papers` and
#'   `cumulative_percent` are percentages of the papers with a country, and
#'   `percent_total` is absent. The column `papers_whole` is the number of papers
#'   with at least one author in the country. The years, authors, citations and
#'   h-index are computed over these papers, unweighted.
#'
#'   `get_results(x, "description")`, for `field_descriptives()`, one row per
#'   measure:
#'   * `section`, `measure`: group and label of the measure;
#'   * `value`: the value;
#'   * `percent`: the value as a percentage of the papers, of the papers with the
#'     field, of the authors or of the citations; `NA` for other measures.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the functions return the
#' stored table without computation; `n` shortens the table. Arguments that change
#' the analysis, such as `span`, `remove` or `counting`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column for the field;
#'   no paper in `span`; `counting` other than `"corresponding"` for a field
#'   other than countries, with `column`, or without a `country` column;
#'   `column` or `remove` in `field_descriptives()`.
#' * Warning `scientometrics_no_converge`: no convergence of the growth model of
#'   `field_descriptives()`.
#' * Message: number of entries excluded by `remove`, and the values not found;
#'   addresses without a `country` column; number of papers dated after
#'   `current_year`, which have no citations per year.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
#'   PY = c(2020, 2020, 2021, 2022),
#'   TC = c(10, 0, 5, 2),
#'   DT = c("ARTICLE", "ARTICLE", "REVIEW", "ARTICLE")
#' )
#' field_descriptives(papers, current_year = 2026)
#' source_descriptives(papers)
#' author_descriptives(papers, n = 2)
#' @seealso [keyword_trends()], [keyword_thresholds()],
#'   [keyword_concentration()] and [keyword_distribution()] for the same counts
#'   over years and entries; [author_positions()] for the credit of authors;
#'   [field_growth()], [authorship_collaboration()] and [citation_ranking()] for
#'   parts of the description of the corpus; [data_descriptives()] for all
#'   tables.
#' @name keyword_descriptives
#' @usage NULL
.describe <- function(data, what = NULL, n = 20, column = NULL, sep = ";",
                     current_year = as.numeric(format(Sys.Date(), "%Y")), references = TRUE, span = NULL, every = NULL,
                     remove = NULL, summarised = NULL, growth_drop = NULL, growth_start = NULL) {
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "describe", if (missing(what)) NULL else what, match.call(), if (missing(n)) NULL else n,
                     alone = "describe"))
  }
  what <- .bb_what(what, names(.bb_fields))
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (!is.null(what)) {
    n <- .bb_n(n)
    .bb_one_string(sep, "sep")
    if (!is.null(every)) {
      if (!is.null(remove)) .bb_table(data, what, column, sep, remove, "describe")
      return(.bb_every(data, every, \(piece) .describe(piece, what = what, n = n, column = column, sep = sep,
                                                      remove = .bb_remove_quiet(remove))))
    }
    return(.bb_describe_entries(data, what, n, column, sep, remove))
  }
  if (!is.null(column) || !is.null(remove)) .bad_input("`column` and `remove` need a `what`")
  .bb_one_string(sep, "sep")
  .bb_whole(current_year, "current_year")
  if (!(isTRUE(references) || isFALSE(references))) .bad_input("`references` must be TRUE or FALSE")
  # Addresses without countries: the countries can be read, so their absence is said (once), not passed over.
  if (!"AU_CO" %in% names(data) && "C1" %in% names(data)) {
    message("describe: no `country` column, so the countries are left out; country_extract() adds it")
  }
  if (!is.null(every)) {
    return(.bb_every(data, every, \(piece) .bb_describe_corpus(piece, sep, current_year, references,
                                                               growth_drop = growth_drop)))
  }
  .bb_describe_corpus(data, sep, current_year, references, summarised, growth_drop, growth_start)
}

# The corpus in sections, one row per measure: keyword_descriptives() without a `what`. `summarised`, a function
# of a field that gives .bb_field_summary() of it, is passed by a caller that has counted the fields already
# (data_descriptives()); without it they are counted here.
.bb_describe_corpus <- function(data, sep, current_year, references, summarised = NULL,
                                 growth_drop = NULL, growth_start = NULL) {
  has <- \(column) column %in% names(data)
  documents <- nrow(data)
  filled <- \(column) .bb_cell_filled(data[[column]])
  # One row of the table: a section, what is measured, its value and, where the
  # value is a number of papers (or of authors), its share.
  row <- \(section, measure, value, percent = NA_real_) {
    data.frame(section = section, measure = measure, value = as.numeric(value), percent = as.numeric(percent),
               stringsAsFactors = FALSE)
  }
  share <- \(n, of = documents) if (of > 0) 100 * n / of else NA_real_
  years <- if (has("PY")) .bb_near_years(data$PY) else rep(NA_real_, documents)
  dated <- years[!is.na(years)]

  corpus <- list(row("Corpus", "Papers", documents))
  if (length(dated) > 0L) {
    per_year <- table(dated)
    corpus <- c(corpus, list(
      row("Corpus", "First year", min(dated)), row("Corpus", "Last year", max(dated)),
      row("Corpus", "Years with papers", length(per_year)),
      # Half of the papers are from this year or later: how recent the field is.
      row("Corpus", "Median year", stats::median(dated)),
      row("Corpus", "Peak year", as.numeric(names(per_year)[which.max(per_year)])),
      row("Corpus", "Papers in the peak year", max(per_year), share(max(per_year)))))
  }
  # Entries are counted as keyword_descriptives() counts them, so that the two agree.
  # The entries of a field are read and counted once, however many of the measures below need them, and only
  # what the measures read of them is kept.
  summaries <- new.env(parent = emptyenv())
  summary_of <- \(what) {
    if (is.null(summaries[[what]])) {
      summaries[[what]] <- if (is.null(summarised)) .bb_field_summary(.bb_table(data, what, NULL, sep)) else summarised(what)
    }
    summaries[[what]]
  }
  distinct <- \(what) summary_of(what)$entries
  if (has("SO")) corpus <- c(corpus, list(row("Corpus", "Sources", distinct("sources"))))
  if (has("DT")) {
    types <- sort(table(data$DT[filled("DT")]), decreasing = TRUE)
    corpus <- c(corpus, Map(\(type, n) row("Corpus", sprintf("Type: %s", .bb_sentence(tolower(type))), n, share(n)),
                            names(types), as.integer(types)))
  }

  # The growth of the production, where there are years enough to fit it.
  grown <- if (length(unique(dated)) >= 3L) {
    # A growth fit that did not converge warns (scientometrics_no_converge): left to reach the user.
    # A retained year can have zero papers. A dropped year never contributes a zero.
    growth <- if (is.null(growth_start)) {
      field_growth(data, drop = growth_drop)
    } else {
      .bb_growth_fit(dated, setdiff(seq(growth_start, max(dated)), growth_drop), 0.95)
    }
    fit <- as.data.frame(growth)
    of <- \(measure, column = "value") fit[[column]][fit$measure == measure]
    per_calendar_year <- growth$fitted$papers
    list(row("Growth", "Papers per year, median", stats::median(per_calendar_year)),
         row("Growth", "Papers per year, mean", round(mean(per_calendar_year))),
         row("Growth", sprintf("Growth per year, %% (95%% CI %.1f to %.1f)", of("growth_percent_per_year", "conf_low"),
                               of("growth_percent_per_year", "conf_high")), of("growth_percent_per_year")),
         row("Growth", sprintf("Doubling time, years (95%% CI %.1f to %s)", of("doubling_time_years", "conf_low"),
                               if (is.finite(of("doubling_time_years", "conf_high")))
                                 sprintf("%.1f", of("doubling_time_years", "conf_high")) else "none"),
             of("doubling_time_years")))
  }

  authors <- if (has("AU")) summary_of("authors") else NULL
  # Data whose bylines are all missing has no authors to describe.
  authored <- if (!is.null(authors) && any(authors$per_paper > 0L)) {
    team <- authors$per_paper[authors$per_paper > 0L]
    papers_of <- authors$papers
    list(row("Authors", "Authors", length(papers_of)),
         row("Authors", "Authors per paper, mean", mean(team)),
         row("Authors", "Authors per paper, median", stats::median(team)),
         row("Authors", "Largest team", max(team)),
         row("Authors", "Single-authored papers", sum(team == 1L), share(sum(team == 1L), length(team))),
         # Authors who appear once: how much of the field is passing through.
         row("Authors", "Authors with one paper", sum(papers_of == 1L), share(sum(papers_of == 1L), length(papers_of))))
  }

  placed <- if (has("AU_CO")) {
    per_paper <- .bb_paper_countries(data, sep)
    with_country <- sum(per_paper$count > 0L)
    several <- sum(per_paper$count > 1L)
    list(row("Collaboration", "Countries (of all authors)", length(unique(per_paper$name))),
         row("Collaboration", "Papers with a country", with_country, share(with_country)),
         row("Collaboration", "Papers with authors in several countries", several, share(several, with_country)))
  }
  housed <- if (has("AU_UN")) {
    list(row("Collaboration", "Institutions", distinct("institutions")))
  }

  worded <- \(column, label) if (has(column)) {
    words <- summary_of(if (column == "DE") "keywords" else "keywords_plus")
    with <- words$papers_with
    list(row("Content", label, distinct(if (column == "DE") "keywords" else "keywords_plus")),
         row("Content", sprintf("%s per paper that has them, mean", label), if (with > 0L) words$appearances / with else NA_real_),
         row("Content", sprintf("Papers without %s", tolower(label)), documents - with, share(documents - with)))
  }

  cited <- if (has("TC")) {
    citations <- .bb_number(data$TC)
    known <- citations[!is.na(citations)]
    if (length(known) > 0L) {
      ordered <- sort(known, decreasing = TRUE)
      top <- ordered[seq_len(max(1L, ceiling(length(ordered) / 10)))]
      per_year <- citations / .bb_age(years, current_year, "describe")
      list(row("Citations", "Citations", sum(known)),
           row("Citations", "Citations per paper, mean", mean(known)),
           row("Citations", "Citations per paper, median", stats::median(known)),
           row("Citations", "Citations per paper per year since publication, mean", if (all(is.na(per_year))) NA_real_ else mean(per_year, na.rm = TRUE)),
           row("Citations", "Uncited papers", sum(known == 0), share(sum(known == 0), length(known))),
           # h papers with h citations or more each.
           row("Citations", "h-index of the corpus", sum(ordered >= seq_along(ordered))),
           # How unequal: the citations that the most cited tenth of the papers hold.
           row("Citations", "Citations of the most cited 10% of papers", sum(top), if (sum(known) > 0) 100 * sum(top) / sum(known) else NA_real_))
    }
  }

  referenced <- if (references && has("CR")) {
    list(row("References", "Cited references, distinct as written", .bb_references(data, sep)),
         row("References", "Papers without references", sum(!filled("CR")), share(sum(!filled("CR")))))
  }

  # What the data holds for each paper: a count that rests on a field is as good as the field is full.
  fields <- c(AU = "authors", PY = "a year", SO = "a source", TI = "a title", AB = "an abstract", DE = "author keywords",
              C1 = "addresses", DI = "a DOI", CR = "references", TC = "a citation count")
  held <- fields[names(fields) %in% names(data)]
  complete <- Map(\(column, label) {
    count <- sum(filled(column))
    row("Completeness", sprintf("Papers with %s", label), count, share(count))
  }, names(held), unname(held))

  table <- do.call(rbind, c(corpus, grown, authored, placed, housed, worded("DE", "Author keywords"),
                            worded("ID", "Keywords Plus"), cited, referenced, complete))
  rownames(table) <- NULL
  .bb_result(table, "describe", "corpus",
             if (length(dated) > 0L) sprintf("%s papers, %d to %d", format(documents, big.mark = ","), min(dated), max(dated))
             else sprintf("%s papers", format(documents, big.mark = ",")))
}

# What the description of the corpus reads of a field counted by .bb_table(): the number of entries and of
# appearances, the papers with one entry or more, the entries of each paper and the papers of each entry. Small
# beside the table, so that a field counted for another table is not counted again for the description.
.bb_field_summary <- function(counted) {
  list(entries = length(counted$name), appearances = length(counted$term), papers_with = length(unique(counted$row)),
       per_paper = counted$per_paper, papers = counted$papers)
}

# Distinct cited references, as length(tableTag(M, "CR")) counts them, a
# block of papers at a time so the split references never sit in memory at once.
.bb_references <- function(data, sep) {
  rows <- if ("SR" %in% names(data)) which(.bb_first_label(data$SR)) else seq_len(nrow(data))
  # References given apart (.bb_cited()) are a list for each paper; a cell of text is split.
  cited <- if (is.list(data$CR)) data$CR[rows] else as.character(data$CR)[rows]
  blocks <- split(seq_along(cited), ceiling(seq_along(cited) / 50000))
  distinct <- lapply(blocks, \(block) {
    apart <- if (is.list(cited)) cited[block] else strsplit(unique(cited[block]), sep, fixed = TRUE)
    # Only the distinct references are counted: each reference as written is cleaned once, and the cleaned
    # values are not laid back over every citation.
    term <- trimws(.bb_squash(unique(unlist(apart, use.names = FALSE))))
    unique(term[!is.na(term) & nzchar(term)])
  })
  length(unique(unlist(distinct, use.names = FALSE)))
}

# ---- distribution -------------------------------------------------------

#' Tabulate the distribution of papers per entry
#'
#' @description
#' `keyword_distribution()` gives the frequency distribution of the number of
#' papers per keyword: the number of keywords with 1, 2, 3 ... papers, and the
#' mean, the standard deviation and the quantiles. The companion functions give
#' the same distribution for authors, sources, countries, institutions and
#' document types. `citation_distribution()` gives the distribution of citations
#' per paper.
#'
#' Entries are counted as in [keyword_descriptives()], by appearances: an entry
#' named twice on one paper has two appearances. Quantiles are of type 7, the
#' default of [stats::quantile()].
#'
#' @inheritParams keyword_descriptives
#'
#' @return A `scientometrics_result` with two tables. With `every`, both have a
#'   first column `period`.
#'
#'   `get_results(x, "distribution")`, one row per distinct value:
#'   * `value`: papers per entry, or citations per paper;
#'   * `count`, `percent`: number and percentage of entries (papers) with that
#'     value;
#'   * `cumulative_percent`: percentage with that value or less.
#'
#'   `get_results(x, "summary")`, one row per statistic, with the columns
#'   `measure` and `value`:
#'   * `n`: number of entries (papers);
#'   * `mean`, `sd`: mean and standard deviation;
#'   * `median`, `q25`, `q75`, `p90`, `p99`: median, quartiles, and 90th and 99th
#'     percentiles;
#'   * `max`: maximum.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the functions return the
#' stored tables without computation. Arguments that change the analysis, such as
#' `span` or `remove`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no column for the field
#'   or the citations; no paper in `span`; `remove` in
#'   `citation_distribution()`.
#' * Message: number of papers without a citation count, which are excluded from
#'   `citation_distribution()`; number of entries excluded by `remove`, and the
#'   values not found.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   TC = c(10, 0, 5, 0)
#' )
#' # KIM J has 3 papers, LEE A 2, PARK S and CHO M 1 each.
#' spread <- author_distribution(papers)
#' spread
#' citation_distribution(papers)
#' @seealso [keyword_descriptives()] for the entries; [authorship_lotka()] for
#'   Lotka's law; [keyword_concentration()] for the inequality of the
#'   distribution.
#' @name keyword_distribution
#' @usage NULL
.distribution <- function(data, what = NULL, column = NULL, sep = ";", span = NULL, every = NULL, remove = NULL) {
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "distribution", if (missing(what)) NULL else what, match.call()))
  }
  what <- .bb_what(what, c(names(.bb_fields), "citations"))
  remove <- .bb_remove_list(remove)
  if (is.null(what)) {
    if (!is.null(column)) .bad_input("`column` needs a `what`")
    checked <- .bb_span(.bb_check(data), span)
    return(.bb_every_field(checked, sep, remove, "distribution", \(field, quiet) {
      .distribution(checked, what = field, sep = sep, every = every, remove = quiet)
    }))
  }
  if (what == "citations" && !is.null(remove)) .bad_input("`remove` needs a `what` that has entries, such as \"keywords\"")
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (!is.null(every)) {
    if (!is.null(remove)) .bb_table(data, what, column, sep, remove, "distribution")
    if (what == "citations" && "TC" %in% names(data) && anyNA(data$TC)) {
      message(sprintf("distribution: %d papers without a citation count are left out", sum(is.na(data$TC))))
    }
    return(.bb_every(data, every, \(piece) suppressMessages(.distribution(piece, what = what, column = column, sep = sep,
                                                                                remove = .bb_remove_quiet(remove)))))
  }
  .bb_one_string(sep, "sep")
  if (what == "citations") {
    .bb_needs(data, "TC")
    cited <- .bb_number(data$TC)
    if (anyNA(cited)) message(sprintf("distribution: %d papers without a citation count are left out", sum(is.na(cited))))
    return(.bb_build_distribution(cited[!is.na(cited)], "citations", "Citations per paper", "papers"))
  }
  counted <- .bb_table(data, what, column, sep, remove, "distribution")
  .bb_build_distribution(counted$papers, what, sprintf("Papers per entry of %s", .bb_label(what, column)), "entries")
}

.bb_build_distribution <- function(values, what, label, unit) {
  level <- sort(unique(values))
  count <- tabulate(match(values, level), nbins = length(level))
  table <- data.frame(value = level, count = count, percent = 100 * count / sum(count),
                      cumulative_percent = 100 * cumsum(count) / sum(count))
  quantiles <- stats::quantile(values, c(0.5, 0.25, 0.75, 0.9, 0.99), names = FALSE)
  # A field without entries, or papers without a count, have no mean and no maximum.
  some <- length(values) > 0L
  average <- if (some) mean(values) else NA_real_
  largest <- if (some) max(values) else NA_real_
  statistics <- data.frame(measure = c("n", "mean", "sd", "median", "q25", "q75", "p90", "p99", "max"),
                           value = c(length(values), average, stats::sd(values), quantiles, largest),
                           stringsAsFactors = FALSE)
  .bb_result(table, "distribution", what,
             sprintf("%s: %s %s, mean %.2f, median %g, maximum %s", label, format(length(values), big.mark = ","),
                     unit, average, quantiles[1L], format(largest, big.mark = ",")),
             extra = list(tables = list(summary = statistics), unit = unit))
}

# ---- fit_lotka --------------------------------------------------------------

# Every piece of a field, empty ones too, as stringr::str_split() gives them
# (strsplit() drops a trailing empty piece); a missing field is one missing piece.
.bb_pieces <- function(values, sep) {
  values <- as.character(values)
  parts <- .bb_split_values(paste0(values, sep, "\001"), sep)
  row <- rep.int(seq_along(values), parts$size)
  term <- parts$term
  real <- term != "\001"
  row <- row[real]
  term <- term[real]
  term[is.na(values)[row]] <- NA_character_
  list(row = row, term = term)
}

# The Riemann zeta function for a > 1: the first terms summed, the tail by
# the Euler-Maclaurin formula.
# The Kolmogorov-Smirnov distance between the authors counted at each number of papers (`counts[k]` authors
# wrote k papers) and Lotka's law with exponent `beta`: the largest gap between the share of authors with k
# papers or fewer and the share the law gives, P(X <= k) = sum(j^-beta, j = 1..k) / zeta(beta).
.lk_distance <- function(counts, beta) {
  level <- seq_along(counts)
  max(abs(cumsum(counts) / sum(counts) - cumsum(level^-beta) / .bb_zeta(beta)))
}

# The maximum-likelihood exponent of counts by level, without its interval.
.lk_exponent <- function(counts) {
  level <- seq_along(counts)
  authors <- sum(counts)
  log_sum <- sum(counts * log(level))
  stats::optimize(\(a) -authors * log(.bb_zeta(a)) - a * log_sum, interval = c(1.0001, 200), maximum = TRUE)$maximum
}

# The distances of the counts from the inverse-square law and from the law with the fitted exponent, each with
# a p-value by simulation (Clauset, Shalizi & Newman, 2009): `boot` sets of as many authors are drawn from the
# law, and the p-value is the share of them at least as far from the law as the data. For the inverse-square
# law the exponent is given; for the fitted law it is fitted again to each set, as it was to the data. A draw
# beyond 100,000 papers is counted at 100,000. NA p-values with `boot = 0`.
.lk_tests <- function(counts, fitted_beta, boot, seed) {
  two <- .lk_distance(counts, 2)
  fitted <- .lk_distance(counts, fitted_beta)
  if (boot == 0) return(c(two = two, two_p = NA_real_, fitted = fitted, fitted_p = NA_real_))
  authors <- sum(counts)
  # As tna's bootstrap does: what does not change between draws is computed once, and the draws are made and
  # measured together, one column each, not one call each.
  farther <- .bb_seeded(seed, \() {
    c(two = .lk_draws(authors, 2, boot, evaluate = \(x) sum(.lk_distances(x, rep(2, ncol(x$head))) >= two)),
      fitted = .lk_draws(authors, fitted_beta, boot, evaluate = \(x) {
        sum(.lk_distances(x, .lk_exponents(x, fitted_beta)) >= fitted)
      }))
  })
  c(two = two, two_p = (farther[["two"]] + 1) / (boot + 1), fitted = fitted, fitted_p = (farther[["fitted"]] + 1) / (boot + 1))
}

# The sets of the simulation test, all drawn at once: `boot` sets of `authors` authors from Lotka's law with
# exponent `beta`, a number of papers beyond `reach` counted at `reach`. Authors drawn one by one and tabulated
# are a multinomial draw: the counts of the first `head` numbers of papers are drawn together, one column per
# set, and only the few authors beyond them are placed one by one. `head` is a matrix (numbers of papers by
# set); `tail_set` and `tail_level` are the set and the number of papers of each author beyond it.
.lk_draws <- function(authors, beta, boot, reach = 1e5L, head = 1000L, evaluate = NULL) {
  chance <- seq_len(reach)^-beta / .bb_zeta(beta)
  chance[reach] <- max(0, 1 - sum(chance[-reach]))
  tail_chance <- chance[-seq_len(head)]
  beyond <- sum(tail_chance)
  drawn <- stats::rmultinom(boot, authors, c(chance[seq_len(head)], beyond))
  far <- drawn[head + 1L, ]
  cumulative <- if (any(far)) cumsum(tail_chance) / beyond
  batch <- \(at) {
    size <- far[at]
    tail_level <- if (sum(size)) {
      head + pmin(findInterval(stats::runif(sum(size)), cumulative) + 1L, reach - head)
    } else integer()
    list(head = drawn[seq_len(head), at, drop = FALSE], tail_set = rep.int(seq_along(at), size),
         tail_level = tail_level, authors = authors)
  }
  if (is.null(evaluate)) return(batch(seq_len(boot)))
  # Draw all multinomial heads first. Consume the uniform tail draws in
  # their original order, releasing a batch before evaluating the next one.
  part <- floor((cumsum(as.numeric(far) + head) - far - head) / 1500000)
  sum(vapply(split(seq_len(boot), part), \(at) evaluate(batch(at)), numeric(1)))
}

# The zeta function of .bb_zeta() and its first two derivatives, at each exponent of `a` at once.
.lk_zeta_derivatives <- function(a, terms = 2000L) {
  log_k <- log(seq_len(terms - 1L))
  powers <- exp(-outer(log_k, a))
  log_t <- log(terms)
  # The tail of .bb_zeta(): T^(1 - a) / (a - 1) + T^-a / 2 + a T^(-a - 1) / 12, and its derivatives.
  u <- terms^(1 - a)
  v <- terms^(-a - 1)
  w <- terms^-a
  tail_0 <- u / (a - 1) + w / 2 + a * v / 12
  tail_1 <- -log_t * u / (a - 1) - u / (a - 1)^2 - log_t * w / 2 + (v - a * log_t * v) / 12
  tail_2 <- log_t^2 * u / (a - 1) + 2 * log_t * u / (a - 1)^2 + 2 * u / (a - 1)^3 + log_t^2 * w / 2 +
    (-2 * log_t * v + a * log_t^2 * v) / 12
  list(zeta = colSums(powers) + tail_0, first = -colSums(powers * log_k) + tail_1,
       second = colSums(powers * log_k^2) + tail_2)
}

# The maximum-likelihood exponent of every set of .lk_draws() at once, as .lk_exponent() finds it for one. A
# set's exponent depends on the set only through its mean log number of papers: it is the exponent where minus
# the slope of log zeta equals that mean, and minus the slope falls as the exponent rises. So the exponents of
# the two extreme sets are solved exactly, the relation is tabulated between them once, and every set reads its
# exponent from it (a monotone spline, within about 1e-9; optimize() in .lk_exponent() stops near 1e-4).
.lk_exponents <- function(draws, start) {
  boot <- ncol(draws$head)
  log_sum <- colSums(draws$head * log(seq_len(nrow(draws$head)))) +
    .bb_sum_by(log(draws$tail_level), draws$tail_set, boot)
  mean_log <- log_sum / draws$authors
  falling <- \(a) {
    z <- .lk_zeta_derivatives(a)
    -z$first / z$zeta
  }
  # The bounds of .lk_exponent(): an exponent past them is read at the bound.
  solve_one <- \(target) {
    if (falling(200) >= target) return(200)
    if (falling(1.0001) <= target) return(1.0001)
    stats::uniroot(\(a) falling(a) - target, c(1.0001, 200), tol = 1e-13)$root
  }
  ends <- vapply(range(mean_log), solve_one, numeric(1))
  if (abs(ends[1L] - ends[2L]) < 1e-12) return(rep(ends[1L], boot))
  grid <- seq(min(ends), max(ends), length.out = 257L)
  level <- falling(grid)
  stats::splinefun(rev(level), rev(grid), method = "monoH.FC")(mean_log)
}

# The Kolmogorov-Smirnov distance of every set of .lk_draws() from Lotka's law with its own exponent (`beta`,
# one per set), as .lk_distance() measures one set: the largest gap between the share of authors with k papers
# or fewer and the share the law gives, for k up to the largest number drawn. Past `head`, the share of the data
# only steps at the numbers drawn, and between them the gap is largest at an end: it is read at each number drawn
# and just before it.
.lk_distances <- function(draws, beta) {
  head <- nrow(draws$head)
  boot <- ncol(draws$head)
  authors <- draws$authors
  if (all(beta == beta[1L])) {
    zeta <- rep(.lk_zeta_derivatives(beta[1L])$zeta, boot)
    law <- cumsum(exp(-log(seq_len(head)) * beta[1L])) / zeta[1L]
  } else {
    zeta <- .lk_zeta_derivatives(beta)$zeta
    law <- apply(exp(-outer(log(seq_len(head)), beta)), 2L, cumsum) / rep(zeta, each = head)
  }
  data <- apply(draws$head, 2L, cumsum) / authors
  gap <- apply(abs(data - law), 2L, max)
  if (length(draws$tail_level) == 0L) return(gap)
  by <- order(draws$tail_set, draws$tail_level, method = "radix")
  set <- draws$tail_set[by]
  level <- draws$tail_level[by]
  place <- .bb_occurrence(set)
  n <- length(set)
  changed <- set[-1L] != set[-n] | level[-1L] != level[-n]
  first <- c(TRUE, changed)
  last <- c(changed, TRUE)
  # At each number drawn every author with it is counted; just before it, none of them; and the first number
  # past `head` is read when no author is drawn there.
  opens <- !duplicated(set) & level > head + 1L
  point_set <- c(set[last], set[first], set[opens])
  point_level <- c(level[last], level[first] - 1L, rep(head + 1L, sum(opens)))
  point_count <- colSums(draws$head)[point_set] + c(place[last], place[first] - 1L, integer(sum(opens)))
  kept <- point_level > head
  b <- beta[point_set[kept]]
  # The law's share up to k is 1 minus its tail beyond k, by the Euler-Maclaurin terms of .bb_zeta().
  x <- point_level[kept] + 1
  beyond <- x^(1 - b) / (b - 1) + x^-b / 2 + b * x^(-b - 1) / 12
  tail_gap <- abs(point_count[kept] / authors - (1 - beyond / zeta[point_set[kept]]))
  pmax(gap, .bb_extreme_by(tail_gap, point_set[kept], boot, largest = TRUE), na.rm = TRUE)
}

.bb_zeta <- function(a, terms = 2000L) {
  k <- seq_len(terms - 1L)
  sum(k^-a) + terms^(1 - a) / (a - 1) + terms^-a / 2 + a * terms^(-a - 1) / 12
}

#' Fit Lotka's law to the number of papers per author
#'
#' @description
#' Lotka's law describes the distribution of papers over authors:
#' the proportion of authors with \eqn{x} papers is proportional to
#' \eqn{1 / x^\beta}{1 / x^beta}, with \eqn{\beta}{beta} near 2.
#' `authorship_lotka()` estimates the exponent by least squares and by maximum
#' likelihood, and tests the fit of the law by simulation.
#'
#' @section Estimator:
#' With \eqn{f(x)} the observed proportion of authors with \eqn{x} papers, the
#' least-squares estimate (`beta`) is the slope, with reversed sign, of
#' \deqn{\log_{10} f(x) = \log_{10} C - \beta \log_{10} x,}{log10 f(x) = log10 C
#' - beta log10 x,}
#' with one observation for each number of papers that occurs; `constant` is
#' \eqn{C}. This is the regression of `bibliometrix::lotka()`.
#'
#' The maximum-likelihood estimate (`beta_mle`) is based on the discrete power law,
#' \deqn{p(x) = \frac{x^{-\beta}}{\zeta(\beta)}, \qquad x \ge 1,}{p(x) = x^(-beta)
#' / zeta(beta), for x >= 1,}
#' where \eqn{\zeta}{zeta} is the Riemann zeta function. The likelihood is
#' maximised for exponents between 1 and 200. Least squares weights all numbers
#' of papers equally, and maximum likelihood all authors equally.
#'
#' @section Inference:
#' The confidence interval of `beta_mle` is a Wald interval from the curvature of
#' the log-likelihood.
#'
#' The distance between the data and the law is the Kolmogorov-Smirnov statistic,
#' \deqn{KS = \max_k \left| F(k) - \sum_{j=1}^{k} \frac{j^{-\beta}}{\zeta(\beta)}
#' \right|,}{KS = max over k of |F(k) - sum_{j <= k} j^(-beta) / zeta(beta)|,}
#' where \eqn{F(k)} is the observed proportion of authors with at most \eqn{k}
#' papers. It is computed for \eqn{\beta = 2}{beta = 2} (`ks_beta2_statistic`)
#' and for \eqn{\beta}{beta} equal to `beta_mle` (`ks_fitted_statistic`). The
#' p-value is
#' \deqn{P = \frac{1 + b}{1 + B},}{P = (1 + b) / (1 + B),}
#' where \eqn{b} of \eqn{B} samples simulated from the law, each with the observed
#' number of authors, have a distance at least as large as the observed distance.
#' For the fitted law, the exponent is estimated again in each sample. Simulated
#' values above 100,000 papers are set to 100,000.
#'
#' @section Interpretation:
#' A larger exponent corresponds to a larger proportion of authors with one paper.
#' Under the law with \eqn{\beta = 2}{beta = 2}, 61% of the authors have one
#' paper. A small p-value indicates a departure from the law. With many authors, a
#' small distance can be statistically significant.
#'
#' @section Assumptions:
#' * Names are compared as written: a difference in case or spacing gives two
#'   authors.
#' * Missing author fields together count as one author, and empty names, also
#'   after a final separator, as another.
#' * The exponent decreases with the length of the period; exponents of periods
#'   of different length are not comparable.
#'
#' @inheritParams keyword_descriptives
#' @param conf_level Confidence level of the interval of `beta_mle`, between 0
#'   and 1. Default 0.95.
#' @param boot Number of simulated samples \eqn{B} for the p-values; a
#'   non-negative integer. Default 1000; 0 omits the p-values.
#' @param seed Seed of the simulation; a non-negative integer, or `NULL` for a
#'   seed drawn from the random state of the session (reproduced by
#'   [set.seed()] before the call). Default `NULL`. With a seed, the random
#'   state of the session is unchanged.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return A `scientometrics_result` with two tables.
#'
#'   `get_results(x, "lotka")`, one row per number of papers that occurs:
#'   * `papers_written`: number of papers \eqn{x};
#'   * `authors`, `proportion`: number and proportion of authors with \eqn{x}
#'     papers;
#'   * `theoretical`, `fitted`: proportions under the law with
#'     \eqn{\beta = 2}{beta = 2} and with the least-squares estimate, rescaled to
#'     a sum of 1 over the rows.
#'
#'   `get_results(x, "fit")`, one row per statistic, with the columns `measure`
#'   and `value`:
#'   * `beta`, `constant`, `r_squared`: least-squares estimates and coefficient of
#'     determination;
#'   * `ks_beta2_statistic`, `ks_beta2_p_value`: distance and p-value for
#'     \eqn{\beta = 2}{beta = 2};
#'   * `ks_fitted_statistic`, `ks_fitted_p_value`: distance and p-value for
#'     `beta_mle`;
#'   * `beta_mle`, `beta_mle_low`, `beta_mle_high`: maximum-likelihood estimate
#'     and confidence interval.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the function returns the
#' stored tables without computation. Arguments that change the analysis, such as
#' `span` or `boot`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no `authors` column; no
#'   paper in `span`; the same number of papers for all authors.
#' * Warning `scientometrics_no_converge`: no maximum of the likelihood between 1
#'   and 200; the confidence limits are `NA`.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P")
#' )
#' # KIM J wrote 4 papers, LEE A 2, and PARK S, CHO M and RAO P 1 each.
#' law <- authorship_lotka(papers)
#' law
#' @seealso [keyword_distribution()] for the distribution of papers per author;
#'   [source_bradford()] for the distribution of papers over sources.
#' @export
authorship_lotka <- function(data, sep = ";", conf_level = 0.95, span = NULL, boot = 1000, seed = NULL) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "lotka", NULL, match.call(), alone = "lotka"))
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  .bb_one_string(sep, "sep")
  .bb_needs(data, "AU")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  .bb_whole(boot, "boot", least = 0)
  if (!is.null(seed)) .bb_whole(seed, "seed", least = 0)
  author <- .bb_on_unique(.bb_pieces(data$AU, sep)$term, trimws)
  written <- tabulate(match(author, unique(author)))
  level <- sort(unique(written))
  if (length(level) < 2L) .bad_input("Lotka's law needs authors with different numbers of papers")
  authors <- tabulate(match(written, level), nbins = length(level))
  proportion <- authors / sum(authors)
  line <- stats::lm(log10(proportion) ~ log10(level))
  intercept <- unname(stats::coef(line)[1L])
  # The exponent of the law is the slope with its sign turned: a slope that rises gives a negative exponent, and
  # the fitted curve rises with it. It is not made positive.
  beta <- -unname(stats::coef(line)[2L])
  theoretical <- 10^(intercept - 2 * log10(level))
  fitted <- 10^(intercept - beta * log10(level))
  table <- data.frame(papers_written = level, authors = authors, proportion = proportion,
                      theoretical = theoretical / sum(theoretical), fitted = fitted / sum(fitted))
  mle <- .bb_power_law(written, conf_level)
  tested <- .lk_tests(tabulate(written), mle[["estimate"]], boot, seed)
  # One row per statistic: the interval of the maximum-likelihood exponent is two rows of its own, since no
  # other statistic of the table has one.
  fit <- data.frame(
    measure = c("beta", "constant", "r_squared", "ks_beta2_statistic", "ks_beta2_p_value", "ks_fitted_statistic",
                "ks_fitted_p_value", "beta_mle", "beta_mle_low", "beta_mle_high"),
    value = c(beta, 10^intercept, summary(line)$r.squared, tested[["two"]], tested[["two_p"]],
              tested[["fitted"]], tested[["fitted_p"]], mle[["estimate"]], mle[["low"]], mle[["high"]]),
    stringsAsFactors = FALSE)
  .bb_result(table, "lotka", "authors",
             sprintf("Lotka's law: %s authors; beta %.3f (regression), %.3f (maximum likelihood)",
                     format(sum(authors), big.mark = ","), beta, mle[["estimate"]]),
             extra = list(tables = list(fit = fit)))
}

# The maximum-likelihood exponent of a discrete power law on counts of 1 or
# more, p(x) = x^-a / zeta(a), with a Wald interval from the curvature.
.bb_power_law <- function(counts, conf_level) {
  n <- length(counts)
  log_sum <- sum(log(counts))
  log_likelihood <- \(a) -n * log(.bb_zeta(a)) - a * log_sum
  # Up to 200: when nearly every author has one paper the exponent passes 20
  # (it is about log2(authors) when a single author has two).
  best <- stats::optimize(log_likelihood, interval = c(1.0001, 200), maximum = TRUE, tol = 1e-10)
  estimate <- best$maximum
  step <- 1e-3
  curvature <- (log_likelihood(estimate + step) - 2 * best$objective + log_likelihood(estimate - step)) / step^2
  if (estimate > 199.9 || !is.finite(curvature) || curvature >= 0) {
    warning(warningCondition("the maximum-likelihood exponent of Lotka's law did not settle inside (1, 200)",
                             class = "scientometrics_no_converge", call = NULL))
    return(c(estimate = estimate, low = NA_real_, high = NA_real_))
  }
  half <- stats::qnorm(1 - (1 - conf_level) / 2) / sqrt(-curvature)
  c(estimate = estimate, low = estimate - half, high = estimate + half)
}

# ---- fit_bradford -----------------------------------------------------------

#' Fit Bradford's law to the papers per source
#'
#' @description
#' Bradford's law describes the scattering of papers over
#' sources. `source_bradford()` ranks the sources by number of papers, divides
#' them into three zones with about one third of the papers each, and fits the
#' graphical form of the law. Zone 1 is the core of the field. The zones are
#' those of `bibliometrix::bradford()`.
#'
#' @section Estimator:
#' According to the law, the numbers of sources in the zones follow
#' \deqn{n_1 : n_2 : n_3 = 1 : k : k^2.}{n_1 : n_2 : n_3 = 1 : k : k^2.}
#' The Bradford multiplier \eqn{k} is estimated as the mean of
#' \eqn{n_2 / n_1}{n_2 / n_1} and \eqn{n_3 / n_2}{n_3 / n_2}.
#'
#' In the graphical form, the cumulative number of papers \eqn{R(r)} of the
#' \eqn{r} most productive sources increases with the logarithm of the rank,
#' \deqn{R(r) = a + b \ln r,}{R(r) = a + b ln r,}
#' with \eqn{a} and \eqn{b} estimated by least squares.
#'
#' @section Classification:
#' Zone 1 ends with the first source at which the cumulative number of papers
#' exceeds one third of the total, and zone 2 with the first source at which it
#' exceeds two thirds. If zone 1 contains more than two thirds of the papers, zone
#' 2 is empty. Sources with equal numbers of papers are ranked in alphabetical
#' order.
#'
#' @section Interpretation:
#' A larger multiplier corresponds to a smaller proportion of the sources in the
#' core. `max_distance` is the maximum absolute difference, over ranks,
#' between the observed and the fitted cumulative proportions of papers, with
#' fitted values truncated to the range 0 to 1. The distance is descriptive: its
#' distribution under the law is unknown, and no p-value is given.
#'
#' @section Assumptions:
#' * Papers without a source are excluded. Names that differ only in case are
#'   one source.
#'
#' @inheritParams keyword_descriptives
#' @param n Number of sources in the table `sources`, most papers first; a
#'   positive integer, `Inf` or `"all"`. Default 20. The zones, the fit and the
#'   figure include all sources.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return A `scientometrics_result` with three tables.
#'
#'   `get_results(x, "sources")`, one row per source, most papers first:
#'   * `source`, `rank`: the source and its rank;
#'   * `papers`, `cumulative_papers`: number and cumulative number of papers;
#'   * `zone`: `"Zone 1"`, `"Zone 2"` or `"Zone 3"`.
#'
#'   `get_results(x, "zones")`, one row per zone:
#'   * `zone`: the zone;
#'   * `sources`, `percent_sources`: number and percentage of sources;
#'   * `papers`, `percent_papers`: number and percentage of papers.
#'
#'   `get_results(x, "fit")`, one row per statistic, with the columns `measure`
#'   and `value`:
#'   * `intercept`, `slope`, `r_squared`: \eqn{a}, \eqn{b} and the coefficient of
#'     determination;
#'   * `multiplier`: \eqn{k}; `NA` when a zone is empty;
#'   * `max_distance`: maximum distance.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the function returns the
#' stored tables without computation; `n` has no effect. Arguments that change the
#' analysis, such as `span`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no `journal` (`SO`)
#'   column; no paper in `span`; fewer than two sources.
#'
#' @examples
#' papers <- data.frame(SO = c(rep("JOURNAL A", 6), rep("JOURNAL B", 3),
#'                             "JOURNAL C", "JOURNAL D", "JOURNAL E"))
#' # 12 papers: JOURNAL A holds 6, past a third, so it alone is the core.
#' core <- source_bradford(papers)
#' core
#' @seealso [source_descriptives()] for the ranking of the sources;
#'   [source_concentration()] for measures of concentration;
#'   [authorship_lotka()] for the distribution of papers over authors.
#' @export
source_bradford <- function(data, n = 20, span = NULL) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "bradford", NULL, match.call(), alone = "bradford"))
  n <- .bb_n(n)
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  .bb_needs(data, "SO")
  # An empty name is no source.
  written <- as.character(data$SO)
  counted <- .bb_count(written[.bb_cell_filled(data$SO)])
  sources <- length(counted$name)
  if (sources < 2L) .bad_input("Bradford's law needs at least two sources")
  papers <- as.numeric(counted$papers)
  total <- sum(papers)
  held <- cumsum(papers)
  place <- seq_len(sources)
  line <- stats::lm(held ~ log(place))
  first_end <- min(sum(held <= total / 3) + 1L, sources)
  second_end <- min(sum(held <= 2 * total / 3) + 1L, sources)
  zone <- rep("Zone 3", sources)
  zone[seq_len(first_end)] <- "Zone 1"
  # Zone 2 only where it has sources of its own: when the core already holds
  # two thirds of the papers, bibliometrix 5.5.0 writes "Zone 2" over the core.
  if (second_end > first_end) zone[seq(first_end + 1L, second_end)] <- "Zone 2"
  table <- data.frame(source = counted$name, rank = place, papers = papers, cumulative_papers = held, zone = zone,
                      stringsAsFactors = FALSE)
  zone_names <- c("Zone 1", "Zone 2", "Zone 3")
  in_zone <- tabulate(match(zone, zone_names), nbins = 3L)
  papers_in <- .bb_sum_by(papers, match(zone, zone_names), 3L)
  zones <- data.frame(zone = zone_names, sources = in_zone, percent_sources = 100 * in_zone / sources,
                      papers = papers_in, percent_papers = 100 * papers_in / total, stringsAsFactors = FALSE)
  multiplier <- if (all(in_zone > 0L)) (in_zone[2L] / in_zone[1L] + in_zone[3L] / in_zone[2L]) / 2 else NA_real_
  # The largest gap between the cumulative share of the papers the sources hold and the share the fitted line
  # gives them, at the same rank. It is a distance, not a test: the ranks are made from the data, and no
  # distribution of this gap under the law is known, so no p-value is given.
  expected <- pmin(pmax(unname(stats::fitted(line)) / total, 0), 1)
  fit <- data.frame(measure = c("intercept", "slope", "r_squared", "multiplier", "max_distance"),
                    value = c(unname(stats::coef(line)), summary(line)$r.squared, multiplier,
                              max(abs(held / total - expected))),
                    stringsAsFactors = FALSE)
  # The zones and the fit are those of every source; `n` only says how many sources the table lists. The
  # curve of the figure is that of every source too.
  curve <- data.frame(rank = place, cumulative_papers = held, fitted = unname(stats::fitted(line)))
  .bb_result(.bb_head(table, n), "bradford", "sources",
             sprintf("Bradford's law: %s sources; the core is %s (%.1f%%) with %.1f%% of the papers",
                     format(sources, big.mark = ","), format(in_zone[1L], big.mark = ","),
                     100 * in_zone[1L] / sources, 100 * papers_in[1L] / total),
             extra = list(tables = list(zones = zones, fit = fit), curve = curve), ranking = TRUE)
}

# ---- hindex -------------------------------------------------------------

#' Compute the h-index and related indices of authors and sources
#'
#' @description
#' The h-index is the largest number \eqn{h} of papers with at least \eqn{h}
#' citations each. `author_hindex()` computes the h-index of each
#' author from the papers and citations in the data, with the g-, m- and
#' i10-index and the fractional h-index. `source_hindex()` computes the same
#' indices for sources, without the fractional h-index.
#'
#' @section Estimator:
#' With the papers of an author or source sorted by decreasing citations and
#' \eqn{c_r}{c_r} the citations of the paper of rank \eqn{r}:
#' * `h_index`:
#'   \deqn{h = \max \{ r : c_r \ge r \}.}{h = max{r : c_r >= r}.}
#' * `g_index`, at most the number of papers:
#'   \deqn{g = \max \left\{ r : \sum_{s=1}^{r} c_s \ge r^2 \right\}.}{g =
#'   max{r : c_1 + ... + c_r >= r^2}.}
#' * `m_index`: \eqn{h / (Y - t_1 + 1)}{h / (Y - t_1 + 1)}, with
#'   \eqn{Y} the `current_year` and \eqn{t_1}{t_1} the year of the first paper in
#'   the data.
#' * `i10_index`: number of papers with at least 10 citations.
#' * `h_frac`: the h-index of the citations of each paper
#'   divided by the number of authors.
#'
#' @section Interpretation:
#' The indices cover the papers in the data only. In a corpus on one topic they
#' describe the impact within the topic, not over a career. All authors of a paper
#' receive the same citations in the h-, g-, m- and i10-index; `position`
#' restricts the indices to one position on the byline.
#'
#' @section Assumptions:
#' * Papers without a citation count are excluded.
#' * Names are compared without regard to case and spacing, and author names
#'   also without regard to commas. An author named twice on a paper counts
#'   once.
#'
#' @inheritParams keyword_descriptives
#' @param n Number of authors or sources returned, highest h-index first; a
#'   positive integer, `Inf` or `"all"`. Default 20.
#' @param current_year Last year \eqn{Y} of the m-index; an integer. Default: the
#'   current calendar year.
#' @param gender Gender of the authors returned; authors only. Genders are read
#'   from the `gender` column of [gender_infer()]. Default `NULL`, all authors.
#'   * `"female"`, `"male"`: women or men only;
#'   * `"compared"`: all authors, with a column `gender` and a table `gender`.
#' @param position Position on the byline of the papers included; authors only.
#'   Default `NULL`, all papers.
#'   * `"first"`, `"middle"`, `"last"`: multi-authored papers with the author in
#'     that position;
#'   * `"sole"`: single-authored papers;
#'   * `"lead"`: papers as first or sole author;
#'   * `"compared"`: all papers, with a table `position`.
#'
#' @return A `scientometrics_result`. With `every`, the tables have a first column
#'   `period`.
#'
#'   `get_results(x, "hindex")`, one row per author or source, ordered by
#'   `h_index`, `g_index`, `citations` and `name`:
#'   * `name`: the author or source;
#'   * `h_index`, `h_frac`, `g_index`, `m_index`, `i10_index`: the indices;
#'     `h_frac` for authors only. `m_index` is `NA` without `first_year` and for a
#'     first paper after `current_year`;
#'   * `citations`, `papers`: total citations and number of papers;
#'   * `first_year`: year of the first paper; `NA` when a paper has no year;
#'   * `gender`: `"female"`, `"male"` or `"unassigned"`, with `gender =
#'     "compared"`.
#'
#'   `get_results(x, "gender")`, with `gender = "compared"`, one row per gender,
#'   over all authors:
#'   * `gender`, `authors`: gender and number of authors;
#'   * `papers_per_author`, `citations_per_author`: means per author;
#'   * `citations_per_paper`: sum of the citations divided by the sum of the
#'     papers of the authors;
#'   * `mean_h_index`, `median_h_index`, `mean_h_frac`, `median_h_frac`: mean and
#'     median of the two indices.
#'
#'   `get_results(x, "position")`, with `position = "compared"`, one row per
#'   author returned and position held (`"first"`, `"last"`, `"middle"`,
#'   `"sole"`):
#'   * `name`, `position`: author and position;
#'   * `papers`, `citations`, `h_index`, `h_frac`, `i10_index`: the values over
#'     the papers in that position;
#'   * `percent_papers`, `percent_citations`: percentage of the papers and
#'     citations of the author; `percent_citations` is `NA` without citations.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the functions return the
#' stored table without computation; `n` shortens the table. Arguments that change the
#' analysis, such as `span` or `position`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no name, citation or year
#'   column; no paper in `span`; `gender` or `position` for sources; `gender`
#'   without a `gender` column; no author of the `gender` or in the `position`.
#' * Message: number of entries excluded by `remove`, and the values not found;
#'   number of papers without one gender per author.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
#'   TC = c(10, 3, 5, 0),
#'   PY = c(2020, 2021, 2021, 2022)
#' )
#' # KIM J: papers cited 10, 5 and 3 times, so h = 3; first paper in 2020.
#' author_hindex(papers, current_year = 2026)
#' source_hindex(papers, current_year = 2026)
#' @seealso [citation_ranking()] for the most cited papers;
#'   [author_positions()] for the positions on the byline; [authorship_order()]
#'   for the order of names.
#' @name author_hindex
#' @usage NULL
.hindex <- function(data, what = c("authors", "sources"), n = 20, sep = ";",
                          current_year = as.numeric(format(Sys.Date(), "%Y")), span = NULL, every = NULL,
                          remove = NULL, gender = NULL, position = NULL) {
  what <- .bb_arg(what)
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "hindex", what, match.call(), n = if (!missing(n)) n))
  if (!is.null(gender) && what != "authors") .bad_input("`gender` is for the authors")
  remove <- .bb_remove_list(remove)
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  if (!is.null(every)) {
    if (!is.null(remove)) .bb_table(data, what, NULL, sep, remove, "hindex")
    return(.bb_every(data, every, \(piece) .hindex(piece, what = what, n = n, sep = sep, current_year = current_year,
                                                         remove = .bb_remove_quiet(remove), gender = gender,
                                                         position = position)))
  }
  n <- .bb_n(n)
  .bb_one_string(sep, "sep")
  .bb_whole(current_year, "current_year")
  .bb_needs(data, c("TC", "PY", if (what == "authors") "AU" else "SO"))
  cited <- .bb_number(data$TC)
  rows <- which(!is.na(cited))
  if (what == "authors") {
    names_written <- gsub("\\s+", " ", gsub(",", " ", as.character(data$AU)[rows], fixed = TRUE))
    parts <- .bb_split_values(names_written, sep)
    row <- rep.int(rows, parts$size)
    # Capitals do not make another author or source, as in the other counts.
    term <- .bb_one_spelling(.bb_on_unique(parts$term, trimws))
    rm(parts, names_written)
    # The byline is its authors, each once: a blank entry is no author, and an author written twice on a paper
    # has that paper once and is one author of its team. Read before `remove`, which does not make a team smaller.
    codes <- match(term, unique(term))
    written <- !is.na(term) & nzchar(term) & .bb_first_pairs(row, codes, max(codes, 0L))
    rm(codes)
    row <- row[written]
    term <- term[written]
    authors_of <- tabulate(row, nbins = nrow(data))
    team <- authors_of[row]
    place <- sequence(authors_of[authors_of > 0L])
  } else {
    row <- rows
    term <- .bb_one_spelling(as.character(data$SO)[rows])
    team <- NULL
    place <- NULL
  }
  known <- !is.na(term) & nzchar(.bb_on_unique(term, trimws))
  # An author is written here without the comma: a value to leave out is read the same way.
  if (!is.null(remove)) {
    plain <- gsub("\\s+", " ", gsub(",", " ", remove, fixed = TRUE))
    attributes(plain) <- attributes(remove)
    known <- known & !.bb_removed(term, plain, "plain", what, "hindex")
  }
  row <- row[known]
  term <- term[known]
  team <- team[known]
  position <- .bb_position_arg(position, what)
  all_years <- .bb_number(data$PY)
  if (!is.null(position) && position != "compared") {
    # One place on the byline alone: the indices of the papers the author holds that place on.
    held <- .bb_in_position(position, place[known], team)
    if (!any(held)) .bad_input(sprintf("no author is %s author of a paper", position))
    row <- row[held]
    term <- term[held]
    team <- team[held]
  }
  table <- .bb_indices(row, term, team, cited, all_years, current_year, what == "authors")
  table <- table[order(-table$h_index, -table$g_index, -table$citations, table$name, method = "radix"), ]
  compared <- NULL
  gender <- .gd_arg(gender)
  if (!is.null(gender)) {
    # The authors are written here without the comma, so the genders are looked up without it too.
    by_name <- .gd_map(data, sep)
    names(by_name) <- .rp_key(gsub(",", " ", names(by_name), fixed = TRUE))
    table$gender <- .gd_groups(by_name[!duplicated(names(by_name))], table$name)
  }
  if (.gd_one(gender)) {
    table <- table[table$gender == gender, setdiff(names(table), "gender"), drop = FALSE]
    if (nrow(table) == 0L) .bad_input(sprintf("no author is %s in `gender`", gender))
  }
  if (identical(gender, "compared")) {
    # Women and men side by side: over all the authors of each, not the first `n`.
    compared <- .gd_by(table$gender, \(inside) {
      of <- table[inside, , drop = FALSE]
      data.frame(authors = nrow(of), papers_per_author = mean(of$papers), citations_per_author = mean(of$citations),
                 citations_per_paper = sum(of$citations) / sum(of$papers), mean_h_index = mean(of$h_index),
                 median_h_index = stats::median(of$h_index), mean_h_frac = mean(of$h_frac),
                 median_h_frac = stats::median(of$h_frac), stringsAsFactors = FALSE)
    })
  }
  shown <- .bb_head(table, n)
  by_position <- NULL
  if (identical(position, "compared")) {
    # The authors shown, with their indices on the papers of each place: the four places are all their papers.
    places <- c("first", "last", "middle", "sole")
    by_position <- do.call(rbind, lapply(places, \(which) {
      held <- .bb_in_position(which, place[known], team)
      if (!any(held)) return(NULL)
      of <- .bb_indices(row[held], term[held], team[held], cited, all_years, current_year, TRUE)
      of <- of[match(shown$name, of$name, nomatch = 0L), c("name", "papers", "citations", "h_index", "h_frac", "i10_index")]
      cbind(of["name"], position = rep(which, nrow(of)), of[-1L], stringsAsFactors = FALSE)
    }))
    by_position$percent_papers <- 100 * by_position$papers / shown$papers[match(by_position$name, shown$name)]
    all_citations <- shown$citations[match(by_position$name, shown$name)]
    # An author without a citation has no share of them to give.
    by_position$percent_citations <- ifelse(all_citations > 0, 100 * by_position$citations / all_citations, NA_real_)
    by_position <- by_position[order(match(by_position$name, shown$name), match(by_position$position, places)), ]
    rownames(by_position) <- NULL
  }
  .bb_result(shown, "hindex", what,
             sprintf("h-index of %s%s: %s of %s", what,
                     if (is.null(position) || position == "compared") "" else sprintf(", as %s author", position),
                     format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ",")),
             list(tables = list(gender = compared, position = by_position)), ranking = TRUE)
}

# ---- collaboration ------------------------------------------------------

#' Measure co-authorship by year
#'
#' @description
#' `authorship_collaboration()` computes five indicators of co-authorship for the
#' whole corpus and for each publication year: the mean number of authors per
#' paper, the degree of collaboration, the collaboration
#' index, the collaborative coefficient and the modified
#' collaborative coefficient.
#'
#' @section Estimator:
#' Let \eqn{N} be the number of papers with at least one author, \eqn{N_m}{N_m} of
#' them with several authors, \eqn{a_i}{a_i} the number of authors of paper
#' \eqn{i}, \eqn{A} the number of distinct authors, and \eqn{A_s}{A_s} the number
#' of distinct authors of single-authored papers.
#' * `authors_per_paper`: the mean of \eqn{a_i}{a_i}.
#' * `degree_of_collaboration`: \eqn{DC = N_m / N}{DC = N_m / N}.
#' * `collaboration_index`: \eqn{CI = (A - A_s) / N_m}{CI = (A - A_s) / N_m}, as in
#'   the bibliometrix `summary()`. Authors with single-authored and multi-authored
#'   papers are excluded from \eqn{A - A_s}{A - A_s}.
#' * `collaboration_coefficient`:
#'   \deqn{CC = 1 - \frac{1}{N} \sum_{i=1}^{N} \frac{1}{a_i}.}{CC = 1 - sum(1 / a_i) / N.}
#' * `modified_coefficient`:
#'   \deqn{MCC = \frac{A}{A - 1} \, CC.}{MCC = CC A / (A - 1).}
#'
#' @section Interpretation:
#' The degree of collaboration ranges from 0, single-authored papers only, to 1,
#' multi-authored papers only. The collaborative coefficient is 0 when all papers
#' have one author and approaches 1 as the number of authors per paper increases.
#' The modified coefficient is 1 when every author is on every paper.
#'
#' @section Assumptions:
#' * Papers without a year are included in the row of the whole corpus only.
#' * Names are compared as written: a difference in case gives two authors.
#'
#' @inheritParams keyword_descriptives
#' @param year Column of publication years. Default `"PY"`, which also finds the
#'   column `year`. With `NULL` or without the column, the table has the row of
#'   the whole corpus only.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return A `scientometrics_result` with one table.
#'
#'   `get_results(x, "collaboration")`, one row for the whole corpus and one per
#'   year with papers:
#'   * `period`: `"all"` or the year;
#'   * `papers`, `single_authored`, `multi_authored`: number of papers with
#'     authors, with one author and with several;
#'   * `authors`: number of distinct authors;
#'   * `authors_per_paper`, `degree_of_collaboration`, `collaboration_index`,
#'     `collaboration_coefficient`, `modified_coefficient`: the indicators.
#'     `collaboration_index` is `NA` without multi-authored papers, and
#'     `modified_coefficient` with one distinct author.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the function returns the
#' stored table without computation. Arguments that change the analysis, such as
#' `span`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no `authors` column; no
#'   paper in `span`; no paper with an author.
#' * Message: number of papers without authors.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   PY = c(2020, 2020, 2021, 2021)
#' )
#' # Two of the four papers have more than one author: a degree of 0.5.
#' authorship_collaboration(papers)
#' @seealso [authorship_trends()] for tests of trend; [author_dominance()] for the
#'   first authors of multi-authored papers; [country_collaboration()] for
#'   collaboration between countries.
#' @export
authorship_collaboration <- function(data, year = "PY", sep = ";", span = NULL) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "collaboration", NULL, match.call(), alone = "collaboration"))
  data <- .bb_check(data)
  data <- .bb_span(data, span, year)
  .bb_one_string(sep, "sep")
  .bb_needs(data, "AU")
  tokens <- .bb_tokens(data, "authors", NULL, sep)
  # A missing author list is no author, not one (bibliometrix counts it as one in its main information).
  size <- tokens$per_paper
  # Every measure of collaboration is a share of the papers with authors: without one there is none to give.
  if (all(size == 0L)) .bad_input("no paper has an author")
  if (any(size == 0L)) message(sprintf("authorship_collaboration: %d papers without authors are left out", sum(size == 0L)))
  years <- if (!is.null(year) && year %in% names(data)) .bb_near_years(data[[year]]) else rep(NA_real_, nrow(data))
  periods <- sort(unique(years[!is.na(years) & size > 0L]))
  # Every year read at once, the authors as numbers: no pass over all the papers and their authors per year.
  # `period` is the year of each paper among `periods` (NA for a paper without a year or without authors).
  period <- match(years, periods)
  period[size == 0L] <- NA_integer_
  author <- match(tokens$term, unique(tokens$term))
  solo <- which(size == 1L)
  lead <- match(tokens$first[solo], unique(tokens$first[solo]))
  # The distinct authors (and first authors of papers by one author) of each year.
  distinct_by <- \(group, code) {
    dated <- !is.na(group)
    group <- group[dated]
    code <- code[dated]
    tabulate(group[.bb_first_pairs(group, code, max(code, 0L))], nbins = length(periods))
  }
  authors_by <- distinct_by(period[tokens$row], author)
  solo_leads_by <- distinct_by(period[solo], lead)
  teams_by <- split(size[!is.na(period)], factor(period[!is.na(period)], levels = seq_along(periods)))
  # `team` holds the number of authors of each paper with authors, in the order of the papers.
  one <- \(label, team, authors, solo_leads) {
    papers <- length(team)
    multi <- sum(team > 1L)
    coefficient <- 1 - mean(1 / team)
    data.frame(period = label, papers = papers, single_authored = papers - multi, multi_authored = multi,
               authors = authors, authors_per_paper = mean(team),
               degree_of_collaboration = multi / papers,
               collaboration_index = if (multi > 0L) (authors - solo_leads) / multi else NA_real_,
               collaboration_coefficient = coefficient,
               modified_coefficient = if (authors > 1L) coefficient * authors / (authors - 1) else NA_real_,
               stringsAsFactors = FALSE)
  }
  # Each year formatted alone, as a label of its own: format() of them all would pad them to one width.
  by_year <- Map(one, vapply(periods, format, character(1)), teams_by, authors_by, solo_leads_by)
  table <- do.call(rbind, c(list(one("all", size[size > 0L], max(author, 0L), max(lead, 0L))), unname(by_year)))
  .bb_result(table, "collaboration", "authors",
             sprintf("Collaboration: %.1f%% of %s papers multi-authored, %.2f authors per paper",
                     100 * table$degree_of_collaboration[1L], format(table$papers[1L], big.mark = ","),
                     table$authors_per_paper[1L]))
}

# ---- growth -------------------------------------------------------------

# The papers of each year from the first to the last, years without papers included.
.bb_per_year <- function(years) {
  years <- years[!is.na(years)]
  if (length(years) == 0L) return(integer())
  period <- seq(min(years), max(years))
  tabulate(match(years, period), nbins = length(period))
}

# The average annual growth rate from the papers of consecutive years: the
# mean of the year-to-year percentage changes, over every pair whose first
# year has papers (a change from no papers has no percentage). `low` and
# `high` are the t interval of that mean.
.bb_average_growth <- function(papers, conf_level = 0.95, period = seq_along(papers)) {
  none <- c(value = NA_real_, low = NA_real_, high = NA_real_, changes = 0)
  if (length(papers) < 2L) return(none)
  earlier <- papers[-length(papers)]
  # From one year to the next: across a dropped year there is no such change.
  change <- (100 * (papers[-1L] / earlier - 1))[earlier > 0L & diff(period) == 1]
  if (length(change) == 0L) return(none)
  reach <- if (length(change) > 1L) {
    stats::qt(1 - (1 - conf_level) / 2, df = length(change) - 1L) * stats::sd(change) / sqrt(length(change))
  } else {
    NA_real_
  }
  c(value = mean(change), low = mean(change) - reach, high = mean(change) + reach, changes = length(change))
}

#' Estimate the growth rate and doubling time of a field
#'
#' @description
#' Growth is the annual rate of increase in the number of papers.
#' `field_growth()` estimates the growth rate and the doubling time with a
#' quasi-Poisson regression of the number of papers on the year, with confidence
#' intervals. Both are established measures of the growth of a literature. The compound and the average annual growth rate are
#' given for comparison.
#'
#' @section Estimator:
#' \deqn{\log E(n_t) = a + b t, \qquad r = 100 (e^b - 1), \qquad T_2 = \frac{\ln
#' 2}{b},}{log E(n_t) = a + b t, r = 100 (exp(b) - 1), T2 = ln(2) / b,}
#' where \eqn{n_t}{n_t} is the number of papers in year \eqn{t}, \eqn{r} the
#' growth rate in percent per year (`growth_percent_per_year`) and
#' \eqn{T_2}{T2} the doubling time in years (`doubling_time_years`), infinite for
#' \eqn{b \le 0}{b <= 0}. All years from the first to the last are included, with
#' 0 for years without papers. The variance is proportional to the mean, with an
#' estimated dispersion.
#'
#' Two further rates are computed:
#' * `cagr_percent`, the compound annual growth rate between the first year
#'   \eqn{f} and the last year \eqn{l} with papers, as in the bibliometrix
#'   `summary()`, rounded to two decimals:
#'   \deqn{100 \left[ (n_l / n_f)^{1 / (l - f)} - 1 \right].}{100 ((n_l / n_f)^(1 / (l - f)) - 1).}
#' * `average_growth_percent`, the mean of the annual changes
#'   \eqn{100 (n_t / n_{t-1} - 1)}{100 (n_t / n_(t-1) - 1)}, over consecutive
#'   years of which the first has papers.
#'
#' @section Inference:
#' The confidence limits of \eqn{r} and \eqn{T_2}{T2} are transformed from
#' \eqn{b \pm t_{T - 2} \, SE(b)}{b +/- t(T - 2) SE(b)}, with \eqn{T} the number of
#' years. The interval of `average_growth_percent` is the t interval of the mean
#' of the annual changes. `cagr_percent` has no interval.
#'
#' @section Interpretation:
#' A rate of 10 is an increase of 10% per year, with a doubling time of 7.3 years.
#' A doubling time with an infinite upper limit is compatible with no growth. The
#' compound rate depends on the first and the last year alone, and the average
#' rate is unstable when a year has few papers. A dispersion of 1 corresponds to
#' Poisson variation; a large value indicates a poor fit of a single rate.
#'
#' @section Assumptions:
#' * The intervals assume a constant growth rate and independent annual numbers
#'   of papers.
#' * An incomplete last year lowers the rate; `drop_last` or `drop` excludes it.
#'   A year excluded by `drop` is absent from the fit.
#'
#' @inheritParams field_periods
#' @inheritParams keyword_descriptives
#' @param year Column of publication years. Default `"PY"`, which also finds the
#'   column `year`.
#' @param drop_last Whether to exclude the last year. Default `FALSE`.
#' @param conf_level Confidence level of the intervals, between 0 and 1. Default
#'   0.95.
#' @param plot Whether to draw the figure as well: `FALSE` (default) or `TRUE`.
#'
#' @return A `scientometrics_result` with `growth` and `fitted`. A positive
#'   burn-in adds a `burn_in` table with the reporting window.
#'
#'   `get_results(x, "growth")`, one row per measure:
#'   * `measure`: `years` and `papers` (the numbers in the analysis),
#'     `growth_percent_per_year`, `doubling_time_years`, `cagr_percent`,
#'     `average_growth_percent` and `dispersion`;
#'   * `value`: the estimate;
#'   * `conf_low`, `conf_high`: confidence limits; `NA` for measures without an
#'     interval;
#'   * `note`: the data on which the measure is based.
#'
#'   With `get_results(x, "growth", combined = FALSE)`, `Summary` contains
#'   the years, papers, compound growth and dispersion without interval
#'   columns. `Estimates` contains fitted growth, doubling time and mean
#'   annual change with confidence limits. The mean needs at least one
#'   eligible change and its interval needs at least two.
#'
#'   `get_results(x, "fitted")`, one row per year:
#'   * `year`, `papers`: year and observed number of papers;
#'   * `fitted`: expected number of papers.
#'
#' @section Stored results:
#' With a result of [data_descriptives()] as `data`, the function returns the
#' stored tables without computation. Arguments that change the analysis, such as
#' `span` or `drop_last`, raise an error.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no year column; no valid
#'   year; no paper in `span`; fewer than three years; papers in fewer than two
#'   years.
#' * Warning `scientometrics_no_converge`: no convergence of the regression.
#' * Message: number of papers with a fractional year, which are excluded.
#'
#' @examples
#' papers <- data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))
#' grown <- field_growth(papers)
#' grown
#' parts <- get_results(grown, "growth", combined = FALSE)
#' names(parts)
#' later <- field_growth(papers, burn_in = "10%")
#' get_results(later, "burn_in")
#' @seealso [field_sensitivity()] to compare starting years,
#'   [field_production()] for the number of papers per year,
#'   [field_lifecycle()] for a logistic model of growth; [field_trends()] for tests
#'   of trend.
#' @export
field_growth <- function(data, year = "PY", drop_last = FALSE, conf_level = 0.95, span = NULL, drop = NULL, burn_in = 0) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "growth", NULL, match.call(), alone = "growth"))
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  calendar <- .bb_growth_calendar(data, year, drop_last, span, drop, burn_in)
  if (nrow(calendar$annual) < 3L) .bad_input("the growth of the production needs at least three years")
  .bb_growth_counts(calendar$annual$papers, calendar$annual$year, conf_level, calendar$burn)
}

# Counts, changes of pace and pattern mining share the same observed bounds.
.bb_growth_calendar <- function(data, year, drop_last, span, drop, burn_in) {
  data <- .bb_check(data)
  data <- .bb_span(data, span, year)
  .bb_one_string(year, "year")
  .bb_needs(data, year)
  if (!(isTRUE(drop_last) || isFALSE(drop_last))) .bad_input("`drop_last` must be TRUE or FALSE")
  if (!is.null(drop)) data <- .bb_drop(data, drop, year)
  years <- .bb_near_years(data[[year]])
  years <- years[!is.na(years)]
  if (any(is.infinite(years))) {
    .bad_input(sprintf("`%s` must hold whole years; %d of them %s not finite", .bb_tidy_names(year),
                       sum(is.infinite(years)), if (sum(is.infinite(years)) == 1L) "is" else "are"))
  }
  # A year is a whole number: another value (2021.5) is no year, and its paper is left out and counted.
  whole <- years == round(years)
  if (!all(whole)) message(sprintf("field_growth: %d papers whose year is not a whole number are left out", sum(!whole)))
  years <- years[whole]
  if (length(years) == 0L) .bad_input(sprintf("`%s` holds no year", year))
  if (drop_last && min(years) == max(years)) .bad_input("`drop_last` leaves no years for growth")
  # A year without papers is an observation of 0; a dropped year is no observation.
  period <- setdiff(seq(min(years), max(years) - if (drop_last) 1 else 0), drop)
  burn <- .field_burn(period, burn_in, drop)
  if (!is.null(burn)) period <- period[period >= burn$first_year]
  list(annual = data.frame(year = period, papers = tabulate(match(years, period), length(period))), burn = burn)
}

.bb_growth_fit <- function(years, period, conf_level, burn = NULL) {
  if (length(period) < 3L) .bad_input("the growth of the production needs at least three years")
  papers <- tabulate(match(years, period), nbins = length(period))
  .bb_growth_counts(papers, period, conf_level, burn)
}

.bb_growth_counts <- function(papers, period, conf_level, burn = NULL) {
  if (sum(papers > 0L) < 2L) .bad_input("the growth of the production needs papers in at least two years")
  model <- .bb_glm(papers ~ period, family = stats::quasipoisson())
  if (!model$converged) {
    warning(warningCondition("the growth regression did not converge", class = "scientometrics_no_converge", call = NULL))
  }
  fitted_line <- summary(model)
  slope <- fitted_line$coefficients[2L, 1L]
  reach <- stats::qt(1 - (1 - conf_level) / 2, df = length(period) - 2L) * fitted_line$coefficients[2L, 2L]
  rate <- \(b) (exp(b) - 1) * 100
  doubling <- \(b) if (b > 0) log(2) / b else Inf
  observed <- papers[papers > 0L]
  measured <- period[papers > 0L]
  cagr <- round(((observed[length(observed)] / observed[1L])^(1 / (max(measured) - min(measured))) - 1) * 100, 2)
  average <- .bb_average_growth(papers, conf_level, period)
  table <- data.frame(
    measure = c("years", "papers", "growth_percent_per_year", "doubling_time_years", "cagr_percent",
                "average_growth_percent", "dispersion"),
    value = c(length(period), sum(papers), rate(slope), doubling(slope), cagr, average[["value"]],
              fitted_line$dispersion),
    conf_low = c(NA, NA, rate(slope - reach), doubling(slope + reach), NA, average[["low"]], NA),
    conf_high = c(NA, NA, rate(slope + reach), doubling(slope - reach), NA, average[["high"]], NA),
    note = c(sprintf("%d to %d", min(period), max(period)), "",
             "fitted to every year (quasi-Poisson regression): the rate to report",
             "from the fitted rate",
             sprintf("first and last year only: %d (%s) to %d (%s)", min(measured),
                     .bb_papers(observed[1L]), max(measured), .bb_papers(observed[length(observed)])),
             sprintf("mean of %d year-to-year changes: unstable when a year has few papers", average[["changes"]]),
             "of the fit: 1 is Poisson scatter, above 1 the intervals widen"),
    stringsAsFactors = FALSE)
  curve <- data.frame(year = period, papers = papers, fitted = unname(stats::fitted(model)))
  .bb_result(table, "growth", "documents",
             sprintf("Growth of the production, %d to %d", min(period), max(period)),
             extra = list(tables = list(fitted = curve, burn_in = burn), conf_level = conf_level))
}

# ---- data_descriptives(): everything at once ------------------------------------------------

#' Compute all descriptive tables of a corpus
#'
#' @description
#' `data_descriptives()` computes the descriptive analyses of a corpus in one call
#' and stores the results in one object: the description of the corpus, annual
#' production and growth, collaboration, the most cited papers, Lotka's and
#' Bradford's laws, the h-index, and, for each field, the description of the
#' entries, frequencies, thresholds, concentration, distribution and trends.
#'
#' @details
#' Each table is the result of the function of the analysis, listed under See
#' Also, and the estimators are defined on the page of that function. The default
#' values of these functions apply to all other arguments. Tables without the
#' required columns are omitted, with a message.
#'
#' @inheritParams keyword_descriptives
#' @inheritParams keyword_thresholds
#' @inheritParams keyword_concentration
#' @param fields Fields with tables of entries: any of `"sources"`, `"authors"`,
#'   `"institutions"`, `"countries"`, `"keywords"`, `"keywords_plus"` and
#'   `"document_types"`. Default `NULL`, all fields in the data. The other tables
#'   are computed for any value of `fields`.
#' @param n For `data_descriptives()`, number of entries or papers in each
#'   ranking; a positive integer, `Inf` or `"all"`. Default 20. The table of
#'   Bradford's law has 20 sources for any value of `n`. For `print()` and
#'   `plot()`, number of papers and entries per field in the overview; default
#'   `NULL`, all stored.
#' @param min_papers Thresholds of the number of papers, for
#'   [keyword_thresholds()]; positive integers. Default
#'   `c(1, 2, 5, 10, 20, 50, 100)`.
#' @param share Proportions of the most frequent entries, for
#'   [keyword_concentration()], above 0 and at most 1. Default
#'   `c(0.01, 0.05, 0.10)`.
#' @param current_year Last year of the citation period, for the citations per
#'   year and the m-index; an integer. Default: the current calendar year.
#' @param references Whether to count the cited references, the slowest measure in
#'   a large corpus. Default `TRUE`.
#' @param every Length in years of periods, such as `10` for decades; a positive
#'   integer. The description of the corpus and the frequencies of each field are
#'   then also given by period. Default `NULL`, no tables by period.
#' @param cores Number of parallel processes; a positive integer. Default 1. The
#'   results do not depend on `cores`. On Windows, one process is used.
#' @param remove Values excluded from the tables of entries, such as the search
#'   terms of the study: a character vector, or a data frame, .xlsx or .csv file
#'   with the values in the first column. Whole values are matched, ignoring case
#'   and repeated spaces. The h-index, the dominance factor, Lotka's and
#'   Bradford's laws and the table of international collaboration include all
#'   entries. Default `NULL`.
#' @param cited References of the papers, for papers read without references: the
#'   table of [reference_read()] or [reference_extract()], read with `id` and
#'   matched to `data` by `id`. The table excludes references of papers without a
#'   year. Default `NULL`, the references in `data`.
#' @param seed Seed of the simulation test of Lotka's law ([authorship_lotka()]);
#'   a non-negative integer, or `NULL` for a seed drawn from the random state of
#'   the session (reproduced by [set.seed()] before the call). Default `NULL`.
#' @param plot Whether to draw the figures as well: `FALSE` (default) or `TRUE`.
#' @param x,object A `scientometrics_analysis`.
#' @param table Name of one table, as listed by `summary(x)`, such as `"lotka"` or
#'   `"frequencies_authors"`. Default `"describe"` for `as.data.frame()`, and
#'   `NULL`, the overview, for `plot()`.
#' @param analysis For `summary()`, one part of the analysis: `"corpus"`,
#'   `"citations"` or a field, such as `"authors"`. Default `NULL`, a list of all
#'   tables.
#' @param row.names,optional Unused; arguments of the generic.
#' @param ... For `print()` and `plot()`, arguments of the methods of the tables.
#'
#' @return `data_descriptives()` returns a `scientometrics_analysis` with the
#'   parts `"corpus"`, `"citations"` and one per field. Each table is a
#'   `scientometrics_result`.
#'   * `get_results(x)` returns the main tables as a named list of data frames;
#'     `get_results(x, "lotka_fit")`: one of them.
#'   * `keyword_descriptives(x)`, `field_growth(x)` and the other functions of the
#'     analyses: the stored result, without computation.
#'   * `summary(x)`: a data frame with one row per table and the columns `part`,
#'     `table` (name), `result` (type), `what` (field), `rows` and `title`;
#'     `summary(x, "authors")`: the tables of one part.
#'   * `as.data.frame(x, table = )`: the main data frame of one table.
#'   * `print(x)`: `x`, invisibly.
#'   * `plot(x)`: the figures, invisibly, as a named list of `ggplot` objects;
#'     `plot(x, table = )`: the `ggplot` of one table.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; no paper in `span`;
#'   years that are not integers; unknown table or part; `cited` with references
#'   in `data`, or without a common `id`.
#' * Error `scientometrics_parallel_failed`: failure of a parallel process.
#' * Warning `scientometrics_no_converge`: no convergence of a model.
#' * Warning `scientometrics_serial`: `cores` above 1 on Windows.
#' * Message: tables omitted, with the reason; number of entries excluded by
#'   `remove`; fewer processes than `cores`, for lack of memory; tables without a
#'   figure, for `plot(x, detailed = TRUE)`.
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P"),
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C"),
#'   PY = c(2020, 2020, 2021, 2022, 2022),
#'   TC = c(10, 0, 5, 2, 1),
#'   DE = c("CHATBOT; LEARNING", "CHATBOT", NA, "LEARNING; TUTORING", "CHATBOT")
#' )
#' report <- data_descriptives(papers, current_year = 2026)
#' report
#' @seealso [field_descriptives()], [field_production()], [field_growth()],
#'   [authorship_collaboration()], [citation_ranking()],
#'   [citation_distribution()], [country_collaboration()], [authorship_lotka()],
#'   [source_bradford()], [author_hindex()], [author_dominance()],
#'   [keyword_descriptives()], [keyword_thresholds()], [keyword_concentration()],
#'   [keyword_distribution()] and [keyword_trends()] for the analyses;
#'   [plot_save()] to save the figures.
#' @export
data_descriptives <- function(data, fields = NULL, n = 20, min_papers = c(1, 2, 5, 10, 20, 50, 100), share = c(0.01, 0.05, 0.10),
                   current_year = as.numeric(format(Sys.Date(), "%Y")), references = TRUE, cores = 1, sep = ";",
                   span = NULL, every = NULL, remove = NULL, cited = NULL, seed = NULL, verbose = FALSE) {
  progress <- .bb_progress("data_descriptives", verbose)
  remove <- .bb_remove_list(remove)
  # References that are not counted are not laid beside the papers.
  data <- .bb_cited(.bb_check(data), if (isFALSE(references)) NULL else cited, "data_descriptives", span)
  n <- .bb_n(n)
  .bb_whole(cores, "cores")
  .bb_whole(current_year, "current_year")
  if (!is.null(seed)) .bb_whole(seed, "seed", least = 0)
  # Drawn here, once, so that the simulation of Lotka's law is the same on one process or several.
  seed <- .seed_or_drawn(seed)
  .bb_one_string(sep, "sep")
  .bb_check_thresholds(min_papers)
  .bb_check_share(share)
  if (!(isTRUE(references) || isFALSE(references))) .bad_input("`references` must be TRUE or FALSE")
  if (!is.null(every)) {
    .bb_whole(every, "every")
    if (!is.finite(every)) .bad_input("`every` must be a number of years, such as 10")
  }
  known <- names(.bb_fields)
  if (is.null(fields)) fields <- known[.bb_fields %in% names(data)]
  if (!(is.character(fields) && all(fields %in% known))) {
    .bad_input(sprintf("`fields` must be fields among %s", paste(sprintf("\"%s\"", known), collapse = ", ")))
  }
  years <- if ("PY" %in% names(data)) .bb_years(data$PY, .bb_tidy_names("PY")) else NULL
  citations <- if ("TC" %in% names(data)) .bb_number(data$TC) else NULL
  dated <- !is.null(years) && !all(is.na(years))
  # Said once, here, for each field that holds a value to leave out; the tables below count in silence.
  if (!is.null(remove)) {
    held <- vapply(fields, \(field) .bb_fields[[field]] %in% names(data), logical(1))
    invisible(lapply(fields[held], \(field) .bb_table(data, field, NULL, sep, remove, "data_descriptives", only_found = TRUE)))
  }
  # A field that several tables read is counted once for the run, without `remove`: each field's tables read
  # it, the description of the corpus reads five fields, and the dominance factor and the entries of every field
  # read the authors. In a large corpus, counting a field is the slowest step of each table. The tables of a
  # field leave a summary of it for the description (when they count it without `remove`), which then need not
  # count it again; the authors are held from their first reader to their last. `readers` is the number of
  # reads planned of each field: one by its tables, or by the description when they leave it no summary, and,
  # for the authors, those of the dominance factor and of the entries of the other fields.
  present <- vapply(known, \(field) .bb_fields[[field]] %in% names(data), logical(1))
  summarised <- is.null(remove) & known %in% fields
  described <- known %in% c("sources", "authors", "institutions", "keywords", "keywords_plus")
  others <- sum(present[setdiff(fields, "authors")])
  readers <- present * ((summarised | described) + (known == "authors") * (1 + others))
  table_of <- .bb_shared_tables(data, sep, stats::setNames(readers, known))
  summaries <- new.env(parent = emptyenv())
  summary_of <- \(what) summaries[[what]] %||% .bb_field_summary(table_of(what))
  for_field <- \(field) \() {
    counted <- if (is.null(remove)) table_of(field) else .bb_table(data, field, NULL, sep, .bb_remove_quiet(remove))
    if (is.null(remove)) assign(field, .bb_field_summary(counted), envir = summaries)
    tables <- list(describe = .bb_describe_entries(data, field, n, NULL, sep, .bb_remove_quiet(remove), counted = counted,
                                                   authors = if ("AU" %in% names(data) && field != "authors") table_of("authors")),
                   frequencies = .bb_build_top(counted, nrow(data), field, NULL, n),
                   thresholds = .bb_build_threshold(counted, field, NULL, min_papers),
                   concentration = .bb_build_dominance(counted, nrow(data), field, NULL, share),
                   distribution = .bb_build_distribution(counted$papers, field,
                                                         sprintf("Papers per entry of %s", .bb_label(field, NULL)),
                                                         "entries"),
                   trends = if (dated) .bb_build_trend(counted, years, field, NULL, n, citations),
                   periods_frequencies = if (dated && !is.null(every)) .frequencies(data, what = field, n = n, sep = sep,
                                                                          every = every,
                                                                          remove = .bb_remove_quiet(remove)))
    tables <- Filter(Negate(is.null), tables)
    stats::setNames(tables, sprintf("%s_%s", names(tables), field))
  }
  # A job of one table. `stage` orders the run: the tables of the fields first, which count the fields, then
  # the dominance factor, which reads the authors they leave, then the description of the corpus, which reads
  # their summaries, then the tables that read no field counted here.
  one <- \(name, table, stage = 4L) structure(\() stats::setNames(list(table()), name), stage = stage)
  jobs <- c(
    list(one("describe", \() .describe(data, sep = sep, current_year = current_year, references = references,
                                       summarised = summary_of), stage = 3L),
         one("production", \() .trends(data)),
         one("growth", \() field_growth(data)),
         one("collaboration", \() authorship_collaboration(data, sep = sep)),
         one("cited", \() citation_ranking(data, n = n, current_year = current_year)),
         one("countries", \() country_collaboration(data, n = n)),
         one("lotka", \() authorship_lotka(data, sep = sep, seed = seed)),
         one("bradford", \() source_bradford(data)),
         one("dominance_factor", \() .bb_dominance_factor(table_of("authors"), n), stage = 2L),
         one("hindex_authors", \() .hindex(data, what = "authors", n = n, sep = sep, current_year = current_year)),
         one("hindex_sources", \() .hindex(data, what = "sources", n = n, sep = sep, current_year = current_year)),
         one("distribution_citations", \() .distribution(data, what = "citations")),
         if (!is.null(every)) {
           one("periods_describe", \() .describe(data, sep = sep, current_year = current_year,
                                                       references = references, every = every))
         }),
    lapply(fields, \(field) structure(for_field(field), stage = 1L)))
  jobs <- Filter(Negate(is.null), jobs)
  # A table that cannot be made from this data is left out and named; any other failure stops the run.
  attempt <- \(job) tryCatch(suppressMessages(job()), scientometrics_bad_input = \(e) conditionMessage(e))
  # Run by stage, so that each field is let go before the tables that do not read it; the results are then put
  # back in the order of `jobs`.
  run <- order(vapply(jobs, attr, integer(1), which = "stage"), method = "radix")
  # An analysis reads the papers it shares with the others and writes tables of about their size.
  done <- .bb_parallel(jobs[run], attempt, cores, each = as.numeric(utils::object.size(data)), caller = "data_descriptives",
                       progress = progress, unit = "analyses", name = "the analyses")
  done <- done[order(run, method = "radix")]
  skipped <- unique(unlist(Filter(is.character, done)))
  tables <- unlist(Filter(is.list, done), recursive = FALSE)
  if (length(skipped) > 0L) {
    message(sprintf("data_descriptives: %d table(s) left out: %s", length(skipped), paste(skipped, collapse = "; ")))
  }
  progress$done()
  structure(.bb_nest(tables), class = "scientometrics_analysis", papers = nrow(data))
}

# The tables of the fields that several analyses of one run read, each counted once by .bb_table() without
# `remove`: a function of the field that gives its table. `readers` is the number of reads planned of each field
# (named by field); a table is held from its first read to its last, then let go. A read beyond those planned
# counts the field again, so a wrong plan costs time or memory, never a wrong table. On several processes each
# process counts the fields it reads for itself.
.bb_shared_tables <- function(data, sep, readers) {
  held <- new.env(parent = emptyenv())
  left <- readers
  \(what) {
    table <- held[[what]] %||% .bb_table(data, what, NULL, sep)
    left[what] <<- (if (what %in% names(left)) left[[what]] else 0) - 1
    if (left[[what]] > 0) assign(what, table, envir = held) else if (!is.null(held[[what]])) rm(list = what, envir = held)
    table
  }
}

.bb_check_thresholds <- function(min_papers) {
  ok <- is.numeric(min_papers) && length(min_papers) >= 1L && !anyNA(min_papers) && all(min_papers >= 1) &&
    isTRUE(all.equal(min_papers, round(min_papers)))
  if (!ok) .bad_input("`min_papers` must be whole numbers, 1 or more")
  invisible(min_papers)
}

.bb_check_share <- function(share) {
  if (!(is.numeric(share) && length(share) >= 1L && !anyNA(share) && all(share > 0 & share <= 1))) {
    .bad_input("`share` must be proportions above 0 and up to 1")
  }
  invisible(share)
}

# A process that died (out of memory, killed) leaves NULL where its result
# should be: that is a failure, never an empty result.
.bb_delivered <- function(results) {
  lost <- vapply(results, is.null, logical(1))
  if (any(lost)) {
    stop(errorCondition(sprintf("%d of %d parallel tasks returned nothing: a process ended early, often for lack of memory; try fewer `cores`",
                                sum(lost), length(results)), class = "scientometrics_parallel_failed", call = NULL))
  }
  invisible(results)
}

# `work` on every element of `jobs`, on `cores` processes where the system forks.
# With `progress` (.bb_progress()) the jobs are counted in `unit` as they end, on one process; on several the stage
# `name` alone is said, since a job that ends in another process cannot say so here.
.bb_parallel <- function(jobs, work, cores, each = NULL, caller = NULL, progress = NULL, unit = "parts", name = NULL) {
  if (cores > 1 && identical(.Platform$OS.type, "windows")) {
    warning(warningCondition("`cores` above 1 is not available on Windows; the work runs on one process",
                             class = "scientometrics_serial", call = NULL))
    cores <- 1
  }
  cores <- .bb_cores_held(cores, each, caller)
  if (cores == 1) return(if (is.null(progress)) lapply(jobs, work) else .bb_each(jobs, work, progress, unit, name))
  if (!is.null(progress)) progress$stage(name)
  done <- parallel::mclapply(jobs, work, mc.cores = cores, mc.set.seed = FALSE, mc.preschedule = FALSE)
  .bb_delivered(done)
  failed <- vapply(done, inherits, logical(1), what = "try-error")
  if (any(failed)) {
    stop(errorCondition(sprintf("%d of %d parallel tasks failed: %s", sum(failed), length(jobs),
                                conditionMessage(attr(done[[which(failed)[1L]]], "condition"))),
                        class = "scientometrics_parallel_failed", call = NULL))
  }
  done
}

.bb_report_table <- function(x, table) {
  .bb_one_string(table, "table")
  tables <- .bb_flat_analysis(x)
  if (!table %in% names(tables)) {
    .bad_input(sprintf("the analysis has no table \"%s\"; summary() lists its tables", table))
  }
  tables[[table]]
}

#' @rdname data_descriptives
#' @export
as.data.frame.scientometrics_analysis <- function(x, row.names = NULL, optional = FALSE, ..., table = "describe") {
  as.data.frame(.bb_report_table(x, table))
}

#' @rdname data_descriptives
#' @export
summary.scientometrics_analysis <- function(object, analysis = NULL, ...) {
  # `analysis` may be written bare, summary(all, authors), when it names a part of the analysis.
  asked <- substitute(analysis)
  if (is.symbol(asked) && as.character(asked) %in% names(object)) analysis <- as.character(asked)
  if (!is.null(analysis)) {
    .bb_one_string(analysis, "analysis")
    if (!analysis %in% names(object)) {
      .bad_input(sprintf("the analysis has no part \"%s\"; its parts are %s", analysis,
                         paste(dQuote(names(object), FALSE), collapse = ", ")))
    }
    return(unclass(object)[[analysis]])
  }
  tables <- .bb_flat_analysis(object)
  about <- lapply(tables, attr, "describe")
  parts <- unclass(object)
  data.frame(part = rep(names(parts), lengths(parts)),
             table = names(tables),
             result = vapply(about, `[[`, character(1), "kind"),
             what = vapply(about, `[[`, character(1), "what"),
             rows = vapply(tables, \(table) nrow(.bb_main(table)), integer(1)),
             title = vapply(about, `[[`, character(1), "title"),
             stringsAsFactors = FALSE, row.names = NULL)
}

# ---- the parts of an analysis ---------------------------------------------------

# An analysis is a list of parts (the corpus, the citations, each field), and a part
# is a list of tables: all$authors$frequencies. The tables are made under one flat
# name each (frequencies_authors), which is also how one is asked for by name.
.bb_part_keys <- function(part) {
  if (part == "corpus") return(c("describe", "production", "growth", "collaboration", "periods"))
  if (part == "citations") return(c("cited", "distribution"))
  c("describe", "frequencies", "thresholds", "concentration", "distribution", "trends", "periods",
    switch(part, authors = c("hindex", "dominance_factor", "lotka"), sources = c("hindex", "bradford"),
           countries = "corresponding", character()))
}

.bb_flat_name <- function(part, key) {
  if (part == "corpus") return(if (key == "periods") "periods_describe" else key)
  if (part == "citations") return(if (key == "distribution") "distribution_citations" else key)
  switch(key, hindex = paste0("hindex_", part), dominance_factor = , lotka = , bradford = key,
         corresponding = "countries", periods = paste0("periods_frequencies_", part), paste0(key, "_", part))
}

.bb_nest <- function(tables) {
  parts <- c("corpus", "citations", names(.bb_fields))
  nested <- lapply(stats::setNames(nm = parts), \(part) {
    keys <- .bb_part_keys(part)
    flat <- vapply(keys, \(key) .bb_flat_name(part, key), character(1))
    held <- flat %in% names(tables)
    .bb_set(stats::setNames(tables[flat[held]], keys[held]))
  })
  nested[lengths(nested) > 0L]
}

.bb_flat_analysis <- function(x) {
  parts <- unclass(x)
  flat <- unlist(lapply(names(parts), \(part) {
    vapply(names(parts[[part]]), \(key) .bb_flat_name(part, key), character(1))
  }), use.names = FALSE)
  stats::setNames(unlist(lapply(parts, unclass), recursive = FALSE, use.names = FALSE), flat)
}

#' @rdname data_descriptives
#' @param detailed For `print()` and `plot()`, whether to show all tables or
#'   figures. Default `FALSE`, the overview: the description or annual
#'   production of the corpus, the most cited papers and the most frequent
#'   entries of each field.
#' @export
print.scientometrics_analysis <- function(x, detailed = FALSE, n = NULL, ...) {
  if (!(isTRUE(detailed) || isFALSE(detailed))) .bad_input("`detailed` must be TRUE or FALSE")
  parts <- unclass(x)
  cat(sprintf("Analysis of %s papers\n\n", format(attr(x, "papers"), big.mark = ",")))
  if (detailed) {
    invisible(lapply(.bb_flat_analysis(x), \(table) {
      print(table, ...)
      cat("\n")
    }))
    return(invisible(x))
  }
  shown <- if (is.null(n)) Inf else .bb_n(n)
  # The overview: the summary of the corpus, then one line for each leading paper and entry.
  firsts <- lapply(parts, \(part) unclass(part)[[1L]])
  if ("corpus" %in% names(firsts)) {
    print(firsts$corpus, ...)
    cat("\n")
  }
  invisible(lapply(setdiff(names(firsts), "corpus"), \(part) {
    lines <- .bb_overview_lines(as.data.frame(firsts[[part]]), part, shown)
    if (length(lines) > 0L) cat(lines, "", sep = "\n")
  }))
  cat(sprintf("Every table in full: print(x, detailed = TRUE). One part: summary(x, \"authors\"). Figures: plot(x). Parts: %s\n",
              paste(names(parts), collapse = ", ")))
  invisible(x)
}

# The lines of one part of the overview: a heading, then one line for each of its first `n` rows, with the name
# cut to fit a line and the counts that say most (the papers, their share, the citations and the h-index of an
# entry; the citations of a paper, in all and per year). A table without those columns gives no line.
.bb_overview_lines <- function(table, part, n) {
  if (nrow(table) == 0L) return(character())
  rows <- utils::head(table, n)
  number <- \(values, digits = 0L) {
    ifelse(is.na(values), "-", formatC(as.numeric(values), format = "f", digits = digits, big.mark = ","))
  }
  if (all(c("paper", "citations") %in% names(rows))) {
    columns <- list(citations = number(rows$citations),
                    `per year` = if ("citations_per_year" %in% names(rows)) number(rows$citations_per_year, 1L))
    named <- rows$paper
    title <- "Most cited papers"
  } else if (all(c("name", "papers") %in% names(rows))) {
    columns <- list(papers = number(rows$papers),
                    `%` = if ("percent_papers" %in% names(rows)) number(rows$percent_papers, 1L),
                    citations = if ("citations" %in% names(rows)) number(rows$citations),
                    h = if ("h_index" %in% names(rows)) number(rows$h_index))
    named <- rows$name
    title <- paste0(toupper(substr(part, 1L, 1L)), gsub("_", " ", substring(part, 2L), fixed = TRUE))
  } else {
    return(character())
  }
  columns <- Filter(Negate(is.null), columns)
  heading <- sprintf("%s: %s of %s", title, format(nrow(rows), big.mark = ","), format(nrow(table), big.mark = ","))
  named <- .bb_short(as.character(named), 54L)
  width <- max(nchar(named), nchar(heading))
  cells <- Map(\(values, label) formatC(c(label, values), width = max(nchar(c(label, values)))), columns, names(columns))
  # The heading starts the line and holds the names of the counts, each over its column.
  first <- c(sprintf("%-*s", width + 4L, heading), sprintf("%3d %-*s", seq_len(nrow(rows)), width, named))
  do.call(paste, c(list(first), cells, sep = "  "))
}

#' @rdname data_descriptives
#' @param combined For the overview of `plot()`, whether to draw the fields as
#'   panels of one figure. Default `TRUE`; `FALSE` draws one figure per field.
#' @export
plot.scientometrics_analysis <- function(x, table = NULL, detailed = FALSE, combined = TRUE, n = NULL, ...) {
  given <- c(if (!isTRUE(combined)) list(combined = combined), if (!is.null(n)) list(n = n))
  if (!is.null(table)) return(do.call(plot, c(list(.bb_report_table(x, table)), given, list(...))))
  if (!(isTRUE(detailed) || isFALSE(detailed))) .bad_input("`detailed` must be TRUE or FALSE")
  if (!(isTRUE(combined) || isFALSE(combined))) .bad_input("`combined` must be TRUE or FALSE")
  if (...length() > 0L && !is.null(...names())) .bundle_given_checked(list(...))
  parts <- unclass(x)
  if (!detailed) {
    # The overview: the papers per year, the most cited papers, and the leading entries of every field.
    shown <- if (is.null(n)) Inf else .bb_n(n)
    held <- lapply(parts, unclass)
    yearly <- if ("production" %in% names(held$corpus)) held$corpus$production
    drawn_or_none <- \(table, ...) {
      if (is.null(table)) return(NULL)
      tryCatch(plot(table, ...), scientometrics_bad_input = \(refusal) NULL)
    }
    leaders <- .bb_overview_leaders(lapply(held[setdiff(names(held), c("corpus", "citations"))], \(part) as.data.frame(part[[1L]])),
                                    shown)
    figures <- list(production = drawn_or_none(yearly, ...),
                    citations = if ("citations" %in% names(held)) {
                      do.call(drawn_or_none, c(list(held$citations[[1L]]), if (is.finite(shown)) list(n = shown)))
                    },
                    leaders = if (!is.null(leaders) && !combined) .bb_figure_apart(leaders) else leaders)
    figures <- Filter(Negate(is.null), figures)
    if (length(figures) == 0L) .bad_input("this analysis has no figure to draw")
    figures <- structure(figures, class = "scientometrics_figures")
    print(figures)
    return(invisible(figures))
  }
  # With `detailed`, every figure. A table that has no figure is named, not passed over.
  tables <- .bb_flat_analysis(x)
  drawn <- lapply(tables, \(table) tryCatch(do.call(plot, c(list(table), list(...))), scientometrics_bad_input = \(e) conditionMessage(e)))
  without <- names(drawn)[vapply(drawn, is.character, logical(1))]
  if (length(without) > 0L) message(sprintf("plot: no figure for %s", paste(without, collapse = ", ")))
  figures <- drawn[!vapply(drawn, is.character, logical(1))]
  invisible(lapply(figures, print))
  invisible(figures)
}

# The leading entries of every field in one figure: a panel for each field, a bar for each of its first `n`
# entries by their papers, the count written at the end of the bar. `tables` are the rankings of the fields,
# named by field. NULL when no field has a ranking.
.bb_overview_leaders <- function(tables, n) {
  tables <- Filter(\(table) all(c("name", "papers") %in% names(table)) && nrow(table) > 0L, tables)
  if (length(tables) == 0L) return(NULL)
  titled <- \(field) paste0(toupper(substr(field, 1L, 1L)), gsub("_", " ", substring(field, 2L), fixed = TRUE))
  stacked <- do.call(rbind, Map(\(table, field) {
    rows <- utils::head(table, n)
    data.frame(field = titled(field), name = as.character(rows$name), papers = as.numeric(rows$papers),
               stringsAsFactors = FALSE)
  }, tables, names(tables)))
  rownames(stacked) <- NULL
  stacked$field <- factor(stacked$field, levels = titled(names(tables)))
  # Keyed on the field and the name: one name in two fields is two bars, each in its panel.
  key <- paste(stacked$field, stacked$name, sep = "\r")
  stacked$key <- factor(key, levels = rev(unique(key)))
  stacked$label <- format(stacked$papers, big.mark = ",", trim = TRUE)
  ggplot2::ggplot(stacked, ggplot2::aes(x = .data$papers, y = .data$key)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.7) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label), hjust = -0.15, size = 2.8) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, 0.18)), labels = \(v) format(v, big.mark = ",")) +
    ggplot2::scale_y_discrete(labels = \(k) .bb_short(sub("^.*\r", "", k), 34L)) +
    ggplot2::facet_wrap(ggplot2::vars(.data$field), scales = "free", ncol = 2L) +
    ggplot2::labs(title = "Leading entries of each field", x = "Papers", y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                   axis.text.y = ggplot2::element_text(size = ggplot2::rel(0.8)))
}

# ---- figures for print ---------------------------------------------------------

#' Write figures to files sized for a printed page
#'
#' @description
#' `plot_save()` writes the figure of one result of a describing verb, or
#' every figure of an [data_descriptives()], to files sized for a printed page. It
#' answers how to put the package's figures into a manuscript or a book
#' without resizing them by hand: the width is given in millimetres, every
#' piece of text has one size that reads at that width, and no figure has a
#' title, since the caption says what it shows.
#'
#' Each figure is the one `plot()` draws ([plot.scientometrics_result()]),
#' with lines and points drawn at half their screen width and all text set
#' to `text_size` points. PDF and SVG are vector formats and stay sharp at
#' any size. PDF files are written with the system's device that can draw
#' letters outside Latin-1 (the Quartz device on macOS, Cairo elsewhere when
#' it is available).
#'
#' @param x A `scientometrics_result`, the result of a describing verb, or a
#'   `scientometrics_analysis`, the result of [data_descriptives()].
#' @param path For one result, the file to write; its extension gives the
#'   format (`.pdf`, `.svg`, `.png` or `.tiff`). For an analysis, the folder
#'   to write to, created if missing; each file is named by its number and
#'   its table, such as `05_frequencies_sources.pdf`.
#' @param type,measure The figure of one result, as in
#'   [plot.scientometrics_result()]. Default `NULL`: the result's own figure.
#'   Not used for an analysis.
#' @param width Width of the figure in millimetres: one positive number.
#'   Default 160.
#' @param height Height in millimetres: one positive number. Default `NULL`:
#'   0.62 of the width, or 0.95 of it for a figure of several panels.
#' @param format The format of an analysis's files: `"pdf"` (default),
#'   `"svg"` (needs svglite), `"png"` or `"tiff"`. Not used for one result,
#'   whose format comes from `path`.
#' @param dpi Resolution of `"png"` and `"tiff"`, in dots per inch: one
#'   positive number. Default 600.
#' @param text_size The size of every piece of text in the figure, in points:
#'   one positive number. Default 9.
#' @param case How names read in the figure, as in
#'   [plot.scientometrics_result()]: `"title"` (default) or `"asis"`.
#'
#' @return A data frame, one row per figure: `figure` (for one result, its
#'   kind, such as `"top"`; for an analysis, the name of the table), `file`
#'   (the path written, or `NA` when the table has no figure), `width_mm`,
#'   `height_mm` and `note` (why a figure was not written, or `NA`). The
#'   files are written as a side effect.
#'
#'   Raises `scientometrics_bad_input` when `x` is neither kind of result,
#'   `path` is not one string or has another extension, `width`, `height`,
#'   `dpi` or `text_size` is not one positive number, `type` or `measure` is
#'   given for an analysis, the folder cannot be created, one result cannot
#'   be drawn, or `"svg"` is asked for without the svglite package. For an
#'   analysis, a table that cannot be drawn is not an error: its row has a
#'   `note`.
#'
#' @examples
#' papers <- data.frame(
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A"),
#'   PY = c(2020, 2020, 2021, 2022)
#' )
#' top <- source_descriptives(papers)
#' plot_save(top, tempfile(fileext = ".pdf"))
#' plot_save(top, tempfile(fileext = ".png"), width = 80, dpi = 300)
#' @seealso [data_descriptives()] for every figure of a corpus,
#'   [plot.scientometrics_result()] for the figures on screen,
#'   [result_format()] for the tables.
#' @export
plot_save <- function(x, path, type = NULL, measure = NULL, width = 160, height = NULL,
                        format = c("pdf", "svg", "png", "tiff"), dpi = 600, text_size = 9,
                        case = c("title", "asis")) {
  format <- .bb_arg(format)
  case <- .bb_arg(case)
  .bb_one_string(path, "path")
  positive <- \(v) is.numeric(v) && length(v) == 1L && is.finite(v) && v > 0
  if (!positive(width)) .bad_input("`width` must be one positive number of millimetres")
  if (!(is.null(height) || positive(height))) .bad_input("`height` must be NULL or one positive number of millimetres")
  if (!positive(dpi)) .bad_input("`dpi` must be one positive number")
  if (!positive(text_size)) .bad_input("`text_size` must be one positive number of points")
  # Print figures are narrow: lines and points at half their screen size.
  screen <- .bb_drawing$scale
  .bb_drawing$scale <- 0.5
  on.exit(.bb_drawing$scale <- screen, add = TRUE, after = FALSE)
  if (inherits(x, "scientometrics_result")) {
    extension <- tolower(tools::file_ext(path))
    if (!extension %in% c("pdf", "svg", "png", "tiff")) {
      .bad_input("`path` must end in .pdf, .svg, .png or .tiff")
    }
    figure <- plot(x, type = type, measure = measure, case = case)
    return(.bb_write_figure(figure, attr(x, "describe")$kind, path, extension, width, height, dpi, text_size))
  }
  if (!inherits(x, "scientometrics_analysis")) .bad_input("`x` must be the result of a describing verb or a data_descriptives() report")
  if (!(is.null(type) && is.null(measure))) .bad_input("`type` and `measure` are for one result, not a report")
  if (!dir.exists(path) && !dir.create(path, recursive = TRUE)) .bad_input(sprintf("cannot create the folder %s", path))
  x <- .bb_flat_analysis(x)
  tables <- names(x)
  files <- file.path(path, sprintf("%02d_%s.%s", seq_along(tables), tables, format))
  # A table without rows has no figure: it is listed with the reason, not skipped.
  written <- Map(\(table, file) {
    tryCatch(.bb_write_figure(plot(x[[table]], case = case), table, file, format, width, height, dpi, text_size),
             scientometrics_bad_input = \(e) data.frame(figure = table, file = NA_character_, width_mm = NA_real_,
                                                  height_mm = NA_real_, note = conditionMessage(e)))
  }, tables, files)
  do.call(rbind, c(written, make.row.names = FALSE))
}

# Names as they read in a figure. What is already written with capitals is taken as its writer meant it and
# keeps its casing: "ICER", "SRI International", "arXiv", "IEEE", "McGraw", "Universidad del Norte". Two
# kinds of text are re-cased:
#   * text in small letters (the keywords of OpenAlex): each word takes a capital, small words inside a name
#     excepted. A word in capitals among them stays ("STEM education" is "STEM Education"); a name that holds a
#     word in mixed case ("Universidad del Norte", "iPad apps") was cased by its writer and is left whole;
#   * text that shouts, as bibliometrix data does: no small letter in it and several words (two or more)
#     longer than an acronym is (7 letters or more). The text is first all the names given together: when
#     every name is in capitals and one holds a word of 5 letters or more that is no known acronym, the column
#     is re-cased whole ("BIG DATA", "JOURNAL A" alone, "CHINA" beside "USA"); among names in mixed case,
#     each name is read alone ("JOURNAL OF THE LEARNING SCIENCES" is re-cased, "ICER" is not).
# In text that shouts, a word becomes a capitalised word; a known acronym, a word of one or two letters or one
# without a vowel (initials, NLP) stays in capitals; small words inside a name go to lower case.
.bb_acronyms <- c("ACM", "IEEE", "AAAI", "IJCAI", "CEUR", "CSCL", "ICLS", "FIE", "ASEE", "EMNLP", "ACL", "CHI",
                  "IUI", "HCI", "HRI", "ICT", "IOT", "API", "USA", "UAE", "IBM", "MIT", "ETH", "UCLA", "STEM",
                  "MOOC", "AIED", "LAK", "EDM", "ITS", "SNA", "GPT", "BERT", "ICALT", "SIGCSE", "ITICSE",
                  "DOI", "ORCID", "ISSN", "ISBN", "URL", "PMID", "EDUCON", "EDUCAUSE", "ICER", "SRI", "AERA",
                  "UIST", "ICCE", "ICSE", "UNESCO", "OECD", "PISA", "NASA")
# "A" is left out: in these names it is an initial far more often than an article.
.bb_small_words <- c("AN", "AND", "AS", "AT", "BY", "DE", "DI", "FOR", "FROM", "IN", "OF", "ON", "OR", "THE",
                     "TO", "VS", "WITH")
# A word longer than an acronym is: 7 letters or more, and not an acronym the package knows.
.bb_long_words <- function(core) sum(nchar(core) >= 7L & !(core %in% .bb_acronyms))
.bb_title_case <- function(text) {
  words <- strsplit(ifelse(is.na(text), "", as.character(text)), " ", fixed = TRUE)
  cores <- lapply(words, \(parts) gsub("[^\\p{L}]", "", parts, perl = TRUE))
  # In capitals: no small letter, and a capital at least (digits and scripts without case are neither).
  in_capitals <- vapply(cores, \(core) all(core == toupper(core)) && any(core != tolower(core)), logical(1))
  lettered <- vapply(cores, \(core) any(core != toupper(core) | core != tolower(core)), logical(1))
  long <- vapply(cores, .bb_long_words, numeric(1))
  # Names all in capitals, one of them with a word too long for an acronym (5 letters or more): a column that
  # shouts, however few of its names are given ("JOURNAL A" alone, or "CHINA" beside "USA").
  worded <- vapply(cores, \(core) any(nchar(core) >= 5L & !(core %in% .bb_acronyms)), logical(1))
  all_shout <- any(lettered) && all(in_capitals[lettered]) && any(worded)
  shouts <- in_capitals & (all_shout | long >= 2)
  titled <- vapply(seq_along(words), \(i) {
    parts <- words[[i]]
    as_written <- parts
    core <- cores[[i]]
    capitals <- nzchar(core) & core == toupper(core)
    small <- toupper(core) %in% .bb_small_words & seq_along(parts) > 1L
    ordinal <- grepl("^[0-9]+(ST|ND|RD|TH)$", parts)
    kept <- !ordinal & (core %in% .bb_acronyms | (!small & (nchar(core) <= 2L | !grepl("[AEIOUY]", core))))
    lowered <- tolower(parts)
    # The first letter of each part of a hyphenated word.
    capitalised <- gsub("(^|[^\\p{L}0-9'])(\\p{L})", "\\1\\U\\2", lowered, perl = TRUE)
    if (shouts[i]) {
      parts[capitals & small] <- lowered[capitals & small]
      parts[capitals & !small & !kept] <- capitalised[capitals & !small & !kept]
    }
    # Text in small letters, as OpenAlex writes its keywords, takes capitals; not a name its writer cased.
    plain <- nzchar(core) & core == tolower(core) & core != toupper(core)
    cased <- any(core != tolower(core) & core != toupper(core))
    if (!cased) parts[plain & !small] <- capitalised[plain & !small]
    # An acronym in the plural keeps its capitals and takes a small s: MOOCS is MOOCs.
    plural <- capitals & grepl("S$", core) & sub("S$", "", core) %in% .bb_acronyms & !(core %in% .bb_acronyms)
    parts[plural] <- sub("S([^\\p{L}]*)$", "s\\1", as_written[plural], perl = TRUE)
    paste(parts, collapse = " ")
  }, character(1))
  titled[is.na(text)] <- NA_character_
  titled
}

# The figure as it goes to print: no title unless kept, all text scaled to the base size.
# One look for every figure, whatever drew it: no title, every piece of text at
# one size, labels in the panel at that size too, one size of legend key. A
# figure has no title: what it shows is said in the caption of the book.
.bb_text_size <- 9
.bb_label_size <- .bb_text_size / ggplot2::.pt

.bb_uniform <- function(figure, text_size = .bb_text_size) {
  # A set of figures is set figure by figure.
  if (inherits(figure, "scientometrics_figures")) {
    return(structure(lapply(figure, .bb_uniform, text_size = text_size), class = "scientometrics_figures"))
  }
  figure$layers <- lapply(figure$layers, \(layer) {
    if (inherits(layer$geom, "GeomText")) layer$aes_params$size <- text_size / ggplot2::.pt
    layer
  })
  one <- ggplot2::element_text(size = text_size, colour = "#000000")
  # Text is set only where the figure has it: a map has no axis, a rose no axis text.
  held <- \(element) !inherits(figure$theme[[element]], "element_blank")
  parts <- c("axis.text", "axis.title", "strip.text", "legend.text", "legend.title")
  sized <- stats::setNames(lapply(parts[vapply(parts, held, logical(1))], \(part) one), parts[vapply(parts, held, logical(1))])
  # A white strip title on a dark strip stays white.
  if (identical(figure$theme$strip.text$colour, "white")) sized$strip.text <- ggplot2::element_text(size = text_size)
  figure + ggplot2::labs(title = NULL, subtitle = NULL) +
    do.call(ggplot2::theme, c(sized, list(text = one, legend.key.size = ggplot2::unit(4, "mm"))))
}

.bb_for_print <- function(figure, text_size) .bb_uniform(figure, text_size)

.bb_write_figure <- function(figure, name, file, format, width, height, dpi, text_size) {
  panels <- !inherits(figure$facet, "FacetNull")
  height <- height %||% (width * if (panels) 0.95 else 0.62)
  if (format == "svg" && !requireNamespace("svglite", quietly = TRUE)) {
    .bad_input("the svg format needs the svglite package; install it or save as pdf")
  }
  # Names carry letters outside Latin-1 (Gašević): the base pdf device cannot draw
  # them, so the system's own device is used where there is one.
  as_pdf <- \(filename, width, height, ...) {
    if (Sys.info()[["sysname"]] == "Darwin" && capabilities("aqua")) {
      grDevices::quartz(file = filename, type = "pdf", width = width, height = height)
    } else if (.Platform$OS.type == "windows" || capabilities("cairo")) {
      grDevices::cairo_pdf(filename = filename, width = width, height = height)
    } else {
      grDevices::pdf(file = filename, width = width, height = height, useDingbats = FALSE)
    }
  }
  device <- switch(format, pdf = as_pdf, svg = "svg", png = "png", tiff = "tiff")
  ggplot2::ggsave(file, .bb_for_print(figure, text_size), device = device, width = width, height = height,
                  units = "mm", dpi = dpi, bg = "white")
  data.frame(figure = name, file = file, width_mm = width, height_mm = height, note = NA_character_,
             stringsAsFactors = FALSE)
}

# ---- plots ---------------------------------------------------------------------

# Lines and points are drawn at this share of their screen size: 1 on screen, less
# for a figure of page width, where the same widths read as heavy.
.bb_drawing <- new.env(parent = emptyenv())
.bb_drawing$scale <- 1
# The years between two labelled years of a year axis (`ticks` of plot()), and the years of a rolling mean drawn
# over a yearly series (`rolling`); NULL for neither. `rolled` records whether the figure drew the rolling mean.
.bb_drawing$ticks <- NULL
.bb_drawing$rolling <- NULL
.bb_drawing$rolled <- FALSE

# The labelled years of an axis: every `ticks` years, on the multiples of `ticks` (2010, 2015, 2020).
.bb_tick_breaks <- function(ticks) {
  \(limits) {
    first <- ceiling(limits[1L] / ticks) * ticks
    if (first > limits[2L]) return(round(mean(limits)))
    seq(first, floor(limits[2L]), by = ticks)
  }
}

# The centred rolling mean of a yearly series, over `rolling` years (an odd number): the mean of each year and
# the (rolling - 1) / 2 years on each side. `group` marks the series (and the runs of consecutive years within
# one); a year without that many years around it has none (NA), as has a window with a year without a value.
.bb_rolled <- function(values, group, rolling, year) {
  rows <- seq_along(values)
  stats::ave(rows, group, FUN = \(at) {
    if (length(at) < rolling) return(rep(NA_real_, length(at)))
    # The years of a series in their order, whatever the order of the rows; the means go back to their rows.
    sorted <- at[order(year[at])]
    rolled <- as.numeric(stats::filter(as.numeric(values[sorted]), rep(1 / rolling, rolling), sides = 2L))
    rolled[match(at, sorted)]
  })
}

# Checks `ticks` and `rolling` of plot().
.bb_check_ticks <- function(ticks, rolling) {
  if (!is.null(ticks) && !(is.numeric(ticks) && length(ticks) == 1L && is.finite(ticks) && ticks >= 1 && ticks == round(ticks))) {
    .bad_input("`ticks` must be a whole number of years of 1 or more, such as 10, 5 or 3")
  }
  if (!is.null(rolling) && !(is.numeric(rolling) && length(rolling) == 1L && is.finite(rolling) && rolling >= 3 &&
                             rolling == round(rolling) && rolling %% 2 == 1)) {
    .bad_input("`rolling` must be an odd whole number of years of 3 or more, such as 3 or 5: the mean is centred on its year")
  }
}
.bb_lw <- function(width) width * .bb_drawing$scale

.bb_theme <- function() {
  ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(), plot.title.position = "plot",
                   legend.position = "none")
}

# Series named in a legend above the panel, not beside the last point: labels at the
# line ends collide when the lines meet and push the axis past the data.
.bb_legend_top <- function() {
  ggplot2::theme(legend.position = "top", legend.title = ggplot2::element_blank(),
                 legend.margin = ggplot2::margin(0, 0, 0, 0), legend.key.width = ggplot2::unit(9, "mm"))
}

# Whole numbers only, none outside the data: for years and counts, where 2026.95 or
# 1.25 papers mean nothing. A single value gives a single break.
.bb_whole_breaks <- function(n = 5L) {
  \(limits) {
    marks <- unique(round(pretty(limits, n = n)))
    marks <- marks[marks >= limits[1L] & marks <= limits[2L]]
    if (length(marks) == 0L) round(mean(limits)) else marks
  }
}

# A year axis: a few whole years (three by default, for small panels).
.bb_year_axis <- function(position = "bottom", n = 3L, ...) {
  ticks <- .bb_drawing$ticks
  breaks <- if (is.null(ticks)) .bb_whole_breaks(n) else .bb_tick_breaks(ticks)
  ggplot2::scale_x_continuous(position = position, breaks = breaks, ...)
}

# Panel titles wrap, in small type, so a long name is not cut by its panel.
.bb_panels <- function(position = "top", scales = "fixed", width = 16L) {
  ggplot2::facet_wrap(ggplot2::vars(.data$name), strip.position = position, scales = scales,
                      labeller = ggplot2::label_wrap_gen(width = width))
}
.bb_panel_titles <- function() {
  ggplot2::theme(strip.text = ggplot2::element_text(size = ggplot2::rel(0.7), lineheight = 0.9),
                 panel.spacing = ggplot2::unit(3, "mm"))
}

.bb_short <- function(text, width = 45L) {
  ifelse(nchar(text) > width, paste0(substr(text, 1L, width - 3L), "..."), text)
}

#' @rdname scientometrics_result
#' @export
plot.scientometrics_result <- function(x, type = NULL, measure = NULL, case = c("title", "asis"),
                                       label = c("percent", "count", "none"), combined = TRUE, n = NULL, span = NULL,
                                       drop = NULL, ticks = NULL, rolling = NULL, ...) {
  # An argument the figure has not is refused by name: a misspelt one is not passed over.
  if (...length() > 0L) {
    .bad_input(sprintf("plot() of a result has no argument %s", paste(sprintf("`%s`", ...names() %||% rep("", ...length())), collapse = ", ")))
  }
  .bb_check_ticks(ticks, rolling)
  case <- .bb_arg(case)
  label <- .bb_arg(label)
  before <- mget(c("ticks", "rolling", "rolled"), envir = .bb_drawing)
  on.exit(list2env(before, envir = .bb_drawing), add = TRUE, after = FALSE)
  .bb_drawing$ticks <- ticks
  .bb_drawing$rolling <- rolling
  .bb_drawing$rolled <- FALSE
  drawn <- .bb_plot_result(x, type, measure, case, label, combined, n, span, drop)
  # A rolling mean is drawn over a series of years; a figure that has none refuses it, not passes it over.
  if (!is.null(rolling) && !isTRUE(.bb_drawing$rolled)) {
    .bad_input("`rolling` is for a figure of values year by year: the trends of the field, of its authorship and its vocabulary, and the papers of each year")
  }
  # A network is on the device already; a ggplot is drawn when it is printed.
  if (inherits(drawn, "cograph_network")) invisible(drawn) else drawn
}

.bb_plot_result <- function(x, type, measure, case, label, combined, n, span, drop) {
  x <- .bb_years_drawn(x, span, drop)
  .bb_check_combined(combined)
  about <- attr(x, "describe")
  if (!is.null(n)) x <- .bb_first_entries(x, .bb_n(n))
  # A network is drawn by cograph, as every network of the package is.
  if (identical(type, "network") && about$kind %in% c("mobility", "coupling_clusters") ||
      is.null(type) && identical(about$kind, "coupling_clusters")) {
    if (!is.null(measure)) .bad_input(sprintf("`measure` is not for a result of kind \"%s\"", about$kind))
    return(plot_network(x))
  }
  figure <- .bb_uniform(.bb_draw(x, type, measure, case, label))
  if (combined) return(figure)
  # Split the already filtered series so a section selection still gives one plot per indicator.
  apart <- .bb_figure_apart(figure)
  if (about$kind %in% c("field_status", "keyword_status", "author_status") &&
      inherits(apart, "scientometrics_figures")) {
    names(apart) <- vapply(apart, \(one) one$data$indicator[1L], character(1))
  }
  apart
}

#' @noRd
#' @export
print.scientometrics_figures <- function(x, ...) {
  lapply(unclass(x), print)
  invisible(x)
}

# The panels of a figure, one figure each, named by their panel: the figure is drawn again on the rows of each
# value of the column its panels are made of, and keeps the strip that names the panel. A figure without panels
# is returned as it is. The columns a long ranking is laid in (`column`) are one figure, not panels.
.bb_figure_apart <- function(figure) {
  if (!inherits(figure, "ggplot")) return(figure)
  by <- unique(unlist(lapply(figure$facet$params$facets, \(facet) setdiff(all.vars(facet), ".data"))))
  by <- setdiff(by, "column")
  tables <- c(list(figure$data), lapply(figure$layers, \(layer) layer$data))
  tables <- Filter(\(table) is.data.frame(table) && all(by %in% names(table)), tables)
  if (length(by) == 0L || length(tables) == 0L) return(figure)
  panel_of <- \(table) do.call(paste, c(lapply(table[by], as.character), sep = ", "))
  # The panels in the order the figure lays them: the levels of a factor, or the order of the rows.
  ordered <- tables[[1L]][do.call(order, lapply(tables[[1L]][by], \(column) {
    if (is.factor(column)) as.integer(column) else match(column, unique(column))
  })), , drop = FALSE]
  panels <- unique(panel_of(ordered))
  if (length(panels) < 2L) return(figure)
  rows_of <- \(table, panel) {
    if (is.data.frame(table) && all(by %in% names(table))) table[panel_of(table) == panel, , drop = FALSE] else table
  }
  figures <- lapply(stats::setNames(nm = panels), \(panel) {
    one <- figure
    one$data <- rows_of(figure$data, panel)
    # A layer is shared with the figure it came from: each panel has its own, with its own rows.
    one$layers <- lapply(figure$layers, \(layer) ggplot2::ggproto(NULL, layer, data = rows_of(layer$data, panel)))
    one
  })
  structure(figures, class = "scientometrics_figures")
}

# The same result with the years of `span` alone and without the years `drop`, for a figure: the table the figure
# is drawn from must be by year (a column `year`, or `citing_year`), and it and every other table by year keep
# the rows of those years; a table that is not by year is kept whole. Nothing is computed again: a share or a running total stays what it was among all the
# years. A result whose figure is not by year has no years to choose: it is refused, not drawn unchanged.
.bb_years_drawn <- function(x, span, drop) {
  if (is.null(span) && is.null(drop)) return(x)
  .rf_check_span(span)
  tables <- unclass(x)
  year_of <- \(table) if (is.data.frame(table)) intersect(c("year", "citing_year"), names(table))[1L] else NA_character_
  columns <- vapply(tables, year_of, character(1))
  # The figure is drawn from the first table or, for the trends of a field, of its authorship or of its
  # vocabulary, from their table by year; a table by year beside another figure does not make it one by year.
  kind <- attr(x, "describe")$kind %||% ""
  drawn_from <- if (kind %in% c("field_status", "keyword_status", "author_status", "patterns")) "years" else names(tables)[1L]
  if (kind == "growth_periods") drawn_from <- "fitted"
  if (length(columns) == 0L || !(drawn_from %in% names(columns)) || is.na(columns[[drawn_from]])) {
    .bad_input("`span` and `drop` are for a figure by year; the figure of this result is not drawn by year")
  }
  from <- if (is.null(span) || is.na(span[1L])) -Inf else span[1L]
  to <- if (is.null(span) || is.na(span[2L])) Inf else span[2L]
  if (!is.null(drop) && !(is.numeric(drop) && length(drop) >= 1L && all(is.finite(drop)) && all(drop == round(drop)))) {
    .bad_input("`drop` must be years, such as 2026 or c(2020, 2021)")
  }
  by_year <- !is.na(columns)
  # A visible period may begin before the plot window.
  if (kind == "patterns") by_year[names(tables) == "changes"] <- FALSE
  x[by_year] <- Map(\(table, column) {
    years <- .bb_number(table[[column]])
    kept <- table[!is.na(years) & years >= from & years <= to & !(years %in% drop), , drop = FALSE]
    rownames(kept) <- NULL
    kept
  }, tables[by_year], columns[by_year])
  # The years asked for must leave something to draw; another table of the result may hold none of them.
  if (nrow(unclass(x)[[drawn_from]]) == 0L) {
    .bad_input("no year of the figure is left with this `span` and `drop`")
  }
  x
}

# The same result with its first `n` entries alone, for a figure of fewer entries than the result holds. A
# ranking keeps its first `n` rows (of each period, by period); a table of entries by year or by another
# field keeps the rows of its first `n` entries. A result that is not about entries has no `n`.
.bb_first_entries <- function(x, n) {
  about <- attr(x, "describe")
  table <- .bb_main(x)
  entry <- c(trend = "name", patterns = "name", cooccurrence = "name", production = "author")[about$kind]
  if (!is.na(entry)) {
    if (identical(about$kind, "trend") && identical(about$what, "documents")) .bad_input("`n` is for a figure of entries; this result has none")
    kept <- table[[entry]] %in% .bb_head(unique(table[[entry]]), n)
  } else if (.bb_is_ranking(x)) {
    place <- if ("period" %in% names(table)) stats::ave(seq_len(nrow(table)), table$period, FUN = seq_along) else seq_len(nrow(table))
    kept <- place <= n
    # The terms of a timing are in the order of their years: its first entries are its most frequent.
    if (identical(about$kind, "trend_topics")) {
      kept <- seq_len(nrow(table)) %in% .bb_head(order(-table$frequency, tolower(table$term), method = "radix"), n)
    }
  } else {
    .bad_input("`n` is for a figure of entries; this result has none")
  }
  x[[1L]] <- table[kept, , drop = FALSE]
  rownames(x[[1L]]) <- NULL
  if (identical(about$kind, "combinations")) attr(x, "describe")$members <- about$members[kept]
  x
}

.bb_draw <- function(x, type, measure, case, label) {
  about <- attr(x, "describe")
  about$tables <- .bb_further(x)
  table <- as.data.frame(x)
  if (nrow(table) == 0L) .no_figure("this result has no rows to plot")
  if (identical(type, "gender")) {
    if (!is.null(measure)) .bad_input("`measure` is not for the comparison by gender")
    return(.gd_plot(about))
  }
  # Pattern panels match names across several tables before formatting labels.
  if (about$kind == "patterns") {
    about$case <- case
  } else if (case == "title") {
    # The columns of names take capitals; those that hold the identifiers of measures or of papers, and DOIs,
    # are read as they are written and stay.
    named <- setdiff(names(table)[vapply(table, is.character, logical(1))],
                     c("period", "zone", "measure", "indicator", "parameter", "kind", "trend", "type", "direction", "what", "table",
                       "id", "doi"))
    table[named] <- lapply(table[named], .bb_title_case)
  }
  # A kind drawn in a file of its own that has types of its own takes `type` itself.
  own <- get0(paste0(".bb_plot_", about$kind), envir = environment(.bb_draw), mode = "function")
  if (!is.null(type) && !is.null(own) && "type" %in% names(formals(own))) {
    if (!is.null(measure)) .bad_input(sprintf("`measure` is not for a result of kind \"%s\"", about$kind))
    return(own(table, about, type = type))
  }
  # The yearly indicators of a field choose their own panels: `measure` names them.
  if (!is.null(measure) && about$kind %in% c("field_status", "keyword_status", "author_status")) {
    if (!is.null(type)) .bad_input(sprintf("`type` is not for a result of kind \"%s\"", about$kind))
    return(own(table, about, measure = measure))
  }
  if (about$kind %in% c("top", "countries", "entries") && !(is.null(type) && is.null(measure))) {
    return(.bb_plot_top_as(table, about, type %||% "bars", label, measure))
  }
  if (!is.null(type) && about$kind == "cooccurrence") {
    if (!is.null(measure)) .bad_input("`measure` is for a keyword_trends() result")
    return(.bb_plot_cooccurrence_as(table, about, type, label))
  }
  # Every kind that takes a type of its own has answered by now. What is left has its one figure and no other:
  # it says so, rather than falling through to the trend of entries `type` and `measure` belong to and being
  # refused as one of those ("`type` and `measure` are for a keyword_trends() result").
  if (!(is.null(type) && is.null(measure))) {
    if (about$kind %in% c("field_status", "keyword_status", "author_status")) {
      .bad_input(sprintf("`type` is not for a result of kind \"%s\"; `measure` names the indicators drawn", about$kind))
    }
    if (!(about$kind == "trend" && !identical(about$what, "documents"))) {
      .bad_input(sprintf("a result of kind \"%s\" has one figure: plot = TRUE, or plot(x), draws it", about$kind))
    }
    return(.bb_plot_trend_as(table, about, type, measure))
  }
  draw <- switch(about$kind, cooccurrence = .bb_plot_cooccurrence, combinations = .bb_plot_combinations,
                 entries = .bb_plot_entries,
                 top = .bb_plot_top, countries = .bb_plot_countries, threshold = .bb_plot_threshold,
                 dominance = .bb_plot_dominance, dominance_factor = .bb_plot_factor, trend = .bb_plot_trend,
                 cited = .bb_plot_cited, describe = .bb_plot_describe, distribution = .bb_plot_distribution,
                 lotka = .bb_plot_lotka, bradford = .bb_plot_bradford, hindex = .bb_plot_hindex,
                 collaboration = .bb_plot_collaboration, growth = .bb_plot_growth, positions = .bb_plot_positions,
                 alphabetical = .bb_plot_alphabetical, turnover = .bb_plot_turnover, teams = .bb_plot_teams,
                 cohorts = .bb_plot_cohorts, gender = .bb_plot_gender, mobility = .bb_plot_mobility)
  # A kind drawn in a file of its own is found by its name: .bb_plot_<kind>().
  if (is.null(draw)) draw <- get0(paste0(".bb_plot_", about$kind), envir = environment(.bb_draw), mode = "function")
  if (is.null(draw)) .no_figure(sprintf("a result of kind \"%s\" has no figure", about$kind))
  draw(table, about)
}

# A name over `width` characters broken at a space onto a second line; a name too long for two lines is cut.
.bb_two_lines <- function(text, width) {
  vapply(text, \(one) {
    if (is.na(one) || nchar(one) <= width) return(one)
    lines <- strwrap(one, width = width)
    if (length(lines) <= 2L) return(paste(lines, collapse = "\n"))
    paste(lines[1L], .bb_short(paste(lines[-1L], collapse = " "), width), sep = "\n")
  }, character(1), USE.NAMES = FALSE)
}

# How a figure of one bar per entry is laid out so that every entry of the result can be read: up to 40 bars
# in one column; more are set in columns side by side (two up to 80, three up to 120, four beyond), each
# column continuing the ranking of the one before, with the text smaller as a column grows past 30 bars.
.bb_bar_layout <- function(rows) {
  columns <- if (rows <= 40L) 1L else min(4L, as.integer(ceiling(rows / 40)))
  per <- as.integer(ceiling(rows / columns))
  column <- (seq_len(rows) - 1L) %/% per + 1L
  from <- (seq_len(columns) - 1L) * per + 1L
  to <- pmin(seq_len(columns) * per, rows)
  list(columns = columns, per = per, scale = min(1, 34 / per),
       column = factor(sprintf("%d to %d", from, to)[column], levels = sprintf("%d to %d", from, to)))
}

# Past 160 bars (four columns of 40) no size of text keeps a name readable on a page: the first 160 are drawn,
# and a message says so and names the figure that draws every entry.
.bb_bars_most <- 160L
.bb_bars_cut <- function(table) {
  if (nrow(table) <= .bb_bars_most) return(table)
  said <- sprintf("the first %d of %s entries are drawn as bars, the most whose names can be read; plot_treemap() draws all of them",
                  .bb_bars_most, format(nrow(table), big.mark = ","))
  message("figure: ", said)
  # Fewer are drawn than were asked for: the figure itself says so, under the bars.
  structure(utils::head(table, .bb_bars_most), cut_said = paste0(toupper(substr(said, 1L, 1L)), substring(said, 2L), "."))
}

.bb_bars <- function(table, label, title, x_title) {
  table$label <- label
  # One bar per name within a period: the period is part of the key, not of the label.
  periodic <- "period" %in% names(table)
  if (!periodic) table <- .bb_bars_cut(table)
  cut_said <- attr(table, "cut_said")
  label <- table$label
  # Keyed on the whole name: two names that shorten alike stay two bars.
  key <- paste(if (periodic) table$period else "", table$name, sep = "\r")
  table$key <- factor(key, levels = rev(unique(key)))
  layout <- .bb_bar_layout(if (periodic) max(table(table$period)) else nrow(table))
  if (!periodic) table$column <- layout$column
  dense <- layout$columns > 1L
  width <- if (periodic || dense) 32L else 45L
  bars <- ggplot2::ggplot(table, ggplot2::aes(x = .data$value, y = .data$key)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.7) +
    # The count a little after the end of its bar, never touching it.
    ggplot2::geom_text(ggplot2::aes(label = .data$label), hjust = 0, nudge_x = 0.012 * max(table$value, na.rm = TRUE),
                       size = (if (periodic || dense) 2.8 else 3.4) * layout$scale) +
    # Room at the end of the bars for the label written there, and no more.
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, (if (dense) 0.1 else 0.06) +
                                                                       (if (dense) 0.34 else 0.025) * max(nchar(as.character(label))))),
                                labels = \(v) format(v, big.mark = ","), n.breaks = if (dense) 3L else NULL) +
    # A long name on two lines; only a name longer than two lines is cut. In columns, on one line.
    ggplot2::scale_y_discrete(labels = \(k) {
      named <- sub("^.*\r", "", k)
      if (dense) .bb_short(named, 30L) else .bb_two_lines(named, width)
    }) +
    ggplot2::labs(title = title, x = x_title, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                   axis.text.y = ggplot2::element_text(size = ggplot2::rel((if (dense) 0.8 else 1) * layout$scale)))
  if (periodic) bars <- bars + ggplot2::facet_wrap(ggplot2::vars(.data$period), scales = "free")
  # Columns of one ranking share the axis of the papers, so that a bar reads the same in each.
  # The last sign of a long count may pass the edge of its column: it is drawn, not cut.
  # By period the panels are the periods: a long ranking of a period is not laid in columns again.
  if (dense && !periodic) {
    bars <- bars + ggplot2::facet_wrap(ggplot2::vars(.data$column), nrow = 1L, scales = "free_y") +
      ggplot2::coord_cartesian(clip = "off")
  }
  if (!is.null(cut_said)) bars <- bars + ggplot2::labs(caption = cut_said)
  bars
}

# The rows a figure of entries shows: every row of the result. `n` in the call of the figure draws fewer.
.bb_plotted <- function(table) table

# The entries of a field by their papers.
.bb_plot_entries <- function(table, about) {
  shown <- .bb_plotted(table)
  shown$value <- shown$papers
  .bb_bars(shown, format(shown$papers, big.mark = ",", trim = TRUE), about$title,
           if (!identical(about$what, "countries")) "Papers"
           else if ("papers_whole" %in% names(table)) "Papers, shared among the countries of the authors"
           else "Papers, by the corresponding author's country")
}

.bb_plot_top <- function(table, about) {
  shown <- .bb_plotted(table)
  shown$value <- shown$papers
  # A ranking that counts no appearances (the cited references) has its share of the papers alone.
  of_all <- "percent_total" %in% names(shown)
  .bb_bars(shown, sprintf("%s (%.1f%%)", format(shown$papers, big.mark = ",", trim = TRUE),
                          if (of_all) shown$percent_total else shown$percent_papers),
           about$title, if (of_all) "Papers (share of all appearances)" else "Papers (share of the papers)")
}

.bb_plot_countries <- function(table, about) {
  if ("period" %in% names(table)) {
    table$name <- table$country
    table$value <- table$papers
    return(.bb_bars(table, sprintf("%s (MCP %.0f%%)", format(table$papers, big.mark = ",", trim = TRUE),
                                   100 * table$mcp_ratio), about$title, "Papers"))
  }
  shown <- .bb_bars_cut(table)
  layout <- .bb_bar_layout(nrow(shown))
  dense <- layout$columns > 1L
  shortened <- make.unique(.bb_short(shown$country, if (dense) 30L else 45L))
  order_of <- rev(shortened)
  long <- data.frame(name = factor(rep(shortened, times = 2L), levels = order_of),
                     kind = factor(rep(c("Single country", "Multiple countries"), each = nrow(shown)),
                                   levels = c("Multiple countries", "Single country")),
                     papers = c(shown$scp, shown$mcp), column = rep(layout$column, times = 2L))
  totals <- data.frame(name = factor(shortened, levels = order_of), papers = shown$papers,
                       label = sprintf("%s (MCP %.0f%%)", format(shown$papers, big.mark = ",", trim = TRUE),
                                       100 * shown$mcp_ratio), column = layout$column)
  bars <- ggplot2::ggplot(long, ggplot2::aes(x = .data$papers, y = .data$name)) +
    ggplot2::geom_col(ggplot2::aes(fill = .data$kind, linetype = .data$kind), colour = "#000000", linewidth = .bb_lw(0.3),
                      width = 0.7) +
    ggplot2::geom_text(data = totals, ggplot2::aes(label = .data$label), hjust = -0.08,
                       size = (if (dense) 2.8 else 3.4) * layout$scale) +
    ggplot2::scale_fill_manual(values = c("Single country" = .bb_palette[1L], "Multiple countries" = .bb_palette[2L])) +
    ggplot2::scale_linetype_manual(values = c("Single country" = "solid", "Multiple countries" = "dashed")) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, if (dense) 1.5 else 0.3)),
                                labels = \(v) format(v, big.mark = ","), n.breaks = if (dense) 3L else NULL) +
    ggplot2::labs(title = about$title, x = "Papers", y = NULL, fill = NULL, linetype = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top", panel.grid.major.y = ggplot2::element_blank(),
                   axis.text.y = ggplot2::element_text(size = ggplot2::rel((if (dense) 0.8 else 1) * layout$scale)))
  if (dense) bars <- bars + ggplot2::facet_wrap(ggplot2::vars(.data$column), nrow = 1L, scales = "free_y")
  bars
}

.bb_plot_threshold <- function(table, about) {
  if (all(table$entries == 0L)) .no_figure("the field has no entry to plot")
  periodic <- "period" %in% names(table)
  long <- data.frame(min_papers = rep(table$min_papers, times = 2L),
                     series = rep(c("Share of entries", "Share of appearances"), each = nrow(table)),
                     percent = c(table$percent_entries, table$percent_total),
                     period = rep(if (periodic) table$period else "", times = 2L))
  lines <- ggplot2::ggplot(long, ggplot2::aes(x = .data$min_papers, y = .data$percent, colour = .data$series,
                                     linetype = .data$series, shape = .data$series)) +
    ggplot2::geom_line(linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(size = .bb_lw(2.6)) +
    ggplot2::scale_colour_manual(values = c("Share of entries" = .bb_palette[1L],
                                            "Share of appearances" = .bb_palette[4L])) +
    ggplot2::scale_x_log10(breaks = unique(table$min_papers)) +
    ggplot2::scale_y_continuous(limits = c(0, 100), labels = \(v) paste0(v, "%")) +
    ggplot2::labs(title = about$title, x = "At least this many papers", y = NULL) +
    .bb_theme() + .bb_legend_top()
  if (periodic) lines <- lines + ggplot2::facet_wrap(ggplot2::vars(.data$period))
  lines
}

.bb_plot_dominance <- function(table, about) {
  curve <- about$curve
  periodic <- "period" %in% names(table)
  value <- if (periodic) NULL else stats::setNames(table$value, table$measure)
  equal <- data.frame(entries_share = c(0, 100), papers_share = c(0, 100))
  lorenz <- ggplot2::ggplot(curve, ggplot2::aes(x = .data$entries_share, y = .data$papers_share)) +
    ggplot2::geom_line(data = equal, linetype = "dashed", colour = .bb_palette[8L], linewidth = .bb_lw(0.5)) +
    ggplot2::geom_area(fill = .bb_palette[1L], alpha = 0.15) +
    ggplot2::geom_line(colour = .bb_palette[1L], linewidth = .bb_lw(0.9)) +
    ggplot2::annotate("text", x = 48, y = 54, label = "Equal shares", angle = 40, size = 3.4, colour = "#555555") +
    ggplot2::annotate("text", x = 72, y = 12, label = "Observed", size = 3.4, colour = .bb_palette[1L]) +
    ggplot2::scale_x_continuous(labels = \(v) paste0(v, "%")) +
    ggplot2::scale_y_continuous(labels = \(v) paste0(v, "%")) +
    ggplot2::coord_equal() +
    ggplot2::labs(title = about$title,
                  subtitle = if (!periodic) {
                    sprintf("Gini %.3f; HHI %.4f; %s entries hold half the appearances", value[["gini"]],
                            value[["hhi"]], format(value[["entries_for_half"]], big.mark = ","))
                  },
                  x = "Entries, fewest papers first", y = "Appearances held") +
    .bb_theme()
  if (periodic) lorenz <- lorenz + ggplot2::facet_wrap(ggplot2::vars(.data$period))
  lorenz
}

.bb_plot_factor <- function(table, about) {
  table$name <- table$author
  table$value <- table$dominance_factor
  .bb_bars(table, sprintf("%.2f (%d of %d)", table$dominance_factor, table$first_authored, table$multi_authored),
           about$title, "Dominance factor (first-authored of multi-authored papers)")
}

.bb_plot_cited <- function(table, about) {
  if (all(is.na(table$citations))) .no_figure("no paper has a citation count to plot")
  shown <- .bb_plotted(table)
  shown$name <- make.unique(shown$paper)
  shown$value <- shown$citations
  .bb_bars(shown, sprintf("%s (%.1f per year)", format(shown$citations, big.mark = ",", trim = TRUE),
                          shown$citations_per_year), about$title, "Citations")
}

.bb_plot_describe <- function(table, about) {
  shown <- table[!is.na(table$percent) & table$section == "Completeness", ]
  shown$name <- sub("^Papers with (an? )?", "", shown$measure)
  shown$name <- .bb_sentence(shown$name)
  count <- shown$value
  shown$value <- shown$percent
  .bb_bars(shown, sprintf("%.1f%% (%s)", shown$percent, format(count, big.mark = ",", trim = TRUE)),
           about$title, "Percent of papers")
}

.bb_plot_trend <- function(table, about, measure = "papers") {
  axis <- .bb_trend_axis(table, measure)
  table$papers <- axis$value
  names_shown <- unique(table$name)
  # A panel title is wrapped on lines of 22 characters, so it keeps a name whole where a legend shortens it:
  # "ACM Conference on Innovation and Technology in Computer Science Education (ITiCSE)" is read whole.
  shortened <- make.unique(.bb_short(names_shown, if (length(names_shown) > 8L) 90L else 40L))
  table$name <- factor(shortened[match(table$name, names_shown)], levels = shortened)
  # A dropped year breaks every observed line and every smoothing window.
  table$run <- .ft_runs(table$name, table$year)
  rolling <- .bb_drawing$rolling
  if (!is.null(rolling) && length(names_shown) > 1L) {
    table$papers <- .bb_rolled(table$papers, table$run, rolling, table$year)
    .bb_drawing$rolled <- TRUE
  }
  # Small panels (more than eight entries) have room for three years on the axis.
  base <- ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$papers)) +
    axis$scale + .bb_year_axis(n = if (length(names_shown) > 8L) 3L else 5L) +
    ggplot2::labs(title = about$title, x = NULL, y = axis$title,
                  caption = if (!is.null(rolling) && length(names_shown) > 1L) {
                    sprintf("Lines: the mean of %d years centred on each year.", rolling)
                  }) +
    .bb_theme()
  if (length(names_shown) == 1L) {
    # A year missing from the table (no paper, or left out) is a gap: the line joins consecutive years only.
    if (!is.null(rolling)) {
      # The years as points, and the rolling mean as the line through them.
      table$rolled <- .bb_rolled(table$papers, table$run, rolling, table$year)
      .bb_drawing$rolled <- TRUE
      return(base + ggplot2::geom_point(colour = "#999999", size = .bb_lw(1.8)) +
               ggplot2::geom_line(ggplot2::aes(y = .data$rolled, group = .data$run), data = table,
                                  colour = .bb_palette[1L], linewidth = .bb_lw(1.1), na.rm = TRUE) +
               ggplot2::labs(caption = sprintf("Points: each year. Line: the mean of %d years centred on each year.", rolling)))
    }
    return(base + ggplot2::geom_line(ggplot2::aes(group = .data$run), data = table, colour = .bb_palette[1L],
                                     linewidth = .bb_lw(0.9)) +
             ggplot2::geom_point(colour = .bb_palette[1L], size = .bb_lw(2)))
  }
  if (length(names_shown) > 8L) {
    return(base + ggplot2::geom_line(ggplot2::aes(group = .data$run), colour = .bb_palette[1L], linewidth = .bb_lw(0.8), na.rm = TRUE) +
             .bb_panels(width = 22L) + .bb_panel_titles())
  }
  base +
    ggplot2::geom_line(ggplot2::aes(colour = .data$name, linetype = .data$name, group = .data$run), linewidth = .bb_lw(0.8), na.rm = TRUE) +
    ggplot2::geom_point(ggplot2::aes(colour = .data$name, shape = .data$name), size = .bb_lw(2), na.rm = TRUE) +
    ggplot2::scale_colour_manual(values = .bb_palette[seq_along(names_shown)]) +
    ggplot2::scale_shape_manual(values = c(16, 17, 15, 3, 4, 8, 18, 1)[seq_along(names_shown)]) +
    .bb_legend_top()
}

# A trend of entries by year, drawn as `type` with `measure` on the y axis.
.bb_plot_trend_as <- function(table, about, type, measure) {
  if (!(about$kind == "trend" && about$what != "documents")) {
    .bad_input("`type` and `measure` are for a keyword_trends() result of entries by year")
  }
  types <- c("lines", "highlight", "panels", "citations", "bubble", "index", "distribution")
  measures <- c("papers", "percent", "rank")
  type <- type %||% "lines"
  if (!(is.character(type) && length(type) == 1L && type %in% types)) {
    .bad_input(sprintf("`type` must be one of %s", paste(dQuote(types, FALSE), collapse = ", ")))
  }
  measured <- type %in% c("lines", "highlight", "panels", "citations")
  if (!is.null(measure) && !measured) {
    .bad_input(sprintf("`measure` is not used by type = \"%s\"", type))
  }
  measure <- measure %||% if (type == "highlight") "rank" else "papers"
  if (!(is.character(measure) && length(measure) == 1L && measure %in% measures)) {
    .bad_input(sprintf("`measure` must be one of %s", paste(dQuote(measures, FALSE), collapse = ", ")))
  }
  switch(type,
         lines = .bb_plot_trend(table, about, measure),
         highlight = .bb_plot_trend_highlight(table, about, measure),
         panels = .bb_plot_trend_panels(table, about, measure),
         citations = .bb_plot_trend_citations(table, about, measure),
         bubble = .bb_plot_trend_bubble(table, about),
         index = .bb_plot_trend_index(table, about),
         distribution = .bb_plot_trend_distribution(table, about))
}

# The y axis of a trend: the column, its title and its scale. Places run from 1 at the top.
.bb_trend_axis <- function(table, measure) {
  title <- c(papers = "Papers", percent = "% of the year's papers",
             rank = "Place among the entries shown")[[measure]]
  scale <- if (measure == "rank") {
    ggplot2::scale_y_reverse(breaks = \(limits) unique(round(pretty(limits))))
  } else if (measure == "papers") {
    # A count and a share start at 0, so that the height of a line is its size.
    ggplot2::scale_y_continuous(breaks = .bb_whole_breaks(), labels = \(v) format(v, big.mark = ","),
                                limits = c(0, NA), expand = ggplot2::expansion(mult = c(0, 0.05)))
  } else {
    ggplot2::scale_y_continuous(labels = \(v) format(v, big.mark = ","), limits = c(0, NA),
                                expand = ggplot2::expansion(mult = c(0, 0.05)))
  }
  list(value = table[[measure]], title = title, scale = scale)
}

# A panel per entry: the entry drawn strongly over every other entry in grey, the
# points sized by the citations per paper of that year (Ranking.Rmd of the user).
.bb_plot_trend_highlight <- function(table, about, measure) {
  # A place exists only in a year with papers: the line of an entry joins those
  # years, passing over the ones without, so it is not broken into pieces.
  if (measure == "rank") table <- table[table$papers > 0L, ]
  axis <- .bb_trend_axis(table, measure)
  table$name <- .bb_trend_names(table, width = 60L)  # three lines of the panel title
  table$value <- axis$value
  behind <- data.frame(year = table$year, value = table$value, other = table$name)
  cited <- any(!is.na(table$citations_per_paper))
  marked <- table[table$papers > 0L, ]
  drawn <- ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$value)) +
    ggplot2::geom_line(data = behind, ggplot2::aes(group = .data$other), colour = "#999999", linewidth = .bb_lw(0.5),
                       alpha = 0.5, na.rm = TRUE) +
    ggplot2::geom_line(colour = .bb_palette[1L], linewidth = .bb_lw(1.2), na.rm = TRUE)
  drawn <- if (cited) {
    drawn + ggplot2::geom_point(data = marked, ggplot2::aes(size = .data$citations_per_paper), shape = 21,
                                colour = "#000000",
                                fill = "white", stroke = .bb_lw(0.8), na.rm = TRUE) +
      ggplot2::scale_size_continuous(range = c(.bb_lw(1.2), .bb_lw(5)), name = "Citations per paper")
  } else {
    drawn + ggplot2::geom_point(data = marked, shape = 21, colour = "#000000", fill = "white", size = .bb_lw(2),
                                stroke = .bb_lw(0.8), na.rm = TRUE)
  }
  drawn + axis$scale +
    .bb_panels(position = "bottom", width = 23L) +
    .bb_year_axis(position = "top") +
    ggplot2::labs(title = about$title, x = NULL, y = axis$title) +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), legend.position = "bottom",
                   strip.background = ggplot2::element_rect(fill = "#000000", colour = NA),
                   panel.spacing.x = ggplot2::unit(6, "mm"), panel.spacing.y = ggplot2::unit(3, "mm"),
                   strip.text = ggplot2::element_text(colour = "white", face = "bold", size = ggplot2::rel(0.52),
                                                      lineheight = 0.8,
                                                      margin = ggplot2::margin(0.7, 0.5, 0.7, 0.5, "mm")))
}

# A panel per entry on its own scale, with the straight line fitted to its years.
.bb_plot_trend_panels <- function(table, about, measure) {
  axis <- .bb_trend_axis(table, measure)
  table$name <- .bb_trend_names(table, width = 48L)  # three lines of the panel title
  table$value <- axis$value
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$value)) +
    ggplot2::geom_line(colour = "#000000", linewidth = .bb_lw(0.5), na.rm = TRUE) +
    ggplot2::geom_point(colour = "#000000", size = .bb_lw(1), na.rm = TRUE) +
    ggplot2::geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = .bb_palette[1L], linewidth = .bb_lw(0.8),
                         linetype = "longdash", na.rm = TRUE) +
    axis$scale +
    .bb_panels(scales = "free_y") + .bb_year_axis() +
    ggplot2::labs(title = about$title, subtitle = "Dashed: the straight line fitted to the years",
                  x = NULL, y = axis$title) +
    .bb_theme() + .bb_panel_titles()
}

# The entries of a trend, shortened, in the order of the table (most frequent first).
.bb_trend_names <- function(table, width = 40L) {
  names_shown <- unique(table$name)
  shortened <- make.unique(.bb_short(names_shown, width))
  factor(shortened[match(table$name, names_shown)], levels = shortened)
}

# Sequence index plot: a row per entry, most frequent first, and a circle per
# year whose area and shade are the entry's share of that year's papers.
.bb_plot_trend_index <- function(table, about) {
  table$name <- .bb_trend_names(table)
  table$name <- factor(table$name, levels = rev(levels(table$name)))
  table <- table[table$papers > 0L, ]
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$name)) +
    ggplot2::geom_point(ggplot2::aes(size = .data$percent, fill = .data$percent), shape = 21, colour = "#000000",
                        stroke = .bb_lw(0.3)) +
    ggplot2::scale_size_area(max_size = .bb_lw(9), name = "% of the year's papers") +
    ggplot2::scale_fill_gradient(low = "#DCEBF5", high = .bb_palette[1L], name = "% of the year's papers") +
    .bb_year_axis(n = 5L) +
    ggplot2::guides(fill = ggplot2::guide_legend(), size = ggplot2::guide_legend()) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() +
    ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(), legend.position = "bottom")
}

# A row per entry and a point per year: its size is the papers of that year and its
# colour their total citations.
.bb_plot_trend_bubble <- function(table, about) {
  table <- table[table$papers > 0L, ]
  entries <- sort(unique(table$name), decreasing = TRUE)
  table$name <- factor(table$name, levels = entries)
  table$citations <- table$citations_per_paper * table$papers
  cited <- any(!is.na(table$citations))
  points <- if (cited) {
    ggplot2::geom_point(ggplot2::aes(size = .data$papers, colour = .data$citations))
  } else {
    ggplot2::geom_point(ggplot2::aes(size = .data$papers), colour = .bb_palette[1L])
  }
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$name)) +
    points +
    ggplot2::scale_size_area(max_size = .bb_lw(7), name = "Papers", breaks = .bb_whole_breaks(4L)) +
    .bb_year_axis(n = 5L) +
    ggplot2::scale_colour_gradient(low = "#4A6FE3", high = "#D33F6A", name = "Citations", n.breaks = 4L) +
    ggplot2::scale_y_discrete(labels = \(name) .bb_short(name, 42L)) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() +
    # The names are long: the legends go below so the years keep the width.
    ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(), legend.position = "bottom",
                   axis.text.y = ggplot2::element_text(size = ggplot2::rel(0.75)),
                   legend.key.height = ggplot2::unit(2.5, "mm"), legend.key.width = ggplot2::unit(6, "mm"))
}

# Sequence distribution plot: a stacked bar per year, the entries' shares of the
# appearances of the entries shown in that year. The legend lists the entries in
# the order of the bands, from the top.
.bb_plot_trend_distribution <- function(table, about) {
  # Every entry of the result is in the figure: the eight most frequent each as a band of its own, the
  # others together as one band, "Other", named with how many they are.
  entries <- unique(table$name)
  if (length(entries) > length(.bb_palette)) {
    rest <- !(table$name %in% entries[seq_len(8L)])
    other <- sprintf("Other: %d entries", length(entries) - 8L)
    gathered <- stats::aggregate(list(papers = table$papers[rest]), list(year = table$year[rest]), sum)
    table <- rbind(table[!rest, c("year", "name", "papers")], data.frame(year = gathered$year, name = other, papers = gathered$papers))
  }
  table$name <- .bb_trend_names(table)
  shown <- nlevels(table$name)
  years <- sort(unique(table$year))
  in_year <- .bb_sum_by(table$papers, match(table$year, years), length(years))
  table$share <- 100 * table$papers / in_year[match(table$year, years)]
  table <- table[is.finite(table$share), ]
  ggplot2::ggplot(table, ggplot2::aes(x = .data$year, y = .data$share)) +
    ggplot2::geom_col(ggplot2::aes(fill = .data$name), width = 1, colour = "white", linewidth = .bb_lw(0.2)) +
    ggplot2::scale_fill_manual(values = if (length(entries) > length(.bb_palette)) .bb_palette[c(1:7, 9, 8)] else .bb_palette[seq_len(shown)],
                               name = NULL, drop = FALSE) +
    .bb_year_axis(n = 5L, expand = c(0, 0)) +
    ggplot2::scale_y_continuous(expand = c(0, 0), labels = \(v) paste0(v, "%")) +
    ggplot2::labs(title = about$title, x = NULL, y = "Share among the entries shown") +
    .bb_theme() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), legend.position = "right",
                   legend.key.size = ggplot2::unit(3.5, "mm"))
}

.bb_plot_distribution <- function(table, about) {
  # The long tail is cut so the bulk can be read: the values are drawn, smallest first, for as long as they
  # hold no more than 99% of the observations together (and the smallest value always). What is beyond is
  # said under the figure, in a caption, which every way of drawing and saving the figure keeps.
  periodic <- "period" %in% names(table)
  drawn <- table$cumulative_percent <= 99 | !duplicated(if (periodic) table$period else rep("", nrow(table)))
  shown <- table[drawn, ]
  beyond <- table[!drawn, ]
  measured <- if (about$what == "citations") "citations" else "papers"
  number <- \(v) format(v, big.mark = ",", trim = TRUE)
  cut_said <- if (nrow(beyond) > 0L) {
    sprintf("Not drawn: %s of %s %s, with %s %s%s. Drawn: the smallest values, which hold up to 99%% of the %s%s.",
            number(sum(beyond$count)), number(sum(table$count)), about$unit,
            if (min(beyond$value) < max(beyond$value)) sprintf("%s to %s", number(min(beyond$value)), number(max(beyond$value)))
            else number(max(beyond$value)),
            measured, if (measured == about$unit) " each" else "", about$unit, if (periodic) " of each period" else "")
  }
  spread <- ggplot2::ggplot(shown, ggplot2::aes(x = .data$value, y = .data$count)) +
    ggplot2::geom_col(fill = .bb_palette[1L], width = 0.9) +
    ggplot2::scale_y_continuous(labels = \(v) format(v, big.mark = ",")) +
    ggplot2::labs(title = about$title, caption = cut_said,
                  x = if (about$what == "citations") "Citations" else "Papers",
                  y = sprintf("Number of %s", about$unit)) +
    .bb_theme()
  if (periodic) spread <- spread + ggplot2::facet_wrap(ggplot2::vars(.data$period), scales = "free")
  spread
}

.bb_plot_lotka <- function(table, about) {
  long <- data.frame(papers_written = rep(table$papers_written, times = 3L),
                     series = factor(rep(c("Observed", "Lotka, beta = 2", "Fitted"), each = nrow(table)),
                                     levels = c("Observed", "Lotka, beta = 2", "Fitted")),
                     percent = 100 * c(table$proportion, table$theoretical, table$fitted))
  ends <- long[long$papers_written == min(long$papers_written), ]
  ggplot2::ggplot(long, ggplot2::aes(x = .data$papers_written, y = .data$percent, colour = .data$series,
                                     linetype = .data$series)) +
    ggplot2::geom_line(linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(data = long[long$series == "Observed", ], size = .bb_lw(1.8)) +
    ggplot2::scale_colour_manual(values = c("Observed" = .bb_palette[9L], "Lotka, beta = 2" = .bb_palette[4L],
                                            "Fitted" = .bb_palette[1L])) +
    ggplot2::scale_linetype_manual(values = c("Observed" = "solid", "Lotka, beta = 2" = "dashed", "Fitted" = "dotdash")) +
    ggplot2::scale_x_log10() +
    ggplot2::scale_y_log10(labels = \(v) paste0(format(v, scientific = FALSE, drop0trailing = TRUE), "%")) +
    ggplot2::labs(title = about$title, x = "Papers written (log scale)", y = "Authors (log scale)", colour = NULL,
                  linetype = NULL) +
    .bb_theme() +
    ggplot2::theme(legend.position = "top")
}

.bb_plot_bradford <- function(table, about) {
  zones <- about$tables$zones
  ends <- cumsum(zones$sources)
  bands <- data.frame(zone = zones$zone, from = c(1, ends[1:2] + 1), to = ends,
                      label = sprintf("%s\n%s %s\n%.0f%% of papers", zones$zone,
                                      format(zones$sources, big.mark = ",", trim = TRUE),
                                      ifelse(zones$sources == 1, "source", "sources"), zones$percent_papers),
                      stringsAsFactors = FALSE)
  # A zone without sources has no band to label.
  bands <- bands[zones$sources > 0L, ]
  ggplot2::ggplot(about$curve, ggplot2::aes(x = .data$rank)) +
    ggplot2::geom_vline(xintercept = ends[1:2] + 0.5, linetype = "dotted", colour = .bb_palette[8L], linewidth = .bb_lw(0.5)) +
    ggplot2::geom_line(ggplot2::aes(y = .data$fitted), linetype = "dashed", colour = .bb_palette[4L], linewidth = .bb_lw(0.8)) +
    ggplot2::geom_line(ggplot2::aes(y = .data$cumulative_papers), colour = .bb_palette[1L], linewidth = .bb_lw(0.9)) +
    ggplot2::geom_text(data = bands, ggplot2::aes(x = sqrt(pmax(.data$from, 1) * .data$to), y = 0, label = .data$label),
                       vjust = -0.2, size = 3.2, lineheight = 0.9) +
    # Room at the left for the label of a first zone of one source, which sits on the first rank.
    ggplot2::scale_x_log10(labels = \(v) format(v, big.mark = ",", scientific = FALSE),
                           expand = ggplot2::expansion(mult = c(0.14, 0.05))) +
    ggplot2::scale_y_continuous(labels = \(v) format(v, big.mark = ",")) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(title = about$title, subtitle = "Solid: observed. Dashed: fitted line on the log of the rank.",
                  x = "Source rank (log scale)", y = "Cumulative papers") +
    .bb_theme()
}

.bb_plot_hindex <- function(table, about) {
  shown <- .bb_plotted(table)
  shown$value <- shown$h_index
  .bb_bars(shown, sprintf("h %d, g %d (%s papers)", shown$h_index, shown$g_index,
                          format(shown$papers, big.mark = ",", trim = TRUE)), about$title, "h-index")
}

.bb_plot_collaboration <- function(table, about) {
  yearly <- table[table$period != "all", ]
  if (nrow(yearly) == 0L) {
    yearly <- table
  }
  # Without yearly rows the one row is "all", which has no year: NA, and as.numeric()'s warning is that.
  long <- data.frame(year = rep(suppressWarnings(as.numeric(yearly$period)), times = 2L),
                     series = rep(c("Multi-authored papers", "Collaboration coefficient"), each = nrow(yearly)),
                     value = 100 * c(yearly$degree_of_collaboration, yearly$collaboration_coefficient))
  long$year[is.na(long$year)] <- 0
  ggplot2::ggplot(long, ggplot2::aes(x = .data$year, y = .data$value, colour = .data$series, linetype = .data$series,
                                     shape = .data$series)) +
    ggplot2::geom_line(linewidth = .bb_lw(0.8)) +
    ggplot2::geom_point(size = .bb_lw(2)) +
    ggplot2::scale_colour_manual(values = c("Multi-authored papers" = .bb_palette[1L],
                                            "Collaboration coefficient" = .bb_palette[4L])) +
    .bb_year_axis(n = 5L) +
    ggplot2::scale_y_continuous(limits = c(0, 100), labels = \(v) paste0(v, "%")) +
    ggplot2::labs(title = about$title, x = NULL, y = NULL) +
    .bb_theme() + .bb_legend_top()
}

# The height of the name of the fitted line: above the line's end and the bars of the last fifth of the years.
.bb_growth_label_height <- function(curve) {
  last <- curve$year >= max(curve$year) - 0.2 * diff(range(curve$year))
  top <- max(curve$papers, curve$fitted)
  max(curve$papers[last], curve$fitted[nrow(curve)]) + 0.03 * top
}

.bb_plot_growth <- function(table, about) {
  curve <- about$tables$fitted
  ggplot2::ggplot(curve, ggplot2::aes(x = .data$year)) +
    ggplot2::geom_col(ggplot2::aes(y = .data$papers), fill = .bb_palette[6L], width = 0.8) +
    ggplot2::geom_line(ggplot2::aes(y = .data$fitted), colour = .bb_palette[4L], linewidth = .bb_lw(0.9),
                       linetype = "dashed") +
    # The line named where it ends, where the eye follows it (the subtitle is not drawn: no figure titles). The
    # name ends at the last year and sits above the line's end and above the bars of the last fifth of the years
    # it spans, so that it touches neither.
    ggplot2::annotate("text", x = max(curve$year), y = .bb_growth_label_height(curve),
                      label = "fitted exponential", hjust = 1, vjust = 0, size = 3.2, colour = .bb_palette[4L]) +
    .bb_year_axis(n = 5L) +
    ggplot2::scale_y_continuous(labels = \(v) format(v, big.mark = ",")) +
    ggplot2::labs(title = about$title, subtitle = "Bars: papers per year. Dashed line: fitted exponential growth.",
                  x = NULL, y = "Papers") +
    .bb_theme()
}
