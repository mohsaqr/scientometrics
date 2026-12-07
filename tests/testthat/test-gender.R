# Four papers, counted by hand in the comments.
gender_papers <- function() {
  data.frame(AU = c("Maria Silva; John Smith", "John Smith", "Anna Berg; Maria Silva; J. Doe", "Wei Zhang; Anna Berg"),
             PY = c(2020, 2021, 2022, 2022), stringsAsFactors = FALSE)
}
settled <- function() {
  data.frame(author = c("Maria Silva", "John Smith", "Anna Berg"), gender = c("female", "male", "female"))
}
calm <- function(expr) suppressMessages(expr)
# The papers with the genders someone settled, and nothing looked up.
with_gender <- function(papers = gender_papers()) calm(gender_infer(papers, method = NULL, known = settled()))
# The answers of a model are kept in a folder of the test, not in the user's cache.
with_test_cache <- function(code) {
  folder <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = tempfile("cache"))
  on.exit({
    unlink(Sys.getenv("R_USER_CACHE_DIR"), recursive = TRUE)
    if (is.na(folder)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = folder)
  }, add = TRUE)
  force(code)
}
name_server <- function(judge, log = new.env()) {
  log$requests <- list()
  function(req) {
    log$requests[[length(log$requests) + 1L]] <- req
    user <- req$body$data$messages[[2]]$content
    ids <- as.integer(sub("id ", "", regmatches(user, gregexpr("(?m)^id [0-9]+", user, perl = TRUE))[[1]]))
    text <- as.character(jsonlite::toJSON(lapply(ids, judge), auto_unbox = TRUE))
    httr2::response_json(body = list(choices = list(list(message = list(content = text)))))
  }
}

test_that("gender_infer() adds one gender per author, in the order of the authors", {
  expect_message(papers <- gender_infer(gender_papers(), method = NULL, known = settled()),
                 "3 of 5 authors assigned \\(60.0%\\), 6 of 8 authorships \\(75.0%\\)")
  # As the countries are: one entry for each author, where the author stands.
  expect_identical(papers$gender, c("female; male", "male", "female; female; unassigned", "unassigned; female"))
  expect_identical(papers$authors, gender_papers()$AU)
  # A paper without authors has no gender; the rows stay in their order.
  holed <- rbind(gender_papers(), data.frame(AU = NA_character_, PY = 2023))
  expect_identical(calm(gender_infer(holed, method = NULL, known = settled()))$gender,
                   c(papers$gender, NA_character_))
  people <- calm(gender_infer(gender_papers(), method = NULL, known = settled(), output = "authors"))
  expect_named(people, c("author", "papers", "given", "gender", "probability", "source", "reason"))
  expect_identical(subset(people, author == "J. Doe")$reason, "initials only")
  expect_true(is.na(subset(people, author == "Wei Zhang")$gender))
})

test_that("gender_authorship() counts the women among the assigned authorships", {
  share <- gender_authorship(with_gender())
  expect_named(share, c("positions", "years", "authors"))
  by_place <- share$positions
  expect_identical(by_place$position, c("all", "first", "last", "middle", "sole"))
  # Eight authorships; Maria, John and Anna hold two each, J. Doe and Wei Zhang are not assigned.
  expect_equal(by_place$authorships, c(8, 3, 3, 1, 1))
  expect_equal(by_place$assigned, c(6, 2, 2, 1, 1))
  # Women: Maria twice and Anna twice of six; first authors Maria and Anna; last authors John and Anna.
  expect_equal(by_place$women, c(4, 2, 1, 1, 0))
  expect_equal(by_place$percent_women, 100 * c(4 / 6, 1, 1 / 2, 1, 0))
  # Each paper the same weight: 1/2, 0, 2/2 and 1/1 women among the assigned, over four papers.
  expect_equal(by_place$percent_women_fractional[1], 100 * (1 / 2 + 0 + 1 + 1) / 4)
  expect_equal(by_place$women + by_place$men, by_place$assigned)
  expect_equal(share$years$percent_women, c(50, 0, 100))
  expect_equal(sum(share$years$authorships), 8)
  expect_identical(subset(share$authors, author == "Wei Zhang")$gender, "unassigned")
  # The order of the papers changes nothing.
  expect_equal(gender_authorship(with_gender(gender_papers()[4:1, ]))$positions, by_place)
  # Without the genders in the data there is nothing to count.
  expect_error(gender_authorship(gender_papers()), class = "scientometrics_bad_input")
})

test_that("gender_infer() refuses what it cannot read", {
  expect_error(gender_infer(gender_papers(), method = "guess"), class = "scientometrics_bad_input")
  expect_error(gender_infer(gender_papers(), method = NULL), class = "scientometrics_bad_input")
  expect_error(gender_infer(gender_papers(), method = NULL, known = settled(), threshold = 0.4),
               class = "scientometrics_bad_input")
  expect_error(gender_infer(gender_papers(), method = NULL, known = data.frame(author = "A", gender = "other")),
               class = "scientometrics_bad_input")
  expect_error(gender_infer(gender_papers(), method = NULL, known = data.frame(name = "A")), class = "scientometrics_bad_input")
  expect_error(gender_infer(gender_papers(), method = NULL, known = rbind(settled(), settled())),
               class = "scientometrics_bad_input")
})

test_that("the name list assigns at the threshold and no lower", {
  skip_on_cran()
  skip_if_not_installed("gender")
  skip_if_not_installed("genderdata")
  people <- calm(gender_infer(gender_papers(), output = "authors"))
  # Maria, John and Anna are registered almost wholly as one gender; Wei is not, and stays open at 0.95.
  expect_identical(stats::setNames(people$gender, people$author)[c("Maria Silva", "John Smith", "Anna Berg")],
                   c("Maria Silva" = "female", "John Smith" = "male", "Anna Berg" = "female"))
  wei <- subset(people, author == "Wei Zhang")
  expect_true(is.na(wei$gender) && wei$probability < 0.95 && identical(wei$reason, "below the threshold"))
  # A lower threshold never assigns fewer authors.
  lower <- calm(gender_infer(gender_papers(), threshold = 0.7, output = "authors"))
  expect_gte(sum(!is.na(lower$gender)), sum(!is.na(people$gender)))
  # What you have settled overrules the list.
  overruled <- calm(gender_infer(gender_papers(), known = data.frame(author = "Maria Silva", gender = "male"),
                                   output = "authors"))
  expect_identical(unlist(subset(overruled, author == "Maria Silva")[c("gender", "source")], use.names = FALSE),
                   c("male", "known"))
})

test_that("a model is asked only about the authors still open, once", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  with_test_cache({
    log <- new.env()
    httr2::local_mocked_responses(name_server(\(id) list(id = id, gender = "male", confidence = 0.97), log))
    ask <- \() gender_infer(gender_papers(), method = "ai", known = settled(), model = "llama3",
                               url = "http://localhost:11434/v1", output = "authors")
    expect_message(people <- ask(), "the names of 1 authors go to http://localhost:11434")
    # Three authors are settled and one has only initials: Wei Zhang alone is sent, by the whole name.
    expect_length(log$requests, 1L)
    expect_match(log$requests[[1]]$body$data$messages[[2]]$content, "^id 1: Wei Zhang$")
    wei <- subset(people, author == "Wei Zhang")
    expect_identical(c(wei$gender, wei$source), c("male", "ai"))
    expect_equal(wei$probability, 0.97)
    # The answer is kept: asked again, nothing is sent.
    expect_message(ask(), "read from the cache")
    expect_length(log$requests, 1L)
  })
})

test_that("an unsure or unreadable answer of a model leaves the author open", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  with_test_cache({
    asked <- \() calm(gender_infer(gender_papers(), method = "ai", known = settled(), model = "llama3",
                                     url = "http://localhost:11434/v1", cache = FALSE, output = "authors"))
    httr2::local_mocked_responses(name_server(\(id) list(id = id, gender = "female", confidence = 0.6)))
    expect_identical(subset(asked(), author == "Wei Zhang")$reason, "below the threshold")
    httr2::local_mocked_responses(name_server(\(id) list(id = id, gender = "unknown", confidence = 0.9)))
    expect_identical(subset(asked(), author == "Wei Zhang")$reason, "not assigned by the model")
  })
  expect_identical(nrow(.gd_parse("no json here", 1:2)), 0L)
  expect_equal(.gd_parse("[{\"id\": 2, \"gender\": \"Female\", \"confidence\": 1.4}]", 1:2),
               data.frame(id = 2L, gender = "female", probability = NA_real_))
})

# Five papers, to compare by gender; counted by hand.
compared_papers <- function() {
  with_gender(data.frame(AU = c("Maria Silva; John Smith", "John Smith; Wei Zhang", "Anna Berg; Maria Silva; J. Doe",
                                "Wei Zhang; Anna Berg", "John Smith"),
                         PY = c(2015, 2016, 2018, 2019, 2024), TC = c(10, 4, 6, 0, 2), stringsAsFactors = FALSE))
}

test_that("gender = \"compared\" sets the genders side by side in every author verb", {
  places <- calm(author_positions(compared_papers(), gender = "compared"))
  expect_named(places, c("positions", "gender"))
  by <- places$gender
  expect_identical(by$gender, c("female", "male", "unassigned"))
  # Women: Maria (2 papers) and Anna (2). Men: John (3). Unassigned: Wei Zhang (2) and J. Doe (1).
  expect_equal(by$authors, c(2, 1, 2))
  expect_equal(by$papers, c(4, 3, 3))
  expect_equal(by$papers_per_author, c(2, 3, 1.5))
  # Women first on papers 1 and 3 of their four authorships with co-authors; John first once of two, alone once.
  expect_equal(by$percent_first[1:2], c(50, 50))
  expect_equal(by$percent_sole[2], 100 / 3)
  expect_identical(places$positions$gender[match("John Smith", places$positions$author)], "male")
  # The genders add up to the whole, in every verb.
  moving <- calm(authorship_turnover(compared_papers(), gender = "compared"))
  expect_equal(as.vector(tapply(moving$gender$authors, moving$gender$year, sum)), moving$turnover$authors)
  joining <- calm(authorship_joiners(compared_papers(), gender = "compared"))
  expect_equal(as.vector(tapply(joining$gender$authorships, joining$gender$year, sum)), joining$joiners$authorships)
  staying <- calm(authorship_survival(compared_papers(), gender = "compared"))
  expect_named(staying, c("cohorts", "survival", "gender", "gender_survival"))
  expect_equal(sum(staying$gender$authors), sum(staying$cohorts$authors))
  expect_equal(sum(staying$gender$exited), sum(staying$cohorts$exited))
  indices <- calm(.hindex(compared_papers(), current_year = 2026, gender = "compared"))
  # John: 10, 4, 2 -> h = 2. Maria: 10, 6 -> 2; Anna: 6, 0 -> 1: the women's mean is 1.5.
  expect_equal(indices$gender$mean_h_index[1:2], c(1.5, 2))
  expect_equal(indices$gender$citations_per_paper[2], 16 / 3)
})

test_that("gender = \"female\" or \"male\" gives the result for that gender alone", {
  women <- calm(author_positions(compared_papers(), gender = "female"))
  expect_named(women, "positions")
  expect_setequal(women$positions$author, c("Maria Silva", "Anna Berg"))
  expect_false("gender" %in% names(women$positions))
  expect_identical(calm(author_positions(compared_papers(), gender = "male"))$positions$author, "John Smith")
  expect_setequal(calm(.hindex(compared_papers(), current_year = 2026, gender = "female"))$hindex$name,
                  c("Maria Silva", "Anna Berg"))
  # One gender alone is its rows of the comparison.
  compared <- calm(authorship_turnover(compared_papers(), gender = "compared"))$gender
  alone <- calm(authorship_turnover(compared_papers(), gender = "female"))$turnover
  expect_equal(alone, subset(compared, gender == "female")[names(alone)], ignore_attr = TRUE)
  # 2018: Anna arrives and returns (a newcomer), Maria was there in 2015 and leaves (a terminator).
  expect_equal(unlist(subset(alone, year == 2018)[c("newcomers", "terminators")], use.names = FALSE), c(1, 1))
  joined <- calm(authorship_joiners(compared_papers(), gender = "male"))$joiners
  expect_named(joined, c("year", "authorships", "newcomers", "percent_newcomers"))
  expect_equal(joined$authorships, c(1, 1, 0, 0, 1))
  # The cohorts of the men: John alone, first paper 2015, still publishing in 2024.
  men <- calm(authorship_survival(compared_papers(), gender = "male"))$cohorts
  expect_equal(c(men$cohort, men$authors, men$active), c(2015, 1, 1))
  # The genders have to be in the data, and the word has to be one of the three.
  bare <- data.frame(AU = "A B;C D", PY = 2020, TC = 1)
  expect_error(author_positions(bare, gender = "compared"), class = "scientometrics_bad_input")
  expect_error(author_positions(compared_papers(), gender = "women"), class = "scientometrics_bad_input")
  expect_error(authorship_survival(compared_papers(), gender = settled()), class = "scientometrics_bad_input")
  expect_error(.hindex(transform(compared_papers(), SO = "J"), what = "sources", gender = "compared"),
               class = "scientometrics_bad_input")
  expect_named(calm(author_positions(compared_papers())), "positions")
})

test_that("the comparison by gender is drawn, and only where there is one", {
  skip_if_not_installed("ggplot2")
  results <- calm(list(author_positions(compared_papers(), gender = "compared"),
                       .hindex(compared_papers(), current_year = 2026, gender = "compared"),
                       authorship_survival(compared_papers(), gender = "compared"),
                       authorship_joiners(compared_papers(), gender = "compared"),
                       authorship_turnover(compared_papers(), gender = "compared")))
  figures <- lapply(results, plot, type = "gender")
  expect_true(all(vapply(figures, \(f) inherits(f, "ggplot") && is.null(f$labels$title), logical(1))))
  expect_true(all(vapply(figures, \(f) inherits(ggplot2::ggplot_build(f), "ggplot_built"), logical(1))))
  # Three genders in the figure of the positions, in each of its four panels.
  expect_equal(nrow(ggplot2::ggplot_build(figures[[1]])$data[[1]]), 12L)
  expect_error(plot(calm(author_positions(compared_papers(), gender = "female")), type = "gender"),
               class = "scientometrics_bad_input")
})

# ---- Codex review 2026-11-30 ------------------------------------------------------------------------------------

test_that("gender_infer() writes the genders with the separator of the authors, and the verbs read them back", {
  # Codex review: with sep = "|" the genders were written "female; male", so gender_homophily(sep = "|") found no
  # gender (every paper unassigned, and an error).
  piped <- data.frame(AU = c("Maria Silva|John Smith", "John Smith|Anna Berg", "Anna Berg|Maria Silva"), PY = 2020)
  written <- calm(gender_infer(piped, method = NULL, known = settled(), sep = "|"))
  expect_identical(written$gender, c("female|male", "male|female", "female|female"))
  # Three papers: some resamples hold no woman first author, which is warned about by class (tested elsewhere).
  homophily <- withCallingHandlers(
    calm(gender_homophily(written, sep = "|", within = NULL, permutations = 10, bootstrap = 10)),
    scientometrics_boot_undefined = \(w) invokeRestart("muffleWarning"))
  expect_equal(homophily$homophily$papers, rep(3, 3))
  # The default ";" stays "; ".
  expect_identical(with_gender()$gender[1], "female; male")
})

test_that("an author with two genders on different papers is said, and the first is used", {
  edited <- data.frame(AU = c("A;B", "A;C"), gender = c("male;female", "female;male"), PY = 2020)
  expect_message(.gd_map(edited, ";"), "1 author has different genders on different papers \\(first: A\\)")
  expect_identical(unname(.gd_map(edited, ";")[["A"]]), "male")
})

test_that("a separator that occurs inside a gender label is refused, by gender_infer() and by the readers", {
  # Codex re-review: sep = "a" was accepted and wrote "femaleamale", which no reader can split back.
  odd <- data.frame(AU = c("Maria SilvaaJohn Smith"), PY = 2020)
  expect_error(gender_infer(odd, method = NULL, known = settled(), sep = "a"), class = "scientometrics_bad_input")
  expect_error(.gd_map(data.frame(AU = "XaY", gender = "femaleamale"), "a"), class = "scientometrics_bad_input")
  expect_error(.gd_map(data.frame(AU = "XmY", gender = "female"), "m"), class = "scientometrics_bad_input")
  expect_silent(.gd_sep("|"))
})

# ---- added: the name list against the gender package, an error path and invariants -------

test_that("the probability of a name is its share of the registrations in the gender package", {
  skip_if_not_installed("gender")
  skip_if_not_installed("genderdata")
  people <- calm(gender_infer(gender_papers(), output = "authors"))
  registered <- as.data.frame(gender::gender(c("maria", "john", "anna", "wei"), method = "ssa"))
  share <- pmax(registered$proportion_female, registered$proportion_male)
  names(share) <- toupper(registered$name)
  expect_equal(people$probability[match(names(share), people$given)], unname(share))
  # The more frequent gender is the one assigned, at the threshold or above.
  assigned <- subset(people, !is.na(gender))
  expect_true(all(assigned$probability >= 0.95))
  expect_identical(subset(people, author == "Maria Silva")$source, "names")
})

test_that("gender_infer() and gender_authorship() refuse a bad `sep`, `cache` or `threshold` by class", {
  expect_error(gender_infer(gender_papers(), method = NULL, known = settled(), cache = NA),
               class = "scientometrics_bad_input")
  expect_error(gender_infer(gender_papers(), method = NULL, known = settled(), threshold = 1.5),
               class = "scientometrics_bad_input")
  expect_error(gender_infer(gender_papers(), method = NULL, known = settled(), sep = ""),
               class = "scientometrics_bad_input")
  expect_error(gender_authorship(with_gender(), sep = "male"), class = "scientometrics_bad_input")
})

test_that("the genders written follow the authors, whatever the order of the papers", {
  turned <- gender_papers()[c(3, 1, 4, 2), ]
  straight <- with_gender()
  shuffled <- with_gender(turned)
  expect_identical(shuffled$gender, straight$gender[c(3, 1, 4, 2)])
  people <- \(papers) calm(gender_infer(papers, method = NULL, known = settled(), output = "authors"))
  expect_equal(people(turned), people(gender_papers()))
  # Without a year there are no shares by year, and the rest is unchanged.
  undated <- calm(gender_authorship(subset(straight, select = -year)))
  expect_false("years" %in% names(get_results(undated)))
  expect_equal(get_results(undated, "positions"), get_results(gender_authorship(straight), "positions"))
})

test_that("capitals without stops are initials, and a name is looked up without its accents", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  names_read <- .gd_given(c("Smith, JM", "Smith, AL", "Smith, Al", "SMITH, AL", "Garcia, José", "Maria Silva", "Silva M."))
  expect_identical(names_read$full, c(FALSE, FALSE, TRUE, TRUE, TRUE, TRUE, FALSE))
  expect_identical(names_read$name[5:6], c("JOSÉ", "MARIA"))
  skip_if_not_installed("gender")
  skip_if_not_installed("genderdata")
  papers <- data.frame(AU = "Smith, JM;Smith, AL;Garcia, José;Garcia, Jose", PY = 2020)
  read <- suppressMessages(gender_infer(papers, output = "authors"))
  by_author <- stats::setNames(read$gender, read$author)
  expect_true(all(is.na(by_author[c("Smith, JM", "Smith, AL")])))
  expect_identical(unname(by_author[c("Garcia, José", "Garcia, Jose")]), c("male", "male"))
  expect_identical(read$reason[match("Smith, JM", read$author)], "initials only")
})

test_that("the genders are found for names with a comma in the h-index, by hand (Codex review)", {
  papers <- data.frame(AU = c("Silva, Maria;Smith, John", "Smith, John", "Silva, Maria"), PY = 2020:2022, TC = c(4, 2, 1))
  settled <- data.frame(author = c("Silva, Maria", "Smith, John"), gender = c("female", "male"))
  gendered <- suppressMessages(gender_infer(papers, method = NULL, known = settled))
  compared <- get_results(suppressMessages(author_hindex(gendered, gender = "compared")), "gender")
  expect_identical(compared$gender, c("female", "male"))
  # Silva: papers cited 4 and 1; Smith: 4 and 2.
  expect_equal(compared$citations_per_author, c(5, 6))
  women <- suppressMessages(author_hindex(gendered, gender = "female"))
  expect_identical(get_results(women)$name, "Silva Maria")
})

test_that("gender_authorship() stands when no author has a gender, and does not depend on the order of the papers", {
  none <- data.frame(AU = c("A X;B Y", "C Z;D W"), gender = "unassigned;unassigned", PY = 2020)
  positions <- get_results(suppressMessages(gender_authorship(none)), "positions")
  expect_identical(positions$assigned, rep(0L, 5L))
  expect_true(all(is.na(positions$percent_women)))
  expect_true(is.na(positions$percent_women_fractional[1L]))
  expect_false(any(is.nan(positions$percent_assigned)))
  papers <- data.frame(AU = c("A;B", "A;C"), gender = c("unassigned;male", "female;male"), PY = 2020)
  counted <- \(data) get_results(suppressMessages(gender_authorship(data)), "positions")
  expect_identical(counted(papers), counted(papers[2:1, ]))
  expect_identical(counted(papers)$women[1L], 2L)
})

test_that("an author written in two spellings is one author across the papers, under the most used (Codex review)", {
  papers <- data.frame(AU = c("Anna Berg;Bob Low", "ANNA BERG;Bob Low", "Bob Low;Anna Berg"), PY = 2020:2022,
                       gender = c("female;male", "female;male", "male;female"))
  long <- .ay_long(papers, ";", "test", years = FALSE)
  expect_identical(sort(unique(long$author)), c("Anna Berg", "Bob Low"))
  compared <- get_results(suppressMessages(author_positions(papers, gender = "compared")), "gender")
  expect_identical(compared$authors, c(1L, 1L))
  expect_identical(compared$papers, c(3L, 3L))
})

test_that("requests at once give the answers of requests one at a time", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  papers <- data.frame(AU = paste(sprintf("Given%s Family%d", letters[1:25], 1:25), collapse = ";"), PY = 2020)
  ask <- \(requests) with_test_cache({
    log <- new.env()
    httr2::local_mocked_responses(name_server(\(id) list(id = id, gender = if (id %% 2) "female" else "male", confidence = 0.97), log))
    people <- suppressMessages(gender_infer(papers, method = "ai", model = "llama3", url = "http://localhost:11434/v1",
                                            output = "authors", cache = FALSE, requests = requests))
    list(people = people, sent = length(log$requests))
  })
  one <- ask(1)
  several <- ask(3)
  expect_identical(one$sent, 3L)
  expect_identical(several$sent, 3L)
  expect_identical(several$people, one$people)
  expect_identical(sum(!is.na(one$people$gender)), 25L)
  expect_error(gender_infer(papers, method = "ai", model = "llama3", requests = 0), class = "scientometrics_bad_input")
})

test_that("a model whose answers are all kept is read from the cache, with no server and nothing sent", {
  cache_dir <- tempfile("cache")
  dir.create(cache_dir)
  local_mocked_bindings(.gd_cache_file = \() file.path(cache_dir, "author_gender_ai.rds"))
  saveRDS(data.frame(model = "browser-model", author = .rp_key(c("Birte Siim", "Drude Dahlerup")),
                     gender = c("female", "female"), probability = c(0.95, 0.9), stringsAsFactors = FALSE),
          file.path(cache_dir, "author_gender_ai.rds"))
  # Any request would go through .ai_route(); it must not be reached.
  local_mocked_bindings(.ai_route = \(...) stop("a server was looked for"))
  answers <- suppressMessages(.gd_ai(c("Birte Siim", "Drude Dahlerup"), "browser-model", NULL, NULL, NULL, TRUE))
  expect_identical(answers$gender, c("female", "female"))
  expect_equal(answers$probability, c(0.95, 0.9))
  # A name not kept needs the server, so the route is looked for.
  expect_error(suppressMessages(.gd_ai(c("Birte Siim", "Anna Berg"), "browser-model", NULL, NULL, NULL, TRUE)),
               "a server was looked for")
})
