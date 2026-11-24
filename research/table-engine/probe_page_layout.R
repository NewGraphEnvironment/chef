# How does paged.js lay a table out across a page, in the two faults still open (chef#70)?
#
#   #66  a row a few lines short of a page, followed by a row whose long unbroken word sits in a
#        narrow column, hangs pagedown::chrome_print(): where does the layout stop, and does paged.js
#        hand the overflow to its `onOverflow` handlers before it does?
#   #38  a table right after a heading that opens a page prints its caption and first rows twice,
#        after a blank page: does it need chef (rows kept whole, chef's stylesheet), or does a plain
#        knitr::kable() table do it too?
#
# Each case is the tests' book (tests/testthat/helper-render.R: bookdown with pagedown::html_paged, a
# 10 pt body on a letter page with 30 mm margins, chef from the source tree), knit unbundled, with
# probe_page_layout.js appended to its copy of pagedown's hooks.js. The page is loaded in headless
# Chrome with page scripts on and the probe's log read back once paged.js has laid out every page,
# or after `cap` seconds without that. A layout that finished is then printed with chrome_print()
# and the PDF read: captions, ids missing and printed twice, pages that hold only the running head.
#
# Cases:
#   late_400, late_600            the 9-column table's first 20 rows at 9 px, row 5 the longest
#                                 comment twice and 400 or 600 more characters of it (7.9 or 3.9
#                                 lines under the height at which chef splits a row)
#   late_400_word, late_600_word  those, with row 6's stream name a word of 50 letters (#66)
#   late1_400_word                late_400_word with the tall row first and the word in row 2: the
#                                 same fault on a table that starts its page
#   plain120                      the 120-row table at chef's defaults (a control: no mark)
#   headings_open                 three headings open the page before the table (a control)
#   bs13                          the 120-row table under kableExtra's Bootstrap stylesheet (a control)
#   h2_<v>                        a level-2 heading right before the table at the start of a chapter,
#                                 row 1's comment cut to 1,025 characters (#38)
#   h1_<v>                        the chapter heading right before the table, row 1 about 690 px
#                                 tall: it fits a fresh page below the caption and header, and not
#                                 below the chapter heading as well (#38)
# with <v> the table and what is around it:
#   chef          chf_kable() as shipped
#   chef_nojs     chf_kable() with chef's paged.js handler blanked
#   plain         knitr::kable(format = "html"), cells set to chef's type by the stylesheet
#   plain_whole   plain, with `tr { break-inside: avoid; }`
#   plain_styled  plain, with an inline style on the table tag (`style="width: 100%;"`), as
#                 kableExtra::kable_styling() writes one
#   chef_noavoid  chef, with the headings' `break-after: avoid` turned off
#   chef_nocap    chef, with the caption's `break-after: avoid` turned off
#
# Run only while nothing else on the machine prints through Chrome.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_page_layout.R [cases...] [cap=60] [keep=<dir>] [out=<file>]
#     [handler=<path to a chf_kable.js>]
# With no case, all of them, written to research/table-engine/results_page_layout.csv; a subset
# needs out=. With keep=, each case's log (<case>.json) and PDF (<case>.pdf) are copied there. With
# handler=, that file replaces the book's copy of chef's handler (an earlier commit's, to compare),
# and out= is needed: results_page_layout_464956b.csv is the full run on the handler as it was
# before chef#70, `git show 464956b:inst/chf_kable/chf_kable.js`.

args <- commandArgs(trailingOnly = TRUE)
arg <- function(key) sub(paste0("^", key, "="), "", grep(paste0("^", key, "="), args, value = TRUE))
dir_repo <- normalizePath(".", mustWork = TRUE)
dir_eng <- file.path(dir_repo, "research", "table-engine")
stopifnot(file.exists(file.path(dir_repo, "DESCRIPTION")),
          file.exists(file.path(dir_eng, "probe_page_layout.js")))
pkgload::load_all(dir_repo, quiet = TRUE)
source(file.path(dir_repo, "tests", "testthat", "helper-render.R"))

sel <- setdiff(args, grep("=", args, value = TRUE))
cap <- if (length(arg("cap"))) as.numeric(arg("cap")) else 60
k_arg <- arg("keep")
if (length(k_arg) && !dir.exists(k_arg)) stop("keep= names no directory: ", k_arg)
f_handler <- arg("handler")
stopifnot(!length(f_handler) || (length(f_handler) == 1 && file.exists(f_handler)))
if (!length(arg("out")) && (length(sel) || length(f_handler))) {
  stop("a run of a subset, or with handler=, needs out=<file>: it would overwrite the full run's results")
}
f_out <- if (length(arg("out"))) arg("out") else file.path(dir_eng, "results_page_layout.csv")

pscis <- read_pscis()
long <- pscis[["assessment comment"]][which.max(nchar(pscis[["assessment comment"]]))]
caption <- "PSCIS stream crossing assessments."

# chef's estimate of row `i`'s height in `tab` at `font` px, laid out alone with the header.
row_px <- function(tab, i, font = 9) {
  old <- knitr::opts_knit$get("is.paged.js")
  knitr::opts_knit$set(is.paged.js = TRUE)
  on.exit(knitr::opts_knit$set(is.paged.js = old))
  h <- suppressWarnings(chf_kable(tab, caption_text = caption, font = font))
  chf_kable_height(h, font, 589)$rows[i]
}

late <- function(n, word, at = 5L) {
  tab <- pscis[1:20, c(1:8, 13)]
  tab[["assessment comment"]][at] <- paste(paste(rep(long, 2), collapse = " "), substr(long, 1, n), "tallrowend")
  if (word) tab[["stream name"]][at + 1L] <- strrep("Abcdefghij", 5)
  list(tab = tab, args = ", font = 9", watch = at)
}
h2_tab <- pscis[1:20, ]
h2_tab[["assessment comment"]][1] <- paste("tallstart", substr(long, 1, 1025), "tallend")
# Row 1 about 690 px: the length of comment, of the longest repeated, whose estimate is nearest.
h1_tab <- local({
  src <- paste(rep(long, 3), collapse = " ")
  ns <- seq(1000, 3000, by = 50)
  px <- vapply(ns, function(n) {
    tab <- pscis[1:20, ]
    tab[["assessment comment"]][1] <- paste("tallstart", substr(src, 1, n), "tallend")
    row_px(tab, 1)
  }, 1)
  tab <- pscis[1:20, ]
  tab[["assessment comment"]][1] <- paste("tallstart", substr(src, 1, ns[which.min(abs(px - 690))]), "tallend")
  tab
})
headings <- ".section > h1, .section > h2, .section > h3, .section > h4, .section > h5, .section > h6"
plain_css <- c("table { width: 100%; }",
               "table td, table th { font-size: 9px; line-height: 1.3; padding: 1px; }")
variants <- list(
  chef = list(),
  chef_nojs = list(js = FALSE),
  plain = list(table = "plain", css = plain_css),
  plain_whole = list(table = "plain", css = c(plain_css, "tr { break-inside: avoid; }")),
  plain_styled = list(table = "plain", css = plain_css[2], styled = TRUE),
  chef_noavoid = list(css = paste(headings, "{ break-after: auto; }")),
  chef_nocap = list(css = "caption { break-after: auto; }")
)
cases <- c(
  list(
    late_400 = late(400, FALSE), late_400_word = late(400, TRUE),
    late_600 = late(600, FALSE), late_600_word = late(600, TRUE),
    late1_400_word = late(400, TRUE, at = 1L),
    plain120 = list(tab = pscis),
    headings_open = local({
      tab <- pscis[1:20, ]
      tab[["assessment comment"]][1] <- substr(paste(long, long), 1, 1470)
      list(tab = tab, intro = FALSE, before = c("## Aheading", "", "### Bheading", "", "#### Cheading", ""))
    }),
    bs13 = list(tab = pscis, bs = TRUE)
  ),
  stats::setNames(lapply(variants, function(v) utils::modifyList(
    list(tab = h2_tab, before = c("## Headingmarker crossings", ""), watch = 1L), v
  )), paste0("h2_", names(variants))),
  stats::setNames(lapply(variants, function(v) utils::modifyList(
    list(tab = h1_tab, intro = FALSE, watch = 1L), v
  )), paste0("h1_", names(variants)))
)
if (!length(sel)) sel <- names(cases)
stopifnot(all(sel %in% names(cases)))

# Knit the book for case `cs`, unbundled, with the probe appended to its copy of hooks.js, and
# return the HTML file.
render_case <- function(cs) {
  d <- tempfile("chef-page-layout-")
  dir.create(d)
  saveRDS(cs$tab, file.path(d, "tab.rds"))
  call <- if (identical(cs$table, "plain")) {
    sprintf("knitr::kable(readRDS('tab.rds'), format = 'html', caption = '%s'%s)", caption,
            if (isTRUE(cs$styled)) ", table.attr = 'style=\"width: 100%;\"'" else "")
  } else {
    sprintf("chef::chf_kable(readRDS('tab.rds'), caption_text = '%s'%s)", caption,
            if (is.null(cs$args)) "" else cs$args)
  }
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "# Results", "",
    if (!isFALSE(cs$intro)) c("Table \\@ref(tab:pscis) lists the crossings.", ""),
    cs$before,
    "```{r pscis, echo = FALSE}", call, "```", "",
    "After the table: Table \\@ref(tab:pscis) again."
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  writeLines(c(
    "@page { size: 8.5in 11in; margin: 30mm; }",
    "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
    "caption { break-inside: avoid; break-after: avoid; }",
    cs$css
  ), file.path(d, "page.css"))
  fmt <- pagedown::html_paged(css = c("default-fonts", "default-page", "default", "page.css"),
                              self_contained = FALSE)
  html <- suppressWarnings(withr::with_options(
    list(kableExtra.html.bsTable = isTRUE(cs$bs)),
    withr::with_dir(d, bookdown::render_book(
      "index.Rmd", output_format = fmt, quiet = TRUE, envir = new.env(), output_dir = "_out"
    ))
  ))
  libs <- list.files(dirname(html), recursive = TRUE, full.names = TRUE)
  f_hooks <- grep("/hooks\\.js$", libs, value = TRUE)
  stopifnot(length(f_hooks) == 1)
  writeLines(c(readLines(f_hooks), "", readLines(file.path(dir_eng, "probe_page_layout.js"))), f_hooks)
  f_chef <- grep("chef-kable[^/]*/chf_kable\\.js$", libs, value = TRUE)
  if (identical(cs$table, "plain")) {
    stopifnot(length(f_chef) == 0)
  } else {
    stopifnot(length(f_chef) == 1)
    if (length(f_handler)) stopifnot(file.copy(f_handler, f_chef, overwrite = TRUE))
    if (isFALSE(cs$js)) writeLines("// blanked by probe_page_layout.R", f_chef)
  }
  # The case is reached only with kableExtra's Bootstrap table stylesheet in the book.
  if (isTRUE(cs$bs)) stopifnot(any(grepl("bootstrapTable", libs, fixed = TRUE)))
  f_paged <- grep("/paged(\\.polyfill)?(\\.min)?\\.js$", libs, value = TRUE)
  lic <- if (length(f_paged)) grep("Paged\\.js v", readLines(f_paged[1], n = 5), value = TRUE) else character()
  attr(html, "pagedjs") <- if (length(lic)) sub(".*Paged\\.js (v[0-9.]+).*", "\\1", lic[1]) else NA_character_
  # What chef marked at knit time, read from the page.
  txt <- paste(readLines(html, warn = FALSE), collapse = "\n")
  attr(html, "knit_split") <- lengths(regmatches(txt, gregexpr("<tr[^>]*chf-kable-split", txt)))
  attr(html, "knit_wrap") <- grepl("chf-kable-wrap", txt, fixed = TRUE)
  html
}

# The probe's log for the page `html`: loaded in headless Chrome, served over http from a process
# of its own (chromote waits on a private event loop, where a server in this process never
# answers), and read once paged.js is done or `cap` seconds have passed. NULL when the page does
# not answer, as when its script never yields.
read_layout <- function(html) {
  port <- servr::random_port(NULL)
  svr <- processx::process$new(file.path(R.home("bin"), "Rscript"), c("-e", sprintf(
    "servr::httd('%s', port = %d, browser = FALSE, daemon = FALSE, verbose = FALSE)",
    dirname(html), port
  )), stdout = NULL, stderr = NULL)
  on.exit(svr$kill(), add = TRUE)
  url <- sprintf("http://127.0.0.1:%d/%s", port, basename(html))
  up <- FALSE
  for (j in 1:60) {
    up <- tryCatch(curl::curl_fetch_memory(url)$status_code == 200, error = function(e) FALSE)
    if (up) break
    Sys.sleep(0.5)
  }
  if (!up) stop("the book's server did not answer at ", url)
  b <- chromote::ChromoteSession$new()
  on.exit(try(b$close(), silent = TRUE), add = TRUE)
  p <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(url, wait_ = FALSE)
  b$wait_for(p)
  got <- tryCatch(b$Runtime$evaluate(paste0(
    "new Promise(res => { const t0 = Date.now(); const t = setInterval(() => {",
    "  const p = window.chefProbe;",
    "  if ((p && p.done) || Date.now() - t0 > ", cap * 1000, ") { clearInterval(t); res(JSON.stringify(p || null)); }",
    "}, 200); })"
  ), awaitPromise = TRUE, returnByValue = TRUE, timeout_ = cap + 30), error = function(e) NULL)
  if (is.null(got) || is.null(got$result$value)) return(NULL)
  got$result$value
}

# The PDF of a layout that finished, read back.
read_pdf <- function(html, tab) {
  pdf <- file.path(dirname(html), "probe.pdf")
  res <- tryCatch({
    print_pdf(html, pdf)
  }, error = function(e) structure("error", msg = conditionMessage(e)))
  if (identical(c(res), "error")) {
    return(list(print = paste("error:", substr(attr(res, "msg"), 1, 80))))
  }
  pages_text <- pdftools::pdf_text(pdf)
  words <- pdftools::pdf_data(pdf)
  ids <- as.character(tab[["stream crossing id"]])
  id_x <- unlist(lapply(words, function(w) w$x[w$text %in% ids]))
  # Ids in the id column only: a comment can quote one.
  left <- min(id_x) + 80
  n_id <- table(factor(unlist(lapply(words, function(w) w$text[w$text %in% ids & w$x <= left])), levels = ids))
  n_cap <- vapply(gregexpr("Table [0-9]+(\\.[0-9]+)?: PSCIS", pages_text), function(m) sum(m > 0), 1L)
  list(
    print = "ok", pdf = pdf, pdf_pages = length(pages_text),
    captions = sum(n_cap), caption_pages = paste(which(n_cap > 0), collapse = " "),
    ids_missing = sum(n_id == 0), ids_twice = sum(n_id > 1),
    # A page that holds only the running head and number: three words or fewer.
    blank_pages = sum(vapply(words[-1], nrow, 1L) <= 3),
    again = any(grepl("again", pages_text, fixed = TRUE)),
    chef_js = paste(chef_js(res), collapse = " | ")
  )
}

versions <- function() {
  v <- vapply(c("pagedown", "bookdown", "kableExtra", "knitr", "rmarkdown", "chromote"),
              function(p) as.character(utils::packageVersion(p)), "")
  paste(names(v), v, collapse = " ")
}
say <- function(b) {
  if (is.null(b) || is.null(b$tag)) return(NA_character_)
  where <- if (!is.null(b$row)) sprintf(" t%dr%d", b$table, b$row) else if (!is.null(b$table)) sprintf(" t%d", b$table) else ""
  sprintf("p%d %s%s+%s", b$page, b$tag, where, if (is.null(b$offset)) "0" else b$offset)
}

one <- function(name) {
  cs <- cases[[name]]
  t0 <- Sys.time()
  html <- render_case(cs)
  raw <- read_layout(html)
  secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")))
  v <- if (is.null(raw)) NULL else jsonlite::fromJSON(raw, simplifyVector = FALSE)
  if (length(k_arg) && !is.null(raw)) writeLines(raw, file.path(k_arg, paste0(name, ".json")))
  layout <- if (is.null(v)) "no answer" else if (isTRUE(v$done)) "done" else "not done"
  br <- if (is.null(v)) list() else v$breaks
  keys <- vapply(br, function(b) paste("at", b$tag, b$table, b$row, b$offset), "")
  # How often the most repeated break was made: 1 in a layout that advances, many in one that
  # cycles between the same breaks.
  rep_most <- if (length(keys)) max(table(keys)) else 0L
  # Breaks whose overflow takes every body row of its table on the page.
  stuck <- Filter(function(b) isTRUE(b$every_row), br)
  chars <- unique(unlist(lapply(if (is.null(v)) list() else v$heights, function(h) h$max_chars)))
  hs <- if (is.null(v) || is.null(cs$watch)) list() else
    Filter(function(h) identical(as.integer(h$first), cs$watch) && !is.null(h$first_px), v$heights)
  first_px <- vapply(hs, function(h) as.numeric(h$first_px), 1)
  area <- if (length(hs) && !is.null(hs[[1]]$area_px)) as.numeric(hs[[1]]$area_px) else NA_real_
  pr <- if (is.null(v)) list() else v$printed
  pdf <- if (identical(layout, "done")) read_pdf(html, cs$tab) else list(print = "not printed")
  if (length(k_arg) && !is.null(pdf$pdf)) file.copy(pdf$pdf, file.path(k_arg, paste0(name, ".pdf")), overwrite = TRUE)
  na <- function(x, as = NA) if (is.null(x)) as else x
  data.frame(
    case = name, layout = layout, secs = secs,
    knit_split = attr(html, "knit_split"), knit_wrap = attr(html, "knit_wrap"),
    pages = na(v$pages, NA_integer_), checks = na(v$checks, NA_integer_),
    breaks = length(br) + na(v$breaks_dropped, 0L),
    last_break = if (length(br)) say(br[[length(br)]]) else NA_character_,
    break_most_repeated = as.integer(rep_most),
    every_row_breaks = paste(utils::head(unique(vapply(stuck, say, "")), 4), collapse = " | "),
    max_chars = paste(chars, collapse = " "),
    watch_row = na(cs$watch, NA_integer_),
    watch_first_px_min = if (length(first_px)) round(min(first_px), 1) else NA_real_,
    watch_first_px_max = if (length(first_px)) round(max(first_px), 1) else NA_real_,
    area_px = round(area, 1),
    rows_printed = length(unique(vapply(pr, function(r) paste(r$table, r$row), ""))),
    rows_split_class = sum(vapply(pr, function(r) grepl("chf-kable-split", r$cls, fixed = TRUE), TRUE)),
    print = pdf$print, pdf_pages = na(pdf$pdf_pages, NA_integer_),
    captions = na(pdf$captions, NA_integer_), caption_pages = na(pdf$caption_pages, NA_character_),
    ids_missing = na(pdf$ids_missing, NA_integer_), ids_twice = na(pdf$ids_twice, NA_integer_),
    blank_pages = na(pdf$blank_pages, NA_integer_), again = na(pdf$again),
    chef_js = substr(na(pdf$chef_js, NA_character_), 1, 160),
    # kableExtra's kePrint.js calls jQuery, which a pagedown page does not load: not the layout's.
    errors = if (is.null(v)) NA_character_ else
      substr(paste(grep("$ is not defined", unlist(v$errors), fixed = TRUE, value = TRUE, invert = TRUE),
                   collapse = " | "), 1, 200),
    pagedjs = attr(html, "pagedjs"), versions = versions(),
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

out <- list()
for (s in sel) {
  r <- one(s)
  out[[s]] <- r
  options(width = 250)
  print(r[, setdiff(names(r), c("versions", "run_utc", "pagedjs", "chef_js", "errors"))], row.names = FALSE)
  if (nzchar(r$errors) && !is.na(r$errors)) cat("  errors:", r$errors, "\n")
  if (!is.na(r$chef_js) && nzchar(r$chef_js)) cat("  chef_js:", r$chef_js, "\n")
}
out <- do.call(rbind, out)
utils::write.csv(out, f_out, row.names = FALSE, na = "NA")
cat("wrote", f_out, "\n")
