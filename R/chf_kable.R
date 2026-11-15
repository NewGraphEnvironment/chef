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
#' * **Type size per output**, from [chf_font()].
#'
#' The caption comes from `caption_text`. bookdown numbers it, and a cross-reference to the
#' chunk's label (`tab:` and the label) refers to it, as it does for `fpr_kable()`.
#'
#' The table is always HTML, so it belongs in an HTML output: the paged PDF, the web book
#' or a Shiny app.
#'
#' The `scroll = TRUE` message goes where knitr sends messages, which is the document
#' itself unless the chunk sets `message = FALSE`.
#'
#' The stylesheet joins the document when the chunk runs, so a chunk with `cache = TRUE`
#' that is read back from the cache does not bring it, and its rows can split again.
#'
#' Limits:
#'
#' * A table made this way is not listed in pagedown's List of Tables. pagedown builds
#'   that list from pandoc's own tables, and kableExtra writes raw HTML, as every other
#'   table engine tested does
#'   ([chef#12](https://github.com/NewGraphEnvironment/chef/issues/12)).
#' * A table too wide for the page can hang `pagedown::chrome_print()`. Keep the columns
#'   few enough, or the type small enough, to fit the text block.
#' * A row too tall to fit on one page, such as a cell of a few thousand characters in a
#'   narrow column, also hangs `pagedown::chrome_print()`, because the row cannot be kept
#'   whole ([chef#13](https://github.com/NewGraphEnvironment/chef/issues/13)).
#'
#' @param dat A data frame.
#' @param caption_text The caption, as a string.
#' @param font The type size, which kableExtra reads as pixels. Defaults to [chf_font()],
#'   the report's size for the output being rendered.
#' @param footnote_text A footnote, as a string, or `NULL` for none.
#' @param scroll `NULL` for a scroll box on the web and none in the paged PDF; `TRUE` for
#'   a scroll box on the web (never in the paged PDF); anything else for none.
#' @param scroll_box_height The height of the scroll box, as a CSS length.
#' @param col_width_min The columns, by number, that get a minimum width, or `NULL`.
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
  if (!is.null(footnote_text)) {
    out <- kableExtra::footnote(out, symbol = footnote_text)
  }
  if (!is.null(col_width_min)) {
    out <- kableExtra::column_spec(out, column = col_width_min, width_min = width_min)
  }
  if (is.null(scroll)) {
    scroll <- !paged
  } else if (identical(scroll, TRUE) && paged) {
    # A caption names the table only when it is one string with text in it: kable()
    # takes NULL, NA, a factor or several pieces, so none of those may stop the knit here.
    cap <- as.character(caption_text)
    message(
      "chf_kable(): no scroll box for ",
      if (length(cap) == 1 && !is.na(cap) && nzchar(cap)) {
        paste0("\"", cap, "\"")
      } else {
        "a table"
      },
      " in the paged PDF, where it would print only the first rows. scroll = TRUE is ",
      "ignored there."
    )
    scroll <- FALSE
  }
  if (identical(scroll, TRUE)) {
    out <- kableExtra::scroll_box(out, width = "100%", height = scroll_box_height)
  }
  if (isTRUE(getOption("knitr.in.progress"))) {
    knitr::knit_meta_add(list(chf_kable_dependency()))
  }
  out
}

# The stylesheet that keeps a chf_kable() table's rows whole across pages.
chf_kable_dependency <- function() {
  htmltools::htmlDependency(
    name = "chef-kable",
    version = getNamespaceVersion("chef")[[1]],
    src = c(file = system.file("css", package = "chef")),
    stylesheet = "chf_kable.css"
  )
}
