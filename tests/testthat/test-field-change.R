test_that("growth searches avoid forced breaks and respect excluded years", {
  x <- data.frame(year = rep(2000:2015, each = 20))
  one <- field_periods(x)
  expect_equal(nrow(one$periods), 1)
  expect_equal(one$periods$growth_percent_per_year, 0, tolerance = 1e-6)
  expect_equal(one$selection$trials, 6)
  expect_equal(one$fitted$baseline, field_growth(x)$fitted$fitted)
  expect_false(2002 %in% field_periods(x, drop = 2002)$fitted$year)
  expect_equal(field_periods(x, span = c(2000, 2006))$selection$trials, 0)
  expect_error(field_periods(x, change = 2001), class = "scientometrics_bad_input")
  y <- data.frame(PY = rep(2000:2015, 2^pmin(0:15, 7)))
  fit <- field_periods(y, change = 2007)
  expect_equal(fit$periods$growth_percent_per_year, c(100, 0), tolerance = 1e-6)
  expect_equal(fit$periods$to, c(2007, 2015))
  selected <- field_periods(y)
  expect_equal(selected$periods$to, c(2007, 2015))
  expect_lt(selected$selection$mae_two, selected$selection$mae_one)
  expect_equal(plot(selected, span = c(2009, 2015))$data$year, 2009:2015)
  expect_equal(field_periods(y[y$PY != 2003, , drop = FALSE])$fitted$papers[4], 0)
})

test_that("annual share distinguishes unknown parent years, zeros and dropped years", {
  d <- data.frame(year = c(2018, 2019, 2019, 2021))
  parent <- data.frame(year = 2018:2021, papers = c(2, 4, 4, 4))
  x <- field_share(d, parent)
  expect_equal(x$share$percent, c(50, 50, 0, 25))
  expect_equal(x$share$change_points, c(NA, 0, -50, 25))
  expect_equal(x$comparison$relative_percent, -50)
  single <- data.frame(year = 2019)
  expect_equal(field_share(single, parent, span = c(2018,2020))$share$percent, c(0,25,0))
  expect_equal(field_share(d, d)$share$percent, c(100, 100, NA, 100))
  expect_equal(field_share(d, parent, drop = 2020)$share$change_points, c(NA, 0, NA))
  expect_error(field_share(d, rbind(parent, parent)), "distinct")
  expect_error(field_share(d, transform(parent, papers = 1)), "exceed")
})

test_that("decomposition reconciles means, entry, exit and missing outcomes", {
  d <- data.frame(year = rep(2020:2021, each = 4), type = c("A","A","B","C","A","B","B","D"),
                  v = c(1,1,3,7,2,4,4,8))
  a <- field_decomposition(d, "v", 2020)
  expect_equal(a$decomposition$change, 1.5)
  expect_equal(a$decomposition$within, 0.75)
  expect_equal(a$decomposition$mix, 0.5)
  expect_equal(a$decomposition$entry_exit, 0.25)
  d$v[1] <- NA
  b <- field_decomposition(d, "v", 2020)
  expect_equal(b$coverage$eligible, c(3, 4))
  expect_equal(sum(b$groups$within + b$groups$mix + b$groups$entry_exit), b$decomposition$change)
  expect_error(field_decomposition(d, "type", 2020), "numeric")
})

test_that("workforce identity holds with duplicated IDs and gaps", {
  d <- data.frame(year = c(2019,2019,2020,2022), author_ids = c("a;b;b","a","a;c",""))
  x <- field_workforce(d)
  expect_equal(x$workforce$authors, c(2,2,0))
  expect_equal(x$workforce$authorships, c(3,2,0))
  expect_equal(x$workforce$fractional_per_author, c(1,.5,NA))
  z <- x$changes
  expect_equal(z$output, c(log(0.5), NA))
  expect_equal(z$output, z$participation + z$activity + z$team_size)
})

link_sample <- function() {
  data.frame(id = letters[1:6], year = c(2019,2019,2020,2020,2021,2022),
             references_raw = c("x", NA, "a;a;b;c", "z", "a;d", "e"),
             type = c("A","B","A","B","A","B"), author_ids = letters[1:6])
}

test_that("cohesion includes disjoint pairs, removes duplicates and handles sparse years", {
  d <- data.frame(year = c(2018,2018,2018,2019,2020,2020),
                  references_raw = c("x;y;x","x","a;b","x","w","r"))
  a <- field_cohesion(d)
  expect_equal(a$cohesion$cosine, c(1 / sqrt(2) / 3, NA, 0))
  expect_equal(a$cohesion$remainder, c(0, NA, 0))
  expect_equal(a$contributions$work, "x")
  expect_equal(field_cohesion(d, span = c(2020,2020))$cohesion$cosine, 0)
  expect_equal(field_cohesion(data.frame(PY = c(2000,2000), CR = rep("Smith J, 1999, JOURNAL, V1, P1",2)))$cohesion$cosine, 1)
})

test_that("citation cohorts use complete follow-up and retain uncited and reference-free papers", {
  d <- link_sample()
  a <- field_uptake(d, window = 2)
  expect_equal(a$uptake$reached, c(2,1,NA,NA))
  expect_equal(a$uptake$citations, c(3,1,NA,NA))
  expect_equal(a$uptake$citing_pool, c(3,2,NA,NA))
  expect_equal(a$papers$citations, c(2,1,0,1,NA,NA))
  expect_false(field_uptake(d, window = 2, drop = 2020)$uptake$window_complete[1])
  b <- field_canon(d, window = 1, share = .1)
  expect_equal(b$canon$entered, c(2,1,1,NA))
  expect_equal(b$cutoffs$selected, c(0,2,2,1))
  expect_equal(b$cutoffs$slots, c(0,1,1,1))
  expect_error(field_canon(d, share = 0), "share")
  expect_error(field_uptake(d, window = 0), "window")
  d$id <- paste0("https://openalex.org/W", 1:6)
  d$references_raw <- c(NA,NA,"W1;https://openalex.org/W1",NA,"W3","W5")
  expect_equal(field_uptake(d, window = 1)$uptake$citations, c(1,1,1,NA))
})

test_that("integration separates specialisation from mixing with the same overall shares", {
  d <- data.frame(year = c(2020,2020), references_raw = c("a;b","c;d"))
  lookup <- data.frame(work = letters[1:4], category = c("A","A","B","B"))
  a <- field_integration(d, classification = lookup)
  expect_equal(a$integration$total, .5)
  expect_equal(a$integration$between, .5)
  expect_equal(a$integration$within, 0)
  lookup$category <- c("A","B","A","B")
  b <- field_integration(d, classification = lookup)
  expect_equal(b$integration$total, .5)
  expect_equal(b$integration$between, 0)
  expect_equal(b$integration$within, .5)
  D <- matrix(c(0,2,2,0), 2, dimnames = list(c("B","A"), c("B","A")))
  expect_equal(field_integration(d, classification = lookup, distance = D)$integration$total, 1)
  D[1,2] <- 1
  expect_error(field_integration(d, classification = lookup, distance = D), "symmetric")
  expect_error(field_integration(d, by = "type"), "IDs")
})

test_that("exchange preserves link mass under multiple classifications", {
  d <- link_sample()
  d$type[3] <- "A;B"
  z <- field_exchange(d, by = "type")
  expect_equal(sum(z$exchange$links), 5)
  expect_equal(sum(z$coverage$both), 5)
  expect_equal(sum(z$coverage$links), 7)
  expect_equal(sum(z$years$links), 5)
  expect_equal(as.numeric(tapply(z$exchange$percent, z$exchange$citing, sum)), c(100,100))
  lookup <- data.frame(work = c("x","x","z"), category = c("C","D","D"))
  z <- field_exchange(d, by = "type", classification = lookup)
  expect_equal(sum(z$exchange$links), 2)
  expect_equal(sum(z$exchange$links[z$exchange$cited == "C"]), .5)
})

test_that("the standalone analyses share plots and result selectors", {
  d <- link_sample()
  d$x <- seq_len(nrow(d))
  out <- list(field_periods(d), field_decomposition(d, "x", 2020), field_share(d,d),
              field_workforce(d), field_cohesion(d), field_uptake(d, window = 1),
              field_canon(d, window = 1), field_integration(d, by = "type"), field_exchange(d, by = "type"))
  for (x in out) {
    expect_s3_class(x, "scientometrics_result")
    expect_identical(get_results(x, type = "main"), get_results(x, table = names(x)[1L]))
    expect_identical(names(get_results(x, type = "detailed")), names(x)[-1L])
    expect_s3_class(plot(x), "ggplot")
  }
  expect_equal(nrow(learning_analytics), 9766)
  expect_equal(sum(learning_analytics$reference_count), 335890)
})

test_that("burn-in uses eligible calendar years and refits the growth models", {
  d <- data.frame(year = rep(2010:2025, 1:16))
  expect_identical(field_growth(d), field_growth(d, burn_in = 0))
  fit <- field_growth(d, burn_in = "10%")
  expect_equal(get_results(fit, "burn_in")$first_year, 2012)
  expect_equal(fit$burn_in$excluded_years, 2)
  written <- .kn_written(fit$burn_in)
  expect_equal(written$from, "2010")
  expect_equal(written$to, "2025")
  expect_equal(fit$growth, field_growth(d, span = c(2012, 2025))$growth)
  expect_equal(fit$fitted, field_growth(d, burn_in = 0.1)$fitted)
  expect_equal(field_growth(d, burn_in = "5 years")$fitted$year, 2015:2025)
  expect_equal(field_growth(d, burn_in = "mid")$fitted$year, 2018:2025)
  expect_equal(field_growth(d, span = c(2011, 2025), drop = 2013, drop_last = TRUE,
                            burn_in = "mid")$fitted$year, 2019:2024)
  gap <- d[d$year != 2011, , drop = FALSE]
  expect_equal(field_growth(gap, burn_in = 1)$fitted$papers[1], 0)
  expect_equal(field_growth(gap, drop = 2011, burn_in = 1)$fitted$year[1], 2012)
  expect_equal(.field_burn(1:100, "7%")$first_year, 8)
  a <- field_periods(d, burn_in = 5)
  b <- field_periods(d, span = c(2015, 2025))
  expect_equal(a$fitted, b$fitted)
  expect_equal(a$predictions, b$predictions)
  expect_equal(a$selection$trials, 3)
  expect_equal(a$selection$decision, "two rates")
  for (bad in list(-1, NA, TRUE, Inf, 1.5, 16, "100%", "-2%", "early", c(1,2), NULL)) {
    expect_error(field_growth(d, burn_in = bad), "burn_in")
  }
  expect_error(field_growth(d, burn_in = 14), "three years")
})

test_that("field summaries use retained papers and trends can see prior history", {
  d <- data.frame(year = rep(2010:2025, 1:16), AU = "Lee", DE = "topic")
  out <- suppressMessages(field(d, analysis = "all", burn_in = "10%"))
  for (z in out) expect_equal(z$burn_in$first_year, 2012)
  expect_equal(out$production[[1L]]$year, 2012:2025)
  expect_equal(out$descriptives[[1L]]$value[1], nrow(d) - 3)
  expect_equal(out$lifecycle$fitted$year, 2012:2025)
  y <- out$trends$years
  expect_equal(min(y$year), 2012)
  expect_equal(y$value[y$year == 2012 & y$indicator == "first_time_authors"], 0)
  expect_equal(y$value[y$year == 2012 & y$indicator == "new_keywords"], 0)
})

test_that("burn-in keeps older competitors and classifications but excludes their reports", {
  d <- link_sample()
  d$x <- seq_len(nrow(d))
  a <- field_canon(d, window = 1, burn_in = "mid")
  expect_equal(a$cutoffs$pool, c(4,5))
  expect_equal(a$canon$year, 2021:2022)
  expect_equal(a$papers$paper, c("e","f"))
  expect_equal(field_uptake(d, window = 1, burn_in = 1)$uptake$reached, c(1,1,NA))
  expect_equal(field_cohesion(d, burn_in = 1)$coverage$year, 2020:2022)
  b <- field_exchange(d, "type", burn_in = 2)
  expect_equal(sum(b$exchange$links), 3)
  expect_equal(b$coverage$both, c(2,1))
  expect_equal(field_integration(d, "type", burn_in = 2)$coverage$classified, c(2,1))
  expect_equal(field_share(d,d,burn_in = 1)$share$change_points, c(NA,0,0))
  expect_equal(field_workforce(d, burn_in = 1)$changes$year, 2021:2022)
  expect_equal(field_decomposition(d, "x", 2020, burn_in = 1)$coverage$eligible, c(2,2))
})

test_that("summary and growth agree when the first retained year is empty or a year is dropped", {
  d <- data.frame(year = rep(2010:2025, 1:16))
  d <- d[d$year != 2012, , drop = FALSE]
  for (b in list(0, "10%")) {
    z <- field(d, analysis = c("descriptives", "growth"), drop = 2014, burn_in = b)
    rows <- as.data.frame(z$descriptives)
    rate <- rows$value[startsWith(rows$measure, "Growth per year")]
    expect_equal(rate, z$growth$growth$value[3])
    expect_equal(rows$value[rows$measure == "Papers per year, mean"], round(mean(z$growth$fitted$papers)))
  }
})

test_that("cohort and coverage summaries use eligible papers and links", {
  d <- link_sample()
  a <- field_canon(d, window = 1, burn_in = 1)
  expect_equal(get_results(a, table = "summary")$papers, 3)
  expect_equal(a$summary$entered, 2)
  expect_true(is.na(field_canon(d, window = 5)$summary$percent_entered))
  b <- field_exchange(d, by = "type", burn_in = 2)
  expect_equal(b$summary$links, 3)
  expect_equal(b$summary$classified, 3)
  expect_equal(b$summary$percent_classified, 100)
})
