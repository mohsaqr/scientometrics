# Store, find, list and remove the API keys of web services

`key_set()`, `key_get()`, `key_list()` and `key_remove()` are the one
way the package handles the keys of the services it can call (OpenAI,
Anthropic, Gemini, OpenRouter, OpenAlex or any other), and the server
and model that go with each:

- `key_set()` takes a key and stores it, with the server (`url`), the
  `model` and any further setting that go with it. Without a `key` it
  asks for it at a hidden prompt, so the key is never on the screen nor
  in the history of the session.

- `key_get()` finds the key of a provider. Every function of the package
  that needs a key finds it this way.

- `key_list()` lists the providers and where the key of each comes from,
  without showing any.

- `key_remove()` forgets a key and its settings: from the session, the
  keychain and the file of settings. A key set in the environment is not
  the package's to remove, and a message says so.

## Usage

``` r
key_set(
  provider = NULL,
  key = NULL,
  url = NULL,
  model = NULL,
  ...,
  store = c("keychain", "session"),
  file = NULL
)

key_get(provider, ask = interactive())

key_list()

key_remove(provider)

# S3 method for class 'scientometrics_key'
print(x, ...)

# S3 method for class 'scientometrics_key'
format(x, ...)
```

## Arguments

- provider:

  The service the key is for, one name of letters, digits, `-` and `_`
  that starts with a letter, read in lower case: `"openai"`,
  `"anthropic"`, `"gemini"`, `"openrouter"`, `"openalex"`, or any other.

- key:

  The key, one string without spaces. Default `NULL`: asked for at a
  hidden prompt (in an interactive session), which keeps it out of the
  script and of the history. Settings given without a key keep the key
  already there.

- url:

  The server the key is for, a web address such as
  `"https://openrouter.ai/api/v1"` or `"http://localhost:11434/v1"`,
  without a user name, `?` or `#`. It must start with `https://` unless
  the server is this computer, a numeric address or a `.local` name.
  Default `NULL`: the provider's own. The key of the provider is sent to
  this server and to the provider's own, and to no other. A server on
  this computer takes no key, and none is asked for.

- model:

  The model to use with this provider, one string, such as
  `"gpt-5-mini"`. Default `NULL`: named in each call.

- ...:

  In `key_set()`, further settings sent with every request to this
  provider, each named and of one value, such as `max_tokens = 2000`. A
  setting given later replaces the one of its name; the others stay. In
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`format()`](https://rdrr.io/r/base/format.html), not used.

- store:

  Where the key is kept: `"keychain"` (default), the system keychain,
  for this and later sessions; or `"session"`, this session only. The
  settings go with it: beside the key for the session, or in the file of
  the configuration folder.

- file:

  In `key_set()`, a file of settings such as an API provider hands out:
  its first lines are `---`, then one `name: value` per line (`api_key`,
  `base_url`, `model`, `key_name`), then `---`. Its key, server and
  model are stored as if given as `key`, `url` and `model`, and its
  `key_name` is the provider when `provider` is not given. An argument
  given in the call is used before the file's. Default `NULL`: no file.

- ask:

  `TRUE` or `FALSE`: ask for the key at a hidden prompt when none is
  found. Default
  [`interactive()`](https://rdrr.io/r/base/interactive.html).

- x:

  A key, as `key_get()` returns it.

## Value

`key_set()` and `key_remove()` return, invisibly, the table of
`key_list()`, and say in a message what they did. `key_get()` returns
the key: a string of class `c("scientometrics_key", "character")`, with
the attributes `provider` and `source`, that prints without its value.
`key_list()` returns a base `data.frame`, one row per provider known by
name or given a key or settings: `provider`, `variable` (the environment
variable read for it), `source` (`"environment"`, `"session"`,
`"keychain"` or `"none"`), `url` and `model` (`NA` when not set).
[`format()`](https://rdrr.io/r/base/format.html) of a key returns one
string naming its provider, its length and where it came from, never its
value; [`print()`](https://rdrr.io/r/base/print.html) writes that string
and returns the key invisibly.

Raises `scientometrics_bad_input` for a bad `provider`, `key`, `url`,
`model`, setting in `...` or `ask`, when `key_set()` is given no key,
finds none and is not in an interactive session to ask for one, and when
the prompt is left empty; `scientometrics_no_key` when `key_get()` finds
no key and may not ask; `scientometrics_missing_package` when
`store = "keychain"` and keyring is not installed;
`scientometrics_insecure_endpoint` (also a `scientometrics_bad_input`)
for a `url` on another computer that does not start with `https://`;
`scientometrics_not_written` when the file of settings cannot be
written, and `scientometrics_settings_locked` when another session holds
it for more than ten seconds. A `store` outside the two is refused with
`scientometrics_bad_input`. Warns `scientometrics_keychain` when the
keychain cannot be read, and `scientometrics_settings_unreadable` when
the file of settings cannot.

## Details

A key is looked for in this order, and the first found is used:

1.  the `key` argument of the function that needs it;

2.  the environment variable of the provider (`OPENAI_API_KEY`,
    `ANTHROPIC_API_KEY`, `GEMINI_API_KEY` or `GOOGLE_API_KEY`,
    `OPENROUTER_API_KEY`, `OPENALEX_API_KEY`; for another provider its
    name in capitals followed by `_API_KEY`), as set in `.Renviron` or
    by the system;

3.  the key given earlier in this session;

4.  the system keychain (the Keychain of macOS, the Credential Store of
    Windows, the Secret Service of Linux), where `key_set()` stores it
    through the keyring package;

5.  in an interactive session, a hidden prompt. A key given there is
    kept for the session and not stored: `key_set()` stores.

The keychain is read once in a session. A key is never printed (a key
prints as its provider, its length and its source), never written to a
file by the package, and never placed in
[`options()`](https://rdrr.io/r/base/options.html). The settings (`url`,
`model` and those of `...`) are not secrets: given with
`store = "keychain"` they are written to one file, `providers.rds`, in
the configuration folder of the package
(`tools::R_user_dir("scientometrics", "config")`). The file is written
whole or not at all (to a file of its own, then renamed), and one
session at a time, so that two sessions storing settings both keep
theirs. A file that cannot be read is said in a warning
(`scientometrics_settings_unreadable`) and kept, with `.unreadable`
after its name, when the settings are next stored.

A stored key is sent to one place only: the origin of its provider,
which is the scheme, the host and the port together. For OpenAI
(`https://api.openai.com`), Anthropic (`https://api.anthropic.com`),
Gemini (`https://generativelanguage.googleapis.com`), OpenRouter
(`https://openrouter.ai`), Groq (`https://api.groq.com`), Mistral
(`https://api.mistral.ai`) and OpenAlex (`https://api.openalex.org`) the
package knows it; for any other server it is the `url` given to
`key_set()` with the key. A name is never guessed from an address: a
server no key was set up for is refused
(`scientometrics_untrusted_endpoint`) until `key_set()` names it or a
`key` is given in the call, and so is a `provider` named for a server
that is not its own. A key leaves this computer over `https://` only
(`scientometrics_insecure_endpoint` otherwise). A server on this
computer (`localhost`, `127.0.0.1`), or one named by a numeric address
or a `.local` name, is sent no stored key and needs none.

## See also

[`gender_infer()`](https://pak.dynasite.org/scientometrics/reference/gender_infer.md),
[`reference_resolve()`](https://pak.dynasite.org/scientometrics/reference/reference_resolve.md),
[`review_ai()`](https://pak.dynasite.org/scientometrics/reference/review_ai.md)

## Examples

``` r
key_list()
#>     provider           variable   source  url model
#> 1     openai     OPENAI_API_KEY     none <NA>  <NA>
#> 2  anthropic  ANTHROPIC_API_KEY     none <NA>  <NA>
#> 3     gemini     GEMINI_API_KEY     none <NA>  <NA>
#> 4 openrouter OPENROUTER_API_KEY     none <NA>  <NA>
#> 5   openalex   OPENALEX_API_KEY keychain <NA>  <NA>
# \donttest{
# Stores keys: run it yourself, in an interactive session.
if (interactive()) {
key_set("openai")                 # asks for the key, stores it in the keychain
key_set("gemini", store = "session")
key_set("openrouter", url = "https://openrouter.ai/api/v1", model = "openai/gpt-5-mini")
key_set("ollama", url = "http://localhost:11434/v1", model = "gemma3n")   # no key asked
key_set(file = "carmnote.md")    # key, server and model from a file of settings
key_get("openai")
key_remove("openai")
}
# }
```
