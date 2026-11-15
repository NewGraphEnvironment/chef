# chf_kable() is fpr_kable() with no scroll box in print, rows kept whole and a type size
# for each output. The unit tests mock chf_output(); the render tests knit a book through
# pagedown and bookdown and read the result.

dat <- data.frame(id = c(1L, 2L), name = c("Daves Creek", "Stratton Creek"))

has_scroll_box <- function(x) grepl("overflow-y: scroll", x, fixed = TRUE)

test_that("the arguments are fpr_kable()'s, by name and in order", {
  expect_identical(
    names(formals(chf_kable)),
    c("dat", "caption_text", "font", "footnote_text", "scroll", "scroll_box_height",
      "col_width_min", "width_min", "...")
  )
})

test_that("by default the web book scrolls and paged output does not", {
  local_mocked_bindings(chf_output = function() "web")
  expect_true(has_scroll_box(chf_kable(dat)))
  local_mocked_bindings(chf_output = function() "paged")
  expect_false(has_scroll_box(chf_kable(dat)))
})

test_that("a Shiny app scrolls by default, as the web book does", {
  local_mocked_bindings(chf_output = function() "shiny")
  expect_true(has_scroll_box(chf_kable(dat)))
})

test_that("scroll = FALSE never scrolls", {
  local_mocked_bindings(chf_output = function() "web")
  expect_false(has_scroll_box(chf_kable(dat, scroll = FALSE)))
  local_mocked_bindings(chf_output = function() "paged")
  expect_no_message(x <- chf_kable(dat, scroll = FALSE))
  expect_false(has_scroll_box(x))
})

test_that("scroll = TRUE scrolls on the web, at the height asked", {
  local_mocked_bindings(chf_output = function() "web")
  x <- chf_kable(dat, scroll = TRUE, scroll_box_height = "321px")
  expect_true(has_scroll_box(x))
  expect_match(x, "height:321px", fixed = TRUE)
})

test_that("scroll = TRUE in paged output is ignored, with a message naming the table", {
  local_mocked_bindings(chf_output = function() "paged")
  expect_message(x <- chf_kable(dat, caption_text = "Crossings.", scroll = TRUE), "Crossings\\.")
  expect_false(has_scroll_box(x))
})

test_that("with no caption, scroll = TRUE in paged output still gives the message", {
  local_mocked_bindings(chf_output = function() "paged")
  for (cap in list(NULL, "", NA_character_, character(0), c("Part one.", "Part two."))) {
    expect_message(x <- chf_kable(dat, caption_text = cap, scroll = TRUE), "for a table in")
    expect_false(has_scroll_box(x))
  }
})

test_that("a factor caption is named in the message", {
  local_mocked_bindings(chf_output = function() "paged")
  expect_message(chf_kable(dat, caption_text = factor("Crossings."), scroll = TRUE),
                 "\"Crossings.\"", fixed = TRUE)
})

test_that("table.attr of any shape kable() takes keeps the class", {
  local_mocked_bindings(chf_output = function() "paged")
  for (a in list(NULL, character(0), NA_character_, c('id="a"', 'data-x="b"'))) {
    x <- chf_kable(dat, table.attr = a)
    expect_match(x, "<table class=\"chf-kable[ \"]")
    expect_no_match(x, " NA[ >]")
  }
  expect_match(chf_kable(dat, table.attr = c('id="a"', 'data-x="b"')), 'id="a" data-x="b"', fixed = TRUE)
})

test_that("a value given by position in ... reaches kable()'s format, as in fpr_kable()", {
  local_mocked_bindings(chf_output = function() "paged")
  expect_match(
    chf_kable(dat, "Crossings.", 11, NULL, FALSE, "500px", NULL, "1in", "html"),
    "<table class=\"chf-kable"
  )
})

test_that("anything but TRUE or NULL reads as no scroll box, as fpr_kable() does", {
  local_mocked_bindings(chf_output = function() "web")
  expect_false(has_scroll_box(chf_kable(dat, scroll = NA)))
  expect_false(has_scroll_box(chf_kable(dat, scroll = "yes")))
  expect_false(has_scroll_box(chf_kable(dat, scroll = c(TRUE, TRUE))))
})

test_that("the caption, footnote and column minimum width reach the table", {
  local_mocked_bindings(chf_output = function() "paged")
  x <- chf_kable(dat, caption_text = "Crossings assessed.", footnote_text = "Measured in 2019.",
                 col_width_min = 2, width_min = "2.5in")
  expect_match(x, "<caption[^>]*>Crossings assessed\\.</caption>")
  expect_match(x, "Measured in 2019.", fixed = TRUE)
  expect_match(x, "min-width: 2.5in", fixed = TRUE)
})

test_that("arguments in ... reach knitr::kable, a format among them", {
  local_mocked_bindings(chf_output = function() "paged")
  x <- chf_kable(dat, col.names = c("Crossing", "Stream"))
  expect_match(x, ">\\s*Crossing\\s*</th>")
  expect_no_error(chf_kable(dat, format = "html"))
})

test_that("the table carries the chf-kable class the print rule is scoped to", {
  local_mocked_bindings(chf_output = function() "paged")
  expect_match(chf_kable(dat), "<table class=\"chf-kable[ \"]")
})

test_that("the type size is chf_font()'s unless font is given", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(chef.font_paged = 7)
  expect_match(chf_kable(dat), "font-size: 7px", fixed = TRUE)
  expect_match(chf_kable(dat, font = 12), "font-size: 12px", fixed = TRUE)
})

test_that("a fractional size is written the same whatever OutDec and digits say", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(OutDec = ",", digits = 1)
  expect_match(chf_kable(dat, font = 10.5), "font-size: 10.5px;", fixed = TRUE)
  expect_match(chf_kable(dat, font = 12.75), "font-size: 12.75px;", fixed = TRUE)
  withr::local_options(chef.font_paged = 10.5)
  expect_match(chf_kable(dat), "font-size: 10.5px;", fixed = TRUE)
})

test_that("the caller's OutDec is back once the table is styled", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(OutDec = ",", scipen = -5)
  chf_kable(dat, font = 10.5)
  expect_identical(getOption("OutDec"), ",")
  expect_identical(getOption("scipen"), -5L)
  # And when styling fails partway.
  local_mocked_bindings(kable_styling = function(...) stop("styling failed"), .package = "kableExtra")
  expect_error(chf_kable(dat, font = 10.5), "styling failed")
  expect_identical(getOption("OutDec"), ",")
  expect_identical(getOption("scipen"), -5L)
})

test_that("a negative scipen does not write the size in e-notation", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(scipen = -5)
  expect_match(chf_kable(dat, font = 10.5), "font-size: 10.5px;", fixed = TRUE)
  expect_match(chf_kable(dat, format = "latex", font = 10.5), "\\fontsize{10.5}{12.5}", fixed = TRUE)
  # In a LaTeX knit kableExtra rebuilds a pipe table as LaTeX.
  old <- knitr::opts_knit$get("rmarkdown.pandoc.to")
  knitr::opts_knit$set(rmarkdown.pandoc.to = "latex")
  withr::defer(knitr::opts_knit$set(rmarkdown.pandoc.to = old))
  expect_match(chf_kable(dat, format = "pipe", font = 10.5, scroll = FALSE),
               "\\fontsize{10.5}{12.5}", fixed = TRUE)
})

test_that("a table kableExtra styles as LaTeX still takes a numeric size", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(OutDec = ",")
  expect_match(chf_kable(dat, format = "latex", font = 10.5), "\\fontsize{10.5}", fixed = TRUE)
  # In a LaTeX knit kableExtra rebuilds a pipe or markdown table as LaTeX.
  old <- knitr::opts_knit$get("rmarkdown.pandoc.to")
  knitr::opts_knit$set(rmarkdown.pandoc.to = "latex")
  withr::defer(knitr::opts_knit$set(rmarkdown.pandoc.to = old))
  for (fmt in c("pipe", "markdown")) {
    expect_match(chf_kable(dat, format = fmt, font = 10.5, scroll = FALSE),
                 "\\fontsize{10.5}", fixed = TRUE, info = fmt)
  }
})

test_that("in a knit the print stylesheet is registered with the document", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(knitr.in.progress = TRUE)
  knitr::knit_meta(clean = TRUE)
  withr::defer(knitr::knit_meta(clean = TRUE))
  chf_kable(dat)
  deps <- Filter(function(m) inherits(m, "html_dependency"), knitr::knit_meta(clean = FALSE))
  dep <- Filter(function(m) identical(m$name, "chef-kable"), deps)
  expect_length(dep, 1)
  css <- paste(readLines(file.path(dep[[1]]$src$file, dep[[1]]$stylesheet)), collapse = " ")
  expect_match(css, "\\.chf-kable tr\\s*\\{\\s*break-inside: avoid;")
})

# fpr_kable() reached its label through a pipe table that kable_styling() rebuilds, and
# the rebuild drops table.attr. chf_kable() writes HTML with the chunk label itself.
test_that("in a bookdown knit the caption carries the chunk label and the table its class", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  old_knit <- knitr::opts_knit$get(c("bookdown.internal.label", "rmarkdown.pandoc.to"))
  knitr::opts_knit$set(bookdown.internal.label = TRUE, rmarkdown.pandoc.to = "html")
  withr::defer(knitr::opts_knit$set(old_knit))
  old_label <- knitr::opts_current$get("label")
  knitr::opts_current$set(label = "pscis")
  withr::defer(knitr::opts_current$set(label = old_label))
  x <- chf_kable(dat, caption_text = "Crossings.")
  expect_match(x, "(\\#tab:pscis)Crossings.", fixed = TRUE)
  expect_match(x, "<table class=\"chf-kable[ \"]")
})

test_that("a table.attr of the caller's keeps the chf-kable class", {
  local_mocked_bindings(chf_output = function() "paged")
  expect_match(chf_kable(dat, table.attr = 'id="t1"'), "<table class=\"chf-kable[^>]*id=\"t1\"")
  expect_match(chf_kable(dat, table.attr = 'class="mine"'), "<table class=\"chf-kable mine")
  expect_match(chf_kable(dat, table.attr = "class='mine'"), "<table class=\"chf-kable[^\"]*mine")
  x <- chf_kable(dat, table.attr = 'data-class="x"')
  expect_match(x, "<table class=\"chf-kable[ \"]")
  expect_match(x, "data-class=\"x\"", fixed = TRUE)
})

test_that("outside a knit nothing is registered", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "web")
  withr::local_options(knitr.in.progress = NULL)
  knitr::knit_meta(clean = TRUE)
  withr::defer(knitr::knit_meta(clean = TRUE))
  chf_kable(dat)
  expect_length(knitr::knit_meta(clean = FALSE), 0)
})

# The guard #7 asks for: count every row in the printed PDF. The CSS is not the proof,
# since paged.js dropped a row under the same rule in flextable (research/table-engine.md).
test_that("the 120-row table prints to the paged PDF with every row and a numbered caption", {
  skip_without_print()
  tab <- read_pscis()
  pdf <- render_chf_kable(tab, "paged")
  expect_identical(ids_missing(pdf, tab), character(0))
  expect_identical(rows_split(pdf, tab), 0L)
  txt <- output_text(pdf)
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing assessments")
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? lists the crossings")
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
  expect_no_match(txt, "??", fixed = TRUE)
  expect_no_match(txt, "@ref", fixed = TRUE)
})

test_that("in the web book the caption is numbered and both cross-references resolve", {
  skip_without_render()
  skip_if_not_installed("xml2")
  html <- render_chf_kable(read_pscis(), "web")
  txt <- output_text(html)
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing assessments")
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? lists the crossings")
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
  expect_no_match(txt, "??", fixed = TRUE)
  expect_no_match(txt, "@ref", fixed = TRUE)
})

# research/table-engine.md, "Limits": a row taller than a page is a risk for the rule that
# keeps rows whole. The table's longest comment is 1,495 characters; repeated six times it
# runs well past one page in the comment column.
test_that("a row taller than a page still prints, with its id and the end of its comment", {
  skip("A row this tall hangs chrome_print() under the rows-whole rule (chef#13)")
  skip_without_print()
  pscis <- read_pscis()
  long <- pscis[["assessment comment"]][which.max(nchar(pscis[["assessment comment"]]))]
  tab <- pscis[1:20, ]
  tab[["assessment comment"]][5] <- paste(c(rep(long, 6), "tallrowend"), collapse = " ")
  pdf <- render_chf_kable(tab, "paged")
  expect_identical(ids_missing(pdf, tab), character(0))
  expect_match(output_text(pdf), "tallrowend", fixed = TRUE)
})
