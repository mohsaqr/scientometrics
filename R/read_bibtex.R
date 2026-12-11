# ---- BibTeX: Web of Science, Lens and any other source -------------------------------
#
# A Scopus BibTeX export is read by .sc_parse() (R/read_scopus.R), which knows its
# layout. Any other BibTeX file is read here by the depth of its braces: a record
# opens with "@type{key," outside every brace, a field starts inside the record and
# outside every value ("Author = {", "title = {{...}}", "year = 2020,"), on a line of
# its own or after the comma of the field before (doi.org writes a record on one line),
# and its value runs to the next field or the end of the record. Web of Science
# writes its field names capitalised and with "-" (Cited-References); they are read
# in lower case with "_".

# BibTeX field -> tidy name. A field not listed keeps its own name.
.bib_fields <- c(
  author = "authors_raw", editor = "editors", title = "title", journal = "journal", booktitle = "book_title",
  year = "year", volume = "volume", number = "issue", pages = "pages", month = "month", abstract = "abstract",
  publisher = "publisher", address = "publisher_address", type = "type", language = "language",
  affiliation = "addresses_raw", affiliations = "addresses_raw", doi = "doi", issn = "issn", eissn = "eissn",
  isbn = "isbn", keywords = "keywords", keywords_plus = "keywords_plus", research_areas = "research_areas",
  web_of_science_categories = "categories", author_email = "emails", researcherid_numbers = "researcher_ids",
  orcid_numbers = "orcids", funding_acknowledgement = "funding_details", funding_text = "funding_texts",
  cited_references = "references", references = "references", number_of_cited_references = "reference_count",
  times_cited = "cited_by_count", usage_count_last_180_days = "usage_180_days",
  usage_count_since_2013 = "usage_since_2013", journal_iso = "journal_short", doc_delivery_number = "document_delivery",
  unique_id = "source_id", oa = "open_access", da = "export_date", article_number = "article_number",
  early_access_date = "early_access", url = "url", note = "note", series = "series",
  # biblatex (Paperpile, Zotero's Better BibTeX) writes the date of publication as `date`; its `journaltitle` is
  # read in .bib_tidy().
  date = "publication_date")

# The fields whose lines are values of their own: Web of Science writes one cited reference, or one address,
# per line.
.bib_line_fields <- c("cited_references", "affiliation")

# How deep in braces each line starts. Braces as text (\{ \}) are not braces.
.bib_depth <- function(lines) {
  plain <- gsub("\\\\[{}]", "", lines)
  opened <- nchar(plain) - nchar(gsub("{", "", plain, fixed = TRUE))
  closed <- nchar(plain) - nchar(gsub("}", "", plain, fixed = TRUE))
  list(start = cumsum(opened - closed) - (opened - closed), closed = closed)
}

# The lines of the file with every record and every field at the start of a line. A field opens after a comma of
# its record, outside the braces and the quotation marks of a value; a record may open after the end of another.
.bib_lines <- function(lines) {
  depth <- .bib_depth(lines)
  # The signs written as text are covered, each place kept: the cuts are places in the line.
  plain <- gsub("\\\\[{}\"]", "  ", lines)
  outside <- depth$start <= 1L | depth$closed > 0L
  field <- "^,[[:space:]]*[A-Za-z][A-Za-z0-9_:.-]*[[:space:]]*="
  record <- "^@[A-Za-z]+[[:space:]]*\\{"
  several <- outside & (grepl(substring(field, 2L), plain) | grepl("\\}.*@[A-Za-z]+[[:space:]]*\\{", plain))
  if (!any(several)) return(lines)
  # A value in quotation marks may run over lines: how many of them each line holds outside the braces of a
  # value, summed over its record, says whether the line starts inside one.
  inner <- \(i) {
    signs <- strsplit(plain[i], "", fixed = TRUE)[[1L]]
    deep <- depth$start[i] + cumsum((signs == "{") - (signs == "}"))
    list(signs = signs, deep = deep, quote = signs == "\"" & deep == 1L)
  }
  quotes <- integer(length(lines))
  quoting <- which(outside & grepl("\"", plain, fixed = TRUE))
  quotes[quoting] <- vapply(quoting, \(i) sum(inner(i)$quote), integer(1))
  before <- .bb_cumsum_by(quotes, cumsum(depth$start == 0L)) - quotes
  cut <- lapply(which(several), \(i) {
    line <- inner(i)
    open <- (before[i] + cumsum(line$quote)) %% 2L == 0L
    commas <- which(line$signs == "," & line$deep == 1L & open)
    opens <- \(places, what) places[grepl(what, substr(rep(plain[i], length(places)), places, nchar(plain[i])))]
    records <- which(line$signs == "@" & line$deep == 0L)
    starts <- sort(unique(c(1L, opens(commas, field) + 1L, opens(records, record))))
    substring(lines[i], starts, c(starts[-1L] - 1L, nchar(lines[i])))
  })
  pieces <- as.list(lines)
  pieces[several] <- cut
  unlist(pieces, use.names = FALSE)
}

# Records x fields of a BibTeX file; `source_id` is the key of the record and `entry_type` its type.
.bib_parse <- function(file) {
  lines <- .bib_lines(.rd_lines(file))
  depth <- .bib_depth(lines)$start
  starts_record <- depth == 0L & grepl("^[[:space:]]*@[A-Za-z]+[[:space:]]*\\{", lines)
  # @comment, @string and @preamble are no records.
  starts_record <- starts_record & !grepl("^[[:space:]]*@(?:comment|string|preamble)", lines, ignore.case = TRUE)
  if (!any(starts_record)) .bad_input(sprintf("no BibTeX record found in %s", file))
  record <- cumsum(starts_record)
  starts_field <- depth == 1L & grepl("^[[:space:]]*[A-Za-z][A-Za-z0-9_:.-]*[[:space:]]*=", lines) & !starts_record
  inside <- record > 0L & !starts_record & depth >= 1L
  field <- cumsum(starts_field)
  # A line belongs to the field opened last in its own record.
  field_record <- c(0L, record[starts_field])[field + 1L]
  use <- inside & field > 0L & field_record == record
  # The line that closes a record loses its closing brace.
  text <- lines
  closes <- inside & c(depth[-1L], 0L) == 0L
  text[closes] <- sub("\\}[[:space:]]*,?[[:space:]]*$", "", text[closes])
  owner <- field[use]
  value_lines <- split(trimws(text[use]), owner)
  first_line <- which(starts_field)[as.integer(names(value_lines))]
  name <- tolower(trimws(sub("^[[:space:]]*([A-Za-z][A-Za-z0-9_:.-]*)[[:space:]]*=.*$", "\\1", lines[first_line])))
  name <- gsub("[^a-z0-9]+", "_", name)
  per_line <- name %in% .bib_line_fields
  value <- vapply(seq_along(value_lines), \(i) {
    piece <- value_lines[[i]]
    piece[1L] <- sub("^[[:space:]]*[A-Za-z][A-Za-z0-9_:.-]*[[:space:]]*=[[:space:]]*", "", piece[1L])
    piece <- piece[nzchar(piece)]
    .bib_clean(sub(",[[:space:]]*$", "", paste(piece, collapse = if (per_line[i]) "\n" else " ")))
  }, character(1))
  # The cited references, one per line, become "; "-separated references; the addresses keep their lines.
  references <- name == "cited_references"
  value[references] <- vapply(strsplit(value[references], "\n", fixed = TRUE), \(lines) .rd_join(.rf_whole(lines)), character(1))
  slot <- paste(record[first_line], name, sep = "\r")
  joined <- vapply(split(value, factor(slot, levels = unique(slot))), \(v) {
    v <- v[!is.na(v)]
    if (length(v)) paste(v, collapse = "; ") else NA_character_
  }, character(1))
  first <- !duplicated(slot)
  raw <- .wos_table(record[first_line][first], name[first], unname(joined), max(record))
  head_line <- lines[starts_record]
  raw$entry_type <- tolower(sub("^[[:space:]]*@([A-Za-z]+).*$", "\\1", head_line))
  key <- trimws(sub(",.*$", "", sub("^[[:space:]]*@[A-Za-z]+[[:space:]]*\\{", "", head_line)))
  if (!"unique_id" %in% names(raw)) raw$bibtex_key <- ifelse(nzchar(key), key, NA_character_) else raw$bibtex_key <- key
  raw
}

# LaTeX accents (\\'o, \\"u, \\v{s}) and letters (\\o, \\ss) -> the letters themselves.
.bib_latex <- c(
  "\\'a" = "\u00e1", "\\'e" = "\u00e9", "\\'i" = "\u00ed", "\\'o" = "\u00f3", "\\'u" = "\u00fa", "\\'y" = "\u00fd",
  "\\'A" = "\u00c1", "\\'E" = "\u00c9", "\\'I" = "\u00cd", "\\'O" = "\u00d3", "\\'U" = "\u00da", "\\'Y" = "\u00dd",
  "\\'c" = "\u0107", "\\'C" = "\u0106", "\\'n" = "\u0144", "\\'N" = "\u0143", "\\'s" = "\u015b", "\\'S" = "\u015a",
  "\\'z" = "\u017a", "\\'Z" = "\u0179", "\\'r" = "\u0155", "\\'R" = "\u0154", "\\'g" = "\u01f5", "\\'G" = "\u01f4",
  "\\'l" = "\u013a", "\\'L" = "\u0139", "\\`a" = "\u00e0", "\\`e" = "\u00e8", "\\`i" = "\u00ec", "\\`o" = "\u00f2",
  "\\`u" = "\u00f9", "\\`y" = "\u1ef3", "\\`A" = "\u00c0", "\\`E" = "\u00c8", "\\`I" = "\u00cc", "\\`O" = "\u00d2",
  "\\`U" = "\u00d9", "\\`Y" = "\u1ef2", "\\`n" = "\u01f9", "\\`N" = "\u01f8", "\\\"a" = "\u00e4", "\\\"e" = "\u00eb",
  "\\\"i" = "\u00ef", "\\\"o" = "\u00f6", "\\\"u" = "\u00fc", "\\\"y" = "\u00ff", "\\\"A" = "\u00c4", "\\\"E" = "\u00cb",
  "\\\"I" = "\u00cf", "\\\"O" = "\u00d6", "\\\"U" = "\u00dc", "\\\"Y" = "\u0178", "\\\"t" = "\u1e97", "\\^a" = "\u00e2",
  "\\^e" = "\u00ea", "\\^i" = "\u00ee", "\\^o" = "\u00f4", "\\^u" = "\u00fb", "\\^y" = "\u0177", "\\^A" = "\u00c2",
  "\\^E" = "\u00ca", "\\^I" = "\u00ce", "\\^O" = "\u00d4", "\\^U" = "\u00db", "\\^Y" = "\u0176", "\\^c" = "\u0109",
  "\\^C" = "\u0108", "\\^s" = "\u015d", "\\^S" = "\u015c", "\\^z" = "\u1e91", "\\^Z" = "\u1e90", "\\^g" = "\u011d",
  "\\^G" = "\u011c", "\\~a" = "\u00e3", "\\~e" = "\u1ebd", "\\~i" = "\u0129", "\\~o" = "\u00f5", "\\~u" = "\u0169",
  "\\~y" = "\u1ef9", "\\~A" = "\u00c3", "\\~E" = "\u1ebc", "\\~I" = "\u0128", "\\~O" = "\u00d5", "\\~U" = "\u0168",
  "\\~Y" = "\u1ef8", "\\~n" = "\u00f1", "\\~N" = "\u00d1", "\\va" = "\u01ce", "\\ve" = "\u011b", "\\vi" = "\u01d0",
  "\\vo" = "\u01d2", "\\vu" = "\u01d4", "\\vA" = "\u01cd", "\\vE" = "\u011a", "\\vI" = "\u01cf", "\\vO" = "\u01d1",
  "\\vU" = "\u01d3", "\\vc" = "\u010d", "\\vC" = "\u010c", "\\vn" = "\u0148", "\\vN" = "\u0147", "\\vs" = "\u0161",
  "\\vS" = "\u0160", "\\vz" = "\u017e", "\\vZ" = "\u017d", "\\vr" = "\u0159", "\\vR" = "\u0158", "\\vg" = "\u01e7",
  "\\vG" = "\u01e6", "\\vt" = "\u0165", "\\vT" = "\u0164", "\\vl" = "\u013e", "\\vL" = "\u013d", "\\vd" = "\u010f",
  "\\vD" = "\u010e", "\\ce" = "\u0229", "\\cE" = "\u0228", "\\cc" = "\u00e7", "\\cC" = "\u00c7", "\\cn" = "\u0146",
  "\\cN" = "\u0145", "\\cs" = "\u015f", "\\cS" = "\u015e", "\\cr" = "\u0157", "\\cR" = "\u0156", "\\cg" = "\u0123",
  "\\cG" = "\u0122", "\\ct" = "\u0163", "\\cT" = "\u0162", "\\cl" = "\u013c", "\\cL" = "\u013b", "\\cd" = "\u1e11",
  "\\cD" = "\u1e10", "\\ra" = "\u00e5", "\\ru" = "\u016f", "\\ry" = "\u1e99", "\\rA" = "\u00c5", "\\rU" = "\u016e",
  "\\ua" = "\u0103", "\\ue" = "\u0115", "\\ui" = "\u012d", "\\uo" = "\u014f", "\\uu" = "\u016d", "\\uA" = "\u0102",
  "\\uE" = "\u0114", "\\uI" = "\u012c", "\\uO" = "\u014e", "\\uU" = "\u016c", "\\ug" = "\u011f", "\\uG" = "\u011e",
  "\\=a" = "\u0101", "\\=e" = "\u0113", "\\=i" = "\u012b", "\\=o" = "\u014d", "\\=u" = "\u016b", "\\=y" = "\u0233",
  "\\=A" = "\u0100", "\\=E" = "\u0112", "\\=I" = "\u012a", "\\=O" = "\u014c", "\\=U" = "\u016a", "\\=Y" = "\u0232",
  "\\=g" = "\u1e21", "\\=G" = "\u1e20", "\\Ho" = "\u0151", "\\Hu" = "\u0171", "\\HO" = "\u0150", "\\HU" = "\u0170",
  "\\.a" = "\u0227", "\\.e" = "\u0117", "\\.o" = "\u022f", "\\.y" = "\u1e8f", "\\.A" = "\u0226", "\\.E" = "\u0116",
  "\\.I" = "\u0130", "\\.O" = "\u022e", "\\.Y" = "\u1e8e", "\\.c" = "\u010b", "\\.C" = "\u010a", "\\.n" = "\u1e45",
  "\\.N" = "\u1e44", "\\.s" = "\u1e61", "\\.S" = "\u1e60", "\\.z" = "\u017c", "\\.Z" = "\u017b", "\\.r" = "\u1e59",
  "\\.R" = "\u1e58", "\\.g" = "\u0121", "\\.G" = "\u0120", "\\.t" = "\u1e6b", "\\.T" = "\u1e6a", "\\.d" = "\u1e0b",
  "\\.D" = "\u1e0a", "\\o" = "\u00f8", "\\O" = "\u00d8", "\\ss" = "\u00df", "\\aa" = "\u00e5", "\\AA" = "\u00c5",
  "\\l" = "\u0142", "\\L" = "\u0141", "\\ae" = "\u00e6", "\\AE" = "\u00c6", "\\i" = "i")

# A BibTeX value as text: the outer braces or quotes go, the braces that protect case go, the escaped signs
# become the signs ({\&} and \& are &, {[} is [), and runs of white space are one space (line breaks are kept
# for the caller).
.bib_clean <- function(value) {
  value <- trimws(value)
  value <- sub("^\"(.*)\"$", "\\1", value)
  # An accent command with its letter braced ("\\'{o}", "{\\'o}") or not ("\\'o").
  value <- gsub("\\\\([`'\"^~=.]|[vcruH]) ?\\{([A-Za-z])\\}", "\\\\\\1\\2", value, perl = TRUE)
  value <- gsub("\\\\([vcruH]) ([A-Za-z])", "\\\\\\1\\2", value, perl = TRUE)
  value <- gsub("\\\\(o|O|ss|aa|AA|l|L|ae|AE|i)\\{\\}", "\\\\\\1", value, perl = TRUE)
  value <- Reduce(\(text, command) gsub(command, .bib_latex[[command]], text, fixed = TRUE),
                  names(.bib_latex)[order(-nchar(names(.bib_latex)))], value)
  value <- gsub("\\{\\\\([&%$#_])\\}|\\\\([&%$#_])", "\\1\\2", value)
  value <- gsub("\\{([][])\\}", "\\1", value)
  value <- gsub("[{}]", "", value)
  value <- gsub("[ \t]+", " ", value)
  value <- trimws(gsub(" ?\n ?", "\n", value))
  ifelse(nzchar(value), value, NA_character_)
}

.bib_tidy <- function(file, database) {
  raw <- .bib_parse(file)
  fields <- ncol(raw) - 2L
  notes <- character()
  papers <- raw
  names(papers) <- .rd_names(names(raw), .bib_fields)
  have <- \(column) if (column %in% names(papers)) papers[[column]] else rep(NA_character_, nrow(papers))
  if (!"source_id" %in% names(papers)) names(papers)[names(papers) == "bibtex_key"] <- "source_id"
  # The authors as BibTeX separates them, with " and ".
  papers$authors_raw <- gsub("[[:space:]]+and[[:space:]]+", "; ", have("authors_raw"))
  papers$authors_raw <- gsub("[[:space:]]+", " ", papers$authors_raw)
  # biblatex writes the journal as `journaltitle`, and a file may mix records of both kinds.
  if ("journaltitle" %in% names(papers)) {
    papers$journal <- ifelse(is.na(have("journal")), papers$journaltitle, have("journal"))
    papers$journaltitle <- NULL
  }
  papers$doi <- .rd_bare_doi(have("doi"))
  # Pages "469-482" or "469--482".
  pages <- have("pages")
  papers$page_start <- ifelse(is.na(pages), NA_character_, trimws(sub("[-\u2013]+.*$", "", pages)))
  papers$page_end <- ifelse(!is.na(pages) & grepl("[-\u2013]", pages), trimws(sub("^.*[-\u2013]+", "", pages)), NA_character_)
  if (identical(database, "Web of Science") && "addresses_raw" %in% names(papers)) {
    papers[c("addresses", "correspondence", "authors_with_addresses", "authors_short")] <- .bib_wos_addresses(papers)
    notes <- c(notes, "`addresses`, `correspondence` and `authors_with_addresses` read from `affiliation`")
  }
  # The lines of an address field are its addresses.
  if ("addresses_raw" %in% names(papers)) papers$addresses_raw <- gsub("\n", "; ", papers$addresses_raw, fixed = TRUE)
  if (is.na(database)) database <- "BibTeX"
  .rd_finish(papers, file, database, fields, notes)
}

# The addresses of a Web of Science BibTeX record. Its "Affiliation" holds, one per line, the reprint address
# ("Gasevic, D (Corresponding Author), Univ Edinburgh, ...", in any capitals, or "(Reprint Author)" before 2020) and each address with the full names of its authors
# in front ("Siadaty, Melody; Hatala, Marek, Simon Fraser Univ, ..."). The last name in front of an address is
# told from the address by the names of `author`. Returns the four columns, one value per paper.
.bib_wos_addresses <- function(papers) {
  n <- nrow(papers)
  lines <- .rd_pieces(papers$addresses_raw, "\n")
  text <- sub("\\.$", "", lines$value)
  corresponding <- grepl("\\((corresponding|reprint) author\\)", text, ignore.case = TRUE)
  full <- .rd_pieces(papers$authors_raw, ";")
  pieces <- strsplit(text, "; ", fixed = TRUE)
  last <- vapply(pieces, \(piece) piece[length(piece)], character(1))
  # The name of the paper that the last piece opens with, followed by ", ".
  opens_with <- vapply(seq_along(text), \(i) {
    names_of <- full$value[full$cell == lines$cell[i]]
    hit <- names_of[startsWith(toupper(last[i]), paste0(toupper(names_of), ", "))]
    if (length(hit)) hit[which.max(nchar(hit))] else NA_character_
  }, character(1))
  named <- !corresponding & !is.na(opens_with)
  address <- ifelse(named, substring(last, nchar(opens_with) + 3L), text)
  in_front <- lapply(seq_along(text), \(i) if (named[i]) c(utils::head(pieces[[i]], -1L), opens_with[i]) else character())
  plain <- !corresponding
  unique_address <- plain & !duplicated(paste(lines$cell, address))
  count <- lengths(in_front)
  who <- unlist(in_front, use.names = FALSE)
  list(addresses = .rd_collect(lines$cell[unique_address], address[unique_address], n),
       correspondence = .rd_collect(lines$cell[corresponding], text[corresponding], n),
       authors_with_addresses = .rd_collect(rep.int(lines$cell, count),
                                            paste0(.rd_short_name(who), ", ", rep.int(address, count)), n),
       authors_short = vapply(strsplit(papers$authors_raw, ";", fixed = TRUE), \(names) {
         if (all(is.na(names))) NA_character_ else paste(.rd_short_name(trimws(names)), collapse = "; ")
       }, character(1)))
}
