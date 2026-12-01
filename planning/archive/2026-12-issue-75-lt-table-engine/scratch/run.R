for (baked in c(FALSE, TRUE)) for (out in c("web", "paged")) {
  stem <- paste0(if (baked) "baked" else "dyn", "_", out)
  fmt <- if (out == "web") bookdown::html_document2(self_contained = TRUE) else pagedown::html_paged()
  h <- tryCatch(rmarkdown::render("smoke.Rmd", fmt, output_file = paste0(stem, ".html"), params = list(baked = baked), quiet = TRUE, envir = new.env()), error = function(e) {cat(stem, "RENDER ERROR:", conditionMessage(e), "\n"); NULL})
  if (is.null(h)) next
  src <- readLines(h, warn = FALSE)
  cat(stem, "caption lines:", sum(grepl("<caption", src)), " 'Table 1' in html:", sum(grepl("Table 1", src)), " <table:", sum(grepl("<table", src)), " lt script:", sum(grepl("LT=window.LT", src)), "\n")
  if (out == "paged") {
    pdf <- tryCatch(pagedown::chrome_print(h, timeout = 60, verbose = 0), error = function(e) {cat(stem, "PRINT ERROR:", conditionMessage(e), "\n"); NULL})
    if (!is.null(pdf)) { tx <- paste(pdftools::pdf_text(pdf), collapse = "\n"); ids <- sum(sapply(101:140, function(i) grepl(as.character(i), tx))); cat(stem, "PDF pages:", pdftools::pdf_info(pdf)$pages, " ids found:", ids, "/40  caption:", regmatches(tx, regexpr("Table [0-9.]+:?[^\n]{0,30}", tx)), "\n") }
  }
}
