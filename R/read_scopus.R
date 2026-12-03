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
  # A year that is not a number becomes NA; it is counted below and kept as written in `year_raw`.
  papers$year <- suppressWarnings(as.integer(written_year))
  unread <- sum(!is.na(written_year) & is.na(papers$year))
  if (unread > 0L) papers$year_raw <- written_year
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
  counted <- grepl("Cited by: [0-9]+", note)
  # ifelse() converts every note, also those without a count (NA, and a warning), then keeps only the counted.
  papers$cited_by_count <- ifelse(counted, suppressWarnings(as.integer(sub("^.*Cited by: ([0-9]+).*$", "\\1", note))),
                                  NA_integer_)
  open <- trimws(sub("^;", "", trimws(sub("Cited by: [0-9]+", "", note))))
  papers$open_access <- ifelse(!is.na(open) & nzchar(open), open, NA_character_)
  papers$file <- basename(file)
  if ("references" %in% names(papers)) papers$references <- .rf_scopus_repair(papers$references)$references
  order <- c("title", "year", "journal", "type", "authors", "authors_short", "keywords", "keywords_plus", "addresses",
             "correspondence", "cited_by_count", "open_access", "doi", "abstract")
  papers <- papers[c(intersect(order, names(papers)), setdiff(names(papers), order))]
  uncounted <- sum(!counted & !is.na(note))
  message(sprintf("data_read: %s: %s%s%s%s", basename(file), .rd_summary(papers, fields, "fields"),
                  if (unread > 0L) sprintf("; %d years not a number, kept in year_raw", unread) else "",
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
#' the measure bibliometrix uses (Aria & Cuccurullo, 2017) and the default
#' way of counting countries. A paper without a country there takes the
#' country of its first address (`infer = TRUE`), and the message counts how
#' many were inferred. The first address is usually, but not always, the
#' corresponding author's: in one Scopus corpus of 5,602 papers that state
#' both, they agreed in 97 percent of them.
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
#' @return The bibliography, tidy (a base `data.frame`, one row per paper),
#'   with `country` and `corresponding_country` added, or replaced when
#'   present; with `corresponding = FALSE`, `country` alone. A paper with no
#'   country found has `NA`. Messages say what `country` holds, count what
#'   was read, and show up to three addresses whose ending is not a country.
#'   Raises `scientometrics_bad_input` for a bad `data`, `corresponding`,
#'   `infer`, `known` or `sep`, and when there is no `addresses` column.
#'
#' @references
#' Aria, M., & Cuccurullo, C. (2017). bibliometrix: An R-tool for
#' comprehensive science mapping analysis. *Journal of Informetrics*, 11(4),
#' 959-975. \doi{10.1016/j.joi.2017.08.007}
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
#' @seealso [data_read()]; [keyword_descriptives()] and [country_collaboration()], which count
#'   the countries; [data_clean()], which runs this step.
#' @export
country_extract <- function(data, corresponding = TRUE, infer = TRUE, known = NULL, sep = ";") {
  papers <- data_tidy(data)
  .bb_needs(papers, "addresses")
  .bb_one_string(sep, "sep")
  if (!isTRUE(corresponding) && !isFALSE(corresponding)) .bad_input("`corresponding` must be TRUE or FALSE")
  if (!isTRUE(infer) && !isFALSE(infer)) .bad_input("`infer` must be TRUE or FALSE")
  if (!(is.null(known) || (is.character(known) && !anyNA(known)))) .bad_input("`known` must be names of countries")
  accepted <- toupper(c(.sc_countries, known))
  is_country <- \(name) !is.na(name) & toupper(name) %in% accepted
  # The countries the data already has (those an OpenAlex export states) stay where no address gives one.
  stated_before <- if ("country" %in% names(papers)) as.character(papers$country) else rep(NA_character_, nrow(papers))
  pieces <- strsplit(as.character(papers$addresses), sep, fixed = TRUE)
  paper <- rep.int(seq_along(pieces), lengths(pieces))
  address <- trimws(unlist(pieces, use.names = FALSE))
  ending <- .sc_last_part(address)
  read <- is_country(ending)
  if (all(c("authors_with_addresses", "authors_short") %in% names(papers))) {
    # One entry per author, where the data states which author is at which address.
    by_author <- .sc_author_countries(papers, is_country, sep)
    papers$country <- by_author$countries
    message(sprintf(paste0("country_extract: `country` has one entry per author, in the order of the authors: ",
                           "the country of %s of %s authorships, in %s of %s papers"),
                    format(by_author$placed, big.mark = ","), format(by_author$authors, big.mark = ","),
                    format(sum(!is.na(papers$country)), big.mark = ","), format(nrow(papers), big.mark = ",")))
  } else {
    # The data lists the paper's addresses only: one entry per address, in their order.
    entry <- ifelse(read, ending, "")
    papers$country <- NA_character_
    joined <- vapply(split(entry, paper), paste, character(1), collapse = "; ")
    papers$country[as.integer(names(joined))] <- joined
    papers$country[!grepl("[[:alpha:]]", papers$country)] <- NA_character_
    message(sprintf(paste0("country_extract: the data does not state which author is at which address: `country` ",
                           "has one entry per address, not per author; %s of %s papers have a country"),
                    format(sum(!is.na(papers$country)), big.mark = ","), format(nrow(papers), big.mark = ",")))
  }
  papers$country <- ifelse(is.na(papers$country), stated_before, papers$country)
  if (corresponding) {
    # The correspondence field: a name, the address, then an email. The address is
    # the part before the email; its last piece is the country.
    correspondence <- if ("correspondence" %in% names(papers)) as.character(papers$correspondence) else {
      rep(NA_character_, nrow(papers))
    }
    stated <- .sc_last_part(trimws(sub(";?[^;]*email:.*$", "", correspondence)))
    from_correspondence <- is_country(stated)
    # The first address of each paper, all papers at once.
    first <- .sc_last_part(trimws(vapply(pieces, \(piece) if (length(piece)) piece[1L] else NA_character_, character(1))))
    from_first <- infer & !from_correspondence & is_country(first)
    papers$corresponding_country <- ifelse(from_correspondence, stated, ifelse(from_first, first, NA_character_))
    message(sprintf("country_extract: `corresponding_country`: from the correspondence address in %s papers%s, missing in %s",
                    format(sum(from_correspondence), big.mark = ","),
                    if (infer) sprintf(", inferred from the first address in %s", format(sum(from_first), big.mark = ",")) else "",
                    format(sum(is.na(papers$corresponding_country)), big.mark = ",")))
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
#' left out; a title counts only with a year. Each record is paired with the
#' first record of the data that shares its key, so three records with one
#' DOI give two pairs, the second and the third each with the first. A pair
#' found both by DOI and by title and year is listed once, under `"doi"`.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, with `doi`, `title` or both.
#'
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
data_duplicates <- function(data) {
  papers <- data_tidy(data)
  if (!any(c("doi", "title") %in% names(papers))) .bad_input("`data` needs `doi` or `title` to find repeated records")
  have <- \(column) if (column %in% names(papers)) as.character(papers[[column]]) else rep(NA_character_, nrow(papers))
  letters_of <- \(text) toupper(gsub("[^\\p{L}\\p{N}]", "", text, perl = TRUE))
  doi <- toupper(trimws(have("doi")))
  doi[!nzchar(doi)] <- NA_character_
  titled <- ifelse(is.na(have("title")) | is.na(have("year")), NA_character_, paste(letters_of(have("title")), have("year")))
  pairs_of <- \(key, by) {
    first <- match(key, key)
    later <- which(!is.na(key) & first != seq_along(key))
    data.frame(from = first[later], to = later, by = rep(by, length(later)), stringsAsFactors = FALSE)
  }
  pairs <- rbind(pairs_of(doi, "doi"), pairs_of(titled, "title and year"))
  pairs <- pairs[!duplicated(paste(pairs$from, pairs$to)), ]
  agree <- \(column, fold = identity) {
    left <- fold(have(column)[pairs$from])
    right <- fold(have(column)[pairs$to])
    ifelse(is.na(left) | is.na(right), NA, left == right)
  }
  found <- data.frame(id = papers$id[pairs$from], other_id = papers$id[pairs$to], by = pairs$by,
                      title = have("title")[pairs$from], other_title = have("title")[pairs$to],
                      same_title = agree("title", letters_of), same_pages = agree("pages"),
                      same_journal = agree("journal", letters_of), stringsAsFactors = FALSE)
  if ("cited_by_count" %in% names(papers)) {
    found$cited_by_count <- papers$cited_by_count[pairs$from]
    found$other_cited_by_count <- papers$cited_by_count[pairs$to]
  }
  rownames(found) <- NULL
  found
}
