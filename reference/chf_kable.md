# A table for the paged PDF and the web book

Builds an HTML table with kableExtra, the print table of a report. It
takes `fpr::fpr_kable()`'s arguments, by name and in order, so an
existing call means what it does now. Three choices those calls make by
hand are defaults here:

## Usage

``` r
chf_kable(
  dat,
  caption_text = "",
  font = chf_font(),
  footnote_text = NULL,
  scroll = NULL,
  scroll_box_height = "500px",
  col_width_min = NULL,
  width_min = "1.0in",
  ...
)
```

## Arguments

- dat:

  A data frame.

- caption_text:

  The caption, as a string.

- font:

  The type size, which kableExtra reads as pixels. Defaults to
  [`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md),
  the report's size for the output being rendered.

- footnote_text:

  A footnote, as a string, or `NULL` for none.

- scroll:

  `NULL` for a scroll box on the web and none in the paged PDF; `TRUE`
  for a scroll box on the web (never in the paged PDF); anything else
  for none.

- scroll_box_height:

  The height of the scroll box, as a CSS length.

- col_width_min:

  The columns, by number, that get a minimum width, or `NULL`. Columns
  are counted as the table prints them, so a row-name column is
  column 1. Anything but whole numbers from 1 to the table's last column
  stops; a LaTeX table (`format = "latex"` in `...`) is checked for
  whole numbers only.

- width_min:

  The minimum width of `col_width_min`, as a CSS length.

- ...:

  Passed to
  [`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html), such as
  `col.names` or `digits`.

## Value

An HTML table of class `kableExtra`, which prints in a knit as the
table.

## Details

- **No scroll box in print.** In the paged PDF a scroll box clips a
  table to its first rows and drops the rest without a warning. With
  `scroll = NULL`, the default, the web book and a Shiny app get a
  scroll box and the paged PDF does not. `scroll = TRUE` in the paged
  PDF is ignored, with a message naming the table. Any other value but
  `TRUE` means no scroll box, as in `fpr_kable()`, so
  `scroll = gitbook_on` and `scroll = F` keep working.

- **Rows kept whole.** In a knit, a stylesheet carrying
  `break-inside: avoid` for the table's rows joins the document. A row
  that pagedown splits across a page loses cells. The rule applies only
  to tables made by `chf_kable()`.

- **Caption kept with the table.** A table that starts low on a page,
  whose first row does not fit below its caption and header, moves whole
  to the next page in the paged PDF, caption, header and a heading right
  before it included. Kept whole, the row would move alone, and pagedown
  hides the caption and header it leaves behind, so the PDF printed no
  caption. A script for paged.js does this; it joins the document beside
  the stylesheet and does nothing in the web book or Shiny. On the web
  the caption prints above the table on any page, a Bootstrap 5 page
  included (a pkgdown site, a bslib Shiny app), whose own rule would put
  it under the last row, out of sight in the scroll box.

- **Type size per output**, from
  [`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md).
  In the paged PDF the caption prints at 9 pt bold, below a report's 11
  and 12 pt headings, and the table's lines are 1.3 times its type size,
  whatever line height the report gives its body (not for
  `format = "pipe"` or `"markdown"` in `...`, whose table kableExtra
  rebuilds without chef's class: it keeps kableExtra's caption and the
  report's line height). A report's own rule on `caption` sets the
  caption's size instead. kableExtra fixes a caption at the browser's 16
  px, which no stylesheet can change, so `chf_kable()` removes that size
  in the paged PDF; the web book and Shiny keep it, since the web book's
  theme sets no caption size of its own.

**A table too wide for the page.** paged.js lays a long table out a page
at a time, so what has to fit the text block is the header with the
widest row, each column as narrow as its longest word. In the paged PDF
`chf_kable()` estimates that width, and where it is wider than the text
block it warns, naming the table, and lets any word in that table break
so the table fits. Each cell keeps a minimum width of 2.5 em, about four
characters, so no column narrows to a letter on a page holding a few
rows of long text; a column given `col_width_min` keeps that minimum
instead, and with too many columns for 2.5 em the minimum narrows until
the table fits. Ids, names and roads still break mid-word, so fewer
columns or smaller type are the fix. In chef's tests a header too wide
for the page hung
[`pagedown::chrome_print()`](https://rdrr.io/pkg/pagedown/man/chrome_print.html),
and a row too wide printed past the margin
(`research/table-pdf-sizing.md` in the source repository). The text
block is 589 px wide, a letter page with 30 mm margins; a report on
another page sets its width once, in px, with
`options(chef.width_paged = )`.

**A row too tall for the page.** A row that cannot fit on one page
cannot be kept whole: in chef's tests such a row hung
[`pagedown::chrome_print()`](https://rdrr.io/pkg/pagedown/man/chrome_print.html),
or, as the table's first row, printed with its end cut off. In the paged
PDF `chf_kable()` estimates each row's height laid out with the header,
and a row too tall for the text block starts a new page and may break
across pages, with a warning naming the table and the row. Starting a
page keeps the row's start: a row broken below other rows lost its first
part. The first row breaks where it is, below the caption and header,
where it keeps its start, and the caption stays. A row that would just
fit can be marked too, since the estimate leaves a margin of three
lines; it then only starts a new page. Shorter text or smaller type
keeps rows whole. The text block is 829 px tall on a letter page with 30
mm margins; set it with `options(chef.height_paged = )`, in px.

The estimate uses Helvetica's widths (Arial's are nearly the same), 1 px
of padding around each cell (chef's stylesheet sets it in the paged
PDF), and no hyphenation, as in a document that sets no `lang`. A report
that changes any of these can see a warning for a table that fits, or
none for one that does not. Only an HTML table is measured, at a size
kableExtra writes in px or pt: a number, `"12px"`, `"9pt"`, or `NULL`,
which leaves the body's 10 pt.

**Checked again in the browser.** When the paged PDF prints, a script
that joins the document beside the stylesheet lays each table out in the
browser before the pages are cut, under the report's own fonts,
stylesheets and `@page` size, and marks what the estimate missed: a
table too wide has its words let break, with the same minimum width
under each cell, and a row too tall starts a new page (a first row
breaks in place, below the caption). It never removes what the estimate
marked. It reads the text block from the `@page` rules, the narrowest
and shortest of the first, left, right and named pages, not from chef's
options. A row prints beside the other rows on its page, where it can
come out taller than laid out alone, so a row within three lines of the
page's height is marked too. It does not see a rule that paged.js sets
aside while it reads the stylesheets (a selector with `+` or
`-of-type`), a rule for a page box, a rule on an ancestor's id, or a
rule on the table's place among its siblings (`:first-child`).

**A cell is read as Markdown.** pandoc reads the text of each cell as
Markdown, so a cell that starts with a list marker (`-`, `+`, `*`, `1.`,
`2019.`, `a)`, `(1)`, `#.`, `(@)`) would print as a list without its
marker, one that starts with `|` as a line block that takes the next
cell into it, and one that starts with `[1]:` or `[^1]:` as a link
reference or footnote that takes the cell or the rest of the table with
it. `chf_kable()` wraps the text of such a cell, header cells included,
in a `<span>`, so it prints as written. Markdown inside a cell still
applies: `*text*` prints in italics, `H~2~O` and `m^3^/s` as subscript
and superscript, and `--` as an en dash, so
`options(knitr.kable.NA = "--")` still prints a dash for a missing
value. Text added after `chf_kable()` returns is not wrapped: a label
from
[`kableExtra::add_header_above()`](https://rdrr.io/pkg/kableExtra/man/add_header_above.html)
that starts with a list marker prints as a list. And
[`kableExtra::header_separate()`](https://rdrr.io/pkg/kableExtra/man/header_separate.html)
splits a header cell's HTML as text, so on a wrapped header it breaks
the `<span>` and prints `span` among the labels. Outside bookdown a
caption that starts with a list marker can also print as a list; in
bookdown the caption starts with its label.

The width estimate allows for what pandoc does to a cell's text: `--`,
`---` and `...` become dashes and an ellipsis, and an abbreviation such
as `e.g.` joins the next word. It does not allow for formatting pandoc
renders inside a cell, such as `` `code` `` in a monospace font, nor for
HTML in a cell under `escape = FALSE` or styling added after
`chf_kable()` returns, such as `kableExtra::row_spec(bold = TRUE)`: such
a cell can print wider than estimated.

The caption comes from `caption_text`. bookdown numbers it, and a
cross-reference to the chunk's label (`tab:` and the label) refers to
it, as it does for `fpr_kable()`.

The table is always HTML, so it belongs in an HTML output: the paged
PDF, the web book or a Shiny app.

The `scroll = TRUE` message goes where knitr sends messages, which is
the document itself unless the chunk sets `message = FALSE`. The
estimate's warnings for a table too wide and a row too tall go where
knitr sends warnings, the document unless the chunk sets
`warning = FALSE`, in which case only the broken words or the new page
show them. What the browser finds instead is raised by
[`pagedown::chrome_print()`](https://rdrr.io/pkg/pagedown/man/chrome_print.html)
in the R session that prints, after the knit, so it shows in the build's
output and not in the document: pagedown's "A runtime exception has
occured while executing JavaScript", with a message that starts `chef:`
and names the table.

The stylesheet and the script join the document when the chunk runs, so
a chunk with `cache = TRUE` that is read back from the cache does not
bring them: its rows can split again, a table starting low on a page can
lose its caption, and nothing is checked in the browser.

Limits:

- A table made this way is not listed in pagedown's List of Tables.
  pagedown builds that list from pandoc's own tables, and kableExtra
  writes raw HTML, as every other table engine tested does
  ([chef#12](https://github.com/NewGraphEnvironment/chef/issues/12)).

- The row-height estimate makes the same assumptions as the width
  estimate, and takes the line height and caption to be chef's: 1.3
  times the type size, and 9 pt bold. A report rule that sets a taller
  line height on the table's cells, or a larger caption, can see a row
  too tall for the page go unmarked at knit time, as can a taller line
  height on the body for a table passed `format = "pipe"` or
  `"markdown"`, which takes it, or piping the table into
  `kableExtra::kable_styling(font_size = )`, which writes kableExtra's
  16 px caption back. The browser's check marks such a row when the PDF
  prints. Both measure a row laid out alone with the header. Beside the
  rows on its page a row can come out taller, as when a later row's long
  word widens another column. Where that leaves the row fitting a page
  only without the rows after it, it gets the page to itself, whole, and
  they start the next; in a table with no header row it breaks across
  two pages instead
  ([chef#66](https://github.com/NewGraphEnvironment/chef/issues/66)).

- Headings right before a table are kept with it, except where they open
  the page and the table's first row does not fit below them: the table
  then starts the next page without them, so its caption prints
  ([chef#38](https://github.com/NewGraphEnvironment/chef/issues/38)).

- In a book whose `index.Rmd` lists
  [`bookdown::gitbook`](https://pkgs.rstudio.com/bookdown/reference/gitbook.html)
  first, kableExtra adds its Bootstrap table stylesheet to the paged
  PDF. chef's stylesheet sets the cell and caption padding the estimate
  assumes above Bootstrap's
  ([chef#51](https://github.com/NewGraphEnvironment/chef/issues/51)),
  and with it a report's own rule on a bare `caption` no longer sets a
  `chf_kable()` caption's padding. Bootstrap's grey, left-aligned
  caption stays.

## See also

[`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md),
which tells the outputs apart, and
[`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md).

## Examples

``` r
f <- system.file("testdata", "fiss_sample_sites.csv", package = "chef")
sites <- utils::read.csv(f, check.names = FALSE)[1:5, c(1:3, 5, 7)]

# In a report chunk this prints the table; here, its HTML. Outside a knit the output
# reads as the web book, so the table scrolls.
chf_kable(sites, caption_text = "Stream inventory sample sites.")
#> <div style="border: 1px solid #ddd; padding: 0px; overflow-y: scroll; height:500px; overflow-x: scroll; width:100%; "><table class="chf-kable table table-condensed table-responsive" style="font-size: 11px; margin-left: auto; margin-right: auto;">
#> <caption style="caption-side: top; font-size: initial !important;">Stream inventory sample sites.</caption>
#>  <thead>
#>   <tr>
#>    <th scope="col" style="text-align:right;position: sticky; top:0; background-color: #FFFFFF;"> STREAM_SAMPLE_SITE_ID </th>
#>    <th scope="col" style="text-align:left;position: sticky; top:0; background-color: #FFFFFF;"> GAZETTED_NAME </th>
#>    <th scope="col" style="text-align:left;position: sticky; top:0; background-color: #FFFFFF;"> SURVEY_DATE </th>
#>    <th scope="col" style="text-align:right;position: sticky; top:0; background-color: #FFFFFF;"> CHANNEL_WIDTH </th>
#>    <th scope="col" style="text-align:right;position: sticky; top:0; background-color: #FFFFFF;"> GRADIENT </th>
#>   </tr>
#>  </thead>
#> <tbody>
#>   <tr>
#>    <td style="text-align:right;"> 17305 </td>
#>    <td style="text-align:left;"> PHILLIPS RIVER </td>
#>    <td style="text-align:left;"> 2000-09-06 </td>
#>    <td style="text-align:right;"> 18.07 </td>
#>    <td style="text-align:right;"> 2.33 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17306 </td>
#>    <td style="text-align:left;"> PHILLIPS RIVER </td>
#>    <td style="text-align:left;"> 2000-09-07 </td>
#>    <td style="text-align:right;"> 13.60 </td>
#>    <td style="text-align:right;"> 5.67 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17423 </td>
#>    <td style="text-align:left;"> MALLARD CREEK </td>
#>    <td style="text-align:left;"> 1998-08-22 </td>
#>    <td style="text-align:right;"> 2.42 </td>
#>    <td style="text-align:right;"> 10.75 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17425 </td>
#>    <td style="text-align:left;"> HOGRANCH CREEK </td>
#>    <td style="text-align:left;"> 1998-08-18 </td>
#>    <td style="text-align:right;"> 3.17 </td>
#>    <td style="text-align:right;"> 4.75 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17426 </td>
#>    <td style="text-align:left;"> HOGRANCH CREEK </td>
#>    <td style="text-align:left;"> 1998-08-21 </td>
#>    <td style="text-align:right;"> 7.70 </td>
#>    <td style="text-align:right;"> 22.00 </td>
#>   </tr>
#> </tbody>
#> </table></div>

# A footnote, and no scroll box in any output:
chf_kable(sites, caption_text = "Stream inventory sample sites.",
          footnote_text = "Channel width in m, gradient in percent.", scroll = FALSE)
#> <table class="chf-kable table table-condensed table-responsive" style="font-size: 11px; margin-left: auto; margin-right: auto;border-bottom: 0;">
#> <caption style="caption-side: top; font-size: initial !important;">Stream inventory sample sites.</caption>
#>  <thead>
#>   <tr>
#>    <th scope="col" style="text-align:right;"> STREAM_SAMPLE_SITE_ID </th>
#>    <th scope="col" style="text-align:left;"> GAZETTED_NAME </th>
#>    <th scope="col" style="text-align:left;"> SURVEY_DATE </th>
#>    <th scope="col" style="text-align:right;"> CHANNEL_WIDTH </th>
#>    <th scope="col" style="text-align:right;"> GRADIENT </th>
#>   </tr>
#>  </thead>
#> <tbody>
#>   <tr>
#>    <td style="text-align:right;"> 17305 </td>
#>    <td style="text-align:left;"> PHILLIPS RIVER </td>
#>    <td style="text-align:left;"> 2000-09-06 </td>
#>    <td style="text-align:right;"> 18.07 </td>
#>    <td style="text-align:right;"> 2.33 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17306 </td>
#>    <td style="text-align:left;"> PHILLIPS RIVER </td>
#>    <td style="text-align:left;"> 2000-09-07 </td>
#>    <td style="text-align:right;"> 13.60 </td>
#>    <td style="text-align:right;"> 5.67 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17423 </td>
#>    <td style="text-align:left;"> MALLARD CREEK </td>
#>    <td style="text-align:left;"> 1998-08-22 </td>
#>    <td style="text-align:right;"> 2.42 </td>
#>    <td style="text-align:right;"> 10.75 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17425 </td>
#>    <td style="text-align:left;"> HOGRANCH CREEK </td>
#>    <td style="text-align:left;"> 1998-08-18 </td>
#>    <td style="text-align:right;"> 3.17 </td>
#>    <td style="text-align:right;"> 4.75 </td>
#>   </tr>
#>   <tr>
#>    <td style="text-align:right;"> 17426 </td>
#>    <td style="text-align:left;"> HOGRANCH CREEK </td>
#>    <td style="text-align:left;"> 1998-08-21 </td>
#>    <td style="text-align:right;"> 7.70 </td>
#>    <td style="text-align:right;"> 22.00 </td>
#>   </tr>
#> </tbody>
#> <tfoot><tr><td style="padding: 0; " colspan="100%">
#> <sup>*</sup> Channel width in m, gradient in percent.</td></tr></tfoot>
#> </table>
```
