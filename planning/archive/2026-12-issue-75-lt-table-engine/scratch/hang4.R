src <- "research/table-engine/out/web/lt_static_f9_rowavoid_paged.html"
h <- paste(readLines(src, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
d <- commandArgs(TRUE)[1]
i <- regexpr("<style[^>]*>[^<]*\\.lt-wrap \\{ overflow-x: auto; \\}[^<]*</style>", h)
strip <- paste0(substr(h, 1, i - 1), substr(h, i + attr(i, "match.length"), nchar(h)))
flat <- paste(readLines(file.path(d, "flat.css")), collapse = "\n")
run <- function(name, h2, to = 45) {
  f <- file.path(d, paste0(name, ".html")); writeLines(h2, f, useBytes = TRUE)
  t0 <- Sys.time()
  r <- tryCatch({pdf <- pagedown::chrome_print(f, timeout = to, verbose = 0); paste("ok", pdftools::pdf_info(pdf)$pages, "pages")}, error = function(e) "TIMEOUT")
  cat(sprintf("%-22s %-14s %.0fs\n", name, r, as.numeric(Sys.time() - t0, units = "secs")))
}
ins <- function(css) sub("</head>", paste0("<style>", css, "</style></head>"), strip, fixed = TRUE)

lines <- readLines(file.path(d, "flat.css"))
for (k in 2:length(lines)) run(paste0("wrap_plus_", k), ins(paste(lines[c(1, k)], collapse = "\n")))
