src <- "research/table-engine/out/web/lt_static_f9_rowavoid_pad1_paged.html"
h <- paste(readLines(src, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
d <- commandArgs(TRUE)[1]
i <- regexpr("<style[^>]*>[^<]*\\.lt-wrap \\{ overflow-x: auto; \\}[^<]*</style>", h)
stopifnot(i > 0)
strip <- paste0(substr(h, 1, i - 1), substr(h, i + attr(i, "match.length"), nchar(h)))
lines <- readLines(file.path(d, "flat.css"))
run <- function(name, keep) {
  css <- paste(lines[keep], collapse = "\n")
  f <- file.path(d, paste0(name, ".html")); writeLines(sub("</head>", paste0("<style>", css, "</style></head>"), strip, fixed = TRUE), f, useBytes = TRUE)
  t0 <- Sys.time()
  r <- tryCatch({pdf <- pagedown::chrome_print(f, timeout = 45, verbose = 0); paste("ok", pdftools::pdf_info(pdf)$pages, "pages")}, error = function(e) "TIMEOUT")
  cat(sprintf("%-16s %-14s %.0fs\n", name, r, as.numeric(Sys.time() - t0, units = "secs")))
}
run("wrap", 1)
run("all_but_pad", setdiff(1:12, 3))
run("w_2_9_10", c(1, 2, 9, 10))
run("w_9_10", c(1, 9, 10))
run("w_2", c(1, 2))
run("w_4_5", c(1, 4, 5))
run("all_but_9_10", setdiff(1:12, c(3, 9, 10)))
run("all_but_4_5", setdiff(1:12, c(3, 4, 5)))
