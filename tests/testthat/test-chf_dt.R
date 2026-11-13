crossings <- function() {
  f <- system.file("testdata", "pscis_assessments.csv", package = "chef", mustWork = TRUE)
  utils::read.csv(f, check.names = FALSE)[1:5, c(1:4, 10)]
}

# The JS that sets the table's type size, as my_dt_table() writes it.
font_js <- function(size) {
  paste0("function(settings, json) { $(this.api().table().container()).css({'font-size': '",
         size, "'}); }")
}

test_that("the arguments are my_dt_table()'s, by name and in order, less style_input", {
  expect_identical(
    names(formals(chf_dt)),
    c("dat", "cols_freeze_left", "page_length", "col_align", "font_size", "...")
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
