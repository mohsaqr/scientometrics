# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

search_papers <- function() {
  data.frame(
    TI = c("Predicting dropout in MOOCs", "Dashboards for teachers", "Retention and learning analytics",
           "Predictive models of grades", "The art of the article"),
    AB = c("We predict who leaves a course.", "A dashboard study.", "Students who stay.",
           "Grades from clickstream data.", NA),
    DE = c("DROPOUT; MOOC", "DASHBOARD", "RETENTION", "PREDICTION", "WRITING"),
    ID = c("ONLINE COURSES", "TEACHERS", "HIGHER EDUCATION", "DROPOUT", NA),
    PY = 2019:2023, stringsAsFactors = FALSE)
}
# The years of the papers kept, as numbers, to tell the papers apart.
years_of <- function(papers) as.numeric(papers$year)
found <- function(...) years_of(suppressMessages(data_subset(search_papers(), ...)))

test_that("data_subset() keeps the papers that hold any term, every term of `include`, and none of `remove`", {
  expect_identical(found("dropout"), c(2019, 2022))
  expect_identical(found(c("dropout", "retention")), c(2019, 2021, 2022))
  expect_identical(found(include = c("dropout", "predict*")), c(2019, 2022))
  expect_identical(found("predict*", remove = "mooc*"), 2022)
  expect_identical(found("dropout", include = "grades"), 2022)
  # A phrase, with any white space between its words; capitals are overlooked.
  expect_identical(found("Learning   Analytics"), 2021)
})

test_that("data_subset() matches whole words unless told otherwise, and reads `*` as any run of letters", {
  expect_identical(found("art"), 2023)
  expect_identical(found("art", whole = FALSE), 2023)
  expect_identical(found("dashboard"), 2020)
  expect_identical(found("dashboard*", fields = "title"), 2020)
  expect_identical(found("*board*"), 2020)
  special <- data.frame(TI = c("C++ (advanced) [notes]", "state-of-the-art", "\u00c9l\u00e8ves et d\u00e9crochage"), PY = 2020:2022)
  expect_identical(years_of(suppressMessages(data_subset(special, "c++ (advanced)"))), 2020)
  expect_identical(years_of(suppressMessages(data_subset(special, "art"))), 2021)
  expect_identical(years_of(suppressMessages(data_subset(special, "\u00e9l\u00e8ves"))), 2022)
  # A letter with an accent is a letter: "l" alone is not a whole word of "\u00c9l\u00e8ves".
  expect_error(suppressMessages(data_subset(special, "l")), class = "scientometrics_bad_input")
})

test_that("the terms of data_subset() are read by the shortcuts of a Scopus search", {
  # Singular and plural, either way.
  expect_identical(found("dashboards", fields = "abstract"), 2020)
  expect_identical(found("mooc", fields = "title"), 2019)
  # A question mark is one letter; braces take the phrase as written; quotes are a phrase.
  expect_identical(found("pr?dict*"), c(2019, 2022))
  expect_identical(found("{dashboards for}"), 2020)
  expect_error(found("{dashboard for}"), class = "scientometrics_bad_input")
  expect_identical(found("\"learning analytics\""), 2021)
  # Punctuation between the words of a phrase is overlooked.
  hyphen <- data.frame(TI = c("Self-regulated learning", "Regulated self"), PY = 2020:2021)
  expect_identical(years_of(suppressMessages(data_subset(hyphen, "self regulated"))), 2020)
  # Proximity inside a term, and with the other terms.
  expect_identical(found("models W/2 grades", fields = "title"), 2022)
  expect_identical(found(c("models PRE/2 grades", "dashboard"), fields = "title"), c(2020, 2022))
  # The plain arguments and the query give the same papers.
  expect_identical(found(c("dropout", "retention"), include = "predict*", remove = "mooc"),
                   years_of(suppressMessages(data_subset(search_papers(),
                                                query = "(dropout OR retention) AND predict* AND NOT mooc"))))
})

test_that("data_subset() searches the fields asked for and gives the same papers as a search term by term", {
  expect_identical(found("dropout", fields = "keywords_plus"), 2022)
  expect_identical(found("dropout", fields = c("title", "abstract")), 2019)
  # The source and the authors are searched when asked for, not by default.
  with_source <- cbind(search_papers(), SO = c("Computers and Education", "Journal of Learning Analytics",
                                               "Internet and Higher Education", "Computers in Human Behavior",
                                               "Written Communication"),
                       AU = c("KIM J", "LEE A", "KIM J; CHO M", "PARK S", "LEE A"))
  expect_error(suppressMessages(data_subset(with_source, "computers")), class = "scientometrics_bad_input")
  expect_identical(years_of(suppressMessages(data_subset(with_source, "computers", fields = "source"))), c(2019, 2022))
  expect_identical(years_of(suppressMessages(data_subset(with_source, "analytics", fields = c("title", "source")))),
                   c(2020, 2021))
  expect_identical(years_of(suppressMessages(data_subset(with_source, "kim", fields = "authors"))), c(2019, 2021))
  placed <- cbind(search_papers(), C1 = c("Univ Oslo, Norway", "Univ Turku, Finland", "Univ Oslo, Norway; KTH, Sweden",
                                          NA, "Univ Seoul, Korea"),
                  AU_CO = c("NORWAY", "FINLAND", "NORWAY; SWEDEN", NA, "KOREA"))
  expect_identical(years_of(suppressMessages(data_subset(placed, "univ oslo", fields = "affiliation"))), c(2019, 2021))
  expect_identical(years_of(suppressMessages(data_subset(placed, "sweden", fields = "country"))), 2021)
  # Accents are overlooked, in the data and in the term.
  named <- data.frame(AU = c("Ga\u0161evi\u0107 D", "LOPEZ-PERNAS S", "M\u00fcller K"), TI = c("a", "b", "c"), PY = 2020:2022)
  expect_identical(years_of(suppressMessages(data_subset(named, "gasevic", fields = "authors"))), 2020)
  expect_identical(years_of(suppressMessages(data_subset(named, "l\u00f3pez-pernas", fields = "authors"))), 2021)
  expect_identical(years_of(suppressMessages(data_subset(named, "muller", fields = "authors"))), 2022)
  expect_identical(years_of(suppressMessages(data_subset(named, query = "AUTH(ga\u0161evi\u0107 OR m\u00fcller)"))), c(2020, 2022))
  terms <- c("dropout", "retention", "dashboard")
  one_by_one <- sort(unique(unlist(lapply(terms, found))))
  expect_identical(found(terms), one_by_one)
  # The order of the terms does not change the papers kept.
  expect_identical(found(rev(terms)), found(terms))
  expect_identical(found(include = c("predict*", "dropout")), found(include = c("dropout", "predict*")))
  expect_message(data_subset(search_papers(), terms), "4 of 5 papers kept")
})

test_that("data_subset() refuses bad input by class", {
  refused <- function(...) expect_error(suppressMessages(data_subset(...)), class = "scientometrics_bad_input")
  refused(search_papers())
  refused(search_papers(), "")
  refused(search_papers(), NA_character_)
  refused(search_papers(), 3)
  refused(search_papers(), "dropout", fields = "references")
  refused(search_papers(), "kim", fields = "authors")
  refused(search_papers(), "dropout", whole = "yes")
  refused(search_papers(), "nowhere")
  refused(data.frame(TI = "A title", PY = 2020), "title", fields = "abstract")
  refused(1, "dropout")
})

queried <- function(query, ...) years_of(suppressMessages(data_subset(search_papers(), query = query, ...)))

test_that("a query written as in Scopus is read with its operators, in the order of Scopus", {
  expect_identical(queried("dropout"), c(2019, 2022))
  expect_identical(queried("dropout OR retention"), c(2019, 2021, 2022))
  expect_identical(queried("dropout AND predict*"), c(2019, 2022))
  expect_identical(queried("dropout predict*"), c(2019, 2022))
  expect_identical(queried("predict* AND NOT mooc"), 2022)
  # OR is read before AND: dashboard OR (retention ...) is not what is asked.
  expect_identical(queried("dashboard OR retention AND teachers"), 2020)
  expect_identical(queried("dashboard OR (retention AND teachers)"), 2020)
  expect_identical(queried("(dashboard AND teachers) OR retention"), c(2020, 2021))
  expect_identical(queried("dashboard AND teachers OR retention"), 2020)
  # AND NOT is read last, and takes everything to its right that AND joins.
  expect_identical(queried("predict* AND NOT mooc AND dropout"), 2022)
  # The same papers as the plain arguments give.
  plain <- years_of(suppressMessages(data_subset(search_papers(), c("dropout", "retention"), remove = "mooc*")))
  expect_identical(queried("(dropout OR retention) AND NOT mooc*"), plain)
})

test_that("a query reads field codes, phrases, wildcards, proximity and years", {
  expect_identical(queried("TITLE(dropout)"), 2019)
  expect_identical(queried("INDEXTERMS(dropout)"), 2022)
  expect_identical(queried("KEY(dropout)"), c(2019, 2022))
  expect_error(queried("TITLE-ABS-KEY(dashboard) AND NOT ABS(study)"), class = "scientometrics_bad_input")
  expect_identical(queried("title-abs-key(dashboard)"), 2020)
  # A word finds its plural and its singular; braces take the phrase as written.
  expect_identical(queried("TITLE(mooc)"), 2019)
  expect_identical(queried("TITLE(dashboards)"), 2020)
  expect_identical(queried("ABS(dashboards)"), 2020)
  expect_identical(queried("TITLE({dashboards for})"), 2020)
  expect_error(queried("TITLE({dashboard for})"), class = "scientometrics_bad_input")
  expect_identical(queried("\"learning   analytics\""), 2021)
  expect_identical(queried("pr?dict*"), c(2019, 2022))
  # Within two words, in any order; and in the order written.
  expect_identical(queried("TITLE(models W/2 grades)"), 2022)
  expect_identical(queried("TITLE(grades W/2 models)"), 2022)
  expect_identical(queried("TITLE(models PRE/2 grades)"), 2022)
  expect_error(queried("TITLE(grades PRE/2 models)"), class = "scientometrics_bad_input")
  expect_error(queried("TITLE(predictive W/0 grades)"), class = "scientometrics_bad_input")
  expect_identical(queried("predict* AND PUBYEAR > 2020"), 2022)
  expect_identical(queried("predict* AND PUBYEAR BEF 2020"), 2019)
  expect_identical(queried("PUBYEAR = 2021"), 2021)
  # A bare term is searched in `fields`.
  expect_identical(queried("dropout", fields = "keywords_plus"), 2022)
})

test_that("a query that cannot be read is refused by class", {
  refused <- function(query, ...) expect_error(queried(query, ...), class = "scientometrics_bad_input")
  refused("TITLE(dropout")
  refused("dropout AND")
  refused("\"unclosed")
  refused("PUBYEAR > soon")
  refused("(dropout AND mooc) W/2 predict*")
  refused("nowhere")
  refused("")
  expect_error(data_subset(search_papers(), "dropout", query = "dropout"), class = "scientometrics_bad_input")
})

titles <- function(...) data.frame(TI = c(...), PY = 2000L + seq_along(c(...)), stringsAsFactors = FALSE)
rows_of <- function(papers, ...) years_of(suppressMessages(data_subset(papers, ...))) - 2000

test_that("a word finds its singular and its plural, and no other spelling", {
  expect_identical(rows_of(titles("analysis", "analyses", "analysises", "analyse"), "analysis"), c(1, 2))
  expect_identical(rows_of(titles("analysis", "analyses", "analyse"), "analyses"), c(1, 2))
  expect_identical(rows_of(titles("bus", "buses", "buss", "buse"), "bus"), c(1, 2))
  expect_identical(rows_of(titles("class", "classes", "classs", "classe"), "class"), c(1, 2))
  expect_identical(rows_of(titles("process", "processes", "processe"), "processes"), c(1, 2))
  expect_identical(rows_of(titles("news", "new", "newes"), "news"), 1)
  expect_identical(rows_of(titles("news", "new", "news item"), "new"), 2)
  expect_identical(rows_of(titles("series", "sery", "serieses"), "series"), 1)
  expect_identical(rows_of(titles("cat", "cats", "cates"), "cats"), c(1, 2))
  expect_identical(rows_of(titles("fly", "flies", "flys"), "fly"), c(1, 2))
  expect_identical(rows_of(titles("study", "studies", "studys"), "studies"), c(1, 2))
  expect_identical(rows_of(titles("dog", "dogs", "doges"), "dog"), c(1, 2))
  expect_identical(rows_of(titles("axis", "axes", "axises"), "axis"), c(1, 2))
  expect_identical(rows_of(titles("woman", "women", "womans"), "women"), c(1, 2))
  # The same forms in a query and inside a phrase.
  expect_identical(rows_of(titles("analysis", "analyses", "analysises"), query = "TITLE(analysis)"), c(1, 2))
  expect_identical(rows_of(titles("case study", "case studies", "cases study"), "case study"), c(1, 2, 3))
})

test_that("accents, apostrophes and encodings do not decide what is found", {
  skip_if_not(l10n_info()[["UTF-8"]], "letters with an accent have no capitals in the C locale of Linux")
  expect_identical(rows_of(titles("caf\u00e9 \U0001F642"), "cafe"), 1)
  expect_identical(rows_of(titles("caf\u00e9 \u041c\u043e\u0441\u043a\u0432\u0430"), "cafe"), 1)
  expect_identical(rows_of(titles("caf\u00e9?"), "cafe"), 1)
  expect_identical(rows_of(titles("e\u0301cole"), "ecole"), 1)
  expect_identical(rows_of(titles("O'Brien", "O\u2019Brien"), "o'brien"), c(1, 2))
  expect_identical(rows_of(titles("O'Brien caf\u00e9"), "{O'Brien cafe}"), 1)
  expect_identical(rows_of(titles("Stra\u00dfe"), "strasse"), 1)
  # Another script is searched as it is written.
  expect_identical(rows_of(titles("\u041c\u043e\u0441\u043a\u0432\u0430 \u0433\u043e\u0440\u043e\u0434", "\u5b66\u4e60 \u5206\u6790"), "\u043c\u043e\u0441\u043a\u0432\u0430"), 1)
  # Text that is not valid UTF-8: read as Latin-1 in the data, refused in a term.
  latin <- rawToChar(as.raw(c(0x63, 0x61, 0x66, 0xe9)))
  expect_identical(rows_of(titles("alpha", latin), "cafe"), 2)
  broken <- rawToChar(as.raw(255L))
  Encoding(broken) <- "UTF-8"
  expect_error(suppressMessages(data_subset(titles("alpha"), broken)), class = "scientometrics_bad_input")
  expect_error(suppressMessages(data_subset(titles("alpha"), query = broken)), class = "scientometrics_bad_input")
  expect_identical(rows_of(titles(broken, "alpha"), "alpha"), 2)
})

test_that("wildcards, braces and proximity are read strictly", {
  expect_identical(rows_of(titles("woman", "women", "wom3n"), "wom?n"), c(1, 2))
  refused <- function(...) expect_error(suppressMessages(data_subset(...)), class = "scientometrics_bad_input")
  refused(titles("alpha"), "*")
  refused(titles("alpha"), "?")
  refused(titles("alpha"), "...")
  refused(titles("alpha"), "{alpha")
  refused(titles("alpha"), "\"alpha")
  refused(titles("", "!"), "{}")
  refused(titles("alpha"), query = "{alpha")
  refused(titles("alpha"), query = "alpha}")
  refused(titles("", "!"), query = "{ }")
  # An exact phrase keeps its spacing and may hold a quotation mark or an operator.
  expect_identical(rows_of(titles("alpha beta", "alpha  beta"), "{alpha beta}"), 1)
  expect_identical(rows_of(titles("a \" b"), query = "{a \" b}"), 1)
  expect_identical(rows_of(titles("x w/3 y", "x y"), "{x W/3 y}"), 1)
  # A phrase on either side of W/n in a plain term; a number is not an operator when a letter follows it.
  expect_identical(rows_of(titles("alpha beta gamma"), "alpha beta W/0 gamma"), 1)
  expect_identical(rows_of(titles("alpha beta gamma"), "alpha W/0 beta gamma"), 1)
  expect_identical(rows_of(titles("w 3d"), query = "W/3d"), 1)
  refused(titles("alpha beta gamma"), "alpha W/0 beta W/0 gamma")
  refused(titles("alpha beta"), query = "alpha W/65536 beta")
  field_apart <- data.frame(TI = c("alpha beta", "alpha"), AB = c("other", "beta"), PY = 2001:2002)
  refused(field_apart, query = "TITLE(alpha) PRE/0 ABS(beta)")
})

test_that("a large or deep search runs or is refused by class, never with an error of the engine", {
  many <- c("alpha", sprintf("zxq%04d*", 1:1999))
  expect_identical(rows_of(titles("alpha", "beta"), many), 1)
  expect_identical(rows_of(titles("alpha", "beta"), query = paste(many, collapse = " OR ")), 1)
  long <- paste(c("alpha", sprintf("verylongsyntheticsearchtoken%05d*", 1:999)), collapse = " OR ")
  expect_identical(rows_of(titles("alpha", "beta"), query = long), 1)
  deep <- paste0(strrep("(", 800), "alpha", strrep(")", 800))
  expect_error(suppressMessages(data_subset(titles("alpha"), query = deep)), class = "scientometrics_bad_input")
  expect_identical(rows_of(titles("alpha"), query = paste0(strrep("(", 40), "alpha", strrep(")", 40))), 1)
})

test_that("field codes, fields and years are checked", {
  refused <- function(...) expect_error(suppressMessages(data_subset(...)), class = "scientometrics_bad_input")
  refused(titles("foo alpha"), query = "FOO(alpha)")
  expect_identical(rows_of(titles("foo alpha"), query = "foo (alpha)"), 1)
  expect_identical(rows_of(titles("alpha", "alpha beta"), query = "alpha NOT beta"), 1)
  # ALL() reads every text column, a factor too.
  factors <- data.frame(TI = factor(c("alpha", "beta")), AB = c("", "alpha"), PY = 2001:2002)
  expect_identical(rows_of(factors, query = "ALL(alpha)"), c(1, 2))
  # A field named twice is one field; a field named and not in the data is refused in both forms.
  expect_identical(rows_of(titles("alpha"), "alpha", fields = c("title", "title")), 1)
  refused(titles("alpha"), query = "alpha", fields = c("title", "abstract"))
  refused(titles("alpha"), "alpha", fields = c("abstract", "title"))
  # A year is a whole year: another column is not read for it, and a year that is none matches nothing.
  refused(data.frame(TI = "alpha", year_raw = "2020"), query = "PUBYEAR IS 2020")
  mixed <- data.frame(TI = "alpha", PY = c("2018", "2018.5", "bad"), stringsAsFactors = FALSE)
  expect_identical(nrow(suppressMessages(data_subset(mixed, query = "PUBYEAR > 2015 AND PUBYEAR < 2020"))), 1L)
  expect_no_warning(suppressMessages(data_subset(mixed, query = "PUBYEAR > 2015 AND PUBYEAR < 2020")))
  refused(titles("alpha"), query = "PUBYEAR < 2018.5")
  refused(titles("alpha"), query = "PUBYEAR < Inf")
  expect_message(data_subset(titles("alpha", "alpha beta"), "alpha", remove = "beta"), "1 left out by `remove`")
})
