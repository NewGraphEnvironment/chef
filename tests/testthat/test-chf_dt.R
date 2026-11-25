crossings <- function() {
  f <- system.file("testdata", "pscis_assessments.csv", package = "chef", mustWork = TRUE)
  utils::read.csv(f, check.names = FALSE)[1:5, c(1:4, 10)]
}

# Knit `text` as bookdown would, with the option bookdown sets to have labels written.
knit_bookdown <- function(text, env = parent.frame()) {
  old <- knitr::opts_knit$get("bookdown.internal.label")
  knitr::opts_knit$set(bookdown.internal.label = TRUE)
  on.exit(knitr::opts_knit$set(bookdown.internal.label = old))
  knitr::knit(text = text, quiet = TRUE, envir = env)
}

# The JS that sets the table's type size, as my_dt_table() writes it.
font_js <- function(size) {
  paste0("function(settings, json) { $(this.api().table().container()).css({'font-size': '",
         size, "'}); }")
}

test_that("the arguments are my_dt_table()'s, by name and in order, less style_input, then caption_text", {
  expect_identical(
    names(formals(chf_dt)),
    c("dat", "cols_freeze_left", "page_length", "col_align", "font_size", "...", "caption_text")
  )
})

test_that("by default the table has my_dt_table()'s filter, buttons and frozen columns", {
  w <- chf_dt(crossings())
  expect_s3_class(w, "datatables")
  expect_identical(w$x$filter, "top")
  expect_identical(unlist(w$x$extensions), c("Buttons", "FixedColumns", "ColReorder"))
  expect_match(w$x$container, 'class="cell-border stripe"', fixed = TRUE)
  # No row names: the data keeps its own columns and nothing more.
  expect_identical(names(w$x$data), names(crossings()))
  o <- w$x$options
  expect_true(o$scrollX)
  expect_identical(o$pageLength, 10)
  expect_identical(o$dom, "lrtipB")
  expect_identical(unlist(o$buttons), c("excel", "csv"))
  expect_identical(o$fixedColumns, list(leftColumns = 3))
  expect_identical(o$lengthMenu, list(c(5, 10, 25, 50, -1), c("5", "10", "25", "50", "All")))
  expect_true(o$colReorder)
  expect_identical(o$columnDefs[[1]]$className, "dt-center")
  expect_identical(o$columnDefs[[1]]$targets, "_all")
  deps <- vapply(w$dependencies, `[[`, "", "name")
  expect_true(all(c("dt-ext-buttons", "dt-ext-fixedcolumns", "dt-ext-colreorder") %in% deps))
})

test_that("cols_freeze_left, page_length and col_align reach the options", {
  o <- chf_dt(crossings(), cols_freeze_left = 0, page_length = 20, col_align = "dt-right")$x$options
  expect_identical(o$fixedColumns, list(leftColumns = 0))
  expect_identical(o$pageLength, 20)
  expect_identical(o$columnDefs[[1]]$className, "dt-right")
})

test_that("the type size is chf_font()'s unless font_size is given", {
  js <- function(...) as.character(chf_dt(crossings(), ...)$x$options$initComplete)
  withr::local_options(chef.font_web = NULL)
  expect_identical(js(), font_js("11px"))
  withr::local_options(chef.font_web = 12)
  expect_identical(js(), font_js("12px"))
  expect_s3_class(chf_dt(crossings())$x$options$initComplete, "JS_EVAL")
})

test_that("a number reads as pixels and a CSS string passes through", {
  js <- function(...) as.character(chf_dt(crossings(), ...)$x$options$initComplete)
  expect_identical(js(font_size = 10), font_js("10px"))
  expect_identical(js(font_size = 10.5), font_js("10.5px"))
  expect_identical(js(font_size = "0.8em"), font_js("0.8em"))
  expect_identical(js(font_size = " 11px "), font_js("11px"))
})

test_that("a fractional size is written the same whatever OutDec and digits say", {
  js <- function(...) as.character(chf_dt(crossings(), ...)$x$options$initComplete)
  withr::local_options(OutDec = ",", digits = 1)
  expect_identical(js(font_size = 10.5), font_js("10.5px"))
  expect_identical(js(font_size = 12.75), font_js("12.75px"))
})

test_that("the rows-per-page menu reads the same whatever scipen says", {
  withr::local_options(scipen = -5)
  expect_identical(chf_dt(crossings())$x$options$lengthMenu[[2]], c("5", "10", "25", "50", "All"))
})

# The filter sliders' bounds, as DT writes them into the filter row's HTML.
slider_bounds <- function(w) {
  h <- w$x$filterHTML
  m <- regmatches(h, gregexpr('data-(min|max)="[^"]*"', h))[[1]]
  sub('^data-(min|max)="([^"]*)"$', "\\2", m)
}

# A table with every kind of column DT gives a slider: fractional, whole-number and Date.
slider_tab <- function() {
  data.frame(
    fractional = c(1.25, 10.5),
    whole = c(150000, 250000),
    day = as.Date(c("2020-01-01", "2021-06-30"))
  )
}

test_that("a fractional column's slider bounds are written with a point whatever OutDec says", {
  withr::local_options(OutDec = ",")
  expect_identical(slider_bounds(chf_dt(slider_tab()))[1:2], c("1.25", "10.5"))
})

test_that("every slider bound is a number the browser can read, whatever OutDec and scipen say", {
  withr::local_options(OutDec = ",", scipen = -5)
  b <- slider_bounds(chf_dt(slider_tab()))
  expect_length(b, 6)
  # DT reads a bound with JavaScript's unary +, which takes e-notation but no comma.
  expect_true(all(grepl("^-?[0-9]+(\\.[0-9]+)?(e[+-][0-9]+)?$", b)), info = paste(b, collapse = " "))
  expect_identical(as.numeric(b[1:2]), c(1.25, 10.5))
})

test_that("the caller's OutDec is back once the table is built, and after an error", {
  withr::local_options(OutDec = ",")
  chf_dt(slider_tab())
  expect_identical(getOption("OutDec"), ",")
  # Given twice, `options` stops R matching the call to DT::datatable(), under the pin.
  expect_error(chf_dt(slider_tab(), options = list()))
  expect_identical(getOption("OutDec"), ",")
})

test_that("the data and the arguments in ... are evaluated in the caller's OutDec", {
  withr::local_options(OutDec = ",")
  w <- chf_dt(data.frame(x = format(1.5)), colnames = paste("a", 1.5))
  expect_identical(w$x$data$x, "1,5")
  expect_match(w$x$container, "<th>a 1,5</th>", fixed = TRUE)
})

test_that("a type size that is not one number or one CSS length is refused", {
  for (bad in list(NULL, NA, NA_real_, NA_character_, "", c(9, 11), TRUE, Inf, -1,
                   "11px'); alert(1); ('", "11\"px", list(11))) {
    expect_error(chf_dt(crossings(), font_size = bad), "font_size", info = deparse(bad))
  }
})

test_that("arguments in ... reach DT::datatable()", {
  d <- data.frame(link = "<a href='x'>x</a>", n = 1)
  expect_identical(attr(chf_dt(d)$x$options, "escapeIdx"), "true")
  expect_identical(attr(chf_dt(d, escape = FALSE)$x$options, "escapeIdx"), "false")
  expect_match(chf_dt(d, caption = "Crossings.")$x$caption, "Crossings.", fixed = TRUE)
})

test_that("an argument chf_dt() sets cannot also be given in ...", {
  expect_error(chf_dt(crossings(), options = list(pageLength = 5)), "options")
})

test_that("in a web book the widget is written with DT's Buttons and FixedColumns libraries", {
  skip_without_render()
  d <- withr::local_tempdir("chef-dt-")
  saveRDS(crossings(), file.path(d, "tab.rds"))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "# Results", "",
    "```{r crossings, echo = FALSE}",
    "chef::chf_dt(readRDS('tab.rds'))",
    "```"
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  html <- withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = bookdown::gitbook(), quiet = TRUE, envir = new.env(),
    output_dir = "_out"
  ))
  page <- paste(readLines(html, warn = FALSE), collapse = "\n")
  expect_match(page, 'class="datatables html-widget', fixed = TRUE)
  expect_match(page, "dt-ext-buttons", fixed = TRUE)
  expect_match(page, "dt-ext-fixedcolumns", fixed = TRUE)
  expect_match(page, "lrtipB", fixed = TRUE)
})

test_that("with no caption_text the widget has no caption and nothing in front of it", {
  w <- chf_dt(crossings())
  expect_null(w$prepend)
  expect_null(w$x$caption)
  expect_identical(chf_dt(crossings(), caption_text = NULL), w)
})

test_that("outside a knit caption_text becomes DT's own caption, read as HTML", {
  w <- chf_dt(crossings(), caption_text = "Crossings on <i>Bear Creek</i>.")
  expect_null(w$prepend)
  expect_match(w$x$caption, "Crossings on <i>Bear Creek</i>.", fixed = TRUE)
  expect_no_match(w$x$caption, "(#tab:", fixed = TRUE)
})

# Bootstrap 5 puts a caption below its table, so DT's caption printed under the rows (#60). chef
# places the caption it writes; a caption given as DT's own `caption` is the caller's to place.
test_that("outside a knit the caption from caption_text sits above the table, and DT's own is untouched", {
  w <- chf_dt(crossings(), caption_text = "Crossings.")
  expect_identical(w$x$caption, "<caption style=\"caption-side: top;\">Crossings.</caption>")
  expect_identical(chf_dt(crossings(), caption = "Crossings.")$x$caption, "<caption>Crossings.</caption>")
})

test_that("in a bookdown knit DT's own caption stays DT's: caption = is not taken for caption_text", {
  md <- knit_bookdown(c(
    "```{r sites, echo = FALSE, results = 'asis'}",
    "w <- chf_dt(crossings(), caption = 'Sites.')",
    "cat('prepended:', length(w$prepend), '\\n')",
    "cat('dt caption:', w$x$caption, '\\n')",
    "```"
  ))
  expect_match(md, "prepended: 0", fixed = TRUE)
  expect_match(md, "dt caption: <caption>Sites.</caption>", fixed = TRUE)
})

test_that("in a plain knit, which bookdown does not number, caption_text is DT's caption", {
  md <- knitr::knit(text = c(
    "```{r sites, echo = FALSE, results = 'asis'}",
    "w <- chf_dt(crossings(), caption_text = 'Sites.')",
    "cat('prepended:', length(w$prepend), '\\n')",
    "cat('dt caption:', w$x$caption, '\\n')",
    "```"
  ), quiet = TRUE, envir = environment())
  expect_match(md, "prepended: 0", fixed = TRUE)
  expect_match(md, "dt caption: <caption style=\"caption-side: top;\">Sites.</caption>", fixed = TRUE)
})

test_that("in a bookdown knit a chunk label bookdown cannot read is refused, naming the chunk", {
  expect_error(knit_bookdown(c(
    "```{r my_table, echo = FALSE, error = FALSE}",
    "w <- chf_dt(crossings(), caption_text = 'Sites.')",
    "```"
  )), "Rename the chunk")
})

test_that("in a Quarto knit caption_text stops, as chf_caption() does", {
  old <- knitr::opts_knit$get("quarto.version")
  knitr::opts_knit$set(quarto.version = numeric_version("1.8.25"))
  withr::defer(knitr::opts_knit$set(quarto.version = old))
  expect_error(knitr::knit(text = c(
    "```{r sites, echo = FALSE, error = FALSE}",
    "w <- chf_dt(crossings(), caption_text = 'Sites.')",
    "```"
  ), quiet = TRUE, envir = environment()), "tbl-cap")
})

test_that("in a bookdown knit caption_text goes in front of the widget, numbered by the chunk's label", {
  md <- knit_bookdown(c(
    "```{r sites, echo = FALSE, results = 'asis'}",
    "w <- chf_dt(crossings(), caption_text = 'Sites.')",
    "cat('prepended:', length(w$prepend), '\\n')",
    "cat('dt caption:', is.null(w$x$caption), '\\n')",
    "cat(as.character(w$prepend[[1]]))",
    "```"
  ))
  expect_match(md, "prepended: 1", fixed = TRUE)
  expect_match(md, "dt caption: TRUE", fixed = TRUE)
  expect_match(md, "<table style=\"width: 100%;\">", fixed = TRUE)
  expect_match(md, "<caption>(#tab:sites)Sites.</caption>", fixed = TRUE)
})

test_that("caption_text must be one string, and not given with DT's caption", {
  for (bad in list(NA_character_, c("a", "b"), 1)) {
    expect_error(chf_dt(crossings(), caption_text = bad), "caption_text", info = deparse(bad))
  }
  expect_error(chf_dt(crossings(), caption_text = "A.", caption = "B."), "not both")
})

test_that("in a web book a chf_dt() caption is numbered and both cross-references resolve", {
  skip_without_render()
  html <- render_web_book(crossings(), c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_dt(readRDS('tab.rds'), caption_text = 'PSCIS stream crossing assessments.')",
    "```"
  ))
  txt <- output_text(html)
  expect_match(txt, "Table 1.1: PSCIS stream crossing assessments.", fixed = TRUE)
  expect_match(txt, "Before the table: Table 1.1 lists", fixed = TRUE)
  expect_match(txt, "After the table: Table 1.1 again", fixed = TRUE)
  expect_no_match(txt, "??", fixed = TRUE)
  expect_no_match(txt, "(#tab:", fixed = TRUE)
  # Once in the page: not also as DT's caption in the widget's JSON, which the text omits.
  page <- paste(readLines(html, warn = FALSE), collapse = "\n")
  expect_match(page, 'class="datatables html-widget', fixed = TRUE)
  expect_length(gregexpr("PSCIS stream crossing assessments.", page, fixed = TRUE)[[1]], 1)
})
