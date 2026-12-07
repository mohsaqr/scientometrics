# The status of a field by its keywords: the indicators of the keyword
# literature, year by year for the field and one by one for its keywords.
#
# The sources of every indicator, with the definitions as their authors give
# them, are in research_notes/Keyword indicators/. The statistics of the
# trends are those of field_trends() (R/field_status.R).

# ---- the indicators of the field -------------------------------------------

# What the counts behind an indicator are, in words.
.ks_counted <- c(
  papers_with_keywords = "papers with keywords, of the papers",
  single_use_keywords = "keywords used in one paper only, of the keywords of the year",
  new_keywords = "keywords never used in an earlier year, of the keywords of the year",
  keywords_not_used_the_year_before = "keywords not used the year before, of the keywords of the year",
  new_pairs = "pairs never used together in an earlier year, of the pairs of the year"
)

# One row per indicator: where it is shown, what it is in words, how a year's
# value is made (`kind`), what it rests on (`basis`) and who defined it.
.ks_indicators <- data.frame(
  indicator = c("keywords", "keywords_per_paper", "papers_with_keywords", "type_token_ratio", "rarefied_keywords",
                "single_use_keywords", "zipf_exponent", "top_turnover",
                "gini", "repeat_rate", "consensus", "keyword_diversity", "keyword_diversity_2",
                "new_keywords", "keywords_not_used_the_year_before", "keyword_stability", "rapid_discovery",
                "core_stability", "divergence",
                "pairs", "pairs_per_keyword", "density", "clustering", "largest_component", "new_pairs"),
  section = c(rep("Size", 5L), rep("Distribution", 3L), rep("Concentration", 5L),
              rep("Continuity", 6L), rep("Network", 6L)),
  label = c("Distinct keywords (size of the vocabulary)", "Keywords per paper", "Papers with keywords, percent",
            "Distinct keywords per use (type-token ratio)", "Distinct keywords expected in SAMPLE papers (rarefied)",
            "Keywords used in one paper only, percent of the year's keywords", "Zipf exponent of the keyword frequencies",
            "Turnover of the TOP most used keywords, percent",
            "Gini coefficient of the keyword frequencies", "Repeat rate (Simpson, Herfindahl)",
            "Consensus (1 - entropy over its largest value)",
            "Effective number of keywords (Hill 1, exp of Shannon's entropy)",
            "Effective number of keywords (Hill 2, inverse of the repeat rate)",
            "Keywords new to the field, percent of the year's keywords",
            "Keywords not used the year before, percent of the year's keywords",
            "Keywords shared with the year before (stability index)",
            "Rapid discovery (1 - cosine of the keywords present, year on year)",
            "Stability of the core (cosine of the keyword frequencies, year on year)",
            "Divergence from the year before (Jensen-Shannon, 0 to 1)",
            "Pairs of keywords used together (links)", "Links per keyword (average degree)",
            "Density of the keyword network", "Clustering coefficient of the keyword network",
            "Keywords in the largest component, percent", "Pairs new to the field, percent of the year's pairs"),
  kind = c("count", "mean", "share", "index", "index", "share", "index", "index",
           "index", "index", "index", "index", "index",
           "share", "share", "index", "index", "index", "index",
           "count", "index", "index", "index", "index", "share"),
  basis = c("keywords", "papers", "papers", "keywords", "papers", "keywords", "keywords", "keywords",
            "keywords", "keywords", "keywords", "keywords", "keywords",
            "keywords", "keywords", "keywords", "keywords", "keywords", "keywords",
            "pairs", "keywords", "keywords", "keywords", "keywords", "pairs"),
  source = c("Zhang et al. (2008); Cobo et al. (2011)", "Fire & Guestrin (2019); Gonzalez et al. (2018)",
             "Fire & Guestrin (2019)", "Berube et al. (2018)",
             "Hurlbert (1971); Colwell, Mao & Chang (2004), as the fixed quota of Milojevic (2015)",
             "Zhang et al. (2008)", "Zhang et al. (2008); Isenberg et al. (2017)", "Bentley (2008)",
             "Leydesdorff & Rafols (2011)", "Simpson (1949); Rousseau (2018)", "Evans, Gomez & McFarland (2016)",
             "Shannon (1948); Hill (1973); Jost (2006)", "Hill (1973); Jost (2006); Rousseau (2018)",
             "Bentley (2008); Gonzalez et al. (2018)", "Cobo et al. (2011)",
             "Small (1977); Braam, Moed & van Raan (1991); Cobo et al. (2011)",
             "Evans, Gomez & McFarland (2016)", "Evans, Gomez & McFarland (2016)",
             "Hall, Jurafsky & Manning (2008)",
             "Radhakrishnan et al. (2017)", "Radhakrishnan et al. (2017)", "Uddin, Khan & Baur (2015)",
             "Watts & Strogatz (1998); Radhakrishnan et al. (2017)",
             "Bettencourt, Kaiser & Kaur (2009), who follow it in co-authorship networks",
             "Boudreau et al. (2016); Hofstra et al. (2020)"),
  stringsAsFactors = FALSE
)

# The keywords of the papers, one row per keyword of a paper: `paper`, `year`
# and `key`, the keyword without regard to capitals or the spaces around it. A
# keyword written twice in a paper counts once. `label` gives each key as it
# was first written.
.ks_used <- function(cells, year, sep) {
  parts <- strsplit(as.character(cells), sep, fixed = TRUE)
  written <- trimws(unlist(parts, use.names = FALSE))
  used <- data.frame(paper = rep(seq_along(parts), lengths(parts)), year = rep(year, lengths(parts)),
                     key = tolower(written), stringsAsFactors = FALSE)
  filled <- !is.na(used$key) & nzchar(used$key) & !is.na(used$year)
  written <- written[filled]
  used <- used[filled, , drop = FALSE]
  once <- !duplicated(used[c("paper", "key")])
  list(used = used[once, , drop = FALSE], label = tapply(written, used$key, \(forms) forms[1L]))
}

# The measures of the keywords of one year from the papers that use each
# (`uses`, named by keyword): how they are spread. Every definition is that of
# its source; where a source left a choice, it is said.
.ks_spread <- function(uses) {
  none <- c(type_token_ratio = NA_real_, single_use = NA_real_, zipf_exponent = NA_real_, gini = NA_real_,
            repeat_rate = NA_real_, consensus = NA_real_, hill_1 = NA_real_, hill_2 = NA_real_)
  distinct <- length(uses)
  if (distinct == 0L) return(none)
  share <- uses / sum(uses)
  entropy <- -sum(share * log(share))
  ranked <- sort(as.numeric(uses), decreasing = TRUE)
  # Zipf (Zhang et al., 2008, eq. 3): frequency = rank^-alpha, alpha by least squares on the logarithms.
  log_rank <- log(seq_len(distinct))
  log_uses <- log(ranked)
  spread_rank <- sum((log_rank - mean(log_rank))^2)
  zipf <- if (distinct >= 3L && spread_rank > 0) -sum((log_rank - mean(log_rank)) * (log_uses - mean(log_uses))) / spread_rank else NA_real_
  # Gini (Leydesdorff & Rafols, 2011, eq. 3), the keywords in ascending order of use.
  rising <- rev(ranked)
  gini <- sum((2 * seq_len(distinct) - distinct - 1) * rising) / (distinct * sum(rising))
  c(type_token_ratio = distinct / sum(uses), single_use = sum(uses == 1), zipf_exponent = zipf, gini = gini,
    repeat_rate = sum(share^2),
    # Evans et al. (2016, eq. 1): one minus the entropy over the entropy of equal use, log V.
    consensus = if (distinct > 1L) 1 - entropy / log(distinct) else NA_real_,
    hill_1 = exp(entropy), hill_2 = 1 / sum(share^2))
}

# The keywords of a year against those of the year before, both as the papers
# that use each keyword (named by keyword). NA where there is no year before.
.ks_against <- function(now, before, top) {
  none <- c(shared = NA_real_, stability = NA_real_, rapid_discovery = NA_real_, core_stability = NA_real_,
            divergence = NA_real_, top_turnover = NA_real_)
  if (length(now) == 0L || length(before) == 0L) return(none)
  both <- intersect(names(now), names(before))
  shared <- length(both)
  # The most used keywords, ties by the alphabet: the share of the list that is not on the list of the year before.
  leading <- \(uses) utils::head(names(uses)[order(-uses, names(uses), method = "radix")], top)
  turnover <- if (min(length(now), length(before)) >= top) 100 * (top - length(intersect(leading(now), leading(before)))) / top else NA_real_
  # Jensen-Shannon divergence of the two distributions of use, with logarithms to base 2: from 0 (the same) to 1.
  all_keys <- union(names(now), names(before))
  p <- q <- stats::setNames(numeric(length(all_keys)), all_keys)
  p[names(now)] <- now / sum(now)
  q[names(before)] <- before / sum(before)
  middle <- (p + q) / 2
  part <- \(d) sum(ifelse(d > 0, d * log2(d / middle), 0))
  c(shared = shared,
    stability = shared / (length(now) + length(before) - shared),
    # Evans et al. (2016, eq. 2): one minus the cosine of presence; the cosine of two sets is shared / sqrt(a b).
    # The two sizes are multiplied as doubles: as integers the product passes the integer range from 46,341
    # keywords in each year, and the indicator was NA.
    rapid_discovery = 1 - shared / sqrt(as.numeric(length(now)) * as.numeric(length(before))),
    core_stability = sum(now[both] * before[both]) / sqrt(sum(now^2) * sum(before^2)),
    divergence = (part(p) + part(q)) / 2,
    top_turnover = turnover)
}

# The pairs of keywords of the same paper, one row per pair of a paper: `year`
# and `code`, a number that tells the pair. A paper with k keywords gives
# k (k - 1) / 2 pairs.
.ks_pairs <- function(used) {
  code <- match(used$key, unique(used$key))
  base <- max(code) + 1
  by_paper <- split(code, used$paper)
  year_of <- used$year[!duplicated(used$paper)]
  names(year_of) <- unique(used$paper)
  several <- lengths(by_paper) > 1L
  pairs <- lapply(by_paper[several], \(codes) {
    codes <- sort(codes)
    both <- utils::combn(codes, 2L)
    both[1L, ] * base + both[2L, ]
  })
  data.frame(year = rep(unname(year_of[names(pairs)]), lengths(pairs)), code = unlist(pairs, use.names = FALSE),
             base = if (length(pairs)) base else numeric(0))
}

# The network of the keywords of one year: its links, and, with igraph, how
# clustered it is and how much of it hangs together. `keywords` is the number
# of keywords of the year (those of papers with one keyword have no link).
.ks_network <- function(codes, base, keywords) {
  links <- unique(codes)
  measured <- c(pairs = length(links), pairs_per_keyword = if (keywords > 0) 2 * length(links) / keywords else NA_real_,
                density = if (keywords > 1) 2 * length(links) / (keywords * (keywords - 1)) else NA_real_,
                clustering = NA_real_, largest_component = NA_real_)
  if (length(links) == 0L || !requireNamespace("igraph", quietly = TRUE)) return(measured)
  ends <- cbind(links %/% base, links %% base)
  graph <- igraph::graph_from_edgelist(matrix(match(ends, unique(as.vector(ends))), ncol = 2L), directed = FALSE)
  measured[["clustering"]] <- igraph::transitivity(graph, type = "global")
  measured[["largest_component"]] <- 100 * max(igraph::components(graph)$csize) / keywords
  measured
}

# A share in percent with Wilson's interval, from the counts of each year.
.ks_share <- function(years, part, whole, conf_level) {
  some <- !is.na(part) & !is.na(whole) & whole > 0
  interval <- .ft_wilson(ifelse(some, part, 0), ifelse(some, whole, 1), conf_level)
  .ft_rows(years, ifelse(some, 100 * part / whole, NA_real_), ifelse(some, 100 * interval$low, NA_real_),
           ifelse(some, 100 * interval$high, NA_real_), ifelse(some, whole, NA_real_),
           ifelse(some, part, NA_real_), ifelse(some, whole, NA_real_))
}

# Every indicator of the field for every year of `years`, stacked. `used` holds
# the keywords of all the papers up to the last year (the history of a keyword
# is read before the span); `papers_of_year` the papers of each year of
# `years`, with or without keywords.
.ks_yearly <- function(used, per_paper, year, years, papers_of_year, conf_level, top, sample_papers) {
  inside <- used[used$year %in% years, , drop = FALSE]
  uses_of <- lapply(split(used$key, factor(used$year, levels = sort(unique(c(years, years - 1))))), \(keys) {
    counted <- table(keys)
    stats::setNames(as.numeric(counted), names(counted))
  })
  now <- uses_of[as.character(years)]
  before <- uses_of[as.character(years - 1)]
  with_keywords <- per_paper > 0L
  papers <- as.numeric(tabulate(match(year[with_keywords], years), nbins = length(years)))
  distinct <- as.numeric(lengths(now))
  m <- sample_papers %||% min(papers[papers > 0])
  spread <- vapply(now, .ks_spread, numeric(8))
  against <- vapply(seq_along(years), \(k) .ks_against(now[[k]], before[[k]], top), numeric(6))
  # A keyword, or a pair, is new to the field in the year the data first holds it; the first year of the data
  # has nothing before it.
  opening <- min(used$year)
  first_use <- tapply(used$year, used$key, min)
  new_keywords <- as.numeric(tabulate(match(first_use[first_use %in% years], years), nbins = length(years)))
  new_keywords[years == opening] <- NA_real_
  pairs <- .ks_pairs(used)
  linked <- pairs[pairs$year %in% years, , drop = FALSE]
  base <- if (nrow(pairs)) pairs$base[1L] else 1
  network <- vapply(seq_along(years), \(k) {
    .ks_network(linked$code[linked$year == years[k]], base, distinct[k])
  }, numeric(5))
  first_pair <- if (nrow(pairs)) tapply(pairs$year, pairs$code, min) else numeric(0)
  new_pairs <- as.numeric(tabulate(match(first_pair[first_pair %in% years], years), nbins = length(years)))
  new_pairs[years == opening] <- NA_real_
  index <- \(value, n = distinct) .ft_rows(years, ifelse(is.finite(value), value, NA_real_), n = n)
  not_before <- distinct - against["shared", ]
  series <- list(
    keywords = .ft_rows(years, ifelse(distinct > 0, distinct, NA_real_), n = distinct),
    keywords_per_paper = .ft_mean(year, years, ifelse(with_keywords, per_paper, NA_real_), conf_level),
    papers_with_keywords = .ks_share(years, papers, papers_of_year, conf_level),
    type_token_ratio = index(spread["type_token_ratio", ]),
    rarefied_keywords = index(vapply(seq_along(years), \(k) .ft_rarefied(now[[k]], papers[k], m), numeric(1)), papers),
    single_use_keywords = .ks_share(years, spread["single_use", ], distinct, conf_level),
    zipf_exponent = index(spread["zipf_exponent", ]),
    top_turnover = index(against["top_turnover", ]),
    gini = index(spread["gini", ]),
    repeat_rate = index(spread["repeat_rate", ]),
    consensus = index(spread["consensus", ]),
    keyword_diversity = index(spread["hill_1", ]),
    keyword_diversity_2 = index(spread["hill_2", ]),
    new_keywords = .ks_share(years, new_keywords, distinct, conf_level),
    keywords_not_used_the_year_before = .ks_share(years, not_before, ifelse(is.na(not_before), NA_real_, distinct), conf_level),
    keyword_stability = index(against["stability", ]),
    rapid_discovery = index(against["rapid_discovery", ]),
    core_stability = index(against["core_stability", ]),
    divergence = index(against["divergence", ]),
    pairs = .ft_rows(years, network["pairs", ], n = network["pairs", ]),
    pairs_per_keyword = index(network["pairs_per_keyword", ]),
    density = index(network["density", ]),
    clustering = index(network["clustering", ]),
    largest_component = index(network["largest_component", ]),
    new_pairs = .ks_share(years, new_pairs, ifelse(is.na(new_pairs), NA_real_, network["pairs", ]), conf_level))
  # An indicator without a value in any year is left out (the network measures without igraph).
  series <- series[vapply(series, \(rows) any(!is.na(rows$value)), logical(1))]
  stacked <- do.call(rbind, unname(Map(\(rows, name) data.frame(indicator = name, rows, stringsAsFactors = FALSE),
                                       series, names(series))))
  rownames(stacked) <- NULL
  attr(stacked, "sample_papers") <- m
  stacked
}

# ---- the keywords, one by one ----------------------------------------------

# The emergence score of Porter, Garner, Carley and Newman (2019, section
# 2.2.3) on a window of ten years: three base years and seven active ones.
# `r` holds the papers that use each keyword (keywords x 10 years), `d` the
# papers of each year. Returns the score and whether the keyword is a
# candidate: used in 3 years or more and 7 papers or more, at least twice as
# often in the active years as in the base years, and in fewer than 15% of the
# papers of the base years.
.ks_escore <- function(r, d) {
  base <- 1:3
  active <- 4:10
  a <- r[, active, drop = FALSE]
  da <- d[active]
  rooted <- \(columns) rowSums(a[, columns, drop = FALSE]) / sum(sqrt(da[columns]))
  active_trend <- rooted(5:7) - rooted(1:3)
  recent_trend <- 10 * (rooted(6:7) - rooted(4:5))
  slope <- 10 * ((a[, 7L] / sqrt(da[7L]) - a[, 4L] / sqrt(da[4L])) / 3)
  in_base <- rowSums(r[, base, drop = FALSE])
  in_active <- rowSums(a)
  candidate <- rowSums(r > 0) >= 3 & rowSums(r) >= 7 & in_active >= 2 * in_base & in_base / sum(d[base]) < 0.15
  list(escore = 2 * active_trend + recent_trend + slope, candidate = candidate)
}

# Has the keyword more than one author who does not share the same set of its
# papers (the "community" of Porter et al., 2019)? `authors` holds the authors
# of each paper, `papers` the papers that use the keyword.
.ks_community <- function(authors, papers) {
  written <- authors[papers]
  by_author <- split(rep(papers, lengths(written)), unlist(written, use.names = FALSE))
  length(unique(lapply(by_author, sort))) > 1L
}

# The rows of .ft_entry_tests() for keywords that cannot be tested: their papers, and no trend.
.ks_untested <- function(followed, papers, adjust) {
  none <- rep(NA_real_, length(followed))
  tests <- data.frame(name = followed, papers = unname(papers), first_percent = none, last_percent = none, slope = none,
                      slope_low = none, slope_high = none, tau = none, p_value = none, p_adjusted = none,
                      trend = NA_character_, serial_p = none, holds = NA, odds_ratio = none, or_low = none,
                      or_high = none, stringsAsFactors = FALSE)
  if (identical(adjust, "none")) tests$p_adjusted <- NULL
  tests
}

# One row per keyword followed: its years of use, its trend, its burst and its
# emergence. `followed` are the keys, most used first.
.ks_keywords <- function(used, followed, label, years, papers, authors, conf_level, adjust, s, gamma) {
  inside <- used[used$year %in% years & used$key %in% followed, , drop = FALSE]
  r <- unclass(table(factor(inside$key, levels = followed), factor(inside$year, levels = years)))
  counted <- data.frame(year = rep(years, times = length(followed)), name = rep(followed, each = length(years)),
                        papers = as.vector(t(r)), stringsAsFactors = FALSE)
  # Fewer than four years with keywords give no test: the keywords keep their rows, without a trend.
  tests <- .ft_entry_tests(counted, years, papers, conf_level, adjust) %||% .ks_untested(followed, rowSums(r), adjust)
  at <- match(tests$name, followed)
  # The years of all the papers that use the keyword, the years before the span too.
  when <- split(used$year[used$key %in% followed], factor(used$key[used$key %in% followed], levels = followed))
  age <- vapply(when, \(v) c(min(v), stats::quantile(v, c(0.25, 0.5, 0.75), names = FALSE, type = 7), mean(v)), numeric(5))
  share <- 100 * sweep(r, 2L, ifelse(papers > 0, papers, NA_real_), "/")
  # Marrone (2020): the last year against the years before it, in their standard deviations.
  earlier <- share[, -ncol(share), drop = FALSE]
  spread <- apply(earlier, 1L, stats::sd, na.rm = TRUE)
  z_score <- ifelse(spread > 0, (share[, ncol(share)] - rowMeans(earlier, na.rm = TRUE)) / spread, NA_real_)
  # Kleinberg (2003, section 4): the strongest burst of each keyword.
  d <- matrix(papers, nrow(r), ncol(r), byrow = TRUE)
  found <- .rf_burst_states(pmin(r, d), d, s, gamma)
  runs <- .rf_runs(found$states)
  runs$weight <- vapply(seq_len(nrow(runs)), \(i) sum(found$gain[runs$row[i], seq(runs$first[i], runs$last[i])]), numeric(1))
  runs <- runs[order(runs$row, -runs$weight), , drop = FALSE]
  strongest <- runs[!duplicated(runs$row), , drop = FALSE]
  burst <- strongest[match(seq_along(followed), strongest$row), , drop = FALSE]
  # Porter et al. (2019): the last ten years, when the span holds ten years in a row.
  window <- utils::tail(seq_along(years), 10L)
  scored <- if (length(years) >= 10L && all(diff(years[window]) == 1)) {
    found_e <- .ks_escore(r[, window, drop = FALSE], papers[window])
    community <- if (is.null(authors)) rep(TRUE, length(followed)) else {
      recent <- inside[inside$year %in% years[window], , drop = FALSE]
      vapply(followed, \(key) .ks_community(authors, recent$paper[recent$key == key]), logical(1))
    }
    list(escore = found_e$escore, emergent = found_e$candidate & community & found_e$escore > 1.77)
  } else {
    list(escore = rep(NA_real_, length(followed)), emergent = rep(NA, length(followed)))
  }
  table <- data.frame(keyword = unname(label[tests$name]), papers = tests$papers,
                      first_used = age[1L, at], year_q1 = age[2L, at], year_median = age[3L, at],
                      year_q3 = age[4L, at], year_mean = age[5L, at],
                      tests[intersect(c("first_percent", "last_percent", "slope", "slope_low", "slope_high", "tau",
                                        "p_value", "p_adjusted", "trend", "serial_p", "holds", "odds_ratio", "or_low",
                                        "or_high"), names(tests))],
                      z_score = unname(z_score[at]),
                      burst_start = years[burst$first[at]], burst_end = years[burst$last[at]],
                      burst_weight = burst$weight[at],
                      emergence_score = unname(scored$escore[at]), emergent = unname(scored$emergent[at]),
                      stringsAsFactors = FALSE)
  rownames(table) <- NULL
  table
}

# How long a keyword stays in use (Gonzalez et al., 2018; Peset et al., 2020):
# every keyword that enters after the first year of the data is followed from
# its first year to its last; it has left when the last year of the data does
# not use it. The share still in use after 1, 2, ... years, by the
# product-limit method.
.ks_survival <- function(used, upto, conf_level) {
  first <- tapply(used$year, used$key, min)
  last <- tapply(used$year, used$key, max)
  entered <- first > min(used$year)
  if (!any(entered)) return(NULL)
  time <- (last - first + 1)[entered]
  left <- (last < max(used$year))[entered]
  table <- .ay_survival(as.numeric(time), as.logical(left), upto, conf_level)
  data.frame(years = table$years, keywords_at_risk = table$at_risk, left = table$exits,
             percent_in_use = 100 * table$survival, conf_low = 100 * table$lower, conf_high = 100 * table$upper)
}

# ---- the verb --------------------------------------------------------------

#' Test trends in the keywords of a research field
#'
#' @description
#' The vocabulary of a research field is the set of keywords of its papers.
#' `vocabulary_trends()` estimates 25 published indicators of the size,
#' distribution, concentration, continuity and co-occurrence of the keywords for
#' each year, and tests each annual series for a monotonic trend with the
#' Mann-Kendall test.
#'
#' For the `n` most frequent keywords the function estimates the period of use,
#' the trend, the strongest burst and an emergence score. The duration of use of all keywords is estimated by
#' survival analysis.
#'
#' @section Indicators:
#' In a year with \eqn{N} papers with keywords, \eqn{V} is the number of distinct
#' keywords, \eqn{f_k} the number of papers with keyword \eqn{k}, \eqn{U = \sum_k
#' f_k}{U = sum of f_k} the number of uses, \eqn{p_k = f_k / U}{p_k = f_k / U}
#' and \eqn{H = -\sum_k p_k \ln p_k}{H = -sum of p_k log(p_k)} the entropy.
#'
#' **Size**
#' * `keywords`: \eqn{V}.
#' * `keywords_per_paper`: mean number of keywords, among papers with keywords.
#' * `papers_with_keywords`: percentage of papers with keywords.
#' * `type_token_ratio`: \eqn{V / U}. The number of words explains over 90% of
#'   the variation of this ratio.
#' * `rarefied_keywords`: expected number of distinct keywords in `sample_papers`
#'   papers, the same number in every year. [field_trends()] gives the formula.
#'
#' **Distribution**
#' * `single_use_keywords`: percentage of keywords with \eqn{f_k = 1}.
#' * `zipf_exponent`: negative least-squares slope of \eqn{\ln f_k}{log(f_k)} on
#'   the logarithm of the rank, for three or more keywords.
#'   The estimate is approximate and no test of a power law.
#' * `top_turnover`: percentage of the `leading` most frequent keywords absent
#'   from the same list of the preceding year. Ties are resolved
#'   alphabetically. The value is `NA` when either year has fewer than `leading`
#'   keywords.
#'
#' **Concentration**
#' * `gini`: Gini coefficient of \eqn{f_k}.
#' * `repeat_rate`: \eqn{\sum_k p_k^2}{sum of p_k^2}.
#' * `consensus`: \eqn{1 - H / \ln V}{1 - H / log(V)}, from 0 (equal use) to 1.
#' * `keyword_diversity`, `keyword_diversity_2`: effective numbers of keywords of
#'   order 1, \eqn{\exp(H)}{exp(H)}, and of order 2, \eqn{1 / \sum_k p_k^2}{1 /
#'   sum of p_k^2}.
#'
#' **Continuity**, between the year and the preceding year unless stated
#' * `new_keywords`: percentage of keywords not used in any earlier year of the
#'   data.
#' * `keywords_not_used_the_year_before`: percentage of keywords not used in the
#'   preceding year.
#' * `keyword_stability`: number of shared keywords divided by the number of
#'   keywords used in either year.
#' * `rapid_discovery`: 1 minus the cosine similarity of the keyword sets
#'   (presence or absence).
#' * `core_stability`: cosine similarity of the frequencies \eqn{f_k}.
#' * `divergence`: Jensen-Shannon divergence of the distributions \eqn{p_k}, with
#'   logarithms to base 2; from 0 (identical) to 1.
#'
#' **Network**, with the keywords of the year linked when they occur on the same
#' paper
#' * `pairs`, `pairs_per_keyword`: number of links, and mean number of links per
#'   keyword.
#' * `density`: proportion of the possible links present.
#' * `clustering`: global clustering coefficient.
#' * `largest_component`: percentage of keywords in the largest connected
#'   component.
#' * `new_pairs`: percentage of links absent from all earlier years of the data.
#'
#' @section Inference:
#' Each annual series is tested with the Mann-Kendall test, with Sen's slope as
#' the change per year. `serial_p` is the p-value after the Hamed-Rao correction for serial dependence. Percentages are also tested on the
#' underlying counts with the Cochran-Armitage test and a quasi-binomial logistic
#' regression, which gives the odds ratio per year. A trend is reported when the
#' p-value is below `1 - conf_level`. P-values are unadjusted by default.
#' [field_trends()] describes the tests and the intervals of the annual values.
#'
#' @section Individual keywords:
#' * **Trend**: the same tests, applied to the percentage of the papers with
#'   keywords that contain the keyword.
#' * **z-score**: the percentage in the last year minus the mean of the earlier
#'   years, in standard deviations of the earlier years.
#' * **Burst**: an interval of years in the burst state of the two-state model of
#'   Kleinberg (2003, section 4), with a rate `s` times the overall rate of the
#'   keyword. The interval with the largest weight is reported.
#'
#' **Emergence score**. The score is computed from the last ten
#' years when these are consecutive, as three base years and seven active years:
#' \deqn{E = 2\,[q(5,7) - q(1,3)] + 10\,[q(6,7) - q(4,5)] + \frac{10}{3}\,[q(7,7)
#' - q(4,4)],}{
#' E = 2 (q(5,7) - q(1,3)) + 10 (q(6,7) - q(4,5)) + (10/3) (q(7,7) - q(4,4)),}
#' where \eqn{q(a, b) = \sum_{i=a}^{b} r_i / \sum_{i=a}^{b} \sqrt{d_i}}{q(a, b) = sum
#' of r_i / sum of sqrt(d_i)} over the active years \eqn{a} to \eqn{b}, with
#' \eqn{r_i} papers with the keyword among \eqn{d_i} papers with keywords in active
#' year \eqn{i}.
#'
#' A keyword is emergent when all of the following hold:
#' * \eqn{E > 1.77}{E > 1.77}, an incidental threshold;
#' * use in at least three years and seven papers of the ten years;
#' * at least twice as many papers in the active as in the base years;
#' * use in fewer than 15% of the papers of the base years;
#' * at least two authors with different sets of papers on the keyword, when the
#'   data contain authors.
#'
#' @section Survival:
#' Each keyword first used after the first year of the data is followed from the
#' first to the last year of use. Exit
#' is absence from the last year of the data; keywords used in that year are
#' censored. The percentage in use after 1, 2, ... years is the product-limit
#' estimate, with Greenwood confidence limits on the log scale.
#'
#' @section Interpretation:
#' * Sen's slope is the change per year in the unit of the indicator; for a
#'   keyword, in percentage points per year.
#' * Most indicators depend on the number of papers per year. Only
#'   `rarefied_keywords` refers to the same number of papers in every year.
#' * Interpretations of turnover differ. A rising stability index has been
#'   interpreted as consolidation of the terminology, and turnover of peripheral
#'   keywords with a stable core as a characteristic of mature science.
#' * Interpretations of the network indicators also differ between studies; the
#'   indicators are descriptive.
#'
#' @section Assumptions:
#' * Keywords are compared without regard to capitals and surrounding spaces, and
#'   each counts once per paper. A spelling variant counts as a new, a single-use
#'   and a lost keyword. [keyword_clean()] merges
#'   variants.
#' * Earlier years are those in the data. Comparisons with earlier years are `NA`
#'   in the first year, and comparisons with the preceding year also after a year
#'   without keywords.
#' * The Mann-Kendall test assumes serially independent years. The correction
#'   requires a value in every year and is uncertain for short series.
#' * `clustering` and `largest_component` require the igraph package and are
#'   omitted without it.
#'
#' @inheritParams field_trends
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with a year (`PY`) and keywords (`DE` or
#'   `ID`). Authors (`AU`) are used for the emergence of keywords.
#' @param plus Whether to analyse the Keywords Plus of the database (`ID`) in
#'   place of the author keywords (`DE`): `TRUE` or `FALSE` (default).
#' @param n Number of keywords in the table `keywords`, the most frequent first; a
#'   positive integer, `Inf` or `"all"`. Default 20.
#' @param leading Number of most frequent keywords compared in `top_turnover`; a
#'   positive integer. Default 10.
#' @param s,gamma Parameters of the burst model: `s`, the ratio of the burst rate
#'   to the overall rate, above 1 (default 2); `gamma`, the cost of entering a
#'   burst, 0 or more (default 1). Larger values give fewer bursts.
#' @param survival_years Maximum duration in years in the table `survival`; a
#'   positive integer. Default 10.
#' @param column Column of keywords analysed in place of `DE` or `ID`. Default
#'   `NULL`.
#' @param ... The earlier argument name `top` for `leading`, accepted with a
#'   warning. Other arguments are refused.
#'
#' @return A `scientometrics_result` with five tables. `plot()` draws the annual
#'   values with their intervals and Sen's line; `measure` selects indicators or
#'   sections, such as `measure = c("keywords", "continuity")`, and `combined =
#'   FALSE` gives one figure per section.
#'
#'   `get_results(x, "status")`, one row per indicator, `get_results(x, "years")`,
#'   one row per indicator and year, and `get_results(x, "shares")`, one row per
#'   percentage, have the columns described in [field_trends()].
#'
#'   `get_results(x, "keywords")`, one row per keyword, in decreasing order of
#'   `slope`:
#'   * `keyword`: the keyword as first written;
#'   * `papers`: number of papers in the years tested;
#'   * `first_used`, `year_q1`, `year_median`, `year_q3`, `year_mean`: first year,
#'     quartiles and mean of the publication years;
#'   * `first_percent`, `last_percent`: percentage of papers in the first and the
#'     last year;
#'   * `slope`, `slope_low`, `slope_high`: Sen's slope in percentage points per
#'     year, and confidence interval;
#'   * `tau`, `p_value`, `trend`, `serial_p`, `holds`: as in [field_trends()];
#'     `p_adjusted`, with `adjust`;
#'   * `odds_ratio`, `or_low`, `or_high`: odds ratio per year and confidence
#'     interval;
#'   * `z_score`: the last year against the earlier years; `NA` when the earlier
#'     years do not vary;
#'   * `burst_start`, `burst_end`, `burst_weight`: strongest burst; `NA` without a
#'     burst;
#'   * `emergence_score`, `emergent`: `NA` unless the last ten years are
#'     consecutive.
#'
#'   The columns from `first_percent` to `or_high` are `NA` when fewer than four
#'   years have keywords; the most frequent keyword is then first.
#'
#'   `get_results(x, "survival")`, one row per duration:
#'   * `years`: duration in years;
#'   * `keywords_at_risk`, `left`: numbers of keywords followed and of exits;
#'   * `percent_in_use`, `conf_low`, `conf_high`: percentage still in use and
#'     confidence interval.
#'
#'   The table `survival` is absent when no keyword is first used after the first
#'   year of the data.
#'
#' @section Conditions:
#' * Error `scientometrics_bad_input`: invalid argument; `data` without rows, a
#'   year or a column of keywords; no keyword in the years tested; fewer than four
#'   years with `min_papers` papers.
#' * Warning `scientometrics_no_converge`: no convergence of the logistic
#'   regression of a percentage; the odds ratio is `NA`.
#' * Warning `scientometrics_renamed`: use of the earlier argument name `top`.
#' * Message: years excluded by `min_papers`.
#'
#' @seealso [field_trends()] for the field as a whole, [authorship_trends()] for
#'   its authors; [keyword_trends()], [keyword_timing()], [theme_map()] and
#'   [theme_evolution()] for the topics; [keyword_clean()] to merge
#'   spellings first.
#'
#' @examples
#' # Twelve papers a year for ten years, each with three of eight keywords.
#' set.seed(1)
#' words <- c("networks", "learning", "feedback", "games", "writing", "tutoring",
#'            "dashboards", "ethics")
#' papers <- data.frame(
#'   year = rep(2012:2021, each = 12),
#'   keywords = vapply(seq_len(120), \(i) paste(sample(words, 3), collapse = "; "), character(1))
#' )
#' status <- vocabulary_trends(papers, n = 8, leading = 3)
#' status
#' get_results(status, "keywords")
#' stability <- get_results(status, "years", measure = "keyword_stability")
#' stability
#' @export
vocabulary_trends <- function(data, plus = FALSE, n = 20, span = NULL, conf_level = 0.95,
                           adjust = "none", leading = 10, min_papers = 1, sample_papers = NULL, s = 2, gamma = 1,
                           survival_years = 10, column = NULL, sep = ";", ...) {
  leading <- .earlier_arguments(list(...), c(top = "leading"), if (!missing(leading)) "leading")$now$leading %||% leading
  top <- leading
  what <- .bb_plus_field(plus)
  .rf_check_span(span)
  # The papers of `span` are the corpus: nothing of another year is read.
  data <- .bb_span(.bb_check(data), span)
  .bb_needs(data, "PY")
  .bb_one_string(sep, "sep")
  n <- .bb_n(n)
  .bb_whole(leading, "leading")
  if (!is.finite(leading)) .bad_input("`leading` must be one whole number, 1 or more")
  .bb_whole(min_papers, "min_papers")
  .bb_whole(survival_years, "survival_years")
  if (!is.null(sample_papers)) .bb_whole(sample_papers, "sample_papers")
  .ft_check_test(conf_level, adjust)
  if (!(is.numeric(s) && length(s) == 1L && is.finite(s) && s > 1)) .bad_input("`s` must be one number above 1")
  if (!(is.numeric(gamma) && length(gamma) == 1L && is.finite(gamma) && gamma >= 0)) {
    .bad_input("`gamma` must be one number, 0 or more")
  }
  field <- .bb_column(data, what, if (is.null(column)) NULL else .bb_tag_names(column))
  year <- .bb_years(data$PY)
  per_year <- table(year[!is.na(year)])
  years <- as.numeric(names(per_year))[per_year >= min_papers]
  small <- as.numeric(names(per_year))[per_year < min_papers]
  if (length(small) > 0L) {
    message(sprintf("vocabulary_trends: %s with fewer than %s papers %s left out", paste(small, collapse = ", "),
                    format(min_papers), if (length(small) == 1L) "is" else "are"))
  }
  if (length(years) < 4L) {
    .bad_input(sprintf("a trend needs four years or more with papers; the data has %d%s", length(years),
                       if (is.null(span)) "" else " in the span"))
  }
  # A last year with fewer than `min_papers` papers is not reported, and is not read.
  kept <- !is.na(year) & year <= max(years)
  data <- data[kept, , drop = FALSE]
  year <- year[kept]
  read <- .ks_used(data[[field]], year, sep)
  used <- read$used
  if (!any(used$year %in% years)) .bad_input(sprintf("no paper of these years has a keyword in `%s`", .bb_tidy_names(field)))
  per_paper <- tabulate(used$paper, nbins = nrow(data))
  papers_of_year <- as.numeric(per_year[as.character(years)])
  yearly <- .ks_yearly(used, per_paper, year, years, papers_of_year, conf_level, top, sample_papers)
  about <- .ks_indicators[match(unique(yearly$indicator), .ks_indicators$indicator), , drop = FALSE]
  about$label <- sub("SAMPLE", format(attr(yearly, "sample_papers"), big.mark = ","), about$label, fixed = TRUE)
  about$label <- sub("TOP", format(top), about$label, fixed = TRUE)
  assembled <- .ft_assemble(yearly, about, conf_level, adjust, counted = .ks_counted)

  inside <- used[used$year %in% years, , drop = FALSE]
  frequency <- table(inside$key)
  followed <- utils::head(names(frequency)[order(-as.numeric(frequency), names(frequency), method = "radix")], n)
  with_keywords <- as.numeric(tabulate(match(year[per_paper > 0L], years), nbins = length(years)))
  authors <- if ("AU" %in% names(data)) lapply(strsplit(as.character(data$AU), sep, fixed = TRUE), \(a) unique(trimws(a[!is.na(a)])))
  keywords <- .ks_keywords(used, followed, read$label, years, with_keywords, authors, conf_level, adjust, s, gamma)
  survival <- .ks_survival(used, survival_years, conf_level)

  status <- assembled$trends
  counted <- table(factor(status$trend, levels = c("rising", "falling", "no trend shown")))
  .bb_result(status, "keyword_status", what,
             sprintf("Keyword status, %s to %s: %d indicators over %d years; %d rising, %d falling, %d with no trend shown",
                     format(min(years)), format(max(years)), nrow(status), length(years), counted[["rising"]],
                     counted[["falling"]], counted[["no trend shown"]]),
             list(tables = list(years = assembled$years, shares = assembled$shares, keywords = keywords,
                                survival = survival),
                  conf_level = conf_level, adjust = adjust, sample_papers = attr(yearly, "sample_papers")))
}

.bb_plot_keyword_status <- function(table, about, measure = NULL) .bb_plot_field_status(table, about, measure)
