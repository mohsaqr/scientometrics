# Builds `computational_thinking`, the bibliography that ships with the package: the papers with "computational
# thinking" in their title or abstract that were published in the venues dedicated to computing education
# research, as OpenAlex holds them (CC0). Run from the root of the package; it asks OpenAlex, so it needs the
# internet, and an OpenAlex key stored by key_set(provider = "openalex").
#
#   Rscript data-raw/computational_thinking.R
suppressMessages(devtools::load_all(".", quiet = TRUE))
key <- key_get(provider = "openalex")
ask <- function(path, ...) {
  request <- httr2::request(paste0("https://api.openalex.org/", path))
  request <- httr2::req_url_query(request, ..., api_key = key)
  request <- httr2::req_user_agent(request, "scientometrics (R package)")
  request <- httr2::req_retry(request, max_tries = 6, backoff = \(attempt) 3 * attempt)
  httr2::resp_body_json(httr2::req_perform(request))
}
# The venues, by their identifiers in OpenAlex (found by name on 2026-12-03).
venues <- c(
  S4363608709 = "ACM Technical Symposium on Computer Science Education (SIGCSE)",
  S7407087813 = "ACM Conference on Innovation and Technology in Computer Science Education (ITiCSE)",
  S7407085948 = "ACM Conference on International Computing Education Research (ICER)",
  S4306420430 = "Koli Calling International Conference on Computing Education Research",
  S4306417782 = "Australasian Computing Education Conference",
  S4306421215 = "Workshop in Primary and Secondary Computing Education",
  S7407104829 = "ACM Global Computing Education Conference (CompEd)",
  S2764465379 = "ACM Transactions on Computing Education",
  S4210208609 = "Journal on Educational Resources in Computing",
  S97147119 = "Computer Science Education",
  S2764653341 = "Informatics in Education",
  S4210194669 = "International Journal of Computer Science Education in Schools")
filter <- sprintf('title_and_abstract.search:"computational thinking",primary_location.source.id:%s',
                  paste(names(venues), collapse = "|"))
fields <- paste("id,doi,title,display_name,publication_year,publication_date,type,language,authorships,primary_location",
                "cited_by_count,keywords,topics,referenced_works,abstract_inverted_index,open_access,biblio,is_retracted",
                "fwci,corresponding_author_ids,corresponding_institution_ids,funders,awards", sep = ",")
works <- tempfile(fileext = ".jsonl")
out <- file(works, "w")
cursor <- "*"
while (!is.null(cursor)) {   # one page after the other: each page gives the cursor of the next
  page <- ask("works", filter = filter, `per-page` = 200, cursor = cursor, select = fields)
  if (length(page$results) == 0L) break
  writeLines(vapply(page$results, \(work) jsonlite::toJSON(work, auto_unbox = TRUE, null = "null"), character(1)), out)
  cursor <- page$meta$next_cursor
}
close(out)
papers <- data_read(works, format = "openalex_json")
# Papers only: editorials, abstracts of talks and the front matter of proceedings are left out.
papers <- subset(papers, type %in% c("article", "conference-paper", "review"))
papers <- reference_resolve(papers, key = key)
papers$file <- NULL
papers$id <- seq_len(nrow(papers))
rownames(papers) <- NULL
# What reference_resolve() could not find or describe is in its message, not kept with the data.
attr(papers, "not_found") <- NULL
attr(papers, "not_described") <- NULL
computational_thinking <- papers
save(computational_thinking, file = "data/computational_thinking.rda", compress = "xz", version = 3)
message(sprintf("computational_thinking: %d papers, %d to %d; %.2f MB", nrow(papers), min(papers$year), max(papers$year),
                file.size("data/computational_thinking.rda") / 1e6))
