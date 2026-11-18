# Where does Quarto's juice step cut a long HTML table? (chef#4)
#
# For Typst, Quarto inlines each raw HTML table's CSS by running share/scripts/juice.ts.
# Under RStudio's bundled Quarto juice fails (Deno cannot write deno.lock beside RStudio's
# package.json), so DENO_NO_PACKAGE_JSON=1 is set here to make it run. Each input goes
# through juice alone, its output captured two ways, written to a file and read through a
# pipe, and compared with the input: its size, the first byte that differs, and where the
# output picks the input up again.
#
# Inputs, all ASCII:
#   - one-column tables of short rows, with one long cell placed across byte 65,536 (5,000
#     and 2,000 characters), or ending before it (5,000), and a short-rows table of 87 KB;
#   - the book's table: knitr::kable(format = "html") of the test table at 9 columns.
# A table juice returns whole comes back within a few bytes of its size (juice drops some
# whitespace); a cut one is short by thousands, and the gap before byte 65,536 is the cut.
#
# Writes only to a temporary directory. Usage, from the repo root:
#   Rscript research/table-engine/probe_juice_cut.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
quarto <- Sys.getenv("QUARTO", "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto")
stopifnot(file.exists(quarto))
juice_ts <- normalizePath(file.path(dirname(quarto), "..", "share", "scripts", "juice.ts"), mustWork = TRUE)
work <- tempfile("chef-juice-")
dir.create(work)

short_rows <- function(n_bytes) {
  rows <- character(); size <- nchar("<table>")
  repeat {
    r <- sprintf("<tr><td>row %06d</td></tr>\n", length(rows))
    if (size + nchar(r) > n_bytes) break
    rows <- c(rows, r); size <- size + nchar(r)
  }
  rows
}
long_cell_table <- function(cell_chars, across = TRUE) {
  start <- if (across) 65536 - cell_chars %/% 2 else 65536 - cell_chars - 2000
  paste0("<table>", paste(short_rows(start), collapse = ""),
         "<tr><td>", strrep("word ", cell_chars %/% 5), "</td></tr>\n",
         paste(sprintf("<tr><td>tail %06d</td></tr>\n", 0:199), collapse = ""), "</table>")
}
tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE, encoding = "UTF-8")
tab9 <- tab[, unique(c(1:8, ncol(tab)))]
names(tab9) <- gsub("_", " ", tolower(names(tab9)))

inputs <- list(
  "5,000-character cell across byte 65,536" = long_cell_table(5000),
  "2,000-character cell across byte 65,536" = long_cell_table(2000),
  "5,000-character cell ending before it" = long_cell_table(5000, across = FALSE),
  "short rows only, 87 KB" = paste0("<table>", paste(short_rows(87000), collapse = ""), "</table>"),
  "the book's table (kable_html, 9 columns)" = paste(as.character(knitr::kable(tab9, format = "html")), collapse = "\n")
)

run_juice <- function(f_in, capture) {
  env <- c("current", DENO_NO_PACKAGE_JSON = "1")
  if (capture == "file") {
    f_out <- file.path(work, "out.html")
    r <- processx::run(quarto, c("run", juice_ts, f_in), env = env, stdout = f_out, error_on_status = FALSE,
                       timeout = 120)
    list(status = r$status, out = readBin(f_out, "raw", file.size(f_out)))
  } else {
    r <- processx::run(quarto, c("run", juice_ts, f_in), env = env, error_on_status = FALSE, timeout = 120)
    list(status = r$status, out = charToRaw(r$stdout))
  }
}
grid <- expand.grid(capture = c("file", "pipe"), input = names(inputs), stringsAsFactors = FALSE)
res <- do.call(rbind, lapply(seq_len(nrow(grid)), function(i) {
  nm <- grid$input[i]; capture <- grid$capture[i]
  f_in <- file.path(work, "in.html")
  writeBin(charToRaw(inputs[[nm]]), f_in)
  r <- run_juice(f_in, capture)
  a <- charToRaw(inputs[[nm]]); b <- r$out
  n <- min(length(a), length(b))
  first <- which(a[seq_len(n)] != b[seq_len(n)])[1]
  # Where the output resumes the input after the first difference: the input offset whose next
  # 40 bytes match the output's 40 bytes at the difference.
  resume <- NA_integer_
  if (!is.na(first) && length(b) >= first + 40) {
    probe <- rawToChar(b[first:(first + 39)])
    hit <- regexpr(probe, rawToChar(a), fixed = TRUE)
    if (hit > 0) resume <- as.integer(hit)
  }
  data.frame(input = nm, capture = capture, status = r$status, bytes_in = length(a), bytes_out = length(b),
             lost = length(a) - length(b), first_diff = first, output_resumes_at_input = resume)
}))
print(res, row.names = FALSE, right = FALSE)
