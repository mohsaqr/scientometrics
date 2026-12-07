# Keywords read from text (the abstracts), by three methods that need no model and
# no other package: RAKE, TF-IDF and TextRank. Everything is computed on all the
# papers at once, on vectors, never paper by paper.

# English words that carry no topic: the delimiters of a phrase.
.kx_stop_words <- c(
  "a", "about", "above", "across", "after", "again", "against", "all", "almost", "also", "although", "always", "am",
  "among", "an", "and", "another", "any", "are", "as", "at", "be", "became", "because", "become", "been", "before",
  "being", "below", "between", "both", "but", "by", "can", "cannot", "could", "did", "do", "does", "doing", "done",
  "down", "due", "during", "each", "either", "else", "especially", "etc", "even", "ever", "every", "few", "first",
  "for", "from", "further", "had", "has", "have", "having", "he", "hence", "her", "here", "hers", "herself", "him",
  "himself", "his", "how", "however", "i", "if", "in", "including", "into", "is", "it", "its", "itself", "just", "may",
  "me", "might", "more", "moreover", "most", "much", "must", "my", "myself", "namely", "neither", "no", "nor", "not",
  "now", "of", "off", "often", "on", "once", "one", "only", "onto", "or", "other", "others", "our", "ours",
  "ourselves", "out", "over", "own", "per", "rather", "same", "second", "several", "shall", "she", "should", "since",
  "so", "some", "such", "than", "that", "the", "their", "theirs", "them", "themselves", "then", "there", "thereby",
  "therefore", "these", "they", "third", "this", "those", "though", "three", "through", "throughout", "thus", "to",
  "together", "too", "toward", "towards", "two", "under", "until", "up", "upon", "us", "use", "used", "using", "very",
  "via", "was", "we", "well", "were", "what", "when", "where", "whereas", "whether", "which", "while", "who", "whom",
  "whose", "why", "will", "with", "within", "without", "would", "yet", "you", "your", "yours", "yourself", "yourselves")

# The headings of an abstract: they say how a paper is laid out, not what it is
# about. They end a phrase only when `boilerplate = TRUE`, and the list is kept to
# these four on purpose: any other word is for the user to name in `stop_words`.
.kx_boilerplate <- c("paper", "results", "methods", "discussion")

# The words of every text, in order: `doc` (the text), `run` (a stretch of words
# between two stop words or two punctuation marks: a candidate phrase) and `word`.
# Stop words and numbers are not kept; they only end a run.
.kx_tokens <- function(text, stop_words) {
  text <- tolower(as.character(text))
  # A Scopus abstract ends with its copyright line: it is not part of the text.
  text <- sub("[[:space:]]*(\u00a9|\\(c\\)[[:space:]]+[0-9]{4}).*$", "", text)
  text[is.na(text)] <- ""
  chunks <- strsplit(text, "[^\\p{L}\\p{N}'\u2019[:space:]-]+|[[:space:]]-+[[:space:]]", perl = TRUE)
  doc <- rep.int(seq_along(chunks), lengths(chunks))
  flat <- unlist(chunks, use.names = FALSE)
  words <- regmatches(flat, gregexpr("[\\p{L}\\p{N}]+(?:[-'\u2019][\\p{L}\\p{N}]+)*", flat, perl = TRUE))
  chunk <- rep.int(seq_along(words), lengths(words))
  word <- unlist(words, use.names = FALSE)
  if (length(word) == 0L) return(data.frame(doc = integer(), run = integer(), word = character(), stringsAsFactors = FALSE))
  ends <- word %in% stop_words | grepl("^[0-9][0-9.,-]*$", word) | nchar(word) < 2L
  first_of_chunk <- c(TRUE, chunk[-1L] != chunk[-length(chunk)])
  # A run starts after a stop word and at the start of a chunk.
  starts <- !ends & (first_of_chunk | c(TRUE, ends[-length(ends)]))
  run <- cumsum(starts)
  data.frame(doc = doc[chunk][!ends], run = run[!ends], word = word[!ends], stringsAsFactors = FALSE)
}

# One row per run: the text, the phrase and the number of its words.
.kx_phrases <- function(tokens) {
  size <- tabulate(match(tokens$run, unique(tokens$run)))
  first <- !duplicated(tokens$run)
  data.frame(doc = tokens$doc[first], run = tokens$run[first],
             phrase = vapply(split(tokens$word, tokens$run), paste, character(1), collapse = " ", USE.NAMES = FALSE),
             size = size, stringsAsFactors = FALSE)
}

# RAKE (Rose et al., 2010). A word scores its degree over its frequency: the words
# it stands with in the candidate phrases of the text (itself included), over the
# times it is written. A phrase scores the sum of its words.
.kx_rake <- function(tokens, ngrams) {
  phrases <- .kx_phrases(tokens)
  phrases <- phrases[phrases$size <= ngrams, ]
  kept <- tokens[tokens$run %in% phrases$run, ]
  key <- match(paste(kept$doc, kept$word, sep = "\r"), unique(paste(kept$doc, kept$word, sep = "\r")))
  frequency <- tabulate(key)
  degree <- .bb_sum_by(phrases$size[match(kept$run, phrases$run)], key, length(frequency))
  runs <- match(kept$run, phrases$run)
  phrases$score <- .bb_sum_by((degree / frequency)[key], runs, nrow(phrases))
  phrases[c("doc", "phrase", "score")]
}

# Every stretch of one to `ngrams` words inside a run: `doc` and `phrase`, in the order they are written (of those
# that start at one word, the shorter first).
.kx_grams <- function(tokens, ngrams) {
  n <- nrow(tokens)
  grams <- lapply(seq_len(ngrams), \(size) {
    if (n < size) return(NULL)
    start <- seq_len(n - size + 1L)
    whole <- tokens$run[start] == tokens$run[start + size - 1L]
    start <- start[whole]
    pieces <- lapply(seq_len(size) - 1L, \(step) tokens$word[start + step])
    data.frame(doc = tokens$doc[start], phrase = do.call(paste, pieces), start = start, stringsAsFactors = FALSE)
  })
  grams <- do.call(rbind, grams)
  grams <- grams[order(grams$start, method = "radix"), c("doc", "phrase")]
  rownames(grams) <- NULL
  grams
}

# Every stretch of exactly `ngrams` words, with the times it is written in the text:
# the terms of bibliometrix::termExtraction(), but a stretch never runs over a stop
# word, a number or a punctuation mark.
.kx_ngrams <- function(tokens, ngrams) {
  n <- nrow(tokens)
  start <- seq_len(max(0L, n - ngrams + 1L))
  start <- start[tokens$run[start] == tokens$run[start + ngrams - 1L]]
  # Enough words in the texts, but in no text as many in a row.
  if (length(start) == 0L) return(data.frame(doc = integer(), phrase = character(), score = numeric(), stringsAsFactors = FALSE))
  phrase <- do.call(paste, lapply(seq_len(ngrams) - 1L, \(step) tokens$word[start + step]))
  pair <- paste(tokens$doc[start], phrase, sep = "\r")
  first <- !duplicated(pair)
  data.frame(doc = tokens$doc[start][first], phrase = phrase[first], score = as.numeric(tabulate(match(pair, pair[first]))),
             stringsAsFactors = FALSE)
}

# TF-IDF (Sparck Jones, 1972; Salton & Buckley, 1988): the times a phrase is written
# in a text, times the logarithm of the texts over the texts that have it.
.kx_tfidf <- function(tokens, ngrams, n_docs) {
  grams <- .kx_grams(tokens, ngrams)
  pair <- paste(grams$doc, grams$phrase, sep = "\r")
  first <- !duplicated(pair)
  counted <- data.frame(doc = grams$doc[first], phrase = grams$phrase[first],
                        tf = tabulate(match(pair, pair[first])), stringsAsFactors = FALSE)
  with_it <- tabulate(match(counted$phrase, unique(counted$phrase)))
  counted$score <- counted$tf * log(n_docs / with_it[match(counted$phrase, unique(counted$phrase))])
  counted[c("doc", "phrase", "score")]
}

# The PageRank of every word in the graph of its own text (Brin & Page, 1998), all
# texts at once: an edge joins two words written within `window` words of each
# other in one run, weighted by the times they are. A word with no edge shares its
# weight among the words of its text. Scores add to 1 in each text.
.kx_pagerank <- function(tokens, window, damping = 0.85, tolerance = 1e-8, most = 200L) {
  node_key <- paste(tokens$doc, tokens$word, sep = "\r")
  nodes <- unique(node_key)
  node <- match(node_key, nodes)
  node_doc <- tokens$doc[!duplicated(node_key)]
  n <- nrow(tokens)
  pairs <- lapply(seq_len(window - 1L), \(step) {
    if (n <= step) return(NULL)
    start <- seq_len(n - step)
    same <- tokens$run[start] == tokens$run[start + step] & node[start] != node[start + step]
    cbind(node[start][same], node[start + step][same])
  })
  pairs <- do.call(rbind, pairs)
  from <- c(pairs[, 1L], pairs[, 2L])
  to <- c(pairs[, 2L], pairs[, 1L])
  strength <- tabulate(from, nbins = length(nodes))
  docs <- match(node_doc, unique(node_doc))
  in_doc <- tabulate(docs)[docs]
  score <- 1 / in_doc
  # Each pass needs the scores of the pass before; it stops when they no longer move.
  pass <- \(score) {
    received <- .bb_sum_by(score[from] / strength[from], to, length(nodes))
    loose <- .bb_sum_by(ifelse(strength == 0L, score, 0), docs, max(docs))[docs]
    (1 - damping) / in_doc + damping * (received + loose / in_doc)
  }
  ranked <- .bb_until(score, pass, \(before, after) max(abs(after - before)) < tolerance, most)
  score <- ranked$value
  moved <- max(abs(ranked$value - ranked$before))
  if (!ranked$settled) {
    warning(warningCondition(sprintf("TextRank did not settle in %d passes (last change %.2g)", most, moved),
                             class = "scientometrics_no_converge", call = NULL))
  }
  list(node = node, score = score)
}

# TextRank (Mihalcea & Tarau, 2004): a phrase scores the sum of the PageRank of its words.
.kx_textrank <- function(tokens, ngrams, window) {
  ranked <- .kx_pagerank(tokens, window)
  phrases <- .kx_phrases(tokens)
  phrases$score <- .bb_sum_by(ranked$score[ranked$node], match(tokens$run, phrases$run), nrow(phrases))
  phrases <- phrases[phrases$size <= ngrams, ]
  phrases[c("doc", "phrase", "score")]
}

#' Read keywords out of the abstracts
#'
#' `keyword_extract()` reads keywords out of a text column, the abstracts by
#' default, and writes them to a new column beside the authors' own. The
#' result is a keyword column like any other: [keyword_descriptives()], [keyword_trends()],
#' [keyword_clean()] and [network_of()] work on it, and it gives keywords to
#' the papers whose authors gave none. It needs no language model and no
#' other package.
#'
#' A candidate phrase is a stretch of words between two stop words or two
#' punctuation marks; a number ends a phrase too, and the copyright line that
#' ends a Scopus abstract is left out. The methods rank the candidates of
#' each text:
#' * `"rake"` (Rose et al., 2010): a word scores its degree over its
#'   frequency, the number of words it stands with in the candidate phrases
#'   of the text (itself included) over the times it is written, and a phrase
#'   the sum of its words. It favours longer phrases, and reads one text at a
#'   time. A phrase longer than `ngrams` words is no candidate.
#' * `"tfidf"` (Sparck Jones, 1972; Salton & Buckley, 1988): every stretch of
#'   one to `ngrams` words scores \deqn{\mathrm{tf} \times \log(N / n),}{tf *
#'   log(N / n),} the times it is written in the text, times the logarithm of
#'   the number of texts \eqn{N} over the number of texts that have it
#'   \eqn{n}. It favours what sets a text apart; a phrase in every text
#'   scores 0 and comes last.
#' * `"textrank"`: the words of a text are a graph, two words joined when
#'   they are written within `window` words of each other in one phrase,
#'   weighted by the times they are; a word scores its PageRank in that graph
#'   (Brin & Page, 1998; damping 0.85, until no score moves by 1e-8, at most
#'   200 passes), and a phrase the sum of its words. The scores of the words
#'   of a text add to 1.
#' * `"ngrams"`: every stretch of exactly `ngrams` words, scored by the times
#'   it is written in the text: the terms of `bibliometrix::termExtraction()`
#'   for counting across the corpus, except that a stretch never runs over a
#'   stop word, a number or a punctuation mark, so no term joins the end of
#'   one sentence to the start of the next. All are kept unless `n` is given.
#'
#' None of the four reads grammar: a phrase is what the stop words leave, not
#' a noun phrase, and it may hold a verb. A phrase is kept only when at least
#' `min_papers` texts have it, since a keyword that one paper alone carries
#' joins nothing; with one text, every phrase is kept. A phrase written twice
#' in a text is one keyword of it. Among phrases of equal score the first
#' written comes first.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper.
#' @param method `"rake"` (the default), `"tfidf"`, `"textrank"` or
#'   `"ngrams"`.
#' @param n The most keywords per paper, a whole number of at least 1.
#'   Default 5; for `"ngrams"`, every term unless `n` is given.
#' @param ngrams The longest phrase, in words; for `"ngrams"`, the length of
#'   every term. Default 3.
#' @param min_papers A phrase is kept when at least this many texts have it.
#'   Default 2.
#' @param column The text column. Default `"abstract"`; a bibliometrix tag
#'   such as `"AB"` is read too.
#' @param to The new column the keywords are written to. Default `NULL`:
#'   `keywords_<method>`, such as `keywords_rake`.
#' @param stop_words Words that end a phrase, added to the English stop words
#'   the function knows; capitals do not matter. Default `NULL`: none added.
#' @param boilerplate `TRUE` also ends a phrase at four words that head the
#'   parts of an abstract: `paper`, `results`, `methods` and `discussion`.
#'   Default `FALSE`: no word is set aside but the stop words.
#' @param window For `"textrank"`, two words are joined when at most this
#'   many words apart, counting both: a whole number of at least 2. Default 2,
#'   next to each other.
#' @param scores `TRUE` returns the keywords with their scores in place of
#'   the bibliography. Default `FALSE`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return With `scores = FALSE`, a `data.frame`: the bibliography in tidy
#'   columns, one row per paper and in the same order, with the column `to`
#'   added: the keywords of the paper, best first, joined by `"; "`, and `NA`
#'   for a paper without text or without a kept phrase. With `scores = TRUE`,
#'   a `data.frame` with one row per paper and keyword: `id` (the paper),
#'   `rank` (1 for the best of the paper), `keyword` and `score` (the score of
#'   the method). A message counts the papers with text, the keywords and the
#'   distinct keywords.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame with
#'   papers, when `column` is not in it, when no text holds a word, when `to`
#'   is a column the data already has (with `scores = FALSE`), and for an
#'   `n`, `ngrams`, `min_papers`, `window`, `stop_words`, `boilerplate` or
#'   `scores` outside the values above. Warns `scientometrics_no_converge`
#'   when the PageRank of `"textrank"` has not settled after 200 passes.
#'
#' @references
#' Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual Web
#' search engine. *Computer Networks and ISDN Systems, 30*(1-7), 107-117.
#' \doi{10.1016/S0169-7552(98)00110-X}
#'
#' Rose, S., Engel, D., Cramer, N., & Cowley, W. (2010). Automatic keyword
#' extraction from individual documents. In M. W. Berry & J. Kogan (Eds.),
#' *Text mining: Applications and theory* (pp. 1-20). Wiley.
#' \doi{10.1002/9780470689646.ch1}
#'
#' Salton, G., & Buckley, C. (1988). Term-weighting approaches in automatic
#' text retrieval. *Information Processing & Management, 24*(5), 513-523.
#' \doi{10.1016/0306-4573(88)90021-0}
#'
#' Sparck Jones, K. (1972). A statistical interpretation of term specificity
#' and its application in retrieval. *Journal of Documentation, 28*(1),
#' 11-21. \doi{10.1108/eb026526}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   abstract = c("Learning analytics supports feedback in online learning.",
#'                "We study feedback and learning analytics in higher education.",
#'                "Online learning in higher education needs timely feedback.",
#'                NA),
#'   year = 2021:2024
#' ))
#' keyword_extract(papers)
#' # "analytics" is in two of the three texts: log(3 / 2) = 0.41.
#' keyword_extract(papers, method = "tfidf", ngrams = 1, scores = TRUE)
#' keyword_extract(papers, method = "ngrams", ngrams = 2, scores = TRUE)
#' @seealso [keyword_clean()] to clean the column; [keyword_descriptives()] and
#'   [keyword_trends()] to count it.
#' @export
keyword_extract <- function(data, method = c("rake", "tfidf", "textrank", "ngrams"), n = 5, ngrams = 3, min_papers = 2,
                             column = "abstract", to = NULL, stop_words = NULL, boilerplate = FALSE, window = 2,
                             scores = FALSE) {
  method <- .bb_arg(method)
  # Every n-gram is every one: it is cut to the first `n` only when `n` is asked for.
  if (method == "ngrams" && missing(n)) n <- Inf
  papers <- data_tidy(data)
  .bb_one_string(column, "column")
  if (!column %in% names(papers)) column <- .bb_tidy_names(column)
  .bb_needs(papers, column)
  # Every n-gram of a paper is `Inf`: no limit.
  .bb_whole(n, "n", most = Inf)
  .bb_whole(ngrams, "ngrams")
  .bb_whole(min_papers, "min_papers")
  .bb_whole(window, "window", least = 2)
  if (!(isTRUE(scores) || isFALSE(scores))) .bad_input("`scores` must be TRUE or FALSE")
  if (!(is.null(stop_words) || (is.character(stop_words) && !anyNA(stop_words)))) {
    .bad_input("`stop_words` must be NULL or a character vector")
  }
  to <- to %||% paste0("keywords_", method)
  .bb_one_string(to, "to")
  if (!scores && to %in% names(papers)) .bad_input(sprintf("`data` already has a column `%s`; give another name in `to`", to))
  if (!(isTRUE(boilerplate) || isFALSE(boilerplate))) .bad_input("`boilerplate` must be TRUE or FALSE")
  tokens <- .kx_tokens(papers[[column]], unique(c(.kx_stop_words, if (boilerplate) .kx_boilerplate, tolower(stop_words))))
  if (nrow(tokens) == 0L) .bad_input(sprintf("`%s` holds no word", column))
  with_text <- length(unique(tokens$doc))
  ranked <- switch(method, rake = .kx_rake(tokens, ngrams), tfidf = .kx_tfidf(tokens, ngrams, with_text),
                   textrank = .kx_textrank(tokens, ngrams, window), ngrams = .kx_ngrams(tokens, ngrams))
  # One row per text and phrase: a phrase written twice in a text is one keyword of it.
  ranked <- ranked[!duplicated(paste(ranked$doc, ranked$phrase, sep = "\r")), ]
  least <- if (with_text == 1L) 1 else min_papers
  in_papers <- tabulate(match(ranked$phrase, unique(ranked$phrase)))[match(ranked$phrase, unique(ranked$phrase))]
  ranked <- ranked[in_papers >= least, ]
  # Best first; among equals, the first written.
  ranked <- ranked[order(ranked$doc, -round(ranked$score, 10L), seq_len(nrow(ranked)), method = "radix"), ]
  ranked$rank <- stats::ave(ranked$doc, ranked$doc, FUN = seq_along)
  ranked <- ranked[ranked$rank <= n, ]
  message(sprintf("keyword_extract: %s: %s of %s papers have text in `%s`; %s keywords, %s distinct, for %s papers",
                  method, format(with_text, big.mark = ","), format(nrow(papers), big.mark = ","), column,
                  format(nrow(ranked), big.mark = ","), format(length(unique(ranked$phrase)), big.mark = ","),
                  format(length(unique(ranked$doc)), big.mark = ",")))
  if (scores) {
    table <- data.frame(id = papers$id[ranked$doc], rank = as.integer(ranked$rank), keyword = ranked$phrase,
                        score = ranked$score, stringsAsFactors = FALSE)
    rownames(table) <- NULL
    return(table)
  }
  joined <- vapply(split(ranked$phrase, ranked$doc), paste, character(1), collapse = "; ")
  papers[[to]] <- NA_character_
  papers[[to]][as.integer(names(joined))] <- joined
  papers
}
