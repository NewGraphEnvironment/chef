# Render the test table through Quarto to Typst (the print path under test) and to
# HTML, and record what happened (chef#3). The Quarto counterpart of run_engines.R.
#
# Each render is its own `quarto render` process with a hard timeout (processx kills
# the whole tree), so a render that wedges is recorded as a timeout and the loop goes
# on. The first row is a control: a trivial page rendered to Typst, which separates a
# Quarto or Typst problem from a document problem.
#
# Quarto is called by absolute path: the RStudio bundle by default, or $QUARTO. Each
# Quarto release ships its own Typst and Pandoc, so all three versions go on every row.
#
# The Typst grid, every combination of:
#   path       kable_md (knitr pipe table), kable_html (knitr HTML table, which Quarto
#              parses into a table of its own), gt
#   truncate   comments in full, and cut to 300 characters
#   size       13 columns at 9 pt; 9 columns at 9 pt; 13 columns at 7 pt
#   breakable  the table's figure left unbreakable (Typst's default), breakable, or
#              breakable with every cell unbreakable, so no row splits (rowkeep)
#   colwidths  Quarto's default (widths from the markdown, `tbl-colwidths: auto`), or
#              `tbl-colwidths: false` (equal columns)
# HTML runs once per path and truncation, at the base size, for the caption and
# cross-reference.
#
# kableExtra (kable_styling() on the HTML table) runs at the base size only. Its HTML
# dependency makes Quarto refuse the document for Typst, and `prefer-html: true`, which
# the error message offers, is honoured only for markdown outputs (share/rmd/execute.R,
# is_html_prefered(), the same file in Quarto 1.8.25 and 1.10.19), so every Typst variant
# would fail the same way.
#
# juice (chef#4). For Typst, Quarto inlines each raw HTML table's CSS by running
# share/scripts/juice.ts with Deno. Under RStudio's bundled Quarto, Deno finds RStudio's
# own package.json above the script and fails to write deno.lock into the root-owned
# app, so juice never runs, the table reaches Typst without its CSS (gt's styles), and
# the render still exits 0. DENO_NO_PACKAGE_JSON=1 lets juice run, but then juice can
# return a long table short of its input and Quarto drops the whole table with a warning
# (probe_juice_cut.R; research/table-quarto-typst.md, "HTML tables and juice"). So the grid runs as these
# machines do, with the variable unset and juice failing; CHEF_JUICE=on sets it and
# adds "_juice" to each stem, for spot runs that measure the drop. A render whose log
# says juice failed records "juice failed" in `message` even when it printed.
#
# Usage, from the repo root:
#   Rscript research/table-engine/run_quarto.R                  # the whole grid
#   Rscript research/table-engine/run_quarto.R kable_md         # one path
#   Rscript research/table-engine/run_quarto.R only=q_gt_brk    # one stem (both outputs where defined)
#   CHEF_JUICE=on Rscript research/table-engine/run_quarto.R only=q_gt    # as q_gt_juice

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
dir_typ <- file.path(dir_eng, "out", "typst")
dir_web <- file.path(dir_eng, "out", "web")   # gitignored
dir.create(dir_typ, recursive = TRUE, showWarnings = FALSE)
dir.create(dir_web, recursive = TRUE, showWarnings = FALSE)

quarto <- Sys.getenv("QUARTO", "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto")
stopifnot(file.exists(quarto))
juice <- Sys.getenv("CHEF_JUICE", "off")
stopifnot(juice %in% c("on", "off"))
# Set or cleared here, the quarto processes below inherit it.
if (juice == "on") Sys.setenv(DENO_NO_PACKAGE_JSON = "1") else Sys.unsetenv("DENO_NO_PACKAGE_JSON")
first_line <- function(args) {
  r <- processx::run(quarto, args, timeout = 60, error_on_status = FALSE)
  if (r$status != 0) stop("`quarto ", paste(args, collapse = " "), "` failed: ", r$stderr)
  # `quarto typst --version` writes to stderr, the others to stdout
  l <- trimws(strsplit(paste(r$stdout, r$stderr, sep = "\n"), "\n", fixed = TRUE)[[1]])
  l <- l[nzchar(l)]
  stopifnot(length(l) > 0)
  l[1]
}
v_quarto <- first_line("--version")
v_typst <- first_line(c("typst", "--version"))
v_pandoc <- first_line(c("pandoc", "--version"))
cat("quarto", v_quarto, "|", v_typst, "|", v_pandoc, "\n")

paths_all <- c("kable_md", "kable_html", "gt", "kableExtra")
args <- commandArgs(trailingOnly = TRUE)
only <- sub("^only=", "", args[startsWith(args, "only=")])
args <- args[!startsWith(args, "only=")]
paths <- if (length(args)) args else paths_all
stopifnot(all(paths %in% paths_all), length(only) <= 1)

sizes <- data.frame(size = c("base", "c9", "f7"), ncol = c(0L, 9L, 0L), font_pt = c(9, 9, 7))
typ <- merge(
  expand.grid(path = paths, truncate = c(0L, 300L), size = sizes$size, breakable = c(FALSE, TRUE),
              rowkeep = c(FALSE, TRUE), colwidths = c("default", "off"), output = "typst",
              stringsAsFactors = FALSE),
  sizes, by = "size"
)
typ <- typ[typ$breakable | !typ$rowkeep, ]   # rowkeep only matters once the table can break
web <- merge(
  expand.grid(path = paths, truncate = c(0L, 300L), size = "base", breakable = FALSE,
              rowkeep = FALSE, colwidths = "default", output = "html", stringsAsFactors = FALSE),
  sizes, by = "size"
)
runs <- rbind(typ, web)
runs <- runs[runs$path != "kableExtra" | (runs$size == "base" & !runs$breakable & runs$colwidths == "default"), ]
runs$stem <- paste0(
  "q_", runs$path, ifelse(runs$truncate > 0, paste0("_cut", runs$truncate), ""),
  ifelse(runs$ncol > 0, paste0("_c", runs$ncol), ""),
  ifelse(runs$font_pt != 9, paste0("_f", runs$font_pt), ""),
  ifelse(runs$breakable, "_brk", ""), ifelse(runs$rowkeep, "_keep", ""),
  ifelse(runs$colwidths == "off", "_cwoff", "")
)
runs <- runs[order(runs$path, runs$truncate, runs$size, runs$breakable, runs$rowkeep, runs$colwidths, runs$output), ]
if (length(only)) runs <- runs[runs$stem == only, ]
if (juice == "on") runs$stem <- paste0(runs$stem, "_juice")
stopifnot(nrow(runs) > 0, !anyDuplicated(paste(runs$stem, runs$output)))

timeout_render <- 300

render <- function(dir_src, files, qmd, out_file, render_args) {
  work <- tempfile("chef-quarto-")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  # Render from a copy, so Quarto's intermediates never land in the repo.
  file.copy(file.path(dir_src, files), work)
  out_name <- basename(out_file)
  unlink(out_file)   # a failed run must not leave an earlier run's output standing
  t0 <- Sys.time()
  r <- tryCatch(
    processx::run(quarto, c("render", qmd, render_args, "--output", out_name), wd = work,
                  timeout = timeout_render, error_on_status = FALSE, cleanup_tree = TRUE),
    error = function(e) list(status = NA_integer_, timeout = inherits(e, "system_command_timeout_error"),
                             stderr = conditionMessage(e))
  )
  render_s <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  made <- file.path(work, out_name)
  status <- if (isTRUE(r$timeout)) "timeout" else if (identical(r$status, 0L) && file.exists(made)) "ok" else "error"
  if (status == "ok") file.copy(made, out_file, overwrite = TRUE)
  juice_failed <- grepl("Running juice failed", r$stderr, fixed = TRUE)
  msg <- if (status == "ok") (if (juice_failed) "juice failed" else "") else {
    e <- strsplit(r$stderr, "\n", fixed = TRUE)[[1]]
    e <- gsub("\033\\[[0-9;]*m", "", e)
    paste(utils::tail(e[grepl("error", e, ignore.case = TRUE) | seq_along(e) > length(e) - 3], 4), collapse = " ")
  }
  list(status = status, render_s = render_s,
       pages = if (status == "ok" && grepl("\\.pdf$", out_file)) pdftools::pdf_info(out_file)$pages else NA_integer_,
       message = substr(gsub("[\r\n]+", " ", msg), 1, 300))
}

row_of <- function(r, run) {
  data.frame(
    stem = run$stem, path = run$path, truncate = run$truncate, ncol = run$ncol, font_pt = run$font_pt,
    breakable = run$breakable, rowkeep = run$rowkeep, colwidths = run$colwidths, output = run$output, status = r$status,
    render_s = round(r$render_s, 1), pages = r$pages, message = r$message,
    quarto = v_quarto, typst = v_typst, pandoc = v_pandoc,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

# Each row is written to results_quarto.csv as soon as its run ends, replacing an
# earlier row for the same stem and output (control rows from this Quarto version are
# all kept), so a crash loses nothing.
f_res <- file.path(dir_eng, "results_quarto.csv")
write_row <- function(row) {
  res <- row
  if (file.exists(f_res)) {
    # message as character: a file whose messages are all empty reads them back as NA otherwise
    old <- utils::read.csv(f_res, na.strings = "NA", stringsAsFactors = FALSE,
                           colClasses = c(message = "character", quarto = "character"))[, names(row)]
    old$message[is.na(old$message)] <- ""
    # A control row from another Quarto version goes (chef#4): the grid rows it vouched
    # for are being replaced, and the file should hold one version.
    old <- old[!(old$stem == "control" & old$quarto != row$quarto), ]
    key <- function(d) ifelse(d$stem == "control", paste("control", d$run_utc), paste(d$stem, d$output))
    res <- rbind(old[!key(old) %in% key(row), ], row)
  }
  res <- res[order(res$stem != "control", res$stem, res$output, res$run_utc, method = "radix"), ]
  utils::write.csv(res, f_res, row.names = FALSE, na = "NA")
  print(row[, c("stem", "output", "status", "render_s", "pages")], row.names = FALSE)
}

# Control: a trivial page to Typst.
ctl <- tempfile("chef-quarto-ctl-")
dir.create(ctl)
writeLines(c("---", "title: control", "format: typst", "---", "", "control"), file.path(ctl, "control.qmd"))
write_row(row_of(
  render(ctl, "control.qmd", "control.qmd", tempfile(fileext = ".pdf"), c("--to", "typst")),
  data.frame(stem = "control", path = NA, truncate = NA, ncol = NA, font_pt = NA, breakable = NA,
             rowkeep = NA, colwidths = NA, output = "typst")
))

for (i in seq_len(nrow(runs))) {
  run <- runs[i, ]
  out_file <- if (run$output == "typst") file.path(dir_typ, paste0(run$stem, ".pdf")) else
    file.path(dir_web, paste0(run$stem, ".html"))
  render_args <- c(
    "--to", run$output,
    "-P", paste0("path:", run$path), "-P", paste0("truncate:", run$truncate),
    "-P", paste0("font_pt:", run$font_pt), "-P", paste0("ncol:", run$ncol),
    "-P", paste0("breakable:", tolower(run$breakable)), "-P", paste0("rowkeep:", tolower(run$rowkeep)),
    if (run$colwidths == "off") c("-M", "tbl-colwidths:false")
  )
  write_row(row_of(render(dir_eng, c("table-engine.qmd", "table.csv"), "table-engine.qmd", out_file,
                          render_args), run))
}
