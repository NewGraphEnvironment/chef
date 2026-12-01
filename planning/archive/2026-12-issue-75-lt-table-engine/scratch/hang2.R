src <- "research/table-engine/out/web/lt_static_f9_rowavoid_paged.html"
h <- paste(readLines(src, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
d <- commandArgs(TRUE)[1]
variant <- function(name, css) {
  f <- file.path(d, paste0(name, ".html")); writeLines(sub("</head>", paste0("<style>", css, "</style></head>"), h, fixed = TRUE), f, useBytes = TRUE)
  t0 <- Sys.time()
  r <- tryCatch({pdf <- pagedown::chrome_print(f, timeout = 45, verbose = 0); paste("ok", pdftools::pdf_info(pdf)$pages, "pages")}, error = function(e) "TIMEOUT")
  cat(sprintf("%-22s %-14s %.0fs\n", name, r, as.numeric(Sys.time() - t0, units = "secs")))
}
variant("no_th_side_borders", ".lt-table thead th { border-left: 0 !important; border-right: 0 !important; }")
variant("pad_3px", ".lt-table th, .lt-table td { padding: 3px !important; }")
variant("no_margin_auto", ".lt-table { margin: 1em 0 !important; }")
variant("collapse", ".lt-table { border-collapse: collapse !important; }")
