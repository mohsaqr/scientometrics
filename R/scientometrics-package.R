#' scientometrics: cleaning, describing and mapping scholarly literature
#'
#' The workflow of a scientometric study on a bibliometric data frame (one row
#' per paper, the columns of bibliometrix):
#'
#' * read: [read_data()], [as_tidy()];
#' * clean: [clean_authors()], [clean_keywords()], [clean_institutions()] and
#'   [clean_references()], which share their arguments and merge only what
#'   `include` names; [replace_data()] applies the answers of their sheets;
#' * describe: [analysis()] and the the describing verbs verbs;
#' * draw for print: `plot()` and [save_figures()].
#'
#' @references
#' López-Pernas, S., Saqr, M., & Apiola, M. (2023). Scientometrics: a concise
#' introduction and a detailed methodology for mapping the scientific field of
#' computing education research. In *Past, Present and Future of Computing
#' Education Research*. Springer. \doi{10.1007/978-3-031-25336-2_5}
#'
#' @importFrom rlang .data
#' @keywords internal
"_PACKAGE"

# Every refusal of bad input is this one classed error.
.bad_input <- function(message) {
  stop(errorCondition(message, class = "scientometrics_bad_input", call = NULL))
}
