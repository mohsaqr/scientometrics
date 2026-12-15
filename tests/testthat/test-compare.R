# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Twelve papers. First authors: ANN (woman) 1-5, BOB (man) 6-10, LEE (unassigned) 11-12.
# Countries: 1-4 Finland; 5-7 Brazil; 8-9 Finland and Brazil; 10 USA; 11 none; 12 a name that is no country.
papers <- data.frame(
  AU = c(rep("ANN A; BOB B", 5), rep("BOB B; ANN A", 5), "LEE L", "LEE L"),
  gender = c(rep("female; male", 5), rep("male; female", 5), "unassigned", "unassigned"),
  PY = rep(2018:2021, 3), TC = 1:12, SO = rep(c("J A", "J B", "J C"), 4),
  DE = rep(c("AI; MOOC", "MOOC", "AI", "LMS"), 3),
  AU_CO = c(rep("Finland; Finland", 4), rep("Brazil; Brazil", 3), rep("Finland; Brazil", 2), "USA; United States", NA, "Atlantis"),
  stringsAsFactors = FALSE)
quiet <- suppressMessages
bare <- \(x) { class(x) <- "data.frame"; x }

test_that("each group is the analysis of its papers alone, with every argument", {
  compared <- quiet(keywords(papers, analysis = "descriptives", n = 2, compare = "journal", groups = c("J A", "J B")))
  expect_s3_class(compared, "scientometrics_comparison")
  expect_identical(names(compared), c("J A", "J B"))
  alone <- quiet(keyword_descriptives(papers[papers$SO == "J A", ], n = 2))
  stacked <- as.data.frame(compared)
  expect_identical(class(stacked), "data.frame")
  expect_identical(names(stacked), c("group", names(as.data.frame(alone))))
  expect_equal(stacked[stacked$group == "J A", -1L], bare(as.data.frame(alone)), ignore_attr = TRUE)
  expect_identical(bare(get_results(compared)), stacked, ignore_attr = TRUE)
  # The order of the papers changes nothing.
  turned <- quiet(keywords(papers[12:1, ], analysis = "descriptives", n = 2, compare = "journal", groups = c("J A", "J B")))
  expect_equal(as.data.frame(turned), stacked)
})

test_that("a call without `compare` is what it was, and `groups` alone is refused", {
  expect_identical(names(formals(keywords))[1:6], c("data", "analysis", "plot", "span", "drop", "..."))
  expect_s3_class(quiet(keywords(papers)), "scientometrics_bundle")
  expect_error(keywords(papers, groups = "J A"), class = "scientometrics_bad_input")
})

test_that("gender is that of the first or the last author, and the unassigned are in no group", {
  first <- quiet(citations(papers, analysis = "distribution", compare = "gender"))
  expect_identical(summary(first)$group, c("First author female", "First author male"))
  expect_equal(summary(first)$papers, c(5, 5))
  expect_equal(summary(first)$percent_papers, c(500, 500) / 12)
  # Papers 1-5 have 1 to 5 citations: mean 3; papers 6-10 have 6 to 10: mean 8.
  means <- get_results(first, table = "summary")
  expect_equal(means$value[means$measure == "mean"], c(3, 8))
  last <- quiet(citations(papers, analysis = "distribution", compare = "gender_last"))
  means <- get_results(last, table = "summary")
  expect_equal(means$value[means$measure == "mean"], c(8, 3))
  all_three <- quiet(citations(papers, analysis = "distribution", compare = "gender", groups = c("female", "male", "unassigned")))
  expect_equal(summary(all_three)$papers, c(5, 5, 2))
  expect_error(quiet(citations(papers[names(papers) != "gender"], compare = "gender")), class = "scientometrics_bad_input")
})

test_that("South, North and both are three groups that share no paper; an unknown name is in none", {
  expect_message(found <- keywords(papers, analysis = "descriptives", compare = "north_south"), "ATLANTIS")
  expect_identical(summary(found)$group, c("Global South", "Global North", "South and North"))
  expect_equal(summary(found)$papers, c(3, 5, 2))
})

test_that("the classes of UNCTAD hold for the countries of the bundled data and the borderline ones", {
  class_of <- \(countries) {
    one_each <- data.frame(AU = "A", AU_CO = countries, stringsAsFactors = FALSE)
    .cp_north_south(one_each, ";")$label
  }
  north <- c("Finland", "United States", "England", "Russian Federation", "Ukraine", "Cyprus", "Kosovo", "Israel", "Japan",
             "South Korea", "Korea", "Czechia", "Macedonia", "The Netherlands", "Australia", "Bermuda")
  south <- c("China", "Peoples R China", "Turkey", "Türkiye", "Singapore", "Taiwan", "Georgia", "Kazakhstan",
             "Puerto Rico", "Mexico", "North Korea", "South Africa", "Viet Nam")
  expect_identical(class_of(north), rep("Global North", length(north)))
  expect_identical(class_of(south), rep("Global South", length(south)))
  # Every name of the list is one a country of the data can have.
  expect_identical(.cp_north, unique(.cp_key(.cp_north, "country")))
  held <- .bb_paper_countries(.bb_check(computational_thinking))$name
  expect_no_message(.cp_north_south(computational_thinking, ";"))
  expect_true(length(held) > 700L)
})

test_that("groups: values, lists of values, overlap, and one country written two ways", {
  expect_message(two <- countries(papers, analysis = "descriptives", column = "AU_CO", compare = "country",
                                  groups = c("finland", "brazil")), "2 in more than one group; 3 in none")
  expect_identical(summary(two)$group, c("Finland", "Brazil"))
  expect_equal(summary(two)$papers, c(6, 5))
  listed <- quiet(keywords(papers, analysis = "descriptives", compare = "country",
                           groups = list(Europe = c("Finland", "Sweden"), America = c("United States", "Brazil"))))
  expect_equal(summary(listed)$papers, c(6, 6))
  periods <- quiet(keywords(papers, analysis = "descriptives", compare = "year", groups = list(early = 2018:2019, late = 2020:2021)))
  expect_equal(summary(periods)$papers, c(6, 6))
  # The papers counted are those of the years asked for.
  expect_equal(summary(quiet(keywords(papers, "descriptives", span = c(2018, 2019), compare = "journal")))$papers, c(2, 2, 2))
})

test_that("what cannot be compared is refused by name", {
  refused <- \(...) expect_error(quiet(keywords(papers, "descriptives", ...)), class = "scientometrics_bad_input")
  refused(compare = "nothing")
  refused(compare = c("journal", "year"))
  refused(compare = "journal", groups = "J A")
  refused(compare = "journal", groups = c("J A", "J Z"))
  refused(compare = "journal", groups = c("J A", "j a"))
  refused(compare = "journal", groups = list("J A", "J B"))
  refused(compare = "journal", groups = list(one = "J A", two = "J Z"))
  expect_error(quiet(citations(papers, "normalised", compare = "journal")), "whole corpus", class = "scientometrics_bad_input")
  several <- quiet(citations(papers, c("distribution", "normalised"), compare = "journal"))
  expect_identical(attr(several, "skipped")$left_out, "normalised")
  expect_output(print(several), "Left out")
})

test_that("a comparison prints, draws and lists each group", {
  compared <- quiet(keywords(papers, compare = "gender"))
  expect_output(print(compared), "First author female \\(5 papers\\)")
  expect_identical(names(get_results(compared, type = "all")), c("descriptives", "trends", "trends_tests"))
  expect_identical(names(get_results(compared, type = "main")), c("descriptives", "trends"))
  expect_identical(get_results(compared, type = "detailed")$trends_tests, get_results(compared, "trends", table = "tests"))
  expect_true("group" %in% names(get_results(compared, analysis = "trends", table = "tests")))
  expect_error(as.data.frame(compared), class = "scientometrics_bad_input")
  one <- quiet(keywords(papers, "descriptives", compare = "gender"))
  figures <- plot(one)
  expect_s3_class(figures, "scientometrics_figures")
  expect_identical(names(figures), names(one))
  expect_identical(figures[[1L]]$labels$title, "First author female (5 papers)")
  expect_identical(names(plot_bar(one)), names(one))
  expect_error(plot(one, type = "nothing"), class = "scientometrics_bad_input")
  skip_if_not_installed("knitr")
  expect_match(as.character(knitr::knit_print(one)), "First author male (5 papers)", fixed = TRUE)
})

test_that("every analysis runs group by group on real papers and equals the papers of the group alone", {
  skip_on_cran()
  skip_if_not_installed("bibnets")
  kinds <- computational_thinking$type == "article"
  invisible(lapply(names(.subjects), \(subject) {
    entry <- .subjects[[subject]]
    words <- c(entry$core, entry$more)
    words <- words[!(paste0(entry$prefix, "_", words) %in% .cp_whole) & !(words %in% names(entry$needs))]
    lapply(words, \(word) {
      call <- \(data, ...) suppressWarnings(quiet(do.call(subject, list(data, word, ...))))
      # The same session seed before both: the first group draws the seed the group alone draws.
      set.seed(1)
      compared <- call(computational_thinking, compare = "type", groups = c("article", "conference-paper"))
      expect_identical(names(compared), c("article", "conference-paper"), info = paste(subject, word))
      set.seed(1)
      alone <- call(computational_thinking[kinds, ])
      expect_equal(unclass(compared)[["article"]], alone, info = paste(subject, word))
      expect_true("group" %in% names(as.data.frame(compared)) || "compared" %in% names(as.data.frame(compared)), info = paste(subject, word))
      expect_s3_class(suppressWarnings(plot(compared)), "scientometrics_figures")
    })
  }))
})
