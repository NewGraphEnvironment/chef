# Which rows does Typst cut off when rows are kept whole? (chef#4)
#
# With `table.cell(breakable: false)`, a row taller than a page runs past the page foot and
# the rest of it prints nowhere. The row's id still prints, so check_outputs.R's ids_missing
# cannot see it; its words_below sees text below the bottom margin on the page.
#
# On each page with a word below the bottom margin (page numbers aside), the row at the foot
# is the one whose id sits lowest. Its comment's ending, the last 20 letters and digits or as
# many more as make it occur in no other comment, is looked for in
# the PDF's words, line by line with page numbers left out and everything but letters and
# digits removed: a row that tall ends in lines holding only its comment, so a printed end
# reads as one run of text. `end_missing` counts the foot rows whose ending is nowhere in the
# PDF. The same endings are looked for in the run's twin with rows allowed to split, as a check
# that each can be found where the row prints: `twin_finds` counts those the twin has. The twin
# can miss one that the run does not, since a split row's ending can straddle a page break under
# the repeated header, so a twin miss says nothing about the run. The book has no twin on its A4
# page; the 9-column letter run stands in.
#
# Reads out/typst/*.pdf, writes nothing. Usage, from the repo root:
#   Rscript research/table-engine/probe_tall_rows.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE, encoding = "UTF-8")
ids <- as.character(tab$STREAM_CROSSING_ID)
squash <- function(x) gsub("[^a-z0-9]", "", tolower(x))
pdf <- function(stem) file.path(dir_eng, "out", "typst", paste0(stem, ".pdf"))

foot_rows <- function(stem) {
  bottom <- (if (startsWith(stem, "q_book")) 25 else 30) / 25.4 * 72   # the book's format sets 2.5 cm
  w <- pdftools::pdf_data(pdf(stem))
  size <- pdftools::pdf_pagesize(pdf(stem))
  unique(unlist(lapply(seq_along(w), function(p) {
    d <- w[[p]]
    if (!any(d$y + d$height > size$height[p] - bottom + 2 & d$text != as.character(p))) return(NULL)
    h <- d[d$text %in% ids & d$x < 160, ]   # the id column
    if (nrow(h)) h$text[which.max(h$y)]
  })))
}
ends_found <- function(stem, rows, truncate) {
  # Words by line, without the page number: spilled comment lines share the page number's line,
  # and pdftools::pdf_text() would set the number among them and break the run of text.
  w <- pdftools::pdf_data(pdf(stem))
  flat <- squash(paste(vapply(seq_along(w), function(p) {
    d <- w[[p]][w[[p]]$text != as.character(p), ]
    paste(d$text[order(round(d$y), d$x)], collapse = "")
  }, ""), collapse = ""))
  comments <- squash(substr(ifelse(is.na(tab$ASSESSMENT_COMMENT), "", tab$ASSESSMENT_COMMENT), 1,
                            if (truncate > 0) truncate else 1e6))
  vapply(rows, function(id) {
    s <- comments[ids == id]
    # The shortest ending, from 20 characters up, that no other comment contains: a common
    # ending ("suitable for spawning") would be found in another row and read as printed.
    for (n in seq(20, nchar(s), by = 10)) {
      e <- substr(s, nchar(s) - n + 1, nchar(s))
      if (sum(grepl(e, comments, fixed = TRUE)) == 1) break
    }
    grepl(e, flat, fixed = TRUE)
  }, TRUE)
}

runs <- data.frame(
  run = c("q_gt_c9_brk_keep", "q_kable_html_c9_brk_keep", "q_kable_md_c9_brk_keep_cwoff", "q_gt_f7_brk_keep",
          "q_kable_html_f7_brk_keep", "q_gt_brk_keep", "q_kable_html_brk_keep", "q_gt_cut300_brk_keep",
          "q_kable_html_cut300_brk_keep", "q_book"),
  twin = c("q_gt_c9_brk", "q_kable_html_c9_brk", "q_kable_md_c9_brk_cwoff", "q_gt_f7_brk", "q_kable_html_f7_brk",
           "q_gt_brk", "q_kable_html_brk", "q_gt_cut300_brk", "q_kable_html_cut300_brk", "q_kable_html_c9_brk")
)
res <- do.call(rbind, lapply(seq_len(nrow(runs)), function(i) {
  tr <- if (grepl("_cut300", runs$run[i])) 300L else 0L
  rows <- foot_rows(runs$run[i])
  k <- ends_found(runs$run[i], rows, tr)
  t <- ends_found(runs$twin[i], rows, tr)
  data.frame(run = runs$run[i], twin = runs$twin[i], foot_rows = length(rows), end_missing = sum(!k),
             twin_finds = sum(!k & t), cut = paste(rows[!k], collapse = " "))
}))
print(res, row.names = FALSE, right = FALSE)
