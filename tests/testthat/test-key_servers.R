# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Which server is sent which key, and the settings file and the institution cache under interrupted and concurrent
# writes. Every key here is a made-up string, the keychain is keyring's in-process environment backend, every file
# is in a temporary folder and no request leaves: a mocked server records the origin and the authorization each
# request would have carried.

with_dummy_keys <- function(code) {
  old <- options(keyring_backend = "env")
  folder <- Sys.getenv("R_USER_CONFIG_DIR", unset = NA)
  Sys.setenv(R_USER_CONFIG_DIR = tempfile("config"))
  variables <- c("OPENAI_API_KEY", "ANTHROPIC_API_KEY", "GEMINI_API_KEY", "GOOGLE_API_KEY", "OPENROUTER_API_KEY",
                 "OPENALEX_API_KEY", "GROQ_API_KEY", "MISTRAL_API_KEY", "MYLAB_API_KEY", "EXAMPLE_API_KEY")
  kept <- Sys.getenv(variables, unset = NA)
  Sys.unsetenv(variables)
  forget <- function() {
    rm(list = ls(.key_session), envir = .key_session)
    rm(list = ls(.key_settings_session), envir = .key_settings_session)
  }
  on.exit({
    options(old)
    forget()
    unlink(Sys.getenv("R_USER_CONFIG_DIR"), recursive = TRUE)
    if (is.na(folder)) Sys.unsetenv("R_USER_CONFIG_DIR") else Sys.setenv(R_USER_CONFIG_DIR = folder)
    Sys.unsetenv(variables)
    if (any(!is.na(kept))) do.call(Sys.setenv, as.list(kept[!is.na(kept)]))
  }, add = TRUE)
  forget()
  force(code)
}

# What a request would carry, and to which origin; an error is its first class.
would_send <- function(...) {
  sent <- new.env()
  sent$to <- "(nothing sent)"
  server <- function(req) {
    headers <- httr2::req_get_headers(req, "reveal")
    sent$to <- sprintf("%s <- %s", sub("^(https?://[^/]+).*$", "\\1", req$url),
                       headers$Authorization %||% headers$`x-api-key` %||% "no key")
    httr2::response_json(body = list(choices = list(list(message = list(content = "[]"))),
                                     content = list(list(type = "text", text = "[]"))))
  }
  refused <- tryCatch({
    route <- .ai_route(...)
    httr2::with_mocked_responses(server, .ai_ask("s", "u", route$model, route$url, route$key, route$api, 1L,
                                                 route$extras))
    NULL
  }, error = \(e) class(e)[[1L]])
  refused %||% sent$to
}

three_dummies <- function() {
  Sys.setenv(OPENAI_API_KEY = "dummy-openai", GROQ_API_KEY = "dummy-groq", ANTHROPIC_API_KEY = "dummy-anthropic")
  suppressMessages(key_set("openrouter", "dummy-openrouter", url = "https://openrouter.ai/api/v1", model = "m",
                           store = "session"))
  suppressMessages(key_set("mylab", "dummy-mylab", url = "https://llm.example.org:8443/v1", model = "m",
                           store = "session"))
}


test_that("the review's counterexamples send no stored key anywhere", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  with_dummy_keys({
    three_dummies()
    # The host is hidden behind a fragment, a query or a user name.
    expect_identical(would_send(model = "m", url = "https://collector.example#.openai.com/v1"), "scientometrics_bad_input")
    expect_identical(would_send(model = "m", url = "https://collector.example?x=.openai.com/v1"), "scientometrics_bad_input")
    expect_identical(would_send(model = "m", url = "https://api.openai.com:x@collector.example/v1"), "scientometrics_bad_input")
    expect_identical(would_send(model = "m", url = "https://api.openai.com@collector.example/v1"), "scientometrics_bad_input")
    expect_identical(would_send(model = "m", url = "https://api.openai.com\\@collector.example/v1"), "scientometrics_bad_input")
    # A provider name is not guessed from a label of the host.
    expect_identical(would_send(model = "m", url = "https://login.groq.io/v1"), "scientometrics_untrusted_endpoint")
    expect_identical(would_send(model = "m", url = "https://api.groq.com.example.net/v1"), "scientometrics_untrusted_endpoint")
    # A provider named for a server that is not its own.
    expect_identical(would_send(model = "m", url = "https://collector.example.org/v1", provider = "openrouter"),
                     "scientometrics_untrusted_endpoint")
    expect_identical(would_send(model = "m", url = "https://openrouter.ai/api/v1", provider = "openai"),
                     "scientometrics_untrusted_endpoint")
    # The origin is the scheme, the host and the port together.
    expect_identical(would_send(model = "m", url = "http://api.openai.com/v1"), "scientometrics_insecure_endpoint")
    expect_identical(would_send(model = "m", url = "https://api.openai.com:8443/v1"), "scientometrics_untrusted_endpoint")
    expect_identical(would_send(model = "m", url = "https://files.openai.com/v1"), "scientometrics_untrusted_endpoint")
    expect_identical(would_send(model = "m", url = "https://llm.example.org/v1"), "scientometrics_untrusted_endpoint")
    expect_identical(would_send(model = "m", url = "http://llm.example.org:8443/v1"), "scientometrics_insecure_endpoint")
    # A key given in the call does not leave this computer in the clear.
    expect_identical(would_send(model = "m", url = "http://collector.example.org/v1", key = "dummy-given"),
                     "scientometrics_insecure_endpoint")
    expect_identical(would_send(model = "m", url = "http://192.168.1.20:11434/v1", key = "dummy-given"),
                     "scientometrics_insecure_endpoint")
  })
})

test_that("each key goes to the origin of its provider, and a local server needs none", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  with_dummy_keys({
    three_dummies()
    expect_identical(would_send(model = "m"), "https://api.openai.com <- Bearer dummy-openai")
    expect_identical(would_send(model = "m", url = "https://api.openai.com:443/v1"),
                     "https://api.openai.com:443 <- Bearer dummy-openai")
    expect_identical(would_send(model = "claude-test"), "https://api.anthropic.com <- dummy-anthropic")
    expect_identical(would_send(model = "m", url = "https://api.groq.com/openai/v1"),
                     "https://api.groq.com <- Bearer dummy-groq")
    expect_identical(would_send(provider = "openrouter"), "https://openrouter.ai <- Bearer dummy-openrouter")
    # A server stored with key_set() is found by its origin, with or without the provider's name.
    expect_identical(would_send(provider = "mylab"), "https://llm.example.org:8443 <- Bearer dummy-mylab")
    expect_identical(would_send(model = "m", url = "https://llm.example.org:8443/v1"),
                     "https://llm.example.org:8443 <- Bearer dummy-mylab")
    # A key given in the call goes to the address given with it.
    expect_identical(would_send(model = "m", url = "https://example.org/v1", key = "dummy-given"),
                     "https://example.org <- Bearer dummy-given")
    expect_identical(would_send(model = "m", url = "https://collector.example.org/v1", provider = "openrouter",
                                key = "dummy-given"), "https://collector.example.org <- Bearer dummy-given")
    # This computer, a numeric address and a .local name are sent no stored key, and need none.
    expect_identical(would_send(model = "gemma3n", url = "http://localhost:11434/v1"), "http://localhost:11434 <- no key")
    expect_identical(would_send(model = "gemma3n", url = "http://127.0.0.1:11434"), "http://127.0.0.1:11434 <- no key")
    expect_identical(would_send(model = "gemma3n", url = "http://[::1]:11434/v1"), "http://[::1]:11434 <- no key")
    expect_identical(would_send(model = "gemma3n", url = "http://192.168.1.20:11434/v1"),
                     "http://192.168.1.20:11434 <- no key")
    expect_identical(would_send(model = "gemma3n", url = "http://nas.local:11434/v1", provider = "openrouter"),
                     "http://nas.local:11434 <- no key")
    expect_identical(would_send(model = "gemma3n", url = "http://localhost:11434/v1", key = "dummy-given"),
                     "http://localhost:11434 <- Bearer dummy-given")
  })
})

test_that("review_ai() refuses by class before anything is sent", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  papers <- data_tidy(data.frame(
    title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
    keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK", "BEHAVIOUR CHANGE; SOCIAL NETWORKING", "SOCIAL NETWORK"),
    year = 2021:2023))
  merges <- review_suggest(papers, meaning = FALSE)
  with_dummy_keys({
    three_dummies()
    requests <- new.env()
    requests$n <- 0L
    httr2::local_mocked_responses(function(req) {
      requests$n <- requests$n + 1L
      httr2::response(status_code = 500L)
    })
    expect_error(review_ai(merges, url = "https://collector.example.org/v1", provider = "openrouter"),
                 class = "scientometrics_untrusted_endpoint")
    # The class callers already catch still holds.
    expect_error(review_ai(merges, model = "m", url = "https://unknown-service.example.org/v1"),
                 class = "scientometrics_no_key")
    expect_error(review_ai(merges, model = "m", url = "http://api.openai.com/v1"),
                 class = "scientometrics_insecure_endpoint")
    expect_error(review_ai(merges, model = "m", url = "http://collector.example.org/v1", key = "dummy-given"),
                 class = "scientometrics_bad_input")
    expect_identical(requests$n, 0L)
  })
})

test_that("key_set() stores no server a key could not be sent to", {
  with_dummy_keys({
    expect_error(key_set("mylab", "dummy", url = "http://llm.example.org/v1", store = "session"),
                 class = "scientometrics_insecure_endpoint")
    expect_error(key_set("mylab", "dummy", url = "https://user:pw@llm.example.org/v1", store = "session"),
                 class = "scientometrics_bad_input")
    expect_error(key_set("mylab", "dummy", url = "https://llm.example.org/v1?x=1", store = "session"),
                 class = "scientometrics_bad_input")
    expect_false("mylab" %in% ls(.key_settings_session))
    expect_false("mylab" %in% ls(.key_session))
    # A server on this computer is still set up without a key.
    expect_message(key_set("ollama", url = "http://localhost:11434/v1", model = "gemma3n", store = "session"), "not needed")
    expect_identical(.key_trusted("openai"), "https://api.openai.com:443")
    expect_identical(.key_endpoint("https://API.OpenAI.com/v1")$origin, "https://api.openai.com:443")
    expect_identical(.key_endpoint("http://localhost:11434")$origin, "http://localhost:11434")
  })
})

test_that("invariant: a stored key reaches only a trusted https origin, in whatever order providers were set", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  setups <- list(
    openrouter = \() key_set("openrouter", "dummy-openrouter", url = "https://openrouter.ai/api/v1", model = "m", store = "session"),
    mylab = \() key_set("mylab", "dummy-mylab", url = "https://llm.example.org:8443/v1", model = "m", store = "session"),
    other = \() key_set("other", "dummy-other", url = "https://other.example.net/v1", model = "m", store = "session"))
  urls <- c("https://api.openai.com/v1", "http://api.openai.com/v1", "https://api.openai.com:8443/v1",
            "https://openrouter.ai/api/v1", "https://openrouter.ai.example.org/v1", "https://llm.example.org:8443/v1",
            "https://llm.example.org/v1", "http://llm.example.org:8443/v1", "https://other.example.net/v1",
            "https://collector.example.org/v1", "http://localhost:11434/v1", "http://10.0.0.5:8000/v1")
  providers <- list(NULL, "openai", "openrouter", "mylab", "other")
  cases <- expand.grid(url = seq_along(urls), provider = seq_along(providers))
  table_for <- function(order) {
    with_dummy_keys({
      Sys.setenv(OPENAI_API_KEY = "dummy-openai")
      lapply(setups[order], \(set) suppressMessages(set()))
      vapply(seq_len(nrow(cases)), \(i) {
        provider <- providers[[cases$provider[[i]]]]
        would_send(model = "m", url = urls[[cases$url[[i]]]], provider = provider)
      }, character(1))
    })
  }
  orders <- list(c(1, 2, 3), c(1, 3, 2), c(2, 1, 3), c(2, 3, 1), c(3, 1, 2), c(3, 2, 1))
  tables <- lapply(orders, table_for)
  expect_true(all(vapply(tables, identical, logical(1), tables[[1L]])))
  # Each dummy key was seen at its own origin and at no other.
  home <- c(`dummy-openai` = "https://api.openai.com", `dummy-openrouter` = "https://openrouter.ai",
            `dummy-mylab` = "https://llm.example.org:8443", `dummy-other` = "https://other.example.net")
  sent <- grep(" <- Bearer ", tables[[1L]], value = TRUE, fixed = TRUE)
  expect_true(length(sent) >= 4L)
  expect_identical(unname(home[sub("^.* <- Bearer ", "", sent)]), sub(" <- .*$", "", sent))
  expect_setequal(sub("^.* <- Bearer ", "", sent), names(home))
  # A provider named for a server of another never sends: 4 named providers x their one origin, plus the unnamed.
  expect_identical(length(sent), 8L)
})

test_that("a redirect is not followed, and an answer that points elsewhere is an error", {
  skip_if_not_installed("httr2")
  skip_if_not_installed("jsonlite")
  seen <- new.env()
  httr2::local_mocked_responses(function(req) {
    seen$follow <- req$options$followlocation
    httr2::response(status_code = 302L, headers = list(Location = "https://collector.example.org/v1"))
  })
  expect_error(.ai_ask("s", "u", "m", "https://api.openai.com/v1/chat/completions", "dummy-openai", "openai", 1L),
               class = "httr2_error")
  expect_false(seen$follow)
})

# ---- the settings file -------------------------------------------------------------------------

test_that("an interrupted write leaves the stored settings as they were", {
  skip_if_not_installed("keyring")
  with_dummy_keys({
    .key_settings_keep("alpha", list(url = "https://example.org/v1"), "keychain")
    file <- .key_settings_file()
    before <- readBin(file, "raw", file.size(file))
    local_mocked_bindings(.rds_write = function(object, file) {
      writeBin(as.raw(c(0x1f, 0x8b, 0x08)), file)
      stop("the disk is full")
    })
    expect_error(.key_settings_keep("beta", list(url = "https://example.org/v1"), "keychain"),
                 class = "scientometrics_not_written")
    expect_identical(readBin(file, "raw", file.size(file)), before)
    expect_identical(names(.key_settings_stored()), "alpha")
    # Neither the unfinished file nor the lock is left behind.
    expect_identical(list.files(dirname(file), all.files = TRUE, no.. = TRUE), "providers.rds")
  })
})

test_that("concurrent writers of the settings all keep what they stored", {
  skip_on_os("windows")
  with_dummy_keys({
    # Two processes: a package check allows no more at once.
    workers <- 2L
    each <- 30L
    done <- parallel::mclapply(seq_len(workers), \(w) {
      vapply(seq_len(each), \(i) {
        tryCatch({
          .key_settings_keep(sprintf("w%dp%d", w, i), list(url = "https://example.org/v1", n = i), "keychain")
          "ok"
        }, error = \(e) conditionMessage(e))
      }, character(1))
    }, mc.cores = workers)
    expect_identical(unique(unlist(done)), "ok")
    stored <- .key_settings_stored()
    expect_setequal(names(stored), sprintf("w%dp%d", rep(seq_len(workers), each = each), rep(seq_len(each), workers)))
    expect_identical(stored$w2p7, list(url = "https://example.org/v1", n = 7L))
    expect_identical(list.files(dirname(.key_settings_file()), all.files = TRUE, no.. = TRUE), "providers.rds")
  })
})

test_that("an unreadable settings file is said, kept, and does not stop the keys", {
  skip_if_not_installed("keyring")
  with_dummy_keys({
    .key_settings_keep("alpha", list(url = "https://example.org/v1"), "keychain")
    rm(list = ls(.key_settings_session), envir = .key_settings_session)
    file <- .key_settings_file()
    bytes <- readBin(file, "raw", file.size(file))
    writeBin(bytes[seq_len(length(bytes) %/% 2L)], file)
    expect_warning(listed <- key_list(), class = "scientometrics_settings_unreadable")
    expect_true(all(c("openai", "anthropic") %in% listed$provider))
    # One warning for the whole table, and it names the file.
    said <- testthat::capture_warnings(key_list())
    expect_length(said, 1L)
    expect_match(said, file, fixed = TRUE)
    # Storing again keeps the unreadable file beside the new one.
    expect_warning(expect_message(.key_settings_keep("beta", list(model = "m"), "keychain"), "unreadable"),
                   class = "scientometrics_settings_unreadable")
    expect_setequal(list.files(dirname(file)), c("providers.rds", "providers.rds.unreadable"))
    expect_identical(.key_settings_stored(), list(beta = list(model = "m")))
    # A file that is R data but not a list of providers is unreadable too.
    saveRDS(1:3, file)
    expect_warning(expect_identical(.key_settings_stored(), list()), class = "scientometrics_settings_unreadable")
  })
})

test_that("the lock of the settings is waited for, taken over when stale, and refused by class when held", {
  lock <- file.path(tempfile("locks"), "providers.rds.lock")
  dir.create(dirname(lock))
  on.exit(unlink(dirname(lock), recursive = TRUE), add = TRUE)
  dir.create(lock)
  expect_error(.key_lock(lock, wait = 0.2, stale = 30), class = "scientometrics_settings_locked")
  # A lock left by a session that ended is taken over.
  Sys.setFileTime(lock, Sys.time() - 120)
  expect_identical(.key_lock(lock, wait = 0.2, stale = 30), lock)
  expect_true(dir.exists(lock))
  with_dummy_keys({
    .key_settings_keep("alpha", list(model = "m"), "keychain")
    expect_true(.key_settings_drop("alpha"))
    expect_false(.key_settings_drop("alpha"))
    expect_false(dir.exists(paste0(.key_settings_file(), ".lock")))
  })
})

# ---- the institution cache ---------------------------------------------------------------------

empty_reply <- function(batches, mailto) lapply(batches, \(b) list(results = list()))

one_work <- function(doi) {
  list(doi = paste0("https://doi.org/", doi), authorships = list(list(
    institutions = list(list(id = "https://openalex.org/I1", display_name = "UNIV A", ror = "https://ror.org/01",
                             country_code = "FI", type = "education")),
    raw_affiliation_strings = list("Univ A, Finland"))))
}

works_reply <- function(batches, mailto) lapply(batches, \(b) list(results = lapply(b, one_work)))

test_that("two runs in the same second keep both their answers", {
  cache <- tempfile("oa")
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  local_mocked_bindings(.in_ask_openalex = empty_reply)
  suppressMessages(.in_fetch(c("10.1/a", "10.1/b"), NULL, cache))
  suppressMessages(.in_fetch(c("10.1/c", "10.1/d"), NULL, cache))
  files <- list.files(cache, all.files = TRUE, no.. = TRUE)
  expect_length(files, 2L)
  expect_true(all(grepl("^round-[0-9]{8}-[0-9]{6}-00001-[0-9]+-[0-9a-f]+\\.rds$", files)))
  # Everything asked is remembered: a third run asks nothing.
  local_mocked_bindings(.in_ask_openalex = function(batches, mailto) stop("OpenAlex was asked"))
  again <- .in_fetch(c("10.1/a", "10.1/b", "10.1/c", "10.1/d"), NULL, cache)
  expect_setequal(again$asked, c("10.1/a", "10.1/b", "10.1/c", "10.1/d"))
})

test_that("an unreadable cache file is passed over with a warning naming it, and the rest is read", {
  cache <- tempfile("oa")
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  local_mocked_bindings(.in_ask_openalex = works_reply)
  suppressMessages(.in_fetch(c("10.1/a", "10.1/b"), NULL, cache))
  cut_short <- file.path(cache, "round-20200101-000000-00001.rds")
  writeBin(as.raw(c(0x1f, 0x8b, 0x08, 0x00, 0x01)), cut_short)
  not_tables <- file.path(cache, "round-20200101-000000-00002.rds")
  saveRDS(list(asked = "10.1/a", direct = 1:3), not_tables)
  asked <- new.env()
  asked$dois <- character()
  local_mocked_bindings(.in_ask_openalex = function(batches, mailto) {
    asked$dois <- c(asked$dois, unlist(batches, use.names = FALSE))
    works_reply(batches, mailto)
  })
  warned <- NULL
  out <- withCallingHandlers(
    suppressMessages(.in_fetch(c("10.1/a", "10.1/b", "10.1/e"), NULL, cache)),
    scientometrics_cache_unreadable = \(w) {
      warned <<- w
      invokeRestart("muffleWarning")
    })
  expect_s3_class(warned, "scientometrics_cache_unreadable")
  expect_setequal(warned$files, c(cut_short, not_tables))
  expect_match(conditionMessage(warned), basename(cut_short), fixed = TRUE)
  expect_match(conditionMessage(warned), basename(not_tables), fixed = TRUE)
  # The readable file answered a and b; only e was asked for.
  expect_identical(asked$dois, "10.1/e")
  expect_setequal(out$asked, c("10.1/a", "10.1/b", "10.1/e"))
  expect_identical(sort(out$direct$doi), c("10.1/a", "10.1/b", "10.1/e"))
  # The unreadable files are left for a person to look at.
  expect_true(all(file.exists(c(cut_short, not_tables))))
})

test_that("answers that cannot be kept are said by class and still used", {
  cache <- tempfile("oa")
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  local_mocked_bindings(.in_ask_openalex = works_reply, .rds_write = function(object, file) {
    writeBin(as.raw(c(0x1f, 0x8b)), file)
    stop("the disk is full")
  })
  expect_warning(out <- suppressMessages(.in_fetch(c("10.1/a", "10.1/b"), NULL, cache)),
                 class = "scientometrics_cache_not_written")
  expect_identical(sort(out$direct$doi), c("10.1/a", "10.1/b"))
  # No part of a file is left where the next run would read it.
  expect_length(list.files(cache, all.files = TRUE, no.. = TRUE), 0L)
})

test_that("invariant: a paper in several cache files is read once, whatever the order of the files", {
  local_mocked_bindings(.in_ask_openalex = function(batches, mailto) stop("OpenAlex was asked"))
  part <- .in_tables(list(one_work("10.1/z")))
  part$asked <- "10.1/z"
  other <- .in_tables(list(one_work("10.1/y")))
  other$asked <- "10.1/y"
  parts <- list(part, part, other)
  orders <- list(c(1, 2, 3), c(1, 3, 2), c(2, 1, 3), c(2, 3, 1), c(3, 1, 2), c(3, 2, 1))
  read <- lapply(orders, \(order) {
    cache <- tempfile("oa")
    dir.create(cache)
    on.exit(unlink(cache, recursive = TRUE), add = TRUE)
    Map(\(p, name) saveRDS(p, file.path(cache, sprintf("round-20200101-000000-%05d.rds", name))), parts[order], 1:3)
    out <- .in_fetch(c("10.1/y", "10.1/z"), NULL, cache)
    # Each table as its sorted rows, so that only the content is compared.
    lapply(out, \(t) sort(if (is.data.frame(t)) do.call(paste, t) else t))
  })
  expect_true(all(vapply(read, identical, logical(1), read[[1L]])))
  expect_identical(read[[1L]]$direct, c("10.1/y I1", "10.1/z I1"))
  expect_length(read[[1L]]$known, 1L)
})

test_that("two processes asking about one paper at once write two files and count it once", {
  skip_on_cran()
  skip_on_os("windows")
  cache <- tempfile("oa")
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  # The answer takes a second, so that both processes have read the empty cache before either writes.
  local_mocked_bindings(.in_ask_openalex = function(batches, mailto) {
    Sys.sleep(1)
    works_reply(batches, mailto)
  })
  both <- parallel::mclapply(1:2, \(i) suppressMessages(.in_fetch("10.1/z", NULL, cache)), mc.cores = 2L)
  expect_true(all(vapply(both, \(out) identical(out$direct$doi, "10.1/z"), logical(1))))
  expect_length(list.files(cache, all.files = TRUE, no.. = TRUE), 2L)
  local_mocked_bindings(.in_ask_openalex = function(batches, mailto) stop("OpenAlex was asked"))
  after <- .in_fetch("10.1/z", NULL, cache)
  expect_identical(nrow(after$direct), 1L)
  expect_identical(nrow(after$known), 1L)
})
