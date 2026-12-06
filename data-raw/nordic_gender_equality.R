# Builds `nordic_gender_equality`, the second bibliography that ships with the package: works on gender
# equality with an author at a Nordic institution, as the works page of openalex.org exported them (CC0) on
# 6 December 2026. The export is kept beside this script, compressed. Run from the root of the package:
#
#   Rscript data-raw/nordic_gender_equality.R
suppressMessages(devtools::load_all(".", quiet = TRUE))
papers <- data_read("data-raw/nordic_gender_equality.csv.gz")
# The columns the analyses read; the flags and counts of the works page beyond them are left out.
kept <- c("source_id", "title", "abstract", "year", "publication_date", "journal", "issn", "type", "language",
          "authors", "author_ids", "orcids", "institutions", "country", "country_codes", "keywords", "topics",
          "references", "cited_by_count", "doi", "open_access", "funding_details")
stopifnot("the export lacks a column the data keeps" = all(kept %in% names(papers)))
papers <- papers[kept]
papers$id <- seq_len(nrow(papers))
papers <- papers[c("id", kept)]
rownames(papers) <- NULL
stopifnot("every work has authors" = !anyNA(papers$authors),
          "the identifiers are unique" = !anyDuplicated(papers$source_id))
nordic_gender_equality <- papers
save(nordic_gender_equality, file = "data/nordic_gender_equality.rda", compress = "xz", version = 3)
message(sprintf("nordic_gender_equality: %d works, %d to %d; %.2f MB", nrow(papers), min(papers$year, na.rm = TRUE),
                max(papers$year, na.rm = TRUE), file.size("data/nordic_gender_equality.rda") / 1e6))
