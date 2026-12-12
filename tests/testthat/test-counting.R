# Counting of entries, papers and spellings.
rc_table <- function(x) as.data.frame(suppressMessages(x))
rc_value <- function(table, name, column = "papers") table[[column]][match(name, table$name)]

# ---- 6: the descriptives of countries follow the counting asked for ----------------------------

test_that("country_descriptives() ranks and counts by the counting asked for, not by the corresponding author", {
  one <- data.frame(AU = "A B;C D", AU_CO = "Finland;Norway", AU1_CO = "Finland", PY = 2020, TC = 3)
  shared <- rc_table(country_descriptives(one, counting = "fractional"))
  expect_setequal(shared$name, c("Finland", "Norway"))
  expect_equal(rc_value(shared, c("Finland", "Norway")), c(0.5, 0.5))
  expect_equal(rc_value(shared, c("Finland", "Norway"), "percent_papers"), c(50, 50))
  expect_equal(rc_value(shared, c("Finland", "Norway"), "rank"), c(1, 1))
  # What cannot be shared is counted whole, over the papers with an author in the country.
  expect_equal(rc_value(shared, c("Finland", "Norway"), "papers_whole"), c(1, 1))
  expect_equal(rc_value(shared, "Norway", "citations"), 3)
  expect_equal(rc_value(shared, "Norway", "first_year"), 2020)
  # The default is as it was: the corresponding author's country alone.
  whole <- rc_table(country_descriptives(one))
  expect_identical(whole$name, "Finland")
  expect_false("papers_whole" %in% names(whole))
})

test_that("the ranking under a counting is that of the shares, whatever the order of the papers", {
  papers <- data.frame(
    AU = c("A;B;C", "D", "E;F", "G;H;I;J"),
    AU_CO = c("Spain;Chile;Chile", "Spain", "Chile;Peru", "Peru;Peru;Peru;Spain"),
    AU1_CO = c("Spain", "Spain", "Chile", "Spain"), PY = 2019:2022, TC = c(4, 0, 2, 1))
  shared <- rc_table(country_descriptives(papers, counting = "fractional"))
  # Spain 1/3 + 1 + 1/4, Peru 1/2 + 3/4, Chile 2/3 + 1/2: the corresponding author would put Chile above Peru.
  expect_equal(rc_value(shared, c("Spain", "Peru", "Chile")), c(1 / 3 + 1 + 1 / 4, 1 / 2 + 3 / 4, 2 / 3 + 1 / 2))
  expect_equal(rc_value(shared, c("Spain", "Peru", "Chile"), "rank"), c(1, 2, 3))
  expect_equal(rc_value(shared, c("Spain", "Peru", "Chile"), "papers_whole"), c(3, 2, 2))
  expect_equal(sum(shared$papers), 4)
  expect_false(is.unsorted(rev(shared$papers)))
  expect_equal(shared$cumulative_percent[nrow(shared)], 100)
  turned <- rc_table(country_descriptives(papers[c(3, 1, 4, 2), ], counting = "fractional"))
  expect_equal(turned[order(turned$name), ], shared[order(shared$name), ], ignore_attr = TRUE)
  # `n` is the entries asked for, by the counting asked for.
  first <- rc_table(country_descriptives(papers, counting = "fractional", n = 1))
  expect_identical(first$name, "Spain")
  each <- rc_table(country_descriptives(papers, counting = "harmonic", every = 2))
  expect_true(all(c("period", "papers_whole") %in% names(each)))
  # The periods of two years hold 1, 2 and 1 papers: each paper is shared whole within its period.
  expect_equal(sort(as.numeric(tapply(each$papers, each$period, sum))), c(1, 1, 2))
})

test_that("a counting is refused where there is no share to give", {
  papers <- data.frame(AU = c("A;B", "C"), AU_UN = c("X;Y", "X"), SO = c("J", "K"), AU_CO = c("Spain;Chile", "Spain"),
                       AU1_CO = c("Spain", "Spain"))
  expect_error(author_descriptives(papers, counting = "fractional"), class = "scientometrics_bad_input")
  expect_error(institution_descriptives(papers, counting = "harmonic"), class = "scientometrics_bad_input")
  expect_error(source_descriptives(papers, counting = "fractional"), class = "scientometrics_bad_input")
  expect_error(country_descriptives(papers, counting = "fractional", column = "AU_CO"), class = "scientometrics_bad_input")
  expect_identical(rc_table(author_descriptives(papers, counting = "corresponding")), rc_table(author_descriptives(papers)))
})

# ---- 7: an author in two countries; a country left out ------------------------------------------

test_that("an author in two countries divides one share between them", {
  papers <- data.frame(AU_CO = c("Finland | Sweden; Norway", "Denmark; Norway"), AU1_CO = c("Finland", "Denmark"))
  shared <- rc_table(.frequencies(papers, "countries", counting = "fractional"))
  expect_setequal(shared$name, c("Norway", "Denmark", "Finland", "Sweden"))
  expect_equal(rc_value(shared, c("Norway", "Denmark", "Finland", "Sweden")), c(1, 0.5, 0.25, 0.25))
  expect_false(any(grepl("|", shared$name, fixed = TRUE)))
  expect_equal(sum(shared$papers), 2)
  # One country written twice for an author is one country: Finland 1/2, not 2/3.
  twice <- rc_table(.frequencies(data.frame(AU_CO = "Finland | finland ; Norway", AU1_CO = "Finland"), "countries",
                                 counting = "fractional"))
  expect_equal(twice$papers, c(0.5, 0.5))
  # By position: the first author's 2/3 is divided, the second author's 1/3 is whole.
  placed <- rc_table(.frequencies(papers[1, ], "countries", counting = "harmonic"))
  expect_equal(rc_value(placed, c("Finland", "Sweden", "Norway")), c(1 / 3, 1 / 3, 1 / 3))
})

test_that("a country left out does not hand its share to the others", {
  paper <- data.frame(AU_CO = "Finland;Norway", AU1_CO = "Finland")
  left <- rc_table(.frequencies(paper, "countries", counting = "fractional", remove = "Finland"))
  expect_identical(left$name, "Norway")
  expect_equal(left$papers, 0.5)
  expect_equal(left$percent_papers, 50)
  papers <- data.frame(AU_CO = c("Spain;Chile;Chile", "Spain", "Chile;Peru"), AU1_CO = c("Spain", "Spain", "Chile"))
  all_of <- rc_table(.frequencies(papers, "countries", counting = "arithmetic"))
  without <- rc_table(.frequencies(papers, "countries", counting = "arithmetic", remove = "chile"))
  expect_equal(rc_value(without, c("Spain", "Peru")), rc_value(all_of, c("Spain", "Peru")))
})

test_that("\"A | B\" is two countries under whole counting too", {
  papers <- data.frame(AU_CO = c("Finland | Sweden; Norway", "Denmark; Norway"), AU1_CO = c("Finland | Sweden", "Denmark"))
  corresponding <- rc_table(.frequencies(papers, "countries"))
  expect_setequal(corresponding$name, c("Denmark", "Finland", "Sweden"))
  every_author <- rc_table(.frequencies(papers, "countries", column = "AU_CO"))
  expect_equal(rc_value(every_author, c("Norway", "Denmark", "Finland", "Sweden")), c(2, 1, 1, 1))
})

test_that("on the bundled papers the shares add up to the papers with a country, and no label holds a bar", {
  shared <- rc_table(countries(computational_thinking, analysis = "descriptives", counting = "fractional", n = Inf))
  whole <- rc_table(countries(computational_thinking, analysis = "descriptives", n = Inf))
  with_country <- sum(grepl("[[:alpha:]]", computational_thinking$country))
  expect_equal(sum(shared$papers), with_country)
  expect_false(any(grepl("|", shared$name, fixed = TRUE)))
  expect_false(any(grepl("|", whole$name, fixed = TRUE)))
  expect_true(all(shared$papers <= shared$papers_whole + 1e-8))
  expect_false(is.unsorted(rev(shared$papers)))
})

# ---- 11: the intervals of the concentration ------------------------------------------------------

test_that("ten papers in ten sources: the interval does not take repeated draws for concentration", {
  spread <- data.frame(SO = sprintf("S%02d", 1:10))
  measured <- rc_table(.concentration(spread, "sources", boot = 400, seed = 1))
  of <- \(measure, column) measured[[column]][measured$measure == measure]
  # The population cannot be more concentrated than its ten papers show, and may be far less.
  expect_lte(of("hhi", "conf_low"), 0.1)
  expect_lte(of("hhi", "conf_high"), 0.1 + 1e-8)
  expect_lte(of("effective_entries", "conf_low"), 10 + 1e-8)
  expect_gte(of("effective_entries", "conf_high"), 10)
  expect_true(is.na(of("entries_for_half", "conf_low")) && is.na(of("entries_for_half", "conf_high")))
  expect_match(of("entries_for_half", "note"), "no interval")
  expect_true(all(is.na(measured$conf_low[!measured$measure %in% c("hhi", "effective_entries")])))
})

test_that("the interval surrounds the estimate from pairs of different papers, computed by hand", {
  # Counts 3, 2, 1 in 6 papers: the HHI is 14/36; two different papers share a source with chance
  # (3*2 + 2*1 + 0) / (6*5) = 8/30.
  papers <- data.frame(SO = c("A", "A", "A", "B", "B", "C"))
  measured <- rc_table(.concentration(papers, "sources", boot = 200, seed = 4))
  hhi <- measured[measured$measure == "hhi", ]
  expect_equal(hhi$value, 14 / 36)
  expect_match(hhi$note, formatC(8 / 30, format = "fg", digits = 3), fixed = TRUE)
  expect_lte(hhi$conf_low, 8 / 30)
  expect_gte(hhi$conf_high, 8 / 30)
  effective <- measured[measured$measure == "effective_entries", ]
  expect_equal(effective$conf_low, 1 / hhi$conf_high)
  # The same papers, the same seed: the same interval; a paper recorded twice (one label) is one paper.
  expect_identical(rc_table(.concentration(papers, "sources", boot = 200, seed = 4)), measured)
  # Without `boot` there is no interval and no note.
  expect_named(rc_table(.concentration(papers, "sources")), c("measure", "value"))
})

test_that("fewer than two papers with an entry give no interval, and say why", {
  alone <- withCallingHandlers(rc_table(.concentration(data.frame(DE = c("A", NA)), "keywords", boot = 20, seed = 5)),
                               scientometrics_boot_undefined = \(w) invokeRestart("muffleWarning"))
  hhi <- alone[alone$measure == "hhi", ]
  expect_true(is.na(hhi$conf_low) && is.na(hhi$conf_high))
  expect_match(hhi$note, "fewer than two papers")
})

test_that("the 95% interval of the HHI holds the value of the population it is drawn from", {
  skip_on_cran()
  # Ten sources with equal shares: HHI 0.1. The percentile interval of the HHI itself never held it.
  seeds <- seq_len(60L)
  held <- vapply(seeds, \(seed) {
    set.seed(seed)
    papers <- data.frame(SO = sample(sprintf("S%02d", 1:10), 50L, replace = TRUE))
    measured <- rc_table(.concentration(papers, "sources", boot = 100, seed = seed))
    hhi <- measured[measured$measure == "hhi", ]
    hhi$conf_low <= 0.1 && hhi$conf_high >= 0.1
  }, logical(1))
  expect_gte(mean(held), 0.9)
})

# ---- 20: the tail of a distribution is said on the figure -----------------------------------------

test_that("the figure of a distribution says how many observations lie beyond it, and up to what value", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  papers <- data.frame(TC = c(rep(0, 99), 100), AU = "A")
  spread <- suppressMessages(citation_distribution(papers))
  # The table is whole.
  expect_setequal(rc_table(spread)$value, c(0, 100))
  drawn <- plot(spread)
  expect_identical(unique(drawn$data$value), 0)
  expect_match(drawn$labels$caption, "Not drawn: 1 of 100 papers", fixed = TRUE)
  expect_match(drawn$labels$caption, "100 citations", fixed = TRUE)
  # The look of the package takes the title and the subtitle of a figure, and leaves its caption.
  expect_identical(.bb_uniform(drawn)$labels$caption, drawn$labels$caption)
  # Nothing beyond the figure: nothing to say.
  level <- plot(suppressMessages(citation_distribution(data.frame(TC = c(3, 3, 3), AU = "A"))))
  expect_null(level$labels$caption)
  bundled <- plot(suppressMessages(citation_distribution(computational_thinking)))
  beyond <- sum(computational_thinking$cited_by_count > max(bundled$data$value), na.rm = TRUE)
  expect_match(bundled$labels$caption, sprintf("Not drawn: %d of ", beyond), fixed = TRUE)
  expect_match(bundled$labels$caption, format(max(computational_thinking$cited_by_count, na.rm = TRUE), big.mark = ","),
               fixed = TRUE)
})

# ---- 26: what is written with capitals keeps them --------------------------------------------------

test_that("a name written with capitals keeps its casing in a figure", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  expect_identical(.bb_title_case(c("ICER", "SRI International")), c("ICER", "SRI International"))
  kept <- c("arXiv", "IEEE", "McGraw Hill", "Universidad del Norte", "KU Leuven", "The Graduate Center, CUNY",
            "ACM Conference on International Computing Education Research (ICER)", "LEGO Mindstorms", "iPad apps")
  expect_identical(.bb_title_case(kept), kept)
  # Text in small letters is re-cased, and a word in capitals within it stays.
  expect_identical(.bb_title_case(c("computational thinking", "STEM education", "K-12 computing education",
                                    "learning with the web")),
                   c("Computational Thinking", "STEM Education", "K-12 Computing Education", "Learning with the Web"))
  expect_identical(.bb_title_case(c(NA, "", "2020")), c(NA, "", "2020"))
})

test_that("text that shouts is re-cased: several words longer than an acronym, in a name or in the column", {
  # Among names in mixed case each name is read alone.
  expect_identical(.bb_title_case(c("Already Mixed", "JOURNAL OF THE LEARNING SCIENCES", "MACHINE LEARNING", "ICER", "BUS",
                                    "ACM SIGCSE", "MOOCS")),
                   c("Already Mixed", "Journal of the Learning Sciences", "Machine Learning", "ICER", "BUS", "ACM SIGCSE",
                     "MOOCs"))
  # A column in capitals (bibliometrix data) is re-cased whole, its acronyms kept.
  expect_identical(.bb_title_case(c("MACHINE LEARNING", "BIG DATA", "FINLAND", "ICER", "SRI INTERNATIONAL", "NLP", "IEEE ACCESS")),
                   c("Machine Learning", "Big Data", "Finland", "ICER", "SRI International", "NLP", "IEEE Access"))
  # The casing of a name does not depend on its place in the column.
  column <- c("MACHINE LEARNING", "Already Mixed", "computational thinking", "ICER")
  expect_identical(.bb_title_case(rev(column)), rev(.bb_title_case(column)))
})

test_that("the labels of the bundled papers that are written with capitals stay as written", {
  split_cells <- \(cells) unique(trimws(unlist(strsplit(cells[!is.na(cells)], ";", fixed = TRUE))))
  sources <- unique(computational_thinking$journal[!is.na(computational_thinking$journal)])
  expect_identical(.bb_title_case(sources), sources)
  institutions <- split_cells(computational_thinking$institutions)
  expect_identical(.bb_title_case(institutions), institutions)
  expect_true(all(c("SRI International", "UNESCO", "SUNY Old Westbury") %in% .bb_title_case(institutions)))
})

# ---- 27: a year or a seed has no separator of thousands ----------------------------------------------

test_that("a year or a seed is never written with a separator of thousands", {
  expect_identical(.bb_never_separated(c("year", "seed", "start_year", "First year", "Median year", "publication_year",
                                         "cohort")), rep(TRUE, 7L))
  expect_identical(.bb_never_separated(c("papers", "papers_per_year", "Papers in the peak year", "active_years",
                                         "Years with papers", NA)), rep(FALSE, 6L))
  shown <- .bb_shown(data.frame(measure = c("start_year", "seed", "papers", "Median year", "Papers in the peak year"),
                                value = c(2026, 2026, 2026, 2005.5, 2026)))
  written <- stats::setNames(shown$value, shown$measure)
  expect_identical(written[["start_year"]], "2026")
  expect_identical(written[["seed"]], "2026")
  expect_identical(written[["Median year"]], "2005.5")
  expect_identical(written[["papers"]], "2,026")
  expect_identical(written[["Papers in the peak year"]], "2,026")
  # A column that is a year, in a table without measures.
  by_column <- .bb_shown(data.frame(first_year = 2019, papers = 12345))
  expect_identical(c(by_column$first_year, by_column$papers), c("2019", "12,345"))
})

test_that("a network of countries has no node of two countries", {
  skip_if_not_installed("bibnets")
  skip_if_not_installed("cograph")
  papers <- data.frame(AU = c("A;B", "C;D", "E;F"), AU_CO = c("Finland | Sweden; Norway", "Finland; Norway", "Sweden; Norway"),
                       SR = c("p", "q", "r"), PY = 2020, stringsAsFactors = FALSE)
  expect_false(any(grepl("|", .bb_country_cells(papers, "AU_CO", ";")$AU_CO, fixed = TRUE)))
  expect_identical(.bb_country_cells(papers, "AU", ";")$AU, papers$AU)
})

test_that("a year is written without a separator in a table of parameters and in a column of first and last years", {
  fit <- data.frame(parameter = c("K", "peak_year"), estimate = c(1025.77, 2022.37))
  expect_identical(.bb_shown(fit)$estimate, c("1,025.77", "2022.37"))
  expect_identical(.kn_written(fit)$estimate, c("1,025.77", "2022.37"))
  periods <- data.frame(period = c("a", "b"), first = c(2007, 2016), last = c(2015, 2020), papers = c(2007, 1500),
                        first_used = c(2013, 2021.5))
  expect_identical(.kn_written(periods)$first, c("2007", "2016"))
  expect_identical(.kn_written(periods)$first_used, c("2013", "2021.5"))
  expect_identical(.kn_written(periods)$papers, c("2,007", "1,500"))
  # A column named "first" that does not hold years is a number like any other.
  values <- data.frame(measure = c("papers", "authors"), first = c(12, 3456))
  expect_identical(.bb_shown(values)$first, c("12", "3,456"))
})

test_that("a note is written whole in a document, and the figure of shared counts says they are shared", {
  long <- paste(rep("a note of many words", 8), collapse = " ")
  table <- data.frame(measure = "hhi", value = 0.2, note = long, title = long)
  expect_identical(.kn_written(table)$note, long)
  expect_lt(nchar(.kn_written(table)$title), nchar(long))
  papers <- data.frame(AU = c("A;B", "C"), AU_CO = c("Finland;Norway", "Finland"), AU1_CO = c("Finland", "Finland"),
                       SR = c("p", "q"), PY = 2020, TC = 1, stringsAsFactors = FALSE)
  shared <- suppressMessages(country_descriptives(papers, counting = "fractional"))
  expect_match(plot(shared)$labels$y %||% plot(shared)$labels$x, "shared", fixed = TRUE)
})

test_that("the trends of entries say when the correction for serial dependence was not computed", {
  x <- suppressMessages(keywords(computational_thinking, analysis = "trends", n = 5))
  expect_true(any(grepl("was not computed", utils::capture.output(print(x)), fixed = TRUE)))
  skip_if_not_installed("knitr")
  expect_match(paste(knitr::knit_print(x), collapse = " "), "was not computed", fixed = TRUE)
  whole <- suppressMessages(keywords(computational_thinking, analysis = "trends", n = 5, span = c(2010, 2025)))
  expect_false(any(grepl("was not computed", utils::capture.output(print(whole)), fixed = TRUE)))
})
