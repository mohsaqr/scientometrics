#' Computational thinking in the venues of computing education research
#'
#' @description
#' A bibliography that ships with the package, for the examples and the
#' tutorials: the 760 papers with "computational thinking" in their title or
#' abstract that were published from 2007 to 2026 in the venues dedicated to
#' computing education research. It was taken from OpenAlex on 3 December
#' 2026 and read by [data_read()]; the references were written out by
#' [reference_resolve()]. Every analysis of the package runs on it.
#'
#' The venues are the ACM Technical Symposium on Computer Science Education
#' (SIGCSE), the ACM Conference on Innovation and Technology in Computer
#' Science Education (ITiCSE), the ACM Conference on International Computing
#' Education Research (ICER), Koli Calling, the Australasian Computing
#' Education Conference, the Workshop in Primary and Secondary Computing
#' Education, the ACM Global Computing Education Conference, ACM Transactions
#' on Computing Education, Computer Science Education, Informatics in
#' Education and the International Journal of Computer Science Education in
#' Schools. Of the papers, 559 are conference papers, 191 articles and 10
#' reviews; editorials, abstracts of talks and the front matter of
#' proceedings were left out.
#'
#' The data is what OpenAlex holds, and is not perfect: a paper may lack an
#' abstract or a reference list, a name may be written in two ways, and the
#' keywords are those OpenAlex assigns, not those of the authors. It is a
#' set to learn on and to test with, not a census of the field.
#'
#' @format A tidy bibliography ([data_tidy()]): a data frame with 760 rows,
#'   one per paper, and 36 columns. The ones the analyses read are:
#' \describe{
#'   \item{id}{The number of the paper in the data.}
#'   \item{title, abstract}{The title and the abstract.}
#'   \item{year, publication_date}{The year and the date of publication.}
#'   \item{journal, issn}{The venue and its ISSN.}
#'   \item{type}{`"article"`, `"conference-paper"` or `"review"`.}
#'   \item{authors}{The authors, full names, separated by `"; "`.}
#'   \item{author_ids, orcids}{The OpenAlex identifier and the ORCID of each author, in the order of the authors.}
#'   \item{corresponding_authors}{The authors OpenAlex flags as corresponding.}
#'   \item{institutions, addresses}{The institutions of the authors, and the addresses as written.}
#'   \item{country, country_codes}{The country of each author, in the order of the authors, by name and by two-letter code.}
#'   \item{corresponding_country}{The country of the corresponding author, or of the first author who has one.}
#'   \item{keywords, topics}{The keywords and the topics OpenAlex assigns to the paper.}
#'   \item{references}{The cited works, each written as first author, year, source, volume, page and DOI.}
#'   \item{references_raw}{The cited works as OpenAlex identifiers.}
#'   \item{cited_by_count}{The citations OpenAlex counted on the day the data was taken.}
#'   \item{doi, source_id}{The DOI and the OpenAlex identifier of the paper.}
#'   \item{open_access, language, funding_details}{The open-access status, the language and the funders.}
#' }
#'
#' @source OpenAlex (<https://openalex.org>), whose data is dedicated to the
#'   public domain (CC0). The script that builds the data is
#'   `data-raw/computational_thinking.R` in the source of the package.
#'
#' @references
#' Saqr, M., Ng, K., Oyelere, S. S., & Tedre, M. (2021). People, ideas,
#' milestones: A scientometric study of computational thinking. *ACM
#' Transactions on Computing Education, 21*(3), 1-17. \doi{10.1145/3445984}
#'
#' Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index of
#' scholarly works, authors, venues, institutions, and concepts.
#' \doi{10.48550/arXiv.2205.01833}
#'
#' @examples
#' whole <- field(computational_thinking)
#' whole
#' cited <- references(computational_thinking, analysis = "ranking", n = 5)
#' cited
"computational_thinking"

#' Gender equality in the research of the Nordic countries
#'
#' @description
#' A second bibliography that ships with the package, for the chapter on
#' gender and for examples about it: 3,410 works on gender equality with an
#' author at an institution in Denmark, Finland, Iceland, Norway or Sweden,
#' published from 1965 to 2026. It was exported from the works page of
#' openalex.org on 6 December 2026 and read by [data_read()].
#'
#' Of the works, 2,641 are articles, 499 book chapters, 116 preprints, 105
#' conference papers and 49 reviews. An author in Sweden is on 1,641 of them,
#' in Norway on 726, in Denmark on 677, in Finland on 598 and in Iceland on
#' 19. 1,970 works have an abstract and 2,775 a reference list.
#'
#' The data is what OpenAlex holds, and is not perfect: the keywords are those
#' OpenAlex assigns, a name may be written in two ways, the references are
#' OpenAlex identifiers of works, not written out, and 2026 is not complete.
#' It is a set to learn on, not a census of the field.
#'
#' @format A tidy bibliography ([data_tidy()]): a data frame with 3,410 rows,
#'   one per work, and 23 columns:
#' \describe{
#'   \item{id}{The number of the work in the data.}
#'   \item{source_id}{The OpenAlex identifier of the work.}
#'   \item{title, abstract}{The title and the abstract.}
#'   \item{year, publication_date}{The year and the date of publication.}
#'   \item{journal, issn}{The source and its ISSNs.}
#'   \item{type}{`"article"`, `"book-chapter"`, `"preprint"`, `"conference-paper"` or `"review"`.}
#'   \item{language}{The language, as a two-letter code.}
#'   \item{authors}{The authors, full names, separated by `"; "`.}
#'   \item{author_ids, orcids}{The OpenAlex identifier and the ORCID of each author, in the order of the authors.}
#'   \item{institutions}{The institution of each author, in the order of the authors.}
#'   \item{country, country_codes}{The country of each author, in the order of the authors, by name and by two-letter code.}
#'   \item{keywords, topics}{The keywords and the topics OpenAlex assigns to the work.}
#'   \item{references}{The cited works, as OpenAlex identifiers.}
#'   \item{cited_by_count}{The citations OpenAlex counted on the day the data was taken.}
#'   \item{doi}{The DOI.}
#'   \item{open_access, funding_details}{The open-access status and the funders.}
#' }
#'
#' @source OpenAlex (<https://openalex.org>), whose data is dedicated to the
#'   public domain (CC0). The export and the script that builds the data are
#'   in `data-raw/` in the source of the package.
#'
#' @references
#' Priem, J., Piwowar, H., & Orr, R. (2022). OpenAlex: A fully-open index of
#' scholarly works, authors, venues, institutions, and concepts.
#' \doi{10.48550/arXiv.2205.01833}
#'
#' @examples
#' papers <- nordic_gender_equality
#' assigned <- gender_infer(papers)
#' women <- gender_authorship(assigned)
#' women
"nordic_gender_equality"
