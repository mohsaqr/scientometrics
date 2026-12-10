# ---- RIS: Scopus, Web of Science, Lens and any other source ---------------------------
#
# A field is a line "TG  - value"; a line without a tag continues the field before
# it; a record opens with TY and closes with ER. A tag written several times in a
# record (an author, a keyword, an address) keeps every value, joined with "; ".

# RIS tag -> tidy name. A tag not listed keeps its own name in lower case.
.ris_fields <- c(
  TY = "entry_type", TI = "title", T1 = "title", T2 = "journal", JO = "journal", JF = "journal", JA = "journal_short",
  J2 = "journal_short", AU = "authors_raw", A1 = "authors_raw", A2 = "editors", PY = "year", Y1 = "year",
  DA = "publication_date", VL = "volume", IS = "issue", SP = "page_start", EP = "page_end", C7 = "article_number",
  C6 = "early_access", DO = "doi", UR = "url", AD = "addresses", AB = "abstract", N2 = "abstract", KW = "keywords",
  PB = "publisher", SN = "issn", LA = "language", M3 = "type", DB = "database", N1 = "note", AN = "source_id",
  CR = "references", CY = "place", ET = "edition", ST = "short_title", L1 = "file_link", L2 = "link")

# The reference types of RIS (TY) in words, as the RIS specification names them.
.ris_types <- c(JOUR = "Journal Article", EJOUR = "Electronic Article", JFULL = "Journal", MGZN = "Magazine Article",
                NEWS = "Newspaper Article", CONF = "Conference Proceeding", CPAPER = "Conference Paper", BOOK = "Book",
                EBOOK = "Electronic Book", EDBOOK = "Edited Book", CHAP = "Book Chapter", ECHAP = "Electronic Book Section",
                THES = "Thesis", RPRT = "Report", GEN = "Generic", ELEC = "Web Page", DATA = "Dataset", PAT = "Patent",
                ABST = "Abstract", SER = "Serial", UNPB = "Unpublished Work", INPR = "In Press", MANSCPT = "Manuscript",
                ENCYC = "Encyclopedia", DICT = "Dictionary", GOVDOC = "Government Document", STAND = "Standard",
                COMP = "Computer Program", BLOG = "Blog", PCOMM = "Personal Communication", CASE = "Case", BILL = "Bill",
                GRANT = "Grant", HEAR = "Hearing", LEGAL = "Legal Rule or Regulation", STAT = "Statute", MAP = "Map",
                PAMP = "Pamphlet", ADVS = "Audiovisual Material", VIDEO = "Video Recording", SOUND = "Sound Recording")

# The labels Scopus writes in N1, each followed by ":" and its text up to the next label.
.ris_scopus_notes <- c(export_date = "Export Date", cited_by_count = "Cited By", correspondence = "Correspondence Address",
                       references = "References", funding_details = "Funding details", funding_texts = "Funding text [0-9]+",
                       coden = "CODEN", pmid = "PubMed ID", sponsors = "Sponsors", conference = "Conference name",
                       conference_date = "Conference date", conference_code = "Conference code",
                       conference_location = "Conference location", tradenames = "Tradenames",
                       manufacturers = "Manufacturers", chemicals = "Chemicals/CAS", sequences = "Molecular Sequence Numbers")

# Records x tags, every value as written.
.ris_parse <- function(file) {
  lines <- .rd_lines(file)
  opens <- grepl("^[A-Z][A-Z0-9] {1,2}-( |$)", lines)
  tag <- ifelse(opens, substr(lines, 1L, 2L), NA_character_)
  record <- cumsum(opens & tag == "TY")
  field <- cumsum(opens)
  tag_of <- c(NA_character_, tag[opens])[field + 1L]
  value <- trimws(ifelse(opens, sub("^[A-Z][A-Z0-9] {1,2}- ?", "", lines), lines))
  keep <- record > 0L & !is.na(tag_of) & tag_of != "ER" & nzchar(value)
  if (!any(record > 0L)) .bad_input(sprintf("no RIS record found in %s", file))
  # The lines of one field are one value; the values of one tag in a record are joined with "; ".
  one_field <- vapply(split(value[keep], field[keep]), paste, character(1), collapse = " ")
  first_line <- match(as.integer(names(one_field)), field)
  long <- data.frame(record = record[first_line], tag = tag_of[first_line], value = unname(one_field),
                     stringsAsFactors = FALSE)
  # Each record's tag, numbered in the order the lines come.
  slot <- .bb_pair_key(long$record, long$tag)
  slot <- match(slot, unique(slot))
  joined <- vapply(split(long$value, slot), paste, character(1), collapse = "; ")
  first <- !duplicated(slot)
  .wos_table(long$record[first], long$tag[first], unname(joined), max(record))
}

# The parts of a Scopus note, each under its label's name: NA where the note has no such part.
.ris_note_parts <- function(note, labels) {
  pattern <- sprintf("(?:^|;\\s*)(%s) ?:\\s*", paste(labels, collapse = "|"))
  starts <- gregexpr(pattern, note, perl = TRUE)
  parts <- lapply(seq_along(note), \(i) {
    at <- starts[[i]]
    if (is.na(note[i]) || at[1L] < 0L) return(stats::setNames(character(), character()))
    lengths_at <- attr(at, "match.length")
    label_start <- attr(at, "capture.start")[, 1L]
    label_length <- attr(at, "capture.length")[, 1L]
    ends <- c(at[-1L] - 1L, nchar(note[i]))
    text <- trimws(sub(";\\s*$", "", substring(note[i], at + lengths_at, ends)))
    stats::setNames(text, substring(note[i], label_start, label_start + label_length - 1L))
  })
  lapply(stats::setNames(names(labels), names(labels)), \(name) {
    vapply(parts, \(found) {
      hit <- found[grepl(sprintf("^(?:%s)$", labels[[name]]), names(found), perl = TRUE)]
      if (length(hit)) paste(hit, collapse = " ") else NA_character_
    }, character(1))
  })
}

.ris_tidy <- function(file, database) {
  raw <- .ris_parse(file)
  fields <- ncol(raw)
  notes <- character()
  # Two tags of one meaning (TI and T1, JO and JF) are one column: the first that has a value. Authors are
  # the exception: AU and A1 in one record are different people (Web of Science writes the group author in
  # A1 beside the persons in AU), so both are kept, AU first.
  tidy <- .rd_names(names(raw), .ris_fields)
  meaning <- sub("_[0-9]+$", "", tidy)
  meaning[!names(raw) %in% names(.ris_fields)] <- tidy[!names(raw) %in% names(.ris_fields)]
  first_of <- \(a, b) ifelse(is.na(a), b, a)
  # A name written under both tags is one author, written once, at its first place.
  both_of <- \(a, b) {
    joined <- ifelse(is.na(a), b, ifelse(is.na(b), a, paste(a, b, sep = "; ")))
    twice <- !is.na(a) & !is.na(b)
    joined[twice] <- vapply(strsplit(joined[twice], ";", fixed = TRUE), \(names) {
      paste(unique(trimws(names)), collapse = "; ")
    }, character(1))
    joined
  }
  groups <- split(seq_along(meaning), factor(meaning, levels = unique(meaning)))
  papers <- as.data.frame(lapply(stats::setNames(names(groups), names(groups)), \(name) {
    Reduce(if (name == "authors_raw") both_of else first_of, raw[groups[[name]]])
  }), stringsAsFactors = FALSE, check.names = FALSE)
  have <- \(column) if (column %in% names(papers)) papers[[column]] else rep(NA_character_, nrow(papers))
  if (!"source_id" %in% names(papers) && "id" %in% names(papers)) names(papers)[names(papers) == "id"] <- "source_id"
  papers$authors_short <- .rd_short_names(have("authors_raw"))
  papers$doi <- .rd_bare_doi(have("doi"))
  # The document type: M3 where the export writes it, else the reference type of TY in words ("JOUR" is
  # "Journal Article"); the code is kept in `entry_type`.
  from_entry <- is.na(have("type")) & have("entry_type") %in% names(.ris_types)
  if (any(from_entry)) {
    papers$type <- have("type")
    papers$type[from_entry] <- .ris_types[have("entry_type")[from_entry]]
    notes <- c(notes, sprintf("`type` of %d records from the reference type (TY), as exported in `entry_type`", sum(from_entry)))
  }
  if (identical(database, "Scopus")) {
    # Scopus writes the citation count, the references, the correspondence address and the funding in N1.
    parts <- .ris_note_parts(have("note"), .ris_scopus_notes)
    found <- vapply(parts, \(part) any(!is.na(part)), logical(1))
    papers[names(parts)[found]] <- parts[found]
    if (any(found)) notes <- c(notes, sprintf("read from `note`: %s", paste(names(parts)[found], collapse = ", ")))
    if ("references" %in% names(papers)) {
      fixed <- .rf_scopus_repair(papers$references)
      papers$references <- fixed$references
    }
  }
  if (is.na(database)) database <- if (all(is.na(have("database")))) "RIS" else stats::na.omit(have("database"))[1L]
  .rd_finish(papers, file, database, fields, notes)
}
