# Reading a Scopus BibTeX export. The reader copies: every record and every
# field is kept as the file states it, under a tidy name. What it works out (the
# full names in `authors`, the year as a number, the citation count and the
# open-access status from `note`) is said in its message, with the field as
# exported kept beside it. What has to be worked out from the text (countries,
# duplicates) is the work of verbs the user calls, each of which says what it did.

# Scopus field -> tidy name. A field not listed keeps its own name.
.sc_fields <- c(title = "title", year = "year", journal = "journal", abbrev_source_title = "journal_short",
                volume = "volume", number = "issue", pages = "pages", doi = "doi", url = "url",
                abstract = "abstract", author_keywords = "keywords", keywords = "keywords_plus",
                type = "type", publication_stage = "publication_stage", language = "language",
                publisher = "publisher", issn = "issn", isbn = "isbn", coden = "coden", pmid = "pmid",
                editor = "editors", affiliations = "addresses", correspondence_address = "correspondence",
                source = "database", note = "note", author = "authors_raw", id = "id_raw")

.sc_is_scopus_bib <- function(file) {
  top <- readLines(file, n = 40L, warn = FALSE, encoding = "UTF-8")
  any(grepl("^@[A-Za-z]+\\{", top)) && (any(trimws(top) == "Scopus") || any(grepl("source = \\{Scopus\\}", top)))
}

# Every record and field of a BibTeX file as Scopus writes it: a field starts a
# line with its name and " = {", and may run over several lines; a record ends
# with a line that is "}" and is followed by the next record or by nothing.
.sc_parse <- function(file) {
  lines <- .rd_repaired(enc2utf8(readLines(file, warn = FALSE, encoding = "UTF-8")), file, "lines")
  entry_start <- grepl("^@[A-Za-z]+\\{", lines)
  if (!any(entry_start)) .bad_input(sprintf("no BibTeX record found in %s", file))
  # A field name may hold digits and spaces ("funding_text 1").
  field_start <- grepl("^[\\t ]+[A-Za-z][^={}]*? = \\{", lines, perl = TRUE) & !entry_start
  # A "}" alone closes a record only when a record or the end of the file follows:
  # the same line inside an abstract is text.
  written <- which(nzchar(trimws(lines)))
  follows <- rep(NA_integer_, length(lines))
  follows[written] <- c(written[-1L], NA_integer_)
  entry_end <- lines == "}" & (is.na(follows) | entry_start[follows])
  entry_end[is.na(entry_end)] <- FALSE
  entry <- cumsum(entry_start)
  field <- cumsum(field_start | entry_start | entry_end)
  inside <- !(entry_start | entry_end) & entry > 0L & field %in% field[field_start]
  value <- vapply(split(lines[inside], field[inside]), paste, character(1), collapse = " ")
  starts <- which(field_start)
  name <- trimws(sub("^[\\t ]+([A-Za-z][^={}]*?) = \\{.*$", "\\1", lines[starts], perl = TRUE))
  name <- gsub("[^A-Za-z0-9]+", "_", name)
  value <- sub("^[\\t ]+[A-Za-z][^={}]*? = \\{", "", value, perl = TRUE)
  value <- sub("\\},?[[:space:]]*$", "", value)
  value[!nzchar(trimws(value))] <- NA_character_
  record <- entry[starts]
  # A field written twice in one record: both values are kept, in order.
  slot <- paste(record, name)
  repeated <- sum(duplicated(slot) & !is.na(value))
  if (repeated > 0L) {
    joined <- vapply(split(value[!is.na(value)], factor(slot[!is.na(value)], levels = unique(slot))), paste,
                     character(1), collapse = "; ")
    first <- !duplicated(slot)
    record <- record[first]
    name <- name[first]
    value <- unname(joined[slot[first]])
  }
  records <- sum(entry_start)
  columns <- unique(name)
  filled <- matrix(NA_character_, nrow = records, ncol = length(columns), dimnames = list(NULL, columns))
  filled[cbind(record, match(name, columns))] <- value
  raw <- as.data.frame(filled, stringsAsFactors = FALSE, check.names = FALSE)
  raw$source_id <- sub("^@[A-Za-z]+\\{(.*?),?[[:space:]]*$", "\\1", lines[entry_start])
  raw$entry_type <- sub("^@([A-Za-z]+)\\{.*$", "\\1", lines[entry_start])
  header <- lines[seq_len(which(entry_start)[1L] - 1L)]
  exported <- grep("^EXPORT DATE:", header, value = TRUE)
  raw$export_date <- if (length(exported)) trimws(sub("^EXPORT DATE:", "", exported[1L])) else NA_character_
  attr(raw, "repeated") <- repeated
  raw
}

# The file under tidy names. Three things are read out of a field that states
# them, and the field itself is kept: the authors as a list (BibTeX separates
# them with " and "), the citation count and the open-access status (both
# written in `note`). A year that is not a number is left missing and counted.
.sc_tidy <- function(raw, file) {
  fields <- ncol(raw) - 3L
  repeated <- attr(raw, "repeated")
  known <- names(raw) %in% names(.sc_fields)
  names(raw)[known] <- .sc_fields[names(raw)[known]]
  have <- \(column) if (column %in% names(raw)) raw[[column]] else rep(NA_character_, nrow(raw))
  papers <- raw
  # Scopus writes some ampersands as "& amp;". Its ";" would cut an address or a
  # list of keywords in two, so the sign is written "&"; the message counts them.
  mangled <- vapply(papers, \(column) sum(grepl("& ?amp;", column)), integer(1))
  papers[mangled > 0L] <- lapply(papers[mangled > 0L], \(column) gsub("& ?amp;", "&", column))
  raw[names(papers)] <- papers
  written_year <- have("year")
  # The years and the citation counts are read by the rules of every reader (.rd_years(), .rd_count()).
  years <- .rd_years(written_year)
  papers$year <- years$year
  unread <- years$unread
  if (years$keep_raw) papers$year_raw <- written_year
  # Each person under the full name, given names first; the names as exported stay in `authors_raw`, the names
  # with initials as Scopus writes them ("Saqr M.") in `authors_short`, as the CSV reader gives them.
  listed <- gsub(" and ", "; ", have("authors_raw"), fixed = TRUE)
  papers$authors <- .bb_plain_names(.bb_full_names(listed))
  papers$authors_short <- .rd_short_names(listed)
  # The first and last pages of "469-482", and the article number under the name the other readers give it.
  pages <- have("pages")
  papers$page_start <- ifelse(is.na(pages), NA_character_, trimws(sub("[-\u2013].*$", "", pages)))
  papers$page_end <- ifelse(!is.na(pages) & grepl("[-\u2013]", pages), trimws(sub("^.*[-\u2013]", "", pages)), NA_character_)
  if ("art_number" %in% names(papers)) papers$article_number <- papers$art_number
  note <- have("note")
  # The whole of what is written as the count, up to the next ";" or space: "1.9" is no count, not a count of 1.
  counted <- grepl("Cited by: [^;[:space:]]", note)
  written_count <- ifelse(counted, sub("^.*Cited by: ([^;[:space:]]+).*$", "\\1", note), NA_character_)
  counts <- .rd_count(written_count)
  papers$cited_by_count <- counts$count
  if (any(counts$unread)) papers$cited_by_count_raw <- written_count
  open <- trimws(sub("^;", "", trimws(sub("Cited by: [^;[:space:]]+", "", note))))
  papers$open_access <- ifelse(!is.na(open) & nzchar(open), open, NA_character_)
  papers$file <- basename(file)
  if ("references" %in% names(papers)) papers$references <- .rf_scopus_repair(papers$references)$references
  order <- c("title", "year", "journal", "type", "authors", "authors_short", "keywords", "keywords_plus", "addresses",
             "correspondence", "cited_by_count", "open_access", "doi", "abstract")
  papers <- papers[c(intersect(order, names(papers)), setdiff(names(papers), order))]
  uncounted <- sum(!counted & !is.na(note))
  message(sprintf("data_read: %s: %s%s%s%s%s", basename(file), .rd_summary(papers, fields, "fields"),
                  if (unread > 0L) sprintf("; %d years not a number, kept in year_raw", unread) else "",
                  if (any(counts$unread)) paste0("; ", sprintf(.rd_count_said, sum(counts$unread))) else "",
                  if (repeated > 0L) sprintf("; %d fields written twice, both values kept", repeated) else "",
                  if (uncounted > 0L) sprintf("; %d notes without a citation count", uncounted) else ""))
  attr(papers, "repeated") <- NULL
  papers
}

# ---- what the text of the addresses says, worked out on request -------------------

# Names of countries as bibliographic databases write them.
.sc_countries <- c(
  "Afghanistan", "Albania", "Algeria", "Andorra", "Angola", "Antigua and Barbuda", "Argentina", "Armenia",
  "Australia", "Austria", "Azerbaijan", "Bahamas", "Bahrain", "Bangladesh", "Barbados", "Belarus", "Belgium",
  "Belize", "Benin", "Bhutan", "Bolivia", "Bosnia and Herzegovina", "Botswana", "Brazil", "Brunei Darussalam",
  "Brunei", "Bulgaria", "Burkina Faso", "Burundi", "Cabo Verde", "Cape Verde", "Cambodia", "Cameroon", "Canada",
  "Central African Republic", "Chad", "Chile", "China", "Colombia", "Comoros", "Congo",
  "Democratic Republic of the Congo", "Democratic Republic Congo", "Costa Rica", "Cote d'Ivoire", "C\u00f4te d'Ivoire", "Croatia", "Cuba",
  "Cyprus", "Czech Republic", "Czechia", "Denmark", "Djibouti", "Dominica", "Dominican Republic", "Ecuador",
  "Egypt", "El Salvador", "Equatorial Guinea", "Eritrea", "Estonia", "Eswatini", "Swaziland", "Ethiopia", "Fiji",
  "Finland", "France", "Gabon", "Gambia", "Georgia", "Germany", "Ghana", "Greece", "Grenada", "Guatemala",
  "Guinea", "Guinea-Bissau", "Guyana", "Haiti", "Honduras", "Hong Kong", "Hungary", "Iceland", "India",
  "Indonesia", "Iran", "Iraq", "Ireland", "Israel", "Italy", "Jamaica", "Japan", "Jordan", "Kazakhstan", "Kenya",
  "Kiribati", "Kosovo", "Kuwait", "Kyrgyzstan", "Laos", "Lao People's Democratic Republic", "Latvia", "Lebanon",
  "Lesotho", "Liberia", "Libya", "Libyan Arab Jamahiriya", "Liechtenstein", "Lithuania", "Luxembourg", "Macao",
  "Macau", "Madagascar", "Malawi", "Malaysia", "Maldives", "Mali", "Malta", "Marshall Islands", "Mauritania",
  "Mauritius", "Mexico", "Micronesia", "Moldova", "Monaco", "Mongolia", "Montenegro", "Morocco", "Mozambique",
  "Myanmar", "Namibia", "Nauru", "Nepal", "Netherlands", "New Zealand", "Nicaragua", "Niger", "Nigeria",
  "North Korea", "North Macedonia", "Macedonia", "Norway", "Oman", "Pakistan", "Palau", "Palestine", "Panama",
  "Papua New Guinea", "Paraguay", "Peru", "Philippines", "Poland", "Portugal", "Puerto Rico", "Qatar", "Romania",
  "Russian Federation", "Russia", "Rwanda", "Saint Kitts and Nevis", "Saint Lucia",
  "Saint Vincent and the Grenadines", "Samoa", "San Marino", "Sao Tome and Principe", "Saudi Arabia", "Senegal",
  "Serbia", "Seychelles", "Sierra Leone", "Singapore", "Slovakia", "Slovenia", "Solomon Islands", "Somalia",
  "South Africa", "South Korea", "South Sudan", "Spain", "Sri Lanka", "Sudan", "Suriname", "Sweden",
  "Switzerland", "Syrian Arab Republic", "Syria", "Taiwan", "Tajikistan", "Tanzania", "Thailand", "Timor-Leste",
  "Togo", "Tonga", "Trinidad and Tobago", "Tunisia", "Turkey", "T\u00fcrkiye", "Turkiye", "Turkmenistan", "Tuvalu",
  "Uganda", "Ukraine", "United Arab Emirates", "United Kingdom", "United States", "Uruguay", "Uzbekistan",
  "Vanuatu", "Vatican City", "Venezuela", "Viet Nam", "Vietnam", "Yemen", "Zambia", "Zimbabwe",
  # Territories written where a country would be.
  "American Samoa", "Aruba", "Bermuda", "Cayman Islands", "Curacao", "Cura\u00e7ao", "Faroe Islands",
  "French Guiana", "French Polynesia", "Gibraltar", "Greenland", "Guadeloupe", "Guam", "Guernsey", "Isle of Man",
  "Jersey", "Martinique", "New Caledonia", "Northern Mariana Islands", "Reunion", "R\u00e9union",
  "Virgin Islands (U.S.)", "Virgin Islands (British)",
  # Countries as Web of Science and PubMed write them in addresses.
  "USA", "England", "Scotland", "Wales", "North Ireland", "Northern Ireland", "Peoples R China",
  "U Arab Emirates", "Rep Congo", "Dem Rep Congo", "Cote Ivoire", "Bosnia & Herceg", "Trinidad Tobago",
  "Papua N Guinea", "Antigua & Barbu", "St Kitts & Nevi", "St Lucia", "St Vincent", "Sao Tome & Prin",
  "Central Afr Rep", "Guinea Bissau", "Marshall Island", "Solomon Islands", "Fr Polynesia", "Turks & Caicos",
  "Vatican", "Byelarus", "Rep Georgia", "Kyrgyzstan", "Timor Leste", "Neth Antilles", "Korea", "UK",
  "The Netherlands")

# ---- one name for each country ---------------------------------------------------

# The name a country is written under (that of the OpenAlex reader), and the other names databases write: Scopus
# "United States", Web of Science "USA" and "Peoples R China". The four nations of the United Kingdom, which Web of
# Science writes as countries, are the United Kingdom, as in country_collaboration() and on the map.
.sc_country_names <- list(
  "United States" = c("USA", "United States of America", "U.S.A.", "US"),
  "United Kingdom" = c("UK", "Great Britain", "England", "Scotland", "Wales", "North Ireland", "Northern Ireland"),
  "China" = c("Peoples R China", "People's Republic of China", "P.R. China", "PR China"),
  "Netherlands" = c("The Netherlands"),
  "Russia" = c("Russian Federation"),
  "Vietnam" = c("Viet Nam"),
  "Turkey" = c("Turkiye", "T\u00fcrkiye", "T\u00dcRK\u0130YE"),
  "South Korea" = c("Korea", "Republic of Korea"),
  "Czech Republic" = c("Czechia"),
  "North Macedonia" = c("Macedonia"),
  "United Arab Emirates" = c("U Arab Emirates"),
  "Syria" = c("Syrian Arab Republic"),
  "Brunei" = c("Brunei Darussalam"),
  "Cape Verde" = c("Cabo Verde"),
  "Iran" = c("Iran, Islamic Republic of"),
  "Cote d'Ivoire" = c("C\u00f4te d'Ivoire", "Cote Ivoire"),
  "Eswatini" = c("Swaziland"),
  "Laos" = c("Lao People's Democratic Republic"),
  "Libya" = c("Libyan Arab Jamahiriya"),
  "Macao" = c("Macau"),
  "Curacao" = c("Cura\u00e7ao"),
  "Reunion" = c("R\u00e9union"),
  "Congo" = c("Rep Congo"),
  "Democratic Republic of the Congo" = c("Democratic Republic Congo", "Dem Rep Congo"),
  "Bosnia and Herzegovina" = c("Bosnia & Herceg"),
  "Trinidad and Tobago" = c("Trinidad Tobago"),
  "Papua New Guinea" = c("Papua N Guinea"),
  "Antigua and Barbuda" = c("Antigua & Barbu"),
  "Saint Kitts and Nevis" = c("St Kitts & Nevi"),
  "Saint Lucia" = c("St Lucia"),
  "Saint Vincent and the Grenadines" = c("St Vincent"),
  "Sao Tome and Principe" = c("Sao Tome & Prin"),
  "Central African Republic" = c("Central Afr Rep"),
  "Guinea-Bissau" = c("Guinea Bissau"),
  "Marshall Islands" = c("Marshall Island"),
  "French Polynesia" = c("Fr Polynesia"),
  "Turks and Caicos Islands" = c("Turks & Caicos"),
  "Vatican City" = c("Vatican"),
  "Belarus" = c("Byelarus"),
  "Georgia" = c("Rep Georgia"),
  "Timor-Leste" = c("Timor Leste"))

# The countries of each cell under one name; a cell without another name in it stays as written.
.sc_one_country_name <- function(cells, sep = ";") {
  cells <- as.character(cells)
  other <- toupper(unlist(.sc_country_names, use.names = FALSE))
  name <- rep.int(names(.sc_country_names), lengths(.sc_country_names))
  distinct <- unique(cells[!is.na(cells)])
  # With `sep` after the cell, strsplit() keeps an empty last place (an author without a country).
  entries <- lapply(strsplit(paste0(distinct, sep), sep, fixed = TRUE), \(entry) strsplit(paste0(entry, "|"), "|", fixed = TRUE))
  named <- vapply(entries, \(cell) any(toupper(trimws(unlist(cell))) %in% other), logical(1))
  distinct_named <- distinct
  distinct_named[named] <- vapply(entries[named], \(cell) {
    paste(vapply(cell, \(places) {
      places <- trimws(places)
      at <- match(toupper(places), other)
      paste(unique(ifelse(is.na(at), places, name[at])), collapse = " | ")
    }, character(1)), collapse = paste0(sep, " "))
  }, character(1))
  distinct_named[match(cells, distinct)]
}

# The last part of an address ("..., Vilnius, 10223, Lithuania").
# Web of Science writes a United States address with the state and the postcode before the country ("Stanford,
# CA 94305 USA"), and ends an address with a full stop: the country is the last word there.
.sc_last_part <- function(address) {
  last <- trimws(sub("\\.$", "", trimws(sub("^.*,", "", address, perl = TRUE))))
  sub("^[A-Z]{2}(?: [0-9]{5}(?:-[0-9]{4})?)? USA$", "USA", last, perl = TRUE)
}

#' Read the country of each author from the addresses
#'
#' @description
#' `country_extract()` reads the country at the end of each address of a
#' bibliography and adds two columns: `country`, in which a country is
#' written once for every author who is there, and `corresponding_country`,
#' the corresponding author's. A Scopus or Web of Science record states
#' addresses, not countries, so this is the step that the country counts of
#' [keyword_descriptives()] and [country_collaboration()] need. An ending that is not the name of
#' a country is left out and reported.
#'
#' @details
#' The country of an address is its last part after a comma, without a
#' final full stop; a United States address of Web of Science that ends in
#' a state and a postcode (`"Stanford, CA 94305 USA"`) gives `USA`. It is
#' a country when it is, in any capitals, one of the names the package
#' holds (the countries, some territories, and the short forms Web of
#' Science and PubMed write, such as `Peoples R China`) or one of `known`.
#' A country is written under one name whatever the database: `USA` and
#' `United States` are `United States`; `England`, `Scotland`, `Wales` and
#' `Northern Ireland` are `United Kingdom`.
#' Names are kept as written: `Turkey` and `Türkiye` stay two names, as do
#' `USA` and `United States`.
#'
#' `country` has one entry per author, in the order of `authors`: for three
#' authors in Switzerland, Germany and Germany it is
#' `Switzerland; Germany; Germany`. It is what fractional counting shares a
#' paper among (`country_descriptives(counting = "fractional")`).
#' An author at addresses in two countries has both (`Finland | Sweden`);
#' an author without a stated country has an empty entry. That needs the
#' data to state which author is at which address (the columns
#' `authors_with_addresses` and `authors_short`, which [data_read()] makes
#' where the export states it; see its help). Without them `country` has
#' one entry per address, in the order of the addresses, and a message says
#' so.
#'
#' `corresponding_country` is the country of the correspondence address:
#' the part of `correspondence` before `email:`, read as an address. It is
#' the measure bibliometrix uses and the default
#' way of counting countries. A paper without a country there takes the
#' country of its first address (`infer = TRUE`), and the message counts how
#' many were inferred. The first address is usually, but not always, the
#' corresponding author's: in one Scopus corpus of 5,602 papers that state
#' both, they agreed in 97 percent of them.
#' `corresponding_country_inferred` says for each paper which of the two it
#' is.
#'
#' Countries a database states author by author are evidence that a list
#' of addresses cannot better, and are kept. A record of the OpenAlex API
#' (JSON) names the countries of each author and flags the corresponding
#' author ([data_read()] marks it `"authors"` in `country_source`): its
#' `country` and `corresponding_country` stay as read, and the addresses
#' are read only for a paper that has no country. One entry is filled
#' inside such a list: that of an author without a country, where the data
#' states which author is at which address and lists as many authors. A
#' corresponding country that was itself inferred (OpenAlex flags no
#' corresponding author in some records, and [data_read()] then takes the
#' first author with a country) gives way to a correspondence address that
#' states one. Other countries the data holds (Dimensions and the OpenAlex
#' CSV list them by organisation, not by author) are replaced by what the
#' addresses give and stay where the addresses give nothing.
#' `country_source` says for each paper where its countries come from.
#' Countries read from the addresses by an earlier call are read again, so
#' calling the function twice gives what calling it once gives.
#' `replace = TRUE` reads the addresses of every paper instead.
#'
#' @param data A bibliography with `addresses` (`C1`), as [data_read()]
#'   returns it, or a bibliometrix data frame.
#' @param corresponding `TRUE` (default) or `FALSE`: add the corresponding
#'   author's country as well.
#' @param infer `TRUE` (default) or `FALSE`: with `corresponding = TRUE`,
#'   give a paper without a country in its correspondence address the
#'   country of its first address. `FALSE` leaves it `NA`.
#' @param known A character vector of further names to accept as countries,
#'   beside the list the package holds. Default `NULL`.
#' @param sep The separator of the addresses of a paper, one string. Default
#'   `";"`.
#'
#' @param replace `FALSE` (default) or `TRUE`. `FALSE` keeps the countries
#'   a database states author by author, and any other country where the
#'   addresses give none. `TRUE` reads the addresses of every paper and
#'   replaces what the data held.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return The bibliography, tidy (a base `data.frame`, one row per paper),
#'   with four columns added, or written again when present: `country`;
#'   `country_source` (`"authors"` for countries a database states author
#'   by author, `"addresses"` for countries read here, `"stated"` for other
#'   countries the data held, `NA` for a paper without a country);
#'   `corresponding_country`; and `corresponding_country_inferred` (`FALSE`
#'   for a country stated for the corresponding author, `TRUE` for one
#'   inferred, `NA` for a paper without one). With `corresponding = FALSE`
#'   the last two are left as they are. A paper with no country found has
#'   `NA`. Messages say what `country` holds, count what was read and what
#'   was kept, and show up to three addresses whose ending is not a country.
#'   Raises `scientometrics_bad_input` for a bad `data`, `corresponding`,
#'   `infer`, `known`, `sep` or `replace`, and when there is no `addresses`
#'   column.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   addresses = c("University of Eastern Finland, Joensuu, Finland; UPM, Madrid, Spain",
#'                 "Stockholm University, Stockholm, Sweden"),
#'   correspondence = c(paste("M. Saqr; University of Eastern Finland, Joensuu, Finland;",
#'                            "email: m@example.org"), NA)
#' ))
#' country_extract(papers)
#' country_extract(papers, corresponding = FALSE)
#' # A name the list does not hold is accepted when it is given.
#' address <- data.frame(addresses = "Station, Ross Island, Antarctica")
#' station <- data_tidy(address)
#' country_extract(station, known = "Antarctica")
#' # Countries stated author by author are kept; `replace = TRUE` reads the addresses instead.
#' stated <- data_tidy(data.frame(addresses = "Aalto University, Espoo, Finland",
#'                                country = "Finland; Sweden", country_source = "authors"))
#' country_extract(stated)
#' country_extract(stated, replace = TRUE)
#' @seealso [data_read()]; [keyword_descriptives()] and [country_collaboration()], which count
#'   the countries; [data_clean()], which runs this step.
#' @export
country_extract <- function(data, corresponding = TRUE, infer = TRUE, known = NULL, sep = ";", replace = FALSE) {
  papers <- data_tidy(data)
  .bb_needs(papers, "addresses")
  .bb_one_string(sep, "sep")
  if (!isTRUE(corresponding) && !isFALSE(corresponding)) .bad_input("`corresponding` must be TRUE or FALSE")
  if (!isTRUE(infer) && !isFALSE(infer)) .bad_input("`infer` must be TRUE or FALSE")
  if (!isTRUE(replace) && !isFALSE(replace)) .bad_input("`replace` must be TRUE or FALSE")
  if (!(is.null(known) || (is.character(known) && !anyNA(known)))) .bad_input("`known` must be names of countries")
  accepted <- toupper(c(.sc_countries, known))
  is_country <- \(name) !is.na(name) & toupper(name) %in% accepted
  held <- \(column) if (column %in% names(papers)) as.character(papers[[column]]) else rep(NA_character_, nrow(papers))
  # What the data holds before, and where it is from (`country_source`). "authors": a database states the
  # countries author by author (the JSON of OpenAlex), which no list of addresses can better: kept. "addresses":
  # read here in an earlier call: read again. Anything else (a list of countries by organisation, as Dimensions
  # and the CSV of OpenAlex give, or a column of the user's) names no author: it stays where no address gives a
  # country, as it always did.
  before <- held("country")
  before[!is.na(before) & !grepl("[[:alpha:]]", before)] <- NA_character_
  from_addresses_before <- held("country_source") %in% "addresses"
  by_authors_before <- !is.na(before) & held("country_source") %in% "authors"
  # Without `country_source` (a selection of the columns, as in `computational_thinking`), countries with one entry
  # for each author in every paper are stated author by author too; a list of addresses cannot better them.
  by_author <- all(c("authors_with_addresses", "authors_short") %in% names(papers))
  by_count <- rep(FALSE, nrow(papers))
  if (!by_author && !"country_source" %in% names(papers) && "authors" %in% names(papers) && any(!is.na(before))) {
    both <- !is.na(before) & !is.na(papers$authors)
    if (any(both) && all(lengths(.oa_slots(before[both], sep)) == lengths(.oa_slots(papers$authors[both], sep))) &&
          any(grepl(sep, before[both], fixed = TRUE))) {
      by_authors_before <- by_count <- !is.na(before)
    }
  }
  pieces <- strsplit(as.character(papers$addresses), sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  address <- trimws(unlist(pieces, use.names = FALSE))
  ending <- .sc_last_part(address)
  read <- is_country(ending)
  if (by_author) {
    # One entry per author, where the data states which author is at which address.
    placed <- .sc_author_countries(papers, is_country, sep)
    found <- placed$countries
    message(sprintf(paste0("country_extract: `country` has one entry per author, in the order of the authors: ",
                           "the country of %s of %s authorships, in %s of %s papers"),
                    format(placed$placed, big.mark = ","), format(placed$authors, big.mark = ","),
                    format(sum(!is.na(found)), big.mark = ","), format(nrow(papers), big.mark = ",")))
  } else {
    # The data lists the paper's addresses only: one entry per address, in their order.
    entry <- ifelse(read, ending, "")
    found <- rep(NA_character_, nrow(papers))
    joined <- vapply(split(entry, paper), paste, character(1), collapse = "; ")
    found[as.integer(names(joined))] <- joined
    found[!grepl("[[:alpha:]]", found)] <- NA_character_
    message(sprintf(paste0("country_extract: the data does not state which author is at which address: `country` ",
                           "has one entry per address, not per author; %s of %s papers have a country"),
                    format(sum(!is.na(found)), big.mark = ","), format(nrow(papers), big.mark = ",")))
  }
  kept <- !replace & !is.na(before) & !from_addresses_before & (by_authors_before | is.na(found))
  # An entry stated for an author is never replaced. An author the database gives no country takes the one of
  # that author's address, which only the author-by-author reading can place; the countries of a list of
  # addresses belong to no author.
  stated <- if (by_author) .sc_fill_entries(before, found, kept & by_authors_before) else before
  papers$country <- .sc_one_country_name(ifelse(kept, stated, found), sep)
  papers$country_source <- ifelse(is.na(papers$country), NA_character_,
                                  ifelse(kept, ifelse(by_authors_before, "authors", "stated"), "addresses"))
  if (any(kept)) {
    message(sprintf(paste0("country_extract: the countries the data states are kept in %s of %s papers (%s of them stated ",
                           "author by author), and the addresses are read for the others (`country_source`); ",
                           "`replace = TRUE` reads every paper's addresses"),
                    format(sum(kept), big.mark = ","), format(nrow(papers), big.mark = ","),
                    format(sum(kept & by_authors_before), big.mark = ",")))
  }
  if (corresponding) {
    # The correspondence field: a name, the address, then an email. The address is
    # the part before the email; its last piece is the country.
    correspondence <- held("correspondence")
    written <- .sc_last_part(trimws(sub(";?[^;]*email:.*$", "", correspondence)))
    from_correspondence <- is_country(written)
    # The first address of each paper, all papers at once.
    first <- .sc_last_part(trimws(vapply(pieces, \(piece) if (length(piece)) piece[1L] else NA_character_, character(1))))
    from_first <- infer & !from_correspondence & is_country(first)
    # The country the data holds for the corresponding author. One with its provenance (`corresponding_country_inferred`
    # is TRUE or FALSE: the JSON of OpenAlex flags the corresponding author) stays, unless it was itself inferred
    # and a correspondence address now states one, or it came from the addresses in an earlier call. One of
    # unknown provenance stays where the addresses give none.
    held_country <- held("corresponding_country")
    provenance <- held("corresponding_country_inferred")
    held_inferred <- provenance %in% "TRUE"
    again <- replace | is.na(held_country) | from_addresses_before | (held_inferred & from_correspondence) |
      (is.na(provenance) & !by_count & (from_correspondence | from_first))
    papers$corresponding_country <- .sc_one_country_name(
      ifelse(again, ifelse(from_correspondence, written, ifelse(from_first, first, NA_character_)), held_country), sep)
    papers$corresponding_country_inferred <- ifelse(is.na(papers$corresponding_country), NA,
                                                    ifelse(again, from_first, held_inferred))
    message(sprintf("country_extract: `corresponding_country`: from the correspondence address in %s papers%s, missing in %s%s",
                    format(sum(again & from_correspondence), big.mark = ","),
                    if (infer) sprintf(", inferred from the first address in %s", format(sum(again & from_first), big.mark = ",")) else "",
                    format(sum(is.na(papers$corresponding_country)), big.mark = ","),
                    if (any(!again)) sprintf("; kept as the data states it in %s", format(sum(!again), big.mark = ",")) else ""))
  }
  unread <- address[!read & !is.na(address) & nzchar(address)]
  if (length(unread) > 0L) {
    examples <- utils::head(unique(unread), 3L)
    message(sprintf("country_extract: %s of %s addresses do not end in a country and give none, such as: %s",
                    format(length(unread), big.mark = ","), format(length(address), big.mark = ","),
                    paste(substr(examples, 1L, 70L), collapse = " | ")))
  }
  papers
}

# The entries of `stated` (one per author, "; " between them) with each empty one filled by the entry at the same
# place of `found`, in the cells `fill` marks. A cell is filled only where the two list as many entries, so that
# the n-th entry of both is the n-th author's; elsewhere the cell stays as stated.
.sc_fill_entries <- function(stated, found, fill, sep = ";") {
  ours <- .oa_slots(stated, sep)
  theirs <- .oa_slots(found, sep)
  fill <- fill & !is.na(stated) & !is.na(found) & lengths(ours) == lengths(theirs) &
    vapply(ours, \(entries) any(!nzchar(entries)), logical(1))
  stated[fill] <- vapply(which(fill), \(i) {
    paste(ifelse(nzchar(ours[[i]]), ours[[i]], theirs[[i]]), collapse = paste0(sep, " "))
  }, character(1))
  stated
}

# ---- repeated records, listed on request ------------------------------------------

#' List the records that may be one paper twice
#'
#' @description
#' `data_duplicates()` lists the pairs of records that share a DOI, or a title
#' and a year, with what they agree and differ on, so that a person can
#' decide. Nothing is removed or marked in the data. A shared DOI is not
#' proof: the chapters of a book can carry the book's DOI, which is why the
#' pages are shown.
#'
#' @details
#' Two DOIs are the same when they are equal after white space is trimmed
#' and the letters are put in capitals. Two titles are the same when their
#' letters and digits are, in capitals, with every other sign and space
#' left out; a title counts only with a year. A title without a letter or a
#' digit (`"!!!"`) is no title: it is not the same as another, and a
#' comparison with it is `NA`.
#'
#' The records that share a title and a year are first put together by
#' their journal: those of one journal are each paired with the first of
#' them, and the first record of each journal, like each record without a
#' journal, with the first of all. The records that share a DOI are first put together by
#' their title. Those with one title are each paired with the first of
#' them; the first records of the different titles are each paired with the
#' first of those (`same_title` is `FALSE`: the chapters of a book). A
#' record without a title is paired with the one title of its DOI when
#' there is one, and with every different title when there are several,
#' since it can be any of them (`same_title` is `NA`). So the pairs of a DOI
#' do not depend on which of its records comes first. A pair found both by
#' DOI and by title and year is listed once, under `"doi"`.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, with `doi`, `title` or both.
#'
#' @param progress Say each step as it starts, with the seconds so far?
#'   Default `NULL`: for 50,000 records or more, where the steps take time.
#'   `TRUE` or `FALSE` to say them always or never.
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A base `data.frame`, one row per pair: `id` (the first record)
#'   and `other_id` (the later one), `by` (`"doi"` or `"title and year"`),
#'   `title` and `other_title`, `same_title`, `same_pages` and
#'   `same_journal` (each `TRUE`, `FALSE`, or `NA` when a side has no
#'   value; titles and journals compared on their letters and digits, pages
#'   as written), and `cited_by_count` and `other_cited_by_count` when the
#'   data has them. No rows when no record repeats. Raises
#'   `scientometrics_bad_input` for a bad `data`, or when it has neither
#'   `doi` nor `title`.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("A study", "A study", "Another"), year = c(2020, 2020, 2021),
#'   doi = c("10.1/a", "10.1/A", NA), pages = c("1-9", "1-9", "3-5")
#' ))
#' data_duplicates(papers)
#' @seealso [data_read()]; [data_deduplicate()] and [data_clean()], which
#'   remove repeated records.
#' @export
data_duplicates <- function(data, progress = NULL) {
  say <- .bb_steps("data_duplicates", 3L, .bb_progress_on(progress, NROW(data)))
  say(sprintf("the %s records are put in tidy form", format(NROW(data), big.mark = ",")))
  papers <- data_tidy(data)
  if (!any(c("doi", "title") %in% names(papers))) .bad_input("`data` needs `doi` or `title` to find repeated records")
  say("the DOIs, titles and years are compared")
  pairs <- .sc_duplicate_pairs(papers)
  say(sprintf("the table of the %s pairs is written", format(nrow(pairs), big.mark = ",")))
  have <- \(column) if (column %in% names(papers)) as.character(papers[[column]]) else rep(NA_character_, nrow(papers))
  found <- data.frame(id = papers$id[pairs$from], other_id = papers$id[pairs$to],
                      by = ifelse(pairs$by_doi, "doi", "title and year"),
                      title = have("title")[pairs$from], other_title = have("title")[pairs$to],
                      same_title = pairs$same_title, same_pages = pairs$same_pages,
                      same_journal = pairs$same_journal, stringsAsFactors = FALSE)
  if ("cited_by_count" %in% names(papers)) {
    found$cited_by_count <- papers$cited_by_count[pairs$from]
    found$other_cited_by_count <- papers$cited_by_count[pairs$to]
  }
  rownames(found) <- NULL
  found
}

# The pairs of data_duplicates() by the rows of the records, each once, with every rule it satisfies:
# `by_doi` and `by_title_year` can both be TRUE, so that a caller who asks for one rule only still finds
# the pair (data_deduplicate()). `journals_apart` marks a pair of one title and year, not of one journal, whose
# title and year one source lists under two journals: they are two papers, and this pair does not say which. `undecided` marks a record without a title against one of the several
# different titles of its DOI: it can be any of them, or none. A key that is empty once written alike (a
# title of signs only, a blank year, a blank DOI) is no key and agrees with nothing.
.sc_crossed_most <- 10000
.sc_duplicate_pairs <- function(papers) {
  have <- \(column) if (column %in% names(papers)) as.character(papers[[column]]) else rep(NA_character_, nrow(papers))
  written <- \(text) {
    text[!is.na(text) & !nzchar(text)] <- NA_character_
    text
  }
  letters_of <- \(text) written(toupper(gsub("[^\\p{L}\\p{N}]", "", text, perl = TRUE)))
  doi <- written(toupper(trimws(have("doi"))))
  title <- letters_of(have("title"))
  year <- written(trimws(have("year")))
  titled <- ifelse(is.na(title) | is.na(year), NA_character_, paste(title, year))
  # Each later record of a key with the first record of that key; `rows` ascending, `key` theirs.
  with_first <- \(rows, key) {
    first <- rows[match(key, key)]
    later <- first != rows
    data.frame(from = first[later], to = rows[later])
  }
  between <- \(one, other) data.frame(from = pmin(one, other), to = pmax(one, other))
  with_doi <- which(!is.na(doi))
  known <- with_doi[!is.na(title[with_doi])]
  unknown <- with_doi[is.na(title[with_doi])]
  # One DOI, one title: the same paper. The first record of each title stands for it.
  same <- with_first(known, paste(doi[known], title[known], sep = "\r"))
  stands <- setdiff(known, same$to)
  # One DOI, different titles: the first of each title with the first of them all.
  different <- with_first(stands, doi[stands])
  several <- doi[unknown] %in% doi[different$to]
  # A record without a title: with the one title of its DOI (or the first record without one)...
  calm <- unknown[!several]
  anchor <- stands[match(doi[calm], doi[stands])]
  anchor[is.na(anchor)] <- calm[match(doi[calm], doi[calm])][is.na(anchor)]
  open <- between(anchor, calm)[anchor != calm, , drop = FALSE]
  # ... or, where the DOI has several titles, with each of them, the question left open.
  torn <- unknown[several]
  # A DOI with many records without a title and many titles would give a pair for each of the two with each: past
  # `.sc_crossed_most` pairs of one DOI, each record without a title is put beside the first title alone.
  titles_of <- table(doi[stands])[doi[torn]]
  untitled_of <- table(doi[torn])[doi[torn]]
  heavy <- as.numeric(titles_of) * as.numeric(untitled_of) > .sc_crossed_most
  if (any(heavy)) {
    message(sprintf("data_duplicates: %s DOIs hold more than %s pairs of a record without a title and a title; each such record is put beside the first title of its DOI alone",
                    format(length(unique(doi[torn[heavy]])), big.mark = ","), format(.sc_crossed_most, big.mark = ",")))
  }
  light <- torn[!heavy]
  crossed <- merge(data.frame(doi = doi[light], one = light), data.frame(doi = doi[stands], other = stands), by = "doi")
  either <- rbind(between(crossed$one, crossed$other),
                  between(torn[heavy], stands[match(doi[torn[heavy]], doi[stands])]))
  by_doi <- rbind(same, different, open, either)
  by_doi <- by_doi[order(by_doi$to, by_doi$from, method = "radix"), , drop = FALSE]
  # One title and year: first the records of one journal with the first of them, then the first of each journal,
  # and the records without a journal, with the first record of all.
  with_title <- which(!is.na(titled))
  journal <- letters_of(have("journal"))
  placed <- with_title[!is.na(journal[with_title])]
  one_journal <- with_first(placed, paste(titled[placed], journal[placed], sep = "\r"))
  left <- setdiff(with_title, one_journal$to)
  by_title <- rbind(one_journal, with_first(left, titled[left]))
  by_title <- by_title[order(by_title$to, method = "radix"), , drop = FALSE]
  # The titles and years that one source lists under two journals or more.
  listed <- unique(data.frame(titled = titled[placed], origin = have("origin")[placed], journal = journal[placed]))
  apart <- unique(listed$titled[duplicated(listed[c("titled", "origin")])])
  name <- \(pairs) paste(pairs$from, pairs$to)
  pairs <- rbind(by_doi, by_title)
  pairs <- pairs[!duplicated(pairs[c("from", "to")]), , drop = FALSE]
  agree <- \(column, fold = written) {
    left <- fold(have(column)[pairs$from])
    right <- fold(have(column)[pairs$to])
    ifelse(is.na(left) | is.na(right), NA, left == right)
  }
  same_journal <- agree("journal", letters_of)
  found <- data.frame(from = pairs$from, to = pairs$to, by_doi = name(pairs) %in% name(by_doi),
                      by_title_year = name(pairs) %in% name(by_title), undecided = name(pairs) %in% name(either),
                      same_title = agree("title", letters_of), same_pages = agree("pages"),
                      same_journal = same_journal, stringsAsFactors = FALSE)
  found$journals_apart <- found$by_title_year & titled[pairs$from] %in% apart & !(!is.na(same_journal) & same_journal)
  rownames(found) <- NULL
  found
}
