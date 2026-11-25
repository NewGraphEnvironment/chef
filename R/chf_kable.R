#' A table for the paged PDF and the web book
#'
#' Builds an HTML table with kableExtra, the print table of a report. It takes
#' `fpr::fpr_kable()`'s arguments, by name and in order, so an existing call means what it
#' does now. Three choices those calls make by hand are defaults here:
#'
#' * **No scroll box in print.** In the paged PDF a scroll box clips a table to its first
#'   rows and drops the rest without a warning. With `scroll = NULL`, the default, the web
#'   book and a Shiny app get a scroll box and the paged PDF does not. `scroll = TRUE` in
#'   the paged PDF is ignored, with a message naming the table. Any other value but `TRUE`
#'   means no scroll box, as in `fpr_kable()`, so `scroll = gitbook_on` and `scroll = F`
#'   keep working.
#' * **Rows kept whole.** In a knit, a stylesheet carrying `break-inside: avoid` for the
#'   table's rows joins the document. A row that pagedown splits across a page loses
#'   cells. The rule applies only to tables made by `chf_kable()`.
#' * **Caption kept with the table.** A table that starts low on a page, whose first row
#'   does not fit below its caption and header, moves whole to the next page in the paged PDF,
#'   caption, header and a heading right before it included. Kept whole, the row would move
#'   alone, and pagedown hides the caption and header it leaves behind, so the PDF printed no
#'   caption. A script for paged.js does this; it joins the document beside the stylesheet and
#'   does nothing in the web book or Shiny. On the web the caption prints above the table on
#'   any page, a Bootstrap 5 page included (a pkgdown site, a bslib Shiny app), whose own rule
#'   would put it under the last row, out of sight in the scroll box.
#' * **Type size per output**, from [chf_font()]. In the paged PDF the caption prints at 9 pt
#'   bold, below a report's 11 and 12 pt headings, and the table's lines are 1.3 times its type
#'   size, whatever line height the report gives its body (not for `format = "pipe"` or
#'   `"markdown"` in `...`, whose table kableExtra rebuilds without chef's class: it keeps
#'   kableExtra's caption and the report's line height). A report's own rule on `caption` sets
#'   the caption's size instead. kableExtra fixes a caption at the browser's 16 px, which no stylesheet can
#'   change, so `chf_kable()` removes that size in the paged PDF; the web book and Shiny keep it,
#'   since the web book's theme sets no caption size of its own.
#'
#' **A table too wide for the page.** paged.js lays a long table out a page at a time, so what
#' has to fit the text block is the header with the widest row, each column as narrow as its
#' longest word. In the paged PDF `chf_kable()` estimates that width, and where it is wider
#' than the text block it warns, naming the table, and lets any word in that table break so
#' the table fits. Each cell keeps a minimum width of 2.5 em, about four characters, so no column
#' narrows to a letter on a page holding a few rows of long text; a column given `col_width_min`
#' keeps that minimum instead, and with too many columns for 2.5 em the minimum narrows until the
#' table fits. Ids, names and roads still break mid-word, so fewer columns or smaller type
#' are the fix. In chef's tests a header too wide for the page hung
#' `pagedown::chrome_print()`, and a row too wide printed past the margin
#' (`research/table-pdf-sizing.md` in the source repository).
#' The text block is 589 px wide, a letter page with 30 mm margins; a report on another page
#' sets its width once, in px, with `options(chef.width_paged = )`.
#'
#' **A row too tall for the page.** A row that cannot fit on one page cannot be kept whole: in
#' chef's tests such a row hung `pagedown::chrome_print()`, or, as the table's first row, printed
#' with its end cut off. In the paged PDF `chf_kable()` estimates each row's height laid out with
#' the header, and a row too tall for the text block starts a new page and may break across
#' pages, with a warning naming the table and the row. Starting a page keeps the row's start: a
#' row broken below other rows lost its first part. The first row breaks where it is, below the
#' caption and header, where it keeps its start, and the caption stays. A row that would just fit can be marked
#' too, since the estimate leaves a margin of three lines; it then only starts a new page. Shorter
#' text or smaller type keeps rows whole. The text block is 829 px tall on a letter page with
#' 30 mm margins; set it with `options(chef.height_paged = )`, in px.
#'
#' The estimate uses Helvetica's widths (Arial's are nearly the same), 1 px of padding around each
#' cell (chef's stylesheet sets it in the paged PDF), and no hyphenation, as in a document that sets
#' no `lang`. A report that changes any of these can see a warning for a table that fits, or none
#' for one that does not. Only an HTML table is measured, at a size kableExtra writes in px or pt:
#' a number, `"12px"`, `"9pt"`, or `NULL`, which leaves the body's 10 pt.
#'
#' **Checked again in the browser.** When the paged PDF prints, a script that joins the document
#' beside the stylesheet lays each table out in the browser before the pages are cut, under the
#' report's own fonts, stylesheets and `@page` size, and marks what the estimate missed: a table
#' too wide has its words let break, with the same minimum width under each cell, and a row too
#' tall starts a new page (a first row breaks in place, below the caption). It never removes what
#' the estimate marked. It reads the text block from the `@page` rules, the narrowest and shortest
#' of the first, left, right and named pages, not from chef's options. A row prints beside the
#' other rows on its page, where it can come out taller than laid out alone, so a row within three
#' lines of the page's height is marked too. It does not see a rule that paged.js sets aside while
#' it reads the stylesheets (a selector with `+` or `-of-type`), a rule for a page box, a rule on
#' an ancestor's id, or a rule on the table's place among its siblings (`:first-child`).
#'
#' **A cell is read as Markdown.** pandoc reads the text of each cell as Markdown, so a cell
#' that starts with a list marker (`-`, `+`, `*`, `1.`, `2019.`, `a)`, `(1)`, `#.`, `(@)`) would
#' print as a list without its marker, one that starts with `|` as a line block that takes the
#' next cell into it, and one that starts with `[1]:` or `[^1]:` as a link reference or footnote
#' that takes the cell or the rest of the table with it. `chf_kable()` wraps the text of such a
#' cell, header cells included, in a `<span>`, so it prints as written. Markdown inside a cell
#' still applies: `*text*` prints in italics, `H~2~O` and `m^3^/s` as subscript and superscript,
#' and `--` as an en dash, so `options(knitr.kable.NA = "--")` still prints a dash for a missing
#' value. Text added after `chf_kable()` returns is not wrapped: a label from
#' `kableExtra::add_header_above()` that starts with a list marker prints as a list. And
#' `kableExtra::header_separate()` splits a header cell's HTML as text, so on a wrapped header
#' it breaks the `<span>` and prints `span` among the labels. Outside bookdown a
#' caption that starts with a list marker can also print as a list; in bookdown the caption
#' starts with its label.
#'
#' The width estimate allows for what pandoc does to a cell's text: `--`, `---` and `...`
#' become dashes and an ellipsis, and an abbreviation such as `e.g.` joins the next word. It
#' does not allow for formatting pandoc renders inside a cell, such as `` `code` `` in a
#' monospace font, nor for HTML in a cell under `escape = FALSE` or styling added after
#' `chf_kable()` returns, such as `kableExtra::row_spec(bold = TRUE)`: such a cell can print
#' wider than estimated.
#'
#' The caption comes from `caption_text`. bookdown numbers it, and a cross-reference to the
#' chunk's label (`tab:` and the label) refers to it, as it does for `fpr_kable()`.
#'
#' The table is always HTML, so it belongs in an HTML output: the paged PDF, the web book
#' or a Shiny app.
#'
#' The `scroll = TRUE` message goes where knitr sends messages, which is the document
#' itself unless the chunk sets `message = FALSE`. The estimate's warnings for a table too wide
#' and a row too tall go where knitr sends warnings, the document unless the chunk sets
#' `warning = FALSE`, in which case only the broken words or the new page show them. What the
#' browser finds instead is raised by `pagedown::chrome_print()` in the R session that prints, after
#' the knit, so it shows in the build's output and not in the document: pagedown's "A runtime
#' exception has occured while executing JavaScript", with a message that starts `chef:` and names
#' the table.
#'
#' The stylesheet and the script join the document when the chunk runs, so a chunk with
#' `cache = TRUE` that is read back from the cache does not bring them: its rows can split
#' again, a table starting low on a page can lose its caption, and nothing is checked in the
#' browser.
#'
#' Limits:
#'
#' * A table made this way is not listed in pagedown's List of Tables. pagedown builds
#'   that list from pandoc's own tables, and kableExtra writes raw HTML, as every other
#'   table engine tested does
#'   ([chef#12](https://github.com/NewGraphEnvironment/chef/issues/12)).
#' * The row-height estimate makes the same assumptions as the width estimate, and takes the
#'   line height and caption to be chef's: 1.3 times the type size, and 9 pt bold. A report rule
#'   that sets a taller line height on the table's cells, or a larger caption, can see a row too
#'   tall for the page go unmarked at knit time, as can a taller line height on the body for a
#'   table passed `format = "pipe"` or `"markdown"`, which takes it, or piping the table into
#'   `kableExtra::kable_styling(font_size = )`, which writes kableExtra's 16 px caption back. The
#'   browser's check marks such a row when the PDF prints. Both measure a row laid out alone with
#'   the header. Beside the rows on its page a row can come out taller, as when a later row's long
#'   word widens another column. Where that leaves the row fitting a page only without the rows
#'   after it, it gets the page to itself, whole, and they start the next; in a table with no
#'   header row it breaks across two pages instead
#'   ([chef#66](https://github.com/NewGraphEnvironment/chef/issues/66)).
#' * Headings right before a table are kept with it, except where they open the page and the
#'   table's first row does not fit below them: the table then starts the next page without them,
#'   so its caption prints
#'   ([chef#38](https://github.com/NewGraphEnvironment/chef/issues/38)).
#' * In a book whose `index.Rmd` lists `bookdown::gitbook` first, kableExtra adds its Bootstrap
#'   table stylesheet to the paged PDF. chef's stylesheet sets the cell and caption padding the
#'   estimate assumes above Bootstrap's
#'   ([chef#51](https://github.com/NewGraphEnvironment/chef/issues/51)), and with it a report's own
#'   rule on a bare `caption` no longer sets a `chf_kable()` caption's padding. Bootstrap's grey,
#'   left-aligned caption stays.
#'
#' @param dat A data frame.
#' @param caption_text The caption, as a string.
#' @param font The type size, which kableExtra reads as pixels. Defaults to [chf_font()],
#'   the report's size for the output being rendered.
#' @param footnote_text A footnote, as a string, or `NULL` for none.
#' @param scroll `NULL` for a scroll box on the web and none in the paged PDF; `TRUE` for
#'   a scroll box on the web (never in the paged PDF); anything else for none.
#' @param scroll_box_height The height of the scroll box, as a CSS length.
#' @param col_width_min The columns, by number, that get a minimum width, or `NULL`. Columns
#'   are counted as the table prints them, so a row-name column is column 1. Anything but whole
#'   numbers from 1 to the table's last column stops; a LaTeX table (`format = "latex"` in
#'   `...`) is checked for whole numbers only.
#' @param width_min The minimum width of `col_width_min`, as a CSS length.
#' @param ... Passed to [knitr::kable()], such as `col.names` or `digits`.
#'
#' @return An HTML table of class `kableExtra`, which prints in a knit as the table.
#' @seealso [chf_output()], which tells the outputs apart, and [chf_font()].
#' @export
#'
#' @examples
#' f <- system.file("testdata", "pscis_assessments.csv", package = "chef")
#' crossings <- utils::read.csv(f, check.names = FALSE)[1:5, c(1:4, 10)]
#'
#' # In a report chunk this prints the table; here, its HTML. Outside a knit the output
#' # reads as the web book, so the table scrolls.
#' chf_kable(crossings, caption_text = "Stream crossings assessed in 2019.")
#'
#' # A footnote, and no scroll box in any output:
#' chf_kable(crossings, caption_text = "Stream crossings assessed in 2019.",
#'           footnote_text = "From the PSCIS assessment form.", scroll = FALSE)
chf_kable <- function(dat,
                      caption_text = "",
                      font = chf_font(),
                      footnote_text = NULL,
                      scroll = NULL,
                      scroll_box_height = "500px",
                      col_width_min = NULL,
                      width_min = "1.0in",
                      ...) {
  paged <- chf_output() == "paged"
  # HTML from the start, with knitr's chunk label. fpr_kable() passes no format and
  # label = NA, so in a knit kable() writes a pipe table that kable_styling() rebuilds
  # with the chunk label; that rebuild also drops table.attr, and with it the class the
  # print stylesheet is scoped to. A caller's format or table.attr in `...` still wins,
  # and the class is kept beside a table.attr of their own. format comes first, so a
  # value given by position in `...` binds to kable()'s format, as it does in fpr_kable().
  html_kable <- function(format = "html", ..., table.attr = "") { # nolint: object_name_linter. kable()'s name.
    # One string, whatever was passed: kable() takes NULL or several pieces.
    table.attr <- as.character(table.attr) # nolint: object_name_linter.
    table.attr <- paste(table.attr[!is.na(table.attr)], collapse = " ") # nolint: object_name_linter.
    # A class attribute of its own, in either quote: not data-class or any other *class.
    own_class <- "(^|\\s)class\\s*=\\s*([\"'])"
    attrs <- if (grepl(own_class, table.attr)) {
      sub(own_class, "\\1class=\\2chf-kable ", table.attr)
    } else {
      trimws(paste('class="chf-kable"', table.attr))
    }
    knitr::kable(dat, format = format, caption = caption_text, booktabs = TRUE,
                 table.attr = attrs, ...)
  }
  out <- html_kable(...)
  # kableExtra writes a numeric size with paste0(), which reads the session's OutDec and
  # scipen, so 10.5 could reach the CSS as "10,5px", which CSS drops, or LaTeX as
  # "\fontsize{1.05e+01}", which LaTeX cannot read. The number stays a number, because
  # kableExtra chooses HTML or LaTeX after this point (a pipe table in a LaTeX knit becomes
  # LaTeX, where it adds to the size), and both options are pinned only while it styles.
  # The cells were written by kable() above, in the caller's settings.
  styled <- function(x) {
    old <- options(OutDec = ".", scipen = 0)
    on.exit(options(old))
    x
  }
  out <- styled(kableExtra::kable_styling(out, c("condensed", "responsive"),
                                          full_width = TRUE, font_size = font))
  # After kable_styling(), which rebuilds a pipe or markdown kable as HTML in an HTML knit and
  # outside one, and before footnote(), whose cells start with a tag.
  if (identical(attr(out, "format"), "html")) {
    out[] <- chf_pandoc_escape(out)
  }
  # Before footnote(), whose cell spans the columns.
  chf_check_col_width_min(col_width_min, out)
  if (!is.null(footnote_text)) {
    out <- kableExtra::footnote(out, symbol = footnote_text)
  }
  # On an HTML table chef writes the min-width itself, as column_spec() writes it, since
  # column_spec() stops on tables chef otherwise prints (#41); a LaTeX table still takes it there.
  if (!is.null(col_width_min) && identical(attr(out, "format"), "html")) {
    # column_spec() writes nothing for width_min = NULL; NULL style leaves the table as it is.
    out[] <- chf_style_cells(out, col_width_min,
                             style = if (!is.null(width_min)) paste0("min-width: ", width_min, "; "))
  } else if (!is.null(col_width_min)) {
    out <- kableExtra::column_spec(out, column = col_width_min, width_min = width_min)
  }
  if (is.null(scroll)) {
    scroll <- !paged
  } else if (identical(scroll, TRUE) && paged) {
    message(
      "chf_kable(): no scroll box for ", chf_caption_name(caption_text),
      " in the paged PDF, where it would print only the first rows. scroll = TRUE is ",
      "ignored there."
    )
    scroll <- FALSE
  }
  if (paged) {
    out <- chf_kable_paged_type(out)
    out <- chf_kable_fit(out, font, col_width_min, width_min, caption_text)
  }
  # After chf_kable_paged_type(), which matches kableExtra's caption style as it wrote it.
  out <- chf_caption_top(out)
  if (identical(scroll, TRUE)) {
    out <- kableExtra::scroll_box(out, width = "100%", height = scroll_box_height)
  }
  if (isTRUE(getOption("knitr.in.progress"))) {
    knitr::knit_meta_add(list(chf_kable_dependency()))
  }
  out
}

# Stop unless `col_width_min` is NULL or whole column numbers of the kable `out`, counted as
# kable() wrote them, a row-name column included. kableExtra's column_spec() stops on any other
# column with an error naming nothing the caller passed, and reads 2.5 as column 2 (#33); chef's
# own writer for an HTML table (chf_style_cells()) keeps the same bounds. A LaTeX kable is checked
# for whole numbers only: column_spec() accepts any column there.
chf_check_col_width_min <- function(col_width_min, out) {
  if (is.null(col_width_min)) {
    return(invisible())
  }
  html <- identical(attr(out, "format"), "html")
  n <- if (html) chf_kable_ncol(out)
  # is.finite() is FALSE for NA as well as for Inf.
  ok <- is.numeric(col_width_min) && all(is.finite(col_width_min)) && all(col_width_min >= 1) &&
    all(col_width_min == round(col_width_min)) && (!html || all(col_width_min <= n))
  if (!ok) {
    got <- if (is.atomic(col_width_min)) {
      paste(as.character(col_width_min), collapse = ", ")
    } else {
      paste0("a ", class(col_width_min)[1])
    }
    stop("chf_kable(): col_width_min must be whole column numbers",
         if (html) paste0(" from 1 to ", n, ", the table's columns") else ", 1 or more",
         "; got ", got, ".", call. = FALSE)
  }
  invisible()
}

# The columns col_width_min can style in the HTML kable `html`, counted as kableExtra 1.4.0's
# column_spec() counts them, the reference this count was built against: read_html() with RECOVER
# and NOERROR, the first <table> in the document, its <tbody>, each element child of that as a row
# and each element child of a row as a cell, a spanning cell or one written by a cell under
# escape = FALSE included. The jth cell of every body row is styled (chf_style_cells() counts cells
# the same way), so the count is the fewest cells in a body row. chf_kable_cells() is not used: it
# leaves out spanning cells, for the width. A body row with no cells (knitr writes one for a table
# with no rows) is left out, and a caption of several pieces, whose first table has no <tbody>, is
# counted in the table that holds the rows; column_spec() stops on both whatever the column, which
# is why chef writes the min-width itself (#41). Where no body row is left the count is the
# header's last row of the table that holds the rows, so the message still names the table's
# columns; with no cells it is 0.
chf_kable_ncol <- function(html) {
  doc <- xml2::read_html(paste(html, collapse = "\n"), options = c("RECOVER", "NOERROR"))
  cells <- function(xpath) {
    n <- xml2::xml_length(xml2::xml_find_all(doc, xpath))
    n[n > 0]
  }
  n <- cells("(//table)[1]/tbody[1]/*")
  if (length(n) == 0) {
    n <- cells("(//table[thead or tbody])[1]/tbody[1]/*")
  }
  if (length(n) == 0) {
    n <- cells("(//table[thead or tbody])[1]/thead[1]/*[last()]")
  }
  if (length(n) == 0) 0L else as.integer(min(n))
}

# How a message names the table: by its caption when that is one string with text in it.
# kable() takes NULL, NA, a factor or several pieces, so none of those may stop the knit.
chf_caption_name <- function(caption_text) {
  cap <- as.character(caption_text)
  if (length(cap) == 1 && !is.na(cap) && nzchar(cap)) {
    return(paste0("\"", cap, "\""))
  }
  "a table"
}

# In the paged PDF, a table that cannot fit the text block on some page gets a warning and the
# chf-kable-wrap class, whose rule lets any word in it break, and each of its cells a min-width of
# 2.5 em (chf_kable_floor()), so the page can hold it and no column narrows to a letter on a page of
# a few long rows (#50). What has to fit is the header with the widest row
# (chf_kable_width()). In a column given col_width_min the floor goes on its header cell only, so
# the caller's min-width stays its body cells' only one. Breaking only the columns that must narrow
# was tried first and dropped: with the rest kept whole they took nearly the whole width, and the
# 13-column test table at 11 px printed 44 pages, not 14 (research/table-pdf-sizing.md). Then a row
# too tall for the text block, which would hang chrome_print() under the rule that keeps rows
# whole (#13), gets a warning and the chf-kable-split class, whose rule starts it on a fresh page and lets it break
# there, or for the first row lets it break in place below the caption (chf_kable_height()). A
# table that is not HTML, or a type size that is not px or pt, is not measured. When the PDF prints,
# chf_kable.js measures each table again in the browser and adds what this missed (#48); these marks
# are the floor it builds on, never removed.
chf_kable_fit <- function(out, font, col_width_min, width_min, caption_text) {
  text_width <- chf_paged_option("chef.width_paged", 589, "width")
  text_height <- chf_paged_option("chef.height_paged", 829, "height")
  px <- chf_font_px(font)
  if (!identical(attr(out, "format"), "html") || is.na(px)) {
    return(out)
  }
  # A caption of several pieces makes kable() write the table that holds the rows inside another;
  # the browser lifts it out, and kableExtra's size stays with the outer table, so the rows print
  # at the body's size, 10 pt in the reports, as for font = NULL.
  if (chf_kable_nested(out)) px <- chf_font_px(NULL)
  m <- chf_kable_min_widths(out, px, col_width_min, width_min)
  need <- if (is.null(m)) 0 else chf_width_need(m)[["page"]]
  if (need > text_width) {
    # sprintf(), not format(): the numbers must not take the session's OutDec.
    warning(
      "chf_kable(): ", chf_caption_name(caption_text), " needs at least ",
      sprintf("%.0f", ceiling(need)), " px for its header and widest row, wider than the ",
      sprintf("%g", text_width), " px text block, so any word in it may break mid-word to fit. ",
      "Fewer columns or smaller type let it fit.",
      call. = FALSE
    )
    out <- chf_table_class(out, "chf-kable-wrap")
    cols <- seq_len(m$ncol)
    floor_px <- sprintf("%.2f", chf_kable_floor(m, text_width, 2.5 * px))
    floor_css <- paste0("min-width: ", floor_px, "px; ")
    # The floor on every table tag too, for chf_kable.js, which narrows it where the browser finds it
    # does not fit and tells R's floor from a col_width_min by it (#48).
    out[] <- gsub("<table\\b([^>]*)>", paste0("<table\\1 data-chf-floor=\"", floor_px, "\">"), out, perl = TRUE)
    # Columns whose body cells carry the caller's min-width; width_min = NULL writes none.
    own <- if (is.null(width_min)) integer() else intersect(cols, as.integer(col_width_min))
    out[] <- chf_style_cells(out, cols, style = floor_css, head = TRUE, body = FALSE)
    out[] <- chf_style_cells(out, setdiff(cols, own), style = floor_css)
  }
  h <- chf_kable_height(out, px, text_width, col_width_min, width_min)
  if (length(h$rows) == 0) {
    return(out)
  }
  # The row and the header beside it, with the table's 2 px border spacing above, between and
  # below them and its 1 px rules, must fit the text block; the first row, the caption too. The estimate reads up to a line or
  # two short of Chrome's on rows near a page tall (research/table-pdf-sizing.md), and a row split
  # that would have fit costs only a page break, so three lines of margin go to splitting.
  # The first row shares its page with the caption: too tall there, it printed cut off.
  above <- h$head + c(h$caption, rep(0, length(h$rows) - 1))
  tall <- which(h$rows + above + 8 > text_height - 3 * chf_kable_type()$line_height * px)
  if (length(tall) == 0) {
    return(out)
  }
  shown <- if (length(tall) > 10) {
    paste0(paste(tall[1:10], collapse = ", "), " and ", length(tall) - 10, " more")
  } else {
    paste(tall, collapse = ", ")
  }
  warning(
    "chf_kable(): ", chf_caption_name(caption_text), " has ",
    if (length(tall) == 1) "a row" else "rows", " too tall to keep on one page of the ",
    sprintf("%g", text_height), " px text block (row", if (length(tall) > 1) "s", " ", shown,
    "), so ", if (length(tall) == 1) "it starts" else "each starts",
    " a new page and may break across pages. Shorter text or smaller type keeps rows whole.",
    call. = FALSE
  )
  out[] <- chf_mark_rows(out, tall, "chf-kable-split")
  out
}

# `cls` added to every table tag of the kable `out`, since a caption of several pieces makes kable()
# write more than one, and in place, so the kableExtra classes and format survive. kableExtra
# writes its attributes in double quotes.
chf_table_class <- function(out, cls) {
  out[] <- gsub("(<table\\b[^>]*?[[:space:]]class=\")([^\"]*)\"", paste0("\\1\\2 ", cls, "\""), out,
                perl = TRUE)
  out[] <- gsub("<table\\b(?![^>]*[[:space:]]class=)", paste0("<table class=\"", cls, "\""), out,
                perl = TRUE)
  out
}

# `caption-side: top` on every caption tag of the HTML kable `out`, in front of any style it has.
# Bootstrap 5 sets `table { caption-side: bottom; }`, which put a scrolling table's caption under
# its last row, out of sight in the scroll box (#60). Inline, since chef's stylesheet joins only a
# knit, never a Shiny app. kableExtra writes its attributes in double quotes.
chf_caption_top <- function(out) {
  if (!identical(attr(out, "format"), "html")) {
    return(out)
  }
  out[] <- gsub("(<caption\\b[^>]*?[[:space:]]style=\")", "\\1caption-side: top; ", out, perl = TRUE)
  out[] <- gsub("<caption\\b(?![^>]*[[:space:]]style=)", "<caption style=\"caption-side: top;\"", out,
                perl = TRUE)
  out
}

# The type chef sets for a chf_kable() table in the paged PDF, in chf_kable.css: the line height of
# its cells and caption (unitless), and its caption's size in px (9 pt) and weight (#46). The
# height estimate reads it, so the two cannot drift apart; tests measured under kableExtra's 16 px
# caption mock it.
chf_kable_type <- function() {
  list(line_height = 1.3, caption_px = 12, caption_bold = TRUE)
}

# In the paged PDF, chef's stylesheet sets the caption's size and weight and the table's line height
# (chf_kable_type()), scoped to the chf-kable-paged class added here to every table tag.
# kableExtra writes `font-size: initial !important` on the caption whenever it is given a type
# size, and an inline `!important` beats every stylesheet rule, so it is removed: chef's caption
# size then holds, and a report's own rule on `caption` beats chef's. Only a kable that carries
# chef's class is changed: a pipe or markdown kable that kableExtra rebuilds in an HTML knit has
# lost it, and keeps kableExtra's caption, which chef's rules would not reach. The web keeps
# kableExtra's caption too, since the web book's theme sets no caption size (#46).
chf_kable_paged_type <- function(out) {
  if (!identical(attr(out, "format"), "html") ||
      !any(grepl("<table\\b[^>]*[[:space:]]class=[\"']([^\"']*[[:space:]])?chf-kable([[:space:]\"'])", out,
                 perl = TRUE))) {
    return(out)
  }
  out <- chf_table_class(out, "chf-kable-paged")
  # Matches kableExtra's style exactly, so this runs before chf_caption_top() adds to it.
  out[] <- gsub("(<caption\\b[^>]*?)[[:space:]]*style=\"font-size: initial !important;\"", "\\1", out,
                perl = TRUE)
  out
}

# Whether the table that holds the rows comes after another table in `html`: kable() writes a
# caption of several pieces as tables around it.
chf_kable_nested <- function(html) {
  doc <- xml2::read_html(paste(html, collapse = "\n"))
  first <- xml2::xml_find_first(doc, "//table")
  main <- xml2::xml_find_first(doc, "(//table[thead or tbody])[1]")
  !inherits(main, "xml_missing") && !identical(xml2::xml_path(first), xml2::xml_path(main))
}

# The text block's width or height in px, from `option` or `default`; anything but one positive
# number stops, naming the option.
chf_paged_option <- function(option, default, what) {
  x <- getOption(option, default)
  if (!is.numeric(x) || length(x) != 1 || !is.finite(x) || x <= 0) {
    stop("chf_kable(): the ", option, " option must be one positive number, the ", what,
         " of the paged PDF's text block in px.", call. = FALSE)
  }
  x
}

# Add `cls` to the body rows `rows` (counted from 1) of the table in `html`: the rows of its
# first tbody, counting only rows at its own level, so a table inside a cell (escape = FALSE) is
# skipped. kableExtra writes attributes in double quotes.
chf_mark_rows <- function(html, rows, cls) {
  x <- paste(html, collapse = "\n")
  open <- regexpr("<tbody\\b[^>]*>", x, perl = TRUE)
  if (open < 0) {
    return(html)
  }
  from <- open + attr(open, "match.length")
  tags <- gregexpr("<(/?)(table|tr|tbody)\\b[^>]*>", substring(x, from), perl = TRUE, ignore.case = TRUE)[[1]]
  if (tags[1] < 0) {
    return(html)
  }
  len <- attr(tags, "match.length")
  depth <- 0
  n <- 0
  hits <- integer()
  for (j in seq_along(tags)) {
    tag <- tolower(substring(x, from + tags[j] - 1, from + tags[j] + len[j] - 2))
    if (startsWith(tag, "</tbody") && depth == 0) break
    if (startsWith(tag, "<table")) depth <- depth + 1
    if (startsWith(tag, "</table")) depth <- depth - 1
    if (depth == 0 && grepl("^<tr\\b", tag)) {
      n <- n + 1
      if (n %in% rows) hits <- c(hits, j)
    }
  }
  # From the last row back, so earlier positions stay put.
  for (j in rev(hits)) {
    at <- from + tags[j] - 1
    tag <- substring(x, at, at + len[j] - 1)
    new <- if (grepl("[[:space:]]class=\"", tag)) {
      sub("([[:space:]]class=\")", paste0("\\1", cls, " "), tag)
    } else {
      sub("^<tr", paste0("<tr class=\"", cls, "\""), tag, ignore.case = TRUE)
    }
    x <- paste0(substring(x, 1, at - 1), new, substring(x, at + len[j]))
  }
  x
}

# Add `style` (CSS declarations, appended to the cell's own style attribute, in either quote or
# case and over any number of lines) to the cells at the columns `cols` of the table in `html` that
# holds the rows: the cells of its body rows where `body`, and of its header rows where `head`. A column is the cell's position among its row's cells, as kableExtra's
# column_spec(), chf_kable_ncol() and chf_kable_cells() count it, so a cell spanning columns is the
# one it starts in and a cell written by another cell under escape = FALSE is a column of its own.
# The table starts at the first <thead> or <tbody> in `html`: a caption of several pieces makes
# kable() write the table that holds the rows inside others, which have neither. Every body of it is
# styled, never its footer or a table inside a cell, and the count starts again at each <tr> and
# <tbody>, since a row the browser opens itself has none. A cell with no style attribute gets one,
# as column_spec() writes it. kableExtra 1.4.0's column_spec() stops on a table with no body rows, a
# caption of several pieces, a body row with no cells and a second body (#41); this styles them.
chf_style_cells <- function(html, cols, style = NULL, head = FALSE, body = TRUE) {
  x <- paste(html, collapse = "\n")
  start <- regexpr("<(thead|tbody)\\b[^>]*>", x, perl = TRUE, ignore.case = TRUE)
  if (start < 0 || length(cols) == 0 || is.null(style) || !(head || body)) {
    return(x)
  }
  tags <- gregexpr("<(/?)(table|thead|tbody|tfoot|tr|th|td)\\b[^>]*>", substring(x, start), perl = TRUE,
                   ignore.case = TRUE)[[1]]
  len <- attr(tags, "match.length")
  depth <- 0
  section <- ""
  col <- 0
  hits <- integer()
  for (j in seq_along(tags)) {
    tag <- substring(x, start + tags[j] - 1, start + tags[j] + len[j] - 2)
    closing <- startsWith(tag, "</")
    name <- tolower(sub("^</?([A-Za-z]+).*$", "\\1", tag))
    if (name == "table") {
      if (closing && depth == 0) break
      depth <- depth + if (closing) -1 else 1
      next
    }
    if (depth > 0) next
    if (name %in% c("thead", "tbody", "tfoot")) {
      section <- if (closing) "" else name
      col <- 0
    } else if (name == "tr") {
      if (!closing) col <- 0
    } else if (!closing) {
      col <- col + 1
      if (col %in% cols && ((body && section == "tbody") || (head && section == "thead"))) {
        hits <- c(hits, j)
      }
    }
  }
  # From the last cell back, so earlier positions stay put.
  for (j in rev(hits)) {
    at <- start + tags[j] - 1
    new <- substring(x, at, at + len[j] - 1)
    # An attribute name in any case, and a value over any number of lines.
    own <- "(?is)(\\sstyle\\s*=\\s*)([\"'])(.*?)\\2"
    new <- if (grepl(own, new, perl = TRUE)) {
      # Pasted, not a replacement string, so a backslash in the style is not read as a reference.
      m <- regexec(own, new, perl = TRUE)
      p <- regmatches(new, m)[[1]]
      # A declaration the cell's own style leaves unterminated would swallow chef's, and the
      # browser would drop both; a style ending in `;` is joined as column_spec() joins it. The
      # value is read decoded, as the browser reads it: `&quot;` ends in `;` only as text.
      own_style <- if (grepl("&", p[4], fixed = TRUE)) {
        xml2::xml_text(xml2::read_html(paste0("<p>", p[4], "</p>")))
      } else {
        p[4]
      }
      sep <- if (nzchar(trimws(own_style)) && !grepl(";[[:space:]]*$", own_style)) "; " else ""
      paste0(substring(new, 1, m[[1]][1] - 1), p[2], p[3], p[4], sep, chf_html_attr(style), p[3],
             substring(new, m[[1]][1] + attr(m[[1]], "match.length")[1]))
    } else {
      paste0(sub(">$", "", new), " style=\"", chf_html_attr(style), "\">")
    }
    x <- paste0(substring(x, 1, at - 1), new, substring(x, at + len[j]))
  }
  x
}

# `x` written for an HTML attribute value in either quote.
chf_html_attr <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("\"", "&quot;", x, fixed = TRUE)
  x <- gsub("'", "&#39;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}

# The type size in px as kableExtra writes `font`: a number is px, and "12px" or "9pt" are
# read; NULL leaves the body's size, 10 pt (13.33 px) in the reports. Anything else (an em, a
# keyword) is NA, and the table is not measured.
chf_font_px <- function(font) {
  if (is.null(font)) {
    return(40 / 3)
  }
  if (is.numeric(font) && length(font) == 1 && is.finite(font) && font > 0) {
    return(as.numeric(font))
  }
  if (is.character(font) && length(font) == 1 && !is.na(font)) {
    m <- regmatches(font, regexec(
      "^[[:space:]]*([0-9]*\\.?[0-9]+)[[:space:]]*(px|pt)[[:space:]]*$", font
    ))[[1]]
    if (length(m) > 0) {
      return(as.numeric(m[2]) * if (m[3] == "pt") 4 / 3 else 1)
    }
  }
  NA_real_
}

# The narrowest widths, in CSS px, at which a table written by knitr::kable() as HTML can be
# laid out in the paged PDF (#10, research/table-pdf-sizing.md). A column is as narrow as its
# widest run of text Chrome cannot break, plus the cell's padding, and the columns are spaced.
# `table` is the whole table's, which Chrome's own min-content width matches to within a few
# px. `page` is the widest the table can be on any one page: paged.js lays the table out a
# page at a time, so a page holds the header and some of the rows, and a page with the header
# and only the widest row cannot be narrower than this. With no rows it is the header's.
# `font` is the type size in px; `col_width_min` and `width_min` are chf_kable()'s, a floor
# under those columns' body cells. `broken` are columns whose words may break anywhere, each as
# narrow as its widest character but no narrower than `floor_px`, as chf_kable_fit() marks them
# (chf_width_need()).
chf_kable_width <- function(kable_html, font, col_width_min = NULL, width_min = "1.0in",
                            broken = integer(), floor_px = 0) {
  m <- chf_kable_min_widths(kable_html, font, col_width_min, width_min)
  if (is.null(m)) {
    return(c(table = 0, page = 0))
  }
  chf_width_need(m, broken, floor_px)
}

# The narrowest width in px of each cell of a table written by knitr::kable() as HTML, laid out in
# columns: `header` per column and `body` per body row and column, as its widest run of text
# Chrome cannot break, and `header_char` and `body_char` as its widest character, for a column
# whose words may break anywhere. `cwm` and `cwm_px` are chf_kable()'s col_width_min columns and
# their floor in px (NA for a unit that depends on the layout). NULL for no table or no cells.
chf_kable_min_widths <- function(kable_html, font, col_width_min = NULL, width_min = "1.0in") {
  k <- chf_kable_cells(kable_html)
  if (is.null(k)) {
    return(NULL)
  }
  col <- k$col
  head <- k$head
  row <- k$row
  runs <- chf_unbreakable(k$text)
  chars <- lapply(runs, function(r) unique(unlist(strsplit(r, ""))))
  # Header cells are bold (the browser's default for th), body cells regular.
  px <- chf_text_px(unique(c(unlist(runs[!head]), unlist(chars[!head]))),
                    unique(c(unlist(runs[head]), unlist(chars[head]))), font)
  widest <- function(parts) {
    vapply(seq_along(parts), function(i) {
      r <- parts[[i]]
      if (length(r) == 0) 0 else max((if (head[i]) px$bold else px$regular)[r])
    }, numeric(1))
  }
  cell_px <- widest(runs)
  char_px <- widest(chars)
  ncol <- max(col)
  header <- header_char <- numeric(ncol)
  for (i in which(head)) {
    header[col[i]] <- max(header[col[i]], cell_px[i])
    header_char[col[i]] <- max(header_char[col[i]], char_px[i])
  }
  body_rows <- sort(unique(row[!head]))
  body <- body_char <- matrix(0, nrow = length(body_rows), ncol = ncol)
  if (any(!head)) {
    at <- cbind(match(row[!head], body_rows), col[!head])
    body[at] <- cell_px[!head]
    body_char[at] <- char_px[!head]
  }
  list(header = header, header_char = header_char, body = body, body_char = body_char,
       ncol = ncol,
       cwm = if (is.null(width_min)) integer() else intersect(as.integer(col_width_min), seq_len(ncol)),
       cwm_px = chf_css_px(width_min, font))
}

# The narrowest widths in px (`table` and `page`, as chf_kable_width() reads them) of the table
# measured in `m` (chf_kable_min_widths()) when the columns `broken` may break their words anywhere:
# each of their cells is then as narrow as its widest character, and no narrower than `floor_px`,
# except the body cells of a col_width_min column, whose floor is the caller's.
chf_width_need <- function(m, broken = integer(), floor_px = 0) {
  header <- m$header
  body <- m$body
  b <- intersect(as.integer(broken), seq_len(m$ncol))
  header[b] <- pmax(m$header_char[b], floor_px)
  if (nrow(body) > 0) {
    body[, b] <- m$body_char[, b, drop = FALSE]
    nb <- setdiff(b, m$cwm)
    body[, nb] <- pmax(body[, nb, drop = FALSE], floor_px)
    if (length(m$cwm) > 0 && !is.na(m$cwm_px)) {
      body[, m$cwm] <- pmax(body[, m$cwm, drop = FALSE], m$cwm_px)
    }
  }
  # The browser's defaults, which neither kableExtra nor pagedown changes: 1 px of padding on
  # each side of a cell, and border-spacing of 2 px between the columns and at both edges.
  edges <- 2 * m$ncol + 2 * (m$ncol + 1)
  if (nrow(body) == 0) {
    return(c(table = sum(header), page = sum(header)) + edges)
  }
  with_header <- pmax(body, matrix(header, nrow(body), m$ncol, byrow = TRUE))
  c(table = sum(apply(with_header, 2, max)), page = max(rowSums(with_header))) + edges
}

# The floor in px under every column of the table measured in `m` (chf_kable_min_widths()) once
# all of its words may break (#50): `floor_px`, the floor wanted, where the table's header and widest
# row then fit `text_width` px, and otherwise narrowed until they do, to 0 at least (where even that
# does not fit, the widest characters are too wide, as when every word could break before #50). It
# does not count each column's widest character in the cap beyond that. Rounded down to a
# hundredth of a px, as it is written.
chf_kable_floor <- function(m, text_width, floor_px) {
  cols <- seq_len(m$ncol)
  fits <- function(f) chf_width_need(m, cols, f)[["page"]] <= text_width
  floor_px <- floor(floor_px * 100) / 100
  if (fits(floor_px)) {
    return(floor_px)
  }
  lo <- 0
  hi <- floor_px
  if (fits(lo)) {
    for (i in seq_len(40)) {
      mid <- (lo + hi) / 2
      if (fits(mid)) lo <- mid else hi <- mid
    }
  }
  floor(lo * 100) / 100
}

# The cells of a table written by knitr::kable() as HTML: their text, column, row (counted within
# the header or the body), whether they are header cells, and their style attribute, or NULL for
# no table or no cells.
# A line break in a cell (`<br>`, under escape = FALSE) becomes `br`: "\n" for the width, where
# it is somewhere to break as a space is and pandoc joins no abbreviation across it, or a mark the
# height estimate reads as a forced line break, where a newline in the text is only a space.
chf_kable_cells <- function(kable_html, br = "\n") {
  html <- gsub("<br[[:space:]]*/?>", br, paste(kable_html, collapse = "\n"), ignore.case = TRUE)
  # The table that holds the rows: kable() writes a caption of several pieces as tables
  # nested around it, each holding one piece.
  table <- xml2::xml_find_first(xml2::read_html(html), "(//table[thead or tbody])[1]")
  if (inherits(table, "xml_missing")) {
    return(NULL)
  }
  cells <- xml2::xml_find_all(table, "./thead/tr/th|./thead/tr/td|./tbody/tr/th|./tbody/tr/td")
  # A cell spanning columns narrows each of them less than its own width; it is left out.
  span <- suppressWarnings(as.integer(xml2::xml_attr(cells, "colspan", default = "1")))
  cells <- cells[is.na(span) | span <= 1]
  if (length(cells) == 0) {
    return(NULL)
  }
  # The caption of the table that holds the rows, and those of the tables kable() writes around it
  # for a caption of several pieces.
  all_caps <- xml2::xml_find_all(xml2::read_html(html), "//caption")
  own <- xml2::xml_find_all(table, "./caption")
  list(
    caption = xml2::xml_text(own),
    caption_outer = setdiff(xml2::xml_text(all_caps), xml2::xml_text(own)),
    text = xml2::xml_text(cells),
    col = xml2::xml_find_num(cells, "count(preceding-sibling::*)") + 1,
    head = xml2::xml_find_lgl(cells, "boolean(ancestor::thead)"),
    row = xml2::xml_find_num(cells, "count(../preceding-sibling::tr)") + 1,
    style = xml2::xml_attr(cells, "style", default = "")
  )
}

# The height in CSS px of the header and of each body row of a table written by knitr::kable()
# as HTML, each body row laid out on a page of its own with the header, as paged.js lays it out
# when it moves a row to a fresh page (#13, research/table-engine/probe_row_height.R). Chrome
# sizes the columns by CSS's automatic table layout: a column is never narrower than its widest
# unbreakable run nor, while the text width allows, than its widest line, and the table is as
# wide as its content, up to the text block (pagedown loads no stylesheet that makes kableExtra's
# `full_width = TRUE` stretch it). Each cell's words then fill
# lines of its column greedily, and a line is chef's line height times the type size (1.3,
# chf_kable_type(), which chf_kable.css sets on the cells in the paged PDF). `font` is the
# type size in px; `text_width` the text block's width in px; `col_width_min` and `width_min` are
# chf_kable()'s. In a table marked chf-kable-wrap any word may break, and a cell's own min-width
# (chef's floor, or col_width_min's) is a floor under it, both read from the HTML, so the estimate
# is of the table as chf_kable_fit() marked it.
# The caption shares the first row's page: chef sets its type (chf_kable_type(), 9 pt bold, line
# height 15.6 px; kableExtra's 16 px for a kable without chef's class), and it wraps within the
# table's width; a bookdown label prints as
# "Table 0.0:". Returns list(head = <px of the header beside each body row>, rows = <px per body
# row>, caption = <px of the caption, beside the first row>).
chf_kable_height <- function(kable_html, font, text_width, col_width_min = NULL,
                             width_min = "1.0in") {
  # U+2028, LINE SEPARATOR, marks a <br>: a newline in the text is a space in HTML.
  k <- chf_kable_cells(kable_html, br = "\u2028")
  if (is.null(k) || !any(!k$head)) {
    return(list(head = numeric(), rows = numeric(), caption = 0))
  }
  type <- chf_kable_type()
  # A kable chf_kable_paged_type() left alone (a pipe or markdown kable kableExtra rebuilt, which
  # has lost chef's class) keeps kableExtra's caption: the browser's 16 px, in regular weight.
  if (!any(grepl("chf-kable-paged", kable_html, fixed = TRUE))) {
    type$caption_px <- 16
    type$caption_bold <- FALSE
  }
  lh <- type$line_height * font
  pad <- 2
  text <- k$text
  text[is.na(text)] <- ""
  ncol <- max(k$col)
  # The text as pandoc writes it (abbreviations joined, dashes), then its lines (a line break in
  # a cell) and the words of each line (Chrome breaks at every space).
  runs <- chf_unbreakable(gsub("\u2028", "\n", text, fixed = TRUE))
  prepared <- chf_pandoc_text(text)
  lines <- strsplit(prepared, "\u2028", fixed = TRUE)
  words <- lapply(lines, function(l) lapply(strsplit(l, "[ \t\n\r\f]+"), function(w) w[nzchar(w)]))
  all_words <- function(h) unique(c(unlist(words[k$head == h]), unlist(runs[k$head == h])))
  px <- chf_text_px(all_words(FALSE), all_words(TRUE), font)
  space <- chf_text_px(c("a a", "aa"), character(), font)$regular
  space <- unname(space[1] - space[2])
  width_of <- function(i, w) unname((if (k$head[i]) px$bold else px$regular)[w])
  # In a table marked chf-kable-wrap a word wider than its column breaks between characters.
  # Every character of the words wrapped below and of the runs, so none is unmeasured; one that
  # is (none should be) counts as the widest measured.
  wrap <- any(grepl("chf-kable-wrap", kable_html, fixed = TRUE))
  chars <- if (wrap) unique(unlist(strsplit(c(unlist(runs), unlist(words)), ""))) else character()
  char_px <- chf_text_px(chars, chars, font)
  char_of <- function(i, ch) {
    v <- unname((if (k$head[i]) char_px$bold else char_px$regular)[ch])
    v[is.na(v)] <- max(c(char_px$bold, char_px$regular, 0))
    v
  }
  # Each cell's narrowest and widest content width.
  cell_min <- cell_max <- numeric(length(text))
  for (i in seq_along(text)) {
    r <- runs[[i]]
    cell_min[i] <- if (length(r) == 0) 0 else max(width_of(i, r))
    if (wrap && length(r) > 0) {
      # Any word may break, so a column can be as narrow as one character.
      cell_min[i] <- max(char_of(i, unique(unlist(strsplit(r, "")))))
    }
    cell_max[i] <- max(0, vapply(words[[i]], function(w) {
      if (length(w) == 0) 0 else sum(width_of(i, w)) + space * (length(w) - 1)
    }, numeric(1)))
  }
  floor_px <- chf_css_px(width_min, font)
  floored <- !k$head & k$col %in% as.integer(col_width_min) & !is.na(floor_px)
  cell_min[floored] <- pmax(cell_min[floored], floor_px)
  cell_max[floored] <- pmax(cell_max[floored], floor_px)
  # A cell's own min-width, the last such declaration in its style, as the browser reads it: the
  # property in any case, and the value without an `!important`.
  own_min <- vapply(strsplit(k$style, ";", fixed = TRUE), function(d) {
    d <- grep("^[[:space:]]*min-width[[:space:]]*:", d, value = TRUE, ignore.case = TRUE)
    if (length(d) == 0) {
      return(NA_real_)
    }
    v <- sub("^[^:]*:", "", d[length(d)])
    chf_css_px(trimws(sub("!important", "", v, ignore.case = TRUE)), font)
  }, numeric(1))
  has_min <- !is.na(own_min)
  cell_min[has_min] <- pmax(cell_min[has_min], own_min[has_min])
  cell_max[has_min] <- pmax(cell_max[has_min], own_min[has_min])
  avail <- text_width - 2 * (ncol + 1)
  layout <- function(idx) {
    mn <- mx <- numeric(ncol)
    for (i in idx) {
      mn[k$col[i]] <- max(mn[k$col[i]], cell_min[i] + pad)
      mx[k$col[i]] <- max(mx[k$col[i]], cell_max[i] + pad)
    }
    mx <- pmax(mx, mn)
    if (sum(mx) <= avail) {
      mx
    } else if (sum(mn) >= avail) {
      mn
    } else {
      mn + (mx - mn) * (avail - sum(mn)) / (sum(mx) - sum(mn))
    }
  }
  # How many lines cell i takes in a column `w` px wide.
  n_lines <- function(i, w) {
    room <- max(w - pad, 1)
    total <- 0
    for (l in words[[i]]) {
      if (length(l) == 0) {
        total <- total + 1
        next
      }
      n <- 1
      used <- 0
      for (wd in l) {
        ww <- width_of(i, wd)
        if (ww > room) {
          # A word wider than the column breaks where it can: at its own break points, or
          # anywhere in a table marked chf-kable-wrap.
          parts <- chf_unbreakable(wd)[[1]]
          if (used > 0) {
            n <- n + 1
            used <- 0
          }
          for (part in parts) {
            q <- width_of(i, part)
            if (is.na(q)) q <- ww
            if (used > 0 && used + q > room) {
              n <- n + 1
              used <- 0
            }
            if (q > room && wrap) {
              for (cw in char_of(i, strsplit(part, "")[[1]])) {
                if (used > 0 && used + cw > room) {
                  n <- n + 1
                  used <- 0
                }
                used <- used + cw
              }
            } else {
              used <- used + q
            }
          }
          next
        }
        need <- if (used == 0) ww else used + space + ww
        if (need > room && used > 0) {
          n <- n + 1
          used <- ww
        } else {
          used <- need
        }
      }
      total <- total + n
    }
    max(total, 1)
  }
  height <- function(idx, cols) {
    max(vapply(idx, function(i) n_lines(i, cols[k$col[i]]), numeric(1))) * lh + pad
  }
  hd <- which(k$head)
  body_rows <- sort(unique(k$row[!k$head]))
  # The header is laid out with each row, in the same columns: a tall cell that takes the width
  # can make the header itself much taller.
  both <- vapply(body_rows, function(r) {
    b <- which(!k$head & k$row == r)
    cols <- layout(c(hd, b))
    c(if (length(hd) == 0) 0 else height(hd, cols), height(b, cols))
  }, numeric(2))
  # The caption, in chef's type, wrapped in the table's width beside the first row. The pieces of a
  # caption of several pieces sit in tables the browser lifts out empty, each as wide as its
  # caption's longest word, so each wraps there.
  first <- which(!k$head & k$row == body_rows[1])
  table_w <- min(sum(layout(c(hd, first))) + 2 * (ncol + 1), text_width)
  caption_lines <- function(caps, width) {
    caps <- sub("^\\(\\\\?#tab:[^)]*\\)", "Table 0.0: ", trimws(caps))
    caps <- caps[nzchar(caps)]
    if (length(caps) == 0) {
      return(0)
    }
    cw <- lapply(strsplit(chf_pandoc_text(caps), "[ \t\n\r\f\u2028]+"), function(w) w[nzchar(w)])
    face <- if (type$caption_bold) "bold" else "regular"
    cwp <- chf_text_px(unique(unlist(cw)), unique(unlist(cw)), type$caption_px)[[face]]
    csp <- chf_text_px(c("a a", "aa"), c("a a", "aa"), type$caption_px)[[face]]
    csp <- unname(csp[1] - csp[2])
    total <- 0
    for (w in cw) {
      xs <- unname(cwp[w])
      room <- if (is.null(width)) max(c(xs, 0)) else width
      n <- 1
      used <- 0
      for (x in xs) {
        need <- if (used == 0) x else used + csp + x
        if (need > room && used > 0) {
          n <- n + 1
          used <- x
        } else {
          used <- need
        }
      }
      total <- total + n
    }
    total
  }
  caption_px <- type$line_height * type$caption_px *
    (caption_lines(k$caption, table_w) + caption_lines(k$caption_outer, NULL))
  list(head = both[1, ], rows = both[2, ], caption = caption_px)
}

# pandoc reads the text of each cell in the kable's raw HTML as Markdown, so a cell that starts
# with a list marker (`-`, `+`, `*`, `1.`, `2019.`, `a)`, `(1)`, `iv.`, `#.`, `(@)`, a capital
# letter and a period before two spaces) becomes a list and loses its marker; one that starts with
# `|` becomes a line block, and one that starts with `[1]:` a link reference, each losing the
# cell's </td>; and one that starts with `[^1]:` becomes a footnote that takes the rest of the
# table (research/table-engine/probe_markdown_cells.R). A `>` cannot start a blockquote: kableExtra
# writes it back as `&gt;`, even under escape = FALSE. Each such th or td gets its text wrapped in a
# span, which pandoc reads as text: the cell prints as written, and the Markdown inside it
# (emphasis, smart's dashes) still applies (#26). The span goes around the whole text, since one
# around a `*` alone pairs with a later `*` and pandoc writes overlapping tags. The pattern errs
# wide (`B.` alone, `p. 12`), which is harmless: a span around text pandoc would have left as text
# changes nothing it writes. A cell that holds a table (escape = FALSE) is left as it is, so no
# span closes inside it. `x` is the table's HTML.
chf_pandoc_escape <- function(x) {
  # Markers that make a list only with a space or the cell's end after them.
  list_marker <- paste0(
    "(?:[-+*|]|\\((?:[0-9]+|[A-Za-z]|[ivxlcdmIVXLCDM]+|#|@[\\w-]*)\\)|",
    "(?:[0-9]+|[a-z]|[ivxlcdmIVXLCDM]+|#|@[\\w-]*)[.)]|[A-Z]\\)|",
    "[A-Z]\\.(?=[ \t]{2}|[ \t]*</t[hd]>))(?=[ \t\r\n\f]|</t[hd]>)"
  )
  # A link reference or footnote definition, whatever follows.
  block_marker <- "\\[[^]\r\n]*\\]:"
  # The span takes the cell's spaces too, so it is the cell's only child: kableExtra's
  # column_spec(link = ) empties the cell's first text node and adds a link holding the text,
  # which then empties the span rather than leaving its text printed beside the link.
  gsub(
    paste0("(?s)(<t([hd])\\b[^>]*>)([ \t\r\n\f]*(?:", list_marker, "|", block_marker,
           ")(?:(?!<table\\b).)*?)(</t\\2>)"),
    "\\1<span>\\3</span>\\4", x, perl = TRUE
  )
}

# Each string in `x` as pandoc's smart extension writes it: an abbreviation in its list joined to
# the next word with a non-breaking space, wherever no letter or digit comes before it and spaces,
# not a line break (a newline, or U+2028 for a <br>), come after; `---` an em dash, `--` an en
# dash, `...` an ellipsis. NA is "".
chf_pandoc_text <- function(x) {
  abbr <- gsub(".", "\\.", chf_pandoc_abbreviations, fixed = TRUE)
  joined <- gsub(
    paste0("(?<![\\p{L}\\p{N}])(", paste(abbr, collapse = "|"), ")[ \t]+(?=[^ \t\n\r\f\u2028])"),
    "\\1\u00a0", x, perl = TRUE
  )
  joined[is.na(joined)] <- ""
  joined <- gsub("---", "\u2014", joined, fixed = TRUE)
  joined <- gsub("--", "\u2013", joined, fixed = TRUE)
  gsub("...", "\u2026", joined, fixed = TRUE)
}

# For each string in `x`, the runs Chrome cannot break, checked against Chrome 157 over every
# printable ASCII punctuation mark and the common non-ASCII ones, between letters and digits
# and beside a space (research/table-engine/probe_breaks.R). Chrome breaks at every ASCII
# space. Inside the words between, ICU's line breaker (Unicode's rules) gives Chrome's breaks
# but four: Chrome does not break after `/`, `+`, `!`, `|` or `}` (`culvert/bridge`, `C++`);
# it keeps an en dash that starts a word on the word after it; and it does break after a hyphen
# between letters or digits (`Chuchinka-` `Colbourne`, `2019-` `07-` `09`), and after one that
# starts a word before a letter. pandoc's smart
# extension first joins an abbreviation in its list to the next word with a non-breaking space,
# inside the kable's HTML too, wherever no letter or digit comes before it and spaces, not a
# line break, come after: "Ltd. Electrofishing" and "(e.g. Ford)" are one run each.
chf_unbreakable <- function(x) {
  words <- strsplit(chf_pandoc_text(x), "[ \t\n\r\f]+")
  lapply(words, function(w) {
    w <- w[nzchar(w)]
    if (length(w) == 0) {
      return(character())
    }
    unlist(lapply(stringi::stri_split_boundaries(w, type = "line"), function(r) {
      out <- character()
      carry <- ""
      for (i in seq_along(r)) {
        piece <- paste0(carry, r[i])
        # Chrome goes on past these where ICU breaks: after / + ! | }, and after an en dash
        # that starts the word.
        if (grepl("[/+!|}]$", piece) || (i == 1 && piece == "\u2013")) {
          carry <- piece
        } else {
          out <- c(out, piece)
          carry <- ""
        }
      }
      out <- c(out, carry)
      # And after a hyphen between letters or digits, or one that starts the word before an
      # ASCII letter (-efgh), but not before a digit (-5) or another letter (-ete).
      out <- unlist(strsplit(out, paste0("(?:(?<=[\\p{L}\\p{N}]-)(?=[\\p{L}\\p{N}])|",
                                         "(?<=^-)(?=[A-Za-z]))"), perl = TRUE),
                    use.names = FALSE)
      out[nzchar(out)]
    }), use.names = FALSE)
  })
}

# The width in px at `font` px of each of `regular` and `bold`, as named vectors, with the
# metrics of Helvetica that R's PDF device carries, so the result is the same on every machine.
# A PDF device is opened for it and closed after, and the caller's device is made current
# again. The device rounds a size to a whole point, whether it comes from `ps` or `cex` (6.75 pt
# measures as 7), so words are measured at 12 pt, which is 16 px, and scaled.
chf_text_px <- function(regular, bold, font) {
  old <- grDevices::dev.cur()
  # The family and encoding are named, so the session's pdf.options() cannot change them.
  grDevices::pdf(NULL, pointsize = 12, family = "Helvetica", encoding = "ISOLatin1.enc")
  on.exit({
    grDevices::dev.off()
    if (old > 1) grDevices::dev.set(old)
  }, add = TRUE)
  measure <- function(words, face) {
    words <- unique(words)
    # A character outside Latin-1 has no Helvetica metric here. Helvetica's AE ligature, one em
    # wide, stands in for it: as wide as an em dash, an ellipsis or an ideograph, and wider than
    # most other letters, so the table reads wider, not narrower.
    latin1 <- gsub("[^\\x{01}-\\x{FF}]", "\u00c6", words, perl = TRUE)
    # The device's encoding gives "-" the width of a minus sign; Chrome draws a hyphen, which is
    # the soft hyphen's glyph here. A soft hyphen ends a run, where Chrome shows it as a hyphen.
    latin1 <- gsub("-", "\u00ad", latin1, fixed = TRUE)
    w <- graphics::strwidth(latin1, units = "inches", cex = 1, font = face) * 96 * font / 16
    stats::setNames(w, words)
  }
  list(regular = measure(regular, 1L), bold = measure(bold, 2L))
}

# A CSS length as px at `font` px type, or NA for a unit that depends on the layout (%).
chf_css_px <- function(x, font) {
  if (!is.character(x) || length(x) != 1 || is.na(x)) {
    return(NA_real_)
  }
  m <- regmatches(x, regexec(
    "^[[:space:]]*([0-9]*\\.?[0-9]+)[[:space:]]*(px|in|cm|mm|pt|pc|em)?[[:space:]]*$", x
  ))[[1]]
  if (length(m) == 0) {
    return(NA_real_)
  }
  unit <- if (nzchar(m[3])) m[3] else "px"
  as.numeric(m[2]) * switch(unit, px = 1, `in` = 96, cm = 96 / 2.54, mm = 96 / 25.4,
                            pt = 96 / 72, pc = 16, em = font)
}

# pandoc's default abbreviations (pandoc 3.9.0.2, `pandoc --print-default-data-file
# abbreviations`): its smart extension writes a non-breaking space after each.
chf_pandoc_abbreviations <- c(
  "aet.", "aetat.", "al.", "Apr.", "Aug.", "bk.", "Bros.", "c.", "Capt.", "cf.", "ch.", "chap.",
  "chs.", "Co.", "col.", "Corp.", "cp.", "d.", "Dec.", "Dr.", "e.g.", "ed.", "eds.", "esp.", "f.",
  "fasc.", "Feb.", "ff.", "fig.", "fl.", "fol.", "fols.", "Fr.", "Gen.", "Gov.", "Hon.", "i.e.",
  "ill.", "Inc.", "incl.", "Jan.", "Jr.", "Jul.", "Jun.", "Ltd.", "M.A.", "M.D.", "Mar.", "Mr.",
  "Mrs.", "Ms.", "n.", "n.b.", "nn.", "No.", "Nov.", "Oct.", "p.", "Ph.D.", "pp.", "Pres.",
  "Prof.", "pt.", "q.v.", "Rep.", "Rev.", "s.v.", "s.vv.", "saec.", "sec.", "Sen.", "Sep.",
  "Sept.", "Sgt.", "Sr.", "St.", "univ.", "viz.", "vol.", "vs."
)

# The stylesheet that keeps a chf_kable() table's rows whole across pages, and the paged.js handlers
# that mark in the browser what chf_kable_fit()'s estimate missed (#48) and move a table whole to the
# next page when its first row does not fit below its caption (#34). Their directory holds nothing
# else: Shiny serves a dependency's whole directory, whatever all_files says.
chf_kable_dependency <- function() {
  htmltools::htmlDependency(
    name = "chef-kable",
    version = getNamespaceVersion("chef")[[1]],
    src = c(file = system.file("chf_kable", package = "chef")),
    stylesheet = "chf_kable.css",
    script = "chf_kable.js"
  )
}
