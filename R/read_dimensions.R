# ---- Dimensions (CSV and Excel) and Lens (CSV) ------------------------------------------

# Dimensions column -> tidy name. A column not listed keeps its name in lower case with "_".
.dim_fields <- c(
  "Rank" = "rank", "Publication ID" = "source_id", "DOI" = "doi", "PMID" = "pmid", "PMCID" = "pmcid", "ISBN" = "isbn",
  "Title" = "title", "Abstract" = "abstract", "Acknowledgements" = "acknowledgements", "Funding" = "funding_texts",
  "Source title" = "journal", "Source title/Anthology title" = "journal", "Anthology title" = "anthology_title",
  "Publisher" = "publisher", "MeSH terms" = "mesh_terms", "Publication Date" = "publication_date", "PubYear" = "year",
  "Publication Date (online)" = "publication_date_online", "Publication Date (print)" = "publication_date_print",
  "Volume" = "volume", "Issue" = "issue", "Pagination" = "pages", "Open Access" = "open_access",
  "Publication Type" = "type", "Document Type" = "document_type", "Authors" = "authors_raw",
  "Authors (Raw Affiliation)" = "authors_raw_affiliations", "Corresponding Authors" = "corresponding_authors",
  "Authors Affiliations" = "authors_affiliations", "Research Organizations - standardized" = "institutions",
  "Authors Affiliations - Name of Research organization" = "institutions", "GRID IDs" = "grid_ids",
  "City of Research organization" = "cities", "State of Research organization" = "states",
  "Country of Research organization" = "country",
  "Authors Affiliations - Country of Research organization" = "country", "Funder" = "funding_details",
  "Funder Group" = "funder_groups", "Funder Country" = "funder_countries", "UIDs of supporting grants" = "grant_ids",
  "Supporting Grants" = "grants", "Times cited" = "cited_by_count", "Recent citations" = "recent_citations",
  "RCR" = "rcr", "FCR" = "fcr", "Altmetric" = "altmetric", "Source Linkout" = "url", "Dimensions URL" = "dimensions_url",
  "Fields of Research (ANZSRC 2020)" = "categories", "Cited references" = "references_raw")

# The export as a table of text. Dimensions writes a line "About the data: ..." above the header.
.dim_raw <- function(file, excel) {
  if (excel) {
    top <- .rd_excel(file, repair = FALSE)
    about <- length(names(top)) > 0L && grepl("^About the data", names(top)[1L])
    raw <- if (about) .rd_excel(file, skip = 1L) else .rd_repair_table(top, file)
  } else {
    first <- .rd_lines(file, n = 1L)
    raw <- .rd_csv(file, skip = if (length(first) && grepl("^\"?About the data", first)) 1L else 0L)
  }
  if (nrow(raw) == 0L) .bad_input(sprintf("no Dimensions record found in %s", file))
  raw
}

# Dimensions' cited references in the Web of Science form. Dimensions writes each as fields between "|":
# "[authors]|[...]|source|year|volume|issue|pages|doi|publication id|times cited", the references separated by
# ";" and the authors inside the first brackets by "; " ("[Loftus, Stephen; Gerzina, Tania]"). A reference is
# written "LOFTUS S, 2013, SOURCE, V4, P206, DOI 10.1/X", with its first author only, as Web of Science writes
# it; a reference with no author opens with its year.
#
# Three faults of real exports are mended: a source title may hold "|" ("merz | medien + erziehung"), so the
# fields are read from the right, where the last seven are always the same; a cited work known by its
# publication ID alone is written with "|" between its letters (";p|u|b|.|1|1|5|2|5|7|4|7|8|0"), which is
# written back as the ID ("pub.1152574780", a reference that reference_match() matches by identifier); and a
# field "&NA;" is empty. A volume without a digit ("Publish Ahead of Print") is left out.
.dim_references <- function(cells) {
  cells <- as.character(cells)
  # A space after the ";" that parts two references (some exports write "; ") is no part of the reference.
  cells <- gsub(";[[:space:]]+(?=\\[|pub\\.[0-9]|(?:[A-Za-z0-9.]\\|){5})", ";", cells, perl = TRUE)
  # The spelled-out identifiers, each written as one word again.
  spelled <- "(?<=^|;)(?:[A-Za-z0-9.]\\|){5,}[A-Za-z0-9.](?=;|$)"
  has_spelled <- !is.na(cells) & grepl(spelled, cells, perl = TRUE)
  if (any(has_spelled)) {
    found <- regmatches(cells[has_spelled], gregexpr(spelled, cells[has_spelled], perl = TRUE))
    regmatches(cells[has_spelled], gregexpr(spelled, cells[has_spelled], perl = TRUE)) <-
      lapply(found, \(id) gsub("|", "", id, fixed = TRUE))
  }
  pieces <- .rd_pieces(cells, ";(?=\\[|pub\\.[0-9]+(?:;|$))", fixed = FALSE, perl = TRUE)
  if (nrow(pieces) == 0L) return(rep(NA_character_, length(cells)))
  identifier_alone <- grepl("^pub\\.[0-9]+$", pieces$value)
  # A sentinel after the last field keeps an empty last field (strsplit() drops a trailing empty piece).
  parts <- strsplit(paste0(pieces$value, "|\u0001"), "|", fixed = TRUE)
  widths <- lengths(parts) - 1L
  flat <- trimws(unlist(parts, use.names = FALSE))
  flat[grepl("^&NA;?$", flat, ignore.case = TRUE)] <- ""
  before <- cumsum(c(0L, lengths(parts)[-length(parts)]))
  # The k-th field of every reference at once ("" where a reference has fewer fields), counted from the left,
  # or from the right with `right = TRUE` (1 is the last field): one vector operation, not one call per
  # reference, since a corpus holds hundreds of thousands of references.
  part <- \(k, right = FALSE) {
    at <- if (right) widths - k + 1L else rep(k, length(parts))
    value <- rep("", length(parts))
    has <- at >= 1L & at <= widths
    value[has] <- flat[before[has] + at[has]]
    value
  }
  # Fields 3 to (n - 7) are the source: one field, or several where its title held "|", joined again.
  well_formed <- widths >= 10L
  source <- part(3L)
  longer <- which(widths > 10L)
  source[longer] <- vapply(longer, \(i) {
    pieces_of <- flat[before[i] + seq.int(3L, widths[i] - 7L)]
    paste(pieces_of[nzchar(pieces_of)], collapse = " | ")
  }, character(1))
  authors <- gsub("^\\[|\\]$", "", part(1L))
  first <- trimws(sub(";.*$", "", authors))
  author <- ifelse(nzchar(first), .rd_short_name(first), "")
  tag <- \(prefix, value) ifelse(nzchar(value), paste0(", ", prefix, value), "")
  year <- ifelse(well_formed, part(7L, right = TRUE), part(4L))
  volume <- ifelse(well_formed, part(6L, right = TRUE), part(5L))
  volume[!grepl("[0-9]", volume)] <- ""
  page <- sub("[-\u2013].*$", "", ifelse(well_formed, part(4L, right = TRUE), part(7L)))
  doi <- ifelse(well_formed, part(3L, right = TRUE), part(8L))
  source <- gsub("[;,]", "", source)
  text <- paste0(ifelse(nzchar(author), paste0(author, ", "), ""), year, ifelse(nzchar(source), paste0(", ", source), ""),
                 tag("V", volume), tag("P", page), tag("DOI ", .rr_doi(doi)))
  text[identifier_alone] <- pieces$value[identifier_alone]
  .rd_collect(pieces$cell, gsub(";", ",", text, fixed = TRUE), length(cells))
}

# The authors of each paper and their affiliations, as Dimensions writes them: "Family, Given (affiliation;
# affiliation); Family, Given (affiliation)". An author without an affiliation has no brackets.
.dim_author_affiliations <- function(cells) {
  pattern <- "[^;()]+(?:\\((?:[^()]|\\([^()]*\\))*\\))?"
  found <- regmatches(as.character(cells), gregexpr(pattern, as.character(cells), perl = TRUE))
  cell <- rep.int(seq_along(found), lengths(found))
  entry <- trimws(unlist(found, use.names = FALSE))
  keep <- nzchar(entry)
  cell <- cell[keep]
  entry <- entry[keep]
  name <- trimws(sub("\\(.*$", "", entry))
  inside <- ifelse(grepl("(", entry, fixed = TRUE), sub("^[^(]*\\((.*)\\)$", "\\1", entry), NA_character_)
  # One row per author and affiliation; an affiliation holds no ";" outside brackets.
  affiliations <- strsplit(ifelse(is.na(inside), "", inside), ";(?![^()]*\\))", perl = TRUE)
  count <- pmax(lengths(affiliations), 1L)
  data.frame(paper = rep.int(cell, count), author = rep.int(seq_along(cell), count), name = rep.int(name, count),
             affiliation = trimws(unlist(lapply(affiliations, \(a) if (length(a)) a else NA_character_), use.names = FALSE)),
             stringsAsFactors = FALSE)
}

.dim_tidy <- function(raw, file) {
  fields <- ncol(raw)
  notes <- character()
  raw[] <- lapply(raw, .sc_blank_to_na)
  papers <- raw
  names(papers) <- .rd_names(names(raw), .dim_fields)
  have <- \(column) if (column %in% names(papers)) papers[[column]] else rep(NA_character_, nrow(papers))
  n <- nrow(papers)
  if ("references_raw" %in% names(papers)) {
    papers$references <- .dim_references(papers$references_raw)
    notes <- c(notes, "references written in the Web of Science form, as exported in `references_raw`")
  }
  # The names with initials, worked out from the full names, so that `authors_with_addresses` can be read.
  full <- .rd_pieces(have("authors_raw"), ";")
  papers$authors_short <- .rd_collect(full$cell, .rd_short_name(full$value), n)
  stated <- if ("authors_raw_affiliations" %in% names(papers)) "authors_raw_affiliations" else
    if ("authors_affiliations" %in% names(papers)) "authors_affiliations" else NA_character_
  if (!is.na(stated)) {
    pairs <- .dim_author_affiliations(papers[[stated]])
    placed <- !is.na(pairs$affiliation) & nzchar(pairs$affiliation)
    papers$authors_with_addresses <- .rd_collect(pairs$paper[placed],
                                                 paste0(.rd_short_name(pairs$name[placed]), ", ", pairs$affiliation[placed]), n)
    unique_address <- placed & !duplicated(paste(pairs$paper, pairs$affiliation))
    papers$addresses <- .rd_collect(pairs$paper[unique_address], pairs$affiliation[unique_address], n)
    notes <- c(notes, sprintf("`authors_with_addresses` and `addresses` from `%s`; `authors_short` worked out from the full names", stated))
  }
  if (!is.null(papers$pages)) {
    papers$page_start <- trimws(sub("[-\u2013].*$", "", papers$pages))
    papers$page_end <- ifelse(grepl("[-\u2013]", papers$pages), trimws(sub("^.*[-\u2013]", "", papers$pages)), NA_character_)
  }
  if ("country" %in% names(papers)) {
    notes <- c(notes, "`country` lists the countries of the research organisations as Dimensions states them, one per organisation, not one per author")
  }
  .rd_finish(papers, file, "Dimensions", fields, notes)
}

# ---- Lens --------------------------------------------------------------------------------

.lens_fields <- c(
  "Lens ID" = "source_id", "Title" = "title", "Date Published" = "publication_date", "Publication Year" = "year",
  "Publication Type" = "type", "Source Title" = "journal", "ISSNs" = "issn", "Publisher" = "publisher",
  "Source Country" = "source_country", "Author/s" = "authors_raw", "Authors" = "authors_raw", "Abstract" = "abstract",
  "Volume" = "volume", "Issue Number" = "issue", "Start Page" = "page_start", "End Page" = "page_end",
  "Fields of Study" = "fields_of_study", "Keywords" = "keywords", "MeSH Terms" = "mesh_terms",
  "Chemicals" = "chemicals", "Funding" = "funding_details", "Source URLs" = "url", "External URL" = "external_url",
  "PMID" = "pmid", "DOI" = "doi", "Microsoft Academic ID" = "mag_id", "PMCID" = "pmcid",
  "Citing Patents Count" = "citing_patents_count", "References" = "references",
  "Citing Works Count" = "cited_by_count", "Scholarly Citation Count" = "cited_by_count",
  "Is Open Access" = "open_access", "Open Access License" = "open_access_license",
  "Open Access Colour" = "open_access_colour")

# The Lens CSV: one row per work. `references` are the Lens IDs of the cited works.
.lens_tidy <- function(file) {
  raw <- .rd_csv(file)
  if (nrow(raw) == 0L) .bad_input(sprintf("no Lens record found in %s", file))
  raw[] <- lapply(raw, .sc_blank_to_na)
  papers <- raw
  names(papers) <- .rd_names(names(raw), .lens_fields)
  notes <- character()
  if ("references" %in% names(papers)) notes <- c(notes, "`references` are the Lens IDs of the cited works")
  papers$doi <- .rd_bare_doi(papers$doi %||% rep(NA_character_, nrow(papers)))
  # Lens writes the full names, given names first ("Mohammed Saqr"): the names with initials are worked out.
  if ("authors_raw" %in% names(papers)) {
    papers$authors_short <- .rd_short_names(papers$authors_raw)
    notes <- c(notes, "`authors_short` worked out from the full names")
  }
  .rd_finish(papers, file, "Lens", ncol(raw), notes)
}
