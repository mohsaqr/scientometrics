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

# One .rds file, written whole or not at all: to a file of its own in the same
# folder, then renamed over the target, so that a reader finds the earlier file
# or the new one and never a part of one. A write that fails leaves the earlier
# file as it was and raises `scientometrics_not_written`.
.rds_publish <- function(object, file) {
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  part <- tempfile(paste0(".", basename(file), "-"), tmpdir = dirname(file), fileext = ".part")
  on.exit(unlink(part), add = TRUE, after = FALSE)
  not_written <- \(reason) {
    stop(errorCondition(sprintf("%s could not be written: %s", file, reason),
                        class = "scientometrics_not_written", call = NULL))
  }
  tryCatch(.rds_write(object, part), error = \(e) not_written(conditionMessage(e)))
  if (!file.rename(part, file)) not_written("the finished file could not be put in its place")
  invisible(file)
}

.rds_write <- function(object, file) saveRDS(object, file)

# The stored settings as the file holds them, or NULL, with a warning that
# names the file, when it cannot be read: the keys and the settings of the
# session still work.
.key_settings_read <- function(file) {
  unreadable <- \(reason) {
    warning(warningCondition(
      sprintf("the settings file %s could not be read (%s): the servers and models stored in it are not used", file, reason),
      class = "scientometrics_settings_unreadable", call = NULL))
    NULL
  }
  stored <- tryCatch(readRDS(file), error = \(e) e, warning = \(w) w)
  if (inherits(stored, "condition")) return(unreadable(conditionMessage(stored)))
  named <- is.list(stored) && !is.data.frame(stored) &&
    (length(stored) == 0L || (!is.null(names(stored)) && all(nzchar(names(stored)))))
  if (!named) return(unreadable("it is not a list of providers"))
  stored
}

.key_settings_stored <- function() {
  file <- .key_settings_file()
  if (!file.exists(file)) return(list())
  .key_settings_read(file) %||% list()
}

# The settings of a provider: `url`, `model` and any further ones; those of the session first.
.key_settings <- function(provider, stored = NULL) {
  if (exists(provider, envir = .key_settings_session, inherits = FALSE)) {
    return(get(provider, envir = .key_settings_session, inherits = FALSE))
  }
  (stored %||% .key_settings_stored())[[provider]] %||% list()
}

# Takes the lock of the settings file: a folder beside it, since creating a
# folder succeeds for one session only, whoever else tries at the same moment.
# A lock older than `stale` seconds was left by a session that ended before
# removing it, and is taken over.
.key_lock <- function(lock, wait = 10, stale = 30) {
  started <- Sys.time()
  seconds_since <- \(time) as.numeric(difftime(Sys.time(), time, units = "secs"))
  # Waiting has no vectorised form: one attempt follows another until the folder is this session's.
  while (!dir.create(lock, showWarnings = FALSE)) {
    age <- seconds_since(file.mtime(lock))
    if (!is.na(age) && age > stale) {
      unlink(lock, recursive = TRUE)
    } else if (seconds_since(started) > wait) {
      stop(errorCondition(
        sprintf("the settings could not be stored: %s is held by another session, or its folder cannot be written", lock),
        class = "scientometrics_settings_locked", call = NULL))
    } else {
      Sys.sleep(0.02)
    }
  }
  invisible(lock)
}

# One change of the stored settings: read, changed and written under the lock,
# so that two sessions storing at once both keep what they stored. A file that
# cannot be read is kept beside the new one, with `.unreadable` after its name.
.key_settings_change <- function(change) {
  file <- .key_settings_file()
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  lock <- paste0(file, ".lock")
  .key_lock(lock)
  on.exit(unlink(lock, recursive = TRUE), add = TRUE, after = FALSE)
  before <- if (file.exists(file)) .key_settings_read(file) else list()
  if (is.null(before)) {
    aside <- paste0(file, ".unreadable")
    if (file.rename(file, aside)) message(sprintf("key_set: the unreadable settings file is kept as %s", aside))
    before <- list()
  }
  after <- change(before)
  if (!identical(after, before) || !file.exists(file)) .rds_publish(after, file)
  invisible(after)
}

.key_settings_keep <- function(provider, settings, store) {
  assign(provider, settings, envir = .key_settings_session)
  if (store != "keychain") return(invisible(NULL))
  .key_settings_change(\(all) {
    all[[provider]] <- settings
    all
  })
  invisible(NULL)
}

.key_settings_drop <- function(provider) {
  if (exists(provider, envir = .key_settings_session, inherits = FALSE)) rm(list = provider, envir = .key_settings_session)
  if (!file.exists(.key_settings_file())) return(FALSE)
  had <- FALSE
  .key_settings_change(\(all) {
    had <<- !is.null(all[[provider]])
    all[[provider]] <- NULL
    all
  })
  had
}

# ---- which server may be sent which key ---------------------------------------------

# Where each service the package knows by name is reached: the scheme, the host
# and the port. A stored key goes to the origin of its provider and to no other.
.key_origins_known <- list(openai = "https://api.openai.com:443", anthropic = "https://api.anthropic.com:443",
                           gemini = "https://generativelanguage.googleapis.com:443",
                           openrouter = "https://openrouter.ai:443", groq = "https://api.groq.com:443",
                           mistral = "https://api.mistral.ai:443", openalex = "https://api.openalex.org:443")

# An address read strictly, so that the host the package reads is the host the
# request goes to: no user name before the host, no `?`, `#`, backslash or
# space, and a host of letters, digits, `.` and `-` or a numeric address.
# `origin` is scheme://host:port with the port always written; `loopback` is
# this computer; `keyless` adds the servers named by a numeric address or a
# .local name, which are sent no stored key.
.key_endpoint <- function(url) {
  shape <- paste0("^(https?)://(\\[[0-9A-Fa-f:.]+\\]|[A-Za-z0-9]|[A-Za-z0-9][A-Za-z0-9.-]*[A-Za-z0-9])",
                  "(:([0-9]{1,5}))?(/[^?#\\\\[:space:][:cntrl:]]*)?$")
  if (!(is.character(url) && length(url) == 1L && !is.na(url) && grepl(shape, url))) {
    .bad_input(paste("`url` must be a web address starting with http:// or https://, such as",
                     "\"https://openrouter.ai/api/v1\", without a user name, `?` or `#`"))
  }
  scheme <- sub(shape, "\\1", url)
  host <- tolower(sub(shape, "\\2", url))
  given_port <- sub(shape, "\\4", url)
  port <- if (nzchar(given_port)) as.integer(given_port) else if (scheme == "https") 443L else 80L
  loopback <- grepl("^(localhost|127(\\.[0-9]{1,3}){3}|\\[::1\\])$", host)
  numeric <- grepl("^(\\[.*\\]|[0-9]{1,3}(\\.[0-9]{1,3}){3})$", host)
  list(origin = sprintf("%s://%s:%d", scheme, host, port),
       shown = sprintf("%s://%s%s", scheme, host, if (nzchar(given_port)) paste0(":", given_port) else ""),
       scheme = scheme, host = host, loopback = loopback,
       keyless = loopback || numeric || endsWith(host, ".local"))
}

.key_url <- function(url) {
  at <- .key_endpoint(url)
  if (!at$keyless && at$scheme != "https") .key_refuse_plain(at)
  url
}

# A key is not sent in the clear to another computer.
.key_refuse_plain <- function(at) {
  stop(errorCondition(
    sprintf("%s is not on this computer and is reached without encryption: a key is sent over https:// only", at$shown),
    class = c("scientometrics_insecure_endpoint", "scientometrics_bad_input"), call = NULL))
}

# The origins the stored key of a provider may be sent to: that of the service
# when the package knows it by name, and that of the server key_set() holds
# for it. A stored address that cannot be read is no origin.
.key_trusted <- function(provider, stored = NULL) {
  configured <- .key_settings(provider, stored)$url
  held <- if (!is.null(configured)) tryCatch(.key_endpoint(configured)$origin, scientometrics_bad_input = \(e) NULL)
  unique(c(.key_origins_known[[provider]], held))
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
#' (`tools::R_user_dir("scientometrics", "config")`). The file is written
#' whole or not at all (to a file of its own, then renamed), and one session
#' at a time, so that two sessions storing settings both keep theirs. A file
#' that cannot be read is said in a warning
#' (`scientometrics_settings_unreadable`) and kept, with `.unreadable` after
#' its name, when the settings are next stored.
#'
#' A stored key is sent to one place only: the origin of its provider, which
#' is the scheme, the host and the port together. For OpenAI
#' (`https://api.openai.com`), Anthropic (`https://api.anthropic.com`), Gemini
#' (`https://generativelanguage.googleapis.com`), OpenRouter
#' (`https://openrouter.ai`), Groq (`https://api.groq.com`), Mistral
#' (`https://api.mistral.ai`) and OpenAlex (`https://api.openalex.org`) the
#' package knows it; for any other server it is the `url` given to
#' `key_set()` with the key. A name is never guessed from an address: a
#' server no key was set up for is refused
#' (`scientometrics_untrusted_endpoint`) until `key_set()` names it or a `key`
#' is given in the call, and so is a `provider` named for a server that is
#' not its own. A key leaves this computer over `https://` only
#' (`scientometrics_insecure_endpoint` otherwise). A server on this computer
#' (`localhost`, `127.0.0.1`), or one named by a numeric address or a `.local`
#' name, is sent no stored key and needs none.
#'
#' @param provider The service the key is for, one name of letters, digits,
#'   `-` and `_` that starts with a letter, read in lower case: `"openai"`,
#'   `"anthropic"`, `"gemini"`, `"openrouter"`, `"openalex"`, or any other.
#' @param key The key, one string without spaces. Default `NULL`: asked for
#'   at a hidden prompt (in an interactive session), which keeps it out of
#'   the script and of the history. Settings given without a key keep the
#'   key already there.
#' @param url The server the key is for, a web address such as
#'   `"https://openrouter.ai/api/v1"` or `"http://localhost:11434/v1"`,
#'   without a user name, `?` or `#`. It must start with `https://` unless
#'   the server is this computer, a numeric address or a `.local` name.
#'   Default `NULL`: the provider's own. The key of the provider is sent to
#'   this server and to the provider's own, and to no other. A server on
#'   this computer takes no key, and none is asked for.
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
#' @param file In `key_set()`, a file of settings such as an API provider
#'   hands out: its first lines are `---`, then one `name: value` per line
#'   (`api_key`, `base_url`, `model`, `key_name`), then `---`. Its key, server
#'   and model are stored as if given as `key`, `url` and `model`, and its
#'   `key_name` is the provider when `provider` is not given. An argument
#'   given in the call is used before the file's. Default `NULL`: no file.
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
#'   is not installed; `scientometrics_insecure_endpoint` (also a
#'   `scientometrics_bad_input`) for a `url` on another computer that does
#'   not start with `https://`; `scientometrics_not_written` when the file
#'   of settings cannot be written, and `scientometrics_settings_locked`
#'   when another session holds it for more than ten seconds. A `store`
#'   outside the two is refused with `scientometrics_bad_input`. Warns `scientometrics_keychain` when the keychain cannot be
#'   read, and `scientometrics_settings_unreadable` when the file of
#'   settings cannot.
#'
#' @examples
#' key_list()
#' \donttest{
#' # Stores keys: run it yourself, in an interactive session.
#' if (interactive()) {
#' key_set("openai")                 # asks for the key, stores it in the keychain
#' key_set("gemini", store = "session")
#' key_set("openrouter", url = "https://openrouter.ai/api/v1", model = "openai/gpt-5-mini")
#' key_set("ollama", url = "http://localhost:11434/v1", model = "gemma3n")   # no key asked
#' key_set(file = "carmnote.md")    # key, server and model from a file of settings
#' key_get("openai")
#' key_remove("openai")
#' }
#' }
#' @seealso [gender_infer()], [reference_resolve()], [review_ai()]
#' @name key_list
NULL

#' @rdname key_list
#' @export
key_set <- function(provider = NULL, key = NULL, url = NULL, model = NULL, ..., store = c("keychain", "session"),
                    file = NULL) {
  # A file of settings gives what the call does not: the provider, the key, the server and the model.
  if (!is.null(file)) {
    read <- .key_file(file)
    provider <- provider %||% read$key_name
    key <- key %||% read$api_key
    url <- url %||% read$base_url
    model <- model %||% read$model
  }
  if (is.null(provider)) .bad_input("give `provider`, or a `file` whose settings name it in `key_name`")
  provider <- .key_provider(provider)
  store <- .bb_arg(store)
  if (!is.null(url)) url <- .key_url(url)
  if (!is.null(model)) .bb_one_string(model, "model")
  extras <- .key_extras(list(...))
  if (store == "keychain" && !.key_has_keychain()) .key_no_keychain()
  # A server on this computer takes no key; a key already there is kept when only the settings are given.
  local <- !is.null(url) && .key_endpoint(url)$keyless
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
  message(sprintf("key_set: %s: the key is %s", provider,
                  if (!is.null(key)) kept else if (local) "not needed: the server is on this computer" else "left as it is"))
  # The settings given replace those of the same name; the others stay.
  settings <- utils::modifyList(.key_settings(provider), c(list(url = url, model = model), extras))
  if (length(settings) > 0L) {
    .key_settings_keep(provider, settings, store)
    message(sprintf("key_set: %s: %s; %s", provider,
                    paste(sprintf("%s = %s", names(settings), vapply(settings, format, character(1))), collapse = ", "), settings_kept))
  }
  variables <- .key_variables(provider)
  if (any(nzchar(Sys.getenv(variables)))) {
    message(sprintf("key_set: %s is set in the environment and is used before the stored key",
                    variables[nzchar(Sys.getenv(variables))][[1L]]))
  }
  invisible(key_list())
}

# The settings of a file such as an API provider hands out: the block between its first two `---` lines, one
# `name: value` per line. Only the top-level single values are read (api_key, base_url, model, key_name); lists
# and nested settings are passed over. A value may be quoted; `null` is no value.
.key_file <- function(file) {
  .bb_one_string(file, "file")
  if (!file.exists(file)) .bad_input(sprintf("`file` does not exist: %s", file))
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  fences <- which(trimws(lines) == "---")
  if (length(fences) < 2L || fences[[1L]] != 1L) {
    .bad_input("`file` must begin with its settings between two `---` lines (api_key, base_url, model)")
  }
  block <- lines[seq.int(2L, fences[[2L]] - 1L)]
  pairs <- regmatches(block, regexec("^([A-Za-z_][A-Za-z0-9_]*):[[:space:]]*(.*?)[[:space:]]*$", block))
  pairs <- Filter(\(pair) length(pair) == 3L, pairs)
  values <- vapply(pairs, \(pair) sub("^([\"'])(.*)\\1$", "\\2", pair[[3L]]), character(1))
  settings <- as.list(stats::setNames(values, vapply(pairs, `[[`, character(1), 2L)))
  wanted <- c("api_key", "base_url", "model", "key_name")
  settings <- Filter(\(value) nzchar(value) && value != "null" && !grepl("^[\\[{]", value), settings[intersect(wanted, names(settings))])
  if (is.null(settings$api_key)) .bad_input(sprintf("`file` gives no `api_key`: %s", file))
  settings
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
    message(sprintf("key_get: the %s key is kept for this session; key_set(\"%s\") stores it", provider, provider))
  }
  .key_wrap(found$key, provider, found$source)
}

#' @rdname key_list
#' @export
key_list <- function() {
  stored <- .key_settings_stored()
  chained <- .key_chain_names()
  providers <- unique(c(names(.key_variables_known), ls(.key_session), chained,
                        ls(.key_settings_session), names(stored)))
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
             url = vapply(providers, \(p) .key_settings(p, stored)$url %||% NA_character_, character(1), USE.NAMES = FALSE),
             model = vapply(providers, \(p) .key_settings(p, stored)$model %||% NA_character_, character(1), USE.NAMES = FALSE),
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
  message(sprintf("key_remove: the %s key is %s%s", provider,
                  if (in_chain) "removed from the system keychain" else if (in_session) "forgotten" else "not stored: nothing to remove",
                  if (had_settings) "; its settings are removed" else ""))
  variables <- .key_variables(provider)
  if (any(nzchar(Sys.getenv(variables)))) {
    message(sprintf("key_remove: %s is still set in the environment; it is not the package's to remove",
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

# Whose stored key a server may be sent: the provider whose origin (scheme,
# host and port) the address has, a service known by name first, then a
# provider key_set() holds that server for. A server on this computer, or
# named by a numeric address or a .local name, has no provider and is sent no
# stored key; nor has an address no provider was set up for: a name is never
# guessed from a host.
.key_provider_of <- function(url) {
  at <- .key_endpoint(url)
  if (at$keyless) return(NULL)
  known <- names(.key_origins_known)[vapply(.key_origins_known, identical, logical(1), at$origin)]
  if (length(known) > 0L) return(known[[1L]])
  stored <- .key_settings_stored()
  configured <- sort(unique(c(ls(.key_settings_session), names(stored))))
  holders <- configured[vapply(configured, \(p) at$origin %in% .key_trusted(p, stored), logical(1))]
  if (length(holders) > 1L) {
    .bad_input(sprintf("%s is the server of several providers (%s): name one with `provider`", at$shown,
                       paste(holders, collapse = ", ")))
  }
  if (length(holders) == 1L) holders else NULL
}

.key_untrusted <- function(message) {
  stop(errorCondition(message, class = c("scientometrics_untrusted_endpoint", "scientometrics_no_key"), call = NULL))
}

# The key a request to `url` is sent with, and whose it is. This is the one
# place that decides which server receives which key:
# * a key given in the call goes to the address given with it, over https://
#   unless the server is this computer;
# * a server on this computer, or named by a numeric address or a .local name,
#   is sent no stored key;
# * a stored key goes only to the origin of its provider (.key_trusted()),
#   over https://. A `provider` named for another address is refused, and so
#   is an address no provider was set up for.
.key_route <- function(url, provider = NULL, key = NULL) {
  at <- .key_endpoint(url)
  if (!is.null(key)) {
    if (!at$loopback && at$scheme != "https") .key_refuse_plain(at)
    return(list(key = .key_value(key), provider = NULL, local = at$keyless))
  }
  if (at$keyless) return(list(key = "", provider = NULL, local = TRUE))
  if (at$scheme != "https") .key_refuse_plain(at)
  if (!is.null(provider)) {
    provider <- .key_provider(provider)
    trusted <- .key_trusted(provider)
    if (!at$origin %in% trusted) {
      .key_untrusted(sprintf(
        "the key of %s is not sent to %s: %s. Give `key`, or store the server with key_set(\"%s\", url = <its address>)",
        provider, at$shown,
        if (length(trusted) > 0L) sprintf("it is for %s", paste(sub(":443$", "", trusted), collapse = " and "))
        else "no server is stored for that provider",
        provider))
    }
  }
  owner <- provider %||% .key_provider_of(url)
  if (is.null(owner)) {
    .key_untrusted(sprintf(paste("no key is set up for %s: give `key`, or store the server with its key once,",
                                 "key_set(\"a-name\", url = <the address of the server>)"), at$shown))
  }
  list(key = .key_for(owner), provider = owner, local = FALSE)
}
