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
  drawn <- figure_map(moved)
  expect_s3_class(drawn, "ggplot")
  built <- ggplot2::ggplot_build(drawn)
  # One arrow per flow between two countries of the map: Finland to Sweden, Norway to Spain, Peru to Kenya.
  expect_identical(nrow(built$data[[2L]]), 3L)
  expect_s3_class(plot(moved, type = "map"), "ggplot")
  expect_error(plot(moved, type = "globe"), class = "scientometrics_bad_input")
})
