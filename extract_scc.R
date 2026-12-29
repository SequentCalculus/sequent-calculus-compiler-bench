#!/usr/bin/env Rscript
# Compare two `make bench-scc` runs.
#
# Usage: Rscript extract_scc.R <old> <new>
#    or: make compare-scc old=<old> new=<new>
#
# Run from the benchmarks directory after moving the outputs of each run:
#   results/raw             -> results/<old>         and  results/<new>
#   target_scc/assembly/... -> target_scc/assembly/<old>  and  target_scc/assembly/<new>
#
# Writes results/scc_comparison.csv with the columns
#   benchmark_name, code_size_old, code_size_new, min_time_old, min_time_new
# code_size is the number of assembly instructions in <benchmark>.asm
# (comments, blank lines, labels and directives are not counted);
# min_time is hyperfine's minimum in seconds.
#
# Also writes the same data as a Markdown table to results/scc_comparison.md,
# with new/old ratios and their geometric means.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("Usage: Rscript extract_scc.R <old> <new>")
old <- args[1]
new <- args[2]
results_old  <- paste("results/", old, sep = "")
results_new  <- paste("results/", new, sep = "")
assembly_old <- paste("target_scc/assembly/", old, sep = "")
assembly_new <- paste("target_scc/assembly/", new, sep = "")
output_file  <- "results/scc_comparison.csv"
markdown_file <- "results/scc_comparison.md"

# Minimum time of the scc command in every hyperfine csv of `dir`, keyed by benchmark name.
read_min_times <- function(dir) {
  files <- list.files(dir, pattern = "\\.csv$", full.names = TRUE)
  benchmarks <- sub("\\.csv$", "", basename(files))
  times <- mapply(function(file, benchmark) {
    runs <- read.csv(file, stringsAsFactors = FALSE)
    # The scc binary is named exactly like the benchmark; the binaries of the
    # other languages carry a suffix such as Ack_rust.
    binaries <- basename(sub(" .*$", "", runs$command))
    scc <- runs[binaries == benchmark, ]
    if (nrow(scc) == 0) NA_real_ else scc$min[1]
  }, files, benchmarks)
  names(times) <- benchmarks
  times
}

# Instruction count of every .asm file below `dir`, keyed by benchmark name.
read_code_sizes <- function(dir) {
  files <- list.files(dir, pattern = "\\.asm$", full.names = TRUE, recursive = TRUE)
  sizes <- vapply(files, function(file) {
    code <- trimws(sub(";.*$", "", readLines(file, warn = FALSE)))
    is_instruction <- code != "" &
      !grepl(":$", code) &
      !grepl("^(section|extern|global|default|bits)\\b", code)
    sum(is_instruction)
  }, numeric(1))
  names(sizes) <- sub("\\.asm$", "", basename(files))
  sizes
}

for (dir in c(results_old, results_new, assembly_old, assembly_new)) {
  if (!dir.exists(dir)) stop("Directory not found: ", dir)
}

time_old <- read_min_times(results_old)
time_new <- read_min_times(results_new)
size_old <- read_code_sizes(assembly_old)
size_new <- read_code_sizes(assembly_new)

benchmarks <- sort(unique(c(names(time_old), names(time_new))))
comparison <- data.frame(
  benchmark_name = benchmarks,
  code_size_old  = unname(size_old[benchmarks]),
  code_size_new  = unname(size_new[benchmarks]),
  min_time_old   = unname(time_old[benchmarks]),
  min_time_new   = unname(time_new[benchmarks])
)

write.csv(comparison, output_file, row.names = FALSE, quote = FALSE)
cat("Wrote", nrow(comparison), "benchmarks to", output_file, "\n")

# Markdown table with new/old ratios; a ratio below 1 means new is smaller or faster.
geometric_mean <- function(x) {
  x <- x[is.finite(x) & x > 0]
  if (length(x) == 0) NA_real_ else exp(mean(log(x)))
}
format_count <- function(x) ifelse(is.na(x), "–", format(x, big.mark = ",", trim = TRUE))
format_time  <- function(x) ifelse(is.na(x), "–", sprintf("%.3f", x))
format_ratio <- function(x) ifelse(is.na(x), "–", sprintf("%.2f×", x))

size_ratio <- comparison$code_size_new / comparison$code_size_old
time_ratio <- comparison$min_time_new / comparison$min_time_old

table_rows <- paste0(
  "| ", comparison$benchmark_name,
  " | ", format_count(comparison$code_size_old),
  " | ", format_count(comparison$code_size_new),
  " | ", format_ratio(size_ratio),
  " | ", format_time(comparison$min_time_old),
  " | ", format_time(comparison$min_time_new),
  " | ", format_ratio(time_ratio),
  " |"
)
markdown <- c(
  paste0("# SCC comparison: ", old, " vs. ", new),
  "",
  paste0(
    "| Benchmark | Instructions (", old, ") | Instructions (", new, ") | Size ratio",
    " | Min time ", old, " (s) | Min time ", new, " (s) | Time ratio |"
  ),
  "|---|--:|--:|--:|--:|--:|--:|",
  table_rows,
  paste0("| **Geometric mean** | | | **", format_ratio(geometric_mean(size_ratio)),
         "** | | | **", format_ratio(geometric_mean(time_ratio)), "** |"),
  "",
  paste0("Ratios are ", new, " / ", old, ": below 1.00× means ", new, " is smaller or faster;"),
  "above 1.00× means it is larger or slower."
)
writeLines(markdown, markdown_file, useBytes = TRUE)
cat("Wrote", markdown_file, "\n")
