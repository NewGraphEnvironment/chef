#' An interactive table for the web book and Shiny
#'
#' Builds an interactive table with DT, the table a report puts in the web book or a Shiny
#' app. It replaces `my_dt_table()` from staticimports and takes its arguments, by name and
#' in order, so an existing call works unchanged. The one exception is `style_input`, which
#' `my_dt_table()` never read. The table it builds is `my_dt_table()`'s:
#'
#' * a filter box above each column;
#' * Excel and CSV buttons that export the rows the filters leave;
#' * the first `cols_freeze_left` columns frozen while the rest scroll sideways;
#' * columns the reader can drag into another order;
#' * a choice of 5, 10, 25 or 50 rows a page, or all of them;
#' * no row names.
#'
#' The type size comes from [chf_font()], so a report sets it once for `chf_dt()` and
#' [chf_kable()] together.
#'
#' A caption given as `caption` in `...` is DT's own and is not numbered by bookdown.
#'
#' In a Shiny app, return the table from `DT::renderDT(chf_dt(dat), server = FALSE)`. With
#' `renderDT()`'s default, `server = TRUE`, the browser holds one page of rows at a time, so
#' the buttons export only the page on screen.
#'
#' Limits:
#'
#' * The table belongs in the web book or a Shiny app. In the paged PDF it prints only its
#'   first page of rows, so a report gives the paged PDF a [chf_kable()] table instead,
#'   choosing between the two with [chf_output()].
#' * `chf_dt()` sets `options`, `filter`, `class`, `extensions` and `rownames` itself, so
#'   any of these in `...` stops with an error, as in `my_dt_table()`.
#'
#' @param dat A data frame.
#' @param cols_freeze_left How many columns, from the left, stay in place while the rest
#'   scroll sideways. `0` freezes none.
#' @param page_length How many rows a page shows at first.
#' @param col_align The DataTables class that aligns every column, such as `"dt-center"`,
#'   `"dt-left"` or `"dt-right"`.
#' @param font_size The type size. A number reads as pixels, and a string is used as a CSS
#'   length, such as `"11px"` or `"0.8em"`. Defaults to [chf_font()], the report's size for
#'   the output being rendered.
#' @param ... Passed to [DT::datatable()], such as `escape = FALSE` to show HTML in cells,
#'   or `colnames`.
#'
#' @return An HTML widget of class `datatables`, which prints in a knit as the table.
#' @seealso [chf_kable()], the table for the paged PDF, and [chf_output()].
#' @export
#'
#' @examples
#' f <- system.file("testdata", "pscis_assessments.csv", package = "chef")
#' crossings <- utils::read.csv(f, check.names = FALSE)[, c(1:4, 10)]
#'
#' # In a report chunk, or at the console, this shows the table.
#' chf_dt(crossings)
#'
#' # One frozen column, 20 rows to a page, and links in a cell shown as links:
#' crossings$map <- "<a href='https://www.openstreetmap.org/'>map</a>"
#' chf_dt(crossings, cols_freeze_left = 1, page_length = 20, escape = FALSE)
chf_dt <- function(dat,
                   cols_freeze_left = 3,
                   page_length = 10,
                   col_align = "dt-center",
                   font_size = chf_font(),
                   ...) {
  size <- chf_css_size(font_size)
  DT::datatable(
    dat,
    ...,
    class = "cell-border stripe",
    filter = "top",
    extensions = c("Buttons", "FixedColumns", "ColReorder"),
    rownames = FALSE,
    options = list(
      scrollX = TRUE,
      columnDefs = list(list(className = col_align, targets = "_all")),
      pageLength = page_length,
      dom = "lrtipB",
      buttons = c("excel", "csv"),
      fixedColumns = list(leftColumns = cols_freeze_left),
      # The labels as strings: c(5, ..., "All") coerces through as.character(), which
      # reads scipen, so a session could label the menu "1e+01".
      lengthMenu = list(c(5, 10, 25, 50, -1), c("5", "10", "25", "50", "All")),
      colReorder = TRUE,
      initComplete = DT::JS(paste0(
        "function(settings, json) { $(this.api().table().container()).css({'font-size': '",
        size, "'}); }"
      ))
    )
  )
}

# `x` as a CSS size: a positive number as pixels, or one string of letters, digits, `.`,
# `%` and `-`, such as "11px" or "0.8em". The size goes inside a quoted JavaScript string,
# so anything that could close the quote is refused.
chf_css_size <- function(x, arg = "font_size") {
  if (is.numeric(x) && length(x) == 1 && is.finite(x) && x > 0) {
    # sprintf(), not format(): format() reads the session's OutDec and digits, so 10.5
    # could come out as "10,5" or "10", which CSS drops or rounds.
    return(paste0(sprintf("%.15g", x), "px"))
  }
  if (is.character(x) && length(x) == 1 && !is.na(x)) {
    x <- trimws(x)
    if (grepl("^[A-Za-z0-9.%-]+$", x)) {
      return(x)
    }
  }
  stop(
    "`", arg, "` must be one positive number, read as pixels, or one CSS length such as ",
    "\"11px\".",
    call. = FALSE
  )
}
