# Run from the repository root with a deduplicated Learning Analytics bibliography
# (the 30 November 2026 Scopus export in the tutorial) as the first RDS argument.
# Only the derived indicators and anonymised incidence lists enter the package.
pkgload::load_all(quiet = TRUE)
path <- commandArgs(trailingOnly = TRUE)
stopifnot(length(path) == 1L)
d <- subset(data_tidy(readRDS(path)), year >= 2010 & year <= 2025)
stopifnot(nrow(d) == 9766L, !anyDuplicated(d$id))

# Reuse the disruption graph's parsing, unambiguous work aliases and tie handling.
graph <- scientometrics:::.dr_graph(scientometrics:::.bb_check(d), c("doi", "title"),
                                    "work", ";", as.character(d$id), 1L)
p <- graph$paper_edges
w <- graph$work_edges
pack <- function(row, token) {
  groups <- split(token, row)
  out <- rep(NA_character_, nrow(d))
  out[as.integer(names(groups))] <- vapply(groups, paste, "", collapse = ";")
  out
}
works <- pack(c(p$citing, w$paper), c(paste0("P", p$cited), paste0("R", w$code)))
ids <- strsplit(as.character(d$author_ids), ";", fixed = TRUE)
row <- rep(seq_len(nrow(d)), lengths(ids))
author <- trimws(unlist(ids, use.names = FALSE))
ok <- !is.na(author) & nzchar(author) & author != "[No author id available]"
codes <- match(author[ok], unique(author[ok]))
learning_analytics <- data.frame(
  id = paste0("P", seq_len(nrow(d))), year = d$year, type = d$type,
  in_title = grepl("learning analytics", d$title, ignore.case = TRUE),
  author_ids = pack(row[ok], codes), references_raw = works,
  reference_count = tabulate(c(p$citing, w$paper), nbins = nrow(d)))
stopifnot(!anyNA(d$title))
print(table(learning_analytics$year, learning_analytics$reference_count > 0))
print(c(local = nrow(p), other = nrow(w), authors = max(codes)))
save(learning_analytics, file = "data/learning_analytics.rda", compress = "xz")
