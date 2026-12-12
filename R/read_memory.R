# Reading a corpus that may not fit in memory: what data_read() knows of the memory, how it refuses before the
# machine does, and the folder it keeps each file in once read.

# The memory reading needs, per byte of file, measured on Scopus CSV exports of made-up text with the columns and
# the cell lengths of a real export (4 files of 123 MB): the result holds 1.17 bytes per byte of
# file with every column (0.52 without the references), and the reading of one file 3.1 at its peak. The first is
# rounded down, for a refusal before any file is read must be certain; the second is rounded as measured.
.rd_memory_least <- 1
.rd_memory_file <- 3
# The reading of the references of one file (splitting them, reading each distinct one) took 5.8 bytes per byte
# of file at its peak, on the same exports with references drawn from a pool of cited works.
.rd_memory_references <- 6

# The memory free for this session, in bytes, or NA where it cannot be told (Windows, a system without the files
# and commands read here). It is the least of what the system can give (on Linux `MemAvailable`, on macOS the
# pages that are free, inactive, speculative or purgeable) and of what R may still take under its own ceiling.
.rd_memory_free <- function() {
  ceiling <- mem.maxVSize()
  # R's ceiling is on its vectors, so what R counts of them is taken from it, not what the system counts for the
  # process.
  under_ceiling <- if (is.finite(ceiling)) (ceiling - gc()["Vcells", 2L]) * 2^20
  known <- c(.rd_memory_system(), .rd_memory_group(), under_ceiling)
  known <- known[!is.na(known)]
  if (length(known) == 0L) NA_real_ else max(min(known), 0)
}

# What the control group of this process (a container, a job of a scheduler) may still take, in bytes, or NA where
# there is none or it has no limit. /proc/meminfo speaks of the whole machine; a group and each group above it
# may hold less, and the least of what they leave is the answer. `lines` are those of /proc/self/cgroup.
.rd_memory_group <- function(lines = NULL, root = "/sys/fs/cgroup") {
  if (is.null(lines)) {
    if (!file.exists("/proc/self/cgroup")) return(NA_real_)
    lines <- readLines("/proc/self/cgroup", warn = FALSE)
  }
  unified <- grep("^0::", lines, value = TRUE)
  first <- grep("^[0-9]+:([^:]*,)?memory(,[^:]*)?:", lines, value = TRUE)
  if (length(unified) == 1L) {
    folders <- .rd_group_folders(root, sub("^0::", "", unified))
    limit <- "memory.max"
    usage <- "memory.current"
  } else if (length(first) == 1L) {
    folders <- .rd_group_folders(file.path(root, "memory"), sub("^[0-9]+:[^:]*:", "", first))
    limit <- "memory.limit_in_bytes"
    usage <- "memory.usage_in_bytes"
  } else return(NA_real_)
  left <- vapply(folders, \(folder) .rd_group_left(file.path(folder, limit), file.path(folder, usage)), numeric(1))
  left <- left[!is.na(left)]
  if (length(left) == 0L) NA_real_ else max(min(left), 0)
}

# The folder of a group and of each group above it, up to `top`.
.rd_group_folders <- function(top, path) {
  parts <- strsplit(path, "/", fixed = TRUE)[[1L]]
  parts <- parts[nzchar(parts)]
  vapply(seq.int(0L, length(parts)), \(n) paste(c(top, parts[seq_len(n)]), collapse = "/"), character(1))
}

# What one group leaves: its limit less its use, or NA when it states no limit ("max", or the number that stands
# for none), has no such files, or a file is gone between the look and the reading (a group that just ended).
.rd_group_left <- function(limit_file, usage_file) {
  if (!file.exists(limit_file) || !file.exists(usage_file)) return(NA_real_)
  number <- \(file) {
    text <- tryCatch(readLines(file, n = 1L, warn = FALSE), error = \(e) character())
    if (length(text) == 1L && grepl("^[0-9]+$", text)) as.numeric(text) else NA_real_
  }
  limit <- number(limit_file)
  if (is.na(limit) || limit >= 2^60) return(NA_real_)
  limit - number(usage_file)
}

.rd_memory_system <- function() {
  if (file.exists("/proc/meminfo")) return(.rd_memory_linux(readLines("/proc/meminfo", warn = FALSE)))
  if (identical(Sys.info()[["sysname"]], "Darwin") && nzchar(Sys.which("vm_stat"))) {
    return(.rd_memory_mac(tryCatch(system2("vm_stat", stdout = TRUE, stderr = FALSE), error = \(e) character())))
  }
  NA_real_
}

# `MemAvailable` of /proc/meminfo, in bytes: what a new workload can take without swapping.
.rd_memory_linux <- function(lines) {
  available <- grep("^MemAvailable:", lines, value = TRUE)
  if (length(available) != 1L) return(NA_real_)
  as.numeric(sub("^MemAvailable:\\s*([0-9]+)\\s*kB.*$", "\\1", available)) * 1024
}

# The pages of vm_stat a new workload can take, in bytes.
.rd_memory_mac <- function(lines) {
  page <- as.numeric(sub("^.*page size of ([0-9]+) bytes.*$", "\\1", grep("page size of", lines, value = TRUE)))
  pages <- vapply(c("Pages free", "Pages inactive", "Pages speculative", "Pages purgeable"), \(name) {
    line <- grep(paste0("^", name, ":"), lines, value = TRUE)
    if (length(line) == 1L) as.numeric(gsub("[^0-9]", "", line)) else NA_real_
  }, numeric(1))
  if (length(page) != 1L || is.na(page) || all(is.na(pages))) return(NA_real_)
  sum(pages, na.rm = TRUE) * page
}

# What this session holds, in bytes, once what is no longer used is given back: the larger of what R counts and
# of what the system counts for the process. Memory R has let go of is not at once given back to the system, and
# it is by the system's count that a process is ended.
.rd_memory_used <- function() {
  max(.rd_memory_counted(), .rd_memory_process(), na.rm = TRUE)
}

# What R counts of this session, in bytes, once what is no longer used is given back.
.rd_memory_counted <- function() sum(gc()[, 2L]) * 2^20

# The memory of this process as the system counts it (its resident set), in bytes, or NA where it cannot be told.
.rd_memory_process <- function() {
  if (file.exists("/proc/self/status")) {
    line <- grep("^VmRSS:", readLines("/proc/self/status", warn = FALSE), value = TRUE)
    if (length(line) == 1L) return(as.numeric(gsub("[^0-9]", "", line)) * 1024)
  }
  if (identical(.Platform$OS.type, "unix") && nzchar(Sys.which("ps"))) {
    said <- tryCatch(system2("ps", c("-o", "rss=", "-p", Sys.getpid()), stdout = TRUE, stderr = FALSE), error = \(e) character())
    kilobytes <- suppressWarnings(as.numeric(trimws(said)))
    if (length(kilobytes) == 1L && !is.na(kilobytes)) return(kilobytes * 1024)
  }
  NA_real_
}

# A number of bytes as a person reads it: "21.9 GB", "154 MB".
.rd_bytes_said <- function(bytes) {
  if (is.na(bytes)) return("an unknown amount")
  if (bytes >= 2^30) sprintf("%.1f GB", bytes / 2^30) else sprintf("%.0f MB", max(bytes, 0) / 2^20)
}

# The ways out of a corpus that does not fit, for the message of a refusal: of the papers (data_read()) or of
# their references (reference_read()).
.rd_ways_out <- function(cache, caller) {
  kept <- if (is.null(cache)) "give `cache = \"folder\"` so that each file is kept on disk once read and no reading is lost; "
          else "the files read so far are in `cache` and are not read again; "
  if (caller == "reference_read") {
    return(paste0("Give `spellings = \"one\"` (one text for each cited work); read fewer files; ", kept,
                  "or `check_memory = FALSE` to read all the same"))
  }
  paste0("Leave columns out with `drop = \"references\"` (the largest of a Scopus export, read apart by reference_read()) ",
         "or name the ones needed with `keep = `; read fewer files; ", kept, "or `check_memory = FALSE` to read all the same")
}

.rd_too_large <- function(text, needed, free, cache, caller = "data_read") {
  stop(errorCondition(sprintf("%s: %s. %s", caller, text, .rd_ways_out(cache, caller)),
                      class = c("scientometrics_too_large", "scientometrics_bad_input"),
                      needed = needed, free = free, call = NULL))
}

# Before any file is read: every column of files of `bytes` in all cannot be held in `free`.
.rd_memory_before <- function(bytes, files, free, cache) {
  needed <- bytes * .rd_memory_least
  if (is.na(free) || needed <= free) return(invisible(needed))
  .rd_too_large(sprintf("%s in %s with every column need %s of memory or more, and %s are free; nothing was read",
                        .rd_bytes_said(bytes), .rd_files_said(files), .rd_bytes_said(needed), .rd_bytes_said(free)),
                needed, free, cache)
}

# Estimate the peak of a projected CSV read from a bounded sample of complete
# records. Account for the per-cell overhead of retained strings and IDs. A
# short or malformed sample falls back to the full-file estimate.
.rd_csv_peak <- function(file, bytes, keep, drop, also) {
  full <- bytes * .rd_memory_file
  sample <- tryCatch(.rd_base_csv(file, nrows = 128L, colClasses = "character", na.strings = character()),
                     error = \(e) NULL, warning = \(w) NULL)
  if (is.null(sample) || nrow(sample) < 128L) return(full)
  names <- .rd_names(names(sample), .sc_csv_fields)
  only <- if (!is.null(keep)) c(keep, also)
  if (!is.null(only)) drop <- setdiff(names, only)
  selected <- !names %in% setdiff(drop, .sc_csv_reads(names, drop, only))
  if (all(selected)) return(full)
  sizes <- vapply(sample, \(x) sum(nchar(x, type = "bytes"), na.rm = TRUE), numeric(1))
  retained <- sum(sizes[selected]) + nrow(sample) * (80 * sum(selected) + 128)
  # Reserve space for the parser and allow for variation beyond the sample.
  min(full, 64 * 2^20 + full * max(0.1, 1.5 * retained / max(1, sum(sizes))))
}

# Before a file is parsed: the reading of this one file needs more than is free.
.rd_memory_file_fits <- function(file, bytes, free, cache, caller = "data_read", by = .rd_memory_file) {
  needed <- bytes * by
  if (is.na(free) || needed <= free) return(invisible(needed))
  .rd_too_large(sprintf("reading %s (%s) needs about %s of memory, and %s are free", basename(file), .rd_bytes_said(bytes),
                        .rd_bytes_said(needed), .rd_bytes_said(free)), needed, free, cache, caller)
}

# Between two files: the files read so far hold `held` bytes, and the reading of the next round, of `bytes_next`
# bytes of file, needs `by` bytes a byte at its peak. Refused when `free`, measured now, is less: the files to come
# are not judged by the rate of those read, for what a byte of file holds is not the same from one file to the
# next (the first files of an export by year have few references, and with `drop = "references"` take five times
# the memory per byte of the last ones).
.rd_memory_between <- function(held, bytes_next, done, of, free, cache, caller = "data_read", by = .rd_memory_file) {
  if (bytes_next <= 0) return(invisible(0))
  needed <- bytes_next * by
  if (is.na(free) || needed <= free) return(invisible(needed))
  .rd_too_large(sprintf(paste0("%d of %d files are read and hold %s; the reading of the next needs about %s, and %s ",
                               "are free. Stopped here, before the memory ran out"),
                        done, of, .rd_bytes_said(max(held, 0)), .rd_bytes_said(needed), .rd_bytes_said(free)),
                needed, free, cache, caller)
}

.rd_files_said <- function(files) if (files == 1L) "1 file" else sprintf("%s files", format(files, big.mark = ","))

# How many files may be parsed side by side: as many as `cores`, and no more than the free memory holds at the
# peak of the largest.
.rd_cores_fit <- function(cores, largest, free, by = .rd_memory_file) {
  if (cores <= 1 || is.na(free) || largest <= 0) return(cores)
  max(1, min(cores, floor(free / (largest * by))))
}

# The columns of `papers` that are asked for: all but `drop`, or `keep` alone (in the order of the data), with
# the columns `also` needs for what is said of the whole.
.rd_columns <- function(papers, drop, keep, also = character()) {
  if (!is.null(keep)) return(papers[intersect(names(papers), c(keep, also))])
  papers[setdiff(names(papers), drop)]
}

# ---- the folder of files once read ----------------------------------------------------------------------------

# The file of `cache` that holds the reading of `file`: its name, and a mark of what was read (the file by its
# place, size and time of change, the format, the further arguments, the version of the package). Another
# version, or a file changed since, has another mark and is read again.
.rd_cache_file <- function(cache, file, format, further) {
  described <- paste(normalizePath(file, winslash = "/", mustWork = TRUE), file.size(file),
                     format(file.mtime(file), "%Y-%m-%d %H:%M:%OS3", tz = "UTC"), format,
                     paste(deparse(further), collapse = ""), as.character(utils::packageVersion("scientometrics")), sep = "\n")
  note <- tempfile("mark")
  on.exit(unlink(note), add = TRUE, after = FALSE)
  writeLines(described, note, useBytes = TRUE)
  mark <- substr(unname(tools::md5sum(note)), 1L, 12L)
  file.path(cache, sprintf("%s-%s.rds", gsub("[^A-Za-z0-9._-]", "_", basename(file)), mark))
}

# What a file of the cache holds: the papers and what the reading said, or NULL, with a warning that names the
# file, when it cannot be read (a file cut short): the export is then read again.
.rd_cache_read <- function(kept) {
  held <- tryCatch(readRDS(kept), error = \(e) e, warning = \(w) w)
  whole <- is.list(held) && is.data.frame(held$papers) && is.character(held$said)
  if (whole) return(held)
  warning(warningCondition(
    sprintf("data_read: the file %s of the cache could not be read (%s) and is passed over; its export is read again", kept,
            if (inherits(held, "condition")) conditionMessage(held) else "it does not hold the papers of a file"),
    class = "scientometrics_cache_unreadable", call = NULL))
  NULL
}

# The names asked for in `drop` or `keep` are columns: one of the names the package gives (.bb_tags), or a column
# the files have (`seen`). A name that is neither is refused with the nearest name there is: a misspelt `drop`
# would leave the column in, and the reading would take the memory the caller meant to spare.
.rd_columns_known <- function(asked, seen, also = character()) {
  known <- unique(c(names(.bb_tags), "id", also, seen))
  # What a reader could not read as a number is kept as written beside the column, in `<column>_raw`.
  known <- c(known, paste0(known, "_raw"))
  unknown <- setdiff(asked, known)
  if (length(unknown) == 0L) return(invisible(asked))
  nearest <- vapply(unknown, \(name) known[which.min(utils::adist(name, known))], character(1))
  stop(errorCondition(
    sprintf("data_read: %s no column of the files: %s. Nothing was left out or kept by that name",
            if (length(unknown) == 1L) "this name is" else "these names are",
            paste(sprintf("\"%s\" (did you mean \"%s\"?)", unknown, nearest), collapse = ", ")),
    class = c("scientometrics_unknown_column", "scientometrics_bad_input"), unknown = unknown, call = NULL))
}
