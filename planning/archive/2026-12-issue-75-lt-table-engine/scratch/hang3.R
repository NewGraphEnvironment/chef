src <- "research/table-engine/out/web/lt_static_f9_rowavoid_paged.html"
h <- paste(readLines(src, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
d <- commandArgs(TRUE)[1]
run <- function(name, h2, to = 45) {
  f <- file.path(d, paste0(name, ".html")); writeLines(h2, f, useBytes = TRUE)
  t0 <- Sys.time()
  r <- tryCatch({pdf <- pagedown::chrome_print(f, timeout = to, verbose = 0); paste("ok", pdftools::pdf_info(pdf)$pages, "pages")}, error = function(e) "TIMEOUT")
  cat(sprintf("%-22s %-14s %.0fs\n", name, r, as.numeric(Sys.time() - t0, units = "secs")))
}
has_line <- "tr:not(:has(~ tr th.lt-row-group)) th.lt-row-group { border-bottom: none; }"
cat("has line present:", grepl(has_line, h, fixed = TRUE), "\n")
run("no_has_rule", sub(has_line, "", h, fixed = TRUE))
# every nested block flattened would be a rewrite; instead drop the tbody block whole
tb <- regexpr("tbody \\{[^}]*(\\{[^}]*\\}[^}]*)*\\}", h)
run("no_tbody_block", if (tb > 0) paste0(substr(h, 1, tb - 1), substr(h, tb + attr(tb, "match.length"), nchar(h))) else h)
