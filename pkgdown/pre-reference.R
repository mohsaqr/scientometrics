# Use the same HTML tables as a knitted document in reference examples.
# Registration is local to the site build. Keep the console methods for R.
reference_table <- function(x, visible = TRUE) {
  if (!visible) return(invisible())
  result <- knitr::knit_print(x, combined = FALSE)
  html <- sub("^\n```\\{=html\\}\n", "", as.character(result))
  html <- sub("\n```\n$", "", html)
  # Put the column heading beside each cell on narrow screens. Keep the
  # original table and column headers available to assistive technology.
  doc <- xml2::read_html(paste0('<div class="result-tables">', html, '</div>'), encoding = "UTF-8")
  for (table in xml2::xml_find_all(doc, "//table")) {
    headers <- xml2::xml_find_all(table, ".//thead//th")
    labels <- trimws(xml2::xml_text(headers))
    if (!length(labels)) next
    if (length(labels) > 3L || "Note" %in% labels) {
      cells <- xml2::xml_find_all(table, ".//tbody//td")
      xml2::xml_set_attr(table, "data-wide", "true")
      xml2::xml_set_attr(cells, "data-label", rep_len(labels, length(cells)))
    }
  }
  htmltools::HTML(as.character(xml2::xml_find_first(doc, "//div[@class='result-tables']")))
}
for (class_name in c("scientometrics_result", "scientometrics_bundle", "scientometrics_table",
                     "scientometrics_table_list", "scientometrics_comparison")) {
  registerS3method("pkgdown_print", class_name, reference_table, envir = asNamespace("pkgdown"))
}
