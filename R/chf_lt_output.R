#' The place a Shiny app shows a chf_lt() table
#'
#' The UI half of a [chf_lt()] table in a Shiny app: [lt::lt_output()], with chef's script for
#' frozen columns. Return the table from `lt::render_lt(chef::chf_lt(dat))` in the server.
#'
#' lt's own `lt_output()` shows the table too, with its filters, pages and download, but with
#' nothing frozen: `lt::render_lt()` carries a table's style rules to the page, not chef's
#' script, so the script has to come with the output.
#'
#' @param output_id The output's id, the name the server assigns to in `output`.
#' @param ... Passed to [lt::lt_output()].
#'
#' @return A tag list (class `shiny.tag.list`), for a Shiny UI.
#' @seealso [chf_lt()].
#' @export
#'
#' @examples
#' f <- system.file("testdata", "pscis_assessments.csv", package = "chef")
#' crossings <- utils::read.csv(f, check.names = FALSE)[, c(1:4, 10)]
#'
#' if (requireNamespace("shiny", quietly = TRUE)) {
#'   ui <- chf_lt_output("crossings")
#' }
#'
#' if (interactive() && requireNamespace("shiny", quietly = TRUE)) {
#'   server <- function(input, output) {
#'     output$crossings <- lt::render_lt(chf_lt(crossings))
#'   }
#'   shiny::shinyApp(shiny::fluidPage(ui), server)
#' }
chf_lt_output <- function(output_id, ...) {
  if (!requireNamespace("shiny", quietly = TRUE)) {
    stop("chf_lt_output() is for a Shiny app, and needs shiny installed.", call. = FALSE)
  }
  htmltools::tagList(chf_lt_dependency(), lt::lt_output(output_id, ...))
}
