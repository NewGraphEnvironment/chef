# chf_font() reads the report's type size for the output being rendered, in place of a
# global `font_set`.

test_that("paged output reads chef.font_paged", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "paged")
  withr::local_options(chef.font_paged = 7, chef.font_web = 13)
  expect_identical(chf_font(), 7)
})

test_that("the web book reads chef.font_web", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "web")
  withr::local_options(chef.font_paged = 7, chef.font_web = 13)
  expect_identical(chf_font(), 13)
})

test_that("a Shiny app reads the web size", {
  skip_if_not_installed("withr")
  local_mocked_bindings(chf_output = function() "shiny")
  withr::local_options(chef.font_paged = 7, chef.font_web = 13)
  expect_identical(chf_font(), 13)
})

test_that("unset options fall back to the reports' sizes, 9 paged and 11 web", {
  skip_if_not_installed("withr")
  withr::local_options(chef.font_paged = NULL, chef.font_web = NULL)
  local_mocked_bindings(chf_output = function() "paged")
  expect_identical(chf_font(), 9)
  local_mocked_bindings(chf_output = function() "web")
  expect_identical(chf_font(), 11)
})
