# Skips and helpers shared by the tests that knit a document.

skip_without_render <- function() {
  skip_on_cran()
  skip_if_not_installed("bookdown")
  skip_if_not_installed("pagedown")
  skip_if_not_installed("rmarkdown")
  skip_if_not_installed("withr")
  skip_if_not(rmarkdown::pandoc_available(), "pandoc is not available")
}

# A render that also prints the paged PDF with Chrome and reads it back.
skip_without_print <- function() {
  skip_without_render()
  skip_if_not_installed("pdftools")
  skip_if_not_installed("xml2")
  chrome <- tryCatch(pagedown::find_chrome(), error = function(e) "")
  skip_if(!nzchar(chrome), "Chrome is not available")
}

# The 120-row PSCIS test table (fixtures/README.md), with the column names a report would print.
read_pscis <- function() {
  f <- testthat::test_path("fixtures", "pscis_assessments.csv")
  stopifnot(file.exists(f))
  tab <- utils::read.csv(f, na.strings = "", check.names = FALSE, encoding = "UTF-8")
  names(tab) <- gsub("_", " ", tolower(names(tab)))
  tab
}

# Knit a one-chapter book whose table is `tab` through chf_kable(), with a cross-reference
# before and after it, and return the output file. `fmt` is "paged" (pagedown::html_paged
# on a letter page with 30 mm margins and a 10 pt body, as #1 measured, then
# chrome_print() to a PDF) or "web" (bookdown::gitbook). With `print = FALSE` a paged knit
# returns its HTML, unprinted. `before` is lines of the document put between the first
# cross-reference and the table, to place the table on its page, and `after` lines put between the
# table and the closing sentence; `toc = TRUE` gives the paged
# PDF a table of contents; `intro = FALSE` drops the cross-reference before the table, so the
# table follows the chapter heading. `css` is lines added to the report's stylesheet, and
# `kable_args` text added to the chf_kable() call (", escape = FALSE"). A paged print fails the test
# on a warning from chf_kable.js unless `js = TRUE`, so a print whose premise is that the browser
# finds nothing to mark keeps testing it; with `js = TRUE` they are on the PDF, `chef_js()`. `files`
# are copied beside the book, for the stylesheet to reach (a font). The files live until the calling
# test ends. `caption` is the table's caption and `intro_text` the sentence that refers to it,
# which the PSCIS tests match; data-raw/vignette_paged.R gives its own for the example table.
render_chf_kable <- function(tab, fmt, print = TRUE, before = character(), toc = FALSE,
                             intro = TRUE, css = character(), kable_args = "", js = FALSE,
                             files = character(), after = character(), env = parent.frame(),
                             caption = "PSCIS stream crossing assessments.",
                             intro_text = "Table \\@ref(tab:pscis) lists the crossings.") {
  stopifnot(!grepl("'", caption, fixed = TRUE))
  d <- withr::local_tempdir("chef-kable-", .local_envir = env)
  stopifnot(all(file.copy(files, d)))
  saveRDS(tab, file.path(d, "tab.rds"))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "# Results", "",
    if (intro) c(intro_text, ""),
    before,
    "```{r pscis, echo = FALSE}",
    paste0("chef::chf_kable(readRDS('tab.rds'), caption_text = '", caption, "'", kable_args, ")"),
    "```", "",
    after,
    "After the table: Table \\@ref(tab:pscis) again."
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  writeLines(c(
    "@page { size: 8.5in 11in; margin: 30mm; }",
    "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
    "caption { break-inside: avoid; break-after: avoid; }",
    css
  ), file.path(d, "page.css"))
  output_format <- switch(fmt,
    paged = pagedown::html_paged(css = c("default-fonts", "default-page", "default", "page.css"),
                                 toc = toc),
    web = bookdown::gitbook(),
    stop("unknown fmt: ", fmt)
  )
  html <- withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = output_format, quiet = TRUE, envir = new.env(),
    output_dir = "_out"
  ))
  if (fmt == "web" || !print) {
    return(html)
  }
  pdf <- print_pdf(html, file.path(d, "probe.pdf"))
  if (!js && length(chef_js(pdf))) {
    testthat::fail(paste("chf_kable.js marked a table the test expects it to leave:",
                         paste(chef_js(pdf), collapse = " | ")))
  }
  pdf
}

# The warnings chf_kable.js raised in the browser while the PDF `pdf` printed (#48), which
# chrome_print() raises in R at print time, with pagedown's wrapping ("Runtime exception message:
# Error: ") taken off and runs of white space made one space. chef's knit-time warnings go into the
# document instead.
chef_js <- function(pdf) attr(pdf, "chef_js")

# The text of the PDF `pdf` from a paged render, after a check that chef's estimate marked nothing
# at knit time: no warning of its in the document, where knitr prints it, for a table too wide
# ("width") or a row too tall ("height"), as `what` names. A test whose premise is that the estimate
# missed a table fails here when it did not.
knit_silent <- function(pdf, what = c("width", "height")) {
  txt <- gsub(" ## ", " ", output_text(pdf), fixed = TRUE)
  said <- c(width = "for its header and widest row", height = "too tall to keep on one page")
  if (grepl(paste(said[match.arg(what, several.ok = TRUE)], collapse = "|"), txt)) {
    testthat::fail("fixture did not reach the case: chef's estimate marked the table at knit time")
  }
  invisible(txt)
}

# The environment variables a headless Chrome is started under, so it leaves no scratch behind;
# what it makes is removed when `env` (the caller, by default) exits.
local_chrome_env <- function(env = parent.frame()) {
  # Chrome on Linux writes scratch directories (com.google.Chrome.*) into $TMPDIR and is
  # killed before it removes them, so R CMD check reported them as detritus (#16). For the
  # print, $TMPDIR is R's own tempdir(), which the check skips and R deletes at exit. It is
  # not the render's own directory, which is longer: Chrome's socket lives two levels below
  # $TMPDIR and a Unix socket path is capped at 108 bytes on Linux. R's tempdir() is fixed at start-up, so
  # chrome_print()'s tempfile() work_dir does not move.
  # macOS Chrome ignores $TMPDIR and writes the same scratch, and hidden component .crx files,
  # into its per-user temp directory (getconf DARWIN_USER_TEMP_DIR), which R CMD check does not
  # inspect and nothing empties (#32). Chromium reads MAC_CHROMIUM_TMPDIR before that directory,
  # so it points at one made for this Chrome and removed when the caller returns, after
  # Chrome has been closed (chrome_print() kills it). It is under /tmp, not tempdir(): the socket path is capped
  # at 104 bytes on macOS, the socket adds 41, and under R CMD check tempdir() sits inside the
  # check's own working_dir, which is past that. Chrome leaves its singleton socket there, and
  # R's unlink() (so withr::local_tempdir()) cannot remove a socket, so the files go first, with
  # file.remove(), which can.
  chrome_env <- c(TMPDIR = tempdir())
  if (Sys.info()[["sysname"]] == "Darwin") {
    mac_tmp <- tempfile("chef-", tmpdir = "/tmp")
    dir.create(mac_tmp)
    withr::defer({
      file.remove(list.files(mac_tmp, recursive = TRUE, all.files = TRUE, full.names = TRUE))
      unlink(mac_tmp, recursive = TRUE)
    }, envir = env)
    chrome_env[["MAC_CHROMIUM_TMPDIR"]] <- mac_tmp
  }
  chrome_env
}

# Print the HTML page `html` to the PDF `pdf` with Chrome, and return `pdf`, carrying the
# warnings chf_kable.js raised (chef_js()), which are taken out of the warnings raised.
print_pdf <- function(html, pdf) {
  # kableExtra's kePrint.js calls jQuery to set up tooltips, and a pagedown page loads no
  # jQuery, so Chrome reports "$ is not defined". It changes nothing in the PDF, and
  # fpr_kable() pages raise it too. Only that warning is muffled.
  chrome_env <- local_chrome_env()
  # pagedown waits 10 s (20 attempts, 0.5 s apart) for Chrome to answer. Two CI attempts of
  # one commit stopped there ("Cannot find headless Chrome after 20 attempts") and one run of
  # the same helper passed, cause not found, so the wait is 30 s.
  withr::local_options(pagedown.remote.maxattempts = 60L)
  js <- character()
  withr::with_envvar(chrome_env, withCallingHandlers(
    pagedown::chrome_print(html, output = pdf, timeout = 120),
    warning = function(w) {
      msg <- gsub("\\s+", " ", conditionMessage(w))
      if (grepl("$ is not defined", msg, fixed = TRUE)) {
        invokeRestart("muffleWarning")
      }
      if (grepl("Error: chef: ", msg, fixed = TRUE)) {
        js <<- c(js, sub("^.*?Error: chef: ", "chef: ", msg))
        invokeRestart("muffleWarning")
      }
    }
  ))
  structure(pdf, chef_js = js)
}

# Knit a one-chapter web book (bookdown::gitbook) whose chunks are `chunk_lines`, with
# `tab` saved as tab.rds beside it and a cross-reference to `tab:crossings` before and after
# the chunks, and return the HTML file. The files live until the calling test ends.
render_web_book <- function(tab, chunk_lines, env = parent.frame()) {
  d <- withr::local_tempdir("chef-web-", .local_envir = env)
  saveRDS(tab, file.path(d, "tab.rds"))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "# Results", "",
    "Before the table: Table \\@ref(tab:crossings) lists the crossings.", "",
    chunk_lines, "",
    "After the table: Table \\@ref(tab:crossings) again."
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = bookdown::gitbook(), quiet = TRUE, envir = new.env(),
    output_dir = "_out"
  ))
}

# Knit a plain R Markdown page on Bootstrap 5 (rmarkdown::html_document with bslib's version 5
# theme, the framework of a pkgdown site and a bslib Shiny app) whose chunks are `chunk_lines`, with
# `tab` saved as tab.rds beside it, print it with Chrome, and return the PDF. Bootstrap 5 sets
# `table { caption-side: bottom; }` and gives a bare table no width (#60, #62). The files live
# until the calling test ends.
render_bs5_page <- function(tab, chunk_lines, env = parent.frame()) {
  d <- withr::local_tempdir("chef-bs5-", .local_envir = env)
  saveRDS(tab, file.path(d, "tab.rds"))
  writeLines(c("---", "title: probe", "---", "", chunk_lines), file.path(d, "page.Rmd"))
  html <- withr::with_dir(d, rmarkdown::render(
    "page.Rmd", output_format = rmarkdown::html_document(theme = list(version = 5)),
    quiet = TRUE, envir = new.env()
  ))
  print_pdf(html, file.path(d, "page.pdf"))
}

# The visible text of a rendered output: every page of a PDF, the body of an HTML page.
# Runs of white space, the no-break space included, read as one space.
output_text <- function(f) {
  txt <- if (grepl("\\.pdf$", f)) {
    pdftools::pdf_text(f)
  } else {
    doc <- xml2::read_html(f)
    xml2::xml_remove(xml2::xml_find_all(doc, "//script|//style"))
    xml2::xml_text(xml2::xml_find_first(doc, "//body"))
  }
  gsub("[\\s ]+", " ", paste(txt, collapse = " "), perl = TRUE)
}

# Pages of the PDF that carry part of the table row before them, ported from #1's
# research/table-engine/check_outputs.R. A row is split when words that belong only to
# the last row on one table page (not to the next page's first row, not to the header)
# print on the next page above its first id. On a page with no id the region ends at the
# prose after the table ("After the table"). A count of ids cannot see this: without the
# rule that keeps rows whole, #1's runs lost no id and split 10 rows. `id` names the id column and
# `cols_text` the text columns; the defaults are the PSCIS table's.
# A split is seen only through words of the earlier row that the next row and the header lack,
# printed in the part of the row that moved. rows_split_blind() gives the rows with no such word
# anywhere, whose split can never be seen; data-raw/testdata_fiss.R builds the example table with
# none. A split that moves only words the next row shares still goes unseen (#89).
cols_text_pscis <- c("stream name", "road name", "crossing type desc", "barrier result description",
                     "habitat value desc", "assessment comment")
# The example table's (inst/testdata/fiss_sample_sites.csv), for the data-raw scripts.
id_fiss <- "stream sample site id"
cols_text_fiss <- c("gazetted name", "dominant bed material", "channel pattern", "site comments")
split_tokens <- function(x) {
  t <- unlist(strsplit(tolower(x[!is.na(x)]), "[^a-z0-9]+"))
  unique(t[nchar(t) >= 3])
}
rows_tokens <- function(tab, cols_text) {
  lapply(seq_len(nrow(tab)), function(i) split_tokens(unlist(tab[i, cols_text])))
}
rows_split_blind <- function(tab, cols_text = cols_text_pscis) {
  rt <- rows_tokens(tab, cols_text)
  ht <- split_tokens(names(tab))
  # The last row is followed by no row, so only the header can hide it, as in rows_split().
  nxt <- function(i) if (i < length(rt)) rt[[i + 1L]] else character()
  which(vapply(seq_along(rt), function(i) length(setdiff(rt[[i]], c(nxt(i), ht))) == 0L, TRUE))
}
rows_split <- function(pdf, tab, id = "stream crossing id", cols_text = cols_text_pscis) {
  ids <- as.character(tab[[id]])
  tokens <- split_tokens
  row_tokens <- rows_tokens(tab, cols_text)
  header_tokens <- split_tokens(names(tab))
  margin_pt <- 30 / 25.4 * 72
  words <- pdftools::pdf_data(pdf)
  id_x <- unlist(lapply(words, function(w) w$x[w$text %in% ids]))
  left_col <- min(id_x) + 80   # comments can quote ids; they sit far right of this
  in_col <- function(w) w$text %in% ids & w$x <= left_col
  table_pages <- which(vapply(words, function(w) any(in_col(w)), TRUE))
  q_from <- min(table_pages) + 1
  q_to <- min(max(table_pages) + 1, length(words))
  prev_page <- min(table_pages)
  n <- 0L
  for (q in if (q_from <= q_to) q_from:q_to else integer()) {
    w0 <- words[[prev_page]]
    h0 <- in_col(w0)
    prev_row <- match(w0$text[h0][which.max(w0$y[h0])], ids)
    w <- words[[q]]
    h <- in_col(w)
    first_row <- NA_integer_
    if (any(h)) {
      y1 <- min(w$y[h])
      first_row <- match(w$text[h][which.min(w$y[h])], ids)
    } else {
      after <- w$y[w$text == "After"]
      y1 <- if (length(after)) min(after) else Inf
    }
    only_prev <- setdiff(row_tokens[[prev_row]],
                         c(if (!is.na(first_row)) row_tokens[[first_row]], header_tokens))
    above <- tokens(w$text[w$y > margin_pt & w$y < y1])
    if (any(only_prev %in% above)) n <- n + 1L
    if (q %in% table_pages) prev_page <- q
  }
  n
}

# How many times each crossing id of `tab` prints in the id column of the PDF (a comment can quote
# an id, far right of that column), and the pages that hold one. A row printed twice shows here;
# ids_missing() cannot see it.
ids_printed <- function(pdf, tab, id = "stream crossing id") {
  ids <- as.character(tab[[id]])
  words <- pdftools::pdf_data(pdf)
  left <- min(unlist(lapply(words, function(w) w$x[w$text %in% ids]))) + 80
  in_col <- lapply(words, function(w) w$text[w$text %in% ids & w$x <= left])
  list(n = table(factor(unlist(in_col), levels = ids)), pages = which(lengths(in_col) > 0))
}

# The crossing ids of `tab` that are not words of the PDF.
ids_missing <- function(pdf, tab, id = "stream crossing id") {
  words <- unlist(lapply(pdftools::pdf_data(pdf), `[[`, "text"))
  setdiff(as.character(tab[[id]]), words)
}

# A test that drives a page in headless Chrome through chromote.
skip_without_chromote <- function() {
  skip_without_render()
  skip_if_not_installed("chromote")
  chrome <- tryCatch(chromote::find_chrome(), error = function(e) NULL)
  skip_if(is.null(chrome) || !nzchar(chrome), "Chrome is not available")
}

# Knit `chunk_lines` into one R Markdown page (rmarkdown::html_document, self-contained), with
# `tab` saved beside it as tab.rds, and return the HTML file. The files live until the calling test
# ends.
render_page <- function(tab, chunk_lines, env = parent.frame()) {
  d <- withr::local_tempdir("chef-page-", .local_envir = env)
  saveRDS(tab, file.path(d, "tab.rds"))
  writeLines(c("---", "title: probe", "---", "", chunk_lines), file.path(d, "page.Rmd"))
  withr::with_dir(d, rmarkdown::render(
    "page.Rmd", output_format = rmarkdown::html_document(), quiet = TRUE, envir = new.env()
  ))
}

# Open `html` in headless Chrome, `width` px wide, until the calling test ends. Returns `js()`,
# which evaluates a JavaScript expression in the page and returns its value; `wait()`, which
# polls an expression until it is true or `timeout` seconds pass and returns whether it became
# true; `session`, the chromote session; and `thrown()`, the exceptions the page raised.
local_browser <- function(html, width = 700, env = parent.frame()) {
  vars <- local_chrome_env(env)
  ch <- withr::with_envvar(vars, chromote::Chromote$new(browser = chromote::Chrome$new()))
  withr::defer(ch$close(), envir = env)
  b <- ch$new_session(width = width, height = 900)
  thrown <- character()
  b$Runtime$exceptionThrown(callback_ = function(m) {
    thrown <<- c(thrown, paste(m$exceptionDetails$text, m$exceptionDetails$exception$description))
  })
  b$Runtime$enable()
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", normalizePath(html)), wait_ = FALSE)
  b$wait_for(loaded)
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  wait <- function(expr, timeout = 10) {
    t0 <- Sys.time()
    repeat {
      if (isTRUE(js(expr))) return(TRUE)
      if (difftime(Sys.time(), t0, units = "secs") > timeout) return(FALSE)
      Sys.sleep(0.1)
    }
  }
  list(js = js, wait = wait, session = b, thrown = function() thrown)
}
