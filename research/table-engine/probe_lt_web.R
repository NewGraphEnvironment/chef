# Does an interactive lt table give the web book what chf_dt() gives it? (chef#75)
# lt (yihui/lt) is the candidate to replace DT, which is maintenance-only. This saves an lt
# table with a fractional, a whole-number and a Date column, its filters on `"auto"` and its
# download control on, under each OutDec (and a comma with a negative scipen), as
# probe_dt_outdec.R does for chf_dt(). It loads each page in headless Chrome and records what
# the page threw or logged as an error, how many range sliders lt built and the bounds each
# holds, whether a slider filters (the first slider's low thumb sent to its maximum, which
# should leave the one row holding the largest value), the first row's cell text (a comma
# OutDec could corrupt the JSON spec without an error), whether an lt_html() cell keeps its HTML,
# the page-length menu (with All), the CSV download after the filter (its rows and ids), and the
# type size the cells take from chef's web default (chf_font(), 11 px) written through lt_css().
#
# rows_shown and rows_after_filter count the first page (5 rows) before and after the filter.
#
# Usage: Rscript research/table-engine/probe_lt_web.R
# Writes research/table-engine/results_lt_web.csv, one row per setting, replacing the rows of
# an earlier run with the same lt version.

# Twelve rows, so the pager (pages of 5) shows its menu; the id slider comes first.
n <- 12
tab <- data.frame(
  id = 197380L + seq_len(n) - 1L,
  fractional = rep(c(1.25, 10.5, 3.75), length.out = n),
  whole = rep(c(1, 10, 3), length.out = n),
  day = rep(as.Date(c("2020-01-01", "2021-06-30", "2022-03-15")), length.out = n),
  html = paste0("<b>", letters[seq_len(n)], "</b>")
)
font <- "11px"   # chf_font()'s web default, as chf_dt() writes it

d <- tempfile("chef-lt-web-")
dir.create(d)

probe <- function(outdec, scipen = 0) {
  page <- file.path(d, paste0("outdec_", if (outdec == ",") "comma" else "point", "_scipen", scipen, ".html"))
  old <- options(OutDec = outdec, scipen = scipen)
  # auto_format = FALSE, as chef would set it: lt's default writes 197380 as "197 380".
  x <- lt::lt(tab, auto_format = FALSE) |>
    lt::lt_html(~ html) |>
    lt::lt_interactive(filter = "auto", pager = c(5, 10, Inf),
                       download = list(file = "view", formats = "csv")) |>
    lt::lt_css("td, th" = list(fontSize = font))
  writeLines(format(x, fragment = FALSE), page)
  options(old)

  b <- chromote::ChromoteSession$new()
  on.exit(b$close(), add = TRUE)
  thrown <- character()
  logged <- character()
  # As probe_dt_outdec.R: each message kept whole as JSON, then trimmed to its text.
  text_of <- function(x) {
    j <- jsonlite::toJSON(x, auto_unbox = TRUE)
    hit <- regmatches(j, regexpr('"(description|value|text)":"[^"]*"', j))
    if (length(hit)) sub('^"[a-z]+":"', "", sub('"$', "", hit)) else as.character(j)
  }
  b$Runtime$exceptionThrown(callback_ = function(m) {
    thrown <<- c(thrown, text_of(m$exceptionDetails))
  })
  b$Runtime$consoleAPICalled(callback_ = function(m) {
    if (identical(m$type, "error") || identical(m$type, "warning")) {
      logged <<- c(logged, text_of(m$args))
    }
  })
  b$Runtime$enable()
  dl <- file.path(d, paste0("dl_", basename(tools::file_path_sans_ext(page))))
  dir.create(dl)
  b$Browser$setDownloadBehavior(behavior = "allow", downloadPath = normalizePath(dl))
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", normalizePath(page)), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(1)
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  rows <- "document.querySelectorAll('.lt-table tbody tr').length"
  shown <- js(rows)
  first_row <- js("Array.from(document.querySelector('.lt-table tbody tr').children).map(function(c) { return c.textContent; }).join(' | ')")
  bold <- js("document.querySelectorAll('.lt-table tbody td b').length")
  pager <- js("Array.from(document.querySelectorAll('.lti-pager select option')).map(function(o) { return o.textContent; }).join(' ')")
  # lt's slider is two <button> thumbs (lt-interactive.js, makeSlider()); End jumps a thumb to
  # its maximum, and the filter fires after a debounce.
  js(paste0(
    "(function() { var t = document.querySelector('.lti-thumb'); if (!t) return;",
    "  t.focus(); t.dispatchEvent(new KeyboardEvent('keydown', {key: 'End', bubbles: true})); })()"
  ))
  Sys.sleep(1)
  # The download holds the rows the filter leaves (chf_dt() promises that of its CSV button).
  js("document.querySelector('.lti-download').click()")
  csv <- file.path(dl, "view.csv")
  t0 <- Sys.time()
  while (!file.exists(csv) && difftime(Sys.time(), t0, units = "secs") < 10) Sys.sleep(0.25)
  got <- if (file.exists(csv)) utils::read.csv(csv, check.names = FALSE, colClasses = "character") else NULL
  data.frame(
    outdec = outdec,
    scipen = scipen,
    sliders_built = js("document.querySelectorAll('.lti-slider').length"),
    slider_bounds = js(paste0(
      "Array.from(document.querySelectorAll('.lti-slider')).map(function(s) {",
      "  var t = s.querySelector('.lti-thumb');",
      "  return t.getAttribute('aria-valuemin') + '..' + t.getAttribute('aria-valuemax'); }).join(' | ')"
    )),
    rows_shown = shown,
    rows_after_filter = js(rows),
    first_row_text = first_row,
    html_cell_bold = bold,
    pager_menu = pager,
    download_controls = js("document.querySelectorAll('.lti-download').length"),
    csv_rows = if (is.null(got)) NA_integer_ else nrow(got),
    csv_ids = if (is.null(got) || is.null(got$id)) "" else paste(got$id, collapse = " "),
    cell_font_size = js("getComputedStyle(document.querySelector('.lt-table tbody td')).fontSize"),
    exceptions = paste(unique(thrown), collapse = " | "),
    console_errors = paste(unique(logged), collapse = " | "),
    lt = as.character(utils::packageVersion("lt")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

res <- rbind(probe("."), probe(","), probe(",", scipen = -5))
print(t(res))

out <- file.path("research", "table-engine", "results_lt_web.csv")
# Every column read back as text, so a column of "" (nothing thrown) stays "", not NA.
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else res[0, ]
prev <- prev[!prev$lt %in% res$lt, , drop = FALSE]
utils::write.csv(rbind(prev, res), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(res), "rows to", out, "\n")
