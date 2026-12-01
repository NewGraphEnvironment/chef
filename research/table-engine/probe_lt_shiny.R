# Does an interactive lt table work in Shiny, as chf_dt() does through DT::renderDT()? (chef#75)
# For each OutDec ("." and ","), this starts a minimal app (lt_output() and render_lt(), the
# table titled through lt_header()) in a background R process on a fixed port, waits until the
# port answers, loads the app in headless Chrome, and records whether the table drew, how many
# rows the first page shows, how many after a filter set by script (the first slider's low thumb
# sent to its maximum, which leaves the one row holding the largest id), the first row's text and
# the title as drawn, and anything thrown. Then (chef#79) it clicks the table's CSV download and
# reads the file Chrome saves, once before the filter (csv_rows_all: every row, 12, not the page
# of 5, which DT::renderDT(server = TRUE) would have given) and once after (csv_rows, csv_ids:
# exactly the filtered rows), as chf_dt()'s CSV button under DT::renderDT(server = FALSE) gave. The process is killed after each run.
#
# Usage: Rscript research/table-engine/probe_lt_shiny.R
# Writes research/table-engine/results_lt_shiny.csv, replacing the rows of an earlier run with
# the same lt version.

port <- 8765L
cap <- "PSCIS stream crossing assessments since 2019."

app_fun <- function(port, outdec, cap) {
  options(OutDec = outdec)
  n <- 12
  tab <- data.frame(
    id = 197380L + seq_len(n) - 1L,
    fractional = rep(c(1.25, 10.5, 3.75), length.out = n),
    day = rep(as.Date(c("2020-01-01", "2021-06-30", "2022-03-15")), length.out = n)
  )
  ui <- shiny::fluidPage(lt::lt_output("tbl"))
  server <- function(input, output, session) {
    output$tbl <- lt::render_lt(
      lt::lt(tab, auto_format = FALSE) |>
        lt::lt_header(title = cap) |>
        lt::lt_interactive(filter = "auto", pager = c(5, 10, Inf),
                           download = list(file = "view", formats = "csv"))
    )
  }
  shiny::runApp(shiny::shinyApp(ui, server), port = port, launch.browser = FALSE)
}

probe <- function(outdec) {
  p <- callr::r_bg(app_fun, args = list(port = port, outdec = outdec, cap = cap), supervise = TRUE)
  on.exit(p$kill(), add = TRUE)
  url <- sprintf("http://127.0.0.1:%d/", port)
  up <- FALSE
  t0 <- Sys.time()
  while (!up && difftime(Sys.time(), t0, units = "secs") < 30) {
    up <- tryCatch(curl::curl_fetch_memory(url)$status_code == 200, error = function(e) FALSE)
    if (!up) Sys.sleep(0.5)
  }
  stopifnot(up)

  b <- chromote::ChromoteSession$new()
  on.exit(b$close(), add = TRUE)
  thrown <- character()
  b$Runtime$exceptionThrown(callback_ = function(m) {
    thrown <<- c(thrown, as.character(jsonlite::toJSON(m$exceptionDetails$exception$description, auto_unbox = TRUE)))
  })
  b$Runtime$enable()
  dl <- tempfile(paste0("chef-lt-shiny-dl-", if (outdec == ",") "comma" else "point"))
  dir.create(dl)
  b$Browser$setDownloadBehavior(behavior = "allow", downloadPath = normalizePath(dl))
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(url, wait_ = FALSE)
  b$wait_for(loaded)
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  rows <- "document.querySelectorAll('.lt-table tbody tr').length"
  t0 <- Sys.time()
  while (js(rows) == 0 && difftime(Sys.time(), t0, units = "secs") < 15) Sys.sleep(0.5)
  shown <- js(rows)
  first_row <- js(paste0(
    "(function() { var r = document.querySelector('.lt-table tbody tr'); return r ?",
    "  Array.from(r.children).map(function(c) { return c.textContent; }).join(' | ') : ''; })()"
  ))
  grab <- function() {
    unlink(file.path(dl, "view.csv"))
    js("(function() { var b = document.querySelector('.lti-download'); if (b) b.click(); })()")
    csv <- file.path(dl, "view.csv")
    t0 <- Sys.time()
    while (!file.exists(csv) && difftime(Sys.time(), t0, units = "secs") < 10) Sys.sleep(0.25)
    Sys.sleep(0.3)
    if (file.exists(csv)) utils::read.csv(csv, check.names = FALSE, colClasses = "character") else NULL
  }
  all_rows <- grab()
  title <- js("(function() { var c = document.querySelector('.lt-table caption'); return c ? c.textContent.trim() : ''; })()")
  js(paste0(
    "(function() { var t = document.querySelector('.lti-thumb'); if (!t) return;",
    "  t.focus(); t.dispatchEvent(new KeyboardEvent('keydown', {key: 'End', bubbles: true})); })()"
  ))
  Sys.sleep(1)
  got <- grab()
  data.frame(
    outdec = outdec,
    drawn = shown > 0,
    rows_shown = shown,
    rows_after_filter = js(rows),
    first_row_text = first_row,
    title = title,
    csv_rows_all = if (is.null(all_rows)) NA_integer_ else nrow(all_rows),
    csv_rows = if (is.null(got)) NA_integer_ else nrow(got),
    csv_ids = if (is.null(got)) "" else paste(got[[1]], collapse = " "),
    exceptions = paste(unique(thrown), collapse = " | "),
    lt = as.character(utils::packageVersion("lt")),
    shiny = as.character(utils::packageVersion("shiny")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

res <- rbind(probe("."), probe(","))
print(res[, 1:7], row.names = FALSE)

out <- file.path("research", "table-engine", "results_lt_shiny.csv")
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else res[0, ]
prev <- prev[!prev$lt %in% res$lt, , drop = FALSE]
# Rows from a run before a column was added get it empty.
for (k in setdiff(names(res), names(prev))) prev[[k]] <- rep(NA, nrow(prev))
prev <- prev[names(res)]
utils::write.csv(rbind(prev, res), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(res), "rows to", out, "\n")

# Frozen columns in Shiny (chef#79): chf_lt_output() in the UI and lt::render_lt(chf_lt()) in the
# server, chef loaded from this checkout. Chrome 700 px wide, so the 13-column test table scrolls
# sideways in its box; the box is scrolled 300 px and the frozen cells are read, as in
# probe_lt_frozen.R:
#   wrap_scrolls     the box scrolls sideways
#   free_shift_px    the move of the first free body cell (about -300 when it scrolled)
#   body_shift_px    the largest move of the k frozen body cells (0 means frozen)
#   frozen_gap_px    left edge of each frozen body cell minus the right edge of the one before
# Writes research/table-engine/results_lt_shiny_frozen.csv, replacing rows of the same lt version.
frozen_app <- function(port, chef) {
  pkgload::load_all(chef, quiet = TRUE)
  tab <- utils::read.csv(file.path(chef, "inst", "testdata", "pscis_assessments.csv"),
                         na.strings = "", check.names = FALSE)[1:40, ]
  ui <- shiny::fluidPage(chf_lt_output("tbl"))
  server <- function(input, output, session) {
    output$tbl <- lt::render_lt(chf_lt(tab, cols_freeze_left = 3))
  }
  shiny::runApp(shiny::shinyApp(ui, server), port = port, launch.browser = FALSE)
}

probe_frozen <- function() {
  p <- callr::r_bg(frozen_app, args = list(port = port, chef = normalizePath(".")), supervise = TRUE)
  on.exit(p$kill(), add = TRUE)
  url <- sprintf("http://127.0.0.1:%d/", port)
  up <- FALSE
  t0 <- Sys.time()
  while (!up && difftime(Sys.time(), t0, units = "secs") < 60) {
    up <- tryCatch(curl::curl_fetch_memory(url)$status_code == 200, error = function(e) FALSE)
    if (!up) Sys.sleep(0.5)
  }
  stopifnot(up)
  b <- chromote::ChromoteSession$new(width = 700, height = 900)
  on.exit(b$close(), add = TRUE)
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(url, wait_ = FALSE)
  b$wait_for(loaded)
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  t0 <- Sys.time()
  while (!isTRUE(js("!!document.querySelector('.lt-wrap[data-chf-freeze] tbody tr')")) &&
           difftime(Sys.time(), t0, units = "secs") < 20) Sys.sleep(0.5)
  Sys.sleep(1.5)
  edges <- paste0(
    "(function() { var k = 3, w = document.querySelector('.lt-wrap[data-chf-freeze]');",
    "  var r = Array.from(w.querySelector('.lt-table').tBodies[0].rows).find(function(x) { return x.cells.length > k; });",
    "  var x0 = w.getBoundingClientRect().left, o = {cells: [], gaps: [], scrolls: w.scrollWidth > w.clientWidth};",
    "  for (var j = 0; j <= k; j++) o.cells.push(r.cells[j].getBoundingClientRect().left - x0);",
    "  for (var j = 1; j < k; j++) o.gaps.push(r.cells[j].getBoundingClientRect().left - r.cells[j - 1].getBoundingClientRect().right);",
    "  return o; })()"
  )
  e0 <- js(edges)
  js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
  Sys.sleep(0.5)
  e1 <- js(edges)
  c0 <- unlist(e0$cells)
  c1 <- unlist(e1$cells)
  data.frame(
    wrap_scrolls = e0$scrolls,
    free_shift_px = round(c1[4] - c0[4], 1),
    body_shift_px = round(max(abs(c1[1:3] - c0[1:3])), 1),
    frozen_gap_px = paste(round(unlist(e1$gaps), 1), collapse = " "),
    chef_script = js("!!document.querySelector('script[src*=\"chf_lt.js\"]')"),
    lt = as.character(utils::packageVersion("lt")),
    shiny = as.character(utils::packageVersion("shiny")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

fz <- probe_frozen()
print(fz, row.names = FALSE)
out <- file.path("research", "table-engine", "results_lt_shiny_frozen.csv")
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else fz[0, ]
prev <- prev[!prev$lt %in% fz$lt, , drop = FALSE]
utils::write.csv(rbind(prev, fz), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(fz), "rows to", out, "\n")
