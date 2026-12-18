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

# kableExtra's column_spec() stops on a column the table does not have with an error that
# names nothing the caller passed ("attempt to select less than one element in get1index
# <real>", "subscript out of bounds"), and reads 2.5 as column 2 (#33).
test_that("a col_width_min that is not a column of the table stops, naming the argument", {
  three <- data.frame(a = 1:2, b = c("x", "y"), c = 3:4)
  bad <- list(0, 99, 4, -1, NA, NA_integer_, NA_real_, TRUE, "b", 2.5, c(0, 99, NA), c(1, NA),
              Inf, list(1))
  for (out in c("paged", "web")) {
    local_mocked_bindings(chf_output = function() out)
    for (v in bad) {
      expect_error(chf_kable(three, col_width_min = v),
                   "chf_kable\\(\\): col_width_min must be whole column numbers from 1 to 3",
                   info = paste(out, deparse(v)))
    }
  }
})

test_that("col_width_min counts the row-name column, as kable() writes it", {
  local_mocked_bindings(chf_output = function() "paged")
  three <- data.frame(a = 1:2, b = c("x", "y"), c = 3:4)
  expect_match(chf_kable(three, col_width_min = 4, row.names = TRUE), "min-width", fixed = TRUE)
  named <- three
  rownames(named) <- c("r1", "r2")
  expect_match(chf_kable(named, col_width_min = 4), "min-width", fixed = TRUE)
  expect_error(chf_kable(named, col_width_min = 5), "from 1 to 4")
})

test_that("col_width_min takes every column, repeats, none, and a table with no header", {
  local_mocked_bindings(chf_output = function() "paged")
  three <- data.frame(a = 1:2, b = c("x", "y"), c = 3:4)
  expect_match(chf_kable(three, col_width_min = 1:3), "min-width", fixed = TRUE)
  expect_match(chf_kable(three, col_width_min = 3L), "min-width", fixed = TRUE)
  expect_match(chf_kable(three, col_width_min = c(1, 1)), "min-width", fixed = TRUE)
  expect_no_match(chf_kable(three, col_width_min = numeric(0)), "min-width", fixed = TRUE)
  expect_no_match(chf_kable(three, col_width_min = NULL), "min-width", fixed = TRUE)
  expect_match(chf_kable(three, col.names = NULL, col_width_min = 3), "min-width", fixed = TRUE)
  expect_error(chf_kable(three, col.names = NULL, col_width_min = 4), "from 1 to 3")
})

# kableExtra styles the jth cell of every body row and, as chf_kable() calls it, no header cell.
# So a row that a cell's own <td> (under escape = FALSE) makes one cell wider does not make a
# fourth column it can style, and when every body row is that wide, the narrower header does
# not take the fourth away.
test_that("col_width_min is counted against the narrowest body row, as column_spec() styles", {
  local_mocked_bindings(chf_output = function() "paged")
  td <- data.frame(a = c("<td>x</td>", "y"), b = 1:2, c = 3:4)
  expect_match(chf_kable(td, escape = FALSE, col_width_min = 3), "min-width", fixed = TRUE)
  expect_error(chf_kable(td, escape = FALSE, col_width_min = 4), "from 1 to 3")
  every <- data.frame(a = c("<td>x</td>", "<td>y</td>"), b = 1:2, c = 3:4)
  expect_match(chf_kable(every, escape = FALSE, col_width_min = 4), "min-width", fixed = TRUE)
  expect_error(chf_kable(every, escape = FALSE, col_width_min = 5), "from 1 to 4")
})

# The count is the last column kableExtra's own column_spec() accepts, in every shape a cell under
# escape = FALSE can give a row: a spanning cell, its own <td> or <th>, a nested table, a split
# row. column_spec() is the reference, so a kableExtra that counts differently fails here. An
# empty row, on which column_spec() fails whatever the column (#41), is left out of the count.
test_that("the column count is the last column column_spec() accepts", {
  skip_if_not_installed("kableExtra", "1.4.0")
  one <- data.frame(b = 1:2, c = 3:4)
  shapes <- list(
    plain = data.frame(a = c("x", "y"), one),
    span_every_row = data.frame(a = rep('x</td><td colspan="2">q', 2), one),
    span_one_row = data.frame(a = c('x</td><td colspan="2">q', "y"), one),
    td_every_row = data.frame(a = c("<td>x</td>", "<td>y</td>"), one),
    td_one_row = data.frame(a = c("<td>x</td>", "y"), one),
    th = data.frame(a = c("<th>x</th>", "y"), one),
    nested = data.frame(a = c("<table><tbody><tr><td>1</td><td>2</td></tr></tbody></table>", "y"),
                        one),
    split_row = data.frame(a = c("x</td></tr><tr><td>z", "y"), one)
  )
  accepts <- function(k, j) {
    tryCatch({
      kableExtra::column_spec(k, column = j, width_min = "1in")
      TRUE
    }, error = function(e) FALSE)
  }
  for (nm in names(shapes)) {
    k <- kableExtra::kable_styling(knitr::kable(shapes[[nm]], format = "html", escape = FALSE))
    last <- max(c(0L, which(vapply(1:6, function(j) accepts(k, j), logical(1)))))
    expect_identical(chf_kable_ncol(k), last, info = nm)
  }
  empty <- knitr::kable(data.frame(a = c("x", "y"), one), format = "html")
  empty[] <- sub("<tbody>", "<tbody>\n<tr></tr>", empty, fixed = TRUE)
  empty <- kableExtra::kable_styling(empty)
  expect_false(accepts(empty, 1))
  expect_identical(chf_kable_ncol(empty), 3L)
})

# column_spec() fails on a table with no body rows whatever the column (#41); the count, from the
# header, still names a column the table does not have.
test_that("a table with no body rows is counted by its header", {
  local_mocked_bindings(chf_output = function() "paged")
  three <- data.frame(a = 1:2, b = c("x", "y"), c = 3:4)
  expect_error(chf_kable(three[0, ], col_width_min = 4), "from 1 to 3")
})

# The cells of the table that holds the rows, with their column and row and whether their style
# carries a min-width, for a check of which cells col_width_min reached.
min_width_cells <- function(x) {
  doc <- xml2::read_html(paste(x, collapse = "\n"))
  table <- xml2::xml_find_first(doc, "(//table[thead or tbody])[1]")
  cells <- xml2::xml_find_all(table, "./tbody/tr/td|./tbody/tr/th")
  data.frame(
    row = xml2::xml_find_num(cells, "count(../preceding-sibling::tr) + count(../../preceding-sibling::tbody/tr)") + 1,
    col = xml2::xml_find_num(cells, "count(preceding-sibling::*)") + 1,
    min = grepl("min-width: 1in;", xml2::xml_attr(cells, "style", default = ""), fixed = TRUE)
  )
}

# kableExtra 1.4.0's column_spec() stops on each of these tables whatever the column, with an
# error naming nothing the caller passed (#41). chf_kable() writes the min-width itself on an HTML
# table, so each takes col_width_min: a table with no rows (knitr writes one body row with no
# cells), a caption of several pieces (kable() nests the table that holds the rows inside another,
# and kableExtra reads the outer one), a body row with no cells written by a cell under
# escape = FALSE, and a cell under escape = FALSE that gives the table a second body.
test_that("col_width_min reaches every table column_spec() stops on", {
  skip_if_not_installed("xml2")
  three <- data.frame(a = 1:2, b = c("x", "y"), c = 3:4)
  empty_row <- data.frame(a = 1:2, b = c("x", "y"), c = c("3", "4</td></tr><tr>"))
  two_bodies <- data.frame(a = 1:2, b = c("x", "y"),
                           c = c("3</td></tr></tbody><tbody><tr><td>9</td><td>z</td><td>5", "4"))
  shapes <- list(
    no_rows = list(dat = three[0, ], args = list(), rows = 0),
    pieces = list(dat = three, args = list(caption_text = c("a", "b")), rows = 2),
    empty_row = list(dat = empty_row, args = list(escape = FALSE), rows = 2),
    two_bodies = list(dat = two_bodies, args = list(escape = FALSE), rows = 3)
  )
  for (nm in names(shapes)) {
    s <- shapes[[nm]]
    # The shape is one kableExtra fails on, so the test reaches #41 (until kableExtra fixes it).
    if (utils::packageVersion("kableExtra") <= "1.4.0") {
      k <- kableExtra::kable_styling(do.call(knitr::kable, c(
        list(s$dat, format = "html", caption = s$args$caption_text, escape = !isFALSE(s$args$escape))
      )))
      expect_error(kableExtra::column_spec(k, 3, width_min = "1in"), info = nm)
    }
    for (out in c("paged", "web")) {
      local_mocked_bindings(chf_output = function() out)
      expect_no_error(x <- do.call(chf_kable, c(list(s$dat, col_width_min = 3, width_min = "1in"),
                                                s$args)))
      cells <- min_width_cells(x)
      # The third cell of every body row, and no other cell.
      expect_identical(sum(cells$min), as.integer(s$rows), info = paste(nm, out))
      expect_true(all(cells$col[cells$min] == 3), info = paste(nm, out))
      expect_identical(sort(cells$row[cells$min]), as.numeric(seq_len(s$rows)), info = paste(nm, out))
    }
  }
})

# On a table kableExtra can style, chf_kable() writes what column_spec() writes: the same
# min-width on the same cells, with a footnote and a row-name column as well.
test_that("on a table column_spec() can style, col_width_min writes what it writes", {
  skip_if_not_installed("xml2")
  local_mocked_bindings(chf_output = function() "web")
  three <- data.frame(a = 1:2, b = c("x", "- y"), c = 3:4)
  rownames(three) <- c("r1", "r2")
  # A cell's own <td> under escape = FALSE starts a cell kable() gave no style.
  bare <- data.frame(a = c("<td>q", "y"), b = 1:2)
  # A cell's own style over two lines, which column_spec() merges into.
  multi <- data.frame(a = c("<td style=\"color:red;\n x:y;\">q", "y"), b = 1:2)
  same <- function(a, b, info) {
    expect_identical(as.character(xml2::read_html(paste(a, collapse = "\n"))),
                     as.character(xml2::read_html(paste(b, collapse = "\n"))), info = info)
    expect_identical(attributes(a), attributes(b), info = info)
  }
  cases <- list(
    plain = list(dat = three, cols = c(2, 4), args = list()),
    footnote = list(dat = three, cols = c(2, 4), args = list(footnote_text = "Measured in 2019.")),
    marker = list(dat = three, cols = 3, args = list()),
    bare = list(dat = bare, cols = 2, args = list(escape = FALSE)),
    multi = list(dat = multi, cols = 2, args = list(escape = FALSE))
  )
  for (nm in names(cases)) {
    s <- cases[[nm]]
    a <- do.call(chf_kable, c(list(s$dat, scroll = FALSE, col_width_min = s$cols,
                                   width_min = "1.5in"), s$args))
    b <- kableExtra::column_spec(do.call(chf_kable, c(list(s$dat, scroll = FALSE), s$args)),
                                 s$cols, width_min = "1.5in")
    same(a, b, nm)
  }
  expect_match(chf_kable(bare, escape = FALSE, scroll = FALSE, col_width_min = 2),
               "<td style=\"min-width: 1.0in; \">q", fixed = TRUE)
  # width_min = NULL writes no min-width, as column_spec() writes none.
  expect_no_match(chf_kable(three, scroll = FALSE, col_width_min = 2, width_min = NULL), "min-width")
})

# chef styles cells by column with a walker over the table's tags: the table that holds the rows,
# its body (and its header when asked), and never a table inside a cell or the footer. A column is
# the cell's position among its row's cells, as column_spec(), chf_kable_ncol() and
# chf_kable_cells() count it, so a spanning cell is the one column it starts in.
test_that("cells are styled by position, past nested tables and the footer", {
  html <- paste0(
    "<table><thead><tr><th>a</th><th style=\"x;\">b</th><th>c</th></tr></thead><tbody>\n",
    "<tr><td colspan=\"2\">ab</td><td>c1</td></tr>\n",
    "<tr><td><table><tr><td>in1</td><td>in2</td></tr></table></td><td style='y;'>b2</td><td>c2</td></tr>\n",
    "</tbody><tfoot><tr><td>f</td><td>g</td></tr></tfoot></table>"
  )
  n_min <- function(x) lengths(regmatches(x, gregexpr("min-width", x)))
  x <- chf_style_cells(html, 2, style = "min-width: 1px; ")
  # The spanning cell's own column is the first, so the second cell of its row is c1.
  expect_match(x, "<td colspan=\"2\">ab</td><td style=\"min-width: 1px; \">c1</td>", fixed = TRUE)
  expect_match(x, "<td style='y;min-width: 1px; '>b2", fixed = TRUE)
  expect_identical(n_min(x), 2L)
  h <- chf_style_cells(html, c(2, 3), style = "min-width: 1px; ", head = TRUE)
  expect_match(h, "<th style=\"x;min-width: 1px; \">b</th><th style=\"min-width: 1px; \">c</th>",
               fixed = TRUE)
  expect_match(h, "<td>in2</td>", fixed = TRUE)
  expect_match(h, "<td>g</td>", fixed = TRUE)
  expect_identical(n_min(chf_style_cells(html, 2, style = "min-width: 1px; ", head = TRUE, body = FALSE)), 1L)
  # A cell directly under a second tbody counts from 1.
  two <- "<table><tbody><tr><td>a</td><td>b</td></tr></tbody><tbody><td>c</td><td>d</td></tbody></table>"
  expect_match(chf_style_cells(two, 2, style = "z; "), "<td>c</td><td style=\"z; \">d", fixed = TRUE)
  # A style attribute over two lines, or written in capitals, takes the declaration: a second
  # style attribute would be dropped by the browser.
  odd <- "<table><tbody><tr><td style=\"color:red;\n x:y;\">q</td><td STYLE=\"a:b;\">r</td></tr></tbody></table>"
  o <- chf_style_cells(odd, 1:2, style = "min-width: 1px; ")
  expect_match(o, "x:y;min-width: 1px; \">q", fixed = TRUE)
  expect_match(o, "STYLE=\"a:b;min-width: 1px; \">r", fixed = TRUE)
  expect_identical(lengths(regmatches(o, gregexpr("style=", o, ignore.case = TRUE))), 2L)
  # A cell's own style with no closing `;` is closed first, or the browser would drop both.
  open <- "<table><tbody><tr><td style=\"color:red\">q</td><td style=\" \">r</td></tr></tbody></table>"
  o <- chf_style_cells(open, 1:2, style = "min-width: 1px; ")
  expect_match(o, "style=\"color:red; min-width: 1px; \">q", fixed = TRUE)
  expect_match(o, "style=\" min-width: 1px; \">r", fixed = TRUE)
  # The style is read decoded, as the browser reads it: one ending in an entity such as &quot;
  # is still unterminated.
  quoted <- paste0("<table><tbody><tr><td style=\"font-family:'Segoe UI',&quot;Gill Sans&quot;\">q</td>",
                   "<td style=\"a:b&#59;\">r</td></tr></tbody></table>")
  o <- chf_style_cells(quoted, 1:2, style = "min-width: 1px; ")
  expect_match(o, "&quot;Gill Sans&quot;; min-width: 1px; \">q", fixed = TRUE)
  expect_match(o, "a:b&#59;min-width: 1px; \">r", fixed = TRUE)
  # No column, no style, or a table with no body changes nothing.
  expect_identical(chf_style_cells(html, integer(), style = "z; "), html)
  expect_identical(chf_style_cells(html, 2), html)
  expect_identical(chf_style_cells("<table><tr><td>a</td></tr></table>", 1, style = "z; "),
                   "<table><tr><td>a</td></tr></table>")
})

# kableExtra accepts any column number on a LaTeX table, so there only the type is checked.
test_that("a LaTeX kable checks col_width_min's type and not the count", {
  local_mocked_bindings(chf_output = function() "paged")
  three <- data.frame(a = 1:2, b = c("x", "y"), c = 3:4)
  expect_s3_class(chf_kable(three, format = "latex", col_width_min = 99), "knitr_kable")
  for (v in list(0, Inf, NA_real_, 2.5, "b")) {
    expect_error(chf_kable(three, format = "latex", col_width_min = v),
                 "col_width_min must be whole column numbers, 1 or more", info = deparse(v))
  }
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

# A table too wide for the paged PDF (#10). #1's 13-column table hung chrome_print() at
# 12 px and printed at 9 px, and with 9 columns at 12 px. Chrome measured those tables'
# narrowest layouts at 751.6, 577.3 and 556.9 px against a 589 px text block
# (research/table-engine/results_table_width.csv). paged.js lays a table out a page at a
# time, so what has to fit is the header with each row: 10 columns at 12 px, 600 px wide as
# a whole, printed inside the margins.
pscis_9 <- function(tab) tab[, c(1:8, 13)]
pscis_10 <- function(tab) tab[, c(1:9, 13)]
pscis_cut <- function(tab) {
  tab[["assessment comment"]] <- substr(tab[["assessment comment"]], 1, 300)
  tab
}
has_wrap <- function(x) grepl("chf-kable-wrap", x, fixed = TRUE)

test_that("the estimate is within a few px of Chrome's width for #1's tables", {
  tab <- read_pscis()
  width <- function(t, font) chf_kable_width(knitr::kable(t, format = "html"), font)[["table"]]
  expect_lt(abs(width(tab, 12) - 751.6), 6)
  expect_lt(abs(width(pscis_9(tab), 12) - 556.9), 6)
  expect_lt(abs(width(tab, 9) - 577.3), 6)
  expect_lt(abs(width(pscis_cut(tab), 12) - 741.7), 6)
  expect_lt(abs(width(pscis_cut(tab), 9) - 569.8), 6)
})

test_that("in paged output the table that hung warns, naming it and both widths, and wraps", {
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  for (t in list(tab, pscis_cut(tab))) {
    expect_warning(x <- chf_kable(t, caption_text = "Crossings.", font = 12),
                   "\"Crossings\\.\".* [0-9]+ px .*589 px")
    expect_true(has_wrap(x))
    expect_match(x, "<table class=\"chf-kable[ \"]")
  }
})

test_that("the tables that printed are quiet and do not wrap", {
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  expect_no_warning(x <- chf_kable(pscis_9(pscis_cut(tab)), font = 12))
  expect_false(has_wrap(x))
  for (t in list(tab, pscis_cut(tab))) {
    expect_no_warning(x <- chf_kable(t, font = 9))
    expect_false(has_wrap(x))
  }
  # These fit the width, but with the full comments their tallest rows do not fit a page
  # (#13): the 9-column table at 12 px hung chrome_print() with rows kept whole. The warning
  # they give is the height's, never the width's.
  # Wider than the text block as a whole, but the header fits with each row.
  expect_gt(chf_kable_width(knitr::kable(pscis_10(tab), format = "html"), 12)[["table"]], 589)
  for (t in list(pscis_9(tab), pscis_10(tab))) {
    expect_warning(x <- chf_kable(t, font = 12), "too tall")
    expect_false(has_wrap(x))
  }
})

test_that("one row too wide for the page warns, though the header fits", {
  local_mocked_bindings(chf_output = function() "paged")
  tab <- pscis_9(read_pscis())
  tab[["assessment comment"]][40] <- paste("Row forty:", paste0("Culvert_", strrep("x", 32)), "end.")
  w <- chf_kable_width(knitr::kable(tab, format = "html"), 12)
  expect_lt(chf_kable_width(knitr::kable(tab[0, ], format = "html"), 12)[["page"]], 589)
  expect_gt(w[["page"]], 589)
  expect_warning(x <- chf_kable(tab, font = 12), "589 px")
  expect_true(has_wrap(x))
})

test_that("the web book and Shiny never warn or wrap", {
  for (out in c("web", "shiny")) {
    local_mocked_bindings(chf_output = function() out)
    expect_no_warning(x <- chf_kable(read_pscis(), font = 12))
    expect_false(has_wrap(x))
  }
})

test_that("chef.width_paged sets the text width, and is checked in paged output only", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  withr::local_options(chef.width_paged = 800)
  expect_no_warning(chf_kable(tab, font = 12))
  withr::local_options(chef.width_paged = 500)
  expect_warning(chf_kable(tab, font = 9), "500 px")
  for (w in list("wide", -1, 0, c(600, 700), NA_real_, Inf)) {
    withr::local_options(chef.width_paged = w)
    expect_error(chf_kable(dat), "chef.width_paged")
  }
  local_mocked_bindings(chf_output = function() "web")
  expect_no_error(chf_kable(dat))
})

test_that("with no caption the warning still names a table", {
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  for (cap in list(NULL, "", NA_character_, character(0), c("Part one.", "Part two."))) {
    expect_warning(x <- chf_kable(tab, caption_text = cap, font = 12), "^chf_kable\\(\\): a table ")
    # Every table tag is marked: kable() writes a caption of two pieces as two tables.
    expect_identical(lengths(regmatches(x, gregexpr("<table", x))),
                     lengths(regmatches(x, gregexpr("<table[^>]*chf-kable-wrap", x))))
  }
})

test_that("a table that is not HTML is never measured", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  expect_no_warning(x <- chf_kable(tab, format = "latex", font = 12))
  expect_false(has_wrap(x))
  old <- knitr::opts_knit$get("rmarkdown.pandoc.to")
  withr::defer(knitr::opts_knit$set(rmarkdown.pandoc.to = old))
  knitr::opts_knit$set(rmarkdown.pandoc.to = "latex")
  expect_no_warning(chf_kable(tab, format = "pipe", font = 12, scroll = FALSE))
  # In an HTML knit kableExtra rebuilds a pipe table as HTML, without chef's class.
  knitr::opts_knit$set(rmarkdown.pandoc.to = "html")
  expect_warning(x <- chf_kable(tab, format = "pipe", font = 12), "589 px")
  expect_true(has_wrap(x))
})

test_that("a size in px or pt is measured, NULL is the body's 10 pt, and others are not", {
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  expect_warning(chf_kable(tab, font = "12px"), "589 px")
  expect_warning(chf_kable(tab, font = "9pt"), "589 px")
  # NULL leaves the body's 10 pt, 13.33 px: the 9-column table then fits (567 px), the 13 does not.
  expect_warning(chf_kable(tab, font = NULL), "589 px")
  # The 9-column table fits the width at 13.33 px; its tallest row does not fit a page.
  expect_warning(x <- chf_kable(pscis_9(tab), font = NULL), "too tall")
  expect_false(has_wrap(x))
  for (f in list("0.8em", "small")) {
    expect_no_warning(x <- chf_kable(tab, font = f))
    expect_false(has_wrap(x))
  }
})

test_that("a line break is a break, and characters outside Latin-1 do not narrow the table", {
  width <- function(x, ...) {
    chf_kable_width(knitr::kable(data.frame(x = x), format = "html", ...), 12)[["table"]]
  }
  expect_equal(width("Electrofishing<br>Electrofishing", escape = FALSE),
               width("Electrofishing Electrofishing"))
  expect_gte(width("Ts\u0302ilhqot\u2019in"), width("Tsilhqotin"))
  expect_gte(width("\u041f\u0440\u0438\u0432\u0435\u0442"), width("MMMMMM"))
  # A browser may break between any two ideographs, so each is a run of its own, one em wide.
  expect_equal(width("\u4e2d\u6587\u4e2d\u6587"), width("\u00c6"))
  expect_gte(width("\u2014"), width("\u00c6"))
})

test_that("pandoc's abbreviations join the next word, as pandoc writes them", {
  expect_identical(
    chf_unbreakable("Triton Ltd. Electrofishing e.g. i.e. x e.g.")[[1]],
    c("Triton", "Ltd.\u00a0Electrofishing", "e.g.\u00a0i.e.\u00a0x", "e.g.")
  )
  # After a bracket, a slash or a quote too (pandoc 3.9 writes all three with a non-breaking
  # space), but not after a letter, nor across a line break.
  expect_identical(
    chf_unbreakable(c("(e.g. Ford)", "x/Co. y", "\u201cDr. Who\u201d", "xCo. y", "e.g.\nFord")),
    list("(e.g.\u00a0Ford)", "x/Co.\u00a0y", "\u201cDr.\u00a0Who\u201d", c("xCo.", "y"), c("e.g.", "Ford"))
  )
  expect_identical(chf_unbreakable(c("  ", "", NA_character_)),
                   list(character(0), character(0), character(0)))
})

# Measured in Chrome 157 over every printable ASCII punctuation mark
# (research/table-engine/probe_breaks.R): Chrome breaks at every space, and inside a word
# differs from ICU's line breaker after / + ! | }, at an en dash or hyphen that starts a word,
# and after a hyphen between digits.
test_that("runs break where Chrome breaks", {
  expect_identical(
    chf_unbreakable(c("Chuchinka-Colbourne", "2019-07-09", "culvert/bridge", "C++", "foo?bar",
                      "abcd ,efgh", "length / width", "abc|def", "abc!def", "a}b", "\u2013efgh",
                      "-efgh", "-5", "abc\u00addef")),
    list(c("Chuchinka-", "Colbourne"), c("2019-", "07-", "09"), "culvert/bridge", "C++",
         c("foo?", "bar"), c("abcd", ",efgh"), c("length", "/", "width"), "abc|def", "abc!def",
         "a}b", "\u2013efgh", c("-", "efgh"), "-5", c("abc\u00ad", "def"))
  )
})

test_that("pandoc's dashes and ellipsis are measured as pandoc writes them", {
  expect_identical(chf_unbreakable(c("--abc", "etc...", "-\u00e9t\u00e9")),
                   list("\u2013abc", "etc\u2026", "-\u00e9t\u00e9"))
})

# chf_kable() wraps a cell that starts with a list marker in a span, so pandoc makes no list of
# it and the browser adds no indent: the cell is measured as its text (#26).
test_that("a cell that starts with a list marker is measured as its text", {
  local_mocked_bindings(chf_output = function() "paged")
  width <- function(x) {
    out <- chf_kable(data.frame(x = x), font = 12)
    chf_kable_width(out, 12)[["table"]]
  }
  word <- width("Electrofishing")
  for (cell in c("- Electrofishing", "* Electrofishing", "1. Electrofishing", "a) Electrofishing",
                 "(1) Electrofishing", "2019. Electrofishing", "A.  Electrofishing",
                 "- - - Electrofishing", "| Electrofishing")) {
    expect_equal(width(cell), word, info = cell)
  }
})

test_that("a hyphen is measured as Chrome draws it, not as a minus sign", {
  # Chrome 157: "abc" with a hyphen after it is 31.125 px at 16 px Helvetica.
  px <- chf_text_px(c("abc-", "abc\u00ad"), character(), 16)$regular
  expect_equal(unname(px), c(31.125, 31.125), tolerance = 0.05 / 31)
})

test_that("pandoc joins no abbreviation across a line break in a cell", {
  width <- function(x) {
    chf_kable_width(knitr::kable(data.frame(x = x), format = "html", escape = FALSE), 12)[["table"]]
  }
  expect_equal(width("e.g.<br>Electrofishing"), width("x<br>Electrofishing"))
})

test_that("the session's pdf.options() do not change the estimate", {
  skip_if_not_installed("withr")
  k <- knitr::kable(read_pscis(), format = "html")
  base <- chf_kable_width(k, 9)
  old <- grDevices::pdf.options()
  withr::defer(do.call(grDevices::pdf.options, old))
  grDevices::pdf.options(family = "Courier")
  expect_identical(chf_kable_width(k, 9), base)
})

test_that("a column's minimum width is a floor under it", {
  k <- knitr::kable(dat, format = "html")
  w <- function(...) chf_kable_width(k, 9, col_width_min = 2, ...)
  # Both floors are wider than the column's words, so they differ by exactly 1 in.
  expect_equal(w(width_min = "4in") - w(width_min = "3in"), c(table = 96, page = 96))
  expect_equal(w(width_min = "1px"), chf_kable_width(k, 9))
  expect_equal(w(width_min = "50%"), chf_kable_width(k, 9))
})

test_that("the page width is the header with its widest row, and the header alone with no rows", {
  d <- data.frame(a = c("x", "Electrofishing"), b = c("Electrofishing", "x"))
  w <- chf_kable_width(knitr::kable(d, format = "html"), 12)
  expect_lt(w[["page"]], w[["table"]])
  expect_identical(names(chf_kable_width(knitr::kable(d[0, ], format = "html"), 12)), c("table", "page"))
  h <- chf_kable_width(knitr::kable(d[0, ], format = "html"), 12)
  expect_equal(h[["page"]], h[["table"]])
})

test_that("measuring leaves the caller's graphics devices as they were", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  if (grDevices::dev.cur() == 1) {
    chf_kable(read_pscis(), font = 9)
    expect_null(grDevices::dev.list())
  }
  f <- withr::local_tempfile(fileext = ".png")
  grDevices::png(f)
  d1 <- grDevices::dev.cur()
  grDevices::png(withr::local_tempfile(fileext = ".png"))
  d2 <- grDevices::dev.cur()
  withr::defer(for (d in c(d2, d1)) if (d %in% grDevices::dev.list()) grDevices::dev.off(d))
  grDevices::dev.set(d1)
  chf_kable(read_pscis(), font = 9)
  expect_identical(grDevices::dev.cur(), d1)
  expect_setequal(unname(grDevices::dev.list()), unname(c(d1, d2)))
})

# Every cell of the table that holds the rows: header or body, its column, the px of the min-width
# in its style (NA for none, the last one if several), and how many min-widths its style holds.
floor_cells <- function(x) {
  doc <- xml2::read_html(paste(x, collapse = "\n"))
  table <- xml2::xml_find_first(doc, "(//table[thead or tbody])[1]")
  cells <- xml2::xml_find_all(table, "./thead/tr/*|./tbody/tr/*")
  style <- xml2::xml_attr(cells, "style", default = "")
  px <- vapply(regmatches(style, gregexpr("min-width: *[0-9.]+px", style)), function(m) {
    if (length(m) == 0) NA_real_ else as.numeric(sub("^min-width: *([0-9.]+)px$", "\\1", m[length(m)]))
  }, numeric(1))
  data.frame(
    head = xml2::xml_find_lgl(cells, "boolean(ancestor::thead)"),
    col = xml2::xml_find_num(cells, "count(preceding-sibling::*)") + 1,
    min_px = px,
    min_n = lengths(regmatches(style, gregexpr("min-width", style)))
  )
}

# #50: a table marked too wide lets any word in it break, so each column could narrow to one
# character, and on a page of a few long rows every column but the long one printed a letter or two
# wide. Each cell now carries a floor of 2.5 em. (Breaking only the columns that must narrow kept
# ids whole but left the long text almost no width: 44 pages for the 13-column table at 11 px.)
test_that("a table marked too wide gives every cell a floor of 2.5 em", {
  skip_if_not_installed("xml2")
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  expect_warning(x <- chf_kable(tab, font = 11), "589 px")
  expect_true(has_wrap(x))
  cells <- floor_cells(x)
  expect_identical(nrow(cells), 13L * 121L)
  expect_true(all(cells$min_px == 2.5 * 11))
  expect_true(all(cells$min_n == 1))
  # With the floor under every column, the header and widest row still fit the text block.
  w <- chf_kable_width(knitr::kable(tab, format = "html"), 11, broken = 1:13, floor_px = 2.5 * 11)
  expect_lte(w[["page"]], 589)
  # A table that fits carries no floor.
  expect_no_warning(x <- chf_kable(tab, font = 9))
  expect_true(all(is.na(floor_cells(x)$min_px)))
})

test_that("with too many columns for the floor, the floor narrows until they fit", {
  skip_if_not_installed("xml2")
  local_mocked_bindings(chf_output = function() "paged")
  d <- as.data.frame(matrix("Electrofishing", 2, 30), stringsAsFactors = FALSE)
  expect_warning(x <- chf_kable(d, font = 11), "589 px")
  floor <- unique(floor_cells(x)$min_px)
  expect_length(floor, 1)
  expect_lt(floor, 2.5 * 11)
  expect_gt(floor, 0)
  w <- chf_kable_width(knitr::kable(d, format = "html"), 11, broken = 1:30, floor_px = floor)
  expect_lte(w[["page"]], 589 + 1e-6)
})

# A column given col_width_min keeps that minimum on its body cells: chef's floor goes on its header
# cell only, so the caller's min-width is the cell's only one.
test_that("in a table marked too wide a col_width_min column keeps the caller's minimum", {
  skip_if_not_installed("xml2")
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(chef.width_paged = 300)
  d <- data.frame(a = c(strrep("w", 30), "x"), b = c(strrep("m", 30), "y"))
  expect_warning(x <- chf_kable(d, font = 12, col_width_min = 1, width_min = "40px"), "300 px")
  cells <- floor_cells(x)
  expect_identical(cells$min_n, rep(1L, nrow(cells)))
  expect_equal(cells$min_px[!cells$head & cells$col == 1], c(40, 40))
  expect_equal(cells$min_px[cells$head | cells$col == 2], rep(2.5 * 12, 4))
  # width_min = NULL writes no minimum, so those body cells take chef's floor like any other.
  expect_warning(x <- chf_kable(d, font = 12, col_width_min = 1, width_min = NULL), "300 px")
  expect_true(all(floor_cells(x)$min_px == 2.5 * 12))
})

test_that("the stylesheet lets any word break in a table marked too wide", {
  dep <- chf_kable_dependency()
  css <- paste(readLines(file.path(dep$src$file, dep$stylesheet)), collapse = " ")
  expect_match(css, "\\.chf-kable-wrap th,\\s*\\.chf-kable-wrap td\\s*\\{\\s*overflow-wrap: anywhere;")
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

# pandoc reads each cell of the raw HTML as Markdown, so a cell that starts with a list marker
# or a line block's `|` became a list or a line block, and the line block also dropped the
# cell's </td> (research/table-engine/results_markdown_cells.csv); `[1]:` and `[^1]:` lose the
# cell or the rest of the table. chf_kable() wraps such a cell's text in a span, which pandoc
# reads as text (#26).
md_marked <- c("-", "+", "*", "- Electrofishing", "* * *", "- - -", "1. Culvert replaced",
               "1) Culvert replaced", "2019. Next", "(1) one", "a) one", "a. one", "(a) one",
               "A) one", "x. one", "i. one", "iv. one", "(iv) one", "B.  Russell", "c. 1950",
               "p. 12", "| a", "|", "#. one", "(@) one", "@. one", "(@a) one",
               "[1]: Smith 2019", "[^1]: note")
md_plain <- c("B. Russell", "-5", "1.5 m", "1.x", "x - y", "# of fish", "***", "a | b",
              "No.  5", "e.g. Ford", "--", "*text*", "-<b>x</b>", "> q", "Smith [1]: x",
              "::: note")

# The text of each td in the first table of `x`, with how it is written (a span or not).
cell_html <- function(x) {
  m <- regmatches(x, gregexpr("(?s)<td[^>]*>.*?</td>", x, perl = TRUE))[[1]]
  sub("(?s)^<td[^>]*>[ \t\r\n]*(.*?)[ \t\r\n]*</td>$", "\\1", m, perl = TRUE)
}

test_that("a cell that starts with a list marker or | is wrapped in a span, and others are not", {
  local_mocked_bindings(chf_output = function() "paged")
  # kable()'s own escaping, & first.
  esc <- function(x) {
    gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x, fixed = TRUE), fixed = TRUE),
         fixed = TRUE)
  }
  cells <- cell_html(chf_kable(data.frame(x = c(md_marked, md_plain))))
  # kable() writes a space either side of a cell's text; the span holds them.
  expect_identical(cells, c(paste0("<span> ", md_marked, " </span>"), esc(md_plain)))
})

test_that("a header cell that starts with a list marker is wrapped too", {
  local_mocked_bindings(chf_output = function() "web")
  x <- chf_kable(data.frame(a = 1, b = 2), col.names = c("- a", "Count"))
  expect_match(x, "<th[^>]*><span> - a </span></th>")
  expect_no_match(x, "<span>Count</span>", fixed = TRUE)
})

test_that("with escape = FALSE the cell's HTML is kept inside the span", {
  local_mocked_bindings(chf_output = function() "paged")
  cells <- cell_html(chf_kable(data.frame(x = c("- <b>x</b>", "<b>- x</b>", "> q")),
                               escape = FALSE))
  # kableExtra writes a > back as &gt;, which pandoc does not read as a blockquote.
  expect_identical(cells, c("<span> - <b>x</b> </span>", "<b>- x</b>", "&gt; q"))
})

test_that("a cell that holds a table is left as it is, so no span closes inside it", {
  local_mocked_bindings(chf_output = function() "paged")
  x <- chf_kable(data.frame(x = "- x <table><tr><td>1</td></tr></table>"), escape = FALSE)
  expect_no_match(x, "<span>", fixed = TRUE)
})

test_that("the span is still there after kableExtra restyles the table", {
  local_mocked_bindings(chf_output = function() "paged")
  x <- chf_kable(data.frame(x = c("1. Culvert replaced", "-")), footnote_text = "1. A note.",
                 col_width_min = 1)
  x <- kableExtra::row_spec(x, 0, bold = TRUE)
  x <- kableExtra::column_spec(x, 1, italic = TRUE)
  expect_match(x, "<span> 1. Culvert replaced </span>", fixed = TRUE)
  expect_match(x, "<span> - </span>", fixed = TRUE)
  # The footnote starts with its symbol's tag, which pandoc reads as text, so it is not wrapped.
  expect_no_match(x, "<span>1. A note.", fixed = TRUE)
  expect_match(x, "</sup>[ ]*1. A note.")
})

# column_spec(link = ) empties the cell's first text node and adds a link holding its text. With
# the span the cell's only child, that empties the span, so the text prints once, in the link.
test_that("a wrapped cell in a linked column prints its text once", {
  local_mocked_bindings(chf_output = function() "paged")
  x <- kableExtra::column_spec(chf_kable(data.frame(x = c("- a", "plain"))), 1,
                               link = "https://example.org")
  cells <- cell_html(x)
  expect_length(gregexpr("- a", cells[1], fixed = TRUE)[[1]], 1)
  expect_match(cells[1], "<a href=\"https://example.org\"> - a </a>", fixed = TRUE)
  expect_length(gregexpr("plain", cells[2], fixed = TRUE)[[1]], 1)
})

# kableExtra rebuilds a pipe or markdown kable as HTML, so its cells are read by pandoc too.
test_that("a pipe or markdown kable is escaped once kableExtra makes it HTML, LaTeX never", {
  local_mocked_bindings(chf_output = function() "paged")
  for (fmt in c("pipe", "markdown")) {
    x <- chf_kable(data.frame(x = "- a"), format = fmt)
    expect_identical(attr(x, "format"), "html", info = fmt)
    expect_match(x, "<span> - a </span>", fixed = TRUE, info = fmt)
  }
  expect_no_match(chf_kable(data.frame(x = "- a"), format = "latex"), "<span>", fixed = TRUE)
})

# The defect end to end: knit through pandoc, as the reports are, and read the table back.
md_tab <- data.frame(
  `- marked` = c("-", "1. Culvert replaced", "2019. Next", "| a", "* * *", NA, "*text*",
                 "#. one", "[1]: Smith 2019", "[^1]: note"),
  control = "next", check.names = FALSE
)

expect_cells_as_written <- function(html) {
  doc <- xml2::read_html(html)
  tb <- xml2::xml_find_first(doc, "//table[contains(@class,'chf-kable')]")
  expect_false(inherits(tb, "xml_missing"))
  expect_length(xml2::xml_find_all(tb, ".//ul|.//ol|.//div[contains(@class,'line-block')]"), 0)
  rows <- xml2::xml_find_all(tb, "./tbody/tr")
  expect_identical(vapply(rows, function(r) length(xml2::xml_find_all(r, "./td")), 1L),
                   rep(2L, nrow(md_tab)))
  first <- xml2::xml_find_first(rows, "./td")
  txt <- trimws(xml2::xml_text(first))
  # `--`, knitr.kable.NA's placeholder, is an en dash still, and *text* is still emphasis.
  expect_identical(txt[-7], c("-", "1. Culvert replaced", "2019. Next", "| a", "* * *", "\u2013",
                              "#. one", "[1]: Smith 2019", "[^1]: note"))
  expect_length(xml2::xml_find_all(first[[7]], ".//em"), 1)
  th <- trimws(xml2::xml_text(xml2::xml_find_first(tb, "./thead/tr/th")))
  expect_identical(th, "- marked")
}

test_that("in the paged PDF's HTML a cell that starts with a list marker prints as written", {
  skip_without_render()
  skip_if_not_installed("xml2")
  withr::local_options(knitr.kable.NA = "--")
  expect_cells_as_written(render_chf_kable(md_tab, "paged", print = FALSE))
})

test_that("in the web book a cell that starts with a list marker prints as written", {
  skip_without_render()
  skip_if_not_installed("xml2")
  withr::local_options(knitr.kable.NA = "--")
  expect_cells_as_written(render_chf_kable(md_tab, "web"))
})

# A row too tall for one page hangs chrome_print() under the rule that keeps rows whole (#13).
# chf_kable() estimates each row's height laid out alone with the header, as paged.js lays it
# out on a fresh page, and gives a row that cannot fit the chf-kable-split class, which starts
# it on a new page and lets it break (research/table-engine/probe_row_height.R and
# probe_tall_row_threshold.R). The test table's first 20 rows, row 5's comment replaced by the
# table's longest (1,495 characters) repeated `reps` times.
tall_tab <- function(reps, end = "") {
  tab <- read_pscis()[1:20, ]
  long <- tab0_longest()
  tab[["assessment comment"]][5] <- trimws(paste(paste(rep(long, reps), collapse = " "), end))
  tab
}
tab0_longest <- function() {
  com <- read_pscis()[["assessment comment"]]
  com[which.max(nchar(com))]
}
paged_html <- function(tab, font, ...) {
  old <- knitr::opts_knit$get("is.paged.js")
  knitr::opts_knit$set(is.paged.js = TRUE)
  on.exit(knitr::opts_knit$set(is.paged.js = old))
  suppressWarnings(chf_kable(tab, font = font, ...))
}
has_split <- function(x) grepl("chf-kable-split", x, fixed = TRUE)

test_that("a row's height is within a line of Chrome's, laid out alone with the header", {
  # Chrome 157, row 5 with the header in a 589 px box (results_row_height.csv).
  check <- function(tab, font, row_px, head_px) {
    h <- paged_html(tab, font)
    e <- chf_kable_height(h, font, 589)
    expect_lt(abs(e$rows[5] - row_px), 1.3 * font + 1)
    expect_lt(abs(e$head[5] - head_px), 1.3 * font + 1)
  }
  check(tall_tab(1), 9, 726.62, 38.06)
  check(pscis_9(tall_tab(1)), 12, 890.84, 49.78)
  check(pscis_9(tall_tab(2)), 9, 574.69, 38.06)
  # Marked too wide at 12 px: any word breaks, every column holds its 2.5 em floor (#50), and the
  # comment's column takes the rest of the width.
  check(tall_tab(1), 12, 890.84, 112.16)
  check(tall_tab(3), 12, 2481.41, 112.16)
})

test_that("rows that hung split and rows that printed stay whole, as the probes saw", {
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_pscis()
  # Hung with rows kept whole: 3,002 and 8,986 characters at 9 px, and the 9-column table at
  # 12 px with the full comments.
  for (t in list(tall_tab(2, "tallrowend"), tall_tab(6, "tallrowend"))) {
    expect_warning(x <- chf_kable(t, font = 9), "too tall")
    expect_true(has_split(x))
  }
  expect_warning(x <- chf_kable(pscis_9(tab), font = 12), "too tall")
  expect_true(has_split(x))
  # Printed whole: 1,506 characters at 9 px, the 9-column table at 12 px with comments cut to
  # 300, and every row of the 13-column table at 9 px.
  for (t in list(tall_tab(1, "tallrowend"), tab)) {
    expect_no_warning(x <- chf_kable(t, font = 9))
    expect_false(has_split(x))
  }
  expect_no_warning(x <- chf_kable(pscis_9(pscis_cut(tab)), font = 12))
  expect_false(has_split(x))
})

test_that("only the tall rows get the class, and the warning names the table and rows", {
  local_mocked_bindings(chf_output = function() "paged")
  t <- tall_tab(6)
  expect_warning(x <- chf_kable(t, caption_text = "Crossings.", font = 9),
                 "\"Crossings\\.\" has a row too tall .*829 px .*\\(row 5\\)")
  trs <- regmatches(x, gregexpr("<tr[^>]*>", x))[[1]]
  # The header row, then 20 body rows: only the fifth body row is marked.
  expect_identical(which(grepl("chf-kable-split", trs)) - 1L, 5L)
  t[["assessment comment"]][1:13] <- t[["assessment comment"]][5]
  expect_warning(chf_kable(t, font = 9), "\\(rows 1, 2, .*, 10 and 3 more\\)")
})

# The estimate reads a cell's own min-width as the browser does: the last declaration of it, the
# property in any case, a space before the colon, an !important after the value.
test_that("a cell's own min-width is read as the browser reads it", {
  h <- function(style) {
    x <- paste0("<table class=\"chf-kable-wrap\"><thead><tr><th>a</th><th>b</th></tr></thead><tbody>",
                "<tr><td>", strrep("word ", 40), "</td><td style=\"", style, "\">x</td></tr></tbody></table>")
    chf_kable_height(x, 12, 589)$rows
  }
  # A floor on the short column takes width from the long one, so the row grows taller.
  wide <- h("min-width: 400px;")
  expect_gt(wide, h(""))
  expect_equal(h("MIN-WIDTH : 400px"), wide)
  expect_equal(h("color:red; min-width: 400px !important;"), wide)
  expect_equal(h("min-width: 10px; min-width: 400px;"), wide)
})

test_that("a <br> is a forced line break, and a newline in the text a space", {
  h <- function(x, ...) {
    chf_kable_height(knitr::kable(data.frame(x = x), format = "html", ...), 12, 589)$rows
  }
  expect_equal(h("a<br>b", escape = FALSE), 2 * 1.3 * 12 + 2)
  expect_equal(h("a\nb"), 1.3 * 12 + 2)
})

test_that("the web book and Shiny never mark a tall row", {
  for (out in c("web", "shiny")) {
    local_mocked_bindings(chf_output = function() out)
    expect_no_warning(x <- chf_kable(tall_tab(6), font = 9))
    expect_false(has_split(x))
  }
})

test_that("chef.height_paged sets the text height, and is checked in paged output only", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(chef.height_paged = 3000)
  expect_no_warning(x <- chf_kable(tall_tab(2), font = 9))
  expect_false(has_split(x))
  withr::local_options(chef.height_paged = 400)
  expect_warning(chf_kable(tall_tab(1), font = 9), "400 px")
  for (v in list("tall", -1, 0, c(800, 900), NA_real_, Inf)) {
    withr::local_options(chef.height_paged = v)
    expect_error(chf_kable(dat), "chef.height_paged")
  }
  local_mocked_bindings(chf_output = function() "web")
  expect_no_error(chf_kable(dat))
})

# The first row shares its page with the caption, in chef's 9 pt bold (#46; kableExtra's 16 px
# before it). Too tall there, a row printed with its end cut off rather than hanging
# (probe_tall_row_threshold.R).
test_that("the caption counts against the first row's page", {
  local_mocked_bindings(chf_output = function() "paged")
  t <- read_pscis()[1:20, ]
  com <- read_pscis()[["assessment comment"]]
  long3 <- paste(rep(com[which.max(nchar(com))], 3), collapse = " ")
  t[["assessment comment"]][1] <- substr(long3, 1, 1650)
  expect_no_warning(x <- chf_kable(t, caption_text = "Crossings.", font = 9))
  expect_false(has_split(x))
  cap <- paste(rep("Stream crossings assessed in 2019, with their barrier result.", 5), collapse = " ")
  expect_warning(x <- chf_kable(t, caption_text = cap, font = 9), "\\(row 1\\)")
  expect_true(has_split(x))
})

# An abbreviation before a <br> is not joined to the next line's word, so in a table marked too
# wide every character the height estimate breaks a word between is measured (code-check).
test_that("an abbreviation before a line break does not stop a wide table", {
  local_mocked_bindings(chf_output = function() "paged")
  d <- as.data.frame(matrix(strrep("w", 38), 2, 14), stringsAsFactors = FALSE)
  d[1, 1] <- "x e.g. <br>Ford"
  expect_no_error(suppressWarnings(chf_kable(d, font = 12, escape = FALSE)))
})

test_that("a table with no rows, or no header, is measured without error", {
  local_mocked_bindings(chf_output = function() "paged")
  expect_no_error(x <- chf_kable(dat[0, ], caption_text = "Empty."))
  expect_false(has_split(x))
  expect_no_error(chf_kable(tall_tab(6)[, 13, drop = FALSE], col.names = NULL, font = 9) |>
                    suppressWarnings())
})

# With a caption of several pieces the rows sit in a table the browser lifts out of the one that
# carries kableExtra's size, so they print at the body's 13.33 px (Chrome 157, by hand).
test_that("a caption of several pieces measures the rows at the body's size", {
  local_mocked_bindings(chf_output = function() "paged")
  # The 9-column table fits the width at both sizes; its long row fits a page at 9 px only.
  t <- pscis_9(tall_tab(1))
  expect_no_warning(chf_kable(t, caption_text = "One piece.", font = 9))
  expect_warning(x <- chf_kable(t, caption_text = c("Two", "pieces."), font = 9), "too tall")
  expect_true(has_split(x))
  expect_true(chf_kable_nested(paged_html(t, 9, caption_text = c("Two", "pieces."))))
  expect_false(chf_kable_nested(paged_html(t, 9, caption_text = "One.")))
})

test_that("a table inside a cell is not counted as rows of the table", {
  html <- paste0("<table><thead><tr><th>a</th></tr></thead><tbody>\n",
                 "<tr><td><table><tr><td>in</td></tr></table></td></tr>\n<tr><td>two</td></tr>\n",
                 "</tbody><tfoot><tr><td>f</td></tr></tfoot></table>")
  x <- chf_mark_rows(html, 2, "k")
  expect_match(x, "<tr class=\"k\"><td>two", fixed = TRUE)
  expect_identical(lengths(regmatches(x, gregexpr("class=\"k\"", x))), 1L)
})

test_that("the stylesheet starts a tall row on a new page and lets it break", {
  dep <- chf_kable_dependency()
  css <- paste(readLines(file.path(dep$src$file, dep$stylesheet)), collapse = " ")
  expect_match(css, "\\.chf-kable tr\\.chf-kable-split\\s*\\{[^}]*break-before: page;")
  expect_match(css, "\\.chf-kable tr\\.chf-kable-split\\s*\\{[^}]*break-inside: auto;")
  # The first row breaks where it is: a new page before it hid the caption (code-check round 3).
  expect_match(css, "tbody > tr\\.chf-kable-split:first-child\\s*\\{[^}]*break-before: auto;")
})

# A caption of several pieces: the browser lifts the tables around the rows' out empty, each as
# wide as its caption's longest word, so a piece wraps a word or two a line (Chrome 157: 225 px
# for these two pieces, measured under kableExtra's 16 px caption, so the type is mocked back to it).
test_that("each lifted piece of a caption wraps at its longest word", {
  h <- paged_html(read_pscis()[1:5, ], 9, caption_text = c(
    "Stream crossings assessed in 2019 on the Parsnip and Crooked rivers, by site",
    "and their result."
  ))
  local({
    local_mocked_bindings(chf_kable_type = function() {
      list(line_height = 1.3, caption_px = 16, caption_bold = FALSE)
    })
    expect_lt(abs(chf_kable_height(h, 40 / 3, 589.23)$caption - 225.3), 2 * 20.8)
  })
  # In chef's type a caption on one line is 1.3 times 12 px.
  one <- paged_html(read_pscis()[1:5, ], 9, caption_text = "One piece of caption.")
  expect_equal(chf_kable_height(one, 9, 589.23)$caption, 1.3 * 12)
})

# The guard #7 asks for: count every row in the printed PDF. The CSS is not the proof,
# since paged.js dropped a row under the same rule in flextable (research/table-pdf-page-breaks.md).
test_that("the 120-row table prints to the paged PDF with every row and a numbered caption", {
  skip_without_print()
  tab <- read_pscis()
  pdf <- render_chf_kable(tab, "paged")
  expect_identical(ids_missing(pdf, tab), character(0))
  expect_identical(rows_split(pdf, tab), 0L)
  # Rows fit below the caption on the page the table starts on, so chf_kable.js leaves it there
  # (#34 moves a table only when no row would stay on that page).
  pages <- pdftools::pdf_text(pdf)
  expect_identical(which(grepl("Table [0-9]+(\\.[0-9]+)?: PSCIS", pages)), which(grepl("lists the crossings", pages)))
  txt <- output_text(pdf)
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing assessments")
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? lists the crossings")
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
  expect_no_match(txt, "??", fixed = TRUE)
  expect_no_match(txt, "@ref", fixed = TRUE)
  # At the default 9 px the table fits its page (#10), so nothing warns and no word breaks.
  expect_no_match(txt, "text block", fixed = TRUE)
})

# rows_split() on the words `words` in place of the PDF's own: a split that Chrome did not print.
split_as <- function(pdf, tab, words) {
  local_mocked_bindings(pdf_data = function(...) words, .package = "pdftools")
  suppressMessages(rows_split(pdf, tab))
}

# A split can move any part of a row, whichever words the rows share (#89), so a line is moved to the
# next page, or a word added there, at every page boundary; then a line skips a page, and the first
# page loses one.
test_that("rows_split() sees any line of a row that prints on another page", {
  skip_without_print()
  tab <- read_pscis()
  pdf <- render_chf_kable(tab, "paged")
  words <- pdftools::pdf_data(pdf)
  expect_identical(rows_split(pdf, tab), 0L)

  pages <- ids_printed(pdf, tab)$pages
  expect_identical(pages, seq(min(pages), max(pages)))
  expect_gt(length(pages), 2)
  ids <- as.character(tab[["stream crossing id"]])
  left <- min(unlist(lapply(words, function(w) w$x[w$text %in% ids]))) + 80
  margin <- 30 / 25.4 * 72
  # The last line a page prints of the table, above the page number.
  last_line <- function(p) words[[p]]$y == max(words[[p]]$y[words[[p]]$y < 792 - margin])
  drop_last <- function(w, p) {
    w[[p]] <- w[[p]][!last_line(p), ]
    w
  }
  # `line` printed just above the first id of page `q`.
  add_above <- function(w, q, line) {
    line$y <- min(w[[q]]$y[w[[q]]$text %in% ids & w[[q]]$x <= left]) - 1L
    w[[q]] <- rbind(w[[q]], line)
    w
  }
  a_word <- function(text) {
    line <- words[[pages[1]]][1, ]
    line$text <- text
    line
  }
  expect_true(any(grepl("width", names(tab))))
  for (q in pages[-1]) {
    at <- paste("page", q)
    moved <- words[[q - 1]][last_line(q - 1), ]
    expect_gt(split_as(pdf, tab, add_above(drop_last(words, q - 1), q, moved)), 0, label = paste("a moved line,", at))
    expect_gt(split_as(pdf, tab, add_above(words, q, a_word("width"))), 0, label = paste("a header word,", at))
    expect_gt(split_as(pdf, tab, add_above(words, q, a_word("7"))), 0, label = paste("a digit,", at))
  }
  # A line that skips a page: it prints two pages on, and the page between is whole.
  for (q in pages[-c(1, length(pages))]) {
    moved <- words[[q - 1]][last_line(q - 1), ]
    expect_gt(split_as(pdf, tab, add_above(drop_last(words, q - 1), q + 1, moved)), 0,
              label = paste("a line moved past page", q))
  }
  # A line of the first page printed nowhere: only that page's own balance sees it.
  expect_identical(split_as(pdf, tab, drop_last(words, pages[1])), 1L)

  # With nothing to balance from it stops: 0 would read as no split.
  without <- function(x) {
    lapply(words, function(w) {
      w$text[w$text %in% x] <- "x"
      w
    })
  }
  expect_error(split_as(pdf, tab, without(ids)), "no id of the table")
  expect_error(split_as(pdf, tab, without("After")), "After the table")
})

test_that("rows_split() balances a table that ends on its first page", {
  skip_without_print()
  tab <- read_pscis()[1:5, ]
  pdf <- render_chf_kable(tab, "paged")
  words <- pdftools::pdf_data(pdf)
  p <- ids_printed(pdf, tab)$pages
  expect_length(p, 1)
  expect_identical(rows_split(pdf, tab), 0L)
  # Its last line, above the closing sentence on the same page, printed nowhere.
  w <- words[[p]]
  end <- w$y[w$text == "After"]
  expect_length(end, 1)
  words[[p]] <- w[w$y != max(w$y[w$y < end]), ]
  expect_identical(split_as(pdf, tab, words), 1L)
})

# The positive control that Chrome prints: rows allowed to break, over chef's rule that keeps them
# whole.
test_that("rows_split() sees rows that split in a printed PDF", {
  skip_without_print()
  tab <- read_pscis()
  pdf <- render_chf_kable(tab, "paged", js = TRUE,
                          css = ".chf-kable tr { break-inside: auto !important; }")
  expect_gt(suppressMessages(rows_split(pdf, tab)), 0)
})

# What pandoc or a font changes between the table and the PDF. Neither test table holds a quote, a
# dash or an ellipsis, so no print test reaches these.
test_that("text_fold() reads a cell and its print as the same text", {
  expect_identical(text_fold("\u201cA\u201d \u2018b\u2019 2\u20133 c\u2014d\u2026 e.g.\u00a0f \ufb01sh"),
                   "\"A\"'b'2--3c---d...e.g.ffish")
  expect_identical(text_fold(c("\"A\" 'b'", "2--3\nc---d... e.g. f fish")), "\"A\"'b'2--3c---d...e.g.ffish")
})

# Chrome on Linux writes scratch directories (com.google.Chrome.*) into $TMPDIR, and
# chrome_print() kills it before it can remove them. R CMD check points $TMPDIR at the
# directory it then reports as detritus (#16). The test gives the render a $TMPDIR of its
# own, so it needs no snapshot and no other test or browser session writes there, and
# asserts the directory is empty, whichever browser find_chrome() picked and whatever it
# names its directories. That is stricter than the check, which lists only names without a
# leading dot and skips Rtmp* directories. macOS Chrome writes to its per-user temp
# directory whatever $TMPDIR says, so there the test proves nothing and is skipped.
test_that("a paged print leaves nothing in the temp directory", {
  skip_without_print()
  skip_if_not(Sys.info()[["sysname"]] == "Linux", "only Linux Chrome writes into $TMPDIR")
  tmp <- withr::local_tempdir("tmpdir-")
  withr::local_envvar(TMPDIR = tmp)
  pdf <- render_chf_kable(read_pscis()[1:5, ], "paged")
  expect_true(file.exists(pdf))
  expect_identical(list.files(tmp, all.files = TRUE, no.. = TRUE), character(0))
})

# macOS Chrome writes its scratch (a singleton dir, fetcher dirs, scoped_dir* and hidden
# component .crx files, five entries a print) into the per-user temp dir whatever $TMPDIR says,
# and chrome_print() kills it before it removes them (#32). The helper points
# MAC_CHROMIUM_TMPDIR at a directory of its own. The per-user dir is shared with every other
# Chrome on the machine, so the test lists only the names Chromium-based browsers give their
# scratch, and runs only where a person reads its result: another Chrome writing there during the
# print would turn it red without any fault in chef.
test_that("a paged print on macOS leaves nothing in the per-user temp directory", {
  skip_without_print()
  skip_on_ci()
  skip_if_not(Sys.info()[["sysname"]] == "Darwin", "only macOS Chrome writes to its per-user dir")
  user_tmp <- system2("getconf", "DARWIN_USER_TEMP_DIR", stdout = TRUE)
  chrome_scratch <- function() {
    grep("^\\.?(com\\.google\\.Chrome|org\\.chromium\\.Chromium|com\\.microsoft\\.Edge)|^scoped_dir",
         list.files(user_tmp, all.files = TRUE, no.. = TRUE), value = TRUE)
  }
  # And the directory the helper gives Chrome is gone, socket and all.
  helper_dirs <- function() list.files("/tmp", pattern = "^chef-")
  before <- chrome_scratch()
  before_helper <- helper_dirs()
  pdf <- render_chf_kable(read_pscis()[1:5, ], "paged")
  expect_true(file.exists(pdf))
  expect_identical(setdiff(chrome_scratch(), before), character(0))
  expect_identical(setdiff(helper_dirs(), before_helper), character(0))
})

# #1's table at 12 px hung chrome_print(). chf_kable() now warns and lets its words break,
# so it prints. A warning raised inside the render reaches only the document, so the test
# reads it there. Its ids break mid-number, so they cannot be counted.
test_that("the table that hung at 12 px prints, with the warning in the document", {
  skip_without_print()
  withr::local_options(chef.font_paged = 12)
  pdf <- render_chf_kable(read_pscis(), "paged")
  expect_gt(pdftools::pdf_info(pdf)$pages, 1)
  # knitr prints the warning as output, wrapping it with "## " at the start of each line.
  txt <- gsub(" ## ", " ", output_text(pdf), fixed = TRUE)
  expect_match(txt, "needs at least [0-9]+ px for its header and widest row")
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing assessments")
})

# #50's done-when. At 11 px the 13-column table is marked too wide, and its last page holds only
# its long last comments: rows 119 and 120 when every word could break, row 120 alone once each cell
# has its floor. When every word could break, every column but the comment printed one or two
# characters wide there, header included ("str / ea / m"). The header's
# words on that page are read in order, which is the order Chrome writes them, and each label's
# extent is its column's printed width, at least a few characters wide.
# The check of the test below, on the PDF `pdf` of the 13-column table `tab` at 11 px.
expect_readable_last_page <- function(pdf, tab) {
  words <- pdftools::pdf_data(pdf)
  norm <- function(x) gsub("[\\s ]+", " ", paste(x, collapse = " "), perl = TRUE)
  last <- max(which(vapply(words, function(w) "After" %in% w$text, logical(1))))
  w <- words[[last]]
  # The premise: of every row, only rows 119 or 120, or both, open their comment on that page. The
  # ids cannot carry it, since they break mid-number in a table marked too wide.
  opening <- vapply(strsplit(tab[["assessment comment"]], "\\s+"), function(x) {
    paste(utils::head(x, 6), collapse = " ")
  }, character(1))
  page_text <- norm(w$text)
  on_page <- which(vapply(opening, function(o) grepl(o, page_text, fixed = TRUE), logical(1)))
  expect_gt(length(on_page), 0)
  expect_true(all(on_page %in% 119:120), info = paste(on_page, collapse = ", "))
  # The header: the words below the top margin and above the page's first comment line.
  first <- strsplit(opening[min(on_page)], " ")[[1]]
  at <- which(w$text == first[2] & c(w$text[-1], "") == first[3])[1]
  margin_pt <- 30 / 25.4 * 72
  hd <- w[w$y >= margin_pt - 1 & w$y < w$y[at] - 1, ]
  # poppler reads the header a line at a time across the columns, so the words are grouped by
  # column instead: boxes that overlap across the page share a column, and the groups, left to
  # right, are joined until their words, top to bottom, spell the next label. Columns are 4 px
  # apart, so no group crosses one.
  hd <- hd[order(hd$x), ]
  group <- integer(nrow(hd))
  right <- -Inf
  for (i in seq_len(nrow(hd))) {
    if (hd$x[i] > right) {
      group[i] <- max(group) + 1L
      right <- hd$x[i] + hd$width[i]
    } else {
      group[i] <- max(group)
      right <- max(right, hd$x[i] + hd$width[i])
    }
  }
  labels <- gsub("\\s+", "", names(tab))
  spelled <- function(rows) paste(hd$text[rows][order(hd$y[rows], hd$x[rows])], collapse = "")
  groups <- split(seq_len(nrow(hd)), group)
  g <- 1
  extent <- numeric(length(labels))
  for (i in seq_along(labels)) {
    rows <- integer()
    while (g <= length(groups) && nchar(spelled(rows)) < nchar(labels[i])) {
      rows <- c(rows, groups[[g]])
      g <- g + 1
    }
    expect_identical(spelled(rows), labels[i])
    extent[i] <- max(hd$x[rows] + hd$width[rows]) - min(hd$x[rows])
  }
  expect_gt(g, length(groups))
  expect_true(all(extent >= 15), info = paste(names(tab), round(extent, 1), collapse = "; "))
}

test_that("in a table marked too wide every column stays readable on a page of a few long rows", {
  skip_without_print()
  withr::local_options(chef.font_paged = 11)
  tab <- read_pscis()
  pdf <- render_chf_kable(tab, "paged")
  expect_readable_last_page(pdf, tab)
})

# The same table when chef's estimate misses its width (chef.width_paged far too large): the browser
# finds it too wide, lets its words break and gives each cell the same floor chf_kable() would have
# (#48, #50). Kept unwrapped, a header too wide hung chrome_print(), and a row too wide printed past
# the margin.
test_that("a table too wide that the estimate misses wraps with its floor, with a warning from the print", {
  skip_without_print()
  withr::local_options(chef.font_paged = 11, chef.width_paged = 1e5)
  tab <- read_pscis()
  pdf <- render_chf_kable(tab, "paged", js = TRUE)
  knit_silent(pdf)
  expect_readable_last_page(pdf, tab)
  # Nothing prints past the right margin of the 8.5 in page.
  right <- max(unlist(lapply(pdftools::pdf_data(pdf), function(w) w$x + w$width)))
  expect_lte(right, 8.5 * 72 - 30 / 25.4 * 72 + 1)
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "PSCIS stream crossing assessments.*needs at least [0-9]+ px for its header and widest row")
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

# A row taller than a page hung chrome_print() under the rule that keeps rows whole (#13): with
# the chf-kable-split class it starts a new page and breaks across pages, and the PDF builds. The
# 8,986-character row is far past the threshold, so a font change in CI cannot bring it near.
# The split row's own id is not asserted: a split row is accepted to risk its cells (#13).
# The estimate marked the row at knit time, so chf_kable.js, which marks only what the estimate left
# unmarked, adds nothing and raises no warning of its own at print time (#48; render_chf_kable()
# fails on one): one warning, in the document.
test_that("a row taller than a page prints, with every other id and the end of its comment", {
  skip_without_print()
  tab <- tall_tab(6, "tallrowend")
  pdf <- render_chf_kable(tab, "paged")
  txt <- gsub(" ## ", " ", output_text(pdf), fixed = TRUE)
  expect_match(txt, "tallrowend", fixed = TRUE)
  expect_identical(setdiff(ids_missing(pdf, tab), as.character(tab[["stream crossing id"]][5])),
                   character(0))
  expect_match(txt, "has a row too tall to keep on one page")
})

# Where chef's estimate misses, chf_kable.js measures the table in the browser before paged.js lays
# out the pages, and marks what the estimate left unmarked (#48). `chef.height_paged` and
# `chef.width_paged` set far too large make the estimate miss whatever the fonts on the machine:
# the browser reads the page from `@page`, not from chef's options. Each test checks that the knit
# was silent (knit_silent()), so the mark is the browser's.
test_that("a row too tall that the estimate misses starts a new page, with a warning from the print", {
  skip_without_print()
  withr::local_options(chef.height_paged = 1e5)
  tab <- tall_tab(6, "tallrowend")
  pdf <- render_chf_kable(tab, "paged", js = TRUE)
  txt <- knit_silent(pdf)
  expect_match(txt, "tallrowend", fixed = TRUE)
  expect_identical(setdiff(ids_missing(pdf, tab), as.character(tab[["stream crossing id"]][5])),
                   character(0))
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing assessments.*too tall.*\\(row 5\\)")
})

# #66: a row shares its columns with the rows on its page. The 9-column table's first 20 rows at
# 9 px, row `at` the longest comment twice and `n` more characters of it: alone with the header it
# sits 7.9 (n = 400) or 3.9 (n = 600) lines under the height at which chef splits a row, so neither
# the estimate nor the browser's measure marks it. The next row's stream name is a word of 50
# letters, which widens that column and narrows the comment's, and beside it the tall row no longer
# fits its page. paged.js then cut the page at the tbody and began the next at the table's first
# row, again and again, until chrome_print() timed out (research/table-engine/probe_page_layout.R).
# chf_kable.js starts the overflow after the tall row instead, so it keeps its page, whole.
late_tab <- function(n, at = 5L) {
  tab <- read_pscis()[1:20, c(1:8, 13)]
  long <- tab0_longest()
  tab[["assessment comment"]][at] <- paste(paste(rep(long, 2), collapse = " "), substr(long, 1, n),
                                           "tallrowend")
  tab[["stream name"]][at + 1L] <- strrep("Abcdefghij", 5)
  tab
}
# The print of `tab`, read: row `at` whole on a page it shares with no later row.
expect_row_keeps_page <- function(tab, at) {
  # js = TRUE: the browser's marks are read below, not failed on by the helper.
  pdf <- render_chf_kable(tab, "paged", kable_args = ", font = 9", js = TRUE, env = parent.frame())
  txt <- knit_silent(pdf)
  ids <- as.character(tab[["stream crossing id"]])
  words <- pdftools::pdf_data(pdf)
  page_of <- function(w) which(vapply(words, function(x) w %in% x$text, TRUE))[1]
  # The fixture reached the case: nothing marked the tall row, in R or in the browser, and the row
  # after it starts the next page though it is short enough to have shared the tall row's.
  if (length(chef_js(pdf)) || !identical(page_of(ids[at + 1L]), page_of(ids[at]) + 1L)) {
    fail(paste("fixture did not reach the case: the tall row was marked, or the row after it",
               "shares its page.", paste(chef_js(pdf), collapse = " | ")))
  }
  expect_identical(page_of("tallrowend"), page_of(ids[at]))
  got <- ids_printed(pdf, tab)
  expect_true(all(got$n == 1L), info = paste(names(got$n)[got$n != 1L], collapse = " "))
  expect_identical(diff(got$pages), rep(1L, length(got$pages) - 1L))
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
}

test_that("a row that fits its page alone, and not beside a later row's long word, keeps the page", {
  skip_without_print()
  expect_row_keeps_page(late_tab(400), 5L)
  expect_row_keeps_page(late_tab(600), 5L)
})

# The same on a table's first row, below the chapter's heading, a sentence, the caption and the
# header: row 2's word narrows row 1's column and row 1 leaves the page. The table moves whole to
# the next page (#34), where the same happens with nothing before the table: that page was left
# with a caption and header pagedown hides, and paged.js ended the PDF on the one after. There
# row 1 now keeps the page.
test_that("a first row that fits its page only without the row after it keeps the page", {
  skip_without_print()
  expect_row_keeps_page(late_tab(400, at = 1L), 1L)
})

# A first row too tall for its page breaks where it is, below the caption and header. Given a new
# page as the other tall rows are, it left the caption on a page paged.js hides, and the PDF
# printed no caption (code-check round 3, by hand).
test_that("a first row taller than a page prints with the numbered caption and its end", {
  skip_without_print()
  tab <- tall_tab(0)
  com <- read_pscis()[["assessment comment"]]
  tab[["assessment comment"]][1] <- paste(paste(rep(com[which.max(nchar(com))], 3), collapse = " "),
                                          "tallrowend")
  pdf <- render_chf_kable(tab, "paged")
  txt <- gsub(" ## ", " ", output_text(pdf), fixed = TRUE)
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing assessments")
  expect_match(txt, "tallrowend", fixed = TRUE)
  expect_identical(ids_missing(pdf, tab), character(0))
})

# A web font: paged.js loads the document's fonts only after the hook that measures the tables, so
# chf_kable.js loads them first, or it measures in the fallback font (Plan review for #55; pagedown's
# own default-fonts.css imports a web font for the body). Here the body's font is Courier New, given
# through @font-face from a copy beside the book (embedded in the page), much wider than the
# fallback: the 13-column table's first 20 rows at 9 px are too wide for the page in it, and fit in
# the fallback.
test_that("a table in a web font is measured in that font", {
  skip_without_print()
  ttf <- "/System/Library/Fonts/Supplemental/Courier New.ttf"
  skip_if_not(file.exists(ttf), "no Courier New TTF to load as a web font")
  tab <- read_pscis()[1:20, ]
  pdf <- render_chf_kable(
    tab, "paged",
    css = c("@font-face { font-family: chefwide; src: url('Courier New.ttf'); font-display: block; }",
            "body { font-family: chefwide, serif; }"),
    files = ttf, js = TRUE
  )
  if (!any(grepl("Courier", pdftools::pdf_fonts(pdf)$name))) {
    fail("fixture did not reach the case: the web font did not print")
  }
  knit_silent(pdf)
  right <- max(unlist(lapply(pdftools::pdf_data(pdf), function(w) w$x + w$width)))
  expect_lte(right, 8.5 * 72 - 30 / 25.4 * 72 + 1)
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "needs at least [0-9]+ px for its header and widest row")
})

# The text block the browser measures against is the page content paged.js lays out. paged.js 0.1.43
# narrows it by an `@page` padding and not by an `@page` border, which it writes into a variable it
# does not lay out by (code-check round 1, measured 2026-11-23). The 13-column table's first 20 rows
# at 9 px need about 529 px for the header and widest row (results_browser_fit.csv), which fits the
# 589 px block and not the 509 px one inside a 40 px padding; the estimate, which knows nothing of
# either, lets no word break.
test_that("an @page padding narrows the text block the browser measures against, a border does not", {
  skip_without_print()
  tab <- read_pscis()[1:20, ]
  pdf <- render_chf_kable(tab, "paged", css = "@page { padding: 40px; }", js = TRUE)
  knit_silent(pdf, "width")
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "needs at least [0-9]+ px for its header and widest row, wider than the 509 px")
  # render_chf_kable() fails on a warning from chf_kable.js: nothing is marked.
  render_chf_kable(tab, "paged", css = "@page { border: 40px solid #000; }")
})

# A table inside a bordered parent has the parent's content width to fit in, not the text block's:
# the browser's measure reads the parent's client width (inside its borders) less its padding. With
# the border box it counted the borders as room, and a table between the two widths went unmarked
# (code-check round 3). Here the chapter's section has 40 px borders at each side, leaving 509 px; the
# 13-column table's first 20 rows at 9 px need about 529 px for the header and widest row.
test_that("a table in a bordered parent is measured against the width inside the borders", {
  skip_without_print()
  tab <- read_pscis()[1:20, ]
  pdf <- render_chf_kable(tab, "paged", css = ".level1 { border-left: 40px solid #ccc; border-right: 40px solid #ccc; }",
                          js = TRUE)
  knit_silent(pdf, "width")
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "needs at least [0-9]+ px for its header and widest row, wider than the 509 px")
  # Nothing in the text block prints past the inside of the right border (30 mm margin, then 30 pt of
  # border); the page number and running heads sit in the margins, outside the section.
  top <- 30 / 25.4 * 72
  right <- max(unlist(lapply(pdftools::pdf_data(pdf), function(x) {
    x <- x[x$y > top & x$y < 792 - top, ]
    x$x + x$width
  })))
  expect_lte(right, 8.5 * 72 - top - 30 + 1)
})

# A table's own side margins take room too: the browser's measure adds them to the table's width
# (code-check round 4, where a report's 70 px left margin printed the table past the margin and 120 px
# hung the print, both without a warning). kableExtra writes `margin-left: auto` inline on the table,
# so a report's rule needs `!important`. The 13-column table's first 20 rows at 9 px need about 529 px
# for the header and widest row; with 70 px of margin, 599 of the 589 px block.
test_that("a table's own side margins count against the width it has", {
  skip_without_print()
  tab <- read_pscis()[1:20, ]
  pdf <- render_chf_kable(tab, "paged", css = ".chf-kable { margin-left: 70px !important; }", js = TRUE)
  knit_silent(pdf, "width")
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "needs at least [0-9]+ px for its header and widest row, wider than the 589 px")
  top <- 30 / 25.4 * 72
  right <- max(unlist(lapply(pdftools::pdf_data(pdf), function(x) {
    x <- x[x$y > top & x$y < 792 - top, ]
    x$x + x$width
  })))
  expect_lte(right, 8.5 * 72 - top + 1)
})

# A table R wrapped whose floor does not fit the page the browser reads: chf_kable.js narrows R's
# floor, which it finds by the value R writes on the table tag (data-chf-floor), not on a header
# cell. A table with no header (col.names = NULL) has none, and R's floor stayed, printing past the
# margin (code-check round 2, measured). Here R wraps the 13-column table's first 20 rows at 9 px
# for a 350 px block, and the page is 4 in wide with 10 mm margins, a 308 px block.
test_that("a table with no header that R wrapped has its floor narrowed to the page", {
  skip_without_print()
  withr::local_options(chef.width_paged = 350)
  tab <- read_pscis()[1:20, ]
  pdf <- render_chf_kable(tab, "paged", css = "@page { size: 4in 11in; margin: 10mm; }",
                          kable_args = ", col.names = NULL", js = TRUE)
  txt <- gsub(" ## ", " ", output_text(pdf), fixed = TRUE)
  # The fixture reached the case: R wrapped the table at knit time.
  if (!grepl("for its header and widest row", txt, fixed = TRUE)) {
    fail("fixture did not reach the case: chef's estimate did not wrap the table")
  }
  right <- max(unlist(lapply(pdftools::pdf_data(pdf), function(w) w$x + w$width)))
  expect_lte(right, 4 * 72 - 10 / 25.4 * 72 + 1)
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "needs at least [0-9]+ px for its header and widest row, wider than the 308 px")
})

# Typography the estimate cannot read (research/table-engine/probe_browser_fit.R, re-run for #55): a
# report rule on the cells above chef's own sets a 1.6 line height. Row 5 of the 9-column table at
# 9 px, given the longest comment twice and 600 more characters of it, is estimated at 704 px at
# chef's 1.3, short of the 748 px at which chef marks it; at 1.6 it needs about 912 px of the 829 px
# page. Kept whole, a row too tall for any page hangs the layout (#13).
test_that("a row a report's cell rule makes too tall is marked in the browser, and the print finishes", {
  skip_without_print()
  tab <- pscis_9(tall_tab(2))
  tab[["assessment comment"]][5] <- paste(tab[["assessment comment"]][5], substr(tab0_longest(), 1, 600),
                                          "tallrowend")
  pdf <- render_chf_kable(
    tab, "paged",
    css = "body .chf-kable-paged.chf-kable-paged > tbody > tr > td { line-height: 1.6; }",
    js = TRUE
  )
  txt <- knit_silent(pdf)
  expect_match(txt, "tallrowend", fixed = TRUE)
  expect_identical(setdiff(ids_missing(pdf, tab), as.character(tab[["stream crossing id"]][5])),
                   character(0))
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "too tall.*\\(row 5\\)")
})

# Georgia on A4, with chef's options naming A4's text block as ?chf_kable asks: the 13-column table's
# first 20 rows at 9 px, row 5 given the longest comment, need about 579 px for the header and widest
# row against 567, where the estimate (Helvetica's widths) reads 547 px and lets no word break.
test_that("a table another font makes too wide is wrapped in the browser", {
  skip_without_print()
  mm <- 96 / 25.4
  withr::local_options(chef.width_paged = 150 * mm, chef.height_paged = 237 * mm)
  tab <- tall_tab(1)
  pdf <- render_chf_kable(
    tab, "paged",
    css = c("@page { size: A4; margin: 30mm; }", "body { font-family: Georgia, serif; }"),
    js = TRUE
  )
  fonts <- pdftools::pdf_fonts(pdf)$name
  skip_if_not(any(grepl("Georgia", fonts)), "Georgia is not installed")
  # The estimate marks row 5 too tall at A4's width; the width is what it misses.
  knit_silent(pdf, "width")
  right <- max(unlist(lapply(pdftools::pdf_data(pdf), function(w) w$x + w$width)))
  expect_lte(right, 210 / 25.4 * 72 - 30 / 25.4 * 72 + 1)
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "needs at least [0-9]+ px for its header and widest row, wider than the 567 px")
})

# A table that starts low on a page, whose first row does not fit below the caption and header
# (#34): kept whole, the row moved to the next page alone, pagedown hid the caption and header left
# behind (its hideEmptyTables()), and the PDF printed no caption. chf_kable.js, a paged.js handler
# in the same dependency as the stylesheet, moves the table whole instead
# (research/table-engine/probe_caption_low.R).
test_that("the dependency carries the paged.js handler, which waits for paged.js", {
  dep <- chf_kable_dependency()
  expect_identical(dep$script, "chf_kable.js")
  expect_identical(dep$stylesheet, "chf_kable.css")
  # Shiny serves the dependency's whole directory, whatever all_files says, so it holds only these.
  expect_setequal(list.files(dep$src$file, recursive = TRUE, all.files = TRUE),
                  c("chf_kable.css", "chf_kable.js"))
  js <- paste(readLines(file.path(dep$src$file, dep$script)), collapse = "\n")
  # The dependency joins the web book too, where paged.js is absent.
  expect_match(js, "if (typeof window === \"undefined\" || !window.Paged", fixed = TRUE)
  expect_match(js, "registerHandlers", fixed = TRUE)
  # The browser's measure of each table before paged.js lays out the pages (#48).
  expect_match(js, "beforeParsed(content)", fixed = TRUE)
  expect_true(file.exists(file.path(dep$src$file, dep$stylesheet)))
})

# Row 1 of the first 20 rows given 1,025 characters of the longest comment: too tall to fit the
# space left low on a page, short enough that chef does not mark it too tall (#13).
low_tab <- function() {
  tab <- read_pscis()[1:20, ]
  tab[["assessment comment"]][1] <- paste(substr(tab0_longest(), 1, 1025), "rowoneend")
  tab
}

# A spacer, not prose, places the table, sized from chef's own estimate of the caption, header and
# row 1, so the space left below it holds the caption and header and half of row 1. Prose lost the
# caption in windows a paragraph wide, which other fonts would move.
low_before <- function(tab) {
  h <- chf_kable_height(paged_html(tab, 9, caption_text = "PSCIS stream crossing assessments."),
                        9, 589)
  # 829 px of text block, about 150 px of chapter heading and the sentence before the spacer.
  spacer <- 829 - 150 - (h$caption + h$head[1] + h$rows[1] / 2)
  list(lines = c(sprintf("<div style=\"height: %.0fpx;\"></div>", spacer), "", "Spacermarker.", ""),
       need = h$caption + h$head[1], need_row = h$caption + h$head[1] + h$rows[1])
}

test_that("a table starting low on a page keeps its numbered caption", {
  skip_without_print()
  tab <- low_tab()
  b <- low_before(tab)
  pdf <- render_chf_kable(tab, "paged", before = b$lines)
  words <- pdftools::pdf_data(pdf)
  page_of <- function(w) which(vapply(words, function(x) w %in% x$text, TRUE))[1]
  # The fixture reached the case: below the marker, in px, room for the caption and header but
  # not for row 1 as well. The page's text block ends 30 mm above its foot (792 pt tall).
  mk <- words[[page_of("Spacermarker.")]]
  mk <- mk[mk$text == "Spacermarker.", ]
  room <- (792 - 30 / 25.4 * 72 - (mk$y + mk$height)) * 4 / 3
  if (!(room > b$need && room < b$need_row)) {
    fail(sprintf("fixture did not reach the case: %.0f px below the marker, need %.0f to %.0f",
                 room, b$need, b$need_row))
  }
  txt <- pdftools::pdf_text(pdf)
  cap <- vapply(gregexpr("Table [0-9]+(\\.[0-9]+)?: PSCIS", txt), function(m) sum(m > 0), 1L)
  expect_identical(sum(cap), 1L)
  id1 <- as.character(tab[["stream crossing id"]][1])
  # The caption prints on row 1's page, the page after the marker: the table moved whole.
  expect_identical(which(cap > 0), page_of(id1))
  expect_identical(page_of(id1), page_of("Spacermarker.") + 1L)
  expect_identical(ids_missing(pdf, tab), character(0))
  expect_identical(rows_split(pdf, tab), 0L)
  expect_match(output_text(pdf), "Table [0-9]+(\\.[0-9]+)? again")
})

# A heading kept with the table by `break-after: avoid` moves with it, and the table of contents
# and the running heads must name the page it prints on. Moved after paged.js's own handlers had
# read the page, the heading kept its old page in both (code-check round 3); chf_kable.js moves it
# while paged.js finds the page's overflow, before they read the page.
test_that("a heading that moves with the table keeps its page in the contents and running heads", {
  skip_without_print()
  tab <- low_tab()
  b <- low_before(tab)
  pdf <- render_chf_kable(tab, "paged", before = c(b$lines, "## Crossingsheading", ""), toc = TRUE)
  words <- pdftools::pdf_data(pdf)
  top <- 30 / 25.4 * 72
  bottom <- 792 - top
  # Pages where `w` prints in the text block, and in the running head above it.
  body_pages <- function(w) which(vapply(words, function(x) any(x$text == w & x$y > top & x$y < bottom), TRUE))
  head_pages <- function(w) which(vapply(words, function(x) any(x$text == w & x$y < top), TRUE))
  # The contents come before the chapter, so the first page with "Results" in its text is theirs.
  toc_page <- body_pages("Results")[1]
  # The number at the end of the table of contents line that holds `w`.
  toc_number <- function(w) {
    x <- words[[toc_page]]
    line <- x[abs(x$y - x$y[x$text == w][1]) < 2, ]
    as.integer(utils::tail(line$text[grepl("^[0-9]+$", line$text)], 1))
  }
  heading <- setdiff(body_pages("Crossingsheading"), toc_page)
  mk <- body_pages("Spacermarker.")
  # The fixture reached the case: the heading and the table moved to the page after the marker.
  if (!identical(heading, mk + 1L)) fail("fixture did not reach the case: the heading did not move")
  stopifnot(toc_page < mk)
  chapter <- body_pages("lists")
  expect_identical(toc_number("Crossingsheading") - toc_number("Results"), heading - chapter)
  expect_false(mk %in% head_pages("Crossingsheading"))
  txt <- pdftools::pdf_text(pdf)
  expect_match(txt[heading], "Table [0-9]+(\\.[0-9]+)?: PSCIS")
})

# The same with less room below the heading than the caption needs, so the table tag itself is the
# first thing past the page's end, and no part of the table is on the page. The first remedy for
# #38 gave the table tag a `display`; paged.js then wrote the heading's rule on the table, started
# this overflow at the heading, and chf_kable.js, finding no table at the overflow's start, did
# nothing: the heading's section stayed behind, and the contents gave the heading the page before
# its own (code-check round 1). The fixtures above leave room for the caption and cannot reach it.
test_that("a heading with no room for the caption below it moves with the table, and the contents name its page", {
  skip_without_print()
  tab <- low_tab()
  pdf <- render_chf_kable(tab, "paged", toc = TRUE,
                          before = c("<div style=\"height: 635px;\"></div>", "", "Spacermarker.", "",
                                     "## Crossingsheading", ""))
  words <- pdftools::pdf_data(pdf)
  top <- 30 / 25.4 * 72
  bottom <- 792 - top
  body_pages <- function(w) which(vapply(words, function(x) any(x$text == w & x$y > top & x$y < bottom), TRUE))
  toc_page <- body_pages("Results")[1]
  toc_number <- function(w) {
    x <- words[[toc_page]]
    line <- x[abs(x$y - x$y[x$text == w][1]) < 2, ]
    as.integer(utils::tail(line$text[grepl("^[0-9]+$", line$text)], 1))
  }
  # The fixture reached the case: below the marker, in px, room for the heading (about 45 px) and
  # not for the caption below it as well (about 76 px); measured at 61 px.
  mk_page <- body_pages("Spacermarker.")
  mk <- words[[mk_page]]
  mk <- mk[mk$text == "Spacermarker.", ]
  room <- (bottom - (mk$y + mk$height)) * 4 / 3
  if (!(room > 48 && room < 73)) {
    fail(sprintf("fixture did not reach the case: %.0f px below the marker, need 48 to 73", room))
  }
  heading <- setdiff(body_pages("Crossingsheading"), toc_page)
  expect_identical(heading, mk_page + 1L)
  expect_identical(ids_printed(pdf, tab)$pages[1], mk_page + 1L)
  expect_identical(toc_number("Crossingsheading") - toc_number("Results"), heading - body_pages("lists"))
})

# A section's heading moves with a subsection that opens straight below it, and both with the
# table: the heading steps and the section steps alternate (code-check round 4, where the outer
# heading was left alone at the foot of the page).
test_that("nested headings right before a table starting low on a page move with it", {
  skip_without_print()
  tab <- low_tab()
  b <- low_before(tab)
  pdf <- render_chf_kable(tab, "paged", before = c(b$lines, "## Aheading", "", "### Bheading", ""))
  words <- pdftools::pdf_data(pdf)
  top <- 30 / 25.4 * 72
  body_page <- function(w) which(vapply(words, function(x) any(x$text == w & x$y > top), TRUE))[1]
  mk <- body_page("Spacermarker.")
  expect_identical(body_page("Aheading"), mk + 1L)
  expect_identical(body_page("Bheading"), mk + 1L)
  txt <- pdftools::pdf_text(pdf)
  expect_match(txt[mk + 1L], "Table [0-9]+(\\.[0-9]+)?: PSCIS")
})

# What a table printed once looks like: one numbered caption, on row 1's page; each id once; and the
# table's pages in a row, with no page between them. With `heading`, a word of the heading right
# before the table, the heading prints on the page before row 1's: the fixture reached the case
# where the headings open the page and the table moves without them.
expect_printed_once <- function(pdf, tab, heading = NULL) {
  pages <- pdftools::pdf_text(pdf)
  cap <- vapply(gregexpr("Table [0-9]+(\\.[0-9]+)?: PSCIS", pages), function(m) sum(m > 0), 1L)
  got <- ids_printed(pdf, tab)
  if (!is.null(heading)) {
    # In the text block: the running head repeats a chapter's title on its later pages.
    top <- 30 / 25.4 * 72
    at <- which(vapply(pdftools::pdf_data(pdf), function(x) any(x$text == heading & x$y > top), TRUE))
    if (!identical(at, got$pages[1] - 1L)) {
      fail("fixture did not reach the case: the heading is not on the page before the table's")
    }
  }
  expect_identical(sum(cap), 1L)
  expect_identical(which(cap > 0), got$pages[1])
  expect_true(all(got$n == 1L), info = paste(names(got$n)[got$n != 1L], collapse = " "))
  expect_identical(diff(got$pages), rep(1L, length(got$pages) - 1L))
}

# chf_kable.js moves only when something prints before what moves: otherwise the next page would
# start where this one did, and paged.js would end the whole layout there, dropping everything
# after the table without an error (code-check round 4). Here the chapter heading and three
# headings below it open the page right before the table: with them, the caption, the header and
# row 1 do not fit the page, though without them they would, and nothing prints before them. The
# headings stay and the table moves alone to the next page. Left below them, the part of the table
# on their page held no row, pagedown hid it, and the caption printed nowhere (#38).
test_that("a table whose headings open the page moves alone, and keeps its caption", {
  skip_without_print()
  tab <- read_pscis()[1:20, ]
  tab[["assessment comment"]][1] <- substr(paste(tab0_longest(), tab0_longest()), 1, 1470)
  pdf <- render_chf_kable(tab, "paged", intro = FALSE,
                          before = c("## Aheading", "", "### Bheading", "", "#### Cheading", ""))
  txt <- gsub(" ## ", " ", output_text(pdf), fixed = TRUE)
  # Row 1 is not marked too tall, so the case is reached only by the headings.
  expect_no_match(txt, "too tall to keep on one page", fixed = TRUE)
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
  expect_printed_once(pdf, tab, heading = "Cheading")
})

# #38: the chapter's heading right before the table, row 1 about 690 px tall. Alone it fits below
# the heading, caption and header; beside row 2 it came out taller and did not, and it left the page
# with its tbody (#66's fault on a table below a heading). The part left behind held no row, so
# pagedown hid the caption; and the paragraph after the table, kept with the table by the
# heading's rule (the test below), started the table again: rows 1 to 3 printed twice, after a blank
# page. Now the table moves alone to the next page, where row 1 fits beside row 2, and the heading
# stays.
test_that("a table right after its chapter's heading prints once, with its caption", {
  skip_without_print()
  tab <- read_pscis()[1:20, ]
  tab[["assessment comment"]][1] <- substr(paste(rep(tab0_longest(), 2), collapse = " "), 1, 1630)
  pdf <- render_chf_kable(tab, "paged", intro = FALSE)
  expect_no_match(gsub(" ## ", " ", output_text(pdf), fixed = TRUE), "too tall to keep on one page",
                  fixed = TRUE)
  expect_printed_once(pdf, tab, heading = "Results")
})

# #38: a level-2 heading right before the table at the start of a chapter. paged.js 0.1.43 sets
# aside every element with a style attribute that names no display, the table kableExtra styles
# among them, so the heading's `break-after: avoid` skipped the table and landed on the paragraph
# after it. Here that paragraph is the first thing past the end of the table's second page:
# paged.js kept it with the table, by starting the next page at the table's start, which left that
# page blank and printed the caption and rows 1 to 3 again (probe_page_layout.R, h2_plain_styled:
# no chef in the page). chf_kable.js takes the heading's rule off the paragraph once paged.js has
# written it.
test_that("a table after a heading, whose next paragraph starts a page, prints once", {
  skip_without_print()
  tab <- low_tab()
  pdf <- render_chf_kable(tab, "paged", before = c("## Crossingsheading", ""))
  words <- pdftools::pdf_data(pdf)
  # The fixture reached the case: the paragraph after the table is the first text on its page.
  top <- 30 / 25.4 * 72
  after <- max(which(vapply(words, function(x) any(x$text == "After"), TRUE)))
  first <- words[[after]][words[[after]]$y > top, ]
  if (!identical(first$text[which.min(first$y)], "After")) {
    fail("fixture did not reach the case: the paragraph after the table does not start its page")
  }
  expect_printed_once(pdf, tab)
  expect_match(output_text(pdf), "Table [0-9]+(\\.[0-9]+)? again")
})

# The same when the table closes its section and the next section's heading follows: paged.js
# gives the first heading's rule to the next element it has not set aside wherever that sits, here
# the next section, an ancestor's sibling of the table. With the rule left there, paged.js
# restarted the section that holds the table (code-check round 2: no test reached the climb).
test_that("a table that closes its section, before the next section's heading, prints once", {
  skip_without_print()
  tab <- low_tab()
  pdf <- render_chf_kable(tab, "paged", before = c("## Crossingsheading", ""),
                          after = c("## Nextheading", ""))
  words <- pdftools::pdf_data(pdf)
  # The fixture reached the case: the next section's heading is the first line on its page.
  top <- 30 / 25.4 * 72
  at <- which(vapply(words, function(x) any(x$text == "Nextheading" & x$y > top), TRUE))
  first <- words[[at]][words[[at]]$y > top, ]
  if (!"Nextheading" %in% first$text[first$y < min(first$y) + 2]) {
    fail("fixture did not reach the case: the next section's heading does not start its page")
  }
  expect_printed_once(pdf, tab)
  expect_match(output_text(pdf), "Table [0-9]+(\\.[0-9]+)? again")
})

# A rule the report itself puts on the table is left where paged.js wrote it: here the table asks
# to be kept with what follows it, a block too tall for what is left of the page, and moves to the
# next page with it. Taken off, as a heading's rule is, the block would move alone.
test_that("a break-after: avoid of the table's own still keeps the table with what follows it", {
  skip_without_print()
  tab <- read_pscis()[1:6, ]
  tab[["assessment comment"]] <- substr(tab[["assessment comment"]], 1, 200)
  pdf <- render_chf_kable(tab, "paged",
                          css = c(".chf-kable { break-after: avoid; }",
                                  ".tallblock { height: 450px; break-inside: avoid; }"),
                          after = c("<div class=\"tallblock\">Blockmarker</div>", ""))
  words <- pdftools::pdf_data(pdf)
  top <- 30 / 25.4 * 72
  page_of <- function(w) which(vapply(words, function(x) any(x$text == w & x$y > top), TRUE))[1]
  # The fixture reached the case: the block did not fit the chapter's first page.
  if (!identical(page_of("Blockmarker"), page_of("lists") + 1L)) {
    fail("fixture did not reach the case: the block is not on the page after the chapter's first")
  }
  expect_identical(ids_printed(pdf, tab)$pages, page_of("Blockmarker"))
})

# A table a report keeps whole (`break-inside: avoid` on the table, or on its tbody) leaves its
# page as one box when it does not fit what is left of it. Its first row is then off the page, and
# would fit with the others hidden, for a reason that is not its own height: the step that keeps a
# crowded row on its page cut such a table after row 1 (code-check round 2). It moves whole, as it
# did.
expect_moves_whole <- function(rule) {
  tab <- read_pscis()[1:6, ]
  tab[["assessment comment"]] <- substr(tab[["assessment comment"]], 1, 200)
  h <- chf_kable_height(paged_html(tab, 9, caption_text = "PSCIS stream crossing assessments."),
                        9, 589)
  need_row <- h$caption + h$head[1] + h$rows[1]
  need_all <- h$caption + h$head[1] + sum(h$rows)
  # 829 px of text block, about 150 px of chapter heading and the sentence before the spacer.
  spacer <- 829 - 150 - (need_row + 40)
  pdf <- render_chf_kable(tab, "paged", css = rule, env = parent.frame(),
                          before = c(sprintf("<div style=\"height: %.0fpx;\"></div>", spacer), "",
                                     "Spacermarker.", ""))
  words <- pdftools::pdf_data(pdf)
  page_of <- function(w) which(vapply(words, function(x) w %in% x$text, TRUE))[1]
  # The fixture reached the case: below the marker, in px, room for the caption, the header and
  # row 1, and not for the whole table.
  mk <- words[[page_of("Spacermarker.")]]
  mk <- mk[mk$text == "Spacermarker.", ]
  room <- (792 - 30 / 25.4 * 72 - (mk$y + mk$height)) * 4 / 3
  if (!(room > need_row + 10 && room < need_all)) {
    fail(sprintf("fixture did not reach the case: %.0f px below the marker, need %.0f to %.0f",
                 room, need_row + 10, need_all))
  }
  pages <- pdftools::pdf_text(pdf)
  expect_identical(ids_printed(pdf, tab)$pages, page_of("Spacermarker.") + 1L)
  expect_identical(which(grepl("Table [0-9]+(\\.[0-9]+)?: PSCIS", pages)), page_of("Spacermarker.") + 1L)
}
test_that("a table a report keeps whole moves whole, and is not cut after its first row", {
  skip_without_print()
  expect_moves_whole("table { break-inside: avoid; }")
  expect_moves_whole("tbody { break-inside: avoid; }")
})

# The same behind a box that holds no text: the step that moves a table (#34) looks for text before
# the table, finds none and declines, and paged.js's own break moves the table whole. The step
# that keeps a crowded row on its page ran on that decline alone and cut the table after row 1
# (code-check round 4); it now runs only where nothing at all stands before the table.
test_that("a table a report keeps whole moves whole behind a box that holds no text", {
  skip_without_print()
  tab <- read_pscis()[1:6, ]
  tab[["assessment comment"]] <- substr(tab[["assessment comment"]], 1, 200)
  pdf <- render_chf_kable(tab, "paged", intro = FALSE,
                          css = c("table { break-inside: avoid; }",
                                  ".emptybox { break-before: page; height: 680px; }"),
                          before = c("<div class=\"emptybox\"></div>", ""))
  # The fixture reached the case: below the box, 149 px of the 829 px text block, there is room
  # for the caption, the header and row 1, and not for the whole table.
  h <- chf_kable_height(paged_html(tab, 9, caption_text = "PSCIS stream crossing assessments."),
                        9, 589)
  need_row <- h$caption + h$head[1] + h$rows[1]
  if (!(need_row + 10 < 829 - 680 && h$caption + h$head[1] + sum(h$rows) > 829 - 680)) {
    fail(sprintf("fixture did not reach the case: row 1 needs %.0f px of the 149 below the box", need_row))
  }
  got <- ids_printed(pdf, tab)
  pages <- pdftools::pdf_text(pdf)
  words <- pdftools::pdf_data(pdf)
  top <- 30 / 25.4 * 72
  # The chapter's heading, then the box on a page of its own, then the table, whole.
  heading <- which(vapply(words, function(x) any(x$text == "Results" & x$y > top), TRUE))[1]
  expect_identical(got$pages, heading + 2L)
  expect_identical(which(grepl("Table [0-9]+(\\.[0-9]+)?: PSCIS", pages)), got$pages)
  expect_true(all(got$n == 1L))
})

# #40: a first row too tall for any page that chef's estimate says fits (the text block is set far
# too tall) was moved once by chf_kable.js's onOverflow, did not fit the fresh page either, and
# paged.js ended the PDF at that table, losing the caption and every later row. The browser's
# measure now marks it, so it breaks in place below the caption and the rest prints.
test_that("a first row that fits no page and the estimate misses breaks in place, and the rest prints", {
  skip_without_print()
  withr::local_options(chef.height_paged = 1e5)
  tab <- tall_tab(0)
  tab[["assessment comment"]][1] <- paste(paste(rep(tab0_longest(), 2), collapse = " "), "rowoneend")
  pdf <- render_chf_kable(tab, "paged", js = TRUE)
  txt <- knit_silent(pdf)
  expect_identical(ids_missing(pdf, tab), character(0))
  expect_match(txt, "rowoneend", fixed = TRUE)
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
  pages <- pdftools::pdf_text(pdf)
  expect_identical(sum(vapply(gregexpr("Table [0-9]+(\\.[0-9]+)?: PSCIS", pages),
                              function(m) sum(m > 0), 1L)), 1L)
  w <- chef_js(pdf)
  expect_length(w, 1)
  expect_match(w, "PSCIS stream crossing assessments.*too tall.*\\(row 1\\)")
})

# The handler registers with paged.js when its script runs, so the script must come after paged.js
# and pagedown's hooks.js, which pagedown loads together; loaded before them it finds no `Paged`
# and does nothing.
test_that("in the paged PDF's HTML chef's handler loads after pagedown's hooks", {
  skip_without_render()
  html <- render_chf_kable(read_pscis()[1:5, ], "paged", print = FALSE)
  # The page is self-contained: each script's text sits inline, in load order.
  x <- readLines(html, warn = FALSE)
  hooks <- grep("<script>// Hooks for paged.js", x, fixed = TRUE)
  chef <- grep("<script>// chef: in the paged PDF", x, fixed = TRUE)
  expect_length(hooks, 1)
  expect_length(chef, 1)
  expect_lt(hooks, chef)
})

# chef's type in the paged PDF (#46): the caption at 9 pt bold under a 10 pt body, below the report's
# headings, and the table's own line height. kableExtra writes `font-size: initial !important` on
# the caption, which no stylesheet rule beats, so chef removes it there.
test_that("in the paged PDF every table tag carries chef's class and no caption keeps kableExtra's size", {
  local_mocked_bindings(chf_output = function() "paged")
  for (cap in list("One piece.", c("Two", "pieces."))) {
    x <- paste(chf_kable(dat, caption_text = cap), collapse = "\n")
    tags <- regmatches(x, gregexpr("<table\\b[^>]*>", x))[[1]]
    expect_length(tags, length(cap))
    expect_true(all(grepl("chf-kable-paged", tags, fixed = TRUE)))
    expect_no_match(x, "initial !important", fixed = TRUE)
    expect_identical(lengths(regmatches(x, gregexpr("<caption style=\"caption-side: top;\">", x, fixed = TRUE))),
                     length(cap))
  }
})

# Bootstrap 5 sets `table { caption-side: bottom; }`, so on the pkgdown site or a bslib Shiny app
# a scrolling table's caption sat under its last row, out of sight in the scroll box (#60). The
# rule is inline because chef's stylesheet joins only a knit, never a Shiny app.
test_that("every caption chf_kable() writes sits above its table, in every output", {
  for (o in c("web", "shiny", "paged")) {
    local_mocked_bindings(chf_output = function() o)
    for (cap in list("One piece.", c("Two", "pieces."))) {
      x <- paste(chf_kable(dat, caption_text = cap), collapse = "\n")
      tags <- regmatches(x, gregexpr("<caption\\b[^>]*>", x, perl = TRUE))[[1]]
      expect_length(tags, length(cap))
      expect_true(all(grepl("style=\"caption-side: top;", tags, fixed = TRUE)), info = o)
    }
  }
  # On the web, where the table scrolls: the loop above leaves its last output, the paged PDF, mocked.
  local_mocked_bindings(chf_output = function() "web")
  # A pipe kable that kableExtra rebuilds has lost chef's class; its caption moves too.
  x <- paste(chf_kable(dat, caption_text = "Cap.", format = "pipe"), collapse = "\n")
  expect_match(x, "<caption style=\"caption-side: top; font-size: initial !important;\">", fixed = TRUE)
  # In a scroll box, which wraps the table, the caption is still the table's and still on top.
  x <- chf_kable(dat, caption_text = "Cap.", scroll = TRUE)
  expect_true(has_scroll_box(x))
  expect_match(paste(x, collapse = "\n"), "<caption style=\"caption-side: top;", fixed = TRUE)
})

test_that("the web book and Shiny keep kableExtra's caption and take no paged class", {
  for (o in c("web", "shiny")) {
    local_mocked_bindings(chf_output = function() o)
    x <- paste(chf_kable(dat, caption_text = "Cap."), collapse = "\n")
    expect_match(x, "<caption style=\"caption-side: top; font-size: initial !important;\">", fixed = TRUE)
    expect_no_match(x, "chf-kable-paged", fixed = TRUE)
  }
})

# A pipe kable that kableExtra rebuilds has lost chef's class, so chef's caption rule would not
# reach it: it keeps kableExtra's caption size rather than the table's 9 px. LaTeX has no such size.
test_that("a kable without chef's class, or in LaTeX, is left as kableExtra wrote it", {
  local_mocked_bindings(chf_output = function() "paged")
  x <- paste(chf_kable(dat, caption_text = "Cap.", format = "pipe"), collapse = "\n")
  expect_match(x, "initial !important", fixed = TRUE)
  expect_no_match(x, "chf-kable-paged", fixed = TRUE)
  # Its caption is estimated in kableExtra's 16 px, as it prints (code-check round 1).
  expect_equal(chf_kable_height(x, 9, 589)$caption, 1.3 * 16)
  l <- chf_kable(dat, caption_text = "Cap.", font = 9, format = "latex")
  expect_no_match(l, "caption-side", fixed = TRUE)
  local_mocked_bindings(chf_output = function() "web")
  expect_identical(as.character(l),
                   as.character(chf_kable(dat, caption_text = "Cap.", font = 9, format = "latex")))
})

# The stylesheet and the height estimate hold the same type, so the estimate measures what prints.
test_that("the stylesheet sets the caption and line height that chf_kable_type() estimates with", {
  dep <- chf_kable_dependency()
  css <- paste(readLines(file.path(dep$src$file, dep$stylesheet)), collapse = " ")
  # The whole selector inside :where(), so the rule has no specificity and a report's caption rule
  # wins wherever it loads (code-check round 1).
  cap <- regmatches(css, regexpr(":where\\(\\.chf-kable-paged > caption\\)\\s*\\{[^}]*\\}", css))
  cell <- regmatches(css, regexpr("\\.chf-kable-paged\\.chf-kable-paged > tfoot > tr > td\\s*\\{[^}]*\\}", css))
  expect_length(cap, 1)
  expect_length(cell, 1)
  num <- function(rule, prop, unit = "") {
    as.numeric(sub(paste0(".*", prop, ":\\s*([0-9.]+)", unit, ";.*"), "\\1", rule))
  }
  type <- chf_kable_type()
  expect_equal(num(cap, "font-size", "pt") * 4 / 3, type$caption_px)
  expect_identical(grepl("font-weight:\\s*bold;", cap), type$caption_bold)
  expect_equal(num(cap, "line-height"), type$line_height)
  expect_equal(num(cell, "line-height"), type$line_height)
})

test_that("the PDF prints the caption at 9 pt bold and the table's text at 9 px", {
  skip_without_print()
  tab <- read_pscis()[1:10, ]
  pdf <- render_chf_kable(tab, "paged")
  w <- do.call(rbind, pdftools::pdf_data(pdf, font_info = TRUE))
  cap <- w[w$text %in% c("PSCIS", "stream", "crossing", "assessments."), ]
  # The caption's words, not the header's ("stream crossing id"), which print at the table's size.
  cap <- cap[cap$font_size > 8, ]
  expect_gte(nrow(cap), 4)
  expect_equal(cap$font_size, rep(9, nrow(cap)), tolerance = 0.01)
  expect_true(all(grepl("Bold", cap$font_name)))
  id <- w[w$text == as.character(tab[["stream crossing id"]][1]), ]
  expect_equal(id$font_size, 6.75, tolerance = 0.01)
})

test_that("a report's rule on caption sizes a chf_kable() caption", {
  skip_without_print()
  pdf <- render_chf_kable(read_pscis()[1:10, ], "paged", css = "caption { font-size: 14pt; }")
  w <- do.call(rbind, pdftools::pdf_data(pdf, font_info = TRUE))
  cap <- w[w$text == "assessments.", ]
  expect_equal(cap$font_size, 14, tolerance = 0.01)
})

# The report's line height on the body no longer reaches the table, nor does kableExtra's Bootstrap
# table stylesheet (`.table>tbody>tr>td { line-height: 1.42857143 }`), which kableExtra adds when
# the book's index.Rmd lists bookdown::gitbook first (`kableExtra.html.bsTable`; code-check round 3).
# Four line breaks in one cell sit 4 x 1.3 x 6.75 pt = 35.1 pt apart, against 43.2 pt at 1.6 and
# 38.6 pt at Bootstrap's 1.43.
test_that("neither a report's body line height nor kableExtra's Bootstrap rule reaches the cells", {
  skip_without_print()
  tab <- read_pscis()[1:3, ]
  tab[["assessment comment"]][1] <- "lineonemark<br>b<br>c<br>d<br>linefivemark"
  gap <- function(pdf) {
    w <- do.call(rbind, pdftools::pdf_data(pdf))
    w$y[w$text == "linefivemark"] - w$y[w$text == "lineonemark"]
  }
  g <- gap(render_chf_kable(tab, "paged", css = "body { line-height: 1.6; }",
                            kable_args = ", escape = FALSE"))
  expect_length(g, 1)
  expect_gt(g, 33)
  expect_lt(g, 37)
  withr::local_options(kableExtra.html.bsTable = TRUE)
  html <- render_chf_kable(tab, "paged", print = FALSE, kable_args = ", escape = FALSE")
  # The fixture reached the case: kableExtra put its Bootstrap table stylesheet in the book.
  if (!grepl("line-height:1.42857143", paste(readLines(html, warn = FALSE), collapse = "\n"),
             fixed = TRUE)) {
    fail("fixture did not reach the case: no Bootstrap table stylesheet in the book")
  }
  g <- gap(render_chf_kable(tab, "paged", kable_args = ", escape = FALSE"))
  expect_length(g, 1)
  expect_gt(g, 33)
  expect_lt(g, 37)
})

# #51: kableExtra's Bootstrap table stylesheet (the same `kableExtra.html.bsTable` case) pads each cell
# 5 px and the caption 8 px above and below, where chf_kable()'s estimate assumes 1 px and 0, so rows
# printed taller than estimated, and the 13-column table, 605 px wide with Bootstrap's padding, was
# not marked too wide for the 589 px page and hung the layout (research/table-engine/
# probe_browser_fit.R, `bs`). chef's stylesheet now sets the padding it estimates, above Bootstrap's
# rules. render_chf_kable() fails on a warning from chf_kable.js, so the handler cannot be what
# saves these prints. Read from printed positions: one-line rows at 9 px sit 11.7 + 2 + 1 px apart
# under Bootstrap's collapsed borders (11.0 pt) with chef's padding, 17 pt with Bootstrap's. The
# caption sits as far below the sentence above the table as without Bootstrap (Bootstrap's top
# padding moved it 6 pt down), and its header 13 pt below it, where Bootstrap's bottom padding made
# it 19 (measured 2026-11-22). The header's first word is the first "stream" below the caption,
# which holds one too.
bs_table_in <- function(html) {
  grepl("padding:5px", paste(readLines(html, warn = FALSE), collapse = "\n"), fixed = TRUE)
}

test_that("kableExtra's Bootstrap stylesheet does not change the padding chef estimates", {
  skip_without_print()
  tab <- read_pscis()[1:6, 1:3]
  ids <- as.character(tab[["stream crossing id"]])
  place <- function(pdf) {
    w <- do.call(rbind, pdftools::pdf_data(pdf))
    cap <- w$y[w$text == "PSCIS"][1]
    list(pitch = diff(sort(w$y[w$text %in% ids])),
         above = cap - w$y[w$text == "lists"][1],
         cap_to_head = min(w$y[w$text == "stream" & w$y > cap + 1]) - cap)
  }
  plain <- place(render_chf_kable(tab, "paged"))
  withr::local_options(kableExtra.html.bsTable = TRUE)
  # The fixture reached the case: kableExtra put its Bootstrap table stylesheet in the book.
  if (!bs_table_in(render_chf_kable(tab, "paged", print = FALSE))) {
    fail("fixture did not reach the case: no Bootstrap table stylesheet in the book")
  }
  bs <- place(render_chf_kable(tab, "paged"))
  expect_length(bs$pitch, 5)
  expect_true(all(abs(bs$pitch - 11.0) < 0.6), info = paste(round(bs$pitch, 2), collapse = ", "))
  expect_lt(abs(bs$above - plain$above), 1.5)
  expect_lt(bs$cap_to_head, 16)
})

test_that("under kableExtra's Bootstrap stylesheet the 13-column table prints whole at 9 px", {
  skip_without_print()
  withr::local_options(kableExtra.html.bsTable = TRUE)
  tab <- read_pscis()
  if (!bs_table_in(render_chf_kable(tab, "paged", print = FALSE))) {
    fail("fixture did not reach the case: no Bootstrap table stylesheet in the book")
  }
  pdf <- render_chf_kable(tab, "paged")
  txt <- knit_silent(pdf)
  expect_identical(ids_missing(pdf, tab), character(0))
  expect_match(txt, "Table [0-9]+(\\.[0-9]+)? again")
})

# On a Bootstrap 5 page, which puts a caption below its table and gives a bare table no width (#60,
# #62): a scrolling chf_kable() table's caption under 120 rows is out of the scroll box's view; DT's
# own caption printed under its rows; and chf_caption()'s caption, laid out at the width of a table
# with no rows, broke after every word. Read from the printed words' positions, so a caption Chrome
# clips but still writes into the PDF reads as below its rows, not as present.
test_that("on a Bootstrap 5 page every chef caption prints above its table, on one line", {
  skip_without_print()
  pdf <- render_bs5_page(read_pscis(), c(
    "```{r crossings, echo = FALSE}",
    "chef::chf_kable(readRDS('tab.rds'), caption_text = 'Kablecap on top.')",
    "```", "",
    "```{r sites, echo = FALSE}",
    "chef::chf_lt(data.frame(dtalpha = 1:3, dtbeta = c('x', 'y', 'z')),",
    "             caption_text = 'Dtcap on top.')",
    "```", "",
    "```{r note, echo = FALSE}",
    "chef::chf_caption('Notecap reads as one line of text above its table, Noteend.',",
    "                  tip_flag = FALSE, label = 'note')",
    "```"
  ))
  pages <- pdftools::pdf_data(pdf)
  words <- do.call(rbind, Map(function(p, i) {
    if (nrow(p)) data.frame(text = p$text, page = i, y = p$y) else NULL
  }, pages, seq_along(pages)))
  # Where a word holding `w` first prints, as one number that orders by page, then down the page.
  # Outside bookdown the label prints joined to the first word: "(#tab:note)Notecap".
  at <- function(w) {
    hit <- words[grepl(w, words$text, fixed = TRUE), ]
    if (!nrow(hit)) return(NA_real_)
    min(hit$page * 1e5 + hit$y)
  }
  expect_false(is.na(at("Kablecap")))
  expect_lt(at("Kablecap"), at("197380"))
  expect_false(is.na(at("Dtcap")))
  expect_lt(at("Dtcap"), at("dtalpha"))
  # Its first and last words on one line: broken after every word, they were six lines apart.
  expect_false(is.na(at("Notecap")))
  expect_identical(at("Notecap"), at("Noteend."))
})
