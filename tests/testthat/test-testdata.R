# The example table the examples, README and Get started article read (#88).

read_fiss_raw <- function() {
  f <- system.file("testdata", "fiss_sample_sites.csv", package = "chef", mustWork = TRUE)
  utils::read.csv(f, na.strings = "", check.names = FALSE, encoding = "UTF-8")
}

test_that("the example table is 120 sample sites, 11 columns, three long comments", {
  tab <- read_fiss_raw()
  expect_identical(names(tab), c(
    "STREAM_SAMPLE_SITE_ID", "GAZETTED_NAME", "SURVEY_DATE", "SURVEYED_LENGTH", "CHANNEL_WIDTH",
    "WETTED_WIDTH", "GRADIENT", "POOL_DEPTH", "DOMINANT_BED_MATERIAL", "CHANNEL_PATTERN",
    "SITE_COMMENTS"
  ))
  expect_identical(nrow(tab), 120L)
  expect_false(anyDuplicated(tab$STREAM_SAMPLE_SITE_ID) > 0)
  expect_false(anyNA(tab))
  expect_identical(sum(nchar(tab$SITE_COMMENTS) >= 600), 3L)
})

test_that("the example table fits the paged text block up to 11 px, as chf_font() says", {
  tab <- read_fiss_raw()
  names(tab) <- gsub("_", " ", tolower(names(tab)))
  # The header with its widest row, which chf_kable() warns on: paged.js lays a table out a page
  # at a time.
  width <- function(font) chf_kable_width(knitr::kable(tab, format = "html"), font)[["page"]]
  expect_lt(width(9), 589)
  # chf_font() says it fits up to about 11 px.
  expect_lt(width(11), 589)
  expect_gt(width(11.5), 589)
  expect_gt(width(12), 589)
})

test_that("in paged output the example table is quiet at 9 px and warns at 12", {
  local_mocked_bindings(chf_output = function() "paged")
  tab <- read_fiss_raw()
  names(tab) <- gsub("_", " ", tolower(names(tab)))
  # Every row fits a page at 9 px, so nothing warns: neither too wide nor too tall.
  expect_no_warning(chf_kable(tab, font = 9))
  expect_warning(chf_kable(tab, font = 12), "589 px")
})
