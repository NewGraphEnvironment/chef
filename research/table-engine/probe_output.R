# Can a function tell, during the knit, whether it is rendering the paged PDF or the
# web book? (chef#1) Builds a one-chapter bookdown project in a temp dir, renders it
# with pagedown::html_paged and bookdown::gitbook through bookdown::render_book (as the
# reports do), and prints what a chunk saw.
#
# Usage: Rscript research/table-engine/probe_output.R
# Expected: html_paged PAGED TRUE, gitbook PAGED FALSE.

d <- tempfile("chef-probe-")
dir.create(d)
writeLines(c(
  "---", "title: probe", "site: bookdown::bookdown_site", "---", "", "# One", "",
  "```{r, echo = FALSE, results = 'asis'}",
  "a <- knitr::opts_knit$get('rmarkdown.pandoc.args')",
  "cat('PANDOC_TO', knitr::pandoc_to(), '\\n\\n')",
  "cat('PAGED', any(grepl('pagedown', a, fixed = TRUE)), '\\n\\n')",
  "```"
), file.path(d, "index.Rmd"))
writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))

for (fmt in c("pagedown::html_paged", "bookdown::gitbook")) {
  out <- withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = fmt, quiet = TRUE,
    output_dir = paste0("_out_", sub(".*::", "", fmt))
  ))
  seen <- grep("PANDOC_TO|PAGED", gsub("<[^>]+>", "", readLines(out)), value = TRUE)
  cat(fmt, ":", trimws(seen), "\n")
}
