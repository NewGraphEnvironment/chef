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
  # Nothing frozen: no attribute, so chef's script leaves the table alone.
  expect_null(part(chf_lt(crossings(), cols_freeze_left = 0), "wrap"))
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
  rule <- function(...) part(chf_lt(crossings(), ...), "rules")
  withr::local_options(chef.font_web = NULL)
  expect_identical(rule(), "  td, th { font-size: 11px; }")
  withr::local_options(chef.font_web = 12)
  expect_identical(rule(), "  td, th { font-size: 12px; }")
  expect_identical(rule(font_size = 10.5), "  td, th { font-size: 10.5px; }")
  expect_identical(rule(font_size = " 0.8em "), "  td, th { font-size: 0.8em; }")
})

test_that("a fractional size is written the same whatever OutDec and digits say", {
  withr::local_options(OutDec = ",", digits = 1)
  expect_identical(part(chf_lt(crossings(), font_size = 12.75), "rules"),
                   "  td, th { font-size: 12.75px; }")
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

test_that("arguments in ... reach lt::lt(), and auto_format can be turned back on", {
  # lt stores auto_format only when it is off.
  expect_null(part(chf_lt(crossings(), auto_format = TRUE), "auto_format"))
  expect_false(is.null(part(chf_lt(crossings(), show_types = TRUE), "types")))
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
  # Before lt's table, and not also as lt's title.
  expect_lt(regexpr("(#tab:sites)", md, fixed = TRUE), regexpr("lt-wrap", md, fixed = TRUE))
  expect_length(gregexpr("Sites.", md, fixed = TRUE)[[1]], 1)
})

test_that("caption_text must be one string", {
  for (bad in list(NA_character_, c("a", "b"), 1)) {
    expect_error(chf_lt(crossings(), caption_text = bad), "caption_text", info = deparse(bad))
  }
})

test_that("printed in a knit, a table with frozen columns brings chef's script, and one without does not", {
  deps <- function(x) {
    knitr::knit_meta(clean = TRUE)
    withr::defer(knitr::knit_meta(clean = TRUE))
    # lt marks its assets written in knitr's options, which outside a knit nothing resets: left
    # set, the next document in this session would get no lt assets.
    old <- knitr::opts_knit$get()
    withr::defer(knitr::opts_knit$restore(old))
    knitr::knit_print(x)
    vapply(knitr::knit_meta("html_dependency"), `[[`, "", "name")
  }
  expect_true("chf_lt" %in% deps(chf_lt(crossings())))
  expect_false("chf_lt" %in% deps(chf_lt(crossings(), cols_freeze_left = 0)))
})

test_that("an lt verb piped onto the table keeps it chef's", {
  x <- lt::lt_html(chf_lt(data.frame(link = "<a href='x'>x</a>")), ~ link)
  expect_s3_class(x, "chf_lt")
})

test_that("in a web book a chf_lt() caption is numbered, both cross-references resolve, and the script is on the page", {
  skip_without_render()
  html <- render_web_book(crossings(), c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds'), caption_text = 'PSCIS stream crossing assessments.')",
    "```"
  ))
  txt <- output_text(html)
  expect_match(txt, "Table 1.1: PSCIS stream crossing assessments.", fixed = TRUE)
  expect_match(txt, "Before the table: Table 1.1 lists", fixed = TRUE)
  expect_match(txt, "After the table: Table 1.1 again", fixed = TRUE)
  expect_no_match(txt, "??", fixed = TRUE)
  expect_no_match(txt, "(#tab:", fixed = TRUE)
  page <- paste(readLines(html, warn = FALSE), collapse = "\n")
  expect_match(page, "lt-wrap", fixed = TRUE)
  expect_match(page, "data-chf-freeze", fixed = TRUE)
  expect_match(page, "chf_lt.js", fixed = TRUE)
  expect_length(gregexpr("PSCIS stream crossing assessments.", page, fixed = TRUE)[[1]], 1)
})
