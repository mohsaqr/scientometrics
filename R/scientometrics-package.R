#' scientometrics: cleaning, describing and mapping scholarly literature
#'
#' The package carries a scientometric study from the exported records to
#' the tables and figures of a paper. Every verb works on one shape of
#' data, a bibliography with one row per paper and plain columns
#' ([data_tidy()]), and also takes a bibliometrix data frame as it is.
#'
#' * read: [data_read()] for the exports of the main databases
#'   ([data_formats()] lists them), [data_tidy()] and [data_bibliometrix()];
#'   [data_filter()] to keep the years studied;
#' * clean: [data_clean()] for the safe steps in one call;
#'   [author_clean()], [keyword_clean()], [institution_clean()] and
#'   [reference_clean()], which share their arguments and merge only what
#'   `include` names; [data_replace()] applies the answers of their sheets;
#'   [data_duplicates()] and [country_extract()];
#' * describe: [data_descriptives()] and the describing verbs ([keyword_descriptives()],
#'   [keyword_trends()], [author_hindex()], [citation_percentiles()], [citation_disruption()],
#'   the `author_` and `reference_` verbs, and more), each returning a
#'   result whose tables [get_results()] gives as data frames;
#' * map: [three_fields()], [network_coupling()] and the network verbs;
#' * draw for print: `plot()` and [figure_save()]; in a Quarto or R
#'   Markdown document a result is shown as tables ([knit_print]).
#'
#' @section How the functions are named:
#' Every function starts with its subject, except [get_results()], which takes the tables of any result.
#'
#' * The name of a subject alone runs its analyses: [authors()],
#'   [authorship()], [keywords()], [vocabulary()], [themes()], [references()],
#'   [citations()], [sources()], [countries()], [institutions()], [field()]
#'   and [networks()]. `analysis = "core"` (the default), `"all"`, or the
#'   name of one analysis.
#' * `subject_word()` is one operation with its own arguments:
#'   `authorship(data, analysis = "survival")` is [authorship_survival()].
#'   The second word is a verb when the function changes or loads the data
#'   ([author_clean()], [keyword_merge()], [data_read()]) and a noun naming
#'   the result when it analyses ([keyword_trends()], [citation_ranking()]).
#' * `_descriptives` is one row per entry; `_trends` is year by year with
#'   tests of trend. `author_` and `keyword_` follow single entries;
#'   `authorship_`, `vocabulary_` and `field_` the whole.
#' * `plot = TRUE` in an analysis draws its default figure; the `figure_`
#'   functions ([figure_bar()], [figure_bands()], [figure_lines()] and more)
#'   choose another. Printing a result names the figures that apply to it.
#' * [get_results()] takes the tables of a result.
#'
#' The earlier names work for one more version with a warning: see
#' [renamed].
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

# One of the choices of an argument, read as match.arg() reads it (the default is its first choice; the start of
# a name is enough when it is the start of one only) and refused with the class of the package, naming the
# argument, where match.arg() raises an error of base R's class.
.bb_arg <- function(arg) {
  name <- deparse(substitute(arg))
  tryCatch(eval.parent(substitute(match.arg(arg))), error = \(refusal) {
    .bad_input(sprintf("`%s`: %s", name, sub("'arg'", "it", conditionMessage(refusal), fixed = TRUE)))
  })
}
