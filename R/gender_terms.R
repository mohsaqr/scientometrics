# ---- papers about gender: the terms and the search -----------------------------------------------
#
# Three groups, because the published filters show that the words differ greatly in precision:
# "subject" (a match alone marks the paper), "variable" (sex as a description of the sample) and "equality"
# (words that count only beside a term of the subject). The terms are written as data_subset() reads them.

.gt_groups <- c("subject", "variable", "equality")

.gt_listed <- list(
  subject = list(
    gender = "gender*",
    `sex as a topic` = c("sex difference", "sex gap", "sex bias", "sex discrimination", "sex equality", "sex equity",
                         "sex segregation", "sex role", "sex based", "sex specific", "sex related", "sexism", "sexist"),
    `women and girls` = c("woman", "girl"),
    theory = c("feminis*", "feminin*", "masculin*", "patriarch*"),
    `named phenomena` = c("male dominated", "female dominated", "glass ceiling", "leaky pipeline", "stereotype threat",
                          "sexual harassment"),
    `gender identity and sexuality` = c("lgbt*", "transgender", "non binary", "nonbinary", "queer",
                                        "sexual orientation"),
    intersectionality = "intersectional*"),
  variable = list(
    `sex labels` = c("female", "male", "sex"),
    people = c("men", "boy"),
    parents = c("mother", "father")),
  equality = list(
    equality = c("equality", "inequality", "equity", "inequity"),
    gaps = c("disparit*", "achievement gap", "underrepresent*", "under represent*"),
    bias = c("discriminat*", "bias*", "stereotyp*"),
    inclusion = c("diversity", "inclusion", "inclusive", "fairness", "empower*")))

# The list as a table: `group`, `category`, `term`.
.gt_table <- function() {
  rows <- lapply(names(.gt_listed), \(group) {
    categories <- .gt_listed[[group]]
    data.frame(group = group, category = rep(names(categories), lengths(categories)),
               term = unlist(categories, use.names = FALSE), stringsAsFactors = FALSE)
  })
  do.call(rbind, rows)
}

# Terms to add: words or phrases (to the subject, category "added"), or a table with `term` and, if wanted,
# `group` and `category`.
.gt_include <- function(include) {
  if (is.null(include)) return(NULL)
  if (is.character(include)) include <- data.frame(term = include, stringsAsFactors = FALSE)
  if (!(is.data.frame(include) && "term" %in% names(include))) {
    .bad_input("`include` must be words or phrases, or a data frame with a column `term` (and, if wanted, `group` and `category`)")
  }
  term <- .ds_terms(as.character(include$term), "include")
  if (length(term) != nrow(include) || anyDuplicated(tolower(term)) > 0L) .bad_input("`include` names a term twice")
  group <- if ("group" %in% names(include)) as.character(include$group) else rep("subject", length(term))
  if (!all(group %in% .gt_groups)) {
    .bad_input(sprintf("`group` in `include` must be among %s", paste(dQuote(.gt_groups, FALSE), collapse = ", ")))
  }
  category <- if ("category" %in% names(include)) as.character(include$category) else rep("added", length(term))
  data.frame(group = group, category = category, term = term, stringsAsFactors = FALSE)
}

# A table of terms someone gives whole: the three columns, groups among the three, every term readable.
.gt_given <- function(terms) {
  if (is.null(terms)) return(.gt_table())
  if (!(is.data.frame(terms) && all(c("group", "category", "term") %in% names(terms)) && nrow(terms) > 0L)) {
    .bad_input("`terms` must be a table as gender_terms() gives it: `group`, `category` and `term`")
  }
  given <- data.frame(group = as.character(terms$group), category = as.character(terms$category),
                      term = .ds_valid(as.character(terms$term), "terms"), stringsAsFactors = FALSE)
  if (!all(given$group %in% .gt_groups)) {
    .bad_input(sprintf("`group` in `terms` must be among %s", paste(dQuote(.gt_groups, FALSE), collapse = ", ")))
  }
  if (anyNA(given$term) || !all(nzchar(trimws(given$term)))) .bad_input("`terms` holds an empty term")
  if (anyDuplicated(tolower(given$term)) > 0L) .bad_input("`terms` names a term twice")
  given
}

# The table after `include` and `remove`.
.gt_edited <- function(table, include, remove) {
  added <- .gt_include(include)
  if (!is.null(added)) {
    again <- tolower(added$term) %in% tolower(table$term)
    if (any(again)) .bad_input(sprintf("`include` names a term the list has: %s", added$term[again][1L]))
    table <- rbind(table, added)
  }
  if (!is.null(remove)) {
    taken <- .ds_terms(remove, "remove")
    unknown <- !tolower(taken) %in% tolower(table$term)
    if (any(unknown)) .bad_input(sprintf("`remove` names a term the list does not have: %s", taken[unknown][1L]))
    table <- table[!tolower(table$term) %in% tolower(taken), , drop = FALSE]
  }
  table <- table[order(match(table$group, .gt_groups)), , drop = FALSE]
  rownames(table) <- NULL
  table
}

#' List the terms that mark a paper as about gender
#'
#' @description
#' `gender_terms()` gives the terms `data_subset(gender_terms = TRUE)` looks for, in three
#' groups: `"subject"`, the words that name gender as a subject (`gender*`,
#' `woman`, `sexism`, `feminis*`); `"variable"`, the words that describe a
#' sample by sex (`female`, `male`); and `"equality"`, words such as
#' `equity` and `bias*` that say something about gender only beside a term
#' of the subject. `include` adds terms and `remove` takes terms out.
#' `data_subset(gender_terms = )` names which of the three lists keep a
#' paper.
#'
#' @details
#' The list is compiled from published search queries and filters: the
#' query of Elsevier's 2023 mapping of research to the Sustainable
#' Development Goals for goal 5 (James, 2023), the query of the Aurora Universities
#' Network for the same goal (Vanderfeesten et al., 2020), and the filters
#' for sex-specific evidence of Montgomery and Sherif (2000), Moerman et al.
#' (2009) and Stewart et al. (2014). The terms of those queries about
#' reproductive health, violence and land rights are left out: they mark a
#' development target, not gender in research. `leaky pipeline`,
#' `stereotype threat`, the terms of gender identity and sexuality and
#' `intersectional*` are added to the sources. `female` and `male` are in
#' the variable group whatever follows them: "32 female students"
#' describes a sample.
#'
#' No filter keeps its published sensitivity and precision on another
#' topic (Lorenzetti & Lin, 2017, found 14% to 93% and 18% to 51%), and
#' this list has not been measured on a labelled sample. Read the papers
#' found, and check the list on the corpus it is used on.
#'
#' A term is written as [data_subset()] reads it: a word finds its singular
#' and its plural (`woman` finds `women`), `*` stands for any ending, a
#' phrase overlooks the punctuation between its words (`sex based` finds
#' `sex-based`), and `{...}` is matched as written.
#'
#' @param group The groups wanted, among `"subject"`, `"variable"` and
#'   `"equality"`. Default `NULL`: all three.
#' @param include Terms to add: words or phrases, which join the `"subject"`
#'   group under the category `"added"`; or a data frame with a column
#'   `term` and, if wanted, `group` and `category`. Default `NULL`.
#' @param remove Terms of the list to take out, as the list writes them.
#'   Default `NULL`.
#'
#' @param data A bibliography, to count the papers of each term. Default
#'   `NULL`: the list alone.
#' @param fields With `data`, the fields searched, as in [data_subset()].
#'
#' @return A data frame with one row per term: `group`, `category` and
#'   `term`, the subject first. Give it, edited or not, to the `gender_terms` of
#'   [data_subset()]. With `data`, two more columns: `papers` (the papers
#'   that hold the term in any field searched) and `in_title_or_keywords`;
#'   for the equality group both count only the papers that also hold a
#'   term of the subject.
#'
#'   Raises `scientometrics_bad_input` when `group`, `include` or `remove` is
#'   not as described, when `include` names a term the list has, and when
#'   `remove` names one it does not have.
#'
#' @references
#' James, C. (2023). *Elsevier 2023 Sustainable Development Goals (SDGs)
#' mapping* \[Data set\]. Elsevier. \doi{10.17632/y2zyy9vwzy}
#'
#' Lorenzetti, D. L., & Lin, Y. (2017). Locating sex- and gender-specific
#' data in health promotion research: Evaluating the sensitivity and
#' precision of published filters. *Journal of the Medical Library
#' Association, 105*(3), 216-225. \doi{10.5195/jmla.2017.236}
#'
#' Montgomery, C. H., & Sherif, K. (2000). The information problem in
#' women's health: A piece of the solution. *Journal of Women's Health &
#' Gender-Based Medicine, 9*(5), 529-536. \doi{10.1089/15246090050073611}
#'
#' Moerman, C. J., Deurenberg, R., & Haafkens, J. A. (2009). Locating
#' sex-specific evidence on clinical questions in MEDLINE: A search filter
#' for use on OvidSP. *BMC Medical Research Methodology, 9*, 25.
#' \doi{10.1186/1471-2288-9-25}
#'
#' Stewart, F., Fraser, C., Robertson, C., Avenell, A., Archibald, D.,
#' Douglas, F., Hoddinott, P., van Teijlingen, E., & Boyers, D. (2014). Are
#' men difficult to find? Identifying male-specific studies in MEDLINE and
#' Embase. *Systematic Reviews, 3*, 78. \doi{10.1186/2046-4053-3-78}
#'
#' Vanderfeesten, M., Otten, R., & Spielberg, E. (2020). *Search queries
#' for "Mapping research output to the Sustainable Development Goals
#' (SDGs)"* (Version 5.0). Zenodo. \doi{10.5281/zenodo.3817445}
#'
#' @seealso [data_subset()] to find the papers; [data_subset()] for the
#'   way a term is read.
#'
#' @examples
#' terms <- gender_terms()
#' terms
#' subject <- gender_terms(group = "subject")
#' mine <- gender_terms(group = "subject", include = "gender pay gap", remove = "queer")
#' papers <- data.frame(
#'   title = c("Gender differences in help seeking", "Fairness of models"),
#'   abstract = c("Women asked more often; a matter of equity.", "Bias is measured.")
#' )
#' counted <- gender_terms(data = papers)
#' about_gender <- data_subset(papers, gender_terms = mine)
#' @export
gender_terms <- function(group = NULL, include = NULL, remove = NULL, data = NULL, fields = .ds_fields) {
  if (!(is.null(group) || (is.character(group) && length(group) >= 1L && all(group %in% .gt_groups)))) {
    .bad_input(sprintf("`group` must be among %s", paste(dQuote(.gt_groups, FALSE), collapse = ", ")))
  }
  table <- .gt_edited(.gt_table(), include, remove)
  # Counted on the whole list (a word of equality needs the subject beside it), then cut to the groups wanted.
  if (!is.null(data)) table <- .gt_counted(table, data, fields)
  if (!is.null(group)) table <- table[table$group %in% group, , drop = FALSE]
  rownames(table) <- NULL
  table
}

# Whether each paper holds each term, in any of `texts`: a papers x terms logical matrix.
.gt_held <- function(texts, terms) {
  held <- vapply(terms, \(term) .ds_found(texts, .ds_patterns(.ds_term(term), TRUE)), logical(length(texts[[1L]])))
  matrix(held, ncol = length(terms))
}

# The terms each paper holds, written as one text; NA for a paper that holds none.
.gt_written <- function(held, terms) {
  cells <- which(held, arr.ind = TRUE)
  written <- rep(NA_character_, nrow(held))
  if (nrow(cells) == 0L) return(written)
  joined <- vapply(split(terms[cells[, "col"]], cells[, "row"]), paste, character(1), collapse = "; ")
  written[as.integer(names(joined))] <- joined
  written
}

# What `gender_terms` of data_subset() asks for: the table of terms and the lists that keep a paper, or NULL.
.gt_asked <- function(gender_terms) {
  if (is.null(gender_terms) || isFALSE(gender_terms)) return(NULL)
  if (isTRUE(gender_terms)) gender_terms <- "subject"
  if (is.data.frame(gender_terms)) {
    table <- .gt_edited(.gt_given(gender_terms), NULL, NULL)
    return(list(table = table, groups = intersect(.gt_groups, table$group)))
  }
  if (!(is.character(gender_terms) && length(gender_terms) >= 1L && !anyDuplicated(gender_terms) &&
        all(gender_terms %in% .gt_groups))) {
    .bad_input(sprintf("`gender_terms` must be TRUE, one or more of %s, or a table of terms as gender_terms() gives it",
                       paste(dQuote(.gt_groups, FALSE), collapse = ", ")))
  }
  list(table = .gt_table(), groups = gender_terms)
}

# The papers that hold a term of the lists `groups`, among those of `texts` (folded, one element per column
# searched; `of_field` names the field of each): which are kept, the four columns that say why, and the words of
# the message.
.gt_marked <- function(texts, of_field, table, groups) {
  found <- .gt_held(texts, table$term)
  holds <- vapply(.gt_groups, \(group) rowSums(found[, table$group == group, drop = FALSE]) > 0L, logical(nrow(found)))
  holds <- matrix(holds, ncol = length(.gt_groups), dimnames = list(NULL, .gt_groups))
  kept <- rowSums(holds[, groups, drop = FALSE]) > 0L
  # The first of the three lists a paper holds a term of.
  level <- .gt_groups[max.col(holds, ties.method = "first")]
  level[rowSums(holds) == 0L] <- NA_character_
  marking <- table$group != "equality"
  is_equal <- !marking
  fields <- unique(of_field)
  in_field <- if (any(marking)) {
    patterns <- .ds_patterns(vapply(table$term[marking], .ds_term, character(1)), TRUE)
    vapply(fields, \(field) .ds_found(texts[of_field == field], patterns), logical(nrow(found)))
  } else {
    rep(FALSE, nrow(found) * length(fields))
  }
  columns <- data.frame(gender_level = level,
                        gender_terms = .gt_written(found[, marking, drop = FALSE], table$term[marking]),
                        gender_fields = .gt_written(matrix(in_field, ncol = length(fields)), fields),
                        gender_equality = .gt_written(found[, is_equal, drop = FALSE], table$term[is_equal]),
                        stringsAsFactors = FALSE)
  counted <- vapply(groups, \(group) sprintf("%s of the %s", format(sum(holds[, group]), big.mark = ","), group), character(1))
  said <- sprintf("holding a term of gender: %s; %s name gender or sex in the title or keywords",
                  paste(counted, collapse = ", "),
                  format(sum(kept & grepl("title|keywords", columns$gender_fields)), big.mark = ","))
  list(kept = kept, columns = columns, said = said)
}

# The papers of each term: `papers` in any field searched, `in_title_or_keywords`. A word of equality counts
# beside a term of the subject only.
.gt_counted <- function(table, data, fields) {
  papers <- data_tidy(data)
  asked <- lapply(.ds_asked(fields), intersect, y = names(papers))
  held <- names(asked)[lengths(asked) > 0L]
  if (length(held) == 0L) .bad_input(sprintf("`data` has no %s", paste(sprintf("`%s`", names(asked)), collapse = ", ")))
  texts <- lapply(papers[unlist(asked[held], use.names = FALSE)], .ds_fold)
  of_field <- rep(held, lengths(asked[held]))
  found <- .gt_held(texts, table$term)
  naming <- of_field %in% c("title", "keywords", "keywords_plus")
  named_in <- if (any(naming)) .gt_held(texts[naming], table$term) else found & FALSE
  about <- rowSums(found[, table$group == "subject", drop = FALSE]) > 0L
  beside <- table$group == "equality"
  found[, beside] <- found[, beside, drop = FALSE] & about
  named_in[, beside] <- named_in[, beside, drop = FALSE] & about
  data.frame(table, papers = as.integer(colSums(found)), in_title_or_keywords = as.integer(colSums(named_in)),
             stringsAsFactors = FALSE)
}
