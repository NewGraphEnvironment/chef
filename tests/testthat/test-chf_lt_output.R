test_that("the Shiny output is lt's, with chef's script for frozen columns", {
  skip_if_not_installed("shiny")
  ui <- chf_lt_output("crossings")
  html <- htmltools::renderTags(ui)
  # lt's output element, where its Shiny binding draws the table.
  expect_match(html$html, '<div id="crossings" class="lt-output"></div>', fixed = TRUE)
  deps <- htmltools::resolveDependencies(htmltools::findDependencies(ui))
  names <- vapply(deps, `[[`, "", "name")
  expect_true("chf_lt" %in% names)
  expect_true(any(startsWith(names, "lt")))
  chef <- deps[[match("chf_lt", names)]]
  expect_identical(chef$script, "chf_lt.js")
  # Shiny serves a dependency's whole directory, so it holds only the script.
  expect_identical(list.files(chef$src$file), "chf_lt.js")
})
