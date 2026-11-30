# ---- Crossref: the works of the REST API ------------------------------------------------

# A date of Crossref ({"date-parts": [[2021, 12, 1]]}) as its year.
.cr_year <- function(work) {
  dated <- Filter(Negate(is.null), list(work[["published-print"]], work[["published-online"]], work[["issued"]],
                                        work[["created"]]))
  years <- vapply(dated, \(d) .oa_get(d, "date-parts", 1L, 1L), character(1))
  years <- years[!is.na(years)]
  if (length(years)) years[1L] else NA_character_
}

# A reference Crossref gives as fields, in the Web of Science form ("SMITH J, 2001, J NAME, V12, P1, DOI
# 10.1/X"); one it gives as text alone ("unstructured") is that text, with its DOI after it when Crossref
# states one the text lacks.
.cr_reference <- function(reference) {
  get <- \(name) {
    value <- reference[[name]]
    if (is.null(value) || length(value) == 0L) "" else gsub("[;,]", "", trimws(as.character(value[[1L]])))
  }
  author <- get("author")
  year <- get("year")
  doi <- trimws(as.character(reference[["DOI"]] %||% ""))
  unstructured <- trimws(as.character(reference[["unstructured"]] %||% ""))
  structured <- nzchar(year) && (nzchar(get("journal-title")) || nzchar(get("volume-title")) || nzchar(doi) || !nzchar(unstructured))
  if (structured) {
    source <- if (nzchar(get("journal-title"))) get("journal-title") else get("volume-title")
    parts <- c(if (nzchar(author)) author, year, if (nzchar(source)) source,
               if (nzchar(get("volume"))) paste0("V", get("volume")), if (nzchar(get("first-page"))) paste0("P", get("first-page")),
               if (nzchar(doi)) paste("DOI", doi))
    return(paste(parts, collapse = ", "))
  }
  if (!nzchar(unstructured)) return(if (nzchar(doi)) paste("DOI", doi) else NA_character_)
  if (nzchar(doi) && !grepl(doi, unstructured, fixed = TRUE)) unstructured <- paste0(unstructured, " DOI ", doi)
  unstructured
}

.cr_json_tidy <- function(file) {
  works <- .oa_json_works(file, "Crossref")
  one <- \(work) {
    authors <- work$author %||% list()
    name <- vapply(authors, \(a) {
      family <- .oa_get(a, "family")
      given <- .oa_get(a, "given")
      if (is.na(family)) .oa_get(a, "name") else if (is.na(given)) family else paste0(family, ", ", given)
    }, character(1))
    affiliation_of <- lapply(authors, \(a) vapply(a$affiliation %||% list(), \(x) .oa_get(x, "name"), character(1)))
    count <- lengths(affiliation_of)
    affiliation <- unlist(affiliation_of, use.names = FALSE)
    pages <- .oa_get(work, "page")
    list(source_id = .oa_get(work, "DOI"), doi = .oa_get(work, "DOI"), title = .oa_get(work, "title"),
         journal = .oa_get(work, "container-title"), journal_short = .oa_get(work, "short-container-title"),
         year = .cr_year(work), type = .oa_get(work, "type"), volume = .oa_get(work, "volume"),
         issue = .oa_get(work, "issue"), pages = pages, article_number = .oa_get(work, "article-number"),
         publisher = .oa_get(work, "publisher"), issn = .rd_join(unlist(work$ISSN %||% list())),
         language = .oa_get(work, "language"), url = .oa_get(work, "URL"),
         cited_by_count = .oa_get(work, "is-referenced-by-count"), reference_count = .oa_get(work, "references-count"),
         authors_raw = .rd_join(name),
         orcids = .rd_positional(vapply(authors, \(a) .oa_get(a, "ORCID"), character(1))),
         authors_with_addresses = if (length(affiliation)) .rd_join(paste0(.rd_short_name(rep.int(name, count)), ", ", affiliation)) else NA_character_,
         addresses = .rd_join(unique(affiliation)),
         categories = .rd_join(unlist(work$subject %||% list())),
         funding_details = .rd_join(vapply(work$funder %||% list(), \(f) .oa_get(f, "name"), character(1))),
         references = .rd_join(vapply(work$reference %||% list(), .cr_reference, character(1))),
         abstract = trimws(gsub("[[:space:]]+", " ", gsub("<[^>]+>", " ", .oa_get(work, "abstract")))))
  }
  papers <- as.data.frame(do.call(rbind, lapply(works, \(w) unlist(one(w)))), stringsAsFactors = FALSE)
  papers$page_start <- ifelse(is.na(papers$pages), NA_character_, sub("[-\u2013].*$", "", papers$pages))
  papers$page_end <- ifelse(grepl("[-\u2013]", papers$pages), sub("^.*[-\u2013]", "", papers$pages), NA_character_)
  .rd_finish(papers, file, "Crossref", length(unique(unlist(lapply(works, names)))),
             c("references Crossref gives as fields written in the Web of Science form",
               "`abstract` without its JATS tags"))
}
