# ---- API keys: one way to give, store, find and remove them ---------------------
#
# A key is looked for in one order everywhere: the `key` argument, the
# environment variable of the provider, the key given earlier in this session,
# the system keychain, and last a hidden prompt. It is never printed, never
# written to a file of the package, and never put in options().

# The environment variables each provider's key is read from, the first that is set.
.key_variables_known <- list(openai = "OPENAI_API_KEY", anthropic = "ANTHROPIC_API_KEY",
                             gemini = c("GEMINI_API_KEY", "GOOGLE_API_KEY"), openrouter = "OPENROUTER_API_KEY",
                             openalex = "OPENALEX_API_KEY")

# The name the keys are filed under in the keychain.
.key_service <- "scientometrics"

# The keys given or read in this session: asked for once, not at every request.
.key_session <- new.env(parent = emptyenv())

.key_provider <- function(provider) {
  ok <- is.character(provider) && length(provider) == 1L && !is.na(provider) &&
    grepl("^[A-Za-z][A-Za-z0-9_-]*$", provider)
  if (!ok) .bad_input("`provider` must be one name, such as \"openai\", \"anthropic\", \"gemini\" or \"openrouter\"")
  tolower(provider)
}

# A provider the package does not know by name has the variable NAME_API_KEY.
.key_variables <- function(provider) {
  .key_variables_known[[provider]] %||% paste0(toupper(gsub("-", "_", provider, fixed = TRUE)), "_API_KEY")
}

.key_value <- function(key) {
  ok <- is.character(key) && length(key) == 1L && !is.na(key) && nzchar(trimws(key)) && !grepl("[[:space:]]", trimws(key))
  if (!ok) .bad_input("`key` must be one string without spaces")
  trimws(key)
}

# A key as the package hands it on: a string that prints as what it is, not as its value.
.key_wrap <- function(key, provider, source) {
  structure(key, provider = provider, source = source, class = c("scientometrics_key", "character"))
}

.key_has_keychain <- function() requireNamespace("keyring", quietly = TRUE)

.key_no_keychain <- function() {
  stop(errorCondition(paste("storing a key in the system keychain needs the keyring package:",
                            "install.packages(\"keyring\"), or use store = \"session\""),
                      class = "scientometrics_missing_package", call = NULL))
}

# What the keychain holds for the package. A keychain that cannot be read
# (locked, refused) is said, not passed over.
.key_chain <- function(work, otherwise) {
  tryCatch(work(), error = \(e) {
    warning(warningCondition(sprintf("the system keychain could not be read: %s", conditionMessage(e)),
                             class = "scientometrics_keychain", call = NULL))
    otherwise
  })
}

.key_chain_names <- function() {
  if (!.key_has_keychain()) return(character())
  .key_chain(\() as.character(keyring::key_list(.key_service)$username), character())
}

.key_chain_get <- function(provider) {
  if (!provider %in% .key_chain_names()) return(NULL)
  .key_chain(\() keyring::key_get(.key_service, provider), NULL)
}

# Where the key of a provider is, without asking: the value and its source, or NULL.
.key_find <- function(provider) {
  variables <- .key_variables(provider)
  set <- variables[nzchar(Sys.getenv(variables))]
  if (length(set) > 0L) return(list(key = Sys.getenv(set[[1L]]), source = sprintf("environment (%s)", set[[1L]])))
  if (exists(provider, envir = .key_session, inherits = FALSE)) {
    return(get(provider, envir = .key_session, inherits = FALSE))
  }
  stored <- .key_chain_get(provider)
  if (is.null(stored)) return(NULL)
  found <- list(key = stored, source = "keychain")
  # Read from the keychain once in a session.
  assign(provider, found, envir = .key_session)
  found
}

# ---- the settings that go with a key: the server and the model ---------------------

# Settings are not secrets: those of the session live beside its keys, the
# stored ones in one file of the user's configuration folder.
.key_settings_session <- new.env(parent = emptyenv())

.key_settings_file <- function() file.path(tools::R_user_dir("scientometrics", "config"), "providers.rds")

.key_settings_stored <- function() {
  file <- .key_settings_file()
  if (file.exists(file)) readRDS(file) else list()
}

# The settings of a provider: `url`, `model` and any further ones; those of the session first.
.key_settings <- function(provider) {
  if (exists(provider, envir = .key_settings_session, inherits = FALSE)) {
    return(get(provider, envir = .key_settings_session, inherits = FALSE))
  }
  .key_settings_stored()[[provider]] %||% list()
}

.key_settings_keep <- function(provider, settings, store) {
  assign(provider, settings, envir = .key_settings_session)
  if (store != "keychain") return(invisible(NULL))
  all <- .key_settings_stored()
  all[[provider]] <- settings
  dir.create(dirname(.key_settings_file()), recursive = TRUE, showWarnings = FALSE)
  saveRDS(all, .key_settings_file())
}

.key_settings_drop <- function(provider) {
  if (exists(provider, envir = .key_settings_session, inherits = FALSE)) rm(list = provider, envir = .key_settings_session)
  all <- .key_settings_stored()
  if (is.null(all[[provider]])) return(FALSE)
  all[[provider]] <- NULL
  saveRDS(all, .key_settings_file())
  TRUE
}

.key_url <- function(url) {
  if (!(is.character(url) && length(url) == 1L && !is.na(url) && grepl("^https?://", url))) {
    .bad_input("`url` must be a web address starting with http:// or https://")
  }
  url
}

# The further settings given in `...`: each named, each one value.
.key_extras <- function(extras) {
  if (length(extras) == 0L) return(list())
  named <- !is.null(names(extras)) && all(nzchar(names(extras))) && !anyDuplicated(names(extras))
  single <- all(vapply(extras, \(value) is.atomic(value) && length(value) == 1L && !is.na(value), logical(1)))
  if (!named || !single) .bad_input("the settings in `...` must each have a name and one value, such as max_tokens = 2000")
  extras
}

# The hidden prompt: the key is typed without being shown and without entering the history.
.key_ask <- function(provider) {
  prompt <- sprintf("API key for %s: ", provider)
  typed <- if (requireNamespace("askpass", quietly = TRUE)) {
    askpass::askpass(prompt)
  } else {
    message("the askpass package is not installed: the key will show as you type it")
    readline(prompt)
  }
  if (is.null(typed) || !nzchar(trimws(typed))) .bad_input("no key was given")
  .key_value(typed)
}

.key_missing <- function(provider) {
  stop(errorCondition(
    sprintf("no API key for %s: run key_set(\"%s\") once, or set %s in the environment", provider, provider,
            .key_variables(provider)[[1L]]),
    class = "scientometrics_no_key", call = NULL))
}

#' Store, find, list and remove the API keys of web services
#'
#' @description
#' `key_set()`, `key_get()`, `key_list()` and `key_remove()` are the one way
#' the package handles the keys of the services it can call (OpenAI,
#' Anthropic, Gemini, OpenRouter, OpenAlex or any other), and the server
#' and model that go with each:
#'
#' * `key_set()` takes a key and stores it, with the server (`url`), the
#'   `model` and any further setting that go with it. Without a `key` it
#'   asks for it at a hidden prompt, so the key is never on the screen nor
#'   in the history of the session.
#' * `key_get()` finds the key of a provider. Every function of the package
#'   that needs a key finds it this way.
#' * `key_list()` lists the providers and where the key of each comes from,
#'   without showing any.
#' * `key_remove()` forgets a key and its settings: from the session, the
#'   keychain and the file of settings. A key set in the environment is not
#'   the package's to remove, and a message says so.
#'
#' @details
#' A key is looked for in this order, and the first found is used:
#'
#' 1. the `key` argument of the function that needs it;
#' 2. the environment variable of the provider (`OPENAI_API_KEY`,
#'    `ANTHROPIC_API_KEY`, `GEMINI_API_KEY` or `GOOGLE_API_KEY`,
#'    `OPENROUTER_API_KEY`, `OPENALEX_API_KEY`; for another provider its
#'    name in capitals followed by `_API_KEY`), as set in `.Renviron` or by
#'    the system;
#' 3. the key given earlier in this session;
#' 4. the system keychain (the Keychain of macOS, the Credential Store of
#'    Windows, the Secret Service of Linux), where `key_set()` stores it
#'    through the keyring package;
#' 5. in an interactive session, a hidden prompt. A key given there is kept
#'    for the session and not stored: `key_set()` stores.
#'
#' The keychain is read once in a session. A key is never printed (a key
#' prints as its provider, its length and its source), never written to a
#' file by the package, and never placed in `options()`. The settings
#' (`url`, `model` and those of `...`) are not secrets: given with
#' `store = "keychain"` they are written to one file, `providers.rds`, in
#' the configuration folder of the package
#' (`tools::R_user_dir("scientometrics", "config")`).
#'
#' When a request is sent, the provider whose key goes with it is read from
#' the address of the server, so that the key of one service is never sent
#' to another; a server on this computer (`localhost`, `127.0.0.1`) is
#' sent no key.
#'
#' @param provider The service the key is for, one name of letters, digits,
#'   `-` and `_` that starts with a letter, read in lower case: `"openai"`,
#'   `"anthropic"`, `"gemini"`, `"openrouter"`, `"openalex"`, or any other.
#' @param key The key, one string without spaces. Default `NULL`: asked for
#'   at a hidden prompt (in an interactive session), which keeps it out of
#'   the script and of the history. Settings given without a key keep the
#'   key already there.
#' @param url The server the key is for, a web address starting with
#'   `http://` or `https://`, such as `"https://openrouter.ai/api/v1"` or
#'   `"http://localhost:11434/v1"`. Default `NULL`: the provider's own. A
#'   server on this computer takes no key, and none is asked for.
#' @param model The model to use with this provider, one string, such as
#'   `"gpt-5-mini"`. Default `NULL`: named in each call.
#' @param ... In `key_set()`, further settings sent with every request to
#'   this provider, each named and of one value, such as
#'   `max_tokens = 2000`. A setting given later replaces the one of its
#'   name; the others stay. In `print()` and `format()`, not used.
#' @param store Where the key is kept: `"keychain"` (default), the system
#'   keychain, for this and later sessions; or `"session"`, this session
#'   only. The settings go with it: beside the key for the session, or in
#'   the file of the configuration folder.
#' @param ask `TRUE` or `FALSE`: ask for the key at a hidden prompt when
#'   none is found. Default `interactive()`.
#'
#' @return `key_set()` and `key_remove()` return, invisibly, the table of
#'   `key_list()`, and say in a message what they did. `key_get()` returns the
#'   key: a string of class `c("scientometrics_key", "character")`, with the
#'   attributes `provider` and `source`, that prints without its value.
#'   `key_list()` returns a base `data.frame`, one row per provider known by name
#'   or given a key or settings: `provider`, `variable` (the environment
#'   variable read for it), `source` (`"environment"`, `"session"`,
#'   `"keychain"` or `"none"`), `url` and `model` (`NA` when not set).
#'   `format()` of a key returns one string naming its provider, its length
#'   and where it came from, never its value; `print()` writes that string
#'   and returns the key invisibly.
#'
#'   Raises `scientometrics_bad_input` for a bad `provider`, `key`, `url`,
#'   `model`, setting in `...` or `ask`, when `key_set()` is given no key,
#'   finds none and is not in an interactive session to ask for one, and
#'   when the prompt is left empty;
#'   `scientometrics_no_key` when `key_get()` finds no key and may not ask;
#'   `scientometrics_missing_package` when `store = "keychain"` and keyring
#'   is not installed. A `store` outside the two is refused by
#'   [match.arg()], with an error of base R's class. Warns
#'   `scientometrics_keychain` when the keychain cannot be read.
#'
#' @examples
#' key_list()
#' \dontrun{
#' key_set("openai")                 # asks for the key, stores it in the keychain
#' key_set("gemini", store = "session")
#' key_set("openrouter", url = "https://openrouter.ai/api/v1", model = "openai/gpt-5-mini")
#' key_set("ollama", url = "http://localhost:11434/v1", model = "gemma3n")   # no key asked
#' key_get("openai")
#' key_remove("openai")
#' }
#' @seealso [review_ai()]
#' @name key_list
NULL

#' @rdname key_list
#' @export
key_set <- function(provider, key = NULL, url = NULL, model = NULL, ..., store = c("keychain", "session")) {
  provider <- .key_provider(provider)
  store <- match.arg(store)
  if (!is.null(url)) url <- .key_url(url)
  if (!is.null(model)) .bb_one_string(model, "model")
  extras <- .key_extras(list(...))
  if (store == "keychain" && !.key_has_keychain()) .key_no_keychain()
  # A server on this computer takes no key; a key already there is kept when only the settings are given.
  local <- !is.null(url) && is.null(.key_provider_of(url))
  given <- !is.null(key)
  if (!given && !local && is.null(.key_find(provider))) {
    if (!interactive()) .bad_input("give `key`, or run key_set() in an interactive session to be asked for it")
    key <- .key_ask(provider)
  }
  if (!is.null(key)) {
    key <- .key_value(key)
    if (store == "keychain") keyring::key_set_with_value(.key_service, provider, key)
    assign(provider, list(key = key, source = store), envir = .key_session)
  }
  kept <- if (store == "keychain") "stored in the system keychain, for this and later sessions" else "kept for this session only"
  settings_kept <- if (store == "keychain") "stored, for this and later sessions" else "kept for this session only"
  message(sprintf("set_key: %s: the key is %s", provider,
                  if (!is.null(key)) kept else if (local) "not needed: the server is on this computer" else "left as it is"))
  # The settings given replace those of the same name; the others stay.
  settings <- utils::modifyList(.key_settings(provider), c(list(url = url, model = model), extras))
  if (length(settings) > 0L) {
    .key_settings_keep(provider, settings, store)
    message(sprintf("set_key: %s: %s; %s", provider,
                    paste(sprintf("%s = %s", names(settings), vapply(settings, format, character(1))), collapse = ", "), settings_kept))
  }
  variables <- .key_variables(provider)
  if (any(nzchar(Sys.getenv(variables)))) {
    message(sprintf("set_key: %s is set in the environment and is used before the stored key",
                    variables[nzchar(Sys.getenv(variables))][[1L]]))
  }
  invisible(key_list())
}

#' @rdname key_list
#' @export
key_get <- function(provider, ask = interactive()) {
  provider <- .key_provider(provider)
  if (!(isTRUE(ask) || isFALSE(ask))) .bad_input("`ask` must be TRUE or FALSE")
  found <- .key_find(provider)
  if (is.null(found)) {
    if (!ask) .key_missing(provider)
    found <- list(key = .key_ask(provider), source = "session")
    assign(provider, found, envir = .key_session)
    message(sprintf("get_key: the %s key is kept for this session; key_set(\"%s\") stores it", provider, provider))
  }
  .key_wrap(found$key, provider, found$source)
}

#' @rdname key_list
#' @export
key_list <- function() {
  providers <- unique(c(names(.key_variables_known), ls(.key_session), .key_chain_names(),
                        ls(.key_settings_session), names(.key_settings_stored())))
  chained <- .key_chain_names()
  source_of <- \(provider) {
    if (any(nzchar(Sys.getenv(.key_variables(provider))))) return("environment")
    if (exists(provider, envir = .key_session, inherits = FALSE)) {
      return(get(provider, envir = .key_session, inherits = FALSE)$source)
    }
    if (provider %in% chained) "keychain" else "none"
  }
  data.frame(provider = providers,
             variable = vapply(providers, \(p) .key_variables(p)[[1L]], character(1), USE.NAMES = FALSE),
             source = vapply(providers, source_of, character(1), USE.NAMES = FALSE),
             url = vapply(providers, \(p) .key_settings(p)$url %||% NA_character_, character(1), USE.NAMES = FALSE),
             model = vapply(providers, \(p) .key_settings(p)$model %||% NA_character_, character(1), USE.NAMES = FALSE),
             stringsAsFactors = FALSE)
}

#' @rdname key_list
#' @export
key_remove <- function(provider) {
  provider <- .key_provider(provider)
  in_session <- exists(provider, envir = .key_session, inherits = FALSE)
  if (in_session) rm(list = provider, envir = .key_session)
  in_chain <- provider %in% .key_chain_names()
  if (in_chain) keyring::key_delete(.key_service, provider)
  had_settings <- length(.key_settings(provider)) > 0L
  .key_settings_drop(provider)
  message(sprintf("remove_key: the %s key is %s%s", provider,
                  if (in_chain) "removed from the system keychain" else if (in_session) "forgotten" else "not stored: nothing to remove",
                  if (had_settings) "; its settings are removed" else ""))
  variables <- .key_variables(provider)
  if (any(nzchar(Sys.getenv(variables)))) {
    message(sprintf("remove_key: %s is still set in the environment; it is not the package's to remove",
                    variables[nzchar(Sys.getenv(variables))][[1L]]))
  }
  invisible(key_list())
}

#' @rdname key_list
#' @param x A key, as [key_get()] returns it.
#' @export
print.scientometrics_key <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}

#' @rdname key_list
#' @export
format.scientometrics_key <- function(x, ...) {
  sprintf("<%s key, %d characters, from the %s>", attr(x, "provider"), nchar(unclass(x)), attr(x, "source"))
}

# The key a request is sent with: the argument if given, the key of the
# provider otherwise. A local server needs none.
.key_for <- function(provider, key = NULL) {
  if (!is.null(key)) return(.key_value(key))
  if (is.null(provider)) return("")
  as.character(unclass(key_get(provider)))
}

# Whose key a server is sent: the provider is read from the address, so that
# the key of one service is never sent to another. A server on this computer
# has no provider and is sent no key.
.key_provider_of <- function(url) {
  host <- tolower(sub("^https?://([^/:]+).*$", "\\1", url))
  if (grepl("^(localhost|127\\.0\\.0\\.1|\\[::1\\]|.*\\.local)$", host) || grepl("^https?://\\[", url)) return(NULL)
  if (grepl("(^|\\.)openai\\.com$", host)) return("openai")
  if (grepl("(^|\\.)anthropic\\.com$", host)) return("anthropic")
  if (grepl("(^|\\.)googleapis\\.com$", host)) return("gemini")
  # Any other service: the name before the last part of the address (api.groq.com is "groq").
  labels <- strsplit(host, ".", fixed = TRUE)[[1L]]
  name <- if (length(labels) >= 2L) labels[[length(labels) - 1L]] else labels[[1L]]
  if (grepl("^[a-z][a-z0-9-]*$", name)) name else NULL
}
