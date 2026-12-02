# What #75 left unmeasured before chf_dt() moves to lt (chef#79): a filter on a text column,
# chf_dt()'s column alignment, and how lt starts on a page length other than the first it offers.
# Also whether chf_caption()'s default tip (written for DT: "click on one of the sort arrows
# within column headers before scrolling to the right") still describes an lt table.
#
# The table is the first 40 rows of the bundled PSCIS test table, interactive as chef would build
# it: lt(auto_format = FALSE), lt_interactive(filter = "auto", pager, download as CSV), every
# column centred with lt_align(), in a box 700 px wide so it scrolls sideways. Each page is saved
# under OutDec "." and ",", loaded in headless Chrome, and read:
#   text_filter_kind      the widget lt's "auto" filter gives stream_name (62 distinct values in
#                         the full table): "text" is a funnel with an expression box
#   text_filter_rows      rows kept after typing "Stratton" in that box (the funnel's popover)
#   text_filter_expected  rows whose stream_name contains "Stratton", ignoring case, in R
#   text_csv_rows, text_csv_names, text_csv_header  the CSV download after that filter: its rows,
#                         the stream names it holds, and the header it gives that column
#   check_filter_kind     the widget for barrier_result_description (4 distinct values)
#   check_filter_rows     rows kept after unticking "Barrier" in its checklist
#   check_filter_expected rows whose value is not "Barrier" (NA kept), in R
#   align_th, align_td    the distinct computed text-align of the column-label header cells and of
#                         the first body row's cells
#   pager_menu            the rows-per-page menu as drawn, with pager = c(10, 5, 25, 50, Inf)
#   rows_first_page       rows on the first page with that pager (the first size is the start)
#   last_col_visible      after scrolling the box fully right, with no click anywhere, whether the
#                         last column's header cell lies inside the box: TRUE means the tip's
#                         "click a sort arrow first" is not needed
#
# Usage: Rscript research/table-engine/probe_lt_gaps.R
# Writes research/table-engine/results_lt_gaps.csv, one row per OutDec, replacing the rows of an
# earlier run with the same lt version.

tab <- utils::read.csv("inst/testdata/pscis_assessments.csv", na.strings = "", check.names = FALSE,
                       encoding = "UTF-8")[1:40, ]
names(tab) <- tolower(names(tab))
tab$assessment_date <- as.Date(tab$assessment_date)
text_query <- "Stratton"
text_expected <- sum(grepl(text_query, tab$stream_name, ignore.case = TRUE))
check_drop <- "Barrier"
check_expected <- sum(is.na(tab$barrier_result_description) |
                        tab$barrier_result_description != check_drop)

d <- tempfile("chef-lt-gaps-")
dir.create(d)

probe <- function(outdec) {
  tag <- if (outdec == ",") "comma" else "point"
  page <- file.path(d, paste0("gaps_", tag, ".html"))
  old <- options(OutDec = outdec)
  x <- lt::lt(tab, auto_format = FALSE) |>
    lt::lt_align(names(tab), "center") |>
    lt::lt_interactive(filter = "auto", pager = c(10, 5, 25, 50, Inf),
                       download = list(file = "view", formats = "csv")) |>
    lt::lt_wrap(style = "max-width: 700px; overflow: auto")
  writeLines(format(x, fragment = FALSE), page)
  options(old)

  b <- chromote::ChromoteSession$new(width = 1000, height = 800)
  on.exit(b$close(), add = TRUE)
  thrown <- character()
  b$Runtime$exceptionThrown(callback_ = function(m) {
    thrown <<- c(thrown, as.character(jsonlite::toJSON(m$exceptionDetails$exception$description,
                                                       auto_unbox = TRUE)))
  })
  b$Runtime$enable()
  dl <- file.path(d, paste0("dl_", tag))
  dir.create(dl)
  b$Browser$setDownloadBehavior(behavior = "allow", downloadPath = normalizePath(dl))
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", normalizePath(page)), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(1)
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  # Rows kept, read from the pager's readout ("1–10 / 23 (40)"): the page shows only some.
  kept <- function() {
    as.integer(js(paste0(
      "(function() { var p = document.querySelector('.lti-pos').textContent;",
      "  var m = p.match(/\\/ ([0-9]+)/); return m ? m[1] : null; })()"
    )))
  }
  # By position: lt writes the labels in the browser (auto_label), so they are not the names.
  col_cell <- function(col) {
    sprintf("document.querySelectorAll('.lt-table thead tr:last-child th')[%d]",
            match(col, names(tab)) - 1L)
  }
  # The popover is built when its funnel is first clicked.
  open_funnel <- function(col) {
    js(sprintf("(function() { var th = %s; th.querySelector('.lti-funnel').click(); })()",
               col_cell(col)))
    Sys.sleep(0.3)
  }
  kind_of <- function(col) {
    js(sprintf(paste0(
      "(function() { var th = %s; var p = th.querySelector('.lti-pop-panel');",
      "  if (!p) return 'no panel';",
      "  return p.querySelector('.lti-slider') ? 'range' : p.querySelector('.lti-check') ?",
      "    'checklist' : 'text'; })()"
    ), col_cell(col)))
  }
  close_all <- function() {
    js("document.body.dispatchEvent(new MouseEvent('mousedown', {bubbles: true}))")
    js("document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}))")
    Sys.sleep(0.2)
  }

  rows_first <- js("document.querySelectorAll('.lt-table tbody tr').length")
  pager <- js(paste0(
    "Array.from(document.querySelectorAll('.lti-pager select option')).map(function(o) {",
    "  return o.textContent; }).join(' ')"
  ))
  align_th <- js(paste0(
    "Array.from(new Set(Array.from(document.querySelectorAll('.lt-table thead tr:last-child th'))",
    "  .map(function(c) { return getComputedStyle(c).textAlign; }))).join(' ')"
  ))
  align_td <- js(paste0(
    "Array.from(new Set(Array.from(document.querySelector('.lt-table tbody tr').children)",
    "  .map(function(c) { return getComputedStyle(c).textAlign; }))).join(' ')"
  ))
  last_visible <- js(paste0(
    "(function() { var w = document.querySelector('.lt-wrap'); w.scrollLeft = w.scrollWidth;",
    "  var hs = document.querySelectorAll('.lt-table thead tr:last-child th'), h = hs[hs.length - 1];",
    "  var a = w.getBoundingClientRect(), r = h.getBoundingClientRect();",
    "  return w.scrollWidth > w.clientWidth && r.left >= a.left - 1 && r.right <= a.right + 1; })()"
  ))
  js("document.querySelector('.lt-wrap').scrollLeft = 0")

  # Text column: type into the funnel's expression box; `change` applies at once (onType()).
  open_funnel("stream_name")
  text_kind <- kind_of("stream_name")
  js(sprintf(paste0(
    "(function() { var th = %s; var i = th.querySelector('.lti-pop-panel input[type=search]');",
    "  i.value = '%s'; i.dispatchEvent(new Event('change')); })()"
  ), col_cell("stream_name"), text_query))
  Sys.sleep(0.5)
  text_rows <- kept()
  close_all()
  js("document.querySelector('.lti-download').click()")
  csv <- file.path(dl, "view.csv")
  t0 <- Sys.time()
  while (!file.exists(csv) && difftime(Sys.time(), t0, units = "secs") < 10) Sys.sleep(0.25)
  got <- if (file.exists(csv)) utils::read.csv(csv, check.names = FALSE, colClasses = "character") else NULL
  # Clear the text filter before the checklist.
  open_funnel("stream_name")
  js(sprintf(paste0(
    "(function() { var th = %s; var i = th.querySelector('.lti-pop-panel input[type=search]');",
    "  i.value = ''; i.dispatchEvent(new Event('change')); })()"
  ), col_cell("stream_name")))
  Sys.sleep(0.5)
  close_all()

  # Few-valued text column: untick one value in its checklist.
  open_funnel("barrier_result_description")
  check_kind <- kind_of("barrier_result_description")
  js(sprintf(paste0(
    "(function() { var th = %s; var bs = th.querySelectorAll('.lti-pop-panel .lti-check input');",
    "  bs.forEach(function(b) { if (b.value === '%s') { b.checked = false;",
    "    b.dispatchEvent(new Event('change')); } }); })()"
  ), col_cell("barrier_result_description"), check_drop))
  Sys.sleep(0.5)
  check_rows <- kept()

  data.frame(
    outdec = outdec,
    text_filter_kind = text_kind,
    text_filter_rows = text_rows,
    text_filter_expected = text_expected,
    text_csv_rows = if (is.null(got)) NA_integer_ else nrow(got),
    # By position: the CSV header carries lt's labels, not the names.
    text_csv_names = if (is.null(got)) "" else paste(unique(got[[match("stream_name", names(tab))]]), collapse = " | "),
    text_csv_header = if (is.null(got)) "" else names(got)[match("stream_name", names(tab))],
    check_filter_kind = check_kind,
    check_filter_rows = check_rows,
    check_filter_expected = check_expected,
    align_th = align_th,
    align_td = align_td,
    pager_menu = pager,
    rows_first_page = rows_first,
    last_col_visible = last_visible,
    exceptions = paste(unique(thrown), collapse = " | "),
    lt = as.character(utils::packageVersion("lt")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

res <- rbind(probe("."), probe(","))
print(t(res))

out <- file.path("research", "table-engine", "results_lt_gaps.csv")
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else res[0, ]
prev <- prev[!prev$lt %in% res$lt, , drop = FALSE]
utils::write.csv(rbind(prev, res), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(res), "rows to", out, "\n")
