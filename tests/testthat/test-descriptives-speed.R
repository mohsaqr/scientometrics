# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# data_descriptives() made faster: each rewritten part against a copy of the code it replaced.

# ---- references: the code before the change ---------------------------------------------------

old.bb_sum_by <- function(x, code, bins) {
  sums <- numeric(bins)
  if (length(x) == 0L) return(sums)
  grouped <- rowsum(x, code, reorder = TRUE)
  sums[as.integer(rownames(grouped))] <- grouped[, 1L]
  sums
}

old.bb_h_by <- function(cited, code, groups) {
  known <- !is.na(cited)
  by_citations <- order(code[known], -cited[known], method = "radix")
  group <- code[known][by_citations]
  sorted <- cited[known][by_citations]
  place <- sequence(tabulate(group, nbins = groups))
  as.integer(old.bb_sum_by(as.numeric(sorted >= place), group, groups))
}

old.bb_count <- function(term) {
  term <- .bb_one_spelling(term)
  levels <- sort(unique(term))
  code <- match(term, levels)
  papers <- tabulate(code, nbins = length(levels))
  by_count <- order(-papers, method = "radix")
  list(name = levels[by_count], papers = papers[by_count], code = match(code, by_count))
}

old.bb_table <- function(data, what, column, sep, remove = NULL, caller = NULL, only_found = FALSE) {
  tokens <- .bb_tokens(data, what, column, sep)
  if (!is.null(remove)) {
    gone <- .bb_removed(tokens$term, remove, if (is.null(column)) .bb_rules[[what]] else "tag", what, caller, only_found)
    tokens$row <- tokens$row[!gone]
    tokens$term <- tokens$term[!gone]
    if (!is.null(tokens$share)) tokens$share <- tokens$share[!gone]
  }
  c(tokens, old.bb_count(tokens$term))
}

old.bb_indices <- function(row, term, team, cited, all_years, current_year, authors) {
  entries <- unique(term)
  code <- match(term, entries)
  size <- tabulate(code, nbins = length(entries))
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
                      m_index = ifelse(current_year >= first_year, h / (current_year - first_year + 1), NA_real_),
                      i10_index = as.vector(rowsum(as.integer(sorted >= 10), group, reorder = TRUE)),
                      citations = as.vector(rowsum(sorted, group, reorder = TRUE)),
                      papers = size, first_year = first_year, stringsAsFactors = FALSE)
  if (authors) {
    shared <- cited[row] / team
    by_share <- order(code, -shared, method = "radix")
    h_frac <- as.vector(rowsum(as.integer(shared[by_share] >= place), code[by_share], reorder = TRUE))
    table <- cbind(table[c("name", "h_index")], h_frac = h_frac, table[setdiff(names(table), c("name", "h_index"))])
  }
  table
}

old.bb_describe_entries <- function(data, what, n, column, sep, remove) {
  counted <- old.bb_table(data, what, column, sep, remove, "describe")
  entries <- length(counted$name)
  once <- .bb_first_pairs(counted$row, counted$code, entries)
  held <- list(row = counted$row[once], code = counted$code[once])
  papers <- tabulate(held$code, nbins = entries)
  table <- data.frame(name = counted$name, papers = papers, percent_papers = 100 * papers / nrow(data),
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
    active[active == 0] <- NA_real_
    table$active_years <- active
  }
  if ("AU" %in% names(data) && !(what == "authors" && is.null(column))) {
    authors <- .bb_tokens(data, "authors", NULL, sep)
    spelled <- .bb_one_spelling(authors$term)
    names_written <- unique(spelled)
    written <- .bb_spread_by_row(held$row, held$code, authors$row, match(spelled, names_written), nrow(data))
    table$authors <- tabulate(written$code[.bb_first_pairs(written$code, written$value, length(names_written))],
                              nbins = entries)
  }
  if ("TC" %in% names(data)) {
    cited <- .bb_number(data$TC)[held$row]
    known <- !is.na(cited)
    with_count <- tabulate(held$code[known], nbins = entries)
    table$citations <- old.bb_sum_by(ifelse(known, cited, 0), held$code, entries)
    table$citations_per_paper <- ifelse(with_count > 0L, table$citations / with_count, NA_real_)
    table$uncited_percent <- ifelse(with_count > 0L, 100 * old.bb_sum_by(as.numeric(known & cited == 0), held$code, entries) / with_count,
                                    NA_real_)
    table$h_index <- old.bb_h_by(cited, held$code, entries)
  }
  table <- table[order(-table$papers, table$name, method = "radix"), ]
  table <- cbind(rank = rank(-table$papers, ties.method = "min"), table)
  rownames(table) <- NULL
  shown <- .bb_head(table, n)
  .bb_result(shown, "entries", what, sprintf("%s: %s of %s", tools::toTitleCase(.bb_label(what, column)),
                                             format(nrow(shown), big.mark = ","), format(nrow(table), big.mark = ",")),
             ranking = TRUE)
}

old.bb_references <- function(data, sep) {
  rows <- if ("SR" %in% names(data)) which(.bb_first_label(data$SR)) else seq_len(nrow(data))
  cited <- if (is.list(data$CR)) data$CR[rows] else as.character(data$CR)[rows]
  blocks <- split(seq_along(cited), ceiling(seq_along(cited) / 50000))
  distinct <- lapply(blocks, \(block) {
    apart <- if (is.list(cited)) cited[block] else strsplit(cited[block], sep, fixed = TRUE)
    term <- .bb_on_unique(unlist(apart, use.names = FALSE), \(written) trimws(.bb_squash(written)))
    unique(term[!is.na(term) & nzchar(term)])
  })
  length(unique(unlist(distinct, use.names = FALSE)))
}

old.collaboration <- function(data, year = "PY", sep = ";") {
  data <- .bb_check(data)
  tokens <- .bb_tokens(data, "authors", NULL, sep)
  size <- tokens$per_paper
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
  rownames(table) <- NULL
  table
}

# ---- a corpus with what the rewrites must keep -------------------------------------------------

# Names in two cases, an author twice on one paper, papers without authors, without a year or without a citation
# count, blank cells, a large team, sources with commas and spaces, keywords in mixed case.
descriptives_corpus <- function(n = 400L, seed = 5L) {
  seeded <- function(code) {
    had <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
    old <- if (had) get(".Random.seed", envir = globalenv())
    on.exit(if (had) assign(".Random.seed", old, envir = globalenv()) else rm(".Random.seed", envir = globalenv()),
            add = TRUE)
    set.seed(seed)
    code()
  }
  seeded(\() {
    pool_au <- c(sprintf("AUTHOR %03d", seq_len(150)), sprintf("Author %03d", 1:20), "van Dam P", "VANDA K", "O'Brien T")
    pool_kw <- c(sprintf("term %02d", 1:60), "Learning analytics", "learning analytics", "Self-report", "self report")
    pick <- \(pool, k) paste(sample(pool, k, TRUE), collapse = ";")
    size <- pmin(1L + stats::rpois(n, 2), 9L)
    size[c(3L, 17L)] <- c(60L, 25L)
    au <- vapply(size, \(k) pick(pool_au, k), character(1))
    au[c(5L, 9L)] <- c(NA, "")
    au[11L] <- "AUTHOR 001;AUTHOR 001;AUTHOR 002"
    data.frame(
      AU = au,
      SO = sample(c("JOURNAL, A", "Journal B", "JOURNAL C ", " ", "ACTA  D"), n, TRUE),
      AU_UN = vapply(size, \(k) pick(sprintf("UNIV %02d", 1:30), k), character(1)),
      AU_CO = vapply(size, \(k) pick(c("FINLAND", "SPAIN", "Spain", "CHINA | INDIA", "INDIA"), k), character(1)),
      AU1_CO = sample(c("FINLAND", "SPAIN", "CHINA", NA), n, TRUE),
      DE = ifelse(stats::runif(n) < 0.1, NA, vapply(sample(1:5, n, TRUE), \(k) pick(pool_kw, k), character(1))),
      ID = vapply(sample(1:6, n, TRUE), \(k) pick(toupper(pool_kw), k), character(1)),
      DT = sample(c("ARTICLE", "REVIEW", "Letter"), n, TRUE),
      PY = ifelse(stats::runif(n) < 0.05, NA, sample(c(1999, 2005:2022), n, TRUE)),
      TC = ifelse(stats::runif(n) < 0.05, NA, stats::rnbinom(n, size = 0.6, mu = 12)),
      CR = vapply(sample(0:8, n, TRUE), \(k) if (k == 0L) NA_character_ else
        pick(c(sprintf("SMITH J, %d, J A, V1, P%d", 2000:2010, 1:11), "smith j,  2001, j a, v1, p2", " "), k), character(1)),
      stringsAsFactors = FALSE)
  })
}

# ---- tests ------------------------------------------------------------------------------------------

# testthat collates in the C locale, where an order by bytes is the order of sort(). The fast order must also hold
# where the locale collates otherwise: TRUE when such a locale, of those tried, is now set.
collate_like_people <- function() {
  # Sys.setlocale() warns, and gives "", for a locale the system does not have: that one is passed over.
  set <- \(locale) withCallingHandlers(Sys.setlocale("LC_COLLATE", locale), warning = \(w) {
    if (grepl("cannot be honored", conditionMessage(w), fixed = TRUE)) invokeRestart("muffleWarning")
  })
  !is.null(Find(\(locale) nzchar(set(locale)), c("en_US.UTF-8", "en_US.utf8", "en_GB.UTF-8")))
}

test_that(".bb_sort_text() sorts as sort() does, by bytes or by collation", {
  cases <- list(
    capitals = c("SMITH J", "SMITHERS A", "LEE A", "LEE-SMITH A", "O'BRIEN T", "OBRIEN Z", "AUTHOR 10", "AUTHOR 9"),
    mixed = c("apple", "Zebra", "Learning", "learning analytics", "LEE A", "van Dam P", "VANDA K"),
    accents = c("ÉCOLE", "ECOLE", "Ångström", "ANGSTROM", "zeta", "Zürich"),
    punctuation = c("A-B", "A B", "A,B", "A_B", "A.B", "A;B", "AB", "A1", "a1"),
    missing = c("B", NA, "A", NA),
    repeated = c("B", "A", "B", "a", "A"),
    one = "X",
    none = character())
  invisible(lapply(cases, \(text) expect_identical(.bb_sort_text(text), sort(text))))
  # The order of the input does not matter.
  set.seed(2)
  shuffled <- sample(cases$mixed)
  expect_identical(.bb_sort_text(shuffled), sort(cases$mixed))
  # Many names in capitals: the fast order is taken, and it is sort()'s.
  many <- sprintf("AUTHOR%06d %s", sample.int(1e5, 3000), sample(LETTERS, 3000, TRUE))
  expect_identical(.bb_sort_text(many), sort(many))
  # In a locale that collates capitals and small letters together, as people read them.
  before <- Sys.getlocale("LC_COLLATE")
  on.exit(Sys.setlocale("LC_COLLATE", before), add = TRUE)
  if (!collate_like_people()) skip("no locale that collates other than by bytes")
  expect_false(identical(sort(cases$mixed), cases$mixed[order(cases$mixed, method = "radix")]))
  invisible(lapply(cases, \(text) expect_identical(.bb_sort_text(text), sort(text))))
  expect_identical(.bb_sort_text(many), sort(many))
  papers <- descriptives_corpus()
  data <- .bb_check(papers)
  invisible(lapply(c("authors", "keywords", "sources"), \(field) {
    expect_identical(.bb_table(data, field, NULL, ";"), old.bb_table(data, field, NULL, ";"))
  }))
})

test_that(".bb_count() counts as with sort(), and .bb_sum_by() and .bb_h_by() as before", {
  papers <- descriptives_corpus()
  data <- .bb_check(papers)
  invisible(lapply(c("sources", "authors", "institutions", "keywords", "keywords_plus", "document_types"), \(field) {
    expect_identical(.bb_table(data, field, NULL, ";"), old.bb_table(data, field, NULL, ";"))
  }))
  set.seed(4)
  code <- sample.int(50L, 500L, TRUE)
  x <- stats::rnorm(500L)
  expect_identical(.bb_sum_by(x, code, 60L), old.bb_sum_by(x, code, 60L))
  expect_identical(.bb_sum_by(numeric(), integer(), 3L), old.bb_sum_by(numeric(), integer(), 3L))
  cited <- ifelse(stats::runif(500L) < 0.1, NA, stats::rpois(500L, 8))
  expect_identical(.bb_h_by(cited, code, 60L), old.bb_h_by(cited, code, 60L))
})

test_that(".bb_distinct_spread() counts the distinct values of each code as the whole spread does", {
  set.seed(8)
  rows <- 300L
  at <- sample.int(rows, 1200L, TRUE)
  values <- sample.int(90L, 1200L, TRUE)
  row <- sample.int(rows, 700L, TRUE)
  code <- sample.int(40L, 700L, TRUE)
  whole <- .bb_spread_by_row(row, code, at, values, rows)
  expected <- tabulate(whole$code[.bb_first_pairs(whole$code, whole$value, 90L)], nbins = 45L)
  expect_identical(.bb_distinct_spread(row, code, at, values, rows, 45L, 90L), expected)
  # Blocks of any size give the same counts: one code per block, or all codes in one.
  expect_identical(.bb_distinct_spread(row, code, at, values, rows, 45L, 90L, block = 1), expected)
  expect_identical(.bb_distinct_spread(row, code, at, values, rows, 45L, 90L, block = 37), expected)
  # The order of the pairs does not matter.
  turned <- rev(seq_along(row))
  expect_identical(.bb_distinct_spread(row[turned], code[turned], at, values, rows, 45L, 90L, block = 37), expected)
  expect_identical(.bb_distinct_spread(integer(), integer(), at, values, rows, 5L, 90L), integer(5L))
})

test_that("the entries of a field are described as before, given their tables or not", {
  papers <- descriptives_corpus()
  data <- .bb_check(papers)
  authors <- .bb_table(data, "authors", NULL, ";")
  invisible(lapply(c("sources", "authors", "institutions", "countries", "keywords", "keywords_plus", "document_types"), \(field) {
    before <- old.bb_describe_entries(data, field, Inf, NULL, ";", NULL)
    expect_identical(.bb_describe_entries(data, field, Inf, NULL, ";", NULL), before)
    expect_identical(.bb_describe_entries(data, field, Inf, NULL, ";", NULL, counted = .bb_table(data, field, NULL, ";"),
                                          authors = authors), before)
    expect_identical(.bb_describe_entries(data, field, 5, NULL, ";", NULL), old.bb_describe_entries(data, field, 5, NULL, ";", NULL))
  }))
  left_out <- .bb_remove_quiet(.bb_remove_list(c("JOURNAL A", "learning analytics")))
  expect_identical(.bb_describe_entries(data, "keywords", Inf, NULL, ";", left_out),
                   old.bb_describe_entries(data, "keywords", Inf, NULL, ";", left_out))
})

test_that("the indices of authors and sources are those of the summed tables", {
  papers <- descriptives_corpus()
  data <- .bb_check(papers)
  cited <- .bb_number(data$TC)
  tokens <- .bb_tokens(data, "authors", NULL, ";")
  dated <- !is.na(cited[tokens$row])
  row <- tokens$row[dated]
  term <- tokens$term[dated]
  team <- tokens$per_paper[row]
  years <- .bb_number(data$PY)
  expect_identical(.bb_indices(row, term, team, cited, years, 2026, TRUE),
                   old.bb_indices(row, term, team, cited, years, 2026, TRUE))
  expect_identical(.bb_indices(row, term, NULL, cited, years, 2026, FALSE),
                   old.bb_indices(row, term, NULL, cited, years, 2026, FALSE))
  expect_identical(.bb_indices(integer(), character(), integer(), cited, years, 2026, TRUE),
                   old.bb_indices(integer(), character(), integer(), cited, years, 2026, TRUE))
  # A paper without a count of citations is the caller's to leave out.
  expect_error(.bb_indices(which(is.na(cited))[1L], "X", 1L, cited, years, 2026, TRUE), "count of citations")
})

test_that("authorship_collaboration() counts each year as the scan of each year did", {
  papers <- descriptives_corpus()
  strip <- \(result) {
    table <- as.data.frame(result)
    rownames(table) <- NULL
    table
  }
  expect_identical(strip(suppressMessages(authorship_collaboration(papers))), old.collaboration(papers))
  # Years of different widths are each written alone.
  papers$PY[1:30] <- 999
  expect_identical(strip(suppressMessages(authorship_collaboration(papers))), old.collaboration(papers))
  # No years at all: the table of all papers alone.
  papers$PY <- NA
  expect_identical(strip(suppressMessages(authorship_collaboration(papers))), old.collaboration(papers))
})

test_that("the cited references are counted as before", {
  papers <- descriptives_corpus()
  data <- .bb_check(papers)
  expect_identical(.bb_references(data, ";"), old.bb_references(data, ";"))
  apart <- data
  apart$CR <- strsplit(as.character(apart$CR), ";", fixed = TRUE)
  apart$CR[is.na(data$CR)] <- list(character())
  expect_identical(.bb_references(apart, ";"), old.bb_references(apart, ";"))
})

test_that("a summary of a field holds what the description of the corpus reads", {
  papers <- descriptives_corpus()
  data <- .bb_check(papers)
  counted <- .bb_table(data, "keywords", NULL, ";")
  summary <- .bb_field_summary(counted)
  expect_identical(summary$entries, length(counted$name))
  expect_identical(summary$appearances, length(counted$term))
  expect_identical(summary$papers_with, length(unique(counted$row)))
  # The description from summaries given is the description that counts the fields itself.
  given <- \(what) .bb_field_summary(.bb_table(data, what, NULL, ";"))
  expect_identical(.describe(papers, current_year = 2026, summarised = given), .describe(papers, current_year = 2026))
})

test_that("shared tables are each counted once and let go after the last planned read", {
  papers <- descriptives_corpus()
  data <- .bb_check(papers)
  counted <- 0L
  local_mocked_bindings(.bb_table = function(...) {
    counted <<- counted + 1L
    old.bb_table(...)
  })
  table_of <- .bb_shared_tables(data, ";", c(authors = 3, sources = 1))
  held <- environment(table_of)$held
  expect_identical(table_of("authors"), old.bb_table(data, "authors", NULL, ";"))
  expect_identical(ls(held), "authors")
  table_of("authors")
  table_of("authors")
  expect_identical(counted, 1L)
  expect_identical(ls(held), character())
  # A read past the plan, or of a field not planned, counts again and gives the same table.
  expect_identical(table_of("authors"), old.bb_table(data, "authors", NULL, ";"))
  expect_identical(table_of("keywords"), old.bb_table(data, "keywords", NULL, ";"))
  expect_identical(counted, 3L)
  expect_identical(ls(held), character())
})

test_that("data_descriptives() gives each table of its own verb, whatever is shared or left out", {
  skip_on_cran()
  papers <- descriptives_corpus()
  quiet <- \(x) suppressMessages(x)
  report <- quiet(data_descriptives(papers, current_year = 2026, seed = 1))
  expect_identical(as.data.frame(report), as.data.frame(quiet(field_descriptives(papers, current_year = 2026))))
  expect_identical(as.data.frame(report, table = "dominance_factor"), as.data.frame(quiet(author_dominance(papers))))
  expect_identical(as.data.frame(report, table = "collaboration"), as.data.frame(quiet(authorship_collaboration(papers))))
  expect_identical(as.data.frame(report, table = "describe_institutions"),
                   as.data.frame(old.bb_describe_entries(.bb_check(papers), "institutions", 20, NULL, ";", NULL)))
  expect_identical(as.data.frame(report, table = "describe_authors"),
                   as.data.frame(old.bb_describe_entries(.bb_check(papers), "authors", 20, NULL, ";", NULL)))
  # Fields left out of the tables are still described in the corpus; values left out are left out of the tables only.
  some <- quiet(data_descriptives(papers, fields = c("keywords", "countries"), current_year = 2026, seed = 1))
  expect_identical(as.data.frame(some), as.data.frame(report))
  expect_identical(as.data.frame(some, table = "describe_keywords"), as.data.frame(report, table = "describe_keywords"))
  removed <- quiet(data_descriptives(papers, remove = c("JOURNAL, A", "AUTHOR 001"), current_year = 2026, seed = 1))
  expect_identical(as.data.frame(removed), as.data.frame(report))
  left_out <- .bb_remove_quiet(.bb_remove_list(c("JOURNAL, A", "AUTHOR 001")))
  expect_identical(as.data.frame(removed, table = "describe_authors"),
                   as.data.frame(old.bb_describe_entries(.bb_check(papers), "authors", 20, NULL, ";", left_out)))
  expect_identical(as.data.frame(removed, table = "describe_sources"),
                   as.data.frame(old.bb_describe_entries(.bb_check(papers), "sources", 20, NULL, ";", left_out)))
  # Without authors, the tables that need them are left out and the others made.
  expect_message(no_authors <- data_descriptives(subset(papers, select = -AU), current_year = 2026, seed = 1), "left out")
  expect_false("dominance_factor" %in% summary(no_authors)$table)
  expect_true("describe_keywords" %in% summary(no_authors)$table)
  skip_on_os("windows")
  two <- quiet(data_descriptives(papers, current_year = 2026, cores = 2, seed = 1))
  expect_identical(two, report)
})
