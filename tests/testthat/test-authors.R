# Six papers, counted by hand in the comments of each test.
team_papers <- function() {
  data.frame(AU = c("KIM J;LEE A", "KIM J;PARK S", "KIM J;LEE A;CHO M", "LEE A", "PARK S;KIM J;LEE A;CHO M", "NEW X;KIM J"),
             PY = c(2015, 2016, 2018, 2019, 2019, 2024), TC = c(30, 12, 9, 2, 40, 0), stringsAsFactors = FALSE)
}
quietly <- function(expr) suppressMessages(expr)
flat <- function(x, ...) as.data.frame(x, ...)

test_that("author_positions() counts the places on the byline and shares the credit", {
  places <- flat(quietly(author_positions(team_papers(), counting = "fractional")))
  kim <- subset(places, author == "KIM J")
  # KIM J: first on papers 1, 2 and 3, second of four on paper 5, last on paper 6.
  expect_equal(c(kim$papers, kim$sole, kim$first, kim$middle, kim$last), c(5, 0, 3, 1, 1))
  expect_equal(c(kim$percent_first, kim$percent_last, kim$percent_middle), c(60, 20, 20))
  # Fractional: 1/2 + 1/2 + 1/3 + 1/4 + 1/2.
  expect_equal(kim$credit, 1 / 2 + 1 / 2 + 1 / 3 + 1 / 4 + 1 / 2)
  lee <- subset(places, author == "LEE A")
  # LEE A: last of two, middle of three, alone, third of four.
  expect_equal(c(lee$sole, lee$first, lee$middle, lee$last, lee$multi_authored), c(1, 0, 2, 1, 3))
  # A lead is the first or the only author of some paper: CHO M never is.
  expect_identical(stats::setNames(places$lead, places$author)[c("KIM J", "LEE A", "CHO M")],
                   c("KIM J" = TRUE, "LEE A" = TRUE, "CHO M" = FALSE))
  expect_identical(places$author[1], "KIM J")
  expect_error(author_positions(team_papers(), n = 0), class = "scientometrics_bad_input")
  expect_error(author_positions(team_papers(), counting = "position_weighted", position_weights = -1),
               class = "scientometrics_bad_input")
  expect_error(author_positions(data.frame(AU = NA_character_, PY = 2020)), class = "scientometrics_bad_input")
})

test_that("every counting method that shares a paper gives it away once", {
  methods <- c("fractional", "flae_normalized", "harmonic_parabolic", "first", "last", "harmonic",
               "position_weighted")
  totals <- vapply(methods, \(m) sum(flat(quietly(author_positions(team_papers(), n = Inf, counting = m)))$credit), numeric(1))
  # Six papers: the credits of all the authors add to six, whatever the method.
  expect_equal(unname(totals), rep(6, length(methods)))
  # Full counting gives every author every paper: the sum is the number of authorships.
  expect_equal(sum(flat(quietly(author_positions(team_papers(), n = Inf, counting = "full")))$credit), 14)
  # Five authors: the weights of Waltman (2016, Table 4) to three decimals.
  five <- data.frame(paper = 1, position = 1:5, size = 5)
  weights <- \(m) round(.ay_credit(five, m, c(1, 0.8, 0.6, 0.4)), 3)
  expect_equal(weights("harmonic"), c(0.438, 0.219, 0.146, 0.109, 0.088))
  # The order of the papers in the data changes nothing.
  expect_equal(flat(quietly(author_positions(team_papers()[6:1, ], n = Inf))), flat(quietly(author_positions(team_papers(), n = Inf))))
})

test_that("authorship_order() sets the bylines in order beside those in order by chance", {
  order_of <- flat(quietly(authorship_order(team_papers(), intentional = TRUE)))
  expect_identical(order_of$authors, c("all", "2", "3", "4"))
  # Two authors: KIM-LEE and KIM-PARK are in order, NEW-KIM is not. The longer bylines are not.
  expect_equal(order_of$papers, c(5, 3, 1, 1))
  expect_equal(order_of$alphabetical, c(2, 2, 0, 0))
  # By chance one order in n!: 1/2, 1/6, 1/24; over the five papers their mean.
  expect_equal(order_of$percent_by_chance, 100 * c((3 / 2 + 1 / 6 + 1 / 24) / 5, 1 / 2, 1 / 6, 1 / 24))
  # On purpose: (observed - chance) / (1 - chance); for two authors (2/3 - 1/2) / (1/2).
  expect_equal(order_of$percent_intentional[2], 100 / 3)
  expect_false("percent_intentional" %in% names(flat(quietly(authorship_order(team_papers())))))
  # The family name is read where the name puts it.
  named <- data.frame(AU = c("Zed Abel; Ann Young", "Young, Ann; Abel, Zed"), PY = 2020:2021)
  expect_equal(flat(authorship_order(named))$alphabetical[1], 1)
  expect_error(authorship_order(data.frame(AU = "KIM J", PY = 2020)), class = "scientometrics_bad_input")
  expect_error(authorship_order(team_papers(), intentional = NA), class = "scientometrics_bad_input")
})

test_that("authorship_turnover() puts the authors of a year in four classes", {
  expect_message(by_year <- authorship_turnover(team_papers()), "2015, 2024")
  by_year <- flat(by_year)
  expect_equal(by_year$year, c(2015, 2016, 2018, 2019, 2024))
  expect_equal(by_year$authors, c(2, 2, 3, 4, 2))
  class_of <- \(y) unlist(subset(by_year, year == y)[c("newcomers", "transients", "terminators", "continuants")])
  # 2016: PARK S arrives and returns in 2019; KIM J was there before and after.
  expect_equal(unname(class_of(2016)), c(1, 0, 0, 1))
  # 2019: LEE A, PARK S and CHO M publish for the last time; KIM J returns in 2024.
  expect_equal(unname(class_of(2019)), c(0, 0, 3, 1))
  # The first and the last year cannot be classified.
  expect_true(all(is.na(class_of(2015))) && all(is.na(class_of(2024))))
  # The classes of a year are all its authors.
  known <- subset(by_year, !is.na(newcomers))
  expect_equal(known$newcomers + known$transients + known$terminators + known$continuants, known$authors)
  # A window of two years: in 2019 PARK S (last seen 2016) is a transient, KIM J (next in 2024) a terminator.
  windowed <- flat(quietly(authorship_turnover(team_papers(), window = 2)))
  expect_equal(unlist(subset(windowed, year == 2019)[c("newcomers", "transients", "terminators", "continuants")],
                      use.names = FALSE), c(0, 1, 3, 0))
  expect_true(is.na(subset(windowed, year == 2016)$newcomers))
  expect_error(authorship_turnover(team_papers(), window = 0), class = "scientometrics_bad_input")
})

test_that("authorship_joiners() counts the newcomers and the freshness of the teams", {
  expect_message(by_year <- authorship_joiners(team_papers(), repeat_links = TRUE), "2015 serves as history")
  by_year <- flat(by_year)
  of <- \(y) subset(by_year, year == y)
  expect_true(is.na(of(2015)$percent_newcomers) && is.na(of(2015)$node_freshness))
  # 2018: KIM J, LEE A, CHO M. CHO M is new (1 of 3). KIM and LEE wrote together in 2015: one of three
  # authors has no prior link, two of the three pairs have none.
  expect_equal(c(of(2018)$newcomers, of(2018)$percent_newcomers), c(1, 100 / 3))
  expect_equal(c(of(2018)$node_freshness, of(2018)$link_freshness, of(2018)$percent_repeat_links), c(1 / 3, 2 / 3, 100 / 3))
  # 2019: the team of four has four of its six pairs from before and nobody without one; LEE A alone is no team.
  expect_equal(c(of(2019)$papers, of(2019)$multi_authored, of(2019)$node_freshness, of(2019)$link_freshness), c(2, 1, 0, 1 / 3))
  # 2024: NEW X and KIM J never wrote together.
  expect_equal(c(of(2024)$node_freshness, of(2024)$percent_fully_fresh), c(1, 100))
  measured <- subset(by_year, !is.na(node_freshness))
  expect_true(all(measured$node_freshness >= 0 & measured$node_freshness <= 1 & measured$link_freshness >= 0 &
                    measured$link_freshness <= 1))
  # Without burn-in the first year is measured: everybody is new and every team fresh.
  open <- flat(authorship_joiners(team_papers(), burn_in = 0))
  expect_equal(c(open$percent_newcomers[1], open$node_freshness[1]), c(100, 1))
  expect_false("percent_repeat_links" %in% names(open))
  expect_error(authorship_joiners(team_papers(), burn_in = -1), class = "scientometrics_bad_input")
  expect_error(authorship_joiners(team_papers(), repeat_links = "yes"), class = "scientometrics_bad_input")
})

test_that("authorship_survival() follows each cohort until it leaves", {
  expect_message(stay <- authorship_survival(team_papers()), "2 of 5 authors are still active")
  by_cohort <- flat(stay)
  expect_equal(by_cohort$cohort, c(2015, 2016, 2018, 2024))
  # 2015: KIM J (last paper 2024, still active) and LEE A (last paper 2019, gone after five years).
  first <- subset(by_cohort, cohort == 2015)
  expect_equal(c(first$authors, first$exited, first$active, first$percent_exited, first$median_years), c(2, 1, 1, 50, 5))
  # CHO M never leads a paper; NEW X has one paper, in a year too recent for an exit to be seen.
  expect_equal(subset(by_cohort, cohort == 2018)$percent_lead, 0)
  last <- subset(by_cohort, cohort == 2024)
  expect_equal(last$percent_transients, 100)
  expect_true(is.na(last$percent_exited) && is.na(last$median_years))
  curve <- stay$survival
  expect_named(curve, c("cohort", "years", "at_risk", "exits", "survival", "lower", "upper"))
  expect_equal(subset(curve, cohort == 2015)$survival, c(1, 1, 1, 1, 0.5, 0.5, 0.5))
  # The share still publishing never rises, and lies within its limits.
  expect_true(all(unlist(tapply(curve$survival, curve$cohort, diff)) <= 0))
  inside <- subset(curve, !is.na(lower))
  expect_true(all(inside$lower <= inside$survival & inside$survival <= inside$upper))
  # A longer buffer takes fewer last papers as exits.
  expect_lte(sum(flat(quietly(authorship_survival(team_papers(), buffer = 6)))$exited), sum(by_cohort$exited))
  # Without the authors of one paper, NEW X is not followed.
  expect_equal(subset(flat(quietly(authorship_survival(team_papers(), transients = FALSE))), cohort == 2024)$followed, 0)
  expect_message(later <- authorship_survival(team_papers(), burn_in = 1), "left out by `burn_in`")
  expect_equal(flat(later)$cohort, c(2016, 2018, 2024))
  expect_error(authorship_survival(team_papers(), burn_in = 20), class = "scientometrics_bad_input")
  expect_error(authorship_survival(team_papers(), conf_level = 1), class = "scientometrics_bad_input")
})

test_that("the share still publishing is the product-limit estimate of the survival package", {
  skip_if_not_installed("survival")
  set.seed(11)
  # 300 papers of 40 authors over 20 years.
  drawn <- data.frame(AU = vapply(seq_len(300), \(i) paste(sprintf("A%02d", sort(sample(40, sample(1:4, 1)))), collapse = ";"),
                                  character(1)), PY = sample(2000:2019, 300, replace = TRUE), stringsAsFactors = FALSE)
  curve <- flat(quietly(authorship_survival(drawn)), table = "survival")
  long <- .ay_long(drawn, ";", "test")
  first <- tapply(long$year, long$author, min)
  last <- tapply(long$year, long$author, max)
  exited <- last <= 2019 - 3
  time <- ifelse(exited, last - first + 1, 2019 - first)
  for_cohort <- \(k) {
    mine <- subset(curve, cohort == k)
    theirs <- summary(survival::survfit(survival::Surv(time[first == k], exited[first == k]) ~ 1), times = mine$years,
                      extend = TRUE)
    expect_equal(mine$survival, theirs$surv)
    expect_equal(mine$lower, theirs$lower)
    expect_equal(mine$upper, theirs$upper)
  }
  invisible(lapply(unique(curve$cohort), for_cohort))
})

test_that(".hindex() adds h-frac and the i10 index", {
  indices <- flat(quietly(.hindex(team_papers(), current_year = 2026)))
  kim <- subset(indices, name == "KIM J")
  # KIM J: 40, 30, 12, 9, 0 -> h = 4; three papers with ten citations or more.
  expect_equal(c(kim$h_index, kim$i10_index), c(4, 3))
  # Shared among the authors: 30/2, 12/2, 9/3, 40/4, 0/2 = 15, 10, 6, 3, 0 -> h-frac = 3.
  expect_equal(kim$h_frac, 3)
  # Sharing citations never raises the index.
  expect_true(all(indices$h_frac <= indices$h_index))
  expect_false("h_frac" %in% names(flat(quietly(.hindex(transform(team_papers(), SO = "J"), what = "sources")))))
})

test_that("the five results are drawn, without a title", {
  skip_on_cran() # a figure: drawn in CI, not on CRAN
  skip_if_not_installed("ggplot2")
  results <- quietly(list(author_positions(team_papers()), authorship_order(team_papers()), authorship_turnover(team_papers()),
                          authorship_joiners(team_papers()), authorship_survival(team_papers())))
  figures <- lapply(results, plot)
  expect_true(all(vapply(figures, \(f) inherits(f, "ggplot") && is.null(f$labels$title), logical(1))))
  expect_true(all(vapply(figures, \(f) inherits(ggplot2::ggplot_build(f), "ggplot_built"), logical(1))))
})

test_that(".hindex(position =) counts the papers an author holds a place on", {
  compared <- quietly(.hindex(team_papers(), current_year = 2026, position = "compared"))
  expect_named(compared, c("hindex", "position"))
  by <- compared$position
  kim <- subset(by, name == "KIM J")
  expect_identical(kim$position, c("first", "last", "middle"))
  # KIM J first on papers 1, 2 and 3 (30, 12, 9 -> 51 citations, h = 3), second of four on paper 5 (40), last on paper 6 (0).
  expect_equal(kim$papers, c(3, 1, 1))
  expect_equal(kim$citations, c(51, 0, 40))
  expect_equal(kim$h_index, c(3, 0, 1))
  expect_equal(kim$percent_papers, c(60, 20, 20))
  # LEE A: last on paper 1, in the middle of papers 3 and 5, alone on paper 4.
  lee <- subset(by, name == "LEE A")
  expect_equal(stats::setNames(lee$citations, lee$position), c(last = 30, middle = 49, sole = 2))
  # The four places are all the papers and all the citations of an author.
  expect_equal(as.vector(tapply(by$papers, by$name, sum)[compared$hindex$name]), compared$hindex$papers)
  expect_equal(as.vector(tapply(by$citations, by$name, sum)[compared$hindex$name]), compared$hindex$citations)
  # An author without a citation has no share of them.
  expect_true(is.na(subset(by, name == "NEW X")$percent_citations))
  # One place alone: the authors who hold it, with the indices of those papers.
  first <- quietly(.hindex(team_papers(), current_year = 2026, position = "first"))$hindex
  expect_setequal(first$name, c("KIM J", "PARK S", "NEW X"))
  expect_equal(unlist(subset(first, name == "KIM J")[c("h_index", "citations", "papers")], use.names = FALSE), c(3, 51, 3))
  # A lead is the first or the only author: LEE A joins with the paper written alone.
  lead <- quietly(.hindex(team_papers(), current_year = 2026, position = "lead"))$hindex
  expect_equal(subset(lead, name == "LEE A")$citations, 2)
  # The index on a part of the papers is never above the index on all of them.
  all_papers <- compared$hindex
  expect_true(all(by$h_index <= all_papers$h_index[match(by$name, all_papers$name)]))
  expect_named(quietly(.hindex(team_papers(), current_year = 2026)), "hindex")
  expect_error(.hindex(team_papers(), position = "second"), class = "scientometrics_bad_input")
  expect_error(.hindex(transform(team_papers(), SO = "J"), what = "sources", position = "first"),
               class = "scientometrics_bad_input")
})

test_that("harmonic parabolic counting gives most to the two ends of the byline", {
  parabolic <- \(n) .ay_credit(data.frame(paper = 1, position = seq_len(n), size = n), "harmonic_parabolic")
  # 1 + |n + 1 - 2i| over its sum: 3, 1, 3 of 7; 4, 2, 2, 4 of 12; 5, 3, 1, 3, 5 of 17 (Aziz and Rozing, 2013).
  expect_equal(parabolic(3), c(3, 1, 3) / 7)
  expect_equal(parabolic(4), c(4, 2, 2, 4) / 12)
  expect_equal(parabolic(5), c(5, 3, 1, 3, 5) / 17)
  expect_equal(parabolic(2), c(0.5, 0.5))
  expect_equal(parabolic(1), 1)
  # Whatever the number of authors: all of the paper is given, the same from either end, least in the middle.
  many <- lapply(1:60, parabolic)
  expect_true(all(vapply(many, \(w) isTRUE(all.equal(sum(w), 1)) && isTRUE(all.equal(w, rev(w))) &&
                           isTRUE(all.equal(which.min(w), ceiling(length(w) / 2))), logical(1))))
  expect_equal(sum(as.data.frame(quietly(author_positions(team_papers(), n = Inf, counting = "harmonic_parabolic")))$credit), 6)
})

test_that("first-last-author-emphasis is shared so that a paper is given away once", {
  flae <- \(n) .ay_credit(data.frame(paper = 1, position = seq_len(n), size = n), "flae_normalized")
  # Tscharntke and colleagues (2007), five authors: 1, 1/5, 1/5, 1/5 and 1/2, which add to 2.1;
  # divided by that sum: 47.62%, 9.52% three times, 23.81%.
  expect_equal(flae(5), c(1, 0.2, 0.2, 0.2, 0.5) / 2.1)
  expect_equal(round(100 * flae(5), 2), c(47.62, 9.52, 9.52, 9.52, 23.81))
  # Two authors: the first two thirds, the last one third; one author: all.
  expect_equal(flae(2), c(2 / 3, 1 / 3))
  expect_equal(flae(1), 1)
  # Whatever the number of authors: all of the paper is given, most to the first author, then the last.
  expect_true(all(vapply(1:40, \(n) isTRUE(all.equal(sum(flae(n)), 1)), logical(1))))
  expect_true(all(vapply(3:40, \(n) { w <- flae(n); w[1] > w[n] && w[n] > max(w[-c(1, n)]) }, logical(1))))
  # Six papers: the credits of all the authors add to six, and it is the counting used when none is named.
  shared <- as.data.frame(quietly(author_positions(team_papers(), n = Inf, counting = "flae_normalized")))
  expect_equal(sum(shared$credit), 6)
  expect_equal(as.data.frame(quietly(author_positions(team_papers(), n = Inf)))$credit, shared$credit)
  # The methods taken out of the package are refused.
  # ... and a part of a name is not taken for the name.
  expect_error(author_positions(team_papers(), counting = "flae"), class = "scientometrics_bad_input")
  expect_error(author_positions(team_papers(), counting = "first_last"), class = "scientometrics_bad_input")
  expect_error(author_positions(team_papers(), counting = "harm"), class = "scientometrics_bad_input")
  expect_error(author_positions(team_papers(), counting = "arithmetic"), class = "scientometrics_bad_input")
  expect_error(author_positions(team_papers(), counting = "geometric"), class = "scientometrics_bad_input")
})

# ---- added: harmonic and position-weighted credit by hand, error paths and an invariant --

test_that("harmonic and position-weighted credit, by hand", {
  credit_of <- \(counting) {
    places <- flat(quietly(author_positions(team_papers(), n = Inf, counting = counting)))
    subset(places, author == "KIM J")$credit
  }
  # KIM J: first of 2, first of 2, first of 3, second of 4, second of 2.
  # Harmonic: 1/i over 1 + 1/2 + ... + 1/n.
  expect_equal(credit_of("harmonic"), 2 / 3 + 2 / 3 + 1 / (11 / 6) + (1 / 2) / (25 / 12) + (1 / 2) / (3 / 2))
  # Position-weighted, 1, 0.8, 0.6, 0.4 over their sum on each paper.
  expect_equal(credit_of("position_weighted"), 1 / 1.8 + 1 / 1.8 + 1 / 2.4 + 0.8 / 2.8 + 0.8 / 1.8)
  # Whole papers: every author's credit is the papers.
  full <- flat(quietly(author_positions(team_papers(), n = Inf, counting = "full")))
  expect_equal(full$credit, full$papers)
})

test_that("the author verbs refuse what they cannot read, by class", {
  expect_error(authorship_turnover(data.frame(AU = "KIM J")), class = "scientometrics_bad_input")
  expect_error(authorship_joiners(team_papers(), burn_in = 1.5), class = "scientometrics_bad_input")
  expect_error(authorship_survival(team_papers(), buffer = -1), class = "scientometrics_bad_input")
  expect_error(authorship_survival(team_papers(), transients = NA), class = "scientometrics_bad_input")
  expect_error(authorship_order(team_papers(), sep = ""), class = "scientometrics_bad_input")
  expect_error(author_positions(team_papers(), counting = c("full", "first")), class = "scientometrics_bad_input")
  expect_error(authorship_turnover(team_papers(), gender = "compared"), class = "scientometrics_bad_input")
})

test_that("the five author verbs do not depend on the order of the papers", {
  papers <- team_papers()
  turned <- papers[c(6, 3, 1, 5, 2, 4), ]
  same <- \(verb) expect_equal(flat(quietly(verb(turned))), flat(quietly(verb(papers))), ignore_attr = TRUE)
  same(\(data) author_positions(data, n = Inf))
  same(\(data) authorship_order(data, intentional = TRUE))
  same(\(data) authorship_turnover(data, window = 2))
  same(\(data) authorship_joiners(data, repeat_links = TRUE))
  same(\(data) authorship_survival(data, buffer = 2))
  expect_equal(get_results(quietly(authorship_survival(turned)), "survival"),
               get_results(quietly(authorship_survival(papers)), "survival"))
})
