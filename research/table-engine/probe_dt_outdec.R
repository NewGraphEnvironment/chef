# Does chf_dt()'s filter row break in a browser when the session's decimal mark is a comma?
# (chef#19) DT writes a numeric column's slider bounds as HTML attributes through
# as.character(), which follows OutDec, so under OutDec = "," a fractional bound reads "1,25".
# This saves chf_dt() of a table with a fractional, a whole-number and a Date column under
# each OutDec (and a comma with a negative scipen, which writes e-notation), loads each page in headless Chrome, and records what the page threw, what it
# logged as an error, how many sliders noUiSlider built, and the range each slider holds.
#
# Usage: Rscript research/table-engine/probe_dt_outdec.R [installed|source]
#   installed (default) runs the installed chef; source runs pkgload::load_all() on this tree.
# Writes research/table-engine/results_dt_outdec.csv: one row per setting and run, a run
# replacing an earlier one of the same source and commit.

args <- commandArgs(trailingOnly = TRUE)
from <- if (length(args) && args[[1]] == "source") "source" else "installed"
if (from == "source") pkgload::load_all(quiet = TRUE) else library(chef)
# A source run names the commit it ran on, so a run before a fix and one after sit side by side.
if (from == "source") {
  from <- paste0("source@", system2("git", c("rev-parse", "--short", "HEAD"), stdout = TRUE))
}

tab <- data.frame(
  fractional = c(1.25, 10.5, 3.75),
  whole = c(1, 10, 3),
  day = as.Date(c("2020-01-01", "2021-06-30", "2022-03-15"))
)

d <- tempfile("chef-dt-outdec-")
dir.create(d)

probe <- function(outdec, scipen = 0) {
  page <- file.path(d, paste0("outdec_", if (outdec == ",") "comma" else "point", "_scipen", scipen, ".html"))
  old <- options(OutDec = outdec, scipen = scipen)
  w <- chf_dt(tab, cols_freeze_left = 0)
  options(old)
  bounds <- regmatches(w$x$filterHTML, gregexpr('data-(min|max)="[^"]*"', w$x$filterHTML))[[1]]
  htmlwidgets::saveWidget(w, page, selfcontained = FALSE, libdir = "lib")

  b <- chromote::ChromoteSession$new()
  on.exit(b$close(), add = TRUE)
  thrown <- character()
  logged <- character()
  # Each message is kept whole as JSON, then trimmed to its text: the shape of a CDP message
  # varies with what was thrown, so no field is assumed.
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
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", normalizePath(page)), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(2) # DT builds the table and its filter row after the load event
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  # DT drives the jQuery build of noUiSlider, which returns a slider's options when asked.
  ranges <- js(paste0(
    "Array.from(document.querySelectorAll('.noUi-target')).map(function(e) {",
    "  try { var r = $(e).noUiSlider('options').range; return r.min + '..' + r.max; }",
    "  catch (err) { return 'unreadable: ' + err.message; } }).join(' | ')"
  ))
  data.frame(
    from = from,
    outdec = outdec,
    scipen = scipen,
    bounds_written = paste(bounds, collapse = " "),
    sliders_built = js("document.querySelectorAll('.noUi-target').length"),
    slider_ranges = ranges,
    rows_shown = js("document.querySelectorAll('table.dataTable tbody tr').length"),
    exceptions = paste(unique(thrown), collapse = " | "),
    console_errors = paste(unique(logged), collapse = " | "),
    dt = as.character(utils::packageVersion("DT")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

res <- rbind(probe("."), probe(","), probe(",", scipen = -5))
print(t(res))

out <- file.path("research", "table-engine", "results_dt_outdec.csv")
# With no earlier file, the earlier rows are none: a zero-row frame, not NULL, which fill()
# would turn into a row of NA.
# Every column read back as text: read.csv() would turn a column of "" (nothing thrown) into
# NA, which here means "not recorded", and write that back.
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else res[0, ]
prev <- prev[!prev$from %in% from, , drop = FALSE]
# Rows from a run with fewer columns get NA in the newer ones: the setting was not recorded.
cols <- union(names(prev), names(res))
fill <- function(x) {
  # rep(), not a bare NA, which a zero-row frame refuses as a one-row column.
  x[setdiff(cols, names(x))] <- rep(NA, nrow(x))
  x[cols]
}
utils::write.csv(rbind(fill(prev), fill(res)), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(res), "rows to", out, "\n")
