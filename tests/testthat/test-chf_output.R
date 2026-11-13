# chf_output() reads pagedown's `is.paged.js` knit option (pagedown 0.21 and later). The
# render tests below are the guard on each pagedown release: they knit a one-chapter book
# through bookdown::render_book, as the reports do.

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

# Set pagedown's knit option for the calling test and restore it after it.
local_paged_js <- function(value, env = parent.frame()) {
  old <- knitr::opts_knit$get("is.paged.js")
  knitr::opts_knit$set(is.paged.js = value)
  withr::defer(knitr::opts_knit$set(is.paged.js = old), envir = env)
}

skip_without_render <- function() {
  skip_on_cran()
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

test_that("pagedown's is.paged.js option reads paged", {
  skip_if_not_installed("withr")
  local_paged_js(TRUE)
  expect_identical(chf_output(), "paged")
})

test_that("is.paged.js set to anything but TRUE is not paged", {
  skip_if_not_installed("withr")
  local_paged_js(FALSE)
  expect_identical(chf_output(), "web")
})

test_that("a running Shiny app reads shiny", {
  skip_if_not_installed("shiny")
  local_mocked_bindings(isRunning = function() TRUE, .package = "shiny")
  expect_identical(chf_output(), "shiny")
})

test_that("paged is checked before shiny", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("withr")
  local_paged_js(TRUE)
  local_mocked_bindings(isRunning = function() TRUE, .package = "shiny")
  expect_identical(chf_output(), "paged")
})

test_that("a knit with a pagedown older than 0.21 loaded stops", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_pagedown_version = function() "0.20")
  withr::local_options(knitr.in.progress = TRUE)
  expect_error(chf_output(), "pagedown 0.21 or later")
})

test_that("an old pagedown outside a knit still reads web", {
  local_mocked_bindings(chf_pagedown_version = function() "0.20")
  expect_identical(chf_output(), "web")
})

test_that("a current pagedown loaded in a web knit reads web", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_pagedown_version = function() "0.21")
  withr::local_options(knitr.in.progress = TRUE)
  expect_identical(chf_output(), "web")
})

test_that("a real knit with a pagedown older than 0.21 loaded stops", {
  skip_without_render()
  local_mocked_bindings(chf_pagedown_version = function() "0.20")
  expect_error(render_chf_output("bookdown::gitbook"), "pagedown 0.21 or later")
})

test_that("a web knit with no pagedown loaded reads web", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_pagedown_version = function() NULL)
  withr::local_options(knitr.in.progress = TRUE)
  expect_identical(chf_output(), "web")
})

test_that("the version reader reads a loaded namespace and NULL for one that is not", {
  expect_identical(chf_pagedown_version("knitr"), getNamespaceVersion("knitr")[[1]])
  expect_null(chf_pagedown_version("chef.no.such.package"))
})
