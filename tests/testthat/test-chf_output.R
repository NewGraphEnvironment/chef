# chf_output() reads the output from knitr's pandoc arguments, which is how pagedown passes
# its filters, not a documented API. The render tests below are the guard on each pagedown
# release: they knit a one-chapter book through bookdown::render_book, as the reports do.

# Render a one-chapter book with `fmt` and return what chf_output() said inside the knit.
render_chf_output <- function(fmt) {
  d <- withr::local_tempdir("chef-output-")
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "", "# One", "",
    "```{r, echo = FALSE, results = 'asis'}",
    "cat('CHEF_OUTPUT', chef::chf_output(), '\\n')",
    "```"
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  out <- withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = fmt, quiet = TRUE, envir = new.env(),
    output_dir = "_out"
  ))
  seen <- grep("CHEF_OUTPUT", gsub("<[^>]+>", "", readLines(out)), value = TRUE)
  sub(".*CHEF_OUTPUT\\s+(\\S+).*", "\\1", seen)
}

# Set knitr's pandoc arguments for the calling test and restore them after it.
local_pandoc_args <- function(args, env = parent.frame()) {
  old <- knitr::opts_knit$get("rmarkdown.pandoc.args")
  knitr::opts_knit$set(rmarkdown.pandoc.args = args)
  withr::defer(knitr::opts_knit$set(rmarkdown.pandoc.args = old), envir = env)
}

skip_without_render <- function() {
  skip_if_not_installed("bookdown")
  skip_if_not_installed("pagedown")
  skip_if_not_installed("rmarkdown")
  skip_if_not_installed("withr")
  skip_if_not(rmarkdown::pandoc_available(), "pandoc is not available")
}

test_that("a book knit with pagedown::html_paged reads paged", {
  skip_without_render()
  expect_identical(render_chf_output("pagedown::html_paged"), "paged")
})

test_that("a book knit with bookdown::gitbook reads web", {
  skip_without_render()
  expect_identical(render_chf_output("bookdown::gitbook"), "web")
})

test_that("a paged render leaves nothing behind for the calling session", {
  skip_without_render()
  render_chf_output("pagedown::html_paged")
  expect_identical(chf_output(), "web")
})

test_that("outside a knit the answer is web", {
  expect_identical(chf_output(), "web")
})

test_that("pagedown's own Lua filter reads paged without a render", {
  skip_if_not_installed("pagedown")
  skip_if_not_installed("withr")
  lua <- system.file("resources", "lua", "loft.lua", package = "pagedown")
  skip_if_not(nzchar(lua), "pagedown ships no loft.lua")
  local_pandoc_args(c("--lua-filter", lua))
  expect_identical(chf_output(), "paged")
})

test_that("a path that only names pagedown is not paged", {
  skip_if_not_installed("withr")
  local_pandoc_args(c("--lua-filter", "/home/someone/pagedown-report/filters/loft.lua"))
  expect_identical(chf_output(), "web")
})

test_that("a running Shiny app reads shiny", {
  skip_if_not_installed("shiny")
  local_mocked_bindings(isRunning = function() TRUE, .package = "shiny")
  expect_identical(chf_output(), "shiny")
})

test_that("paged is checked before shiny", {
  skip_if_not_installed("pagedown")
  skip_if_not_installed("shiny")
  skip_if_not_installed("withr")
  lua <- system.file("resources", "lua", "loft.lua", package = "pagedown")
  skip_if_not(nzchar(lua), "pagedown ships no loft.lua")
  local_pandoc_args(c("--lua-filter", lua))
  local_mocked_bindings(isRunning = function() TRUE, .package = "shiny")
  expect_identical(chf_output(), "paged")
})
