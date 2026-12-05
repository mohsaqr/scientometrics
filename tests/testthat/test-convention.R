# Four papers a year: AI on 10 papers, MOOC on 10, LMS on 4. Two journals, four authors.
yearly <- data.frame(
  PY = rep(2018:2022, each = 4),
  AU = rep(c("KIM J; LEE A", "LEE A", "CHO M; KIM J", "PARK S"), 5),
  SO = rep(c("J A", "J B"), 10),
  TC = rep(c(4, 0, 9, 1), 5),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS", "AI; MOOC", "AI", "MOOC", "LMS",
         "AI", "AI; MOOC", "AI", "LMS", "AI", "AI", "AI", "AI; LMS"),
  ID = "INDEXED", stringsAsFactors = FALSE)
quiet <- suppressMessages
table_of <- \(x) as.data.frame(x)

test_that("a function of a subject is the shared analysis on that field, and takes no `what`", {
  expect_identical(table_of(keyword_trends(yearly, n = 3)), table_of(.trends(yearly, what = "keywords", n = 3)))
  expect_identical(table_of(author_trends(yearly, n = 2)), table_of(.trends(yearly, what = "authors", n = 2)))
  expect_identical(table_of(source_thresholds(yearly)), table_of(.thresholds(yearly, what = "sources")))
  expect_identical(table_of(keyword_timing(yearly)), table_of(.trend_topics(yearly, what = "keywords")))
  expect_identical(table_of(author_hindex(yearly, current_year = 2026)),
                   table_of(.hindex(yearly, what = "authors", current_year = 2026)))
  expect_identical(table_of(field_production(yearly)), table_of(.trends(yearly)))
  expect_identical(table_of(citation_distribution(yearly)), table_of(.distribution(yearly, what = "citations")))
  expect_identical(table_of(quiet(field_descriptives(yearly, current_year = 2026))),
                   table_of(quiet(.describe(yearly, current_year = 2026))))
  # Keywords Plus by `plus`, never by a field name.
  expect_identical(table_of(keyword_trends(yearly, n = 1, plus = TRUE)),
                   table_of(.trends(yearly, what = "keywords_plus", n = 1)))
  expect_false("what" %in% names(formals(keyword_trends)))
  expect_error(keyword_trends(yearly, plus = "yes"), class = "scientometrics_bad_input")
  expect_error(keyword_trends(yearly, what = "authors"), class = "error")
})

test_that("descriptives hold the description of each entry and its frequencies", {
  entries <- table_of(keyword_descriptives(yearly, current_year = 2026))
  described <- table_of(.describe(yearly, what = "keywords", current_year = 2026))
  counted <- table_of(.frequencies(yearly, what = "keywords"))
  expect_identical(entries[names(described)], described)
  # The shares of frequencies() beside them, entry by entry: AI and MOOC on 10 papers of 20, LMS on 4.
  expect_true(all(c("percent_total", "cumulative_percent") %in% names(entries)))
  expect_equal(entries$percent_total, counted$percent_total[match(entries$name, counted$name)])
  expect_equal(entries$papers[match(c("AI", "MOOC", "LMS"), entries$name)], c(10, 10, 4))
  # The order of the papers does not matter.
  expect_identical(table_of(keyword_descriptives(yearly[20:1, ], current_year = 2026)), entries)
})

test_that("a subject runs its analyses: the core, all, or those named", {
  core <- quiet(keywords(yearly))
  expect_s3_class(core, "scientometrics_bundle")
  expect_identical(names(core), c("descriptives", "trends"))
  everything <- quiet(keywords(yearly, analysis = "all"))
  expect_true(all(c("descriptives", "trends", "distribution", "thresholds", "timing") %in% names(everything)))
  # One analysis named is the call of its function, arguments and all.
  expect_identical(table_of(keywords(yearly, analysis = "trends", n = 2)), table_of(keyword_trends(yearly, n = 2)))
  expect_identical(names(quiet(authors(yearly, analysis = c("trends", "hindex")))), c("trends", "hindex"))
  # Every analysis of every subject is a function of the package.
  named <- unlist(lapply(.subjects, \(entry) paste0(entry$prefix, "_", c(entry$core, entry$more))))
  expect_true(all(vapply(named, exists, logical(1), mode = "function")))
  # The tables: the main table of each analysis, of one, or another table of one.
  expect_identical(names(get_results(core)), names(core))
  # The table of the subject carries the `n` it was asked with, for the rows a document shows; the values are the same.
  expect_equal(as.data.frame(get_results(core, analysis = "trends")), table_of(keyword_trends(yearly)), ignore_attr = "asked")
  expect_true("slope" %in% names(get_results(core, analysis = "trends", table = "tests")))
  expect_output(print(core), "keywords\\(\\): 2 analyses")
  # An analysis the data cannot support is left out and named, not silently dropped.
  partly <- suppressWarnings(quiet(citations(yearly, analysis = "all")))
  expect_true("distribution" %in% names(partly))
  expect_true(nrow(attr(partly, "skipped")) > 0L)
  expect_output(print(partly), "Left out")
  # One that needs an argument of its own is named with it; when nothing can be run, the subject refuses.
  expect_true("evolution" %in% attr(suppressWarnings(quiet(themes(yearly, analysis = c("map", "evolution")))), "skipped")$analysis)
  expect_error(suppressWarnings(quiet(references(yearly, analysis = "all"))), class = "scientometrics_bad_input")
  expect_error(keywords(yearly, analysis = "survival"), class = "scientometrics_bad_input")
  # An argument the analyses share goes to each of them (0.2.5 refused every argument but `n`); one that
  # none of them has is refused, and named.
  expect_setequal(get_results(quiet(keywords(yearly, span = c(2018, 2020))), analysis = "trends")$year, 2018:2020)
  expect_error(quiet(keywords(yearly, nonsense = 1)), "`nonsense`", class = "scientometrics_bad_input")
  expect_error(keywords(yearly, analysis = 1), class = "scientometrics_bad_input")
  expect_error(get_results(core, analysis = "none"), class = "scientometrics_bad_input")
})

test_that("`plot` draws and gives the same result back", {
  path <- tempfile(fileext = ".pdf")
  grDevices::pdf(path)
  on.exit({ grDevices::dev.off(); unlink(path) }, add = TRUE)
  plain <- keyword_trends(yearly, n = 3)
  expect_identical(keyword_trends(yearly, n = 3, plot = TRUE), plain)
  expect_identical(keyword_trends(yearly, n = 3, plot = "bands"), plain)
  expect_identical(keywords(yearly, analysis = "trends", n = 3, plot = TRUE), plain)
  expect_error(keyword_trends(yearly, plot = "rose"), class = "scientometrics_bad_input")
  expect_error(keyword_trends(yearly, plot = 2), class = "scientometrics_bad_input")
  # Every analysis has the argument, last, and off by default.
  expect_true(all(vapply(.analyses, \(name) isFALSE(formals(get(name))$plot), logical(1))))
  # The figures of a result: named when it is printed, each a function, a wrong one refused.
  expect_output(print(plain), "Figures: plot\\(x\\), figure_lines\\(x\\), figure_bands\\(x\\)")
  expect_s3_class(figure_lines(plain), "ggplot")
  expect_s3_class(figure_panels(plain), "ggplot")
  expect_s3_class(figure_bar(keyword_descriptives(yearly, current_year = 2026)), "ggplot")
  expect_error(figure_lines(yearly), class = "scientometrics_bad_input")
})

test_that("an earlier name still works, with a warning of its class once in a session", {
  rm(list = ls(.renamed_seen), envir = .renamed_seen)
  expect_warning(first <- trends(yearly, what = "keywords", n = 3), class = "scientometrics_renamed")
  expect_identical(table_of(first), table_of(keyword_trends(yearly, n = 3)))
  expect_no_warning(trends(yearly, what = "keywords", n = 3))
  expect_warning(old <- author_survival(yearly), class = "scientometrics_renamed")
  expect_identical(table_of(old), table_of(authorship_survival(yearly)))
  expect_warning(tables <- result_get(first), class = "scientometrics_renamed")
  expect_identical(tables, get_results(first))
  # Every earlier name is a function, and the name it stands for exists.
  held <- \(names) names[!vapply(names, exists, logical(1), envir = asNamespace("scientometrics"), mode = "function")]
  expect_identical(held(names(.earlier_names)), character(0))
  expect_identical(unname(held(.earlier_names)), character(0))
})

test_that("no exported function starts with a verb: each starts with a subject of the convention", {
  subjects <- c("data", "author", "authorship", "keyword", "vocabulary", "theme", "reference", "citation", "paper",
                "source", "country", "institution", "type", "team", "gender", "field", "network", "figure", "result",
                "key", "review")
  kept <- c(names(.subjects), "networks", names(.earlier_names), "network_of", "network_measures", "three_fields",
            "plot_alluvials", "knit_print", "get_results", "fun")
  exported <- setdiff(getNamespaceExports("scientometrics"), kept)
  exported <- exported[!grepl("^\\.__", exported)]
  expect_identical(exported[!(sub("_.*$", "", exported) %in% subjects)], character(0))
})

test_that("no exported function has an argument `what`, and an earlier name still takes it", {
  exported <- getNamespaceExports("scientometrics")
  current <- setdiff(exported, names(.earlier_names))
  holds <- vapply(current, \(name) "what" %in% names(formals(get(name, envir = asNamespace("scientometrics")))), logical(1))
  expect_identical(current[holds], character(0))
  expect_identical(.earlier_given(list(1, what = "keywords_plus"), "plus"), list(1, plus = TRUE))
  expect_identical(.earlier_given(list(1, what = "keywords"), "plus"), list(1, plus = FALSE))
  expect_identical(.earlier_given(list(1, what = "authors", n = 3), "by"), list(1, by = "authors", n = 3))
  expect_error(theme_map(data.frame(DE = "a; b", PY = 2020), plus = "yes"), class = "scientometrics_bad_input")
})

test_that("fun() names the calls that take the tables and figures of a result, and they run", {
  yearly <- data.frame(PY = rep(2018:2022, each = 4), AU = rep(c("KIM J; LEE A", "LEE A", "CHO M; KIM J", "PARK S"), 5),
                       DE = rep(c("MOOC", "AI; MOOC", "AI", "LMS"), 5))
  topics <- suppressMessages(keyword_trends(yearly, n = 3))
  utils::capture.output(calls <- fun(topics))
  expect_named(calls, c("does", "call"))
  expect_identical(calls$call[1L], "get_results(topics)")
  expect_true("figure_bands(topics)" %in% calls$call)
  # The calls it names run as written (some figures need more data than this example has).
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  runs <- c(grep("^get_results", calls$call, value = TRUE), "plot(topics)", "figure_bands(topics)")
  expect_true(all(runs %in% calls$call))
  ran <- lapply(runs, \(call) suppressWarnings(suppressMessages(eval(parse(text = call)))))
  expect_length(ran, length(runs))
  found <- suppressMessages(keywords(yearly))
  utils::capture.output(inside <- fun(found))
  expect_identical(eval(parse(text = inside$call[1L])), get_results(found, analysis = "descriptives"))
  utils::capture.output(listed <- fun())
  expect_setequal(unique(listed$subject), names(.subjects))
  expect_error(fun(1), class = "scientometrics_bad_input")
})

test_that("plot() of the result of a subject draws every analysis, or the one named", {
  yearly <- data.frame(PY = rep(2018:2022, each = 4), DE = rep(c("MOOC", "AI; MOOC", "AI", "LMS"), 5))
  found <- suppressMessages(keywords(yearly))
  figures <- plot(found)
  expect_s3_class(figures, "scientometrics_figures")
  expect_named(figures, names(found))
  expect_s3_class(plot(found, analysis = "trends"), "ggplot")
  expect_error(plot(found, analysis = "nothing"), class = "scientometrics_bad_input")
  # An argument of the figures goes to each figure that takes it; one without a name is refused.
  fewer <- suppressMessages(plot(found, n = 2))
  expect_s3_class(fewer, "scientometrics_figures")
  expect_true(all(names(fewer) %in% names(found)))
  expect_error(plot(found, 2), class = "scientometrics_bad_input")
})

# ---- review of 0.2.5: the figures of several analyses never pass over an error ------------------

# A result whose figure fails in a way no plot method means: an error that is not a refusal.
broken_result <- function() {
  structure(list(broken = data.frame(value = 1)), class = c("convention_broken", "scientometrics_result", "list"),
            describe = list(kind = "convention_broken", what = "keywords", title = "A result whose figure fails"))
}
# A result of a kind the package draws no figure of.
figureless_result <- function() {
  structure(list(plain = data.frame(value = 1)), class = c("scientometrics_result", "list"),
            describe = list(kind = "convention_plain", what = "keywords", title = "A result without a figure"))
}
# A result whose figure refuses these data: a refusal, with its reason.
refusing_result <- function() {
  structure(list(refusing = data.frame(value = 1)), class = c("convention_refusing", "scientometrics_result", "list"),
            describe = list(kind = "convention_refusing", what = "keywords", title = "A result with nothing to draw"))
}
bundle_of <- function(...) {
  structure(list(...), class = "scientometrics_bundle", subject = "keywords",
            skipped = data.frame(analysis = character(), reason = character()))
}

test_that("plot() of several analyses passes over an analysis without a figure and over nothing else", {
  registerS3method("plot", "convention_broken", \(x, ...) stop("simulated failure"))
  registerS3method("plot", "convention_refusing", \(x, ...) .bad_input("no burst to draw"))
  drawn <- keyword_descriptives(yearly, current_year = 2026)
  # A result that has no figure raises the class that says so, and is passed over without a word.
  expect_error(plot(figureless_result()), class = "scientometrics_no_figure")
  expect_error(plot(figureless_result()), class = "scientometrics_bad_input")
  expect_no_warning(figures <- plot(bundle_of(ok = drawn, none = figureless_result())))
  expect_named(figures, "ok")
  # 0.2.5: names(plot(bundle)) was "ok", and the error was lost.
  failed <- expect_error(plot(bundle_of(ok = drawn, broken = broken_result())), class = "scientometrics_figure_failed")
  expect_match(conditionMessage(failed), "the figure of the analysis \"broken\" failed: simulated failure", fixed = TRUE)
  expect_identical(failed$analysis, "broken")
  expect_identical(conditionMessage(failed$parent), "simulated failure")
  # Whatever the order of the analyses: the error is not passed over because another figure was drawn first or last.
  expect_error(plot(bundle_of(broken = broken_result(), ok = drawn)), class = "scientometrics_figure_failed")
  expect_error(plot(bundle_of(none = figureless_result(), broken = broken_result())), class = "scientometrics_figure_failed")
  # A figure that refuses these data is left out, and a warning names the analysis and the reason.
  expect_warning(kept <- plot(bundle_of(ok = drawn, refusing = refusing_result())),
                 "no figure is drawn for the analysis \"refusing\": no burst to draw", class = "scientometrics_no_figure")
  expect_named(kept, "ok")
  # Nothing to draw at all is still refused.
  expect_error(plot(bundle_of(none = figureless_result())), class = "scientometrics_bad_input")
  # The same error by the analysis named.
  expect_error(plot(bundle_of(ok = drawn, broken = broken_result()), analysis = "broken"), "simulated failure")
})

test_that("`plot = TRUE` on several analyses stops on an error of a figure, naming the analysis", {
  path <- tempfile(fileext = ".pdf")
  grDevices::pdf(path)
  on.exit({
    grDevices::dev.off()
    unlink(path)
  }, add = TRUE, after = FALSE)
  # Every figure drawn: the result comes back as without `plot`.
  expect_identical(quiet(keywords(yearly, plot = TRUE)), quiet(keywords(yearly)))
  # 0.2.5: a plot that failed was read as "no figure" by a silent try().
  expect_true(.has_figure(keyword_descriptives(yearly, current_year = 2026)))
  expect_false(.has_figure(figureless_result()))
  registerS3method("plot", "convention_broken", \(x, ...) stop("simulated failure"))
  expect_error(.has_figure(broken_result()), "simulated failure")
  failed <- expect_error(.bundle_figures(list(descriptives = keyword_descriptives(yearly, current_year = 2026),
                                              broken = broken_result()), \(part) .figure_shown(part, TRUE)),
                         class = "scientometrics_figure_failed")
  expect_identical(failed$analysis, "broken")
  expect_error(quiet(keywords(yearly, plot = 3)), class = "scientometrics_bad_input")
})

test_that("plot() of several analyses gives an argument to the figures that take it and draws the others without", {
  papers <- data.frame(PY = rep(2001:2020, each = 6), AU = rep(c("A B; C D", "C D", "E F; A B"), 40),
                       DE = rep(c("x; y", "y; z", "z", "x"), 30), TC = rep(c(0, 3, 9, 1, 2), 24),
                       SO = rep(c("J One", "J Two"), 60))
  whole <- suppressMessages(field(papers))
  plain <- plot(whole)
  skip_if_not("trends" %in% names(plain))
  apart <- suppressMessages(plot(whole, combined = FALSE))
  # Every figure drawn before is drawn still; the trends are one figure per section, a figure of one panel is itself.
  expect_named(apart, names(plain))
  expect_s3_class(apart$trends, "scientometrics_figures")
  expect_identical(length(apart$trends), length(plot(whole, analysis = "trends", combined = FALSE)))
  expect_true(all(vapply(apart, inherits, logical(1), what = c("ggplot", "scientometrics_figures"))))
  # An argument only some figures take is given to those, and the others are named.
  expect_message(plot(whole, measure = "papers"), "drawn without")
  # An argument every figure refuses is refused, and one without a name too.
  expect_error(plot(whole, combined = "apart"), class = "scientometrics_bad_input")
  expect_error(plot(whole, FALSE), class = "scientometrics_bad_input")
})
