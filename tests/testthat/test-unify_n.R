# One argument, `n`, says how many entries a ranking returns (0.2.3): what is asked for is what the result
# holds, what printing shows and what the figures draw. Synthetic data: thirty entries of every field, entry
# i on 31 - i papers, so that every ranking has more than twenty rows and no two neighbours tie.

quiet_n <- \(expr) suppressMessages(expr)

ranked_papers <- function() {
  entry <- rep(seq_len(30), times = 30:1)
  paper <- seq_along(entry)
  beside <- entry %% 30 + 1L
  data.frame(
    AU = sprintf("AUTHOR %02d X;AUTHOR %02d X", entry, beside),
    DE = sprintf("KEYWORD %02d;KEYWORD %02d", entry, beside),
    SO = sprintf("JOURNAL %02d", entry),
    AU_CO = sprintf("COUNTRY %02d;COUNTRY %02d", entry, beside),
    AU1_CO = sprintf("COUNTRY %02d", entry),
    AU_UN = sprintf("UNIV %02d;UNIV %02d", entry, beside),
    DT = "ARTICLE",
    PY = 2010 + paper %% 10,
    TC = (paper * 7) %% 23,
    SR = sprintf("PAPER %03d, %d", paper, 2010 + paper %% 10),
    CR = sprintf("WRITER%02d A, %d, SOURCE %02d, V1, P%d; WRITER%02d A, %d, SOURCE %02d, V1, P%d", entry, 1980 + entry,
                 entry, entry, beside, 1980 + beside, beside, beside),
    stringsAsFactors = FALSE)
}

# Every ranking of the package that the data above supports, as a function of the papers and `n`.
rankings <- list(
  author_descriptives = author_descriptives, keyword_descriptives = keyword_descriptives,
  source_descriptives = source_descriptives, country_descriptives = country_descriptives,
  institution_descriptives = institution_descriptives, author_hindex = author_hindex, source_hindex = source_hindex,
  author_positions = author_positions, author_dominance = author_dominance, citation_ranking = citation_ranking,
  country_collaboration = country_collaboration, citation_normalised = citation_normalised,
  reference_ranking = reference_ranking, source_bradford = source_bradford,
  keyword_combinations = \(data, n) keyword_combinations(data, n = n, entries = 6),
  keyword_timing = \(data, n) keyword_timing(data, n = n, n_per_year = 30))

test_that("the one check of `n` takes a whole number of 1 or more, Inf or \"all\", and refuses the rest by class", {
  expect_identical(.bb_n(1), 1)
  expect_identical(.bb_n(20L), 20L)
  expect_identical(.bb_n(Inf), Inf)
  expect_identical(.bb_n("all"), Inf)
  expect_identical(.bb_n(3, least = 3), 3)
  lapply(list(0, -1, 2.5, NA_real_, "some", "ALL", c(1, 2), NULL, TRUE, -Inf),
         \(bad) expect_error(.bb_n(bad), class = "scientometrics_bad_input"))
  expect_error(.bb_n(2, least = 3), class = "scientometrics_bad_input")
  # A network of bibnets takes NULL for every entry: NULL, Inf and "all" are the same request.
  expect_null(.bb_n_network(NULL))
  expect_null(.bb_n_network(Inf))
  expect_null(.bb_n_network("all"))
  expect_identical(.bb_n_network(7), 7)
  expect_error(.bb_n_network(0), class = "scientometrics_bad_input")
})

test_that("every ranking returns 20 entries by default, and `n` only cuts the same ranking", {
  papers <- ranked_papers()
  lapply(names(rankings), \(name) {
    ranking <- rankings[[name]]
    default <- as.data.frame(quiet_n(ranking(papers, n = 20)))
    more <- as.data.frame(quiet_n(ranking(papers, n = 25)))
    every <- quiet_n(ranking(papers, n = Inf))
    # Twenty by default; more when more are asked for; every entry with Inf.
    expect_lte(nrow(default), 20L)
    expect_gte(nrow(as.data.frame(every)), nrow(more))
    expect_gte(nrow(more), nrow(default))
    # "all" is Inf.
    expect_identical(quiet_n(ranking(papers, n = "all")), every, label = name)
    # A whole number of 1 or more, by class.
    expect_error(quiet_n(ranking(papers, n = 0)), class = "scientometrics_bad_input")
    expect_error(quiet_n(ranking(papers, n = "many")), class = "scientometrics_bad_input")
    expect_error(quiet_n(ranking(papers, n = 1.5)), class = "scientometrics_bad_input")
    # The result is marked as a ranking: it is printed and drawn whole.
    expect_true(.bb_is_ranking(every), label = name)
  })
  # The first 20 rows of a longer ranking are the ranking of 20: `n` changes no value, it cuts.
  cutting <- setdiff(names(rankings), c("author_dominance", "keyword_timing"))
  lapply(cutting, \(name) {
    ranking <- rankings[[name]]
    expect_equal(utils::head(as.data.frame(quiet_n(ranking(papers, n = 25))), 20L),
                 as.data.frame(quiet_n(ranking(papers, n = 20))), ignore_attr = TRUE, label = name)
  })
  # The default of each exported ranking is 20.
  exported <- c("author_descriptives", "keyword_descriptives", "source_descriptives", "country_descriptives",
                "institution_descriptives", "type_descriptives", "author_hindex", "source_hindex", "author_positions",
                "author_dominance", "citation_ranking", "country_collaboration", "citation_normalised",
                "reference_ranking", "reference_list", "reference_bursts", "reference_trajectories", "source_bradford",
                "citation_historiograph", "keyword_combinations", "author_combinations", "keyword_timing",
                "author_timing", "source_timing", "country_timing", "institution_timing", "type_timing",
                "authorship_trends", "vocabulary_trends", "data_descriptives")
  defaults <- vapply(exported, \(name) formals(get(name, asNamespace("scientometrics")))$n, numeric(1))
  expect_identical(unname(defaults), rep(20, length(exported)))
})

test_that("a ranking of the authors with most papers keeps its authors whatever n, though its second order differs", {
  # author_dominance() takes the n authors with most papers, then orders them by the factor: the 20 of n = 20 are
  # among the 25 of n = 25, with the same values.
  papers <- ranked_papers()
  twenty <- as.data.frame(author_dominance(papers, n = 20))
  more <- as.data.frame(author_dominance(papers, n = 25))
  expect_true(all(twenty$author %in% more$author))
  at <- match(twenty$author, more$author)
  expect_equal(twenty$dominance_factor, more$dominance_factor[at])
  expect_identical(twenty$papers, more$papers[at])
})

test_that("source_bradford() lists n sources and computes its zones and fit over every source", {
  papers <- ranked_papers()
  listed <- source_bradford(papers)
  every <- source_bradford(papers, n = Inf)
  expect_identical(nrow(as.data.frame(listed)), 20L)
  expect_identical(nrow(as.data.frame(every)), 30L)
  expect_identical(get_results(listed, "zones"), get_results(every, "zones"))
  expect_identical(get_results(listed, "fit"), get_results(every, "fit"))
  # The zones count the thirty sources, not the twenty listed, and the curve of the figure is that of all thirty.
  expect_identical(sum(get_results(listed, "zones")$sources), 30L)
  expect_identical(nrow(plot(listed)$data), 30L)
  expect_identical(sum(get_results(listed, "zones")$papers), as.numeric(nrow(papers)))
})

test_that("a timing returns its n most frequent terms, in the order of their years, and marks the others", {
  papers <- ranked_papers()
  every <- quiet_n(keyword_timing(papers, n = Inf, n_per_year = 30))
  few <- quiet_n(keyword_timing(papers, n = 5, n_per_year = 30))
  all_terms <- as.data.frame(every)
  kept <- as.data.frame(few)
  expect_identical(nrow(kept), 5L)
  # The five with most appearances, ties by the name.
  most <- all_terms$term[order(-all_terms$frequency, tolower(all_terms$term))][seq_len(5L)]
  expect_setequal(kept$term, most)
  # In the order of the whole table: by median year.
  expect_identical(kept$term, all_terms$term[all_terms$term %in% most])
  expect_false(is.unsorted(kept$year_median))
  marked <- get_results(few, "terms")
  expect_identical(sum(marked$status == "beyond_n"), nrow(all_terms) - 5L)
  expect_identical(sum(get_results(every, "terms")$status == "beyond_n"), 0L)
  expect_message(keyword_timing(papers, n = 5, n_per_year = 30), "beyond n = 5")
})

test_that("printing a ranking shows every row it holds; another long table shows 20 and says how many more", {
  papers <- ranked_papers()
  rows_printed <- \(x, ...) sum(grepl("AUTHOR [0-9]{2} X", utils::capture.output(print(x, ...))))
  expect_identical(rows_printed(author_descriptives(papers)), 20L)
  expect_identical(rows_printed(author_descriptives(papers, n = 28)), 28L)
  expect_identical(rows_printed(author_descriptives(papers, n = Inf)), 30L)
  expect_identical(rows_printed(author_hindex(papers, n = 28)), 28L)
  expect_identical(rows_printed(author_positions(papers, n = 28)), 28L)
  # print(x, n = ) still says how many rows, and then says how many more there are.
  expect_identical(rows_printed(author_descriptives(papers, n = 28), n = 4), 4L)
  expect_output(print(author_descriptives(papers, n = 28), n = 4), "24 more rows; get_results\\(x, \"entries\"\\) gives all")
  expect_no_match(utils::capture.output(print(author_descriptives(papers, n = 28))), "more rows")
  expect_error(print(author_descriptives(papers), n = 0), class = "scientometrics_bad_input")
  # Entries by year are not a ranking of n entries: 20 rows, and the line that says where the rest is.
  yearly <- author_trends(papers, n = 5)
  expect_false(.bb_is_ranking(yearly))
  expect_identical(rows_printed(yearly), 20L + 5L)   # 20 rows of the trends and the 5 rows of the tests
  expect_output(print(yearly), "30 more rows; get_results\\(x, \"trends\"\\) gives all")
  # A ranking by period is a ranking: every row of every period.
  by_period <- author_descriptives(papers, n = 3, every = 5)
  expect_identical(rows_printed(by_period), nrow(as.data.frame(by_period)))
})

test_that("a document shows every row of a ranking, and 20 of another long table", {
  skip_if_not_installed("knitr")
  papers <- ranked_papers()
  rows_shown <- \(html) lengths(regmatches(html, gregexpr("<td[^>]*> ?AUTHOR [0-9]{2} X", html)))
  expect_identical(rows_shown(knitr::knit_print(author_descriptives(papers, n = 28))), 28L)
  expect_identical(rows_shown(knitr::knit_print(author_descriptives(papers, n = 28), n = 3)), 3L)
  expect_identical(rows_shown(knitr::knit_print(author_trends(papers, n = 5))), 20L + 5L)
  # The table of get_results(): a ranking whole, however long; another table of more than 50 rows by its first 20.
  ranking <- get_results(author_descriptives(papers, n = Inf))
  expect_identical(rows_shown(knitr::knit_print(rbind(ranking, ranking, ranking))), 90L)
  expect_identical(rows_shown(knitr::knit_print(get_results(author_trends(papers, n = 30), analysis = "trends"))), 20L)
})

test_that("get_results(x) is the data frame of a result with one table, and the list of a result with several", {
  papers <- ranked_papers()
  one <- get_results(author_descriptives(papers, n = 28))
  expect_s3_class(one, "data.frame")
  expect_identical(nrow(one), 28L)
  expect_equal(one, as.data.frame(author_descriptives(papers, n = 28)), ignore_attr = TRUE)
  # A plain data frame: printing it shows all its rows.
  expect_identical(sum(grepl("AUTHOR [0-9]{2} X", utils::capture.output(print(one)))), 28L)
  # Several tables: the named list, as before.
  several <- get_results(author_trends(papers, n = 5))
  expect_type(several, "list")
  expect_false(is.data.frame(several))
  expect_named(several, c("trends", "tests"))
  expect_true(all(vapply(several, is.data.frame, logical(1))))
  # By name, the one table either way.
  expect_identical(get_results(author_descriptives(papers, n = 28), analysis = "entries"), one)
  # The result of a subject keeps its list of main tables, one per analysis.
  bundle <- get_results(quiet_n(authors(papers, analysis = c("descriptives", "hindex"))))
  expect_named(bundle, c("descriptives", "hindex"))
  expect_true(all(vapply(bundle, is.data.frame, logical(1))))
  expect_error(get_results(author_descriptives(papers), measure = "papers"), class = "scientometrics_bad_input")
})

test_that("every kind of figure draws the entries the result holds, and n draws the first n", {
  papers <- ranked_papers()
  held <- author_descriptives(papers, n = 28)
  entries <- as.data.frame(held)
  drawn_in <- \(figure) ggplot2::ggplot_build(figure)$data[[1L]]
  # Bars: one per entry of the result.
  bars <- figure_bar(held)
  expect_identical(nrow(bars$data), 28L)
  expect_setequal(toupper(sub("^\r", "", as.character(bars$data$key))), entries$name)
  # A marimekko and a waffle hold the same entries: eight parts of their own and the other twenty together.
  tiles <- figure_marimekko(held)
  expect_identical(nrow(tiles$data), 9L)
  expect_identical(sum(tiles$data$papers), sum(entries$papers))
  expect_identical(as.character(tiles$data$name[9L]), "Other: 20 entries")
  expect_identical(tiles$data$papers[9L], sum(entries$papers[9:28]))
  squares <- figure_waffle(held)
  expect_identical(nrow(squares$data), 100L)
  expect_identical(nlevels(squares$data$part), 9L)
  expect_match(levels(squares$data$part)[9L], "Other: 20 entries")
  if (requireNamespace("treemapify", quietly = TRUE)) expect_identical(nrow(figure_treemap(held)$data), 28L)
  # `n` draws the first n entries, the same in every kind; eight or fewer need no "Other".
  expect_identical(nrow(figure_bar(held, n = 5)$data), 5L)
  expect_identical(nrow(plot(held, n = 5)$data), 5L)
  expect_identical(toupper(as.character(figure_marimekko(held, n = 5)$data$name)), entries$name[1:5])
  expect_identical(nlevels(figure_waffle(held, n = 5)$data$part), 5L)
  expect_identical(sum(figure_marimekko(held, n = 12)$data$papers), sum(entries$papers[1:12]))
  expect_error(figure_bar(held, n = 0), class = "scientometrics_bad_input")
  expect_error(plot(field_growth(papers), n = 3), class = "scientometrics_bad_input")
  # The countries of the corresponding authors, drawn by the same rule.
  lands <- country_collaboration(papers, n = 28)
  expect_identical(nlevels(figure_bar(lands)$data$name), 28L)
  expect_identical(sum(figure_marimekko(lands)$data$papers), sum(as.data.frame(lands)$papers))
  expect_identical(nlevels(figure_bar(lands, n = 4)$data$name), 4L)
  # The other rankings draw their rows too: no cap at 30.
  expect_identical(nrow(plot(author_hindex(papers, n = Inf))$data), nrow(as.data.frame(author_hindex(papers, n = Inf))))
  expect_identical(nrow(plot(citation_ranking(papers, n = 45))$data), 45L)
  expect_identical(nrow(plot(quiet_n(citation_normalised(papers, n = 45)))$data), 45L)
  # Entries by year: n keeps the first n entries; a distribution gathers those past eight as "Other".
  yearly <- author_trends(papers, n = 12)
  expect_identical(nlevels(droplevels(figure_lines(yearly, n = 3)$data$name)), 3L)
  spread <- figure_distribution(yearly)
  expect_identical(levels(spread$data$name)[9L], "Other: 4 entries")
  expect_identical(nlevels(figure_distribution(yearly, n = 6)$data$name), 6L)
  expect_identical(nrow(figure_bands(yearly)$layers[[1L]]$data), 12L)
  expect_identical(nrow(figure_bands(yearly, n = 4)$layers[[1L]]$data), 4L)
  # The combinations of a figure are those of the table.
  sets <- keyword_combinations(papers, entries = 6)
  expect_identical(nrow(plot(sets, n = 3)$data), 3L)
})

test_that("bars are set in columns as the entries grow, and past 160 the first 160 are drawn with a message", {
  layout <- .bb_bar_layout
  expect_identical(layout(40L)$columns, 1L)
  expect_identical(layout(41L)$columns, 2L)
  expect_identical(layout(100L)$columns, 3L)
  expect_identical(layout(160L)$columns, 4L)
  expect_identical(levels(layout(100L)$column), c("1 to 34", "35 to 68", "69 to 100"))
  expect_identical(length(layout(100L)$column), 100L)
  # Every entry is in one column, in the order of the ranking.
  expect_false(is.unsorted(as.integer(layout(100L)$column)))
  expect_lte(layout(160L)$scale, 1)
  many <- data.frame(SO = sprintf("JOURNAL %03d", rep(seq_len(170), times = 170:1)), PY = 2020, stringsAsFactors = FALSE)
  hundred <- figure_bar(source_descriptives(many, n = 100))
  expect_identical(nrow(hundred$data), 100L)
  expect_identical(nlevels(hundred$data$column), 3L)
  expect_message(capped <- figure_bar(source_descriptives(many, n = Inf)), "the first 160 of 170 entries")
  expect_identical(nrow(capped$data), 160L)
  expect_no_message(figure_bar(source_descriptives(many, n = 160)))
})

test_that("an earlier argument name gives the result of the present one, with a warning of class scientometrics_renamed", {
  papers <- ranked_papers()
  renamed <- \(old, new) {
    expect_warning(earlier <- quiet_n(old()), class = "scientometrics_renamed")
    expect_identical(earlier, quiet_n(new()))
  }
  # top -> share (a proportion of the entries).
  renamed(\() author_concentration(papers, top = 0.2), \() author_concentration(papers, share = 0.2))
  renamed(\() source_concentration(papers, top = c(0.1, 0.5)), \() source_concentration(papers, share = c(0.1, 0.5)))
  renamed(\() reference_concentration(papers, top = 0.5), \() reference_concentration(papers, share = 0.5))
  # top -> n (a count).
  renamed(\() reference_turnover(papers, top = 5), \() reference_turnover(papers, n = 5))
  renamed(\() reference_periods(papers, width = 5, top = 2), \() reference_periods(papers, width = 5, n = 2))
  # top -> n and n -> entries, in the combinations: a call written with `top` is read as it was written.
  renamed(\() keyword_combinations(papers, top = 4), \() keyword_combinations(papers, n = 4))
  renamed(\() keyword_combinations(papers, n = 5, top = 4), \() keyword_combinations(papers, entries = 5, n = 4))
  # top, a percentage -> share, a proportion; top -> leading.
  renamed(\() authorship_trends(papers, top = 20), \() authorship_trends(papers, share = 0.2))
  renamed(\() vocabulary_trends(papers, top = 4), \() vocabulary_trends(papers, leading = 4))
  # Both names at once, and anything else in `...`, are refused by class.
  expect_error(author_concentration(papers, top = 0.2, share = 0.2), class = "scientometrics_bad_input")
  expect_error(reference_turnover(papers, top = 5, n = 5), class = "scientometrics_bad_input")
  expect_error(vocabulary_trends(papers, top = 4, leading = 4), class = "scientometrics_bad_input")
  expect_error(suppressWarnings(keyword_combinations(papers, n = 5, top = 4, entries = 5)), class = "scientometrics_bad_input")
  expect_error(author_concentration(papers, tops = 0.2), class = "scientometrics_bad_input")
  expect_error(reference_periods(papers, 5, 2, NULL, "work", ";", NULL, 3), class = "scientometrics_bad_input")
  expect_error(suppressWarnings(authorship_trends(papers, top = "ten")), class = "scientometrics_bad_input")
  expect_error(authorship_trends(papers, share = 10), class = "scientometrics_bad_input")
})

test_that("data_descriptives() takes share, and top under its earlier name", {
  papers <- ranked_papers()
  expect_warning(earlier <- quiet_n(data_descriptives(papers, top = 0.5, current_year = 2026)), class = "scientometrics_renamed")
  present <- quiet_n(data_descriptives(papers, share = 0.5, current_year = 2026))
  expect_identical(get_results(earlier, "concentration_authors"), get_results(present, "concentration_authors"))
  expect_true("top_50_percent_share" %in% get_results(present, "concentration_authors")$measure)
  expect_error(quiet_n(data_descriptives(papers, share = 2)), class = "scientometrics_bad_input")
  # A table taken from the analysis is cut by n like any ranking.
  expect_identical(nrow(as.data.frame(keyword_descriptives(present, n = 5))), 5L)
})

test_that("top_n is n in the networks, and the earlier name still builds the same network", {
  skip_if_not_installed("bibnets")
  papers <- ranked_papers()
  expect_warning(earlier <- network_of(papers, "authors", top_n = 5), class = "scientometrics_renamed")
  expect_identical(as.data.frame(earlier), as.data.frame(network_of(papers, "authors", n = 5)))
  expect_identical(as.data.frame(network_of(papers, "authors", n = 5)),
                   as.data.frame(bibnets::author_network(.bb_check(papers), authors = "AU", top_n = 5)))
  # Every entry: NULL (the default), Inf and "all".
  expect_identical(as.data.frame(network_of(papers, "authors", n = Inf)), as.data.frame(network_of(papers, "authors")))
  expect_identical(as.data.frame(network_of(papers, "authors", n = "all")), as.data.frame(network_of(papers, "authors")))
  expect_error(network_of(papers, "authors", n = 0), class = "scientometrics_bad_input")
  expect_error(network_of(papers, "authors", n = 5, top_n = 5), class = "scientometrics_bad_input")
  expect_warning(drawn <- quiet_n(figure_network(papers, "authors", top_n = 5)), class = "scientometrics_renamed")
  expect_s3_class(drawn, "ggplot")
  expect_message(figure_network(papers, "authors", n = 5), "n = 5: ")
  skip_if_not_installed("cograph")
  expect_warning(earlier <- quiet_n(networks(papers, top_n = 5, measures = NULL)), class = "scientometrics_renamed")
  expect_equal(get_results(earlier, "edges"), get_results(quiet_n(networks(papers, n = 5, measures = NULL)), "edges"))
  expect_error(quiet_n(networks(papers, n = 5, top_n = 5)), class = "scientometrics_bad_input")
})

test_that("no exported function has an argument top or top_n", {
  exports <- setdiff(getNamespaceExports("scientometrics"), names(.earlier_names))
  held <- vapply(exports, \(name) {
    object <- get(name, asNamespace("scientometrics"))
    is.function(object) && any(c("top", "top_n") %in% names(formals(object)))
  }, logical(1))
  expect_identical(names(held)[held], character())
})

test_that("a subject gives n to each of its analyses that takes it, and refuses any other argument", {
  papers <- ranked_papers()
  three <- quiet_n(authors(papers, n = 3))
  tables <- get_results(three)
  expect_identical(nrow(tables$descriptives), 3L)
  expect_identical(nrow(tables$hindex), 3L)
  expect_identical(length(unique(tables$trends$name)), 3L)
  expect_identical(length(unique(tables$production$author)), 3L)
  # The same as each function called with n.
  expect_equal(tables$descriptives, as.data.frame(author_descriptives(papers, n = 3)), ignore_attr = TRUE)
  # Every analysis, every entry; those without n (distribution, thresholds, concentration) run as they are.
  every <- quiet_n(sources(papers, analysis = "all", n = Inf))
  all_tables <- get_results(every)
  expect_identical(nrow(all_tables$descriptives), 30L)
  expect_identical(nrow(all_tables$bradford), 30L)
  expect_identical(nrow(all_tables$hindex), nrow(as.data.frame(source_hindex(papers, n = "all"))))
  expect_identical(all_tables$concentration, get_results(source_concentration(papers)))
  expect_identical(quiet_n(sources(papers, analysis = "all", n = "all")), every)
  # With one analysis named, n is an argument of its function like any other.
  expect_identical(nrow(as.data.frame(authors(papers, analysis = "descriptives", n = 4))), 4L)
  # Refused by class: a bad n, and any argument other than n without one analysis named.
  expect_error(authors(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(authors(papers, span = c(2010, 2012)), class = "scientometrics_bad_input")
  expect_error(authors(papers, n = 3, span = c(2010, 2012)), class = "scientometrics_bad_input")
  # Where n defines an indicator it is left alone: the turnover of the references compares its own 50 works.
  cited <- quiet_n(references(papers, analysis = c("ranking", "turnover"), n = 4))
  expect_identical(nrow(get_results(cited, analysis = "ranking")), 4L)
  expect_identical(get_results(cited, analysis = "turnover"), get_results(quiet_n(reference_turnover(papers))))
})

test_that("a table of measures has interval columns only when intervals were computed", {
  papers <- ranked_papers()
  expect_named(get_results(source_concentration(papers)), c("measure", "value"))
  expect_named(get_results(source_concentration(papers, boot = 20, seed = 1)), c("measure", "value", "conf_low", "conf_high"))
  # By period too, and in an analysis.
  expect_named(get_results(source_concentration(papers, every = 5)), c("period", "measure", "value"))
  expect_false("conf_low" %in% names(get_results(quiet_n(data_descriptives(papers, current_year = 2026)), "concentration_sources")))
  # The values are the same with and without the intervals.
  expect_identical(get_results(source_concentration(papers, boot = 20, seed = 1))$value,
                   get_results(source_concentration(papers))$value)
  # Lotka: measure and value, the interval of the maximum-likelihood exponent in two rows after it.
  fit <- get_results(authorship_lotka(data.frame(AU = c("KIM J;LEE A", "KIM J", "LEE A;PARK S;KIM J", "CHO M", "KIM J;RAO P"))),
                     "fit")
  expect_named(fit, c("measure", "value"))
  expect_identical(fit$measure[8:10], c("beta_mle", "beta_mle_low", "beta_mle_high"))
  expect_lt(fit$value[9L], fit$value[8L])
  expect_gt(fit$value[10L], fit$value[8L])
  # The interval is symmetric about the estimate (a Wald interval).
  expect_equal(fit$value[8L] - fit$value[9L], fit$value[10L] - fit$value[8L])
  # The figures that read these tables still draw.
  expect_s3_class(plot(source_concentration(papers)), "ggplot")
  expect_s3_class(plot(source_concentration(papers, every = 5)), "ggplot")
})

test_that("top_n is n in the thematic maps, the measures of a network and the map of the countries", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("igraph")
  papers <- ranked_papers()
  renamed <- \(old, new) {
    expect_warning(earlier <- quiet_n(old()), class = "scientometrics_renamed")
    expect_identical(earlier, quiet_n(new()))
  }
  renamed(\() theme_map(papers, top_n = 10, min_freq = 1), \() theme_map(papers, n = 10, min_freq = 1))
  renamed(\() theme_evolution(papers, years = 2015, top_n = 10, min_freq = 1),
          \() theme_evolution(papers, years = 2015, n = 10, min_freq = 1))
  renamed(\() network_measures(papers, "authors", top_n = 6), \() network_measures(papers, "authors", n = 6))
  expect_error(quiet_n(theme_map(papers, n = 10, top_n = 10)), class = "scientometrics_bad_input")
  expect_error(quiet_n(theme_map(papers, n = 0)), class = "scientometrics_bad_input")
  expect_error(quiet_n(theme_map(papers, terms = 10)), class = "scientometrics_bad_input")
  expect_error(quiet_n(network_measures(papers, "authors", n = 6, top_n = 6)), class = "scientometrics_bad_input")
  # The number of entries changes the map: n is used, not ignored.
  expect_false(identical(get_results(quiet_n(theme_map(papers, n = 10, min_freq = 1)), "words"),
                         get_results(quiet_n(theme_map(papers, n = 20, min_freq = 1)), "words")))
  skip_if_not_installed("maps")
  lands <- data_tidy(data.frame(country = c("Finland; Spain", "Finland", "Spain; Australia"),
                                corresponding_country = c("Finland", "Finland", "Spain"), year = 2021:2023))
  expect_warning(earlier <- quiet_n(figure_map(lands, links = TRUE, top_n = 3)), class = "scientometrics_renamed")
  expect_identical(earlier$layers[[2L]]$data, quiet_n(figure_map(lands, links = TRUE, n = 3))$layers[[2L]]$data)
  expect_error(quiet_n(figure_map(lands, links = TRUE, n = 3, top_n = 3)), class = "scientometrics_bad_input")
  expect_error(quiet_n(figure_map(lands, colour = "red")), class = "scientometrics_bad_input")
})

test_that("a figure of a timing with n draws the terms the timing with that n returns", {
  papers <- ranked_papers()
  every <- quiet_n(keyword_timing(papers, n = Inf, n_per_year = 30))
  few <- quiet_n(keyword_timing(papers, n = 5, n_per_year = 30))
  expect_setequal(toupper(as.character(plot(every, n = 5)$data$term)), as.data.frame(few)$term)
  expect_identical(nrow(plot(every)$data), nrow(as.data.frame(every)))
})
