# On CRAN only the tests of the statistics run, to keep the check within its time; this file runs in CI.
skip_on_cran()

# Every key here is a made-up string; the keychain is keyring's environment
# backend, which lives in this process and touches no system keychain.
with_test_keychain <- function(code) {
  old <- options(keyring_backend = "env")
  # The settings go to a folder of the test, not to the user's configuration.
  folder <- Sys.getenv("R_USER_CONFIG_DIR", unset = NA)
  Sys.setenv(R_USER_CONFIG_DIR = tempfile("config"))
  rm(list = ls(.key_settings_session), envir = .key_settings_session)
  variables <- c("OPENAI_API_KEY", "ANTHROPIC_API_KEY", "GEMINI_API_KEY", "GOOGLE_API_KEY", "OPENROUTER_API_KEY",
                 "OPENALEX_API_KEY", "GROQ_API_KEY")
  kept <- Sys.getenv(variables, unset = NA)
  Sys.unsetenv(variables)
  on.exit({
    options(old)
    rm(list = ls(.key_session), envir = .key_session)
    rm(list = ls(.key_settings_session), envir = .key_settings_session)
    unlink(Sys.getenv("R_USER_CONFIG_DIR"), recursive = TRUE)
    if (is.na(folder)) Sys.unsetenv("R_USER_CONFIG_DIR") else Sys.setenv(R_USER_CONFIG_DIR = folder)
    if (any(!is.na(kept))) do.call(Sys.setenv, as.list(kept[!is.na(kept)]))
  }, add = TRUE)
  rm(list = ls(.key_session), envir = .key_session)
  force(code)
}
hush <- function(expr) suppressMessages(expr)

test_that("a key is found in the order: environment, session, keychain", {
  skip_if_not_installed("keyring")
  with_test_keychain({
    expect_error(key_get("openai", ask = FALSE), class = "scientometrics_no_key")
    hush(key_set("openai", "made-up-chain"))
    expect_identical(as.character(key_get("openai", ask = FALSE)), "made-up-chain")
    # The stored key outlives the session's memory of it.
    rm(list = ls(.key_session), envir = .key_session)
    found <- key_get("openai", ask = FALSE)
    expect_identical(c(as.character(found), attr(found, "source")), c("made-up-chain", "keychain"))
    # The environment variable comes first.
    Sys.setenv(OPENAI_API_KEY = "made-up-environment")
    expect_identical(as.character(key_get("openai", ask = FALSE)), "made-up-environment")
    Sys.unsetenv("OPENAI_API_KEY")
    hush(key_remove("openai"))
    expect_error(key_get("openai", ask = FALSE), class = "scientometrics_no_key")
  })
})

test_that("a key for the session is not stored, and a stored one is removed", {
  skip_if_not_installed("keyring")
  with_test_keychain({
    expect_message(key_set("gemini", "made-up-session", store = "session"), "for this session only")
    expect_false("gemini" %in% .key_chain_names())
    expect_identical(as.character(key_get("gemini", ask = FALSE)), "made-up-session")
    expect_message(key_set("anthropic", "made-up-stored"), "system keychain")
    expect_true("anthropic" %in% .key_chain_names())
    expect_message(key_remove("anthropic"), "removed from the system keychain")
    expect_false("anthropic" %in% .key_chain_names())
    expect_message(key_remove("anthropic"), "nothing to remove")
    hush(key_remove("gemini"))
  })
})

test_that("key_list() says where each key comes from and shows none", {
  skip_if_not_installed("keyring")
  with_test_keychain({
    hush(key_set("openai", "made-up-one"))
    hush(key_set("groq", "made-up-two", store = "session"))
    Sys.setenv(OPENALEX_API_KEY = "made-up-three")
    listed <- key_list()
    expect_named(listed, c("provider", "variable", "source", "url", "model"))
    source_of <- stats::setNames(listed$source, listed$provider)
    expect_identical(unname(source_of[c("openai", "groq", "openalex", "anthropic")]),
                     c("keychain", "session", "environment", "none"))
    expect_identical(listed$variable[listed$provider == "groq"], "GROQ_API_KEY")
    expect_false(any(grepl("made-up", unlist(listed))))
    # A key prints as what it is, not as its value.
    shown <- utils::capture.output(print(key_get("openai", ask = FALSE)))
    expect_identical(shown, "<openai key, 11 characters, from the keychain>")
    hush(key_remove("openai"))
    hush(key_remove("groq"))
  })
})

test_that("bad providers, keys and stores are refused", {
  skip_if_not_installed("keyring")
  expect_error(key_set("two words", "x"), class = "scientometrics_bad_input")
  expect_error(key_set("openai", "has a space"), class = "scientometrics_bad_input")
  expect_error(key_set("openai", c("a", "b")), class = "scientometrics_bad_input")
  expect_error(key_set("openai", "x", store = "file"))
  expect_error(key_get("openai", ask = NA), class = "scientometrics_bad_input")
  expect_error(key_remove(1), class = "scientometrics_bad_input")
})

test_that("the key of one service is never sent to another", {
  expect_identical(.key_provider_of("https://api.openai.com/v1/chat/completions"), "openai")
  expect_identical(.key_provider_of("https://api.anthropic.com/v1/messages"), "anthropic")
  expect_identical(.key_provider_of("https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"), "gemini")
  expect_identical(.key_provider_of("https://openrouter.ai/api/v1/chat/completions"), "openrouter")
  expect_identical(.key_provider_of("https://api.groq.com/openai/v1/chat/completions"), "groq")
  # A server on this computer has no provider and is sent no key.
  expect_null(.key_provider_of("http://localhost:11434/v1/chat/completions"))
  expect_null(.key_provider_of("http://127.0.0.1:1234/v1/chat/completions"))
  expect_identical(.key_for(NULL), "")
  with_test_keychain({
    Sys.setenv(OPENAI_API_KEY = "made-up-openai")
    # A request to another service does not take the OpenAI key.
    expect_error(.key_for(.key_provider_of("https://api.groq.com/openai/v1")), class = "scientometrics_no_key")
    expect_identical(.key_for("groq", "made-up-given"), "made-up-given")
  })
})

test_that("key_set() keeps the server, the model and further settings with the key", {
  skip_if_not_installed("keyring")
  with_test_keychain({
    expect_message(key_set("openrouter", "made-up-router", url = "https://openrouter.ai/api/v1",
                           model = "openai/gpt-5-mini", max_tokens = 2000), "max_tokens = 2000")
    row <- subset(key_list(), provider == "openrouter")
    expect_identical(c(row$source, row$url, row$model), c("keychain", "https://openrouter.ai/api/v1", "openai/gpt-5-mini"))
    # Stored: a new session finds them again.
    rm(list = ls(.key_settings_session), envir = .key_settings_session)
    expect_identical(.key_settings("openrouter"),
                     list(url = "https://openrouter.ai/api/v1", model = "openai/gpt-5-mini", max_tokens = 2000))
    # A setting given later replaces the one of its name; the key and the others stay.
    expect_message(key_set("openrouter", model = "another/model"), "the key is left as it is")
    expect_identical(.key_settings("openrouter")$model, "another/model")
    expect_identical(.key_settings("openrouter")$max_tokens, 2000)
    expect_identical(as.character(key_get("openrouter", ask = FALSE)), "made-up-router")
    # A server on this computer is set up without a key, and none is asked for.
    expect_message(key_set("ollama", url = "http://localhost:11434/v1", model = "gemma3n", store = "session"),
                   "not needed")
    expect_identical(subset(key_list(), provider == "ollama")$source, "none")
    # Session settings are not written to the file.
    expect_null(.key_settings_stored()$ollama)
    expect_message(key_remove("openrouter"), "its settings are removed")
    expect_false("openrouter" %in% key_list()$provider && !is.na(subset(key_list(), provider == "openrouter")$url))
    expect_error(key_set("openai", "k", url = "not an address"), class = "scientometrics_bad_input")
    expect_error(key_set("openai", "k", 5), class = "scientometrics_bad_input")
    expect_error(key_set("openai", "k", bad = c(1, 2)), class = "scientometrics_bad_input")
  })
})

test_that("a provider is one name in any capitals, and each has its own variable", {
  with_test_keychain({
    hush(key_set("OpenRouter", "made-up-mixed", store = "session"))
    expect_identical(as.character(key_get("openrouter", ask = FALSE)), "made-up-mixed")
    expect_identical(.key_variables("my-llm"), "MY_LLM_API_KEY")
    # Gemini reads GOOGLE_API_KEY when GEMINI_API_KEY is not set.
    Sys.setenv(GOOGLE_API_KEY = "made-up-google")
    found <- key_get("gemini", ask = FALSE)
    expect_identical(format(found), "<gemini key, 14 characters, from the environment (GOOGLE_API_KEY)>")
    Sys.unsetenv("GOOGLE_API_KEY")
    hush(key_remove("openrouter"))
  })
})

test_that("a key never appears in what key_list() or print() show, whatever the source", {
  with_test_keychain({
    hush(key_set("groq", "made-up-secret-value", store = "session"))
    Sys.setenv(OPENAI_API_KEY = "made-up-other-secret")
    shown <- c(unlist(key_list()), utils::capture.output(print(key_get("groq", ask = FALSE))),
               utils::capture.output(print(key_get("openai", ask = FALSE))))
    expect_false(any(grepl("secret", shown, fixed = TRUE)))
    # Removing a key the package did not store changes nothing in the environment.
    said <- testthat::capture_messages(key_remove("openai"))
    expect_match(said, "still set in the environment", all = FALSE)
    expect_identical(Sys.getenv("OPENAI_API_KEY"), "made-up-other-secret")
    Sys.unsetenv("OPENAI_API_KEY")
    hush(key_remove("groq"))
  })
})

test_that("key_set() with nothing to store, outside an interactive session, is refused by class", {
  skip_if(interactive())
  with_test_keychain({
    expect_error(key_set("openai", store = "session"), class = "scientometrics_bad_input")
    expect_error(key_set("openai", "k", model = c("a", "b"), store = "session"), class = "scientometrics_bad_input")
  })
})

test_that("key_set(file =) stores the key, server and model of a file of settings", {
  skip_if_not_installed("keyring")
  settings <- tempfile(fileext = ".md")
  on.exit(unlink(settings), add = TRUE)
  writeLines(c("---", "format: \"filex-api-settings/1\"", "type: \"openai\"",
               "base_url: \"https://api.example.org/v1\"", "api_key: \"made-up-file-key\"",
               "model: \"gpt-oss-120b\"", "models: [\"gpt-oss-120b\",\"qwen\"]",
               "auth: {header: \"Authorization\", scheme: \"Bearer\"}", "endpoints:",
               "  chat_completions: \"https://api.example.org/v1/chat/completions\"",
               "key_name: \"CarmNote\"", "expires: null", "---", "", "# Notes", "api_key: not-this-one"), settings)
  with_test_keychain({
    hush(key_set(file = settings, store = "session"))
    found <- key_get("carmnote", ask = FALSE)
    expect_identical(as.character(found), "made-up-file-key")
    listed <- subset(key_list(), provider == "carmnote")
    expect_identical(c(listed$url, listed$model, listed$source), c("https://api.example.org/v1", "gpt-oss-120b", "session"))
    # An argument given in the call comes before the file's, and the provider can be named.
    hush(key_set("other", model = "qwen", file = settings, store = "session"))
    listed <- subset(key_list(), provider == "other")
    expect_identical(c(listed$url, listed$model), c("https://api.example.org/v1", "qwen"))
    # The key goes to the file's server and to no other.
    route <- .ai_route(provider = "carmnote")
    expect_identical(c(route$url, as.character(route$key)),
                     c("https://api.example.org/v1/chat/completions", "made-up-file-key"))
  })
})

test_that("key_set(file =) refuses a missing file, one without settings and one without a key, by class", {
  with_test_keychain({
    expect_error(key_set(file = tempfile()), class = "scientometrics_bad_input")
    plain <- tempfile(fileext = ".md")
    no_key <- tempfile(fileext = ".md")
    on.exit(unlink(c(plain, no_key)), add = TRUE)
    writeLines(c("# Notes", "api_key: \"made-up\""), plain)
    writeLines(c("---", "base_url: \"https://api.example.org/v1\"", "key_name: \"x\"", "---"), no_key)
    expect_error(key_set(file = plain, store = "session"), class = "scientometrics_bad_input")
    expect_error(key_set(file = no_key, store = "session"), class = "scientometrics_bad_input")
    expect_error(key_set(store = "session"), class = "scientometrics_bad_input")
  })
})
