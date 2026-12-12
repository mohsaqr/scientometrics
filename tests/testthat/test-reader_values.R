# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Stated countries survive cleaning; the Scopus CSV reads counts, years and headers by the shared rules; what a JSON
# import keeps; a column left out is not parsed.

quietly <- \(expr) suppressMessages(expr)
entries <- \(cells) lengths(strsplit(paste0(cells, ";"), ";", fixed = TRUE))
openalex_fixture <- \() quietly(data_read(test_path("fixtures", "formats", "openalex_api.json")))
# Every order of n rows.
orders <- function(n) {
  if (n == 1L) return(list(1L))
  unlist(lapply(seq_len(n), \(first) lapply(orders(n - 1L), \(rest) c(first, setdiff(seq_len(n), first)[rest]))),
         recursive = FALSE)
}
write_lines <- function(lines, extension = ".csv") {
  file <- tempfile(fileext = extension)
  writeLines(lines, file, useBytes = TRUE)
  file
}

# ---- the countries a database states survive cleaning ------------------------------------------

test_that("default cleaning keeps the author slots and the corresponding country OpenAlex states", {
  skip_on_cran()
  skip_if_not_installed("jsonlite")
  read <- openalex_fixture()
  # The review's counterexample, as read.
  expect_identical(read$country[1], "Canada; United Kingdom | Australia; Canada")
  expect_identical(read$corresponding_country, c("United Kingdom", "Serbia", "Finland"))
  cleaned <- quietly(data_clean(read))
  expect_identical(cleaned$country, read$country)
  expect_identical(cleaned$corresponding_country, read$corresponding_country)
  # It was "Canada; UK; Australia" and "Canada"; five author slots of the second record were three.
  expect_identical(entries(cleaned$country), entries(read$authors))
  expect_identical(entries(cleaned$country), c(3L, 5L, 2L))
  expect_identical(read$country_source, rep("authors", 3L))
  expect_identical(cleaned$country_source, rep("authors", 3L))
  expect_identical(cleaned$corresponding_country_inferred, rep(FALSE, 3L))
  # Cleaning twice is cleaning once.
  expect_identical(quietly(data_clean(cleaned)), cleaned)
  # The country analysis of the cleaned data is that of the slots as read.
  counted <- \(papers, ...) as.data.frame(quietly(country_descriptives(papers, ...)))
  expect_identical(counted(cleaned, counting = "fractional"), counted(read, counting = "fractional"))
  expect_identical(counted(cleaned)$name, c("Finland", "Serbia", "United Kingdom"))
  # Hand count of the first record: three authors, the second in two countries.
  fractional <- counted(cleaned[1, ], counting = "fractional")
  expect_equal(fractional$papers[match(c("Canada", "United Kingdom", "Australia"), fractional$name)], c(2 / 3, 1 / 6, 1 / 6))
})

test_that("reading the addresses again is an explicit operation, and stable", {
  skip_if_not_installed("jsonlite")
  read <- openalex_fixture()
  expect_message(country_extract(read), "the countries the data states are kept in 3 of 3 papers")
  expect_message(country_extract(read), "kept as the data states it in 3")
  again <- quietly(country_extract(read, replace = TRUE))
  expect_identical(again$country, c("Canada; United Kingdom; Australia", "Serbia; United Kingdom; Australia", "Finland; Spain"))
  expect_identical(again$corresponding_country, c("Canada", "Serbia", "Finland"))
  expect_identical(again$country_source, rep("addresses", 3L))
  expect_identical(again$corresponding_country_inferred, rep(TRUE, 3L))
  # What was read from the addresses is read again by a later call: twice is once, with either setting.
  expect_identical(quietly(country_extract(again)), again)
  expect_identical(quietly(country_extract(again, replace = TRUE)), again)
  expect_identical(quietly(country_extract(quietly(country_extract(read)))), quietly(country_extract(read)))
})

test_that("countries read from the addresses follow a later call's arguments", {
  papers <- data_tidy(data.frame(addresses = c("Uni, Atlantis; MIT, Cambridge, United States", "Uni, Oslo, Norway"),
                                 stringsAsFactors = FALSE))
  first <- quietly(country_extract(papers))
  expect_identical(first$country, c("; United States", "Norway"))
  expect_identical(first$corresponding_country, c(NA, "Norway"))
  expect_identical(first$corresponding_country_inferred, c(NA, TRUE))
  later <- quietly(country_extract(first, known = "Atlantis"))
  expect_identical(later$country, c("Atlantis; United States", "Norway"))
  expect_identical(later$corresponding_country, c("Atlantis", "Norway"))
  # A first address is an inference, which `infer = FALSE` takes back.
  expect_identical(quietly(country_extract(first, infer = FALSE))$corresponding_country, c(NA_character_, NA_character_))
  expect_identical(later$country_source, c("addresses", "addresses"))
})

test_that("a missing entry is filled only by evidence about that author", {
  papers <- data_tidy(data.frame(
    authors_short = c("Saqr M.; Tedre M.; Vartiainen H.", "Saqr M.; Tedre M.", "Saqr M.; Tedre M."),
    authors_with_addresses = c("Saqr M., UEF, Joensuu, Finland; Tedre M., SU, Stockholm, Sweden; Vartiainen H., UEF, Joensuu, Finland",
                               "Saqr M., UEF, Joensuu, Finland; Tedre M., SU, Stockholm, Sweden",
                               "Saqr M., UEF, Joensuu, Finland; Tedre M., SU, Stockholm, Sweden"),
    addresses = c("UEF, Joensuu, Finland; SU, Stockholm, Sweden", "UEF, Joensuu, Finland; SU, Stockholm, Sweden",
                  "UEF, Joensuu, Finland; SU, Stockholm, Sweden"),
    # The second author of the first paper has no country; the second paper states three entries for two authors;
    # the third states none.
    country = c("Norway; ; Chile", "Norway; ; Chile", NA), country_source = c("authors", "authors", NA),
    stringsAsFactors = FALSE))
  read <- quietly(country_extract(papers))
  # A stated entry is never replaced (Norway is not Finland); the empty one is the second author's address.
  expect_identical(read$country, c("Norway; Sweden; Chile", "Norway; ; Chile", "Finland; Sweden"))
  expect_identical(read$country_source, c("authors", "authors", "addresses"))
  # A list of addresses names no author: it fills no entry of a list stated author by author.
  listed <- papers[c("addresses", "country", "country_source")]
  listed$country <- c("Norway; ", "; Chile", NA)
  expect_identical(quietly(country_extract(listed))$country, c("Norway; ", "; Chile", "Finland; Sweden"))
  # The helper by itself: only the marked cells, only where the places match.
  expect_identical(.sc_fill_entries(c("A; ; C", "A; ", "; B", NA), c("X; Y; Z", "X; Y; Z", "X; Y", "X"),
                                    c(TRUE, TRUE, FALSE, TRUE)), c("A; Y; C", "A; ", "; B", NA))
})

test_that("an inferred corresponding country gives way to a stated one, a stated one to nothing", {
  papers <- data_tidy(data.frame(
    addresses = "UPM, Madrid, Spain; UEF, Joensuu, Finland",
    correspondence = "M. Saqr; UEF, Joensuu, Finland; email: m@example.org",
    country = "Spain; Chile", country_source = "authors", corresponding_country = "Chile",
    corresponding_country_inferred = c(TRUE, FALSE, NA), stringsAsFactors = FALSE))
  read <- quietly(country_extract(papers))
  # Inferred: the correspondence address states Finland. Stated for the corresponding author: kept. Of unknown
  # provenance: what the addresses give.
  expect_identical(read$corresponding_country, c("Finland", "Chile", "Finland"))
  expect_identical(read$corresponding_country_inferred, c(FALSE, FALSE, FALSE))
  expect_identical(read$country, rep("Spain; Chile", 3L))
  # Without a correspondence address the inferred country stays, and stays marked; the one of unknown
  # provenance takes the first address, marked as inferred.
  papers$correspondence <- NA_character_
  kept <- quietly(country_extract(papers))
  expect_identical(kept$corresponding_country, c("Chile", "Chile", "Spain"))
  expect_identical(kept$corresponding_country_inferred, c(TRUE, FALSE, TRUE))
  # ... and stays where no address gives a country.
  papers$addresses <- "Somewhere unknown"
  expect_identical(quietly(country_extract(papers))$corresponding_country, rep("Chile", 3L))
  papers$addresses <- "UPM, Madrid, Spain; UEF, Joensuu, Finland"
  # `corresponding = FALSE` leaves both as they are.
  expect_identical(quietly(country_extract(papers, corresponding = FALSE))$corresponding_country_inferred, c(TRUE, FALSE, NA))
})

test_that("a paper without a stated country is read from its addresses beside papers that state theirs", {
  papers <- data_tidy(data.frame(addresses = c("UEF, Joensuu, Finland", "UiO, Oslo, Norway; KTH, Stockholm, Sweden"),
                                 country = c("Chile; Peru", NA), country_source = c("authors", NA),
                                 corresponding_country = c("Peru", NA), corresponding_country_inferred = c(FALSE, NA),
                                 stringsAsFactors = FALSE))
  read <- quietly(country_extract(papers))
  expect_identical(read$country, c("Chile; Peru", "Norway; Sweden"))
  expect_identical(read$country_source, c("authors", "addresses"))
  expect_identical(read$corresponding_country, c("Peru", "Norway"))
  expect_identical(read$corresponding_country_inferred, c(FALSE, TRUE))
  # A list of separators alone states nothing.
  papers$country[1] <- "; "
  expect_identical(quietly(country_extract(papers))$country_source, c("addresses", "addresses"))
})

test_that("countries that name no author give way to the addresses, and stay where the addresses give none", {
  # A list by organisation (Dimensions, the OpenAlex CSV) or a column of the user's: no `country_source`.
  papers <- data_tidy(data.frame(addresses = c("UEF, Joensuu, Finland; KTH, Stockholm, Sweden", "Somewhere unknown"),
                                 country = c("Finland; Sweden; Chile", "Peru; Chile"), stringsAsFactors = FALSE))
  read <- quietly(country_extract(papers))
  expect_identical(read$country, c("Finland; Sweden", "Peru; Chile"))
  expect_identical(read$country_source, c("addresses", "stated"))
  expect_identical(quietly(country_extract(read)), read)
  # The Dimensions fixture states countries by organisation and who is at which address: one entry per author.
  full <- quietly(data_read(test_path("fixtures", "formats", "dimensions_full.csv")))
  located <- quietly(country_extract(full))
  expect_identical(located$country[1], "Canada; United Kingdom; Canada")
  expect_identical(located$country_source[1], "addresses")
})

test_that("country_extract() refuses a `replace` that is not TRUE or FALSE, and does not depend on the order of the rows", {
  papers <- data_tidy(data.frame(addresses = "UEF, Joensuu, Finland", stringsAsFactors = FALSE))
  expect_error(country_extract(papers, replace = NA), class = "scientometrics_bad_input")
  expect_error(country_extract(papers, replace = "yes"), class = "scientometrics_bad_input")
  skip_if_not_installed("jsonlite")
  # Invariant: every order of the rows gives the rows of the one result, in that order.
  mixed <- openalex_fixture()
  mixed$country[2] <- NA
  mixed$country_source[2] <- NA
  mixed$corresponding_country[2] <- NA
  mixed$corresponding_country_inferred[2] <- NA
  columns <- c("id", "country", "country_source", "corresponding_country", "corresponding_country_inferred")
  whole <- quietly(country_extract(mixed))[columns]
  expect_identical(whole$country_source, c("authors", "addresses", "authors"))
  same <- vapply(orders(3L), \(order) {
    shuffled <- quietly(country_extract(mixed[order, ]))[columns]
    identical(unname(as.list(shuffled)), unname(as.list(whole[order, ])))
  }, logical(1))
  expect_true(all(same))
})

# ---- what a JSON import keeps ------------------------------------------------------------------

test_that("OpenAlex JSON keeps, record by record, whether the corresponding country was inferred", {
  skip_if_not_installed("jsonlite")
  author <- \(name, countries, corresponding) {
    list(author = list(id = paste0("https://openalex.org/A", name), display_name = name), countries = as.list(countries),
         is_corresponding = corresponding)
  }
  work <- \(id, ...) list(id = paste0("https://openalex.org/", id), title = id, publication_year = 2020, authorships = list(...))
  file <- tempfile(fileext = ".json")
  jsonlite::write_json(list(results = list(
    work("W1", author("Ann One", "FI", FALSE), author("Bo Two", "SE", TRUE)),
    # No author is flagged: the first author with a country.
    work("W2", author("Cy Three", character(), FALSE), author("Di Four", "NO", FALSE)),
    # The flagged author has no country: the first author with one, which is an inference too.
    work("W3", author("Ed Five", character(), TRUE), author("Flo Six", "CL", FALSE)),
    work("W4", author("Gus Seven", character(), TRUE)))), file, auto_unbox = TRUE)
  expect_message(papers <- data_read(file), "flagged as corresponding in 1 papers, of the first author with a country in 2")
  expect_identical(papers$corresponding_country, c("Sweden", "Norway", "Chile", NA))
  expect_identical(papers$corresponding_country_inferred, c(FALSE, TRUE, TRUE, NA))
  expect_type(papers$corresponding_country_inferred, "logical")
  expect_identical(papers$country_source, c("authors", "authors", "authors", NA))
})

test_that("Crossref keeps the references as given, beside the references written in one form", {
  skip_if_not_installed("jsonlite")
  file <- write_lines(paste0(
    '{"message":{"items":[{"DOI":"10.1/x","title":["T"],"container-title":["J"],"my-extra-field":"not kept",',
    '"issued":{"date-parts":[[2020]]},"reference":[{"key":"r1","author":"Smith","year":"2001","journal-title":"J Name",',
    '"volume":"12","first-page":"1","DOI":"10.1/y","doi-asserted-by":"crossref","extra-meta":{"score":3}},',
    '{"key":"r2","unstructured":"Some text; 1999"}]},{"DOI":"10.1/z","title":["U"],"issued":{"date-parts":[[2021]]}}]}}'),
    ".json")
  expect_message(papers <- data_read(file), "as Crossref gives them in `references_raw` \\(JSON\\)")
  expect_identical(papers$references[1], "Smith, 2001, J Name, V12, P1, DOI 10.1/y; Some text, 1999")
  # The structured citation is recovered whole, with the metadata the one form leaves out.
  given <- jsonlite::fromJSON(papers$references_raw[1], simplifyVector = FALSE)
  expect_length(given, 2L)
  expect_identical(given[[1]][["doi-asserted-by"]], "crossref")
  expect_identical(given[[1]][["extra-meta"]], list(score = 3L))
  expect_identical(given[[1]][c("author", "year", "journal-title", "volume", "first-page", "DOI")],
                   list(author = "Smith", year = "2001", `journal-title` = "J Name", volume = "12", `first-page` = "1", DOI = "10.1/y"))
  expect_identical(given[[2]], list(key = "r2", unstructured = "Some text; 1999"))
  # A work without references has none; the two columns have one row per work.
  expect_identical(is.na(papers$references_raw), c(FALSE, TRUE))
  expect_identical(.cr_references_raw(NULL), NA_character_)
  expect_identical(.cr_references_raw(list()), NA_character_)
  # A field the reader does not name is not kept, as the help of data_read() says for this format.
  expect_false(any(grepl("extra", names(papers))))
  # The fixture: as many references given as written.
  fixture <- quietly(data_read(test_path("fixtures", "formats", "crossref.json")))
  listed <- !is.na(fixture$references)
  expect_identical(is.na(fixture$references_raw), !listed)
  expect_identical(vapply(fixture$references_raw[listed], \(cell) length(jsonlite::fromJSON(cell, simplifyVector = FALSE)), integer(1),
                          USE.NAMES = FALSE),
                   lengths(strsplit(fixture$references[listed], "; ", fixed = TRUE)))
})

# ---- counts, years and headers of a Scopus CSV -------------------------------------------------

scopus_lines <- c(
  'Authors,Author full names,Title,Year,Source title,Cited by,X-Y,X Y,EID',
  '"A A.","Alpha, Ann (1)","One","2020 Jun","J","1.9","left1","right1","2-s2.0-1"',
  '"B B.","Beta, Bo (2)","Two","2021","J","-2","left2","right2","2-s2.0-2"',
  '"C C.","Gamma, Cy (3)","Three","2022","J","0","left3","right3","2-s2.0-3"',
  '"D D.","Delta, Di (4)","Four","2023","J","99999999999","left4","right4","2-s2.0-4"',
  '"E E.","Eps, Ed (5)","Five","2024","J","7","left5","right5","2-s2.0-5"',
  '"F F.","Zeta, Flo (6)","Six","2019","J","12.0","left6","right6","2-s2.0-6"')
backends <- \() c(base = FALSE, if (requireNamespace("data.table", quietly = TRUE)) c(data.table = TRUE))

test_that("a count is a whole number of 0 or more, by one rule", {
  read <- .rd_count(c("0", "7", " 12 ", "12.0", "1.9", "-2", "99999999999", "2147483647", "2147483648", "many", "", NA))
  expect_identical(read$count, c(0L, 7L, 12L, 12L, NA, NA, NA, 2147483647L, NA, NA, NA, NA))
  expect_identical(read$unread, c(FALSE, FALSE, FALSE, FALSE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE, FALSE, FALSE))
  expect_no_warning(.rd_count(c("99999999999", "1e5", "0x10")))
  expect_identical(.rd_count(character())$count, integer())
  years <- .rd_years(c("2020", "2020 Jun", "in press", NA))
  expect_identical(years$year, c(2020L, 2020L, NA, NA))
  expect_identical(years$unread, 1L)
  expect_true(years$keep_raw)
  expect_true(.rd_years(c("2020", "2020 Jun"))$keep_raw)
  expect_false(.rd_years(c("2020", NA, "1999"))$keep_raw)
})

test_that("both CSV parsers read counts, years and colliding headers the same way, and keep what was written", {
  file <- write_lines(scopus_lines)
  read <- lapply(backends(), \(fast) quietly(.sc_csv_tidy(file, fast = fast)))
  if (length(read) == 2L) expect_identical(read$data.table, read$base)
  papers <- read$base
  # It was 1 and -2: neither is a count, and neither is turned into one.
  expect_identical(papers$cited_by_count, c(NA, NA, 0L, NA, 7L, 12L))
  expect_identical(papers$cited_by_count_raw, c("1.9", "-2", "0", "99999999999", "7", "12.0"))
  expect_identical(papers$year, c(2020L, 2021L, 2022L, 2023L, 2024L, 2019L))
  expect_identical(papers$year_raw, c("2020 Jun", "2021", "2022", "2023", "2024", "2019"))
  # "X-Y" and "X Y" are two columns, and stay two.
  expect_identical(papers$x_y, paste0("left", 1:6))
  expect_identical(papers$x_y_1, paste0("right", 1:6))
  expect_no_warning(quietly(.sc_csv_tidy(file, fast = FALSE)))
  expect_message(data_read(file), "3 citation counts not a whole number of 0 or more, kept in cited_by_count_raw")
  expect_message(data_read(file), "1 columns have the name of another column and are numbered \\(x_y_1\\)")
  whole <- quietly(data_read(file))
  expect_identical(whole[names(papers)], papers)
})

test_that("a clean export gains no column, and the order of the records does not matter", {
  skip_on_cran()
  clean <- scopus_lines[c(1, 4, 6)]
  papers <- quietly(data_read(write_lines(clean)))
  expect_false(any(c("year_raw", "cited_by_count_raw") %in% names(papers)))
  expect_identical(papers$cited_by_count, c(0L, 7L))
  # Invariant: the records in any order give the same record for each record ID.
  records <- scopus_lines[2:5]
  columns <- c("source_id", "year", "year_raw", "cited_by_count", "cited_by_count_raw", "x_y", "x_y_1")
  whole <- quietly(data_read(write_lines(c(scopus_lines[1], records))))[columns]
  same <- vapply(orders(4L), \(order) {
    shuffled <- quietly(data_read(write_lines(c(scopus_lines[1], records[order]))))[columns]
    identical(unname(as.list(shuffled)), unname(as.list(whole[order, ])))
  }, logical(1))
  expect_length(same, 24L)
  expect_true(all(same))
})

test_that("a column the package names keeps its name before a column written the same way", {
  known <- c(Title = "title", Year = "year")
  expect_identical(.rd_names(c("title", "Title", "X-Y", "X Y", "x_y", "Year", ""), known),
                   c("title_1", "title", "x_y", "x_y_1", "x_y_2", "year", "column"))
  expect_identical(.rd_plain_names(c("X-Y", "X Y", "Title"), known), c("x_y", "x_y", "title"))
  # Without a collision the names are what they were.
  expect_identical(.rd_names(c("Title", "Times Cited, All Databases"), known), c("title", "times_cited_all_databases"))
  expect_identical(anyDuplicated(.rd_names(rep(c("A b", "a-b", "Title"), 3L), known)), 0L)
})

test_that("the other formats read a count by the same rule, without a warning", {
  table <- data.frame(title = paste("T", 1:5), year = "2020", cited_by_count = c("5", "99999999999", "-1", "2.5", "3.0"),
                      stringsAsFactors = FALSE)
  expect_no_warning(papers <- quietly(.rd_finish(table, "a.ris", "Any", 3L)))
  expect_identical(papers$cited_by_count, c(5L, NA, NA, NA, 3L))
  expect_identical(papers$cited_by_count_raw, table$cited_by_count)
  expect_message(.rd_finish(table, "a.ris", "Any", 3L), "3 citation counts not a whole number of 0 or more")
})

# ---- a column left out of a Scopus CSV is not parsed -------------------------------------------

scopus_with_references <- function(eid = 1:3) {
  rows <- data.frame(Authors = "A A.", `Author full names` = "Alpha, Ann (1)", Title = paste("T", eid),
                     Year = c("2020", "2021 Mar", "2022"), `Source title` = "J & amp; K", `Cited by` = c("3", "", "1.5"),
                     References = "Smith J., A title, (2019) Journal, 12, pp. 1-20; Jones K., Another, (2018) Journal, 3",
                     Abstract = "L\u00c3\u00b3pez wrote this", EID = paste0("2-s2.0-", eid), check.names = FALSE, stringsAsFactors = FALSE)
  file <- tempfile(fileext = ".csv")
  utils::write.csv(rows, file, row.names = FALSE, fileEncoding = "UTF-8")
  file
}

test_that("the parser is given the columns that are kept, and the result is that of leaving them out afterwards", {
  file <- scopus_with_references()
  outcomes <- lapply(backends(), \(fast) {
    seen <- NULL
    local_mocked_bindings(.rd_repair_table = \(table, file) {
      seen <<- c(seen, names(table))
      table
    })
    whole <- quietly(.sc_csv_tidy(file, fast = fast))
    all_columns <- seen
    seen <- NULL
    without <- quietly(.sc_csv_tidy(file, drop = c("references", "abstract"), fast = fast))
    list(whole = whole, without = without, all_columns = all_columns, kept_columns = seen)
  })
  invisible(lapply(outcomes, \(outcome) {
    expect_identical(outcome$all_columns, c("Authors", "Author full names", "Title", "Year", "Source title", "Cited by",
                                            "References", "Abstract", "EID"))
    # Neither column reaches the repair pass: the parser passed them over.
    expect_identical(outcome$kept_columns, c("Authors", "Author full names", "Title", "Year", "Source title", "Cited by", "EID"))
    expect_identical(outcome$without, outcome$whole[setdiff(names(outcome$whole), c("references", "abstract"))])
    expect_identical(nrow(outcome$without), 3L)
  }))
  if (length(outcomes) == 2L) expect_identical(outcomes$data.table$without, outcomes$base$without)
  # The raw table of the two parsers, with a column left out.
  keep <- c(TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE)
  raw <- lapply(backends(), \(fast) quietly(.sc_csv_raw(file, keep = keep, fast = fast)))
  expect_identical(names(raw$base), .sc_csv_header(file, fast = FALSE)[keep])
  if (length(raw) == 2L) {
    expect_identical(raw$data.table, raw$base)
    expect_identical(.sc_csv_header(file, fast = TRUE), .sc_csv_header(file, fast = FALSE))
  }
})

test_that("the fields a derivation needs are read when they are left out, and the message counts the file's columns", {
  file <- scopus_with_references()
  whole <- quietly(data_read(file))
  bare <- quietly(data_read(file, drop = c("authors_raw", "year", "cited_by_count", "source_id", "references", "year_raw")))
  # `authors` comes from `authors_raw`, which is gone; the raw count stays, as it was not left out.
  expect_identical(bare$authors, whole$authors)
  expect_identical(bare$cited_by_count_raw, c("3", NA, "1.5"))
  expect_length(intersect(names(bare), c("authors_raw", "year", "cited_by_count", "source_id", "references", "year_raw")), 0L)
  expect_identical(bare, whole[names(bare)])
  expect_message(data_read(file, drop = "references"), "3 records \\(2020-2022\\), 9 columns, no references; 1 citation counts")
  expect_message(data_read(file), "3 records \\(2020-2022\\), 9 columns, 3 \\(100.0%\\) with references")
  # A file of a header alone has no record, whichever parser reads it.
  header <- write_lines("Authors,Title,Source title,EID")
  invisible(lapply(backends(), \(fast) expect_error(.sc_csv_tidy(header, fast = fast), class = "scientometrics_bad_input")))
  expect_error(data_read(file, drop = NA_character_), class = "scientometrics_bad_input")
})

test_that("several files left without a column are numbered as one, on one core or two", {
  skip_on_cran()
  files <- c(scopus_with_references(1:3), scopus_with_references(4:6))
  whole <- quietly(data_read(files))
  without <- quietly(data_read(files, drop = "references"))
  expect_identical(without$id, sprintf("P%05d", 1:6))
  expect_identical(without, whole[setdiff(names(whole), "references")])
  expect_identical(without$source_id, paste0("2-s2.0-", 1:6))
  skip_on_os("windows")
  expect_identical(quietly(data_read(files, drop = "references", cores = 2)), without)
})
