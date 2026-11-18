# Does Typst print the end of every long comment when rows are kept whole? (chef#4)
#
# With `table.cell(breakable: false)`, a row taller than a page runs past the page foot,
# and its id still prints, so check_outputs.R's ids_missing cannot see the loss. This
# looks for the end of each comment instead: the comment's last word of 6+ characters
# that occurs once in the whole table, in the PDF text with line-end hyphens rejoined.
#
# Only comments over 400 characters, the ones tall enough to pass a page in a narrow
# comment column, are tested. Each kept-whole run is read beside its twin with rows
# allowed to split (the same path, size, widths and comments): the twin is the control,
# since it shares the hyphenation and loses nothing, so a comment end found in the twin
# and not in the kept-whole run was cut off. The book has no twin on its A4 page; the
# 9-column letter twin stands beside it for reference only.
#
# Reads out/typst/*.pdf, writes nothing. Usage, from the repo root:
#   Rscript research/table-engine/probe_tall_rows.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE, encoding = "UTF-8")
table_text <- tolower(paste(unlist(tab), collapse = " "))

end_mark <- function(x) {
  w <- rev(tolower(unlist(strsplit(x, "[^A-Za-z0-9_]+"))))
  w <- w[nchar(w) >= 6]
  once <- vapply(w, function(v) lengths(regmatches(table_text, gregexpr(paste0("\\b", v, "\\b"), table_text))) == 1, TRUE)
  if (any(once)) w[once][1] else NA_character_
}
long <- which(nchar(tab$ASSESSMENT_COMMENT) > 400)
marks <- data.frame(id = tab$STREAM_CROSSING_ID[long], chars = nchar(tab$ASSESSMENT_COMMENT[long]),
                    mark = vapply(tab$ASSESSMENT_COMMENT[long], end_mark, "", USE.NAMES = FALSE))
marks <- marks[!is.na(marks$mark), ]

ends_found <- function(stem) {
  f <- file.path(dir_eng, "out", "typst", paste0(stem, ".pdf"))
  if (!file.exists(f)) return(rep(NA, nrow(marks)))
  flat <- gsub("­\\s*|-\\s*\n\\s*", "", tolower(paste(pdftools::pdf_text(f), collapse = " ")))
  vapply(marks$mark, function(m) grepl(m, flat, fixed = TRUE), TRUE)
}

# Full-comment kept-whole runs (the 300-character runs cannot hold these marks), and the book.
keep <- c(paste0("q_", rep(c("gt", "kable_html"), each = 6), c("", "_c9", "_f7"), "_brk_keep", rep(c("", "_cwoff"), each = 3)),
          paste0("q_kable_md", c("", "_c9", "_f7"), "_brk_keep_cwoff"))
twin <- sub("_brk_keep", "_brk", keep)
res <- do.call(rbind, lapply(seq_along(keep), function(i) {
  k <- ends_found(keep[i]); t <- ends_found(twin[i])
  data.frame(run = keep[i], twin = twin[i], long_comments = nrow(marks), ends_in_twin = sum(t),
             ends_missing = sum(t & !k), ids_cut = paste(marks$id[t & !k], collapse = " "))
}))
b <- ends_found("q_book"); t9 <- ends_found("q_gt_c9_brk")
res <- rbind(res, data.frame(run = "q_book", twin = "q_gt_c9_brk (letter, reference)", long_comments = nrow(marks),
                             ends_in_twin = sum(t9), ends_missing = sum(!b), ids_cut = paste(marks$id[!b], collapse = " ")))
print(marks, row.names = FALSE)
print(res, row.names = FALSE)
