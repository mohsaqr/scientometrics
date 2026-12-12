# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# The progress of a long job, said only when asked, and little: a line at each tenth, one at the end.

heard <- function(code) {
  said <- character()
  withCallingHandlers(code, scientometrics_progress = \(m) {
    said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  said
}

test_that("a counted stage is said at most once a tenth, with what is done, of how many, and the time left", {
  progress <- .bb_progress("verb", TRUE, quiet_for = 0)
  said <- heard({
    progress$stage("the references", total = 200000, unit = "papers")
    invisible(lapply(seq(1000, 200000, by = 1000), progress$tick))
    progress$done()
  })
  # Nine tenths (10% to 90%: all done is the end line) and the end.
  expect_length(said, 10L)
  expect_match(said[[1L]], "^verb: the references, 10% \\(20,000 of 200,000 papers\\), about [0-9.]+ (s|min|h) left\n$")
  expect_match(said[[9L]], "90% (180,000 of 200,000 papers)", fixed = TRUE)
  expect_match(said[[10L]], "^verb: done in [0-9.]+ s\n$")
})

test_that("nothing is said in the first seconds of a stage, and a quick job says only its end", {
  progress <- .bb_progress("verb", TRUE)
  said <- heard({
    progress$stage("a stage")
    progress$stage("the papers", total = 10, unit = "papers")
    invisible(lapply(seq_len(10), progress$tick))
    progress$done()
  })
  expect_identical(length(said), 1L)
  expect_match(said[[1L]], "^verb: done in")
})

test_that("verbose = FALSE says nothing, and suppressMessages() hides what verbose = TRUE says", {
  quiet <- .bb_progress("verb", FALSE, quiet_for = 0)
  expect_no_message({
    quiet$stage("a stage")
    quiet$stage("parts", total = 10)
    quiet$tick(5)
    quiet$done()
  })
  loud <- .bb_progress("verb", TRUE, quiet_for = 0)
  expect_no_message(suppressMessages(loud$done()))
  expect_message(loud$done(), class = "scientometrics_progress")
})

test_that("a stage with no parts is said once the job has run long enough", {
  progress <- .bb_progress("verb", TRUE, quiet_for = 0)
  said <- heard(progress$stage("the keywords"))
  expect_match(said, "^verb: the keywords \\([0-9]+ s so far\\)\n$")
})

test_that(".bb_each() gives what lapply() gives and says its parts", {
  progress <- .bb_progress("verb", TRUE, quiet_for = 0)
  said <- heard(result <- .bb_each(as.list(seq_len(20)), \(x) x^2, progress, unit = "blocks"))
  expect_identical(result, lapply(seq_len(20), \(x) x^2))
  expect_length(said, 9L)
  expect_match(said[[5L]], "50% (10 of 20 blocks)", fixed = TRUE)
})

test_that("durations read as seconds, minutes or hours", {
  expect_identical(vapply(c(0.4, 42, 59.4, 90, 3000, 7200), .bb_duration, character(1)),
                   c("0 s", "42 s", "59 s", "1.5 min", "50.0 min", "2.0 h"))
})

test_that("a `verbose` that is not TRUE or FALSE is refused by class", {
  expect_error(.bb_progress("verb", "yes"), class = "scientometrics_bad_input")
  expect_error(.bb_progress("verb", NA), class = "scientometrics_bad_input")
  expect_error(.bb_progress("verb", c(TRUE, FALSE)), class = "scientometrics_bad_input")
})

# ---- the verbs that take `verbose` ---------------------------------------------------------------------------

# What `code` returns and what it says as progress; every other message is muffled.
made_and_said <- function(code) {
  said <- character()
  value <- withCallingHandlers(code, scientometrics_progress = \(m) {
    said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  }, message = \(m) invokeRestart("muffleMessage"))
  list(value = value, said = said)
}

# `make(verbose)` runs a verb: quiet, it says nothing; asked, it ends with its line of how long it took; the result
# is the same either way; a `verbose` that is not TRUE or FALSE is refused by class.
expect_verbose <- function(make, name) {
  quiet <- made_and_said(make(FALSE))
  loud <- made_and_said(make(TRUE))
  expect_identical(loud$value, quiet$value)
  expect_length(quiet$said, 0L)
  expect_match(loud$said[length(loud$said)], sprintf("^%s: done in [0-9.]+ (s|min|h)\n$", name))
  expect_error(make("yes"), class = "scientometrics_bad_input")
  invisible(loud$said)
}

verbose_papers <- function() {
  siemens <- "SIEMENS G, 2013, AM BEHAV SCI, V57, P1380"
  ferguson <- "FERGUSON R, 2012, INT J TECHNOL ENHAN, V4, P304"
  gasevic <- "GASEVIC D, 2015, TECHTRENDS, V59, P64"
  data.frame(
    PY = rep(2018:2022, each = 4),
    AU = rep(c("KIM J; LEE A", "LEE A", "CHO M; KIM J", "PARK S"), 5),
    DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS", "AI; MOOC", "AI", "MOOC", "LMS",
           "AI", "AI; MOOC", "AI", "LMS", "AI", "AI", "AI", "AI; LMS"),
    SO = rep(c("JOURNAL A", "JOURNAL A", "JOURNAL B", "JOURNAL C"), 5),
    TC = c(12, 3, 0, 7, 9, 1, 4, 0, 6, 2, 8, 1, 5, 0, 3, 2, 1, 0, 2, 0),
    AU_UN = rep(c("UNIV SEOUL; UNIV OSLO", "UNIV OSLO", "UNIV SEOUL", "UNIV TURKU"), 5),
    AU_CO = rep(c("KOREA; NORWAY", "NORWAY", "KOREA", "FINLAND"), 5),
    AU1_CO = rep(c("KOREA", "NORWAY", "KOREA", "FINLAND"), 5),
    CR = rep(c(paste(siemens, ferguson, sep = "; "), siemens, paste(ferguson, gasevic, sep = "; "), gasevic), 5),
    stringsAsFactors = FALSE)
}
wos_file <- function() system.file("extdata", "wos_records.txt", package = "scientometrics")

test_that("every verb that takes `verbose` refuses one that is not TRUE or FALSE, before any work", {
  takes <- Filter(\(name) {
    held <- get(name, envir = asNamespace("scientometrics"))
    is.function(held) && "verbose" %in% names(formals(held))
  }, getNamespaceExports("scientometrics"))
  # The long verbs named in the request, and the analyses, all take it.
  expect_true(all(c("data_read", "data_clean", "reference_clean", "reference_resolve", "data_descriptives",
                    "theme_structure", "citation_disruption", "citation_local", "author_mobility", "network_of",
                    "keyword_clean", "keyword_merge", "institution_merge", "institution_clean", "review_ai",
                    "gender_infer", "data_duplicates", "data_deduplicate", "reference_read", "keyword_trends",
                    "authorship_lotka", "gender_homophily") %in% takes))
  # A verb that draws or reads a setting takes none.
  expect_false(any(c("plot_bar", "key_set", "get_results", "data_tidy") %in% takes))
  papers <- verbose_papers()
  invisible(lapply(takes, \(name) {
    verb <- get(name, envir = asNamespace("scientometrics"))
    expect_error(verb(papers, verbose = "yes"), class = "scientometrics_bad_input", label = name)
    expect_error(verb(papers, verbose = NA), class = "scientometrics_bad_input", label = name)
  }))
})

test_that("an analysis given `verbose` by the convention says its end, and nothing else changes", {
  papers <- verbose_papers()
  expect_verbose(\(verbose) keyword_trends(papers, n = 3, verbose = verbose), "keyword_trends")
  expect_verbose(\(verbose) author_descriptives(papers, verbose = verbose), "author_descriptives")
  expect_verbose(\(verbose) reference_age(papers, verbose = verbose), "reference_age")
  addressed <- suppressMessages(data_read(wos_file()))
  expect_verbose(\(verbose) country_extract(addressed, verbose = verbose), "country_extract")
  # The value is returned as visibly as the verb returns it.
  expect_identical(withVisible(keyword_trends(papers, verbose = TRUE) |> suppressMessages())$visible,
                   withVisible(keyword_trends(papers))$visible)
})

test_that("a subject gives `verbose` to each analysis it runs, and each says its own end", {
  papers <- verbose_papers()
  quiet <- made_and_said(authors(papers, analysis = "all"))
  loud <- made_and_said(authors(papers, analysis = "all", verbose = TRUE))
  expect_identical(loud$value, quiet$value)
  expect_length(quiet$said, 0L)
  ran <- sprintf("author_%s", names(loud$value))
  expect_identical(sub(": done in.*$", "", trimws(loud$said)), ran)
  # One analysis named is its own function.
  one <- made_and_said(keywords(papers, analysis = "trends", verbose = TRUE))
  expect_match(one$said, "^keyword_trends: done in")
  expect_error(keywords(papers, analysis = "trends", verbose = "yes"), class = "scientometrics_bad_input")
})

test_that("the readers say their files and their end", {
  expect_verbose(\(verbose) data_read(wos_file(), verbose = verbose), "data_read")
  expect_verbose(\(verbose) reference_read(wos_file(), verbose = verbose), "reference_read")
  # With no wait, each file is said as it is read: one file is all of the stage at once, which done() says.
  waiting <- .bb_progress
  local_mocked_bindings(.bb_progress = \(caller, verbose, quiet_for = 0) waiting(caller, verbose, quiet_for = 0))
  said <- made_and_said(data_read(c(wos_file(), wos_file()), verbose = TRUE))$said
  expect_true(any(grepl("^data_read: the files read, 50% \\(1 of 2 files\\)", said)))
  expect_true(any(grepl("^data_read: the papers put in tidy form \\(", said)))
})

test_that("the cleaning verbs say their end, and data_clean() the end of each step", {
  papers <- suppressMessages(data_read(wos_file()))
  expect_verbose(\(verbose) reference_clean(papers, verbose = verbose), "reference_clean")
  expect_verbose(\(verbose) author_clean(papers, verbose = verbose), "author_clean")
  expect_verbose(\(verbose) keyword_clean(papers, verbose = verbose), "keyword_clean")
  expect_verbose(\(verbose) institution_clean(papers, verbose = verbose), "institution_clean")
  said <- expect_verbose(\(verbose) data_clean(papers, references = TRUE, verbose = verbose), "data_clean")
  # Each step that ran says its own end before the end of the whole; the progress is not put in the report.
  expect_true(all(c("reference_clean", "author_clean", "keyword_clean") %in% sub(": done in.*$", "", trimws(said))))
  report <- suppressMessages(data_clean(papers, references = TRUE, output = "report", verbose = TRUE))
  expect_false(any(grepl("done in", report$said)))
})

test_that("the merges of a checked sheet say their end", {
  talk <- data_tidy(data.frame(
    title = c("Chatbots in class", "Bots that talk", "Fairness at work"),
    keywords = c("CHATBOT; NATURAL LANGUAGE PROCESSING", "CHAT-BOTS; NLP", "INTERPERSONAL JUSTICE; NLP"),
    year = 2020:2022, stringsAsFactors = FALSE))
  checked <- data.frame(keyword = c("NLP", "CHAT-BOTS"), keyword_backup = c("NLP", "CHAT-BOTS"),
                        name = c("NATURAL LANGUAGE PROCESSING", "CHATBOT"), merge = c("yes", "no"))
  expect_verbose(\(verbose) keyword_merge(talk, decisions = checked, verbose = verbose), "keyword_merge")
  places <- data_tidy(data.frame(addresses = c("UNIVERSITY OF TURKU, FINLAND", "TURKU UNIVERSITY, FINLAND",
                                               "UNIVERSITY OF OULU, FINLAND"), year = 2020:2022))
  sheet <- data.frame(name = "UNIVERSITY OF TURKU", institution = "TURKU UNIVERSITY",
                      institution_backup = "TURKU UNIVERSITY", status = "needs_revision", merge = "yes")
  expect_verbose(\(verbose) institution_merge(places, decisions = sheet, verbose = verbose), "institution_merge")
})

test_that("the long analyses say their end, and their draws when there are many", {
  papers <- verbose_papers()
  expect_verbose(\(verbose) data_descriptives(papers, seed = 1, verbose = verbose), "data_descriptives")
  expect_verbose(\(verbose) source_concentration(papers, boot = 50, seed = 1, verbose = verbose), "source_concentration")
  moving <- data.frame(
    authors = c("Aster A; Birch B", "Aster A; Birch B", "Aster A", "Birch B; Cedar C", "Cedar C", "Cedar C",
                "Dahl D", "Dahl D"),
    country = c("Finland; Norway", "Finland; Norway", "Sweden", "Norway | Spain; Chile", "Chile", "Chile",
                "Japan | Korea", "Japan"),
    year = c(2018, 2019, 2021, 2021, 2022, 2023, 2019, 2020))
  expect_verbose(\(verbose) author_mobility(moving, verbose = verbose), "author_mobility")
  terms <- data.frame(
    DE = c("MOOCS; DROPOUT; LEARNING ANALYTICS", "MOOCS; DROPOUT", "MOOCS; ENGAGEMENT; DROPOUT",
           "FEEDBACK; ASSESSMENT; WRITING", "FEEDBACK; ASSESSMENT; MOOCS", "FEEDBACK; WRITING; LEARNING ANALYTICS",
           "ENGAGEMENT; LEARNING ANALYTICS; MOOCS", "ASSESSMENT; WRITING; ENGAGEMENT"),
    TC = c(10, 4, 7, 12, 1, 3, 9, 2), PY = 2017:2024)
  expect_verbose(\(verbose) theme_structure(terms, method = "CA", clusters = 2, verbose = verbose), "theme_structure")
  f_ref <- "Focal A., A focal study, J F, 5, pp. 10-20, (2000)"
  a_ref <- "Smith A., Old work, J X, 1, pp. 1-9, (1990)"
  cites <- data.frame(id = c("F", "P1", "P2", "P3", "P4"), authors = c("Focal A.", "One B.", "Two C.", "Three D.", "Four E."),
                      title = c("A focal study", "One", "Two", "Three", "Four"), year = 2000:2004,
                      references = c(a_ref, f_ref, f_ref, paste(f_ref, a_ref, sep = "; "), a_ref))
  expect_verbose(\(verbose) citation_disruption(cites, shared = 1, verbose = verbose), "citation_disruption")
  skip_if_not_installed("bibnets")
  local <- data.frame(
    SR = c("KIM J, 2018, J A", "LEE A, 2020, J B", "CHO M, 2021, J C"), AU = c("KIM J", "LEE A;KIM J", "CHO M"),
    TI = c("LEARNING NETWORKS", "MAPS OF SCIENCE", "A STUDY"), PY = c(2018, 2020, 2021), TC = c(12, 5, 0),
    CR = c("SMITH J., OLD WORK, (2001)", "KIM J., LEARNING NETWORKS, J. A, 3, (2018)",
           "KIM J., LEARNING NETWORKS, J A, (2018); LEE A., KIM J., MAPS OF SCIENCE, J B, (2020)"))
  expect_verbose(\(verbose) citation_local(local, verbose = verbose), "citation_local")
})

test_that("the gender verbs say their end, and the resamples and shuffles as they go", {
  people <- data.frame(AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; Eva Lind", "Anna Berg"),
                       PY = c(2020, 2021, 2022, 2022), TC = c(4, 10, 2, 0))
  settled <- data.frame(author = c("Maria Silva", "John Smith", "Anna Berg", "Eva Lind"),
                        gender = c("female", "male", "female", "female"))
  expect_verbose(\(verbose) gender_infer(people, method = NULL, known = settled, verbose = verbose), "gender_infer")
  with_gender <- suppressMessages(gender_infer(people, method = NULL, known = settled))
  expect_verbose(\(verbose) gender_descriptives(with_gender, bootstrap = 50, seed = 1, verbose = verbose), "gender_descriptives")
  teams <- data.frame(AU = sprintf("A%d;B%d;C%d", 1:30, 1:30, 1:30),
                      gender = rep(c("male;male;male", "female;female;female", "male;male;female",
                                     "female;female;male", "male;female;female"), 6), PY = 2020)
  homophily <- \(verbose) gender_homophily(teams, within = NULL, permutations = 50, bootstrap = 50, interval_shuffles = 10,
                                           seed = 1, verbose = verbose)
  expect_verbose(homophily, "gender_homophily")
  # With no wait, the shuffles and the resamples are each said at every tenth before the end.
  waiting <- .bb_progress
  local_mocked_bindings(.bb_progress = \(caller, verbose, quiet_for = 0) waiting(caller, verbose, quiet_for = 0))
  said <- made_and_said(homophily(TRUE))$said
  expect_identical(sum(grepl("^gender_homophily: the shuffles, [1-9]0%", said)), 9L)
  expect_identical(sum(grepl("^gender_homophily: the resamples, [1-9]0%", said)), 9L)
  skip_if_not_installed("gender")
  skip_if_not_installed("genderdata")
  expect_verbose(\(verbose) gender_infer(people, method = "names", verbose = verbose), "gender_infer")
})

test_that("a bootstrap or a list of jobs counted on one process gives what it gives without progress", {
  progress <- .bb_progress("verb", TRUE, quiet_for = 0)
  quiet <- .bb_boot(20, \() stats::runif(1), 1, 7)
  said <- character()
  counted <- withCallingHandlers(.bb_boot(20, \() stats::runif(1), 1, 7, progress = progress),
                                 scientometrics_progress = \(m) {
                                   said <<- c(said, conditionMessage(m))
                                   invokeRestart("muffleMessage")
                                 })
  expect_identical(counted, quiet)
  expect_length(said, 9L)
  jobs <- list(a = 1, b = 2, c = 3)
  expect_identical(suppressMessages(.bb_parallel(jobs, \(x) x * 2, 1, progress = progress)), lapply(jobs, \(x) x * 2))
})
