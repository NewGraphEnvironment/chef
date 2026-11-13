# Skips and helpers shared by the tests that knit a document.

skip_without_render <- function() {
  skip_on_cran()
  skip_if_not_installed("bookdown")
  skip_if_not_installed("pagedown")
  skip_if_not_installed("rmarkdown")
  skip_if_not_installed("withr")
  skip_if_not(rmarkdown::pandoc_available(), "pandoc is not available")
}

# A render that also prints the paged PDF with Chrome and reads it back.
skip_without_print <- function() {
  skip_without_render()
  skip_if_not_installed("pdftools")
  skip_if_not_installed("xml2")
  chrome <- tryCatch(pagedown::find_chrome(), error = function(e) "")
  skip_if(!nzchar(chrome), "Chrome is not available")
}

# The bundled 120-row test table, with the column names a report would print.
read_pscis <- function() {
  f <- system.file("testdata", "pscis_assessments.csv", package = "chef", mustWork = TRUE)
  tab <- utils::read.csv(f, na.strings = "", check.names = FALSE, encoding = "UTF-8")
  names(tab) <- gsub("_", " ", tolower(names(tab)))
  tab
}

# Knit a one-chapter book whose table is `tab` through chf_kable(), with a cross-reference
# before and after it, and return the output file. `fmt` is "paged" (pagedown::html_paged
# on a letter page with 30 mm margins and a 10 pt body, as #1 measured, then
# chrome_print() to a PDF) or "web" (bookdown::gitbook). The files live until the calling
# test ends.
render_chf_kable <- function(tab, fmt, env = parent.frame()) {
  d <- withr::local_tempdir("chef-kable-", .local_envir = env)
  saveRDS(tab, file.path(d, "tab.rds"))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "# Results", "",
    "Table \\@ref(tab:pscis) lists the crossings.", "",
    "```{r pscis, echo = FALSE}",
    "chef::chf_kable(readRDS('tab.rds'), caption_text = 'PSCIS stream crossing assessments.')",
    "```", "",
    "After the table: Table \\@ref(tab:pscis) again."
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  writeLines(c(
    "@page { size: 8.5in 11in; margin: 30mm; }",
    "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
    "caption { break-inside: avoid; break-after: avoid; }"
  ), file.path(d, "page.css"))
  output_format <- switch(fmt,
    paged = pagedown::html_paged(css = c("default-fonts", "default-page", "default", "page.css")),
    web = bookdown::gitbook(),
    stop("unknown fmt: ", fmt)
  )
  html <- withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = output_format, quiet = TRUE, envir = new.env(),
    output_dir = "_out"
  ))
  if (fmt == "web") {
    return(html)
  }
  pdf <- file.path(d, "probe.pdf")
  pagedown::chrome_print(html, output = pdf, timeout = 120)
  pdf
}

# The visible text of a rendered output: every page of a PDF, the body of an HTML page.
# Runs of white space, the no-break space included, read as one space.
output_text <- function(f) {
  txt <- if (grepl("\\.pdf$", f)) {
    pdftools::pdf_text(f)
  } else {
    doc <- xml2::read_html(f)
    xml2::xml_remove(xml2::xml_find_all(doc, "//script|//style"))
    xml2::xml_text(xml2::xml_find_first(doc, "//body"))
  }
  gsub("[\\s ]+", " ", paste(txt, collapse = " "), perl = TRUE)
}

# The crossing ids of `tab` that are not words of the PDF.
ids_missing <- function(pdf, tab) {
  words <- unlist(lapply(pdftools::pdf_data(pdf), `[[`, "text"))
  setdiff(as.character(tab[["stream crossing id"]]), words)
}
