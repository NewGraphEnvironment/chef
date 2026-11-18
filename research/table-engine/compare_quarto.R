# What moved between two Quarto runs of the grid (chef#4): joins checks_quarto.csv and
# results_quarto.csv as they stand against their copies at a git ref, on file (checks)
# and on stem and output (results), and prints one row per value that changed. Rows
# present on one side only are listed too. render_s and run_utc move on every rerun and
# are left out; the version columns are reported once.
#
# Usage, from the repo root:
#   Rscript research/table-engine/compare_quarto.R <ref>      # e.g. the re-baseline commit

options(width = 250)
ref <- commandArgs(trailingOnly = TRUE)
stopifnot(length(ref) == 1, nzchar(ref))
dir_eng <- "research/table-engine"

at_ref <- function(f) {
  out <- system2("git", c("show", paste0(ref, ":", file.path(dir_eng, f))), stdout = TRUE)
  stopifnot(is.null(attr(out, "status")))
  utils::read.csv(text = out, na.strings = "NA", stringsAsFactors = FALSE, colClasses = "character")
}
now <- function(f) {
  utils::read.csv(file.path(dir_eng, f), na.strings = "NA", stringsAsFactors = FALSE, colClasses = "character")
}

moved <- function(old, new, key, skip = character()) {
  old$key <- do.call(paste, old[key])
  new$key <- do.call(paste, new[key])
  only <- rbind(
    if (any(!old$key %in% new$key)) data.frame(key = setdiff(old$key, new$key), column = "(row)", old = "present", new = "absent"),
    if (any(!new$key %in% old$key)) data.frame(key = setdiff(new$key, old$key), column = "(row)", old = "absent", new = "present")
  )
  both <- intersect(old$key, new$key)
  cols <- setdiff(intersect(names(old), names(new)), c(key, "key", skip))
  diffs <- do.call(rbind, lapply(cols, function(cc) {
    o <- old[[cc]][match(both, old$key)]
    n <- new[[cc]][match(both, new$key)]
    d <- !mapply(identical, o, n)
    if (any(d)) data.frame(key = both[d], column = cc, old = o[d], new = n[d])
  }))
  res <- rbind(only, diffs)
  # Long messages (a render's log) are cut so the table stays one line per value.
  if (!is.null(res)) for (cc in c("old", "new")) res[[cc]] <- substr(gsub("\\s+", " ", res[[cc]]), 1, 60)
  if (is.null(res)) data.frame(key = character(), column = character(), old = character(), new = character()) else
    res[order(res$key, res$column, method = "radix"), ]
}

res_old <- at_ref("results_quarto.csv")
res_new <- now("results_quarto.csv")
cat("Versions at", ref, ":", paste(unique(paste(res_old$quarto, res_old$typst, res_old$pandoc, sep = " | ")), collapse = "; "), "\n")
cat("Versions now:", paste(unique(paste(res_new$quarto, res_new$typst, res_new$pandoc, sep = " | ")), collapse = "; "), "\n\n")

cat("## results_quarto.csv\n")
r <- moved(res_old[res_old$stem != "control", ], res_new[res_new$stem != "control", ], c("stem", "output"),
           skip = c("render_s", "run_utc", "quarto", "typst", "pandoc"))
print(r, row.names = FALSE)

cat("\n## checks_quarto.csv\n")
k <- moved(at_ref("checks_quarto.csv"), now("checks_quarto.csv"), "file")
print(k, row.names = FALSE)
cat("\n", nrow(r), "results values and", nrow(k), "checks values moved\n")
