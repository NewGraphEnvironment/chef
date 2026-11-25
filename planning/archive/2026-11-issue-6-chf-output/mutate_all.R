muts <- list(
  M1_paged_never      = list("chf_output", 'isTRUE(knitr::opts_knit$get("is.paged.js"))', "FALSE"),
  M2_paged_any_value  = list("chf_output", 'isTRUE(knitr::opts_knit$get("is.paged.js"))', '!is.null(knitr::opts_knit$get("is.paged.js"))'),
  M3_guard_no_knit    = list("chf_output", 'isTRUE(getOption("knitr.in.progress")) && ', "FALSE && "),
  M4_guard_drop_null  = list("chf_output", '!is.null(old) &&', ""),
  M5_floor_0.20       = list("chf_output", '< "0.21"', '< "0.20"'),
  M6_floor_le_0.21    = list("chf_output", '< "0.21"', '<= "0.21"'),
  M7_reader_null      = list("chf_pagedown_version", 'getNamespaceVersion(pkg)[[1]]', "NULL"),
  M8_reader_no_check  = list("chf_pagedown_version", '!isNamespaceLoaded(pkg)', "FALSE"),
  M9_shiny_never      = list("chf_output", 'isNamespaceLoaded("shiny") && shiny::isRunning()', "FALSE"),
  M10_web_is_shiny    = list("chf_output", '"web"\n}', '"shiny"\n}')
)
src <- readLines("R/chf_output.R")
src <- src[!grepl("^#'", src)]   # mutate code, never the roxygen text
for (nm in names(muts)) {
  m <- muts[[nm]]
  txt <- paste(src, collapse = "\n")
  if (!grepl(m[[2]], txt, fixed = TRUE)) { cat(nm, "| PATTERN NOT IN CODE\n"); next }
  mutated <- sub(m[[2]], m[[3]], txt, fixed = TRUE)
  out <- callr_like <- NULL
  f <- tempfile(fileext = ".R"); writeLines(mutated, f)
  res <- system2(file.path(R.home("bin"), "Rscript"), c("-e", shQuote(sprintf(
    'pkgload::load_all(quiet=TRUE); e <- new.env(); sys.source("%s", e); ns <- asNamespace("chef"); for (fn in c("chf_output","chf_pagedown_version")) { g <- get(fn, e); environment(g) <- ns; for (en in list(ns, as.environment("package:chef"))) { unlockBinding(fn, en); assign(fn, g, envir = en) } }; r <- as.data.frame(testthat::test_file("tests/testthat/test-chf_output.R", reporter = "silent")); cat("RED", sum(r$failed > 0 | r$error), "of", nrow(r), ":", paste(r$test[r$failed > 0 | r$error], collapse = "; "), "\\n")', f))),
    stdout = TRUE, stderr = TRUE, env = "NOT_CRAN=true")
  cat(nm, "|", tail(grep("^RED", res, value = TRUE), 1), "\n")
}
