for (baked in c(FALSE, TRUE)) {
  stem <- paste0(if (baked) "baked" else "dyn", "_ovonly")
  h <- rmarkdown::render("smoke3.Rmd", pagedown::html_paged(), output_file = paste0(stem, ".html"), params = list(baked = baked), quiet = TRUE, envir = new.env())
  t0 <- Sys.time()
  pdf <- tryCatch(pagedown::chrome_print(h, timeout = 90, verbose = 0), error = function(e) {cat(stem, "PRINT ERROR:", conditionMessage(e), "\n"); NULL})
  if (is.null(pdf)) next
  w <- pdftools::pdf_data(pdf); tx <- unlist(lapply(w, `[[`, "text"))
  ids <- intersect(as.character(101:300), tx)
  hdr <- sum(sapply(w, function(p) "name" %in% p$text))
  cat(stem, sprintf("%.1fs", as.numeric(Sys.time()-t0, units="secs")), "pages:", length(w), " ids:", length(ids), "/200  pages with header:", hdr, " missing first few:", head(setdiff(as.character(101:300), ids), 5), "\n")
}
