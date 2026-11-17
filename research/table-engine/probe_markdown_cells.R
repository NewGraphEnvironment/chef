# Which leading marks does pandoc turn a table cell into structure for, and does wrapping the
# mark in a <span> stop it (chef#26)?
#
# chf_kable() writes its table as raw HTML, and pandoc reads the text of each cell as Markdown
# (markdown_in_html_blocks), so a cell that starts with a list marker becomes a list. Each
# candidate cell here is written by knitr::kable() as HTML into a two-column table, the second
# column a control that shows whether the row keeps its cells, and knit to
# pagedown::html_paged as run_engines.R renders (no print: pandoc is what is measured). Each
# candidate that starts with a mark is knit twice: as written, and with its text wrapped in a
# bare <span>, the escape #26 settled on. A candidate with no mark (a control) is knit as
# written only.
#
# The span goes around the whole text, not the mark alone: `<span>*</span> * *` makes pandoc
# pair the star inside the span with one after it and write `<span><em></span> </em> *`,
# where `<span>* * *</span>` prints `* * *`.
#
# Each case is knit in a document of its own, the table followed by a paragraph. Recorded per
# table: what pandoc made of the cell (`list`, `line-block`, `link` or `text`, or `table-lost`
# when no cell is left), how many cells its row kept (2 when whole), whether the paragraph after
# the table is still where it belongs (`after_kept`), the cell's text as printed (a
# non-breaking space as `[nbsp]`), and whether that text is the cell as written, reading a non-breaking space as a
# space and any run of spaces as one, as the browser shows them.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_markdown_cells.R
# Writes research/table-engine/results_markdown_cells.csv.

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
f_out <- file.path(dir_eng, "results_markdown_cells.csv")

# cell: the text as a report would hold it. mark: the leading mark that makes it a candidate,
# NA for a control that has none. kind: what the case stands for.
cases <- read.csv(text = '
cell,mark,kind
"-","-",bullet
"+","+",bullet
"*","*",bullet
"- Electrofishing","-",bullet
"* Electrofishing","*",bullet
"+ Electrofishing","+",bullet
"- - -","-",bullet
"* * *","*",bullet
"1. Culvert replaced","1.",number
"1) Culvert replaced","1)",number
"2019. Next","2019.",number
"(1) one","(1)",number
"a) one","a)",letter
"a. one","a.",letter
"(a) one","(a)",letter
"A) one","A)",letter
"x. one","x.",letter
"i. one","i.",roman
"iv. one","iv.",roman
"(iv) one","(iv)",roman
"B.  Russell","B.",capital-two-spaces
"| a","|",line-block
"|","|",line-block
"c. one","c.",letter-abbreviation
"c. 1950","c.",letter-abbreviation
"d. 1","d.",letter-abbreviation
"f. one","f.",letter-abbreviation
"n. 3","n.",letter-abbreviation
"p. 12","p.",letter-abbreviation
"p. one","p.",letter-abbreviation
"- *a* b","-",bullet-with-inline
"1. x -- y","1.",number-with-dash
"#. one","#.",number
"(@) one","(@)",example
"@. one","@.",example
"[1]: Smith 2019","[1]:",link-reference
"[^1]: note","[^1]:",footnote
"B. Russell",,control
"B.",,control
"-5",,control
"1.5 m",,control
"1.x",,control
"x - y",,control
"# of fish",,control
"***",,control
"a | b",,control
"No.  5",,control
"e.g. Ford",,control
"St. John",,control
"Smith [1]: x",,control
"::: note",,control
', stringsAsFactors = FALSE, na.strings = "")
cases$id <- seq_len(nrow(cases))

runs <- rbind(
  data.frame(cases, variant = "raw"),
  data.frame(cases[!is.na(cases$mark), ], variant = "span")
)
runs$tag <- paste0("case-", runs$id, "-", runs$variant)

# The cell as kable() writes it: raw is HTML-escaped by kable() as chf_kable() does by default;
# span carries the wrapped text through with escape = FALSE (the candidates hold no & < >).
html_cell <- function(cell, variant) {
  if (variant == "raw") return(cell)
  paste0("<span>", cell, "</span>")
}
# Each table in a document of its own, with a paragraph after it: a footnote definition in one
# cell takes everything after it, and a link reference defined in one cell turns a `[1]` in
# another into a link, so cases sharing a document would read each other.
read_one <- function(r) {
  dat <- data.frame(cell = html_cell(r$cell, r$variant), control = "next")
  tab <- paste(knitr::kable(dat, format = "html", escape = r$variant == "raw",
                            table.attr = paste0('id="', r$tag, '"')), collapse = "\n")
  work <- tempfile("chef-md-cells-")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  rmd <- file.path(work, "cells.Rmd")
  writeLines(c("---", "title: cells", "---", "", tab, "", "After the table."), rmd)
  html <- rmarkdown::render(
    rmd, output_format = pagedown::html_paged(css = c("default-fonts", "default-page", "default")),
    quiet = TRUE, envir = new.env()
  )
  doc <- xml2::read_html(html)
  # The paragraph after the table, where it belongs: not inside the table or a footnote.
  after <- length(xml2::xml_find_all(
    doc, paste0("//p[normalize-space(.)='After the table.'][not(ancestor::table)]",
                "[not(ancestor::*[contains(@class,'footnote')])]")
  )) > 0
  tb <- xml2::xml_find_first(doc, sprintf("//table[@id='%s']", r$tag))
  tr <- xml2::xml_find_first(tb, ".//tbody/tr")
  tds <- xml2::xml_find_all(tr, "./td")
  if (length(tds) == 0) {
    return(data.frame(structure = "table-lost", cells_in_row = 0L, printed = NA_character_,
                      after_kept = after))
  }
  td <- tds[[1]]
  structure <- if (length(xml2::xml_find_all(td, ".//ul|.//ol")) > 0) {
    "list"
  } else if (length(xml2::xml_find_all(td, ".//div[contains(@class,'line-block')]")) > 0) {
    "line-block"
  } else if (length(xml2::xml_find_all(td, ".//a")) > 0) {
    "link"
  } else {
    "text"
  }
  printed <- trimws(gsub("[ \t\r\n]+", " ", xml2::xml_text(td)))
  data.frame(structure = structure, cells_in_row = length(tds),
             printed = gsub("\u00a0", "[nbsp]", printed, fixed = TRUE), after_kept = after)
}
out <- do.call(rbind, lapply(seq_len(nrow(runs)), function(i) read_one(runs[i, ])))
res <- cbind(runs[, c("id", "kind", "cell", "mark", "variant")], out)
plain <- function(x) trimws(gsub("[ \t\r\n]+", " ", gsub("[nbsp]", " ", x, fixed = TRUE)))
res$as_written <- plain(res$printed) == plain(res$cell)
res$pandoc <- as.character(rmarkdown::pandoc_version())
res$run_utc <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
utils::write.csv(res, f_out, row.names = FALSE, na = "")
print(res[, c("kind", "cell", "variant", "structure", "cells_in_row", "after_kept", "printed",
               "as_written")],
      right = FALSE)
