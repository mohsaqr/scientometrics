# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

papers <- data_tidy(data.frame(
  DE = c("MOOC;Chatbots;Learning Analytics;na\u00efve Bayes", "MOOCs;Chatbot;learning  analytics;Naive Bayes",
         "Case Studies;Chat-bot;#AI;Voice assistant(s)", "Case study;Chat bot;AI.;Voice Assistants"),
  PY = 2020:2023, stringsAsFactors = FALSE))
cleaned <- \(...) suppressMessages(keyword_clean(papers, ...))$keywords
distinct <- \(...) length(unique(trimws(unlist(strsplit(cleaned(...), ";", fixed = TRUE)))))

test_that("the default is conservative: only capitals and spacing are the same keyword", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  # Hand-written: 16 written forms; "Learning Analytics" and "learning  analytics" are one, nothing else.
  expect_identical(cleaned(), c("MOOC; CHATBOTS; LEARNING ANALYTICS; NA\u00cfVE BAYES",
                                "MOOCS; CHATBOT; LEARNING ANALYTICS; NAIVE BAYES",
                                "CASE STUDIES; CHAT-BOT; #AI; VOICE ASSISTANT(S)",
                                "CASE STUDY; CHAT BOT; AI.; VOICE ASSISTANTS"))
  expect_equal(distinct(), 15L)
  expect_identical(cleaned(include = "conservative"), cleaned())
  # Capitals and spacing are always one keyword and are not said; only what was asked for besides is.
  expect_false(any(grepl("differ only by", testthat::capture_messages(keyword_clean(papers)))))
})

test_that("each kind of `include` merges its own variants and no other", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  # Plurals: MOOC/MOOCs, Chatbot/Chatbots, Case study/Case studies. Three fewer.
  expect_equal(distinct(include = "plurals"), 12L)
  expect_identical(cleaned(include = "plurals")[1:2], c("MOOC; CHATBOT; LEARNING ANALYTICS; NA\u00cfVE BAYES",
                                                     "MOOC; CHATBOT; LEARNING ANALYTICS; NAIVE BAYES"))
  # Accents: naive Bayes. One fewer.
  expect_equal(distinct(include = "accents"), 14L)
  # Hyphens: Chat-bot, Chat bot and Chatbot; Chatbots stays a plural. Two fewer.
  expect_equal(distinct(include = "hyphens"), 13L)
  # Punctuation: #AI and AI. One fewer; brackets are a kind of their own and stay.
  expect_equal(distinct(include = "punctuation"), 14L)
  expect_true(grepl("VOICE ASSISTANT(S)", cleaned(include = "punctuation")[3], fixed = TRUE))
  # Brackets: "Voice assistant(s)" loses its marker; it joins "Voice Assistants" only with plurals.
  expect_true(grepl("VOICE ASSISTANT$", cleaned(include = "brackets")[3]))
  expect_true(grepl("VOICE ASSISTANTS$", cleaned(include = "brackets")[4]))
  # Everything: 7 keywords, as before the default became conservative.
  expect_equal(distinct(include = "all"), 7L)
  expect_identical(cleaned(include = "all"), cleaned(include = c("punctuation", "hyphens", "accents", "plurals", "brackets")))
  expect_message(keyword_clean(papers, include = c("hyphens", "plurals")), "differ only by hyphens, plurals are one keyword")
})

test_that("a kind that was not asked for never merges", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  # Invariant: asking for more kinds can only give fewer or as many keywords.
  expect_lte(distinct(include = c("plurals", "hyphens")), distinct(include = "plurals"))
  expect_lte(distinct(include = "all"), distinct(include = c("plurals", "hyphens")))
  # Hyphens alone does not touch punctuation, brackets or accents.
  hyphens <- cleaned(include = "hyphens")
  expect_true(grepl("#AI", hyphens[3], fixed = TRUE) && grepl("AI.", hyphens[4], fixed = TRUE))
  expect_true(grepl("VOICE ASSISTANT(S)", hyphens[3], fixed = TRUE))
  expect_true(grepl("NA\u00cfVE", hyphens[1], fixed = TRUE))
})

test_that("`include` is checked, and the choice does not leak into the next call", {
  expect_error(keyword_clean(papers, include = "typos"), class = "scientometrics_bad_input")
  expect_error(keyword_clean(papers, include = character()), class = "scientometrics_bad_input")
  invisible(cleaned(include = "all"))
  expect_equal(distinct(), 15L)
  expect_identical(.kw_state$same, character())
})

test_that("`include = \"all\"` is every kind named, and leaves seven keywords counted by hand", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  every <- cleaned(include = "all")
  expect_identical(every, cleaned(include = c("punctuation", "hyphens", "accents", "plurals", "brackets")))
  # Hand-read: MOOC, CHATBOT, LEARNING ANALYTICS, NAIVE BAYES, CASE STUDY, AI, VOICE ASSISTANT.
  expect_equal(distinct(include = "all"), 7L)
  expect_identical(every[3:4], rep("CASE STUDY; CHATBOT; AI; VOICE ASSISTANT", 2L))
  # "conservative" beside a kind adds nothing to it.
  expect_identical(cleaned(include = c("conservative", "plurals")), cleaned(include = "plurals"))
  expect_error(keyword_clean(papers, include = NA_character_), class = "scientometrics_bad_input")
})
