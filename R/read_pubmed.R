# ---- PubMed (MEDLINE format and XML), ERIC (MEDLINE format), Cochrane CENTRAL ----------

# MEDLINE tag -> tidy name. A tag not listed keeps its own name in lower case.
.pm_fields <- c(
  PMID = "pmid", OID = "eric_id", TI = "title", AB = "abstract", JT = "journal", TA = "journal_short", IS = "issn",
  ISSN = "issn", VI = "volume", IP = "issue", PG = "pages", DP = "publication_date", LA = "language", PT = "type",
  OT = "keywords", MH = "mesh_terms", FAU = "authors_raw", AU = "authors_short", AUID = "author_ids",
  AD = "addresses_raw", CN = "group_authors", GR = "funding_details", PL = "place", CI = "copyright",
  PST = "publication_status", OWN = "owner", SO = "source", LID = "location_ids", AID = "article_ids",
  STAT = "status", DCOM = "date_completed", LR = "date_revised", EDAT = "entrez_date", PHST = "history",
  CRDT = "create_date", JID = "journal_id", RN = "substances", COIS = "conflicts", PMC = "pmcid",
  RF = "reference_count")

# The records of a file in the MEDLINE format: a field is "TAG - value" (the tag padded to four characters), a
# line that starts with spaces continues it, a blank line ends a record. One row per field, in the order of the
# file: `record`, `tag`, `value`.
.pm_long <- function(file) {
  lines <- .rd_lines(file)
  opens <- grepl("^[A-Z][A-Z0-9]{0,4} {0,3}- ", lines)
  blank <- !nzchar(trimws(lines))
  before_blank <- c(TRUE, blank[-length(blank)])
  record <- cumsum(opens & before_blank)
  field <- cumsum(opens)
  tag <- ifelse(opens, trimws(sub("^([A-Z][A-Z0-9]{0,4}) *- .*$", "\\1", lines)), NA_character_)
  value <- trimws(ifelse(opens, sub("^[A-Z][A-Z0-9]{0,4} *- ", "", lines), lines))
  keep <- !blank & field > 0L & record > 0L
  if (!any(keep)) .bad_input(sprintf("no record in the MEDLINE format found in %s", file))
  joined <- vapply(split(value[keep], field[keep]), paste, character(1), collapse = " ")
  at <- match(as.integer(names(joined)), field)
  data.frame(record = record[at], tag = tag[at], value = unname(joined), stringsAsFactors = FALSE)
}

# A DOI stated in "10.1016/j.x.2019.05.032 [doi]" or "http://dx.doi.org/10.1108/ILS-08-2020-0182".
.pm_doi <- function(values) {
  doi <- ifelse(grepl("\\[doi\\]", values), trimws(sub("\\[doi\\].*$", "", values)),
                ifelse(grepl("doi\\.org/10\\.", values), sub("^.*doi\\.org/", "", values), NA_character_))
  doi[!is.na(doi) & !grepl("^10\\.", doi)] <- NA_character_
  doi
}

.pm_medline_tidy <- function(file) {
  long <- .pm_long(file)
  n <- max(long$record)
  fields <- length(unique(long$tag))
  # Each author opens with FAU (PubMed) or, in a record without FAU (ERIC, the older records of PubMed), with AU;
  # the AU, AUID and AD after it are that author's.
  has_full <- long$record %in% long$record[long$tag == "FAU"]
  author <- .bb_cumsum_by(as.integer(long$tag == ifelse(has_full, "FAU", "AU")), long$record)
  # Every tag of a record, its values joined with "; ".
  # Each record's tag, numbered in the order the lines come.
  slot <- .bb_pair_key(long$record, long$tag)
  slot <- match(slot, unique(slot))
  joined <- vapply(split(long$value, slot), .rd_join, character(1))
  first <- !duplicated(slot)
  raw <- .wos_table(long$record[first], long$tag[first], unname(joined), n)
  # Long texts keep their ";" (an abstract, a title).
  texts <- intersect(c("TI", "AB", "SO", "CI", "COIS"), names(raw))
  raw[texts] <- lapply(texts, \(tag) {
    rows <- long$tag == tag
    .rd_collect(long$record[rows], long$value[rows], n, sep = " ")
  })
  papers <- raw
  names(papers) <- .rd_names(names(raw), .pm_fields)
  papers$year <- if ("publication_date" %in% names(papers)) papers$publication_date else NA_character_
  owner <- if ("owner" %in% names(papers)) papers$owner else rep(NA_character_, n)
  papers$database <- ifelse(owner %in% "ERIC", "ERIC", "PubMed")
  papers$source_id <- if ("pmid" %in% names(papers)) papers$pmid else papers$eric_id %||% rep(NA_character_, n)
  if ("eric_id" %in% names(papers)) papers$source_id[is.na(papers$source_id)] <- papers$eric_id[is.na(papers$source_id)]
  ids <- long[long$tag %in% c("LID", "AID"), , drop = FALSE]
  doi <- .pm_doi(ids$value)
  papers$doi <- .rd_collect(ids$record[!is.na(doi) & !duplicated(paste(ids$record, doi))],
                            doi[!is.na(doi) & !duplicated(paste(ids$record, doi))], n)
  papers$doi <- sub(";.*$", "", papers$doi)
  # MeSH: the descriptor of each heading, without its qualifiers and the "*" of a major topic.
  mesh <- long[long$tag == "MH", , drop = FALSE]
  descriptor <- trimws(gsub("\\*", "", sub("/.*$", "", mesh$value)))
  once <- !duplicated(paste(mesh$record, toupper(descriptor)))
  papers$keywords_plus <- .rd_collect(mesh$record[once], descriptor[once], n)
  # Who is at which address: each AD with the name of its author as AU writes it ("Goldhoorn RB").
  short <- long[long$tag == "AU" & author > 0L, , drop = FALSE]
  short_key <- paste(short$record, author[long$tag == "AU" & author > 0L])
  addressed <- long$tag == "AD" & author > 0L
  at <- long[addressed, , drop = FALSE]
  at$name <- short$value[match(paste(at$record, author[addressed]), short_key)]
  at$text <- sub("\\.?[[:space:]]*(?:Electronic address:.*)?$", "", at$value)
  placed <- !is.na(at$name)
  papers$authors_with_addresses <- .rd_collect(at$record[placed], paste0(at$name[placed], ", ", gsub(";", ",", at$text[placed])), n)
  once_address <- !duplicated(paste(at$record, at$text))
  papers$addresses <- .rd_collect(at$record[once_address], gsub(";", ",", at$text[once_address]), n)
  if (!"authors_raw" %in% names(papers) && "authors_short" %in% names(papers)) {
    papers$authors_raw <- papers$authors_short
    papers$authors_short <- NULL
  } else if (all(c("authors_raw", "authors_short") %in% names(papers))) {
    # A record without full names keeps its authors under the names it has.
    papers$authors_raw <- ifelse(is.na(papers$authors_raw), papers$authors_short, papers$authors_raw)
  }
  notes <- character()
  if ("authors_raw" %in% names(papers)) {
    # ERIC writes a person's role after the name ("Prinsloo, Paul, Ed.", "Anu Gokhale, Editor"): the role is no
    # part of the name, and the editors are listed in `editors` as well.
    roles <- .pm_roles(papers$authors_raw)
    papers$authors <- .bb_plain_names(.bb_full_names(roles$names))
    if (roles$count > 0L) {
      if (!"editors" %in% names(papers)) papers$editors <- roles$editors
      notes <- c(notes, sprintf("%d names written with a role (\", Ed.\", \", Editor\"): the role is left out of `authors`, the editors also listed in `editors`; `authors_raw` as exported",
                                roles$count))
    }
  }
  .rd_finish(papers, file, papers$database[1L], fields,
             c(notes, if ("mesh_terms" %in% names(papers)) "`keywords_plus` are the MeSH descriptors, `mesh_terms` the headings as written",
               if ("addresses_raw" %in% names(papers)) "`addresses` and `authors_with_addresses` from AD, without the e-mail address"))
}

# The names of each cell without the role ERIC writes after a name (", Ed.", ", Eds.", ", Editor", " Ed.",
# ", Comp.", ", Trans.", ", Ill."), the editors of each cell, and how many names had a role. "Ed" without a full
# stop is a given name ("Smith, Ed"); "Kinshuk, Ed." is the editor Kinshuk.
.pm_roles <- function(cells) {
  pieces <- .rd_pieces(cells, ";")
  role <- paste0("(?i)(?:,[[:space:]]*|[[:space:]]+)",
                 "(?:eds?\\.|editors?|comps?\\.|compilers?|trans\\.|translators?|ill\\.|illustrators?)$")
  has_role <- grepl(role, pieces$value, perl = TRUE)
  name <- ifelse(has_role, trimws(sub(role, "", pieces$value, perl = TRUE)), pieces$value)
  editor <- has_role & grepl("(?i)(?:eds?\\.|editors?)$", pieces$value, perl = TRUE)
  list(names = .rd_collect(pieces$cell, name, length(cells)),
       editors = .rd_collect(pieces$cell[editor], name[editor], length(cells)),
       count = sum(has_role))
}

# ---- PubMed XML ---------------------------------------------------------------------

.pm_xml_tidy <- function(file) {
  .bb_needs_package("xml2", "reading PubMed XML")
  document <- xml2::read_xml(file)
  articles <- xml2::xml_find_all(document, "//PubmedArticle")
  if (length(articles) == 0L) .bad_input(sprintf("no PubmedArticle found in %s", file))
  text_of <- \(node, path) {
    found <- xml2::xml_find_all(node, path)
    values <- trimws(gsub("[[:space:]]+", " ", xml2::xml_text(found)))
    values[nzchar(values)]
  }
  first_of <- \(node, path) {
    values <- text_of(node, path)
    if (length(values)) values[1L] else NA_character_
  }
  one <- \(article) {
    authors <- xml2::xml_find_all(article, ".//AuthorList/Author")
    family <- vapply(authors, first_of, character(1), path = "./LastName")
    given <- vapply(authors, first_of, character(1), path = "./ForeName")
    initials <- vapply(authors, first_of, character(1), path = "./Initials")
    collective <- vapply(authors, first_of, character(1), path = "./CollectiveName")
    full <- ifelse(is.na(family), collective, ifelse(is.na(given), family, paste0(family, ", ", given)))
    short <- ifelse(is.na(family), collective, ifelse(is.na(initials), family, paste(family, initials)))
    affiliations <- lapply(authors, text_of, path = "./AffiliationInfo/Affiliation")
    count <- lengths(affiliations)
    affiliation <- sub("\\.?[[:space:]]*(?:Electronic address:.*)?$", "", unlist(affiliations, use.names = FALSE))
    # A reference as PubMed gives it: its text, with the PubMed ID and the DOI it states.
    references <- vapply(xml2::xml_find_all(article, ".//ReferenceList/Reference"), \(reference) {
      citation <- first_of(reference, "./Citation")
      pmid <- first_of(reference, "./ArticleIdList/ArticleId[@IdType='pubmed']")
      doi <- first_of(reference, "./ArticleIdList/ArticleId[@IdType='doi']")
      text <- citation
      if (!is.na(doi) && !grepl(doi, .oa_first(text, ""), fixed = TRUE)) text <- paste0(.oa_first(text, ""), " DOI ", .rr_doi(doi))
      if (!is.na(pmid)) text <- paste0(.oa_first(text, ""), " PMID ", pmid)
      trimws(text)
    }, character(1))
    year <- first_of(article, ".//Article/Journal/JournalIssue/PubDate/Year")
    if (is.na(year)) year <- sub("^([0-9]{4}).*$", "\\1", first_of(article, ".//Article/Journal/JournalIssue/PubDate/MedlineDate"))
    abstract_parts <- xml2::xml_find_all(article, ".//Abstract/AbstractText")
    labels <- xml2::xml_attr(abstract_parts, "Label")
    abstract_text <- trimws(gsub("[[:space:]]+", " ", xml2::xml_text(abstract_parts)))
    abstract <- if (length(abstract_text)) paste(ifelse(is.na(labels), abstract_text, paste0(labels, ": ", abstract_text)),
                                                 collapse = " ") else NA_character_
    list(pmid = first_of(article, "./MedlineCitation/PMID"), title = first_of(article, ".//Article/ArticleTitle"),
         journal = first_of(article, ".//Article/Journal/Title"),
         journal_short = first_of(article, ".//Article/Journal/ISOAbbreviation"),
         issn = .rd_join(text_of(article, ".//Article/Journal/ISSN")),
         volume = first_of(article, ".//JournalIssue/Volume"), issue = first_of(article, ".//JournalIssue/Issue"),
         pages = first_of(article, ".//Pagination/MedlinePgn"), year = year,
         # The identifiers of the paper itself: the references list their own further down.
         doi = .oa_first(first_of(article, "./PubmedData/ArticleIdList/ArticleId[@IdType='doi']"),
                         first_of(article, ".//Article/ELocationID[@EIdType='doi']")),
         language = .rd_join(text_of(article, ".//Article/Language")),
         type = .rd_join(text_of(article, ".//PublicationTypeList/PublicationType")),
         keywords = .rd_join(text_of(article, ".//KeywordList/Keyword")),
         keywords_plus = .rd_join(unique(text_of(article, ".//MeshHeadingList/MeshHeading/DescriptorName"))),
         authors_raw = .rd_join(full), authors_short = .rd_join(short),
         orcids = .rd_join(text_of(article, ".//AuthorList/Author/Identifier[@Source='ORCID']")),
         authors_with_addresses = .rd_join(paste0(rep.int(short, count), ", ", affiliation)),
         addresses = .rd_join(unique(affiliation)),
         funding_details = .rd_join(unique(text_of(article, ".//GrantList/Grant/Agency"))),
         references = .rd_join(.rf_whole(references)), abstract = abstract)
  }
  papers <- as.data.frame(do.call(rbind, lapply(articles, \(a) unlist(one(a)))), stringsAsFactors = FALSE)
  papers$source_id <- papers$pmid
  papers$page_start <- ifelse(is.na(papers$pages), NA_character_, sub("[-\u2013].*$", "", papers$pages))
  .rd_finish(papers, file, "PubMed", length(xml2::xml_find_all(articles[[1L]], ".//*")),
             c("`keywords_plus` are the MeSH descriptors", "a reference is its citation text, with the PubMed ID and DOI PubMed states"))
}


# ---- Cochrane CENTRAL ----------------------------------------------------------------

.cochrane_fields <- c(ID = "source_id", AU = "authors_raw", TI = "title", SO = "journal", YR = "year", VL = "volume",
                      NO = "issue", PG = "pages", PM = "pmid", XR = "cross_references", KY = "keywords_raw",
                      DOI = "doi", AB = "abstract", US = "url", PT = "type", CC = "review_groups", PU = "publisher",
                      LA = "language", EM = "emtree", MH = "mesh_terms", IS = "issn")

# The plain-text export of CENTRAL: "Record #1 of 20" opens a record, a field is "TAG: value".
.cochrane_tidy <- function(file) {
  lines <- .rd_lines(file)
  opens_record <- grepl("^Record #[0-9]+", lines)
  record <- cumsum(opens_record)
  tagged <- grepl("^[A-Z]{2,3}: ", lines)
  field <- cumsum(tagged)
  tag <- ifelse(tagged, sub(":.*$", "", lines), NA_character_)
  value <- trimws(ifelse(tagged, sub("^[A-Z]{2,3}: ", "", lines), lines))
  keep <- record > 0L & field > 0L & !opens_record & nzchar(value) & c(0L, record[tagged])[field + 1L] == record
  if (!any(keep)) .bad_input(sprintf("no Cochrane record found in %s", file))
  joined <- vapply(split(value[keep], field[keep]), paste, character(1), collapse = " ")
  at <- match(as.integer(names(joined)), field)
  long <- data.frame(record = record[at], tag = tag[at], value = unname(joined), stringsAsFactors = FALSE)
  # Each record's tag, numbered in the order the lines come.
  slot <- .bb_pair_key(long$record, long$tag)
  slot <- match(slot, unique(slot))
  merged <- vapply(split(long$value, slot), paste, character(1), collapse = "; ")
  first <- !duplicated(slot)
  raw <- .wos_table(long$record[first], long$tag[first], unname(merged), max(record))
  papers <- raw
  names(papers) <- .rd_names(names(raw), .cochrane_fields)
  if ("pmid" %in% names(papers)) papers$pmid <- sub("^\\D*", "", papers$pmid)
  # The keywords without the notes Cochrane writes in brackets ("Humans [checkword]").
  if ("keywords_raw" %in% names(papers)) {
    words <- .rd_pieces(gsub("\\[[^]]*\\]", "", papers$keywords_raw), ";")
    papers$keywords <- .rd_collect(words$cell, words$value, nrow(papers))
  }
  if ("pages" %in% names(papers)) papers$page_start <- sub("[-\u2013].*$", "", papers$pages)
  papers$doi <- .rd_bare_doi(papers$doi %||% rep(NA_character_, nrow(papers)))
  .rd_finish(papers, file, "Cochrane Library", ncol(raw), "`keywords` without the notes in brackets, as exported in `keywords_raw`")
}
