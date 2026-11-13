# Is the 13-column table too wide for the text block in Typst, or is it Quarto's column
# choice that overprints? (chef#3)
#
# Renders the best 13-column configuration (kable_html, breakable figure, rows kept
# whole, 9 pt) with the Typst source kept. Pandoc writes `columns: 13`, 13 automatic
# columns. The probe compiles the same source again with automatic widths for the first
# 12 columns and the remainder for the comment, `columns: (auto,) * 12 + (1fr,)`, and
# runs check_outputs.R's checks over both PDFs. Measured: the other 12 columns at their
# natural widths take more than the text block, so Typst narrows them and gives the
# comment column no width, and its word fragments all print past the right margin. That
# shows the 12 columns' natural widths are too wide, not the table's narrowest layout.
#
# Writes nothing into the repo. Usage, from the repo root:
#   Rscript research/table-engine/probe_typst_columns.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
quarto <- Sys.getenv("QUARTO", "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto")
stopifnot(file.exists(quarto))

work <- tempfile("chef-cols-")
dir.create(work)
invisible(file.copy(file.path(dir_eng, c("table-engine.qmd", "table.csv")), work))
r <- processx::run(quarto, c("render", "table-engine.qmd", "--to", "typst", "-P", "path:kable_html",
                             "-P", "breakable:true", "-P", "rowkeep:true", "-M", "keep-typ:true",
                             "--output", "base.pdf"),
                   wd = work, timeout = 300, error_on_status = FALSE, cleanup_tree = TRUE)
stopifnot(identical(r$status, 0L), file.exists(file.path(work, "base.pdf")))

typ <- readLines(file.path(work, "table-engine.typ"))
at <- which(typ == "  columns: 13,")
stopifnot(length(at) == 1)   # the table's own column line, not the template's
typ[at] <- "  columns: (auto,) * 12 + (1fr,),"
writeLines(typ, file.path(work, "auto.typ"))
r <- processx::run(quarto, c("typst", "compile", "auto.typ", "auto.pdf"), wd = work, timeout = 300,
                   error_on_status = FALSE, cleanup_tree = TRUE)
stopifnot(identical(r$status, 0L), file.exists(file.path(work, "auto.pdf")))

# check_pdf() and check_overprint() from check_outputs.R, without its file loop
src <- readLines(file.path(dir_eng, "check_outputs.R"))
src <- src[seq_len(grep("^pdfs <- sort", src)[1] - 1)]
eval(parse(text = src))
res <- do.call(rbind, lapply(file.path(work, c("base.pdf", "auto.pdf")), function(f) cbind(check_pdf(f), check_overprint(f))))
print(res[, c("file", "pages", "ids_missing", "split_rows", "overflow_words", "ids_stacked", "words_overlap")],
      row.names = FALSE)
