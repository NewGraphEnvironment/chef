#' Which output the knit is rendering
#'
#' Reads from the knit itself whether a chunk is rendering the paged PDF, the web book or a
#' Shiny app, so a report needs no switch of its own (such as a `gitbook_on` value rewritten
#' before each build).
#'
#' The paged PDF and the web book both report `"html"` to [knitr::pandoc_to()]. pagedown
#' (0.21 and later) tells them apart: `pagedown::html_paged()` and every other paged.js
#' format set the knit option `is.paged.js`, and pagedown's NEWS names
#' `isTRUE(knitr::opts_knit$get("is.paged.js"))` as the way to detect it. The package's
#' tests render a book both ways through `bookdown::render_book()` to check it against each
#' pagedown release.
#'
#' An older pagedown sets no such option, so a paged render would read as the web book and
#' the PDF would quietly take the web book's chunks. During a knit with a pagedown older
#' than 0.21 loaded, `chf_output()` stops with an error asking for a newer pagedown instead.
#'
#' Call it from a chunk. Outside a knit it cannot see the output and reads `"web"`; that
#' includes a bookdown `before_chapter_script` or `after_chapter_script` under
#' `new_session: yes`, which runs before the chapter is knit.
#'
#' @return `"paged"` when the knit is a pagedown paged.js format, `"shiny"` when a Shiny
#'   app is running, and `"web"` otherwise, including outside any knit.
#' @export
#'
#' @examples
#' # At the console, outside any knit:
#' chf_output()
#'
#' # In a report, a chunk that belongs only in the paged PDF:
#' #   ```{r, eval = chef::chf_output() == "paged"}
#' # and one that belongs everywhere else:
#' #   ```{r, eval = chef::chf_output() != "paged"}
chf_output <- function() {
  if (isTRUE(knitr::opts_knit$get("is.paged.js"))) {
    return("paged")
  }
  old <- chf_pagedown_version()
  if (isTRUE(getOption("knitr.in.progress")) && !is.null(old) &&
        package_version(old) < "0.21") {
    stop(
      "chf_output() needs pagedown 0.21 or later to tell the paged PDF from the web ",
      "book, and pagedown ", old, " is loaded. Update pagedown.",
      call. = FALSE
    )
  }
  # A Shiny app cannot be running unless shiny is loaded, and asking this way keeps a knit
  # from loading shiny and its imports.
  if (isNamespaceLoaded("shiny") && shiny::isRunning()) {
    return("shiny")
  }
  "web"
}

# The version of the `pkg` namespace loaded in this session, or NULL when none is.
chf_pagedown_version <- function(pkg = "pagedown") {
  if (!isNamespaceLoaded(pkg)) {
    return(NULL)
  }
  getNamespaceVersion(pkg)[[1]]
}
