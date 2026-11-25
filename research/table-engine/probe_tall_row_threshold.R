# At what row height does the rule that keeps rows whole hang chrome_print(), and does a row
# freed of the rule print instead (chef#13)?
#
# probe_row_height.R measured each row laid out on a page of its own with the header. Here one
# row (row 5 of the test table's first 20, at 9 px with all 13 columns, as chf_kable() writes
# them in the paged PDF) carries the table's longest comment cut or repeated to a length, so its
# height steps across the text block's height. For each length the row's height is measured
# that way in headless Chrome, then the table is printed with chrome_print() under a 90 s limit,
# twice: with chef's stylesheet as it stands (every row kept whole), and with the tall row given
# the class `chf-kable-split`, whose rule lets it break and starts it on a fresh page
# (`break-inside: auto; break-before: page`), the remedy #13 settled on. Recorded: the row's
# height, the header's, the outcome, and whether the row's id and the end marker printed.
#
# The fresh page is part of the remedy because a row split partway down a page loses its first
# fragment: with `break-inside: auto` alone, and with no rule at all, a 1,900-character row 5
# printed without its id, its short cells or the start of its comment; started on a fresh page,
# the same row printed whole across two pages (2026-11-17, by hand, recorded in the #13 archive).
# The last two lengths are run with the tall row as row 1 too, where it shares the first page
# with the caption.
#
# Run only while nothing else on the machine prints through Chrome or Quarto: contention reads
# as a false timeout at the cutoff.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_tall_row_threshold.R
# Writes research/table-engine/results_tall_row_threshold.csv.

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
f_out <- file.path(dir_eng, "results_tall_row_threshold.csv")
pkgload::load_all(normalizePath("."), quiet = TRUE)

pscis <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE,
                         encoding = "UTF-8")
names(pscis) <- gsub("_", " ", tolower(names(pscis)))
long <- pscis[["assessment comment"]][which.max(nchar(pscis[["assessment comment"]]))]
long3 <- paste(rep(long, 3), collapse = " ")
text_width <- 8.5 * 96 - 2 * 30 / 25.4 * 96
text_height <- 11 * 96 - 2 * 30 / 25.4 * 96

# Comment lengths, in characters, chosen from probe_row_height.R (1,495 characters is a 726 px
# row here, 2,991 a 1,404 px row) to step across the text block's 829 px.
lens <- c(1500L, 1600L, 1650L, 1700L, 1750L, 1800L, 1900L, 2100L)

paged_kable <- function(tab) {
  old <- knitr::opts_knit$get("is.paged.js")
  knitr::opts_knit$set(is.paged.js = TRUE)
  on.exit(knitr::opts_knit$set(is.paged.js = old))
  suppressWarnings(chf_kable(tab, caption_text = "Cap.", font = 9))
}

# Row 5 marked to split, as chef will mark it: the class on its <tr>.
mark_row <- function(html, row) {
  parts <- strsplit(as.character(html), "<tr>", fixed = TRUE)[[1]]
  # parts[1] precedes the header row; parts[2] is the header; body rows follow.
  parts[row + 2] <- paste0("<tr class=\"chf-kable-split\">", parts[row + 2])
  out <- parts[1]
  for (p in parts[-1]) out <- if (startsWith(p, "<tr class=")) paste0(out, p) else paste0(out, "<tr>", p)
  out
}

css <- c(
  "@page { size: 8.5in 11in; margin: 30mm; }",
  "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
  "caption { break-inside: avoid; break-after: avoid; }",
  readLines(system.file("chf_kable", "chf_kable.css", package = "chef")),
  ".chf-kable tr.chf-kable-split { break-inside: auto; break-before: page; }"
)

js <- "
(() => {
  const t = document.querySelector('table.chf-kable');
  const tr = t.querySelectorAll(':scope > tbody > tr')[ROW - 1];
  const box = document.createElement('div');
  box.style.cssText = 'width: WIDTHpx;';
  const c = t.cloneNode(false);
  c.appendChild(t.querySelector(':scope > thead').cloneNode(true));
  const body = document.createElement('tbody');
  body.appendChild(tr.cloneNode(true));
  c.appendChild(body); box.appendChild(c); document.body.appendChild(box);
  return JSON.stringify({row: c.querySelector(':scope > tbody > tr').getBoundingClientRect().height,
                         head: c.querySelector(':scope > thead > tr').getBoundingClientRect().height});
})()
"

render_one <- function(work, stem, html_tab) {
  writeLines(css, file.path(work, "page.css"))
  writeLines(c("---", "title: probe", "---", "", html_tab, "", "After the table."),
             file.path(work, paste0(stem, ".Rmd")))
  rmarkdown::render(
    file.path(work, paste0(stem, ".Rmd")),
    output_format = pagedown::html_paged(css = c("default-fonts", "default-page", "default",
                                                 file.path(work, "page.css"))),
    quiet = TRUE, envir = new.env()
  )
}

print_one <- function(html, id) {
  pdf <- sub("\\.html$", ".pdf", html)
  t0 <- Sys.time()
  res <- tryCatch({
    suppressWarnings(pagedown::chrome_print(html, output = pdf, timeout = 90))
    words <- unlist(lapply(pdftools::pdf_data(pdf), `[[`, "text"))
    list(status = "ok", pages = pdftools::pdf_info(pdf)$pages, id_printed = id %in% words,
         end_printed = "tallrowend" %in% words)
  }, error = function(e) list(status = "timeout", pages = NA_integer_, id_printed = NA,
                              end_printed = NA))
  c(res, print_s = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1))
}

work <- tempfile("chef-threshold-")
dir.create(work)
b <- chromote::ChromoteSession$new()
invisible(b$Emulation$setScriptExecutionDisabled(value = TRUE))
out <- list()
runs <- rbind(data.frame(n = lens, at = 5L), data.frame(n = tail(lens, 2), at = 1L))
for (j in seq_len(nrow(runs))) {
  n <- runs$n[j]
  at <- runs$at[j]
  tab <- pscis[1:20, ]
  tab[["assessment comment"]][at] <- paste(substr(long3, 1, n - 11), "tallrowend")
  id <- as.character(tab[["stream crossing id"]][at])
  base_html <- as.character(paged_kable(tab))
  html <- render_one(work, sprintf("t%d_r%d_rule", n, at), base_html)
  p <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", html), wait_ = FALSE)
  b$wait_for(p)
  h <- jsonlite::fromJSON(b$Runtime$evaluate(
    gsub("ROW", at, gsub("WIDTH", sprintf("%.4f", text_width), js, fixed = TRUE), fixed = TRUE)
  )$result$value)
  for (split in c(FALSE, TRUE)) {
    if (split) html <- render_one(work, sprintf("t%d_r%d_split", n, at), mark_row(base_html, at))
    r <- print_one(html, id)
    out[[length(out) + 1]] <- data.frame(
      comment_chars = n, tall_row = at, row_px = round(h$row, 2), head_px = round(h$head, 2),
      row_plus_head_px = round(h$row + h$head, 2), text_height_px = round(text_height, 2),
      split_class = split, status = r$status, print_s = r$print_s, pages = r$pages,
      id_printed = r$id_printed, end_printed = r$end_printed,
      run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    )
    print(out[[length(out)]][, c("comment_chars", "tall_row", "row_px", "row_plus_head_px", "split_class",
                                 "status", "print_s", "id_printed", "end_printed")],
          row.names = FALSE)
  }
}
invisible(b$close())
out <- do.call(rbind, out)
utils::write.csv(out, f_out, row.names = FALSE, na = "NA")
cat("wrote", f_out, "\n")
