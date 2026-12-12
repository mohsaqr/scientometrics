# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Eight papers. Gašević under three spellings (ID 1), one of them in initials that
# also fit Danijela (ID 7); Saqr in capitals and in initials (ID 2); López-Pernas
# with and without hyphen and accent (ID 4); Buckingham Shum in two word orders
# (ID 5); Molenaar with a letter lost (ID 6).
papers <- data_tidy(data.frame(
  authors = c("Gašević, Dragan; Saqr, Mohammed; Tedre, Matti", "Gasevic, Dragan; Saqr, Mohammed",
              "Gašević, Dragan; López-Pernas, Sonsoles", "Lopez Pernas, Sonsoles; Saqr, M.", "SAQR, MOHAMMED",
              "Shum, Simon Buckingham; Molenaar, Inge", "Buckingham Shum, Simon; Molenar, Inge; Gasevic, D.",
              "Gasevic, Danijela"),
  author_ids = c("1; 2; 3", "1; 2", "1; 4", "4; 2", "2", "5; 6", "5; 6; 1", "7"),
  year = 2017:2024, stringsAsFactors = FALSE))
quiet <- suppressMessages
# `merge` is text: an all-empty column comes back as logical NA.
# Read as the package reads a sheet: read.csv() alone does not pass over the byte-order mark in the C locale.
sheet_of <- function(expr_path) {
  sheet <- .rd_base_csv(expr_path, na.strings = character())
  sheet$merge[is.na(sheet$merge)] <- ""
  sheet
}

test_that("by default a name is one with or without its special characters, and is written without", {
  # Without identifiers in the data, so that the names alone are read.
  unidentified <- papers[setdiff(names(papers), "author_ids")]
  expect_message(cleaned <- author_clean(unidentified), "14 written forms are 12 names; 3 papers changed")
  expect_message(author_clean(unidentified), "differ only by capitals, spacing, accents\n?$")
  # Hand-read: the two spellings of Gasevic are one name, written plainly; so is Lopez-Pernas.
  expect_identical(cleaned$authors[1:3], c("Gasevic, Dragan; Saqr, Mohammed; Tedre, Matti", "Gasevic, Dragan; Saqr, Mohammed",
                                           "Gasevic, Dragan; Lopez-Pernas, Sonsoles"))
  expect_identical(cleaned$authors[5], "Saqr, Mohammed")
  expect_identical(cleaned$authors_original, papers$authors)
  expect_identical(class(cleaned), "data.frame")
  expect_identical(formals(author_clean)$include, "accents")
  expect_identical(formals(author_clean)$find, "all")
  # `conservative` merges capitals and spacing and changes no letter: only "SAQR, MOHAMMED" changes.
  expect_message(kept <- author_clean(papers, include = "conservative"), "14 written forms are 13 names; 1 papers changed")
  expect_identical(kept$authors[5], "Saqr, Mohammed")
  expect_identical(kept$authors[-5], papers$authors[-5])
})

test_that("a kind is merged only when it is included", {
  expect_identical(quiet(author_clean(papers, include = "accents"))$authors[2], "Gasevic, Dragan; Saqr, Mohammed")
  # A hyphen and an accent at once need both kinds: with accents alone the two spellings stay two.
  accented <- quiet(author_clean(papers, include = "accents"))
  expect_false(identical(sub(";.*$", "", accented$authors[4]), sub("^.*; ", "", accented$authors[3])))
  both <- quiet(author_clean(papers, include = c("hyphens", "accents")))
  expect_identical(sub(";.*$", "", both$authors[4]), sub("^.*; ", "", both$authors[3]))
})

test_that("a name in initials joins a spelled-out name only when one alone fits it", {
  expect_message(short <- author_clean(papers, include = "initials"),
                 "1 names in initials fit more than one spelled-out name and stay as written")
  # "Saqr, M." fits Saqr, Mohammed alone; "Gasevic, D." fits Dragan and Danijela.
  expect_identical(short$authors[4], "Lopez Pernas, Sonsoles; Saqr, Mohammed")
  expect_match(short$authors[7], "Gasevic, D.$")
  expect_identical(.au_spelled_out(c("Saqr, Mohammed", "Saqr, M.", "Saqr M", "Li, Xi")), c(TRUE, FALSE, FALSE, TRUE))
})

test_that("`ids` gives every Scopus author ID one name, the one most papers use", {
  expect_message(by_id <- author_clean(papers, include = "ids"), "5 Scopus author IDs written in more than one way")
  # Hand-read: ID 1 is Gašević, Dragan (2 papers) against Gasevic, Dragan and Gasevic, D. (1 each).
  expect_identical(by_id$authors[c(2, 7)], c("Gašević, Dragan; Saqr, Mohammed",
                                             "Buckingham Shum, Simon; Molenaar, Inge; Gašević, Dragan"))
  expect_identical(by_id$authors[8], "Gasevic, Danijela")
  expect_identical(by_id$authors_original, papers$authors)
  expect_error(author_clean(papers[c("id", "authors", "year")], include = "ids"), class = "scientometrics_bad_input")
  expect_error(author_clean(papers, ids = "scopus.csv"), class = "scientometrics_bad_input")
})

test_that("`decisions` writes the pairs left to decide and cleans all the same", {
  path <- tempfile(fileext = ".csv")
  expect_message(cleaned <- author_clean(papers, include = "conservative", decisions = path), "8 pairs to decide written to")
  expect_identical(cleaned$authors, quiet(author_clean(papers, include = "conservative"))$authors)
  sheet <- sheet_of(path)
  expect_identical(names(sheet), c("from", "to", "kind", "similarity", "papers", "papers_to", "shared_coauthors", "merge"))
  expect_true(all(sheet$merge == ""))
  row <- \(from, to) sheet[sheet$from == from & sheet$to == to, ]
  # Hand-read: Gasevic (1 paper) and Gašević (2) share the co-author Saqr; the folded names are identical.
  accent <- row("Gasevic, Dragan", "Gašević, Dragan")
  expect_identical(accent$kind, "accents, ids, edit")
  expect_equal(c(accent$similarity, accent$papers, accent$papers_to, accent$shared_coauthors), c(1, 1, 2, 1))
  # The pairs with co-authors in common come first.
  expect_identical(sheet$from[1], "Gasevic, Dragan")
  # A hyphen and an accent at once is no single kind: `combined`.
  expect_match(row("López-Pernas, Sonsoles", "Lopez Pernas, Sonsoles")$kind, "combined")
  # Two word orders of one compound name: nothing but the finder sees it.
  expect_match(row("Shum, Simon Buckingham", "Buckingham Shum, Simon")$kind, "word_order")
  # 1 edit in 13 letters: 1 - 1/13.
  expect_equal(row("Molenar, Inge", "Molenaar, Inge")$similarity, round(1 - 1 / 13, 3))
  # Initials: with each spelled-out name they fit, the name in initials in `from`; never Dragan with Danijela.
  expect_equal(nrow(row("Gasevic, D.", "Gasevic, Dragan")), 1L)
  expect_equal(nrow(row("Gasevic, D.", "Gasevic, Danijela")), 1L)
  expect_false(any(sheet$from == "Gasevic, Dragan" & sheet$to == "Gasevic, Danijela"))
  expect_false(any(sheet$from == "Gasevic, Danijela"))
  # A sheet that exists may hold answers and is never written over.
  expect_error(author_clean(papers, include = "conservative", decisions = path), class = "scientometrics_bad_input")
})

test_that("the answers of a sheet are applied by data_replace()", {
  path <- tempfile(fileext = ".csv")
  cleaned <- quiet(author_clean(papers, include = "conservative", decisions = path))
  sheet <- sheet_of(path)
  expect_identical(quiet(data_replace(cleaned, "authors", sheet))$authors, cleaned$authors)
  sheet$merge <- ifelse(sheet$to == "Gasevic, Danijela" | sheet$to == "Gasevic, Dragan", "no", "yes")
  merged <- quiet(data_replace(cleaned, "authors", sheet))
  expect_identical(merged$authors[c(2, 6)], c("Gašević, Dragan; Saqr, Mohammed", "Buckingham Shum, Simon; Molenaar, Inge"))
  # A value replaced by one that is itself replaced goes to the end of the chain.
  chain <- data.frame(from = c("Gasevic, D.", "Gasevic, Dragan"), to = c("Gasevic, Dragan", "Gašević, Dragan"))
  expect_match(quiet(data_replace(cleaned, "authors", chain))$authors[7], "Gašević, Dragan$")
})

test_that("`find` chooses the finders, `threshold` their strictness, and neither merges", {
  kinds_only <- tempfile(fileext = ".csv")
  cleaned <- quiet(author_clean(papers, include = "conservative", decisions = kinds_only, find = "none"))
  expect_identical(cleaned$authors, quiet(author_clean(papers, include = "conservative"))$authors)
  found <- unlist(strsplit(sheet_of(kinds_only)$kind, ", ", fixed = TRUE))
  expect_true(all(found %in% c("accents", "hyphens", "punctuation", "initials", "combined", "ids")))
  # With every kind included and one strict finder, nothing is left to propose.
  strict <- tempfile(fileext = ".csv")
  quiet(author_clean(papers, include = "all", decisions = strict, find = "edit", threshold = 0.99))
  expect_equal(nrow(sheet_of(strict)), 0L)
  expect_identical(.cd_find("all", c("spelling", "edit")), c("spelling", "edit"))
  expect_identical(.cd_find("none", c("spelling", "edit")), character())
  expect_identical(.cd_threshold(NULL), c(spelling = 0.7, edit = 0.9))
  expect_identical(.cd_threshold(0.8), c(spelling = 0.8, edit = 0.8))
})

test_that("the measures, on values worked by hand", {
  # MOLENAAR INGE to MOLENAR INGE: 1 edit in 13; CHEN LI to CHEN XI: 1 in 7.
  expect_equal(.cd_similarity(c("MOLENAAR INGE", "CHEN LI", "A"), c("MOLENAR INGE", "CHEN XI", "A")), c(12 / 13, 6 / 7, 1))
  expect_identical(.cd_fold(c("Gašević, Dragan", "Akç Apinar,  Gökhan")), c("GASEVIC DRAGAN", "AKC APINAR GOKHAN"))
  # A script that cannot be written in Latin letters is kept as it is.
  expect_identical(.cd_fold("李 明"), "李 明")
  pairs <- .cd_edit_pairs(c("MOLENAAR INGE", "MOLENAR INGE", "MOLINA A", "CHEN LI", "CHEN XI"), 0.9)
  expect_identical(c(pairs$a, pairs$b), c(1L, 2L))
  # Symmetry: the similarity of a pair does not depend on its order.
  expect_equal(.cd_similarity("MOLENAR INGE", "MOLENAAR INGE"), .cd_similarity("MOLENAAR INGE", "MOLENAR INGE"))
})

test_that("cleaning twice changes nothing, and the order of the papers does not matter", {
  once <- quiet(author_clean(papers, include = "all"))
  expect_identical(quiet(author_clean(once, include = "all"))$authors, once$authors)
  names_of <- \(data) sort(table(unlist(strsplit(data$authors, "; ", fixed = TRUE))))
  expect_identical(names_of(quiet(author_clean(papers[8:1, ], include = "all"))), names_of(once))
})

test_that("the cleaners refuse bad arguments by class", {
  expect_error(author_clean(papers, include = "typos"), class = "scientometrics_bad_input")
  expect_error(author_clean(papers, find = "soundex"), class = "scientometrics_bad_input")
  expect_error(author_clean(papers, find = c("none", "edit")), class = "scientometrics_bad_input")
  expect_error(author_clean(papers, threshold = 2), class = "scientometrics_bad_input")
  expect_error(author_clean(papers, min_papers = 0), class = "scientometrics_bad_input")
  expect_error(author_clean(papers, decisions = "sheet.txt"), class = "scientometrics_bad_input")
  expect_error(author_clean(data.frame(year = 2020)), class = "scientometrics_bad_input")
  expect_error(keyword_clean(papers, find = "soundex"), class = "scientometrics_bad_input")
  expect_error(institution_clean(papers, threshold = 0), class = "scientometrics_bad_input")
  expect_error(reference_clean(papers), class = "scientometrics_bad_input")
})

test_that("the four cleaners share their arguments", {
  shared <- c("data", "include", "decisions", "find", "threshold", "min_papers")
  expect_identical(names(formals(author_clean))[1:6], shared)
  expect_identical(names(formals(keyword_clean))[1:6], shared)
  expect_identical(names(formals(institution_clean))[1:6], shared)
  expect_identical(names(formals(reference_clean))[1:6], shared)
})

keyworded <- data_tidy(data.frame(
  keywords = c("MOOC; Chat-bots; Learning analytics", "moocs; Chatbot; learning analytic", "MOOC; NLP",
               "Moocs; chatbot; natural language processing"),
  year = 2020:2023, stringsAsFactors = FALSE))

test_that("keyword_clean() proposes the kinds it does not merge", {
  path <- tempfile(fileext = ".csv")
  cleaned <- quiet(keyword_clean(keyworded, decisions = path, min_papers = 1))
  expect_identical(cleaned$keywords, quiet(keyword_clean(keyworded))$keywords)
  expect_identical(cleaned$keywords[2], "MOOCS; CHATBOT; LEARNING ANALYTIC")
  sheet <- sheet_of(path)
  expect_identical(names(sheet), c("from", "to", "kind", "similarity", "papers", "papers_to", "merge"))
  row <- \(from) sheet[sheet$from == from, ]
  expect_match(row("MOOCS")$kind, "plurals")
  expect_identical(row("MOOCS")$to, "MOOC")
  expect_equal(c(row("MOOCS")$papers, row("MOOCS")$papers_to), c(2L, 2L))
  # A hyphen and a plural at once.
  expect_identical(row("CHAT-BOTS")$kind, "combined")
  expect_identical(row("NLP")$to, "NATURAL LANGUAGE PROCESSING")
  # An included kind is merged, so it is no longer proposed.
  merged <- tempfile(fileext = ".csv")
  plural <- quiet(keyword_clean(keyworded, include = "plurals", decisions = merged, min_papers = 1, find = "none"))
  expect_identical(plural$keywords[2], "MOOC; CHATBOT; LEARNING ANALYTIC")
  expect_identical(sheet_of(merged)$kind, "hyphens")
  # Only keywords in `min_papers` papers go to the sheet: MOOCS and MOOC, 2 papers each.
  frequent <- tempfile(fileext = ".csv")
  quiet(keyword_clean(keyworded, decisions = frequent, min_papers = 2))
  expect_identical(sheet_of(frequent)$from, "MOOCS")
})

test_that("institution_clean() says where each name of a pair is written from", {
  addressed <- data_tidy(data.frame(
    addresses = c("University of Eastern Finland, Joensuu, Finland",
                  "UNIVERSITY OF EASTERN FINLAND, Joensuu, Finland; Univ. of Oulu, Oulu, Finland",
                  "University of Oulu, Oulu, Finland; Universty of Oulu, Oulu, Finland"),
    year = 2021:2023, stringsAsFactors = FALSE))
  path <- tempfile(fileext = ".csv")
  cleaned <- quiet(institution_clean(addressed, decisions = path))
  expect_identical(cleaned$institutions[1:2], c("UNIVERSITY OF EASTERN FINLAND", "UNIVERSITY OF EASTERN FINLAND; UNIV. OF OULU"))
  sheet <- sheet_of(path)
  expect_identical(names(sheet), c("from", "to", "kind", "similarity", "papers", "papers_to", "countries", "countries_to",
                                   "merge"))
  typo <- sheet[sheet$from == "UNIVERSTY OF OULU", ]
  expect_identical(typo$to, "UNIVERSITY OF OULU")
  expect_identical(c(typo$countries, typo$countries_to), c("Finland", "Finland"))
  # 1 edit in 18 letters.
  expect_equal(typo$similarity, round(1 - 1 / 18, 3))
})

test_that("`remove` takes whole keywords out after the cleaning, and says what it did", {
  stocked <- data_tidy(data.frame(
    keywords = c("Learning analytics; MOOC", "learning  analytics", "Machine learning; Education", NA),
    keywords_plus = c("Students; MOOC", "education", NA, "x"),
    year = 2021:2024, stringsAsFactors = FALSE))
  expect_message(cleaned <- keyword_clean(stocked, remove = c("learning analytics", "LEARNING", "Education", "nothing")),
                 "2 of 4 values found; 3 entries removed from 3 papers; 1 papers left with none")
  expect_message(keyword_clean(stocked, remove = c("learning analytics", "LEARNING")), "not in keywords: LEARNING")
  # Hand-read: a whole keyword only (MACHINE LEARNING stays); a paper left with none gets NA.
  expect_identical(cleaned$keywords, c("MOOC", NA, "MACHINE LEARNING", NA))
  expect_identical(cleaned$keywords_original, stocked$keywords)
  expect_identical(cleaned$keywords_plus, stocked$keywords_plus)
  # Every column cleaned loses them; the values may come as the first column of a table.
  both <- quiet(keyword_clean(stocked, columns = c("keywords", "keywords_plus"),
                               remove = data.frame(word = c("education", "students"))))
  expect_identical(both$keywords_plus, c("MOOC", NA, NA, "X"))
  expect_identical(both$keywords[3], "MACHINE LEARNING")
  # Removing again removes nothing; without `remove` nothing is removed.
  expect_identical(quiet(keyword_clean(cleaned, remove = "learning analytics"))$keywords, cleaned$keywords)
  expect_identical(quiet(keyword_clean(stocked))$keywords[2], "LEARNING ANALYTICS")
  expect_null(formals(keyword_clean)$remove)
  expect_error(keyword_clean(stocked, remove = 1), class = "scientometrics_bad_input")
  expect_error(keyword_clean(stocked, remove = character()), class = "scientometrics_bad_input")
})

test_that("every person is written under the full name, given names first", {
  full <- .bb_full_names(c("Saqr, Mohammed; L\u00f3pez-Pernas, Sonsoles; Tedre", "Shum, Simon Buckingham; Buckingham Shum, Simon", NA,
                           "van der Aalst, Wil M. P.; Smith, Jr., John; UNESCO"))
  expect_identical(full[1], "Mohammed Saqr; Sonsoles L\u00f3pez-Pernas; Tedre")
  # Two ways of cutting one compound name are the same full name.
  expect_identical(full[2], "Simon Buckingham Shum; Simon Buckingham Shum")
  expect_true(is.na(full[3]))
  # A name with two commas and a name without any are left as written.
  expect_identical(full[4], "Wil M. P. van der Aalst; Smith, Jr., John; UNESCO")
  # Writing a full name again changes nothing.
  expect_identical(.bb_full_names(full[1]), full[1])
})

test_that("a name is read whichever way it is written", {
  written <- c("Mohammed Saqr", "Saqr, Mohammed", "Saqr M.", "M. Saqr", "Li Chen", "KIM J", "UNESCO", "Mohammed A. Saqr")
  expect_identical(.au_family(written), c("SAQR", "SAQR", "SAQR", "SAQR", "CHEN", "KIM", "UNESCO", "SAQR"))
  expect_identical(.au_given(written), c("MOHAMMED", "MOHAMMED", "M.", "M.", "LI", "J", "", "MOHAMMED A."))
  # The short form of Scopus is told from a full name by its capitals: "Saqr M." against "Li Chen".
  expect_identical(.au_short_form(written), c(FALSE, FALSE, TRUE, FALSE, FALSE, TRUE, FALSE, FALSE))
  expect_identical(.au_spelled_out(written), c(TRUE, TRUE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE))
  # The same person in four forms has one key by initials.
  expect_identical(unique(.au_variant_key(written[1:4], "initials")), "SAQR M")
  # Full names are cleaned as the names with a comma are.
  named <- data_tidy(data.frame(authors = c("Dragan Ga\u0161evi\u0107; Mohammed Saqr", "Dragan Gasevic; M. Saqr",
                                         "Danijela Gasevic; D. Gasevic"), year = 2020:2022))
  cleaned <- quiet(author_clean(named, include = c("accents", "initials")))
  # The name is written without its special characters; "D. Gasevic" fits two people and stays.
  expect_identical(cleaned$authors, c("Dragan Gasevic; Mohammed Saqr", "Dragan Gasevic; Mohammed Saqr",
                                      "Danijela Gasevic; D. Gasevic"))
})

test_that("names are written without their special characters, and nothing else is touched", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  plain <- .bb_plain_names(c("Dragan Ga\u0161evi\u0107", "Sonsoles L\u00f3pez-Pernas", "G\u00f6khan Ak\u00e7ap\u0131nar",
                             "S\u00f8ren \u00d8rsted", "Pawe\u0142 \u0141ukasz", "J\u00fcrgen Wei\u00df", "Niamh O'Brien",
                             "Se\u00e1n O'S\u00edoch\u00e1in", "Mihai Dasc\u01celu", "Plain Name", NA))
  expect_identical(plain, c("Dragan Gasevic", "Sonsoles Lopez-Pernas", "Gokhan Akcapinar", "Soren Orsted", "Pawel Lukasz",
                            "Jurgen Weiss", "Niamh O'Brien", "Sean O'Siochain", "Mihai Dascalu", "Plain Name", NA))
  # An accent written as a mark of its own after the letter goes the same way.
  expect_identical(.bb_plain_names("Ipin\u0303a"), "Ipina")
  # A script with no plain letters is left as it is, and so is a letter of it inside a Latin name.
  expect_identical(.bb_plain_names("\u674e \u660e"), "\u674e \u660e")
  expect_identical(.bb_plain_names("Gulnara \u0412. Khalykova"), "Gulnara \u0412. Khalykova")
  # Writing a plain name again changes nothing.
  expect_identical(.bb_plain_names(plain), plain)
})

# ---- small sets counted by hand -------------------------------------------------------

three_papers <- data_tidy(data.frame(
  authors = c("Gašević, Dragan; Saqr, Mohammed", "Gasevic, Dragan; SAQR, Mohammed",
              "Gašević, Dragan; Saqr, M.", NA),
  year = 2021:2024, stringsAsFactors = FALSE))

test_that("author_clean() on four papers, counted by hand", {
  # Five written forms: Gašević, Gasevic, Saqr Mohammed, SAQR Mohammed, Saqr M. By default the accents and the
  # capitals are set aside: three names. Papers 1 to 3 change, the paper without authors stays NA.
  expect_message(cleaned <- author_clean(three_papers), "5 written forms are 3 names; 3 papers changed")
  expect_identical(cleaned$authors, c("Gasevic, Dragan; Saqr, Mohammed", "Gasevic, Dragan; Saqr, Mohammed",
                                      "Gasevic, Dragan; Saqr, M.", NA))
  expect_identical(quiet(author_clean(three_papers[1, ]))$authors, "Gasevic, Dragan; Saqr, Mohammed")
  # The one pair left: Saqr, M. against Saqr, Mohammed. SAQR M to SAQR MOHAMMED is 7 edits in 13 letters,
  # and the two share one co-author, Gasevic, Dragan.
  path <- tempfile(fileext = ".csv")
  quiet(author_clean(three_papers, decisions = path))
  sheet <- sheet_of(path)
  expect_identical(c(sheet$from, sheet$to, sheet$kind), c("Saqr, M.", "Saqr, Mohammed", "initials"))
  expect_equal(c(sheet$similarity, sheet$papers, sheet$papers_to, sheet$shared_coauthors),
               c(round(1 - 7 / 13, 3), 1, 2, 1))
  # Invariant: the papers in reverse order get the same names.
  expect_identical(quiet(author_clean(three_papers[4:1, ]))$authors, rev(cleaned$authors))
})

addressed_four <- data_tidy(data.frame(
  addresses = c("Department of Computing, University of Turku, Turku, Finland",
                "UNIVERSITY OF TURKU, Turku, Finland; University of Oulu, Oulu, Finland",
                "The University of Oulu, Oulu, Finland", NA),
  year = 2020:2023, stringsAsFactors = FALSE))

test_that("institution_clean() on four papers, counted by hand, in any order", {
  # The department is not the institution; capitals are one name; "The University of Oulu" and
  # "University of Oulu" are one paper each and written from Finland: the form without the article.
  expect_message(cleaned <- institution_clean(addressed_four), "2 institutions in 3 of 4 papers")
  expect_identical(cleaned$institutions, c("UNIVERSITY OF TURKU", "UNIVERSITY OF TURKU; UNIVERSITY OF OULU",
                                           "UNIVERSITY OF OULU", NA))
  # Invariant: the papers in reverse order get the same institutions.
  expect_identical(quiet(institution_clean(addressed_four[4:1, ]))$institutions, rev(cleaned$institutions))
  expect_error(institution_clean(addressed_four, affiliations = "nowhere"), class = "scientometrics_bad_input")
})

test_that("keyword_clean() on four papers, counted by hand, in any order and twice", {
  # Ten written forms (MOOC, Chat-bots, Learning analytics, moocs, Chatbot, learning analytic, NLP, Moocs,
  # chatbot, natural language processing); with capitals set aside, eight keywords. Paper 3 is written as it
  # will be and does not change.
  expect_message(cleaned <- keyword_clean(keyworded), "8 keywords from 10 written forms, 3 papers changed")
  expect_identical(cleaned$keywords[3], keyworded$keywords[3])
  # Invariants: the order of the papers, a second run and the order of `include` change nothing.
  expect_identical(quiet(keyword_clean(keyworded[4:1, ]))$keywords, rev(cleaned$keywords))
  expect_identical(quiet(keyword_clean(cleaned))$keywords, cleaned$keywords)
  expect_identical(quiet(keyword_clean(keyworded, include = c("plurals", "hyphens")))$keywords,
                   quiet(keyword_clean(keyworded, include = c("hyphens", "plurals")))$keywords)
  expect_error(keyword_clean(keyworded, columns = "nowhere"), class = "scientometrics_bad_input")
})

test_that("identifiers are used when the data has them and `include` is left at its default", {
  # Hand-read: ID 1 is written three ways; with the default it takes the name of most papers, as with "ids".
  expect_message(by_default <- author_clean(papers), "Scopus author IDs written in more than one way")
  expect_identical(by_default$authors[c(2, 7)], quiet(author_clean(papers, include = c("accents", "ids")))$authors[c(2, 7)])
  # `include` given without "ids" leaves the identifiers unused, and data without identifiers says nothing of them.
  expect_no_message(author_clean(papers, include = "accents"), message = "ids:")
  expect_no_message(author_clean(papers[c("id", "authors", "year")]), message = "ids:")
})

test_that("an ORCID of Web of Science joins the spellings of the one author its name fits", {
  wos <- data_tidy(data.frame(
    authors = c("Dragan Gasevic; Mohammed Saqr", "D. Gasevic; Mohammed Saqr", "Dragan Gasevic; Danijela Gasevic",
                "Dragan Gasevic; Sonsoles Lopez-Pernas", "S. Lopez-Pernas; Mohammed Saqr"),
    orcids = c("Gasevic, Dragan/0000-0001-0000-0001; Saqr, Mohammed/0000-0002-0000-0002",
               "Saqr, Mohammed/0000-0002-0000-0002; Gasevic, Dragan/0000-0001-0000-0001",
               "Gasevic, Dragan/0000-0001-0000-0001",
               "Lopes-Pernas, Sonsoles/0000-0003-0000-0003; Gasevic, Dragan/0000-0001-0000-0001",
               "Lopez-Pernas, Sonsoles/0000-0003-0000-0003; Sacr, Mohamed/0000-0002-0000-0002"),
    year = 2020:2024, stringsAsFactors = FALSE))
  expect_message(joined <- author_clean(wos, include = "ids"), "1 ORCIDs written in more than one way")
  # The ORCID is not in the order of the byline: paper 2 has it second and its author first.
  expect_identical(joined$authors[2], "Dragan Gasevic; Mohammed Saqr")
  # In paper 3 the family name fits two authors: the ORCID is not used, and nobody is renamed.
  expect_identical(joined$authors[3], wos$authors[3])
  # A name of the ORCID record that fits no author (paper 4 "Lopes", paper 5 "Sacr") is not used.
  expect_identical(joined$authors[4:5], wos$authors[4:5])
  expect_message(author_clean(wos, include = "ids"), "ORCIDs not used")
  # By default too, and the order of the papers does not change the names.
  expect_identical(quiet(author_clean(wos))$authors[2], "Dragan Gasevic; Mohammed Saqr")
  expect_identical(quiet(author_clean(wos[5:1, ], include = "ids"))$authors[4], "Dragan Gasevic; Mohammed Saqr")
  expect_identical(joined$authors_original, wos$authors)
})

test_that("an identifier renames the author at its own place, and never another author", {
  # Two authors of one paper written alike, under two identifiers: each takes the name of its own identifier.
  alike <- data.frame(authors = c("Same; Same", "Zeta", "Zeta", "Alpha", "Alpha"),
                      author_ids = c("11;22", "11", "11", "22", "22"), stringsAsFactors = FALSE)
  expect_identical(quiet(author_clean(alike))$authors[1], "Zeta; Alpha")
  expect_identical(quiet(author_clean(transform(alike, authors = factor(authors))))$authors[1], "Zeta; Alpha")
  # The same number in two databases is two authors.
  two <- data.frame(authors = c("Alfa", "Alfa", "Zulu", "Zulu", "Zulu"), author_ids = rep("111", 5),
                    database = c("Scopus", "Scopus", "Lens", "Lens", "Lens"), stringsAsFactors = FALSE)
  expect_identical(quiet(author_clean(two))$authors, two$authors)
  # The family name of an ORCID is not looked for in a given name: "John, Ada" is not John Smith.
  given <- data.frame(authors = c("Ada Jones; John Smith", "Ada John", "Ada John"),
                      orcids = rep("John, Ada/0000-0002-1825-0097", 3), stringsAsFactors = FALSE)
  expect_identical(quiet(author_clean(given))$authors, given$authors)
  # A column of identifiers that is empty leaves the ORCIDs to be read.
  expect_identical(quiet(author_clean(transform(given, author_ids = NA_character_)))$authors, given$authors)
  # "Family, Given" on the byline is read as well, and the given names must start alike.
  inverted <- data.frame(authors = c("Gasevic, Dragan; Gasevic, Nina", "Gasevic, D.; Saqr, Mohammed", "Gasevic, Dragan"),
                         orcids = c("Gasevic, Dragan/0000-0001-0000-0001", "Gasevic, Dragan/0000-0001-0000-0001",
                                    "Gasevic, Dragan/0000-0001-0000-0001"), stringsAsFactors = FALSE)
  expect_identical(quiet(author_clean(inverted, include = "ids"))$authors[2], "Gasevic, Dragan; Saqr, Mohammed")
  expect_identical(quiet(author_clean(inverted, include = "ids"))$authors[1], inverted$authors[1])
})
