crossings <- function() {
  utils::read.csv(test_path("fixtures", "pscis_assessments.csv"), check.names = FALSE)[1:5, c(1:4, 10)]
}

# Knit `text` as bookdown would, with the option bookdown sets to have labels written.
knit_bookdown <- function(text, env = parent.frame()) {
  old <- knitr::opts_knit$get("bookdown.internal.label")
  knitr::opts_knit$set(bookdown.internal.label = TRUE)
  on.exit(knitr::opts_knit$set(bookdown.internal.label = old))
  knitr::knit(text = text, quiet = TRUE, envir = env)
}

# The table's stored parts, as lt keeps them.
part <- function(x, name) unclass(x)[[name]]
align_op <- function(x) Filter(function(o) identical(o$type, "align"), part(x, "ops"))

test_that("the arguments are the data, the caption, chef's four settings, then lt()'s", {
  expect_identical(
    names(formals(chf_lt)),
    c("dat", "caption_text", "cols_freeze_left", "page_length", "col_align", "font_size", "...")
  )
})

test_that("by default the table filters every column, pages, downloads CSV and keeps the numbers as given", {
  x <- chf_lt(crossings())
  expect_s3_class(x, c("chf_lt", "lt_tbl"), exact = TRUE)
  i <- part(x, "interactive")
  expect_identical(i$filter$default$type, "auto")
  # Inf is written 0, lt's "every row on one page"; the start comes first.
  expect_equal(as.numeric(i$pager), c(10, 5, 25, 50, 0))
  expect_identical(unclass(i$download$formats), "csv")
  expect_false(part(x, "auto_format"))
  expect_false(part(x, "auto_label"))
  # No table-wide search box, as chf_dt() had none.
  expect_false(i$search)
  # Every column centred.
  a <- align_op(x)
  expect_length(a, 1)
  expect_identical(unclass(a[[1]]$columns), names(crossings()))
  expect_identical(a[[1]]$align, "center")
  # The first three columns frozen, through the attribute chef's script reads.
  expect_identical(part(x, "wrap")[["data-chf-freeze"]], 3L)
  expect_null(part(x, "header"))
})

test_that("cols_freeze_left, page_length and col_align reach the table", {
  x <- chf_lt(crossings(), cols_freeze_left = 1, page_length = 25, col_align = "right")
  expect_identical(part(x, "wrap")[["data-chf-freeze"]], 1L)
  expect_equal(as.numeric(part(x, "interactive")$pager), c(25, 5, 10, 50, 0))
  expect_identical(align_op(x)[[1]]$align, "right")
  # A start the menu does not offer is added to it.
  expect_equal(as.numeric(part(chf_lt(crossings(), page_length = 20), "interactive")$pager),
               c(20, 5, 10, 25, 50, 0))
  # Nothing frozen: the script still runs, for the colour behind the table, and freezes no column.
  expect_identical(part(chf_lt(crossings(), cols_freeze_left = 0), "wrap")[["data-chf-freeze"]], 0L)
})

test_that("settings that are not a count, a page length or an alignment are refused", {
  for (bad in list(-1, 1.5, NA, "3", c(1, 2), NULL)) {
    expect_error(chf_lt(crossings(), cols_freeze_left = bad), "cols_freeze_left", info = deparse(bad))
  }
  for (bad in list(0, -5, 2.5, NA, Inf, "10", NULL)) {
    expect_error(chf_lt(crossings(), page_length = bad), "page_length", info = deparse(bad))
  }
  # DT's class names are not lt's words.
  for (bad in list("dt-center", "middle", NA, c("left", "right"), NULL)) {
    expect_error(chf_lt(crossings(), col_align = bad), "col_align", info = deparse(bad))
  }
  expect_error(chf_lt(as.list(crossings())), "data frame")
})

test_that("the type size is chf_font()'s unless font_size is given", {
  rule <- function(...) grep("td, th", part(chf_lt(crossings(), ...), "rules"), value = TRUE, fixed = TRUE)
  withr::local_options(chef.font_web = NULL)
  expect_identical(rule(), "  td, th { font-size: 11px; }")
  withr::local_options(chef.font_web = 12)
  expect_identical(rule(), "  td, th { font-size: 12px; }")
  expect_identical(rule(font_size = 10.5), "  td, th { font-size: 10.5px; }")
  expect_identical(rule(font_size = " 0.8em "), "  td, th { font-size: 0.8em; }")
})

test_that("a fractional size is written the same whatever OutDec and digits say", {
  withr::local_options(OutDec = ",", digits = 1)
  expect_identical(grep("td, th", part(chf_lt(crossings(), font_size = 12.75), "rules"), value = TRUE,
                        fixed = TRUE), "  td, th { font-size: 12.75px; }")
})

test_that("a type size that is not one number or one CSS length is refused", {
  for (bad in list(NULL, NA, NA_real_, NA_character_, "", c(9, 11), TRUE, Inf, -1,
                   "11px; color: red", "11\"px", list(11))) {
    expect_error(chf_lt(crossings(), font_size = bad), "font_size", info = deparse(bad))
  }
})

# lt writes its spec with xfun::tojson(), which follows OutDec before xfun 0.63.
test_that("the table's spec is written the same whatever OutDec says, and with numbers whatever scipen says", {
  tab <- data.frame(fractional = c(1.25, 10.5), whole = c(150000, 250000),
                    day = as.Date(c("2020-01-01", "2021-06-30")))
  spec <- function() xfun::tojson(lt::lt_spec(chf_lt(tab)))
  point <- spec()
  expect_match(point, "1.25", fixed = TRUE)
  withr::local_options(OutDec = ",")
  expect_identical(spec(), point)
  # A negative scipen writes e-notation, which JSON and the browser read as the same number.
  withr::local_options(scipen = -5)
  nums <- regmatches(spec(), regexpr('"fractional": \\[[^]]*\\]', spec()))
  vals <- strsplit(sub('^"fractional": \\[(.*)\\]$', "\\1", nums), ", ")[[1]]
  expect_true(all(grepl("^-?[0-9]+(\\.[0-9]+)?(e[+-][0-9]+)?$", vals)), info = nums)
  expect_identical(as.numeric(vals), c(1.25, 10.5))
})

test_that("the cells chef's script marks are sticky at the offsets it sets, and nothing else is", {
  r <- part(chf_lt(crossings(), cols_freeze_left = 2), "rules")
  expect_true(any(grepl("&.chf-frozen .chf-frz, &.chf-frozen .chf-frz-g { position: sticky !important;",
                        r, fixed = TRUE)))
  expect_true(any(grepl('&.chf-frozen .chf-frz[data-chf-col="1"] { left: var(--chf-left-1, 0px); }', r, fixed = TRUE)))
  expect_true(any(grepl('&.chf-frozen .chf-frz[data-chf-col="2"] { left: var(--chf-left-2, 0px); }', r, fixed = TRUE)))
  expect_false(any(grepl('data-chf-col="3"', r, fixed = TRUE)))
  # Every freeze rule waits for the class chef's script adds once it has marked the cells and set
  # the offsets, so a page without the script freezes nothing.
  freeze <- grep("chf-frz|data-chf-col", r, value = TRUE)
  sels <- trimws(unlist(strsplit(sub("\\{.*$", "", freeze), ",")))
  expect_true(all(startsWith(sels, "&.chf-frozen ") | startsWith(sels, "&:where(.chf-frozen) ")),
              info = paste(sels, collapse = " | "))
  expect_false(any(grepl("data-chf-col", part(chf_lt(crossings(), cols_freeze_left = 0), "rules"), fixed = TRUE)))
})

test_that("the table looks as chf_dt()'s did: bold labels, ruled cells, shaded rows, a highlighted row", {
  r <- part(chf_lt(crossings()), "rules")
  expect_true(any(grepl("thead tr:last-child th { font-weight: bold; }", r, fixed = TRUE)))
  expect_true(any(grepl("&.chf-frozen tbody tr td { border-right: 1px solid", r, fixed = TRUE)))
  # The shades are in chef's stylesheet, with no specificity, so a page's row colours win.
  css <- readLines(system.file("chf_lt", "chf_lt.css", package = "chef"))
  expect_true(any(grepl(":where(.lt-wrap.chf-frozen > table > tbody > tr:nth-child(odd))", css, fixed = TRUE)))
  expect_true(any(grepl(":where(.lt-wrap.chf-frozen > table > tbody > tr:hover)", css, fixed = TRUE)))
  expect_false(any(grepl("nth-child(odd)", r, fixed = TRUE)))
  expect_false(any(grepl(":hover", r, fixed = TRUE)))
})

test_that("arguments in ... reach lt::lt(), and auto_format can be turned back on", {
  # lt stores auto_format only when it is off.
  expect_null(part(chf_lt(crossings(), auto_format = TRUE), "auto_format"))
  expect_false(is.null(part(chf_lt(crossings(), show_types = TRUE), "types")))
  expect_null(part(chf_lt(crossings(), auto_label = TRUE), "auto_label"))
})

# lt::lt() takes `...` and drops a name it does not know without a word, so an argument meant for
# DT would vanish.
test_that("an argument lt::lt() does not take is refused, naming it", {
  expect_error(chf_lt(crossings(), escape = FALSE), "escape")
  expect_error(chf_lt(crossings(), escape = FALSE), "lt_html")
  expect_error(chf_lt(crossings(), colnames = "a", options = list()), "colnames.*options")
  expect_error(chf_lt(crossings(), , , , , , TRUE), "named")
})

test_that("with no caption_text the table has no title and no caption", {
  x <- chf_lt(crossings())
  expect_null(part(x, "header"))
  expect_null(attr(x, "chf_caption"))
  expect_identical(chf_lt(crossings(), caption_text = NULL), x)
})

test_that("outside a knit caption_text becomes lt's title, read as HTML", {
  x <- chf_lt(crossings(), caption_text = "Crossings on <i>Bear Creek</i>.")
  expect_identical(part(x, "header"), list(title = I("Crossings on <i>Bear Creek</i>.")))
  expect_null(attr(x, "chf_caption"))
})

test_that("in a plain knit, which bookdown does not number, caption_text is lt's title", {
  md <- knitr::knit(text = c(
    "```{r sites, echo = FALSE, results = 'asis'}",
    "x <- chf_lt(crossings(), caption_text = 'Sites.')",
    "cat('title:', unclass(x)$header$title, '\\n')",
    "cat('chef caption:', is.null(attr(x, 'chf_caption')), '\\n')",
    "```"
  ), quiet = TRUE, envir = environment())
  expect_match(md, "title: Sites.", fixed = TRUE)
  expect_match(md, "chef caption: TRUE", fixed = TRUE)
})

test_that("in a bookdown knit a chunk label bookdown cannot read is refused, naming the chunk", {
  expect_error(knit_bookdown(c(
    "```{r my_table, echo = FALSE, error = FALSE}",
    "x <- chf_lt(crossings(), caption_text = 'Sites.')",
    "```"
  )), "Rename the chunk")
})

test_that("in a Quarto knit caption_text stops, as chf_caption() does", {
  old <- knitr::opts_knit$get("quarto.version")
  knitr::opts_knit$set(quarto.version = numeric_version("1.8.25"))
  withr::defer(knitr::opts_knit$set(quarto.version = old))
  expect_error(knitr::knit(text = c(
    "```{r sites, echo = FALSE, error = FALSE}",
    "x <- chf_lt(crossings(), caption_text = 'Sites.')",
    "```"
  ), quiet = TRUE, envir = environment()), "tbl-cap")
})

test_that("in a bookdown knit the caption is written before the table, numbered by the chunk's label", {
  md <- knit_bookdown(c(
    "```{r sites, echo = FALSE}",
    "chf_lt(crossings(), caption_text = 'Sites.')",
    "```"
  ))
  expect_match(md, "<caption>(#tab:sites)Sites.</caption>", fixed = TRUE)
  # Kept from pandoc, so the caption's text is not read as Markdown.
  expect_match(md, "<!--html_preserve--><table", fixed = TRUE)
  # Before lt's table, and not also as lt's title.
  expect_lt(regexpr("(#tab:sites)", md, fixed = TRUE), regexpr("lt-wrap", md, fixed = TRUE))
  expect_length(gregexpr("Sites.", md, fixed = TRUE)[[1]], 1)
})

test_that("caption_text must be one string", {
  for (bad in list(NA_character_, c("a", "b"), 1)) {
    expect_error(chf_lt(crossings(), caption_text = bad), "caption_text", info = deparse(bad))
  }
})

# On the printed output, where knitr files it under the chunk, so a cached chunk keeps it.
test_that("printed in a knit, every table brings chef's script, frozen columns or none", {
  deps <- function(x) {
    # lt marks its assets written in knitr's options, which outside a knit nothing resets: left
    # set, the next document in this session would get no lt assets.
    old <- knitr::opts_knit$get()
    withr::defer(knitr::opts_knit$restore(old))
    out <- knitr::knit_print(x)
    vapply(attr(out, "knit_meta"), function(d) if (is.null(d$name)) "" else d$name, "")
  }
  expect_true("chf_lt" %in% deps(chf_lt(crossings())))
  expect_true("chf_lt" %in% deps(chf_lt(crossings(), cols_freeze_left = 0)))
})

test_that("an lt verb piped onto the table keeps it chef's", {
  x <- lt::lt_html(chf_lt(data.frame(link = "<a href='x'>x</a>")), ~ link)
  expect_s3_class(x, "chf_lt")
})

# The SVG icon URLs written `url("data:image/svg+xml,...")` in the CSS of `x`, and what each
# one holds between the comma and the closing quote.
icon_urls <- function(x) {
  stringi::stri_extract_all_regex(
    x, "url\\(\"data:image/svg\\+xml,[^\"\\\\]*(?:\\\\.[^\"\\\\]*)*\"\\)", omit_no_match = TRUE
  )[[1]]
}
icon_body <- function(u) substring(u, nchar("url(\"data:image/svg+xml,") + 1, nchar(u) - 2)

# Start as a new document would, with none of lt's "already written" marks an earlier print left
# in knitr's options, and put the options back when the test ends.
local_fresh_knit <- function(env = parent.frame()) {
  old <- knitr::opts_knit$get()
  withr::defer(knitr::opts_knit$restore(old), envir = env)
  knitr::opts_knit$restore()
}

# pandoc's self-contained step reads a raw `<svg>` as HTML and rewrites its quotes (#111).
test_that("printed in a knit, lt's icon URLs are percent-encoded and hold the SVG lt wrote", {
  css <- system.file("www", "lt-interactive.css", package = "lt", mustWork = TRUE)
  # As the browser reads lt's CSS string, its `\"` is a quote.
  svg <- gsub("\\\"", "\"", icon_body(icon_urls(
    paste(readLines(css, warn = FALSE), collapse = "\n")
  )), fixed = TRUE)
  expect_length(svg, 5)
  for (bare_first in c(FALSE, TRUE)) {
    local_fresh_knit()
    # A bare lt table prints no interactive stylesheet, so chef's table still writes it.
    if (bare_first) knitr::knit_print(lt::lt(crossings()))
    out <- knitr::knit_print(chf_lt(crossings()))
    info <- paste("bare lt table first:", bare_first)
    body <- icon_body(icon_urls(out))
    expect_length(body, 5)
    expect_no_match(body, "<", fixed = TRUE, info = info)
    expect_identical(utils::URLdecode(body), svg, info = info)
    for (s in utils::URLdecode(body)) expect_no_error(xml2::read_xml(s))
    expect_s3_class(out, c("knit_asis", "html"), exact = TRUE)
    expect_true("chf_lt" %in% vapply(attr(out, "knit_meta"),
                                     function(d) if (is.null(d$name)) "" else d$name, ""),
                info = info)
  }
})

test_that("a second table in a knit, which carries no stylesheet, prints as before", {
  local_fresh_knit()
  first <- knitr::knit_print(chf_lt(crossings()))
  second <- knitr::knit_print(chf_lt(crossings()))
  expect_length(icon_urls(first), 5)
  expect_length(icon_urls(second), 0)
  # Still the table: lt's script holds its spec, and builds the box in the browser.
  expect_false(is.na(second))
  expect_match(second, "data-chf-freeze", fixed = TRUE)
})

test_that("an icon URL with a raw < is encoded whole, and one without is left alone", {
  raw <- paste0(
    "url(\"data:image/svg+xml,<svg a=\\\"1\\\" b='2' fill=\\\"%23fff\\\" c=\\\"%2f\\\" ",
    "d=\\\"#abc\\\" e=\\\"50%\\\"></svg>\")"
  )
  encoded <- paste0(
    "url(\"data:image/svg+xml,%3Csvg a=%221%22 b='2' fill=%22%23fff%22 c=%22%2f%22 ",
    "d=%22%23abc%22 e=%2250%25%22%3E%3C/svg%3E\")"
  )
  done <- "url(\"data:image/svg+xml,%3Csvg fill=%22#fff%22%3E%3C/svg%3E\")"
  css <- function(a, b) paste0("<style>a { mask: ", a, "; } b { background: ", b, "; }</style>")
  expect_identical(chf_lt_icons(css(raw, done)), css(encoded, done))
  # The same URL twice, and nothing to encode.
  expect_identical(chf_lt_icons(css(raw, raw)), css(encoded, encoded))
  expect_identical(chf_lt_icons(css(done, done)), css(done, done))
  expect_identical(chf_lt_icons("<p>no icons</p>"), "<p>no icons</p>")
  # A long URL, two million characters and ten thousand escaped quotes, does not run the
  # regular expression out of stack.
  long <- paste0("url(\"data:image/svg+xml,<svg>", strrep("a", 2e6), strrep("\\\"", 1e4),
                 "</svg>\")")
  expect_no_match(chf_lt_icons(long), "<", fixed = TRUE)
})

# Whether each icon a chf_lt() table draws in the browser loads as an image. A computed
# `url(...)` reads the same whether its SVG loads or not, so each is loaded to find out.
icons_load_js <- paste0(
  "Promise.all([['input.lti-search', 'backgroundImage'], ['button.lti-download', 'backgroundImage'],",
  "  ['button.lti-funnel:not(.lti-off)', 'maskImage']].map(function(p) {",
  "  var e = document.querySelector('.lt-wrap ' + p[0]);",
  "  if (!e) return {icon: p[0], url: false, loads: false};",
  "  var m = /url\\(\"((?:[^\"\\\\]|\\\\.)*)\"\\)/.exec(window.getComputedStyle(e)[p[1]]);",
  "  if (!m) return {icon: p[0], url: false, loads: false};",
  "  return new Promise(function(done) {",
  "    var i = new Image();",
  "    i.onload = function() { done({icon: p[0], url: true, loads: true}); };",
  "    i.onerror = function() { done({icon: p[0], url: true, loads: false}); };",
  "    i.src = m[1].replace(/\\\\\"/g, '\"');",
  "  });",
  "}))"
)

test_that("a self-contained page draws the table's icons, as a page that is not does", {
  skip_without_chromote()
  tab <- data.frame(a = 1:30, b = "x")
  for (self_contained in c(TRUE, FALSE)) {
    html <- render_page(tab, c("```{r a, echo = FALSE}", "chef::chf_lt(readRDS('tab.rds'))", "```"),
                        self_contained = self_contained)
    b <- local_browser(html)
    info <- paste("self_contained =", self_contained)
    expect_true(b$wait("!!document.querySelector('.lt-wrap button.lti-funnel')"), info = info)
    icons <- b$session$Runtime$evaluate(icons_load_js, awaitPromise = TRUE, returnByValue = TRUE)
    icons <- icons$result$value
    expect_length(icons, 3)
    # In the broken page the browser computes no URL at all, so both are asserted.
    for (i in icons) {
      expect_true(i$url, info = paste(info, i$icon, "has a url()"))
      expect_true(i$loads, info = paste(info, i$icon, "loads"))
    }
  }
})

test_that("in a web book a chf_lt() caption is numbered, both cross-references resolve, and the script is linked once", {
  skip_without_render()
  html <- render_web_book(crossings(), c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds'), caption_text = \"PSCIS stream crossing assessments, 'as found'.\")",
    "```", "",
    "```{r second, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds'), cols_freeze_left = 1)",
    "```"
  ))
  txt <- output_text(html)
  # The quotes as written: pandoc did not read the caption as Markdown and curl them.
  expect_match(txt, "Table 1.1: PSCIS stream crossing assessments, 'as found'.", fixed = TRUE)
  expect_match(txt, "Before the table: Table 1.1 lists", fixed = TRUE)
  expect_match(txt, "After the table: Table 1.1 again", fixed = TRUE)
  expect_no_match(txt, "??", fixed = TRUE)
  expect_no_match(txt, "(#tab:", fixed = TRUE)
  page <- paste(readLines(html, warn = FALSE), collapse = "\n")
  expect_match(page, "lt-wrap", fixed = TRUE)
  expect_match(page, "data-chf-freeze", fixed = TRUE)
  # Linked once in the head for both tables.
  expect_length(gregexpr("chf_lt.js", page, fixed = TRUE)[[1]], 1)
  expect_length(gregexpr("PSCIS stream crossing assessments", page, fixed = TRUE)[[1]], 1)
})

# The frozen columns as a reader meets them: a real knit, opened in Chrome 700 px wide, so the
# 13-column table scrolls sideways inside its box.
# Left edges, relative to the box, of the first k column-label cells, of the first k cells and
# the first free cell of the first body row, and the box's scroll state.
edges_js <- function(k) {
  sprintf(paste0(
    "(function() { var k = %d, w = document.querySelector('.lt-wrap[data-chf-freeze]');",
    "  var t = w.querySelector('.lt-table'), hr = t.tHead.rows;",
    # Data cells only: a row group's cells are <th>, and in rowspan mode open some rows.
    "  var h = {cells: Array.from(hr[hr.length - 1].cells).filter(function(c) { return !c.classList.contains('lt-row-group'); })};",
    "  var td = function(x) { return Array.from(x.cells).filter(function(c) { return c.tagName === 'TD'; }); };",
    "  var r = {cells: td(Array.from(t.tBodies[0].rows).find(function(x) { return td(x).length > k; }))};",
    "  var x0 = w.getBoundingClientRect().left, L = function(e) { return e.getBoundingClientRect().left - x0; };",
    "  var R = function(e) { return e.getBoundingClientRect().right - x0; };",
    # lead: where the first frozen data column sticks, after a frozen group column or at 0.
    "  var g = w.querySelector('thead tr:last-child th.chf-frz-g');",
    "  var o = {head: [], body: [], gaps: [], free: L(r.cells[k]), first: r.cells[0].textContent, lead: g ? R(g) : 0,",
    "    scrolls: w.scrollWidth > w.clientWidth, width0: h.cells[0].getBoundingClientRect().width};",
    "  for (var j = 0; j < k; j++) { o.head.push(L(h.cells[j])); o.body.push(L(r.cells[j])); }",
    "  for (var j = 1; j < k; j++) o.gaps.push(L(r.cells[j]) - R(r.cells[j - 1]));",
    "  return o; })()"
  ), k)
}

# Whether each frozen column's offset on the box equals where the column starts, measured on the
# column-label row while the box is scrolled to its left edge, where nothing is stuck. chef's script
# sets the offsets after lt's layout settles (fonts, filter controls), so a test waits on this.
settled_js <- function(k) {
  sprintf(paste0(
    "(function() { var k = %d, w = document.querySelector('.lt-wrap[data-chf-freeze]');",
    "  if (!w || w.scrollLeft !== 0) return false; var t = w.querySelector('.lt-table');",
    # From the label row's first cell when a group column is frozen too, else the first data column.
    # Columns on show only: one hidden through lt's column menu is no column.
    "  var hr = t.tHead.rows, all = Array.from(hr[hr.length - 1].cells).filter(function(c) {",
    "    return c.getClientRects().length; }), h = all.filter(function(c) {",
    "    return !c.classList.contains('lt-row-group'); });",
    "  var x0 = (w.querySelector('thead tr:last-child th.chf-frz-g') ? all[0] : h[0]).getBoundingClientRect().left;",
    # The columns actually frozen: of the k, as many as fit in half the box, and at least one.
    "  var n = Math.min(k, w.querySelectorAll('thead tr:last-child .chf-frz').length); if (!n) return false;",
    "  for (var j = 0; j < n; j++) { var v = parseFloat(w.style.getPropertyValue('--chf-left-' + (j + 1)));",
    "    if (!(Math.abs(v - (h[j].getBoundingClientRect().left - x0)) < 1)) return false; }",
    "  return true; })()"
  ), k)
}

# Whether, with the box scrolled, the frozen body cells sit under their header cells, the first
# at the box's left edge (or against a frozen group column) and each flush against the one before.
stuck_js <- function(k) {
  sprintf(paste0(
    "(function() { var o = %s; if (!(Math.abs(o.body[0] - o.lead) < 1)) return false;",
    "  for (var j = 0; j < o.body.length; j++) if (Math.abs(o.body[j] - o.head[j]) >= 1) return false;",
    "  return o.gaps.every(function(g) { return Math.abs(g) < 1; }); })()"
  ), edges_js(k))
}

# `group`: "rowspan" groups the rows by a column of short labels, which lt draws as a column of
# rowspan cells at the left; "separator" by a column of labels over 20 characters, which it draws
# as a row across the table above each group.
frozen_page <- function(k, group = "none", env = parent.frame()) {
  tab <- read_pscis()[1:40, ]
  tab$grp <- if (group == "rowspan") {
    substr(tab[["crossing type desc"]], 1, 4)
  } else {
    paste(tab[["crossing type desc"]], "crossings")
  }
  call <- sprintf("chef::chf_lt(readRDS('tab.rds'), cols_freeze_left = %d)", k)
  if (group != "none") call <- paste(call, "|> lt::lt_group(~ grp)")
  # A grand summary row, which lt draws in <tfoot>: its cells freeze with their columns.
  if (group == "summary") call <- paste(call, "|> lt::lt_summary(function(x) if (is.numeric(x)) sum(x, na.rm = TRUE) else NA)")
  render_page(tab, c("```{r crossings, echo = FALSE}", call, "```"), env = env)
}

test_that("frozen columns stay put when the box scrolls, after paging, and after a column is dragged wider", {
  skip_without_chromote()
  cases <- list(list(k = 1, group = "none"), list(k = 3, group = "none"),
                list(k = 2, group = "rowspan"), list(k = 2, group = "separator"),
                list(k = 2, group = "summary"))
  for (cs in cases) {
    k <- cs$k
    b <- local_browser(frozen_page(k, cs$group))
    expect_true(b$wait(settled_js(k)), info = paste("k =", k, cs$group))
    e0 <- b$js(edges_js(k))
    expect_true(e0$scrolls, info = paste("k =", k, cs$group))
    b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
    b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft > 0")
    e1 <- b$js(edges_js(k))
    # The free column moved with the scroll; the frozen ones, header and body, did not.
    expect_lt(e1$free - e0$free, -100)
    if (cs$group == "rowspan") {
      expect_true(b$js(paste0(
        "(function() { var w = document.querySelector('.lt-wrap[data-chf-freeze]');",
        "  var g = w.querySelector('thead tr:last-child th.lt-row-group');",
        "  return g.classList.contains('chf-frz-g') &&",
        "    Math.abs(g.getBoundingClientRect().left - w.getBoundingClientRect().left) < 1; })()"
      )), info = "the group column stays at the left edge")
    }
    expect_equal(unlist(e1$head), unlist(e0$head), tolerance = 0, info = paste("k =", k, cs$group))
    expect_true(all(abs(unlist(e1$body) - unlist(e0$body)) < 1), info = paste("k =", k, cs$group))
    if (k > 1) expect_true(all(abs(unlist(e1$gaps)) < 1), info = paste(unlist(e1$gaps), collapse = " "))
    if (cs$group == "summary") {
      # The grand summary row's first k cells sit under their frozen header cells.
      expect_true(b$js(sprintf(paste0(
        "(function() { var k = %d, w = document.querySelector('.lt-wrap[data-chf-freeze]');",
        "  var t = w.querySelector('.lt-table'), hr = t.tHead.rows, h = hr[hr.length - 1].cells;",
        "  var s = t.tFoot.querySelector('tr.lt-summary'); if (!s) return false;",
        "  for (var j = 0; j < k; j++) if (Math.abs(s.cells[j].getBoundingClientRect().left -",
        "    h[j].getBoundingClientRect().left) >= 1) return false;",
        "  return true; })()"
      ), k)), info = "the summary row under its frozen columns")
    }

    # Page 2: lt draws a new body, which takes the rules as the first did.
    b$js("document.querySelector('.lti-pager button[aria-label=Next]').click()")
    expect_true(b$wait(sprintf(
      "document.querySelector('.lt-wrap[data-chf-freeze] tbody tr').cells[0].textContent !== '%s'", e0$first
    )))
    # Its rows can change the column widths, so the frozen cells are checked against their own
    # header cells and each other, still scrolled 300 px: stuck flush from the box's left edge.
    expect_true(b$wait(stuck_js(k)), info = paste("page 2, k =", k, cs$group))

    if (k > 1) {
      # A reader drags the first column's resize handle 80 px wider.
      b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 0")
      h <- b$js(paste0(
        "(function() { var hr = document.querySelector('.lt-wrap[data-chf-freeze] .lt-table').tHead.rows;",
        "  var c = Array.from(hr[hr.length - 1].cells).find(function(x) { return !x.classList.contains('lt-row-group'); });",
        "  var g = c.querySelector('.lti-resizer').getBoundingClientRect();",
        "  return {x: g.left + g.width / 2, y: g.top + g.height / 2}; })()"
      ))
      mouse <- function(type, x) {
        b$session$Input$dispatchMouseEvent(type = type, x = x, y = h$y, button = "left", clickCount = 1L)
      }
      mouse("mousePressed", h$x)
      for (dx in seq(10, 80, by = 10)) mouse("mouseMoved", h$x + dx)
      mouse("mouseReleased", h$x + 80)
      # The offsets follow the new width.
      expect_true(b$wait(settled_js(k)), info = "after the drag")
      b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
      b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft > 0")
      e3 <- b$js(edges_js(k))
      expect_gt(e3$width0 - e0$width0, 40)
      expect_true(all(abs(unlist(e3$gaps)) < 1), info = paste(unlist(e3$gaps), collapse = " "))
    }
    expect_identical(b$thrown(), character(), info = paste("k =", k, cs$group))
  }
})

# lt's own page, as the console viewer shows it: lt's assets, not chef's script. The rules travel
# with the table, so without the class the script adds they must freeze nothing, and above all not
# stack every frozen column at 0 px.
test_that("without chef's script the table freezes nothing, and no column covers another", {
  skip_without_chromote()
  d <- withr::local_tempdir("chef-noscript-")
  page <- file.path(d, "page.html")
  writeLines(format(chf_lt(read_pscis()[1:40, ], cols_freeze_left = 3), fragment = FALSE), page)
  b <- local_browser(page)
  expect_true(b$wait("!!document.querySelector('.lt-wrap[data-chf-freeze] tbody tr')"))
  expect_false(b$js("document.querySelector('.lt-wrap[data-chf-freeze]').classList.contains('chf-frozen')"))
  e0 <- b$js(edges_js(3))
  expect_true(e0$scrolls)
  b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
  b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft > 0")
  scrolled <- b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft")
  e1 <- b$js(edges_js(3))
  # Every column scrolled, the first three with the rest, still side by side. Each by the whole
  # scroll, not a set distance: how far the box can scroll follows the font and lt's page padding.
  expect_gt(scrolled, 20)
  expect_true(all(abs(unlist(e1$body) - unlist(e0$body) + scrolled) < 1),
              info = paste(scrolled, "scrolled; cells at", paste(unlist(e1$body), collapse = " ")))
  expect_true(all(abs(unlist(e1$gaps)) < 1), info = paste(unlist(e1$gaps), collapse = " "))
})

# Whether every body cell of frozen column `col` shows the colour the reader would see there
# without chef: the same cell of an unfrozen copy of the table on the same page (`twin_chunk()`),
# read as the first opaque background from that cell up, or the browser's own page colour
# (`Canvas`, which follows the page's colour scheme) where none is. The copy freezes no column
# (`data-chf-freeze="0"`), so its rows show the page's and chef's row colours with nothing frozen.
same_bg_js <- function(col = 1) {
  sprintf(paste0(
    "(function() { var col = %d, w = document.querySelector('.lt-wrap[data-chf-freeze]');",
    "  var twin = document.querySelector('.lt-wrap[data-chf-freeze=\"0\"]');",
    "  if (!w || !twin || !w.classList.contains('chf-frozen')) return false;",
    "  var bg = function(e) { var start = e;",
    "    for (; e && e.nodeType === 1; e = e.parentElement) { var c = getComputedStyle(e).backgroundColor;",
    "      if (c !== 'transparent' && !/^rgba\\(.*, 0\\)$/.test(c)) return c; }",
    "    var p = document.createElement('div'); p.style.backgroundColor = 'Canvas'; start.appendChild(p);",
    "    var v = getComputedStyle(p).backgroundColor; p.remove(); return v; };",
    "  var rows = w.querySelector('.lt-table').tBodies[0].rows, trows = twin.querySelector('.lt-table').tBodies[0].rows;",
    "  if (!rows.length || rows.length !== trows.length) return false;",
    "  for (var i = 0; i < rows.length; i++) {",
    "    var got = getComputedStyle(rows[i].cells[col - 1]).backgroundColor, want = bg(trows[i].cells[col - 1]);",
    "    if (got !== want) { window.chfMismatch = i + ': ' + got + ' vs ' + want; return false; } }",
    "  return true; })()"
  ), col)
}

# The chunk lines for a frozen table and its unfrozen copy, `pipe` piped onto both.
twin_chunk <- function(pipe = "") {
  c("```{r crossings, echo = FALSE}",
    paste0("chef::chf_lt(readRDS('tab.rds'), caption_text = 'PSCIS stream crossing assessments.')", pipe),
    "```", "",
    "```{r twin, echo = FALSE}",
    paste0("chef::chf_lt(readRDS('tab.rds'), cols_freeze_left = 0)", pipe),
    "```")
}

# A frozen cell hides what scrolls under it with its own background, which must be what lies
# behind it, not a fixed white: under gitbook's night theme a white frozen column carried light
# text, about 1.8:1. Measured on the web book, the table's home, with the theme switched after the
# table is drawn.
test_that("in the web book's night theme the frozen cells take the page's colour, and follow the switch", {
  skip_without_chromote()
  html <- render_web_book(read_pscis()[1:40, ], twin_chunk())
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  expect_true(b$wait(same_bg_js()), info = "day theme")
  # gitbook's night theme is the class color-theme-2 on .book.
  b$js("document.querySelector('.book').classList.add('font-family-1', 'color-theme-2')")
  dark <- "getComputedStyle(document.querySelector('.book .book-body')).backgroundColor"
  expect_false(identical(b$js(dark), "rgb(255, 255, 255)"))
  expect_true(b$wait(same_bg_js()), info = "night theme")
  expect_identical(b$thrown(), character())
})

test_that("a colour lt gives a frozen cell stays, and a theme switched by any attribute is followed", {
  skip_without_chromote()
  html <- render_page(read_pscis()[1:40, ], c(
    "```{css, echo = FALSE}",
    "html[data-bs-theme=dark] body { background: rgb(20, 20, 20); color: rgb(222, 226, 230); }",
    # The switch eases the colour, so the colour read at the switch is not the colour that stays.
    "body { transition: background-color 0.4s; }",
    "```", "",
    twin_chunk(" |> lt::lt_color(columns = 'stream crossing id', palette = c('#2166ac', '#b2182b'))")
  ))
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  # lt writes the colour on the cell; the frozen cell keeps it, also after the script runs again
  # (a resize, a redraw).
  own <- paste0(
    "(function() { var c = document.querySelector('.lt-wrap[data-chf-freeze] tbody tr').cells[0];",
    "  return c.style.backgroundColor !== '' && getComputedStyle(c).backgroundColor === c.style.backgroundColor; })()"
  )
  expect_true(b$wait(own))
  b$js("document.querySelector('.lti-pager button[aria-label=Next]').click()")
  Sys.sleep(0.5)
  expect_true(b$wait(own), info = "after a redraw")
  # A theme switched through `data-bs-theme`, as bslib's dark mode and pkgdown's switch do.
  b$js("document.documentElement.setAttribute('data-bs-theme', 'dark')")
  expect_true(b$wait(paste0(
    "getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze]')).getPropertyValue('--chf-bg').trim()",
    " === 'rgb(20, 20, 20)'"
  )))
  # Column 2, which lt has not coloured.
  expect_true(b$wait(same_bg_js(2)))
  expect_identical(b$thrown(), character())
})

test_that("a page's stripes and cell colours show in the frozen columns, and a dark scheme with no colour set", {
  skip_without_chromote()
  html <- render_page(read_pscis()[1:40, ], c(
    "```{css, echo = FALSE}",
    "tr:nth-child(even) { background: rgb(230, 230, 250); }",
    "tbody tr:nth-child(3) td:nth-child(2) { background: rgb(0, 128, 0); }",
    "```", "",
    twin_chunk()
  ))
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  for (col in 1:3) expect_true(b$wait(same_bg_js(col)), info = paste("column", col))
  # The page's own stripe, on even rows, shows in the frozen cells: chef's row colour does not
  # outrank it (read absolutely, not against a copy chef also colours).
  expect_identical(b$js(paste0(
    "(function() { var r = document.querySelector('.lt-wrap[data-chf-freeze] tbody').rows;",
    "  return [1, 3, 5].map(function(i) { return getComputedStyle(r[i].cells[0]).backgroundColor; }); })()"
  )), as.list(rep("rgb(230, 230, 250)", 3)))
  expect_identical(b$js(paste0(
    "getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze] tbody').rows[2].cells[1]).backgroundColor"
  )), "rgb(0, 128, 0)")

  # A page that colours every row dark: its colour wins over chef's shades, odd rows included.
  html <- render_page(read_pscis()[1:40, ], c(
    "```{css, echo = FALSE}",
    "tbody tr { background: rgb(40, 40, 40); color: rgb(238, 238, 238); }",
    "```", "",
    twin_chunk()
  ))
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  expect_identical(b$js(paste0(
    "(function() { var r = document.querySelector('.lt-wrap[data-chf-freeze] tbody').rows;",
    "  return [0, 1, 2].map(function(i) { return getComputedStyle(r[i].cells[0]).backgroundColor; }); })()"
  )), as.list(rep("rgb(40, 40, 40)", 3)))

  # A colour on the table itself shows in its rows, frozen or not.
  html <- render_page(read_pscis()[1:40, ], c(
    "```{css, echo = FALSE}",
    ".lt-table { background: rgb(200, 200, 200); }",
    "```", "",
    twin_chunk()
  ))
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  expect_true(b$wait(same_bg_js()), info = "a colour on the table")
  # Read absolutely: an even row, which chef does not shade, shows the table's colour.
  expect_identical(b$js("getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze] tbody').rows[1].cells[0]).backgroundColor"),
                   "rgb(200, 200, 200)")

  # A colour on the body alone: the footer's rows keep what lies behind the footer.
  html <- render_page(read_pscis()[1:40, ], c(
    "```{css, echo = FALSE}",
    ".lt-table tbody { background: rgb(230, 240, 255); }",
    "```", "",
    twin_chunk()
  ))
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  expect_true(b$wait(same_bg_js()), info = "a colour on the body")
  expect_identical(b$js("getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze] tbody').rows[1].cells[0]).backgroundColor"),
                   "rgb(230, 240, 255)")
  # Nor is the header: it shows the page's white too.
  expect_identical(b$js("getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze] .lt-table thead')).backgroundColor"),
                   "rgb(255, 255, 255)")
  # The footer is not the body: its rows show the page's white.
  expect_identical(b$js(paste0(
    "(function() { var f = document.querySelector('.lt-wrap[data-chf-freeze] .lt-table').tFoot.rows;",
    "  return getComputedStyle(f[f.length - 1]).backgroundColor; })()"
  )), "rgb(255, 255, 255)")
  foot_js <- paste0(
    "(function(sel) { var t = document.querySelector(sel + ' .lt-table');",
    "  for (var e = t.tFoot.rows[t.tFoot.rows.length - 1]; e; e = e.parentElement) {",
    "    var c = getComputedStyle(e).backgroundColor; if (c !== 'transparent' && !/^rgba\\(.*, 0\\)$/.test(c)) return c; }",
    "  return 'none'; })"
  )
  expect_identical(b$js(paste0(foot_js, "('.lt-wrap[data-chf-freeze]')")),
                   b$js(paste0(foot_js, "('.lt-wrap[data-chf-freeze=\"0\"]')")))

  # A page that asks for a dark scheme and sets no colour: the browser's page colour is dark.
  html <- render_page(read_pscis()[1:40, ], c(
    # The page's own stylesheet paints the body white; with that gone the browser's page colour,
    # dark under this scheme, is what lies behind the table.
    "```{css, echo = FALSE}",
    ":root { color-scheme: dark; } html, body { background: none; }",
    "```", "",
    twin_chunk()
  ))
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  expect_true(b$wait(same_bg_js()))
  expect_false(identical(b$js(
    "getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze] tbody tr').cells[0]).backgroundColor"
  ), "rgb(255, 255, 255)"))
})

test_that("with no column frozen, a row-group column is not frozen, and without chef's script the rows keep lt's look", {
  skip_without_chromote()
  tab <- read_pscis()[1:40, ]
  tab$grp <- substr(tab[["crossing type desc"]], 1, 4)
  html <- render_page(tab, c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds'), cols_freeze_left = 0) |> lt::lt_group(~ grp)",
    "```"
  ))
  b <- local_browser(html)
  expect_true(b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').classList.contains('chf-frozen')"))
  Sys.sleep(0.3)
  expect_identical(b$js("document.querySelectorAll('.lt-wrap[data-chf-freeze] .chf-frz-g, .lt-wrap[data-chf-freeze] .chf-frz').length"), 0L)
  expect_identical(b$js("getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze] thead th.lt-row-group')).position"),
                   "relative")

  # lt's own page, as the console viewer shows it, on a dark page: no shade lighter than the page.
  d <- withr::local_tempdir("chef-dark-")
  page <- file.path(d, "page.html")
  html <- format(chf_lt(read_pscis()[1:40, ]), fragment = FALSE)
  html <- sub("</head>", "<style>body { background: rgb(34, 34, 34); color: rgb(238, 238, 238); }</style></head>", html, fixed = TRUE)
  writeLines(html, page)
  b <- local_browser(page)
  expect_true(b$wait("!!document.querySelector('.lt-wrap[data-chf-freeze] tbody tr')"))
  expect_identical(b$js("getComputedStyle(document.querySelector('.lt-wrap[data-chf-freeze] tbody tr')).backgroundColor"),
                   "rgba(0, 0, 0, 0)")
})

test_that("a column hidden through lt's column menu does not count as frozen", {
  skip_without_chromote()
  html <- render_page(read_pscis()[1:40, ], c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds')) |> lt::lt_interactive(pager = 10, hide = NA)",
    "```"
  ))
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  # Hide the first column as the reader would, through the column menu's first box.
  b$js(paste0(
    "(function() { var c = document.querySelector('.lti-cols input[type=checkbox]');",
    "  c.checked = false; c.dispatchEvent(new Event('change', {bubbles: true})); })()"
  ))
  expect_true(b$wait(paste0(
    "(function() { var hr = document.querySelector('.lt-wrap[data-chf-freeze] .lt-table').tHead.rows;",
    "  return !hr[hr.length - 1].cells[0].getClientRects().length; })()"
  )))
  # Three columns on show are frozen, through the scroll.
  vis_js <- paste0(
    "(function() { var w = document.querySelector('.lt-wrap[data-chf-freeze]');",
    "  var r = Array.from(w.querySelector('.lt-table').tBodies[0].rows[0].cells).filter(function(c) {",
    "    return c.getClientRects().length; });",
    "  return r.slice(0, 4).map(function(c) { return c.getBoundingClientRect().left - w.getBoundingClientRect().left; }); })()"
  )
  expect_true(b$wait(settled_js(3)), info = "after hiding a column")
  e0 <- unlist(b$js(vis_js))
  b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
  b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft > 0")
  Sys.sleep(0.3)
  e1 <- unlist(b$js(vis_js))
  expect_true(all(abs(e1[1:3] - e0[1:3]) < 1), info = paste(round(c(e0, e1), 1), collapse = " "))
  # The fourth column on show scrolled (the table is narrower with a column hidden).
  expect_lt(e1[4] - e0[4], -40)

  # Shown again: the column that was third on show is fourth again, and scrolls.
  b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 0")
  b$js(paste0(
    "(function() { var c = document.querySelector('.lti-cols input[type=checkbox]');",
    "  c.checked = true; c.dispatchEvent(new Event('change', {bubbles: true})); })()"
  ))
  expect_true(b$wait(settled_js(3)), info = "after showing the column again")
  e2 <- unlist(b$js(vis_js))
  b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
  b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft > 0")
  Sys.sleep(0.3)
  e3 <- unlist(b$js(vis_js))
  expect_true(all(abs(e3[1:3] - e2[1:3]) < 1), info = paste(round(c(e2, e3), 1), collapse = " "))
  expect_lt(e3[4] - e2[4], -100)
  expect_true(b$js("!document.querySelector('.lt-wrap[data-chf-freeze] tbody tr').cells[3].classList.contains('chf-frz')"))
})

test_that("a table drawn out of view freezes once shown, and under a scaled page", {
  skip_without_chromote()
  html <- render_page(read_pscis()[1:40, ], c(
    "<div id='tab' style='display: none'>", "",
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds'))",
    "```", "",
    "</div>"
  ))
  b <- local_browser(html)
  expect_true(b$wait("!!document.querySelector('.lt-wrap[data-chf-freeze] tbody tr')"))
  Sys.sleep(0.3)
  b$js("document.getElementById('tab').style.display = 'block'")
  expect_true(b$wait(settled_js(3)), info = "shown")
  b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
  b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft > 0")
  expect_true(b$wait(stuck_js(3)), info = "shown, scrolled")

  # Scaled, as an HTML slide format scales its slides: the offsets are in layout pixels.
  html <- render_page(read_pscis()[1:40, ], c(
    "```{css, echo = FALSE}",
    ".main-container { transform: scale(0.75); transform-origin: 0 0; }",
    "```", "",
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds'))",
    "```"
  ))
  b <- local_browser(html)
  expect_true(b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').classList.contains('chf-frozen')"))
  Sys.sleep(0.5)
  b$js("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft = 300")
  b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').scrollLeft > 0")
  expect_true(b$wait(stuck_js(3)), info = "scaled, scrolled")
})

test_that("on a narrow screen the frozen columns leave room, and lt's column menu stays on top", {
  skip_without_chromote()
  # The test table's own names, which cannot wrap, so its first three columns are wide.
  raw <- utils::read.csv(test_path("fixtures", "pscis_assessments.csv"), check.names = FALSE)[1:40, ]
  html <- render_page(raw, c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds')) |>",
    "  lt::lt_interactive(search = FALSE, pager = 10, hide = NA, download = 'csv')",
    "```"
  ))
  b <- local_browser(html, width = 375)
  # Wider than half the box, so the rule has something to do.
  expect_gt(b$js(paste0(
    "(function() { var w = document.querySelector('.lt-wrap[data-chf-freeze]'), c = w.querySelector('.lt-table').tHead.rows;",
    "  c = c[c.length - 1].cells; return (c[0].offsetWidth + c[1].offsetWidth + c[2].offsetWidth) / w.clientWidth; })()"
  )), 0.5)
  expect_true(b$wait("document.querySelector('.lt-wrap[data-chf-freeze]').classList.contains('chf-frozen')"))
  Sys.sleep(0.5)
  # Frozen cells take no more than half the box, and the last column comes into view.
  expect_true(b$js(paste0(
    "(function() { var w = document.querySelector('.lt-wrap[data-chf-freeze]'), x = 0;",
    "  w.querySelectorAll('thead tr:last-child .chf-frz').forEach(function(c) { x += c.getBoundingClientRect().width; });",
    "  return x <= w.clientWidth / 2 + 1; })()"
  )))
  b$js("(function() { var w = document.querySelector('.lt-wrap[data-chf-freeze]'); w.scrollLeft = w.scrollWidth; })()")
  Sys.sleep(0.3)
  expect_true(b$js(paste0(
    "(function() { var w = document.querySelector('.lt-wrap[data-chf-freeze]');",
    "  var hs = w.querySelector('.lt-table').tHead.rows, h = hs[hs.length - 1].cells, c = h[h.length - 1];",
    "  var r = c.getBoundingClientRect(), e = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);",
    "  return !!e && e.closest('th') === c; })()"
  )), info = "the last column in view, uncovered")

  # The column menu opens over the frozen header cells: the boxes of the first columns can be
  # clicked.
  b <- local_browser(html)
  expect_true(b$wait(settled_js(3)))
  b$js("document.querySelector('.lti-cols > button').click()")
  Sys.sleep(0.3)
  expect_true(b$js(paste0(
    "(function() { var is = document.querySelectorAll('.lti-menu input[type=checkbox]'); if (is.length < 3) return false;",
    "  for (var j = 0; j < 3; j++) { var r = is[j].getBoundingClientRect();",
    "    var e = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);",
    "    if (!e || !e.closest('.lti-menu')) return false; }",
    "  return true; })()"
  )))
})

test_that("a row's detail table leaves the frozen offsets alone, and a removed table lets go", {
  skip_without_chromote()
  html <- render_page(read_pscis()[1:40, ], c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds')) |>",
    "  lt::lt_interactive(pager = 10, detail = c('assessment comment', 'final score'))",
    "```"
  ))
  b <- local_browser(html)
  # lt builds the first row's detail, a table nested in the row, before anyone opens it.
  expect_true(b$wait(settled_js(3)))
  b$js("document.querySelector('.lti-expand').click()")
  Sys.sleep(0.5)
  expect_true(b$wait(settled_js(3)), info = "after opening a detail")
  expect_true(b$js("!document.querySelector('.lt-wrap[data-chf-freeze] .lt-wrap .chf-frz')"))
  # Once the table has left the page, a change in the page asks nothing of it.
  b$js(paste0(
    "(function() { var g = window.getComputedStyle; window.chfCalls = 0;",
    "  window.getComputedStyle = function() { window.chfCalls++; return g.apply(window, arguments); };",
    "  document.querySelector('.lt-wrap[data-chf-freeze]').remove(); })()"
  ))
  Sys.sleep(0.3)
  b$js("window.chfCalls = 0; document.body.classList.add('x1')")
  Sys.sleep(0.2)
  b$js("document.body.classList.add('x2')")
  Sys.sleep(0.3)
  expect_identical(b$js("window.chfCalls"), 0L)
  expect_identical(b$thrown(), character())
})

test_that("in a comma-OutDec knit every slider builds and filters", {
  skip_without_chromote()
  html <- render_page(data.frame(
    fractional = rep(c(1.25, 10.5, 3.75), 4),
    whole = rep(c(150000, 250000, 3), 4),
    day = rep(as.Date(c("2020-01-01", "2021-06-30", "2022-03-15")), 4)
  ), c(
    "```{r crossings, echo = FALSE}",
    "old <- options(OutDec = ',', scipen = -5)",
    "chef::chf_lt(readRDS('tab.rds'), page_length = 5)",
    "```", "",
    # Restored once the table has printed (lt writes its spec then), as render() runs in this
    # process: left at scipen = -5, chromote writes its own numbers in e-notation and Chrome does
    # not answer.
    "```{r restore, include = FALSE}",
    "options(old)",
    "```"
  ))
  b <- local_browser(html)
  # The sliders are built when each column's filter first opens.
  b$js("document.querySelectorAll('.lti-funnel').forEach(function(f) { f.click(); })")
  expect_true(b$wait("document.querySelectorAll('.lti-slider').length === 3"))
  pos <- "document.querySelector('.lti-pos').textContent"
  expect_match(b$js(pos), "/ 12$")
  b$js(paste0(
    "(function() { var t = document.querySelector('.lti-thumb'); t.focus();",
    "  t.dispatchEvent(new KeyboardEvent('keydown', {key: 'End', bubbles: true})); })()"
  ))
  expect_true(b$wait(paste0(pos, ".indexOf('(12)') > 0")))
  expect_identical(b$thrown(), character())
})

# A filter box (#116). A 12-row table whose first column is short, so it freezes at 375 px as well
# as at 700 px, and whose names cannot wrap, so it scrolls well over 100 px sideways at both; its
# second, middle and last text columns have checklists. `pkgdown = TRUE` gives the page pkgdown's
# Bootstrap 5 rule, which makes every table in an article's <main> a scrolling block. A link
# follows the table, counting its clicks in `window.chfHit`. `pipe` is added to the chf_lt() call.
filter_tab <- function() {
  raw <- utils::read.csv(test_path("fixtures", "pscis_assessments.csv"), check.names = FALSE)[1:12, ]
  cbind(site = rep(c("A1", "B2", "C3", "D4"), 3),
        raw[setdiff(names(raw), "HABITAT_VALUE_DESC")], raw["HABITAT_VALUE_DESC"])
}
filter_page <- function(k, pkgdown = TRUE, pipe = "", tab = filter_tab(), env = parent.frame()) {
  css <- if (pkgdown) c("```{css, echo = FALSE}", "main table { display: block; overflow: auto; }", "```", "")
  render_page(tab, c(
    css, "<main>", "",
    "```{r crossings, echo = FALSE}",
    sprintf("chef::chf_lt(readRDS('tab.rds'), cols_freeze_left = %d)%s", k, pipe),
    "```", "", "</main>", "",
    "<p><a id='below' href='#below' onclick='window.chfHit = (window.chfHit || 0) + 1; return false;'>below</a></p>"
  ), env = env)
}
wrap_js <- "document.querySelector('.lt-wrap[data-chf-freeze]')"
# The box or menu open in the table's own header (not in a detail table nested in a row), or null.
open_box_js <- paste0(
  "Array.from(", wrap_js, ".querySelectorAll('.lti-pop-panel, .lti-menu')).find(function(p) {",
  "  return !p.hidden && p.closest('.lt-wrap') === ", wrap_js, "; })"
)
# Open column `col`'s filter box as a reader would: any open box closed first (Escape), and the
# funnel brought into view by scrolling whatever scrolls.
open_filter_js <- function(col) {
  sprintf(paste0(
    "(function() { document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}));",
    "  var hr = ", wrap_js, ".querySelector('.lt-table').tHead.rows;",
    "  var th = Array.from(hr[hr.length - 1].cells).find(function(c) {",
    "    var l = c.querySelector('.lti-label'); return l && l.textContent === '%s'; });",
    "  var f = th && th.querySelector('.lti-funnel'); if (!f) return false;",
    "  f.scrollIntoView({block: 'nearest', inline: 'nearest'}); f.click();",
    "  return !th.querySelector('.lti-pop-panel').hidden; })()"
  ), col)
}
# Untick every choice of the open box's checklist, one at a time, as a reader would.
untick_js <- paste0(
  "(function() { var p = ", open_box_js, "; if (!p) return false;",
  "  p.querySelectorAll('.lti-check input').forEach(function(i) {",
  "    if (i.checked) { i.checked = false; i.dispatchEvent(new Event('change', {bubbles: true})); } });",
  "  return true; })()"
)
no_rows_js <- paste0("!!", wrap_js, ".querySelector('tbody tr.lti-empty')")
# How many of 25 points spread over the open box a pointer reaches (the box or something in it),
# with the page scrolled down if the box passes the bottom of the window's visible area (above a
# sideways scrollbar); -1 with no box open.
hit_js <- paste0(
  "(function() { var p = ", open_box_js, "; if (!p) return -1; var r = p.getBoundingClientRect();",
  "  var vh = document.documentElement.clientHeight;",
  "  if (r.bottom > vh) { scrollBy(0, r.bottom - vh + 10); r = p.getBoundingClientRect(); }",
  "  var n = 0; for (var i = 0; i < 5; i++) for (var j = 0; j < 5; j++) {",
  "    var e = document.elementFromPoint(r.left + 3 + (r.width - 6) * i / 4, r.top + 3 + (r.height - 6) * j / 4);",
  "    if (e && p.contains(e)) n++; }",
  "  return n; })()"
)
# Each case's premise: how many columns froze, and how far the table scrolls sideways, in whichever
# box scrolls it.
premise_js <- paste0(
  "(function() { var w = ", wrap_js, ", t = w.querySelector('.lt-table');",
  "  return {frozen: w.querySelectorAll('thead tr:last-child .chf-frz').length,",
  "    scroll: Math.max(w.scrollWidth - w.clientWidth, t.scrollWidth - t.clientWidth)}; })()"
)
# Type `text` into the open box's own expression input, as a reader would (lt reads it at once on
# an input event with no inputType).
type_js <- function(text) {
  sprintf(paste0(
    "(function() { var p = ", open_box_js, ", i = p && p.querySelector('input.lti-search'); if (!i) return false;",
    "  i.value = '%s'; i.dispatchEvent(new Event('input', {bubbles: true})); return true; })()"
  ), text)
}
filter_cols <- c(middle = "CROSSING_TYPE_DESC", last = "HABITAT_VALUE_DESC", frozen = "site")

# One page at one width: after another column's filter leaves no row, each box opens whole.
expect_boxes_whole <- function(html, width, k, what) {
  b <- local_browser(html, width = width)
  expect_true(b$wait(paste0(wrap_js, ".classList.contains('chf-frozen')")), info = what)
  Sys.sleep(0.5)
  p <- b$js(premise_js)
  if (k > 0) expect_gte(p$frozen, 1)
  expect_gt(p$scroll, 100)
  expect_true(b$js(open_filter_js("BARRIER_RESULT_DESCRIPTION")), info = what)
  expect_true(b$js(untick_js))
  expect_true(b$wait(no_rows_js), info = what)
  for (j in names(filter_cols)) {
    expect_true(b$js(open_filter_js(filter_cols[[j]])), info = paste(what, j))
    b$wait(paste0(hit_js, " === 25"), timeout = 2)
    expect_identical(b$js(hit_js), 25L, info = paste(what, j))
  }
  expect_identical(b$thrown(), character(), info = what)
}

test_that("a filter box opens whole after another filter leaves no row, with pkgdown's table rule and without", {
  skip_without_chromote()
  for (pkgdown in c(TRUE, FALSE)) {
    for (k in c(3, 0)) {
      html <- filter_page(k, pkgdown)
      for (width in c(700, 375)) {
        expect_boxes_whole(html, width, k, sprintf("pkgdown %s, k = %d, %d px", pkgdown, k, width))
      }
    }
  }
})

test_that("a box stays whole when its own choices are all unticked, and when it grows while open", {
  skip_without_chromote()
  html <- filter_page(3)
  for (width in c(700, 375)) {
    b <- local_browser(html, width = width)
    expect_true(b$wait(paste0(wrap_js, ".classList.contains('chf-frozen')")))
    Sys.sleep(0.5)
    # Opened over every row, where it fits, then emptied from inside.
    expect_true(b$js(open_filter_js("BARRIER_RESULT_DESCRIPTION")))
    expect_identical(b$js(hit_js), 25L, info = paste(width, "over every row"))
    expect_true(b$js(untick_js))
    expect_true(b$wait(no_rows_js))
    b$wait(paste0(hit_js, " === 25"), timeout = 2)
    expect_identical(b$js(hit_js), 25L, info = paste(width, "emptied from inside"))
    # A typed condition hides the checklist; opened that way, the box grows when it is cleared.
    expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
    expect_true(b$js(type_js("contains Bottom")))
    expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
    h0 <- b$js(paste0(open_box_js, ".offsetHeight"))
    expect_true(b$js(type_js("")))
    expect_true(b$wait(paste0(open_box_js, ".offsetHeight > ", h0 + 20)), info = paste(width, "grows"))
    b$wait(paste0(hit_js, " === 25"), timeout = 2)
    expect_identical(b$js(hit_js), 25L, info = paste(width, "grown"))
    expect_identical(b$thrown(), character())
  }
})

test_that("with pkgdown's table rule the box scrolls sideways and the frozen columns stay put, box closed or open", {
  skip_without_chromote()
  html <- filter_page(3)
  for (width in c(700, 375)) {
    b <- local_browser(html, width = width)
    expect_true(b$wait(settled_js(3)), info = paste(width, "px"))
    n <- b$js(premise_js)$frozen
    expect_gte(n, 1)
    scrolled_js <- paste0(
      "(function() { var w = ", wrap_js, ", t = w.querySelector('.lt-table'); w.scrollLeft = 300;",
      "  return {wrap: w.scrollLeft, table: t.scrollLeft}; })()"
    )
    s <- b$js(scrolled_js)
    expect_gt(s$wrap, 100)
    expect_identical(s$table, 0L)
    expect_true(b$wait(stuck_js(n)), info = paste(width, "closed"))
    expect_true(b$js(open_filter_js("site")))
    s <- b$js(scrolled_js)
    expect_gt(s$wrap, 100)
    expect_identical(s$table, 0L)
    expect_true(b$wait(stuck_js(n)), info = paste(width, "open"))
    expect_identical(b$js(hit_js), 25L, info = paste(width, "open"))
  }
})

test_that("a press below the table, box open over no rows, reaches what it pressed, and closing gives the height back", {
  skip_without_chromote()
  b <- local_browser(filter_page(3))
  expect_true(b$wait(paste0(wrap_js, ".classList.contains('chf-frozen')")))
  Sys.sleep(0.5)
  link_js <- paste0(
    "(function() { var r = document.getElementById('below').getBoundingClientRect();",
    "  return {x: r.left + r.width / 2, y: r.top + r.height / 2, lh: r.height, h: ", wrap_js, ".offsetHeight}; })()"
  )
  expect_true(b$js(open_filter_js("BARRIER_RESULT_DESCRIPTION")))
  expect_true(b$js(untick_js))
  expect_true(b$wait(no_rows_js))
  b$js("document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}))")
  Sys.sleep(0.3)
  at0 <- b$js(link_js)
  expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
  Sys.sleep(0.3)
  at1 <- b$js(link_js)
  # The box pushed the link down by more than its height, and a press lands where the reader sees it.
  expect_gt(at1$y - at0$y, at1$lh)
  mouse <- function(type) {
    b$session$Input$dispatchMouseEvent(type = type, x = at1$x, y = at1$y, button = "left", clickCount = 1L)
  }
  mouse("mouseMoved")
  mouse("mousePressed")
  mouse("mouseReleased")
  expect_true(b$wait("window.chfHit === 1"), info = "the click reached the link")
  expect_true(b$wait(paste0("!", open_box_js)))
  expect_true(b$wait(paste0(wrap_js, ".offsetHeight === ", at0$h)), info = "height back")
  expect_identical(b$js(paste0(wrap_js, ".style.minHeight")), "")
  # Escape gives it back at once.
  expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
  Sys.sleep(0.3)
  expect_gt(b$js(link_js)$y - at0$y, at1$lh)
  b$js("document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}))")
  expect_identical(b$js(link_js)$h, at0$h)
  expect_identical(b$thrown(), character())
})

# A press that ends in no click (here the middle button) lets the height go a second on; a press
# starting before then is a press of its own. And a press whose release never comes (a native menu
# can take it) ends with the next key or mouse move (code check, round 3).
test_that("a second press soon after one with no click, and a press never released, give the height back right", {
  skip_without_chromote()
  b <- local_browser(filter_page(3))
  expect_true(b$wait(paste0(wrap_js, ".classList.contains('chf-frozen')")))
  Sys.sleep(0.5)
  link_js <- paste0(
    "(function() { var r = document.getElementById('below').getBoundingClientRect();",
    "  return {x: r.left + r.width / 2, y: r.top + r.height / 2, lh: r.height}; })()"
  )
  box_js <- paste0(
    "(function() { var r = ", open_box_js, ".getBoundingClientRect();",
    "  return {x: r.left + r.width / 2, y: r.top + 8}; })()"
  )
  mouse <- function(type, at, button = "left") {
    b$session$Input$dispatchMouseEvent(type = type, x = at$x, y = at$y, button = button, clickCount = 1L)
  }
  expect_true(b$js(open_filter_js("BARRIER_RESULT_DESCRIPTION")))
  expect_true(b$js(untick_js))
  expect_true(b$wait(no_rows_js))
  b$js("document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}))")
  Sys.sleep(0.3)
  at0 <- b$js(link_js)
  expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
  Sys.sleep(0.3)
  at1 <- b$js(link_js)
  expect_gt(at1$y - at0$y, at1$lh)
  # A middle-button press inside the box, which sends no click, then a press on the link 0.85 s
  # on, held 0.4 s: past the first press's second.
  inside <- b$js(box_js)
  mouse("mouseMoved", inside)
  mouse("mousePressed", inside, "middle")
  mouse("mouseReleased", inside, "middle")
  Sys.sleep(0.85)
  mouse("mouseMoved", at1)
  mouse("mousePressed", at1)
  Sys.sleep(0.4)
  mouse("mouseReleased", at1)
  expect_true(b$wait("window.chfHit === 1"), info = "the second press reached the link")
  expect_true(b$wait(paste0(wrap_js, ".style.minHeight === ''")), info = "height back after the second press")

  # A Shift held through a click on the link, as for a new window: its repeated keydown is no end
  # of the press (code check, round 4).
  expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
  Sys.sleep(0.3)
  at2 <- b$js(link_js)
  shift <- function(type, repeat_ = FALSE) {
    b$session$Input$dispatchKeyEvent(type = type, key = "Shift", code = "ShiftLeft",
                                     windowsVirtualKeyCode = 16L, modifiers = 8L, autoRepeat = repeat_)
  }
  shift("rawKeyDown")
  b$session$Input$dispatchMouseEvent(type = "mouseMoved", x = at2$x, y = at2$y, modifiers = 8L)
  b$session$Input$dispatchMouseEvent(type = "mousePressed", x = at2$x, y = at2$y, button = "left",
                                     clickCount = 1L, modifiers = 8L)
  shift("rawKeyDown", TRUE)
  Sys.sleep(0.2)
  b$session$Input$dispatchMouseEvent(type = "mouseReleased", x = at2$x, y = at2$y, button = "left",
                                     clickCount = 1L, modifiers = 8L)
  shift("keyUp")
  expect_true(b$wait("window.chfHit === 2"), info = "a click with Shift held reached the link")
  expect_true(b$wait(paste0(wrap_js, ".style.minHeight === ''")), info = "height back after it")

  # A press never released: closed with Escape, the height goes back.
  expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
  Sys.sleep(0.3)
  far <- list(x = 5, y = 5)
  mouse("mouseMoved", far)
  mouse("mousePressed", far)
  expect_true(b$wait(paste0("!", open_box_js)))
  Sys.sleep(0.3)
  b$js("document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}))")
  expect_true(b$wait(paste0(wrap_js, ".style.minHeight === ''"), timeout = 3), info = "a key ends it")
  expect_identical(b$thrown(), character())
})

# A touch screen sends a tap's click after the touch has ended, as an event of its own, not in the
# task that sends pointerup as a mouse does (code check, round 2).
test_that("a tap below the table on a touch screen, box open over no rows, reaches what it tapped", {
  skip_without_chromote()
  b <- local_browser(filter_page(3), width = 375)
  expect_true(b$wait(paste0(wrap_js, ".classList.contains('chf-frozen')")))
  Sys.sleep(0.5)
  b$session$Emulation$setTouchEmulationEnabled(enabled = TRUE, maxTouchPoints = 1L)
  link_js <- paste0(
    "(function() { var r = document.getElementById('below').getBoundingClientRect();",
    "  return {x: r.left + r.width / 2, y: r.top + r.height / 2, lh: r.height}; })()"
  )
  tap <- function(at) {
    b$session$Input$dispatchTouchEvent(type = "touchStart", touchPoints = list(list(x = at$x, y = at$y)))
    b$session$Input$dispatchTouchEvent(type = "touchEnd", touchPoints = list())
  }
  expect_true(b$js(open_filter_js("BARRIER_RESULT_DESCRIPTION")))
  expect_true(b$js(untick_js))
  expect_true(b$wait(no_rows_js))
  b$js("document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}))")
  Sys.sleep(0.3)
  at0 <- b$js(link_js)
  # Control: with no box open the tap reaches the link.
  tap(at0)
  expect_true(b$wait("window.chfHit === 1"), info = "control")
  expect_true(b$js(open_filter_js("CROSSING_TYPE_DESC")))
  Sys.sleep(0.3)
  at1 <- b$js(link_js)
  expect_gt(at1$y - at0$y, at1$lh)
  tap(at1)
  expect_true(b$wait("window.chfHit === 2"), info = "the tap reached the link")
  expect_true(b$wait(paste0("!", open_box_js)))
  expect_true(b$wait(paste0(wrap_js, ".style.minHeight === ''")), info = "height back")
  expect_identical(b$thrown(), character())
})

test_that("lt's column menu, in the same header, opens whole over no rows", {
  skip_without_chromote()
  html <- filter_page(3, pipe = " |> lt::lt_interactive(search = FALSE, filter = 'auto', pager = 10, hide = NA)")
  for (width in c(700, 375)) {
    b <- local_browser(html, width = width)
    expect_true(b$wait(paste0(wrap_js, ".classList.contains('chf-frozen')")))
    Sys.sleep(0.5)
    expect_true(b$js(open_filter_js("BARRIER_RESULT_DESCRIPTION")))
    expect_true(b$js(untick_js))
    expect_true(b$wait(no_rows_js))
    b$js(paste0(
      "(function() { document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}));",
      "  var c = ", wrap_js, ".querySelector('.lti-cols > button');",
      "  c.scrollIntoView({block: 'nearest', inline: 'nearest'}); c.click(); })()"
    ))
    expect_true(b$wait(paste0("!!", open_box_js, " && ", open_box_js, ".classList.contains('lti-menu')")))
    b$wait(paste0(hit_js, " === 25"), timeout = 2)
    expect_identical(b$js(hit_js), 25L, info = paste(width, "px"))
    expect_identical(b$thrown(), character())
  }
})

test_that("on a narrow screen a wide box lt turns to its cell's right edge is moved back into view", {
  skip_without_chromote()
  # Few values, each a short sentence: a checklist whose labels do not wrap, so its box is wider
  # than half the box the table scrolls in, while the column, whose cells wrap, is narrow.
  tab <- filter_tab()
  outcome <- rep(c("Barrier, fix it in the next work season", "Passable, so no work is needed here",
                   "Potential barrier, to assess it again"), 4)
  # Before it, a column as wide as its cells' one long word, which narrows when no row is left,
  # moving the cell under an open box.
  tab <- cbind(tab[1:4], code = strrep("W", 30), outcome = outcome, tab[-(1:4)])
  b <- local_browser(filter_page(3, tab = tab), width = 375)
  expect_true(b$wait(paste0(wrap_js, ".classList.contains('chf-frozen')")))
  Sys.sleep(0.5)
  cell_js <- paste0(
    "(function() { var w = ", wrap_js, ", wr = w.getBoundingClientRect(), hr = w.querySelector('.lt-table').tHead.rows;",
    "  var th = Array.from(hr[hr.length - 1].cells).find(function(c) {",
    "    var l = c.querySelector('.lti-label'); return l && l.textContent === 'outcome'; });",
    "  var r = th.getBoundingClientRect(), p = th.querySelector('.lti-pop-panel');",
    "  return {left: wr.left + w.clientLeft, right: r.right, cell: r.width, box: p.offsetWidth, cl: r.left,",
    "    vr: wr.left + w.clientLeft + w.clientWidth,",
    "    flipped: p.style.right === '0px'}; })()"
  )
  expect_true(b$js(open_filter_js("outcome")))
  w <- b$js(cell_js)$box
  b$js("document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape', bubbles: true}))")
  # The cell where lt turns the box to its right edge (a box from its left edge would pass the
  # box's right) and the box then starts left of the box's left edge: midway between the two.
  b$js(sprintf(paste0(
    "(function() { var c = %s, lo = c.vr - %f - 4, hi = c.left + %f - c.cell;",
    "  ", wrap_js, ".scrollLeft += c.cl - (lo + hi) / 2; })()"
  ), cell_js, w, w))
  Sys.sleep(0.3)
  expect_true(b$js(open_filter_js("outcome")))
  Sys.sleep(0.3)
  c1 <- b$js(cell_js)
  # Premise: wider than half the box, lt turned it to the cell's right edge, and there it would
  # start left of the box's edge.
  expect_gt(c1$box, c1$cell + 100)
  expect_true(c1$flipped)
  expect_lt(c1$right - c1$box, c1$left - 20)
  expect_gt(c1$right, c1$left + 60)
  expect_identical(b$js(hit_js), 25L)
  # Emptied from inside, the rows redraw and the columns are laid out again, so the cell moves
  # under the open box, which is measured again.
  expect_true(b$js(untick_js))
  expect_true(b$wait(no_rows_js))
  Sys.sleep(0.3)
  expect_gt(abs(b$js(cell_js)$cl - c1$cl), 20)
  b$wait(paste0(hit_js, " === 25"), timeout = 2)
  expect_identical(b$js(hit_js), 25L, info = "emptied")
  expect_identical(b$thrown(), character())
})

# #115: lt filters a column shown as HTML by its cells' source. The help page's last example names
# the checklist's choices by the words the cells show; this is that example, read in a browser.
test_that("the help page's recipe gives an HTML column a checklist of its words, and keeps chef's settings", {
  skip_without_chromote()
  d <- data.frame(id = 1:12, what = rep(c("<code>a</code>", "<a href='https://example.com'>b</a>"), 6))
  html <- render_page(d, c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds')) |>",
    "  lt::lt_html(~ what) |>",
    "  lt::lt_interactive(",
    "    search = FALSE,",
    "    pager = c(10, 5, 25, 50, Inf),",
    "    download = list(formats = 'csv'),",
    "    filter = list('auto', what = list(",
    "      type = 'checklist',",
    "      box = FALSE,",
    "      choices = c(a = '<code>a</code>', b = \"<a href='https://example.com'>b</a>\")",
    "    ))",
    "  )",
    "```"
  ))
  b <- local_browser(html)
  expect_true(b$wait(paste0(wrap_js, " && ", wrap_js, ".classList.contains('chf-frozen')")))
  head_cell <- function(col) {
    sprintf(paste0(
      "Array.from(%s.querySelector('.lt-table').tHead.rows[%s.querySelector('.lt-table').tHead.rows.length - 1]",
      ".cells).find(function(c) { var l = c.querySelector('.lti-label'); return l && l.textContent === '%s'; })"
    ), wrap_js, wrap_js, col)
  }
  expect_true(b$js(open_filter_js("what")))
  expect_identical(unlist(b$js(paste0(
    "Array.from(", head_cell("what"), ".querySelectorAll('.lti-check')).map(function(l) { return l.textContent; })"
  ))), c("a", "b"))
  # No typed condition on that column, whose source it would read; the other column keeps its
  # filter, and chef's pager and CSV button are there.
  expect_false(b$js(paste0("!!", head_cell("what"), ".querySelector('.lti-pop-panel input.lti-search')")))
  expect_true(b$js(paste0("!!", head_cell("id"), ".querySelector('.lti-funnel')")))
  expect_true(b$js(paste0("!!", wrap_js, ".querySelector('.lti-pager')")))
  expect_true(b$js(paste0("!!", wrap_js, ".querySelector('.lti-download')")))
  # Unticking a leaves the six rows of b.
  b$js(paste0(
    "(function() { var i = ", head_cell("what"), ".querySelector('.lti-check input');",
    "  i.checked = false; i.dispatchEvent(new Event('change', {bubbles: true})); })()"
  ))
  expect_true(b$wait(paste0(wrap_js, ".querySelector('.lti-pos').textContent.indexOf('/ 6 (12)') > 0")))
  expect_identical(unique(unlist(b$js(paste0(
    "Array.from(", wrap_js, ".querySelectorAll('tbody tr')).map(function(r) { return r.cells[1].textContent; })"
  )))), "b")
  expect_identical(b$thrown(), character())
})

