tip <- " <b>NOTE: The table scrolls sideways; its first columns stay in place.</b>"

# The caption's HTML, one line, as bookdown reads it.
cap_html <- function(x) gsub("\\s*\n\\s*", "", as.character(x))

test_that("the arguments are my_tab_caption()'s, with the label added", {
  expect_identical(names(formals(chf_caption)), c("caption_text", "tip_flag", "tip_text", "label"))
  expect_false(formals(chf_caption)$tip_flag)
  expect_identical(eval(formals(chf_caption)$tip_text), tip)
})

test_that("by default the caption carries the label bookdown numbers and the text alone", {
  x <- chf_caption("Crossings.", label = "crossings")
  expect_s3_class(x, "shiny.tag")
  expect_identical(
    cap_html(x),
    "<table style=\"width: 100%;\"><caption>(#tab:crossings)Crossings.</caption></table>"
  )
})

# A table with no rows is as wide as its widest word, and its caption is laid out at that width,
# so on a page that sets no table width the caption wrapped one word to a line (#62). The width
# is inline because chef's stylesheet joins only a knit that calls chf_kable().
test_that("the caption's table takes the width of its container", {
  x <- chf_caption("Crossings.", label = "crossings")
  expect_identical(x$name, "table")
  expect_identical(x$attribs$style, "width: 100%;")
})

test_that("tip_flag = TRUE adds the tip after the text, and tip_text replaces it", {
  expect_identical(
    cap_html(chf_caption("Crossings.", tip_flag = TRUE, label = "crossings")),
    paste0("<table style=\"width: 100%;\"><caption>(#tab:crossings)Crossings.", tip, "</caption></table>")
  )
  expect_identical(
    cap_html(chf_caption("Crossings.", tip_flag = TRUE, tip_text = " Sort to scroll.", label = "crossings")),
    "<table style=\"width: 100%;\"><caption>(#tab:crossings)Crossings. Sort to scroll.</caption></table>"
  )
})

test_that("the text is read as HTML, as my_tab_caption() reads it", {
  expect_match(
    cap_html(chf_caption("Sites on <i>Bear Creek</i>.", tip_flag = FALSE, label = "x")),
    "(#tab:x)Sites on <i>Bear Creek</i>.</caption>", fixed = TRUE
  )
})

test_that("in a knit the label is the chunk's unless one is given", {
  md <- knitr::knit(text = c(
    "```{r sites-cap, echo = FALSE}",
    "chf_caption('Sites.', tip_flag = FALSE)",
    "```",
    "```{r other-cap, echo = FALSE}",
    "chf_caption('Other.', tip_flag = FALSE, label = 'sites-dt')",
    "```"
  ), quiet = TRUE, envir = environment())
  expect_match(md, "(#tab:sites-cap)Sites.", fixed = TRUE)
  expect_match(md, "(#tab:sites-dt)Other.", fixed = TRUE)
  expect_no_match(md, "(#tab:other-cap)", fixed = TRUE)
})

test_that("outside a knit, with no label given, it stops and asks for one", {
  expect_error(chf_caption("Crossings."), "outside a knit")
})

test_that("a label bookdown cannot number is refused", {
  for (bad in list(NULL, NA, NA_character_, "", " ", "a_b", "a.b", "a b", "a/b", "\u00e9t\u00e9",
                   c("a", "b"), 1, TRUE)) {
    expect_error(chf_caption("Crossings.", label = bad), "label", info = deparse(bad))
  }
  # ASCII letters, digits and "-" are what bookdown both numbers and resolves.
  expect_match(cap_html(chf_caption("x", label = "Ch-2-tab-1")), "(#tab:Ch-2-tab-1)", fixed = TRUE)
})

test_that("caption_text, tip_flag and tip_text must each be one value", {
  for (bad in list(NULL, NA_character_, c("a", "b"), 1)) {
    expect_error(chf_caption(bad, label = "x"), "caption_text", info = deparse(bad))
  }
  for (bad in list(NA, "yes", c(TRUE, FALSE), 1)) {
    expect_error(chf_caption("x", tip_flag = bad, label = "x"), "tip_flag", info = deparse(bad))
  }
  expect_error(chf_caption("x", tip_flag = TRUE, tip_text = NA_character_, label = "x"), "tip_text")
  # With no tip, its text is not read.
  expect_no_error(chf_caption("x", tip_flag = FALSE, tip_text = NULL, label = "x"))
})

test_that("in a Quarto knit it stops and points to Quarto's own table caption", {
  old <- knitr::opts_knit$get("quarto.version")
  knitr::opts_knit$set(quarto.version = numeric_version("1.8.25"))
  withr::defer(knitr::opts_knit$set(quarto.version = old))
  expect_error(chf_caption("Crossings.", label = "crossings"), "tbl-cap")
})

test_that("in a web book the caption is numbered and both cross-references resolve", {
  skip_without_render()
  html <- render_web_book(read_pscis()[1:5, 1:4], c(
    "```{r crossings-cap, echo = FALSE}",
    "chef::chf_caption('PSCIS stream crossing assessments.', tip_flag = FALSE, label = 'crossings')",
    "```", "",
    "```{r crossings, echo = FALSE}",
    "chef::chf_lt(readRDS('tab.rds'))",
    "```"
  ))
  txt <- output_text(html)
  expect_match(txt, "Table 1.1: PSCIS stream crossing assessments.", fixed = TRUE)
  expect_match(txt, "Before the table: Table 1.1 lists", fixed = TRUE)
  expect_match(txt, "After the table: Table 1.1 again", fixed = TRUE)
  expect_no_match(txt, "??", fixed = TRUE)
  expect_no_match(txt, "(#tab:", fixed = TRUE)
  expect_no_match(txt, "@ref(", fixed = TRUE)
})
