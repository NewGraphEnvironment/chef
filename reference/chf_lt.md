# An interactive table for the web book and Shiny

Builds an interactive table with [lt](https://github.com/yihui/lt), the
table a report puts in the web book or a Shiny app:

## Usage

``` r
chf_lt(
  dat,
  caption_text = NULL,
  cols_freeze_left = 3,
  page_length = 10,
  col_align = "center",
  font_size = chf_font(),
  ...
)
```

## Arguments

- dat:

  A data frame.

- caption_text:

  The caption, as one string of HTML, or `NULL` for none. In a bookdown
  knit it is numbered by the chunk's label, which must then be made of
  ASCII letters, digits and `-` (see
  [`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)).

- cols_freeze_left:

  How many columns, from the left, stay in place while the rest scroll
  sideways. `0` freezes none.

- page_length:

  How many rows a page shows at first. The menu offers it first, then 5,
  10, 25, 50 and all.

- col_align:

  How every column is aligned: `"center"`, `"left"` or `"right"`.

- font_size:

  The type size. A number reads as pixels, and a string is used as a CSS
  length, such as `"11px"` or `"0.8em"`. Defaults to
  [`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md),
  the report's size for the output being rendered.

- ...:

  Passed to [`lt::lt()`](https://rdrr.io/pkg/lt/man/lt.html), such as
  `auto_label = TRUE` or `show_types = TRUE`.

## Value

An lt table (class `chf_lt`, then `lt_tbl`), which prints in a knit as
the table.

## Details

- a filter on each column, chosen from its data: a range slider for
  numbers and dates, a checklist for text with at most 10 values, and an
  expression box for other text;

- a CSV download of the rows the filters leave;

- the first `cols_freeze_left` columns frozen while the rest scroll
  sideways;

- a choice of 5, 10, 25 or 50 rows a page, or all of them (drawn `∞`);

- DT's look, as `chf_dt()` had it: bold column labels, a light rule
  round every cell, every other row shaded and the row under the pointer
  highlighted, in shades that follow the page's colours;

- the numbers and column names as the data holds them: lt's
  `auto_format`, which would write 197380 as `197 380`, and its
  `auto_label`, which would show `stream_name` as `stream name`, are
  off.

It replaces `my_dt_table()` from staticimports, which built the table
with DT. The type size comes from
[`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md),
so a report sets it once for `chf_lt()` and
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
together.

`caption_text` gives the table a caption. In a bookdown knit (the web
book or the paged PDF) bookdown numbers it, and a cross-reference to the
chunk's label (`tab:` and the label) refers to it, as for
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md):
the caption is written by
[`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md),
without its tip, in front of the table. Anywhere else, such as a plain R
Markdown page, a Shiny app or the console, the text becomes lt's own
title, unnumbered, as bookdown is not there to number it. In a Quarto
knit it stops with an error, as
[`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)
does. The label is the chunk's, so a chunk draws one captioned table:
two in one chunk would both read as the same number.

The table is an lt table, so lt's functions can be piped onto it:
[`lt::lt_html()`](https://rdrr.io/pkg/lt/man/lt_html.html) to show HTML
in a column's cells,
[`lt::lt_label()`](https://rdrr.io/pkg/lt/man/lt_label.html) to name
columns, [`lt::lt_format()`](https://rdrr.io/pkg/lt/man/lt_format.html)
to format numbers. Pass `auto_label = TRUE` to have lt label the columns
from their names.

In a Shiny app, put
[`chf_lt_output()`](https://www.newgraphenvironment.com/chef/reference/chf_lt_output.md)
in the UI and return the table from `lt::render_lt(chf_lt(dat))` in the
server.

Limits:

- The table belongs in the web book or a Shiny app. A report gives the
  paged PDF a
  [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  table instead, choosing between the two with
  [`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md).

- Columns are frozen by chef's script, which a knit and
  [`chf_lt_output()`](https://www.newgraphenvironment.com/chef/reference/chf_lt_output.md)
  bring to the page. Printed at the console, the table opens in the
  viewer with nothing frozen.

- Of the first `cols_freeze_left` columns, only as many as fit in half
  the table's box are frozen, so on a narrow screen the rest of the
  table can still scroll into view.

- Frozen columns hold the column-label row and the body. A spanner row
  added with
  [`lt::lt_spanner()`](https://rdrr.io/pkg/lt/man/lt_spanner.html) is
  not frozen with them. Rows grouped into a column at the left (a
  grouped data frame, or
  [`lt::lt_group()`](https://rdrr.io/pkg/lt/man/lt_group.html) with
  short labels) keep that column frozen with the first
  `cols_freeze_left` data columns; with two or more such group columns,
  the group columns scroll away. A frozen column counts the columns on
  show, not one hidden through lt's column menu.

- lt writes the stylesheet holding its icons once a document, with the
  first interactive lt table. If a table made with
  [`lt::lt_interactive()`](https://rdrr.io/pkg/lt/man/lt_interactive.html)
  prints before the first `chf_lt()` table, the icons stay broken in a
  self-contained page.

- A frozen cell takes its row's colour, and a row with none takes the
  colour behind the table, so what scrolls under it stays hidden. A row
  colour that is partly transparent lets it show through, a gradient or
  image behind the table shows in the rows as one colour, and a page
  colour that changes with nothing on the page changing (a media query
  other than the colour scheme) is taken up at the next change.

- A column's filter box and lt's column menu open in the header and
  reach below it. While one is open, chef's script makes the table's box
  tall enough for it, so what follows the table moves down until it
  closes. Without chef's script (printed at the console), a box is cut
  at the table's bottom once a filter leaves few rows, and so is the box
  of a detail table nested in a row (`lt::lt_interactive(detail = )`).

- A column shown as HTML with
  [`lt::lt_html()`](https://rdrr.io/pkg/lt/man/lt_html.html) is filtered
  by its cells' source, as lt filters it: its checklist lists the tags
  (`<code>a</code>`, not `a`), and a typed condition matches a word that
  is only in a tag, such as `href`. With lt 1.0 the downloaded CSV
  carries the tags too. A report can give the column's checklist the
  words its cells show by naming the choices, as the last example does;
  that column then has no typed condition, so it suits a column of few
  different values.

- An argument in `...` that
  [`lt::lt()`](https://rdrr.io/pkg/lt/man/lt.html) does not take stops
  with an error, since lt would drop it without a word.

## See also

[`chf_lt_output()`](https://www.newgraphenvironment.com/chef/reference/chf_lt_output.md)
for Shiny,
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md),
the table for the paged PDF, and
[`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md).

## Examples

``` r
f <- system.file("testdata", "fiss_sample_sites.csv", package = "chef")
sites <- utils::read.csv(f, check.names = FALSE)[, c(1:3, 5, 7)]

# In a report chunk this is the table; at the console it opens in the viewer.
x <- chf_lt(sites)

# One frozen column, 25 rows to a page, and links in a cell shown as links:
sites$map <- "<a href='https://www.openstreetmap.org/'>map</a>"
x <- chf_lt(sites, cols_freeze_left = 1, page_length = 25) |>
  lt::lt_html(~ map)

# A caption bookdown numbers in a report; at the console it is lt's title.
x <- chf_lt(sites, caption_text = "Stream inventory sample sites.")

# A column shown as HTML, whose checklist lists the words its cells show: each choice is a
# cell's source, named by its words. Piping lt::lt_interactive() again replaces chef's
# settings, so they are given again, and "auto" keeps every other column's filter.
d <- data.frame(
  id = 1:12,
  what = rep(c("<code>a</code>", "<a href='https://example.com'>b</a>"), 6)
)
x <- chf_lt(d) |>
  lt::lt_html(~ what) |>
  lt::lt_interactive(
    search = FALSE,
    pager = c(10, 5, 25, 50, Inf),
    download = list(formats = "csv"),
    filter = list("auto", what = list(
      type = "checklist",
      box = FALSE,
      choices = c(a = "<code>a</code>", b = "<a href='https://example.com'>b</a>")
    ))
  )
```
