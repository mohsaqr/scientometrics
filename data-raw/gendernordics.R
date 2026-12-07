# Builds `gendernordics`, the second bibliography that ships with the package: works on gender
# equality with an author at a Nordic institution, as the works page of openalex.org exported them (CC0) on
# 6 December 2026. The export is kept beside this script, compressed. Run from the root of the package:
#
#   Rscript data-raw/gendernordics.R
suppressMessages(devtools::load_all(".", quiet = TRUE))
papers <- data_read("data-raw/gendernordics.csv.gz")
# The columns the analyses of gender read: who wrote what, where, when, under which words, and how often it was
# cited. The abstracts (the publishers' text), references, identifiers of authors and the rest are left out.
kept <- c("source_id", "title", "year", "journal", "type", "authors", "country", "keywords", "cited_by_count")
stopifnot("the export lacks a column the data keeps" = all(kept %in% names(papers)))
papers <- papers[kept]
papers$id <- seq_len(nrow(papers))
papers <- papers[c("id", kept)]
rownames(papers) <- NULL
stopifnot("every work has authors" = !anyNA(papers$authors),
          "the identifiers are unique" = !anyDuplicated(papers$source_id))
gendernordics <- papers
save(gendernordics, file = "data/gendernordics.rda", compress = "xz", version = 3)
message(sprintf("gendernordics: %d works, %d to %d; %.2f MB", nrow(papers), min(papers$year, na.rm = TRUE),
                max(papers$year, na.rm = TRUE), file.size("data/gendernordics.rda") / 1e6))
