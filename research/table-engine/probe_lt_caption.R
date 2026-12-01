# Is an lt table's caption numbered in the web book, and does the cross-reference reach it?
# (chef#75) bookdown numbers a `tab:` label only where a line of the HTML starts `<caption`; the
# dynamic lt form writes its caption in the browser, so checks.csv, which reads the HTML with its
# scripts removed, cannot see it. This loads each lt web page run_engines.R saved
# (out/web/<stem>.html) in headless Chrome and reads the page as drawn:
#   captions        every caption's text, cut to 70 characters
#   numbered        a caption reads "Table <n>: ..."
#   raw_label       a caption still shows "(#tab:"
#   xref_text       the text of the first cross-reference link
#   target_exists   an element carries the id the cross-reference links to
#
# Usage: Rscript research/table-engine/probe_lt_caption.R [stem ...]
#   with no stems, the four lt engines at the default settings
# Writes research/table-engine/results_lt_caption.csv, replacing earlier rows of the same stems.

dir_web <- file.path("research", "table-engine", "out", "web")
args <- commandArgs(trailingOnly = TRUE)
stems <- if (length(args)) args else c("lt", "lt_visible", "lt_static", "lt_chunkcap")
pages <- file.path(dir_web, paste0(stems, ".html"))
stopifnot(all(file.exists(pages)))

probe <- function(stem, page) {
  b <- chromote::ChromoteSession$new()
  on.exit(b$close(), add = TRUE)
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", normalizePath(page)), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(1)
  r <- b$Runtime$evaluate(paste0(
    "(function() { var caps = Array.from(document.querySelectorAll('caption')).map(function(c) {",
    "    return c.textContent.replace(/\\s+/g, ' ').trim(); });",
    "  var a = document.querySelector('a[href^=\"#tab:\"]');",
    "  var id = a ? decodeURIComponent(a.getAttribute('href').slice(1)) : '';",
    "  return { captions: caps.map(function(c) { return c.slice(0, 70); }).join(' || '),",
    "    numbered: caps.some(function(c) { return /^Table [0-9.]+:/.test(c); }),",
    "    raw_label: caps.some(function(c) { return c.indexOf('(#tab:') >= 0; }),",
    "    xref_text: a ? a.textContent : '', target_exists: !!(id && document.getElementById(id)) }; })()"
  ), returnByValue = TRUE)$result$value
  data.frame(
    stem = stem, captions = r$captions, numbered = r$numbered, raw_label = r$raw_label,
    xref_text = r$xref_text, target_exists = r$target_exists,
    lt = as.character(utils::packageVersion("lt")),
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

res <- do.call(rbind, Map(probe, stems, pages))
print(res[, 1:6], row.names = FALSE)

out <- file.path("research", "table-engine", "results_lt_caption.csv")
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else res[0, ]
prev <- prev[!prev$stem %in% res$stem, , drop = FALSE]
utils::write.csv(rbind(prev, res), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(res), "rows to", out, "\n")
