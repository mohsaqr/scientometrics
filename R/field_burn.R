# Years in the analysis after hard exclusions. Gaps count as calendar years,
# even when there were no papers. Keep the original data for historical lookups.
.burn_count <- function(burn_in, available) {
  invalid <- function() .bad_input("`burn_in` must be a whole number of years, a fraction, a percentage like '10%', or 'mid'")
  if (length(burn_in) != 1L || !is.null(dim(burn_in)) || is.na(burn_in)) invalid()
  if (is.character(burn_in)) {
    value <- tolower(trimws(burn_in))
    if (value %in% c("mid", "midpoint")) {
      burn_in <- 0.5
    } else if (grepl("^[0-9]+([.][0-9]+)? *%$", value)) {
      burn_in <- as.numeric(sub("%$", "", value)) / 100
      if (burn_in >= 1) invalid()
    } else if (grepl("^[0-9]+( *years?)?$", value)) {
      burn_in <- as.numeric(sub(" *years?$", "", value))
    } else invalid()
  }
  if (!is.numeric(burn_in) || !is.finite(burn_in) || burn_in < 0 ||
      (burn_in >= 1 && burn_in != trunc(burn_in))) invalid()
  # Avoid rounding up an exact integer twice (e.g. 7% of 100 years).
  if (burn_in > 0 && burn_in < 1) ceiling(signif(burn_in * available, 14)) else burn_in
}

.field_burn <- function(year, burn_in, drop = NULL) {
  if (identical(burn_in, 0) || identical(burn_in, 0L)) return(NULL)
  year <- year[!is.na(year)]
  if (!length(year)) .bad_input("`burn_in` needs publication years")
  period <- setdiff(seq(min(year), max(year)), drop)
  n <- .burn_count(burn_in, length(period))
  if (n == 0) return(NULL)
  if (n >= length(period)) .bad_input("`burn_in` would exclude every year")
  data.frame(from = min(period), to = max(period), excluded_years = n,
             first_year = period[n + 1], retained_years = length(period) - n)
}

.burn_rows <- function(x, burn, year = x$year) {
  if (is.null(burn) || is.null(x)) return(x)
  out <- x[!is.na(year) & year >= burn$first_year, , drop = FALSE]
  rownames(out) <- NULL
  out
}

# Status analyses estimate trends on the same eligible years. The full
# history remains available to identify earlier authors, keywords and pairs.
.trend_years <- function(year, burn_in, drop, min_papers, span, caller) {
  burn <- .field_burn(year, burn_in, drop)
  counts <- table(year)
  years <- as.numeric(names(counts))
  report <- if (is.null(burn)) rep(TRUE, length(years)) else years >= burn$first_year
  small <- years[report & counts < min_papers]
  if (length(small)) {
    message(sprintf("%s: %s with fewer than %s papers %s left out", caller, paste(small, collapse = ", "),
                    format(min_papers), if (length(small) == 1L) "is" else "are"))
  }
  keep <- report & counts >= min_papers
  years <- years[keep]
  if (length(years) < 4L) {
    .bad_input(sprintf("a trend needs four years or more with papers; the data has %d%s", length(years),
                       if (!is.null(burn)) " after `burn_in`" else if (!is.null(span)) " in the span" else ""))
  }
  list(years = years, papers = as.numeric(counts[keep]), burn = burn)
}
