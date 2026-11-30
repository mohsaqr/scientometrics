test_that("acronyms keep their capitals, in the plural too, and ordinary words are title-cased", {
  expect_identical(.bb_title_case(c("MOOCS", "MASSIVE OPEN ONLINE COURSES (MOOCS)", "APIS", "BUS", "DOI",
                                    "IEEE GLOBAL ENGINEERING EDUCATION CONFERENCE EDUCON", "LEARNING ANALYTICS")),
                   c("MOOCs", "Massive Open Online Courses (MOOCs)", "APIs", "Bus", "DOI",
                     "IEEE Global Engineering Education Conference EDUCON", "Learning Analytics"))
})

test_that("a long name goes on two lines, and only a name longer than two lines is cut", {
  expect_identical(.bb_two_lines("Journal of Learning Analytics", 45L), "Journal of Learning Analytics")
  expect_identical(.bb_two_lines("ACM International Conference Proceeding Series", 45L),
                   "ACM International Conference Proceeding\nSeries")
  long <- .bb_two_lines(strrep("word ", 40L), 20L)
  expect_length(strsplit(long, "\n", fixed = TRUE)[[1L]], 2L)
  expect_match(long, "...", fixed = TRUE)
})

test_that("the growth figure names its fitted line, and the country ranking says how papers are counted", {
  skip_if_not_installed("ggplot2")
  grown <- plot(growth(data.frame(PY = rep(2015:2024, times = c(2, 3, 3, 5, 6, 8, 11, 13, 18, 22)))))
  labels <- unlist(lapply(grown$layers, \(layer) layer$aes_params$label))
  expect_true("fitted exponential" %in% labels)
  papers <- data.frame(AU = c("KIM J", "LEE A"), PY = c(2020, 2021), AU1_CO = c("NORWAY", "SPAIN"))
  ranked <- plot(suppressMessages(describe(papers, "countries")))
  expect_identical(ranked$labels$x, "Papers, by the corresponding author's country")
})
