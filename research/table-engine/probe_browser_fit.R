# Can chf_kable() fit a table from the layout the browser prints, rather than an estimate in R,
# and can a warning from the browser reach R (chef#47)?
#
# chef decides at knit time which tables are too wide (chf-kable-wrap) and which rows too tall
# (chf-kable-split) from an estimate: Helvetica's widths, pagedown's 1.3 line height, the
# browser's cell padding and a letter text block (chf_kable_width(), chf_kable_height()). Here a
# paged.js handler (probe_browser_fit.js, appended to the book's copy of chf_kable.js) measures the
# same things in the browser, in paged.js's `beforeParsed` hook, before anything is cut into pages,
# and reads the `@page` content box there. Each table is laid out offscreen under the document's
# stylesheets: whole in a 1 px box (its min-content width), the header with each row alone in a
# 1 px box (the narrowest that page of the table can be), and the header with each row alone at
# the text block's width (the row's height, as on a page of its own). After layout the handler
# reads each row back from the pages as printed.
#
# The book: bookdown with pagedown::html_paged, chef from the source tree through pkgload, a 10 pt
# body and 30 mm margins, as the tests' book. It holds eight tables, rows 1-20 of the test table as
# chf_kable() writes them, at 9 and 12 px, with all 13 columns and with 9 (the first 8 and the
# comment), and with row 5's comment as it is or replaced by the longest comment twice (chef
# marks that row too tall for a page in tables 5, 6 and 8; not in table 7, 9 px with 9 columns).
# These are cases of probe_row_height.R (#13), so the numbers line up.
#
# Typographies (measure):
#   default   Helvetica, pagedown's line height (1.3), letter
#   georgia   Georgia
#   lh16      line-height 1.6
#   a4        A4 (chef's estimate given chef.width_paged and chef.height_paged for A4's text
#             block, as ?chf_kable tells a report on another page to do)
#   all3      Georgia, line-height 1.6 and A4
#   bs        kableExtra's Bootstrap table stylesheet in the book (kableExtra.html.bsTable = TRUE,
#             as when a book's index.Rmd lists bookdown::gitbook first; chef#51)
#   cellrule  a report rule on the cells above chef's own (line-height 1.6), which the estimate
#             does not read (chef#55)
# Since chef#46 chef sets the cells' line height itself, so a line height on the body (lh16, and
# the 1.6 of all3) no longer reaches the table; they stay to show that.
# For each table and row: the browser's widths and heights beside chef's estimate, the text block
# read from `@page` beside chef's, and the row as printed (page, height, split).
#
# Warnings (warn), on the default typography, each a chrome_print() of the book:
#   none         the handler does nothing beyond tagging (control)
#   console      console.warn() from beforeParsed, once per table
#   throw        an Error thrown in beforeParsed
#   defer        an Error thrown from setTimeout(0) set in beforeParsed, once per table
#   defer_after  the same, set in afterRendered, after the last page is laid out
#   reject       an unhandled promise rejection from beforeParsed, once per table
#   mark         none, with chf-kable-split added in beforeParsed to row 10 of table 1
# Each message names its table by its caption ("Probe table <k>"). Recorded: the R warnings
# chrome_print() raised, how many name a table, the print's status and time, pages, captions
# printed, whether the text after the tables printed, and the pages of rows 9 and 10 of table 1
# (marked in their comments).
#
# Run only while nothing else on the machine prints through Chrome.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_browser_fit.R [typographies...] [cases=1,2] [out=<file>]
#   Rscript research/table-engine/probe_browser_fit.R warn [modes...] [keep=<dir>] [out=<file>]
#   Rscript research/table-engine/probe_browser_fit.R hang [out=<file>]
# With no typography, all seven; with no mode, all seven; with no cases=, the book holds all eight
# tables (cases= keeps those, by number). `hang` measures `all3` three times, with tables 1-6 and
# 8, with table 7 alone and with table 5 alone, to find which table hangs its layout, and writes
# one line per set. A full run writes research/table-engine/results_browser_fit.csv (measure),
# results_browser_fit_warn.csv (warn) or results_browser_fit_hang.csv (hang); a subset needs out=.
# With keep=, each warn run's PDF is copied there as <mode>.pdf.

args <- commandArgs(trailingOnly = TRUE)
arg <- function(key) sub(paste0("^", key, "="), "", grep(paste0("^", key, "="), args, value = TRUE))
dir_repo <- normalizePath(".", mustWork = TRUE)
dir_eng <- file.path(dir_repo, "research", "table-engine")
stopifnot(file.exists(file.path(dir_repo, "DESCRIPTION")),
          file.exists(file.path(dir_eng, "probe_browser_fit.js")))
pkgload::load_all(dir_repo, quiet = TRUE)

words <- setdiff(args, grep("=", args, value = TRUE))
warn_run <- length(words) > 0 && words[1] == "warn"
hang_run <- length(words) > 0 && words[1] == "hang"
if (warn_run || hang_run) words <- words[-1]
hang_sets <- c("1,2,3,4,5,6,8", "7", "5")
typos <- list(
  default = list(font = "Helvetica", lh = NA, page = "letter"),
  georgia = list(font = "Georgia", lh = NA, page = "letter"),
  lh16 = list(font = "Helvetica", lh = 1.6, page = "letter"),
  a4 = list(font = "Helvetica", lh = NA, page = "a4"),
  all3 = list(font = "Georgia", lh = 1.6, page = "a4"),
  bs = list(font = "Helvetica", lh = NA, page = "letter", bs = TRUE),
  cellrule = list(font = "Helvetica", lh = NA, page = "letter",
                  css = "body .chf-kable-paged.chf-kable-paged > tbody > tr > td { line-height: 1.6; }")
)
modes <- c("none", "console", "throw", "defer", "defer_after", "reject", "mark")
sel <- if (hang_run) hang_sets else if (length(words)) words else if (warn_run) modes else names(typos)
stopifnot(!hang_run || length(words) == 0, all(sel %in% if (warn_run) modes else if (hang_run) hang_sets else names(typos)))
full <- length(words) == 0 && !length(arg("cases"))
if (!length(arg("out")) && !full) stop("a run of a subset needs out=<file>: it would overwrite the full run's results")
f_out <- if (length(arg("out"))) arg("out") else
  file.path(dir_eng, if (warn_run) "results_browser_fit_warn.csv" else if (hang_run)
    "results_browser_fit_hang.csv" else "results_browser_fit.csv")
k_arg <- arg("keep")
if (length(k_arg) && !dir.exists(k_arg)) stop("keep= names no directory: ", k_arg)

pscis <- utils::read.csv(file.path(dir_repo, "inst", "testdata", "pscis_assessments.csv"),
                         na.strings = "", check.names = FALSE, encoding = "UTF-8")
names(pscis) <- gsub("_", " ", tolower(names(pscis)))
long <- pscis[["assessment comment"]][which.max(nchar(pscis[["assessment comment"]]))]

# The text block of a page with 30 mm margins, in CSS px.
mm <- 96 / 25.4
pages <- list(
  letter = list(css = "8.5in 11in", w = 8.5 * 96 - 60 * mm, h = 11 * 96 - 60 * mm),
  a4 = list(css = "A4", w = 210 * mm - 60 * mm, h = 297 * mm - 60 * mm)
)

cases <- expand.grid(font = c(9, 12), ncol = c(13L, 9L), reps = c(0L, 2L))
in_book <- if (length(arg("cases"))) as.integer(strsplit(arg("cases"), ",")[[1]]) else seq_len(nrow(cases))
stopifnot(length(in_book) > 0, all(in_book %in% seq_len(nrow(cases))),
          !(warn_run || hang_run) || length(in_book) == nrow(cases))
case_table <- function(k, mark = FALSE) {
  tab <- pscis[1:20, ]
  if (k$reps > 0) tab[["assessment comment"]][5] <- paste(rep(long, k$reps), collapse = " ")
  if (k$ncol < 13) tab <- tab[, unique(c(seq_len(k$ncol - 1), ncol(tab)))]
  if (mark) {
    tab[["assessment comment"]][9] <- paste("rowmarknine", tab[["assessment comment"]][9])
    tab[["assessment comment"]][10] <- paste("rowmarkten", tab[["assessment comment"]][10])
  }
  tab
}
caption_of <- function(i) {
  k <- cases[i, ]
  sprintf("Probe table %d, %g px, %d columns, comment x%d.", i, k$font, k$ncol, k$reps)
}

# Knit the book under typography `ty` and return its HTML, unbundled, with the probe handler
# appended to its copy of chf_kable.js under `config` (a JSON object).
render_book <- function(ty, config, mark = FALSE) {
  pg <- pages[[ty$page]]
  d <- tempfile("chef-browser-fit-")
  dir.create(d)
  for (i in in_book) {
    saveRDS(case_table(cases[i, ], mark && i == 1), file.path(d, sprintf("t%d.rds", i)))
  }
  chunks <- unlist(lapply(in_book, function(i) c(
    sprintf("```{r t%d, echo = FALSE, warning = FALSE}", i),
    sprintf("chf_kable(readRDS('t%d.rds'), caption_text = '%s', font = %g)", i, caption_of(i),
            cases$font[i]),
    "```", "",
    sprintf("After table %d.", i), ""
  )))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "```{r setup, include = FALSE}",
    sprintf("pkgload::load_all('%s', quiet = TRUE)", dir_repo),
    sprintf("options(chef.width_paged = %.4f, chef.height_paged = %.4f)", pg$w, pg$h),
    # Set for every typography: the books knit in this one R session, so it would carry over.
    sprintf("options(kableExtra.html.bsTable = %s)", isTRUE(ty$bs)),
    "```", "",
    "# Results", "",
    sprintf("Table \\@ref(tab:t%d) is the first of the probe's tables.", in_book[1]), "",
    chunks,
    "After the tables."
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  writeLines(c(
    sprintf("@page { size: %s; margin: 30mm; }", pg$css),
    sprintf("body { font-family: %s, Arial, sans-serif; font-size: 10pt;%s }", ty$font,
            if (is.na(ty$lh)) "" else sprintf(" line-height: %g;", ty$lh)),
    "caption { break-inside: avoid; break-after: avoid; }",
    ty$css
  ), file.path(d, "page.css"))
  fmt <- pagedown::html_paged(css = c("default-fonts", "default-page", "default", "page.css"),
                              self_contained = FALSE)
  html <- suppressWarnings(withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = fmt, quiet = TRUE, envir = new.env(), output_dir = "_out"
  )))
  libs <- list.files(dirname(html), recursive = TRUE, full.names = TRUE)
  f_chef <- grep("chef-kable[^/]*/chf_kable\\.js$", libs, value = TRUE)
  stopifnot(length(f_chef) == 1)
  writeLines(c(readLines(f_chef), "", sprintf("window.chefProbeConfig = %s;", config),
               readLines(file.path(dir_eng, "probe_browser_fit.js"))), f_chef)
  # paged.js names its version only in its licence line.
  f_paged <- grep("/paged(\\.polyfill)?(\\.min)?\\.js$", libs, value = TRUE)
  lic <- if (length(f_paged)) grep("Paged\\.js v", readLines(f_paged[1], n = 5), value = TRUE) else character()
  attr(html, "pagedjs") <- if (length(lic)) sub(".*Paged\\.js (v[0-9.]+).*", "\\1", lic[1]) else NA_character_
  html
}

# chef's estimate for case `i`, as chf_kable() makes it in the paged PDF of typography `ty`.
estimate <- function(i, ty) {
  pg <- pages[[ty$page]]
  old <- knitr::opts_knit$get("is.paged.js")
  knitr::opts_knit$set(is.paged.js = TRUE)
  on.exit(knitr::opts_knit$set(is.paged.js = old))
  withr::local_options(chef.width_paged = pg$w, chef.height_paged = pg$h)
  html <- suppressWarnings(chf_kable(case_table(cases[i, ]), caption_text = caption_of(i),
                                     font = cases$font[i]))
  px <- chf_font_px(cases$font[i])
  wrap <- grepl("chf-kable-wrap", paste(html, collapse = "\n"), fixed = TRUE)
  w <- chf_kable_width(html, px)
  h <- chf_kable_height(html, px, pg$w)
  list(wrap = wrap, table = w[["table"]], page = w[["page"]], head = h$head, rows = h$rows,
       caption = h$caption)
}

versions <- function() {
  v <- vapply(c("pagedown", "bookdown", "kableExtra", "knitr", "rmarkdown", "chromote"),
              function(p) as.character(utils::packageVersion(p)), "")
  paste(names(v), v, collapse = " ")
}
utc <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

# One typography: render, let paged.js run in headless Chrome with page scripts on, and read the
# handler's numbers back once it has laid out every page.
measure_one <- function(name) {
  ty <- typos[[name]]
  html <- render_book(ty, '{"mode": "measure"}')
  # Served over http, as chrome_print() serves it (paged.js fetches the stylesheets), from a
  # process of its own: chromote waits on a private event loop, where a server in this process
  # never answers.
  port <- servr::random_port(NULL)
  svr <- processx::process$new(file.path(R.home("bin"), "Rscript"), c("-e", sprintf(
    "servr::httd('%s', port = %d, browser = FALSE, daemon = FALSE, verbose = FALSE)",
    dirname(html), port
  )), stdout = NULL, stderr = NULL)
  on.exit(svr$kill(), add = TRUE)
  url <- sprintf("http://127.0.0.1:%d/%s", port, basename(html))
  for (j in 1:60) {
    up <- tryCatch(curl::curl_fetch_memory(url)$status_code == 200, error = function(e) FALSE)
    if (up) break
    Sys.sleep(0.5)
  }
  if (!up) stop(name, ": the book's server did not answer at ", url)
  b <- chromote::ChromoteSession$new()
  on.exit(b$close(), add = TRUE)
  p <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(url, wait_ = FALSE)
  b$wait_for(p)
  # The numbers once paged.js has laid out every page, or after 120 s without that (a row too
  # tall to keep whole hangs the layout, #13): then what beforeParsed measured, and no print.
  got <- b$Runtime$evaluate(paste(
    "new Promise(res => { const t0 = Date.now(); const t = setInterval(() => {",
    "  const p = window.chefProbe;",
    "  if ((p && p.done) || Date.now() - t0 > 120000) { clearInterval(t); res(JSON.stringify(p || null)); }",
    "}, 200); })"
  ), awaitPromise = TRUE, returnByValue = TRUE, timeout_ = 150)
  v <- jsonlite::fromJSON(got$result$value, simplifyVector = FALSE)
  if (is.null(v) || !length(v$tables)) stop(name, ": the handler measured nothing")
  if (length(v$errors)) stop(name, ": the handler reported ", paste(unlist(v$errors), collapse = "; "))
  layout <- if (isTRUE(v$done)) "ok" else "timeout"
  printed <- if (length(v$printed)) do.call(rbind, lapply(v$printed, as.data.frame)) else
    data.frame(table = integer(), row = integer(), page = integer(), row_px = numeric(),
               table_px = numeric(), split = logical(), cls = character())
  if (is.null(v$page_content)) v$page_content <- list(width_px = NA_real_, height_px = NA_real_)
  if (is.null(v$pages)) v$pages <- NA_integer_
  pg <- pages[[ty$page]]
  out <- lapply(v$tables, function(t) {
    # The handler counts the tables in the book; the case is the table's number in `cases`.
    i <- in_book[t$table]
    e <- estimate(i, ty)
    rows <- do.call(rbind, lapply(t$rows, as.data.frame))
    pr <- printed[printed$table == t$table, ]
    # A row split by paged.js prints in pieces: its first page, and its height summed.
    pr_page <- tapply(pr$page, pr$row, min)
    pr_px <- tapply(pr$row_px, pr$row, sum)
    pr_split <- tapply(pr$split, pr$row, any)
    # The table's width as printed, on pages that hold no piece of a split row: paged.js lays a
    # row that breaks across pages out in columns side by side, which widens its table there.
    whole <- pr$table_px[!pr$page %in% pr$page[pr$split]]
    whole_w <- if (length(whole)) max(whole) else NA_real_
    r <- rows$row
    data.frame(
      typography = name, font_family = ty$font, line_height = if (is.na(ty$lh)) "pagedown" else ty$lh,
      page_size = ty$page, table = i, font_px = cases$font[i], ncol = cases$ncol[i],
      reps = cases$reps[i], row = r,
      at_page_w = round(v$page$width_px, 2), at_page_h = round(v$page$height_px, 2),
      content_w = round(v$page_content$width_px, 2), content_h = round(v$page_content$height_px, 2),
      chef_text_w = round(pg$w, 2), chef_text_h = round(pg$h, 2),
      browser_table_min = round(t$min_table_px, 2), chef_table = round(e$table, 2),
      browser_page_min = round(max(rows$min_px), 2), chef_page = round(e$page, 2),
      chef_wrap = e$wrap,
      browser_row_min = round(rows$min_px, 2),
      browser_row = round(rows$row_px, 2), chef_row = round(e$rows[r], 2),
      browser_head = round(rows$head_px, 2), chef_head = round(e$head[r], 2),
      browser_caption = round(t$caption_px, 2), chef_caption = round(e$caption, 2),
      printed_table_w = round(whole_w, 2),
      printed_page = as.integer(pr_page[as.character(r)]),
      printed_row = round(as.numeric(pr_px[as.character(r)]), 2),
      printed_split = as.logical(pr_split[as.character(r)]),
      chef_split = grepl("chf-kable-split", rows$cls, fixed = TRUE),
      cell_font = t$cell$font_family, cell_size = t$cell$font_size,
      cell_line_height = t$cell$line_height, cell_pad = paste(t$cell$pad_top, t$cell$pad_left),
      border_spacing = t$cell$border_spacing,
      layout = layout, pages = v$pages, before_parsed_ms = round(v$before_parsed_ms),
      pagedjs = attr(html, "pagedjs"),
      user_agent = v$user_agent, versions = versions(), run_utc = utc()
    )
  })
  do.call(rbind, out)
}

# One warning mode: print the book with chrome_print() and keep every R warning it raises.
warn_one <- function(mode) {
  mark <- mode == "mark"
  config <- if (mark) '{"mode": "none", "mark": {"table": 1, "row": 10}}' else
    sprintf('{"mode": "%s"}', mode)
  html <- render_book(typos$default, config, mark = TRUE)
  pdf <- file.path(dirname(html), "probe.pdf")
  caught <- character()
  chrome_env <- c(TMPDIR = tempdir())
  if (Sys.info()[["sysname"]] == "Darwin") {
    mac_tmp <- tempfile("chef-", tmpdir = "/tmp")
    dir.create(mac_tmp)
    on.exit({
      file.remove(list.files(mac_tmp, recursive = TRUE, all.files = TRUE, full.names = TRUE))
      unlink(mac_tmp, recursive = TRUE)
    }, add = TRUE)
    chrome_env[["MAC_CHROMIUM_TMPDIR"]] <- mac_tmp
  }
  t0 <- Sys.time()
  res <- tryCatch({
    withr::with_options(list(pagedown.remote.maxattempts = 60L), withr::with_envvar(
      chrome_env, withCallingHandlers(
        pagedown::chrome_print(html, output = pdf, timeout = 60),
        warning = function(w) {
          # kableExtra's kePrint.js needs jQuery, which a pagedown page does not load (see the
          # tests' helper-render.R): kept apart, not counted as the handler's.
          caught <<- c(caught, conditionMessage(w))
          invokeRestart("muffleWarning")
        }
      )
    ))
    "ok"
  }, error = function(e) paste("error:", conditionMessage(e)))
  print_s <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  if (length(k_arg) && file.exists(pdf)) file.copy(pdf, file.path(k_arg, paste0(mode, ".pdf")), overwrite = TRUE)
  ours <- caught[grepl("chef probe", caught, fixed = TRUE)]
  # Every other warning, repeats kept, so the count says how many a report would see.
  other <- caught[!grepl("chef probe", caught, fixed = TRUE)]
  printed <- res == "ok" && file.exists(pdf)
  txt <- if (printed) pdftools::pdf_text(pdf) else character()
  wd <- if (printed) pdftools::pdf_data(pdf) else list()
  page_of <- function(w) {
    p <- which(vapply(wd, function(x) w %in% x$text, TRUE))
    if (length(p)) p[1] else NA_integer_
  }
  data.frame(
    mode = mode, status = res, print_s = print_s,
    r_warnings = length(ours),
    naming_table = sum(grepl("Probe table [0-9]", ours)),
    first_warning = if (length(ours)) gsub("\\s+", " ", ours[1]) else NA_character_,
    other_n = length(other),
    other_warnings = if (length(other)) paste(unique(gsub("\\s+", " ", other)), collapse = " | ") else NA_character_,
    pages = if (printed) length(txt) else NA_integer_,
    captions = if (printed) sum(lengths(regmatches(txt, gregexpr("Table 1\\.[0-9]+:", txt)))) else NA_integer_,
    after_tables = if (printed) any(grepl("After the tables", txt, fixed = TRUE)) else NA,
    row9_page = if (printed) page_of("rowmarknine") else NA_integer_,
    row10_page = if (printed) page_of("rowmarkten") else NA_integer_,
    versions = versions(), run_utc = utc()
  )
}

out <- list()
for (s in sel) {
  if (hang_run) {
    in_book <- as.integer(strsplit(s, ",")[[1]])
    m <- measure_one("all3")
    r <- data.frame(typography = "all3", cases = s, layout = m$layout[1], pages = m$pages[1],
                    run_utc = utc())
  } else {
    r <- if (warn_run) warn_one(s) else measure_one(s)
  }
  out[[s]] <- r
  if (hang_run) {
    print(r, row.names = FALSE)
  } else if (warn_run) {
    print(r[, setdiff(names(r), c("versions", "run_utc", "other_warnings"))], row.names = FALSE)
  } else {
    cat(s, ": layout ", r$layout[1], ", @page ", r$at_page_w[1], " x ", r$at_page_h[1], ", rows ", nrow(r),
        ", worst |browser - chef| row ", max(abs(r$browser_row - r$chef_row)), " px\n", sep = "")
  }
}
out <- do.call(rbind, out)
utils::write.csv(out, f_out, row.names = FALSE, na = "NA")
cat("wrote", f_out, "\n")
