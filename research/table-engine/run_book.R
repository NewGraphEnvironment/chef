# The book case (chef#3): one Quarto book source rendered to the web book and to a
# Typst PDF, with a numbered table, cross-references and a list of tables. The
# table path, column count and Typst rules are the grid's best (run_quarto.R):
# kable_html, 9 columns at 9 pt, breakable figure, rows kept whole, which split and
# overprinted no row, with 3 or 4 unbreakable words past the right margin; its long rows
# run off the page foot and lose their ends (probe_tall_rows.R, chef#4).
#
# Two list-of-tables variants go to Typst (chef#4): q_book, with the raw Typst
# outline that stood in for a list of tables before Quarto 1.11, and q_book_lotq, with
# no raw outline and `lot: true`, so a list in that PDF is the book format's own.
#
# Outputs go where check_outputs.R reads the Quarto runs: out/typst/q_book.pdf,
# out/typst/q_book_lotq.pdf and out/web/q_book.html; rows go to results_quarto.csv.
# Run after run_quarto.R has finished, never beside it: both write results_quarto.csv.
#
# Usage, from the repo root:
#   Rscript research/table-engine/run_book.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
quarto <- Sys.getenv("QUARTO", "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto")
stopifnot(file.exists(quarto))
# As run_quarto.R's grid: juice left failing, as on these machines (run_quarto.R, "juice").
Sys.unsetenv("DENO_NO_PACKAGE_JSON")

path <- "kable_html"
ncol <- 9L
# The rules, as typst lines separated by a literal \n.
rules <- paste(
  '#show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)',
  '#show figure.where(kind: "quarto-float-tbl"): set text(size: 9pt)',
  '#set table.cell(breakable: false)',
  sep = "\\n"
)

version_of <- function(args) {
  r <- processx::run(quarto, args, timeout = 60, error_on_status = FALSE)
  l <- trimws(strsplit(paste(r$stdout, r$stderr, sep = "\n"), "\n", fixed = TRUE)[[1]])
  l[nzchar(l)][1]
}
versions <- c(quarto = version_of("--version"), typst = version_of(c("typst", "--version")),
              pandoc = version_of(c("pandoc", "--version")))

render_book <- function(to, lot = "raw") {
  stem <- if (lot == "raw") "q_book" else "q_book_lotq"
  work <- tempfile("chef-book-")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  file.copy(list.files(file.path(dir_eng, "book"), full.names = TRUE, all.files = TRUE, no.. = TRUE), work)
  file.copy(file.path(dir_eng, "table.csv"), work)
  out_file <- if (to == "typst") file.path(dir_eng, "out", "typst", paste0(stem, ".pdf")) else
    file.path(dir_eng, "out", "web", paste0(stem, ".html"))
  unlink(out_file)
  t0 <- Sys.time()
  r <- processx::run(quarto, c("render", "--to", to, if (lot == "quarto") c("-M", "lot:true"),
                               if (to == "typst") c("-M", "keep-typ:true")), wd = work,
                     timeout = 300, error_on_status = FALSE, cleanup_tree = TRUE,
                     env = c("current", CHEF_PATH = path, CHEF_NCOL = ncol, CHEF_TYPST_RULES = rules,
                             CHEF_LOT = lot))
  render_s <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  # The PDF is named for the book's title; the table is in the results chapter's page.
  made <- if (to == "typst") list.files(file.path(work, "_book"), "\\.pdf$", full.names = TRUE) else
    file.path(work, "_book", "results.html")
  ok <- identical(r$status, 0L) && !isTRUE(r$timeout) && length(made) == 1 && file.exists(made)
  if (ok) file.copy(made, out_file, overwrite = TRUE)
  # The Typst source, kept beside the PDF (chef#4): it shows what each outline targets,
  # the figure kind, and whether `lot: true` reached the book format.
  if (to == "typst") {
    f_typ <- sub("\\.pdf$", ".typ", out_file)
    unlink(f_typ)
    typ <- list.files(work, "\\.typ$", recursive = TRUE, full.names = TRUE)
    typ <- typ[!grepl("(^|/)(_extensions|\\.quarto)/", sub(work, "", typ, fixed = TRUE))]
    if (length(typ) == 1) file.copy(typ, f_typ) else
      warning(stem, ": expected one kept .typ, found ", length(typ), call. = FALSE)
  }
  msg <- if (ok) (if (grepl("Running juice failed", r$stderr, fixed = TRUE)) "juice failed" else "") else
    substr(gsub("\\s+", " ", gsub("\033\\[[0-9;]*m", "", r$stderr)), 1, 300)
  data.frame(
    stem = stem, path = path, truncate = 0L, ncol = ncol, font_pt = 9, breakable = TRUE, rowkeep = TRUE,
    colwidths = "default", output = to,
    status = if (isTRUE(r$timeout)) "timeout" else if (ok) "ok" else "error",
    render_s = round(render_s, 1),
    pages = if (ok && to == "typst") pdftools::pdf_info(out_file)$pages else NA_integer_,
    message = msg, quarto = versions[["quarto"]], typst = versions[["typst"]], pandoc = versions[["pandoc"]],
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

rows <- rbind(render_book("html"), render_book("typst"), render_book("typst", lot = "quarto"))
f_res <- file.path(dir_eng, "results_quarto.csv")
old <- utils::read.csv(f_res, na.strings = "NA", stringsAsFactors = FALSE, colClasses = c(message = "character"))
old$message[is.na(old$message)] <- ""
# Every book row is replaced, so no book variant from an earlier run survives this one.
res <- rbind(old[!startsWith(old$stem, "q_book"), names(rows)], rows)
res <- res[order(res$stem != "control", res$stem, res$output, res$run_utc, method = "radix"), ]
utils::write.csv(res, f_res, row.names = FALSE, na = "NA")
print(rows[, c("stem", "output", "status", "render_s", "pages", "message")], row.names = FALSE)
