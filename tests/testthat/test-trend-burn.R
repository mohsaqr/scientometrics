# An early leader disappears before a smaller, later group starts publishing.
trend_windows <- function() {
  years <- rep(2010:2021, c(20, 20, rep(2, 10)))
  entry <- ifelse(years < 2012, "Earlier", "Later")
  data.frame(PY = years, AU = entry, DE = entry, ID = entry, SO = entry, DT = entry,
             AU_CO = entry, AU1_CO = entry, AU_UN = entry, TC = years - 2000)
}

test_that("trend and timing estimates rank only entries in the reporting period", {
  d <- trend_windows()
  # Each subject has its own public signature and column mapping.
  for (fn in list(author_trends, keyword_trends, source_trends, type_trends, country_trends,
                  institution_trends, author_timing, keyword_timing, source_timing, type_timing,
                  country_timing, institution_timing)) {
    a <- suppressMessages(fn(d, n = 1, burn_in = "10%"))
    b <- suppressMessages(fn(d, n = 1, span = c(2012, 2021)))
    expect_equal(as.data.frame(a), as.data.frame(b))
    expect_equal(a$burn_in$first_year, 2012)
    expect_equal(a[[2L]], b[[2L]])
    expect_false("burn_in" %in% names(b))
  }
  expect_equal(keyword_trends(d, plus = TRUE, burn_in = "mid")$trends$year, 2016:2021)
  expect_equal(keyword_trends(d, 1, "PY", NULL, ";", NULL, NULL, 0.95, "none", TRUE,
                              NULL, FALSE, FALSE, "mid")$trends$year, 2016:2021)
  expect_equal(author_trends(d, year = "TC", burn_in = 5)$trends$year, 15:21)
  k <- keywords(d, analysis = "trends", span = c(2011, 2021), drop = c(2013, 2017), burn_in = 2)
  expect_equal(k$trends$year, c(2014:2016, 2018:2021))
  expect_equal(k$tests$first_year, 2014)
  expect_error(keyword_trends(d, burn_in = "100%"), "burn_in")
  expect_error(type_timing(d, burn_in = -1), "burn_in")
})

test_that("authorship and vocabulary retain earlier evidence but report later cohorts", {
  d <- data.frame(PY = 2010:2021, AU = "Lee;Kim", DE = "A;B")
  d$AU[2] <- "Lee;Kim;C"
  d$DE[2] <- "A;B;C"
  d$AU[7] <- "Lee;Kim;D"
  d$DE[7] <- "A;B;D"
  a <- authorship_trends(d, burn_in = "mid", period = 3)
  v <- vocabulary_trends(d, burn_in = "mid")
  for (x in list(a,v)) {
    expect_equal(unique(x$years$year), 2016:2021)
    expect_equal(get_results(x, table = "burn_in")$first_year, 2016)
  }
  newcomers <- get_results(a, table = "years", measure = "first_time_authors")
  expect_equal(newcomers$value[1], 100/3)
  new_terms <- get_results(v, table = "years", measure = "new_keywords")
  expect_equal(new_terms$value[1], 100/3)
  expect_equal(v$survival$keywords_at_risk[1], 1)
  expect_equal(a$cohorts$entered, 2016)
  expect_equal(a$authors$first_year[a$authors$author == "Lee"], 2010)
  expect_error(vocabulary_trends(d, burn_in = 9), "four years")
  expect_error(authorship_trends(d, burn_in = 9), "four years")
  expect_equal(suppressMessages(authorship_survival(d, burn_in = "mid")),
               suppressMessages(authorship_survival(d, burn_in = 6)))
  expect_equal(suppressMessages(authorship_joiners(d, burn_in = "10%")),
               suppressMessages(authorship_joiners(d, burn_in = 2)))
})

test_that("growth sensitivity and compact tables need no manual assembly", {
  rates <- field_sensitivity(learning_analytics)
  expect_s3_class(rates, "scientometrics_result")
  expect_s3_class(plot(rates), "ggplot")
  rates <- get_results(rates, table = "sensitivity")
  expect_s3_class(rates, "data.frame")
  expect_equal(rates$first_year, c(2010, 2012, 2015, 2018))
  expect_equal(round(rates$growth_percent_per_year, 2), c(16.35, 13.59, 9.80, 8.20))
  d <- trend_windows()
  custom <- field_sensitivity(d, burn_in = c("0%", "10%", "mid"), drop_last = TRUE, drop = 2014)
  custom <- get_results(custom)
  expect_equal(custom$first_year, c(2010, 2011, 2016))
  expect_error(field_sensitivity(d, burn_in = 10), "three years")
  t <- type_trends(d, burn_in = 2)
  recent <- get_results(t, table = "trends", columns = c("papers", "year"), span = c(2020, 2021))
  expect_s3_class(recent, "scientometrics_table")
  expect_named(recent, c("papers", "year"))
  expect_equal(recent$year, 2020:2021)
  expect_error(get_results(t, type = "all", span = c(2019, 2021)), "one table")
  expect_error(get_results(t, table = "trends", columns = "absent"), "columns")
  expect_error(get_results(t, table = "trends", span = 0), "span")
  expect_equal(nrow(get_results(t, table = "trends")), 10)
})

test_that("the Learning Analytics example uses public verbs and accessors", {
  path <- testthat::test_path("..", "..", "vignettes", "learning-analytics.Rmd")
  skip_if_not(file.exists(path), "vignette source unavailable in installed tests")
  lines <- readLines(path, warn = FALSE)
  # Exclude the knitr setup chunk. Check the actual R expressions so prose,
  # literal strings and Markdown links cannot trigger false positives.
  chunks <- cumsum(startsWith(lines, "```"))
  code <- lines[chunks > 2L & chunks %% 2L == 1L & !startsWith(lines, "```")]
  calls <- all.names(parse(text = code), functions = TRUE, unique = TRUE)
  forbidden <- c("$", "[", "[[", "order", "function", "do.call", "lapply", "rbind", "kable")
  expect_equal(intersect(calls, forbidden), character())
  expect_true(all(c("field_sensitivity", "type_trends", "get_results") %in% calls))
})

test_that("HTML labels wrap at spaces while column names stay intact", {
  skip_if_not_installed("knitr")
  rates <- field_sensitivity(learning_analytics)
  html <- knitr::knit_print(rates)
  expect_match(html, "First year", fixed = TRUE)
  expect_match(html, "CAGR", fixed = TRUE)
  expect_true("first_year" %in% names(get_results(rates)))
})

test_that("a gap breaks multi-entry trend lines and centred averages", {
  x <- type_trends(learning_analytics, burn_in = 5, drop = 2019)
  raw <- plot(x, measure = "percent")
  lines <- ggplot2::layer_data(raw, 1)
  expect_length(unique(lines$group), 6L)
  smooth <- plot(x, measure = "percent", rolling = 3)
  rows <- smooth$data
  expect_true(all(is.na(rows$papers[rows$year %in% c(2018, 2020)])))
  expect_true(all(is.finite(rows$papers[rows$year %in% c(2017, 2021)])))
  expect_true(all(is.na(x$tests$serial_p)))
})

test_that("a hard exclusion invalidates fixed authorship windows that cross it", {
  a <- authorship_trends(computational_thinking, burn_in = 5, drop = c(2016, 2026), period = 3, window = 1)
  annual <- get_results(a, table = "years", measure = "one_paper_authors")
  expect_equal(annual$year[is.na(annual$value)], 2017:2018)
  flow <- get_results(a, table = "years", measure = "continuants")
  expect_equal(flow$year[is.na(flow$value)], c(2015, 2017, 2025))
  expect_true(is.finite(flow$value[flow$year == 2012]))
})

test_that("fields available only during burn-in cannot generate current indicators", {
  d <- data.frame(PY = 2010:2021, DE = c("A", "B", rep(" ; ", 10)), AU = c("Lee", "Kim", rep("", 10)),
                  funding_details = c("Grant", rep("", 11)), open_access = c("gold", rep("", 11)))
  expect_silent(x <- field_trends(d, burn_in = 2))
  expect_identical(x$status$indicator, "papers")
  expect_error(suppressMessages(authorship_trends(d, burn_in = 2)), "reporting years")
  expect_error(vocabulary_trends(d, burn_in = 2), "no paper")
})

test_that("Sen slopes and multiple testing agree with independent calculations", {
  x <- type_trends(learning_analytics, burn_in = 5, adjust = "BH")
  raw <- subset(learning_analytics, year >= 2015)
  shares <- 100 * prop.table(table(raw$year, raw$type), margin = 1)
  years <- as.numeric(rownames(shares))
  pairs <- utils::combn(seq_along(years), 2)
  slopes <- apply(shares, 2, function(values) {
    stats::median((values[pairs[2, ]] - values[pairs[1, ]]) / (years[pairs[2, ]] - years[pairs[1, ]]))
  })
  p <- apply(shares, 2, function(values) stats::cor.test(years, values, method = "kendall", exact = TRUE)$p.value)
  expect_equal(x$tests$slope, unname(slopes[x$tests$name]))
  expect_equal(x$tests$p_adjusted, unname(stats::p.adjust(p, "BH")[x$tests$name]))
})

test_that("first observations can be audited against raw names before the cutoff", {
  d <- computational_thinking
  entering <- function(cells) {
    entries <- function(selection) unique(tolower(trimws(unlist(strsplit(cells[selection], ";", fixed = TRUE)))))
    length(setdiff(entries(d$year == 2013), entries(d$year < 2013)))
  }
  authors <- authorship_trends(d, drop = 2026, burn_in = 5)
  vocabulary <- vocabulary_trends(d, drop = 2026, burn_in = 5)
  a <- get_results(authors, table = "years", measure = "first_time_authors")
  k <- get_results(vocabulary, table = "years", measure = "new_keywords")
  expect_equal(a$count[a$year == 2013], entering(d$authors))
  expect_equal(k$count[k$year == 2013], entering(d$keywords))
})

test_that("the timing review demonstrates every trend and timing verb through the public API", {
  path <- testthat::test_path("..", "..", "vignettes", "trends-and-burn-in.Rmd")
  skip_if_not(file.exists(path), "vignette source unavailable in installed tests")
  lines <- readLines(path, warn = FALSE)
  chunks <- cumsum(startsWith(lines, "```"))
  code <- lines[chunks > 2L & chunks %% 2L == 1L & !startsWith(lines, "```")]
  calls <- all.names(parse(text = code), functions = TRUE, unique = TRUE)
  public <- grep("_(trends|timing)$", getNamespaceExports("scientometrics"), value = TRUE)
  expect_equal(setdiff(public, calls), character())
  expect_equal(intersect(calls, c("$", "[", "[[", "order", "function", "do.call", "lapply", "rbind", "kable")),
               character())
})
