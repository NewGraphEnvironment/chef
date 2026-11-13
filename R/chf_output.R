#' Which output the knit is rendering
#'
#' Reads from the knit itself whether a chunk is rendering the paged PDF, the web book or a
#' Shiny app, so a report needs no switch of its own (such as a `gitbook_on` value rewritten
#' before each build).
#'
#' The paged PDF and the web book both report `"html"` to [knitr::pandoc_to()], so the two
#' are told apart by the pandoc arguments knitr holds during the knit: `pagedown::html_paged()`
#' and every pagedown format built on it add Lua filters from pagedown's own installed
#' `resources/lua` directory, and `bookdown::gitbook()` adds none. This follows how pagedown
#' passes its filters rather than a documented interface, and the package's tests render a
#' book both ways to check it against each pagedown release.
#'
#' @return `"paged"` when pagedown's filters are in knitr's pandoc arguments, `"shiny"` when
#'   a Shiny app is running, and `"web"` otherwise, including outside any knit.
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
  if (chf_output_paged()) {
    return("paged")
  }
  if (requireNamespace("shiny", quietly = TRUE) && shiny::isRunning()) {
    return("shiny")
  }
  "web"
}

# TRUE when an argument in knitr's pandoc arguments is a file in pagedown's Lua directory.
chf_output_paged <- function() {
  args <- knitr::opts_knit$get("rmarkdown.pandoc.args")
  if (length(args) == 0) {
    return(FALSE)
  }
  lua <- system.file("resources", "lua", package = "pagedown")
  if (!nzchar(lua)) {
    return(FALSE)
  }
  any(startsWith(as.character(args), paste0(lua, "/")), na.rm = TRUE)
}
