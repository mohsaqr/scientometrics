#' scientometrics: cleaning, describing and mapping scholarly literature
#'
#' The package carries a scientometric study from the exported records to
#' the tables and figures of a paper. Every verb works on one shape of
#' data, a bibliography with one row per paper and plain columns
#' ([as_tidy()]), and also takes a bibliometrix data frame as it is.
#'
#' * read: [read_data()] for the exports of the main databases
#'   ([read_formats()] lists them), [as_tidy()] and [as_bibliometrix()];
#'   [filter_years()] to keep the years studied;
#' * clean: [clean_data()] for the safe steps in one call;
#'   [clean_authors()], [clean_keywords()], [clean_institutions()] and
#'   [clean_references()], which share their arguments and merge only what
#'   `include` names; [replace_data()] applies the answers of their sheets;
#'   [duplicates()] and [extract_countries()];
#' * describe: [analysis()] and the describing verbs ([frequencies()],
#'   [trends()], [hindex()], [citation_percentiles()], [disruption_index()],
#'   the `author_` and `reference_` verbs, and more), each returning a
#'   result whose tables [get_results()] gives as data frames;
#' * map: [three_fields()], [coupling_map()] and the network verbs;
#' * draw for print: `plot()` and [save_figures()]; in a Quarto or R
#'   Markdown document a result is shown as tables ([knit_print]).
#'
#' @references
#' López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: A concise
#' introduction and a detailed methodology for mapping the scientific field of
#' computing education research. In *Past, Present and Future of Computing
#' Education Research* (pp. 79-99). Springer.
#' \doi{10.1007/978-3-031-25336-2_5}
#'
#' @importFrom rlang .data
#' @importFrom utils head tail
#' @keywords internal
"_PACKAGE"

# Every refusal of bad input is this one classed error.
.bad_input <- function(message) {
  stop(errorCondition(message, class = "scientometrics_bad_input", call = NULL))
}
