# Can the Get started article be built with `pkgdown: as_is: true`, which would number its
# captions on the site, now that chf_lt() is not an htmlwidget? (chef#82)
#
# The branch is installed into a scratch library, the tree is copied twice, and the article is
# built from each copy: "control" with no `as_is` line in its YAML, "as_is" with it. A third page,
# "no_scripts", is the as_is page with its inline scripts and chef's script tags removed: it shows
# that the probe can report a table that does not draw. Each page is loaded in headless Chrome
# twice, in a window 1200 px wide and one 700 px wide, where the table's box has to scroll, and
# read:
#   chef_tags          the <link> and <script> tags that load a file from the article's chef_files/
#                      (chef's and kableExtra's CSS and JS)
#   table_captions     the text of each <caption>, the first 40 characters
#   captions_numbered  how many of them start "Table <n>:" (the article has two captioned tables)
#   lt_rows, lt_total  body rows of the lt table's first page, and the total its pager reads
#   pager_menu         the rows-per-page menu
#   filter_total       rows kept after typing `query` into the "gazetted name" filter
#   filter_expected    rows of the data whose name contains `query`, ignoring case, in R
#   sticky_head        sticky header cells in the lt table: chef's frozen columns only, since lt
#                      sticks its header as a whole, on the thead
#   sticky_body        sticky body cells in the lt table (only chef's frozen columns make any)
#   frozen_cols        columns of the first body row that are sticky and did not move when the
#                      table's box was scrolled fully right (0-based, space separated)
#   scroller           the element that scrolls sideways: the table itself where the page's CSS
#                      makes it a scroll box (pkgdown does), else lt's wrapper
#   scrolled_px        how far it scrolled; last_moved_px, how far the last cell moved
#   navbar, toc_links  the site's navbar, and the links in "On this page"
#   errors             exceptions and console errors
#
# Usage: Rscript research/table-engine/probe_pkgdown_as_is.R [build-dir]
# Writes research/table-engine/results_pkgdown_as_is.csv, one row per page and width. Give
# build-dir to keep the built pages and a screenshot of each.

stopifnot(file.exists("DESCRIPTION"), file.exists("vignettes/chef.Rmd"))
args <- commandArgs(trailingOnly = TRUE)
d <- if (length(args)) args[1] else tempfile("chef-as-is-")
dir.create(d, showWarnings = FALSE, recursive = TRUE)
d <- normalizePath(d)
query <- "creek"
sites <- utils::read.csv("inst/testdata/fiss_sample_sites.csv", na.strings = "")
expected <- sum(grepl(query, sites$GAZETTED_NAME, ignore.case = TRUE))
stopifnot(expected > 0, expected < nrow(sites))

run <- function(command, args, log, ...) {
  status <- system2(command, args, stdout = log, stderr = log, ...)
  # The log's end, not its path: without a build-dir the file goes when R exits.
  if (status != 0) {
    stop(command, " failed:\n", paste(utils::tail(readLines(log), 30), collapse = "\n"), call. = FALSE)
  }
}

lib <- file.path(d, "rlib")
dir.create(lib, showWarnings = FALSE)
run(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", shQuote(paste0("--library=", lib)), "."),
    file.path(d, "install.log"))

# The tracked files as they are in the working tree, so docs/ and other leftovers stay behind.
tracked <- system2("git", c("ls-files"), stdout = TRUE)
stopifnot(is.null(attr(tracked, "status")), length(tracked) > 0)
tracked <- tracked[file.exists(tracked)]

build <- function(variant) {
  pkg <- file.path(d, variant)
  unlink(pkg, recursive = TRUE)
  for (f in tracked) {
    dir.create(file.path(pkg, dirname(f)), showWarnings = FALSE, recursive = TRUE)
    stopifnot(file.copy(f, file.path(pkg, f)))
  }
  rmd <- file.path(pkg, "vignettes", "chef.Rmd")
  x <- readLines(rmd)
  at <- which(x == "pkgdown:")
  if (length(at)) {
    stopifnot(x[at + 1] == "  as_is: true")
    x <- x[-c(at, at + 1)]
  }
  if (variant == "as_is") x <- append(x, c("pkgdown:", "  as_is: true"), after = which(x == "vignette: >") - 1)
  writeLines(x, rmd)
  run(file.path(R.home("bin"), "Rscript"),
      c("-e", shQuote("setwd(commandArgs(TRUE)); pkgdown::build_article('chef', new_process = FALSE)"),
        shQuote(pkg)),
      file.path(d, paste0("build_", variant, ".log")), env = paste0("R_LIBS=", shQuote(lib)))
  file.path(pkg, "docs", "articles", "chef.html")
}

pages <- c(control = build("control"), as_is = build("as_is"))
html <- paste(readLines(pages[["as_is"]], warn = FALSE), collapse = "\n")
# Every inline script (lt writes its spec and runtime into the body) and any chef script tag.
bare <- gsub("(?s)<script>.*?</script>", "", html, perl = TRUE)
bare <- gsub("<script src=\"chef_files/[^\"]*\"></script>", "", bare)
pages[["no_scripts"]] <- file.path(dirname(pages[["as_is"]]), "chef_no_scripts.html")
writeLines(bare, pages[["no_scripts"]])

probe <- function(variant, width) {
  page <- pages[[variant]]
  b <- chromote::ChromoteSession$new(width = width, height = 900)
  on.exit(b$close(), add = TRUE)
  errors <- character()
  b$Runtime$exceptionThrown(callback_ = function(m) {
    errors <<- c(errors, paste(m$exceptionDetails$text, m$exceptionDetails$exception$description))
  })
  b$Runtime$consoleAPICalled(callback_ = function(m) {
    if (identical(m$type, "error")) {
      errors <<- c(errors, as.character(jsonlite::toJSON(m$args, auto_unbox = TRUE)))
    }
  })
  b$Runtime$enable()
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", page), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(6)
  js <- function(expr) jsonlite::fromJSON(b$Runtime$evaluate(
    paste0("JSON.stringify(", expr, ")"), returnByValue = TRUE
  )$result$value)
  captions <- as.character(js(paste0(
    "Array.from(document.querySelectorAll('caption')).map(function(c) {",
    "  return c.textContent.replace(/\\s+/g, ' ').trim(); })"
  )))
  b$screenshot(file.path(d, paste0(variant, "_", width, ".png")), selector = "body")
  total <- function() {
    x <- js(paste0(
      "(function() { var p = document.querySelector('.lti-pos'); if (!p) return -1;",
      "  var m = p.textContent.match(/\\/ ([0-9]+)/); return m ? +m[1] : -1; })()"
    ))
    if (x < 0) NA_integer_ else x
  }
  lt_rows <- js("document.querySelectorAll('.lt-table tbody tr').length")
  lt_total <- total()
  pager <- js(paste0(
    "Array.from(document.querySelectorAll('.lti-pager select option')).map(function(o) {",
    "  return o.textContent; }).join(' ')"
  ))
  freeze <- js(paste0(
    "(function() { var w = document.querySelector('.lt-wrap');",
    "  var tr = w && w.querySelector('.lt-table tbody tr');",
    "  if (!tr) return {head: 0, body: 0, cols: '', scroller: '', scrolled: 0, last: 0};",
    "  var t = w.querySelector('.lt-table'), sc = t.scrollWidth > t.clientWidth + 1 ? t : w;",
    "  var sticky = function(c) { return getComputedStyle(c).position === 'sticky'; };",
    "  var head = Array.from(w.querySelectorAll('.lt-table thead th')).filter(sticky).length;",
    "  var body = Array.from(w.querySelectorAll('.lt-table tbody td, .lt-table tbody th')).filter(sticky).length;",
    "  var cells = Array.from(tr.children), left = function(c) { return c.getBoundingClientRect().left; };",
    "  var x0 = cells.map(left); sc.scrollLeft = sc.scrollWidth; var x1 = cells.map(left), s = sc.scrollLeft;",
    "  var cols = cells.map(function(c, i) { return sticky(c) && Math.abs(x1[i] - x0[i]) < 1 ? i : null; })",
    "    .filter(function(i) { return i !== null; });",
    "  sc.scrollLeft = 0;",
    "  return {head: head, body: body, cols: cols.join(' '), scrolled: Math.round(s),",
    "          scroller: sc === t ? 'table' : 'wrapper',",
    "          last: Math.round(x1[cells.length - 1] - x0[cells.length - 1])}; })()"
  ))
  # The popover is built when its funnel is first clicked; `change` applies the filter at once.
  th <- "document.querySelectorAll('.lt-table thead tr:last-child th')[1]"
  typed <- js(sprintf(paste0(
    "(function() { var th = %s; var f = th && th.querySelector('.lti-funnel'); if (!f) return false;",
    "  f.click(); var i = th.querySelector('.lti-pop-panel input[type=search]'); if (!i) return false;",
    "  i.value = '%s'; i.dispatchEvent(new Event('change')); return true; })()"
  ), th, query))
  Sys.sleep(1)
  data.frame(
    page = variant,
    width = width,
    chef_tags = js("document.querySelectorAll('link[href^=\"chef_files/\"], script[src^=\"chef_files/\"]').length"),
    table_captions = paste(substr(captions, 1, 40), collapse = " | "),
    captions_numbered = sum(grepl("^Table [0-9]+:", captions)),
    lt_rows = lt_rows,
    lt_total = lt_total,
    pager_menu = pager,
    filter_total = if (typed) total() else NA_integer_,
    filter_expected = expected,
    sticky_head = freeze$head,
    sticky_body = freeze$body,
    frozen_cols = freeze$cols,
    scroller = freeze$scroller,
    scrolled_px = freeze$scrolled,
    last_moved_px = freeze$last,
    navbar = js("!!document.querySelector('nav.navbar')"),
    toc_links = js("document.querySelectorAll('#toc a').length"),
    errors = paste(unique(errors), collapse = " | "),
    pkgdown = as.character(utils::packageVersion("pkgdown")),
    rmarkdown = as.character(utils::packageVersion("rmarkdown")),
    bookdown = as.character(utils::packageVersion("bookdown")),
    lt = as.character(utils::packageVersion("lt")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

grid <- expand.grid(variant = names(pages), width = c(1200, 700), stringsAsFactors = FALSE)
res <- do.call(rbind, Map(probe, grid$variant, grid$width))
rownames(res) <- NULL
print(t(res))
# The probe's own controls: the page as built today must draw, filter and freeze, its box must
# scroll at the narrow width, and the page with no scripts must draw, filter and freeze nothing.
# Without both, nothing it says about as_is counts.
ctl <- res[res$page == "control", ]
bare_rows <- res[res$page == "no_scripts", ]
stopifnot(
  ctl$lt_rows > 0, ctl$filter_total %in% expected, ctl$sticky_body > 0, nzchar(ctl$frozen_cols),
  ctl$captions_numbered == 0, ctl$scrolled_px[ctl$width == 700] > 0,
  ctl$last_moved_px[ctl$width == 700] < 0,
  bare_rows$lt_rows == 0, is.na(bare_rows$filter_total), bare_rows$sticky_body == 0
)
out <- file.path("research", "table-engine", "results_pkgdown_as_is.csv")
utils::write.csv(res, out, row.names = FALSE)
cat("wrote", nrow(res), "rows to", out, "\n")
if (length(args)) cat("built pages and screenshots under", d, "\n")
