quiet <- function(expr) suppressMessages(expr)

papers <- data.frame(
  AU = c("A", "B;C", "D;E;F", "G", "H;I", "J"),
  PY = c(2020, 2020, 2020, 2021, 2021, 2021),
  TC = c(2, 4, 8, 3, 9, 0),
  SO = c("J1", "J1", "J2", "J1", "J1", "J2")
)

test_that("team share and RTI by year, by hand", {
  table <- quiet(team_impact(papers))$teams
  expect_named(table, c("year", "papers", "team_papers", "percent_teams", "mean_team_size", "mean_citations_team",
                        "mean_citations_solo", "rti"))
  # 2020: solo A (2), teams B;C (4) and D;E;F (8): RTI = 6 / 2. 2021: solo G (3) and J (0), team H;I (9): 9 / 1.5.
  expect_equal(table$team_papers, c(2, 1))
  expect_equal(table$percent_teams, 100 * c(2 / 3, 1 / 3))
  expect_equal(table$mean_team_size, c(6 / 3, 4 / 3))
  expect_equal(table$rti, c(3, 6))
})

test_that("by journal compares within each journal and year", {
  table <- quiet(team_impact(papers, by = "journal"))$teams
  expect_equal(nrow(table), 4L)
  # J2 in 2020 has only a team paper: no RTI. J1 in 2021: G (3) solo, H;I (9) team: 3.
  expect_true(is.na(subset(table, year == 2020 & journal == "J2")$rti))
  expect_equal(subset(table, year == 2021 & journal == "J1")$rti, 3)
})

test_that("papers without a count are left out and said; bad input is refused by class", {
  missing <- papers
  missing$TC[1] <- NA
  expect_message(team_impact(missing), "1 papers with authors but without a year or a citation count")
  expect_error(team_impact(papers, by = "country"))
  expect_error(team_impact(papers[c("AU", "PY")]), class = "scientometrics_bad_input")
  expect_s3_class(plot(quiet(team_impact(papers))), "ggplot")
})
