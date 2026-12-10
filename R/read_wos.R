# ---- Web of Science: plain text, tab delimited, Excel ---------------------------------
#
# The three exports hold the same fields: the plain text and the tab-delimited file
# under the two-letter field tags, the Excel file under their full names. Each is read
# into one table under the tags, and one function makes it tidy.

# Field tag -> tidy name. A tag not listed keeps its own name in lower case.
.wos_fields <- c(
  PT = "publication_type", AU = "authors_short", AF = "authors_raw", BA = "book_authors", BF = "book_authors_full",
  BE = "editors", GP = "book_group_authors", CA = "group_authors", TI = "title", SO = "journal", SE = "series",
  BS = "series_subtitle", LA = "language", DT = "type", CT = "conference", CY = "conference_date",
  CL = "conference_location", SP = "conference_sponsor", HO = "conference_host", DE = "keywords",
  ID = "keywords_plus", AB = "abstract", C1 = "addresses_raw", C3 = "affiliations", RP = "correspondence",
  EM = "emails", RI = "researcher_ids", OI = "orcids", FU = "funding_details", FP = "funding_preferred",
  FX = "funding_texts", CR = "references", NR = "reference_count", TC = "cited_by_count",
  Z9 = "cited_by_count_all", U1 = "usage_180_days", U2 = "usage_since_2013", PU = "publisher",
  PI = "publisher_city", PA = "publisher_address", SN = "issn", EI = "eissn", BN = "isbn", J9 = "journal_j9",
  JI = "journal_short", PD = "publication_date", PY = "year", VL = "volume", IS = "issue", PN = "part",
  SU = "supplement", SI = "special_issue", MA = "meeting_abstract", BP = "page_start", EP = "page_end",
  AR = "article_number", DI = "doi", DL = "doi_link", D2 = "book_doi", EA = "early_access",
  EY = "early_access_year", PG = "page_count", WC = "categories", WE = "index", SC = "research_areas",
  GA = "document_delivery", PM = "pmid", OA = "open_access", HC = "highly_cited", HP = "hot_paper",
  DA = "export_date", UT = "source_id")

# The column names of the Excel export -> field tags.
.wos_excel_tags <- c(
  "Publication Type" = "PT", "Authors" = "AU", "Book Authors" = "BA", "Book Editors" = "BE",
  "Book Group Authors" = "GP", "Author Full Names" = "AF", "Book Author Full Names" = "BF", "Group Authors" = "CA",
  "Article Title" = "TI", "Source Title" = "SO", "Book Series Title" = "SE", "Book Series Subtitle" = "BS",
  "Language" = "LA", "Document Type" = "DT", "Conference Title" = "CT", "Conference Date" = "CY",
  "Conference Location" = "CL", "Conference Sponsor" = "SP", "Conference Host" = "HO", "Author Keywords" = "DE",
  "Keywords Plus" = "ID", "Abstract" = "AB", "Addresses" = "C1", "Affiliations" = "C3", "Reprint Addresses" = "RP",
  "Email Addresses" = "EM", "Researcher Ids" = "RI", "ORCIDs" = "OI", "Funding Orgs" = "FU",
  "Funding Name Preferred" = "FP", "Funding Text" = "FX", "Cited References" = "CR", "Cited Reference Count" = "NR",
  "Times Cited, WoS Core" = "TC", "Times Cited, All Databases" = "Z9", "180 Day Usage Count" = "U1",
  "Since 2013 Usage Count" = "U2", "Publisher" = "PU", "Publisher City" = "PI", "Publisher Address" = "PA",
  "ISSN" = "SN", "eISSN" = "EI", "ISBN" = "BN", "Journal Abbreviation" = "J9", "Journal ISO Abbreviation" = "JI",
  "Publication Date" = "PD", "Publication Year" = "PY", "Volume" = "VL", "Issue" = "IS", "Part Number" = "PN",
  "Supplement" = "SU", "Special Issue" = "SI", "Meeting Abstract" = "MA", "Start Page" = "BP", "End Page" = "EP",
  "Article Number" = "AR", "DOI" = "DI", "DOI Link" = "DL", "Book DOI" = "D2", "Early Access Date" = "EA",
  "Number of Pages" = "PG", "WoS Categories" = "WC", "Web of Science Index" = "WE", "Research Areas" = "SC",
  "IDS Number" = "GA", "Pubmed Id" = "PM", "Open Access Designations" = "OA", "Highly Cited Status" = "HC",
  "Hot Paper Status" = "HP", "Date of Export" = "DA", "UT (Unique WOS ID)" = "UT")

# Tags of which each line of the plain text is one value: an author, a reference, an address.
.wos_line_tags <- c("AU", "AF", "BA", "BF", "BE", "GP", "CA", "CR", "C1", "C3", "RP")

# The plain-text export: a field starts a line with its tag and a space, and runs on over the lines that start
# with three spaces; a record opens with PT and closes with ER; FN, VR and EF are the file's own lines. The values
# of a tag of .wos_line_tags are joined with "; ", the lines of any other (a title, keywords) with a space.
.wos_parse_plain <- function(file) {
  lines <- .rd_lines(file)
  opens <- grepl("^[A-Z][A-Z0-9]( |$)", lines)
  tag <- ifelse(opens, substr(lines, 1L, 2L), NA_character_)
  field <- cumsum(opens)
  # Each line under the tag of the field it belongs to.
  tag_of <- c(NA_character_, tag[opens])[field + 1L]
  record <- cumsum(opens & tag == "PT")
  value <- trimws(ifelse(opens, substr(lines, 4L, nchar(lines)), lines))
  keep <- !is.na(tag_of) & record > 0L & !tag_of %in% c("ER", "EF", "FN", "VR") & nzchar(value)
  if (!any(keep)) .bad_input(sprintf("no Web of Science record found in %s", file))
  long <- data.frame(record = record[keep], tag = tag_of[keep], value = value[keep], stringsAsFactors = FALSE)
  # Each record's tag, numbered in the order the lines come.
  slot <- .bb_pair_key(long$record, long$tag)
  slot <- match(slot, unique(slot))
  listed <- long$tag %in% .wos_line_tags
  joined <- vapply(split(seq_len(nrow(long)), slot), \(rows) {
    paste(long$value[rows], collapse = if (listed[rows[1L]]) "; " else " ")
  }, character(1))
  first <- !duplicated(slot)
  .wos_table(long$record[first], long$tag[first], unname(joined), max(record))
}

# Records x tags from a long table of (record, tag, value).
.wos_table <- function(record, tag, value, records) {
  tags <- unique(tag)
  filled <- matrix(NA_character_, nrow = records, ncol = length(tags), dimnames = list(NULL, tags))
  filled[cbind(record, match(tag, tags))] <- value
  as.data.frame(filled, stringsAsFactors = FALSE, check.names = FALSE)
}

# The tab-delimited export: a header of tags, a row per record, no quoting (a quotation mark is text). In UTF-8
# ("Win, UTF-8", "Mac, UTF-8") or in UTF-16 (the older "Win"). Each row ends with a tab, which is no column.
.wos_parse_tab <- function(file) {
  lines <- .rd_lines(file)
  lines <- lines[nzchar(lines)]
  if (length(lines) < 2L || !grepl("^PT\t", lines[1L])) .bad_input(sprintf("no Web of Science record found in %s", file))
  raw <- utils::read.delim(text = lines, quote = "", colClasses = "character", na.strings = character(),
                           check.names = FALSE, comment.char = "", strip.white = FALSE)
  unnamed <- !nzchar(names(raw)) | grepl("^V[0-9]+$", names(raw))
  empty <- vapply(raw, \(column) !any(nzchar(column)), logical(1))
  raw[!(unnamed & empty)]
}

# The Excel export: a row of the fields' full names, a row per record.
.wos_parse_excel <- function(file) {
  raw <- .rd_excel(file)
  if (nrow(raw) == 0L) .bad_input(sprintf("no Web of Science record found in %s", file))
  known <- names(raw) %in% names(.wos_excel_tags)
  names(raw)[known] <- .wos_excel_tags[names(raw)[known]]
  raw
}

# The addresses of C1, one row each: `paper`, `address` (its place in the paper's list), `text` (the address
# without the authors in brackets and without its final full stop) and `names` (the authors in brackets, "; "
# between them, or NA). An address with authors starts "[Family, Given; Family, Given] ".
.wos_addresses <- function(c1) {
  cells <- as.character(c1)
  bracketed <- !is.na(cells) & grepl("[", cells, fixed = TRUE)
  # With brackets, an address starts at "[" (a ";" inside the brackets parts two authors); without, at ";".
  with_brackets <- .rd_pieces(cells[bracketed], ";[[:space:]]*(?=\\[)", fixed = FALSE, perl = TRUE)
  with_brackets$cell <- which(bracketed)[with_brackets$cell]
  without <- .rd_pieces(cells[!bracketed], ";")
  without$cell <- which(!bracketed)[without$cell]
  pieces <- rbind(with_brackets, without)
  pieces <- pieces[order(pieces$cell), , drop = FALSE]
  has_names <- grepl("^\\[[^]]*\\]", pieces$value)
  names <- ifelse(has_names, sub("^\\[([^]]*)\\].*$", "\\1", pieces$value), NA_character_)
  text <- trimws(sub("\\.$", "", trimws(ifelse(has_names, sub("^\\[[^]]*\\][[:space:]]*", "", pieces$value), pieces$value))))
  data.frame(paper = pieces$cell, address = sequence(tabulate(pieces$cell, nbins = length(cells))[unique(pieces$cell)]),
             text = text, names = names, stringsAsFactors = FALSE)
}

# Who is at which address, in the form of the Scopus CSV ("Siadaty M, Simon Fraser Univ, ..., Canada; Gasevic D,
# Univ Edinburgh, ..., Scotland"): an author at each of their addresses, in the order of the authors. The
# brackets of C1 name the authors in full; each is written with the name of AU at the same place in AF.
.wos_authors_with_addresses <- function(addresses, full, short) {
  n <- length(full)
  named <- addresses[!is.na(addresses$names), , drop = FALSE]
  if (nrow(named) == 0L) return(rep(NA_character_, n))
  who <- .rd_pieces(named$names, ";")
  at <- data.frame(paper = named$paper[who$cell], address = named$address[who$cell], text = named$text[who$cell],
                   name = who$value, stringsAsFactors = FALSE)
  full_long <- .rd_pieces(full, ";")
  short_long <- .rd_pieces(short, ";")
  full_long$position <- sequence(tabulate(full_long$cell, nbins = n)[unique(full_long$cell)])
  short_long$position <- sequence(tabulate(short_long$cell, nbins = n)[unique(short_long$cell)])
  key <- \(paper, name) paste(paper, toupper(gsub("[[:space:]]+", " ", name)))
  # A bracketed name is looked for among the full names, then among the short ones (older records).
  position <- full_long$position[match(key(at$paper, at$name), key(full_long$cell, full_long$value))]
  by_short <- is.na(position)
  position[by_short] <- short_long$position[match(key(at$paper[by_short], at$name[by_short]),
                                                  key(short_long$cell, short_long$value))]
  written <- short_long$value[match(paste(at$paper, position), paste(short_long$cell, short_long$position))]
  written[is.na(written)] <- at$name[is.na(written)]
  # The name as AU writes it, without its comma: "Siadaty, M" is "Siadaty M".
  entry <- paste0(sub(",[[:space:]]*", " ", written), ", ", at$text)
  ordered <- order(at$paper, ifelse(is.na(position), Inf, position), at$address)
  .rd_collect(at$paper[ordered], entry[ordered], n)
}

# The table of tags as a tidy bibliography.
.wos_tidy <- function(raw, file) {
  fields <- ncol(raw)
  raw[] <- lapply(raw, .sc_blank_to_na)
  have <- \(tag) if (tag %in% names(raw)) raw[[tag]] else rep(NA_character_, nrow(raw))
  n <- nrow(raw)
  notes <- character()
  # References: one value each. A ";" inside a reference (the DOIs of the old Wiley form, "...3.0.CO;2-O") would
  # cut it in two, so it is written ",", and "%3B" inside a DOI (.rf_whole()); a list is split at "; ", never at a ";" with no space after it.
  cited <- .rd_pieces(have("CR"), "; ")
  inside <- grepl(";", cited$value, fixed = TRUE)
  if (any(inside)) notes <- c(notes, sprintf("%d references held \";\", now written \",\" (\"%%3B\" inside a DOI)", sum(inside)))
  references <- .rd_collect(cited$cell, .rf_whole(cited$value), n)
  addresses <- .wos_addresses(have("C1"))
  full <- have("AF")
  full[is.na(full)] <- have("AU")[is.na(full)]
  short <- have("AU")
  papers <- raw
  names(papers) <- .rd_names(names(raw), .wos_fields)
  papers$references <- references
  papers$authors_short <- vapply(strsplit(short, ";", fixed = TRUE), \(names) {
    if (all(is.na(names))) NA_character_ else paste(sub(",[[:space:]]*", " ", trimws(names)), collapse = "; ")
  }, character(1))
  papers$authors <- .bb_plain_names(.bb_full_names(full))
  notes <- c(notes, "`authors` under the full name (AF), given names first, without special characters; AF as exported is in `authors_raw`, AU in `authors_short`")
  # The addresses without their authors and final full stops, each once; C1 as exported is in `addresses_raw`.
  unique_address <- !duplicated(paste(addresses$paper, addresses$text))
  papers$addresses <- .rd_collect(addresses$paper[unique_address], addresses$text[unique_address], n)
  papers$authors_with_addresses <- .wos_authors_with_addresses(addresses, full, short)
  # The reprint address, each corresponding author's without its final full stop. Web of Science has written
  # "(corresponding author)", "(Corresponding Author)" and, before 2020, "(reprint author)".
  rp <- .rd_pieces(have("RP"), "(?i);[[:space:]]*(?=[^;]*\\((?:corresponding|reprint) author\\))", fixed = FALSE, perl = TRUE)
  papers$correspondence <- .rd_collect(rp$cell, sub("\\.$", "", rp$value), n)
  .rd_finish(papers, file, "Web of Science", fields, notes)
}
