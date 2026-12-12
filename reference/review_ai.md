# Ask a language model to judge suggested keyword merges

`review_ai()` sends the pairs of
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md),
with example titles, to a language model, which says for each pair
whether the two keywords are the `same` concept, `different` ones, or
that it is `unsure`, with a name for both, how sure it is (0 to 1) and
why. It answers, for many pairs at once, the question a person would
otherwise answer pair by pair;
[`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
then lets a person check and overrule it.

## Usage

``` r
review_ai(
  x,
  model = NULL,
  key = NULL,
  url = NULL,
  instructions = NULL,
  again = NULL,
  provider = NULL,
  verbose = FALSE
)
```

## Arguments

- x:

  A
  [`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
  result, or an earlier `review_ai()` result.

- model:

  The model's name, such as `"gpt-5-mini"`, `"claude-haiku-5-5"`,
  `"gemini-3-flash"` or `"gemma3n"`. Default `NULL`: the model
  `provider` holds; one of the two is needed.

- key:

  The API key, sent to the server of this call; it leaves this computer
  over `https://` only. Default `NULL`: the key of the service the
  request goes to, found as
  [`key_get()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  finds it (the environment variable, the key stored by
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md),
  or a hidden prompt). A stored key is sent only to the origin of its
  provider (scheme, host and port: the service's own, or the `url`
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  holds for it), so the key of one service is never sent to another, and
  a server on this computer is sent none.

- url:

  The server, for anything but OpenAI, Anthropic and Gemini, such as
  `"https://openrouter.ai/api/v1"` or `"http://localhost:11434/v1"`,
  without a user name, `?` or `#`. A bare address gets `/v1`. A server
  that is not this computer and that no provider was set up for with
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
  needs `key`. Default `NULL`: read from `model`.

- instructions:

  Anything the model should know, in plain words, such as
  `"The papers are on chatbots in education. Prefer AI to ARTIFICIAL INTELLIGENCE."`
  Default `NULL`: the model works out the field from the titles.

- again:

  Pairs the model has judged to ask about again, by verdict: one or more
  of `"same"`, `"different"` and `"unsure"`, for example
  `again = "unsure"` with a stronger `model`. Default `NULL`: only pairs
  not yet answered.

- provider:

  A provider set up with
  [`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md),
  such as `"openrouter"` or a name of your own: its key, its `url`, its
  `model` and its further settings are used, unless given here. Its key
  is sent to its own server only: a `url` given here that is another
  server is refused unless `key` is given too. Default `NULL`: the
  service is read from `model` and `url`.

- verbose:

  `TRUE` or `FALSE`: report the progress of the requests, at most once a
  tenth, with the time left. Default `FALSE`.

## Value

`x`, with the AI's answers filled in for the pairs asked: `ai_verdict`
(`same`, `different`, `unsure` or `failed`), `ai_name` (the name for
both, for `same` only), `ai_confidence`, `ai_reason` and `ai_model`, and
`decision` as above. Read them with `as.data.frame(x)`;
`keyword_clean(data, replace = x)` applies the accepted pairs as they
are, and
[`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
lets a person overrule them.

Raises `scientometrics_bad_input` when `x` is not a
[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
result, without a `model` (given or held by `provider`), and for a
`key`, `url`, `instructions` or `again` outside the values above;
`scientometrics_no_key` when no key is found for the service;
`scientometrics_untrusted_endpoint` (also a `scientometrics_no_key`)
when no key was set up for the server, or `provider` is named for a
server that is not its own; `scientometrics_insecure_endpoint` (also a
`scientometrics_bad_input`) when a key would leave this computer without
`https://`; `scientometrics_missing_package` without httr2 or jsonlite;
and `scientometrics_ai_failed` when the first request fails (a wrong
key, model or server, or a server that redirects elsewhere: a redirect
is not followed). A later failure, or stopping the run, warns
`scientometrics_ai_failed` and keeps the answers so far; so does a run
that leaves pairs `failed`.

## Details

The model is told to work out the research field from the titles, to
call two keywords the same when a researcher counting topics would count
them once (spelling, British and American spelling, singular and plural,
word order, an acronym and its long form, hyphens or spaces), and
different when one is broader, narrower, related, a part or an
application of the other. It is asked at temperature 0 (without a
temperature, for a model that refuses one), 20 pairs a request, or 5 to
a server on this computer (`localhost`), since small local models lose
track in long lists. A pair's `decision` is `accept` when the model said
`same` and was at least 0.8 sure, `reject` when it said `different` and
was at least 0.8 sure, and `check` otherwise. A pair whose answer cannot
be read is asked once more in the same run, then marked `failed`;
calling `review_ai()` on its result asks again about the pairs not yet
answered, so an interrupted or failed run continues where it stopped. In
an interactive session it says how many requests and about how many
tokens it will send, and asks first.

It works with any OpenAI-compatible server (OpenAI, Google Gemini,
OpenRouter, Groq, Mistral, a local Ollama or LM Studio) and with
Anthropic. Without a `url`, a `model` starting with `claude` goes to
Anthropic, one starting with `gemini` to Google's Gemini API, anything
else to OpenAI. Gemma 3n runs locally through Ollama:
`model = "gemma3n", url = "http://localhost:11434/v1"`.

## See also

[`review_suggest()`](https://pak.dynasite.org/scientometrics/reference/review_suggest.md)
for the pairs;
[`review_write()`](https://pak.dynasite.org/scientometrics/reference/review_write.md)
to check the answers;
[`key_set()`](https://pak.dynasite.org/scientometrics/reference/key_list.md)
to store a key.

## Examples

``` r
papers <- data_tidy(data.frame(
  title = c("Coaching for behavior change", "Behaviour change at work", "Networks at school"),
  keywords = c("BEHAVIOR CHANGE; SOCIAL NETWORK; NLP", "BEHAVIOUR CHANGE; SOCIAL NETWORKING",
               "SOCIAL NETWORK; NATURAL LANGUAGE PROCESSING"),
  year = 2021:2023
))
merges <- review_suggest(papers, meaning = FALSE)
merges
#> 3 possible merges in DE (spelling 1, word ending 1, acronym 1)
#> AI: not asked yet
#> 
#>  pair keyword                     variant           found_by   
#>  1    SOCIAL NETWORK              SOCIAL NETWORKING word ending
#>  2    BEHAVIOR CHANGE             BEHAVIOUR CHANGE  spelling   
#>  3    NATURAL LANGUAGE PROCESSING NLP               acronym    
# A language model is asked only with a key (key_set()) or a local server.
# \donttest{
if (interactive()) {
merges <- review_ai(merges, model = "gpt-5-mini")
merges <- review_ai(merges, model = "claude-haiku-5-5",
                 instructions = "The papers are on behaviour change.")
merges <- review_ai(merges, model = "gemma3n", url = "http://localhost:11434/v1")
merges <- review_ai(merges, model = "claude-sonnet-5-5", again = "unsure")
as.data.frame(merges)
}
# }
```
