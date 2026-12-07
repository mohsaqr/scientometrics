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
  years <- .bb_number(values)
  near <- is.finite(years) & abs(years - round(years)) <= sqrt(.Machine$double.eps)
  years[near] <- round(years[near])
  years
}

# Publication years as whole calendar years. Missing years stay NA (the caller decides what to do with
# them); an infinite or fractional year is refused, since every verb counts years on a whole-year grid.
.bb_years <- function(values, column = "year") {
  years <- .bb_number(values)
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

# The arguments given under their earlier names. A function that renamed an argument takes `...` in place of
# the earlier name, so that the name is no longer an argument of it, and reads `...` here: `renames` is
# c(earlier = "present"). What comes back is `now`, the values under their present names, and `rest`, whatever
# else `...` held. An earlier name warns (class scientometrics_renamed); given beside its present name
# (`supplied`) it is refused, and so is anything else in `...` unless the function passes it on (`others`).
.earlier_arguments <- function(given, renames, supplied = character(), others = FALSE) {
  named <- names(given) %||% rep("", length(given))
  old <- named %in% names(renames)
  if (!others && any(!old)) {
    .bad_input(sprintf("unused argument%s: %s", if (sum(!old) == 1L) "" else "s",
                       paste(ifelse(nzchar(named[!old]), sprintf("`%s`", named[!old]), "one without a name"),
                             collapse = ", ")))
  }
  now <- given[old]
  names(now) <- unname(renames[named[old]])
  if (length(now) > 0L) {
    clash <- intersect(names(now), supplied)
    if (length(clash) > 0L) {
      .bad_input(sprintf("`%s` is the earlier name of `%s`: give `%s` alone", names(renames)[match(clash[1L], renames)],
                         clash[1L], clash[1L]))
    }
    warning(warningCondition(sprintf("the argument %s is now %s; the earlier name goes in the next version",
                                     paste(sprintf("`%s`", named[old]), collapse = ", "),
                                     paste(sprintf("`%s`", names(now)), collapse = ", ")),
                             class = "scientometrics_renamed", call = NULL))
  }
  list(now = now, rest = given[!old])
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
.bb_paper_countries <- function(data, sep = ";") {
  lapply(strsplit(as.character(data$AU_CO), sep, fixed = TRUE), \(co) {
    co <- trimws(unlist(strsplit(co[!is.na(co)], "|", fixed = TRUE)))
    unique(.bb_country_key(co[nzchar(co)]))
  })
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
.bb_tokens <- function(data, what, column = NULL, sep = ";") {
  field <- .bb_column(data, what, column)
  rule <- if (is.null(column)) .bb_rules[[what]] else "tag"
  # References kept as a list (CR) are joined as the readers join them.
  values <- as.character(.bb_flat_field(data[[field]], field))
  rows <- seq_len(nrow(data))
  if (rule %in% c("source", "plain")) {
    term <- if (rule == "source") gsub(",", "", values, fixed = TRUE) else values
    # An empty or blank cell holds no entry.
    keep <- !is.na(term) & nzchar(trimws(term))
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
  parts <- strsplit(values, sep, fixed = TRUE)
  if (rule == "affiliation") parts[lengths(parts) == 0L] <- "NA"
  per_paper <- lengths(parts)
  row <- rep.int(rows, per_paper)
  term <- unlist(parts, use.names = FALSE)
  if (is.null(term)) term <- character()
  term <- .bb_on_unique(term, \(written) {
    switch(rule,
           author = .bb_trim(written, "(^[[:space:]]+|[[:space:]]+$)", global = TRUE),
           affiliation = .bb_trim(written, "^\\s+", global = FALSE),
           tag = trimws(.bb_squash(written)))
  })
  keep <- !is.na(term) & nzchar(term)
  # `frame`: the papers counted, without the repeated records a tag rule drops.
  tokens <- list(row = row[keep], term = term[keep], per_paper = per_paper, frame = rows)
  if (rule != "author") return(tokens)
  # The byline is the authors written on it: a blank entry ("Berg A; ") is no author, nor is a missing byline.
  # `per_paper` and `first` have one value for each paper: its authors, and the first of them (NA for none).
  tokens$per_paper <- tabulate(tokens$row, nbins = length(rows))
  tokens$first <- tokens$term[match(rows, tokens$row)]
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
  sums[as.integer(rownames(grouped))] <- grouped[, 1L]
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
  if (identical(spellings, folded)) return(term)
  code <- match(term, spellings)
  used <- tabulate(code, nbins = length(spellings))
  # The most used spelling of each entry; the first in sort order among equals.
  best <- order(folded, -used, spellings, method = "radix")
  first <- best[!duplicated(folded[best])]
  # By match(), since an empty text names no element of a vector.
  spellings[first][match(folded, folded[first])][code]
}

.bb_count <- function(term) {
  term <- .bb_one_spelling(term)
  levels <- sort(unique(term))
  code <- match(term, levels)
  papers <- tabulate(code, nbins = length(levels))
  by_count <- order(-papers, method = "radix")
  list(name = levels[by_count], papers = papers[by_count], code = match(code, by_count))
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
  entries <- unique(term)
  code <- match(term, entries)
  size <- tabulate(code, nbins = length(entries))
  # Each entry's papers, most cited first, and each paper's place among them.
  by_citations <- order(code, -cited[row], method = "radix")
  sorted <- cited[row][by_citations]
  group <- code[by_citations]
  place <- seq_along(sorted) - rep.int(cumsum(size) - size, size)
  running <- cumsum(sorted)
  before <- c(0, running[cumsum(size)])[seq_along(size)]
  together <- running - rep.int(before, size)
  years <- all_years[row]
  by_year <- order(code, years, method = "radix")
  first_year <- years[by_year][cumsum(size) - size + 1L]
  first_year[as.vector(rowsum(as.integer(is.na(years)), code, reorder = TRUE)) > 0L] <- NA_real_
  h <- as.vector(rowsum(as.integer(sorted >= place), group, reorder = TRUE))
  table <- data.frame(name = entries, h_index = h,
                      g_index = as.vector(rowsum(as.integer(together >= place^2), group, reorder = TRUE)),
                      # An author whose first paper is after `current_year` has no years of career yet.
                      m_index = ifelse(current_year >= first_year, h / (current_year - first_year + 1), NA_real_),
                      i10_index = as.vector(rowsum(as.integer(sorted >= 10), group, reorder = TRUE)),
                      citations = as.vector(rowsum(sorted, group, reorder = TRUE)),
                      papers = size, first_year = first_year, stringsAsFactors = FALSE)
  if (authors) {
    # h-frac: the h-index of the citations of each paper shared among its authors.
    shared <- cited[row] / team
    by_share <- order(code, -shared, method = "radix")
    h_frac <- as.vector(rowsum(as.integer(shared[by_share] >= place), code[by_share], reorder = TRUE))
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
  place <- stats::ave(seq_along(sorted), group, FUN = seq_along)
  as.integer(.bb_sum_by(as.numeric(sorted >= place), group, groups))
}

# The entries of a field, one row each: their papers and what those papers carry.
.bb_describe_entries <- function(data, what, n, column, sep, remove) {
  counted <- .bb_table(data, what, column, sep, remove, "describe")
  entries <- length(counted$name)
  # A paper that names an entry twice is one paper of that entry.
  held <- unique(data.frame(row = counted$row, code = counted$code))
  papers <- tabulate(held$code, nbins = entries)
  table <- data.frame(name = counted$name, papers = papers, percent_papers = 100 * papers / nrow(data),
                      stringsAsFactors = FALSE)
  if ("PY" %in% names(data)) {
    year <- .bb_number(data$PY)[held$row]
    dated <- !is.na(year)
    by_code <- \(summary) {
      found <- tapply(year[dated], factor(held$code[dated], levels = seq_len(entries)), summary)
      as.numeric(found)
    }
    table$first_year <- by_code(min)
    table$last_year <- by_code(max)
    table$active_years <- by_code(\(years) length(unique(years)))
  }
  if ("AU" %in% names(data) && !(what == "authors" && is.null(column))) {
    authors <- .bb_tokens(data, "authors", NULL, sep)
    written <- unique(merge(held, data.frame(row = authors$row, author = .bb_one_spelling(authors$term)), by = "row")[c("code", "author")])
    table$authors <- tabulate(written$code, nbins = entries)
  }
  if ("TC" %in% names(data)) {
    cited <- .bb_number(data$TC)[held$row]
    known <- !is.na(cited)
    with_count <- tabulate(held$code[known], nbins = entries)
    table$citations <- .bb_sum_by(ifelse(known, cited, 0), held$code, entries)
    table$citations_per_paper <- ifelse(with_count > 0L, table$citations / with_count, NA_real_)
    table$uncited_percent <- ifelse(with_count > 0L, 100 * .bb_sum_by(as.numeric(known & cited == 0), held$code, entries) / with_count,
                                    NA_real_)
    table$h_index <- .bb_h_by(cited, held$code, entries)
  }
  table <- table[order(-table$papers, table$name, method = "radix"), ]
  table <- cbind(rank = rank(-table$papers, ties.method = "min"), table)
  rownames(table) <- NULL
  shown <- .bb_head(table, n)
  .bb_result(shown, "entries", what, sprintf("%s: %s of %s", tools::toTitleCase(.bb_label(what, column)),
                                             format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ",")),
             ranking = TRUE)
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
#' hands over every table of the set, further tables included, as a named
#' list.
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
#' @seealso [get_results()] for every table of the set; [keyword_descriptives()],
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
.bb_main_names <- c(top = "frequencies", threshold = "thresholds", dominance = "concentration", trend = "trends",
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
#' result and hand over its tables; [get_results()] hands over all of them at
#' once.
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
#' @param x,object A `scientometrics_result`.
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
#' @param combined For a figure of several panels: `TRUE` (the default) for
#'   the panels in one figure, `FALSE` for one figure per panel (the periods
#'   of `every`, the entries of [plot_panels()], the indicators of a
#'   comparison). A figure of one panel is the same either way. For a
#'   [field_trends()], [vocabulary_trends()] or [authorship_trends()] result:
#'   `TRUE` (default) draws one figure with a panel per indicator; `FALSE`
#'   gives one figure per section, a list named by section that prints them
#'   one after the other.
#' @param label For `type = "marimekko"`, what is written in each tile:
#'   `"percent"` (default: the entry's share of the appearances shown, or of
#'   its column for two things), `"count"` (its papers) or `"none"`.
#' @param type For `plot()` of a [keyword_trends()] result of entries by year,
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
#'   [utils::tail()]. Otherwise unused.
#'
#' @return `print()`: `x`, invisibly. `summary()`: a base data frame, one row
#'   per table of the result, with `result` (the kind of result, such as
#'   `"top"` or `"trend"`), `table` (what was counted, such as `"authors"`),
#'   `table` (the name of the table, as [get_results()] and
#'   `as.data.frame(table =)` take it), `rows` and `columns` (the names of its
#'   columns, separated by commas). `head()` and `tail()`: a base data frame,
#'   the first or last `n` rows of the main table. `as.data.frame()`: a base
#'   data frame, the main table or the table named by `table`. `plot()`: a
#'   `ggplot` object; with `combined = FALSE`, a list of them, one per section.
#'   `as.data.frame()` raises `scientometrics_bad_input` when `table` is not one
#'   non-empty string or names no table of the result.
#'
#' @seealso [get_results()] for every table at once; [plot_save()] to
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
#' @name scientometrics_result
NULL

#' Take the tables of a result as data frames
#'
#' @description
#' `get_results()` returns the tables of any result of the package as base
#' data frames. Called with the result alone it returns the data frame itself
#' when the result holds one table, and a named list of data frames when it
#' holds several; with the name of a table it returns that table. It answers
#' two questions without reaching into the object: which tables a result
#' holds, and what is in each.
#'
#' It takes four kinds of object. A single result (`scientometrics_result`,
#' from any verb) gives its own tables: the main table first, under the name
#' of what it holds (`"frequencies"`, `"trends"` ...), then its further
#' tables (`"tests"`, `"summary"` ...). A set of results, one per field
#' (`scientometrics_tables`, from a verb called without `table`), and the
#' result of [data_descriptives()] give the main table of each result under the name
#' of the result (`"authors"`; `"frequencies_authors"` in an analysis), and
#' each further table under the name of the result and of the table joined by
#' `_` (`"distribution_authors_summary"`). A network built by
#' [networks()] (`scientometrics_network`) gives `"nodes"`, `"edges"`,
#' `"measures"` (when centralities were computed), `"properties"` and
#' `"construction"`.
#'
#' @param x A result of the package: a `scientometrics_result`, a
#'   `scientometrics_tables`, the result of a subject such as [keywords()], the
#'   result of [data_descriptives()], a network built by [networks()] or a
#'   comparison of groups ([compare]), whose tables have the column `group`; or
#'   the list of tables `get_results()` itself returned, to take one of them
#'   by its name.
#' @param analysis The name of one table, as `summary(x)` lists the tables of
#'   a single result in its column `table`; for the result of a subject, such as [keywords()], the name of one
#'   of its analyses. Default `NULL`: every table.
#' @param table For the result of a subject: another table of the analysis
#'   named, such as `"tests"`, in place of its main table. Default `NULL`.
#' @param measure For a table of indicators ([field_trends()],
#'   [vocabulary_trends()], [authorship_trends()]): the indicators or sections whose
#'   rows are wanted, such as `"concentration"` or
#'   `c("papers", "references")`, as `plot(x, measure = )` reads them. Default
#'   `NULL`: every row.
#'
#' @return Each table is a base data frame that also has the class
#'   `scientometrics_table`, so that a Quarto or R Markdown document shows it
#'   as a table (numbers rounded, long text shortened, a wide table scrolling)
#'   and not as console text; in code it is a data frame like any other. It
#'   holds every row; printed, it is shown by the rule of
#'   [print.scientometrics_table_list()], as the result itself is: whole up
#'   to 50 rows, a longer one to its first 20 rows (or the `n` asked for) with
#'   the call that shows them all, `print(x, n = "all")`. With `x` alone: for a
#'   single result that holds one table, that data frame; for a single result
#'   that holds several tables, and for every other kind of result (a set of
#'   results, an analysis, a network, the result of a subject), a named list of
#'   data frames, one per table, named as above. With `analysis`, the one data
#'   frame of that name, as the verb made it: for a single result, one row per
#'   entry, year or measure, as the help of the verb describes. Raises `scientometrics_bad_input` when `x` is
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
#' tables <- get_results(spread)
#' names(tables)
#' get_results(spread, analysis = "summary")
#' # The analyses of a subject: each table is named by its analysis.
#' writers <- authors(papers, analysis = c("descriptives", "trends"))
#' tables <- get_results(writers)
#' names(tables)
#' get_results(writers, analysis = "trends")
#' @export
get_results <- function(x, analysis = NULL, measure = NULL, table = NULL) {
  if (inherits(x, "scientometrics_bundle")) return(.bundle_get(x, analysis, measure, table))
  if (inherits(x, "scientometrics_comparison")) return(.cp_get(x, analysis, measure, table))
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
    return(structure(tables, class = c("scientometrics_table_list", "list")))
  }
  .bb_one_string(what, "analysis")
  if (!what %in% names(tables)) {
    .bad_input(sprintf("there is no table \"%s\"; there are %s", what, paste(sprintf("\"%s\"", names(tables)), collapse = ", ")))
  }
  if (is.null(measure)) return(tables[[what]])
  .bb_measured_rows(tables[[what]], tables, measure)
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
  } else {
    .bad_input("`x` must be a result of the package")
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

#' Show the tables of a result
#'
#' `get_results()` called without the name of a table, on a result that has
#' several, returns them all as a named list, and with the name of a table
#' that table alone. Printed, a table is shown by the rule every result of
#' the package is shown by, in the console and in a document alike: a ranking
#' whole, since its rows are the `n` entries asked for; any other table whole
#' when it has at most 50 rows (or `n`, when more were asked for), and a
#' longer one to its first 20 rows (or `n`), with a line that says how many
#' more there are and the call that shows them all. A table of measures is
#' shown whole. The tables themselves are whole: only what is printed is cut.
#'
#' @param x The tables of a result, or one of them, from [get_results()].
#' @param n How many rows of each table to show: a whole number of 1 or more,
#'   or `Inf` or `"all"` for every row, which are then all printed whatever
#'   `options(max.print)` says. Default `NULL`: as above.
#' @param ... Passed on to `print()` of a data frame.
#'
#' @return `print()`: `x`, invisibly. `as.data.frame()`: one table, a data
#'   frame. Raises `scientometrics_bad_input` when `n` is not a whole number
#'   of 1 or more, `Inf` or `"all"`, or `table` names no table of the list.
#'
#' @examples
#' papers <- data.frame(AU = c("KIM J;LEE A", "KIM J", "PARK S", "LEE A"),
#'                      PY = c(2020, 2021, 2022, 2022))
#' spread <- author_distribution(papers)
#' tables <- get_results(spread)
#' tables
#' print(tables, n = "all")
#' # One of them, from the result or from the list.
#' get_results(tables, "summary")
#' # As a data frame: the first table, or one named.
#' as.data.frame(tables)
#' as.data.frame(tables, table = "summary")
#' @export
print.scientometrics_table_list <- function(x, n = NULL, ...) {
  if (!is.null(n)) n <- .bb_n(n)
  tables <- unclass(x)
  invisible(lapply(names(tables), \(name) {
    cat(sprintf("%s: %s rows\n", name, format(nrow(tables[[name]]), big.mark = ",")))
    .bb_print_table(tables[[name]], n, name, ...)
    cat("\n")
  }))
  invisible(x)
}

#' @rdname print.scientometrics_table_list
#' @param row.names,optional Unused; as in [base::as.data.frame()].
#' @param table For `as.data.frame()`, the name of the table wanted. Default
#'   `NULL`: the first, the main table of the result.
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

#' @rdname print.scientometrics_table_list
#' @export
print.scientometrics_table <- function(x, n = NULL, ...) {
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
    .bad_input("`measure` chooses indicators or sections: this table has no column `indicator`")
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

.bb_print_growth <- function(x, table) {
  lines <- .bb_growth_lines(x, table)
  cat(sprintf("  %-*s  %*s  %s", max(nchar(lines$what)), lines$what, max(nchar(lines$value)), lines$value, lines$detail),
      sep = "\n")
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
print.scientometrics_result <- function(x, n = NULL, ...) {
  if (!is.null(n)) n <- .bb_n(n)
  table <- as.data.frame(x)
  cat(attr(x, "describe")$title, "\n", sep = "")
  if (identical(attr(x, "describe")$kind, "describe") && "section" %in% names(table)) return(invisible(.bb_print_corpus(x, table)))
  if (identical(attr(x, "describe")$kind, "growth") && "measure" %in% names(table)) return(invisible(.bb_print_growth(x, table)))
  if (attr(x, "describe")$kind %in% c("field_status", "keyword_status", "author_status") && "trend" %in% names(table)) return(invisible(.ft_print(x)))
  # Each table to the rows of the one rule of the package (.bb_rows_of()): a ranking whole, any other table
  # whole up to 50 rows, a longer one to its first 20 (or the `n` its verb was called with) and a line that
  # says how many more there are.
  tables <- .bb_tables(x)
  invisible(lapply(seq_along(tables), \(at) {
    if (at > 1L) cat(sprintf("\n%s:\n", names(tables)[at]))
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
  named <- grepl("^(first|last|start|end)$|period|(^|_)(used|burst|cited)(_|$)", tolower(name))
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
#' `1/i` for the author in place `i` (`"harmonic"`; Hagen, 2008),
#' `N - i + 1` among `N` authors (`"arithmetic"`; Van Hooydonk, 1997),
#' `2^(1 - i)` (`"geometric"`; Egghe et al., 2000), or the weights of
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
  table <- data.frame(rank = rank(-counted$papers, ties.method = "min"),
                      name = counted$name,
                      papers = counted$papers,
                      percent_papers = 100 * counted$papers / n_papers,
                      percent_total = 100 * counted$papers / total,
                      cumulative_percent = 100 * cumsum(counted$papers) / total,
                      stringsAsFactors = FALSE)
  if (what == "authors" && is.null(column)) {
    table$papers_fractional <- as.vector(rowsum(counted$share, counted$code, reorder = TRUE))
  }
  shown <- .bb_head(table, n)
  .bb_result(shown, "top", what,
             sprintf("Top %s: %s of %s, %s appearances in %s papers", .bb_label(what, column),
                     format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ","),
                     format(total, big.mark = ","), format(n_papers, big.mark = ",")), ranking = TRUE)
}

# ---- thresholds ----------------------------------------------------------

#' Count the entries of a field that reach each number of papers
#'
#' @description
#' `keyword_thresholds()` counts, for each threshold, the entries of one field with
#' that many papers or more, and the share of all entries and of all
#' appearances they hold. It answers questions such as "how many journals
#' published ten papers or more, and what part of the corpus do they carry?"
#' and shows how thin the tail of a field is.
#'
#' The entries are counted as [keyword_descriptives()] counts them: one appearance per
#' paper that names the entry. For a threshold `k`, `entries` is the number of
#' entries with `k` appearances or more and `papers` the sum of their
#' appearances; the percentages divide these by all entries and by all
#' appearances of the field.
#'
#' @inheritParams keyword_descriptives
#' @param min_papers The thresholds: whole numbers of 1 or more, in any order;
#'   repeated values are counted once. Default `c(1, 2, 5, 10, 20, 50, 100)`.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @return A `scientometrics_result`. Its table `get_results(x, "thresholds")`
#'   (also `as.data.frame(x)`) has one row per threshold, smallest first:
#'   `min_papers` (the threshold), `entries` (entries with at least that many
#'   appearances), `percent_entries` (of all entries), `papers` (the
#'   appearances of those entries) and `percent_total` (of all appearances).
#'   With `every`, a first column `period`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows; the field's column (or `column`)
#'   is absent; `min_papers` is empty, missing or not whole numbers of 1 or
#'   more; `sep` is not one non-empty string; or `span` or `every` is not valid.
#'
#' @examples
#' papers <- data.frame(
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A", "CHO M", "KIM J", "PARK S")
#' )
#' source_thresholds(papers, min_papers = c(1, 2, 3))
#' author_thresholds(papers, min_papers = c(1, 2, 3))
#' @seealso [keyword_descriptives()] for the entries themselves; [keyword_concentration()]
#'   and [keyword_distribution()] for how unevenly the papers are spread.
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
                      percent_entries = 100 * (length(ascending) - below) / length(ascending),
                      papers = held,
                      percent_total = 100 * held / sum(ascending))
  .bb_result(table, "threshold", what,
             sprintf("%s with at least n papers: %s entries, %s appearances", .bb_sentence(.bb_label(what, column)),
                     format(length(ascending), big.mark = ","), format(sum(ascending), big.mark = ",")))
}

.bb_sentence <- function(text) paste0(toupper(substr(text, 1L, 1L)), substr(text, 2L, nchar(text)))

# ---- concentration ----------------------------------------------------------

#' Measure how concentrated the papers are among the entries of a field
#'
#' @description
#' `keyword_concentration()` measures how unevenly the appearances of one field are
#' spread over its entries: whether a few journals, authors or keywords hold
#' most of the corpus, or many share it evenly. It returns the Gini
#' coefficient, the Herfindahl-Hirschman index and its number of equivalent
#' entries, the share held by the top entries, and the fewest entries that
#' hold half of the appearances.
#'
#' The entries are counted as [keyword_descriptives()] counts them. With `x_i` the
#' appearances of entry `i`, sorted from least to most, `n` entries and `T`
#' appearances in all:
#'
#' * `gini`, the Gini coefficient (Gini, 1912), the area between the Lorenz
#'   curve (Lorenz, 1905) and the line of equality, doubled:
#'   \deqn{G = \frac{\sum_{i=1}^{n} (2i - n - 1) x_i}{n T},}{G = sum((2i - n - 1) x_i) / (n T),}
#'   0 when every entry has as many appearances, nearing `(n - 1) / n` as one
#'   entry holds nearly all;
#' * `hhi`, the Herfindahl-Hirschman index (Hirschman, 1964), the sum of the
#'   squared shares \eqn{\sum (x_i / T)^2}{sum((x_i / T)^2)}, from `1 / n` to 1;
#' * `effective_entries`, `1 / hhi`: the number of entries of equal size that
#'   would be as concentrated;
#' * `top_<p>_percent_share`, for each proportion `p` of `share`: the percentage
#'   of appearances held by the `ceiling(p n)` largest entries, at least one;
#' * `entries_for_half`, the fewest entries that hold half of the
#'   appearances, and `percent_entries_for_half`, the same as a percentage of
#'   all entries.
#'
#' With `boot` above 0, `hhi` and `effective_entries` get an interval. It is an
#' interval for the concentration of the literature that the papers are a
#' sample of (the shares the entries would have in all of it), not for the
#' corpus, whose own value has no error. The HHI of a sample is larger than
#' that of the literature it is drawn from, by about `(1 - hhi) / papers`, and
#' a draw of papers with replacement repeats papers, which looks like
#' concentration again. So each of the `boot` draws is measured with the
#' estimate of the HHI that has no such bias, the chance that two different
#' papers name the same entry (Simpson, 1949), and the percentile limits of
#' the draws are moved by the distance between that estimate and the HHI of
#' the corpus, which is the value the draws scatter about (Efron &
#' Tibshirani, 1993). The interval can therefore lie below `value`
#' where the papers are few; its `note` gives the estimate it surrounds. The
#' limits of `effective_entries` are 1 over those of `hhi`, with no upper
#' limit (`Inf`) where the lower limit of `hhi` is 0. In samples of 10 to 760
#' papers from sources with equal shares (10, 50 or 200 sources) and with
#' Zipf shares (500 sources), 1,000 samples each, the 95% interval held the
#' value of the population in 93.5% to 100% of the samples; the percentile
#' interval of the HHI itself held it in 0% to 91% (the simulation is in
#' `tmp/fix/counting/coverage_sim.R` of the source repository).
#'
#' `entries_for_half` gets no interval: the percentile, basic, BCa,
#' bias-shifted and m-out-of-n intervals were tried on the same samples and
#' none held the value of the population reliably (0% of the samples in most
#' cases), because a sample misses the entries with few papers. Its limits
#' are `NA` and its `note` says so. The other measures count the entries, and
#' a resample loses the entries with few papers: they get no interval either.
#' A corpus that is the whole population needs no interval, so the default is
#' none. Each draw has its own random stream (L'Ecuyer-CMRG), so the intervals
#' are the same on one process or several. The caller's kind of random number
#' generator and its state are restored afterwards; with `seed = NULL` the
#' state is that after the one draw that picks the seed.
#'
#' @inheritParams keyword_descriptives
#' @param share The shares of the largest entries to report, as proportions of
#'   the entries: numbers above 0 and up to 1. Default `c(0.01, 0.05, 0.10)`: the
#'   top 1, 5 and 10 percent of entries.
#' @param boot Bootstrap draws for the intervals: a whole number, 0 or more.
#'   Default 0, no intervals.
#' @param conf_level The level of the intervals, between 0 and 1. Default
#'   0.95.
#' @param cores Processes to run the draws on: a whole number, 1 or more.
#'   Default 1. The result does not depend on it. On Windows the draws run on
#'   one process.
#' @param seed A whole number, 0 or more, that makes the draws repeatable.
#'   Default `NULL`: a seed is drawn from the session's generator.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top` for `share`. Any other
#'   argument is refused.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @return A `scientometrics_result`. Its table
#'   `get_results(x, "concentration")` (also `as.data.frame(x)`) has one row
#'   per measure: `measure` (`entries`, `papers` (all appearances), `gini`,
#'   `hhi`, `effective_entries`, one `top_<p>_percent_share` per value of
#'   `share`, `entries_for_half` and `percent_entries_for_half`) and `value`.
#'   With `boot` above 0 it also has `conf_low` and `conf_high`, the bootstrap
#'   interval of `hhi` and `effective_entries` (`NA` for the measures that get
#'   none, and for these two when fewer than two papers name an entry), and
#'   `note`, which says what the interval is for or why there is none; without
#'   `boot` no interval is computed and the three columns are absent. A field without any entry has
#'   `entries` and `papers` of 0 and the other measures `NA`. With `every`, a
#'   first column `period`. `plot()` draws the Lorenz
#'   curve.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows; the field's column (or `column`)
#'   is absent; `share` is not proportions above 0 and up to 1; `boot`, `cores`
#'   or `seed` is not a whole number in its range; `conf_level` is not between
#'   0 and 1; or `sep`, `span` or `every` is not valid. Warns `scientometrics_boot_undefined` when some draws hold
#'   no entry (they are left out of the intervals) and `scientometrics_serial`
#'   when `cores` is above 1 on Windows. Raises `scientometrics_boot_failed`
#'   when a draw fails on another process.
#'
#' @references
#' Efron, B., & Tibshirani, R. J. (1993). *An introduction to the bootstrap*.
#' Chapman & Hall. \doi{10.1201/9780429246593}
#'
#' Gini, C. (1912). *Variabilita e mutabilita*. Tipografia di Paolo Cuppini.
#'
#' Hirschman, A. O. (1964). The paternity of an index. *The American
#' Economic Review, 54*(5), 761-762.
#'
#' Lorenz, M. O. (1905). Methods of measuring the concentration of wealth.
#' *Publications of the American Statistical Association, 9*(70), 209-219.
#' \doi{10.1080/15225437.1905.10503443}
#'
#' Simpson, E. H. (1949). Measurement of diversity. *Nature, 163*, 688.
#' \doi{10.1038/163688a0}
#'
#' @examples
#' papers <- data.frame(
#'   SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B")
#' )
#' source_concentration(papers)
#' source_concentration(papers, share = c(0.5, 1))
#' source_concentration(papers, boot = 50, seed = 1)
#' @seealso [keyword_descriptives()] for the counts; [keyword_thresholds()] and
#'   [keyword_distribution()] for the shape of the counts; [author_dominance()].
#' @name keyword_concentration
#' @usage NULL
.concentration <- function(data, what = NULL,
                             share = c(0.01, 0.05, 0.10), boot = 0, conf_level = 0.95, cores = 1, seed = NULL,
                             column = NULL, sep = ";", span = NULL, every = NULL, remove = NULL, ...) {
  earlier <- .earlier_arguments(list(...), c(top = "share"), if (!missing(share)) "share")$now
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "concentration", if (missing(what)) NULL else what, match.call()))
  }
  share <- earlier$share %||% share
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
                      conf_level, cores, seed)
}

.bb_build_dominance <- function(counted, n_papers, what, column, top, boot = 0, conf_level = 0.95, cores = 1,
                                seed = NULL) {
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
    cell <- unique(data.frame(at = at, code = counted$code))
    times <- tabulate(match(paste(at, counted$code), paste(cell$at, cell$code)), nbins = nrow(cell))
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
                               each = 8 * (2 * population + 2 * length(at)), caller = "concentration"))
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

.bb_boot <- function(reps, one, cores, seed, each = NULL, caller = NULL) {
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
  if (cores == 1) return(lapply(streams, run))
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

#' Measure how often authors lead the multi-authored papers they write
#'
#' @description
#' `author_dominance()` gives, for the most productive authors who lead at
#' least one multi-authored paper, the share of their multi-authored papers
#' on which they are the first author. It answers "who leads the teams they
#' work in, and who mostly joins them?". The table is that of
#' `bibliometrix::dominance()`.
#'
#' The dominance factor of Kumar and Kumar (2008) is the number of
#' multi-authored papers the author writes as first author over the number
#' of multi-authored papers the author writes. Authors are counted as
#' [keyword_descriptives()] counts them. Only authors who are first author of at least
#' one multi-authored paper are kept; the `n` of them with most papers are
#' shown (equal counts in alphabetical order), ordered by dominance factor.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with an `authors` (`AU`)
#'   column in byline order.
#' @param n How many authors, those with most papers: a whole number of 1 or
#'   more, or `Inf` or `"all"` for every one. Default 20.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. Its table
#'   `get_results(x, "dominance_factor")` (also `as.data.frame(x)`) has one
#'   row per author, highest dominance factor first: `author`,
#'   `dominance_factor` (`first_authored / multi_authored`, from 0 to 1),
#'   `papers` (all the author's papers), `single_authored`, `multi_authored`
#'   (`papers - single_authored`), `first_authored` (multi-authored papers as
#'   first author), `rank_papers` (by `papers`, among the authors shown) and
#'   `rank_dominance` (by `dominance_factor`; ties share the lowest rank).
#'   With `every`, a first column `period`. Unlike bibliometrix, a paper
#'   without authors does not turn the single-authored counts into `NA`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows, has no `authors` (`AU`) column, or `n`, `sep`, `span` or `every` is
#'   not valid.
#'
#' @references
#' Kumar, S., & Kumar, S. (2008). Collaboration in research productivity in
#' oil seed research institutes of India. In *Proceedings of the Fourth
#' International Conference on Webometrics, Informetrics and Scientometrics*.
#'
#' @examples
#' # KIM J leads two of three multi-authored papers, LEE A two of three.
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J;CHO M", "LEE A;KIM J", "KIM J", "LEE A;CHO M")
#' )
#' author_dominance(papers)
#' author_dominance(papers, n = 1)
#' @seealso [keyword_descriptives()] for the authors' papers; [authorship_collaboration()] for
#'   team sizes; [keyword_concentration()].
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
  counted <- .bb_table(data, "authors", NULL, sep, remove, "dominance_factor")
  multi <- counted$per_paper > 1L
  # The first author of each paper among the authors counted, whatever the capitals of the name (as .bb_count()
  # joins the spellings). An author left out by `remove` is not among them and leads no row.
  first <- match(toupper(counted$first), toupper(counted$name))
  leads <- tabulate(first[multi], nbins = length(counted$name))
  author <- sort(counted$name[leads > 0L])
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

#' Count papers per year, in all or for the most frequent entries, and test their trends
#'
#' @description
#' `keyword_trends()` follows a corpus over the years. [field_production()]
#' gives the annual production, the papers of each year, as bibliometrix's
#' `summary()` reports it. With a field, it follows the `n` most frequent
#' entries of that field (as [keyword_descriptives()] ranks them over all years) and
#' gives, for each year, their appearances and their share of that year's
#' papers, then tests whether each entry's share rises or falls. It answers
#' "which topics, journals or countries are gaining ground, and which are
#' fading?".
#'
#' The share of a year's papers that name an entry is tested over the years
#' with the Mann-Kendall test (Mann, 1945) and its size is Sen's (1968) slope,
#' as Marrone (2019) and Curiac, Banias and Micea (2022) test the yearly
#' frequency of a topic; [field_trends()] gives the statistics and their
#' sources. Years that depend on each other make the test too ready to find a
#' trend; `serial_p` repeats it after Hamed and Rao's (1998) correction for
#' that dependence, when no year is missing. The odds ratio a year comes
#' from a logistic regression of the papers that name the entry on the year,
#' its interval widened by the scatter of the years around the line
#' (quasi-binomial). A test needs four years with papers or more. The
#' p-values are not adjusted for the number of entries unless `adjust` asks
#' for it. The latest years are still entering the databases (Curiac et al.,
#' 2022): leave an incomplete year out with `span`.
#'
#' @inheritParams keyword_descriptives
#' @param n How many entries to follow over the years, the most frequent over
#'   all years: a whole number of 1 or more, or `Inf` or `"all"` for every one.
#'   Default 20, as everywhere in the package. `n` counts entries, and an entry
#'   takes one row for each year, so the table is `n` times the years long:
#'   printed, it is shown whole up to 50 rows (or `n`), and a longer one to its
#'   first 20 rows (or `n`) with the call that shows them all. The figures draw
#'   the `n` entries. For `field_production()`, which follows the papers and
#'   no entry, `n` is that number of rows shown.
#' @param year The column of publication years. Default `"PY"`, which also
#'   finds the tidy `year` column.
#' @param remove Values left out of the count, for a field (not for
#'   `"documents"`): the search terms of the study or words too general to say
#'   anything. A character vector, or a data frame or file whose first column
#'   holds them. Only a whole value is left out, never part of one; capitals
#'   and spacing are overlooked. The data is not changed, and a message counts
#'   what was left out. Default `NULL`: nothing.
#' @param conf_level The level of the intervals of the tests, between 0 and 1;
#'   a trend is called when its p-value is below `1 - conf_level`. Default
#'   0.95.
#' @param adjust An adjustment of the p-values for the number of entries
#'   tested, if wanted: a method of [stats::p.adjust()] such as `"BH"`.
#'   Default `"none"`: no adjustment is made. When one is asked for, the table
#'   of tests gains `p_adjusted` and the trends are called on it.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @return A `scientometrics_result`. Its table `get_results(x, "trends")`
#'   (also `as.data.frame(x)`) has, for `"documents"`, one row per year with
#'   papers, and for a field, one row per entry and year, every year from the
#'   first to the last of the data. Its columns: `year`; `name` (the entry, or
#'   `"documents"`); `papers` (the papers of the year, or the entry's
#'   appearances in it); `percent` (for `"documents"`, of all papers with a
#'   year; for an entry, its appearances over the papers of that year, 0 in a
#'   year without papers); `rank` (the entry's place among the followed
#'   entries that year, ties sharing the lowest; `NA` without papers; 1 for
#'   `"documents"`); and `citations_per_paper` (the mean `cited_by_count`
#'   (`TC`) of those papers; `NA` without that column, in a year without
#'   papers, or when one of the papers has no count).
#'
#'   For a field with four years of papers or more, a second table
#'   `get_results(x, "tests")` has one row per entry, the fastest risers
#'   first: `name`, `papers` (the papers that name it), `first_year`,
#'   `last_year`, `first_percent` and `last_percent` (its share of the papers
#'   of these years), `slope` (Sen's slope, in percentage points a year),
#'   `slope_low` and `slope_high` (its interval), `tau` (Kendall's tau),
#'   `p_value` (Mann-Kendall), `p_adjusted` (only with `adjust`), `trend`
#'   (`"rising"`, `"falling"` or `"no trend shown"`), `serial_p` (after Hamed
#'   and Rao's correction; `NA` when a year is missing), `holds` (whether a
#'   trend called is still called after that correction; `NA` when none is
#'   called), and `odds_ratio`, `or_low` and `or_high` (the odds ratio a year
#'   and its interval; `NA` for an entry on no paper or on every paper).
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows; the field's column, `column` or the `year` column is absent; the
#'   year column holds no year; `n`, `sep` or `span` is not valid; `remove` is
#'   given for `"documents"`; `conf_level` is not between 0 and 1; `adjust` is
#'   not a method of [stats::p.adjust()]; or the table would pass 20 million
#'   rows (lower `n` or narrow `span`). A message counts the papers without a
#'   year, which are left out. Warns `scientometrics_no_converge` when the
#'   logistic regression of an entry does not converge.
#'
#' @references
#' Curiac, C.-D., Banias, O., & Micea, M. (2022). Evaluating research trends
#' from journal paper metadata, considering the research publication
#' latency. *Mathematics, 10*(2), 233. \doi{10.3390/math10020233}
#'
#' Hamed, K. H., & Rao, A. R. (1998). A modified Mann-Kendall trend test for
#' autocorrelated data. *Journal of Hydrology, 204*(1-4), 182-196.
#' \doi{10.1016/S0022-1694(97)00125-X}
#'
#' Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica,
#' 13*(3), 245-259. \doi{10.2307/1907187}
#'
#' Marrone, M. (2019). Application of entity linking to identify research
#' fronts and trends. *Scientometrics, 122*(1), 357-379.
#' \doi{10.1007/s11192-019-03274-x}
#'
#' Sen, P. K. (1968). Estimates of the regression coefficient based on
#' Kendall's tau. *Journal of the American Statistical Association,
#' 63*(324), 1379-1389. \doi{10.1080/01621459.1968.10480934}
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
#' get_results(topics, analysis = "tests")
#' @seealso [keyword_descriptives()] for the counts over all years; [field_trends()]
#'   for the trends of a whole field; [keyword_descriptives()].
#' @name keyword_trends
#' @usage NULL
.trends <- function(data,
                         what = c("documents", "sources", "authors", "institutions", "countries", "keywords",
                                  "keywords_plus", "document_types"),
                         n = 20, year = "PY", column = NULL, sep = ";", span = NULL, remove = NULL,
                         conf_level = 0.95, adjust = "none") {
  if (inherits(data, "scientometrics_analysis")) {
    return(.bb_taken(data, "trends", if (missing(what) || identical(what, "documents")) NULL else what, match.call(),
                     alone = "production"))
  }
  what <- .bb_arg(what)
  remove <- .bb_remove_list(remove)
  if (what == "documents" && !is.null(remove)) .bad_input("`remove` needs a `what` that has entries, such as \"keywords\"")
  data <- .bb_check(data)
  data <- .bb_span(data, span, year)
  n <- .bb_n(n)
  .bb_one_string(sep, "sep")
  .bb_needs(data, year)
  # Whole years only, whatever column holds them: a year off the grid (2020.5) would match no year of it and its
  # paper would be dropped without a word.
  years <- .bb_years(data[[year]], .bb_tidy_names(year))
  if (all(is.na(years))) .bad_input(sprintf("`%s` holds no year", year))
  if (anyNA(years)) message(sprintf("trends: %d papers without a year are left out", sum(is.na(years))))
  .ft_check_test(conf_level, adjust)
  counted <- if (what == "documents") NULL else .bb_table(data, what, column, sep, remove, "trends")
  .bb_build_trend(counted, years, what, column, n, if ("TC" %in% names(data)) .bb_number(data$TC), conf_level, adjust)
}

.bb_build_trend <- function(counted, years, what, column, n, citations = NULL, conf_level = 0.95, adjust = "none") {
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
  span <- seq(min(years[dated]), max(years[dated]))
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
                              min(span), max(span))))
  }
  # An entry written twice on one paper is one paper of the entry.
  once <- !duplicated(counted$row * (max(counted$code, 0) + 1) + counted$code)
  kept <- counted$code <= followed & dated[counted$row] & once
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
             list(tables = list(tests = .ft_entry_tests(table, span, per_year, conf_level, adjust))))
}

# ---- cited --------------------------------------------------------------

#' List the most cited papers, with citations per year and normalised citations
#'
#' @description
#' `citation_ranking()` orders the papers of a corpus by their citations and gives, for
#' each, its citations per year since publication and its citations
#' normalised by the papers of the same year. It answers "which papers are
#' the most cited, and how do they compare with papers of their own age?".
#' The table is the one `bibliometrix::biblioAnalysis()` returns as
#' `$MostCitedPapers`.
#'
#' The age of a paper counts its year of publication as the first:
#' `citations_per_year` is `citations / (current_year - year + 1)`.
#' `normalized_citations` is the paper's citations over the mean citations of
#' the papers published in the same year, so 1 is the average of its year;
#' papers without a year are compared with each other. It is `NA` for every
#' paper of a year in which one paper has no count. A paper dated after
#' `current_year` (an early-access record) has no age yet: its citations per
#' year are `NA`, and a message counts such papers.
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with a `label` (`SR`), a
#'   `cited_by_count` (`TC`) and a `year` (`PY`) column; a `doi` (`DI`) column
#'   is used when present. Tidy data with an `id` column and no `label` gets a
#'   label made of the first author, the year and the journal.
#' @param n How many papers to return, the most cited first: a whole number of
#'   1 or more, or `Inf` or `"all"` for every one. Default 20.
#' @param current_year The year citations per year are counted to: a whole
#'   number. Default: this year, as bibliometrix does. Set it to make a result
#'   repeatable.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. Its table `get_results(x, "cited")`
#'   (also `as.data.frame(x)`) has one row per paper, most citations first
#'   (papers without a count last), at most `n` rows: `paper` (the label),
#'   `doi` (empty when the data has no DOI column), `citations`,
#'   `citations_per_year` and `normalized_citations`. With `every`, a first
#'   column `period`, and each period's papers ranked on their own.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows; the label, citation or year column is absent; or `n`,
#'   `current_year`, `span` or `every` is not valid.
#'
#' @examples
#' papers <- data.frame(
#'   SR = c("KIM J, 2020, J A", "LEE A, 2020, J A", "CHO M, 2021, J B", "PARK S, 2021, J B"),
#'   DI = c("10.1/a", NA, "10.1/c", "10.1/d"),
#'   TC = c(30, 10, 4, 12),
#'   PY = c(2020, 2020, 2021, 2021)
#' )
#' citation_ranking(papers, current_year = 2026)
#' citation_ranking(papers, n = 2, current_year = 2026)
#' @seealso [keyword_descriptives()] for the citations of the whole corpus; [author_hindex()]
#'   for the h-index of authors and sources; [keyword_descriptives()].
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
  year_mean <- stats::ave(citations, match(years, unique(years)), FUN = mean)
  table <- data.frame(paper = as.character(data$SR),
                      doi = if ("DI" %in% names(data)) as.character(data$DI) else "",
                      citations = citations,
                      citations_per_year = citations / .bb_age(years, current_year, "citation_ranking"),
                      # A year without a citation has no mean to divide by: NA, not NaN.
                      normalized_citations = ifelse(year_mean > 0, citations / year_mean, NA_real_),
                      stringsAsFactors = FALSE)
  table <- .bb_head(table[order(-table$citations, method = "radix"), ], n)
  .bb_result(table, "cited", "papers",
             sprintf("Most cited papers: %s of %s", format(nrow(table), big.mark = ","),
                     format(nrow(data), big.mark = ",")), ranking = TRUE)
}

# ---- countries ----------------------------------------------------------

#' Count the corresponding authors' countries, with single- and multiple-country papers
#'
#' @description
#' `country_collaboration()` counts the papers of each country, by the country of the
#' corresponding author, and splits them into single-country papers (`scp`,
#' all authors in that one country) and multiple-country papers (`mcp`,
#' written with authors abroad), with the citations they received. It answers
#' "which countries publish this literature, and how much of it do they write
#' with other countries?". The table joins the two that bibliometrix's
#' `summary()` returns as `$MostProdCountries` and `$TCperCountries`.
#'
#' A paper is a single-country paper when the countries of its authors
#' (`country`, `AU_CO`, one entry per author, separated by `;`) name one
#' country. Spaces around an entry, an author at addresses in two countries
#' (`"Finland | Sweden"`) and two spellings of one country (`"Turkey"`,
#' `"Turkiye"`) are read before the countries are counted. A paper whose
#' authors have no country is a single-country paper of its corresponding
#' author's country, the only one known. `mcp_ratio` is `mcp / papers`, the
#' share of a country's papers written with other countries.
#'
#' As in bibliometrix, records that share a label (`SR`) are one paper in
#' `papers`, while `scp`, `citations` and `citations_per_paper` are counted
#' over every record; `scp` is at most `papers`. Remove the repeated records
#' first with [data_deduplicate()].
#'
#' @inheritParams keyword_descriptives
#' @param data A bibliography, one row per paper, with the columns
#'   `corresponding_country` (`AU1_CO`) and `country` (`AU_CO`), which
#'   [country_extract()] adds; `cited_by_count` (`TC`) is used when present.
#' @param n How many countries to return, most papers first: a whole number of
#'   1 or more, or `Inf` or `"all"` for every one. Default 20.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. Its table `get_results(x, "countries")`
#'   (also `as.data.frame(x)`) has one row per country, most papers first, at
#'   most `n` rows: `rank` (ties share the lowest rank), `country`, `papers`
#'   (papers with a corresponding author in the country), `share` (of all
#'   papers with a corresponding country, a proportion as bibliometrix reports
#'   it), `percent` (the same in percent), `scp`, `mcp`, `mcp_ratio`, and,
#'   when `data` has citation counts, `citations` (the sum over the country's
#'   papers; `NA` when one of them has no count) and `citations_per_paper`.
#'   With `every`, a first column `period`. `plot(x, type = "map")` draws the
#'   countries on a world map; [plot_map()] does the same from the papers and
#'   adds the links between countries.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows; `corresponding_country` (`AU1_CO`) or `country` (`AU_CO`) is
#'   absent (the message names [country_extract()], which adds them); or
#'   `n`, `span` or `every` is not valid.
#'
#' @examples
#' # Finland leads three papers, one of them written with Spain.
#' papers <- data.frame(
#'   AU1_CO = c("FINLAND", "FINLAND", "SPAIN", "FINLAND"),
#'   AU_CO = c("FINLAND", "FINLAND;SPAIN", "SPAIN", "FINLAND;FINLAND"),
#'   TC = c(10, 4, 2, 0)
#' )
#' country_collaboration(papers)
#' @seealso [country_extract()] to read the countries from the addresses;
#'   [country_descriptives()] and its `counting` for shares of
#'   papers; [plot_map()].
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
  one_country <- lengths(.bb_paper_countries(data)) <= 1L &
    lengths(.bb_paper_countries(data.frame(AU_CO = data$AU1_CO))) <= 1L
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

#' Describe a corpus, or the entries of one of its fields
#'
#' @description
#' `keyword_descriptives()` summarises a bibliography in one table. [field_descriptives()]
#' describes the corpus: how large and how recent it is, how fast it grows,
#' who writes it and with whom, how it is cited, and how complete its data
#' is. The function of a subject describes the entries of one field instead, one row
#' each: `source_descriptives(data)` gives each venue's papers, the years it
#' was active, its authors and its citations. It answers "what is in this
#' corpus?" before any analysis is made.
#'
#' @details
#' The corpus is described in sections, one row per measure. *Corpus*:
#' papers; the first, last, median and peak year; the years with papers; the
#' distinct sources; the papers of each document type. *Growth*, with three
#' years or more: the median and mean papers per calendar year (years without
#' papers included; the mean in whole papers), and the growth per year and
#' the doubling time fitted by [field_growth()], their 95% intervals in the
#' measure's name. *Authors*: distinct authors, the mean, median and largest
#' team, the single-authored papers, and the authors with one paper only.
#' *Collaboration*: the countries of all authors, the papers with a country,
#' the papers with authors in several countries, the distinct institutions.
#' *Content*: distinct author keywords and Keywords Plus, their mean number
#' on the papers that have any, and the papers without any. *Citations*: the
#' total, the mean and the median per paper, the mean citations per year
#' since publication (the year of publication counted as the first), the
#' uncited papers, the h-index of the corpus (Hirsch, 2005: the largest `h`
#' such that `h` papers have `h` citations or more each), and the citations
#' held by the most cited tenth of the papers (at least one paper).
#' *References*: the distinct cited references, as written, and the papers
#' without references. *Completeness*: the papers that have each field, since
#' a count is only as good as its field is full. Entries are counted as
#' [keyword_descriptives()] counts them; a measure whose field the data lacks has no
#' row.
#'
#' The entries of a field are described by the papers that name them: an
#' entry's papers are those that name it (a paper that names it twice counts
#' once), and its years, authors and citations are those of these papers. A
#' paper with several entries counts for each. Its h-index is that of these
#' papers (Hirsch, 2005).
#'
#' @inheritParams keyword_descriptives
#' @param n How many entries to return, most papers first: a whole number of 1
#'   or more, or `Inf` or `"all"` for every one. Default 20. What is asked for is
#'   what the result holds, what printing shows and what the figures draw. For
#'   `field_descriptives()`, which describes the corpus and ranks nothing, `n`
#'   is how many rows of a table are shown.
#' @param column Another column whose entries are described, in place of the
#'   field's own, read as a keyword field is read. Default
#'   `NULL`.
#' @param remove Values left out of the entries described: the
#'   search terms of the study or words too general to say anything. A
#'   character vector, or a data frame or file whose first column holds them.
#'   Only a whole value is left out, never part of one; capitals and spacing
#'   are overlooked. The data is not changed, and a message counts what was
#'   left out. Default `NULL`: nothing.
#' @param current_year The year that ages and citations per year are counted
#'   to: a whole number. Default: this year. Set it to make a result
#'   repeatable.
#' @param references Count the distinct cited references? `TRUE` (default) or
#'   `FALSE`. It is the slow part on a large corpus.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param data A bibliography, one row per paper: a data frame with the tidy
#'   columns of [data_tidy()] (`authors`, `journal`, `keywords`, `year` ...) or
#'   a bibliometrix data frame (`AU`, `SO`, `DE`, `PY` ...). Several values of
#'   one paper share a cell, separated by `sep`.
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
#' @return A `scientometrics_result`. For the corpus, its table
#'   `get_results(x, "description")` (also `as.data.frame(x)`) has one row
#'   per measure: `section`, `measure` (what is measured, in words), `value`,
#'   and `percent` (the value as a percentage of what it is a part of: the
#'   papers, the papers that have the field, the authors or the citations;
#'   `NA` for a measure that is not a part). `print()` shows it section by
#'   section.
#'
#'   For a field, its table `get_results(x, "entries")` has one row per entry,
#'   most papers first (equal counts in alphabetical order), at most `n` rows:
#'   `rank` (ties share the lowest rank), `name`, `papers`, `percent_papers`
#'   (of all papers); with a year column, `first_year`, `last_year` and
#'   `active_years` (years with a paper); with authors, and for a field other
#'   than the authors, `authors` (distinct authors of the entry's papers);
#'   with citation counts, `citations` (a missing count taken as 0),
#'   `citations_per_paper` and `uncited_percent` (both over the papers with a
#'   count) and `h_index`. With `every`, a first column `period`.
#'
#'   For [country_descriptives()] with a `counting` other than
#'   `"corresponding"`, the entries are the countries of all the authors, and
#'   the ranking follows the counting asked for: `rank`, `papers` (the sum of
#'   the country's shares of its papers), `percent_papers` and
#'   `cumulative_percent` (both of the papers with a country, so the shares of
#'   all countries add up to the number of those papers). An author in two
#'   countries divides the share between them; a country taken out with
#'   `remove` leaves the shares of the others as they were. The other columns
#'   cannot be shared and are counted whole, over every paper with an author
#'   in the country: `papers_whole` (how many these are), `first_year`,
#'   `last_year`, `active_years`, `authors` (all the authors of these papers,
#'   in whatever country), `citations`, `citations_per_paper`,
#'   `uncited_percent` and `h_index`. Under `"corresponding"` every column is
#'   over the papers whose corresponding author is in the country. `counting`
#'   is refused for the other fields, which have no share to give here
#'   ([author_positions()] gives the credit of authors under a counting
#'   method).
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   rows; the field's column (or `column`)
#'   is absent; `n`, `sep`,
#'   `current_year`, `span` or `every` is not valid; or `references` is not
#'   `TRUE` or `FALSE`. A message says when the data has addresses but no
#'   `country` column, and counts the papers dated after `current_year`,
#'   which have no citations per year. Warns `scientometrics_no_converge` when
#'   the growth model does not converge.
#'
#' @references
#' Hirsch, J. E. (2005). An index to quantify an individual's scientific
#' research output. *Proceedings of the National Academy of Sciences,
#' 102*(46), 16569-16572. \doi{10.1073/pnas.0507655102}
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
#' @seealso [keyword_descriptives()] for the counts of a field; [field_growth()],
#'   [authorship_collaboration()] and [citation_ranking()] for one part in more detail;
#'   [data_descriptives()] for every table at once.
#' @name keyword_descriptives
#' @usage NULL
.describe <- function(data, what = NULL, n = 20, column = NULL, sep = ";",
                     current_year = as.numeric(format(Sys.Date(), "%Y")), references = TRUE, span = NULL, every = NULL,
                     remove = NULL) {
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
  if (!is.null(every)) return(.bb_every(data, every, \(piece) .bb_describe_corpus(piece, sep, current_year, references)))
  .bb_describe_corpus(data, sep, current_year, references)
}

# The corpus in sections, one row per measure: keyword_descriptives() without a `what`.
.bb_describe_corpus <- function(data, sep, current_year, references) {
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
  # The entries of a field are read and counted once, however many of the measures below need them.
  counted_fields <- new.env(parent = emptyenv())
  table_of <- \(what) {
    if (is.null(counted_fields[[what]])) counted_fields[[what]] <- .bb_table(data, what, NULL, sep)
    counted_fields[[what]]
  }
  distinct <- \(what) length(table_of(what)$name)
  if (has("SO")) corpus <- c(corpus, list(row("Corpus", "Sources", distinct("sources"))))
  if (has("DT")) {
    types <- sort(table(data$DT[filled("DT")]), decreasing = TRUE)
    corpus <- c(corpus, Map(\(type, n) row("Corpus", sprintf("Type: %s", .bb_sentence(tolower(type))), n, share(n)),
                            names(types), as.integer(types)))
  }

  # The growth of the production, where there are years enough to fit it.
  grown <- if (length(unique(dated)) >= 3L) {
    # A growth fit that did not converge warns (scientometrics_no_converge): left to reach the user.
    fit <- as.data.frame(field_growth(data))
    of <- \(measure, column = "value") fit[[column]][fit$measure == measure]
    per_calendar_year <- tabulate(match(dated, seq(min(dated), max(dated))), nbins = max(dated) - min(dated) + 1)
    list(row("Growth", "Papers per year, median", stats::median(per_calendar_year)),
         row("Growth", "Papers per year, mean", round(mean(per_calendar_year))),
         row("Growth", sprintf("Growth per year, %% (95%% CI %.1f to %.1f)", of("growth_percent_per_year", "conf_low"),
                               of("growth_percent_per_year", "conf_high")), of("growth_percent_per_year")),
         row("Growth", sprintf("Doubling time, years (95%% CI %.1f to %s)", of("doubling_time_years", "conf_low"),
                               if (is.finite(of("doubling_time_years", "conf_high")))
                                 sprintf("%.1f", of("doubling_time_years", "conf_high")) else "none"),
             of("doubling_time_years")))
  }

  authors <- if (has("AU")) table_of("authors") else NULL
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
    with_country <- sum(lengths(per_paper) > 0L)
    several <- sum(lengths(per_paper) > 1L)
    list(row("Collaboration", "Countries (of all authors)", length(unique(unlist(per_paper)))),
         row("Collaboration", "Papers with a country", with_country, share(with_country)),
         row("Collaboration", "Papers with authors in several countries", several, share(several, with_country)))
  }
  housed <- if (has("AU_UN")) {
    list(row("Collaboration", "Institutions", distinct("institutions")))
  }

  worded <- \(column, label) if (has(column)) {
    tokens <- table_of(if (column == "DE") "keywords" else "keywords_plus")
    with <- length(unique(tokens$row))
    list(row("Content", label, distinct(if (column == "DE") "keywords" else "keywords_plus")),
         row("Content", sprintf("%s per paper that has them, mean", label), if (with > 0L) length(tokens$term) / with else NA_real_),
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
  complete <- Map(\(column, label) row("Completeness", sprintf("Papers with %s", label), sum(filled(column)), share(sum(filled(column)))),
                  names(held), unname(held))

  table <- do.call(rbind, c(corpus, grown, authored, placed, housed, worded("DE", "Author keywords"),
                            worded("ID", "Keywords Plus"), cited, referenced, complete))
  rownames(table) <- NULL
  .bb_result(table, "describe", "corpus",
             if (length(dated) > 0L) sprintf("%s papers, %d to %d", format(documents, big.mark = ","), min(dated), max(dated))
             else sprintf("%s papers", format(documents, big.mark = ",")))
}

# Distinct cited references, as length(tableTag(M, "CR")) counts them, a
# block of papers at a time so the split references never sit in memory at once.
.bb_references <- function(data, sep) {
  rows <- if ("SR" %in% names(data)) which(.bb_first_label(data$SR)) else seq_len(nrow(data))
  # References given apart (.bb_cited()) are a list for each paper; a cell of text is split.
  cited <- if (is.list(data$CR)) data$CR[rows] else as.character(data$CR)[rows]
  blocks <- split(seq_along(cited), ceiling(seq_along(cited) / 50000))
  distinct <- lapply(blocks, \(block) {
    apart <- if (is.list(cited)) cited[block] else strsplit(cited[block], sep, fixed = TRUE)
    term <- .bb_on_unique(unlist(apart, use.names = FALSE), \(written) trimws(.bb_squash(written)))
    unique(term[!is.na(term) & nzchar(term)])
  })
  length(unique(unlist(distinct, use.names = FALSE)))
}

# ---- distribution -------------------------------------------------------

#' Tabulate the papers per entry or the citations per paper
#'
#' @description
#' `keyword_distribution()` gives the frequency distribution behind a count: how many
#' authors have 1, 2, 3 ... papers (the same for sources, keywords and the
#' other fields), or how many papers have 0, 1, 2 ... citations. It answers
#' how skewed production or citation is: whether most authors write one
#' paper and a few write many. A second table gives the summary statistics
#' of the same values. Fields are counted as [keyword_descriptives()] counts them.
#'
#' Each distinct value is one row, with the number of entries (or papers)
#' that have it, their percent of all entries and the cumulative percent.
#' The summary statistics are taken over the values themselves, one per
#' entry (or per paper): the mean, the standard deviation, the median, the
#' quartiles and the 90th and 99th percentiles, all quantiles as
#' [stats::quantile()] computes them by default (type 7).
#'
#' @inheritParams keyword_descriptives
#' @param column Another column to read for the field, as in
#'   [keyword_descriptives()]. Default `NULL`.
#' @param every Tabulate each period of this many years on its own: `10` for
#'   decades, `1` for single years. Both tables then carry a first column
#'   `period`. Default `NULL`: all years together.
#'
#' @param remove Values left out of the count: the search terms of the study
#'   (`learning analytics` in a study of learning analytics) or words too
#'   general to say anything. A character vector, or a data frame or file
#'   whose first column holds them. Only a whole value is left out, never
#'   part of one; capitals and spacing are overlooked. The data is not
#'   changed, and a message counts what was left out. Default `NULL`:
#'   nothing. Not used by [citation_distribution()].
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @return A `scientometrics_result` with two tables.
#'   `get_results(x, "distribution")` has one row per distinct value:
#'   `value` (papers per entry, or citations per paper), `count` (entries,
#'   or papers, with that value), `percent` (of all entries, or papers) and
#'   `cumulative_percent`. `get_results(x, "summary")` has one row per
#'   statistic, `measure` and `value`: `n`, `mean`, `sd`, `median`, `q25`,
#'   `q75`, `p90`, `p99` and `max`. Papers without a citation count are left
#'   out of `"citations"`, and a message says how many.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, a
#'   column is missing, or `remove` is given to [citation_distribution()].
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   TC = c(10, 0, 5, 0)
#' )
#' # KIM J has 3 papers, LEE A 2, PARK S and CHO M 1 each.
#' spread <- author_distribution(papers)
#' spread
#' get_results(spread, "summary")
#' citation_distribution(papers)
#' @seealso [keyword_descriptives()] for the entries themselves, [authorship_lotka()] for
#'   Lotka's law on the papers per author, [keyword_concentration()] for the shares
#'   of the top entries.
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
  parts <- strsplit(paste0(values, sep, "\001"), sep, fixed = TRUE)
  row <- rep.int(seq_along(parts), lengths(parts))
  term <- unlist(parts, use.names = FALSE)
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
  reach <- 1e5L
  drawn_from <- \(beta) {
    steps <- cumsum(seq_len(reach)^-beta) / .bb_zeta(beta)
    \() tabulate(pmin(findInterval(stats::runif(authors), steps) + 1L, reach))
  }
  farther <- .bb_seeded(seed, \() {
    from_two <- drawn_from(2)
    from_fitted <- drawn_from(fitted_beta)
    c(two = sum(vapply(seq_len(boot), \(i) .lk_distance(from_two(), 2) >= two, logical(1))),
      fitted = sum(vapply(seq_len(boot), \(i) {
        set <- from_fitted()
        .lk_distance(set, .lk_exponent(set)) >= fitted
      }, logical(1))))
  })
  c(two = two, two_p = (farther[["two"]] + 1) / (boot + 1), fitted = fitted, fitted_p = (farther[["fitted"]] + 1) / (boot + 1))
}

.bb_zeta <- function(a, terms = 2000L) {
  k <- seq_len(terms - 1L)
  sum(k^-a) + terms^(1 - a) / (a - 1) + terms^-a / 2 + a * terms^(-a - 1) / 12
}

#' Fit Lotka's law to the number of papers per author
#'
#' @description
#' `authorship_lotka()` counts the authors who wrote 1, 2, 3 ... papers and fits
#' Lotka's law to these counts. It answers how author productivity is
#' spread: by Lotka's law the number of authors with \eqn{x} papers falls as
#' \eqn{1 / x^\beta}, with \eqn{\beta} near 2, so that most authors write one
#' paper and few write many.
#'
#' Lotka's law (Lotka, 1926) is fitted in two ways. The first is the
#' regression of `bibliometrix::lotka()`: a least-squares line of
#' \eqn{\log_{10}} of the proportion of authors on \eqn{\log_{10} x}, one
#' point per number of papers, whose slope with its sign turned gives `beta`
#' and whose intercept gives `constant` (\eqn{10^{intercept}}), with
#' `r_squared`. A slope that rises gives a negative `beta`: it is not made
#' positive, as bibliometrix makes it. The second is `beta_mle`, the maximum-likelihood
#' exponent of a discrete power law on the papers of every author,
#' \eqn{p(x) = x^{-\beta} / \zeta(\beta)} for \eqn{x \ge 1} (Clauset et al.,
#' 2009), found on the interval (1, 200), with a Wald interval from the
#' curvature of the log-likelihood. The regression weights every number of
#' papers equally and the likelihood weights every author equally, so the
#' two exponents differ most when a few very productive authors stretch the
#' tail.
#'
#' Authors are split from `AU` at `sep` and trimmed, and every piece counts,
#' as bibliometrix reads them here: all missing author lists together count
#' as one author, and so do all empty names.
#'
#' @inheritParams keyword_descriptives
#' @param conf_level The level of the interval of `beta_mle`: one number
#'   between 0 and 1. Default 0.95.
#' @param boot The number of sets of authors drawn from the law for the
#'   p-values of the two tests of fit: a whole number, 0 for no p-value.
#'   Default 1000.
#' @param seed The seed of those draws, a whole number, so that the p-values
#'   are the same every time; the random numbers of the session are left as
#'   they were. Default 1.
#'
#' @section The tests of fit:
#' The distance of the data from the law is the Kolmogorov-Smirnov
#' statistic: the largest gap between the share of authors with \eqn{k}
#' papers or fewer and the share the law gives,
#' \eqn{\sum_{j \le k} j^{-\beta} / \zeta(\beta)}. It is given for Lotka's
#' own law (\eqn{\beta = 2}, `ks_beta2_statistic`) and for the law with the
#' maximum-likelihood exponent (`ks_fitted_statistic`). Each p-value is found
#' by simulation, after Clauset et al. (2009): `boot` sets of as many authors
#' are drawn from the law, and the p-value is the share of the sets at least
#' as far from the law as the data. For the fitted law the exponent is
#' fitted again to every set, as it was to the data; without this the
#' p-value would be too large. A small p-value says that the data is
#' farther from the law than chance explains. bibliometrix compares the two
#' vectors of proportions with a two-sample test, which is not a test of
#' this: its statistic and p-value are not reproduced.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with two tables.
#'   `get_results(x, "lotka")` has one row per number of papers written:
#'   `papers_written`, `authors` (the authors who wrote that many),
#'   `proportion` (their share of all authors), `theoretical` (the share
#'   Lotka's law gives with \eqn{\beta = 2}) and `fitted` (the share it
#'   gives with the regression \eqn{\beta}); `theoretical` and
#'   `fitted` are rescaled to sum to 1 over the rows. `get_results(x, "fit")`
#'   has one row per statistic, `measure` and `value`: `beta`, `constant`,
#'   `r_squared`, `ks_beta2_statistic`, `ks_beta2_p_value`,
#'   `ks_fitted_statistic`, `ks_fitted_p_value`, `beta_mle` and, after it, the
#'   two ends of its interval, `beta_mle_low` and `beta_mle_high`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, `AU`
#'   is missing, `sep` is not one string, `boot` or `seed` is not a whole
#'   number, `conf_level` is not one number
#'   between 0 and 1, or every author has the same number of papers. Warns
#'   `scientometrics_no_converge` when the maximum-likelihood exponent does not
#'   settle inside (1, 200); `beta_mle_low` and `beta_mle_high` are then `NA`.
#'
#' @references
#' Lotka, A. J. (1926). The frequency distribution of scientific
#' productivity. *Journal of the Washington Academy of Sciences*, 16(12),
#' 317-323.
#'
#' Clauset, A., Shalizi, C. R., & Newman, M. E. J. (2009). Power-law
#' distributions in empirical data. *SIAM Review*, 51(4), 661-703.
#' \doi{10.1137/070710111}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P")
#' )
#' # KIM J wrote 4 papers, LEE A 2, and PARK S, CHO M and RAO P 1 each.
#' law <- authorship_lotka(papers)
#' law
#' get_results(law, "fit")
#' @seealso [keyword_distribution()] for the papers per author without a law,
#'   [source_bradford()] for the law of the sources.
#' @export
authorship_lotka <- function(data, sep = ";", conf_level = 0.95, span = NULL, boot = 1000, seed = 1) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "lotka", NULL, match.call(), alone = "lotka"))
  data <- .bb_check(data)
  data <- .bb_span(data, span)
  .bb_one_string(sep, "sep")
  .bb_needs(data, "AU")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
  .bb_whole(boot, "boot", least = 0)
  .bb_whole(seed, "seed", least = 0)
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

#' Cut the sources into Bradford's zones and find the core
#'
#' @description
#' `source_bradford()` ranks the sources (journals, proceedings) by their papers
#' and cuts them into Bradford's three zones, each holding about a third of
#' the papers. It answers which sources form the core of a field (zone 1)
#' and how fast the papers scatter over further sources: by Bradford's law
#' the numbers of sources in the three zones grow as \eqn{1 : k : k^2}.
#'
#' The method is that of `bibliometrix::bradford()` (Bradford, 1934). The
#' sources are ranked by papers, most first, ties in alphabetical order, and
#' the papers are summed down the ranking. Zone 1 runs to the first source
#' at which the running sum passes a third of all papers (a sum equal to a
#' third does not end it), zone 2 to the first at which it passes two
#' thirds, and zone 3 holds the rest. One case differs from bibliometrix
#' 5.5.0 on purpose: when the core alone holds two thirds of the papers
#' there is no zone 2, where bibliometrix relabels the core as zone 2. The
#' multiplier \eqn{k} is the mean of the two ratios of sources between
#' consecutive zones. The fit is a least-squares line of the running sum of
#' papers on the natural log of the rank. `max_distance` is the largest gap,
#' at the same rank, between the running share of the papers the sources
#' hold and the share the fitted line gives them. It is a distance, not a
#' test: the ranks are made from the data and no distribution of this gap
#' under the law is known, so no p-value is given (bibliometrix gives one
#' from a two-sample test of the two vectors, which is not valid here). A missing source is left out, and
#' when `SO` is not all in capitals, names that differ only in capitals are
#' one source, as in [keyword_descriptives()].
#'
#' @inheritParams keyword_descriptives
#' @param n How many sources the table lists, most papers first: a whole
#'   number of 1 or more, or `Inf` or `"all"` for every one. Default 20. `n`
#'   is the sources listed in the table and nothing else: the zones and the
#'   fit are computed from every source, and the figure always draws the
#'   whole curve, every source of the data, whatever `n`.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with three tables.
#'   `get_results(x, "sources")` has one row per source listed, in rank order:
#'   `source`, `rank`, `papers`, `cumulative_papers` (the running sum) and
#'   `zone` (`"Zone 1"`, `"Zone 2"` or `"Zone 3"`). `get_results(x, "zones")`
#'   has one row per zone: `zone`, `sources`, `percent_sources`, `papers`
#'   and `percent_papers`. `get_results(x, "fit")` has one row per statistic,
#'   `measure` and `value`: `intercept`, `slope`, `r_squared`, `multiplier`
#'   (Bradford's \eqn{k}; `NA` when a zone is empty) and `max_distance`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, `SO`
#'   is missing, `n` is not valid, or there are fewer than two sources.
#'
#' @references
#' Bradford, S. C. (1934). Sources of information on specific subjects.
#' *Engineering*, 137, 85-86. Reprinted in *Journal of Information Science*,
#' 10(4), 176-180 (1985). \doi{10.1177/016555158501000407}
#'
#' @examples
#' papers <- data.frame(SO = c(rep("JOURNAL A", 6), rep("JOURNAL B", 3),
#'                             "JOURNAL C", "JOURNAL D", "JOURNAL E"))
#' # 12 papers: JOURNAL A holds 6, past a third, so it alone is the core.
#' core <- source_bradford(papers)
#' core
#' get_results(core, "zones")
#' @seealso [keyword_descriptives()] for the ranking of the sources,
#'   [keyword_concentration()] for the shares of the top sources, [authorship_lotka()] for
#'   the law of the authors.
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

#' Compute the h-, g-, m- and i10-index of each author or source
#'
#' @description
#' `author_hindex()` gives the citation indices of every author or source in the
#' corpus, from the citations of its papers in the data. It answers which
#' authors or sources combine many papers with many citations, rather than
#' a few highly cited papers or many uncited ones. The values are those of
#' `bibliometrix::Hindex()`, with the fractional h-index and the i10-index
#' added.
#'
#' Each entry's papers are sorted by citations, most first; the \eqn{r}-th
#' of them has \eqn{c_r} citations.
#'
#' * `h_index`: the largest \eqn{h} with \eqn{c_h \ge h}, that is \eqn{h}
#'   papers cited at least \eqn{h} times each (Hirsch, 2005).
#' * `g_index`: the largest \eqn{g} whose \eqn{g} most cited papers have at
#'   least \eqn{g^2} citations together, \eqn{\sum_{r \le g} c_r \ge g^2},
#'   with \eqn{g} not above the number of papers (Egghe, 2006).
#' * `m_index`: \eqn{h} divided by the years from the first paper to
#'   `current_year`, both counted (Hirsch, 2005): `h_index / (current_year -
#'   first_year + 1)`.
#' * `h_frac`, for authors: the h-index of the citations of each paper
#'   divided by its number of authors (Koltun & Hafner, 2021).
#' * `i10_index`: the number of papers with ten citations or more.
#'
#' Papers without a citation count are left out, without a message. Author
#' names are read as bibliometrix reads them here (commas and repeated
#' spaces made one space). Unlike bibliometrix, an author or source whose
#' papers have no citations is kept, with an index of 0, and a missing name
#' is not an entry. All indices count the papers in the data: on an export
#' about one topic they are indices within the topic, not of a career, and
#' `m_index` counts from the first paper in the data.
#'
#' @inheritParams keyword_descriptives
#' @param current_year The year the m-index is counted to: one whole number.
#'   Default: the current year, as bibliometrix does. Set it to make the
#'   result reproducible.
#'
#' @param remove Values left out of the count: the search terms of the study
#'   (`learning analytics` in a study of learning analytics) or words too
#'   general to say anything. A character vector, or a data frame or file
#'   whose first column holds them. Only a whole value is left out, never
#'   part of one; capitals and spacing are overlooked. The data is not
#'   changed, and a message counts what was left out. Default `NULL`:
#'   nothing.
#' @param gender For authors. `"female"` or `"male"`: the table of the women
#'   or the men alone. `"compared"`: the table of all with a `gender`
#'   column, and a further table, `get_results(x, "gender")`, that sets women,
#'   men and the authors left unassigned side by side, over all authors and
#'   not only the first `n`: `authors`, `papers_per_author`,
#'   `citations_per_author`, `citations_per_paper`, and the mean and
#'   median of `h_index` and `h_frac`. The genders are read from the
#'   `gender` of the data, which [gender_infer()] adds. Default `NULL`.
#' @param position For authors: the place on the byline the papers are
#'   counted at. `"first"`, `"last"`, `"middle"`: the indices of an author
#'   on the papers with two authors or more where the author stands there.
#'   `"sole"`: on the papers the author wrote alone. `"lead"`: as the first
#'   or the only author. `"compared"`: the indices on all papers, with a
#'   further table, `get_results(x, "position")`, that gives, for each author
#'   shown and each of the four places (`"first"`, `"last"`, `"middle"`,
#'   `"sole"`) the author holds, `papers`, `citations`, `h_index`, `h_frac`,
#'   `i10_index`, `percent_papers` and `percent_citations` (the share of the
#'   author's papers and citations that come from that place; `NA` for an
#'   author without citations). The indices of all papers are the same for every
#'   author of a paper, whoever led it; this argument is how to tell them
#'   apart. In a field that lists authors alphabetically the place says
#'   nothing ([authorship_order()]). Default `NULL`: all papers.
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @return A `scientometrics_result`. `get_results(x, "hindex")` has one row
#'   per author or source, the first `n`, highest `h_index` first (then
#'   `g_index`, `citations`, `name`): `name`, `h_index`, for authors
#'   `h_frac`, then `g_index`, `m_index`, `i10_index`, `citations` (the sum
#'   over the entry's papers), `papers` and `first_year` (`NA`, and so
#'   `m_index`, when a paper of the entry has no year). With `gender =
#'   "compared"` it has a further column `gender` and a table `"gender"`;
#'   with `position = "compared"` a table `"position"` (see the arguments).
#'   With `every`, the tables are stacked under a first column `period`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, `TC`,
#'   `PY` or the name column is missing, `n` or `current_year` is not a whole
#'   number, `sep` is not one string, `gender` or `position` is given for
#'   sources or is not one of its values, `gender` is given and the data has
#'   no `gender` column, or no author holds the `position` asked for.
#'
#' @references
#' Hirsch, J. E. (2005). An index to quantify an individual's scientific
#' research output. *Proceedings of the National Academy of Sciences*,
#' 102(46), 16569-16572. \doi{10.1073/pnas.0507655102}
#'
#' Egghe, L. (2006). Theory and practise of the g-index. *Scientometrics*,
#' 69(1), 131-152. \doi{10.1007/s11192-006-0144-7}
#'
#' Koltun, V., & Hafner, D. (2021). The h-index is no longer an effective
#' correlate of scientific reputation. *PLOS ONE*, 16(6), e0253397.
#' \doi{10.1371/journal.pone.0253397}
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
#' # The indices of each author on the papers they wrote as first author.
#' author_hindex(papers, position = "first", current_year = 2026)
#' @seealso [citation_ranking()] for the most cited papers, [keyword_descriptives()] for the
#'   papers per author or source, [authorship_order()] for whether author order
#'   carries meaning in the field.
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
    parts <- strsplit(names_written, sep, fixed = TRUE)
    row <- rep.int(rows, lengths(parts))
    # Capitals do not make another author or source, as in the other counts.
    term <- .bb_one_spelling(.bb_on_unique(as.character(unlist(parts, use.names = FALSE)), trimws))
    # The byline is its authors, each once: a blank entry is no author, and an author written twice on a paper
    # has that paper once and is one author of its team. Read before `remove`, which does not make a team smaller.
    written <- !is.na(term) & nzchar(term) & !duplicated(paste(row, term, sep = "\r"))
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
  known <- !is.na(term) & nzchar(trimws(term))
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

#' Measure co-authorship in the whole corpus and in each year
#'
#' @description
#' `authorship_collaboration()` computes the standard indicators of co-authorship, for
#' the whole corpus and for each publication year. It answers how much of
#' the field's work is written in teams, how large the teams are, and
#' whether either changes over the years.
#'
#' With \eqn{N} papers that have at least one author, \eqn{N_s} of them
#' single-authored and \eqn{N_m = N - N_s} multi-authored, \eqn{a_i} the
#' authors of paper \eqn{i} and \eqn{A} the distinct authors of the period:
#'
#' * `authors_per_paper`: the mean of \eqn{a_i} (bibliometrix's
#'   "Co-Authors per Doc").
#' * `degree_of_collaboration`: \eqn{N_m / N}, the share of multi-authored
#'   papers (Subramanyam, 1983).
#' * `collaboration_index`: \eqn{(A - A_s) / N_m}, with \eqn{A_s} the
#'   distinct authors of the single-authored papers, as bibliometrix's
#'   `summary()` computes it. An author who wrote both kinds of paper is
#'   not counted in \eqn{A - A_s}. `NA` without multi-authored papers.
#' * `collaboration_coefficient`: \eqn{1 - \sum_i (1 / a_i) / N}, 0
#'   when every paper has one author and nearer 1 the more authors share
#'   each paper (Ajiferuke, Burell & Tague, 1988).
#' * `modified_coefficient`: the same times \eqn{A / (A - 1)}, so that it is
#'   1 when every author is on every paper (Savanur & Srikanth, 2010). `NA`
#'   with a single author.
#'
#' Authors are split from `AU` as [keyword_descriptives()] splits them. A paper
#' without authors is left out, and a message says how many.
#'
#' @inheritParams keyword_descriptives
#' @param year The publication-year column, by name. Default `"PY"`. With
#'   `NULL`, or when `data` has no such column, the table has only the row
#'   for the whole corpus.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result`. `get_results(x, "collaboration")` has
#'   one row for the whole corpus (`period` `"all"`) and then one per year
#'   with papers, in order: `period`, `papers` (with at least one author),
#'   `single_authored`, `multi_authored`, `authors` (distinct),
#'   `authors_per_paper`, `degree_of_collaboration`, `collaboration_index`,
#'   `collaboration_coefficient` and `modified_coefficient`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, `AU`
#'   is missing or `sep` is not one string.
#'
#' @references
#' Subramanyam, K. (1983). Bibliometric studies of research collaboration:
#' A review. *Journal of Information Science*, 6(1), 33-38.
#' \doi{10.1177/016555158300600105}
#'
#' Ajiferuke, I., Burell, Q., & Tague, J. (1988). Collaborative coefficient:
#' A single measure of the degree of collaboration in research.
#' *Scientometrics*, 14(5-6), 421-433. \doi{10.1007/BF02017100}
#'
#' Savanur, K., & Srikanth, R. (2010). Modified collaborative coefficient: A
#' new measure for quantifying the degree of research collaboration.
#' *Scientometrics*, 84(2), 365-371. \doi{10.1007/s11192-009-0100-4}
#'
#' @examples
#' papers <- data.frame(
#'   AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M"),
#'   PY = c(2020, 2020, 2021, 2021)
#' )
#' # Two of the four papers have more than one author: a degree of 0.5.
#' authorship_collaboration(papers)
#' @seealso [keyword_descriptives()] for the corpus in figures, [author_dominance()] for
#'   the authors who lead the multi-authored papers.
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
  if (any(size == 0L)) message(sprintf("authorship_collaboration: %d papers without authors are left out", sum(size == 0L)))
  years <- if (!is.null(year) && year %in% names(data)) .bb_near_years(data[[year]]) else rep(NA_real_, nrow(data))
  periods <- sort(unique(years[!is.na(years) & size > 0L]))
  one <- \(label, inside) {
    with_authors <- inside & size > 0L
    papers <- sum(with_authors)
    multi <- sum(with_authors & size > 1L)
    authors <- length(unique(tokens$term[inside[tokens$row]]))
    solo_leads <- length(unique(tokens$first[with_authors & size == 1L]))
    coefficient <- 1 - mean(1 / size[with_authors])
    data.frame(period = label, papers = papers, single_authored = papers - multi, multi_authored = multi,
               authors = authors, authors_per_paper = mean(size[with_authors]),
               degree_of_collaboration = multi / papers,
               collaboration_index = if (multi > 0L) (authors - solo_leads) / multi else NA_real_,
               collaboration_coefficient = coefficient,
               modified_coefficient = if (authors > 1L) coefficient * authors / (authors - 1) else NA_real_,
               stringsAsFactors = FALSE)
  }
  by_year <- lapply(periods, \(y) one(format(y), !is.na(years) & years == y))
  table <- do.call(rbind, c(list(one("all", rep(TRUE, nrow(data)))), by_year))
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

#' Estimate the annual growth rate and doubling time of the production
#'
#' @description
#' `field_growth()` fits exponential growth to the papers per year and gives the
#' annual growth rate and the doubling time, with confidence intervals. It
#' answers how fast a literature grows: by what percent the papers of a year
#' exceed those of the year before, and in how many years the annual output
#' doubles. These are the usual measures of the growth of a literature
#' (Bornmann & Mutz, 2015).
#'
#' The papers of every year from the first to the last, years without
#' papers counted as 0, are regressed on the year with a log link,
#' \eqn{\log E(n_t) = a + b t}, and the dispersion is estimated
#' (quasi-Poisson; Wedderburn, 1974; McCullagh & Nelder, 1989), so a year
#' without papers needs no special treatment and the intervals widen when
#' the counts scatter more than a Poisson count would. The growth rate is
#' \eqn{100 (e^b - 1)} percent a year and the doubling time
#' \eqn{\log 2 / b} years (`Inf` when \eqn{b \le 0}). Their intervals are
#' those of \eqn{b \pm t_{T-2} \, se(b)}, with \eqn{T} the years, carried
#' through the same formulas. Two simpler rates stand beside it:
#'
#' * `cagr_percent`: the compound annual growth rate of bibliometrix's
#'   `summary()`, from the first and the last year with papers alone,
#'   \eqn{100 ((n_{last} / n_{first})^{1 / (last - first)} - 1)}, rounded to
#'   two decimals.
#' * `average_growth_percent`: the mean of the year-to-year changes
#'   \eqn{100 (n_t / n_{t-1} - 1)}, over every pair of consecutive years
#'   whose first year has papers, with the t interval of that mean. A few
#'   papers in the early years make single changes very large, and the mean
#'   with them: read it beside the other two.
#'
#' The last year of a corpus is often incomplete and pulls the rate down:
#' compare the result with `drop_last = TRUE`.
#'
#' @inheritParams keyword_descriptives
#' @param year The publication-year column, by name. Default `"PY"`.
#' @param drop_last `TRUE` leaves the last year out of every measure; `FALSE`
#'   (default) keeps it.
#' @param conf_level The level of the intervals: one number between 0 and 1.
#'   Default 0.95.
#'
#' @section On an analysis:
#' Given the result of [data_descriptives()] in place of the papers, the function
#' returns the table the analysis already holds and computes nothing. An
#' argument that would change the count (`span`, `remove`, `sep` and the
#' like) is then refused: it is set in [data_descriptives()].
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` with two tables.
#'   `get_results(x, "growth")` has one row per measure: `measure`, `value`,
#'   `conf_low`, `conf_high` and `note` (what the measure is and what it
#'   rests on). The measures are `years` (in the fit), `papers`,
#'   `growth_percent_per_year`, `doubling_time_years` (an interval reaching
#'   `Inf` when no growth cannot be ruled out), `cagr_percent`,
#'   `average_growth_percent` and `dispersion` (1 for Poisson scatter).
#'   `get_results(x, "fitted")` has one row per year: `year`, `papers` and
#'   `fitted` (the papers the model gives).
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, the
#'   year column is missing or holds no year, `drop_last` is not `TRUE` or
#'   `FALSE`, `conf_level` is not one number between 0 and 1, or the fit
#'   would cover fewer than three years. Warns `scientometrics_no_converge`
#'   when the regression does not converge.
#'
#' @references
#' Bornmann, L., & Mutz, R. (2015). Growth rates of modern science: A
#' bibliometric analysis based on the number of publications and cited
#' references. *Journal of the Association for Information Science and
#' Technology*, 66(11), 2215-2222. \doi{10.1002/asi.23329}
#'
#' McCullagh, P., & Nelder, J. A. (1989). *Generalized linear models* (2nd
#' ed.). Chapman and Hall. \doi{10.1007/978-1-4899-3242-6}
#'
#' Wedderburn, R. W. M. (1974). Quasi-likelihood functions, generalized
#' linear models, and the Gauss-Newton method. *Biometrika*, 61(3),
#' 439-447. \doi{10.1093/biomet/61.3.439}
#'
#' @examples
#' papers <- data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))
#' grown <- field_growth(papers)
#' grown
#' get_results(grown, "fitted")
#' # Without the last year, which may be incomplete.
#' field_growth(papers, drop_last = TRUE)
#' @seealso [keyword_trends()] for the papers per year, [keyword_descriptives()] for the corpus
#'   in figures.
#' @export
field_growth <- function(data, year = "PY", drop_last = FALSE, conf_level = 0.95, span = NULL, drop = NULL) {
  if (inherits(data, "scientometrics_analysis")) return(.bb_taken(data, "growth", NULL, match.call(), alone = "growth"))
  data <- .bb_check(data)
  data <- .bb_span(data, span, year)
  .bb_one_string(year, "year")
  .bb_needs(data, year)
  if (!(isTRUE(drop_last) || isFALSE(drop_last))) .bad_input("`drop_last` must be TRUE or FALSE")
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1")
  }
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
  # A year without papers is an observation of 0; a dropped year is no observation.
  period <- setdiff(seq(min(years), max(years) - if (drop_last) 1 else 0), drop)
  if (length(period) < 3L) .bad_input("the growth of the production needs at least three years")
  papers <- tabulate(match(years, period), nbins = length(period))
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
             extra = list(tables = list(fitted = curve), conf_level = conf_level))
}

# ---- data_descriptives(): everything at once ------------------------------------------------

#' Run every descriptive table of a corpus in one call
#'
#' @description
#' `data_descriptives()` runs the descriptive verbs of the package on a bibliometrix
#' data frame and keeps their tables together in one object: the main
#' information, the annual production and its growth, collaboration, the
#' most cited papers, countries, Lotka's and Bradford's laws, h-indices, and
#' for each field (sources, authors, institutions, countries, keywords,
#' Keywords Plus, document types) its ranking, thresholds, concentration,
#' distribution and trend. It answers what a corpus looks like in one pass,
#' and each table is then taken from it by name or by the verb that makes
#' it.
#'
#' Each field is split once and its tables are built from that one count;
#' each table is the one its own verb returns with the same arguments. A
#' table whose columns `data` lacks is left out, and a message says which;
#' any other failure stops the run. With `cores` above 1 the tables are
#' made in forked processes ([parallel::mclapply()]); the result does not
#' depend on `cores`.
#'
#' @inheritParams keyword_descriptives
#' @inheritParams keyword_thresholds
#' @inheritParams keyword_concentration
#' @inheritParams keyword_descriptives
#' @param fields The fields to describe, such as `c("authors", "sources")`.
#'   Default `NULL`: every field whose column `data` has.
#' @param table For `as.data.frame()` and `plot()`, the name of one table, as
#'   `summary(x)` lists it in its column `table` (`"frequencies_authors"`,
#'   `"lotka"`). For `as.data.frame()` the default is `"describe"`.
#' @param analysis For `summary()`, one part of the analysis (`"corpus"`,
#'   `"citations"` or a field such as `"authors"`), which may be written
#'   without quotes; default `NULL`, the list of all tables.
#' @param n How many entries each ranking holds: a whole number of 1 or more,
#'   or `Inf` or `"all"` for every one. Default 20.
#' @param current_year The year ages, citations per year and the m-index
#'   are counted to: one whole number. Default: the current year. Set it to
#'   make the result reproducible.
#' @param every Add two kinds of table by period of this many years (`10`
#'   for decades): the description of the corpus ([keyword_descriptives()]) and the
#'   ranking of each field ([keyword_descriptives()]), for each period. Default
#'   `NULL`: no tables by period.
#' @param cores The number of processes the tables are made in: one whole
#'   number. Default 1. Windows runs on one.
#' @param x,object A `scientometrics_analysis`.
#' @param row.names,optional Unused; present for the generic.
#' @param ... For `print()` and `plot()`, passed to the print or plot method
#'   of each table. For `data_descriptives()`: `top`, the earlier name of
#'   `share`, taken for this version with a warning of class
#'   `scientometrics_renamed`; any other argument is refused.
#'
#' @param remove Values left out of the count: the search terms of the study
#'   (`learning analytics` in a study of learning analytics) or words too
#'   general to say anything. A character vector, or a data frame or file
#'   whose first column holds them. Only a whole value is left out, never
#'   part of one; capitals and spacing are overlooked. The data is not
#'   changed, and a message counts what was left out. Default `NULL`:
#'   nothing.
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @param cited The references of the papers, for papers read without them:
#'   the table of [reference_read()] (or [reference_extract()]) read with
#'   `id`, matched to `data` by `id` (see [reference_read()]). The
#'   references of a paper without a year are not in the table. Default
#'   `NULL`: the references are in `data`.
#' @return `data_descriptives()` returns a `scientometrics_analysis`, made of parts:
#'   `"corpus"`, `"citations"` and one per field described. Each table is
#'   the `scientometrics_result` its own verb returns, and the verb takes it
#'   back from the analysis without computing it again:
#'   `keyword_descriptives(x)`, `keyword_trends(x)`, `field_growth(x)`.
#'   `get_results(x)` gives every table as one named list of data frames,
#'   and `get_results(x, "lotka_fit")` one of them.
#'
#'   `summary(x)` returns a data frame with one row per table: `part`,
#'   `table` (its name), `result` (its kind), `what`, `rows` and `title`.
#'   `summary(x, "authors")` returns the tables of that part, a
#'   `scientometrics_tables`. `as.data.frame(x, table = )` returns the main
#'   data frame of one table. `print(x)` returns `x`, invisibly. `plot(x)`
#'   draws the figures and returns them, invisibly, as a named list of
#'   `ggplot` objects; a message names the tables that have no figure.
#'   `plot(x, table = )` returns the `ggplot` of one table.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, `fields`
#'   is not a field, `n`, `cores` or `current_year` is not a whole number,
#'   `min_papers`, `share`, `references` or `every` is not valid, or, for the
#'   methods, `table` or `analysis` names no table or part of `x` or `detailed` is not
#'   `TRUE` or `FALSE`. Raises `scientometrics_parallel_failed` when a
#'   process fails or returns nothing. Warns `scientometrics_serial` when
#'   `cores` is above 1 on Windows.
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
#' summary(report)
#' as.data.frame(report, table = "lotka")
#' summary(report, "authors")
#' keyword_descriptives(report)
#' keyword_descriptives(report, n = 10)
#' author_trends(report)
#' field_growth(report)
#' authors <- author_descriptives(report)
#' plot(authors)
#' @seealso [keyword_descriptives()], [keyword_descriptives()], [keyword_thresholds()],
#'   [keyword_concentration()], [keyword_distribution()], [keyword_trends()],
#'   [field_growth()], [authorship_collaboration()], [authorship_lotka()],
#'   [source_bradford()], [author_hindex()], [citation_ranking()],
#'   [country_collaboration()], [author_dominance()], [plot_save()] to write every
#'   figure of the analysis to a folder.
#' @export
data_descriptives <- function(data, fields = NULL, n = 20, min_papers = c(1, 2, 5, 10, 20, 50, 100), share = c(0.01, 0.05, 0.10),
                   current_year = as.numeric(format(Sys.Date(), "%Y")), references = TRUE, cores = 1, sep = ";",
                   span = NULL, every = NULL, remove = NULL, cited = NULL, ...) {
  share <- .earlier_arguments(list(...), c(top = "share"), if (!missing(share)) "share")$now$share %||% share
  remove <- .bb_remove_list(remove)
  # References that are not counted are not laid beside the papers.
  data <- .bb_cited(.bb_check(data), if (isFALSE(references)) NULL else cited, "data_descriptives", span)
  n <- .bb_n(n)
  .bb_whole(cores, "cores")
  .bb_whole(current_year, "current_year")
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
  for_field <- \(field) \() {
    counted <- .bb_table(data, field, NULL, sep, .bb_remove_quiet(remove))
    tables <- list(describe = .bb_describe_entries(data, field, n, NULL, sep, .bb_remove_quiet(remove)),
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
  one <- \(name, table) \() stats::setNames(list(table()), name)
  jobs <- c(
    list(one("describe", \() .describe(data, sep = sep, current_year = current_year, references = references)),
         one("production", \() .trends(data)),
         one("growth", \() field_growth(data)),
         one("collaboration", \() authorship_collaboration(data, sep = sep)),
         one("cited", \() citation_ranking(data, n = n, current_year = current_year)),
         one("countries", \() country_collaboration(data, n = n)),
         one("lotka", \() authorship_lotka(data, sep = sep)),
         one("bradford", \() source_bradford(data)),
         one("dominance_factor", \() author_dominance(data, n = n, sep = sep)),
         one("hindex_authors", \() .hindex(data, what = "authors", n = n, sep = sep, current_year = current_year)),
         one("hindex_sources", \() .hindex(data, what = "sources", n = n, sep = sep, current_year = current_year)),
         one("distribution_citations", \() .distribution(data, what = "citations")),
         if (!is.null(every)) {
           one("periods_describe", \() .describe(data, sep = sep, current_year = current_year,
                                                       references = references, every = every))
         }),
    lapply(fields, for_field))
  jobs <- Filter(Negate(is.null), jobs)
  # A table that cannot be made from this data is left out and named; any other failure stops the run.
  attempt <- \(job) tryCatch(suppressMessages(job()), scientometrics_bad_input = \(e) conditionMessage(e))
  # An analysis reads the papers it shares with the others and writes tables of about their size.
  done <- .bb_parallel(jobs, attempt, cores, each = as.numeric(utils::object.size(data)), caller = "data_descriptives")
  skipped <- unique(unlist(Filter(is.character, done)))
  tables <- unlist(Filter(is.list, done), recursive = FALSE)
  if (length(skipped) > 0L) {
    message(sprintf("data_descriptives: %d table(s) left out: %s", length(skipped), paste(skipped, collapse = "; ")))
  }
  structure(.bb_nest(tables), class = "scientometrics_analysis", papers = nrow(data))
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
.bb_parallel <- function(jobs, work, cores, each = NULL, caller = NULL) {
  if (cores > 1 && identical(.Platform$OS.type, "windows")) {
    warning(warningCondition("`cores` above 1 is not available on Windows; the work runs on one process",
                             class = "scientometrics_serial", call = NULL))
    cores <- 1
  }
  cores <- .bb_cores_held(cores, each, caller)
  if (cores == 1) return(lapply(jobs, work))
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
#' @param detailed For `print()` and `plot()`: `TRUE` prints every table in
#'   full, or draws every figure. Default `FALSE`, the overview. In print:
#'   the summary of the corpus, then the most cited papers and the leading
#'   entries of each field, each on one line with its main counts. In plot:
#'   the papers per year, the most cited papers, and one figure with a
#'   panel of the leading entries of each field.
#' @param n For `print()` and `plot()` of the overview: how many papers and
#'   entries of each field are shown, one whole number or `"all"`. Default
#'   `NULL`: as many as the result holds (the `n` of `data_descriptives()`).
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
#' @param combined For `plot()` of the overview: `TRUE` (default) draws the
#'   leading entries of every field in one figure, a panel for each field;
#'   `FALSE` draws one figure for each field.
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
#' rising <- source_trends(papers, n = 2)
#' plot_save(rising, tempfile(fileext = ".pdf"), type = "highlight", measure = "papers")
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
  if (!(isTRUE(combined) || isFALSE(combined))) .bad_input("`combined` must be TRUE or FALSE")
  about <- attr(x, "describe")
  if (!is.null(n)) x <- .bb_first_entries(x, .bb_n(n))
  # A network is drawn by cograph, as every network of the package is.
  if (identical(type, "network") && about$kind %in% c("mobility", "coupling_clusters") ||
      is.null(type) && identical(about$kind, "coupling_clusters")) {
    if (!is.null(measure)) .bad_input(sprintf("`measure` is not for a result of kind \"%s\"", about$kind))
    return(plot_network(x))
  }
  if (combined) return(.bb_uniform(.bb_draw(x, type, measure, case, label)))
  # Any other figure of several panels gives its panels, one figure each; a figure of one panel is given as it is.
  if (!(about$kind %in% c("field_status", "keyword_status", "author_status"))) {
    return(.bb_figure_apart(.bb_uniform(.bb_draw(x, type, measure, case, label))))
  }
  if (!is.null(type)) .bad_input(sprintf("`type` is not for a result of kind \"%s\"", about$kind))
  # One figure per section, of the sections that hold an indicator asked for.
  sections <- .ft_sections(x, measure)
  figures <- lapply(sections, \(indicators) .bb_uniform(.bb_draw(x, NULL, indicators, case, label)))
  structure(figures, class = "scientometrics_figures")
}

#' Draw a set of figures one after the other
#'
#' `print()` of a `scientometrics_figures` draws each of its figures in turn
#' on the current graphics device. Such a set is what
#' `plot(x, combined = FALSE)` returns for a [field_trends()],
#' [vocabulary_trends()] or [authorship_trends()] result: one `ggplot` per section
#' of indicators, in place of one figure with a panel for every indicator.
#'
#' @param x A `scientometrics_figures`: a list of `ggplot` objects named by
#'   their section.
#' @param ... Unused.
#' @return `x`, invisibly. The figures are drawn as a side effect.
#' @examples
#' papers <- data.frame(year = rep(2012:2021, each = 6), authors = "A; B",
#'                      keywords = rep(c("a; b", "b; c", "c; d"), 20))
#' status <- field_trends(papers, references = FALSE)
#' figures <- plot(status, combined = FALSE)
#' names(figures)
#' figures
#' @seealso [plot.scientometrics_result()], [field_trends()]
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
  drawn_from <- if (kind %in% c("field_status", "keyword_status", "author_status")) "years" else names(tables)[1L]
  if (length(columns) == 0L || !(drawn_from %in% names(columns)) || is.na(columns[[drawn_from]])) {
    .bad_input("`span` and `drop` are for a figure by year; the figure of this result is not drawn by year")
  }
  from <- if (is.null(span) || is.na(span[1L])) -Inf else span[1L]
  to <- if (is.null(span) || is.na(span[2L])) Inf else span[2L]
  if (!is.null(drop) && !(is.numeric(drop) && length(drop) >= 1L && all(is.finite(drop)) && all(drop == round(drop)))) {
    .bad_input("`drop` must be years, such as 2026 or c(2020, 2021)")
  }
  by_year <- !is.na(columns)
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
  entry <- c(trend = "name", cooccurrence = "name", production = "author")[about$kind]
  if (!is.na(entry)) {
    if (identical(about$what, "documents")) .bad_input("`n` is for a figure of entries; this result has none")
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
  if (case == "title") {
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
  if (!(is.null(type) && is.null(measure))) return(.bb_plot_trend_as(table, about, type, measure))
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
  rolling <- .bb_drawing$rolling
  if (!is.null(rolling) && length(names_shown) > 1L) {
    # The rolling mean is the line of each entry; its years are on a grid, every year present.
    table$papers <- .bb_rolled(table$papers, table$name, rolling, table$year)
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
    table$run <- cumsum(c(TRUE, diff(table$year) != 1))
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
    return(base + ggplot2::geom_line(colour = .bb_palette[1L], linewidth = .bb_lw(0.8), na.rm = TRUE) +
             .bb_panels(width = 22L) + .bb_panel_titles())
  }
  base +
    ggplot2::geom_line(ggplot2::aes(colour = .data$name, linetype = .data$name), linewidth = .bb_lw(0.8), na.rm = TRUE) +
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

.bb_plot_growth <- function(table, about) {
  curve <- about$tables$fitted
  ggplot2::ggplot(curve, ggplot2::aes(x = .data$year)) +
    ggplot2::geom_col(ggplot2::aes(y = .data$papers), fill = .bb_palette[6L], width = 0.8) +
    ggplot2::geom_line(ggplot2::aes(y = .data$fitted), colour = .bb_palette[4L], linewidth = .bb_lw(0.9),
                       linetype = "dashed") +
    # The line named where it ends: the subtitle is not drawn (no figure titles).
    # Named at its start, in the open space above the first years.
    ggplot2::annotate("text", x = min(curve$year), y = curve$fitted[1L] + 0.15 * max(curve$papers, curve$fitted),
                      label = "fitted exponential", hjust = 0, vjust = 0, size = 3.2, colour = .bb_palette[4L]) +
    .bb_year_axis(n = 5L) +
    ggplot2::scale_y_continuous(labels = \(v) format(v, big.mark = ",")) +
    ggplot2::labs(title = about$title, subtitle = "Bars: papers per year. Dashed line: fitted exponential growth.",
                  x = NULL, y = "Papers") +
    .bb_theme()
}
