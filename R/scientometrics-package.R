#' scientometrics: Bibliometric Analysis for Science of Science
#'
#' Studies research fields with the methods of bibliometrics and the science of
#' science. Besides the usual analyses of authors, sources, countries, keywords,
#' references and citations, it traces how a field develops: its research
#' trends, author mobility, gender dynamics, and trends compared between groups,
#' countries and regions. It builds and measures networks of collaboration,
#' co-occurrence, bibliographic coupling, co-citation and citation, and offers a
#' wide array of modern visualisations. It imports data from the main
#' bibliographic databases, among them Scopus, Web of Science, OpenAlex, Lens
#' and PubMed, merges them, disambiguates author names, and unifies the
#' spellings of keywords, institutions and cited references. Based on the
#' methodology of López-Pernas, Saqr and Apiola (2023,
#' \doi{10.1007/978-3-031-25336-2_5}).
#'
#' The functions take a bibliography with one row per paper ([data_tidy()]) or a
#' bibliometrix data frame.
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
#' * draw for print: `plot()` and [plot_save()]; in a Quarto or R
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
#' * `plot = TRUE` in an analysis draws its default figure; the `plot_`
#'   functions ([plot_bar()], [plot_bands()], [plot_lines()] and more)
#'   choose another. Printing a result names the figures that apply to it.
#' * [get_results()] takes the tables of a result.
#'
#' @importFrom rlang .data
#' @importFrom utils head tail
#' @keywords internal
"_PACKAGE"

# Every refusal of bad input is this one classed error.
.bad_input <- function(message) {
  stop(errorCondition(message, class = "scientometrics_bad_input", call = NULL))
}

# The seed of a call: the one given, or for `seed = NULL` one drawn from the random numbers of the session, which
# move on by that one draw, so that set.seed() before the call reproduces it. `room` keeps `seed + room` within
# the integers, for verbs that run from `seed`, `seed + 1`, ... .
.seed_or_drawn <- function(seed, room = 0) seed %||% sample.int(.Machine$integer.max - as.integer(room), 1L)

# One of the choices of an argument, read as match.arg() reads it (the default is its first choice; the start of
# a name is enough when it is the start of one only) and refused with the class of the package, naming the
# argument, where match.arg() raises an error of base R's class.
.bb_arg <- function(arg) {
  name <- deparse(substitute(arg))
  tryCatch(eval.parent(substitute(match.arg(arg))), error = \(refusal) {
    .bad_input(sprintf("`%s`: %s", name, sub("'arg'", "it", conditionMessage(refusal), fixed = TRUE)))
  })
}
