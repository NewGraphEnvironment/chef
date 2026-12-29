#' An interactive table for the web book and Shiny
#'
#' Builds an interactive table with [lt](https://github.com/yihui/lt), the table a report puts
#' in the web book or a Shiny app:
#'
#' * a filter on each column, chosen from its data: a range slider for numbers and dates, a
#'   checklist for text with at most 10 values, and an expression box for other text;
#' * a CSV download of the rows the filters leave;
#' * the first `cols_freeze_left` columns frozen while the rest scroll sideways;
#' * a choice of 5, 10, 25 or 50 rows a page, or all of them (drawn `∞`);
#' * DT's look, as `chf_dt()` had it: bold column labels, a light rule round every cell, every
#'   other row shaded and the row under the pointer highlighted, in shades that follow the page's
#'   colours;
#' * the numbers and column names as the data holds them: lt's `auto_format`, which would
#'   write 197380 as `197 380`, and its `auto_label`, which would show `stream_name` as
#'   `stream name`, are off.
#'
#' It replaces `my_dt_table()` from staticimports, which built the table with DT. The type
#' size comes from [chf_font()], so a report sets it once for `chf_lt()` and [chf_kable()]
#' together.
#'
#' `caption_text` gives the table a caption. In a bookdown knit (the web book or the paged
#' PDF) bookdown numbers it, and a cross-reference to the chunk's label (`tab:` and the
#' label) refers to it, as for [chf_kable()]: the caption is written by [chf_caption()],
#' without its tip, in front of the table. Anywhere else, such as a plain R Markdown page, a
#' Shiny app or the console, the text becomes lt's own title, unnumbered, as bookdown is not
#' there to number it. In a Quarto knit it stops with an error, as [chf_caption()] does. The
#' label is the chunk's, so a chunk draws one captioned table: two in one chunk would both
#' read as the same number.
#'
#' The table is an lt table, so lt's functions can be piped onto it: `lt::lt_html()` to show
#' HTML in a column's cells, `lt::lt_label()` to name columns, `lt::lt_format()` to format
#' numbers. Pass `auto_label = TRUE` to have lt label the columns from their names.
#'
#' In a Shiny app, put [chf_lt_output()] in the UI and return the table from
#' `lt::render_lt(chf_lt(dat))` in the server.
#'
#' Limits:
#'
#' * The table belongs in the web book or a Shiny app. A report gives the paged PDF a
#'   [chf_kable()] table instead, choosing between the two with [chf_output()].
#' * Columns are frozen by chef's script, which a knit and [chf_lt_output()] bring to the
#'   page. Printed at the console, the table opens in the viewer with nothing frozen.
#' * Of the first `cols_freeze_left` columns, only as many as fit in half the table's box are
#'   frozen, so on a narrow screen the rest of the table can still scroll into view.
#' * Frozen columns hold the column-label row and the body. A spanner row added with
#'   `lt::lt_spanner()` is not frozen with them. Rows grouped into a column at the left (a
#'   grouped data frame, or `lt::lt_group()` with short labels) keep that column frozen with
#'   the first `cols_freeze_left` data columns; with two or more such group columns, the group
#'   columns scroll away. A frozen column counts the columns on show, not one hidden through
#'   lt's column menu.
#' * lt writes the stylesheet holding its icons once a document, with the first interactive lt
#'   table. If a table made with `lt::lt_interactive()` prints before the first `chf_lt()` table,
#'   the icons stay broken in a self-contained page.
#' * A frozen cell takes its row's colour, and a row with none takes the colour behind the
#'   table, so what scrolls under it stays hidden. A row colour that is partly transparent lets
#'   it show through, a gradient or image behind the table shows in the rows as one colour, and
#'   a page colour that changes with nothing on the page changing (a media query other than the
#'   colour scheme) is taken up at the next change.
#' * A column's filter box and lt's column menu open in the header and reach below it. While one
#'   is open, chef's script makes the table's box tall enough for it, so what follows the table
#'   moves down until it closes. Without chef's script (printed at the console), a box is cut at
#'   the table's bottom once a filter leaves few rows, and so is the box of a detail table nested
#'   in a row (`lt::lt_interactive(detail = )`).
#' * A column shown as HTML with `lt::lt_html()` is filtered by its cells' source, as lt filters
#'   it: its checklist lists the tags (`<code>a</code>`, not `a`), and a typed condition matches a
#'   word that is only in a tag, such as `href`. With lt 1.0 the downloaded CSV carries the tags
#'   too. A report can give the column's checklist the words its cells show by naming the
#'   choices, as the last example does; that column then has no typed condition, so it suits a
#'   column of few different values.
#' * An argument in `...` that `lt::lt()` does not take stops with an error, since lt would
#'   drop it without a word.
#'
#' @param dat A data frame.
#' @param caption_text The caption, as one string of HTML, or `NULL` for none. In a bookdown
#'   knit it is numbered by the chunk's label, which must then be made of ASCII letters,
#'   digits and `-` (see [chf_caption()]).
#' @param cols_freeze_left How many columns, from the left, stay in place while the rest
#'   scroll sideways. `0` freezes none.
#' @param page_length How many rows a page shows at first. The menu offers it first, then
#'   5, 10, 25, 50 and all.
#' @param col_align How every column is aligned: `"center"`, `"left"` or `"right"`.
#' @param font_size The type size. A number reads as pixels, and a string is used as a CSS
#'   length, such as `"11px"` or `"0.8em"`. Defaults to [chf_font()], the report's size for
#'   the output being rendered.
#' @param ... Passed to [lt::lt()], such as `auto_label = TRUE` or `show_types = TRUE`.
#'
#' @return An lt table (class `chf_lt`, then `lt_tbl`), which prints in a knit as the table.
#' @seealso [chf_lt_output()] for Shiny, [chf_kable()], the table for the paged PDF, and
#'   [chf_output()].
#' @export
#' @importFrom xfun tojson
#'
#' @examples
#' f <- system.file("testdata", "fiss_sample_sites.csv", package = "chef")
#' sites <- utils::read.csv(f, check.names = FALSE)[, c(1:3, 5, 7)]
#'
#' # In a report chunk this is the table; at the console it opens in the viewer.
#' x <- chf_lt(sites)
#'
#' # One frozen column, 25 rows to a page, and links in a cell shown as links:
#' sites$map <- "<a href='https://www.openstreetmap.org/'>map</a>"
#' x <- chf_lt(sites, cols_freeze_left = 1, page_length = 25) |>
#'   lt::lt_html(~ map)
#'
#' # A caption bookdown numbers in a report; at the console it is lt's title.
#' x <- chf_lt(sites, caption_text = "Stream inventory sample sites.")
#'
#' # A column shown as HTML, whose checklist lists the words its cells show: each choice is a
#' # cell's source, named by its words. Piping lt::lt_interactive() again replaces chef's
#' # settings, so they are given again, and "auto" keeps every other column's filter.
#' d <- data.frame(
#'   id = 1:12,
#'   what = rep(c("<code>a</code>", "<a href='https://example.com'>b</a>"), 6)
#' )
#' x <- chf_lt(d) |>
#'   lt::lt_html(~ what) |>
#'   lt::lt_interactive(
#'     search = FALSE,
#'     pager = c(10, 5, 25, 50, Inf),
#'     download = list(formats = "csv"),
#'     filter = list("auto", what = list(
#'       type = "checklist",
#'       box = FALSE,
#'       choices = c(a = "<code>a</code>", b = "<a href='https://example.com'>b</a>")
#'     ))
#'   )
# xfun is imported for its version floor: lt writes the table's spec with xfun::tojson(), which
# follows OutDec before xfun 0.63, so a comma session would write `1,25` into the JSON.
chf_lt <- function(dat,
                   caption_text = NULL,
                   cols_freeze_left = 3,
                   page_length = 10,
                   col_align = "center",
                   font_size = chf_font(),
                   ...) {
  if (!is.data.frame(dat)) {
    stop("`dat` must be a data frame.", call. = FALSE)
  }
  cols_freeze_left <- chf_check_count(cols_freeze_left, "cols_freeze_left", min = 0)
  page_length <- chf_check_count(page_length, "page_length", min = 1)
  if (!(is.character(col_align) && length(col_align) == 1 && !is.na(col_align) &&
          col_align %in% c("center", "left", "right"))) {
    stop('`col_align` must be "center", "left" or "right".', call. = FALSE)
  }
  size <- chf_css_size(font_size)
  # lt::lt() takes `...` and drops a name it does not know without a word, so an argument meant
  # for DT, such as `escape`, would vanish. Only lt()'s own arguments pass.
  dots <- list(...)
  if (length(dots) && (is.null(names(dots)) || any(names(dots) == ""))) {
    stop("Every argument in `...` must be named, as an argument of `lt::lt()`.", call. = FALSE)
  }
  takes <- setdiff(names(formals(utils::getS3method("lt", "default", envir = asNamespace("lt")))),
                   c("data", "..."))
  bad <- setdiff(names(dots), takes)
  if (length(bad)) {
    stop(
      "`lt::lt()` does not take ", paste0("`", bad, "`", collapse = ", "), ". Pass only its ",
      "arguments (", paste0("`", takes, "`", collapse = ", "), ") in `...`, and pipe lt's ",
      "functions onto the table for the rest, such as `lt::lt_html()` for HTML in cells.",
      call. = FALSE
    )
  }
  label <- NULL
  if (!is.null(caption_text)) {
    chf_check_string(caption_text, "caption_text")
    # bookdown is what turns `(#tab:label)` into a number, and it says it is knitting by
    # setting `bookdown.internal.label`. A Quarto knit goes to chf_caption() too, which stops
    # there.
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
  # Built before the table, so a caption Quarto refuses stops before anything else.
  cap <- if (!is.null(label)) chf_caption(caption_text, tip_flag = FALSE, label = label)

  args <- utils::modifyList(list(auto_format = FALSE, auto_label = FALSE), dots)
  x <- do.call(lt::lt, c(list(dat), args))
  x <- lt::lt_align(x, names(dat), col_align)
  # lt starts on the first page size it is given and draws its menu in that order.
  sizes <- c(5, 10, 25, 50)
  # No table-wide search box: chf_dt() had none, and each column has its filter.
  x <- lt::lt_interactive(
    x,
    search = FALSE,
    filter = "auto",
    pager = c(page_length, setdiff(sizes, page_length), Inf),
    download = list(formats = "csv")
  )
  x <- lt::lt_css(x, "td, th" = list(fontSize = size))
  x <- chf_lt_look(x)
  # Every table is chef's script's, frozen columns or none: it measures the colour behind the
  # table, which the header and the rows take.
  x <- chf_lt_freeze(x, cols_freeze_left)
  if (!is.null(caption_text) && is.null(label)) {
    # As HTML, as the numbered caption reads it: lt writes a value given as I() unescaped.
    x <- lt::lt_header(x, title = I(caption_text))
  }
  attr(x, "chf_caption") <- cap
  class(x) <- c("chf_lt", class(x))
  x
}

#' @exportS3Method knitr::knit_print
knit_print.chf_lt <- function(x, ...) {
  cap <- attr(x, "chf_caption")
  attr(x, "chf_caption") <- NULL
  out <- NextMethod()
  # Into `out`, which keeps its class and `knit_meta`.
  out[] <- chf_lt_icons(out)
  meta <- attr(out, "knit_meta")
  if (!is.null(cap)) {
    # bookdown numbers a caption only on a line of HTML that starts `<caption`, which lt's own
    # caption, built in the browser, never is: the caption goes in front, on lines of its own,
    # kept from pandoc as a chf_caption() chunk's is, so its text is not read as Markdown.
    out <- structure(paste0(htmltools::htmlPreserve(as.character(cap)), "\n\n", out),
                     class = class(out))
  }
  # On the output, not through knit_meta_add(), so knitr files the dependency under this chunk
  # and a cached chunk keeps it.
  if (!is.null(unclass(x)$wrap[["data-chf-freeze"]])) {
    meta <- c(meta, list(chf_lt_dependency()))
  }
  attr(out, "knit_meta") <- meta
  out
}

# lt writes its icons into its stylesheet as unencoded SVG, `url("data:image/svg+xml,<svg ...")`.
# pandoc's self-contained step reads those tags as HTML and rewrites their quotes, so the URL stops
# parsing and the icon is lost: a grey square for a button, nothing in a search box (#111). In each
# such URL of the string `x` that holds a raw `<`, percent-encode what pandoc or the URL would
# misread. A URL with no raw `<` is already encoded, and is left alone. This can go once lt ships
# encoded icons.
chf_lt_icons <- function(x) {
  # The pattern is unrolled: as `(?:[^"\\]|\\.)*` it overflows ICU's stack on a long URL.
  urls <- stringi::stri_extract_all_regex(
    x, "url\\(\"data:image/svg\\+xml,[^\"\\\\]*(?:\\\\.[^\"\\\\]*)*\"\\)", omit_no_match = TRUE
  )[[1]]
  urls <- urls[grepl("<", urls, fixed = TRUE)]
  # stringi stops on a replacement with nothing to replace.
  if (!length(urls)) {
    return(x)
  }
  # `%` first, so the ones written next are not encoded again. One before two hex digits is an
  # escape the author wrote, such as `%23` for a colour, and stays.
  new <- stringi::stri_replace_all_regex(urls, "%(?![0-9A-Fa-f]{2})", "%25")
  # The quotes, `\"` inside the CSS string, as `%22`, which reads back as the SVG lt wrote.
  new <- stringi::stri_replace_all_fixed(
    new, c("\\\"", "<", ">", "#"), c("%22", "%3C", "%3E", "%23"), vectorize_all = FALSE
  )
  stringi::stri_replace_all_fixed(x, urls, new, vectorize_all = FALSE)
}

# Freeze the first `k` columns. The wrapper is marked for chef's script, which decides in the
# browser what depends on the page as drawn: which cells are column j in each row (lt's rowspan
# groups, footer rows and wide cells make a cell count wrong), where each column starts, and the
# colour behind the table. It marks those cells `chf-frz` with `data-chf-col="j"` (a single group
# column `chf-frz-g`), sets `--chf-left-j` and `--chf-bg` on the wrapper, and then adds
# `chf-frozen`. These rules take effect only under that class: they travel with the table to any
# page, and a page without the script freezes nothing. They go through lt_css(), which scopes
# them to this table (`&` is its wrapper, lt's @scope root) and which lt::render_lt() carries to
# Shiny. `!important`, because lt's stylesheet sets `position: relative` on a header cell with a
# resize handle. The colours behind a frozen cell are not here: inside lt's `@scope` every rule
# carries the scope's specificity and wins by proximity, over a page's stripes and a cell's colour
# by class, so they are in chef's stylesheet (`inst/chf_lt/chf_lt.css`), with no specificity,
# which comes with the script.
chf_lt_freeze <- function(x, k) {
  x <- lt::lt_wrap(x, `data-chf-freeze` = k)
  x <- lt::lt_css(x, "&.chf-frozen .chf-frz, &.chf-frozen .chf-frz-g" = list(
    position = "sticky !important", zIndex = 1
  ))
  x <- lt::lt_css(x, "&.chf-frozen .chf-frz-g" = list(left = 0))
  for (j in seq_len(k)) {
    x <- do.call(lt::lt_css, c(list(x), stats::setNames(
      list(list(left = sprintf("var(--chf-left-%d, 0px)", j))),
      sprintf('&.chf-frozen .chf-frz[data-chf-col="%d"]', j)
    )))
  }
  # The frozen header cells above the other header cells and the body scrolling under them.
  lt::lt_css(x, "&.chf-frozen thead .chf-frz, &.chf-frozen thead .chf-frz-g" = list(zIndex = 3))
}

# DT's look, as chf_dt() gave it (DT's `cell-border stripe`): bold column labels and a light
# rule round every body cell, here; every other row shaded and the row under the pointer
# highlighted, in chef's stylesheet (`inst/chf_lt/chf_lt.css`), with no specificity, so a colour
# the page gives its rows wins over them, as over chef's other row colours. The rules wait for
# `chf-frozen`, which chef's script adds once it has measured the colour behind the table: without
# it (Shiny on lt_output() alone, the console viewer) the table keeps lt's own plain look. `tr td`
# rather than `td`: inside lt's `@scope` the border must outrank lt's own
# `.lt-table tbody :not(:last-child) :is(td, th)` border. Through lt_css(), so they reach Shiny as
# the table's own rules.
chf_lt_look <- function(x) {
  line <- "1px solid color-mix(in srgb, currentColor 18%, transparent)"
  x <- lt::lt_css(x, "thead tr:last-child th" = list(fontWeight = "bold"))
  x <- lt::lt_css(x, "&.chf-frozen tbody tr td" = list(borderRight = line, borderBottom = line))
  lt::lt_css(x, "&.chf-frozen tbody tr td:first-child" = list(borderLeft = line))
}

# chef's script and stylesheet for frozen columns, from a directory holding only them: Shiny
# serves a dependency's whole `src`.
chf_lt_dependency <- function() {
  htmltools::htmlDependency(
    "chf_lt", as.character(utils::packageVersion("chef")),
    src = system.file("chf_lt", package = "chef", mustWork = TRUE),
    script = "chf_lt.js", stylesheet = "chf_lt.css"
  )
}

# `x` as one whole number of at least `min`.
chf_check_count <- function(x, arg, min) {
  if (!(is.numeric(x) && length(x) == 1 && is.finite(x) && x == round(x) && x >= min)) {
    stop("`", arg, "` must be one whole number of ", min, " or more.", call. = FALSE)
  }
  as.integer(x)
}

# `x` as a CSS size: a positive number as pixels, or one string of letters, digits, `.`,
# `%` and `-`, such as "11px" or "0.8em". The size goes inside a CSS rule, so anything that
# could end the declaration is refused.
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
