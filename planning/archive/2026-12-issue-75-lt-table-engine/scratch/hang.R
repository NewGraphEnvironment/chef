src <- "research/table-engine/out/web/lt_static_f9_rowavoid_paged.html"
h <- paste(readLines(src, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
d <- commandArgs(TRUE)[1]
variant <- function(name, h2) {
  f <- file.path(d, paste0(name, ".html")); writeLines(h2, f, useBytes = TRUE)
  t0 <- Sys.time()
  r <- tryCatch({pdf <- pagedown::chrome_print(f, timeout = 45, verbose = 0); paste("ok", pdftools::pdf_info(pdf)$pages, "pages")}, error = function(e) paste("FAIL", substr(conditionMessage(e), 1, 60)))
  cat(sprintf("%-14s %-30s %.0fs\n", name, r, as.numeric(Sys.time() - t0, units = "secs")))
}
add <- function(css) sub("</head>", paste0("<style>", css, "</style></head>"), h, fixed = TRUE)
variant("asis", h)
variant("thead_static", add(".lt-table thead { position: static !important; }"))
# lt's own stylesheet: the <style> block holding ".lt-wrap { overflow-x: auto; }"
i <- regexpr("<style[^>]*>[^<]*\\.lt-wrap \\{ overflow-x: auto; \\}[^<]*</style>", h)
cat("lt.css block found:", i > 0, attr(i, "match.length"), "\n")
variant("no_lt_css", if (i > 0) paste0(substr(h, 1, i - 1), substr(h, i + attr(i, "match.length"), nchar(h))) else h)
variant("no_caption_div", gsub('<div class="lt-title">\\s*([^<]*)\\s*</div>', "\\1", h, perl = TRUE))
