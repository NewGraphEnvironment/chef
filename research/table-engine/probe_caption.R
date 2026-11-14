# #9, Phase 1: which ways of writing a caption does bookdown (gitbook) number?
# Each case renders its own one-chapter book; the page text is read back.
# Run: Rscript --vanilla research/table-engine/probe_caption.R <out_dir>out_root <- commandArgs(trailingOnly = TRUE)[1]
dir.create(out_root, showWarnings = FALSE, recursive = TRUE)

d5 <- head(datasets::mtcars, 5)

cases <- list(
  tag_own_chunk = list(lab = "cap-a", chunks = c(
    "```{r cap-a, echo = FALSE}",
    "htmltools::tags$table(htmltools::tags$caption(htmltools::HTML('(#tab:cap-a)Caption A.')))",
    "```", "",
    "```{r dt-a, echo = FALSE}", "DT::datatable(readRDS('d.rds'))", "```")),
  cat_asis = list(lab = "cap-b", chunks = c(
    "```{r cap-b, echo = FALSE, results = 'asis'}",
    "cat('<table>', paste0('<caption>', '(#tab:', knitr::opts_current$get()$label, ')', 'Caption B.', '</caption>'), '</table>', sep = '\\n')",
    "```", "",
    "```{r dt-b, echo = FALSE}", "DT::datatable(readRDS('d.rds'))", "```")),
  prepend = list(lab = "dt-c", chunks = c(
    "```{r dt-c, echo = FALSE}",
    "cap <- htmltools::tags$table(htmltools::tags$caption(htmltools::HTML(paste0('(#tab:', knitr::opts_current$get('label'), ')Caption C.'))))",
    "htmlwidgets::prependContent(DT::datatable(readRDS('d.rds')), cap)",
    "```")),
  dt_caption = list(lab = "dt-d", chunks = c(
    "```{r dt-d, echo = FALSE}",
    "DT::datatable(readRDS('d.rds'), caption = '(#tab:dt-d)Caption D.')",
    "```")),
  underscore = list(lab = "cap_e", chunks = c(
    "```{r cap_e, echo = FALSE, results = 'asis'}",
    "cat('<table>', '<caption>(#tab:cap_e)Caption E.</caption>', '</table>', sep = '\\n')",
    "```"))
)

page_text <- function(f) {
  doc <- xml2::read_html(f)
  xml2::xml_remove(xml2::xml_find_all(doc, "//script|//style"))
  gsub("[\\s ]+", " ", xml2::xml_text(xml2::xml_find_first(doc, "//body")), perl = TRUE)
}

res <- lapply(names(cases), function(nm) {
  cs <- cases[[nm]]
  d <- file.path(out_root, nm)
  unlink(d, recursive = TRUE)
  dir.create(d)
  saveRDS(d5, file.path(d, "d.rds"))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "# Results", "",
    paste0("Before: Table \\@ref(tab:", cs$lab, ") lists cars."), "",
    cs$chunks, "",
    paste0("After the table: Table \\@ref(tab:", cs$lab, ") again.")
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  html <- tryCatch(withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = bookdown::gitbook(), quiet = TRUE, envir = new.env(),
    output_dir = "_out"
  )), error = function(e) paste("ERROR:", conditionMessage(e)))
  if (startsWith(html, "ERROR")) return(data.frame(case = nm, error = html))
  txt <- page_text(html)
  raw <- paste(readLines(html, warn = FALSE), collapse = "\n")
  m <- regmatches(raw, regexpr("<caption>[^<]*(<span[^>]*>[^<]*</span>)?[^<]*", raw))
  data.frame(
    case = nm,
    table_1_caption = grepl("Table 1\\.1: Caption", txt),
    ref_before = grepl("Before: Table 1\\.1 lists", txt),
    ref_after = grepl("After the table: Table 1\\.1 again", txt),
    qq = grepl("??", txt, fixed = TRUE),
    literal_label_in_text = grepl("(#tab:", txt, fixed = TRUE),
    literal_label_in_html = grepl("(#tab:", raw, fixed = TRUE),
    caption_html = if (length(m)) substr(m[1], 1, 90) else NA,
    error = NA
  )
})
out <- do.call(rbind, lapply(res, function(r) { for (k in setdiff(names(res[[1]]), names(r))) r[[k]] <- NA; r[names(res[[1]])] }))
print(out, right = FALSE)
cat("bookdown", format(packageVersion("bookdown")), "DT", format(packageVersion("DT")),
    "htmlwidgets", format(packageVersion("htmlwidgets")), "knitr", format(packageVersion("knitr")),
    "pandoc", format(rmarkdown::pandoc_version()), "\n")
