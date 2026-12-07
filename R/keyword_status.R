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

#' Measure the keywords of a field year by year and keyword by keyword
#'
#' @description
#' **Experimental.** Under review: its arguments, columns and results may
#' change.
#'
#' `vocabulary_trends()` reads what the keywords of a field say about where it
#' stands. Year by year it measures how large the vocabulary is, how evenly
#' the keywords are used, how much of the vocabulary carries over from one
#' year to the next and how the keywords hang together, and tests each
#' series for a trend. Keyword by keyword it says which rise and fall, which
#' burst, which emerge, and how long a keyword stays in use. Every indicator
#' is one the literature defines, and the table names its source.
#'
#' @details
#' A keyword counts once in a paper and is told without regard to capitals
#' or the spaces around it. Spellings are not merged: do that first
#' ([keyword_clean()]), since a variant spelling counts as a new keyword, a
#' single-use keyword and a lost one (Isenberg et al., 2017, lose 7% of
#' their vocabulary to merging). The history of a keyword is read in the
#' papers of the span alone.
#'
#' **Size.** The distinct keywords of the year (Zhang et al., 2008), the
#' keywords of a paper and the share of papers that have any (Fire &
#' Guestrin, 2019). The type-token ratio, distinct keywords over uses, falls
#' as a year grows whatever the field does (Berube et al., 2018, find that
#' the number of words explains over 90% of its variation): it is given
#' because the literature reports it, beside the count that does not have
#' this fault, the distinct keywords expected in the same number of papers
#' every year (`sample_papers`). That count is sample-based rarefaction
#' (Hurlbert, 1971; Colwell, Mao & Chang, 2004), computed exactly as in
#' [field_trends()]; no study of keywords uses it under that name, and it is
#' the fixed quota by which Milojevic (2015) measures the cognitive extent
#' of a field on title phrases.
#'
#' **Distribution.** The keywords used in one paper only (Zhang et al.,
#' 2008); the Zipf exponent, the slope of the logarithm of use on the
#' logarithm of rank by least squares, given for three keywords or more
#' (Zhang et al., 2008; a rough estimate: a slope on logarithms is no test of
#' a power law); and the turnover of the `leading` most used keywords, the share
#' of the list that was not on the list of the year before (Bentley, 2008),
#' ties broken by the alphabet and no value when either year has fewer than
#' `leading` keywords.
#'
#' **Concentration.** The Gini coefficient of the uses
#' (Leydesdorff & Rafols, 2011) and the repeat rate, the sum of the squared
#' shares (Simpson, 1949; Rousseau, 2018); consensus, one minus the entropy
#' of the keywords over the entropy of equal use, `log V`, which Evans,
#' Gomez and McFarland (2016) find higher in paradigmatic fields; and the
#' effective numbers of keywords of order 1 and 2 (Hill, 1973; Jost, 2006).
#'
#' **Continuity**, a year against the year before, or against all the years
#' before. Keywords new to the field, never used in an earlier year of the
#' data (Bentley, 2008; Gonzalez et al., 2018). Keywords not used the year
#' before, and the stability index, the keywords two years share over the
#' keywords of either (Small, 1977; Braam et al., 1991; Cobo et al., 2011,
#' who read a rising index as a field consolidating its terminology). Rapid
#' discovery, one minus the cosine of the sets of keywords present, and
#' stability of the core, the cosine of their frequencies (Evans et al.,
#' 2016, who read turnover at the edge with a stable core as the mark of a
#' mature science: the two readings of turnover in the literature are
#' opposite). The Jensen-Shannon divergence, with logarithms to base 2, of
#' the distribution of use from that of the year before (Hall, Jurafsky &
#' Manning, 2008), from 0 (the same) to 1. The first year of the data has no
#' year before it and no value.
#'
#' **Network**, the keywords of a year linked when a paper uses both: the
#' links and the links per keyword (Radhakrishnan et al., 2017), the density
#' (Uddin, Khan & Baur, 2015), the global clustering coefficient (Watts &
#' Strogatz, 1998), the share of the keywords in the largest component
#' (which Bettencourt, Kaiser & Kaur, 2009, follow in co-authorship
#' networks; no study of keywords was found that uses it), and the pairs new
#' to the field (Boudreau et al., 2016; Hofstra et al., 2020). The
#' literature reads these in opposite ways (a rising average degree as new
#' keywords entering, a falling one as knowledge expanding): they describe,
#' they do not judge. The clustering and the component need the igraph
#' package; without it they are left out.
#'
#' **The keywords.** For the `n` most used in the span: the years of use,
#' with the median and quartiles ([keyword_timing()]) and the mean; the trend
#' of the share of a year's papers with keywords that use the keyword,
#' tested as in [keyword_trends()] (Mann-Kendall, Sen's slope in percentage points a
#' year, Hamed and Rao's correction, and the odds ratio a year); the z-score
#' of the last year against the years before (Marrone, 2020); the strongest
#' burst by the two-state model of Kleinberg (2003, section 4), with `s` and
#' `gamma` as in [reference_bursts()]; and the emergence score of Porter et
#' al. (2019) on the last ten years (three base years and seven active),
#' given when the span ends in ten years in a row. A keyword is emergent
#' when it is used in three years and seven papers or more, at least twice
#' as often in the active years as in the base years, in fewer than 15% of
#' the papers of the base years, by more than one group of authors (when the
#' data has authors), and scores above 1.77, a threshold its authors call
#' incidental.
#'
#' **Survival.** Every keyword that enters after the first year of the data
#' is followed from its first year to its last, and has left when the last
#' year of the data does not use it (Gonzalez et al., 2018; Peset et al.,
#' 2020): the share still in use after 1, 2, ... years, by the product-limit
#' method with Greenwood's limits on the log scale.
#'
#' **The trend** of each yearly indicator is tested as [field_trends()]
#' tests it: the Mann-Kendall test with Sen's slope and the correction of
#' Hamed and Rao, and for the shares the Cochran-Armitage test and the odds
#' ratio a year. The p-values are adjusted only when `adjust` asks for it.
#' Nearly all of these indicators grow or shrink with the papers of a year:
#' only the rarefied count is of the same number of papers every year.
#'
#' @inheritParams field_trends
#' @param data A bibliography ([data_tidy()], [data_read()]) or a bibliometrix
#'   data frame, one row per paper, with a year (`PY`) and keywords. With
#'   authors (`AU`), the emergence of a keyword asks for more than one group
#'   of authors.
#' @param plus `TRUE` reads the Keywords Plus of the database (`ID`) in place of
#'   the authors' keywords (`DE`). Default `FALSE`.
#' @param n How many keywords are followed one by one in the table `keywords`,
#'   the most used first: a whole number of 1 or more, or `Inf` or `"all"` for
#'   every one. Default 20.
#' @param span The papers read, by their year: the first and the last, such
#'   as `c(2011, 2025)`, both included; `NA` leaves an end open. Default
#'   `NULL`: every year with a paper. The papers of other years are taken
#'   out first, as in every verb: what is new or first-time is new among
#'   the papers of the span.
#' @param drop Years left out, such as `2026` for a year still under way or
#'   `c(2020, 2021)`: their papers are taken out before anything is counted,
#'   as those outside `span` are. Default `NULL`: none.
#' @param leading The length of the list of most used keywords whose turnover
#'   is followed, a whole number of 1 or more. Default 10.
#' @param s,gamma Kleinberg's burst model: `s` is the rate of a burst over
#'   the base rate, a number above 1 (default 2), and `gamma` the cost of
#'   entering a burst, 0 or more (default 1). A larger value of either finds
#'   fewer bursts.
#' @param survival_years The number of years the survival is given for, a
#'   whole number. Default 10.
#' @param column The name of a column of keywords to read in place of that
#'   of the field. Default `NULL`.
#' @param ... An argument under its earlier name, taken for this version with a
#'   warning of class `scientometrics_renamed`: `top` for `leading`. Any other
#'   argument is refused.
#'
#' @param plot Whether to draw the result as well: `FALSE` (the default), `TRUE` for its default
#'   figure, or the kind of a figure, such as `"bar"`. The result is returned either way.
#' @return A `scientometrics_result` of kind `"keyword_status"`, a list of
#'   five data frames.
#'
#'   `get_results(x, "status")`, one row per indicator of the field, with
#'   the columns of the status table of [field_trends()]: `section`,
#'   `indicator`, `label`, `kind`, `years`, `first_year`, `last_year`,
#'   `first`, `last`, `slope`, `slope_low`, `slope_high`, `intercept`,
#'   `tau`, `p_value`, `exact`, `p_adjusted` (only with `adjust`),
#'   `serial_ratio`, `serial_p`, `trend`, `holds` and `source`.
#'
#'   `get_results(x, "years")`, one row per indicator and year, as in
#'   [field_trends()] (`value`, with `conf_low` and `conf_high` for a share
#'   or a mean, `n`, `basis`, and `count`, `out_of` and `counted` for a
#'   share); `get_results(x, "shares")`, one row per share tested on its
#'   units (the odds ratio a year and the Cochran-Armitage test).
#'
#'   `get_results(x, "keywords")`, one row per keyword followed, the fastest
#'   risers first: `keyword` (as first written), `papers` in the span,
#'   `first_used`, `year_q1`, `year_median`, `year_q3` and `year_mean` (the
#'   years of its papers), `first_percent` and `last_percent` (its share of
#'   the papers with keywords in the first and last year), `slope`,
#'   `slope_low` and `slope_high` (Sen's, in percentage points a year),
#'   `tau`, `p_value`, `p_adjusted` (only with `adjust`), `trend`,
#'   `serial_p`, `holds`, `odds_ratio`, `or_low`, `or_high`, `z_score`,
#'   `burst_start`, `burst_end` and `burst_weight` (`NA` without a burst),
#'   `emergence_score` and `emergent` (`NA` when the span has fewer than ten
#'   years in a row). With keywords in fewer than four years no trend can be
#'   tested: `first_percent` to `or_high` are `NA` and the most used keyword
#'   comes first.
#'
#'   `get_results(x, "survival")`, one row per number of years: `years`,
#'   `keywords_at_risk`, `left`, `percent_in_use`, `conf_low`, `conf_high`.
#'   The table is absent when no keyword enters after the first year of the
#'   data.
#'
#'   `plot(x)` draws every indicator of the field over the years;
#'   `plot(x, measure = c("keywords", "continuity"))` draws the indicators
#'   or sections named, and `plot(x, combined = FALSE)` one figure per
#'   section.
#'
#'   Raises `scientometrics_bad_input` when `data` is not a data frame of
#'   papers, has no year or no keywords, or no paper of the years tested has
#'   a keyword; when a numeric argument is not as described; and when fewer
#'   than four years have `min_papers` papers. Warns with
#'   `scientometrics_no_converge` when the logistic regression of a share
#'   does not converge.
#'
#' @references
#' Bentley, R. A. (2008). Random drift versus selection in academic
#' vocabulary: An evolutionary analysis of published keywords. *PLoS ONE,
#' 3*(8), e3057. \doi{10.1371/journal.pone.0003057}
#'
#' Berube, N., Sainte-Marie, M., Mongeon, P., & Lariviere, V. (2018). Words
#' by the tail: Assessing lexical diversity in scholarly titles using
#' frequency-rank distribution tail fits. *PLoS ONE, 13*(7), e0197775.
#' \doi{10.1371/journal.pone.0197775}
#'
#' Bettencourt, L. M. A., Kaiser, D. I., & Kaur, J. (2009). Scientific
#' discovery and topological transitions in collaboration networks. *Journal
#' of Informetrics, 3*(3), 210-221. \doi{10.1016/j.joi.2009.03.001}
#'
#' Boudreau, K. J., Guinan, E. C., Lakhani, K. R., & Riedl, C. (2016).
#' Looking across and looking beyond the knowledge frontier: Intellectual
#' distance, novelty, and resource allocation in science. *Management
#' Science, 62*(10), 2765-2783. \doi{10.1287/mnsc.2015.2285}
#'
#' Cobo, M. J., Lopez-Herrera, A. G., Herrera-Viedma, E., & Herrera, F.
#' (2011). An approach for detecting, quantifying, and visualizing the
#' evolution of a research field: A practical application to the Fuzzy Sets
#' Theory field. *Journal of Informetrics, 5*(1), 146-166.
#' \doi{10.1016/j.joi.2010.10.002}
#'
#' Evans, E. D., Gomez, C. J., & McFarland, D. A. (2016). Measuring
#' paradigmaticness of disciplines using text. *Sociological Science, 3*,
#' 757-778. \doi{10.15195/v3.a32}
#'
#' Fire, M., & Guestrin, C. (2019). Over-optimization of academic publishing
#' metrics: Observing Goodhart's Law in action. *GigaScience, 8*(6), giz053.
#' \doi{10.1093/gigascience/giz053}
#'
#' Gonzalez, L.-M., Garcia-Masso, X., Pardo-Ibanez, A., Peset, F., &
#' Devis-Devis, J. (2018). An author keyword analysis for mapping Sport
#' Sciences. *PLoS ONE, 13*(8), e0201435.
#' \doi{10.1371/journal.pone.0201435}
#'
#' Hall, D., Jurafsky, D., & Manning, C. D. (2008). Studying the history of
#' ideas using topic models. In *Proceedings of the 2008 Conference on
#' Empirical Methods in Natural Language Processing* (pp. 363-371).
#' Association for Computational Linguistics.
#'
#' Hofstra, B., Kulkarni, V. V., Munoz-Najar Galvez, S., He, B., Jurafsky,
#' D., & McFarland, D. A. (2020). The diversity-innovation paradox in
#' science. *Proceedings of the National Academy of Sciences, 117*(17),
#' 9284-9291. \doi{10.1073/pnas.1915378117}
#'
#' Isenberg, P., Isenberg, T., Sedlmair, M., Chen, J., & Moller, T. (2017).
#' Visualization as seen through its research paper keywords. *IEEE
#' Transactions on Visualization and Computer Graphics, 23*(1), 771-780.
#' \doi{10.1109/TVCG.2016.2598827}
#'
#' Kleinberg, J. (2003). Bursty and hierarchical structure in streams.
#' *Data Mining and Knowledge Discovery, 7*(4), 373-397.
#' \doi{10.1023/A:1024940629314}
#'
#' Leydesdorff, L., & Rafols, I. (2011). Indicators of the
#' interdisciplinarity of journals: Diversity, centrality, and citations.
#' *Journal of Informetrics, 5*(1), 87-100. \doi{10.1016/j.joi.2010.09.002}
#'
#' Marrone, M. (2020). Application of entity linking to identify research
#' fronts and trends. *Scientometrics, 122*(1), 357-379.
#' \doi{10.1007/s11192-019-03274-x}
#'
#' Peset, F., Garzon-Farinos, F., Gonzalez, L.-M., Garcia-Masso, X.,
#' Ferrer-Sapena, A., Toca-Herrera, J. L., & Sanchez-Perez, E. A. (2020).
#' Survival analysis of author keywords: An application to the library and
#' information sciences area. *Journal of the Association for Information
#' Science and Technology, 71*(4), 462-473. \doi{10.1002/asi.24248}
#'
#' Porter, A. L., Garner, J., Carley, S. F., & Newman, N. C. (2019).
#' Emergence scoring to identify frontier R&D topics and key players.
#' *Technological Forecasting and Social Change, 146*, 628-643.
#' \doi{10.1016/j.techfore.2018.04.016}
#'
#' Radhakrishnan, S., Erbis, S., Isaacs, J. A., & Kamarthi, S. (2017). Novel
#' keyword co-occurrence network-based methods to foster systematic reviews
#' of scientific literature. *PLoS ONE, 12*(3), e0172778.
#' \doi{10.1371/journal.pone.0172778}
#'
#' Rousseau, R. (2018). The repeat rate: From Hirschman to Stirling.
#' *Scientometrics, 116*(1), 645-653. \doi{10.1007/s11192-018-2724-8}
#'
#' Uddin, S., Khan, A., & Baur, L. A. (2015). A framework to explore the
#' knowledge structure of multidisciplinary research fields. *PLoS ONE,
#' 10*(4), e0123537. \doi{10.1371/journal.pone.0123537}
#'
#' Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
#' "small-world" networks. *Nature, 393*(6684), 440-442. \doi{10.1038/30918}
#'
#' Zhang, Z.-K., Lu, L., Liu, J.-G., & Zhou, T. (2008). Empirical analysis on
#' a keyword-based semantic system. *The European Physical Journal B,
#' 66*(4), 557-561. \doi{10.1140/epjb/e2008-00453-9}
#'
#' The sources of the trend tests and of the diversity and rarefaction
#' measures (Mann, Kendall, Sen, Hamed and Rao, Cochran, Armitage, Hill,
#' Jost, Simpson, Shannon, Hurlbert, Colwell, Milojevic, Small, Braam) are
#' given in [field_trends()].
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
