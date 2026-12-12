# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Six papers, the last without keywords. MOOC is on 4, Chatbot on 3, Feedback on 2.
# Journal A holds papers 1, 2 and 5; journal B papers 3, 4 and 6.
papers <- data_tidy(data.frame(
  keywords = c("MOOC; Chatbot", "MOOC", "Chatbot; MOOC; Feedback", "Feedback", "MOOC; Chatbot", NA),
  journal = c("A", "A", "B", "B", "A", "B"), year = 2018:2023, cited_by_count = c(4, 2, 0, 1, 3, 0),
  stringsAsFactors = FALSE))
quiet <- suppressMessages
drawn <- \(figure) inherits(figure, "ggplot") && !inherits(try(ggplot2::ggplot_build(figure), silent = TRUE), "try-error")

test_that(".combinations() counts the papers of each whole set of entries", {
  sets <- as.data.frame(.combinations(papers))
  expect_identical(names(sets), c("rank", "combination", "entries", "papers", "percent_papers"))
  # Hand-counted: MOOC with Chatbot on papers 1 and 5; MOOC alone on 2; Feedback alone on 4;
  # the three together on 3. Paper 6 has none and is not counted.
  expect_identical(sets$combination, c("MOOC + Chatbot", "MOOC", "Feedback", "MOOC + Chatbot + Feedback"))
  expect_equal(sets$papers, c(2L, 1L, 1L, 1L))
  expect_equal(sets$entries, c(2L, 1L, 1L, 3L))
  expect_equal(sets$percent_papers, 100 * c(2, 1, 1, 1) / 6)
  expect_equal(sets$rank, c(1L, 2L, 2L, 2L))
  # Every paper with a followed entry is in one combination and one only.
  expect_equal(sum(sets$papers), 5L)
  # `n` cuts the table; `remove` leaves an entry out of the sets.
  expect_equal(nrow(as.data.frame(.combinations(papers, n = 2))), 2L)
  expect_false(any(grepl("Feedback", as.data.frame(quiet(.combinations(papers, remove = "feedback")))$combination)))
  # The order of the papers does not matter.
  expect_identical(as.data.frame(.combinations(papers[6:1, ])), sets)
  expect_true(drawn(plot(.combinations(papers))))
  expect_error(.combinations(papers, entries = 1), class = "scientometrics_bad_input")
  expect_error(.combinations(papers, what = "sources"), class = "error")
  expect_error(.combinations(data.frame(year = 2020)), class = "scientometrics_bad_input")
})

test_that(".cooccurrence() gives each pair what the totals lead one to expect, and the residual", {
  pairs <- as.data.frame(quiet(.cooccurrence(papers, "keywords", "sources")))
  cell <- \(name, by) pairs[pairs$name == name & pairs$by == by, ]
  # Hand-computed. The table: MOOC 3 and 1, Chatbot 2 and 1, Feedback 0 and 2; A holds 5, B 4, 9 in all.
  expect_equal(cell("MOOC", "A")$expected, 4 * 5 / 9)
  expect_equal(cell("MOOC", "A")$residual, (3 - 20 / 9) / sqrt(20 / 9))
  expect_equal(cell("Feedback", "B")$expected, 2 * 4 / 9)
  expect_equal(cell("Feedback", "B")$residual, (2 - 8 / 9) / sqrt(8 / 9))
  # The expected papers of the cells shown and of the empty one add to the papers of the table.
  expect_equal(sum(pairs$expected) + 2 * 5 / 9, 9)
})

test_that("each kind of figure is drawn for the result it belongs to", {
  top <- .frequencies(papers, "keywords")
  expect_true(all(vapply(c("marimekko", "waffle"), \(type) drawn(plot(top, type = type)), logical(1))))
  expect_true(drawn(plot(top, type = "marimekko", label = "count")))
  expect_error(plot(top, type = "donut"), class = "scientometrics_bad_input")
  # The tiles fill the space once: their areas add to it, each in proportion to its value.
  tiles <- .bb_tiles(c(4, 3, 2), width = 1.5)
  area <- (tiles$xmax - tiles$xmin) * (tiles$ymax - tiles$ymin)
  expect_equal(area, 1.5 * c(4, 3, 2) / 9)
  expect_equal(c(min(tiles$xmin), max(tiles$xmax), min(tiles$ymin), max(tiles$ymax)), c(0, 1.5, 0, 1))
  expect_identical(.bb_on_fill(c("#000000", "#F0E442")), c("#FFFFFF", "#000000"))
  pairs <- quiet(.cooccurrence(papers, "keywords", "sources"))
  expect_true(all(vapply(c("matrix", "heatmap", "stacked", "contrast", "rose"), \(type) drawn(plot(pairs, type = type)), logical(1))))
  expect_true(drawn(plot(.trends(papers, "keywords"), type = "citations")))
  # Beyond the nine colours of the palette, every entry still has a colour of its own.
  expect_true(all(vapply(10:30, \(n) length(unique(.bb_many_colours(n))) == n, logical(1))))
  expect_identical(.bb_many_colours(3L), .bb_palette[c(1, 4, 3)])
  # A waffle has a hundred squares.
  expect_equal(nrow(ggplot2::ggplot_build(plot(top, type = "waffle"))$data[[1]]), 100L)
  expect_error(plot(top, type = "contrast"), class = "scientometrics_bad_input")
  # Two things at once draw a marimekko too: a column per group, cut by the entries.
  expect_true(drawn(plot(pairs, type = "marimekko")))
  # A ranking by period draws a marimekko per period.
  expect_true(drawn(plot(.frequencies(papers, "keywords", every = 3), type = "marimekko")))
  uncited <- papers[setdiff(names(papers), "cited_by_count")]
  expect_error(plot(.trends(uncited, "keywords"), type = "citations"), class = "scientometrics_bad_input")
})

test_that(".frequencies() counts two things with `by`: a field, or any column", {
  # Hand-counted: journal A holds the papers of 2018, 2019 and 2022; journal B those of 2020, 2021 and 2023.
  by_year <- as.data.frame(.frequencies(papers, "sources", by = "year"))
  expect_identical(names(by_year), c("name", "by", "papers", "percent_name", "percent_by", "expected", "residual"))
  expect_equal(nrow(by_year), 6L)
  expect_true(all(by_year$papers == 1L))
  expect_setequal(by_year$by[by_year$name == "A"], c("2018", "2019", "2022"))
  # A column that is not a field is kept whole, whatever `n`.
  expect_equal(length(unique(as.data.frame(.frequencies(papers, "sources", by = "year", n = 1))$by)), 3L)
  # With a field, the same table as .cooccurrence().
  expect_identical(as.data.frame(.frequencies(papers, "keywords", by = "sources")),
                   as.data.frame(.cooccurrence(papers, "keywords", "sources", n = 20)))
  expect_true(drawn(plot(.frequencies(papers, "sources", by = "year"), type = "marimekko")))
  expect_true(drawn(plot(.frequencies(papers, "keywords", by = "sources"), type = "marimekko", label = "count")))
  # Columns that are years keep the order of the years.
  built <- .bb_ordered(as.data.frame(.frequencies(papers, "sources", by = "year")))
  expect_identical(levels(built$by), as.character(2018:2023))
  expect_error(.frequencies(papers, by = "year"), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "sources", by = "nothing"), class = "scientometrics_bad_input")
  expect_error(.frequencies(papers, "sources", by = "year", every = 2), class = "scientometrics_bad_input")
})

test_that("a ranking is drawn by its papers or by its share of the papers", {
  top <- .frequencies(papers, "keywords")
  by_share <- plot(top, measure = "percent")
  expect_true(drawn(by_share))
  # Hand-counted: MOOC is on 4 of the 6 papers.
  expect_equal(max(ggplot2::ggplot_build(by_share)$data[[1]]$x), 100 * 4 / 6)
  expect_error(plot(top, measure = "rank"), class = "scientometrics_bad_input")
  expect_error(plot(top, type = "waffle", measure = "percent"), class = "scientometrics_bad_input")
})

test_that("network_of() speaks the grammar of bibnets and returns what bibnets returns", {
  skip_if_not_installed("bibnets")
  written <- data_tidy(data.frame(
    authors = c("Mohammed Saqr; Sonsoles Lopez-Pernas", "Mohammed Saqr", "Sonsoles Lopez-Pernas; Mohammed Saqr; Matti Tedre",
                "Matti Tedre"), year = 2020:2023, stringsAsFactors = FALSE))
  # The arguments of bibnets, under their own names and with their own defaults; its `top_n` is `n` here.
  shared <- c("counting", "similarity", "threshold", "min_occur")
  expect_true(all(c(shared, "n") %in% names(formals(network_of))))
  expect_identical(formals(network_of)[shared], formals(bibnets::author_network)[shared])
  expect_identical(formals(network_of)$n, formals(bibnets::author_network)$top_n)
  expect_true(all(c(shared, "n") %in% names(formals(plot_network))) && all(c(shared, "n") %in% names(formals(plot_map))))
  # Whatever is asked, the answer is the one bibnets gives for the same arguments.
  same <- \(...) expect_identical(as.data.frame(network_of(written, "authors", ...)), as.data.frame(bibnets::author_network(written, ...)))
  same()
  same(similarity = "jaccard")
  same(counting = "fractional", similarity = "cosine", threshold = 0.1)
  expect_identical(as.data.frame(network_of(written, "authors", n = 2)), as.data.frame(bibnets::author_network(written, top_n = 2)))
  # Hand-counted: Saqr and Lopez-Pernas share papers 1 and 3; Jaccard is 2 over the 3 papers that have either.
  plain <- as.data.frame(network_of(written, "authors"))
  expect_named(plain, c("from", "to", "weight", "count"))
  expect_equal(plain$count[1], 2)
  expect_equal(as.data.frame(network_of(written, "authors", similarity = "jaccard"))$weight[1], 2 / 3)
  # The package adds no function and no column of its own to this.
  expect_false(exists("links", asNamespace("scientometrics"), inherits = FALSE))
})

test_that("plot_network() draws the network bibnets returns, and says what was asked of it", {
  skip_if_not_installed("bibnets")
  worded <- data_tidy(data.frame(keywords = c("MOOC; Chatbot", "MOOC; Feedback", "Chatbot; MOOC; Feedback", "Dashboard"),
                               year = 2020:2023, stringsAsFactors = FALSE))
  expect_message(figure <- plot_network(worded, "keywords"),
                 "counting = \"full\", similarity = \"none\", threshold = 0, min_occur = 1, n = 20: 3 entries, 3 links")
  expect_true(drawn(figure))
  built <- ggplot2::ggplot_build(figure)
  edges <- as.data.frame(network_of(worded, "keywords"))
  # Every link of bibnets is a line, in two halves; every entry with a link is a point of its own colour.
  expect_length(unique(built$data[[1]]$group), 2L * nrow(edges))
  expect_equal(nrow(built$data[[2]]), length(unique(c(edges$from, edges$to))))
  expect_length(unique(built$data[[2]]$colour), 3L)
  # The width of a line is the weight bibnets gave it: with Jaccard, never above 1.
  expect_message(by_jaccard <- plot_network(worded, "keywords", similarity = "jaccard"), "similarity = \"jaccard\"")
  expect_true(max(ggplot2::ggplot_build(by_jaccard)$plot$layers[[1]]$data$value) <= 1)
  expect_null(figure$labels$title)
  # A network with no link has no figure.
  expect_error(suppressMessages(plot_network(worded, "keywords", threshold = 99)), class = "scientometrics_bad_input")
})

test_that("plot_map() draws the countries, and the country network of bibnets when asked", {
  skip_if_not_installed("maps")
  placed <- data_tidy(data.frame(country = c("Finland; Spain", "Finland", "Spain; Australia"),
                               corresponding_country = c("Finland", "Finland", "Spain"), year = 2021:2023))
  alone <- plot_map(placed)
  expect_true(drawn(alone))
  expect_length(alone$layers, 1L)
  expect_true(drawn(plot_map(placed, measure = "percent")))
  expect_error(plot_map(placed, links = NA), class = "scientometrics_bad_input")
  expect_error(plot_map(data_tidy(data.frame(journal = "A", year = 2020))), class = "scientometrics_bad_input")
  skip_if_not_installed("bibnets")
  expect_message(joined <- plot_map(placed, links = TRUE), "countries network of bibnets")
  expect_length(joined$layers, 2L)
  # Hand-counted: two pairs share a paper, Finland with Spain and Spain with Australia; each is one line.
  expect_equal(nrow(ggplot2::ggplot_build(joined)$data[[2]]), nrow(as.data.frame(network_of(placed, "countries"))))
  expect_equal(nrow(as.data.frame(network_of(placed, "countries"))), 2L)
})

# ---- the figure verbs, by hand ----------------------------------------------------------

test_that(".combinations() follows only the `entries` most frequent entries, counted by hand", {
  # entries = 2 follows MOOC (4 papers) and Chatbot (3). Papers 1, 3 and 5 carry both (Feedback is not followed on 3);
  # paper 2 carries MOOC alone; paper 4 carries only Feedback and paper 6 nothing: neither is counted.
  two <- as.data.frame(.combinations(papers, entries = 2))
  expect_identical(two$combination, c("MOOC + Chatbot", "MOOC"))
  expect_equal(two$papers, c(3L, 1L))
  expect_equal(two$percent_papers, 100 * c(3, 1) / 6)
  expect_equal(get_results(.combinations(papers, entries = 2), "combinations"), two, ignore_attr = TRUE)
  expect_error(.combinations(papers, n = 0), class = "scientometrics_bad_input")
  expect_error(.combinations(papers, column = "no_such_column"), class = "scientometrics_bad_input")
  expect_error(.combinations(papers, span = c(2030, 2031)), class = "scientometrics_bad_input")
})

test_that("the figure verbs draw the papers of a ranking, counted by hand", {
  skip_if_not_installed("ggplot2")
  ranked <- .describe(data.frame(SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL A", "JOURNAL C", "JOURNAL B"),
                                PY = c(2020, 2020, 2021, 2022, 2022, 2023)), "sources")
  # Journal A holds 3 papers, B 2, C 1: three bars of those lengths.
  bars <- ggplot2::ggplot_build(plot_bar(ranked))$data[[1L]]
  expect_equal(sort(bars$x, decreasing = TRUE), c(3, 2, 1))
  # A waffle shares 100 squares: 50, 33.3 and 16.7 give 50, 33 and 16, and the square left goes to the
  # largest remainder (16.7): 50, 33, 17.
  squares <- ggplot2::ggplot_build(plot_waffle(ranked))$data[[1L]]
  expect_equal(nrow(squares), 100L)
  expect_equal(sort(as.vector(table(squares$fill)), decreasing = TRUE), c(50L, 33L, 17L))
  # The tiles of a marimekko have the areas of the shares 3/6, 2/6 and 1/6, and fill the space once.
  tiles <- ggplot2::ggplot_build(plot_marimekko(ranked))$data[[1L]]
  area <- (tiles$xmax - tiles$xmin) * (tiles$ymax - tiles$ymin)
  expect_equal(area / sum(area), c(3, 2, 1) / 6)
  expect_error(plot_waffle(list()), class = "scientometrics_bad_input")
  expect_error(plot_marimekko(field_growth(data.frame(PY = 2015:2020))), class = "scientometrics_bad_input")
})

test_that("plot_map() shades each country by its corresponding authors' papers, whatever the order of the papers", {
  skip_if_not_installed("maps")
  placed <- data_tidy(data.frame(country = c("Finland; Spain", "Finland", "Spain; Australia"),
                               corresponding_country = c("Finland", "Finland", "Spain"), year = 2021:2023))
  shaded <- \(figure) {
    world <- figure$data
    unique(world[!is.na(world$papers), c("region", "papers")])
  }
  # Finland is the corresponding country of papers 1 and 2, Spain of paper 3; Australia of none.
  by_papers <- shaded(plot_map(placed))
  expect_setequal(by_papers$region, c("Finland", "Spain"))
  expect_equal(by_papers$papers[by_papers$region == "Finland"], 2)
  expect_equal(by_papers$papers[by_papers$region == "Spain"], 1)
  by_share <- shaded(plot_map(placed, measure = "percent"))
  expect_equal(by_share$papers[by_share$region == "Finland"], 100 * 2 / 3)
  expect_equal(sum(by_share$papers), 100)
  expect_equal(plot_map(placed[3:1, ])$data$papers, plot_map(placed)$data$papers)
  expect_error(plot_map(placed, links = "yes"), class = "scientometrics_bad_input")
})

test_that("plot_network() draws every entry and link of bibnets, whatever the order of the papers", {
  skip_if_not_installed("bibnets")
  worded <- data_tidy(data.frame(keywords = c("MOOC; Chatbot", "MOOC; Feedback", "Chatbot; MOOC; Feedback", "Dashboard"),
                               year = 2020:2023, stringsAsFactors = FALSE))
  # Hand-counted: CHATBOT-MOOC on papers 1 and 3, FEEDBACK-MOOC on 2 and 3, CHATBOT-FEEDBACK on 3; DASHBOARD has
  # no link and is not drawn. MOOC (weight 2 + 2) is at the top of the circle.
  figure <- quiet(plot_network(worded, "keywords"))
  points <- ggplot2::ggplot_build(figure)$data[[2L]]
  expect_equal(nrow(points), 3L)
  expect_equal(c(points$x[1L], points$y[1L]), c(0, 1))
  expect_setequal(unique(figure$layers[[1L]]$data$value), c(1, 2))
  expect_identical(figure$layers[[3L]]$data$name[1L], "MOOC")
  reversed <- quiet(plot_network(worded[4:1, ], "keywords"))
  expect_identical(reversed$layers[[3L]]$data$name, figure$layers[[3L]]$data$name)
  expect_error(quiet(plot_network(worded, "sources")), class = "scientometrics_bad_input")
})

test_that("plot_network() refuses a communities that is not one method", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  links <- data.frame(from = c("a", "a", "b"), to = c("b", "c", "c"))
  expect_s3_class(plot_network(links, communities = TRUE), "cograph_network")
  expect_error(plot_network(links, communities = 3), class = "scientometrics_bad_input")
  expect_error(plot_network(links, communities = c("louvain", "walktrap")), class = "scientometrics_bad_input")
})

test_that("plot_bands() draws one mark per paper, in every variation", {
  skip_on_cran()
  # Four papers a year: AI on 10 papers, MOOC on 10, LMS on 4.
  yearly <- data.frame(
    PY = rep(2018:2022, each = 4),
    DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS", "AI; MOOC", "AI", "MOOC", "LMS",
           "AI", "AI; MOOC", "AI", "LMS", "AI", "AI", "AI", "AI; LMS"))
  topics <- .trends(yearly, what = "keywords", n = 3)
  marks_of <- \(figure) ggplot2::layer_data(figure, 2L)
  ticks <- plot_bands(topics, seed = 1)
  expect_true(drawn(ticks))
  # One tick per paper: 10 + 10 + 4. Each within half a year of a year of the data.
  expect_equal(nrow(marks_of(ticks)), 24L)
  expect_true(all(marks_of(ticks)$x >= 2017.5 & marks_of(ticks)$x <= 2022.5))
  # A rate is a paper in every 1,000 of the year: 10 * the sum of the yearly percents, here 250 per paper of four.
  expect_equal(nrow(marks_of(plot_bands(topics, unit = "rate", seed = 1))), 250L * 24L)
  # Without jitter every mark is on its year; dots stay inside the band.
  expect_true(all(marks_of(plot_bands(topics, jitter = 0, seed = 1))$x %in% 2018:2022))
  dots <- marks_of(plot_bands(topics, marks = "dots", height = 0.5, seed = 1))
  expect_equal(nrow(dots), 24L)
  expect_true(all(abs(dots$y - round(dots$y)) <= 0.25))
  # Points: one per entry and year with a paper (MOOC 4 years, AI 4, LMS 4).
  expect_equal(nrow(marks_of(plot_bands(topics, marks = "points", seed = 1))), 12L)
  # The diamond is the mean year of the papers: MOOC (4,3,2,1,0 papers) at 2019; the earliest band is on top.
  diamonds <- ggplot2::layer_data(ticks, 3L)
  expect_equal(diamonds$x[which.max(diamonds$y)], 2019)
  # Colours: three for the verdicts, a run over the years, one, or the caller's.
  expect_setequal(marks_of(ticks)$colour, c("#0072B2", "#1B1B1F", "#D55E00"))
  expect_setequal(marks_of(plot_bands(topics, background = "dark", seed = 1))$colour, c("#56B4E9", "#FFFFFF", "#E69F00"))
  expect_equal(length(unique(marks_of(plot_bands(topics, colour = "year", seed = 1))$colour)), 5L)
  expect_identical(unique(marks_of(plot_bands(topics, colour = "none", colours = "#009E73", seed = 1))$colour), "#009E73")
  expect_equal(unique(marks_of(plot_bands(topics, thickness = 1.5, seed = 1))$linewidth), 1.5)
  # Fewer layers without the diamond and the texts; `n` cuts the entries.
  expect_length(plot_bands(topics, diamond = FALSE, seed = 1)$layers, 2L)
  expect_length(plot_bands(topics, labels = TRUE, seed = 1)$layers, 5L)
  expect_setequal(marks_of(plot_bands(topics, labels = TRUE, seed = 1))$colour, c("#0072B2", "#1B1B1F", "#D55E00"))
  expect_equal(nrow(ggplot2::layer_data(plot_bands(topics, n = 2, seed = 1), 1L)), 2L)
  # Lines: one path per entry, coloured by the share; a ring at the peak year (MOOC 2018, AI 2022).
  lines <- plot_bands(topics, marks = "lines", seed = 1)
  expect_true(drawn(lines))
  expect_equal(length(unique(ggplot2::layer_data(lines, 1L)$group)), 3L)
  expect_true(all(c(2018, 2022) %in% ggplot2::layer_data(lines, 2L)$x))
  expect_equal(unique(ggplot2::layer_data(plot_bands(topics, marks = "lines", thickness = 2, seed = 1), 1L)$linewidth), 2)
  expect_error(plot_bands(topics, marks = "lines", colours = "#0072B2", seed = 1), class = "scientometrics_bad_input")
  axis_labels <- \(figure) ggplot2::ggplot_build(figure)$layout$panel_params[[1L]]$y$get_labels()
  expect_setequal(axis_labels(ticks), c("AI (10)", "MOOC (10)", "LMS (4)"))
  expect_setequal(axis_labels(plot_bands(topics, counts = FALSE, seed = 1)), c("AI", "MOOC", "LMS"))
  # The same seed, the same figure; the random numbers of the session are not moved.
  expect_identical(marks_of(plot_bands(topics, seed = 3)), marks_of(plot_bands(topics, seed = 3)))
  expect_false(identical(marks_of(plot_bands(topics, seed = 3))$x, marks_of(ticks)$x))
  set.seed(11); expected <- stats::runif(1)
  set.seed(11); plot_bands(topics, seed = 3); expect_identical(stats::runif(1), expected)
  # A span too short for the trend tests is drawn in one colour.
  short <- .trends(yearly[yearly$PY < 2021, ], what = "keywords", n = 3)
  expect_length(unique(marks_of(plot_bands(short, seed = 1))$colour), 1L)
  expect_error(plot_bands(topics, marks = "stripes", seed = 1), class = "scientometrics_bad_input")
  expect_error(plot_bands(topics, jitter = 2, seed = 1), class = "scientometrics_bad_input")
  expect_error(plot_bands(topics, thickness = 0, seed = 1), class = "scientometrics_bad_input")
  expect_error(plot_bands(topics, colours = c("red", "blue"), seed = 1), class = "scientometrics_bad_input")
  expect_error(plot_bands(.trends(yearly), seed = 1), class = "scientometrics_bad_input")
  expect_error(plot_bands(yearly, seed = 1), class = "scientometrics_bad_input")
})
