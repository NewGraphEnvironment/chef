# What does paged.js see of an lt table, and what of lt's styling reaches the print? (chef#75)
# run_engines.R saves each paged run's HTML as out/web/<stem>_paged.html. This loads those
# pages in headless Chrome with a hook placed ahead of pagedown's config.js: pagedown chains an
# earlier window.PagedConfig.before and .after (its config.js), so the hook reads the page
# just before paged.js lays it out and again once it has. It records:
#   rows_before         `.lt-table tbody tr` in the DOM when paged.js starts: whether lt's runtime
#                       has built the table by then (the dynamic form builds it in the browser)
#   font_before/_after  the computed font-size of the first body cell, before and after
#   pad_before/_after   its computed padding-top (lt.css sets 5px through nested CSS)
#   thead_before/_after the computed position of the first thead (lt.css: sticky)
#   rows_after          body rows in the laid-out pages' DOM, clipped ones included (not what
#                       prints: a clipping wrapper still holds every row)
#   caption             the first caption's text on the laid-out pages, cut to 60 characters
#   caption_page, first_row_page  the page holding the caption and the page holding the first
#                       body row: a caption left behind on its own page shows as a difference
#   done                paged.js finished within 120 s
#
# Usage: Rscript research/table-engine/probe_lt_paged.R [stem ...]
#   with no stems, every out/web/lt*_paged.html
# Writes research/table-engine/results_lt_paged.csv, one row per stem, replacing earlier rows of
# the same stems.

dir_web <- file.path("research", "table-engine", "out", "web")
args <- commandArgs(trailingOnly = TRUE)
pages <- if (length(args)) file.path(dir_web, paste0(args, "_paged.html")) else
  list.files(dir_web, pattern = "^lt.*_paged\\.html$", full.names = TRUE)
stopifnot(length(pages) > 0, all(file.exists(pages)))

measure <- paste0(
  "function(scope) { var root = scope ? document.querySelector(scope) : document;",
  "  var td = root && root.querySelector('.lt-table tbody td');",
  "  var th = root && root.querySelector('.lt-table thead');",
  "  var cs = td ? getComputedStyle(td) : null;",
  "  return { rows: root ? root.querySelectorAll('.lt-table tbody tr').length : 0,",
  "    font: cs ? cs.fontSize : '', pad: cs ? cs.paddingTop : '',",
  "    thead: th ? getComputedStyle(th).position : '' }; }"
)
hook <- paste0(
  "<script>(function() { var m = ", measure, ";",
  "  window.PagedConfig = { before: function() { window.__ltBefore = m(null); },",
  "    after: function() { window.__ltAfter = m('.pagedjs_pages'); window.__ltDone = true; } };",
  "})();</script>"
)

probe <- function(page) {
  stem <- sub("_paged\\.html$", "", basename(page))
  html <- readLines(page, warn = FALSE, encoding = "UTF-8")
  i <- grep("<head[^>]*>", html)[1]
  stopifnot(!is.na(i))
  html <- append(html, hook, after = i)
  tmp <- tempfile(fileext = ".html")
  writeLines(html, tmp, useBytes = TRUE)

  b <- chromote::ChromoteSession$new()
  on.exit(b$close(), add = TRUE)
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", normalizePath(tmp)), wait_ = FALSE)
  b$wait_for(loaded)
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  t0 <- Sys.time()
  while (!isTRUE(js("window.__ltDone === true")) && difftime(Sys.time(), t0, units = "secs") < 120) {
    Sys.sleep(1)
  }
  done <- isTRUE(js("window.__ltDone === true"))
  before <- js("window.__ltBefore || {}")
  after <- js("window.__ltAfter || {}")
  where <- js(paste0(
    "(function() { var pg = Array.from(document.querySelectorAll('.pagedjs_page'));",
    "  var at = function(sel) { var e = document.querySelector('.pagedjs_pages ' + sel);",
    "    return e ? pg.indexOf(e.closest('.pagedjs_page')) + 1 : null; };",
    "  var c = document.querySelector('.pagedjs_pages caption');",
    "  return { caption: c ? c.textContent.trim().slice(0, 60) : '',",
    "    caption_page: at('caption'), first_row_page: at('.lt-table tbody tr') }; })()"
  ))
  val <- function(x, k) if (is.null(x[[k]])) NA else x[[k]]
  data.frame(
    stem = stem,
    done = done,
    rows_before = val(before, "rows"),
    rows_after = val(after, "rows"),
    font_before = val(before, "font"), font_after = val(after, "font"),
    pad_before = val(before, "pad"), pad_after = val(after, "pad"),
    thead_before = val(before, "thead"), thead_after = val(after, "thead"),
    caption = val(where, "caption"),
    caption_page = val(where, "caption_page"),
    first_row_page = val(where, "first_row_page"),
    lt = as.character(utils::packageVersion("lt")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

res <- do.call(rbind, lapply(pages, probe))
print(res[, 1:13], row.names = FALSE)

out <- file.path("research", "table-engine", "results_lt_paged.csv")
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else res[0, ]
prev <- prev[!prev$stem %in% res$stem, , drop = FALSE]
utils::write.csv(rbind(prev, res), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(res), "rows to", out, "\n")
