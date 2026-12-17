#' The numbered caption for an interactive table in the web book
#'
#' Writes the caption bookdown numbers for a table it cannot caption itself, such as a
#' [chf_lt()] table, which lt draws in the browser, where bookdown does not look. It replaces
#' `my_tab_caption()` from staticimports and takes its arguments, with the label added.
#'
#' The caption is a one-cell HTML table whose caption starts with `(#tab:` and the label.
#' bookdown turns that into "Table N:" and points every `\@ref(tab:label)` at it. The
#' caption prints as HTML in a knit, so its chunk needs no `results = "asis"`. The table takes
#' the full width of the page's text, so the caption reads as a line of text on any page, one
#' that gives tables no width of their own included.
#'
#' The label defaults to the current chunk's. Give `label` to name another chunk, such as
#' the one that draws the table, so a cross-reference reads `\@ref(tab:` and that chunk's
#' label. To keep the caption in the same chunk as the table, pass `caption_text` to
#' [chf_lt()] instead, which in a bookdown knit calls `chf_caption()` itself.
#'
#' `caption_text` and `tip_text` are read as HTML, as in `my_tab_caption()`, so `<i>` sets
#' italics and a literal `<` or `&` is written `&lt;` or `&amp;`.
#'
#' Limits:
#'
#' * The label must be made of ASCII letters, digits and `-`. bookdown numbers nothing
#'   whose label holds `_` or `.`, and resolves no cross-reference to one holding `/` or a
#'   non-ASCII letter, and says nothing either way, so `chf_caption()` stops with an error
#'   instead.
#' * Quarto does not read `(#tab:)`. In a Quarto document `chf_caption()` stops with an
#'   error; there the chunk numbers its table itself with `#| label: tbl-` and a name, and
#'   `#| tbl-cap:`.
#' * Each label is one table. Two captions with the same label both read as the same number.
#' * Only bookdown numbers the caption. In a plain R Markdown page or a Shiny app the label
#'   prints as text, and in the paged PDF it would caption no table, so it belongs in the web
#'   book: gate its chunk with `eval = chef::chf_output() != "paged"`.
#'
#' @param caption_text The caption, as one string of HTML.
#' @param tip_flag `TRUE` to add `tip_text` after the caption. `FALSE`, the default, writes the
#'   caption alone, and `tip_text` is not read.
#' @param tip_text A note added after the caption when `tip_flag` is `TRUE`, as one string of
#'   HTML. It follows the caption with nothing between, so start it with a space. chef supplies
#'   no note: with `tip_flag = TRUE` and no `tip_text`, `chf_caption()` stops with an error.
#' @param label The label bookdown numbers the caption by, without `tab:`, made of ASCII
#'   letters, digits and `-`. Defaults to the current chunk's label.
#'
#' @return An HTML tag (class `shiny.tag`), which prints in a knit as the caption.
#' @seealso [chf_lt()], which takes `caption_text` and writes this caption itself.
#' @export
#'
#' @examples
#' # In a report chunk the label comes from the chunk; at the console it is given.
#' chf_caption("Stream crossings assessed in 2019.", label = "crossings")
#'
#' # A caption for the table drawn in the chunk labelled "crossings", with a note:
#' #   ```{r crossings-cap}
#' #   chef::chf_caption("Stream crossings assessed in 2019.", tip_flag = TRUE,
#' #                     tip_text = " Culverts only.", label = "crossings")
#' #   ```
chf_caption <- function(caption_text,
                        tip_flag = FALSE,
                        tip_text = NULL,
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
    if (is.null(tip_text)) {
      stop("`tip_flag = TRUE` adds `tip_text`, and chef supplies none: pass the note as `tip_text`.",
           call. = FALSE)
    }
    chf_check_string(tip_text, "tip_text")
  }
  if (is.null(label)) {
    stop(
      "No `label`: outside a knit there is no chunk label to read, so give one, such as ",
      "`label = \"crossings\"`.",
      call. = FALSE
    )
  }
  if (!chf_label_ok(label)) {
    stop(
      "`label` must be one string of ASCII letters, digits and `-`. With any other ",
      "character bookdown numbers neither the caption nor its cross-references, and ",
      "says nothing.",
      call. = FALSE
    )
  }
  # A table with no rows is as wide as its widest word, and its caption is laid out at that width,
  # so where a page gives tables no width the caption broke after every word (#62). Inline, since
  # chef's stylesheet joins only a knit that calls chf_kable().
  htmltools::tags$table(style = "width: 100%;", htmltools::tags$caption(htmltools::HTML(paste0(
    "(#tab:", label, ")", caption_text, if (tip_flag) tip_text
  ))))
}

# Whether `label` is one string bookdown both numbers a caption by and resolves a reference
# to. Explicit ASCII ranges: bookdown numbers by `[-/[:alnum:]]` but resolves by
# `[-:[:alnum:]]`, and `[:alnum:]` follows the locale, so only what both read in every locale
# passes.
chf_label_ok <- function(label) {
  is.character(label) && length(label) == 1 && !is.na(label) && grepl("^[A-Za-z0-9-]+$", label)
}

# Stop unless `x` is one string that is not NA.
chf_check_string <- function(x, arg) {
  if (!(is.character(x) && length(x) == 1 && !is.na(x))) {
    stop("`", arg, "` must be one string.", call. = FALSE)
  }
}
