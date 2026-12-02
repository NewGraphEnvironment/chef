# The numbered caption for an interactive table in the web book

Writes the caption bookdown numbers for a table it cannot caption
itself, such as a
[`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
table, which lt draws in the browser, where bookdown does not look. It
replaces `my_tab_caption()` from staticimports and takes its arguments,
with the label added.

## Usage

``` r
chf_caption(
  caption_text,
  tip_flag = TRUE,
  tip_text = paste(" <b>NOTE: To view all columns in the table - please click on",
    "one of the sort arrows within column headers before scrolling", "to the right.</b>"),
  label = knitr::opts_current$get("label")
)
```

## Arguments

- caption_text:

  The caption, as one string of HTML.

- tip_flag:

  `TRUE` to add `tip_text` after the caption.

- tip_text:

  A note added after the caption, as one string of HTML. The default
  tells the reader how to see every column of a wide interactive table.

- label:

  The label bookdown numbers the caption by, without `tab:`, made of
  ASCII letters, digits and `-`. Defaults to the current chunk's label.

## Value

An HTML tag (class `shiny.tag`), which prints in a knit as the caption.

## Details

The caption is a one-cell HTML table whose caption starts with `(#tab:`
and the label. bookdown turns that into "Table N:" and points every
`\@ref(tab:label)` at it. The caption prints as HTML in a knit, so its
chunk needs no `results = "asis"`. The table takes the full width of the
page's text, so the caption reads as a line of text on any page, one
that gives tables no width of their own included.

The label defaults to the current chunk's. Give `label` to name another
chunk, such as the one that draws the table, so a cross-reference reads
`\@ref(tab:` and that chunk's label. To keep the caption in the same
chunk as the table, pass `caption_text` to
[`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
instead, which in a bookdown knit calls `chf_caption()` itself.

`caption_text` and `tip_text` are read as HTML, as in
`my_tab_caption()`, so `<i>` sets italics and a literal `<` or `&` is
written `&lt;` or `&amp;`.

Limits:

- The label must be made of ASCII letters, digits and `-`. bookdown
  numbers nothing whose label holds `_` or `.`, and resolves no
  cross-reference to one holding `/` or a non-ASCII letter, and says
  nothing either way, so `chf_caption()` stops with an error instead.

- Quarto does not read `(#tab:)`. In a Quarto document `chf_caption()`
  stops with an error; there the chunk numbers its table itself with
  `#| label: tbl-` and a name, and `#| tbl-cap:`.

- Each label is one table. Two captions with the same label both read as
  the same number.

- Only bookdown numbers the caption. In a plain R Markdown page or a
  Shiny app the label prints as text, and in the paged PDF it would
  caption no table, so it belongs in the web book: gate its chunk with
  `eval = chef::chf_output() != "paged"`.

## See also

[`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md),
which takes `caption_text` and writes this caption itself.

## Examples

``` r
# In a report chunk the label comes from the chunk; at the console it is given.
chf_caption("Stream crossings assessed in 2019.", label = "crossings")
#> <table style="width: 100%;">
#>   <caption>(#tab:crossings)Stream crossings assessed in 2019. <b>NOTE: To view all columns in the table - please click on one of the sort arrows within column headers before scrolling to the right.</b></caption>
#> </table>

# A caption for the table drawn in the chunk labelled "crossings", with no tip:
#   ```{r crossings-cap}
#   chef::chf_caption("Stream crossings assessed in 2019.", tip_flag = FALSE,
#                     label = "crossings")
#   ```
```
