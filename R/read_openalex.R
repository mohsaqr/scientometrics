# ---- OpenAlex: the CSV of the web site and the JSON of the API -------------------------

# OpenAlex CSV column -> tidy name. A column not listed keeps its name, "." written "_".
.oa_fields <- c(
  "id" = "source_id", "display_name" = "title", "title" = "title_raw", "publication_year" = "year",
  "publication_date" = "publication_date", "doi" = "doi", "type" = "type", "language" = "language",
  "cited_by_count" = "cited_by_count", "abstract" = "abstract",
  "primary_location.source.display_name" = "journal", "primary_location.source.issn_l" = "issn",
  "primary_location.source.id" = "journal_id", "authorships.author.display_name" = "authors_raw",
  "authorships.author.id" = "author_ids", "authorships.author.orcid" = "orcids",
  "authorships.institutions.display_name" = "institutions", "authorships.institutions.id" = "institution_ids",
  "authorships.countries" = "country", "authorships.is_corresponding" = "corresponding",
  "authorships.raw_affiliation_strings" = "addresses", "referenced_works" = "references",
  "keywords.display_name" = "keywords", "concepts.display_name" = "concepts", "topics.display_name" = "topics",
  "funders.display_name" = "funding_details", "ids.pmid" = "pmid", "biblio.volume" = "volume",
  "biblio.issue" = "issue", "biblio.first_page" = "page_start", "biblio.last_page" = "page_end",
  "open_access.oa_status" = "open_access")

# The CSV of the works page of openalex.org (2026), with its columns named for people ("Title", "Author",
# "Citation count", "Work ID") -> tidy name. Its lists are those of the API export: one value per author in
# "Author", "Author IDs", "ORCID", "Institution" and "Country", "|" between them.
.oa_web_fields <- c(
  "Work ID" = "source_id", "Title" = "title", "Year" = "year", "Date" = "publication_date", "DOI" = "doi",
  "Type" = "type", "Language" = "language", "Citation count" = "cited_by_count", "Abstract" = "abstract",
  "Source" = "journal", "Source IDs" = "journal_id", "ISSN" = "issn", "Author" = "authors_raw",
  "Author IDs" = "author_ids", "ORCID" = "orcids", "Institution" = "institutions",
  "Institution IDs" = "institution_ids", "Country" = "country", "Cites" = "references", "Keyword" = "keywords",
  "Concept" = "concepts", "Topic" = "topics", "Funder" = "funding_details", "PMID" = "pmid",
  "Open Access status" = "open_access", "Reference count" = "reference_count")

# Whether a CSV is the export of the works page of openalex.org: its header names a work by "Work ID" and its
# citations by "Citation count".
.oa_is_web_csv <- function(header) {
  all(vapply(c("Work ID", "Citation count", "Author"), \(name) grepl(name, header, fixed = TRUE), logical(1)))
}

# The CSV that openalex.org exports: several values in a cell separated by "|" (written "; " here; a ";" inside
# a value is written ","). The identifiers are kept as the addresses OpenAlex gives them. Both kinds are read:
# the columns of the API ("authorships.author.display_name") and those of the works page ("Author").
.oa_csv_tidy <- function(file) {
  raw <- .rd_csv(file)
  if (nrow(raw) == 0L) .bad_input(sprintf("no OpenAlex record found in %s", file))
  fields <- ncol(raw)
  web <- all(c("Work ID", "Citation count", "Author") %in% names(raw))
  known <- if (web) .oa_web_fields else .oa_fields
  # A column is a list when OpenAlex writes several values in it; the fields that hold one value for a work (its
  # title, DOI, identifiers, year, pages, access) are never lists, whatever signs a value holds.
  single <- names(raw) %in% c("id", "doi", "title", "display_name", "abstract", "publication_year", "publication_date",
                              "type", "language", "cited_by_count", "Work ID", "Title", "Year", "Date", "DOI", "Type",
                              "Language", "Citation count", "Abstract", "Source", "Open Access status",
                              "Reference count") |
    grepl("^(ids|biblio|open_access|primary_location|best_oa_location)[.]", names(raw))
  listed <- !single & vapply(raw, \(column) any(grepl("|", column, fixed = TRUE)), logical(1))
  raw[listed] <- lapply(raw[listed], \(column) gsub("[[:space:]]*\\|[[:space:]]*", "; ", gsub(";", ",", column, fixed = TRUE)))
  raw[] <- lapply(raw, .sc_blank_to_na)
  papers <- raw
  names(papers) <- .rd_names(names(raw), known)
  # Lists of nothing but separators ("; ; ") are empty.
  papers[] <- lapply(papers, \(column) {
    if (is.character(column)) column[!is.na(column) & !grepl("[^;[:space:]]", column)] <- NA_character_
    column
  })
  papers$doi <- .rd_bare_doi(papers$doi %||% rep(NA_character_, nrow(papers)))
  if (!is.null(papers$pmid)) papers$pmid <- sub("^.*/", "", papers$pmid)
  notes <- "`doi` without https://doi.org/"
  if ("country" %in% names(papers)) {
    papers$country_codes <- papers$country
    papers$country <- .oa_country_names(papers$country)
    notes <- c(notes, "`country` names the countries of the two-letter codes OpenAlex writes (as exported in `country_codes`), one per institution of an author")
  }
  # The corresponding authors, flagged one place per author in `corresponding`, and their institutions, named
  # by the identifiers of `corresponding_institution_ids`.
  if (all(c("authors_raw", "corresponding") %in% names(papers))) {
    papers$corresponding_authors <- .oa_flagged(papers$authors_raw, papers$corresponding)
  }
  if (all(c("corresponding_institution_ids", "institution_ids", "institutions") %in% names(papers))) {
    papers$corresponding_institutions <- .oa_named(papers$corresponding_institution_ids, papers$institution_ids,
                                                   papers$institutions)
  }
  if (!is.null(papers$corresponding_authors) || !is.null(papers$corresponding_institutions)) {
    notes <- c(notes, "`corresponding_authors` and `corresponding_institutions` from the flags and identifiers OpenAlex gives")
  }
  # An export made without the authors still reads: it has no authors.
  named <- .oa_authors(papers$authors_raw %||% rep(NA_character_, nrow(papers)))
  papers$authors <- named$authors
  papers <- .oa_unmarked_names(papers)
  .rd_finish(papers, file, "OpenAlex", fields, c(notes, named$note))
}

# The signs of Unicode that are not seen and are no part of a name: the marks that set the direction of the
# text (U+200E, U+200F, U+202A to U+202E, U+2066 to U+2069) and the signs of no width (U+200B to U+200D,
# U+FEFF). OpenAlex holds names with such marks around them, which make two names of one. The signs are named
# by their numbers, so that this file holds none of them.
.oa_marks <- "[\\x{200B}-\\x{200F}\\x{202A}-\\x{202E}\\x{2066}-\\x{2069}\\x{FEFF}]"
.oa_unmarked <- function(text) {
  # Only a text with a sign beyond the plain ones can hold a mark, and only such a text is read as Unicode.
  beyond <- !is.na(text) & grepl("[^ -~]", text, perl = TRUE, useBytes = TRUE)
  if (!any(beyond)) return(text)
  text[beyond] <- gsub(.oa_marks, "", enc2utf8(text[beyond]), perl = TRUE)
  text
}

# The columns of names other than the authors (who are cleaned by .oa_authors()) without those signs.
.oa_unmarked_names <- function(papers) {
  named <- intersect(c("corresponding_authors", "institutions", "author_institutions", "corresponding_institutions", "journal"), names(papers))
  papers[named] <- lapply(papers[named], \(column) .oa_unmarked(as.character(column)))
  papers
}

# The entries of each cell in their order, the empty ones kept, the last one too ("One; " is two entries, the
# second empty): the n-th entry is the n-th author's. A missing cell has none.
.oa_slots <- function(cells, sep = ";") {
  cells <- as.character(cells)
  slots <- lapply(strsplit(paste0(cells, sep), sep, fixed = TRUE), trimws)
  slots[is.na(cells)] <- list(character())
  slots
}

# The authors of OpenAlex records under their full names, given names first. OpenAlex takes some names from
# library catalogues and repositories as they write them: with the years of life ("Trajkovski, Goran 1972-",
# "Ertl, Hubert 196X-", "Corrin, Linda ca. 20./21. Jh."), a repository's number ("Bart Rienties (5183675)"), an
# ORCID ("Jay, Caroline, id_orcid 0000-0002-6080-1382"), a footnote mark ("Jiangbo Li1") or HTML. These are no
# part of the name and are left out of `authors`, so that one person is one name; `authors_raw` keeps the names
# as exported. `note` counts the names cleaned. The marks of Unicode that are not seen (.oa_marks) are left out
# too. An author OpenAlex gives no name keeps the place, empty ("One; ; Three"), so that the n-th name, the
# n-th identifier and the n-th country are those of one author.
.oa_authors <- function(cells) {
  slots <- .oa_slots(cells)
  pieces <- data.frame(cell = rep.int(seq_along(slots), lengths(slots)), value = as.character(unlist(slots, use.names = FALSE)),
                       stringsAsFactors = FALSE)
  name <- gsub("<[^>]*>", "", .oa_unmarked(pieces$value))
  name <- gsub(",?[[:space:]]*id_orcid[[:space:]]+[0-9X-]+", "", name, perl = TRUE)
  name <- gsub("[[:space:]]*\\([0-9]{5,}\\)", "", name, perl = TRUE)
  name <- gsub("[[:space:]]+(?:ca\\.[[:space:]]*)?[0-9]{1,2}\\./[0-9]{1,2}\\.[[:space:]]*Jh\\.$", "", name, perl = TRUE)
  name <- gsub("(?:,|[[:space:]])[[:space:]]*[0-9]{2}[0-9X]{2}-?(?:[0-9]{4})?$", "", name, perl = TRUE)
  # A footnote mark after a name ("Jiangbo Li1").
  name <- gsub("(?<=[a-z])[0-9]{1,2}\\b", "", name, perl = TRUE)
  name <- trimws(name)
  cleaned <- sum(name != pieces$value)
  # Name by name, so that an empty place stays one: .bb_full_names() of a cell would close it.
  full <- .bb_plain_names(.bb_full_names(name))
  full[is.na(full)] <- ""
  authors <- .rd_collect(pieces$cell, full, length(cells))
  authors[!is.na(authors) & !grepl("[^;[:space:]]", authors)] <- NA_character_
  list(authors = authors,
       note = if (cleaned > 0L) sprintf("%d author names without the years of life, repository numbers, ORCIDs, HTML or unseen marks of direction OpenAlex wrote in them (as exported in `authors_raw`)", cleaned))
}

# The names of the authors whose flag is "true", in each record: `names` and `flags` hold one value per author,
# "; " between them. A record whose two lists differ in length gives NA (its flags cannot be placed).
# An author with no name keeps the place in both lists (an empty entry, the last one too), so a flag is never
# read as that of the next author; a flagged author with no name has no name to give.
.oa_flagged <- function(names, flags) {
  listed <- .oa_slots(names)
  flagged <- .oa_slots(flags)
  same <- !is.na(names) & !is.na(flags) & lengths(listed) == lengths(flagged)
  cell <- rep.int(which(same), lengths(listed[same]))
  name <- as.character(unlist(listed[same], use.names = FALSE))
  true <- toupper(as.character(unlist(flagged[same], use.names = FALSE))) == "TRUE" & nzchar(name)
  .rd_collect(cell[true], name[true], length(names))
}

# The names of the identifiers `wanted` in each record, looked up in the record's own `ids` and `names` (one
# name per identifier, "; " between them), each once. NA where none is found.
.oa_named <- function(wanted, ids, names) {
  wanted_long <- .rd_pieces(wanted, ";")
  id_list <- strsplit(as.character(ids), ";", fixed = TRUE)
  name_list <- strsplit(as.character(names), ";", fixed = TRUE)
  aligned <- !is.na(ids) & !is.na(names) & lengths(id_list) == lengths(name_list)
  key <- paste(rep.int(which(aligned), lengths(id_list[aligned])), trimws(unlist(id_list[aligned], use.names = FALSE)))
  value <- trimws(unlist(name_list[aligned], use.names = FALSE))
  found <- value[match(paste(wanted_long$cell, wanted_long$value), key)]
  keep <- !is.na(found) & !duplicated(paste(wanted_long$cell, found))
  .rd_collect(wanted_long$cell[keep], found[keep], length(wanted))
}

# The two-letter codes of ISO 3166-1 that OpenAlex writes for a country, in the names the other databases and
# country_extract() use.
.oa_countries <- c(
  AD = "Andorra", AE = "United Arab Emirates", AF = "Afghanistan", AG = "Antigua and Barbuda", AI = "Anguilla",
  AL = "Albania", AM = "Armenia", AO = "Angola", AQ = "Antarctica", AR = "Argentina", AS = "American Samoa",
  AT = "Austria", AU = "Australia", AW = "Aruba", AX = "Aland Islands", AZ = "Azerbaijan",
  BA = "Bosnia and Herzegovina", BB = "Barbados", BD = "Bangladesh", BE = "Belgium", BF = "Burkina Faso",
  BG = "Bulgaria", BH = "Bahrain", BI = "Burundi", BJ = "Benin", BL = "Saint Barthelemy", BM = "Bermuda",
  BN = "Brunei", BO = "Bolivia", BQ = "Bonaire", BR = "Brazil", BS = "Bahamas", BT = "Bhutan", BV = "Bouvet Island",
  BW = "Botswana", BY = "Belarus", BZ = "Belize", CA = "Canada", CC = "Cocos Islands",
  CD = "Democratic Republic of the Congo", CF = "Central African Republic", CG = "Congo", CH = "Switzerland",
  CI = "Cote d'Ivoire", CK = "Cook Islands", CL = "Chile", CM = "Cameroon", CN = "China", CO = "Colombia",
  CR = "Costa Rica", CU = "Cuba", CV = "Cape Verde", CW = "Curacao", CX = "Christmas Island", CY = "Cyprus",
  CZ = "Czech Republic", DE = "Germany", DJ = "Djibouti", DK = "Denmark", DM = "Dominica", DO = "Dominican Republic",
  DZ = "Algeria", EC = "Ecuador", EE = "Estonia", EG = "Egypt", EH = "Western Sahara", ER = "Eritrea", ES = "Spain",
  ET = "Ethiopia", FI = "Finland", FJ = "Fiji", FK = "Falkland Islands", FM = "Micronesia", FO = "Faroe Islands",
  FR = "France", GA = "Gabon", GB = "United Kingdom", GD = "Grenada", GE = "Georgia", GF = "French Guiana",
  GG = "Guernsey", GH = "Ghana", GI = "Gibraltar", GL = "Greenland", GM = "Gambia", GN = "Guinea", GP = "Guadeloupe",
  GQ = "Equatorial Guinea", GR = "Greece", GS = "South Georgia and the South Sandwich Islands", GT = "Guatemala",
  GU = "Guam", GW = "Guinea-Bissau", GY = "Guyana", HK = "Hong Kong", HM = "Heard Island and McDonald Islands",
  HN = "Honduras", HR = "Croatia", HT = "Haiti", HU = "Hungary", ID = "Indonesia", IE = "Ireland", IL = "Israel",
  IM = "Isle of Man", IN = "India", IO = "British Indian Ocean Territory", IQ = "Iraq", IR = "Iran", IS = "Iceland",
  IT = "Italy", JE = "Jersey", JM = "Jamaica", JO = "Jordan", JP = "Japan", KE = "Kenya", KG = "Kyrgyzstan",
  KH = "Cambodia", KI = "Kiribati", KM = "Comoros", KN = "Saint Kitts and Nevis", KP = "North Korea",
  KR = "South Korea", KW = "Kuwait", KY = "Cayman Islands", KZ = "Kazakhstan", LA = "Laos", LB = "Lebanon",
  LC = "Saint Lucia", LI = "Liechtenstein", LK = "Sri Lanka", LR = "Liberia", LS = "Lesotho", LT = "Lithuania",
  LU = "Luxembourg", LV = "Latvia", LY = "Libya", MA = "Morocco", MC = "Monaco", MD = "Moldova", ME = "Montenegro",
  MF = "Saint Martin", MG = "Madagascar", MH = "Marshall Islands", MK = "North Macedonia", ML = "Mali",
  MM = "Myanmar", MN = "Mongolia", MO = "Macao", MP = "Northern Mariana Islands", MQ = "Martinique",
  MR = "Mauritania", MS = "Montserrat", MT = "Malta", MU = "Mauritius", MV = "Maldives", MW = "Malawi",
  MX = "Mexico", MY = "Malaysia", MZ = "Mozambique", "NA" = "Namibia", NC = "New Caledonia", NE = "Niger",
  NF = "Norfolk Island", NG = "Nigeria", NI = "Nicaragua", NL = "Netherlands", NO = "Norway", NP = "Nepal",
  NR = "Nauru", NU = "Niue", NZ = "New Zealand", OM = "Oman", PA = "Panama", PE = "Peru", PF = "French Polynesia",
  PG = "Papua New Guinea", PH = "Philippines", PK = "Pakistan", PL = "Poland", PM = "Saint Pierre and Miquelon",
  PN = "Pitcairn", PR = "Puerto Rico", PS = "Palestine", PT = "Portugal", PW = "Palau", PY = "Paraguay",
  QA = "Qatar", RE = "Reunion", RO = "Romania", RS = "Serbia", RU = "Russia", RW = "Rwanda", SA = "Saudi Arabia",
  SB = "Solomon Islands", SC = "Seychelles", SD = "Sudan", SE = "Sweden", SG = "Singapore", SH = "Saint Helena",
  SI = "Slovenia", SJ = "Svalbard and Jan Mayen", SK = "Slovakia", SL = "Sierra Leone", SM = "San Marino",
  SN = "Senegal", SO = "Somalia", SR = "Suriname", SS = "South Sudan", ST = "Sao Tome and Principe",
  SV = "El Salvador", SX = "Sint Maarten", SY = "Syria", SZ = "Eswatini", TC = "Turks and Caicos Islands",
  TD = "Chad", TF = "French Southern Territories", TG = "Togo", TH = "Thailand", TJ = "Tajikistan", TK = "Tokelau",
  TL = "Timor-Leste", TM = "Turkmenistan", TN = "Tunisia", TO = "Tonga", TR = "Turkey", TT = "Trinidad and Tobago",
  TV = "Tuvalu", TW = "Taiwan", TZ = "Tanzania", UA = "Ukraine", UG = "Uganda",
  UM = "United States Minor Outlying Islands", US = "United States", UY = "Uruguay", UZ = "Uzbekistan",
  VA = "Vatican City", VC = "Saint Vincent and the Grenadines", VE = "Venezuela", VG = "Virgin Islands (British)",
  VI = "Virgin Islands (U.S.)", VN = "Vietnam", VU = "Vanuatu", WF = "Wallis and Futuna", WS = "Samoa",
  XK = "Kosovo", YE = "Yemen", YT = "Mayotte", ZA = "South Africa", ZM = "Zambia", ZW = "Zimbabwe")

# Each two-letter code of a cell written as the name of its country; the separators ("; ", " | ") and a code
# that is no country stay as written.
.oa_country_names <- function(cells) {
  cells <- as.character(cells)
  coded <- !is.na(cells) & grepl("\\b[A-Z]{2}\\b", cells, perl = TRUE)
  if (!any(coded)) return(cells)
  found <- regmatches(cells[coded], gregexpr("\\b[A-Z]{2}\\b", cells[coded], perl = TRUE))
  regmatches(cells[coded], gregexpr("\\b[A-Z]{2}\\b", cells[coded], perl = TRUE)) <- lapply(found, \(codes) {
    ifelse(codes %in% names(.oa_countries), .oa_countries[codes], codes)
  })
  cells
}

# ---- JSON --------------------------------------------------------------------------------

# A value inside nested lists, NA when a step is missing: .oa_get(work, "primary_location", "source", "display_name").
.oa_get <- function(x, ...) {
  value <- Reduce(\(at, step) if (is.list(at) && !is.null(at[[step]])) at[[step]] else NULL, list(...), x)
  if (is.null(value) || length(value) == 0L) return(NA_character_)
  if (is.list(value)) value <- unlist(value, use.names = FALSE)
  if (length(value) == 0L) return(NA_character_)
  as.character(value[1L])
}

# The works of a JSON file: a page of the API ({"results": [...]}), a list of works, one work, or JSON lines
# (one work per line, as the OpenAlex snapshot writes them). Crossref's {"message": {"items": [...]}} too.
.oa_json_works <- function(file, what) {
  .bb_needs_package("jsonlite", sprintf("reading %s JSON", what))
  # The text is repaired after the JSON is read, value by value: a letter written as a code may be a quotation
  # mark ("&#34;"), which would end the value it is in if it were written out before.
  lines <- .rd_lines(file, repair = FALSE)
  lines <- lines[nzchar(trimws(lines))]
  json_lines <- length(lines) > 1L && all(grepl("^\\{.*\\}$", trimws(lines)))
  parsed <- if (json_lines) lapply(lines, jsonlite::fromJSON, simplifyVector = FALSE) else {
    jsonlite::fromJSON(paste(lines, collapse = "\n"), simplifyVector = FALSE)
  }
  changed <- 0L
  parsed <- rapply(parsed, \(value) {
    repaired <- .rd_repair(value)
    changed <<- changed + attr(repaired, "repaired")
    as.character(repaired)
  }, classes = "character", how = "replace")
  .rd_repair_said(changed, file, "values")
  if (!is.null(parsed$message)) parsed <- parsed$message
  if (!is.null(parsed$items)) parsed <- parsed$items
  if (!is.null(parsed$results)) parsed <- parsed$results
  # One work alone.
  if (!is.null(names(parsed)) && (!is.null(parsed$id) || !is.null(parsed$DOI))) parsed <- list(parsed)
  if (length(parsed) == 0L) .bad_input(sprintf("no %s work found in %s", what, file))
  parsed
}

# The abstract OpenAlex gives as an inverted index (word -> places) written as text again.
.oa_abstract <- function(index) {
  if (is.null(index) || length(index) == 0L) return(NA_character_)
  at <- unlist(index, use.names = FALSE)
  words <- rep(names(index), lengths(index))
  paste(words[order(at)], collapse = " ")
}

.oa_json_tidy <- function(file) {
  works <- .oa_json_works(file, "OpenAlex")
  one <- \(work) {
    authorships <- work$authorships %||% list()
    each <- \(f) vapply(authorships, f, character(1))
    institutions <- unlist(lapply(authorships, \(a) vapply(a$institutions %||% list(), \(i) .oa_get(i, "display_name"), character(1))))
    # The countries of each author, "FI | SE" for an author in two.
    countries <- each(\(a) {
      codes <- unlist(a$countries %||% list())
      if (length(codes)) paste(unique(codes), collapse = " | ") else ""
    })
    # The institutions of each author, "A | B" for an author at two: `institutions` names those of the paper, each
    # once, and does not say whose they are.
    housed <- each(\(a) {
      named <- vapply(a$institutions %||% list(), \(i) .oa_get(i, "display_name"), character(1))
      paste(gsub("[;|]", ",", unique(named[!is.na(named) & nzchar(named)])), collapse = " | ")
    })
    raw_affiliations <- unlist(lapply(authorships, \(a) unlist(a$raw_affiliation_strings %||% list())))
    keywords <- vapply(work$keywords %||% list(), \(k) .oa_get(k, "display_name"), character(1))
    concepts <- vapply(work$concepts %||% list(), \(k) .oa_get(k, "display_name"), character(1))
    topics <- vapply(work$topics %||% list(), \(k) .oa_get(k, "display_name"), character(1))
    # The funders: `funders` in the works of today, `grants` in those of earlier versions of the API.
    funders <- c(vapply(work$funders %||% list(), \(g) .oa_get(g, "display_name"), character(1)),
                 vapply(work$grants %||% list(), \(g) .oa_get(g, "funder_display_name"), character(1)))
    # The corresponding authors are those OpenAlex flags, by their place among the authors: a flagged author
    # with no name written is still the corresponding author, and the country is that author's.
    is_corresponding <- vapply(authorships, \(a) isTRUE(a$is_corresponding), logical(1))
    display_names <- each(\(a) .oa_get(a, "author", "display_name"))
    corresponding <- display_names[is_corresponding]
    # The country of the corresponding author: the first country of the first author flagged as corresponding
    # who has one; where no such author has a country, that of the first author who has one.
    first_country <- sub(" [|].*$", "", countries)
    flagged <- which(is_corresponding & nzchar(first_country))
    placed <- which(nzchar(first_country))
    corresponding_country <- if (length(flagged)) first_country[flagged[1L]] else if (length(placed)) first_country[placed[1L]] else NA_character_
    country_inferred <- length(flagged) == 0L && length(placed) > 0L
    list(source_id = .oa_get(work, "id"), title = .oa_first(.oa_get(work, "title"), .oa_get(work, "display_name")),
         year = .oa_get(work, "publication_year"), publication_date = .oa_get(work, "publication_date"),
         journal = .oa_get(work, "primary_location", "source", "display_name"),
         issn = .oa_get(work, "primary_location", "source", "issn_l"), type = .oa_get(work, "type"),
         language = .oa_get(work, "language"), doi = .oa_get(work, "doi"),
         cited_by_count = .oa_get(work, "cited_by_count"),
         volume = .oa_get(work, "biblio", "volume"), issue = .oa_get(work, "biblio", "issue"),
         page_start = .oa_get(work, "biblio", "first_page"), page_end = .oa_get(work, "biblio", "last_page"),
         # One place per author, empty for an author with no name, as for the identifiers and the countries.
         authors_raw = .rd_positional(display_names),
         author_ids = .rd_positional(each(\(a) .oa_get(a, "author", "id"))),
         orcids = .rd_positional(each(\(a) .oa_get(a, "author", "orcid"))),
         corresponding_authors = .rd_join(corresponding),
         institutions = .rd_join(unique(institutions)),
         author_institutions = if (any(nzchar(housed))) paste(housed, collapse = "; ") else NA_character_,
         country = if (any(nzchar(countries))) paste(countries, collapse = "; ") else NA_character_,
         corresponding_country = corresponding_country, corresponding_country_inferred = country_inferred,
         addresses = .rd_join(unique(raw_affiliations)),
         keywords = .rd_join(keywords), concepts = .rd_join(concepts), topics = .rd_join(topics),
         funding_details = .rd_join(unique(funders)),
         references = .rd_join(sub("^https?://openalex\\.org/", "", unlist(work$referenced_works %||% list()))),
         reference_count = .oa_get(work, "referenced_works_count"),
         open_access = .oa_get(work, "open_access", "oa_status"),
         pmid = sub("^.*/", "", .oa_get(work, "ids", "pmid")),
         abstract = .oa_abstract(work$abstract_inverted_index))
  }
  papers <- as.data.frame(do.call(rbind, lapply(works, \(w) unlist(one(w)))), stringsAsFactors = FALSE)
  papers$doi <- .rd_bare_doi(papers$doi)
  papers$country_codes <- papers$country
  papers$country <- .oa_country_names(papers$country)
  # The countries are stated author by author: country_extract() keeps them instead of reading the addresses.
  papers$country_source <- ifelse(is.na(papers$country), NA_character_, "authors")
  papers$corresponding_country <- .oa_country_names(papers$corresponding_country)
  # Which records take the country of the first author who has one, because no author with a country is flagged:
  # kept record by record (TRUE, FALSE for a flagged author's country, NA without a country), and counted.
  papers$corresponding_country_inferred <- ifelse(is.na(papers$corresponding_country), NA,
                                                  papers$corresponding_country_inferred %in% "TRUE")
  inferred <- sum(papers$corresponding_country_inferred %in% TRUE)
  stated <- sum(!is.na(papers$corresponding_country)) - inferred
  # An export made without the authors still reads: it has no authors.
  named <- .oa_authors(papers$authors_raw %||% rep(NA_character_, nrow(papers)))
  papers$authors <- named$authors
  papers <- .oa_unmarked_names(papers)
  .rd_finish(papers, file, "OpenAlex", length(unique(unlist(lapply(works, names)))),
             c("`references` are the OpenAlex IDs of the cited works", "`doi` without https://doi.org/",
               "`author_institutions` has one entry per author, \"A | B\" for an author at two institutions",
               "`country` has one entry per author, the names of the two-letter codes OpenAlex writes (as exported in `country_codes`)",
               sprintf("`corresponding_country`: of the author flagged as corresponding in %s papers, of the first author with a country in %s (`corresponding_country_inferred` says which)",
                       format(stated, big.mark = ","), format(inferred, big.mark = ",")),
               named$note))
}

# The first value that is not missing.
.oa_first <- function(a, b) if (length(a) == 0L || is.na(a)) b else a
