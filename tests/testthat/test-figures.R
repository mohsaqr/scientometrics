# Six papers, the last without keywords. MOOC is on 4, Chatbot on 3, Feedback on 2.
# Journal A holds papers 1, 2 and 5; journal B papers 3, 4 and 6.
papers <- as_tidy(data.frame(
  keywords = c("MOOC; Chatbot", "MOOC", "Chatbot; MOOC; Feedback", "Feedback", "MOOC; Chatbot", NA),
  journal = c("A", "A", "B", "B", "A", "B"), year = 2018:2023, cited_by_count = c(4, 2, 0, 1, 3, 0),
  stringsAsFactors = FALSE))
quiet <- suppressMessages
drawn <- \(figure) inherits(figure, "ggplot") && !inherits(try(ggplot2::ggplot_build(figure), silent = TRUE), "try-error")

test_that("combinations() counts the papers of each whole set of entries", {
  sets <- as.data.frame(combinations(papers))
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
  # `top` cuts the table; `remove` leaves an entry out of the sets.
  expect_equal(nrow(as.data.frame(combinations(papers, top = 2))), 2L)
  expect_false(any(grepl("Feedback", as.data.frame(quiet(combinations(papers, remove = "feedback")))$combination)))
  # The order of the papers does not matter.
  expect_identical(as.data.frame(combinations(papers[6:1, ])), sets)
  expect_true(drawn(plot(combinations(papers))))
  expect_error(combinations(papers, n = 1), class = "scientometrics_bad_input")
  expect_error(combinations(papers, what = "sources"), class = "error")
  expect_error(combinations(data.frame(year = 2020)), class = "scientometrics_bad_input")
})

test_that("cooccurrence() gives each pair what the totals lead one to expect, and the residual", {
  pairs <- as.data.frame(quiet(cooccurrence(papers, "keywords", "sources")))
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
  top <- frequencies(papers, "keywords")
  expect_true(all(vapply(c("marimekko", "waffle"), \(type) drawn(plot(top, type = type)), logical(1))))
  expect_true(drawn(plot(top, type = "marimekko", label = "count")))
  expect_error(plot(top, type = "donut"), class = "scientometrics_bad_input")
  # The tiles fill the space once: their areas add to it, each in proportion to its value.
  tiles <- .bb_tiles(c(4, 3, 2), width = 1.5)
  area <- (tiles$xmax - tiles$xmin) * (tiles$ymax - tiles$ymin)
  expect_equal(area, 1.5 * c(4, 3, 2) / 9)
  expect_equal(c(min(tiles$xmin), max(tiles$xmax), min(tiles$ymin), max(tiles$ymax)), c(0, 1.5, 0, 1))
  expect_identical(.bb_on_fill(c("#000000", "#F0E442")), c("#FFFFFF", "#000000"))
  pairs <- quiet(cooccurrence(papers, "keywords", "sources"))
  expect_true(all(vapply(c("matrix", "heatmap", "stacked", "contrast", "rose"), \(type) drawn(plot(pairs, type = type)), logical(1))))
  expect_true(drawn(plot(trends(papers, "keywords"), type = "citations")))
  # Beyond the nine colours of the palette, every entry still has a colour of its own.
  expect_true(all(vapply(10:30, \(n) length(unique(.bb_many_colours(n))) == n, logical(1))))
  expect_identical(.bb_many_colours(3L), .bb_palette[c(1, 4, 3)])
  # A waffle has a hundred squares.
  expect_equal(nrow(ggplot2::ggplot_build(plot(top, type = "waffle"))$data[[1]]), 100L)
  expect_error(plot(top, type = "contrast"), class = "scientometrics_bad_input")
  # Two things at once draw a marimekko too: a column per group, cut by the entries.
  expect_true(drawn(plot(pairs, type = "marimekko")))
  # A ranking by period draws a marimekko per period.
  expect_true(drawn(plot(frequencies(papers, "keywords", every = 3), type = "marimekko")))
  uncited <- papers[setdiff(names(papers), "cited_by_count")]
  expect_error(plot(trends(uncited, "keywords"), type = "citations"), class = "scientometrics_bad_input")
})

test_that("frequencies() counts two things with `by`: a field, or any column", {
  # Hand-counted: journal A holds the papers of 2018, 2019 and 2022; journal B those of 2020, 2021 and 2023.
  by_year <- as.data.frame(frequencies(papers, "sources", by = "year"))
  expect_identical(names(by_year), c("name", "by", "papers", "percent_name", "percent_by", "expected", "residual"))
  expect_equal(nrow(by_year), 6L)
  expect_true(all(by_year$papers == 1L))
  expect_setequal(by_year$by[by_year$name == "A"], c("2018", "2019", "2022"))
  # A column that is not a field is kept whole, whatever `n`.
  expect_equal(length(unique(as.data.frame(frequencies(papers, "sources", by = "year", n = 1))$by)), 3L)
  # With a field, the same table as cooccurrence().
  expect_identical(as.data.frame(frequencies(papers, "keywords", by = "sources")),
                   as.data.frame(cooccurrence(papers, "keywords", "sources", n = 20)))
  expect_true(drawn(plot(frequencies(papers, "sources", by = "year"), type = "marimekko")))
  expect_true(drawn(plot(frequencies(papers, "keywords", by = "sources"), type = "marimekko", label = "count")))
  # Columns that are years keep the order of the years.
  built <- .bb_ordered(as.data.frame(frequencies(papers, "sources", by = "year")))
  expect_identical(levels(built$by), as.character(2018:2023))
  expect_error(frequencies(papers, by = "year"), class = "scientometrics_bad_input")
  expect_error(frequencies(papers, "sources", by = "nothing"), class = "scientometrics_bad_input")
  expect_error(frequencies(papers, "sources", by = "year", every = 2), class = "scientometrics_bad_input")
})

test_that("a ranking is drawn by its papers or by its share of the papers", {
  top <- frequencies(papers, "keywords")
  by_share <- plot(top, measure = "percent")
  expect_true(drawn(by_share))
  # Hand-counted: MOOC is on 4 of the 6 papers.
  expect_equal(max(ggplot2::ggplot_build(by_share)$data[[1]]$x), 100 * 4 / 6)
  expect_error(plot(top, measure = "rank"), class = "scientometrics_bad_input")
  expect_error(plot(top, type = "waffle", measure = "percent"), class = "scientometrics_bad_input")
})

test_that("network_of() speaks the grammar of bibnets and returns what bibnets returns", {
  skip_if_not_installed("bibnets")
  written <- as_tidy(data.frame(
    authors = c("Mohammed Saqr; Sonsoles Lopez-Pernas", "Mohammed Saqr", "Sonsoles Lopez-Pernas; Mohammed Saqr; Matti Tedre",
                "Matti Tedre"), year = 2020:2023, stringsAsFactors = FALSE))
  # The arguments of bibnets, under their own names and with their own defaults.
  shared <- c("counting", "similarity", "threshold", "min_occur", "top_n")
  expect_true(all(shared %in% names(formals(network_of))))
  expect_identical(formals(network_of)[shared], formals(bibnets::author_network)[shared])
  expect_true(all(shared %in% names(formals(plot_network))) && all(shared %in% names(formals(plot_map))))
  # Whatever is asked, the answer is the one bibnets gives for the same arguments.
  same <- \(...) expect_identical(as.data.frame(network_of(written, "authors", ...)), as.data.frame(bibnets::author_network(written, ...)))
  same()
  same(similarity = "jaccard")
  same(counting = "fractional", similarity = "cosine", threshold = 0.1)
  same(top_n = 2)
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
  worded <- as_tidy(data.frame(keywords = c("MOOC; Chatbot", "MOOC; Feedback", "Chatbot; MOOC; Feedback", "Dashboard"),
                               year = 2020:2023, stringsAsFactors = FALSE))
  expect_message(figure <- plot_network(worded, "keywords"),
                 "counting = \"full\", similarity = \"none\", threshold = 0, min_occur = 1, top_n = 20: 3 entries, 3 links")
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
  placed <- as_tidy(data.frame(country = c("Finland; Spain", "Finland", "Spain; Australia"),
                               corresponding_country = c("Finland", "Finland", "Spain"), year = 2021:2023))
  alone <- plot_map(placed)
  expect_true(drawn(alone))
  expect_length(alone$layers, 1L)
  expect_true(drawn(plot_map(placed, measure = "percent")))
  expect_error(plot_map(placed, links = NA), class = "scientometrics_bad_input")
  expect_error(plot_map(as_tidy(data.frame(journal = "A", year = 2020))), class = "scientometrics_bad_input")
  skip_if_not_installed("bibnets")
  expect_message(joined <- plot_map(placed, links = TRUE), "countries network of bibnets")
  expect_length(joined$layers, 2L)
  # Hand-counted: two pairs share a paper, Finland with Spain and Spain with Australia; each is one line.
  expect_equal(nrow(ggplot2::ggplot_build(joined)$data[[2]]), nrow(as.data.frame(network_of(placed, "countries"))))
  expect_equal(nrow(as.data.frame(network_of(placed, "countries"))), 2L)
})
