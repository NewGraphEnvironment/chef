#' An interactive table for the web book and Shiny
#'
#' Builds an interactive table with DT, the table a report puts in the web book or a Shiny
#' app. It replaces `my_dt_table()` from staticimports and takes its arguments, by name and
#' in order, so an existing call works unchanged. The one exception is `style_input`, which
#' `my_dt_table()` never read. It adds `caption_text`, after `...`, so it must be named. The table it builds is `my_dt_table()`'s:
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
#' `caption_text` gives the table a caption. In a bookdown knit (the web book or the paged
#' PDF) bookdown numbers it, and a cross-reference to the chunk's label (`tab:` and the
#' label) refers to it, as for [chf_kable()]: the caption is written by [chf_caption()],
#' without its tip, in front of the widget. Anywhere else, such as a plain R Markdown page, a
#' Shiny app or the console, the text becomes DT's own caption, unnumbered, as bookdown is
#' not there to number it, and placed above the table, as on a Bootstrap 5 page it would
#' otherwise print under the rows. In a Quarto knit it stops with an error, as [chf_caption()] does.
#' The label is the chunk's, so a chunk draws one captioned table: two in one chunk would both
#' read as the same number. For the tip, write the caption with [chf_caption()] in a chunk of
#' its own. A caption given
#' as `caption` in `...` is DT's own and is not numbered by bookdown, so `caption` and
#' `caption_text` together stop with an error.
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
#' @param caption_text The caption, as one string of HTML, or `NULL` for none. In a bookdown
#'   knit it is numbered by the chunk's label, which must then be made of ASCII letters,
#'   digits and `-` (see [chf_caption()]).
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
#'
#' # A caption bookdown numbers in a report; at the console it is DT's own caption.
#' chf_dt(crossings, caption_text = "Stream crossings assessed in 2019.")
chf_dt <- function(dat,
                   cols_freeze_left = 3,
                   page_length = 10,
                   col_align = "dt-center",
                   font_size = chf_font(),
                   ...,
                   # After `...`, so it matches only by its full name: before it, R would
                   # partially match `caption =`, DT's own caption, to it.
                   caption_text = NULL) {
  size <- chf_css_size(font_size)
  label <- NULL
  if (!is.null(caption_text)) {
    chf_check_string(caption_text, "caption_text")
    if ("caption" %in% names(list(...))) {
      stop(
        "Give the caption as `caption_text`, which bookdown numbers, or as `caption` in ",
        "`...`, DT's own, not both.",
        call. = FALSE
      )
    }
    # bookdown is what turns `(#tab:label)` into a number, and it says it is knitting by
    # setting `bookdown.internal.label`, the option knitr reads before writing a kable's
    # label. A Quarto knit goes to chf_caption() too, which stops there.
    if (isTRUE(getOption("knitr.in.progress")) &&
          (isTRUE(knitr::opts_knit$get("bookdown.internal.label")) ||
             !is.null(knitr::opts_knit$get("quarto.version")))) {
      label <- knitr::opts_current$get("label")
      if (is.null(knitr::opts_knit$get("quarto.version")) && !chf_label_ok(label)) {
        stop(
          "The chunk label \"", label, "\" must be made of ASCII letters, digits and `-` ",
          "for bookdown to number `caption_text` by it and resolve references to it. ",
          "Rename the chunk.",
          call. = FALSE
        )
      }
    }
  }
  dt <- function(...) {
    opts <- list(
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
    # DT 0.34.0 writes each filter slider's bounds into the HTML with as.character(), which
    # reads OutDec, so a comma session writes "1,25", the browser reads it as NaN, and
    # noUiSlider throws: no column gets its slider. OutDec is "." only while DT builds the
    # widget, until DT writes the bounds itself (reported as rstudio/DT#1184). scipen is
    # left alone, because the browser reads e-notation. The data and every argument are
    # evaluated first, in the caller's settings, so only what DT formats is written with a
    # point: the bounds, and a number in `colnames`, `caption` or a `container` given in
    # `...`. The cells are written at print time, outside.
    force(dat)
    list(...)
    old <- options(OutDec = ".")
    on.exit(options(old))
    DT::datatable(
      dat,
      ...,
      class = "cell-border stripe",
      filter = "top",
      extensions = c("Buttons", "FixedColumns", "ColReorder"),
      rownames = FALSE,
      options = opts
    )
  }
  if (is.null(caption_text)) {
    return(dt(...))
  }
  if (is.null(label)) {
    # As HTML, as the numbered caption reads it: a plain string would be escaped by DT. Above the
    # table, where chef's other captions print: Bootstrap 5 puts a caption under the rows (#60).
    return(dt(..., caption = htmltools::tags$caption(style = "caption-side: top;",
                                                     htmltools::HTML(caption_text))))
  }
  # bookdown numbers a caption only on a line of HTML that starts `<caption`, which DT's own
  # caption, kept in the widget's JSON, never is. prependContent() writes it as HTML in front
  # of the widget (and is dropped, with a warning, by a Shiny render, which has no label).
  htmlwidgets::prependContent(dt(...), chf_caption(caption_text, tip_flag = FALSE, label = label))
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
