# Does an lt table survive a row taller than a page (chef#75)? probe_tall_row.R's question
# (chef#7) asked of lt: twenty rows of the test table as an lt table (plain, 9 px, full width,
# auto_format off so ids print whole, its wrapper's overflow visible and chef's print spacing:
# 1 px cell padding and no header side borders), with row 5's comment replaced by the table's
# longest comment (1,495 characters) repeated `reps` times plus an end marker. Each
# configuration renders with pagedown::html_paged on a letter page with 30 mm margins, with and
# without `.lt-table tr { break-inside: avoid; }`, and prints with chrome_print() under a 90 s
# limit. reps = 0 is the control: a short comment.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_lt_tall_row.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
pscis <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE,
                         encoding = "UTF-8")
names(pscis) <- gsub("_", " ", tolower(names(pscis)))
long <- pscis[["assessment comment"]][which.max(nchar(pscis[["assessment comment"]]))]

print_one <- function(reps, rule) {
  tab <- pscis[1:20, ]
  tab[["assessment comment"]][5] <- paste(c(rep(long, reps), "tallrowend"), collapse = " ")
  d <- tempfile("lt-tall-row-")
  dir.create(d)
  saveRDS(tab, file.path(d, "tab.rds"))
  writeLines(c(
    "---", "title: probe", "---", "",
    "```{r t, echo = FALSE}",
    "lt::lt(readRDS('tab.rds'), auto_format = FALSE)",
    "```"
  ), file.path(d, "index.Rmd"))
  writeLines(c(
    "@page { size: 8.5in 11in; margin: 30mm; }",
    "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
    ".lt-table { font-size: 9px; width: 100%; }",
    ".lt-wrap { overflow: visible !important; }",
    ".lt-table th, .lt-table td { padding: 1px !important; }",
    ".lt-table thead th { border-left: 0 !important; border-right: 0 !important; }",
    if (rule) ".lt-table tr { break-inside: avoid; }"
  ), file.path(d, "page.css"))
  html <- withr::with_dir(d, rmarkdown::render(
    "index.Rmd", pagedown::html_paged(css = c("default-fonts", "default-page", "default", "page.css")),
    quiet = TRUE, envir = new.env()
  ))
  t0 <- Sys.time()
  res <- tryCatch({
    pdf <- suppressWarnings(pagedown::chrome_print(html, output = file.path(d, "p.pdf"), timeout = 90))
    words <- unlist(lapply(pdftools::pdf_data(pdf), `[[`, "text"))
    list(status = "ok", pages = pdftools::pdf_info(pdf)$pages,
         id_printed = as.character(tab[["stream crossing id"]][5]) %in% words,
         end_printed = "tallrowend" %in% words)
  }, error = function(e) list(status = "timeout", pages = NA_integer_, id_printed = NA, end_printed = NA))
  data.frame(reps = reps, comment_chars = nchar(tab[["assessment comment"]][5]), rule = rule,
             status = res$status, print_s = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1),
             pages = res$pages, id_printed = res$id_printed, end_printed = res$end_printed,
             lt = as.character(utils::packageVersion("lt")),
             run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
}

runs <- expand.grid(rule = c(FALSE, TRUE), reps = c(0L, 1L, 2L, 6L))
res <- do.call(rbind, Map(print_one, runs$reps, runs$rule))
utils::write.csv(res, file.path(dir_eng, "results_lt_tall_row.csv"), row.names = FALSE, na = "NA")
print(res, row.names = FALSE)
