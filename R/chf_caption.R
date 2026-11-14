#' The numbered caption for an interactive table in the web book
#'
#' Writes the caption bookdown numbers for a table it cannot caption itself, such as a
#' [chf_dt()] widget, which keeps its own caption where bookdown does not look. It replaces
#' `my_tab_caption()` from staticimports and takes its arguments, with the label added.
#'
#' The caption is a one-cell HTML table whose caption starts with `(#tab:` and the label.
#' bookdown turns that into "Table N:" and points every `\@ref(tab:label)` at it. The
#' caption prints as HTML in a knit, so its chunk needs no `results = "asis"`.
#'
#' The label defaults to the current chunk's. Give `label` to name another chunk, such as
#' the one that draws the table, so a cross-reference reads `\@ref(tab:` and that chunk's
#' label. To keep the caption in the same chunk as the table, pass `caption_text` to
#' [chf_dt()] instead, which calls `chf_caption()` itself.
#'
#' `caption_text` and `tip_text` are read as HTML, as in `my_tab_caption()`, so `<i>` sets
#' italics and a literal `<` or `&` is written `&lt;` or `&amp;`.
#'
#' Limits:
#'
#' * bookdown reads a label made of letters, digits, `-` and `/` only. With any other
#'   character, such as `_` or `.`, neither the caption nor its cross-references would be
#'   numbered, and nothing would say so, so `chf_caption()` stops with an error instead.
#' * Quarto does not read `(#tab:)`. In a Quarto document `chf_caption()` stops with an
#'   error; there the chunk numbers its table itself with `#| label: tbl-` and a name, and
#'   `#| tbl-cap:`.
#' * The caption is for the web book. The paged PDF and a Shiny app show its label as text.
#'
#' @param caption_text The caption, as one string of HTML.
#' @param tip_flag `TRUE` to add `tip_text` after the caption.
#' @param tip_text A note added after the caption, as one string of HTML. The default tells
#'   the reader how to see every column of a wide interactive table.
#' @param label The label bookdown numbers the caption by, without `tab:`. Defaults to the
#'   current chunk's label.
#'
#' @return An HTML tag (class `shiny.tag`), which prints in a knit as the caption.
#' @seealso [chf_dt()], which takes `caption_text` and writes this caption itself.
#' @export
#'
#' @examples
#' # In a report chunk the label comes from the chunk; at the console it is given.
#' chf_caption("Stream crossings assessed in 2019.", label = "crossings")
#'
#' # A caption for the table drawn in the chunk labelled "crossings", with no tip:
#' #   ```{r crossings-cap}
#' #   chef::chf_caption("Stream crossings assessed in 2019.", tip_flag = FALSE,
#' #                     label = "crossings")
#' #   ```
chf_caption <- function(caption_text,
                        tip_flag = TRUE,
                        tip_text = " <b>NOTE: To view all columns in the table - please click on one of the sort arrows within column headers before scrolling to the right.</b>",
                        label = knitr::opts_current$get("label")) {
  if (!is.null(knitr::opts_knit$get("quarto.version"))) {
    stop(
      "chf_caption() writes a bookdown caption, which Quarto does not number. In Quarto, ",
      "number the table in its chunk with `#| label: tbl-<name>` and `#| tbl-cap: \"...\"`.",
      call. = FALSE
    )
  }
  chf_check_string(caption_text, "caption_text")
  if (!(is.logical(tip_flag) && length(tip_flag) == 1 && !is.na(tip_flag))) {
    stop("`tip_flag` must be TRUE or FALSE.", call. = FALSE)
  }
  if (tip_flag) {
    chf_check_string(tip_text, "tip_text")
  }
  if (is.null(label)) {
    stop(
      "No `label`: outside a knit there is no chunk label to read, so give one, such as ",
      "`label = \"crossings\"`.",
      call. = FALSE
    )
  }
  if (!(is.character(label) && length(label) == 1 && !is.na(label) &&
          grepl("^[-/[:alnum:]]+$", label))) {
    stop(
      "`label` must be one string of letters, digits, `-` and `/`, the characters bookdown ",
      "reads in a label; with any other it numbers neither the caption nor its ",
      "cross-references.",
      call. = FALSE
    )
  }
  htmltools::tags$table(htmltools::tags$caption(htmltools::HTML(paste0(
    "(#tab:", label, ")", caption_text, if (tip_flag) tip_text
  ))))
}

# Stop unless `x` is one string that is not NA.
chf_check_string <- function(x, arg) {
  if (!(is.character(x) && length(x) == 1 && !is.na(x))) {
    stop("`", arg, "` must be one string.", call. = FALSE)
  }
}
