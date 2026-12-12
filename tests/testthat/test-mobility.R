# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

mobile_papers <- function() {
  data.frame(
    authors = c("Aster A; Birch B", "Aster A; Birch B", "Aster A", "Birch B; Cedar C", "Cedar C", "Cedar C", "Dahl D",
                "Dahl D", "Elm E", "Elm E", "Elm E", "Once O"),
    country = c("Finland; Norway", "Finland; Norway", "Sweden", "Norway | Spain; Chile", "Chile", "Chile", "Japan | Korea",
                "Japan", "Peru", "Kenya", "Peru", "Italy"),
    year = c(2018, 2019, 2021, 2021, 2022, 2023, 2019, 2020, 2015, 2017, 2019, 2020), stringsAsFactors = FALSE)
}
quietly <- suppressMessages

test_that("author_mobility() tells migrants, travellers and the authors who stay, by hand-read cases", {
  moved <- quietly(author_mobility(mobile_papers()))
  people <- get_results(moved, "authors")
  # Aster: Finland in 2018 and 2019, Sweden alone in 2021: the tie with Finland is broken.
  aster <- subset(people, name == "Aster A")
  expect_identical(c(aster$type, aster$origin, aster$destination), c("migrant", "Finland", "Sweden"))
  expect_equal(c(aster$first_year, aster$move_year, aster$last_year), c(2018, 2021, 2021))
  expect_false(aster$returned)
  # Birch: always Norway, and Spain beside it in 2021: a traveller with one origin.
  birch <- subset(people, name == "Birch B")
  expect_identical(c(birch$type, birch$direction, birch$destination), c("traveller", "directional", "Spain"))
  # Dahl: Japan and Korea in the first year: no one origin.
  dahl <- subset(people, name == "Dahl D")
  expect_identical(c(dahl$type, dahl$direction), c("traveller", "nondirectional"))
  expect_true(is.na(dahl$destination))
  # Elm: Peru, then Kenya alone, then Peru again: a migrant who returned.
  elm <- subset(people, name == "Elm E")
  expect_identical(elm$type, "migrant")
  expect_true(elm$returned)
  # Cedar stays in Chile and is not listed; an author with one paper is not read.
  expect_false(any(c("Cedar C", "Once O") %in% people$name))
  kinds <- get_results(moved, "types")
  expect_equal(kinds$authors, c(1, 2, 1, 1))
  expect_equal(sum(kinds$percent), 100)
})

test_that("the flows and the places of author_mobility() add up", {
  moved <- quietly(author_mobility(mobile_papers()))
  flows <- get_results(moved, "flows")
  places <- get_results(moved, "places")
  expect_equal(subset(flows, from == "Finland" & to == "Sweden")$migrants, 1)
  expect_equal(subset(flows, from == "Norway" & to == "Spain")$travellers, 1)
  expect_equal(flows$authors, flows$migrants + flows$travellers)
  # Everyone who leaves arrives: over all places, emigrants equal immigrants and the net is zero.
  expect_equal(sum(places$emigrants), sum(places$immigrants))
  expect_equal(sum(places$net), 0)
  expect_equal(sum(places$travellers_out), sum(places$travellers_in))
  expect_equal(subset(places, place == "Sweden")$net, 1)
  # The order of the papers does not change the result.
  shuffled <- mobile_papers()[c(12, 3, 7, 1, 9, 5, 11, 2, 8, 4, 10, 6), ]
  expect_identical(get_results(quietly(author_mobility(shuffled)), "authors"), get_results(moved, "authors"))
})

test_that("author_mobility() tells authors apart by their identifiers, takes `n`, and runs from the subject", {
  papers <- mobile_papers()
  # Two authors written alike, each with an identifier, in two countries: neither has moved.
  alike <- data.frame(authors = c("Kim J", "Kim J", "Kim J", "Kim J"), author_ids = c("1", "1", "2", "2"),
                      country = c("Korea", "Korea", "Canada", "Canada"), year = 2018:2021, stringsAsFactors = FALSE)
  expect_message(by_id <- author_mobility(rbind(alike, data.frame(authors = "Lee A", author_ids = "3",
                                                                  country = c("Korea", "Japan"), year = 2019:2020))),
                 "told apart by their identifiers")
  expect_identical(get_results(by_id, "authors")$name, "Lee A")
  expect_message(by_name <- author_mobility(alike[c("authors", "country", "year")]), "written names")
  expect_identical(get_results(by_name, "authors")$type, "migrant")
  expect_identical(nrow(get_results(quietly(author_mobility(papers, n = 2)), "authors")), 2L)
  expect_identical(get_results(quietly(author_mobility(papers, n = "all")), "authors"),
                   get_results(quietly(author_mobility(papers, n = Inf)), "authors"))
  expect_identical(get_results(quietly(authors(papers, analysis = "mobility")), "authors"),
                   get_results(quietly(author_mobility(papers)), "authors"))
  expect_s3_class(quietly(plot(quietly(author_mobility(papers)))), "ggplot")
  expect_identical(nrow(get_results(quietly(author_mobility(papers, span = c(2018, 2019))), "types")), 4L)
})

test_that("author_mobility() refuses bad input by class", {
  refused <- function(...) expect_error(quietly(author_mobility(...)), class = "scientometrics_bad_input")
  papers <- mobile_papers()
  refused(papers[c("authors", "year")])
  refused(papers, min_papers = 1)
  refused(papers, n = 0)
  refused(papers, level = "institution")
  refused(papers, min_papers = 9)
  refused(transform(papers, country = "Finland; Norway; Sweden"))
  expect_error(author_mobility(papers, level = "city"))
  # No author moves in one direction: the tables are there, the figure is refused.
  still <- data.frame(authors = c("A", "A"), country = c("Peru", "Peru"), year = 2019:2020, stringsAsFactors = FALSE)
  expect_error(quietly(author_mobility(still)), NA)
  expect_error(quietly(plot(quietly(author_mobility(still)))), class = "scientometrics_bad_input")
})

test_that("the flows of author_mobility() are drawn on a map of the world", {
  skip_if_not_installed("maps")
  moved <- quietly(author_mobility(mobile_papers()))
  drawn <- plot_map(moved)
  expect_s3_class(drawn, "ggplot")
  built <- ggplot2::ggplot_build(drawn)
  # One arrow per flow between two countries of the map: Finland to Sweden, Norway to Spain, Peru to Kenya.
  # Each is a dashed line where it leaves, a solid one where it arrives, and a hollow triangle at its end.
  expect_identical(length(unique(built$data[[2L]]$group)), 3L)
  expect_identical(length(unique(built$data[[3L]]$group)), 3L)
  expect_identical(nrow(built$data[[4L]]), 9L)
  expect_s3_class(plot(moved, type = "map"), "ggplot")
  expect_error(plot(moved, type = "globe"), class = "scientometrics_bad_input")
})

test_that("the moves of author_mobility() are a directed cograph network sized by in-degree", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  # Three authors into Sweden from two countries (two of them from Finland), one back from Sweden to Finland.
  papers <- data.frame(authors = rep(c("A", "B", "C", "D"), each = 2),
                       country = c("Finland", "Sweden", "Finland", "Sweden", "Norway", "Sweden", "Sweden", "Finland"),
                       year = rep(c(2018, 2020), 4), stringsAsFactors = FALSE)
  moved <- quietly(author_mobility(papers))
  network <- .mo_network(as.data.frame(moved), attr(moved, "describe"))
  expect_true(cograph::is_directed(network))
  expect_identical(cograph::get_meta(network)$splot$defaults$scale_nodes_by, "indegree")
  nodes <- cograph::get_nodes(network)$label
  edges <- cograph::get_edges(network)
  links <- paste(nodes[edges$from], nodes[edges$to], edges$weight)
  expect_setequal(links, c("Finland Sweden 2", "Norway Sweden 1", "Sweden Finland 1"))
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  expect_s3_class(plot(moved, type = "network"), "cograph_network")
  expect_invisible(plot(moved, type = "network"))
  expect_s3_class(plot_network(moved, layout = "circle"), "cograph_network")
})

test_that("author_mobility() reads the institutions of each author, not those of the paper", {
  # Author A is at X and Y, author B at Y: the paper lists X and Y, which by place would put A at X and B at Y.
  papers <- data.frame(authors = c("A; B", "A; B"), institutions = c("X; Y", "Y; Z"),
                       author_institutions = c("X | Y; Y", "Y; Z"), year = c(2018, 2020), stringsAsFactors = FALSE)
  moved <- as.data.frame(quietly(author_mobility(papers, level = "institution")))
  expect_identical(moved$name, c("A", "B"))
  expect_identical(moved$type, c("traveller", "migrant"))
  expect_identical(moved$origin, c("X; Y", "Y"))
  expect_identical(moved$destination, c(NA, "Z"))
})

test_that("authors without an identifier are not merged into one author", {
  papers <- data.frame(
    AU = c("Able A; Baker B", "Able A; Baker B", "Cole C; Baker B", "Cole C; Baker B"),
    author_ids = c("; A2", "; A2", "; A2", "; A2"),
    country = c("Finland; Sweden", "Finland; Sweden", "Norway; Sweden", "Norway; Sweden"),
    PY = c(2015, 2016, 2017, 2018), DB = "OpenAlex", stringsAsFactors = FALSE
  )
  moved <- suppressMessages(author_mobility(papers))
  types <- get_results(moved, "types")
  # Three people at one place each, none mobile: read by an empty identifier, Able and Cole would be one
  # author who moved from Finland to Norway, and the authors would be two.
  expect_equal(types$authors, c(3, 0, 0, 0))
  expect_equal(nrow(get_results(moved, "authors")), 0L)
})

# Two people written "Kim J", neither with an identifier, each beside a coauthor who has one.
two_kims <- function() {
  data.frame(authors = c("Kim J; Lee A", "Kim J; Lee A", "Kim J; Park B", "Kim J; Park B"),
             author_ids = c("; L1", "; L1", "; P1", "; P1"),
             country = c("Finland; Sweden", "Finland; Sweden", "Norway; Denmark", "Norway; Denmark"),
             year = 2015:2018, stringsAsFactors = FALSE)
}

test_that("an author followed by name alone is said to be, in the message and in the table", {
  # The two Kims cannot be told apart: they are read as one author who moved, and the result says how.
  expect_message(moved <- author_mobility(two_kims()), "2 followed by their identifiers and 1 by name only")
  expect_message(author_mobility(two_kims()), "cannot be told apart")
  said <- tryCatch(author_mobility(two_kims()), message = function(m) conditionMessage(m))
  expect_no_match(said, "told apart by their identifiers")
  people <- get_results(moved, "authors")
  expect_identical(subset(people, name == "Kim J")$followed_by, "name")
  # With identifiers for everyone the sentence is true, and is said.
  known <- transform(two_kims(), author_ids = c("K1; L1", "K1; L1", "K2; P1", "K2; P1"))
  expect_message(by_id <- author_mobility(known), "told apart by their identifiers")
  expect_identical(nrow(get_results(by_id, "authors")), 0L)
  # A mobile author with an identifier is marked so.
  mover <- rbind(known, data.frame(authors = "Lee A", author_ids = "L1", country = "Chile", year = 2019))
  expect_identical(subset(get_results(quietly(author_mobility(mover)), "authors"), name == "Lee A")$followed_by, "identifier")
})

test_that("`by_name = FALSE` leaves out the authors with no identifier, and counts them", {
  expect_message(strict <- author_mobility(two_kims(), by_name = FALSE),
                 "told apart by their identifiers; 4 authorships with no identifier left out")
  expect_identical(nrow(get_results(strict, "authors")), 0L)
  expect_equal(subset(get_results(strict, "types"), type == "not mobile")$authors, 2)
  # Data with no identifiers at all has no author to follow, and bad values are refused.
  expect_error(quietly(author_mobility(mobile_papers(), by_name = FALSE)), class = "scientometrics_bad_input")
  expect_error(quietly(author_mobility(mobile_papers(), by_name = NA)), class = "scientometrics_bad_input")
  expect_error(quietly(author_mobility(mobile_papers(), by_name = "no")), class = "scientometrics_bad_input")
  # The default follows by name: the authors of data without identifiers are all read.
  expect_identical(get_results(quietly(author_mobility(mobile_papers(), by_name = TRUE)), "authors"),
                   get_results(quietly(author_mobility(mobile_papers())), "authors"))
})

test_that("an empty last identifier and a missing cell of identifiers are unknown identifiers, not lost papers", {
  # "a;" beside two authors: the second author has no identifier.
  one <- data.frame(AU = "First; Last", author_ids = "a;", AU_CO = "Finland; Norway", PY = 2020, stringsAsFactors = FALSE)
  read <- .mo_authorships(one, "AU_CO", ";")
  expect_identical(subset(read, name == "First")$followed_by, "identifier")
  expect_identical(subset(read, name == "Last")$followed_by, "name")
  expect_identical(subset(read, name == "Last")$place, "Norway")
  expect_identical(attr(read, "left_out"), 0L)
  # A paper with no identifiers at all beside one that has them: both papers are read.
  two <- data.frame(AU = c("First; Last", "First; Last"), author_ids = c("A1; A2", NA), AU_CO = "Finland; Norway",
                    PY = 2020:2021, stringsAsFactors = FALSE)
  both <- .mo_authorships(two, "AU_CO", ";")
  expect_identical(sort(unique(both$paper)), 1:2)
  expect_identical(subset(both, paper == 2)$followed_by, c("name", "name"))
  expect_identical(subset(both, paper == 1)$followed_by, c("identifier", "identifier"))
  # An empty last place is an author whose place is not known: the paper is read for the others.
  open <- data.frame(AU = "First; Last", AU_CO = "Finland; ", PY = 2020, stringsAsFactors = FALSE)
  expect_identical(.mo_authorships(open, "AU_CO", ";")$name, "First")
  # Lists that differ in what is written cannot be placed: left out, and counted.
  uneven <- data.frame(AU = c("First; Last", "First; Last", "First; Last"), author_ids = c("A1; A2; A3", "A1", "A1; A2"),
                       AU_CO = c("Finland; Norway", "Finland; Norway", "Finland; Norway; Chile"), PY = 2020:2022,
                       stringsAsFactors = FALSE)
  none <- .mo_authorships(uneven, "AU_CO", ";")
  expect_identical(nrow(none), 0L)
  expect_identical(attr(none, "left_out"), 3L)
  # Through the function: the author with an empty last identifier on every paper is followed, by name.
  papers <- data.frame(authors = c("Able A; Baker B", "Able A; Baker B"), author_ids = c("A1;", "A1; "),
                       country = c("Finland; Sweden", "Finland; Norway"), year = 2015:2016, stringsAsFactors = FALSE)
  expect_message(moved <- author_mobility(papers), "1 followed by their identifiers and 1 by name only")
  baker <- subset(get_results(moved, "authors"), name == "Baker B")
  expect_identical(c(baker$type, baker$origin, baker$destination, baker$followed_by), c("migrant", "Sweden", "Norway", "name"))
  # The order of the papers does not change who is read.
  expect_identical(get_results(quietly(author_mobility(papers[2:1, ])), "authors"), get_results(moved, "authors"))
})

# Twelve authors who each move from one country to another, with a different number of papers each, and two
# who are in two countries from the first year (no one origin).
many_movers <- function() {
  from <- c("Finland", "Sweden", "Norway", "Germany", "France", "Spain", "Italy", "Poland", "Austria", "Greece", "Portugal",
            "Ireland")
  each <- do.call(rbind, lapply(seq_along(from), function(i) {
    data.frame(authors = sprintf("Mover %02d", i), country = c(rep(from[i], 14L - i), "Japan"),
               year = 2000 + seq_len(15L - i), stringsAsFactors = FALSE)
  }))
  both <- data.frame(authors = rep(c("Both A", "Both B"), each = 20L), country = "Chile | Peru", year = rep(2001:2020, 2L),
                     stringsAsFactors = FALSE)
  rbind(each, both)
}

test_that("`n` is the mobile authors shown: the table lists them and the figures draw their moves, no other", {
  flows_drawn <- function(figure) nlevels(figure$data$flow)
  # The bundled data: one author asked for, one author listed, one flow drawn (it was 15).
  one <- quietly(author_mobility(computational_thinking, n = 1))
  expect_identical(nrow(get_results(one, "authors")), 1L)
  expect_identical(flows_drawn(plot(one)), 1L)
  expect_match(plot(one)$labels$caption, "The 1 mobile authors with most papers, of 18")
  movers <- many_movers()
  shown <- function(n) {
    moved <- quietly(author_mobility(movers, n = n))
    c(listed = nrow(get_results(moved, "authors")), drawn = sum(plot(moved)$data$authors))
  }
  # The two authors with most papers have no one origin: listed, in no flow, and the figure says so.
  expect_equal(shown(5), c(listed = 5, drawn = 3))
  expect_match(plot(quietly(author_mobility(movers, n = 5)))$labels$caption,
               "The 5 mobile authors with most papers, of 14; 2 of the authors shown have no one origin")
  expect_equal(shown(9), c(listed = 9, drawn = 7))
  expect_equal(shown(Inf), c(listed = 14, drawn = 12))
  expect_identical(shown("all"), shown(Inf))
  # Every author is shown: the caption says only that two of them have no flow.
  expect_identical(plot(quietly(author_mobility(movers, n = "all")))$labels$caption,
                   "2 of the authors shown have no one origin and are in no flow")
  # Every author shown is drawn: there is nothing to say.
  expect_null(plot(quietly(author_mobility(mobile_papers()[1:6, ])))$labels$caption)
  # A figure of fewer authors than the result holds draws the first of them.
  whole <- quietly(author_mobility(movers, n = "all"))
  expect_equal(sum(plot(whole, n = 5)$data$authors), 3)
  # The further tables count every author read, whatever `n`.
  # (the tables carry the `n` asked for, which differs: the values are compared)
  expect_equal(get_results(quietly(author_mobility(movers, n = 3)), "flows"), get_results(whole, "flows"), ignore_attr = TRUE)
  expect_equal(get_results(quietly(author_mobility(movers, n = 3)), "places"), get_results(whole, "places"), ignore_attr = TRUE)
  expect_identical(nrow(get_results(whole, "flows")), 12L)
  # The authors listed are the same whatever the order of the papers.
  set.seed(11)
  shuffled <- movers[sample(nrow(movers)), ]
  expect_identical(get_results(quietly(author_mobility(shuffled, n = 5)), "authors"),
                   get_results(quietly(author_mobility(movers, n = 5)), "authors"))
})

test_that("the map draws the moves of the authors shown, and says what it leaves out", {
  skip_on_cran()
  skip_if_not_installed("maps")
  arrows <- function(figure) length(unique(ggplot2::ggplot_build(figure)$data[[4L]]$group))
  movers <- many_movers()
  expect_identical(arrows(plot(quietly(author_mobility(movers, n = 5)), type = "map")), 3L)
  expect_identical(arrows(plot(quietly(author_mobility(movers, n = "all")), type = "map")), 12L)
  expect_identical(arrows(plot(quietly(author_mobility(computational_thinking, n = 1)), type = "map")), 1L)
  # A place the map does not hold has no arrow, and the figure counts the authors that leaves out.
  odd <- rbind(movers, data.frame(authors = "Away A", country = c(rep("Finland", 30L), "Atlantis"), year = 1990 + 1:31))
  # The five authors with most papers: one to a place off the map, two with no one origin, two with an arrow.
  drawn <- plot(quietly(author_mobility(odd, n = 5)), type = "map")
  expect_identical(arrows(drawn), 2L)
  expect_match(drawn$labels$caption, "The 5 mobile authors with most papers, of 15")
  expect_match(drawn$labels$caption, "2 of the authors shown have no one origin")
  expect_match(drawn$labels$caption, "1 of the authors shown move to or from a place the map does not hold")
  # None of the authors shown has an arrow: refused, by class.
  expect_error(plot(quietly(author_mobility(odd, n = 3)), type = "map"), class = "scientometrics_bad_input")
})

test_that(".mo_meet() tells triangles that meet from triangles that do not", {
  triangle <- function(x, y, size = 1) cbind(x + size * c(0, 1, 0), y + size * c(0, 0, 1))
  expect_true(.mo_meet(triangle(0, 0), triangle(0.2, 0.2)))
  expect_true(.mo_meet(triangle(0, 0), triangle(0, 0)))
  # One inside the other, with no side crossing a side.
  expect_true(.mo_meet(triangle(0, 0, 10), triangle(1, 1, 1)))
  expect_false(.mo_meet(triangle(0, 0), triangle(3, 0)))
  expect_false(.mo_meet(triangle(0, 0), triangle(0.6, 0.6)))
  # Triangles that only touch meet; the order of the two does not matter, nor the order of the corners.
  expect_true(.mo_meet(triangle(0, 0), triangle(1, 0)))
  expect_identical(.mo_meet(triangle(0, 0), triangle(0.2, 0.2)), .mo_meet(triangle(0.2, 0.2), triangle(0, 0)))
  expect_identical(.mo_meet(triangle(0, 0)[3:1, ], triangle(3, 0)[c(2, 3, 1), ]), FALSE)
})

# The heads drawn by a map, one triangle each, and the pairs of them that meet.
heads_of <- function(figure) {
  corners <- ggplot2::ggplot_build(figure)$data[[4L]]
  lapply(split(corners, corners$group), function(head) cbind(head$x, head$y))
}
meeting <- function(heads) {
  if (length(heads) < 2L) return(0L)
  pairs <- utils::combn(length(heads), 2L)
  sum(vapply(seq_len(ncol(pairs)), function(k) .mo_meet(heads[[pairs[1L, k]]], heads[[pairs[2L, k]]]), logical(1)))
}

test_that("no two arrowheads of the map meet", {
  skip_on_cran()
  skip_if_not_installed("maps")
  # The bundled data: the heads of two arrows lay on each other.
  bundled <- heads_of(plot(quietly(author_mobility(computational_thinking)), type = "map"))
  expect_identical(length(bundled), 15L)
  expect_true(all(lengths(bundled) == 6L))
  expect_identical(meeting(bundled), 0L)
  # Many flows that end in one country, from every side of it.
  from <- c("Finland", "Sweden", "Norway", "Germany", "France", "Spain", "Italy", "Poland", "Greece", "Portugal", "Ireland",
            "Denmark", "Hungary", "Romania", "Belgium", "Netherlands", "Czech Republic", "Ukraine", "Turkey", "Egypt", "Morocco",
            "Iceland", "Russia", "Canada", "Brazil", "India", "China", "Japan", "Australia", "Kenya")
  crowd <- do.call(rbind, lapply(seq_along(from), function(i) {
    data.frame(authors = sprintf("Mover %02d", i), country = c(from[i], from[i], "Austria"), year = 2001:2003, stringsAsFactors = FALSE)
  }))
  moved <- quietly(author_mobility(crowd, n = "all"))
  crowded <- heads_of(plot(moved, type = "map"))
  expect_identical(length(crowded), 30L)
  expect_identical(meeting(crowded), 0L)
  # The same flows give the same heads, in whatever order the papers are.
  set.seed(5)
  again <- heads_of(plot(quietly(author_mobility(crowd[sample(nrow(crowd)), ], n = "all")), type = "map"))
  expect_equal(unname(again), unname(crowded))
  # Two flows whose ends are on the same spot are parted too, and the procedure ends when nothing can move.
  same <- data.frame(x = c(0, 0, 10, 10), y = c(0, 10, 0, 10), xend = 5, yend = 5, authors = 1, head = 2.4)
  apart <- .mo_apart(same)
  placed <- lapply(seq_len(4L), function(i) .mo_head(c(same$x[i], same$y[i]), c(apart$x[i], apart$y[i]), apart$head[i])$corners)
  expect_identical(meeting(placed), 0L)
  expect_true(all(apart$head > 0 & apart$head <= 2.4))
  stuck <- .mo_apart(transform(same, x = 0, y = 0), moves = 0L)
  fixed <- lapply(seq_len(4L), function(i) .mo_head(c(0, 0), c(stuck$x[i], stuck$y[i]), stuck$head[i])$corners)
  expect_true(all(stuck$head < 2.4))
  expect_true(all(is.finite(unlist(fixed))))
})
