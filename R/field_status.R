# The status of a field over the years: established indicators, each with its
# uncertainty in a year and a confirmatory test of its trend over the years.
#
# This file holds the statistics first (they know nothing of bibliometrics),
# then the indicators, then the verb.

# ---- trend statistics ------------------------------------------------------

# Mann-Kendall test of a monotonic trend in `value` over `time` (Mann 1945;
# Kendall 1975). S counts the pairs that rise minus the pairs that fall; its
# variance is corrected for ties among the values. Without ties and with fewer
# than 50 values the p-value is exact (the permutation distribution of S, as
# stats::cor.test() computes it); otherwise it is from the normal approximation
# with a continuity correction. `time` must hold no ties.
.ft_mann_kendall <- function(time, value) {
  n <- length(value)
  later <- outer(time, time, ">")
  s <- sum(sign(outer(value, value, "-"))[later])
  ties <- tabulate(match(value, unique(value)))
  pairs <- n * (n - 1) / 2
  variance <- (n * (n - 1) * (2 * n + 5) - sum(ties * (ties - 1) * (2 * ties + 5))) / 18
  untied <- pairs - sum(ties * (ties - 1) / 2)
  # Kendall's tau-b: the ties among the values leave the denominator.
  tau <- if (untied > 0) s / sqrt(untied * pairs) else 0
  z <- if (variance > 0) sign(s) * (abs(s) - 1) / sqrt(variance) else 0
  exact <- all(ties == 1L) && n < 50L
  p_value <- if (exact) {
    stats::cor.test(time, value, method = "kendall", exact = TRUE)$p.value
  } else {
    2 * min(0.5, stats::pnorm(abs(z), lower.tail = FALSE))
  }
  list(s = s, variance = variance, tau = tau, z = z, p_value = p_value, exact = exact)
}

# Sen's slope (Theil 1950; Sen 1968): the median of the slopes of all pairs of
# points, and its confidence interval from the ranks of these slopes (Sen 1968;
# Gilbert 1987, eq. 16.6). `variance` is the variance of the Mann-Kendall S.
# The intercept is the median of value - slope * time (Conover 1980), so the
# line passes through the middle of the points.
.ft_sen_slope <- function(time, value, variance, conf_level) {
  later <- outer(time, time, ">")
  slopes <- sort((outer(value, value, "-") / outer(time, time, "-"))[later])
  count <- length(slopes)
  slope <- stats::median(slopes)
  reach <- stats::qnorm(1 - (1 - conf_level) / 2) * sqrt(variance)
  low <- min(max(round((count - reach) / 2), 1), count)
  high <- min(max(round((count + reach) / 2 + 1), 1), count)
  list(slope = slope, low = slopes[low], high = slopes[high], intercept = stats::median(value - slope * time))
}

# Hamed and Rao (1998): the Mann-Kendall test when the years are not
# independent. The series is detrended by Sen's slope, the autocorrelations of
# the ranks of what is left are kept where they are significant, and the
# variance of S is multiplied by n/n*, the ratio of the number of values to the
# effective number: eq. 14 of the paper. `time` is taken as equally spaced.
.ft_hamed_rao <- function(value, s, variance, slope, conf_level) {
  n <- length(value)
  if (n < 4L || variance <= 0) return(list(ratio = NA_real_, p_value = NA_real_))
  position <- seq_len(n)
  rest <- rank(value - slope * position)
  lags <- seq_len(n - 1L)
  # A detrended series without variation has no autocorrelation to correct for.
  if (stats::var(rest) <= 0) return(list(ratio = 1, p_value = 2 * min(0.5, stats::pnorm(abs(sign(s) * (abs(s) - 1) / sqrt(variance)), lower.tail = FALSE))))
  correlation <- stats::acf(rest, lag.max = n - 1L, plot = FALSE)$acf[-1L]
  bound <- stats::qnorm((1 + conf_level) / 2) / sqrt(n)
  kept <- ifelse(abs(correlation) > bound, correlation, 0)
  ratio <- 1 + 2 / (n * (n - 1) * (n - 2)) * sum((n - lags) * (n - lags - 1) * (n - lags - 2) * kept)
  # A ratio at or below zero is the approximation failing on a short series: no corrected test.
  if (ratio <= 0) return(list(ratio = ratio, p_value = NA_real_))
  z <- sign(s) * (abs(s) - 1) / sqrt(variance * ratio)
  list(ratio = ratio, p_value = 2 * min(0.5, stats::pnorm(abs(z), lower.tail = FALSE)))
}

# Wilson's score interval of a proportion (Wilson 1927): `part` of `whole`.
.ft_wilson <- function(part, whole, conf_level) {
  z <- stats::qnorm(1 - (1 - conf_level) / 2)
  share <- part / whole
  centre <- (share + z^2 / (2 * whole)) / (1 + z^2 / whole)
  half <- z * sqrt(share * (1 - share) / whole + z^2 / (4 * whole^2)) / (1 + z^2 / whole)
  list(low = pmax(0, centre - half), high = pmin(1, centre + half))
}

# The trend of a proportion over the years, on the papers themselves.
# Cochran-Armitage (Cochran 1954; Armitage 1955): chi-squared for a linear
# trend in the proportions, with the years as scores. The odds ratio per year
# is from a logistic regression whose standard error is widened by the
# dispersion of the years around the line (quasi-binomial; McCullagh and
# Nelder 1989), so that years that scatter more than papers drawn at random
# would do not pass for a trend.
.ft_proportion_trend <- function(time, part, whole, conf_level) {
  empty <- list(odds_ratio = NA_real_, low = NA_real_, high = NA_real_, dispersion = NA_real_,
                chi_squared = NA_real_, p_value = NA_real_)
  total <- sum(part)
  if (length(time) < 3L || total == 0 || total == sum(whole)) return(empty)
  # Armitage (1955): chi-squared = [sum x (k - n p)]^2 / [p (1 - p) (sum n x^2 - (sum n x)^2 / N)], one degree
  # of freedom; it is what stats::prop.trend.test() gives, without its warning when the shares do not move.
  papers <- sum(whole)
  share <- total / papers
  spread <- share * (1 - share) * (sum(whole * time^2) - sum(whole * time)^2 / papers)
  chi_squared <- if (spread > 0) sum(time * (part - whole * share))^2 / spread else 0
  armitage <- list(statistic = chi_squared, p.value = stats::pchisq(chi_squared, df = 1, lower.tail = FALSE))
  centred <- time - mean(time)
  fit <- .bb_glm(cbind(part, whole - part) ~ centred, family = stats::quasibinomial())
  if (!fit$converged) {
    warning(warningCondition("the logistic regression of a share on the years did not converge; its odds ratio is NA",
                             class = "scientometrics_no_converge", call = NULL))
    return(utils::modifyList(empty, list(chi_squared = unname(armitage$statistic), p_value = armitage$p.value)))
  }
  estimate <- summary(fit)
  beta <- estimate$coefficients["centred", "Estimate"]
  error <- estimate$coefficients["centred", "Std. Error"]
  reach <- stats::qt(1 - (1 - conf_level) / 2, df = fit$df.residual) * error
  list(odds_ratio = exp(beta), low = exp(beta - reach), high = exp(beta + reach), dispersion = estimate$dispersion,
       chi_squared = unname(armitage$statistic), p_value = armitage$p.value)
}

# One yearly series tested: its ends, Sen's slope with its interval, Kendall's
# tau, the Mann-Kendall p-value and the same after Hamed and Rao's correction.
# Years without a value are left out; fewer than four values give no test (three
# values cannot reach p < 0.05 whatever they are).
.ft_trend <- function(time, value, conf_level) {
  known <- !is.na(value) & !is.na(time)
  time <- time[known]
  value <- value[known]
  ordered <- order(time)
  time <- time[ordered]
  value <- value[ordered]
  n <- length(value)
  row <- data.frame(years = n, first_year = if (n > 0L) time[1L] else NA_real_,
                    last_year = if (n > 0L) time[n] else NA_real_,
                    first = if (n > 0L) value[1L] else NA_real_, last = if (n > 0L) value[n] else NA_real_,
                    slope = NA_real_, slope_low = NA_real_, slope_high = NA_real_, intercept = NA_real_,
                    tau = NA_real_, p_value = NA_real_, exact = NA, serial_ratio = NA_real_, serial_p = NA_real_)
  if (n < 4L) return(row)
  tested <- .ft_mann_kendall(time, value)
  sen <- .ft_sen_slope(time, value, tested$variance, conf_level)
  # The correction reads the years as equally spaced: it is given only when none is missing.
  spaced <- all(diff(time) == 1)
  serial <- if (spaced) .ft_hamed_rao(value, tested$s, tested$variance, sen$slope, conf_level) else list(ratio = NA_real_, p_value = NA_real_)
  row$slope <- sen$slope
  row$slope_low <- sen$low
  row$slope_high <- sen$high
  row$intercept <- sen$intercept
  row$tau <- tested$tau
  row$p_value <- tested$p_value
  row$exact <- tested$exact
  row$serial_ratio <- serial$ratio
  row$serial_p <- serial$p_value
  row
}

# ---- a year at a time ------------------------------------------------------

# Every builder below returns the rows of one indicator, one per year: `year`,
# `value`, its interval (`conf_low`, `conf_high`; NA where none is defined),
# `n` (what the value rests on: papers, authors or references, as `basis`
# says) and, for a share, the counts behind it (`part` of `whole`).

.ft_rows <- function(years, value, low = NA_real_, high = NA_real_, n = NA_real_, part = NA_real_, whole = NA_real_) {
  data.frame(year = years, value = value, conf_low = low, conf_high = high, n = n, part = part, whole = whole)
}

# The papers of each year in `years` that are `among` the eligible, counted.
.ft_count <- function(year, years, among) as.numeric(tabulate(match(year[among], years), nbins = length(years)))

# A share of the papers of a year, in percent, with Wilson's interval: the
# papers `inside` among the papers `among` (those the share can be read for).
.ft_share <- function(year, years, inside, among, conf_level) {
  among <- among & !is.na(inside)
  whole <- .ft_count(year, years, among)
  part <- .ft_count(year, years, among & inside)
  interval <- .ft_wilson(part, whole, conf_level)
  some <- whole > 0
  .ft_rows(years, ifelse(some, 100 * part / whole, NA_real_), ifelse(some, 100 * interval$low, NA_real_),
           ifelse(some, 100 * interval$high, NA_real_), whole, part, whole)
}

# The mean of a number each paper has, with its t interval (a year with one
# paper has a mean and no interval).
.ft_mean <- function(year, years, number, conf_level) {
  known <- !is.na(number) & !is.na(year)
  groups <- split(number[known], factor(year[known], levels = years))
  n <- lengths(groups, use.names = FALSE)
  average <- vapply(groups, \(v) if (length(v)) mean(v) else NA_real_, numeric(1), USE.NAMES = FALSE)
  error <- vapply(groups, \(v) if (length(v) > 1L) stats::sd(v) / sqrt(length(v)) else NA_real_, numeric(1), USE.NAMES = FALSE)
  reach <- ifelse(n > 1L, stats::qt(1 - (1 - conf_level) / 2, df = pmax(n - 1L, 1L)) * error, NA_real_)
  .ft_rows(years, average, average - reach, average + reach, as.numeric(n))
}

# A share counted on parts of papers (the references of a paper that are
# recent, among its dated references): the ratio of the two sums over the
# papers of a year, in percent; or, with `scale = 1` and `bounded = FALSE`, a
# mean per part (the mean age of a reference). The references of one paper are alike, so the
# interval treats the paper as the unit drawn: the variance of a ratio
# estimator by linearisation (Cochran 1977, section 6.4).
.ft_ratio <- function(year, years, part, whole, conf_level, scale = 100, bounded = TRUE) {
  known <- !is.na(part) & !is.na(whole) & !is.na(year) & whole > 0
  groups <- split(data.frame(part = part[known], whole = whole[known]), factor(year[known], levels = years))
  rows <- lapply(groups, \(papers) {
    n <- nrow(papers)
    if (n == 0L) return(c(NA_real_, NA_real_, NA_real_, 0, NA_real_, NA_real_))
    ratio <- sum(papers$part) / sum(papers$whole)
    error <- if (n > 1L) sqrt(sum((papers$part - ratio * papers$whole)^2) / (n - 1) / n) / mean(papers$whole) else NA_real_
    reach <- if (n > 1L) stats::qt(1 - (1 - conf_level) / 2, df = n - 1L) * error else NA_real_
    low <- if (bounded) max(0, ratio - reach) else ratio - reach
    high <- if (bounded) min(1, ratio + reach) else ratio + reach
    c(scale * ratio, scale * low, scale * high, n, sum(papers$part), sum(papers$whole))
  })
  table <- do.call(rbind, rows)
  .ft_rows(years, table[, 1L], table[, 2L], table[, 3L], table[, 4L], table[, 5L], table[, 6L])
}

# ---- the indicators --------------------------------------------------------

# What each indicator is, in the words of its source. `kind` says how a year's
# value is made: a count, a share of papers (or of authors, or of keywords), a
# mean over papers, a ratio counted on references, a median, or an index of
# two sets.
.ft_indicators <- data.frame(
  indicator = c("papers", "degree_of_collaboration", "collaborative_index", "collaborative_coefficient",
                "international_collaboration", "first_time_authors", "references_per_paper", "price_index",
                "mean_reference_age", "median_reference_age", "keywords", "keywords_per_paper",
                "distinct_keywords_per_paper", "rarefied_keywords", "keyword_diversity", "keyword_diversity_2",
                "keyword_evenness", "keyword_stability", "new_keywords", "open_access",
                "funding_acknowledged"),
  section = c("Output", "Collaboration", "Collaboration", "Collaboration", "Collaboration", "Community",
              "References", "References", "References", "References", "Themes", "Themes", "Themes",
              "Themes", "Themes", "Themes", "Themes", "Themes", "Themes", "Openness", "Openness"),
  label = c("Papers", "Multi-authored papers, percent (degree of collaboration)",
            "Authors per paper (collaborative index)", "Collaborative coefficient",
            "Papers with authors in several countries, percent", "First-time authors, percent of the year's authors",
            "References per paper", "References of the last RECENT years, percent (Price's index)",
            "Age of the references, mean, years", "Age of the references, median, years",
            "Distinct keywords (size of the vocabulary)", "Keywords per paper",
            "Distinct keywords per paper", "Distinct keywords expected in SAMPLE papers (rarefied)",
            "Keyword diversity: effective number (Hill 1, exp of Shannon's entropy)",
            "Keyword diversity: effective number (Hill 2, inverse of Simpson's index)",
            "Keyword evenness (Pielou's J)",
            "Keywords shared with the year before (stability index)",
            "New keywords, percent of the year's keywords", "Open-access papers, percent", "Papers acknowledging funding, percent"),
  kind = c("count", "share", "mean", "mean", "share", "share", "mean", "ratio", "ratio", "median", "count", "mean",
           "index", "index", "index", "index", "index", "index", "share", "share", "share"),
  basis = c("papers", "papers", "papers", "papers", "papers", "authors", "papers", "papers", "papers", "references",
            "keywords", "papers", "papers", "papers", "keywords", "keywords", "keywords", "keywords", "keywords",
            "papers", "papers"),
  source = c("Price (1963); Bornmann & Mutz (2015)", "Subramanyam (1983)", "Lawani (1986)",
             "Ajiferuke, Burrell & Tague (1988)", "Luukkonen, Persson & Sivertsen (1992); Glanzel (2001)",
             "Price & Gursey (1975); Bettencourt et al. (2008)", "Yitzhaki & Ben-Tamar (1991); Dai et al. (2021)",
             "Price (1970)", "Lariviere, Archambault & Gingras (2008)", "Burton & Kebler (1960)",
             "Cobo et al. (2011)", "Cobo et al. (2011)", "Heaps (1978); Milojevic (2015)",
             "Hurlbert (1971); Colwell, Mao & Chang (2004); Milojevic (2015)", "Shannon (1948); Hill (1973); Jost (2006)",
             "Simpson (1949); Hill (1973); Jost (2006)", "Pielou (1966)",
             "Small (1977); Braam, Moed & van Raan (1991); Cobo et al. (2011)", "Cobo et al. (2011)",
             "Piwowar et al. (2018)", "Costas & van Leeuwen (2012)"),
  stringsAsFactors = FALSE
)

# An open-access paper: the field is filled and does not say that the paper is closed.
.ft_open <- function(written) {
  text <- tolower(trimws(as.character(written)))
  ifelse(is.na(text) | !nzchar(text), NA, !text %in% c("closed", "false", "no", "0", "n"))
}

# The distinct keywords expected in `m` papers drawn without replacement from the papers of a year: sample-based
# rarefaction (Hurlbert, 1971, for individuals; Colwell, Mao & Chang, 2004, for samples). `papers_using` is, for
# each keyword, the number of the year's `papers` that use it. A keyword is missed when none of the `m` papers
# drawn uses it: choose(papers - f, m) / choose(papers, m). Exact: nothing is drawn.
.ft_rarefied <- function(papers_using, papers, m) {
  if (papers < m || length(papers_using) == 0L) return(NA_real_)
  sum(1 - exp(lchoose(papers - papers_using, m) - lchoose(papers, m)))
}

# The vocabulary of each year: how large it is, how large for the papers that use it, and how evenly the
# keywords are used. A keyword counts once in a paper, without regard to capitals; the papers of a year are
# those with a keyword. Diversity is that of the keywords' shares of the uses: Hill's numbers of order 1 (the
# exponential of Shannon's entropy) and 2 (the inverse of Simpson's index), the numbers of equally used keywords
# that would be as diverse (Hill, 1973; Jost, 2006), and Pielou's evenness, the entropy over its largest value.
# All grow with the papers of a year except the rarefied count, which is of the same `sample_papers` every year.
.ft_keyword_diversity <- function(keywords, year, years, sep, conf_level, sample_papers = NULL) {
  parts <- strsplit(as.character(keywords), sep, fixed = TRUE)
  used <- data.frame(paper = rep(seq_along(parts), lengths(parts)), year = rep(year, lengths(parts)),
                     keyword = .bb_on_unique(unlist(parts, use.names = FALSE), \(k) tolower(trimws(k))),
                     stringsAsFactors = FALSE)
  used <- unique(used[!is.na(used$year) & used$year %in% years & !is.na(used$keyword) & nzchar(used$keyword), ,
                      drop = FALSE])
  per_paper <- tabulate(used$paper, nbins = length(parts))
  with_keywords <- per_paper > 0L
  papers <- as.numeric(tabulate(match(year[with_keywords], years), nbins = length(years)))
  # The same number of papers every year: the smallest year's, unless one is given.
  m <- sample_papers %||% min(papers[papers > 0])
  by_year <- split(used$keyword, factor(used$year, levels = years))
  measured <- do.call(rbind, Map(\(words, n) {
    if (length(words) == 0L) return(data.frame(distinct = NA_real_, rarefied = NA_real_, hill_1 = NA_real_,
                                                hill_2 = NA_real_, evenness = NA_real_, uses = 0))
    uses <- tabulate(match(words, unique(words)))
    share <- uses / sum(uses)
    entropy <- -sum(share * log(share))
    data.frame(distinct = length(uses), rarefied = .ft_rarefied(uses, n, m), hill_1 = exp(entropy),
               hill_2 = 1 / sum(share^2), evenness = if (length(uses) > 1L) entropy / log(length(uses)) else NA_real_,
               uses = sum(uses))
  }, by_year, papers))
  list(sample_papers = m, series = list(
    keywords = .ft_rows(years, measured$distinct, n = measured$distinct),
    keywords_per_paper = .ft_mean(year, years, ifelse(with_keywords, per_paper, NA_real_), conf_level),
    distinct_keywords_per_paper = .ft_rows(years, ifelse(papers > 0, measured$distinct / papers, NA_real_), n = papers),
    rarefied_keywords = .ft_rows(years, measured$rarefied, n = papers),
    keyword_diversity = .ft_rows(years, measured$hill_1, n = measured$distinct),
    keyword_diversity_2 = .ft_rows(years, measured$hill_2, n = measured$distinct),
    keyword_evenness = .ft_rows(years, measured$evenness, n = measured$distinct)))
}

# The keywords of a year against those of the year before (Cobo et al., 2011, section 3.3, who draw it as Price
# and Gursey drew the authors). The stability index (Small, 1977; Braam, Moed & van Raan, 1991) is the keywords
# the two years share over the keywords of either: shared / (a + b - shared). The new keywords are those of the
# year that the year before did not use, as a share of the keywords of the year. A keyword is told without regard
# to capitals; a year with no keywords, or with none in the year before, has no value.
.ft_keyword_continuity <- function(keywords, year, years, sep, conf_level) {
  parts <- strsplit(as.character(keywords), sep, fixed = TRUE)
  used <- data.frame(year = rep(year, lengths(parts)),
                     keyword = .bb_on_unique(unlist(parts, use.names = FALSE), \(k) tolower(trimws(k))),
                     stringsAsFactors = FALSE)
  used <- unique(used[!is.na(used$year) & !is.na(used$keyword) & nzchar(used$keyword), , drop = FALSE])
  count <- \(rows) as.numeric(tabulate(match(rows$year, years), nbins = length(years)))
  now <- count(used)
  # A keyword of year y is shared when year y - 1 used it too.
  before <- paste(used$year - 1, used$keyword, sep = "\r") %in% paste(used$year, used$keyword, sep = "\r")
  shared <- count(used[before, , drop = FALSE])
  earlier <- as.numeric(tabulate(match(used$year + 1, years), nbins = length(years)))
  known <- now > 0 & earlier > 0
  stability <- ifelse(known, shared / (now + earlier - shared), NA_real_)
  new <- .ft_share(used$year, years, !before, rep(TRUE, nrow(used)), conf_level)
  new[!known, c("value", "conf_low", "conf_high", "part")] <- NA_real_
  list(stability = .ft_rows(years, stability, n = ifelse(known, now + earlier - shared, NA_real_)), new = new)
}

# The rows of every indicator the data can give, stacked: `indicator`, then the
# columns of .ft_rows(). `data` holds every paper (the history of the authors
# is read before the span); `years` are the years reported.
.ft_yearly <- function(data, year, years, conf_level, recent, references, sep, sample_papers = NULL) {
  papers <- nrow(data)
  dated <- !is.na(year)
  has <- \(column) column %in% names(data)
  filled <- \(column) .bb_cell_filled(data[[column]])
  series <- list(papers = .ft_rows(years, .ft_count(year, years, dated), n = .ft_count(year, years, dated)))

  if (has("AU")) {
    # A missing author list is no author, not one: as authorship_collaboration() reads it.
    size <- .bb_tokens(data, "authors", NULL, sep)$per_paper
    authored <- dated & size > 0L
    series$degree_of_collaboration <- .ft_share(year, years, size > 1L, authored, conf_level)
    series$collaborative_index <- .ft_mean(year, years, ifelse(authored, size, NA_real_), conf_level)
    series$collaborative_coefficient <- .ft_mean(year, years, ifelse(authored, 1 - 1 / size, NA_real_), conf_level)
    # An author is new in the year of the first paper the data holds: read among all the years of the data,
    # the years before the span too. The first year of the data has nothing before it.
    long <- .ay_long(data, sep, "field_trends")
    seen <- unique(long[c("author", "year")])
    first <- tapply(seen$year, seen$author, min)
    new <- unname(first[seen$author]) == seen$year
    share <- .ft_share(seen$year, years, new, rep(TRUE, nrow(seen)), conf_level)
    opening <- share$year == min(seen$year)
    share[opening, c("value", "conf_low", "conf_high", "part")] <- NA_real_
    series$first_time_authors <- share
  }
  if (has("AU_CO")) {
    countries <- lengths(.bb_paper_countries(data, sep))
    series$international_collaboration <- .ft_share(year, years, countries > 1L, dated & countries > 0L, conf_level)
  }
  if (references && has("CR") && any(filled("CR"))) {
    cited <- .rf_long(data, "work", sep, "field_status")
    per_paper <- tabulate(cited$paper, nbins = papers)
    series$references_per_paper <- .ft_mean(year, years, ifelse(per_paper > 0L, per_paper, NA_real_), conf_level)
    # Ages as reference_age() reads them: from 0 to 100 years, the rest is a misread year.
    age <- cited$citing_year - cited$cited_year
    aged <- !is.na(age) & age >= 0 & age <= 100
    dated_references <- tabulate(cited$paper[aged], nbins = papers)
    recent_references <- tabulate(cited$paper[aged & age <= recent], nbins = papers)
    ages_of <- rowsum(age[aged], cited$paper[aged])
    summed <- rep(0, papers)
    summed[as.integer(rownames(ages_of))] <- ages_of[, 1L]
    series$price_index <- .ft_ratio(year, years, recent_references, dated_references, conf_level)
    series$mean_reference_age <- .ft_ratio(year, years, summed, dated_references, conf_level, scale = 1, bounded = FALSE)
    by_year <- split(age[aged], factor(cited$citing_year[aged], levels = years))
    series$median_reference_age <- .ft_rows(years, vapply(by_year, \(v) if (length(v)) stats::median(v) else NA_real_,
                                                           numeric(1), USE.NAMES = FALSE),
                                            n = as.numeric(lengths(by_year, use.names = FALSE)))
  }
  if (has("DE") && any(filled("DE"))) {
    spread <- .ft_keyword_diversity(data$DE, year, years, sep, conf_level, sample_papers)
    series[names(spread$series)] <- spread$series
    sample_papers <- spread$sample_papers
    themes <- .ft_keyword_continuity(data$DE, year, years, sep, conf_level)
    series$keyword_stability <- themes$stability
    series$new_keywords <- themes$new
  }
  if (has("open_access") && any(filled("open_access"))) {
    # A paper whose field is empty is not open: the databases leave the field of a closed paper empty.
    open <- .ft_open(data$open_access)
    series$open_access <- .ft_share(year, years, !is.na(open) & open, dated, conf_level)
  }
  funding <- intersect(c("funding_details", "funding_texts"), names(data))
  if (length(funding) > 0L) {
    funded <- Reduce(`|`, lapply(funding, filled))
    if (any(funded)) series$funding_acknowledged <- .ft_share(year, years, funded, dated, conf_level)
  }
  series <- series[intersect(.ft_indicators$indicator, names(series))]
  stacked <- do.call(rbind, unname(Map(\(rows, name) data.frame(indicator = name, rows, stringsAsFactors = FALSE),
                                       series, names(series))))
  rownames(stacked) <- NULL
  attr(stacked, "sample_papers") <- sample_papers
  stacked
}

# What the counts behind an indicator are, in words: `count` of `out_of` in the table of the years.
.ft_counted <- c(
  degree_of_collaboration = "papers with two authors or more, of the papers with authors",
  international_collaboration = "papers with authors in several countries, of the papers with a country",
  first_time_authors = "authors with no earlier paper in the data, of the authors of the year",
  price_index = "recent references, of the references with an age",
  mean_reference_age = "years of age of the references, summed, over the references with an age",
  new_keywords = "keywords not used the year before, of the keywords of the year",
  open_access = "open-access papers, of the papers",
  funding_acknowledged = "papers acknowledging funding, of the papers"
)

# The tables of a set of yearly indicators: `yearly` holds the rows of every indicator (`indicator`, then the
# columns of .ft_rows()), `about` one row per indicator (`indicator`, `section`, `label`, `kind`, `basis`,
# `source`). Returns the trend of each (tested, the p-values adjusted together), the values year by year, and
# for the shares the test on the units themselves.
.ft_assemble <- function(yearly, about, conf_level, adjust, counted = .ft_counted) {
  at <- match(yearly$indicator, about$indicator)
  years_table <- data.frame(section = about$section[at], indicator = yearly$indicator, label = about$label[at],
                            yearly[c("year", "value", "conf_low", "conf_high", "n")], basis = about$basis[at],
                            count = yearly$part, out_of = yearly$whole,
                            counted = ifelse(is.na(yearly$part), NA_character_, unname(counted[yearly$indicator])),
                            stringsAsFactors = FALSE)

  tested <- do.call(rbind, lapply(about$indicator, \(name) {
    rows <- yearly[yearly$indicator == name, , drop = FALSE]
    .ft_trend(rows$year, rows$value, conf_level)
  }))
  alpha <- 1 - conf_level
  tested$p_adjusted <- stats::p.adjust(tested$p_value, method = adjust)
  found <- !is.na(tested$p_adjusted) & tested$p_adjusted < alpha
  # The direction is that of tau: Sen's slope can be zero in a series that rises by steps.
  tested$trend <- ifelse(found, ifelse(tested$tau > 0, "rising", "falling"), "no trend shown")
  tested$trend[is.na(tested$p_adjusted)] <- NA_character_
  # NA when no trend is called, and when the correction was not computed (a year without papers).
  tested$holds <- ifelse(found, tested$serial_p < alpha, NA)
  trends <- data.frame(about[c("section", "indicator", "label", "kind")],
                       tested[c("years", "first_year", "last_year", "first", "last", "slope", "slope_low",
                                "slope_high", "intercept", "tau", "p_value", "exact", "p_adjusted", "serial_ratio",
                                "serial_p", "trend", "holds")],
                       source = about$source, stringsAsFactors = FALSE)

  # No adjustment unless it is asked for: then `p_adjusted` is added and the trend is called on it.
  if (identical(adjust, "none")) trends$p_adjusted <- NULL

  shared <- about[about$kind == "share", , drop = FALSE]
  shares <- if (nrow(shared) > 0L) {
    do.call(rbind, lapply(seq_len(nrow(shared)), \(i) {
      rows <- yearly[yearly$indicator == shared$indicator[i] & !is.na(yearly$value), , drop = FALSE]
      fitted <- .ft_proportion_trend(rows$year, rows$part, rows$whole, conf_level)
      data.frame(indicator = shared$indicator[i], label = shared$label[i], odds_ratio = fitted$odds_ratio,
                 or_low = fitted$low, or_high = fitted$high, dispersion = fitted$dispersion,
                 chi_squared = fitted$chi_squared, p_value = fitted$p_value, stringsAsFactors = FALSE)
    }))
  }
  list(trends = trends, years = years_table, shares = shares)
}

# ---- the verb --------------------------------------------------------------

#' Test trends in the annual indicators of a research field
#'
#' @description
#' Annual indicators describe the development of a research field: output,
#' collaboration, renewal of authors, cited references, keywords and openness.
#' `field_trends()` estimates up to 21 published indicators for each year and
#' tests each annual series for a monotonic trend with the Mann-Kendall test and Sen's slope. Indicators whose column is absent
#' from the data are omitted.
#'
#' @section Indicators:
#' **Output**
#' * `papers`: number of papers.
#'
#' **Collaboration**
#' * `degree_of_collaboration`: percentage of papers with two or more authors,
#'   among papers with authors.
#' * `collaborative_index`: mean number of authors per paper.
#' * `collaborative_coefficient`: \eqn{1 - \mathrm{mean}(1/n)}{1 - mean(1/n)},
#'   with \eqn{n} the number of authors of a paper; from 0 (single-authored
#'   papers only) towards 1.
#' * `international_collaboration`: percentage of papers with authors in two or
#'   more countries, among papers with a country.
#'
#' **Community**
#' * `first_time_authors`: percentage of the authors of the year without a paper
#'   in an earlier year of the data.
#'
#' **References**, with the age of a reference in years, from the cited to the
#' citing year; ages below 0 or above 100 are excluded
#' * `references_per_paper`: mean number of references, among papers with
#'   references.
#' * `price_index`: percentage of references aged at most `recent` years.
#' * `mean_reference_age`: mean age.
#' * `median_reference_age`: median age, the citing half-life.
#'
#' **Themes**, with \eqn{V} distinct author keywords on \eqn{N} papers with
#' keywords, and \eqn{p_k} the proportion of all keyword uses that belong to
#' keyword \eqn{k}
#' * `keywords`: \eqn{V}.
#' * `keywords_per_paper`: mean number of keywords per paper.
#' * `distinct_keywords_per_paper`: \eqn{V / N}. The ratio decreases with
#'   \eqn{N}, because a vocabulary grows more slowly than the texts.
#' * `rarefied_keywords`: expected number of distinct keywords in \eqn{m} papers
#'   (`sample_papers`), the same \eqn{m} in every year.
#' * `keyword_diversity`: \eqn{\exp(H)}{exp(H)}, with Shannon's entropy
#'   \eqn{H = -\sum_k p_k \ln p_k}{H = -sum of p_k log(p_k)}; the effective
#'   number of keywords of order 1.
#' * `keyword_diversity_2`: \eqn{1 / \sum_k p_k^2}{1 / sum of p_k^2}, the inverse
#'   of Simpson's index; the effective number of order 2.
#' * `keyword_evenness`: \eqn{H / \ln V}{H / log(V)}, from 0 to 1.
#' * `keyword_stability`: number of keywords shared with the preceding year,
#'   divided by the number of keywords used in either year; from 0 to 1.
#' * `new_keywords`: percentage of the keywords of the year not used in the
#'   preceding year.
#'
#' The rarefied number of keywords is exact, without random sampling:
#' \deqn{E(m) = \sum_k \left(1 - {N - f_k \choose m} \Big/ {N \choose m}\right),}{
#' E(m) = sum over keywords k of (1 - choose(N - f_k, m) / choose(N, m)),}
#' where \eqn{f_k} is the number of papers with keyword \eqn{k}.
#'
#' **Openness**
#' * `open_access`: percentage of open-access papers.
#' * `funding_acknowledged`: percentage of papers that acknowledge funding.
#'
#' @section Annual estimates:
#' * Percentages of papers, authors or keywords have Wilson score intervals.
#' * Means over papers have t intervals; the interval is `NA` in a year with one
#'   paper.
#' * `price_index` and `mean_reference_age` are ratios of sums over papers. The
#'   interval uses the variance of a ratio estimator, with the paper as the
#'   sampling unit.
#' * The other indicators have no interval.
#'
#' @section Inference:
#' The Mann-Kendall statistic for the annual values \eqn{x_i} of years
#' \eqn{t_i} is
#' \deqn{S = \sum_{t_i < t_j} \mathrm{sign}(x_j - x_i).}{
#' S = sum over the pairs of years t_i < t_j of sign(x_j - x_i).}
#' The p-value is two-sided. It is exact for series of fewer than 50 years
#' without ties, and otherwise from the normal approximation with a
#' tie-corrected variance and a continuity correction. Sen's
#' slope is the median of the slopes between all pairs of years, with a rank-based confidence interval. A trend is
#' reported when the p-value is below `1 - conf_level`, with the direction of
#' Kendall's tau. The method has been applied to annual series of publications.
#'
#' The Hamed-Rao correction for serial dependence multiplies the
#' variance of \eqn{S} by a ratio (`serial_ratio`) estimated from the
#' significant autocorrelations of the ranks of the detrended series. The
#' corrected p-value (`serial_p`) uses the normal approximation.
#'
#' Percentages are also tested on the underlying counts (table `shares`): the
#' Cochran-Armitage test for a linear trend in proportions, and the odds ratio per year from a quasi-binomial logistic
#' regression, with a standard error scaled by the dispersion of the years
#' around the fitted line.
#'
#' P-values are unadjusted by default; `adjust = "BH"` controls the false
#' discovery rate.
#'
#' @section Interpretation:
#' * Sen's slope is the change per year in the unit of the indicator, such as
#'   percentage points for a percentage.
#' * An odds ratio above 1 indicates an increase. In large corpora the
#'   Cochran-Armitage test is significant for very small trends; the odds ratio
#'   and its interval give the size.
#' * Team size, international collaboration, the number of references and open
#'   access increase in science as a whole. An increase
#'   in one field is not sufficient evidence of maturity.
#' * A rising stability index indicates consolidation of the terminology.
#' * Citations are excluded, because citation counts of different publication
#'   years are comparable only with a fixed citation window.
#'
#' @section Assumptions:
#' * The Mann-Kendall test assumes serially independent years. The correction
#'   requires a value in every year between the first and the last, and is
#'   uncertain for short series.
#' * At least four annual values are required for a test. The interval of Sen's
#'   slope is approximate for ten years or fewer.
#' * Incomplete indexing of the most recent years biases the number of papers; `span` and `drop` exclude such years.
#' * Earlier papers are those in the data. `first_time_authors` is `NA` in the
#'   first year and overestimated in the years that follow.
#' * Team size is the number of names on a paper. Two identical names on one
#'   paper count as two in the collaboration indicators and as one in
#'   `first_time_authors`.
#' * Keywords are compared without regard to capitals, and each counts once per
#'   paper. Spelling variants count as different keywords; [keyword_clean()]
#'   merges variants.
#' * A paper with an empty open-access field counts as closed, and a paper with
#'   empty funding fields as unfunded.
#'
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with a year (`PY`). Authors (`AU`), countries
#'   (`AU_CO`), cited references (`CR`), author keywords (`DE`), open access
#'   (`open_access`) and funding (`funding_details`, `funding_texts`) each add
#'   indicators.
#' @param span First and last year of the analysis, such as `c(2000, 2025)`, both
#'   included; `NA` leaves an end open. Papers outside the span and papers
#'   without a year are excluded before the analysis. Default `NULL`, all papers.
#' @param drop Years excluded before the analysis, such as `2026` for an
#'   incomplete year. Default `NULL`.
#' @param conf_level Confidence level of the intervals, between 0 and 1. Default
#'   0.95. A trend is reported when the p-value is below `1 - conf_level`.
#' @param adjust Adjustment of the p-values for the number of tests; a method of
#'   [stats::p.adjust()] such as `"BH"`. Default `"none"`. With an adjustment,
#'   trends are reported from the adjusted p-values.
#' @param recent Maximum age in years of a recent reference, for `price_index`; a
#'   non-negative integer. Default 5.
#' @param references Whether to compute the indicators of the cited references:
#'   `TRUE` (default) or `FALSE`, which is faster for large corpora.
#' @param min_papers Minimum number of papers per year; a positive integer. Years
#'   with fewer papers are excluded from the series, with a message. Default 1.
#' @param sample_papers Number of papers \eqn{m} for the rarefied number of
#'   keywords; a positive integer. Default `NULL`, the smallest annual number of
#'   papers with keywords. Years with fewer papers with keywords have the value
#'   `NA`.
#' @param sep Separator between the values of one cell. Default `";"`.
#' @param cited Cited references of papers read without references: the table of
#'   [reference_read()] or [reference_extract()], read with `id` and matched to
#'   `data` by `id`. Default `NULL`, the references in `data`.
#' @param plot Whether to draw the figure as well: `FALSE` (default), `TRUE`, or
#'   the type of figure, such as `"bar"`.
#'
#' @return A `scientometrics_result` with three tables. `plot()` draws the annual
#'   values with their intervals and Sen's line; `measure` selects indicators or
#'   sections, such as `measure = c("papers", "references")`, and `combined =
#'   FALSE` gives one figure per section.
#'
#'   `get_results(x, "status")`, one row per indicator:
#'   * `section`, `indicator`, `label`: group, name and description;
#'   * `kind`: `"count"`, `"share"`, `"mean"`, `"ratio"`, `"median"` or `"index"`;
#'   * `years`: number of years with a value;
#'   * `first_year`, `last_year`, `first`, `last`: first and last year with a
#'     value, and the values;
#'   * `slope`, `slope_low`, `slope_high`, `intercept`: Sen's slope per year,
#'     confidence interval and intercept of the line;
#'   * `tau`: Kendall's tau-b;
#'   * `p_value`, `exact`: Mann-Kendall p-value, and whether it is exact;
#'     `p_adjusted`, with `adjust`;
#'   * `serial_ratio`, `serial_p`: variance ratio and p-value of the correction
#'     for serial dependence. Both are `NA` when a year is missing; `serial_p` is
#'     also `NA` when the ratio is zero or negative;
#'   * `trend`: `"rising"`, `"falling"` or `"no trend shown"`; `NA` with fewer
#'     than four values;
#'   * `holds`: whether a reported trend remains after the correction; `NA`
#'     without a trend or without `serial_p`;
#'   * `source`: publications that define or use the indicator.
#'
#'   `get_results(x, "years")`, one row per indicator and year:
#'   * `section`, `indicator`, `label`, `year`;
#'   * `value`, `conf_low`, `conf_high`: estimate and confidence interval;
#'   * `n`, `basis`: number and type of units (papers, authors, references or
#'     keywords);
#'   * `count`, `out_of`, `counted`: numerator, denominator and their
#'     description, for percentages and ratios.
#'
#'   `get_results(x, "shares")`, one row per percentage:
#'   * `indicator`, `label`;
#'   * `odds_ratio`, `or_low`, `or_high`: odds ratio per year and confidence
#'     interval;
#'   * `dispersion`: dispersion of the quasi-binomial model;
#'   * `chi_squared`, `p_value`: Cochran-Armitage test, one degree of freedom.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; `data` without rows or
#'   without a year; fewer than four years with `min_papers` papers; no paper of
#'   `data` in `cited`.
#' * Warning `scientometrics_no_converge`: no convergence of the logistic
#'   regression of a percentage; the odds ratio is `NA`.
#' * Message: years excluded by `min_papers`; papers without authors; names repeated
#'   on a paper.
#'
#' @seealso [vocabulary_trends()] and [authorship_trends()] for the keywords and
#'   the authors in depth; [keyword_descriptives()], [authorship_collaboration()], [reference_age()],
#'   [authorship_turnover()] and [field_growth()] for single indicators;
#'   [theme_evolution()] and [keyword_timing()] for the themes.
#'
#' @examples
#' # Twelve papers a year for ten years, whose teams grow with the years.
#' set.seed(1)
#' papers <- data.frame(
#'   year = rep(2012:2021, each = 12),
#'   authors = vapply(rep(seq_len(10), each = 12), \(step) {
#'     paste(sample(LETTERS, sample(seq_len(1 + step %/% 3), 1)), collapse = ";")
#'   }, character(1))
#' )
#' status <- field_trends(papers)
#' status
#' get_results(status, "status")
#' # One indicator year by year: the mean number of authors per paper.
#' team_size <- get_results(status, "years", measure = "collaborative_index")
#' team_size
#' get_results(status, "shares")
#' @export
field_trends <- function(data, span = NULL, conf_level = 0.95, adjust = "none", recent = 5, references = TRUE,
                         min_papers = 1, sample_papers = NULL, sep = ";", cited = NULL) {
  .rf_check_span(span)
  # The papers of `span` are the corpus: nothing of another year is read.
  data <- .bb_cited(.bb_check(data), cited, "field_trends", span)
  .bb_needs(data, "PY")
  .bb_one_string(sep, "sep")
  .bb_whole(recent, "recent", least = 0)
  .bb_whole(min_papers, "min_papers")
  if (!is.null(sample_papers)) .bb_whole(sample_papers, "sample_papers")
  .ft_check_test(conf_level, adjust)
  if (!(isTRUE(references) || isFALSE(references))) .bad_input("`references` must be TRUE or FALSE")
  year <- .bb_years(data$PY)
  per_year <- table(year[!is.na(year)])
  years <- as.numeric(names(per_year))[per_year >= min_papers]
  small <- as.numeric(names(per_year))[per_year < min_papers]
  if (length(small) > 0L) {
    message(sprintf("field_trends: %s with fewer than %s papers %s left out", paste(small, collapse = ", "),
                    format(min_papers), if (length(small) == 1L) "is" else "are"))
  }
  if (length(years) < 4L) {
    .bad_input(sprintf("a trend needs four years or more with papers; the data has %d%s", length(years),
                       if (is.null(span)) "" else " in the span"))
  }
  # A last year with fewer than `min_papers` papers is not reported, and is not read.
  kept <- !is.na(year) & year <= max(years)
  yearly <- .ft_yearly(data[kept, , drop = FALSE], year[kept], years, conf_level, recent, references, sep, sample_papers)
  about <- .ft_indicators[match(unique(yearly$indicator), .ft_indicators$indicator), , drop = FALSE]
  about$label <- sub("RECENT", format(recent), about$label, fixed = TRUE)
  about$label <- sub("SAMPLE", format(attr(yearly, "sample_papers") %||% NA, big.mark = ","), about$label, fixed = TRUE)
  assembled <- .ft_assemble(yearly, about, conf_level, adjust)
  trends <- assembled$trends
  years_table <- assembled$years
  shares <- assembled$shares
  counted <- table(factor(trends$trend, levels = c("rising", "falling", "no trend shown")))
  .bb_result(trends, "field_status", "corpus",
             sprintf("Field status, %s to %s: %d indicators over %d years; %d rising, %d falling, %d with no trend shown",
                     format(min(years)), format(max(years)), nrow(trends), length(years), counted[["rising"]],
                     counted[["falling"]], counted[["no trend shown"]]),
             list(tables = list(years = years_table, shares = shares), conf_level = conf_level, adjust = adjust,
                  sample_papers = attr(yearly, "sample_papers")))
}

# ---- the trend of each entry (keyword_trends()) ------------------------------------

# `conf_level` and `adjust` as the tests take them.
.ft_check_test <- function(conf_level, adjust) {
  if (!(is.numeric(conf_level) && length(conf_level) == 1L && !is.na(conf_level) && conf_level > 0 && conf_level < 1)) {
    .bad_input("`conf_level` must be one number between 0 and 1, such as 0.95")
  }
  .bb_one_string(adjust, "adjust")
  if (!adjust %in% stats::p.adjust.methods) {
    .bad_input(sprintf("`adjust` must be one of %s", paste(sprintf("\"%s\"", stats::p.adjust.methods), collapse = ", ")))
  }
  invisible(NULL)
}

# The share of the papers of a year that name an entry, tested for a trend over the years: the test Marrone
# (2019) and Curiac et al. (2022) apply to the yearly frequency of a topic. One row per entry of `table` (the
# rows of keyword_trends(): `year`, `name`, `papers`), `per_year` being the papers of each year of `span`. Mann-Kendall
# on the yearly shares, Sen's slope in percentage points a year, the p-values adjusted over the entries; and,
# on the papers themselves, the odds ratio a year. A year without papers has no share. NULL with fewer than
# four years: there is nothing to test.
.ft_entry_tests <- function(table, span, per_year, conf_level, adjust) {
  held <- per_year > 0
  if (sum(held) < 4L || nrow(table) == 0L) return(NULL)
  whole <- per_year[held]
  time <- span[held]
  alpha <- 1 - conf_level
  entries <- unique(table$name)
  rows <- lapply(entries, \(entry) {
    # A paper that names an entry twice is one paper of it.
    part <- pmin(table$papers[table$name == entry][held], whole)
    tested <- .ft_trend(time, 100 * part / whole, conf_level)
    odds <- .ft_proportion_trend(time, part, whole, conf_level)
    data.frame(name = entry, papers = sum(part), first_year = tested$first_year, last_year = tested$last_year,
               first_percent = tested$first, last_percent = tested$last, slope = tested$slope,
               slope_low = tested$slope_low, slope_high = tested$slope_high, tau = tested$tau,
               p_value = tested$p_value, serial_p = tested$serial_p, odds_ratio = odds$odds_ratio, or_low = odds$low,
               or_high = odds$high, stringsAsFactors = FALSE)
  })
  tests <- do.call(rbind, rows)
  tests$p_adjusted <- stats::p.adjust(tests$p_value, method = adjust)
  found <- !is.na(tests$p_adjusted) & tests$p_adjusted < alpha
  tests$trend <- ifelse(found, ifelse(tests$tau > 0, "rising", "falling"), "no trend shown")
  tests$holds <- ifelse(found, tests$serial_p < alpha, NA)
  # The fastest risers first, the fastest fallers last; equal slopes by name.
  tests <- tests[order(-tests$slope, tests$name, method = "radix"), c("name", "papers", "first_year", "last_year",
                 "first_percent", "last_percent", "slope", "slope_low", "slope_high", "tau", "p_value", "p_adjusted",
                 "trend", "serial_p", "holds", "odds_ratio", "or_low", "or_high"), drop = FALSE]
  rownames(tests) <- NULL
  if (identical(adjust, "none")) tests$p_adjusted <- NULL
  tests
}

# ---- in words --------------------------------------------------------------

# A value of an indicator as it is read: a count whole, a percentage with a %, the rest to two decimals.
.ft_written <- function(value, kind, label) {
  percent <- grepl("percent", label, fixed = TRUE)
  ifelse(is.na(value), "",
         ifelse(kind == "count", formatC(value, format = "f", digits = 0, big.mark = ","),
                ifelse(percent, sprintf("%.1f%%", value),
                       # A small index (a density of 0.0018) keeps three figures; the rest two decimals.
                       ifelse(abs(value) < 0.1 & value != 0, trimws(formatC(value, format = "fg", digits = 3)),
                              formatC(value, format = "f", digits = 2, big.mark = ",")))))
}

# A value that is not of the year its column names (an indicator whose first value comes a year later than
# the others) says its year: "75.2%, in 2014".
.ft_in_year <- function(written, year, end) {
  if (all(is.na(year))) return(written)
  column <- end(year, na.rm = TRUE)
  ifelse(!is.na(year) & year != column & nzchar(written), sprintf("%s, in %s", written, format(year)), written)
}

# A share with the counts it is made of: "330 of 1,297 (25.4%)". The other values as .ft_written() gives them.
.ft_with_counts <- function(x, table, year) {
  years <- x$years
  at <- match(paste(table$indicator, year), paste(years$indicator, years$year))
  value <- ifelse(is.na(at), NA_real_, years$value[at])
  written <- .ft_written(value, table$kind, table$label)
  counted <- table$kind == "share" & !is.na(at) & !is.na(years$count[at]) & !is.na(years$out_of[at])
  whole <- \(v) formatC(v, format = "f", digits = 0, big.mark = ",")
  ifelse(counted, sprintf("%s of %s (%s)", whole(years$count[at]), whole(years$out_of[at]), written), written)
}

.ft_p <- function(p) ifelse(is.na(p), "", ifelse(p < 0.001, "< 0.001", sprintf("%.3f", p)))

# The trends in words, one row per indicator: what print() and a document show.
.ft_lines <- function(x) {
  table <- .bb_main(x)
  level <- 100 * attr(x, "describe")$conf_level
  signed <- \(v) trimws(formatC(v, format = "fg", digits = 3, flag = "+"))
  plain <- \(v) trimws(formatC(v, format = "fg", digits = 3))
  change <- ifelse(is.na(table$slope), "",
                   sprintf("%s (%s to %s)", signed(table$slope), plain(table$slope_low), plain(table$slope_high)))
  trend <- ifelse(is.na(table$trend), "too few years",
                  ifelse(!is.na(table$holds) & !table$holds, paste0(table$trend, ", not after the correction"), table$trend))
  lines <- data.frame(section = table$section, indicator = table$label,
                      first = .ft_in_year(.ft_with_counts(x, table, table$first_year), table$first_year, min),
                      last = .ft_in_year(.ft_with_counts(x, table, table$last_year), table$last_year, max),
                      change = change, p = .ft_p(table$p_adjusted %||% table$p_value), trend = trend, stringsAsFactors = FALSE)
  names(lines)[names(lines) == "first"] <- format(min(table$first_year, na.rm = TRUE))
  names(lines)[names(lines) == "last"] <- format(max(table$last_year, na.rm = TRUE))
  names(lines)[names(lines) == "change"] <- sprintf("change a year (%s%% interval)", format(level))
  adjust <- attr(x, "describe")$adjust %||% "none"
  names(lines)[names(lines) == "p"] <- if (identical(adjust, "none")) "p" else sprintf("adjusted p (%s)", adjust)
  lines
}

# What a status result says beside its table, in the console and in a document alike (.bb_notes()): `above`
# the table how the trends are tested, `below` it what could not be computed.
.ft_notes <- function(x) {
  about <- attr(x, "describe")
  adjusted <- !identical(about$adjust %||% "none", "none")
  above <- c(sprintf("Mann-Kendall test of each yearly series%s; a trend is called when p is below %s.",
                     if (adjusted) sprintf(", p adjusted together (%s)", about$adjust) else ", p not adjusted for the number of tests",
                     format(1 - about$conf_level)),
             "Change a year: Sen's slope. A value of another year than its column says its year.")
  # A trend that was found and whose correction for serial dependence could not be computed is said, once.
  status <- .bb_main(x)
  called <- !is.na(status$trend) & status$trend %in% c("rising", "falling")
  unread <- called & is.na(status$serial_p)
  below <- if (any(unread)) {
    sprintf("The correction for serial dependence (Hamed and Rao) was not computed for %s: a year in the span has no value. `span` over years that all have one gives it.",
            if (all(unread[called])) "these trends" else sprintf("%d of the trends", sum(unread)))
  }
  list(above = above, below = as.character(below))
}

.ft_print <- function(x) {
  lines <- .ft_lines(x)
  notes <- .bb_notes(x)
  cat(paste0(notes$above, "\n"), sep = "")
  body <- lines[setdiff(names(lines), "section")]
  widths <- vapply(body, \(column) max(nchar(column)), integer(1))
  widths <- pmax(widths, nchar(names(body)))
  # The indicator and the last two columns to the left, the numbers to the right.
  to_left <- c(TRUE, FALSE, FALSE, FALSE, TRUE, TRUE)
  row <- \(cells) {
    padded <- mapply(\(cell, width, left) formatC(cell, width = width, flag = if (left) "-" else ""), cells, widths, to_left)
    sub("[[:space:]]+$", "", paste0("  ", paste(padded, collapse = "  ")))
  }
  invisible(lapply(unique(lines$section), \(section) {
    inside <- lines$section == section
    cat("\n", section, "\n", sep = "")
    cat(row(c("", names(body)[-1L])), sep = "\n")
    cat(vapply(which(inside), \(i) row(unlist(body[i, ], use.names = FALSE)), character(1)), sep = "\n")
  }))
  if (length(notes$below) > 0L) cat(paste0("\n", notes$below, "\n"), sep = "")
  further <- setdiff(names(x), names(x)[1L])
  cat(sprintf("\nEvery number: get_results(x, \"%s\"); also %s.\n", names(x)[1L],
              paste(sprintf("get_results(x, \"%s\")", further), collapse = ", ")))
  invisible(x)
}

# ---- the figure ------------------------------------------------------------

# Every indicator over the years: the values with their intervals, and Sen's
# line (dashed), each in a panel of its own named by the indicator and its trend.
# The indicators of each section, of those `measure` names (all by default): a list named by section.
.ft_sections <- function(x, measure = NULL) {
  years <- x$years
  indicators <- unique(years$indicator)
  sections <- years$section[match(indicators, years$indicator)]
  if (!is.null(measure)) {
    kept <- .ft_measured(measure, indicators, sections)
    indicators <- indicators[kept]
    sections <- sections[kept]
  }
  split(indicators, factor(sections, levels = unique(sections)))
}

# A section or indicator in lowercase, as it is written in `measure`: "References" is "references".
.ft_one_word <- function(names) gsub("[^a-z0-9]+", "_", tolower(trimws(names)))

# Which indicators `measure` names, by indicator or by section. Every section has a one-word name, written
# in lowercase ("references"); its printed heading ("References") is read as the same.
.ft_measured <- function(measure, indicators, sections) {
  if (!is.character(measure) || anyNA(measure)) .bad_input("`measure` must name indicators or sections")
  wanted <- .ft_one_word(measure)
  unknown <- measure[!(wanted %in% c(.ft_one_word(indicators), .ft_one_word(sections)))]
  if (length(unknown) > 0L) {
    .bad_input(sprintf("`measure` names no indicator or section: %s. Indicators: %s. Sections: %s",
                       paste(unknown, collapse = ", "), paste(indicators, collapse = ", "),
                       paste(unique(.ft_one_word(sections)), collapse = ", ")))
  }
  .ft_one_word(indicators) %in% wanted | .ft_one_word(sections) %in% wanted
}

# The run of consecutive years each row belongs to, one number per row: rows of one `series` whose years follow
# each other year by year share a run, and a year that is missing (or another series) starts a new one. The rows
# can come in any order. Used to draw a line or a band that stops at a gap.
.ft_runs <- function(series, year) {
  if (length(year) == 0L) return(integer(0))
  code <- match(series, unique(series))
  at <- order(code, year, method = "radix")
  starts <- c(TRUE, code[at][-1L] != code[at][-length(at)] | abs(diff(year[at]) - 1) > 1e-8)
  runs <- integer(length(at))
  runs[at] <- cumsum(starts)
  runs
}

.bb_plot_field_status <- function(table, about, measure = NULL) {
  years <- about$tables$years
  # The rows of the main table are in the order of the indicators of `years`.
  indicators <- unique(years$indicator)
  if (!is.null(measure)) {
    kept <- .ft_measured(measure, indicators, years$section[match(indicators, years$indicator)])
    table <- table[kept, , drop = FALSE]
    indicators <- indicators[kept]
    years <- years[years$indicator %in% indicators, , drop = FALSE]
  }
  at <- match(years$indicator, indicators)
  # The panel names the indicator only: whether a series rises is for the reader of the tested table to say.
  years$panel <- factor(years$label, levels = unique(years$label))
  years$fitted <- table$intercept[at] + table$slope[at] * years$year
  # A straight line passes the bounds its indicator cannot: it is drawn within them, not below 0 for a value that
  # is never negative, nor above 100 for a percentage.
  never_negative <- stats::ave(years$value, years$indicator, FUN = \(v) all(v >= 0, na.rm = TRUE)) > 0
  years$fitted[never_negative] <- pmax(years$fitted[never_negative], 0)
  percent <- grepl("percent", years$label, ignore.case = TRUE)
  years$fitted[percent] <- pmin(years$fitted[percent], 100)
  # A year without a value is a gap, not a point on the way from the year before to the year after: the line
  # joins runs of consecutive measured years only, and so does the band, which has runs of its own, since a year
  # can have a value and no interval. A year measured alone is a point, and its interval a vertical line.
  measured <- years[!is.na(years$value), , drop = FALSE]
  measured$run <- .ft_runs(measured$indicator, measured$year)
  rolling <- .bb_drawing$rolling
  if (!is.null(rolling)) {
    # The mean of `rolling` years centred on each year, within a run of consecutive measured years.
    measured$rolled <- .bb_rolled(measured$value, paste(measured$indicator, measured$run), rolling, measured$year)
    .bb_drawing$rolled <- TRUE
  }
  banded <- measured[!is.na(measured$conf_low) & !is.na(measured$conf_high), , drop = FALSE]
  banded$run <- .ft_runs(banded$indicator, banded$year)
  alone <- \(rows) !(rows$run %in% rows$run[duplicated(rows$run)])
  # With a rolling mean the yearly line is drawn faint, and the mean over it in black, thicker.
  yearly_alpha <- if (is.null(rolling)) 1 else 0.35
  figure <- ggplot2::ggplot(measured, ggplot2::aes(x = .data$year)) +
    ggplot2::geom_ribbon(data = banded[!alone(banded), , drop = FALSE],
                         ggplot2::aes(ymin = .data$conf_low, ymax = .data$conf_high, group = .data$run),
                         fill = .bb_palette[6L], alpha = 0.35) +
    ggplot2::geom_linerange(data = banded[alone(banded), , drop = FALSE],
                            ggplot2::aes(ymin = .data$conf_low, ymax = .data$conf_high),
                            colour = .bb_palette[6L], alpha = 0.6, linewidth = .bb_lw(1.2)) +
    # The fitted trend is a model's line, straight through every year, measured or not: dashed, in a colour of
    # its own, so that it is not read as observations.
    ggplot2::geom_line(data = measured[!is.na(measured$fitted), , drop = FALSE], ggplot2::aes(y = .data$fitted),
                       colour = .bb_palette[4L], linewidth = .bb_lw(0.7), linetype = "dashed") +
    ggplot2::geom_line(data = measured[!alone(measured), , drop = FALSE],
                       ggplot2::aes(y = .data$value, group = .data$run), colour = .bb_palette[1L],
                       linewidth = .bb_lw(0.7), alpha = yearly_alpha) +
    ggplot2::geom_point(ggplot2::aes(y = .data$value), colour = .bb_palette[1L], size = 1.4, alpha = yearly_alpha) +
    ggplot2::facet_wrap(ggplot2::vars(.data$panel), scales = "free_y", ncol = min(3L, length(indicators)),
                        labeller = ggplot2::label_wrap_gen(width = 34L)) +
    .bb_year_axis(n = 4L) +
    ggplot2::scale_y_continuous(labels = \(v) format(v, big.mark = ",", trim = TRUE)) +
    ggplot2::labs(x = NULL, y = NULL) +
    .bb_theme() + .bb_panel_titles() +
    ggplot2::theme(strip.text = ggplot2::element_text(hjust = 0))
  if (is.null(rolling)) return(figure)
  figure +
    ggplot2::geom_line(data = measured[!is.na(measured$rolled), , drop = FALSE],
                       ggplot2::aes(y = .data$rolled, group = paste(.data$indicator, .data$run)),
                       colour = "#000000", linewidth = .bb_lw(1.1)) +
    ggplot2::labs(caption = sprintf("Black line: the mean of %d years centred on each year; faint: each year.", rolling))
}
