# Changelog

## chef 0.0.0.9000 (development version)

- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md),
  [`chf_dt()`](https://www.newgraphenvironment.com/chef/reference/chf_dt.md)
  and
  [`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)
  print their captions above the table, on one line, on any page. On a
  Bootstrap 5 page (a pkgdown site, a bslib Shiny app) a scrolling
  [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  table’s caption sat under its last row, out of sight in the scroll
  box, and the caption
  [`chf_dt()`](https://www.newgraphenvironment.com/chef/reference/chf_dt.md)
  gives DT printed under the rows; and where a page sets no table width,
  [`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)’s
  caption broke after every word. Each fix is an inline style, so it
  holds in Shiny and on a page that loads no chef stylesheet; a report’s
  own `caption-side` rule no longer moves these captions.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  keeps every column of a table too wide for the paged PDF at least 2.5
  em wide, about four characters, header included. Its words still break
  to fit, but on a page holding a few rows with long text every other
  column printed one or two letters wide (the floor narrows only where a
  table has too many columns for it). A column given `col_width_min`
  keeps that minimum.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  takes `col_width_min` on a table with no rows, a caption of several
  pieces, and a table a cell under `escape = FALSE` gives an empty row
  or a second body. kableExtra’s `column_spec()` stopped on each with an
  error naming nothing the caller passed; for an HTML table
  [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  now writes the same minimum width itself.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  prints a table’s caption in the paged PDF at 9 pt bold, below the
  report’s headings, where kableExtra printed it at the browser’s 16 px,
  and sets the table’s lines at 1.3 times its type size, whatever line
  height the report gives its body (a table passed `format = "pipe"` or
  `"markdown"` keeps kableExtra’s caption and the report’s line height).
  kableExtra fixed that caption size with an inline rule no stylesheet
  could change;
  [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  removes it in the paged PDF, so a report’s own rule on `caption` now
  sets the caption. The table’s type stays at 9 px, so a wide table
  still fits the page. The web book and Shiny keep kableExtra’s caption.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  keeps a table’s numbered caption in the paged PDF when the table
  starts low on a page and its first row does not fit below the caption
  and header: the table moves whole to the next page, with a heading
  right before it. Before, the first row moved alone, pagedown hid the
  caption and header left behind, and the PDF printed no caption while
  cross-references still named the table. A script for paged.js joins
  the document beside the stylesheet to do it.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  lets a row too tall for one page of the paged PDF start a new page and
  break across pages (the first row breaks in place, below the caption),
  with a warning naming the table and the row. Kept whole, such a row
  hung
  [`pagedown::chrome_print()`](https://rdrr.io/pkg/pagedown/man/chrome_print.html),
  or as the first row printed with its end cut off. The text block is
  829 px tall on a letter page with 30 mm margins unless
  `options(chef.height_paged = )` gives its height in px.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  prints a cell that starts with a list marker (`-`, `1.`, `2019.`,
  `a)`), `|` or a reference such as `[1]:` as written. pandoc reads each
  cell of the table as Markdown, so such a cell printed as an empty
  bullet or a numbered list without its number, and one starting with
  `|` took the next cell into it; `fpr::fpr_kable()` tables do this
  today. Markdown inside a cell still applies, so `--` still prints an
  en dash.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  warns in the paged PDF when a table cannot fit the text block on a
  page: when its header and widest row, each column as narrow as its
  longest word, are together wider than the text block. It names the
  table and lets any word in it break, so the table fits the page
  instead of running past the margin or hanging
  [`pagedown::chrome_print()`](https://rdrr.io/pkg/pagedown/man/chrome_print.html),
  which a header too wide for the page did in chef’s tests. The text
  block is a letter page’s with 30 mm margins unless
  `options(chef.width_paged = )` gives its width in px.
- [`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)
  writes the caption bookdown numbers for an interactive table,
  replacing `my_tab_caption()` from staticimports. It prints as HTML, so
  its chunk needs no `results = "asis"`, and takes the label as an
  argument.
  [`chf_dt()`](https://www.newgraphenvironment.com/chef/reference/chf_dt.md)
  takes `caption_text` and, in a bookdown knit, writes that caption from
  the table’s own chunk; in a plain R Markdown page, a Shiny app or at
  the console the text becomes DT’s own caption, unnumbered. A label
  bookdown cannot number or reference, or a Quarto knit, stops with an
  error instead of leaving a caption silently unnumbered.
- [`chf_dt()`](https://www.newgraphenvironment.com/chef/reference/chf_dt.md)
  is the interactive table for the web book and Shiny, replacing
  `my_dt_table()` from staticimports with the same arguments, less
  `style_input`, which it never read. It keeps the filter row, the Excel
  and CSV buttons and the frozen left columns, and takes its type size
  from
  [`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md),
  so one option sets it for both tables.
- [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  is the print table for the paged PDF and the web book, replacing
  `fpr::fpr_kable()` with the same arguments. It puts no scroll box in
  the paged PDF, where one prints only the table’s first rows. It keeps
  each row on one page, because a row split across pages loses cells. It
  takes its type size from
  [`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md),
  which reads `chef.font_paged` or `chef.font_web` in place of a global
  `font_set`. It writes HTML from the start, so `escape = FALSE` in
  `...` now passes HTML through, as
  [`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html)
  documents.
- [`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md)
  reads from the knit whether it is rendering the paged PDF, the web
  book or a Shiny app, in place of a report’s own `gitbook_on` switch.
