# Keyword merges in four steps: review_suggest() finds pairs of keywords that
# may name one concept, review_ai() has a language model judge each pair and
# fills `decision`, review_write() writes them to Excel where a person may
# overrule it in `decision_2`, and keywords_clean(replace = ) applies the
# accepted pairs: `decision_2` where given, else `decision`.
# review_read() says what was decided and how often the AI was right.

.suggest_merges <- function(data, columns = "DE", skip = NULL, meaning = TRUE, include = "conservative") {
  kind <- "keywords"
  before <- .kw_state$same
  .kw_state$same <- .kw_include(include)
  on.exit(.kw_state$same <- before, add = TRUE, after = FALSE)
  known <- character()
  .kw_check_columns(data, columns)
  if (!isTRUE(meaning) && !isFALSE(meaning)) .bad_input("`meaning` must be TRUE or FALSE")
  if (meaning && !.kr_has_sbert()) {
    stop(errorCondition(paste0("meaning = TRUE needs the sbert package: ",
                               "remotes::install_github(\"sonsoleslp/sbert\"); or use meaning = FALSE"),
                        class = "scientometrics_missing_package", call = NULL))
  }
  titles <- if ("TI" %in% names(data) && is.character(data$TI)) data$TI else NULL
  skipped <- .kr_decided_pairs(skip)
  pairs <- .kw_bind(lapply(columns, \(f) .kr_column_pairs(data[[f]], f, titles, skipped, meaning, known)))
  pairs$pair <- seq_len(nrow(pairs))
  # Whole columns, so that a result without pairs keeps its zero rows.
  pairs[c("ai_verdict", "ai_name", "ai_reason", "ai_model")] <- rep(list(rep(NA_character_, nrow(pairs))), 4L)
  pairs$ai_confidence <- rep(NA_real_, nrow(pairs))
  pairs$decision <- rep("check", nrow(pairs))
  structure(list(pairs = pairs, columns = columns, kind = kind, known = known), class = "scientometrics_suggestions")
}

#' Tables of suggested keyword merges
#'
#' `as.data.frame()` on a [review_suggest()] or [review_ai()] result gives its
#' pairs as a data frame: the pairs with the AI's answers, or the evidence
#' behind each pair. This is the way to read the full result; printing shows
#' the first pairs only.
#'
#' @param x A [review_suggest()] or [review_ai()] result.
#' @param row.names,optional Not used; present for the generic.
#' @param table `"pairs"` (the default) or `"evidence"`.
#' @param ... Not used.
#' @return A `data.frame` with one row per pair, in the order of the result.
#'   With `table = "pairs"`: `pair` (its number), `keyword` (the suggested
#'   name), `variant`, `decision` (`accept`, `reject` or `check`),
#'   `found_by`, `keyword_papers`, `variant_papers`, `cosine`, `ai_verdict`,
#'   `ai_name`, `ai_confidence` and `ai_reason`. With `table = "evidence"`:
#'   `pair`, `column`, `together`, `shared_keywords`, `similarity`,
#'   `example_keyword`, `example_variant` and `ai_model`. [review_suggest()]
#'   says what each column holds. Raises `scientometrics_bad_input` for
#'   another `table`.
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' as.data.frame(merges)
#' as.data.frame(merges, table = "evidence")
#' @seealso [review_suggest()], [review_ai()]
#' @export
as.data.frame.scientometrics_suggestions <- function(x, row.names = NULL, optional = FALSE,
                                         table = c("pairs", "evidence"), ...) {
  table <- .bb_arg(table)
  columns <- switch(table,
    pairs = c("pair", "keyword", "variant", "decision", "found_by", "keyword_papers", "variant_papers",
              "cosine", "ai_verdict", "ai_name", "ai_confidence", "ai_reason"),
    evidence = c("pair", "column", "together", "shared_keywords", "similarity",
                 "example_keyword", "example_variant", "ai_model"))
  out <- x$pairs[columns]
  rownames(out) <- NULL
  out
}

#' Count suggested keyword merges by how they were found
#'
#' `summary()` on a [review_suggest()] or [review_ai()] result counts the pairs
#' for each way they were found, and how the AI judged them. It says where
#' the pairs come from, and how far [review_ai()] has got.
#'
#' @param object A [review_suggest()] or [review_ai()] result.
#' @param ... Not used.
#' @return A `data.frame` with one row per distinct `found_by` (such as
#'   `"spelling"` or `"spelling + word order"`), in the order of the
#'   alphabet: `found_by`, `pairs`, and of those pairs how many the AI judged
#'   `same`, `different` or `unsure`, how many it `failed` to answer
#'   readably, and how many it has not been asked about (`not_asked`). The
#'   five counts add to `pairs`. No row for a result without pairs.
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' summary(merges)
#' @seealso [review_suggest()], [review_ai()]
#' @export
summary.scientometrics_suggestions <- function(object, ...) {
  pairs <- object$pairs
  verdict <- ifelse(is.na(pairs$ai_verdict), "not_asked", pairs$ai_verdict)
  kinds <- sort(unique(pairs$found_by))
  out <- .kw_bind(lapply(kinds, \(k) {
    v <- verdict[pairs$found_by == k]
    counts <- vapply(c("same", "different", "unsure", "failed", "not_asked"), \(s) sum(v == s), integer(1))
    data.frame(found_by = k, pairs = length(v), t(counts))
  }))
  out %||% data.frame(found_by = character(), pairs = integer(), same = integer(),
                      different = integer(), unsure = integer(), failed = integer(),
                      not_asked = integer())
}

#' Keep the first suggested keyword merges
#'
#' `head()` on a [review_suggest()] or [review_ai()] result keeps its first `n`
#' pairs, in its order: the closest in meaning (`cosine`) first, or, without
#' `cosine`, the pairs touching most papers. Use it to try a model on a few
#' pairs before sending them all to [review_ai()].
#'
#' @param x A [review_suggest()] or [review_ai()] result.
#' @param n The number of pairs to keep, 0 or more. Default 20.
#' @param ... Not used.
#' @return A result of the same class, `saqr_proposals`, with at most `n`
#'   pairs; every other part is unchanged. Raises
#'   `scientometrics_bad_input` for an `n` that is not one number, 0 or more.
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' head(merges, 2)
#' @seealso [review_suggest()], [review_ai()]
#' @importFrom utils head
#' @export
head.scientometrics_suggestions <- function(x, n = 20L, ...) {
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || n < 0) .bad_input("`n` must be one number, 0 or more")
  x$pairs <- utils::head(x$pairs, n)
  x
}

#' Print suggested keyword merges
#'
#' Prints the number of pairs of a [review_suggest()] or [review_ai()] result,
#' how they were found, what the AI answered and decided so far, and the
#' first `n` pairs, clipped to the width of the console.
#'
#' @param x A [review_suggest()] or [review_ai()] result.
#' @param n The number of pairs shown. Default 10.
#' @param ... Not used.
#' @return `x`, invisibly.
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' print(merges, n = 2)
#' @seealso [as.data.frame.saqr_proposals()] for every pair.
#' @export
print.scientometrics_suggestions <- function(x, n = 10, ...) {
  pairs <- x$pairs
  kinds <- vapply(.kr_found_by, \(k) sum(grepl(k, pairs$found_by, fixed = TRUE)), integer(1))
  kinds <- kinds[kinds > 0L]
  cat(sprintf("%d possible merges in %s%s\n", nrow(pairs), paste(x$columns, collapse = ", "),
              if (length(kinds) > 0L) sprintf(" (%s)", paste(sprintf("%s %d", .kr_found_by[names(kinds)], kinds),
                                                            collapse = ", ")) else ""))
  v <- pairs$ai_verdict
  open <- sum(is.na(v) | v %in% "failed")
  if (all(is.na(v))) {
    cat("AI: not asked yet\n")
  } else {
    cat(sprintf("AI: %d same, %d different, %d unsure%s\n", sum(v %in% "same"), sum(v %in% "different"),
                sum(v %in% "unsure"), if (open > 0L) sprintf(", %d not answered", open) else ""))
    d <- pairs$decision
    cat(sprintf("Decision: %d accept, %d reject, %d check\n",
                sum(d == "accept"), sum(d == "reject"), sum(d == "check")))
  }
  if (nrow(pairs) > 0L) {
    shown <- utils::head(pairs, n)
    table <- data.frame(pair = shown$pair, keyword = shown$keyword, variant = shown$variant,
                        found_by = shown$found_by)
    if (!all(is.na(shown$cosine))) table$cosine <- format(shown$cosine, nsmall = 2L)
    if (!all(is.na(v))) table$decision <- shown$decision
    # found_by is clipped first; keyword and variant share what the console
    # width leaves.
    table$found_by <- .kr_clip(table$found_by, 22L)
    other <- setdiff(names(table), c("keyword", "variant"))
    taken <- sum(vapply(other, \(k) max(nchar(c(k, as.character(table[[k]])))) + 1L, integer(1)))
    # One space before each column, plus the leading one.
    width <- max(12L, (getOption("width", 80L) - taken - 3L) %/% 2L - 1L)
    table$keyword <- .kr_clip(table$keyword, width)
    table$variant <- .kr_clip(table$variant, width)
    cat("\n")
    print(table, row.names = FALSE, right = FALSE)
    if (nrow(pairs) > n) cat(sprintf("... %d more: as.data.frame(x)\n", nrow(pairs) - n))
  }
  invisible(x)
}

#' Ask a language model to judge suggested keyword merges
#'
#' `review_ai()` sends the pairs of [review_suggest()], with example titles, to
#' a language model, which says for each pair whether the two keywords are the
#' `same` concept, `different` ones, or that it is `unsure`, with a name for
#' both, how sure it is (0 to 1) and why. It answers, for many pairs at once,
#' the question a person would otherwise answer pair by pair; [review_write()]
#' then lets a person check and overrule it.
#'
#' The model is told to work out the research field from the titles, to call
#' two keywords the same when a researcher counting topics would count them
#' once (spelling, British and American spelling, singular and plural, word
#' order, an acronym and its long form, hyphens or spaces), and different
#' when one is broader, narrower, related, a part or an application of the
#' other. It is asked at temperature 0 (without a temperature, for a model
#' that refuses one), 20 pairs a request, or 5 to a server on this computer
#' (`localhost`), since small local models lose track in long lists. A
#' pair's `decision` is `accept` when the model said `same` and was at least
#' 0.8 sure, `reject` when it said `different` and was at least 0.8 sure, and
#' `check` otherwise. A pair whose answer cannot be read is asked once more in
#' the same run, then marked `failed`; calling `review_ai()` on its result asks
#' again about the pairs not yet answered, so an interrupted or failed run
#' continues where it stopped. In an interactive session it says how many
#' requests and about how many tokens it will send, and asks first.
#'
#' It works with any OpenAI-compatible server (OpenAI, Google Gemini,
#' OpenRouter, Groq, Mistral, a local Ollama or LM Studio) and with
#' Anthropic. Without a `url`, a `model` starting with `claude` goes to
#' Anthropic, one starting with `gemini` to Google's Gemini API, anything else
#' to OpenAI. Gemma 3n runs locally through Ollama:
#' `model = "gemma3n", url = "http://localhost:11434/v1"`.
#'
#' @param x A [review_suggest()] result, or an earlier `review_ai()` result.
#' @param model The model's name, such as `"gpt-5-mini"`,
#'   `"claude-haiku-5-5"`, `"gemini-3-flash"` or `"gemma3n"`. Default
#'   `NULL`: the model `provider` holds; one of the two is needed.
#' @param key The API key, sent to the server of this call; it leaves this
#'   computer over `https://` only. Default `NULL`: the key of the service
#'   the request goes to, found as [key_get()] finds it (the environment
#'   variable, the key stored by [key_set()], or a hidden prompt). A stored
#'   key is sent only to the origin of its provider (scheme, host and port:
#'   the service's own, or the `url` [key_set()] holds for it), so the key of
#'   one service is never sent to another, and a server on this computer is
#'   sent none.
#' @param url The server, for anything but OpenAI, Anthropic and Gemini, such
#'   as `"https://openrouter.ai/api/v1"` or `"http://localhost:11434/v1"`,
#'   without a user name, `?` or `#`. A bare address gets `/v1`. A server
#'   that is not this computer and that no provider was set up for with
#'   [key_set()] needs `key`. Default `NULL`: read from `model`.
#' @param instructions Anything the model should know, in plain words, such
#'   as `"The papers are on chatbots in education. Prefer AI to ARTIFICIAL
#'   INTELLIGENCE."` Default `NULL`: the model works out the field from the
#'   titles.
#' @param again Pairs the model has judged to ask about again, by verdict:
#'   one or more of `"same"`, `"different"` and `"unsure"`, for example
#'   `again = "unsure"` with a stronger `model`. Default `NULL`: only pairs not
#'   yet answered.
#' @param provider A provider set up with [key_set()], such as
#'   `"openrouter"` or a name of your own: its key, its `url`, its `model` and
#'   its further settings are used, unless given here. Its key is sent to
#'   its own server only: a `url` given here that is another server is
#'   refused unless `key` is given too. Default `NULL`: the service is read
#'   from `model` and `url`.
#'
#' @return `x`, a `saqr_proposals` object, with the AI's answers filled in
#'   for the pairs asked: `ai_verdict` (`same`, `different`, `unsure` or
#'   `failed`), `ai_name` (the name for both, for `same` only),
#'   `ai_confidence`, `ai_reason` and `ai_model`, and `decision` as above.
#'   Read them with `as.data.frame(x)`; `keyword_clean(data, replace = x)`
#'   applies the accepted pairs as they are, and [review_write()] lets a
#'   person overrule them.
#'
#'   Raises `scientometrics_bad_input` when `x` is not a [review_suggest()]
#'   result, without a `model` (given or held by `provider`), and for a
#'   `key`, `url`, `instructions` or `again` outside the values above;
#'   `scientometrics_no_key` when no key is found for the service;
#'   `scientometrics_untrusted_endpoint` (also a `scientometrics_no_key`)
#'   when no key was set up for the server, or `provider` is named for a
#'   server that is not its own; `scientometrics_insecure_endpoint` (also a
#'   `scientometrics_bad_input`) when a key would leave this computer
#'   without `https://`;
#'   `scientometrics_missing_package` without httr2 or jsonlite; and
#'   `scientometrics_ai_failed` when the first request fails (a wrong key,
#'   model or server, or a server that redirects elsewhere: a redirect is
#'   not followed). A later failure, or stopping the run, warns
#'   `scientometrics_ai_failed` and keeps the answers so far; so does a run
#'   that leaves pairs `failed`.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' merges
#' # A language model is asked only with a key (key_set()) or a local server.
#' \donttest{
#' if (interactive()) {
#' merges <- review_ai(merges, model = "gpt-5-mini")
#' merges <- review_ai(merges, model = "claude-haiku-5-5",
#'                  instructions = "The papers are on behaviour change.")
#' merges <- review_ai(merges, model = "gemma3n", url = "http://localhost:11434/v1")
#' merges <- review_ai(merges, model = "claude-sonnet-5-5", again = "unsure")
#' as.data.frame(merges)
#' }
#' }
#' @seealso [review_suggest()] for the pairs; [review_write()] to check the
#'   answers; [key_set()] to store a key.
#' @export
review_ai <- function(x, model = NULL, key = NULL, url = NULL, instructions = NULL, again = NULL, provider = NULL) {
  if (!inherits(x, "scientometrics_suggestions")) .bad_input("`x` must come from review_suggest()")
  if (!is.null(instructions) && (!is.character(instructions) || length(instructions) != 1L)) {
    .bad_input("`instructions` must be one piece of text")
  }
  if (!is.null(again) && !(is.character(again) && all(again %in% c("same", "different", "unsure")))) {
    .bad_input("`again` must be \"same\", \"different\" and/or \"unsure\"")
  }
  route <- .ai_route(model, key, url, provider)
  model <- route$model
  url <- route$url
  key <- route$key
  api <- route$api
  extras <- route$extras

  pairs <- x$pairs
  todo <- which(is.na(pairs$ai_verdict) | pairs$ai_verdict %in% c("failed", again))
  if (length(todo) == 0L) {
    message("The AI has judged every pair. Use `again = \"unsure\"` to ask about some again.")
    return(x)
  }
  local <- grepl("^https?://(localhost|127\\.0\\.0\\.1|\\[::1\\])([:/]|$)", url)
  batch_size <- if (local) .kr_batch_size_local else .kr_batch_size
  batches <- split(todo, ceiling(seq_along(todo) / batch_size))
  system_prompt <- .ai_system_prompt(instructions, x$kind %||% "keywords")
  tokens <- ceiling((nchar(system_prompt) * length(batches) +
                       sum(vapply(batches, \(b) nchar(.ai_user_prompt(pairs[b, ])), numeric(1)))) / 4)
  message(sprintf("Asking %s about %d pair(s): %d request(s) to %s, about %s tokens.",
                  model, length(todo), length(batches), .ai_host(url), format(tokens, big.mark = ",")))
  if (interactive() && !isTRUE(utils::askYesNo("Send?"))) {
    message("Nothing was sent.")
    return(x)
  }

  ask <- \(rows) .ai_parse(.ai_ask(system_prompt, .ai_user_prompt(pairs[rows, ]), model, url, key,
                                    api, length(rows), extras), pairs$pair[rows])
  # Answers are kept in an environment as they arrive, so a failed request or
  # an interrupt still returns everything answered before it.
  state <- new.env()
  state$answers <- list()
  state$error <- NULL
  run_batch <- \(i) {
    if (!is.null(state$error)) return(invisible(NULL))
    message(sprintf("  request %d of %d", i, length(batches)))
    rows <- batches[[i]]
    tryCatch({
      answer <- ask(rows)
      unread <- rows[answer$ai_verdict == "failed"]
      if (length(unread) > 0L) answer <- rbind(answer[answer$ai_verdict != "failed", ], ask(unread))
      state$answers[[length(state$answers) + 1L]] <- answer
    }, httr2_error = \(e) state$error <- e)
    invisible(NULL)
  }
  interrupted <- tryCatch({
    lapply(seq_along(batches), run_batch)
    FALSE
  }, interrupt = \(e) TRUE)

  answers <- .kw_bind(state$answers)
  if (is.null(answers) && !is.null(state$error)) {
    stop(errorCondition(sprintf("the AI request to %s failed: %s", .ai_host(url),
                                conditionMessage(state$error)),
                        class = "scientometrics_ai_failed", call = NULL))
  }
  if (!is.null(answers)) {
    at <- match(answers$pair, pairs$pair)
    pairs[at, c("ai_verdict", "ai_name", "ai_confidence", "ai_reason")] <-
      answers[c("ai_verdict", "ai_name", "ai_confidence", "ai_reason")]
    pairs$ai_model[at] <- model
  }
  # An identified institution keeps its OpenAlex name, whatever the model
  # proposes; review_suggest() put that name in `keyword`.
  identified <- pairs$keyword %in% (x$known %||% character()) & pairs$ai_verdict %in% "same"
  pairs$ai_name[identified] <- pairs$keyword[identified]
  pairs$decision <- .kr_ai_decision(pairs$ai_verdict, pairs$ai_confidence)
  x$pairs <- pairs

  open <- sum(is.na(pairs$ai_verdict[todo]))
  if (interrupted || !is.null(state$error)) {
    why <- if (interrupted) "stopped" else sprintf("a request failed (%s)", conditionMessage(state$error))
    warning(warningCondition(
      sprintf("%s; %d pair(s) not judged yet. Run review_ai() on this result to continue.", why, open),
      class = "scientometrics_ai_failed", call = NULL))
  }
  failed <- sum(pairs$ai_verdict[todo] %in% "failed")
  if (failed > 0L) {
    warning(warningCondition(
      sprintf("the AI's answer for %d pair(s) could not be read; run review_ai() again to retry them", failed),
      class = "scientometrics_ai_failed", call = NULL))
  }
  x
}

#' Write suggested keyword merges to a sheet for a person to check
#'
#' `review_write()` writes the pairs of an [review_ai()] or [review_suggest()]
#' result to a file a person can check in a spreadsheet and pass back later.
#' `decision` is the AI's (see [review_ai()]); `decision_2` is the person's and
#' starts empty. Where `decision_2` is filled (`accept`, `reject` or
#' `check`) it overrules `decision`; where it is left empty, the AI's
#' `decision` stands. `name` is the name both keywords will get, and may be
#' corrected. The checked file is applied with `keyword_clean(replace = )`
#' and read with [review_read()]. (Author merges are decided in the sheet
#' of [author_clean()].)
#'
#' The pairs to `check` come first, then `reject`, then `accept`; within
#' each, in the order of the result. One in ten of the pairs the AI accepted
#' or rejected (at least one when there are any), drawn at random with a fixed
#' seed, is shown blind: its `decision` is `check` and the AI's answer is
#' hidden. The person's `decision_2` on those pairs tells [review_read()]
#' how often the AI is right. The random state of the session is left as it
#' was.
#'
#' @param x An [review_ai()] result, or a [review_suggest()] result (every pair
#'   is then `check`).
#' @param file The file to write, which must not exist, since it may hold
#'   decisions: an `.xlsx` file, with two sheets, `review` and `ai` (needs
#'   writexl), or a `.csv` file, with the AI's answers, the hidden ones
#'   included, in a second file beside it, `<name>_ai.csv`, to be kept for
#'   [review_read()]. A `.csv` is written in UTF-8 with a byte-order mark,
#'   and is read back also when saved with `;` between the columns, as Excel
#'   does in many countries.
#'
#' @return `file`, invisibly. The sheet `review` (or the `.csv` file) has one
#'   row per pair: `decision`, `decision_2`, `name`, `keyword`, `variant`,
#'   `keyword_papers`, `variant_papers`, `cosine`, `ai_verdict`,
#'   `ai_confidence`, `ai_reason` (all three empty on a blind pair), `audit`
#'   (`TRUE` on a blind pair), `note` (empty, for the person), `found_by`,
#'   `together`, `shared_keywords`, `example_keyword`, `example_variant`,
#'   `column` and `pair`. The sheet `ai` (or `<name>_ai.csv`) has one row per
#'   pair with the AI's own answers: `pair`, `ai_decision`, `ai_verdict`,
#'   `ai_name`, `ai_confidence`, `ai_reason`, `ai_model` and `prompt` (the
#'   version of the instructions). A message counts the pairs to check, the
#'   blind ones and those the AI accepted and rejected.
#'
#'   Raises `scientometrics_bad_input` when `x` is not a [review_suggest()]
#'   or [review_ai()] result, when `file` does not end in `.xlsx` or `.csv`,
#'   and when it, or its `_ai.csv`, exists; `scientometrics_missing_package`
#'   for an `.xlsx` file without writexl.
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' sheet <- tempfile(fileext = ".csv")
#' review_write(merges, sheet)
#' utils::read.csv(sheet)
#' @seealso [review_ai()] for the AI's decisions; [review_read()] to read the
#'   checked sheet; [keyword_clean()] to apply it.
#' @export
review_write <- function(x, file) UseMethod("review_write")

#' @export
review_write.default <- function(x, file) {
  .bad_input("`x` must come from review_suggest() or review_ai()")
}

#' @export
review_write.scientometrics_suggestions <- function(x, file) {
  csv <- .kr_sheet_file(file, ai_file = TRUE)

  pairs <- x$pairs
  ai_decision <- pairs$decision
  prefilled <- which(ai_decision != "check")
  n_audit <- if (length(prefilled) > 0L) max(1L, round(.kr_audit_share * length(prefilled))) else 0L
  audited <- .kr_with_seed(1L, prefilled[sample.int(length(prefilled), n_audit)])
  is_audit <- seq_len(nrow(pairs)) %in% audited

  decision <- ifelse(is_audit, "check", ai_decision)
  ai_name <- ifelse(pairs$ai_verdict %in% "same", pairs$ai_name, NA_character_)
  hide <- \(v) ifelse(is_audit, NA, v)
  empty <- rep(NA_character_, nrow(pairs))
  review <- data.frame(
    decision = decision, decision_2 = empty,
    name = ifelse(!is_audit & !is.na(ai_name), ai_name, pairs$keyword),
    keyword = pairs$keyword, variant = pairs$variant,
    keyword_papers = pairs$keyword_papers, variant_papers = pairs$variant_papers,
    cosine = pairs$cosine, ai_verdict = hide(pairs$ai_verdict), ai_confidence = hide(pairs$ai_confidence),
    ai_reason = hide(pairs$ai_reason), audit = is_audit, note = empty,
    found_by = pairs$found_by, together = pairs$together,
    shared_keywords = pairs$shared_keywords, example_keyword = pairs$example_keyword,
    example_variant = pairs$example_variant, column = pairs$column, pair = pairs$pair,
    stringsAsFactors = FALSE
  )
  review <- review[order(match(review$decision, c("check", "reject", "accept")), review$pair), ]
  ai <- data.frame(pair = pairs$pair, ai_decision = ai_decision, ai_verdict = pairs$ai_verdict,
                   ai_name = pairs$ai_name, ai_confidence = pairs$ai_confidence,
                   ai_reason = pairs$ai_reason, ai_model = pairs$ai_model,
                   prompt = rep(.ai_prompt_version, nrow(pairs)), stringsAsFactors = FALSE)
  if (csv) {
    .kr_write_csv(review, file)
    .kr_write_csv(ai, .kr_ai_file(file))
  } else {
    writexl::write_xlsx(list(review = review, ai = ai), file)
  }
  message(sprintf("%s: %d pair(s) to check (%d of them blind), %d accepted and %d rejected by the AI. Write yours in decision_2.",
                  basename(file), sum(decision == "check"), n_audit,
                  sum(decision == "accept"), sum(decision == "reject")))
  invisible(file)
}

#' Read a checked keyword review sheet
#'
#' `review_read()` reads a sheet from [review_write()] after a person has
#' checked it. It says how many pairs were accepted, rejected or are still to
#' check, how often the person overruled the AI, and how often the AI agreed
#' with the person on the pairs the person decided blind. Each pair's `final`
#' decision is the person's `decision_2` where one is given, else the AI's
#' `decision`; capitals and spaces around a decision do not matter.
#'
#' The AI agreed with the person on a pair when it said `same` and the person
#' accepted it, or `different` and the person rejected it; pairs the AI was
#' `unsure` about, and pairs the person did not decide, are left out. The
#' agreement is the share of pairs on which it agreed, \eqn{k / n}, with the
#' 95% score interval of Wilson (1927),
#' \deqn{\frac{\hat p + \frac{z^2}{2n} \pm z \sqrt{\frac{\hat p (1 - \hat p)}{n} +
#'   \frac{z^2}{4n^2}}}{1 + \frac{z^2}{n}},}{(p + z^2 / (2n) +- z sqrt(p (1 - p) / n +
#'   z^2 / (4 n^2))) / (1 + z^2 / n),}
#' where \eqn{\hat p = k / n} and \eqn{z = 1.96}. Only the blind pairs give an
#' unbiased measure of the AI: on the others the person saw its answer.
#'
#' @param file The checked sheet: the `.xlsx` or `.csv` file [review_write()]
#'   wrote. For a `.csv` file, the `_ai.csv` file beside it supplies the AI's
#'   answers, when it is there.
#'
#' @return A `saqr_review` object. Print it for the report. `summary()` gives
#'   the counts as a data frame ([summary.saqr_review()]); `as.data.frame()`
#'   gives the decisions, one row per pair, or, with `table = "replace"`, the
#'   table of replacements that [keyword_clean()] applies
#'   ([as.data.frame.saqr_review()]).
#'
#'   Raises `scientometrics_bad_input` when `file` is not one path to a file
#'   that exists, for an `.xlsx` file without a `review` sheet, for a sheet
#'   without the columns `pair`, `decision`, `name`, `keyword` and
#'   `variant`, for a `decision` or `decision_2` other than `accept`,
#'   `reject` or `check`, and for an accepted pair without a `name`;
#'   `scientometrics_missing_package` for an `.xlsx` file without readxl.
#'
#' @references
#' Wilson, E. B. (1927). Probable inference, the law of succession, and
#' statistical inference. *Journal of the American Statistical Association,
#' 22*(158), 209-212. \doi{10.1080/01621459.1927.10502953}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' sheet <- tempfile(fileext = ".csv")
#' review_write(merges, sheet)
#' # The person's decisions in decision_2, written back to the sheet.
#' pairs <- utils::read.csv(sheet)
#' answered <- transform(pairs, decision_2 = c("accept", "reject", "accept"))
#' utils::write.csv(answered, sheet, row.names = FALSE, na = "")
#' report <- review_read(sheet)
#' report
#' summary(report)
#' as.data.frame(report, table = "replace")
#' keyword_clean(papers, replace = report)
#' @seealso [review_write()] for the sheet; [keyword_clean()] to apply it.
#' @export
review_read <- function(file) {
  if (!is.character(file) || length(file) != 1L || !file.exists(file)) {
    .bad_input("`file` must be an existing review sheet (.xlsx)")
  }
  if (grepl("\\.csv$", file, ignore.case = TRUE)) {
    review <- .kr_read_csv(file)
    ai <- if (file.exists(.kr_ai_file(file))) .kr_read_csv(.kr_ai_file(file))
  } else {
    .kr_need("readxl")
    sheets <- readxl::excel_sheets(file)
    if (!"review" %in% sheets) .bad_input(sprintf("%s has no sheet called \"review\"", basename(file)))
    review <- as.data.frame(readxl::read_excel(file, sheet = "review"))
    ai <- if ("ai" %in% sheets) as.data.frame(readxl::read_excel(file, sheet = "ai"))
  }
  review <- .kr_check_review(review, basename(file))
  if (!is.null(ai)) {
    review <- merge(review[setdiff(names(review), setdiff(names(ai), "pair"))], ai, by = "pair", all.x = TRUE)
  }
  review <- review[order(review$pair), ]
  rownames(review) <- NULL
  structure(list(review = review, file = file), class = "scientometrics_review")
}

#' Tables of a keyword review report
#'
#' `as.data.frame()` on a [review_read()] result gives the decisions on the
#' pairs of the checked sheet, or the table of replacements they make.
#'
#' @param x A [review_read()] result.
#' @param row.names,optional Not used; present for the generic.
#' @param table `"decisions"` (the default) or `"replace"`.
#' @param ... Not used.
#' @return A `data.frame`. With `table = "decisions"`, one row per pair, in the
#'   order of `pair`: `pair`, `keyword`, `variant`, `decision` (the AI's),
#'   `decision_2` (the person's, `NA` where none), `final` (`decision_2`
#'   where given, else `decision`), `name`, `ai_verdict` (`NA` when the AI's
#'   answers are not at hand) and `blind` (`TRUE` for a blind pair). With
#'   `table = "replace"`, one row per keyword of an accepted pair that is not
#'   already its `name`: `OLD` (the keyword) and `NEW` (the name), the table
#'   [keyword_clean()] applies through `replace`. Raises
#'   `scientometrics_bad_input` for another `table`.
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' sheet <- tempfile(fileext = ".csv")
#' review_write(merges, sheet)
#' pairs <- utils::read.csv(sheet)
#' answered <- transform(pairs, decision_2 = c("accept", "reject", "accept"))
#' utils::write.csv(answered, sheet, row.names = FALSE, na = "")
#' report <- review_read(sheet)
#' as.data.frame(report)
#' as.data.frame(report, table = "replace")
#' @seealso [review_read()]
#' @export
as.data.frame.scientometrics_review <- function(x, row.names = NULL, optional = FALSE,
                                      table = c("decisions", "replace"), ...) {
  table <- .bb_arg(table)
  review <- x$review
  if (identical(table, "replace")) return(.kr_replace_table(review))
  data.frame(pair = review$pair, keyword = review$keyword, variant = review$variant,
             decision = review$decision, decision_2 = review$decision_2, final = review$final,
             name = review$name,
             ai_verdict = review$ai_verdict %||% rep(NA_character_, nrow(review)),
             blind = review$audit, stringsAsFactors = FALSE)
}

#' Count the decisions of a keyword review
#'
#' `summary()` on a [review_read()] result counts the final decisions, and
#' how often the AI agreed with the person, on the blind pairs and on all
#' pairs. [review_read()] gives the formula of the agreement and its
#' interval.
#'
#' @param object A [review_read()] result.
#' @param ... Not used.
#' @return A `data.frame` with two rows, `pairs` = `"blind"` (the pairs shown
#'   without the AI's answer: the unbiased measure of the AI) and `"all"`, and
#'   the columns `total` (the pairs), `accept`, `reject` and `check` (the
#'   final decisions), `ai_agreed` and `ai_disagreed` (over the pairs the
#'   person decided and the AI judged `same` or `different`), `agreement`
#'   (`ai_agreed` over the two, rounded to three decimals) and `ci_low` and
#'   `ci_high` (its 95% Wilson interval). `agreement` and its interval are
#'   `NA` when no pair counts.
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' sheet <- tempfile(fileext = ".csv")
#' review_write(merges, sheet)
#' pairs <- utils::read.csv(sheet)
#' answered <- transform(pairs, decision_2 = c("accept", "reject", "check"))
#' utils::write.csv(answered, sheet, row.names = FALSE, na = "")
#' report <- review_read(sheet)
#' summary(report)
#' @seealso [review_read()]
#' @export
summary.scientometrics_review <- function(object, ...) {
  review <- object$review
  ai <- review$ai_verdict %||% rep(NA_character_, nrow(review))
  one_row <- \(label, rows) {
    agree <- .kr_agree(review$decision_2[rows], ai[rows])
    k <- sum(agree %in% TRUE)
    n <- sum(!is.na(agree))
    ci <- .kr_wilson(k, n)
    data.frame(pairs = label, total = sum(rows),
               accept = sum(review$final[rows] == "accept"),
               reject = sum(review$final[rows] == "reject"),
               check = sum(review$final[rows] == "check"),
               ai_agreed = k, ai_disagreed = n - k,
               agreement = if (n > 0L) round(k / n, 3) else NA_real_,
               ci_low = round(ci[1L], 3), ci_high = round(ci[2L], 3))
  }
  .kw_bind(list(one_row("blind", review$audit %in% TRUE), one_row("all", rep(TRUE, nrow(review)))))
}

#' Print a keyword review report
#'
#' Prints the name of the checked sheet, the pairs accepted, rejected and
#' still to check, the pairs the person decided and on how many of them the
#' person overruled the AI, and, for the blind pairs, how often the AI agreed
#' with the person, with the 95% Wilson interval.
#'
#' @param x A [review_read()] result.
#' @param ... Not used.
#' @return `x`, invisibly.
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' sheet <- tempfile(fileext = ".csv")
#' review_write(merges, sheet)
#' report <- review_read(sheet)
#' print(report)
#' @seealso [summary.saqr_review()] for the counts as a table.
#' @export
print.scientometrics_review <- function(x, ...) {
  s <- summary(x)
  all_pairs <- s[s$pairs == "all", ]
  blind <- s[s$pairs == "blind", ]
  cat(sprintf("%s: %d pairs, %d accepted, %d rejected, %d still to check\n", basename(x$file),
              all_pairs$total, all_pairs$accept, all_pairs$reject, all_pairs$check))
  review <- x$review
  yours <- !is.na(review$decision_2)
  overruled <- yours & review$decision %in% c("accept", "reject") & review$decision_2 != review$decision
  cat(sprintf("You decided %d pair(s) in decision_2, overruling the AI on %d\n", sum(yours), sum(overruled)))
  decided <- blind$ai_agreed + blind$ai_disagreed
  if (decided > 0L) {
    cat(sprintf("The AI agreed with you on %d of the %d pairs you decided blind (%.0f%%, 95%% CI %.0f-%.0f%%)\n",
                blind$ai_agreed, decided, 100 * blind$agreement, 100 * blind$ci_low, 100 * blind$ci_high))
  } else if (blind$total > 0L) {
    cat(sprintf("%d blind pair(s) not decided yet\n", blind$total))
  }
  invisible(x)
}

# ---- helpers ----------------------------------------------------------------

.ai_prompt_version <- "merge-3"
.kr_batch_size <- 20L
.kr_batch_size_local <- 5L
.ai_gemini_url <- "https://generativelanguage.googleapis.com/v1beta/openai"
.kr_sure <- 0.8
.kr_audit_share <- 0.1
.kr_max_typos <- 2L
.kr_found_by <- c(typo = "spelling", order = "word order", stem = "word ending", acronym = "acronym",
                  meaning = "meaning")
.kr_meaning_cut <- 0.9
.kr_meaning_block <- 1000L

.kr_need <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop(errorCondition(sprintf("this needs the %s package: install.packages(\"%s\")", pkg, pkg),
                        class = "scientometrics_missing_package", call = NULL))
  }
}

.kr_clip <- function(x, width = 40L) ifelse(nchar(x) > width, paste0(substr(x, 1L, width - 3L), "..."), x)

# Runs `expr` with a fixed seed and puts the caller's random state back.
.kr_with_seed <- function(seed, expr) {
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  old_seed <- if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE)
  on.exit(if (had_seed) assign(".Random.seed", old_seed, envir = globalenv())
          # A seed set.seed() refuses leaves no state to take away.
          else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv()),
          add = TRUE)
  set.seed(seed)
  expr
}

.kr_pair_key <- function(a, b) paste(pmin(a, b), pmax(a, b), sep = "\r")

# Upper-case words with apostrophes removed and each word made singular.
.kr_words <- function(terms) {
  lapply(strsplit(gsub("['`\u2019]", "", toupper(terms)), "[^[:alnum:]]+"), \(w) .kw_singular(w[nzchar(w)]))
}

.kr_suffix <- "(ATIONAL|IZATION|ISATION|ATION|ITION|NESS|MENT|ABLE|IBLE|ICAL|IVE|ITY|ION|ING|IAL|AL|ED|IC|ER|LY)$"

# Strips one common ending when at least four letters remain.
.kr_stem <- function(w) {
  stem <- sub(.kr_suffix, "", w)
  ifelse(nchar(stem) >= 4L, stem, w)
}

.kr_no_pairs <- function() data.frame(a = integer(), b = integer(), method = character())

# Pairs every member of each group with the group's member in most papers.
.kr_star_pairs <- function(groups, papers, terms, method) {
  groups <- groups[lengths(groups) > 1L]
  if (length(groups) == 0L) return(.kr_no_pairs())
  .kw_bind(lapply(groups, \(g) {
    g <- g[order(-papers[g], nchar(terms[g]), terms[g])]
    data.frame(a = g[1L], b = g[-1L], method = method)
  }))
}

.kr_typo_pairs <- function(terms) {
  key <- .kw_key(terms)
  len <- nchar(key)
  digits <- gsub("[^0-9]", "", key)
  eligible <- which(len >= 5L & !startsWith(key, "\r"))
  # Comparing every pair is quadratic; two blockings (same first letter, same
  # last letter) find any pair whose typos are not at both ends.
  in_block <- \(idx) {
    if (length(idx) < 2L) return(NULL)
    d <- utils::adist(key[idx])
    hit <- which(upper.tri(d) & d >= 1 & d <= .kr_max_typos, arr.ind = TRUE)
    data.frame(a = idx[hit[, 1L]], b = idx[hit[, 2L]], d = d[hit])
  }
  blocks <- c(split(eligible, substr(key[eligible], 1L, 1L)),
              split(eligible, substring(key[eligible], len[eligible])))
  found <- .kw_bind(lapply(blocks, in_block))
  if (is.null(found)) return(.kr_no_pairs())
  found <- unique(found)
  # One edit needs 5 letters, two need 10; numbers must match.
  keep <- pmin(len[found$a], len[found$b]) >= 5L * found$d & digits[found$a] == digits[found$b]
  data.frame(a = found$a[keep], b = found$b[keep], method = rep("typo", sum(keep)))
}

.kr_order_pairs <- function(terms, papers) {
  bag <- vapply(.kr_words(terms), \(w) paste(sort(setdiff(w, .kw_stopwords)), collapse = " "), character(1))
  keep <- nzchar(bag)
  .kr_star_pairs(split(seq_along(terms)[keep], bag[keep]), papers, terms, "order")
}

.kr_stem_pairs <- function(terms, papers) {
  stemmed <- vapply(.kr_words(terms), \(w) paste(.kr_stem(w), collapse = " "), character(1))
  keep <- nzchar(stemmed)
  .kr_star_pairs(split(seq_along(terms)[keep], stemmed[keep]), papers, terms, "stem")
}

# The AI's answers of a .csv review sheet live beside it: review.csv ->
# review_ai.csv.
.kr_ai_file <- function(file) sub("(\\.csv)$", "_ai\\1", file, ignore.case = TRUE)

# Checks a review sheet path: .xlsx or .csv, and never one that exists (it may
# hold decisions). TRUE for .csv. `ai_file`: a .csv sheet has an `_ai.csv` too.
.kr_sheet_file <- function(file, ai_file = FALSE) {
  if (missing(file) || !is.character(file) || length(file) != 1L || !grepl("\\.(xlsx|csv)$", file, ignore.case = TRUE)) {
    .bad_input("`file` must be a path ending in .xlsx or .csv")
  }
  csv <- grepl("\\.csv$", file, ignore.case = TRUE)
  taken <- Filter(file.exists, c(file, if (csv && ai_file) .kr_ai_file(file)))
  if (length(taken) > 0L) {
    .bad_input(sprintf("%s already %s and may hold your decisions; delete or choose another name",
                       paste(taken, collapse = " and "), if (length(taken) > 1L) "exist" else "exists"))
  }
  if (!csv) .kr_need("writexl")
  csv
}

# UTF-8 with a byte-order mark, so that Excel shows accents correctly. The text is laid out here, as write.csv()
# lays it out, and written as bytes: a connection would turn it into the letters of the locale first.
.kr_write_csv <- function(table, file) {
  quoted <- \(text) paste0("\"", gsub("\"", "\"\"", enc2utf8(.bb_marked(text)), fixed = TRUE), "\"")
  cells <- lapply(table, \(column) {
    text <- as.character(column)
    ifelse(is.na(text), "", if (is.character(column) || is.factor(column)) quoted(text) else text)
  })
  rows <- if (nrow(table) > 0L) do.call(paste, c(unname(cells), sep = ","))
  con <- file(file, open = "w")
  on.exit(close(con), add = TRUE)
  writeLines(c(paste0("\ufeff", paste(quoted(names(table)), collapse = ",")), rows), con, useBytes = TRUE)
}

# Reads a sheet saved with `,` or, as Excel does in many locales, `;`. The
# header decides: keyword columns never hold `;` inside a single keyword.
.kr_read_csv <- function(file) {
  header <- .rd_lines(file, n = 1L)
  sep <- if (lengths(regmatches(header, gregexpr(";", header))) >
             lengths(regmatches(header, gregexpr(",", header)))) ";" else ","
  table <- .rd_base_csv(file, sep = sep, na.strings = "")
  # Excel on Windows may save a sheet in Latin-1.
  text <- vapply(table, is.character, logical(1))
  table[text] <- lapply(table[text], .ds_valid)
  table
}

# The AI's decision: accept or reject when it was sure, else check.
.kr_ai_decision <- function(verdict, confidence) {
  sure <- !is.na(confidence) & confidence >= .kr_sure
  ifelse(verdict %in% "same" & sure, "accept", ifelse(verdict %in% "different" & sure, "reject", "check"))
}

.kr_has_sbert <- function() requireNamespace("sbert", quietly = TRUE)

# Sentence-BERT embeddings, one unit-length row per term, so that a dot
# product is a cosine.
.kr_embed <- function(terms) sbert::encode(tolower(terms), normalize = TRUE)

.kr_cosine <- function(embedding, a, b) {
  round(rowSums(embedding[a, , drop = FALSE] * embedding[b, , drop = FALSE]), 2)
}

.kr_meaning_pairs <- function(terms, embedding) {
  # The full term-by-term matrix of a large corpus does not fit in memory, so
  # cosines are computed for a block of rows at a time.
  blocks <- split(seq_along(terms), ceiling(seq_along(terms) / .kr_meaning_block))
  found <- .kw_bind(lapply(blocks, \(rows) {
    cosine <- tcrossprod(embedding[rows, , drop = FALSE], embedding)
    hit <- which(cosine >= .kr_meaning_cut, arr.ind = TRUE)
    hit <- hit[rows[hit[, 1L]] < hit[, 2L], , drop = FALSE]
    data.frame(a = rows[hit[, 1L]], b = hit[, 2L])
  }))
  if (is.null(found) || nrow(found) == 0L) return(.kr_no_pairs())
  # A term whose words contain the other's (CHATBOT / SMART CHATBOT) is
  # narrower, not the same concept.
  words <- lapply(.kr_words(terms), \(w) unique(.kr_stem(setdiff(w, .kw_stopwords))))
  narrower <- mapply(\(i, j) {
    x <- words[[i]]
    y <- words[[j]]
    !setequal(x, y) && (all(x %in% y) || all(y %in% x))
  }, found$a, found$b)
  data.frame(a = found$a[!narrower], b = found$b[!narrower], method = rep("meaning", sum(!narrower)))
}

.kr_acronym_pairs <- function(terms, papers) {
  acronyms <- which(grepl("^[A-Z0-9]{2,6}$", terms) & grepl("[A-Z]", terms))
  phrases <- which(grepl("[ /-]", terms))
  if (length(acronyms) == 0L || length(phrases) == 0L) return(.kr_no_pairs())
  spelled <- lapply(terms[phrases], .kw_spellings)
  spellings <- data.frame(spelling = unlist(spelled), phrase = rep(phrases, lengths(spelled)))
  phrase_words <- strsplit(terms, "[^[:alnum:]]+")
  .kw_bind(lapply(acronyms, \(i) {
    long <- unique(spellings$phrase[spellings$spelling %in% .kw_acronym_letters(terms[i])])
    # A phrase that contains the acronym as a word (AI INTERVIEWER) is not
    # its long form.
    long <- long[!vapply(long, \(j) terms[i] %in% phrase_words[[j]], logical(1))]
    long <- long[vapply(long, \(j) .kw_is_acronym(terms[i], terms[j]), logical(1))]
    long <- utils::head(long[order(-papers[long], terms[long])], 5L)
    data.frame(a = long, b = rep(i, length(long)), method = rep("acronym", length(long)))
  })) %||% .kr_no_pairs()
}

# Pairs accepted or rejected in earlier review sheets, as unordered keys.
.kr_decided_pairs <- function(skip) {
  if (is.null(skip)) return(character())
  if (!is.character(skip)) .bad_input("`skip` must be paths to earlier review sheets")
  unlist(lapply(skip, \(f) {
    review <- review_read(f)$review
    decided <- review[review$final != "check", ]
    .kr_pair_key(decided$keyword, decided$variant)
  }))
}

.kr_example <- function(rows, titles) {
  if (is.null(titles)) return(NA_character_)
  shown <- titles[utils::head(rows, 2L)]
  shown <- shown[!is.na(shown) & nzchar(shown)]
  if (length(shown) == 0L) return(NA_character_)
  paste(.kr_clip(shown, 100L), collapse = " | ")
}

.kr_column_pairs <- function(values, column, titles, skipped, meaning, known = character()) {
  lists <- lapply(.kw_split(values), unique)
  keyword <- unlist(lists)
  paper <- rep(seq_along(lists), lengths(lists))
  terms <- unique(keyword)
  papers_of <- split(paper, factor(keyword, levels = terms))
  papers <- lengths(papers_of)

  embedding <- if (meaning && length(terms) >= 2L) .kr_embed(terms)
  found <- if (length(terms) < 2L) .kr_no_pairs() else
    rbind(.kr_typo_pairs(terms), .kr_order_pairs(terms, papers),
          .kr_stem_pairs(terms, papers), .kr_acronym_pairs(terms, papers),
          if (meaning) .kr_meaning_pairs(terms, embedding))
  found <- found[found$a != found$b, ]

  key <- .kr_pair_key(terms[found$a], terms[found$b])
  label <- tapply(found$method, key, \(m) paste(.kr_found_by[names(.kr_found_by) %in% m], collapse = " + "))
  first <- !duplicated(key)
  found <- found[first, ]
  found$method <- unname(label[key[first]])
  found <- found[!.kr_pair_key(terms[found$a], terms[found$b]) %in% skipped, ]
  # Two names an identifier already tells apart (OpenAlex institutions) are
  # never one.
  found <- found[!(terms[found$a] %in% known & terms[found$b] %in% known), ]

  # `keyword` is the suggested name: an identified name (OpenAlex), else the
  # long form of an acronym, else the form in more papers, then the shorter,
  # then the alphabetically first.
  a_known <- terms[found$a] %in% known
  b_known <- terms[found$b] %in% known
  swap <- (b_known & !a_known) | (a_known == b_known & !grepl("acronym", found$method, fixed = TRUE) &
    (papers[found$b] > papers[found$a] |
       (papers[found$b] == papers[found$a] &
          (nchar(terms[found$b]) < nchar(terms[found$a]) |
             (nchar(terms[found$b]) == nchar(terms[found$a]) & terms[found$b] < terms[found$a])))))
  a <- ifelse(swap, found$b, found$a)
  b <- ifelse(swap, found$a, found$b)

  if (length(a) == 0L) {
    return(data.frame(column = character(), keyword = character(), variant = character(),
                      found_by = character(), keyword_papers = integer(), variant_papers = integer(),
                      cosine = numeric(), together = integer(), shared_keywords = numeric(), similarity = numeric(),
                      example_keyword = character(), example_variant = character()))
  }
  neighbours <- vector("list", length(terms))
  used <- unique(c(a, b))
  neighbours[used] <- lapply(used, \(i) unique(unlist(lists[papers_of[[i]]])))
  shared <- mapply(\(i, j) {
    na <- setdiff(neighbours[[i]], terms[c(i, j)])
    nb <- setdiff(neighbours[[j]], terms[c(i, j)])
    both <- union(na, nb)
    if (length(both) == 0L) NA_real_ else round(length(intersect(na, nb)) / length(both), 2)
  }, a, b)

  out <- data.frame(
    column = column, keyword = terms[a], variant = terms[b], found_by = found$method,
    keyword_papers = papers[a], variant_papers = papers[b],
    cosine = if (meaning) .kr_cosine(embedding, a, b) else NA_real_,
    together = mapply(\(i, j) length(intersect(papers_of[[i]], papers_of[[j]])), a, b),
    shared_keywords = unname(shared),
    similarity = round(1 - mapply(\(s, t) utils::adist(s, t)[1L, 1L], terms[a], terms[b]) /
                         pmax(nchar(terms[a]), nchar(terms[b])), 2),
    example_keyword = vapply(a, \(i) .kr_example(papers_of[[i]], titles), character(1)),
    example_variant = vapply(b, \(i) .kr_example(papers_of[[i]], titles), character(1)),
    stringsAsFactors = FALSE
  )
  out <- out[order(-out$cosine, -(out$keyword_papers + out$variant_papers), out$keyword, out$variant), ]
  rownames(out) <- NULL
  out
}

# Where a request goes and with what: the model, the address, the key, the kind
# of API and the further settings, from the arguments and from the provider
# key_set() holds. One reading for every function that asks a model.
.ai_route <- function(model = NULL, key = NULL, url = NULL, provider = NULL) {
  # A provider set up with key_set() brings its server, its model and its further settings.
  settings <- if (!is.null(provider)) .key_settings(.key_provider(provider)) else list()
  model <- model %||% settings$model
  url <- url %||% settings$url
  if (is.null(model) || !is.character(model) || length(model) != 1L || !nzchar(model)) {
    .bad_input("give the model's name, e.g. model = \"gpt-5-mini\", or a `provider` whose model key_set() holds")
  }
  if (!is.null(key) && (!is.character(key) || length(key) != 1L)) .bad_input("`key` must be one string")
  # The address is read strictly, once: the host read here is the host the request goes to.
  host <- if (!is.null(url)) .key_endpoint(url)$host
  .kr_need("httr2")
  .kr_need("jsonlite")
  service <- if (is.null(host)) {
    if (grepl("^claude", model)) "anthropic" else if (grepl("^gemini", model)) "gemini" else "openai"
  } else if (grepl("(^|\\.)anthropic\\.com$", host)) "anthropic"
    else if (identical(host, "generativelanguage.googleapis.com")) "gemini"
    else "openai"
  # Gemini is reached through Google's OpenAI-compatible endpoint.
  api <- if (identical(service, "anthropic")) "anthropic" else "openai"
  if (identical(service, "gemini")) url <- url %||% .ai_gemini_url
  url <- .ai_endpoint(url, api)
  # Which key this address is sent is decided in one place, .key_route(): a
  # stored key goes only to the origin of its provider, over https://, and a
  # server on this computer is sent none.
  sent <- .key_route(url, provider, key)
  list(model = model, url = url, key = sent$key, api = api, local = sent$local,
       extras = settings[setdiff(names(settings), c("url", "model"))])
}

.ai_endpoint <- function(url, api) {
  default <- if (identical(api, "anthropic")) "https://api.anthropic.com/v1/messages"
    else "https://api.openai.com/v1/chat/completions"
  url <- sub("/+$", "", url %||% default)
  # A bare server address, as pass() takes it, gets the usual /v1 prefix.
  if (grepl("^https?://[^/]+$", url)) url <- paste0(url, "/v1")
  path <- if (identical(api, "anthropic")) "/messages" else "/chat/completions"
  if (!endsWith(url, path)) url <- paste0(url, path)
  url
}

.ai_host <- function(url) sub("^(https?://[^/]+).*$", "\\1", url)

.ai_system_prompt <- function(instructions, kind = "keywords") {
  rules <- switch(kind,
    keywords = paste0(
      "You check proposed merges of author keywords from a set of research papers. ",
      "Work out the research field from the example titles. ",
      "Two keywords are SAME when they name one concept that a researcher counting topics would count once: ",
      "spelling or typing variants, British and American spelling, singular and plural, word order, ",
      "an abbreviation and its full form, hyphens or spaces. ",
      "They are DIFFERENT when one is broader, narrower, related, a part or an application of the other, ",
      "or another concept that only looks alike. ",
      "Say UNSURE when the evidence does not settle it. ",
      "For SAME pairs give the best name for both: the standard, correctly spelled form used in the field. "),
    institutions = paste0(
      "You check proposed merges of institution names (universities, companies, research centres) ",
      "taken from the author affiliations of a set of research papers. ",
      "Two names are SAME when they name one organisation: spelling or typing variants, letters lost ",
      "from accents (UNIVERSITT for UNIVERSITAT), translations (UNIVERSIDAD DE GRANADA / UNIVERSITY OF GRANADA), ",
      "an acronym and its full name, a former name, or one name with and one without its country code. ",
      "They are DIFFERENT when they are separate organisations: different universities with similar names, ",
      "different campuses of one university system, or a university and a separate institute or company. ",
      "Say UNSURE when the evidence does not settle it. ",
      "For SAME pairs give the best name for both: the organisation's official name, in capitals. "))
  paste0(
    rules,
    if (is.null(instructions)) "" else paste0("The researcher adds: ", instructions, " "),
    "Answer with a JSON array only, one object per pair: ",
    "{\"id\": <id>, \"verdict\": \"same\" | \"different\" | \"unsure\", \"name\": \"<name>\" or null, ",
    "\"confidence\": <0 to 1>, \"reason\": \"<at most 15 words>\"}."
  )
}

.ai_user_prompt <- function(rows) {
  example <- \(e) ifelse(is.na(e), "", paste0("; e.g. ", e))
  lines <- sprintf("id %d: A = \"%s\" (%d papers%s); B = \"%s\" (%d papers%s); both listed in %d papers",
                   rows$pair, rows$keyword, rows$keyword_papers, example(rows$example_keyword),
                   rows$variant, rows$variant_papers, example(rows$example_variant), rows$together)
  paste(c("Pairs:", lines), collapse = "\n")
}

# One chat request at temperature 0; returns the reply text. A model that
# refuses a temperature setting is asked again without one. Other httr2
# errors (HTTP status, connection) propagate to review_ai(), which stops the run
# and keeps what was answered.
.ai_ask <- function(system_prompt, user_prompt, model, url, key, api, n_pairs, extras = list()) {
  asked <- .ai_request(system_prompt, user_prompt, model, url, key, api, n_pairs, extras)
  send <- \(b) httr2::resp_body_json(httr2::req_perform(httr2::req_body_json(asked$req, b)))
  reply <- tryCatch(send(asked$body), httr2_http_400 = \(e) {
    if (!grepl("temperature", conditionMessage(e), ignore.case = TRUE)) stop(e)
    asked$body$temperature <- NULL
    send(asked$body)
  })
  .ai_text(reply, api)
}

# The request of one question and its body, not yet sent.
.ai_request <- function(system_prompt, user_prompt, model, url, key, api, n_pairs, extras = list()) {
  # A redirect is not followed: the key and the prompt go to the address they
  # were meant for, and an answer that points elsewhere is an error.
  req <- httr2::request(url) |>
    httr2::req_timeout(120) |>
    httr2::req_retry(max_tries = 3) |>
    httr2::req_options(followlocation = FALSE) |>
    httr2::req_error(is_error = \(resp) httr2::resp_status(resp) >= 300L, body = .ai_error_body)
  if (identical(api, "anthropic")) {
    req <- httr2::req_headers(req, `x-api-key` = key, `anthropic-version` = "2023-06-01",
                              .redact = "x-api-key")
    body <- list(model = model, max_tokens = 300L + 120L * n_pairs, system = system_prompt,
                 messages = list(list(role = "user", content = user_prompt)), temperature = 0)
  } else {
    if (nzchar(key)) req <- httr2::req_auth_bearer_token(req, key)
    body <- list(model = model,
                 messages = list(list(role = "system", content = system_prompt),
                                 list(role = "user", content = user_prompt)),
                 temperature = 0)
  }
  # The further settings of the provider go with the request, in place of the defaults of the same name.
  list(req = req, body = utils::modifyList(body, extras))
}

# The text of a model's reply.
.ai_text <- function(reply, api) {
  text <- if (identical(api, "anthropic")) {
    blocks <- Filter(\(b) identical(b$type, "text"), reply$content)
    paste(vapply(blocks, \(b) b$text %||% "", character(1)), collapse = "\n")
  } else {
    reply$choices[[1L]]$message$content
  }
  text %||% ""
}

# Several questions, `at_once` of them on the way at a time: the text of each answer, or the error of the
# request that failed, in the order of the questions. A server that refuses `temperature` is asked again
# without it, one question at a time.
.ai_ask_many <- function(system_prompt, user_prompts, model, url, key, api, n_pairs, extras = list(), at_once = 1) {
  asked <- lapply(seq_along(user_prompts), \(i) {
    .ai_request(system_prompt, user_prompts[[i]], model, url, key, api, n_pairs[[i]], extras)
  })
  replies <- httr2::req_perform_parallel(lapply(asked, \(one) httr2::req_body_json(one$req, one$body)),
                                         on_error = "continue", progress = FALSE, max_active = at_once)
  lapply(seq_along(replies), \(i) {
    reply <- replies[[i]]
    if (inherits(reply, "httr2_response")) return(.ai_text(httr2::resp_body_json(reply), api))
    refused <- inherits(reply, "httr2_http_400") && grepl("temperature", conditionMessage(reply), ignore.case = TRUE)
    if (!refused) return(reply)
    tryCatch(.ai_ask(system_prompt, user_prompts[[i]], model, url, key, api, n_pairs[[i]], extras), httr2_error = \(e) e)
  })
}

# The server's own error message, so a wrong model or key says so.
.ai_error_body <- function(resp) {
  if (!isTRUE(grepl("json", httr2::resp_content_type(resp), fixed = TRUE))) return(NULL)
  body <- httr2::resp_body_json(resp)
  body$error$message %||% body$message
}

# Reads the model's JSON answer; a pair without a readable answer is "failed".
.ai_parse <- function(text, pairs) {
  out <- data.frame(pair = pairs, ai_verdict = "failed", ai_name = NA_character_,
                    ai_confidence = NA_real_, ai_reason = "no readable answer",
                    stringsAsFactors = FALSE)
  json <- regmatches(text, regexpr("(?s)\\[.*\\]", text, perl = TRUE))
  if (length(json) == 0L) return(out)
  # An unreadable reply is an expected model failure: every pair of the batch
  # stays "failed", which review_ai() reports and retries.
  parsed <- tryCatch(jsonlite::fromJSON(json, simplifyVector = TRUE), error = \(e) NULL)
  if (!is.data.frame(parsed) || !all(c("id", "verdict") %in% names(parsed))) return(out)
  verdict <- tolower(trimws(as.character(parsed$verdict)))
  id <- as.integer(.kr_as_number(parsed$id))
  ok <- verdict %in% c("same", "different", "unsure") & id %in% pairs & !duplicated(id)
  if (!any(ok)) return(out)
  at <- match(id[ok], pairs)
  field <- \(name) if (name %in% names(parsed)) parsed[[name]][ok] else rep(NA, sum(ok))
  name <- as.character(field("name"))
  usable <- verdict[ok] == "same" & !is.na(name) & nzchar(trimws(name))
  name[usable] <- .kw_brackets(.kw_normalise(name[usable]))$term
  name[!usable] <- NA_character_
  confidence <- .kr_as_number(field("confidence"))
  confidence[!is.na(confidence) & (confidence < 0 | confidence > 1)] <- NA_real_
  out$ai_verdict[at] <- verdict[ok]
  out$ai_name[at] <- name
  out$ai_confidence[at] <- confidence
  out$ai_reason[at] <- as.character(field("reason"))
  out
}

# A number from a model's JSON, which may arrive as a number or as text;
# anything else is NA.
.kr_as_number <- function(x) {
  if (is.numeric(x)) return(as.numeric(x))
  text <- trimws(as.character(x))
  out <- rep(NA_real_, length(text))
  ok <- !is.na(text) & grepl("^-?[0-9]+(\\.[0-9]+)?$", text)
  out[ok] <- as.numeric(text[ok])
  out
}

# Checks a review sheet and normalises decisions and names. `final` is the
# person's decision_2 where given, else the AI's decision.
.kr_check_review <- function(review, source) {
  needed <- c("pair", "decision", "name", "keyword", "variant")
  absent <- setdiff(needed, names(review))
  if (length(absent) > 0L) {
    .bad_input(sprintf("%s lacks the column(s) %s", source, paste(absent, collapse = ", ")))
  }
  read_decision <- \(values, column) {
    out <- tolower(trimws(as.character(values)))
    out[!is.na(out) & !nzchar(out)] <- NA_character_
    bad <- !is.na(out) & !out %in% c("accept", "reject", "check")
    if (any(bad)) {
      .bad_input(sprintf("%s: %s must be accept, reject or check (pair %s)",
                         source, column, paste(review$pair[bad], collapse = ", ")))
    }
    out
  }
  decision <- read_decision(review$decision, "decision")
  decision[is.na(decision)] <- "check"
  decision_2 <- read_decision(review$decision_2 %||% rep(NA_character_, nrow(review)), "decision_2")
  final <- ifelse(is.na(decision_2), decision, decision_2)
  name <- as.character(review$name)
  nameless <- final == "accept" & (is.na(name) | !nzchar(trimws(name)))
  if (any(nameless)) {
    .bad_input(sprintf("%s: accepted pairs need a name (pair %s)",
                       source, paste(review$pair[nameless], collapse = ", ")))
  }
  named <- !is.na(name) & nzchar(trimws(name))
  name[named] <- .kw_brackets(.kw_normalise(name[named]))$term
  name[!named] <- NA_character_
  review$decision <- decision
  review$decision_2 <- decision_2
  review$final <- final
  review$name <- name
  review$audit <- as.logical(review$audit %||% rep(FALSE, nrow(review)))
  review
}

.kr_replace_table <- function(review) {
  accepted <- review[review$final == "accept", ]
  table <- data.frame(OLD = c(accepted$keyword, accepted$variant),
                      NEW = rep(accepted$name, 2L), stringsAsFactors = FALSE)
  table <- table[table$OLD != table$NEW, ]
  rownames(table) <- NULL
  table
}

# Used by keywords_clean(replace = ): an review_ai() result or a review sheet
# becomes its OLD/NEW table.
.kr_review_as_table <- function(table) {
  if (inherits(table, "scientometrics_suggestions")) {
    pairs <- table$pairs
    named <- pairs$ai_verdict %in% "same" & !is.na(pairs$ai_name)
    review <- .kr_check_review(data.frame(pair = pairs$pair, decision = pairs$decision,
                                          name = ifelse(named, pairs$ai_name, pairs$keyword),
                                          keyword = pairs$keyword, variant = pairs$variant,
                                          stringsAsFactors = FALSE), "the review_ai() result")
  } else if (inherits(table, "scientometrics_review")) {
    review <- table$review
  } else if (is.data.frame(table) && all(c("decision", "keyword", "variant", "name") %in% names(table))) {
    review <- .kr_check_review(table, "the review sheet")
  } else {
    return(table)
  }
  pending <- sum(review$final == "check")
  if (pending > 0L) {
    warning(warningCondition(
      sprintf("%d reviewed pair(s) are still marked \"check\" and were not applied", pending),
      class = "scientometrics_review_pending", call = NULL))
  }
  .kr_replace_table(review)
}

# Does the person's decision_2 match the AI's verdict? NA when either is open.
.kr_agree <- function(decision, verdict) {
  ai <- ifelse(verdict %in% "same", "accept", ifelse(verdict %in% "different", "reject", NA))
  ifelse(decision %in% c("accept", "reject") & !is.na(ai), decision == ai, NA)
}

# Wilson (1927) score interval for k successes in n trials.
.kr_wilson <- function(k, n, level = 0.95) {
  if (n == 0L) return(c(NA_real_, NA_real_))
  z <- stats::qnorm(1 - (1 - level) / 2)
  p <- k / n
  centre <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  half <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n)
  c(centre - half, centre + half)
}

#' Suggest pairs of keywords that may name one concept
#'
#' `review_suggest()` finds pairs of keywords that may name the same concept,
#' so that a language model ([review_ai()]) and a person ([review_write()]) can
#' judge them. Nothing is merged here. Use it on data that [keyword_clean()]
#' has already cleaned, so that the forms it merges are not proposed again.
#'
#' A pair is suggested when the two keywords differ by
#' * **spelling**: one or two letters (`BEHAVIOR CHANGE` and
#'   `BEHAVIOUR CHANGE`). One edit needs keywords of five letters or more,
#'   two edits ten or more, and the numbers must agree, so `WEB 2.0` and
#'   `WEB 3.0`, or `AI` and `AR`, are not suggested. Keywords are compared
#'   with those that share their first or their last letter;
#' * **word order**: the same words in another order, stop words and plurals
#'   set aside (`DATA ANALYSIS` and `ANALYSIS OF DATA`);
#' * **word ending**: the same words once one common ending is taken off
#'   each, where four letters remain (`SOCIAL NETWORK` and
#'   `SOCIAL NETWORKING`);
#' * **acronym**: one is the other's initials (`RNN` and
#'   `RECURRENT NEURAL NETWORK`), at most five long forms per acronym; a
#'   phrase that holds the acronym as a word (`AI INTERVIEWER`) is not its
#'   long form;
#' * **meaning**: the two mean nearly the same, by a cosine of at least 0.9
#'   between their Sentence-BERT embeddings (Reimers & Gurevych, 2019;
#'   all-MiniLM-L6-v2, through the sbert package). A narrower term
#'   (`CHATBOT` and `SMART CHATBOT`) is not suggested this way.
#'
#' The keyword in more papers is suggested as the name (`keyword`), then the
#' shorter, then the first in the alphabet; for an acronym, the long form.
#' Look-alikes such as `MEDIATION` and `MEDITATION` are suggested on purpose:
#' telling them apart is the reviewer's job. With `meaning = TRUE` every pair
#' gets a `cosine`, how close the two are in meaning, and the pairs closest
#' in meaning come first, so that look-alikes with different meanings
#' (`ONTOLOGY` and `ONCOLOGY`, 0.26) sink to the bottom. The embeddings
#' cannot read acronyms, so acronym pairs score low whether right or wrong,
#' and they barely see word order (`TEXT TO SPEECH` and `SPEECH TO TEXT`,
#' 0.97). The cosine orders the pairs; [review_ai()] and the person decide them.
#' Without `meaning`, the pairs touching most papers come first.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, usually the result of [keyword_clean()].
#'   Its titles, when it has them, give the example titles.
#' @param columns The keyword columns, each read on its own. Default `"DE"`,
#'   the bibliometrix tag of the tidy column `keywords`; tidy names are read
#'   too.
#' @param skip Paths of review sheets from earlier rounds ([review_write()]
#'   files): the pairs decided there (`accept` or `reject`) are not suggested
#'   again. Default `NULL`.
#' @param meaning `TRUE` (the default) compares meanings with Sentence-BERT:
#'   it adds the `meaning` pairs and the `cosine` that orders all pairs. It
#'   needs the sbert package and its model, downloaded once. `FALSE` leaves
#'   `cosine` empty.
#' @param include What already counts as one keyword, as in [keyword_clean()]:
#'   forms that are one are not proposed as a pair. Default `"conservative"`.
#'
#' @param span,drop The papers the verb works on, by their year: `span` is
#'   the first and the last year, such as `c(2000, 2025)`, both included
#'   (`NA` leaves an end open; papers without a year are then left out);
#'   `drop` is years left out, such as `2026`. The papers of other years
#'   are taken out first, so the result is that of the same call on the
#'   papers left. Default `NULL`: every paper.
#' @return A `saqr_proposals` object: the pairs, with room for the AI's
#'   answers. Print it for an overview. `as.data.frame(x)` gives one row per
#'   pair, in the order above: `pair` (its number), `keyword` (the suggested
#'   name), `variant`, `decision` (`check` until [review_ai()] fills it),
#'   `found_by` (`spelling`, `word order`, `word ending`, `acronym`,
#'   `meaning`, or several joined by `" + "`), `keyword_papers`,
#'   `variant_papers`, `cosine` (-1 to 1, `NA` without `meaning`), and the
#'   AI's `ai_verdict`, `ai_name`, `ai_confidence` and `ai_reason` (`NA`
#'   until [review_ai()]). `as.data.frame(x, table = "evidence")` gives, per
#'   `pair`: `column`, `together` (the papers that list both: a hint that the
#'   two differ), `shared_keywords` (the share of the other keywords of the
#'   two that they have in common, `NA` when they have none), `similarity`
#'   (1 minus the edit distance over the longer length, rounded to two
#'   decimals), `example_keyword` and `example_variant` (up to two titles of
#'   papers with each) and `ai_model`. `summary()` counts the pairs by
#'   `found_by`.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame, when
#'   a column of `columns` is not in it or holds no text, for a `meaning`
#'   that is not `TRUE` or `FALSE`, for an `include` outside the kinds of
#'   [keyword_clean()], for a `skip` that is not paths, and for a `skip`
#'   sheet [review_read()] refuses; `scientometrics_missing_package` when
#'   `meaning = TRUE` and sbert is not installed.
#'
#' @references
#' Reimers, N., & Gurevych, I. (2019). Sentence-BERT: Sentence embeddings
#' using Siamese BERT-networks. In *Proceedings of the 2019 Conference on
#' Empirical Methods in Natural Language Processing and the 9th International
#' Joint Conference on Natural Language Processing (EMNLP-IJCNLP)*
#' (pp. 3982-3992). Association for Computational Linguistics.
#' \doi{10.18653/v1/D19-1410}
#'
#' @examples
#' papers <- data_tidy(data.frame(
#'   title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
#'   keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
#'                "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
#'   year = 2021:2023
#' ))
#' merges <- review_suggest(papers, meaning = FALSE)
#' # By spelling, word order, word ending and acronym; `meaning = TRUE` adds
#' # the sbert model, once downloaded.
#' merges
#' as.data.frame(merges)
#' as.data.frame(merges, table = "evidence")
#' summary(merges)
#' @seealso [review_ai()] to have a language model judge the pairs;
#'   [review_write()] and [review_read()] for a person to check them;
#'   [keyword_clean()] to apply them.
#' @export
review_suggest <- .bb_tidy_verb(.suggest_merges)
