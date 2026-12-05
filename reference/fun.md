# fun(): what can be done with a result

A helper for the time being, which will be removed in a later version.
`fun(x)` prints, for any result of the package, the tables it holds and
the figures that apply to it, each with the call that gives it, written
with the name of your object so that it can be copied and run. `fun()`
alone lists the subjects and their analyses.

## Usage

``` r
fun(x)
```

## Arguments

- x:

  A result of the package: of a subject such as
  [`authors()`](https://pak.dynasite.org/scientometrics/reference/authors.md),
  of an analysis such as
  [`keyword_trends()`](https://pak.dynasite.org/scientometrics/reference/keyword_trends.md),
  or of
  [`networks()`](https://pak.dynasite.org/scientometrics/reference/networks.md).
  Without it, the subjects are listed.

## Value

A data frame, invisibly, with one row per thing that can be done: `does`
(a table, an indicator or a figure) and `call` (the call that gives it).
Without `x`: `subject`, `analysis`, `run_by` and `call`. Raises
`scientometrics_bad_input` when `x` is not a result of the package.

## See also

[`get_results()`](https://pak.dynasite.org/scientometrics/reference/get_results.md)
for the tables.

## Examples

``` r
papers <- data.frame(
  PY = rep(2018:2022, each = 4),
  AU = rep(c("KIM J; LEE A", "LEE A", "CHO M; KIM J", "PARK S"), 5),
  DE = c("MOOC", "MOOC", "MOOC", "MOOC", "AI; MOOC", "MOOC", "MOOC", "LMS",
         "AI; MOOC", "AI", "MOOC", "LMS", "AI", "AI; MOOC", "AI", "LMS",
         "AI", "AI", "AI", "AI; LMS")
)
topics <- keyword_trends(papers, n = 3)
fun(topics)
#> table "trends"        get_results(topics)
#> table "tests"         get_results(topics, analysis = "tests")
#> its figure            plot(topics)
#> figure: lines         figure_lines(topics)
#> figure: bands         figure_bands(topics)
#> figure: highlight     figure_highlight(topics)
#> figure: panels        figure_panels(topics)
#> figure: bubble        figure_bubble(topics)
#> figure: index         figure_index(topics)
#> figure: distribution  figure_distribution(topics)
#> figure: citations     figure_citations(topics)
found <- keywords(papers)
fun(found)
#> descriptives: table "entries"  get_results(found, analysis = "descriptives")
#> trends: table "trends"         get_results(found, analysis = "trends")
#> trends: table "tests"          get_results(found, analysis = "trends", table = "tests")
#> Figures: keywords(data, plot = TRUE), or the function of one analysis and fun() of its result
fun()
#> authors(data)
#>   core: descriptives, trends, production, hindex
#>   all adds: positions, dominance, distribution, concentration, thresholds, combinations, timing, mobility
#> authorship(data)
#>   core: trends, collaboration, turnover
#>   all adds: lotka, survival, joiners, order
#> keywords(data)
#>   core: descriptives, trends
#>   all adds: distribution, concentration, thresholds, combinations, timing
#> vocabulary(data)
#>   core: trends
#> themes(data)
#>   core: map
#>   all adds: structure, evolution
#> references(data)
#>   core: ranking, age, years
#>   all adds: bursts, concentration, survival, trajectories, turnover, periods
#> citations(data)
#>   core: ranking, distribution
#>   all adds: percentiles, normalised, disruption, local
#> sources(data)
#>   core: descriptives, trends, bradford
#>   all adds: hindex, distribution, concentration, thresholds, timing
#> countries(data)
#>   core: descriptives, trends, collaboration
#>   all adds: distribution, concentration, thresholds, combinations, timing
#> institutions(data)
#>   core: descriptives, trends
#>   all adds: distribution, concentration, thresholds, combinations, timing
#> field(data)
#>   core: descriptives, production, growth, trends
#>   all adds: lifecycle
#> 
#> One analysis: authors(data, analysis = "trends") or author_trends(data). Figures: plot = TRUE.
```
