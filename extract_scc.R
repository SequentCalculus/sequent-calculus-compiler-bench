args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("Usage: Rscript extract_scc.R <old label> <new label>")
old <- args[1]
new <- args[2]
arch <- if (Sys.info()[["machine"]] == "x86_64") "x86_64" else "aarch_64"
results_dir  <- "results/raw"
assembly_old <- file.path("target_scc/scc-compare/target_scc/assembly", arch)
assembly_new <- file.path("target_scc/assembly", arch)
output_file  <- "results/scc_comparison.csv"
markdown_file <- "results/scc_comparison.md"

read_min_times <- function(benchmark) {
  file <- file.path(results_dir, paste0(benchmark, ".csv"))
  runs <- read.csv(file, stringsAsFactors = FALSE)
  runs$min
}

read_code_size <- function(benchmark, dir) {
  file <- file.path(dir, paste0(benchmark, ".asm"))
  code <- trimws(sub(";.*$", "", readLines(file, warn = FALSE)))
  is_instruction <- code != "" &
    !grepl(":$", code) &
    !grepl("^(section|extern|global|default|bits)\\b", code)
  sum(is_instruction)
}

benchmarks <- sort(sub("\\.csv$", "", list.files(results_dir, pattern = "\\.csv$")))

min_times <- vapply(benchmarks, read_min_times, numeric(2))
comparison <- data.frame(
  benchmark_name = benchmarks,
  code_size_old  = vapply(benchmarks, read_code_size, numeric(1), dir = assembly_old),
  code_size_new  = vapply(benchmarks, read_code_size, numeric(1), dir = assembly_new),
  min_time_old   = min_times[1, ],
  min_time_new   = min_times[2, ]
)

write.csv(comparison, output_file, row.names = FALSE, quote = FALSE)
cat("Wrote", nrow(comparison), "benchmarks to", output_file, "\n")

geometric_mean <- function(x) {
  exp(mean(log(x)))
}
format_count <- function(x) format(x, big.mark = ",", trim = TRUE)
format_time  <- function(x) sprintf("%.3f", x)
format_ratio <- function(x) sprintf("%.2f×", x)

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
